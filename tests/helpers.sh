# =============================================================================
# tests/helpers.sh — shared assertions for dns-cli CI tests
# =============================================================================
# Source from test scripts (POSIX /bin/sh). Does not modify product code.
# =============================================================================

# shellcheck disable=SC2034
: "${TESTS_ROOT:=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)}"
: "${REPO_ROOT:=$(CDPATH= cd -- "${TESTS_ROOT}/.." && pwd)}"
: "${SCRIPT:=${REPO_ROOT}/src/dns-cli}"
: "${APP_NAME:=dns-cli}"
: "${PASS:=0}"
: "${FAIL:=0}"
: "${SKIP:=0}"

# Product VERSION SSOT from ship unit (keep tests free of frozen semver literals)
PRODUCT_VERSION=$(grep '^VERSION="' "${SCRIPT}" 2>/dev/null | head -n1 | cut -d'"' -f2)
: "${PRODUCT_VERSION:=unknown}"
: "${APP_VERSION:=${PRODUCT_VERSION}}"
PRODUCT_APP=$(grep '^APP_NAME="' "${SCRIPT}" 2>/dev/null | head -n1 | cut -d'"' -f2)
: "${PRODUCT_APP:=${APP_NAME}}"
APP_NAME="${PRODUCT_APP}"

# --- output ---
t_info()  { printf '  · %s\n' "$*"; }
t_pass()  { PASS=$((PASS + 1)); printf '  PASS  %s\n' "$*"; }
t_fail()  { FAIL=$((FAIL + 1)); printf '  FAIL  %s\n' "$*" >&2; }
t_skip()  { SKIP=$((SKIP + 1)); printf '  SKIP  %s\n' "$*"; }
t_header() { printf '\n== %s ==\n' "$*"; }

# --- assertions ---
assert_eq() {
    _lab="$1"; _exp="$2"; _act="$3"
    if [ "$_exp" = "$_act" ]; then
        t_pass "$_lab"
    else
        t_fail "$_lab (expected='$(_trunc "$_exp")' actual='$(_trunc "$_act")')"
    fi
}

assert_contains() {
    _lab="$1"; _hay="$2"; _ndl="$3"
    case "$_hay" in
        *"$_ndl"*) t_pass "$_lab" ;;
        *) t_fail "$_lab (missing '$(_trunc "$_ndl")' in '$(_trunc "$_hay")')" ;;
    esac
}

assert_not_contains() {
    _lab="$1"; _hay="$2"; _ndl="$3"
    case "$_hay" in
        *"$_ndl"*) t_fail "$_lab (unexpected '$(_trunc "$_ndl")')" ;;
        *) t_pass "$_lab" ;;
    esac
}

assert_exit() {
    _lab="$1"; _exp="$2"; shift 2
    "$@" >/dev/null 2>&1
    _act=$?
    assert_eq "$_lab" "$_exp" "$_act"
}

assert_file_exists() {
    _lab="$1"; _path="$2"
    if [ -e "$_path" ]; then
        t_pass "$_lab"
    else
        t_fail "$_lab (missing $_path)"
    fi
}

assert_file_missing() {
    _lab="$1"; _path="$2"
    if [ -e "$_path" ]; then
        t_fail "$_lab (still exists: $_path)"
    else
        t_pass "$_lab"
    fi
}

# Dest-owned sudoer inbound allowlist (IJF-M9 / INC-20260819-001).
# Queued body keys MUST be exactly the dest-known set. Generate fixtures
# that are not inbound MAY keep extra keys; this helper is for queued bodies.
assert_sudoer_dest_allowlist() {
    _lab="$1"
    _path="$2"
    if [ ! -f "${_path}" ]; then
        t_fail "${_lab} (missing ${_path})"
        return
    fi
    if ! command -v python3 >/dev/null 2>&1; then
        t_skip "${_lab} python3"
        return
    fi
    _rep=$(python3 -c '
import json, sys
allowed = {"schema_version", "kind", "purpose", "username", "service", "action", "commands", "submit_app", "submit_version"}
legal_kind = {"type-2-switch", "login-hook-elev"}
path = sys.argv[1]
with open(path, encoding="utf-8") as fh:
    data = json.load(fh)
if not isinstance(data, dict):
    print("not-object")
    raise SystemExit(2)
keys = set(data)
extra = sorted(keys - allowed)
if extra:
    print("extra:" + ",".join(extra))
    raise SystemExit(1)
if "kind" not in keys:
    print("missing-kind")
    raise SystemExit(1)
kind = data.get("kind", "")
if kind not in legal_kind:
    print("bad-kind:" + str(kind))
    raise SystemExit(1)
if "submit_by" in keys:
    print("submit_by")
    raise SystemExit(1)
if "submit_app" not in keys:
    print("missing-submit-app")
    raise SystemExit(1)
if "submit_version" not in keys:
    print("missing-submit-version")
    raise SystemExit(1)
if not isinstance(data.get("submit_app"), str) or not data.get("submit_app"):
    print("bad-submit-app")
    raise SystemExit(1)
if not isinstance(data.get("submit_version"), str) or not data.get("submit_version"):
    print("bad-submit-version")
    raise SystemExit(1)
print("ok:" + kind)
' "${_path}" 2>/dev/null) || true
    case "${_rep}" in
        ok:type-2-switch|ok:login-hook-elev) t_pass "${_lab} (${_rep})" ;;
        *) t_fail "${_lab} (${_rep:-python-fail})" ;;
    esac
}

