Commit: cb15b987

# Code Fact-Check Report

**Repository:** /workspace (worktree /workspace/.worktrees/wt-2026-12-29-no-early-exit-pipes-in-tests)
**Commit:** cb15b987
**Scope:** `git diff main...HEAD` on test/no-early-exit-pipes: test comment, research doc, rubric, two commit messages
**Checked:** 2026-12-29
**Total claims checked:** 24
**Summary:** 23 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Conventions:
- `RD` = `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md`
- `CIF` = `test/cc-isolated-functions.bats`
- `W` = the worktree
- `E` = `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/fc1`, which holds all captured output. Executed commands ran with cwd `E` unless stated.

No claim matches an entry in `docs/reviews/hallucination-patterns.md`. Nothing qualifies for a new entry.

---

## Claim 1: "12 unsafe searches … All 12 now read a here-string. Ten expect a match … Two expect no match"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:7-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers count, polarity, pattern, options and exit status of each old/new pair on five texts; does not establish behavior when bash cannot write a here-string's temp file (claim 22).
**Legibility-target:** for-orchestrator-synthesis

I extracted the 12 removed and 12 added lines from the diff. All 12 pairs have the same `grep` option and pattern. Statuses are equal on match, no-match, empty and near-match text. On a match followed by long padding, all 12 old forms give 141 and all 12 new forms give 0. The two that expect no match are `if grep -qx "$item" <<< "$enf"; then … return 1; fi` and `if grep -qx "${copied%/}" <<< "$host"; then … return 1; fi` (both in the PAYLOAD test, `CIF:1075`, `CIF:1083`).

Command: `python3 -I pairs.py`; exit 0; 2026-12-29T23:15:54Z.

**Evidence:** `test/cc-isolated-functions.bats:161-165`, `:1075-1083`, `E/pairs.txt`

---

## Claim 2: "No unsafe place found in any other file under `test/`"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every test shell, helper and `-c` body under `test/` that sets or sources `pipefail`; does not cover pipes inside the scripts under test.
**Legibility-target:** for-orchestrator-synthesis

My method was independent of the author's:
- `rg pipefail|SHELLOPTS` over `test/`, and every `source`/`.`/`load` line.
- Each `devcontainer-config` and `scripts/lib` file a test sources, sourced in a fresh bash that then printed whether `pipefail` was on. Only `cc-isolated.sh` and `cc-push.sh` turn it on.
- A multi-line parser over every `-c` body that sets `pipefail` or sources a file: 71 bodies have no pipe and 3 have one.

The three with pipes are the two installer helpers (claim 12) and `test/scripts/build-loop-orchestrator.bats:452`, whose `env | grep "^GIT_" | sort` reads to the end and runs without `pipefail`. The `$probe` body at `test/scripts/dev-cycle-landings.bats:178` is held in a variable, so I read it by hand; it has no pipe.

Command: `python3 -I E/bodies.py > E/bodies.txt` (cwd `W`); exit 0; 2026-12-29T23:14:12Z.

**Evidence:** `E/bodies.txt`, `test/install-host.bats:188`, `:196`, `test/scripts/dev-cycle-landings.bats:178-180`

---

## Claim 3: "That script runs `set -euo pipefail`, and bats runs `setup()` and the test in one shell, so every test in the file has `pipefail` on"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers CIF under bats 1.8.2; does not cover other bats versions or child shells a test starts.
**Legibility-target:** for-orchestrator-synthesis

`set -euo pipefail` is at `devcontainer-config/cc-isolated.sh:83`, and `source "$CONFIG_SRC/cc-isolated.sh"` is in `setup()` at `CIF:34`. The padded tests set nothing themselves, yet fail "with status 141", which needs `pipefail` in the test's shell.

Command: see claim 5.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `test/cc-isolated-functions.bats:34`, `E/padded.txt`

---

## Claim 4: "H1: with text longer than a pipe holds after the match, these searches misread their match every time … one failure per test, not one per search"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers padded text; does not establish how often the unpadded original failed.
**Legibility-target:** for-orchestrator-synthesis

