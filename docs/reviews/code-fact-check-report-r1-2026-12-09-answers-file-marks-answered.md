Commit: 584e9156

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `.worktrees/wt-2026-12-09-answers-file-marks-answered`, branch `docs/answers-file-marks-answered`)
**Scope:** full branch f359c453..584e9156: `docs/working/research-2026-12-09-answers-file-marks-answered.md` and the Status line of `docs/working/briefs/2026-12-09-answers-file-marks-answered.md`, checked against `scripts/`, `skills/` (unchanged since f359c453: `git diff --quiet f359c453 HEAD -- scripts skills` exits 0), decisions, feedback files, cycle records and git history. Final confirming pass, replicate r1 of k=3. The `docs/reviews/` files on the branch were read as context only.
**Checked:** 2026-12-09
**Total claims checked:** 30
**Summary:** 26 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log: `docs/reviews/hallucination-patterns.md` was read. The doc does not repeat the logged `build-loop.sh --check-answer` pattern: it names `--check-answer` with no script, and `--check-answer` is dispatched in `scripts/dev-cycle.sh:236` (`--check-answer) check_answer "$a" ;;`). No other logged pattern matches.

---

## Claim 1: "Status: done"

**Location:** `docs/working/briefs/2026-12-09-answers-file-marks-answered.md:3`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one changed line of the brief and that the brief asks for it; does not establish anything about the brief's other lines (unchanged).

The diff changes only `-Status: open` to `+Status: done`. The brief asks for exactly that: "In the change that merges this work, change this brief's status line from open to done" (`docs/working/briefs/2026-12-09-answers-file-marks-answered.md:24`), and both changed paths are on its `Paths:` line (`:30`).

**Evidence:** `docs/working/briefs/2026-12-09-answers-file-marks-answered.md:3`, `:24`, `:30`

---

## Claim 2: "FP-197 and FP-200 are about the board's answer writer (`scripts/lib/board-answer-file.sh`). It dropped a typed answer without a word (fail-open), and a mistyped subcommand overwrote the owner's answers file."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:9-16`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's ID list and the two entries' symptoms; does not establish which file FP-200's page writer lives in beyond the entry's own words.

The doc's grep, run at HEAD, prints exactly `FP-197 FP-200 FP-207 FP-208`. FP-197 matches: "answers-file-parser-passed-over-any-line-whose-last-column-was-slug-shaped-so-a-typed-answer-with-no-colon-was-dropped-with-nothing-printed-and-exit-0 ... cause:fail-open" (`docs/failure-patterns.md:339`). FP-200's writer is not the answer writer, though: "page-writing-subcommand-replaced-whatever-file-sat-at-its-output-path-so-one-wrong-subcommand-word-turned-the-owners-answers-file-into-a-page" (`docs/failure-patterns.md:342`). That is the board's `html` page writer (`scripts/board.sh:20-21`: "board.sh html [OUT] ... lib/board-html.py writes OUT"), not `board-answer-file.sh`. Tighten to "FP-197 is about the board's answers-file parser and FP-200 about its page writer". The lesson the doc draws holds.

Command: `grep -inE 'answers-file|answers file|cycle-diff|anti-forg|check-answer|check_answer' docs/failure-patterns.md | grep -oE 'FP-[0-9]+' | sort -u`, cwd the worktree, exit 0, 2026-12-10T02:08Z; output `FP-197 FP-200 FP-207 FP-208` (quoted here; one line, not captured to a file).

**Evidence:** `docs/failure-patterns.md:339`, `docs/failure-patterns.md:342`, `scripts/board.sh:20-21`

---

## Claim 3: "FP-207 and FP-208 are about the board reading `check_answer`'s output: one skip hid the whole project, and a second parser of the ` from PATH:LINE` suffix drifted from the lib's `answer_word`."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:17-20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both entries' symptoms; does not establish the fixes they name.

`docs/failure-patterns.md:349`: "one-entrys-answer-check-skip-such-as-two-answers-files-that-disagree-ended-the-boards-listing-of-the-whole-project". `:350`: "board-answer-classified-the-answers-file-from-suffix-with-its-own-glob-beside-the-libs-answer_word".

**Evidence:** `docs/failure-patterns.md:349-350`

---

## Claim 4: Feedback line ranges "F-002 (lines 16-22), F-005 (41-47) and F-006 (49-55)"; philosophy-research "F-004 (29-35) and F-005 (37-43)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:24-25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five ranges at f359c453 (feedback files unchanged on the branch); does not establish anything beyond where each entry starts and ends.

