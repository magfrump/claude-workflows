# Code Fact-Check Report

**Commit:** 584e9156
**Repository:** claude-workflows (worktree `.worktrees/wt-2026-12-09-answers-file-marks-answered`, branch `docs/answers-file-marks-answered`)
**Scope:** full branch f359c453..584e9156: `docs/working/research-2026-12-09-answers-file-marks-answered.md` (all 360 lines) and the Status line of `docs/working/briefs/2026-12-09-answers-file-marks-answered.md`. Checked against `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/lib/board-*.sh`, `scripts/questions.sh`, `skills/dev-cycle/SKILL.md`, `hooks/live-verify-gate.sh` (none changed since f359c453: `git diff --stat f359c453 HEAD -- scripts skills` is empty) and git history at f359c453. The `docs/reviews/` files on the branch are context only.
**Replication:** k=3, final confirming pass (replicate r3)
**Checked:** 2026-12-09
**Total claims checked:** 26
**Summary:** 22 verified, 3 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination log read (`docs/reviews/hallucination-patterns.md`). The nearest logged pattern is "`build-loop.sh --check-answer` claimed ... but the option is `scripts/dev-cycle.sh`'s". The research doc never attributes `--check-answer` to `build-loop.sh`, so that pattern does not recur. Claim 17 (a trailer rule applied to a file the rule does not cover) is close in kind but is a misapplied rule, not a fabricated symbol. No log entry was added because the brief allowed writing only this report.

Legibility-target: Incorrect and Mostly accurate verdicts are tagged **for-author**. Verified verdicts are tagged **for-orchestrator-synthesis**.

Captured execution output is in `/tmp/claude-1000/s/505321427797/scratchpad/fc-r3/` (since.txt, qlog.txt, pruned.txt, lint.txt), not in `docs/reviews/execution-logs/`, because the brief allowed writing only this report. All runs: cwd `/workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered`.

---

## Claim 1: "F-002 (lines 16-22), F-005 (41-47) and F-006 (49-55)" / "philosophy-research.md, F-004 (29-35) and F-005 (37-43)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:24-25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five feedback entries' line spans at f359c453. It does not establish anything about the entries' content beyond what Claims 14-16 check.
**Legibility-target:** for-orchestrator-synthesis

Each span runs from the entry's heading to its Evidence bullet. `docs/working/feedback/behemoth-arsenal.md:16` is `### F-002 · answers-file-invisible-to-the-gate`, `:41` is `### F-005 · answers-file-acted-on-but-entries-left-open` and `:49` is `### F-006 · answers-file-entries-left-open-again`. The Evidence bullets are at `:22`, `:47` and `:55`. In `docs/working/feedback/philosophy-research.md`, `:29` is `### F-004 · answers-file-not-read-by-gate` (Evidence at `:35`) and `:37` is `### F-005 · answers-read-from-questions-file-only` (Evidence at `:43`).

**Evidence:** `docs/working/feedback/behemoth-arsenal.md:16-55`, `docs/working/feedback/philosophy-research.md:29-43`

---

## Claim 2: "step 7 (it starts at line 837; its answers part is 988-1031) and step 9, land steps 3-4 (1310-1354)"; "for each answer the user gave this session ... never one from repo text" (SKILL.md 1311-1312)

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:26`, `:53-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the SKILL.md line spans and the quoted words. It does not establish that the skill's prose is followed at run time.

`skills/dev-cycle/SKILL.md:837` is `### 7. Collect`. `:988` begins "Then answers, only through `--check-answer`", and `:1028-1031` holds the `Applied:` paragraph that ends the answers part. `:1310` begins land step "3. Read M", and step 4 ends at `:1354` ("a stop, which the final message explains."). The quoted words are at `:1311-1312`: "`--answered Q-NNN` for each answer the user gave this session that / this iteration wrote (never one from repo text, a loop's report or a task notification".

**Evidence:** `skills/dev-cycle/SKILL.md:837`, `:988-1031`, `:1310-1354`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "`check_answer`'s contract table and its notes (1330-1404), `answer_word` (1400-1402) and `check_answer` itself (1405 on)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:27-28`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three dev-cycle-read.sh ranges. It does not establish the table rows' behaviour (Claims 10 and 22 check that).
**Legibility-target:** for-author

