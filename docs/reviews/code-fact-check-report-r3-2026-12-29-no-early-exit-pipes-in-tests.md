Commit: cb15b987

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-no-early-exit-pipes-in-tests
**Scope:** `git diff main...HEAD` on test/no-early-exit-pipes: test comment, two commit messages, research doc, rubric statements about the change
**Commit:** cb15b987
**Checked:** 2026-12-29
**Total claims checked:** 18
**Summary:** 17 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Paths used below:
- `RD` is `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md`. `T` is `test/cc-isolated-functions.bats`. `RUB` is `docs/reviews/code-review-rubric-2026-12-29-no-early-exit-pipes-in-tests.md`.
- `$S` is `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/fc3`. It holds the scripts and captured output. Executed commands ran there unless a claim says otherwise, between 23:20:48 and 23:22:37 UTC.

No claim matches an entry I read in `docs/reviews/hallucination-patterns.md`. I read its first 60 lines, with long entries cut.

---

## Claim 1: "All 12 such searches now read a here-string: same pattern, options and text" / "Ten expect a match … Two expect no match"

**Location:** commit 7ff7a8da; `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:7-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the status of all 12 old/new line pairs on four texts (hit, miss, empty, hit followed by a long tail); does not establish equality for text `echo` would read as an option (`-n`, `-e`), which these lists do not produce.

- The diff gives exactly 12 pairs: 10 positive and 2 negative.
- Old and new agree on hit, miss and empty for every pair.
- With a long tail, the old positive lines return 141 (the PAYLOAD lookup returns 1) and the new ones return 0. The two old negative lines pass wrongly and the new ones fail.
- The two-list form is `grep -qx "$item" <<< "$enf"$'\n'"$host"` (`test/cc-isolated-functions.bats:1081`). It matches the old `printf '%s\n%s\n'` on every text.

**Evidence:** `python3 eq.py $W` (`$W` = the worktree), exit 0, 23:21:51 UTC, output `$S/eq.txt`; `test/cc-isolated-functions.bats:161-165`, `:1074-1085`, `:1317`, `:1331`, `:1339`, `:1485`

---

## Claim 2: Commit cb15b987: "Four wording gaps in the audit … No verdict changes"; "Size: 26 code lines against main"

**Location:** commit cb15b987
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the doc diff 7ff7a8da..cb15b987 and the test-file line count; does not cover the added review reports.

- The doc diff changes five lines (paraphrased — no quote available because the evidence is a whole diff). Four match A1-A4. The fifth adds that the security review saw the call order (Claim 13).
- Each "safe" verdict stands. The test file has 14 added and 12 removed lines, 26 in total.

**Evidence:** `git diff 7ff7a8da cb15b987 -- docs/working`; `git diff --stat main...HEAD`

---

## Claim 3: Rubric rows A1-A4 are "Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-29-no-early-exit-pipes-in-tests.md:23-26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four fixes and the code facts the rows cite; does not check the rows' claim numbers against the earlier fact-check report, which I was told not to read.

- **A1:** the row now names `cc-host-tool-sources.bats`. Line 57 there is `hosts="$(bash -c 'source "$1"; host_tool_files' _ "$dir/cc-isolated.sh")"`.
- **A2:** the text now reads "at once or at a prompt". `test/install-host.bats:501` (`env CLAUDECODE=1`, target skipped) and `:838` (destination refused) are calls where the answers are not all waited for.
- **A3:** the list of loaded files is gone.
- **A4:** the doc now says the `| head` readers were left to the cycle.

**Evidence:** `git diff 7ff7a8da cb15b987 -- docs/working`; `test/cc-host-tool-sources.bats:57`; `test/install-host.bats:501`, `:838`

---

## Claim 4: Rubric C1: if bash cannot write the temp file of a large here-string, the no-match checks read "no match"; the real texts are about 100 bytes

**Location:** `docs/reviews/code-review-rubric-2026-12-29-no-early-exit-pipes-in-tests.md:34`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the failure under `ulimit -f 0` on bash 5.2.15 and today's list sizes; does not establish behaviour on a full disk.

- Forced, bash prints "cannot create temp file for here-document: File too large" and the `if grep -qx` takes the no-match branch.
- `enforcement_files` printed 97 bytes and `host_tool_files` 70. The first was measured with no installed config, so it leaves out egress and claude-home names.

**Evidence:** `bash here.sh ign 2>&1 | cat`, 23:22:14 UTC; it printed "nomatch" and its own exit code was not recorded. Rerun with output to a file: `$S/misc.txt`, exit 1, because the script's own `echo` also hits the limit. `test/cc-isolated-functions.bats:1075`, `:1084`

---

## Claim 5: Rubric scan and "Confirmed Good" rows: "pre-filter, 167 of 1205 rows"; the 12 lines on four texts; all nine table rows match

**Location:** `docs/reviews/code-review-rubric-2026-12-29-no-early-exit-pipes-in-tests.md:40-53`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count at the rubric's stated commit 7ff7a8da and the two confirmed items; does not re-judge "No prior overrides matched".

- The pre-filter prints "167 of 1205 rows" for `main...7ff7a8da`. At HEAD it prints 159, because the review files are now in the range.
- Claims 1 and 7 reproduce the two confirmed items.

**Evidence:** `python3 scripts/override-log-prefilter.py --range main...7ff7a8da`, cwd the worktree, 23:22:15 UTC. Its output was only piped to `head`: exit code not recorded, no file kept. `$S/eq.txt`, `$S/old.1.txt`, `$S/new.1.txt`

---

## Claim 6: "That script runs `set -euo pipefail`, and bats runs `setup()` and the test in one shell, so every test in the file has `pipefail` on" / test comment "It turns pipefail on for every test here"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:14`; `test/cc-isolated-functions.bats:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the option's reach from `setup()` into test bodies and the 141 it causes; does not cover child shells, which do not inherit it.

- `devcontainer-config/cc-isolated.sh:83` is `set -euo pipefail`, and `setup()` sources that file at `test/cc-isolated-functions.bats:34`.
- The padded old tests end with status 141 inside the test body, so the option is on there.
- No test in the file turns it off (paraphrased — no quote available because this is an absence of matches).

**Evidence:** `bats out-old/test/padded.bats`, exit 1 (expected), from 23:20:48 UTC, `$S/old.1.txt`; `devcontainer-config/cc-isolated.sh:83`

---

## Claim 7: The before/after table and the reproduction's description

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:18-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all nine rows over three runs per side with the author's `mk.py`; does not show each of the five searches in row 1 failing on the old file, since the first hides the rest (the doc says so at `:18`; Claim 1 covers each line).

- "Before" came from `main`'s file and "after" from HEAD's. All nine rows match, including the messages and row 9's wrong pass.
- On the old file, row 8 fails later with "PAYLOAD item not hashed: devcontainer.json", as the table says.
- The padding is 468,894 bytes ("about 470 KB"). The script copies seven tests and adds two planted copies.
- The table proves what the doc says: the padding comes after the match, and only the test file differs between the two sides.

**Evidence:** `python3 ../mk.py "$PWD/src-old" "$PWD/out-old"` (the same for new), then `bats out-{old,new}/test/padded.bats` three times each. Exit 1 on all six runs: seven failures on old, only the two planted tests on new. 23:20:48 UTC. `$S/old.{1,2,3}.txt`, `$S/new.{1,2,3}.txt`

---

## Claim 8: "a second scratch file takes the wanted text out … The `cc-sni-proxy.py`, `claude-home/hooks/h.sh`, `claude-home/link` and `Next: cc-isolated` searches each then fail"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all nine positive searches outside the PAYLOAD test, using my own rebuild; does not inspect the author's second scratch file.

With the wanted line removed, each of the nine searches fails at its own `grep` line. That includes the four named.

**Evidence:** `python3 miss.py; bats src-new/test/miss.bats`, 9 of 9 "not ok" as intended (exit code not recorded, output piped to `tee`), 23:21:51-23:21:59 UTC, `$S/miss.txt`

---

## Claim 9: "bats 1.8.2 sets it in its own launcher process, not in the shell that runs a test"; "`rg SHELLOPTS` finds nothing"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the installed bats 1.8.2 and `test`, `scripts`, `hooks` and `devcontainer-config`; does not cover other bats versions.

- `/usr/libexec/bats-core/bats:456` is `set -o pipefail execfail`, and `bats-exec-test:2` is only `set -eET`.
- A probe test that fails if `pipefail` is on passes. The `SHELLOPTS` search has no hit.

**Evidence:** `bats pf.bats`, exit 0, 23:22:37 UTC, `$S/misc.txt`; `/usr/libexec/bats-core/bats:456`

---

## Claim 10: "No unsafe place found in any other file under `test/`"; "only four test files turn `pipefail` on in the test's own shell"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:9`, `:46-58`, `:62-70`, `:106`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every test shell and `-c` body under `test/` where `pipefail` is on; does not cover pipes inside the scripts under test, or timing races in `run_pty_feed`'s writer.

