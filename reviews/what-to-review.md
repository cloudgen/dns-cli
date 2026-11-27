# What to review — dns-cli

**Living checklist** (review plan). Product: **dns-cli** Cloudflare DNS CLI (Type 0/1/2 + LPU `dns-adm` in law).  
**Class:** software-development · **B = hop 1** from **A = selfmanaged** (online trimmed) · **local-only** install channel.  
**Always load first:** `reviews/lessons.md`

**Last plan update:** 2026-11-27  
**Ship unit VERSION:** 1.39.0  
**Suite baseline:** see `reviews/test-plan.md` (full `./tests/run.sh`; **TP-CLI-18** · **TP-CLI-20** · **TP-CLI-21** · **TP-CLI-22** · **TP-CLI-23** · **TP-CLI-24** · **TP-UNAME** · **TP-LANG** have)

---

## Pre-flight

| # | Check | Notes |
|---|--------|--------|
| P1 | Read `docs/requirements/index.md` | Class + architecture + shell + vault + domain DNS + LPU/three-layer |
| P2 | Confirm ship unit `src/dns-cli` | `APP_NAME` / `VERSION` hard-assign (**1.39.0**) |
| P3 | Load `reviews/lessons.md` and re-check open L-* that still apply | Skip L-SUDOERS / restore lessons as parent-only |
| P4 | Run `./tests/run.sh` | Record PASS/FAIL/SKIP in report |
| P5 | Confirm install **channel** still local-only | No SCRIPT_URL product UX |
| P6 | Confirm trimmed verbs stay unknown | backup / restore / print-sudoers-install-script |
| P8 | Dual mention (CI-M1) | **TP-CLI-14** / **CL-CLI-DUAL-MENTION** — every routed verb in ≥2 REQs; help code ≠ mention 2 |
| P9 | Role tables stay split | three-layer §2.1a + sudoer-json §2.0 vs DNS actor table; **TP-PRIV-09** · **TP-SUDOER-JSON-09** · **TP-CF-ACTOR-07** |
| P7 | Public token leak (file-leaks **C5**) | No `cfut_…` / Bearer secret / `ghp_…` in README, CHANGELOG, SECURITY, `reviews/**`, requirements; request JSON samples have no `token` key |
| P10 | Dest-owned schema / `kind` (INC-20260819-001) | Queued sudoer body ⊆ dest allowlist (**TP-FENCE-05** / **TP-SUDOER-JSON-21**). Dest-legal `kind` is known on sudoer dest, not a dest Fence, not file-ownership. DNS dest rejects `kind` (**TP-FENCE-06** / **TP-CF-REQ-16**). Live dest 1.8.1 still refuses `kind` (**TP-FENCE-07** skip). Do not dest Type 0 re-submit `login-hook-elev`. |
| P11 | JSON re-encode / inbound fidelity | Queued inbound body is the grant (not emit-only `"kind"` grep; not stub `cp` as dest accept). Two-kind split: Type 0 `type-2-switch` only; `login-hook-elev` is Type 1 setup. **TP-SUDOER-JSON-10..15** · **21**. |
| P12 | Operator-readable dest Fence | Dest format fail names the field / unknown key and says dest will not ask yes/no, plus a next step. Dest next-step **MUST NOT** send `login-hook-elev` through dest Type 0 `add-sudoer-request`. **TP-FENCE-06**. |
| P13 | Type 1 elevation fail-closed | `setup` / `remove-lpu` without root/sudo fail closed (**TP-PRIV-03**). Do not treat “no sudo in CI” as interactive Type 1 coverage. |
| P14 | Sudoer command identity (INC-20260821-001) | Queued `commands[].path` is `/usr/local/bin/dns-cli` even when tests set `GLOBAL_BIN` to a CI gbin. Live dest `/etc/sudoers.d/dns-cli-dns-adm` is not a test path. Do not rewrite `/etc/sudoers.d` from this product. |
| P15 | Type 0 **test-purpose** `fence-test` (FC-M6) | Local test folder; `--file` xor `--dir`; no sudo except wrap chmod/chown of that folder; no queue. Help lists testers apart from operational. **TP-FENCE-09..15**. Per-row `test-json-format` remains. |
| P16 | F5 trio directory owner (INC-20260823-001) | `/var/dns-cli/dns-request` · `dns-accepted` · `dns-declined` are **`dns-adm:dns-adm`** (inbound `3773`, archives `0700`). F4 symlink present ≠ listable. Do not `chown -R` inbound files. Do not cite **003** to skip directory `chown`. |
| P17 | Keep-latest duplicate inbound | Dest `interactive` (login hook included) keeps the latest inbound file per dest (`domain_id`+`subdomain`); older duplicates superseded → declined (no dest-write, no extra yes/no). Not a dest Fence. **TP-CF-REQ-19**. |
| P18 | YAML review display | Dest `interactive` (login hook included) and human `approve` / `reject` show a clear waiting body as YAML, not a JSON object dump. Inbound file stays JSON. `--json` stays JSON. **TP-CF-REQ-20** · **TP-CF-REQ-21**. |
| P19 | Type 2 sudo F3 `.local` owner (INC-20260909-001) | `${SYSTEM_USER_HOME}/.local` and persistency `${HOME}/.local/dns-cli` are **`dns-adm:dns-adm`**. Type 2 sudo **MUST** `chown` created F3 paths to `dns-adm`. Do not leave them `root:root`. Do not cite **003** to skip. Do not `chown` inbound JSON. Do not treat persistency ERROR + menu as fail-closed. Rechecked **1.31.0** (2026-09-17): still Open; login-hook skip is not this mkdir. |
| P22 | Login-hook dest Cmnd (INC-20260917-001) | After dest `y` of `login-hook-elev`, `/etc/sudoers.d/dns-cli-dns-adm` grants **`/usr/local/bin/dns-review-hooks interactive`**, not dest doorbell `sudoer-review-hook`. Skip-before-`y` is designed. This product **MUST NOT** visudo. **MUST NOT** plant dest’s doorbell in `dns-adm` rc. |
| P20 | Invalid menu pick reprints the same layer | Every numbered layer (front, DNS Features, sudoers, self-management, language) warns, reprints **that same** list, and reads again. Unused numbers / blank / garbage are not Exit. **9** on a side list is a wrong pick. **TP-CLI-21** · **TP-LANG**. |
| P21 | Finished menu command returns to the top list | After a listed DNS Features, sudoers, self-management, or top-list shortcut command finishes, the operator sees **1 DNS Features** / **5 sudoers** / **6 self-management** / **7 language** / **9 Exit** again. Front Exit leaves. Submenu **0** goes back. A language pick that saves also returns to that front board. **TP-CLI-23** · **TP-CLI-24** · **TP-LANG**. |
| P23 | Prompt `$()` capture (INC-20260917-002) | `prompt_ask` / `prompt_secret` assign `PROMPT_ASK_VALUE` in this shell. Stderr or `/dev/tty` does not allow `$()`. Persistency `out_die` in this shell (no ERROR then menu). **TP-CLI-25** · **TP-CLI-26** · **TP-CLI-27**. |
| P25 | Cache folder per login and per process | Linux: `/dev/shm/cache/cache-${APP_NAME}-${login}-$$`, then `/tmp/cache/...`, then `${HOME}/.cache/cache-${APP_NAME}-$$`. Git Bash: `/tmp/cache/...`, then `${HOME}/AppData/Local/Temp/cache-${APP_NAME}-$$` (no 2nd fallback). Mac: `/tmp/cache/...`, then `${HOME}/Library/Caches/...`, then `${HOME}/cache/cache-${APP_NAME}-$$`. Home leaves omit the login. Skipped tier is silent. Leaf mode `0700`. A missing `mktemp` still writes a mode-`0600` file in that leaf. A scratch directory is mode `0700` (a directory at `0600` cannot be searched). **TP-CLI-06** · **TP-CLI-12** · **TP-CLI-17** · **TP-CLI-28**. |
| P24 | Setup `.local` owner (INC-20260917-003) | After `mkdir -p` F5 vaults, `${SYSTEM_USER_HOME}/.local` is **`dns-adm:dns-adm`**. No `-R`. Do not cite **003**. Re-setup heals. **TP-LPU-09**. |

