# Code Fact-Check Report

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered`, branch `docs/answers-file-marks-answered`)
**Scope:** branch diff `f359c453..HEAD`: one new file, `docs/working/research-2026-12-09-answers-file-marks-answered.md` (289 lines). Claims were checked against the code, records and git history at f359c453. `git diff --quiet f359c453 HEAD -- skills scripts docs/working/feedback docs/decisions` exits 0, so those paths are the same at HEAD.
**Commit:** bd7871e6
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-09
**Total claims checked:** 24
**Summary:** 21 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log: read `docs/reviews/hallucination-patterns.md` first. No claim matches a logged pattern. The closest pattern class is "a specific measured value quoted from an artifact set". The doc's counts (16, 10, 13 iterations, about 45 hours, 139 test files) were each recomputed and all hold.

The doc's size estimates (~190, ~8, ~6, ~60, ~80 lines) are estimates. None is clearly impossible, so they were not verdicted.

---

## Claim 1: Line-number citations in "Sources read"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:24-34`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every line range cited at lines 24-34 against the files at f359c453. It does not cover how ranges later in the doc are used, apart from those also checked in Claims 4-6.

Most ranges land exactly. The feedback entries match: behemoth F-002 is at 16-22, F-005 at 41-47 and F-006 at 49-55, and philosophy-research F-004 is at 29-35 and F-005 at 37-43. These ranges also match:
- `cmd_archive` at `scripts/questions.sh:591-612`
- the `--answered` parse at `scripts/build-loop.sh:893`
- `approval()` and its `check_answer` call at `build-loop.sh:1959-1972`
- the refusal messages at `build-loop.sh:3028-3036`

Several ranges are off by a few lines:
- `answer_word` is `scripts/lib/dev-cycle-read.sh:1400-1402`, and its comment is 1397-1399. The doc says 1398-1401.
- `QKEYS_AWK` starts at `build-loop.sh:2605` and `QDIFF_AWK` ends at `:2694`. The doc says "2611-2700", and 2695-2700 is the `ROADMAP_AWK` comment.
- `image_cleared` is `build-loop.sh:2964-2978`. Lines 2979-2981 belong to `questions_rules`' comment.
- Step 7 starts at `skills/dev-cycle/SKILL.md:837` (`### 7. Collect`). The cited 988-1031 is step 7's answers subsection, which the doc does not say.
- In step 9, land step 3 starts at `SKILL.md:1310` and step 4 starts at `:1346` and runs to about 1354. "1310-1346" therefore cuts step 4 after its first line.

None of these offsets points at the wrong unit.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1397-1405`, `scripts/build-loop.sh:2597-2702`, `scripts/build-loop.sh:2964-2981`, `skills/dev-cycle/SKILL.md:837`, `skills/dev-cycle/SKILL.md:1310-1354`

---

## Claim 2: "`scripts/questions.sh` `cmd_archive` (591-612): it moves every entry with `Status: ANSWERED` from the live file to the archive."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:33-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `cmd_archive`'s loop over the live file's entries. It does not establish how `parse_entries` extracts the status field.

```bash
# scripts/questions.sh:595-604
while IFS=$'\t' read -r id _ _ status _ _; do
    [[ "$status" == "ANSWERED" ]] || continue
    ...
    replace_with "$ARCHIVE" archive_with_entry "$id"
    replace_with "$LIVE" live_without_entry "$id"
```

**Evidence:** `scripts/questions.sh:591-612`

---

## Claim 3: "Since Q-358 [1] (merged 3422221b), `--check-answer` also reads `Q-NNN: ANSWER` lines from `docs/human-author/answers-*` on main. A file must be mode 100644 and added on or after the entry's `Opened:` date. For an entry still OPEN it prints `OPTION Q-NNN from PATH:LINE`"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:45-48`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the merge commit, the mode and date rules, and contract row 20's output. It does not establish the skip rows (12, 14-18) that hold back a file answer from an open entry.

`git show 3422221b` is "Merge branch 'feat/answers-file-route' (build-loop approved merge)" with the trailer `Build-loop-approved: Q-358`. The archive holds `Q-358: [1]` (`docs/working/questions-archive.md:9638`).

