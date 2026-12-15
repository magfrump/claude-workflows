# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter (branch `feat/git-exec-state-answer-filter`)
**Commit:** dffa3867
**Scope:** full branch against `refs/heads/main` (`git diff refs/heads/main...HEAD -- . ':!docs/reviews'`, 14 files), plus the eight override-log rows of 2026-12-15 for this branch, the Status and Author-note cells of `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md`, and the branch's commit messages
**Checked:** 2026-12-15
**Total claims checked:** 50
**Summary:** 40 verified, 3 mostly accurate, 4 stale, 2 incorrect, 1 unverifiable

Execution provenance. Every executed claim below ran in the review sandbox (bash 5, git, mawk 1.3.4, bats) on 2026-12-15 between 08:03Z and 08:11Z. Captured outputs are in this run's scratch directory, `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p3/fc3/` (called `FC3/` below). The orchestrator's brief allowed this agent to write only this report in the worktree, so `docs/reviews/execution-logs/` was not used. Mutations ran on `git archive HEAD` copies under `FC3/` (`FC3/mut.sh`; the worktree was never edited). Every process this run started has exited.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) was read. No claim here matches a logged pattern; in particular, no `build-loop.sh --check-answer` misattribution appears in the diff (grep of the diff: no hits). No new fabrication was found, so the log is not updated.

---

## Claim 1: "Off, the records and the walk are as before."

**Location:** `devcontainer-config/cc-exit-scan.sh:192-193`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the untagged snapshot's records and exit codes on two repositories, plus one read-failure message; does not establish identical failure messages for every untagged read fault (only the oversized embedded `.git` case was probed).
**Legibility-target:** for-author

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

## Claim 2: "the dev-cycle digest's section 7c ... is its one user, and the launcher never sets it" / "tag mode only adds fields: untagged, its records are the launcher's"

**Location:** `devcontainer-config/cc-exit-scan.sh:180-182`, `:1001-1003`; `test/scripts/git-exec-state.bats:219-229`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the third-argument gate and the test's strip-and-compare of tagged against untagged records; does not establish that no launcher script outside this repo passes `tags`.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-exit-scan.sh:1002-1003
  [ "${3:-}" != tags ] || _snap_tagon=1
  [ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' "$3"; return 1; }
```

The only caller that passes `tags` is `ges_snapshot` (`scripts/lib/git-exec-state.sh:64`: `git_exec_snapshot "$ws" "$ws" tags config ...`) (paraphrased — no quote available because this is an absence claim: a grep of the repo for `git_exec_snapshot` with a third argument finds only this call and the test). Test 7 ("tag mode only adds fields") passed. It drops the trailing context field, and the position field on C records, then diffs the result against the untagged run. It also checks that a misspelt mode `tag` is refused with `unknown snapshot mode tag`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:995-1003`; `scripts/lib/git-exec-state.sh:64-66`; `test/scripts/git-exec-state.bats:219-229`; `FC3/bats-ges.txt` (`timeout 600 bats test/scripts/git-exec-state.bats`, cwd worktree, exit 0, 08:04:11Z–08:05:22Z)

---

## Claim 3: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510-512`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the staging lines and the lib's path computation; does not establish the result inside a released image on a host, which `a51fee8b`'s `Live-verified: no` trailer says has not run.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/install.sh:511-512
  mkdir "$stage/claude-home/devcontainer-config" || exit 1
  extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh
```

```bash
# scripts/lib/git-exec-state.sh:13
GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)" && GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh" || GES_SCAN=""
```

From `claude-home/scripts/lib/`, `../..` is `claude-home`, so the scan is found at `claude-home/devcontainer-config/`. The `install.sh` tests of `test/cc-isolated-functions.bats` pass (12 ok). They include the two changed ones, which assert the staged copies and that an uncommitted edit of the scan is not staged.

**Evidence:** `devcontainer-config/install.sh:507-513`; `scripts/lib/git-exec-state.sh:13-21`; `test/cc-isolated-functions.bats:911-935`; `FC3/other-tests.txt` (`bats -f install.sh test/cc-isolated-functions.bats`, cwd worktree, exit 0, `FC3/other-time.txt`)

---

## Claim 4: Carried-forward rubric rows R3, A20, A21, A22, A23, A24 (2026-12-14) and A19, A20 (2026-12-09-c2) are "Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:19-31`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the removed symbols are gone and that the write needs `keep ID` at HEAD; does not re-judge whether the earlier rubrics' findings were complete.
**Legibility-target:** for-orchestrator-synthesis

The Author notes say R3 was fixed by "the baseline is written only on `check_answer`'s `keep ID`". At HEAD that is the only path to the write:

```bash
# scripts/lib/git-exec-state.sh:133-135
  check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"
  case "$out" in
    "keep $1") ;;
```
(excerpt ends :135; enclosing ges_baseline() continues to :157 — read)

A21's note says the wording globs were removed, A22's that `GES_ENTRY_AWK` was removed, and A24's that `ges_names` was removed. A grep of the lib for `ges_names`, `GES_ENTRY_AWK` and `GES_OK_AWK` gives 0 hits. The R3 corpus cases (`test/scripts/git-exec-state.bats:172-179`) pass. A widening mutation fails the differential test (Claim 31).

**Evidence:** `scripts/lib/git-exec-state.sh:130-157`; `test/scripts/git-exec-state.bats:171-179`; `FC3/bats-ges.txt`

---

## Claim 5: Fixed rows A1, A2, A4, A5, A6, A9, A10, A12, A13, A15–A20, C1, C2, C6, C16, C18–C20: the code at HEAD does what each Status and Author note says

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:62-111` (rows A1–A20, C1–C20)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named fix's presence at HEAD (rows A3, A8 and A11 are Claims 6 to 8); does not re-judge whether each fix is the right one, and C20's "marker claim is checked at handoff" cannot be checked until the marker exists.
**Legibility-target:** for-orchestrator-synthesis

The spot checks below were each read at HEAD.

- A1/A2: the skill files a `you: judgment` entry with "`[1] accept` ... and `[2] not accepted`" (`skills/dev-cycle/SKILL.md:446`), and has "an answer that says more than its option ... is not recorded or closed" (`:447`). The decline helper no longer says "revert or explain": `ges_decline() { echo "declined: $1, so the state is not accepted"; }` (`scripts/lib/git-exec-state.sh:125`).
- A4: "the pattern of build-loop.sh's approval() without its answers-file acceptance" (`git-exec-state.sh:116`). The skill has "That is `--approved`'s check without its answers-file acceptance" (`SKILL.md:447`).
- A5/A17: the contract sentence (`scripts/lib/dev-cycle-read.sh:1368-1371`, Claim 29).
- A6/A18: the tie test reads the loop line (`test/scripts/git-exec-state.bats:261`), and six mutants fail it (Claim 42).
- A9: "The `*)` arm refuses, naming the ID and saying the line has no known shape" (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:88`).
- A12: the retitled test is at `test/scripts/git-exec-state.bats:230`.
- A13: "this mode reads only a closed entry" (`git-exec-state.sh:144`). The skill has "read the line at PATH:LINE itself" (`SKILL.md:447`).
- A15: `d) [[ "$rule" == "declined: Q-001's answer on the default branch reads ${ca% Q-001} to --check-answer, not keep"* ]]` (`git-exec-state.bats:58`).
- A16: the messages read "([1] or keep alone accepts ...)" (`git-exec-state.sh:137`). Its last clause is wrong; see Claim 33.
- A19: "a 7c entry needs no `Applied:` line" (`SKILL.md:447`).
- A20: the unit doc names the judgment entry, "(a `you: judgment` entry with `[1] accept` and `[2] not accepted` since section 9's route design ...)" (`docs/working/research-2026-12-07-git-exec-state-c2.md:133`).
- C1: "four awk programs ... and seven functions" (`research-2026-12-15...:14`).
- C2: "OPEN: run `--check-answer Q-NNN`, act on a `from PATH:LINE` reading as below" (`SKILL.md:446`).
- C6: "`git config --show-origin --list`, run on the host" (`SKILL.md:446`).
- C16: the override-log rows name functions; the C9 row's 150 is a test refusal (`git-exec-state.bats:217`).
- C18: "goes in the record and the final message ... as step 7 treats a skip" (`SKILL.md:447`).
- C19: the digest comment carries no cost figure (`scripts/dev-cycle.sh:813`).
- C20: the `*)` arm flattens a multi-line reading, `out="${out//$'\n'/ }"` (`git-exec-state.sh:141`).

