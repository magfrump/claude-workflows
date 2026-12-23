Commit: 14a8b906

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-mod-check-at-launch (branch feat/mod-check-at-launch)
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`, the branch's three commit messages, and untouched sentences that the change could make stale
**Checked:** 2026-12-23
**Total claims checked:** 37 (34 numbers, three of them split)
**Summary:** 26 verified, 5 mostly accurate, 2 stale, 0 incorrect, 4 unverifiable

Nothing found blocks the merge. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and there is nothing to add to it.

**Execution logs** are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch/fcr2/`, called `$S` below. WT is the worktree. Times are 2026-12-23, -08:00. Every "launcher" run uses the test file's stub `devcontainer`; no real container was involved.

| Log | Command | cwd | Exit | Time |
|---|---|---|---|---|
| `$S/head.log` | `timeout 300 bats -f 'mod check\|receipt\|probe_boundary\|verified live' test/cc-isolated-functions.bats` | WT | 0 (16 of 16 ok) | 09:31:21 |
| `$S/old.log` | `timeout 300 bats -f 'mod check' test/cc-isolated-functions.bats`, HEAD's tests with a364e5dd's launcher | `$S/old` (copy) | 1 (0 of 11 ok) | 09:30:22 |
| `$S/main.log` | the same, with main's launcher | `$S/main` (copy) | 1 (0 of 11 ok) | 09:30:33 |
| `$S/demo-head.log` | `timeout 200 bats -f zzdemo test/cc-isolated-functions.bats` (four cases I added to the copy, which print full launcher output) | `$S/headc` (copy) | 0 | 09:31:42 |
| `$S/demo-main.log` | the same, with main's launcher | `$S/main` | 0 | 09:31:36 |
| `$S/script.log` | `CC_MOD_CHECK_TIMEOUT=1m timeout 20 scripts/cc-mod-check.sh`; then limit 2 with a stub `claude` that ignores TERM | WT | 2; 4 | 09:31:48 |
| `$S/slot.log` | `timeout 20 bash $S/slot.sh WT` (receipt functions, configs X, Y, X) | WT | 0 | 09:35:17 |
| `$S/checks.log` | `timeout 120 scripts/hermeticity-lint --root .`; `timeout 60 scripts/confine-tests.sh --probe` | WT | 0; 3 | 09:30:41 |
| `$S/modcheck.log` | `timeout 400 bats test/scripts/cc-mod-check.bats` | WT | 0 (21 ok) | 09:30:56 |
| `$S/t-*.log` | `timeout 80 bats --jobs 8 test/<file>.bats`, per file | WT | see claim 25a | 09:32:08 to 09:34:31 |

---

## Claim 1: "a container whose hash is not the currently blessed one is rebuilt, and a passing probe records this hash as "verified live""

**Location:** `devcontainer-config/Dockerfile:496-498`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what now writes the receipt; does not establish anything about the rest of the Dockerfile, which is out of the unit's scope.
**Legibility-target:** for-orchestrator-synthesis

This untouched sentence became less precise. The self-probe alone no longer records: `finish_probe` has `probe_mods "$@" || return 1` and then `if ! record_verified_live; then` (`devcontainer-config/cc-isolated.sh:768-769`; excerpt ends :769, function continues to :775, read). Precise version: "a passing self-probe and mod check record this hash".

**Evidence:** `devcontainer-config/Dockerfile:495-500`, `devcontainer-config/cc-isolated.sh:767-775`

---

## Claim 2: "run the boundary self-probe and the mod check, record it verified live on a pass" / "written ONLY by a passing self-probe and mod check on a container whose image bakes the hash"

**Location:** `devcontainer-config/cc-isolated.sh:18-19`, `:74-76`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both callers of `finish_probe` and the only write to the receipt; does not establish behavior with a real container, or that an earlier receipt goes away after a refusal (it stays, accepted as rubric C6).
**Legibility-target:** for-orchestrator-synthesis

