**file**: docs/requirements/requirement-shell-cli-language.md  
**Status**: Active (Version 1.0.1)  
**Area**: shell  
**Key**: `requirement-shell-cli-language`  
**Optional RQ-ID**: `RQ-SHELL-CLI-LANGUAGE`  
**Philosophy**: CIAO **v2.10.2** / CIAO-Lite (Caution • Intentional • Anti-fragile • Over-engineered / Over-protect)

## 1. Purpose

This requirement is the **product Single Source of Truth** for the **display language** of dns-cli’s numbered boards and for the human `help` usage line and the human `about` title.

Twenty-eight codes. Front row **7**. Child rows **71**–**98**. English is **71**. Magyar is **98**. Finnish is not a code. The saved line lives in the persistency folder from `requirement-shell-cli-storage`. Which front rows exist, and the English leaf sentences, stay on `requirement-shell-cli-default-interaction`.

### 1.1 Human-facing

**In one sentence:** On a real terminal, pick **7** and then **71**–**98** to choose the menu language; the choice is kept under this login and the front board comes back in that language.

| Box | Meaning | Example |
|-----|---------|---------|
| You / this login | Open language and pick a number | `dns-cli` then `7` then `72` |
| The other role | A script can force one run without writing the file | `DNS_CLI_LANG=zh-Hans dns-cli help` |
| Not this file | Which front rows exist, and the English board text | `requirement-shell-cli-default-interaction` |

| Includes | Excludes |
|----------|----------|
| Twenty-eight codes and front row **7** | Finnish; row **70**; row **99** |
| File `${HOME}/.local/dns-cli/language`, mode **0600** | Putting that file in the cache folder or the vault |
| `DNS_CLI_LANG` for this run only | `language` as an argv verb |

| Surface | What you open | What for |
|---------|---------------|----------|
| Front row **7** | language board | store one code |
| `dns-cli help` | command | the usage line follows the code |
| `dns-cli about` | command | the about title follows the code |

| You do… | What it means | What you type |
|---------|---------------|---------------|
| Keep Simplified Chinese | The file becomes `zh-Hans` and the front redraws | `7` then `72` |
| Look without saving | Back does not write the file | `7` then `0` |
| Force one run | The file stays as it was | `DNS_CLI_LANG=zh-Hans dns-cli help` |

---

## 2. Core Rules / Requirements (Mandatory)

### 2.1 Codes

| Code | Row | Short on the language board |
|------|-----|-----------------------------|
| `en` | **71** | `English` |
| `zh-Hans` | **72** | `简体中文` |
| `zh-Hant` | **73** | `繁體中文` |
| `es` | **74** | `Español` |
| `ar` | **75** | `العربية` |
| `fr` | **76** | `Français` |
| `pt` | **77** | `Português` |
| `ru` | **78** | `Русский` |
| `de` | **79** | `Deutsch` |
| `ja` | **80** | `日本語` |
| `ko` | **81** | `한국어` |
| `nl` | **82** | `Nederlands` |
| `el` | **83** | `Ελληνικά` |
| `hi` | **84** | `हिन्दी` |
| `bn` | **85** | `বাংলা` |
| `it` | **86** | `Italiano` |
| `tr` | **87** | `Türkçe` |
| `vi` | **88** | `Tiếng Việt` |
| `pl` | **89** | `Polski` |
| `uk` | **90** | `Українська` |
| `id` | **91** | `Bahasa Indonesia` |
| `th` | **92** | `ไทย` |
| `sv` | **93** | `Svenska` |
| `fa` | **94** | `فارسی` |
| `he` | **95** | `עברית` |
| `ro` | **96** | `Română` |
| `cs` | **97** | `Čeština` |
| `hu` | **98** | `Magyar` |

`en` is the default. **MUST NOT** add `fi`. **MUST NOT** print row **70** or row **99**. Shorts stay those endonyms in every UI language. The long on that board is “use ENDONYM for this menu” in the language that was current when the board was drawn.

Allow-list, and no other code: `en|zh-Hans|zh-Hant|es|ar|fr|pt|ru|de|ja|ko|nl|el|hi|bn|it|tr|vi|pl|uk|id|th|sv|fa|he|ro|cs|hu`.

### 2.2 Where the choice is stored

1. The leaf is `${PERSISTENT_STORAGE_DIR}/language`, which is `${HOME}/.local/${APP_NAME}/language`. **MUST NOT** put it in the cache folder. **MUST NOT** put it in the vault.
2. The file is one line, one allow-list code, then a newline. Mode **0600**. A trailing CR is ignored. Only the first line is read.
3. A missing file, an empty file, or any other first line means English. **MUST NOT** rewrite the file in that case.
4. `app_lang_load` sets `APP_LANG` **once**, at the start of `app_main`, after persistence is resolved and before the zero-argv split. **MUST NOT** call it again in that process.
5. When `DNS_CLI_LANG` is one allow-list code, that value wins at process start. It does not write the file. Empty `DNS_CLI_LANG` and `fi` do not override. A menu pick still writes the file and sets `APP_LANG` for the rest of that process.
6. `app_lang_save` writes the line and sets `APP_LANG` only after the write succeeds. A code outside the allow-list returns failure and leaves `APP_LANG` unchanged. `app_lang_save` **MUST NOT** call `util_resolve_persistent_storage`. A failed write warns in the language that was current before the failure, then the caller still returns to the front board.
7. A successful pick prints the saved-language line in the new language, then returns so the front board redisplays in that language. English saved line: `Language saved for this menu.` Simplified Chinese saved line: `已保存这个菜单的语言。`

