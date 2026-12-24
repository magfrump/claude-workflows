Commit: f351b14c

# Code Fact-Check Report

**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-23-mod-check-gate-code`
**Scope:** `git diff main...HEAD` (main ab8dabce) and the four commit messages. This loop's own records under `docs/reviews/` are left out.
**Checked:** 2026-12-23 (runs 2026-12-24T04:24Z to 04:29Z)
**Total claims checked:** 31
**Summary:** 25 verified, 4 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`. The worktree is clean and still at f351b14c, and no probe process is left running.

**Provenance for every "executed" claim.**
- `$D` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-mod-check-gate-code/p2/fc.dFho`
- The working directory was `$D/clone`, a clone at f351b14c, unless the table says otherwise.

| Log | Command (each under `timeout`) | Exit / result | Started (UTC) |
|---|---|---|---|
| `$D/hook-scan.log` | `bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats` | 0, 69 of 69 | 04:24:34 |
| `$D/orch.log` | `bats test/scripts/build-loop-orchestrator.bats -f "GATE_CODE\|release paste"` | 0, 4 of 4 | 04:24:34, second in that script |
| `$D/launch.log` | `bats test/cc-isolated-functions.bats -f 'mod check:\|PAYLOAD is hashed'` | 0, 12 of 12 | 04:26:08 |
| `$D/check.log` | `bats test/scripts/build-loop-check.bats -f 'floor\|Paths'` | 0, 11 of 11 | same script |
| `$D/merge.log` | `bats test/scripts/build-loop-merge.bats -f "gate's own code"` | 0, 1 of 1 | same script |
| `$D/ccverify.log` | `bats test/cc-verify.bats` | 0 | same script |
| `$D/hookprobe.log` | `bash $D/hookprobe.sh $D` (own throwaway repo, the worktree's hook) | statuses quoted in the claims | 04:27:19 |
| `$D/enf.log` | `enforcement_files` from `cc-isolated.sh`, on a made-up config dir | lists `claude-home/scripts/cc-mod-check.sh` | after 04:27:19 |
| `$D/scan.log` | `bash scripts/live-verify-trailer-scan.sh 09bb6e06`, cwd `$D/sim`, main simulated as ab8dabce plus this branch | scan completed, `missing=0` | after 04:27:19 |
| `$D/imagecheck.log` | `/opt/claude-workflows/scripts/cc-mod-check.sh`, cwd `$D/sim` | 0 | after 04:27:19 |
| `$D/mut.log` | three mutations, then the affected suites | each mutation turns the expected cases red | 04:28:03 |

---

## Claim 1: "live ones: `scripts/lite-review.py`, `scripts/cc-mod-check.sh`, `test/skills/generate-reports.bash`"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which tracked callers outside `archive/`, `docs/` and `runs/` start headless claude; does not establish that each meets every clause of the rule. For example, the mod check's working directory holds a planted skill, so it is not empty.
**Legibility-target:** for-orchestrator-synthesis

The mod check runs `run -p hi --tools "" --strict-mcp-config …` (`scripts/cc-mod-check.sh:110`), with no `--bare`. The other hits are stubs, lint data or prose (paraphrased — no quote available because the claim covers absence of other callers).

**Evidence:** `scripts/cc-mod-check.sh:89-110`, `scripts/lite-review.py:247-255`, `test/skills/generate-reports.bash:333`

---

## Claim 2a: "enforcement file (`scripts/cc-mod-check.sh` included) … or a host-only tool (`cc-push.sh`, `cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-verify.sh`, `cc-first-open.sh`)"

**Location:** `README.md:162`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parenthesis, the five host-tool names and which trailer each kind needs; does not establish that every commit is seen (known gaps, Q-379).
**Legibility-target:** for-orchestrator-synthesis

The pattern is `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'` (`hooks/live-verify-gate.sh:127`).

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `$D/hook-scan.log`

---

## Claim 2b: "blocks a `git commit` touching a cc-isolated enforcement file … unless the message carries a `Live-verified:` trailer"

**Location:** `README.md:162`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the word "unless"; does not establish anything about the trailer names, which are right.
**Legibility-target:** for-author

A change to comments only passes without a trailer: `comment: rc=0` (`$D/hookprobe.log`). Both guides and log row 96 now state this exemption, and this line does not. The gap is older than the branch, but the line is edited here. Precise version: add "(a change to comments or blank lines only passes)".

**Evidence:** `hooks/live-verify-gate.sh:29-39`, `$D/hookprobe.log`