The whole test file passes (12/12).

**Evidence:** `scripts/lib/git-exec-state.sh:113-157`; `skills/dev-cycle/SKILL.md:445-448`; `scripts/dev-cycle.sh:810-815`; `test/scripts/git-exec-state.bats:45-60,217,230,258-272`; `docs/reviews/override-log.md:1136-1143`; `FC3/bats-ges.txt`

---

## Claim 6: Row A3 Author note: "`ges_baseline` branches on `answer_word`'s word: an option says the cycle closes the entry first, a line that picks no option says the entry stays open"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:64` (row A3)
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two refusal wordings at HEAD; does not affect the row's Fixed status (the branching on `answer_word` exists), only the wording its note quotes.
**Legibility-target:** for-author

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

## Claim 7: Row A8 Author note: "The digest prints `Section 7c took N s.` after the section, with a comment giving the per-repository cost."

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:69` (row A8)
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comment beside the timing line; the printed line itself is Verified (Claim 27).
**Legibility-target:** for-author

```bash
# scripts/dev-cycle.sh:812-814
else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true
  # Shown because the scan's walk of the checkout is most of a digest's time.
  echo "Section 7c took $((SECONDS - ges_t)) s."; fi
```

The comment gives no per-repository cost. Row C19's fix (84d52584) removed it: "the digest comment gives the reason without a cost figure". A8's note was not updated. This is doc only (a review record).

**Evidence:** `scripts/dev-cycle.sh:810-814`; rubric rows A8 and C19

---

## Claim 8: Row A11 Author note: "an answer that leads with [1], 1 or keep accepts; seen or prose picks no option"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:72` (row A11)
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording at HEAD; does not affect A11's Fixed status (the complete-list claim it flagged is gone).
**Legibility-target:** for-author

The note quotes a decline wording that 84d52584 (row A16) replaced. At HEAD the line reads `... not keep ([1] or keep alone accepts; seen or prose picks no option)` (`scripts/lib/git-exec-state.sh:137`). This is doc only (a review record). For the accuracy of the new wording, see Claim 35.

**Evidence:** `scripts/lib/git-exec-state.sh:137`; rubric rows A11 and A16

---

## Claim 9: Override-log row (C8): "mawk exits 2 on a failed write or close, so a full TMPDIR in `ges_split` prints NOT checked"

**Location:** `docs/reviews/override-log.md:1139`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers mawk 1.3.4 (this sandbox's `/usr/bin/awk`) and the `ges_split` call sites; does not establish the exit code for another awk (gawk, busybox) in another image.
**Legibility-target:** for-orchestrator-synthesis

Executed: `awk 'BEGIN{print "x" > "/dev/full"}'` prints `awk: close failed on file /dev/full (No space left on device)` and exits 2. `awk` is `/usr/bin/mawk`, `mawk 1.3.4 20200120`. `ges_split` returns awk's status as its last command (`scripts/lib/git-exec-state.sh:74-77`). Every caller turns a failure into NOT checked:

```bash
# scripts/lib/git-exec-state.sh:100
  ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }
```

The first-run call at `:92` does the same ("the records could not be listed"). Test 12 runs this path with an awk stub that exits 2.

**Evidence:** `scripts/lib/git-exec-state.sh:72-77,92,100`; `test/scripts/git-exec-state.bats:309-317`; `FC3/awk-recorded.txt` (cwd worktree, 08:08:35Z)

---

## Claim 10: Override-log row (C10): "0.13 s over 40 records beside a 7 s scan"

**Location:** `docs/reviews/override-log.md:1141`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's 40 records in this checkout; the number is time-varying (one record a day).
**Legibility-target:** for-orchestrator-synthesis

Executed: `ls docs/working/cycles/cycle-*.md | wc -l` gives 40. Timing `ges_recorded` with the reader lib loaded gives `ges_recorded real 0.141 s` (rc=1: no record holds a hash line). The function reads the records in glob order, oldest first:

```bash
# scripts/lib/git-exec-state.sh:112
ges_recorded() { local f; for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1; }
```

**Evidence:** `scripts/lib/git-exec-state.sh:112`; `FC3/awk-recorded.txt` (`bash -c 'source scripts/lib/dev-cycle-read.sh; source scripts/lib/git-exec-state.sh; ROOT_REAL=...; time ges_recorded'`, cwd worktree, exit 0, 08:08:35Z)

---

## Claim 11a: Override-log row (C9): "or the corpus passes 150 cases, where the test now refuses"

**Location:** `docs/reviews/override-log.md:1140`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counter and the refusal; does not establish that every `both` call is counted outside the one test (only the differential test calls it).
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/scripts/git-exec-state.bats:50, :217
    local ca rule; rm -f .git/cw-git-exec-state; NT=$((NT + 1))
    [ "$NT" -le 150 ] || { echo "the corpus has $NT cases: move this test to its own file"; return 1; }
```

An instrumented copy counted 116 cases at HEAD.

**Evidence:** `test/scripts/git-exec-state.bats:49-60,215-217`; `FC3/counts.txt`, `FC3/count-run.txt` (instrumented copy under `FC3/m-count`, `bats -f 'the accept rule is a filter'`, exit 0, 08:07:19Z–08:07:50Z)

---

## Claim 11b: Override-log row (C9): "The differential test takes 47 to 52 s of its file's about 90 s"

**Location:** `docs/reviews/override-log.md:1140`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one run in this sandbox; timing depends on host load, so the recorded figures cannot be reproduced as such.
**Legibility-target:** for-orchestrator-synthesis

In this run the whole file took 71 s (08:04:11Z–08:05:22Z) and the differential test alone took about 31 s (08:07:19Z–08:07:50Z, instrumented copy). That is about 44% of the file, against the row's 52–58%. The direction holds: it is the largest single test. The absolute figures are a past measurement under different load. Checking them would need the original run's host state.

**Evidence:** `FC3/bats-start.txt`, `FC3/count-time.txt`

---

## Claim 12: Override-log rows A7, C3, C5, C11 and A14: "the baseline mode is the lib's only writer"; "The usage line now marks it as the one mode that writes"; "the directory is made inside the function and removed on every return"; "A later `[2]` does refuse"; the formats "are now held by tests (the loop-worktrees test, and a link-target assertion in the first-run test)"

**Location:** `docs/reviews/override-log.md:1136-1138,1142-1143`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named functions and tests; "only writer" means the only write to the repository or the common git dir (the section writes temp files under `ges_run`'s TMPDIR); does not cover an interrupted run's leftover temp dir, which C11's own row acknowledges.
**Legibility-target:** for-orchestrator-synthesis

The only write outside TMPDIR is in `ges_baseline`: `{ echo "$GES_HDR"; cat -- "$2/now"; } > "$t" && mv -f -- "$t" "$b"` (`scripts/lib/git-exec-state.sh:155`). `ges_run`'s temp dir is created and removed in one function: `d="$(mktemp -d)" ... ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` (`:160`). The usage line reads `--git-exec-baseline Q-NNN   (the one mode that writes: section 7c's baseline)` (`scripts/dev-cycle.sh:15`). A later file `[2]` refuses: corpus case "the file line changed after the close" is `r` (`test/scripts/git-exec-state.bats:214`). The link-target assertion is `"hooks/pre-push  link -> #"*" file "*` (`:66`). Test 8's file snapshot ("writes only its own file") passed. A full digest left `git status --porcelain` empty.

**Evidence:** `scripts/lib/git-exec-state.sh:154-161`; `scripts/dev-cycle.sh:15`; `test/scripts/git-exec-state.bats:66,118-129,214,252-256`; `FC3/bats-ges.txt`; `FC3/digest-time.txt`

---

## Claim 13: Unit doc "For the dev cycle": "file the entry (a `you: judgment` entry with `[1] accept` and `[2] not accepted` since section 9's route design ...) and, once answered, run the baseline mode with its ID (the skill's step 0.4 lines)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the route and the cross-reference; "step 0.4" is read as step 0's item 4, "The digest".
**Legibility-target:** for-orchestrator-synthesis

Step 0's item 4 is `4. **The digest**: \`dev-cycle.sh\` through d6 from WT.` (`skills/dev-cycle/SKILL.md:440`). The 7c lines sit in that item (`:446-448`) and name the judgment entry.

**Evidence:** `skills/dev-cycle/SKILL.md:440-448`

---

## Claim 14: Unit doc section 9, the rule and the design: "`check_answer ID` ... prints exactly `keep ID`. That is: the entry is marked ANSWERED and reads keep ... and no skip row ... applies"; "`approval()` pattern ... without its answers-file acceptance (`approval()` drops a ` from PATH:LINE` suffix first, which is candidate 11)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:227`, `:241`, `:269`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comparison against `approval()`; does not establish behaviour if `approval()` changes.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/build-loop.sh:1995-2000
  check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"
  r="$(answer_word "$raw" "$1")"  # an answers file's answer names it after " from ": the same answer
  # Its PATH:LINE, for every refusal of such an answer (the path passed main_entry's pathform: no line break).
  [[ "$raw" == "$r" ]] || from=" (from ${raw#"$r from "})"
  case "$r" in
    "keep $1") ;;
```
(excerpt ends :2000; enclosing approval() continues to :2009 — read)

`approval()` takes `keep ID from PATH:LINE` after `answer_word`. `ges_baseline` compares the raw line, `"keep $1") ;;` (`scripts/lib/git-exec-state.sh:135`). So the doc's "without its answers-file acceptance" is exact.

**Evidence:** `scripts/build-loop.sh:1981-2009`; `scripts/lib/git-exec-state.sh:130-157`

---

## Claim 15: Unit doc "Other choices": "An open entry that an answers file answers refuses in two wordings, each naming the file and line ...; the `declined:` line's word after "reads" is `check_answer`'s own ...; the skill routes on it, the usage line declares it and the corpus asserts it in every decline case"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:288`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two refusal wordings, the declared word and the corpus assertion; the same sentence's claim that the messages "never" say what the cycle does next is Claim 33 (Incorrect).
**Legibility-target:** for-orchestrator-synthesis

