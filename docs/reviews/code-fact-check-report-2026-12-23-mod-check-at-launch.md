# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-mod-check-at-launch (branch feat/mod-check-at-launch)
**Scope:** `git diff main...HEAD`, docs/reviews/ left out
**Checked:** 2026-12-23
**Total claims checked:** 45
**Summary:** 28 verified, 9 mostly accurate, 3 stale, 0 incorrect, 5 unverifiable
**Commit:** 14a8b906
**Replication:** k=3

Merged from the -r1, -r2 and -r3 reports, most severe verdict wins. Evidence and run names (E1, `$S/head.log` ...) are those of the report named in each claim's "Evidence taken from" line; its header has the table of runs. The pass 1 report is in commit 14a8b906.

## Claim 1: "recreate WS's container from the blessed config, run the boundary self-probe and the mod check, record it verified live on a pass"

**Location:** `devcontainer-config/cc-isolated.sh:17-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of steps on `--probe-only` with a stubbed CLI; does not establish what a real container does.
**Replicate verdicts:** r1=Verified (claim 1) · r2=Verified (claim 2) · r3=Verified (claim 1)
**Replicate annotations:** r2: "Covers both callers of `finish_probe` and the only write to the receipt; does not establish behavior with a real container, or that an earlier receipt goes away after a refusal (it stays, accepted as rubric C6)." · r3: "Covers both `main` paths and the only writer of the receipt in the launcher; does not establish behaviour on a real container or stop a same-uid process writing the file by hand."
**Evidence taken from:** r1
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
**Replicate verdicts:** r1=Verified (claim 2) · r2=Verified (claim 5) · r3=Verified (claim 2)
**Replicate annotations:** r2: "Covers receipts written by the old launcher as well as the new one; does not establish the opposite line's "Nothing has run this config" (`:335`, untouched, limited in the way claim 3 describes)." · r3: "Covers receipts from the old launcher, which ran no mod check, as well as new ones; does not establish that the Claude Code in a container now is the version that passed."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

`record_verified_live` has one caller, after the check: `probe_mods "$@" || return 1` then `if ! record_verified_live; then` (`cc-isolated.sh:768-769`). A receipt from before this change cannot satisfy the "yes" line, because the launcher is itself hashed: `echo "cc-isolated.sh"` (`cc-isolated.sh:154`, in `enforcement_files`). Installing this version therefore changes the config hash. Moving the write ahead of the check makes seven refusal tests fail, plus the unwritable-receipt test (E8, `receiptfirst`).

**Evidence:** `devcontainer-config/cc-isolated.sh:120-133`, `:146-169`, `:767-775`, E1, E8

---

## Claim 3: "0 iff the blessed config has passed a live self-probe and mod check."

**Location:** `devcontainer-config/cc-isolated.sh:119`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both directions of "iff" for the receipt functions; does not establish that a passing config still passes today.
**Replicate verdicts:** r1=Verified (claim 2) · r2=Mostly accurate (claim 3) · r3=Verified (claim 2)
**Replicate annotations:** r1: "Covers every writer of the receipt in the launcher, and receipts left by the older launcher; does not establish that a hand-edited receipt would be noticed." · r3: "Covers receipts from the old launcher, which ran no mod check, as well as new ones; does not establish that the Claude Code in a container now is the version that passed."
**Evidence taken from:** r2
**Legibility-target:** for-author

"Returns 0 only if it passed" holds. The reverse does not: the receipt holds one hash, and `>` at `:132` overwrites it. In the run, X passed, Y passed, and going back to X returned 1: `back to X, which passed earlier: 1`. Precise version: "0 iff the last config recorded as passed is the blessed one". The imprecision is older than this branch, which edited the line, and it errs on the safe side: the check says NO and probes again.

**Evidence:** `devcontainer-config/cc-isolated.sh:113-133`, `$S/slot.log`

---

## Claim 4: "Called by finish_probe once probe_boundary and probe_mods have passed. … It writes the hash that was probed: a re-bless during the run may have changed the manifest."

**Location:** `devcontainer-config/cc-isolated.sh:127-130`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which hash is written and who calls the function; "the blessed one" is the hash read at the start of the run, not at the time of writing.
**Replicate verdicts:** r1=Verified (claim 3) · r2=Verified (claim 4) · r3=Verified (claim 3)
**Replicate annotations:** r2: "Covers the caller, the hash written and the re-bless case; does not establish that a container's baked hash is truthful, which rests on the image build." · r3: "Covers which hash is written and the re-bless case; "the blessed one" means the hash blessed when the launch started, not necessarily when the receipt is written."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

The function writes `printf '%s\n' "$CC_CONFIG_HASH" > "$(verified_path)"` (`:132`). `main` sets that value once, `CC_CONFIG_HASH="$(blessed_hash)"` (`:957`), and `probe_boundary` compares the container against it: `if [ -z "$want_hash" ] || [ "$have_hash" != "$want_hash" ]` (`:715`). The re-bless test passes at HEAD and fails on the a364e5dd launcher.

**Evidence:** `devcontainer-config/cc-isolated.sh:131-133`, `:713-721`, `:957`, E1, E3

---

## Claim 5: "Not part of probe_boundary, whose failure makes main re-run init-firewall.sh. … Judged by exit status, never by text."; "finish_probe follows it"; "After a passing probe_boundary, on a launch and on --probe-only."

**Location:** `devcontainer-config/cc-isolated.sh:742-744` (also :614, :766)
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both call sites and the branch on status; `main` re-runs the firewall script on the launch path only, not on `--probe-only`.
**Replicate verdicts:** r1=Verified (claim 4) · r2=Verified (claim 6) · r3=Verified (claim 5)
**Replicate annotations:** r2: "Covers the call structure, the absence of a firewall re-run and the exit-status test; does not establish that Claude Code really updates itself in the container." · r3: "Covers order, argument passing, status-only branching and no firewall re-run after a mod refusal; the re-run on a `probe_boundary` failure is on the launch path only, since `--probe-only` just exits."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

The re-run sits inside `if ! probe_boundary "$ws"; then` (`:1031`). `finish_probe "$ws" "${dc[@]}"` comes after that block (`:1050`) and on the probe path (`:1014`). The status is taken with `|| rc=$?` (`:749`). A passing line with exit 1 is refused (E1, test 7), and no refusal test logs an `init-firewall` call.

**Evidence:** `devcontainer-config/cc-isolated.sh:742-775`, `:1009-1050`, E1

---

## Claim 6: "this can take about 65 seconds, or your CC_MOD_CHECK_TIMEOUT"

**Location:** `devcontainer-config/cc-isolated.sh:748`
**Type:** Performance / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's own upper limit; does not establish the time `devcontainer exec` adds, or that the variable reaches the script (claim 21).
**Replicate verdicts:** r1=Verified (claim 5) · r2=Mostly accurate (claim 7) · r3=Verified (claim 6)
**Replicate annotations:** r1: "Covers the script's own upper limit; does not cover time added by `devcontainer exec`. With a custom limit the true maximum is that limit plus 5 seconds, and the variable counts only if set inside the container (Claim 22), not in the host shell." · r3: "Covers the script's limit; does not establish `devcontainer exec` overhead, the up-to-5-second kill grace on top of a custom limit, or that a value set only in the host shell counts (it does not: `devcontainer.json` does not forward it)."
**Evidence taken from:** r2
**Legibility-target:** for-author

The default half is right: `LIMIT=${CC_MOD_CHECK_TIMEOUT:-60}` plus `timeout --foreground -k 5 "$left"` gives 65. The second half leaves out the same 5 seconds: with a limit of 2 and a stalled `claude`, the script took 7.075 s. Precise version: "your CC_MOD_CHECK_TIMEOUT plus 5". Also, "your" means the value set in `containerEnv`: the launcher does not forward a value from the host shell (paraphrased — no quote available because the claim is about absent code; the variable appears in the launcher only in this message).

**Evidence:** `scripts/cc-mod-check.sh` (`LIMIT=`, `run()`), `devcontainer-config/cc-isolated.sh:748-749`, `$S/script.log`

---

## Claim 7: each refusal prints `PROBE FAIL (mods)`, the reason, "cc-mod-check.sh exit N" and "Mod check FAILED — not starting Claude Code."; only exit 3 is called "a mod loaded"; the launcher exits 1

**Location:** `devcontainer-config/cc-isolated.sh:751-763`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers statuses 1, 3, 4, 126 and 127 from a stub; status 2 was only read, and takes the default "could not tell" wording.
**Replicate verdicts:** r1=Verified (claim 6) · r2=Verified (claim 8a) · r3=Verified (claim 5)
**Replicate annotations:** r2: "Covers the wording and order for exits 1, 2, 3, 4, 126 and 127; does not establish that every refusal has such a line (exits 2, 126 and 127 print none, and the reader goes on to the recreate)." · r3: "Covers order, argument passing, status-only branching and no firewall re-run after a mod refusal; the re-run on a `probe_boundary` failure is on the launch path only, since `--probe-only` just exits."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

`3) why="a mod loaded" ;;` is the only arm with that wording (`:752`), and the function ends `return 1` (`:763`). Returning the script's own status through both functions makes six tests fail (E9). The rebuild command and the auto-update edit are printed unconditionally (`:756-761`).

**Evidence:** `devcontainer-config/cc-isolated.sh:745-764`, E1, E9, E10

---

## Claim 8: "First do what a 'way forward' line above says."

**Location:** `devcontainer-config/cc-isolated.sh:756`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which statuses print such a line; does not judge the advice.
**Replicate verdicts:** r1=Mostly accurate (claim 7a) · r2=Verified (claim 8a) · r3=Mostly accurate (claim 7)
**Replicate annotations:** r2: "Covers the wording and order for exits 1, 2, 3, 4, 126 and 127; does not establish that every refusal has such a line (exits 2, 126 and 127 print none, and the reader goes on to the recreate)." · r3: "Covers whether such a line is printed for each exit status; does not judge the advice."
**Evidence taken from:** r1
**Legibility-target:** for-author

The script prints a "way forward" line on exits 3 and 4 only (`scripts/cc-mod-check.sh:51`, `:142`, `:150`). On exit 2 it prints a usage line, and on 1, 126, 127 or any other status there is no script line, so the sentence points at nothing (E7 shows exit 2 without one). For 126 and 127 the headline carries its own first step.

There is also a small conflict. For `admitted, did not run`, the script's line is `way forward: run it once more; if it fails again, see $GUIDE` (`:51`). The guide says to launch again "unless the line says `admitted, did not run`" (`guides/devcontainer-setup.md:417`).

Precise version: "If a 'way forward' line is shown above, do that first."

**Evidence:** `scripts/cc-mod-check.sh:35`, `:49-53`, `:139-155`, `guides/devcontainer-setup.md:417`, E6, E7

---

## Claim 9: "recreate the container (this ends any session running in it), which goes back to the image's own Claude Code"

**Location:** `devcontainer-config/cc-isolated.sh:756-757`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the config implies; does not establish the effect on a real container.
**Replicate verdicts:** r1=Unverifiable (claim 7b) · r2=Unverifiable (claim 8b) · r3=Unverifiable (claim 8)
**Replicate annotations:** r2: "Covers consistency with the configuration; does not establish what a recreate does on a host." · r3: "Covers the printed command and where Claude Code is installed; does not establish the effect on a real container."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

Execution is required and there is no Docker here. The static evidence agrees. Claude Code is installed in the image's npm prefix, `ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global` (`devcontainer-config/Dockerfile:382`). The only volumes are `/commandhistory` and `/home/node/.claude` (`devcontainer.json:77-80`), so an update in that prefix would be lost on a recreate. Already acknowledged as rubric C8.

**Evidence:** `devcontainer-config/Dockerfile:382`, `:419`, `devcontainer-config/devcontainer.json:77-80`

---

## Claim 10: "in the claude-workflows repo add "DISABLE_AUTOUPDATER": "1" to containerEnv in devcontainer-config/devcontainer.json, commit, and run devcontainer-config/install.sh"

**Location:** `devcontainer-config/cc-isolated.sh:759-761`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the key, the file, the need to commit and the guide section exist; does not establish that the setting stops updates (8b).
**Replicate verdicts:** r1=Verified (claim 8a) · r2=Verified (claim 9a) · r3=Verified (claim 9a)
**Replicate annotations:** r2: "Covers the file, the key, the need to commit, the guide heading, and that the next launch picks the edit up; does not establish the variable's effect (9b)." · r3: "Covers the file, the key, the need to commit, and the guide section; does not say here that the commit needs a `Live-verified:` trailer (the guide does), and the variable's effect is claim 9b."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

`"containerEnv": {` exists (`devcontainer.json:82`). The commit step is needed, because install.sh stages committed content: "Both targets install COMMITTED content (HEAD, via git archive)" (`install.sh:57`), carried out by `extract_commit "$STAGED_COMMIT" "$stage" "${dc_paths[@]}"` (`:513`). `devcontainer.json` is hashed (`cc-isolated.sh:149`), so the next launch recreates the container.

**Evidence:** `devcontainer-config/devcontainer.json:82`, `devcontainer-config/install.sh:57`, `:513`, `guides/devcontainer-setup.md:399`

---

## Claim 11: that edit will "stop the updates"

**Location:** `devcontainer-config/cc-isolated.sh:759`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the repo uses the variable for this purpose; does not establish its effect in a container session.
**Replicate verdicts:** r1=Unverifiable (claim 8b) · r2=Unverifiable (claim 9b) · r3=Unverifiable (claim 9b)
**Replicate annotations:** r2: "Covers nothing beyond consistent use in the repo; does not establish Claude Code's behavior with the variable." · r3: "Covers that the repo uses this variable name consistently; does not establish that Claude Code honours it in a real container."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

It needs a live container session with an update available. The check script passes the same variable, `DISABLE_AUTOUPDATER=1` (`scripts/cc-mod-check.sh:93`). Rubric C8 already lists this.

**Evidence:** `scripts/cc-mod-check.sh:93`, `guides/devcontainer-setup.md:427`

---

## Claim 12: 126 or 127 means "the check script is missing or cannot run"; guides: "The image lacks the script. Run install.sh, then launch again."

**Location:** `devcontainer-config/cc-isolated.sh:753` (also `guides/devcontainer-setup.md:412`, `guides/cc-isolated-usage.md:1204`)
**Type:** Error-handling
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the launcher's mapping of the two statuses; does not establish that the real devcontainer CLI passes them on for a missing or non-executable file.
**Replicate verdicts:** r1=Unverifiable (claim 9) · r2=Verified (claim 10) · r3=—
**Replicate annotations:** r2: "Covers the mapping of 126 and 127 to this text and that `install.sh` ships `scripts/`; does not establish that the real devcontainer CLI returns 126 or 127 (rubric C8; any other status still refuses)."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

It needs a real CLI and container. The launcher's side is right: `126|127) why="the check script is missing or cannot run: …"` (`:753`), tested with a stub. The script never exits 126 or 127 itself; it turns those from `claude` into exit 4 (`scripts/cc-mod-check.sh:98`). If the CLI returned something else, the launch would still be refused, with the "could not tell" wording. Rubric C8.

**Evidence:** `devcontainer-config/cc-isolated.sh:751-755`, `scripts/cc-mod-check.sh:96-99`, `devcontainer-config/Dockerfile:536`

---

## Claim 13: "126 or 127, from the launcher … The image lacks the script."

**Location:** `guides/devcontainer-setup.md:412`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the meaning column for the two statuses; does not establish the real CLI's statuses.
**Replicate verdicts:** r1=Unverifiable (claim 9) · r2=Mostly accurate (claim 20) · r3=Mostly accurate (claim 18)
**Replicate annotations:** r1: "Covers the launcher's mapping of the two statuses; does not establish that the real devcontainer CLI passes them on for a missing or non-executable file." · r3: "Covers what the two statuses mean and the same wording at `guides/cc-isolated-usage.md:1204`; does not establish which status the real devcontainer CLI returns (C8)."
**Evidence taken from:** r2
**Legibility-target:** for-author

"Lacks" fits 127. 126 means that the script is there but cannot be run, which the launcher's own text covers with `missing or cannot run` (`cc-isolated.sh:753`). Precise version: "The image lacks the script, or cannot run it." The remedy is the same. The row at `guides/cc-isolated-usage.md:1204` has the same shorthand.

**Evidence:** `guides/devcontainer-setup.md:412`, `devcontainer-config/cc-isolated.sh:753`

---

## Claim 14: "ERROR: could not write … — not starting Claude Code. Make it writable, then rerun."

**Location:** `devcontainer-config/cc-isolated.sh:770`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a receipt path that is a directory; does not cover a full disk or a write that fails partway.
**Replicate verdicts:** r1=Verified (claim 10) · r2=Verified (claim 11) · r3=Verified (claim 10)
**Replicate annotations:** r2: "Covers both call sites and the case of a directory at the receipt path; does not establish other write failures, such as a full disk." · r3: "Covers that a failed write is reported on stderr, exits 1, starts no session and prints no "Recorded"; "Make it writable" would not by itself fix a directory at that path, which is the case the test uses."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

The failure is seen by `if ! record_verified_live; then`, which prints the line and returns 1 (`:769-772`). Test 11 checks the message, exit 1, no "Recorded config" line and no `claude` call.

**Evidence:** `devcontainer-config/cc-isolated.sh:767-775`, `test/cc-isolated-functions.bats:3575`, E1

---

## Claim 15: "Boundary self-probe and mod check passed (… · config H · firewall complete · mods refused)." and "Recorded config H as verified live in PATH."

**Location:** `devcontainer-config/cc-isolated.sh:773-774`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each named item has a passing check behind it and that the write came first; "mods refused" means the four planted mods, logged out.
**Replicate verdicts:** r1=Verified (claim 11) · r2=Verified (claim 11) · r3=Verified (claim 10)
**Replicate annotations:** r2: "Covers both call sites and the case of a directory at the receipt path; does not establish other write failures, such as a full disk." · r3: "Covers that a failed write is reported on stderr, exits 1, starts no session and prints no "Recorded"; "Make it writable" would not by itself fix a directory at that path, which is the case the test uses."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

The seven boundary items match the seven checks in `probe_boundary` (paraphrased — no quote available because the checks span `:628-734`). Both lines come after the successful write at `:769`.

**Evidence:** `devcontainer-config/cc-isolated.sh:615-740`, `:767-775`, E1, E10

---

## Claim 16: "the self-probe must pass (including the node-run firewall probes and the mod check) before anything starts"

**Location:** `devcontainer-config/cc-isolated.sh:1003-1004`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both must pass before Claude Code starts and before the hash is recorded; does not establish the firewall probes' own behaviour.
**Replicate verdicts:** r1=Verified (claim 12) · r2=Verified (claim 12) · r3=Mostly accurate (claim 4)
**Replicate annotations:** r1: "Covers the order of check, receipt and session; the NOTE counts the mod check as part of "the self-probe", where other lines name the two separately." · r2: "Covers what must pass and what is recorded; does not establish a strict reading of the wording, since the mod check sits beside the self-probe, not inside it."
**Evidence taken from:** r3
**Legibility-target:** for-author

The effect is right. The wording puts the mod check inside the self-probe. Every other line keeps them apart, and the code comment says "Not part of probe_boundary" (`:743`). Precise version: "the self-probe (including the node-run firewall probes) and the mod check must pass".

**Evidence:** `devcontainer-config/cc-isolated.sh:742-743`, `:1000-1006`

---

## Claim 17: "Run the boundary self-probe, then the mod check … Passing both writes the hash to `verified-live.sha256` next to the manifest."

**Location:** `guides/cc-isolated-usage.md:91-92` (and the table row at :29)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers order, file name and place; steps 1 to 5 and 7 are unchanged and were not checked again.
**Replicate verdicts:** r1=Verified (claim 13) · r2=Verified (claim 13) · r3=Verified (claim 12)
**Replicate annotations:** r2: "Covers steps 6 and 7 of the launch order and the table row; does not establish the untouched steps 1 to 5." · r3: "Covers order and what writes the receipt; does not re-check the untouched steps 1 to 5."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

`echo "$(config_dir)/verified-live.sha256"` and `echo "$(config_dir)/manifest.sha256"` share a directory (`cc-isolated.sh:94`, `:98`). For the order see Claims 1 and 4.

**Evidence:** `devcontainer-config/cc-isolated.sh:93-99`, `:1031-1050`, E1

---

## Claim 18: "Every launch refuses to `exec claude` unless all of these pass"; "Mods refused — the mod check, run last: … even if it has updated itself since the image was built"

**Location:** `guides/cc-isolated-usage.md:1032`, `:1056-1058`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers launches through `cc-isolated`; does not cover a session started with `devcontainer exec` directly, logged-in feature flags, or an update after the check.
**Replicate verdicts:** r1=Verified (claim 14) · r2=Verified (claim 14) · r3=Verified (claim 13)
**Replicate annotations:** r2: "Covers the gate, the order and the anchor; does not establish coverage of a logged-in session, or of an update that lands between the check and the session's start." · r3: "Covers the eight listed checks, "run last" and both anchors; does not cover a logged-in session, or an update after the check."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

`finish_probe` on the launch path is unconditional (`cc-isolated.sh:1050`), and an existing receipt does not skip it. The script runs the `claude` on `PATH` at that moment (`scripts/cc-mod-check.sh:93-94`).

**Evidence:** `devcontainer-config/cc-isolated.sh:1031-1058`, `scripts/cc-mod-check.sh:89-108`, E1

---

## Claim 19: "The receipt does not cover a Claude Code that updates itself later; the check at each launch does. `cc-isolated --list` shows both."

**Location:** `guides/cc-isolated-usage.md:1063-1065`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what `--list` prints and what "both" now refers to; the first sentence on its own is accurate.
**Replicate verdicts:** r1=Verified (claim 15) · r2=Verified (claim 14) · r3=Mostly accurate (claim 14)
**Replicate annotations:** r1: "As Claims 2 and 14; an earlier receipt stays after a later refusal (rubric C6, accepted)." · r2: "Covers the gate, the order and the anchor; does not establish coverage of a logged-in session, or of an update that lands between the check and the session's start."
**Evidence taken from:** r3
**Legibility-target:** for-author

"Both" used to mean blessed and verified. The sentence added by this branch sits between, so "both" now reads as the receipt and the launch check. `--list` prints only `Blessed config $b — verified live: yes` or `NO` (`cc-isolated.sh:516-518`), and nothing about the launch check. Precise version: "`cc-isolated --list` shows the blessed hash and whether it is verified."

**Evidence:** `guides/cc-isolated-usage.md:1060-1066`, `devcontainer-config/cc-isolated.sh:512-522`

---

## Claim 20: "The Claude Code in the container let a planted mod in (exit 3), the check could not tell (other exits), or the image lacks the check script (126 or 127…). The message prints the script's own lines, the rebuild command, and the edit…"

**Location:** `guides/cc-isolated-usage.md:1204`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit-to-meaning map and the message's contents; what the real CLI returns for 126 and 127 is Claim 9.
**Replicate verdicts:** r1=Mostly accurate (claim 16) · r2=Verified (claim 15) · r3=Verified (claim 13)
**Replicate annotations:** r2: "Covers the exit split and the message contents listed; does not establish the live CLI's 126 and 127." · r3: "Covers the eight listed checks, "run last" and both anchors; does not cover a logged-in session, or an update after the check."
**Evidence taken from:** r1
**Legibility-target:** for-author

The message contents are right (E10). "Let a planted mod in" also fits one kind of exit 4: `admitted) odd+=" $m(admitted, did not run)"` (`scripts/cc-mod-check.sh:131`). The other guide says of that case "Claude Code let the mod in" (`guides/devcontainer-setup.md:409`). Precise version: "a planted mod loaded (exit 3)". The row links to the full table, so the effect is small.

**Evidence:** `scripts/cc-mod-check.sh:122-146`, `guides/devcontainer-setup.md:409`, E1, E10

---

## Claim 21: "boundary self-probe → mod check → `devcontainer exec claude`"; "The launcher checks these things at every start and refuses to exec `claude` if any fail"; "Mods refused: run last"

**Location:** `guides/devcontainer-setup.md:57`, `:225`, `:252`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers order and refusal; the eight bullets match the seven boundary checks plus the mod check.
**Replicate verdicts:** r1=Verified (claim 17) · r2=Verified (claim 17) · r3=Verified (claim 16)
**Replicate annotations:** r2: "Covers the list against `probe_boundary` plus `probe_mods` and what the receipt proves; does not establish "whether it has ever passed" (`:282`, untouched, limited in the way claim 3 describes)." · r3: "Covers the list of eight, the receipt condition and what the receipt leaves out; "at every start" means every launcher start, not a `devcontainer exec` made without the launcher."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

Same code as Claims 4 and 14: `probe_boundary` at `:1031`, `finish_probe` at `:1050`, `claude` at `:1058` of `cc-isolated.sh`. Test 1 checks that the check comes before the session.

**Evidence:** `devcontainer-config/cc-isolated.sh:1031-1058`, `test/cc-isolated-functions.bats:3510`, E1

---

## Claim 22: "The launcher runs the second check again before each session"; not covered: "a logged-in session … and a Claude Code that updates itself during a session, until the next launch"

**Location:** `guides/devcontainer-setup.md:210-214`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which of the build's two checks is repeated and that it is logged out; does not test a logged-in session.
**Replicate verdicts:** r1=Verified (claim 18) · r2=Verified (claim 16) · r3=Verified (claim 15)
**Replicate annotations:** r2: "Covers which of the two build checks is repeated and when; does not establish sessions started by `devcontainer exec` without the launcher." · r3: "Covers which of the two checks the launcher repeats and the stated gaps; does not re-check the claim about settings an organization sends."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

The build's second check has no argument, `RUN /opt/claude-workflows/scripts/cc-mod-check.sh` (`Dockerfile:570`), and so does the launcher's (`cc-isolated.sh:749`). The script starts `claude` under `env -i` with a temp `HOME` and `CLAUDE_CONFIG_DIR` (`scripts/cc-mod-check.sh:93`), so no login reaches it.

**Evidence:** `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/cc-isolated.sh:749`, `scripts/cc-mod-check.sh:93-94`, E1

---

## Claim 23: the receipt is written "only when the self-probe and the mod check pass on a container that carries that hash and whose `init-firewall.sh` reached its completion marker"; layer table: "booted with the firewall complete and refused planted mods … (each launch checks that again)"

**Location:** `guides/devcontainer-setup.md:279-281`, `:312`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three conditions before the write; not the firewall's real behaviour.
**Replicate verdicts:** r1=Verified (claim 19) · r2=Verified (claim 17) · r3=Verified (claim 16)
**Replicate annotations:** r2: "Covers the list against `probe_boundary` plus `probe_mods` and what the receipt proves; does not establish "whether it has ever passed" (`:282`, untouched, limited in the way claim 3 describes)." · r3: "Covers the list of eight, the receipt condition and what the receipt leaves out; "at every start" means every launcher start, not a `devcontainer exec` made without the launcher."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

The marker test is `test -f /run/cc-firewall/complete` (`cc-isolated.sh:728`), the hash test is at `:715`, and any failure returns 1 (`:736-739`) before `finish_probe`. E2 passes the cases for a wrong hash and a missing marker.

**Evidence:** `devcontainer-config/cc-isolated.sh:709-740`, `:767-775`, E1, E2

---

## Claim 24: "The launcher makes the plain run, shows the status in its `PROBE FAIL (mods)` line, and itself exits 1", and the exit table's rows for 2, 3 and 4

**Location:** `guides/devcontainer-setup.md:401-411`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row against the script and the launcher; does not diagnose why a real version would give each status.
**Replicate verdicts:** r1=Verified (claim 20) · r2=Verified (claim 18) · r3=Verified (claim 17)
**Replicate annotations:** r2: "Covers statuses 1, 2, 3, 4, 126 and 127; does not establish removal of an earlier receipt (rubric C6)." · r3: "Covers each row against the script's branches and the launcher's status; does not establish what the real devcontainer CLI prints or returns when it fails itself."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

Row 2 matches `usage()` (`scripts/cc-mod-check.sh:35`) and its callers at `:38-46`; a bad `CC_MOD_CHECK_TIMEOUT` gives exit 2 (E7). Row 3 matches `LOADED planted mods` (`:141`) and the `--control` text `refused planted mods` (`:149`). Row 4 matches `unsure()` (`:49-53`) and its callers. The repo's 21 tests of the script pass (E11).

**Evidence:** `scripts/cc-mod-check.sh:35-53`, `:89-155`, `devcontainer-config/cc-isolated.sh:749-763`, E1, E7, E11

---

## Claim 25: "The launcher makes the plain run, shows the status in its `PROBE FAIL (mods)` line, and itself exits 1", and the exit table's rows for 2, 3 and 4

**Location:** `guides/devcontainer-setup.md:401-411`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row against the script and the launcher; does not diagnose why a real version would give each status.
**Replicate verdicts:** r1=Verified (claim 20) · r2=Verified (claim 19) · r3=Verified (claim 17)
**Replicate annotations:** r2: "Covers the rows against the script's exits and the launcher's wording; does not establish which other statuses the real CLI can return, or that launching again clears them." · r3: "Covers each row against the script's branches and the launcher's status; does not establish what the real devcontainer CLI prints or returns when it fails itself."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

Row 2 matches `usage()` (`scripts/cc-mod-check.sh:35`) and its callers at `:38-46`; a bad `CC_MOD_CHECK_TIMEOUT` gives exit 2 (E7). Row 3 matches `LOADED planted mods` (`:141`) and the `--control` text `refused planted mods` (`:149`). Row 4 matches `unsure()` (`:49-53`) and its callers. The repo's 21 tests of the script pass (E11).

**Evidence:** `scripts/cc-mod-check.sh:35-53`, `:89-155`, `devcontainer-config/cc-isolated.sh:749-763`, E1, E7, E11

---

## Claim 26: "any other, from the launcher | whatever `devcontainer exec` printed | The check did not finish. Launch again."

**Location:** `guides/devcontainer-setup.md:413`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the script itself exits only 0, 2, 3 or 4 and that the launcher prints the captured output; does not establish which statuses the real CLI returns, or that a relaunch helps.
**Replicate verdicts:** r1=Verified (claim 21) · r2=Verified (claim 19) · r3=Verified (claim 17)
**Replicate annotations:** r2: "Covers the rows against the script's exits and the launcher's wording; does not establish which other statuses the real CLI can return, or that launching again clears them." · r3: "Covers each row against the script's branches and the launcher's status; does not establish what the real devcontainer CLI prints or returns when it fails itself."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

The script's header says "1 not used" (`scripts/cc-mod-check.sh:16`), and its exits are at `:35`, `:42`, `:52`, `:143`, `:151` and the final `say` lines. The launcher prints `"$out"` through `scan_vis` (`cc-isolated.sh:755`). "From the launcher" is right for both paths.

**Evidence:** `scripts/cc-mod-check.sh:15-19`, `devcontainer-config/cc-isolated.sh:749-755`, E1 (status 1)

---

## Claim 27: set `CC_MOD_CHECK_TIMEOUT` "in front of the script on both `RUN` lines, and in `containerEnv` … for the check at launch"

**Location:** `guides/devcontainer-setup.md:417-420`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the script reads the variable from its environment; does not establish that `containerEnv` reaches it through `devcontainer exec`.
**Replicate verdicts:** r1=Unverifiable (claim 22) · r2=Unverifiable (claim 21) · r3=Unverifiable (claim 19)
**Replicate annotations:** r2: "Covers that both `RUN` lines exist and that the script reads the variable; does not establish that `containerEnv` reaches a command run by `devcontainer exec`, which carries the verdict." · r3: "Covers that the script reads the variable from its own environment and that the two places are separate; does not establish that `containerEnv` reaches `devcontainer exec` in a real container."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

It needs a real container. The script reads the variable before it cleans the environment for `claude` (`:45` and `:93`). `probe_boundary` already relies on a `containerEnv` value being visible to `devcontainer exec`: `[ "${CC_PROJECT_ID:-}" = "$1" ]` (`cc-isolated.sh:674`). That a value on a `RUN` line does not persist is ordinary Dockerfile behaviour. Rubric C8.

**Evidence:** `scripts/cc-mod-check.sh:45`, `:93`, `devcontainer-config/cc-isolated.sh:672-680`, `devcontainer-config/devcontainer.json:82-87`

---

## Claim 28: the new links and "see the next section" pointers resolve

**Location:** `guides/devcontainer-setup.md:219`, `:252`, `:394`; `guides/cc-isolated-usage.md:1058`, `:1204`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the anchors this branch adds or relies on; not other links in the guides.
**Replicate verdicts:** r1=Verified (claim 23) · r2=Verified (claim 14) · r3=Verified (claim 13)
**Replicate annotations:** r2: "Covers the gate, the order and the anchor; does not establish coverage of a logged-in session, or of an update that lands between the check and the session's start." · r3: "Covers the eight listed checks, "run last" and both anchors; does not cover a logged-in session, or an update after the check."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

`## Mods do not load` (`devcontainer-setup.md:196`) and `### When the mod check fails` (`:399`) exist and give the anchors used. The latter directly follows the "Reading a failure" list.

