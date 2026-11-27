# Requirement ↔ test matrix — dns-cli

**Updated:** 2026-11-27  
**Product VERSION:** 1.39.0  
**Suite:** `tests/run.sh`

| Requirement key | Area | TP families | Coverage notes |
|-----------------|------|-------------|----------------|
| requirement-class-software-dev | class | TP-CLI-01, TP-CLI-11, **TP-ARSA-01**, **TP-FENCE-01** | Syntax + stack residual; dest-fence review; no online package |
| requirement-actor-role-subject-approver | architecture | **TP-ARSA-01** · **TP-ARSA-02** | Five-column catalog; Submitter before Approver |
| requirement-approval-fencing-condition | architecture | **TP-FENCE-01** · **TP-FENCE-03** · **TP-FENCE-05** · **TP-FENCE-06** · **TP-FENCE-09..15** | Dest fence catalog; dest tables still print; Type 0 `fence-test` |
| requirement-incorrect-json-format | architecture | **TP-FENCE-01** · **TP-FENCE-02** · **TP-FENCE-04** · **TP-FENCE-05** · **TP-FENCE-06** · **TP-FENCE-08** · **TP-FENCE-09..17** · TP-CF-REQ-10 · TP-CF-REQ-13 · TP-CF-REQ-16 · TP-CF-REQ-17 | Independent dest Fence; dest-owned allowlist; sudoer `kind` known; Type 0 `submit_app` / `submit_version`; per-row `test-json-format`; list tester `fence-test`; live dest **TP-FENCE-07** skip |
| requirement-bootstrap-chain | architecture | TP-CLI-04, TP-CLI-10, TP-CLI-13 | Online and backup surfaces absent |
| requirement-project-folder | architecture | TP-LC-01 | src ship unit + user bin |
| requirement-least-privilege-user | architecture | TP-LPU-01..09 · **TP-SUDOER-JSON-24** | **have** 01–09 (stub); **TP-LPU-03** Type 2 switch / `lpu_required`; **07** dest fence table; **L-M14** test-mode inbound; **08** `dns-review-hooks` alias; **09** `.local` chown |
| requirement-three-layer-privilege-model | architecture | TP-PRIV-01..10 · **TP-SUDOER-JSON-24** | **have** — print-sudoers / setup / generate+submit / role table / dest fence table / **P-M14** test-mode inbound |
| requirement-sudoer-json-file | architecture | TP-SUDOER-JSON-01..03,08..22 · **24** · TP-PRIV-05..08 | **have** — two JSON kinds + dest-owned queued allowlist + independent dest + role table + setup auto-submit + dest fence table + grant path pin + `login-hook-elev` `dns-review-hooks` + test-mode inbound skip |
| requirement-shell-cli-interface | shell | TP-CLI-* (incl. **TP-CLI-14** · **TP-CLI-15** · **TP-CLI-16** · **TP-CLI-18** · **TP-CLI-20** · **TP-CLI-21** · **TP-CLI-22**) · **TP-FENCE-09..15** | Commands, flags, dispatch; dual mention; test-purpose `fence-test`; `menu`/`main`; family `DNS Features` / `sudoers` not dispatched |
| requirement-shell-cli-default-interaction | shell | **TP-CLI-18** · **TP-CLI-19** · **TP-CLI-20** · **TP-CLI-21** · **TP-CLI-22** · **TP-CLI-23** · **TP-CLI-24** · TP-CLI-07 · TP-CLI-14 · TP-CLI-15 | Case 3 numbered menu; front **1** / **5** / **6** / **7** / **9**; finished command returns to the top list; invalid pick reprints the same layer; header `${APP_NAME}(${VERSION}) - ${SHORT_DESC}`; gray-italic explain |
| requirement-shell-cli-language | shell | **TP-LANG** | Rows **71–98**; file mode **0600**; `DNS_CLI_LANG`; help usage and about title |
| requirement-shell-prompt | shell | **TP-CLI-25** · **TP-CLI-27** | current-shell `PROMPT_ASK_VALUE`; no `$()` of `prompt_*` |
| requirement-shell-cli-zero-arguments | shell | TP-CLI-07 · **TP-CLI-19** · **TP-UNAME-01** | Off-TTY empty argv = help; TTY empty argv = main menu; `--uname-s` alone is still empty argv; `--json` / `--debug` / `--quiet` alone stay help |
| requirement-shell-local-self-management | shell | TP-LC-* (incl. **09/10/11** mode) · **TP-SI-01/04/08** | self-install/uninstall/where-is-me; local **0700** / global **0755** |
| requirement-shell-output-requirements | shell | TP-CLI-03,05,08,09 | JSON / quiet / errors |
| requirement-shell-modular-function-design | shell | (indirect) | no `fb_*`; `app_main` / `out_*` |
| requirement-shell-idempotency | shell | TP-LC-03,07 | Re-install / uninstall absent |
| requirement-shell-interactive-vs-noninteractive | shell | TP-LC-05 | Uninstall confirm |
| requirement-shell-cli-storage | shell | TP-CLI-06, TP-CLI-12, **TP-CLI-17**, **TP-CLI-26**, **TP-CLI-28**, **TP-UNAME** | Per-login per-process cache (`cache-${APP_NAME}-${login}-$$` on shm/tmp) via `util_uname -s` + persistency `${HOME}/.local/dns-cli`; language leaf mode `0600`; silent tier miss; persistency fail-close parent; missing `mktemp` still writes under the cache folder |
| requirement-domain-cloudflare-dns | domain | TP-CF-DNS-* · **TP-CF-REC-01..09** · TP-CF-ACTOR-* | **have** — stubbed curl; numbered live A board; actor verbs fail closed |
| requirement-dns-actor-table | architecture | TP-CF-ACTOR-01..09 · **TP-CF-REQ-19** | **have** — routed submit/approve/interactive; dest fence table ACT-M8; keep-latest duplicate inbound |
| requirement-dns-approver | architecture | TP-CF-APR-01..08 (peer) · **TP-CF-REQ-19** | **have** — identity `dns-adm`; hook plant moved to independent REQ |
| requirement-login-interactive-hook | architecture | TP-CF-APR-01..09 · **TP-LPU-08** | **have** — `.bashrc` / missing `.profile` heal; `/usr/local/bin/dns-review-hooks`; old `dns-cli` / `dns-cli-hook` / `login-review-hook` rewrite; `interactive` reviews `dns-adm` rc; skip names `login-hook-elev` |
| requirement-cloudflare-dns-mode | domain | TP-CF-MODE-01..08 have; 06/09/10 todo | stored mode + RR add/status + switch lock |
| requirement-cloudflare-dns-request | domain | TP-CF-REQ-01..21 | **have** — inbound JSON types; dest-written `submit_by` after format check; hyphenated subject basename; DNS dest rejects sudoer `kind`; keep-latest duplicate inbound; YAML review display on `approve` / `reject` / `interactive` |
| requirement-external-ipv4 | shell | TP-CF-IP-01..04, TP-CLI-04 | **have** — vault-free `ip`; IPv6 MUST NOT |
| requirement-application-local-vault | shell | TP-AV-01..08 have | specify + LPU dest = local vaults / global vault from ordinary login |
| requirement-cloudflare-vault | domain | TP-CF-VAULT-01..33 have | v2 zone-slot CRUD + list verify; default dest Implemented 1.8.0 |
| requirement-cloudflare-api | domain | TP-CF-DNS-* have; TP-CF-API-01..03 | envelope/pagination todo; argv token have; A only |

