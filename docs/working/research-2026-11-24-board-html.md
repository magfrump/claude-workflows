# Research: `board.sh html [OUT]`, the board's static HTML page

**Date:** 2026-11-24 · **Brief:** `docs/working/briefs/2026-11-24-board-html.md` · **Branch:** feat/board-html · **Spec:** "Unit 3: the HTML page" in `docs/working/design-2026-11-23-board-html-and-answers-file.md`

Failure-pattern grep: html|escap|atomic|rename|partial file|half-written|pipefail|sigpipe over docs/failure-patterns.md: FP-043 (a rename/replace that follows a hardlink out of bounds; here the rename is inside a directory the owner names, the temp file made by mkstemp beside OUT, and os.replace swaps a symlink at OUT itself rather than writing through it) and FP-175 (a pipe into grep -m1 under pipefail; the new collector helper uses a command substitution of awk on a file, no pipe). No other entry concerns HTML output or atomic writes.

## What was read

The design note's unit 3 (the spec), `scripts/board.sh`, `scripts/lib/board-collect.sh` (records format), `docs/working/research-2026-11-23-board-split.md` (the seam: the page reads every `$TMP/N.rec` after the loop; registry-level lines are not records yet), the proposal's "Columns", `test/scripts/board.bats`, `guides/cross-project-board.md`, decision 040, and constraints S3, S8, S11. Unit 2 (`feat/board-answer-file`) had no commits at dispatch; nothing to merge.

## Context

- Invariants kept: the listing prints byte for byte as before (the "byte for byte" test passes unchanged); exit codes 0/1/2/3 keep their meanings; no repo text runs; the answer path is untouched.
- The records lacked one fact the spec asks for: an entry's `Opened:` date (the card shows each entry's age, oldest first within its route).

## Design choices

**D1. Where the `Opened:` date comes from** (4 options; divergent design, Path A).

| Option | Cost | Verdict |
|---|---|---|
| A. Add an Opened column to `questions.sh open` output (the proposal's idea) | five consumers split that output (dev-cycle.sh twice, the board, two test files with exact outputs); grows a 942-line file | pruned: S8 (growth of an over-cap file) and ripple |
| B. `questions.sh open --opened` flag | additive, but still grows the 942-line file and adds a flag nothing else uses | dominated by C |
| C. The collector reads it with the dev cycle's own entry parser (`ANSWER_AWK`'s third output line, `dev-cycle-read.sh`) on main's copy of `questions.md` it already holds | one awk per shown entry; no grammar restated (S3) | **chosen** |
| D. Show no age | violates the spec | pruned |

**D2. The record shape for it.** `entry ID ROUTE OPENED SLUG` (OPENED before the slug, since only the last field may hold a tab and ID, route and date cannot). `render_text` skips the field; the listing is unchanged. A new record type was the alternative; it would need the same one-line change in `render_text` and splits one entry over two records. One-line note: unit 2, if it reads `entry` records, must take the slug as the fourth field; at dispatch it had not started.

