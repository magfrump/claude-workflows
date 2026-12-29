Commit: 7ff7a8da

# Code Fact-Check Report

**Repository:** /workspace (worktree /workspace/.worktrees/wt-2026-12-29-no-early-exit-pipes-in-tests)
**Scope:** `git diff main...HEAD`: the commit message, `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md`, `test/cc-isolated-functions.bats`
**Checked:** 2026-12-29
**Commit:** 7ff7a8da
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 25
**Summary:** 20 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim is wrong in a way that touches the fix. The four "mostly accurate" items are small wording or completeness gaps in the research doc. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and nothing qualifies for a new entry.

**Shorthand**
- `DOC` = `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md`
- `FC` = `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/fc`

**Provenance of the executed runs** (2026-12-29, about 23:04 to 23:07 UTC)

| Run | Command | cwd | Exit | Output |
|---|---|---|---|---|
| R1 | `python3 ../mk.py FC/{old,new}repo FC/mk-{old,new}`, then `bats mk-{old,new}/test/padded.bats`. `oldrepo` holds `git show main:test/cc-isolated-functions.bats` | FC | 1 and 1 (both expected) | `FC/mk.log` |
| R2 | `bash persearch.sh`: my own script. It takes the 12 removed and 12 added lines from `git diff` and evaluates each under `pipefail` on four texts | FC/x | 0 | `FC/x/persearch.log` |
| R3 | `bash headsub.sh` | FC/x | 0 | `FC/x/headsub.log` |
| R4 | `bash mem.sh WORKTREE N` for N = 100, 5000, 40000 | FC/mem | inner 0, 0, 141 | `FC/mem/mem.log`, `FC/mem/out.40000` |
| R5 | `bats a.bats` (options in bats' own test shell) | FC/pf | 0 | `FC/pf/pf.log` |
| R6 | `python3 FC/bodies_fc.py` (my own reader of `-c` bodies; it joins adjoining quoted pieces) | worktree | 0 | `FC/bodies.log` |
| R7 | `bats -f '…' test/cc-isolated-functions.bats` (the 6 changed tests and the rebuild-hint test) | worktree | 0, 7 of 7 ok | `FC/real.log` |
| R8 | `scripts/confine-tests.sh --probe`; `bats --count test/cc-isolated-functions.bats` | worktree | 3; count 224 | `FC/gates.log` |
| R9 | `scripts/hermeticity-lint --root .` | worktree | 0 | `FC/lint.log` |
| R10 | `bats yes.bats` | FC/mem | failed with 141 (expected) | `FC/mem/yes.log` |

---

## Claim 1: "All 12 such searches now read a here-string: same pattern, options and text"

**Location:** commit 7ff7a8da message; `DOC:7-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count (12; ten expect a match, two expect none) and equal results of each old/new pair on short text and equal text searched; does not establish anything about the scripts that produce the searched text.

R2 found 12 removed and 12 added searches. On short text, each old/new pair gave the same status with and without a match (0/0 and 1/1). With a match followed by about 470 KB, every old form gave 141 and every new form gave 0. With no match, both gave 1.

The two that expect no match are `if grep -qx "$item" <<< "$enf"; then` (`test/cc-isolated-functions.bats:1075`) and `if grep -qx "${copied%/}" <<< "$host"; then` (`:1084`). The other ten are plain assertions or `|| { … return 1; }`.

**Evidence:** `test/cc-isolated-functions.bats:161-165`, `test/cc-isolated-functions.bats:1075`, `test/cc-isolated-functions.bats:1082`, `test/cc-isolated-functions.bats:1084`, `FC/x/persearch.log`

---

## Claim 2: "no unsafe place found in any other test file"

**Location:** commit 7ff7a8da message; `DOC:9`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every tracked `.bats`, `.bash` and `.sh` file under `test/`: shells that source a script which sets `pipefail`, `-c` bodies, and stubs that replace a pipe reader; does not establish that the scripts under test are free of the fault when tests call them.

My search used a different method from the author's:
- **`-c` bodies.** R6 read 140 bodies, 76 of which source a file or set `pipefail`. Three contain a pipe: `run_pty`, `run_pty_feed`, and `env | grep "^GIT_" | sort` at `test/scripts/build-loop-orchestrator.bats:452`. The last reads to the end, and the file it loads does not set the option at top level.
- **In-shell sources.** Only the four files in Claim 8 turn the option on.
- **Stubs that exit without reading their input.** Two `claude` stubs do so under `generate-reports.bash`'s `pipefail`: `echo "Not logged in"\nexit 1` (`test/generate-reports.bats:333` and `:392`). They are safe. The stub is the last command and exits 1, so the pipeline's status is 1 whatever happens to the writer, and the tests expect "claude exited 1". The other `claude` stubs I read run `cat` first. The `tr`, `awk` and `perl` stubs that exit early also exit non-zero on purpose (paraphrased — no quote available because the behavior spans several stub files).

Confidence is medium because this claims an absence, and the stub sweep was by pattern.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:452`, `test/generate-reports.bats:333`, `test/generate-reports.bats:392`, `test/scripts/build-loop-check.bats:323`, `FC/bodies.log`

---

## Claim 3: "That script runs `set -euo pipefail`, and bats runs `setup()` and the test in one shell, so every test in the file has `pipefail` on … it dies of a broken pipe (141)"

**Location:** `DOC:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the option state in the test shell and the 141 result; does not establish how often the unpadded tests failed on a loaded machine.

`set -euo pipefail` is at `devcontainer-config/cc-isolated.sh:83`, and `source "$CONFIG_SRC/cc-isolated.sh"` is in `setup()` at `test/cc-isolated-functions.bats:34`. R1's old copy failed with "failed with status 141" in tests whose only source line is in `setup()`.

The cited `docs/working/research-2026-10-29-skill-frontmatter-flake.md` exists and records "PIPESTATUS `141 0` (echo killed by SIGPIPE, grep matched)" at `:27`.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `test/cc-isolated-functions.bats:34`, `docs/working/research-2026-10-29-skill-frontmatter-flake.md:27`, `FC/mk.log`

---

## Claim 4: "H1: with text longer than a pipe holds after the match, these searches misread their match every time … confirmed … the 'before' run shows one failure per test, not one per search"

**Location:** `DOC:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 12 old forms with about 470 KB after the match; does not establish the loss rate for texts near the pipe's size.

The author's script reaches only the first of the five searches in the `compute_manifest` test, as the doc says. R2 ran each of the 12 old forms alone, and all gave 141. That closes the gap the doc leaves open.

**Evidence:** `FC/x/persearch.log`, `FC/mk.log`

---

## Claim 5: the reproduction's description and the before/after table

**Location:** `DOC:20-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all nine rows, the seven-test and two-planted-copy description, and the padding size; does not establish the state of searches that a "before" test never reaches (Claim 4 covers those).

I rebuilt both sides, taking "before" from `main`. All nine rows match:
- **Before:** rows 1 to 5 fail with status 141. Row 6 fails with "PAYLOAD item not hashed: devcontainer.json". `head -1` passes. The planted `cc-push.sh` is missed, and that test then fails on the lookup. The planted COPY passes.
- **After:** rows 1 to 7 pass. The planted rows fail with "in both lists: cc-push.sh" and "the image COPYs host tool init-firewall.sh".

The filler is 468,893 bytes ("about 470 KB"). The author's five "before" logs have one checksum, and so do the five "after" logs. `mk.py` proves what the doc says it proves.

**Evidence:** `FC/mk.log`, `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/mk.py`

---

## Claim 6: "the two searches that expect no match still fail when they should … The `cc-sni-proxy.py`, `claude-home/hooks/h.sh`, `claude-home/link` and `Next: cc-isolated` searches each then fail"

**Location:** `DOC:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the new search forms with the wanted text absent; does not establish the contents of the author's second scratch file, which I did not run.

R1's last two rows show the first half. For the second half, R2 gives `new=1` for searches 3, 9, 11 and 12 (the four named) on both short and padded text without the wanted string. The same holds for the other eight.

**Evidence:** `FC/mk.log`, `FC/x/persearch.log`

---

## Claim 7: "`rg SHELLOPTS` finds nothing in the tests or the scripts, so no child shell inherits the option that way. bats 1.8.2 sets it in its own launcher process, not in the shell that runs a test"

**Location:** `DOC:42`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the installed bats 1.8.2 and this repo's `test/`, `scripts/`, `hooks/` and `devcontainer-config/`; does not establish other bats versions or a caller that exports `SHELLOPTS`.

`set -euo pipefail` is at `/usr/bin/bats:3` and `set -o pipefail execfail` at `/usr/libexec/bats-core/bats:456`. The test runner has only `set -eET` (`/usr/libexec/bats-core/bats-exec-test:2`). R5 confirms that a plain test has the option off, and that a `bash -c` child of a test that sourced the launcher also has it off. The search for `SHELLOPTS` returned nothing.

**Evidence:** `/usr/bin/bats:3`, `/usr/libexec/bats-core/bats:456`, `/usr/libexec/bats-core/bats-exec-test:2`, `FC/pf/pf.log`

---

## Claim 8: "only four test files turn `pipefail` on in the test's own shell", and the reader table for them

**Location:** `DOC:44-58`, `DOC:106`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every in-shell `source`, `.` and `load` under `test/`, and each `|` in the four files; does not establish pipes inside launcher functions those tests call.

The four are:
- `cc-isolated-functions.bats:34`, `cc-memory.bats:12` and `cc-first-open.bats:22`, all in `setup()`
- `cc-push.bats:681` and `:779`, in two tests

Every other in-shell source loads a file with no top-level `pipefail` (paraphrased — no quote available because the claim covers absence across many files). Examples are `cc-exit-scan.sh`, `cc-gitdir.sh`, `skill-paths.sh`, `hermetic-env.bash` and `runner-contract.bash`.

The pipes match the table. `cc-memory.bats` has none, `cc-first-open.bats` has only `tee`, and the two `cc-push.bats` tests have none. In the main file only the two `head -1` reads stop early. One test also has its own `set -o pipefail` (`test/cc-isolated-functions.bats:3193`). It is redundant there and followed by no pipe.

**Evidence:** `test/cc-isolated-functions.bats:34`, `test/cc-isolated-functions.bats:3193`, `test/cc-memory.bats:12`, `test/cc-first-open.bats:22`, `test/cc-push.bats:681`, `test/cc-push.bats:779`

---

## Claim 9: "`head -1` … safe: the test reads the printed line, and the status of a `$(…)` inside `[ ]` or `[[ ]]` is dropped"

**Location:** `DOC:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both test forms under `set -euo pipefail` with 470 KB of trailing text; does not establish safety for `x=$(… | head -1)`, where the status is kept.

R3 passed both `[ "$(echo "$output" | head -1)" = first ]` and the `[[ … ]]` form, while the same pipe on its own gave 141. The two uses are at `test/cc-isolated-functions.bats:441` (`[[ ]]`) and `:467` (`[ ]`). R1 row 7 passes on both sides for the second.

**Evidence:** `test/cc-isolated-functions.bats:441`, `test/cc-isolated-functions.bats:467`, `FC/x/headsub.log`, `FC/mk.log`

---

## Claim 10: the table of bodies that set `pipefail` or load a script that sets it: "safe: no pipe in any body"

**Location:** `DOC:60-70` (rows on `bash -c` bodies and on files where "the word is in a comment or in searched text")
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the verdict and the file lists of these rows; does not establish pipes inside functions the bodies call.

The "safe" verdict holds: R6 found no pipe in any listed body. The file list is incomplete under a heading that reads "Every place looked at". `test/cc-host-tool-sources.bats:57` also loads a script that sets the option:

```bash
hosts="$(bash -c 'source "$1"; host_tool_files' _ "$dir/cc-isolated.sh")"
```

It has no pipe, so it is safe too. The precise version adds that file to the "bodies that load a script which sets it" row.

**Evidence:** `test/cc-host-tool-sources.bats:57`, `FC/bodies.log`

---

## Claim 11: "`run_pty` and `run_pty_feed` … safe: not a search. The writer sends a few short answers that `install.sh` waits for, and `tr` reads to the end"

**Location:** `DOC:65`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the shape of the two helpers and whether the installer always waits for the answers; does not establish timing on a loaded machine, and I did not run `install-host.bats`.

The bodies are as described (`test/install-host.bats:188`, `:196`), and "safe" stands. "That `install.sh` waits for" is not true of every call:
- T39 sends `'n\ny\n'` to a run that is expected to refuse and exit 1: `run_pty 'n\ny\n' env CLAUDE_HOME_DIR="$S/nx/../repo" bash "$INSTALL"` (`:838`).
- T22 sends two answers although the host target is skipped (`:501`).

These are still safe. `run_pty`'s answers go out as a few bytes at once. When the installer exits non-zero, `script -e` passes that status on, and it outranks a writer's 141 because it is further right in the pipe. The precise version is "a few short answers, written at once or at a prompt".

**Evidence:** `test/install-host.bats:186-198`, `test/install-host.bats:501`, `test/install-host.bats:838`, `devcontainer-config/install.sh:835`, `devcontainer-config/install.sh:858`

---

## Claim 12: "`scripts/lib/dev-cycle-read.sh` … sets `pipefail` only inside functions, with `local -`"

**Location:** `DOC:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every `set -o pipefail` in that file; does not establish the pipes inside those functions.

All eight or so uses sit in a function whose `local` line includes `-`, for example `local - out l; set -o pipefail` (`:445`) and `lower_all() { local -; set -o pipefail; …` (`:861`). The two on a line of their own (`:909`, `:1337`) follow `local - mode="$1" …` and `local - ents=() …` in the same function.

**Evidence:** `scripts/lib/dev-cycle-read.sh:445`, `scripts/lib/dev-cycle-read.sh:861`, `scripts/lib/dev-cycle-read.sh:877`, `scripts/lib/dev-cycle-read.sh:907-909`, `scripts/lib/dev-cycle-read.sh:1328-1337`, `scripts/lib/dev-cycle-read.sh:1565-1576`

---

## Claim 13: "`skills/generate-reports.bash` … tests run this script and do not load it. Its one shell pipe goes into `claude`"

**Location:** `DOC:69`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the script's own shell pipes and how tests start it; does not establish every stub's reading behavior (see Claim 2).

The pipe is `printf '%s' "$stdin_text" \` / `| claude "${claude_args[@]}" \` (`test/skills/generate-reports.bash:332-333`). The other `|` characters are case patterns or inside quoted `jq` programs. The tests start it with `run bash "$GEN" demo`, and no `source` or `load` names it.

**Evidence:** `test/skills/generate-reports.bash:127`, `test/skills/generate-reports.bash:332-336`, `test/generate-reports.bats:334`

---

## Claim 14: "45 files there use `| grep -q`. The files in this folder load only `helpers`, `eval-helpers`, … None of these sets `pipefail`"

**Location:** `DOC:74`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count, the list of loaded files and the option state; does not establish the eval suites' results.

The count is right: `rg -l '\| *grep -q' test/skills` gives 45. The conclusion is right: only `generate-reports.bash:127` sets the option in that folder. "Load only" leaves out three things, none of which turns it on in a test's shell:
- `source "$BATS_TEST_DIRNAME/malformed-transcripts.bash"` (`test/skills/mode1-equiv.bats:328`, `:398`, `:438`)
- the runner files, through `source "$RUNNER_FILE"` (`test/skills/generate-reports.bash:164`)
- `scripts/lib/dev-cycle-read.sh`, in a `bash -c` body (`test/skills/code-review-report-names.bats:17`, `:155`, `:159`)

**Evidence:** `test/skills/mode1-equiv.bats:328`, `test/skills/generate-reports.bash:127`, `test/skills/generate-reports.bash:164`, `test/skills/code-review-report-names.bats:155`

---

## Claim 15: "`grep -qx "$item" <<< "$enf"$'\n'"$host"` searches the same text as `printf '%s\n%s\n' "$enf" "$host"`"

**Location:** `DOC:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers byte equality for the two-list form, empty values included; does not establish `echo` for a value that is exactly `-n`, which none of these outputs can be.

R2 compared the bytes of the two forms with `cmp` for ten value pairs (spaces, empty, several lines, a leading dash, a backslash). All ten were the same.

**Evidence:** `test/cc-isolated-functions.bats:1082`, `FC/x/persearch.log`

---

## Claim 16: "a here-string, the form used at the earlier FP-175 fixes", and the statements about FP-009, FP-129, FP-175 and FP-182

**Location:** `DOC:78`, `DOC:84-92`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the entries' text and the form of the two earlier fixes; does not establish that no other entry is related.

- FP-175: `false-missing-field-flake-under-load-echo-pipe-grep-q-sigpipe-141-under-pipefail`, `fix:remove-the-path` (`docs/failure-patterns.md:318`).
- FP-009: `sigpipe-exit-141-no-output-jq-sort-head` (`:152`), which matches "with lost output".
- FP-129: `…grep-exit-1-under-pipefail` (`:272`). FP-182: `…optional-read-under-pipefail-and-set-e-ends-the-script` (`:325`). Both are another non-zero status.
- The earlier fixes b663eb75e and 6b377cb1 both changed pipes to `<<<` (for example `grep -qE '^name:' <<< "$yaml"`).

**Evidence:** `docs/failure-patterns.md:152`, `docs/failure-patterns.md:272`, `docs/failure-patterns.md:318`, `docs/failure-patterns.md:325`, commits b663eb75e and 6b377cb1

---

## Claim 17: "`yes | head` in a test of this file ends in 141 too"

**Location:** `DOC:86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that pipe in a bats test that sourced the launcher; does not establish what the author's first script looked like.

R10: `yes | head -3 >/dev/null` after sourcing `cc-isolated.sh` "failed with status 141".

**Evidence:** `FC/mem/yes.log`

---

## Claim 18: "`scripts/confine-tests.sh --probe` exits 3: 'confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.'"

**Location:** `DOC:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this container; does not establish other hosts.

R8 printed that exact first line, with exit 3.

**Evidence:** `FC/gates.log`

---

## Claim 19: "`scripts/run-tests.sh test/cc-isolated-functions.bats`: 224 of 224 pass"

**Location:** `DOC:101`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the denominator and the seven tests I ran; does not establish that the other 217 pass, because I did not rerun them.

Execution is required for a full pass claim, and my instructions limited me to the tests I needed (the full file takes about 6 minutes). What I have agrees with the claim. `bats --count` gives 224. R7 passed all six changed tests and the rebuild-hint test. The author's own log, `t1.txt`, holds 224 `ok` lines, 0 `not ok` and `rc=0`.

**Evidence:** `FC/gates.log`, `FC/real.log`, `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/t1.txt`

---

## Claim 20: "`scripts/hermeticity-lint --root .`: 151 files, no unstubbed network call"

**Location:** `DOC:102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the lint's result; does not establish hermeticity, which the lint itself calls "triage, not proof".

R9: "151 test file(s) checked, no unstubbed network spawns.", exit 0.

**Evidence:** `FC/lint.log`

---

## Claim 21: "`memory_review` … `mgit … diff … | cat -v | head -c 200000`. When the text is well past 200,000 bytes, `head` stops, the pipe ends in 141, and `set -e` ends the launcher there … before it took the answer"

**Location:** `DOC:107-108`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the function called from a `bash -c` that sources the script; does not establish the exact size at which it starts, or a full launch.

The line is `mgit "$r" diff --cached HEAD --text --no-textconv --no-ext-diff -- | cat -v | head -c 200000` (`devcontainer-config/cc-isolated.sh:906`). The answer is read further down, at `if [ -n "${CC_MEMORY_ANSWER:-}" ]; then ans=$CC_MEMORY_ANSWER`.

R4 with the answer "keep":
- 100 and 5,000 lines: status 0, "memory: kept.", 2 commits.
- 40,000 lines: status 141 after 200,194 bytes of output, no "kept" line, nothing committed.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `devcontainer-config/cc-isolated.sh:896-932`, `FC/mem/mem.log`, `FC/mem/out.40000`

---

## Claim 22: "a launch would stop at this point before Claude starts. After a session, the same call comes before `git_exit_scan`, so the check … would not run", and "as an enforcement file a `Live-verified:` trailer"

**Location:** `DOC:109-110`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order of the calls in `main` and the file's place in the enforcement list; does not establish an end-to-end launch (no container here).

The order in `main` is:

```bash
# devcontainer-config/cc-isolated.sh:1163-1172 (comments left out)
memory_review "$pid" start
local rc=0
trap ':' INT
devcontainer exec "${dc[@]}" claude ${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"} || rc=$?
memory_review "$pid" exit
trap scan_interrupted INT
local scan=0
git_exit_scan "$ws" "$git_before" "$lws" || scan=$?
```

(excerpt ends inside `main()`, which continues to its closing `esac` and `}` — read)

Both `memory_review` calls are bare, so errexit applies. The only traps are on INT, so nothing runs the scan on the way out. `enforcement_files` includes `echo "cc-isolated.sh"` (`:154`).

**Evidence:** `devcontainer-config/cc-isolated.sh:154`, `devcontainer-config/cc-isolated.sh:1163-1180`, `hooks/live-verify-gate.sh:113`

---

## Claim 23: "The other early-stopping readers found in `devcontainer-config/` look safe: they read a line or a few, or their status is not used"

**Location:** `DOC:111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pipes into `head`, `grep -q` and `awk … exit` that I found there; does not establish an exhaustive audit of that folder.

- `init-firewall.sh:714`: `ip route | awk '… exit}' || true`. `:721` reads `ip -4 route get`, which prints a few lines.
- `cc-first-open.sh:300`: `… | head -n "$FO_SHOW" | cut -c1-500 || true`.
- `cc-verify.sh:145` and `:215`: `sed -n 's/^T8=…/p' … | head -1` on a small record file.
- `install.sh:1453`: `printf '%s' "$1" | LC_ALL=C grep -q …`. A value holding a newline has already returned on the line above, so only a single line reaches it.

**Evidence:** `devcontainer-config/init-firewall.sh:714-721`, `devcontainer-config/cc-first-open.sh:300`, `devcontainer-config/cc-verify.sh:145`, `devcontainer-config/cc-verify.sh:215`, `devcontainer-config/install.sh:1449-1454`

---

## Claim 24: "Those in `scripts/` and `hooks/` were judged in `docs/working/research-2026-11-20-pipefail-grep-q.md`"

**Location:** `DOC:111`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the cited doc judged; does not establish the current state of those readers, which the author says were listed and not judged.

"Those" refers to early-stopping readers in general. The cited doc judged the `grep -q` and `grep -m1` sites and one `awk … exit`. It set the `head` class aside: "`| head` readers under pipefail are a related class … these are left for the cycle to weigh" (its "Out of scope, noted" section). The precise version is "the `grep -q` and `grep -m` ones in `scripts/` and `hooks/` were judged in …; it left the `| head` ones unjudged".

**Evidence:** `docs/working/research-2026-11-20-pipefail-grep-q.md` ("Sites" and "Out of scope, noted" sections)

---

## Claim 25: "It turns pipefail on for every test here, so a search reads a here-string: a pipe into `grep -q` can report a match as a failure (FP-175)."

**Location:** `test/cc-isolated-functions.bats:32-33`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the option, the 141 result and the FP-175 reference; does not establish that the file holds no other pipes (it does, and Claims 8 and 9 cover them).

See Claims 3 and 16. After the change, no `| grep -q` is left in the file (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `test/cc-isolated-functions.bats:30-34`, `docs/failure-patterns.md:318`, `FC/mk.log`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 10** (`DOC:60-70`): add `test/cc-host-tool-sources.bats:57` to the row of bodies that load a script which sets `pipefail`. It is safe.
- **Claim 11** (`DOC:65`): `install.sh` does not wait for the answers in every call (T22, T39). Say "a few short answers". The verdict stands.
- **Claim 14** (`DOC:74`): "load only" omits `malformed-transcripts.bash`, the runner files, and `dev-cycle-read.sh` in a `bash -c` body. None turns the option on in a test's shell.
- **Claim 24** (`DOC:111`): the cited doc judged the `grep -q`/`-m` readers and explicitly left the `| head` readers unjudged.

### Unverifiable
- **Claim 19** (`DOC:101`): needs a full run of the file (about 6 minutes). The count and the author's log agree with it.

## Goal-Alignment Note
- Success criterion (restated verbatim): a complete code-fact-check report returned as your final message, structured per the code-fact-check skill.
- Answered: all seven points named in the task. (1) Claims 1, 15. (2) Claims 2, 10, 11, 13. (3) Claims 8, 14. (4) Claim 9. (5) Claims 4, 5, 6. (6) Claims 21, 22. (7) Claims 7, 11, 12, 16. The fix's own claims all hold, and the four wording gaps are in the research doc only.
- Out of scope: the full 224-test run; a real container launch for `memory_review`; judging the current early-stopping readers in `scripts/` and `hooks/`. Nothing was written to the repository, and no process I started is still running.
- Escalate: orchestrator, for two items. The `memory_review` fault is real and reproduced here, and by reading, it also skips the exit scan after a session, so it needs its own brief. The `| head` readers in `scripts/` and `hooks/` have not been judged by either research doc.
