# =============================================================================
# tests/test_menu.sh — numbered boards
# =============================================================================
# Primary REQs: requirement-shell-cli-default-interaction,
# requirement-shell-cli-zero-arguments
# TP family: TP-CLI-18..24
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

run_test_menu() {
    t_header "numbered menu (TP-CLI-18..24)"

    # TP-CLI-18 main-menu header is APP_NAME(VERSION) - SHORT_DESC;
    # TTY bold name / italic version / light-gray italic explain
    : "${APP_VERSION:=${PRODUCT_VERSION}}"
    _short_desc=$(sed -n 's/.*APP_DESC:=\([^}]*\).*/\1/p' "${SCRIPT}" | head -n1)
    : "${_short_desc:=Cloudflare DNS CLI (vault + IPv4 A records)}"
    _esc=$(printf '\033')
    _out=$(printf '99\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-18 TTY menu exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-18 header APP_NAME(APP_VERSION) - SHORT_DESC" "$_plain" "${APP_NAME}(${APP_VERSION}) - ${_short_desc}"
    assert_not_contains "TP-CLI-18 no frozen board title" "$_plain" "numbered list of live commands"
    assert_contains "TP-CLI-18 bold SGR 1" "$_out" "${_esc}[1m"
    assert_contains "TP-CLI-18 italic SGR 3" "$_out" "${_esc}[3m"
    assert_contains "TP-CLI-18 light-gray italic SGR 3;37" "$_out" "${_esc}[3;37m"
    assert_contains "TP-CLI-18 DNS Features first" "$_plain" "1. DNS Features: Daily DNS work"
    assert_contains "TP-CLI-18 family sudoers" "$_plain" "5. sudoers: Grant and drafts"
    assert_contains "TP-CLI-18 family self-management" "$_plain" "6. self-management: Self-install, uninstall, where-is-me"
    assert_contains "TP-CLI-18 family language" "$_plain" "7. language: display language for this menu"
    assert_contains "TP-CLI-18 Exit 9" "$_plain" "9. Exit"
    assert_not_contains "TP-CLI-18 no vault on main" "$_plain" "vault:"
    assert_not_contains "TP-CLI-18 no ip on main" "$_plain" "2. ip:"
    assert_not_contains "TP-CLI-18 no generate on main" "$_plain" "generate-sudoer-request:"
    assert_not_contains "TP-CLI-18 no print-sudoers on main" "$_plain" "print-sudoers:"
    assert_not_contains "TP-CLI-18 no submit-sudoer on main" "$_plain" "submit-sudoer-request:"
    assert_not_contains "TP-CLI-18 no remove-lpu on main" "$_plain" "remove-lpu:"
    assert_not_contains "TP-CLI-18 no install row" "$_plain" "install:"
    assert_not_contains "TP-CLI-18 no version row" "$_plain" "version:"
    assert_not_contains "TP-CLI-18 no help row" "$_plain" "help:"
    assert_not_contains "TP-CLI-18 no test-json-format row" "$_plain" "test-json-format:"
    assert_not_contains "TP-CLI-18 no setup row" "$_plain" "setup:"
    _out=$(sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-18 off-TTY menu exit 0" 0 "$_ec"
    assert_contains "TP-CLI-18 off-TTY menu is help" "$_out" "Usage:"
    _out=$(sh "${SCRIPT}" --json menu 2>/dev/null)
    assert_contains "TP-CLI-18 off-TTY menu --json" "$_out" '"type":"success"'
    _out=$(printf '9\n' | TTY=1 sh "${SCRIPT}" --json menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-18 TTY --json menu exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-18 TTY --json menu ignores json" "$_plain" "1. DNS Features: Daily DNS work"
    assert_not_contains "TP-CLI-18 TTY --json menu is not JSON help" "$_plain" '"type":"success"'
    _out=$(printf '9\n' | TTY=1 sh "${SCRIPT}" main 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-18 TTY main exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-18 TTY main same board" "$_plain" "1. DNS Features: Daily DNS work"
    assert_contains "TP-CLI-18 TTY main Exit 9" "$_plain" "9. Exit"

    # TP-CLI-19 TTY empty argv draws the same numbered main menu as `menu`
    _out=$(printf '9\n' | TTY=1 sh "${SCRIPT}" 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-19 TTY empty argv exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-19 header APP_NAME(APP_VERSION) - SHORT_DESC" "$_plain" "${APP_NAME}(${APP_VERSION}) - ${_short_desc}"
    assert_contains "TP-CLI-19 DNS Features first" "$_plain" "1. DNS Features: Daily DNS work"
    assert_contains "TP-CLI-19 family sudoers" "$_plain" "5. sudoers: Grant and drafts"
    assert_contains "TP-CLI-19 family self-management" "$_plain" "6. self-management: Self-install, uninstall, where-is-me"
    assert_contains "TP-CLI-19 family language" "$_plain" "7. language: display language for this menu"
    assert_contains "TP-CLI-19 Exit 9" "$_plain" "9. Exit"
    assert_contains "TP-CLI-19 light-gray italic SGR 3;37" "$_out" "${_esc}[3;37m"
    assert_not_contains "TP-CLI-19 TTY empty argv is not help dump" "$_plain" "Usage:"

    # TP-CLI-20 sudoers family submenu: prefix 51-53, 56; Back 0; no Exit row
    _out=$(printf '5\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-20 TTY submenu back exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-20 submenu title" "$_plain" "sudoers (grant and drafts)"
    assert_contains "TP-CLI-20 submenu generate row" "$_plain" "51. generate-sudoer-request:"
    assert_contains "TP-CLI-20 submenu submit row" "$_plain" "52. submit-sudoer-request:"
    assert_contains "TP-CLI-20 submenu print row" "$_plain" "53. print-sudoers:"
    assert_contains "TP-CLI-20 submenu remove-lpu row" "$_plain" "56. remove-lpu:"
    assert_contains "TP-CLI-20 submenu Back 0" "$_plain" "0. Back"
    _nexit=$(printf '%s\n' "$_plain" | grep -c '9\. Exit')
    assert_eq "TP-CLI-20 Exit stays on the front board" 2 "$_nexit"
    assert_not_contains "TP-CLI-20 no install-script row" "$_plain" "print-sudoers-install-script:"
    assert_not_contains "TP-CLI-20 no remove-project-sudoers row" "$_plain" "remove-project-sudoers:"
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    _ngen=$(printf '%s\n' "$_plain" | grep -c '51. generate-sudoer-request:')
    assert_eq "TP-CLI-20 back reprints main DNS Features twice" 2 "$_nfeat"
    assert_eq "TP-CLI-20 back showed submenu once" 1 "$_ngen"
    _out=$(printf '5\nexit\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-20 TTY submenu exit word leaves" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    _ngen=$(printf '%s\n' "$_plain" | grep -c '51. generate-sudoer-request:')
    assert_eq "TP-CLI-20 exit word main once" 1 "$_nfeat"
    assert_eq "TP-CLI-20 exit word showed submenu" 1 "$_ngen"
    _out=$(printf 'sudoers\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-20 pick sudoers opens submenu" "$_plain" "51. generate-sudoer-request:"
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    assert_eq "TP-CLI-20 pick sudoers then back reprints main" 2 "$_nfeat"
    _err=$(sh "${SCRIPT}" sudoers 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-CLI-20 sudoers not a live command" 1 "$_ec"
    assert_contains "TP-CLI-20 sudoers unknown" "$_err" "Unknown command"
    _out=$(printf '2\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>&1)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-20 invalid pick warns" "$_plain" "Not a menu choice"

    # TP-CLI-22 DNS Features submenu: prefix 11-19 and 101; Back 0; dns is not dispatched
    _out=$(printf '1\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-22 TTY DNS submenu back exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-22 submenu title" "$_plain" "DNS Features (daily DNS work)"
    assert_contains "TP-CLI-22 vault row" "$_plain" "11. vault: Store or inspect Cloudflare vault"
    assert_contains "TP-CLI-22 ip row" "$_plain" "12. ip: Show public IPv4 (no vault)"
    assert_contains "TP-CLI-22 add row" "$_plain" "13. add: Ensure one A record"
    assert_contains "TP-CLI-22 update row" "$_plain" "14. update: Update existing A record"
    assert_contains "TP-CLI-22 remove row" "$_plain" "15. remove: Delete managed A record"
    assert_contains "TP-CLI-22 status row" "$_plain" "16. status: Show public IP and DNS A records"
    assert_contains "TP-CLI-22 submit row" "$_plain" "17. submit: Queue a DNS request JSON file"
    assert_contains "TP-CLI-22 approve row" "$_plain" "18. approve: Apply a waiting DNS request"
    assert_contains "TP-CLI-22 reject row" "$_plain" "19. reject: Decline a waiting DNS request"
    assert_contains "TP-CLI-22 interactive row" "$_plain" "101. interactive: Review waiting DNS requests one by one"
    assert_contains "TP-CLI-22 records row" "$_plain" "102. records: List live A records, then add, update, remove, or test the API"
    assert_contains "TP-CLI-22 submenu Back 0" "$_plain" "0. Back"
    assert_not_contains "TP-CLI-22 submenu has no Exit row" "$_plain" "99. Exit"
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    _nvault=$(printf '%s\n' "$_plain" | grep -c '11. vault:')
    assert_eq "TP-CLI-22 back reprints main DNS Features twice" 2 "$_nfeat"
    assert_eq "TP-CLI-22 back showed DNS submenu once" 1 "$_nvault"
    _out=$(printf '1\n99\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-22 TTY DNS submenu typed 99 leaves" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    _nvault=$(printf '%s\n' "$_plain" | grep -c '11. vault:')
    assert_eq "TP-CLI-22 typed 99 main once" 1 "$_nfeat"
    assert_eq "TP-CLI-22 typed 99 showed DNS submenu" 1 "$_nvault"
    _out=$(printf 'dns\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-22 pick dns opens submenu" "$_plain" "11. vault:"
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    assert_eq "TP-CLI-22 pick dns then back reprints main" 2 "$_nfeat"
    _err=$(sh "${SCRIPT}" dns 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-CLI-22 dns not a live command" 1 "$_ec"
    assert_contains "TP-CLI-22 dns unknown" "$_err" "Unknown command"

    # TP-CLI-23 a finished listed command returns to the top list
    _out=$(printf '1\n12\n9\n' | TTY=1 sh "${SCRIPT}" menu --ip 203.0.113.10 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-23 DNS ip then Exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-23 DNS ip ran" "$_plain" "Public IPv4: 203.0.113.10"
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    _nvault=$(printf '%s\n' "$_plain" | grep -c '11. vault:')
    assert_eq "TP-CLI-23 DNS ip reprints top twice" 2 "$_nfeat"
    assert_eq "TP-CLI-23 DNS ip showed DNS submenu once" 1 "$_nvault"
    _out=$(printf '5\n53\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-23 sudoers print-sudoers then Exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    _ngen=$(printf '%s\n' "$_plain" | grep -c '51. generate-sudoer-request:')
    assert_eq "TP-CLI-23 sudoers print reprints top twice" 2 "$_nfeat"
    assert_eq "TP-CLI-23 sudoers print showed submenu once" 1 "$_ngen"
    _out=$(printf 'print-sudoers\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-23 top shortcut then Exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    assert_eq "TP-CLI-23 top shortcut reprints top twice" 2 "$_nfeat"

    # TP-CLI-24 self-management family submenu: 62, 63, 67-69; Back 0; not dispatched
    _out=$(printf '6\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-24 TTY selfmgmt back exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-24 submenu title" "$_plain" "self-management (place, remove, locate)"
    assert_contains "TP-CLI-24 version row" "$_plain" "62. version:"
    assert_contains "TP-CLI-24 about row" "$_plain" "63. about:"
    assert_contains "TP-CLI-24 self-install row" "$_plain" "67. self-install:"
    assert_contains "TP-CLI-24 uninstall row" "$_plain" "68. uninstall:"
    assert_contains "TP-CLI-24 where-is-me row" "$_plain" "69. where-is-me:"
    assert_contains "TP-CLI-24 submenu Back 0" "$_plain" "0. Back"
    _nexit=$(printf '%s\n' "$_plain" | grep -c '9\. Exit')
    assert_eq "TP-CLI-24 Exit stays on the front board" 2 "$_nexit"
    assert_not_contains "TP-CLI-24 no self-update" "$_plain" "self-update:"
    assert_not_contains "TP-CLI-24 no version-check" "$_plain" "version-check:"
    assert_not_contains "TP-CLI-24 no self-uninstall" "$_plain" "self-uninstall:"
    assert_not_contains "TP-CLI-24 no setup" "$_plain" "setup:"
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    _ninst=$(printf '%s\n' "$_plain" | grep -c '67. self-install:')
    assert_eq "TP-CLI-24 back reprints main DNS Features twice" 2 "$_nfeat"
    assert_eq "TP-CLI-24 back showed submenu once" 1 "$_ninst"
    _out=$(printf '6\n9\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-24 submenu 9 is not Exit" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _ninst=$(printf '%s\n' "$_plain" | grep -c '67. self-install:')
    assert_eq "TP-CLI-24 submenu 9 reprints self-install twice" 2 "$_ninst"
    _out=$(printf 'self-management\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-24 pick self-management opens submenu" "$_plain" "67. self-install:"
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    assert_eq "TP-CLI-24 pick self-management then back reprints main" 2 "$_nfeat"
    _err=$(sh "${SCRIPT}" self-management 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-CLI-24 self-management not a live command" 1 "$_ec"
    assert_contains "TP-CLI-24 self-management unknown" "$_err" "Unknown command"
    _out=$(printf '6\n62\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-24 version then Exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    _ninst=$(printf '%s\n' "$_plain" | grep -c '67. self-install:')
    assert_eq "TP-CLI-24 version reprints top twice" 2 "$_nfeat"
    assert_eq "TP-CLI-24 version showed submenu once" 1 "$_ninst"
    _out=$(printf '6\n61\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>&1)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-24 invalid pick warns" "$_plain" "Not a menu choice"
    assert_contains "TP-CLI-24 invalid Next enter" "$_plain" "Next: enter 62, 63, 67-69"

    # TP-CLI-21 invalid pick reprints the same numbered layer; a later listed pick still runs
    _out=$(printf '2\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-21 main invalid then Exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    assert_eq "TP-CLI-21 main invalid reprints DNS Features twice" 2 "$_nfeat"
    _out=$(printf '2\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>&1)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-21 main invalid warns" "$_plain" "Not a menu choice"
    assert_contains "TP-CLI-21 main invalid Next enter" "$_plain" "Next: enter 1, 5, 6, 7, 9"
    _out=$(printf 'nope\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    assert_eq "TP-CLI-21 main garbage reprints DNS Features twice" 2 "$_nfeat"
    _out=$(printf '\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    assert_eq "TP-CLI-21 main blank reprints DNS Features twice" 2 "$_nfeat"
    _out=$(printf '5\n54\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-21 sudoers invalid then back Exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    _ngen=$(printf '%s\n' "$_plain" | grep -c '51. generate-sudoer-request:')
    assert_eq "TP-CLI-21 sudoers invalid reprints generate twice" 2 "$_ngen"
    assert_eq "TP-CLI-21 sudoers invalid main twice until back" 2 "$_nfeat"
    _out=$(printf '5\n54\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>&1)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-21 sudoers invalid warns" "$_plain" "Not a menu choice"
    assert_contains "TP-CLI-21 sudoers invalid Next enter" "$_plain" "Next: enter 51-53, 56"
    _out=$(printf '1\n10\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _ec=$?
    assert_eq "TP-CLI-21 DNS invalid then back Exit 0" 0 "$_ec"
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    _nvault=$(printf '%s\n' "$_plain" | grep -c '11. vault:')
    assert_eq "TP-CLI-21 DNS invalid reprints vault twice" 2 "$_nvault"
    assert_eq "TP-CLI-21 DNS invalid main twice until back" 2 "$_nfeat"
    _out=$(printf '1\n10\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>&1)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-21 DNS invalid warns" "$_plain" "Not a menu choice"
    assert_contains "TP-CLI-21 DNS invalid Next enter" "$_plain" "Next: enter 11-19, 101-102"
    _out=$(printf '2\n5\n54\n0\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    _nfeat=$(printf '%s\n' "$_plain" | grep -c '1. DNS Features:')
    _ngen=$(printf '%s\n' "$_plain" | grep -c '51. generate-sudoer-request:')
    assert_eq "TP-CLI-21 both layers invalid then back DNS Features thrice" 3 "$_nfeat"
    assert_eq "TP-CLI-21 both layers invalid generate twice" 2 "$_ngen"


    # Old parent digits and child numbers typed on the front do not run a child.
    _out=$(printf '8\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>&1)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_contains "TP-CLI-21 front 8 warns" "$_plain" "Next: enter 1, 5, 6, 7, 9"
    assert_not_contains "TP-CLI-21 front 8 does not open self" "$_plain" "67. self-install:"
    _out=$(printf '71\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>&1)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_not_contains "TP-CLI-21 front 71 does not open sudoers" "$_plain" "generate-sudoer-request:"
    _out=$(printf '11\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_not_contains "TP-CLI-21 front 11 does not open DNS" "$_plain" "11. vault:"
    _out=$(printf '62\n9\n' | TTY=1 sh "${SCRIPT}" menu 2>/dev/null)
    _plain=$(printf '%s' "$_out" | sed "s/${_esc}\\[[0-9;]*m//g")
    assert_not_contains "TP-CLI-21 front 62 does not open self" "$_plain" "62. version:"

}
