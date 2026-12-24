# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-23-mod-check-gate-code`)
**Scope:** branch diff `main...HEAD` (merge base 025837a9), plus the callers, config and consumers that exercise each claim
**Checked:** 2026-12-24 UTC (2026-12-23 local)
**Commit:** a3f42d18
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 29
**Summary:** 21 verified, 7 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Execution provenance:
- `$F` is `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-mod-check-gate-code/fc1`. Every run used clones there, so the worktree was not written.
- `orch.log`, `hook.log`, `scan.log`, `check.log`, `merge.log`, `launch.log`: cwd `$F/clone` (a3f42d18), started 2026-12-24T04:06:47Z, all exit 0. Each log's first lines hold the command, cwd and time.
- `mut.log`: mutations in `$F/mut`, hook probes in `$F/hp`, started 04:08:13Z.
- `sim.log`: simulated merge in `$F/sim`, 04:08:02Z. Its last section (paste) failed because of my own quoting and is superseded by `paste.log`.
- `paste.log`: `bash $F/paste.sh $F`, 04:11:30Z.
- `live.log`: `/opt/claude-workflows/scripts/cc-mod-check.sh`, 04:11:17Z.

`docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern, and the one Incorrect verdict is not a fabricated symbol, so no entry is proposed.

---

## Claim 1: "live ones: `scripts/lite-review.py`, `scripts/cc-mod-check.sh`, `test/skills/generate-reports.bash`"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which tracked files outside `archive/`, `runs/` and `docs/` start `claude -p`; does not establish that each caller meets every other clause of the rule.
**Legibility-target:** for-orchestrator-synthesis

`scripts/cc-mod-check.sh:110` is `run -p hi --tools "" --strict-mcp-config --plugin-dir "$T/flag" …`, and `run()` executes `claude "$@"` (`:96`). The other two are `"claude", "-p",` (`scripts/lite-review.py:247`) and `claude_args=(-p)` (`test/skills/generate-reports.bash:270`). The list is complete: other hits are stubs, lint fixtures or prose (paraphrased — no quote available because the claim covers absence of other callers).

**Evidence:** `scripts/cc-mod-check.sh:89-110`, `scripts/lite-review.py:242-262`, `test/skills/generate-reports.bash:270-333`

---

## Claim 2: "blocks a `git commit` touching a cc-isolated enforcement file (`scripts/cc-mod-check.sh` included) … or a host-only tool (`cc-push.sh`, `cc-exit-scan.sh`, `cc-gitdir.sh`)"

**Location:** `README.md:162`
**Type:** Behavioral / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new parenthesis and the host-tool list; does not establish anything about commits the hook does not see.
**Legibility-target:** for-author

The new part is right (`hook.log`, 47/47). The host-tool list on the same line is short by two. The pattern is `(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)` (`hooks/live-verify-gate.sh:127`). The omission predates this branch, but the branch edits this line.

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `$F/hook.log`

---

## Claim 3: "a container whose hash is not the currently blessed one is rebuilt. When the self-probe and then the mod check pass, this hash is recorded as "verified live""

**Location:** `devcontainer-config/Dockerfile:497`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order probe, mod check, receipt on both launcher paths, with a stubbed `devcontainer`; does not establish behaviour on a real Docker host.
**Legibility-target:** for-orchestrator-synthesis

Both paths call `probe_boundary` and then `finish_probe` (`devcontainer-config/cc-isolated.sh:1013-1014`, `:1030-1050`). `finish_probe` opens `probe_mods "$@" || return 1` then `if ! record_verified_live; then` (`:768-769`), and `record_verified_live` writes `"$CC_CONFIG_HASH"` (`:132`). The rebuild is `if ! container_config_matches "${dc[@]}"; then … devcontainer up --remove-existing-container` (`:1023-1025`).

**Evidence:** `devcontainer-config/cc-isolated.sh:127-133`, `:745-775`, `:1008-1050`, `$F/launch.log` (16/16)

---

## Claim 4: "6. --probe-only: build, boot, self-probe and mod-check the staged config"

**Location:** `devcontainer-config/cc-verify.sh:322`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the command under the heading does through the launcher; does not establish that a real cc-verify run passes.
**Legibility-target:** for-orchestrator-synthesis

The next line runs `"$LAUNCHER" --probe-only "$WS"` (`devcontainer-config/cc-verify.sh:323`). That path runs `devcontainer up --remove-existing-container`, `probe_boundary`, `finish_probe` (`devcontainer-config/cc-isolated.sh:1012-1014`).

**Evidence:** `devcontainer-config/cc-verify.sh:322-326`, `devcontainer-config/cc-isolated.sh:1009-1016`

---

## Claim 5: "a change to it needs a merge-gate entry the owner answers, a release, and a `Live-verified:` trailer … Its exit status decides whether the image build and every `cc-isolated` launch go on, yet a self-merge could change it."

**Location:** `docs/decisions/log.md:119`
**Type:** Behavioral / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both patterns, the exit-status claim and the old floor; does not establish an end-to-end self-merge of the script under the old gate.
**Legibility-target:** for-author

Both patterns match. The base commit's `GATE_CODE` and `truthrule` do not match the script, so the old floor passed it (`sim.log`). Missing qualifier: a comment-only change needs no trailer. The hook says "a change confined to comment and blank lines is let through" (`hooks/live-verify-gate.sh:34`), and the new test asserts it. Row 95 carries this qualifier ("changes more than comments"); row 96 does not.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`, `hooks/live-verify-gate.sh:32-41`, `test/hooks/live-verify-gate.bats:209-213`, `$F/sim.log`

