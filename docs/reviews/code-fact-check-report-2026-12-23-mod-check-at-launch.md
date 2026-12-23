Commit: a364e5dd
**Commit:** a364e5dd
**Replication:** k=1 (loop pass, decision 031)

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-mod-check-at-launch (branch feat/mod-check-at-launch, HEAD a364e5dd)
**Scope:** `git diff main...HEAD` (5 files) plus the commit message, and untouched sentences in the guides, `cc-isolated.sh`, `install.sh` and `cc-mod-check.sh` that the change could make stale
**Checked:** 2026-12-23
**Total claims checked:** 36
**Summary:** 25 verified, 4 mostly accurate, 3 stale, 0 incorrect, 4 unverifiable

No claim is Incorrect. The three Stale items are lines the diff did not touch. The four Unverifiable items need Docker, which this sandbox lacks (`docker` and `devcontainer` not found).

**Hallucination log:** read; no claim matches a logged pattern and nothing new qualifies.

**Execution provenance.** Logs are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch/fc1/`, called `FC1` below.
- **E1**, `FC1/bats.log`: `timeout 110 bats -f 'mod check|probe_boundary' test/cc-isolated-functions.bats`, cwd the worktree, 2026-12-23T09:17:04-08:00, exit 0, 12 of 12 ok.
- **E2**, `FC1/receipt.log`: `bash FC1/t.sh {old|new} {if|bare}`, cwd the worktree, 09:18:20-08:00. It sources main's and the branch's launcher with a stub `devcontainer` and a receipt path that cannot be written. Exits: old/if 0, old/bare 1, new/if 1, new/bare 1.
- **E3**, `FC1/mutants.log` (09:18:48-08:00) and `FC1/mutant2.log` (09:19:16-08:00): `timeout 100 bats -f 'mod check' test/cc-isolated-functions.bats`, cwd `FC1/repo` (a `git archive` copy), once per mutated launcher. The logs hold ok/not-ok lines. bats' own exit codes were not captured, because its output was piped through grep.

---

## `devcontainer-config/cc-isolated.sh`

## Claim 1: "--probe-only [WS] … run the boundary self-probe and the mod check, record it verified live on a pass"
**Location:** `devcontainer-config/cc-isolated.sh:17-19` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the call order on the probe path (`:1007-1010`); does not establish behaviour in a real container.
**Evidence:** `devcontainer-config/cc-isolated.sh:1004-1011`, E1 `FC1/bats.log`

## Claim 2: the receipt "is written ONLY by a passing self-probe and mod check on a container whose image bakes the hash…"
**Location:** `devcontainer-config/cc-isolated.sh:74-76` · **Type:** Invariant · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers every non-test caller (one, `:767`). An old receipt cannot carry over, because `cc-isolated.sh` is itself hashed (`:153`). Does not establish that a later refusal withdraws an existing receipt: it stays, and `--list` still says "verified live: yes".
**Evidence:** `devcontainer-config/cc-isolated.sh:130-132`, `:765-770`, E1 `FC1/bats.log`

## Claim 3: "The hash a passing self-probe recorded" / "0 iff the blessed config has passed a live self-probe" / "this exact config has passed a live self-probe before"
**Location:** `devcontainer-config/cc-isolated.sh:112`, `:119`, `:332` (not touched by the diff)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what a matching receipt now implies; does not establish anything about the comparison logic, which is unchanged.

The statements are true but now under-describe the receipt, which also requires the mod check:

```bash
# devcontainer-config/cc-isolated.sh:765-767
finish_probe() {
  probe_mods "$@" || return 1
  record_verified_live || return 1
```
(excerpt ends :767; enclosing finish_probe() continues to :770 — read)

Precise version: "passed a live self-probe and mod check". The header (`:75`) and the receipt comment (`:127`) were updated; these three lines were not.
**Evidence:** `devcontainer-config/cc-isolated.sh:112-125`, `:331-332`, `:765-770`

## Claim 4: record_verified_live is "Called by finish_probe once probe_boundary and probe_mods have passed. The probe has by then asserted that the container's baked hash equals the blessed one"
**Location:** `devcontainer-config/cc-isolated.sh:127-129` · **Type:** Architectural / Invariant · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers both paths: a failing bare `probe_boundary` ends `main` through errexit (`:1008`, `:1043`), and the hash check is `:714`. Does not establish that `finish_probe` itself checks this if called on its own.
**Evidence:** `devcontainer-config/cc-isolated.sh:708-738`, `:1004-1045`, E1 `FC1/bats.log`

## Claim 5: probe_boundary "Must pass before claude starts; finish_probe follows it"
**Location:** `devcontainer-config/cc-isolated.sh:613` · **Type:** Architectural · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers both callers in `main`; does not establish anything for a session started with `devcontainer exec` directly.
**Evidence:** `devcontainer-config/cc-isolated.sh:1008-1009`, `:1026-1045`, `:1053`, E1 `FC1/bats.log`

## Claim 6: probe_mods is "Not part of probe_boundary, whose failure makes main re-run init-firewall.sh … Judged by exit status, never by text"
**Location:** `devcontainer-config/cc-isolated.sh:741-743` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the branch on `$rc` alone (`:749-753`) and the refusal with a passing line and exit 1. Does not establish how the real devcontainer CLI maps statuses (Claim 10). The printed reason follows the status too, so exit 4 with `admitted, did not run` is headlined "could not tell", although `guides/devcontainer-setup.md:409` says to treat it as LOADED. The script's own line is still shown.
**Evidence:** `devcontainer-config/cc-isolated.sh:744-762`, `:1026-1045`, E1 `FC1/bats.log`, E3 `FC1/mutants.log` (`in-boundary`)

## Claim 7: "this can take about 65 seconds"
**Location:** `devcontainer-config/cc-isolated.sh:747` · **Type:** Configuration · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers the default limit: one 60 s deadline across all calls (`LIMIT=${CC_MOD_CHECK_TIMEOUT:-60}`, `left=$((LIMIT - SECONDS))`) plus `timeout … -k 5`. Does not cover a raised `CC_MOD_CHECK_TIMEOUT`, where the printed number is too low, or `devcontainer exec` overhead.
**Evidence:** `scripts/cc-mod-check.sh:45`, `:89-102`

## Claim 8: "Recreate the container, which goes back to the image's own Claude Code"
**Location:** `devcontainer-config/cc-isolated.sh:755`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers where the npm install lives and what is mounted; does not establish the effect of a real recreate, or of an install an update might place under the `~/.claude` volume.

Execution is required and blocked (no Docker). Everything read supports the claim. The install prefix is in the container layer: `ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global` (`devcontainer-config/Dockerfile:382`). The only volumes are `/commandhistory` and `/home/node/.claude` (`devcontainer-config/devcontainer.json:78-79`). The printed command always recreates: `devcontainer up --remove-existing-container "${dc[@]}"` (`devcontainer-config/cc-isolated.sh:1007`). `guides/devcontainer-setup.md:510-511` says the same. If the build cache was pruned, the "image's own" version is whatever `latest` is then, checked again by the build.
**Evidence:** `devcontainer-config/Dockerfile:382-383`, `:418-419`, `devcontainer-config/devcontainer.json:77-80`, `devcontainer-config/cc-isolated.sh:1004-1011`

## Claim 9: "stop the updates: … add "DISABLE_AUTOUPDATER": "1" to containerEnv …, commit, and run devcontainer-config/install.sh"
**Location:** `devcontainer-config/cc-isolated.sh:757-759`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the variable name exists in the installed Claude Code and that the edit forces a recreate; does not establish that the updater obeys it, or that it blocks a manual `claude update`.

Execution is blocked: it needs a live container and an available update. Support: a grep of the installed `claude` program finds the string `DISABLE_AUTOUPDATER` (paraphrased — no quote available because it sits in a minified binary). `devcontainer.json` is hashed (`echo "devcontainer.json"`, `devcontainer-config/cc-isolated.sh:148`), so installing the edit changes the blessed hash and the next launch recreates the container (`:1018-1021`). The advice matches step 4 of the guide (`guides/devcontainer-setup.md:428-430`).
**Evidence:** `devcontainer-config/cc-isolated.sh:145-168`, `:1018-1021`, `devcontainer-config/devcontainer.json:82-132`, `guides/devcontainer-setup.md:422-439`

## Claim 10: 126/127 mean "the check script is missing or cannot run: run devcontainer-config/install.sh first"
**Location:** `devcontainer-config/cc-isolated.sh:752`
**Type:** Error-handling
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the script never exits 126 or 127 itself and that install.sh supplies it; does not establish that the real `devcontainer exec` returns 126/127 for a missing script.

The CLI's status mapping needs the real CLI and Docker. In the script, a `claude` that cannot start becomes exit 4: `125|126|127) unsure "claude did not start: …"` (`scripts/cc-mod-check.sh:98`), so 126/127 cannot come from there. The image takes the script from the payload install.sh assembles: `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:516`), then `chmod 0555` (`:536`). If the CLI returned another status, the launcher would still refuse, with the "could not tell" wording and without the install.sh line. The launcher's own handling of 126 and 127 is tested (E1).
**Evidence:** `scripts/cc-mod-check.sh:89-102`, `devcontainer-config/Dockerfile:516`, `:533-536`, E1 `FC1/bats.log`

## Claim 11: "(guides/devcontainer-setup.md, "When the mod check fails")"
**Location:** `devcontainer-config/cc-isolated.sh:759` · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers that the heading exists and holds the `DISABLE_AUTOUPDATER` advice; does not establish the advice works (Claim 9).
**Evidence:** `guides/devcontainer-setup.md:399`, `:422-439`

## Claim 12: finish_probe runs "After a passing probe_boundary, on a launch and on --probe-only. Same arguments as probe_mods"
**Location:** `devcontainer-config/cc-isolated.sh:764` · **Type:** Architectural · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers both call sites and the forwarded `"$@"`; does not establish enforcement inside the function.
**Evidence:** `devcontainer-config/cc-isolated.sh:765-770`, `:1009`, `:1045`, E1 `FC1/bats.log`

## Claim 13: the NOTE: "the self-probe must pass (including the node-run firewall probes and the mod check) before anything starts. A pass records the hash"
**Location:** `devcontainer-config/cc-isolated.sh:996-1000` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers order and recording; does not establish that the check runs only on unverified configs (it runs at every launch).
**Evidence:** `devcontainer-config/cc-isolated.sh:995-1053`, E1 `FC1/bats.log`

---

## `guides/cc-isolated-usage.md`

## Claim 14: table row and step 6: self-probe, "then the mod check … Passing both writes the hash to verified-live.sha256"
**Location:** `guides/cc-isolated-usage.md:29`, `:91-92` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers order and what writes the receipt; does not establish the other launch steps.
**Evidence:** `devcontainer-config/cc-isolated.sh:1026-1053`, E1 `FC1/bats.log`

## Claim 15: "Every launch refuses to exec claude unless all of these pass" and "Mods refused — … run last: the Claude Code about to start refuses planted mods, even if it has updated itself since the image was built"
**Location:** `guides/cc-isolated-usage.md:1032`, `:1056-1058` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** Medium · **Verification mode:** executed
**Scope:** Covers that the check runs last, on the container's current `claude`, with updates off during the check itself (`scripts/cc-mod-check.sh:93`). Does not establish the logged-in session's behaviour, or that the session finds the same `claude` on `PATH` (inferred).
**Evidence:** `devcontainer-config/cc-isolated.sh:744-770`, `:1045-1053`, `scripts/cc-mod-check.sh:89-108`, E1 `FC1/bats.log`

## Claim 16: "Only a passing self-probe and mod check … write [the receipt]. The receipt does not cover a Claude Code that updates itself later; the check at each launch does"
**Location:** `guides/cc-isolated-usage.md:1061-1066` · **Type:** Invariant · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers the receipt's content (a config hash, no Claude Code version); does not establish coverage of updates during a session.
**Evidence:** `devcontainer-config/cc-isolated.sh:101-132`, `:765-770`

## Claim 17: the `PROBE FAIL (mods)` row: exit meanings, and "The message prints the script's own lines, the rebuild command, and the edit that stops Claude Code updating itself"
**Location:** `guides/cc-isolated-usage.md:1204` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the message's parts and the launcher's reading of each status; does not establish the CLI's 126/127 (Claim 10). "Other exits" includes exit 4 `admitted, did not run`, where a mod did get in (see Claim 6).
**Evidence:** `devcontainer-config/cc-isolated.sh:750-760`, E1 `FC1/bats.log`

---

## `guides/devcontainer-setup.md`

## Claim 18: launch order "→ boundary self-probe → mod check → devcontainer exec claude"
**Location:** `guides/devcontainer-setup.md:56-57` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers these last three steps; does not re-check the earlier ones.
**Evidence:** `devcontainer-config/cc-isolated.sh:1013-1053`, E1 `FC1/bats.log`

## Claim 19: "The launcher runs the second check again before each session, because Claude Code can update itself after the build"; not covered: an update "during a session, until the next launch"
**Location:** `guides/devcontainer-setup.md:208-214` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers that the launcher makes the plain run, the same command as the second `RUN` line; does not establish anything for sessions started without the launcher.
**Evidence:** `devcontainer-config/Dockerfile:563`, `:570`, `devcontainer-config/cc-isolated.sh:748`

## Claim 20: "The launcher checks these things at every start"; "Mods refused: run last"; receipt "only when the self-probe and the mod check pass"; the "refused planted mods" layer row
**Location:** `guides/devcontainer-setup.md:225`, `:252`, `:279-281`, `:312` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers what the receipt requires and implies; does not establish kernel or firewall behaviour.
**Evidence:** `devcontainer-config/cc-isolated.sh:614-770`, E1 `FC1/bats.log`

## Claim 21: "PROBE FAIL (mods) … Nothing is recorded and no session starts" and "shows the status in its PROBE FAIL (mods) line, and itself exits 1"
**Location:** `guides/devcontainer-setup.md:394-395`, `:401-402` · **Type:** Error-handling · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers statuses 1, 3, 4, 126 and 127 through the stub. Does not establish removal of an earlier receipt (it stays). 1, 126 and 127 are not in the table below that sentence, which lists only the script's own codes.
**Evidence:** `devcontainer-config/cc-isolated.sh:754-766`, E1 `FC1/bats.log`

## Claim 22: exit 2: "The script was called wrongly (a bug in the Dockerfile line), or CC_MOD_CHECK_TIMEOUT is not a number of seconds"
**Location:** `guides/devcontainer-setup.md:406` (not touched by the diff)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers who can call the script wrongly; does not dispute the timeout half, which is right and now also reachable through `containerEnv`.

The Dockerfile was the only caller when this was written. The launcher now calls the script too:

```bash
# devcontainer-config/cc-isolated.sh:748
  out="$(devcontainer exec "$@" /opt/claude-workflows/scripts/cc-mod-check.sh 2>&1)" || rc=$?
