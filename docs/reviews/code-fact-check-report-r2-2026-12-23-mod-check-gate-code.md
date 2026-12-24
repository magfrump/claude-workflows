Commit: f351b14c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-mod-check-gate-code (feat/mod-check-gate-code)
**Scope:** `git diff main...HEAD` (main ab8dabce) without this loop's own `docs/reviews/` records, plus the four commit messages
**Checked:** 2026-12-23
**Total claims checked:** 47
**Summary:** 42 verified, 3 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`. No new entry is needed, because nothing was Incorrect.

**Execution runs cited below.** Logs are under `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-mod-check-gate-code/p2/`. All runs used `timeout`. Bats runs had cwd at the worktree, with TMPDIR in the probe dir.

| Run | Command | Exit | UTC time | Log |
|---|---|---|---|---|
| R1 | `bats --jobs 8 FILE`, one run per file: live-verify-gate (47/47), live-verify-trailer-scan (22/22), cc-mod-check (21/21), cc-verify (15/15), git-exec-state (13/13), cc-host-tool-sources (9/9) | 0 each | 2026-12-24T04:24:20Z to 04:26:29Z | `7ARbXB/<file>.log` |
| R2 | `bats -f "step 0.1's\|release paste\|merge-entry slug rule" …/build-loop-orchestrator.bats` (6/6); `-f "merge-gate-STEM-SHA12 when a changed path" …/build-loop-merge.bats` (1/1); `-f floor …/build-loop-check.bats` (9/9) | 0 each | 04:26:30Z to 04:27:21Z | `aVSVaC/{orch,merge,check}.log` |
| R3 | Inline probe script, cwd = a throwaway clone with `main` at f351b14c: real scan, hook payloads, paste arithmetic, `--help`, the image's own mod check | Per item, in the log | 04:27:49Z to 04:28:05Z | `h7EgeA/probe.log` |
| R4 | `bats --jobs 8 -f "mod check:\|probe-only\|probe_boundary" test/cc-isolated-functions.bats` (17/17) | 0 | 04:28:06Z to 04:28:18Z | `CuXnuk/iso.log` |
| R5 | `bash floor.sh`, cwd = probe dir: both revisions' GATE_CODE against sample paths and the branch's own paths, and the hook digest at both revisions | 0 | 04:29:00Z | `QEGGC1/floor.log` |

R3's "floor" and "digest" sections are invalid because they ran under zsh. R5 replaces them; ignore those two sections of `probe.log`.

---

## Claim 1: "live ones: `scripts/lite-review.py`, `scripts/cc-mod-check.sh`, `test/skills/generate-reports.bash`"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which files in `scripts/`, `test/`, `devcontainer-config/` and `hooks/` start `claude -p`; does not establish that each caller meets every clause of the rule (the mod check passes `--tools ""` but runs in a planted project folder, not an empty cwd).
**Legibility-target:** for-orchestrator-synthesis

`run -p hi --tools "" --strict-mcp-config …` (`scripts/cc-mod-check.sh:110`), `"claude", "-p",` (`scripts/lite-review.py:247`), `claude_args=(-p)` (`test/skills/generate-reports.bash:270`). Other hits are stubs, lint fixtures and comments (paraphrased — no quote available because the claim covers absence of further callers).

**Evidence:** `scripts/cc-mod-check.sh:95-110`, `scripts/lite-review.py:247`, `test/skills/generate-reports.bash:270-333`

---

## Claim 2: "blocks a `git commit` touching a cc-isolated enforcement file (`scripts/cc-mod-check.sh` included) unless the message carries a `Live-verified:` trailer, or a host-only tool (five names) unless it carries `Host-tool-tested:`"

**Location:** `README.md:162`
**Type:** Behavioral / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mod-check parenthesis, the five host-tool names and the block condition; does not establish anything about commits the hook does not see.
**Legibility-target:** for-author

The five names now match `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'` (`hooks/live-verify-gate.sh:127`). The missing qualifier is the comment-only exemption: "a change confined to comment and blank lines is let through" (`:31`). R3's `comment-only` and `blank-only` payloads on the mod check both exit 0. Pass 1 added this qualifier to both guides (A5) and to log row 96 (A4), but not to this edited line. Precise version: add "(a change to comments or blank lines only passes without one)".

**Evidence:** `hooks/live-verify-gate.sh:31`, `:119`, `:127`, `:140-195`; R1; `h7EgeA/probe.log`

---

## Claim 3: "a container whose hash is not the currently blessed one is rebuilt. When the self-probe and then the mod check pass, this hash is recorded as "verified live""

**Location:** `devcontainer-config/Dockerfile:497-498`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order and the receipt on both launcher paths with a stubbed `devcontainer`; does not establish behavior on a real Docker host.
**Legibility-target:** for-orchestrator-synthesis

`main` calls `probe_boundary "$ws"` then `finish_probe "$ws" "${dc[@]}"` (`devcontainer-config/cc-isolated.sh:1013-1014`, `:1031-1050`). `finish_probe` opens `probe_mods "$@" || return 1` and then `if ! record_verified_live; then` (`:768-769`). A hash mismatch runs `devcontainer up --remove-existing-container` after `if ! container_config_matches`.

