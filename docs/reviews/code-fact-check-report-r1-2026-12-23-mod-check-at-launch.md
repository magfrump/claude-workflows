Commit: 14a8b906

# Code Fact-Check Report

**Repository:** claude-workflows, worktree /workspace/.worktrees/wt-2026-12-23-mod-check-at-launch
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`, the branch's three commit messages, and untouched sentences the change could make stale
**Checked:** 2026-12-23
**Total claims checked:** 38
**Summary:** 28 verified, 4 mostly accurate, 1 stale, 0 incorrect, 5 unverifiable

Nothing is Incorrect. One comment is stale (Claim 25) and worth a one-line fix. The five Unverifiable claims need Docker, or the full launcher bats file that the brief excluded. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and there is nothing to add to it.

## Execution log

Logs are under `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch/fcr1/` (`$S`). The worktree is `$W`; it was clean after every run. Claims cite these rows for command, working directory, exit code and time.

| ID | Command | cwd | Exit | UTC | Log |
|---|---|---|---|---|---|
| E1 | `bats -f 'mod check' test/cc-isolated-functions.bats` | $W | 0 (11 of 11) | 17:30:01 | `$S/bats-mod.log` |
| E2 | `bats -f 'receipt\|verified live\|probe_boundary\|Project settings: OFF\|starts claude narrowed\|firewall' test/cc-isolated-functions.bats` | $W | 0 (9 of 9) | about 17:30 | `$S/bats-rel.log` |
| E3 | the E1 command, HEAD's tests with `cc-isolated.sh` from a364e5dd | `$S/tree-a364e5dd` | 1 | about 17:30 | `$S/bats-old-a364e5dd.log` |
| E4 | the same with `cc-isolated.sh` from main | `$S/tree-main` | 1 | about 17:30 | `$S/bats-old-main.log` |
| E5 | `scripts/hermeticity-lint --root .`; `scripts/confine-tests.sh --probe` | $W | 0; 3 | about 17:30:55 | `$S/lint.log` |
| E6 | `CC_MOD_CHECK_TIMEOUT=3 scripts/cc-mod-check.sh`, stub `claude` that ignores TERM | $W | 4, after 8 s | 17:31:30 | `$S/timing.log` |
| E7 | `scripts/cc-mod-check.sh` with `CC_MOD_CHECK_TIMEOUT=bad`; then with the real `claude` 2.1.357 and no managed file | $W | 2; 3 | 17:30:55 | `$S/script.log` |
| E8 | `bats -f 'mod check\|probe_boundary passes' …` on five mutated copies | `$S/mut-*` | see claims | 17:31:38 | `$S/mut.log` |
| E9 | `bats -f 'mod check' …` with the script's status leaked through both functions | `$S/mut-leakstatus` | tests 3-6, 8, 9 fail | 17:36:11 | `$S/mut-leak.log` |
| E10 | `bats -f 'zz show' …`: prints the launcher's whole output for a passing `--probe-only` and an exit-3 launch | `$S/tree-show` | 0 | about 17:32:59 | `$S/show.log` |
| E11 | `bats --jobs 8` on cc-first-open, cc-host-tool-sources, cc-push, cc-verify, hooks/live-verify-gate, scripts/cc-mod-check | $W | 0 each (27, 9, 48, 15, 45, 21 ok) | 17:33 to 17:35 | `$S/o-*.log` |

---

## Claim 1: "recreate WS's container from the blessed config, run the boundary self-probe and the mod check, record it verified live on a pass"

**Location:** `devcontainer-config/cc-isolated.sh:17-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of steps on `--probe-only` with a stubbed CLI; does not establish what a real container does.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-isolated.sh:1012-1015
devcontainer up --remove-existing-container "${dc[@]}"
probe_boundary "$ws"
finish_probe "$ws" "${dc[@]}"
exit 0
```
(excerpt ends :1015; enclosing `main` continues to :1070, read)

**Evidence:** `devcontainer-config/cc-isolated.sh:1009-1016`, E1, E10

---

## Claim 2: the receipt "is written ONLY by a passing self-probe and mod check on a container whose image bakes the hash of the manifest being blessed"; also "Verified live: yes (this exact config has passed a live self-probe and mod check before)"

**Location:** `devcontainer-config/cc-isolated.sh:73-76` (same claim at :112, :119, :333)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every writer of the receipt in the launcher, and receipts left by the older launcher; does not establish that a hand-edited receipt would be noticed.
**Legibility-target:** for-orchestrator-synthesis

`record_verified_live` has one caller, after the check: `probe_mods "$@" || return 1` then `if ! record_verified_live; then` (`cc-isolated.sh:768-769`). A receipt from before this change cannot satisfy the "yes" line, because the launcher is itself hashed: `echo "cc-isolated.sh"` (`cc-isolated.sh:154`, in `enforcement_files`). Installing this version therefore changes the config hash. Moving the write ahead of the check makes seven refusal tests fail, plus the unwritable-receipt test (E8, `receiptfirst`).

**Evidence:** `devcontainer-config/cc-isolated.sh:120-133`, `:146-169`, `:767-775`, E1, E8

---

## Claim 3: "Called by finish_probe once probe_boundary and probe_mods have passed. … It writes the hash that was probed: a re-bless during the run may have changed the manifest."

**Location:** `devcontainer-config/cc-isolated.sh:127-130`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which hash is written and who calls the function; "the blessed one" is the hash read at the start of the run, not at the time of writing.
**Legibility-target:** for-orchestrator-synthesis

The function writes `printf '%s\n' "$CC_CONFIG_HASH" > "$(verified_path)"` (`:132`). `main` sets that value once, `CC_CONFIG_HASH="$(blessed_hash)"` (`:957`), and `probe_boundary` compares the container against it: `if [ -z "$want_hash" ] || [ "$have_hash" != "$want_hash" ]` (`:715`). The re-bless test passes at HEAD and fails on the a364e5dd launcher.

**Evidence:** `devcontainer-config/cc-isolated.sh:131-133`, `:713-721`, `:957`, E1, E3

---

## Claim 4: "Not part of probe_boundary, whose failure makes main re-run init-firewall.sh. … Judged by exit status, never by text."; "finish_probe follows it"; "After a passing probe_boundary, on a launch and on --probe-only."

**Location:** `devcontainer-config/cc-isolated.sh:742-744` (also :614, :766)
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both call sites and the branch on status; `main` re-runs the firewall script on the launch path only, not on `--probe-only`.
**Legibility-target:** for-orchestrator-synthesis

The re-run sits inside `if ! probe_boundary "$ws"; then` (`:1031`). `finish_probe "$ws" "${dc[@]}"` comes after that block (`:1050`) and on the probe path (`:1014`). The status is taken with `|| rc=$?` (`:749`). A passing line with exit 1 is refused (E1, test 7), and no refusal test logs an `init-firewall` call.

**Evidence:** `devcontainer-config/cc-isolated.sh:742-775`, `:1009-1050`, E1

---

## Claim 5: "this can take about 65 seconds, or your CC_MOD_CHECK_TIMEOUT"

**Location:** `devcontainer-config/cc-isolated.sh:748`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's own upper limit; does not cover time added by `devcontainer exec`. With a custom limit the true maximum is that limit plus 5 seconds, and the variable counts only if set inside the container (Claim 22), not in the host shell.
**Legibility-target:** for-orchestrator-synthesis

`LIMIT=${CC_MOD_CHECK_TIMEOUT:-60}` (`scripts/cc-mod-check.sh:45`), and each call runs under `timeout --foreground -k 5 "$left"` (`:94`) with one shared deadline. A limit of 3 against a stub that ignores TERM ended after 8 seconds.

**Evidence:** `scripts/cc-mod-check.sh:45`, `:89-102`, E6

---

## Claim 6: each refusal prints `PROBE FAIL (mods)`, the reason, "cc-mod-check.sh exit N" and "Mod check FAILED — not starting Claude Code."; only exit 3 is called "a mod loaded"; the launcher exits 1

**Location:** `devcontainer-config/cc-isolated.sh:751-763`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers statuses 1, 3, 4, 126 and 127 from a stub; status 2 was only read, and takes the default "could not tell" wording.
**Legibility-target:** for-orchestrator-synthesis

`3) why="a mod loaded" ;;` is the only arm with that wording (`:752`), and the function ends `return 1` (`:763`). Returning the script's own status through both functions makes six tests fail (E9). The rebuild command and the auto-update edit are printed unconditionally (`:756-761`).

**Evidence:** `devcontainer-config/cc-isolated.sh:745-764`, E1, E9, E10

---

## Claim 7a: "First do what a 'way forward' line above says."

**Location:** `devcontainer-config/cc-isolated.sh:756`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which statuses print such a line; does not judge the advice.
**Legibility-target:** for-author

The script prints a "way forward" line on exits 3 and 4 only (`scripts/cc-mod-check.sh:51`, `:142`, `:150`). On exit 2 it prints a usage line, and on 1, 126, 127 or any other status there is no script line, so the sentence points at nothing (E7 shows exit 2 without one). For 126 and 127 the headline carries its own first step.

There is also a small conflict. For `admitted, did not run`, the script's line is `way forward: run it once more; if it fails again, see $GUIDE` (`:51`). The guide says to launch again "unless the line says `admitted, did not run`" (`guides/devcontainer-setup.md:417`).

Precise version: "If a 'way forward' line is shown above, do that first."

**Evidence:** `scripts/cc-mod-check.sh:35`, `:49-53`, `:139-155`, `guides/devcontainer-setup.md:417`, E6, E7

---

## Claim 7b: "recreate the container (this ends any session running in it), which goes back to the image's own Claude Code"

**Location:** `devcontainer-config/cc-isolated.sh:756-757`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the config implies; does not establish the effect on a real container.
**Legibility-target:** for-orchestrator-synthesis

Execution is required and there is no Docker here. The static evidence agrees. Claude Code is installed in the image's npm prefix, `ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global` (`devcontainer-config/Dockerfile:382`). The only volumes are `/commandhistory` and `/home/node/.claude` (`devcontainer.json:77-80`), so an update in that prefix would be lost on a recreate. Already acknowledged as rubric C8.

**Evidence:** `devcontainer-config/Dockerfile:382`, `:419`, `devcontainer-config/devcontainer.json:77-80`

---

## Claim 8a: "in the claude-workflows repo add "DISABLE_AUTOUPDATER": "1" to containerEnv in devcontainer-config/devcontainer.json, commit, and run devcontainer-config/install.sh"

**Location:** `devcontainer-config/cc-isolated.sh:759-761`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the key, the file, the need to commit and the guide section exist; does not establish that the setting stops updates (8b).
**Legibility-target:** for-orchestrator-synthesis

`"containerEnv": {` exists (`devcontainer.json:82`). The commit step is needed, because install.sh stages committed content: "Both targets install COMMITTED content (HEAD, via git archive)" (`install.sh:57`), carried out by `extract_commit "$STAGED_COMMIT" "$stage" "${dc_paths[@]}"` (`:513`). `devcontainer.json` is hashed (`cc-isolated.sh:149`), so the next launch recreates the container.

**Evidence:** `devcontainer-config/devcontainer.json:82`, `devcontainer-config/install.sh:57`, `:513`, `guides/devcontainer-setup.md:399`

---

## Claim 8b: that edit will "stop the updates"

**Location:** `devcontainer-config/cc-isolated.sh:759`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the repo uses the variable for this purpose; does not establish its effect in a container session.
**Legibility-target:** for-orchestrator-synthesis

It needs a live container session with an update available. The check script passes the same variable, `DISABLE_AUTOUPDATER=1` (`scripts/cc-mod-check.sh:93`). Rubric C8 already lists this.

**Evidence:** `scripts/cc-mod-check.sh:93`, `guides/devcontainer-setup.md:427`

---

## Claim 9: 126 or 127 means "the check script is missing or cannot run"; guides: "The image lacks the script. Run install.sh, then launch again."

**Location:** `devcontainer-config/cc-isolated.sh:753` (also `guides/devcontainer-setup.md:412`, `guides/cc-isolated-usage.md:1204`)
**Type:** Error-handling
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the launcher's mapping of the two statuses; does not establish that the real devcontainer CLI passes them on for a missing or non-executable file.
**Legibility-target:** for-orchestrator-synthesis

It needs a real CLI and container. The launcher's side is right: `126|127) why="the check script is missing or cannot run: …"` (`:753`), tested with a stub. The script never exits 126 or 127 itself; it turns those from `claude` into exit 4 (`scripts/cc-mod-check.sh:98`). If the CLI returned something else, the launch would still be refused, with the "could not tell" wording. Rubric C8.

**Evidence:** `devcontainer-config/cc-isolated.sh:751-755`, `scripts/cc-mod-check.sh:96-99`, `devcontainer-config/Dockerfile:536`

---

## Claim 10: "ERROR: could not write … — not starting Claude Code. Make it writable, then rerun."

**Location:** `devcontainer-config/cc-isolated.sh:770`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a receipt path that is a directory; does not cover a full disk or a write that fails partway.
**Legibility-target:** for-orchestrator-synthesis

The failure is seen by `if ! record_verified_live; then`, which prints the line and returns 1 (`:769-772`). Test 11 checks the message, exit 1, no "Recorded config" line and no `claude` call.

**Evidence:** `devcontainer-config/cc-isolated.sh:767-775`, `test/cc-isolated-functions.bats:3575`, E1

---

## Claim 11: "Boundary self-probe and mod check passed (… · config H · firewall complete · mods refused)." and "Recorded config H as verified live in PATH."

**Location:** `devcontainer-config/cc-isolated.sh:773-774`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each named item has a passing check behind it and that the write came first; "mods refused" means the four planted mods, logged out.
**Legibility-target:** for-orchestrator-synthesis

The seven boundary items match the seven checks in `probe_boundary` (paraphrased — no quote available because the checks span `:628-734`). Both lines come after the successful write at `:769`.

**Evidence:** `devcontainer-config/cc-isolated.sh:615-740`, `:767-775`, E1, E10

---

## Claim 12: "the self-probe must pass (including the node-run firewall probes and the mod check) before anything starts. A pass records the hash in …"

**Location:** `devcontainer-config/cc-isolated.sh:1001-1005`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of check, receipt and session; the NOTE counts the mod check as part of "the self-probe", where other lines name the two separately.
**Legibility-target:** for-orchestrator-synthesis

`finish_probe "$ws" "${dc[@]}"` (`:1050`) precedes `devcontainer exec "${dc[@]}" claude …` (`:1058`), and `set -e` (`:83`) ends the run if it returns 1.

**Evidence:** `devcontainer-config/cc-isolated.sh:1000-1058`, E1, E10

---

## Claim 13: "Run the boundary self-probe, then the mod check … Passing both writes the hash to `verified-live.sha256` next to the manifest."

**Location:** `guides/cc-isolated-usage.md:91-92` (and the table row at :29)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers order, file name and place; steps 1 to 5 and 7 are unchanged and were not checked again.
**Legibility-target:** for-orchestrator-synthesis

`echo "$(config_dir)/verified-live.sha256"` and `echo "$(config_dir)/manifest.sha256"` share a directory (`cc-isolated.sh:94`, `:98`). For the order see Claims 1 and 4.

**Evidence:** `devcontainer-config/cc-isolated.sh:93-99`, `:1031-1050`, E1

---

## Claim 14: "Every launch refuses to `exec claude` unless all of these pass"; "Mods refused — the mod check, run last: … even if it has updated itself since the image was built"

**Location:** `guides/cc-isolated-usage.md:1032`, `:1056-1058`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers launches through `cc-isolated`; does not cover a session started with `devcontainer exec` directly, logged-in feature flags, or an update after the check.
**Legibility-target:** for-orchestrator-synthesis

`finish_probe` on the launch path is unconditional (`cc-isolated.sh:1050`), and an existing receipt does not skip it. The script runs the `claude` on `PATH` at that moment (`scripts/cc-mod-check.sh:93-94`).

**Evidence:** `devcontainer-config/cc-isolated.sh:1031-1058`, `scripts/cc-mod-check.sh:89-108`, E1

---

## Claim 15: "Only a passing self-probe and mod check on a container whose baked hash *is* the blessed hash write [the receipt]. The receipt does not cover a Claude Code that updates itself later; the check at each launch does."

**Location:** `guides/cc-isolated-usage.md:1061-1064`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claims 2 and 14; an earlier receipt stays after a later refusal (rubric C6, accepted).
**Legibility-target:** for-orchestrator-synthesis

The receipt holds only a config hash (`cc-isolated.sh:132`), no Claude Code version.

**Evidence:** `devcontainer-config/cc-isolated.sh:131-133`, `:767-775`, E1

---

## Claim 16: "The Claude Code in the container let a planted mod in (exit 3), the check could not tell (other exits), or the image lacks the check script (126 or 127…). The message prints the script's own lines, the rebuild command, and the edit…"

**Location:** `guides/cc-isolated-usage.md:1204`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit-to-meaning map and the message's contents; what the real CLI returns for 126 and 127 is Claim 9.
**Legibility-target:** for-author

The message contents are right (E10). "Let a planted mod in" also fits one kind of exit 4: `admitted) odd+=" $m(admitted, did not run)"` (`scripts/cc-mod-check.sh:131`). The other guide says of that case "Claude Code let the mod in" (`guides/devcontainer-setup.md:409`). Precise version: "a planted mod loaded (exit 3)". The row links to the full table, so the effect is small.

**Evidence:** `scripts/cc-mod-check.sh:122-146`, `guides/devcontainer-setup.md:409`, E1, E10

---

## Claim 17: "boundary self-probe → mod check → `devcontainer exec claude`"; "The launcher checks these things at every start and refuses to exec `claude` if any fail"; "Mods refused: run last"

**Location:** `guides/devcontainer-setup.md:57`, `:225`, `:252`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers order and refusal; the eight bullets match the seven boundary checks plus the mod check.
**Legibility-target:** for-orchestrator-synthesis

Same code as Claims 4 and 14: `probe_boundary` at `:1031`, `finish_probe` at `:1050`, `claude` at `:1058` of `cc-isolated.sh`. Test 1 checks that the check comes before the session.

**Evidence:** `devcontainer-config/cc-isolated.sh:1031-1058`, `test/cc-isolated-functions.bats:3510`, E1

---

## Claim 18: "The launcher runs the second check again before each session"; not covered: "a logged-in session … and a Claude Code that updates itself during a session, until the next launch"

**Location:** `guides/devcontainer-setup.md:210-214`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which of the build's two checks is repeated and that it is logged out; does not test a logged-in session.
**Legibility-target:** for-orchestrator-synthesis

The build's second check has no argument, `RUN /opt/claude-workflows/scripts/cc-mod-check.sh` (`Dockerfile:570`), and so does the launcher's (`cc-isolated.sh:749`). The script starts `claude` under `env -i` with a temp `HOME` and `CLAUDE_CONFIG_DIR` (`scripts/cc-mod-check.sh:93`), so no login reaches it.

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/cc-isolated.sh:749`, `scripts/cc-mod-check.sh:93-94`, E1

