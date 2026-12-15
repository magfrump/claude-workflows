# Code Fact-Check Report

**Commit:** dffa3867
**Repository:** /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter (branch `feat/git-exec-state-answer-filter`)
**Scope:** full branch against `refs/heads/main` (`git diff refs/heads/main...HEAD -- . ':!docs/reviews'`, 14 files), plus this branch's eight 2026-12-15 rows of `docs/reviews/override-log.md`, the Status and Author-note cells of `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md`, and the commit messages of `refs/heads/main..HEAD` and the merge dffa3867
**Checked:** 2026-12-15
**Total claims checked:** 51
**Summary:** 40 verified, 5 mostly accurate, 4 stale, 1 incorrect, 1 unverifiable

Execution logs: every executed verdict cites a captured-output file in the review's scratch directory `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p3/fc1/` (below: `FC1/`). The brief forbids writing any other file in the worktree, so the logs are not under `docs/reviews/execution-logs/`. Each log starts with its UTC timestamp line and ends with an `exit N` line. Unless a claim says otherwise, the cwd was the worktree root. Mutations ran on scratch copies under `FC1/`, never on the worktree. The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) was read. No claim here matches a logged pattern, and the one Incorrect verdict below is not a fabrication, so nothing was appended to that log.

Executed runs:
- `timeout 600 bats test/scripts/git-exec-state.bats`: 12 of 12 ok, exit 0 (`FC1/bats-ges.txt`, 2026-12-15T08:04:09Z).
- `timeout 300 scripts/hermeticity-lint --root .`: last line `hermeticity-lint: 141 test file(s) checked, no unstubbed network spawns.`, exit 0 (`FC1/hermeticity.txt`, 08:05:39Z).
- A widening mutation of the rule (accept `keep ID from ...`), run on scratch copy `FC1/mut1`: the differential test fails at "an open entry a file answers" (`FC1/bats-mut1.txt`, 08:04:46Z).
- The 6c96f1b8 mutation (let `unrecognized` through), run on copy `FC1/mut2`: the test fails at the first `seen` case (`FC1/bats-mut2.txt`).
- Six one-list mutations of the tie test, on copies `FC1/tie{a..f}`: all six fail it (`FC1/tie-mutations.txt`).
- Case counts of the corpus at HEAD and at 6c96f1b8, from an instrumented copy (`FC1/cases-HEAD.tsv`, `FC1/cases-6c96f1b8.tsv`).
- `bash scripts/dev-cycle.sh` on the worktree (`FC1/digest.txt`).
- Targeted tests in `build-loop-orchestrator.bats`, `cc-isolated-functions.bats` and `dev-cycle.bats` (`FC1/bats-orch.txt`, `FC1/bats-other.txt`, `FC1/bats-dc.txt`).
- Probes: mawk on a full device (`FC1/awk-full.txt`); `ges_recorded` timing (`FC1/rec-timing.txt`); `questions.sh check` on a 7c judgment entry (`FC1/questions-check.txt`); `git config --show-origin --list` (`FC1/show-origin.txt`); the option rule on caveated answers (`FC1/opt.txt`).

No process started by this run is still running: each ran in the foreground under `timeout`, and a final `ps` showed no bats or dev-cycle process.

---

## Claim 1: "_snap_seen (walked dirs and the URL and rewrite keys, by context: _snap_once) ... _snap_tagon and _snap_tag (tag mode and the current context) ... _snap_rwseen (rule keys)"

**Location:** `devcontainer-config/cc-exit-scan.sh:163-171`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which keys each named array holds after the tag-mode change. It does not establish that the temp-file names built from `${#_snap_seen[@]}` stay unique for every walk order (by reading, they increase monotonically).
**Legibility-target:** for-orchestrator-synthesis

URL and rewrite keys now go through `_snap_once`, which keys `_snap_seen` by context: `_snap_once "u:$_snap_k" || return 0` (`devcontainer-config/cc-exit-scan.sh:446`) and `_snap_once "t:$_snap_k" || continue` (`:499`). `_snap_rwseen` keeps only rule keys: `[ -z "${_snap_rwseen["r:$_snap_k"]:-}" ] || return 0` (`:455-456`). A grep finds no other use of `_snap_rwseen`. The pair of tag variables is declared at `:1001` (`local _snap_tagon="" _snap_tag=- _snap_q`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:163-171`, `devcontainer-config/cc-exit-scan.sh:200-205`, `devcontainer-config/cc-exit-scan.sh:443-456`, `devcontainer-config/cc-exit-scan.sh:494-501`, `devcontainer-config/cc-exit-scan.sh:1001-1006`

---

## Claim 2: "Tag mode (... the dev-cycle digest's section 7c ... is its one user, and the launcher never sets it) ... Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:180-193`
**Type:** Behavioral / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two things: the untagged record set, which matches the tagged set with its tag fields removed, and the call sites. It does not establish that the order of reads, or the first failure reported when two reads fail, is unchanged.
**Legibility-target:** for-author
**Behavioural or doc-only:** comment only (`devcontainer-config/cc-exit-scan.sh:192-193`).

The records are as before. The test "tag mode only adds fields: untagged, its records are the launcher's" passed (`FC1/bats-ges.txt`, ok 7). It strips the last field, and for a C record the position too, then compares the result with the untagged output: `awk -F'\t' -v OFS='\t' '{ NF--; if ($1 == "C") NF--; print }'` (`test/scripts/git-exec-state.bats:225`). Only the lib passes `tags`: `git_exec_snapshot "$ws" "$ws" tags config ...` (`scripts/lib/git-exec-state.sh:64`). The two launcher calls pass none: `after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"` (`devcontainer-config/cc-exit-scan.sh:1341`) and `git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"` (`devcontainer-config/cc-isolated.sh:954`). A misspelt mode is refused (`[ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' "$3"; return 1; }`, `:1003`).

"The walk" is not exactly as before. The embedded-repo loop used to call `_snap_dotgit "$f"` first. It now calls `_snap_dotgit_target` and `_snap_container_target` before it (`:1049-1055`: `g="$(_snap_dotgit_target "$f")" ...; [ -n "$g" ] || g="$(_snap_container_target "$f")" ...; _snap_dotgit "$f" || { rc=1; break; }`). The set of records is the same, but when more than one read in that loop fails, the first reason reported can differ (paraphrased — no quote available because this follows from comparing the two call orders in the diff, not from one snippet). A precise version: "Off, the records are as before; the embedded-repo loop reads each .git's target before walking it."

**Evidence:** `devcontainer-config/cc-exit-scan.sh:180-193`, `devcontainer-config/cc-exit-scan.sh:1001-1003`, `devcontainer-config/cc-exit-scan.sh:1046-1061`, `devcontainer-config/cc-exit-scan.sh:1341`, `devcontainer-config/cc-isolated.sh:954`, `test/scripts/git-exec-state.bats:219-229`, FC1/bats-ges.txt

---

## Claim 3: "With a second argument (a worktrees/ dir) in tag mode, each git dir is walked in the context of the linked worktree it sits in: <real>/<first part>."

**Location:** `devcontainer-config/cc-exit-scan.sh:878-879`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how `_snap_nested` sets the context. It does not establish that the context is restored for a caller (it is: `_snap_tag` is declared `local` at `:881`).
**Legibility-target:** for-orchestrator-synthesis

The code: `if [ -n "${2:-}" ] && [ -n "$_snap_tagon" ]; then f="${g#"$real"/}"; _snap_tag="$(printf '%q' "$real/${f%%/*}")"; fi` (`devcontainer-config/cc-exit-scan.sh:889`). Only the worktrees call passes the second argument: `_snap_nested "$real/worktrees" tag` (`:963`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:875-892`, `devcontainer-config/cc-exit-scan.sh:963`

---

## Claim 4: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo." (and the staging lines below it)

**Location:** `devcontainer-config/install.sh:510-512`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers staging of the two files under `claude-home/devcontainer-config/` from the committed tree, in the fake-install tests. It does not establish the installed owner or mode on a real host (the research doc's `stat` host check covers that).
**Legibility-target:** for-orchestrator-synthesis

The lines: `mkdir "$stage/claude-home/devcontainer-config" || exit 1` and `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`devcontainer-config/install.sh:511-512`). The lib reaches them as `GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh"` from two levels above `scripts/lib/` (`scripts/lib/git-exec-state.sh:13`). All 12 install tests in `test/cc-isolated-functions.bats` passed (`FC1/bats-other.txt`). One of them asserts that the staged scan is the committed stub, not an uncommitted edit (`test/cc-isolated-functions.bats:933`).

**Evidence:** `devcontainer-config/install.sh:510-512`, `scripts/lib/git-exec-state.sh:13`, `test/cc-isolated-functions.bats:914`, `test/cc-isolated-functions.bats:922-935`, FC1/bats-other.txt

---

## Claim 5: Rubric Status and Author-note cells marked Fixed: A1, A2, A4, A5, A6, A9, A10, A12, A13, A15, A17, A18, A19; C1, C2, C6, C16, C18, C19, C20; Carried-forward R3, A19 to A24

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:19-31`, `:62-80`, `:92-111`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed row's fix as present in the code at HEAD. It does not cover A3, A8, A11, A16 and A20, which are Claims 6, 7, 8, 36 and 15. It does not cover C20's "the marker claim is checked at handoff" (Claim 51) or the merit of the Acknowledged rows (A7, A14).
**Legibility-target:** for-orchestrator-synthesis

Checked at HEAD, row by row:
- **R3 and carried A19:** the R3 cases are in the corpus (`r3 'Q-001: [2]' 'Q-001: seen' d; ...`, `test/scripts/git-exec-state.bats:179`), and the test passes. A21 to A24: `rg 'GES_ENTRY_AWK|ges_names|GES_ADDED_AWK|GES_OK_AWK|ges_filed' scripts test skills` finds nothing.
- **A1/A2:** the skill files `you: judgment` with `` `[1] accept` `` and `` `[2] not accepted` `` (`skills/dev-cycle/SKILL.md:446`), and a caveated answer "is not recorded or closed" (`:447`).
- **A4:** "the pattern of build-loop.sh's approval() without its answers-file acceptance" (`scripts/lib/git-exec-state.sh:116`).
- **A5/A17:** the contract lines are at `scripts/lib/dev-cycle-read.sh:1368-1371`, and rows 21 and 22 name t20 (`:1364-1365`). Three corpus cases cover an open entry a file answers (`test/scripts/git-exec-state.bats:207-212`).
- **A6/A18:** the tie test fails for all six one-list mutants (Claim 46).
- **A9:** "refuses, naming the ID and saying the line has no known shape" (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:88`).
- **A10:** `:227` of the unit doc names the skip rows, and research-2026-12-15 `:87` places `changed again` in the baseline-mode test.
- **A12:** retitled (`test/scripts/git-exec-state.bats:230`).
- **A13:** "this mode reads only a closed entry" (`scripts/lib/git-exec-state.sh:144`), and the skill reads PATH:LINE itself (`skills/dev-cycle/SKILL.md:447`).
- **A15:** the decline case asserts the word: `d) [[ "$rule" == "declined: Q-001's answer on the default branch reads ${ca% Q-001} to --check-answer, not keep"* ]]` (`test/scripts/git-exec-state.bats:58`).
- **A19:** "a 7c entry needs no `Applied:` line" and "Any other word (`done`, or `unrecognized`: ...)" (`skills/dev-cycle/SKILL.md:447`).
- **C1:** the doc says four awk programs and seven functions, which matches a51fee8b (Claim 19). The 2026-12-09 doc has a superseded line (Claim 18).
- **C2/C18:** `skills/dev-cycle/SKILL.md:446-447`.
- **C6:** the `--show-origin` hint is at `:446`.
- **C16:** the override rows name functions, and the 150-case refusal is at `test/scripts/git-exec-state.bats:217`.
- **C19:** the comment is "Shown because the scan's walk of the checkout is most of a digest's time." (`scripts/dev-cycle.sh:814`).
- **C20:** the `*)` arm flattens the line, `out="${out//$'\n'/ }"` (`scripts/lib/git-exec-state.sh:141`).