---

## Claim 3: "a container whose hash is not the currently blessed one is rebuilt. When the self-probe and then the mod check pass, this hash is recorded as "verified live""

**Location:** `devcontainer-config/Dockerfile:497-498`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order and the receipt, with a stubbed devcontainer CLI; does not establish a real Docker launch (Q-511).
**Legibility-target:** for-orchestrator-synthesis

`finish_probe` starts with `probe_mods "$@" || return 1` and then runs `record_verified_live` (`devcontainer-config/cc-isolated.sh:767-769`). Both callers run it after `probe_boundary`. A mismatched hash leads to `devcontainer up --remove-existing-container` in `main`.

**Evidence:** `devcontainer-config/cc-isolated.sh:766-775`, `:1009-1048`, `$D/launch.log`

---

## Claim 4: "6. --probe-only: build, boot, self-probe and mod-check the staged config"

**Location:** `devcontainer-config/cc-verify.sh:322`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the `--probe-only` path does in this tree's launcher; does not establish a real run. The step uses the installed launcher (`LAUNCHER="$CFG/cc-isolated.sh"`, `:26`), so an install older than df82044d would not mod-check.
**Legibility-target:** for-orchestrator-synthesis

The step runs `"$LAUNCHER" --probe-only "$WS"` (`:323`). In the launcher that is `devcontainer up --remove-existing-container`, `probe_boundary`, then `finish_probe`.

**Evidence:** `devcontainer-config/cc-verify.sh:26`, `:322-325`, `devcontainer-config/cc-isolated.sh:1009-1016`

---

## Claim 5: Decision-log row 96 (gate code and enforcement file; what a change needs; why `Live-verified:`)

**Location:** `docs/decisions/log.md:119`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern matches, the comment-only wording, the `--probe-only` reason and the linked rows; does not establish that the installed gate enforces it before a release (see claim 16).
**Legibility-target:** for-orchestrator-synthesis

