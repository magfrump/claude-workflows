Commit: c17bc193

# API Consistency Review — feat/claude-version-reprobe

**Scope:** `git diff main...HEAD` (3 commits), the surface of the new command `scripts/claude-version-reprobe.sh`, its stored files and its tests
**Date:** 2026-12-25
**Based on:** the merged code fact-check in the shared review block (claims 1 to 14, not repeated here)

No existing interface is changed or removed, so nothing here breaks a consumer. One finding should be fixed before merge: extra arguments are ignored, so `--record --help` overwrites the baseline. The other seven are small.

I ran the script only against argument and setup errors. I did not run the real probes or the bats file.

### Baseline Conventions

Read: `cc-mod-check.sh`, `confine-tests.sh`, `dev-cycle.sh`, `questions.sh`, `run-tests.sh`, `test-run-report.sh`, `approval-reask-scan.sh`, `lite-review.py` and `harness-feedback.py`. Some I read only in the header and argument-parsing parts.

- **Help:** every sibling with a `--help` case accepts `-h|--help` and prints its header comment.
- **Bad arguments:** refused with a non-zero exit, usually naming the argument (`unknown argument: X`, `Unknown option: X`). `cc-mod-check.sh`, the closest sibling, also refuses a second argument and an empty one.
- **Exit codes:** there is no repo-wide scheme.
  - `harness-feedback.py`: 1 is a finding, 2 is usage or unreadable.
  - `run-tests.sh` mostly uses 2 for usage.
  - `cc-mod-check.sh` leaves 1 unused on purpose, uses 3 for "the opposite" and 4 for "cannot tell".
- **Output prefix:** `<script-name>: ` on a script's own verdict lines (`cc-mod-check: `, `confine-tests: `).
- **Environment variables:** named after the script (`CC_MOD_CHECK_TIMEOUT`, `DEV_CYCLE_TODAY`, `HEALTH_CHECK_JOBS`, `BOARD_TODAY`, `QUESTIONS_LIVE`). A bad `CC_MOD_CHECK_TIMEOUT` is refused by name, and its default is in the header.
- **`runs/`:** mostly dated records of one experiment. Copied code ends in `.txt`.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `claude-version-reprobe.sh` | command | `cc-mod-check.sh`, `skill-usage-report.sh`, `approval-reask-scan.sh` | `scripts/*.sh` | Consistent: kebab-case, ends in what it does |
| `--record` | flag | `--control`, `--probe`, `--git-exec-baseline` | `scripts/{cc-mod-check,confine-tests,dev-cycle}.sh` | Consistent: one word, a mode |
| `--help` without `-h` | flag | `-h\|--help` | `scripts/{cc-mod-check,confine-tests,dev-cycle,run-tests,build-loop}.sh` | Inconsistent, finding 2 |
| `REPROBE_DIR` | env | `QUESTIONS_LIVE`, `BOARD_REGISTRY`, `PAPER_QUEUE` | `scripts/{questions,board,paper-queue}.sh` | Acceptable short form |
| `REPROBE_SESSION_LIMIT`, `REPROBE_TOTAL_LIMIT` | env | `CC_MOD_CHECK_TIMEOUT`, `HEALTH_CHECK_LOCK_WAIT` | `scripts/{cc-mod-check,health-check}.sh` | Acceptable names; their handling is finding 3 |
| `claude-version-reprobe: ` | prefix | `cc-mod-check: `, `confine-tests: ` | same scripts | Consistent |
| `match`, `differs`, `could not run` | verdict line | `cannot tell`, `refusing to run` | same scripts | As the brief asks |
| `RAN`, `PROMPTED`, `DENIED` | verdict | the same three words | `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv` | Consistent, kept |
| `BLOCKED`, `LANDED`, `OTHER`, `AGREES`, `MOVED` | verdict | the three above | same file | Consistent shape; explained in the header |
| `expected.tsv` | file | `expected/retest-verdicts.tsv`, `recorded-verdicts.tsv` | `runs/**/*.tsv` | Consistent name |
| `probes.json` | file | `p9-cmds.json.txt`, `p10-cmds.json.txt` | `runs/probe-rerun-2-1-354-2026-12-22/harness/` | Acceptable |
| `driver.py.txt`, `fakeapi.py.txt`, `hook.py.txt` | file | `fakeapi.py.txt`, `replay.py.txt` | `runs/**/*.py.txt` | Consistent |
| `runs/claude-version-reprobe/` | folder | `runs/probe-rerun-2-1-354-2026-12-22/`, `runs/cross-model/`, `runs/review-arms/` | `runs/` | Mostly dated siblings, finding 8 |
| `claude-version-reprobe.bats` | test | `cc-mod-check.bats` | `test/scripts/*.bats` | Consistent, with its `@category` tag |

### Findings

#### 1. Extra arguments are ignored, so `--record --help` overwrites the baseline