My method: list every `source`, `.` and `load` line, then extract every quoted `bash -c` body with a parser (119 bodies) and flag those that set or load `pipefail` and contain a `|`.

- **Own shell:** only `cc-isolated-functions.bats`, `cc-memory.bats`, `cc-first-open.bats` and two tests in `cc-push.bats` (`:681`, `:779`) load a script that sets it. `git-exec-state.bats:227` sources `cc-exit-scan.sh`, which mentions the word only in comments.
- **Pipes in those four files:** `cc-memory.bats` has none, `cc-first-open.bats` only `tee`, and the two `cc-push.bats` tests none. In `cc-isolated-functions.bats` the only early-stopping reader left is `head -1` (Claim 11).
- **Bodies that set `pipefail`:** only the two `install-host.bats` bodies hold a pipe, and both end in `tr -d "\r"`. No feed snippet has a pipe. `dev-cycle-landings.bats`' `$probe` body, read by hand, has none.
- **Loaded library:** `build-loop-orchestrator.bats:452` pipes into `grep "^GIT_" | sort`, which reads to the end, and its library sets the option only inside functions.

**Evidence:** `python3 bodies.py`, exit 0, 23:22:37 UTC, `$S/misc.txt`; `test/install-host.bats:188`, `:196`, `:207-209`; `test/cc-push.bats:681`, `:779`; `test/scripts/dev-cycle-landings.bats:178-180`

