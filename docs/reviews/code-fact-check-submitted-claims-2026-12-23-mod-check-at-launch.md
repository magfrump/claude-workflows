Commit: 14a8b906

# Code Fact-Check Report

**Repository:** claude-workflows, exported copy `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch/fc25/repo/`
**Scope:** the four submitted claims in `submitted.md`; nothing else was checked
**Checked:** 2026-12-23
**Total claims checked:** 4
**Summary:** 3 verified, 0 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

**Execution record for claims 1-3** (one run, 8 of 8 probes passed)
- Command: `timeout 550 bats repo/test/fc25-probe.bats`, exit 0, 2026-12-23T17:42:33Z to 17:44:34Z.
- Working directory: `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch/fc25`
- Log: `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch/fc25/probes.log`
- Probe file: `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch/fc25/repo/test/fc25-probe.bats`. It holds the original test file's helpers plus my cases, and it is the only file I added to the export.
- Every case except the `is_verified_live` calls runs the whole launcher against the stubbed `devcontainer`. No real container was involved.

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Submitted Claims

## Claim 1: "Every non-zero status tried from the check makes the launcher process exit 1, with no receipt and no continuation to the session step."

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-isolated.sh:745-779`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the orchestrator, deciding whether any failing check status can slip through to a session
**Scope:** Covers every status 1-255 from the stubbed `devcontainer exec`, on launch and on `--probe-only`, plus that process dying by TERM or KILL (launch only); does not establish how the real `devcontainer exec` passes a status on (if it turned a failure into 0, the launch would go ahead), nor that a refusal clears an earlier receipt (it does not).

- **Mechanism.** Only status 0 passes: `if [ "$rc" -eq 0 ]; then printf '%s\n' "$out" | scan_vis; return 0; fi` (`:750`). Everything else reaches `return 1` (`:763`), then `probe_mods "$@" || return 1` (`:768`), before the receipt is written.
- **Where the exit happens.** It is outside the cited lines. `finish_probe "$ws" "${dc[@]}"` is a bare call at `:1014` and `:1050`, under `set -euo pipefail` (`:83`).
- **Executed.** 510 of 510 combinations gave exit 1, no receipt, no session, no firewall re-run and one mod check. TERM and KILL gave the same.
- **Earlier receipt.** After a pass and then a refusal on the same config, the old receipt was still there and `is_verified_live` still said yes. "No receipt" therefore means "writes none".

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `:745-775`, `:1014`, `:1050`; `probes.log` (tests 1-3)

---

## Claim 2: "On both `main` paths, a refusal starts no session, writes no receipt and does not re-run `init-firewall.sh`."

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-isolated.sh:1009-1058`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the orchestrator, closing the critic's untested retry case
**Scope:** Covers mod-check refusals on a launch, on `--probe-only`, and on a launch whose first probe_boundary fails and whose retry passes; does not establish that such a launch never runs `init-firewall.sh` (the retry path runs it once, before the mod check), nor anything about a real firewall.

- **Mechanism.** The firewall re-run sits only inside `if ! probe_boundary "$ws"; then` (`:1031`), as `if ! devcontainer exec "${dc[@]}" sudo /usr/local/bin/init-firewall.sh; then` (`:1041`). The mod check comes after that block closes, at `:1050`, and the session after that, at `:1058`.
- **The case the critic did not try.** The completion marker was absent until `init-firewall.sh` ran. With mod-check statuses 1, 3, 4 and 127, each run gave exit 1, exactly one init-firewall call, no session and no receipt. The logged order was: marker check, init-firewall, marker check, mod check, end.
- **Control.** The same retry path with a passing mod check gave exit 0, one init-firewall call, one session and a receipt, so the probe can tell the two apart.
- **Direct paths.** A launch and a `--probe-only` run, each refused with status 3, gave exit 1, zero init-firewall calls, no session and no receipt.

**Evidence:** `devcontainer-config/cc-isolated.sh:1009-1058`; `probes.log` (tests 4-6)

---

