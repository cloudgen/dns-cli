**file**: docs/requirements/requirement-shell-cli-interface.md  
**Status**: Active (Version 3.14.0) — `self-install` place verb; Version SSOT `1.39.0`; front **1** / **5** / **6** / **7** / **9**; `--uname-s` / `--uname-a`; about cache lines follow storage 1.8.0; `interactive` also `requirement-login-interactive-hook`  
**Area**: shell  
**Key**: `requirement-shell-cli-interface`  
**Philosophy**: CIAO **v2.10.2** / CIAO-Lite (Caution • Intentional • Anti-fragile • Over-engineered / Over-protect)

## 1. Purpose

This requirement is the **project Single Source of Truth** for the **POSIX shell CLI interface** of dns-cli: command surface, privilege typing, global flags, dispatcher behavior, help/about contracts, and mode rules.

**Domain verb catalog, flags, help rows, and about extras** are owned by `requirement-domain-cloudflare-dns.md`. Type 1/2 map and elev tables live in `requirement-three-layer-privilege-model`. This file **lists names + argv grammar only** and **MUST NOT** duplicate full domain or F1–F7 tables. Full lifecycle rules live in `requirement-shell-local-self-management.md`.

### 1.1 Human-facing

**In one sentence:** This file is the **command-line contract**: which words `dns-cli` accepts, which flags are global, and what `help` / `about` must say — not how Cloudflare is written.

| Box | Meaning | Example |
|-----|---------|---------|
| You | Run listed commands | `dns-cli help` |
| Domain file | Owns what `add` **does** | `requirement-domain-cloudflare-dns` |
| Not this | Token files or inbound JSON schema | vault / request files |

| Includes | Excludes |
|----------|----------|
| Dispatcher names + argv grammar | Full DNS apply algorithm |
| Global `--json` / `--quiet` | Creating `dns-adm` |

| Surface | What you open | What for |
|---------|---------------|----------|
| `dns-cli help` | Command | Verb list |
| `src/dns-cli` | Ship unit | `app_main` |

| You do… | What it means | What you type |
|---------|---------------|---------------|
| See every routed verb | Help must match what actually runs | `dns-cli help` |

---

## 2. Core Rules / Requirements (Mandatory)

### 2.1 Command surface (portable shape)

Every command **MUST** map to exactly one privilege type. Unclassified commands are incomplete design.

| Category | Privilege | Meaning |
|----------|-----------|---------|
| **Type 0 – CLI lifecycle + diagnostics** | Invoking user | **Operational:** `self-install` (alias `install`), `uninstall`, `where-is-me`, `version`, `about`, `help`, `menu`/`main`, `ip`, `print-sudoers`, `generate-sudoer-request`, `submit-sudoer-request`. **Test-purpose:** `test-json-format`, `fence-test` (unit test; local test folder) |
| **Type 0 – Specify-vault domain** | Invoking user | `vault` / `add` / `update` / `remove` / `status`/`show` **when** `--vault-dir` / `CF_VAULT_DIR` is set — **catalog SSOT:** `requirement-domain-cloudflare-dns` |
| **Type 1 – LPU bootstrap** | Password `sudo` / already-root | `setup`, `remove-lpu` — **SSOT:** `requirement-three-layer-privilege-model` |
| **Type 2 – Default-vault domain** | `dns-adm` | `vault` / `add` / `update` / `remove` / `status`/`show` on the default LPU vault |

### 2.2 Global flags (portable)

| Flag | Env / state | Behavior |
|------|-------------|----------|
| `--quiet`, `-q` | `QUIET=1` | Suppress non-error human output; errors still visible |
| `--json` | `JSON=1` (implies quiet) | Machine-readable structured output |
| `--debug` | `DEBUG=1` | Extra diagnostics on stderr; must not break JSON purity on stdout |
| `--force` | `FORCE=1` / force policy | Skip uninstall confirm or force reinstall only where documented |
| `--global` | `FORCE_GLOBAL=1` | Install to `GLOBAL_BIN` |

Additional flags **MAY** be added only when documented here **or** in the domain SSOT and wired in the dispatcher. Domain flags (`--ip`, `--domain` / `--domain-id`, `--user-id`, `--subdomain`, `--mode`, `--from`, `--ttl`, `--proxied`, `--token-file`) are owned by domain / vault / mode law. `--vault-dir` is owned by `requirement-application-local-vault`. `--mode` and `--from` semantics: `requirement-cloudflare-dns-mode`.