The only writer is `printf '%s\n' "$CC_CONFIG_HASH" > "$(verified_path)"` (`:132`), called only at `:769`. On `--probe-only`, `:1012-1015` run `devcontainer up --remove-existing-container`, `probe_boundary "$ws"`, `finish_probe "$ws" "${dc[@]}"`, `exit 0`. `set -euo pipefail` (`:83`) ends the run if `probe_boundary` fails. The pass, loaded and cannot-tell cases on `--probe-only` pass.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `:131-133`, `:767-775`, `:1009-1016`, `$S/head.log`, `$S/demo-head.log`

---

## Claim 3: "0 iff the blessed config has passed a live self-probe and mod check."

**Location:** `devcontainer-config/cc-isolated.sh:119`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both directions of "iff" for the receipt functions; does not establish that a passing config still passes today.
**Legibility-target:** for-author

"Returns 0 only if it passed" holds. The reverse does not: the receipt holds one hash, and `>` at `:132` overwrites it. In the run, X passed, Y passed, and going back to X returned 1: `back to X, which passed earlier: 1`. Precise version: "0 iff the last config recorded as passed is the blessed one". The imprecision is older than this branch, which edited the line, and it errs on the safe side: the check says NO and probes again.

**Evidence:** `devcontainer-config/cc-isolated.sh:113-133`, `$S/slot.log`

---

## Claim 4: record_verified_live comment: "Called by finish_probe once probe_boundary and probe_mods have passed … It writes the hash that was probed: a re-bless during the run may have changed the manifest."

**Location:** `devcontainer-config/cc-isolated.sh:127-130`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the caller, the hash written and the re-bless case; does not establish that a container's baked hash is truthful, which rests on the image build.
**Legibility-target:** for-orchestrator-synthesis

The probe compares the same variable: `local want_hash="${CC_CONFIG_HASH:-}" have_hash` and `[ "$have_hash" != "$want_hash" ]` (`:713-715`; excerpt ends :715, `probe_boundary` continues to :740, read). `main` sets it once, at `:957`. The re-bless test passes at HEAD, and fails on a364e5dd at its receipt comparison (`test/cc-isolated-functions.bats:3570`).

**Evidence:** `devcontainer-config/cc-isolated.sh:709-740`, `:957-958`, `$S/head.log`, `$S/old.log`

---

## Claim 5: "Verified live:  yes (this exact config has passed a live self-probe and mod check before)"

**Location:** `devcontainer-config/cc-isolated.sh:333`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers receipts written by the old launcher as well as the new one; does not establish the opposite line's "Nothing has run this config" (`:335`, untouched, limited in the way claim 3 describes).
**Legibility-target:** for-orchestrator-synthesis

A receipt from before this change, which saw no mod check, cannot match: the launcher itself is hashed (`echo "cc-isolated.sh"`, `:154`), so installing this version changes the blessed hash that `is_verified_live` compares (`:122-124`).

**Evidence:** `devcontainer-config/cc-isolated.sh:105-125`, `:146-169`, `:330-339`

---

## Claim 6: "finish_probe follows it" / "Not part of probe_boundary, whose failure makes main re-run init-firewall.sh … Judged by exit status, never by text."

**Location:** `devcontainer-config/cc-isolated.sh:614`, `:742-744`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the call structure, the absence of a firewall re-run and the exit-status test; does not establish that Claude Code really updates itself in the container.
**Legibility-target:** for-orchestrator-synthesis

