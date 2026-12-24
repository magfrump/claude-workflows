Commit: f351b14c

# Code Fact-Check Report

**Repository:** claude-workflows (feat/mod-check-gate-code)
**Scope:** `git diff main...HEAD` without this loop's own `docs/reviews/` records, plus the commit messages
**Checked:** 2026-12-23
**Total claims checked:** 52
**Summary:** 43 verified, 6 mostly accurate, 1 stale, 0 incorrect, 2 unverifiable
**Commit:** f351b14c
**Replication:** k=3

Merged from the three replicate reports beside this file, most severe verdict first; claim numbers inside a section's evidence are that replicate's own.

---

## Claim 1: "live ones: `scripts/lite-review.py`, `scripts/cc-mod-check.sh`, `test/skills/generate-reports.bash`"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which tracked callers outside `archive/`, `docs/` and `runs/` start headless claude; does not establish that each meets every clause of the rule. For example, the mod check's working directory holds a planted skill, so it is not empty.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers which files in `scripts/`, `test/`, `devcontainer-config/` and `hooks/` start `claude -p`; does not establish that each caller meets every clause of the rule (the mod check passes `--tools ""` but runs in a planted project folder, not an empty cwd)." · r3: "Covers that these three make live `claude -p` calls and that a repo search (without `docs/`, `archive/`, `runs/` and `*.md`) finds no fourth; does not establish that the new entry meets the rule's "empty cwd" word for word. It runs in a throwaway `$T/proj` that holds a planted probe skill, on purpose."

The mod check runs `run -p hi --tools "" --strict-mcp-config …` (`scripts/cc-mod-check.sh:110`), with no `--bare`. The other hits are stubs, lint data or prose (paraphrased — no quote available because the claim covers absence of other callers).

**Evidence:** `scripts/cc-mod-check.sh:89-110`, `scripts/lite-review.py:247-255`, `test/skills/generate-reports.bash:333`

---

## Claim 2: "enforcement file (`scripts/cc-mod-check.sh` included) … or a host-only tool (`cc-push.sh`, `cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-verify.sh`, `cc-first-open.sh`)"

**Location:** `README.md:162`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parenthesis, the five host-tool names and which trailer each kind needs; does not establish that every commit is seen (known gaps, Q-379).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound; its Mostly accurate is about the next claim) · r3=Verified
**Replicate annotations:** r3: "Covers membership of both sets; does not establish which commits the hook sees."

The pattern is `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'` (`hooks/live-verify-gate.sh:127`).

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `$D/hook-scan.log`

---

## Claim 3: "blocks a `git commit` touching a cc-isolated enforcement file … unless the message carries a `Live-verified:` trailer"

**Location:** `README.md:162`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the word "unless"; does not establish anything about the trailer names, which are right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers the mod-check parenthesis, the five host-tool names and the block condition; does not establish anything about commits the hook does not see." · r3: "Covers the README's unqualified "unless"; does not cover the hook's known gaps for other checkouts, which its header lists."

A change to comments only passes without a trailer: `comment: rc=0` (`$D/hookprobe.log`). Both guides and log row 96 now state this exemption, and this line does not. The gap is older than the branch, but the line is edited here. Precise version: add "(a change to comments or blank lines only passes)".

**Evidence:** `hooks/live-verify-gate.sh:29-39`, `$D/hookprobe.log`

---

## Claim 4: "a container whose hash is not the currently blessed one is rebuilt. When the self-probe and then the mod check pass, this hash is recorded as "verified live""

**Location:** `devcontainer-config/Dockerfile:497-498`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order and the receipt, with a stubbed devcontainer CLI; does not establish a real Docker launch (Q-511).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the order and the receipt on both launcher paths with a stubbed `devcontainer`; does not establish behavior on a real Docker host." · r3: "Covers the launcher's order and the rebuild of a container with another hash, with a stubbed devcontainer CLI; does not establish behaviour under real Docker."

`finish_probe` starts with `probe_mods "$@" || return 1` and then runs `record_verified_live` (`devcontainer-config/cc-isolated.sh:767-769`). Both callers run it after `probe_boundary`. A mismatched hash leads to `devcontainer up --remove-existing-container` in `main`.

**Evidence:** `devcontainer-config/cc-isolated.sh:766-775`, `:1009-1048`, `$D/launch.log`

---

## Claim 5: "6. --probe-only: build, boot, self-probe and mod-check the staged config"

**Location:** `devcontainer-config/cc-verify.sh:322`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the `--probe-only` path does in this tree's launcher; does not establish a real run. The step uses the installed launcher (`LAUNCHER="$CFG/cc-isolated.sh"`, `:26`), so an install older than df82044d would not mod-check.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what the command under the heading does through the launcher; does not establish that a real cc-verify run passes on a host." · r3: "Covers what `--probe-only` does in the launcher and that the stage holds the merge tree's `scripts/`; does not establish a real build (no Docker here), or that an installed launcher older than df82044d would do the launch check."

The step runs `"$LAUNCHER" --probe-only "$WS"` (`:323`). In the launcher that is `devcontainer up --remove-existing-container`, `probe_boundary`, then `finish_probe`.

**Evidence:** `devcontainer-config/cc-verify.sh:26`, `:322-325`, `devcontainer-config/cc-isolated.sh:1009-1016`

---

## Claim 6: Decision-log row 96 (gate code and enforcement file; what a change needs; why `Live-verified:`)

**Location:** `docs/decisions/log.md:119`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern matches, the comment-only wording, the `--probe-only` reason and the linked rows; does not establish that the installed gate enforces it before a release (see claim 16).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers both patterns, the comment exemption, the exit-status claim and the old pattern's miss; does not establish that a self-merge brief ever listed the path. The new gate also runs only after a release." · r3: "Covers both list memberships, the comment-only exemption, both callers, and that the old GATE_CODE did not match; does not establish that the owner's step happens in practice."

