# Filled run: CL-CLI-DEFAULT-INTERACTION — dns-cli 1.39.0 menu

**Date:** 2026-11-27  
**Blank form:** CL-CLI-DEFAULT-INTERACTION (`checklist-cli-default-interaction`)  
**Product:** dns-cli (`src/dns-cli`)  
**Change type:** feature  
**Related law:** `requirement-shell-cli-default-interaction` **1.11.0** · `requirement-shell-cli-language` **1.0.1** · `requirement-shell-cli-zero-arguments` **1.2.0**  
**Proof:** **TP-CLI-16** · **TP-CLI-18** · **TP-CLI-19** · **TP-CLI-20** · **TP-CLI-21** · **TP-CLI-22** · **TP-CLI-23** · **TP-CLI-24** · **TP-LANG** · **TP-UNAME-01**

## Verdict

- [x] **Pass** — front **1** / **5** / **6** / **7** / **9**; side **0** Back; wrong pick reprints that layer; a finished leaf returns to the front board
- [ ] **Revise**
- [ ] **Block**

Reviewer / role: Implement + Review (this change)  
Date: 2026-11-27

The portable blank still mentions self-management under **8**, an empty front line that leaves, and row **82** as about. This product’s law **1.11.0** replaces those sentences. Boxes below are scored against that law.

## Meta

| Field | Value |
|-------|--------|
| Claimed default function? | yes |
| Case 1 / 2 / 3 | **3** — TTY empty argv opens the menu; off-TTY empty argv prints help |
| Date | 2026-11-27 |
| Reviewer | Implement + Review |

## 1. Membership and Exit (blocking)

- [x] Labels are the human short name and the explain text (`1. DNS Features: Daily DNS work` off-TTY)
- [x] Header is `dns-cli(1.39.0) -` short description. On a TTY the name is bold and the version is italic. Off-TTY has no CSI
- [x] A TTY row is the number, a bold short name, and an italic light-gray explain. Off-TTY is plain
- [x] Numbers are unique and keep the parent prefix. Submenu **0** is Back. Front Exit is **9**
- [x] The front board lists **1**, **5**, **6**, **7**, and **9** only. Self-management is front **6**, not **8**. `version`, `about`, `help`, test-purpose, and `menu` / `main` are not front rows. Test-purpose stays off every numbered list
- [x] Exit on the front board is **9**. A side list does not print Exit
- [x] A wrong pick at every numbered layer warns (`out_warn`, text includes `Next:`), reprints **that** list, and reads again. It does not `out_die`. **TP-CLI-21** · **TP-LANG**
- [x] A wrong pick on a side list stays on that side list. **9** there is a wrong pick
- [x] After a valid leaf, the front board is shown again. **0** Back returns to the parent. **TP-CLI-23** · **TP-CLI-24**
- [x] The records picker prints **0** Back. An unknown token reprints that picker. Rows there are **1…N**
- [x] A non-interactive path does not draw the menu or wait

## 2. Do not capture `read` (blocking)

- [x] The menu choice is not `_c=$(prompt_ask …)` or any `$()` of a `read` helper
- [x] The choice is read in the current shell
- [x] Extra TTY fields use the same shape. Off-TTY errors include `Next:`
- [x] **TP-CLI-16** still greps the ship unit for a captured prompt
- [x] A hang is not “fixed” by sending the prompt to stderr while keeping `$()`

## 3. Empty argv vs `menu` / `main`

- [x] Case **3** is recorded
- [x] Empty argv means no command token after flag parse, not only `$# -eq 0`. `--uname-s WORD` with no verb is still empty argv
- [x] `--json`, `--debug`, and `--quiet` with no verb stay help. They do not open the menu. This is the zero-argument law **1.2.0**
- [x] Named `menu` / `main` off a terminal stops. Interactive `menu --json` still draws the list
- [x] An empty line on the front board is a wrong pick. An empty line on a side list is a wrong pick. Back is **0**, `back`, `Back`, `q`, `Q`, or the translated Back word
- [x] Row **62** runs version (`app_version`). Row **63** runs about. Argv `version` stays the thin version line. Row **82** is not a row
- [x] Interactive `menu --json` still draws the list. Flags-only `--json` does not
- [x] Case 3 off-TTY empty argv is help. This product is not an online installer
- [x] `menu` and `main` are the menu verbs

## 4. Proof

- [x] **TP-CLI-16** static grep on the ship unit
- [x] Header and row style covered by **TP-CLI-18** and the README boards captured from this ship unit
- [x] `requirement-shell-cli-default-interaction.md` owns the numbered tree. The language file owns rows **71–98**
- [x] **TP-CLI-21** unused number reprints this layer and waits
- [x] **TP-CLI-23** and **TP-CLI-24** redisplay the front board after a leaf
- [x] The default-interaction requirement names the retry, the header, and the return to the front board

## 5. Session probe

- [x] N/A — this menu does not print a live login line and does not call grok

## Scope

| Field | Value |
|-------|--------|
| Script / ship unit | `src/dns-cli` 1.39.0 |
| Related requirement | `requirement-shell-cli-default-interaction` 1.11.0 |
| Change type | feature |