---

## Claim 6: "Every copy, count and prose list follows, and tests pin the copies that had no pin."

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:9`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the second half, about pins (every copy was indeed updated); does not establish that the unpinned copies ought to be pinned.
**Legibility-target:** for-author

The research doc lists three unpinned items: "PATHS' eight", the `scripts/build-loop.sh` header paragraph, and the comment above `GATE_CODE`. Only the first gained a pin (`test/scripts/build-loop-orchestrator.bats:786`). I removed `cc-mod-check.sh, ` from the header at `scripts/build-loop.sh:575`, and all 76 orchestrator cases still passed (`mut.log`). No test reads the comment above `GATE_CODE` either (paraphrased — no quote available because the claim covers absence of a test). Precise version: "a test now pins PATHS' nine; the two prose copies stay unpinned."

**Evidence:** `docs/working/research-2026-12-23-mod-check-gate-code.md:13-20`, `scripts/build-loop.sh:572-577`, `$F/mut.log`

---

## Claim 7: "the paste's count is PATHS + 3" and the rest of the test specification table

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five rows against the tests that exist; does not establish coverage beyond those rows.
**Legibility-target:** for-orchestrator-synthesis

PATHS has 9 words, and the test computes `L="$P devcontainer-config/install.sh"; n=$(( $(wc -w <<<"$L") + 2 ))` (`test/scripts/build-loop-orchestrator.bats:692`), which gives 12. Each row has a passing case.

**Evidence:** `$F/orch.log`, `$F/hook.log`, `$F/scan.log`, `$F/check.log`, `$F/merge.log`

---

## Claim 8: Bypass table, the rows on letter case, rename/delete/symlink, helper files, tests, `git -C`, shebang and old image

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these seven "Covered?" cells as worded; the Dockerfile/launcher and copies rows are Claims 9 and 10; does not establish that the table names every family.
**Legibility-target:** for-orchestrator-synthesis

- Hook probes: symlink, deletion and mode change each exit 2; a shebang-only change and `Scripts/CC-Mod-Check.sh` each exit 0, as the table says. The bats case covers the rename.
- The gate lower-cases paths and lists with `diff-tree -r --no-renames` (`scripts/build-loop.sh:1916`).
- The script has no `source` line, and no test file is in either pattern (paraphrased — no quote available because these cover absence of code).
- `git -C DIR commit` as a known gap matches Q-379 `[1]`, "Leave it, say so, watch".

**Evidence:** `$F/mut.log`, `hooks/live-verify-gate.sh:56-87`, `:102-108`, `:150-153`, `scripts/build-loop.sh:1915-1955`, `docs/working/questions-archive.md:10961`

---

## Claim 9: "By the trailer only: both files were already in `enforcement`. Neither is in `GATE_CODE`, so a self-merge can still land such a change."

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:17`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook pattern, `GATE_CODE`, `truthrule` and this repo's never-list; does not establish an end-to-end self-merge, which also needs the path on the brief's `Paths:` line.
**Legibility-target:** for-orchestrator-synthesis

`enforcement` holds `Dockerfile` and `cc-isolated\.sh` (`hooks/live-verify-gate.sh:119`). The new lib reports "neither" gate nor truth for both lower-cased paths (`paste.log`). The never-list is `Self-merge never: workflows/` (`docs/dev-cycle.md:11`).

