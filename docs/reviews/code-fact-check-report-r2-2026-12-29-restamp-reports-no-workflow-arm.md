# Code Fact-Check Report

Commit: 99f7ce09

**Repository:** /workspace/.worktrees/wt-2026-12-29-restamp-reports-no-workflow-arm
**Scope:** full branch, `git diff main...HEAD` (merge base b6ca485b; commits 72047e93 and 99f7ce09), plus the unchanged code the claims rest on
**Checked:** 2026-12-29
**Total claims checked:** 22
**Summary:** 18 verified, 2 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Conventions used below:
- `DOC` is `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md`.
- `FC2` is `/tmp/claude-1000/s/155250316234/scratchpad/2026-12-29-restamp-reports-no-workflow-arm/fc2`.
- Every executed command started with `cd /workspace/.worktrees/wt-2026-12-29-restamp-reports-no-workflow-arm`, which is the working directory for each. The suites themselves ran inside clones under `FC2/suites/`.
- Hallucination log: read. It has several "test tally from a combined count" entries. This branch's tallies were compared with them and re-derived (Claims 14 and 15); none matches.
- `git status --short` printed nothing at the end, so the worktree is unchanged. No process of mine is left running.

Execution runs, cited by letter:

| Run | Command | Exit | Started (-08:00) | Output |
|---|---|---|---|---|
| A | `timeout 110 bash $FC2/hashes.bash` | 0 | 2026-12-29T14:01:32 | `FC2/hashes.log` |
| B | `timeout 580 bash $FC2/probe.bash` | 0 | 2026-12-29T14:01:56 | `FC2/probe.log`, records in `FC2/probe/{old,new,ctl}` |
| C | `timeout 900 bash $FC2/suites.bash before b6ca485b` | 0 | 2026-12-29T14:02:56 | `FC2/suites-before.log`, `FC2/suites/before.{main,rest}.log` |
| D | `timeout 900 bash $FC2/suites.bash after 99f7ce09` | 0 | 2026-12-29T14:04:10 | `FC2/suites-after.log`, `FC2/suites/after.{main,rest}.log` |
| E | `scripts/confine-tests.sh --probe`; `timeout 100 scripts/hermeticity-lint --root .`; `git diff --numstat b6ca485b 72047e93` | 3; 0; 0 | 2026-12-29T14:06:25 | `FC2/gates.log` |

---

## Claim 1: "Third re-stamp of these stamps · follows the 2026-11-20 one (81 stamps, 88c695fd) and the 2026-11-25 one (5 stamps, fb75ff9e)"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:5`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the dates, merge ids and stamp counts of the two earlier re-stamps; does not establish that any single stamp was re-stamped three times.

The dates, ids and counts are right (paraphrased — no quote available because the evidence is git history):
- 88c695fd is a merge of 2026-11-20. Its data commit 00d51833 changes 81 stamps.
- fb75ff9e is a merge of 2026-11-25. Its data commit 822308de changes 5 stamps.

"Of these stamps" is loose. The earlier two touched 86 stamps, five of them divergent-design's, which this branch leaves alone. No one of the 174 is on its third re-stamp. Precise version: "Third re-stamp of the report stamps".

**Evidence:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:5`, commits 88c695fd, 00d51833, fb75ff9e, 822308de
**Legibility-target:** for-author

---

## Claim 2: "the review is in `docs/reviews/code-review-rubric-2026-12-29-restamp-reports-no-workflow-arm.md`"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:6`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the file exists at 99f7ce09 (it does not); does not establish whether it will exist when the branch lands.

No file with that name is in `docs/reviews/` at HEAD (paraphrased — no quote available because the claim covers absence of a file). This review pass feeds that rubric, so it is a forward reference. It becomes true only if the rubric is committed before landing.