The floor and approved-merge cases pass with the path and fail without it (`$D/mut.log`). Hook: `content: rc=2`, `comment: rc=0`, `livetrailer: rc=0` (`$D/hookprobe.log`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`, `hooks/live-verify-gate.sh:119`, `$D/check.log`, `$D/merge.log`

---

## Claim 6: "Every copy, count and prose list follows. The skill's "PATHS' nine" gains a pin; the `build-loop.sh` header and the comment above `GATE_CODE` stay kept by hand."

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:9`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the copies found by searching for `GATE_CODE`, the pattern text and the script names; does not establish that a list worded some other way is absent.
**Legibility-target:** for-orchestrator-synthesis

The pin is `(the ${q}cd$q, the tip, PATHS' nine and the installer)` in the step 0 text test (`test/scripts/build-loop-orchestrator.bats:786`). This fixes pass 1's one Incorrect claim.

**Evidence:** `skills/dev-cycle/SKILL.md:306`, `:326`, `:331-332`, `:932`, `scripts/build-loop.sh:574-577`, `$D/orch.log`

---

## Claim 7: The test specification table

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:23-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five rows against existing, passing cases; does not establish coverage beyond them.
**Legibility-target:** for-orchestrator-synthesis

PATHS has nine words, and the test computes `L="$P devcontainer-config/install.sh"; n=$(( $(wc -w <<<"$L") + 2 ))`, which is 12.

**Evidence:** `test/hooks/live-verify-gate.bats:195-230`, `test/scripts/live-verify-trailer-scan.bats:75-79`, `$D/orch.log`, `$D/check.log`, `$D/merge.log`, `$D/hook-scan.log`

---

## Claim 8: "**Task status**: in-progress (implementing)"

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:5`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status line only; does not affect the plan's technical content.
**Legibility-target:** for-author

All three steps are in the branch and review pass 1 is recorded as done. Commit 61321382 edited this file and left the line. The research doc already reads `in-progress (implementation and review)` (`docs/working/research-2026-12-23-mod-check-gate-code.md:6`).

**Evidence:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:5`, `docs/working/research-2026-12-23-mod-check-gate-code.md:6`

---

## Claim 9: The bypass-family table, all nine rows

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:15-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's statement about the hook, gate, scan and lists; does not establish that no other family exists. The `git -C` row was read in the hook's header and Q-387, not probed.
**Legibility-target:** for-orchestrator-synthesis

- **Hook statuses:** `rename: rc=2`, `delete: rc=2`, `symlink: rc=2`, `modechange: rc=2`, `shebang: rc=0`, `othercase: rc=0` (`$D/hookprobe.log`).
- **Merge gate:** it lists both sides of a rename (`gate_git diff-tree -r --no-renames --raw -z`, `scripts/build-loop.sh:1916`) and matches lower-cased paths (`"${lps[$i]}" =~ $GATE_CODE`, `:1955`).
- **Helper files:** the script has no `source` line (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `$D/hookprobe.log`, `scripts/build-loop.sh:1915-1955`, `scripts/cc-mod-check.sh:1-170`

---

## Claim 10: "This change can close no more of these: the open ones need other paths in the lists, or a release."

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:25`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what would close each family the table leaves uncovered; does not dispute that they are out of this change's scope.
**Legibility-target:** for-author

The sentence fits the Dockerfile and launcher row, the test-file row and the old-image row. It does not fit two others:
- **`git -C DIR commit`:** the hook reads `git diff --cached --name-only` in its own directory, whatever paths are listed.
- **Shebang:** `'#'*) continue ;;` (`hooks/live-verify-gate.sh:184`) applies to every listed file.

Both need a change to the hook's logic. Precise version: "the open ones need other paths in the lists, a change to the hook's own logic, or a release."

**Evidence:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:17-23`, `hooks/live-verify-gate.sh:102`, `:184`

---

## Claim 11: Failure narratives 1 to 4

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:29-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named guards and the count arithmetic; does not establish an install by an 11-count paste, which I read from the `case` and did not run. "Every image build" leaves out Docker layer caching.
**Legibility-target:** for-orchestrator-synthesis

With the paste's count set back to 11, the test fails with `want a count of 12 before the installer` (`$D/mut.log`). The scan refuses a pattern line it `does not model` (`scripts/live-verify-trailer-scan.sh`, `patterns()`), and its suite copies the real hook.

**Evidence:** `$D/mut.log`, `test/scripts/live-verify-trailer-scan.bats:24`, `$D/hook-scan.log`

---

## Claim 12: "What exists": readers of `GATE_CODE`, the search, the table of copies, the hook's two patterns, where the script runs, how it is hashed

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:10-25`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a rerun of the named search and each table row; does not establish that the search terms would catch a differently worded list. The search also hits log rows and roadmap prose that hold no copy.
**Legibility-target:** for-orchestrator-synthesis

On main the orchestrator suite pinned "all eleven checks counted" but not "PATHS' eight". `CLAUDE_HOME_SRC=(… hooks scripts)` (`devcontainer-config/install.sh:146`) stages the script, and `enforcement_files` lists `claude-home/scripts/cc-mod-check.sh` (`$D/enf.log`).

**Evidence:** `scripts/build-loop.sh:1955`, `:2945`, `:3045`, `scripts/lib/dev-cycle-read.sh:1097`, `devcontainer-config/Dockerfile:563`, `:570`, `$D/enf.log`

---

## Claim 13: The trailer table (candidates A to E) and the one-line design notes

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:29-46`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the facts used to prune; does not judge the choice.
**Legibility-target:** for-orchestrator-synthesis

- `@test "the hook's host_tools regex names exactly host_tool_files, no more"` exists (`test/hooks/live-verify-gate.bats:433`).
- `orig: rc=0` confirms the anchored pattern (`$D/hookprobe.log`).
- The step 6 wording is now limited to that step, which is right: the other mention of the probe is a comment at `devcontainer-config/cc-verify.sh:103`.

**Evidence:** `test/hooks/live-verify-gate.bats:416-441`, `devcontainer-config/cc-verify.sh:103`, `:322`, `$D/hookprobe.log`

---

## Claim 14: Invariants, prior art (6977b1a4, row 95), and the gotchas on FP-153, FP-192, `--help` and comment-only commits

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:50-66`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the digest, the scan's line model, the merge that added the two scan files, `--help`, and the trailers on this branch; line 62's description of the other grep hits is claim 15.
**Legibility-target:** for-orchestrator-synthesis

- **Digest:** the suite's digest case passes unchanged. Its filter replaces the value with `''` (`test/scripts/live-verify-trailer-scan.bats:301`).
- **Prior art:** at 6977b1a4's first parent, the hook's `host_tools` already held both scan files.
- **Trailers:** a simulated scan over this branch reports `missing=0` (`$D/scan.log`).

**Evidence:** `$D/hook-scan.log`, `$D/scan.log`, `test/scripts/live-verify-trailer-scan.bats:297-302`

---

## Claim 15: "the other hits concern evals and other counts"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:62`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the description of the remaining hits; does not establish that a hit was wrongly left out of the "FP-153, FP-192" list.
**Legibility-target:** for-author

Most hits fit. FP-157 does not: `symptom:pinned-value-bypasses-the-fail-closed-cost-guard` (`docs/failure-patterns.md:300`) is about a guard and matched on "pinned". Precise version: "evals, other counts and a cost guard". Nothing depends on it.

**Evidence:** `docs/failure-patterns.md:232-344`

---

## Claim 16: "For the dev cycle": release, live check owed, watch Q-387, still open

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:102-105`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate-code list for this merge, the old image's pattern, the fourth note, the cursor and the three call lines; does not establish the pending host runs.
**Legibility-target:** for-orchestrator-synthesis

- **Old gate:** the running image is at 09bb6e06, and its pattern is `^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|…` (`/opt/claude-workflows/scripts/lib/dev-cycle-read.sh:1064`), without the mod check.
- **Fourth note:** the simulated scan prints `note: the hook's patterns differ between the cursor and the tip`.
- **Cursor:** c819b753, a297e7fe and 4365118b are all ancestors of 09bb6e06, the last `next-cursor` in Q-387.
- **Call lines:** `devcontainer-config/Dockerfile:563`, `:570` and `devcontainer-config/cc-isolated.sh:749`.

**Evidence:** `$D/scan.log`, `docs/working/watching.md:177`, `:366`

---

## Claim 17: "any manifest-hashed file under `devcontainer-config/`, `install.sh` there, or `scripts/cc-mod-check.sh` is blocked unless … (a change to comments or blank lines only passes without one)"

**Location:** `guides/cc-isolated-usage.md:1075-1081`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gated set, the exemption and the host-tool list; does not establish coverage of commits the hook does not see, which the next sentence says.
**Legibility-target:** for-orchestrator-synthesis

`content: rc=2`, `comment: rc=0`, `hosttrailer: rc=2`, `livetrailer: rc=0` (`$D/hookprobe.log`).

**Evidence:** `hooks/live-verify-gate.sh:119-206`, `$D/hookprobe.log`, `$D/hook-scan.log`

---

## Claim 18: "Seen to pass: on 2026-12-23, in the image built from 09bb6e06 with Claude Code 2.1.357 …"

**Location:** `guides/devcontainer-setup.md:212-215`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with the Q-494 record and a fresh logged-out pass in the same image; does not re-observe 2.1.357 (Claude Code is now 2.1.358 here), the logged-in session, or the managed file's owner and mode.
**Legibility-target:** for-orchestrator-synthesis

Q-494 reads `both observations made in the image 09bb6e06, Claude Code 2.1.357, on 2026-12-23`, with the mod `left out by cc-plugin-sec-default` and no marker file. My run printed `claude 2.1.358 refused all four planted mods (1 s)`, exit 0, and the image's `.manifest` says `commit=09bb6e06…`.

**Evidence:** `docs/working/watching.md:462`, `$D/imagecheck.log`

---

## Claim 19: The trailer bullet, "The install stages `scripts/cc-mod-check.sh` under `claude-home/` …", and "That commit needs a `Live-verified:` trailer too."

**Location:** `guides/devcontainer-setup.md:287-293`, `:327-328`, `:453`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers gating, staging and hashing; does not establish that the sequence's steps were run for this change (they are owed, see claim 16).
**Legibility-target:** for-orchestrator-synthesis

A change to the script changes a hashed file (`claude-home/scripts/cc-mod-check.sh` in `$D/enf.log`), so it changes the blessed hash. A fix in `judge()` changes non-comment lines, so the hook blocks it without the trailer (`content: rc=2`).

**Evidence:** `devcontainer-config/install.sh:146`, `:348`, `devcontainer-config/cc-isolated.sh:146-169`, `$D/enf.log`, `$D/hookprobe.log`

---

## Claim 20: The hook's "WHAT IT ENFORCES" text and the comment above `enforcement`

**Location:** `hooks/live-verify-gate.sh:13-18`, `:111-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gated set, the trailer choice, and comment-only changes, renames, deletions, mode changes and symlinks; the comment about anchoring is claim 21.
**Legibility-target:** for-orchestrator-synthesis

The pattern ends `…|install\.sh$|egress/)|^scripts/cc-mod-check\.sh$'` (`:119`). `enforcement_files` lists the script only as `claude-home/scripts/cc-mod-check.sh`. The header's NARROWING paragraph states the comment-only exemption. Without the new alternative, hook case 10 and scan case 50 fail (`$D/mut.log`).