**Evidence:** `$F/paste.log`, `scripts/build-loop.sh:1706-1718`, `scripts/lib/dev-cycle-read.sh:1090-1108`

---

## Claim 10: "Only one of the copies updated | Yes. Tests hold the skill's copies and the paste's count to the lib's pattern"

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:22`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill's PATHS line, count, prose count and heading rule; does not establish any guard on the `build-loop.sh` header or the lib comment.
**Legibility-target:** for-author

The second sentence is exact: count 11 and "PATHS' eight" each turned a case red. The bare "Yes" is too wide, because the `build-loop.sh` header copy can drift with the orchestrator suite green (Claim 6). Precise version: "Yes for the skill's copies; the two prose copies are not held."

**Evidence:** `$F/mut.log`, `test/scripts/build-loop-orchestrator.bats:637-644`, `:690-693`, `:786`, `:931-935`

---

## Claim 11: Narratives 1 and 2: with the count left at 11, twelve passes refuse, and "one failing check makes exactly 11"

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and both guards; does not establish the plausibility ratings.
**Legibility-target:** for-orchestrator-synthesis

I ran the skill's own paste with a stub installer:

| Count in the paste | All agree | Only the mod check changed |
|---|---|---|
| 11 | `12 of 11 checks passed`, exit 1 | `INSTALLED`, exit 0 |
| 12 | `INSTALLED`, exit 0 | `11 of 12 checks passed`, exit 1 |

The guard exists: the test loops `for p in $L` and expects a refusal with no install.

**Evidence:** `$F/paste.log`, `test/scripts/build-loop-orchestrator.bats:690-735`

---

## Claim 12: "`scripts/build-loop.sh` reads it for the self-merge floor (`floor`), for the heading an approved merge needs (`merge-gate-…`), for in-cycle fixes, and to check a closing line"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all code readers of the variable; does not establish the behaviour of each reader beyond the match.
**Legibility-target:** for-orchestrator-synthesis

The four readers:
- Floor: `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate` (`scripts/lib/dev-cycle-read.sh:1097`), called from `srules` (`scripts/build-loop.sh:1709`).
- Heading: `gc=1` (`scripts/build-loop.sh:1955`), used at `:1992`.
- In-cycle fix: `:2945`.
- Closing line: `:3045`.

**Evidence:** `scripts/build-loop.sh:1709`, `:1955`, `:1992`, `:2945`, `:3045`

---

## Claim 13: The search and the table of copies

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers copies of the full list at the base commit, and each "pinned before" cell; does not establish that partial lists are named (one is, below).
**Legibility-target:** for-orchestrator-synthesis

I re-ran the search on the base tree and on HEAD, then searched again for other lists naming `d6.sh` and for "gate code" in prose. No full copy is missing. The search terms do not reach one partial list, the `refuse=(…)` array in `test/scripts/build-loop-check.bats:274`; the table does not name it, but the branch updated it. `docs/constraints.md:4` says only "added to GATE_CODE", as claimed. `git-exec-state.bats:280` reads the lib's pattern at run time.

**Evidence:** base tree `$F/base`, `test/scripts/build-loop-check.bats:271-285`, `test/scripts/git-exec-state.bats:275-291`, `docs/constraints.md:4`

---

## Claim 14: "Where the script runs", "How it is hashed", and the hook's two pattern lines

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two build runs, the launcher runs, the staging and hashing path and the scan's two reads; does not establish a real build.
**Legibility-target:** for-orchestrator-synthesis

- The Dockerfile has `RUN …/cc-mod-check.sh --control` (`:563`) and `RUN …/cc-mod-check.sh` (`:570`).
- `install.sh:146` stages `scripts` in `CLAUDE_HOME_SRC`.
- `enforcement_files()` ends `find claude-home \( -type f -o -type l \)` (`devcontainer-config/cc-isolated.sh:167`).
- The scan calls `patterns "$TIP" …` and `patterns "$CUR" …`.

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/install.sh:146`, `devcontainer-config/cc-isolated.sh:146-169`, `scripts/live-verify-trailer-scan.sh:171-176`

---

