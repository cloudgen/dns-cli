**file**: docs/requirements/requirement-shell-cli-default-interaction.md  
**Status**: Active (Version 1.11.0) Implemented  
**Area**: shell  
**Key**: `requirement-shell-cli-default-interaction`  
**Philosophy**: CIAO **v2.10.2** / CIAO-Lite (Caution • Intentional • Anti-fragile • Over-engineered / Over-protect)

## 1. Purpose

dns-cli **claims** a default function: a **short numbered main menu** of four rows — **1 DNS Features** (daily DNS work), **5 sudoers** (grant/draft and LPU teardown), **6 self-management** (local place/remove/locate), and **7 language** (display language). Children keep the parent prefix. Submenu **0** is Back. No submenu prints an Exit row. This product stays **local-only** (origin **A = selfmanaged**): there is no online self-update channel, and `install` stays a typed alias of **67** `self-install` (it is not its own row). There is no second domain family (**2**). Front **8** is not a row. `requirement-shell-cli-zero-arguments` exists and the product is **not** online-installable (**case 3** owner of empty argv). That zero-argument file **MUST** send **interactive** empty argv (`TTY=1`) to this same numbered list. Off-TTY empty argv stays help. Routed-verb **`menu`** (alias **`main`**) **MUST** also draw the list. Family rows **MUST NOT** be live dispatcher commands. Language rows are owned by `requirement-shell-cli-language`.

### 1.1 Human-facing

**In one sentence:** At a real terminal, `dns-cli` (no arguments) or `dns-cli menu` shows **dns-cli**(*version*) - short description, then **1 DNS Features**, **5 sudoers**, **6 self-management**, and **7 language**; pick **1** then **11** for the vault; pick **6** then **67** to place this program; pick **7** then **72** for Simplified Chinese; **0** steps back; in a script those commands print help and do not wait.

| Box | Meaning | Example |
|-----|---------|---------|
| You / this login | Open the list, pick a number | `dns-cli` or `dns-cli menu` then `1` |
| The other role | CI / pipe | `dns-cli` / `dns-cli menu` = help |
| Not this file | Install/version as **main** rows; `sudoers` / `DNS Features` / `self-management` as typed CLI commands | those stay off the board / unknown |

| Includes | Excludes |
|----------|----------|
| Top **1** family **DNS Features**; **5** family **sudoers**; **6** family **self-management**; **7** language; Exit **9**; DNS children **11–19**, **101**, and **102**; sudoers children **51–53** and **56**; self-management **62**, **63**, **67–69**; language **71–98**; submenu **0** Back and no Exit row; a finished listed command returns to the **top** list; header **dns-cli**(*version*) - short description; gray italic explain text; a wrong pick reprints **that same list** | `help`, setup, test-json-format, fence-test, `menu` itself; DNS / sudoer / self-management verbs on the **main** list; live `sudoers` / `dns` / `self-management` / `language` dispatcher tokens; online self-update verbs; front **8**; restarting a submenu at **1**; a submenu Exit row; treating a wrong pick as Exit; leaving the menu because a listed command finished |

| Surface | What you open | What for |
|---------|---------------|----------|
| `src/dns-cli` | Ship unit | `app_default` |
| `dns-cli` (TTY) | Empty argv | Numbered list |
| `dns-cli menu` | Command | Same numbered list |

| You do… | What it means | What you type |
|---------|---------------|---------------|
| Open the board at a prompt | Four rows; **DNS Features** is **1**; **sudoers** is **5**; **self-management** is **6**; **language** is **7** | `dns-cli` or `dns-cli menu` then `1` |
| Show public IPv4 | DNS Features, then **12** | `dns-cli` then `1` then `12` |
| Open grant/drafts | Family row **5**, then **51** | `dns-cli` then `5` then `51` |
| Place this program | Family row **6**, then **67** | `dns-cli` then `6` then `67` |
| Choose Simplified Chinese | Family row **7**, then **72** | `dns-cli` then `7` then `72` |
| Leave a side list | Back to the start list | `0` |
| Finish a listed job | Back at the start list | `1` then `12` (then you see 1 / 5 / 6 / 7 / 9 again) |
| Type a number that is not on this list | The same list prints again; pick again | `2` then `1` |
| Type a number that is not on the DNS list | That DNS list prints again | `1` then `10` then `0` |
| Type a reserved sudoers number | That grant list prints again | `5` then `54` then `0` |
| Leave the menu | Front Exit, or type `exit` / `99` on any layer | **9** |
| Install the program | Self-management **67**, or the typed command | `dns-cli self-install` |
| Run `menu` in a script | Help screen, no pick | `dns-cli menu </dev/null` |

