Commit: 14a8b906

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-mod-check-at-launch (branch feat/mod-check-at-launch)
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`, the branch's three commit messages, and untouched sentences the change could make stale
**Checked:** 2026-12-23
**Total claims checked:** 28
**Summary:** 19 verified, 6 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and no new pattern was found.

Log directory, written `LOGS/` below: `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch/fcr3/`. "WT" is the worktree.

| Run | Command | cwd | Exit | Time (UTC) | Log |
|---|---|---|---|---|---|
| E1 | `bats -f 'mod check\|probe_boundary passes\|receipt names\|verified live' test/cc-isolated-functions.bats` (the log's own command line shows only `mod check`) | WT | 0 (14/14) | 17:29:52 | `LOGS/head-bats.log` |
| E2 | `bats -f 'mod check\|probe_boundary passes' test/cc-isolated-functions.bats`, HEAD's tests with the launcher from a364e5dd (the log's own command line shows a narrower filter) | `LOGS/old-a364e5dd` | 1 | 17:30:42 | `LOGS/old-a364e5dd.log` |
| E3 | same, launcher from main | `LOGS/old-main` | 1 | 17:30:51 | `LOGS/old-main.log` |
| E4 | `finish_probe /ws --workspace-folder /ws` from the sourced launcher, with a `devcontainer` stub that runs the real `cc-mod-check.sh` with a bad limit, a missing path, a non-executable file, or a stalled `claude` with a limit of 2 | `LOGS/probe` | 1 in each case | 17:31:00 | `LOGS/probe/refusals.log` |
| E5 | `bats test/scripts/cc-mod-check.bats` | WT | 0 (21 ok) | about 17:31 | `LOGS/script-bats.log` |
| E6 | `scripts/confine-tests.sh --probe` | WT | 3 | 17:29:59 | `LOGS/confine.log` |
| E7 | `scripts/hermeticity-lint --root .` | WT | 0 | about 17:30 | `LOGS/lint.log` |
| E8 | `bats --jobs 4` on 7 other test files that name the launcher | WT | see claim 26 | 17:31 to 17:35 | `LOGS/other-bats.log` |
| E9 | `bats -f '^(T30\|T84\|T93\|T94) ' test/install-host.bats`, serial | WT | 0 (4/4) | 17:35:40 | `LOGS/install4.log` |

---

## Claim 1: "run the boundary self-probe and the mod check, record it verified live on a pass" (header), and "written ONLY by a passing self-probe and mod check on a container whose image bakes the hash of the manifest being blessed"

**Location:** `devcontainer-config/cc-isolated.sh:18-19`, `:74-76`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both `main` paths and the only writer of the receipt in the launcher; does not establish behaviour on a real container or stop a same-uid process writing the file by hand.
**Legibility-target:** for-orchestrator-synthesis

`--probe-only` runs `devcontainer up --remove-existing-container "${dc[@]}"`, `probe_boundary "$ws"`, `finish_probe "$ws" "${dc[@]}"` (`cc-isolated.sh:1012-1014`). The launch path calls `finish_probe "$ws" "${dc[@]}"` at `:1050`. `finish_probe` is the sole caller of the writer: `probe_mods "$@" || return 1`, then `if ! record_verified_live; then` (`:768-769`; excerpt ends inside `finish_probe`, which continues to `:775`, read).

**Evidence:** `devcontainer-config/cc-isolated.sh:131-133`, `:767-775`, `:1009-1050`; run E1, `LOGS/head-bats.log`

---

## Claim 2: "0 iff the blessed config has passed a live self-probe and mod check", and "Verified live: yes (this exact config has passed a live self-probe and mod check before)"

**Location:** `devcontainer-config/cc-isolated.sh:112`, `:119`, `:333`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers receipts from the old launcher, which ran no mod check, as well as new ones; does not establish that the Claude Code in a container now is the version that passed.
**Legibility-target:** for-orchestrator-synthesis

An old receipt cannot satisfy the new wording. The launcher is itself hashed (`echo "cc-isolated.sh"`, `:154`), so installing this change gives a new blessed hash. `is_verified_live` compares the two: `[ -n "$v" ] && [ "$v" = "$b" ]` (`:124`).

**Evidence:** `devcontainer-config/cc-isolated.sh:105-125`, `:146-169`, `:332-333`

---

## Claim 3: "Called by finish_probe once probe_boundary and probe_mods have passed … It writes the hash that was probed: a re-bless during the run may have changed the manifest."

**Location:** `devcontainer-config/cc-isolated.sh:127-130`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which hash is written and the re-bless case; "the blessed one" means the hash blessed when the launch started, not necessarily when the receipt is written.
**Legibility-target:** for-orchestrator-synthesis

The body is `printf '%s\n' "$CC_CONFIG_HASH" > "$(verified_path)"` (`:132`). `main` sets it once: `CC_CONFIG_HASH="$(blessed_hash)"` (`:957`). `probe_boundary` compares that same value: `[ "$have_hash" != "$want_hash" ]` (`:715`, part of a longer condition, read). The re-bless test passes on HEAD and fails on a364e5dd.

**Evidence:** `devcontainer-config/cc-isolated.sh:131-133`, `:713-721`, `:957`; runs E1 and E2

---

## Claim 4: "the self-probe must pass (including the node-run firewall probes and the mod check) before anything starts"

**Location:** `devcontainer-config/cc-isolated.sh:1003-1004`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both must pass before Claude Code starts and before the hash is recorded; does not establish the firewall probes' own behaviour.
**Legibility-target:** for-author

The effect is right. The wording puts the mod check inside the self-probe. Every other line keeps them apart, and the code comment says "Not part of probe_boundary" (`:743`). Precise version: "the self-probe (including the node-run firewall probes) and the mod check must pass".

**Evidence:** `devcontainer-config/cc-isolated.sh:742-743`, `:1000-1006`

---

## Claim 5: comments on `probe_boundary`, `probe_mods` and `finish_probe` ("Must pass before claude starts; finish_probe follows it"; "Not part of probe_boundary, whose failure makes main re-run init-firewall.sh"; "Judged by exit status, never by text")

**Location:** `devcontainer-config/cc-isolated.sh:614`, `:742-744`, `:766`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers order, argument passing, status-only branching and no firewall re-run after a mod refusal; the re-run on a `probe_boundary` failure is on the launch path only, since `--probe-only` just exits.
**Legibility-target:** for-orchestrator-synthesis

The re-run sits in `if ! probe_boundary "$ws"; then` (`:1031`), and `finish_probe` comes after that block (`:1050`). Branching is `if [ "$rc" -eq 0 ]` and `case "$rc" in` (`:750-751`). The tests with exits 1, 3, 4, 126 and 127 found launcher status 1, no `init-firewall` call and no session.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-775`, `:1031-1050`; run E1

