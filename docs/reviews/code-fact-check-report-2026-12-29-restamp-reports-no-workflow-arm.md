# Code Fact-Check Report

**Repository:** claude-workflows (branch test/restamp-reports-no-workflow-arm)
**Scope:** `git diff main...HEAD` (72047e93, 99f7ce09; merge base b6ca485b), full branch
**Checked:** 2026-12-29
**Total claims checked:** 33
**Summary:** 28 verified, 3 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable
**Commit:** 99f7ce09
**Replication:** k=3

Merged from the three replicate reports beside this file, most severe verdict first. Replicate 1 split its claims the finest and holds the winning verdict on each, so the evidence below is its own, claim numbers included; its claim 2b is claim 33 here. In it, `DOC` is `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md`, and `LOGS` is its scratch directory, which is not kept.

---

## Claim 1: "Third re-stamp of these stamps · follows the 2026-11-20 one (81 stamps, 88c695fd) and the 2026-11-25 one (5 stamps, fb75ff9e)"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:5`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two earlier merges, their dates, stamp counts and overlap with today's 174; does not establish anything about re-stamps on unmerged branches.

It is the third re-stamp clean-up of the report stamps, and the merges, dates and counts are right. "These stamps" is loose. Only 81 of today's 174 paths were in either earlier re-stamp, so this is the first re-stamp for the other 93 (paraphrased — no quote available because it is a set intersection of file lists from `git show --name-only 00d51833 822308de` and the branch diff). Commit 00d51833 has 81 `-harness e1fffa7c…` lines and 822308de has 5.

Precise version: "Third re-stamp of the report stamps".

**Evidence:** commits `00d51833`, `822308de`, `88c695fd`, `fb75ff9e`; `LOGS/now.txt`, `LOGS/prev.txt`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "first re-stamp for the other 93" · r2: "No one of the 174 is on its third re-stamp" · r3: "81 of these 174 were re-stamped once before"

---

## Claim 2: "complete (re-stamped in 72047e93, tested"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that 72047e93 holds the 174 stamp edits and that the report suites pass on them (claim 21); does not establish that the review is finished.

`git diff --numstat b6ca485b 72047e93` gives 174 rows, all `1 1` (paraphrased — no quote available because it is aggregated command output).

**Evidence:** commit `72047e93`
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** none

---

## Claim 3: "`report_stamp` … writes a `format 2` line, then `skill`, `runner`, `fixture` and `harness` hash lines. `check_report_stamp` fails on a changed format, skill, runner or fixture line and only warns on a changed harness line."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the comparison and return paths of both functions; does not claim the list is exhaustive, since a missing stamp file also fails (`:261-264`), which the doc does not mention.

The harness branch warns and falls through; the others return 1:

```bash
# test/skills/runner-contract.bash:275-282
  if [ -n "$changed" ]; then
    echo "Stale report for $skill/$fixture: changed since generation: $changed. Regenerate: $regen"
    return 1
  fi
  if [ "$(grep '^harness ' <<< "$now")" != "$(grep '^harness ' <<< "$old")" ]; then
    _stamp_warn "$skill/$fixture: the shared harness (generate-reports.bash, transcript.jq, runner settings) changed since generation; not a failure. If the change alters generated output, regenerate: $regen"
  fi
}
```

The format check is `if [ "${old%%$'\n'*}" != "$REPORT_STAMP_FORMAT" ]` with `return 1` (`:266-269`). The compared lines are selected by `grep -E '^(skill|runner|fixture) '` (`:271-272`).

Command: `bash LOGS/suites.sh new 99f7ce09`, which includes `eval-helpers-freshness.bats`; cwd WT; exit 0; 2026-12-29T22:02:02Z.

**Evidence:** `test/skills/runner-contract.bash:205`, `test/skills/runner-contract.bash:230-237`, `test/skills/runner-contract.bash:257-282`, `LOGS/suites/new.log`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "a missing stamp file also fails, which the doc does not mention"

---

## Claim 4: "`_stamp_harness_hash` … hashes `generate-reports.bash` and `transcript.jq` with comment and blank lines dropped, plus the runner settings … one code-line edit makes every stamp warn."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the hashed inputs and the single shared value; does not extend to code edits elsewhere in `runner-contract.bash` (such as `skill_has_reports`), which are not hashed.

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

The function takes only the skills test directory, not a skill name, so its value is the same for every stamp.