Three of three "before" runs misread. In the five-search test only the first line is reported. My pair run (claim 1) reaches the other searches separately, and each old form gives 141.

Commands: see claims 1 and 5.

**Evidence:** `E/padded.txt`, `E/pairs.txt`

---

## Claim 5: The reproduction description and before/after table

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:22-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all nine rows, rebuilt from main's file and the branch's; three runs a side, not the doc's five; does not by itself exercise searches 2 to 5 of the first test before the change.
**Legibility-target:** for-orchestrator-synthesis

All nine rows match, including the message texts. The planted "image COPYs" case passes before and fails after with "the image COPYs host tool init-firewall.sh". `mk.py` copies seven tests plus two planted PAYLOAD copies, with 30,000 filler lines (about 469 KB by arithmetic).

Commands: `python3 -I ../mk.py E/old E/before`, `python3 -I ../mk.py W E/after`, then `bats before/test/padded.bats` and `bats after/test/padded.bats` three times each. Exit 1 for every run, as expected with planted faults. Start 2026-12-29T23:14:34Z.

**Evidence:** `E/padded.txt`

---

## Claim 6: "the two searches that expect no match still fail when they should … The `cc-sni-proxy.py`, `claude-home/hooks/h.sh`, `claude-home/link` and `Next: cc-isolated` searches each then fail"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers nine of the ten positive searches with the wanted text removed, plus both negative ones; the tenth (the PAYLOAD lookup) is covered only by claim 1's no-match text.
**Legibility-target:** for-orchestrator-synthesis

I wrote my own version, which removes the wanted text just before each search. All nine fail at the intended line, including five the doc does not name.

Command: `bats miss/test/miss.bats`; exit 1 (9 of 9 not ok, as intended); 2026-12-29T23:15:57Z.

**Evidence:** `E/miss.txt`, `E/padded.txt`

---

## Claim 7: "Every place looked at" (the two audit tables)

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:40-70`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers completeness and placement of the table entries; does not call any "safe" verdict into question, since each one holds (claims 2 and 9 to 12).
**Legibility-target:** for-author

Two small gaps. No verdict changes.

1. **A file is missing.** `test/scripts/dev-cycle-runtime-log.bats` is a hit of the doc's own `rg pipefail test`, and no row names it. Its body loads a library that turns the option on:

```bash
# test/scripts/dev-cycle-runtime-log.bats:180
bash -c 'set -eu; source "$1"; rt_section; echo AFTER; shopt -qo pipefail || echo NOPIPEFAIL' _ "$REPO_ROOT/scripts/lib/runtime-log.sh"
```
```bash
# scripts/lib/runtime-log.sh:50-51
  local - own=0 pfd lfd
  set -o pipefail
```
(excerpt ends :51; enclosing `rt_section()` continues — not read to its end; the test asserts `NOPIPEFAIL` after the call)

It is safe for the same reason as the `dev-cycle-read.sh` row: `local -`, and no pipe in the body. That row's "and others" covers other tests of `dev-cycle-read.sh`, not this library.

2. **A row is under the wrong heading.** The `head -c 300 /dev/zero | tr` row lists `cc-push.bats` under "The test's own shell has `pipefail`". That pipe is in a test which sources only `cc-gitdir.sh` (`source "$BATS_TEST_DIRNAME/../devcontainer-config/cc-gitdir.sh"`, `test/cc-push.bats:525`), and sourcing that file leaves `pipefail` off (paraphrased — no quote available because the claim is the absence of a setting; checked by sourcing it in a fresh bash). The pipe is safe either way.

Precise version: add `scripts/dev-cycle-runtime-log.bats` / `scripts/lib/runtime-log.sh` to the `local -` row, and note that the `cc-push.bats` pipe runs without `pipefail`.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:178-180`, `scripts/lib/runtime-log.sh:47-51`, `test/cc-push.bats:524-528`

---

## Claim 8: "`rg SHELLOPTS` finds nothing in the tests or the scripts … bats 1.8.2 sets it in its own launcher process, not in the shell that runs a test"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:42`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this checkout and the installed bats; does not cover a `SHELLOPTS` exported by a caller's environment.
**Legibility-target:** for-orchestrator-synthesis

