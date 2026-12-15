Commit: c2a2d07c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-answers-file-range-line (branch feat/answers-file-range-line)
**Scope:** the whole branch, `git diff main...HEAD` (merge base 105ee6ed; the change's own base is 3f64b5a6), reviewed at HEAD c2a2d07c. This is the confirming pass. It covers the 33 checklist items of fc-brief-p2.md and one more claim (34).
**Checked:** 2026-12-15
**Total claims checked:** 34
**Summary:** 26 verified, 5 mostly accurate, 1 stale, 1 incorrect, 1 unverifiable

Where the executed runs are recorded. Every execution ran on 2026-12-15 between 08:11Z and 08:15Z. Outputs are in `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-answers-file-range-line/p2-fc-r3/` (written below as `$S/`):
- **E1:** `timeout 500 bats -f 'range line|contract table names only' test/scripts/dev-cycle.bats` and `timeout 500 bats -f 'range line answers' test/scripts/build-loop-orchestrator.bats`. Run in the worktree, both exit 0 (4/4 ok and 1/1 ok). Output in `$S/bats-dc.txt` and `$S/bats-blo.txt`. Started 08:11:52Z.
- **E2:** `timeout 60 bash $S/awkprobe.sh`. It sources the lib and feeds lines to `awk "$FENCE_AWK$OPTION_AWK$ANSWERS_FILE_AWK"`. cwd `$S/awk`, exit 0. Output in `$S/awkprobe.out`.
- **E3:** `timeout 120 bash $S/probe1.sh $S/probe1`. It builds a throwaway repo and runs the HEAD `scripts/dev-cycle.sh --check-answer`. cwd `$S/probe1`, exit 0, 08:12:12Z. Output in `$S/probe1.out`.
- **E4:** HEAD's `dev-cycle.sh --check-answer Q-463 … Q-470`, run in fresh repos whose main is 3f64b5a6 and 105ee6ed (main). cwd `$S/real`, exit 0, 08:13:28Z. Output in `$S/real.out`.
- **E5:** `timeout 60 python3 -I $S/corpus2.py 069c1fe3 3f64b5a6 main`, a corpus count over `docs/human-author/answers-*`. cwd `$S/corpus`, exit 0, 08:15:02Z. Output in `$S/corpus.out`.
- **E6:** the contract-table case's duplicate-label pipeline, fed a legend with t20 twice. Output in `$S/dup.out` ("refused (dup)").
- **E7:** `timeout 60 bash scripts/confine-tests.sh --probe`. Run in the worktree, exit 3. Output in `$S/confine.out`.

---

## Claim 1: ANSWERS_FILE_AWK comment: range grammar and row shape

**Location:** `scripts/lib/dev-cycle-read.sh:1240-1244`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex, the 6-digit check and the row layout (including `order` rows putting the lower number first). It does not establish anything about a CRLF line beyond the existing `sub(/\r$/,"")`.
**Legibility-target:** for-orchestrator-synthesis

The code `match(t, /^Q-[0123456789]+\.\.(Q-)?[0123456789]+:/)` … `if (length(a) <= 6 && length(b) <= 6)` (`:1269-1271`) matches the comment. In E2, `Q-000001..000002` became `1..2`, `Q-0000001..2` became `~ near`, and `Q-5..2` became `2..5 … order`.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1269-1276`, `$S/awkprobe.out`

---

## Claim 2: How RESULT is decided; "a range's next line is never a HINT"

**Location:** `scripts/lib/dev-cycle-read.sh:1244-1248`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order, wide (`b - a >= 20`, so 21 or more entries), plain and unrecognized results and the `pend = 0` reset. It does not establish anything about the readers that consume these rows (claims 8 to 12).
**Legibility-target:** for-orchestrator-synthesis

The code reads `(b - a >= 20 ? "wide" : plain(r) ? option(r) : "unrecognized")` (`:1274`). In E2, `Q-1..20` read keep and `Q-1..21` read wide. `1.`, `*1*` and `hm` all read unrecognized. In `Q-5:` followed by `Q-1..2: [1]`, Q-5's HINT stayed empty.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1259,1272-1275`, `$S/awkprobe.out`

---

## Claim 3: When a keep, drop or done becomes "noted"

**Location:** `scripts/lib/dev-cycle-read.sh:1249-1250`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every case the brief lists. It does not establish the effect of `noted` downstream (claim 10).
**Legibility-target:** for-orchestrator-synthesis

The cases, as run in E2:
- A blank line, then text: `noted`.
- An answer line after the range: stays `keep`.
- Another range after it: the first stays `keep`, and the second becomes `noted` from the text under it.
- A looks-like line after it: `keep`.
- A fence after it: `noted`.
- Blank lines to the end of the file: `keep`.
- A `- note` line after it: `noted`.

When RESULT is already order, wide or unrecognized, `rp` is 0 (`rp = (rows[nrows] ~ /\t(keep|drop|done)$/) ? nrows : 0`, `:1275`), so those results are never changed.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1260,1262,1275,1279`, `$S/awkprobe.out`

---

## Claim 4: The looks-like line's shape; "Neither line is a bare Q-NNN: line's HINT"

**Location:** `scripts/lib/dev-cycle-read.sh:1251-1256`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex at `:1278` and `pend = 0` on both branches. It does not establish detection of lists or worded ranges, which are stated as not seen.
**Legibility-target:** for-orchestrator-synthesis

In E2:
- A bare `Q-6:` followed by `Q-7.: [2]` left Q-6's HINT empty and made the second line `~ near`.
- `Q-1, Q-2:`, `Q-1 to 3:`, `all but Q-2:`, `Q-466 - [2]` and `**Q-466: [2]**` produced no row.
- `Q-7 - 2 of these` read `near`.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1278`, `$S/awkprobe.out`

---

## Claim 5: answers_index comment: ANS_ROWS fields, range and looks-like rows, COMMIT, HINT

**Location:** `scripts/lib/dev-cycle-read.sh:1300-1305`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the field order, `%H` as COMMIT and the `-` default. It does not establish when `csha` can actually be empty: the `d` filter also lists adds, so `-` is practically unreachable.
**Legibility-target:** for-orchestrator-synthesis

The row is built as `"${changed[$p]-$d}"$'\t'"${csha[$p]:--}"$'\t'"$t"` (`:1348`), with the format `--format='%x01%cs %H'` (`:1327`).
**Evidence:** `scripts/lib/dev-cycle-read.sh:1327-1334,1348`

---

## Claim 6: ans_names comment

**Location:** `scripts/lib/dev-cycle-read.sh:1474-1478`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the zero strip, the 6-digit guard and the base-10 compare. It does not establish what a range row whose span is not awk's own numbers would do (none is produced).
**Legibility-target:** for-orchestrator-synthesis

The code is `while [[ "$n" == 0?* ]]; do n="${n#0}"; done` and `(( ${#n} <= 6 && 10#$n >= ${1%%..*} && 10#$n <= ${1##*..} ))` (`:1483-1484`). In E1 (t22), `Q-99999999999999999999` printed `open`. In t21, `Q-007..Q-011` answered Q-008 to Q-011.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1479-1485`, `$S/bats-dc.txt`

---

## Claim 7: entry_at comment ("holds no entry")

**Location:** `scripts/lib/dev-cycle-read.sh:1486-1488`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the missing, unreadable, odd, unbalanced, quoted and dup outputs, all of which fall through to `return 1`. It does not establish behaviour when K is `-`: the blob read fails, so the entry counts as not present and row 24 fires.
**Legibility-target:** for-orchestrator-synthesis

The code: `r="$(git cat-file blob "$1:$f" 2>/dev/null | … awk …)" || continue` then `case "$r" in open$'\n'*|keep$'\n'*|…) return 0`.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1489-1496`