**Sudoer submitter flags (Type 0 generate/submit only):** `--allow-test-local`, `--add`, `--update`. **Fence testers:** `--file PATH` (xor stdin xor `--dir`) on `test-json-format` / `fence-test`; `--dir DIR` and `--expect-match` on `fence-test` only. **Forbidden flags (trimmed):** `--disk`, `--ram` (parent backup domain).

### 2.3 Dispatcher and entry rules

1. **Single entry:** `app_main` **MUST** parse global flags and route commands.  
2. **Unknown command:** **MUST** fail loudly with pointer to `help` (via output SSOT).  
3. **Empty argv:** **Type N** — TTY → numbered main menu; off-TTY → help (`requirement-shell-cli-zero-arguments.md`).  
4. **No raw user I/O:** User-facing messages **MUST** go through `out_*`.  
5. Script end **MUST** call `app_main "$@"` (no basename gate that blocks dispatch).  
6. Trimmed parent verbs (`backup`, `restore`, `print-sudoers-install-script`, `remove-project-sudoers`) **MUST** fail as unknown. `print-sudoers`, `generate-sudoer-request`, and `submit-sudoer-request` **are** in scope. Menu family token `sudoers` **MUST** fail as unknown (`requirement-shell-cli-default-interaction`).

**CI-M1. Dual mention.** Every routed product verb **MUST** be named in **at least two** Active registered requirements: this file (dispatch / help) **and** a topic-owner. **MUST NOT** leave a verb only here — this file is product-local and is not a portable inventory. The same rule applies to Python (`requirement-python-cli-interface`) and Node (`requirement-nodejs-cli-interface`) products. Topic owners:

| Verb / family | Topic-owner (second mention) |
|---------------|------------------------------|
| `self-install` / `install` / `uninstall` / `where-is-me` / `version` / `about` / `help` | `requirement-shell-local-self-management` (`help` also `requirement-shell-cli-zero-arguments`) |
| `menu` / `main` | `requirement-shell-cli-default-interaction` |
| `setup` / `remove-lpu` / `print-sudoers` | `requirement-three-layer-privilege-model` (`print-sudoers` also `requirement-sudoer-json-file` §2.0) |
| `generate-sudoer-request` / `submit-sudoer-request` | `requirement-sudoer-json-file` **and** `requirement-three-layer-privilege-model` |
| `vault` + store subcommands (`input` / `set` / `init` / `show` / `clear` / `account`/`zone` / `subdomain`) | `requirement-cloudflare-vault` **and** `requirement-domain-cloudflare-dns` |
| `ip` | `requirement-external-ipv4` **and** `requirement-domain-cloudflare-dns` |
| `add` / `update` / `remove` / `status` / `show` / `records` | `requirement-domain-cloudflare-dns` (`add`/`update`/`remove` dest also `requirement-cloudflare-dns-request`; `records` calls those verbs) |
| `submit` / `approve` / `reject` / `interactive` | `requirement-dns-actor-table` **and** `requirement-domain-cloudflare-dns` (`interactive` also `requirement-login-interactive-hook`) |
| `test-json-format` | `requirement-incorrect-json-format` |
| `fence-test` | `requirement-approval-fencing-condition` (domain SSOT also names it) |

**CI-M1a. Sample invocation.** Every verb (and every `vault` store subcommand) in the table **MUST** have a **complete invocation sample** in its topic-owner REQ: a fenced `sh` block whose command line is `dns-cli` (optional `sudo` / `sudo -n` prefix) plus that verb and operands (copy-pasteable argv). A name in a table, a help string, or `app_help` is **not** the sample. Gap verbs **MUST** still show the intended argv. The domain SSOT **MUST** sample every domain verb it catalogs; store-UX samples live on `requirement-cloudflare-vault`.

### 2.4 Help surface

`help` **MUST** list:

- Usage line  
- Every **routed** Type 0 command with one-line purpose (including `menu` / `main` when routed)  
- Every **routed** domain verb (domain SSOT owns the rows; do not list unrouted verbs)  
- Global flags  
- Honest note that this product is local-only (no curl\|sh)

In JSON mode, help **MUST NOT** dump long human text; return a short structured success/note object.

`help` **MUST NOT** list backup, restore, or `print-sudoers-install-script` / `remove-project-sudoers`. `help` **MUST** list `setup` / `remove-lpu` / `print-sudoers` / `generate-sudoer-request` / `submit-sudoer-request` **only when** `app_main` routes them.

