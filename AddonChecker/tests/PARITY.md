# Parity with the scripts this helper replaces

Before version 1.0.0, the helper and the older build scripts it replaces were run over the same 16 addons (521 files, about 219,000 lines) as they stood on 2026-12-24. For every rule that both have, the lists of findings (file and line) were compared.

## Result

No differences. Each rule found the same lines in both:

| Rule | Findings in both |
|---|---|
| `color-by-hand` | 4 |
| `debug-print` | 3 |
| `divider-line` | 10 |
| `effect-unit-in-lua` | 1 |
| `global-field-function` | 7 |
| `handler-in-loop` | 50 |
| `history-comment` | 13 |
| `library-min-old` | 11 |
| `long-comment` | 5 |
| `or-after-call` | 15 |
| `own-helper` | 9 |
| `saved-data-servers` | 3 |
| `several-statements` | 26 |
| `wide-line` | 862 |

Every other rule that both have found nothing in both. The limits were the defaults in rules.json, plus two extra history words that only our own rules file uses.

`global-name` and `no-such-game-function` were compared with a Lua linter instead: the same global names in both.

## Where the helper differs on purpose

1. A call to a function the addon does not make, while a library the manifest lists (also an optional one) is not installed next to it, is one note, not a finding. The function may well come from that library.
2. A call that the code first tests for (`if SomeFunction then SomeFunction() end`, `if SomeFunction ~= nil ...`) is not reported as a missing game function.
3. History in comments: dates written like 2026-12-24 do not count, because data tables and links use that form. Dates like 2026.12.24, and version notes like "(1.2.3)", do.
4. A saved-data call written over several lines is read as one call.

Our own build gate runs both and compares them until the older scripts are retired.