**Evidence:** `hooks/live-verify-gate.sh:102-206`, `$D/hookprobe.log`, `$D/enf.log`, `$D/mut.log`

---

## Claim 21: "Not end-anchored, like `enforcement`: a stray sibling such as cc-push.sh.orig is gated too"

**Location:** `hooks/live-verify-gate.sh:125-126`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison with `enforcement`; the statement about `host_tools` itself holds.
**Legibility-target:** for-author

`enforcement` is now anchored for two entries, `install\.sh$` (older) and `^scripts/cc-mod-check\.sh$` (this branch). Probe: `isolated.orig: rc=2` but `orig: rc=0` for `scripts/cc-mod-check.sh.orig`. The branch did not edit this line, but it added the second exception. Precise version: "like most of `enforcement`". It is a comment-only edit, so it needs no trailer.

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `$D/hookprobe.log`

---

## Claim 22: "scripts/build-loop.sh, cc-mod-check.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:574-577`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers equality with `GATE_CODE`; does not establish that a test keeps it so (none does, and the docs say so).
**Legibility-target:** for-orchestrator-synthesis

It names the same nine entries as `GATE_CODE='^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1065`).

**Evidence:** `scripts/build-loop.sh:572-577`, `scripts/lib/dev-cycle-read.sh:1065`