**Evidence:** `test/skills/runner-contract.bash:189-199`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 5: "The check runs once per test that loads a report (`load_eval_report` …, the format suites' loader in `test/skills/helpers.bash`), so one old stamp can print many lines."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:14`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the non-test call sites of `check_report_stamp`; does not cover unit suites that call it on synthetic stamps.

The two callers are `check_report_stamp "$sk" "$skill" "$fixture" || return 1` at `test/skills/eval-helpers.bash:69` (in `load_eval_report`) and the same line at `test/skills/helpers.bash:51` (in `resolve_skill_report`). When `REPORT_PATH` is already set, `resolve_skill_report` returns before the check (`helpers.bash:32-38`), so a nested format suite does not check twice.

**Evidence:** `test/skills/eval-helpers.bash:52-82`, `test/skills/helpers.bash:30-57`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "when REPORT_PATH is already set, resolve_skill_report returns before the check"

---

## Claim 6: "the case "a changed harness warns but does not fail; a comment-only edit is silent" in `test/skills/eval-helpers-freshness.bats` tests the warning"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the case exists, asserts the warning and passes at HEAD; does not establish the warning for a `transcript.jq` or runner-settings edit, which this case does not exercise.

After a code-line edit the test asserts status 0 and the message:

```bash
# test/skills/eval-helpers-freshness.bats:111-114
  printf 'FLAGS=(--b)\n' >> "$SK/generate-reports.bash"
  run check_report_stamp "$SK" demo tc-1-idor.ts 3>&-
  [ "$status" -eq 0 ]
  [[ "$output" == "WARNING: demo/tc-1-idor.ts: the shared harness"*"not a failure"*"then commit test/skills/demo/output/" ]]