The word comes from `${out% "$1"}` (`scripts/lib/git-exec-state.sh:137`). The usage line declares `(WORD its drop, done or unrecognized)` (`scripts/dev-cycle.sh:94`). The `d` arm of `both` asserts `reads ${ca% Q-001} to --check-answer` (`test/scripts/git-exec-state.bats:58`). The two open-entry wordings are pinned at `:208`, `:210` and `:212`. The test passes.

**Evidence:** `scripts/lib/git-exec-state.sh:136-146`; `scripts/dev-cycle.sh:91-94`; `test/scripts/git-exec-state.bats:58,205-212`; `FC3/bats-ges.txt`

---

## Claim 16: "If it adds a new printed shape for an answered entry, `ges_baseline`'s last case arm refuses it as a line in no known shape."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers new shapes that `answer_word` does not rewrite; a new shape of the form `OPTION ID from ...` is stripped by `answer_word` and refused with the "an answers file answers it" wording instead. It still refuses, but not "as a line in no known shape".
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/git-exec-state.sh:141-143
      out="${out//$'\n'/ }"; w="$(answer_word "$out" "$1")"; b="$1 is not marked ANSWERED in the questions files on the default branch"
      case "$w" in
        "$out") ges_refuse "--check-answer printed a line in no known shape for $1" ;;
```
(excerpt ends :143; the arm continues to :146 — read)

`answer_word` changes only `keep|drop|done|unrecognized ID from *` (`scripts/lib/dev-cycle-read.sh:1415`), so any other shape reaches the "no known shape" refusal. No branch of the arm writes.

**Evidence:** `scripts/lib/git-exec-state.sh:140-146`; `scripts/lib/dev-cycle-read.sh:1414-1416`

---

## Claim 17: "at 6c96f1b8, 64 of its 114 cases write a baseline, 39 decline and 11 refuse, and 44 of the 64 carry other text beside an accept word (41 from the loop over the shapes ...) ... The review's fix round adds two refusing cases ..., 116 in all."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at HEAD (64 written, 39 declined, 13 refused, 116 total), which equal the doc's 114 plus two refusing cases; the 6c96f1b8 counts were not rerun at that commit.
**Legibility-target:** for-orchestrator-synthesis

An instrumented copy of the test logged each case's outcome. Results: 64 `W`, 39 `D`, 13 `R`, 116 cases in all. Of the writes, 22 are "[1], then: SHAPE" and 19 are "SHAPE, then [1]", which makes the doc's 41. Add R3's prose case and the two one-line cases for 44.

**Evidence:** `test/scripts/git-exec-state.bats:147-218`; `FC3/counts.txt` (`CNT=FC3/counts.txt timeout 600 bats -f 'the accept rule is a filter' test/scripts/git-exec-state.bats`, cwd `FC3/m-count`, exit 0, 08:07:19Z–08:07:50Z; the copy differs from HEAD by one logging line, `FC3/m-count/test/scripts/git-exec-state.bats:58`)

---

## Claim 18: "Measured in the review section of `docs/working/research-2026-12-15-git-exec-state-answer-filter.md` (`git diff --numstat refs/heads/main -- . ':!docs'`); 752 code lines at the carry-over commit a51fee8b, limit ~800."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:322`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pointer and the 752 figure; does not judge whether the Review section is meant to be filled before merge.
**Legibility-target:** for-author

The 752 is right: `git diff --numstat refs/heads/main...a51fee8b -- . ':!docs'`, added plus removed, gives 752. The pointer is wrong. The Review section it names holds only a placeholder:

```markdown
<!-- docs/working/research-2026-12-15-git-exec-state-answer-filter.md:119-121 -->
## Review

(filled in by the review-fix loop)
```

No size measurement is there. The measurements are in the commits' `Size:` lines (699 at HEAD; Claim 44). This is doc only. A reader following the pointer finds nothing.

**Evidence:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:119-121`; numstat run (cwd worktree; output inline in this run's transcript, reproduced in Claim 44)

---

## Claim 19: The 2026-12-09 doc: "Superseded (2026-12-15): the added-lines rule this doc records never reached the default branch. The owner's Q-459 [3] replaced it with a filter on the answer reader"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:4`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Q-459 answer and the branch's absence from main.
**Legibility-target:** for-orchestrator-synthesis

Q-459 reads `Q-459: [3] (from docs/human-author/answers-12-14-26.txt:1)`, and its option [3] is "**[3] pause for redesign** | Rebuild the rule as a filter on `--check-answer` in a new brief" (`docs/working/questions-archive.md:14539-14557`).

**Evidence:** `docs/working/questions-archive.md:14537-14557`

---

## Claim 20: This branch's doc, "What exists" and "Gotchas": "257 lines at the carry-over commit a51fee8b ... Lines 109 to 253 are the added-lines rule: four awk programs ... and seven functions"; "`git-exec-state.sh:217-224`"; "`scripts/build-loop.sh:1990-2009`"; t3 "reads a you: fyi's seen as no option"; "`dev-cycle-read.sh:36-42`"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:14-18,35`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each count and line range at the named commit.
**Legibility-target:** for-orchestrator-synthesis

