Commit: 68b55621

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-mod-check-gate-code (claude-workflows, branch feat/mod-check-gate-code)
**Scope:** `git diff main...HEAD` (merge base ab8dabce) without `docs/reviews/`, plus the messages of `git log main..HEAD`
**Checked:** 2026-12-23 (runs 2026-12-24 04:47Z to 04:52Z)
**Total claims checked:** 26 sections (25 claims, one split in two); related claims with the same evidence and verdict share a section
**Summary:** 23 verified, 2 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`. No fabrications were found, so nothing needs adding to that log.

**Provenance for every `executed` claim.** `D` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-mod-check-gate-code/p3/MxoWz4`. The runs used a clone of HEAD at `D/repo` (cwd for the bats runs). Logs are in `D/log/`.

| ID | Command | Time (UTC) | Exit | Log |
|---|---|---|---|---|
| E1 | `bats test/hooks/live-verify-gate.bats` | from 04:47:34 | 0 (47 ok) | `live-verify-gate.bats.txt` |
| E2 | `bats test/scripts/live-verify-trailer-scan.bats` | after E1 | 0 (22 ok) | `live-verify-trailer-scan.bats.txt` |
| E3 | `bats test/scripts/cc-mod-check.bats` | after E2 | 0 (21 ok) | `cc-mod-check.bats.txt` |
| E4 | `bats -f "step 0.1's (image-lag paths\|release paste)\|where the release paste runs\|merge-entry slug rule" test/scripts/build-loop-orchestrator.bats` | 04:50:00 to 04:51:26 (E4-E7) | 0 (4 ok) | `orch.txt` |
| E5 | `bats -f '^floor: instruction' test/scripts/build-loop-check.bats` | same | 0 (1 ok) | `check.txt` |
| E6 | `bats -f 'merge-gate-STEM-SHA12 when a changed path' test/scripts/build-loop-merge.bats` | same | 0 (1 ok) | `merge.txt` |
| E7 | `bats -f 'mod check:\|probe-only always' test/cc-isolated-functions.bats` | same | 0 (12 ok) | `iso.txt` |
| E8 | `bash D/probe.sh` (hook and scan probes; exit codes per probe in the log) | 04:49:49 | 0 | `probes.txt` |
| E9 | `bats test/scripts/mut.bats` (two mutants of the mod check against the suite's own stub) | 04:51:45 | 0 | `mut.txt` |
| E10 | `/opt/claude-workflows/scripts/cc-mod-check.sh` in this session's image (cwd `D`) | 04:52:12 | 0 | `image.txt` |

E10 depends on the installed Claude Code, 2.1.358 at that time.

---

## Claim 1: "(live ones: `scripts/lite-review.py`, `scripts/cc-mod-check.sh`, `test/skills/generate-reports.bash`)"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that all three call headless claude and that a search outside docs/, archive/ and runs/ finds no fourth live caller; does not establish that each call meets every flag rule in the bullet (the mod check's cwd holds its planted probes, so it is not an "empty cwd").
**Legibility-target:** for-orchestrator-synthesis

`scripts/cc-mod-check.sh:110` runs `run -p hi --tools "" --strict-mcp-config …`, and `run` executes `claude "$@"`. `test/skills/generate-reports.bash:333` has `| claude "${claude_args[@]}"`. `scripts/lite-review.py:247` has `"claude", "-p",`. The other hits are stubs, fixtures, lint data and prose (paraphrased — no quote available because the claim covers absence of further callers).

**Evidence:** `scripts/cc-mod-check.sh:110`, `scripts/lite-review.py:247`, `test/skills/generate-reports.bash:333`

---

## Claim 2: "blocks a `git commit` touching a cc-isolated enforcement file (`scripts/cc-mod-check.sh` included) … or a host-only tool (five names) … a change to comments or blank lines only passes without one"

**Location:** `README.md:162`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gated set, the five host tools, both trailers and the comment-only clause for commits the hook sees; does not establish coverage of commits from another checkout (a documented gap) or of the disable variable.
**Legibility-target:** for-orchestrator-synthesis

The five names match `hooks/live-verify-gate.sh:127`: `(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)`. E8: a comment plus blank-line edit gives `rc=0`. E1's new case blocks a changed exit status and rejects `Host-tool-tested:` alone.

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `test/hooks/live-verify-gate.bats:195-222`, `D/log/live-verify-gate.bats.txt`, `D/log/probes.txt`

---

## Claim 3: "a container whose hash is not the currently blessed one is rebuilt. When the self-probe and then the mod check pass, this hash is recorded as 'verified live'."

**Location:** `devcontainer-config/Dockerfile:496-499`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order (probe_boundary, probe_mods, record) and the rebuild on a hash mismatch, run with a stubbed devcontainer CLI; does not establish behaviour with real Docker.
**Legibility-target:** for-orchestrator-synthesis

`finish_probe` starts `probe_mods "$@" || return 1`, then `if ! record_verified_live` (`devcontainer-config/cc-isolated.sh:768-769`). It is called only after `probe_boundary` (`:1013-1014`, `:1031-1050`). The rebuild is `if ! container_config_matches …; then … devcontainer up --remove-existing-container`.

**Evidence:** `devcontainer-config/cc-isolated.sh:767-776`, `devcontainer-config/cc-isolated.sh:1009-1050`, `D/log/iso.txt`

---

## Claim 4: "6. --probe-only: build, boot, self-probe and mod-check the staged config"

**Location:** `devcontainer-config/cc-verify.sh:322`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--probe-only` does in the launcher that step 6 calls; does not establish a real cc-verify run, which needs a host with Docker.
**Legibility-target:** for-orchestrator-synthesis

Step 6 runs `"$LAUNCHER" --probe-only "$WS"`. That path is `devcontainer up --remove-existing-container`, `probe_boundary "$ws"`, `finish_probe "$ws"` (`devcontainer-config/cc-isolated.sh:1012-1014`). E7's `--probe-only` cases pass.

**Evidence:** `devcontainer-config/cc-verify.sh:322-323`, `devcontainer-config/cc-isolated.sh:1009-1016`, `D/log/iso.txt`

---

## Claim 5: Decision log row 96 (gate code and enforcement file; needs a merge-gate entry, a release and, beyond comments, a `Live-verified:` trailer; "Its exit status decides whether the image build and every `cc-isolated` launch go on")

**Location:** `docs/decisions/log.md:119`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two patterns, the required heading, the trailer rule and the launch path; does not establish the image-build half by execution (Claim 20b), nor that the currently installed gate enforces it.
**Legibility-target:** for-orchestrator-synthesis

E6 shows a merge that touches the script refused unless the heading is `merge-gate-…`. E5 shows the floor reporting it as gate code. The cited rows 45, 71 and 95 exist and concern the trailer gate, the host tools and the two scan files.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`, `hooks/live-verify-gate.sh:119`, `D/log/merge.txt`, `D/log/check.txt`

---

## Claim 6: The plan (one alternative joins each pattern; "PATHS' nine" gains a pin; two comments stay kept by hand; the count is PATHS + 3; the test table)

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:9-29`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the approach, the pins and each row of the test table; does not establish the line and token estimates.
**Legibility-target:** for-orchestrator-synthesis

The test computes `L="$P devcontainer-config/install.sh"; n=$(( $(wc -w <<<"$L") + 2 ))`, which is PATHS + 3. The nine is pinned by "PATHS' nine and the installer" at `test/scripts/build-loop-orchestrator.bats:786`; main's copy of that line stopped at "all eleven checks counted". The scan row's "no trailer" case is tested with a commit that carries only the other kind's trailer. Merges f54d2405 and df82044d exist and are the mod-check units.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:637-644`, `test/scripts/build-loop-orchestrator.bats:786`, `D/log/orch.txt`

---

## Claim 7: The pre-mortem's bypass-family table, nine rows

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:13-25`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's stated coverage; does not establish that the list of families is complete.
**Legibility-target:** for-orchestrator-synthesis

- **Case:** the gate tests the lower-cased path, `[[ ! "${lps[$i]}" =~ $GATE_CODE ]] || gc=1` (`scripts/build-loop.sh:1955`). E8: the hook lets `Scripts/CC-Mod-Check.sh` through (`rc=0`).
- **Rename, delete, symlink, mode change:** E8 gives `rc=2` for all four. The gate lists paths with `diff-tree -r --no-renames` (`scripts/build-loop.sh:1916`).
- **Dockerfile and launcher:** both are in `enforcement`, neither is in `GATE_CODE`.
- **Helper file:** the script has no `source` or `.` line (paraphrased — no quote available because the claim covers absence of code).
- **Test file:** neither list matches a path under `test/`.
- **`git -C DIR`:** documented in the hook's header; Q-379 is answered `[1]`.
- **Shebang:** E8 gives `rc=0` for a shebang-only change.
- **Copies:** the PATHS line, paste count and heading rule are pinned; the two comments are not.
- **Old image:** `/opt/claude-workflows/scripts/lib/dev-cycle-read.sh:1064` lacks `cc-mod-check`.

**Evidence:** `scripts/build-loop.sh:1916`, `scripts/build-loop.sh:1955`, `hooks/live-verify-gate.sh:119`, `D/log/probes.txt`

---

## Claim 8: Failure narratives 1 to 3 (count left at 11 refuses every release; or installs with one check failing; a pattern added on its own line stops the scan) and their guards

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:29-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanisms and the named guards; narratives 1 and 2 were checked by reading the `case` arms plus the passing guard test, not by running a paste whose count was left at 11.
**Legibility-target:** for-orchestrator-synthesis

The paste ends `case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac`. With 11 there, twelve passes fall to `*)` and eleven would install. The guard changes `for p in $L` in turn and expects no install. E8: an added `enforcement="$enforcement|…"` line gives "names enforcement in a way the scan does not model", exit 2. The scan's suite copies the real hook (`test/scripts/live-verify-trailer-scan.bats`, `setup`).

**Evidence:** `skills/dev-cycle/SKILL.md:326`, `D/log/orch.txt`, `D/log/probes.txt`

---

## Claim 9: "One that wrongly passes may not show (the build's `--control` run catches one that calls a mod refused when it loaded)"

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which wrongly passing scripts the control run exposes; does not dispute the main point, that some do not show and the owner's merge entry is the guard.
**Legibility-target:** for-author

The parenthesis holds only when the fault is in the detection that both runs share. The verdict arms are separate: `if [ $want = refused ]; then … else … fi`. E9, with the stub loading all four mods:

- **Mutant A, shared detection broken:** the plain run says "refused all four planted mods" (exit 0) and `--control` exits 3. Caught.
- **Mutant B, only the plain arm's `if [ -n "$ran" ]` test disabled:** the plain run says "refused all four planted mods" (exit 0) and `--control` says "loaded all four planted mods" (exit 0). Not caught, although the script called loaded mods refused.

Precise version: "the build's `--control` run catches one whose detection, shared by both runs, reads a loaded mod as refused; a fault in the plain run's own verdict does not show there".

**Evidence:** `scripts/cc-mod-check.sh:145-163`, `D/log/mut.txt`

---

## Claim 10: Research, "What exists": what reads `GATE_CODE`, the search, the copies table and which copies were pinned before

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:12-23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four uses of `GATE_CODE`, the six copies and their earlier pins, by re-running the search on main and a wider one on HEAD; does not count prose that names only the two scan files (log row 95, the guides), which is not a copy of the pattern.
**Legibility-target:** for-orchestrator-synthesis

The uses are the floor (`scripts/lib/dev-cycle-read.sh:1097`), the approved heading (`scripts/build-loop.sh:1955`), in-cycle fixes (`:2945`) and the image closing line (`:3045`). A search for the script names and for "eleven"/"eight"/"nine" found no seventh copy. `test/scripts/git-exec-state.bats:280` extracts the lib's pattern with `sed`. `docs/constraints.md:4` names only the variable.

**Evidence:** `scripts/build-loop.sh:1955`, `scripts/build-loop.sh:2945`, `scripts/build-loop.sh:3045`, `test/scripts/git-exec-state.bats:280`

---

## Claim 11: Research, where the script runs, how it is hashed, the trailer candidates A to E, the anchored pattern

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:23-44`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the facts the candidates rest on; does not judge the choice.
**Legibility-target:** for-orchestrator-synthesis