---

## Claim 19: the receipt is written "only when the self-probe and the mod check pass on a container that carries that hash and whose `init-firewall.sh` reached its completion marker"; layer table: "booted with the firewall complete and refused planted mods … (each launch checks that again)"

**Location:** `guides/devcontainer-setup.md:279-281`, `:312`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three conditions before the write; not the firewall's real behaviour.
**Legibility-target:** for-orchestrator-synthesis

The marker test is `test -f /run/cc-firewall/complete` (`cc-isolated.sh:728`), the hash test is at `:715`, and any failure returns 1 (`:736-739`) before `finish_probe`. E2 passes the cases for a wrong hash and a missing marker.

**Evidence:** `devcontainer-config/cc-isolated.sh:709-740`, `:767-775`, E1, E2

---

## Claim 20: "The launcher makes the plain run, shows the status in its `PROBE FAIL (mods)` line, and itself exits 1", and the exit table's rows for 2, 3 and 4

**Location:** `guides/devcontainer-setup.md:401-411`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row against the script and the launcher; does not diagnose why a real version would give each status.
**Legibility-target:** for-orchestrator-synthesis

Row 2 matches `usage()` (`scripts/cc-mod-check.sh:35`) and its callers at `:38-46`; a bad `CC_MOD_CHECK_TIMEOUT` gives exit 2 (E7). Row 3 matches `LOADED planted mods` (`:141`) and the `--control` text `refused planted mods` (`:149`). Row 4 matches `unsure()` (`:49-53`) and its callers. The repo's 21 tests of the script pass (E11).

