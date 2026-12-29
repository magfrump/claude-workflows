Commit: 99f7ce09

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-restamp-reports-no-workflow-arm (branch test/restamp-reports-no-workflow-arm)
**Scope:** `git diff main...HEAD` (merge base b6ca485b; commits 72047e93 and 99f7ce09), both commit messages, and the unchanged code the doc describes
**Checked:** 2026-12-29
**Total claims checked:** 23
**Summary:** 20 verified, 1 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Conventions used below:

- `DOC` is `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md`.
- `FC3` is `/tmp/claude-1000/s/155250316234/scratchpad/2026-12-29-restamp-reports-no-workflow-arm/fc3`. It holds my scripts and captured output.
- My runs used clones in `FC3`: `base` (b6ca485b), `head` (99f7ce09) and `gen` (the generator probe). The worktree is still clean (`git status --short` prints nothing).
- `docs/reviews/hallucination-patterns.md` was compared by pattern title, plus a keyword search for stamp, harness and generate-reports. No claim matches a logged pattern. Nothing here qualifies for a new entry.

---

## Claim 1: "leaves the default arm's `claude` runs as they were, so the warning is noise"; "the default arm's command, standard input, readable files and report content are unchanged: holds"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:4`, `:66-84`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers argument order and values, environment, standard input, working-directory files (type, mode, sha256, git tree id), output names, reports and transcripts for all 179 fixtures of all 23 runners with `REPORT_ARM`, `CLAUDE_MODEL` and `CLAUDE_FLAGS` unset; does not establish behavior with those set, real model output, or the CLI version or model.

I wrote my own recording stub and ran the generator of `0f0912f1^` and the one of 99f7ce09 at one absolute path under `env -i`. Captured output:

```
old: calls 179 reports 179 stamps 179 transcripts 14 failed 0
new: calls 179 reports 179 stamps 179 transcripts 14 failed 0
== diff calls old/new
identical
== diff reports w/o stamps
identical
    179 < harness 2c1d5c13…   179 > harness 1bc81a33…
compared 179 differ 0        (new stamps against the committed ones, byte for byte)
```

The code agrees. The default is assigned and not exported, so `claude`'s environment is the same:

```bash
# test/skills/generate-reports.bash:136-138
REPORT_ARM="${REPORT_ARM:-skill}"
case "$REPORT_ARM" in
  skill) ARM_SUFFIX="" ;;
```
(excerpt ends :138; the `case` continues to :144 — read)

The system-prompt flag keeps its place, and the array is never empty under `set -u`:

```bash
# test/skills/generate-reports.bash:270-274
  local -a claude_args=(-p)
  if [ "$REPORT_ARM" = skill ]; then
    claude_args+=(--system-prompt-file "$SKILL_FILE")
  fi
  claude_args+=(--strict-mcp-config --restricted --safe-mode)
```
(excerpt ends :274; enclosing `generate_one()` runs :214-407 — read)

`fixture_base` ran in both tree runners: the rubric is in 4 of 5 self-eval calls (the fifth fixture opts out with `.fixture-no-rubric`), and the workflow file is in 5 of 5 divergent-design calls. No runner uses the names `REPORT_ARM`, `ARM_SUFFIX` or `out_stem` (paraphrased — no quote available because the claim covers absence: `rg` over `test/skills/*/runner.bash` finds nothing).

**Evidence:** `test/skills/generate-reports.bash:127-449`, `test/skills/self-eval/runner.bash:20-34`, `test/skills/divergent-design/runner.bash:18-21`; command `bash FC3/probe.sh`, cwd the worktree (the script moves to `FC3`), exit 0, 2026-12-29T14:11:55 to 14:12:19-08:00, output `FC3/probe.log`, recorded calls `FC3/out/`

---

## Claim 2: "Third re-stamp of these stamps · follows the 2026-11-20 one (81 stamps, 88c695fd) and the 2026-11-25 one (5 stamps, fb75ff9e)"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:5`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the commits, dates, counts and stamp overlap of the two earlier clean-ups; does not establish that their own reasoning was right.