---

## 2. Core Rules (Mandatory)

### 2.1 Claim and case

Claimed **yes**. Specialized zero-argument requirement **exists**. Product is **non-online-installable**. This is **case 3**: empty argv **MUST** follow `requirement-shell-cli-zero-arguments` (TTY = this menu; off-TTY = Type N help). Verb **`menu` MUST** draw the same list. **`main` MUST** alias the same handler.

### 2.2 `menu` / `main`

| Mode | `--json` | MUST | MUST NOT |
|------|----------|------|----------|
| Interactive (`TTY=1`) | **Ignore** `--json` | Draw the main menu | JSON help; hang |
| Non-interactive (`TTY=0`) | Follow `--json` | `app_help` (human when `JSON=0`; JSON help when `JSON=1`); **MUST NOT** hang | Draw the menu; silent return |

`--quiet` off-TTY is still the help path (do not swallow help). Measure `TTY` in the main process; helpers consume `TTY`. Tests **MAY** inject `TTY=1`.

### 2.3 Main menu

Labels **MUST** be `command: what it does`. Look **MUST** be default CLI main menu style: header **`${APP_NAME}`**(*`${VERSION}`*) then ` - ${SHORT_DESC}`; numbered `{{explain}}` *italic* **and** light gray on a TTY via SGR **3** + **37** (`ESC[3;37m`) in `app_default_print_row`. Number and command name stay unstyled. Exit (no explain) stays unstyled. Off-TTY: the same words, no CSI.

Header **MUST** print **`${APP_NAME}`**(*`${VERSION}`*) - `${SHORT_DESC}` (app-name-version-display): live Config `APP_NAME` immediately followed by parenthesized live Config `VERSION`, no space, then space-hyphen-space and live Config `SHORT_DESC` (alias of `SHORT_DESCRIPTION` / `APP_DESC`). **`APP_NAME` bold**, **`VERSION` italic**. TTY: SGR 1 / SGR 3 via `util_app_ident`. Off-TTY: plain. **MUST NOT** a bare `${APP_NAME}` on that header. **MUST NOT** freeze “numbered list of live commands” as the header suffix. Typical: `[INFO] **dns-cli**(*1.28.0*) - Cloudflare DNS CLI (vault + IPv4 A records)`.

The choice **MUST** be read in the **current shell** (`out_msg_n` then `read`). **MUST NOT** capture a `read` helper with `$()` / backticks. Each menu loop whose body contains `read` **MUST** carry the do-not-capture-read WARNING in its comment block. Value prompts use `PROMPT_ASK_VALUE` (`requirement-shell-prompt`).