`git show a51fee8b:scripts/lib/git-exec-state.sh | wc -l` gives 257. In that file the rule's comment starts at :109, the awk programs are at :116, :132, :150 and :162, the seven functions are at :170-215, and `ges_run` is at :255. The cited case statement is at :218-224 (`"keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;` and the two skip globs). `approval()` spans `scripts/build-loop.sh:1990-2009` at HEAD. The t3 legend reads `t3  dev-cycle.bats  --check-answer reads a you: fyi's seen as no option` (`scripts/lib/dev-cycle-read.sh:1376`). Lines 36-41 of the reader lib hold "A caller that also reads ANSWER_HEADING ... runs check_answer in its own shell, its output to a file".

**Evidence:** `FC3/a51-lib.sh` (copy of a51fee8b's lib); `scripts/build-loop.sh:1990-2009`; `scripts/lib/dev-cycle-read.sh:36-42,1376`

---

## Claim 21: "`--git-exec-baseline` prints one line and exits 0: ... (`scripts/dev-cycle.sh:91-92`; the skill reads those words)"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line citation only; the behaviour is Verified in Claim 25.
**Legibility-target:** for-author

The mode's usage entry spans `scripts/dev-cycle.sh:91-94`. The outcome list itself is at :93-94: `#             One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: Q-NNN's answer ... reads WORD to` / `#             --check-answer ..." (WORD its drop, done or unrecognized) or "refuse baseline: WHY".`. Lines 91-92 hold only the write condition. The precise citation is `:91-94`. This is doc only.

**Evidence:** `scripts/dev-cycle.sh:91-95`

---

## Claim 22: "the unit goes from 752 code lines to about 650"; "This narrows the owner's Q-434 [2] ("only `seen`, `[1]` or `keep`") to its last two words, which the owner's Q-459 [3] (a filter on `--check-answer`) forces."

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:65`, `:112`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size at 6c96f1b8 and the quoted answers; does not judge whether the narrowing needs a new owner question (rubric row C17).
**Legibility-target:** for-orchestrator-synthesis

The numstat sum at 6c96f1b8 is 652. Q-434 reads `Q-434: [2]`, and its table row is "**[2] Only `seen`, `[1]` or `keep`**" (`docs/working/questions-archive.md:13312,13322`). `check_answer` reads `seen` as unrecognized: the option rule returns "unrecognized" unless the span starts with `[1]`–`[3]` or `1|2|3|keep|drop|done` (`scripts/lib/dev-cycle-read.sh:1171-1174`).

**Evidence:** `docs/working/questions-archive.md:13310-13325`; `scripts/lib/dev-cycle-read.sh:1168-1182`

---

## Claim 23: "The performance review measured 7 to 9 s warm and 19.75 s on a cold cache on this checkout (77 `.git` entries ...; sections 1 to 7b take 1.4 s) ... The override-log row of 2026-09-27 (`integrate/q076`, "revisit if a real checkout exceeds ~10 s per snapshot") is at its trigger."

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:115`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the warm band (one run: 7c 8 s of an 8.72 s digest) and the override-log row; the 77-entry count and the cold-cache figure are past measurements (the untagged scan of `/workspace` today records 72 `dotgit` entries) and were not reproduced.
**Legibility-target:** for-orchestrator-synthesis

Executed: `bash scripts/dev-cycle.sh` on the worktree took 8.72 s wall and printed `Section 7c took 8 s.`. Override-log row 152 reads "Revisit if a real checkout exceeds ~10 s per snapshot", for `integrate/q076` on 2026-09-27 (`docs/reviews/override-log.md:152`).

**Evidence:** `FC3/digest.txt`, `FC3/digest-time.txt` (`timeout 300 bash scripts/dev-cycle.sh`, cwd worktree, exit 0, 08:09:42Z); `docs/reviews/override-log.md:152`; `FC3/p1/new-_workspace.out`

---

## Claim 24: build-loop.sh header: GATE_CODE covers "... under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:573-577`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's copy of the regex's paths.
**Legibility-target:** for-orchestrator-synthesis

The header lists the same paths as `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`).