---

## Claim 23: "The launcher … runs it plain before each session and on --probe-only, and a non-zero exit stops the launch."

**Location:** `scripts/cc-mod-check.sh:12-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both launcher paths for exits 0, 1, 3, 4, 126 and 127 with a stubbed devcontainer CLI; does not establish how the real `devcontainer exec` returns a status (Q-511), nor the older build sentence, since there is no Docker here.
**Legibility-target:** for-orchestrator-synthesis

The call has no argument: `devcontainer exec "$@" /opt/claude-workflows/scripts/cc-mod-check.sh` (`devcontainer-config/cc-isolated.sh:749`). Any other status ends in `return 1`, which stops the script under `set -euo pipefail`. The only line that starts claude (`:1058`) comes after `finish_probe`.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-775`, `:1009-1058`, `$D/launch.log`

---

## Claim 24: "scripts/cc-mod-check.sh because the image build and every launch go on only when it passes. All reach a session only from a release"

**Location:** `scripts/lib/dev-cycle-read.sh:1061`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the launch half by execution and the build half by reading the two bare `RUN` lines; does not establish a real image build (no Docker) or that a cached layer reruns the check.
**Legibility-target:** for-orchestrator-synthesis

`RUN /opt/claude-workflows/scripts/cc-mod-check.sh` (`devcontainer-config/Dockerfile:570`) has nothing that masks its status. The build and the launcher both run the installed image copy.

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/cc-isolated.sh:749`, `$D/launch.log`

---

## Claim 25: "which mirror `enforcement_files()` and `host_tool_files()`, the owners of the lists, plus `install.sh` and `scripts/cc-mod-check.sh`"

**Location:** `skills/code-review/SKILL.md:763-767`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the description of the two patterns; does not establish that a review run acts on it.
**Legibility-target:** for-orchestrator-synthesis

`install\.sh$` and `^scripts/cc-mod-check\.sh$` are the two entries in `enforcement` that `enforcement_files()` does not list under those paths.

**Evidence:** `hooks/live-verify-gate.sh:111-127`, `devcontainer-config/cc-isolated.sh:146-223`

---

## Claim 26: The PATHS line, the paste's `12`, "all twelve checks … PATHS' nine", and the step 7 heading rule

**Location:** `skills/dev-cycle/SKILL.md:306`, `:326`, `:331-332`, `:932`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with `GATE_CODE` and the paste under bash, sh and zsh (where present) with a stub installer; does not establish a real install.
**Legibility-target:** for-orchestrator-synthesis

Nine paths, the installer, the `cd` and the tip make 12. The test that shows both outcomes is "SKILL.md step 0.1's release paste installs from a checkout at main's tip and refuses …":
- **Installs:** `both "$R" "$M" ran`.
- **Refuses:** `for p in $L` changes each path alone, `scripts/cc-mod-check.sh` included. It expects exactly `release refused: <path> changed after M …`, `11 of 12 checks passed`, exit 1 and no install.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:637-644`, `:677-727`, `:931-935`, `$D/orch.log`, `$D/mut.log`