**Evidence:** `guides/devcontainer-setup.md:196`, `:399`

---

## Claim 29: "The devcontainer CLI is stubbed here, so no test can ever reach a real container or the network. What a real container does is checked by hand per guides/devcontainer-setup.md."

**Location:** `test/cc-isolated-functions.bats:7-8`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the stub in `setup()` and the repo's hermeticity lint; the lint is triage, and confinement could not be run here (E5, exit 3), so "can ever" is not proven.
**Replicate verdicts:** r1=Verified (claim 24) · r2=Verified (claim 28) · r3=Verified (claim 20)
**Replicate annotations:** r2: "Covers the default stub on `PATH`, the lint result, and wrong paths or arguments after the script; does not establish that the stub itself rejects a word placed before the path (the anchored `grep` in `assert_mods_passed` does)." · r3: "Covers the devcontainer stub in `setup()`, the stub's match arms and the hermeticity lint; the lint calls itself "triage, not proof", and the full file was not run confined."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

`setup()` writes `printf '#!/usr/bin/env bash\nexit 0\n' > "$TEST_TMPDIR/bin/devcontainer"` (`:60`; excerpt ends inside `setup()`, whose remaining lines I did not read). The lint exits 0. The guide's manual steps are at `guides/devcontainer-setup.md:361-365`.