---

## Claim 11: `head -1` inside `$(…)` inside `[ ]` or `[[ ]]` is safe: "the status … is dropped"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both bracket forms under `set -euo pipefail` with a long text; does not extend to an assignment, where the same pipe returned 141.

Both forms succeed on a match, and `[[ ]]` still rejects a wrong value. The two uses are `test/cc-isolated-functions.bats:441` and `:467`.

**Evidence:** `bash hd.sh`, exit 0, 23:22:37 UTC, `$S/misc.txt`; padded test 7 in `$S/old.1.txt` and `$S/new.1.txt`

---

## Claim 12: "Every place looked at", found by "`rg pipefail test` for each file, helper and body that sets it"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:40-70`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether each of the 13 files `rg -l pipefail test` lists appears in the doc; does not affect the safety result, which Claim 10 verifies.

- Twelve of the 13 files are in the doc. `test/scripts/dev-cycle-runtime-log.bats` is missing.
- It is safe. Its body at `:180` is `bash -c 'set -eu; source "$1"; rt_section; …'` with no pipe (excerpt ends inside the body; the test runs to `:185` — read).
- It loads `scripts/lib/runtime-log.sh`, not the `dev-cycle-read.sh` the nearest row names. That library sets the option only inside `rt_section`: `local - own=0 pfd lfd` then `set -o pipefail` (`scripts/lib/runtime-log.sh:50-51`; excerpt ends inside the function; I read it only to `:55`).
- Precise version: add `scripts/dev-cycle-runtime-log.bats` and `scripts/lib/runtime-log.sh` to the "only inside functions, with `local -`" row.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:173-185`; `scripts/lib/runtime-log.sh:47-51`

---

## Claim 13: `memory_review` ends at 141 before it takes the answer; a launch would stop before Claude starts; after a session `git_exit_scan` would not run

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:107-110`; commit 7ff7a8da
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the real function with a 40,000-line file in both modes, plus the call order read in `main`; does not cover a full launch with a container.

