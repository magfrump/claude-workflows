# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter (branch `feat/git-exec-state-answer-filter`)
**Commit:** dffa3867
**Scope:** full branch against `refs/heads/main`: `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (14 files), plus the eight 2026-12-15 rows of `docs/reviews/override-log.md` for this branch, the Status and Author-note cells of `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md`, and the commit messages of `refs/heads/main..HEAD`
**Checked:** 2026-12-15
**Total claims checked:** 54
**Summary:** 43 verified, 5 mostly accurate, 1 stale, 3 incorrect, 2 unverifiable

Hallucination log `docs/reviews/hallucination-patterns.md` was read first. No claim here matches a logged pattern, and no Incorrect verdict below is a fabricated symbol, API or flag, so the log gets no new entry.

Execution logs are in the run's scratch directory, `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p3/fc2/` (written as `FC2/` below). The brief allows this run to write only this report in the worktree, so the logs are not under `docs/reviews/execution-logs/`. Mutations ran on `git archive HEAD` copies under `FC2/m-*`, and the worktree was never changed. Every probe ran under `timeout`. No probe process was left running (`ps` check at the end of the run).

---

## Claim 1: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c ... is its one user, and the launcher never sets it) ... Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:180-191`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers who calls the scan with `tags`, and the claim that untagged records equal tagged records once the two added fields are stripped, on the test repository. It does not establish that the untagged failure *reason* is the same when both `_snap_dotgit_target` and `_snap_dotgit` fail on one embedded `.git`, because the loop now runs the target read first (`cc-exit-scan.sh:1049-1052`). Only the stderr reason could differ, and rc stays 1 either way.

Callers: `devcontainer-config/cc-isolated.sh:954` `git_exec_snapshot "$ws" "$lws"` and `cc-exit-scan.sh:1341` `git_exec_snapshot "$ws" "$lws"` (untagged), and `scripts/lib/git-exec-state.sh:64` `git_exec_snapshot "$ws" "$ws" tags config ...` (the only tagged caller). The mode switch is `[ "${3:-}" != tags ] || _snap_tagon=1` with `[ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' ...` (`cc-exit-scan.sh:1002-1003`). In untagged mode `_snap_tag` keeps its value `-` (paraphrased, no quote available because the tag is assigned at five scattered sites, each guarded by `[ -n "$_snap_tagon" ]` or fed from queues filled with `-`). So `_snap_once` keys every resource as `-|KEY`, one entry per key, as the old per-key sets did. Test "tag mode only adds fields" passed, and so did the misspelt-mode refusal.

Executed: `timeout 600 bats test/scripts/git-exec-state.bats` in the worktree, 2026-12-15T08:04:12Z, exit 0, 12/12 ok.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:180-206`, `:1000-1006`, `:1044-1060`; `devcontainer-config/cc-isolated.sh:954`; `test/scripts/git-exec-state.bats:219-229`; `FC2/bats-ges.txt`

---

## Claim 2: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo." (and the staging lines below it)

**Location:** `devcontainer-config/install.sh:510-512`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the staging into `claude-home/devcontainer-config/` from the committed tree, executed through the two staging tests in a fake repo. It does not establish the files' owner and mode inside a built image, which is the research doc's host `stat` check and has not been run.

`mkdir "$stage/claude-home/devcontainer-config" || exit 1` and `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`install.sh:511-512`). The lib finds the scan at `<lib>/../../devcontainer-config/` (`git-exec-state.sh:13`). Both staging tests passed, including the new assertion that an uncommitted edit to the scan is not staged.

Executed: `timeout 300 bats -f 'install.sh stages' test/cc-isolated-functions.bats` in the worktree, 2026-12-15T08:09Z, exit 0, 2/2 ok.

**Evidence:** `devcontainer-config/install.sh:510-512`; `test/cc-isolated-functions.bats:911-933`; `FC2/other-tests.txt`

---

## Claim 3: The rubric's Fixed rows (A1 to A6, A9 to A13, A15 to A20, C1, C2, C6, C16, C18 to C20; carried R3, A20 to A24 of 2026-12-14; A19 and A20 of 2026-12-09) hold at HEAD as their Status and author notes say (except the two parts split out as Claims 4 and 18)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:19-31,62-81,92-111`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each note's stated fix being present at HEAD. It does not cover A8's note (Claim 4) or the "five of them" count in A20's note (Claim 18). It also does not establish that the notes' design choices are right.

Spot evidence, one per row group:
- R3, A19 (c2): no rule-side reading remains. `grep GES_ENTRY_AWK|GES_ADDED_AWK|GES_FILE_AWK|ges_filed|ges_names|GES_OK_AWK` over `scripts skills test` returns nothing, which also covers A21, A22 and A24. The R3 corpus cases pass (Claim 46).
- A1, A2: the skill line "file one `you: judgment` entry ... `[1] accept` ... `[2] not accepted`" (`skills/dev-cycle/SKILL.md:446`). `ges_decline() { echo "declined: $1, so the state is not accepted"; }` (`git-exec-state.sh:125`), with no "revert or explain".
- A3, A13: the arm reads `"keep $1"|"drop $1"|"done $1") ges_refuse "$b: an answers file answers it (${out/ "$1" / }), and this mode reads only a closed entry"`, and `*) ges_refuse "$b, and its answers file line (...) picks no option ([1] or keep alone accepts)"` (`git-exec-state.sh:144-145`).
- A4: "the pattern of build-loop.sh's approval() without its answers-file acceptance" (`git-exec-state.sh:116`). SKILL.md:447 says "`--approved`'s check without its answers-file acceptance".
- A5, A17: `dev-cycle-read.sh:1368-1371` (Claim 31).
- A6, A18: the tie test catches all six single-list drops (Claim 47).
- A9: "The `*)` arm refuses, naming the ID and saying the line has no known shape" (`research-2026-12-15...md:88`).
- A10: `:227` names the skip rows (rows 1 to 20).
- A11, A16: now the "[1] or keep alone" wording (see Claim 40).
- A12: the test title at `git-exec-state.bats:230`.
- A15: decline cases assert the word, `d) [[ "$rule" == "declined: Q-001's answer on the default branch reads ${ca% Q-001} to --check-answer, not keep"* ]]` (`git-exec-state.bats:58`).
- A19: SKILL.md:447 "a 7c entry needs no `Applied:` line" and "Any other word (`done`, or `unrecognized`: ...)".
- C1: `research-2026-12-15...md:14` "four awk programs ... seven functions", checked against a51fee8b's lib (`GES_OK_AWK`, `GES_ENTRY_AWK`, `GES_ADDED_AWK`, `GES_FILE_AWK`; `ges_entry`, `ges_at`, `ges_filed`, `ges_files`, `ges_refuse`, `ges_decline`, `ges_baseline`).
- C2: "OPEN: run `--check-answer Q-NNN`, act on a `from PATH:LINE` reading as below".
- C6, C20: "`git config --show-origin --list`, run on the host" (SKILL.md:446), and the `*)` arm flattens a multi-line reading with `out="${out//$'\n'/ }"` (`git-exec-state.sh:141`).
- C16: override rows name functions (Claims 6 to 11).
- C18: "A `refuse baseline:` line that names an answers file line ... goes in the record and the final message" (SKILL.md:447).
- C19: the dev-cycle comment carries no cost figure (`dev-cycle.sh:433`).