**Evidence:** `scripts/build-loop.sh:570-580`; `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 25: Usage: `--git-exec-baseline` writes "when --check-answer's reading of Q-NNN is "keep Q-NNN" and the entry's heading is ..."; "One line, exit 0: ..."; exit 1 for "an argument that is not one Q-NNN"; it needs a default branch found by name

**Location:** `scripts/dev-cycle.sh:15`, `:91-95`, `:112-115`, `:147-148`, `:228-241`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stdout and the exit code on every `ges_baseline` branch, the lib-missing line and bad usage; "one line" refers to stdout (git's stderr is not counted), and the default-branch and not-a-repo exits go to stderr with exit 1, as the header says.
**Legibility-target:** for-orchestrator-synthesis

Every return path of `ges_baseline` (`scripts/lib/git-exec-state.sh:130-157`, read whole) prints exactly one line through `ges_refuse`, `ges_decline`, the `changed again:` echo or `baseline written:`, and returns that echo's status, 0. A subshell death prints only `ges_run`'s one line (`:159-161`). After `ges_run` the script runs `exit` with `ges_run`'s status, which is its last command's: `[[ "$rc" -eq 0 ]] || echo ...` gives 0. Bad usage:

```bash
# scripts/dev-cycle.sh:147-148
    --git-exec-baseline) CHECK="$1"; CHECK_ARGS=("${2:-}")
      [[ $# -eq 2 && "${2:-}" =~ ^Q-[0123456789]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }; break ;;
```

Tests 6 and 8 exercise each outcome: written, declined with the word, refused as open, as an answers-file reading, as a skip (`no such entry`) and as a non-7c heading, plus `changed again:` and the bad argument `'Q-001 x'` with exit 1. All pass.

**Evidence:** `scripts/dev-cycle.sh:91-95,145-148,228-241`; `scripts/lib/git-exec-state.sh:124-161`; `test/scripts/git-exec-state.bats:42,147-257`; `FC3/bats-ges.txt`

---

## Claim 26: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories, removed on exit or after section 7c). Section 7c reads the main checkout's whole working tree (cc-exit-scan.sh's snapshot)."

**Location:** `scripts/dev-cycle.sh:111`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a normal digest run; an interrupted run leaves `ges_run`'s temp dir (override-log C11), and the "whole working tree" is the scan's `_snap_find` over the checkout.
**Legibility-target:** for-orchestrator-synthesis

After a full digest run on the worktree, `git status --porcelain` printed nothing new. The section read `/workspace/.git` (the main checkout): its listing names `commondir /workspace/.git  /workspace/.git` and `root-repo /workspace  not a git dir`. `ges_snapshot` writes only `$1.raw`, `$1.why` and `$1.kept` under `ges_run`'s TMPDIR (`scripts/lib/git-exec-state.sh:64-68`), and `ges_run` removes that dir (`:160`).

**Evidence:** `scripts/lib/git-exec-state.sh:60-69,158-161`; `FC3/digest.txt`; `FC3/digest-time.txt`

---

## Claim 27: "Shown because the scan's walk of the checkout is most of a digest's time." / `Section 7c took N s.`

**Location:** `scripts/dev-cycle.sh:810-815`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the line measures (from before `ges_recorded` to after `ges_run`, whole seconds) and that it prints only when the lib loads; one run on this checkout.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/dev-cycle.sh:812-814
else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true
  # Shown because the scan's walk of the checkout is most of a digest's time.
  echo "Section 7c took $((SECONDS - ges_t)) s."; fi
```

The line sits in the `else` of `if ! ges_ok`, so a missing lib prints no timing. Executed: `Section 7c took 8 s.` in an 8.72 s digest.

**Evidence:** `scripts/dev-cycle.sh:810-815`; `FC3/digest.txt` line 354; `FC3/digest-time.txt`

---

## Claim 28: GATE_CODE comment: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh)"; the skill's PATHS line, the eleven-check paste and the GATE_CODE copy

**Location:** `scripts/lib/dev-cycle-read.sh:1056-1064`; `skills/dev-cycle/SKILL.md:301`, `:321`, `:326-327`, `:918`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex, the copies the tests hold, and the count of 1 + 1 + 8 + 1 = 11.
**Legibility-target:** for-orchestrator-synthesis

`ges_load` sources both files: `for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"; do`, then `source "$GES_SCAN"` (`scripts/lib/git-exec-state.sh:16-20`). The scan sources `cc-gitdir.sh` (`devcontainer-config/cc-exit-scan.sh:12`). The paste's count, "the `cd`, the tip, PATHS' eight and the installer", is 11, and it reads `case "$n" in 11)` (`SKILL.md:321,327`). The two build-loop-orchestrator tests that pin the PATHS line and the "all eleven checks" text pass.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1056-1064`; `skills/dev-cycle/SKILL.md:299-330,915-918`; `FC3/other-tests.txt` (`bats -f "image-lag paths are GATE_CODE|SKILL.md says where the release paste runs" test/scripts/build-loop-orchestrator.bats`, cwd worktree, exit 0)

---

## Claim 29: check_answer's contract: "A bare "keep ID", "drop ID" or "done ID" is an entry marked ANSWERED (row 22), and a line ends " from PATH:LINE" only when the entry is open (row 21; an open entry no file answers prints "open ID")"; rows 21 and 22 name t20; the legend line for t20; the ANSWER_HEADING caller list

**Location:** `scripts/lib/dev-cycle-read.sh:1330-1331`, `:1364-1371`, `:1393`
**Type:** Invariant / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every print site of `check_answer` (`:1422-1491`, read whole); does not establish that future rows keep the property (the comment asks that they change together).
**Legibility-target:** for-orchestrator-synthesis

The two non-skip print sites are:

```bash
# scripts/lib/dev-cycle-read.sh:1455, :1490-1491
    ANSWER_HEADING="$head"; echo "$hit $a"; return
  ANSWER_HEADING="$head"
  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi
```

`:1455` runs only when `hit == open`, so it prints `open ID`. At `:1491` the ` from` form needs `hit == open`. The bare form prints `hit`, which is `keep|drop|done` only when the awk saw `answered` (`!answered ? "open" : done ? result : "unrecognized"`, `:1227`), so it also prints `open ID` for an open entry with no file line. Every other `echo` is `skip`. The contract-table test passed. It checks that each legend prefix, `t20  git-exec-state.bats  the accept rule is a filter on --check-answer` included, starts exactly one `@test` title.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1222-1228,1321-1371,1393,1419-1492`; `FC3/contract.txt` (`bats -f "contract table names only tests" test/scripts/dev-cycle.bats`, cwd worktree, exit 0, 08:10:41Z)

---

## Claim 30: Lib header and snapshot comments: "standard worktrees dropped by the scan's tags, values and path parts with an @ hashed (GES_PERL: a URL can hold a token) ... The reads run nothing (H1); a failed read, or a death in the scan, is "NOT checked — WHY" (H2)"; "By physical path: run through a link to scripts/, a logical ../.. names a dir a session can write"; GES_PERL's "Values, URL-like key parts, W paths, link targets, any /-segment with an @ and missing remote paths become #hash"; "Fail closed: a comparison that did not complete never reads as "unchanged""; "RECORDED 1 ... makes a missing baseline a change"

**Location:** `scripts/lib/git-exec-state.sh:3-9`, `:12-13`, `:22-30`, `:84-90`, `:99-100`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cases tests 1–5 and 8–12 exercise; does not establish hashing of a key subsection made only of `[A-Za-z0-9._/-]` (`nm()` keeps it raw, so a token-shaped subsection with no `:`/`@` prints in clear), nor every hook/filter `git` could run (test 11 plants five hooks, fsmonitor and a filter).
**Legibility-target:** for-orchestrator-synthesis

```perl
# scripts/lib/git-exec-state.sh:34, :50-51
sub nm { $_[0] =~ m{\A[A-Za-z0-9._/-]+\z} ? $_[0] : hn($_[0]) } ...
      if (my ($s, $u, $v2) = $k =~ /\A([a-z0-9-]+)\.(.+)\.([a-z0-9-]+)\z/s) { $k = "$s." . nm($u) . ".$v2" } elsif ($k !~ /\A[a-z0-9-]+\.[a-z0-9-]+\z/) { $k = hn($k) }
      $f->[2] = "$k " . hn($v); }
```
(excerpt ends :51; the GES_PERL program continues to :58 — read)

The tests that exercise these comments all passed:

- Test 3: samples, loop worktrees and data-only keys are not changes.
- Test 4: `SECRET` never reaches output or baseline (userinfo, insteadOf key, made-local path, URL path).
- Test 8: a missing baseline after a recorded hash prints `changed: the baseline ... missing`.
- Test 10: a scan beside a link to `scripts/` is never sourced, and unparseable config, an unreadable dir, a missing scan or a scan death prints NOT checked.
- Test 11: the planted hooks, fsmonitor and filter leave no marker.
- Test 12: a failing comparison is NOT checked, never "unchanged".

**Evidence:** `scripts/lib/git-exec-state.sh:1-110`; `test/scripts/git-exec-state.bats:61-146,230-317`; `FC3/bats-ges.txt`

---

## Claim 31: "for every entry text and history, if ges_baseline writes the baseline, then check_answer on the same commit printed "keep ID" for that entry (git-exec-state.bats runs both over one corpus)"

**Location:** `scripts/lib/git-exec-state.sh:113-116`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the in-process call (the only write follows `"keep $1"` matched whole) across the 116-case corpus plus nine extra probe cases; does not cover a separate `--check-answer` process run after main moves (the call inside `ges_baseline` is the one the property names).
**Legibility-target:** for-orchestrator-synthesis

Statically, the write at `:155` is reachable only through the `"keep $1") ;;` arm at `:135`, because every other arm returns. The heading and hash checks after it can only refuse (`:148-153`). Executed three ways:

- The corpus passes: 116 cases, 64 writes, each with `--check-answer` printing `keep Q-001`.
- A probe file reuses the test's helpers with nine extra cases. Its `both` is relaxed to the one-way property: the two-way form fails on a heading narrowing, which is allowed. Cases: a CRLF questions file, a tab after the heading, two answers files that agree on an open entry, a recorded file close whose file never existed, no `Opened:` date, `**Answer:** keep — fine`, trailing blanks after `ANSWERED`, a side branch that reads `[2]` while main reads `[1]`, and an answers-file line `Q-001: 1.`. No write happened without `keep Q-001` (6 writes, 3 refusals).
- A widening mutation (`"keep $1"|"unrecognized $1") ;;`) fails the differential test at its first case: `seen, then: 1. **Answer:** [2]: written, but --check-answer: unrecognized Q-001`.

**Evidence:** `scripts/lib/git-exec-state.sh:130-157`; `test/scripts/git-exec-state.bats:45-60,147-218`; `FC3/prop.txt`, `FC3/prop-time.txt` (`timeout 600 bats test/scripts/prop.bats`, cwd `FC3/m-prop`, exit 0); `FC3/mut-widen-unrecognized.diff`, `FC3/mut-widen-unrecognized.txt`, `FC3/mut-widen-summary.txt` (`FC3/mut.sh widen-unrecognized ...`, cwd `FC3`, bats exit 1); `FC3/counts.txt`

---

## Claim 32: "It is the pattern of build-loop.sh's approval() without its answers-file acceptance: check_answer's printed line is compared whole here, so "keep ID from PATH:LINE" ... refuses until the cycle closes the entry; a bare "keep ID" is an entry marked ANSWERED (check_answer's contract says so)"; "This lib reads no line of the questions files or the answers files"; "answer_word (the reader lib) is the one classifier of an answers file's " from PATH:LINE" suffix"; "text after the option is not read, and "seen" or prose is unrecognized, which declines"

**Location:** `scripts/lib/git-exec-state.sh:116-122`, `:140`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lib's own reads: it reads cycle records in `ges_recorded`, and git and config files through the scan, but no questions or answers file; the corpus covers "text after the option" in the shapes tested.
**Legibility-target:** for-orchestrator-synthesis

A grep of the lib for `questions`, `human-author` and `answers-` finds only comment text (paraphrased — no quote available because this is an absence claim over the whole 161-line file). The only file read outside the scan is `docs/working/cycles/cycle-*.md` (`:112`). Text after the option: corpus cases `'Q-001: [1], but revert it'` and `'Q-001: keep, but revert it'` both write. `seen` cases are `d`. Contract: Claim 29. `approval()`: Claim 14.

**Evidence:** `scripts/lib/git-exec-state.sh:1-161`; `test/scripts/git-exec-state.bats:155-163`; `FC3/counts.txt`

---

## Claim 33: "The messages below state what was read, never what the cycle does next: that is the skill's 7c lines."

**Location:** `scripts/lib/git-exec-state.sh:122-123` (repeated in `docs/working/research-2026-12-07-git-exec-state-c2.md:288`, "The messages state what was read and never what the cycle does next", and in rubric row A16's Author note, "the messages no longer say what the cycle does next")
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every message `ges_baseline` and its helpers print; does not judge whether the instruction in the message is harmful (it agrees with the skill).
**Legibility-target:** for-author

One message tells the cycle what to do next:

```bash
# scripts/lib/git-exec-state.sh:153
  [[ "${h:0:16}" == "$w" ]] || { echo "changed again: the state now hashes to $h, not the $w in $1's heading; file a new entry"; return; }
