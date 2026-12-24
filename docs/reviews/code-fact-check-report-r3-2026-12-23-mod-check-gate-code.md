Commit: f351b14c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-mod-check-gate-code (branch feat/mod-check-gate-code)
**Scope:** `git diff main...HEAD` (merge base ab8dabce), without this loop's own records under `docs/reviews/`, plus the four commit messages in `main..HEAD`
**Checked:** 2026-12-23
**Total claims checked:** 40 (38 numbers; 2 and 23 are split)
**Summary:** 36 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No blocking mismatch. Every gate-code copy and every count agrees. The three "Mostly accurate" items are doc precision only. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and there is nothing to add to it.

**Execution provenance.** The cwd is the worktree unless stated. Logs are under P2 = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-mod-check-gate-code/p2/`. Times are 2026-12-23, -08:00.

| ID | Command | Exit | Time | Log |
|---|---|---|---|---|
| E1 | `timeout 580 bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats` (69 tests, none failed) | 0 | 20:23:40 | P2/tmp.T3dNqVzKtO/hooks.txt |
| E2 | `timeout 580 bats -f "step 0.1\|release paste\|GATE_CODE\|merge-gate-STEM\|floor" test/scripts/build-loop-orchestrator.bats test/scripts/build-loop-merge.bats test/scripts/build-loop-check.bats` (16 tests, none failed) | 0 | 20:24:17 | P2/tmp.O9axvZB5LM/gate.txt |
| E3a | The real hook, fed `git commit -m x`, in a scratch repo (cwd P2/tmp.HPbVMiR4rm/r), one staged change at a time | per case, in the log | 20:25:50 | P2/tmp.HPbVMiR4rm/hook-probes.txt |
| E3b | `bash scripts/live-verify-trailer-scan.sh 09bb6e06` in a clone whose `main` is HEAD (cwd P2/tmp.HPbVMiR4rm/scan) | 0 | 20:25:50 | P2/tmp.HPbVMiR4rm/scan.txt |
| E4a | `timeout 500 bats -f "mod check:\|leaves the receipt to finish_probe\|PAYLOAD is hashed" test/cc-isolated-functions.bats` (13 tests, stubbed devcontainer CLI, none failed) | 0 | 20:26:25 | P2/tmp.7eZBsADHPb/launch.txt |
| E4b | `bash scripts/cc-mod-check.sh --help` | 0 | 20:26:25 | P2/tmp.7eZBsADHPb/help.txt |
| E5a | `bash gate.sh`: GATE_CODE of 025837a9 and of HEAD against four paths | 0 | 20:27:40 | P2/tmp.iSfaCoDoIw/gate.txt |
| E5b | `timeout 90 /opt/claude-workflows/scripts/cc-mod-check.sh` in this container (manifest `commit=09bb6e06…`; the script is byte-identical to 09bb6e06's) | 0 | 20:27:40 | P2/tmp.iSfaCoDoIw/modcheck.txt |
| E5c | `timeout 300 bats test/scripts/git-exec-state.bats` (13 tests, none failed) | 0 | 20:27:40 | P2/tmp.iSfaCoDoIw/ges.txt |

---

## Claim 1: "live ones: `scripts/lite-review.py`, `scripts/cc-mod-check.sh`, `test/skills/generate-reports.bash`"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that these three make live `claude -p` calls and that a repo search (without `docs/`, `archive/`, `runs/` and `*.md`) finds no fourth; does not establish that the new entry meets the rule's "empty cwd" word for word. It runs in a throwaway `$T/proj` that holds a planted probe skill, on purpose.
**Legibility-target:** for-orchestrator-synthesis

`scripts/cc-mod-check.sh:110`: `run -p hi --tools "" --strict-mcp-config --plugin-dir "$T/flag" …`, with no `--bare`. The others are `scripts/lite-review.py:247` (`"claude", "-p",`) and `test/skills/generate-reports.bash:333` (`| claude "${claude_args[@]}" \`).

**Evidence:** `scripts/cc-mod-check.sh:90-110`, `scripts/lite-review.py:241-262`, `test/skills/generate-reports.bash:329-337`

---

## Claim 2a: the enforcement set includes `scripts/cc-mod-check.sh`; the host-only tools are "`cc-push.sh`, `cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-verify.sh`, `cc-first-open.sh`"

**Location:** `README.md:162`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers membership of both sets; does not establish which commits the hook sees.
**Legibility-target:** for-orchestrator-synthesis

`hooks/live-verify-gate.sh`: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'`. The same five are echoed by `host_tool_files()`, and `enforcement` ends `|^scripts/cc-mod-check\.sh$`.

