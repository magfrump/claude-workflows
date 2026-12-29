Commit: cb15b987

# Code Fact-Check Report

**Repository:** /workspace (worktree /workspace/.worktrees/wt-2026-12-29-no-early-exit-pipes-in-tests)
**Commit:** cb15b987
**Replication:** k=3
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 1): "Covers the count, polarity, pattern, options and searched text of the 12 changed lines, including the two-list form; does not establish behavior when bash cannot create a here-string's temp file (see Claim 19)." · r3 (its claim 1): "Covers the status of all 12 old/new line pairs on four texts (hit, miss, empty, hit followed by a long tail); does not establish equality for text `echo` would read as an option (`-n`, `-e`), which these lists do not produce."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 7): "Covers every file loaded into a test's own shell and every `-c` body that sets or loads `pipefail`; does not cover pipes inside the scripts under test, nor a full-suite run with the option logged." · r3 (its claim 10): "Covers every test shell and `-c` body under `test/` where `pipefail` is on; does not cover pipes inside the scripts under test, or timing races in `run_pty_feed`'s writer."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 2): "Covers the option reaching test bodies through `setup()` and the 141 result with large trailing text; does not measure how often short text loses the race." · r3 (its claim 6): "Covers the option's reach from `setup()` into test bodies and the 141 it causes; does not cover child shells, which do not inherit it."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 4): "Covers all nine rows with text padded past a pipe's size; does not show the flake at the tests' real text size, which the doc does not claim. "Before" directly shows only the first search in the five-search test." · r3 (its claim 7): "Covers all nine rows over three runs per side with the author's `mk.py`; does not show each of the five searches in row 1 failing on the old file, since the first hides the rest (the doc says so at `:18`; Claim 1 covers each line)."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 3): "Covers the script's contents and the agreement of the author's ten saved logs; does not establish when those logs were made." · r2 (its claim 4): "Covers all nine rows with text padded past a pipe's size; does not show the flake at the tests' real text size, which the doc does not claim. "Before" directly shows only the first search in the five-search test." · r3 (its claim 7): "Covers all nine rows over three runs per side with the author's `mk.py`; does not show each of the five searches in row 1 failing on the old file, since the first hides the rest (the doc says so at `:18`; Claim 1 covers each line)."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 5): "Covers all ten match-expecting searches, more than the four the doc names; the two no-match searches are covered by Claim 4." · r3 (its claim 8): "Covers all nine positive searches outside the PAYLOAD test, using my own rebuild; does not inspect the author's second scratch file."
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
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 9): "Covers whether each file that `rg -l pipefail test` returns appears in the doc; the omission does not affect the "no unsafe place" result in Claim 7." · r3 (its claim 12): "Covers whether each of the 13 files `rg -l pipefail test` lists appears in the doc; does not affect the safety result, which Claim 10 verifies."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 6): "Covers the installed bats and this repo's `test/`, `scripts/`, `hooks/` and `devcontainer-config/`; does not cover a caller who exports `SHELLOPTS`." · r3 (its claim 9): "Covers the installed bats 1.8.2 and `test`, `scripts`, `hooks` and `devcontainer-config`; does not cover other bats versions."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 8): "Covers both test forms under `set -euo pipefail` with 200,000 trailing lines; does not extend to a plain assignment, which does keep the 141." · r3 (its claim 11): "Covers both bracket forms under `set -euo pipefail` with a long text; does not extend to an assignment, where the same pipe returned 141."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 7): "Covers every file loaded into a test's own shell and every `-c` body that sets or loads `pipefail`; does not cover pipes inside the scripts under test, nor a full-suite run with the option logged." · r3 (its claim 10): "Covers every test shell and `-c` body under `test/` where `pipefail` is on; does not cover pipes inside the scripts under test, or timing races in `run_pty_feed`'s writer."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 11): "Covers the files each row names; the row list's completeness is Claim 9." · r2 (its claim 12): "Covers all eight `set -o pipefail` lines in that file; does not cover other libraries." · r3 (its claim 10): "Covers every test shell and `-c` body under `test/` where `pipefail` is on; does not cover pipes inside the scripts under test, or timing races in `run_pty_feed`'s writer." · r3 (its claim 15): "Covers each `set -o pipefail` in that file and the two `install-host.bats` helpers with their feeds; does not establish that a feed's late answer can never meet an exited installer."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 10): "Covers what the writers send and that neither pipe is a search; does not establish that a feed could never write after `install.sh` has exited." · r3 (its claim 15): "Covers each `set -o pipefail` in that file and the two `install-host.bats` helpers with their feeds; does not establish that a feed's late answer can never meet an exited installer."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 13): "Covers static loads in the folder and the option state each loaded file leaves; does not evaluate the 45 files' assertions." · r3 (its claim 16): "Covers files that contain the literal form and what is loaded into a test's own shell; does not cover scripts run as child processes."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 1): "Covers the count, polarity, pattern, options and searched text of the 12 changed lines, including the two-list form; does not establish behavior when bash cannot create a here-string's temp file (see Claim 19)." · r3 (its claim 1): "Covers the status of all 12 old/new line pairs on four texts (hit, miss, empty, hit followed by a long tail); does not establish equality for text `echo` would read as an option (`-n`, `-e`), which these lists do not produce."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2 (its claim 14): "Covers the prior form and the `yes | head` status under `pipefail`; the author's discarded first script was not seen."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 15): "Covers the match between the doc and the four library entries; does not re-check the entries against their old commits." · r3 (its claim 17): "Covers the four entries' text and the measurement doc's existence and content; does not re-check the commits they refer to."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 16): "The probe, the lint and the seven affected tests were re-run; the 224 total rests on the author's log plus `bats --count`, not on a full re-run." · r3 (its claim 18): "Covers the probe and lint, rerun by me, and six of the 224 tests, including all that hold a changed search; the full 224-of-224 rests on the author's log and the file's test count, not on my own full run."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 7): "Covers every file loaded into a test's own shell and every `-c` body that sets or loads `pipefail`; does not cover pipes inside the scripts under test, nor a full-suite run with the option logged." · r3 (its claim 10): "Covers every test shell and `-c` body under `test/` where `pipefail` is on; does not cover pipes inside the scripts under test, or timing races in `run_pty_feed`'s writer."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 17): "Covers the real function with a real git store, and the call order in `main`; does not establish a full launch, which the doc says was not tried." · r3 (its claim 13): "Covers the real function with a 40,000-line file in both modes, plus the call order read in `main`; does not cover a full launch with a container."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 17): "Covers the real function with a real git store, and the call order in `main`; does not establish a full launch, which the doc says was not tried." · r3 (its claim 13): "Covers the real function with a 40,000-line file in both modes, plus the call order read in `main`; does not cover a full launch with a container."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 18): "Covers the `head`, `grep -q/-m/-l` and `awk … exit` readers my search found; does not bound a tampered record file or an unusual route table." · r3 (its claim 14): "Covers the readers my own searches found in `devcontainer-config/` and the 2026-11-20 doc's text; does not judge today's readers in `scripts/` or `hooks/`, as the doc also says."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 19): "Covers the rows' statements about the change; does not check the override scan's "167 of 1205 rows" or the review process." · r3 (its claim 3): "Covers the four fixes and the code facts the rows cite; does not check the rows' claim numbers against the earlier fact-check report, which I was told not to read." · r3 (its claim 4): "Covers the failure under `ulimit -f 0` on bash 5.2.15 and today's list sizes; does not establish behaviour on a full disk." · r3 (its claim 5): "Covers the count at the rubric's stated commit 7ff7a8da and the two confirmed items; does not re-judge "No prior overrides matched"."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 2): "Covers the option reaching test bodies through `setup()` and the 141 result with large trailing text; does not measure how often short text loses the race." · r3 (its claim 6): "Covers the option's reach from `setup()` into test bodies and the 141 it causes; does not cover child shells, which do not inherit it."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 20): "Covers the doc diff between the two commits and the line count; does not cover the added `docs/reviews/` files." · r3 (its claim 2): "Covers the doc diff 7ff7a8da..cb15b987 and the test-file line count; does not cover the added review reports."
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

