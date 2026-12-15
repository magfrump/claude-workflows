# Code Fact-Check Report

**Commit:** dffa3867
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter (branch `feat/git-exec-state-answer-filter`)
**Scope:** full branch against `refs/heads/main` (`git diff refs/heads/main...HEAD -- . ':!docs/reviews'`, 14 files), plus this branch's eight rows of 2026-12-15 in `docs/reviews/override-log.md` and the Status and Author-note cells of `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md`
**Checked:** 2026-12-15
**Total claims checked:** 72
**Summary:** 53 verified, 8 mostly accurate, 5 stale, 3 incorrect, 3 unverifiable

This is the merge of three independent fact-check runs on the same brief (the replicate reports are this file's name with `-r1`, `-r2` and `-r3` before `.md`), made by the review's orchestrator as mechanical collation: claims the runs share are clustered, the most severe verdict any run gave wins, and every other run's scope line and caveat is kept in `Replicate annotations`. Each claim's text, evidence and reasoning are carried whole from the run named under its heading, so a claim number, or a log name such as `FC1/`, inside a carried body is that run's own (its logs are in the review's scratch directory, not in the repo). `(compound)` marks a run that gave one verdict to a group of statements of which this claim is one part. The file is named per review (date and branch) as the default branch's review skill now names fact-check reports, so the shared fixed-name report is not rewritten by this branch.

---

## Claim 1: "_snap_seen (walked dirs and the URL and rewrite keys, by context: _snap_once) ... _snap_tagon and _snap_tag (tag mode and the current context) ... _snap_rwseen (rule keys)"

*Carried from r1, its claim 1.*


**Location:** `devcontainer-config/cc-exit-scan.sh:163-171`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which keys each named array holds after the tag-mode change. It does not establish that the temp-file names built from `${#_snap_seen[@]}` stay unique for every walk order (by reading, they increase monotonically).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

URL and rewrite keys now go through `_snap_once`, which keys `_snap_seen` by context: `_snap_once "u:$_snap_k" || return 0` (`devcontainer-config/cc-exit-scan.sh:446`) and `_snap_once "t:$_snap_k" || continue` (`:499`). `_snap_rwseen` keeps only rule keys: `[ -z "${_snap_rwseen["r:$_snap_k"]:-}" ] || return 0` (`:455-456`). A grep finds no other use of `_snap_rwseen`. The pair of tag variables is declared at `:1001` (`local _snap_tagon="" _snap_tag=- _snap_q`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:163-171`, `devcontainer-config/cc-exit-scan.sh:200-205`, `devcontainer-config/cc-exit-scan.sh:443-456`, `devcontainer-config/cc-exit-scan.sh:494-501`, `devcontainer-config/cc-exit-scan.sh:1001-1006`

---

## Claim 2: "Tag mode (... the dev-cycle digest's section 7c ... is its one user, and the launcher never sets it) ... Off, the records and the walk are as before."

*Carried from r1, its claim 2.*


**Location:** `devcontainer-config/cc-exit-scan.sh:180-193`
**Type:** Behavioral / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two things: the untagged record set, which matches the tagged set with its tag fields removed, and the call sites. It does not establish that the order of reads, or the first failure reported when two reads fail, is unchanged.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2 (compound) scope: "Covers who calls the scan with `tags`, and the claim that untagged records equal tagged records once the two added fields are stripped, on the test repository. It does not establish that the untagged failure *reason* is the same when both `_snap_dotgit_target` and `_snap_dotgit` fail on one embedded `.git`, because the loop now runs the target read first (`cc-exit-scan.sh:1049-1052`). Only the stderr reason could di…" · r3 scope: "Covers the third-argument gate and the test's strip-and-compare of tagged against untagged records; does not establish that no launcher script outside this repo passes `tags`."
**Behavioural or doc-only:** comment only (`devcontainer-config/cc-exit-scan.sh:192-193`).

The records are as before. The test "tag mode only adds fields: untagged, its records are the launcher's" passed (`FC1/bats-ges.txt`, ok 7). It strips the last field, and for a C record the position too, then compares the result with the untagged output: `awk -F'\t' -v OFS='\t' '{ NF--; if ($1 == "C") NF--; print }'` (`test/scripts/git-exec-state.bats:225`). Only the lib passes `tags`: `git_exec_snapshot "$ws" "$ws" tags config ...` (`scripts/lib/git-exec-state.sh:64`). The two launcher calls pass none: `after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"` (`devcontainer-config/cc-exit-scan.sh:1341`) and `git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"` (`devcontainer-config/cc-isolated.sh:954`). A misspelt mode is refused (`[ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' "$3"; return 1; }`, `:1003`).

"The walk" is not exactly as before. The embedded-repo loop used to call `_snap_dotgit "$f"` first. It now calls `_snap_dotgit_target` and `_snap_container_target` before it (`:1049-1055`: `g="$(_snap_dotgit_target "$f")" ...; [ -n "$g" ] || g="$(_snap_container_target "$f")" ...; _snap_dotgit "$f" || { rc=1; break; }`). The set of records is the same, but when more than one read in that loop fails, the first reason reported can differ (paraphrased — no quote available because this follows from comparing the two call orders in the diff, not from one snippet). A precise version: "Off, the records are as before; the embedded-repo loop reads each .git's target before walking it."

**Evidence:** `devcontainer-config/cc-exit-scan.sh:180-193`, `devcontainer-config/cc-exit-scan.sh:1001-1003`, `devcontainer-config/cc-exit-scan.sh:1046-1061`, `devcontainer-config/cc-exit-scan.sh:1341`, `devcontainer-config/cc-isolated.sh:954`, `test/scripts/git-exec-state.bats:219-229`, FC1/bats-ges.txt

---

## Claim 3: "Off, the records and the walk are as before."

*Carried from r3, its claim 1.*


**Location:** `devcontainer-config/cc-exit-scan.sh:192-193`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the untagged snapshot's records and exit codes on two repositories, plus one read-failure message; does not establish identical failure messages for every untagged read fault (only the oversized embedded `.git` case was probed).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r1 (compound) scope: "Covers two things: the untagged record set, which matches the tagged set with its tag fields removed, and the call sites. It does not establish that the order of reads, or the first failure reported when two reads fail, is unchanged." · r2 (compound) scope: "Covers who calls the scan with `tags`, and the claim that untagged records equal tagged records once the two added fields are stripped, on the test repository. It does not establish that the untagged failure *reason* is the same when both `_snap_dotgit_target` and `_snap_dotgit` fail on one embedded `.git`, because the loop now runs the target read first (`cc-exit-scan.sh:1049-1052`). Only the stderr reason could di…" · r2: "the stderr reason could differ only when two reads fail at once; the exit code is 1 either way" (hand-back, on its Verified compound claim)

The records are the same. Executed: the default branch's `cc-exit-scan.sh` and HEAD's, untagged, on a scratch repository with linked worktrees, an embedded repo, a hooksPath, a remote and an insteadOf rule, and on `/workspace`: byte-identical output (49 and 625 lines).

The walk order did change in the untagged path, and one message changed with it. The embedded-repo loop now resolves the target before `_snap_dotgit`:

```bash
# devcontainer-config/cc-exit-scan.sh:1049-1055
      g="$(_snap_dotgit_target "$f")" || { rc=1; break; }
      # A container-form .git: walk your config as it will apply after a repair.
      [ -n "$g" ] || g="$(_snap_container_target "$f")" || { rc=1; break; }
      # Tag mode: a .git naming a linked worktree's private dir is in its context.
      _snap_tag=-; _snap_q="${g%/*}"
      if [ -n "$_snap_tagon" ] && [ -n "$g" ] && [ "${_snap_q##*/}" = worktrees ]; then _snap_tag="$(printf '%q' "$g")"; fi
      _snap_dotgit "$f" || { rc=1; break; }
```
(excerpt ends :1055; enclosing git_exec_snapshot() continues to its end — read)

On the default branch `_snap_dotgit "$f"` ran first. Its `_snap_file` → `_snap_size_ok` says "too large to hash" (`cc-exit-scan.sh:240`). `_snap_dotgit_target` → `_snap_first_line` says "too large to read". Executed with `GIT_EXIT_SCAN_MAX_FILE_BYTES=100` and a 2000-byte `sub/.git`: main prints `... sub/.git is too large to hash (2000 bytes, over 100): treat the checkout as unsafe`, HEAD prints `... is too large to read ...`, and both return rc=1. This is behavioural: the launcher's exit-scan reason text changes on the untagged path. It fails closed either way. The precise version: "Off, the records are as before; the embedded-repo loop reads each `.git` target before recording it, so an oversized one is reported as too large to read."

**Evidence:** `devcontainer-config/cc-exit-scan.sh:180-193`, `:236-244`, `:1046-1060`; `FC3/p1/out.txt` (oversize probe: `bash -c 'source DIR/cc-exit-scan.sh; GIT_EXIT_SCAN_MAX_FILE_BYTES=100; git_exec_snapshot REPO REPO'`, cwd `FC3/p1`, rc 1 both, 08:0xZ); `FC3/p1/untagged-cmp.txt`, `FC3/p1/{old,new}-r2.out`, `FC3/p1/{old,new}-_workspace.out` (untagged comparison, rc=0 both)

---

## Claim 4: "With a second argument (a worktrees/ dir) in tag mode, each git dir is walked in the context of the linked worktree it sits in: <real>/<first part>."

*Carried from r1, its claim 3.*


**Location:** `devcontainer-config/cc-exit-scan.sh:878-879`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how `_snap_nested` sets the context. It does not establish that the context is restored for a caller (it is: `_snap_tag` is declared `local` at `:881`).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

The code: `if [ -n "${2:-}" ] && [ -n "$_snap_tagon" ]; then f="${g#"$real"/}"; _snap_tag="$(printf '%q' "$real/${f%%/*}")"; fi` (`devcontainer-config/cc-exit-scan.sh:889`). Only the worktrees call passes the second argument: `_snap_nested "$real/worktrees" tag` (`:963`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:875-892`, `devcontainer-config/cc-exit-scan.sh:963`

---

## Claim 5: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo." (and the staging lines below it)

*Carried from r2, its claim 2.*


**Location:** `devcontainer-config/install.sh:510-512`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 scope: "Covers staging of the two files under `claude-home/devcontainer-config/` from the committed tree, in the fake-install tests. It does not establish the installed owner or mode on a real host (the research doc's `stat` host check covers that)." · r3 scope: "Covers the staging lines and the lib's path computation; does not establish the result inside a released image on a host, which `a51fee8b`'s `Live-verified: no` trailer says has not run."
**Scope:** Covers the staging into `claude-home/devcontainer-config/` from the committed tree, executed through the two staging tests in a fake repo. It does not establish the files' owner and mode inside a built image, which is the research doc's host `stat` check and has not been run.

`mkdir "$stage/claude-home/devcontainer-config" || exit 1` and `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`install.sh:511-512`). The lib finds the scan at `<lib>/../../devcontainer-config/` (`git-exec-state.sh:13`). Both staging tests passed, including the new assertion that an uncommitted edit to the scan is not staged.

Executed: `timeout 300 bats -f 'install.sh stages' test/cc-isolated-functions.bats` in the worktree, 2026-12-15T08:09Z, exit 0, 2/2 ok.

**Evidence:** `devcontainer-config/install.sh:510-512`; `test/cc-isolated-functions.bats:911-933`; `FC2/other-tests.txt`

---

## Claim 6: Rubric Status and Author-note cells marked Fixed: A1, A2, A4, A5, A6, A9, A10, A12, A13, A15, A17, A18, A19; C1, C2, C6, C16, C18, C19, C20; Carried-forward R3, A19 to A24

*Carried from r1, its claim 5.*


**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:19-31`, `:62-80`, `:92-111`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed row's fix as present in the code at HEAD. It does not cover A3, A8, A11, A16 and A20, which are Claims 6, 7, 8, 36 and 15. It does not cover C20's "the marker claim is checked at handoff" (Claim 51) or the merit of the Acknowledged rows (A7, A14).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers each note's stated fix being present at HEAD. It does not cover A8's note (Claim 4) or the "five of them" count in A20's note (Claim 18). It also does not establish that the notes' design choices are right." · r3 scope: "Covers that the removed symbols are gone and that the write needs `keep ID` at HEAD; does not re-judge whether the earlier rubrics' findings were complete." · r3 scope: "Covers each named fix's presence at HEAD (rows A3, A8 and A11 are Claims 6 to 8); does not re-judge whether each fix is the right one, and C20's "marker claim is checked at handoff" cannot be checked until the marker exists."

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

## Claim 7: Row A3 Author note: "`ges_baseline` branches on `answer_word`'s word: an option says the cycle closes the entry first, a line that picks no option says the entry stays open"

*Carried from r3, its claim 6.*


**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:64` (row A3)
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two refusal wordings at HEAD; does not affect the row's Fixed status (the branching on `answer_word` exists), only the wording its note quotes.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Verified (compound) · r3=Stale
**Replicate annotations:** r1 scope: "Covers the wording the note quotes against the messages at HEAD. It does not dispute the branching on `answer_word`, which still holds." · r2 (compound) scope: "Covers each note's stated fix being present at HEAD. It does not cover A8's note (Claim 4) or the "five of them" count in A20's note (Claim 18). It also does not establish that the notes' design choices are right."

At HEAD neither message says what the note says:

```bash
# scripts/lib/git-exec-state.sh:144-145
        "keep $1"|"drop $1"|"done $1") ges_refuse "$b: an answers file answers it (${out/ "$1" / }), and this mode reads only a closed entry" ;;
        *) ges_refuse "$b, and its answers file line (${out/ "$1" / }) picks no option ([1] or keep alone accepts)" ;;
```
(excerpt ends :145; enclosing ges_baseline() continues to :157 — read)

Neither line says "the cycle closes the entry first" or "the entry stays open". Row A13's fix (84d52584) replaced both wordings, and A13's own note is accurate. This is doc only, a review record: the note describes b1c37eac and not HEAD.

**Evidence:** `scripts/lib/git-exec-state.sh:140-146`; rubric rows A3 and A13

---

## Claim 8: A8 author note: "The digest prints `Section 7c took N s.` after the section, with a comment giving the per-repository cost."

*Carried from r2, its claim 4.*


**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:69`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r1 scope: "Covers the comment beside the timing line at HEAD. It does not dispute the printed line, which is Claim 26." · r3 scope: "Covers the comment beside the timing line; the printed line itself is Verified (Claim 27)."
**Scope:** Covers the comment beside the timing line at HEAD. It does not affect the timing line itself, which exists and prints (Claim 29).
**Kind:** doc only (rubric cell), `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:69`

The comment at HEAD is `# Shown because the scan's walk of the checkout is most of a digest's time.` (`scripts/dev-cycle.sh:433`) and gives no per-repository cost. Fix round 2 (84d52584) removed the figure, which row C19's own note records: "the digest comment gives the reason without a cost figure" (rubric `:110`). A8's note still describes the round-1 comment. The cell should say the comment gives the reason, as C19 says.

**Evidence:** `scripts/dev-cycle.sh:429-434`; rubric `:69`, `:110`

---

## Claim 9: Row A11 Author note: "an answer that leads with [1], 1 or keep accepts; seen or prose picks no option"

*Carried from r3, its claim 8.*


**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:72` (row A11)
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording at HEAD; does not affect A11's Fixed status (the complete-list claim it flagged is gone).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Verified (compound) · r3=Stale
**Replicate annotations:** r1 scope: "Covers the quoted message text against HEAD. It does not judge A11's finding, which A16 superseded." · r2 (compound) scope: "Covers each note's stated fix being present at HEAD. It does not cover A8's note (Claim 4) or the "five of them" count in A20's note (Claim 18). It also does not establish that the notes' design choices are right."

The note quotes a decline wording that 84d52584 (row A16) replaced. At HEAD the line reads `... not keep ([1] or keep alone accepts; seen or prose picks no option)` (`scripts/lib/git-exec-state.sh:137`). This is doc only (a review record). For the accuracy of the new wording, see Claim 35.

**Evidence:** `scripts/lib/git-exec-state.sh:137`; rubric rows A11 and A16

---

## Claim 10: Override-log row (C8): "mawk exits 2 on a failed write or close, so a full TMPDIR in `ges_split` prints NOT checked."

*Carried from r1, its claim 9.*


**Location:** `docs/reviews/override-log.md:1139`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers mawk 1.3.4 (the sandbox's `/usr/bin/mawk`) on a failed print and close, and how `ges_section` handles a non-zero `ges_split`. It does not establish this for another awk (gawk, busybox) or for a short write that reports success.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers mawk 1.3.4 20200120 (this sandbox's `/usr/bin/awk`) and the caller's handling of a non-zero `ges_split`. It does not cover another awk (gawk, busybox) installed as `awk`." · r3 scope: "Covers mawk 1.3.4 (this sandbox's `/usr/bin/awk`) and the `ges_split` call sites; does not establish the exit code for another awk (gawk, busybox) in another image."

Command: `awk 'BEGIN{print "x" > "/dev/full"}'`, cwd `FC1/`. Result: `awk: close failed on file /dev/full (No space left on device)`, exit 2 (`FC1/awk-full.txt`, 2026-12-15T08:09:16Z). In the lib, a failed split prints NOT checked: `ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }` (`scripts/lib/git-exec-state.sh:100`). The test "a comparison that fails is NOT checked, never unchanged" makes the split's awk fail and passed (`FC1/bats-ges.txt`, ok 12).

**Evidence:** `scripts/lib/git-exec-state.sh:72-78`, `scripts/lib/git-exec-state.sh:99-100`, `test/scripts/git-exec-state.bats:309-317`, FC1/awk-full.txt, FC1/bats-ges.txt

---

## Claim 11: Override-log row (C10): "0.13 s over 40 records beside a 7 s scan"

*Carried from r3, its claim 10.*


**Location:** `docs/reviews/override-log.md:1141`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's 40 records in this checkout; the number is time-varying (one record a day).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 scope: "Covers the order of magnitude of `ges_recorded` over this worktree's 40 records, none of which holds a hash line, so every record is read. It does not reproduce 0.13 s exactly (timings vary), and it does not cover the main checkout's cache state." · r2 scope: "Covers this checkout today, with a warm cache. The figure will grow with the record count, as the row says."

Executed: `ls docs/working/cycles/cycle-*.md | wc -l` gives 40. Timing `ges_recorded` with the reader lib loaded gives `ges_recorded real 0.141 s` (rc=1: no record holds a hash line). The function reads the records in glob order, oldest first:

```bash
# scripts/lib/git-exec-state.sh:112
ges_recorded() { local f; for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1; }
```

**Evidence:** `scripts/lib/git-exec-state.sh:112`; `FC3/awk-recorded.txt` (`bash -c 'source scripts/lib/dev-cycle-read.sh; source scripts/lib/git-exec-state.sh; ROOT_REAL=...; time ges_recorded'`, cwd worktree, exit 0, 08:08:35Z)

---

## Claim 12: Override-log row (C9): "or the corpus passes 150 cases, where the test now refuses"

*Carried from r3, its claim 11a.*


**Location:** `docs/reviews/override-log.md:1140`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counter and the refusal; does not establish that every `both` call is counted outside the one test (only the differential test calls it).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1 (compound) scope: "Covers each listed statement at HEAD. It does not re-measure C9's "47 to 52 s of its file's about 90 s", and it does not judge the rows' dispositions." · r2 scope: "Covers the counter and the refusal. It does not establish run time (Claim 8b)."

```bash
# test/scripts/git-exec-state.bats:50, :217
    local ca rule; rm -f .git/cw-git-exec-state; NT=$((NT + 1))
    [ "$NT" -le 150 ] || { echo "the corpus has $NT cases: move this test to its own file"; return 1; }
```

An instrumented copy counted 116 cases at HEAD.

**Evidence:** `test/scripts/git-exec-state.bats:49-60,215-217`; `FC3/counts.txt`, `FC3/count-run.txt` (instrumented copy under `FC3/m-count`, `bats -f 'the accept rule is a filter'`, exit 0, 08:07:19Z–08:07:50Z)

---

## Claim 13: Override-log row (C9): "The differential test takes 47 to 52 s of its file's about 90 s"

*Carried from r3, its claim 11b.*


**Location:** `docs/reviews/override-log.md:1140`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one run in this sandbox; timing depends on host load, so the recorded figures cannot be reproduced as such.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2 scope: "Timing depends on the host. This run measured lower figures and cannot reproduce the reviewer's environment." · r1: not re-measured (its Goal-Alignment "Out of scope")

In this run the whole file took 71 s (08:04:11Z–08:05:22Z) and the differential test alone took about 31 s (08:07:19Z–08:07:50Z, instrumented copy). That is about 44% of the file, against the row's 52–58%. The direction holds: it is the largest single test. The absolute figures are a past measurement under different load. Checking them would need the original run's host state.

**Evidence:** `FC3/bats-start.txt`, `FC3/count-time.txt`

---

## Claim 14: Override row (A14): "A later `[2]` does refuse"

*Carried from r2, its claim 11.*


**Location:** `docs/reviews/override-log.md:1143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1 (compound) scope: "Covers each listed statement at HEAD. It does not re-measure C9's "47 to 52 s of its file's about 90 s", and it does not judge the rows' dispositions." · r2 scope: "Covers the existence of both assertions, which pass at HEAD. It does not establish that every attribute format GES_PERL parses is pinned: the `commondir-file` attribute regex and the hooks `missing` value are pinned only indirectly, through test 3's "unchanged"." · r2 scope: ""Only writer" covers persistent files (the baseline in the common git dir). The lib also writes temp files under `ges_run`'s private TMPDIR (`ges_snapshot`'s `$1.raw`/`.why`/`.kept`, `ges_split`'s four files), and those are removed." · r2 scope: "Covers `ges_run`'s returns. A signal that kills the shell is the acknowledged leak." · r3 scope: "Covers the named functions and tests; "only writer" means the only write to the repository or the common git dir (the section writes temp files under `ges_run`'s TMPDIR); does not cover an interrupted run's leftover temp dir, which C11's own row acknowledges."
**Scope:** Covers a `Q-NNN: [2]` answers-file line against a recorded `[1]` inside the entry's date window, and the edit of the closing line itself. It does not cover a `[2]` in a shape `check_answer` does not read (`**Q-001:** [2]`, lower case): those write (corpus cases 54 to 63 in `FC2/corpus-log-116.tsv`), as the row's residual says.

