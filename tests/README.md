# Tests — dns-cli

## Run

```sh
./tests/run.sh
# or
sh tests/run.sh
sh tests/run.sh menu
sh tests/run.sh uname
```

One name runs that subject alone. Subjects: `cli`, `menu`, `actor`, `docs`, `fence`, `uname`, `language`, `lifecycle`, `vault`, `dns`, `ip`, `approver`, `lpu`, `request`, `all`.

Exit **0** when all assertions pass; **1** on failure; **2** if the ship unit is missing or the subject name is unknown. The runner exports `DNS_CLI_LANG=en`.

## Layout

| File | Focus | TP families |
|------|--------|-------------|
| `run.sh` | Entrypoint | — |
| `helpers.sh` | Asserts + isolated HOME | — |
| `test_cli.sh` | CLI surface, Type N empty argv, offline reject, trimmed-verb reject, **per-login per-process cache folder + persistency folder**, **prompt `$()` capture**, **persistency fail-close parent** | **TP-CLI-01..13** · **TP-CLI-17** · **TP-CLI-25..28** |
| `test_menu.sh` | Numbered boards: front **1** / **5** / **6** / **7** / **9**, DNS, sudoers, self-management | **TP-CLI-18..24** |
| `test_actor.sh` | DNS actor routing, actor catalog, dest-fence requirement text | **TP-CF-ACTOR-*** · **TP-ARSA-*** · **TP-FENCE-01..04** · **TP-AV-08** |
| `test_docs.sh` | Dual mention, samples, §1.1 Human-facing | **TP-CLI-14** · **TP-CLI-15** · **TP-CLI-16** |
| `test_fence.sh` | `test-json-format`, `fence-test`, prevention catalog | **TP-FENCE-08..17** · **TP-PREV-01** |
| `test_uname.sh` | `util_uname` and `--uname-s` / `--uname-a` | **TP-UNAME** |
| `test_language.sh` | Display language **71–98** and the language file | **TP-LANG** |
| `fixtures/fence-test/` | Local corpus for Type 0 `fence-test` (`pass/` / `match/`) | **TP-FENCE-09..14** |
| `test_local_lifecycle.sh` | self-install / uninstall / where-is-me; dest 0700/0755 | **TP-LC-*** · **TP-SI-*** |
| `test_cf_vault.sh` | Vault 0700/0600, HOME fail-closed, last-label, redaction, **`--vault-dir` specify** | **TP-CF-VAULT-*** · **TP-AV-*** |
| `test_cf_dns.sh` | Single A, add-implies-update, `--force`, stubbed curl | **TP-CF-DNS-*** · **TP-CF-MODE-*** |
| `test_cf_ip.sh` | Vault-free public IPv4 display | **TP-CF-IP-*** |
| `test_cf_lpu.sh` | `setup` / `remove-lpu` / `print-sudoers` / generate+submit JSON sudoer + dest-owned queued allowlist (stub `CF_TEST_LPU=1`) | **TP-LPU-*** · **TP-PRIV-*** · **TP-SUDOER-JSON-*** · **TP-FENCE-05** · **TP-FENCE-07** |
| `test_cf_approver.sh` | Login-hook plant / heal of `dns-adm` rc; old `dns-cli`, `dns-cli-hook`, and `login-review-hook` → `dns-review-hooks` | **TP-CF-APR-01..09** |
| `test_cf_request.sh` | DNS inbound `submit` / `approve` / `reject` + closed schema; DNS dest rejects sudoer `kind`; Type 0 stamps `submit_app` / `submit_version`; hyphenated basename; keep-latest duplicate inbound; YAML review display | **TP-CF-REQ-*** (incl. **TP-CF-REQ-18** · **TP-CF-REQ-19** · **TP-CF-REQ-20**) · **TP-FENCE-06** |
| `test_cf_live.sh` | Optional live `crms.hk` as invoking user (not `dns-adm`) | **TP-CF-LIVE-*** |
| `live/` | Seed / discover / teardown for Type 0 specify vault | — |
| `fixtures/cf_curl_stub.sh` | Offline Cloudflare/ipinfo stand-in | — |

## Isolation

- Temp `HOME` + `USER_BIN` + redirected `GLOBAL_BIN` for install tests  
- **No** public network on `./tests/run.sh`  
- **No** write to `/etc` or `/var/backup`  
- Live `crms.hk` verify is **opt-in**: `CF_LIVE=1 sh tests/test_cf_live.sh` as the invoking user with `--vault-dir` (see `tests/live/README.md`). Never `dns-adm`.

## Ship unit under test

`src/dns-cli`

## Maps

Product TP map: `reviews/test-plan.md`  
RTM: `reviews/requirement-test-matrix.md`