```
(excerpt ends :114; enclosing test continues to :120 — read)

`docs/constraints.md:6` (H2) says "nothing ships present-but-inert", which matches the doc's gloss.

Command: `bash LOGS/suites.sh new 99f7ce09`; cwd WT; exit 0; 2026-12-29T22:02:02Z.

**Evidence:** `test/skills/eval-helpers-freshness.bats:104-120`, `docs/constraints.md:6`, `LOGS/suites/new.log`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 7: the P1 table of harness hashes per commit

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:28-43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every listed row, recomputed with each commit's own three files; does not cover merge commits not listed.

All ten rows reproduce exactly: 2c1d5c13 for 8abd0b51, 846eee77, 0f0912f1^ and d579db1d^1; 03fe0500 for 0f0912f1; 3cb4b7bf for a4d677a8; 1bc81a33 for 3147a00a, d579db1d, b6ca485b and the live tree (paraphrased — no quote available because it is command output, held in the log). 8abd0b51^ gives e1fffa7c, so 8abd0b51 is where 2c1d5c13 begins, and 8abd0b51 is an ancestor of 6c0563b5.

Command: `bash LOGS/hashes.sh`; cwd WT; exit 0; 2026-12-29T22:01:02Z.

**Evidence:** `LOGS/hashes.log`, `test/skills/runner-contract.bash:189-199`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 8: "The commits after 846eee77 that touch the three files are exactly three, plus merges" and the empty stat between 846eee77 and 0f0912f1^

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:43-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers history reachable from HEAD; does not cover other branches.

The `--full-history --no-merges` log gives only 3147a00a9, a4d677a8d and 0f0912f1e, and the stat is empty (paraphrased — no quote available because it is git output). The merges add no hashed content of their own: 3147a00a and d579db1d hash the same.

**Evidence:** commits `0f0912f1`, `a4d677a8`, `3147a00a`, `d579db1d`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 9: "`transcript.jq` does not change. In `runner-contract.bash` only comments and one line of `skill_has_reports` change, and neither is hashed. So the whole hashed difference is in `generate-reports.bash`", with the seven-row table

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:54-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every hunk of `git diff 0f0912f1^ HEAD` on the three files with `REPORT_ARM` unset; does not cover a caller that exports another `REPORT_ARM` value.

I read the full diff and matched every changed code line to a table row; none is missing. The one code line in `runner-contract.bash` is `[[ "$f" == *.no-workflow.report.md ]] && continue` (`:147`), outside the two functions that are hashed.

With the variable unset:
- `REPORT_ARM="${REPORT_ARM:-skill}"` and `skill) ARM_SUFFIX="" ;;` (`generate-reports.bash:136-138`) leave the suffix empty.
- `[ "$REPORT_ARM" = skill ] || stamp+=…` (`:239`) appends nothing.
- `claude_args=(-p)`, then `claude_args+=(--system-prompt-file "$SKILL_FILE")`, then `claude_args+=(--strict-mcp-config --restricted --safe-mode)` (`:270-274`) rebuild the old array in the old order.
- `if [ "$REPORT_ARM" = skill ] && declare -F fixture_base >/dev/null` (`:309`) reduces to the old condition.

No runner refers to `REPORT_ARM`, `ARM_SUFFIX` or `out_stem`, and the script does not export them (paraphrased — no quote available because the claim covers absence of grep matches).

**Evidence:** `test/skills/generate-reports.bash:136-144`, `test/skills/generate-reports.bash:214-407`, `test/skills/generate-reports.bash:409-449`, `test/skills/runner-contract.bash:144-151`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not cover REPORT_ARM exported by the caller, where the variable also reaches claude's environment"

---

## Claim 10: "the default arm's command, standard input, readable files and report content are unchanged: holds", with "calls 179, reports 179, stamps 179, transcripts 14, failed 0" for both versions

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:66-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 23 runners and 179 fixtures with `REPORT_ARM`, `CLAUDE_MODEL` and `CLAUDE_FLAGS` unset and a succeeding stub; does not cover a failing `claude` run or real model behaviour, and it re-derives the result rather than auditing the author's script.

I wrote my own stub and ran both versions at one absolute path under `env -i`. The stub recorded argv, environment, stdin, file modes, symlinks and hashes in the working directory, and commit and tree ids. Both versions gave 179 calls, 179 reports, 179 stamps, 14 transcripts and 0 failed.

- `diff -r` of the calls is empty once my recorder's own `REC` variable, which names the output directory, is ignored.
- `diff -r` of the outputs without stamps is empty.
- The stamps differ in 179 harness lines, 2c1d5c13 against 1bc81a33, and nothing else.
- All 179 stamps the new generator wrote are byte-identical to the ones committed at HEAD.

(All four are paraphrased — no quote available because they are aggregated command output, held in the logs.)

Commands, both from cwd WT:
- `bash LOGS/probe.sh`, between 2026-12-29T22:01:02Z and 22:02:02Z, exit 1. Both generator passes and the control pass finished; the exit came from `pipefail` in my script's closing control diff.
- `bash LOGS/probe2.sh`, which redid the whole comparison on the recorded data, before 22:02:02Z, exit 0.

**Evidence:** `LOGS/probe.log`, `LOGS/probe2.log`, `test/skills/generate-reports.bash:214-407`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not cover a failing claude run or real model behaviour" · r2: "does not cover … whether files fixture_base copies have changed since the stored reports were made" · r3: "does not establish behavior with those set, real model output, or the CLI version or model"

---

## Claim 11: the P2 table of cases (modes, tools, skills, fixture counts), including fact-check's "both pass `--tools WebSearch,WebFetch --allowedTools WebSearch,WebFetch`"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:78-84`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each runner's mode, tools, transcript setting and fixture count and the fact-check argv; does not establish that Bash calls are really denied by the CLI, since a stub ran.

The `FIXTURE_*` lines of all 23 runners and the fixture directory counts match the table, and the counts sum to 179 (paraphrased — no quote available because it spans 23 `runner.bash` files). The recorded fact-check argv ends `--tools|WebSearch,WebFetch|--allowedTools|WebSearch,WebFetch`.

Command: `bash LOGS/probe2.sh`; cwd WT; exit 0; before 2026-12-29T22:02:02Z.

**Evidence:** `LOGS/probe2.log`, `test/skills/generate-reports.bash:202-210`, `test/skills/generate-reports.bash:282-290`
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r3: "every call denied is covered only as flags passed, not as the real CLI's behavior"

---

## Claim 12: "Control: … differs from the default arm in each of the three skills compared (fact-check, self-eval, arithmetic-eval: two arguments fewer)"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the first fixture of each of the three skills, plus divergent-design; does not cover the other runners under the no-workflow arm.

My control gives argc 10 to 8, 8 to 6 and 17 to 15; the two missing arguments are `--system-prompt-file` and its path (paraphrased — no quote available because it is command output). For self-eval the working-directory listing differs too, because `fixture_base` is skipped.