**Evidence:** `test/cc-isolated-functions.bats:21-60`, `guides/devcontainer-setup.md:361-365`, E5

---

## Claim 30: "only a passing self-probe against a container carrying THAT hash writes the receipt"

**Location:** `test/cc-isolated-functions.bats:1345-1346`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this section comment only; the tests below it are up to date.
**Replicate verdicts:** r1=Stale (claim 25) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Evidence taken from:** r1
**Legibility-target:** for-author

True before this branch. Now a passing self-probe alone writes nothing. The branch's own test in the same section asserts that after `probe_boundary` passes: `[ ! -f "$(verified_path)" ]` (in "probe_boundary passes when the container carries the blessed hash, and leaves the receipt to finish_probe"). The branch updated the same sentence in the launcher (`cc-isolated.sh:75`) and both guides, but not here. Fix: "only a passing self-probe and mod check on a container carrying THAT hash".

**Evidence:** `test/cc-isolated-functions.bats:1341-1346`, `devcontainer-config/cc-isolated.sh:767-775`, E2

---

## Claim 31: the stub and helper comments: "any other path to it, or an argument, is 'not found'"; "Once, by its full path, with no argument and no user switch"; "Status 1: the check's own 3 and 4 mean something else here"; "it would replace the $output that the caller still reads"