Executed: the test runs of Claims 46, 47 and 49.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:19-31,62-81,92-111`; `scripts/lib/git-exec-state.sh:116,125,141-145`; `skills/dev-cycle/SKILL.md:446-447`; `test/scripts/git-exec-state.bats:58,230`; `FC2/bats-ges.txt`

---

## Claim 4: A8 author note: "The digest prints `Section 7c took N s.` after the section, with a comment giving the per-repository cost."

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:69`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the comment beside the timing line at HEAD. It does not affect the timing line itself, which exists and prints (Claim 29).
**Kind:** doc only (rubric cell), `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:69`

The comment at HEAD is `# Shown because the scan's walk of the checkout is most of a digest's time.` (`scripts/dev-cycle.sh:433`) and gives no per-repository cost. Fix round 2 (84d52584) removed the figure, which row C19's own note records: "the digest comment gives the reason without a cost figure" (rubric `:110`). A8's note still describes the round-1 comment. The cell should say the comment gives the reason, as C19 says.

**Evidence:** `scripts/dev-cycle.sh:429-434`; rubric `:69`, `:110`

---

## Claim 5: Override row (A7): "The formats GES_PERL parses are now held by tests (the loop-worktrees test, and a link-target assertion in the first-run test)"

**Location:** `docs/reviews/override-log.md:1136`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the existence of both assertions, which pass at HEAD. It does not establish that every attribute format GES_PERL parses is pinned: the `commondir-file` attribute regex and the hooks `missing` value are pinned only indirectly, through test 3's "unchanged".

First-run test: `[[ "$output" == *"hooks/pre-push  link -> #"*" file "* && "$output" != *"hook.sh"* ...` (`git-exec-state.bats:66`). Loop-worktrees test: `[[ "$output" == *"unchanged: "* ...` after adding and removing worktrees (`:123-127`), which fails if the layout drop stops matching the scan's records.

**Evidence:** `test/scripts/git-exec-state.bats:66,118-129`; `FC2/bats-ges.txt`

---

## Claim 6: Override rows (C3, C5): "The usage line now marks it as the one mode that writes"; "the baseline mode is the lib's only writer"

**Location:** `docs/reviews/override-log.md:1137-1138`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** "Only writer" covers persistent files (the baseline in the common git dir). The lib also writes temp files under `ges_run`'s private TMPDIR (`ges_snapshot`'s `$1.raw`/`.why`/`.kept`, `ges_split`'s four files), and those are removed.

`#        scripts/dev-cycle.sh --git-exec-baseline Q-NNN   (the one mode that writes: section 7c's baseline)` (`dev-cycle.sh:15`). The only persistent write is `mv -f -- "$t" "$b"` in `ges_baseline` (`git-exec-state.sh:155`). The test "writes only its own file" hashes every file under `.git` and `$HOME` before and after (`git-exec-state.bats:252-256`), and it passed.

**Evidence:** `scripts/dev-cycle.sh:15`; `scripts/lib/git-exec-state.sh:154-155`; `test/scripts/git-exec-state.bats:252-256`; `FC2/bats-ges.txt`

---

## Claim 7: Override row (C8): "mawk exits 2 on a failed write or close, so a full TMPDIR in `ges_split` prints NOT checked"