`help` **MUST** list **test-purpose** verbs (`test-json-format`, `fence-test`) under a **separate heading** from **operational** Type 0 (submit, dest, setup, lifecycle). That same heading **and** Global Options **MUST** list `--uname-s WORD` and `--uname-a WORD`. Privilege Type 0 does **not** mean “unit test.” `--uname-s` is not a routed verb. Human `help` usage line and human `about` title follow `APP_LANG` (`Usage:` / `About / Diagnostics` in English). Topic-owner: `requirement-shell-cli-language`.

### 2.5 Implementation Notes (this project)

| Item | Value for dns-cli |
|------|-------------------------|
| **Product / binary name** | `dns-cli` (`APP_NAME`) |
| **Primary executable (target)** | `src/dns-cli` (POSIX `/bin/sh`, single-file ship unit) |
| **Primary executable (live)** | `src/dns-cli` |
| **Dispatcher** | `app_main` |
| **Output SSOT** | `out_text` + wrappers including **`out_die_code`** |
| **Version SSOT** | `VERSION="1.39.0"` hard-assign in `src/dns-cli` |
| **Install paths** | Global: `GLOBAL_BIN` default `/usr/local/bin`; User: `USER_BIN` default `${HOME}/.local/bin` |
| **Primary install story** | User bin: `~/.local/bin/dns-cli` |
| **Online channel env** | **Not product UX** (trimmed) |
| **Type 1 / Type 2 commands** | `setup` / `remove-lpu` (Type 1) **Implemented** 1.5.0; generate/submit JSON sudoer **Implemented** 1.6.0; default-vault domain (Type 2) switch **Implemented** 1.8.2 |
| **Dedicated system user** | `dns-adm` — `requirement-least-privilege-user` |
| **About** | Type 0 fields **plus** domain extras owned by `requirement-domain-cloudflare-dns` (incl. `lpu_present`) |
| **Domain catalog owner** | `requirement-domain-cloudflare-dns` |
| **Domain implementation** | Implemented |

#### Supported commands (normative for this project)

| Command | Type | Handler family | Required behavior |
|---------|------|----------------|-------------------|
| *(no args — empty argv)* | Type 0 | `app_main` → `app_default` (TTY) / `app_help` (off-TTY) | **Type N** — TTY numbered list; off-TTY help; not install |
| `self-install` | Type 0 | `inst_self_install` | Place **this CLI** (copy when `$0` is this script; fail closed when `$0` is a shell). Dest **0700** local / **0755** global. Alias `install`. Dual mention: `requirement-shell-local-self-management`. Sample: `dns-cli self-install` |
| `install` | Type 0 | `inst_self_install` | Alias of `self-install` (same copy; no payload). Sample: `dns-cli install` |
| `uninstall` | Type 0 | `inst_local_uninstall` | Remove managed binary; confirm unless `--force` |
| `where-is-me` | Type 0 | `app_where_is_me` | Running + install paths + installed flag |
| `version` | Type 0 | `app_version` | Local `VERSION` only; no network |
| `about` | Type 0 | `app_about` | Diagnostics: install presence, paths, user, shell, TTY; **Cache folder used**, **Cache folder (preferred)**, **Cache folder (1st fallback)**, **Cache folder (2nd fallback)** when that host has one (`requirement-shell-cli-storage`); **Persistence storage** `${HOME}/.local/${APP_NAME}`; **no** channel one-liner; **no** backup/sudoers fields |
| `help` | Type 0 | `app_help` | Full usage in human mode; short JSON note in JSON mode |
| `menu` / `main` | Type 0 | `app_default` | **Case 3** numbered main menu on TTY (family `DNS Features` **1** + family `sudoers` **5** + family `self-management` **6** + `language` **7**); off-TTY help. Topic-owner: `requirement-shell-cli-default-interaction` — **Implemented**. Family tokens, including `language`, are **not** commands |
| `setup` | Type 1 | `lpu_setup` | Create `dns-adm` + vault dir + F6 dest; ensure `/usr/local/bin/dns-review-hooks` when global binary exists; auto-queue `login-hook-elev` when sibling exists — **Implemented** |
| `remove-lpu` | Type 1 | `lpu_remove` | F7 teardown — **Implemented** (1.5.0) |
| `print-sudoers` | Type 0 | `lpu_print_sudoers` | **Print the sudoer file** (Table A `sudoers(5)` text) — **Implemented** (1.5.0) |
| `generate-sudoer-request` | Type 0 | `lpu_generate_sudoer_request` | Independent JSON dest; `--kind type-2-switch` (default) or `login-hook-elev` — **Implemented** |
| `submit-sudoer-request` | Type 0 | `lpu_submit_sudoer_request` | Queue **`type-2-switch`** only — **Implemented** |
| `vault` / `ip` / `add` / `update` / `remove` / `status`/`show` / `records` | Type 2 default / Type 0 specify (`ip` always Type 0) | `cf_*` | **Owned by** `requirement-domain-cloudflare-dns` — do not duplicate tables here. `records` lists live A rows, then add / update / remove / test-api. `status` stays read-only |
| `submit` | Type 0 | Implemented | Inbound **DNS** JSON drop — `requirement-dns-actor-table` (not sudoer submit) |
| `test-json-format` | Type 0 **test-purpose** | Implemented | Per-row dest Fence tester — stdin xor `--file`; no queue; no dest elev — `requirement-incorrect-json-format` |
| `fence-test` | Type 0 **test-purpose** | Implemented | Closed dest fence **list** tester — stdin xor `--file` xor `--dir`; `--expect-match` only with `--dir`; no queue — `requirement-approval-fencing-condition` |
| `approve` / `reject` / `interactive` | Type 1 | Implemented | Approver path — `requirement-dns-actor-table` |