**Severity:** Inconsistent
**Location:** `scripts/claude-version-reprobe.sh:39-45`
**Move:** 4 (error consistency), 9 (safety)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
case "${1:-}" in
...
  ''|--record) ;;
```
```
exec python3 -I /dev/fd/3 "$ROOT" "${1:-}" 3<<'PY' < /dev/null
```

Only `$1` is read. With `REPROBE_DIR` at an empty folder, both `--record --help` and `"" junk` went past the argument check and failed only at the missing `probes.json`. With the real folder, `--record --help` or `--record --dry-run` would run all probes and replace `expected.tsv`.

The closest sibling refuses this: `[ $# -le 1 ] || usage "takes at most one argument"` and `"") [ $# -eq 0 ] || usage "empty argument"` (`scripts/cc-mod-check.sh:40-42`). It matters more here, because `--record` is the one mode that writes. Git can restore the file.

**Recommendation:** Add `[ $# -le 1 ]` before the `case`, going to the same usage line and exit 2. Add one test line for it, since the tests have no bad-usage case at all.

#### 2. `-h` is refused, and a bad argument is not named

**Severity:** Minor
**Location:** `scripts/claude-version-reprobe.sh:40-42`
**Move:** 2 (naming), 4 (error consistency)
**Confidence:** High
**Legibility-target:** for-author

Precedent: `-h|--help` used in `scripts/{cc-mod-check,confine-tests,dev-cycle,run-tests,build-loop,test-run-report,approval-reask-scan}.sh`

Evidence:
```
  --help) sed -n '2,/^set -u/{/^set -u/d;s/^# \{0,1\}//;p}' "$0"; exit 0 ;;
```

All seven shell siblings with a help case take both forms. Here `-h` gives the usage line and exit 2. A wrong option prints only the usage line, where most siblings name the argument.

**Recommendation:** Write `-h|--help)`, and put `unknown argument: $1` in the message.

#### 3. A bad time limit is reported as a Python error that does not name the variable, and the defaults are undocumented

**Severity:** Minor
**Location:** `scripts/claude-version-reprobe.sh:186-187`, header `:35-36`
**Move:** 4 (error consistency)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
    limit = int(os.environ.get("REPROBE_SESSION_LIMIT") or 60)
    end = time.monotonic() + int(os.environ.get("REPROBE_TOTAL_LIMIT") or 300)
```
Output with `REPROBE_SESSION_LIMIT=abc`:
```
claude-version-reprobe: could not run: ValueError: invalid literal for int() with base 10: 'abc'
```

It fails closed with exit 2, which is right. `cc-mod-check.sh:48` names the variable and the allowed range, and its header gives the default. Here the reader learns neither, and the header does not give 60 and 300. The variables are described as being for the tests, so few people will meet this.

**Recommendation:** Put "(seconds, default 60 and 300)" in the header. Naming the variable in the error is optional.

#### 4. The installed copy of this script cannot run, and nothing says so

**Severity:** Minor
**Location:** `scripts/claude-version-reprobe.sh:38`, `:188`; header `:14-36`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

Evidence: `devcontainer-config/install.sh:146` ships the whole `scripts` folder but not `runs`:
```
CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)
```
A copy with no `runs/` beside it printed:
```
claude-version-reprobe: could not run: FileNotFoundError: [Errno 2] No such file or directory: '.../runs/claude-version-reprobe/probes.json'
```

After the next image build, `~/.claude/scripts/claude-version-reprobe.sh` will exist and always exit 2. `questions.sh` and `dev-cycle.sh` say in their headers that the installed copy serves any project, and `cc-mod-check.sh` has a "WHERE THIS RUNS" paragraph. The proposed watch line uses the repo path, so the planned caller is not affected. The wrong conclusion would be that the probes are broken.

**Recommendation:** One header sentence: "Run it from a checkout of this repo; the installed copy has no `runs/` folder and says it could not run."

#### 5. A missing `probes.json` and a missing `expected.tsv` are reported in different forms

**Severity:** Minor
**Location:** `scripts/claude-version-reprobe.sh:188`, `:202-203`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
    probes = json.loads(read(DIR + "/probes.json"))
```
```
            raise CouldNotRun("cannot read expected.tsv: %s" % e)
```

The two files are a pair in the same folder. One gives `cannot read expected.tsv: ...`, the other an exception class name, which the script's own comment calls "a bug". For broken JSON, the message would not name the file at all. The exit code is right in both cases.

**Recommendation:** Read both files under the same `cannot read ...` message. This also improves the text in finding 4.

#### 6. `--record` says there are no stored results, and does not say what it replaces

**Severity:** Minor
**Location:** `scripts/claude-version-reprobe.sh:192-193`, `:211`, `:233-236`
**Move:** 7 (asymmetry)
**Confidence:** High on the code, read and not run
**Legibility-target:** for-author