```
(excerpt ends :748; enclosing probe_mods() continues to :762 — read)

At a launch, a wrong call would be a bug in `probe_mods`, not in the Dockerfile line. Suggested: "(a bug in the Dockerfile line or in `probe_mods`)".
**Evidence:** `devcontainer-config/cc-isolated.sh:744-762`, `scripts/cc-mod-check.sh:35-46`

## Claim 23: "set CC_MOD_CHECK_TIMEOUT … on both RUN lines, and in containerEnv … for the check at launch"
**Location:** `guides/devcontainer-setup.md:415-418`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the launcher sets no value of its own and that the script reads it from its environment; does not establish that `devcontainer exec` passes `containerEnv` through.

Execution is blocked (no Docker or CLI). The script reads `LIMIT=${CC_MOD_CHECK_TIMEOUT:-60}` (`scripts/cc-mod-check.sh:45`) before its `env -i` call (`:93`), so an inherited value would take effect. The repo already relies on the same route: `probe_boundary` reads `"${CC_PROJECT_ID:-}"` inside a `devcontainer exec` (`devcontainer-config/cc-isolated.sh:671-673`), and that value is set only in `containerEnv` (`devcontainer-config/devcontainer.json:87`). That is strong indirect support.
**Evidence:** `scripts/cc-mod-check.sh:45-46`, `:89-94`, `devcontainer-config/cc-isolated.sh:671-679`, `devcontainer-config/devcontainer.json:82-87`

## Claim 24: links and anchors added or changed in both guides
**Location:** `guides/cc-isolated-usage.md:1058`, `:1204`; `guides/devcontainer-setup.md:219`, `:252` · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers `#mods-do-not-load` and `#when-the-mod-check-fails`; does not cover links the diff left alone.
**Evidence:** `guides/devcontainer-setup.md:196`, `:399`

