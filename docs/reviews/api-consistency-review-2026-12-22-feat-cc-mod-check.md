Commit: 27c2635a

# API Consistency Review: branch feat/cc-mod-check (confirming pass)

**Scope:** `git diff main...HEAD` at 27c2635a: `scripts/cc-mod-check.sh` (command line, exit codes, messages, `CC_MOD_CHECK_TIMEOUT`), Dockerfile `ARG CLAUDE_CODE_REFRESH`, and the guide text and unit 2 notes that describe them
**Date:** 2026-12-22
**Based on:** the merged fact-check results in `shared4.md`

### Baseline Conventions

- **Exit codes.** Host tools use 0 success, 1 error or declined, 2 bad usage (decision log row 58). `cc-isolated.sh:35-48` adds 3 (the scan found a change) and 4 (the scan could not finish). `cc-verify.sh:19-21` adds 3 (the check failed). `scripts/` is looser: `build-loop.sh:889` exits 1 on bad usage, `test-run-report.sh:31` exits 2.
- **Help.** `-h|--help` prints the header comment and exits 0 (`build-loop.sh:966`, `dev-cycle.sh:153`). Header labels are `# Usage:` and usually `# Exit:`.
- **Messages.** They go to stderr with a script-name prefix (`install.sh:1467`, `confine-tests.sh:75`), or as `ERROR:` / `PROBE FAIL (label):` in the launcher.
- **Relayed text.** `cc-verify.sh:33-35` strips control bytes and indents each line. The launcher uses `scan_vis`.
- **Env vars.** Upper snake case with a `:-` default, e.g. `FO_TIMEOUT` (`cc-first-open.sh:18`, seconds, default 60) and `CC_VERIFY_ROOT`.
- **Build ARGs.** Upper snake case. Most are also set in `devcontainer.json` `build.args`; `SHFMT_*` and `USERNAME` are not.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `cc-mod-check.sh` | script | `cc-verify.sh`, `cc-exit-scan.sh`, `cc-push.sh` | `devcontainer-config/cc-*.sh` | Consistent prefix. First `cc-*` in `scripts/`, which is how it reaches the image payload |
| `--control` | flag | `--probe`, `--no-loopback`, `--clean` | `scripts/confine-tests.sh`, `devcontainer-config/cc-verify.sh` | Consistent: a bare long mode flag |
| `-h`, `--help` | flag | same | `scripts/build-loop.sh:966`, `scripts/dev-cycle.sh:153` | Consistent |
| exits 0/2/3/4 | exit codes | 0-4, 0-3 | `cc-isolated.sh:35-48`, `cc-verify.sh:19-21` | Consistent in kind; one case is classed oddly (F1) |
| `CC_MOD_CHECK_TIMEOUT` | env var | `FO_TIMEOUT`, `CC_VERIFY_ROOT` | `devcontainer-config/cc-first-open.sh:18`, `cc-verify.sh:27` | Consistent name, unit and default |
| `CLAUDE_CODE_REFRESH` | build ARG | `CLAUDE_CODE_VERSION`, `UV_VERSION`, `ELAN_VERSION` | `devcontainer-config/Dockerfile` | Prefix matches. `_REFRESH` is a new suffix for a new kind of value (a cache key), and the comment explains it |
| `cc-mod-check: …` | message prefix | `install.sh: …`, `confine-tests: …` | `devcontainer-config/install.sh:1467`, `scripts/confine-tests.sh:75` | Consistent |
| `way forward:` | message label | none as a printed label | none — searched `scripts/*.sh`, `devcontainer-config/*.sh` | New category, used the same way on all exit 3 and 4 paths |

### Findings

#### F1. "A mod got in" is reported under exit 4 and can be told apart only by text, while unit 2 is told never to branch on text

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-22-cc-mod-check-build.md:84` and `:88`; `scripts/cc-mod-check.sh:131`
**Evidence:**
```
Exit 4 with `admitted, did not run` in the line means that a mod got in, so word it like exit 3.
```
```
  - Branch on the exit code, never on the text, and do not pass 3 and 4 on as the launcher's own status
```
```
      admitted) odd+=" $m(admitted, did not run)" ;;