`rg -n SHELLOPTS test scripts hooks devcontainer-config` (cwd `W`) exits 1 with no output. bats has `set -o pipefail execfail` at `/usr/libexec/bats-core/bats:456` and `set -euo pipefail` in the `/usr/bin/bats:3` wrapper. The test runner has only `set -eET` (`/usr/libexec/bats-core/bats-exec-test:2`). `bats --version` prints 1.8.2. The `rg` result was shown on the terminal, not saved to a file.

**Evidence:** `/usr/libexec/bats-core/bats:456`, `/usr/libexec/bats-core/bats-exec-test:2`

---

## Claim 9: "`"$(echo "$output" \| head -1)"` compared with a string … safe … the status of a `$(…)` inside `[ ]` or `[[ ]]` is dropped"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both bracket forms under bats with `pipefail` on; does not extend to an assignment `x="$(… | head -1)"`, which does fail with 141.
**Legibility-target:** for-orchestrator-synthesis

With about 1.3 MB after line 1, both the `[ ]` and `[[ ]]` forms pass. The assignment control fails "with status 141". The two uses are at `CIF:441` (`[[ ]]`) and `CIF:467` (`[ ]`); the padded run covers the second, as the doc says.

Command: `bats head.bats`; exit 1 (the two controls fail as intended); 2026-12-29T23:15:54Z (same script as claim 1).

**Evidence:** `test/cc-isolated-functions.bats:441`, `:467`, `E/head.txt`

---

## Claim 10: "same file, every other pipe … safe: each reads to the end", and the `cc-memory.bats`, `cc-first-open.bats` and `cc-push.bats` rows

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:54-58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers pipes written in those four files; does not cover pipes inside functions the tests call from sourced scripts, nor claim 7's placement point.
**Legibility-target:** for-orchestrator-synthesis

I listed every single `|` on non-comment lines of the first three files. The readers in CIF are exactly the ones the doc lists, for example `| awk '{print $2}'` (`CIF:1085`) and `| sed -n 2p` (`CIF:468`). `cc-memory.bats` has none. `cc-first-open.bats` has only `tee`. The two tests that source `cc-push.sh` (`test/cc-push.bats:681`, `:779`) contain no pipe (paraphrased — no quote available because the claim is absence of code).

**Evidence:** `test/cc-isolated-functions.bats:419-468`, `:1085-1188`, `:3038`, `test/cc-first-open.bats:221`, `test/cc-push.bats:680-692`, `:778-787`

---

## Claim 11: The `-c` body rows, including "that file sets `pipefail` only inside functions, with `local -`"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:64-70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named files' bodies and every `set -o pipefail` in `dev-cycle-read.sh`; does not cover the omission in claim 7.
**Legibility-target:** for-orchestrator-synthesis

