# Code Fact-Check Report

Commit: 68b55621

**Repository:** /workspace/.worktrees/wt-2026-12-23-mod-check-gate-code (branch feat/mod-check-gate-code)
**Scope:** `git diff main...HEAD` plus `git log main..HEAD`, without this loop's saved review records under `docs/reviews/`
**Checked:** 2026-12-23
**Total claims checked:** 25 (claims that share evidence and a verdict are grouped)
**Summary:** 21 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and no new entry is needed.

**Execution provenance.** Every `executed` claim below uses one of these two runs.
- `L` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-mod-check-gate-code/p3/tmp.QPdvdPpY6X`
- **Suites:** started 2026-12-23 20:47:47 PST, cwd = the worktree, each under `timeout 540`. Every one exited 0 with 0 `not ok`. Each log's first line is the exact command.

| Log | Command | ok |
|---|---|---|
| `L/hook.log` | `bats --tap test/hooks/live-verify-gate.bats` | 47 |
| `L/scan.log` | `bats --tap test/scripts/live-verify-trailer-scan.bats` | 22 |
| `L/modcheck.log` | `bats --tap test/scripts/cc-mod-check.bats` | 21 |
| `L/orch.log` | `build-loop-orchestrator.bats`, filtered to the step 0.1 and slug-rule cases | 4 |
| `L/check.log` | `build-loop-check.bats -f floor` | 9 |
| `L/merge.log` | `build-loop-merge.bats`, the merge-gate heading case | 1 |
| `L/ges.log` | `git-exec-state.bats -f "loaded by ges_load"` | 1 |
| `L/iso.log` | `cc-isolated-functions.bats -f "mod\|probe\|verified"` | 24 |

- **Probes:** `bash L/probe.sh`, 20:50:23 to 20:50:41 PST, all six parts exit 0. Logs: `L/hookp.log`, `L/pastep.log`, `L/mutp.log`, `L/scanp.log`, `L/helpp.log`, `L/realp.log`.

---

## Claim 1: "live ones: `scripts/lite-review.py`, `scripts/cc-mod-check.sh`, `test/skills/generate-reports.bash`"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the caller list being complete for shell and Python files under scripts, hooks, devcontainer-config, workflows, skills and test/skills, and the added script not passing `--bare`; does not establish that every caller meets every other clause of the rule.
**Legibility-target:** for-orchestrator-synthesis

The new entry is a real headless call: `run -p hi --tools "" --strict-mcp-config --plugin-dir …` (`scripts/cc-mod-check.sh:110`). The other two are `"claude", "-p",` (`scripts/lite-review.py:247`) and `generate-reports.bash`. No fourth caller was found (paraphrased — no quote available because the claim covers absence of matching grep results).

**Evidence:** `scripts/cc-mod-check.sh:110`, `scripts/lite-review.py:247`, `test/skills/generate-reports.bash:2`

---

## Claim 2: the README's description of the hook, including "a change to comments or blank lines only passes without one"

**Location:** `README.md:162`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gated mod-check path, the five host-tool names, the two trailers and the comment-only exemption for both sets; does not establish coverage of commits the hook does not see (`git -C DIR commit`; probe exit 0), and a shebang-only edit also counts as a comment.
**Legibility-target:** for-orchestrator-synthesis

- The five names equal `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'` (`hooks/live-verify-gate.sh:127`).
- Each set is tested separately: `if [ -n "$boundary_touched" ] && ! comment_only_diff "$boundary_touched"; then need+=("Live-verified"); fi`, with the same form for host tools.
- Probe results: comment-only exit 0, blank-only exit 0, code change exit 2.

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `L/hookp.log`, `L/hook.log`

---

## Claim 3: "a container whose hash is not the currently blessed one is rebuilt. When the self-probe and then the mod check pass, this hash is recorded as 'verified live'"

**Location:** `devcontainer-config/Dockerfile:494-499`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the launcher's ordering and receipt write with the suite's stubbed `devcontainer`; does not establish a real Docker build or launch.
**Legibility-target:** for-orchestrator-synthesis