**Location:** `test/cc-isolated-functions.bats:1352-1366`, `:3465-3508`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment by mutation or reading; does not claim the stub acts like the real CLI in other ways.
**Replicate verdicts:** r1=Verified (claim 26) · r2=Verified (claim 29) · r3=Verified (claim 21)
**Replicate annotations:** r2: "Covers each stated assertion against the helper bodies; does not establish the stub's likeness to the real CLI." · r3: "Covers that each name and comment matches its assertions; does not cover real CLI behaviour."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

A wrong path and an added `--control` each make ten of the twelve selected tests fail (E8, `wrongpath`, `addarg`). A leaked status makes six fail (E9). The user-switch check is the anchored pattern in `assert_mods_passed`, which allows only the three known option pairs before the path. The launcher's 3 and 4 are exit-scan codes (`cc-isolated.sh:46-48`).

**Evidence:** `test/cc-isolated-functions.bats:1354-1385`, `:3468-3508`, E8, E9

---

## Claim 32: the eleven "mod check" test names describe their bodies; one is "--probe-only whose image lacks the script, or cannot run it, refuses"

**Location:** `test/cc-isolated-functions.bats:3510-3582`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names against bodies for the eleven new tests and the renamed `probe_boundary` test.
**Replicate verdicts:** r1=Mostly accurate (claim 27) · r2=Mostly accurate (claim 30) · r3=Mostly accurate (claim 22)
**Replicate annotations:** r2: "Covers the name against the body; does not suggest that the behavior is wrong, since both statuses share one `case` arm." · r3: "Covers which statuses the body exercises; both reach the same branch, so no untested behaviour is suspected."
**Evidence taken from:** r1
**Legibility-target:** for-author