**Location:** `docs/reviews/override-log.md:1139`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers mawk 1.3.4 20200120 (this sandbox's `/usr/bin/awk`) and the caller's handling of a non-zero `ges_split`. It does not cover another awk (gawk, busybox) installed as `awk`.

Executed in `FC2`, 2026-12-15T08:07Z: `awk 'BEGIN{print "x" > "/dev/full"}'` exited 2 ("close failed ... No space left on device"), and the same with an explicit `close()` exited 2. The caller is `ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }` (`git-exec-state.sh:100`), and the first-run path does the same at `:92`. Test 12 (an awk that exits 2 on the split program) prints NOT checked and passed.

**Evidence:** `scripts/lib/git-exec-state.sh:72-78,92,100`; `test/scripts/git-exec-state.bats:309-317`; command output in this run's transcript (the two exit codes, quoted above)

---

## Claim 8a: Override row (C9): "the corpus passes 150 cases, where the test now refuses"; the file "is tagged `fast`"

**Location:** `docs/reviews/override-log.md:1140`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counter and the refusal. It does not establish run time (Claim 8b).

`[ "$NT" -le 150 ] || { echo "the corpus has $NT cases: move this test to its own file"; return 1; }` (`git-exec-state.bats:217`). `NT=$((NT + 1))` runs once per `both` call (`:50`). `# @category fast` (`:2`). Measured NT at HEAD: 116 (Claim 17).

**Evidence:** `test/scripts/git-exec-state.bats:2,50,215-217`; `FC2/corpus-log-116.tsv`

---

## Claim 8b: Override row (C9): "The differential test takes 47 to 52 s of its file's about 90 s"

**Location:** `docs/reviews/override-log.md:1140`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Timing depends on the host. This run measured lower figures and cannot reproduce the reviewer's environment.

Measured here: the whole file took 70 s (08:04:12Z to 08:05:22Z, `FC2/bats-start.txt`), and the differential test alone took about 30 s (08:06:19Z to 08:06:49Z, `FC2/probes.txt`). The row's figures may be right for the reviewer's run. A verdict needs the same host under the same load.

**Evidence:** `FC2/bats-start.txt`, `FC2/probes.txt`

---

## Claim 9: Override row (C10): "0.13 s over 40 records beside a 7 s scan"

**Location:** `docs/reviews/override-log.md:1141`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this checkout today, with a warm cache. The figure will grow with the record count, as the row says.

Executed in the worktree, 2026-12-15T08:11Z: `timeout 60 bash -c 'source scripts/lib/dev-cycle-read.sh; ROOT_REAL="$(pwd -P)"; source scripts/lib/git-exec-state.sh; TIMEFORMAT="%3R s"; time ges_recorded'` printed `0.138 s`, rc 1 (no record holds a hash line yet). `ls docs/working/cycles/cycle-*.md | wc -l` gave 40. The digest's 7c took 6 s of 7.3 s (Claim 29).

**Evidence:** `scripts/lib/git-exec-state.sh:112`; output quoted above (in this run's transcript)

---

## Claim 10: Override row (C11): "the directory is made inside the function and removed on every return"

**Location:** `docs/reviews/override-log.md:1142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `ges_run`'s returns. A signal that kills the shell is the acknowledged leak.

`d="$(mktemp -d)" || { echo "$w no temp dir"; return 0; }; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` (`git-exec-state.sh:160`, all of `ges_run` `:159-161`, read). The only return before `rm` is the one where no directory was made.

**Evidence:** `scripts/lib/git-exec-state.sh:158-161`

---

## Claim 11: Override row (A14): "A later `[2]` does refuse"

**Location:** `docs/reviews/override-log.md:1143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a `Q-NNN: [2]` answers-file line against a recorded `[1]` inside the entry's date window, and the edit of the closing line itself. It does not cover a `[2]` in a shape `check_answer` does not read (`**Q-001:** [2]`, lower case): those write (corpus cases 54 to 63 in `FC2/corpus-log-116.tsv`), as the row's residual says.

Corpus cases "a file line that reads another option" (r) and "the file line changed after the close" (r) passed (`git-exec-state.bats:196,214`). An extra case run here, "older answers file with another option", printed `refuse baseline` against `skip Q-001: its entry in docs/working/questions.md reads keep but docs/human-author/answers-11-1-26.txt:1 reads drop` (`FC2/extra-log.tsv`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1485`; `test/scripts/git-exec-state.bats:196,214`; `FC2/extra-run2.txt`, `FC2/extra-log.tsv`

---

## Claim 12: "For the dev cycle": "file the entry (a `you: judgment` entry with `[1] accept` and `[2] not accepted` since section 9's route design ...) and, once answered, run the baseline mode with its ID (the skill's step 0.4 lines)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the route and the step reference. The host checks in `:135-145` were not run.

The 7c lines sit under `### 0. Start and digest` (SKILL.md:277), item `4. **The digest**` (SKILL.md:440). The route is as stated at SKILL.md:446.

**Evidence:** `skills/dev-cycle/SKILL.md:277,440,446`

---

## Claim 13: Section 8 note: "Its rule, its residuals and the code it describes (`GES_ENTRY_AWK`, `GES_ADDED_AWK`, `GES_FILE_AWK`, `ges_filed`) are no longer in the lib."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:169`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four symbols named. It does not re-check the four statements the note says are left as written.

`grep -rn 'GES_ENTRY_AWK\|GES_ADDED_AWK\|GES_FILE_AWK\|ges_filed\|ges_names\|GES_OK_AWK' scripts skills test` returned no lines (paraphrased, no quote available because the claim is about the absence of code).

**Evidence:** `scripts/lib/git-exec-state.sh:1-161`

---

## Claim 14: Section 9, "The rule" and "The property ... holds by construction ... The lib reads no line of the questions files or the answers files itself. The differential test ... asserts the stronger two-way form"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:225-233`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the one-way property (write implies `keep ID` printed in the same process), checked over 116 + 8 cases and two widening mutations, and the two-way form under a pinned heading. Not established: (a) the "only if" direction when the heading is not pinned. An uppercase-hex heading prints `keep` and refuses, which is a narrowing, and the corpus helper always pins lowercase. (b) Identity between the in-process call (inside `ges_run`'s subshell, where `set -e` is inactive because the subshell sits in a `||` list) and the `--check-answer` process (`set -e` active). No input found here makes them differ, and the reader lib states that `check_answer` "reaches no need_root ... and set -e need not hold" (`dev-cycle-read.sh:39-41`). (c) Main moving between two separate runs.

Write path: the only `mv` follows `case "$out" in "keep $1") ;;` and every other arm `return`s (`git-exec-state.sh:133-147`, all of `ges_baseline` `:130-157`, read). The lib names no questions or answers path (paraphrased, no quote available because the claim is about absence: `grep -n 'questions\|human-author\|answers-' scripts/lib/git-exec-state.sh` matches only comments and message text).

Executed:
1. The corpus with per-case logging (a scratch copy of the test with `DC` pinned to the worktree): `timeout 400 bats -f 'accept rule is a filter' FC2/count.bats`, cwd `FC2`, 2026-12-15T08:12:06Z, exit 0. 116 cases: 64 `baseline written`, 39 `declined`, 13 `refuse baseline`, and every written case has `--check-answer` = `keep Q-001`.
2. Eight extra cases (CRLF file, no Opened:, executable answers file, entry in both files, label `keep` then `Q-001: [2]`, `1 yes`, `keep it`, an older-dated answers file with `[2]`): `timeout 300 bats FC2/extra.bats`, 2026-12-15T08:10Z, exit 0, with no write unless `keep`.
3. Mutation "widen": `"keep $1"|"unrecognized $1") ;;`. The differential test failed with `seen, then: 1. **Answer:** [2]: written, but --check-answer: unrecognized Q-001`.
4. Mutation "open" (candidate 11, `answer_word` applied before the case): it failed at `an open entry a file answers seen: want r, got: declined: ...`. That failure came from the pinned word, not from the property check, because the `[1]` file case comes later in the corpus.

**Evidence:** `scripts/lib/git-exec-state.sh:130-157`; `test/scripts/git-exec-state.bats:49-60,147-218`; `FC2/corpus-log-116.tsv`, `FC2/count-run3.txt`, `FC2/extra-run2.txt`, `FC2/extra-log.tsv`, `FC2/probes.txt`

---

## Claim 15: "The messages state what was read and never what the cycle does next"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:288`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the four outcome messages of `ges_baseline`. It does not judge whether the directive is a good message.
**Kind:** doc claim about contract (runtime message) text, `docs/working/research-2026-12-07-git-exec-state-c2.md:288`; the same claim is in the lib comment (Claim 38)

One message prescribes the next action: `echo "changed again: the state now hashes to $h, not the $w in $1's heading; file a new entry"` (`scripts/lib/git-exec-state.sh:153`). The test asserts the prefix (`git-exec-state.bats:247`). Fix: drop "; file a new entry" from the message (the skill already routes `changed again:` to "file a new entry under the heading the section now prints", SKILL.md:447), or drop "never" from the doc and the comment.

**Evidence:** `scripts/lib/git-exec-state.sh:153`; `skills/dev-cycle/SKILL.md:447`; `test/scripts/git-exec-state.bats:247`; `FC2/bats-ges.txt`

---

## Claim 16: "Where a range-line reader would touch this rule": "The rule touches `check_answer` at two points only ... If it adds a new printed shape for an answered entry, `ges_baseline`'s last case arm refuses it as a line in no known shape."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two touch points and the `*)` arm. A new shape that `answer_word` also maps (`OPTION ID from ...`) goes to the answers-file refusals, not to "no known shape". Both refuse.

`ges_baseline` reads only `$out` and `$ANSWER_HEADING` from the reader (`git-exec-state.sh:133,148`). For an unknown shape, `answer_word` returns the line unchanged and the arm `"$out") ges_refuse "--check-answer printed a line in no known shape for $1"` fires (`:140-143`).

**Evidence:** `scripts/lib/git-exec-state.sh:130-150`; `scripts/lib/dev-cycle-read.sh:1414-1416`

---

## Claim 17: Residual counts: "at 6c96f1b8, 64 of its 114 cases write a baseline, 39 decline and 11 refuse, and 44 of the 64 carry other text beside an accept word (41 from the loop over the shapes ...; R3's prose objection before `Q-001: [1]`; and the two cases with the text on the answer's own line ...). The review's fix round adds two refusing cases ..., 116 in all."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts at HEAD (116 cases: 64 written, 39 declined, 13 refused = the 6c96f1b8 figures + 2 refusals) and the 41 + 1 + 2 = 44 sources. Not re-run at 6c96f1b8 itself. The "five" sub-count is Claim 18.

From `FC2/corpus-log-116.tsv` (Claim 14, run 1): `cut -f3 | sort | uniq -c` gives 64 / 39 / 13. 41 written cases are from the shapes loop (the `[1], then:` and `, then [1]` labels). Plus `R3: No, revert this., a two-commit move, Q-001: [1]` and `Q-001: [1], but revert it` / `Q-001: keep, but revert it` gives 44.

**Evidence:** `test/scripts/git-exec-state.bats:154-163,179`; `FC2/corpus-log-116.tsv`

---

## Claim 18: "... 41 from the loop over the shapes, of which five carry `seen` or another question's line and the rest an objection" (and rubric A20's note: "five of them not objections")

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count of the 41 written loop cases. Five is right as a count of shapes, not of cases.
**Kind:** doc only, `docs/working/research-2026-12-07-git-exec-state-c2.md:313` (and `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:81`)

Five shapes carry `seen` or another ID (`seen, but revert it`, `Q-001: seen, but revert it`, `seenx`, `- **Answer:** seen`, `Q-002: seen`), but eight of the 41 written cases carry them. All five write after `[1]`. Three write before `[1]` (`seen, but revert it`, `seenx`, `Q-002: seen`), while `Q-001: seen, but revert it` and `- **Answer:** seen` become the first answer line and decline (written-case list in `FC2/corpus-log-116.tsv`, rows labelled `[1], then:` and `, then [1]`). Precise version: "of which eight (five shapes) carry `seen` or another question's line".

**Evidence:** `test/scripts/git-exec-state.bats:150-158`; `FC2/corpus-log-116.tsv`

---

## Claim 19: Section 9 Size: "Measured in the review section of `docs/working/research-2026-12-15-git-exec-state-answer-filter.md` (`git diff --numstat refs/heads/main -- . ':!docs'`)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:322`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers whether the cited section holds a measurement. The size itself is in Claim 50.
**Kind:** doc only, `docs/working/research-2026-12-07-git-exec-state-c2.md:322`

The cited section is a placeholder: `## Review` then `(filled in by the review-fix loop)` (`research-2026-12-15-git-exec-state-answer-filter.md:119-121`), and no other line of that doc gives a measured size (its `:65` is an estimate, "about 650"). Measured here: 699 code lines at HEAD (Claim 50). Fix: give the figure (699 at 84d52584 and HEAD), or fill in the Review section.

**Evidence:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:65,119-121`

---

## Claim 20: "Superseded (2026-12-15): the added-lines rule this doc records never reached the default branch. The owner's Q-459 [3] replaced it with a filter on the answer reader"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Q-459's answer and option text. "Never reached the default branch" was checked as: none of the removed symbols is on `refs/heads/main`'s copy of the lib (the lib does not exist on main).

`Q-459: [3] (from docs/human-author/answers-12-14-26.txt:1)`, with option `| **[3] pause for redesign** | Rebuild the rule as a filter on `--check-answer` in a new brief |` (`docs/working/questions-archive.md`, entry `### Q-459 · blocked-2026-12-09-git-exec-state-accept-rule-2` at :14537).

**Evidence:** `docs/working/questions-archive.md:14537-14560`

---

## Claim 21: "What exists": "257 lines at the carry-over commit a51fee8b ... Lines 109 to 253 are the added-lines rule: four awk programs ... and seven functions"; "`git-exec-state.sh:217-224`"; "`scripts/build-loop.sh:1990-2009`"; "`skills/dev-cycle/SKILL.md:445-448`"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:14-19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers line counts and ranges at the commits named (a51fee8b, and HEAD for the build-loop and skill ranges).

`git show a51fee8b:scripts/lib/git-exec-state.sh | wc -l` gives 257. Line 109 is `# The accept rule (brief 2026-12-09-...` and line 253 closes `ges_baseline`. Lines 217-224 hold the case arm that let `keep|done|drop|unrecognized` and two conflict skips through. `approval() {` is at `build-loop.sh:1990` and its `}` at `:2009`. The 7c lines are SKILL.md:445-448.

**Evidence:** `git show a51fee8b:scripts/lib/git-exec-state.sh` (lines 109-253); `scripts/build-loop.sh:1990-2009`; `skills/dev-cycle/SKILL.md:445-448`

---

## Claim 22: "`--git-exec-baseline` prints one line and exits 0: ... (`scripts/dev-cycle.sh:91-92`; the skill reads those words)"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the line reference only. The behaviour is Claim 27.
**Kind:** doc only, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`

At HEAD, `:91-92` hold the mode's description ("write section 7c's baseline ... (section 7c prints it).") and the one-line, exit-0 outcome list is at `:93-94` ("One line, exit 0: ..."). The range was right before fix round 2 lengthened the entry. It should cite `:91-94`.

**Evidence:** `scripts/dev-cycle.sh:91-94`

---

## Claim 23: Failure-modes table: "The `*)` arm refuses, naming the ID and saying the line has no known shape"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:88`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the arm's message. The line itself is not printed.

`"$out") ges_refuse "--check-answer printed a line in no known shape for $1" ;;` (`git-exec-state.sh:143`).

**Evidence:** `scripts/lib/git-exec-state.sh:140-146`

---

## Claim 24: "For the dev cycle": Q-434 [2] ("only `seen`, `[1]` or `keep`") and Q-459 [3] (a filter on `--check-answer`); "the owner passed over 'a judgment entry' in Q-434"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:112,114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the archived entries' recorded answers and options.

`Q-434: [2]`, with options `| **[2] Only `seen`, `[1]` or `keep`** |` and `| **[3] A judgment entry** | Accept or investigate, as a full decision | A decision per change |` (`questions-archive.md`, entry at :13310). Q-459 is as in Claim 20.

**Evidence:** `docs/working/questions-archive.md:13310-13336,14537-14560`

---

## Claim 25: Scan cost: "7 to 9 s warm and 19.75 s on a cold cache on this checkout (77 `.git` entries at 70 to 90 ms each; sections 1 to 7b take 1.4 s), and each worktree or cloned repo adds about 0.1 s"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:115`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** One warm run, partly consistent. The cold-cache figure, the `.git` count and the per-repo increment were not reproduced.

Executed in the worktree, 2026-12-15T08:07:21Z: `timeout 300 bash scripts/dev-cycle.sh`, exit 0, `7.301 total`, with `Section 7c took 6 s.`. That leaves about 1.3 s for the rest, consistent with "1.4 s". It ran while a bats probe was also running.

**Evidence:** `FC2/digest-out.txt`, `FC2/digest-time.txt`

---

## Claim 26: build-loop.sh header: GATE_CODE also covers "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:573-578`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the header against the lib's regex.

`GATE_CODE='...|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`dev-cycle-read.sh:1064`).

**Evidence:** `scripts/build-loop.sh:573-578`; `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 27: Usage: "`--git-exec-baseline` ... One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: Q-NNN's answer ... reads WORD to --check-answer ..." (WORD its drop, done or unrecognized) or "refuse baseline: WHY""; header: "Exit: ... --git-exec-baseline's refusals too; 1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN) ... no default branch"

**Location:** `scripts/dev-cycle.sh:91-96,113-117`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mode's exits after the default-branch check. As the header says, exit 1 is used for bad usage, no default branch, not a git repo, or a missing reader lib. A set-u death prints one stdout line (its stderr message is outside the contract).

Arg check: `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0123456789]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }` (`:147-148`). After that, `ges_ok || { echo "refuse baseline: ..."; exit 0; }` and `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`:418-420`). `ges_run`'s last command is `[[ "$rc" -eq 0 ]] || echo ...`, so it is 0. Every `ges_baseline` arm prints once and returns (Claim 39). In all 116 + 8 corpus cases `bmode` asserted status 0, and every `$output` matched one of the four prefixes (`git-exec-state.bats:42,58`). Test 8 checks exit 1 and "needs one Q-NNN" for `'Q-001 x'`.

**Evidence:** `scripts/dev-cycle.sh:91-96,113-117,146-148,415-421`; `scripts/lib/git-exec-state.sh:130-161`; `FC2/bats-ges.txt`, `FC2/count-run3.txt`

---

## Claim 28: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree"

**Location:** `scripts/dev-cycle.sh:111`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers section 7c's temp directory and the absence of a write in `ges_section`. The earlier sections' single temp file was not re-audited.

`ges_section` has no write outside `$D` (`git-exec-state.sh:85-110`, read whole). The snapshot's `_snap_tmp="$(mktemp -d)"` lands under `ges_run`'s `TMPDIR` (`cc-exit-scan.sh:1022`, `git-exec-state.sh:160`). The walk covers the whole tree (`list="$_snap_tmp/worktree"`, the embedded-repo pass, `cc-exit-scan.sh:1027-1058`). Test 8 confirms that the baseline mode writes only its own file.

**Evidence:** `scripts/lib/git-exec-state.sh:85-110,158-161`; `devcontainer-config/cc-exit-scan.sh:1020-1058`; `FC2/bats-ges.txt`

---

## Claim 29: Section 7c block: "Shown because the scan's walk of the checkout is most of a digest's time." and `Section 7c took N s.`

**Location:** `scripts/dev-cycle.sh:429-434`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The line measures `ges_recorded` plus `ges_run ges_section` in whole seconds (`$SECONDS`, truncated). It is printed only when `ges_ok` loads the lib.

`else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true` then `echo "Section 7c took $((SECONDS - ges_t)) s."; fi` (`:432-434`). The real digest printed `Section 7c took 6 s.` out of 7.3 s (Claim 25 run).

**Evidence:** `scripts/dev-cycle.sh:429-434`; `FC2/digest-out.txt`, `FC2/digest-time.txt`

---

## Claim 30: GATE_CODE comment: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them", and the regex with its pinned copies

**Location:** `scripts/lib/dev-cycle-read.sh:1056-1064`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the regex, the skill's three copies and the tests that pin them.

`source "$GES_SCAN"` (`git-exec-state.sh:20`). The scan sources `cc-gitdir.sh` (tie test, Claim 47). Executed: `timeout 300 bats -f "image-lag paths|eleven checks|0.1|GATE_CODE" test/scripts/build-loop-orchestrator.bats` in the worktree, 2026-12-15T08:09Z, exit 0, 5/5 ok.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1056-1064`; `FC2/other-tests.txt`

---

## Claim 31: check_answer contract: "A bare "keep ID", "drop ID" or "done ID" is an entry marked ANSWERED (row 22), and a line ends " from PATH:LINE" only when the entry is open (row 21; an open entry no file answers prints "open ID")"; rows 21/22 name t20; legend t20; "a caller that reads it (build-loop.sh --approved, lib/git-exec-state.sh's ges_baseline) calls check_answer in its own shell"

**Location:** `scripts/lib/dev-cycle-read.sh:1330-1331,1364-1371,1393`
**Type:** Invariant / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every print site of `check_answer` (`:1422-1491`, read whole). It does not cover `ANSWER_AWK`'s parse of an odd entry, which is the reader's own tested contract.

Bare `keep|drop|done` comes only from `echo "$hit $a"` with `hit` not `open`. The no-Opened branch prints `echo "$hit $a"` only for `hit == open` (`:1450-1455`), so that is `open ID`. At the end, `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi` (`:1491`). `" from "` appears only in that first branch. `ges_baseline` calls it as `check_answer "$1" > "$2/answer"` (`git-exec-state.sh:133`). Legend `#   t20  git-exec-state.bats  the accept rule is a filter on --check-answer` (`:1393`), which matches test 6's title. Executed: `timeout 300 bats -f 'contract' test/scripts/dev-cycle.bats`, 2026-12-15T08:09Z, exit 0, 3/3 ok (the contract-table test included).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1419-1492`; `FC2/other-tests.txt`

---

## Claim 32: Lib header: "The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2)"; "values and path parts with an @ hashed"; "against a baseline in the common git dir that only ges_baseline writes"; "Caller: dev-cycle.sh after git_harden and resolve_main"

**Location:** `scripts/lib/git-exec-state.sh:3-9`
**Type:** Invariant / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the plants tested (hooks pre-commit, post-checkout, reference-transaction, post-index-change, pre-auto-gc; fsmonitor; clean and smudge filters) and the read faults tested. As C15 noted, `core.sshCommand` is not planted. The sandbox runs no network, so transport paths were not exercised.

Tests 10, 11, 12 and 4 passed (`FC2/bats-ges.txt`): a planted marker is not written while unhardened `git status` writes it (`git-exec-state.bats:296-308`); an unreadable config, an unsearchable dir, a missing scan and a set-u death print NOT checked (`:273-295`); no `SECRET` reaches the output or the baseline (`:130-140`). `git_harden` runs at `dev-cycle.sh:157` and `resolve_main` at `:227`, both before `GES_LIB` is sourced at `:415-417`.

**Evidence:** `scripts/lib/git-exec-state.sh:3-9`; `scripts/dev-cycle.sh:157,227,415-417`; `test/scripts/git-exec-state.bats:130-140,273-308`; `FC2/bats-ges.txt`

---

## Claim 33: "By physical path: run through a link to scripts/, a logical ../.. names a dir a session can write."

**Location:** `scripts/lib/git-exec-state.sh:12-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a symlinked `scripts/` directory. A symlinked `scripts/lib/` alone was not tested.

`GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)"` (`:13`). `dev-cycle.sh` computes `SCRIPT_DIR` logically (`cd ... && pwd`, `:120`), so the physical resolution is what matters. Test 10 (a decoy scan beside a link to `scripts/`, never sourced) passed.

**Evidence:** `scripts/lib/git-exec-state.sh:13`; `scripts/dev-cycle.sh:120`; `test/scripts/git-exec-state.bats:274-277`; `FC2/bats-ges.txt`

---

## Claim 34: GES_DATA / GES_PERL comments: data-only keys are "a digest line only, outside the hash and the entry order"; a worktree context is dropped when "it reached only P/commondir holding "../..", P/hooks missing and other missing hooks dirs, and at most one .git file (W/.git) names it"; "Values, URL-like key parts, W paths, link targets, any /-segment with an @ and missing remote paths become #hash"

**Location:** `scripts/lib/git-exec-state.sh:22-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the drop conditions and hashing as coded. The layout test does not check the *kind* of the naming `.git`. The code counts every `F dotgit` record in context P (`if ($f->[0] eq "F" && $f->[1] eq "dotgit") { push @d, $x; next }`, `:41`), not just a `.git` file, so a `.git` symlink naming P drops the same way. That was not executed, and only a non-honest layout would reach it (S1).

Drop test: `$c` needs `commondir-file` at `$p/commondir` with `file MODE h16("../..\n")`, `$h` needs `hooksdir` `missing` at `$p/hooks`, any other record under P sets `$odd`, and `next if $odd || !$c || !$h || @d > 1` (`:39-45`). Data keys: `$seq{...}{$n} = $f->[2] unless $f->[2] =~ /\A(?:$data) /` (`:48`), and `ges_hash() { awk -v re="$GES_ALLOW" '$0 !~ re' ...` (`:70`). Hashing is at `:50-58`. Tests 3 and 4 passed.

**Evidence:** `scripts/lib/git-exec-state.sh:22-58,70`; `test/scripts/git-exec-state.bats:118-140`; `FC2/bats-ges.txt`

---

## Claim 35: `ges_tail`/`ges_section`: "RECORDED 1 (a record holds a hash line) makes a missing baseline a change"; "Fail closed: a comparison that did not complete never reads as "unchanged""; the heading line appears "when the state needs an entry (... a change or a first run)"

**Location:** `scripts/lib/git-exec-state.sh:81-110`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the missing-baseline, first-run, changed and failed-split paths. A failure of `scan_diff` on the data-only listing (`:108`) is not fail-closed, but it only affects the no-entry data lines.

`if [[ ! -e "$b" && ! -L "$b" && "$1" == 1 ]]; then echo "changed: the baseline ... is missing ..."` and then `[[ -e "$b" || -L "$b" ]] || { ges_tail "$h" 1; return 0; }` (`:89-96`). `e=1` is set only in the changed branch (`:104`). Tests 1, 8 and 12 passed. The real digest (no baseline) printed `Entry heading: Q-NNN · git-exec-state-c51499c51ba08f0e`.

**Evidence:** `scripts/lib/git-exec-state.sh:81-110`; `FC2/bats-ges.txt`, `FC2/digest-out.txt`

---

## Claim 36: Accept-rule comment: "for every entry text and history, if ges_baseline writes the baseline, then check_answer on the same commit printed "keep ID" ..."; "the pattern of build-loop.sh's approval() without its answers-file acceptance"; "a bare "keep ID" is an entry marked ANSWERED (check_answer's contract says so)"; "This lib reads no line of the questions files or the answers files"

**Location:** `scripts/lib/git-exec-state.sh:113-120`
**Type:** Invariant / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same as Claim 14 (one-way property, in-process call). On `approval()`: it applies `answer_word` before the case (`r="$(answer_word "$raw" "$1")"`, `build-loop.sh:1996`) and accepts `"keep $1")`, so it takes `keep ID from PATH:LINE`. `ges_baseline` compares `$out` whole. The heading comparison is exact in `approval()` and a regex here.

See Claim 14 (executed property search and mutations) and Claim 31 (contract).

**Evidence:** `scripts/lib/git-exec-state.sh:113-157`; `scripts/build-loop.sh:1990-2009`; `FC2/corpus-log-116.tsv`, `FC2/probes.txt`

---

## Claim 37: "so an answer is what check_answer reads ...: text after the option is not read"

**Location:** `scripts/lib/git-exec-state.sh:120-122`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the option rule's treatment of text after the option. The "seen or prose is unrecognized, which declines" half is right.
**Kind:** comment only, `scripts/lib/git-exec-state.sh:121-122`

After `[1]`, `[2]` or `[3]` nothing is read. After a bare `1`, `2`, `3`, `keep`, `drop` or `done`, the next character is read: `if (!(r == "" || r ~ /^[.,;:!)*]/ || (t != r && (t == "" || substr(t, 1, 1) == "-" ...)))) return "unrecognized"` (`dev-cycle-read.sh:1176-1178`). Executed (Claim 14 extra cases): `Q-001: keep it` and `Q-001: 1 yes` read `unrecognized Q-001` and decline. Precise version: "text after a bracketed option, or after a bare option word and its separator, is not read".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1168-1182`; `FC2/extra-log.tsv`

