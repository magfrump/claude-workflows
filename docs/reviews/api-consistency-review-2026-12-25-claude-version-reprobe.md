Commit: 282ac347

# API Consistency Review: feat/claude-version-reprobe

**Scope:** `git diff main...HEAD` at 282ac347: command line, exit codes, output lines, environment variables, `expected.tsv`, `probes.json`, and the documented reader (the Q-492 line in the research doc)
**Date:** 2026-12-25
**Based on:** the merged fact-check in the shared review block. Its 14 claims are not re-reported; I found no stated cause or fix among them to be wrong.

There are no Breaking findings. Three are Minor and three Informational.

## Baseline Conventions

I read the headers and argument handling of `cc-mod-check.sh`, `confine-tests.sh`, `live-verify-trailer-scan.sh`, `approval-reask-scan.sh` and `dev-cycle.sh`. I grepped the rest of `scripts/`.

- **Help:** `-h|--help` prints the header comment with `sed` or `awk`, exit 0.
- **Messages:** `scriptname: text`, with usage errors on stderr.
- **Exit codes:** there is no repo-wide table, so each header states its own.
  - `cc-mod-check.sh`, the nearest sibling, uses 0 / 2 usage / 3 opposite / 4 cannot tell, and leaves 1 unused.
  - `live-verify-trailer-scan.sh` uses 0/2.
  - `dev-cycle.sh` and `approval-reask-scan.sh` use 1 for refusals.
- **Environment knobs:** script-name prefix plus a noun suffix. The one directly comparable knob is `CC_MOD_CHECK_TIMEOUT`, which is validated and named in its error.
- **Probe result files:** tab-separated `probe`, `VERDICT`, detail, call (`runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `claude-version-reprobe.sh` | command | `cc-mod-check.sh`, `live-verify-trailer-scan.sh` | `scripts/*.sh` | Consistent: kebab-case noun phrase |
| `--record` | flag | `--control`, `--probe` | `scripts/cc-mod-check.sh`, `scripts/confine-tests.sh` | Consistent: single bare-word mode flag |
| `REPROBE_DIR` | env | `SKILLS_DIR`, `WORKFLOWS_DIR`, `CC_WEB_TAINT_DIR` | `scripts/`, `hooks/` | Consistent |
| `REPROBE_SESSION_LIMIT`, `REPROBE_TOTAL_LIMIT` | env | `CC_MOD_CHECK_TIMEOUT`, `FO_TIMEOUT` | `scripts/cc-mod-check.sh` and other files under `scripts`, `hooks`, `test`, `devcontainer-config` | Suffix differs (`_LIMIT`, not `_TIMEOUT`). Two test-only knobs with stated units; not worth a finding |
| `note:` | output prefix | `note:` | `scripts/live-verify-trailer-scan.sh:195-198` | Consistent |
| `weaker:`, `differs:`, `did not run:` | output prefix | none | none: searched echo/print/printf/say lines in `scripts/` | New vocabulary (finding 5) |
| `RAN`, `PROMPTED`, `DENIED`, `OTHER` | verdict | same words | `runs/probe-rerun-2-1-354-2026-12-22/expected/*.tsv` and the research doc | Consistent; `RAN` seen directly, the others not opened |
| `BLOCKED`, `LANDED`, `AGREES`, `MOVED` | verdict | upper-case words above | as above | Consistent in form, each defined in the header |
| `# Claude Code`, `# probes`, `# hooks` | file header | plain column-name row, or none | `runs/**/*.tsv` | New, documented at header lines 20-21, validated by the reader |
| `name`, `mode`, `settings`, `files`, `calls` | JSON fields | none | none: searched JSON inputs only as far as the older harness's `CMDS.json` list | New format (finding 3) |

## Findings

#### 1. A bad time limit gives an error that does not name the variable

**Severity:** Minor
**Location:** `scripts/claude-version-reprobe.sh:216-217`
**Move:** 4, error consistency
**Confidence:** High (ran it with a stub `claude`)
**Legibility-target:** for-author

**Evidence:**
```
    limit = int(os.environ.get("REPROBE_SESSION_LIMIT") or 60)
    end = time.monotonic() + int(os.environ.get("REPROBE_TOTAL_LIMIT") or 300)
```
`REPROBE_SESSION_LIMIT=abc` printed `could not run: ValueError: invalid literal for int() with base 10: 'abc'`. With `-5` it printed `TimeoutExpired: Command '[.../claude', '--version']' timed out after -5 seconds`, which blames `claude`. `cc-mod-check.sh` checks its own limit and says `CC_MOD_CHECK_TIMEOUT is not a number of seconds from 1 to 9999: ...`. The exit code (2) and the last line are correct, so this can never pass for a match. The variables are documented as being for the tests.