---

## Product law surfaces

| Surface | Path | Review focus |
|---------|------|--------------|
| Class | `requirement-class-software-dev.md` | posix-sh, local-only residual |
| Bootstrap chain | `requirement-bootstrap-chain.md` | A = cli-template hop 0; this product B = dns-cli hop 1 |
| Project folder | `requirement-project-folder.md` | `src/`, bins; no `/var/backup` |
| CLI interface | `requirement-shell-cli-interface.md` | Commands, flags, dispatch; **CI-M1** every verb in ≥2 REQs; family `sudoers` not dispatched |
| LPU | `requirement-least-privilege-user.md` | `dns-adm` F1–F7; `setup` Implemented; F5 dest `${SYSTEM_USER_HOME}/.local/vaults/dns-cli/`; Type 2 switch Implemented |
| Three-layer | `requirement-three-layer-privilege-model.md` | Tables A/B/C + **§2.1a role table**; print sudoer file / generate+submit Implemented; Type 2 switch Implemented |
| JSON sudoer file | `requirement-sudoer-json-file.md` | **§2.0 role table** (printer / submitter / `sudoer-adm`); generate dest + submit; `runas=dns-adm` |
| Empty argv | `requirement-shell-cli-zero-arguments.md` | Off-TTY empty argv = help; TTY empty argv = main menu |
| Default interaction | `requirement-shell-cli-default-interaction.md` | Family **DNS Features** **1** (**11–19**, **101**, **102** `records`) + family **sudoers** **5** (**51–53**, **56**) + family **self-management** **6** (**62**, **63**, **67–69**) + **language** **7** (**71–98**); Exit **9**; front **8** is not a row; submenu Back **0**; no submenu Exit row; finished command returns to the top list; family tokens not commands; invalid pick reprints the same layer |
| Language | `requirement-shell-cli-language.md` | 28 codes; English **71**; Magyar **98**; no Finnish; file mode **0600**; `DNS_CLI_LANG` wins and does not write; `language` is not a verb |
| Script coding | `requirement-shell-script-coding.md` | `set -u`; do-not-capture-read; local uname goes through `util_uname`; `--uname-s` / `--uname-a` are one parse |
| Local self-management | `requirement-shell-local-self-management.md` | self-install/uninstall; dest 0700 local / 0755 global |
| Output SSOT | `requirement-shell-output-requirements.md` | `out_*`; JSON errors |
| Modular design | `requirement-shell-modular-function-design.md` | `cf_` domain prefix |
| Application local vault | `requirement-application-local-vault.md` | default `${SYSTEM_USER_HOME}/.local/vaults/dns-cli/`; `--vault-dir` / `CF_VAULT_DIR` |
| Cloudflare vault | `requirement-cloudflare-vault.md` | zone-slot `account`/`zone` add/list/modify/remove; v2 + default dest + Type 2 switch Implemented |
| Cloudflare API | `requirement-cloudflare-api.md` | Bearer, envelope, zone GET, DNS A CRUD; no AAAA |
| A-record mode | `requirement-cloudflare-dns-mode.md` | default non-RR; RR multi-A; switch only at ipv4_count 0/1 |
| DNS request JSON | `requirement-cloudflare-dns-request.md` | four types + examples; inbound `submit` / `approve` / `reject` / `interactive` Implemented (1.9.0–1.9.7) |
| External IPv4 | `requirement-external-ipv4.md` | ipinfo lookup + vault-free `ip`; IPv6 MUST NOT |
| Domain DNS | `requirement-domain-cloudflare-dns.md` | consumes mode; `ip`, add/update/status; `records` numbered live A board |
| Actor table | `requirement-dns-actor-table.md` | DNS inbound only; anyone submits; `dns-adm` approves; dest-writes `submit_by`; **not** sudoer print/submit roles |
| Approver | `requirement-dns-approver.md` | identity `dns-adm`; dest review loop on actor table |
| Login-interactive hook | `requirement-login-interactive-hook.md` | `/usr/local/bin/${APP_NAME}-hook` soft link; heal of `dns-adm` rewrites old hook |
| Dest fence catalog | `requirement-approval-fencing-condition.md` | Closed dest refuse list; dest tables still print |
| Dest fence | `requirement-incorrect-json-format.md` | Independent dest Fence; dest-owned allowlist; sudoer `kind` known |
| Idempotency | `requirement-shell-idempotency.md` | Re-install |
| Storage | `requirement-shell-cli-storage.md` | Cache folder (per login and per process; host chain) + persistency folder; isolation |

**Do not review as this product’s law:** folder-archive backup, restore dest whitelist, `print-sudoers-install-script` / `remove-project-sudoers` (those remain on sibling **folder-backup**). **Do** review JSON sudoer generate/submit — this product **is** a sudoer-approval-submitter.