---

## Claim 6: "this can take about 65 seconds, or your CC_MOD_CHECK_TIMEOUT"

**Location:** `devcontainer-config/cc-isolated.sh:748`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's limit; does not establish `devcontainer exec` overhead, the up-to-5-second kill grace on top of a custom limit, or that a value set only in the host shell counts (it does not: `devcontainer.json` does not forward it).
**Legibility-target:** for-orchestrator-synthesis

`LIMIT=${CC_MOD_CHECK_TIMEOUT:-60}` (`scripts/cc-mod-check.sh:45`), `left=$((LIMIT - SECONDS))` (`:91`) and `timeout --foreground -k 5 "$left"` (`:94`) give one shared deadline of 60 plus 5 seconds. With a limit of 2 and a stalled `claude`, the refusal came after 2 seconds.

**Evidence:** `scripts/cc-mod-check.sh:45`, `:89-102`; run E4, `LOGS/probe/refusals.log`

---

## Claim 7: "First do what a 'way forward' line above says."

**Location:** `devcontainer-config/cc-isolated.sh:756`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether such a line is printed for each exit status; does not judge the advice.
**Legibility-target:** for-author

Exits 3 and 4 do print one: `say "way forward: do not use this Claude Code …` (`cc-mod-check.sh:142`) and `say "way forward: run it once more; …` (`:51`). Exits 2, 126 and 127 do not, and other statuses come from outside the script. The E4 output for 2, 126 and 127 has this sentence with no such line above it. For 126 and 127 the headline carries the instruction instead ("run devcontainer-config/install.sh first"). For exit 2 the only pointer is the script's message about the bad timeout value. Precise version: "If a 'way forward' line is printed above, do that first."

**Evidence:** `devcontainer-config/cc-isolated.sh:751-758`, `scripts/cc-mod-check.sh:35`, `:46`, `:49-53`, `:142`; run E4

---

## Claim 8: "recreate the container (this ends any session running in it), which goes back to the image's own Claude Code"