`answer_word` is exactly `:1400-1402`, and `check_answer() {` is at `:1405`. The table-and-notes range is a loose superset, though. `check_answer`'s header comment starts at `:1320` ("# check_answer ID: one answer, read from the default branch's commit"). The table runs `:1339-1363` and its notes run to `:1396`. Lines `:1397-1404` are `answer_word`'s comment and body plus `ANSWER_HEADING=""`, not table notes. A more precise citation would be "header 1320-1396 (table 1339-1363)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1320-1405`

---

## Claim 4a: build-loop.sh citations "the argument parsing (893-896), `--merge --approved`'s call to `check_answer` (1960-1972), `QKEYS_AWK`/`QDIFF_AWK` with the image-lag `cleared()` exception (2605-2694), `image_cleared` (2964-2978) and the refusal messages (3028-3036)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:30-32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these five ranges. It does not cover the two header ranges, which are verdicted in Claim 4b.
**Legibility-target:** for-orchestrator-synthesis

- `:893` is `elif [[ "$1" == --answered && $# -ge 2 && "$2" =~ ^Q-[0123456789]+$ ]]; then ANSWERED+=("$2")`, and `:896` is the `--land-cycle` usage line.
- `approval()`'s comment starts at `:1959`. `:1972` is `check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"`.
- `:2605` is `QKEYS_AWK='`, and `:2694` closes QDIFF_AWK (`}'`). `cleared()` sits at `:2652-2676`.
- `:2964-2978` is `image_cleared`'s comment and body.
- `:3029-3034` holds the `refuse docs/working/$f: $i's heading, Needs or answer lines changed or are gone` and `... is a new entry filed answered` messages. `:3028` and `:3036` hold the "could not be compared" refusals.

**Evidence:** `scripts/build-loop.sh:889-899`, `:1959-1980`, `:2605-2694`, `:2964-2978`, `:3027-3037`

---

## Claim 4b: "`--cycle-diff`'s header (220-237), `--land-cycle`'s (305-320)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:29-30`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the two header comments sit. It does not establish their content, which Claims 7, 8 and 25 check.
**Legibility-target:** for-author

The `--cycle-diff` header starts at `:212` (`#   --cycle-diff  what the orchestrator's chore commit would land`) and runs to `:305`. The cited 220-237 is only its questions-entry rule, and it cuts the image-lag exception off mid-sentence. That sentence continues to `:243` ("added, C and M commits here between which no GATE_CODE / path differs."). The `--land-cycle` header starts at `:306`, not `:305`, which is the last line of `--cycle-diff`'s header ("forged commit."), and it runs to `:344`. Precise version: `--cycle-diff`'s questions rules (220-243, header 212-305) and `--land-cycle`'s header (306-344).

**Evidence:** `scripts/build-loop.sh:212-344`

---

## Claim 5: "`scripts/questions.sh` `cmd_archive` (591-612): it moves every entry with `Status: ANSWERED` from the live file to the archive"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:33-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers cmd_archive's selection and move. It does not cover `parse_entries`' own parsing of the Status field.
**Legibility-target:** for-orchestrator-synthesis

`scripts/questions.sh:591` is `cmd_archive() {`, and `:612` is its closing brace. `:596` is `[[ "$status" == "ANSWERED" ]] || continue`, followed by `replace_with "$ARCHIVE" archive_with_entry "$id"` and `replace_with "$LIVE" live_without_entry "$id"` (`:603-604`).

**Evidence:** `scripts/questions.sh:591-612`

---

## Claim 6: "Since Q-358 [1] (merged 3422221b), `--check-answer` also reads `Q-NNN: ANSWER` lines from `docs/human-author/answers-*` on main. A file must be mode 100644 and added on or after the entry's `Opened:` date. For an entry still OPEN it prints `OPTION Q-NNN from PATH:LINE`"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:45-49`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the read route's existence, the mode and date rule, and the open-entry output. It does not cover row 16's added-before-but-changed-after skip, which the summary leaves out.
**Legibility-target:** for-orchestrator-synthesis

- `git log -1 3422221b` reads "Merge branch 'feat/answers-file-route' (build-loop approved merge)", dated 2026-11-20 23:49.
- `scripts/lib/dev-cycle-read.sh:244`: `isanswers() { [[ "$1" == docs/human-author/answers-* && ... ( $# -lt 2 || "$2" == 100644 ) ]]; }`.
- Contract row 20 (`:1362`): `H open, SRC set | R1 ID from SRC`.
- Rows 15-17 (`:1357-1359`) are the Opened: window.
- `skills/dev-cycle/SKILL.md:1000-1003` says the same thing in prose.

**Evidence:** `scripts/lib/dev-cycle-read.sh:244`, `:1354-1363`; `skills/dev-cycle/SKILL.md:1000-1004`

---

## Claim 7: "Both refuse any change to an entry's heading, `**Needs:**` line (where `Status` lives) or answer lines unless that ID is passed with `--answered`"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:50-53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers QDIFF_AWK's refusal for the `--answered` exception. The `--migrated` and image-lag exceptions also exist (`:2621-2630`), and the doc names image-lag separately. It does not establish behaviour for an entry outside the two questions files.
**Legibility-target:** for-orchestrator-synthesis

QKEYS_AWK emits heading (`h`), `**Needs:**` (`n`) and answer (`a`) key lines (`scripts/build-loop.sh:2609-2614`). QDIFF_AWK prints `gone` when they differ: `if ((id in ok) || o[id] == nw[id]) continue` ... `print id " " ((id in nf) ? nf[id] : of[id]) " gone"` (`:2684-2691`). Both modes run these rules: `land_cycle` calls `cycle_rules "$MAIN_SHA" merge` (`:3069`), and `--cycle-diff` calls `cycle_rules "$base" index` (`:2795`).

**Evidence:** `scripts/build-loop.sh:2605-2694`, `:2795`, `:3069`

---

## Claim 8: "`--answered` is a bare list of IDs (build-loop.sh 893) ... The one exception the gate checks for itself is row 82's image-lag close (`cleared()` plus `image_cleared`). It accepts exactly one change shape (Status OPEN to ANSWERED plus one fixed line), and only after re-checking that line's facts in the repository."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:57-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the flag's parsing and the image-lag close's shape and re-check, read as "the one gate-checked exception that writes an answer or Status line". `--migrated` is a second exception the gate checks against its registry (`:2622-2625`), but it changes only heading and Needs lines and moves entries, never answer lines or Status.
**Legibility-target:** for-orchestrator-synthesis

- `:893` accepts any `^Q-[0123456789]+$` into `ANSWERED`, with no provenance attached.
- `cleared()` (`:2652-2676`) requires `c != 1` to be false, meaning exactly one `**Status:** OPEN` field, and the slug must be `image-lag` or `image-off-main-…`. It also requires `met == 1 && r == e`: exactly one added `Q-NNN: met — image C holds the gate code of main M` line, with nothing else changed.
- `image_cleared` (`:2967-2978`) then checks that C and M are commits (`cat-file -e "$3^{commit}"`) and that no GATE_CODE path differs between them.

**Evidence:** `scripts/build-loop.sh:893`, `:2621-2630`, `:2652-2676`, `:2964-2978`, `:3030`

---

## Claim 9: "`QDIFF_AWK` compares an entry's key lines without the file name (2619-2620), so moving an entry to the archive counts as no change."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:63-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comparison ignoring F. It does not cover `cmd_archive`'s index rewrite: index-table lines sit outside entries (`id == ""`) and so are not key lines.
**Legibility-target:** for-orchestrator-synthesis

The comment at `:2619-2620` reads "and without F, so an archive move is no change." The code agrees. `o[id] = o[id] "\n" k l; of[id] = $2` and `nw[id] = nw[id] "\n" k l; nf[id] = $2` (`:2679-2680`) keep the file in separate arrays, and `o[id] == nw[id]` (`:2684`) compares only kind and line. `questions_rules` feeds both questions files on each side into one stream (`:2993`, `:3015`).

**Evidence:** `scripts/build-loop.sh:2616-2620`, `:2677-2684`, `:2986-3027`

---

## Claim 10: rows 21, 19 and 18 after a close; "A file line changed to same-line prose or `[4]` (read `unrecognized`), or deleted, is silent: row 21 keeps the recorded answer."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:66-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows 18, 19 and 21 for an entry recorded keep, drop or done. It does not cover a recorded prose (`unrecognized`) H, or the case where a second, older file line for the ID exists (rows 17 and 19 then compare SRC).
**Legibility-target:** for-orchestrator-synthesis

- Row 18 (`scripts/lib/dev-cycle-read.sh:1360`): "H keep, drop or done, a file line with R unrecognized and HINT an option other than H | skip".
- Row 19 (`:1361`): "H answered, R1 keep, drop or done and not H | skip ID: its entry in W reads H but SRC reads R1".
- Row 21 (`:1363`): "otherwise: H with every file line agreeing, or R1 unrecognized against a recorded H | H ID".
- `OPTION_AWK` reads `[4]` as `unrecognized`: only `[1]`-`[3]` and 1/2/3/keep/drop/done match (`:1170-1173`).

The row-18 bare-line case flagged by the pass-1 fact-check is now stated in the doc.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1167-1181`, `:1354-1363`, `:1386-1396`

---

## Claim 11: "The host tool `board.sh answer` (and `answer-file`, which reads the board's own listing format, not `Q-NNN: [N]` files) already writes an owner answer with `Status: ANSWERED` to main as an answers-class commit"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the write's Status flip, the commit class and answer-file's input format. It does not cover answer-file's acceptance of every listing variant.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/board.sh:6` says it "writes one owner answer back to a repo's main as an answers-class commit".
- `scripts/lib/board-answer.sh:160` does `sub(/ · \*\*Status:\*\* OPEN$/, " · **Status:** ANSWERED")`.
- `scripts/lib/board-answer-file.sh:19-20` reads "The format: a line `== PATH` sets the project ... an entry line `Q-NNN  ROUTE  SLUG: TEXT` answers Q-NNN".

**Evidence:** `scripts/board.sh:6`, `scripts/lib/board-answer.sh:152-168`, `scripts/lib/board-answer-file.sh:1-30`

---

## Claim 12: commit list "7df4654d (11-20 ...), cde633de (11-23), ead0dfff (12-7), ceb272da (12-09), and c89d233a (12-07, six older files ...)"; "`--since` needs the `00:00`: without it ... a run after 14:42 local time misses 7df4654d"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:82`, `:89-93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five commits under `docs/human-author/answers-*` since 2026-11-20 on f359c453's history, and the time-of-day behaviour as of 2026-12-09 18:08 PST. It does not establish the `other` class of 7df4654d beyond the cycle record's word (`cycle-2026-11-20.md:661`).
**Legibility-target:** for-orchestrator-synthesis

Command 1: `git log --format='%h %ad %s' --date=short --since='2026-11-20 00:00' f359c453 -- 'docs/human-author/answers-*'`. It listed exactly ceb272da, ead0dfff, c89d233a, cde633de and 7df4654d (exit 0). 7df4654d is dated 14:42:39 -0800.

Command 2 was the same with `--since='2026-11-20'`, run at 2026-12-09T18:08:06-08:00. It dropped 7df4654d (exit 0; captured in since.txt).

`git show --stat c89d233a` lists six `answers-*` files (11-11-26, 11-19-26, 11-20-26-2, 11-24-26, 11-3-2026, 11-7-26) plus one `feedback-10-20-26.txt`. 3422221b is dated 23:49:47 on 11-20, after 7df4654d.

**Evidence:** `/tmp/claude-1000/s/505321427797/scratchpad/fc-r3/since.txt`; `docs/working/cycles/cycle-2026-11-20.md:661`

---

## Claim 13: the count table: 7095f4c6 recorded answers-11-23-26 before any iteration; Q-422, Q-424, Q-430 and Q-431 acted on in iteration 2026-12-08-0012 and open "13 later iterations (12-08-0735 to 12-09-1932), about 45 hours" until d6cfb215; answers-12-09-26 closed by iteration 2026-12-09-2122 via `--answered`

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:95-99`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit IDs, iteration names, counts and times at f359c453. It does not establish what the owner's in-session message said, beyond the cycle record's account.
**Legibility-target:** for-orchestrator-synthesis

- **answers-11-23-26.** `git log --first-parent` shows cde633de at 14:58 PST and 7095f4c6 ("docs(questions): record answers-11-23-26 (Q-332, Q-336, Q-365, Q-366)") at 16:05 PST. No dev-cycle land falls between them, and the next iteration, 2026-11-24-0012, began 16:12 PST.
- **answers-12-7-26.** `docs/working/cycles/cycle-2026-12-07.md:3` is `## Iteration 2026-12-08-0012`, and its `:18` begins "7. collect: answers through `--check-answer`, all from `docs/human-author/answers-12-7-26.txt`: Q-424 drop ... Q-430 keep ... Q-431 keep ... Q-422 done ... Q-426 done". Counting iteration headings from 0735 through 2026-12-09-1932 gives 13 (0735, 0744, 0825, 0856, 0916, 0910, 0940, 0942, 1805, 1837, 1845, 1920, 1932).
- **d6cfb215.** It is at 21:05:21 UTC, and its body says "never wrote the answer lines or set the entries ANSWERED". From 00:12 UTC on 12-08 that is 44 h 53 m.
- **The per-ID `-S` log** (captured in qlog.txt, exit 0) shows d6cfb215 as the commit that changed each of the four headings in questions.md.
- **answers-12-09-26.** `cycle-2026-12-09.md` iteration 2122 reads "Started in session by the owner's message naming that file" and "9. land: ... (with `--answered` Q-445, Q-444, Q-440, Q-435, Q-436, Q-437)".

**Evidence:** `/tmp/claude-1000/s/505321427797/scratchpad/fc-r3/qlog.txt`; `docs/working/cycles/cycle-2026-12-07.md:3-18`; `docs/working/cycles/cycle-2026-12-08.md`; `docs/working/cycles/cycle-2026-12-09.md:330-394`

---

## Claim 14: "Q-426 is not counted: step 0.1's image check closed it in the same iteration (row 82's exception) ... Behemoth Arsenal had the same gap twice: 16 entries (F-005) and 10 (F-006)."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:101-105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Q-426's close and the two counts as the feedback file states them. It does not verify Behemoth Arsenal's own repository.
**Legibility-target:** for-orchestrator-synthesis

- Q-426 was closed in iteration 0012. `cycle-2026-12-07.md:9` reads "Q-426 closed as met". `git show e9e38cce^1:docs/working/questions.md` has Q-426 `**Status:** OPEN`, and the main parent after the 0012 lands (`c2b8c77a`) has it `ANSWERED` with the `Q-426: met — image 59eca0ed… holds the gate code of main ead0dfff…` line.
- The `-S` hit at 3350706f (iteration 0735) is only the later `questions.sh archive` move ("`questions.sh archive`: 1 archived (Q-426)").
- `behemoth-arsenal.md:46` says "the cycle left all 16 still-open entries", and `:54` says "all ten stayed OPEN".

**Evidence:** `docs/working/cycles/cycle-2026-12-07.md:9`, `:61-68`; `docs/working/feedback/behemoth-arsenal.md:46`, `:54`

---

## Claim 15: "It finds decision 040's `[4]` (an exemption that loosens the anti-forgery rule) and `[7]` ('closure-only: needs a `--cycle-diff` hole')"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:112-114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's output and the two quoted candidates. It does not establish the doc's reading that both "let agents close entries with no owner answer behind them", which is interpretation.
**Legibility-target:** for-orchestrator-synthesis

The doc's grep, run at 2026-12-09T18:09 (exit 0, captured in pruned.txt), prints `docs/decisions/040-questions-doc-owner-only.md-- [4]: exemption loosens the anti-forgery rule; the owner still reads a mixed file.` and `... [7] closure-only: needs a `--cycle-diff` hole.`. It also prints hits from 035, 037 and 039, which do not concern answers.

**Evidence:** `/tmp/claude-1000/s/505321427797/scratchpad/fc-r3/pruned.txt`; `docs/decisions/040-questions-doc-owner-only.md`

---

## Claim 16: the owner's F-006 words, "the dev-cycle should have been updated to accept answers from committed answers files like this"; "the owner's chosen route (Q-345 [1], Q-358 [1])"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:121-122`, `:148`, `:317-319`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and the two archive answers. It does not establish that the owner asked for candidate C's mechanism specifically. F-006's own suggested fix (`behemoth-arsenal.md:55`) is to pass file answers "as `--answered`", which is candidate B's mechanism, so "asking for exactly this close" at `:318-319` holds for the outcome (marked and archived in the same land), not the mechanism.
**Legibility-target:** for-orchestrator-synthesis

`behemoth-arsenal.md:53` quotes the owner verbatim. `docs/working/questions-archive.md` at f359c453 holds `### Q-345 · answers-file-counts-as-answer` with `Q-345: [1]` and `### Q-358 · merge-gate-2026-11-20-answers-file-route-a7a04dc995e1` with `Q-358: [1]`.

**Evidence:** `docs/working/feedback/behemoth-arsenal.md:53-55`; `docs/working/questions-archive.md:9197-9199`, `:9636-9638`

---

## Claim 17: "D2 | ✓ | ✓ | ✓ | ✓ | `board.sh` is a host tool: needs a `Host-tool-tested:` trailer"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:159`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the repo's trailer gate requires `Host-tool-tested:` for `scripts/board.sh` or its libs. It does not judge whether board.sh is a "host tool" in the looser sense of being run by the owner.
**Legibility-target:** for-author

The trailer applies only to `devcontainer-config/` host tools. `hooks/live-verify-gate.sh:124` defines `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'`, and `:196` adds `Host-tool-tested` to the required trailers only when `host_touched` is non-empty. That list mirrors `cc-isolated.sh`'s `host_tool_files()` (decision log row 71).

No board commit carries the trailer. `git log f359c453 --format='%(trailers:key=Host-tool-tested)' -- scripts/board.sh scripts/lib/board-answer-file.sh` prints an empty value for all 15 commits. A D2 change would need no such trailer. The note does not affect the ranking: D2 loses on owner attention, not on this cost. Fix: drop the trailer note, or say "owner-run host command" instead.

**Evidence:** `hooks/live-verify-gate.sh:113-127`, `:196`; `docs/decisions/log.md` row 71

---

## Claim 18: "A land that adds an answers file is already refused (`docs/human-author/` is a truth path in `--cycle-diff`)"; family 2, "the self-merge floor refuses `docs/human-author/`"; family 3, "`--cycle-diff` refuses `docs/human-author/` paths"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:218-220`, `:289-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers truthrule's classification and its use by the cycle rules and the floor. It does not establish behaviour on a review-policy branch beyond the owner seeing the diff.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1017` has `elif [[ "$1" =~ ^docs/(decisions|human-author)/ || ... ]]; then TRUTH_WHY="record"`. The `--cycle-diff` header says the same (`scripts/build-loop.sh:284-287`: "a path ... the lib's truthrule reads as truth (... docs/human-author/ ...)" refuses). The floor calls it at `dev-cycle-read.sh:1094`: `if truthrule "$lp"; then FLOOR_WHY="$TRUTH_WHY"`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `:1094`; `scripts/build-loop.sh:283-289`

---

## Claim 19: size and count consistency: "a unit of about 250 lines, under the roughly 400-line cap, log row 62"; "~250 lines (gate ~100, skill ~8, bats ~140)"; "about 13 cases"; the brief criteria, scorecard and card

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:175`, `:185`, `:224-272`, `:341-360`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers arithmetic and cross-section agreement inside the doc, and row 62's cap. It does not establish that the estimates are realistic for the unwritten code.
**Legibility-target:** for-orchestrator-synthesis

The gate estimate adds up. build-loop.sh is ~8 + ~25 + ~30 + ~15 = 78, plus the lib row at ~25, for 103 ≈ "~100". Then 100 + 8 + 140 = 248 ≈ 250. The scorecard (`:175`) and card (`:185`) both say ~250.

The case list also adds up to 13. There is one accepted case, eight listed refusals (`:262-269`), and four check_answer cases: deleted, prose-edited, reflowed, and a session answer holding `(from` (`:270-272`).

Brief criterion (1) at `:341-346` names the same refusals as the recommendation, and (2) keys on PATH and ID as `:245` does. No leftover "~190" or "six/ten cases" text remains (grep).

Row 62 (`docs/decisions/log.md` at f359c453) reads "a hard size cap of ~400 changed code lines, counted outside `docs/`". The doc lists 360 lines (`wc -l`), which no size claim contradicts.

**Evidence:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:175-185`, `:224-272`, `:333-360`; `docs/decisions/log.md` row 62

---

## Claim 20: "builds the expected line from `check_answer ID`'s output, the way `approval()` does (`answer_word` for the option, the text after ` from ` for the source)"; "`ANSWER_AWK` reads the first such line"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:231-238`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers approval()'s derivation and ANSWER_AWK's first-line rule. ANSWER_AWK's "first such line" counts only a `Q-NNN:` line for the entry's own ID or an `**Answer…` label. Another ID's `Q-NNN:` line is skipped, which makes the proposed "any answer-labelled line" refusal stricter than the reader, a safe direction.
**Legibility-target:** for-orchestrator-synthesis

`approval()` uses `answer_word` and the text after " from ". `scripts/build-loop.sh:1973` is `r="$(answer_word "$raw" "$1")"`, and `:1975` is `[[ "$raw" == "$r" ]] || from=" (from ${raw#"$r from "})"`.

ANSWER_AWK keeps the first labelled line. `scripts/lib/dev-cycle-read.sh:1206-1208` is `!done { ... if (index(line, id ":") == 1) { result = option(...); done = 1; next }`, and `:1210` and `:1219` set `done = 1` on the first `**answer` label.

**Evidence:** `scripts/build-loop.sh:1959-1980`; `scripts/lib/dev-cycle-read.sh:1184-1227`

---

## Claim 21: "`ANSWER_AWK`'s copies in `QKEYS_AWK`, `QDIFF_AWK` and `ANSWERS_AWK` must then change together"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:250-252`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated coupling. It does not establish which test pins it beyond the comment's pointer.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1157-1159` says "build-loop.sh's ANSWERS_AWK (--main-log's answers class), QKEYS_AWK and QDIFF_AWK (--cycle-diff: ...) copy these labels ...: change all of them together". The same label regex appears at `scripts/build-loop.sh:2614` and `:2499`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1157-1162`; `scripts/build-loop.sh:2499`, `:2614`

---

## Claim 22: "Its readers are `approval()`, `rubric-check.sh`'s Q-ID closes, `approval-reask-scan.sh` and step 7."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:253-254`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `check_answer` call site under `scripts/` at f359c453. It does not establish how a new skip row would affect each one.
**Legibility-target:** for-author

The four named readers exist:

- `scripts/build-loop.sh:1972`
- `scripts/lib/rubric-check.sh:333`
- `scripts/approval-reask-scan.sh:297`
- `scripts/dev-cycle.sh:236` (`--check-answer) check_answer "$a" ;;`), which serves step 7

The board also calls `check_answer`, and the doc leaves it out. `scripts/lib/board-collect.sh:212` has `r="$(check_answer "$id")"`, and a skip there is listed as `UNREADABLE` (`:219`), which is FP-207's surface. `scripts/lib/board-answer.sh:233` (and `:281`) has `check_answer "$QID" > "$TMP/r"`, where a skip refuses with its reason (`:242`).

The impact is small. The board lists only live-file entries, and C archives in the same land. Still, the list should name `board.sh` (listing and `answer`), since the doc's own Gotchas cite FP-207 and FP-208 about that reader.

**Evidence:** `rg -n 'check_answer "|\$\(check_answer' scripts hooks` (paraphrased — no quote available because the claim is about the full set of call sites, quoted individually above); `scripts/lib/board-collect.sh:200-220`; `scripts/lib/board-answer.sh:228-245`

---

## Claim 23: rows 72 and 82: "the build-loop plan, D1-D14; D8 = an answer that unblocks work is read from main's commit"; "the image-lag close, the one existing exception to the rule that the cycle never writes an answer line"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:37-39`, `:273`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two rows' content at f359c453. It does not establish there is no other unrecorded exception in the skill's prose.
**Legibility-target:** for-orchestrator-synthesis

Row 72 reads "(the build-loop handoff, plan D1–D14)" and "D8: answers that unblock work are read from main's commit." Row 82 reads "... the cycle closes an open `image-lag` or `image-off-main-C12` entry (Status ANSWERED and one `Q-NNN: met — …` line), which `--cycle-diff` accepts on exactly those slugs after re-checking ...; the anti-forgery rule still binds every answer and Status line."

**Evidence:** `docs/decisions/log.md:95`, `:105` (rows 72 and 82 at f359c453)

---

## Claim 24: family 4: "handled by `check_answer`'s `Opened:` window (rows 12-17)"; family 6: "not read (`check_answer`'s 100644 and main-only rules)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:293-294`, `:303-304`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rows and the mode and main-only rules. It does not cover the known limits listed at `:1390-1396` (a wrong but real Opened: day, rename dating).
**Legibility-target:** for-orchestrator-synthesis

Rows 12-17 (`scripts/lib/dev-cycle-read.sh:1354-1359`) all turn on O (the Opened: date) and on D and C against O. `isanswers` requires `100644` (`:244`). `answers_index` lists `"$MAIN_SHA" -- docs/human-author/` (`:1286`), and the header says "an answer only in a working tree or on a branch is not read (t17)" (`:1365`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:244`, `:1286-1299`, `:1354-1365`

---

## Claim 25: family 7, "`QDIFF_AWK` skips every check for an `--answered` ID (`if ((id in ok) || ...) continue`)"; family 9, "`--land-cycle` pins both to M"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:305-315`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existing skip and the land's pinning. It does not trace the unwritten `--file-answered` rule's order, which the doc itself defers.
**Legibility-target:** for-orchestrator-synthesis

`scripts/build-loop.sh:2684` is `if ((id in ok) || o[id] == nw[id]) continue`, and `:2693` excludes `ok` IDs from the `new` check. The land refuses unless `[[ "$LAND_MAIN" == "$MAIN_SHA" ]]` (`:3049`) and runs `cycle_rules "$MAIN_SHA" merge` (`:3069`), so the base and `check_answer`'s `MAIN_SHA` are both M. `--cycle-diff`'s base is `git merge-base --all HEAD "$MAIN_SHA"` (`:2775`). In the END loop, `if (id in mk)` is tested before `cleared(id)` (`:2685-2690`), so rule order does decide, as family 9 says.

**Evidence:** `scripts/build-loop.sh:2682-2694`, `:2775-2795`, `:3044-3069`

---

## Claim 26: "`scripts/hermeticity-lint --root .` passed: '139 test file(s) checked, no unstubbed network spawns' (exit 0)"; the brief's `Status: done`

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:326-327`; `docs/working/briefs/2026-12-09-answers-file-marks-answered.md:3`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint at HEAD 584e9156. The lint is triage; it does not establish confinement, for which `scripts/confine-tests.sh` is the ground truth.
**Legibility-target:** for-orchestrator-synthesis

Command: `timeout 300 scripts/hermeticity-lint --root .`, run at 2026-12-09T18:09:02-08:00 with exit 0. Output: "hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns." (lint.txt).

`git diff f359c453..HEAD -- docs/working/briefs/` changes only `-Status: open` to `+Status: done`.

**Evidence:** `/tmp/claude-1000/s/505321427797/scratchpad/fc-r3/lint.txt`; `docs/working/briefs/2026-12-09-answers-file-marks-answered.md:3`

---

## Claims Requiring Attention

### Incorrect
- **Claim 17** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:159`): D2's note "`board.sh` is a host tool: needs a `Host-tool-tested:` trailer" is wrong. `hooks/live-verify-gate.sh:124` requires that trailer only for `devcontainer-config/cc-{exit-scan,gitdir,push,verify}.sh`, and no board commit carries it. Fix: drop the trailer note, or call it an owner-run host command. It does not change the ranking.

### Stale
(none)

### Mostly Accurate
- **Claim 3** (`:27-28`): "contract table and its notes (1330-1404)" is a loose superset. The header is 1320-1396 (table 1339-1363), and 1397-1404 is `answer_word` and `ANSWER_HEADING`.
- **Claim 4b** (`:29-30`): `--cycle-diff`'s header is 212-305. The cited 220-237 is its questions rule and stops mid-sentence (the image-lag exception runs to 243). `--land-cycle`'s header is 306-344, not 305-320.
- **Claim 22** (`:253-254`): the new row's readers also include `board.sh`'s listing (`board-collect.sh:212`, where a skip shows as UNREADABLE) and `board.sh answer` (`board-answer.sh:233`, `:281`). Add them, since FP-207 and FP-208 are about that reader.

### Unverifiable
(none)

## Goal-Alignment Note

- **Success criterion (restated verbatim):** "a fact-check report saved to /workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered/docs/reviews/code-fact-check-report-r3-2026-12-09-answers-file-marks-answered.md, with `Commit: 584e9156` at the top; return its Claims Requiring Attention section and Goal-Alignment Note in your final message."
- **Answered:** All six focus areas were checked.
  - Line citations: all are right except three loose header ranges (Claims 1-5).
  - Mechanisms: `--answered`'s bare list and QDIFF skip, archive-as-no-change, the cleared and image_cleared shape and re-check, ANSWER_AWK's first line, rows 12-21 including 18, `--land-cycle`'s pin to M, approval()'s derivation, the truth-path and floor refusals, and board.sh's ANSWERED write all match the code (Claims 6-11, 18, 20-21, 24-25).
  - History: the count table, commit list, 13 iterations / ~45 h, the Q-426 exclusion, iteration 2122 and the `--since` note match git and the cycle records, executed (Claims 12-14).
  - Behemoth Arsenal: the 16/10 counts, the F-006 quote, Q-345/Q-358 [1], rows 62/72/82 and 040's [4]/[7] match (Claims 14-16, 19, 23).
  - Internal consistency: ~250 lines and 13 cases agree across the recommendation, scorecard, card and brief (Claim 19).
  - Lint: re-run, it passed (Claim 26).
- **Out of scope:**
  - whether candidate C is the right design;
  - the unwritten code's behaviour (family 9's orders);
  - the earlier review artifacts under `docs/reviews/`;
  - Behemoth Arsenal's own repository, which was checked only through this repo's feedback file.
- **Escalate:**
  - **Nothing blocking.** One Incorrect, in the notes column of a runner-down candidate (D2), plus three wording and range tightenings.
  - **Synthesis nuance (Claim 16's scope).** F-006's own suggested mechanism is candidate B (pass file answers "as `--answered`"). The doc's "F-006 quotes the owner asking for exactly this close" holds for the outcome the owner asked for, not for C's mechanism.
  - **Housekeeping.** No hallucination-log entry was added (write-only-this-report). Captured output is in the scratchpad, not `docs/reviews/execution-logs/`. A hermeticity-lint process from another replicate (`fc-r2-answers`, PID 2465642) was still running when I checked. This pass started no lasting process.
