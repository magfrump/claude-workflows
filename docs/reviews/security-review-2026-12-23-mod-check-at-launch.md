Commit: a364e5dd

# Security Review: feat/mod-check-at-launch

**Scope:** `git diff main...HEAD` (one commit, a364e5dd), plus whole reads of `probe_boundary`, `probe_mods`, `finish_probe`, `rebuild_hint` and `main`, `scripts/cc-mod-check.sh`, `devcontainer.json`, and the relevant Dockerfile lines
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check results in shared1.md

## Trust Boundary Map

```
B1: [claude binary in the container, can self-update]  → [root-owned cc-mod-check.sh, exit status]  → [host launcher starts a session]  (new)
B2: [check output from inside the container]           → [scan_vis control-byte filter]             → [host terminal]  (new)
B3: [host manifest.sha256, re-blessable at any time]   → [record_verified_live re-reads it]         → [verified-live.sha256 receipt]  (moved: now after the mod check)
B4: [workspace path, config values]                    → [quoted argv / printf %q]                  → [devcontainer exec, printed rebuild command]
```

```
S1: claude on the container PATH  (runtime-mutable) UNTRUSTED for "mods are refused", which is what the check tests;
                                  deliberate replacement is out of scope (constraints S1)
S2: cc-mod-check.sh               (deploy-time)     trusted as gate logic: root-owned, 0555, read-only directories (meets H1)
S3: cc-mod-check stdout/stderr    (runtime-mutable) UNTRUSTED for terminal output; not used for the verdict
S4: devcontainer exec exit status (runtime)         trusted for the verdict; 0 is the only pass
S5: manifest.sha256               (runtime-mutable on the host, by --bless/--register/install.sh)
                                  trusted as content, UNTRUSTED as "the same value as when this run started"
S6: workspace path                (request-time)    UNTRUSTED for shell source; passed as argv or %q
```

The diff adds one real gate (B1). The verdict crosses to the host as an exit status, and the text crosses only through a filter. The one weak assumption is at B3: that the blessed config is still the same when the receipt is written.

## Findings

#### 1. The receipt can name a config that no container ran, if a re-bless lands during the check

**Severity:** Medium, by the skill's floor rule. It is not a launch bypass, and I would not hold the merge for it alone.
**Location:** `devcontainer-config/cc-isolated.sh:130-132`, reached from `:765-769`
**Boundary:** B3
**Move:** #4 (time of check to time of use)
**Confidence:** High on the mechanism (executed); low likelihood in practice
**Legibility-target:** for-author

**Evidence:**
```
record_verified_live() {
  blessed_hash > "$(verified_path)"
}
```
```
  probe_mods "$@" || return 1
  record_verified_live || return 1
```

- **Mechanism:** `probe_boundary` compares the container with `$CC_CONFIG_HASH`, which is fixed at the start of the run. `record_verified_live` then re-reads the manifest. If another terminal runs `--bless`, `--register` or `install.sh` in between, the receipt gets the new hash.
- **Partly pre-existing:** the gap already spanned the image build on main. This diff puts a check of up to about 65 seconds between the comparison and the write.
- **Reproduced:** in a scratch copy, a stub changed the manifest during the mod check:
  ```
  status=0 probed=95a3dbf4636a036d blessed_now=b0a5db5ef1eaa489 receipt=b0a5db5ef1eaa489
  Recorded config 95a3dbf4636a036d as verified live in …
  is_verified_live: yes for a config no container ran
  ```
- **Impact:** the printed line and the file disagree. `--list` says "verified live: yes" for an unprobed boundary, and the next launch drops its "NOT been verified" note. A person could write a `Live-verified:` trailer from that. Enforcement holds: the next launch still sees the hash mismatch, rebuilds and probes.

**Recommendation:** write the hash that was probed:
```
printf '%s\n' "$CC_CONFIG_HASH" > "$(verified_path)"
```
I tried this in the scratch copy. The receipt then names the probed config, and all nine `mod check` tests pass. One existing test, "the receipt names the blessed hash and is void once the boundary changes" (`test/cc-isolated-functions.bats:1470`), fails with `CC_CONFIG_HASH: unbound variable`. It needs `CC_CONFIG_HASH="$(blessed_hash)"` first. Line 1486 calls the function directly too; my test filter did not cover it. A regression test can use the same stub trick.

#### 2. After a mod refusal, an earlier receipt still reads "verified live: yes"

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:514-515`, `:766`
**Boundary:** B3
**Move:** #3 (error path)
**Confidence:** High (read-static)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
    if is_verified_live; then
      echo "Blessed config $b — verified live: yes"
```

This answers the item that Stage 1 escalated. It is not a hole. The receipt never lets a launch skip the mod check, because both paths call `finish_probe` unconditionally. A failed `probe_boundary` has always left an old receipt in place too. The guide now says the receipt does not cover a Claude Code that updates itself later. Deleting the receipt on a refusal would be wrong: the config did pass, and one container's updated Claude Code does not change that.