**Evidence:** `scripts/cc-mod-check.sh:35-53`, `:89-155`, `devcontainer-config/cc-isolated.sh:749-763`, E1, E7, E11

---

## Claim 21: "any other, from the launcher | whatever `devcontainer exec` printed | The check did not finish. Launch again."

**Location:** `guides/devcontainer-setup.md:413`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the script itself exits only 0, 2, 3 or 4 and that the launcher prints the captured output; does not establish which statuses the real CLI returns, or that a relaunch helps.
**Legibility-target:** for-orchestrator-synthesis

The script's header says "1 not used" (`scripts/cc-mod-check.sh:16`), and its exits are at `:35`, `:42`, `:52`, `:143`, `:151` and the final `say` lines. The launcher prints `"$out"` through `scan_vis` (`cc-isolated.sh:755`). "From the launcher" is right for both paths.

**Evidence:** `scripts/cc-mod-check.sh:15-19`, `devcontainer-config/cc-isolated.sh:749-755`, E1 (status 1)

---

## Claim 22: set `CC_MOD_CHECK_TIMEOUT` "in front of the script on both `RUN` lines, and in `containerEnv` … for the check at launch"

**Location:** `guides/devcontainer-setup.md:417-420`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the script reads the variable from its environment; does not establish that `containerEnv` reaches it through `devcontainer exec`.
**Legibility-target:** for-orchestrator-synthesis