**Location:** `devcontainer-config/cc-isolated.sh:756-757`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the printed command and where Claude Code is installed; does not establish the effect on a real container.
**Legibility-target:** for-orchestrator-synthesis

Execution required, and there is no Docker here. Static evidence agrees: the hint uses `devcontainer up --remove-existing-container` (`:604`). The install prefix is `/usr/local/share/npm-global` (`Dockerfile:382`), and the only volumes are `/commandhistory` and `/home/node/.claude` (`devcontainer.json:78-79`). So an npm self-update is lost on a recreate. The setup guide says the same. The rubric already accepts this as C8.

**Evidence:** `devcontainer-config/cc-isolated.sh:588-605`, `devcontainer-config/Dockerfile:382`, `:419`, `devcontainer-config/devcontainer.json:78-79`

---

## Claim 9a: "in the claude-workflows repo add "DISABLE_AUTOUPDATER": "1" to containerEnv in devcontainer-config/devcontainer.json, commit, and run devcontainer-config/install.sh (… "When the mod check fails")"

**Location:** `devcontainer-config/cc-isolated.sh:759-761`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file, the key, the need to commit, and the guide section; does not say here that the commit needs a `Live-verified:` trailer (the guide does), and the variable's effect is claim 9b.
**Legibility-target:** for-orchestrator-synthesis

`containerEnv` exists in that file and lacks the key today (paraphrased — no quote available because this is an absence in `devcontainer.json`). Installs take committed content only: "COMMITTED CONTENT ONLY" and `STAGED_COMMIT="$commit"` in `install.sh`'s `assemble` (excerpt ends inside `assemble`, read to its end). The edit changes the manifest, so the next launch recreates the container. The heading `### When the mod check fails` is at `guides/devcontainer-setup.md:399`.

**Evidence:** `devcontainer-config/install.sh:330-372`, `devcontainer-config/devcontainer.json:87`, `guides/devcontainer-setup.md:399`

---

## Claim 9b: that edit will "stop the updates"

**Location:** `devcontainer-config/cc-isolated.sh:759`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the repo uses this variable name consistently; does not establish that Claude Code honours it in a real container.
**Legibility-target:** for-orchestrator-synthesis

Execution required: it needs a real container and a released newer version. The check script and the guide use the same name (`DISABLE_AUTOUPDATER=1`, `cc-mod-check.sh:93`). Accepted in the rubric as C8.

**Evidence:** `scripts/cc-mod-check.sh:93`, `guides/devcontainer-setup.md:427`

---

## Claim 10: "ERROR: could not write … — not starting Claude Code", and the "Boundary self-probe and mod check passed (…)" and "Recorded config …" lines

**Location:** `devcontainer-config/cc-isolated.sh:770-774`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a failed write is reported on stderr, exits 1, starts no session and prints no "Recorded"; "Make it writable" would not by itself fix a directory at that path, which is the case the test uses.
**Legibility-target:** for-orchestrator-synthesis

The observer is the user, through `echo "ERROR: could not write $(verified_path) …" >&2` then `return 1` (`:770-771`). Under `set -euo pipefail` (`:83`), the bare call at `:1050` ends the launcher. All eight items in the "passed" line match the seven `probe_boundary` checks plus the mod check (paraphrased — no quote available because the checks span `:623-734`).

**Evidence:** `devcontainer-config/cc-isolated.sh:615-740`, `:767-775`; run E1

---

## Claim 11: untouched sentences that describe the receipt or the probe without the mod check

**Location:** `devcontainer-config/Dockerfile:496-499`
**Type:** Staleness / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `Dockerfile:496-499`, `cc-isolated.sh:104`, `:565-566`, `:598`, `install.sh:632-633` and `cc-verify.sh:322`; excludes the `scripts/cc-mod-check.sh` header, already deferred as A3 with a reason that still holds.
**Legibility-target:** for-orchestrator-synthesis

None would mislead anyone acting on it; each leaves out the second condition.
- `Dockerfile:497-498`: "a passing probe records this hash as "verified live"". A passing `probe_boundary` alone no longer records it. The brief puts this file out of scope.
- `cc-isolated.sh:104`: "which config passed a live probe".
- `cc-isolated.sh:565-566`: `rebuild_hint` is "printed by every "this container is not the one you blessed" error". It is now printed by a mod refusal too, which is a different error (as is the older firewall re-run failure at `:1045`).
- `cc-isolated.sh:598`: "re-probes, then launches".
- `install.sh:632-633`: "recreate the container from this config, probe it, and record it verified live on a pass".
- `cc-verify.sh:322`: "build, boot and self-probe the staged config".

