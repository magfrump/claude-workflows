Commit: c819b753

# API Consistency Review — branch feat/cc-mod-check

**Scope:** `git diff main...HEAD` at c819b753: the `scripts/cc-mod-check.sh` command line, exit codes, messages and env var; Dockerfile `ARG CLAUDE_CODE_REFRESH`; and the guide text on them
**Date:** 2026-12-22
**Based on:** the code fact-check results in `shared2.md` (22 verified, the rest listed there)

### Baseline Conventions

- **Exit codes.**
  - Host tools (decision log row 58) use 0 success, 1 error or declined, 2 bad usage.
  - `cc-isolated.sh:36-48` adds 3 "found a change" and 4 "could not read everything, or was interrupted". `cc-verify.sh:19-21` adds 3 "the check failed".
  - `scripts/` is looser. `confine-tests.sh` uses 2 for usage and 3 for "primitive unavailable". `live-verify-trailer-scan.sh` uses 2 for every refusal. `dev-cycle.sh` uses 1 for bad usage.
- **Help.** `-h|--help` prints the header comment and exits 0. In the headers I checked, the label is `# Usage:` and the exit list is `# Exit:`.
- **Messages.** `<script-name>: text` on stderr (`board.sh:64`, `live-verify-trailer-scan.sh:83`), or `ERROR:` and `PROBE FAIL (label):` in the host tools.
- **Text from another program or the container.** It is relayed indented, or passed through a control-byte filter, or both (`cc-verify.sh:33-35`, `cc-exit-scan.sh:1356`, `install.sh:305,324,362`, `scan_vis` in the launcher).
- **Env vars.** `CC_<AREA>_<THING>`, read with a `:-` default.
- **Build ARGs.** Upper snake case, and most are also set in `devcontainer.json` `build.args`. The exceptions before this diff are `USERNAME` and the three `SHFMT_*`.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `cc-mod-check.sh` | script | `cc-verify.sh`, `cc-exit-scan.sh`, `cc-push.sh` | `devcontainer-config/cc-*.sh` | Consistent `cc-` prefix. It is the first `cc-*` in `scripts/`, which the payload layer needs |
| `--control` | flag | `--probe`, `--no-loopback`, `--probe-only` | `scripts/confine-tests.sh`, `devcontainer-config/cc-isolated.sh` | Consistent: a bare long mode flag |
| `-h`, `--help` | flag | same | `scripts/build-loop.sh:966`, `scripts/dev-cycle.sh:153` | Consistent |
| exit 0 / 2 / 3 / 4 | exit codes | 0-4 in `cc-isolated`, 0-3 in `cc-verify` | `devcontainer-config/cc-isolated.sh:35-48`, `cc-verify.sh:19-21` | Consistent: 3 is an adverse finding, 4 is "could not finish" |
| `CC_MOD_CHECK_TIMEOUT` | env var | `CC_FIREWALL_LOCK_WAIT`, `FO_TIMEOUT` | `devcontainer-config/*.sh` | Consistent; see F4 for its docs |
| `CLAUDE_CODE_REFRESH` | build ARG | `CLAUDE_CODE_VERSION`, `UV_VERSION`, `ELAN_VERSION` | `devcontainer-config/Dockerfile`, `devcontainer.json:27-55` | The prefix matches. `_REFRESH` is a new suffix for a new kind of value (a cache key). Its placement differs; see F3 |
| `cc-mod-check: …` | message prefix | `board: …`, `live-verify-trailer-scan: …` | `scripts/board.sh:64`, `scripts/live-verify-trailer-scan.sh:83` | Consistent |
| `cc-mod-check: way forward: …` | message label | none as a printed label | none — searched `scripts/*.sh`, `devcontainer-config/*.sh` | New convention; it matters to unit 2, see F1 |
| `# usage:` | header label | `# Usage:` | `scripts/{board,build-loop,dev-cycle,run-tests}.sh` | Inconsistent in case; see F5 |

### Findings

#### F1. Claude's stderr is spliced raw into the message, so it can break or forge the line format unit 2 will rely on

**Severity:** Inconsistent
**Location:** `scripts/cc-mod-check.sh:94`, `scripts/cc-mod-check.sh:133`
**Evidence:**
```
    125|126|127) unsure "claude did not start: $(head -c 300 "$T/err")" ;;
```
```
stale="The probe mods or the log wording may no longer fit this version. $(head -c 300 "$T/err")"
```
**Move:** #4 error consistency, #3 consumer contract
**Confidence:** High on the behaviour (run); Medium on the impact
**Legibility-target:** for-author