Ten names and the renamed test match. The test at `:3556` names two cases and runs one: `mod_run probe 126 "permission denied"`. Status 127 is tested on a launch only (`:3551`). The code path is shared (`126|127)`, `cc-isolated.sh:753`), so no behaviour goes untested. Precise name: "--probe-only whose image cannot run the script refuses".

**Evidence:** `test/cc-isolated-functions.bats:3551-3559`, `devcontainer-config/cc-isolated.sh:753`, E1

---

## Claim 33: the two newest tests fail on the old code

**Location:** `test/cc-isolated-functions.bats:3561`, `:3575`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's tests against the launcher from a364e5dd and from main. Tests 1 to 9 also fail on a364e5dd, on assertions about later wording; that says nothing about their behaviour checks.
**Replicate verdicts:** r1=Verified (claim 28) · r2=Verified (claim 31) · r3=Verified (claim 23)
**Replicate annotations:** r2: "Covers the renamed `probe_boundary` test, the ten other mod-check tests, and failure on both a364e5dd and main; does not establish that all fail on a364e5dd for behavioral reasons (most of the older nine fail there because messages were reworded)." · r3: "Covers the re-bless and unwritable-receipt tests against the launchers at a364e5dd and main; on main the first fails only because `finish_probe` does not exist (127)."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