1. Print a **numbered list** of four rows (**1**, **5**, **6**, **7**), then **Exit**.  
2. **MUST NOT** list **setup**, **test-purpose** verbs, or **online** self-management (`self-update`, `version-check`, `self-uninstall`) on any numbered list.  
3. Command-row text **MUST** be `command: what it does`.  
4. **MUST NOT** list `help`, `menu`/`main`, the eleven daily DNS verbs, the four sudoers-family verbs, or the five local self-management verbs on the **main** list (those verbs live on their submenus).  
5. Main rows **N = 4**. Family **sudoers** **MUST** be numbered **5**. Family **self-management** **MUST** be numbered **6**. **Language** **MUST** be numbered **7**. Exit **MUST** be **9**. Unused front integers **2**, **3**, **4**, and **8** are omitted. **99** / `exit` / `quit` **MAY** also leave. A blank line on the front board is an invalid pick (it does **not** leave).  
5b. **Prefix numbers.** A command number appears once in the whole tree. A child number **MUST** start with its parent’s digits (**11…**, **101**, and **102** under **1**, **51…** under **5**, **62…** under **6**, **71…** under **7**). **MUST NOT** restart a submenu at **1**. Every submenu **MUST** print **0** Back. **MUST NOT** print an Exit row on a submenu. **9** on a submenu is an invalid pick. Typed `exit` / `quit` / **99** on a submenu **MAY** still leave the program. `0` / `back` / `q` on a submenu returns to the front board. An empty line on a submenu is an invalid pick (it is not Back).  
6. Accept a **number** or a **listed family token**. **9** / `exit` / `quit` on the front board returns 0. Digit **9** is the front Exit row only. It is not inside the translated exit-word check.  
7. **`sudoers` is not a live CLI command.** Choosing **5** or typing `sudoers` at the pick prompt **MUST** open the submenu (§2.4). `dns-cli sudoers` **MUST** remain unknown.  
7b. **`DNS Features` is not a live CLI command.** Choosing **1** or typing `dns` / `DNS Features` / `dns-features` at the pick prompt **MUST** open the DNS submenu (§2.3c). `dns-cli dns` **MUST** remain unknown.  
7c. **`self-management` is not a live CLI command.** Choosing **6** or typing `self-management` / `self-managed` / `selfmanaged` at the pick prompt **MUST** open the submenu (§2.4b). `dns-cli self-management` **MUST** remain unknown.  
7d. **`language` is not a live CLI command.** Choosing **7** or typing `language` at the pick prompt **MUST** open the language board. `dns-cli language` **MUST** remain unknown. Codes and the saved file: `requirement-shell-cli-language`.  
8. Typing a submenu verb at the **main** pick prompt **MAY** run that handler (shortcut). After it finishes, **MUST** return to the **top** list. **MUST NOT** treat unused front **numbers** **2**, **3**, **4**, or **8** as shortcuts. **MUST NOT** treat a child number (**11**, **51**, **62**, **71**, …) typed on the front board as that child command.  
9. Extra operands: run the matching handler, or print `Next: dns-cli <verb> …` and return. **MUST NOT** hang off-TTY.  
10. **Invalid pick (mandatory, every numbered layer):** a blank line, an unused or reserved number, or a token that is not a listed choice **MUST NOT** leave that layer, **MUST NOT** be treated as Exit or Back, and **MUST NOT** jump to another list. **MUST** warn (operator-readable: what happened + next step), **MUST** reprint **that same numbered list**, and **MUST** read another choice. A later listed number or verb **MUST** still run. EOF on `read` **MAY** return 0 (closed stdin; no hang). Off-TTY **MUST NOT** reach this loop. Reserved omissions (self-management **61** and **64–66**, sudoers **54** / **55**, old front **8**, old sudoers **71**, old self-management **82** / **87**) are not a menu-hidden message: the row is absent and the number is an invalid pick. English front warning: `Not a menu choice. Next: enter 1, 5, 6, 7, 9 to leave, or a listed command name.`

Normative **main** order:

| # | Token | Label |
|---|-------|-------|
| 1 | family `DNS Features` | `DNS Features: Daily DNS work` |
| 5 | family `sudoers` | `sudoers: Grant and drafts` |
| 6 | family `self-management` | `self-management: Self-install, uninstall, where-is-me` |
| 7 | `language` | `language: display language for this menu` |
| **9** | **Exit** | leave the menu |

Accept number or family token (`dns` / `DNS Features` / `dns-features` **MUST** open §2.3c; `sudoers` **MUST** open §2.4; `self-management` / `self-managed` / `selfmanaged` **MUST** open §2.4b; `language` **MUST** open the language board). `show` **MAY** run `status` as a shortcut. The token **sudoers** stays English in every display language. Other category shorts translate. `SHORT_DESC` on this header stays the Config sentence (it is not translated).

**MUST NOT** list self-install, install, uninstall, where-is-me, setup, version, about, help, test-json-format, fence-test, or `menu`/`main` itself.

