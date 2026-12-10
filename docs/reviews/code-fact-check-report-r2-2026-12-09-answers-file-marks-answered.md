Commit: 584e9156

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered (branch docs/answers-file-marks-answered)
**Scope:** f359c453..584e9156: `docs/working/research-2026-12-09-answers-file-marks-answered.md` and the Status line of `docs/working/briefs/2026-12-09-answers-file-marks-answered.md` (the earlier docs/reviews/ files are context only). `scripts/` and `skills/` were confirmed unchanged on the branch (`git diff --quiet f359c453 584e9156 -- scripts skills`), so every code citation was read at HEAD.
**Checked:** 2026-12-09 (final confirming pass, replicate of k=3)
**Total claims checked:** 18
**Summary:** 16 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No `docs/reviews/hallucination-patterns.md` match: none of the claims names a symbol that does not exist. Execution logs are in the session scratchpad (the brief said to write only this report): `/tmp/claude-1000/s/505321427797/scratchpad/fc-r2-answers/`.

---

## Claim 1: Brief's Status line set to done

**Location:** `docs/working/briefs/2026-12-09-answers-file-marks-answered.md:3`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-line diff to the brief on the branch; does not establish anything about the brief's other fields (none changed).

`git diff f359c453..584e9156` on the brief shows only `-Status: open` / `+Status: done` at `docs/working/briefs/2026-12-09-answers-file-marks-answered.md:3`, which the brief's own last criterion asks for ("change this brief's status line from open to done").

**Evidence:** `docs/working/briefs/2026-12-09-answers-file-marks-answered.md:3`, `docs/working/briefs/2026-12-09-answers-file-marks-answered.md:24`

---

## Claim 2: Failure-pattern grep finds FP-197, FP-200, FP-207, FP-208, with the stated lessons

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:9-20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the grep's ID set and each entry's symptom matching the doc's one-line summary; does not establish the referenced research docs' contents.

Running the doc's grep yields exactly `FP-197 FP-200 FP-207 FP-208`. `docs/failure-patterns.md:339` FP-197: "a-typed-answer-with-no-colon-was-dropped-with-nothing-printed ... cause:fail-open"; `:342` FP-200: "one-wrong-subcommand-word-turned-the-owners-answers-file-into-a-page"; `:349` FP-207: "one-entrys-answer-check-skip ... ended-the-boards-listing-of-the-whole-project"; `:350` FP-208: "board-answer-classified-the-answers-file-from-suffix-with-its-own-glob-beside-the-libs-answer_word".

**Evidence:** `docs/failure-patterns.md:339`, `docs/failure-patterns.md:342`, `docs/failure-patterns.md:349-350`

---

## Claim 3: Feedback-entry line ranges (behemoth F-002 16-22, F-005 41-47, F-006 49-55; philosophy F-004 29-35, F-005 37-43)

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:24-25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each heading's start line and that the range ends before the next heading; does not establish content beyond the quoted parts checked in Claim 13.

Headings: `docs/working/feedback/behemoth-arsenal.md:16` "### F-002", `:24` F-003, `:41` "### F-005", `:49` "### F-006" (file is 55 lines); `docs/working/feedback/philosophy-research.md:29` "### F-004", `:37` "### F-005", `:45` F-006. Each cited range ends at the line before the next heading's blank line.

**Evidence:** `docs/working/feedback/behemoth-arsenal.md:16-55`, `docs/working/feedback/philosophy-research.md:29-45`

---

## Claim 4: SKILL.md citations (step 7 at 837, answers part 988-1031; step 9 land steps 3-4 at 1310-1354; the in-session quote at 1311-1312)

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:26`, `:53-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading positions, the ranges' contents and the quoted phrase; does not establish behavior beyond what Claims 6-7 check.