On a364e5dd both fail for the intended reason. The re-bless test fails at `[ "$(cat "$(verified_path)")" = "$CC_CONFIG_HASH" ]` (line 3570), and the unwritable-receipt test fails at the `ERROR: could not write` match (line 3579). On main they fail earlier, on the exit status (lines 3569 and 3578).

**Evidence:** `test/cc-isolated-functions.bats:3561-3582`, E3, E4

---

## Claim 34: "What exists", "Plan", the bypass families and the failure modes, with their "(tested)" marks

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:8-31`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the statements about this code and each "(tested)" mark; the shared `PATH` is marked "inferred" there and stays so.
**Replicate verdicts:** r1=Verified (claim 29) · r2=— · r3=Verified (claim 24)
**Replicate annotations:** r3: "Covers each factual statement in both sections, including the size and the old "Recorded" behaviour; does not cover the rationale."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

Each marked case has a test that fails when the behaviour is broken: missing or not executable (E1, tests 8 and 9), wrong path or added argument (E8), a passing line with a failing status (E1, test 7), receipt written before the check (E8, `receiptfirst`), leaked 3 or 4 (E9), firewall re-run (`grep -E 'init-firewall| claude( |$)'` in `assert_mods_refused`). The four load paths match `for m in flag user project cache` (`scripts/cc-mod-check.sh:123`). `scan_vis` is `LC_ALL=C tr -c '[:print:]\n' '?'` (`cc-exit-scan.sh:1131`), so newlines pass, as the doc's use assumes.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1130-1132`, `scripts/cc-mod-check.sh:71-83`, `:123`, E1, E8, E9