- `devcontainer-config/Dockerfile:563` and `:570` are the two runs. `CLAUDE_HOME_SRC=(… hooks scripts)` in `install.sh` stages the script. `enforcement_files()` walks `find claude-home`.
- For B, "the hook's host_tools regex names exactly host_tool_files, no more" is a test (`test/hooks/live-verify-gate.bats:433`). The hook's text says "No live probe can exercise them".
- The scan reads both ends: `patterns "$TIP" …` and `patterns "$CUR" …`.

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/cc-isolated.sh:146-172`, `test/hooks/live-verify-gate.bats:433-441`

---

## Claim 12: "It is the heading the tool prints for step 6, the only text in that step that names the probe"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:45`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "only text" clause; that it is a printed heading and not a comment is right, and so is the edit.
**Legibility-target:** for-author

The next line's error text also names it: `|| die "--probe-only failed (above)."` (`devcontainer-config/cc-verify.sh:323`). Precise version: "the only text in that step that says what the probe does".

**Evidence:** `devcontainer-config/cc-verify.sh:322-323`

---

## Claim 13: Research, invariants, prior art and gotchas

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:48-66`
**Type:** Invariant / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the digest staying put, the scan's line model, merge 6977b1a4, FP-153, FP-192, the grep command and `--help`; does not judge "no other hit bears on this change".
**Legibility-target:** for-orchestrator-synthesis

- **Digest:** `77c07e9e…` is identical on main and HEAD, and E2 passes.
- **Prior art:** `GATE_CODE` before 6977b1a4 lacks `^devcontainer-config/cc-(exit-scan|gitdir)\.sh$` and has it after. The hook's `host_tools` already listed both files.
- **`--help`:** E8 shows it printing the new header text.
- **Trailers:** only a3f42d18 touches gated files, and it carries both trailers.
- **FP-153 and FP-192:** both exist with the described symptoms. The paste test breaks the line before each word.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:293-303`, `docs/failure-patterns.md:296`, `docs/failure-patterns.md:335`, `D/log/live-verify-trailer-scan.bats.txt`, `D/log/probes.txt`