```

"file a new entry" is an instruction to the cycle, which is what the comment says the messages never give. The skill gives the same instruction ("`changed again:` ... file a new entry under the heading the section now prints", `skills/dev-cycle/SKILL.md:447`), so behaviour and skill agree. This is comment and doc only. The code prints a next step that the lib's contract comment, the unit doc and rubric row A16's note say it does not. Two precise versions would work: drop "; file a new entry" from the message, or narrow the comment to "the declined and refuse lines state what was read".

**Evidence:** `scripts/lib/git-exec-state.sh:122-157`; `docs/working/research-2026-12-07-git-exec-state-c2.md:288`; `skills/dev-cycle/SKILL.md:447`; rubric row A16

---

## Claim 34: ges_baseline header: "one line, exit 0. "baseline written: HASH"; "declined: ID's answer ... reads WORD to --check-answer ..." (answered, and not keep: WORD is check_answer's drop, done or unrecognized, which the skill routes on); "changed again: ..." (the heading pins another state); "refuse baseline: ..." (an entry still open, an answers file's reading of one included; a skip, in check_answer's words; a line in no known shape; a heading that is not 7c's; a fault)"; "both return 0, so non-zero is a death (set -u): NOT checked"

**Location:** `scripts/lib/git-exec-state.sh:126-129`, `:158`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each case arm and `ges_section`'s and `ges_baseline`'s return paths (both read whole); a write failure of `echo` itself (closed stdout) is not considered.
**Legibility-target:** for-orchestrator-synthesis

The arms at `:134-147` map one to one onto the header's list. `ges_section` ends every path in `return 0` or `ges_tail` (whose last command is `[[ -z "$2" ]] || echo ...`, status 0). `ges_baseline` ends each path with an echo. Test 10's last case renames a local in the scan so that it dies under `set -u`, and the digest prints `NOT checked** — the check stopped before it finished`.

**Evidence:** `scripts/lib/git-exec-state.sh:83-161`; `test/scripts/git-exec-state.bats:289-294`; `FC3/bats-ges.txt`

---

## Claim 35: Decline and refusal text: "not keep ([1] or keep alone accepts; seen or prose picks no option)"; "picks no option ([1] or keep alone accepts)"

**Location:** `scripts/lib/git-exec-state.sh:137`, `:145`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what reads `keep` to `check_answer` in the corpus; the text is runtime output the cycle relays to the owner.
**Legibility-target:** for-author

"[1] or keep alone" reads as the complete list of accepting answers. The corpus shows other written answers that accept: `'Q-001: 1'`, `'- Q-001: Keep.'` and `'**Answer:** [1]'` (`test/scripts/git-exec-state.bats:159`, all `w`). `[1]` or `keep` followed by more text also accepts (`'Q-001: [1], but revert it'`, `:163`, writes). The option rule accepts `[1]`, `1` or `keep` as the leading token (`scripts/lib/dev-cycle-read.sh:1171-1179`). The message is directionally right: `[1]` and `keep` are the two answers the skill tells the owner to give. But "alone" is wrong both ways. Bare `1` also accepts, and text after the token does not stop acceptance. A precise version: "([1] or keep accepts; seen or prose picks no option)". This is behavioural output text, not contract code (no test or routing keys on the parenthetical).

**Evidence:** `scripts/lib/git-exec-state.sh:136-145`; `scripts/lib/dev-cycle-read.sh:1168-1182`; `test/scripts/git-exec-state.bats:159-163`; `FC3/counts.txt`

---

## Claim 36: Skill section 7c: "on "changed" or "no baseline" it prints an `Entry heading:` line, `Q-NNN · git-exec-state-` and the hash's first 16 digits"; "ANSWERED on main: run `dev-cycle.sh --git-exec-baseline Q-NNN` ... (one answer line, exit 0)"; "file one `you: judgment` entry ... with two options: `[1] accept` ... and `[2] not accepted`"

**Location:** `skills/dev-cycle/SKILL.md:446`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed heading, the mode's output and that such an entry passes `questions.sh check`; does not cover the skill's `git config --show-origin --list` advice on a host.
**Legibility-target:** for-orchestrator-synthesis

`ges_tail` prints `Entry heading: Q-NNN · $GES_SLUG${1:0:16}` when ENTRY is set (`scripts/lib/git-exec-state.sh:83`). ENTRY is `1` on first run (`:96`) and `e=1` on change (`:104`). Executed: the worktree's digest printed `Entry heading: Q-NNN · git-exec-state-c51499c51ba08f0e`. A scratch repo initialised by `scripts/questions.sh init`, with a `you: judgment` entry under that heading shape and a four-column options table for `[1] accept` and `[2] not accepted`, passed `index` and `check` (`✓ questions: structure valid, indexes current`).

**Evidence:** `scripts/lib/git-exec-state.sh:81-110`; `FC3/digest.txt` line 353; `FC3/qcheck/entry.md`, `FC3/qcheck/check.txt` (`timeout 60 bash WT/scripts/questions.sh check`, cwd `FC3/qcheck/r`, exit 0)

---

## Claim 37: Skill: "it writes only when `--check-answer` prints `keep Q-NNN` for the entry (marked ANSWERED, its answer reading `keep` by step 7's option rule) and its heading names the current hash"; "`--check-answer` prints the same `keep Q-NNN from PATH:LINE` whatever follows the option"; "close the entry in WT as step 7 writes a file close (...), under the same image guard, and land it with `--file-answered`; the baseline mode reads only a closed entry, so it runs at the next iteration"; "A `declined:` line carries `--check-answer`'s word after "reads" (the mode's usage line)"; "`done`, or `unrecognized`: an entry closed on `seen`, on prose or with no answer line"; "as step 7 treats a skip"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cross-reference at HEAD; the one-line "sentence about 7c in step 9" the brief names does not exist: step 9's change on this branch (`:1268-1269`) is the UTC-date rider, Claim 39.
**Legibility-target:** for-orchestrator-synthesis

Each cross-reference resolves at HEAD:

- Step 7's option rule is at `SKILL.md:993-995` ("reads `keep`; likewise 2 or `drop`, 3 or `done`; anything else, `unrecognized`").
- Step 7's file close: "its `Status` OPEN to ANSWERED and, under its `**Needs:**` line, `Q-NNN: [N] (from PATH:LINE)` ... step 9 lands it with `--file-answered`" (`:1008-1011`).
- The image guard: "`grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh`" (`:1014`).
- Step 7's skip routing: "A `skip`: the record and the final message" (`:1026-1027`).
- The usage line declares WORD (Claim 25).

`whatever follows the option`: the option rule reads the leading token only (`dev-cycle-read.sh:1171-1179`), and test 6's case "an open entry a file answers" plus the security note confirm it. "an entry closed ... with no answer line": the corpus case "marked ANSWERED with no answer line" is `d` with `unrecognized` (`git-exec-state.bats:164`).

**Evidence:** `skills/dev-cycle/SKILL.md:447,993-1027`; `scripts/lib/dev-cycle-read.sh:1168-1182,1227`; `test/scripts/git-exec-state.bats:164,207-214`; `FC3/bats-ges.txt`

---

## Claim 38: Nothing in the repo still tells the cycle to file a 7c entry as `you: fyi`, or tells the owner that `seen` accepts

**Location:** `skills/dev-cycle/SKILL.md:446-447` (and repo-wide)
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers live instructions (skills, scripts, workflows, guides, global instructions, the two live research docs); history kept as history (the unit doc's section 8, marked replaced at `:169`; the closed 2026-12-09 brief; the questions archive) is not counted.
**Legibility-target:** for-orchestrator-synthesis

`rg` for `git.exec|7c` within 120 characters of `fyi|seen`, excluding `docs/reviews/` and `archive/`, hits only five places: the test fixture `Q-001: seen` (a decline case), the closed brief, the roadmap's Dropped line, and two questions-archive entries (paraphrased — no quote available because the claim is an absence over a repo-wide search). The unit doc's `:210-211` (fyi, `seen` in session) sit in section 8, which `:169` marks "Replaced by section 9". `:133` names the judgment entry.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:133,169,209-211`; `skills/dev-cycle/SKILL.md:446-447`