---

## Claim 27: New and changed test names and comments

**Location:** `test/hooks/live-verify-gate.bats:195-230`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two hook cases, the scan case at `test/scripts/live-verify-trailer-scan.bats:75`, and the added paths in the check, merge and orchestrator suites; does not establish the full suite, which I did not run.
**Legibility-target:** for-orchestrator-synthesis

All pass. Removing the path from the hook's pattern or from `GATE_CODE` turns the matching cases red.

**Evidence:** `$D/hook-scan.log`, `$D/check.log`, `$D/merge.log`, `$D/orch.log`, `$D/mut.log`

---

## Claim 28: Commit message a3f42d18

**Location:** `a3f42d18` (commit message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the body and both trailers; "a self-merge cannot land a change to it" holds only once a release installs this gate (claim 16).
**Legibility-target:** for-orchestrator-synthesis

"Counts twelve checks" and "the digest … does not move" hold (claims 26 and 14). The commit changes both trailer kinds' files and carries both trailers. In `devcontainer-config/cc-verify.sh` it changes one heading line. There is no `docker` in this sandbox, as the trailer says.

**Evidence:** `$D/scan.log`, `$D/hook-scan.log`, `devcontainer-config/cc-verify.sh:322`

---

## Claim 29: Commit message 61321382 ("rubric A1-A6, C1-C5", "Four Consider findings are declined", "no red", "Size: 119 code lines against main")

**Location:** `61321382` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the IDs, the counts and "wording only"; does not re-judge the declined findings.
**Legibility-target:** for-orchestrator-synthesis

- **Rubric:** it marks A1 to A6 and C1 to C5 fixed and has no red item. C6 to C9 have four override-log rows.
- **Size:** pr-prep step 1a's `git diff --numstat` command prints 119 at 61321382, and 119 at HEAD. I ran it in `$D/sim` against ab8dabce, exit 0, after 04:27:19Z; its output went to the console and not to a log.
- **Skill files:** the two change only the path, the counts and one name.
- **Trailers:** it touches no gated file, so it needs none.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md`, `docs/reviews/override-log.md`, `workflows/pr-prep.md:88-92`, `$D/scan.log`

---

## Claim 30: "one finding from the fix-drift check on 61321382" (f351b14c)

**Location:** `f351b14c` (commit message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the origin of the edit only; the subject line ("say where the mod check is staged") does match its two-line diff. The fourth commit, d3ab770b, is a plain merge of main with no claim to check.
**Legibility-target:** for-orchestrator-synthesis

I found no output of that check in the branch's files (paraphrased — no quote available because the claim covers absence of a record). To verify it, the loop would need to point to the check's findings file.

**Evidence:** `guides/devcontainer-setup.md:327-328`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 8** (`docs/working/plan-2026-12-23-mod-check-gate-code.md:5`): the status still says "implementing"; the work is in its confirming review.

### Mostly Accurate
- **Claim 2b** (`README.md:162`): add the comment-only exemption, as both guides now have. The gap is older than the branch, on an edited line.
- **Claim 10** (`docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:25`): the `git -C` and shebang families need a change to the hook's logic, not another path or a release.
- **Claim 15** (`docs/working/research-2026-12-23-mod-check-gate-code.md:62`): FP-157, one of the "other hits", is about a cost guard, not evals or counts.
- **Claim 21** (`hooks/live-verify-gate.sh:125`): "Not end-anchored, like `enforcement`" is looser now that a second `enforcement` entry is anchored.

### Unverifiable
- **Claim 30** (f351b14c): needs the fix-drift check's own output.

## Goal-Alignment Note

- **Success criterion restated:** a complete report in the code-fact-check format, with every checkable claim in the diff verdicted, returned as the final message with no report file written.
- **Answered:** all seven listed items. All copies and counts agree, and the paste installs only on twelve passes and refuses when only `scripts/cc-mod-check.sh` differs. The hook treats comment-only changes, renames and deletions as its header says, and the scan reads the new pattern. There is no Incorrect claim; the five wording points are optional and behaviour-neutral.
- **Out of scope:** code quality, the mod check's own design, and this loop's review records. I did not run the full test suite, a real Docker build, a real launch or a logged-in session. The first real launch check is the owner's run under watch Q-511 (has the launch check passed on the owner's machine).
- **Escalate:** nothing needs the owner.