**Evidence:** `devcontainer-config/cc-isolated.sh:767-775`, `:1009-1050`; `CuXnuk/iso.log`

---

## Claim 4: "6. --probe-only: build, boot, self-probe and mod-check the staged config"

**Location:** `devcontainer-config/cc-verify.sh:322`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the command under the heading does through the launcher; does not establish that a real cc-verify run passes on a host.
**Legibility-target:** for-orchestrator-synthesis

The next line runs `"$LAUNCHER" --probe-only "$WS"` (`:323`). That path is `devcontainer up --remove-existing-container`, `probe_boundary`, `finish_probe` (`devcontainer-config/cc-isolated.sh:1012-1014`).

**Evidence:** `devcontainer-config/cc-verify.sh:322-323`, `devcontainer-config/cc-isolated.sh:1009-1016`; `7ARbXB/cc-verify.bats.log`; `CuXnuk/iso.log`

---

## Claim 5: Row 96: "a change to it needs a merge-gate entry the owner answers, a release, and, when it changes more than comments, a `Live-verified:` trailer … Its exit status decides whether the image build and every `cc-isolated` launch go on, yet a self-merge could change it."

**Location:** `docs/decisions/log.md:119`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both patterns, the comment exemption, the exit-status claim and the old pattern's miss; does not establish that a self-merge brief ever listed the path. The new gate also runs only after a release.
**Legibility-target:** for-orchestrator-synthesis

R5: main's GATE_CODE gives `not gate scripts/cc-mod-check.sh`; HEAD's gives `gate`. The repo's never line, `Self-merge never: workflows/` (`docs/dev-cycle.md:11`), does not cover the path. The Dockerfile runs the script in two `RUN` lines (`devcontainer-config/Dockerfile:563`, `:570`), and `probe_mods` returns 1 on any non-zero status.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`, `hooks/live-verify-gate.sh:119`, `docs/dev-cycle.md:11`; `QEGGC1/floor.log`

---

## Claim 6: "Task status: in-progress (implementing)"

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:5`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the plan's status line only; does not bear on any plan content or code.
**Legibility-target:** for-author

All three steps landed in a3f42d18, and review pass 1 was addressed in 61321382. The sibling research doc reads "in-progress (implementation and review)" (`docs/working/research-2026-12-23-mod-check-gate-code.md:6`). Finished plans in this repo read "complete". Low consequence: this is the loop's own record.

**Evidence:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:5`, `docs/working/research-2026-12-23-mod-check-gate-code.md:6`

---

## Claim 7: "Every copy, count and prose list follows. The skill's "PATHS' nine" gains a pin; the `build-loop.sh` header and the comment above `GATE_CODE` stay kept by hand."

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all gate-code copies and which are pinned; does not extend to `README.md:162`'s description of the hook (Claim 2).
**Legibility-target:** for-orchestrator-synthesis

The pin is new: main's test string stops at "after all eleven checks counted". HEAD's continues "(the `cd`, the tip, PATHS' nine and the installer)" (`test/scripts/build-loop-orchestrator.bats:786`). No test reads the two comments (paraphrased — no quote available because the claim covers absence of matching tests).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:637-644`, `:786`, `:931-935`; `aVSVaC/orch.log`

---

## Claim 8: The test specification table (five rows of expected behavior)

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:21-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a case exists for each row and passes; does not establish by mutation in this pass that each case fails without the change (pass 1 reports that).
**Legibility-target:** for-orchestrator-synthesis

"PATHS + 3" is `L="$P devcontainer-config/install.sh"; n=$(( $(wc -w <<<"$L") + 2 ))` in the paste test. The other rows map to the cases in Claims 41 to 44.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:678-705`; R1; R2

---

## Claim 9: Bypass rows 1 and 2: the merge gate compares lower-cased paths and the hook exact case; the hook lists both sides of a rename and never reads a deletion or mode change as comment-only; the gate lists the old name

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:15-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rename, deletion, symlink swap, mode change and another-case path on the hook, and the gate's pattern and listing; does not establish an end-to-end merge of each.
**Legibility-target:** for-orchestrator-synthesis

R3: `deletion: rc=2`, `rename: rc=2`, `symlink: rc=2`, `mode: rc=2`, each naming `scripts/cc-mod-check.sh`; `othercase: rc=0`. R5: `gate Scripts/CC-Mod-Check.sh`. The gate reads `diff-tree -r --no-renames --raw` (`scripts/build-loop.sh:1916`) and the hook `git diff --cached --name-only --no-renames` (`:106`).

**Evidence:** `hooks/live-verify-gate.sh:104-110`, `:155`, `scripts/build-loop.sh:1916`, `:1955`; `h7EgeA/probe.log`; `QEGGC1/floor.log`

---