**Absent by design (no TP Core):** online-install, remote self-management, automatic channel checksum, folder-archive backup/restore, sudoers-manager extras.

**Honesty:** Type 0 TP-CLI / TP-LC (incl. **TP-CLI-14** dual mention · **TP-CLI-17** persistency folder · **TP-CLI-21** invalid menu pick reprints the same layer · **TP-CLI-22** DNS Features submenu · **TP-CLI-23** finished command returns to the top list · **TP-CLI-24** self-management submenu · **TP-CLI-25** `PROMPT_ASK_VALUE` · **TP-CLI-27** no captured `prompt_*` · **TP-CLI-26** persistency fail-close · **TP-SI-01/04/07/08** self-install copy + dest-mode), v2 vault TP-CF-VAULT-01..33, **TP-AV-01..08**, TP-CF-MODE-01..08, **TP-CF-REC-01..09**, TP-CF-APR-01..09, TP-LPU-01..09, TP-PRIV-01..10, TP-CF-ACTOR-01..09, TP-SUDOER-JSON-* (incl. **21**), **TP-CF-REQ-01..21**, **TP-ARSA-01/02**, **TP-FENCE-01..06**, **TP-FENCE-08**, and **TP-FENCE-09..17** are **have** against `src/dns-cli` **1.39.0** (incl. **TP-CLI-28** missing `mktemp`, menu numbers **TP-CLI-20** · **TP-CLI-22** · **TP-CLI-24**, **TP-UNAME**, **TP-LANG**, and live A board **TP-CF-REC-01..09**). **TP-FENCE-07** is **skip** (live sibling dest unknown-key; dest 1.8.1 still refuses `kind`).