---

## Claim 35: "Choices", including the old behaviour of a failed receipt write and "grows by about 35 lines … three are the printed edit"

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:33-42`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the factual parts of the six entries, not the reasoning.
**Replicate verdicts:** r1=Verified (claim 30) · r2=Verified (claim 23) · r3=Verified (claim 24)
**Replicate annotations:** r2: "Covers the same way forward for each refusal, the unwritable receipt before and after, the probed hash, and the size; does not establish the `containerEnv` half of the time-limit bullet (claim 21)." · r3: "Covers each factual statement in both sections, including the size and the old "Recorded" behaviour; does not cover the rationale."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat main...HEAD` gives 49 added and 14 removed for `cc-isolated.sh`, a net 35. The printed edit is three lines (`:759-761`). Before this branch, `record_verified_live` was called bare inside `probe_boundary`, itself called as `if ! probe_boundary "$ws"; then`, where bash turns `set -e` off, so a failed write went on to "Recorded". That holds for the first launch probe; the re-probe after a firewall re-run and `--probe-only` were plain calls.

**Evidence:** `devcontainer-config/cc-isolated.sh:745-775`, main's `probe_boundary` ending in the diff, E1

---

## Claim 36: "Invariants": `probe_boundary` alone decides the firewall re-run; Claude's own status and the exit scan's 3 and 4 are unchanged; `latest` stands

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:44-48`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff and the refusal tests; the exit scan was not run again.
**Replicate verdicts:** r1=Verified (claim 31) · r2=Verified (claim 24) · r3=Verified (claim 25)
**Replicate annotations:** r2: "Covers the diff of `main()`, `devcontainer.json` and the Dockerfile; does not establish exit-scan behavior by execution." · r3: "Covers the three invariants, the `scan_vis` note and the three FP references; does not cover the reason given for the failure-pattern skip."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

The diff adds one line to the launch path, `finish_probe "$ws" "${dc[@]}"` (`:1050`), and nothing after it. `devcontainer.json` is not in the diff and still says `"CLAUDE_CODE_VERSION": "latest"` (`:29`).

**Evidence:** `devcontainer-config/cc-isolated.sh:1031-1069`, `devcontainer-config/devcontainer.json:29`, E1

---

## Claim 37: "Checks run": the script's tests and "the five other files that read the launcher: all pass"; the lint passes; `confine-tests.sh --probe` exits 3 with the quoted line

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:63-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers those six files and two commands at HEAD, run with `bats` and not `scripts/run-tests.sh`.
**Replicate verdicts:** r1=Verified (claim 32a) · r2=Verified (claim 25a) · r3=Verified (claim 26)
**Replicate annotations:** r2: "Covers these files run with `bats` directly; does not establish the run through `scripts/run-tests.sh`, or the launcher's own full test file (25b)." · r3: "Covers the script's test file, the five other files, the lint and the confinement probe; the launcher's own test file was run only for the 14 selected cases, because this review's rules forbid the full run."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

Five other bats files read the real launcher: cc-first-open, cc-host-tool-sources, cc-push, cc-verify and hooks/live-verify-gate. All pass (E11). The lint exits 0 and the confinement line matches word for word (E5).

**Evidence:** `test/cc-first-open.bats:22`, `test/cc-host-tool-sources.bats:57`, `test/cc-push.bats:616`, `test/cc-verify.bats:244`, `test/hooks/live-verify-gate.bats:154`, E5, E11

---

## Claim 38: "Checks run": the launcher's own test file passes in full

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:63`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers 19 of the file's tests; the rest were not run.
**Replicate verdicts:** r1=Unverifiable (claim 32b) · r2=Unverifiable (claim 25b) · r3=Verified (claim 26)
**Replicate annotations:** r2: "Covers the 16 cases that the filter selects; does not establish the rest of `test/cc-isolated-functions.bats`." · r3: "Covers the script's test file, the five other files, the lint and the confinement probe; the launcher's own test file was run only for the 14 selected cases, because this review's rules forbid the full run."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

The brief for this pass excluded the full file. The 11 mod-check tests and 8 more on receipts, the probe and the firewall pass. The full run belongs to the final test gate.

**Evidence:** `test/cc-isolated-functions.bats:1`, E1, E2

---

## Claim 39: the expected host output, "near the end, in this order"

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:80-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text and order of the launcher's four lines and exit 0 with a stubbed CLI; the script's line is the stub's copy of `scripts/cc-mod-check.sh:146`, and only the host run shows it for real.
**Replicate verdicts:** r1=Verified (claim 33) · r2=Verified (claim 26) · r3=Verified (claim 27)
**Replicate annotations:** r2: "Covers the wording and order of the launcher's lines with a stubbed CLI; does not establish the live output, the version or the seconds, which are the owed host check." · r3: "Covers the order and wording of the launcher's lines, checked with a stubbed CLI; does not establish that a real host prints them, which is the live check this unit owes."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

E10 printed the same four lines in the same order with exit 0. The "…" in the third line stands for the items left out. A refusal gives `PROBE FAIL (mods)` and exit 1, as the doc says.

**Evidence:** `devcontainer-config/cc-isolated.sh:748-774`, `scripts/cc-mod-check.sh:146`, E10

---

## Claim 40: the three commit messages

**Location:** commits a364e5dd, c0831b45, 14a8b906
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement about code and size; "Confidence" lines were not judged.
**Replicate verdicts:** r1=Verified (claim 34) · r2=Verified (claim 32) · r3=Verified (claim 28)
**Replicate annotations:** r2: "Covers the move to `finish_probe`, no firewall re-run, "used to print "Recorded" anyway" and "about 30 lines"; does not establish the owed live check." · r3: "Covers sizes, described changes and references; "256 code lines" counts added plus removed lines outside `docs/`, and 48 of those are guide lines."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

- a364e5dd: "grows by about 30 lines" is 40 added, 10 removed. Its behaviour claims match its diff.
- c0831b45: all five fixes are in the code (Claims 3, 6, 7a, 10, 11, 20). "Size: 256 code lines" is the sum of added and removed lines outside `docs/`, guides and tests included.
- 14a8b906: also 256, since it only rewords two table rows from "at launch only" to "from the launcher". The old wording was wrong, as it says.
- Both commits that change the launcher carry `Live-verified: no` with a reason.

**Evidence:** `git log main..HEAD`; `git diff --numstat main...<commit> -- . ':!docs'` for each commit; Claims 3, 6, 10, 11

---

## Claim 41: the three commit messages

**Location:** commits a364e5dd, c0831b45, 14a8b906
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement about code and size; "Confidence" lines were not judged.
**Replicate verdicts:** r1=Verified (claim 34) · r2=Verified (claim 33) · r3=Verified (claim 28)
**Replicate annotations:** r2: "Covers the five bullets, "256 code lines" and the note that an earlier receipt stays; does not establish the owed live check." · r3: "Covers sizes, described changes and references; "256 code lines" counts added plus removed lines outside `docs/`, and 48 of those are guide lines."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