Command: `bash LOGS/probe2.sh`; cwd WT; exit 0; before 2026-12-29T22:02:02Z.

**Evidence:** `LOGS/probe2.log`, `test/skills/generate-reports.bash:271-273`, `test/skills/generate-reports.bash:309-311`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 13: "what the hash never covered: the CLI version, the model, `CLAUDE_FLAGS`, the host's git config"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:88`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that these four are not hashed; does not say the list is complete (live files that `fixture_base` copies are not covered either, as `runner-contract.bash:227-229` notes).

The hashed inputs are only those quoted in claim 4. The script text that reads `CLAUDE_MODEL` and `CLAUDE_FLAGS` is hashed, but their values are not.

**Evidence:** `test/skills/runner-contract.bash:189-199`, `test/skills/runner-contract.bash:227-229`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r1+r2: "live files that fixture_base copies are also outside every stamp line"; r2: "docs/evaluation-rubric.md last changed on 2026-03-23, before the self-eval reports, and divergent-design's stamps are not touched"

---

## Claim 14: "the `skill`, `runner` and `fixture` lines of all 174 stamps match today: holds", with the 174/5/5 listing and 22 skills

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:90-99`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the first four lines of all 174 stamps as they were at b6ca485b against `report_stamp` on the live tree; does not establish that the reports themselves were generated from those inputs.

Result: 174 stamps, 22 skills, 0 mismatches in the first four lines, 0 stamps without exactly five lines, and every changed stamp at HEAD equals `report_stamp`'s full output. `git grep` at b6ca485b gives 174, 5 and 5 (paraphrased — no quote available because it is command output).

Command: `bash LOGS/hashes.sh`; cwd WT; exit 0; 2026-12-29T22:01:02Z.

**Evidence:** `LOGS/hashes.log`, `test/skills/runner-contract.bash:230-237`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 15: "replace the full old value with the new one in the files that hold it, as both earlier re-stamps did"; "Commit prefix `test(skills):`, as before"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:103-104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the earlier commits' shape and prefix and that `report_stamp` gives the same bytes; does not assess the design choice.

Both earlier subjects start `test(skills): re-stamp`, and each commit swaps one harness value for another, 81 and 5 lines (paraphrased — no quote available because it is git output). "Rewriting each stamp from `report_stamp` gives the same bytes" is confirmed by claim 14.

**Evidence:** commits `00d51833`, `822308de`; `LOGS/hashes.log`
**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 16: "The plan is the section below, not a separate document, as in the two earlier units."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:105`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two earlier research docs and the `docs/working/` listing; does not cover plans kept outside `docs/working/`.

Neither earlier unit has a separate plan document, so that half holds. A plan section exists only in the 2026-11-25 doc (`## Plan`). The 2026-11-20 doc has no plan section; its headings are Mechanism, Preconditions, "Why the generated output is unchanged", Counts, Tests, Design choices and Gotchas (paraphrased — no quote available because the claim covers absence of a heading).

Precise version: "no separate plan document, as in the two earlier units; the section below follows the 2026-11-25 one".