It needs a real container. The script reads the variable before it cleans the environment for `claude` (`:45` and `:93`). `probe_boundary` already relies on a `containerEnv` value being visible to `devcontainer exec`: `[ "${CC_PROJECT_ID:-}" = "$1" ]` (`cc-isolated.sh:674`). That a value on a `RUN` line does not persist is ordinary Dockerfile behaviour. Rubric C8.

**Evidence:** `scripts/cc-mod-check.sh:45`, `:93`, `devcontainer-config/cc-isolated.sh:672-680`, `devcontainer-config/devcontainer.json:82-87`

---

## Claim 23: the new links and "see the next section" pointers resolve

**Location:** `guides/devcontainer-setup.md:219`, `:252`, `:394`; `guides/cc-isolated-usage.md:1058`, `:1204`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the anchors this branch adds or relies on; not other links in the guides.
**Legibility-target:** for-orchestrator-synthesis

`## Mods do not load` (`devcontainer-setup.md:196`) and `### When the mod check fails` (`:399`) exist and give the anchors used. The latter directly follows the "Reading a failure" list.

**Evidence:** `guides/devcontainer-setup.md:196`, `:399`

---

## Claim 24: "The devcontainer CLI is stubbed here, so no test can ever reach a real container or the network. What a real container does is checked by hand per guides/devcontainer-setup.md."