---

## Claim 8: check_answer terms paragraph

**Location:** `scripts/lib/dev-cycle-read.sh:1367,1372-1378`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers matching a single line by its string and a range by number, the answered-entry downgrade to `unrecognized` with the reason after it, and near rows never being a file line. It does not establish anything about rows 23 to 25 (claims 10 to 12).
**Legibility-target:** for-orchestrator-synthesis

The code: `elif [[ -n "$why" ]]; then res=unrecognized; rw=" (a range line that $why)"; fi` (`:1571`), and the `~` rows hit `continue` (`:1547-1550`). In E1, t22 printed `skip Q-8: $F:9 reads unrecognized (a range line that answers with …) but $G:5 reads keep`.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1545-1577`, `$S/bats-dc.txt`

---

## Claim 9: The ordering sentence (four qualifiers)

**Location:** `scripts/lib/dev-cycle-read.sh:1379-1383`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of statements in the row loop and after it. It does not establish the separate undated-entry loop (row 12, `:1530-1536`), which runs earlier.
**Legibility-target:** for-orchestrator-synthesis

The order in the code:
- Inside the loop: row 16 (`:1553-1558`), then the range block (`:1559-1572`), then row 17 (`:1576-1577`), then row 18 (`:1579`).
- After the loop: row 25 (`:1583`), then row 19 (`:1587`), then row 20 (`:1589`).
**Evidence:** `scripts/lib/dev-cycle-read.sh:1545-1591`

---

## Claim 10: Table row 23 (condition, text, four WHY texts)

**Location:** `scripts/lib/dev-cycle-read.sh:1406`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four reasons, checked against the code at `:1563-1566` and against t22's output. It does not establish what happens for an answered entry (claim 8).
**Legibility-target:** for-orchestrator-synthesis

In E1, t22 asserts the order, wide, noted and plain-option texts word for word, and it passes.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1561-1569`, `$S/bats-dc.txt`

