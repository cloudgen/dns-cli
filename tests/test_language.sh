# =============================================================================
# tests/test_language.sh — display language (menu 7, rows 71-98)
# =============================================================================
# Primary REQ: requirement-shell-cli-language
# TP family: TP-LANG-*
# The suite pins DNS_CLI_LANG=en. This subject unsets it when the file must
# win, then exports en again so later subjects stay pinned.
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

# Menu with the suite language pin removed so the file can win.
lang_menu() {
    printf '%s\n' "$@" | HOME="${CI_HOME}" TTY=1 env -u DNS_CLI_LANG \
        sh "${SCRIPT}" 2>&1
}

run_test_language() {
    t_header "Display language (TP-LANG)"
    require_cmd sh
    require_cmd grep
    require_cmd awk

    ci_isolated_env
    _langf="${CI_HOME}/.local/${APP_NAME}/language"

    _out=$(lang_menu 7 0 9)
    _ec=$?
    assert_eq "TP-LANG-01 open language then Back exit 0" 0 "${_ec}"
    assert_contains "TP-LANG-01 front language row" "${_out}" "7. language:"
    assert_contains "TP-LANG-01 front language long" "${_out}" "display language for this menu"
    assert_contains "TP-LANG-01 row 71" "${_out}" "71. English:"
    assert_contains "TP-LANG-01 English long" "${_out}" "use English for this menu"
    assert_contains "TP-LANG-01 row 72 is Simplified Chinese" "${_out}" "72. 简体中文:"
    assert_contains "TP-LANG-01 row 72 long" "${_out}" "use 简体中文 for this menu"
    assert_contains "TP-LANG-01 row 98" "${_out}" "98. Magyar:"
    assert_contains "TP-LANG-01 Magyar long" "${_out}" "use Magyar for this menu"
    assert_contains "TP-LANG-01 Back" "${_out}" "0. Back"
    assert_not_contains "TP-LANG-01 no row 70" "${_out}" "70. "
    assert_not_contains "TP-LANG-01 no row 99" "${_out}" "99. "
    assert_not_contains "TP-LANG-01 no Suomi" "${_out}" "Suomi"
    assert_not_contains "TP-LANG-01 no Finnish" "${_out}" "Finnish"
    assert_file_missing "TP-LANG-01 Back does not write language" "${_langf}"

    _out=$(lang_menu 7 "" 0 9)
    assert_contains "TP-LANG-01 empty line stays invalid" "${_out}" "Next: enter 71-98, 0 back, or a listed language name."
    assert_file_missing "TP-LANG-01 empty line does not write" "${_langf}"

    _out=$(lang_menu 7 nope 0 9)
    assert_contains "TP-LANG-01 bogus pick warns" "${_out}" "Next: enter 71-98, 0 back, or a listed language name."
    assert_file_missing "TP-LANG-01 bogus pick does not write" "${_langf}"

    _out=$(lang_menu 7 9 0 9)
    _ec=$?
    assert_eq "TP-LANG-01 language 9 then Back exit 0" 0 "${_ec}"
    assert_contains "TP-LANG-01 digit 9 on the language board is invalid" "${_out}" "Next: enter 71-98, 0 back, or a listed language name."
    assert_file_missing "TP-LANG-01 digit 9 does not write" "${_langf}"
    _n71=$(printf '%s\n' "${_out}" | grep -c '71. English:' || true)
    assert_eq "TP-LANG-01 invalid 9 reprints the language board" "2" "${_n71}"

    _out=$(lang_menu 7 72 9)
    _ec=$?
    assert_eq "TP-LANG-02 choose Simplified Chinese exit 0" 0 "${_ec}"
    assert_contains "TP-LANG-02 saved line" "${_out}" "已保存这个菜单的语言。"
    assert_contains "TP-LANG-02 front redraws" "${_out}" "1. DNS 功能:"
    assert_contains "TP-LANG-02 prompt" "${_out}" "选择: "
    _lang=$(head -n 1 "${_langf}" | tr -d '\r')
    assert_eq "TP-LANG-02 file is zh-Hans" "zh-Hans" "${_lang}"
    _mode=$(stat -c '%a' "${_langf}" 2>/dev/null || stat -f '%OLp' "${_langf}")
    assert_eq "TP-LANG-02 language file mode 600" "600" "${_mode}"

    _out=$(lang_menu 9)
    assert_contains "TP-LANG-02 next run reads the file" "${_out}" "1. DNS 功能:"
    assert_not_contains "TP-LANG-02 next run is not the English row" "${_out}" "1. DNS Features:"

    _out=$(printf '%s\n' 9 | HOME="${CI_HOME}" TTY=1 DNS_CLI_LANG=en sh "${SCRIPT}" 2>&1)
    assert_contains "TP-LANG-02 DNS_CLI_LANG overrides the file" "${_out}" "1. DNS Features:"
    _lang=$(head -n 1 "${_langf}" | tr -d '\r')
    assert_eq "TP-LANG-02 DNS_CLI_LANG does not rewrite the file" "zh-Hans" "${_lang}"

    _out=$(printf '%s\n' 9 | HOME="${CI_HOME}" TTY=1 DNS_CLI_LANG=fi sh "${SCRIPT}" 2>&1)
    assert_contains "TP-LANG-02 fi does not override the file" "${_out}" "1. DNS 功能:"

    printf '%s\n' 'nope' > "${_langf}"
    _out=$(lang_menu 9)
    assert_contains "TP-LANG-02 unrecognized file is English" "${_out}" "1. DNS Features:"
    _lang=$(head -n 1 "${_langf}" | tr -d '\r')
    assert_eq "TP-LANG-02 unrecognized file is left as written" "nope" "${_lang}"

    _out=$(DNS_CLI_LANG=en sh "${SCRIPT}" help 2>/dev/null)
    assert_contains "TP-LANG-03 English help says Usage" "${_out}" "Usage:"
    _out=$(DNS_CLI_LANG=en sh "${SCRIPT}" about 2>/dev/null)
    assert_contains "TP-LANG-03 English about title" "${_out}" "About / Diagnostics"

    _out=$(DNS_CLI_LANG=zh-Hans sh "${SCRIPT}" help 2>&1)
    assert_contains "TP-LANG-03 zh-Hans help says 用法" "${_out}" "用法:"
    assert_not_contains "TP-LANG-03 zh-Hans help is not Usage" "${_out}" "Usage:"
    _out=$(DNS_CLI_LANG=zh-Hans sh "${SCRIPT}" about 2>/dev/null)
    assert_contains "TP-LANG-03 zh-Hans about title" "${_out}" "关于 / 诊断"
    assert_not_contains "TP-LANG-03 zh-Hans about is not the English title" "${_out}" "About / Diagnostics"

    _err=$(sh "${SCRIPT}" language 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-LANG-03 language is not a verb exit 1" 1 "${_ec}"
    assert_contains "TP-LANG-03 language is unknown" "${_err}" "Unknown command"

    _body=$(awk '/^app_menu_text\(\)/{p=1} /^app_lang_token_kind\(\)/{p=0} p' "${SCRIPT}")
    if printf '%s\n' "${_body}" | grep -q 'read'; then
        t_fail "TP-LANG-03 app_menu_text contains lowercase read"
    else
        t_pass "TP-LANG-03 app_menu_text has no lowercase read"
    fi

    export DNS_CLI_LANG=en
    ci_cleanup_env
    unset _out _ec _lang _mode _langf _n71 _body _err
}