```
**Move:** #3 consumer contract, #4 error consistency
**Confidence:** High that the two instructions conflict; Medium on the impact
**Legibility-target:** for-author

The unit 2 author cannot follow both bullets: wording this case like exit 3 requires matching the text. The merged design also says "Exit 3 is the only one worded as 'a mod loaded'" (`research-2026-12-22-mod-gap-design.md:267`), so the first bullet departs from it. In the launcher's convention, 3 is an adverse finding and 4 is "could not finish"; this case is a finding filed under 4.

Safety is not affected. Any non-zero exit stops the build, and unit 2 is designed to refuse on any non-zero exit. Only the wording shown to the owner is at stake.

**Recommendation:** Keep the exit code, which the design chose, and drop the text match. Replace the first bullet's last sentence with something like: "On exit 4, print the script's own line and do not say that the control may still hold." The alternative is exit 3 for this case in the plain run, but that changes the design and three stub modes in the tests.

#### F2. For the "admitted, did not run" case, the script and guide step 1 say to retry, while the guide's table says to treat it as LOADED

**Severity:** Minor
**Location:** `scripts/cc-mod-check.sh:51`; `guides/devcontainer-setup.md:400` and `:405`
**Evidence:**
```
  say "way forward: run it once more; if it fails again, see $GUIDE" >&2
```
```
| 4, with `admitted, did not run` | `cannot tell` | Treat it as `LOADED`: Claude Code let the mod in, and only the mod's own write failed. |
```
```
1. **On exit 4, launch again.** A slow machine can run out of the 60 seconds. If it always
```
**Move:** #4 error consistency, #3 documentation drift
**Confidence:** High (run with a stub that logs "admitted" and writes no marker: exit 4 and the "run it once more" line, in both modes)
**Legibility-target:** for-author

Every exit 4 shares one way-forward line, but a retry helps only the transient causes. For this case the table gives the opposite signal. A retry is harmless, since the check refuses again, so the cost is a wasted launch and a mixed message.

The planned fix, which limits the row to the plain run and adds a `--control` row, does not touch step 1 or the script's line.

**Recommendation:** While editing that table, limit step 1 to "exit 4 without `admitted, did not run`", and send the admitted case to steps 2 and 3. The script's line can stay, because it already points to the guide.

### Already-planned fixes, not raised again

These touch this surface and are on the orchestrator's list:
- the exit 4 row being wrong for `--control`
- the exit 3 row omitting a missing, unreadable or misspelled file
- step 1's Dockerfile edit missing from "For 3, 4 and 5, commit the edit"
- how to end a version hold

### What Looks Good

- **Pass 1's fixes hold on this surface.**
  - Claude's multi-line stderr now prints on one line. With a stub that tried to forge a success line, no output line started with the forged text.
  - The usage label is `# Usage:`.
  - The timeout variable and its extra 5 seconds are documented in the header, and the variable is in the guide.
  - The ARG comment warns about an override from `devcontainer.json`.
- **Argument handling is strict.** An unknown flag, an empty argument and `CC_MOD_CHECK_TIMEOUT=5m` each gave exit 2, with a reason and a usage line. An empty `CC_MOD_CHECK_TIMEOUT` falls back to 60, as `:-` does in sibling scripts.
- **Streams are clean.** Success is one stdout line; every finding and usage error goes to stderr.
- **An unwritable stdout does not change a finding.** With stdout on `/dev/full`, the plain run still gave exit 3, because findings go to stderr.
- **The launcher contract is workable.** The notes warn that this script's 3 and 4 must not become the launcher's own status, where they describe the exit scan.
- **The change is additive.** No existing flag, exit code or ARG changed.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | Unit 2 notes conflict: word one exit 4 case by its text, yet never branch on text | Inconsistent | `docs/working/research-2026-12-22-cc-mod-check-build.md:84,88` | High / Medium |
| F2 | Retry advice contradicts "treat it as LOADED" | Minor | `scripts/cc-mod-check.sh:51`; `guides/devcontainer-setup.md:400,405` | High |

### Overall Assessment

The new surface matches the repo's conventions, and nothing is breaking. Both findings come from the same case, a mod that was admitted but did not write its marker, which sits between exits 3 and 4. Both can be fixed in prose, in the edit already planned for that guide table and the research doc. F1 should be settled before unit 2 is written, because its author will work from those notes.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the api-consistency-reviewer skill, returned as your final message."
- **Answered:** I compared the command line, exit codes, messages, environment variable, Dockerfile ARG, guide text and unit 2 notes with sibling scripts, `devcontainer-config/` and the merged design. I ran `--help`, bad arguments, bad and empty timeouts, the real logged-out `claude` in plain mode, an "admitted without marker" stub in both modes, and stdout on `/dev/full`. My probes have ended and the stub is deleted; I wrote nothing in the worktree.
- **Out of scope:** whether the control works in a real image (needs an image build), security, performance, and unit 2's code. I did not run the bats suite.
- **Escalate:** none.
- **Questions / Decisions:** none need the owner. The orchestrator can take F1's wording fix; moving the case to exit 3 would be a design change.