Corpus cases "a file line that reads another option" (r) and "the file line changed after the close" (r) passed (`git-exec-state.bats:196,214`). An extra case run here, "older answers file with another option", printed `refuse baseline` against `skip Q-001: its entry in docs/working/questions.md reads keep but docs/human-author/answers-11-1-26.txt:1 reads drop` (`FC2/extra-log.tsv`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1485`; `test/scripts/git-exec-state.bats:196,214`; `FC2/extra-run2.txt`, `FC2/extra-log.tsv`

---

## Claim 15: Section 9, unit doc "For the dev cycle", first bullet ("file the entry (a `you: judgment` entry with `[1] accept` and `[2] not accepted` since section 9's route design ...)"), and section 8's note ("Replaced by section 9 ... are no longer in the lib")

*Carried from r1, its claim 16.*


**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:133`, `docs/working/research-2026-12-07-git-exec-state-c2.md:169`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the route named in the bullet and the removal of the named symbols. It does not cover section 8's body, which the note marks as history.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers the route and the step reference. The host checks in `:135-145` were not run." · r3 scope: "Covers the route and the cross-reference; "step 0.4" is read as step 0's item 4, "The digest"."

The skill files `you: judgment` with `` `[1] accept` `` and `` `[2] not accepted` `` (`skills/dev-cycle/SKILL.md:446`). `rg 'GES_ENTRY_AWK|GES_ADDED_AWK|GES_FILE_AWK|ges_filed' scripts test skills` finds nothing. The only remaining `you: fyi` statements about 7c are in section 8 (`:210`, `:211`), which `:169` marks as replaced.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:133`, `docs/working/research-2026-12-07-git-exec-state-c2.md:169`, `skills/dev-cycle/SKILL.md:446`

---

## Claim 16: Section 8 note: "Its rule, its residuals and the code it describes (`GES_ENTRY_AWK`, `GES_ADDED_AWK`, `GES_FILE_AWK`, `ges_filed`) are no longer in the lib."

*Carried from r2, its claim 13.*


**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:169`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Scope:** Covers the four symbols named. It does not re-check the four statements the note says are left as written.

`grep -rn 'GES_ENTRY_AWK\|GES_ADDED_AWK\|GES_FILE_AWK\|ges_filed\|ges_names\|GES_OK_AWK' scripts skills test` returned no lines (paraphrased, no quote available because the claim is about the absence of code).

**Evidence:** `scripts/lib/git-exec-state.sh:1-161`

---

## Claim 17: Section 9, "The rule" and "The property ... holds by construction ... The lib reads no line of the questions files or the answers files itself. The differential test ... asserts the stronger two-way form"

*Carried from r2, its claim 14.*


**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:225-233`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 scope: "Covers the accept property (written implies keep) over the corpus and two widening mutations, by static reading of the only path to the write, and the absence of any read of those files in the lib. It does not establish the property against a separate `--check-answer` process when main moves between the two runs (the claim says "same process"). It also does not cover what `check_answer` reads as keep: text after `[1…" · r3 scope: "Covers the comparison against `approval()`; does not establish behaviour if `approval()` changes." · r1+r2+r3: the property is checked inside one process; nothing is claimed about a separate --check-answer run if the default branch moves between the two · r2: "Inside ges_run's subshell set -e is off, because the subshell sits in a || list. The --check-answer process runs with it on. I found no input where the two differ." · r2+r3: the test's "if and only if" holds only because every corpus heading pins the hash in lowercase; a heading that is not 7c's, or an uppercase-hex one, prints keep and refuses (a narrowing)
**Scope:** Covers the one-way property (write implies `keep ID` printed in the same process), checked over 116 + 8 cases and two widening mutations, and the two-way form under a pinned heading. Not established: (a) the "only if" direction when the heading is not pinned. An uppercase-hex heading prints `keep` and refuses, which is a narrowing, and the corpus helper always pins lowercase. (b) Identity between the in-process call (inside `ges_run`'s subshell, where `set -e` is inactive because the subshell sits in a `||` list) and the `--check-answer` process (`set -e` active). No input found here makes them differ, and the reader lib states that `check_answer` "reaches no need_root ... and set -e need not hold" (`dev-cycle-read.sh:39-41`). (c) Main moving between two separate runs.

Write path: the only `mv` follows `case "$out" in "keep $1") ;;` and every other arm `return`s (`git-exec-state.sh:133-147`, all of `ges_baseline` `:130-157`, read). The lib names no questions or answers path (paraphrased, no quote available because the claim is about absence: `grep -n 'questions\|human-author\|answers-' scripts/lib/git-exec-state.sh` matches only comments and message text).

Executed:
1. The corpus with per-case logging (a scratch copy of the test with `DC` pinned to the worktree): `timeout 400 bats -f 'accept rule is a filter' FC2/count.bats`, cwd `FC2`, 2026-12-15T08:12:06Z, exit 0. 116 cases: 64 `baseline written`, 39 `declined`, 13 `refuse baseline`, and every written case has `--check-answer` = `keep Q-001`.
2. Eight extra cases (CRLF file, no Opened:, executable answers file, entry in both files, label `keep` then `Q-001: [2]`, `1 yes`, `keep it`, an older-dated answers file with `[2]`): `timeout 300 bats FC2/extra.bats`, 2026-12-15T08:10Z, exit 0, with no write unless `keep`.
3. Mutation "widen": `"keep $1"|"unrecognized $1") ;;`. The differential test failed with `seen, then: 1. **Answer:** [2]: written, but --check-answer: unrecognized Q-001`.
4. Mutation "open" (candidate 11, `answer_word` applied before the case): it failed at `an open entry a file answers seen: want r, got: declined: ...`. That failure came from the pinned word, not from the property check, because the `[1]` file case comes later in the corpus.

**Evidence:** `scripts/lib/git-exec-state.sh:130-157`; `test/scripts/git-exec-state.bats:49-60,147-218`; `FC2/corpus-log-116.tsv`, `FC2/count-run3.txt`, `FC2/extra-run2.txt`, `FC2/extra-log.tsv`, `FC2/probes.txt`

---

## Claim 18: Unit doc "Other choices": "An open entry that an answers file answers refuses in two wordings, each naming the file and line ...; the `declined:` line's word after "reads" is `check_answer`'s own ...; the skill routes on it, the usage line declares it and the corpus asserts it in every decline case"

*Carried from r3, its claim 15.*


**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:288`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two refusal wordings, the declared word and the corpus assertion; the same sentence's claim that the messages "never" say what the cycle does next is Claim 33 (Incorrect).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none

The word comes from `${out% "$1"}` (`scripts/lib/git-exec-state.sh:137`). The usage line declares `(WORD its drop, done or unrecognized)` (`scripts/dev-cycle.sh:94`). The `d` arm of `both` asserts `reads ${ca% Q-001} to --check-answer` (`test/scripts/git-exec-state.bats:58`). The two open-entry wordings are pinned at `:208`, `:210` and `:212`. The test passes.

**Evidence:** `scripts/lib/git-exec-state.sh:136-146`; `scripts/dev-cycle.sh:91-94`; `test/scripts/git-exec-state.bats:58,205-212`; `FC3/bats-ges.txt`

---

## Claim 19: Section 9, "Where a range-line reader would touch this rule": "If it adds a new printed shape for an answered entry, `ges_baseline`'s last case arm refuses it as a line in no known shape. The skill's 7c paragraph names `keep Q-NNN from PATH:LINE` once."

*Carried from r1, its claim 13.*


**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a new shape that `answer_word` passes through unchanged. It does not cover a new shape ending in " from " after `keep|drop|done|unrecognized ID`, which `answer_word` would strip and the `*)` arm would word as an answers-file reading (a refusal either way).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers the two touch points and the `*)` arm. A new shape that `answer_word` also maps (`OPTION ID from ...`) goes to the answers-file refusals, not to "no known shape". Both refuse." · r3 scope: "Covers new shapes that `answer_word` does not rewrite; a new shape of the form `OPTION ID from ...` is stripped by `answer_word` and refused with the "an answers file answers it" wording instead. It still refuses, but not "as a line in no known shape"."

The last arm: `"$out") ges_refuse "--check-answer printed a line in no known shape for $1" ;;` (`scripts/lib/git-exec-state.sh:143`). It is reached when `answer_word` returns its input unchanged: `*) printf '%s\n' "$1" ;;` (`scripts/lib/dev-cycle-read.sh:1415`). `grep -o 'keep Q-NNN from PATH:LINE' skills/dev-cycle/SKILL.md | wc -l` prints 1.

**Evidence:** `scripts/lib/git-exec-state.sh:140-146`, `scripts/lib/dev-cycle-read.sh:1414-1416`, `skills/dev-cycle/SKILL.md:447`

---

## Claim 20: Section 9, Residuals: "at 6c96f1b8, 64 of its 114 cases write a baseline, 39 decline and 11 refuse, and 44 of the 64 carry other text beside an accept word (41 from the loop over the shapes ...; R3's prose objection before `Q-001: [1]`; and the two cases with the text on the answer's own line ...). The review's fix round adds two refusing cases ..., 116 in all."

*Carried from r1, its claim 14.*


**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case counts by outcome at 6c96f1b8 and HEAD, and the 44 by the doc's own three sources. It does not cover the "five of them" breakdown inside the 41 (Claim 15). It also does not count case 62, an answers-file `Q-001: [1]` followed by a line `but revert it first`, which writes too but is outside the doc's stated sources.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers the counts at HEAD (116 cases: 64 written, 39 declined, 13 refused = the 6c96f1b8 figures + 2 refusals) and the 41 + 1 + 2 = 44 sources. Not re-run at 6c96f1b8 itself. The "five" sub-count is Claim 18." · r3 scope: "Covers the counts at HEAD (64 written, 39 declined, 13 refused, 116 total), which equal the doc's 114 plus two refusing cases; the 6c96f1b8 counts were not rerun at that commit."

Method: an instrumented copy of each commit logged each `both` case's label and outcome (`git archive <commit> scripts devcontainer-config test/scripts/git-exec-state.bats | tar -x` into `FC1/cnt-<commit>`, then `bats -f 'the accept rule is a filter'`). Three labels hold a newline, so the raw line counts are 117 and 119.

Results:
- 6c96f1b8: 64 written, 39 declined, 11 refused, 114 cases.
- HEAD: 64 written, 39 declined, 13 refused, 116 cases.
- Written at 6c96f1b8: 41 from the shapes loop, plus `R3: No, revert this., a two-commit move, Q-001: [1]`, plus `Q-001: [1], but revert it` and `Q-001: keep, but revert it`, which makes 44.

(`FC1/cases-6c96f1b8.tsv`, `FC1/cases-HEAD.tsv`.)

**Evidence:** `test/scripts/git-exec-state.bats:147-218`, FC1/cases-6c96f1b8.tsv, FC1/cases-HEAD.tsv

---

## Claim 21: "(41 from the loop over the shapes, of which five carry `seen` or another question's line and the rest an objection ...)" and rubric A20's note "the 44 are 'other text beside an accept word', five of them not objections"

*Carried from r1, its claim 15.*


**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`, `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:81`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the breakdown of the 41 written shape cases. It does not change the 41 or 44 totals (Claim 14).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r2 scope: "Covers the count of the 41 written loop cases. Five is right as a count of shapes, not of cases." · r3 (compound) scope: "Covers the counts at HEAD (64 written, 39 declined, 13 refused, 116 total), which equal the doc's 114 plus two refusing cases; the 6c96f1b8 counts were not rerun at that commit."
**Behavioural or doc-only:** doc only (research doc `:313`, rubric note `:81`).