**Evidence:** `devcontainer-config/Dockerfile:495-500`, `devcontainer-config/cc-isolated.sh:101-104`, `:565-566`, `:598`, `devcontainer-config/install.sh:632-634`, `devcontainer-config/cc-verify.sh:322-327`

---

## Claim 12: launch order and receipt in the usage guide ("Run the boundary self-probe, then the mod check … Passing both writes the hash to verified-live.sha256"; the `--probe-only` row)

**Location:** `guides/cc-isolated-usage.md:29`, `:91-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers order and what writes the receipt; does not re-check the untouched steps 1 to 5.
**Legibility-target:** for-orchestrator-synthesis

Same code as claim 1: `finish_probe` follows the last `probe_boundary` and precedes `devcontainer exec "${dc[@]}" claude` (`cc-isolated.sh:1050`, `:1058`). A test asserts that the check precedes the session.

**Evidence:** `devcontainer-config/cc-isolated.sh:1009-1058`; run E1

---

## Claim 13: "Every launch refuses to exec claude unless all of these pass", the "Mods refused" bullet, and the links to `#mods-do-not-load` and `#when-the-mod-check-fails`

**Location:** `guides/cc-isolated-usage.md:1032`, `:1056-1058`, `:1204`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the eight listed checks, "run last" and both anchors; does not cover a logged-in session, or an update after the check.
**Legibility-target:** for-orchestrator-synthesis

The headings exist: `## Mods do not load` (`guides/devcontainer-setup.md:196`) and `### When the mod check fails` (`:399`). A search for "seven checks", "seven things" or "seven probes" in `guides/`, `devcontainer-config/`, `test/` and `docs/decisions/` found no leftover count (paraphrased — no quote available because the claim covers absence of text).

**Evidence:** `guides/cc-isolated-usage.md:1030-1058`, `guides/devcontainer-setup.md:196`, `:399`; run E1

---

## Claim 14: "The receipt does not cover a Claude Code that updates itself later; the check at each launch does. `cc-isolated --list` shows both."

**Location:** `guides/cc-isolated-usage.md:1063-1065`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what `--list` prints and what "both" now refers to; the first sentence on its own is accurate.
**Legibility-target:** for-author

"Both" used to mean blessed and verified. The sentence added by this branch sits between, so "both" now reads as the receipt and the launch check. `--list` prints only `Blessed config $b — verified live: yes` or `NO` (`cc-isolated.sh:516-518`), and nothing about the launch check. Precise version: "`cc-isolated --list` shows the blessed hash and whether it is verified."

**Evidence:** `guides/cc-isolated-usage.md:1060-1066`, `devcontainer-config/cc-isolated.sh:512-522`

---

## Claim 15: launch order and "Mods do not load" in the setup guide ("The launcher runs the second check again before each session"; not covered: "a Claude Code that updates itself during a session, until the next launch")

**Location:** `guides/devcontainer-setup.md:54-57`, `:208-219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which of the two checks the launcher repeats and the stated gaps; does not re-check the claim about settings an organization sends.
**Legibility-target:** for-orchestrator-synthesis

The build's second check is the plain call `RUN /opt/claude-workflows/scripts/cc-mod-check.sh` (`Dockerfile:570`), and the launcher runs the same path with no argument (`cc-isolated.sh:749`). Nothing re-runs it after `claude` starts (`:1058-1069`, read).

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/cc-isolated.sh:749`, `:1050-1069`

---

## Claim 16: "The launcher checks these things at every start and refuses to exec `claude` if any fail", the runtime-half bullet, and the "self-probe + receipt" table row

**Location:** `guides/devcontainer-setup.md:225`, `:252-254`, `:279-282`, `:312`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list of eight, the receipt condition and what the receipt leaves out; "at every start" means every launcher start, not a `devcontainer exec` made without the launcher.
**Legibility-target:** for-orchestrator-synthesis

The seven checks are in `probe_boundary` and the eighth is in `finish_probe`. The receipt needs all of them, as in claim 1. Both the launch and the `--probe-only` tests pass.

**Evidence:** `devcontainer-config/cc-isolated.sh:615-775`; run E1

---