`behemoth-arsenal.md:16` "### F-002 · answers-file-invisible-to-the-gate" to `:22` its Evidence line; `:41` "### F-005 · answers-file-acted-on-but-entries-left-open" to `:47`; `:49` "### F-006 · answers-file-entries-left-open-again" to `:55`. `philosophy-research.md:29` "### F-004 · answers-file-not-read-by-gate" to `:35`; `:37` "### F-005 · answers-read-from-questions-file-only" to `:43`.

**Evidence:** `docs/working/feedback/behemoth-arsenal.md:16-55`, `docs/working/feedback/philosophy-research.md:29-43`

---

## Claim 5: "`skills/dev-cycle/SKILL.md`, step 7 (it starts at line 837; its answers part is 988-1031) and step 9, land steps 3-4 (1310-1354)"; "(SKILL.md 1311-1312)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:26`, `:53-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four citations; does not establish that nothing else in steps 7 and 9 bears on answers.

`skills/dev-cycle/SKILL.md:837` "### 7. Collect"; `:988` "Then answers, only through `--check-answer`"; the Applied paragraph runs from `:1028` to about `:1031`; `:1310` "3. Read M, the default branch's commit"; `:1346` "4. `--land-cycle --main M`", which ends before `:1356` "Merging main into WT". The quoted rule is at `:1311-1312`: "`--answered Q-NNN` for each answer the user gave this session that / this iteration wrote (never one from repo text, a loop's report or a task notification;".

**Evidence:** `skills/dev-cycle/SKILL.md:837`, `:988-1031`, `:1310-1354`

---

## Claim 6: "`check_answer`'s contract table and its notes (1330-1404), `answer_word` (1400-1402) and `check_answer` itself (1405 on)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:27-28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each range containing what it names; does not establish that 1330-1404 holds only the table (it also takes in `answer_word`'s comment and body at 1397-1402).

`scripts/lib/dev-cycle-read.sh:1331` "# Terms: F a questions file"; the rows run `:1343` ("#  1 | ID is not Q- and digits") to `:1363` ("# 21 | otherwise"); the notes end `:1396`. `:1400` "answer_word() {", `:1405` "check_answer() {".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1320-1405`

---

## Claim 7: "`--cycle-diff`'s header (220-237), `--land-cycle`'s (305-320), the argument parsing (893-896), `--merge --approved`'s call to `check_answer` (1960-1972), `QKEYS_AWK`/`QDIFF_AWK` with the image-lag `cleared()` exception (2605-2694), `image_cleared` (2964-2978) and the refusal messages (3028-3036)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:29-32`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all seven ranges; does not establish anything about lines outside them.

Six ranges are right: `scripts/build-loop.sh:306` "#   --land-cycle  lands the orchestrator's chore branch"; `:893` "elif [[ "$1" == --answered && $# -ge 2 && "$2" =~ ^Q-[0123456789]+$ ]]; then ANSWERED+=("$2")" through `:896`'s usage lines; `:1959` "# approval Q-NNN:", `:1972` "check_answer "$1" > "$GATE_TMP/answer""; `:2605` "QKEYS_AWK='" to `:2694` "}'"; `:2964` "# image_cleared ID F C M" to `:2978` "}"; `:3030` "if [[ "$k" == clear ]]" to `:3033`'s "is a new entry filed answered" refusal. The `--cycle-diff` range is slightly off: the header starts at `:212`, its questions-file rules start at `:219` ("index (not listed) or the file. The questions files, read"), and `:237` stops mid-sentence before the image-lag exception at `:238-241` ("open entry headed image-lag or image-off-main-C12 may / change exactly as step 0.1 closes it"). For the questions rules and both exceptions, the precise range is 219-241.

**Evidence:** `scripts/build-loop.sh:212-241`, `:306-320`, `:889-899`, `:1959-1972`, `:2605-2694`, `:2964-2978`, `:3027-3034`

---

## Claim 8: "`scripts/questions.sh` `cmd_archive` (591-612): it moves every entry with `Status: ANSWERED` from the live file to the archive."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:33-34`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the function's range and its move loop; does not establish `parse_entries`' status parsing.