Handler: `app_default` / `app_default_print_menu` / `app_default_print_row` / `app_default_run_pick` / `app_default_print_dns_menu` / `app_default_run_dns_pick` / `app_default_dns_loop` / `app_default_print_sudoers_menu` / `app_default_run_sudoers_pick` / `app_default_sudoers_loop` / `app_default_print_selfmgmt_menu` / `app_default_run_selfmgmt_pick` / `app_default_selfmgmt_loop` / `app_default_print_language_menu` / `app_default_language_loop` / `util_app_ident`.

### 2.3c DNS Features submenu

Choosing main **1** / `dns` / `DNS Features` **MUST** print a second numbered list of the daily DNS verbs. Submenu header **MUST** use the same `APP_NAME(VERSION)` nametag, then ` - DNS Features (daily DNS work)`. Explain text **MUST** follow the same default CLI main menu style as the main list (*italic* + light gray SGR **3** + **37** on a TTY via `app_default_print_row`). **MUST NOT** hang off-TTY (submenu exists only on the interactive menu path).

| # | Command | Label |
|---|---------|-------|
| **11** | `vault` | `vault: Store or inspect Cloudflare vault` |
| **12** | `ip` | `ip: Show public IPv4 (no vault)` |
| **13** | `add` | `add: Ensure one A record` |
| **14** | `update` | `update: Update existing A record` |
| **15** | `remove` | `remove: Delete managed A record` |
| **16** | `status` | `status: Show public IP and DNS A records` |
| **17** | `submit` | `submit: Queue a DNS request JSON file` |
| **18** | `approve` | `approve: Apply a waiting DNS request` |
| **19** | `reject` | `reject: Decline a waiting DNS request` |
| **101** | `interactive` | `interactive: Review waiting DNS requests one by one` |
| **102** | `records` | `records: List live A records, then add, update, remove, or test the API` |
| **0** | **Back** | return to the main list (not a command) |

DNS submenu command rows **N = 11**. **Back MUST** be **0**. There is **no** Exit row. **101** and **102** start with parent **1**. **11–19** hold nine verbs, so the tenth and eleventh are **101** and **102** (not children of **11**). **9** on this layer is an invalid pick (it is **not** `reject` and **not** Exit).

`records` (**102**) opens a **data** board owned by `requirement-domain-cloudflare-dns` (D-M17). Live A rows on that board are numbered from **1**. Those row numbers are not command-tree children, so they do not restart this DNS command list at **1**. **0** on the record list ends `records` and returns to the **top** menu. **0** on a row's action list returns to the record list.

- **0** / `back` / `Back` / `q` returns to the main list (does not run a handler).  
- Typed **99** / `exit` / `quit` returns 0 from `menu` (same as main Exit). They are not rows.  
- A listed number or verb runs that handler, then **MUST** return to the **top** list (same as Back). **MUST NOT** leave `menu`. **MUST NOT** stay on this DNS list. `show` **MAY** run `status`.  
- **Invalid pick** on this layer follows §2.3 item 10: an unused number (including **9** and **10**), a blank line, or an unknown token **MUST** warn, reprint **this** DNS list, and read again. **MUST NOT** Back, **MUST NOT** Exit, **MUST NOT** return to the main list.  
- All eleven DNS command rows **MUST** appear here. **MUST NOT** put install/version/about/`help`/`setup`/test-purpose or the four sudoers-family verbs on this list.

### 2.4 Sudoers submenu

Choosing main **5** / `sudoers` **MUST** print a second numbered list of **all four** grouped live verbs (full sudoers-family coverage). Submenu header **MUST** use the same `APP_NAME(VERSION)` nametag, then ` - sudoers (grant and drafts)`. Explain text **MUST** follow the same default CLI main menu style as the main list (*italic* + light gray SGR **3** + **37** on a TTY via `app_default_print_row`). **MUST NOT** hang off-TTY (submenu exists only on the interactive menu path).

| # | Command | Label |
|---|---------|-------|
| **51** | `generate-sudoer-request` | `generate-sudoer-request: Write a local JSON grant you can review` |
| **52** | `submit-sudoer-request` | `submit-sudoer-request: Queue a type-2-switch grant as this login` |
| **53** | `print-sudoers` | `print-sudoers: Print the sudoer file (does not install dest)` |
| **56** | `remove-lpu` | `remove-lpu: Remove Linux user dns-adm` |
| **0** | **Back** | return to the main list (not a command) |