## Claim 17: exit table, rows 2, 3, 4 and "any other", and "The launcher makes the plain run, shows the status in its PROBE FAIL (mods) line, and itself exits 1"

**Location:** `guides/devcontainer-setup.md:401-411`, `:413`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row against the script's branches and the launcher's status; does not establish what the real devcontainer CLI prints or returns when it fails itself.
**Legibility-target:** for-orchestrator-synthesis

- Exit 2: `usage() { … exit 2; }` (`cc-mod-check.sh:35`), reached through a bad limit (`:46`). E4 showed `cc-mod-check.sh exit 2` in the launcher's line.
- Exit 3: the plain run ends in `exit 3` after "LOADED planted mods" (`:141-143`). With `--control` it follows "refused planted mods" (`:149-151`).
- Exit 4: `admitted, did not run` is set at `:131` and leaves through `unsure` (`:145`, `:153`). The other causes are at `:57-60`, `:84` and `:92-100`.
- Any other: the script has no other exit ("1 not used", `:16`), so another status comes from outside it.

**Evidence:** `scripts/cc-mod-check.sh:35-155`, `devcontainer-config/cc-isolated.sh:749-763`; runs E1, E4 and E5

---

## Claim 18: "126 or 127, from the launcher … The image lacks the script", and "the image lacks the check script (126 or 127: run install.sh)"

**Location:** `guides/devcontainer-setup.md:412`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the two statuses mean and the same wording at `guides/cc-isolated-usage.md:1204`; does not establish which status the real devcontainer CLI returns (C8).
**Legibility-target:** for-author

Status 127 fits. Status 126 means the script is there but cannot be executed: E4's non-executable case gave "cannot execute: Permission denied" and exit 126. The launcher's own line has it right: "the check script is missing or cannot run" (`cc-isolated.sh:753`). The remedy is the same. Precise version: "The image lacks the script, or cannot run it."

**Evidence:** `devcontainer-config/cc-isolated.sh:751-754`, `guides/cc-isolated-usage.md:1204`; run E4

---

## Claim 19: "set `CC_MOD_CHECK_TIMEOUT` (seconds) in front of the script on both `RUN` lines, and in `containerEnv` … for the check at launch"

**Location:** `guides/devcontainer-setup.md:417-420`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the script reads the variable from its own environment and that the two places are separate; does not establish that `containerEnv` reaches `devcontainer exec` in a real container.
**Legibility-target:** for-orchestrator-synthesis

Execution required, and there is no Docker here. Static evidence agrees. The script reads the variable (`cc-mod-check.sh:45`) before it clears the environment for `claude` with `env -i` (`:93`). A prefix on a `RUN` line lasts for that build step only. `containerEnv` is container-wide by its documented meaning. Accepted in the rubric as C8.

**Evidence:** `scripts/cc-mod-check.sh:45-46`, `:93`, `devcontainer-config/Dockerfile:563`, `:570`

---

## Claim 20: test header ("no test can ever reach a real container or the network") and stub comments ("any other path to it, or an argument, is "not found"")

**Location:** `test/cc-isolated-functions.bats:7-8`, `:1347-1353`, `:1362`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the devcontainer stub in `setup()`, the stub's match arms and the hermeticity lint; the lint calls itself "triage, not proof", and the full file was not run confined.
**Legibility-target:** for-orchestrator-synthesis

`setup()` writes a `devcontainer` stub and puts it first: `PATH="$TEST_TMPDIR/bin:$PATH"`. The stub's first arm is `*" /opt/claude-workflows/scripts/cc-mod-check.sh")`. Anything else that names the script falls to `*cc-mod-check*) echo "no such file" >&2; exit 127 ;;` (`:1363-1366`; excerpt ends inside the `case`, read to `:1381`).

**Evidence:** `test/cc-isolated-functions.bats:19-70`, `:1354-1384`; run E7, `LOGS/lint.log`

---

## Claim 21: comments on `mod_run`, `assert_mods_passed` and `assert_mods_refused`, and the test names other than the one in claim 22

**Location:** `test/cc-isolated-functions.bats:3468-3582`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each name and comment matches its assertions; does not cover real CLI behaviour.
**Legibility-target:** for-orchestrator-synthesis