_trunc() {
    printf '%s' "$1" | tr '\n' ' ' | cut -c1-160
}

# Isolated HOME + USER_BIN + GLOBAL_BIN for install tests.
# GLOBAL_BIN is redirected so a host /usr/local/bin install cannot pollute
# uninstall target selection.
# Sets CI_HOME, CI_USER_BIN, CI_GLOBAL_BIN.
ci_isolated_env() {
    CI_HOME=$(mktemp -d "${TMPDIR:-/tmp}/hm-home.XXXXXX")
    CI_USER_BIN="${CI_HOME}/.local/bin"
    CI_GLOBAL_BIN="${CI_HOME}/.global-bin"
    mkdir -p "${CI_USER_BIN}" "${CI_GLOBAL_BIN}"
    # Remember the operator home so cleanup can rm the temp tree after HOME
    # no longer points at it (a home-path guard refuses rm of the login home).
    if [ -z "${CI_HOME_ORIG+x}" ]; then
        CI_HOME_ORIG="${HOME-}"
    fi
    export HOME="${CI_HOME}"
    export USER_BIN="${CI_USER_BIN}"
    export GLOBAL_BIN="${CI_GLOBAL_BIN}"
    # Local-only product: ensure no channel env is required
    unset SCRIPT_URL 2>/dev/null || true
    unset CHECKSUM 2>/dev/null || true
}

ci_cleanup_env() {
    if [ -n "${CI_HOME:-}" ] && [ -d "${CI_HOME}" ]; then
        _gone="${CI_HOME}"
        CI_HOME=
        CI_USER_BIN=
        CI_GLOBAL_BIN=
        if [ -n "${CI_HOME_ORIG+x}" ]; then
            HOME="${CI_HOME_ORIG}"
            export HOME
        fi
        rm -rf "${_gone}"
        unset _gone
    fi
    unset GLOBAL_BIN 2>/dev/null || true
}

ci_run() {
    sh "${SCRIPT}" "$@"
}

# Vault tests must not use HOME under /tmp (default vault law fail-closed).
# Specified isolation: --vault-dir / CF_VAULT_DIR on a safe absolute tree (not /tmp).
ci_vault_env() {
    CI_VAULT_ROOT="${REPO_ROOT}/.ci-homes"
    mkdir -p "${CI_VAULT_ROOT}"
    CI_HOME=$(mktemp -d "${CI_VAULT_ROOT}/home.XXXXXX")
    CI_USER_BIN="${CI_HOME}/.local/bin"
    mkdir -p "${CI_USER_BIN}"
    if [ -z "${CI_HOME_ORIG+x}" ]; then
        CI_HOME_ORIG="${HOME-}"
    fi
    export HOME="${CI_HOME}"
    export USER_BIN="${CI_USER_BIN}"
    unset XDG_CONFIG_HOME 2>/dev/null || true
    unset CF_API_TOKEN CF_ZONE_ID CF_ACCOUNT_ID CF_DOMAIN CF_SUBDOMAIN 2>/dev/null || true
    # Type 0 specify: tests must not rely on invoking-user XDG default.
    export CF_VAULT_DIR="${CI_HOME}/.local/vaults/${APP_NAME}"
    mkdir -p "${CF_VAULT_DIR}"
    chmod 0700 "${CI_HOME}/.local/vaults" "${CF_VAULT_DIR}"
    # Token-probe on vault add/set uses this stub (never public net).
    CI_STUB="${CI_HOME}/stub"
    mkdir -p "${CI_STUB}"
    export CF_STUB_DIR="${CI_STUB}"
    export CF_CURL="${TESTS_ROOT}/fixtures/cf_curl_stub.sh"
    chmod +x "${CF_CURL}" 2>/dev/null || true
    unset CF_STUB_DNS_POST_HTTP 2>/dev/null || true
}

ci_vault_cleanup() {
    if [ -n "${CI_HOME:-}" ] && [ -d "${CI_HOME}" ]; then
        _gone="${CI_HOME}"
        CI_HOME=
        if [ -n "${CI_HOME_ORIG+x}" ]; then
            HOME="${CI_HOME_ORIG}"
            export HOME
        fi
        rm -rf "${_gone}"
        unset _gone
    fi
    unset CF_VAULT_DIR 2>/dev/null || true
}

ci_capture() {
    _out="$1"; _err="$2"; shift 2
    if [ "$1" = "--" ]; then shift; fi
    "$@" >"$_out" 2>"$_err"
    CI_EXIT=$?
}

require_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        t_fail "required command missing: $1"
        return 1
    fi
    return 0
}
