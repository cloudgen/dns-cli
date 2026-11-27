# =============================================================================
# tests/test_uname.sh — uname wrapper and test-purpose switches
# =============================================================================
# Primary REQs: requirement-shell-script-coding, requirement-shell-cli-storage,
# requirement-shell-cli-interface, requirement-shell-cli-zero-arguments
# TP family: TP-UNAME-*
# Do not set DNS_CLI_CACHE_HOST here except the one case that proves
# the override still wins. Do not plant a PATH file named uname.
# Empty argv off-TTY is help. A TTY with only --uname-s is the menu.
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

# Run the ship unit with host overlays cleared unless the caller sets one.
uu_run() {
    env -u MSYSTEM -u DNS_CLI_CACHE_HOST -u DNS_CLI_UNAME_S -u DNS_CLI_UNAME_A \
        HOME="${CI_HOME}" \
        sh "${SCRIPT}" "$@"
}

# linux | gitbash | mac from an about JSON blob. Unknown when none match.
uu_kind_tag() {
    case "$1" in
        *"/dev/shm/cache/"*) printf '%s' "linux" ;;
        *Library/Caches*) printf '%s' "mac" ;;
        *AppData/Local/Temp*) printf '%s' "gitbash" ;;
        *) printf '%s' "unknown" ;;
    esac
}