The file rules:
- `isanswers` requires `"$2" == 100644` (`scripts/lib/dev-cycle-read.sh:244`).
- `answers_index` reads the tree at `$MAIN_SHA` (`:1286`).
- A non-100644 file goes to `ANS_BAD` (`:1309-1311`).

Contract row 20 reads `# 20 | H open, SRC set | R1 ID from SRC` (`:1362`). Rows 15-16 apply the `Opened:` window (`:1357-1358`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:244`, `scripts/lib/dev-cycle-read.sh:1280-1319`, `scripts/lib/dev-cycle-read.sh:1354-1363`, `docs/working/questions-archive.md:9636-9638`

---

## Claim 4: "Step 9 lands ... with `--cycle-diff` and then `--land-cycle`. Both refuse any change to an entry's heading, `**Needs:**` line ... or answer lines unless that ID is passed with `--answered`. The skill allows `--answered` only 'for each answer the user gave this session ... never one from repo text' (SKILL.md 1311-1312)."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:50-56`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the refusal rule, `--land-cycle` applying the same rules, and the quoted skill text. It does not establish the `--migrated` exception, which the sentence omits and which is irrelevant here.

The quote is exact. `SKILL.md:1311` reads "`--answered Q-NNN` for each answer the user gave this session that", and `:1312` reads "this iteration wrote (never one from repo text, a loop's report or a task notification;".

The gate side:
- The header says an entry "whose heading, **Needs:** or answer lines ... differ in the index ... Except IDs given with --answered" (`scripts/build-loop.sh:223-227`).
- `--land-cycle` "is judged against main by --cycle-diff's rules with these --answered and --migrated IDs" (`:313-315`).
- `QDIFF_AWK`'s `if ((id in ok) || o[id] == nw[id]) continue` (`:2684`) enforces it, and so does the "not in --answered" refusal (`:3032`).

**Evidence:** `skills/dev-cycle/SKILL.md:1310-1346`, `scripts/build-loop.sh:212-237`, `scripts/build-loop.sh:306-320`, `scripts/build-loop.sh:2684`, `scripts/build-loop.sh:3032-3033`

---

## Claim 5: "`--answered` is a bare list of IDs (build-loop.sh 893). The gate cannot tell whether an answer came from the session ... The one exception the gate checks for itself is row 82's image-lag close (`cleared()` plus `image_cleared`). It accepts exactly one change shape (Status OPEN to ANSWERED plus one fixed line), and only after re-checking that line's facts in the repository."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:57-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parse, the IDs' only use (the `ok` set in `QDIFF_AWK`), and `cleared()` with `image_cleared`. It does not cover the `--migrated` path, which changes no answer or Status line.

`--answered` takes only the ID:

```bash
# scripts/build-loop.sh:893
elif [[ "$1" == --answered && $# -ge 2 && "$2" =~ ^Q-[0123456789]+$ ]]; then ANSWERED+=("$2")
```

The IDs reach the comparison only as `-v ids="${ANSWERED[*]}"` (`:3027`), which builds `ok[]` (`:2677`). No source information exists there.

`cleared()` requires all of the following (`:2652-2676`):
- `c != 1` rejects anything but exactly one Status OPEN field.
- The slug must be `image-lag` or `image-off-main-…` (`:2665`).
- The new side must equal the old with OPEN→ANSWERED plus exactly one `met — image C holds the gate code of main M` line: `return met == 1 && r == e`.

`image_cleared` then checks `cat-file -e` on C and M and diffs `GATE_CODE` paths (`:2967-2977`).

**Evidence:** `scripts/build-loop.sh:893`, `scripts/build-loop.sh:2652-2690`, `scripts/build-loop.sh:2964-2978`, `scripts/build-loop.sh:3027-3030`

---

## Claim 6: "`QDIFF_AWK` compares an entry's key lines without the file name (2619-2620), so moving an entry to the archive counts as no change."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:63-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comparison key, which lacks the file, for entries keyed by `o[]` and `nw[]`. It does not establish that `questions.sh archive` writes byte-identical key lines; it does, because `archive_with_entry` copies the entry's text.

The comment at `scripts/build-loop.sh:2619-2620` says the key lines are compared "in file order ... and without F, so an archive move is no change".

The code stores `o[id] = o[id] "\n" k l; of[id] = $2` and `nw[id] = nw[id] "\n" k l; nf[id] = $2` (`:2679-2680`). The file goes only into `of`/`nf`, which the code uses only to name the refusal. The `o[id] == nw[id]` test (`:2684`) never sees the file name.

**Evidence:** `scripts/build-loop.sh:2616-2620`, `scripts/build-loop.sh:2678-2684`

---

## Claim 7: "`check_answer` reads an ANSWERED entry whose answer agrees with every file line as that answer (contract row 21). An entry closed with a different option than its file line becomes a `skip` naming both (row 19). So if the recorded line and the file ever disagree, the next read shows it, loudly." (Also bypass family 5: "The file changed after the close: the next read is a row-19 `skip`, loud.")

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:66-69`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:251`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows 19 and 21 as the contract table states them. It does not establish behavior under the table rows themselves, which were not run.

Rows 19 and 21 say what the doc says:

```
# scripts/lib/dev-cycle-read.sh:1361,1363
# 19 | H answered, R1 keep, drop or done and not H | skip ID: its entry in W reads H but SRC reads R1 | t5 t7
# 21 | otherwise: H with every file line agreeing, or R1 unrecognized against a recorded H | H ID | t1 t2 t3 t4 t7
```

"Ever disagree ... loudly" holds only when the file's line still reads keep, drop or done. Row 21's second clause, "R1 unrecognized against a recorded H", returns H without a skip. So a file line later changed to prose or to `[4]` (unrecognized) reads silently as the recorded answer. A deleted line or file also leaves no file line for row 19 to compare.

Precise version: a file line that now reads a different keep, drop or done option becomes a row-19 skip. A change to prose, or a deletion, is silent.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1339-1363`, `scripts/lib/dev-cycle-read.sh:1386-1396`

---

## Claim 8: "The host tool `board.sh answer` (and `answer-file`, which reads the board's own listing format, not `Q-NNN: [N]` files) already writes an owner answer with `Status: ANSWERED` to main as an answers-class commit, run by the owner."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:70-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the Status rewrite, the commit to `refs/heads/$MAIN`, and the answer-file format. It does not establish that `--main-log` classes every such commit as `answers`. Medium confidence because `ANSWERS_AWK`'s classification was not traced line by line.

The Status rewrite and the commit to main:
- `sub(/ · \*\*Status:\*\* OPEN$/, " · **Status:** ANSWERED")` (`scripts/lib/board-answer.sh:160`).
- `git commit-tree ... -p "$MAIN_SHA"` then `git update-ref ... "refs/heads/$MAIN"` (`:276-284`).
- The commit message is "docs(questions): answer %s from the board ... written on the host by board.sh answer" (`:275`).

The answer-file format: "an entry line `Q-NNN  ROUTE  SLUG: TEXT` answers Q-NNN" under `== PATH` headers (`scripts/lib/board-answer-file.sh:19-21`). Every answered line "goes through lib/board-answer.sh's run_answer" (`:10`).

`build-loop.sh:2568-2573` sets `CLASS=answers` via `ANSWERS_AWK` (paraphrased — no quote available because the exact match on the board's commit shape was not traced).

**Evidence:** `scripts/lib/board-answer.sh:152-168`, `scripts/lib/board-answer.sh:275-284`, `scripts/lib/board-answer-file.sh:1-28`, `scripts/build-loop.sh:2560-2573`

---

## Claim 9: "Committed answers files since 2026-11-20: cde633de (11-23), ead0dfff (12-7), ceb272da (12-09), and c89d233a (12-07, six older files committed late; no step-7 line reads an answer from them)."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:86-88`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list of answers-file commits on f359c453's history and c89d233a's contents. It does not establish whether the omitted commit's entries were ever acted on from the file.

The four listed commits are real, with the dates given. c89d233a adds six `answers-*` files plus one `feedback-10-20-26.txt`. No cycle record's `7.` line cites them: `rg 'human-author/answers' docs/working/cycles/` shows only `other` mentions.

The list is incomplete. Commit **7df4654d** (2026-11-20 14:42 -0800, "answers", `docs/human-author/answers-11-20-26.txt`, Q-255, Q-302, Q-327) is also on this history since 2026-11-20. The doc's own command misses it because git's approxidate treats `--since=2026-11-20` as that date at the current time of day.

Executed at 2026-12-10T01:51Z (2026-12-09 17:51 PST), cwd the worktree:
- `git log --format='%h %ad' --date=short --since=2026-11-20 f359c453 -- 'docs/human-author/answers-*'` printed ceb272da, ead0dfff, c89d233a and cde633de (exit 0).
- The same command with `--since='2026-11-20 00:00'` also printed `7df4654d 2026-11-20` (exit 0).

The omission does not change the doc's count. 7df4654d predates the file-reading route: Q-358's merge 3422221b is at 23:49 the same day. `docs/working/cycles/cycle-2026-11-20.md:661,678` lists it as an `other` commit.

Precise version: add 7df4654d, noting that it predates the route, and use `--since='2026-11-20 00:00'`.

**Evidence:** `docs/working/cycles/cycle-2026-11-20.md:661`, `docs/working/cycles/cycle-2026-11-20.md:678`; commands and output quoted above (output also in `/tmp/claude-1000/s/505321427797/scratchpad/`; not written to the repo, because this task allows writing only the report)

---

## Claim 10: answers-11-23-26 row: "a hand commit (7095f4c6) recorded all four lines before any iteration read them"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:92`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit order and the four IDs. It does not establish what an iteration would have done.

cde633de, which adds the file, is dated 2026-11-23 14:58 -0800 (22:58 UTC). 7095f4c6 is "docs(questions): record answers-11-23-26 (Q-332, Q-336, Q-365, Q-366)" at 16:05 -0800 (00:05 UTC 11-24). The next iteration heading is `## Iteration 2026-11-24-0012` (`docs/working/cycles/cycle-2026-11-23.md:3`), after the record. The file has four `Q-NNN:` lines: Q-332, Q-336, Q-365 and Q-366.

**Evidence:** `docs/human-author/answers-11-23-26.txt`, `docs/working/cycles/cycle-2026-11-23.md:3`, commits cde633de and 7095f4c6

---

## Claim 11: answers-12-7-26 row: Q-422, Q-424, Q-430, Q-431 and Q-426 acted on in iteration 2026-12-08-0012; four left OPEN for "13 later iterations (12-08-0735 to 12-09-1932), about 45 hours", closed by hand commit d6cfb215 (12-09 21:05 UTC), whose body says the cycle "never wrote the answer lines or set the entries ANSWERED"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:93`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:97`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the acting iteration, the iteration count, the time span and the closing commit. It does not establish that every iteration in between re-read the entries; 12-09-0910's `7.` line shows at least one did.

The acting iteration: `docs/working/cycles/cycle-2026-12-07.md:3` is `## Iteration 2026-12-08-0012`. Its `7.` line (`:18`) reads "answers through `--check-answer`, all from `docs/human-author/answers-12-7-26.txt`: Q-424 drop (line 3, "[2]"), Q-430 keep (line 6), Q-431 keep (line 8), Q-422 done (line 1, "[3]"), Q-426 done (line 10)".

The later iterations, from the headings:
- cycle-2026-12-07.md: 0735, 0744
- cycle-2026-12-08.md: 0825, 0856, 0916
- cycle-2026-12-09.md: 0910, 0940, 0942, 1805, 1837, 1845, 1920, 1932

That is 2 + 3 + 8 = 13.

The closing commit: `git log --first-parent -S "### Q-NNN "` gives d6cfb215 for all four IDs, dated 2026-12-09 13:05:21 -0800 (21:05 UTC). Its body says "never wrote the answer lines or set the entries ANSWERED".

The time span: iteration names are UTC (0012 on 12-08 sits in the 12-07 record, matching ead0dfff at 16:12 PST). 12-08 00:12 UTC to 12-09 21:05 UTC is 44.9 hours.

**Evidence:** `docs/working/cycles/cycle-2026-12-07.md:3`, `docs/working/cycles/cycle-2026-12-07.md:18`, `docs/working/cycles/cycle-2026-12-07.md:61`, `docs/working/cycles/cycle-2026-12-07.md:116`, `docs/working/cycles/cycle-2026-12-08.md:3`, `docs/working/cycles/cycle-2026-12-09.md:3-296`, commit d6cfb215

---

## Claim 12: answers-12-09-26 row: the cycle acted on Q-445, Q-435, Q-437 (plus Q-444, Q-440, Q-436 in the same file); iteration 2026-12-09-2122 was started by the owner's message naming the file and passed `--answered`

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:94`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that iteration's `0.`, `7.` and `9.` lines and its `### Answers committed` section. It does not establish what the owner's message said beyond what the record quotes.

`docs/working/cycles/cycle-2026-12-09.md:336` reads "Started in session by the owner's message naming that file". Line `:345` reads "keep Q-445 from `docs/human-author/answers-12-09-26.txt:1`, done Q-435 from line 14, keep Q-437 from line 18". The `9.` line reads "with `--answered` Q-445, Q-444, Q-440, Q-435, Q-436, Q-437". Answers committed (`:394`) lists all six.

**Evidence:** `docs/working/cycles/cycle-2026-12-09.md:330-412`

---

## Claim 13: "Q-426 is not counted: step 0.1's image check closed it in the same iteration (row 82's exception)."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:96-97`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the close, meaning the Status and `met` line. It does not cover the archive move, which came one iteration later.

Iteration 0012's `0.` line (`docs/working/cycles/cycle-2026-12-07.md:9`) ends "Q-426 closed as met". `git log -G 'Q-426: met'` gives e9e38cce "Merge branch 'chore/dev-cycle-2026-12-08-0012'". The archive move (3350706f, iteration 0735, "`questions.sh archive`: 1 archived (Q-426)") came next. "Closed" is accurate.

**Evidence:** `docs/working/cycles/cycle-2026-12-07.md:9`, `docs/working/cycles/cycle-2026-12-07.md:68`, commits e9e38cce and 3350706f

---

## Claim 14: "Behemoth Arsenal had the same gap twice: 16 entries (F-005) and 10 (F-006)" and the F-006 quote "the dev-cycle should have been updated to accept answers from committed answers files like this"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:99-100`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:116-117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two counts and the quote. It does not verify the behemoth repo's own history.

`docs/working/feedback/behemoth-arsenal.md:46` reads "the cycle left all 16 still-open entries in `questions.md` as OPEN". Line `:54` reads "all ten stayed OPEN through six more iterations". Line `:53` holds the quote verbatim.

**Evidence:** `docs/working/feedback/behemoth-arsenal.md:41-55`

---

## Claim 15: Decision log rows 72 (D8 = an answer that unblocks work is read from main's commit; D6) and 82 (the image-lag close)

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:37-40`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:152`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rows' text. It does not establish "the one existing exception" beyond row 82 itself; `--answered` session answers are user-given, not cycle-originated, so they do not contradict it.

Row 72 (`docs/decisions/log.md:95`) includes "D8: answers that unblock work are read from main's commit" and "D6: ... so a gate change runs only after a release". Row 82 (`:105`) reads "the cycle closes an open `image-lag` or `image-off-main-C12` entry (Status ANSWERED and one `Q-NNN: met — image C holds the gate code of main M` line)".

**Evidence:** `docs/decisions/log.md:95`, `docs/decisions/log.md:105`

---

## Claim 16: Decision 040's pruned `[4]` ("an exemption that loosens the anti-forgery rule") and `[7]` ("closure-only: needs a `--cycle-diff` hole")

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:107-112`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted pruned entries. It does not cover the doc's own reading of what those candidates allowed.

`docs/decisions/040-questions-doc-owner-only.md` reads "[4]: exemption loosens the anti-forgery rule; the owner still reads a mixed file." and "[7] closure-only: needs a `--cycle-diff` hole."

**Evidence:** `docs/decisions/040-questions-doc-owner-only.md` ("Pruned candidates and why")

---

## Claim 17: H1-H4 and S3, S4, S5, S8, S10 as glossed

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:145-146`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:157-159`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each gloss matches its constraint line. It does not establish the ✓/~ scoring in the table.

The glosses match the constraint lines:
- H1 "runs from a copy that change cannot edit" (`docs/constraints.md:3`)
- H2 "fails closed and loudly" (`:6`)
- H3 "verifiable inside the sandbox with hermetic tests" (`:9`)
- H4 "An LLM judgment is a detector, never an enforcement primitive" (`:12`)
- S3 reuse (`:17`)
- S4 "tested scripts rather than prose" (`:18`)
- S5 motive (`:19`)
- S8 small units (`:22`)
- S10 "Spend the user's attention last" (`:23`)

**Evidence:** `docs/constraints.md:3-23`

---

## Claim 18: Candidate C: "`check_answer` is reused as `--merge --approved` already uses it"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:130-132`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the approval path calls `check_answer` and `answer_word` in its own shell. It does not establish that the proposed reuse would work unchanged under `--cycle-diff`.

`approval()` runs `check_answer "$1" > "$GATE_TMP/answer"` and then `r="$(answer_word "$raw" "$1")"` (`scripts/build-loop.sh:1972-1973`). It is called as `elif [[ "$AUTH" == approved ]] && ! approval "$APPROVED"` (`:3141`).

**Evidence:** `scripts/build-loop.sh:1959-1975`, `scripts/build-loop.sh:3141`

---

## Claim 19: "A land that adds an answers file is already refused (`docs/human-author/` is a truth path in `--cycle-diff`)" / bypass family 3 "`--cycle-diff` refuses `docs/human-author/` paths"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:213-215`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:247-248`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cycle rules' path loop for a lower-cased path under `docs/human-author/`. It does not establish the re-check "reads main", which is a property of the proposed design.

`truthrule` sets `TRUTH_WHY="record"` for `^docs/(decisions|human-author)/` (`scripts/lib/dev-cycle-read.sh:1017`). The cycle rules then refuse it with `if truthrule "$lp" && [[ "$TRUTH_WHY" != cycle ]]; then ... echo "refuse $p: $w; an in-cycle fix never edits it"` (`scripts/build-loop.sh:2877-2879`). The header lists `docs/human-author/` (`:287`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `scripts/build-loop.sh:2872-2887`, `scripts/build-loop.sh:280-289`

---

## Claim 20: "A build loop: the self-merge floor refuses `docs/human-author/`"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:245`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the self-merge path through `srules` and `floor`. It does not cover the review-policy route, where the owner's review is the stated control.

`nrules` alone does not deny the `record` class: its `case` denies only `cycle|settings` and `user` (`scripts/build-loop.sh:1624-1628`). The S rules do, through `srules`: `if [[ -z "$5" ]] && floor "$2" "$1" "$4" "$3"; then DENY="$(floor_why "$FLOOR_WHY")"` (`:1687`). `floor` sets `FLOOR_WHY="$TRUTH_WHY"` when `truthrule` matches (`scripts/lib/dev-cycle-read.sh:1094`), and `floor_why record` gives "a record later runs read as truth" (`:1117`).

**Evidence:** `scripts/build-loop.sh:1609-1634`, `scripts/build-loop.sh:1684-1697`, `scripts/lib/dev-cycle-read.sh:1090-1125`

---

## Claim 21: "An old file whose Q-NNN now names another question: handled by `check_answer`'s `Opened:` window (rows 12-17)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:249-250`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that rows 12-17 are the `Opened:`-date and window rows. It does not establish the stated known limit that a wrong but real `Opened:` day is not caught.

Rows 12-16 cover a missing `Opened:` date and the window around it. Row 17 covers lines "passed over" for predating O: "a file line (D and C before O: passed over, never read) whose R is not R1" (`scripts/lib/dev-cycle-read.sh:1359`). The rationale reads "an old file's Q-NNN may name another question (the ID-collision history), so a file read for an entry dates on or after its Opened:" (`:1386-1387`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1354-1359`, `scripts/lib/dev-cycle-read.sh:1386-1392`

---

## Claim 22: "A symlink, executable or non-regular answers file, or one on a branch: not read (`check_answer`'s 100644 and main-only rules)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:252-253`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that such files are never read as answers. It does not cover what they cause instead: they are listed in `ANS_BAD`, which makes rows 14-15 print a skip, a louder outcome than "not read".

A non-100644 entry is never read. The code is `if ! isanswers "$p" "${e%% *}"; then ... "is an executable file on the default branch (only mode 100644 is read)"; ... ANS_BAD+=...; continue` (`scripts/lib/dev-cycle-read.sh:1309-1311`). Only the tree at `$MAIN_SHA` is listed (`:1286`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1280-1319`, `scripts/lib/dev-cycle-read.sh:1356-1357`

---

## Claim 23: "a unit of about 190 lines, under the roughly 400-line cap, log row 62" and Q-345 [1], Q-358 [1] as the owner's chosen route

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:143`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:219`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the log row and the two archived answers. It does not verify the 190-line estimate, which is an estimate.

Row 62 reads "Every review unit has a hard size cap of ~400 changed code lines" (`docs/decisions/log.md:85`). The archive holds `Q-345: [1]` under `### Q-345 · answers-file-counts-as-answer` (`docs/working/questions-archive.md:9197-9199`) and `Q-358: [1]` (`:9638`).

**Evidence:** `docs/decisions/log.md:85`, `docs/working/questions-archive.md:9197-9199`, `docs/working/questions-archive.md:9636-9638`

---

## Claim 24: "`scripts/hermeticity-lint --root .` passed: '139 test file(s) checked, no unstubbed network spawns' (exit 0)."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:265-266`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint's result on this worktree at HEAD bd7871e6. It does not establish hermeticity under `scripts/confine-tests.sh`, the stated ground truth.

Command: `timeout 120 scripts/hermeticity-lint --root .`, cwd `/workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered`, run at 2026-12-10T01:52:02Z, exit 0. Output: "hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns." The process finished on its own, so none was left running.

**Evidence:** `/tmp/claude-1000/s/505321427797/scratchpad/hlint.txt` (captured output; kept in the session scratchpad because this task allows writing only the report)

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:24-34`): several ranges are off by a few lines. The corrections are `answer_word` 1400-1402, the AWK pair 2605-2694, `image_cleared` 2964-2978, step 9's land steps 3-4 at 1310-1354, and a note that 988-1031 is step 7's answers subsection (step 7 starts at 837).
- **Claim 7** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:66-69`, `:251`): row 19 is loud only when the file line still reads keep, drop or done. A file line changed to prose or `[4]`, or a deleted line, reads silently as the recorded answer (row 21). Bypass family 5 should say so.
- **Claim 9** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:86-88`): the list omits 7df4654d (2026-11-20, `answers-11-20-26.txt`). git's `--since=2026-11-20` uses the current time of day. The count is unaffected because the commit predates the read route (3422221b).

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): "a fact-check report saved to /workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered/docs/reviews/code-fact-check-report-2026-12-09-answers-file-marks-answered.md, per the code-fact-check skill, header including `**Commit:** <HEAD short sha>` and `**Replication:** k=1 (loop pass, decision 031)`; also return the full report text in your final message."
- Answered:
  - Every priority claim (1-7) was checked against code, records or git history.
  - The line citations hold, with minor offsets.
  - The `--answered` bare-list and `QDIFF_AWK` no-file-name claims are verified.
  - Contract rows 12-17, 19 and 21 hold, with the row-19 "loud" overstatement.
  - The count table holds: 4 entries, 13 iterations, about 45 hours, d6cfb215 at 21:05 UTC. It omits one pre-route commit.
  - The truth-path and floor refusals, `check_answer` in `--approved`, the board writers, rows 72 and 82, and decision 040's [4] and [7] are verified.
  - The Behemoth counts (16 and 10) and the F-006 quote are verified.
- Out of scope:
  - Whether candidate C is the right design.
  - The ✓/~ scores in the hard-constraint table and the radar ranking.
  - The size estimates, none of them impossible.
  - The behemoth repo's own history.
  - The hallucination log: there are no Incorrect fabrications, so it was not updated.
- Escalate: nothing blocking. The doc's conclusions stand. The one finding that bears on the proposed design is Claim 7: under candidate C, a file line later edited to prose would go silent rather than skip. It belongs in the build brief's pre-mortem (bypass family 5).