**Evidence:** `docs/working/research-2026-11-20-restamp-pre-grant-reports.md:5-71`, `docs/working/research-2026-11-25-restamp-test-strategy-reports.md`
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 17: stamp counts "174 → 0", "5 → 179", "5 → 5"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:127-131`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all `.stamp` files under `test/skills` at both commits; does not cover other branches.

`git grep -h '^harness '` gives 174/5/5 at b6ca485b and 0/179/5 at 72047e93 and HEAD (paraphrased — no quote available because it is aggregated git output). `rg -l 2c1d5c13 -g '*.stamp' test/skills` prints nothing and exits 1.

**Evidence:** `test/skills/*/output/*.stamp` at `b6ca485b`, `72047e93`, `99f7ce09`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 18: ""changed since generation" lines in `scripts/health-check.sh` output | 643 | 0"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the number of warning lines the report-loading suites print before and after; does not establish the health check's own output, which I did not run by rule.

In clones at each commit I ran every bats file that names one of the loader functions. The doc's 46 files print 583 lines at b6ca485b. The 12 other files print 60: code-fact-check 24, fact-check 20, cowen-critique 8 and yglesias-critique 8. 583 + 60 = 643. At 99f7ce09 both sets print 0 (paraphrased — no quote available because these are counts over log files). Confidence is Medium only because this is the sum of the suites, not the health check itself.

Commands:
- `bash LOGS/suites.sh old b6ca485b`; cwd WT; exit 0; 2026-12-29T22:03:54Z.
- `scripts/run-tests.sh --all --jobs 4` on the files in `LOGS/extra.txt`; cwd `LOGS/suites/old`, start 22:06:44Z, all batches exit 0; then cwd `LOGS/suites/new`, end 22:08:50Z, all batches exit 0.

**Evidence:** `LOGS/suites/old.log`, `LOGS/extra.log`, `LOGS/suites/new.log`, `LOGS/extra-new.log`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "does not establish the health check's own output"; r2+r3 gave High confidence

---

## Claim 19: "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:136`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this host now; does not cover other hosts.

I got the same exit code and first line (paraphrased — no quote available because it is terminal output identical to the claim's own quote). Raw output was not saved to a file; it is in this session's transcript.

Command: `scripts/confine-tests.sh --probe`; cwd `LOGS/suites/new` (a clone at 99f7ce09); exit 3; between 2026-12-29T22:05:43Z and 22:06:33Z.

**Evidence:** `scripts/confine-tests.sh`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 20: "`git diff --numstat b6ca485b 72047e93` lists 174 files, all `test/skills/<skill>/output/*.stamp` in the 22 skills of the brief's `Paths:` line, each 1 added and 1 removed", and `check_report_stamp` on all 179 default-arm stamps "exit 0, no output"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:137-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the whole `test/` diff and all 179 non-`.no-workflow` stamps; does not cover the five no-workflow stamps, which `check_report_stamp` is not run on.

The diff has 174 copies of the old harness line removed and 174 of the new one added, and no other changed line. There is no path outside `output/*.stamp`, and the 22 skills equal the brief's list, with none under divergent-design. `check_report_stamp`: 179 checked, 0 failures, 0 bytes of output (paraphrased — no quote available because it is aggregated command output).

Command: `bash LOGS/hashes.sh`; cwd WT; exit 0; 2026-12-29T22:01:02Z.

**Evidence:** `LOGS/hashes.log`, `LOGS/hash/crs.out`, commit `72047e93`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 21: "(46 files): exit 0, 650 `ok`, 0 `not ok`, 0 "changed since generation" lines. Seven tests skip by their own rules (three on a full critique that is not a skip note, four on opt-in grading)."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:139`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the same 46 files in batches of four with `--jobs 4`; does not reproduce the single `--jobs 8` invocation.

I got 46 files, every batch exit 0, 650 `ok`, 0 `not ok`, 0 warning lines and 7 skips: four "after-denial grading is opt-in" and three "report is a full critique, not a skip note" (paraphrased — no quote available because these are counts over a log).

Command: `bash LOGS/suites.sh new 99f7ce09`; cwd WT; exit 0; 2026-12-29T22:02:02Z.

**Evidence:** `LOGS/suites/new.log`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 22: "`scripts/hermeticity-lint --root .`: exit 0."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the lint's exit code at 99f7ce09; does not prove hermeticity (the lint calls itself triage).

It checked 151 test files, found no unstubbed network spawns and exited 0 (paraphrased — no quote available because it is terminal output). Raw output was not saved to a file; it is in this session's transcript.

Command: `scripts/hermeticity-lint --root .`; cwd `LOGS/suites/new` (a clone at 99f7ce09); exit 0; between 2026-12-29T22:05:43Z and 22:06:33Z.

**Evidence:** `scripts/hermeticity-lint`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 23: "`scripts/health-check.sh`: exit 0 and `All checks passed.` both before and after, 3078 `ok` and 0 `not ok` each time. With the `ok` lines left out, the two outputs differ only by the 643 warning lines."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:141`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers nothing beyond the warning-line count, which claim 18 confirms separately; does not establish the exit codes, the 3078 figure or the diff of the two outputs.

Execution is required, and this pass's rules forbid running the health check. Nothing I ran contradicts the claim. To verify: compare the author's two saved outputs, or run the check at b6ca485b and 99f7ce09.

**Evidence:** `scripts/health-check.sh`
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none

---

## Claim 24: "The hash has had three values on main since it was introduced (2026-09-27, 2026-11-20, 2026-12-23), so there were two harness changes. The first needed two clean-ups because a branch brought back five older stamps."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:145`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers main's first-parent history from the introducing merge b7fbb2ae5; does not count intermediate values that existed only on a branch (03fe0500, 3cb4b7bf).

Values on main: e1fffa7c at b7fbb2ae5 (2026-09-27), 2c1d5c13 at 6c0563b5 (2026-11-20), 1bc81a33 at d579db1d (2026-12-23). The first clean-up (88c695fd) left 130 stamps, all 2c1d5c13. After 58efb632 (2026-11-24) there were 174 plus 5 e1fffa7c, because its commit 1a0dd81c added the test-strategy stamps back. fb75ff9e cleared them, giving 179 (paraphrased — no quote available because it is git and script output). "Something needed twice in three months" (same section) agrees with two harness changes since 2026-09-27.

Command: `bash LOGS/hashes.sh`; cwd WT; exit 0; 2026-12-29T22:01:02Z.

**Evidence:** `LOGS/hashes.log`, `docs/working/research-2026-11-25-restamp-test-strategy-reports.md`, commits `1a0dd81c`, `58efb632`, `88c695fd`, `fb75ff9e`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 25: "(six days this time, counted from the merge)"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers d579db1d to 2026-12-29; does not cover how long the warnings last until this branch lands.

d579db1d is dated 2026-12-23T18:30:47-08:00 and the dispatch base b6ca485b 2026-12-29T13:38:53-08:00, which is six calendar days, or about 5.8 elapsed (paraphrased — no quote available because these are commit dates).

**Evidence:** commits `d579db1d`, `b6ca485b`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 26: "The older idea of comparing the number of distinct harness lines at landing (`docs/working/idea-log.md`) would now have to leave out the `*.no-workflow.stamp` files, which keep `03fe0500…`."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:149`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the idea's wording and the current distinct values; does not assess whether the idea is worth building.

The idea exists and the five files do keep 03fe0500. "Would now have to" is too strong for the idea as logged: "The landing step compares a count of distinct harness lines across the report stamps with main's" (`docs/working/idea-log.md:341`). Main's count would include the same five files, so both sides read 2 and a branch bringing back older stamps would still read 3. Leaving the files out is needed only for the absolute form in the 2026-11-25 doc, "(1 when every stamp agrees)".

Precise version: "a check that expects one distinct line would now have to leave out …".

**Evidence:** `docs/working/idea-log.md:341`, `docs/working/research-2026-11-25-restamp-test-strategy-reports.md`, `test/skills/divergent-design/output/`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r3: "does not judge the idea, which compares with main's count and would misread only a change in that count"

---

## Claim 27: "Failure-pattern grep: no matches found"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the exact grep the doc quotes; does not establish that no related pattern exists under other words.

The quoted command printed nothing and exited 1 (paraphrased — no quote available because the claim covers absence of matches). There was no output to save.

Command: the grep as quoted at `DOC:153`; cwd WT; exit 1; 2026-12-29, shortly before 22:01Z.

**Evidence:** `docs/failure-patterns.md`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 28: "The five `*.no-workflow.stamp` files hold the hash of 0f0912f1, the commit their reports were generated at. No test reads them."

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:155`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the hash, the recorded generation commit, and the absence of a reader in `test/`, `scripts/` and `hooks/`; does not cover tools outside the repo, and "generated at" rests on the earlier doc's record.

The five files hold 03fe0500, which is 0f0912f1's hash (claim 7). `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:71` says "from the worktree root at 0f0912f1". A grep finds no reader of these files: tests that name `.no-workflow.stamp` use a temp directory (paraphrased — no quote available because the claim covers absence of a reader). With the five files deleted in a clone, `divergent-design-eval`, `generate-reports-arm`, `generate-reports` and `eval-helpers-freshness` still pass: 95 ok, 0 not ok.

Command: `scripts/run-tests.sh --all --jobs 4` on those four files; cwd `LOGS/suites/new`; exit 0; ended 2026-12-29T22:06:33Z.

**Evidence:** `LOGS/nostamp.log`, `test/generate-reports-arm.bats:154-168`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:71`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "test/generate-reports-arm.bats does read files with this suffix, but ones it creates in its own temp tree"

---

## Claim 29: the stamps' new line, "harness 1bc81a33e3018b63e98f0b521c10dbde6c899ea46c67a72167a65f0af1e70ea0", is the current harness hash

**Location:** `test/skills/fact-check/output/tc-1.1-specific-numbers.md.stamp:5` and the same line of the other 173 changed stamps
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the value against `_stamp_harness_hash` on the live tree at 99f7ce09; does not establish it for main after other branches land.

`_stamp_harness_hash` on the live tree returns exactly this value, and all 174 added lines are identical to it (paraphrased — no quote available because it is script output).

Command: `bash LOGS/hashes.sh`; cwd WT; exit 0; 2026-12-29T22:01:02Z.

**Evidence:** `LOGS/hashes.log`, `test/skills/runner-contract.bash:189-199`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 30: commit 72047e93, "those three commits are the only ones that changed a hashed input, and all they change in it is generate-reports.bash. With REPORT_ARM unset, the arm suffix is empty …, the system-prompt flag is added in the same position, and fixture_base still runs."

**Location:** commit `72047e93` (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers commits since the 2c1d5c13 harness; does not mean the only such commits ever (8abd0b51 changed it earlier).

This follows from claims 8 and 9. The three lines that carry it are `skill) ARM_SUFFIX="" ;;` (`generate-reports.bash:138`), `claude_args+=(--system-prompt-file "$SKILL_FILE")` (`:272`, directly after `-p`) and `if [ "$REPORT_ARM" = skill ] && declare -F fixture_base >/dev/null; then` (`:309`).

**Evidence:** `test/skills/generate-reports.bash:136-144`, `test/skills/generate-reports.bash:270-274`, `test/skills/generate-reports.bash:307-317`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 31: commit 72047e93, "over all 179 fixtures of all 23 runners with a stub claude: the arguments, environment, standard input, working-directory files, reports and transcripts are identical, and the stamps differ only in the harness line. The skill, runner and fixture lines of all 174 stamps match today's tree. The ten divergent-design stamps are untouched."

**Location:** commit `72047e93` (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the same property re-derived with my own stub, environment included; does not cover runs with `CLAUDE_MODEL` or `CLAUDE_FLAGS` set.

See claims 10 and 14 for the results. `git diff --stat main...HEAD -- test/skills/divergent-design` is empty (paraphrased — no quote available because it is command output).

Command: `bash LOGS/probe2.sh`; cwd WT; exit 0; before 2026-12-29T22:02:02Z.

**Evidence:** `LOGS/probe2.log`, `LOGS/hashes.log`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 32: commit 99f7ce09, "The preconditions with their commands and output, the counts before and after (643 warnings, then 0), and a note for the dev cycle"

**Location:** commit `99f7ce09` (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the doc holds these parts and that 643/0 agrees with claim 18; does not establish the health check's own output.

The doc has the sections "Preconditions (brief criterion 1)", "Counts" and "For the dev cycle" (paraphrased — no quote available because the claim is about document structure). The commit adds that one file and nothing else.

**Evidence:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:22-149`, `LOGS/suites/old.log`, `LOGS/extra.log`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

---

## Claim 33: "the review is in `docs/reviews/code-review-rubric-2026-12-29-restamp-reports-no-workflow-arm.md`"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:6`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only that the file is absent at 99f7ce09; does not establish whether the running review will write it.

The file does not exist at HEAD: `ls docs/reviews | grep 2026-12-29-restamp` prints nothing (paraphrased — no quote available because the claim covers absence of a file). This pass is part of that review, so the pointer runs ahead of its target. It becomes true only if the rubric is committed under exactly that name before landing.

**Evidence:** `docs/reviews/`
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1+r2+r3: "It becomes true only if the rubric is committed under exactly that name before landing"

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:5`): only 81 of the 174 stamps were re-stamped before.
- **Claim 16** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:105`): only one of the two earlier docs has a plan section.
- **Claim 26** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:149`): the idea as logged compares with main's count and works with the no-workflow stamps included.

### Unverifiable
- **Claim 23** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:141`): the reviewers were told not to run the health check.
- **Claim 33** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:6`): the rubric did not exist yet at 99f7ce09.

## Escalations

- `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:6`: commit the rubric under exactly the name the doc cites before landing (r1, r2, r3; addressee: orchestrator). Done with this review's commit.

## Verdict stability

- Claims reported by two or more replicates: 31; all agreed on 30 (97%).
- Disagreement: claim 26 (r1 and r2 Mostly accurate, r3 Verified).
- Reported by replicate 1 only: claims 15 and 16.