---

## Claim 38: "The messages below state what was read, never what the cycle does next: that is the skill's 7c lines."

**Location:** `scripts/lib/git-exec-state.sh:122-123`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the four messages. The other three hold to the comment.
**Kind:** contract comment over runtime message text, `scripts/lib/git-exec-state.sh:122-123` against `:153`

`echo "changed again: the state now hashes to $h, not the $w in $1's heading; file a new entry"` (`:153`) tells the cycle what to do next. The same statement is in the research doc (Claim 15). Fix: drop "; file a new entry" from the message, or narrow the comment.

**Evidence:** `scripts/lib/git-exec-state.sh:122-125,137-153`

---

## Claim 39: `ges_baseline` header and messages: "one line, exit 0 ... "declined: ID's answer ... reads WORD to --check-answer ..." (answered, and not keep ...); "changed again: ..." (the heading pins another state); "refuse baseline: ..." (an entry still open, an answers file's reading of one included; a skip, in check_answer's words; a line in no known shape; a heading that is not 7c's; a fault)"; and each message's text against its case

**Location:** `scripts/lib/git-exec-state.sh:126-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each arm with its input, and the "accepts" list wording is Claim 40. The fault refusals (`the baseline path could not be used`, `could not be written`, `could not be hashed`) were read, not executed.

Each arm, with the corpus case that hit it:
- declined (drop, done, unrecognized): `ges_decline "$1's answer on the default branch reads ${out% "$1"} to --check-answer, not keep (...)"` (`:137`). All 39 decline cases assert the word (`git-exec-state.bats:58`).
- open: "`not marked ANSWERED ...`" (`:138`), case "an answer line in an entry still OPEN".
- skip: `out="${out#"skip $1: "}"; ges_refuse "${out//$'\n'/ }"` (`:139`), case "Q-002" `refuse baseline: no such entry ...` (`bats:242`).
- an answers file's option for an open entry: `(keep from docs/human-author/answers-12-9-26.txt:1), and this mode reads only a closed entry` (`bats:212`).
- an answers file's no-option line for an open entry: `(unrecognized from ...) picks no option (` (`bats:208`).
- heading: `is not a git exec state entry: its heading must read "Q-001 · git-exec-state-" and 16 hex digits` (`bats:240`, six slugs).
- changed again: `bats:247`.
- written: `bats:255`.

**Evidence:** `scripts/lib/git-exec-state.sh:124-157`; `test/scripts/git-exec-state.bats:207-214,230-256`; `FC2/bats-ges.txt`, `FC2/corpus-log-116.tsv`

---

## Claim 40: Message text "([1] or keep alone accepts; seen or prose picks no option)" and "picks no option ([1] or keep alone accepts)"

**Location:** `scripts/lib/git-exec-state.sh:137,145`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** True as a sufficient condition. Read as the list of accepting answers (rubric A11's original concern), it is incomplete.
**Kind:** contract text (runtime message the cycle relays to the owner), `scripts/lib/git-exec-state.sh:137,145`; fails safe

`Q-001: 1`, `- Q-001: Keep.` and `**Answer:** [1]` all write the baseline (corpus rows "Q-001: 1", "- Q-001: Keep.", "**Answer:** [1]" in `FC2/corpus-log-116.tsv`). A bare `1` is neither `[1]` nor `keep`, and `Keep.` carries punctuation, so "alone" does not describe them. Precise version: "[1], 1 or keep accepts".

**Evidence:** `scripts/lib/git-exec-state.sh:137,145`; `test/scripts/git-exec-state.bats:159`; `FC2/corpus-log-116.tsv`

---

## Claim 41: `ges_run`: "both return 0, so non-zero is a death (set -u): NOT checked"

**Location:** `scripts/lib/git-exec-state.sh:158-161`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the claim that `ges_section` and `ges_baseline` return 0 on every path (each `return` follows an `echo`, and the last commands are `ges_tail` or `echo`), and that a set-u death maps to NOT checked (tested). Inside the subshell, `set -e` is inactive (the subshell sits in a `||` list). So a failing command in either function does not end the run, and only an explicit check or a set-u/exit death stops it. The comment does not say otherwise, but it does not mention this either.

`( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?` and `[[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"` (`:160-161`). Test 10's renamed local in a copied scan printed `NOT checked** — the check stopped before it finished` and passed.

**Evidence:** `scripts/lib/git-exec-state.sh:85-110,130-161`; `test/scripts/git-exec-state.bats:292-294`; `FC2/bats-ges.txt`

---

## Claim 42: Skill 7c lines: tool behaviour and cross-references ("step 7's option rule"; "as step 7 writes a file close (`Status` to ANSWERED and the `Q-NNN: [N] (from PATH:LINE)` line ...), under the same image guard, and land it with `--file-answered`"; "the baseline mode reads only a closed entry, so it runs at the next iteration"; "A `declined:` line carries `--check-answer`'s word after "reads" (the mode's usage line)"; "`done`, or `unrecognized`: an entry closed on `seen`, on prose or with no answer line"; "as step 7 treats a skip"; the `you: judgment` entry with `[1] accept` / `[2] not accepted`)

**Location:** `skills/dev-cycle/SKILL.md:446-447`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cross-references and tool statements, checked against step 7, the lib and the corpus. It also covers that a `you: judgment` entry in this shape passes `scripts/questions.sh check`, and that nothing outside `docs/` still says to file a `you: fyi` 7c entry or that `seen` accepts. It does not cover the rest of step 7's close rule: step 7 also leaves open "an entry that already holds an answer line of its own (the gate refuses that close)" (`:1012-1013`), which the 7c sentence does not repeat. It does not cover the statement in Claim 43. The `git config --show-origin --list` hint was not run on a host.

Step 7: the option rule at `:994-996`; the close "its `Status` OPEN to ANSWERED and, under its `**Needs:**` line, `Q-NNN: [N] (from PATH:LINE)` ... step 9 lands it with `--file-answered`" (`:1009-1011`); the image guard `grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` (`:1014`); "A `skip`: the record and the final message" (`:1021-1022`). The usage line declares WORD (`dev-cycle.sh:93-94`). An entry closed with no answer line reads `unrecognized` (`ANSWER_AWK`: `print (!answered ? "open" : done ? result : "unrecognized")`, `dev-cycle-read.sh:1227`), corpus case "marked ANSWERED with no answer line" d.

Executed: a scratch repo (`FC2/qcheck`) got `questions.sh init`, a `### Q-001 · git-exec-state-<16>` `you: judgment` entry with the two options in the grammar's table, then `index` and `check`, 2026-12-15T08:09:13Z. Both exited 0 and printed `✓ questions: structure valid, indexes current`. A grep for `git.exec|7c` together with `fyi|seen` over `skills scripts global-instructions workflows` matched only SKILL.md:447, where `seen` is named as not accepting.

**Evidence:** `skills/dev-cycle/SKILL.md:446-447,994-1022`; `scripts/dev-cycle.sh:93-94`; `scripts/lib/dev-cycle-read.sh:1227`; `FC2/qcheck/check.out`

---

## Claim 43: "The reader decides by the answer's first token and reads none of the text after it"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Same finding as Claim 37, in the skill. The conclusion the skill draws (the cycle must catch caveats beside `[1]`) still holds.
**Kind:** doc only (skill), `skills/dev-cycle/SKILL.md:447`

For a bare option word the reader reads the next character (`dev-cycle-read.sh:1176-1178`), so `keep it` and `1 yes` read `unrecognized` (executed, `FC2/extra-log.tsv`). Precise version: "reads none of the text after `[N]`, or after a bare option word and its separator".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1168-1182`; `FC2/extra-log.tsv`

---

## Claim 44: Skill GATE_CODE copies: the PATHS line, "all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)", `case "$n" in 11)`, and the merge-entry slug rule's regex

**Location:** `skills/dev-cycle/SKILL.md:301,311,318-319,541`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count: 1 + 1 + 8 + 1 = 11, with eight PATHS. The paste was not run on a host.

Orchestrator tests 1 to 3 passed (Claim 30's run). The PATHS line lists eight paths.

**Evidence:** `skills/dev-cycle/SKILL.md:301-319,541`; `test/scripts/build-loop-orchestrator.bats:611-618,757-760`; `FC2/other-tests.txt`

---

## Claim 45: Step 9: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency with the skill's own date rules. Not executed across a midnight.

"dated as the digest dates (`date +%F`, local time; the branch name's DATE-HHMM is UTC)" (`:1262-1263`); "(UTC time; a name taken: the next minute)" (`:417`).

**Evidence:** `skills/dev-cycle/SKILL.md:416-417,1262-1269`

---

## Claim 46: Test titles and comments of `test/scripts/git-exec-state.bats` (all twelve), and the differential test: "The rule writes the baseline if and only if --check-answer prints "keep Q-001""; "WANT: ... d declined (the line carries --check-answer's word ...)"

**Location:** `test/scripts/git-exec-state.bats:45-60,61-317`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each title against its assertions, and confirms that `both` asserts both directions and pins the decline word. The two-way form assumes the helper's pinned lowercase heading (Claim 14 scope). In the "open" mutation the pinned word caught the widening first, so the property check was not the failing assertion there.

`both`: written implies `ca == keep` and the file exists; not written implies `ca != keep` and no file (`:53-57`); `d)` pins `reads ${ca% Q-001} to --check-answer, not keep` (`:58`). Titles match their bodies (for example test 8 asserts refusals for six non-7c slugs, `changed again`, and the file-hash snapshot). Executed: 12/12 ok (Claim 1 run). Mutation "widen" failed the test on the property assertion (`:54`), and mutation "open" failed it on the pinned word (`:59`), `FC2/probes.txt`.

**Evidence:** `test/scripts/git-exec-state.bats:1-317`; `FC2/bats-ges.txt`, `FC2/probes.txt`

---

## Claim 47: Tie test: "the scan and each file it sources are loaded by ges_load, staged by install.sh and GATE_CODE" fails when any one of the three lists drops a file, the scan itself included

**Location:** `test/scripts/git-exec-state.bats:258-272`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers six single-drop mutants on scratch copies. Not covered: a sourced file added to the scan in a line shape the `sed` does not match (it takes `source` or `.`, indentation, a quoted path ending in `NAME.sh"`).

Executed in `FC2`, 2026-12-15T08:07:19-20Z, `timeout 120 bats -f 'each file it sources' FC2/m-tN/test/scripts/git-exec-state.bats`. All six exited 1:
- t1, cc-gitdir dropped from the `ges_load` loop: "ges_load does not check cc-gitdir.sh".
- t2, `"$GES_SCAN"` dropped from the loop: "ges_load does not check cc-exit-scan.sh".
- t3, cc-gitdir dropped from install.sh: "install.sh does not stage cc-gitdir.sh".
- t4, the scan dropped from install.sh: "install.sh does not stage cc-exit-scan.sh".
- t5, gitdir dropped from GATE_CODE: "GATE_CODE does not match cc-gitdir.sh".
- t6, exit-scan dropped from GATE_CODE: "GATE_CODE does not match cc-exit-scan.sh".

**Evidence:** `test/scripts/git-exec-state.bats:258-272`; `FC2/probes.txt`

---

## Claim 48: No test skips on a repo file's presence or reaches the network

**Location:** `test/scripts/git-exec-state.bats:282`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The lint is triage, as its own output says, and `scripts/confine-tests.sh` was not run. The one `skip` keys on uid 0, not on a file.

`[ "$(id -u)" -ne 0 ] || skip "root reads any directory"` (`:282`) is the file's only `skip`. Executed: `timeout 300 scripts/hermeticity-lint --root .` in the worktree, 2026-12-15T08:09:02Z, exit 0, last line `Ground truth: scripts/confine-tests.sh -- <your test command>`, with the summary `hermeticity-lint: 141 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `test/scripts/git-exec-state.bats:282`; `FC2/hermeticity.txt`

---

## Claim 49: The changed test lines in `test/scripts/build-loop-orchestrator.bats`, `test/scripts/dev-cycle.bats` and `test/cc-isolated-functions.bats` (GATE_CODE literal and PATHS, "eleven checks", the `## 7c. Git exec state` heading, the staged-file assertions)

**Location:** `test/scripts/build-loop-orchestrator.bats:612-614,760`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the selected tests. The full suites of those files were not run.

Executed (2026-12-15T08:09Z, `FC2/other-tests.txt`): orchestrator 5/5, cc-isolated staging 2/2, dev-cycle contract 3/3, and dev-cycle `-f 'section|headings|## 1'` all ok, exit 0.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:610-618,757-760`; `test/scripts/dev-cycle.bats:42-46`; `test/cc-isolated-functions.bats:911-933`; `FC2/other-tests.txt`

---

## Claim 50: Commit `Size:` lines: 652 (6c96f1b8, f9b1bac7, c74f03ff, ea6f9de2), 683 (b1c37eac), 699 (84d52584); "752 at a51fee8b"

**Location:** `git log refs/heads/main..HEAD` (commit messages 6c96f1b8, f9b1bac7, c74f03ff, ea6f9de2, b1c37eac, 84d52584)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Measured with the brief's formula against each commit's merge base with `refs/heads/main` (5913dbe1). HEAD is also 699.

`git diff --numstat refs/heads/main...C -- . ':!docs' | awk '{a+=$1+$2} END{print a}'`, run in the worktree at 2026-12-15T08:06Z, exit 0: a51fee8b 752; 6c96f1b8, f9b1bac7, c74f03ff, ea6f9de2 652; b1c37eac 683; 84d52584 699; HEAD 699.

**Evidence:** output quoted above (in this run's transcript)

---

## Claim 51: a51fee8b: "git checkout 6df3f0f4 -- PATHS, 97 paths. For the three paths ... the branch's own diff ... was applied"; trailers `Live-verified: no — ...` and `Host-tool-tested: no — ... cc-exit-scan.sh is carried over unchanged from 6df3f0f4`

**Location:** `git log -1 a51fee8b`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the path count, the trailers' presence, and that a51fee8b is the branch's only commit touching `devcontainer-config/`. The two lines sit in a body paragraph followed by more key lines, so `git interpret-trailers --parse` lists only Co-Authored-By and Claude-Session. `hooks/live-verify-gate.sh` greps the whole message (`has_trailer() { grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"; }`, `:206-208`), so the gate sees them. The host checks they defer have not run.

`git diff --name-only 4d7dacc0 6df3f0f4 | wc -l` gives 100, and the same 100 paths make up 5913dbe1..a51fee8b (`comm -3` empty), consistent with 97 + 3. `git log refs/heads/main..HEAD -- devcontainer-config` lists only a51fee8b. `git diff --stat 6df3f0f4 HEAD -- devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` is empty.

**Evidence:** `hooks/live-verify-gate.sh:198-212`; git commands quoted above (in this run's transcript)

---

## Claim 52: 6c96f1b8: "A mutation that let "unrecognized" through failed the differential test."

**Location:** `git log -1 6c96f1b8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Reproduced at HEAD's test, not at 6c96f1b8's.

Mutation "widen" (Claim 14 item 3) failed: `seen, then: 1. **Answer:** [2]: written, but --check-answer: unrecognized Q-001`.

**Evidence:** `FC2/probes.txt`, `FC2/m-widen/scripts/lib/git-exec-state.sh:135`

---

## Claim 53: Merge commit dffa3867: "no code path conflicted. The default branch brought changes to the review skill, the fix-drift script and the review-fix-loop workflow, none to this unit's files."

**Location:** `git log -1 dffa3867`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** "brought changes to ..." names examples. The merge brought 82 files in all, mostly docs, plus guides and tests.

`comm -12` of `git diff --name-only 22e3ea03 dffa3867` and the branch's 14 in-scope files is empty. The non-docs paths include `scripts/lite-review.py`, `skills/code-review/SKILL.md` and `workflows/review-fix-loop.md`.

**Evidence:** git commands quoted above (in this run's transcript)

---

## Claims Requiring Attention

### Incorrect
- **Claim 15** (`docs/working/research-2026-12-07-git-exec-state-c2.md:288`) and **Claim 38** (`scripts/lib/git-exec-state.sh:122-123`): "the messages ... never [say] what the cycle does next". `changed again:` ends "; file a new entry" (`git-exec-state.sh:153`). Fix the message or the two statements. This is a contract comment over runtime text, not wrong behaviour.
- **Claim 19** (`docs/working/research-2026-12-07-git-exec-state-c2.md:322`): Size "measured in the review section" of the 2026-12-15 doc, but that section is an empty placeholder. Give 699 (84d52584, HEAD). Doc only.

### Stale
- **Claim 4** (`docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:69`): A8's note says the timing comment gives the per-repository cost. Since 84d52584 it gives only the reason (C19's note says so). Rubric only.

### Mostly Accurate
- **Claim 18** (`docs/working/research-2026-12-07-git-exec-state-c2.md:313`; rubric A20 note `:81`): "five" is the number of shapes. Eight of the 41 written loop cases carry `seen` or another question's line. Doc only.
- **Claim 22** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`): cites `dev-cycle.sh:91-92`, but the one-line, exit-0 list is at `:93-94`. Doc only.
- **Claim 37** (`scripts/lib/git-exec-state.sh:121-122`) and **Claim 43** (`skills/dev-cycle/SKILL.md:447`): "text after the option is not read" / "reads none of the text after it". After a bare option word, the next character is read (`keep it` and `1 yes` read unrecognized). Comment and skill only, and the error fails safe.
- **Claim 40** (`scripts/lib/git-exec-state.sh:137,145`): "[1] or keep alone accepts" omits `1` (and `Keep.`, `**Answer:** [1]`), which also write. This is runtime text the cycle relays, and it fails safe.

### Unverifiable
- **Claim 8b** (`docs/reviews/override-log.md:1140`): 47 to 52 s of about 90 s. Measured here: about 30 s of 70 s. Needs the reviewer's host.
- **Claim 25** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:115`): cold-cache 19.75 s, 77 `.git` entries and +0.1 s per repo were not reproduced. One warm run (7.3 s, 7c 6 s) is consistent.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r2.md, structured per the code-fact-check skill, with a verdict on every checkable claim the branch adds or changes.
- Answered: partial. Every claim on the brief's list has a verdict. In the research docs' sections 1 to 7 (carried from earlier, reviewed dispatches), only the parts the brief names were checked line by line.
- Out of scope: the full suites of `dev-cycle.bats`, `build-loop-orchestrator.bats` and `cc-isolated-functions.bats` (only the changed or relevant tests ran); `scripts/confine-tests.sh`; host-side checks (image `stat`, a `cc-isolated` launch).
- Escalate: Claims 15/38 (`changed again:` message vs the "never what the cycle does next" contract) is the only Incorrect on contract text. It is a one-word-scale fix, either side.
- Decisions I made: execution logs stay in the scratch directory (the brief allows one file in the worktree); the property search used scratch copies of the test file with `DC` pinned to the worktree; Claim 3 groups the Fixed rubric rows, and the exceptions are split into Claims 4 and 18.