## Claim 10: "By the trailer only: both files were already in `enforcement`. Neither is in `GATE_CODE`, so a self-merge can still land such a change."

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:17`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Dockerfile (managed-settings line included) and `cc-isolated.sh` against GATE_CODE, `enforcement` and the never line; does not establish an end-to-end self-merge, which also needs the brief's `Paths:` to list the file.
**Legibility-target:** for-orchestrator-synthesis

R5: `not gate devcontainer-config/Dockerfile` and `not gate devcontainer-config/cc-isolated.sh` at both revisions. R3: both block without a trailer (rc=2).

**Evidence:** `hooks/live-verify-gate.sh:119`, `scripts/lib/dev-cycle-read.sh:1065`, `docs/dev-cycle.md:11`; `QEGGC1/floor.log`; `h7EgeA/probe.log`

---

## Claim 11: Rows 4 to 7: the script sources nothing; no gate's test is in the lists; `git -C DIR commit` is a known gap (Q-379) that the scan covers; the shebang line reads as a comment

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:18-21`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated fact; does not establish that the scan runs on any schedule beyond watch Q-387.
**Legibility-target:** for-orchestrator-synthesis

There is no `source` or `.` line in the script (paraphrased — no quote available because the claim covers absence of code). R3: `shebang-only: rc=0`, from `'#'*) continue ;;` (`hooks/live-verify-gate.sh:184`). Q-379 is answered [1], "leave the hook as it is" (`docs/working/questions-archive.md:10961-10987`). R5: `not gate test/scripts/cc-mod-check.bats`.

**Evidence:** `scripts/cc-mod-check.sh:1-157`, `hooks/live-verify-gate.sh:184`, `docs/working/questions-archive.md:10961`; `h7EgeA/probe.log`

---

## Claim 12: Rows 8 and 9: tests hold the skill's copies and the paste's count to the lib's pattern, two comments are kept by hand; the old image's gate does not know the path until the next release

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:22-23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the PATHS line, step 7's rule, the paste count, and main's pattern standing for the installed gate; does not cover the two unpinned comments beyond reading them (both correct today).
**Legibility-target:** for-orchestrator-synthesis

The three pinning tests pass (R2, orch 1, 2 and 4). The running image is `commit=09bb6e06…` (`/opt/claude-workflows/.manifest`), which predates this branch. Main's pattern gives `not gate scripts/cc-mod-check.sh` (R5).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:637-644`, `:678`, `:931-935`; `aVSVaC/orch.log`; `QEGGC1/floor.log`

---

## Claim 13: "This change can close no more of these: the open ones need other paths in the lists, or a release."

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:25`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what would close each row the table leaves uncovered; does not dispute that closing them is out of this work's scope.
**Legibility-target:** for-author

This holds for the Dockerfile/launcher row and the test-file row (paths), and for the old-image row (a release). Three other uncovered rows need neither. The unseen `git -C DIR commit` and the shebang line need a change to the hook's code (`'#'*) continue ;;`, `hooks/live-verify-gate.sh:184`). The two hand-kept comments need a test. Precise version: "the open ones need other paths in the lists, a change to the hook's code, a test, or a release". Medium confidence, because "the open ones" could be meant to cover only the rows that say "can still land" or "Open".

**Evidence:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:15-25`, `hooks/live-verify-gate.sh:184`

---

## Claim 14: "the count stayed at 11, so all twelve checks passed and the `case` matched nothing"

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:29`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paste's `case` with a stale 11 and twelve passes; does not question the narrative's outcome or its guard, both right.
**Legibility-target:** for-author

The `case` does match: its `*)` arm prints the refusal and runs `false`. R3's reduced form gives `refused 12`. Precise version: "the `case` matched only its refusing arm". Trivial wording in the loop's own record; the stated result ("refused every release") is correct.

**Evidence:** `skills/dev-cycle/SKILL.md:326`; `h7EgeA/probe.log`

---

## Claim 15: Narratives 2 and 3: with 11 left, one failing check makes exactly 11 and installs, and the test changes each path in turn; an alternative on its own line makes the scan refuse the hook

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:30-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count arithmetic, the test's per-path loop and one own-line form (`enforcement="$enforcement|^x"`); does not cover every way to write a second line.
**Legibility-target:** for-orchestrator-synthesis

R3: `install` at 11. The test loops `for p in $L; do … both "$R" "$M" nope "$(stale "$p" "$M")"`. The scan answered "line 120 of hooks/live-verify-gate.sh … names enforcement in a way the scan does not model".

**Evidence:** `test/scripts/build-loop-orchestrator.bats:725-732`, `scripts/live-verify-trailer-scan.sh:134-166`; `h7EgeA/probe.log`; `aVSVaC/orch.log`

---

## Claim 16: "the check runs at every image build and launch, so a script that wrongly fails stops the next one. One that wrongly passes does not show"

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a changed script, which changes the `COPY claude-home/` layer ahead of both `RUN` lines; does not establish that the steps run again in a fully cached rebuild, and no image was built here.
**Legibility-target:** for-orchestrator-synthesis

`COPY claude-home/ /opt/claude-workflows/` precedes `RUN /opt/claude-workflows/scripts/cc-mod-check.sh --control` (`devcontainer-config/Dockerfile:563`) and the plain run (`:570`). For launches, see Claim 37.

**Evidence:** `devcontainer-config/Dockerfile:500-570`, `devcontainer-config/cc-isolated.sh:745-764`

---

## Claim 17: "`scripts/build-loop.sh` reads it for the self-merge floor, for the heading an approved merge needs, for in-cycle fixes, and to check a closing line that says the image holds main's gate code"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four consumers; does not list `scripts/approval-reask-scan.sh`, which reaches the pattern through `floor`.
**Legibility-target:** for-orchestrator-synthesis

Floor: `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate` (`scripts/lib/dev-cycle-read.sh:1097`), called at `scripts/build-loop.sh:1709`. Heading: `[[ ! "${lps[$i]}" =~ $GATE_CODE ]] || gc=1` (`:1955`). In-cycle fixes: `:2945`. Closing line: `image_cleared` (`:3045`).

**Evidence:** `scripts/build-loop.sh:1709`, `:1955`, `:2945`, `:3036-3047`

---

## Claim 18: The named search and the table of copies, with which were pinned before

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:11-22`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers full copies of the pattern outside `docs/reviews/`, `docs/working/` and `archive/`; does not count partial path samples such as `test/scripts/build-loop-check.bats:274`, which the named search does not find but the branch updated.
**Legibility-target:** for-orchestrator-synthesis