It is the third such clean-up, and the commits, dates and counts are right: `git log` gives 88c695fd on 2026-11-20 and fb75ff9e on 2026-11-25, and their data commits 00d51833 and 822308de change 81 and 5 files. "Of these stamps" is too broad. The two earlier sets do not overlap, and only 81 of today's 174 stamps are in either one, so 93 were never re-stamped before and none was re-stamped twice (paraphrased — no quote available because this is a set comparison of `git show --name-only` lists). The first set also held 5 divergent-design stamps, which are not in this change. Precise version: "Third re-stamp of report stamps; 81 of these 174 were re-stamped once before."

**Evidence:** `git show --stat 00d51833`, `git show --stat 822308de`, `git diff --name-only b6ca485b 72047e93`

---

## Claim 3a: "complete (re-stamped in 72047e93, tested"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that 72047e93 holds the re-stamp and that the 46-file test run reproduces; does not establish the author's health-check run (Claim 18).

72047e93 changes 174 stamps (Claim 14), and the suites pass on 99f7ce09 (Claim 16).

**Evidence:** command `bash FC3/suites.sh head`, cwd `FC3/head`, exit 0, 2026-12-29T14:12:36 to 14:14:19-08:00, output `FC3/suites-head.log`

---

## Claim 3b: "the review is in `docs/reviews/code-review-rubric-2026-12-29-restamp-reports-no-workflow-arm.md`"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:6`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only whether the file exists at 99f7ce09; does not establish that the review in progress will write it.

The file does not exist at 99f7ce09 (paraphrased — no quote available because the claim covers absence: no name in `docs/reviews/` contains `2026-12-29-restamp`). It points ahead to the review this pass feeds. It becomes true once that rubric is committed under this exact name, and is a dangling reference if it is not.

**Evidence:** `docs/reviews/` (directory listing at 99f7ce09)

---

## Claim 4: "`check_report_stamp` fails on a changed format, skill, runner or fixture line and only warns on a changed harness line"; `report_stamp`'s line layout

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the format, three input lines and harness line in both functions; the function also fails on a missing stamp, which the doc omits, and this does not establish anything about inputs the stamp never lists.

```bash
# test/skills/runner-contract.bash:275-281
  if [ -n "$changed" ]; then
    echo "Stale report for $skill/$fixture: changed since generation: $changed. Regenerate: $regen"
    return 1
  fi
  if [ "$(grep '^harness ' <<< "$now")" != "$(grep '^harness ' <<< "$old")" ]; then
    _stamp_warn "$skill/$fixture: the shared harness (…) changed since generation; not a failure. …"
  fi
```
(two long strings shortened with …; excerpt ends :281; `check_report_stamp()` runs :257-282 — read)

A changed format line returns 1 at `:266-269` (`if [ "${old%%$'\n'*}" != "$REPORT_STAMP_FORMAT" ]; then`). `report_stamp` (`:230-237`) prints `format 2`, then `skill`, `runner`, `fixture`, `harness`. The freshness suite that tests each branch passes.

**Evidence:** `test/skills/runner-contract.bash:205`, `:230-237`, `:257-282`; `bash FC3/suites.sh head`, cwd `FC3/head`, exit 0, 2026-12-29T14:12:36-08:00, output `FC3/suites-head.log`

---

## Claim 5: "`_stamp_harness_hash` … hashes `generate-reports.bash` and `transcript.jq` with comment and blank lines dropped, plus the runner settings … one code-line edit makes every stamp warn"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what enters the hash and that it takes no skill argument; does not establish that a trailing comment on a code line is dropped (it is not).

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
(excerpt ends :198; `_stamp_harness_hash()` runs :189-199 — read)

**Evidence:** `test/skills/runner-contract.bash:189-199`

---

## Claim 6: "The check runs once per test that loads a report (`load_eval_report` …, the format suites' loader in `test/skills/helpers.bash`), so one old stamp can print many lines"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:14`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the call sites outside the unit tests; does not establish a check when `REPORT_PATH` is preset, where `resolve_skill_report` returns before the check.

`rg check_report_stamp` finds two callers outside unit tests: `test/skills/eval-helpers.bash:69` in `load_eval_report`, and `test/skills/helpers.bash:51` in `resolve_skill_report`. Both read `check_report_stamp "$sk" "$skill" "$fixture" || return 1`. 174 old stamps printed 643 lines (Claim 15).