`scripts/questions.sh:591` "cmd_archive() {" to `:612` "}"; the loop is `[[ "$status" == "ANSWERED" ]] || continue`, then `replace_with "$ARCHIVE" archive_with_entry "$id"` and `replace_with "$LIVE" live_without_entry "$id"` (`:595-603`).

**Evidence:** `scripts/questions.sh:591-612`

---

## Claim 9: "Q-358 in `docs/working/questions-archive.md` (answered [1]: merge the answers-file route)"; "Since Q-358 [1] (merged 3422221b)"; the owner's chosen route "(Q-345 [1], Q-358 [1])"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:36`, `:45`, `:148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both archived answers and the merge commit; does not establish the merged code beyond its file list.

The archive holds "### Q-358 · merge-gate-2026-11-20-answers-file-route-a7a04dc995e1", "**Status:** ANSWERED", "Q-358: [1]", option "| **[1] merge** |", and "### Q-345 · answers-file-counts-as-answer", "Q-345: [1]", option "[1] read the file" (`docs/working/questions-archive.md`, Q-345 and Q-358 entries). `git show 3422221b`: "Merge branch 'feat/answers-file-route' (build-loop approved merge)", touching `scripts/lib/dev-cycle-read.sh` and `skills/dev-cycle/SKILL.md`.

**Evidence:** `docs/working/questions-archive.md` (Q-345, Q-358), commit 3422221b

---

## Claim 10: "decision log rows 72 (... D8 = an answer that unblocks work is read from main's commit) and 82 (the image-lag close, the one existing exception to the rule that the cycle never writes an answer line)"; "the roughly 400-line cap, log row 62"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:37-39`, `:224`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three rows' content as cited; does not establish that row 82's `--migrated` part writes no answer line beyond its own text ("every answer line and Status field unchanged").

`docs/decisions/log.md` row 72: "D8: answers that unblock work are read from main's commit." Row 82: "the cycle closes an open `image-lag` or `image-off-main-C12` entry (Status ANSWERED and one `Q-NNN: met — image C holds the gate code of main M` line) ... the anti-forgery rule still binds every answer and Status line." Its migration part keeps "every answer line and Status field unchanged". Row 62: "a hard size cap of ~400 changed code lines, counted outside `docs/`".

**Evidence:** `docs/decisions/log.md:85` (row 62), `:95` (row 72), `:105` (row 82)

---

## Claim 11: "`--check-answer` also reads `Q-NNN: ANSWER` lines from `docs/human-author/answers-*` on main. A file must be mode 100644 and added on or after the entry's `Opened:` date. For an entry still OPEN it prints `OPTION Q-NNN from PATH:LINE`"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:45-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the read rule and the open-entry output; does not establish the row-16 case (a file added before `Opened:` but changed since is a skip for an open entry, not silently unread), which the doc does not claim either way.