## Claim 3: "A re-bless during the mod check leaves the new config unverified, and an unwritable receipt refuses the launch."

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-isolated.sh:131-133,769-772`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the orchestrator, deciding whether the receipt can name a config that was not probed
**Scope:** Covers a re-bless that changes the config while the mod check runs, and five kinds of unwritable receipt, each on launch and `--probe-only`; does not establish that a re-bless stops the launch in progress (it does not), nor cover a re-bless at another moment.

- **Re-bless mechanism.** The receipt gets the hash fixed before the probe: `printf '%s\n' "$CC_CONFIG_HASH" > "$(verified_path)"` (`:132`), set at `:957` by `CC_CONFIG_HASH="$(blessed_hash)"`.
- **Re-bless executed.** The stubbed check ran a real `bless_manifest` partway through. On both paths the receipt held the old hash and `is_verified_live` was false for the new one. The run itself exited 0, and the launch started its session on the config it had probed.
- **Unwritable receipt mechanism.** `if ! record_verified_live; then` (`:769`) prints the error, then `return 1` (`:771`).
- **Unwritable receipt executed.** I tried a directory, a read-only file with old content, a read-only file already naming the current config, a dangling link, and a link to `/dev/full`. All 10 runs gave exit 1, no session, the "could not write" error and no "Recorded config" line.

**Evidence:** `devcontainer-config/cc-isolated.sh:120-133`, `:767-775`, `:957`; `probes.log` (tests 7-8)

---

## Claim 4: "The check adds under 5 seconds to a normal host launch, `devcontainer exec` overhead included."

**Submitted by:** performance-reviewer
**Location:** `devcontainer-config/cc-isolated.sh:749`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** High (that it cannot be settled here)
**Verification mode:** executed
**Legibility-target:** the orchestrator, deciding whether to carry the figure as a guess or a fact
**Scope:** Covers only the check script's own time in this sandbox, with no managed settings file; does not establish `devcontainer exec` overhead, cold-cache time, or time on the user's host.

- **Blocker.** There is no Docker and no real `devcontainer` CLI here.
- **What I measured.** Five runs of the script alone took 0.60 to 0.68 s wall time with Claude Code 2.1.357. Each exited 3 (mods loaded), as expected without the managed file, so this times the same steps but not the refusing case.
- **What the repo says.** The design doc agrees that the overhead is unknown: "Time through `devcontainer exec`, and with a cold disk cache, is not measured" (`docs/working/research-2026-12-22-mod-gap-design.md:89`). The unit's research doc calls the figure "the design's guess that the check adds under 5 seconds to a launch" (`docs/working/research-2026-12-23-mod-check-at-launch.md:90`).
- **Upper bound.** It is not 5 s. The script allows `LIMIT=${CC_MOD_CHECK_TIMEOUT:-60}` (`scripts/cc-mod-check.sh:45`) plus `-k 5` (`:94`), and the launcher announces "about 65 seconds" (`cc-isolated.sh:748`).
- **To settle it.** On the host, against a running container, time the same `devcontainer exec … /opt/claude-workflows/scripts/cc-mod-check.sh` call the launcher makes. The seconds the script prints leave out the exec overhead.

**Provenance:** `timeout 90 bash repo/scripts/cc-mod-check.sh`, five times, same working directory as above, exit 3 each time, started 2026-12-23T17:44:34Z.
**Evidence:** `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch/fc25/c4-sandbox.log`; `scripts/cc-mod-check.sh:45`, `:89-102`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
- **Claim 4** (`devcontainer-config/cc-isolated.sh:749`): needs one timed run on the host with a real container. Until then, "under 5 seconds" is a guess.

## Goal-Alignment Note

- **Serves the goal:** the three security endorsements hold, including the retry case the critic left open, so none of these claims blocks landing the unit.
- **Still open, host only:** how the real `devcontainer exec` passes the check's status on (claim 1), and the added launch time (claim 4). One launch on the host could observe the time and a passing status. Seeing a failing status passed on needs a check that fails.
- **For the orchestrator to weigh, not verdicted as a defect:** a refusal leaves an earlier receipt for the same config in place, so that config still reads as verified live.
- **Left undone:** nothing in the task. I wrote no report file and spawned no agents. I made no changes in `/workspace`, and none of my processes is still running.