Submenu command rows **N = 4**. **Back MUST** be **0**. There is **no** Exit row. **54** and **55** stay unprinted. This product **MUST NOT** list `print-sudoers-install-script` or `remove-project-sudoers`.

- **0** / `back` / `Back` / `q` returns to the main list (does not run a handler). An empty line does not.  
- Typed **99** / `exit` / `quit` returns 0 from `menu`. They are not rows. **9** on this layer is an invalid pick.  
- A listed number or verb runs that handler, then **MUST** return to the **top** list (same as Back). **MUST NOT** leave `menu`. **MUST NOT** stay on this grant list.  
- **Invalid pick** on this layer follows §2.3 item 10: unused **54** / **55** / **9**, a blank line, or an unknown token **MUST** warn, reprint **this** grant list, and read again. **MUST NOT** Back, **MUST NOT** Exit, **MUST NOT** return to the main list. English: `Not a menu choice. Next: enter 51-53, 56, 0 back, or a listed command name.`  
- All four grouped verbs **MUST** appear here. **MUST NOT** put install/version/about/`help`/`setup`/test-purpose on this list.

### 2.4b Self-management submenu

Choosing main **6** / `self-management` **MUST** print a second numbered list of the **local** lifecycle package (specialized from sibling **selfmanaged**: same family grouping; this product stays **local-only**). Submenu header **MUST** use the same `APP_NAME(VERSION)` nametag, then ` - self-management (place, remove, locate)`. Explain text **MUST** follow the same default CLI main menu style. **MUST NOT** hang off-TTY.

| # | Command | Label |
|---|---------|-------|
| **62** | `version` | `version: Show local version` |
| **63** | `about` | `about: Show diagnostics (Type 0 + vault fields, no token)` |
| **67** | `self-install` | `self-install: Place this CLI (copy this file; no download)` |
| **68** | `uninstall` | `uninstall: Remove managed binary (confirm or --force)` |
| **69** | `where-is-me` | `where-is-me: Show running and install paths` |
| **0** | **Back** | return to the main list (not a command) |

Self-management command rows **N = 5**. **Back MUST** be **0**. There is **no** Exit row. Print the rows in number order. **61** and **64–66** stay unprinted.

- **61** stays unprinted. `install` **MAY** run as a typed alias of **67**. It is not its own row. Row **62** runs `version` (not `about`).  
- `version-check`, `self-update`, and `self-uninstall` stay unprinted. This product has no online channel. **68** is the local remove verb. **69** is `where-is-me`.  
- **0** / `back` / `Back` / `q` returns to the main list (does not run a handler). An empty line does not.  
- Typed **99** / `exit` / `quit` returns 0 from `menu`. They are not rows. **9** on this layer is an invalid pick.  
- A listed number or verb runs that handler, then **MUST** return to the **top** list (same as Back). **MUST NOT** leave `menu`. **MUST NOT** stay on this self-management list.  
- **Invalid pick** on this layer follows §2.3 item 10: reserved **61** / **64** / **65** / **66**, **9**, a blank line, or an unknown token **MUST** warn, reprint **this** list, and read again. **MUST NOT** Back, **MUST NOT** Exit, **MUST NOT** return to the main list. English: `Not a menu choice. Next: enter 62, 63, 67-69, 0 back, or a listed command name.`  
- **MUST NOT** list `help`, `setup`, `menu`/`main`, or test-purpose verbs. Topic-owner for the verbs: `requirement-shell-local-self-management`.

### 2.3a Sample invocations (CI-M1a)

```sh
dns-cli
dns-cli menu
dns-cli main
dns-cli --json menu
```

### 2.3b Example `util_app_ident` (this product)

Class B return-via-stdout. Callers pass the result into `out_info`. Live code remains `src/dns-cli`.

```sh
util_app_ident() {
    : "${APP_NAME:=dns-cli}"
    : "${VERSION:=1.28.0}"
    : "${TTY:=0}"
    : "${QUIET:=0}"
    : "${JSON:=0}"
    if [ "${TTY}" -eq 1 ] && [ "${QUIET}" -eq 0 ] && [ "${JSON}" -eq 0 ]; then
        printf '\033[1m%s\033[0m(\033[3m%s\033[0m)' "${APP_NAME}" "${VERSION}"
    else
        printf '%s(%s)' "${APP_NAME}" "${VERSION}"
    fi
}
```