## Escalations

- `devcontainer-config/cc-isolated.sh:906` (r1, r2, r3; to: orchestrator): `memory_review` ends the launcher with 141 on a large memory change, and after a session the git exit scan is then skipped. It needs its own unit of work. Named in the research doc and the marker for the dev cycle.
- `test/scripts/dev-cycle-runtime-log.bats:180` (r1, r2, r3; to: orchestrator): missing from the research doc's tables; safe. Rubric C2.

## Verdict stability

24 clusters, by r1's claims. All reporting runs agree on all 24 (23 reported by three runs, one, claim 15, by two). Agreement: 24/24.

## Submitted Claims

All runs are at commit cb15b987. `test/`, `devcontainer-config/`, `scripts/` and `hooks/` had no uncommitted changes. The worktree does hold uncommitted edits under `docs/`. Captured output is in `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/fcs/`, called FCS below. No claim matches a logged hallucination pattern.

## Claim 25: "The changed searches return the same status as the old ones on short text."

**Submitted by:** security-reviewer
**Location:** `test/cc-isolated-functions.bats:161-165`, `:1075`, `:1081`, `:1084`, `:1317`, `:1331`, `:1339`, `:1485`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `echo`, `printf '%s\n'` and two-value `printf` forms against their here-strings, on 24 short texts and the literal patterns searched for in this file; does not establish equality on long text, when a here-string's temp file cannot be written, or for a pattern that would itself match `-n`, `-e` or `-E`.
**Legibility-target:** the orchestrator deciding whether the 12 replacements keep each check's meaning.

