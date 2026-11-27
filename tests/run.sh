#!/bin/sh
# =============================================================================
# tests/run.sh — CI entrypoint for dns-cli
# =============================================================================
#
# GENERAL PURPOSE:
# Run the product test suite offline-friendly, isolated HOME, no public network.
# One run_test_* is one subject. A subject name runs that subject alone.
#
# Usage:
#   ./tests/run.sh
#   sh tests/run.sh
#   sh tests/run.sh uname
# Subjects: cli, menu, actor, docs, fence, uname, language, lifecycle, vault,
# dns, ip, approver, lpu, request, all.
#
# Exit 0 when all assertions pass; 1 when any fail; 2 when the ship unit
# is missing or the subject name is unknown.
# =============================================================================

set -u

TESTS_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "${TESTS_ROOT}/.." && pwd)
export TESTS_ROOT REPO_ROOT
SCRIPT="${REPO_ROOT}/src/dns-cli"
export SCRIPT
APP_NAME="dns-cli"
export APP_NAME

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

# Pin English so an operator language file cannot flip board asserts.
# tests/test_language.sh unsets this when the saved file must win.
export DNS_CLI_LANG=en

# shellcheck source=test_cli.sh
. "${TESTS_ROOT}/test_cli.sh"
# shellcheck source=test_menu.sh
. "${TESTS_ROOT}/test_menu.sh"
# shellcheck source=test_actor.sh
. "${TESTS_ROOT}/test_actor.sh"
# shellcheck source=test_docs.sh
. "${TESTS_ROOT}/test_docs.sh"
# shellcheck source=test_fence.sh
. "${TESTS_ROOT}/test_fence.sh"
# shellcheck source=test_uname.sh
. "${TESTS_ROOT}/test_uname.sh"
# shellcheck source=test_language.sh
. "${TESTS_ROOT}/test_language.sh"
# shellcheck source=test_local_lifecycle.sh
. "${TESTS_ROOT}/test_local_lifecycle.sh"
# shellcheck source=test_cf_vault.sh
. "${TESTS_ROOT}/test_cf_vault.sh"
# shellcheck source=test_cf_dns.sh
. "${TESTS_ROOT}/test_cf_dns.sh"
# shellcheck source=test_cf_ip.sh
. "${TESTS_ROOT}/test_cf_ip.sh"
# shellcheck source=test_cf_approver.sh
. "${TESTS_ROOT}/test_cf_approver.sh"
# shellcheck source=test_cf_lpu.sh
. "${TESTS_ROOT}/test_cf_lpu.sh"
# shellcheck source=test_cf_request.sh
. "${TESTS_ROOT}/test_cf_request.sh"

PASS=0
FAIL=0
SKIP=0

_cleanup() {
    ci_cleanup_env 2>/dev/null || true
}
trap _cleanup EXIT INT HUP TERM

printf 'dns-cli CI tests\n'
printf 'script: %s\n' "${SCRIPT}"

if [ ! -f "${SCRIPT}" ]; then
    printf 'ERROR: ship unit missing: %s\n' "${SCRIPT}" >&2
    exit 2
fi
if [ ! -x "${SCRIPT}" ]; then
    chmod +x "${SCRIPT}" 2>/dev/null || true
fi

case "${1:-all}" in
    all)
        run_test_cli
        run_test_menu
        run_test_actor
        run_test_docs
        run_test_fence
        run_test_uname
        run_test_language
        run_test_local_lifecycle
        run_test_cf_vault
        run_test_cf_dns
        run_test_cf_ip
        run_test_cf_approver
        run_test_cf_lpu
        run_test_cf_request
        ;;
    cli) run_test_cli ;;
    menu) run_test_menu ;;
    actor) run_test_actor ;;
    docs) run_test_docs ;;
    fence) run_test_fence ;;
    uname) run_test_uname ;;
    language) run_test_language ;;
    lifecycle) run_test_local_lifecycle ;;
    vault) run_test_cf_vault ;;
    dns) run_test_cf_dns ;;
    ip) run_test_cf_ip ;;
    approver) run_test_cf_approver ;;
    lpu) run_test_cf_lpu ;;
    request) run_test_cf_request ;;
    *)
        printf 'Unknown test subject: %s\n' "${1}" >&2
        printf 'Use: all, cli, menu, actor, docs, fence, uname, language, lifecycle, vault, dns, ip, approver, lpu, request\n' >&2
        exit 2
        ;;
esac

printf '\n== summary ==\n'
printf 'PASS=%s FAIL=%s SKIP=%s\n' "${PASS}" "${FAIL}" "${SKIP}"

if [ "${FAIL}" -gt 0 ]; then
    printf 'RESULT: FAILED\n' >&2
    exit 1
fi

printf 'RESULT: OK\n'
exit 0