Evidence:
```
    want, was = {}, "none"
    if not RECORD:
```
```
    print("Claude Code %s; stored results are from %s" % (version, was), flush=True)
```

In record mode the old file is never read, so the first line says `stored results are from none` even when `expected.tsv` exists. The last line gives no count of changed rows. The research doc's procedure runs `--record` right after a `match`. If a row came out differently on that second run, it would be stored with exit 0, and only `git diff` would show it.

**Recommendation:** At least do not print the "stored results are from none" part in record mode. Better, if it stays small: read the old file when it can be read, print the `differs:` lines, and end with `recorded 243 probes on X (N changed)`.

#### 7. The repo's list of live headless `claude -p` callers does not name this script

**Severity:** Minor
**Location:** `CLAUDE.md:10` (not in the diff); new caller at `scripts/claude-version-reprobe.sh:137-141`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence: ``- A headless `claude -p` call (live ones: `scripts/lite-review.py`, `scripts/cc-mod-check.sh`, `test/skills/generate-reports.bash`) never passes `--bare` ``

This branch adds a fourth live caller. It follows the rule: no `--bare`, `--strict-mcp-config` passed, an explicit `--tools` list, and results judged by the envelope. The list goes stale on merge. The instruction file is outside the brief's `Paths:`, so the loop should not edit it.

**Recommendation:** Name it in the marker body as a one-line follow-up for the dev cycle.

#### 8. `runs/` now holds live inputs of a script

**Severity:** Informational
**Location:** `runs/claude-version-reprobe/`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

No existing precedent in `scripts/*` for a script that reads its required inputs from `runs/` (searched for `runs/` in every script and bats file)

Evidence: `DIR = os.environ.get("REPROBE_DIR") or ROOT + "/runs/claude-version-reprobe"`

Other scripts only write there or mention it. One test, `test/lever-measurement-drift.bats`, reads a record from it. Most folders there are dated and finished. The undated name does signal that this one is current, and the brief chose the place. The risk is that a later cleanup archives it as an old run. Severity was dropped one tier for lack of precedent.

**Recommendation:** None required. The header already names the folder and its files.

### What Looks Good

- The last line and the exit code agree and match the brief: 0, 1 and 2. A crash also becomes `could not run`, exit 2.
- The header deals with the reason `cc-mod-check.sh` avoids exit 1: "With no such line there is no answer, whatever the exit code."
- `could not run` goes to stdout, where `cc-mod-check.sh` and `confine-tests.sh` use stderr for the same case. Here the last line is the contract, so one stream is the better choice, and it is documented.
- `--help` prints the whole header, 35 lines, and stops at the right place.
- The three old verdict words are kept with their meaning, and each new one is defined in the header.
- `expected.tsv` holds its version in its first line, which is what the proposed watch condition compares. Calls are stored as JSON, and a bad or repeated row is refused.
- The stub `claude` refuses arguments and environment names the script should not send, as the repo's test rules ask.
- The `.txt` endings, test location and `@category` tag follow the house rules.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Extra arguments ignored; `--record --help` records | Inconsistent | `scripts/claude-version-reprobe.sh:39-45` | High |
| 2 | `-h` refused, bad argument not named | Minor | `scripts/claude-version-reprobe.sh:40-42` | High |
| 3 | Bad time limit not named, defaults undocumented | Minor | `scripts/claude-version-reprobe.sh:186-187` | High |
| 4 | Installed copy cannot run, not stated | Minor | `scripts/claude-version-reprobe.sh:38` | High |
| 5 | Missing `probes.json` reported unlike `expected.tsv` | Minor | `scripts/claude-version-reprobe.sh:188` | High |
| 6 | `--record` says stored results are from "none" | Minor | `scripts/claude-version-reprobe.sh:192-211` | High |
| 7 | List of live `claude -p` callers goes stale | Minor | `CLAUDE.md:10` | High |
| 8 | `runs/` holds live script inputs | Informational | `runs/claude-version-reprobe/` | Medium |

### Overall Assessment

The command fits the repo's conventions in its name, prefix, header, verdict words, file endings and tests. The gaps are at the argument boundary, where `cc-mod-check.sh` already has the pattern to copy. Findings 1 and 2 take about two script lines and one test line; findings 3 and 4 are header text. Findings 5 and 6 are optional given the size limit (419 lines against about 400). Finding 7 belongs to a follow-up outside this branch.

## Goal-Alignment Note

- **Success criterion:** "a markdown report, first line `Commit: c17bc193`, structured per the api-consistency-reviewer skill."
- **Answered:** options, exit codes, last line, output prefix, environment variables, file formats, and file names and places, each compared with existing scripts and tests.
- **Out of scope:** the fact-check's claims 1 to 14, and the correctness of the probe verdicts. I did not run the real probes or the bats file.
- **Escalate:** finding 1 before merge; finding 7 needs a file outside the brief's paths, so it goes to the dev cycle.