---

## Claim 11: Table row 24, including its remedy "(a line of its own, ID: [N], answers it)"

**Location:** `scripts/lib/dev-cycle-read.sh:1407`, `:1570`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** The condition and the main text are right. The remedy is false when the owner's new line is in a different answers file. It is "true" in the same file only because any edit of that file moves K. This does not establish anything about board or skill wording that might repeat the remedy (none does).
**Legibility-target:** for-author

The condition and printed text match the code:

```
entry_at "$k" "$a" || { echo "skip $a: $p:$l, a range line, reaches $a, but its entry was not in a questions file when that answers file was last changed (commit ${k:0:7}), so it is not read for $a (a line of its own, $a: [N], answers it)"; return; }
```
`scripts/lib/dev-cycle-read.sh:1570`

The remedy does not hold. The range row is still walked for the ID, and its `entry_at` check still fails at the old K, so the loop returns row 24 before any own line can answer. E3 shows this. After the skip, `Q-022: [1]` was added in a new file:
- `answers-a.txt` (sorts before the range's file): the same row 24 skip.
- `answers-c.txt` (sorts after it): the same row 24 skip.

Only `Q-022: [1]` added to the range's own file `answers-b.txt` gave `keep Q-022 from …answers-b.txt:1`. That works because the edit moved K, so the range itself now reads, not the own line. The owner writes one answers file per day (`answers-12-14-26.txt`), so the natural remedy, a line in today's file, leaves the skip in place.

The precise version would be: "(edit that answers file, for example add `ID: [N]` to it, and it is read)". If the remedy is meant as written, the code would have to let a single line of the ID's own outrank the range's presence check.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1559-1570`, `$S/probe1.out`

---

## Claim 12: Table row 25 (condition and text)

**Location:** `scripts/lib/dev-cycle-read.sh:1408`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `own` being set only by a single line that is read, `near` being the first one in a file whose D or C is on or after O, and the `hit == open` and O-set guards. Claim 34 covers the printed wording when the entry's own line is in a file that is passed over.
**Legibility-target:** for-orchestrator-synthesis

The code sets `near="$p:$l"` unless `( "$d" < "$opened" && "$c" < "$opened" )` (`:1549`), and the test is `[[ "$hit" == open && -z "$own" && -n "$near" ]]` (`:1583`). In E3, the undated Q-030 printed `open`, and Q-020, answered only by a range, printed row 25. t22's cases pass (E1).
**Evidence:** `scripts/lib/dev-cycle-read.sh:1547-1550,1572,1583-1585`, `$S/probe1.out`, `$S/bats-dc.txt`

---

## Claim 13: The test columns of rows 12, 16, 17, 19, 20, 23, 24 and 25; legend t21 and t22

**Location:** `scripts/lib/dev-cycle-read.sh:1395-1408,1432-1433`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named test asserting that row for a range line. It does not establish coverage of the older labels on those rows.
**Legibility-target:** for-orchestrator-synthesis

Each row against its tests (E1, both pass):
- Row 12: t22 (Q-51).
- Row 16: t21 (Q-021).
- Row 17: t21 (Q-008, Q-465) and t22 (Q-8 with the reason).
- Row 19: t21 (Q-010).
- Row 20: t21 (Q-463, Q-464).
- Row 23: t21 (Q-466) and t22.
- Row 24: t21 (Q-022).
- Row 25: t22.

Each legend prefix starts exactly one `@test` (`test/scripts/dev-cycle.bats:1173,1232`).
**Evidence:** `test/scripts/dev-cycle.bats:1173-1295`, `$S/bats-dc.txt`

---

## Claim 14: Rows 12 and 16 to 22 still describe output for a range line

**Location:** `scripts/lib/dev-cycle-read.sh:1395-1405`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the texts as printed. Row 17's optional reason is stated in the terms paragraph, not in row 17's own text column. Row 18 cannot fire for a range, because its HINT is always empty. Nothing here establishes anything about near rows.
**Legibility-target:** for-orchestrator-synthesis

`echo "skip $a: $src reads $fr$fw but $p:$l reads $res$rw"` (`:1577`) is the row 17 text plus the suffix that terms `:1376-1377` describe.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1530-1591`

---

## Claim 15: The "Why" paragraph's range sentences

**Location:** `scripts/lib/dev-cycle-read.sh:1451-1467`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated limit:
- A later edit of the file lets the range reach the entry (E3: the same-file edit reads Q-022).
- A file merged in has the merge as K, because of `--first-parent --diff-merges=first-parent` at `:1326`. This one was read, not run.
- A wrong digit spans up to 20 entries.
- A single line has no presence rule.
- Row 25 holds for an entry a range answers.
- Lists and worded ranges read as nothing (E2).
It does not establish the cross-file behaviour of row 24's remedy (claim 11).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1326,1570,1583`, `$S/probe1.out`, `$S/awkprobe.out`

---

## Claim 16: dev-cycle.sh `--check-answer` header on a range line

**Location:** `scripts/dev-cycle.sh:89-94`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's statement of the limits. It does not establish the lib's behaviour, which claims 10 to 12 cover.
**Legibility-target:** for-author

The header says:

```
#             line for each entry numbered A to B, read only within limits
#             (one plain option and no text after or under it, at most 20
#             entries); a range line outside them, and a line that only looks
```
`scripts/dev-cycle.sh:90-92`

The parenthesis reads as the full list of limits, but it leaves out two:
- B not below A, which is row 23's `order`.
- The presence rule, which is row 24.

Both are also skips. The closing pointer to rows 23 to 25 makes up for this partly. The precise version adds "B not below A, and only for an entry already filed when the file last changed". This is the same family as pass 1's A6, now narrowed to these two omissions.
**Evidence:** `scripts/dev-cycle.sh:89-94`, `scripts/lib/dev-cycle-read.sh:1406-1407`

---

## Claim 17: SKILL.md step 7, the range and looks-like sentences

**Location:** `skills/dev-cycle/SKILL.md:1018-1026`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each clause:
- the same `OPTION Q-NNN from PATH:LINE` output;
- all five limits;
- a skip naming the line and the reason, "never `unrecognized`", for open entries (E1: the Q-007 refusal in the build-loop case);
- the looks-like skip, with "one a range answers included" (E3: Q-020).
It does not establish one edge: an entry whose own line is only in a file that is passed over is also named (claim 34).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `skills/dev-cycle/SKILL.md:1018-1026`, `$S/probe1.out`, `$S/bats-blo.txt`

---

## Claim 18: dev-cycle.bats "--check-answer reads a range line …", title and comments

**Location:** `test/scripts/dev-cycle.bats:1173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Each comment matches the assertion under it. One wording point: "Q-022 is filed the same day as G" refers to its `Opened:` date (2026-10-12), while the commit that files it is dated 10-13. This does not establish row 12 coverage, which is in t22.
**Legibility-target:** for-orchestrator-synthesis

The case passes in E1.
**Evidence:** `test/scripts/dev-cycle.bats:1173-1230`, `$S/bats-dc.txt`

---

## Claim 19: dev-cycle.bats "--check-answer refuses a range line it cannot take …", title and comments

**Location:** `test/scripts/dev-cycle.bats:1232`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every block, including the last one: G:4 (`Q-10..10: [3]`, followed by an answer line) is read, because the alternative output would be a row 23 skip. Q-8, Q-51, the 20-digit ID and the mistyped correction are covered too. It does not establish a code-span range line, only a code-span looks-like line.
**Legibility-target:** for-orchestrator-synthesis

The case passes in E1.
**Evidence:** `test/scripts/dev-cycle.bats:1232-1295`, `$S/bats-dc.txt`

---

## Claim 20: The contract-table duplicate-label line; the build-loop-orchestrator case title

**Location:** `test/scripts/dev-cycle.bats:1310`, `test/scripts/build-loop-orchestrator.bats:1242`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `uniq -d` refusal when fed a duplicated label (E6), and the `--cycle-diff` assertions: the Q-001 and Q-002 closes pass, the wrong option is refused, and the refused range Q-007 is refused. It does not establish a mutation run against the real lib.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/dup.out`, `$S/bats-dc.txt`, `$S/bats-blo.txt`

---

## Claim 21: Research doc header, What exists, Invariants, Gotchas, Failure-pattern lines

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:1-55`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the following:
- At 3f64b5a6, the table runs to row 22, and `file_cleared` is at build-loop.sh 3052-3063 (the doc says 3053-3062).
- `rg ANS_ROWS` finds only the lib.
- The callers are as listed.
- `main_file`'s `odd`/`unbalanced` prefix rule holds.
- Q-463 to Q-469 have `Opened: 2026-12-14`, and 7b2d481c is dated 2026-12-14.
- FP-131, FP-197, FP-207 and FP-208 exist and match their glosses.
- `feat/git-exec-state-answer-filter` exists and is not on main.
It does not establish the line numbers in board-answer.sh beyond 233-244.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `docs/failure-patterns.md:273,339,349,350`, `scripts/lib/board-answer.sh:233-244`

---

## Claim 22: Limits table, "Text under it": "70 of the 169 … 2 more after a blank line"; "A fence line counts as text"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:68`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at 069c1fe3, 3f64b5a6 and main (the same at all three), and the fence rule (E2). It does not establish how the numbers were first produced.
**Legibility-target:** for-author

E5 found 28 files, 169 answer lines, and 70 with text directly under them. These match the doc.

The doc says "2 more after a blank line"; the brief's definition gives 3. The third is `answers-12-14-26.txt:7` (`Q-462: [2]`), whose next line after the blank is `Q-463..469: [1]`. That is the range line itself, which is not a `Q-NNN:` line. Counted by the doc's own taxonomy (a range is an answer line), 2 is right.

The precise version: "2 more after a blank line (3 if the range line counts as text)". The same count appears in 7339d4d4's Notes (claim 32). A fence line counting as text is confirmed: in E2, a fence after a range made it `noted`.
**Evidence:** `$S/corpus.out`, `$S/awkprobe.out`

---

## Claim 23: Design choice 1: detector, "28 answers files … matches no line", decision, "Amended"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:78-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the following:
- There are 28 files, with 0 near matches. The only `Q-NNN` line without a colon is the range line (E5).
- At 553328f2, row 25 required `-z "$src"`, so a range-answered Q-466 read keep (`git show 553328f2:…:1571`).
- The cost the amendment states is real: in E3, Q-020, answered only by a range, is skipped while a near line stands.
- An undated entry stays `open` (E3, Q-030).
It does not establish the candidate-matrix judgements, which are design rationale.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/corpus.out`, `$S/probe1.out`

---

## Claim 24: Design choice 2: window, presence rule, known limit

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:113-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the following:
- `answers_index` keeps the commit.
- `entry_at` uses ANSWER_AWK at K and makes one or two blob reads.
- A same-day later entry gets the row 24 skip, and is read after an edit of the file (E3; t21).
It does not establish the row 24 remedy (claim 11).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1489-1496`, `$S/probe1.out`

---

## Claim 25: Design choice 3: older entries pass; Q-463 `blocked-`; batch rule; final message; S1 wording

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:124-147`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the following:
- Q-463's heading at 3f64b5a6 is `blocked-2026-12-14-override-log-prefilter-1` (a judgment route), and the other six are `merge-`.
- The batch rule is at SKILL.md:1338-1339.
- The final message names "each owner answer it applied" (SKILL.md:1438-1440), and step 7 says "the final message names each such answer with its file and line" (SKILL.md:1004-1005).
- The S1 text matches `main:docs/constraints.md:15`.
It does not establish that older entries pass, beyond reading the code.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `skills/dev-cycle/SKILL.md:1004-1005,1338,1438-1440`, `docs/constraints.md:15`

---

## Claim 26: Plan, test specification table, Rollback

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:157-186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the following:
- The case counts: 2 in dev-cycle.bats, 1 in build-loop-orchestrator.bats.
- Each test-specification row has an assertion in t21, t22 or the cycle-diff case.
- The Rollback mechanism: after a revert, the range is passed over and `cl` stays empty, so row 20 fires.
It does not establish the line or token estimates, which are not checkable.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1589-1591`, `test/scripts/dev-cycle.bats:1173-1295`

---

## Claim 27: Pre-mortem rows 1 to 16

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:188-210`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Every test a row names exists:
- the 7-digit range and the 20-digit ID (row 1);
- `Q-007..Q-011` (row 2);
- Q-021 (row 3) and Q-022 (row 4);
- prose, fence and code-span copies (row 5);
- `Q-7..9, Q-11..12` (row 6);
- trailing text and a note under the range (row 7);
- notes.txt (row 9);
- the mistyped correction (row 15).
Row 15's "`Q-466 - [2]` and `**Q-466: [2]**` read as nothing" is confirmed in E2. Row 16 is really not covered. Row 5 tests a code-span looks-like line, not a code-span range (the anchored match covers both). This does not establish the "measured negligible" cost sentence.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/bats-dc.txt`, `$S/awkprobe.out`

---

## Claim 28: "What was built"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:215-221`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the following:
- `git diff main...HEAD -- scripts/build-loop.sh` is empty.
- Three behaviours changed (claims 3, 8, 12).
- `feat/git-exec-state-answer-filter` adds `#   t20  git-exec-state.bats  the accept rule is a filter on --check-answer` to the same legend.
- `confine-tests.sh --probe` exits 3 with the quoted first line (E7).
It does not establish the hermeticity-lint run.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/confine.out`

---

## Claim 29: "For the dev cycle", including the 2026-12-14 line and "Not done here"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:246-261`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the following:
- At 3f64b5a6, HEAD's reader prints `keep Q-463..Q-469 from docs/human-author/answers-12-14-26.txt:9` (E4). Line 10 is blank and line 11 is `Q-470: [1]`, so the range is not `noted`.
- On main, all seven are ANSWERED, so "whichever are still open" is now none, and the bullet's action has nothing left to do.
- `board-collect.sh:30` documents `UNREADABLE ID (check_answer: ...)`.
- The skill's final-message template offers `all but Q-236: [1]` (SKILL.md:1439-1440).
It does not establish the board's rendering beyond that comment line.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `$S/real.out`, `scripts/lib/board-collect.sh:30`, `skills/dev-cycle/SKILL.md:1439`

---

## Claim 30: "Actual context cost" line

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:169`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The token figures (179k, 143k, 130k and 158k, about 610k in total) are the orchestrator's own record. Nothing in the repo contradicts them. The sum is arithmetically consistent: 179 + 143 + 130 + 158 = 610.
**Legibility-target:** for-orchestrator-synthesis

To verify it would take the subagent usage logs, which are not in the repo.
**Evidence:** `docs/working/research-2026-12-15-answers-file-range-line.md:169`

---

## Claim 31: Commit bodies b472f351, 3ff17d51, 553328f2

**Location:** commits b472f351, 3ff17d51, 553328f2
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the following:
- 3ff17d51: "Three cases" (`git show 3ff17d51 | grep -c '^+@test'` gives 3).
- 553328f2: "Size: 256 code lines" (240 + 16 by the numstat rule).
- Both commits' statements of the looks-like rule.
It does not establish 3ff17d51's "red until step 2" (not re-run).
**Legibility-target:** for-author

b472f351's Notes (1) and 553328f2's body say "A line that only looks like a range is a skip on each open entry with no other answer (row 25)". That was the code at 553328f2 (`-z "$src"`). Commit 7339d4d4 (A2) changed it: row 25 now also holds for an open entry a range answers, `-z "$own"` at `:1583`. So these sentences no longer describe HEAD. 553328f2's "each other case is a skip" also still lacks the window qualifier, which is pass 1's C3 and is acknowledged. The commit messages cannot be edited without a rebase. The research doc's "Amended" paragraph and the table carry the current rule.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1583`, `git show 553328f2:scripts/lib/dev-cycle-read.sh` (line 1571 of that version)

---

## Claim 32: Commit bodies ca93239b and 7339d4d4

**Location:** commits ca93239b, 7339d4d4
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the following:
- The 41 claims split 34/5/1/1, matching the pass 1 report's verdict lines.
- There are nine amber rows (three security, two API, four docs) and twelve green rows, all marked Open in ca93239b's rubric.
- 7339d4d4's "Size: 308" (282 + 26 by the numstat rule).
- Each bullet: A1 (noted), A2 (`own`), A5 (`rw`/`fw`), A4 (labels and `uniq -d`), C4 to C8.
- The test additions.
It does not establish "521 ok, 0 not ok … eleven files", which would need the full suites (Unverifiable; the five cases re-run in E1 all pass).
**Legibility-target:** for-author

The most severe part is in the Notes: "70 of 169 answer lines on main have text directly under them and 2 more after a blank line". By the brief's definition the second figure is 3 (claim 22).
**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-feat-answers-file-range-line.md` (header Summary line), `$S/corpus.out`

---

## Claim 33: Rubric docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:1-102`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the following:
- Each Fixed row is present at HEAD: A1, A2, A4, A5, A6, A7, A8, A9, C1, C2, C4, C5, C6, C7, C8.
- Both Considered-Overrides rows match `docs/reviews/override-log.md:748` and `:989`.
- The header counts are right: 8 fixed plus A3 acknowledged; "6 files and 478 lines" (462 + 16 at 553328f2).
It does not establish that the acknowledged rows' reasoning is sound.
**Legibility-target:** for-author

Two status notes overstate what the fix does:
- C8's note, "row 24's text ends with the remedy", is true as text, but the remedy is not a working remedy when the line is added in another answers file (claim 11).
- A6's note, "The header names the limits in brief", is true, but two of the limits are left out (claim 16).
**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:32,50`, `docs/reviews/override-log.md:748,989`, `$S/probe1.out`

---

## Claim 34: Row 25's printed "ID has no line of its own (ID: [N])"

**Location:** `scripts/lib/dev-cycle-read.sh:1408`, `:1584`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message printed when the entry's own `Q-NNN:` line sits in an answers file that is passed over (D and C before O). It does not establish anything about other row 25 paths, which are right.
**Legibility-target:** for-author

In E3, Q-040 (Opened 2026-10-13) has `Q-040: [1]` in `answers-old.txt` (added and last changed 2026-10-11) and a near line in a file inside its window. It prints `… and Q-040 has no line of its own (Q-040: [N])`. The behaviour is right: that line is not read. The wording is loose, because the entry does have a line of its own. The precise version is "no line of its own that is read". This is minor and rare.
**Evidence:** `scripts/lib/dev-cycle-read.sh:1556,1572,1584`, `$S/probe1.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 11** (`scripts/lib/dev-cycle-read.sh:1407,1570`): row 24's remedy, "(a line of its own, ID: [N], answers it)", is false when the new line is in another answers file: the range's presence check still fires first (executed). Reword it, for example "edit that answers file", or let an own single line outrank the range's row 24.

### Stale
- **Claim 31** (commits b472f351, 553328f2): "a skip on each open entry with no other answer" no longer holds after A2. Row 25 now also covers entries a range answers. The messages cannot be edited.

### Mostly Accurate
- **Claim 16** (`scripts/dev-cycle.sh:89-94`): the header's list of limits leaves out B not below A and the presence rule.
- **Claim 22** (`docs/working/research-2026-12-15-answers-file-range-line.md:68`): "2 more after a blank line" is 3 under the brief's definition (the third is the range line itself).
- **Claim 32** (commit 7339d4d4 Notes): the same 2-vs-3 count. "521 ok" was not re-run.
- **Claim 33** (rubric C8 and A6 notes): these depend on claims 11 and 16.
- **Claim 34** (`scripts/lib/dev-cycle-read.sh:1584`): "has no line of its own" is printed for an entry whose own line is in a file that is passed over.

### Unverifiable
- **Claim 30** (research doc:169): the token figures are the orchestrator's record. Checking them would take the subagent usage logs.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report, structured per the code-fact-check skill, returned in full as your final message, with one verdict for each of the 33 checklist items of the brief and for any further checkable claim the branch adds or changes.
- Answered: yes: 33 checklist items plus one further claim (34).
- Out of scope: the full-suite count "521 ok" (left Unverifiable as the brief allows), and the hallucination-pattern log update (no fabrications were found, and the brief forbids repository writes).
- Escalate: Claim 11. Row 24's printed remedy sends the owner to a fix that does not clear the skip when written in a new day's answers file. The orchestrator should decide whether that is a code or wording fix before merge.