### 2.5 Implementation Notes (this project)

| Item | Value |
|------|--------|
| Product | `dns-cli` |
| Claimed | yes |
| Case | **3** — empty argv follows zero-arguments (TTY = this menu; off-TTY = help); verb `menu`/`main` is the same list |
| Family rows | `DNS Features`, `sudoers`, `self-management`, `language` — menu-only; **not** dispatched |
| Main Exit | **9** (N = 4; sudoers **5**; self-management **6**; language **7**) |
| DNS submenu | **11–19**, **101**, and **102**; Back **0**; no Exit row; N = 11 |
| Sudoers submenu | **51–53** and **56**; Back **0**; no Exit row; **54** / **55** unprinted; N = 4 |
| Self-management submenu | **62**, **63**, **67–69**; Back **0**; no Exit row; **61** and **64–66** unprinted; N = 5 |
| Language board | **71–98**; English **71**; Magyar **98**; Back **0**; no Exit row; no **70**; no **99**; no Finnish |
| Invalid pick | Warn + reprint **that same** numbered layer; a later listed pick still runs; EOF returns 0 |
| Header | `util_app_ident` + ` - ${SHORT_DESC}` → **`${APP_NAME}`**(*`${VERSION}`*) - `${SHORT_DESC}` |
| DNS submenu header | `util_app_ident` + ` - DNS Features (daily DNS work)` |
| Sudoers submenu header | `util_app_ident` + ` - sudoers (grant and drafts)` |
| Self-management header | `util_app_ident` + ` - self-management (place, remove, locate)` |
| Row explain | TTY SGR 3 + SGR 37 via `app_default_print_row` |
| Handler | `app_default` (`menu` / `main` / TTY empty argv); submenu printer/loop under the same `app_default_*` family |
| Finished command | Returns to the **top** list (DNS Features, sudoers, and top-list shortcuts). Exit / EOF still leave. |
| Honesty | **Implemented.** TTY empty argv draws this menu. Off-TTY empty argv is Type N help. Header `APP_NAME(VERSION)`; main **N = 4**; DNS **11–19**, **101**, and **102**; sudoers **51–53** and **56**; self-management **62**, **63**, **67–69**; language **71–98**; front Exit **9**; every submenu Back **0** and no Exit row. A finished listed command returns to the top list. Invalid pick reprints the same layer. A blank line reprints (it does not leave). Front **8** is not a row. Old numbers **71**, **82**, and **87** are invalid picks. Live origin **A = selfmanaged** (online trimmed). |

Actor / role / subject / approver is already Active (`requirement-actor-role-subject-approver`). This menu is **not** dest yes/no review.

### 2.6 Why This Requirement Exists (CIAO)

- **Principle 2 – Intentional**: Four rows on the start list; daily DNS work, grant/draft commands, local lifecycle, and display language each sit one pick behind, on prefix numbers.  
- **Principle 16 – Interactive**: No hang off-TTY; TTY empty argv is this list.  
- **Principle 5 – SSOT of output**: Header through `out_info`; nametag via class-B `util_app_ident`; row explain through `app_default_print_row`.  
- **Over-protect**: `DNS Features` and `sudoers` are not live dispatcher tokens; install / version / about / `help` / setup / testers stay off every list; main Exit is **9**, not **10**; a wrong pick reprints the same layer instead of leaving.

---

## 3. Design Principles (CIAO / CIAO-Lite)

- The start list is **four rows**, not a reprint of `help`.  
- Related daily DNS commands share **DNS Features**. Related rare grant/draft commands share **sudoers**. Local lifecycle commands share **self-management**. Display language is row **7**.  
- Dispatcher remains routing SSOT (`DNS Features` / `sudoers` / `self-management` / `language` are not added there).  
- Fail closed off-TTY.  
- Zero-arguments owns Type N off-TTY vs TTY menu; this file owns the list body.

---

## 4. Protection Rule (Sacred)