---

## Claim 39: Step 9: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1268-1269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the skill's own naming rules; does not run an iteration across midnight.
**Legibility-target:** for-orchestrator-synthesis

The record is "dated as the digest dates (`date +%F`, local time; the branch name's DATE-HHMM is UTC)" (`SKILL.md:1262-1263`). The worktree's branch is named with "(UTC time ...)" (`:417`). West of UTC, an evening iteration has a UTC date one day ahead of the file's local date, so the file holds iterations past UTC midnight. East of UTC, the reverse happens. This sentence came in with `a51fee8b` (`git log -S` finds it there only).

**Evidence:** `skills/dev-cycle/SKILL.md:415-417,1262-1269`

---

## Claim 40: Test title "prints all eight sections in a repo with no docs"

**Location:** `test/scripts/dev-cycle.bats:40`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the title against the heading list it asserts; the title predates this branch, which extended the list without retitling.
**Legibility-target:** for-author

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

## Claim 41: Differential test title and comment: "over one corpus of entries and histories it writes exactly when that prints keep"; "The rule writes the baseline if and only if --check-answer prints "keep Q-001" (the accept rule's property is the "only if")"; decline cases pin the word

**Location:** `test/scripts/git-exec-state.bats:45-60`, `:147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the corpus, where every case's heading pins the current hash; the "if" direction is a property of the corpus, not of the rule (a heading that is not 7c's prints `keep` and refuses, which the one-way property allows), and `-` cases pin only the two-way property, not the outcome word.
**Legibility-target:** for-orchestrator-synthesis

`both` asserts both directions: on a write, `--check-answer` printed `keep` (`:54`); with no write, it did not (`:56`). `d` pins the word through `${ca% Q-001}` (`:58`). Passed with 116 cases. The widening mutant fails it (Claim 31). The probe's tab-after-heading case shows the two-way form fails on a legitimate narrowing outside the corpus, so the iff holds for this corpus only.

**Evidence:** `test/scripts/git-exec-state.bats:45-60,147-218`; `FC3/prop.txt` (first run with the two-way `both`: tab case `--check-answer: keep Q-001, but the rule: refuse baseline: ... heading must read`); `FC3/bats-ges.txt`

---

## Claim 42: Tie test "the scan and each file it sources are loaded by ges_load, staged by install.sh and GATE_CODE" fails when any one of the three lists drops a file, the scan itself included

**Location:** `test/scripts/git-exec-state.bats:258-272`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers six single-file removals; does not cover a newly sourced file written in a line shape the test's `sed` does not match (it takes `source` or `.`, then a quoted path ending in `NAME.sh"`).
**Legibility-target:** for-orchestrator-synthesis

On scratch copies, each mutant fails test 9 with its own message:

- The scan dropped from `ges_load`'s loop: "ges_load does not check cc-exit-scan.sh".
- `cc-gitdir.sh` dropped from the loop: "ges_load does not check cc-gitdir.sh".
- Either file dropped from `install.sh`'s `extract_commit`: "install.sh does not stage ...".
- Either alternative dropped from GATE_CODE: "GATE_CODE does not match ...".

All six give `bats exit 1; 1 not ok`.

**Evidence:** `test/scripts/git-exec-state.bats:258-272`; `FC3/mut-tie-{loop-scan,loop-gitdir,install-scan,install-gitdir,gate-scan,gate-gitdir}.{diff,txt}` (`FC3/mut.sh NAME 'the scan and each file it sources' EXPR FILE`, cwd `FC3`, 08:05:52Z–08:05:53Z)

---

## Claim 43: The other test titles of `test/scripts/git-exec-state.bats`, the network rule and the skip rule

**Location:** `test/scripts/git-exec-state.bats:61`, `:76`, `:118`, `:130`, `:141`, `:219`, `:230`, `:273`, `:296`, `:309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each title against its assertions and one full run; the one `skip` is on uid 0, not on a repo file's presence; the network lint is triage (`scripts/confine-tests.sh` is ground truth and was not run).
**Legibility-target:** for-orchestrator-synthesis

All twelve tests pass (`1..12`, `ok 1`–`ok 12`, exit 0, 71 s). Each title's clauses have matching assertions, for example test 8's "another heading refuses, another hash is changed again ... writes only its own file" at `:238-256`. The only `skip` is `[ "$(id -u)" -ne 0 ] || skip "root reads any directory"` (`:282`). `scripts/hermeticity-lint --root .` ends `hermeticity-lint: 141 test file(s) checked, no unstubbed network spawns.` and exits 0.

**Evidence:** `test/scripts/git-exec-state.bats:1-317`; `FC3/bats-ges.txt`, `FC3/bats-start.txt`; `FC3/lint.txt`, `FC3/lint-time.txt` (`timeout 300 scripts/hermeticity-lint --root .`, cwd worktree, exit 0)

---

## Claim 44: Commit `Size:` lines: 6c96f1b8 "652 code lines against main (752 at a51fee8b)"; f9b1bac7, c74f03ff, ea6f9de2 "652"; b1c37eac "683"; 84d52584 "699"

**Location:** commit messages `6c96f1b8`, `f9b1bac7`, `c74f03ff`, `ea6f9de2`, `b1c37eac`, `84d52584`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git diff --numstat refs/heads/main...COMMIT -- . ':!docs'`, added plus removed, against today's `refs/heads/main`.
**Legibility-target:** for-orchestrator-synthesis

Sums: a51fee8b 752, 6c96f1b8 652, f9b1bac7 652, c74f03ff 652, ea6f9de2 652, b1c37eac 683, 84d52584 699, HEAD 699. Every figure matches.