**Evidence:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:6`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "`report_stamp` … writes a `format 2` line, then `skill`, `runner`, `fixture` and `harness` hash lines. `check_report_stamp` fails on a changed format, skill, runner or fixture line and only warns on a changed harness line."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five stamp lines and the fail/warn split; does not list every failure (a missing stamp also fails, which the doc does not mention).

`report_stamp` prints the format line and then the four hash lines (`test/skills/runner-contract.bash:232-236`). The harness branch of the check has no `return 1`:

```bash
# test/skills/runner-contract.bash:275-281
  if [ -n "$changed" ]; then
    echo "Stale report for $skill/$fixture: changed since generation: $changed. Regenerate: $regen"
    return 1
  fi
  if [ "$(grep '^harness ' <<< "$now")" != "$(grep '^harness ' <<< "$old")" ]; then
    _stamp_warn "$skill/$fixture: the shared harness (generate-reports.bash, transcript.jq, runner settings) changed since generation; not a failure. ..."
  fi
```
(message shortened at `...`; excerpt ends :281; enclosing check_report_stamp() continues to :282 — read)

The missing-stamp failure is `if [ ! -f "$stamp" ]; then` … `return 1` (`test/skills/runner-contract.bash:261-264`). In run C, 643 warnings printed while every test passed, which confirms "only warns".

**Evidence:** `test/skills/runner-contract.bash:230-282`, `FC2/suites-before.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "`_stamp_harness_hash` … hashes `generate-reports.bash` and `transcript.jq` with comment and blank lines dropped, plus the runner settings … It is one hash for the whole harness, so one code-line edit makes every stamp warn."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what is hashed and that the hash does not vary by skill; does not extend to code lines of `runner-contract.bash` outside the runner settings, which are not hashed.

```bash
# test/skills/runner-contract.bash:192-198
    for f in "$1/generate-reports.bash" "$1/transcript.jq"; do
      printf '== %s\n' "${f##*/}"
      if [ -f "$f" ]; then grep -vE '^[[:space:]]*(#|$)' "$f" || true; else echo absent; fi
    done
    declare -p RUNNER_ALLOWED_TOOLS 2>/dev/null || true
    declare -f reset_runner_settings check_runner_settings 2>/dev/null || true
  } | _stamp_sha256
```
(excerpt ends :198; enclosing _stamp_harness_hash() continues to :199 — read)

The only argument is the test directory, so one value serves every skill.

**Evidence:** `test/skills/runner-contract.bash:189-199`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "The check runs once per test that loads a report (`load_eval_report` in `test/skills/eval-helpers.bash`, the format suites' loader in `test/skills/helpers.bash`), so one old stamp can print many lines."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:14`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two call sites of `check_report_stamp` that read committed stamps; does not cover the format loader's early return when `REPORT_PATH` is already set, where no check runs.

Both loaders hold the same call: `check_report_stamp "$sk" "$skill" "$fixture" || return 1` (`test/skills/eval-helpers.bash:69`, `test/skills/helpers.bash:51`). The other callers are `eval-helpers-freshness.bats` and `test/generate-reports.bats`, which use temp-directory stamps (paraphrased — no quote available because it covers a repo-wide grep). In run C, 174 old stamps printed 643 lines.

**Evidence:** `test/skills/eval-helpers.bash:52-82`, `test/skills/helpers.bash:30-57`, `FC2/suites-before.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "the case \"a changed harness warns but does not fail; a comment-only edit is silent\" in `test/skills/eval-helpers-freshness.bats` tests the warning and must stay green"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case's existence, content and pass at HEAD; does not establish that anything tests the warning on the committed stamps.

The case adds a comment and expects no `WARNING`. It then appends a code line and expects exit 0 with the warning:

```bash
  printf 'FLAGS=(--b)\n' >> "$SK/generate-reports.bash"
  run check_report_stamp "$SK" demo tc-1-idor.ts 3>&-
  [ "$status" -eq 0 ]
  [[ "$output" == "WARNING: demo/tc-1-idor.ts: the shared harness"*"not a failure"*"then commit test/skills/demo/output/" ]]
```
(from the case "stamp: a changed harness warns but does not fail; a comment-only edit is silent" in `test/skills/eval-helpers-freshness.bats`; the excerpt is the middle of the case, and the rest — the comment-edit half before it, the skill-edit half after it — was read)

The suite passed in runs C and D. The branch changes no file but stamps and the doc, so the warning can still fire.