Sibling tools keep relayed text distinguishable from their own lines. `cc-verify.sh:33-34` states the rule: "no control bytes, every line indented, so it can neither rewrite the terminal nor forge a RESULT or CHECK line". Here the text is neither indented nor flattened.

I ran the script with a stub `claude` that wrote three stderr lines. The result was exit 4 with these lines on stderr:
```
cc-mod-check: cannot tell whether … no longer fit this version. first line
cc-mod-check: claude 9.9.9 refused all four planted mods (1 s)
third
cc-mod-check: way forward: run it once more; …
```
The second line is the stub's text, yet it reads as the script's own success line. The exit code stays right, so a consumer that branches on status is safe. What suffers is the build log and any line-based reading. The planned `scan_vis` step makes control bytes visible but does not address this.

Ordinary multi-line errors from `claude` also produce unprefixed lines. When `claude` dies by SIGKILL, bash's own `… Killed env -i …` line comes before the first `cc-mod-check:` line (also run), so "the first stderr line is the finding" is false there.

**Recommendation:** Print the finding first, then claude's text on its own indented lines, for example through `sed 's/^/  | /'` as `relay()` does. A cheaper alternative is to flatten newlines with `tr '\n' ' '`. Tell unit 2 to branch on the exit code only.

#### F2. The guide's exit table does not match the script's codes in two rows, and one exit has no recovery step

**Severity:** Minor
**Location:** `guides/devcontainer-setup.md:397-404`
**Evidence:**
```
| 2 | a usage message | The script was called wrongly: a bug in the Dockerfile line. |
```
```
| 4 | `cannot tell` | No verdict: Claude Code did not start, ran out of time, or logs in words the script does not know. The control may still hold, but nothing shows it. |
```
```
1. **On exit 4, launch again.** A slow machine can run out of the 60 seconds.
```
**Move:** #3 documentation drift
**Confidence:** High
**Legibility-target:** for-author

- **Exit 2** also covers a bad `CC_MOD_CHECK_TIMEOUT` (run with `5m`: exit 2). In that case the argument line is fine. The script's own header says only "bad usage", so it has the same gap.
- **Exit 4** omits "interrupted", which the script header lists. It also omits "admitted, did not run", which is fact-check claim 18b. In that case the control is probably not holding, so "may still hold" is too kind.
- **Exit 3 with `--control`** has two causes in the table, but the numbered steps address neither by name. The script's own way forward ("run --control before that file is written") covers only the first cause. An owner whose new version refuses mods by itself gets no instruction.

**Recommendation:** Add the missing causes to rows 2 and 4. Add one step for exit 3 with `--control`: if no earlier step writes the file, the version refuses mods by itself; hold the version and revisit the control step.

#### F3. `CLAUDE_CODE_REFRESH` lives only in the Dockerfile, while its partner `CLAUDE_CODE_VERSION` is set in `devcontainer.json`

**Severity:** Minor
**Location:** `devcontainer-config/Dockerfile:417`
**Evidence:**
```
ARG CLAUDE_CODE_REFRESH=2026-12-22
RUN : "$CLAUDE_CODE_REFRESH" && npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}
```
**Move:** #2 naming and placement, #7 asymmetry
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: tunable build ARGs also set in `build.args`, used in `devcontainer-config/devcontainer.json:27-55`

The two values that decide which Claude Code is installed are now edited in different files, and the guide sends the owner to each in turn (`guides/devcontainer-setup.md:409` and `:428`). Someone who follows the usual pattern may later add the ARG to `devcontainer.json`. That value would then silently override the Dockerfile date, and the guide's refresh instruction would stop working.

Keeping it Dockerfile-only is defensible. It has one place to edit, `SHFMT_*` does the same, and the bats case pins it there.

**Recommendation:** Keep the placement. Add one clause to the comment: "set only here; a value in devcontainer.json would override it". Also say that any new value works, since "today's date" does nothing on a second refresh the same day. The bats regex accepts only a `YYYY-MM-DD` value, so a same-day second refresh needs a different date.

#### F4. `CC_MOD_CHECK_TIMEOUT` is documented only in the script header, although the guide names its default as the likely cause of exit 4