`finish_probe` runs only after `probe_boundary`. Its body is `probe_mods "$@" || return 1`, then `if ! record_verified_live; then …` (`devcontainer-config/cc-isolated.sh:767-775`, whole function read). The rebuild is `if ! container_config_matches "${dc[@]}"; then … devcontainer up --remove-existing-container` in `main`.

**Evidence:** `devcontainer-config/cc-isolated.sh:131-133`, `devcontainer-config/cc-isolated.sh:767-775`, `L/iso.log` (ok 3, 4, 14, 15)

---

## Claim 4: "6. --probe-only: build, boot, self-probe and mod-check the staged config"

**Location:** `devcontainer-config/cc-verify.sh:322`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--probe-only` does in the repo's launcher, run with a stubbed CLI; does not establish a real `cc-verify` run (needs Docker), or what an installed launcher older than df82044d would do.
**Legibility-target:** for-orchestrator-synthesis

Step 6 calls `"$LAUNCHER" --probe-only "$WS"` (`devcontainer-config/cc-verify.sh:323`). The launcher's probe branch is `devcontainer up --remove-existing-container "${dc[@]}"`, `probe_boundary "$ws"`, `finish_probe "$ws" "${dc[@]}"` (`devcontainer-config/cc-isolated.sh:1009-1016`).

**Evidence:** `devcontainer-config/cc-isolated.sh:1009-1016`, `L/iso.log` (ok 8, 15, 17, 19, 22)

---

## Claim 5: decision-log row 96

**Location:** `docs/decisions/log.md:119`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both pattern matches, the comment-only qualifier, "a self-merge could change it" under main's pattern, and the reason for the trailer choice; does not establish that the rule is in force before a release installs this gate.
**Legibility-target:** for-orchestrator-synthesis

- `GATE_CODE` has `(build-loop|cc-mod-check|d6|dev-cycle|questions)` (`scripts/lib/dev-cycle-read.sh:1065`). `enforcement` ends `|^scripts/cc-mod-check\.sh$` (`hooks/live-verify-gate.sh:119`).
- Main's `GATE_CODE` lacks the path.
- `--probe-only` runs `/opt/claude-workflows/scripts/cc-mod-check.sh` through `devcontainer exec` (`devcontainer-config/cc-isolated.sh:749`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`, `hooks/live-verify-gate.sh:119`, `devcontainer-config/cc-isolated.sh:749`, `L/hook.log`, `L/check.log`

---

## Claim 6: the plan's approach, project state, and its other test rows

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:5-27`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "PATHS' nine" gaining a pin, the two hand-kept comments, "the paste's count is PATHS + 3", merges f54d2405 and df82044d, and the test rows other than Scan; does not establish the line or context estimates.
**Legibility-target:** for-orchestrator-synthesis

- The new pin is `"…after all twelve checks counted (the ${q}cd$q, the tip, PATHS' nine and the installer)"` (`test/scripts/build-loop-orchestrator.bats:786`).
- The count is computed as PATHS plus `install.sh` plus 2: `L="$P devcontainer-config/install.sh"; n=$(( $(wc -w <<<"$L") + 2 ))`. That is 9 + 3 = 12.
- Both merges exist with the subjects the doc implies.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:639-640`, `test/scripts/build-loop-orchestrator.bats:786`, `L/orch.log`, `L/hook.log`, `L/check.log`

---

## Claim 7: "Scan | lists a commit to the script with no trailer"

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the new scan case exercises; does not suggest the scan misses a commit with no trailer at all, which older cases cover for other enforcement files.
**Legibility-target:** for-author

The listed commit does carry a trailer, of the wrong kind: `change $'x\n\nHost-tool-tested: no' scripts/cc-mod-check.sh` (`test/scripts/live-verify-trailer-scan.bats:77`), expected as `missing $SHA Live-verified scripts/cc-mod-check.sh`. Precise wording: "lists a commit to the script with no `Live-verified:` trailer". This is the loop's own record and nothing acts on it.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:75-79`, `L/scan.log`