**Evidence:** `test/skills/eval-helpers-freshness.bats`, `FC2/suites/after.main.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: the table of ten harness hashes, and "`2c1d5c13…` is the harness from the web-tools grant (8abd0b51, merged to main in 6c0563b5) up to the parent of 0f0912f1"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:31-43`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all ten table rows and that 1bc81a33… is what `_stamp_harness_hash` gives for the tree at 99f7ce09; does not cover other bash versions, whose `declare -f` output could differ.

My own script sourced each commit's `runner-contract.bash` and hashed that commit's files. Every row matches the doc, including `HEAD` and the live tree at `1bc81a33e3018b63e98f0b521c10dbde6c899ea46c67a72167a65f0af1e70ea0`. The grant is an ancestor of 6c0563b5, and `8abd0b51^` gives a different hash, `e1fffa7c…` (paraphrased — no quote available because these are command results, in the log).

**Evidence:** `test/skills/runner-contract.bash:189-199`, `FC2/hashes.log` (run A)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "The commits after 846eee77 that touch the three files are exactly three, plus merges", with an empty `git diff --stat 846eee77 0f0912f1^`

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:43-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the range 846eee77..HEAD on the three harness files; does not cover merge commits individually beyond the hashes in Claim 7.

I re-ran both commands. The log prints 3147a00a9, a4d677a8d and 0f0912f1e and nothing else. The stat prints nothing. (paraphrased — no quote available because these are git history results) The output was not captured to a file; both are read-only git queries that give the same answer for fixed commits.

Provenance: `git log --full-history --no-merges --format='%h %ad %s' --date=iso 846eee77..HEAD -- <three files>` and `git diff --stat 846eee77 0f0912f1^ -- <three files>`, both exit 0, about 2026-12-29T14:00 -08:00. The hash table in `FC2/hashes.log` agrees: 846eee77 and 0f0912f1^ give the same value.

**Evidence:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:43-52`, `FC2/hashes.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "`transcript.jq` does not change. In `runner-contract.bash` only comments and one line of `skill_has_reports` change, and neither is hashed. So the whole hashed difference is in `generate-reports.bash`", with the seven-row table

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:54-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers completeness of the table and each row's effect with `REPORT_ARM` unset; does not cover `REPORT_ARM` exported by the caller, where the variable also reaches `claude`'s environment.

I read the full diff and both whole files. Every non-comment hunk maps to a table row and none is missing. `transcript.jq` and the printed runner settings are byte-identical between 0f0912f1^ and HEAD (run A). The one code line in `runner-contract.bash` is `[[ "$f" == *.no-workflow.report.md ]] && continue` (`test/skills/runner-contract.bash:147`).

The rows that matter, with `REPORT_ARM` unset:
- `skill) ARM_SUFFIX="" ;;` (`test/skills/generate-reports.bash:138`), used in `local out_stem="$OUTPUT_DIR/${fixture_name}${ARM_SUFFIX}"` (`:219`), so the four paths are the old ones.
- `[ "$REPORT_ARM" = skill ] || stamp+=$'\n'"arm $REPORT_ARM"` (`:239`) appends nothing.
- `claude_args+=(--system-prompt-file "$SKILL_FILE")` (`:272`) sits between `-p` and `--strict-mcp-config`, the old position.
- `if [ "$REPORT_ARM" = skill ] && declare -F fixture_base >/dev/null; then` (`:309`) still runs `fixture_base`.

No fixture name ends in `.no-workflow`. The script assigns `REPORT_ARM` without `export`, so an unset variable stays out of `claude`'s environment. `claude_args` is never empty, and the handling of the empty `model_args` array under `set -u` is the same in both versions. (paraphrased — no quote available because each covers absence of something)