Five distinct shapes carry `seen` or another question's line: `seen, but revert it`, `Q-001: seen, but revert it`, `seenx`, `- **Answer:** seen` and `Q-002: seen`. Counted as cases, eight of the 41 written cases carry them, because three of these shapes write in both placements (`FC1/cases-6c96f1b8.tsv`, written rows 11 to 13 and 20 to 24). The sentence counts the 41 as cases, so "five" should be "eight (five shapes)". Two of them, `seen, but revert it` and its `Q-001:` form, also carry an objection.

**Evidence:** `test/scripts/git-exec-state.bats:150-158`, FC1/cases-6c96f1b8.tsv

---

## Claim 22: Section 9 Size: "Measured in the review section of `docs/working/research-2026-12-15-git-exec-state-answer-filter.md` (`git diff --numstat refs/heads/main -- . ':!docs'`)"

*Carried from r2, its claim 19.*


**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:322`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r3 scope: "Covers the pointer and the 752 figure; does not judge whether the Review section is meant to be filled before merge."
**Scope:** Covers whether the cited section holds a measurement. The size itself is in Claim 50.
**Kind:** doc only, `docs/working/research-2026-12-07-git-exec-state-c2.md:322`

The cited section is a placeholder: `## Review` then `(filled in by the review-fix loop)` (`research-2026-12-15-git-exec-state-answer-filter.md:119-121`), and no other line of that doc gives a measured size (its `:65` is an estimate, "about 650"). Measured here: 699 code lines at HEAD (Claim 50). Fix: give the figure (699 at 84d52584 and HEAD), or fill in the Review section.

**Evidence:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:65,119-121`

---

## Claim 23: "Superseded (2026-12-15): the added-lines rule this doc records never reached the default branch. The owner's Q-459 [3] replaced it with a filter on the answer reader"

*Carried from r2, its claim 20.*


**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 scope: "Covers the default branch's history as of `refs/heads/main` at 105ee6ed. It does not cover other branches." · r3 scope: "Covers the Q-459 answer and the branch's absence from main."
**Scope:** Covers Q-459's answer and option text. "Never reached the default branch" was checked as: none of the removed symbols is on `refs/heads/main`'s copy of the lib (the lib does not exist on main).

`Q-459: [3] (from docs/human-author/answers-12-14-26.txt:1)`, with option `| **[3] pause for redesign** | Rebuild the rule as a filter on `--check-answer` in a new brief |` (`docs/working/questions-archive.md`, entry `### Q-459 · blocked-2026-12-09-git-exec-state-accept-rule-2` at :14537).

**Evidence:** `docs/working/questions-archive.md:14537-14560`

---

## Claim 24: Research 2026-12-15, "What exists": "(257 lines at the carry-over commit a51fee8b) ... Lines 109 to 253 are the added-lines rule: four awk programs ... and seven functions"; "`approval()` (`scripts/build-loop.sh:1990-2009`)"; "`skills/dev-cycle/SKILL.md:445-448`"; Gotchas "`dev-cycle-read.sh:36-42`"

*Carried from r1, its claim 18.*


**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:14-19`, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:35`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and line ranges at the commits they describe and at HEAD. It does not cover the doc's design reasoning.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers line counts and ranges at the commits named (a51fee8b, and HEAD for the build-loop and skill ranges)." · r3 scope: "Covers each count and line range at the named commit."

- `git show a51fee8b:scripts/lib/git-exec-state.sh | wc -l` gives 257. Line 109 there opens `# The accept rule (brief 2026-12-09-...`, and line 253 is the `}` closing `ges_baseline`.
- The definitions at a51fee8b, by grep: `GES_OK_AWK= GES_ENTRY_AWK= GES_ADDED_AWK= GES_FILE_AWK= ges_entry() ges_at() ges_filed() ges_files() ges_refuse() ges_decline() ges_baseline()`. That is four awk programs and seven functions.
- `approval() {` is at `scripts/build-loop.sh:1990`, and its closing `}` at `:2009`.
- The ANSWER_HEADING gotcha is at `scripts/lib/dev-cycle-read.sh:36-40`, inside the cited range.

**Evidence:** `scripts/build-loop.sh:1990-2009`, `scripts/lib/dev-cycle-read.sh:36-40`, `skills/dev-cycle/SKILL.md:445-448`

---

## Claim 25: Research 2026-12-15, Invariants: "`--git-exec-baseline` prints one line and exits 0 ... (`scripts/dev-cycle.sh:91-92`; the skill reads those words)"

*Carried from r1, its claim 19.*


**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`
**Type:** Staleness / Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited line range. It does not dispute the invariant, which holds (Claim 23).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 scope: "Covers the line reference only. The behaviour is Claim 27." · r3 scope: "Covers the line citation only; the behaviour is Verified in Claim 25."
**Behavioural or doc-only:** doc only (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`).

At 74f620c3 the mode's usage text was two lines (91-92). At HEAD it is four: `#   --git-exec-baseline  write section 7c's baseline ...` through `... (WORD its drop, done or unrecognized) or "refuse baseline: WHY".` (`scripts/dev-cycle.sh:91-94`). The outcome list that the invariant names is on `:93-94`.

**Evidence:** `scripts/dev-cycle.sh:91-95`

---

## Claim 26: Failure-modes table: "The `*)` arm refuses, naming the ID and saying the line has no known shape"

*Carried from r2, its claim 23.*


**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:88`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Scope:** Covers the arm's message. The line itself is not printed.

`"$out") ges_refuse "--check-answer printed a line in no known shape for $1" ;;` (`git-exec-state.sh:143`).

**Evidence:** `scripts/lib/git-exec-state.sh:140-146`

---

## Claim 27: Research 2026-12-15, "For the dev cycle": Q-434 [2] ("only `seen`, `[1]` or `keep`") and Q-459 [3] (a filter on `--check-answer`); "The override-log row of 2026-09-27 (`integrate/q076`, 'revisit if a real checkout exceeds ~10 s per snapshot')"; "The differential test's run time has a detector: the test refuses past 150 cases."

*Carried from r1, its claim 20.*


**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:112-116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited answers, the existing override row and the test refusal. It does not re-measure the scan-cost numbers (7 to 9 s warm, 19.75 s cold). This run's digest gives 6 s for section 7c, warm (Claim 26).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers the archived entries' recorded answers and options." · r3 scope: "Covers the size at 6c96f1b8 and the quoted answers; does not judge whether the narrowing needs a new owner question (rubric row C17)."

- Q-434 is answered `Q-434: [2]`, and its option [2] reads `**[2] Only `seen`, `[1]` or `keep`**` (`docs/working/questions-archive.md:13312`, `:13322`).
- Q-459 is answered `Q-459: [3] (from docs/human-author/answers-12-14-26.txt:1)`, and its option [3] reads "Rebuild the rule as a filter on `--check-answer` in a new brief" (`:14539`, `:14551`).
- The 2026-09-27 `integrate/q076` row exists (`docs/reviews/override-log.md:152`).
- The 150-case refusal is at `test/scripts/git-exec-state.bats:217`.

**Evidence:** `docs/working/questions-archive.md:13310-13325`, `docs/working/questions-archive.md:14537-14552`, `docs/reviews/override-log.md:152`, `test/scripts/git-exec-state.bats:217`

---

## Claim 28: Scan cost: "7 to 9 s warm and 19.75 s on a cold cache on this checkout (77 `.git` entries at 70 to 90 ms each; sections 1 to 7b take 1.4 s), and each worktree or cloned repo adds about 0.1 s"

*Carried from r2, its claim 25.*


**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:115`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Unverifiable · r3=Verified
**Replicate annotations:** r3 scope: "Covers the warm band (one run: 7c 8 s of an 8.72 s digest) and the override-log row; the 77-entry count and the cold-cache figure are past measurements (the untagged scan of `/workspace` today records 72 `dotgit` entries) and were not reproduced." · r1: not re-measured (its Goal-Alignment "Out of scope")
**Scope:** One warm run, partly consistent. The cold-cache figure, the `.git` count and the per-repo increment were not reproduced.

Executed in the worktree, 2026-12-15T08:07:21Z: `timeout 300 bash scripts/dev-cycle.sh`, exit 0, `7.301 total`, with `Section 7c took 6 s.`. That leaves about 1.3 s for the rest, consistent with "1.4 s". It ran while a bats probe was also running.

**Evidence:** `FC2/digest-out.txt`, `FC2/digest-time.txt`

---

## Claim 29: "under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh" (build-loop.sh's copy of GATE_CODE)

*Carried from r1, its claim 21.*


**Location:** `scripts/build-loop.sh:576-577`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's agreement with GATE_CODE. It does not test `--approved`'s heading choice.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers the header against the lib's regex." · r3 scope: "Covers the header's copy of the regex's paths."

GATE_CODE is `'^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`).

**Evidence:** `scripts/build-loop.sh:573-578`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 30: Usage: "--git-exec-baseline Q-NNN (the one mode that writes ...)"; "write section 7c's baseline ... when --check-answer's reading of Q-NNN is "keep Q-NNN" and the entry's heading is ... One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: Q-NNN's answer ... reads WORD to --check-answer ..." (WORD its drop, done or unrecognized) or "refuse baseline: WHY"."

*Carried from r1, its claim 22.*