**Future AI assistants, Grok, or maintainers MUST NOT**:

1. Put setup, help, test-json-format, fence-test, or `menu`/`main` on the numbered main list or any submenu.  
2. Put the eleven daily DNS verbs, the four sudoers-family verbs, or the five local self-management verbs on the **main** list.  
3. Drop a grouped DNS verb from the DNS Features submenu, a grouped sudoers verb from the sudoers submenu, or a grouped self-management verb from the self-management submenu.  
4. Number main Exit as **10** instead of **9**. Restart a submenu at **1**. Put an Exit row on a submenu. Number Back as anything other than **0**. Reuse **54** / **55** or **61** / **64** / **65** / **66** for a different verb. Number family **sudoers** as anything other than **5**, family **self-management** as anything other than **6**, or **language** as anything other than **7**. Print front **8**.  
5. Wire `sudoers`, `dns` / `DNS Features`, `self-management`, or `language` as a live `app_main` command. Put online `self-update` / `version-check` / `self-uninstall` on this product’s lists. Drop `self-install` from **67**. Drop the language board. Drop row **62** `version`.  
6. Hang CI on `dns-cli` / `dns-cli menu` off-TTY, or steal TTY empty argv from this numbered list.  
7. Print a bare `${APP_NAME}` (no parenthesized `${VERSION}`, unstyled on TTY) on the main-menu or APP_NAME-led submenu header, or omit ` - ${SHORT_DESC}` on the main header.  
8. Capture the menu choice with `$()` of a function that contains `read`.  
9. Print numbered-list describe text unstyled on a TTY (it **MUST** be italic and light gray).  
10. Print the generic board title “numbered list of live commands” instead of Config `SHORT_DESC`.  
11. Leave the current numbered list because the operator typed a blank line, unused number, or unknown token — **MUST** warn, reprint **that same** layer, and read again. **MUST NOT** treat invalid as Exit, Back, or a jump to another list.  
12. Leave the menu, or stay on a submenu, because a listed command finished — **MUST** return to the **top** list after a finished listed command (same as Back). Exit / EOF still leave.

**Violating this rule is a critical CLI-surface regression.**

---

## 5. Related artifacts (versioned surface only)

| Artifact | Role |
|----------|------|
| `docs/requirements/index.md` | Registry |
| `docs/requirements/requirement-shell-cli-zero-arguments.md` | Empty argv: TTY = this menu; off-TTY = help |
| `docs/requirements/requirement-shell-cli-interface.md` | `menu` / `main` tokens (`DNS Features` / `sudoers` / `self-management` / `language` are **not** tokens) |
| `docs/requirements/requirement-shell-cli-language.md` | Codes **71–98** and the language file |
| `docs/requirements/requirement-shell-local-self-management.md` | Local install / uninstall / where-is-me / version / about |
| `docs/requirements/requirement-shell-interactive-vs-noninteractive.md` | No hang |
| `docs/requirements/requirement-shell-output-requirements.md` | `out_*` + class B printf |
| `docs/requirements/requirement-actor-role-subject-approver.md` | Who-is-who (already Active) |
| `docs/requirements/requirement-three-layer-privilege-model.md` | `print-sudoers` / `remove-lpu` topic-owner |
| `docs/requirements/requirement-sudoer-json-file.md` | generate/submit JSON grant |
| `./src/dns-cli` | Ship unit |

## Design-time verification