**Evidence:** `test/skills/eval-helpers.bash:52-82`, `test/skills/helpers.bash:30-57`

---

## Claim 7: "the case 'a changed harness warns but does not fail; a comment-only edit is silent' in `test/skills/eval-helpers-freshness.bats` tests the warning"; H2 paraphrase

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:18`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the case exists, tests both halves and passes; it uses a synthetic skill and generator, so it does not establish anything about the real stamps.

The case is at `test/skills/eval-helpers-freshness.bats:104-120`. After a comment edit it asserts `[[ "$output" != *WARNING* ]]` (`:110`). After a code edit it asserts status 0 and `"WARNING: demo/tc-1-idor.ts: the shared harness"*"not a failure"*` (`:113-114`). H2 says "nothing ships present-but-inert" (`docs/constraints.md:6`).

**Evidence:** `test/skills/eval-helpers-freshness.bats:104-120`, `docs/constraints.md:6`; `bash FC3/suites.sh head`, cwd `FC3/head`, exit 0, 2026-12-29T14:12:36-08:00, output `FC3/suites-head.log`

---

## Claim 8: P1's table of harness hashes per commit, and that 1bc81a33… is the current hash

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:28-43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every commit row, b6ca485b and 99f7ce09, and the checked-out files at 99f7ce09; does not cover commits that are not listed.

All rows reproduce: 8abd0b51, 846eee77, `0f0912f1^` and `d579db1d^1` give `2c1d5c13…`; 0f0912f1 gives `03fe0500…`; a4d677a8 gives `3cb4b7bf…`; 3147a00a, d579db1d, b6ca485b, 99f7ce09 and the checked-out files give `1bc81a33e3018b63e98f0b521c10dbde6c899ea46c67a72167a65f0af1e70ea0`. The merge 6c0563b5 also gives `2c1d5c13…`, and its first parent gives `e1fffa7c…`, so the span named at `:43` is right.

**Evidence:** `test/skills/runner-contract.bash:189-199`; command `bash FC3/setup.sh`, cwd the worktree (the script moves to `FC3`), exit status not recorded separately because it was piped to `tee`, though the script runs under `set -e` and printed its last line; 2026-12-29T14:11:15-08:00, output `FC3/setup.log`

---

## Claim 9: "The commits after 846eee77 that touch the three files are exactly three, plus merges"; the empty stat between 846eee77 and 0f0912f1^

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:43-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers history reachable from HEAD; does not cover other branches.

The doc's `git log --full-history --no-merges` command prints exactly 3147a00a9, a4d677a8d and 0f0912f1e. The `--stat` command prints nothing.

**Evidence:** both commands from the doc, cwd the worktree, 2026-12-29 shortly before 14:11-08:00, per-command exit codes not recorded, output seen in the session and not saved to a file; the commands are read-only and repeatable

---

## Claim 10: "`transcript.jq` does not change. In `runner-contract.bash` only comments and one line of `skill_has_reports` change, and neither is hashed. So the whole hashed difference is in `generate-reports.bash`", with its table of seven changes

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:54-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every hunk of `git diff 0f0912f1^ HEAD` on the three files, read in full, for `REPORT_ARM` unset; does not describe the no-workflow arm beyond what the table says.

The one code line in `runner-contract.bash` is `[[ "$f" == *.no-workflow.report.md ]] && continue` (`:147`), in a function the hash does not print. Every non-comment hunk of `generate-reports.bash` maps to a table row, and none is missing:

| Table row | Lines |
|---|---|
| `REPORT_ARM` default and `case` | `:136-144` |
| Output paths from `out_stem` | `:219-221`, `:227`, `:234` |
| `arm` line in the stamp | `:239`: `[ "$REPORT_ARM" = skill ] \|\| stamp+=$'\n'"arm $REPORT_ARM"` |
| `--system-prompt-file` in an `if` | `:270-274` |
| `fixture_base` for the skill arm only | `:309`: `if [ "$REPORT_ARM" = skill ] && declare -F fixture_base >/dev/null; then` |
| Reserved fixture suffix refused | `:423-426` |
| Progress lines and closing hint | `:245`, `:435`, `:444-449` |

No committed fixture name ends in `.no-workflow` (0 matches). With ` (arm: skill)` removed, the generator's logs from the two versions are identical for all 23 skills.

**Evidence:** `test/skills/generate-reports.bash:127-449`, `test/skills/runner-contract.bash:144-151`, `FC3/probe.log`, `FC3/stamps.log`

---

## Claim 11: P2's grouping by mode, tools and fixture count, "all 23, every fixture", and fact-check's web-tool arguments

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:68-84`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each runner's settings, fixture counts and stub-run totals; "every call denied" is covered only as flags passed, not as the real CLI's behavior.