## Claim 15: Facts in the divergent-design table (candidates A, B and E)

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:32`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the factual clauses; does not establish the pruning judgments.
**Legibility-target:** for-orchestrator-synthesis

- A: `--probe-only` runs the script and records a pass (Claim 3).
- B: "No live probe can exercise them" is the hook's own reason for that trailer (`hooks/live-verify-gate.sh:121-122`), and the test "the hook's host_tools regex names exactly host_tool_files, no more" ties the two lists.
- E: `enforcement_files()` starts at `cfg="$(config_dir)"`, where scripts sit under `claude-home/`.

**Evidence:** `hooks/live-verify-gate.sh:120-127`, `test/hooks/live-verify-gate.bats:433-442`, `devcontainer-config/cc-isolated.sh:146-169`

---

## Claim 16: "It is the heading the tool prints for step 6, the only text there that names the probe"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:45`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `cc-verify.sh` only; does not establish what the brief's author meant by "a comment".
**Legibility-target:** for-author

This is true of step 6 but not of the file. A comment at `devcontainer-config/cc-verify.sh:102-104` also names it: "a postStartCommand that drops the firewall is the probe's to catch". That comment is about the firewall probe, so choosing the heading still holds.

**Evidence:** `devcontainer-config/cc-verify.sh:102-104`, `:322-323`

---

## Claim 17: "The digest … blanks both pattern values, so a pattern-only change leaves it as it is."

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this change's effect on the pinned digest; does not establish that the digest catches a wrong pattern (it cannot, by design).
**Legibility-target:** for-orchestrator-synthesis

The test strips comment lines and applies `s/^(enforcement|host_tools)='[^']*'$/\1=''/` before hashing (`test/scripts/live-verify-trailer-scan.bats:301`). The digest literal is unchanged and the suite passes (22/22).

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:293-303`, `$F/scan.log`

---

## Claim 18: "`cc-exit-scan.sh` and `cc-gitdir.sh` joined the same lists in merge 6977b1a4"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:57`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what that merge changed in the lists; does not establish the earlier history of `cc-exit-scan.sh`.
**Legibility-target:** for-author

The merge added both files to `GATE_CODE` and its copies only. It changed nothing under `hooks/`. The hook already named `cc-gitdir.sh` in 9133e23f (2026-09-27) and 7d25ea12 (2026-10-14), and in the `host_tools` list, not `enforcement`. Precise version: "joined `GATE_CODE` and its copies in 6977b1a4; they were already host tools."

**Evidence:** `git diff 6977b1a4^1 6977b1a4 -- hooks scripts/lib/dev-cycle-read.sh`, `docs/decisions/log.md:118`

---

## Claim 19: "This merge changes gate code (`scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/`) … the gate that runs is the old one: it would still self-merge a change to `scripts/cc-mod-check.sh`."

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:101`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which changed paths the old gate counts, and that the old floor passes the script; does not establish an actual merge.
**Legibility-target:** for-author

The conclusion holds, but the parenthesis is one short. Against the old `GATE_CODE`, the branch changes three gate paths: `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh` and `skills/dev-cycle/SKILL.md` (`sim.log`).

**Evidence:** `$F/sim.log`

---

## Claim 20: Q-511 already asks for the run; Q-387's next reading prints a fourth note once; "The older commits to the script all lie before the current cursor, 09bb6e06"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:102`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a simulated merge onto main at ab8dabce; does not establish readings if another branch changes the hook first.
**Legibility-target:** for-orchestrator-synthesis

- Q-511 asks for `cc-isolated --probe-only ~/claude-workflows` (`docs/working/watching.md:373`).
- The scan from 09bb6e06 after the simulated merge printed "note: the hook's patterns differ between the cursor and the tip" and `missing=0`. A second reading from the new tip printed three notes.
- The three commits to the script on main (c819b753, a297e7fe, 4365118b) are all ancestors of 09bb6e06.
- 09bb6e06 is the latest `next-cursor`, on this branch and on main.

**Evidence:** `$F/sim.log`, `docs/working/watching.md:250`, `:366-376`, `scripts/live-verify-trailer-scan.sh:231`

---

## Claim 21: "any manifest-hashed file under `devcontainer-config/`, `install.sh` there, or `scripts/cc-mod-check.sh` is blocked unless its message carries a `Live-verified:` trailer"

**Location:** `guides/cc-isolated-usage.md:1076`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sentence and its twin at `guides/devcontainer-setup.md:287-290`; does not establish the "known gaps" text that follows, which was only read.
**Legibility-target:** for-author

The three-part file set is exactly the pattern. Neither passage says that comment-only changes pass without a trailer, which the hook allows (`hooks/live-verify-gate.sh:32-41`) and the new test asserts. That omission predates the branch.