---

## `scripts/cc-mod-check.sh`

## Claim 25: "WHERE THIS RUNS: inside the cc-isolated image. devcontainer-config/Dockerfile runs it twice, --control and then plain, and a non-zero exit stops the build."
**Location:** `scripts/cc-mod-check.sh:11-12` (not touched by the diff)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of callers; does not dispute the Dockerfile facts, which still hold (`devcontainer-config/Dockerfile:563`, `:570`).

The header lists only the build. The launcher now runs the script at every launch and on `--probe-only`, and a non-zero exit stops the launch (`devcontainer-config/cc-isolated.sh:748`, quoted in Claim 22). A maintainer changing exit codes from this header would miss that caller. The brief puts this file out of scope for the unit, so this is something to report or file, not a fix here.
**Evidence:** `devcontainer-config/cc-isolated.sh:744-770`, `devcontainer-config/Dockerfile:563-570`

---

## `test/cc-isolated-functions.bats`

## Claim 26: "probe_boundary and main's `devcontainer up` path need a live Docker daemon and are exercised manually"
**Location:** `test/cc-isolated-functions.bats:7-9` (not touched by the diff)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what this file exercises; does not dispute that real-container behaviour needs Docker. It was already stale before this branch, whose nine new tests widen the gap.

The file runs both through the stub: `run probe_boundary "$TEST_TMPDIR/proj" "$TEST_TMPDIR/nohome"` (`:1525`), and `mod_run` runs the whole launcher (`run bash "$CONFIG_SRC/cc-isolated.sh" …`).
**Evidence:** `test/cc-isolated-functions.bats:1517-1559`, E1 `FC1/bats.log`