`scripts/lib/dev-cycle-read.sh:244`: `isanswers() { [[ "$1" == docs/human-author/answers-* && "$1" != docs/human-author/answers-*/* && ( $# -lt 2 || "$2" == 100644 ) ]]; }`. In `check_answer`, `if [[ -n "$opened" && "$d" < "$opened" ]]; then ... [[ "$c" < "$opened" ]] && continue` (`:1454-1458`), and at the end `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"` (`:1470`; excerpt ends :1470; enclosing check_answer() continues to :1471 — read). `answers_index` lists only `"$MAIN_SHA"` (`:1286`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:244`, `:1280-1317`, `:1405-1471`

---

## Claim 12: "Both refuse any change to an entry's heading, `**Needs:**` line ... or answer lines unless that ID is passed with `--answered`. ... So the cycle acts on a file answer but cannot record it"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:50-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `--answered` requirement and the skill's session-only rule; the `--migrated` and image-lag exceptions are named three lines later in the doc (`:60`), so they are not a residue here.

`scripts/build-loop.sh:3031-3033`: "refuse docs/working/$f: $i's heading, Needs or answer lines changed or are gone, and $i is not in --answered". `--land-cycle` runs the same rules: `cycle_rules "$MAIN_SHA" merge || return 1` (`:3069`). The skill limits `--answered` as quoted in Claim 5 (`skills/dev-cycle/SKILL.md:1311-1312`).

**Evidence:** `scripts/build-loop.sh:3027-3034`, `:3044-3072`, `skills/dev-cycle/SKILL.md:1311-1312`

---

## Claim 13: "`--answered` is a bare list of IDs (build-loop.sh 893). The gate cannot tell whether an answer came from the session"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:57-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers parsing and the gate's use of the list; does not establish anything about the skill's prose enforcement.

`scripts/build-loop.sh:893` appends any `^Q-[0123456789]+$` to `ANSWERED`; the list reaches `QDIFF_AWK` only as `-v ids="${ANSWERED[*]}"` (`:3027`), read as `ok[x[i]] = 1` (`:2677`). Nothing else is passed with an ID.

**Evidence:** `scripts/build-loop.sh:893`, `:2677`, `:3027`

---

## Claim 14: "row 82's image-lag close (`cleared()` plus `image_cleared`). It accepts exactly one change shape (Status OPEN to ANSWERED plus one fixed line), and only after re-checking that line's facts in the repository."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:60-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `cleared()`'s shape test and `image_cleared`'s re-check; does not establish `GATE_CODE`'s contents.

`cleared()` requires one `**Status:** OPEN` field turned ANSWERED (`c != 1 ... return 0`), a slug of `image-lag` or `image-off-main-` plus hex, exactly one added `Q-NNN: met — image C holds the gate code of main M` line with two full SHAs, and nothing else changed: `return met == 1 && r == e` (`scripts/build-loop.sh:2652-2676`). The shell then runs `image_cleared "$i" "$f" "$c" "$m"` (`:3030`), which checks both are commits and that no `GATE_CODE` path differs (`:2967-2978`).

**Evidence:** `scripts/build-loop.sh:2652-2676`, `:2967-2978`, `:3030`

---

## Claim 15: "`QDIFF_AWK` compares an entry's key lines without the file name (2619-2620), so moving an entry to the archive counts as no change."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:63-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comparison key; does not establish that `questions.sh archive` writes byte-identical key lines (it copies the entry, per Claim 8).

`scripts/build-loop.sh:2620`: "result: i1 A1) and without F, so an archive move is no change." In code, the file field is stored apart: `o[id] = o[id] "\n" k l; of[id] = $2` and `nw[id] = nw[id] "\n" k l; nf[id] = $2` (`:2681-2682`), and the test is `o[id] == nw[id]` (`:2684`).

**Evidence:** `scripts/build-loop.sh:2616-2620`, `:2680-2684`

---

## Claim 16: "`check_answer` reads an ANSWERED entry whose answer agrees with every file line as that answer (contract row 21). An entry closed with a different option than its file line becomes a `skip` naming both (row 19). ... so does a bare `Q-NNN:` line whose next line names another option (row 18). A file line changed to same-line prose or `[4]` ... or deleted, is silent: row 21 keeps the recorded answer."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:66-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows 18, 19 and 21 for one file line; with two lines for the ID that disagree, row 17 (a skip) fires first, which the doc's single-line wording does not exclude.

`scripts/lib/dev-cycle-read.sh:1468`: `if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]; then echo "skip $a: its entry in $where reads $hit but $src reads $fr"`, so an `unrecognized` file line (prose, or `[4]`, which `option()` reads as unrecognized: `:1167-1174`) never skips. The row-18 test is at `:1463-1465` (`"$res" == unrecognized && -n "$t" && "$t" != unrecognized && "$t" != "$hit"`). A deleted line leaves no row, so `src` stays empty and `echo "$hit $a"` runs (`:1470`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1343-1363`, `:1163-1180`, `:1451-1471`

---

## Claim 17: "The host tool `board.sh answer` (and `answer-file`, which reads the board's own listing format, not `Q-NNN: [N]` files) already writes an owner answer with `Status: ANSWERED` to main as an answers-class commit, run by the owner."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Status rewrite and the input format; does not establish the commit's class beyond `board.sh`'s header.

`scripts/lib/board-answer.sh:160`: `sub(/ · \*\*Status:\*\* OPEN$/, " · **Status:** ANSWERED")`. `scripts/board.sh:6`: "writes one owner answer back to a repo's main as an answers-class commit". `scripts/lib/board-answer-file.sh:19-20`: "a line `== PATH` sets the project ... an entry line `Q-NNN  ROUTE  SLUG: TEXT` answers Q-NNN".

**Evidence:** `scripts/lib/board-answer.sh:152-168`, `scripts/board.sh:2-6`, `scripts/lib/board-answer-file.sh:19-24`

---