**Evidence:** `hooks/live-verify-gate.sh:119`, `test/hooks/live-verify-gate.bats:141-190`, `$F/hook.log`

---

## Claim 22: "Seen to pass: on 2026-12-23, in the image built from 09bb6e06 with Claude Code 2.1.357, the script printed "refused all four planted mods". A logged-in session there logged a planted mod as left out and did not run it"

**Location:** `guides/devcontainer-setup.md:212`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with watch Q-494, plus a repeat of the first observation; does not independently establish the logged-in session, for which the watch's line is the only record.
**Legibility-target:** for-orchestrator-synthesis

Q-494's closing line (`docs/working/watching.md:464`) states both observations in the same terms. This session runs in that image (`.manifest`: `commit=09bb6e06…`) with 2.1.357. The image's script printed `claude 2.1.357 refused all four planted mods (1 s)` and exited 0.

**Evidence:** `docs/working/watching.md:462-471`, `$F/live.log`

---

## Claim 23: "which that function lists only as an installed copy under claude-home/ … `cc-isolated --probe-only` runs it in the container", and the reworded "WHAT IT ENFORCES"

**Location:** `hooks/live-verify-gate.sh:115`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's new comments against the launcher; does not establish that a probe exercises an uninstalled edit (it runs the image's copy, so a release comes first).
**Legibility-target:** for-orchestrator-synthesis

`enforcement_files()` echoes six fixed names, the egress and profile globs, and the `claude-home` walk; no `scripts/` path appears otherwise. `probe_mods` runs `devcontainer exec "$@" /opt/claude-workflows/scripts/cc-mod-check.sh` (`devcontainer-config/cc-isolated.sh:749`), and the `--probe-only` branch reaches it through `finish_probe` (`:1014`).

**Evidence:** `devcontainer-config/cc-isolated.sh:146-169`, `:745-775`, `:1009-1016`, `$F/launch.log`

---

## Claim 24: "scripts/build-loop.sh, cc-mod-check.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:575`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header list against `GATE_CODE`; does not establish that a test holds them together (none does, Claim 6).
**Legibility-target:** for-orchestrator-synthesis

It names each alternative of `^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$` (`scripts/lib/dev-cycle-read.sh:1065`), no more and no fewer.

**Evidence:** `scripts/build-loop.sh:572-577`, `scripts/lib/dev-cycle-read.sh:1065`

---

## Claim 25: "The launcher … runs it plain before each session and on --probe-only, and a non-zero exit stops the launch."

**Location:** `scripts/cc-mod-check.sh:12`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path in `cc-isolated.sh` that starts `claude`, with a stubbed CLI; does not cover a session started by a bare `devcontainer exec … claude`, which is not a launch.
**Legibility-target:** for-orchestrator-synthesis