**Recommendation:** Optional. One `CouldNotRun` that names the variable would do. Given the size limit, leaving it is reasonable.

#### 2. Usage errors differ from the sibling, and from the header's own promise about the last line

**Severity:** Minor
**Location:** `scripts/claude-version-reprobe.sh:47-52`, header lines 9-15
**Move:** 4, error consistency
**Confidence:** High (ran it)
**Legibility-target:** for-author

**Evidence:**
```
[ $# -le 1 ] || set -- "$*"
...
  ''|--record) ;;
  *) echo "claude-version-reprobe: unknown argument: $1 (usage: [--record | --help])" >&2; exit 2 ;;
```
- **Too many arguments:** `--record --help` is reported as one unknown argument, `--record --help`. `cc-mod-check.sh` says `takes at most one argument`.
- **Empty argument:** a lone `""` starts a full run. `cc-mod-check.sh` refuses it as `empty argument`.
- **Last line:** the header lists bad usage under `2  could not run`, but this line does not contain `could not run`, and it goes to stderr. The other exit-2 paths I ran print that phrase on stdout.

A caller who follows "With no such line there is no answer" still reaches the right conclusion. The effect is confusion, not a wrong answer.

**Recommendation:** The smallest fix is to change "(also bad usage)" in the header to "(also bad usage, with a usage line on stderr instead)". The other two points can stay.

#### 3. `probes.json` is meant to be edited by hand, but its special values are not documented

**Severity:** Minor
**Location:** `scripts/claude-version-reprobe.sh:19`, `:93`, `:139`, `:151-154`; `docs/working/research-2026-12-25-claude-version-reprobe.md:123`
**Move:** 3, consumer contract
**Confidence:** High on the missing documentation, Medium on impact
**Legibility-target:** for-author

**Evidence:** The research doc says: "**To add or change a probe**, edit `probes.json` by hand; it is the source." The script header describes the file only as "each session's settings, mode and calls". These rules appear only in the code:
- `if settings == "wiring":` loads the shipped rules and guard. Any other string is written to `settings.json` as it is, with no error from the script.
- `if text.startswith("-> "):` makes a link instead of a file.
- `@T@` stands for the session folder.
- `c["input"][key] = "reprobe %d\n" % i` overwrites every `content`, `new_string` and `new_source`, so an editor's text there never reaches the call.
- The same tool and path twice in one session is refused, even when the contents differ, because `label()` ignores content.

The last two are likely to surprise an editor. A mistyped `"wiring"` in a shipped session should show as `weaker:` rows, but only after someone has already run `--record`, because the probe hash forces that step first.

**Recommendation:** Add one sentence to the "To add or change a probe" bullet. It costs no code lines: `"settings": "wiring"` loads `hooks/`, `@T@` is the session folder, a file text of `-> x` makes a link, and the script supplies the text of every write.

#### 4. Exit code 1 means "differs", where the sibling keeps 1 free

**Severity:** Informational
**Location:** `scripts/claude-version-reprobe.sh:11`, `:15`
**Move:** 4, error consistency
**Confidence:** High on the difference, Low on impact
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `#   1  differs (N): every probe ran, N came out otherwise.` against `cc-mod-check.sh:18`: `#       1 not used, so that an ordinary error cannot pass for a verdict`.

An ordinary failure before the Python program's own handler, such as an interpreter that cannot start, can also exit 1. The header covers this: "With no such line there is no answer, whatever the exit code". The only documented reader acts on the last line. The 0/1/2 scheme also matches `diff` and `cmp`, and the error direction is a false alarm, never a false match.

**Recommendation:** No change. A future caller in the dev cycle should read the last line, not the exit code alone.