---

## Claim 8: the pre-mortem's bypass-family table and its closing sentence

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:12-25`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's stated mechanism; does not establish that the list of families is exhaustive.
**Legibility-target:** for-orchestrator-synthesis

- **Other case:** the hook probe gave exit 0. The merge gate tests lower-cased paths: `[[ ! "${lps[$i]}" =~ $GATE_CODE ]] || gc=1` (`scripts/build-loop.sh:1955`).
- **Rename, delete, symlink, mode change:** exit 2 each, with the old path listed.
- **Change made elsewhere:** `Dockerfile` and `cc-isolated.sh` are in `enforcement` and not in `GATE_CODE`. There is a precedent: df82044d is a "(build-loop self-merge)" that changed `devcontainer-config/cc-isolated.sh`.
- **Helper file:** the script sources nothing (paraphrased — no quote available because the claim covers absence of code; whole file read).
- **Commit the hook does not see:** `git -C` from a non-repository directory gave exit 0. **Shebang:** a shebang-only edit gave exit 0.
- **Old image:** `/opt/claude-workflows/scripts/lib/dev-cycle-read.sh:1064` still has `(build-loop|d6|dev-cycle|questions)`.

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `scripts/build-loop.sh:1955`, `L/hookp.log`

---

## Claim 9: failure narratives 1 to 3 (count left at 11; pattern on its own line)

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:29-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paste's behaviour with the count at 11 and at 12, and the guards named; the scan's refusal of a second pattern line was read, and is exercised only by the suite's existing cases, not by a probe of this exact edit.
**Legibility-target:** for-orchestrator-synthesis

| Count in the paste | All paths agree | Only the mod check differs |
|---|---|---|
| 12 (shipped) | installs, exit 0 | "11 of 12 checks passed", no install, exit 1 |
| 11 (the slip) | "12 of 11 checks passed", exit 1 | **installs**, exit 0 |

Both narratives happen exactly as written. For narrative 3, the scan dies on any line that names the pattern in an unmodelled form: `die "line $n of $HOOK at $2 $1 names $name in a way the scan does not model …"` in `patterns()`.

**Evidence:** `skills/dev-cycle/SKILL.md:326`, `scripts/live-verify-trailer-scan.sh` (`patterns()`), `L/pastep.log`, `L/orch.log`, `L/scan.log`

---

## Claim 10: "One that wrongly passes may not show (the build's `--control` run catches one that calls a mod refused when it loaded)"

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which wrongly-passing scripts `--control` catches, shown with the suite's stub in "every mod loads" mode; does not establish anything about the shipped script, which correctly exits 3 there.
**Legibility-target:** for-author

The parenthesis holds only when the flaw is in the code both runs share (`judge()` and the loop after it). I ran two mutated copies with every mod loading:

| Mutation | Plain run | `--control` run |
|---|---|---|
| Shared judging reads a loaded mod as left out | "refused all four planted mods", exit 0 | "refused planted mods", exit 3: **caught** |
| Only the plain branch's `if [ -n "$ran" ]` (`scripts/cc-mod-check.sh:142`) is lost | "refused all four planted mods", exit 0 | "loaded all four planted mods", exit 0: **not caught** |

Precise version: "`--control` catches one whose shared judging calls a loaded mod refused; a flaw in the plain run's own branch does not show". The sentence's main clause ("may not show") and its conclusion (the owner's merge entry is the guard) stand. The last commit wrote this parenthesis.

**Evidence:** `scripts/cc-mod-check.sh:112-160`, `L/mutp.log`

---

## Claim 11: the research doc's "What exists" section

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:10-25`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the readers of `GATE_CODE`, the named search (repeated) and its table of copies with their earlier pins, the scan's two reading points, where the script runs, and how it is hashed; does not establish copies inside the excluded directories.
**Legibility-target:** for-orchestrator-synthesis