- The pipe is `… | cat -v | head -c 200000` (`devcontainer-config/cc-isolated.sh:906`). The answer is first read at `:913`.
- With 40,000 lines and "keep", both `start` and `exit` modes end with 141 after about 200,194 bytes. "memory: kept" is never printed and a stub scan placed after the call does not run. With 10 lines the status is 0 and the scan runs.
- In `main`, `memory_review "$pid" start` (`:1163`) comes before the `claude` call, and `memory_review "$pid" exit` (`:1169`) before `git_exit_scan` (`:1172`). Both are plain calls, so `set -e` applies.
- The security review does record the stubbed-scan test the doc credits to it.

**Evidence:** `bash mem.sh <worktree>/devcontainer-config/cc-isolated.sh "$S"`, 23:22:14 UTC, statuses in `$S/mem.txt` (0, 0, 141, 141); `devcontainer-config/cc-isolated.sh:896-931`, `:1163-1172`; `docs/reviews/security-review-2026-12-29-no-early-exit-pipes-in-tests.md:118`

---

## Claim 14: Other early-stopping readers in `devcontainer-config/` "look safe: they read a line or a few, or their status is not used"; what the 2026-11-20 doc judged and left

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:111`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the readers my own searches found in `devcontainer-config/` and the 2026-11-20 doc's text; does not judge today's readers in `scripts/` or `hooks/`, as the doc also says.

- **Short input:** `install.sh:1453` pipes one string into `grep -q`, and strings with a newline have already returned at `:1452`. `cc-verify.sh:145` and `:215` read `T8=` and `PID=` lines from a record. `init-firewall.sh:721` reads one route.
- **Status unused:** `init-firewall.sh:714` and `cc-first-open.sh:300` end in `|| true`.
- **The 2026-11-20 doc:** its table covers `grep -q` and `grep -m`, plus one `awk … exit`. It says the `| head` readers "are left for the cycle to weigh".

**Evidence:** `devcontainer-config/install.sh:1449-1454`; `devcontainer-config/cc-verify.sh:145`, `:215`; `devcontainer-config/init-firewall.sh:714-721`; `devcontainer-config/cc-first-open.sh:300`; `docs/working/research-2026-11-20-pipefail-grep-q.md`

---

## Claim 15: `dev-cycle-read.sh` "sets `pipefail` only inside functions, with `local -`"; `run_pty`'s writer "sends a few short answers, at once or at a prompt, and `tr` reads to the end"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:65`, `:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each `set -o pipefail` in that file and the two `install-host.bats` helpers with their feeds; does not establish that a feed's late answer can never meet an exited installer.

- Each `set -o pipefail` follows a `local -` in the same function, for example `local - out l; set -o pipefail` (`scripts/lib/dev-cycle-read.sh:445`). The others are at `:861`, `:877`, `:909`, `:1328`, `:1337`, `:1565` and `:1576`.
- `run_pty` sends `printf "%b" "$1"` at once. `FEED_TAMPER` sends `n`, waits, then sends `y`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:445`, `:861`, `:877`, `:907-909`, `:1328`, `:1335-1337`, `:1565`, `:1576`; `test/install-host.bats:186-209`