The script is called with no argument (`devcontainer-config/cc-isolated.sh:749`). Any non-zero status reaches `return 1` (`:763`), and under `set -euo pipefail` the bare `finish_probe` call ends `main`. The single `claude` start (`:1058`) comes after that call (`:1050`). Bats cases cover a loaded mod, a "cannot tell", a missing script and an unrunnable one.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-775`, `:1008-1058`, `$F/launch.log`

---

## Claim 26: "scripts/cc-mod-check.sh because the image build and every launch go on only when it passes. All reach a session only from a release"

**Location:** `scripts/lib/dev-cycle-read.sh:1061`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the build lines and all launcher paths; does not establish that a cached image build re-runs the check (each launch does).
**Legibility-target:** for-orchestrator-synthesis

No launch path skips the check. `--bless`, `--list`, `--register` and `--trust-config` exit before a container starts, `--probe-only` ends after `finish_probe`, and the launch path reaches `claude` only past it (Claim 25). Both build runs are `RUN` lines, so a non-zero exit stops the build (`devcontainer-config/Dockerfile:563`, `:570`). The session's copy is the root-owned image payload, which only an install replaces.

**Evidence:** `devcontainer-config/cc-isolated.sh:909-1058`, `devcontainer-config/Dockerfile:563-570`, `$F/launch.log`

---

## Claim 27: "the installer runs only after all twelve checks counted (the `cd`, the tip, PATHS' nine and the installer)", the paste's `12`, the PATHS line, and the heading-rule copy

**Location:** `skills/dev-cycle/SKILL.md:306`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers steps 0.1 and 7 with a stub installer; does not establish the real installer's behaviour.
**Legibility-target:** for-orchestrator-synthesis

1 (cd) + 1 (tip) + 9 (PATHS) + 1 (installer) = 12, and both paste numbers read 12 (`skills/dev-cycle/SKILL.md:326`). The pinning cases pass (5/5). They hold the heading-rule line byte for byte to `GATE_CODE`. Setting the count back to 11, or the prose back to "eight", each fails a case.

**Evidence:** `$F/orch.log`, `$F/mut.log`, `$F/paste.log`, `skills/dev-cycle/SKILL.md:305-334`, `:926-932`

---

## Claim 28: New test names and comments

**Location:** `test/hooks/live-verify-gate.bats:195`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two new hook cases, the scan case and the extended floor, merge and orchestrator cases; does not establish coverage of symlink, mode or deletion for this path (I probed those by hand, Claim 8).
**Legibility-target:** for-orchestrator-synthesis

The tests check what their names say, and they fail without the change:
- Removing the path from the hook turned red "scripts/cc-mod-check.sh is gated by Live-verified…" and "the mod check, gated outside devcontainer-config/, is judged as an enforcement file".
- Restoring the old `GATE_CODE` turned red the floor case and the `merge-gate-STEM` case.
- The comments "A comment-only edit needs no trailer; a changed exit status does" and "Moved to an ungated name, it is still gated" match their assertions (exit 0, 2, 2).

**Evidence:** `$F/mut.log`, `test/hooks/live-verify-gate.bats:195-230`, `test/scripts/live-verify-trailer-scan.bats:75-79`

---

## Claim 29: Commit message of a3f42d18

**Location:** `git show a3f42d18`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every factual sentence in the message; "a self-merge cannot land a change" holds once a release installs the new gate, which the research doc says and the message does not.
**Legibility-target:** for-orchestrator-synthesis

- Gate code, twelve checks, the trailer, the caller list and the unmoved digest are Claims 26, 27, 23, 1 and 17.
- `scripts/live-verify-trailer-scan.sh` is not in the diff.
- The only `cc-verify.sh` change is the `say "6. …"` heading, as the `Host-tool-tested: no` line states.
- Both trailers are at column 0, and the simulated scan accepts the commit (`missing=0`).

**Evidence:** `$F/sim.log`, `git diff main...HEAD -- devcontainer-config/cc-verify.sh`

---

## Claims Requiring Attention

### Incorrect
- **Claim 6** (`docs/working/plan-2026-12-23-mod-check-gate-code.md:9`): says tests pin the copies that had no pin. Only "PATHS' nine" gained one; the `build-loop.sh` header list and the comment above `GATE_CODE` are still unpinned (the header mutation passed 76/76). Reword it, or pin the header.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`README.md:162`): the host-tool list omits `cc-verify.sh` and `cc-first-open.sh` (predates the branch, on an edited line).
- **Claim 5** (`docs/decisions/log.md:119`): add that a comment-only change needs no trailer, as row 95 does.
- **Claim 10** (`docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:22`): "Yes" holds for the skill's copies only; same gap as Claim 6.
- **Claim 16** (`docs/working/research-2026-12-23-mod-check-gate-code.md:45`): a comment at `cc-verify.sh:102-104` also names the probe; say "the only text in step 6".
- **Claim 18** (`docs/working/research-2026-12-23-mod-check-gate-code.md:57`): 6977b1a4 added the two files to `GATE_CODE` and its copies only; they were already host tools.
- **Claim 19** (`docs/working/research-2026-12-23-mod-check-gate-code.md:101`): the gate-code list for this merge omits `scripts/build-loop.sh`.
- **Claim 21** (`guides/cc-isolated-usage.md:1076`, `guides/devcontainer-setup.md:287`): the comment-only exemption is not mentioned (predates the branch).

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion restated:** a complete report in the code-fact-check format on `main...HEAD` at a3f42d18, returned as the final message with no report file written.
- **Answered:** all twelve listed items. No launch path skips the mod check, the twelve-check paste and its pins hold under execution and mutation, and the CLAUDE.md caller list is complete. The one Incorrect claim is a sentence in the plan doc; no code comment, test name or commit-message claim was found wrong.
- **Out of scope:** code quality, whether the unpinned copies should be pinned, and the mod check's own design. A real Docker build or launch was not run; that is the owner's run under watch Q-511 (the mod check's first run at a launch on the owner's machine).
- **Escalate:** nothing needs the owner. The author can fix Claim 6 and the six wording points in docs only.