- Readers: the floor `elif [[ "$lp" =~ $GATE_CODE ]]` (`scripts/lib/dev-cycle-read.sh:1097`), the heading (`scripts/build-loop.sh:1955`), in-cycle fixes (`:2945`), and the closing line (`:3045`).
- The repeated search found no further copy of the pattern's value. The other hits name single files or the variable only (paraphrased — no quote available because the claim covers absence of matching grep results).
- On main, the test pinned "all eleven checks counted" and not "PATHS' eight", as the table says.
- Hashing: `CLAUDE_HOME_SRC=(… hooks scripts)` (`devcontainer-config/install.sh:146`) and the `find claude-home` walk in `enforcement_files()`.

**Evidence:** `scripts/build-loop.sh:1955`, `scripts/build-loop.sh:2945`, `scripts/build-loop.sh:3045`, `devcontainer-config/install.sh:146`, `devcontainer-config/Dockerfile:563`, `devcontainer-config/Dockerfile:570`

---

## Claim 12: "It is the heading the tool prints for step 6, the only text in that step that names the probe"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:45`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the text of step 6 in `cc-verify.sh`; does not affect the choice to change the heading, which holds.
**Legibility-target:** for-author

The next line also prints a text that names the option: `die "--probe-only failed (above)."` (`devcontainer-config/cc-verify.sh:323`). Precise version: "the only text in that step that says what the probe does". This is the loop's own record. Confidence is medium because "names the probe" can be read that way already.

**Evidence:** `devcontainer-config/cc-verify.sh:322-323`

---

## Claim 13: the research doc's design table facts, invariants, prior art and gotchas

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:27-66`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the factual statements; does not establish the design judgments, or "no other hit bears on this change", which is an opinion about the grep's hits.
**Legibility-target:** for-orchestrator-synthesis

- **Host-tool pin (candidate B):** the test "the hook's host_tools regex names exactly host_tool_files, no more" (`test/hooks/live-verify-gate.bats:433`).
- **Digest unchanged:** the test blanks both values with `sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/"`, and it passes with the old digest.
- **Prior art:** 6977b1a4 added the two scan files to `GATE_CODE`, and its first parent's `host_tools` already listed both.
- **`--help`:** prints the header (`L/helpp.log`, exit 0).
- **"The commits here carry their trailers anyway":** only a3f42d18 touches gated files, and it carries both trailers.
- FP-153 and FP-192 read as described. Every path under "Files read" exists.

**Evidence:** `test/hooks/live-verify-gate.bats:433-442`, `test/scripts/live-verify-trailer-scan.bats:302`, `docs/failure-patterns.md:296`, `docs/failure-patterns.md:335`, `L/scan.log`, `L/helpp.log`

---