What a search matches is unchanged. The old status was not fully fixed on short text of several lines, because it could occasionally be 141 on a match.

- **Same result in the comparison.** 1,296 old/new pairs gave 0 differences. The texts included empty text, `-n`, `-e`, `-E`, backslash sequences, blank trailing lines, a non-UTF-8 byte, near-misses and no match.
- **The unverified `-n` case.** `echo` does swallow it. With text `-n` and a pattern that matches it, the old form returned 1 and the new form 0. None of this file's literal patterns matches `-n`, so no search here changes result.
- **The missing qualifier.** With `pipefail` on, the old form sometimes returned 141 on a match in text of 224 to 747 characters. I ran 3,000 searches per row, pinned to one CPU, while the full suite was also running. The texts were built with the launcher's own functions on a fake config:

| Text searched | Length | Old form: 141 | New form: non-zero |
|---|---|---|---|
| manifest, `devcontainer.json` | 747 | 1 | 0 |
| manifest, `cc-isolated.sh` | 747 | 1 | 0 |
| manifest, `egress/base.txt` | 747 | 2 | 0 |
| both lists, `devcontainer.json` | 153 + 69 | 2 | 0 |
| manifest, `Dockerfile` | 747 | 0 | 0 |
| bless output, the `Next:` line | 1,914 | 0 | 0 |

The precise version: "the same status on short text, except that the old form could rarely return 141 on a match in multi-line text; the new form does not." That difference is the fault the branch fixes, so it is not a regression.

The replacement at the item lookup is:

```bash
# test/cc-isolated-functions.bats:1081
grep -qx "$item" <<< "$enf"$'\n'"$host" || { echo "PAYLOAD item not hashed: $item"; return 1; }
```

(excerpt is one line; the enclosing test continues to its closing brace — read)

Provenance (cwd FCS for both):
- `timeout 300 bash pairs.sh`, exit 0, started 2026-12-29T15:31:20-08:00.
- `timeout 500 taskset -c 5 bash race.sh 3000 /workspace/.worktrees/wt-2026-12-29-no-early-exit-pipes-in-tests`, exit 0, started 2026-12-29T15:31:23-08:00.

**Evidence:** `test/cc-isolated-functions.bats:161-165`, `:1074-1085`, `:1317`, `:1331`, `:1339`, `:1485`; `devcontainer-config/cc-isolated.sh:83` (`set -euo pipefail`); FCS`/pairs.log`, FCS`/race.log`; scripts FCS`/pairs.sh`, FCS`/race.sh`

---

## Claim 26a: "The 'in both lists' check fails when a list entry breaks the rule."

**Submitted by:** security-reviewer
**Location:** `test/cc-isolated-functions.bats:1074-1076`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each of the five host tools added in turn to `enforcement_files`; does not establish this check's behavior when the host list itself changes, which the exact comparison at `:1073` tests first.
**Legibility-target:** the orchestrator deciding whether this no-match check still fails when it should.

I planted each host tool in `enforcement_files` in a scratch copy. The test failed all five times with `in both lists: <tool>`, in the old and the new test file. The unplanted copy passed in both.

```bash
# test/cc-isolated-functions.bats:1074-1076
for item in $host; do
  if grep -qx "$item" <<< "$enf"; then echo "in both lists: $item"; return 1; fi
done
```

(excerpt ends :1076; the enclosing test continues to its closing brace — read)

Provenance: `timeout 550 bash run.sh "$D/plant"` (`$D` is FCS), cwd FCS`/plant`, exit 0, started 2026-12-29T15:31:57-08:00. It runs `bats -f "every regular file in install.sh"` on each planted copy.

**Evidence:** `test/cc-isolated-functions.bats:1072-1076`; `devcontainer-config/cc-isolated.sh:146-169`, `:217-223`; FCS`/plant.log`; script FCS`/plant/run.sh`

