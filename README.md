# dns-cli - Cloudflare DNS CLI (local self-managed)

![Version](https://img.shields.io/badge/Version-1.39.0-blue?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)
[![CIAO](https://img.shields.io/badge/Philosophy-CIAO%20(Caution%20%E2%80%A2%20Intentional%20%E2%80%A2%20Anti--fragile%20%E2%80%A2%20Over--engineered)-purple.svg)](https://github.com/cloudgen/ciao)
[![Stars](https://img.shields.io/github/stars/cloudgen/dns-cli?style=flat-square)](https://github.com/cloudgen/dns-cli)

**dns-cli** stores Cloudflare API tokens in a vault on this machine and creates or updates IPv4 **A records**. One vault can hold many domains. Each domain is one API binding (one token, one zone, one `user_id`) and may hold many host names. The default is one IPv4 per host; **round-robin** allows several distinct IPv4 rows on the same name. IPv6 / AAAA are out of scope.

| You | Another role | Not this |
|-----|--------------|----------|
| Install the program, store a token, add or update an A record, drop a DNS request file | Dedicated account **dns-adm** reviews waiting files after `sudo dns-cli setup` | An online `curl\|sh` download; IPv6; putting the token on the command line |

At a keyboard, typing only `dns-cli` opens a numbered list: **1 DNS Features** (vault, ip, add, …), **5 sudoers** (grant and drafts), **6 self-management** (self-install, uninstall, where-is-me), and **7 language** (display language, rows **71–98**). In a script it prints help. Those family names are not commands you type after the program name. `self-install` copies **this file** (no download); it does **not** create Linux user `dns-adm`. Next: `sudo dns-cli setup`.

Install **location** is still **both**:

- **local** → `~/.local/bin/dns-cli` (this login)
- **global** → `/usr/local/bin/dns-cli` (root / `--global`)

The *channel* is local-only (no online `curl|sh`). Local vs global here means where the binary is placed, not an online vs offline download.

The Cloudflare API token stays in a **0600 file inside the vault**. It is never a CLI flag, never a request-JSON field, and never belongs in this README, reviews, or other public git text.

## Features

- **Self-management**: `self-install` (alias `install`), `uninstall`, `where-is-me`, `version`, `about`, `help`
- **No arguments**: at a keyboard, the numbered main menu; in a script, help (does not install, submit, or mutate DNS)
- **Numbered main menu**: `dns-cli` (keyboard, no args) or `dns-cli menu` (alias `main`); top list is **1 DNS Features**, **5 sudoers**, **6 self-management**, **7 language**; **102** `records` lists live A records by number, then add, update, remove, or test the API; a finished command returns to that top list; header **dns-cli**(*version*) - short description; row explain text is light gray italics; a wrong number reprints **that same list** so you can pick again
- **Managed binary dest mode**: local **0700** (this login); global **0755** (every user can run the shell ship unit)
- **Fail-closed**: unknown commands (including trimmed parent verbs) exit non-zero
- **Public IPv4 QA**: `ip` shows the same ipinfo lookup used by `add` / `update` / `status` (no vault)
- **Specify local vault**: `--vault-dir PATH` or `CF_VAULT_DIR` (absolute; not `/tmp` or `/dev/shm`)
- **Zone-slot CRUD**: `vault account` / `vault zone` add \| list \| modify \| remove; list JSON never includes the token
- **Token probe**: adding a zone token creates `_test_<UTC timestamp>` then deletes it; fail closed if the token cannot write DNS; probe label is **not** stored
- **Two A-record modes**: default `non-round-robin`; optional `round-robin`; switch locked when `ipv4_count` ≥ 2
- **Four DNS request types**: inbound JSON `add` / `update` / `remove` / `mode` — **no token in the file**. Anyone queues with `submit`. Dedicated account **dns-adm** reviews with `approve` / `reject` / `interactive` (yes/no after a format check; the JSON `subject` is the user, not the filename). Testers `fence-test` / `test-json-format` check a local JSON file (not the waiting folder). `submit` stamps which program and version queued the file
- **Dedicated account**: `sudo dns-cli setup` creates `dns-adm` plus that account’s vault folder; `remove-lpu` tears it down; `print-sudoers` **prints the sudoer file** (does not install it)
- **JSON grant files**: `generate-sudoer-request` / `submit-sudoer-request` queue a grant so **this login** may run `dns-cli` as `dns-adm`. First-time `setup` also queues the login-hook grant (`dns-adm` may `sudo -n dns-review-hooks interactive`) when sibling `sudoer-cli` exists. This product does not write `/etc/sudoers.d`
- **CIAO / CIAO-Lite** defensive design (Protection Zones, `out_*` output SSOT)

## Quick Installation

**Local (this login):**

```sh
# From this repository checkout
sh src/dns-cli self-install
# or force refresh after updates
sh src/dns-cli self-install --force

# Ensure ~/.local/bin is on PATH, then:
dns-cli version
```

**Global (multi-user hosts):**

```sh
sudo src/dns-cli self-install --force
# or: sudo sh src/dns-cli self-install
# Managed binary mode is 0755 so every user can run the shell ship unit.
# Local (this-login) dest mode is 0700.
```

This product is **local-only** for its install channel (no default `SCRIPT_URL` download). When `$0` is this script, `self-install` **copies that file**. Global vs local here means install *location*, not an online channel.

`sudo dns-cli self-install` does **not** create Linux user **`dns-adm`**. After a global install:

```sh
sudo dns-cli setup
```

**Main menu** (`dns-cli` or `dns-cli menu` at a real terminal; `9` leaves). Pick **1** / **DNS Features** for daily DNS work (**11–19**, **101**, and **102**; `0` back). **102** `records` lists the live A records by number, then add, update, remove, or test the API. Pick **5** / **sudoers** for grant and drafts (**51–53** and **56**; `0` back). Pick **6** / **self-management** to place, remove, or locate this program (**62**, **63**, **67–69**; `0` back). Pick **7** / **language** for the display language (**71** English through **98** Magyar; `0` back). Side lists have no Exit row. After a listed command finishes you are back on this top list. A number that is not on the list prints **that same list** again. Off-TTY these commands print help. Family names are not typed CLI commands.

```text
[INFO] **dns-cli**(*1.39.0*) - Cloudflare DNS CLI (vault + IPv4 A records)
1. **DNS Features**: *Daily DNS work*
5. **sudoers**: *Grant and drafts*
6. **self-management**: *Self-install, uninstall, where-is-me*
7. **language**: *display language for this menu*
9. Exit
Choice: 
```

![Front board](screenshots/front-posix.png)

Pick **1** — DNS Features (all daily DNS verbs):

```text
[INFO] **dns-cli**(*1.39.0*) - DNS Features (daily DNS work)
11. **vault**: *Store or inspect Cloudflare vault*
12. **ip**: *Show public IPv4 (no vault)*
13. **add**: *Ensure one A record*
14. **update**: *Update existing A record*
15. **remove**: *Delete managed A record*
16. **status**: *Show public IP and DNS A records*
17. **submit**: *Queue a DNS request JSON file*
18. **approve**: *Apply a waiting DNS request*
19. **reject**: *Decline a waiting DNS request*
101. **interactive**: *Review waiting DNS requests one by one*
102. **records**: *List live A records, then add, update, remove, or test the API*
0. Back
Choice: 
```

![DNS Features board](screenshots/dns.png)

Pick **102** — live A records (row numbers are the records; `0` returns to the top list):

```text
[INFO] **dns-cli**(*1.39.0*) - live A records (example.com)
1. home.example.com: 203.0.113.10
2. www.example.com: (no A record)
test-api  Prove the zone token (create then delete a temporary A record)
0. Back
Choice: 
```

Pick a row, then `add`, `update`, or `remove`. `status` still only reports one name and does not change DNS.

Pick **5** — sudoers (all grant/draft/LPU verbs):

```text
[INFO] **dns-cli**(*1.39.0*) - sudoers (grant and drafts)
51. **generate-sudoer-request**: *Write a local JSON grant you can review*
52. **submit-sudoer-request**: *Queue a type-2-switch grant as this login*
53. **print-sudoers**: *Print the sudoer file (does not install dest)*
56. **remove-lpu**: *Remove Linux user dns-adm*
0. Back
Choice: 
```

![Sudoers board](screenshots/sudoers.png)

Pick **6** — self-management (local lifecycle; no online update channel):

```text
[INFO] **dns-cli**(*1.39.0*) - self-management (place, remove, locate)
62. **version**: *Show local version*
63. **about**: *Show diagnostics (Type 0 + vault fields, no token)*
67. **self-install**: *Place this CLI (copy this file; no download)*
68. **uninstall**: *Remove managed binary (confirm or --force)*
69. **where-is-me**: *Show running and install paths*
0. Back
Choice: 
```

![Self-management board](screenshots/self-management.png)

Pick **7** — language (rows **71–98**; English first, Magyar last). The board below is the live list:

```text
[INFO] **dns-cli**(*1.39.0*) - language
71. **English**: *use English for this menu*
72. **简体中文**: *use 简体中文 for this menu*
73. **繁體中文**: *use 繁體中文 for this menu*
74. **Español**: *use Español for this menu*
75. **العربية**: *use العربية for this menu*
76. **Français**: *use Français for this menu*
77. **Português**: *use Português for this menu*
78. **Русский**: *use Русский for this menu*
79. **Deutsch**: *use Deutsch for this menu*
80. **日本語**: *use 日本語 for this menu*
81. **한국어**: *use 한국어 for this menu*
82. **Nederlands**: *use Nederlands for this menu*
83. **Ελληνικά**: *use Ελληνικά for this menu*
84. **हिन्दी**: *use हिन्दी for this menu*
85. **বাংলা**: *use বাংলা for this menu*
86. **Italiano**: *use Italiano for this menu*
87. **Türkçe**: *use Türkçe for this menu*
88. **Tiếng Việt**: *use Tiếng Việt for this menu*
89. **Polski**: *use Polski for this menu*
90. **Українська**: *use Українська for this menu*
91. **Bahasa Indonesia**: *use Bahasa Indonesia for this menu*
92. **ไทย**: *use ไทย for this menu*
93. **Svenska**: *use Svenska for this menu*
94. **فارسی**: *use فارسی for this menu*
95. **עברית**: *use עברית for this menu*
96. **Română**: *use Română for this menu*
97. **Čeština**: *use Čeština for this menu*
98. **Magyar**: *use Magyar for this menu*
0. Back
Choice: 
```

![Language board](screenshots/language.png)

After **72**, the front board comes back in Simplified Chinese. Command names you type stay English. **sudoers** stays the English token.

```text
[INFO] **dns-cli**(*1.39.0*) - Cloudflare DNS CLI (vault + IPv4 A records)
1. **DNS 功能**: *日常 DNS 工作*
5. **sudoers**: *授权与草稿*
6. **自我管理**: *自行安装、卸载、我在何处*
7. **语言**: *这个菜单的显示语言*
9. 退出
选择: 
```

![Front board in Simplified Chinese](screenshots/front-zh-Hans.png)

**Source repository:** [cloudgen/dns-cli](https://github.com/cloudgen/dns-cli)  
Config identity: `REPO_USER=cloudgen`, `REPO_NAME=dns-cli` (override with env if needed; does not enable online install while `SCRIPT_URL` is empty).

## Usage

```sh
dns-cli help
dns-cli menu
dns-cli about
dns-cli --json about

dns-cli self-install
dns-cli --vault-dir /path/to/vault vault account add example.com \
  --user-id 0123456789abcdef0123456789abcdef \
  --zone-id 0123456789abcdef0123456789abcdef \
  --account-id 0123456789abcdef0123456789abcdef \
  --subdomain office \
  --token-file /path/to/token   # file mode 0600; never --token
dns-cli --vault-dir /path/to/vault vault account list
dns-cli --vault-dir /path/to/vault --domain example.com --subdomain office add --ip 203.0.113.10
dns-cli --vault-dir /path/to/vault --domain example.com --subdomain office status
dns-cli ip
dns-cli test-json-format --file ./20260821-alice-add-1.json
dns-cli fence-test --file tests/fixtures/fence-test/pass/20260821-alice-add-1.json
dns-cli fence-test --dir tests/fixtures/fence-test/pass
dns-cli uninstall --force
```

`--user-id` / `--zone-id` / `--account-id` above are **documentation hex**, not live Cloudflare ids. Put the real token only in a **0600 file**; never paste it into chat, argv, JSON, or git.

**Environment (selected):**

| Variable | Role |
|----------|------|
| `REPO_USER` | Git host owner (default `cloudgen`) |
| `REPO_NAME` | Git repository name (default `dns-cli`) |
| `SCRIPT_URL` | Online install channel (default **empty** — local only) |
| `USER_BIN` | Per-user install destination (default `~/.local/bin`) |
| `GLOBAL_BIN` | Global install destination (default `/usr/local/bin`) |
| `CF_VAULT_DIR` | Override local application vault (absolute; `--vault-dir` wins) |

### Non-round-robin vs round-robin

Cloudflare **round-robin** here is **several type=A rows** on one FQDN, each a **different public IPv4**. It is not Cloudflare Load Balancing and not AAAA.

| | `non-round-robin` (default) | `round-robin` |
|--|-----------------------------|---------------|
| Meaning | This FQDN has **at most one** IPv4 | This FQDN may have **many** distinct IPv4 A rows |
| `add` | No A → create. Same IP → `already`. Different IP → **overwrite** that one A | Absent IP → **append** a new A. Same IP → `already`. Does **not** overwrite others |
| `update` | Overwrite the single A (none → `dns_missing`) | N>1 needs `--from OLD`. Else `dns_target_required` |
| `remove` | Delete the one A (none → success no-op) | N>1 needs `--ip`. Else `ip_required` |
| `status` | Read-only. N>1 is drift (`dns_multi_record`) | Read-only. N≥2 **succeeds** and lists every A |

`ipv4_count` is the number of type=A rows Cloudflare returns for that FQDN. AAAA / CNAME / TXT do not count.

**Switch** (`vault subdomain mode <label> <mode>`) is an explicit stored-mode change. It does **not** create or delete A rows. It is allowed only when `ipv4_count` is **0 or 1**. To leave round-robin when N≥2, remove A rows first, then switch. `--force` collapse is **repair** of non-round-robin drift, not a way to enter round-robin.

Typical sequence to put a second IPv4 on `api`:

1. `vault subdomain mode api --mode round-robin` (only if count is 0 or 1)
2. `add --ip 203.0.113.20` (appends)

### File-based JSON approval (law)

This is the same **folder = state, JSON = proposal** machine used elsewhere in the house: a normal user **drops** a self-scoped JSON file into an **inbound** directory; an approver **re-checks** that JSON and **moves** the file to accepted or declined. The CLI allocates the basename. The submitter does not choose the dest name.

| Piece | Rule |
|-------|------|
| State | Three directories: inbound → accepted \| declined |
| Proposal | One JSON object; closed schema |
| Submit | You write the file (self-scope: subject = you) |
| Approve | **dns-adm** re-validates, then **moves** the file and applies the change |
| Token | **Never** in the JSON. Token stays in the vault. Unknown keys fail closed |
| Basename | `YYYYMMDD-<subject>-<action>-<n>.json` (allocator-owned) |

Exactly **four** request `action` values. Read-only verbs (`status`, `ip`, `show`) are **not** submissions. `vault account add` is **store**, not a public DNS request. `--force` collapse is **repair**, not a type.

| `action` | Proposes | Approve dest |
|----------|----------|--------------|
| `add` | One IPv4 A (create or append per stored mode) | DNS `add` |
| `update` | Overwrite one existing IPv4 A | DNS `update` (round-robin N>1 needs `from_ipv4`) |
| `remove` | Delete one IPv4 A | DNS `remove` (round-robin N>1 needs `ipv4`) |
| `mode` | Switch stored mode only | `vault subdomain mode` — **no** A-row write |

Operators run `add` / `update` / `remove` / `vault subdomain mode` **directly** (`--vault-dir` is enough). `sudo dns-cli setup` creates `dns-adm`. Interactive `dns-adm` **heals** the login-hook rc and records who dropped the file after the JSON-format check. The inbound folder + `submit` / `approve` / `reject` / `interactive` review loop are live. Empty argv still must not submit or approve.

### Actor table (who may submit / approve)

This table is **DNS inbound only**. Sudoer print / JSON submit uses the next table.

| Role | Who | Type | May | Must not |
|------|-----|------|-----|----------|
| **Submitter** | **Anyone** — any login (example `alice`) | 0 | Drop a self-scoped JSON file into inbound (`submit`) | Submit for someone else; hold the API token |
| **Subject** | Same person as the submitter | — | Appear in the filename and JSON `subject` | Be another login |
| **Approver** | **`dns-adm`** | 1 | Re-check JSON; **move** inbound → accepted/declined; apply dest | Invent a second approver account |
| **Allocator** | `dns-cli` Type 0 `submit` | 0 | Name the file `YYYYMMDD-<subject>-<action>-<n>.json` | Trust a caller-chosen dest name |
| **Day-to-day operator** | **`dns-adm`** (same account) | 2 | Day-to-day vault + DNS on the default vault | — |
| **Root session** | Already-root login | 1 | Same review/setup verbs as `dns-adm` | Submit as another subject |

**Anyone** may submit a **DNS** request (as themselves). Only **`dns-adm`** approves DNS inbound. There is no `dns-apr`.

### Role table (print sudoer file + JSON sudoer submit)

| Role | Who | Type | May | Must not |
|------|-----|------|-----|----------|
| **Printer** | Any login | 0 | `print-sudoers` — print the sudoer **file** (Table A text) | Write `/etc/dns-adm/sudoers` or `/etc/sudoers.d` |
| **Generator** | Same login | 0 | `generate-sudoer-request` — local JSON grant | Write inbound or `/etc` |
| **Submitter** | Same login (self-scope) | 0 | `submit-sudoer-request` — queue **`type-2-switch`** JSON to sibling `sudoer-cli` | Queue `login-hook-elev`; approve; `mkdir` inbound; write `/etc/sudoers.d` |
| **Hook auto-submitter** | Host admin | 1 | `setup` queues **`login-hook-elev`** when sibling exists | Fail setup when sibling is absent; write `/etc/sudoers.d` |
| **Subject** | Same person as the submitter | — | JSON `username` | Be another login |
| **Allocator** | Sibling `sudoer-cli` | 0 | Name the inbound file | Be this product |
| **Sibling approver** | **`sudoer-adm`** | 1 | Move inbound; dest `/etc/sudoers.d/dns-cli-<user>` | Be `dns-adm` |
| **F6 installer** | Host admin (`sudo dns-cli setup`) | 1 | Install the printed sudoer file to `/etc/dns-adm/sudoers` | Write `/etc/sudoers.d` from this product |
| **Day-to-day operator** | **`dns-adm`** | 2 | Run the managed binary after a live grant | Approve sudoer JSON |

`dns-cli submit` is DNS inbound (Implemented). `dns-cli submit-sudoer-request` is the **`type-2-switch`** JSON queue (Implemented). `setup` auto-queues **`login-hook-elev`**. `dns-adm` ≠ `sudoer-adm`.

### Approval procedure (interactive hook after login)

1. **Anyone** runs `dns-cli submit` (self-scope JSON only).  
2. **`dns-adm`** logs in on a **TTY**.  
3. A `.bashrc` hook runs **once** per session: `sudo -n /usr/local/bin/dns-review-hooks interactive`. `setup` creates that name as a symlink to `/usr/local/bin/dns-cli` when it is missing (it will not replace a hook you already pointed at another similar program). This product does **not** plant leftover `dns-cli-hook` and does **not** point `dns-adm` at sibling `login-review-hook`.  
4. **At the beginning**, `interactive` keeps the **latest** waiting file per dest (`domain_id` + `subdomain`) and moves older duplicates to declined (no dest write, no yes/no).  
5. Then `interactive` takes file-ownership of remaining inbound JSON as **`dns-adm`**.  
6. For each remaining file, dest **fences first** (JSON format check). If the file is not a valid request, dest **explains** that in ordinary words and **does not** ask yes or no.  
7. If the file is valid, dest shows the waiting body as **YAML** (easier to read than JSON) and asks **one** question: **yes** = approve, **no** = reject (Enter = no). There is no skip or quit. The waiting file on disk stays JSON.  
8. Yes or no **moves** the file (that move assumes the ownership change in step 5). Yes also applies the dest DNS/mode verb.  
9. Empty inbound → exit 0; the login continues to a shell.  
10. `scp` / no TTY → the hook does nothing. `sudo -n` fail → warning with next step (`sudoer-cli interactive` as `sudoer-adm` to approve `login-hook-elev`); login still succeeds. That grant is **not** F6 (`%sudo ALL=(dns-adm)`).  
11. `dns-cli` with no arguments at a keyboard opens the **numbered main menu**, not review. Off-TTY (scripts, pipes) it remains **help**.

When `dns-adm` runs `dns-cli` **interactively**, the CLI **heals** the hook: it appends the snippet to `~/.bashrc` if missing, **rewrites** old `dns-cli interactive`, `dns-cli-hook`, and `login-review-hook` lines to `/usr/local/bin/dns-review-hooks`, and **creates** `~/.profile` (only if that file does not exist) so a login shell sources `.bashrc`. An existing `.profile` is never overwritten.

Do not put the token in the JSON, `.bashrc`, `.profile`, or this README.

## Examples

```sh
# Local install (user bin)
sh src/dns-cli self-install

# Diagnostics (no token)
dns-cli about
dns-cli --json version
dns-cli ip
dns-cli --json ip

# Specify vault — as the invoking user (not dns-adm)
dns-cli --json --vault-dir /path/to/vault vault account list
dns-cli --json --vault-dir /path/to/vault --domain example.com \
  --subdomain office add --ip 203.0.113.10
dns-cli --json --vault-dir /path/to/vault --domain example.com \
  vault subdomain mode api --mode round-robin
dns-cli --json --vault-dir /path/to/vault --domain example.com \
  --subdomain api add --ip 203.0.113.20
dns-cli --json --vault-dir /path/to/vault --domain example.com \
  --subdomain api update --from 203.0.113.20 --ip 203.0.113.21
dns-cli --json --vault-dir /path/to/vault --domain example.com \
  --subdomain api --ip 203.0.113.21 remove
```

### DNS request JSON samples (law shape)

Fictional apex `example.com` and documentation IPv4s (`203.0.113.0/24`). **MUST NOT** copy a live token, zone id, account id, or host vault path into a submission or into git.

**`add` — non-round-robin** (default; one IPv4). Basename: `20260817-alice-add-1.json`

```json
{
  "schema_version": 1,
  "purpose": "Point office to this host public IPv4",
  "subject": "alice",
  "action": "add",
  "domain_id": "example.com",
  "subdomain": "office",
  "ipv4": "203.0.113.10",
  "ttl": 300,
  "proxied": false
}
```

**`add` — round-robin** (append a distinct IPv4; stored mode on `api` is already `round-robin`). Basename: `20260817-alice-add-2.json`

```json
{
  "schema_version": 1,
  "purpose": "Add second A for api round-robin",
  "subject": "alice",
  "action": "add",
  "domain_id": "example.com",
  "subdomain": "api",
  "ipv4": "203.0.113.20"
}
```

**`update` — non-round-robin** (overwrite the single A). Basename: `20260817-alice-update-1.json`

```json
{
  "schema_version": 1,
  "purpose": "Move office A to the new egress IPv4",
  "subject": "alice",
  "action": "update",
  "domain_id": "example.com",
  "subdomain": "office",
  "ipv4": "203.0.113.11"
}
```

**`update` — round-robin** (which A, via `from_ipv4`). Basename: `20260817-alice-update-2.json`

```json
{
  "schema_version": 1,
  "purpose": "Replace one api A with a new IPv4",
  "subject": "alice",
  "action": "update",
  "domain_id": "example.com",
  "subdomain": "api",
  "from_ipv4": "203.0.113.20",
  "ipv4": "203.0.113.21"
}
```

**`remove` — non-round-robin**. Basename: `20260817-alice-remove-1.json`

```json
{
  "schema_version": 1,
  "purpose": "Drop office A; host is decommissioned",
  "subject": "alice",
  "action": "remove",
  "domain_id": "example.com",
  "subdomain": "office"
}
```

**`remove` — round-robin** (one IPv4). Basename: `20260817-alice-remove-2.json`

```json
{
  "schema_version": 1,
  "purpose": "Remove one api A after that backend left",
  "subject": "alice",
  "action": "remove",
  "domain_id": "example.com",
  "subdomain": "api",
  "ipv4": "203.0.113.21"
}
```

**`mode` — enter round-robin** (`ipv4_count` must be 0 or 1). Basename: `20260817-alice-mode-1.json`

```json
{
  "schema_version": 1,
  "purpose": "Allow api to hold more than one IPv4",
  "subject": "alice",
  "action": "mode",
  "domain_id": "example.com",
  "subdomain": "api",
  "mode": "round-robin"
}
```

**`mode` — return to non-round-robin** (count still 0 or 1). Basename: `20260817-alice-mode-2.json`

```json
{
  "schema_version": 1,
  "purpose": "api is single-homed again",
  "subject": "alice",
  "action": "mode",
  "domain_id": "example.com",
  "subdomain": "api",
  "mode": "non-round-robin"
}
```

A `mode` file **must not** carry `ipv4`. Do not use `mode` to add a second address — switch first, then `add`.

## Platform Compatibility

| Platform | Status |
|----------|--------|
| Linux, `/bin/sh` (dash/bash) | Supported |
| `mktemp`, `date`, `curl`, `python3` or `jq` | Required (`python3` for v2 vault JSON) |
| macOS / BSD | Not primary; GNU `stat`/`sed -E` assumptions may differ |

## Related Projects

- [selfmanaged](https://github.com/cloudgen/selfmanaged) — related Type 0 product (online channel); **not** this product’s origin
- [folder-backup](https://github.com/cloudgen/folder-backup) — related product (backup/restore/sudoers); **not** this product’s origin
- [CIAO Defensive Programming](https://github.com/cloudgen/ciao)
- [CIAO-Lite](https://github.com/cloudgen/ciao-lite)

## Contributing

Keep changes surgical. Honor **CIAO-Lite Protection Zones** in `src/dns-cli`. Product behavior must stay consistent with live `docs/requirements/requirement-*.md`. Run `sh tests/run.sh` before proposing commits (that suite stays **offline**).

**Public-surface leak review (required):** do not commit Cloudflare API tokens, Bearer lines, vault token files, live `--token-file` contents, host SSH vault paths, or real zone/account/user ids copied from a dashboard session. JSON examples use documentation IPv4s only. Reviews and commit-check treat a pasted `cfut_…` / `ghp_…` value on `README.md`, `CHANGELOG.md`, `SECURITY.md`, `reviews/**`, or `docs/requirements/**` as a **Block**. Prefer `--token-file` (mode 0600) and `curl --config`; never `--token` on argv.

## License

MIT License — see [`LICENSE.md`](./LICENSE.md).

## Last Update

2026-11-27 — version **1.39.0** (front **1** / **5** / **6** / **7** / **9**; language **71–98**; `util_uname` and `--uname-s` / `--uname-a`). README boards captured from this ship unit.
2026-09-30 — version **1.38.0** (`records` lists live A records by number, then add, update, remove, or test the API; menu **102**).
2026-09-30 — version **1.37.0** (main-menu children keep the parent number: DNS **11–19** and **101**, sudoers **71–73** and **76**, self-management **82** / **83** / **87–89**; submenu back is **0**).
2026-09-30 — version **1.36.0** (a missing `mktemp` still writes scratch under the cache folder; a scratch directory is mode `0700`).
2026-09-27 — version **1.35.0** (cache folder is per login and per process; Linux `/dev/shm/cache/...`, Git Bash and Mac `/tmp/cache/...`; a skipped folder is silent).
2026-09-23 — version **1.34.0** (cache leaf on `/dev/shm` and `/tmp` names this login; `prompt_ask` assigns `PROMPT_ASK_VALUE` in this shell).
2026-09-17 — version **1.33.0** (`setup` `chown`s `${HOME}/.local` to `dns-adm`; no `-R`).
2026-09-17 — version **1.32.0** (`$(prompt_ask)` UI on stderr + `/dev/tty`; persistency `out_die` in this shell).
2026-09-17 — version **1.31.0** (re-specialized from **selfmanaged**; local-only trim; `self-install` copies this file; dest 0700 local / 0755 global).
2026-09-16 — version **1.29.0** (dest human `approve` / `reject` show the waiting body as YAML).
2026-09-16 — version **1.28.0** (main menu **8** is family **self-management**; **sudoers** moves to **7**).
2026-09-16 — version **1.27.0** (a finished menu command returns to the top list).
2026-09-16 — version **1.26.0** (main menu **1 DNS Features** / **8 sudoers**; daily DNS verbs on the second layer).
2026-09-13 — version **1.25.0** (doorbell `/usr/local/bin/dns-review-hooks`; heal rewrites old `dns-cli`, `dns-cli-hook`, and `login-review-hook`).
2026-09-13 — version **1.24.0** (wrong menu pick reprints that same numbered list on every layer).
2026-09-08 — version **1.23.0** (login-hook skip names `login-hook-elev` next; Type 1 `interactive` reviews `dns-adm` rc).
2026-09-08 — version **1.22.0** (independent login-hook requirement; `/usr/local/bin/dns-cli-hook` soft link; heal rewrites old hook).
2026-09-06 — version **1.21.0** (login-hook `interactive` shows the waiting body as YAML).
2026-09-06 — version **1.20.0** (login-hook `interactive` keeps the latest duplicate inbound request per dest).
2026-09-06 — version **1.19.0** (hyphenated login in DNS request names; README people-first Features; menu invalid-choice wording).
2026-09-03 — version **1.18.0** (main menu daily DNS work + family **sudoers** submenu).
2026-09-03 — version **1.17.0** (TTY empty argv opens the numbered main menu; off-TTY stays help).
Earlier versions: [`CHANGELOG.md`](./CHANGELOG.md).