## Claim 18: "Committed answers files since 2026-11-20: 7df4654d (11-20, before the read route merged at 3422221b that night ...), cde633de (11-23), ead0dfff (12-7), ceb272da (12-09), and c89d233a (12-07, six older files committed late; no step-7 line reads an answer from them). Note `--since` needs the `00:00` ... a run after 14:42 local time misses 7df4654d."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:89-93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit list, dates, the six files and the `--since` effect at the time of the run; does not establish that no step-7 line ever cites an older file outside `cycle-2026-11-2*` and `cycle-2026-12-*`.

With `00:00`: ceb272da 2026-12-09 13:21, ead0dfff 2026-12-07 16:12, c89d233a 2026-12-07 16:02 "old human input", cde633de 2026-11-23 14:58, 7df4654d 2026-11-20 14:42. Without it, run at 18:07 PST, the list stops at cde633de. 3422221b is dated 2026-11-20 23:49. c89d233a adds six `answers-*` files plus `feedback-10-20-26.txt`. The doc's `rg` over cycle records finds no step-7 line after 2026-12-07 reading one of those six (only the 11-20 and 11-25 records name two of them, as uncommitted then).

Commands: `git log --format='%h %ad %cd %s' --date=iso-local --since='2026-11-20 00:00' -- 'docs/human-author/answers-*'` and the same with `--since='2026-11-20'`, cwd the worktree, exit 0, 2026-12-10T02:07Z (output quoted above; not captured to a file because the brief allows writing only this report).

**Evidence:** commits 7df4654d, cde633de, ead0dfff, ceb272da, c89d233a, 3422221b

---

## Claim 19: Batch answers-11-23-26: "0: a hand commit (7095f4c6) recorded all four lines before any iteration read them"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:97`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ordering on main's first-parent history; does not establish that no session outside an iteration read them (the 7095f4c6 body says the Q-366 merge ran outside one).

`docs/human-author/answers-11-23-26.txt` holds Q-332, Q-336, Q-365, Q-366. First-parent order: cde633de 14:58, 7095f4c6 16:05 "docs(questions): record answers-11-23-26 (Q-332, Q-336, Q-365, Q-366)", then the first iteration, `chore/dev-cycle-2026-11-24-0012`, merged 16:25 (`docs/working/cycles/cycle-2026-11-23.md:3`).

**Evidence:** commit 7095f4c6, `docs/working/cycles/cycle-2026-11-23.md:3`

---

## Claim 20: Batch answers-12-7-26: Q-422, Q-424, Q-430, Q-431, Q-426 acted on in iteration 2026-12-08-0012; 4 left OPEN for "13 later iterations (12-08-0735 to 12-09-1932), about 45 hours"; closed by "hand commit d6cfb215 (12-09 21:05 UTC), whose body says the cycle 'never wrote the answer lines or set the entries ANSWERED'"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:98`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the step-7 line, the iteration count, elapsed time and the commit body; does not establish that every one of the 13 iterations re-read the four answers (one sample, `cycle-2026-12-09.md:18`, does).

`docs/working/cycles/cycle-2026-12-07.md:18`: "7. collect: answers through `--check-answer`, all from `docs/human-author/answers-12-7-26.txt`: Q-424 drop (line 3, "[2]"), Q-430 keep (line 6), Q-431 keep (line 8), Q-422 done (line 1, "[3]"), Q-426 done (line 10)." Iteration headings after 0012 up to d6cfb215: 0735, 0744 (12-07 file); 0825, 0856, 0916 (12-08 file); 0910, 0940, 0942, 1805, 1837, 1845, 1920, 1932 (12-09 file), 13 in all, and 2122 follows the commit. d6cfb215 is 2026-12-09 13:05:21 -0800 (21:05 UTC); 0012 UTC on 12-08 to 21:05 UTC on 12-09 is 44 h 53 min. The body reads "but never wrote the answer lines or / set the entries ANSWERED, so they sat OPEN in questions.md". `git log -S "### Q-42x "` shows d6cfb215 removing all four headings.

**Evidence:** `docs/working/cycles/cycle-2026-12-07.md:3`, `:18`, `:61`, `:116`; `docs/working/cycles/cycle-2026-12-08.md:3`, `:48`, `:78`; `docs/working/cycles/cycle-2026-12-09.md:3-330`; commit d6cfb215

---