---

## Claim 26b: "The 'the image COPYs host tool' check fails when a single-source `COPY` line breaks the rule. `ADD` and multi-source `COPY` lines are missed, before and after the change."

**Submitted by:** security-reviewer
**Location:** `test/cc-isolated-functions.bats:1083-1085`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the planted Dockerfile lines listed below, in the old and new test files; does not establish behavior for line continuations, heredoc `COPY`, `COPY --from`, or a host tool placed inside a copied directory.
**Legibility-target:** the orchestrator deciding whether this no-match check still fails when it should, and what it never covered.

The claim holds for the ordinary spelling, `COPY <tool> <dest>`, for all five host tools. It needs two qualifiers. Old and new gave the same result for every line tried, so the change caused neither.

| Planted line | Result, old and new |
|---|---|
| `COPY <tool> /usr/local/bin/`, each of the five; also with a trailing `/` or extra spaces | this check fails, as claimed |
| `COPY ./cc-push.sh`, `COPY --chmod=755 cc-push.sh`, `COPY ["cc-push.sh", …]`, `COPY cc-*.sh` | this check misses it; the test still fails at the next loop, "Dockerfile COPYs … but PAYLOAD lacks it" |
| `copy cc-push.sh` in lower case, an indented `COPY`, or a tab after `COPY` | **missed; the test passes** |
| `COPY init-firewall.sh cc-push.sh /x/` (host tool second) | missed; the test passes, as claimed |
| `COPY cc-push.sh init-firewall.sh /x/` (host tool first) | this check fails, so not every multi-source line is missed |
| `ADD cc-push.sh /x/` | missed; the test passes, as claimed |

The cause is the input to the loop, which the branch did not change:

```bash
# test/cc-isolated-functions.bats:1083-1085
while read -r copied; do
  if grep -qx "${copied%/}" <<< "$host"; then echo "the image COPYs host tool $copied"; return 1; fi
done < <(grep -E '^COPY ' "$CONFIG_SRC/Dockerfile" | awk '{print $2}')
```

(excerpt ends :1085; the enclosing test continues to its closing brace — read)

The precise version: "fails on a plainly written `COPY <tool> <dest>` line; misses `ADD`, a host tool that is not the first source, and a `COPY` that is indented, in lower case or followed by a tab." A search for `COPY` and `ADD` lines, including indented and lower-case `copy`, found only five plain single-source ones in today's Dockerfile, for example `COPY init-firewall.sh /usr/local/bin/` (`devcontainer-config/Dockerfile:464`).

Provenance: the same run as Claim 26a.

**Evidence:** `test/cc-isolated-functions.bats:1083-1090`; `devcontainer-config/Dockerfile:463-477`; `devcontainer-config/install.sh:121`; FCS`/plant.log`

---

## Claim 27: "The whole test file passes at cb15b987 (224 of 224), run with plain `bats`."

**Submitted by:** security-reviewer
**Location:** `test/cc-isolated-functions.bats:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one full run in this sandbox with bats 1.8.2, bash 5.2.15 and GNU grep 3.8; does not establish freedom from rare flakes, a pass under `scripts/confine-tests.sh`, or the result of any other test file.
**Legibility-target:** the orchestrator deciding whether the changed file is green at the commit under review.

The log has the plan line `1..224`, 224 `ok` lines, no `not ok` and no skips (paraphrased — no quote available because these are counts over a 224-line log). The run took 1 minute 48 seconds, not the 4 to 6 minutes expected.

Provenance: `timeout 1500 bats test/cc-isolated-functions.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-no-early-exit-pipes-in-tests`, exit 0, 2026-12-29T15:30:29-08:00 to 15:32:17-08:00. `git rev-parse HEAD` gave cb15b987941925073e17febf7f55573041553900.

**Evidence:** `test/cc-isolated-functions.bats:1`; FCS`/full-run.log`

---

## Goal-Alignment Note
- Success criterion (restated verbatim): "a complete code-fact-check report returned as your final message, structured per the code-fact-check skill."
- Answered: all eight brief items. The code change is correct as described. The only finding is a small completeness and placement gap in the research doc's tables.
- Out of scope: the `memory_review` fault itself (confirmed, not on this branch); a full 224-test re-run and a health-check re-run (author's logs read, changed tests re-run); a live launch. The report was not saved and nothing was written in the repository, as instructed.
- Escalate: orchestrator, to decide on the claim 7 wording fix and to make sure the `memory_review` fault is filed as its own work item, since it skips the post-session git scan.
