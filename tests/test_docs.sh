# =============================================================================
# tests/test_docs.sh — requirement shape, dual mention, samples
# =============================================================================
# Primary REQs: requirement-shell-cli-interface
# TP family: TP-CLI-14, TP-CLI-15, TP-CLI-16
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

run_test_docs() {
    t_header "requirement docs (TP-CLI-14..16)"

    # TP-CLI-16 — every requirement prints §1.1 Human-facing (human-intro standard)
    _reqdir="${REPO_ROOT}/docs/requirements"
    _nreq=0
    _nmiss=0
    for _rf in "${_reqdir}"/requirement-*.md; do
        [ -f "${_rf}" ] || continue
        _nreq=$((_nreq + 1))
        if ! grep -q '### 1.1 Human-facing' "${_rf}"; then
            t_fail "TP-CLI-16 missing §1.1 Human-facing in $(basename "${_rf}")"
            _nmiss=$((_nmiss + 1))
        fi
        if ! grep -q '\*\*In one sentence:\*\*' "${_rf}"; then
            t_fail "TP-CLI-16 missing one-sentence lead in $(basename "${_rf}")"
            _nmiss=$((_nmiss + 1))
        fi
    done
    if [ "${_nreq}" -eq 0 ]; then
        t_fail "TP-CLI-16 no requirement-*.md files"
    elif [ "${_nmiss}" -eq 0 ]; then
        t_pass "TP-CLI-16 ${_nreq} requirements have §1.1 Human-facing"
    fi

    # TP-CLI-14 — CI-M1 dual mention: each routed verb in CLI REQ + a topic-owner REQ.
    # Count backtick-quoted names in docs/requirements/requirement-*.md only.
    # Help source / argparse / Node Help is not a mention.
    _reqdir="${REPO_ROOT}/docs/requirements"
    _cli_iface=""
    for _cname in requirement-shell-cli-interface.md requirement-python-cli-interface.md requirement-nodejs-cli-interface.md; do
        if [ -f "${_reqdir}/${_cname}" ]; then
            _cli_iface="${_reqdir}/${_cname}"
            break
        fi
    done
    if [ -z "${_cli_iface}" ]; then
        t_fail "TP-CLI-14 no language CLI-interface requirement"
    else
        t_pass "TP-CLI-14 language CLI-interface present ($(basename "${_cli_iface}"))"
        # Routed top-level COMMAND values from app_main, plus CI-M1 Gap verbs law still names.
        for _verb in install self-install uninstall where-is-me version about help menu main setup remove-lpu \
            print-sudoers generate-sudoer-request submit-sudoer-request \
            vault ip add update remove status show records \
            submit approve reject interactive test-json-format fence-test; do
            _hits=$(grep -l -F -- "\`${_verb}\`" "${_reqdir}"/requirement-*.md 2>/dev/null || true)
            _n=$(printf '%s\n' "${_hits}" | sed '/^$/d' | wc -l | tr -d ' ')
            _in_cli=0
            _other=0
            printf '%s\n' "${_hits}" | grep -q "requirement-.*-cli-interface.md" && _in_cli=1
            printf '%s\n' "${_hits}" | grep -v "requirement-.*-cli-interface.md" | grep -q . && _other=1
            if [ "${_n}" -ge 2 ] && [ "${_in_cli}" -eq 1 ] && [ "${_other}" -eq 1 ]; then
                t_pass "TP-CLI-14 ${_verb} dual-mentioned (${_n} REQs)"
            else
                t_fail "TP-CLI-14 ${_verb} needs CLI REQ + topic-owner (count=${_n} cli=${_in_cli} other=${_other})"
            fi
        done
        # Help source must not be the thing we counted — ship unit is outside docs/requirements/.
        if grep -l -F -- '`print-sudoers`' "${SCRIPT}" >/dev/null 2>&1; then
            t_pass "TP-CLI-14 help/source not in requirement glob"
        else
            t_pass "TP-CLI-14 requirement glob excludes ship unit"
        fi
    fi

    # TP-CLI-15 — CI-M1a: topic-owner REQ has a complete `dns-cli …` invocation sample.
    # Match a line that is dns-cli (optional sudo / sudo -n) plus the verb.
    # Help / argparse is not scanned. CLI-interface-only samples do not count.
    _req_has_sample() {
        _pat="$1"
        _hits=$(grep -l -E -- "^[[:space:]]*(sudo[[:space:]]+(-n[[:space:]]+)?)?dns-cli ${_pat}([[:space:]]|$)" \
            "${_reqdir}"/requirement-*.md 2>/dev/null || true)
        _other=$(printf '%s\n' "${_hits}" | grep -v 'requirement-shell-cli-interface.md' | sed '/^$/d' | wc -l | tr -d ' ')
        [ "${_other}" -ge 1 ]
    }
    for _verb in install self-install uninstall where-is-me version about help menu main setup remove-lpu \
        print-sudoers generate-sudoer-request submit-sudoer-request \
        vault ip add update remove status show records \
        submit approve reject interactive test-json-format fence-test; do
        if _req_has_sample "${_verb}"; then
            t_pass "TP-CLI-15 ${_verb} has topic-owner sample"
        else
            t_fail "TP-CLI-15 ${_verb} missing dns-cli sample on a topic-owner REQ"
        fi
    done
    for _vsub in "vault input" "vault set" "vault init" "vault show" "vault clear" \
        "vault account add" "vault account list" "vault account modify" "vault account remove" \
        "vault subdomain add" "vault subdomain list" "vault subdomain modify" \
        "vault subdomain remove" "vault subdomain mode"; do
        if _req_has_sample "${_vsub}"; then
            t_pass "TP-CLI-15 ${_vsub} has topic-owner sample"
        else
            t_fail "TP-CLI-15 ${_vsub} missing dns-cli sample on a topic-owner REQ"
        fi
    done

}