The re-run sits only under `if ! probe_boundary "$ws"; then` (`:1031`), and `finish_probe` comes after that block (`:1050`). The verdict is `if [ "$rc" -eq 0 ]` (`:750`), then `case "$rc" in` (`:751`). The case of exit 1 with a passing line refuses, and `assert_mods_refused` finds no `init-firewall` call.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-764`, `:1031-1050`, `$S/head.log`

---

## Claim 7: "this can take about 65 seconds, or your CC_MOD_CHECK_TIMEOUT"

**Location:** `devcontainer-config/cc-isolated.sh:748`
**Type:** Performance / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's own upper limit; does not establish the time `devcontainer exec` adds, or that the variable reaches the script (claim 21).
**Legibility-target:** for-author

The default half is right: `LIMIT=${CC_MOD_CHECK_TIMEOUT:-60}` plus `timeout --foreground -k 5 "$left"` gives 65. The second half leaves out the same 5 seconds: with a limit of 2 and a stalled `claude`, the script took 7.075 s. Precise version: "your CC_MOD_CHECK_TIMEOUT plus 5". Also, "your" means the value set in `containerEnv`: the launcher does not forward a value from the host shell (paraphrased — no quote available because the claim is about absent code; the variable appears in the launcher only in this message).

**Evidence:** `scripts/cc-mod-check.sh` (`LIMIT=`, `run()`), `devcontainer-config/cc-isolated.sh:748-749`, `$S/script.log`

---

## Claim 8a: refusal headline, and "First do what a 'way forward' line above says. If that does not clear it, recreate the container"

**Location:** `devcontainer-config/cc-isolated.sh:755-758`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wording and order for exits 1, 2, 3, 4, 126 and 127; does not establish that every refusal has such a line (exits 2, 126 and 127 print none, and the reader goes on to the recreate).
**Legibility-target:** for-orchestrator-synthesis

The script's exits 3 and 4 each print one: `say "way forward: do not use this Claude Code …"` and `say "way forward: run it once more; …"`. The launcher prints the output before its own advice: `'PROBE FAIL (mods): %s (cc-mod-check.sh exit %s)\n%s\n'` (`:755`). Only exit 3 maps to `why="a mod loaded"` (`:752`).

**Evidence:** `devcontainer-config/cc-isolated.sh:745-764`, `scripts/cc-mod-check.sh` (`unsure()`, plain-run branch), `$S/demo-head.log`, `$S/head.log`

---

## Claim 8b: "(this ends any session running in it), which goes back to the image's own Claude Code"

**Location:** `devcontainer-config/cc-isolated.sh:756-757`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the configuration; does not establish what a recreate does on a host.
**Legibility-target:** for-orchestrator-synthesis

Execution is required, and there is no Docker here. The configuration fits the claim: Claude Code installs under `ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global` (`devcontainer-config/Dockerfile:382`), and the only volumes are `/commandhistory` and `/home/node/.claude` (`devcontainer-config/devcontainer.json:77-80`). Already accepted as rubric C8.

**Evidence:** `devcontainer-config/Dockerfile:382-419`, `devcontainer-config/devcontainer.json:77-80`

---

## Claim 9a: the edit: "in the claude-workflows repo add "DISABLE_AUTOUPDATER": "1" to containerEnv in devcontainer-config/devcontainer.json, commit, and run devcontainer-config/install.sh (guides/devcontainer-setup.md, "When the mod check fails")"

**Location:** `devcontainer-config/cc-isolated.sh:759-761`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file, the key, the need to commit, the guide heading, and that the next launch picks the edit up; does not establish the variable's effect (9b).
**Legibility-target:** for-orchestrator-synthesis

`"containerEnv": {` is at `devcontainer.json:82`. The commit is needed: `install.sh` warns that uncommitted changes are `NOT included: this install stages commit ${commit:0:12} only`. The file is hashed (`echo "devcontainer.json"`, `cc-isolated.sh:149`), so the new hash makes the next launch recreate the container (`:1023-1026`). The heading is at `guides/devcontainer-setup.md:399`.

**Evidence:** `devcontainer-config/install.sh:340-372`, `devcontainer-config/cc-isolated.sh:146-154`, `:1023-1026`, `guides/devcontainer-setup.md:399`

---

## Claim 9b: that edit will "stop the updates"

**Location:** `devcontainer-config/cc-isolated.sh:759`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond consistent use in the repo; does not establish Claude Code's behavior with the variable.
**Legibility-target:** for-orchestrator-synthesis

It needs a live Claude Code with an update available. The check script uses the same variable (`DISABLE_AUTOUPDATER=1` in `run()`). Accepted as rubric C8.

**Evidence:** `scripts/cc-mod-check.sh` (`run()`), `guides/devcontainer-setup.md:424-432`

---

## Claim 10: "the check script is missing or cannot run: run devcontainer-config/install.sh first"

**Location:** `devcontainer-config/cc-isolated.sh:753`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the mapping of 126 and 127 to this text and that `install.sh` ships `scripts/`; does not establish that the real devcontainer CLI returns 126 or 127 (rubric C8; any other status still refuses).
**Legibility-target:** for-orchestrator-synthesis

`126|127) why="the check script is missing or cannot run: …"` (`:753`). The payload includes `scripts`: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`install.sh:146`), copied by `COPY claude-home/ /opt/claude-workflows/` in the Dockerfile. Both statuses are tested.

**Evidence:** `devcontainer-config/cc-isolated.sh:751-754`, `devcontainer-config/install.sh:146`, `$S/head.log`

---

## Claim 11: finish_probe: "After a passing probe_boundary, on a launch and on --probe-only", its ERROR line, and the "passed" and "Recorded" lines

**Location:** `devcontainer-config/cc-isolated.sh:766-775`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both call sites and the case of a directory at the receipt path; does not establish other write failures, such as a full disk.
**Legibility-target:** for-orchestrator-synthesis

With a directory at the receipt path the launcher printed `ERROR: could not write …/verified-live.sha256 — not starting Claude Code. Make it writable, then rerun.`, exited 1, and made no `claude` call. Each item in the "passed" line matches a check in `probe_boundary` (`:623-734`) or `probe_mods`.

**Evidence:** `devcontainer-config/cc-isolated.sh:615-775`, `:1014`, `:1050`, `$S/demo-head.log`

---

## Claim 12: NOTE: "the self-probe must pass (including the node-run firewall probes and the mod check) before anything starts. A pass records the hash"

**Location:** `devcontainer-config/cc-isolated.sh:1001-1005`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what must pass and what is recorded; does not establish a strict reading of the wording, since the mod check sits beside the self-probe, not inside it.
**Legibility-target:** for-orchestrator-synthesis

The NOTE prints before `devcontainer up`, and `claude` is called at `:1058`, after `finish_probe` at `:1050`. The refusal runs show no session.

**Evidence:** `devcontainer-config/cc-isolated.sh:1000-1058`, `$S/demo-head.log`, `$S/head.log`

---

## Claim 13: "Run the boundary self-probe, then the mod check … Passing both writes the hash", and the `--probe-only` row

**Location:** `guides/cc-isolated-usage.md:29`, `:91-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers steps 6 and 7 of the launch order and the table row; does not establish the untouched steps 1 to 5.
**Legibility-target:** for-orchestrator-synthesis