Re-running the terms on main found no other copy; the remaining hits describe the two files as host tools (paraphrased — no quote available because the claim covers absence across about 28 files). `git-exec-state.bats` reads the pattern with `sed -n "s/^GATE_CODE=…` (`:280`). `docs/constraints.md` says only "is added to GATE_CODE".

**Evidence:** `test/scripts/git-exec-state.bats:275-293`, `test/scripts/build-loop-orchestrator.bats:637-644`, `:931-935`, `docs/constraints.md` (H1's success line)

---

## Claim 19: The hook's two pattern lines, where the script runs, and how it is hashed

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:23-25`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the scan reading the tip and the cursor, the two Dockerfile runs, `probe_mods`, and staging into `claude-home/`; does not establish a real install.
**Legibility-target:** for-orchestrator-synthesis

The scan calls `patterns "$TIP" …` and `patterns "$CUR" …`. `CLAUDE_HOME_SRC=(… hooks scripts)` (`devcontainer-config/install.sh:146`). `enforcement_files` runs `find claude-home \( -type f -o -type l \)` (`devcontainer-config/cc-isolated.sh:167`).

**Evidence:** `scripts/live-verify-trailer-scan.sh:134-176`, `devcontainer-config/install.sh:146`, `devcontainer-config/cc-isolated.sh:146-169`, `:745-764`

---

## Claim 20: The factual parts of the trailer candidates (probe-only runs this very script; row 71 means no live probe can exercise it; a test holds `host_tools` to `host_tool_files()`; `scripts/` is not at the installed root)

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:33-37`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the facts used to prune candidates; does not judge the choice.
**Legibility-target:** for-orchestrator-synthesis

The test is "the hook's host_tools regex names exactly host_tool_files, no more". Row 71 says "no live probe can exercise a host tool" (`docs/decisions/log.md:94`). `probe_mods` runs `/opt/claude-workflows/scripts/cc-mod-check.sh` (`devcontainer-config/cc-isolated.sh:749`).

**Evidence:** `test/hooks/live-verify-gate.bats:416-445`, `docs/decisions/log.md:94`, `devcontainer-config/cc-isolated.sh:749`; `7ARbXB/live-verify-gate.bats.log`

---

## Claim 21: The smaller choices: anchored pattern, test file out, step 6's heading is the only text in that step naming the probe, a log row in both lists

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:43-46`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated fact; "only text" is true of printed or prose text, since the command and its error message in that step also hold `--probe-only`.
**Legibility-target:** for-orchestrator-synthesis

R3: `orig: rc=0`. R5: `not gate scripts/cc-mod-check.sh.orig` and `not gate test/scripts/cc-mod-check.bats`. A grep for "probe" in `cc-verify.sh` gives only `:103`, `:322` and `:323`.

**Evidence:** `hooks/live-verify-gate.sh:119`, `devcontainer-config/cc-verify.sh:322-323`; `h7EgeA/probe.log`; `QEGGC1/floor.log`

---

## Claim 22: Invariants: PATHS, GATE_CODE and the count agree; the scan models one set line and one applying line; the digest does not move ("The brief expected both to change; they need not"); another build edits the skill now

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:50-53`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this change; does not establish that any other hook edit leaves the digest alone.
**Legibility-target:** for-orchestrator-synthesis

R5: the digest is `77c07e9eabdc0e010ebea89b7886bddd9b08fe61` at both ab8dabce and f351b14c, equal to the pinned value (`test/scripts/live-verify-trailer-scan.bats:302`). The scan script is unchanged from main. The brief's criterion 3 says "update both together". The other build is the locked worktree `wt-2026-12-23-dev-cycle-skill-read-back`.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:293-303`, `scripts/live-verify-trailer-scan.sh:134-166`; `QEGGC1/floor.log`; `7ARbXB/live-verify-trailer-scan.bats.log`

---

## Claim 23: "joined `GATE_CODE` and its copies in merge 6977b1a4 (decision log row 95); the hook already listed them as host tools"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the merge and its first parent; does not cover later edits to row 95. The merge ids f54d2405 and df82044d, cited in both working docs, also resolve to the two mod-check merges.
**Legibility-target:** for-orchestrator-synthesis

At `6977b1a4^1`, GATE_CODE ends at `^skills/dev-cycle/`; at `6977b1a4` it adds `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`. At `6977b1a4^1`, `host_tools` already holds `cc-exit-scan\.sh|cc-gitdir\.sh`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064` at 6977b1a4, `hooks/live-verify-gate.sh:124` at 6977b1a4^1, `docs/decisions/log.md:118`

---

## Claim 24: Gotchas: the failure-pattern grep and FP-153/FP-192; `--help` prints the header; a comment-only change passes the hook and the scan lists it; the commits carry their trailers

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:61-66`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command's hits and each behavior; only a3f42d18 changes gated files, so only it carries (and needs) trailers.
**Legibility-target:** for-orchestrator-synthesis

The command returns FP-153 and FP-192, and the rest are counts, evals and similar. `--help` printed the new launcher lines (R3). The scan's own note reads "a commit that changes only comments or blank lines in a gated file is listed too".

**Evidence:** `docs/failure-patterns.md:296`, `:335`, `scripts/cc-mod-check.sh:44`, `scripts/live-verify-trailer-scan.sh:46-47`; `h7EgeA/probe.log`

---

## Claim 25: "This merge changes gate code (`scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh`, `skills/dev-cycle/`), so it needs a `merge-gate-` entry and shows as image lag … it would still self-merge a change to `scripts/cc-mod-check.sh`"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list under main's pattern, which is what judges this merge; under the branch's own new pattern `scripts/cc-mod-check.sh`, whose header this branch edits, is a fourth gate path, which the list does not say.
**Legibility-target:** for-orchestrator-synthesis

R5, the branch's paths under main's pattern: `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md`, exactly the three listed.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`; `QEGGC1/floor.log`

---

## Claim 26: "The commits say `Live-verified: no` and `Host-tool-tested: no` … watch Q-511 … already asks for that run … only a printed heading changed there"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:103`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the trailers (in one commit, a3f42d18), Q-511's text and the `cc-verify.sh` diff; does not establish that either run has happened.
**Legibility-target:** for-orchestrator-synthesis

Q-511: "run `cc-isolated --probe-only ~/claude-workflows; echo "exit $?"`" (`docs/working/watching.md:373`). The `cc-verify.sh` diff is one `say` line.

**Evidence:** `docs/working/watching.md:366-376`, `devcontainer-config/cc-verify.sh:322`

---

## Claim 27: Watch Q-387: "its next reading after this merge prints a fourth note … The older commits to the script all lie before the current cursor, 09bb6e06"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a scan from 09bb6e06 with HEAD standing in for main's tip; does not cover the merge commit itself or a cursor moved before the merge lands.
**Legibility-target:** for-orchestrator-synthesis

The latest reading's `next-cursor` is 09bb6e06 (`docs/working/watching.md:250`). The scan printed "note: the hook's patterns differ between the cursor and the tip" and `commits=12 missing=0`, exit 0. The three commits on main that touch the script (c819b753, a297e7fe, 4365118b) are ancestors of 09bb6e06.

**Evidence:** `docs/working/watching.md:250`, `scripts/live-verify-trailer-scan.sh:170-176`; `h7EgeA/probe.log`

---

## Claim 28: "the lines that call the check (two in `devcontainer-config/Dockerfile`, one in `devcontainer-config/cc-isolated.sh`) are not gate code, so a self-merge could drop them with only a trailer"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:105`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number of calling lines and both patterns; as in Claim 10, does not establish an end-to-end self-merge.
**Legibility-target:** for-orchestrator-synthesis

The calls are at `devcontainer-config/Dockerfile:563` and `:570`, and `devcontainer-config/cc-isolated.sh:749`. R5: neither file is gate code.

**Evidence:** `devcontainer-config/Dockerfile:563`, `:570`, `devcontainer-config/cc-isolated.sh:749`; `QEGGC1/floor.log`

---

## Claim 29: "any manifest-hashed file under `devcontainer-config/`, `install.sh` there, or `scripts/cc-mod-check.sh` is blocked unless … (a change to comments or blank lines only passes without one)"

**Location:** `guides/cc-isolated-usage.md:1075-1080`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the set, the trailer and the exemption; does not cover commits the hook misses, which the same paragraph names.
**Legibility-target:** for-orchestrator-synthesis

The hook suite passes 47/47, including "every manifest-hashed file is in the enforcement set" and the `install.sh` case. R3: `comment-only: rc=0`, `blank-only: rc=0`.

**Evidence:** `hooks/live-verify-gate.sh:31`, `:119`, `test/hooks/live-verify-gate.bats:141-193`; `7ARbXB/live-verify-gate.bats.log`; `h7EgeA/probe.log`

---

## Claim 30: "Seen to pass: on 2026-12-23, in the image built from 09bb6e06 with Claude Code 2.1.357, the script printed "refused all four planted mods". A logged-in session there logged a planted mod as left out and did not run it (watch Q-494…)"

**Location:** `guides/devcontainer-setup.md:212-215`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers agreement with the recorded observation and a fresh run of the script in this image; does not reproduce 2.1.357 (this container now has 2.1.358) or the logged-in session, which rest on the watch's record.
**Legibility-target:** for-orchestrator-synthesis

Q-494 records "printed "refused all four planted mods (3 s)" with exit 0" and "hooks module left out by cc-plugin-sec-default … the mod left no marker file" (`docs/working/watching.md:464`). R3, in the image whose manifest reads `commit=09bb6e06…`: "claude 2.1.358 refused all four planted mods", rc 0. The image's copy of the script is byte-identical to main's.

**Evidence:** `docs/working/watching.md:462-471`, `scripts/cc-mod-check.sh:144`; `h7EgeA/probe.log`

---

## Claim 31: The trailer bullet: "blocks a `git commit` that includes any manifest-hashed file under `devcontainer-config/`, `install.sh` there, or `scripts/cc-mod-check.sh`, unless … passes without one)"

**Location:** `guides/devcontainer-setup.md:287-291`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 29; does not cover commits the hook misses, named two paragraphs later.
**Legibility-target:** for-orchestrator-synthesis

Same set and exemption as Claim 29: `|^scripts/cc-mod-check\.sh$'` ends the pattern (`hooks/live-verify-gate.sh:119`).

**Evidence:** `hooks/live-verify-gate.sh:31`, `:119`; `7ARbXB/live-verify-gate.bats.log`; `h7EgeA/probe.log`

---

## Claim 32: "The install stages `scripts/cc-mod-check.sh` under `claude-home/`, so a change to that script follows this sequence too."

**Location:** `guides/devcontainer-setup.md:327-328`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers staging and hashing, so a change alters the blessed hash; does not establish a real install. The same is true of every file under `scripts/`, which the sentence does not say.
**Legibility-target:** for-orchestrator-synthesis

`CLAUDE_HOME_SRC=(global-instructions/… skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`). `enforcement_files` walks `claude-home` (`devcontainer-config/cc-isolated.sh:167`).

