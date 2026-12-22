Commit: 0b5479ec

# Code Fact-Check Report

**Replication:** k=3 (replicate r3)
**Repository:** claude-workflows, worktree /workspace/.worktrees/wt-2026-12-07-git-exec-state-c2 (branch feat/git-exec-state-c2)
**Scope:** full branch `git diff e9e38cce...0b5479ec`, docs/reviews/ left out; the dispatch-4 fix (1681d9e4..0b5479ec) first, with the brief's claims 1-7 checked against their consumers (check_answer, board-collect.sh, questions.sh, build-loop.sh, ges_baseline, the bats suites)
**Checked:** 2026-12-09
**Total claims checked:** 16
**Summary:** 11 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`) read: no claim matches a logged pattern, and there is no Incorrect verdict, so nothing is appended.

Execution setup. Every executed verdict ran on copies made with `git archive 0b5479ec` under the scratch dir `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-07-git-exec-state-c2/fc-r3/` (`head/`), plus a second copy (`d3/`) in which `scripts/lib/git-exec-state.sh` and `scripts/lib/dev-cycle-read.sh` were replaced by their 1681d9e4 versions (`git show 1681d9e4:<path>`). The reader-lib suites ran in the worktree itself, which was clean at 0b5479ec. Logs are under `.../fc-r3/logs/` (named per claim below). awk is the container's mawk.

---

## Claim 1: "Dispatch 4 ... a line that starts like an answer label (the bold one `ANSWER_AWK` reads, or after any `-*+>_` and blanks the word `answer` or `answered` and a colon, a parenthesis allowed before it) reads its text by the bold label rule; any other line naming the ID, in any case, reads `mentioned`. Both mention scans compare the upper-cased token, so `q-001` is the ID."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:39`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which entry lines the label branch and the mention scan read; does not establish that every line an owner would write as an objection is one of them (see Claim 7b).
**Legibility-target:** for-author

The label test is:

```awk
# scripts/lib/git-exec-state.sh:124-126
{ l = $0; sub(/^- /, "", l); k = tolower(l); sub(/^[-*+>_ \t]+/, "", k)
  if (index(l, id ":") == 1) { print "A\t" NR "\t" option(substr(l, length(id) + 2)); next }
  if (tolower(l) ~ /^\*\*answer(:|ed| \()/ || k ~ /^answer(ed)?[^a-z:(]*(\([^)]*\))?[^a-z:]*:/) {
```
(excerpt ends :126; the enclosing action continues to :128 — read)