**Location:** `test/cc-isolated-functions.bats:7-8`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the stub in `setup()` and the repo's hermeticity lint; the lint is triage, and confinement could not be run here (E5, exit 3), so "can ever" is not proven.
**Legibility-target:** for-orchestrator-synthesis

`setup()` writes `printf '#!/usr/bin/env bash\nexit 0\n' > "$TEST_TMPDIR/bin/devcontainer"` (`:60`; excerpt ends inside `setup()`, whose remaining lines I did not read). The lint exits 0. The guide's manual steps are at `guides/devcontainer-setup.md:361-365`.

**Evidence:** `test/cc-isolated-functions.bats:21-60`, `guides/devcontainer-setup.md:361-365`, E5

---

## Claim 25: "only a passing self-probe against a container carrying THAT hash writes the receipt"

**Location:** `test/cc-isolated-functions.bats:1345-1346`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this section comment only; the tests below it are up to date.
**Legibility-target:** for-author

True before this branch. Now a passing self-probe alone writes nothing. The branch's own test in the same section asserts that after `probe_boundary` passes: `[ ! -f "$(verified_path)" ]` (in "probe_boundary passes when the container carries the blessed hash, and leaves the receipt to finish_probe"). The branch updated the same sentence in the launcher (`cc-isolated.sh:75`) and both guides, but not here. Fix: "only a passing self-probe and mod check on a container carrying THAT hash".