The 23 runners split into 14 `inline`, 7 `repo` and 2 `tree`. The fixture counts match the table row by row and sum to 179. Three runners set `FIXTURE_TRANSCRIPT=1` (5 + 4 + 5 = 14 transcripts). The recorded fact-check call holds `--tools`, `WebSearch,WebFetch`, `--allowedTools`, `WebSearch,WebFetch`. The arithmetic-eval call ends with `--tools Bash --disallowedTools Bash(**) --permission-mode dontAsk --permission-prompts none`.

**Evidence:** `test/skills/*/runner.bash`, `test/skills/generate-reports.bash:177`; `bash FC3/probe.sh`, cwd the worktree, exit 0, 2026-12-29T14:11:55-08:00, output `FC3/probe.log`, calls in `FC3/out/new/calls/`

---

## Claim 12: "Control: … `REPORT_ARM=no-workflow` differs from the default arm in each of the three skills compared (… two arguments fewer)"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the argument counts of the first fixture in each of the three skills; does not establish the no-workflow arm's correctness elsewhere.

Argument counts, default against no-workflow: fact-check 10 and 8, self-eval 8 and 6, arithmetic-eval 17 and 15. The rubric file is in none of the no-workflow self-eval calls, so the recorder also sees file differences.

**Evidence:** `bash FC3/probe.sh`, cwd the worktree, exit 0, 2026-12-29T14:11:55-08:00, output `FC3/probe.log`

---