**Severity:** Informational
**Location:** `guides/devcontainer-setup.md:404`
**Evidence:**
```
1. **On exit 4, launch again.** A slow machine can run out of the 60 seconds.
```
**Move:** #3 documentation
**Confidence:** High
**Legibility-target:** for-author

A machine that is always slow is told to retry, and nothing in the guide says the limit can be changed. The header says the variable "limits all claude calls together" but not that a further 5 seconds can pass before a kill. Unit 2 needs that number; today it is only in the research doc ("It can take 65 seconds").

**Recommendation:** Name the variable in step 1, and add "plus up to 5 s to kill a stalled one" to the header line.

#### F5. The header label is `# usage:`, where siblings write `# Usage:`

**Severity:** Informational
**Location:** `scripts/cc-mod-check.sh:6`
**Evidence:**
```
# usage: cc-mod-check.sh [--control | --help]
```
**Move:** #2 naming
**Confidence:** High
**Legibility-target:** for-author

Precedent: `# Usage:` used in `scripts/board.sh:16`, `scripts/build-loop.sh:6`, `scripts/dev-cycle.sh:8`, `scripts/run-tests.sh:15`

Nothing breaks. The scripts that parse `^# Usage:` (`paper-queue.sh:54`, `questions.sh:1050`) read only themselves. A repo-wide grep for `^# Usage:` misses this script. I rated it below Minor because it has no consumer impact.

**Recommendation:** Capitalise it when the file is next edited. Two bats assertions match lowercase `usage: `: the bad-usage cases read the stderr line at `:34`, which can stay as it is, and the `--help` case reads this header, so it would need to change too.

### What Looks Good

- **The exit codes fit the launcher.** 3 and 4 mean the same kind of thing as in `cc-isolated` (adverse finding, could not finish), and 2 is usage as in row 58. Leaving 1 unused is stated and justified, so `devcontainer exec`'s own failure cannot read as a verdict.
- **No collision for unit 2.** `cc-isolated`'s own 3 and 4 describe the exit scan, so the launcher must not pass this script's status through as its own. The design prints `PROBE FAIL (mods)`, and the launcher already exits 1 for a refused launch.
- **Streams are clean.** Success is one line on stdout. Findings, usage errors and "cannot tell" go to stderr. The verdict lines are distinct (`refused all four planted mods` against `LOADED planted mods`).
- **Argument handling is strict.** Unknown, empty and extra arguments all exit 2 before `claude` starts, so a misspelled `--control` cannot run the other mode.
- **The guide pointer resolves for both readers.** The payload includes `guides/`, so the path exists in the repo and under `/opt/claude-workflows`.
- **The change is additive.** No existing flag, code or ARG changed, and no version step is needed.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | Raw claude stderr can break or forge output lines | Inconsistent | `scripts/cc-mod-check.sh:94,133` | High / Medium |
| F2 | Guide's exit rows 2 and 4 incomplete; no step for exit 3 `--control` | Minor | `guides/devcontainer-setup.md:397-404` | High |
| F3 | Refresh ARG set apart from its partner, override risk unstated | Minor | `devcontainer-config/Dockerfile:417` | Medium |
| F4 | Timeout variable and the extra 5 s not in the guide or header | Informational | `guides/devcontainer-setup.md:404` | High |
| F5 | `# usage:` against `# Usage:` | Informational | `scripts/cc-mod-check.sh:6` | High |

### Overall Assessment

The new surface is consistent with the repo's conventions, and closest to those of `devcontainer-config/`, which is where its consumer lives. Nothing is breaking. F1 is the one to fix before unit 2 is written, because it is cheap now and the launcher will relay this output. F2 to F5 are wording edits in place.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the api-consistency-reviewer skill, returned as your final message."
- **Answered:** the command line, exit codes, messages, env var, Dockerfile ARG and guide text were compared with sibling scripts, `devcontainer-config/` and the design's unit 2 contract. I ran `--help`, an unknown flag, a bad timeout, a stub with multi-line stderr, and a stub killed by SIGKILL. The probes have ended and their temp dir is removed.
- **Out of scope:** whether the control works in a real image (needs an image build), security and performance, and unit 2's code. Fact-check claims 3, 17, 21, 28 and 30 are not repeated as findings here.
- **Escalate:** none.
- **Questions / Decisions:** none need the owner. For unit 2: branch on the exit code, never on the text, and do not reuse this script's 3 and 4 as the launcher's own exit status.