**Evidence:** numstat loop (cwd worktree, exit 0, about 08:06Z; output in this run's transcript)

---

## Claim 45: a51fee8b: "git checkout 6df3f0f4 -- PATHS, 97 paths ... For the three paths the default branch changed since the branch point 4d7dacc0 ... the branch's own diff ... was applied instead"; "That branch's brief file is not among the paths"; "Host-tool-tested: no — ... cc-exit-scan.sh is carried over unchanged from 6df3f0f4"; the `Live-verified:` trailer

**Location:** commit message `a51fee8b`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers path counts, the unchanged scan and the trailers' presence on the one commit touching `devcontainer-config/`; the trailers say no host check ran, which this sandbox cannot supply.
**Legibility-target:** for-orchestrator-synthesis

`git merge-base 6df3f0f4 a51fee8b~1` is `4d7dacc0`. `git diff --name-only 4d7dacc0...6df3f0f4` lists 100 paths, none a brief. That is 97 checked out plus the three applied. `a51fee8b` changes 100 paths. `git diff 6df3f0f4 HEAD -- devcontainer-config/cc-exit-scan.sh` is empty. `git log refs/heads/main..HEAD -- devcontainer-config/` names only `a51fee8b`, which carries both trailers.

**Evidence:** `FC3/log.txt` (commit bodies); git commands run in the worktree, in this run's transcript

---

## Claim 46: 6c96f1b8: "check_answer itself is unchanged"; "A mutation that let "unrecognized" through failed the differential test"

**Location:** commit message `6c96f1b8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers non-comment lines of `dev-cycle-read.sh` in that commit, and the same mutation rerun at HEAD.
**Legibility-target:** for-orchestrator-synthesis

`git diff 6c96f1b8~1 6c96f1b8 -- scripts/lib/dev-cycle-read.sh`, filtered to `+`/`-` lines that are not `#` comments, is empty. The mutation fails at HEAD (Claim 31).

**Evidence:** `FC3/mut-widen-unrecognized.txt`

---

## Claim 47: 4241b8c4: "These fail on the carried lib; the next commit rewrites it."

**Location:** commit message `4241b8c4`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two tests that commit changed, run at 4241b8c4.
**Legibility-target:** for-orchestrator-synthesis

`git archive 4241b8c4` into scratch, then `bats -f 'the accept rule is a filter|baseline mode'`. Both fail, the second with `x: baseline written: ...` (the carried lib wrote under a non-7c heading).

**Evidence:** `FC3/c424.txt` (cwd `FC3/c424`, exit 1)

---

## Claim 48: 84d52584: "the tie test reads ges_load's loop line (it passed with the scan dropped from the loop; two mutants now fail), and the corpus counts its cases and refuses past 150"; b1c37eac's and 7397ff0e's bodies

**Location:** commit messages `84d52584`, `b1c37eac`, `7397ff0e`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement at its own commit's content as it survives at HEAD; b1c37eac's refusal wordings ("an option says the cycle closes the entry first") were true at b1c37eac and replaced by 84d52584, which its message says.
**Legibility-target:** for-orchestrator-synthesis

The tie-test mutants fail (Claim 42). The 150 refusal exists (Claim 11a). b1c37eac's "The digest prints the section's elapsed seconds" matches `scripts/dev-cycle.sh:814`. 7397ff0e's "The 2026-12-09 doc gets a superseded line" is Claim 19.

**Evidence:** `FC3/log.txt`; `FC3/mut-tie-*.txt`; `test/scripts/git-exec-state.bats:215-217`

---

## Claim 49: Rubric row C17 and research doc: "the handoff marker states the change against Q-434 and asks the cycle to offer "merge with the fyi route""

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:108` (row C17); `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the "going back is one word and one sentence" statement against the skill; the marker itself does not exist yet (it is written at handoff), so its content is not checked here.
**Legibility-target:** for-orchestrator-synthesis

The route lives in one place in the skill: "file one `you: judgment` entry ... with two options" (`skills/dev-cycle/SKILL.md:446`). The rule does not read the route (`ges_baseline` reads only `check_answer`'s line and `ANSWER_HEADING`, `scripts/lib/git-exec-state.sh:133-149`).

**Evidence:** `skills/dev-cycle/SKILL.md:446`; `scripts/lib/git-exec-state.sh:130-157`

---

## Claims Requiring Attention

### Incorrect
- **Claim 18** (`docs/working/research-2026-12-07-git-exec-state-c2.md:322`): "Measured in the review section of research-2026-12-15" points at an empty placeholder (`research-2026-12-15...:119-121`). The 752 figure is right. Point at the commits' `Size:` lines or fill the section. Doc only.
- **Claim 33** (`scripts/lib/git-exec-state.sh:122-123`, also the unit doc `:288` and rubric A16's note): "never what the cycle does next" is contradicted by `changed again: ...; file a new entry` (`git-exec-state.sh:153`). Drop the clause from the message, or narrow the comment. Comment and doc only; the message's behaviour matches the skill.

### Stale
- **Claim 6** (rubric row A3, `code-review-rubric-...:64`): the note quotes refusal wordings that 84d52584 replaced (`git-exec-state.sh:144-145`). Review record only.
- **Claim 7** (rubric row A8, `:69`): "with a comment giving the per-repository cost". The comment at `scripts/dev-cycle.sh:813` has none (C19 removed it). Review record only.
- **Claim 8** (rubric row A11, `:72`): the note quotes the decline wording that A16 replaced. Review record only.
- **Claim 40** (`test/scripts/dev-cycle.bats:40`): the title says "eight sections" and the test asserts ten headings, 7c added by this branch. Test-title contract, doc-level.

### Mostly Accurate
- **Claim 1** (`devcontainer-config/cc-exit-scan.sh:192-193`, code at `:1049-1055`): "Off, the records and the walk are as before". The records are identical (executed), but the untagged walk now reads each embedded `.git` target first, so an oversized one is reported "too large to read" instead of "too large to hash". Behavioural, in the launcher's exit-scan message; it fails closed either way.
- **Claim 21** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:24`): cites `scripts/dev-cycle.sh:91-92`; the outcome lines are at `:93-94`. Doc only.
- **Claim 35** (`scripts/lib/git-exec-state.sh:137,145`): "[1] or keep alone accepts" omits bare `1` (and label forms) and "alone" is wrong about trailing text, which still accepts. Behavioural output text relayed to the owner; nothing routes on it.

### Unverifiable
- **Claim 11b** (`docs/reviews/override-log.md:1140`): "47 to 52 s of its file's about 90 s" is a load-dependent measurement; this run measured about 31 s of 71 s.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r3.md, structured per the code-fact-check skill, with a verdict on every checkable claim the branch adds or changes.
- Answered: yes — 50 verdicts over the brief's eleven areas, with the high-weight claims executed.
- Out of scope: the rest of `cc-exit-scan.sh`'s comments that predate the branch; `docs/reviews/` reports other than the eight override-log rows and the rubric's Status and Author-note cells; host-only checks (image staging on a released container, `git config --show-origin --list` on the host), which the sandbox cannot run.
- Escalate: Claim 33 (the lib comment, unit doc and A16 note say the messages never state a next step; `changed again:` does); Claim 1 (an untagged exit-scan message changed, contrary to "Off ... as before"); Claim 18 (the size pointer leads to an empty Review section).
- Questions I would have asked: the brief names "one sentence in step 9" about 7c; step 9's only change on this branch is the UTC-date rider (Claim 39). Was another sentence expected?
- Decisions I made: execution logs live in the scratch directory, not `docs/reviews/execution-logs/`, because the brief allowed one file in the worktree. The rubric's Fixed rows are grouped into one claim (Claim 5), with the three whose notes no longer match HEAD split out (Claims 6–8). The property probe relaxed `both` to the one-way property, because a heading narrowing fails the two-way form.