**Evidence:** `test/cc-isolated-functions.bats:1341-1346`, `devcontainer-config/cc-isolated.sh:767-775`, E2

---

## Claim 26: the stub and helper comments: "any other path to it, or an argument, is 'not found'"; "Once, by its full path, with no argument and no user switch"; "Status 1: the check's own 3 and 4 mean something else here"; "it would replace the $output that the caller still reads"

**Location:** `test/cc-isolated-functions.bats:1352-1366`, `:3465-3508`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment by mutation or reading; does not claim the stub acts like the real CLI in other ways.
**Legibility-target:** for-orchestrator-synthesis

A wrong path and an added `--control` each make ten of the twelve selected tests fail (E8, `wrongpath`, `addarg`). A leaked status makes six fail (E9). The user-switch check is the anchored pattern in `assert_mods_passed`, which allows only the three known option pairs before the path. The launcher's 3 and 4 are exit-scan codes (`cc-isolated.sh:46-48`).

**Evidence:** `test/cc-isolated-functions.bats:1354-1385`, `:3468-3508`, E8, E9

---

## Claim 27: the eleven "mod check" test names describe their bodies; one is "--probe-only whose image lacks the script, or cannot run it, refuses"

**Location:** `test/cc-isolated-functions.bats:3510-3582`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names against bodies for the eleven new tests and the renamed `probe_boundary` test.
**Legibility-target:** for-author

Ten names and the renamed test match. The test at `:3556` names two cases and runs one: `mod_run probe 126 "permission denied"`. Status 127 is tested on a launch only (`:3551`). The code path is shared (`126|127)`, `cc-isolated.sh:753`), so no behaviour goes untested. Precise name: "--probe-only whose image cannot run the script refuses".

**Evidence:** `test/cc-isolated-functions.bats:3551-3559`, `devcontainer-config/cc-isolated.sh:753`, E1

---

## Claim 28: the two newest tests fail on the old code

**Location:** `test/cc-isolated-functions.bats:3561`, `:3575`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's tests against the launcher from a364e5dd and from main. Tests 1 to 9 also fail on a364e5dd, on assertions about later wording; that says nothing about their behaviour checks.
**Legibility-target:** for-orchestrator-synthesis

