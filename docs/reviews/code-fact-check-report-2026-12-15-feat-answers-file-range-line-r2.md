Commit: c2a2d07c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-answers-file-range-line (branch feat/answers-file-range-line)
**Scope:** the whole branch, `git diff main...HEAD` at c2a2d07c. That covers scripts/lib/dev-cycle-read.sh, scripts/dev-cycle.sh, skills/dev-cycle/SKILL.md, test/scripts/dev-cycle.bats, test/scripts/build-loop-orchestrator.bats, docs/working/research-2026-12-15-answers-file-range-line.md, the pass-1 rubric and the five commit bodies. It uses the 33-item checklist from fc-brief-p2.md.
**Checked:** 2026-12-15
**Total claims checked:** 33
**Summary:** 25 verified, 5 mostly accurate, 1 stale, 1 incorrect, 1 unverifiable

The hallucination pattern log (docs/reviews/hallucination-patterns.md) was read. Its one `--check-answer` entry is about naming `build-loop.sh` where `dev-cycle.sh` is meant. This branch names `dev-cycle.sh` throughout, so nothing here recurs.

Execution provenance: all commands ran between 2026-12-15T08:05Z and 08:20Z. Throwaway repos were made under /tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-answers-file-range-line/p2-fc-r2 (called SCR below). Captured outputs are in SCR:
- `bats-dev-cycle.txt`: `timeout 600 bats -f 'range line|contract table' test/scripts/dev-cycle.bats`, cwd the worktree, exit 0, 4 ok.
- `bats-blo.txt`: `timeout 600 bats -f 'range line answers' test/scripts/build-loop-orchestrator.bats`, exit 0, 1 ok.
- `probe1.out` (row 24 remedy, merge as K), `probe2.out` (A2 at 553328f2 against HEAD, design choice 3), `probe3.out` (a looks-like line in a file added before Opened: and changed since), `main-463.txt`, `confine-probe.txt`.
- `awkprobe.sh` feeds lines to `awk "$FENCE_AWK$OPTION_AWK$ANSWERS_FILE_AWK"` under mawk. Its results are quoted inline below.

---

## Claim 1: ANSWERS_FILE_AWK comment: the range line's grammar and its row

**Location:** `scripts/lib/dev-cycle-read.sh:1240-1244`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the regex `^Q-[0-9]+\.\.(Q-)?[0-9]+:`, the 6-digit cap and the normalised `LO..HI` row (`Q-007..Q-011` → `7..11`, `Q-6..5` → `5..6 ... order`, `Q-0000007..9` → near). Does not establish lines indented by blanks, which are never read.

`if (length(a) <= 6 && length(b) <= 6) { a += 0; b += 0; ...` (`:1271-1272`). The awkprobe output matched the comment for every case listed in the Scope line.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1269-1277`; SCR/awkprobe.sh

---

## Claim 2: how RESULT is decided; "a range's next line is never a HINT"

**Location:** `scripts/lib/dev-cycle-read.sh:1244-1248`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order → wide → plain() → unrecognized chain:
- `Q-1..20` gives keep and `Q-1..21` gives wide.
- `KEEP\t` gives keep. `1.`, `keep.`, `[4]` and `hi` give unrecognized.
- A bare `Q-1..3:` followed by `[1]` gives unrecognized with an empty HINT.

Does not establish option() beyond the inputs plain() lets through.

`(b - a >= 20 ? "wide" : plain(r) ? option(r) : "unrecognized")` (`:1274`). The range branch sets `pend = 0; hint[nrows + 1] = ""` (`:1272`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1259,1272-1274`

---

## Claim 3: "A keep, drop or done becomes noted when the next line that is not blank is none of the three kinds of line here (text, a fence line too)"