## Claim 21: Batch answers-12-09-26: "Q-445, Q-435, Q-437 ... | 0 | none | iteration 2026-12-09-2122: the owner started that iteration by a message naming the file, and the cycle treated that as an in-session answer and passed `--answered`"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:99`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the record's lines; does not establish the land's actual `--answered` argv, which the record states but does not show.

`docs/working/cycles/cycle-2026-12-09.md:336`: "Started in session by the owner's message naming that file." `:345`: "keep Q-445 from `docs/human-author/answers-12-09-26.txt:1`, done Q-435 from line 14, keep Q-437 from line 18". `:394`: "Q-445: [1], Q-444: [2], Q-440: done, Q-435: [3], Q-436: [1], Q-437: [1]: the owner's message in session named `docs/human-author/answers-12-09-26.txt`". The file holds those six IDs at lines 1, 3, 5, 14, 16, 18.

**Evidence:** `docs/working/cycles/cycle-2026-12-09.md:330-394`, `docs/human-author/answers-12-09-26.txt`

---

## Claim 22: "Q-426 is not counted: step 0.1's image check closed it in the same iteration (row 82's exception)."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:101-102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the close in iteration 0012; does not establish the archive move, which came one iteration later (d9e36bf5, 0735: "1 archived (Q-426)").

`docs/working/cycles/cycle-2026-12-07.md:9`: "Image check: C 59eca0ed (the release the owner installed for Q-426, answered done in `docs/human-author/answers-12-7-26.txt:10`) is on main and holds main ead0dfff's gate code (exit 0): Q-426 closed as met." `git log -G 'Q-426: met'` gives b9972558 "iteration 2026-12-08-0012, answers applied".

**Evidence:** `docs/working/cycles/cycle-2026-12-07.md:9`, commits b9972558, d9e36bf5

---

## Claim 23: "Behemoth Arsenal had the same gap twice: 16 entries (F-005) and 10 (F-006)"; F-006's quote "the dev-cycle should have been updated to accept answers from committed answers files like this"; "4 + 16 + 10 entries left open across three batches in two repos"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:104-105`, `:121-124`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and quote as the feedback file states them; does not establish them in Behemoth Arsenal's own repo (not available here).

`docs/working/feedback/behemoth-arsenal.md:46`: "the cycle left all 16 still-open entries in `questions.md` as OPEN". `:52`: "answering ten entries"; `:54`: "so all ten stayed OPEN". `:53`: "the dev-cycle should have been updated to accept answers from committed answers files like this".

**Evidence:** `docs/working/feedback/behemoth-arsenal.md:41-55`

---

## Claim 24: "It finds decision 040's `[4]` (an exemption that loosens the anti-forgery rule) and `[7]` ('closure-only: needs a `--cycle-diff` hole')."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:112-114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the decision-040 hits; the grep also hits decisions 035, 037 and 039 on unrelated words ("answer"), which the doc's "It finds" does not claim to be exhaustive about.

`docs/decisions/040-questions-doc-owner-only.md`: "- [4]: exemption loosens the anti-forgery rule; the owner still reads a mixed file." and "- [7] closure-only: needs a `--cycle-diff` hole."

Command: the doc's `grep -B 1 -A 20 "Pruned candidates" docs/decisions/*.md | rg -i "answer|closure|cycle-diff|anti-forg"`, cwd the worktree, exit 0, 2026-12-10T02:10Z (output quoted above; not captured to a file because the brief allows writing only this report).

**Evidence:** `docs/decisions/040-questions-doc-owner-only.md` (Pruned candidates)

---

## Claim 25: "`approval()` ... (`answer_word` for the option, the text after ` from ` for the source)"; reuse "as `--merge --approved` already uses it"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:136-137`, `:231-233`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how `approval()` splits `check_answer`'s line; does not establish the unwritten gate check.

`scripts/build-loop.sh:1972-1975`: `check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"`, `r="$(answer_word "$raw" "$1")"`, `[[ "$raw" == "$r" ]] || from=" (from ${raw#"$r from "})"`. `answer_word` strips `"${1%% from *}"` for keep/drop/done/unrecognized lines (`scripts/lib/dev-cycle-read.sh:1400-1402`).

**Evidence:** `scripts/build-loop.sh:1959-1980`, `scripts/lib/dev-cycle-read.sh:1397-1402`

---

## Claim 26: "`ANSWER_AWK` reads the first such line [a `Q-NNN:` line or an `**Answer…` label]"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:234-236`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the questions-file reader; does not establish the copies' labels in `build-loop.sh`, which the lib comment says must match.