**Evidence:** `test/skills/generate-reports.bash:127-449`, `test/skills/runner-contract.bash:144-151`, `FC2/hashes.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "P2: the default arm's command, standard input, readable files and report content are unchanged: holds", with "calls 179, reports 179, stamps 179, transcripts 14, failed 0" for both versions

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:66-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 179 fixtures of all 23 runners, old harness against new at one path, with `REPORT_ARM`, `CLAUDE_MODEL` and `CLAUDE_FLAGS` unset; does not cover the author's own probe script, a real `claude`, or whether files `fixture_base` copies have changed since the stored reports were made.

I re-derived this with my own stub and driver. The stub records arguments, stdin, every working-directory entry with mode and hash, the temp repo's commit and tree ids, and the environment minus `PWD` and `OLDPWD`. Each version ran with its own commit's three harness files. Results (paraphrased — no quote available because they are command results, in the log):

```
old: calls 179 reports 179 stamps 179 transcripts 14 failed 0 nonzero-rc 0
new: calls 179 reports 179 stamps 179 transcripts 14 failed 0 nonzero-rc 0
```

- `diff -r` of the recorded calls: no output, exit 0.
- `diff -r` of the output folders without stamps: no output, exit 0.
- Stamps differ in 179 harness lines only, `2c1d5c13…` against `1bc81a33…`.
- The generator's log text differs only in the two "arm" progress lines.

The doc's case table also holds: skills and fixture counts per mode match the runners, and fact-check passes `--tools WebSearch,WebFetch --allowedTools WebSearch,WebFetch`.

**Evidence:** `test/skills/generate-reports.bash:214-407`, `FC2/probe.log` (run B)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "Control: the same recorder on HEAD's generator with `REPORT_ARM=no-workflow` differs from the default arm in each of the three skills compared (… two arguments fewer), so the comparison can show a difference."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argument difference for all 23 skills in my own control run; does not establish what the author's recorder printed.

In my control run every one of the 179 calls differs from the default arm. The argument lists differ by `--system-prompt-file` and its path, which is two arguments. For self-eval the working directory differs too: 3 entries against 11 in the first recorded call, because `fixture_base` is skipped. (paraphrased — no quote available because these are command results, in the log)

**Evidence:** `test/skills/generate-reports.bash:270-274`, `FC2/probe.log` (run B)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "The probe says nothing about what the hash never covered: the CLI version, the model, `CLAUDE_FLAGS`, the host's git config."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:88`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the four named inputs are outside the hash; does not establish that the list is complete (live files that `fixture_base` copies are also outside every stamp line).

None of the four is an input of `_stamp_harness_hash` (quoted in Claim 4). The contract file names one more uncovered input: "Not covered at all: live repo files a tree-mode runner's fixture_base copies in (self-eval's rubric, divergent-design's workflow)" (`test/skills/runner-contract.bash:227-229`, comment markers dropped). That does not affect this branch: `docs/evaluation-rubric.md` last changed on 2026-03-23, before the self-eval reports, and divergent-design's stamps are not touched.

**Evidence:** `test/skills/runner-contract.bash:189-199`, `test/skills/runner-contract.bash:220-229`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "P3: the `skill`, `runner` and `fixture` lines of all 174 stamps match today: holds", with "174; … mismatch: 0; skills: 22"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:90-100`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first four lines and five-line shape of the 174 stamps at b6ca485b, and full byte equality with `report_stamp` at HEAD; does not establish that the reports beside them are good.

My script compared each of the 174 stamps at b6ca485b with `report_stamp`'s output for the live tree. It printed `changed stamps checked 174 bad 0 not-equal-to-report_stamp 0`. So every edited stamp now equals, byte for byte, what `report_stamp` writes today, which also supports the doc's line that rewriting from `report_stamp` "gives the same bytes".

**Evidence:** `test/skills/runner-contract.bash:230-237`, `FC2/hashes.log` (run A)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: the Counts table: 174/5/5 stamps before, 0/179/5 after, and 643 then 0 "changed since generation" lines

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:127-132`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stamp counts and the warning counts summed over every suite that loads a report; does not cover the health check's own output, which was not run.

The stamp counts match at both commits: `git grep` at b6ca485b gives 174, 5 and 5, and the tree at HEAD gives 179 and 5 with no file holding `2c1d5c13`.

I derived the 643 another way, from every suite that names a report loader or carries the `@needs-reports` tag (54 files), run in clones of the two commits (paraphrased — no quote available because these are command results, in the logs):

| | b6ca485b | 99f7ce09 |
|---|---|---|
| the doc's 46 suites | 583 | 0 |
| the 8 other suites | 60 | 0 |
| total | 643 | 0 |