**Location:** `scripts/lib/dev-cycle-read.sh:1249-1250`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each case the brief listed:
- A blank line then text gives noted.
- A single answer line (with or without `- `) next leaves keep.
- A second range next leaves the first as keep. The second is noted when text follows it.
- A looks-like line next leaves keep.
- A fence line next gives noted.
- End of file or blank-only lines leave keep.
- A range whose RESULT is order, wide or unrecognized is unchanged when text follows.

Does not establish what happens with text several non-blank lines further down, which the rule does not look at.

`function note() { if (rp) sub(/[^\t]+$/, "noted", rows[rp]); rp = 0 }`, `fence($0) { pend = 0; note(); next }`, `if (t !~ /^[ \t]*$/) note()`. rp is set only for keep, drop or done (`:1275`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1260-1262,1267,1275,1278-1279`

---

## Claim 4: the shape of a looks-like line; "Neither line is a bare Q-NNN: line's HINT"

**Location:** `scripts/lib/dev-cycle-read.sh:1251-1256`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these lines being read as near:
- `Q-7...9`, `Q-7-9`, `Q-7--9: x`, `Q-7 .. 9`
- `Q-7..9 [1]`, `Q-7.: [2]`
- 7-digit numbers

These are passed over: `Q-7 - hold`, `Q-7..Q9: [1]`, `Q-463, Q-464: [1]`, `Q-463 to 469: [1]`.

A bare `Q-5:` followed by a range line or a near line keeps an empty HINT.

Does not establish any detection of shapes outside the stated regex. For example, `Q-7..Q9` is silent, which is consistent with "a digit, "Q-" and a digit, or a colon".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1278`; SCR/awkprobe.sh

---

## Claim 5: answers_index comment: ANS_ROWS fields, range and looks-like rows, COMMIT, HINT

**Location:** `scripts/lib/dev-cycle-read.sh:1300-1305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order of the eight fields and `${csha[$p]:--}`. COMMIT is taken from the first `d`-filter commit, which is the same commit as CHANGED. Does not establish COMMIT for a file whose newest change is a merge. Claim 15 covers that case.

`ANS_ROWS+=("$id"$'\t'"$p"$'\t'"$l"$'\t'"$res"$'\t'"$d"$'\t'"${changed[$p]-$d}"$'\t'"${csha[$p]:--}"$'\t'"$t")` (`:1348`)

**Evidence:** `scripts/lib/dev-cycle-read.sh:1326-1334,1347-1349`

---

## Claim 6: ans_names comment

**Location:** `scripts/lib/dev-cycle-read.sh:1474-1478`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers zero-stripping, the cap of 6 digits and `10#`.
- An entry `Q-18446744073709551617`, which wraps to 1 without the cap, stays `open` against `Q-1..1: [1]` (probe4).
- The undated `Q-99999999999999999999` in t22 reads `open`.

Does not establish ID strings that are not digits; check_answer refuses those earlier.

`(( ${#n} <= 6 && 10#$n >= ${1%%..*} && 10#$n <= ${1##*..} ))` (`:1484`)

**Evidence:** `scripts/lib/dev-cycle-read.sh:1479-1485`

---

## Claim 7: entry_at comment: a missing, unreadable or refused file "holds no entry"

**Location:** `scripts/lib/dev-cycle-read.sh:1486-1488`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what each case does:
- A failed `cat-file` goes to `|| continue` because pipefail is set.
- `odd`, `unbalanced`, `quoted` and `dup` outputs do not match the case and fall through.

Does not establish a check for the same heading in both files at K; there is none, and the function then returns 0.

`case "$r" in open$'\n'*|keep$'\n'*|drop$'\n'*|done$'\n'*|unrecognized$'\n'*) return 0 ;; esac` (`:1493`)

**Evidence:** `scripts/lib/dev-cycle-read.sh:1489-1496`

---

## Claim 8: check_answer terms paragraph

**Location:** `scripts/lib/dev-cycle-read.sh:1367,1372-1378`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these statements:
- A single line matches by string (`Q-7` against `Q-007` gives "no such entry" in t21).
- A range matches by number.
- A refused range against an answered entry becomes `res=unrecognized` with the reason in `rw`. HINT is always empty for range rows, so row 18 cannot fire.
- Near rows never pass ans_names.

Does not establish more than the t22 output for row 17's text with the reason (`skip Q-8: $F:9 reads unrecognized (a range line that ...) but $G:5 reads keep`, which passed).

`elif [[ -n "$why" ]]; then res=unrecognized; rw=" (a range line that $why)"; fi` (`:1571`)

**Evidence:** `scripts/lib/dev-cycle-read.sh:1546-1552,1559-1572,1577`; SCR/bats-dev-cycle.txt

---

## Claim 9: the ordering sentence (four qualifiers; rows 23/24 after 16 and before 17; row 25, then 19 and 20)

**Location:** `scripts/lib/dev-cycle-read.sh:1379-1383`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order of the checks inside the loop:
1. Row 16 at `:1557`.
2. The range block at `:1559-1572`.
3. Row 17 at `:1577` and row 18 at `:1579`.

After the loop the order is row 25 (`:1583`), then row 19 (`:1587`), then row 20 (`:1589`).

Does not establish the relative order of rows 12 to 15, which this branch did not change.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1545-1591`

---

## Claim 10: table row 23: condition, text, four WHY texts

**Location:** `scripts/lib/dev-cycle-read.sh:1406`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four `why=` strings at `:1563-1566` and the echo at `:1569`, byte for byte against t22's asserted lines, which passed. Does not establish that an unknown RESULT value maps to the last WHY; that follows from the `*)` branch, and no such value can be produced.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1561-1569`; SCR/bats-dev-cycle.txt