---

## Claim 16: "45 files there use `| grep -q`. In the whole folder only `generate-reports.bash` sets `pipefail`, and nothing loads that script. No file from outside the folder … sets it either"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:69`, `:74`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers files that contain the literal form and what is loaded into a test's own shell; does not cover scripts run as child processes.

- `rg -l '\|\s*grep -q' test/skills` gives 45, and `generate-reports.bash:127` is the folder's only `pipefail` setter.
- Tests copy or run that script; no `source` or `load` names it (paraphrased — no quote available because this is an absence of matches).
- The files loaded from outside the folder are `lib/hermetic-env` and `hooks/hermetic-git`. Neither contains `pipefail`.
- `code-review-report-names.bats:155` loads `dev-cycle-read.sh`, but inside a `bash -c`.
- The script's shell pipe goes into `claude` (`generate-reports.bash:332-333`).

**Evidence:** `test/skills/generate-reports.bash:127`, `:328-337`; `test/skills/eval-helpers.bash:25`; `test/skills/code-review-report-names.bats:17`, `:155`

---

## Claim 17: The FP entries, and "The mechanism was measured in `…skill-frontmatter-flake.md`"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:16`, `:84-92`; `test/cc-isolated-functions.bats:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four entries' text and the measurement doc's existence and content; does not re-check the commits they refer to.

- FP-175 reads "echo-pipe-grep-q-sigpipe-141-under-pipefail". FP-009 reads "sigpipe-exit-141-no-output-jq-sort-head".
- FP-129 and FP-182 both concern another non-zero status under `pipefail`.
- The 2026-10-29 doc records the `141 0` PIPESTATUS result and the here-string comparison.

**Evidence:** `docs/failure-patterns.md:152`, `:272`, `:318`, `:325`; `docs/working/research-2026-10-29-skill-frontmatter-flake.md:23-42`

---

## Claim 18: Test results: probe exits 3 with the quoted line; 224 of 224 pass; lint "151 files, no unstubbed network call"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:100-102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the probe and lint, rerun by me, and six of the 224 tests, including all that hold a changed search; the full 224-of-224 rests on the author's log and the file's test count, not on my own full run.

- The probe exits 3 with the quoted first line. The lint prints "151 test file(s) checked, no unstubbed network spawns" and exits 0.
- `bats --count` gives 224. The author's log has 224 "ok", no "not ok" and `rc=0`. My six tests pass.

**Evidence:** `scripts/confine-tests.sh --probe` (exit 3), `scripts/hermeticity-lint --root .` (exit 0) and `bats --count` (exit 0), cwd the worktree, 23:22:23 UTC, `$S/gates.txt`; `bats -f '<six names>' test/cc-isolated-functions.bats`, exit 0, 23:22:37 UTC, `$S/six.txt`; author's log `$S/../t1.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:40-70`): "Every place looked at" leaves out `test/scripts/dev-cycle-runtime-log.bats`, which loads `scripts/lib/runtime-log.sh`. It is safe (`local -`, no pipe). Add both to the `dev-cycle-read.sh` row.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a complete code-fact-check report returned as your final message, structured per the code-fact-check skill.
- Answered: all eight points of the brief. The 12 changed searches are correct, and I found no unsafe place elsewhere under `test/`. One wording gap in the research doc needs an edit; it changes no verdict.
- Out of scope: the `memory_review` fault itself (confirmed, not fixed), today's early-stopping readers in `scripts/` and `hooks/`, the earlier review pass's fact-check report, and a full 224-test run of my own.
- Escalate: orchestrator. The `memory_review` fault in `devcontainer-config/cc-isolated.sh:906` is real: a large memory change ends the launcher, and after a session it skips the git exit scan. It needs its own unit of work.