The order is `probe_boundary "$ws"`, `finish_probe "$ws" "${dc[@]}"`, `devcontainer exec … claude` (`cc-isolated.sh:1031-1058`). The launch test asserts that the check is logged before `claude`.

**Evidence:** `devcontainer-config/cc-isolated.sh:1009-1058`, `$S/head.log`

---

## Claim 14: "Every launch refuses to `exec claude` unless all of these pass" / "Mods refused — the mod check, run last …" / "The receipt does not cover a Claude Code that updates itself later; the check at each launch does."

**Location:** `guides/cc-isolated-usage.md:1032`, `:1056-1064`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate, the order and the anchor; does not establish coverage of a logged-in session, or of an update that lands between the check and the session's start.
**Legibility-target:** for-orchestrator-synthesis

`finish_probe` is not conditional on `is_verified_live`: that function only decides whether the NOTE prints (`cc-isolated.sh:1000`). So the check runs on every launch. `#mods-do-not-load` resolves to `## Mods do not load` (`guides/devcontainer-setup.md:196`).

**Evidence:** `devcontainer-config/cc-isolated.sh:1000-1058`, `guides/devcontainer-setup.md:196`, `$S/head.log`

---

## Claim 15: the `PROBE FAIL (mods)` troubleshooting row

**Location:** `guides/cc-isolated-usage.md:1204`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit split and the message contents listed; does not establish the live CLI's 126 and 127.
**Legibility-target:** for-orchestrator-synthesis

The refusal output holds the script's lines, the rebuild command and the `DISABLE_AUTOUPDATER` edit. The anchor `#when-the-mod-check-fails` resolves to `guides/devcontainer-setup.md:399`.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-764`, `$S/demo-head.log`

---

## Claim 16: launch order, and "The launcher runs the second check again before each session …" / not covered: "a Claude Code that updates itself during a session, until the next launch"

