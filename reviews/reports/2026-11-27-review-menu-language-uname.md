# Review — menu 6, language 7, uname, subject tests

**Date:** 2026-11-27  
**Product:** dns-cli  
**Law:** `requirement-shell-cli-default-interaction` **1.11.0** · `requirement-shell-cli-language` **1.0.1** · `requirement-shell-script-coding` **1.3.0** · `requirement-shell-cli-storage` **1.8.0** · `requirement-shell-cli-interface` **3.14.0** · `requirement-shell-cli-zero-arguments` **1.2.0**  
**Ship unit:** `src/dns-cli` **1.39.0**  
**Method:** disk read of the ship unit, living law, tests, and README boards. Suite result is the run already recorded in `reviews/test-plan.md` (ship unit and tests were not edited again for this record).

## Summary

The 1.39.0 ship unit matches the living menu, language, and uname law. Two documentation gaps found in this pass are fixed in the same change: the language requirement now has a terminology section at **1.0.1**, and the living review plan plus `reviews/README.md` name ship unit **1.39.0** and the current numbers. No open P0–P2 findings.

## What was already here

The 2026-09-30 prefix review closed the move to parent-prefix children on ship unit **1.37.0**: front **1** / **7** / **8** / **9**, sudoers **71–73** and **76**, self-management **82** / **83** / **87–89**, and no language board. That report stays as history.

## What this ship unit does

- Front board: **1 DNS Features**, **5 sudoers**, **6 self-management**, **7 language**, **9** Exit. Front **8** is not a row.
- Children keep the parent prefix. DNS **11–19**, **101**, **102**. Sudoers **51–53** and **56**. Self-management **62** version, **63** about, **67** self-install, **68** uninstall, **69** where-is-me. Reserved **61** and **64–66** and sudoers **54** / **55** are not printed.
- Side lists use **0** Back and do not print Exit. **9** on a side list is a wrong pick. A wrong pick warns with `Next:` and reprints that same list.
- Language is **28** rows, **71** English through **98** Magyar. Finnish is not a code. The saved line is mode **0600**. `DNS_CLI_LANG` wins and does not write.
- `util_uname` is the only product read of a uname result. `--uname-s WORD` and `--uname-a WORD` inject that line. The operand is data.
- `sh tests/run.sh SUBJECT` runs one subject. Unknown subject exits **2**.

## Specialization kept

- Case 3: a terminal with no command opens this menu. A script prints help.
- `--uname-s` with no verb is still empty argv. `--json`, `--debug`, and `--quiet` with no verb stay help.
- Local-only: no printed **61**, no version-check, no self-update, no self-uninstall. `SCRIPT_URL` stays empty. No companion digest.
- Row **62** runs version. Row **63** runs about. Typed `version` stays the thin version line.
- A blank line on the front board and on a side list is a wrong pick. It does not leave and it is not Back.
- Leaf command names stay English. The category token **sudoers** stays English. The header short description stays English.
- The records fence in the README is a labeled `example.com` example. It is not a live vault capture.

## Strengths

| Area | Notes |
|------|--------|
| Menu law | Default-interaction **1.11.0** names the same front and child numbers the ship unit prints |
| Language law | **1.0.1** lists the 28 codes, file mode, and `DNS_CLI_LANG` |
| One uname read | Cache kind goes through `util_uname -s`. `DNS_CLI_CACHE_HOST` still wins |
| Tests | Menu, language, and uname each have a subject script |
| README | Six boards captured from this ship unit at **1.39.0** |

## Findings

### DNS-LANG-01 — Severity: P3 (low)

- **Area:** language requirement
- **Status:** fixed
- **Location:** `docs/requirements/requirement-shell-cli-language.md`
- **Description:** The new language requirement had no terminology section.
- **Impact:** Readers had the row rules without the menu-layer and display-language terms in the same file.
- **Suggestion:** Add the section and keep the codes. Done as document version **1.0.1**. Product version stays **1.39.0**.
- **Cross-ref:** `docs/requirements/index.md`

### DNS-REV-01 — Severity: P3 (low)

- **Area:** living review surface
- **Status:** fixed
- **Location:** `reviews/what-to-review.md`, `reviews/README.md`
- **Description:** The living plan still described older menu numbers, and `reviews/README.md` still said ship unit **1.11.0**.
- **Impact:** The next review would re-check the closed 1.37.0 map.
- **Suggestion:** Point the living plan and the reviews README at **1.39.0** and front **1** / **5** / **6** / **7** / **9**. Historical report rows stay.
- **Cross-ref:** `reviews/lessons.md` **L-MENU-LANG-01**

## Non-findings (explicitly OK)

| Check | Result |
|-------|--------|
| Portable blank still says self-management under **8**, an empty front line leaves, and row **82** is about | This product’s law **1.11.0** is the menu SSOT. The filled run records the product rules |
| No grok session line on this menu | Section 5 of the portable menu checklist does not apply |
| No `dns-cli.sha256` | Local-only. `SCRIPT_URL` is empty |
| Historical 1.37.0 report and changelog rows | Left as the record of that date |
| Arabic and Hebrew on the language picture | Drawn left to right without letter shaping. Latin and the other captured scripts have ink. The fence is the transcript |
| Operator-readable menu and uname fatals | Wrong picks and a missing `--uname-s` operand say what happened and `Next:` |

## Priority remediation order

1. None open. DNS-LANG-01 and DNS-REV-01 are fixed in this change.

## Proof

Filled checklist: `reviews/reports/2026-11-27-checklist-cli-default-interaction.md` (**CL-CLI-DEFAULT-INTERACTION**).

`sh tests/run.sh` on 2026-11-27: **PASS=1127 FAIL=0 SKIP=2**. The two skips are the existing live-dest cases (**TP-SUDOER-JSON-13**, **TP-FENCE-07**). Subject scripts cover **TP-CLI-18** through **TP-CLI-24**, **TP-LANG**, and **TP-UNAME**.

**Review status:** closed  
**Findings:** P0 0 · P1 0 · P2 0 · P3 2 fixed