`skills/dev-cycle/SKILL.md:837` is `### 7. Collect`. The answers part runs from `:990` ("Then answers, only through `--check-answer`") through the `Applied:` rule ending `:1031` (the range starts two lines early, at the end of the `Asked:` paragraph). `:1310` is land step 3 ("3. Read M, the default branch's commit"), `:1346` step 4 (`--land-cycle --main M`), ending `:1354`. `:1311-1312`: "`--answered Q-NNN` for each answer the user gave this session that / this iteration wrote (never one from repo text, a loop's report or a task notification;" — the doc's ellipsis quote is faithful.

**Evidence:** `skills/dev-cycle/SKILL.md:837`, `skills/dev-cycle/SKILL.md:988-1031`, `skills/dev-cycle/SKILL.md:1310-1354`

---

## Claim 5: build-loop.sh header citations: "`--cycle-diff`'s header (220-237), `--land-cycle`'s (305-320) ... the refusal messages (3028-3036)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:29-32`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the cited text sits; does not establish anything about the rules themselves (Claims 6-10).

The ranges point at the right text but are slices or off by one. `--cycle-diff`'s header runs `scripts/build-loop.sh:212-305`; 220-237 is its questions-entry/`--answered` rule (quoted: `:227` "Except IDs given with --answered (answers the user gave the"), while the image-lag exception continues to `:241` and the truth-path list including `docs/human-author/` is at `:283-289`. `--land-cycle`'s header starts at `:306` ("#   --land-cycle  lands the orchestrator's chore branch"), not 305 (which is the last line of `--cycle-diff`'s), and continues past 320. The refusal messages are at `:3028` and `:3032-3033` (`"refuse docs/working/$f: $i's heading, Needs or answer lines changed or are gone, and $i is not in --answered"`); 3035-3036 are the new-entry listing. Precise version: "--cycle-diff's header (212-305; its answer rule 220-241), --land-cycle's (306-325), the refusal messages (3028-3033)".

**Evidence:** `scripts/build-loop.sh:212-241`, `scripts/build-loop.sh:283-289`, `scripts/build-loop.sh:305-322`, `scripts/build-loop.sh:3027-3036`

---

## Claim 6: "`--answered` is a bare list of IDs (build-loop.sh 893)"; "in session only" is skill text, not code

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:57-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers argument parsing and how the IDs reach QDIFF_AWK; does not establish other skill-side controls on when the cycle passes the flag.

`scripts/build-loop.sh:893`: `elif [[ "$1" == --answered && $# -ge 2 && "$2" =~ ^Q-[0123456789]+$ ]]; then ANSWERED+=("$2")`. The list reaches the gate only as `-v ids="${ANSWERED[*]}"` (`:3027`) and `ok[x[i]] = 1` (`:2677`); nothing records or checks the answer's source (paraphrased — no quote available because the claim covers absence of code: no other use of `ANSWERED` in the questions rules).

**Evidence:** `scripts/build-loop.sh:889-899`, `scripts/build-loop.sh:2677`, `scripts/build-loop.sh:3027`

---

## Claim 7: QDIFF_AWK skips every check for an `--answered` ID (`if ((id in ok) || ...) continue`)

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:305-307`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both END loops of QDIFF_AWK (changed/gone entries and new answered entries); does not establish the rest of cycle_rules (path, truth-file rules), which still apply.

`scripts/build-loop.sh:2684`: `if ((id in ok) || o[id] == nw[id]) continue` — before the `mk`, `cleared()` and `gone` branches; and `:2693`: `for (id in nw) if (!(id in o) && !(id in ok) && an[id]) print id " " nf[id] " new"`. An `ok` ID is never printed, so it never refuses.

**Evidence:** `scripts/build-loop.sh:2682-2694`

---

## Claim 8: QKEYS_AWK/QDIFF_AWK at 2605-2694; "compares an entry's key lines without the file name (2619-2620), so moving an entry to the archive counts as no change"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:31`, `:63-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the key-line comparison for an entry moved between questions.md and the archive with key lines unchanged; does not establish the separate `questions.sh` run or a move whose key lines also change.

`QKEYS_AWK=` opens at `scripts/build-loop.sh:2605`, QDIFF_AWK closes at `:2694`. `:2619-2620`: "and without F, so an archive move is no change". Code: `:2678` strips the first three tab fields (`sub(/^[^\t]*\t[^\t]*\t[^\t]*\t/, "", l)`), and `:2679-2680` store `o[id] = o[id] "\n" k l` / `nw[id] = nw[id] "\n" k l` — F goes to `of`/`nf` only, so `o[id] == nw[id]` holds across files (`:2684`).

**Evidence:** `scripts/build-loop.sh:2605-2694`

---

## Claim 9: The image-lag `cleared()` exception accepts exactly one change shape and `image_cleared` (2964-2978) re-checks the line's facts in the repository

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:59-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers cleared() (slug, one Status OPEN→ANSWERED, exactly one met line, all else equal) and image_cleared's commit and GATE_CODE checks; does not establish that step 0.1 writes the line correctly.

`scripts/build-loop.sh:2665`: `if (c != 1 || !(slug == "image-lag" || (length(slug) == 27 && slug ~ /^image-off-main-[0123456789abcdef]+$/))) return 0`; `:2675`: `return met == 1 && r == e`. `:3030`: `if [[ "$k" == clear ]]; then image_cleared "$i" "$f" "$c" "$m" || bad=1; continue; fi`. `image_cleared` (`:2967-2978`) refuses unless both are commits (`cat-file -e "$3^{commit}"`) and `[[ ! "$p" =~ $GATE_CODE ]]` holds for every path differing between them.

**Evidence:** `scripts/build-loop.sh:2652-2676`, `scripts/build-loop.sh:2964-2978`, `scripts/build-loop.sh:3029-3030`

---

## Claim 10: `--merge --approved`'s call to `check_answer` (1960-1972); `approval()` builds its compare via `answer_word` and the text after " from "

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:30`, `:231-233`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers approval() whole (1967-1986); does not establish the other callers' parsing (see Claim 16).

`scripts/build-loop.sh:1972`: `check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"`; `:1973`: `r="$(answer_word "$raw" "$1")"`; `:1975`: `[[ "$raw" == "$r" ]] || from=" (from ${raw#"$r from "})"`. The comment block starts at `:1959`, so 1960-1972 covers it.

**Evidence:** `scripts/build-loop.sh:1959-1986`

---

## Claim 11: dev-cycle-read.sh citations: contract table and notes (1330-1404), `answer_word` (1400-1402), `check_answer` (1405 on)

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:27-28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line positions; contract semantics are Claim 12.

`scripts/lib/dev-cycle-read.sh:1343-1363` hold rows 1-21 inside the comment block 1320-1396; `:1400-1402` is `answer_word() { case "$1" in "keep $2 from "*|... printf '%s\n' "${1%% from *}" ;; ... }`; `:1405` is `check_answer() {`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1320-1405`

---

## Claim 12: check_answer contract rows behave as stated: row 21 reads an ANSWERED entry agreeing with every file line as its answer; row 19 skips on a different option; row 18 skips on a bare line whose next line names another option; same-line prose, `[4]` or a deleted line is silent (row 21); rows 12-17 are the `Opened:` window

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:66-72`, `:293-299`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers check_answer 1405-1471 and OPTION_AWK/ANSWERS_FILE_AWK for an entry with one file line; does not establish multi-file-line orderings beyond row 17 (a disagreeing second line is also a skip, `:1461`).

Row 18 code `scripts/lib/dev-cycle-read.sh:1463`: `if [[ "$hit" =~ ^(keep|drop|done)$ && "$res" == unrecognized && -n "$t" && "$t" != unrecognized && "$t" != "$hit" ]]`; HINT is set only for a bare line (`:1248` `pend = (r ~ /^[ \t]*$/) ? nrows : 0`). Row 19 `:1468`: `if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]` — an `unrecognized` file line (prose, or `[4]`, which OPTION_AWK `:1170-1177` reads as unrecognized) is exempt, and a deleted line leaves `src` empty, so `:1470` prints `$hit $a` (row 21). Window: `:1454-1458` pass over or skip lines in files dated before `Opened:`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1167-1181`, `scripts/lib/dev-cycle-read.sh:1241-1256`, `scripts/lib/dev-cycle-read.sh:1354-1363`, `scripts/lib/dev-cycle-read.sh:1405-1471`

---

## Claim 13: "`ANSWER_AWK` reads the first such line" (a `Q-NNN:` line or an `**Answer…` label)

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:235-238`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ANSWER_AWK's body rule; does not establish that QKEYS_AWK's label regex ("any ID") is identical to ANSWER_AWK's own-ID rule — QKEYS matches `Q-[0-9]+:` for any ID.

`scripts/lib/dev-cycle-read.sh:1206-1219`: under `!done`, `if (index(line, id ":") == 1) { result = option(...); done = 1; next }`, else a `**answer(:|ed| \()` label sets `result = option(rest); done = 1`. After `done` no later line is read.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1184-1227`

---

## Claim 14: `--land-cycle` pins base and the answer read to M; `--cycle-diff`'s base is the merge-base while it reads the current main

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:218`, `:313-315`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers land_cycle's opening checks and its cycle_rules base; does not trace how check_answer is (not yet) called from the questions rules, which is unwritten code.

`scripts/build-loop.sh:3049`: `[[ "$LAND_MAIN" == "$MAIN_SHA" ]] || { echo "refuse HEAD: the default branch is at $MAIN_SHA, not --main's $LAND_MAIN; ..."; return 1; }`, then `:3069`: `cycle_rules "$MAIN_SHA" merge`. `--cycle-diff`: `:215` "the index against BASE, git merge-base of HEAD and main's commit". check_answer reads `MAIN_SHA` (`scripts/lib/dev-cycle-read.sh:1418`), the current main.

**Evidence:** `scripts/build-loop.sh:212-216`, `scripts/build-loop.sh:3044-3069`, `scripts/lib/dev-cycle-read.sh:1418`

---

## Claim 15: `--cycle-diff` and the self-merge floor refuse `docs/human-author/`; `questions.sh archive` (591-612) moves every ANSWERED entry; `board.sh answer` writes `Status: ANSWERED`

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:33-34`, `:73-75`, `:219-220`, `:289-292`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers truthrule's record class, the floor's call to it, cmd_archive, and board-answer.sh's writer; does not establish that `board.sh answer` lands as an answers-class commit (not traced).

`scripts/lib/dev-cycle-read.sh:1017`: `elif [[ "$1" =~ ^docs/(decisions|human-author)/ ...` → `TRUTH_WHY="record"`; the floor calls it at `:1094` (`if truthrule "$lp"; then FLOOR_WHY="$TRUTH_WHY"`); `--cycle-diff`'s header lists `docs/human-author/` at `scripts/build-loop.sh:287`. `scripts/questions.sh:595-596`: `while IFS=$'\t' read -r id _ _ status _ _; do [[ "$status" == "ANSWERED" ]] || continue` then archive-then-remove (`:603-604`). `scripts/lib/board-answer.sh:160`: `sub(/ · \*\*Status:\*\* OPEN$/, " · **Status:** ANSWERED")`. `answer-file` reads the board's listing format (`scripts/lib/board-answer-file.sh:19-20`: "an entry line `Q-NNN  ROUTE  SLUG: TEXT`").

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1018`, `scripts/lib/dev-cycle-read.sh:1094`, `scripts/build-loop.sh:283-289`, `scripts/questions.sh:591-612`, `scripts/lib/board-answer.sh:152-168`, `scripts/lib/board-answer-file.sh:19-20`

---

## Claim 16: "Its readers are `approval()`, `rubric-check.sh`'s Q-ID closes, `approval-reask-scan.sh` and step 7. A skip there only blocks and never flips an answer."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:253-255`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of check_answer call sites in `scripts/`; does not establish how each would render the new row's skip.

The four named readers exist (`scripts/build-loop.sh:1972`, `scripts/lib/rubric-check.sh:333`, `scripts/approval-reask-scan.sh:297`, `scripts/dev-cycle.sh:236` for step 7's `--check-answer`), but the list omits two: the board's collector, `scripts/lib/board-collect.sh:212` (`r="$(check_answer "$id")"`, a skip shown as `UNREADABLE $id (check_answer: $r)` at `:219` — the FP-207 surface the doc's own Gotchas cite), and `board.sh answer`'s writer, `scripts/lib/board-answer.sh:233` and `:281`. Precise version: add "the board's listing and answer writer (`board-collect.sh`, `board-answer.sh`)", so the build's pre-mortem covers how a new-row skip shows on the board.

**Evidence:** `scripts/lib/board-collect.sh:205-219`, `scripts/lib/board-answer.sh:233`, `scripts/lib/board-answer.sh:281`, `scripts/lib/rubric-check.sh:323-333`, `scripts/approval-reask-scan.sh:279-297`

---

## Claim 17: Count section: answers-file commits since 2026-11-20 (7df4654d, cde633de, ead0dfff, ceb272da, c89d233a), the `--since` 00:00 note, and the batch table (7095f4c6; Q-422/424/430/431 acted on in iteration 2026-12-08-0012, open 13 iterations, ~45 h until d6cfb215; Q-426 closed by step 0.1; iteration 2026-12-09-2122)

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:79-105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit list, dates, the `--since` behaviour at the time run, the cycle records' `7.` lines and the questions-file history; does not establish whether any iteration outside the first-parent history read the 11-23 file.

Executed: `git log --format='%h %ad' --date=iso-local --since='2026-11-20 00:00' f359c453 -- 'docs/human-author/answers-*'` and the same without `00:00`, cwd the worktree, both exit 0, at 2026-12-10T02:09:30Z (18:09 PST): with `00:00` five commits (ceb272da 12-09, ead0dfff 12-07, c89d233a 12-07, cde633de 11-23, 7df4654d 2026-11-20 14:42:39 -0800); without it, 7df4654d is missing — the note holds. 3422221b (the route's merge) is 2026-11-20 23:49:47, after 7df4654d. c89d233a adds six `answers-*` files plus `feedback-10-20-26.txt`. 7095f4c6 (2026-11-23 16:05) "record answers-11-23-26 (Q-332, Q-336, Q-365, Q-366)" lands between cde633de (14:58) and the next chore merge (0d90357e, 16:25). `docs/working/cycles/cycle-2026-12-07.md:3` is `## Iteration 2026-12-08-0012`; its `:18` reads "answers through `--check-answer`, all from `docs/human-author/answers-12-7-26.txt`: Q-424 drop ..., Q-430 keep ..., Q-431 keep ..., Q-422 done ..., Q-426 done"; its `:9` closes Q-426 "as met" (met line added in e9e38cce, that iteration's merge). Later iterations: 0735, 0744 (12-07 file), 0825, 0856, 0916 (12-08 file), 0910 through 1932 (eight in the 12-09 file) = 13. d6cfb215 is 2026-12-09T13:05:21-08:00 (21:05 UTC; 00:12 UTC 12-08 to then is 44 h 53 m), body: "never wrote the answer lines or set the entries ANSWERED"; `git log -S "### Q-42N "` shows d6cfb215 removing Q-422/424/430/431 from questions.md. `cycle-2026-12-09.md:336` and `:394` record 2026-12-09-2122 started by the owner's message naming the file and landing six answers with `--answered`.

**Evidence:** `/tmp/claude-1000/s/505321427797/scratchpad/fc-r2-answers/since-probe.txt`, `docs/working/cycles/cycle-2026-12-07.md:3-18`, `docs/working/cycles/cycle-2026-12-09.md:336-394`

---

## Claim 18: Behemoth counts and quote, Q-345/Q-358 [1], log rows 62/72/82, decision 040's pruned [4]/[7], internal consistency, and the hermeticity-lint result ("139 test file(s) checked, no unstubbed network spawns", exit 0)

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:36-42`, `:104-124`, `:147`, `:175-186`, `:224-275`, `:326-327`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each quoted reference and the lint run at HEAD; does not establish the full lint suite beyond its own triage scope (it says so itself).

Behemoth `docs/working/feedback/behemoth-arsenal.md:45` "left all 16 still-open entries", `:51` "the dev-cycle should have been updated to accept answers from committed answers files like this", `:53` "all ten stayed OPEN". `docs/working/questions-archive.md` holds `Q-345: [1]` and `Q-358: [1]`, both `**Status:** ANSWERED`. `docs/decisions/log.md` row 62 is the "~400 changed code lines" cap; row 72 "D8: answers that unblock work are read from main's commit."; row 82 the image-lag close "which `--cycle-diff` accepts on exactly those slugs after re-checking". The doc's pruning grep returns decision 040's "[4]: exemption loosens the anti-forgery rule" and "[7] closure-only: needs a `--cycle-diff` hole". Internal consistency: gate pieces (8+25+30+15) plus the lib row (~25) ≈ 100, plus skill ~8 and bats ~140 ≈ 250, matching the card and the 250-line sentence; 9 gate cases plus 4 check_answer-row cases = "about 13"; brief criteria (1)-(5) match the Recommendation; six survivors in the box and table. Lint executed: `timeout 300 scripts/hermeticity-lint --root .`, cwd the worktree, 2026-12-10T02:09:06Z, exit 0, output "hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns."

**Evidence:** `/tmp/claude-1000/s/505321427797/scratchpad/fc-r2-answers/hermeticity-lint.txt`, `docs/working/feedback/behemoth-arsenal.md:41-55`, `docs/decisions/log.md:85`, `docs/decisions/log.md:95`, `docs/decisions/log.md:105`, `docs/decisions/040-questions-doc-owner-only.md`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:29-32`): build-loop.sh ranges are slices or off by one: `--cycle-diff`'s header is 212-305 (its answer rule 220-241), `--land-cycle`'s starts at 306 not 305, the refusal messages are 3028-3033. Legibility-target: for-author.
- **Claim 16** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:253-255`): the new row's reader list omits the board (`board-collect.sh:212`, `board-answer.sh:233`/`:281`), where a skip shows as `UNREADABLE` (FP-207's surface); add it so the build's pre-mortem covers the board. Legibility-target: for-author.

### Unverifiable
(none)

All other claims (1-4, 6-15, 17-18): Verified. Legibility-target: for-orchestrator-synthesis.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a fact-check report saved to /workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered/docs/reviews/code-fact-check-report-r2-2026-12-09-answers-file-marks-answered.md, with `Commit: 584e9156` at the top; return its Claims Requiring Attention section and Goal-Alignment Note in your final message."
- Answered: every line citation, mechanism claim, count and commit, reference, consistency point and the lint claim the brief listed was checked against the code or git history at 584e9156. None is Incorrect; two are Mostly accurate (citation precision, and an incomplete reader list).
- Out of scope: whether candidate C is the right design, and the unwritten code's behavior (bypass family 9). The docs/reviews/ files on the branch were not checked. The hallucination-pattern log was not updated, because the brief said to write only this report and nothing qualified.
- Escalate: nothing. Neither finding blocks a self-merge of a research doc. Claim 16 is worth a line in the proposed build brief's pre-mortem.