The floor and approved-merge cases pass with the path and fail without it (`$D/mut.log`). Hook: `content: rc=2`, `comment: rc=0`, `livetrailer: rc=0` (`$D/hookprobe.log`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`, `hooks/live-verify-gate.sh:119`, `$D/check.log`, `$D/merge.log`

---

## Claim 7: "Every copy, count and prose list follows. The skill's "PATHS' nine" gains a pin; the `build-loop.sh` header and the comment above `GATE_CODE` stay kept by hand."

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:9`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the copies found by searching for `GATE_CODE`, the pattern text and the script names; does not establish that a list worded some other way is absent.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers all gate-code copies and which are pinned; does not extend to `README.md:162`'s description of the hook (Claim 2)." · r3: "Covers the pins, the arithmetic (9 + 3 = 12) and that every specified case exists and passes; does not establish the line or context-cost estimates."

The pin is `(the ${q}cd$q, the tip, PATHS' nine and the installer)` in the step 0 text test (`test/scripts/build-loop-orchestrator.bats:786`). This fixes pass 1's one Incorrect claim.

**Evidence:** `skills/dev-cycle/SKILL.md:306`, `:326`, `:331-332`, `:932`, `scripts/build-loop.sh:574-577`, `$D/orch.log`

---

## Claim 8: The test specification table

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:23-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five rows against existing, passing cases; does not establish coverage beyond them.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers that a case exists for each row and passes; does not establish by mutation in this pass that each case fails without the change (pass 1 reports that)." · r3: "Covers the pins, the arithmetic (9 + 3 = 12) and that every specified case exists and passes; does not establish the line or context-cost estimates."

PATHS has nine words, and the test computes `L="$P devcontainer-config/install.sh"; n=$(( $(wc -w <<<"$L") + 2 ))`, which is 12.

**Evidence:** `test/hooks/live-verify-gate.bats:195-230`, `test/scripts/live-verify-trailer-scan.bats:75-79`, `$D/orch.log`, `$D/check.log`, `$D/merge.log`, `$D/hook-scan.log`

---

## Claim 9: "**Task status**: in-progress (implementing)"

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:5`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status line only; does not affect the plan's technical content.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=—
**Replicate annotations:** r2: "Covers the plan's status line only; does not bear on any plan content or code."

All three steps are in the branch and review pass 1 is recorded as done. Commit 61321382 edited this file and left the line. The research doc already reads `in-progress (implementation and review)` (`docs/working/research-2026-12-23-mod-check-gate-code.md:6`).

**Evidence:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:5`, `docs/working/research-2026-12-23-mod-check-gate-code.md:6`

---

## Claim 10: Bypass rows 1 and 2: the merge gate compares lower-cased paths and the hook exact case; the hook lists both sides of a rename and never reads a deletion or mode change as comment-only; the gate lists the old name

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:15-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rename, deletion, symlink swap, mode change and another-case path on the hook, and the gate's pattern and listing; does not establish an end-to-end merge of each.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers each row's statement about the hook, gate, scan and lists; does not establish that no other family exists. The `git -C` row was read in the hook's header and Q-387, not probed." · r3: "Covers each row's statement about today's hook, gate and scan; does not establish that the list of families is complete."

R3: `deletion: rc=2`, `rename: rc=2`, `symlink: rc=2`, `mode: rc=2`, each naming `scripts/cc-mod-check.sh`; `othercase: rc=0`. R5: `gate Scripts/CC-Mod-Check.sh`. The gate reads `diff-tree -r --no-renames --raw` (`scripts/build-loop.sh:1916`) and the hook `git diff --cached --name-only --no-renames` (`:106`).

**Evidence:** `hooks/live-verify-gate.sh:104-110`, `:155`, `scripts/build-loop.sh:1916`, `:1955`; `h7EgeA/probe.log`; `QEGGC1/floor.log`

---

## Claim 11: "By the trailer only: both files were already in `enforcement`. Neither is in `GATE_CODE`, so a self-merge can still land such a change."

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:17`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Dockerfile (managed-settings line included) and `cc-isolated.sh` against GATE_CODE, `enforcement` and the never line; does not establish an end-to-end self-merge, which also needs the brief's `Paths:` to list the file.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers each row's statement about the hook, gate, scan and lists; does not establish that no other family exists. The `git -C` row was read in the hook's header and Q-387, not probed." · r3: "Covers each row's statement about today's hook, gate and scan; does not establish that the list of families is complete."

R5: `not gate devcontainer-config/Dockerfile` and `not gate devcontainer-config/cc-isolated.sh` at both revisions. R3: both block without a trailer (rc=2).

**Evidence:** `hooks/live-verify-gate.sh:119`, `scripts/lib/dev-cycle-read.sh:1065`, `docs/dev-cycle.md:11`; `QEGGC1/floor.log`; `h7EgeA/probe.log`

---

## Claim 12: Rows 4 to 7: the script sources nothing; no gate's test is in the lists; `git -C DIR commit` is a known gap (Q-379) that the scan covers; the shebang line reads as a comment

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:18-21`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated fact; does not establish that the scan runs on any schedule beyond watch Q-387.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers each row's statement about the hook, gate, scan and lists; does not establish that no other family exists. The `git -C` row was read in the hook's header and Q-387, not probed." · r3: "Covers each row's statement about today's hook, gate and scan; does not establish that the list of families is complete."

There is no `source` or `.` line in the script (paraphrased — no quote available because the claim covers absence of code). R3: `shebang-only: rc=0`, from `'#'*) continue ;;` (`hooks/live-verify-gate.sh:184`). Q-379 is answered [1], "leave the hook as it is" (`docs/working/questions-archive.md:10961-10987`). R5: `not gate test/scripts/cc-mod-check.bats`.

**Evidence:** `scripts/cc-mod-check.sh:1-157`, `hooks/live-verify-gate.sh:184`, `docs/working/questions-archive.md:10961`; `h7EgeA/probe.log`

---

## Claim 13: Rows 8 and 9: tests hold the skill's copies and the paste's count to the lib's pattern, two comments are kept by hand; the old image's gate does not know the path until the next release

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:22-23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the PATHS line, step 7's rule, the paste count, and main's pattern standing for the installed gate; does not cover the two unpinned comments beyond reading them (both correct today).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers each row's statement about the hook, gate, scan and lists; does not establish that no other family exists. The `git -C` row was read in the hook's header and Q-387, not probed." · r3: "Covers each row's statement about today's hook, gate and scan; does not establish that the list of families is complete."

The three pinning tests pass (R2, orch 1, 2 and 4). The running image is `commit=09bb6e06…` (`/opt/claude-workflows/.manifest`), which predates this branch. Main's pattern gives `not gate scripts/cc-mod-check.sh` (R5).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:637-644`, `:678`, `:931-935`; `aVSVaC/orch.log`; `QEGGC1/floor.log`

---

## Claim 14: "This change can close no more of these: the open ones need other paths in the lists, or a release."

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:25`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what would close each family the table leaves uncovered; does not dispute that they are out of this change's scope.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r2: "Covers what would close each row the table leaves uncovered; does not dispute that closing them is out of this work's scope." · r3: "Covers each row's statement about today's hook, gate and scan; does not establish that the list of families is complete."

The sentence fits the Dockerfile and launcher row, the test-file row and the old-image row. It does not fit two others:
- **`git -C DIR commit`:** the hook reads `git diff --cached --name-only` in its own directory, whatever paths are listed.
- **Shebang:** `'#'*) continue ;;` (`hooks/live-verify-gate.sh:184`) applies to every listed file.

Both need a change to the hook's logic. Precise version: "the open ones need other paths in the lists, a change to the hook's own logic, or a release."

**Evidence:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:17-23`, `hooks/live-verify-gate.sh:102`, `:184`

