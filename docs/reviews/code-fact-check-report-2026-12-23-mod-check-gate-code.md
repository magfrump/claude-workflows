Commit: 68b55621

# Code Fact-Check Report

**Repository:** claude-workflows (feat/mod-check-gate-code)
**Scope:** `git diff main...HEAD` without this loop's own `docs/reviews/` records, plus the commit messages
**Checked:** 2026-12-23
**Total claims checked:** 28
**Summary:** 23 verified, 3 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable
**Commit:** 68b55621
**Replication:** k=3

Merged from the three replicate reports beside this file, most severe verdict first; claim numbers inside a section's evidence are that replicate's own.

---

## Claim 1: "live ones: `scripts/lite-review.py`, `scripts/cc-mod-check.sh`, `test/skills/generate-reports.bash`"

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that these three, and no other shipped script found by search, start a headless `claude -p`; does not establish that each one meets every clause of the rule (the mod check's cwd is `$T/proj`, which holds a planted skill by design, so it is not "an empty cwd").
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the caller list being complete for shell and Python files under scripts, hooks, devcontainer-config, workflows, skills and test/skills, and the added script not passing `--bare`; does not establish that every caller meets every other clause of the rule." · r3: "Covers that all three call headless claude and that a search outside docs/, archive/ and runs/ finds no fourth live caller; does not establish that each call meets every flag rule in the bullet (the mod check's cwd holds its planted probes, so it is not an "empty cwd")."

- `scripts/cc-mod-check.sh`: `run -p hi --tools "" --strict-mcp-config --plugin-dir "$T/flag" …`, and `run` calls `claude "$@"` (`:96`). It passes no `--bare`.
- `scripts/lite-review.py:247`: `"claude", "-p",`.
- `test/skills/generate-reports.bash:333`: `| claude "${claude_args[@]}" \`.
- Other hits are test fixtures, comments or the launcher's interactive session (paraphrased — no quote available because the claim covers absence of further matches).

**Evidence:** `scripts/cc-mod-check.sh:96`, `scripts/lite-review.py:247`, `test/skills/generate-reports.bash:333`

---

## Claim 2: what the hook gates, the five host tools, and "a change to comments or blank lines only passes without one"

**Location:** `README.md:162`; same statement in `guides/cc-isolated-usage.md:1075-1082`, `guides/devcontainer-setup.md:287-291`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers commits the hook sees (index of its own worktree) for `scripts/cc-mod-check.sh` and a host tool; does not establish coverage of commits made from another checkout (the guides say so themselves), and a shebang-only edit also passes, because the hook reads `#!` as a comment.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the gated mod-check path, the five host-tool names, the two trailers and the comment-only exemption for both sets; does not establish coverage of commits the hook does not see (`git -C DIR commit`; probe exit 0), and a shebang-only edit also counts as a comment." · r3: "Covers the gated set, the five host tools, both trailers and the comment-only clause for commits the hook sees; does not establish coverage of commits from another checkout (a documented gap) or of the disable variable."

Probe results on the real hook:
- `comment-only -> exit 0`, `blank-only -> exit 0`
- `code-notrailer -> exit 2`, `code-hosttrailer -> exit 2`, `code-livetrailer -> exit 0`
- `hosttool -> exit 2`, `hosttool-comment -> exit 0`

The five names in the README and guide match `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'` (`hooks/live-verify-gate.sh:127`).

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `:139-193`; `bash hookprobe.sh <worktree>/hooks/live-verify-gate.sh <dir>`, cwd probe dir, 20:51:20, per-case exits in `L/hookprobe.log`; `bats --tap test/hooks/live-verify-gate.bats`, cwd clone, exit 0, 47 ok, `L/hook.log`

---

## Claim 3: both guides' trailer sentences

**Location:** `guides/cc-isolated-usage.md:1075-1081`, `guides/devcontainer-setup.md:287-291`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `install.sh` and `scripts/cc-mod-check.sh` being gated and the comment-only exemption; does not establish that every such commit is seen, which both guides say next to these sentences.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers commits the hook sees (index of its own worktree) for `scripts/cc-mod-check.sh` and a host tool; does not establish coverage of commits made from another checkout (the guides say so themselves), and a shebang-only edit also passes, because the hook reads `#!` as a comment." · r3: "Covers files this repo can commit; the installed `claude-home/` payload and `projects/*.profile` are hashed but are never committed here, so the hook does not match them."

The pattern holds `install\.sh$` and `^scripts/cc-mod-check\.sh$` (`hooks/live-verify-gate.sh:119`). Probe and suite results are as in claim 2.

**Evidence:** `hooks/live-verify-gate.sh:119`, `L/hookp.log`, `L/hook.log`

---

## Claim 4: "When the self-probe and then the mod check pass, this hash is recorded as 'verified live'"

**Location:** `devcontainer-config/Dockerfile:497-498`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the launcher's order and recording with a stubbed `devcontainer`; does not establish a real container run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the launcher's ordering and receipt write with the suite's stubbed `devcontainer`; does not establish a real Docker build or launch." · r3: "Covers the order (probe_boundary, probe_mods, record) and the rebuild on a hash mismatch, run with a stubbed devcontainer CLI; does not establish behaviour with real Docker."

- Both paths call `probe_boundary` and then `finish_probe`.
- `finish_probe` does `probe_mods "$@" || return 1`, then `record_verified_live` (`devcontainer-config/cc-isolated.sh:767-769`).
- `record_verified_live` writes `"$CC_CONFIG_HASH"` (`:131-133`).
- A container with another hash is rebuilt: `if ! container_config_matches …; then … devcontainer up --remove-existing-container`.

**Evidence:** `devcontainer-config/cc-isolated.sh:131-133`, `:767-775`; `bats --tap -f 'mod|finish_probe|probe-only|verified' test/cc-isolated-functions.bats`, cwd clone, exit 0, 23 ok, finished 20:49:42, `L/launch.log`

---

## Claim 5: "6. --probe-only: build, boot, self-probe and mod-check the staged config"

**Location:** `devcontainer-config/cc-verify.sh:322`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the launcher's `--probe-only` does, in that order, with a stubbed CLI; does not establish a run of `cc-verify.sh` itself on a host.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what `--probe-only` does in the repo's launcher, run with a stubbed CLI; does not establish a real `cc-verify` run (needs Docker), or what an installed launcher older than df82044d would do." · r3: "Covers what `--probe-only` does in the launcher that step 6 calls; does not establish a real cc-verify run, which needs a host with Docker."

The step runs `"$LAUNCHER" --probe-only "$WS"` (`:323`). The launcher's probe arm is `devcontainer up --remove-existing-container`, `probe_boundary "$ws"`, `finish_probe "$ws" "${dc[@]}"`, `exit 0`. The mod check is inside `finish_probe`.

**Evidence:** `devcontainer-config/cc-verify.sh:322-323`, `devcontainer-config/cc-isolated.sh:767-768`; `L/launch.log` tests 14, 16, 18, 21 (command, cwd, exit and time as Claim 3)

---

## Claim 6: Decision-log row 96

**Location:** `docs/decisions/log.md:119`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both pattern matches, the merge-entry and trailer consequences, the reason for `Live-verified:`, and the cited rows and file; does not establish that the merge gate executes this script (it does not; "the merge gate's own code" means membership in `GATE_CODE`).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers both pattern matches, the comment-only qualifier, "a self-merge could change it" under main's pattern, and the reason for the trailer choice; does not establish that the rule is in force before a release installs this gate." · r3: "Covers the two patterns, the required heading, the trailer rule and the launch path; does not establish the image-build half by execution (Claim 20b), nor that the currently installed gate enforces it."

- `GATE_CODE='^scripts/(build-loop|cc-mod-check|d6|…` (`scripts/lib/dev-cycle-read.sh:1065`).
- `…|^scripts/cc-mod-check\.sh$'` (`hooks/live-verify-gate.sh:119`).
- The floor and approved-merge cases pass with the new path.
- Before this branch a self-merge could change the script: main's `GATE_CODE` has no `cc-mod-check`.
- Rows 45, 71 and 95 exist and say what they are cited for.

**Evidence:** `bats --tap -f 'floor' test/scripts/build-loop-check.bats`, exit 0, 9 ok, `L/floor.log`; `bats --tap -f 'merge-gate-STEM' test/scripts/build-loop-merge.bats`, exit 0, 1 ok, `L/merge.log`; both cwd clone, 20:50:10 to 20:51:19

---

## Claim 7: The plan's statements (what changes, what gains a pin, test table, prior merges)

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:3-31`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the approach sentence, the test table and the merge references; does not establish the line and token estimates, which are forecasts.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers "PATHS' nine" gaining a pin, the two hand-kept comments, "the paste's count is PATHS + 3", merges f54d2405 and df82044d, and the test rows other than Scan; does not establish the line or context estimates." · r3: "Covers the approach, the pins and each row of the test table; does not establish the line and token estimates."

- "PATHS' nine" is newly pinned: the orchestrator test now requires `all twelve checks counted (the ${q}cd$q, the tip, PATHS' nine and the installer)` (`test/scripts/build-loop-orchestrator.bats:786`). Main's test stopped at "all eleven checks counted".
- No test reads the `build-loop.sh` header or the lib comment, so "kept by hand" is right (paraphrased — no quote available because the claim covers absence of a test).
- Every row of the test table has a matching passing case.
- f54d2405 and df82044d are the two mod-check merges.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:637-644`, `:697-698`, `:786`; `L/orch.log`, `L/floor.log`, `L/merge.log`, `L/hook.log`, `L/scan.log`

---

## Claim 8: "Scan | lists a commit to the script with no trailer"

**Location:** `docs/working/plan-2026-12-23-mod-check-gate-code.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the new scan case exercises; does not suggest the scan misses a commit with no trailer at all, which older cases cover for other enforcement files.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r1: "Covers the approach sentence, the test table and the merge references; does not establish the line and token estimates, which are forecasts." · r3: "Covers the approach, the pins and each row of the test table; does not establish the line and token estimates."

The listed commit does carry a trailer, of the wrong kind: `change $'x\n\nHost-tool-tested: no' scripts/cc-mod-check.sh` (`test/scripts/live-verify-trailer-scan.bats:77`), expected as `missing $SHA Live-verified scripts/cc-mod-check.sh`. Precise wording: "lists a commit to the script with no `Live-verified:` trailer". This is the loop's own record and nothing acts on it.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:75-79`, `L/scan.log`

---

## Claim 9: The pre-mortem's bypass-family table and its closing sentence

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:13-25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row as written; does not establish that the table lists every possible family.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers each row's stated mechanism; does not establish that the list of families is exhaustive." · r3: "Covers each row's stated coverage; does not establish that the list of families is complete."

- **Other case:** hook `othercase -> exit 0`. The gate lower-cases: `[[ "$lp" =~ $GATE_CODE ]]` (`scripts/lib/dev-cycle-read.sh:1097`).
- **Rename, delete, symlink, mode change:** all `exit 2`. The gate uses `diff-tree -r --no-renames` (`scripts/build-loop.sh:1916`).
- **Dockerfile and launcher:** both are in `enforcement`, neither is in `GATE_CODE`. The managed settings file is written by a Dockerfile `RUN`.
- **Helper:** the script has no `source` or `.` line (paraphrased — no quote available because the claim covers absence of code; I read the whole file).
- **Shebang:** `shebang-only -> exit 0`.
- **Old image:** `/opt/claude-workflows/.manifest` reads `commit=09bb6e06…`, and its `GATE_CODE` has no `cc-mod-check`.

**Evidence:** `L/hookprobe.log` (Claim 2's command), `scripts/build-loop.sh:1916`, `:1955`, `hooks/live-verify-gate.sh:119`

---

## Claim 10: Failure narratives 1 to 3 (count left at 11; pattern on its own line)

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:29-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three mechanisms and their named guards; does not establish the severity and plausibility ratings.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the paste's behaviour with the count at 11 and at 12, and the guards named; the scan's refusal of a second pattern line was read, and is exercised only by the suite's existing cases, not by a probe of this exact edit." · r3: "Covers the mechanisms and the named guards; narratives 1 and 2 were checked by reading the `case` arms plus the passing guard test, not by running a paste whose count was left at 11."

I set the paste's `case` arm back to 11 and ran it with a stub installer:
- All paths agree: refused, exit 1 (narrative 1).
- Only the mod check differs: `INSTALLER RAN`, exit 0 (narrative 2).

For narrative 3, a second `enforcement=` line made the scan exit 2 with "names enforcement in a way the scan does not model".

The guards hold: the test computes `n=$(( $(wc -w <<<"$L") + 2 ))` and changes each path in turn.

**Evidence:** `bash paste.sh <worktree>/skills/dev-cycle/SKILL.md <dir>`, cwd probe dir, 20:52:13, per-case exits in `L/paste.log`; `test/scripts/build-loop-orchestrator.bats:697`, `:724-727`. The narrative 3 probe (`bash scripts/live-verify-trailer-scan.sh ab8dabce` in a second clone with the extra line committed, 20:51:29, exit 2) was printed to the console only; its output has no saved file.

---

## Claim 11: "the build's `--control` run catches one that calls a mod refused when it loaded"

**Location:** `docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md:32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two mutants of the script under the suite's own stub `claude`; does not establish behaviour with a real build.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers which wrongly-passing scripts `--control` catches, shown with the suite's stub in "every mod loads" mode; does not establish anything about the shipped script, which correctly exits 3 there." · r3: "Covers which wrongly passing scripts the control run exposes; does not dispute the main point, that some do not show and the owner's merge entry is the guard."

This is true when the fault is in the per-mod reading, which both runs share. It is not true when the fault is only in the plain run's own branch.

| Mutant | Plain run, all mods loaded | `--control` |
|---|---|---|
| M1: every mod read as "left out", marker ignored | exit 0, "refused all four planted mods" | exit 3 (caught) |
| M2: only the plain branch ignores mods that ran | exit 0, "refused all four planted mods" | exit 0, "loaded all four planted mods" (not caught) |

The plain branch has its own test, `if [ -n "$ran" ]; then` (`scripts/cc-mod-check.sh`, inside `if [ $want = refused ]`; I read the block to the end of the file). `--control` never runs that test.

Precise version: "catches one that misreads a loaded mod as refused in both runs, not a fault in the plain run's own branch". The sentence's conclusion, that a wrong pass may not show and the owner's merge entry is the guard, is unaffected.

**Evidence:** `scripts/cc-mod-check.sh:141-157`; `bats --tap mutants.bats`, cwd probe dir, 3 ok, exit status not captured separately (piped through `tee`), 20:52:10, `L/mutants.log`

---

## Claim 12: The research doc's "What exists" and "Design choices" (search, copies, pins, hook, hashing, candidates)

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:7-46` (except line 45, see Claim 10)
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five named searches rerun on main, the copy table, the pin column and the facts behind each candidate; does not establish that the chosen design is best. The search also hits `docs/roadmap.md`, `docs/decisions/log.md` and other files that name the variable or the two scan files, which the doc does not list, but none holds a copy of the pattern.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the readers of `GATE_CODE`, the named search (repeated) and its table of copies with their earlier pins, the scan's two reading points, where the script runs, and how it is hashed; does not establish copies inside the excluded directories." · r3: "Covers the four uses of `GATE_CODE`, the six copies and their earlier pins, by re-running the search on main and a wider one on HEAD; does not count prose that names only the two scan files (log row 95, the guides), which is not a copy of the pattern."

- No old pattern, "eleven checks" or "PATHS' eight" text is left outside dated records.
- `build-loop.sh` uses `GATE_CODE` in the four stated ways: `floor` through the lib, `:1955` (heading), `:2945` ("an in-cycle fix never edits it"), `:3045` (closing line).
- `test/scripts/git-exec-state.bats:280` reads the pattern with `sed` at run time.
- `CLAUDE_HOME_SRC=(… hooks scripts)` (`devcontainer-config/install.sh:146`), and `find claude-home \( -type f -o -type l \)` in `enforcement_files()`.
- Candidate B: `[ "$regex_names" = "$list" ]` holds the pattern to `host_tool_files` (`test/hooks/live-verify-gate.bats:441`).

**Evidence:** `scripts/build-loop.sh:1955`, `:2945`, `:3045`; `devcontainer-config/install.sh:146`; `devcontainer-config/cc-isolated.sh:146-172`; `docs/constraints.md:4`

---

## Claim 13: Research, where the script runs, how it is hashed, the trailer candidates A to E, the anchored pattern

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:23-44`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the facts the candidates rest on; does not judge the choice.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1: "Covers the five named searches rerun on main, the copy table, the pin column and the facts behind each candidate; does not establish that the chosen design is best. The search also hits `docs/roadmap.md`, `docs/decisions/log.md` and other files that name the variable or the two scan files, which the doc does not list, but none holds a copy of the pattern." · r2: "Covers the factual statements; does not establish the design judgments, or "no other hit bears on this change", which is an opinion about the grep's hits."

- `devcontainer-config/Dockerfile:563` and `:570` are the two runs. `CLAUDE_HOME_SRC=(… hooks scripts)` in `install.sh` stages the script. `enforcement_files()` walks `find claude-home`.
- For B, "the hook's host_tools regex names exactly host_tool_files, no more" is a test (`test/hooks/live-verify-gate.bats:433`). The hook's text says "No live probe can exercise them".
- The scan reads both ends: `patterns "$TIP" …` and `patterns "$CUR" …`.

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/cc-isolated.sh:146-172`, `test/hooks/live-verify-gate.bats:433-441`

---

## Claim 14: "It is the heading the tool prints for step 6, the only text in that step that names the probe"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:45`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the text of step 6 in `cc-verify.sh`; does not bear on the edit itself, which is right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers the text of step 6 in `cc-verify.sh`; does not affect the choice to change the heading, which holds." · r3: "Covers the "only text" clause; that it is a printed heading and not a comment is right, and so is the edit."

It is the printed heading, and it is the only text that says what the probe run does. The step's failure message also names the probe: `die "--probe-only failed (above)."` (`devcontainer-config/cc-verify.sh:323`).

Precise version: "the only text in that step that says what the probe does".

**Evidence:** `devcontainer-config/cc-verify.sh:322-323`

---

## Claim 15: Research "Invariants", "Prior art", "Gotchas" and "Files read"

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:48-98`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the digest, the pin arithmetic, merge 6977b1a4, the failure-pattern command, `--help`, and that every listed file exists; does not establish that no other failure-pattern hit bears on the change, which is a judgment.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the factual statements; does not establish the design judgments, or "no other hit bears on this change", which is an opinion about the grep's hits." · r3: "Covers the digest staying put, the scan's line model, merge 6977b1a4, FP-153, FP-192, the grep command and `--help`; does not judge "no other hit bears on this change"."

- The scan suite's digest is unchanged, `77c07e9eabdc…` (`test/scripts/live-verify-trailer-scan.bats:302`), and it passes on the changed hook. The test blanks both pattern values with `sed`.
- Before 6977b1a4, `host_tools` already named both scan files and `GATE_CODE` did not. After it, `GATE_CODE` did.
- The quoted `grep` returns FP-153 and FP-192 among its hits.
- `--help` prints the header, the new launcher sentence included.
- The trailer scan lists none of this branch's commits.

**Evidence:** `bats --tap test/scripts/live-verify-trailer-scan.bats`, cwd clone, exit 0, 22 ok, 20:48:45, `L/scan.log`; `L/scan-ab8dabce.log`; `docs/failure-patterns.md:296`, `:335`

---

## Claim 16: "For the dev cycle" (release, live check owed, watch Q-387, still open)

**Location:** `docs/working/research-2026-12-23-mod-check-gate-code.md:100-105`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the state on 2026-12-23 with this tip standing in for main; does not establish the scan's output if other commits land first. "The commits say" is one commit, a3f42d18, which carries both trailers.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the predicted scan output from cursor 09bb6e06 on a simulated merge of HEAD into today's main, the lines that call the check, and Q-511's text; does not establish output after other branches land first, or that the owed live runs will pass." · r3: "Covers the gate paths touched, the fourth note, the cursor and the statements of what stays open; does not establish what a later release or host run will show."

- **Q-387:** the latest cursor in `docs/working/watching.md` is `09bb6e068d22…`. The scan from there to this tip printed the fourth note, "the hook's patterns differ between the cursor and the tip", with `commits=14 missing=0`.
- **Older commits:** all three commits to the script on main are ancestors of 09bb6e06.
- **Q-511** asks for `cc-isolated --probe-only` at the next release.
- **Calling lines:** `devcontainer-config/Dockerfile:563` and `:570`, and `devcontainer-config/cc-isolated.sh:749`. Neither file matches `GATE_CODE`.
- **Running gate:** it is the old one (Claim 7, last bullet).

**Evidence:** `bash scripts/live-verify-trailer-scan.sh 09bb6e06` in a second clone with `main` at 68b55621, exit 0, 20:51:29, `L/scan-09bb6e06.log`; `docs/working/watching.md:366-376`

---

## Claim 17: "Seen to pass: on 2026-12-23, in the image built from 09bb6e06 with Claude Code 2.1.357 …"

**Location:** `guides/devcontainer-setup.md:212-215`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the recorded observation in watch Q-494; does not re-establish the logged-in half or the 2.1.357 run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement with the recorded observations in watch Q-494, and a fresh pass of the plain check in this container; does not reproduce the original 2.1.357 run or the logged-in session, which rest on that record alone." · r3: "Covers agreement with the committed watch record and a repeat of the script's pass in the same image; does not independently establish the 2.1.357 run or the logged-in session, which are past observations known only from that record."

Q-494's answer reads: "both observations made in the image `09bb6e06`, Claude Code 2.1.357, on 2026-12-23 … printed "refused all four planted mods (3 s)" with exit 0; a logged-in session started with a planted mod logged "hooks module left out by cc-plugin-sec-default" for it, and the mod left no marker file" (`docs/working/watching.md:464`).

As corroboration, I ran the installed copy in this container (image 09bb6e06, Claude Code since updated to 2.1.358). It printed "refused all four planted mods (1 s)" and exited 0.

**Evidence:** `docs/working/watching.md:462-464`; `L/real.log` (20:52:14)

---

## Claim 18: The setup guide's staged-under-`claude-home/` sentence, the unit-layer step, and "That commit needs a `Live-verified:` trailer too"

**Location:** `guides/devcontainer-setup.md:327-328`, `:351-353`, `:452-454`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the script is staged and hashed, that the named suite exists and passes, and that a code change to `judge()` is gated; does not establish the on-host steps of the sequence.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the staging path, the named suite existing and passing, and the trailer being required for a `judge()` fix; does not establish an install run on a host." · r3: "Covers the staging source list, the named suite (it exists and passes) and the trailer for a `judge()` fix; the trailer is owed for the script's change, not for the stub's."

- `scripts` is in `CLAUDE_HOME_SRC` (`devcontainer-config/install.sh:146`), and `enforcement_files()` walks `claude-home`.
- `test/scripts/cc-mod-check.bats` passes.
- `judge()` is in the script, and the stub with the log wording is in that suite.
- A change to the script's code without the trailer exits 2 (Claim 2).

**Evidence:** `devcontainer-config/install.sh:146`; `bats --tap test/scripts/cc-mod-check.bats`, cwd clone, exit 0, 21 ok, 20:48:59, `L/modcheck.log`; `L/hookprobe.log`

---

## Claim 19: The hook's header and comments, "Not end-anchored, like most of `enforcement`" included

**Location:** `hooks/live-verify-gate.sh:13-16`, `:112-118`, `:125`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text this branch changed plus the NARROWING paragraph's rename, deletion and mode-change statements; does not establish the header's list of commits the hook misses, which the branch does not touch.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what is gated, by which trailer and why, the anchoring sentence, and renames, deletions, mode changes and comment-only changes; does not establish coverage of commits listed under "WHICH COMMITS IT SEES"." · r3: "Covers the set, the reason for the trailer, the anchoring, and comment-only, rename, delete, symlink and mode-change handling, plus the scan's reading of the changed pattern; does not re-check the header's list of commit spellings it misses."

- Two of the eight `devcontainer-config/` and `scripts/` alternatives end in `$` (`install\.sh$` and `cc-mod-check\.sh$`); the rest do not.
- New files: `Dockerfile.orig` and `cc-isolated.sh.orig` are gated (exit 2), `cc-push.sh.orig` is gated as a host tool (exit 2), and `install.sh.orig` and `cc-mod-check.sh.orig` are not (exit 0).
- Delete, rename, mode change and symlink each exit 2.
- `enforcement_files()` lists the script only through its `claude-home` walk.
- The trailer scan reads the changed pattern line and judges the new path.

**Evidence:** `hooks/live-verify-gate.sh:119`, `:127`, `:158`; `L/hookprobe.log`; `L/hook.log`; `L/scan.log`

---

## Claim 20: Every copy of the gate-code list, and the counts 12, twelve and nine

**Location:** `scripts/lib/dev-cycle-read.sh:1055-1065`; copies at `scripts/build-loop.sh:574-577`, `skills/dev-cycle/SKILL.md:306`, `:326`, `:331-332`, `:932`, `test/scripts/build-loop-orchestrator.bats:639-640`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement of all copies at this commit, and "All reach a session only from a release"; does not establish that the header and lib comment stay in step later, since no test reads them.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement of all copies and counts at HEAD; does not establish that the two comments stay in step, since no test pins them." · r3: "Covers list equality and the counts 12, twelve and nine; the `build-loop.sh` header and the lib comment were compared by reading, since no test holds them."

- The pattern in the lib, the skill's step 7 and the test literal are byte-identical.
- PATHS holds 9 entries: five scripts, two directories and two scan files. The `build-loop.sh` header names the same nine.
- 1 (`cd`) + 1 (tip) + 9 (PATHS) + 1 (installer) = 12, which matches `in 12)`, `of 12 checks passed` and "all twelve checks".

**Evidence:** `bats --tap -f 'image-lag paths|release paste|merge-entry slug rule' test/scripts/build-loop-orchestrator.bats`, cwd clone, exit 0, 4 ok, 20:50:53, `L/orch.log`; `L/paste.log` ("PATHS words: 9"); `L/ges.log`

---

## Claim 21: "The launcher … runs it plain before each session and on --probe-only, and a non-zero exit stops the launch"; "every launch go[es] on only when it passes"

**Location:** `scripts/cc-mod-check.sh:12-14`, `scripts/lib/dev-cycle-read.sh:1061`; also `docs/working/research-2026-12-23-mod-check-gate-code.md:24`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the launcher with a stubbed `devcontainer` returning 0, 1, 3, 4, 126 and 127; does not establish how a real `devcontainer exec` hands back a failing status (watch Q-511 notes the same limit).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers both launcher paths with a stubbed CLI and the two Dockerfile `RUN` lines by reading; does not establish how the real `devcontainer exec` returns a failing status (Q-511 states this residue too), or a real image build." · r3: "Covers both launcher paths with a stubbed devcontainer CLI and exits 1, 3, 4, 126 and 127; does not establish how the real `devcontainer exec` returns a failing status (Q-511 says so too) or a claude started by hand in the container."

- The call has no argument: `devcontainer exec "$@" /opt/claude-workflows/scripts/cc-mod-check.sh` (`devcontainer-config/cc-isolated.sh:749`).
- Any status but 0 reaches `return 1`, and `set -euo pipefail` ends the launcher before `devcontainer exec … claude` (`:1058`).
- The tests assert that no `claude` call was made, that no receipt was written and that the exit status is 1.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-775`, `:1058`; `L/launch.log` tests 13 to 23 (command, cwd, exit and time as Claim 3)

---

## Claim 22: The image build goes on only when the check passes ("a non-zero exit stops the build")

**Location:** `scripts/cc-mod-check.sh:11-12`, `scripts/lib/dev-cycle-read.sh:1061`, `docs/decisions/log.md:119`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that the Dockerfile text is consistent with the claim; does not establish an observed failing build. Execution is required and is blocked: this sandbox has no `docker`, `podman` or `devcontainer`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Verified (compound) · r3=Unverifiable
**Replicate annotations:** r2: "Covers both launcher paths with a stubbed CLI and the two Dockerfile `RUN` lines by reading; does not establish how the real `devcontainer exec` returns a failing status (Q-511 states this residue too), or a real image build." · r3: "Covers only that both steps are bare `RUN` lines, which Docker is expected to stop on; does not establish an observed stopped build."

Nothing contradicts it. `RUN /opt/claude-workflows/scripts/cc-mod-check.sh --control` (`devcontainer-config/Dockerfile:563`) and `RUN /opt/claude-workflows/scripts/cc-mod-check.sh` (`:570`) are bare `RUN` lines with no `|| true`. A static test in the mod check's suite pins their order and user. To verify it, build an image on a host with a check that fails.

**Evidence:** `devcontainer-config/Dockerfile:563`, `:570`; `test/scripts/cc-mod-check.bats:403-428`

---

## Claim 23: Mechanic 7, "… plus `install.sh` and `scripts/cc-mod-check.sh`"

**Location:** `skills/code-review/SKILL.md:763-767`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the two regexes add beyond the two launcher functions; does not establish that a review run follows the mechanic.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the regexes mirroring the two launcher functions "plus `install.sh` and `scripts/cc-mod-check.sh`"; does not establish that a review run applies the mechanic." · r3: "Covers the description of the two regexes; does not establish that a review run obeys mechanic 7."

The `enforcement` pattern is the six files and `egress/` that `enforcement_files()` prints, plus `install\.sh$` and `^scripts/cc-mod-check\.sh$` (`hooks/live-verify-gate.sh:119`). Neither of those two is a root entry in that function.

**Evidence:** `hooks/live-verify-gate.sh:119-127`, `devcontainer-config/cc-isolated.sh:146-172`, `:217-223`

---

## Claim 24: The release paste installs only when all twelve checks pass, and refuses when only the mod check differs

**Location:** `skills/dev-cycle/SKILL.md:326-335`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paste with a stub installer under `sh` (my probe) and under bash, sh and any zsh present (the suite), broken copies included; does not establish what the real `install.sh` does afterwards.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the paste with a stub installer: all agree, only the mod check differs, off the tip, failed reads, and broken lines; does not establish a run against the real installer." · r3: "Covers the skill's own paste run with a stub installer under bash, sh and (where present) zsh; does not establish the real installer's behaviour."

My probe on the line extracted from the skill:
- All agree: `INSTALLER RAN`, exit 0.
- Only `scripts/cc-mod-check.sh` differs: "release refused: scripts/cc-mod-check.sh changed after M …" and "release refused: 11 of 12 checks passed", exit 1, no install.

The test that shows it is "SKILL.md step 0.1's release paste installs from a checkout at main's tip and refuses …" (`test/scripts/build-loop-orchestrator.bats:678`). Its loop `for p in $L; do … nope "$(stale "$p" "$M")"` (`:724-727`) changes each path alone, the mod check included.

**Evidence:** `L/paste.log` (20:52:13; command as Claim 8a); `L/orch.log` test 2

---

## Claim 25: New test titles and in-test comments

**Location:** `test/hooks/live-verify-gate.bats:195-230`, `test/scripts/live-verify-trailer-scan.bats:75-79`, `test/scripts/build-loop-check.bats:274`, `:284`, `test/scripts/build-loop-merge.bats:371`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each case asserts what its title and comments say, and passes; does not establish by mutation in this run that each fails without the change.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers each title and comment against its body, and all of them passing at HEAD; does not establish that each case fails without the change, which I did not re-run by mutation." · r3: "Covers that the bodies test what the titles and comments say, and that they pass; mutation of the branch's patterns was not repeated here."

- "A comment-only edit needs no trailer; a changed exit status does": the case asserts 0, then 2 after `sed -i 's/^exit 3$/exit 0/'`.
- "Moved to an ungated name, it is still gated": it asserts 2 after `git mv`.
- "the manifest hashes only its installed copy": see Claim 15.

**Evidence:** `L/hook.log`, `L/scan.log`, `L/floor.log`, `L/merge.log` (commands and times as above)

---

## Claim 26: The checkable content of the six commit messages

**Location:** commits a3f42d18, 61321382, d3ab770b, f351b14c, 60b48d72, 68b55621
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers effects, file lists, row IDs, counts and trailers against the repository; does not establish how the reviews were run (Claim 22).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the described changes, trailers, row IDs, "119 code lines", four declined findings and "wording only"; "no red" is checked against the saved rubric, not by redoing those passes." · r3: "Covers the message against its diff; the future runs the trailers name have not happened."

- **a3f42d18:** each stated effect holds (Claims 1, 2, 16, 19). The scan script is unchanged and its digest did not move. It is the only commit that changes gated files, and it carries both trailers. "Only a printed heading in cc-verify.sh changed" matches the diff. This sandbox has no Docker.
- **61321382:** "119 code lines against main" matches pr-prep's exclusion of `docs/` (89 added + 30 removed; paraphrased — no quote available because it is a computed count). It adds four override-log rows. Its two skill files change only a path, counts and one name across the branch.
- **60b48d72:** every edit it names is in its diff. The rubric has rows A7, A8, C10 and C11, and there are three replicate fact-check reports and four critic reports.
- **f351b14c, 68b55621:** each changes only the one file its subject describes.

**Evidence:** `git log main..HEAD`; `git show --stat` per commit; `workflows/pr-prep.md:91`; `L/scan-ab8dabce.log` (`missing=0`)

---

## Claim 27: Commits 61321382, f351b14c, 60b48d72 and 68b55621 (counts, rubric rows, "Wording only", review and fix-drift results)

**Location:** commits `61321382`, `f351b14c`, `60b48d72`, `68b55621`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the messages against their diffs, the rubric, the override log and the loop's saved fix-drift output; does not re-judge the reviews.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1: "Covers effects, file lists, row IDs, counts and trailers against the repository; does not establish how the reviews were run (Claim 22)." · r2: "Covers the described changes, trailers, row IDs, "119 code lines", four declined findings and "wording only"; "no red" is checked against the saved rubric, not by redoing those passes."

- **61321382:** "119 code lines" equals 89 added + 30 removed against main, leaving out `docs/`. The override log held four rows for this branch at that commit. The two skill edits are a path, counts and one name.
- **60b48d72:** the rubric header records run counts "1, 3", and four critic reports are committed. It shows no red.
- **f351b14c and 68b55621:** the saved output shows one finding on 61321382. On 60b48d72 it shows one finding about the pre-mortem plus two rows about saved critic reports.
- None of the four touches a file the hook gates, so no trailer is owed.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md:1-2`, `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-mod-check-gate-code/drift.log`, `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-mod-check-gate-code/drift2.log`

---

## Claim 28: Commit-message statements about the review process

**Location:** commits 61321382 ("review pass 1 found no red. No self-eval run"), f351b14c ("one finding from the fix-drift check on 61321382"), 60b48d72 ("found no red"), 68b55621 ("its other two rows question references in saved critic reports")
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the committed rubric is consistent with them; does not establish the fix-drift checks' raw output, which is not in the repository.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the description of that check's output only; the commit's own change (one sentence in the pre-mortem) matches its subject." · r3: "Covers the messages against their diffs, the rubric, the override log and the loop's saved fix-drift output; does not re-judge the reviews."

The rubric agrees where it speaks: "0 red" and "No red items", and "The fix-drift check on pass 1's fixes found one unclear sentence in the setup guide, fixed in f351b14c" (`docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md:99`). Nothing in the repository records the second fix-drift check's three rows. Verifying it needs that check's saved output.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md:99`

---

## Escalations

None. All three replicates wrote that nothing needs escalating.

## Verdict stability

- Clusters: 28; surfaced by two or more replicates: 28; all reporting replicates agree: 25 (89%)
- Disagreements:
- Claim 8: r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
- Claim 22: r1=Unverifiable · r2=Verified (compound) · r3=Unverifiable
- Claim 28: r1=Unverifiable · r2=Unverifiable · r3=Verified (compound)