**Location:** `scripts/dev-cycle.sh:15`, `scripts/dev-cycle.sh:91-95`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stdout and the exit status for each outcome and fault path. Stderr is not covered: a perl `die` or a `mktemp` error goes there, beside the one stdout line. A bad argument and a missing default branch exit 1, as the header's exit paragraph says.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers the mode's exits after the default-branch check. As the header says, exit 1 is used for bad usage, no default branch, not a git repo, or a missing reader lib. A set-u death prints one stdout line (its stderr message is outside the contract)." · r3 scope: "Covers stdout and the exit code on every `ges_baseline` branch, the lib-missing line and bad usage; "one line" refers to stdout (git's stderr is not counted), and the default-branch and not-a-repo exits go to stderr with exit 1, as the header says." · r1: "stderr can carry extra text beside the one stdout line" (hand-back)

Each outcome prints one `echo` and returns: the decline (`scripts/lib/git-exec-state.sh:125`, `:137`), refusals (`:124`, `:138-149`), `changed again:` (`:153`) and `baseline written:` (`:156`). Two paths also exit 0:
- The lib being absent: `ges_ok || { echo "refuse baseline: lib/git-exec-state.sh is missing ..."; exit 0; }` (`scripts/dev-cycle.sh:239`).
- A death inside the run: `ges_run` prints one line, `[[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"` (`scripts/lib/git-exec-state.sh:161`). The mode then `exit`s with that status, which is 0.

`bmode` asserts status 0 on every corpus case (`test/scripts/git-exec-state.bats:42`), and the WORD is asserted in every decline case (`:58`). A bad argument exits 1 (`:243`). All passed (`FC1/bats-ges.txt`).

**Evidence:** `scripts/dev-cycle.sh:15`, `scripts/dev-cycle.sh:91-95`, `scripts/dev-cycle.sh:147-148`, `scripts/dev-cycle.sh:235-241`, `scripts/lib/git-exec-state.sh:124-161`, `test/scripts/git-exec-state.bats:42`, `test/scripts/git-exec-state.bats:58`, `test/scripts/git-exec-state.bats:242-243`, FC1/bats-ges.txt

---

## Claim 31: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree (cc-exit-scan.sh's snapshot)." / "Exit: ... --git-exec-baseline's refusals too); 1 bad usage (for --git-exec-baseline, an argument that is not one Q-NNN) ..."

*Carried from r1, its claim 23.*


**Location:** `scripts/dev-cycle.sh:111-115`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the baseline mode's writes (only its own file, by test) and the digest's 7c temp dir (removed by `ges_run`). It does not cover a digest interrupted inside 7c, which leaves the temp dir behind (override row C11). It also does not establish by execution that a plain digest writes nothing in the common git dir; by reading, `ges_section` writes only under `$D`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers section 7c's temp directory and the absence of a write in `ges_section`. The earlier sections' single temp file was not re-audited." · r3 scope: "Covers a normal digest run; an interrupted run leaves `ges_run`'s temp dir (override-log C11), and the "whole working tree" is the scan's `_snap_find` over the checkout."

`ges_run` makes the temp dir and removes it: `d="$(mktemp -d)" ...; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` (`scripts/lib/git-exec-state.sh:160`). The baseline-mode test hashes every file under `.git` and `$HOME` before and after the write, and finds the same set apart from the baseline (`test/scripts/git-exec-state.bats:252-256`). `--git-exec-baseline 'Q-001 x'` exits 1 with "needs one Q-NNN" (`:243`). Both passed (`FC1/bats-ges.txt`). The digest on this worktree exited 0 (`FC1/digest.txt`).

**Evidence:** `scripts/dev-cycle.sh:111-115`, `scripts/lib/git-exec-state.sh:158-161`, `test/scripts/git-exec-state.bats:243`, `test/scripts/git-exec-state.bats:252-256`, FC1/bats-ges.txt, FC1/digest.txt

---

## Claim 32: "Shown because the scan's walk of the checkout is most of a digest's time." / `Section 7c took N s.`

*Carried from r3, its claim 27.*


**Location:** `scripts/dev-cycle.sh:810-815`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the line measures (from before `ges_recorded` to after `ges_run`, whole seconds) and that it prints only when the lib loads; one run on this checkout.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 scope: "Covers this worktree on one warm run. Seconds are whole (`$SECONDS`), so a sub-second split is not measured. It does not establish the claim for other checkouts." · r2 scope: "The line measures `ges_recorded` plus `ges_run ges_section` in whole seconds (`$SECONDS`, truncated). It is printed only when `ges_ok` loads the lib."

```bash
# scripts/dev-cycle.sh:812-814
else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true
  # Shown because the scan's walk of the checkout is most of a digest's time.
  echo "Section 7c took $((SECONDS - ges_t)) s."; fi
```

The line sits in the `else` of `if ! ges_ok`, so a missing lib prints no timing. Executed: `Section 7c took 8 s.` in an 8.72 s digest.

**Evidence:** `scripts/dev-cycle.sh:810-815`; `FC3/digest.txt` line 354; `FC3/digest-time.txt`

---

## Claim 33: GATE_CODE comment: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh)"; "build-loop.sh's header repeats it"

*Carried from r1, its claim 25.*


**Location:** `scripts/lib/dev-cycle-read.sh:1059-1064`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex and its three tied copies (the lib's `ges_load`, `install.sh`'s staging, and the skill's PATHS line). It does not test floor's refusal on these paths end to end.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers the regex, the skill's three copies and the tests that pin them." · r3 scope: "Covers the regex, the copies the tests hold, and the count of 1 + 1 + 8 + 1 = 11."

The regex matches both files (test "the scan and each file it sources ...", ok 9 in `FC1/bats-ges.txt`). The skill's PATHS copy is pinned by "SKILL.md step 0.1's image-lag paths are GATE_CODE's" (ok, `FC1/bats-orch.txt`). `ges_load` checks both files: `for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"; do` (`scripts/lib/git-exec-state.sh:16`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1055-1064`, `scripts/lib/git-exec-state.sh:14-21`, `test/scripts/build-loop-orchestrator.bats:611-618`, FC1/bats-ges.txt, FC1/bats-orch.txt

---

## Claim 34: check_answer's contract: "a caller that reads it (build-loop.sh --approved, lib/git-exec-state.sh's ges_baseline) calls check_answer in its own shell, its output to a file"; "A bare "keep ID", "drop ID" or "done ID" is an entry marked ANSWERED (row 22), and a line ends " from PATH:LINE" only when the entry is open (row 21; an open entry no file answers prints "open ID")."

*Carried from r1, its claim 26.*


**Location:** `scripts/lib/dev-cycle-read.sh:1330-1331`, `scripts/lib/dev-cycle-read.sh:1368-1371`
**Type:** Invariant / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every print site of `check_answer` (`:1422-1491`, read whole). It does not cover `unrecognized ID`, which the sentence does not name; that too is printed bare only for an ANSWERED entry. It also does not cover the row-12 case: an open entry with no Opened: date that a file names prints a skip, not "open ID".
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers every print site of `check_answer` (`:1422-1491`, read whole). It does not cover `ANSWER_AWK`'s parse of an odd entry, which is the reader's own tested contract." · r3 scope: "Covers every print site of `check_answer` (`:1422-1491`, read whole); does not establish that future rows keep the property (the comment asks that they change together)."

Every print site, read whole:
- Bare result lines come from two places. One is `ANSWER_HEADING="$head"; echo "$hit $a"; return` on the no-Opened path (`scripts/lib/dev-cycle-read.sh:1455`), which is reached only when `hit == open` (`:1450`), so it prints `open ID`. The other is `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi` (`:1491`).
- The awk sets `hit` to open unless the entry is ANSWERED: `print (!answered ? "open" : done ? result : "unrecognized")` (`:1227`).
- So a bare keep, drop or done means ANSWERED, and " from " appears only when `hit == open`.
- Every other print is a `skip` (`:1422-1488`).
- `ges_baseline` makes the call as described: `check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"` (`scripts/lib/git-exec-state.sh:133`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1222-1228`, `scripts/lib/dev-cycle-read.sh:1419-1492`, `scripts/lib/git-exec-state.sh:133`

---

## Claim 35: Rows 21 and 22 name t20; legend "t20  git-exec-state.bats  the accept rule is a filter on --check-answer"

*Carried from r1, its claim 27.*


**Location:** `scripts/lib/dev-cycle-read.sh:1364-1365`, `scripts/lib/dev-cycle-read.sh:1393`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the legend prefix starting exactly one `@test` title, and t20 exercising rows 21 and 22. It does not establish that t20 covers every sub-case of row 22 (the "R1 unrecognized against a recorded H" case is exercised by the file cases at `test/scripts/git-exec-state.bats:201-204`).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (compound) scope: "Covers every print site of `check_answer` (`:1422-1491`, read whole). It does not cover `ANSWER_AWK`'s parse of an odd entry, which is the reader's own tested contract." · r3 (compound) scope: "Covers every print site of `check_answer` (`:1422-1491`, read whole); does not establish that future rows keep the property (the comment asks that they change together)."

`timeout 300 bats -f "contract table names only tests that exist" test/scripts/dev-cycle.bats` passed (`FC1/bats-dc.txt`, 08:09:46Z). Row 21 is exercised by the three open-entry file cases (`test/scripts/git-exec-state.bats:207-212`), and row 22 by every `w` case.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1363-1393`, `test/scripts/dev-cycle.bats:1173-1190`, `test/scripts/git-exec-state.bats:147`, FC1/bats-dc.txt

---

## Claim 36: Lib header: "cc-exit-scan.sh's git_exec_snapshot of the main checkout in tag mode ... and this container's global config, standard worktrees dropped by the scan's tags, values and path parts with an @ hashed ... against a baseline in the common git dir that only ges_baseline writes. The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2)."

*Carried from r1, its claim 28.*


**Location:** `scripts/lib/git-exec-state.sh:3-9`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tested plants and secrets (hooks, fsmonitor, filter; URL userinfo, insteadOf tokens, a made-local path). It does not cover `core.sshCommand` or a pager plant (not tested; the git reads are hardened). It does not cover a token in a made-local path that has no `@` (override row C8), and it does not cover worktrees that hold a `config.worktree`, which are kept, not dropped (Claim 30).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2 scope: "Covers the plants tested (hooks pre-commit, post-checkout, reference-transaction, post-index-change, pre-auto-gc; fsmonitor; clean and smudge filters) and the read faults tested. As C15 noted, `core.sshCommand` is not planted. The sandbox runs no network, so transport paths were not exercised." · r3 (compound) scope: "Covers the cases tests 1–5 and 8–12 exercise; does not establish hashing of a key subsection made only of `[A-Za-z0-9._/-]` (`nm()` keeps it raw, so a token-shaped subsection with no `:`/`@` prints in clear), nor every hook/filter `git` could run (test 11 plants five hooks, fsmonitor and a filter)." · r1: "there is no core.sshCommand or pager plant in the 'reads run nothing' test" (hand-back)

All passed (`FC1/bats-ges.txt`):
- ok 11, "the reads run nothing": the plants leave no marker, and unhardened `git status` sets it as a control.
- ok 4, "values ... never reach the output or the baseline": `run ! grep -q SECRET .git/cw-git-exec-state`.
- ok 10, NOT-checked cases: an unparseable global include, an unreadable hooks dir, an unsearchable worktree dir, a missing scan, and a scan dying under `set -u`.
- ok 12: a comparison that fails.

**Evidence:** `scripts/lib/git-exec-state.sh:3-9`, `scripts/lib/git-exec-state.sh:59-69`, `test/scripts/git-exec-state.bats:130-140`, `test/scripts/git-exec-state.bats:273-317`, FC1/bats-ges.txt

---

## Claim 37: "By physical path: run through a link to scripts/, a logical ../.. names a dir a session can write."

*Carried from r1, its claim 29.*


**Location:** `scripts/lib/git-exec-state.sh:12-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a symlinked `scripts/` beside a decoy scan. It does not cover a symlinked `scripts/lib/` alone (`cd -P` resolves that too, by reading).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2 scope: "Covers a symlinked `scripts/` directory. A symlinked `scripts/lib/` alone was not tested." · r3 (compound) scope: "Covers the cases tests 1–5 and 8–12 exercise; does not establish hashing of a key subsection made only of `[A-Za-z0-9._/-]` (`nm()` keeps it raw, so a token-shaped subsection with no `:`/`@` prints in clear), nor every hook/filter `git` could run (test 11 plants five hooks, fsmonitor and a filter)."

The code: `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)"` (`scripts/lib/git-exec-state.sh:13`). Test ok 10 runs `bash "$L/scripts/dev-cycle.sh"` through a link and asserts that the decoy did not run: `[ ! -e "$BATS_TEST_TMPDIR/decoy" ]` (`test/scripts/git-exec-state.bats:274-277`).

**Evidence:** `scripts/lib/git-exec-state.sh:12-13`, `test/scripts/git-exec-state.bats:273-277`, FC1/bats-ges.txt

---

## Claim 38: GES_DATA and GES_PERL comments: data-only keys are "a digest line only, outside the hash and the entry order"; a worktree context in git's layout has its records dropped; "Values, URL-like key parts, W paths, link targets, any /-segment with an @ and missing remote paths become #hash."

*Carried from r1, its claim 30.*


**Location:** `scripts/lib/git-exec-state.sh:22-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the layout test as written and the tested cases. It does not establish that a loop worktree is dropped in a repository with `extensions.worktreeConfig`. There a worktree with its own `config.worktree` fails the layout test (`$odd`) and is kept. On this checkout's real digest, 3 of 16 worktrees under `/workspace/.git/worktrees` hold one and are listed; that over-reports and hides nothing.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2 scope: "Covers the drop conditions and hashing as coded. The layout test does not check the *kind* of the naming `.git`. The code counts every `F dotgit` record in context P (`if ($f->[0] eq "F" && $f->[1] eq "dotgit") { push @d, $x; next }`, `:41`), not just a `.git` file, so a `.git` symlink naming P drops the same way. That was not executed, and only a non-honest layout would reach it (S1)." · r3 (compound) scope: "Covers the cases tests 1–5 and 8–12 exercise; does not establish hashing of a key subsection made only of `[A-Za-z0-9._/-]` (`nm()` keeps it raw, so a token-shaped subsection with no `:`/`@` prints in clear), nor every hook/filter `git` could run (test 11 plants five hooks, fsmonitor and a filter)." · r3: "a config-key subsection made only of [A-Za-z0-9._/-] is printed unhashed. A token without : or @ in that position would show in clear" (hand-back) · r2: "The worktree-drop rule in GES_PERL counts any dotgit record in a context, not only a .git file, so a .git symlink naming a worktree's private directory would drop the same way. Not executed; only a hostile layout would reach it." (hand-back) · r1: "in a repo with extensions.worktreeConfig, a worktree that has its own config.worktree is kept, not dropped. On the real digest, 3 of /workspace's 16 worktrees are listed. This over-reports; it hides nothing." (hand-back)

Test ok 3 ("samples, loop worktrees ... and data-only keys are not changes") asserts `unchanged:` plus `Data-only keys changed (no entry):`, and asserts that no `w2`, `w3` or `sample` appears. The drop rule needs every record under P to be the commondir file or a missing hooks dir: `else { $odd = 1 }` (`scripts/lib/git-exec-state.sh:43`) and `next if $odd || !$c || !$h || @d > 1;` (`:44`). The real digest lists `+ config /workspace/.git/worktrees/q125-cc-isolated-sandbox/config.worktree  file 644` (`FC1/digest.txt`).

**Evidence:** `scripts/lib/git-exec-state.sh:22-58`, `test/scripts/git-exec-state.bats:118-129`, FC1/bats-ges.txt, FC1/digest.txt

---

## Claim 39: `ges_tail`/`ges_section`: "RECORDED 1 (a record holds a hash line) makes a missing baseline a change"; "Fail closed: a comparison that did not complete never reads as "unchanged""; the heading line appears "when the state needs an entry (... a change or a first run)"

*Carried from r2, its claim 35.*


**Location:** `scripts/lib/git-exec-state.sh:81-110`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1 scope: "Covers an awk failure in `ges_split` and a `scan_diff` failure. It does not cover an awk that writes short and still exits 0 (override row C8 records mawk's behaviour)." · r3 (compound) scope: "Covers the cases tests 1–5 and 8–12 exercise; does not establish hashing of a key subsection made only of `[A-Za-z0-9._/-]` (`nm()` keeps it raw, so a token-shaped subsection with no `:`/`@` prints in clear), nor every hook/filter `git` could run (test 11 plants five hooks, fsmonitor and a filter)."
**Scope:** Covers the missing-baseline, first-run, changed and failed-split paths. A failure of `scan_diff` on the data-only listing (`:108`) is not fail-closed, but it only affects the no-entry data lines.

`if [[ ! -e "$b" && ! -L "$b" && "$1" == 1 ]]; then echo "changed: the baseline ... is missing ..."` and then `[[ -e "$b" || -L "$b" ]] || { ges_tail "$h" 1; return 0; }` (`:89-96`). `e=1` is set only in the changed branch (`:104`). Tests 1, 8 and 12 passed. The real digest (no baseline) printed `Entry heading: Q-NNN · git-exec-state-c51499c51ba08f0e`.

**Evidence:** `scripts/lib/git-exec-state.sh:81-110`; `FC2/bats-ges.txt`, `FC2/digest-out.txt`

---

## Claim 40: "# 0 when a plain cycle record (rawfile: the reader lib) holds a hash line."

*Carried from r1, its claim 32.*


**Location:** `scripts/lib/git-exec-state.sh:111-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex and the plain-file test. It does not cover hash lines inside fences (the reader does not model fences here; any matching line counts).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=—
**Replicate annotations:** r2 (compound) scope: "Covers the missing-baseline, first-run, changed and failed-split paths. A failure of `scan_diff` on the data-only listing (`:108`) is not fail-closed, but it only affects the no-entry data lines."

The code: `rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0` (`scripts/lib/git-exec-state.sh:112`). Test ok 8 writes such a record and asserts `changed: the baseline ... missing` (`test/scripts/git-exec-state.bats:232-233`).

**Evidence:** `scripts/lib/git-exec-state.sh:111-112`, `test/scripts/git-exec-state.bats:231-233`, FC1/bats-ges.txt

---

## Claim 41: Accept-rule comment: "for every entry text and history, if ges_baseline writes the baseline, then check_answer on the same commit printed "keep ID" ..."; "the pattern of build-loop.sh's approval() without its answers-file acceptance"; "a bare "keep ID" is an entry marked ANSWERED (check_answer's contract says so)"; "This lib reads no line of the questions files or the answers files"

*Carried from r2, its claim 36.*


**Location:** `scripts/lib/git-exec-state.sh:113-120`
**Type:** Invariant / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 scope: "Covers the comparison with `approval()` (read whole, `scripts/build-loop.sh:1990-2009`), the property (Claim 12) and the contract (Claim 26). It does not cover "text after the option is not read" for a bare word option. There `keep but x` reads `unrecognized` because the rule checks the next character (Claim 40), which fails safe." · r3 scope: "Covers the in-process call (the only write follows `"keep $1"` matched whole) across the 116-case corpus plus nine extra probe cases; does not cover a separate `--check-answer` process run after main moves (the call inside `ges_baseline` is the one the property names)." · r3: "an answers-file line Q-001: seen (or **Q-001:** no, hold it) after a recorded [1] still writes the baseline. This is the acknowledged A14 residual." (hand-back)
**Scope:** Same as Claim 14 (one-way property, in-process call). On `approval()`: it applies `answer_word` before the case (`r="$(answer_word "$raw" "$1")"`, `build-loop.sh:1996`) and accepts `"keep $1")`, so it takes `keep ID from PATH:LINE`. `ges_baseline` compares `$out` whole. The heading comparison is exact in `approval()` and a regex here.

See Claim 14 (executed property search and mutations) and Claim 31 (contract).

**Evidence:** `scripts/lib/git-exec-state.sh:113-157`; `scripts/build-loop.sh:1990-2009`; `FC2/corpus-log-116.tsv`, `FC2/probes.txt`

---

## Claim 42: "so an answer is what check_answer reads ...: text after the option is not read"

*Carried from r2, its claim 37.*


**Location:** `scripts/lib/git-exec-state.sh:120-122`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1 (compound) scope: "Covers the comparison with `approval()` (read whole, `scripts/build-loop.sh:1990-2009`), the property (Claim 12) and the contract (Claim 26). It does not cover "text after the option is not read" for a bare word option. There `keep but x` reads `unrecognized` because the rule checks the next character (Claim 40), which fails safe." · r3 scope: "Covers the lib's own reads: it reads cycle records in `ges_recorded`, and git and config files through the scan, but no questions or answers file; the corpus covers "text after the option" in the shapes tested."
**Scope:** Covers the option rule's treatment of text after the option. The "seen or prose is unrecognized, which declines" half is right.
**Kind:** comment only, `scripts/lib/git-exec-state.sh:121-122`

After `[1]`, `[2]` or `[3]` nothing is read. After a bare `1`, `2`, `3`, `keep`, `drop` or `done`, the next character is read: `if (!(r == "" || r ~ /^[.,;:!)*]/ || (t != r && (t == "" || substr(t, 1, 1) == "-" ...)))) return "unrecognized"` (`dev-cycle-read.sh:1176-1178`). Executed (Claim 14 extra cases): `Q-001: keep it` and `Q-001: 1 yes` read `unrecognized Q-001` and decline. Precise version: "text after a bracketed option, or after a bare option word and its separator, is not read".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1168-1182`; `FC2/extra-log.tsv`

---

## Claim 43: "The messages below state what was read, never what the cycle does next: that is the skill's 7c lines." (also: unit doc §9 "The messages state what was read and never what the cycle does next"; rubric A16's note "the messages no longer say what the cycle does next"; 84d52584's subject "the mode's messages state what was read")

*Carried from r1, its claim 34.*


**Location:** `scripts/lib/git-exec-state.sh:122-123`, `docs/working/research-2026-12-07-git-exec-state-c2.md:288`, `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:77`
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every message `ges_baseline` prints. It does not establish which wording the skill relies on: the skill routes on the `changed again:` prefix alone.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2 scope: "Covers the four outcome messages of `ges_baseline`. It does not judge whether the directive is a good message." · r2 scope: "Covers the four messages. The other three hold to the comment." · r3 scope: "Covers every message `ges_baseline` and its helpers print; does not judge whether the instruction in the message is harmful (it agrees with the skill)."
**Behavioural or doc-only:** contract text. The `changed again:` line (`scripts/lib/git-exec-state.sh:153`) is runtime output, and the comment, the research doc, the rubric note and the commit subject state a contract for it that it breaks.

One message still tells the cycle what to do next: `echo "changed again: the state now hashes to $h, not the $w in $1's heading; file a new entry"` (`scripts/lib/git-exec-state.sh:153`). "file a new entry" is the cycle's next action, and the skill says it separately ("`changed again:` ...: file a new entry under the heading the section now prints", `skills/dev-cycle/SKILL.md:447`). The baseline-mode test pins the prefix and the hash phrase, `"changed again: "*"not the ${h:0:16} in Q-001's heading"*` (`test/scripts/git-exec-state.bats:247`), and it passed (`FC1/bats-ges.txt`, ok 8). Every other message holds to the comment:
- "the state was NOT checked", "could not be hashed", "the baseline path could not be used" (`:151-155`);
- the decline and refusal lines (`:137-149`).

What to fix: drop "; file a new entry" from `:153`, or narrow the four statements to the decline and refusal lines.

**Evidence:** `scripts/lib/git-exec-state.sh:122-157`, `skills/dev-cycle/SKILL.md:447`, `test/scripts/git-exec-state.bats:244-248`, FC1/bats-ges.txt

---

## Claim 44: `ges_baseline` header and messages: "one line, exit 0 ... "declined: ID's answer ... reads WORD to --check-answer ..." (answered, and not keep ...); "changed again: ..." (the heading pins another state); "refuse baseline: ..." (an entry still open, an answers file's reading of one included; a skip, in check_answer's words; a line in no known shape; a heading that is not 7c's; a fault)"; and each message's text against its case

*Carried from r2, its claim 39.*


**Location:** `scripts/lib/git-exec-state.sh:126-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 scope: "Covers each arm against its input. It does not cover the arms' wording, beyond Claims 34 and 36." · r3 scope: "Covers each case arm and `ges_section`'s and `ges_baseline`'s return paths (both read whole); a write failure of `echo` itself (closed stdout) is not considered."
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

## Claim 45: Message text "([1] or keep alone accepts; seen or prose picks no option)" and "picks no option ([1] or keep alone accepts)"

*Carried from r2, its claim 40.*


**Location:** `scripts/lib/git-exec-state.sh:137,145`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1 scope: "Covers which answers lead the mode to write. It does not dispute "seen or prose picks no option", which is true." · r3 scope: "Covers what reads `keep` to `check_answer` in the corpus; the text is runtime output the cycle relays to the owner."
**Scope:** True as a sufficient condition. Read as the list of accepting answers (rubric A11's original concern), it is incomplete.
**Kind:** contract text (runtime message the cycle relays to the owner), `scripts/lib/git-exec-state.sh:137,145`; fails safe

`Q-001: 1`, `- Q-001: Keep.` and `**Answer:** [1]` all write the baseline (corpus rows "Q-001: 1", "- Q-001: Keep.", "**Answer:** [1]" in `FC2/corpus-log-116.tsv`). A bare `1` is neither `[1]` nor `keep`, and `Keep.` carries punctuation, so "alone" does not describe them. Precise version: "[1], 1 or keep accepts".

**Evidence:** `scripts/lib/git-exec-state.sh:137,145`; `test/scripts/git-exec-state.bats:159`; `FC2/corpus-log-116.tsv`

---

## Claim 46: Messages are true of their cases: "an answers file answers it (...), and this mode reads only a closed entry"; "its answers file line (...) picks no option"; "is not a git exec state entry: its heading must read ... and 16 hex digits, as section 7c prints it"; "changed again: the state now hashes to H, not the W in ID's heading"

*Carried from r1, its claim 37.*


**Location:** `scripts/lib/git-exec-state.sh:138-153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the facts each message states. It does not cover the directive tail of `:153` (Claim 34).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (compound) scope: "Covers each arm with its input, and the "accepts" list wording is Claim 40. The fault refusals (`the baseline path could not be used`, `could not be written`, `could not be hashed`) were read, not executed." · r3 (compound) scope: "Covers each case arm and `ges_section`'s and `ges_baseline`'s return paths (both read whole); a write failure of `echo` itself (closed stdout) is not considered."

The corpus asserts the file-answer wordings with their file and line:
- `"(drop from docs/human-author/answers-12-9-26.txt:1), and this mode reads only a closed entry"`
- `"(unrecognized from ...:1) picks no option ("`

(`test/scripts/git-exec-state.bats:208-212`). Section 7c prints the heading that the heading message refers to, `echo "Entry heading: Q-NNN · $GES_SLUG${1:0:16}"` (`scripts/lib/git-exec-state.sh:83`), and test ok 1 asserts it. Six wrong headings refuse with that message (`test/scripts/git-exec-state.bats:238-241`). All passed.

**Evidence:** `scripts/lib/git-exec-state.sh:81-83`, `scripts/lib/git-exec-state.sh:138-153`, `test/scripts/git-exec-state.bats:61-75`, `test/scripts/git-exec-state.bats:205-214`, `test/scripts/git-exec-state.bats:238-248`, FC1/bats-ges.txt

---

## Claim 47: `ges_run`: "both return 0, so non-zero is a death (set -u): NOT checked"

*Carried from r2, its claim 41.*


**Location:** `scripts/lib/git-exec-state.sh:158-161`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1 scope: "Covers both functions' return paths, read whole: every arm ends in `return 0`, `echo` or `ges_tail`, and these return 0. It does not cover `set -e`, which is suspended inside `( ... ) || rc=$?`, so only `set -u` or a signal can make the status non-zero. The comment's "(set -u)" matches that." · r3 (compound) scope: "Covers each case arm and `ges_section`'s and `ges_baseline`'s return paths (both read whole); a write failure of `echo` itself (closed stdout) is not considered."
**Scope:** Covers the claim that `ges_section` and `ges_baseline` return 0 on every path (each `return` follows an `echo`, and the last commands are `ges_tail` or `echo`), and that a set-u death maps to NOT checked (tested). Inside the subshell, `set -e` is inactive (the subshell sits in a `||` list). So a failing command in either function does not end the run, and only an explicit check or a set-u/exit death stops it. The comment does not say otherwise, but it does not mention this either.

`( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?` and `[[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"` (`:160-161`). Test 10's renamed local in a copied scan printed `NOT checked** — the check stopped before it finished` and passed.

**Evidence:** `scripts/lib/git-exec-state.sh:85-110,130-161`; `test/scripts/git-exec-state.bats:292-294`; `FC2/bats-ges.txt`

---

## Claim 48: Skill section 7c: "on "changed" or "no baseline" it prints an `Entry heading:` line, `Q-NNN · git-exec-state-` and the hash's first 16 digits"; "ANSWERED on main: run `dev-cycle.sh --git-exec-baseline Q-NNN` ... (one answer line, exit 0)"; "file one `you: judgment` entry ... with two options: `[1] accept` ... and `[2] not accepted`"

*Carried from r3, its claim 36.*


**Location:** `skills/dev-cycle/SKILL.md:446`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed heading, the mode's output and that such an entry passes `questions.sh check`; does not cover the skill's `git config --show-origin --list` advice on a host.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1 scope: "Covers a probe entry written to the skill's description, in a fresh repo. It does not cover the cycle's own rendering of the records inside the body." · r2 (compound) scope: "Covers the cross-references and tool statements, checked against step 7, the lib and the corpus. It also covers that a `you: judgment` entry in this shape passes `scripts/questions.sh check`, and that nothing outside `docs/` still says to file a `you: fyi` 7c entry or that `seen` accepts. It does not cover the rest of step 7's close rule: step 7 also leaves open "an entry that already holds an answer line of its own…"

`ges_tail` prints `Entry heading: Q-NNN · $GES_SLUG${1:0:16}` when ENTRY is set (`scripts/lib/git-exec-state.sh:83`). ENTRY is `1` on first run (`:96`) and `e=1` on change (`:104`). Executed: the worktree's digest printed `Entry heading: Q-NNN · git-exec-state-c51499c51ba08f0e`. A scratch repo initialised by `scripts/questions.sh init`, with a `you: judgment` entry under that heading shape and a four-column options table for `[1] accept` and `[2] not accepted`, passed `index` and `check` (`✓ questions: structure valid, indexes current`).

**Evidence:** `scripts/lib/git-exec-state.sh:81-110`; `FC3/digest.txt` line 353; `FC3/qcheck/entry.md`, `FC3/qcheck/check.txt` (`timeout 60 bash WT/scripts/questions.sh check`, cwd `FC3/qcheck/r`, exit 0)

---

## Claim 49: "`git config --show-origin --list`, run on the host in the main checkout, shows each key's value and the file that sets it."

*Carried from r1, its claim 40.*


**Location:** `skills/dev-cycle/SKILL.md:446`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers git's output format for the main checkout's own config chain. It does not cover the 7c records from other configs: embedded repos, linked worktrees' `config.worktree`, the container's own global config at `$HOME/.gitconfig`, and includeIf targets that do not apply to the main checkout. That command does not show those.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (compound) scope: "Covers the cross-references and tool statements, checked against step 7, the lib and the corpus. It also covers that a `you: judgment` entry in this shape passes `scripts/questions.sh check`, and that nothing outside `docs/` still says to file a `you: fyi` 7c entry or that `seen` accepts. It does not cover the rest of step 7's close rule: step 7 also leaves open "an entry that already holds an answer line of its own…" · r3 (compound) scope: "Covers the printed heading, the mode's output and that such an entry passes `questions.sh check`; does not cover the skill's `git config --show-origin --list` advice on a host."
**Behavioural or doc-only:** doc only (skill text, `skills/dev-cycle/SKILL.md:446`).

In a probe repo, `git config --show-origin --list` printed `file:.git/config	core.sshcommand=ssh` (`FC1/show-origin.txt`), so the value and its origin file are shown. The 7c snapshot covers more than the main checkout's chain:
- embedded repos found by walking the working tree (`devcontainer-config/cc-exit-scan.sh:1046-1058`);
- each worktree's private git dir (`:963`);
- the container's global config, passed as an extra file (`scripts/lib/git-exec-state.sh:64-65`).

A key from one of those does not appear in that command's output, or appears with a different (host) value. A precise version: "shows each of the main checkout's own keys with the file that sets it; for a record from another file, read that file".

**Evidence:** `skills/dev-cycle/SKILL.md:446`, `scripts/lib/git-exec-state.sh:64-65`, `devcontainer-config/cc-exit-scan.sh:963`, `devcontainer-config/cc-exit-scan.sh:1046-1058`, FC1/show-origin.txt

---

## Claim 50: "The reader decides by the answer's first token and reads none of the text after it"; "For an open entry an answers file answers, `--check-answer` prints the same `keep Q-NNN from PATH:LINE` whatever follows the option"

*Carried from r1, its claim 41.*


**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the option rule's handling of text after a bracketed option and after a bare word. It does not cover the skill's guidance as a whole, which fails safe here: the unrecognized cases never close.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r2 scope: "Same finding as Claim 37, in the skill. The conclusion the skill draws (the cycle must catch caveats beside `[1]`) still holds." · r3 (compound) scope: "Covers each cross-reference at HEAD; the one-line "sentence about 7c in step 9" the brief names does not exist: step 9's change on this branch (`:1268-1269`) is the UTC-date rider, Claim 39."
**Behavioural or doc-only:** doc only (skill text, `skills/dev-cycle/SKILL.md:447`).

The statement is true for `[1]`, `[2]` and `[3]`. It is not true for a bare word or digit followed by plain text. The rule reads the character after it: `if (!(r == "" || r ~ /^[.,;:!)*]/ || (t != r && (t == "" || substr(t, 1, 1) == "-" ...)))) return "unrecognized"` (`scripts/lib/dev-cycle-read.sh:1176-1178`). Executed through `OPTION_AWK` (`FC1/opt.txt`, cwd `FC1/`):
- `keep but revert it` reads `unrecognized`;
- `1 yes` and `keep it` read `unrecognized`;
- `keep, but revert it` and `[1] but revert it` read `keep`.

So for some caveated answers `--check-answer` prints `unrecognized Q-NNN from PATH:LINE`, not the same `keep ... from` line. A precise version: "decides by the answer's first token (for a word, the character after it too)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1168-1183`, `skills/dev-cycle/SKILL.md:447`, FC1/opt.txt

---

## Claim 51: Skill: "it writes only when `--check-answer` prints `keep Q-NNN` for the entry (marked ANSWERED, its answer reading `keep` by step 7's option rule) and its heading names the current hash"; "`--check-answer` prints the same `keep Q-NNN from PATH:LINE` whatever follows the option"; "close the entry in WT as step 7 writes a file close (...), under the same image guard, and land it with `--file-answered`; the baseline mode reads only a closed entry, so it runs at the next iteration"; "A `declined:` line carries `--check-answer`'s word after "reads" (the mode's usage line)"; "`done`, or `unrecognized`: an entry closed on `seen`, on prose or with no answer line"; "as step 7 treats a skip"

*Carried from r3, its claim 37.*


**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cross-reference at HEAD; the one-line "sentence about 7c in step 9" the brief names does not exist: step 9's change on this branch (`:1268-1269`) is the UTC-date rider, Claim 39.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1 scope: "Covers each statement about what a tool prints or reads, and the shape of the closing line that row 20 of `check_answer` accepts. It does not re-read the whole of step 7's prose beyond its file-close and skip sentences." · r2 (compound) scope: "Covers the cross-references and tool statements, checked against step 7, the lib and the corpus. It also covers that a `you: judgment` entry in this shape passes `scripts/questions.sh check`, and that nothing outside `docs/` still says to file a `you: fyi` 7c entry or that `seen` accepts. It does not cover the rest of step 7's close rule: step 7 also leaves open "an entry that already holds an answer line of its own…" · r2: "The skill's 7c close does not repeat step 7's rule that an entry already holding its own answer line stays open." (hand-back)

Each cross-reference resolves at HEAD:

- Step 7's option rule is at `SKILL.md:993-995` ("reads `keep`; likewise 2 or `drop`, 3 or `done`; anything else, `unrecognized`").
- Step 7's file close: "its `Status` OPEN to ANSWERED and, under its `**Needs:**` line, `Q-NNN: [N] (from PATH:LINE)` ... step 9 lands it with `--file-answered`" (`:1008-1011`).
- The image guard: "`grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh`" (`:1014`).
- Step 7's skip routing: "A `skip`: the record and the final message" (`:1026-1027`).
- The usage line declares WORD (Claim 25).

`whatever follows the option`: the option rule reads the leading token only (`dev-cycle-read.sh:1171-1179`), and test 6's case "an open entry a file answers" plus the security note confirm it. "an entry closed ... with no answer line": the corpus case "marked ANSWERED with no answer line" is `d` with `unrecognized` (`git-exec-state.bats:164`).

**Evidence:** `skills/dev-cycle/SKILL.md:447,993-1027`; `scripts/lib/dev-cycle-read.sh:1168-1182,1227`; `test/scripts/git-exec-state.bats:164,207-214`; `FC3/bats-ges.txt`

---

## Claim 52: Step 0.1's PATHS line and the release paste: "`case "$n" in 11)`", "all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"

*Carried from r1, its claim 43.*


**Location:** `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321-327`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count arithmetic and the tests that pin the lines. It does not run the paste on a host.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2 scope: "Covers the count: 1 + 1 + 8 + 1 = 11, with eight PATHS. The paste was not run on a host." · r3 (compound) scope: "Covers the regex, the copies the tests hold, and the count of 1 + 1 + 8 + 1 = 11."

PATHS has eight entries (`scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh`, `skills/dev-cycle/SKILL.md:301`). With the `cd`, the tip and the installer, that is 1 + 1 + 8 + 1 = 11, and the paste has `case "$n" in 11)`. Two tests passed: "SKILL.md step 0.1's image-lag paths are GATE_CODE's ..." and "SKILL.md says where the release paste runs ...", which asserts "all eleven checks counted" (`FC1/bats-orch.txt`, `FC1/bats-other.txt`).

**Evidence:** `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321-327`, `test/scripts/build-loop-orchestrator.bats:611-618`, `test/scripts/build-loop-orchestrator.bats:757-763`, FC1/bats-orch.txt, FC1/bats-other.txt

---

## Claim 53: Step 9: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

*Carried from r3, its claim 39.*


**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the skill's own naming rules; does not run an iteration across midnight.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 scope: "Covers the two dating rules the skill and the digest state. It does not test a run across midnight." · r2 scope: "Covers consistency with the skill's own date rules. Not executed across a midnight." · r3: the brief names "the sentence about 7c in step 9"; step 9's only change on this branch is the UTC-date rider, which says nothing about 7c

The record is "dated as the digest dates (`date +%F`, local time; the branch name's DATE-HHMM is UTC)" (`SKILL.md:1262-1263`). The worktree's branch is named with "(UTC time ...)" (`:417`). West of UTC, an evening iteration has a UTC date one day ahead of the file's local date, so the file holds iterations past UTC midnight. East of UTC, the reverse happens. This sentence came in with `a51fee8b` (`git log -S` finds it there only).

**Evidence:** `skills/dev-cycle/SKILL.md:415-417,1262-1269`

---

## Claim 54: Nothing in the repo still tells the cycle to file a 7c entry as `you: fyi`, or tells the owner that `seen` accepts

*Carried from r3, its claim 38.*


**Location:** `skills/dev-cycle/SKILL.md:446-447` (and repo-wide)
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers live instructions (skills, scripts, workflows, guides, global instructions, the two live research docs); history kept as history (the unit doc's section 8, marked replaced at `:169`; the closed 2026-12-09 brief; the questions archive) is not counted.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1 (compound) scope: "Covers a probe entry written to the skill's description, in a fresh repo. It does not cover the cycle's own rendering of the records inside the body." · r2 (compound) scope: "Covers the cross-references and tool statements, checked against step 7, the lib and the corpus. It also covers that a `you: judgment` entry in this shape passes `scripts/questions.sh check`, and that nothing outside `docs/` still says to file a `you: fyi` 7c entry or that `seen` accepts. It does not cover the rest of step 7's close rule: step 7 also leaves open "an entry that already holds an answer line of its own…"

`rg` for `git.exec|7c` within 120 characters of `fyi|seen`, excluding `docs/reviews/` and `archive/`, hits only five places: the test fixture `Q-001: seen` (a decline case), the closed brief, the roadmap's Dropped line, and two questions-archive entries (paraphrased — no quote available because the claim is an absence over a repo-wide search). The unit doc's `:210-211` (fyi, `seen` in session) sit in section 8, which `:169` marks "Replaced by section 9". `:133` names the judgment entry.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:133,169,209-211`; `skills/dev-cycle/SKILL.md:446-447`

---

## Claim 55: Test titles and comments of `test/scripts/git-exec-state.bats` (all twelve), and the differential test: "The rule writes the baseline if and only if --check-answer prints "keep Q-001""; "WANT: ... d declined (the line carries --check-answer's word ...)"

*Carried from r2, its claim 46.*


**Location:** `test/scripts/git-exec-state.bats:45-60,61-317`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 scope: "Covers each title against its assertions, and the two-way property and decline word in `both`. It does not establish that "-" cases pin any particular outcome; by design they assert only the two-way property." · r3 scope: "Covers the corpus, where every case's heading pins the current hash; the "if" direction is a property of the corpus, not of the rule (a heading that is not 7c's prints `keep` and refuses, which the one-way property allows), and `-` cases pin only the two-way property, not the outcome word." · r3 scope: "Covers each title against its assertions and one full run; the one `skip` is on uid 0, not on a repo file's presence; the network lint is triage (`scripts/confine-tests.sh` is ground truth and was not run)."
**Scope:** Covers each title against its assertions, and confirms that `both` asserts both directions and pins the decline word. The two-way form assumes the helper's pinned lowercase heading (Claim 14 scope). In the "open" mutation the pinned word caught the widening first, so the property check was not the failing assertion there.

`both`: written implies `ca == keep` and the file exists; not written implies `ca != keep` and no file (`:53-57`); `d)` pins `reads ${ca% Q-001} to --check-answer, not keep` (`:58`). Titles match their bodies (for example test 8 asserts refusals for six non-7c slugs, `changed again`, and the file-hash snapshot). Executed: 12/12 ok (Claim 1 run). Mutation "widen" failed the test on the property assertion (`:54`), and mutation "open" failed it on the pinned word (`:59`), `FC2/probes.txt`.

**Evidence:** `test/scripts/git-exec-state.bats:1-317`; `FC2/bats-ges.txt`, `FC2/probes.txt`

---

## Claim 56: The tie test: "the scan and each file it sources are loaded by ges_load, staged by install.sh and GATE_CODE" — fails when any one list drops a file, the scan included

*Carried from r1, its claim 46.*


**Location:** `test/scripts/git-exec-state.bats:258-272`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers six single-list mutations of the scan and `cc-gitdir.sh`. It does not cover a new sourced file written as `source` with a quoted path that the `sed` pattern does not match (by reading it takes `source` or `.`, any indentation and trailing text, but only a path ending in `[a-z-]*.sh"`).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Covers six single-drop mutants on scratch copies. Not covered: a sourced file added to the scan in a line shape the `sed` does not match (it takes `source` or `.`, indentation, a quoted path ending in `NAME.sh"`)." · r3 scope: "Covers six single-file removals; does not cover a newly sourced file written in a line shape the test's `sed` does not match (it takes `source` or `.`, then a quoted path ending in `NAME.sh"`)."

Each mutation ran on a scratch copy, `FC1/tie{a..f}`, with `timeout 300 bats -f 'the scan and each file it sources' test/scripts/git-exec-state.bats` (`FC1/tie-mutations.txt`). Results:
- (a) install.sh drops cc-gitdir.sh: fails with "install.sh does not stage cc-gitdir.sh".
- (b) install.sh drops cc-exit-scan.sh: fails with "install.sh does not stage cc-exit-scan.sh".
- (c) GATE_CODE drops gitdir: fails with "GATE_CODE does not match cc-gitdir.sh".
- (d) GATE_CODE drops exit-scan: fails with "GATE_CODE does not match cc-exit-scan.sh".
- (e) `ges_load` drops cc-gitdir: fails with "ges_load does not check cc-gitdir.sh".
- (f) `ges_load` drops the scan: fails with "ges_load does not check cc-exit-scan.sh".

**Evidence:** `test/scripts/git-exec-state.bats:258-272`, FC1/tie-mutations.txt

---

## Claim 57: No test skips on a repo file's presence or reaches the network

*Carried from r2, its claim 48.*


**Location:** `test/scripts/git-exec-state.bats:282`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1 (compound) scope: "Covers each title against its assertions, and the two-way property and decline word in `both`. It does not establish that "-" cases pin any particular outcome; by design they assert only the two-way property." · r3 (compound) scope: "Covers each title against its assertions and one full run; the one `skip` is on uid 0, not on a repo file's presence; the network lint is triage (`scripts/confine-tests.sh` is ground truth and was not run)."
**Scope:** The lint is triage, as its own output says, and `scripts/confine-tests.sh` was not run. The one `skip` keys on uid 0, not on a file.

`[ "$(id -u)" -ne 0 ] || skip "root reads any directory"` (`:282`) is the file's only `skip`. Executed: `timeout 300 scripts/hermeticity-lint --root .` in the worktree, 2026-12-15T08:09:02Z, exit 0, last line `Ground truth: scripts/confine-tests.sh -- <your test command>`, with the summary `hermeticity-lint: 141 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `test/scripts/git-exec-state.bats:282`; `FC2/hermeticity.txt`

---

## Claim 58: Changed lines in `test/scripts/build-loop-orchestrator.bats`, `test/scripts/dev-cycle.bats` and `test/cc-isolated-functions.bats`; the tests are hermetic

*Carried from r1, its claim 47.*


**Location:** `test/scripts/build-loop-orchestrator.bats:613-614`, `test/scripts/build-loop-orchestrator.bats:760`, `test/scripts/dev-cycle.bats:45`, `test/cc-isolated-functions.bats:914`, `test/cc-isolated-functions.bats:922`, `test/cc-isolated-functions.bats:933`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tests that hold the changed lines. It does not cover `dev-cycle.bats`'s older title "prints all eight sections". That title is not this branch's; the branch added `## 7c. Git exec state` to its list.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2 scope: "Covers the selected tests. The full suites of those files were not run."

All passed:
- the image-lag test and the release-paste test (`FC1/bats-orch.txt`, `FC1/bats-other.txt`);
- 12 of 12 `install.sh` tests in `cc-isolated-functions.bats` (`FC1/bats-other.txt`);
- "prints all eight sections" (`FC1/bats-dc.txt`).

The hermeticity lint exited 0 with "141 test file(s) checked, no unstubbed network spawns." (`FC1/hermeticity.txt`).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:611-618`, `test/scripts/dev-cycle.bats:41-48`, `test/cc-isolated-functions.bats:905-935`, FC1/bats-orch.txt, FC1/bats-other.txt, FC1/bats-dc.txt, FC1/hermeticity.txt

---

## Claim 59: Test title "prints all eight sections in a repo with no docs"

*Carried from r3, its claim 40.*


**Location:** `test/scripts/dev-cycle.bats:40`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the title against the heading list it asserts; the title predates this branch, which extended the list without retitling.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Stale
**Replicate annotations:** r1 (compound) scope: "Covers the tests that hold the changed lines. It does not cover `dev-cycle.bats`'s older title "prints all eight sections". That title is not this branch's; the branch added `## 7c. Git exec state` to its list." · r2 (compound) scope: "Covers the selected tests. The full suites of those files were not run."

The test asserts ten headings. This branch added `"## 7c. Git exec state"` to the list:

```bash
# test/scripts/dev-cycle.bats:43-45
    for h in "## 1. Activity" "## 2. Revisit triggers" "## 3. Watched questions" \
             "## 4. Spot-check sample" "## 5. Roadmap" "## 6. Merges with code but no docs" \
             "## 7. Inputs for steps 4b and 5" "## 7b. Pending migrations" "## 7c. Git exec state" "## 8. Skipped inputs"; do
```
(excerpt ends :45; the loop and the test continue — read)

The title still says "eight". This is a contract (a test title) whose count no longer matches, though the assertion is right. A precise title: "prints every section ...".

**Evidence:** `test/scripts/dev-cycle.bats:40-50`

---

## Claim 60: Commit `Size:` lines: 652 (6c96f1b8, f9b1bac7, c74f03ff, ea6f9de2), 683 (b1c37eac), 699 (84d52584); "752 at a51fee8b"

*Carried from r1, its claim 48.*


**Location:** commit message `6c96f1b8`, `f9b1bac7`, `c74f03ff`, `ea6f9de2`, `b1c37eac`, `84d52584` (the run wrote: commit messages 6c96f1b8, f9b1bac7, c74f03ff, ea6f9de2, b1c37eac, 84d52584)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git diff --numstat refs/heads/main...COMMIT -- . ':!docs'`, added plus removed. It does not cover a two-dot diff against the merge-base 069c1fe3, which gives higher numbers for the pre-merge commits.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Measured with the brief's formula against each commit's merge base with `refs/heads/main` (5913dbe1). HEAD is also 699." · r3 scope: "Covers `git diff --numstat refs/heads/main...COMMIT -- . ':!docs'`, added plus removed, against today's `refs/heads/main`."

Computed (cwd the worktree): a51fee8b 752; 6c96f1b8, f9b1bac7, c74f03ff and ea6f9de2 652; b1c37eac 683; 84d52584 699; HEAD 699. Command output is in this run's shell transcript (paraphrased — no quote available because the loop's output was not saved to a file; it can be rerun with the command in Scope).

**Evidence:** `scripts/lib/git-exec-state.sh:1-161`

---

## Claim 61: a51fee8b: "git checkout 6df3f0f4 -- PATHS, 97 paths. For the three paths ... the branch's own diff ... was applied"; trailers `Live-verified: no — ...` and `Host-tool-tested: no — ... cc-exit-scan.sh is carried over unchanged from 6df3f0f4`

*Carried from r2, its claim 51.*


**Location:** commit message `a51fee8b` (the run wrote: git log -1 a51fee8b)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 scope: "Covers the path counts, the three named paths, the scan being unchanged since 6df3f0f4, and the trailers' presence on the branch's only commit that touches `devcontainer-config/`. It does not run the host checks the trailers defer." · r3 scope: "Covers path counts, the unchanged scan and the trailers' presence on the one commit touching `devcontainer-config/`; the trailers say no host check ran, which this sandbox cannot supply." · r2: "Live-verified: and Host-tool-tested: sit in a body paragraph, so git interpret-trailers does not list them. hooks/live-verify-gate.sh greps the whole message, so the gate sees them. The host checks they defer have not run." (hand-back)
**Scope:** Covers the path count, the trailers' presence, and that a51fee8b is the branch's only commit touching `devcontainer-config/`. The two lines sit in a body paragraph followed by more key lines, so `git interpret-trailers --parse` lists only Co-Authored-By and Claude-Session. `hooks/live-verify-gate.sh` greps the whole message (`has_trailer() { grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"; }`, `:206-208`), so the gate sees them. The host checks they defer have not run.

`git diff --name-only 4d7dacc0 6df3f0f4 | wc -l` gives 100, and the same 100 paths make up 5913dbe1..a51fee8b (`comm -3` empty), consistent with 97 + 3. `git log refs/heads/main..HEAD -- devcontainer-config` lists only a51fee8b. `git diff --stat 6df3f0f4 HEAD -- devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` is empty.

**Evidence:** `hooks/live-verify-gate.sh:198-212`; git commands quoted above (in this run's transcript)

---

## Claim 62: 6c96f1b8: "A mutation that let "unrecognized" through failed the differential test."; merge dffa3867: "Two conflicts, both in review records under docs/reviews/ ... no code path conflicted. The default branch brought changes to the review skill, the fix-drift script and the review-fix-loop workflow, none to this unit's files."

*Carried from r1, its claim 50.*


**Location:** commit message `6c96f1b8`, `dffa3867` (the run wrote: commits 6c96f1b8, dffa3867)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mutation reproduced at HEAD (not at 6c96f1b8) and the overlap of the two sides' changed paths. It does not check the merge's resolution of `override-log.md` row by row.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 scope: "Reproduced at HEAD's test, not at 6c96f1b8's." · r3 scope: "Covers non-comment lines of `dev-cycle-read.sh` in that commit, and the same mutation rerun at HEAD."

The mutation `"keep $1"|"unrecognized $1") ;;` failed the test with "seen, then: 1. **Answer:** [2]: written, but --check-answer: unrecognized Q-001" (`FC1/bats-mut2.txt`, cwd `FC1/mut2`). For the merge, the paths that both sides changed since their base 5913dbe1 are `docs/reviews/code-fact-check-report.md` and `docs/reviews/override-log.md` (`git diff --name-only 5913dbe1 069c1fe3 | grep -Fxf <branch's paths>`).

**Evidence:** `scripts/lib/git-exec-state.sh:134-137`, FC1/bats-mut2.txt

---

## Claim 63: 4241b8c4: "These fail on the carried lib; the next commit rewrites it."

*Carried from r3, its claim 47.*


**Location:** commit message `4241b8c4`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two tests that commit changed, run at 4241b8c4.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none

`git archive 4241b8c4` into scratch, then `bats -f 'the accept rule is a filter|baseline mode'`. Both fail, the second with `x: baseline written: ...` (the carried lib wrote under a non-7c heading).

**Evidence:** `FC3/c424.txt` (cwd `FC3/c424`, exit 1)

---

## Claim 64: 84d52584: "the tie test reads ges_load's loop line (it passed with the scan dropped from the loop; two mutants now fail), and the corpus counts its cases and refuses past 150"; b1c37eac's and 7397ff0e's bodies

*Carried from r3, its claim 48.*


**Location:** commit message `84d52584`, `b1c37eac`, `7397ff0e` (the run wrote: commit messages 84d52584, b1c37eac, 7397ff0e)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement at its own commit's content as it survives at HEAD; b1c37eac's refusal wordings ("an option says the cycle closes the entry first") were true at b1c37eac and replaced by 84d52584, which its message says.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** r1: its Incorrect on the "messages state what was read" statement names commit 84d52584's subject as one place the statement is repeated; see the claim on that statement

The tie-test mutants fail (Claim 42). The 150 refusal exists (Claim 11a). b1c37eac's "The digest prints the section's elapsed seconds" matches `scripts/dev-cycle.sh:814`. 7397ff0e's "The 2026-12-09 doc gets a superseded line" is Claim 19.

**Evidence:** `FC3/log.txt`; `FC3/mut-tie-*.txt`; `test/scripts/git-exec-state.bats:215-217`

---

## Claim 65: Merge commit dffa3867: "no code path conflicted. The default branch brought changes to the review skill, the fix-drift script and the review-fix-loop workflow, none to this unit's files."

*Carried from r2, its claim 53.*


**Location:** commit message `dffa3867` (the run wrote: git log -1 dffa3867)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=—
**Replicate annotations:** r1 (compound) scope: "Covers the mutation reproduced at HEAD (not at 6c96f1b8) and the overlap of the two sides' changed paths. It does not check the merge's resolution of `override-log.md` row by row."
**Scope:** "brought changes to ..." names examples. The merge brought 82 files in all, mostly docs, plus guides and tests.

`comm -12` of `git diff --name-only 22e3ea03 dffa3867` and the branch's 14 in-scope files is empty. The non-docs paths include `scripts/lite-review.py`, `skills/code-review/SKILL.md` and `workflows/review-fix-loop.md`.

**Evidence:** git commands quoted above (in this run's transcript)

---

## Claim 66: b1c37eac's Notes: "the design note is in the unit research doc's section 9 and the handoff marker says how to go back" (and rubric C20: "the marker claim is checked at handoff")

*Carried from r1, its claim 51.*


**Location:** commit b1c37eac; `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:111`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the design-note half, which holds: section 9 says "Going back is one word and one sentence of the skill" in the other doc's `:114`, and section 9's route decision at `:303`. It does not cover the handoff marker, which is not on the branch.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=— · r3=Verified
**Replicate annotations:** r3 scope: "Covers the "going back is one word and one sentence" statement against the skill; the marker itself does not exist yet (it is written at handoff), so its content is not checked here."

No handoff marker for this branch exists in the worktree to read (paraphrased — no quote available because the claim covers a file absent at HEAD). Verifying it needs the marker the loop writes at handoff.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:303`, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:114`

---

## Claims Requiring Attention

### Incorrect

- **Claim 22** (`docs/working/research-2026-12-07-git-exec-state-c2.md:322`): Section 9 Size: "Measured in the review section of `docs/working/research-2026-12-15-git-exec-state-answer-filter.md` (`git diff --numstat refs/heads/main -- .… — r1=— · r2=Incorrect · r3=Incorrect
- **Claim 43** (`scripts/lib/git-exec-state.sh:122-123`, `docs/working/research-2026-12-07-git-exec-state-c2.md:288`, `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:77`): "The messages below state what was read, never what the cycle does next: that is the skill's 7c lines." (also: unit doc §9 "The messages state what was read an… — r1=Incorrect · r2=Incorrect · r3=Incorrect

### Stale

- **Claim 7** (`docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:64` (row A3)): Row A3 Author note: "`ges_baseline` branches on `answer_word`'s word: an option says the cycle closes the entry first, a line that picks no option says the ent… — r1=Stale · r2=Verified (compound) · r3=Stale
- **Claim 8** (`docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:69`): A8 author note: "The digest prints `Section 7c took N s.` after the section, with a comment giving the per-repository cost." — r1=Stale · r2=Stale · r3=Stale
- **Claim 9** (`docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:72` (row A11)): Row A11 Author note: "an answer that leads with [1], 1 or keep accepts; seen or prose picks no option" — r1=Stale · r2=Verified (compound) · r3=Stale
- **Claim 25** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`): Research 2026-12-15, Invariants: "`--git-exec-baseline` prints one line and exits 0 ... (`scripts/dev-cycle.sh:91-92`; the skill reads those words)" — r1=Stale · r2=Mostly accurate · r3=Mostly accurate
- **Claim 59** (`test/scripts/dev-cycle.bats:40`): Test title "prints all eight sections in a repo with no docs" — r1=Verified (compound) · r2=Verified (compound) · r3=Stale

### Mostly Accurate

- **Claim 2** (`devcontainer-config/cc-exit-scan.sh:180-193`): "Tag mode (... the dev-cycle digest's section 7c ... is its one user, and the launcher never sets it) ... Off, the records and the walk are as before." — r1=Mostly accurate (compound) · r2=Verified (compound) · r3=Verified
- **Claim 3** (`devcontainer-config/cc-exit-scan.sh:192-193`): "Off, the records and the walk are as before." — r1=Mostly accurate (compound) · r2=Verified (compound) · r3=Mostly accurate
- **Claim 21** (`docs/working/research-2026-12-07-git-exec-state-c2.md:313`, `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:81`): "(41 from the loop over the shapes, of which five carry `seen` or another question's line and the rest an objection ...)" and rubric A20's note "the 44 are 'ot… — r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
- **Claim 42** (`scripts/lib/git-exec-state.sh:120-122`): "so an answer is what check_answer reads ...: text after the option is not read" — r1=Verified (compound) · r2=Mostly accurate · r3=Verified
- **Claim 45** (`scripts/lib/git-exec-state.sh:137,145`): Message text "([1] or keep alone accepts; seen or prose picks no option)" and "picks no option ([1] or keep alone accepts)" — r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
- **Claim 49** (`skills/dev-cycle/SKILL.md:446`): "`git config --show-origin --list`, run on the host in the main checkout, shows each key's value and the file that sets it." — r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
- **Claim 50** (`skills/dev-cycle/SKILL.md:447`): "The reader decides by the answer's first token and reads none of the text after it"; "For an open entry an answers file answers, `--check-answer` prints the s… — r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)

### Unverifiable

- **Claim 13** (`docs/reviews/override-log.md:1140`): Override-log row (C9): "The differential test takes 47 to 52 s of its file's about 90 s" — r1=— · r2=Unverifiable · r3=Unverifiable
- **Claim 28** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:115`): Scan cost: "7 to 9 s warm and 19.75 s on a cold cache on this checkout (77 `.git` entries at 70 to 90 ms each; sections 1 to 7b take 1.4 s), and each worktree… — r1=— · r2=Unverifiable · r3=Verified
- **Claim 66** (commit b1c37eac; `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:111`): b1c37eac's Notes: "the design note is in the unit research doc's section 9 and the handoff marker says how to go back" (and rubric C20: "the marker claim is ch… — r1=Unverifiable · r2=— · r3=Verified

## Escalations

- **The lib's statement "The messages below state what was read, never what the cycle does next"** (`scripts/lib/git-exec-state.sh:122-123`, repeated at `docs/working/research-2026-12-07-git-exec-state-c2.md:288`, in rubric row A16's note and in commit 84d52584's subject) against the `changed again:` message at `scripts/lib/git-exec-state.sh:153`, which ends "; file a new entry". Raised by r1, r2 and r3. Addressee: orchestrator (the author fixes the message or the statements).
- **The stale author notes of rubric rows A3, A8 and A11** (`docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:64`, `:69`, `:72`). Raised by r1 (A8 also by r2; all three by r3 as findings). Addressee: orchestrator.
- **The size pointer to an empty Review section** (`docs/working/research-2026-12-07-git-exec-state-c2.md:322`). Raised by r3 (r2 as a finding). Addressee: orchestrator.
- **An untagged exit-scan message changed** (`devcontainer-config/cc-exit-scan.sh:1049-1055`: an oversized embedded `.git` is now reported "too large to read" where the default branch says "too large to hash"; exit 1 either way), against the comment "Off, the records and the walk are as before" at `:192-193`. Raised by r3 (r1 and r2 carry the same caveat). Addressee: security-reviewer and api-consistency-reviewer (the launcher's exit scan consumes the untagged path); it reached both in the shared fact-check summary.

## Verdict stability

- Clusters: 66 (7 surfaced by one run only).
- Clusters where every run that reported gave the same verdict: 54 of 66 (81%).
- Clusters where the runs' verdicts differ: 12.

  - Claim 2 ("Tag mode (... the dev-cycle digest's section 7c ... is its one user, and the launcher ne…): r1=Mostly accurate (compound) · r2=Verified (compound) · r3=Verified
  - Claim 3 ("Off, the records and the walk are as before."): r1=Mostly accurate (compound) · r2=Verified (compound) · r3=Mostly accurate
  - Claim 7 (Row A3 Author note: "`ges_baseline` branches on `answer_word`'s word: an option says the…): r1=Stale · r2=Verified (compound) · r3=Stale
  - Claim 9 (Row A11 Author note: "an answer that leads with [1], 1 or keep accepts; seen or prose pic…): r1=Stale · r2=Verified (compound) · r3=Stale
  - Claim 21 ("(41 from the loop over the shapes, of which five carry `seen` or another question's line…): r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
  - Claim 25 (Research 2026-12-15, Invariants: "`--git-exec-baseline` prints one line and exits 0 ... (…): r1=Stale · r2=Mostly accurate · r3=Mostly accurate
  - Claim 28 (Scan cost: "7 to 9 s warm and 19.75 s on a cold cache on this checkout (77 `.git` entries…): r1=— · r2=Unverifiable · r3=Verified
  - Claim 42 ("so an answer is what check_answer reads ...: text after the option is not read"): r1=Verified (compound) · r2=Mostly accurate · r3=Verified
  - Claim 49 ("`git config --show-origin --list`, run on the host in the main checkout, shows each key'…): r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
  - Claim 50 ("The reader decides by the answer's first token and reads none of the text after it"; "Fo…): r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
  - Claim 59 (Test title "prints all eight sections in a repo with no docs"): r1=Verified (compound) · r2=Verified (compound) · r3=Stale
  - Claim 66 (b1c37eac's Notes: "the design note is in the unit research doc's section 9 and the handof…): r1=Unverifiable · r2=— · r3=Verified

A compound verdict counts as that run's verdict on each part, so part of the disagreement is a run that grouped statements another run split. No disagreement is between Verified and a behavioural Incorrect.

## Submitted Claims

Claims 67 to 71b are the critics' routed endorsement claims of this pass (Stage 2.5), each given a verdict by one fact-check run and appended here whole from `code-fact-check-submitted-claims-2026-12-15-feat-git-exec-state-answer-filter.md`. Submitted by: 67, 68 (also the api-consistency reviewer) and 69, the security reviewer; 70, 71a and 71b, the performance reviewer. They are not part of the three-run merge above: `Replicate verdicts` does not apply to them, and the header's totals count them (66 merged claims and these 6).

## Claim 67: "On a repo holding 18 planted program settings (core.pager, core.sshCommand, core.editor, sequence.editor, gpg.program, diff.external, core.askPass, credential.helper, pager.config, pager.rev-parse, uploadpack.packObjectsHook, core.fsmonitor, a textconv, a filter process, a `!` alias, six hooks, a worktree-config pager, and a global config and include with a pager, fsmonitor and sshCommand), neither section 7c nor `--git-exec-baseline` ran any of them."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/git-exec-state.sh:60-70`, `scripts/lib/git-exec-state.sh:130-161`, `scripts/dev-cycle.sh:236-241`, `scripts/dev-cycle.sh:810-815`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the worktree's own `scripts/dev-cycle.sh` (the whole digest, section 7c included, run once with stdout not a tty and once under a pty via `script`), `--check-answer` and `--git-exec-baseline` (accepting and writing, both without and with a tty), on git 2.39.5, with every plant below shown live except `pager.rev-parse`. It does not establish: the image-installed copy (`claude-home/`); a hooks dir reached only through an embedded repo's relative `core.hooksPath` in global config (the critic's own stated limits); that `pager.rev-parse` would stay unrun on a git version where `rev-parse` honours `pager.<cmd>` (on 2.39.5 the plant is dead even for unhardened git, so its silence proves nothing); and plants keyed to git commands that neither mode runs (receive-side hooks, for example).
**Legibility-target:** for-orchestrator-synthesis

The digest hardens every git call before any read: `git_harden` at `scripts/dev-cycle.sh:159` exports `HARDEN=(core.useReplaceRefs=false core.hooksPath=/dev/null core.fsmonitor=false core.attributesFile=/dev/null ...)` together with `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=none` (`scripts/lib/dev-cycle-read.sh:360-371`). The scan reads each config with `(cd / && git --no-pager config --file "$f" --no-includes --null --list)` (`devcontainer-config/cc-exit-scan.sh:719`, and the same form at `_snap_config`). The baseline mode is dispatched before the digest sections run: `if [[ "$CHECK" == --git-exec-baseline ]]; then ges_ok || {...}; ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`scripts/dev-cycle.sh:238-240`). `ges_baseline` (`scripts/lib/git-exec-state.sh:130-157`, read whole) and `ges_run` (`:159-161`) were read whole. Their only git calls are `check_answer` and `ges_base`'s `git rev-parse --path-format=absolute --git-common-dir` (`:70`).

Probe `$S/probe1.txt` (cwd `$S`, `timeout 900 bash probe1.txt > probe1.log`, exit 0, run ended 2026-12-15T00:29:13-08:00). Each plant is a script that touches its own marker file in `$S/p1/markers`. The 18 plants:

- **Repo config:** `core.pager`, `core.sshCommand`, `core.editor`, `sequence.editor`, `gpg.program`, `diff.external`, `core.askPass`, `credential.helper`, `pager.config`, `pager.rev-parse`, `core.fsmonitor`, `diff.tc.textconv` (`t.bin diff=tc`), `filter.p.process` (`f filter=p`) and `alias.x = !…`.
- **Six hooks:** pre-commit, post-checkout, reference-transaction, post-index-change, pre-auto-gc and post-commit.
- **Worktree config:** `extensions.worktreeConfig` with `config.worktree` `core.pager`.
- **Global config:** `$HOME/.gitconfig`, which sets `uploadpack.packObjectsHook` and `include.path = g.inc`. `g.inc` sets `core.pager`, `core.fsmonitor` and `core.sshCommand`. `GIT_CONFIG_GLOBAL` was left unset in the probe so that the global plants are live.

The entry `Q-001 · git-exec-state-<16>` was committed by plumbing with the plants off, so that it trips nothing. Results, from `$S/probe1.log`:

- Digest, no tty: exit 0, first-run listing of every plant (values hashed), `markers after digest1:` empty.
- `--check-answer Q-001`: `keep Q-001`, markers empty.
- `--git-exec-baseline Q-001`, no tty: `baseline written: 1dedf4b5…a32a`, markers empty.
- Digest under `script -qec` (a pty): `unchanged: every record outside the data-only keys matches the baseline.`, `markers after digest2 (tty):` empty.
- Baseline mode under a pty (`$S/p1/base2.typescript`): `baseline written: 1dedf4b5…`, markers empty.

Liveness controls, unhardened git in the same repo (each with its marker dir emptied first). The command tripped each marker shown:

| Command | Markers tripped |
|---|---|
| `git status` | `core.fsmonitor` and `hook.post-index-change` |
| `diff -- t.bin` | `diff.external` |
| `diff --no-ext-diff -- t.bin` | `textconv` |
| `add f` | `filter.process` |
| `script -qec "git log -1"` | `wt.core.pager`, and `core.pager` once the worktree pager was moved away |
| `script -qec "git config --list"` | `pager.config` |
| `git commit --allow-empty` (no message) | `core.editor` and `hook.pre-commit` |
| `rebase -i HEAD~1` | `sequence.editor`, `hook.post-checkout` and `hook.reference-transaction` |
| `commit -S` | `gpg.program` |
| `ls-remote ssh://nohost.invalid/x` | `core.sshCommand` |
| `git credential fill` | `credential.helper` and `core.askPass` |
| `git x` | `alias.bang` |
| `gc --auto` (gc.auto=1, 600 loose objects) | `hook.pre-auto-gc` |
| `clone --no-local` | `uploadpack.packObjectsHook` |
| In a fresh repo holding only the global plants: `git status`, a paged `log` and `ls-remote` | `g.core.fsmonitor`, `g.core.pager` and `g.core.sshCommand` |

`hook.post-commit` did not fire in either commit control above, because neither made a commit: the editor aborted one, and the gpg plant wrote no signature for the other. A follow-up control, `$S/probe1b.txt` (`timeout 60`, exit 0, 2026-12-15T00:35:39-08:00, `$S/probe1b.log`), ran `git commit --allow-empty --no-gpg-sign -m c`. It tripped `hook.post-commit`, together with `hook.pre-commit`, `hook.reference-transaction`, `hook.post-index-change` and `core.fsmonitor`.

`script -qec "git -c core.pager= -p rev-parse HEAD"` and `script -qec "git rev-parse HEAD"` tripped nothing. On git 2.39.5, `rev-parse` does not page through `pager.rev-parse`. (Paraphrased — no quote available because this is observed git behaviour, not repo code.)

**Evidence:** `scripts/dev-cycle.sh:159`, `scripts/dev-cycle.sh:236-241`, `scripts/dev-cycle.sh:810-815`, `scripts/lib/dev-cycle-read.sh:360-371`, `scripts/lib/git-exec-state.sh:60-70`, `scripts/lib/git-exec-state.sh:130-161`, `devcontainer-config/cc-exit-scan.sh:719`; output `$S/probe1.log`, `$S/probe1b.log`, `$S/p1/digest1.out`, `$S/p1/digest2.typescript`, `$S/p1/base2.typescript`

---

## Claim 68: "The untagged snapshot (the launcher's exit-scan path) produces records identical to the default branch's on a repo with an inside and an outside linked worktree, an embedded repo with a relative hooksPath, a relative hooksPath whose hooks exist only in a loop worktree, relative remotes, an insteadOf rule and a bare repo under `.worktrees/`."

**Submitted by:** security-reviewer (also api-consistency-reviewer)
**Location:** `devcontainer-config/cc-exit-scan.sh:999-1092`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git_exec_snapshot WS WS` (untagged) at HEAD against `refs/heads/main`'s `cc-exit-scan.sh` (with the same `cc-gitdir.sh`, byte-identical on both), on one scratch repository holding every listed feature, plus an embedded repo's linked worktree, a legacy `remotes/` file, a `pushInsteadOf` rule and a remote reaching the bare repo under `.worktrees/`. Stdout was byte-identical, stderr was identical and the exit codes matched, on the clean repo and on one single-fault case. It does not establish: the launcher's callers of the snapshot (`git_exit_scan`'s comparison and messages were not run); repos with other features; the two divergences the critic itself stated (the first-named reason when two reads fail, the oversized embedded `.git` message), which were not exercised.
**Legibility-target:** for-orchestrator-synthesis

Off tag mode, the new record helper appends exactly what the old code appended. `_snap_add() { if [ -n "$_snap_tagon" ]; then _snap+="$1"$'\t'"$_snap_tag"$'\n'; else _snap+="$1"$'\n'; fi }` (`devcontainer-config/cc-exit-scan.sh:196-198`). A C record gets its position only `[ -z "$_snap_tagon" ] || rec+=$'\t'"$n"` (`devcontainer-config/cc-exit-scan.sh:523`). The walk's dedup moved from `_snap_rwseen`/`_snap_seen` to `_snap_once`, keyed `"$_snap_tag|$1"`. Off tag mode, `_snap_tag` stays `-` (`devcontainer-config/cc-exit-scan.sh:1001,1053-1054,1061`), so the dedup is one set as before. (Paraphrased — no quote available because the equivalence spans the diff's eleven hunks; the execution below is the evidence.)

Probe `$S/probe2.txt` (cwd `$S`, `timeout 600 bash probe2.txt > probe2.log`, exit 0) and `$S/probe2b.txt` (`timeout 300 bash probe2b.txt | tee probe2b.log`, exit 0, ended 2026-12-15T00:30:11-08:00). Each sources `main/cc-exit-scan.sh` (`git show refs/heads/main:…`) and `head/cc-exit-scan.sh` in turn, each in its own subshell, and runs the snapshot on `$S/p2/repo`. Results:

- **Clean repo:** `ok: rc main=0 head=0; records main=102 head=102`, `ok: stdout byte-identical`, `ok: stderr identical (0 bytes)`, both sha256 `72f1a486…879b`. The records include `hook repo/.worktrees/in/.lh/pre-commit` (the loop-worktree-only hook), `hook repo/emb/hk/pre-commit`, the `embwt` worktree's `.git`, `remote repo/./up.git`, `remote repo/ins/` (the insteadOf target) and the legacy remote.
- **With a remote reaching `.worktrees/b.git`:** `main rc 0`, `head rc 0`, `ok2: byte-identical`, 115 records, including `hook repo/.worktrees/b.git/hooks/update`.
- **Fault (`chmod 000 .git/worktrees/lw`):** `fault: rc main=1 head=1`. Stdout was empty on both. Both printed the same reason (`cannot list everything under …/repo/.git: find: … Permission denied`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:196-203`, `devcontainer-config/cc-exit-scan.sh:523`, `devcontainer-config/cc-exit-scan.sh:999-1094`; output `$S/probe2.log`, `$S/probe2b.log`, `$S/p2/ok.main.out`, `$S/p2/ok.head.out`, `$S/p2/ok2.main.out`, `$S/p2/ok2.head.out`

---

## Claim 69: "Across the test corpus (116 cases) and four close-path cases (an open 7c entry that already holds the owner's own `Q-001: [2]`, `seen` or prose line, plus an answers-file line `Q-001: [1]`; before and after the cycle closes it), `--git-exec-baseline` wrote the baseline only when `--check-answer` on the same commit printed `keep Q-001`."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/git-exec-state.sh:130-157`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "write only if `--check-answer` prints exactly `keep Q-001`" direction. It was checked case by case, with both the printed line and the baseline file's existence tested, over the corpus test's 116 cases and 8 close-path checks: four own-line variants (none, `Q-001: [2]`, `Q-001: seen`, `No, revert this.`) with an answers-file `Q-001: [1]`, each before and after the close. It does not establish: the converse (that `keep` always writes; the corpus's 64 writes all paired with `keep`, but that is not the claim); a separate `--check-answer` run after the default branch moves (the critic's stated limit); entry shapes outside this corpus.
**Legibility-target:** for-orchestrator-synthesis

The only write is reached past the `case "$out" in "keep $1") ;;` arm, which matches the whole printed line. Every other arm `return`s (`scripts/lib/git-exec-state.sh:133-147`). It is then gated on the heading regex, the hash prefix and `[[ ! -d "$b" ]] && t="$(mktemp -- "$b.XXXXXX")"` before `mv -f -- "$t" "$b"` (`scripts/lib/git-exec-state.sh:148-156`; function read whole to `:157`).

Probe: a scratch copy of the test file, `$S/p3/ges.bats`, with `DC` pointed at the worktree's `scripts/dev-cycle.sh`, an `echo "CORPUS NT=$NT NW=$NW" >&3` before the corpus test's closing checks, and one added test that uses the file's own `entry`, `afile`, `ans` and `both` helpers. `both` checks, per case, that a write pairs with `keep Q-001` and the file existing, and that a non-write pairs with anything else and no file. Command `timeout 600 bats -f 'accept rule is a filter|probe: close-path' ges.bats > bats3.log` (cwd `$S/p3`, exit 0, 2026-12-15T00:30:27 to 00:31:07-08:00). Output:

- `CORPUS NT=116 NW=64`, then `ok 1 the accept rule is a filter …`.
- **Close-path, before the close:** all four refused with `refuse baseline: Q-001 is not marked ANSWERED … (keep from docs/human-author/answers-12-9-26.txt:1), and this mode reads only a closed entry`.
- **After the close:**
  - No own line: `baseline written: 448eb3ef…` with `--check-answer` `keep Q-001`.
  - Own `[2]`: `refuse baseline: its entry … reads drop but …answers-12-9-26.txt:1 reads keep` (`--check-answer`: the same skip).
  - Own `seen`: likewise, with `unrecognized`.
  - Own prose `No, revert this.`: `baseline written: 448eb3ef…`, with `--check-answer` `keep Q-001`.
- `CLOSE NT=8 NW=2`, then `ok 2`.

The prose case's write is consistent with the claim (`keep` was printed). It is the residual the shared context records (check_answer reads that prose as no answer line).

**Evidence:** `scripts/lib/git-exec-state.sh:130-157`, `test/scripts/git-exec-state.bats:44-62`, `test/scripts/git-exec-state.bats:150-240`; output `$S/p3/bats3.log`, probe file `$S/p3/ges.bats`

---

## Claim 70: "The post-scan pipeline (`GES_PERL`, `sort -u`, `sha256sum`, `ges_split`'s single awk pass) runs in milliseconds on this checkout's records (about 740) and is linear in the record count; all of section 7c's cost is the scan's walk."

**Submitted by:** performance-reviewer
**Location:** `scripts/lib/git-exec-state.sh:57-58`, `scripts/lib/git-exec-state.sh:67-70`, `scripts/lib/git-exec-state.sh:72-78`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers wall-clock times of the scan and each later step on `/workspace` at the time of the run (741 raw records, 585 kept), and the steps' scaling on synthetic record files of 1x, 4x, 16x and 64x that size. The record count, the milliseconds and the "scan is the cost" parts hold. "Linear" holds only approximately: `sort -u` is O(n log n), and measured growth per 4x records is 4.2x to 4.9x. It does not establish: `scan_diff`'s cost on a large changed or first-run listing beyond the one measured here; timings on other hosts or under load; the scan's own complexity.
**Legibility-target:** for-author

The steps: `perl -e "$GES_PERL" "$GES_DATA" < "$1.raw" > "$1.kept" && LC_ALL=C sort -u -- "$1.kept" > "$1"` (`scripts/lib/git-exec-state.sh:67`). `ges_hash() { awk -v re="$GES_ALLOW" '$0 !~ re' "$1" | sha256sum | cut -c1-64; }` (`:70`). `ges_split` is one `awk` over both files (`:72-78`). `GES_PERL` (`:32-58`, read whole) makes one pass to bucket records by context, one pass per context over its own records, one output pass, and one `s///ge` per output line. Its loops are linear apart from hash-table growth. (Paraphrased — no quote available because the loop structure spans `:36-58`.)

Probe `$S/probe4.txt` (cwd `$S`, `timeout 120 bash probe4.txt > probe4.log`, exit 0, 2026-12-15T00:31:33 to 00:31:39-08:00). It sources the worktree's lib, sets git_harden's environment, `cd /workspace` (reads only) and times each step with bash `time`:

| Step | Time |
|---|---|
| scan (`git_exec_snapshot … tags …`) | 5.521 s, `records=741` |
| `GES_PERL` | 0.007 s |
| `sort -u` | 0.002 s (`kept=585`) |
| `ges_hash` | 0.001 s |
| `ges_split` vs an empty baseline | 0.001 s |
| `ges_split` vs an equal baseline | 0.005 s |

Synthetic copies (paths re-prefixed per copy):

| Copies | Raw records | perl | sort | hash | split |
|---|---|---|---|---|---|
| K=1 | 741 | 0.008 s | 0.001 s | 0.001 s | 0.002 s |
| K=4 | 2964 | 0.015 s | 0.002 s | 0.002 s | 0.005 s |
| K=16 | 11856 | 0.044 s | 0.004 s | 0.006 s | 0.013 s |
| K=64 | 47424 | 0.199 s | 0.019 s | 0.025 s | 0.064 s |

From K=16 to K=64 (4x records) the steps grow 4.5x, 4.75x, 4.2x and 4.9x. That is near-linear, slightly above.

Probes `$S/probe4b.txt` (`> probe4b.log`) and its first-run variant (`> probe4c.log`), both under `timeout 120`, exit 0, ended 2026-12-15T00:32:03-08:00. They timed the whole section body. `ges_load` took 0.007 s. `ges_run ges_section` took 4.992 s (the missing-baseline path) and 4.998 s (the first-run listing with `scan_diff` over all records). So the non-scan share of section 7c is a few tens of ms out of about 5 s.

A precise version would say: "near-linear (sort is O(n log n)); the scan is over 99% of the section's time".

**Evidence:** `scripts/lib/git-exec-state.sh:32-58`, `scripts/lib/git-exec-state.sh:60-78`, `scripts/lib/git-exec-state.sh:85-110`; output `$S/probe4.log`, `$S/probe4b.log`, `$S/probe4c.log`

---

## Claim 71a: "an embedded repository's shared git dir is walked once per linked worktree of it whose `.git` file `find` lists before the embedded repository's own `.git`"

**Submitted by:** performance-reviewer
**Location:** `devcontainer-config/cc-exit-scan.sh:1047-1055`
**Type:** Behavioral / Performance
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which worktree contexts re-walk the embedded repository's common dir, for one embedded repository with three linked worktrees under five list orders. It does not establish the walk count for nested embedded repositories, or for worktrees whose private dirs are outside the common dir's `worktrees/`.
**Legibility-target:** for-author

The repeat is not limited to the worktrees listed before the repository's `.git`. Once any one of them is listed first, every linked worktree of the repository gets its own walk of the shared git dir. The first worktree context's walk of the common dir reaches `_snap_nested "$real/worktrees" tag` (`devcontainer-config/cc-exit-scan.sh:963`). That sets each sibling's own context: `_snap_tag="$(printf '%q' "$real/${f%%/*}")"` (`:889`). Each sibling's private dir then reaches the common dir through `commondir`: `if [ -n "$line" ] && [ -d "$c" ] && _snap_inside_ws "$c"; then _snap_gitdir "$c"` (`:916`). `_snap_once` lets each context walk it once, because it refuses only when `"-|$1"` or `"$_snap_tag|$1"` was seen (`:202-205`).

Probe `$S/probe5.txt` (cwd `$S`, `timeout 600 bash probe5.txt > probe5.log`, exit 0, ended 2026-12-15T00:33:27-08:00). The real `find` order was `wb/.git, .worktrees/in/.git, emb/.git, emb/.worktrees/wc/.git, wa/.git`. Only `wb` precedes `emb/.git`, yet in that order (`[natural]`) the contexts that recorded `emb/.git/config` were `- emb/.git/worktrees/wa emb/.git/worktrees/wb emb/.git/worktrees/wc`. Per-context record counts (`$S/probe5b.log`): 28 each for wa, wb and wc in the natural order, against 8 each when `emb/.git` is forced first.

A precise version would say: "walked once per linked worktree of it, all of them, when any of its worktrees' `.git` files is listed before its own `.git`".

**Evidence:** `devcontainer-config/cc-exit-scan.sh:200-205`, `devcontainer-config/cc-exit-scan.sh:880-892`, `devcontainer-config/cc-exit-scan.sh:898-964`, `devcontainer-config/cc-exit-scan.sh:1047-1061`; output `$S/probe5.log`, `$S/probe5b.log`, `$S/p5/snap.natural`, `$S/p5/snap.emb-first`

---

## Claim 71b: "The repeated worktree-context walks never change section 7c's hash: `GES_PERL` drops the context field, and the duplicated records are not under the worktree's private dir, so they are neither dropped by the worktree rule nor split into distinct output lines. So the 7c hash does not depend on `find`'s readdir order."

**Submitted by:** performance-reviewer
**Location:** `devcontainer-config/cc-exit-scan.sh:1047-1055`, `scripts/lib/git-exec-state.sh:32-58`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one checkout holding an embedded repository (with a relative hooksPath, a relative remote and three linked worktrees, two at the checkout's top level and one under its own `.worktrees/`) plus the checkout's own loop worktree, under five orders of the embedded-repo pass's list. Section 7c's printed hash line and the kept records were identical in every order. It does not establish orders `find` would produce that the shim cannot express: the shim permutes only that pass's output list, never the readdir of the nested `find` calls. Nor does it establish other layouts: nested embedded repos, `.git` links, or container-form `.git` files.
**Legibility-target:** for-orchestrator-synthesis

The code drops the context. Records are bucketed by `push @{$by{$f[-1]}}, \@f;` and the field is removed by `pop @$f;` before output (`scripts/lib/git-exec-state.sh:38,46`). Entry-order records are keyed `"$t\t$x"` but printed as `"F\tentry-order\t$cf\t" . hn(...)` without `$t` (`:57`). The output is a set, `$out{join("\t", @$f)} = 1` (`:56`), and is then `sort -u`'d (`:67`). The worktree rule drops a context's records only when they lie under `$t` or `$drop{$t}` (`:47`). The duplicated common-dir records (`…/emb/.git/config`, hooks and so on) are under neither.

The order could not be forced with real readdir. In the sandbox (overlayfs), `find` returned names in a name-determined hash order, the same for two dirs created in opposite orders (`x/wb x/emb x/wa` and `y/wb y/emb y/wa`). Same-tree layouts therefore cannot differ in order, and renamed layouts change the recorded paths.

So probe `$S/probe5.txt` puts a strict PATH shim for `find` first in PATH. It reorders only the argv `-P WS -mindepth 2 -name .git -print0` and execs the real `find` for every other call, unchanged. It ran the tagged snapshot and the full digest (`bash scripts/dev-cycle.sh` from the worktree) per order: `natural`, `reverse`, `sorted`, `emb-first` and `emb-last`. The shim log shows 2 calls per order, each with 5 entries.

- **Raw tagged snapshots differ by order:** 120 records in the natural, reverse and emb-last orders, 60 in the sorted and emb-first orders.
- **Kept records do not differ** (`$S/probe5b.log`): `kept=36 sha=815561eb0789d0a8` in all five orders, `under-worktree-private-dirs=0`, `emb-config-lines=9`.
- **Section 7c printed `Git exec state hash: 9bb47ebecc796e8bbad66d6bf4162630e6d7df01284cb1acfc2f661a5ca594f6` in all five orders,** each with rc 0.

**Evidence:** `scripts/lib/git-exec-state.sh:32-58`, `scripts/lib/git-exec-state.sh:67`, `devcontainer-config/cc-exit-scan.sh:321-327`, `devcontainer-config/cc-exit-scan.sh:1043-1061`; output `$S/probe5.log`, `$S/probe5b.log`, `$S/p5/digest.*`, `$S/p5/shim.log`

---