- a364e5dd: "grows by about 30 lines" is 40 added, 10 removed. Its behaviour claims match its diff.
- c0831b45: all five fixes are in the code (Claims 3, 6, 7a, 10, 11, 20). "Size: 256 code lines" is the sum of added and removed lines outside `docs/`, guides and tests included.
- 14a8b906: also 256, since it only rewords two table rows from "at launch only" to "from the launcher". The old wording was wrong, as it says.
- Both commits that change the launcher carry `Live-verified: no` with a reason.

**Evidence:** `git log main..HEAD`; `git diff --numstat main...<commit> -- . ':!docs'` for each commit; Claims 3, 6, 10, 11

---

## Claim 42: the three commit messages

**Location:** commits a364e5dd, c0831b45, 14a8b906
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement about code and size; "Confidence" lines were not judged.
**Replicate verdicts:** r1=Verified (claim 34) · r2=Verified (claim 34) · r3=Verified (claim 28)
**Replicate annotations:** r2: "Covers the "at launch only" correction, the unchanged size and the deferred header; does not establish the content of the review records it adds." · r3: "Covers sizes, described changes and references; "256 code lines" counts added plus removed lines outside `docs/`, and 48 of those are guide lines."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

- a364e5dd: "grows by about 30 lines" is 40 added, 10 removed. Its behaviour claims match its diff.
- c0831b45: all five fixes are in the code (Claims 3, 6, 7a, 10, 11, 20). "Size: 256 code lines" is the sum of added and removed lines outside `docs/`, guides and tests included.
- 14a8b906: also 256, since it only rewords two table rows from "at launch only" to "from the launcher". The old wording was wrong, as it says.
- Both commits that change the launcher carry `Live-verified: no` with a reason.

**Evidence:** `git log main..HEAD`; `git diff --numstat main...<commit> -- . ':!docs'` for each commit; Claims 3, 6, 10, 11

---

## Claim 43: "a passing probe records this hash as 'verified live'"; cc-verify's "6. --probe-only: build, boot and self-probe the staged config"

**Location:** `devcontainer-config/Dockerfile:496-499`, `devcontainer-config/cc-verify.sh:322`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the untouched sentences outside the diff that describe the probe or the receipt; `scripts/cc-mod-check.sh`'s "WHERE THIS RUNS" header is already deferred as rubric A3 and not filed again.
**Replicate verdicts:** r1=Mostly accurate (claim 35) · r2=Mostly accurate (claim 1) · r3=Mostly accurate (claim 11)
**Replicate annotations:** r2: "Covers what now writes the receipt; does not establish anything about the rest of the Dockerfile, which is out of the unit's scope." · r3: "Covers `Dockerfile:496-499`, `cc-isolated.sh:104`, `:565-566`, `:598`, `install.sh:632-633` and `cc-verify.sh:322`; excludes the `scripts/cc-mod-check.sh` header, already deferred as A3 with a reason that still holds."
**Evidence taken from:** r1
**Legibility-target:** for-orchestrator-synthesis

Neither misleads: both describe a `--probe-only` run, which now also includes the mod check (`cc-isolated.sh:1012-1014`). The precise version adds "and the mod check". The Dockerfile is out of this unit's scope by its brief, and `cc-verify.sh` is not on the brief's Paths line. cc-verify's logic is unaffected: it reads the receipt file and the exit status, not the reworded "passed" line (`cc-verify.sh:323-325`). `install.sh:631-634` and `hooks/live-verify-gate.sh:11` still read correctly.

**Evidence:** `devcontainer-config/Dockerfile:495-500`, `devcontainer-config/cc-verify.sh:322-327`, `devcontainer-config/install.sh:625-634`

---

## Claim 44: "Task status: in-progress (built and tested, review next)"

**Location:** `docs/working/research-2026-12-23-mod-check-at-launch.md:6`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status line only; does not establish the brief's status line, which its own text says changes in the merge.
**Replicate verdicts:** r1=— · r2=Stale (claim 22) · r3=— · single-replicate detection
**Replicate annotations:** none
**Evidence taken from:** r2
**Legibility-target:** for-author

Review pass 1 is done and its fixes are committed (c0831b45, 14a8b906), and the same doc cites it: "(review pass 1, tested)". Update the line in the landing commit.

**Evidence:** `docs/working/research-2026-12-23-mod-check-at-launch.md:6`, `docs/reviews/code-review-rubric-2026-12-23-mod-check-at-launch.md:8`

---

## Claim 45: "WHERE THIS RUNS: … devcontainer-config/Dockerfile runs it twice … and a non-zero exit stops the build."

**Location:** `scripts/cc-mod-check.sh:11-13`
**Type:** Staleness / Architectural
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of callers; does not establish anything about the script's behavior.
**Replicate verdicts:** r1=— · r2=Stale (claim 27) · r3=— · single-replicate detection
**Replicate annotations:** none
**Evidence taken from:** r2
**Legibility-target:** for-orchestrator-synthesis

The launcher now calls it too (`cc-isolated.sh:749`). Already rubric A3, deferred because the brief puts the script out of scope. The reason holds and the research doc lists it for the dev cycle, so no action here.

**Evidence:** `scripts/cc-mod-check.sh:11-13`, `devcontainer-config/cc-isolated.sh:749`

---

## Escalations

- `docs/working/research-2026-12-23-mod-check-at-launch.md:63`: the launcher's full test file was not run in this pass; the final gate must run it (r1, r2; addressee: orchestrator).
- `devcontainer-config/Dockerfile:496`, `scripts/cc-mod-check.sh:11`: out-of-scope sentences that leave out the mod check at launch; list them for the dev cycle (r1, r2, r3; addressee: orchestrator).
- `test/install-host.bats`: T30, T84, T93, T94 and T101 can fail in parallel runs and pass alone; T93 and T94 also fail in a full run on a copy of main (r1, r3; addressee: orchestrator).

## Verdict stability

45 clusters; all reporting replicates agreed on 36 (80%). Disagreements:

- Claim 3: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 6: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 8: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- Claim 12: r1=Unverifiable · r2=Verified
- Claim 13: r1=Unverifiable · r2=Mostly accurate · r3=Mostly accurate
- Claim 16: r1=Verified · r2=Verified · r3=Mostly accurate
- Claim 19: r1=Verified · r2=Verified · r3=Mostly accurate
- Claim 20: r1=Mostly accurate · r2=Verified · r3=Verified
- Claim 38: r1=Unverifiable · r2=Unverifiable · r3=Verified

## Goal-Alignment Note

- Answered: yes. No claim is Incorrect; the wording points are rows in the rubric.
- Out of scope: behaviour that needs Docker.
- Escalate: the three entries above.