#### Argv grammar (normative)

1. Global flags **MAY** appear before or after the verb.  
2. Value flags **MUST** consume the next argv token; missing value → fail closed.  
3. Type 0 lifecycle verbs (`self-install`, `install`, `uninstall`, `where-is-me`, `version`, `about`, `help`, `menu`, `main`) **MUST** reject unexpected operands.  
4. `vault` subcommand grammar: `vault set|init|show|clear` or `vault account|zone add|list|modify|remove|default|show [<domain-id>]` or `vault subdomain add|list|modify|remove|mode [<label>]`. `zone` is an alias of `account`.  
5. Domain operands (`--domain` / `--domain-id`, `--subdomain`, `--mode`, `--from`, optional positional host-label) are defined in the domain SSOT / `requirement-cloudflare-dns-mode`.

#### Global flags (normative wiring)

| Flag | Required wiring |
|------|-----------------|
| `--quiet`, `-q` | `QUIET=1` in `app_main` |
| `--json` | `JSON=1` and `QUIET=1` in `app_main` |
| `--debug` | `DEBUG=1` in `app_main` |
| `--force` | `FORCE=1` (and install reinstall policy when applicable) |
| `--global` | `FORCE_GLOBAL=1` |

#### Dispatcher acceptance criteria

1. Unknown token after flag parse → `out_die` / `out_die_code` with pointer to `dns-cli help`.  
2. Zero-arg → help (not install, not DNS).  
3. Command routing table in `app_main` **must** include every **routed** row and **no** trimmed parent verbs.  
4. Help text **must** stay aligned with that table (no listed-but-unrouted domain verbs).

#### Explicitly out of scope

- Online: `version-check`, `self-update`, `self-uninstall`, channel download via URL (`self-install` is local copy)  
- Parent domain: `backup`, `restore` (not Cloudflare verbs)  
- Sudoers-manager extras: `print-sudoers-install-script`, `remove-project-sudoers`  

`print-sudoers`, `setup`, `generate-sudoer-request`, and `submit-sudoer-request` **are** in scope. Do not treat generate/submit as trimmed parent verbs.

### 2.6 Why This Requirement Exists (Direct CIAO Alignment)

- **CIAO Principle 1 – Caution**: Unknown commands fail loud; force gates destructive ops.  
- **CIAO Principle 2 – Intentional**: Every command has one privilege type and one handler family.  
- **CIAO Principle 5 – Single Source of Output**: Central `out_*`.  
- **CIAO Principle 6 – Single Point of Entry**: `app_main` is the dispatcher SSOT.  
- **CIAO Principle 9 – Three Types of Commands**: Type 0 lifecycle + Type 1 setup + Type 2 default-vault.  
- **CIAO Principle 10 – Least-Privilege User**: `dns-adm` owns the default vault; binary lifecycle stays Type 0.  
- **CIAO Principle 16 – Interactive vs Non-Interactive**: No hang in non-interactive mode.  
- **CIAO Principle 4 / 20 – Over-protect**: Protection Rule blocks privilege and UX regressions.