"Once, by its full path, with no argument and no user switch" is held by a count of 1 and a whole-line `grep -Eq '^devcontainer exec … cc-mod-check\.sh$'`. "Nothing recorded, no firewall re-run and no session" is held by `[ ! -e "$(verified_path)" ]` and `if grep -E 'init-firewall| claude( |$)' "$DC_LOG"; then return 1; fi`. The renamed test asserts that no receipt and no mod-check call exist after `probe_boundary` alone, then calls `finish_probe`.

**Evidence:** `test/cc-isolated-functions.bats:1516-1532`, `:3468-3582`; run E1

---

## Claim 22: test name "mod check: --probe-only whose image lacks the script, or cannot run it, refuses"

**Location:** `test/cc-isolated-functions.bats:3556-3559`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which statuses the body exercises; both reach the same branch, so no untested behaviour is suspected.
**Legibility-target:** for-author

The body runs one case: `mod_run probe 126 "permission denied"`. That is "cannot run it". Nothing exercises "lacks the script" (127) on `--probe-only`; 127 is tested on a launch only. The launcher treats them alike: `126|127) why=…` (`cc-isolated.sh:753`). Either name it "whose image cannot run the script", or add the 127 case.

**Evidence:** `test/cc-isolated-functions.bats:3551-3559`, `devcontainer-config/cc-isolated.sh:753`

---

## Claim 23: the two newest tests fail on the old code (question from the brief)

**Location:** `test/cc-isolated-functions.bats:3561-3582`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the re-bless and unwritable-receipt tests against the launchers at a364e5dd and main; on main the first fails only because `finish_probe` does not exist (127).
**Legibility-target:** for-orchestrator-synthesis

On a364e5dd both fail for the intended reason. The re-bless test stops at line 3570, the receipt comparison, because the old writer was `blessed_hash > "$(verified_path)"`. The unwritable-receipt test stops at line 3579, the missing ERROR line; its status check on the line before passes, since the old code already refused. The other nine mod-check cases also fail there, on the reworded messages.

**Evidence:** runs E2 and E3, `LOGS/old-a364e5dd.log`, `LOGS/old-main.log`

---

## Claim 24: research doc, "Choices" and "Failure modes and their guards"

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:27-57`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each factual statement in both sections, including the size and the old "Recorded" behaviour; does not cover the rationale.
**Legibility-target:** for-orchestrator-synthesis

- Size: `git diff --numstat` gives 49 added and 14 removed for the launcher, so 35 net, as stated. The printed auto-update edit is three lines (`cc-isolated.sh:759-761`).
- Old behaviour: main's launch path called `probe_boundary` inside `if !`, where `set -e` is off, so a failed write went unnoticed. This holds for main's first probe on a launch, as the doc says.
- The design's "Pre-mortem" has four stories, and story 2 asks for the printed edit.
- The guards marked "tested" each have a test, listed in claim 21.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-775`, `docs/working/research-2026-12-22-mod-gap-design.md:230-237`; run E1

---

## Claim 25: research doc, "Invariants" and "Gotchas"

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:59-74`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three invariants, the `scan_vis` note and the three FP references; does not cover the reason given for the failure-pattern skip.
**Legibility-target:** for-orchestrator-synthesis

Only `finish_probe "$ws" "${dc[@]}"` was added after the last probe in `main`, so the exit scan and status code are untouched. The branch does not touch `devcontainer.json`, the Dockerfile or `scripts/` (paraphrased — no quote available because this is an empty `git diff --stat`). `scan_vis` is `tr -c '[:print:]\n' '?'` (`cc-exit-scan.sh:1131`), and E4 shows the three-byte `—` becoming `???`. FP-117, FP-162 and FP-201 exist and match their glosses.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1130-1132`, `docs/failure-patterns.md:259`, `:304`, `:343`; run E4

---

## Claim 26: research doc, "Checks run"

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:76-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the script's test file, the five other files, the lint and the confinement probe; the launcher's own test file was run only for the 14 selected cases, because this review's rules forbid the full run.
**Legibility-target:** for-orchestrator-synthesis

The five files that read the real launcher are `cc-first-open`, `cc-host-tool-sources`, `cc-push`, `cc-verify` and `hooks/live-verify-gate`. All passed (27, 9, 48, 15 and 45 tests), and `cc-mod-check.bats` passed 21. The lint exited 0. The confinement probe exited 3 with exactly the quoted first line.

I also ran two files that the doc does not claim. `init-firewall-rules` passed (102). `install-host` had 4 failures out of 105 under `--jobs 4` (T30, T84, T93, T94), and the same four passed when run serially. T84's output blames another test's process that was running at the same time. The branch changes nothing that file tests, so I read these as parallel-run interference, not a fault of the branch.