**Evidence:** `hooks/live-verify-gate.sh:119-128`, `devcontainer-config/cc-isolated.sh:216-222`, E1 log

---

## Claim 2b: "blocks a `git commit` touching a cc-isolated enforcement file (`scripts/cc-mod-check.sh` included) unless the message carries a `Live-verified:` trailer"

**Location:** `README.md:162`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the README's unqualified "unless"; does not cover the hook's known gaps for other checkouts, which its header lists.
**Legibility-target:** for-author

The hook lets a change of comments or blank lines through with no trailer. A comment-plus-blank edit to the script gave `comment+blank: exit 0` (E3a). The code: `if [ -n "$boundary_touched" ] && ! comment_only_diff "$boundary_touched"; then need+=("Live-verified"); fi`. Pass 1's A5 added this exemption to both guides, and A4 added it to log row 96. This edited README line still lacks it. Precise version: append "(a change to comments or blank lines only passes without one)".

**Evidence:** `hooks/live-verify-gate.sh:135-204`, E3a log

---

## Claim 3: "When the self-probe and then the mod check pass, this hash is recorded as "verified live""

**Location:** `devcontainer-config/Dockerfile:496-500`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the launcher's order and the rebuild of a container with another hash, with a stubbed devcontainer CLI; does not establish behaviour under real Docker.
**Legibility-target:** for-orchestrator-synthesis

`finish_probe` runs after `probe_boundary` and opens `probe_mods "$@" || return 1`, then `if ! record_verified_live; then`. A stale hash leads to `devcontainer up --remove-existing-container`.

**Evidence:** `devcontainer-config/cc-isolated.sh:767-776`, `devcontainer-config/cc-isolated.sh:1009-1050`, E4a log

---

## Claim 4: "6. --probe-only: build, boot, self-probe and mod-check the staged config"

**Location:** `devcontainer-config/cc-verify.sh:322`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--probe-only` does in the launcher and that the stage holds the merge tree's `scripts/`; does not establish a real build (no Docker here), or that an installed launcher older than df82044d would do the launch check.
**Legibility-target:** for-orchestrator-synthesis

The next line runs `"$LAUNCHER" --probe-only "$WS"`. That action runs `devcontainer up --remove-existing-container`, `probe_boundary "$ws"`, `finish_probe "$ws" "${dc[@]}"`, `exit 0`.

**Evidence:** `devcontainer-config/cc-verify.sh:274-282`, `devcontainer-config/cc-verify.sh:322-323`, `devcontainer-config/cc-isolated.sh:1009-1016`, E4a log

---

## Claim 5: decision-log row 96 (gate code and enforcement file; needs a merge-gate entry, a release and, for more than comments, `Live-verified:`; "Its exit status decides whether the image build and every `cc-isolated` launch go on, yet a self-merge could change it")

**Location:** `docs/decisions/log.md:119`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both list memberships, the comment-only exemption, both callers, and that the old GATE_CODE did not match; does not establish that the owner's step happens in practice.
**Legibility-target:** for-orchestrator-synthesis

E5a: `025837a9 not-gate scripts/cc-mod-check.sh`, `HEAD gate scripts/cc-mod-check.sh`. The number is free: main has no row 96.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`, `hooks/live-verify-gate.sh:119`, `devcontainer-config/Dockerfile:563`, `devcontainer-config/Dockerfile:570`, `devcontainer-config/cc-isolated.sh:745-764`, E5a log, E3a log

---