---

## 3. Design Principles (CIAO / CIAO-Lite)

- **Caution**: Fail closed on unknown verbs, including trimmed parent verbs.  
- **Intentional**: Privilege column plus a pointer to domain and three-layer SSOTs.  
- **Anti-fragile**: Same dispatcher contract as parent.  
- **Over-protect**: Do not silently restore domain verbs “because the name is cli-template.”

---

## 4. Protection Rule (Sacred)

**Future AI assistants, Grok, or maintainers MUST NOT**:

1. Add **additional** domain verbs without updating `requirement-domain-cloudflare-dns`, or widen F6 beyond Table A.  
2. Change empty argv from Type N help to install-ensure.  
3. Bypass `out_*` for user-facing messages.  
4. Advertise an online install channel in help/about.  
5. Collapse Type 1/2 into “just run as root.”  
6. Add a routed verb only to this file. Dual mention (CI-M1) is mandatory.  
7. Name a verb on a topic-owner without a complete `dns-cli …` invocation sample (CI-M1a).  
8. Group **test-purpose** verbs with **operational** verbs in help, or treat dest review / queue as `fence-test`.

**Violating this rule is a critical CLI-surface regression.**

---

## 5. Acceptance criteria

| ID | Criterion |
|----|-----------|
| AC-1 | Help lists self-install / install / uninstall / where-is-me / version / about / help plus **routed** domain verbs only |
| AC-2 | Help and about omit backup / restore / print-sudoers-install-script |
| AC-3 | Unknown and trimmed verbs exit non-zero |
| AC-4 | Empty argv is help |
| AC-5 | Every routed verb is named on this file **and** its topic-owner (CI-M1); none exist only here |
| AC-6 | Every verb (and every `vault` store subcommand) has a complete `dns-cli …` invocation sample on its topic-owner (CI-M1a) |

---

## 6. Related requirements (peer keys only)

| Key | Relationship |
|-----|--------------|
| `requirement-shell-cli-zero-arguments` | Empty argv |
| `requirement-shell-local-self-management` | self-install / install / uninstall / where-is-me |
| `requirement-shell-output-requirements` | `out_*` |
| `requirement-bootstrap-chain` | Trimmed surfaces |
| `requirement-domain-cloudflare-dns` | Domain catalog owner |
| `requirement-cloudflare-dns-mode` | `--mode` / `--from` / `vault subdomain mode` |
| `requirement-cloudflare-dns-request` | Future submit/approve argv; four `action` values |
| `requirement-cloudflare-vault` | Vault flags / `vault` store UX |
| `requirement-least-privilege-user` | `dns-adm` |
| `requirement-three-layer-privilege-model` | Type map + `setup` / `print-sudoers` / generate+submit |
| `requirement-sudoer-json-file` | JSON grant body |
| `requirement-shell-cli-default-interaction` | `menu` / `main` topic-owner |
| `requirement-login-interactive-hook` | `interactive` login-hook plant / `/usr/local/bin/${APP_NAME}-hook` |
| `docs/requirements/index.md` | Registry |

---

## Design-time verification

| TP family / ID | Suite | Status | Note |
|----------------|-------|--------|------|
| **TP-CLI-01..13** | `tests/test_cli.sh` | have | includes stripped-verb fail-closed |
| **TP-CLI-14** | `tests/test_docs.sh` | have | CI-M1 dual mention — each routed verb in ≥2 REQs |
| **TP-CLI-15** | `tests/test_docs.sh` | have | CI-M1a — each verb has a `dns-cli …` sample on a topic-owner REQ |
| **TP-CLI-18** | `tests/test_menu.sh` | have | `menu`/`main` header `${APP_NAME}(${VERSION}) - ${SHORT_DESC}`; TTY gray-italic explain; family DNS Features **1** + sudoers **5** + self-management **6** + language **7**; off-TTY help |
| **TP-CLI-20** | `tests/test_menu.sh` | have | sudoers **51–53** and **56**; Back **0**; `sudoers` not dispatched |
| **TP-CLI-21** | `tests/test_menu.sh` | have | invalid menu pick reprints the same numbered layer |
| **TP-CLI-22** | `tests/test_menu.sh` | have | DNS **11–19**, **101**, and **102**; Back **0**; `dns` not dispatched |
| **TP-CLI-23** | `tests/test_menu.sh` | have | finished listed command returns to the top list |
| **TP-CLI-24** | `tests/test_menu.sh` | have | self-management **62**, **63**, **67–69**; Back **0**; `self-management` not dispatched |
| **TP-UNAME** | `tests/test_uname.sh` | have | `util_uname`; `--uname-s` / `--uname-a`; cache kind; JSON die |
| **TP-FENCE-09..15** | `tests/test_fence.sh` | have | `fence-test` routed; testers listed apart from operational |
| **TP-LC-*** | `tests/test_local_lifecycle.sh` | have | lifecycle |