**Evidence:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:127-132`, `FC2/suites-before.log`, `FC2/suites-after.log` (runs C, D)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: the Tests section other than the health check: confinement probe, numstat, `check_report_stamp` on 179 stamps, 46 suites with 650 `ok`, hermeticity lint

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:136-140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated result re-run at 99f7ce09; does not cover the author's `--jobs 8` run itself (mine used `--jobs 4`).

Each result reproduced (paraphrased — no quote available because these are command results, in the logs):
- Confinement probe: exit 3, `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`
- `git diff --numstat b6ca485b 72047e93`: 174 lines, each 1 added and 1 removed, all `test/skills/<skill>/output/*.stamp` in the 22 skills of the brief's `Paths:` line, none under divergent-design. Removed lines are 174 copies of the old harness line, added lines 174 copies of the new.
- `check_report_stamp` on the 179 default-arm stamps: 0 failures, 0 bytes of output.
- 46 suites (23 eval, 22 format, the freshness suite; divergent-design has no format suite): exit 0, 650 `ok`, 0 `not ok`, 0 warning lines, 7 skips. Three skips say "report is a full critique, not a skip note" and four say "after-denial grading is opt-in".
- Hermeticity lint: exit 0.

**Evidence:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:136-140`, `FC2/gates.log` (run E), `FC2/hashes.log` (run A), `FC2/suites/after.main.log` (run D)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "`scripts/health-check.sh`: exit 0 and `All checks passed.` both before and after, 3078 `ok` and 0 `not ok` each time. With the `ok` lines left out, the two outputs differ only by the 643 warning lines."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:141`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing about the exit status, the 3078 tally or the output comparison; the 643 and 0 warning counts are verified separately in Claim 14.

Execution required. The brief forbids running the health check in this pass, so the blocker is the pass's own rule. Nothing I ran contradicts the claim: the 54 report suites pass at both commits (runs C and D). To verify it, open the author's two captured outputs or run the script at both commits.

**Evidence:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:141`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "The hash has had three values on main since it was introduced (2026-09-27, 2026-11-20, 2026-12-23), so there were two harness changes. The first needed two clean-ups because a branch brought back five older stamps."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:145`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers values on main's first-parent history; does not count the two intermediate values (03fe0500…, 3cb4b7bf…) that existed only on the feature branch.

- `_stamp_harness_hash` first appears in b3e2d85c and reaches main in b7fbb2ae, 2026-09-27, with value `e1fffa7c…`. Main's previous commit has no such function.
- Only two later first-parent commits on main touch the three files: 6c0563b5 (2026-11-20, `2c1d5c13…`) and d579db1d (2026-12-23, `1bc81a33…`).
- Stamps with the older hash: 0 at 88c695fd (the first clean-up), 0 at 58efb632^1, 5 at 58efb632 (2026-11-24). That merge brought them back, and fb75ff9e cleaned them on 2026-11-25. The cited research doc says the same: "That is what 1a0dd81c did (it restored reports from 577930d5^ onto a base that had the grant)."

(paraphrased — no quote available because the first three points are git history)

**Evidence:** `docs/working/research-2026-11-25-restamp-test-strategy-reports.md`, `FC2/hashes.log` (run A), commits b7fbb2ae, 6c0563b5, 58efb632, d579db1d
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "for something needed twice in three months" and "six days this time, counted from the merge"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:147-148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two durations; does not cover the line-count cost estimates or the recommendation, which are judgments.

Two harness changes fall between 2026-09-27 and 2026-12-29, about three months. The merge d579db1d is dated 2026-12-23 18:30 -0800 and the re-stamp 72047e93 is dated 2026-12-29 13:48 -0800, which is 5.8 days, or six calendar days (paraphrased — no quote available because these are commit dates).

**Evidence:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:147-148`, commits d579db1d, 72047e93
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "The older idea of comparing the number of distinct harness lines at landing (`docs/working/idea-log.md`) would now have to leave out the `*.no-workflow.stamp` files, which keep `03fe0500…`."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:149`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the reference, the `03fe0500…` value and whether the exclusion is needed for the idea as logged; does not evaluate the idea.

The reference is right. The logged idea is: "The landing step compares a count of distinct harness lines across the report stamps with main's" (`docs/working/idea-log.md:341`).

"Would have to" is too strong for that form. With the no-workflow files included, main's count is a steady 2. A branch that brings back older stamps would make 3, and a comparison with main still shows it. The exclusion is needed for the other form, in the 2026-11-25 research doc, where the expected value is "1 when every stamp agrees". Precise version: "a check that expects one distinct line would have to leave out …; a comparison with main's count still works".

**Evidence:** `docs/working/idea-log.md:341`, `docs/working/research-2026-11-25-restamp-test-strategy-reports.md`
**Legibility-target:** for-author

---

## Claim 20: "Failure-pattern grep: no matches found"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:153`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact quoted command at HEAD; does not establish that no related pattern exists under other words.

The quoted `grep -inE …  docs/failure-patterns.md` printed nothing and exited 1 (paraphrased — no quote available because the claim covers absence of matches). Run about 2026-12-29T14:00 -08:00; the output was not captured to a file because there was none.

**Evidence:** `docs/failure-patterns.md`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "The five `*.no-workflow.stamp` files hold the hash of 0f0912f1, the commit their reports were generated at. No test reads them."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:155`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five committed files under `test/skills/divergent-design/output/`; does not say no test reads any file of that name pattern (`test/generate-reports-arm.bats` reads ones it makes in a temp directory).

All five hold `harness 03fe0500…`, which run A gives for 0f0912f1. The arm's own research doc records the generation "from the worktree root at 0f0912f1" (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:71`). A grep of `test/`, `scripts/` and `hooks/` finds `.no-workflow.stamp` only in `test/generate-reports-arm.bats:165-181`, all under its `$OUT` temp directory. The two loaders build `<fixture>.stamp` from fixture names, and no fixture ends in `.no-workflow`. (paraphrased — no quote available because it covers absence of code)

**Evidence:** `test/generate-reports-arm.bats:154-181`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:71`, `test/skills/runner-contract.bash:259`, `FC2/hashes.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: both commit messages, including "over all 179 fixtures of all 23 runners with a stub claude: the arguments, environment, standard input, working-directory files, reports and transcripts are identical, and the stamps differ only in the harness line"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:43-141` (the evidence the messages of 72047e93 and 99f7ce09 summarize)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every factual statement in both messages, the environment comparison excluding only `PWD` and `OLDPWD`; does not cover how the author's script handled those two, which hold a random temp path on each run.

- 72047e93: 174 files, one line each; the three named commits are the only ones that changed a hashed input (Claims 7-9); the probe result reproduces for all 179 fixtures and 23 runners, environment included (Claim 10); the other lines match today's tree (Claim 13); no file under divergent-design is in the diff.
- 99f7ce09: one file, the research doc; "643 warnings, then 0" reproduces (Claim 14).

(paraphrased — no quote available because each point summarizes the claim it cites)

**Evidence:** `FC2/probe.log`, `FC2/hashes.log`, `FC2/suites-before.log`, `FC2/suites-after.log`, commits 72047e93, 99f7ce09
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:5`): it is the third re-stamp of the report stamps as a set; none of these 174 has been re-stamped three times.
- **Claim 19** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:149`): the logged idea compares with main's count, which still works with the no-workflow files included; only a check that expects exactly one distinct line needs to leave them out.

### Unverifiable
- **Claim 2** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:6`): the rubric it names does not exist at 99f7ce09; check that it is committed before landing.
- **Claim 16** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:141`): the health check's exit status, 3078 `ok` tally and output comparison need the author's captured outputs or a run at both commits.

No fabrication was found, so nothing belongs in `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check skill's format that gives each claim a verdict with evidence re-derived from the repository.
- **Answered:** all seven groups in the brief. The claim that carries the change (P2) holds on my own stub run of both harness versions over all 179 fixtures and by reading the code. The 643 and 0 warning counts were re-derived without the health check.
- **Out of scope:** the health check itself, a real `claude` run, the cost estimates and recommendation in "For the dev cycle", code quality, and the quality of the stored reports.
- **Escalate:** nothing blocks landing. Two sentences could be tightened (Claims 1 and 19), and the rubric named in Claim 2 must be in the branch when it lands.