run_test_uname() {
    t_header "uname wrapper (TP-UNAME)"

    require_cmd sh
    require_cmd grep
    require_cmd awk

    # TP-UNAME-01: the ship unit does not read uname except inside util_uname.
    _uu_bad=$(awk '
        {
            line = $0
            sub(/#.*/, "", line)
            if (line ~ /\$\(uname/) print NR ":" $0
            if (line ~ /`uname/) print NR ":" $0
        }
    ' "${SCRIPT}" || true)
    if [ -z "${_uu_bad}" ]; then
        t_pass "TP-UNAME-01 uname binary only inside util_uname and command -v"
    else
        t_fail "TP-UNAME-01 raw uname outside util_uname: ${_uu_bad}"
    fi
    if grep -q '^util_uname()' "${SCRIPT}" && grep -q 'command -v uname' "${SCRIPT}"; then
        t_pass "TP-UNAME-01 util_uname and command -v uname are present"
    else
        t_fail "TP-UNAME-01 missing util_uname or command -v uname"
    fi
    _uu_body=$(awk '/^util_uname\(\)/{p=1} /^util_cache_host_kind\(\)/{p=0} p' "${SCRIPT}")
    if printf '%s\n' "${_uu_body}" | grep -q 'eval'; then
        t_fail "TP-UNAME-01 util_uname evals the injected line"
    else
        t_pass "TP-UNAME-01 util_uname does not eval the injected line"
    fi
    if printf '%s\n' "${_uu_body}" | grep -q 'sh -c'; then
        t_fail "TP-UNAME-01 util_uname passes the line to sh -c"
    else
        t_pass "TP-UNAME-01 util_uname does not pass the line to sh -c"
    fi
    if printf '%s\n' "${_uu_body}" | grep -q 'return 127'; then
        t_pass "TP-UNAME-01 missing uname returns 127"
    else
        t_fail "TP-UNAME-01 util_uname does not return 127"
    fi

    ci_isolated_env
    _base=$(uu_run --json about 2>/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-01 no-switch about exit 0" 0 "${_ec}"
    _real=$(uname -s 2>/dev/null || true)
    _expect="linux"
    case "${_real}" in
        MINGW*|MSYS*) _expect="gitbash" ;;
        Darwin) _expect="mac" ;;
    esac
    _tag=$(uu_kind_tag "${_base}")
    assert_eq "TP-UNAME-01 no-switch cache kind matches real uname -s" "${_expect}" "${_tag}"
    _uu_plant=$(find "${CI_HOME}" -name uname -type f 2>/dev/null || true)
    if [ -n "${_uu_plant}" ]; then
        t_fail "TP-UNAME-01 planted a regular file named uname"
    else
        t_pass "TP-UNAME-01 did not plant a regular file named uname"
    fi

    _out=$(uu_run --uname-s Linux 2>&1)
    _ec=$?
    assert_eq "TP-UNAME-01 overlay without a verb exit 0" 0 "${_ec}"
    assert_contains "TP-UNAME-01 overlay without a verb is help" "${_out}" "Usage:"
    assert_not_contains "TP-UNAME-01 overlay is not a command" "${_out}" "Unknown command"
    assert_not_contains "TP-UNAME-01 overlay does not install" "${_out}" "already installed"

    _out=$(env -u MSYSTEM -u DNS_CLI_CACHE_HOST -u DNS_CLI_UNAME_S -u DNS_CLI_UNAME_A \
        HOME="${CI_HOME}" TTY=1 \
        sh "${SCRIPT}" --uname-s Linux </dev/null 2>&1)
    _ec=$?
    assert_eq "TP-UNAME-01 TTY overlay without a verb exit 0" 0 "${_ec}"
    assert_contains "TP-UNAME-01 TTY overlay is the menu" "${_out}" "1. DNS Features:"
    assert_contains "TP-UNAME-01 TTY overlay prompts" "${_out}" "Choice: "

    _out=$(uu_run --debug 2>&1)
    _ec=$?
    assert_eq "TP-UNAME-01 --debug alone exit 0" 0 "${_ec}"
    assert_contains "TP-UNAME-01 --debug alone is help" "${_out}" "Usage:"
    assert_not_contains "TP-UNAME-01 --debug alone is not the menu" "${_out}" "Choice: "

    _out=$(uu_run --json 2>/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-01 --json alone exit 0" 0 "${_ec}"
    assert_contains "TP-UNAME-01 --json alone is JSON help" "${_out}" '"type":"success"'

    _out=$(uu_run help 2>/dev/null)
    assert_contains "TP-UNAME-01 help lists --uname-s" "${_out}" "--uname-s"
    assert_contains "TP-UNAME-01 help lists --uname-a" "${_out}" "--uname-a"
    assert_contains "TP-UNAME-01 help keeps the unit-test heading" "${_out}" "Unit test (local test folder; Type 0 — test-purpose)"
    _ns=$(printf '%s\n' "${_out}" | grep -c -- '--uname-s' || true)
    assert_eq "TP-UNAME-01 --uname-s is listed twice" "2" "${_ns}"

    # TP-UNAME-02: --uname-s selects the cache kind. --uname-a does not.
    _out=$(uu_run --json about --uname-s Darwin 2>/dev/null)
    assert_eq "TP-UNAME-02 Darwin after the verb exit 0" 0 "$?"
    _tag=$(uu_kind_tag "${_out}")
    assert_eq "TP-UNAME-02 Darwin after the verb is mac" "mac" "${_tag}"
    assert_contains "TP-UNAME-02 Darwin names Library/Caches" "${_out}" "Library/Caches"
    assert_contains "TP-UNAME-02 Darwin names home cache" "${_out}" "/cache/cache-${APP_NAME}-"

    _out=$(uu_run --uname-s MINGW64_NT-10.0 --json about 2>/dev/null)
    assert_eq "TP-UNAME-02 MINGW before the verb exit 0" 0 "$?"
    _tag=$(uu_kind_tag "${_out}")
    assert_eq "TP-UNAME-02 MINGW is gitbash" "gitbash" "${_tag}"
    assert_contains "TP-UNAME-02 MINGW names AppData" "${_out}" "AppData/Local/Temp"
    assert_contains "TP-UNAME-02 MINGW preferred is /tmp/cache" "${_out}" '"cache_preferred":"/tmp/cache/'

    _out=$(uu_run --json about --uname-s Linux 2>/dev/null)
    _tag=$(uu_kind_tag "${_out}")
    assert_eq "TP-UNAME-02 Linux is linux" "linux" "${_tag}"
    assert_contains "TP-UNAME-02 Linux names /dev/shm/cache" "${_out}" "/dev/shm/cache/"

    _out=$(uu_run --uname-s Linux --uname-s Darwin --json about 2>/dev/null)
    _tag=$(uu_kind_tag "${_out}")
    assert_eq "TP-UNAME-02 last --uname-s wins" "mac" "${_tag}"

    _out=$(uu_run --uname-s Darwin --uname-a "Linux localhost Android" --json about 2>/dev/null)
    _tag=$(uu_kind_tag "${_out}")
    assert_eq "TP-UNAME-02 --uname-a does not replace -s" "mac" "${_tag}"

    _out=$(uu_run --uname-a "Linux localhost Android" --json about 2>/dev/null)
    _tag=$(uu_kind_tag "${_out}")
    assert_eq "TP-UNAME-02 --uname-a alone keeps the real -s kind" "${_expect}" "${_tag}"

    _out=$(env -u MSYSTEM -u DNS_CLI_UNAME_S -u DNS_CLI_UNAME_A \
        HOME="${CI_HOME}" DNS_CLI_CACHE_HOST=linux \
        sh "${SCRIPT}" --uname-s Darwin --json about 2>/dev/null)
    _tag=$(uu_kind_tag "${_out}")
    assert_eq "TP-UNAME-02 cache-host override wins over --uname-s" "linux" "${_tag}"

    _err=$(uu_run --uname-m x86_64 version 2>&1 >/dev/null)
    assert_eq "TP-UNAME-02 --uname-m is not a switch exit 1" 1 "$?"
    assert_contains "TP-UNAME-02 --uname-m is an unknown command" "${_err}" "Unknown command or flag: --uname-m"

    _out=$(uu_run --json about --uname-s 'Darwin; echo pwned' 2>/dev/null)
    assert_eq "TP-UNAME-02 operand is data exit 0" 0 "$?"
    _tag=$(uu_kind_tag "${_out}")
    assert_eq "TP-UNAME-02 operand is not evaluated as Darwin" "linux" "${_tag}"
    assert_not_contains "TP-UNAME-02 operand text is not executed" "${_out}" "pwned"
    _uu_plant=$(find "${CI_HOME}" -name uname -type f 2>/dev/null || true)
    if [ -n "${_uu_plant}" ]; then
        t_fail "TP-UNAME-02 planted a regular file named uname"
    else
        t_pass "TP-UNAME-02 did not plant a regular file named uname"
    fi

    # TP-UNAME-04: missing, empty, and dash-leading operands die with Next:.
    _die="needs one host line that does not start with -. Next: pass that line as the next field."
    _err=$(uu_run --uname-s 2>&1 >/dev/null)
    assert_eq "TP-UNAME-04 missing --uname-s exit 1" 1 "$?"
    assert_contains "TP-UNAME-04 missing --uname-s names the switch" "${_err}" "--uname-s"
    assert_contains "TP-UNAME-04 missing --uname-s Next" "${_err}" "${_die}"

    _err=$(uu_run --uname-a "" 2>&1 >/dev/null)
    assert_eq "TP-UNAME-04 empty --uname-a exit 1" 1 "$?"
    assert_contains "TP-UNAME-04 empty --uname-a names the switch" "${_err}" "--uname-a"
    assert_contains "TP-UNAME-04 empty --uname-a Next" "${_err}" "${_die}"

    _err=$(uu_run about --uname-s -nope 2>&1 >/dev/null)
    assert_eq "TP-UNAME-04 dash-leading --uname-s exit 1" 1 "$?"
    assert_contains "TP-UNAME-04 dash-leading names the switch" "${_err}" "--uname-s"
    assert_contains "TP-UNAME-04 dash-leading Next" "${_err}" "${_die}"

    _err=$(uu_run --json --uname-a 2>&1 >/dev/null)
    assert_eq "TP-UNAME-04 missing --uname-a under --json exit 1" 1 "$?"
    assert_contains "TP-UNAME-04 json die names the switch" "${_err}" "--uname-a"
    assert_contains "TP-UNAME-04 json die Next" "${_err}" "Next:"
    assert_contains "TP-UNAME-04 json die is out_error" "${_err}" '"type":"out_error"'

    ci_cleanup_env
    unset _uu_bad _uu_body _base _real _expect _tag _uu_plant _out _err _ec _ns _die
}