## Claim 13: "the `skill`, `runner` and `fixture` lines of all 174 stamps match today: holds", with the counts 174 / 5 / 5 and 22 skills

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:90-99`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the first four lines and the five-line shape of every old-hash stamp at b6ca485b against `report_stamp` on the 99f7ce09 tree; does not cover inputs the stamp never lists, such as the live files `fixture_base` copies.

My script compared each stamp with `report_stamp` and printed `old-hash 174 bad 0`.

**Evidence:** `test/skills/runner-contract.bash:230-237`; `bash FC3/stamps.sh`, cwd the worktree (the script moves to `FC3`), exit 0, 2026-12-29 between 14:11:15 and 14:11:55-08:00, output `FC3/stamps.log` (its first lines, the numstat and skill list, are cut off by a logging slip; I re-ran those separately, see Claim 14)

---

## Claim 14: "lists 174 files, all `test/skills/<skill>/output/*.stamp` in the 22 skills of the brief's `Paths:` line, each 1 added and 1 removed"; stamp counts 174/5/5 before and 0/179/5 after

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:127-131`, `:137`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every changed file and line of 72047e93 and all stamp counts at both commits; does not cover the warning count (Claim 15).

`git diff --numstat` gives 174 files of shape `1 1`. No path is outside `test/skills/<skill>/output/*.stamp`. The directories equal the brief's `Paths:` line, and none is under divergent-design. The changed lines are 174 copies of `-harness 2c1d5c13…` and 174 of `+harness 1bc81a33…`. Counts: base 174 old, 5 new, 5 `03fe0500…`; head 0, 179, 5. 99f7ce09 adds only the research doc.

**Evidence:** `bash FC3/stamps.sh`, cwd the worktree, exit 0, 2026-12-29 between 14:11:15 and 14:11:55-08:00, output `FC3/stamps.log`; `git diff --numstat b6ca485b 72047e93`

---

## Claim 15: "'changed since generation' lines … 643 | 0"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the warning count of the suites that load stored reports at both commits; does not establish the health check's own output, which I was told not to run.

I reached the figure without the health check. At b6ca485b the doc's 46 files print 583 warnings. Four more suites that load stored reports (the two `*-edge-cases.bats` files and the cowen and yglesias `dimensions.bats`) print 60. 583 + 60 = 643. At 99f7ce09 both runs print 0.

**Evidence:** `bash FC3/suites.sh base`, cwd `FC3/base`, exit 0, 2026-12-29T14:14:20 to 14:15:27-08:00, output `FC3/suites-base.log`; `bash FC3/suites.sh head`, cwd `FC3/head`, exit 0, 14:12:36 to 14:14:19-08:00, output `FC3/suites-head.log`; `bash FC3/edge.sh`, cwd `FC3/base` then `FC3/head`, both exit 0, 14:16:04 to 14:16:14-08:00, output `FC3/edge.log`, `FC3/edge-base.log`, `FC3/edge-head.log`

---

## Claim 16: "(46 files): exit 0, 650 `ok`, 0 `not ok`, 0 'changed since generation' lines. Seven tests skip by their own rules (three …, four …)"; `check_report_stamp` silent on all 179

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:138-139`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 46 files run with `--jobs 4` in a clone; the doc used `--jobs 8`, and this does not cover the rest of the test tree.

My run: 46 files, exit 0, 650 `ok`, 0 `not ok`, 0 warnings, 7 skips. Three skips say "report is a full critique, not a skip note" and four say "after-denial grading is opt-in: AE_GRADE_AFTER_DENIAL=1". `check_report_stamp` on the 179 default-arm stamps gave 0 failures and no output.

**Evidence:** `bash FC3/suites.sh head`, cwd `FC3/head`, exit 0, 2026-12-29T14:12:36 to 14:14:19-08:00, output `FC3/suites-head.log`; `FC3/stamps.log`

---

## Claim 17: `scripts/confine-tests.sh --probe` "exit 3" with the quoted first line; `scripts/hermeticity-lint --root .` "exit 0"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:136`, `:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both exit codes and the quoted line in this environment; does not establish that the suites are free of network access (the lint calls itself triage).

The probe exits 3, and its first line is `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` The lint exits 0.

**Evidence:** both commands as written in the doc, cwd the worktree, exits 3 and 0, 2026-12-29T14:16:34-08:00, output `FC3/confine.log`, `FC3/herm.log`

---

## Claim 18: "`scripts/health-check.sh`: exit 0 and `All checks passed.` both before and after, 3078 `ok` and 0 `not ok` each time … differ only by the 643 warning lines"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:141`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers nothing about the health check's exit code, its 3078 count or the comparison of its outputs; only the 643 and 0 figures are supported separately (Claim 15).

Execution is required, and the brief for this pass forbids running `scripts/health-check.sh`. To verify, run it once at b6ca485b and once at 72047e93 and compare the outputs.

**Evidence:** `scripts/health-check.sh:523-536` (not run)

---

## Claim 19: "The hash has had three values on main since it was introduced (2026-09-27, 2026-11-20, 2026-12-23) … The first needed two clean-ups because a branch brought back five older stamps"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:145`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers main's first-parent history of the three files; the branch-only values `03fe0500…` and `3cb4b7bf…` never were main's value, and this does not predict the future rate.

b3e2d85c introduced `_stamp_harness_hash`, and b7fbb2ae merged it on 2026-09-27. Main's first-parent history of the three files after that has two commits: 6c0563b5 (2026-11-20) and d579db1d (2026-12-23). The hashes are `e1fffa7c…` at b7fbb2a, `2c1d5c13…` at 6c0563b5 and `1bc81a33…` at d579db1d. The cause of the second clean-up is in the earlier doc: "That is what 1a0dd81c did (it restored reports from 577930d5^ onto a base that had the grant)".

**Evidence:** `docs/working/research-2026-11-25-restamp-test-strategy-reports.md` ("For the dev cycle"); `bash FC3/setup.sh`, cwd the worktree, exit status not recorded separately (piped to `tee`), 2026-12-29T14:11:15-08:00, output `FC3/setup.log`

---

## Claim 20: "six days this time, counted from the merge"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the span from the merge to the re-stamp commit; does not cover the day this branch lands.

`git log` dates d579db1d 2026-12-23 18:30:47 -0800 and 72047e93 2026-12-29 13:48:53 -0800: six calendar days, about 5.8 elapsed.

**Evidence:** `git log -1 d579db1d`, `git log -1 72047e93`

---

## Claim 21: "The older idea of comparing the number of distinct harness lines at landing (`docs/working/idea-log.md`) would now have to leave out the `*.no-workflow.stamp` files"

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:149`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the idea is logged and that the stamps now hold two distinct harness lines; does not judge the idea, which compares with main's count and would misread only a change in that count.

`docs/working/idea-log.md:341` reads "The landing step compares a count of distinct harness lines across the report stamps with main's". At 99f7ce09 the stamps hold two distinct values, 179 of `1bc81a33…` and 5 of `03fe0500…`, so the count is 1 only without the no-workflow files.

**Evidence:** `docs/working/idea-log.md:341`, `FC3/stamps.log`

---

## Claim 22: "The five `*.no-workflow.stamp` files hold the hash of 0f0912f1, the commit their reports were generated at. No test reads them"; the empty failure-pattern grep

**Location:** `docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:153-155`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the five committed files; `test/generate-reports-arm.bats` does read files with this suffix, but ones it creates in its own temp tree.

The five stamps hold `harness 03fe0500…`, which is 0f0912f1's hash (Claim 8). f9aeebed added them, and its only parent is 0f0912f1. `check_report_stamp` builds its path from a fixture name (`local stamp="$sk/$skill/output/$fixture.stamp"`, `test/skills/runner-contract.bash:259`), and no fixture name ends in `.no-workflow`. A search of `test/`, `scripts/` and `hooks/` finds no glob over stored stamps (paraphrased — no quote available because the claim covers absence). The doc's `grep` on `docs/failure-patterns.md` exits 1 with no output.

**Evidence:** `test/skills/runner-contract.bash:257-282`, `test/generate-reports-arm.bats:165-181`, `FC3/stamps.log`

---

## Claim 23: Both commit messages, including "those three commits are the only ones that changed a hashed input" and "over all 179 fixtures of all 23 runners … the arguments, environment, standard input, working-directory files, reports and transcripts are identical"

**Location:** `git log main..HEAD` (72047e93, 99f7ce09)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every checkable statement in both bodies, reading "the only ones" as since the old hash's value arose at 8abd0b51; the "643 warnings, then 0" figure rests on my suite runs, not on a health check.

72047e93: the three commits, "One line per file", the empty suffix, the flag position, `fixture_base` still running, the 179-fixture comparison, the matching input lines and "The ten divergent-design stamps are untouched" are confirmed in Claims 1, 8, 9, 10, 13 and 14. 99f7ce09: the doc holds the preconditions with their output, the counts and the dev-cycle note, as the message says.

**Evidence:** `FC3/probe.log`, `FC3/stamps.log`, `FC3/setup.log`, `FC3/suites-base.log`, `FC3/edge.log`; `bash FC3/probe.sh`, cwd the worktree, exit 0, 2026-12-29T14:11:55-08:00

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:5`): "Third re-stamp of these stamps" is too broad. It is the third clean-up of this kind, but only 81 of the 174 stamps were re-stamped before, each once.

### Unverifiable
- **Claim 3b** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:6`): the cited review rubric does not exist at 99f7ce09. Commit it under that exact name before landing.
- **Claim 18** (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md:141`): the health check's exit code, 3078 `ok` count and output comparison need a health-check run, which this pass was told not to do.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check skill's format that gives each claim a verdict with evidence re-derived from the repository."
- **Answered:** all seven items in the shared brief. The claim that carries the change (the default arm's runs are the same before and after) holds in my own stub run of all 23 runners and 179 fixtures, and in the code. The 643 warnings before and 0 after also reproduce without the health check.
- **Out of scope:** the health check itself; the doc's cost estimates and recommendation (opinion); the "Files read" list; any judgment of the code.
- **Escalate:** nothing blocks. Before landing, commit the review rubric under the name the doc cites (Claim 3b). Rewording line 5 of the doc is optional (Claim 2).