`[^a-z:(]*` before the optional parenthesis and `[^a-z:]*` after it admit any non-letter text between the word and the colon, not only a parenthesis. Executed: `Answered 12/9: [2]` and `Answer (x) 1: [2]` are read as labels and decline (`logs/shapes-head.txt`, and the `more.txt` run below). The precise version: "the word `answer` or `answered`, then anything but letters and colons (one parenthesised part may hold letters), then a colon". The difference reads more lines than the doc says, which is the declining side. The upper-cased mention scans are verified: `see q-001 below` reads `mentioned` in the entry, and `q-001: [2]` reads `mentioned` in an answers file (`logs/fileprobe-head.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:124-128`, `scripts/lib/git-exec-state.sh:147`; command `timeout 60 bash probe.sh .../fc-r3/head/scripts/lib shapes.txt` (and `more.txt`, `twelve.txt`), cwd `.../fc-r3/cmp`, exit 0, 2026-12-10; `.../fc-r3/logs/shapes-head.txt`, `.../fc-r3/logs/fileprobe-head.txt`

---

## Claim 2: "(b) dominates ... and `ANSWER_AWK`'s behaviour is unchanged (its suites pass: dev-cycle, build-loop-orchestrator, board, questions-counts, build-loop-check, 362 cases)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:41`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ANSWER_AWK's output on a 616-line generated corpus of label shapes (old against new, identical) and the five named suites at 0b5479ec; does not establish behaviour on label shapes outside the corpus, though the code argument (Claim 9) covers them.
**Legibility-target:** for-orchestrator-synthesis

The five suites hold 113 + 63 + 74 + 12 + 100 = 362 `@test` cases (counted with `grep -c '^@test'`). Executed: 362 ok, 0 not ok (`ok 164` is the label-regex count test). The differential run is Claim 9's.

**Evidence:** `test/scripts/dev-cycle.bats`, `test/scripts/build-loop-orchestrator.bats`, `test/scripts/board.bats`, `test/scripts/questions-counts.bats`, `test/scripts/build-loop-check.bats`; command `timeout 1500 bats test/scripts/dev-cycle.bats test/scripts/build-loop-orchestrator.bats test/scripts/board.bats test/scripts/questions-counts.bats test/scripts/build-loop-check.bats`, cwd the worktree, exit 0, 2026-12-10T04:02:40Z to 04:07:12Z; `.../fc-r3/logs/readers.txt`, `.../fc-r3/logs/readers.ts`

---

## Claim 3: "Its cost: a 7c entry that names its own ID in its body, or holds a label-shaped line such as `Answer: ...` that is not the owner's answer, always declines. Prose such as "Answer seen to accept" is not a label (letters before the colon) and is read as nothing."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:43`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the decline of a body line naming the ID and of a label line, and the prose line read as nothing; does not establish anything about lines outside the label rule.
**Legibility-target:** for-author

A body line naming the ID reads `mentioned` (`scripts/lib/git-exec-state.sh:128`: `print "A\t" NR "\tmentioned"`), and `ges_baseline` declines on any A line not reading keep (`scripts/lib/git-exec-state.sh:190`: `$1 == "A" && $3 != "keep"`). "Always" needs one qualifier: a body or label line whose text reads seen, `[1]` or keep does not decline (executed: `> **Answer:** seen` accepts in bats case 7, `test/scripts/git-exec-state.bats:214-217`; `Q-001: keep` in the body would read keep by the same rule at :125). `Answer seen to accept this state.` is read as nothing (executed, `logs/twelve.txt` run: ACCEPT).

**Evidence:** `scripts/lib/git-exec-state.sh:125-128`, `scripts/lib/git-exec-state.sh:190`, `test/scripts/git-exec-state.bats:214-217`; `.../fc-r3/logs/ges-head.txt`

---

## Claim 4: "654 after dispatch 3's fix (1681d9e4) and 699 after dispatch 4's"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:47`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the added-plus-deleted line count outside docs/ against the merge base e9e38cce, as pr-prep step 1a counts; does not establish the runs/ and test/skills output exclusions matter here (no such paths are in the diff).
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat e9e38cce 0b5479ec -- . ':!docs'` sums to 629 added + 70 deleted = 699; the same at 1681d9e4 gives 593 + 61 = 654, and at 09aa2e88 481 + 55 = 536, matching the doc's earlier figure. `git merge-base main 0b5479ec` is e9e38cce. The method matches `workflows/pr-prep.md:91`: `awk '{ n += $1 + $2 } END { print n+0 }'`.

**Evidence:** `workflows/pr-prep.md:91`; commands run in the worktree, exit 0, 2026-12-10 (output in this session; the three sums above are the whole output)

---

## Claim 5a: "A line naming the ID inside a fence, in the entry or an answers file, is not read (as `ANSWER_AWK` and `ANSWERS_FILE_AWK`)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:129`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fenced lines in the entry (GES_ENTRY_AWK) and in an answers file (GES_FILE_AWK); does not establish FENCE_AWK's own fence grammar.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/git-exec-state.sh:119`: `fence($0) { next }`; `scripts/lib/git-exec-state.sh:142`: `fence($0) { if (pend) print pend "\tunrecognized"; pend = 0; next }`. Executed: an entry with `Q-001: [2]` and `**Answer:** [2]` inside a fence after `- **Answer:** seen` prints only `A 8 keep`; a fenced `Q-001: [2]` in an answers file prints nothing.

**Evidence:** `scripts/lib/git-exec-state.sh:119`, `scripts/lib/git-exec-state.sh:142`; `.../fc-r3/logs/fileprobe-head.txt`

---

## Claim 5b: "an objection in a shape that neither names the ID nor starts like an answer label (a bare `no, revert it` line under a `seen` answer) is not read either."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:129`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which objection shapes the baseline mode lets through after a `seen` answer; does not establish how likely each shape is in real owner text.
**Legibility-target:** for-author

The statement is literally true, but its one example (bare prose) understates the class. Executed end to end (`dev-cycle.sh --git-exec-baseline Q-001` in a bats harness copied from case 7's helpers, entry answered `- **Answer:** seen` with the current hash, one more line appended): each of these writes the baseline (`baseline written: ee6b…`):

`**Answers:** [2]`, `1. **Answer:** [2]`, `#### Answer: [2]`, `Answered on 12-9: [2]`, `~~Answer: [2]~~`, `**Reply:** [2]`, `| Answer | [2] |`, `Q‑001: [2]` (U+2011 hyphen), `NO. Do not accept.`, and `**Answer:** seen — no wait, revert`.

The first eight look like answer labels or ID lines to a reader but fall outside the reader's rule (a plural, a numbered-list or heading prefix, letters before the colon, a strikethrough, another label word, a table, a non-ASCII hyphen). The last reads keep by the documented option rule (a word followed by a dash, `scripts/lib/dev-cycle-read.sh:1155-1157`). A precise residual would say: "an objection not on a line that names the ID or matches the label rule (for example a numbered `1. **Answer:** [2]`, a plural `**Answers:**`, `Answered on 12-9: [2]`, or bare prose) is not read, nor a retraction after a dash on the seen line itself".

**Evidence:** `scripts/lib/git-exec-state.sh:124-128`, `scripts/lib/git-exec-state.sh:187-194`; command `PROBE_OUT=.../fc-r3/logs/e2e-shapes.txt timeout 600 bats test/scripts/fc-r3-probe.bats`, cwd `.../fc-r3/head`, exit 0 (file `.../fc-r3/logs/e2e.ts`), 2026-12-10; `.../fc-r3/logs/e2e-shapes.txt`, `.../fc-r3/logs/e2e-bats.txt`; awk-level run of 51 shapes in `.../fc-r3/logs/shapes-head.txt`

---

## Claim 6: "LABEL_AWK: label_text(LINE), a bold answer label's text by the rule above (LINE starts at the "**"), or "\n" when it has neither ":**" nor ": ". ANSWER_AWK and lib/git-exec-state.sh's entry reader share it (S3)."

**Location:** `scripts/lib/dev-cycle-read.sh:1185-1187`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers label_text's return values and its two callers; does not establish that other copies of the label rule (build-loop.sh's ANSWERS_AWK, QKEYS_AWK, QDIFF_AWK) use it (they do not; they copy the regex only).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/dev-cycle-read.sh:1190-1198
function label_text(line,   rest, c, d, e, inbold) {
  rest = substr(line, 3)
  if ((c = index(rest, ":**")) > 0 && (c < (d = index(rest, ": ")) || !d)) return substr(rest, c + 3)
  if ((c = index(rest, ": ")) == 0) return "\n"
  ...
  return rest
}
```
A line with `:**` but a `: ` before it falls through to the `: ` branch, so "\n" is returned exactly when neither applies. Callers: `scripts/lib/dev-cycle-read.sh:1228` (ANSWER_AWK) and `scripts/lib/git-exec-state.sh:127` (`r = label_text("**" k)`); grep finds no other caller.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1189-1199`, `scripts/lib/dev-cycle-read.sh:1228`, `scripts/lib/git-exec-state.sh:127`

---

## Claim 7a: "an "ID:" line reads its text; a line that starts like an answer label (ANSWER_AWK's bold one, or after any "-*+>_" and blanks "answer" or "answered" and a colon, a parenthesis allowed before it) reads its text by label_text (LABEL_AWK), as if bold; any other line naming ID, in any case, reads "mentioned"."

**Location:** `scripts/lib/git-exec-state.sh:111-114`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three branches of GES_ENTRY_AWK's per-line action; does not establish coverage of objection shapes outside them (Claim 7b).
**Legibility-target:** for-author

Same imprecision as Claim 1: the regex at `scripts/lib/git-exec-state.sh:126` (`k ~ /^answer(ed)?[^a-z:(]*(\([^)]*\))?[^a-z:]*:/`) admits any non-letter text before the colon, not only a parenthesis (`Answered 12/9: [2]` declines with `reads drop`). Everything else holds: the twelve bats shapes all decline at 0b5479ec and eleven of them accept at 1681d9e4 (only `**Answered**` declined there) (`.../fc-r3/cmp/twelve.txt` runs on `head/` and `d3/`). "As if bold" is exact: label_text is called on `"**" k`, where `k` is the lower-cased line with leading `-*+>_` and blanks removed (:124, :127). Lower-casing the text is harmless because `option()` lower-cases (`scripts/lib/dev-cycle-read.sh:1171`: `s = tolower(span)`). A label with no `: ` or `:**` reads `unrecognized` (:127), which the comment leaves out but which declines.

**Evidence:** `scripts/lib/git-exec-state.sh:117-128`, `scripts/lib/dev-cycle-read.sh:1170-1183`; `.../fc-r3/logs/shapes-head.txt`; twelve-shape runs (same probe, `head/` and `d3/` libs), exit 0

---

## Claim 7b: ""A LINE READING" per line that answers or names ID ... Each text is read by option(), GES_SEEN_OPT's, so anything but seen, [1] or keep declines. So the entry names its ID only in its heading."

**Location:** `scripts/lib/git-exec-state.sh:111, 114-115`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the invariant "every line that answers declines unless it reads seen, [1] or keep" in its natural reading; does not establish the narrow reading's gaps are reachable by an honest owner (that is a judgement for the rubric).
**Legibility-target:** for-orchestrator-synthesis

Under the comment's own definition of "answers" (Claim 7a's rule) the invariant holds: each A line is read by `option()` (GES_SEEN_OPT's, which maps a leading `seen` to keep, `scripts/lib/git-exec-state.sh:132`), and `ges_baseline` declines on the first A line that is not keep (:190-191). In the natural reading of "a line that answers", it does not: the ten shapes in Claim 5b write the baseline end to end. Precise version: "per line that starts `ID:` (after an optional `- `), matches the label rule, or names ID".

**Evidence:** `scripts/lib/git-exec-state.sh:124-128`, `scripts/lib/git-exec-state.sh:132-133`, `scripts/lib/git-exec-state.sh:185-194`; `.../fc-r3/logs/e2e-shapes.txt`

---

## Claim 8: "OPTION_AWK with one more word ... GES_SEEN_AWK is ANSWER_AWK on it. Empty when either is not in the shape this builds on." (with LABEL_AWK now inside ANSWER_AWK)

**Location:** `scripts/lib/git-exec-state.sh:129-134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the construction and guard at 0b5479ec, where ANSWER_AWK is `$OPTION_AWK$LABEL_AWK` plus its body; does not establish the guard catches every future reshaping of ANSWER_AWK.
**Legibility-target:** for-orchestrator-synthesis

`GES_SEEN_AWK="$GES_SEEN_OPT${ANSWER_AWK#"$OPTION_AWK"}"` (:133) strips only the OPTION_AWK prefix, so LABEL_AWK and the body follow GES_SEEN_OPT: one `label_text`, one `option`, one `option0`. The guard `[[ "$ANSWER_AWK" == "$OPTION_AWK"?* ...` (:134) still holds because `scripts/lib/dev-cycle-read.sh:1201` is `ANSWER_AWK="$OPTION_AWK$LABEL_AWK"'...`. The entry program `"$FENCE_AWK$GES_SEEN_OPT$LABEL_AWK$GES_ENTRY_AWK"` (:187) also defines `label_text` once. Executed: all 12 cases of `test/scripts/git-exec-state.bats` pass at 0b5479ec, including case 6 (`seenx` declines, `Seen, thanks` accepts), and the awk probes read the first answer `seen` as keep through GES_SEEN_AWK with no awk error.

**Evidence:** `scripts/lib/git-exec-state.sh:132-134`, `scripts/lib/git-exec-state.sh:187-188`, `scripts/lib/dev-cycle-read.sh:1201`; command `timeout 600 bats test/scripts/git-exec-state.bats`, cwd `.../fc-r3/head`, exit 0, `.../fc-r3/logs/ges-head.txt`, `.../fc-r3/logs/ges-head.ts`

---

## Claim 9: LABEL_AWK's label_text is behaviourally identical to ANSWER_AWK's inline extraction at 1681d9e4, including the no-colon case (skip the line and keep looking); every ANSWER_AWK consumer still gets a working program (commit 0b5479ec: "ANSWER_AWK's behaviour is unchanged")

**Location:** `scripts/lib/dev-cycle-read.sh:1201-1237`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ANSWER_AWK's output, old against new, and the four consumers' use of it (check_answer, board-collect.sh, questions.sh, build-loop.sh with `id=Q-`); does not establish anything about the copied label regexes in build-loop.sh beyond the count test.
**Legibility-target:** for-orchestrator-synthesis

Static: the old code assigned `rest` from the same three branches and did `else next`; the new `if ((rest = label_text(line)) == "\n") next` (:1228) is the same, since an awk record holds no newline, so label_text never returns "\n" for real text. The old globals `c d e inbold` are now locals of label_text; grep finds no other use of them in ANSWER_AWK or in any program concatenated after it. Executed: 616 generated lines (22 label shapes × 14 texts × 2 prefixes), each placed before a fallback `- **Answer:** [3]` line in an ANSWERED entry, give identical output with the 1681d9e4 lib and the 0b5479ec lib; 172 of them read `done`, i.e. the line was skipped and the fallback read, which is the no-colon path. Consumers concatenate only `"$FENCE_AWK$ANSWER_AWK"` (`scripts/lib/dev-cycle-read.sh:1428`, `scripts/lib/board-collect.sh:104`, `scripts/questions.sh:975`, `scripts/build-loop.sh:3007`, the last with `-v id=Q-`), so none defines `label_text` twice; their suites pass (Claim 2). The label-regex count test (`test/scripts/build-loop-orchestrator.bats:1207-1209`) still finds `/^\*\*answer(:|ed| \()/` once in the lib (:1227) and passes in the suite run.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1189-1237`, `git show 1681d9e4:scripts/lib/dev-cycle-read.sh` (lines 1205-1222), `scripts/lib/board-collect.sh:104`, `scripts/questions.sh:975`, `scripts/build-loop.sh:3007`, `test/scripts/build-loop-orchestrator.bats:1207-1209`; command `timeout 300 bash run.sh <lib>` for both libs then `diff old.txt new.txt` (prints IDENTICAL), cwd `.../fc-r3/cmp`, exit 0, 2026-12-10; `.../fc-r3/cmp/old.txt`, `.../fc-r3/cmp/new.txt`

---

## Claim 10: "Caller: dev-cycle.sh after git_harden; uses check_answer, OPTION_AWK, LABEL_AWK, ANSWER_AWK, answers_index (ANS_BAD, ANS_WHY), isanswers, nul_list, main_file (FILE_OUT, FILE_WHY), main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)."

**Location:** `scripts/lib/git-exec-state.sh:8-10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reader-lib functions and globals the lib's code names directly; does not cover helpers reached only through them (entry_why, oddwhy) or awk functions (fence, option, label_text) supplied by the listed programs.
**Legibility-target:** for-orchestrator-synthesis

Every function and upper-case global defined in `scripts/lib/dev-cycle-read.sh` was grepped as a word in lines 11 onward of the lib (paraphrased — no quote available because the claim covers absence of code: a scripted grep over every defined name). The hits are exactly the listed thirteen, plus `ANSWERS_FILE_AWK`, which appears only in a comment (`scripts/lib/git-exec-state.sh:136`: `(ANSWERS_FILE_AWK's HINT rule; none`), not in code.

**Evidence:** `scripts/lib/git-exec-state.sh:8-10`, `scripts/lib/git-exec-state.sh:136`; name list `.../fc-r3/names.txt`

---

## Claim 11: "One answers file, for ID: ... any other line naming ID in any case (`**ID:** no`, `q-001: [2]`, a note on another question) reads "mentioned"."

**Location:** `scripts/lib/git-exec-state.sh:135-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GES_FILE_AWK's `ID:` rule, its bare-line pending rule and the upper-cased mention scan; does not establish ID matching when the ID itself is not upper case (dev-cycle.sh only accepts `^Q-[0-9]+$`, so it always is).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/git-exec-state.sh:146-147
index(t, id ":") == 1 { r = substr(t, length(id) + 2); if (r ~ /^[ \t]*$/) pend = NR; else print NR "\t" option(r); next }
{ s = toupper($0); while (match(s, /Q-[0123456789]+/)) { ... print NR "\tmentioned"; next } ... } }
```
Executed against both libs: only four outputs differ, each a new `mentioned` for a lower-case `q-001` line (`q-001: [2]`, `q-001: seen`, `q-001:` then `[2]`, `see Q-0010 and q-001`); the `Q-001:` lines, the bare-line pending reads (`drop` via the next line, `unrecognized` before another `Q-NNN:` or at the end) and fenced lines read as before. Note that `q-001: seen` in an answers file now declines too, which is the fail-closed side. The ID comes from `scripts/dev-cycle.sh`'s `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]]`.

**Evidence:** `scripts/lib/git-exec-state.sh:140-148`, `scripts/dev-cycle.sh` (the `--git-exec-baseline)` case); `.../fc-r3/logs/fileprobe-head.txt`, `.../fc-r3/logs/fileprobe-d3.txt`

---

## Claim 12: "ges_objection ID: the first answers-file line on main that answers or names ID other than seen, [1] or keep, as "PATH:LINE reads READING" (exit 0); nothing when there is none (exit 1); exit 2, printing why, when a file cannot be read. Every answers file, with no Opened: window"

**Location:** `scripts/lib/git-exec-state.sh:149-152`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three exits and the windowless walk over `docs/human-author/` on MAIN_SHA; does not establish isanswers' file-name rule.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/git-exec-state.sh:154-164` returns 2 on `answers_index` failure, on a non-empty `ANS_BAD`, on a failed listing or `main_file`; prints `'%s:%s reads %s\n'` and returns 0 on the first reading other than keep; else returns 1. No date filter appears in the loop. Bats case 7 (wrong `Opened:` 2099-01-01 still declines; the fault half refuses) passes at 0b5479ec.

**Evidence:** `scripts/lib/git-exec-state.sh:153-165`, `test/scripts/git-exec-state.bats:142-160`; `.../fc-r3/logs/ges-head.txt`

---

## Claim 13: "ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit ..., every line in the entry (GES_ENTRY_AWK) and in every answers file that answers or names ID reads seen, [1] or keep (Q-434 [2]; an entry with no answer line declines), and its one hash line is the current hash."

**Location:** `scripts/lib/git-exec-state.sh:166-170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of checks in ges_baseline and that each named condition gates the write, with "answers or names" meaning the two readers' rules (Claims 7a, 11); does not establish that every objection an owner might write is one of those lines (Claim 5b's shapes are not, and the baseline is written).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/git-exec-state.sh:177-206`: check_answer's reading gates (:177-184); per questions file, the first A line not keep declines (:190-191); the first answer through GES_SEEN_AWK must be keep, else a missing answer reads `unrecognized` and declines (:193-194; bats case 6, "marked ANSWERED with no answer line", passes); ges_objection (:195-197); exactly one hash (:198-200); hash equal to the fresh snapshot (:201-203); then the atomic write (:204-205). The "(GES_ENTRY_AWK)" parenthetical ties "every line in the entry" to that reader's rule, which is why the verdict holds; Claim 7b records the natural-reading gap.

**Evidence:** `scripts/lib/git-exec-state.sh:175-207`; `.../fc-r3/logs/ges-head.txt`

---

## Claim 14: "file one `you: fyi` entry quoting the records, with the hash line on its own line outside any fence (the baseline mode reads no fenced line) and its ID only in its heading (a body line naming it, or one starting like an answer label, declines)"

**Location:** `skills/dev-cycle/SKILL.md:448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the filer's instruction against the entry reader; does not establish that a body or label line reading seen, [1] or keep declines (it does not, which is how the owner's own answer line passes).
**Legibility-target:** for-author

The hash is read only outside fences (`scripts/lib/git-exec-state.sh:119`: `fence($0) { next }` precedes the hash rule at :123). A body line naming the ID reads `mentioned` (:128) and a label line reads its text (:126-127); either declines unless that text reads keep (:190). For the filer's own lines (records, prose) the parenthesis is right; the qualifier is in the Scope field.

**Evidence:** `skills/dev-cycle/SKILL.md:448`, `scripts/lib/git-exec-state.sh:117-128`, `scripts/lib/git-exec-state.sh:190`

---

## Claim 15: "--git-exec-baseline  write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the default branch with the current hash. One line, exit 0"

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mode's gate and its one-line, exit-0 output for refusals and declines; does not establish the "seen, [1] or keep" condition beyond the readers' line rules (Claim 5b).
**Legibility-target:** for-orchestrator-synthesis

The mode sources the lib and runs `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (dev-cycle.sh's `--git-exec-baseline` branch after `main_by_name`); a missing lib prints `refuse baseline: ...` and `exit 0`. ges_run prints a refusal line on a death and returns 0 (`scripts/lib/git-exec-state.sh:209-211`). Bats cases 6, 7 and 9 assert `status` 0 and one-line outputs, and pass.

**Evidence:** `scripts/dev-cycle.sh` (header lines 91-92 and the `--git-exec-baseline` dispatch), `scripts/lib/git-exec-state.sh:209-211`; `.../fc-r3/logs/ges-head.txt`

---

## Claim 16: Commit 0b5479ec: "Bats case 7 covers the twelve A15 shapes, the lowercase answers-file line and a positive (prose and a quoted seen label accept); it fails against the dispatch-3 lib." and "(362 cases across its suites pass)"

**Location:** `git show 0b5479ec` (message body)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case's content, its failure with the 1681d9e4 libs swapped in, and the 362-case run; does not establish that case 7 would fail on each A15 shape individually (it stops at the first failure, the A16 line).
**Legibility-target:** for-orchestrator-synthesis

`test/scripts/git-exec-state.bats:208-209` lists twelve shapes, :200 the lower-case line (`obj 'q-001: [2]'`), :214-217 the positive. With the 1681d9e4 libs, case 7 fails at `obj 'q-001: [2]'` with `baseline written: 9665…` and the other eleven cases pass; at 0b5479ec all twelve pass. Separately, eleven of the twelve A15 shapes accept at awk level with the 1681d9e4 libs (Claim 7a), so the shape loop would fail there too. The five reader suites ran 362 ok, 0 not ok at 0b5479ec.

**Evidence:** `test/scripts/git-exec-state.bats:191-224`; command `timeout 600 bats test/scripts/git-exec-state.bats`, cwd `.../fc-r3/d3`, exit 1, 2026-12-10, `.../fc-r3/logs/ges-d3.txt`, `.../fc-r3/logs/ges-d3.ts`; `.../fc-r3/logs/readers.txt`

---

## Claims Requiring Attention

### Mostly Accurate
- **Claim 5b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:129`): the residual's example (bare prose) understates the unread class. Executed end to end, a `seen` entry with a later `**Answers:** [2]`, `1. **Answer:** [2]`, `#### Answer: [2]`, `Answered on 12-9: [2]`, `~~Answer: [2]~~`, `**Reply:** [2]`, `| Answer | [2] |`, `Q‑001: [2]` (non-ASCII hyphen) or `**Answer:** seen — no wait, revert` still writes the baseline. Name these in the residual.
- **Claim 7b** (`scripts/lib/git-exec-state.sh:111, 114-115`): "per line that answers or names ID ... anything but seen, [1] or keep declines" holds only for the reader's own label rule; say "per line that starts `ID:`, matches the label rule, or names ID".
- **Claim 1 / Claim 7a** (`docs/working/research-2026-12-07-git-exec-state-c2.md:39`, `scripts/lib/git-exec-state.sh:112-113`): "a parenthesis allowed before it" understates the regex, which allows any non-letter text before the colon (`Answered 12/9: [2]` is read). This is on the declining side.
- **Claim 3** (`docs/working/research-2026-12-07-git-exec-state-c2.md:43`): "always declines" needs "unless the line reads seen, [1] or keep".

## Goal-Alignment Note

Dispatch 4 set out to close A15 to A18: an owner objection after a `seen` answer must decline. The bold-label extraction moves into one shared function without changing ANSWER_AWK. At 0b5479ec all four named fixes hold. All twelve A15 shapes and the A16 lower-case line now decline, and eleven of the twelve shapes went through with the dispatch-3 libs. ANSWER_AWK's output is identical on a 616-line differential. The GES_SEEN_AWK construction still builds one `label_text`. ANS_WHY is in the header. The 699 tally uses pr-prep's own method. The code comments now state the reader's narrow rule accurately, apart from understating the regex, on the safe side.

The pattern the brief describes is still there, though. Every amber since dispatch 2 has been a new owner-text shape that one reader parses more loosely than another. Here the entry reader stays a grammar, and probing past bats case 7 found ten more shapes that write the baseline. Several are ordinary Markdown an owner might type under a `seen` line: a numbered list item `1. **Answer:** [2]`, a plural `**Answers:**`, `Answered on 12-9: [2]`, or a heading `#### Answer: [2]`. Also, `seen — no wait, revert` on the answer line itself reads keep under the shared option rule, which is documented but probably not what the owner means. None of these contradicts a comment as written, because the comments define "answers" narrowly. But the Residuals sentence gives only a bare-prose example, so a reader would take the gap to be smaller than it is. Whether to widen the reader again (for example, decline on any non-blank body line after the first answer that is not the hash or a known header field) or to accept and name the residual is a design call for the rubric, not a fact-check finding.