| TP family / ID | Suite | Status |
|----------------|-------|--------|
| **TP-CLI-07** | `tests/test_cli.sh` | have (off-TTY empty argv stays help) |
| **TP-CLI-18** | `tests/test_menu.sh` | have (header `${APP_NAME}(${VERSION}) - ${SHORT_DESC}`; TTY bold name / italic version / SGR 3;37 explain; off-TTY menu = help; TTY `--json menu` ignores json; TTY `main`; family **DNS Features** **1** + family **sudoers** **5** + family **self-management** **6** + **language** **7**; member verbs not on main) |
| **TP-CLI-19** | `tests/test_menu.sh` | have (TTY empty argv draws the same numbered list) |
| **TP-CLI-20** | `tests/test_menu.sh` | have (sudoers **51–53** and **56**; Back **0**; no Exit row; `sudoers` not a live command) |
| **TP-CLI-21** | `tests/test_menu.sh` | have (invalid pick on main, DNS Features, and sudoers reprints that same layer; a later listed pick still runs) |
| **TP-CLI-22** | `tests/test_menu.sh` | have (DNS **11–19**, **101**, and **102**; Back **0**; `dns` not a live command) |
| **TP-CLI-23** | `tests/test_menu.sh` | have (a finished listed command returns to the top list: DNS `ip`, sudoers `print-sudoers`, top-list shortcut) |
| **TP-CLI-24** | `tests/test_menu.sh` | have (self-management **62**, **63**, **67–69**; Back **0**; **61** invalid; `self-management` not a live command; no online verbs; finished `version` returns to top) |
| **TP-LANG-*** | `tests/test_language.sh` | have (language **71–98**; file mode **0600**; `DNS_CLI_LANG`) |
| **TP-CLI-14** | `tests/test_docs.sh` | have (`menu` / `main` dual mention) |
| **TP-CLI-15** | `tests/test_docs.sh` | have (`dns-cli menu` sample) |

## 6. Status history

| Date | Status | Note |
|------|--------|------|
| 2026-11-27 | Active 1.11.0 | Front **1** / **5** / **6** / **7** / **9**. Sudoers **51–53** and **56**. Self-management **62**, **63**, **67–69**. Language **71–98**. Submenu **0** Back. Front **8** is not a row. |
| 2026-09-03 | Active 1.0.0 | Case 3 numbered menu on `menu`/`main`; header **`${APP_NAME}`**(*`${VERSION}`*) |
| 2026-09-03 | Active 1.1.0 | Header **`${APP_NAME}`**(*`${VERSION}`*) - `${SHORT_DESC}`; numbered explain TTY light gray italic |
| 2026-09-03 | Active 1.2.0 | TTY empty argv uses this list; explain SGR **3;37** (default CLI main menu style) |
| 2026-09-03 | Active 1.3.0 | Daily DNS work on the main list; family **sudoers** + submenu (Back **8** / Exit **9**); `sudoers` not dispatched |
| 2026-09-13 | Active 1.4.0 | Invalid pick on every numbered layer warns, reprints **that same** list, and reads again (**TP-CLI-21**) |
| 2026-09-16 | Active 1.5.0 | Top list is family **DNS Features** **1** + family **sudoers** **8**; Exit **9**; DNS submenu Back **98** / Exit **99**; sudoers submenu unchanged (**TP-CLI-22**) |
| 2026-09-16 | Active 1.6.0 | A finished listed command returns to the **top** list (**TP-CLI-23**) |
| 2026-09-30 | Active 1.10.0 | DNS child **102** `records`: numbered live A rows, then add / update / remove / test-api. `status` stays read-only. |
| 2026-09-30 | Active 1.9.0 | Prefix numbers from sibling sshd-cli menu 1.14.0: DNS **11–19** and **101**, sudoers **71–73** and **76**, self-management **82** / **83** / **87–89**, submenu **0** Back, no submenu Exit row. Online **81** / **84–86** stay omitted. No language board. |
| 2026-09-23 | Active 1.8.2 | Menu `read` stays in this shell; WARNING on loops that `read`; value prompts point at `PROMPT_ASK_VALUE` |
| 2026-09-17 | Active 1.8.1 | Honesty: live origin **A = selfmanaged** (online trimmed); family grouping inherited |
| 2026-09-17 | Active 1.8.0 | Self-management row **1** is **`self-install`** (copy this file; no download); `install` remains a typed alias (**TP-CLI-24**) |
| 2026-09-16 | Active 1.7.0 | Family **self-management** is main **8** (local install/uninstall/where-is-me/version/about); family **sudoers** moves to **7**; sibling **selfmanaged** is a read-only architecture reference (**TP-CLI-24**) |

**Last Updated**: 2026-11-27  
**Owner**: project maintainers  
**Alignment**: Registry `docs/requirements/index.md`; **CIAO** (https://github.com/cloudgen/ciao); CIAO-Lite (https://github.com/cloudgen/ciao-lite).
