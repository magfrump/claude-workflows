Commit: d95c351a
Loop closed at d95c351a

# Code Review Rubric

**Scope:** feat/board-html, ad2dcd30..d95c351a | **Reviewed:** 2026-11-24 | **Status: 🟢 PASSES** — 0 red, 0 amber unresolved

Two passes by a fresh general-purpose reviewer (correctness, escaping and injection, atomic write, regressions, vacuous tests, docs against code, S3/S8/H2). Round 1 over 18ccaeb8; round 2 over the fixes. Details: `docs/working/research-2026-11-24-board-html.md`, "Review-fix loop".

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | none | — | — | — | — | — | — | — |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `opened_of` ran inside `$(...)`, which does not inherit errexit, so an awk failure gave a silent empty date while the comment said the read stops (H2) | Correctness | Medium | reviewer round 1 | for-author | — | ✅ Fixed in 51316881 (a failed awk returns 1; FP-190) | — |
| A2 | The drop set held literal bidi and separator characters in the Python source (Trojan Source shape; unreadable by eye) | Security | Medium | reviewer round 1 | for-author | — | ✅ Fixed in 51316881 (`\u` escapes) | — |

---

## 🟢 Consider

| # | Finding | Status |
|---|---|---|
| G1 | The page names `board.sh answer-file`, which is unit 2's (feat/board-answer-file); both branches rewrite the usage line | merge-order note for the cycle |
| G2 | Alarm lines matched by substring | fixed 51316881 (line prefixes) |
| G3 | Cut counted characters after the drop, not bytes before it | fixed 51316881 |
| G4 | No fsync before rename; the page's 0600 mode undocumented | fixed 51316881 |
| G5 | An unparseable main date printed an empty age | fixed 51316881 |
| G6 | Static check, listing equality, mode and symlink tests missing | fixed 51316881 |
| G7 | One awk per shown entry, listing mode too | accepted: small at current sizes |
| N1 | Weekly line cut twice (doubled marker) | fixed d95c351a |
| N2 | Test's href pattern weak | fixed d95c351a |
| N3 | `data:`/`src=` test patterns could fail on fixture text | accepted: no fixture holds them |
