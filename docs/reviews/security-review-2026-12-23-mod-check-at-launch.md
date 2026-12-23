Commit: 14a8b906

# Security Review: feat/mod-check-at-launch (final confirming pass)

**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` at 14a8b906
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check results in shared2.md; the pass-1 rubric; `docs/constraints.md` S1, H1 and H2 as quoted in the brief

### Trust Boundary Map

```
B1 (new):   [container: cc-mod-check.sh exit status] → [probe_mods: only 0 passes]       → [host: receipt written, claude started]
B2 (new):   [container: check output text]           → [scan_vis: non-printables to ?]   → [host terminal]
B3 (moved): [host: probed CC_CONFIG_HASH]            → [finish_probe, after both probes] → [verified-live.sha256]
B4:         [host: workspace path, CLI args]         → [argv elements / printf %q]       → [devcontainer CLI, pasteable rebuild hint]
```

```
S1: check exit status  - request-time    - trusted for go/no-go: the script is root-owned in the image (H1). The claude it
                                           judges is node-writable by design, since self-update is what is being checked.
S2: check output text  - request-time    - UNTRUSTED for the terminal; never used for the decision
S3: CC_CONFIG_HASH     - host, per run   - trusted for the receipt: computed after check_manifest and compared with the baked hash
S4: workspace path     - request-time    - UNTRUSTED for shell source; passed as argv, or %q-quoted in hints
S5: container env/PATH - deploy-time     - trusted for honest slips; an agent that alters PATH or claude on purpose is out of scope (S1)
```

The container's exit status now decides whether a session starts. Its text is shown but never parsed. The check and the session both start through `devcontainer exec` with the same arguments, so both should resolve the same `claude`. The real CLI's PATH handling was not run.

### Findings

No findings.

I considered these and did not file them:
- **Old receipt stays after a refusal (rubric C6):** the accepted reason holds. In `main`, `is_verified_live` only controls the NOTE. `finish_probe` runs unconditionally on both paths.
- **Claude Code updated between the check and the session start,** for example by another session in the same container: the window is short, and the next launch checks again. The guide already states the "until the next launch" limit.
- **Deliberately replaced `claude` or changed PATH:** out of scope (constraints S1), and already listed in the research doc.
- **The fact-check wording points in shared2.md:** I have nothing to add.

### Endorsement Claims

- **Claim:** Every non-zero status tried from the check makes the launcher process exit 1, with no receipt and no continuation to the session step.
  **Location:** `devcontainer-config/cc-isolated.sh:745-779`
  **Evidence:** executed
  **Verified:** I ran `finish_probe` from the sourced launcher with a stub CLI. Statuses 1, 2, 3, 4, 124, 125, 126, 127, 130, 137 and 255, and a stub killed by SIGKILL, all refused, even with a passing line in the output. Status 0 continued and wrote the receipt. Only 3 was worded "a mod loaded".
  **Not verified:** how the real `devcontainer exec` passes on the in-container status.
  **route: code-fact-check**

- **Claim:** On both `main` paths, a refusal starts no session, writes no receipt and does not re-run `init-firewall.sh`.
  **Location:** `devcontainer-config/cc-isolated.sh:1009-1058`
  **Evidence:** executed
  **Verified:** `bats -f 'mod check'` passed 11 of 11. It covers the launch path with 1, 3, 4 and 127, and `--probe-only` with 3, 4 and 126.
  **Not verified:** a launch whose first `probe_boundary` fails and whose retry passes. By reading, it reaches the same `finish_probe` call at line 1050.
  **route: code-fact-check**

- **Claim:** A re-bless during the mod check leaves the new config unverified, and an unwritable receipt refuses the launch.
  **Location:** `devcontainer-config/cc-isolated.sh:131-133,769-772`
  **Evidence:** executed
  **Verified:** the two bats tests for these cases passed.
  **Not verified:** a re-bless while `devcontainer up` is building the image (older behaviour, not changed here).
  **route: code-fact-check**

- **Claim:** An ESC byte in the check's output does not reach the terminal, and a workspace path with shell metacharacters is printed quoted in the rebuild hint.
  **Location:** `devcontainer-config/cc-isolated.sh:750-758`
  **Evidence:** executed
  **Verified:** `\033[2J` came out as `?[2J`, and `%s` in the output stayed literal. The path `/tmp/a b;$(id)` was printed as `/tmp/a\ b\;\$\(id\)`. No ESC byte appeared on the pass path or any refusal path.
  **Not verified:** stderr from the other `probe_boundary` calls, which this diff does not change.

### Primitive sweep

Primitive: process exec through `devcontainer exec`, call sites added by the diff

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `devcontainer-config/cc-isolated.sh:749` | S4 (args), code-constant script path | array argv, absolute path, no shell string | cleared: nothing is re-parsed |

Primitive: host file write

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `devcontainer-config/cc-isolated.sh:132` | S3 | fixed host path, status checked at line 769 | cleared |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| - | None | - | - | - | - |

### Overall Assessment

No findings within the code paths read; endorsement claims pending execution verification on a real container. The gate meets H1: its logic is root-owned in the image. It meets H2: it fails closed, says what was not shown, and gives a way forward that keeps the sandbox. Judging by exit status, and keeping the check out of `probe_boundary`, are sound choices. The most important open item is the host run the commits already owe: `cc-isolated --probe-only <repo>` after `install.sh`. Everything here ran against a stub CLI.

### Goal-Alignment Note

- **Answered:** the security design of the current branch. I found nothing that should block landing. The pass-1 Medium (A1, receipt written from a changed manifest) is fixed, and its test passes.
- **Out of scope:** `scripts/cc-mod-check.sh` (read for context only), deliberate tampering by a same-uid agent (S1), logged-in sessions and organization-managed settings.
- **Escalate:** nothing new. The host run stays owed.