**Location:** `guides/devcontainer-setup.md:57`, `:208-214`, `:219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which of the two build checks is repeated and when; does not establish sessions started by `devcontainer exec` without the launcher.
**Legibility-target:** for-orchestrator-synthesis

The build's second run is the plain one, `RUN /opt/claude-workflows/scripts/cc-mod-check.sh` (`Dockerfile:570`). The launcher makes the same call with no argument (`cc-isolated.sh:749`), and a test pins the full command line.

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/cc-isolated.sh:749`, `$S/head.log`

---

## Claim 17: "The launcher checks these things at every start …", "Mods refused: run last", the receipt bullet, and the layer table's receipt row

**Location:** `guides/devcontainer-setup.md:225-226`, `:252`, `:278-282`, `:312`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list against `probe_boundary` plus `probe_mods` and what the receipt proves; does not establish "whether it has ever passed" (`:282`, untouched, limited in the way claim 3 describes).
**Legibility-target:** for-orchestrator-synthesis

The seven earlier bullets each have a check in `probe_boundary` (paraphrased — no quote available because they span `cc-isolated.sh:623-734`), and the eighth is `probe_mods`. The receipt is written only after both.

**Evidence:** `devcontainer-config/cc-isolated.sh:615-775`, `$S/head.log`

---

## Claim 18: "Nothing is recorded and no session starts." / "The launcher makes the plain run, shows the status in its `PROBE FAIL (mods)` line, and itself exits 1"

**Location:** `guides/devcontainer-setup.md:394-395`, `:401-402`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers statuses 1, 2, 3, 4, 126 and 127; does not establish removal of an earlier receipt (rubric C6).
**Legibility-target:** for-orchestrator-synthesis

`assert_mods_refused` checks launcher status 1, no receipt file and no `claude` call for five of these statuses. My exit 2 case also gave `rc=1`.

**Evidence:** `test/cc-isolated-functions.bats:3495-3508`, `$S/head.log`, `$S/demo-head.log`

---

## Claim 19: exit table rows for 2, 3, 4 and "any other, from the launcher"

**Location:** `guides/devcontainer-setup.md:406-411`, `:413`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rows against the script's exits and the launcher's wording; does not establish which other statuses the real CLI can return, or that launching again clears them.
**Legibility-target:** for-orchestrator-synthesis

Exit 2 was run: `CC_MOD_CHECK_TIMEOUT is not a number of seconds from 1 to 9999: 1m`. The rows for 3 and 4 match the script's messages (`LOADED planted mods`, `refused planted mods`, `(admitted, did not run)`, `cannot tell`), and the script's own tests pass. The script reserves 1 (`1 not used, so that an ordinary error cannot pass for a verdict`), so "the check did not finish" fits any other status.

**Evidence:** `scripts/cc-mod-check.sh` (whole file), `$S/script.log`, `$S/modcheck.log`

---

## Claim 20: "126 or 127, from the launcher … The image lacks the script."

**Location:** `guides/devcontainer-setup.md:412`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the meaning column for the two statuses; does not establish the real CLI's statuses.
**Legibility-target:** for-author

"Lacks" fits 127. 126 means that the script is there but cannot be run, which the launcher's own text covers with `missing or cannot run` (`cc-isolated.sh:753`). Precise version: "The image lacks the script, or cannot run it." The remedy is the same. The row at `guides/cc-isolated-usage.md:1204` has the same shorthand.

**Evidence:** `guides/devcontainer-setup.md:412`, `devcontainer-config/cc-isolated.sh:753`

---

## Claim 21: "set `CC_MOD_CHECK_TIMEOUT` (seconds) in front of the script on both `RUN` lines, and in `containerEnv` … for the check at launch"

**Location:** `guides/devcontainer-setup.md:417-420`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that both `RUN` lines exist and that the script reads the variable; does not establish that `containerEnv` reaches a command run by `devcontainer exec`, which carries the verdict.
**Legibility-target:** for-orchestrator-synthesis

It needs a real container. The static parts hold: two `RUN` lines (`Dockerfile:563`, `:570`) and `LIMIT=${CC_MOD_CHECK_TIMEOUT:-60}` in the script. An existing check already relies on the same path: the H6 probe reads `${CC_PROJECT_ID:-}` in the container (`cc-isolated.sh:674`), set in `containerEnv` (`devcontainer.json:87`). Accepted as rubric C8.

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/devcontainer.json:82-87`, `devcontainer-config/cc-isolated.sh:672-680`

---

## Claim 22: "Task status: in-progress (built and tested, review next)"

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:6`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status line only; does not establish the brief's status line, which its own text says changes in the merge.
**Legibility-target:** for-author