## Claim 14: "For the dev cycle" (what is owed, Q-387's next reading, what is still open)

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:100-105`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the predicted scan output from cursor 09bb6e06 on a simulated merge of HEAD into today's main, the lines that call the check, and Q-511's text; does not establish output after other branches land first, or that the owed live runs will pass.
**Legibility-target:** for-orchestrator-synthesis

- The simulated scan printed the fourth note ("the hook's patterns differ between the cursor and the tip") and `commits=15 missing=0`, exit 0.
- All three older commits to the script are before 09bb6e06, which is the latest cursor (`docs/working/watching.md:250`).
- The uncovered calling lines are two in the Dockerfile (`:563`, `:570`) and one in `cc-isolated.sh` (`:749`), as stated.
- Q-511 asks for `cc-isolated --probe-only ~/claude-workflows` at the next release.

**Evidence:** `docs/working/watching.md:250`, `docs/working/watching.md:366-376`, `L/scanp.log`

---

## Claim 15: both guides' trailer sentences

**Location:** `guides/cc-isolated-usage.md:1075-1081`, `guides/devcontainer-setup.md:287-291`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `install.sh` and `scripts/cc-mod-check.sh` being gated and the comment-only exemption; does not establish that every such commit is seen, which both guides say next to these sentences.
**Legibility-target:** for-orchestrator-synthesis

The pattern holds `install\.sh$` and `^scripts/cc-mod-check\.sh$` (`hooks/live-verify-gate.sh:119`). Probe and suite results are as in claim 2.

**Evidence:** `hooks/live-verify-gate.sh:119`, `L/hookp.log`, `L/hook.log`

---

## Claim 16: "Seen to pass: on 2026-12-23, in the image built from 09bb6e06 with Claude Code 2.1.357 …"

**Location:** `guides/devcontainer-setup.md:212-215`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers agreement with the recorded observations in watch Q-494, and a fresh pass of the plain check in this container; does not reproduce the original 2.1.357 run or the logged-in session, which rest on that record alone.
**Legibility-target:** for-orchestrator-synthesis

- Q-494 records: "`cc-mod-check.sh` printed "refused all four planted mods (3 s)" with exit 0; a logged-in session started with a planted mod logged "hooks module left out by cc-plugin-sec-default" for it, and the mod left no marker file" (`docs/working/watching.md:464`).
- This container's payload manifest reads `commit=09bb6e068d22370a1af5e0b41277464e21595304`.
- I ran the branch's script here at 20:50:41 PST: "claude 2.1.358 refused all four planted mods (1 s)", exit 0. Claude Code is now 2.1.358 here, not 2.1.357.

**Evidence:** `docs/working/watching.md:462-471`, `L/realp.log`

---

## Claim 17: the staged-copy sentence, the unit-layer step, and the `judge()` commit sentence

**Location:** `guides/devcontainer-setup.md:327-328`, `guides/devcontainer-setup.md:351-354`, `guides/devcontainer-setup.md:452-454`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the staging path, the named suite existing and passing, and the trailer being required for a `judge()` fix; does not establish an install run on a host.
**Legibility-target:** for-orchestrator-synthesis

`scripts` is in `CLAUDE_HOME_SRC` (`devcontainer-config/install.sh:146`), and `claude-home` is hashed file by file. `test/scripts/cc-mod-check.bats` passes 21 of 21. A `judge()` fix changes non-comment lines of a gated file, so the hook asks for `Live-verified:`.

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:146`, `L/modcheck.log`, `L/hookp.log`

---

## Claim 18: the hook's header and pattern comments

**Location:** `hooks/live-verify-gate.sh:13-16`, `hooks/live-verify-gate.sh:112-126`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what is gated, by which trailer and why, the anchoring sentence, and renames, deletions, mode changes and comment-only changes; does not establish coverage of commits listed under "WHICH COMMITS IT SEES".
**Legibility-target:** for-orchestrator-synthesis

- **"Not end-anchored, like most of `enforcement`":** in `enforcement` only `install\.sh$` and `cc-mod-check\.sh$` are end-anchored. Probe: `cc-push.sh.orig` and `Dockerfile.orig` are gated (exit 2); `install.sh.orig` and `cc-mod-check.sh.orig` are not (exit 0).
- **"which that function lists only as an installed copy under claude-home/":** matches `enforcement_files()`, whose only route to the script is `find claude-home`.
- **The scan reads the changed pattern:** the set line keeps the modelled form, and the new case passes.

**Evidence:** `hooks/live-verify-gate.sh:119`, `hooks/live-verify-gate.sh:127`, `devcontainer-config/cc-isolated.sh` (`enforcement_files()`), `L/hookp.log`, `L/scan.log`

---

## Claim 19: every copy of the gate-code list, and the counts 12, twelve and nine

**Location:** `scripts/lib/dev-cycle-read.sh:1053-1065`, `scripts/build-loop.sh:572-577`, `skills/dev-cycle/SKILL.md:306`, `skills/dev-cycle/SKILL.md:326-332`, `skills/dev-cycle/SKILL.md:932`, `test/scripts/build-loop-orchestrator.bats:639-640`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement of all copies and counts at HEAD; does not establish that the two comments stay in step, since no test pins them.
**Legibility-target:** for-orchestrator-synthesis