---

## Claim 11: table row 24: condition, text, and the remedy "(a line of its own, ID: [N], answers it)"

**Location:** `scripts/lib/dev-cycle-read.sh:1407` (text printed at `:1570`)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The condition and the main text are verified (t21's Q-022). The remedy is refuted when the line of its own is put in any other answers file. Does not establish how often owners write such a line into the range's own file.

The condition holds as written: `entry_at "$k" "$a" || { echo "skip $a: $p:$l, a range line, reaches $a, ... (a line of its own, $a: [N], answers it)"; return; }` (`:1570`).

The remedy is false for the usual case, a new dated answers file. probe1 (SCR/probe1.out) set this up:
- Q-022 was filed after `answers-b.txt` (`Q-020..022: [1]`) was last changed.
- `Q-022: [1]` was then added in `answers-z.txt` (sorting after) or `answers-a.txt` (sorting before).

Both runs still print `skip Q-022: docs/human-author/answers-b.txt:1, a range line, reaches Q-022, ...`. The range row returns at `:1570` whatever the entry's own line says.

The skip clears only when the line goes into the range's own file. Even then the output is `keep Q-022 from docs/human-author/answers-b.txt:1`, the range's line. The own line itself did not clear the skip: the edit moved K (paraphrased — no quote available because the effect is the interaction of answers_index's `csha` with entry_at, shown by the probe output).

This is a behavioural mismatch between the message and the code. An owner who follows the printed remedy in today's answers file stays blocked. Two fixes would work:
- Say "in that answers file" (or "any change to that file").
- Let a single line of the entry's own outrank a row-24 range, as row 25 already does.

Pass-1 rubric row C8 records this remedy as Fixed.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1407,1568-1570`; SCR/probe1.out (cwd SCR/probe1, `timeout 120 bash ../probe1.sh`, exit 0)

---

## Claim 12: table row 25: condition and text

**Location:** `scripts/lib/dev-cycle-read.sh:1408`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parts of the condition:
- "no file line read but range lines": `own` is set only by a single line that passed the window.
- "the first in a file not passed over": `near` is set unless `d<O && c<O`. probe3 confirms a file added before Opened: and changed after it counts.
- "O set": an undated entry returns at row 12 or 13 first.

The text matches `:1584`. Does not establish a near line in a file whose later range row returns first: the earlier row wins, as the ordering sentence says.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1547-1551,1572,1583-1585`; SCR/probe3.out

---

## Claim 13: test columns of rows 12, 16, 17, 19, 20, 23, 24, 25 and legend t21/t22

**Location:** `scripts/lib/dev-cycle-read.sh:1395-1408,1432-1433`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Each label is pinned by an assertion for a range line:

| Row | Pinned by |
|---|---|
| 12 | t22 Q-51 |
| 16 | t21 Q-021 |
| 17 | t21 Q-008 and Q-465; t22 Q-8 |
| 19 | t21 Q-010 |
| 20 | t21 Q-463 and Q-464 |
| 23 | t21 Q-466; t22 |
| 24 | t21 Q-022 |
| 25 | t22 |

The legend prefixes each start exactly one title (the contract test passed). Does not establish that the tests catch removal of every guard. See claim 27 on the 20-digit ID.

**Evidence:** `test/scripts/dev-cycle.bats:1173-1295`; SCR/bats-dev-cycle.txt

---

## Claim 14: rows 12 and 16 to 22 as written still describe range-line output

**Location:** `scripts/lib/dev-cycle-read.sh:1395-1405`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row against a range line:
- Row 12 now uses ans_names.
- Row 16 fires before the range block.
- Row 17's printed text gains `$fw`/`$rw`, as the terms paragraph says rather than the row's own column.
- Row 18 cannot fire for a range, because HINT is empty.
- Rows 19 to 22 apply to range rows unchanged.

Does not establish that row 17's table cell alone tells a reader about the suffix.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1530-1535,1553-1593`

---

## Claim 15: the "Why" paragraph's range sentences

**Location:** `scripts/lib/dev-cycle-read.sh:1451-1467`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each sentence:
- "A later change of the file" lets the range reach an entry: t21's touch.
- A merge is K: in probe1, a file added on a side branch was merged after Q-030 was filed, and the result was `keep Q-030 from ...answers-m.txt:1`.
- A wrong number: in probe2, `Q-453..469: [1]` gave `keep Q-453` for the older entry.
- "A single line has no such rule": entry_at is called only in the range branch.
- The row 25 sentence: probe3 shows a line of its own in a new file clears it (`keep Q-463 from ...answers-new.txt:1`).
- A list, a worded range and "all but" produce no row (awkprobe).

Does not establish the weekly frequency of these cases.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1451-1467,1568-1572`; SCR/probe1.out, SCR/probe2.out, SCR/probe3.out

---

## Claim 16: scripts/dev-cycle.sh `--check-answer` header's range sentences

**Location:** `scripts/dev-cycle.sh:89-94`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the form, the per-entry reading and the pointer to rows 23 to 25. Does not establish the full list of limits: the parenthetical leaves two out.

The header reads `read only within limits (one plain option and no text after or under it, at most 20 entries)`. The code also refuses a backwards range (`order`, `:1273`) and a range reaching an entry absent at K (row 24, `:1570`). A reader of the parenthetical alone would take `Q-469..463: [1]` as read. The pointer "(check_answer's rows 23 to 25 say when)" does lead to the full set.

Precise version: "(one plain option and no text after or under it, B not below A, at most 20 entries, and only for an entry on main when the file last changed)".

**Evidence:** `scripts/dev-cycle.sh:89-94`; `scripts/lib/dev-cycle-read.sh:1273,1570`

---

## Claim 17: skills/dev-cycle/SKILL.md step 7 range sentences

**Location:** `skills/dev-cycle/SKILL.md:1018-1026`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Most clauses are verified:
- The output form.
- Closing and landing with the range's PATH:LINE (build-loop-orchestrator case passes).
- The limits.
- "never `unrecognized`" for open entries.
- The shapes of a looks-like line.
- "one a range answers included".

One clause understates. Does not establish the board's behaviour.

The looks-like sentence says the skip fires "for each open entry the file is read for", where "the window above" means "added on or after the entry's Opened: date" (`:1001`). The code also names a near line in a file added *before* Opened: and changed since: `[[ ... ( "$d" < "$opened" && "$c" < "$opened" ) ]] || near="$p:$l"` (`dev-cycle-read.sh:1549`). That file is not read for the entry. probe3 confirms it: a file added 2026-10-11 and changed 2026-10-13, entry opened 2026-10-12, gives `skip Q-463: docs/human-author/answers-old.txt:2 looks like a range line ...`.

The research doc's "(one opened on or before the file's last change)" is the precise wording.

**Evidence:** `skills/dev-cycle/SKILL.md:1001,1018-1026`; `scripts/lib/dev-cycle-read.sh:1549`; SCR/probe3.out (`timeout 120 bash ../probe3.sh`, exit 0)

---

## Claim 18: dev-cycle.bats t21 title and in-test comments

**Location:** `test/scripts/dev-cycle.bats:1173-1229`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Each comment matches the assertion under it:
- The seven keeps.
- The long end, `- ` and leading zeros (Q-007, Q-011).
- Only answers files are read (Q-012 open).
- Q-021 passed over and Q-022 row 24, with K = HEAD~1.
- After the touch, row 16 and a keep.
- Row 20 stands.
- The narrowed range and the prose range.

Does not establish that "a range past the last entry names no entry yet" is asserted beyond the absence of an error for Q-021/022 before they exist.

**Evidence:** `test/scripts/dev-cycle.bats:1173-1229`; SCR/bats-dev-cycle.txt (ok 2)

---

## Claim 19: dev-cycle.bats t22 title and in-test comments

**Location:** `test/scripts/dev-cycle.bats:1231-1294`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Each comment matches its assertion, including:
- 21 entries refused and 20 read.
- Ten looks-like shapes.
- Q-1, Q-8, Q-10, Q-51.
- Prose, fenced, mid-line and code-span copies.
- The old-file case.
- The last block: the note under a range, Q-10 read past an answer line, Q-8 row 17 with the reason, Q-51 row 12, and the mistyped correction cleared by a line of its own.

Does not establish that "an ID too long for any span is in none" is pinned. The comment is true, but `Q-99999999999999999999` wraps to 7766279631452241919, which is in no span either. The assertion would also pass without the length cap (see claim 27).

**Evidence:** `test/scripts/dev-cycle.bats:1231-1294`; SCR/bats-dev-cycle.txt (ok 3)

---

## Claim 20: contract-table duplicate-label line; build-loop-orchestrator range case

**Location:** `test/scripts/dev-cycle.bats:1309`; `test/scripts/build-loop-orchestrator.bats:1242-1249`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these results:
- The `awk '{ print $2 }' | sort | uniq -d` line catches a legend holding `t20` twice and passes on distinct labels (inline probe).
- The orchestrator case's assertions: Q-001 and Q-002 close ok, the wrong option is refused, and the refused `Q-007..7: [1] or so` closes nothing.

Does not establish row labels used twice, which this line does not check.

**Evidence:** `test/scripts/dev-cycle.bats:1309`; `test/scripts/build-loop-orchestrator.bats:1242-1249`; SCR/bats-blo.txt

---

## Claim 21: research header, What exists, Invariants, Gotchas, Failure-pattern lines

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:3-46`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these statements:
- Before the branch, `Q-463..469` produced no row.
- ANS_ROWS appears only in the lib (`rg -l ANS_ROWS`).
- The callers of check_answer: build-loop.sh:1994 approval(), :3055 file_cleared, rubric-check.sh:333, board-collect.sh:212, board-answer.sh:233, approval-reask-scan.sh:297.
- main_file's odd/unbalanced refusal (`:614-615`).
- awk is `/usr/bin/mawk`.
- `printf 'Q-%03d\n'` in questions.sh:622.
- Q-463 to Q-469 were opened 2026-12-14 and 7b2d481c is dated 2026-12-14.
- FP-131, 197, 207 and 208 say what is claimed.
- Task status is current.

Does not establish the exact line range: file_cleared is at build-loop.sh:3052-3064 at HEAD, against the cited 3053-3062, a one-line drift.

**Evidence:** `scripts/build-loop.sh:3052-3064`; `docs/failure-patterns.md:273,339,349,350`

---

## Claim 22: Limits table, "Text under it" row (70 of 169, 2 more after a blank line, at 069c1fe3)

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:68`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The 28 files at 069c1fe3 hold 169 answer lines, and 70 have text directly under them. After a blank line there are 3 by the brief's strict definition: 10-28-26.txt:27, 9-18-26.txt:3 and answers-12-14-26.txt:9. The third is the range line itself, which the reader treats as an answer line, not text, so 2 matches the reader's own terms. The fence-as-text rule matches `:1262`.

Does not establish counts at main, though the answers corpus has no diff between 069c1fe3 and main.

**Evidence:** SCR/corpus (counting awk inline); `scripts/lib/dev-cycle-read.sh:1262`

---

## Claim 23: Design choice 1: detector, "28 answers files ... matches no line", decision, "Amended in review pass 1"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:78-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these results:
- 28 answers files exist at 069c1fe3, 3f64b5a6 and main.
- Running the HEAD awk over all of them gives no near row and one range row (`463..469 9 keep`).
- At 553328f2, `Q-466.: [2]` under `Q-463..469: [1]` printed `keep Q-466 from ...:1`. HEAD prints the row 25 skip (probe2).
- The stated cost: a valid range does not answer while a near line stands (t22 Q-10).

Does not establish the board's refusal path, which was not run.

**Evidence:** SCR/probe2.out (old tree from `git archive 553328f2 scripts`); SCR/corpus

---

## Claim 24: Design choice 2: window, presence rule, known limit

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:113-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the same-day case caught (Q-022), the K commit kept by answers_index, entry_at using ANSWER_AWK on questions.md and the archive, and a later owner edit letting the range reach the entry (t21). Does not establish the "one or two git cat-file calls" cost beyond reading the loop: there are two at most.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1330-1334,1489-1496`; SCR/bats-dev-cycle.txt

---

## Claim 25: Design choice 3

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:124-148`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these statements:
- Older entries pass the window and the presence rule (probe2: `keep Q-453`).
- Q-463's heading is `### Q-463 · blocked-2026-12-14-override-log-prefilter-1` at 3f64b5a6.
- The in-session batch rule (SKILL.md:1337-1339: "only merge entries that block listed, never a later one or one a range reaches past it, nor answers a [4]").
- The final message names "each owner answer it applied" (SKILL.md:1440).
- S1 is quoted faithfully from `main:docs/constraints.md:15`.

Does not establish that the owner reads that line.

**Evidence:** SCR/probe2.out; `skills/dev-cycle/SKILL.md:1337-1339,1440`

---

## Claim 26: plan, test specification, Rollback

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:157-186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these statements:
- The new cases are two in dev-cycle.bats and one in build-loop-orchestrator.bats.
- Each row of the test table maps to an assertion in t21, t22 or the orchestrator case.
- Rollback: before the branch, row 20 already made a closed entry whose cited file has no reading line into a skip.

Does not establish rollback by running a revert.

**Evidence:** `test/scripts/dev-cycle.bats:1173-1294`; `test/scripts/build-loop-orchestrator.bats:1242-1249`

---

## Claim 27: pre-mortem rows 1 to 16

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:194` (row 1)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Rows 2 to 16 are verified:
- Q-008 and Q-009 queried against `Q-007..Q-011` would fail under octal reading.
- The tests named for rows 3 to 15 exist.
- Row 16 is genuinely uncovered (probe2).

Row 1's test does not pin the cap it names.

Row 1 says "Tests: the 7-digit range, a 20-digit queried ID. Covered." The code guard exists and works: probe4's `Q-18446744073709551617`, which wraps to 1, reads `open` against `Q-1..1: [1]`. But the test's `Q-99999999999999999999` wraps (`$(( 10#99999999999999999999 ))` gives 7766279631452241919) to a value in no span. That assertion would still pass with `${#n} <= 6` removed, so the queried-ID half of the family is covered by code but not pinned by a test. An ID such as `Q-18446744073709551617` against a `Q-1..1` range would pin it.

**Evidence:** `test/scripts/dev-cycle.bats:1231,1281-1286`; `scripts/lib/dev-cycle-read.sh:1484`; probe4 output in SCR/p4 (inline above)

---

## Claim 28: "What was built"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:215-221`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these statements:
- `git diff --stat main...HEAD -- scripts/build-loop.sh` is empty.
- The three pass-1 behaviours are present (claims 3, 12 and 8).
- `feat/git-exec-state-answer-filter` adds `#   t20  git-exec-state.bats  the accept rule is a filter on --check-answer` to the same legend.
- `scripts/confine-tests.sh --probe` exited 3 at 2026-12-15T08:11:39Z, and its first line is `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

Does not establish the hermeticity-lint run, which was not repeated.

**Evidence:** SCR/confine-probe.txt (cwd the worktree, `timeout 60 bash scripts/confine-tests.sh --probe`, exit 3)

---

## Claim 29: "For the dev cycle"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:246-261`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these results:
- With main at 3f64b5a6 (a temp clone), Q-463 to Q-469 each print `keep Q-46n from docs/human-author/answers-12-14-26.txt:9`.
- At main all seven are ANSWERED `[1]` and print `keep Q-46n` (SCR/main-463.txt).
- All seven were in questions.md at 7b2d481c.
- The board line comes from `r="UNREADABLE $id (check_answer: $r)"` (board-collect.sh:219).
- The three "Not done here" forms produce no row.
- `all but Q-236: [1]` is offered at SKILL.md:1439.

Does not establish what the board renders end to end; board.sh was not run.

**Evidence:** SCR/main-463.txt; `scripts/lib/board-collect.sh:219`

---

## Claim 30: "Actual context cost" line

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:169`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The token figures are the orchestrator's own record. Nothing in the repo contradicts them, though the sum is not checked against telemetry. What 179+143+130+158 = 610k does establish is that "about 610k" is internally consistent.

Verifying the figures would need the orchestrator's usage records.

**Evidence:** `docs/working/research-2026-12-15-answers-file-range-line.md:169`

---

## Claim 31: bodies of b472f351, 3ff17d51, 553328f2

**Location:** commits b472f351, 3ff17d51, 553328f2
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Most statements still hold:
- 553328f2's "Size: 256 code lines against main" (numstat 240+16 against 3f64b5a6).
- build-loop.sh is unchanged.
- No enforcement path is touched (`hooks/live-verify-gate.sh:116` lists only devcontainer-config/).
- 3ff17d51 has three cases.

Its "red until step 2" was not re-run. Two statements are now contradicted by later code.

Both b472f351 ("a skip on each queried open entry with no other answer") and 553328f2 ("A line that only looks like a range is a skip on each open entry with no other answer (row 25)") describe the rule before 7339d4d4. HEAD's row 25 also fires for an entry that a range answers: `[[ "$hit" == open && -z "$own" && -n "$near" ]]` (`dev-cycle-read.sh:1583`). probe2 shows the change. 7339d4d4's A2 bullet records it, and a commit body cannot change without a rebase.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1583`; SCR/probe2.out

---

## Claim 32: bodies of ca93239b and 7339d4d4

**Location:** commits ca93239b, 7339d4d4
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these statements:
- The pass-1 report holds 41 claims: 34 Verified, 5 Mostly accurate, 1 Stale, 1 Incorrect.
- The rubric has 9 amber rows and 12 green ones.
- "Size: 308" (282 added + 26 deleted by the numstat command in the brief).
- Each A1, A2, A4 and A5 bullet matches the code.
- C4 to C8 are present.
- The t22 and t21 test changes are as described.

Does not establish two things. "521 ok, 0 not ok ... eleven files" was not re-run (Unverifiable by itself; the targeted suites passed). The C8 remedy is accurate only in part; claim 11 carries that verdict.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-feat-answers-file-range-line.md:1-12`; numstat inline above

---

## Claim 33: the pass-1 rubric

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:42,82-86,103-104`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Most of the rubric checks out:
- The header counts (8 fixed and 1 acknowledged amber, 12 green rows, "6 files and 478 lines" = 462+16 at 553328f2).
- The two Considered Overrides rows match override-log.md:748 and :989.
- The Fixed rows A1, A2, A4 to A9 and C2 to C7 are true at HEAD.

Two Fixed rows overstate.

- **C8** says "row 24's text ends with the remedy, a line of the entry's own". The text is there, but the remedy works only when the line goes into the range's own file (claim 11, probe1).
- **C1** says "a 20-digit queried ID ... is tested". It is, but the test does not discriminate the cap it is meant to pin (claim 27).

**Evidence:** `docs/reviews/override-log.md:748,989`; SCR/probe1.out

---

## Claims Requiring Attention

### Incorrect
- **Claim 11** (`scripts/lib/dev-cycle-read.sh:1407,1570`): row 24's printed remedy "(a line of its own, ID: [N], answers it)" fails when that line is in any other answers file: the range row still returns the skip (probe1). It works only inside the range's own file, and then only because the edit moves K. Either reword it ("in that answers file", or "any change to that file") or let a line of the entry's own outrank a row-24 range.

### Stale
- **Claim 31** (commits b472f351, 553328f2): "a skip on each (queried) open entry with no other answer" describes row 25 before 7339d4d4. It now also fires for an entry only a range answers. This cannot be changed without a rebase; 7339d4d4's A2 bullet carries the change.

### Mostly Accurate
- **Claim 16** (`scripts/dev-cycle.sh:89-94`): the limits parenthetical leaves out B not below A and the presence rule (row 24).
- **Claim 17** (`skills/dev-cycle/SKILL.md:1024-1026`): "each open entry the file is read for" leaves out files added before Opened: and changed since. Those also trigger row 25 (probe3). Use "opened on or before the file's last change".
- **Claim 27** (`docs/working/research-...md:194`, pre-mortem row 1): the 20-digit queried-ID test wraps to a value in no span, so it would pass without the length cap. Pin it with an ID that wraps into a span, for example `Q-18446744073709551617` against `Q-1..1: [1]`.
- **Claim 33** (rubric rows C8 and C1): Fixed overstates; see claims 11 and 27.

### Unverifiable
- **Claim 30** (research doc :169): token figures need the orchestrator's usage records.

No process started by this run is still running. All probes and bats runs ran in the foreground under `timeout`, and `ps` afterwards showed none.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report, structured per the code-fact-check skill, returned in full as your final message, with one verdict for each of the 33 checklist items of the brief and for any further checkable claim the branch adds or changes.
- Answered: yes. All 33 items have verdicts; no further claims beyond the checklist needed their own number.
- Out of scope: the four pass-1 report files under docs/reviews/, read only where a claim cites them; the full 521-test suite re-run (too expensive; the targeted cases ran and passed).
- Escalate: claim 11, a misleading row-24 remedy with a behavioural cause; the author should reword it or change the code. Claims 16, 17 and 27 are small wording and test-pin fixes.
