# =============================================================================
# tests/test_fence.sh — dest fence testers and prevention catalog
# =============================================================================
# Primary REQs: requirement-incorrect-json-format,
# requirement-approval-fencing-condition, requirement-privilege-prevention-set
# TP family: TP-FENCE-*, TP-PREV-01
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

run_test_fence() {
    t_header "fence and prevention (TP-FENCE / TP-PREV)"

    # TP-FENCE-08 — Type 0 test-json-format (no queue)
    _tf=$(mktemp)
    printf '%s\n' '{"schema_version":1,"purpose":"Add A","subject":"alice","action":"add","submit_app":"dns-cli","submit_version":"1.12.0","domain_id":"example.com","subdomain":"www","ipv4":"8.8.8.8"}' >"${_tf}"
    _out=$(sh "${SCRIPT}" test-json-format --file "${_tf}" 2>/dev/null)
    _ec=$?
    assert_eq "TP-FENCE-08 dest-legal JSON exit 0" 0 "${_ec}"
    assert_contains "TP-FENCE-08 dest-legal message" "${_out}" "dest-legal"
    printf '%s\n' '{"schema_version":1,"purpose":"Add A","subject":"alice","action":"add","domain_id":"example.com","subdomain":"www","ipv4":"8.8.8.8"}' >"${_tf}"
    _err=$(sh "${SCRIPT}" test-json-format --file "${_tf}" 2>&1)
    _ec=$?
    assert_eq "TP-FENCE-16 missing submit_app exit 1" 1 "${_ec}"
    assert_contains "TP-FENCE-16 missing submit_app words" "${_err}" "submit_app"
    printf '%s\n' '{"schema_version":1,"purpose":"Add A","subject":"alice","action":"add","submit_app":"other-cli","submit_version":"9.9.9","domain_id":"example.com","subdomain":"www","ipv4":"8.8.8.8"}' >"${_tf}"
    _out=$(sh "${SCRIPT}" test-json-format --file "${_tf}" 2>/dev/null)
    _ec=$?
    assert_eq "TP-FENCE-17 sibling submit_app exit 0" 0 "${_ec}"
    assert_contains "TP-FENCE-17 sibling dest-legal" "${_out}" "dest-legal"
    printf '%s\n' '{"schema_version":1,"purpose":"Add A","subject":"alice","action":"add","submit_app":"dns-cli","submit_version":"1.12.0","domain_id":"example.com","subdomain":"www","ipv4":"8.8.8.8","token":"no"}' >"${_tf}"
    _out=$(sh "${SCRIPT}" test-json-format --file "${_tf}" 2>/dev/null)
    _ec=$?
    if [ "${_ec}" -ne 0 ]; then
        t_pass "TP-FENCE-08 unknown key / token fails closed"
    else
        t_fail "TP-FENCE-08 expected nonzero exit on dest-illegal JSON"
    fi
    rm -f "${_tf}"

    # TP-FENCE-09..15 — Type 0 fence-test (closed dest fence list; local test folder)
    _ftdir="${TESTS_ROOT}/fixtures/fence-test"
    _fx="${_ftdir}/pass/20260821-alice-add-1.json"
    _out=$(sh "${SCRIPT}" --json fence-test --file "${_fx}" 2>/dev/null)
    _ec=$?
    assert_eq "TP-FENCE-09 golden --file exit 0" 0 "${_ec}"
    assert_contains "TP-FENCE-09 no dest fence" "${_out}" "No dest fence matched"
    assert_contains "TP-FENCE-09 command fence-test" "${_out}" '"command":"fence-test"'
    _err=$(sh "${SCRIPT}" fence-test --file "${_ftdir}/match/not-object.json" 2>&1)
    _ec=$?
    assert_eq "TP-FENCE-10 not-object exit 1" 1 "${_ec}"
    assert_contains "TP-FENCE-10 not-object words" "${_err}" "not a JSON object"
    _out=$(sh "${SCRIPT}" --json fence-test --dir "${_ftdir}/pass" 2>/dev/null)
    _ec=$?
    assert_eq "TP-FENCE-11 pass corpus exit 0" 0 "${_ec}"
    assert_contains "TP-FENCE-11 pass corpus files" "${_out}" '"files":"2"'
    _out=$(sh "${SCRIPT}" --json fence-test --dir "${_ftdir}/match" --expect-match 2>/dev/null)
    _ec=$?
    assert_eq "TP-FENCE-12 match corpus --expect-match exit 0" 0 "${_ec}"
    assert_contains "TP-FENCE-12 all matched" "${_out}" "all matched a dest fence"
    _err=$(sh "${SCRIPT}" fence-test --dir "${_ftdir}/pass" --file "${_fx}" 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-FENCE-13 xor --file and --dir exit 1" 1 "${_ec}"
    assert_contains "TP-FENCE-13 xor words" "${_err}" "not both --file and --dir"
    assert_contains "TP-FENCE-13 Next running ship unit" "${_err}" "${SCRIPT} fence-test --file"
    assert_not_contains "TP-FENCE-13 Next not global install" "${_err}" "/usr/local/bin/dns-cli"
    _err=$(sh "${SCRIPT}" fence-test --expect-match --file "${_fx}" 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-FENCE-14 --expect-match needs --dir exit 1" 1 "${_ec}"
    assert_contains "TP-FENCE-14 expect-match words" "${_err}" "only valid with --dir"
    _help=$(sh "${SCRIPT}" help 2>/dev/null)
    assert_contains "TP-FENCE-15 testers heading" "${_help}" "Unit test (local test folder; Type 0 — test-purpose)"
    assert_contains "TP-FENCE-15 fence-test listed" "${_help}" "fence-test"

    # TP-PREV-01 — prevention catalog exists and keeps Type 2 open
    _prev="${REPO_ROOT}/docs/requirements/requirement-privilege-prevention-set.md"
    if grep -q 'OPEN-T2' "${_prev}" && grep -q 'PREV-SUDOERS-D' "${_prev}"; then
        t_pass "TP-PREV-01 prevention catalog names OPEN-T2 and PREV-SUDOERS-D"
    else
        t_fail "TP-PREV-01 missing OPEN-T2 / PREV-SUDOERS-D"
    fi
}