On a364e5dd both fail for the intended reason. The re-bless test fails at `[ "$(cat "$(verified_path)")" = "$CC_CONFIG_HASH" ]` (line 3570), and the unwritable-receipt test fails at the `ERROR: could not write` match (line 3579). On main they fail earlier, on the exit status (lines 3569 and 3578).

**Evidence:** `test/cc-isolated-functions.bats:3561-3582`, E3, E4

---

## Claim 29: "What exists", "Plan", the bypass families and the failure modes, with their "(tested)" marks

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:8-31`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the statements about this code and each "(tested)" mark; the shared `PATH` is marked "inferred" there and stays so.
**Legibility-target:** for-orchestrator-synthesis

Each marked case has a test that fails when the behaviour is broken: missing or not executable (E1, tests 8 and 9), wrong path or added argument (E8), a passing line with a failing status (E1, test 7), receipt written before the check (E8, `receiptfirst`), leaked 3 or 4 (E9), firewall re-run (`grep -E 'init-firewall| claude( |$)'` in `assert_mods_refused`). The four load paths match `for m in flag user project cache` (`scripts/cc-mod-check.sh:123`). `scan_vis` is `LC_ALL=C tr -c '[:print:]\n' '?'` (`cc-exit-scan.sh:1131`), so newlines pass, as the doc's use assumes.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1130-1132`, `scripts/cc-mod-check.sh:71-83`, `:123`, E1, E8, E9

---

## Claim 30: "Choices", including the old behaviour of a failed receipt write and "grows by about 35 lines … three are the printed edit"

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:33-42`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the factual parts of the six entries, not the reasoning.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat main...HEAD` gives 49 added and 14 removed for `cc-isolated.sh`, a net 35. The printed edit is three lines (`:759-761`). Before this branch, `record_verified_live` was called bare inside `probe_boundary`, itself called as `if ! probe_boundary "$ws"; then`, where bash turns `set -e` off, so a failed write went on to "Recorded". That holds for the first launch probe; the re-probe after a firewall re-run and `--probe-only` were plain calls.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-775`, main's `probe_boundary` ending in the diff, E1

---

## Claim 31: "Invariants": `probe_boundary` alone decides the firewall re-run; Claude's own status and the exit scan's 3 and 4 are unchanged; `latest` stands

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:44-48`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff and the refusal tests; the exit scan was not run again.
**Legibility-target:** for-orchestrator-synthesis

The diff adds one line to the launch path, `finish_probe "$ws" "${dc[@]}"` (`:1050`), and nothing after it. `devcontainer.json` is not in the diff and still says `"CLAUDE_CODE_VERSION": "latest"` (`:29`).

**Evidence:** `devcontainer-config/cc-isolated.sh:1031-1069`, `devcontainer-config/devcontainer.json:29`, E1

---

## Claim 32a: "Checks run": the script's tests and "the five other files that read the launcher: all pass"; the lint passes; `confine-tests.sh --probe` exits 3 with the quoted line

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:63-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers those six files and two commands at HEAD, run with `bats` and not `scripts/run-tests.sh`.
**Legibility-target:** for-orchestrator-synthesis

Five other bats files read the real launcher: cc-first-open, cc-host-tool-sources, cc-push, cc-verify and hooks/live-verify-gate. All pass (E11). The lint exits 0 and the confinement line matches word for word (E5).

**Evidence:** `test/cc-first-open.bats:22`, `test/cc-host-tool-sources.bats:57`, `test/cc-push.bats:616`, `test/cc-verify.bats:244`, `test/hooks/live-verify-gate.bats:154`, E5, E11

---