**Recommendation:** no change needed to land.

## Untested bypass candidates

Traced or executed:
- **Passing text with a failing status:** refused (test run, exit 1 case).
- **Script missing or not executable, given 126 or 127:** refused (tests run). Any other non-zero status also refuses.
- **`errexit` switched off inside `finish_probe`:** `probe_mods` and `record_verified_live` each have an explicit `|| return 1`, and `main` calls `finish_probe` as a plain statement, so a refusal ends the run.
- **First probe fails, the firewall is re-run, the second passes:** still reaches `finish_probe` (read-static).
- **Terminal escapes in the check's output:** ESC, BEL, CR and non-ASCII bytes become `?` (executed on `scan_vis`'s `tr` filter).

Not tested:
- **`devcontainer exec` returning 0 when the script did not finish** (Ctrl-C during the check, or the exec killed). A zero status would pass, even with empty output. This needs the real CLI and Docker. The script itself exits 4 on INT, TERM or HUP.
- **Another session in the same container updates Claude Code between the check and the start.** The new session then runs an unchecked version until the next launch. The window is short, and a fix would be out of proportion under S1.
- **A logged-in session or organization-managed settings behaving differently from the logged-out check.** The guide already states this limit.

Out of scope (constraints S1): a deliberately replaced `claude`, or tools shadowed in node-writable `PATH` directories.

## Endorsement Claims

The mod-check gate itself is left out, because it has untested bypass candidates.

- **Claim:** With a stubbed CLI, a mod-check status of 3 or 4 on either path, 1 or 127 on a launch, or 126 on `--probe-only` makes the launcher exit 1, write no receipt, start no `claude`, and not call `init-firewall.sh`.
  **Location:** `devcontainer-config/cc-isolated.sh:744-770`
  **Evidence:** executed
  **Verified:** `bats -f 'mod check|probe_boundary passes'`, 10 of 10 pass.
  **Not verified:** the statuses the real `devcontainer exec` returns.
  **route: code-fact-check**
- **Claim:** The gate logic comes from the root-owned image copy, called by absolute path, with no workspace or git-config input to the verdict.
  **Location:** `devcontainer-config/cc-isolated.sh:748`; `devcontainer-config/Dockerfile:516`, `:533-536`
  **Evidence:** read-static
  **Verified:** the call, and the `chown root` and `chmod 0555` lines.
  **Not verified:** ownership and modes in a built image.
  **route: code-fact-check**
- **Claim:** The workspace path reaches the CLI as its own argv element and the printed rebuild command through `printf %q`.
  **Location:** `devcontainer-config/cc-isolated.sh:587-604`, `:748`, `:756`
  **Evidence:** read-static
  **Verified:** both uses in the new code and in `rebuild_hint`.
  **Not verified:** how the devcontainer CLI handles the path internally.

## Primitive sweep

Primitive: process exec added or moved by the diff

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-isolated.sh:748` `devcontainer exec "$@" …/cc-mod-check.sh` | S2, S6 | separate argv elements, fixed path, no shell string | cleared |
| `cc-isolated.sh:1009`, `:1045` `finish_probe "$ws" "${dc[@]}"` | S6 | quoted array | cleared |

Primitive: container text written to the host terminal

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-isolated.sh:749` (pass) | S3 | `scan_vis` | cleared |
| `cc-isolated.sh:754` (refusal) | S3, S4 | `scan_vis` | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Receipt can name an unprobed config after a concurrent re-bless | Medium | B3 | `cc-isolated.sh:130-132` | High mechanism, low likelihood |
| 2 | Old receipt still reads "verified live" after a refusal | Informational | B3 | `cc-isolated.sh:514-515` | High |

## Overall Assessment

I found no way past the new gate within the code paths read; endorsement claims are pending execution verification. It treats every non-zero status as a refusal, runs from the root-owned copy (H1), and prints a way forward that keeps the sandbox (H2). Finding 1 is the most important thing to address: a one-line change plus a small test fix, with no design change. What remains open is how the real `devcontainer exec` reports status, which only the planned host run can begin to show.

## Goal-Alignment Note

- **Answered:** whether the check fails closed on both paths, whether its output is safe to print, whether H1 and H2 hold, and whether the stale receipt is a hole (it is not).
- **Out of scope:** faults in `cc-mod-check.sh` or the Dockerfile, and a deliberately hostile session.
- **Escalate:** nothing blocks. The post-merge host run (`cc-isolated --probe-only`) covers only a pass. Pressing Ctrl-C during "Checking that Claude Code refuses mods" on a launch and confirming that no session starts would close the first untested candidate. One side effect, not a security issue: the printed rebuild command recreates the container, so it would end any other session running in it, and the message does not say so.

I changed nothing in the worktree. The reproduction is the last test in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch/sec1/copy/test/cc-isolated-functions.bats`. It ends in `false` on purpose, to print its output, and that copy already holds the proposed fix.