No named body has a pipe (claim 2's parser). Every `set -o pipefail` in `scripts/lib/dev-cycle-read.sh` sits beside a `local -`, for example `local - out l; set -o pipefail` (:445) and `local -n wf_e="$1"; local - p="$2" d="" n; set -o pipefail` (:877). Sourcing the file leaves the option off. `test/lib/` and `hermetic-git.bash` have no `pipefail` hit. The one shell pipe in `generate-reports.bash` is `printf '%s' "$stdin_text" \ | claude …` (:332-333).

Command: as claim 2.

**Evidence:** `scripts/lib/dev-cycle-read.sh:445`, `:861`, `:877`, `:908-909`, `:1328`, `:1335-1337`, `:1565`, `:1576`, `test/skills/generate-reports.bash:332-333`, `E/bodies.txt`

---

## Claim 12: "`run_pty` and `run_pty_feed` … not a search. The writer sends a few short answers, at once or at a prompt, and `tr` reads to the end"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the helpers' shape and five installer tests; does not prove that no timing could make `script` exit 0 before a late answer is written, which would give 141.
**Legibility-target:** for-orchestrator-synthesis

The body is `set -o pipefail; printf "%b" "$1" | env -u CLAUDECODE script -qec "$2" /dev/null | tr -d "\r"` (`test/install-host.bats:188`). `script` may stop without reading, but when it exits non-zero its own status wins, because `pipefail` keeps the last non-zero one. My probe gives 1 for a reader that exits 1 early and 141 for one that exits 0 early. The feed snippets answer at a prompt the installer waits on, so I found no test in the second case. T22, T29, T39, T55 and T72 pass.

Command: `bats -f 'T22 |T39 |T55 |T72 |T29 ' W/test/install-host.bats`; exit 0; 2026-12-29T23:16:16Z.

**Evidence:** `test/install-host.bats:185-213`, `:501`, `:838`, `E/host.txt`

---

## Claim 13: "45 files there use `| grep -q` … only `generate-reports.bash` sets `pipefail`, and nothing loads that script. No file from outside the folder that a test there loads into its own shell sets it either"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:74`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers load/source lines under `test/skills/`; does not cover files the eval suites might generate at run time.
**Legibility-target:** for-orchestrator-synthesis

`rg -l '\| grep -q' test/skills | wc -l` gives 45. The outside files loaded into a test's shell are `../lib/hermetic-env` and `../hooks/hermetic-git`, and neither has a `pipefail` hit. `dev-cycle-read.sh` is loaded only in a child (`run bash -c 'source "$1" && ownfile …`, `test/skills/code-review-report-names.bats`). The `generate-reports*.bats` files copy and run the script, e.g. `GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"` (`test/generate-reports.bats:14`).

**Evidence:** `test/skills/generate-reports.bash:127`, `test/generate-reports.bats:12-14`, `test/skills/code-review-report-names.bats:17`

---

## Claim 14: "`grep -qx "$item" <<< "$enf"$'\n'"$host"` searches the same text as `printf '%s\n%s\n' "$enf" "$host"`"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte equality for two multi-line values; does not depend on where in either list the item sits.
**Legibility-target:** for-orchestrator-synthesis

`cmp` of the two forms' output reports them identical (exit 0; same script as claim 1, 2026-12-29T23:15:54Z; the `cmp` result was shown on the terminal, not saved). The pair run gives equal statuses. "One comment in `setup()`" is correct (`CIF:32-33`).

**Evidence:** `test/cc-isolated-functions.bats:1081`, `E/pairs.txt`

---

## Claim 15: "`yes | head` in a test of this file ends in 141 too"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behavior under bats with `pipefail`; does not establish that the author's first script failed for this reason, as no copy of it remains.
**Legibility-target:** for-orchestrator-synthesis

`yes | head -5 >/dev/null` in a bats test with `pipefail` on "failed with status 141".

Command: `bats head.bats`, as claim 9.

**Evidence:** `E/head.txt`

---

## Claim 16: The FP-009, FP-129, FP-175 and FP-182 descriptions

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:84-92`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four log lines; does not re-verify the original incidents.
**Legibility-target:** for-orchestrator-synthesis

- FP-009: `sigpipe-exit-141-no-output-jq-sort-head`
- FP-129: `fail-open-else-unreachable-grep-exit-1-under-pipefail`
- FP-175: `…echo-pipe-grep-q-sigpipe-141-under-pipefail`
- FP-182: `…optional-read-under-pipefail-and-set-e-ends-the-script`

Each matches the doc's gloss.

**Evidence:** `docs/failure-patterns.md:152`, `:272`, `:318`, `:325`

---

## Claim 17: The three test results

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:100-102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the probe and lint by my own run; the full 224-pass result rests on the author's log plus my count and a nine-test subset, not on a full re-run.
**Legibility-target:** for-orchestrator-synthesis

- The probe exits 3, and the lint prints "151 test file(s) checked, no unstubbed network spawns" and exits 0. Commands: `scripts/confine-tests.sh --probe; scripts/hermeticity-lint --root .` (cwd `W`; the start time is the log's first line).
- `bats --count` gives 224. The author's log has 224 `ok`, 0 `not ok` and `rc=0`.
- My `bats -f` run of all the changed tests plus the `rebuild_hint` tests passes 9 of 9; exit 0; the log starts 2026-12-29T23:15:57Z.
- The author's health-check log ends "All checks passed." with `rc=0`.

**Evidence:** `E/gates.txt`, `E/miss.txt`, `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/t1.txt`, `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/hc.txt`

---

## Claim 18: "only four test files turn `pipefail` on in the test's own shell"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:106`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers direct `set` and `source`/`load` in test shells; does not count `-c` children.
**Legibility-target:** for-orchestrator-synthesis

The four are `test/cc-isolated-functions.bats:34`, `test/cc-memory.bats:12`, `test/cc-first-open.bats:22` (each sources `cc-isolated.sh`), and `test/cc-push.bats:681`, `:779` (sources `cc-push.sh`, which has `set -euo pipefail` at :121). The nearest other candidate, `test/scripts/git-exec-state.bats:227`, sources `cc-exit-scan.sh`, which leaves the option off.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `devcontainer-config/cc-push.sh:121`, `test/scripts/git-exec-state.bats:227`

---

## Claim 19: "`memory_review` … When the text is well past 200,000 bytes, `head` stops, the pipe ends in 141, and `set -e` ends the launcher there … before it took the answer"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:107-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the real function with a 40,000-line file in both modes; does not establish the exact size at which it starts, nor a full launch.
**Legibility-target:** for-orchestrator-synthesis

The line is `mgit "$r" diff --cached HEAD --text --no-textconv --no-ext-diff -- | cat -v | head -c 200000` (`devcontainer-config/cc-isolated.sh:906`). With answer "keep", `start` and `exit` both end with 141 after about 200 KB of output. "memory: kept" is never printed. A 100-line control ends 0 and keeps the memory.

Command: `bash run.sh W/devcontainer-config/cc-isolated.sh` (cwd `E/mem`); inner exits 141, 141, 0, 0; 2026-12-29T23:15:55Z.

**Evidence:** `devcontainer-config/cc-isolated.sh:896-937`, `E/mem.txt`

---

## Claim 20: "a launch would stop at this point before Claude starts. After a session, the same call comes before `git_exit_scan` … The security review saw that order with the scan stubbed; no full launch was tried"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers call order in `main` and a stubbed-scan sequence; does not cover a live container launch.
**Legibility-target:** for-orchestrator-synthesis

In `main`, `memory_review "$pid" start` (:1163) precedes `devcontainer exec … claude` (:1166). `memory_review "$pid" exit` (:1169) precedes `git_exit_scan "$ws" "$git_before" "$lws" || scan=$?` (:1172). Both review calls are bare, so errexit applies, and no EXIT trap would run the scan. In my run with the scan stubbed, it did not run after the 141 and did run in the control. The security review records the same.

Command: as claim 19.

**Evidence:** `devcontainer-config/cc-isolated.sh:1163-1172`, `docs/reviews/security-review-2026-12-29-no-early-exit-pipes-in-tests.md:117-118`, `E/mem.txt`

---

## Claim 21: "The other early-stopping readers found in `devcontainer-config/` look safe … `research-2026-11-20-pipefail-grep-q.md` judged the `grep -q` and `grep -m` readers and left the `| head` ones"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:111`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers piped `head`, `awk … exit` and `grep -q/-m` readers in `devcontainer-config/*.sh`; does not cover current `scripts/` and `hooks/` readers.
**Legibility-target:** for-orchestrator-synthesis

The others I found:
- `… | head -n "$FO_SHOW" | cut -c1-500 || true` (`cc-first-open.sh:300`): status not used.
- `sed -n … "$d/record" 2>/dev/null | head -1` (`cc-verify.sh:145`, `:215`): one record line.
- `ip route | awk '$1=="default" {print $3; exit}' || true` (`init-firewall.sh:714`): status not used.
- The `awk … exit` at `init-firewall.sh:721`: route text of a line or so.

The 2026-11-20 doc searched for `-[a-zA-Z]*[qm]` in `scripts/ hooks/` and says of `| head` readers: "these are left for the cycle to weigh".

**Evidence:** `devcontainer-config/cc-first-open.sh:300`, `devcontainer-config/cc-verify.sh:145`, `:215`, `devcontainer-config/init-firewall.sh:714`, `:721`, `docs/working/research-2026-11-20-pipefail-grep-q.md`

---

## Claim 22: The rubric's rows (A1-A4 fixed, C1, the two Confirmed Good rows, override scan)

**Location:** `docs/reviews/code-review-rubric-2026-12-29-no-early-exit-pipes-in-tests.md:20-65`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the statements about the change; does not cover the earlier review's process or the completeness of its findings (claim 7 is a further one of A1's kind).
**Legibility-target:** for-orchestrator-synthesis