Review pass 1 is done and its fixes are committed (c0831b45, 14a8b906), and the same doc cites it: "(review pass 1, tested)". Update the line in the landing commit.

**Evidence:** `docs/working/research-2026-12-23-mod-check-at-launch.md:6`, `docs/reviews/code-review-rubric-2026-12-23-mod-check-at-launch.md:8`

---

## Claim 23: "Choices" (six bullets)

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:33-42`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same way forward for each refusal, the unwritable receipt before and after, the probed hash, and the size; does not establish the `containerEnv` half of the time-limit bullet (claim 21).
**Legibility-target:** for-orchestrator-synthesis

On main's launcher, an unwritable receipt printed bash's `Is a directory`, then `Recorded config …`, started `claude` and exited 0. HEAD refuses. `git diff --numstat` gives 49 added and 14 removed for the launcher, net 35, and the printed edit is three lines (`cc-isolated.sh:759-761`).

**Evidence:** `$S/demo-main.log`, `$S/demo-head.log`, `devcontainer-config/cc-isolated.sh:745-775`

---

## Claim 24: "Invariants" (three bullets)

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:44-48`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff of `main()`, `devcontainer.json` and the Dockerfile; does not establish exit-scan behavior by execution.
**Legibility-target:** for-orchestrator-synthesis

In `main()` the diff changes only the NOTE text and adds two `finish_probe` calls. Neither `devcontainer.json` nor the Dockerfile is in the diff, so `"CLAUDE_CODE_VERSION": "latest"` (`devcontainer.json:29`) stands. The one firewall re-run is under `if ! probe_boundary` (`cc-isolated.sh:1031-1049`).

**Evidence:** `devcontainer-config/cc-isolated.sh:1031-1069`, `devcontainer-config/devcontainer.json:29`

---

## Claim 25a: "Checks run": the script's test file and "the five other files that read the launcher: all pass"; the lint passes; `--probe` exits 3 with the quoted first line

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:61-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these files run with `bats` directly; does not establish the run through `scripts/run-tests.sh`, or the launcher's own full test file (25b).
**Legibility-target:** for-orchestrator-synthesis

Five other test files source or read the real launcher, and all passed: `cc-host-tool-sources` 9, `cc-first-open` 27, `cc-push` 48, `cc-verify` 15, `hooks/live-verify-gate` 45. The script's file passed 21. Two more files only name the launcher: `init-firewall-rules` passed 102, and `install-host`, which uses a stub launcher, hit my 80-second limit (exit 124) and gives no result. The lint reports `144 test file(s) checked, no unstubbed network spawns.` The probe exited 3.

**Evidence:** `$S/t-cc-host-tool-sources.log`, `$S/t-cc-first-open.log`, `$S/t-cc-push.log`, `$S/t-cc-verify.log`, `$S/t-live-verify-gate.log`, `$S/modcheck.log`, `$S/checks.log`

---