- PATHS has 9 entries, each matched by `GATE_CODE`, and the pattern has no alternative that PATHS lacks.
- The step 7 rule equals `GATE_CODE` byte for byte (test at `:931`).
- The paste reads `case "$n" in 12)` and `$n of 12 checks`. The prose reads "all twelve checks" and "PATHS' nine". 9 + the `cd` + the tip + the installer = 12.
- The `build-loop.sh` header and the lib comment both name `cc-mod-check.sh` beside the other entries.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:636-644`, `test/scripts/build-loop-orchestrator.bats:931-936`, `L/orch.log`, `L/pastep.log`

---

## Claim 20: "The launcher … runs it plain before each session and on --probe-only, and a non-zero exit stops the launch"; "the image build and every launch go on only when it passes"

**Location:** `scripts/cc-mod-check.sh:11-15`, `scripts/lib/dev-cycle-read.sh:1061`
**Type:** Architectural / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both launcher paths with a stubbed CLI and the two Dockerfile `RUN` lines by reading; does not establish how the real `devcontainer exec` returns a failing status (Q-511 states this residue too), or a real image build.
**Legibility-target:** for-orchestrator-synthesis

- `probe_mods` runs the script with no argument, returns 0 only on `[ "$rc" -eq 0 ]`, and otherwise ends in `return 1`.
- In `main`, `finish_probe "$ws" "${dc[@]}"` (`devcontainer-config/cc-isolated.sh:1050`) comes before the only `devcontainer exec … claude`, under `set -e`.
- The build lines are `RUN …/cc-mod-check.sh --control` (`devcontainer-config/Dockerfile:563`) and `RUN …/cc-mod-check.sh` (`:570`).

**Evidence:** `devcontainer-config/cc-isolated.sh:745-775`, `devcontainer-config/cc-isolated.sh:1009-1050`, `L/iso.log` (ok 14-24)

---

## Claim 21: mechanic 7's description of the two regexes

**Location:** `skills/code-review/SKILL.md:763-767`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the regexes mirroring the two launcher functions "plus `install.sh` and `scripts/cc-mod-check.sh`"; does not establish that a review run applies the mechanic.
**Legibility-target:** for-orchestrator-synthesis

`enforcement` holds the six named files and `egress/` from `enforcement_files()`, plus exactly those two extras (`hooks/live-verify-gate.sh:119`). `projects/*.profile` and `claude-home/` have no tracked repo path.

**Evidence:** `hooks/live-verify-gate.sh:119`, `devcontainer-config/cc-isolated.sh` (`enforcement_files()`, `host_tool_files()`)

---

## Claim 22: "the installer runs only after all twelve checks counted"

**Location:** `skills/dev-cycle/SKILL.md:326-335`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paste with a stub installer: all agree, only the mod check differs, off the tip, failed reads, and broken lines; does not establish a run against the real installer.
**Legibility-target:** for-orchestrator-synthesis

The test that shows it is "SKILL.md step 0.1's release paste installs from a checkout at main's tip and refuses …" in `test/scripts/build-loop-orchestrator.bats`. Its loop `for p in $L; do … both "$R" "$M" nope "$(stale "$p" "$M")"` changes each path alone, the mod check included, and `nope` requires exit 1, the exact refusal text and no install. My own probe agrees (table in claim 9).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:678-778`, `L/orch.log`, `L/pastep.log`

---

## Claim 23: names and comments of the new and changed tests

**Location:** `test/hooks/live-verify-gate.bats:195-230`, `test/scripts/build-loop-check.bats:274`, `test/scripts/build-loop-check.bats:284`, `test/scripts/build-loop-merge.bats:371`, `test/scripts/live-verify-trailer-scan.bats:75-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each title and comment against its body, and all of them passing at HEAD; does not establish that each case fails without the change, which I did not re-run by mutation.
**Legibility-target:** for-orchestrator-synthesis

"A comment-only edit needs no trailer; a changed exit status does" and "Moved to an ungated name, it is still gated" both match the asserted statuses (0, 2, 2). The neighbours case stages `.orig`, another script and the suite, and expects 0.

**Evidence:** `L/hook.log`, `L/check.log`, `L/merge.log`, `L/scan.log`

---

## Claim 24: the commit messages, trailers and counts

**Location:** commits a3f42d18, 61321382, f351b14c, 60b48d72
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the described changes, trailers, row IDs, "119 code lines", four declined findings and "wording only"; "no red" is checked against the saved rubric, not by redoing those passes.
**Legibility-target:** for-orchestrator-synthesis

- **a3f42d18:** the only commit touching gated files; it carries `Live-verified: no` and `Host-tool-tested: no`. Its changes to `cc-verify.sh` are the one heading.
- **61321382:** `git diff --numstat` to it outside `docs/` gives 89 + 30 = 119. It adds 4 override-log rows (C6 to C9). Its two README names are `cc-verify.sh` and `cc-first-open.sh`.
- **f351b14c:** the rubric records the same single finding.
- **60b48d72:** outside `docs/` it changes the README, one guide and one hook comment. The rubric reads "Fact-check runs: 1, 3" and holds rows A7, A8, C10 and C11.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md:2`, `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md:26-47` (diff facts paraphrased — no quote available because they come from `git show --stat` and `--numstat` output)

---

## Claim 25: "the one finding of the fix-drift check on 60b48d72 that concerns this branch's text; its other two rows question references in saved critic reports"

**Location:** commit 68b55621
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the description of that check's output only; the commit's own change (one sentence in the pre-mortem) matches its subject.
**Legibility-target:** for-orchestrator-synthesis

The fix-drift output is not in the repo, and the rubric stops at the check on pass 1's fixes. Verifying it needs that check's saved output.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md:99`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 10** (`docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:32`): `--control` catches a wrong "refused" only when the flaw is in the shared judging. A flaw in the plain run's own branch passes both runs.
- **Claim 7** (`docs/working/plan-2026-12-23-mod-check-gate-code.md:27`): say "with no `Live-verified:` trailer"; the tested commit carries the other kind.
- **Claim 12** (`docs/working/research-2026-12-23-mod-check-gate-code.md:45`): the `die "--probe-only failed (above)."` line also names the probe option.

### Unverifiable
- **Claim 25** (commit 68b55621): needs the fix-drift check's saved output.

## Goal-Alignment Note

- **Success criterion restated:** a complete report in the code-fact-check schema, with every checkable claim in the diff verdicted, to support landing feat/mod-check-gate-code after a clean review.
- **Answered:** all seven areas you listed. There is no Incorrect or Stale claim. The three Mostly accurate ones are all in this loop's own working docs; none is in code, tests, guides, the README or a skill.
- **Out of scope:** real Docker builds, a real `cc-isolated` launch or `cc-verify` run (no Docker here; the owed live check is Q-511), re-running new tests by mutation, and the saved review reports' own text.
- **Escalate:** nothing blocks landing on factual grounds. Two process notes:
  - **Shared probe folder:** I kept my probe path in `p3/dir.txt`, and another run working in `p3/` overwrote it. My first probes therefore ran in that run's directory, `p3/UXhQt4`. I confirmed by creation time and contents that six items were mine (`hk`, `rel`, `mut`, `norepo`, `probes.log`, `mut.log`), deleted only those, and reran everything in my own directory. That run's `repo`, `extra`, `logs` and `tmp` were not deleted. If its results look odd around 20:49 PST, this is a possible cause. `p3/dir.txt` now holds its path.
  - **Live Claude call:** claim 16 ran the mod check once against the real `claude` here. It is a logged-out session in a temp directory that sends no model request. The worktree is unchanged, and none of my processes is still running.