**Matrix:** `reviews/requirement-test-matrix.md`  
**Map:** `reviews/test-plan.md`

## 7. Status history

| Date | Status | Note |
|------|--------|------|
| 2026-11-27 | Active 3.14.0 | Version SSOT `1.39.0`. Front **1** / **5** / **6** / **7** / **9**. Help lists `--uname-s` and `--uname-a`. `language` is not a verb |
| 2026-09-30 | Active 3.13.6 | Version SSOT `1.38.0`. DNS menu child **102** `records` (topic-owner default-interaction 1.10.0) |
| 2026-09-30 | Active 3.13.5 | Version SSOT `1.37.0`. Menu children use prefix numbers (topic-owner default-interaction 1.9.0) |
| 2026-09-30 | Active 3.13.4 | Version SSOT `1.36.0`. About cache lines still follow `requirement-shell-cli-storage` 1.7.0 |
| 2026-09-27 | Active 3.13.3 | `about` cache lines follow `requirement-shell-cli-storage` 1.6.0 (used / preferred / 1st / 2nd). Version SSOT `1.35.0` |
| 2026-09-17 | Active 3.13.2 | Implementation Notes Version SSOT `1.31.0` (re-specialize from selfmanaged) |
| 2026-09-17 | Active 3.13.1 | Implementation Notes Version SSOT `1.30.0` (was stale `1.0.0`) |
| 2026-09-17 | Active 3.13.0 | Place verb **`self-install`** (alias `install`); copy `$0`; dest 0700/0755 |
| 2026-09-16 | Active 3.12.0 | `menu`/`main` family **DNS Features** + family **sudoers** (neither dispatched) |
| 2026-09-08 | Active 3.11.0 | Dual mention: `interactive` also `requirement-login-interactive-hook` |
| 2026-08-03 | Active 1.0.0 | folder-backup Type 0 + domain verbs |
| 2026-08-13 | Active 2.0.0 | cli-template Type 0 only |
| 2026-08-21 | Active 3.7.0 | Dual mention Type 0 **test-purpose** `fence-test`; help lists testers apart from operational |
| 2026-09-03 | Active 3.8.0 | `menu` / `main` case 3 default interaction |
| 2026-09-03 | Active 3.9.0 | TTY empty argv → same numbered list as `menu`/`main` |
| 2026-09-03 | Active 3.10.0 | Menu family `sudoers` is not a dispatcher token |
| 2026-08-20 | Active 3.6.0 | Type 0 `test-json-format`; dual mention on dest Fence REQ |
| 2026-08-18 | Active 3.5.0 | CI-M1a — topic-owner MUST include a complete `dns-cli …` sample per verb |
| 2026-08-18 | Active 3.4.0 | Dual mention CI-M1 — every verb in ≥2 REQs |
| 2026-08-18 | Active 3.3.0 | `generate-sudoer-request` / `submit-sudoer-request`; `--allow-test-local` / `--add` / `--update` |
| 2026-08-17 | Active 3.2.0 | `vault account\|zone add\|list\|modify\|remove`; `vault subdomain modify` |
| 2026-08-17 | Active 3.1.0 | `--mode` / `--from` / `vault subdomain mode` argv |
| 2026-08-17 | Active 3.0.0 | Type 1 `setup`/`remove-lpu`; Type 2 default-vault; `print-sudoers` in scope |
| 2026-08-16 | Active 2.1.0 | Pointer to domain SSOT; argv grammar; dns-cli identity |

---

**Last Updated**: 2026-11-27 (3.14.0 — version SSOT 1.39.0; front 1 / 5 / 6 / 7 / 9; `--uname-s` / `--uname-a`)  
**Owner**: project maintainers  
**Alignment**: Registry `docs/requirements/index.md`; **CIAO** (https://github.com/cloudgen/ciao); CIAO-Lite (https://github.com/cloudgen/ciao-lite).