---

## Claim 14: Research, "For the dev cycle" (release, live check owed, watch Q-387, still open)

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:102-105`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate paths touched, the fourth note, the cursor and the statements of what stays open; does not establish what a later release or host run will show.
**Legibility-target:** for-orchestrator-synthesis

E8 ran the scan with main set to HEAD, from 09bb6e06. It printed "note: the hook's patterns differ between the cursor and the tip" and `commits=14 missing=0`. The three older commits to the script (c819b753, a297e7fe, 4365118b) are ancestors of 09bb6e06, which is the latest `next-cursor` (`docs/working/watching.md:250`). Q-511 asks for `cc-isolated --probe-only` (`docs/working/watching.md:366-376`). The calling lines are `devcontainer-config/Dockerfile:563`, `:570` and `devcontainer-config/cc-isolated.sh:749`. Neither file matches `GATE_CODE`; both match `enforcement`.

**Evidence:** `docs/working/watching.md:250`, `docs/working/watching.md:366-376`, `D/log/probes.txt`

---

## Claim 15: Both guides on the trailer: "any manifest-hashed file under `devcontainer-config/`, `install.sh` there, or `scripts/cc-mod-check.sh` … (a change to comments or blank lines only passes without one)"

**Location:** `guides/cc-isolated-usage.md:1075-1081`, `guides/devcontainer-setup.md:287-294`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers files this repo can commit; the installed `claude-home/` payload and `projects/*.profile` are hashed but are never committed here, so the hook does not match them.
**Legibility-target:** for-orchestrator-synthesis

Same evidence as Claim 2. In addition, "every manifest-hashed file is in the enforcement set" and "install.sh is gated although it is not manifest-hashed" pass in E1.

**Evidence:** `test/hooks/live-verify-gate.bats:141-192`, `D/log/live-verify-gate.bats.txt`

---

## Claim 16: "Seen to pass: on 2026-12-23, in the image built from 09bb6e06 with Claude Code 2.1.357 … A logged-in session there logged a planted mod as left out and did not run it (watch Q-494)"

**Location:** `guides/devcontainer-setup.md:212-215`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers agreement with the committed watch record and a repeat of the script's pass in the same image; does not independently establish the 2.1.357 run or the logged-in session, which are past observations known only from that record.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/watching.md:464` records both: "printed "refused all four planted mods (3 s)" with exit 0; a logged-in session … logged "hooks module left out by cc-plugin-sec-default" for it, and the mod left no marker file". E10: this image's manifest reads `commit=09bb6e06…`, and the script printed "claude 2.1.358 refused all four planted mods (2 s)", exit 0. Claude Code has since updated itself, so 2.1.357 could not be re-run.

**Evidence:** `docs/working/watching.md:462-464`, `D/log/image.txt`

---

## Claim 17: "The install stages `scripts/cc-mod-check.sh` under `claude-home/`"; the unit step names `test/scripts/cc-mod-check.bats`; "That commit needs a `Live-verified:` trailer too"

**Location:** `guides/devcontainer-setup.md:327-328`, `guides/devcontainer-setup.md:353`, `guides/devcontainer-setup.md:452-454`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the staging source list, the named suite (it exists and passes) and the trailer for a `judge()` fix; the trailer is owed for the script's change, not for the stub's.
**Legibility-target:** for-orchestrator-synthesis

`CLAUDE_HOME_SRC` includes `scripts`, and `assemble "$stage/claude-home"` stages it. E3 passes. A `judge()` fix changes code lines, and E1's case shows a non-comment edit blocked with exit 2.

**Evidence:** `devcontainer-config/install.sh:125-150`, `devcontainer-config/install.sh:509`, `D/log/cc-mod-check.bats.txt`, `D/log/live-verify-gate.bats.txt`

---

## Claim 18: The hook's header and pattern comments, including "Not end-anchored, like most of `enforcement`"

**Location:** `hooks/live-verify-gate.sh:13-22`, `hooks/live-verify-gate.sh:112-127`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the set, the reason for the trailer, the anchoring, and comment-only, rename, delete, symlink and mode-change handling, plus the scan's reading of the changed pattern; does not re-check the header's list of commit spellings it misses.
**Legibility-target:** for-orchestrator-synthesis

- **Anchoring:** `install\.sh$` and `^scripts/cc-mod-check\.sh$` are anchored, the rest are not. E8: `Dockerfile.orig` and `cc-isolated.sh.orig` give `rc=2`; `install.sh.orig` and `cc-mod-check.sh.orig` give `rc=0`.
- **"lists only as an installed copy":** `enforcement_files()` prints six fixed names, the egress and profile globs, and the `claude-home` walk.
- **Handling:** comment and blank lines `rc=0`; delete, rename, symlink and mode change `rc=2`.
- **Scan:** it reads the new pattern and lists the script as an enforcement file (E2, E8).

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `hooks/live-verify-gate.sh:140-200`, `devcontainer-config/cc-isolated.sh:146-172`, `D/log/probes.txt`

---

## Claim 19: All copies of the gate-code list agree with `GATE_CODE`, and the counts agree

**Location:** `scripts/build-loop.sh:574-577`, `scripts/lib/dev-cycle-read.sh:1053-1065`, `skills/dev-cycle/SKILL.md:306`, `skills/dev-cycle/SKILL.md:932`, `test/scripts/build-loop-orchestrator.bats:639-640`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers list equality and the counts 12, twelve and nine; the `build-loop.sh` header and the lib comment were compared by reading, since no test holds them.
**Legibility-target:** for-orchestrator-synthesis

Every copy names five `scripts/*.sh` files, `scripts/lib/`, `skills/dev-cycle/` and the two `devcontainer-config` files, which is nine PATHS entries. The `cd`, the tip, those nine and the installer make twelve. The paste says `12)` and "of 12 checks"; the prose says "all twelve checks" and "PATHS' nine". No "eleven" or "eight" is left in the skill.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`, `skills/dev-cycle/SKILL.md:326-332`, `D/log/orch.txt`

---

## Claim 20a: "The launcher … runs it plain before each session and on --probe-only, and a non-zero exit stops the launch"; the lib comment's "every launch go[es] on only when it passes"

**Location:** `scripts/cc-mod-check.sh:12-14`, `scripts/lib/dev-cycle-read.sh:1061`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both launcher paths with a stubbed devcontainer CLI and exits 1, 3, 4, 126 and 127; does not establish how the real `devcontainer exec` returns a failing status (Q-511 says so too) or a claude started by hand in the container.
**Legibility-target:** for-orchestrator-synthesis

The call has no argument: `devcontainer exec "$@" /opt/claude-workflows/scripts/cc-mod-check.sh`. Any non-zero status reaches `return 1`. `finish_probe "$ws" "${dc[@]}"` (`devcontainer-config/cc-isolated.sh:1050`) comes before the only `devcontainer exec … claude`, under `set -euo pipefail`.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-776`, `devcontainer-config/cc-isolated.sh:1050-1058`, `D/log/iso.txt`

---

## Claim 20b: "a non-zero exit stops the build" (and the lib comment's "the image build … go[es] on only when it passes")

**Location:** `scripts/cc-mod-check.sh:10`, `scripts/lib/dev-cycle-read.sh:1061`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that both steps are bare `RUN` lines, which Docker is expected to stop on; does not establish an observed stopped build.
**Legibility-target:** for-orchestrator-synthesis

Execution is required and blocked: there is no Docker in this sandbox. Nothing contradicts the claim. The steps are `RUN …/cc-mod-check.sh --control` and `RUN …/cc-mod-check.sh`, with no `|| true` or pipe, and E3's Dockerfile case pins their form and order. This is a tooling limit, not a defect; the wording about the build is older than the branch in the script's header.

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `test/scripts/cc-mod-check.bats:404-428`, `D/log/image.txt`

---

## Claim 21: "which mirror … `enforcement_files()` and `host_tool_files()`, the owners of the lists, plus `install.sh` and `scripts/cc-mod-check.sh`"

**Location:** `skills/code-review/SKILL.md:763-767`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the description of the two regexes; does not establish that a review run obeys mechanic 7.
**Legibility-target:** for-orchestrator-synthesis

The two additions are the hook's only entries outside the two functions' lists. E1 pins both mirrors.

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `D/log/live-verify-gate.bats.txt`

---

## Claim 22: "the installer runs only after all twelve checks counted (the `cd`, the tip, PATHS' nine and the installer)"; the paste refuses when only `scripts/cc-mod-check.sh` differs

**Location:** `skills/dev-cycle/SKILL.md:326-335`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill's own paste run with a stub installer under bash, sh and (where present) zsh; does not establish the real installer's behaviour.
**Legibility-target:** for-orchestrator-synthesis

The test is "SKILL.md step 0.1's release paste installs from a checkout at main's tip and refuses…" (`test/scripts/build-loop-orchestrator.bats:678`). It reads PATHS from the skill, passes at main's tip, then runs `for p in $L; do … commit_all "after M"; both "$R" "$M" nope "$(stale "$p" "$M")"`. `scripts/cc-mod-check.sh` is one of those `$p`. `nope` requires exit 1, exactly that refusal, "11 of 12 checks passed" and no install.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:678-733`, `D/log/orch.txt`

---

## Claim 23: Titles and comments of the new and changed tests

**Location:** `test/hooks/live-verify-gate.bats:195-230`, `test/scripts/live-verify-trailer-scan.bats:75-79`, `test/scripts/build-loop-check.bats:271-284`, `test/scripts/build-loop-merge.bats:371`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the bodies test what the titles and comments say, and that they pass; mutation of the branch's patterns was not repeated here.
**Legibility-target:** for-orchestrator-synthesis

Examples: "A comment-only edit needs no trailer; a changed exit status does" asserts status 0 and then 2. "Moved to an ungated name, it is still gated" uses `git mv` and asserts 2. E1, E2, E5 and E6 pass.

**Evidence:** `test/hooks/live-verify-gate.bats:195-230`, `D/log/live-verify-gate.bats.txt`, `D/log/live-verify-trailer-scan.bats.txt`, `D/log/check.txt`, `D/log/merge.txt`

---

## Claim 24: Commit a3f42d18 (gate code, twelve checks, trailer reason, digest does not move, scan needs no change; its two trailers)

**Location:** commit `a3f42d18`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against its diff; the future runs the trailers name have not happened.
**Legibility-target:** for-orchestrator-synthesis

`scripts/live-verify-trailer-scan.sh` is not in the branch diff, and the digest is unchanged. The commit's `cc-verify.sh` change is the one `say "6. …"` line. E10 found no Docker. E8's scan reports `missing=0`, so both trailers are read as such.

**Evidence:** `devcontainer-config/cc-verify.sh:322`, `D/log/probes.txt`, `D/log/image.txt`

---

## Claim 25: Commits 61321382, f351b14c, 60b48d72 and 68b55621 (counts, rubric rows, "Wording only", review and fix-drift results)

**Location:** commits `61321382`, `f351b14c`, `60b48d72`, `68b55621`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the messages against their diffs, the rubric, the override log and the loop's saved fix-drift output; does not re-judge the reviews.
**Legibility-target:** for-orchestrator-synthesis

- **61321382:** "119 code lines" equals 89 added + 30 removed against main, leaving out `docs/`. The override log held four rows for this branch at that commit. The two skill edits are a path, counts and one name.
- **60b48d72:** the rubric header records run counts "1, 3", and four critic reports are committed. It shows no red.
- **f351b14c and 68b55621:** the saved output shows one finding on 61321382. On 60b48d72 it shows one finding about the pre-mortem plus two rows about saved critic reports.
- None of the four touches a file the hook gates, so no trailer is owed.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md:1-2`, `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-mod-check-gate-code/drift.log`, `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-mod-check-gate-code/drift2.log`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 9** (`docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:32`): `--control` catches a loaded mod read as refused only when the fault is in the shared detection; a fault in the plain run's own arm passes both runs (shown by mutant B).
- **Claim 12** (`docs/working/research-2026-12-23-mod-check-gate-code.md:45`): "the only text in that step that names the probe" overlooks the printed error `--probe-only failed (above).` on the next line.

### Unverifiable
- **Claim 20b** (`scripts/cc-mod-check.sh:10`): seeing a non-zero exit stop the image build needs Docker. Nothing found contradicts it.

## Goal-Alignment Note

- **Success criterion:** a complete report in the code-fact-check schema, with every checkable claim in the diff verdicted, returned as the final message.
- **Answered:** all seven listed areas. Every copy and count agrees, the paste behaves as stated, and the hook, launcher, guide, decision-log and commit claims hold. The two imprecise sentences are both in this loop's own working docs; neither affects code, a guide or a gate.
- **Out of scope:** the review records under `docs/reviews/`, the design choices themselves, real Docker or host runs, and the full test suite (only the affected suites and cases ran).
- **Escalate:** nothing blocks landing on fact-check grounds. The shared probe directory `p3/` was also in use by another reviewer, whose pointer file replaced mine. Two of my clones (`extra`, `merged`) briefly landed in their `p3/UXhQt4/`; I removed only those two, and my runs were repeated in my own directory. The worktree is unchanged.