#### 5. Several line kinds the reader depends on are not in the header

**Severity:** Informational (Minor, lowered one tier for no precedent)
**Location:** `scripts/claude-version-reprobe.sh:9-15`, `:242`, `:264`, `:268`
**Move:** 2, naming, and 3, consumer contract
**Confidence:** High
**Legibility-target:** for-author

No existing precedent in echo/print/printf/say lines of `scripts/` for `weaker:`, `differs:` or `did not run:`

**Evidence:** `print("did not run: %s | %s" % (name, json.dumps(call)))` and `print("note: hooks/ changed since expected.tsv was stored; ...` The header explains only `weaker:` and `differs:`. The Q-492 line tells its reader to look for `did not run`, and a later bullet names the `note:` line. The words are clear when read. Separately, the ` | ` separator is not safe to split on: 8 stored calls contain ` | ` themselves. This harms nobody today, since the documented reader is an agent reading text.

**Recommendation:** Optional. Name `did not run:` and `note:` in the header. Any future parser should match on the prefix and the final counts, not split fields.

#### 6. `--record` has already replaced the file when its count is not zero

**Severity:** Informational
**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:116`; `scripts/claude-version-reprobe.sh:273-276`
**Move:** 9, safety of writes
**Confidence:** High on the behaviour (by reading), Low on how often it happens
**Legibility-target:** for-author

**Evidence:** "`match`: run it again with `--record`; if it ends in `(0 changed, 0 weaker)`, commit the new `expected.tsv`, done." The line does not say what to do otherwise. By then `put(EXPECTED, ...)` has overwritten the stored results, and the exit code is 0. A rerun would compare against the new results and report a match. The changed rows are listed and git holds the old file, so nothing is lost.

**Recommendation:** Add a short clause: "otherwise restore it with `git checkout` and treat it as `differs`".

## What Looks Good

- The script name, the flag shape, `-h|--help` printing the header, the `scriptname:` message prefix and the `note:` prefix all match the siblings.
- The strings quoted in the Q-492 line match what the code prints: `match`, `differs`, `could not run`, `(0 changed, 0 weaker)`, `weaker:`, `did not run` and `scratch-folder`.
- The version in the first line of `expected.tsv` is directly comparable with `claude --version`.
- Writing and reading `expected.tsv` are symmetric. The reader rejects malformed and repeated rows, and JSON-encoding the call keeps tabs out of the columns.
- The verdict counts appear in both the `differs` and the `could not run` last lines, so partial results stay visible.
- This is a new command with no callers, so nothing breaks and no version change is needed.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Bad time limit does not name the variable | Minor | `scripts/claude-version-reprobe.sh:216-217` | High |
| 2 | Usage errors differ from the sibling and the header | Minor | `scripts/claude-version-reprobe.sh:47-52` | High |
| 3 | Special values in `probes.json` undocumented | Minor | `docs/working/research-2026-12-25-claude-version-reprobe.md:123` | High / Medium |
| 4 | Exit 1 is a verdict here, unused in the sibling | Informational | `scripts/claude-version-reprobe.sh:11` | High / Low |
| 5 | `did not run:` and `note:` not in the header | Informational | `scripts/claude-version-reprobe.sh:9-15` | High |
| 6 | No instruction for a `--record` with changes | Informational | `docs/working/research-2026-12-25-claude-version-reprobe.md:116` | High / Low |

## Overall Assessment

The command is consistent with the repo's other scripts, and its documented reader matches its output. Nothing here should hold the merge. If the author is editing anyway for the fact-check's items, findings 2, 3 and 6 are one sentence each. Finding 1 needs code and can be left. No claim needs routing to code-fact-check: I ran the error cases myself with a stub `claude`, and did not use the one allowed real run. My probes left no files in their temp folder.

## Goal-Alignment Note

- **Success criterion:** "a markdown report, first line `Commit: 282ac347`, structured per the api-consistency-reviewer skill."
- **Answered:** command line, exit codes, output lines, environment variables, both file formats, and the Q-492 reader line, each against sibling scripts.
- **Out of scope:** the fact-check's 14 claims, already being fixed; security, performance and test coverage.
- **Escalate:** none.
