Commit: c2a2d07c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-answers-file-range-line (branch feat/answers-file-range-line)
**Scope:** whole branch `git diff main...HEAD` at c2a2d07c. The 33 checklist items of fc-brief-p2.md come first, then one further claim (Claim 34).
**Checked:** 2026-12-15
**Total claims checked:** 35
**Summary:** 2 incorrect, 2 stale, 7 mostly accurate, 1 unverifiable, 23 verified
**Commit:** c2a2d07c
**Replication:** k=3

Merged from the replicate reports (`-r1`, `-r2`, `-r3` beside this file) by claim number, most severe verdict wins; each section is the winning replicate's own text. Claims 1 to 33 follow the shared checklist. Replicates 1 and 3 each added a different claim numbered 34: replicate 3's is Claim 35 here. This replaces the pass-1 report (k=1, at 553328f2), which is in commit ca93239b.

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the regex `match(t, /^Q-[0123456789]+\.\.(Q-)?[0123456789]+:/)`, the 6-digit cap and the row shape under mawk. It does not establish how check_answer uses the row (see Claims 8 to 12)." · r3: "Covers the regex, the 6-digit check and the row layout (including `order` rows putting the lower number first). It does not establish anything about a CRLF line beyond the existing `sub(/\r$/,"")`."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers order, then wide (`b - a >= 20`), then `plain(r) ? option(r) : "unrecognized"`, and `hint[nrows + 1] = ""`. It does not establish what check_answer prints (Claim 10)." · r2: "Covers the order → wide → plain() → unrecognized chain:"

---

## Claim 3: "A keep, drop or done becomes noted when the next line that is not blank is none of the three kinds of line here (text, a fence line too)"

**Location:** `scripts/lib/dev-cycle-read.sh:1249-1250`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every case the brief lists, under mawk. It does not establish a CRLF file other than the one-line case.
**Legibility-target:** for-orchestrator-synthesis

What follows the range, and what the range reads:

| Next line | Result |
|---|---|
| a blank, then text | noted |
| a `Q-2: [2]` line | keep |
| another range | keep (the second range, followed by text, is noted) |
| a looks-like line | keep, plus a `~` row |
| a fence | noted (`fence($0) { pend = 0; note(); next }`) |
| end of file, or trailing blanks | keep |
| an indented range | noted (it counts as text) |
| text, when RESULT is already order, wide or unrecognized | unchanged (`rp` is 0) |

A range line with more than 6 digits always matches the near pattern, so the "three kinds" are exhaustive.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1260,1262,1267,1275,1278-1279`; awk-probe.txt

---
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers each case the brief listed:" · r3: "Covers every case the brief lists. It does not establish the effect of `noted` downstream (claim 10)."

---

## Claim 4: the shape of a looks-like line, and "Neither line is a bare Q-NNN: line's HINT"

**Location:** `scripts/lib/dev-cycle-read.sh:1251-1256`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex at :1278 and the `pend = 0` in both branches. It does not establish completeness against shapes the comment does not name (lists and worded ranges are stated as unseen).
**Legibility-target:** for-orchestrator-synthesis

Probe results:
- One en dash before `Q-9` reads near. Two en dashes print nothing, which matches "one en dash".
- `Q-7. Done` prints nothing.
- `Q-7 -:` reads near.
- A bare `Q-1:` followed by a range, or by a near line, keeps HINT empty (`Q-1 1 unrecognized ` with the empty fourth field).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1272,1278`; awk-probe.txt

---
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers these lines being read as near:" · r3: "Covers the regex at `:1278` and `pend = 0` on both branches. It does not establish detection of lists or worded ranges, which are stated as not seen."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the row assembly at :1348 (`"${csha[$p]:--}"` sits before `$t`) and csha being filled from the `--diff-filter=d` loop, which includes adds. It does not cover the stale inner comment at :1321 (Claim 34)." · r3: "Covers the field order, `%H` as COMMIT and the `-` default. It does not establish when `csha` can actually be empty: the `d` filter also lists adds, so `-` is practically unreachable."

---

## Claim 6: ans_names comment (leading zeros, 6 digits, no wrap or octal, "a longer one is in no span")