- **A1-A4:** `git show cb15b987` changes each named passage as its Status cell says.
- **C1:** under `ulimit -f 0`, a large matching text gives "nomatch" and a short one still matches. The lists are 97 and 70 bytes ("about 100"); the 97 came from a run whose config directory was absent, so the real list may be slightly longer. Bash 5.2.15 uses a pipe up to 65,535 bytes and a temp file from 65,536, which fits "a pipe's size (64 KB)".
- **Confirmed Good:** claims 1 and 5 reproduce both rows.
- **Override scan:** the author's scan output header reads "167 of 1205 rows".

Commands: `bash c1.sh` (2026-12-29T23:16:43Z; pipeline exit not recorded, and its output was shown on the terminal, not saved); the here-string size probe ran in claim 1's script.

**Evidence:** `E/show.txt`, `E/hs.txt`, `E/pairs.txt`, `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/ovr.txt`

---

## Claim 23: "It turns pipefail on for every test here, so a search reads a here-string: a pipe into `grep -q` can report a match as a failure (FP-175)."

**Location:** `test/cc-isolated-functions.bats:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism and that no pipe into `grep -q` remains in the file; does not claim that every pipe is gone.
**Legibility-target:** for-orchestrator-synthesis

The mechanism is shown in claims 3 and 5. My listing of the file's pipes has no `| grep -q` left; the only piped `grep` is `| grep -vxE 'TZ|OPENROUTER_API_KEY|GH_TOKEN'` (:420), which reads to the end.

Command: as claim 5.

**Evidence:** `test/cc-isolated-functions.bats:34`, `:420`, `E/padded.txt`

---

## Claim 24: The two commit messages

**Location:** commits `7ff7a8da`, `cb15b987`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the messages' factual statements; does not cover their stated confidence levels.
**Legibility-target:** for-orchestrator-synthesis

- `7ff7a8da`: the mechanism, the 12 searches, the two that could pass wrongly, "no unsafe place found in any other test file" and the `memory_review` note hold per claims 1, 2, 5 and 19.
- `cb15b987`: the diff touches the four wording points and changes no "safe"/"fixed" verdict. "26 code lines against main" matches `git diff --stat` for the test file (14 added, 12 removed).

Commands: as claims 1, 5 and 19; `git show cb15b987 -- docs/working` (cwd `W`; 2026-12-29T23:16:43Z).

**Evidence:** `E/show.txt`, `E/pairs.txt`, `E/mem.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:40-70`): the audit leaves out `test/scripts/dev-cycle-runtime-log.bats:180`, whose body loads `scripts/lib/runtime-log.sh` (sets `pipefail` under `local -`; safe). It also lists the `cc-push.bats` `head | tr` pipe under shells that have `pipefail`, which that test's shell does not. No verdict changes.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a complete code-fact-check report returned as your final message, structured per the code-fact-check skill."
- Answered: all eight brief items. The code change is correct as described. The only finding is a small completeness and placement gap in the research doc's tables.
- Out of scope: the `memory_review` fault itself (confirmed, not on this branch); a full 224-test re-run and a health-check re-run (author's logs read, changed tests re-run); a live launch. The report was not saved and nothing was written in the repository, as instructed.
- Escalate: orchestrator, to decide on the claim 7 wording fix and to make sure the `memory_review` fault is filed as its own work item, since it skips the post-session git scan.