**Evidence:** runs E1, E5, E6, E7, E8 and E9; `LOGS/other-bats.log`, `LOGS/install4.log`

---

## Claim 27: research doc, the host command and "Expected near the end, in this order"

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:88-109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the order and wording of the launcher's lines, checked with a stubbed CLI; does not establish that a real host prints them, which is the live check this unit owes.
**Legibility-target:** for-orchestrator-synthesis

The four lines match the `echo` at `cc-isolated.sh:748`, the script's `refused all four planted mods ($SECONDS s)` (`cc-mod-check.sh:146`), and `cc-isolated.sh:773-774`. The "passed" line is shortened with `…` in the doc. The test asserts the same order. f54d2405 is the merge of `feat/cc-mod-check` and an ancestor of main.

**Evidence:** `devcontainer-config/cc-isolated.sh:748`, `:773-774`, `scripts/cc-mod-check.sh:146`; run E1

---

## Claim 28: the three commit messages (a364e5dd, c0831b45, 14a8b906)

**Location:** commits `a364e5dd`, `c0831b45`, `14a8b906`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sizes, described changes and references; "256 code lines" counts added plus removed lines outside `docs/`, and 48 of those are guide lines.
**Legibility-target:** for-orchestrator-synthesis

- a364e5dd: "grows by about 30 lines" is 40 added and 10 removed. A receipt that cannot be written did stop the launch, through `record_verified_live || return 1`.
- c0831b45: all five listed fixes are in its diff. 63 + 17 + 31 + 145 = 256.
- 14a8b906: at c0831b45 the two rows did say "at launch only", and `--probe-only` reaches the same code. The size is unchanged at 256. The script header is listed for the dev cycle in the research doc.
- "Nothing is recorded" means that no new receipt is written. An earlier one stays, as c0831b45's Notes say (accepted as C6).

**Evidence:** `git diff --numstat main...<commit> -- . ':!docs'` for each commit; `git show c0831b45:guides/devcontainer-setup.md` lines 412-413

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None new. The `scripts/cc-mod-check.sh:11` header is still stale, and its deferral (A3) still holds.

### Mostly Accurate
- **Claim 4** (`devcontainer-config/cc-isolated.sh:1003`): the NOTE puts the mod check inside the self-probe; name them as two.
- **Claim 7** (`devcontainer-config/cc-isolated.sh:756`): exits 2, 126, 127 and others print no "way forward" line; make the sentence conditional.
- **Claim 11** (`devcontainer-config/Dockerfile:496` and five other places): older sentences leave out the mod check; the Dockerfile is out of scope for this unit.
- **Claim 14** (`guides/cc-isolated-usage.md:1064`): "both" now points at the wrong pair, because of the sentence this branch added.
- **Claim 18** (`guides/devcontainer-setup.md:412`, `guides/cc-isolated-usage.md:1204`): 126 means "cannot run", not "lacks".
- **Claim 22** (`test/cc-isolated-functions.bats:3556`): the name says "lacks the script, or cannot run it"; only 126 is tested on `--probe-only`.

### Unverifiable
- **Claim 8** (`devcontainer-config/cc-isolated.sh:756`): needs a real container that has updated itself, then a recreate.
- **Claim 9b** (`devcontainer-config/cc-isolated.sh:759`): needs a real container with the variable set and a newer version released.
- **Claim 19** (`guides/devcontainer-setup.md:417`): needs a real container with the variable in `containerEnv`.

All three are covered by the accepted rubric item C8. The owed `--probe-only` run shows the pass case only, so it will not settle them.

## Goal-Alignment Note

- **Against the unit's goal:** the documentation matches the code on everything that decides whether a session starts. Any non-zero exit refuses with status 1, only exit 3 is worded as "a mod loaded", no new receipt is written, the firewall script is not re-run, and every refusal prints the rebuild command and the auto-update edit.
- **Blocking:** nothing in this report. All six "mostly accurate" items are wording. Claims 14 and 7 are the two a user is most likely to trip on.
- **Not shown here:** anything that needs Docker, and the full run of `test/cc-isolated-functions.bats`, which this pass was told not to do.
- **State left behind:** the worktree is unchanged and nothing I started is still running. My scratch dir holds the logs and two extracted copies of the repo.