---

## Claim 15: "the count stayed at 11, so all twelve checks passed and the `case` matched nothing"

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:29`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paste's `case` with a stale 11 and twelve passes; does not question the narrative's outcome or its guard, both right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r1: "Covers the named guards and the count arithmetic; does not establish an install by an 11-count paste, which I read from the `case` and did not run. "Every image build" leaves out Docker layer caching." · r3: "Covers the mechanism of each narrative and that each guard exists and passes; does not establish the severity or plausibility ratings."

The `case` does match: its `*)` arm prints the refusal and runs `false`. R3's reduced form gives `refused 12`. Precise version: "the `case` matched only its refusing arm". Trivial wording in the loop's own record; the stated result ("refused every release") is correct.

**Evidence:** `skills/dev-cycle/SKILL.md:326`; `h7EgeA/probe.log`

---

## Claim 16: Narratives 2 and 3: with 11 left, one failing check makes exactly 11 and installs, and the test changes each path in turn; an alternative on its own line makes the scan refuse the hook

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:30-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count arithmetic, the test's per-path loop and one own-line form (`enforcement="$enforcement|^x"`); does not cover every way to write a second line.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the named guards and the count arithmetic; does not establish an install by an 11-count paste, which I read from the `case` and did not run. "Every image build" leaves out Docker layer caching." · r3: "Covers the mechanism of each narrative and that each guard exists and passes; does not establish the severity or plausibility ratings."

R3: `install` at 11. The test loops `for p in $L; do … both "$R" "$M" nope "$(stale "$p" "$M")"`. The scan answered "line 120 of hooks/live-verify-gate.sh … names enforcement in a way the scan does not model".

**Evidence:** `test/scripts/build-loop-orchestrator.bats:725-732`, `scripts/live-verify-trailer-scan.sh:134-166`; `h7EgeA/probe.log`; `aVSVaC/orch.log`

---

## Claim 17: "a script that wrongly fails stops the next one. One that wrongly passes does not show, and there the owner's merge entry is the guard."

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which wrongly passing scripts the image build can notice; does not establish how likely such a change is. I did not mutate the script.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the named guards and the count arithmetic; does not establish an install by an 11-count paste, which I read from the `case` and did not run. "Every image build" leaves out Docker layer caching." · r2: "Covers a changed script, which changes the `COPY claude-home/` layer ahead of both `RUN` lines; does not establish that the steps run again in a fully cached rebuild, and no image was built here."

This holds for a script that always exits 0, but one class does show. If `judge()` always says "left out", the build's `--control` run stops: `if [ -n "$out" ]; then say "control: claude $v refused planted mods:$out. …`, then `exit 3`. The Dockerfile states that purpose: "with no file, four planted mods must load (else step 3 would prove nothing)". Precise version: "One that wrongly passes may not show (the build's `--control` run catches one that calls every mod refused)". The conclusion about the owner's entry stands.

**Evidence:** `scripts/cc-mod-check.sh:113-155`, `devcontainer-config/Dockerfile:553-570`

---

## Claim 18: "`scripts/build-loop.sh` reads it for the self-merge floor, for the heading an approved merge needs, for in-cycle fixes, and to check a closing line that says the image holds main's gate code"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four consumers; does not list `scripts/approval-reask-scan.sh`, which reaches the pattern through `floor`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers a rerun of the named search and each table row; does not establish that the search terms would catch a differently worded list. The search also hits log rows and roadmap prose that hold no copy." · r3: "Covers all four uses; does not establish that other scripts never read it (`git-exec-state.bats` does, as the doc says)."

Floor: `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate` (`scripts/lib/dev-cycle-read.sh:1097`), called at `scripts/build-loop.sh:1709`. Heading: `[[ ! "${lps[$i]}" =~ $GATE_CODE ]] || gc=1` (`:1955`). In-cycle fixes: `:2945`. Closing line: `image_cleared` (`:3045`).

**Evidence:** `scripts/build-loop.sh:1709`, `:1955`, `:2945`, `:3036-3047`

---

## Claim 19: The named search and the table of copies, with which were pinned before

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:11-22`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers full copies of the pattern outside `docs/reviews/`, `docs/working/` and `archive/`; does not count partial path samples such as `test/scripts/build-loop-check.bats:274`, which the named search does not find but the branch updated.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers a rerun of the named search and each table row; does not establish that the search terms would catch a differently worded list. The search also hits log rows and roadmap prose that hold no copy." · r3: "Covers the hits of the named search at base 025837a9 and at HEAD, and the pins in the base tests; does not cover excluded folders, or fixture lists the search terms do not reach (`build-loop-check.bats:274` lists the scripts as test input, and this branch updated it)."

Re-running the terms on main found no other copy; the remaining hits describe the two files as host tools (paraphrased — no quote available because the claim covers absence across about 28 files). `git-exec-state.bats` reads the pattern with `sed -n "s/^GATE_CODE=…` (`:280`). `docs/constraints.md` says only "is added to GATE_CODE".

**Evidence:** `test/scripts/git-exec-state.bats:275-293`, `test/scripts/build-loop-orchestrator.bats:637-644`, `:931-935`, `docs/constraints.md` (H1's success line)

---

## Claim 20: The hook's two pattern lines, where the script runs, and how it is hashed

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:23-25`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the scan reading the tip and the cursor, the two Dockerfile runs, `probe_mods`, and staging into `claude-home/`; does not establish a real install.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers a rerun of the named search and each table row; does not establish that the search terms would catch a differently worded list. The search also hits log rows and roadmap prose that hold no copy." · r3: "Covers the scan reading tip and cursor, two Dockerfile runs, one launcher call and the `claude-home/` walk; does not establish real-Docker behaviour."

The scan calls `patterns "$TIP" …` and `patterns "$CUR" …`. `CLAUDE_HOME_SRC=(… hooks scripts)` (`devcontainer-config/install.sh:146`). `enforcement_files` runs `find claude-home \( -type f -o -type l \)` (`devcontainer-config/cc-isolated.sh:167`).

**Evidence:** `scripts/live-verify-trailer-scan.sh:134-176`, `devcontainer-config/install.sh:146`, `devcontainer-config/cc-isolated.sh:146-169`, `:745-764`

---

## Claim 21: The trailer table (candidates A to E) and the one-line design notes

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:29-46`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the facts used to prune; does not judge the choice.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the facts used to prune candidates; does not judge the choice." · r3: "Covers the factual premises of each row; does not judge the choice."

- `@test "the hook's host_tools regex names exactly host_tool_files, no more"` exists (`test/hooks/live-verify-gate.bats:433`).
- `orig: rc=0` confirms the anchored pattern (`$D/hookprobe.log`).
- The step 6 wording is now limited to that step, which is right: the other mention of the probe is a comment at `devcontainer-config/cc-verify.sh:103`.

**Evidence:** `test/hooks/live-verify-gate.bats:416-441`, `devcontainer-config/cc-verify.sh:103`, `:322`, `$D/hookprobe.log`

---

## Claim 22: The smaller choices: anchored pattern, test file out, step 6's heading is the only text in that step naming the probe, a log row in both lists

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:43-46`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated fact; "only text" is true of printed or prose text, since the command and its error message in that step also hold `--probe-only`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the facts used to prune; does not judge the choice." · r3: "Covers that `.orig` and the bats file are ungated by both lists, and that only step 6's heading says "self-probe"; the same step's error text does name the flag ("--probe-only failed (above)")."

R3: `orig: rc=0`. R5: `not gate scripts/cc-mod-check.sh.orig` and `not gate test/scripts/cc-mod-check.bats`. A grep for "probe" in `cc-verify.sh` gives only `:103`, `:322` and `:323`.

**Evidence:** `hooks/live-verify-gate.sh:119`, `devcontainer-config/cc-verify.sh:322-323`; `h7EgeA/probe.log`; `QEGGC1/floor.log`

---

## Claim 23: Invariants: PATHS, GATE_CODE and the count agree; the scan models one set line and one applying line; the digest does not move ("The brief expected both to change; they need not"); another build edits the skill now

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:50-53`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this change; does not establish that any other hook edit leaves the digest alone.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the digest, the scan's line model, the merge that added the two scan files, `--help`, and the trailers on this branch; line 62's description of the other grep hits is claim 15." · r3: "Covers HEAD; does not establish that a future edit keeps the two unpinned comments in step."

R5: the digest is `77c07e9eabdc0e010ebea89b7886bddd9b08fe61` at both ab8dabce and f351b14c, equal to the pinned value (`test/scripts/live-verify-trailer-scan.bats:302`). The scan script is unchanged from main. The brief's criterion 3 says "update both together". The other build is the locked worktree `wt-2026-12-23-dev-cycle-skill-read-back`.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:293-303`, `scripts/live-verify-trailer-scan.sh:134-166`; `QEGGC1/floor.log`; `7ARbXB/live-verify-trailer-scan.bats.log`

---

## Claim 24: "joined `GATE_CODE` and its copies in merge 6977b1a4 (decision log row 95); the hook already listed them as host tools"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the merge and its first parent; does not cover later edits to row 95. The merge ids f54d2405 and df82044d, cited in both working docs, also resolve to the two mod-check merges.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the digest, the scan's line model, the merge that added the two scan files, `--help`, and the trailers on this branch; line 62's description of the other grep hits is claim 15." · r3: "Covers the pattern before and after that merge and the hook at its first parent; does not cover earlier history of the hook list."

At `6977b1a4^1`, GATE_CODE ends at `^skills/dev-cycle/`; at `6977b1a4` it adds `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`. At `6977b1a4^1`, `host_tools` already holds `cc-exit-scan\.sh|cc-gitdir\.sh`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064` at 6977b1a4, `hooks/live-verify-gate.sh:124` at 6977b1a4^1, `docs/decisions/log.md:118`

---

## Claim 25: "the other hits concern evals and other counts"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:62`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the description of the remaining hits; does not establish that a hit was wrongly left out of the "FP-153, FP-192" list.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r2: "Covers the command's hits and each behavior; only a3f42d18 changes gated files, so only it carries (and needs) trailers." · r3: "Covers the hits of the quoted grep and the glosses of FP-153 and FP-192 (both right); does not establish that no other pattern is relevant."

Most hits fit. FP-157 does not: `symptom:pinned-value-bypasses-the-fail-closed-cost-guard` (`docs/failure-patterns.md:300`) is about a guard and matched on "pinned". Precise version: "evals, other counts and a cost guard". Nothing depends on it.

**Evidence:** `docs/failure-patterns.md:232-344`

---

## Claim 26: Gotchas: the failure-pattern grep and FP-153/FP-192; `--help` prints the header; a comment-only change passes the hook and the scan lists it; the commits carry their trailers

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:61-66`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command's hits and each behavior; only a3f42d18 changes gated files, so only it carries (and needs) trailers.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the digest, the scan's line model, the merge that added the two scan files, `--help`, and the trailers on this branch; line 62's description of the other grep hits is claim 15." · r3: "Covers the help output, the exemption, the scan's stated behaviour and this branch's commits; only a3f42d18 changes gated files, and it carries both trailers."

The command returns FP-153 and FP-192, and the rest are counts, evals and similar. `--help` printed the new launcher lines (R3). The scan's own note reads "a commit that changes only comments or blank lines in a gated file is listed too".

**Evidence:** `docs/failure-patterns.md:296`, `:335`, `scripts/cc-mod-check.sh:44`, `scripts/live-verify-trailer-scan.sh:46-47`; `h7EgeA/probe.log`

---

## Claim 27: "This merge changes gate code (`scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh`, `skills/dev-cycle/`), so it needs a `merge-gate-` entry and shows as image lag … it would still self-merge a change to `scripts/cc-mod-check.sh`"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list under main's pattern, which is what judges this merge; under the branch's own new pattern `scripts/cc-mod-check.sh`, whose header this branch edits, is a fourth gate path, which the list does not say.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers the gate-code list for this merge, the old image's pattern, the fourth note, the cursor and the three call lines; does not establish the pending host runs." · r3: "Covers the three named gate paths, the old pattern not matching the script, and Q-511's text; does not establish the live result, which is still owed."

R5, the branch's paths under main's pattern: `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md`, exactly the three listed.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`; `QEGGC1/floor.log`

---

## Claim 28: "The commits say `Live-verified: no` and `Host-tool-tested: no` … watch Q-511 … already asks for that run … only a printed heading changed there"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:103`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the trailers (in one commit, a3f42d18), Q-511's text and the `cc-verify.sh` diff; does not establish that either run has happened.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers the gate-code list for this merge, the old image's pattern, the fourth note, the cursor and the three call lines; does not establish the pending host runs." · r3: "Covers the three named gate paths, the old pattern not matching the script, and Q-511's text; does not establish the live result, which is still owed."

Q-511: "run `cc-isolated --probe-only ~/claude-workflows; echo "exit $?"`" (`docs/working/watching.md:373`). The `cc-verify.sh` diff is one `say` line.

**Evidence:** `docs/working/watching.md:366-376`, `devcontainer-config/cc-verify.sh:322`

---

## Claim 29: Watch Q-387: "its next reading after this merge prints a fourth note … The older commits to the script all lie before the current cursor, 09bb6e06"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a scan from 09bb6e06 with HEAD standing in for main's tip; does not cover the merge commit itself or a cursor moved before the merge lands.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the gate-code list for this merge, the old image's pattern, the fourth note, the cursor and the three call lines; does not establish the pending host runs." · r3: "Covers a scan from 09bb6e06 with HEAD as main's tip; does not cover commits other branches land first."

The latest reading's `next-cursor` is 09bb6e06 (`docs/working/watching.md:250`). The scan printed "note: the hook's patterns differ between the cursor and the tip" and `commits=12 missing=0`, exit 0. The three commits on main that touch the script (c819b753, a297e7fe, 4365118b) are ancestors of 09bb6e06.

**Evidence:** `docs/working/watching.md:250`, `scripts/live-verify-trailer-scan.sh:170-176`; `h7EgeA/probe.log`

---

## Claim 30: "the lines that call the check (two in `devcontainer-config/Dockerfile`, one in `devcontainer-config/cc-isolated.sh`) are not gate code, so a self-merge could drop them with only a trailer"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:105`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number of calling lines and both patterns; as in Claim 10, does not establish an end-to-end self-merge.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the gate-code list for this merge, the old image's pattern, the fourth note, the cursor and the three call lines; does not establish the pending host runs." · r3: "Covers the three call sites and that GATE_CODE matches neither file; I did not run a full self-merge of such a change."

The calls are at `devcontainer-config/Dockerfile:563` and `:570`, and `devcontainer-config/cc-isolated.sh:749`. R5: neither file is gate code.

**Evidence:** `devcontainer-config/Dockerfile:563`, `:570`, `devcontainer-config/cc-isolated.sh:749`; `QEGGC1/floor.log`

---

## Claim 31: "any manifest-hashed file under `devcontainer-config/`, `install.sh` there, or `scripts/cc-mod-check.sh` is blocked unless … (a change to comments or blank lines only passes without one)"

**Location:** `guides/cc-isolated-usage.md:1075-1081`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gated set, the exemption and the host-tool list; does not establish coverage of commits the hook does not see, which the next sentence says.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the set, the trailer and the exemption; does not cover commits the hook misses, which the same paragraph names." · r3: "Covers the repo files the pattern names, the exemption and the five host tools; does not cover hashed paths with no committed repo counterpart (`projects/*.profile`, the git-ignored `claude-home/` mirror)."

`content: rc=2`, `comment: rc=0`, `hosttrailer: rc=2`, `livetrailer: rc=0` (`$D/hookprobe.log`).

**Evidence:** `hooks/live-verify-gate.sh:119-206`, `$D/hookprobe.log`, `$D/hook-scan.log`

---

## Claim 32: "on 2026-12-23, in the image built from 09bb6e06 with Claude Code 2.1.357, the script printed "refused all four planted mods""

**Location:** `guides/devcontainer-setup.md:212-213`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match with the watch's record and a fresh pass in an image built from the same commit; my run was on Claude Code 2.1.358, so the 2.1.357 detail rests on the record.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1: "Covers agreement with the Q-494 record and a fresh logged-out pass in the same image; does not re-observe 2.1.357 (Claude Code is now 2.1.358 here), the logged-in session, or the managed file's owner and mode." · r2: "Covers agreement with the recorded observation and a fresh run of the script in this image; does not reproduce 2.1.357 (this container now has 2.1.358) or the logged-in session, which rest on the watch's record."

Q-494 records "Claude Code 2.1.357 … printed "refused all four planted mods (3 s)" with exit 0". My run (true as of 20:27): `cc-mod-check: claude 2.1.358 refused all four planted mods (1 s)`, exit 0.

**Evidence:** `docs/working/watching.md:464`, E5b log

---

## Claim 33: "A logged-in session there logged a planted mod as left out and did not run it (watch Q-494 …)"

**Location:** `guides/devcontainer-setup.md:213-215`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the guide agrees with the cited record; does not establish the event.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Unverifiable
**Replicate annotations:** r1: "Covers agreement with the Q-494 record and a fresh logged-out pass in the same image; does not re-observe 2.1.357 (Claude Code is now 2.1.358 here), the logged-in session, or the managed file's owner and mode." · r2: "Covers agreement with the recorded observation and a fresh run of the script in this image; does not reproduce 2.1.357 (this container now has 2.1.358) or the logged-in session, which rest on the watch's record."

The record agrees: "a logged-in session started with a planted mod logged "hooks module left out by cc-plugin-sec-default" for it, and the mod left no marker file". Execution required: re-observing it means planting a mod for a logged-in session, which the script does not do and which I did not attempt. No action needed, since the sentence cites its source correctly.

**Evidence:** `docs/working/watching.md:462-464`

---

## Claim 34: The trailer bullet: "blocks a `git commit` that includes any manifest-hashed file under `devcontainer-config/`, `install.sh` there, or `scripts/cc-mod-check.sh`, unless … passes without one)"

**Location:** `guides/devcontainer-setup.md:287-291`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 29; does not cover commits the hook misses, named two paragraphs later.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers gating, staging and hashing; does not establish that the sequence's steps were run for this change (they are owed, see claim 16)." · r3: "As claim 22; does not cover the commits the hook misses, which the guide names in the next paragraph."

Same set and exemption as Claim 29: `|^scripts/cc-mod-check\.sh$'` ends the pattern (`hooks/live-verify-gate.sh:119`).

**Evidence:** `hooks/live-verify-gate.sh:31`, `:119`; `7ARbXB/live-verify-gate.bats.log`; `h7EgeA/probe.log`

---

## Claim 35: "The install stages `scripts/cc-mod-check.sh` under `claude-home/`, so a change to that script follows this sequence too."

**Location:** `guides/devcontainer-setup.md:327-328`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers staging and hashing, so a change alters the blessed hash; does not establish a real install. The same is true of every file under `scripts/`, which the sentence does not say.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers gating, staging and hashing; does not establish that the sequence's steps were run for this change (they are owed, see claim 16)." · r3: "Covers staging and hashing, so a change alters the blessed hash; I did not run an install."

`CLAUDE_HOME_SRC=(global-instructions/… skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`). `enforcement_files` walks `claude-home` (`devcontainer-config/cc-isolated.sh:167`).

**Evidence:** `devcontainer-config/install.sh:146`, `:340-348`, `devcontainer-config/cc-isolated.sh:146-169`

---

## Claim 36: "the fix is in `judge()` in the script, and in the stub … That commit needs a `Live-verified:` trailer too."

**Location:** `guides/devcontainer-setup.md:451-453`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a code change to the script; the stub's test file alone needs no trailer.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers gating, staging and hashing; does not establish that the sequence's steps were run for this change (they are owed, see claim 16)." · r3: "Covers that a code change to the script is gated; the test file alone is not."

`judge()` holds the wording patterns, for example `*": hooks module left out by "*)` (`scripts/cc-mod-check.sh:112-125`). A non-comment change blocks with status 2 (the hook case's `exit 3` to `exit 0` edit), and the `neighbours` case shows the `.bats` file is not gated.

**Evidence:** `scripts/cc-mod-check.sh:112-125`, `test/hooks/live-verify-gate.bats:195-230`; `7ARbXB/live-verify-gate.bats.log`

---

## Claim 37: Hook header: "any enforcement file (the ones under devcontainer-config/ that the trust manifest hashes, plus install.sh per decision 035, plus scripts/cc-mod-check.sh …), the commit message must carry a `Live-verified:` trailer"

**Location:** `hooks/live-verify-gate.sh:14-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the set and the requirement as narrowed by the header's own NARROWING section, including renames, deletions, mode changes and comment-only edits; does not cover the misses listed under "WHICH COMMITS IT SEES".
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers the gated set, the trailer choice, and comment-only changes, renames, deletions, mode changes and symlinks; the comment about anchoring is claim 21." · r3: "Covers the set, the reason for `Live-verified:`, and the header's NARROWING rules for comments, renames, mode changes, deletions and symlinks; the header's gaps for other checkouts were read, not probed."

Same probe results as Claims 9 and 11. The structural test is `grep -Eq '^(new file mode|deleted file mode|old mode|new mode|rename from|similarity index|Binary files)'` (`:155`).

**Evidence:** `hooks/live-verify-gate.sh:14-41`, `:104-119`, `:140-203`; `h7EgeA/probe.log`; `7ARbXB/live-verify-gate.bats.log`

---

## Claim 38: "Plus scripts/cc-mod-check.sh, which that function lists only as an installed copy under claude-home/. It carries `Live-verified:`, not the host-tool trailer, because `cc-isolated --probe-only` runs it in the container."

**Location:** `hooks/live-verify-gate.sh:115-118`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `enforcement_files()`, the trailer kind and the `--probe-only` path with a stubbed `devcontainer`; does not establish a live container run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers the gated set, the trailer choice, and comment-only changes, renames, deletions, mode changes and symlinks; the comment about anchoring is claim 21." · r3: "Covers the set, the reason for `Live-verified:`, and the header's NARROWING rules for comments, renames, mode changes, deletions and symlinks; the header's gaps for other checkouts were read, not probed."

The case shows `Host-tool-tested:` alone gives status 2 and `Live-verified:` gives 0. `--probe-only` reaches `probe_mods` through `finish_probe` (`devcontainer-config/cc-isolated.sh:1014`, `:768`, `:749`).

**Evidence:** `devcontainer-config/cc-isolated.sh:146-169`, `:745-768`, `:1009-1016`, `test/hooks/live-verify-gate.bats:195-206`; `CuXnuk/iso.log`; `7ARbXB/live-verify-gate.bats.log`

---

## Claim 39: "Not end-anchored, like `enforcement`: a stray sibling such as cc-push.sh.orig is gated too"

**Location:** `hooks/live-verify-gate.sh:125-126`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison with `enforcement`; the statement about `host_tools` itself holds.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

`enforcement` is now anchored for two entries, `install\.sh$` (older) and `^scripts/cc-mod-check\.sh$` (this branch). Probe: `isolated.orig: rc=2` but `orig: rc=0` for `scripts/cc-mod-check.sh.orig`. The branch did not edit this line, but it added the second exception. Precise version: "like most of `enforcement`". It is a comment-only edit, so it needs no trailer.

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `$D/hookprobe.log`

---

## Claim 40: "scripts/build-loop.sh, cc-mod-check.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:574-577`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers equality with `GATE_CODE`; does not establish that a test keeps it so (none does, and the docs say so).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement with GATE_CODE today; no test keeps it so." · r3: "Covers equality with the variable at HEAD; no test holds this copy."

It names the same nine entries as `GATE_CODE='^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1065`).

**Evidence:** `scripts/build-loop.sh:572-577`, `scripts/lib/dev-cycle-read.sh:1065`

---

## Claim 41: "The launcher … runs it plain before each session and on --probe-only, and a non-zero exit stops the launch."

**Location:** `scripts/cc-mod-check.sh:12-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both launcher paths for exits 0, 1, 3, 4, 126 and 127 with a stubbed devcontainer CLI; does not establish how the real `devcontainer exec` returns a status (Q-511), nor the older build sentence, since there is no Docker here.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every path in `main` that reaches `claude`, with a stubbed `devcontainer`; does not establish how the real `devcontainer exec` hands back a failing status (Q-511 names this gap)." · r3: "Covers both launcher paths with a stubbed CLI, for exits 0, 1, 3 and 4 and a missing or unrunnable script; does not establish how the real `devcontainer exec` passes a status back."

The call has no argument: `devcontainer exec "$@" /opt/claude-workflows/scripts/cc-mod-check.sh` (`devcontainer-config/cc-isolated.sh:749`). Any other status ends in `return 1`, which stops the script under `set -euo pipefail`. The only line that starts claude (`:1058`) comes after `finish_probe`.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-775`, `:1009-1058`, `$D/launch.log`

---

## Claim 42: "scripts/cc-mod-check.sh because the image build and every launch go on only when it passes. All reach a session only from a release"

**Location:** `scripts/lib/dev-cycle-read.sh:1061`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the launch half by execution and the build half by reading the two bare `RUN` lines; does not establish a real image build (no Docker) or that a cached layer reruns the check.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the launch side by execution and the build side by reading the two `RUN` lines; does not establish a real build." · r3: "Covers builds and `cc-isolated` launches, and that the launcher runs the image's copy; does not cover sessions started without `cc-isolated`."

`RUN /opt/claude-workflows/scripts/cc-mod-check.sh` (`devcontainer-config/Dockerfile:570`) has nothing that masks its status. The build and the launcher both run the installed image copy.

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/cc-isolated.sh:749`, `$D/launch.log`

---

## Claim 43: "which mirror `enforcement_files()` and `host_tool_files()`, the owners of the lists, plus `install.sh` and `scripts/cc-mod-check.sh`"

**Location:** `skills/code-review/SKILL.md:763-767`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the description of the two patterns; does not establish that a review run acts on it.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the set description; does not establish that a review run follows the mechanic." · r3: "Covers the two additions beyond the owner functions; the hook does not mirror `projects/*.profile` or the installed `claude-home/`, which are not repo paths."

`install\.sh$` and `^scripts/cc-mod-check\.sh$` are the two entries in `enforcement` that `enforcement_files()` does not list under those paths.

**Evidence:** `hooks/live-verify-gate.sh:111-127`, `devcontainer-config/cc-isolated.sh:146-223`

---

## Claim 44: The PATHS line ("PATHS being GATE_CODE's (a test pins the line)") and step 7's rule ("a test holds this copy to it")

**Location:** `skills/dev-cycle/SKILL.md:305-306`, `skills/dev-cycle/SKILL.md:932`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both copies and their tests; a pathspec compares case-sensitively while the gate lower-cases (already overridden, 2026-10-13).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers agreement with `GATE_CODE` and the paste under bash, sh and zsh (where present) with a stub installer; does not establish a real install." · r3: "Covers every number and copy in the skill; the wording "the gate that runs differs" at `:307` is out of the brief's scope and already deferred (C6)."

PATHS has nine entries, one for each file or directory GATE_CODE names. The tests use `grep -cxF` on the whole line for both copies.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:637-644`, `:931-935`; `aVSVaC/orch.log`

---

## Claim 45: The paste and its prose: "the installer runs only after all twelve checks counted (the `cd`, the tip, PATHS' nine and the installer)"

**Location:** `skills/dev-cycle/SKILL.md:326-332`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers installing at 12 of 12, refusing when any one path (the mod check included) differs, and broken-line copies, under bash, sh and any zsh, with a stub installer; does not run the real `install.sh`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers agreement with `GATE_CODE` and the paste under bash, sh and zsh (where present) with a stub installer; does not establish a real install." · r3: "Covers the paste with a stub installer under bash, sh and (where present) zsh, whole and broken into lines; does not cover the real `install.sh`."

1 + 1 + 9 + 1 = 12, matching `case "$n" in 12)` and "of 12 checks passed". The test that shows the mod-check-only refusal is "SKILL.md step 0.1's release paste installs from a checkout at main's tip and refuses…" (`test/scripts/build-loop-orchestrator.bats:678`). Its loop changes one path at a time and expects exactly "PATH changed after M", "11 of 12 checks passed" and no install. PATHS is read from the skill, so the mod check is one of its turns.

**Evidence:** `skills/dev-cycle/SKILL.md:326-335`, `test/scripts/build-loop-orchestrator.bats:678-732`; `aVSVaC/orch.log`

---

## Claim 46: the unchanged scan reads the changed pattern correctly ("What it reads", header)

**Location:** `scripts/live-verify-trailer-scan.sh:31-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers parsing the widened `enforcement` line at the tip and the old one at the cursor; does not cover what its header lists as unseen.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none

The set line still fits `^$name=\'([^\']+)\'$`. A scan across the change exits 0 (E3b), and the new case reports `missing $SHA Live-verified scripts/cc-mod-check.sh`.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:75-79`, E1 log, E3b log

---

## Claim 47: Hook test names and comments ("gated by Live-verified, though the manifest hashes only its installed copy"; "neighbours … are not gated"; "Moved to an ungated name, it is still gated")

**Location:** `test/hooks/live-verify-gate.bats:195-230`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each name and comment matches what the case asserts; deletion, symlink and mode change of this path are not in the suite (probed in R3).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers the two hook cases, the scan case at `test/scripts/live-verify-trailer-scan.bats:75`, and the added paths in the check, merge and orchestrator suites; does not establish the full suite, which I did not run." · r3: "Covers that each asserts what its name or comment says and passes; I did not repeat pass 1's mutation run."

Both cases pass. The rename part runs `git mv scripts/cc-mod-check.sh scripts/mods.sh` and expects status 2.

**Evidence:** `test/hooks/live-verify-gate.bats:195-230`; `7ARbXB/live-verify-gate.bats.log`

---

## Claim 48: "the mod check, gated outside devcontainer-config/, is judged as an enforcement file"

**Location:** `test/scripts/live-verify-trailer-scan.bats:75-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the scan reading the changed pattern from the real hook; does not test a cursor older than the pattern change (R3 did).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers the two hook cases, the scan case at `test/scripts/live-verify-trailer-scan.bats:75`, and the added paths in the check, merge and orchestrator suites; does not establish the full suite, which I did not run." · r3: "Covers that each asserts what its name or comment says and passes; I did not repeat pass 1's mutation run."

The case expects `missing $SHA Live-verified scripts/cc-mod-check.sh` for the commit with only `Host-tool-tested:`, and passes. R3's scan from before f54d2405 also lists the older commit 4365118b, so the new pattern applies backwards as the script's header says.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:75-79`; `7ARbXB/live-verify-trailer-scan.bats.log`; `h7EgeA/probe.log`

---

## Claim 49: The floor and approved-merge cases treat the mod check as gate code, and its `.orig` and `.bats` neighbours as not

**Location:** `test/scripts/build-loop-check.bats:274`, `test/scripts/build-loop-check.bats:284`, `test/scripts/build-loop-merge.bats:371`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the floor's gate word and the required `merge-gate-` heading; does not cover `--check-fix` or `image_cleared` with this path, which read the same variable.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers the two hook cases, the scan case at `test/scripts/live-verify-trailer-scan.bats:75`, and the added paths in the check, merge and orchestrator suites; does not establish the full suite, which I did not run." · r3: "Covers that each asserts what its name or comment says and passes; I did not repeat pass 1's mutation run."

`scripts/cc-mod-check.sh "$GATE"` is in the refuse list, and the two neighbours are in `pass`. The merge case loops over `for g in scripts/build-loop.sh scripts/cc-mod-check.sh …`.

**Evidence:** `test/scripts/build-loop-check.bats:271-290`, `test/scripts/build-loop-merge.bats:370-378`; `aVSVaC/check.log`; `aVSVaC/merge.log`

---

## Claim 50: Commit message a3f42d18

**Location:** `a3f42d18` (commit message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the body and both trailers; "a self-merge cannot land a change to it" holds only once a release installs this gate (claim 16).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every statement and that both trailers sit where the scan reads them; "a self-merge cannot land a change" holds only once a release installs this gate (Claim 25)." · r3: "Covers every statement about the code and that both trailers are present in a form the scan accepts; the promised live runs are still owed."

"Counts twelve checks" and "the digest … does not move" hold (claims 26 and 14). The commit changes both trailer kinds' files and carries both trailers. In `devcontainer-config/cc-verify.sh` it changes one heading line. There is no `docker` in this sandbox, as the trailer says.

**Evidence:** `$D/scan.log`, `$D/hook-scan.log`, `devcontainer-config/cc-verify.sh:322`

---

## Claim 51: Commit message 61321382 ("rubric A1-A6, C1-C5", "Four Consider findings are declined", "no red", "Size: 119 code lines against main")

**Location:** `61321382` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the IDs, the counts and "wording only"; does not re-judge the declined findings.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the counts and the content; does not judge whether skipping self-eval was right. It touches no gated file, so it needs no trailer." · r3: "Covers the counts, the rubric references and "the two skill files change only a path, counts and one name"; it does not claim, and I did not find, that A5's exemption also reached the README (claim 2b)."

- **Rubric:** it marks A1 to A6 and C1 to C5 fixed and has no red item. C6 to C9 have four override-log rows.
- **Size:** pr-prep step 1a's `git diff --numstat` command prints 119 at 61321382, and 119 at HEAD. I ran it in `$D/sim` against ab8dabce, exit 0, after 04:27:19Z; its output went to the console and not to a log.
- **Skill files:** the two change only the path, the counts and one name.
- **Trailers:** it touches no gated file, so it needs none.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md`, `docs/reviews/override-log.md`, `workflows/pr-prep.md:88-92`, `$D/scan.log`

---

## Claim 52: "one finding from the fix-drift check on 61321382" (f351b14c)

**Location:** `f351b14c` (commit message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the origin of the edit only; the subject line ("say where the mod check is staged") does match its two-line diff. The fourth commit, d3ab770b, is a plain merge of main with no claim to check.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Verified
**Replicate annotations:** r2: "Covers only whether that check ran and gave one finding; the edit it made is accurate (Claim 32), and the merge commit d3ab770b makes no claim and has no conflict edits." · r3: "Covers the content of both commits; the fix-drift run itself left no record I found, so its "one finding" rests on the message."

I found no output of that check in the branch's files (paraphrased — no quote available because the claim covers absence of a record). To verify it, the loop would need to point to the check's findings file.

**Evidence:** `guides/devcontainer-setup.md:327-328`

---

## Escalations

None. All three replicates wrote that nothing needs escalating.

## Verdict stability

- Clusters: 52; surfaced by two or more replicates: 50; all reporting replicates agree: 44 (88%)
- Disagreements:
- Claim 14: r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
- Claim 15: r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
- Claim 17: r1=Verified (compound) · r2=Verified · r3=Mostly accurate
- Claim 25: r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate
- Claim 33: r1=Verified (compound) · r2=Verified (compound) · r3=Unverifiable
- Claim 52: r1=Unverifiable · r2=Unverifiable · r3=Verified
