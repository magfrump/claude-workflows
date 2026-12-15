Commit: 1aa2088d

# API Consistency Review: feat/answers-file-range-line (pass 3 of 3, final confirming pass)

**Scope:** `git diff main...HEAD` at 1aa2088d. The surface reviewed:
- the lines `scripts/dev-cycle.sh --check-answer` prints (rows 12, 16, 17, 19, 20, 23, 24 and 25 of `check_answer`'s table), checked against how each consumer parses them;
- the ANS_ROWS row format;
- the answers-file grammar the owner writes;
- SKILL step 7's description of that grammar, and the `--check-answer` header.

**Date:** 2026-12-15
**Based on:** the Stage 1 fact-check summary (`shared/fact-check-summary.md`, k=3 at 1aa2088d) and the rubric at c2a2d07c. Acknowledged items are not re-filed.

What I read in full:
- **The lib:** `ANSWERS_FILE_AWK` (`scripts/lib/dev-cycle-read.sh:1258-1286`), `answers_index` (:1313-1352), the comment and table above `check_answer` (:1353-1474), `answer_word` (:1478-1480), `ans_names` (:1486-1492), `entry_at` (:1496-1503) and `check_answer` (:1506-1604).
- **Each consumer's parse:**
  - `build-loop.sh`: `approval()` :1989-2010, `QDIFF_AWK`'s `fileclosed` :2708-2719 and its END :2740-2756, `file_cleared` :3052-3063;
  - `board-collect.sh` :211-220 and `board-answer-file.sh`'s `board_line` :37-45;
  - `board-answer.sh` :233-245 and :281-283;
  - `rubric-check.sh` :323-336;
  - `approval-reask-scan.sh` :297-302;
  - the in-flight `feat/git-exec-state-answer-filter` (235efefa), `scripts/lib/git-exec-state.sh` :133-148.
- **The docs:** SKILL step 7 (`skills/dev-cycle/SKILL.md:1008-1034`) and the `--check-answer` header (`scripts/dev-cycle.sh:61-96`).

Probes are in `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/api/`: `probe3.sh`, with its output in `probe3.out`, and the bats log in `bats.out`.

## Baseline Conventions

- **Output shape.** Each queried ID gets one line, in one of four shapes: `open ID`; `OPTION ID` (OPTION is keep, drop, done or unrecognized); `OPTION ID from PATH:LINE`; `skip ID: REASON`.
- **Consumers parse by prefix only.** The only parser of the ` from PATH:LINE` suffix is `answer_word`, and it reads it only on keep, drop, done and unrecognized lines. `approval()`, `file_cleared`, `board-answer.sh`, `rubric-check.sh` and the filter branch all call `answer_word`. `board-collect.sh` and `approval-reask-scan.sh` match `keep\ *`, `skip\ *` and similar prefixes.
- **Skip reasons are prose carried unread.** `approval()` puts the reason into MERGE_WHY. The board prints `UNREADABLE ID (check_answer: …)`, and `board_line` ignores that line. The re-ask scan prints `cannot-tell: … (REASON)`.
- **A skip's cause text names what actually happened.** Row 20's cause until this branch was `deleted, changed, or the file gone`. It was reworded on this branch by A11, which is what Finding 1 is about.
- **The table is the contract.** Each row's last column names the tests that pin it, and `dev-cycle.bats`' contract-table test checks those labels.
- **Short commit ids in gate texts.** Most gate texts print 12 hex digits (`landings.sh:72,80,86`, `rubric-check.sh:356`, `board-answer.sh:304`, `build-loop.sh:1992`, `approval-reask-scan.sh:228`). The digest header prints 7 (`dev-cycle.sh:286`).

## Name-Pattern Audit

No new public name since pass 2. 5af9ef61 and the merges added only printed-text changes. The pass-2 audit stands; it is re-checked here against HEAD.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| RESULT `order`, `wide`, `noted`; row ID `~` with RESULT `near` | ANS_ROWS field values | `keep`, `drop`, `done`, `unrecognized` | `scripts/lib/dev-cycle-read.sh:1243-1256` | Consistent and internal. `check_answer` maps each one to a skip (open entry) or to `unrecognized` (answered entry), so none reaches a consumer. |
| Span ID `LO..HI` | ANS_ROWS ID field | `Q-NNN` | `dev-cycle-read.sh:1300-1305` | Consistent and internal. Executed: `rg 'ANS_ROWS\|ANS_BAD\|ANSWERS_FILE_AWK'` outside `docs/` finds no reader outside the lib. |
| COMMIT field (before HINT) | ANS_ROWS field | DATE, CHANGED | `dev-cycle-read.sh:1300` | Consistent. HINT, the only field that can be empty, stays last, and the one reader (`check_answer` :1553) reads 8 fields. |
| `ans_names`, `entry_at` | lib functions | `answer_word`, `entry_why`, `main_entry`, `main_file` | `scripts/lib/dev-cycle-read.sh` | Consistent with the lib's lowercase helper names. |
| `t21`, `t22` | legend labels | `t1`-`t19` | `dev-cycle-read.sh:1414-1434` | Consistent. t20 is left free for the filter branch. Main still has no t20 (checked with `git show main:…`). |
| `(commit K)` printed as `${k:0:7}` | printed short commit id | 12-digit ids in the gate texts; 7 digits in the digest | see Baseline | Informational: Finding 3 |

## Findings

#### 1. Row 20's cause text names a refused range by its file, not its line, so a single line's row-20 text changes and the wrong range can be named

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1580`, :1600 (table row :1404)
**Move:** 4 (error consistency) and 3 (consumer contract)
**Confidence:** High (executed)
**Legibility-target:** for-author
**Executed:** yes. `api/probe3.sh`, cases A and B; output in `api/probe3.out`.

**Evidence (verbatim):**
- :1580: `        [[ "$rec" != "$a: ["[123]"] (from $p:"* ]] || cw="$p:$l, a range line, $why"  # row 20's cause`
- :1600: `    echo "skip $a: its entry in $where records \"$rec\", but no line of that answers file on the default branch reads that option for $a now (${cw:-deleted, changed, or the file gone})"; return`
- This excerpt ends at :1580. The enclosing `check_answer()` continues to :1604, and I read it. `cw` is reassigned on every refused range row in the cited file and is read only at :1600.

**Case A.** Q-5 is ANSWERED and records `Q-5: [1] (from docs/human-author/answers-a.txt:5)`. F:5 was `Q-5: [1]`, and F:1 is a refused range, `Q-1..9: hold these`. Line 5 is then deleted. Output: `skip Q-5: its entry in docs/working/questions.md records "Q-5: [1] (from docs/human-author/answers-a.txt:5)", but no line of that answers file on the default branch reads that option for Q-5 now (docs/human-author/answers-a.txt:1, a range line, answers with something other than one plain option ([1], [2] or [3], nothing after it))`. The real cause is the deletion of line 5. Before this branch the text read `(deleted, changed, or the file gone)`.

**Case B.** Q-6 records `(from …answers-a.txt:1)`. F:1 `Q-6..7: [1]` is now refused by the note `thanks` under it, and F:4 `Q-2..8: other` also spans Q-6. Output: `… reads that option for Q-6 now (docs/human-author/answers-a.txt:4, a range line, answers with something other than one plain option …)`. The line the record cites is F:1, which is refused as `noted`. The text names F:4, the last refused range in the file.

**What goes wrong:** The table row matches the code ("with a refused range line for ID in that file"), so this is not drift from the table. It does contradict brief criterion 6 ("Do not change what the reader prints for a single line") and 5af9ef61's body ("A single line's row 20 text is unchanged"), and it breaks the convention that a skip's cause names what happened.

**Impact:** Every case fails closed: it is still a skip, so `approval()`, the board, `rubric-check.sh` and the re-ask scan all hold. The owner is pointed at the wrong line. Both cases need an edit after the close, which is rare, hence Minor and not Inconsistent. This is the fact-check's FC-1, which r3 escalated to the orchestrator; filed here as its API facet.

**Recommendation:** Set `cw` only when the refused range is the line the record cites: `[[ "$rec" == "$a: ["[123]"] (from $p:$l)" ]]`. Otherwise keep the generic three causes. Pin case A or B in t21. If left as is, record it as a limit in row 20 and the "Why" paragraph.

#### 2. SKILL step 7 says to cite "the range's PATH:LINE"; the printed line cites the entry's own line when that line is read first

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1026-1028`
**Move:** 3 (documentation drift)
**Confidence:** High on the behaviour (executed); Medium that an agent would follow the parenthetical over the printed text
**Legibility-target:** for-author
**Executed:** yes. `api/probe3.sh`, cases C and C2.

**Evidence (verbatim):**
- SKILL.md:1026: ``drop or done is a `skip`. A range line, `Q-A..B: [N]` or `Q-A..Q-B: [N]`, is read as that``
- SKILL.md:1027: ``line for each entry numbered A to B and prints the same `OPTION Q-NNN from PATH:LINE` for each``
- SKILL.md:1028: `(close and land each as above, citing the range's PATH:LINE). It is read only with one plain`
- dev-cycle-read.sh:1586: `    if [[ -z "$src" ]]; then fr="$res"; fw="$rw"; src="$p:$l"`

The file holds `Q-3: [1]` then `Q-1..4: [1]`: output `keep Q-3 from docs/human-author/answers-a.txt:1`, the entry's own line. With the two lines in the other order, `keep Q-3 from …answers-a.txt:1` is the range. SRC is the first file line read, so the printed PATH:LINE is the range's only when the range comes first.

**Impact:** An agent that writes `(from PATH:LINE)` from the parenthetical, not from the printed line, has the close refused by `file_cleared` (build-loop.sh:3062, a byte-for-byte compare). That fails closed: the close is retried next iteration. The earlier sentence at SKILL.md:1015 already says "PATH:LINE as printed".

**Recommendation:** Change it to "citing the PATH:LINE printed (the range's, unless a line of the entry's own is read first)", or drop "the range's".

#### 3. Row 24 prints the commit as 7 hex digits; the gate texts around it print 12

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1577`
**Move:** 2 (naming and format against the grain)
**Confidence:** High
**Legibility-target:** for-author

**Evidence (verbatim):**
- :1577: `        entry_at "$k" "$a" || { echo "skip $a: $p:$l, a range line, reaches $a, but its entry was not in a questions file when that answers file was last changed (commit ${k:0:7}), so it is not read for $a (add $a: [N] to that answers file to answer it; if N is not the range's option, take $a out of the range too)"; return; }`

This is the first commit id any `check_answer` text prints. The gate texts the owner sees beside it use 12 digits; the digest of the same script uses 7, so either length has a precedent. t21 pins it with `git rev-parse --short=7`.

**Recommendation:** None needed before merge. If row 24's text is touched again, consider `${k:0:12}` and update t21's `K=`.

## What Looks Good

Each claim below would back a Confirmed Good row, so each is routed to the fact-check.

- **The output contract is backward-compatible for every consumer.** A range answer prints the existing `OPTION ID from PATH:LINE` shape; every refusal of a range is a `skip ID: …` line; no consumer reads past the `skip ID: ` prefix; only `answer_word` reads the suffix; the filter branch at 235efefa compares through `answer_word` (`git-exec-state.sh:133-148`). Reasoned. `route: code-fact-check`
- **ANS_ROWS has one reader.** `rg` outside `docs/` finds `ANS_ROWS` only in `dev-cycle-read.sh`. Executed. `route: code-fact-check`
- **A range closes and lands like a single line.** `file_cleared` rebuilds `Q-NNN: [N] (from PATH:LINE)` from the range's printed line, and a refused range closes nothing. Executed: the `--cycle-diff takes a --file-answered close of an entry a range line answers` case passes at HEAD. `route: code-fact-check`
- **The limits read the same in all four places** (width, 6-digit cap). Reasoned; t21 and t22 pass at HEAD. `route: code-fact-check`
- **Contract-table hygiene.** t21 and t22 have one legend line each and start exactly one test; the duplicate-label check passes. Executed. `route: code-fact-check`
- **Row 24's remedy works through the window rule.** Row 24 is reachable only when the range's file was added on or after the entry's `Opened:` date (a file added earlier and changed since returns row 16 first, :1560-1565). Reasoned; t21 executes both halves. `route: code-fact-check`
- **No new text can break the board listing.** Range texts appear only after `UNREADABLE ID (check_answer: `, a line `board_line` ignores (`board-answer-file.sh:42`). Reasoned. `route: code-fact-check`
- **Acknowledged items checked against HEAD.** C7, C9 and C10's recorded reasons still hold.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Row 20's cause names a refused range by file, not line: a single line's text changes, and the last refused range is named | Minor | `scripts/lib/dev-cycle-read.sh:1580`, :1600 | High |
| 2 | SKILL step 7's "citing the range's PATH:LINE" is wrong when the entry's own line is read first | Minor | `skills/dev-cycle/SKILL.md:1028` | High (behaviour) / Medium (impact) |
| 3 | Row 24 prints a 7-digit commit id; the gate texts around it print 12 | Informational | `scripts/lib/dev-cycle-read.sh:1577` | High |

## Overall Assessment

The branch's public surface is consistent and backward-compatible: single-line output is unchanged except in the narrow row-20 case of Finding 1; every new result is a `skip ID: …` line or an existing `OPTION ID from PATH:LINE` line; every consumer, including the in-flight filter branch, parses by prefix or through `answer_word` and needs no change; the ANS_ROWS format change has no reader outside the lib. Two small text gaps (Findings 1 and 2) both fail closed and only misdirect a reader. Nothing here blocks merge on API grounds.

## Goal-Alignment Note

- Success criterion (restated verbatim): "an API consistency review in the api-consistency-reviewer skill's format, returned as your final message, each finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note."
- Answered: yes; rows 12, 16, 17, 19, 20, 23, 24 and 25 as each consumer parses them, the ANS_ROWS format, the owner's grammar and SKILL step 7, each finding stating whether it was executed or reasoned.
- Out of scope: FC-2, FC-4, FC-5 and FC-6 (comment and research-doc accuracy, owned by the fact-check); whether a note under a range should un-close entries (recorded under A11); exploitability and performance.
- Escalate: Finding 1, to the orchestrator together with FC-1; Findings 2 and 3, to the author, optional one-line text fixes.