**Location:** `scripts/lib/dev-cycle-read.sh:1474-1478`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `while [[ "$n" == 0?* ]]` and `(( ${#n} <= 6 && 10#$n >= … ))`. Test t22 pins `open Q-99999999999999999999`, and t21 pins Q-007 matching span 7..11. It does not establish an all-zero ID other than `Q-0`.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1479-1485`; bats-dc.txt (ok 2, ok 3)

---
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers zero-stripping, the cap of 6 digits and `10#`." · r3: "Covers the zero strip, the 6-digit guard and the base-10 compare. It does not establish what a range row whose span is not awk's own numbers would do (none is produced)."

---

## Claim 7: entry_at: a missing, unreadable or refused file "holds no entry"

**Location:** `scripts/lib/dev-cycle-read.sh:1486-1488`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `git cat-file … | awk … || continue` under pipefail, and the `case` that accepts only `open|keep|drop|done|unrecognized` followed by a newline, so `dup`, `odd`, `unbalanced`, `quoted` and empty output all fall through. It does not establish behaviour when K is "-" beyond the cat-file failing, which also falls through.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lib/dev-cycle-read.sh:1489-1496`

---
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what each case does:" · r3: "Covers the missing, unreadable, odd, unbalanced, quoted and dup outputs, all of which fall through to `return 1`. It does not establish behaviour when K is `-`: the blob read fails, so the entry counts as not present and row 24 fires."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers each sentence:" · r2: "Covers these statements:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the order of the checks:" · r2: "Covers the order of the checks inside the loop:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the `case "$res"` WHY strings and the echo at :1569. All four WHYs are asserted in t22 (order, wide, noted, unrecognized). It does not establish a RESULT other than the five the awk emits (the `*)` branch would map any of them to unrecognized)." · r3: "Covers all four reasons, checked against the code at `:1563-1566` and against t22's output. It does not establish what happens for an answered entry (claim 8)."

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
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1: "The condition (no entry for ID at K, through entry_at) is verified. The printed remedy is what is refuted, in three of the four ways an owner can follow it. This does not establish whether the fix belongs in the text or in the code." · r2: "The condition and the main text are verified (t21's Q-022). The remedy is refuted when the line of its own is put in any other answers file. Does not establish how often owners write such a line into the range's own file."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers these parts of the code:" · r2: "Covers the parts of the condition:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Each named test asserts that row for a range line:" · r2: "Each label is pinned by an assertion for a range line:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "The only text change is row 17's possible ` (a range line that WHY)`, which the terms paragraph states. Rows 18 and 19 exclude ranges, through the empty HINT and through `"$fr" != unrecognized`. This does not cover rows 1 to 11." · r2: "Covers each row against a range line:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers these points:" · r2: "Covers each sentence:"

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
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the header text against rows 23 to 25. It does not establish anything about the rest of the header." · r3: "Covers the header's statement of the limits. It does not establish the lib's behaviour, which claims 10 to 12 cover."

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
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers each clause:" · r3: "Covers each clause:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Each comment matches the assertion under it:" · r2: "Each comment matches the assertion under it:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers each block:" · r2: "Each comment matches its assertion, including:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers these results:" · r2: "Covers these results:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers these checks:" · r3: "Covers the following:"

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
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "Covers every Limits row:" · r2: "The 28 files at 069c1fe3 hold 169 answer lines, and 70 have text directly under them. After a blank line there are 3 by the brief's strict definition: 10-28-26.txt:27, 9-18-26.txt:3 and answers-12-14-26.txt:9. The third is the range line itself, which the reader treats as an answer line, not text, so 2 matches the reader's own terms. The fence-as-text rule matches `:1262`."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers these checks:" · r3: "Covers the following:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers these checks:" · r3: "Covers the following:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers these checks:" · r3: "Covers the following:"

---

## Claim 26: plan, test specification table, Rollback paragraph

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:159-188`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** The plan and the test-spec rows hold. Each spec row maps to an assertion in t21, t22 or the orchestrator case. The size is under 400 lines (308). This does not establish a revert that I ran.
**Legibility-target:** for-author

The Rollback paragraph says an entry closed from a range "turns into row 20's skip …, which the owner clears by adding a single line for it". Row 20 clears only on a line in the cited file, P, that reads option N: `[[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]` at `scripts/lib/dev-cycle-read.sh:1575`. A single line in another answers file leaves the skip in place. A precise version: "adding a single line for it, with the same option, to that answers file".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1575,1589-1590`

---
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers these statements:" · r3: "Covers the following:"

---

## Claim 27: pre-mortem rows 1 to 16

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:190-213`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Each named test exists and covers its family:
- Rows 1 and 2: the 7-digit range, the 20-digit ID, leading zeros.
- Rows 3 and 4: Q-021 and Q-022.
- Row 5: mid-line, fence, code span.
- Rows 7 to 12.
- Row 15's uncovered shapes: `Q-466 - [2]` prints nothing, as stated.
- Row 16 is correctly marked not covered.