### 2.3 Menu numbers

Front **7** opens the language board. **71** stores `en`. **72** stores `zh-Hans`. **98** stores `hu`. The other rows follow §2.1.

- **0** / `back` / `Back` / `q` / `Q` and the translated Back word return to the front board and do not write.
- An empty line stays on this board, warns, and does not write. It is not Back.
- EOF on `read` returns 0 (leave the program).
- **9** on this board is an invalid pick. It does not leave and it does not write.
- An invalid pick warns with `Next:` and reprints this board. English: `Not a menu choice. Next: enter 71-98, 0 back, or a listed language name.`
- `dns-cli language` **MUST** stay unknown. `language` is not a routed verb.
- Typed names on this board follow §2.1 (number, English name, code, endonym).
- Leaf command tokens on other boards stay English. Category shorts translate, except **sudoers**, which stays the English token.
- `app_menu_text` is pure data. Its body **MUST NOT** contain the lowercase letters `read` in a row. A missing key prints the key.
- English usage line stays `Usage:`. Simplified Chinese usage line is `用法:`. English about title stays `About / Diagnostics`. Simplified Chinese about title is `关于 / 诊断`. `SHORT_DESC` on the front header stays the Config sentence in English.

### 2.4 Sample

```sh
dns-cli
DNS_CLI_LANG=zh-Hans dns-cli help
DNS_CLI_LANG=en dns-cli about
```

---

## 3. Design Principles (CIAO / CIAO-Lite)

- One file, one code, mode **0600**.
- The override env does not rewrite the file.
- The language board is not an argv verb.

---

## 4. Protection Rule (Sacred)

**Future AI assistants, Grok, or maintainers MUST NOT**:

1. Add Finnish, print row **70**, or print row **99**.
2. Treat an empty line as Back, or treat **9** on this board as Exit.
3. Route `language` from `app_main`.
4. Store the language file in the cache folder or the vault.
5. Call `app_lang_load` again after a pick in the same process.
6. Capture `app_default_language_loop` with `$()` (its body contains `read`).
7. Put the four lowercase letters `read` in a row inside `app_menu_text`.

**Violating this rule is a critical CLI-surface regression.**

---

## 5. Related artifacts (versioned surface only)

| Artifact | Role |
|----------|------|
| `docs/requirements/index.md` | Registry |
| `docs/requirements/requirement-shell-cli-default-interaction.md` | Front row **7** and the other boards |
| `docs/requirements/requirement-shell-cli-storage.md` | Persistency folder that holds the language leaf |
| `./src/dns-cli` | Ship unit |

## Design-time verification

| TP family / ID | Suite | Status |
|----------------|-------|--------|
| **TP-LANG-01** | `tests/test_language.sh` | have (rows **71** and **98**; no **70**, no **99**, no Suomi; Back, empty, and a bogus pick do not write; **9** reprints) |
| **TP-LANG-02** | `tests/test_language.sh` | have (72 stores `zh-Hans`, mode **0600**; next run reads the file; `DNS_CLI_LANG` does not rewrite; `fi` does not override; a bogus file stays and shows English) |
| **TP-LANG-03** | `tests/test_language.sh` | have (`Usage:` / `用法:`; `About / Diagnostics` / `关于 / 诊断`; `language` is unknown; `app_menu_text` has no lowercase `read`) |

## Terminologies

### Menu layer

**Definition:** A menu layer is one numbered list that owns the current read on a terminal. The front board is one layer. The language board is another. A wrong pick reprints that same list. **0** returns to the previous board. End of input leaves the program. An empty line on the language board stays on that board.

**Human daily-life explanation:** A menu layer is this chalkboard, not the whole café. A wrong pick reprints this board. Walking out with **0** returns you to the previous board.

**Daily-life example:** The front board is one layer. The language board you open after picking **7** is another layer. Saying **9** on the language board reprints that board. It does not leave the program.

### Display language

**Definition:** The display language is the allow-list code that chooses the words on the numbered boards, the human help usage line, and the human about title. Leaf command tokens stay English. The token **sudoers** stays English. The short description on the front header stays the Config sentence in English.

**Human daily-life explanation:** You pick the language of the menu once. The next time you open the program, the same menu comes back in that language. A script can force one run without changing the saved choice.

**Daily-life example:** Pick **7** then **72**. The file becomes `zh-Hans`. The front board comes back in Simplified Chinese. `dns-cli help` then starts with `用法:`.

## 6. Status history

| Date | Status | Note |
|------|--------|------|
| 2026-11-27 | Active 1.0.1 | Terminology section before this history. Same codes and rows as 1.0.0. |
| 2026-11-27 | Active 1.0.0 | Twenty-eight codes, front **7**, rows **71**–**98**. English **71**. Magyar **98**. Finnish omitted. File mode **0600**. `DNS_CLI_LANG` wins and does not write. |

**Last Updated**: 2026-11-27  
**Owner**: project maintainers  
**Alignment**: Registry `docs/requirements/index.md`; **CIAO** (https://github.com/cloudgen/ciao); CIAO-Lite (https://github.com/cloudgen/ciao-lite).