**Evidence:** `devcontainer-config/install.sh:146`, `:340-348`, `devcontainer-config/cc-isolated.sh:146-169`

---

## Claim 33: "the fix is in `judge()` in the script, and in the stub … That commit needs a `Live-verified:` trailer too."

**Location:** `guides/devcontainer-setup.md:451-453`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a code change to the script; the stub's test file alone needs no trailer.
**Legibility-target:** for-orchestrator-synthesis

`judge()` holds the wording patterns, for example `*": hooks module left out by "*)` (`scripts/cc-mod-check.sh:112-125`). A non-comment change blocks with status 2 (the hook case's `exit 3` to `exit 0` edit), and the `neighbours` case shows the `.bats` file is not gated.

**Evidence:** `scripts/cc-mod-check.sh:112-125`, `test/hooks/live-verify-gate.bats:195-230`; `7ARbXB/live-verify-gate.bats.log`

---

## Claim 34: Hook header: "any enforcement file (the ones under devcontainer-config/ that the trust manifest hashes, plus install.sh per decision 035, plus scripts/cc-mod-check.sh …), the commit message must carry a `Live-verified:` trailer"

**Location:** `hooks/live-verify-gate.sh:14-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the set and the requirement as narrowed by the header's own NARROWING section, including renames, deletions, mode changes and comment-only edits; does not cover the misses listed under "WHICH COMMITS IT SEES".
**Legibility-target:** for-orchestrator-synthesis

Same probe results as Claims 9 and 11. The structural test is `grep -Eq '^(new file mode|deleted file mode|old mode|new mode|rename from|similarity index|Binary files)'` (`:155`).

**Evidence:** `hooks/live-verify-gate.sh:14-41`, `:104-119`, `:140-203`; `h7EgeA/probe.log`; `7ARbXB/live-verify-gate.bats.log`

---

## Claim 35: "Plus scripts/cc-mod-check.sh, which that function lists only as an installed copy under claude-home/. It carries `Live-verified:`, not the host-tool trailer, because `cc-isolated --probe-only` runs it in the container."

**Location:** `hooks/live-verify-gate.sh:115-118`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `enforcement_files()`, the trailer kind and the `--probe-only` path with a stubbed `devcontainer`; does not establish a live container run.
**Legibility-target:** for-orchestrator-synthesis

The case shows `Host-tool-tested:` alone gives status 2 and `Live-verified:` gives 0. `--probe-only` reaches `probe_mods` through `finish_probe` (`devcontainer-config/cc-isolated.sh:1014`, `:768`, `:749`).

**Evidence:** `devcontainer-config/cc-isolated.sh:146-169`, `:745-768`, `:1009-1016`, `test/hooks/live-verify-gate.bats:195-206`; `CuXnuk/iso.log`; `7ARbXB/live-verify-gate.bats.log`

---

## Claim 36: Header list of the gate's own code: "scripts/build-loop.sh, cc-mod-check.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:572-577`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with GATE_CODE today; no test keeps it so.
**Legibility-target:** for-orchestrator-synthesis

It names every alternative of `^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$` (`scripts/lib/dev-cycle-read.sh:1065`) and nothing else.

**Evidence:** `scripts/build-loop.sh:572-577`, `scripts/lib/dev-cycle-read.sh:1065`

---

## Claim 37: "The launcher (devcontainer-config/cc-isolated.sh) runs it plain before each session and on --probe-only, and a non-zero exit stops the launch."

**Location:** `scripts/cc-mod-check.sh:13-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path in `main` that reaches `claude`, with a stubbed `devcontainer`; does not establish how the real `devcontainer exec` hands back a failing status (Q-511 names this gap).
**Legibility-target:** for-orchestrator-synthesis

The one session start, `devcontainer exec "${dc[@]}" claude …` (`devcontainer-config/cc-isolated.sh:1058`), follows `finish_probe "$ws" "${dc[@]}"` (`:1050`). `probe_mods` calls the script with no argument and returns 0 only on `[ "$rc" -eq 0 ]`. The 11 "mod check:" cases pass.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-775`, `:1009-1058`, `test/cc-isolated-functions.bats:3531-3600`; `CuXnuk/iso.log`

---

## Claim 38: "scripts/cc-mod-check.sh because the image build and every launch go on only when it passes. All reach a session only from a release"

**Location:** `scripts/lib/dev-cycle-read.sh:1061`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the launch side by execution and the build side by reading the two `RUN` lines; does not establish a real build.
**Legibility-target:** for-orchestrator-synthesis

Launch side as Claim 37. Build side: bare `RUN` lines with no `|| true` (`devcontainer-config/Dockerfile:563`, `:570`). The launcher runs the `/opt/claude-workflows` copy, which only an installed image holds.

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/cc-isolated.sh:749`; `CuXnuk/iso.log`; `7ARbXB/cc-mod-check.bats.log`

---

## Claim 39: Mechanic 7: the two regexes "mirror … `enforcement_files()` and `host_tool_files()`, the owners of the lists, plus `install.sh` and `scripts/cc-mod-check.sh`"

**Location:** `skills/code-review/SKILL.md:763-767`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the set description; does not establish that a review run follows the mechanic.
**Legibility-target:** for-orchestrator-synthesis

The hook's tests hold both patterns to the two functions. The two extras are `install\.sh$` and `^scripts/cc-mod-check\.sh$` (`hooks/live-verify-gate.sh:119`).

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `test/hooks/live-verify-gate.bats:141-193`, `:416-445`; `7ARbXB/live-verify-gate.bats.log`

---

## Claim 40: The PATHS line ("PATHS being GATE_CODE's (a test pins the line)") and step 7's rule ("a test holds this copy to it")

**Location:** `skills/dev-cycle/SKILL.md:305-306`, `skills/dev-cycle/SKILL.md:932`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both copies and their tests; a pathspec compares case-sensitively while the gate lower-cases (already overridden, 2026-10-13).
**Legibility-target:** for-orchestrator-synthesis

PATHS has nine entries, one for each file or directory GATE_CODE names. The tests use `grep -cxF` on the whole line for both copies.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:637-644`, `:931-935`; `aVSVaC/orch.log`

---

## Claim 41: The paste and its prose: "the installer runs only after all twelve checks counted (the `cd`, the tip, PATHS' nine and the installer)"

**Location:** `skills/dev-cycle/SKILL.md:326-332`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers installing at 12 of 12, refusing when any one path (the mod check included) differs, and broken-line copies, under bash, sh and any zsh, with a stub installer; does not run the real `install.sh`.
**Legibility-target:** for-orchestrator-synthesis

1 + 1 + 9 + 1 = 12, matching `case "$n" in 12)` and "of 12 checks passed". The test that shows the mod-check-only refusal is "SKILL.md step 0.1's release paste installs from a checkout at main's tip and refuses…" (`test/scripts/build-loop-orchestrator.bats:678`). Its loop changes one path at a time and expects exactly "PATH changed after M", "11 of 12 checks passed" and no install. PATHS is read from the skill, so the mod check is one of its turns.

**Evidence:** `skills/dev-cycle/SKILL.md:326-335`, `test/scripts/build-loop-orchestrator.bats:678-732`; `aVSVaC/orch.log`

---

## Claim 42: Hook test names and comments ("gated by Live-verified, though the manifest hashes only its installed copy"; "neighbours … are not gated"; "Moved to an ungated name, it is still gated")

**Location:** `test/hooks/live-verify-gate.bats:195-230`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each name and comment matches what the case asserts; deletion, symlink and mode change of this path are not in the suite (probed in R3).
**Legibility-target:** for-orchestrator-synthesis

Both cases pass. The rename part runs `git mv scripts/cc-mod-check.sh scripts/mods.sh` and expects status 2.

**Evidence:** `test/hooks/live-verify-gate.bats:195-230`; `7ARbXB/live-verify-gate.bats.log`

---

## Claim 43: "the mod check, gated outside devcontainer-config/, is judged as an enforcement file"

**Location:** `test/scripts/live-verify-trailer-scan.bats:75-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the scan reading the changed pattern from the real hook; does not test a cursor older than the pattern change (R3 did).
**Legibility-target:** for-orchestrator-synthesis

The case expects `missing $SHA Live-verified scripts/cc-mod-check.sh` for the commit with only `Host-tool-tested:`, and passes. R3's scan from before f54d2405 also lists the older commit 4365118b, so the new pattern applies backwards as the script's header says.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:75-79`; `7ARbXB/live-verify-trailer-scan.bats.log`; `h7EgeA/probe.log`

---

## Claim 44: The floor and approved-merge cases treat the mod check as gate code, and its `.orig` and `.bats` neighbours as not

**Location:** `test/scripts/build-loop-check.bats:274`, `test/scripts/build-loop-check.bats:284`, `test/scripts/build-loop-merge.bats:371`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the floor's gate word and the required `merge-gate-` heading; does not cover `--check-fix` or `image_cleared` with this path, which read the same variable.
**Legibility-target:** for-orchestrator-synthesis

`scripts/cc-mod-check.sh "$GATE"` is in the refuse list, and the two neighbours are in `pass`. The merge case loops over `for g in scripts/build-loop.sh scripts/cc-mod-check.sh …`.

**Evidence:** `test/scripts/build-loop-check.bats:271-290`, `test/scripts/build-loop-merge.bats:370-378`; `aVSVaC/check.log`; `aVSVaC/merge.log`

---

## Claim 45: Commit a3f42d18: GATE_CODE matches the script; the paste counts twelve; the hook asks for Live-verified; the digest does not move and the scan needs no change; "only a printed heading in cc-verify.sh changed"; both trailers

**Location:** commit a3f42d18 (message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every statement and that both trailers sit where the scan reads them; "a self-merge cannot land a change" holds only once a release installs this gate (Claim 25).
**Legibility-target:** for-orchestrator-synthesis

It is the only branch commit that changes gated files (Dockerfile, `cc-verify.sh`, the script), and R3's scan reports `missing=0` over the range. Digest and scan as in Claim 22.

**Evidence:** `hooks/live-verify-gate.sh:119`, `scripts/lib/dev-cycle-read.sh:1065`; `QEGGC1/floor.log`; `h7EgeA/probe.log`; `aVSVaC/orch.log`

---

## Claim 46: Commit 61321382: "Wording only … Four Consider findings are declined"; "review pass 1 found no red"; "the two skill files change only a path, counts and one name"; "Size: 119 code lines against main"

**Location:** commit 61321382 (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and the content; does not judge whether skipping self-eval was right. It touches no gated file, so it needs no trailer.
**Legibility-target:** for-orchestrator-synthesis

The rubric reads "0 red". The override log gains four rows (C6 to C9). `git diff --numstat main...61321382`, additions plus deletions outside `docs/`, sums to 119 (paraphrased — no quote available because the figure is a sum over 17 numstat rows).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md:4`, `docs/reviews/override-log.md:1230-1233`

---

## Claim 47: Commit f351b14c: "one finding from the fix-drift check on 61321382"

**Location:** commit f351b14c (message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only whether that check ran and gave one finding; the edit it made is accurate (Claim 32), and the merge commit d3ab770b makes no claim and has no conflict edits.
**Legibility-target:** for-orchestrator-synthesis

No tracked file on the branch records the fix-drift output: "fix-drift" has no hit in this loop's rubric or research doc (paraphrased — no quote available because the claim covers absence of a record). Verifying it needs the loop's saved `lite-review.py` output.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md`, `docs/working/research-2026-12-23-mod-check-gate-code.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 6** (`docs/working/plan-2026-12-23-mod-check-gate-code.md:5`): the status still says "implementing"; the work is implemented and in final review. Loop's own record.

### Mostly Accurate
- **Claim 2** (`README.md:162`): leaves out the comment-only exemption that pass 1 added to both guides and log row 96.
- **Claim 13** (`docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:25`): the open families do not all need "other paths in the lists, or a release"; the unseen-commit and shebang rows need a hook code change, and the hand-kept comments need a test. Loop's own record.
- **Claim 14** (`docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:29`): the `case` does not match "nothing"; it matches the refusing `*)` arm. Trivial, loop's own record.

### Unverifiable
- **Claim 47** (commit f351b14c): needs the saved output of the fix-drift check.

## Goal-Alignment Note

- **Success criterion restated:** a complete report in the skill's schema, with every checkable claim in the diff verdicted, returned as the final message.
- **Answered:** all seven listed areas. Every gate-code copy and count agrees (nine paths, twelve checks). The paste refuses when only the mod check differs, shown by `build-loop-orchestrator.bats:678`. The hook, launcher, Dockerfile, guide, planning-doc and commit claims hold, apart from the four low-consequence wording items above. No claim is Incorrect.
- **Out of scope:** real Docker builds and launches (Q-511), a fresh logged-in session, mutation testing of the new cases (done in pass 1), the full test suite, and this loop's own `docs/reviews/` records, which I used as evidence only. "The gate that runs differs" (`skills/dev-cycle/SKILL.md:307`) is unchanged text already deferred as C6.
- **Escalate:** nothing blocking. Claim 2 is the only item in a lasting user-facing doc; the other three are in the loop's working docs. Nothing was written to the worktree, and my probe processes have ended (the bats runs still visible belong to two other worktrees).