**D3. A project whose read stopped** (its entries unknown): Waiting on you, with the stop as an alarm line. The other placements were Parked (hides the failure, against H2's "fails loudly"), a fifth column (the spec names four) or a banner only (the card would still need a column). Waiting on you is where the owner looks first, and fixing a stopped read needs a look. The footer rule says so.

**D4. Lines outside any project** (`REGISTRY LINE N`, "lists no project", "feedback not compared"): `board.sh` keeps them in `$TMP/notes` through one `say` helper as it prints them, and the page shows them as alarms at the top. One-line note: the split's research left this "registry-level record" to unit 3.

**D5. What `html` prints.** The full listing, as without `html`, plus `board: wrote the page OUT`; the exit code is literally the listing's, so no second accounting path (S3). One-line note.

**D6. Renderer language.** `scripts/lib/board-html.py`, python3 stdlib under `-I` (the brief's escape rule names `html.escape`); bash builds no markup. Covered by the exit-2 missing-file refusal, with a test.

**D7. Escaping.** `esc()` cuts at 4096 UTF-8 bytes before the drop, as the scrub does, drops the characters `scrub` drops (C0 but tab/newline, DEL, C1, bidi and separator marks, tag characters; written as `\u` escapes, never literally), then `html.escape(quote=True)`. The file bypasses the scrub (it is not stdout), so the drop set is mirrored; the comment names the pairing. The weekly link's `href` is `file://` plus `urllib.parse.quote(path)`, then escaped. The weekly path is taken from the weekly record by an anchored regex on the collector's fixed `weekly: PATH (DATE)` shape; with no match the line shows as text, never a link.

**D8. Atomic write.** The page is rendered whole, then `tempfile.mkstemp` beside OUT (so the page is mode 0600, private), written, fsynced, then `os.replace` (a symlink at OUT is replaced, not followed); any failure unlinks the temp file. OUT a directory or in a missing directory is refused with exit 2 before any repo is read; a render or write failure is exit 1 with `the page was not written to OUT: …`, the old page untouched.

**D9. Active's boundary.** "Within 7 days" read as main's last commit 7 days ago or later (age ≤ 7 against the board's TODAY); the test pins 7 days as Active and 8 as Parked.

**D10. The answers-file template.** Each project with entries: its `== PATH` line and entry lines in `render_text`'s format and order, nothing else inside the `<pre>` (unit 2 reports any other line as `IGNORED LINE`); the instructions sit in a paragraph above it. A test checks the block equals the listing's head and entry lines byte for byte, so the restated format cannot drift unseen.

## Decision 040 re-check (AC5)

Decision 040 (`docs/decisions/040-questions-doc-owner-only.md`) chose: `questions.md` holds only the four owner routes; watches live in `watching.md` in the same entry grammar; agent work lives in the roadmap; and it deferred option [6], a hosted page, "to the cross-project phase".

- **Owner routes only: holds.** The page and the answers file both rest on it. The page's columns key on the `you:` routes alone (judgment/terminal, walkthrough), and the watch count is a number, not a list, because watches are not the owner's. If agent items came back into `questions.md`, every card would mix them in.
- **The entry grammar the board parses: holds.** The page reads entries only through `questions.sh check`/`open` and the dev cycle's `ANSWER_AWK` (for `Opened:`), so it adds no parser. The answers file (unit 2) answers through `answer`, which writes the existing grammar.
- **Deferred option [6], a hosted page: still deferred, and this page does not take it up.** [6] was a hosted (served) page; this one is a static file the board writes and serves nothing (no socket, no hosting), read-only, with answers still going through `board.sh answer`/`answer-file`. The revisit trigger ("the cross-project phase starts") has fired, and the board is that phase's surface, but it satisfied the need without a host, so nothing in 040 needs to change. A hosted or editable page would be a new decision, not a revision of 040.
- Conclusion: 040's choices still hold; no question for the owner.

## Verification

- `bats test/scripts/board.bats`: all cases, including five new `html:` cases (columns and first match with the 7/8-day boundary; card order, ages, watch count, weekly `file://` link and the template equal to the listing; escaping of a path holding `<`, `&` and quotes and of a `<script>` heading in an UNREADABLE line; NOT COMPARED and a stopped read as alarms; the page path from the argument, `BOARD_HTML` and `~/board.html`; exit 2 refusals; the atomic write for a render refusal, an unwritable directory and a write failing part way) and the missing-`lib/board-html.py` refusal.
- `scripts/confine-tests.sh --probe` exited 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the suites ran through `scripts/run-tests.sh` plus `scripts/hermeticity-lint --root .` (passes).
- Size: `board.sh` 185 lines, `board-collect.sh` ~210, `board-html.py` ~260, all under the ~400 cap (S8). `test/scripts/board.bats` was already 790 lines before this change; AC4 puts the new cases there, so it grows (tests are not code units under the cap's usual reading; noted, not split).

## Review-fix loop

Round 1 (a fresh general-purpose reviewer over `ad2dcd30..18ccaeb8`): no red; two amber, both fixed in 51316881. A1: `opened_of` runs inside `$(...)`, which does not inherit errexit, so an awk failure left the date silently empty while its comment said the read stops; it now returns 1, which fails the `rows+=` assignment and stops the read (recorded as FP-190 in `docs/failure-patterns.md`). A2: the drop set held literal bidi characters in the source; now `\u` escapes. Greens fixed: alarms key on the collector's line prefixes (G2), the cut counts bytes before the drop (G3), fsync before rename and the 0600 mode documented (G4), no empty age for an unparseable date (G5), a stricter static check plus tests for the html listing equal to the plain one, the mode and symlinks at OUT (G6). G7 (one awk per shown entry, listing mode too) accepted: small at current sizes. G1 (the page names `board.sh answer-file`, which is unit 2's) is a merge-order note for the cycle; unit 2's branch also rewrites the same usage line, so the second to land merges the other.

Round 2 (the same reviewer over 51316881 and 447f5063): no red or amber. Nits fixed in the final commit: the weekly line was cut twice (a doubled cut marker when the drop removed characters from an already-cut line), and the test's link check now refuses any `href` not starting `file:///`. Accepted: the `data:`/`src=` test patterns could fail a fixture whose repo text says "metadata:"; none does.

Final gate: `bats test/scripts/board.bats` 50/50; `scripts/health-check.sh` exit 0 (its one warning, two report-dependent suites not run for lack of generated reports, predates this branch); `scripts/hermeticity-lint --root .` passes; `scripts/confine-tests.sh --probe` exit 3, as above.