This does not establish row 14 (out of scope by S1).
**Legibility-target:** for-author

Row 6, "A second range or a list on one line (`Q-1..3, Q-5..7: [1]`) … the detector sees it (row 25)", is true only when the line starts with a range:
- The awk probe gives `Q-1..3, Q-5..7: [1]` as near.
- `Q-1, Q-5..7: [1]` and `Q-1, Q-2: [1]` print no row.

That agrees with row 13 and "Not done here", which call lists unseen. Row 6 should say "a second range after a first one" rather than "a list".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1278`; awk-probe.txt ("list singles", "list single then range", "list starting range")

---
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "Rows 2 to 16 are verified:" · r3: "Every test a row names exists:" · r2 (its reason for Mostly accurate, row 1): "the test's `Q-99999999999999999999` wraps (`$(( 10#99999999999999999999 ))` gives 7766279631452241919) to a value in no span. That assertion would still pass with `${#n} <= 6` removed, so the queried-ID half of the family is covered by code but not pinned by a test. An ID such as `Q-18446744073709551617` against a `Q-1..1` range would pin it."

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers these checks:" · r3: "Covers the following:"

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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers these checks:" · r3: "Covers the following:"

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
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1: "The arithmetic holds: 179+143+130+158 = 610. The figures themselves are the orchestrator's own record, and nothing in the repo contradicts them. This does not establish the per-agent token counts." · r3: "The token figures (179k, 143k, 130k and 158k, about 610k in total) are the orchestrator's own record. Nothing in the repo contradicts them. The sum is arithmetically consistent: 179 + 143 + 130 + 158 = 610."

---

## Claim 31: bodies of b472f351, 3ff17d51 and 553328f2

**Location:** commits b472f351, 553328f2 (3ff17d51 holds)
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** 3ff17d51's "Three cases" holds. 553328f2's "Size: 256" holds (numstat 3f64b5a6..553328f2, excluding docs: 240+16). "build-loop.sh is unchanged" holds. This does not cover the later commits (Claim 32).
**Legibility-target:** for-author

Two statements are superseded by 7339d4d4:
- b472f351 says "A line that only looks like a range is a skip on each queried open entry with no other answer".
- 553328f2 says "A line that only looks like a range is a skip on each open entry with no other answer (row 25)".

Since 7339d4d4 (A2), row 25 also holds for an entry that a range line answers. It now requires no `Q-NNN:` line of its own: `if [[ "$hit" == open && -z "$own" && -n "$near" ]]` (`scripts/lib/dev-cycle-read.sh:1583`).

553328f2's read limits also leave out the `noted` refusal that 7339d4d4 added. The commit bodies cannot change without a rebase. The fix commit and the table carry the current rule.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1572,1583`

---
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r2: "Most statements still hold:" · r3: "Covers the following:"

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
**Replicate verdicts:** r1=Unverifiable · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "Everything checkable holds:" · r2: "Covers these statements:"

---

## Claim 33: rubric `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md` (Fixed rows, overrides, header counts)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:6,49` (row C8)
**Type:** Reference / Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Everything except C8 holds:
- The Fixed rows A1, A2, A4, A5, A6, A7, A8, A9, C1, C2, C4, C5, C6 and C7 match HEAD.
- Both Considered Overrides rows match `docs/reviews/override-log.md:748,989` in substance.
- The header's "8 fixed and 1 acknowledged" matches A1 to A9.
- "6 files and 478 lines" matches numstat 3f64b5a6..553328f2.

This does not establish anything about the four pass-1 report files.
**Legibility-target:** for-author

C8's status reads "Fixed (… row 24's text ends with the remedy, a line of the entry's own)". The text does end that way, but the remedy is false in the common case (Claim 11). An own line in another answers file leaves row 24's skip in place, and one in the same file with a different option gives row 17. C8's finding ("names the cause but no remedy") is therefore not fixed. The skip now names a remedy that misleads.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1570`; probe-row24.txt

---
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Most of the rubric checks out:" · r3: "Covers the following:" · r2: "**C1** says \"a 20-digit queried ID ... is tested\". It is, but the test does not discriminate the cap it is meant to pin (claim 27)." · r3: "A6's note, \"The header names the limits in brief\", is true, but two of the limits are left out (claim 16)."

---

## Claim 34: answers_index inner comment: "each commit is "\001DATE" then NUL"

**Location:** `scripts/lib/dev-cycle-read.sh:1321`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the token shape that the comment describes. It does not establish anything about the names part, which is unchanged.
**Legibility-target:** for-author

This branch changed the format to `--format='%x01%cs %H'` (:1327), and the parser now splits the token: `d="${t#$'\001'}"; k="${d#* }"; d="${d%% *}"` (:1330). Each commit's token is therefore `"\001DATE SHA"`, but the comment still says `"\001DATE"`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1321,1327,1330`

---
**Replicate verdicts:** r1=Stale · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 35: Row 25's printed "ID has no line of its own (ID: [N])"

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
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** none

---

## Claims Requiring Attention

### Incorrect
- **Claim 11** (``scripts/lib/dev-cycle-read.sh:1407`, `:1570``): winning verdict from r3; r1=Incorrect · r2=Incorrect · r3=Incorrect
- **Claim 33** (``docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:6,49` (row C8)`): winning verdict from r1; r1=Incorrect · r2=Mostly accurate · r3=Mostly accurate

### Stale
- **Claim 31** (`commits b472f351, 553328f2 (3ff17d51 holds)`): winning verdict from r1; r1=Stale · r2=Stale · r3=Stale
- **Claim 34** (``scripts/lib/dev-cycle-read.sh:1321``): winning verdict from r1; r1=Stale · r2=— · r3=— · single-replicate detection

### Mostly accurate
- **Claim 16** (``scripts/dev-cycle.sh:89-94``): winning verdict from r2; r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
- **Claim 17** (``skills/dev-cycle/SKILL.md:1018-1026``): winning verdict from r2; r1=Verified · r2=Mostly accurate · r3=Verified
- **Claim 22** (``docs/working/research-2026-12-15-answers-file-range-line.md:68``): winning verdict from r3; r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- **Claim 26** (``docs/working/research-2026-12-15-answers-file-range-line.md:159-188``): winning verdict from r1; r1=Mostly accurate · r2=Verified · r3=Verified
- **Claim 27** (``docs/working/research-2026-12-15-answers-file-range-line.md:190-213``): winning verdict from r1; r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- **Claim 32** (`commits ca93239b, 7339d4d4`): winning verdict from r3; r1=Unverifiable · r2=Verified · r3=Mostly accurate
- **Claim 35** (``scripts/lib/dev-cycle-read.sh:1408`, `:1584``): winning verdict from r3; r1=— · r2=— · r3=Mostly accurate · single-replicate detection

### Unverifiable
- **Claim 30** (``docs/working/research-2026-12-15-answers-file-range-line.md:169``): winning verdict from r2; r1=Unverifiable · r2=Unverifiable · r3=Unverifiable

## Escalations

- r1 (addressee: orchestrator): Claim 11 / C8. Row 24's printed remedy sends the owner to a fix that does not work when they write a new answers file. It needs a fix round: correct the text, or let an own line in any file answer the entry. The rubric's C8 status should change to match.
- r2 (addressee: orchestrator): claim 11, a misleading row-24 remedy with a behavioural cause; the author should reword it or change the code. Claims 16, 17 and 27 are small wording and test-pin fixes.
- r3 (addressee: orchestrator): Claim 11. Row 24's printed remedy sends the owner to a fix that does not clear the skip when written in a new day's answers file. The orchestrator should decide whether that is a code or wording fix before merge.

## Verdict stability

- Clusters: 35
- All replicates agreed: 27
- Disagreed or not surfaced by every replicate: 8
- Claim 17: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 22: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- Claim 26: r1=Mostly accurate · r2=Verified · r3=Verified
- Claim 27: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Claim 32: r1=Unverifiable · r2=Verified · r3=Mostly accurate
- Claim 33: r1=Incorrect · r2=Mostly accurate · r3=Mostly accurate
- Claim 34: r1=Stale · r2=— · r3=— · single-replicate detection
- Claim 35: r1=— · r2=— · r3=Mostly accurate · single-replicate detection
- Agreement rate: 27/35