## Claim 27: stub comments: `STUB_MOD_RC / STUB_MOD_OUT`, and "The full path as the last word: any other path to it, or an argument, is 'not found'"
**Location:** `test/cc-isolated-functions.bats`, `smart_devcontainer_stub` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers a wrong path and a trailing argument: both mutants fail 8 of 9 tests. Does not cover words before the path (such as `--user` or `bash`), which this arm accepts and `assert_mods_passed` catches.
**Evidence:** E3 `FC1/mutants.log` (`extra-arg`, `wrong-path`)

## Claim 28: "Once, by its full path, with no argument and no user switch (remoteUser is node)"
**Location:** `test/cc-isolated-functions.bats`, `assert_mods_passed` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the anchored regex, the count of 1, and `"remoteUser": "node"`; does not establish the uid in a real container.
**Evidence:** `devcontainer-config/devcontainer.json:71`, E1 `FC1/bats.log`

## Claim 29: refusal comments: "nothing recorded, no firewall re-run and no session. Status 1: the check's own 3 and 4 mean something else here"; "Not `run ! grep`: it would replace the $output"
**Location:** `test/cc-isolated-functions.bats`, `assert_mods_refused` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the assertions and the header's meaning of 3 and 4 (`devcontainer-config/cc-isolated.sh:46-48`); does not cover a run where `probe_boundary` fails first and the mod check then refuses.
**Evidence:** E1 `FC1/bats.log`, E3 `FC1/mutants.log`, `FC1/mutant2.log`