## Claim 25b: the launcher's own test file passes in full

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:63`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 16 cases that the filter selects; does not establish the rest of `test/cc-isolated-functions.bats`.
**Legibility-target:** for-orchestrator-synthesis

The brief for this pass forbids the full run. 16 of 16 selected cases pass. The final test gate should cover the rest.

**Evidence:** `$S/head.log`

---

## Claim 26: expected host output, "in this order", and what a refusal looks like

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:71-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the wording and order of the launcher's lines with a stubbed CLI; does not establish the live output, the version or the seconds, which are the owed host check.
**Legibility-target:** for-orchestrator-synthesis

The `--probe-only` run printed the same four lines in the same order and exited 0. The doc shortens the third line's middle to `…`. The threshold matches the design's hypothesis, `it adds under 5 seconds to a launch`.

**Evidence:** `$S/demo-head.log`, `docs/working/research-2026-12-22-mod-gap-design.md:169`

---

## Claim 27: "WHERE THIS RUNS: … devcontainer-config/Dockerfile runs it twice … and a non-zero exit stops the build."

**Location:** `scripts/cc-mod-check.sh:11-13`
**Type:** Staleness / Architectural
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of callers; does not establish anything about the script's behavior.
**Legibility-target:** for-orchestrator-synthesis

The launcher now calls it too (`cc-isolated.sh:749`). Already rubric A3, deferred because the brief puts the script out of scope. The reason holds and the research doc lists it for the dev cycle, so no action here.

**Evidence:** `scripts/cc-mod-check.sh:11-13`, `devcontainer-config/cc-isolated.sh:749`

---

## Claim 28: header: "The devcontainer CLI is stubbed here, so no test can ever reach a real container or the network"; stub comments on STUB_MOD_RC, STUB_MOD_OUT and the full path

**Location:** `test/cc-isolated-functions.bats:7-8`, `:1352`, `:1362`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the default stub on `PATH`, the lint result, and wrong paths or arguments after the script; does not establish that the stub itself rejects a word placed before the path (the anchored `grep` in `assert_mods_passed` does).
**Legibility-target:** for-orchestrator-synthesis

`setup()` writes a stub `devcontainer` and sets `PATH="$TEST_TMPDIR/bin:$PATH"`. The first arm is `*" /opt/claude-workflows/scripts/cc-mod-check.sh")`, and any other mention falls to `*cc-mod-check*) echo "no such file" >&2; exit 127`.

**Evidence:** `test/cc-isolated-functions.bats:23-72`, `:1354-1375`, `$S/checks.log`, `$S/head.log`

---

## Claim 29: comments on `mod_run`, `assert_mods_passed` and `assert_mods_refused`

**Location:** `test/cc-isolated-functions.bats:3468-3508`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated assertion against the helper bodies; does not establish the stub's likeness to the real CLI.
**Legibility-target:** for-orchestrator-synthesis

"Once, by its full path, with no argument and no user switch" is the count check plus an anchored `grep -Eq '^devcontainer exec … cc-mod-check\.sh$'`. "Refused … nothing recorded, no firewall re-run and no session" is `[ ! -e "$(verified_path)" ]` plus the `init-firewall| claude( |$)` grep. bats' `run` does replace `$output`, as the comment says.

**Evidence:** `test/cc-isolated-functions.bats:3468-3508`, `$S/head.log`

---

## Claim 30: test name "--probe-only whose image lacks the script, or cannot run it, refuses"

**Location:** `test/cc-isolated-functions.bats:3556`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the name against the body; does not suggest that the behavior is wrong, since both statuses share one `case` arm.
**Legibility-target:** for-author

The body runs only `mod_run probe 126 "permission denied"`, the "cannot run it" half. The missing script (127) is tested on a launch only (`:3551`). Precise name: "--probe-only whose image cannot run the script refuses", or add a 127 run.

**Evidence:** `test/cc-isolated-functions.bats:3551-3559`, `devcontainer-config/cc-isolated.sh:753`

---

## Claim 31: the other new or renamed test names match their bodies, and the two newest tests fail on the old code

**Location:** `test/cc-isolated-functions.bats:1516-1532`, `:3510-3582`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the renamed `probe_boundary` test, the ten other mod-check tests, and failure on both a364e5dd and main; does not establish that all fail on a364e5dd for behavioral reasons (most of the older nine fail there because messages were reworded).
**Legibility-target:** for-orchestrator-synthesis

On a364e5dd the two newest fail for the right reason: the re-bless test at `[ "$(cat "$(verified_path)")" = "$CC_CONFIG_HASH" ]`, and the unwritable-receipt test at the `ERROR: could not write` match. All 11 fail on main's launcher and pass at HEAD.

**Evidence:** `$S/old.log`, `$S/main.log`, `$S/head.log`

---

## Claim 32: commit a364e5dd's message

**Location:** commit a364e5dd
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the move to `finish_probe`, no firewall re-run, "used to print "Recorded" anyway" and "about 30 lines"; does not establish the owed live check.
**Legibility-target:** for-orchestrator-synthesis

The launcher's numstat at that commit is 40 added and 10 removed, net 30. Main's behavior with an unwritable receipt is shown in claim 23.

**Evidence:** `$S/demo-main.log`, `docs/working/research-2026-12-22-mod-gap-design.md:256`

---

## Claim 33: commit c0831b45's message

**Location:** commit c0831b45
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five bullets, "256 code lines" and the note that an earlier receipt stays; does not establish the owed live check.
**Legibility-target:** for-orchestrator-synthesis

Added plus removed lines outside `docs/` at that commit: 63 + 17 + 31 + 145 = 256, by the counting rule in `workflows/pr-prep.md` step 1a. Nothing in the launcher removes the receipt (paraphrased — no quote available because the claim is about absent code).

**Evidence:** `devcontainer-config/cc-isolated.sh:127-133`, `:745-775`, `$S/head.log`, `$S/old.log`

---

## Claim 34: commit 14a8b906's message

**Location:** commit 14a8b906
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "at launch only" correction, the unchanged size and the deferred header; does not establish the content of the review records it adds.
**Legibility-target:** for-orchestrator-synthesis

At c0831b45 the guide's lines 412-413 read `126 or 127, at launch only` and `any other, at launch only`; HEAD reads `from the launcher`. The count is still 256. The script header is listed under "For the dev cycle". The commit changes no enforcement file, so it needs no `Live-verified:` trailer.

**Evidence:** `guides/devcontainer-setup.md:412-413`, `docs/working/research-2026-12-23-mod-check-at-launch.md` ("For the dev cycle")

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 22** (`docs/working/research-2026-12-23-mod-check-at-launch.md:6`): the status still says "review next"; pass 1 and its fixes are done.
- **Claim 27** (`scripts/cc-mod-check.sh:11`): the header names only the image build. Already deferred as A3, and its reason holds.

### Mostly Accurate
- **Claim 1** (`devcontainer-config/Dockerfile:497`): the receipt now also needs the mod check. The file is out of scope, so list it for the dev cycle beside A3.
- **Claim 3** (`devcontainer-config/cc-isolated.sh:119`): "iff" is too strong, because the receipt remembers one config. Older than this branch.
- **Claim 7** (`devcontainer-config/cc-isolated.sh:748`): with a custom limit, the wait is that limit plus 5 seconds.
- **Claim 20** (`guides/devcontainer-setup.md:412`): 126 means that the script cannot run, not that the image lacks it.
- **Claim 30** (`test/cc-isolated-functions.bats:3556`): the name says "lacks the script, or cannot run it"; the body tests only 126.

### Unverifiable
- **Claim 8b** (`devcontainer-config/cc-isolated.sh:757`): needs a real recreate on the host (C8).
- **Claim 9b** (`devcontainer-config/cc-isolated.sh:759`): needs a live Claude Code with an update available (C8).
- **Claim 21** (`guides/devcontainer-setup.md:419`): needs a real container to show that `containerEnv` reaches the script (C8).
- **Claim 25b** (`docs/working/research-2026-12-23-mod-check-at-launch.md:63`): needs the full launcher test file, which this pass was told not to run.

## Goal-Alignment Note

- **Answered:** the documentation matches the code on what matters for this unit. Each launch and `--probe-only` runs the check; every non-zero status I ran (1, 2, 3, 4, 126, 127) refuses with status 1, records nothing, starts no session and does not re-run the firewall; only exit 3 is worded as "a mod loaded"; and the receipt holds the hash that was probed. The two newest tests fail on the code they were written against.
- **Out of scope:** code quality, security and performance judgments. I made no edits to the worktree.
- **Escalate:** nothing blocking. The five wording points are optional. An edit to `cc-isolated.sh` for claim 3 or 7 would be a new enforcement-file commit, so it may be cheaper to leave them. The full launcher test file still needs its run in the final gate, and the live host check is still owed.
- **Untouched sentences checked and still right:** `devcontainer-config/install.sh:632-634` and `devcontainer-config/cc-verify.sh:322-325` ("probe" there includes the mod check, because cc-verify runs the installed launcher's `--probe-only` and stops on a non-zero exit). `guides/README.md:55` names a `--probe` flag that the launcher does not have (it is `--probe-only`); that error is older than this branch.