The full test file passed (`FC1/bats-ges.txt`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:19-31`, `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:62-111`, `scripts/lib/git-exec-state.sh:113-161`, `scripts/lib/dev-cycle-read.sh:1363-1393`, `skills/dev-cycle/SKILL.md:446-447`, `test/scripts/git-exec-state.bats:45-60`, `test/scripts/git-exec-state.bats:147-272`, FC1/bats-ges.txt, FC1/tie-mutations.txt

---

## Claim 6: Rubric A3's author note: "`ges_baseline` branches on `answer_word`'s word: an option says the cycle closes the entry first, a line that picks no option says the entry stays open"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:64`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording the note quotes against the messages at HEAD. It does not dispute the branching on `answer_word`, which still holds.
**Legibility-target:** for-author
**Behavioural or doc-only:** doc only (rubric author note, `:64`).

84d52584 reworded both messages (rubric A13 and A16). The option arm now reads `ges_refuse "$b: an answers file answers it (${out/ "$1" / }), and this mode reads only a closed entry"` (`scripts/lib/git-exec-state.sh:144`). The no-option arm reads `ges_refuse "$b, and its answers file line (${out/ "$1" / }) picks no option ([1] or keep alone accepts)"` (`:145`). Neither says "the cycle closes the entry first" or "stays open". The branching itself holds: `w="$(answer_word "$out" "$1")"` (`:141`).

**Evidence:** `scripts/lib/git-exec-state.sh:140-146`

---

## Claim 7: Rubric A8's author note: "The digest prints `Section 7c took N s.` after the section, with a comment giving the per-repository cost."

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:69`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comment beside the timing line at HEAD. It does not dispute the printed line, which is Claim 26.
**Legibility-target:** for-author
**Behavioural or doc-only:** doc only (rubric author note, `:69`).

The comment no longer gives a cost. It reads `# Shown because the scan's walk of the checkout is most of a digest's time.` (`scripts/dev-cycle.sh:814`). Row C19's own note (`:110`) says the comment was changed to give "the reason without a cost figure" (84d52584). A8's note still describes the earlier comment.

**Evidence:** `scripts/dev-cycle.sh:810-815`, `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:110`

---

## Claim 8: Rubric A11's author note quotes the fix as "an answer that leads with [1], 1 or keep accepts; seen or prose picks no option".

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:72`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted message text against HEAD. It does not judge A11's finding, which A16 superseded.
**Legibility-target:** for-author
**Behavioural or doc-only:** doc only (rubric author note, `:72`).

The decline line at HEAD reads `... not keep ([1] or keep alone accepts; seen or prose picks no option)"` (`scripts/lib/git-exec-state.sh:137`). The quoted "leads with [1], 1 or keep" wording was replaced in 84d52584 (A16's note, `:77`).

**Evidence:** `scripts/lib/git-exec-state.sh:137`, `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:77`

---

## Claim 9: Override-log row (C8): "mawk exits 2 on a failed write or close, so a full TMPDIR in `ges_split` prints NOT checked."

**Location:** `docs/reviews/override-log.md:1139`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers mawk 1.3.4 (the sandbox's `/usr/bin/mawk`) on a failed print and close, and how `ges_section` handles a non-zero `ges_split`. It does not establish this for another awk (gawk, busybox) or for a short write that reports success.
**Legibility-target:** for-orchestrator-synthesis

Command: `awk 'BEGIN{print "x" > "/dev/full"}'`, cwd `FC1/`. Result: `awk: close failed on file /dev/full (No space left on device)`, exit 2 (`FC1/awk-full.txt`, 2026-12-15T08:09:16Z). In the lib, a failed split prints NOT checked: `ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }` (`scripts/lib/git-exec-state.sh:100`). The test "a comparison that fails is NOT checked, never unchanged" makes the split's awk fail and passed (`FC1/bats-ges.txt`, ok 12).

**Evidence:** `scripts/lib/git-exec-state.sh:72-78`, `scripts/lib/git-exec-state.sh:99-100`, `test/scripts/git-exec-state.bats:309-317`, FC1/awk-full.txt, FC1/bats-ges.txt

---

## Claim 10: Override-log row (C10): "0.13 s over 40 records beside a 7 s scan."

**Location:** `docs/reviews/override-log.md:1141`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the order of magnitude of `ges_recorded` over this worktree's 40 records, none of which holds a hash line, so every record is read. It does not reproduce 0.13 s exactly (timings vary), and it does not cover the main checkout's cache state.
**Legibility-target:** for-orchestrator-synthesis

The worktree has 40 `docs/working/cycles/cycle-*.md` files. Three runs of `ges_recorded`, sourced as the digest sources it (`FC1/rec.sh`, cwd the worktree), took 0.108, 0.089 and 0.09 s and printed `none` (`FC1/rec-timing.txt`, 08:09:19Z). The function reads every record when none matches: `for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE ... && return 0; done; return 1` (`scripts/lib/git-exec-state.sh:112`). The section took 6 s on this worktree (Claim 26).

**Evidence:** `scripts/lib/git-exec-state.sh:111-112`, FC1/rec-timing.txt, FC1/digest.txt

---

## Claim 11: Override-log rows (A7, C3, C5, C9, A14): "the formats GES_PERL parses are now held by tests"; "the usage line now marks it as the one mode that writes"; "the baseline mode is the lib's only writer"; "the corpus passes 150 cases, where the test now refuses"; "A later `[2]` does refuse."

**Location:** `docs/reviews/override-log.md:1136-1140`, `docs/reviews/override-log.md:1143`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed statement at HEAD. It does not re-measure C9's "47 to 52 s of its file's about 90 s", and it does not judge the rows' dispositions.
**Legibility-target:** for-orchestrator-synthesis

- **Formats:** the first-run test asserts the link format, `[[ "$output" == *"hooks/pre-push  link -> #"*" file "* ...` (`test/scripts/git-exec-state.bats:66`).
- **Usage line:** `--git-exec-baseline Q-NNN   (the one mode that writes: section 7c's baseline)` (`scripts/dev-cycle.sh:15`).
- **Only writer:** the one write outside the per-run temp dir is `mv -f -- "$t" "$b"` in `ges_baseline` (`scripts/lib/git-exec-state.sh:155`). The baseline-mode test asserts it changes no other file: `[ "$(snapshot)" == "$before" ]` (`:256`).
- **150 cases:** `[ "$NT" -le 150 ] || { echo "the corpus has $NT cases: move this test to its own file"; return 1; }` (`:217`). The corpus has 116 cases (Claim 14).
- **A later `[2]`:** the corpus cases "a file line that reads another option" and "the file line changed after the close" both refuse (`:196`, `:214`), and the test passed.

**Evidence:** `docs/reviews/override-log.md:1136-1143`, `scripts/dev-cycle.sh:15`, `scripts/lib/git-exec-state.sh:154-156`, `test/scripts/git-exec-state.bats:66`, `test/scripts/git-exec-state.bats:196`, `test/scripts/git-exec-state.bats:214-217`, `test/scripts/git-exec-state.bats:253-256`, FC1/bats-ges.txt

---

## Claim 12: Section 9, "The rule": `ges_baseline ID` writes only when `check_answer ID` prints exactly `keep ID`, the heading is `ID · git-exec-state-` plus 16 hex digits, and those digits begin the current hash. "The property the brief asks for holds by construction ... The lib reads no line of the questions files or the answers files itself."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:223-233`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the accept property (written implies keep) over the corpus and two widening mutations, by static reading of the only path to the write, and the absence of any read of those files in the lib. It does not establish the property against a separate `--check-answer` process when main moves between the two runs (the claim says "same process"). It also does not cover what `check_answer` reads as keep: text after `[1]` still accepts (residual, section 9).
**Legibility-target:** for-orchestrator-synthesis

The only path to the write passes `case "$out" in "keep $1") ;;` (`scripts/lib/git-exec-state.sh:134-135`). Every other arm ends in `return`. The heading test follows: `[[ "$ANSWER_HEADING" =~ ^"$1 · $GES_SLUG"([0123456789abcdef]{16})$ ]]` (`:148`). Then the hash test: `[[ "${h:0:16}" == "$w" ]] || { echo "changed again: ..."; return; }` (`:153`). The write is at `:154-156` (excerpt ends :156; enclosing `ges_baseline()` ends there — read).

The lib reads no questions or answers file: a grep of `scripts/lib/git-exec-state.sh` finds no `questions` or `human-author` path. Its one call into those files is `check_answer "$1" > "$2/answer"` (`:133`).

I looked for an entry, heading, history or answers file that writes while `--check-answer` does not print keep. None turned up: the code has no such path, and all 116 corpus cases hold the two-way form (`FC1/bats-ges.txt`). Two widening mutations each failed the differential test:
- accepting `keep ID from ...` failed at "an open entry a file answers: written, but --check-answer: keep Q-001 from docs/human-author/answers-12-9-26.txt:1" (`FC1/bats-mut1.txt`, 08:04:46Z, cwd `FC1/mut1`);
- accepting `unrecognized ID` failed at "seen, then: 1. **Answer:** [2]: written, but --check-answer: unrecognized Q-001" (`FC1/bats-mut2.txt`, cwd `FC1/mut2`).

**Evidence:** `scripts/lib/git-exec-state.sh:130-157`, `test/scripts/git-exec-state.bats:49-60`, `test/scripts/git-exec-state.bats:147-218`, FC1/bats-ges.txt, FC1/bats-mut1.txt, FC1/bats-mut2.txt

---

## Claim 13: Section 9, "Where a range-line reader would touch this rule": "If it adds a new printed shape for an answered entry, `ges_baseline`'s last case arm refuses it as a line in no known shape. The skill's 7c paragraph names `keep Q-NNN from PATH:LINE` once."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a new shape that `answer_word` passes through unchanged. It does not cover a new shape ending in " from " after `keep|drop|done|unrecognized ID`, which `answer_word` would strip and the `*)` arm would word as an answers-file reading (a refusal either way).
**Legibility-target:** for-orchestrator-synthesis

The last arm: `"$out") ges_refuse "--check-answer printed a line in no known shape for $1" ;;` (`scripts/lib/git-exec-state.sh:143`). It is reached when `answer_word` returns its input unchanged: `*) printf '%s\n' "$1" ;;` (`scripts/lib/dev-cycle-read.sh:1415`). `grep -o 'keep Q-NNN from PATH:LINE' skills/dev-cycle/SKILL.md | wc -l` prints 1.

**Evidence:** `scripts/lib/git-exec-state.sh:140-146`, `scripts/lib/dev-cycle-read.sh:1414-1416`, `skills/dev-cycle/SKILL.md:447`

---

## Claim 14: Section 9, Residuals: "at 6c96f1b8, 64 of its 114 cases write a baseline, 39 decline and 11 refuse, and 44 of the 64 carry other text beside an accept word (41 from the loop over the shapes ...; R3's prose objection before `Q-001: [1]`; and the two cases with the text on the answer's own line ...). The review's fix round adds two refusing cases ..., 116 in all."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case counts by outcome at 6c96f1b8 and HEAD, and the 44 by the doc's own three sources. It does not cover the "five of them" breakdown inside the 41 (Claim 15). It also does not count case 62, an answers-file `Q-001: [1]` followed by a line `but revert it first`, which writes too but is outside the doc's stated sources.
**Legibility-target:** for-orchestrator-synthesis

Method: an instrumented copy of each commit logged each `both` case's label and outcome (`git archive <commit> scripts devcontainer-config test/scripts/git-exec-state.bats | tar -x` into `FC1/cnt-<commit>`, then `bats -f 'the accept rule is a filter'`). Three labels hold a newline, so the raw line counts are 117 and 119.

Results:
- 6c96f1b8: 64 written, 39 declined, 11 refused, 114 cases.
- HEAD: 64 written, 39 declined, 13 refused, 116 cases.
- Written at 6c96f1b8: 41 from the shapes loop, plus `R3: No, revert this., a two-commit move, Q-001: [1]`, plus `Q-001: [1], but revert it` and `Q-001: keep, but revert it`, which makes 44.

(`FC1/cases-6c96f1b8.tsv`, `FC1/cases-HEAD.tsv`.)

**Evidence:** `test/scripts/git-exec-state.bats:147-218`, FC1/cases-6c96f1b8.tsv, FC1/cases-HEAD.tsv

---

## Claim 15: "(41 from the loop over the shapes, of which five carry `seen` or another question's line and the rest an objection ...)" and rubric A20's note "the 44 are 'other text beside an accept word', five of them not objections"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`, `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:81`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the breakdown of the 41 written shape cases. It does not change the 41 or 44 totals (Claim 14).
**Legibility-target:** for-author
**Behavioural or doc-only:** doc only (research doc `:313`, rubric note `:81`).

Five distinct shapes carry `seen` or another question's line: `seen, but revert it`, `Q-001: seen, but revert it`, `seenx`, `- **Answer:** seen` and `Q-002: seen`. Counted as cases, eight of the 41 written cases carry them, because three of these shapes write in both placements (`FC1/cases-6c96f1b8.tsv`, written rows 11 to 13 and 20 to 24). The sentence counts the 41 as cases, so "five" should be "eight (five shapes)". Two of them, `seen, but revert it` and its `Q-001:` form, also carry an objection.

**Evidence:** `test/scripts/git-exec-state.bats:150-158`, FC1/cases-6c96f1b8.tsv

---

## Claim 16: Section 9, unit doc "For the dev cycle", first bullet ("file the entry (a `you: judgment` entry with `[1] accept` and `[2] not accepted` since section 9's route design ...)"), and section 8's note ("Replaced by section 9 ... are no longer in the lib")

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:133`, `docs/working/research-2026-12-07-git-exec-state-c2.md:169`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the route named in the bullet and the removal of the named symbols. It does not cover section 8's body, which the note marks as history.
**Legibility-target:** for-orchestrator-synthesis

The skill files `you: judgment` with `` `[1] accept` `` and `` `[2] not accepted` `` (`skills/dev-cycle/SKILL.md:446`). `rg 'GES_ENTRY_AWK|GES_ADDED_AWK|GES_FILE_AWK|ges_filed' scripts test skills` finds nothing. The only remaining `you: fyi` statements about 7c are in section 8 (`:210`, `:211`), which `:169` marks as replaced.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:133`, `docs/working/research-2026-12-07-git-exec-state-c2.md:169`, `skills/dev-cycle/SKILL.md:446`

---

## Claim 17: "Superseded (2026-12-15): the added-lines rule this doc records never reached the default branch."

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the default branch's history as of `refs/heads/main` at 105ee6ed. It does not cover other branches.
**Legibility-target:** for-orchestrator-synthesis

`git log --oneline refs/heads/main -S'GES_ADDED_AWK'` prints nothing. `git cat-file -t refs/heads/main:scripts/lib/git-exec-state.sh` fails with "exists on disk, but not in 'refs/heads/main'".

**Evidence:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:3`

---

## Claim 18: Research 2026-12-15, "What exists": "(257 lines at the carry-over commit a51fee8b) ... Lines 109 to 253 are the added-lines rule: four awk programs ... and seven functions"; "`approval()` (`scripts/build-loop.sh:1990-2009`)"; "`skills/dev-cycle/SKILL.md:445-448`"; Gotchas "`dev-cycle-read.sh:36-42`"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:14-19`, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:35`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and line ranges at the commits they describe and at HEAD. It does not cover the doc's design reasoning.
**Legibility-target:** for-orchestrator-synthesis

- `git show a51fee8b:scripts/lib/git-exec-state.sh | wc -l` gives 257. Line 109 there opens `# The accept rule (brief 2026-12-09-...`, and line 253 is the `}` closing `ges_baseline`.
- The definitions at a51fee8b, by grep: `GES_OK_AWK= GES_ENTRY_AWK= GES_ADDED_AWK= GES_FILE_AWK= ges_entry() ges_at() ges_filed() ges_files() ges_refuse() ges_decline() ges_baseline()`. That is four awk programs and seven functions.
- `approval() {` is at `scripts/build-loop.sh:1990`, and its closing `}` at `:2009`.
- The ANSWER_HEADING gotcha is at `scripts/lib/dev-cycle-read.sh:36-40`, inside the cited range.

**Evidence:** `scripts/build-loop.sh:1990-2009`, `scripts/lib/dev-cycle-read.sh:36-40`, `skills/dev-cycle/SKILL.md:445-448`

---

## Claim 19: Research 2026-12-15, Invariants: "`--git-exec-baseline` prints one line and exits 0 ... (`scripts/dev-cycle.sh:91-92`; the skill reads those words)"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`
**Type:** Staleness / Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited line range. It does not dispute the invariant, which holds (Claim 23).
**Legibility-target:** for-author
**Behavioural or doc-only:** doc only (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`).

At 74f620c3 the mode's usage text was two lines (91-92). At HEAD it is four: `#   --git-exec-baseline  write section 7c's baseline ...` through `... (WORD its drop, done or unrecognized) or "refuse baseline: WHY".` (`scripts/dev-cycle.sh:91-94`). The outcome list that the invariant names is on `:93-94`.

**Evidence:** `scripts/dev-cycle.sh:91-95`

---

## Claim 20: Research 2026-12-15, "For the dev cycle": Q-434 [2] ("only `seen`, `[1]` or `keep`") and Q-459 [3] (a filter on `--check-answer`); "The override-log row of 2026-09-27 (`integrate/q076`, 'revisit if a real checkout exceeds ~10 s per snapshot')"; "The differential test's run time has a detector: the test refuses past 150 cases."

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:112-116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited answers, the existing override row and the test refusal. It does not re-measure the scan-cost numbers (7 to 9 s warm, 19.75 s cold). This run's digest gives 6 s for section 7c, warm (Claim 26).
**Legibility-target:** for-orchestrator-synthesis

- Q-434 is answered `Q-434: [2]`, and its option [2] reads `**[2] Only `seen`, `[1]` or `keep`**` (`docs/working/questions-archive.md:13312`, `:13322`).
- Q-459 is answered `Q-459: [3] (from docs/human-author/answers-12-14-26.txt:1)`, and its option [3] reads "Rebuild the rule as a filter on `--check-answer` in a new brief" (`:14539`, `:14551`).
- The 2026-09-27 `integrate/q076` row exists (`docs/reviews/override-log.md:152`).
- The 150-case refusal is at `test/scripts/git-exec-state.bats:217`.

**Evidence:** `docs/working/questions-archive.md:13310-13325`, `docs/working/questions-archive.md:14537-14552`, `docs/reviews/override-log.md:152`, `test/scripts/git-exec-state.bats:217`

---

## Claim 21: "under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh" (build-loop.sh's copy of GATE_CODE)

**Location:** `scripts/build-loop.sh:576-577`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's agreement with GATE_CODE. It does not test `--approved`'s heading choice.
**Legibility-target:** for-orchestrator-synthesis

GATE_CODE is `'^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`).

**Evidence:** `scripts/build-loop.sh:573-578`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 22: Usage: "--git-exec-baseline Q-NNN (the one mode that writes ...)"; "write section 7c's baseline ... when --check-answer's reading of Q-NNN is "keep Q-NNN" and the entry's heading is ... One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: Q-NNN's answer ... reads WORD to --check-answer ..." (WORD its drop, done or unrecognized) or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:15`, `scripts/dev-cycle.sh:91-95`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stdout and the exit status for each outcome and fault path. Stderr is not covered: a perl `die` or a `mktemp` error goes there, beside the one stdout line. A bad argument and a missing default branch exit 1, as the header's exit paragraph says.
**Legibility-target:** for-orchestrator-synthesis

Each outcome prints one `echo` and returns: the decline (`scripts/lib/git-exec-state.sh:125`, `:137`), refusals (`:124`, `:138-149`), `changed again:` (`:153`) and `baseline written:` (`:156`). Two paths also exit 0:
- The lib being absent: `ges_ok || { echo "refuse baseline: lib/git-exec-state.sh is missing ..."; exit 0; }` (`scripts/dev-cycle.sh:239`).
- A death inside the run: `ges_run` prints one line, `[[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"` (`scripts/lib/git-exec-state.sh:161`). The mode then `exit`s with that status, which is 0.

`bmode` asserts status 0 on every corpus case (`test/scripts/git-exec-state.bats:42`), and the WORD is asserted in every decline case (`:58`). A bad argument exits 1 (`:243`). All passed (`FC1/bats-ges.txt`).

**Evidence:** `scripts/dev-cycle.sh:15`, `scripts/dev-cycle.sh:91-95`, `scripts/dev-cycle.sh:147-148`, `scripts/dev-cycle.sh:235-241`, `scripts/lib/git-exec-state.sh:124-161`, `test/scripts/git-exec-state.bats:42`, `test/scripts/git-exec-state.bats:58`, `test/scripts/git-exec-state.bats:242-243`, FC1/bats-ges.txt

---

## Claim 23: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree (cc-exit-scan.sh's snapshot)." / "Exit: ... --git-exec-baseline's refusals too); 1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN) ..."

**Location:** `scripts/dev-cycle.sh:111-115`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the baseline mode's writes (only its own file, by test) and the digest's 7c temp dir (removed by `ges_run`). It does not cover a digest interrupted inside 7c, which leaves the temp dir behind (override row C11). It also does not establish by execution that a plain digest writes nothing in the common git dir; by reading, `ges_section` writes only under `$D`.
**Legibility-target:** for-orchestrator-synthesis

`ges_run` makes the temp dir and removes it: `d="$(mktemp -d)" ...; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` (`scripts/lib/git-exec-state.sh:160`). The baseline-mode test hashes every file under `.git` and `$HOME` before and after the write, and finds the same set apart from the baseline (`test/scripts/git-exec-state.bats:252-256`). `--git-exec-baseline 'Q-001 x'` exits 1 with "needs one Q-NNN" (`:243`). Both passed (`FC1/bats-ges.txt`). The digest on this worktree exited 0 (`FC1/digest.txt`).

**Evidence:** `scripts/dev-cycle.sh:111-115`, `scripts/lib/git-exec-state.sh:158-161`, `test/scripts/git-exec-state.bats:243`, `test/scripts/git-exec-state.bats:252-256`, FC1/bats-ges.txt, FC1/digest.txt

---

## Claim 24: "# Shown because the scan's walk of the checkout is most of a digest's time." and the `Section 7c took N s.` line

**Location:** `scripts/dev-cycle.sh:810-815`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers this worktree on one warm run. Seconds are whole (`$SECONDS`), so a sub-second split is not measured. It does not establish the claim for other checkouts.
**Legibility-target:** for-orchestrator-synthesis

What it measures: `rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true` then `echo "Section 7c took $((SECONDS - ges_t)) s."` (`scripts/dev-cycle.sh:813-815`). That is `ges_recorded` plus the whole of `ges_run`: the scan's load, the snapshot, the comparison and the temp-dir cleanup. It is printed only when `ges_ok` passes, because the NOT-checked line for a missing lib is the `if` branch at `:812`. The lib's own load (`ges_ok`) runs before `ges_t`.

Command `timeout 120 bash scripts/dev-cycle.sh` (cwd the worktree, 2026-12-15T08:06Z) printed `Section 7c took 6 s.`. The wrapper's whole-run time was `total 6 s`, exit 0 (`FC1/digest.txt`). So 7c was most of the digest's time.

**Evidence:** `scripts/dev-cycle.sh:810-815`, FC1/digest.txt

---

## Claim 25: GATE_CODE comment: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh)"; "build-loop.sh's header repeats it"

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1064`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex and its three tied copies (the lib's `ges_load`, `install.sh`'s staging, and the skill's PATHS line). It does not test floor's refusal on these paths end to end.
**Legibility-target:** for-orchestrator-synthesis

The regex matches both files (test "the scan and each file it sources ...", ok 9 in `FC1/bats-ges.txt`). The skill's PATHS copy is pinned by "SKILL.md step 0.1's image-lag paths are GATE_CODE's" (ok, `FC1/bats-orch.txt`). `ges_load` checks both files: `for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"; do` (`scripts/lib/git-exec-state.sh:16`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1055-1064`, `scripts/lib/git-exec-state.sh:14-21`, `test/scripts/build-loop-orchestrator.bats:611-618`, FC1/bats-ges.txt, FC1/bats-orch.txt

---

## Claim 26: check_answer's contract: "a caller that reads it (build-loop.sh --approved, lib/git-exec-state.sh's ges_baseline) calls check_answer in its own shell, its output to a file"; "A bare "keep ID", "drop ID" or "done ID" is an entry marked ANSWERED (row 22), and a line ends " from PATH:LINE" only when the entry is open (row 21; an open entry no file answers prints "open ID")."

**Location:** `scripts/lib/dev-cycle-read.sh:1330-1331`, `scripts/lib/dev-cycle-read.sh:1368-1371`
**Type:** Invariant / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every print site of `check_answer` (`:1422-1491`, read whole). It does not cover `unrecognized ID`, which the sentence does not name; that too is printed bare only for an ANSWERED entry. It also does not cover the row-12 case: an open entry with no Opened: date that a file names prints a skip, not "open ID".
**Legibility-target:** for-orchestrator-synthesis

Every print site, read whole:
- Bare result lines come from two places. One is `ANSWER_HEADING="$head"; echo "$hit $a"; return` on the no-Opened path (`scripts/lib/dev-cycle-read.sh:1455`), which is reached only when `hit == open` (`:1450`), so it prints `open ID`. The other is `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi` (`:1491`).
- The awk sets `hit` to open unless the entry is ANSWERED: `print (!answered ? "open" : done ? result : "unrecognized")` (`:1227`).
- So a bare keep, drop or done means ANSWERED, and " from " appears only when `hit == open`.
- Every other print is a `skip` (`:1422-1488`).
- `ges_baseline` makes the call as described: `check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"` (`scripts/lib/git-exec-state.sh:133`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1222-1228`, `scripts/lib/dev-cycle-read.sh:1419-1492`, `scripts/lib/git-exec-state.sh:133`

---

## Claim 27: Rows 21 and 22 name t20; legend "t20  git-exec-state.bats  the accept rule is a filter on --check-answer"

**Location:** `scripts/lib/dev-cycle-read.sh:1364-1365`, `scripts/lib/dev-cycle-read.sh:1393`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the legend prefix starting exactly one `@test` title, and t20 exercising rows 21 and 22. It does not establish that t20 covers every sub-case of row 22 (the "R1 unrecognized against a recorded H" case is exercised by the file cases at `test/scripts/git-exec-state.bats:201-204`).
**Legibility-target:** for-orchestrator-synthesis

`timeout 300 bats -f "contract table names only tests that exist" test/scripts/dev-cycle.bats` passed (`FC1/bats-dc.txt`, 08:09:46Z). Row 21 is exercised by the three open-entry file cases (`test/scripts/git-exec-state.bats:207-212`), and row 22 by every `w` case.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1363-1393`, `test/scripts/dev-cycle.bats:1173-1190`, `test/scripts/git-exec-state.bats:147`, FC1/bats-dc.txt

---

## Claim 28: Lib header: "cc-exit-scan.sh's git_exec_snapshot of the main checkout in tag mode ... and this container's global config, standard worktrees dropped by the scan's tags, values and path parts with an @ hashed ... against a baseline in the common git dir that only ges_baseline writes. The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2)."

**Location:** `scripts/lib/git-exec-state.sh:3-9`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tested plants and secrets (hooks, fsmonitor, filter; URL userinfo, insteadOf tokens, a made-local path). It does not cover `core.sshCommand` or a pager plant (not tested; the git reads are hardened). It does not cover a token in a made-local path that has no `@` (override row C8), and it does not cover worktrees that hold a `config.worktree`, which are kept, not dropped (Claim 30).
**Legibility-target:** for-orchestrator-synthesis

All passed (`FC1/bats-ges.txt`):
- ok 11, "the reads run nothing": the plants leave no marker, and unhardened `git status` sets it as a control.
- ok 4, "values ... never reach the output or the baseline": `run ! grep -q SECRET .git/cw-git-exec-state`.
- ok 10, NOT-checked cases: an unparseable global include, an unreadable hooks dir, an unsearchable worktree dir, a missing scan, and a scan dying under `set -u`.
- ok 12: a comparison that fails.

**Evidence:** `scripts/lib/git-exec-state.sh:3-9`, `scripts/lib/git-exec-state.sh:59-69`, `test/scripts/git-exec-state.bats:130-140`, `test/scripts/git-exec-state.bats:273-317`, FC1/bats-ges.txt

---

## Claim 29: "By physical path: run through a link to scripts/, a logical ../.. names a dir a session can write."

**Location:** `scripts/lib/git-exec-state.sh:12-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a symlinked `scripts/` beside a decoy scan. It does not cover a symlinked `scripts/lib/` alone (`cd -P` resolves that too, by reading).
**Legibility-target:** for-orchestrator-synthesis

The code: `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)"` (`scripts/lib/git-exec-state.sh:13`). Test ok 10 runs `bash "$L/scripts/dev-cycle.sh"` through a link and asserts that the decoy did not run: `[ ! -e "$BATS_TEST_TMPDIR/decoy" ]` (`test/scripts/git-exec-state.bats:274-277`).

**Evidence:** `scripts/lib/git-exec-state.sh:12-13`, `test/scripts/git-exec-state.bats:273-277`, FC1/bats-ges.txt

---

## Claim 30: GES_DATA and GES_PERL comments: data-only keys are "a digest line only, outside the hash and the entry order"; a worktree context in git's layout has its records dropped; "Values, URL-like key parts, W paths, link targets, any /-segment with an @ and missing remote paths become #hash."

**Location:** `scripts/lib/git-exec-state.sh:22-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the layout test as written and the tested cases. It does not establish that a loop worktree is dropped in a repository with `extensions.worktreeConfig`. There a worktree with its own `config.worktree` fails the layout test (`$odd`) and is kept. On this checkout's real digest, 3 of 16 worktrees under `/workspace/.git/worktrees` hold one and are listed; that over-reports and hides nothing.
**Legibility-target:** for-orchestrator-synthesis

Test ok 3 ("samples, loop worktrees ... and data-only keys are not changes") asserts `unchanged:` plus `Data-only keys changed (no entry):`, and asserts that no `w2`, `w3` or `sample` appears. The drop rule needs every record under P to be the commondir file or a missing hooks dir: `else { $odd = 1 }` (`scripts/lib/git-exec-state.sh:43`) and `next if $odd || !$c || !$h || @d > 1;` (`:44`). The real digest lists `+ config /workspace/.git/worktrees/q125-cc-isolated-sandbox/config.worktree  file 644` (`FC1/digest.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:22-58`, `test/scripts/git-exec-state.bats:118-129`, FC1/bats-ges.txt, FC1/digest.txt

---

## Claim 31: "# Fail closed: a comparison that did not complete never reads as "unchanged"."

**Location:** `scripts/lib/git-exec-state.sh:99`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an awk failure in `ges_split` and a `scan_diff` failure. It does not cover an awk that writes short and still exits 0 (override row C8 records mawk's behaviour).
**Legibility-target:** for-orchestrator-synthesis

The code: `ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }` (`scripts/lib/git-exec-state.sh:100`). Test ok 12 stubs awk to fail on the split program and asserts NOT checked with no `unchanged`.

**Evidence:** `scripts/lib/git-exec-state.sh:99-107`, `test/scripts/git-exec-state.bats:309-317`, FC1/bats-ges.txt

---

## Claim 32: "# 0 when a plain cycle record (rawfile: the reader lib) holds a hash line."

**Location:** `scripts/lib/git-exec-state.sh:111-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex and the plain-file test. It does not cover hash lines inside fences (the reader does not model fences here; any matching line counts).
**Legibility-target:** for-orchestrator-synthesis

The code: `rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0` (`scripts/lib/git-exec-state.sh:112`). Test ok 8 writes such a record and asserts `changed: the baseline ... missing` (`test/scripts/git-exec-state.bats:232-233`).

**Evidence:** `scripts/lib/git-exec-state.sh:111-112`, `test/scripts/git-exec-state.bats:231-233`, FC1/bats-ges.txt

---

## Claim 33: Accept-rule comment: "check_answer on the same commit printed "keep ID" for that entry ... It is the pattern of build-loop.sh's approval() without its answers-file acceptance: check_answer's printed line is compared whole here, so "keep ID from PATH:LINE" (... which approval() takes) refuses until the cycle closes the entry; a bare "keep ID" is an entry marked ANSWERED (check_answer's contract says so). ... This lib reads no line of the questions files or the answers files ... text after the option is not read, and "seen" or prose is unrecognized, which declines."

**Location:** `scripts/lib/git-exec-state.sh:113-122`
**Type:** Invariant / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison with `approval()` (read whole, `scripts/build-loop.sh:1990-2009`), the property (Claim 12) and the contract (Claim 26). It does not cover "text after the option is not read" for a bare word option. There `keep but x` reads `unrecognized` because the rule checks the next character (Claim 40), which fails safe.
**Legibility-target:** for-orchestrator-synthesis

`approval()` runs `r="$(answer_word "$raw" "$1")"` before `case "$r" in "keep $1") ;;` (`scripts/build-loop.sh:1996-2000`), so it accepts `keep ID from ...`. `ges_baseline` matches the raw line (`scripts/lib/git-exec-state.sh:134-135`). The executed mutation that added the suffix case failed the corpus (`FC1/bats-mut1.txt`). `seen` declines in the corpus (`test/scripts/git-exec-state.bats:160-161`).

**Evidence:** `scripts/lib/git-exec-state.sh:113-122`, `scripts/build-loop.sh:1990-2009`, FC1/bats-mut1.txt, FC1/bats-ges.txt

---

## Claim 34: "The messages below state what was read, never what the cycle does next: that is the skill's 7c lines." (also: unit doc §9 "The messages state what was read and never what the cycle does next"; rubric A16's note "the messages no longer say what the cycle does next"; 84d52584's subject "the mode's messages state what was read")

**Location:** `scripts/lib/git-exec-state.sh:122-123`, `docs/working/research-2026-12-07-git-exec-state-c2.md:288`, `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:77`
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every message `ges_baseline` prints. It does not establish which wording the skill relies on: the skill routes on the `changed again:` prefix alone.
**Legibility-target:** for-author
**Behavioural or doc-only:** contract text. The `changed again:` line (`scripts/lib/git-exec-state.sh:153`) is runtime output, and the comment, the research doc, the rubric note and the commit subject state a contract for it that it breaks.

One message still tells the cycle what to do next: `echo "changed again: the state now hashes to $h, not the $w in $1's heading; file a new entry"` (`scripts/lib/git-exec-state.sh:153`). "file a new entry" is the cycle's next action, and the skill says it separately ("`changed again:` ...: file a new entry under the heading the section now prints", `skills/dev-cycle/SKILL.md:447`). The baseline-mode test pins the prefix and the hash phrase, `"changed again: "*"not the ${h:0:16} in Q-001's heading"*` (`test/scripts/git-exec-state.bats:247`), and it passed (`FC1/bats-ges.txt`, ok 8). Every other message holds to the comment:
- "the state was NOT checked", "could not be hashed", "the baseline path could not be used" (`:151-155`);
- the decline and refusal lines (`:137-149`).

What to fix: drop "; file a new entry" from `:153`, or narrow the four statements to the decline and refusal lines.

**Evidence:** `scripts/lib/git-exec-state.sh:122-157`, `skills/dev-cycle/SKILL.md:447`, `test/scripts/git-exec-state.bats:244-248`, FC1/bats-ges.txt

---

## Claim 35: ges_baseline's header: "one line, exit 0. "baseline written: HASH"; "declined: ID's answer ... reads WORD to --check-answer ..." (answered, and not keep: WORD is check_answer's drop, done or unrecognized ...); "changed again: ..." (the heading pins another state); "refuse baseline: ..." (an entry still open, an answers file's reading of one included; a skip, in check_answer's words; a line in no known shape; a heading that is not 7c's; a fault)."

**Location:** `scripts/lib/git-exec-state.sh:126-129`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each arm against its input. It does not cover the arms' wording, beyond Claims 34 and 36.
**Legibility-target:** for-orchestrator-synthesis

The arms are at `scripts/lib/git-exec-state.sh:134-156`, read whole. Corpus cases hit each one (`FC1/cases-HEAD.tsv`):
- written: 64;
- declined: 39, every one a bare drop, done or unrecognized;
- refused: 13, covering open, a file reading, the fence skip and the duplicate-heading skip.

The baseline-mode test covers a non-7c heading, `changed again` and a skip line (`no such entry`) (`test/scripts/git-exec-state.bats:238-248`).

**Evidence:** `scripts/lib/git-exec-state.sh:126-157`, `test/scripts/git-exec-state.bats:230-257`, FC1/cases-HEAD.tsv, FC1/bats-ges.txt

---

## Claim 36: The decline line's "([1] or keep alone accepts; seen or prose picks no option)", and the same "([1] or keep alone accepts)" in the picks-no-option refusal

**Location:** `scripts/lib/git-exec-state.sh:137`, `scripts/lib/git-exec-state.sh:145`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which answers lead the mode to write. It does not dispute "seen or prose picks no option", which is true.
**Legibility-target:** for-author
**Behavioural or doc-only:** runtime message text, which the cycle relays to the owner (`scripts/lib/git-exec-state.sh:137`, `:145`). The code's behaviour is not wrong; the message is imprecise.

"[1] or keep alone" reads as the complete accept set, or as "with nothing else". Both readings undercount. The mode also writes for `Q-001: 1`, `- Q-001: Keep.`, `**Answer:** [1]`, `Q-001: [1], but revert it` and `Q-001: keep, but revert it` (written cases 44 to 48 in `FC1/cases-6c96f1b8.tsv`). The option rule takes `1` and keeps a `[1]` with any text after it: `if (substr(s, 1, 3) == "[1]") return "keep"` (`scripts/lib/dev-cycle-read.sh:1171`). The research doc chose the wording on purpose, to avoid restating the rule (`docs/working/research-2026-12-07-git-exec-state-c2.md:288`). A precise version: "[1] or keep accepts (the reader's option rule)".

**Evidence:** `scripts/lib/git-exec-state.sh:137`, `scripts/lib/git-exec-state.sh:145`, `scripts/lib/dev-cycle-read.sh:1168-1183`, FC1/cases-6c96f1b8.tsv

---

## Claim 37: Messages are true of their cases: "an answers file answers it (...), and this mode reads only a closed entry"; "its answers file line (...) picks no option"; "is not a git exec state entry: its heading must read ... and 16 hex digits, as section 7c prints it"; "changed again: the state now hashes to H, not the W in ID's heading"

**Location:** `scripts/lib/git-exec-state.sh:138-153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the facts each message states. It does not cover the directive tail of `:153` (Claim 34).
**Legibility-target:** for-orchestrator-synthesis

The corpus asserts the file-answer wordings with their file and line:
- `"(drop from docs/human-author/answers-12-9-26.txt:1), and this mode reads only a closed entry"`
- `"(unrecognized from ...:1) picks no option ("`

(`test/scripts/git-exec-state.bats:208-212`). Section 7c prints the heading that the heading message refers to, `echo "Entry heading: Q-NNN · $GES_SLUG${1:0:16}"` (`scripts/lib/git-exec-state.sh:83`), and test ok 1 asserts it. Six wrong headings refuse with that message (`test/scripts/git-exec-state.bats:238-241`). All passed.

**Evidence:** `scripts/lib/git-exec-state.sh:81-83`, `scripts/lib/git-exec-state.sh:138-153`, `test/scripts/git-exec-state.bats:61-75`, `test/scripts/git-exec-state.bats:205-214`, `test/scripts/git-exec-state.bats:238-248`, FC1/bats-ges.txt

---

## Claim 38: "ges_run FUNCTION ARG: FUNCTION ARG TMPDIR in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:158-161`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both functions' return paths, read whole: every arm ends in `return 0`, `echo` or `ges_tail`, and these return 0. It does not cover `set -e`, which is suspended inside `( ... ) || rc=$?`, so only `set -u` or a signal can make the status non-zero. The comment's "(set -u)" matches that.
**Legibility-target:** for-orchestrator-synthesis

Test ok 10 renames a local in a scan copy and asserts `NOT checked** — the check stopped before it finished` (`test/scripts/git-exec-state.bats:292-294`). It passed.

**Evidence:** `scripts/lib/git-exec-state.sh:84-110`, `scripts/lib/git-exec-state.sh:130-161`, `test/scripts/git-exec-state.bats:292-294`, FC1/bats-ges.txt

---

## Claim 39: Skill, section 7c lines: the entry is a `you: judgment` entry with `[1] accept` and `[2] not accepted`; does such an entry pass `scripts/questions.sh check`; does anything still say to file 7c as `you: fyi` or that `seen` accepts?

**Location:** `skills/dev-cycle/SKILL.md:446`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a probe entry written to the skill's description, in a fresh repo. It does not cover the cycle's own rendering of the records inside the body.
**Legibility-target:** for-orchestrator-synthesis

The probe was `questions.sh init`, then an entry `### Q-001 · git-exec-state-0123456789abcdef`, `**Needs:** you: judgment · ... · **Status:** OPEN`, with a four-column options table holding `**[1] accept**` and `**[2] not accepted**`, then `questions.sh index`. `questions.sh check` printed `✓ questions: structure valid, indexes current` and exited 0 (`FC1/questions-check.txt`, 08:10:43Z, cwd `FC1/qprobe/r`).

`rg -n fyi` over `skills scripts workflows docs/roadmap.md docs/working/questions.md docs/working/watching.md`, this unit's two live research docs and `global-instructions` finds 7c-related `fyi` text in two places only. One is section 8 of the unit doc (`:210`, `:211`), marked as history at `:169`. The other is statements in the research docs that the route was changed. No live instruction says that `seen` accepts.

**Evidence:** `skills/dev-cycle/SKILL.md:446`, `docs/working/research-2026-12-07-git-exec-state-c2.md:169`, `docs/working/research-2026-12-07-git-exec-state-c2.md:210-211`, FC1/questions-check.txt

---

## Claim 40: "`git config --show-origin --list`, run on the host in the main checkout, shows each key's value and the file that sets it."

**Location:** `skills/dev-cycle/SKILL.md:446`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers git's output format for the main checkout's own config chain. It does not cover the 7c records from other configs: embedded repos, linked worktrees' `config.worktree`, the container's own global config at `$HOME/.gitconfig`, and includeIf targets that do not apply to the main checkout. That command does not show those.
**Legibility-target:** for-author
**Behavioural or doc-only:** doc only (skill text, `skills/dev-cycle/SKILL.md:446`).

In a probe repo, `git config --show-origin --list` printed `file:.git/config	core.sshcommand=ssh` (`FC1/show-origin.txt`), so the value and its origin file are shown. The 7c snapshot covers more than the main checkout's chain:
- embedded repos found by walking the working tree (`devcontainer-config/cc-exit-scan.sh:1046-1058`);
- each worktree's private git dir (`:963`);
- the container's global config, passed as an extra file (`scripts/lib/git-exec-state.sh:64-65`).

A key from one of those does not appear in that command's output, or appears with a different (host) value. A precise version: "shows each of the main checkout's own keys with the file that sets it; for a record from another file, read that file".

**Evidence:** `skills/dev-cycle/SKILL.md:446`, `scripts/lib/git-exec-state.sh:64-65`, `devcontainer-config/cc-exit-scan.sh:963`, `devcontainer-config/cc-exit-scan.sh:1046-1058`, FC1/show-origin.txt

---

## Claim 41: "The reader decides by the answer's first token and reads none of the text after it"; "For an open entry an answers file answers, `--check-answer` prints the same `keep Q-NNN from PATH:LINE` whatever follows the option"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the option rule's handling of text after a bracketed option and after a bare word. It does not cover the skill's guidance as a whole, which fails safe here: the unrecognized cases never close.
**Legibility-target:** for-author
**Behavioural or doc-only:** doc only (skill text, `skills/dev-cycle/SKILL.md:447`).

The statement is true for `[1]`, `[2]` and `[3]`. It is not true for a bare word or digit followed by plain text. The rule reads the character after it: `if (!(r == "" || r ~ /^[.,;:!)*]/ || (t != r && (t == "" || substr(t, 1, 1) == "-" ...)))) return "unrecognized"` (`scripts/lib/dev-cycle-read.sh:1176-1178`). Executed through `OPTION_AWK` (`FC1/opt.txt`, cwd `FC1/`):
- `keep but revert it` reads `unrecognized`;
- `1 yes` and `keep it` read `unrecognized`;
- `keep, but revert it` and `[1] but revert it` read `keep`.

So for some caveated answers `--check-answer` prints `unrecognized Q-NNN from PATH:LINE`, not the same `keep ... from` line. A precise version: "decides by the answer's first token (for a word, the character after it too)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1168-1183`, `skills/dev-cycle/SKILL.md:447`, FC1/opt.txt

---

## Claim 42: Skill cross-references in the 7c lines: "as step 7 writes a file close (`Status` to ANSWERED and the `Q-NNN: [N] (from PATH:LINE)` line; a 7c entry needs no `Applied:` line) ... land it with `--file-answered`"; "the baseline mode reads only a closed entry, so it runs at the next iteration"; "A `declined:` line carries `--check-answer`'s word after "reads" (the mode's usage line)"; "`done`, or `unrecognized`: an entry closed on `seen`, on prose or with no answer line"; "as step 7 treats a skip"; "That is `--approved`'s check without its answers-file acceptance"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers each statement about what a tool prints or reads, and the shape of the closing line that row 20 of `check_answer` accepts. It does not re-read the whole of step 7's prose beyond its file-close and skip sentences.
**Legibility-target:** for-orchestrator-synthesis

- **The closing line:** "the cycle's close of that file answer", `ans 'Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)'`, writes in the corpus (`test/scripts/git-exec-state.bats:213`). So the close shape the skill names is the one the mode accepts.
- **Closed entry only:** open entries refuse (`scripts/lib/git-exec-state.sh:138`, `:144`).
- **The declined word:** the usage line declares it (`scripts/dev-cycle.sh:93-94`).
- **No answer line:** a closed entry with no answer line reads `unrecognized` (`print (!answered ? "open" : done ? result : "unrecognized")`, `scripts/lib/dev-cycle-read.sh:1227`). The corpus has the case "marked ANSWERED with no answer line" d (`test/scripts/git-exec-state.bats:164`).
- **`--approved`'s check:** this is Claim 33.

**Evidence:** `skills/dev-cycle/SKILL.md:447`, `scripts/dev-cycle.sh:93-94`, `scripts/lib/git-exec-state.sh:134-146`, `scripts/lib/dev-cycle-read.sh:1227`, `test/scripts/git-exec-state.bats:164`, `test/scripts/git-exec-state.bats:213`, FC1/bats-ges.txt

---

## Claim 43: Step 0.1's PATHS line and the release paste: "`case "$n" in 11)`", "all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"

**Location:** `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321-327`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count arithmetic and the tests that pin the lines. It does not run the paste on a host.
**Legibility-target:** for-orchestrator-synthesis

PATHS has eight entries (`scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh`, `skills/dev-cycle/SKILL.md:301`). With the `cd`, the tip and the installer, that is 1 + 1 + 8 + 1 = 11, and the paste has `case "$n" in 11)`. Two tests passed: "SKILL.md step 0.1's image-lag paths are GATE_CODE's ..." and "SKILL.md says where the release paste runs ...", which asserts "all eleven checks counted" (`FC1/bats-orch.txt`, `FC1/bats-other.txt`).

**Evidence:** `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321-327`, `test/scripts/build-loop-orchestrator.bats:611-618`, `test/scripts/build-loop-orchestrator.bats:757-763`, FC1/bats-orch.txt, FC1/bats-other.txt

---

## Claim 44: Step 9 rider: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the two dating rules the skill and the digest state. It does not test a run across midnight.
**Legibility-target:** for-orchestrator-synthesis

The record is "dated as the digest dates (`date +%F`, local time; the branch name's DATE-HHMM is UTC)" (`skills/dev-cycle/SKILL.md:1262-1263`). The digest's date is `TODAY="${DEV_CYCLE_TODAY:-$(date +%F)}"` (`scripts/dev-cycle.sh:167`). The worktree branch uses "UTC time" (`skills/dev-cycle/SKILL.md:417`).

**Evidence:** `skills/dev-cycle/SKILL.md:415-418`, `skills/dev-cycle/SKILL.md:1262-1269`, `scripts/dev-cycle.sh:167`

---

## Claim 45: Test titles and comments in `test/scripts/git-exec-state.bats` (all twelve), including the differential test's "it writes exactly when that prints keep" and the `both` helper's "The rule writes the baseline if and only if --check-answer prints "keep Q-001""

**Location:** `test/scripts/git-exec-state.bats:45-60`, `test/scripts/git-exec-state.bats:61-317`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each title against its assertions, and the two-way property and decline word in `both`. It does not establish that "-" cases pin any particular outcome; by design they assert only the two-way property.
**Legibility-target:** for-orchestrator-synthesis

`both` asserts both directions:
- when the line is `baseline written: $h`, it requires `ca == "keep Q-001"` and the baseline file to exist (`:53-54`);
- otherwise it requires `ca != "keep Q-001"` and no file (`:56`).

The `d` arm pins the decline word: `reads ${ca% Q-001} to --check-answer, not keep` (`:58`). The file passed 12 of 12 (`FC1/bats-ges.txt`). One skip exists, on uid 0 (`[ "$(id -u)" -ne 0 ] || skip "root reads any directory"`, `:282`), not on a repo file's presence.

**Evidence:** `test/scripts/git-exec-state.bats:45-317`, FC1/bats-ges.txt

---

## Claim 46: The tie test: "the scan and each file it sources are loaded by ges_load, staged by install.sh and GATE_CODE" — fails when any one list drops a file, the scan included

**Location:** `test/scripts/git-exec-state.bats:258-272`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers six single-list mutations of the scan and `cc-gitdir.sh`. It does not cover a new sourced file written as `source` with a quoted path that the `sed` pattern does not match (by reading it takes `source` or `.`, any indentation and trailing text, but only a path ending in `[a-z-]*.sh"`).
**Legibility-target:** for-orchestrator-synthesis

Each mutation ran on a scratch copy, `FC1/tie{a..f}`, with `timeout 300 bats -f 'the scan and each file it sources' test/scripts/git-exec-state.bats` (`FC1/tie-mutations.txt`). Results:
- (a) install.sh drops cc-gitdir.sh: fails with "install.sh does not stage cc-gitdir.sh".
- (b) install.sh drops cc-exit-scan.sh: fails with "install.sh does not stage cc-exit-scan.sh".
- (c) GATE_CODE drops gitdir: fails with "GATE_CODE does not match cc-gitdir.sh".
- (d) GATE_CODE drops exit-scan: fails with "GATE_CODE does not match cc-exit-scan.sh".
- (e) `ges_load` drops cc-gitdir: fails with "ges_load does not check cc-gitdir.sh".
- (f) `ges_load` drops the scan: fails with "ges_load does not check cc-exit-scan.sh".

**Evidence:** `test/scripts/git-exec-state.bats:258-272`, FC1/tie-mutations.txt

---

## Claim 47: Changed lines in `test/scripts/build-loop-orchestrator.bats`, `test/scripts/dev-cycle.bats` and `test/cc-isolated-functions.bats`; the tests are hermetic

**Location:** `test/scripts/build-loop-orchestrator.bats:613-614`, `test/scripts/build-loop-orchestrator.bats:760`, `test/scripts/dev-cycle.bats:45`, `test/cc-isolated-functions.bats:914`, `test/cc-isolated-functions.bats:922`, `test/cc-isolated-functions.bats:933`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tests that hold the changed lines. It does not cover `dev-cycle.bats`'s older title "prints all eight sections". That title is not this branch's; the branch added `## 7c. Git exec state` to its list.
**Legibility-target:** for-orchestrator-synthesis

All passed:
- the image-lag test and the release-paste test (`FC1/bats-orch.txt`, `FC1/bats-other.txt`);
- 12 of 12 `install.sh` tests in `cc-isolated-functions.bats` (`FC1/bats-other.txt`);
- "prints all eight sections" (`FC1/bats-dc.txt`).

The hermeticity lint exited 0 with "141 test file(s) checked, no unstubbed network spawns." (`FC1/hermeticity.txt`).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:611-618`, `test/scripts/dev-cycle.bats:41-48`, `test/cc-isolated-functions.bats:905-935`, FC1/bats-orch.txt, FC1/bats-other.txt, FC1/bats-dc.txt, FC1/hermeticity.txt

---

## Claim 48: Commit `Size:` lines: 652 (6c96f1b8, f9b1bac7, c74f03ff, ea6f9de2), 683 (b1c37eac), 699 (84d52584); "752 at a51fee8b"

**Location:** commit messages 6c96f1b8, f9b1bac7, c74f03ff, ea6f9de2, b1c37eac, 84d52584
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git diff --numstat refs/heads/main...COMMIT -- . ':!docs'`, added plus removed. It does not cover a two-dot diff against the merge-base 069c1fe3, which gives higher numbers for the pre-merge commits.
**Legibility-target:** for-orchestrator-synthesis

Computed (cwd the worktree): a51fee8b 752; 6c96f1b8, f9b1bac7, c74f03ff and ea6f9de2 652; b1c37eac 683; 84d52584 699; HEAD 699. Command output is in this run's shell transcript (paraphrased — no quote available because the loop's output was not saved to a file; it can be rerun with the command in Scope).

**Evidence:** `scripts/lib/git-exec-state.sh:1-161`

---

## Claim 49: a51fee8b's body: "Copies every path that feat/git-exec-state-accept-rule at 6df3f0f4 changes against the default branch ... (git checkout 6df3f0f4 -- PATHS, 97 paths). For the three paths the default branch changed since the branch point 4d7dacc0 (...) the branch's own diff ... was applied instead"; trailers `Live-verified: no — ...` and `Host-tool-tested: no — ... cc-exit-scan.sh is carried over unchanged from 6df3f0f4`

**Location:** commit a51fee8b
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the path counts, the three named paths, the scan being unchanged since 6df3f0f4, and the trailers' presence on the branch's only commit that touches `devcontainer-config/`. It does not run the host checks the trailers defer.
**Legibility-target:** for-orchestrator-synthesis

- `diff <(git diff --name-only 4d7dacc0 6df3f0f4) <(git show --name-only --format= a51fee8b)` is empty: the same 100 paths, which is 97 checked out plus 3 applied.
- The three paths that both sides changed are exactly `devcontainer-config/install.sh`, `test/cc-isolated-functions.bats` and `test/scripts/build-loop-orchestrator.bats`.
- `git diff --stat 6df3f0f4 HEAD -- devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` is empty.
- `git log --no-merges --format=%h refs/heads/main..HEAD -- devcontainer-config/` lists only a51fee8b, which carries both trailers.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1-1130`, `devcontainer-config/install.sh:510-512`

---

## Claim 50: 6c96f1b8: "A mutation that let "unrecognized" through failed the differential test."; merge dffa3867: "Two conflicts, both in review records under docs/reviews/ ... no code path conflicted. The default branch brought changes to the review skill, the fix-drift script and the review-fix-loop workflow, none to this unit's files."

**Location:** commits 6c96f1b8, dffa3867
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mutation reproduced at HEAD (not at 6c96f1b8) and the overlap of the two sides' changed paths. It does not check the merge's resolution of `override-log.md` row by row.
**Legibility-target:** for-orchestrator-synthesis

The mutation `"keep $1"|"unrecognized $1") ;;` failed the test with "seen, then: 1. **Answer:** [2]: written, but --check-answer: unrecognized Q-001" (`FC1/bats-mut2.txt`, cwd `FC1/mut2`). For the merge, the paths that both sides changed since their base 5913dbe1 are `docs/reviews/code-fact-check-report.md` and `docs/reviews/override-log.md` (`git diff --name-only 5913dbe1 069c1fe3 | grep -Fxf <branch's paths>`).

**Evidence:** `scripts/lib/git-exec-state.sh:134-137`, FC1/bats-mut2.txt

---

## Claim 51: b1c37eac's Notes: "the design note is in the unit research doc's section 9 and the handoff marker says how to go back" (and rubric C20: "the marker claim is checked at handoff")

**Location:** commit b1c37eac; `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:111`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the design-note half, which holds: section 9 says "Going back is one word and one sentence of the skill" in the other doc's `:114`, and section 9's route decision at `:303`. It does not cover the handoff marker, which is not on the branch.
**Legibility-target:** for-orchestrator-synthesis

No handoff marker for this branch exists in the worktree to read (paraphrased — no quote available because the claim covers a file absent at HEAD). Verifying it needs the marker the loop writes at handoff.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:303`, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:114`

---

## Claims Requiring Attention

### Incorrect
- **Claim 34** (`scripts/lib/git-exec-state.sh:122-123`, with `:153`; also `docs/working/research-2026-12-07-git-exec-state-c2.md:288`, the rubric's A16 note `:77`, and the subject of 84d52584): the claim is that the mode's messages "state what was read, never what the cycle does next". The `changed again:` line ends "; file a new entry", which is the cycle's next action. Drop that tail or narrow the statements. This is contract text on runtime output.

### Stale
- **Claim 6** (rubric `:64`, A3's note): the quoted wordings ("the cycle closes the entry first", "stays open") were replaced in 84d52584.
- **Claim 7** (rubric `:69`, A8's note): "with a comment giving the per-repository cost". The comment at `scripts/dev-cycle.sh:814` gives none (C19 removed it).
- **Claim 8** (rubric `:72`, A11's note): the quoted decline text was replaced by "[1] or keep alone accepts".
- **Claim 19** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`): `dev-cycle.sh:91-92`. The mode's usage now spans `:91-94`.

### Mostly Accurate
- **Claim 2** (`devcontainer-config/cc-exit-scan.sh:192-193`): "Off, the records and the walk are as before". The records are, but the embedded-repo loop now reads each `.git`'s target before walking it, so the first fault reported can differ. Comment only.
- **Claim 15** (`docs/working/research-2026-12-07-git-exec-state-c2.md:313`; rubric `:81`): "five carry seen or another question's line" counts shapes. As cases it is eight of the 41. Doc only.
- **Claim 36** (`scripts/lib/git-exec-state.sh:137`, `:145`): "[1] or keep alone accepts". `1`, `Keep.`, `**Answer:** [1]` and `[1], but ...` also write. This is runtime message text; the code is not wrong.
- **Claim 40** (`skills/dev-cycle/SKILL.md:446`): `git config --show-origin --list` shows only the main checkout's own config chain, not the records from embedded repos, worktree configs or the container's global config. Doc only.
- **Claim 41** (`skills/dev-cycle/SKILL.md:447`): "reads none of the text after it" and "the same `keep ... from` line whatever follows" are true for `[N]`. A bare word followed by plain text (`keep but ...`) reads `unrecognized`. Doc only; fails safe.

### Unverifiable
- **Claim 51** (commit b1c37eac; rubric `:111`): "the handoff marker says how to go back". The marker does not exist yet; it can be checked at handoff.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md, structured per the code-fact-check skill, with a verdict on every checkable claim the branch adds or changes.
- Answered: yes. The 51 claims cover all eleven claim areas of the brief, with the property search and the mutations executed.
- Out of scope: the other `docs/reviews/` records (code, not claims, per the scope). The scan-cost numbers (7 to 9 s warm, 19.75 s cold) and C9's 47 to 52 s were not re-measured. The hallucination-pattern log is unchanged, because there was no fabrication.
- Escalate: Claim 34. The "messages state what was read, never what the cycle does next" contract is broken by `changed again: ... file a new entry` (`scripts/lib/git-exec-state.sh:153`), and three Fixed or Acknowledged records restate it (rubric A16's note, unit doc §9 `:288`, 84d52584's subject). Also the three stale rubric notes (A3, A8, A11), which should be refreshed before the rubric is final.
- Questions I would have asked: none.
- Decisions I made: execution logs live in the scratch directory, because the brief forbids writing any other worktree file. Agreeing parts of the rubric and override-log rows were grouped into single claims (5, 11), and divergent ones were split out (6, 7, 8, 15, 34). The Fixed-row check counts A16 as failed on its "no longer say what the cycle does next" note (Claim 34), not on the wording change itself.