## Claim 32b: "Checks run": the launcher's own test file passes in full

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:63`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers 19 of the file's tests; the rest were not run.
**Legibility-target:** for-orchestrator-synthesis

The brief for this pass excluded the full file. The 11 mod-check tests and 8 more on receipts, the probe and the firewall pass. The full run belongs to the final test gate.

**Evidence:** `test/cc-isolated-functions.bats:1`, E1, E2

---

## Claim 33: the expected host output, "near the end, in this order"

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:80-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text and order of the launcher's four lines and exit 0 with a stubbed CLI; the script's line is the stub's copy of `scripts/cc-mod-check.sh:146`, and only the host run shows it for real.
**Legibility-target:** for-orchestrator-synthesis

E10 printed the same four lines in the same order with exit 0. The "…" in the third line stands for the items left out. A refusal gives `PROBE FAIL (mods)` and exit 1, as the doc says.

**Evidence:** `devcontainer-config/cc-isolated.sh:748-774`, `scripts/cc-mod-check.sh:146`, E10

---

## Claim 34: the three commit messages

**Location:** commits a364e5dd, c0831b45, 14a8b906
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement about code and size; "Confidence" lines were not judged.
**Legibility-target:** for-orchestrator-synthesis

- a364e5dd: "grows by about 30 lines" is 40 added, 10 removed. Its behaviour claims match its diff.
- c0831b45: all five fixes are in the code (Claims 3, 6, 7a, 10, 11, 20). "Size: 256 code lines" is the sum of added and removed lines outside `docs/`, guides and tests included.
- 14a8b906: also 256, since it only rewords two table rows from "at launch only" to "from the launcher". The old wording was wrong, as it says.
- Both commits that change the launcher carry `Live-verified: no` with a reason.

**Evidence:** `git log main..HEAD`; `git diff --numstat main...<commit> -- . ':!docs'` for each commit; Claims 3, 6, 10, 11

---

## Claim 35: "a passing probe records this hash as 'verified live'"; cc-verify's "6. --probe-only: build, boot and self-probe the staged config"

**Location:** `devcontainer-config/Dockerfile:496-499`, `devcontainer-config/cc-verify.sh:322`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the untouched sentences outside the diff that describe the probe or the receipt; `scripts/cc-mod-check.sh`'s "WHERE THIS RUNS" header is already deferred as rubric A3 and not filed again.
**Legibility-target:** for-orchestrator-synthesis

Neither misleads: both describe a `--probe-only` run, which now also includes the mod check (`cc-isolated.sh:1012-1014`). The precise version adds "and the mod check". The Dockerfile is out of this unit's scope by its brief, and `cc-verify.sh` is not on the brief's Paths line. cc-verify's logic is unaffected: it reads the receipt file and the exit status, not the reworded "passed" line (`cc-verify.sh:323-325`). `install.sh:631-634` and `hooks/live-verify-gate.sh:11` still read correctly.

**Evidence:** `devcontainer-config/Dockerfile:495-500`, `devcontainer-config/cc-verify.sh:322-327`, `devcontainer-config/install.sh:625-634`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 25** (`test/cc-isolated-functions.bats:1345-1346`): the section comment says a passing self-probe alone writes the receipt; it now needs the mod check too.

### Mostly Accurate
- **Claim 7a** (`devcontainer-config/cc-isolated.sh:756`): "a 'way forward' line above" exists only for exits 3 and 4. For `admitted, did not run` that line says to run it again, where the guide says not to.
- **Claim 16** (`guides/cc-isolated-usage.md:1204`): "let a planted mod in (exit 3)" should be "a planted mod loaded (exit 3)", since one kind of exit 4 also let a mod in.
- **Claim 27** (`test/cc-isolated-functions.bats:3556`): the name says "lacks the script, or cannot run it"; the body tests only 126.
- **Claim 35** (`devcontainer-config/Dockerfile:496-499`, `devcontainer-config/cc-verify.sh:322`): both leave out the mod check; neither file is on this unit's Paths line.

### Unverifiable
- **Claim 7b** (`devcontainer-config/cc-isolated.sh:756-757`): needs a real container recreate.
- **Claim 8b** (`devcontainer-config/cc-isolated.sh:759`): needs a live session with an update available.
- **Claim 9** (`devcontainer-config/cc-isolated.sh:753`): needs the real CLI's status for a missing or non-executable script.
- **Claim 22** (`guides/devcontainer-setup.md:417-420`): needs a real container to show `containerEnv` reaching the script.
- **Claim 32b** (`docs/working/research-2026-12-23-mod-check-at-launch.md:63`): needs the full launcher bats file, excluded from this pass.

The first four are the ones rubric C8 already acknowledges.

## Goal-Alignment Note

- **Does the code do what the PR says?** With a stubbed CLI, yes. Every launch and `--probe-only` runs the check after the boundary probe. Any non-zero status tested refuses with exit 1, writes no receipt, starts no session, does not re-run the firewall script, and prints the rebuild command and the auto-update edit.
- **Against the constraints:** the launcher calls the root-owned image copy (H1), and a refusal is loud and names a way forward (H2). The live behaviour still rests on the owed host run.
- **Outside the claims checked:** I also ran `test/install-host.bats` with `--jobs 8`. T93, T94 and T101 failed once in the worktree, then passed when run alone there. T93 and T94 also fail in a full run on a copy of main, so I read this as load or timing flakiness, not this branch. If the final gate runs that file in parallel, expect it. Logs: `$S/o-install-host.log`, `$S/install-host-rerun.log`.
- **Left behind:** scratch copies and logs in `$S` only.