## Claim 6: the plan ("The skill's "PATHS' nine" gains a pin; the `build-loop.sh` header and the comment above `GATE_CODE` stay kept by hand"; "the paste's count is PATHS + 3"; the test specification)

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:9-27`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pins, the arithmetic (9 + 3 = 12) and that every specified case exists and passes; does not establish the line or context-cost estimates.
**Legibility-target:** for-orchestrator-synthesis

The test computes `L="$P devcontainer-config/install.sh"; n=$(( $(wc -w <<<"$L") + 2 ))`. The new pin reads "all twelve checks counted (the `cd`, the tip, PATHS' nine and the installer)".

**Evidence:** `test/scripts/build-loop-orchestrator.bats:637-644`, `test/scripts/build-loop-orchestrator.bats:691-692`, `test/scripts/build-loop-orchestrator.bats:786`, E1 log, E2 log

---

## Claim 7: the pre-mortem's bypass-family table (nine rows)

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:13-25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's statement about today's hook, gate and scan; does not establish that the list of families is complete.
**Legibility-target:** for-orchestrator-synthesis

- E3a exits: rename 2, deletion 2, mode change 2, symlink 2, shebang-only 0, `Scripts/CC-Mod-Check.sh` 0. All as the table says.
- The merge gate lists both sides of a rename (`diff-tree -r --no-renames --raw -z`) and tests lower-cased paths (`"${lps[$i]}" =~ $GATE_CODE`).
- The Dockerfile and launcher are in `enforcement` and not in GATE_CODE (E5a).
- The script has no `source` line (paraphrased — no quote available because the claim is about absence).
- Q-379 is answered [1], leave the hook as it is.

**Evidence:** `hooks/live-verify-gate.sh:135-196`, `scripts/build-loop.sh:1915-1916`, `scripts/build-loop.sh:1955`, `docs/working/questions-archive.md:10961-10987`, E3a log, E5a log

---

## Claim 8: failure narratives 1 to 3 (count left at 11 refuses every release, or installs after eleven of twelve; a new alternative on its own line stops the scan) and their guards

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:29-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism of each narrative and that each guard exists and passes; does not establish the severity or plausibility ratings.
**Legibility-target:** for-orchestrator-synthesis

The paste installs on one exact count (`case "$n" in 12)`), so 11 would miss at twelve passes and match at one failure. The scan dies on a line that names a pattern "in a way the scan does not model". Its suite copies the real hook: `cp "$REPO_ROOT/hooks/live-verify-gate.sh" hooks/`.

**Evidence:** `skills/dev-cycle/SKILL.md:326`, `scripts/live-verify-trailer-scan.sh` (`patterns()`, read whole), `test/scripts/live-verify-trailer-scan.bats:20-29`, E1 log, E2 log

---

## Claim 9: "a script that wrongly fails stops the next one. One that wrongly passes does not show, and there the owner's merge entry is the guard."

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which wrongly passing scripts the image build can notice; does not establish how likely such a change is. I did not mutate the script.
**Legibility-target:** for-author

This holds for a script that always exits 0, but one class does show. If `judge()` always says "left out", the build's `--control` run stops: `if [ -n "$out" ]; then say "control: claude $v refused planted mods:$out. …`, then `exit 3`. The Dockerfile states that purpose: "with no file, four planted mods must load (else step 3 would prove nothing)". Precise version: "One that wrongly passes may not show (the build's `--control` run catches one that calls every mod refused)". The conclusion about the owner's entry stands.

**Evidence:** `scripts/cc-mod-check.sh:113-155`, `devcontainer-config/Dockerfile:553-570`

---

## Claim 10: "`scripts/build-loop.sh` reads it for the self-merge floor (`floor`), for the heading an approved merge needs, for in-cycle fixes, and to check a closing line that says the image holds main's gate code"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all four uses; does not establish that other scripts never read it (`git-exec-state.bats` does, as the doc says).
**Legibility-target:** for-orchestrator-synthesis

- Floor: `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate`
- Heading: `[[ ! "${lps[$i]}" =~ $GATE_CODE ]] || gc=1`
- In-cycle fix: "the gate's own code; an in-cycle fix never edits it"
- Closing line: `image_cleared`, "holds the gate code of $4, but $p differs"

**Evidence:** `scripts/lib/dev-cycle-read.sh:1097`, `scripts/build-loop.sh:1955`, `scripts/build-loop.sh:2945`, `scripts/build-loop.sh:3036-3047`

---

## Claim 11: the search named, and the table of copies with which were pinned before this work

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:11-22`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hits of the named search at base 025837a9 and at HEAD, and the pins in the base tests; does not cover excluded folders, or fixture lists the search terms do not reach (`build-loop-check.bats:274` lists the scripts as test input, and this branch updated it).
**Legibility-target:** for-orchestrator-synthesis

Re-running the search found no copy of the pattern outside the table. At HEAD no "eleven", "11 checks" or "eight" is left in `skills/dev-cycle/SKILL.md` or `scripts/build-loop.sh` (paraphrased — no quote available because the claim covers absence).

**Evidence:** `skills/dev-cycle/SKILL.md:306`, `skills/dev-cycle/SKILL.md:326-332`, `skills/dev-cycle/SKILL.md:932`, `scripts/build-loop.sh:574-577`, `scripts/lib/dev-cycle-read.sh:1053-1065`, `test/scripts/git-exec-state.bats:280`

---

## Claim 12: the hook's two pattern lines, where the script runs, and how it is hashed

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:23-25`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the scan reading tip and cursor, two Dockerfile runs, one launcher call and the `claude-home/` walk; does not establish real-Docker behaviour.
**Legibility-target:** for-orchestrator-synthesis

- Scan: `patterns "$TIP" …` and `patterns "$CUR" …`
- Dockerfile: `RUN …/cc-mod-check.sh --control` and `RUN …/cc-mod-check.sh`
- Install: `CLAUDE_HOME_SRC=(… hooks scripts)`
- Hash walk: `find claude-home \( -type f -o -type l \)`
- The base hook's patterns did not name the path.

**Evidence:** `scripts/live-verify-trailer-scan.sh` (read whole), `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/install.sh:146`, `devcontainer-config/cc-isolated.sh:149-175`, E4a log

---

## Claim 13: the candidate table A to E, and "A is the only survivor"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:31-39`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the factual premises of each row; does not judge the choice.
**Legibility-target:** for-orchestrator-synthesis

A test holds the host pattern to its function: "the hook's host_tools regex names exactly host_tool_files, no more". `enforcement_files()` lists paths relative to `config_dir`, where the script appears only under `claude-home/`. H2, H3, S1, S3 and S8 exist in `docs/constraints.md` with the meanings used.

**Evidence:** `test/hooks/live-verify-gate.bats:433-441`, `devcontainer-config/cc-isolated.sh:149-175`, `docs/constraints.md:6-22`, `docs/decisions/log.md:94`

---

## Claim 14: the smaller choices (anchored pattern, no gate's test in the lists, step 6's heading is "the only text in that step that names the probe", log row)

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:43-46`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `.orig` and the bats file are ungated by both lists, and that only step 6's heading says "self-probe"; the same step's error text does name the flag ("--probe-only failed (above)").
**Legibility-target:** for-orchestrator-synthesis

E1 test 11 passes, "neighbours of scripts/cc-mod-check.sh are not gated". E5a: `HEAD not-gate scripts/cc-mod-check.sh.orig`.

**Evidence:** `test/hooks/live-verify-gate.bats:224-230`, `devcontainer-config/cc-verify.sh:322-336`, E1 log, E5a log

---

## Claim 15: the invariants (PATHS, GATE_CODE and count agree; the scan models one set line and one applying line per pattern; the digest blanks both values, so it stays)

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:50-53`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD; does not establish that a future edit keeps the two unpinned comments in step.
**Legibility-target:** for-orchestrator-synthesis

The digest test uses `sed -E "s/^(enforcement|host_tools)='[^']*'\$/\\1=''/"`. Its expected value is not in the diff, and the test passes at HEAD.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:294-303`, E1 log, E2 log

---

## Claim 16: "`cc-exit-scan.sh` and `cc-gitdir.sh` joined `GATE_CODE` and its copies in merge 6977b1a4 (decision log row 95); the hook already listed them as host tools"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pattern before and after that merge and the hook at its first parent; does not cover earlier history of the hook list.
**Legibility-target:** for-orchestrator-synthesis

At `6977b1a4^1` GATE_CODE ends `|^skills/dev-cycle/'`. At 6977b1a4 it gains `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`. The hook at `6977b1a4^1` already has both in `host_tools`.

**Evidence:** `git show 6977b1a4^1:scripts/lib/dev-cycle-read.sh`, `git show 6977b1a4^1:hooks/live-verify-gate.sh`, `docs/decisions/log.md:118`

---

## Claim 17: "FP-153, FP-192 … the other hits concern evals and other counts"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:61-64`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hits of the quoted grep and the glosses of FP-153 and FP-192 (both right); does not establish that no other pattern is relevant.
**Legibility-target:** for-author

Two of the other hits are neither: FP-157 (`pinned-value-bypasses-the-fail-closed-cost-guard`) and FP-201 (a status 3 "under-errexit … taken-for-it", which matches only on "counted"). Neither bears on this change, so the conclusion holds. Precise version: "the other hits concern evals, other counts, a cost guard and an exit status". Very low consequence.

**Evidence:** `docs/failure-patterns.md:296`, `docs/failure-patterns.md:300`, `docs/failure-patterns.md:335`, `docs/failure-patterns.md:344`

---

## Claim 18: "`scripts/cc-mod-check.sh --help` prints its header"; "The hook lets a comment-only change through without a trailer, and the scan lists it. The commits here carry their trailers anyway"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:65-66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the help output, the exemption, the scan's stated behaviour and this branch's commits; only a3f42d18 changes gated files, and it carries both trailers.
**Legibility-target:** for-orchestrator-synthesis

E4b prints the header, the new launcher sentence included. E3a: `comment+blank: exit 0`. The scan's own note: "a commit that changes only comments or blank lines in a gated file is listed too".

**Evidence:** `scripts/cc-mod-check.sh:41`, E3a log, E3b log, E4b log

---

## Claim 19: "Release" and "Live check owed" (gate code changed, needs a `merge-gate-` entry; the old gate would still self-merge the script; Q-511 already asks for the probe run)

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:102-103`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named gate paths, the old pattern not matching the script, and Q-511's text; does not establish the live result, which is still owed.
**Legibility-target:** for-orchestrator-synthesis

The installed image is 09bb6e06, whose gate predates this branch. Q-511: "run `cc-isolated --probe-only ~/claude-workflows; echo "exit $?"` and send back its last five lines".

**Evidence:** `docs/working/watching.md:366-376`, `scripts/lib/dev-cycle-read.sh:1065`, E5a log

---

## Claim 20: "its next reading after this merge prints a fourth note … expected once. The older commits to the script all lie before the current cursor, 09bb6e06"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a scan from 09bb6e06 with HEAD as main's tip; does not cover commits other branches land first.
**Legibility-target:** for-orchestrator-synthesis

E3b printed "note: the hook's patterns differ between the cursor and the tip; a file gated at either end is judged", then `commits=12 missing=0`. The latest `next-cursor` under Q-387 is 09bb6e06. The script's three older commits (c819b753, a297e7fe, 4365118b) are its ancestors.

**Evidence:** `docs/working/watching.md:177`, `scripts/live-verify-trailer-scan.sh` (last lines), E3b log

---

## Claim 21: "the lines that call the check (two in `devcontainer-config/Dockerfile`, one in `devcontainer-config/cc-isolated.sh`) are not gate code, so a self-merge could drop them with only a trailer"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:105`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three call sites and that GATE_CODE matches neither file; I did not run a full self-merge of such a change.
**Legibility-target:** for-orchestrator-synthesis

E5a: `HEAD not-gate devcontainer-config/Dockerfile`, `HEAD not-gate devcontainer-config/cc-isolated.sh`.

**Evidence:** `devcontainer-config/Dockerfile:563`, `devcontainer-config/Dockerfile:570`, `devcontainer-config/cc-isolated.sh:749`, E5a log

---

## Claim 22: the hook "blocks … any manifest-hashed file under `devcontainer-config/`, `install.sh` there, or `scripts/cc-mod-check.sh` … (a change to comments or blank lines only passes without one)"

**Location:** `guides/cc-isolated-usage.md:1075-1080`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the repo files the pattern names, the exemption and the five host tools; does not cover hashed paths with no committed repo counterpart (`projects/*.profile`, the git-ignored `claude-home/` mirror).
**Legibility-target:** for-orchestrator-synthesis

E1 test 10 passes: blocked with no trailer, blocked with only `Host-tool-tested:`, passed with `Live-verified:`.

**Evidence:** `hooks/live-verify-gate.sh:119`, `test/hooks/live-verify-gate.bats:195-222`, `.gitignore:52`, E1 log, E3a log

---

## Claim 23a: "on 2026-12-23, in the image built from 09bb6e06 with Claude Code 2.1.357, the script printed "refused all four planted mods""

**Location:** `guides/devcontainer-setup.md:212-213`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match with the watch's record and a fresh pass in an image built from the same commit; my run was on Claude Code 2.1.358, so the 2.1.357 detail rests on the record.
**Legibility-target:** for-orchestrator-synthesis

Q-494 records "Claude Code 2.1.357 … printed "refused all four planted mods (3 s)" with exit 0". My run (true as of 20:27): `cc-mod-check: claude 2.1.358 refused all four planted mods (1 s)`, exit 0.

**Evidence:** `docs/working/watching.md:464`, E5b log

---

## Claim 23b: "A logged-in session there logged a planted mod as left out and did not run it (watch Q-494 …)"

**Location:** `guides/devcontainer-setup.md:213-215`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the guide agrees with the cited record; does not establish the event.
**Legibility-target:** for-orchestrator-synthesis

The record agrees: "a logged-in session started with a planted mod logged "hooks module left out by cc-plugin-sec-default" for it, and the mod left no marker file". Execution required: re-observing it means planting a mod for a logged-in session, which the script does not do and which I did not attempt. No action needed, since the sentence cites its source correctly.

**Evidence:** `docs/working/watching.md:462-464`

---

## Claim 24: the "Repo half — the trailer" bullet

**Location:** `guides/devcontainer-setup.md:287-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As claim 22; does not cover the commits the hook misses, which the guide names in the next paragraph.
**Legibility-target:** for-orchestrator-synthesis

It has the same wording and evidence as claim 22, the comment-only exemption included.

**Evidence:** `hooks/live-verify-gate.sh:119`, `hooks/live-verify-gate.sh:135-204`, E1 log, E3a log

---

## Claim 25: "The install stages `scripts/cc-mod-check.sh` under `claude-home/`, so a change to that script follows this sequence too"

**Location:** `guides/devcontainer-setup.md:327-328`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers staging and hashing, so a change alters the blessed hash; I did not run an install.
**Legibility-target:** for-orchestrator-synthesis

`CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`, and `enforcement_files()` walks `claude-home`.

**Evidence:** `devcontainer-config/install.sh:146`, `devcontainer-config/install.sh:509`, `devcontainer-config/cc-isolated.sh:173`, E4a log (test 1)

---

## Claim 26: "the fix is in `judge()` in the script, and in the stub in `test/scripts/cc-mod-check.bats`. That commit needs a `Live-verified:` trailer too."

**Location:** `guides/devcontainer-setup.md:451-453`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a code change to the script is gated; the test file alone is not.
**Legibility-target:** for-orchestrator-synthesis

`judge()` holds the log wording (`*": hooks module left out by "*`). The hook test's changed `exit` line is blocked with status 2.

**Evidence:** `scripts/cc-mod-check.sh:112-124`, `test/hooks/live-verify-gate.bats:213-216`, E1 log

---

## Claim 27: the hook's header and the comment above `enforcement`

**Location:** `hooks/live-verify-gate.sh:13-17`, `hooks/live-verify-gate.sh:111-118`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the set, the reason for `Live-verified:`, and the header's NARROWING rules for comments, renames, mode changes, deletions and symlinks; the header's gaps for other checkouts were read, not probed.
**Legibility-target:** for-orchestrator-synthesis

The header says a rename, a mode change or a deleted file "falls through to the gate", and E3a gave exit 2 for each. "which that function lists only as an installed copy under claude-home/" matches `enforcement_files()`. "`cc-isolated --probe-only` runs it in the container" matches `devcontainer exec "$@" /opt/claude-workflows/scripts/cc-mod-check.sh`.

**Evidence:** `hooks/live-verify-gate.sh:28-39`, `hooks/live-verify-gate.sh:99-204`, `devcontainer-config/cc-isolated.sh:745-764`, E1 log, E3a log

---

## Claim 28: the unchanged scan reads the changed pattern correctly ("What it reads", header)

**Location:** `scripts/live-verify-trailer-scan.sh:31-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers parsing the widened `enforcement` line at the tip and the old one at the cursor; does not cover what its header lists as unseen.
**Legibility-target:** for-orchestrator-synthesis

The set line still fits `^$name=\'([^\']+)\'$`. A scan across the change exits 0 (E3b), and the new case reports `missing $SHA Live-verified scripts/cc-mod-check.sh`.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:75-79`, E1 log, E3b log

---

## Claim 29: "the lib's GATE_CODE: scripts/build-loop.sh, cc-mod-check.sh, d6.sh, dev-cycle.sh, questions.sh, anything under scripts/lib/ or skills/dev-cycle/, and devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh"

**Location:** `scripts/build-loop.sh:573-577`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers equality with the variable at HEAD; no test holds this copy.
**Legibility-target:** for-orchestrator-synthesis

All nine entries match `'^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`

---

## Claim 30: "The launcher … runs it plain before each session and on --probe-only, and a non-zero exit stops the launch"

**Location:** `scripts/cc-mod-check.sh:11-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both launcher paths with a stubbed CLI, for exits 0, 1, 3 and 4 and a missing or unrunnable script; does not establish how the real `devcontainer exec` passes a status back.
**Legibility-target:** for-orchestrator-synthesis

The call has no argument. On any non-zero status `probe_mods` prints "Mod check FAILED — not starting Claude Code." and returns 1. `finish_probe` precedes the only line that starts `claude`. The two Dockerfile runs are `--control`, then plain.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-776`, `devcontainer-config/cc-isolated.sh:1009-1058`, `devcontainer-config/Dockerfile:563-570`, E4a log

---

## Claim 31: "scripts/cc-mod-check.sh because the image build and every launch go on only when it passes. All reach a session only from a release"

**Location:** `scripts/lib/dev-cycle-read.sh:1053-1064`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers builds and `cc-isolated` launches, and that the launcher runs the image's copy; does not cover sessions started without `cc-isolated`.
**Legibility-target:** for-orchestrator-synthesis

The launcher runs `/opt/claude-workflows/scripts/cc-mod-check.sh`, the copy baked by `COPY claude-home/ /opt/claude-workflows/`. The rest is as claim 30.

**Evidence:** `devcontainer-config/cc-isolated.sh:749`, `devcontainer-config/Dockerfile` (`COPY claude-home/`), E4a log

---

## Claim 32: mechanic 7: the two regexes "mirror … `enforcement_files()` and `host_tool_files()`, the owners of the lists, plus `install.sh` and `scripts/cc-mod-check.sh`"

**Location:** `skills/code-review/SKILL.md:763-768`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two additions beyond the owner functions; the hook does not mirror `projects/*.profile` or the installed `claude-home/`, which are not repo paths.
**Legibility-target:** for-orchestrator-synthesis

`enforcement` contains `install\.sh$` and `^scripts/cc-mod-check\.sh$`, and neither is a line of `enforcement_files()`.

**Evidence:** `hooks/live-verify-gate.sh:111-119`, `devcontainer-config/cc-isolated.sh:149-175`

---

## Claim 33: the PATHS line, step 7's pattern, and "all twelve checks counted (the `cd`, the tip, PATHS' nine and the installer)"

**Location:** `skills/dev-cycle/SKILL.md:305-306`, `skills/dev-cycle/SKILL.md:326-332`, `skills/dev-cycle/SKILL.md:928-932`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every number and copy in the skill; the wording "the gate that runs differs" at `:307` is out of the brief's scope and already deferred (C6).
**Legibility-target:** for-orchestrator-synthesis

PATHS has 9 words, and 1 + 1 + 9 + 1 = 12. The paste says `12)` and `$n of 12 checks passed`. Step 7's line equals GATE_CODE exactly. Both parentheticals ("a test pins the line", "a test holds this copy to it") are true.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:637-644`, `test/scripts/build-loop-orchestrator.bats:931-933`, E2 log (tests 1, 3, 4)

---

## Claim 34: the paste installs only when all twelve checks pass, and refuses when only `scripts/cc-mod-check.sh` differs

**Location:** `skills/dev-cycle/SKILL.md:326-335`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paste with a stub installer under bash, sh and (where present) zsh, whole and broken into lines; does not cover the real `install.sh`.
**Legibility-target:** for-orchestrator-synthesis

Shown by the orchestrator suite's test "SKILL.md step 0.1's release paste installs from a checkout at main's tip and refuses…" (E2 test 2). Its loop `for p in $L; do … commit_all "after M"; both "$R" "$M" nope "$(stale "$p" "$M")"` changes each path alone. It expects exit 1, exactly that path's refusal line, then `11 of 12 checks passed`, and no install. `$L` includes the script.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:671-740`, E2 log

---

## Claim 35: names and comments of the new and changed tests

**Location:** `test/hooks/live-verify-gate.bats:195-230`, `test/scripts/live-verify-trailer-scan.bats:75-79`, `test/scripts/build-loop-check.bats:274`, `test/scripts/build-loop-check.bats:284`, `test/scripts/build-loop-merge.bats:371`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each asserts what its name or comment says and passes; I did not repeat pass 1's mutation run.
**Legibility-target:** for-orchestrator-synthesis

"A comment-only edit needs no trailer; a changed exit status does" and "Moved to an ungated name, it is still gated" match the asserted statuses (0, 2, 2) and my separate probes (E3a).

**Evidence:** E1 log, E2 log, E3a log

---

## Claim 36: commit a3f42d18 (what GATE_CODE, the paste, the hook and the digest do; both `no` trailers; "one survivor")

**Location:** commit a3f42d18
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every statement about the code and that both trailers are present in a form the scan accepts; the promised live runs are still owed.
**Legibility-target:** for-orchestrator-synthesis

E3b lists no missing commit, so both trailers count. In `cc-verify.sh` only the `say "6. …"` line changed, as the `Host-tool-tested: no` reason says. The scan script is not in the diff.

**Evidence:** `git show a3f42d18`, E1 log, E2 log, E3b log

---

## Claim 37: commit 61321382 ("rubric A1-A6, C1-C5"; "Four Consider findings are declined in the override log"; "no red"; "Size: 119 code lines against main")

**Location:** commit 61321382
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts, the rubric references and "the two skill files change only a path, counts and one name"; it does not claim, and I did not find, that A5's exemption also reached the README (claim 2b).
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat 025837a9 61321382` outside `docs/` sums to 89 added + 30 removed = 119. The override log gains four rows (C6 to C9), and the rubric reads "0 red".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md`, `docs/reviews/override-log.md` (last four rows), `git show --stat 61321382`

---

## Claim 38: commits d3ab770b (merge of main) and f351b14c ("say where the mod check is staged"; "one finding from the fix-drift check on 61321382")

**Location:** commits d3ab770b, f351b14c
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content of both commits; the fix-drift run itself left no record I found, so its "one finding" rests on the message.
**Legibility-target:** for-orchestrator-synthesis

d3ab770b's second parent is ab8dabce, which is main, and it brings in only briefs and a cycle record. f351b14c changes two lines of `guides/devcontainer-setup.md`, the staging sentence. Neither touches a gated file, so neither needs a trailer.

**Evidence:** `git show --stat d3ab770b`, `git show --stat f351b14c`, E3b log

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 2b** (`README.md:162`): add the comment-or-blank-lines exemption that pass 1's A4 and A5 added to log row 96 and both guides.
- **Claim 9** (`docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:32`): "One that wrongly passes does not show" is too wide; the build's `--control` run catches a script that calls every mod refused.
- **Claim 17** (`docs/working/research-2026-12-23-mod-check-gate-code.md:62`): two of the "other hits" (FP-157, FP-201) are neither evals nor counts; the conclusion is unaffected.

### Unverifiable
- **Claim 23b** (`guides/devcontainer-setup.md:213-215`): needs a logged-in session with a planted mod; the text matches its cited record, Q-494.

## Goal-Alignment Note

- **Success criterion restated:** a complete report in the code-fact-check schema, with every checkable claim in the diff verdicted, returned as the final message.
- **Answered:** all seven listed areas. (1) copies and counts: 6, 11, 29, 33. (2) paste: 34. (3) hook and scan: 27, 28. (4) launcher, Dockerfile and `cc-verify.sh`: 3, 4, 30, 31. (5) docs: 1, 2, 5, 22 to 26, 32. (6) plan, pre-mortem and research: 6 to 21. (7) commits: 36 to 38. Claims that share one verdict are grouped, as the skill asks.
- **Out of scope:** what the mod check does, other GATE_CODE paths, other wording in `skills/dev-cycle/SKILL.md`, and pass 1's review records except where a commit message cites them. Nothing ran under real Docker, so the two `no` trailers stay owed.
- **Escalate:** nothing blocks the landing on accuracy grounds. Claim 2b is the one fix worth making, because it is the same defect pass 1 treated as amber elsewhere. I wrote nothing to the worktree, `git status` was clean at the end, and my probes have ended.