`scripts/lib/dev-cycle-read.sh:1206-1223`: the `!done {` block sets `done = 1` on the first line starting `id ":"` or matching `/^\*\*answer(:|ed| \()/`, and later lines are skipped. The comment says "The answer is the first line in the entry, outside fences" (`:1147-1148`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1143-1158`, `:1184-1223`

---

## Claim 27: "Its readers are `approval()`, `rubric-check.sh`'s Q-ID closes, `approval-reask-scan.sh` and step 7. A skip there only blocks and never flips an answer."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:253-255`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which scripts call `check_answer`; does not establish each caller's full skip handling beyond the lines quoted.

The four named readers exist (`scripts/lib/rubric-check.sh:333` `out="$(check_answer "$x")"`; `scripts/approval-reask-scan.sh:297` `ans="$(check_answer "$pid")"`; `scripts/build-loop.sh:1972`; `scripts/dev-cycle.sh:236`). The list leaves out the board, which also reads every live `you:` entry through it: `scripts/lib/board-collect.sh:212` `r="$(check_answer "$id")"`, with a skip shown as `r="UNREADABLE $id (check_answer: $r)"` (`:219`), and `scripts/lib/board-answer.sh:233`, where a skip refuses the owner's write (`*) nope "${r#skip }"`, `:243`). The conclusion still holds for the board: a skip shows an alarm or refuses, and never flips an answer. The board only lists live-file entries, so an entry C archives in the same land is rarely shown. Add the board (`board-collect.sh`, `board-answer.sh`) to the reader list, since FP-207 and FP-208, which the doc cites, are about exactly these readers.

**Evidence:** `scripts/lib/board-collect.sh:196-220`, `scripts/lib/board-answer.sh:228-245`, `scripts/lib/rubric-check.sh:323-333`, `scripts/approval-reask-scan.sh:297`

---

## Claim 28: Bypass families 2, 3, 4, 6, 7 and 9 on existing code: the self-merge floor and `--cycle-diff` refuse `docs/human-author/`; "`check_answer`'s `Opened:` window (rows 12-17)"; "100644 and main-only rules"; "`QDIFF_AWK` skips every check for an `--answered` ID (`if ((id in ok) || ...) continue`)"; "`--land-cycle` pins both to M"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:218-220`, `:289-309`, `:312-315`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existing-code mechanisms each family relies on; does not establish family 9's orders or any behaviour of the unwritten `--file-answered` code.

The lib's `truthrule` sets `TRUTH_WHY="record"` for `^docs/(decisions|human-author)/` (`scripts/lib/dev-cycle-read.sh:1017`). The self-merge floor takes any `truthrule` hit (`:1094`, `if truthrule "$lp"; then FLOOR_WHY="$TRUTH_WHY"`, applied at `scripts/build-loop.sh:1687`), and the cycle rules refuse it (`:2877`, `if truthrule "$lp" && [[ "$TRUTH_WHY" != cycle ]]`). Rows 12-16 are the `Opened:` window rows and row 17 covers lines passed over by date (`scripts/lib/dev-cycle-read.sh:1354-1359`). Main-only and 100644: `isanswers` and `ls-tree ... "$MAIN_SHA"` (Claim 11). `scripts/build-loop.sh:2684`: `if ((id in ok) || o[id] == nw[id]) continue`, and `:2693` also exempts `ok` IDs from the new-entry rule. `land_cycle` refuses unless `[[ "$LAND_MAIN" == "$MAIN_SHA" ]]` (`:3049`) and runs `cycle_rules "$MAIN_SHA" merge`, its base M (`:3069`), while `--cycle-diff` judges "against BASE, git merge-base of HEAD and main's commit" (`:215`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1018`, `:1094`, `:1343-1363`; `scripts/build-loop.sh:215`, `:1687`, `:2684`, `:2693`, `:2877`, `:3044-3072`

---

## Claim 29: Internal consistency: "a unit of about 250 lines" (gate ~8+25+30+15, lib ~25, skill ~8, bats ~140); "about 13 cases"; brief criteria (1)-(5); scorecard and card

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:175`, `:185-186`, `:224-273`, `:333-360`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the doc agreeing with itself; does not establish that the estimates are realistic for the build.

Per-file sizes 8 + 25 + 30 + 15 (build-loop.sh) + 25 (lib) = 103 ("gate ~100"), plus skill ~8 and bats ~140, gives about 250, which the scorecard (`◐ ~250 lines`) and the card (`~250 lines (gate ~100, skill ~8, bats ~140)`) both state. Test cases: 1 accept, 8 refusals, and 3 to 4 `check_answer` cases (deleted or prose-edited, reflowed, session `(from `) make 12 to 13, "about 13". The brief's criteria (1)-(5) follow the Recommendation bullets in order: flag and refusals including both-lists and an existing answer line; the PATH-and-ID-keyed row; SKILL steps 7/9; bats and lint; the log row. It lists the same six paths. No left-over figures (such as ~190 or six cases) remain (paraphrased — no quote available because this is an absence across the whole file, checked by reading all 360 lines).

**Evidence:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:173-201`, `:222-273`, `:331-360`

---

## Claim 30: "`scripts/hermeticity-lint --root .` passed: '139 test file(s) checked, no unstubbed network spawns' (exit 0)."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:326-327`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint at HEAD 584e9156; does not establish hermeticity beyond the lint's triage (`scripts/confine-tests.sh` is ground truth per the project rules).

Re-run output: "hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns." The branch adds no test files, so the count is the same as at f359c453.

Command: `timeout 300 scripts/hermeticity-lint --root .`, cwd `/workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered`, exit 0, 2026-12-10T02:08:57Z.

**Evidence:** `/tmp/claude-1000/s/505321427797/scratchpad/hl-r1-afma.txt` (captured output, kept in the scratchpad because the brief allows writing only this report)

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:13-16`): FP-200 is about the board's page-writing subcommand (`board.sh html`), not "the board's answer writer (`scripts/lib/board-answer-file.sh`)". Say "FP-197 is about the board's answers-file parser and FP-200 about its page writer".
- **Claim 7** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:29`): the `--cycle-diff` header range 220-237 starts one line late and stops before the image-lag exception. The questions rules with both exceptions are `scripts/build-loop.sh:219-241`.
- **Claim 27** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:253-255`): the `check_answer` reader list leaves out the board (`scripts/lib/board-collect.sh:212`, `scripts/lib/board-answer.sh:233`), which shows a skip as UNREADABLE or refuses the write. These are the readers of FP-207 and FP-208, which the doc cites. Add them so the build's pre-mortem covers them. The "never flips an answer" conclusion holds.

### Unverifiable
(none)

## Goal-Alignment Note

- **Success criterion (restated verbatim):** "a fact-check report saved to /workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered/docs/reviews/code-fact-check-report-r1-2026-12-09-answers-file-marks-answered.md, with `Commit: 584e9156` at the top; return its Claims Requiring Attention section and Goal-Alignment Note in your final message."
- **Answered:** All six focus areas were checked. (1) Every line citation: right, except the `--cycle-diff` header range, which is slightly off (Claims 4-8). (2) Mechanisms: `--answered` bare list and the QDIFF skip, archive move as no change, `cleared()`/`image_cleared`, ANSWER_AWK's first line, rows 12-21 including 18, `--land-cycle` pinning to M, `approval()`'s split, the `docs/human-author/` refusals and board.sh's ANSWERED write are all verified (Claims 11-17, 25, 26, 28). (3) The commit list, the table, Q-426, the 13 iterations and about 45 h, and the `--since` note are verified, partly by running the commands (Claims 18-22). (4) Behemoth's 16 and 10, the F-006 quote, Q-345/Q-358 [1], log rows 62, 72 and 82, and decision 040's [4]/[7] are verified (Claims 9, 10, 23, 24). (5) Size, test count, brief, scorecard and card agree (Claim 29). (6) The lint was re-run: exit 0, 139 files (Claim 30). The brief's Status line is verified (Claim 1).
- **Out of scope:** whether candidate C is the right design; the unwritten code's behaviour, including family 9's orders; the review artifacts under `docs/reviews/`; Behemoth Arsenal's own repo (its counts were checked only against the feedback file here).
- **Escalate:** nothing. There are three wording tightenings and no Incorrect verdicts, so nothing went to the hallucination log. Claim 27's missing board readers is the one with design weight: the build brief's pre-mortem should list `board-collect.sh` and `board-answer.sh` among the readers of the new `check_answer` skip row. Captured lint output is in the scratchpad, not `docs/reviews/execution-logs/`, because the brief allowed writing only this report.