## Claim 30: test names, including the renamed "probe_boundary passes …, and leaves the receipt to finish_probe"
**Location:** `test/cc-isolated-functions.bats:1517` and the nine `mod check:` tests · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers that each body asserts what its name says; does not establish real-image behaviour.
**Evidence:** `test/cc-isolated-functions.bats:1517-1533`, E1 `FC1/bats.log`

---

## `docs/working/research-2026-12-23-mod-check-at-launch.md`

## Claim 31: "What exists", the bypass families, "Failure modes and their guards" and "Invariants", including every item marked tested
**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md` · **Type:** Behavioral / Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the script's exit codes and output streams, the four load paths, and each "tested" item: a mutant for receipt-before-check, firewall re-run, wrong path, added argument and leaked status each failed tests. The status is guarded twice: changing `probe_mods` alone to return `$rc` changes nothing, because `finish_probe` also returns 1; changing both fails 6 of 9. Does not establish the shared `PATH`, which the doc itself labels inferred.
**Evidence:** `scripts/cc-mod-check.sh:15-19`, `:72-83`, `:139-147`, `devcontainer-config/Dockerfile:533-536`, E1, E3 `FC1/mutants.log`, `FC1/mutant2.log`

## Claim 32: "A receipt that cannot be written now stops a launch. Before, the launch path called probe_boundary inside an `if`, where a failed write went unnoticed and "Recorded" was printed anyway"; "Size … about 30 lines … three of them are the printed edit"
**Location:** same file, "Choices" · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers old and new code with an unwritable receipt path. The old `--probe-only` path, and the old re-probe after a firewall re-run, already stopped, as the doc's "launch path … inside an `if`" implies. The new stop prints only bash's own redirect error. Size is +40/-10, a net 30; the edit is `:757-759`. Does not establish which real conditions make the receipt unwritable.
**Evidence:** E2 `FC1/receipt.log`, `devcontainer-config/cc-isolated.sh:757-759`, `:765-770`

## Claim 33: "The script's lines are not indented. They already start with `cc-mod-check:`"
**Location:** same file, "Choices"
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the lines that can reach `$out`; does not establish what the CLI prints on 126/127.

This holds for the verdict lines, through `say() { echo "cc-mod-check: $*"; }` (`scripts/cc-mod-check.sh:34`). On exit 2 a second line has no such prefix: `echo "usage: cc-mod-check.sh [--control | --help]" >&2` (`:35`). Text for a missing script, and bash's `Killed` line, would not have it either. Precise version: "its verdict lines already start with `cc-mod-check:`".
**Evidence:** `scripts/cc-mod-check.sh:33-35`, `:49-53`

## Claim 34a: the expected host output, its order, and "`PROBE FAIL (mods)` and `exit 1` mean that it refused"
**Location:** same file, "For the dev cycle"
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers wording and order through the stub, which match the code (`devcontainer-config/cc-isolated.sh:747-749`, `:768-769`); does not establish the output on a real image.

It needs a host with Docker and an image that holds f54d2405. The doc says so, and the commit carries `Live-verified: no`.
**Evidence:** E1 `FC1/bats.log`, E2 `FC1/receipt.log`

## Claim 34b: "The seconds in the second line also test the design's guess that the check adds under 5 seconds to a launch"
**Location:** same file, "For the dev cycle"
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the printed number measures; does not establish the size of the `devcontainer exec` overhead.

The number is the script's own running time: `SECONDS=0 v=unknown T=''` (`scripts/cc-mod-check.sh:48`) to `say "claude $v refused all four planted mods ($SECONDS s)"` (`:146`). It leaves out `devcontainer exec` start-up and temp-dir removal, which a launch also pays. The design doc says that time through `devcontainer exec` "is not measured". So the number is a lower bound: 5 or more refutes the guess, but under 5 does not fully confirm it.
**Evidence:** `scripts/cc-mod-check.sh:48`, `:54`, `:146`, `docs/working/research-2026-12-22-mod-gap-design.md` ("What the pick costs", "Time")

## Claim 35: "`scan_vis` turns `—` into `?`, so text that goes through it is ASCII"
**Location:** same file, "Gotchas"
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the byte mapping; the conclusion that text sent through it should be ASCII is right, and the launcher's own `PROBE FAIL` format string is ASCII.

It works on bytes: `LC_ALL=C tr -c '[:print:]\n' '?'` (`devcontainer-config/cc-exit-scan.sh:1131`). A `—` is three bytes in UTF-8, so it becomes `???`. A quick run of the function gave `a???b?c` for `a—b<TAB>c` (output not saved to a file, so this stays marked static).
**Evidence:** `devcontainer-config/cc-exit-scan.sh:1130-1132`

---

## Commit message

## Claim 36: the message of a364e5dd as a whole
**Location:** commit a364e5dd · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers when the check runs, refusal on any non-zero exit, the move to `finish_probe`, no firewall re-run on a mod refusal, the receipt note, "about 30 lines", and that f54d2405 is an ancestor of HEAD. Does not establish live behaviour, which its `Live-verified: no` trailer says.
**Evidence:** `devcontainer-config/cc-isolated.sh:741-770`, `:1004-1053`, E1, E2, E3

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 22** (`guides/devcontainer-setup.md:406`): exit 2 is blamed only on "the Dockerfile line"; the launcher is now a caller too. The file is in this unit's paths.
- **Claim 25** (`scripts/cc-mod-check.sh:11-12`): "WHERE THIS RUNS" lists only the image build. The brief puts this file out of scope: report or file it.
- **Claim 26** (`test/cc-isolated-functions.bats:7-9`): the header says `probe_boundary` and `main` are only exercised by hand; stubbed tests run both. Stale before this branch.

### Mostly Accurate
- **Claim 3** (`devcontainer-config/cc-isolated.sh:112`, `:119`, `:332`): say "self-probe and mod check", as the updated header does.
- **Claim 33** (research doc, "Choices"): only the verdict lines carry the `cc-mod-check:` prefix.
- **Claim 34b** (research doc, "For the dev cycle"): the printed seconds leave out `devcontainer exec` overhead, so they are a lower bound.
- **Claim 35** (research doc, "Gotchas"): `—` becomes `???`.

### Unverifiable
- **Claim 8** (`devcontainer-config/cc-isolated.sh:755`): needs a real container that updated itself and was then recreated.
- **Claim 9** (`devcontainer-config/cc-isolated.sh:757-759`): needs a live container with `DISABLE_AUTOUPDATER` set and an update available.
- **Claim 10** (`devcontainer-config/cc-isolated.sh:752`): needs the real `devcontainer exec` run against a missing script, to see its status.
- **Claim 23** (`guides/devcontainer-setup.md:415-418`): needs a container with `CC_MOD_CHECK_TIMEOUT` in `containerEnv`; for example, a value of `abc` should give exit 2 at launch.
- **Claim 34a** (research doc, expected output): needs the host run the doc already names.

(The Unverifiable count in the header is by claim number: 8, 9, 10 and 23. Claim 34 is counted once, under Mostly accurate, for 34b.)

## Goal-Alignment Note

- **Answered:** every item in the brief's "Claims that particularly need checking" has a verdict above. No comment, guide sentence, test name or commit claim added by the diff is wrong in a way that would mislead. The research doc has three small imprecisions (33, 34b, 35). No `install.sh` output became stale.
- **Out of scope:** code quality, security and design. I did not run the full bats file, a real container, or a live `claude -p`. The worktree is unchanged and no process of mine is still running.
- **Escalate:**
  1. Claims 8, 9, 10 and 23 rest on reading only. The planned host run (`cc-isolated --probe-only`) shows the pass case and none of these four.
  2. After a refusal, an earlier receipt stays, so `cc-isolated --list` still says "verified live: yes". The guides' wording allows for this, but no sentence says it outright.
