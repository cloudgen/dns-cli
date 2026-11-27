# =============================================================================
# tests/test_cli.sh — CLI surface (local-only; no network)
# =============================================================================
# Primary REQs: requirement-shell-cli-interface, requirement-shell-cli-zero-arguments,
# requirement-shell-output-requirements, requirement-shell-cli-storage
# TP family: TP-CLI-01..13, TP-CLI-17, TP-CLI-25..28
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

run_test_cli() {
    t_header "CLI surface (TP-CLI)"

    require_cmd sh
    require_cmd grep

    # TP-CLI-01 syntax
    sh -n "${SCRIPT}"
    assert_eq "TP-CLI-01 sh -n ship unit" 0 "$?"

    # TP-CLI-02 version human
    _out=$(sh "${SCRIPT}" version 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-02 version exit 0" 0 "$_ec"
    assert_contains "TP-CLI-02 version mentions app" "$_out" "${APP_NAME}"
    assert_contains "TP-CLI-02 version mentions VERSION" "$_out" "${PRODUCT_VERSION}"

    # TP-CLI-03 version json
    _out=$(sh "${SCRIPT}" --json version 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-03 version --json exit 0" 0 "$_ec"
    assert_contains "TP-CLI-03 type version" "$_out" '"type":"version"'
    assert_contains "TP-CLI-03 app field" "$_out" "\"app\":\"${APP_NAME}\""
    assert_contains "TP-CLI-03 version field" "$_out" "\"version\":\"${PRODUCT_VERSION}\""

    # TP-CLI-04 help lists local lifecycle; not online; not trimmed parent domain
    _out=$(sh "${SCRIPT}" help 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-04 help exit 0" 0 "$_ec"
    assert_contains "TP-CLI-04 help install" "$_out" "install"
    assert_contains "TP-CLI-04 help self-install" "$_out" "self-install"
    assert_contains "TP-CLI-04 help install does not create dns-adm" "$_out" "does not create Linux user dns-adm"
    assert_contains "TP-CLI-04 help setup" "$_out" "setup"
    assert_contains "TP-CLI-04 help remove-lpu" "$_out" "remove-lpu"
    assert_contains "TP-CLI-04 help print-sudoers" "$_out" "print-sudoers"
    assert_contains "TP-CLI-04 help generate-sudoer-request" "$_out" "generate-sudoer-request"
    assert_contains "TP-CLI-04 help submit-sudoer-request" "$_out" "submit-sudoer-request"
    assert_contains "TP-CLI-04 help test-json-format" "$_out" "test-json-format"
    assert_contains "TP-CLI-04 help fence-test" "$_out" "fence-test"
    assert_contains "TP-CLI-04 help testers apart" "$_out" "Unit test (local test folder; Type 0 — test-purpose)"
    assert_contains "TP-CLI-04 help --dir" "$_out" "--dir DIR"
    assert_contains "TP-CLI-04 help --expect-match" "$_out" "--expect-match"
    assert_contains "TP-CLI-04 help submit vs setup" "$_out" "Submit vs setup"
    assert_contains "TP-CLI-04 help dest Type 0 self-scope not on setup" "$_out" "Dest Type 0 self-scope MUST NOT apply to setup"
    assert_contains "TP-CLI-04 help uninstall" "$_out" "uninstall"
    assert_contains "TP-CLI-04 help where-is-me" "$_out" "where-is-me"
    assert_contains "TP-CLI-04 help --json" "$_out" "--json"
    assert_contains "TP-CLI-04 help menu" "$_out" "menu"
    assert_contains "TP-CLI-04 help ip verb" "$_out" "ip [--ip"
    assert_not_contains "TP-CLI-04 no backup verb" "$_out" "backup <"
    assert_not_contains "TP-CLI-04 no restore verb" "$_out" "restore <"
    assert_not_contains "TP-CLI-04 no print-sudoers-install-script" "$_out" "print-sudoers-install-script"
    assert_not_contains "TP-CLI-04 no self-update" "$_out" "self-update"
    assert_not_contains "TP-CLI-04 no self-uninstall" "$_out" "self-uninstall"
    assert_not_contains "TP-CLI-04 no version-check" "$_out" "version-check"
    assert_not_contains "TP-CLI-04 no SCRIPT_URL channel" "$_out" "SCRIPT_URL"
    assert_not_contains "TP-CLI-04 no CHECKSUM" "$_out" "CHECKSUM"

    # TP-CLI-05 help json
    _out=$(sh "${SCRIPT}" --json help 2>/dev/null)
    assert_eq "TP-CLI-05 help --json exit 0" 0 "$?"
    assert_contains "TP-CLI-05 help json success" "$_out" '"type":"success"'

    # TP-CLI-06 about json storage, no channel, no domain backup fields
    _out=$(sh "${SCRIPT}" --json about 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-06 about --json exit 0" 0 "$_ec"
    assert_contains "TP-CLI-06 type about" "$_out" '"type":"about"'
    assert_contains "TP-CLI-06 cache_used" "$_out" '"cache_used"'
    assert_contains "TP-CLI-06 effective_storage" "$_out" '"effective_storage"'
    assert_contains "TP-CLI-06 cache_preferred" "$_out" '"cache_preferred"'
    assert_contains "TP-CLI-06 cache_fallback" "$_out" '"cache_fallback"'
    assert_contains "TP-CLI-06 cache_fallback_2" "$_out" '"cache_fallback_2"'
    assert_contains "TP-CLI-06 persistence_storage" "$_out" '"persistence_storage"'
    assert_contains "TP-CLI-06 vault_dir" "$_out" '"vault_dir"'
    assert_contains "TP-CLI-06 token_present" "$_out" '"token_present"'
    assert_not_contains "TP-CLI-06 no raw token key" "$_out" '"token":"'
    assert_not_contains "TP-CLI-06 no backup_notation" "$_out" '"backup_notation"'
    assert_not_contains "TP-CLI-06 no deposit_dir" "$_out" '"deposit_dir"'
    assert_not_contains "TP-CLI-06 no restore_host_default" "$_out" '"restore_host_default"'
    assert_not_contains "TP-CLI-06 no CHECKSUM" "$_out" "CHECKSUM"
    assert_not_contains "TP-CLI-06 no SCRIPT_URL" "$_out" "SCRIPT_URL"

    # TP-CLI-07 off-TTY empty argv = Type N help (not install)
    _out=$(sh "${SCRIPT}" 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-07 empty argv exit 0" 0 "$_ec"
    assert_contains "TP-CLI-07 empty argv is help" "$_out" "Usage:"
    assert_contains "TP-CLI-07 empty argv mentions Type N or help" "$_out" "help"

    # TP-CLI-08 unknown command fail-closed
    _err=$(sh "${SCRIPT}" no-such-command 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-CLI-08 unknown exit 1" 1 "$_ec"
    assert_contains "TP-CLI-08 unknown error text" "$_err" "Unknown command"

    _err=$(sh "${SCRIPT}" --json no-such-command 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-CLI-08 unknown --json exit 1" 1 "$_ec"
    assert_contains "TP-CLI-08 unknown --json type" "$_err" '"type":"out_error"'

    # TP-CLI-09 quiet suppresses version info
    _out=$(sh "${SCRIPT}" --quiet version 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-09 quiet version exit 0" 0 "$_ec"
    _trim=$(printf '%s' "$_out" | tr -d ' \t\n\r')
    if [ -z "$_trim" ]; then
        t_pass "TP-CLI-09 quiet suppresses human version"
    else
        t_fail "TP-CLI-09 quiet expected empty stdout, got '$(_trunc "$_out")'"
    fi

    # TP-CLI-10 online verbs rejected
    _err=$(sh "${SCRIPT}" self-update 2>&1 >/dev/null)
    assert_eq "TP-CLI-10 self-update exit 1" 1 "$?"
    assert_contains "TP-CLI-10 self-update unknown" "$_err" "Unknown command"

    _err=$(sh "${SCRIPT}" version-check 2>&1 >/dev/null)
    assert_eq "TP-CLI-10 version-check exit 1" 1 "$?"

    # TP-CLI-11 set -u HOME unset still works for version
    _out=$(env -u HOME sh "${SCRIPT}" version 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-11 env -u HOME version exit 0" 0 "$_ec"
    assert_contains "TP-CLI-11 env -u HOME version text" "$_out" "${PRODUCT_VERSION}"

    # TP-CLI-12 cache isolation under temp HOME (per login + process id)
    ci_isolated_env
    _login=$(id -un 2>/dev/null || echo "unknown")
    _out=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" sh "${SCRIPT}" --json about 2>/dev/null)
    assert_contains "TP-CLI-12 isolated about has app in storage" "$_out" "${APP_NAME}"
    _pref=$(printf '%s' "$_out" | sed -n 's/.*"cache_preferred":"\([^"]*\)".*/\1/p' | head -n1)
    _pid="${_pref##*-}"
    case "${_pref}" in
        /dev/shm/cache/cache-"${APP_NAME}"-"${_login}"-[0-9]*)
            t_pass "TP-CLI-12 cache_preferred is shm login process leaf"
            ;;
        *) t_fail "TP-CLI-12 cache_preferred unexpected: '${_pref:-empty}'" ;;
    esac
    _fb=$(printf '%s' "$_out" | sed -n 's/.*"cache_fallback":"\([^"]*\)".*/\1/p' | head -n1)
    assert_eq "TP-CLI-12 cache_fallback 1st" "/tmp/cache/cache-${APP_NAME}-${_login}-${_pid}" "${_fb}"
    _fb2=$(printf '%s' "$_out" | sed -n 's/.*"cache_fallback_2":"\([^"]*\)".*/\1/p' | head -n1)
    assert_eq "TP-CLI-12 cache_fallback 2nd" "${CI_HOME}/.cache/cache-${APP_NAME}-${_pid}" "${_fb2}"
    _used=$(printf '%s' "$_out" | sed -n 's/.*"cache_used":"\([^"]*\)".*/\1/p' | head -n1)
    _eff=$(printf '%s' "$_out" | sed -n 's/.*"effective_storage":"\([^"]*\)".*/\1/p' | head -n1)
    assert_eq "TP-CLI-12 cache_used matches effective" "${_eff}" "${_used}"
    if [ -n "$_eff" ] && [ -d "$_eff" ]; then
        t_pass "TP-CLI-12 effective cache directory exists"
    else
        t_fail "TP-CLI-12 effective cache missing: '${_eff:-empty}'"
    fi
    case "${_eff}" in
        /dev/shm/"${APP_NAME}"|/dev/shm/"${APP_NAME}"-*)
            t_fail "TP-CLI-12 effective cache must not be ram-drive project shape: '${_eff}'"
            ;;
        *) t_pass "TP-CLI-12 effective cache is not a ram-drive project shape" ;;
    esac
    case "${_used}" in
        "${_pref}"|"${_fb}"|"${_fb2}")
            t_pass "TP-CLI-12 cache_used is one of this host's tiers"
            ;;
        *) t_fail "TP-CLI-12 cache_used is not a listed tier: '${_used:-empty}'" ;;
    esac
    _err=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" DNS_CLI_CACHE_SKIP=preferred \
        sh "${SCRIPT}" about 2>&1 >/dev/null)
    assert_not_contains "TP-CLI-12 silent cache fallback" "${_err}" "fallback"
    assert_not_contains "TP-CLI-12 silent cache fallback error" "${_err}" "Cannot create cache"
    _skip=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" DNS_CLI_CACHE_SKIP=preferred \
        sh "${SCRIPT}" --json about 2>/dev/null)
    _skip_eff=$(printf '%s' "$_skip" | sed -n 's/.*"effective_storage":"\([^"]*\)".*/\1/p' | head -n1)
    _skip_fb=$(printf '%s' "$_skip" | sed -n 's/.*"cache_fallback":"\([^"]*\)".*/\1/p' | head -n1)
    assert_eq "TP-CLI-12 skipped preferred uses 1st fallback" "${_skip_fb}" "${_skip_eff}"
    _gb=$(env -u MSYSTEM -u DNS_CLI_UNAME_S -u DNS_CLI_UNAME_A HOME="${CI_HOME}" sh "${SCRIPT}" --uname-s MINGW64_NT-10.0 --json about 2>/dev/null)
    _gb_pref=$(printf '%s' "$_gb" | sed -n 's/.*"cache_preferred":"\([^"]*\)".*/\1/p' | head -n1)
    _gb_pid="${_gb_pref##*-}"
    assert_eq "TP-CLI-12 gitbash preferred" "/tmp/cache/cache-${APP_NAME}-${_login}-${_gb_pid}" "${_gb_pref}"
    _gb_fb=$(printf '%s' "$_gb" | sed -n 's/.*"cache_fallback":"\([^"]*\)".*/\1/p' | head -n1)
    assert_eq "TP-CLI-12 gitbash 1st fallback" "${CI_HOME}/AppData/Local/Temp/cache-${APP_NAME}-${_gb_pid}" "${_gb_fb}"
    assert_contains "TP-CLI-12 gitbash json has cache_fallback_2" "${_gb}" '"cache_fallback_2":""'
    _gb_fb2=$(printf '%s' "$_gb" | sed -n 's/.*"cache_fallback_2":"\([^"]*\)".*/\1/p' | head -n1)
    assert_eq "TP-CLI-12 gitbash no 2nd fallback" "" "${_gb_fb2}"
    _mac=$(env -u MSYSTEM -u DNS_CLI_UNAME_S -u DNS_CLI_UNAME_A HOME="${CI_HOME}" sh "${SCRIPT}" --uname-s Darwin --json about 2>/dev/null)
    _mac_pref=$(printf '%s' "$_mac" | sed -n 's/.*"cache_preferred":"\([^"]*\)".*/\1/p' | head -n1)
    _mac_pid="${_mac_pref##*-}"
    assert_eq "TP-CLI-12 mac preferred" "/tmp/cache/cache-${APP_NAME}-${_login}-${_mac_pid}" "${_mac_pref}"
    _mac_fb=$(printf '%s' "$_mac" | sed -n 's/.*"cache_fallback":"\([^"]*\)".*/\1/p' | head -n1)
    assert_eq "TP-CLI-12 mac 1st fallback" "${CI_HOME}/Library/Caches/cache-${APP_NAME}-${_mac_pid}" "${_mac_fb}"
    _mac_fb2=$(printf '%s' "$_mac" | sed -n 's/.*"cache_fallback_2":"\([^"]*\)".*/\1/p' | head -n1)
    assert_eq "TP-CLI-12 mac 2nd fallback" "${CI_HOME}/cache/cache-${APP_NAME}-${_mac_pid}" "${_mac_fb2}"
    _ov=$(env -u MSYSTEM -u DNS_CLI_UNAME_S -u DNS_CLI_UNAME_A HOME="${CI_HOME}" DNS_CLI_CACHE_HOST=linux sh "${SCRIPT}" --uname-s Darwin --json about 2>/dev/null)
    _ov_pref=$(printf '%s' "$_ov" | sed -n 's/.*"cache_preferred":"\([^"]*\)".*/\1/p' | head -n1)
    case "${_ov_pref}" in
        /dev/shm/cache/cache-"${APP_NAME}"-"${_login}"-[0-9]*)
            t_pass "TP-CLI-12 cache-host override wins over --uname-s"
            ;;
        *) t_fail "TP-CLI-12 cache-host override unexpected: '${_ov_pref:-empty}'" ;;
    esac
    _mode=$(stat -c %a "${_eff}" 2>/dev/null || echo "")
    assert_eq "TP-CLI-12 effective cache mode 0700" "700" "${_mode}"
    _hum_l=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" sh "${SCRIPT}" about 2>/dev/null)
    assert_contains "TP-CLI-12 linux about used" "${_hum_l}" "Cache folder used:"
    assert_contains "TP-CLI-12 linux about preferred path" "${_hum_l}" "/dev/shm/cache/cache-${APP_NAME}-${_login}-"
    assert_contains "TP-CLI-12 linux about 2nd path" "${_hum_l}" "/.cache/cache-${APP_NAME}-"
    _hum_gb=$(env -u MSYSTEM -u DNS_CLI_UNAME_S -u DNS_CLI_UNAME_A HOME="${CI_HOME}" sh "${SCRIPT}" --uname-s MINGW64_NT-10.0 about 2>/dev/null)
    assert_contains "TP-CLI-12 gitbash about 1st" "${_hum_gb}" "AppData/Local/Temp/cache-${APP_NAME}-"
    assert_not_contains "TP-CLI-12 gitbash about omits 2nd" "${_hum_gb}" "Cache folder (2nd fallback)"
    _hum_mac=$(env -u MSYSTEM -u DNS_CLI_UNAME_S -u DNS_CLI_UNAME_A HOME="${CI_HOME}" sh "${SCRIPT}" --uname-s Darwin about 2>/dev/null)
    assert_contains "TP-CLI-12 mac about 1st" "${_hum_mac}" "Library/Caches/cache-${APP_NAME}-"
    assert_contains "TP-CLI-12 mac about 2nd path" "${_hum_mac}" "Cache folder (2nd fallback): ${CI_HOME}/cache/cache-${APP_NAME}-"
    assert_contains "TP-CLI-12 util_mktemp refuses dollar-dollar names" "$(cat "${SCRIPT}")" 'util_mktemp: refuse predictable'

    # TP-CLI-28 scratch when mktemp is absent stays under the cache folder.
    _lib=$(mktemp "${CI_HOME}/dns-cli-lib.XXXXXX") || _lib=""
    if [ -n "${_lib}" ]; then
        awk '
            /^app_main "\$@"$/ { print "# app_main stripped"; next }
            { print }
        ' "${SCRIPT}" > "${_lib}"
        _leaf=$(HOME="${CI_HOME}" sh -c '. "$1"; util_mktemp tmp' sh "${_lib}" 2>/dev/null) || _leaf=""
        case "${_leaf}" in
            /dev/shm/cache/cache-${APP_NAME}-*-*/${APP_NAME}.tmp.*)
                t_pass "TP-CLI-28 scratch file is under the cache leaf"
                ;;
            *)
                t_fail "TP-CLI-28 scratch file unexpected: ${_leaf:-empty}"
                ;;
        esac
        if [ -n "${_leaf}" ] && [ -f "${_leaf}" ]; then
            rm -f "${_leaf}"
        fi
        _dollars=$(printf '%s%s' '$' '$')
        _bad=$(HOME="${CI_HOME}" sh -c '. "$1"; util_mktemp "$2"' sh "${_lib}" "x${_dollars}y" 2>&1 >/dev/null) || true
        assert_contains "TP-CLI-28 refuses a dollar file name" "${_bad}" "refuse predictable"
        _fb=$(HOME="${CI_HOME}" DNS_CLI_MKTEMP_BIN= sh -c '. "$1"; util_mktemp tmp' sh "${_lib}" 2>/dev/null) || _fb=""
        case "${_fb}" in
            /dev/shm/cache/cache-${APP_NAME}-*-*/${APP_NAME}.tmp.*)
                _base=${_fb##*/}
                case "${_base}" in
                    *'$$'*)
                        t_fail "TP-CLI-28 absent mktemp uses a dollar name: ${_base}"
                        ;;
                    *)
                        _mode=$(stat -c '%a' "${_fb}" 2>/dev/null || echo "")
                        assert_eq "TP-CLI-28 absent mktemp mode 0600" "600" "${_mode}"
                        ;;
                esac
                ;;
            *)
                t_fail "TP-CLI-28 absent mktemp unexpected: ${_fb:-empty}"
                ;;
        esac
        if [ -n "${_fb}" ] && [ -f "${_fb}" ]; then
            rm -f "${_fb}"
        fi
        _dir=$(HOME="${CI_HOME}" DNS_CLI_MKTEMP_BIN= sh -c 'umask 0177; . "$1"; util_mktemp_dir' sh "${_lib}" 2>/dev/null) || _dir=""
        case "${_dir}" in
            /dev/shm/cache/cache-${APP_NAME}-*-*/${APP_NAME}-work.*)
                _dmode=$(stat -c '%a' "${_dir}" 2>/dev/null || echo "")
                assert_eq "TP-CLI-28 scratch directory mode 0700" "700" "${_dmode}"
                if [ -x "${_dir}" ] && [ -w "${_dir}" ]; then
                    t_pass "TP-CLI-28 scratch directory is searchable"
                else
                    t_fail "TP-CLI-28 scratch directory is not searchable: ${_dir}"
                fi
                ;;
            *)
                t_fail "TP-CLI-28 scratch directory unexpected: ${_dir:-empty}"
                ;;
        esac
        if [ -n "${_dir}" ] && [ -d "${_dir}" ]; then
            chmod 0700 "${_dir}" 2>/dev/null || true
            rmdir "${_dir}" 2>/dev/null || rm -rf "${_dir}" 2>/dev/null || true
        fi
        rm -f "${_lib}"
    else
        t_fail "TP-CLI-28 could not stage a library copy"
    fi

    # TP-CLI-17 persistency folder + about cache labels
    _persist=$(printf '%s' "$_out" | sed -n 's/.*"persistence_storage":"\([^"]*\)".*/\1/p' | head -n1)
    assert_eq "TP-CLI-17 persistency folder path" "${CI_HOME}/.local/${APP_NAME}" "${_persist}"
    if [ -n "${_persist}" ] && [ -d "${_persist}" ]; then
        t_pass "TP-CLI-17 persistency folder exists"
    else
        t_fail "TP-CLI-17 persistency folder missing: '${_persist:-empty}'"
    fi
    case "${_persist}" in
        */.local/bin|*/.local/bin/) t_fail "TP-CLI-17 persistency must not be USER_BIN" ;;
        */.local/vaults/*) t_fail "TP-CLI-17 persistency must not be vault" ;;
        *) t_pass "TP-CLI-17 persistency is not bin or vault" ;;
    esac
    _hum=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" sh "${SCRIPT}" about 2>/dev/null)
    assert_contains "TP-CLI-17 human Cache folder used" "$_hum" "Cache folder used:"
    assert_contains "TP-CLI-17 human Cache folder preferred" "$_hum" "Cache folder (preferred):"
    assert_contains "TP-CLI-17 human Cache folder 1st fallback" "$_hum" "Cache folder (1st fallback):"
    assert_contains "TP-CLI-17 human Cache folder 2nd fallback" "$_hum" "Cache folder (2nd fallback):"
    assert_contains "TP-CLI-17 human Persistence storage" "$_hum" "Persistence storage:"
    assert_not_contains "TP-CLI-17 no Storage (effective) label" "$_hum" "Storage (effective)"
    assert_not_contains "TP-CLI-17 no Storage (fallback) label" "$_hum" "Storage (fallback)"
    assert_not_contains "TP-CLI-17 no single Cache folder (fallback) label" "$_hum" "Cache folder (fallback):"

    # TP-CLI-25 prompt_ask / prompt_secret assign PROMPT_ASK_VALUE in this shell.
    # TP-CLI-27: no command substitution of a prompt helper (comments may name the ban).
    _src=$(cat "${SCRIPT}")
    assert_contains "TP-CLI-25 prompt_ask assigns PROMPT_ASK_VALUE" "${_src}" 'PROMPT_ASK_VALUE="${default}"'
    assert_contains "TP-CLI-25 prompt_secret assigns PROMPT_ASK_VALUE" "${_src}" 'PROMPT_ASK_VALUE="${_ps_ans}"'
    assert_contains "TP-CLI-25 vault copies PROMPT_ASK_VALUE" "${_src}" 'CFV_USER_ID="${PROMPT_ASK_VALUE}"'
    assert_contains "TP-CLI-25 prompt_ask warning" "${_src}" 'do-not-capture-read'
    assert_contains "TP-CLI-25 persistency ensure not captured in app_main" "${_src}" 'util_ensure_persistent_storage'
    assert_not_contains "TP-CLI-25 app_main does not capture persistency out_die" "${_src}" 'PERSISTENT_STORAGE_DIR=$(util_resolve_persistent_storage)'
    _cap=$(grep -nE '^[^#]*\$\(prompt_' "${SCRIPT}" || true)
    if [ -n "${_cap}" ]; then
        t_fail "TP-CLI-27 captured prompt helper: ${_cap}"
    else
        t_pass "TP-CLI-27 no command substitution of prompt helpers"
    fi
    _bt=$(grep -nE '^[^#]*`prompt_' "${SCRIPT}" || true)
    if [ -n "${_bt}" ]; then
        t_fail "TP-CLI-27 backtick prompt helper: ${_bt}"
    else
        t_pass "TP-CLI-27 no backtick prompt helper"
    fi

    # TP-CLI-26 persistency mkdir fail-closes the parent (no version after ERROR)
    _lock="${CI_HOME}/.local"
    mkdir -p "${_lock}"
    rm -rf "${CI_HOME}/.local/${APP_NAME}"
    chmod a-w "${_lock}"
    _err=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" sh "${SCRIPT}" version 2>&1 >/dev/null)
    _ec=$?
    chmod u+w "${_lock}"
    assert_eq "TP-CLI-26 persistency fail-close exit 1" 1 "${_ec}"
    assert_contains "TP-CLI-26 persistency ERROR names folder" "${_err}" "Cannot create persistency folder"
    assert_contains "TP-CLI-26 persistency ERROR names parent" "${_err}" "${_lock}"
    assert_contains "TP-CLI-26 persistency ERROR Next chown" "${_err}" "Next: as root, chown"
    assert_not_contains "TP-CLI-26 persistency fail-close no version INFO" "${_err}" "dns-cli version"

    ci_cleanup_env

    # TP-CLI-13 trimmed parent domain / sudoers-manager extras fail closed
    for _verb in backup restore print-sudoers-install-script remove-project-sudoers; do
        _err=$(sh "${SCRIPT}" "${_verb}" 2>&1 >/dev/null)
        _ec=$?
        assert_eq "TP-CLI-13 ${_verb} exit 1" 1 "$_ec"
        assert_contains "TP-CLI-13 ${_verb} unknown" "$_err" "Unknown command"
    done

}
