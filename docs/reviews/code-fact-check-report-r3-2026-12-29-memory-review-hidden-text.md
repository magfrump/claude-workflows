Commit: febb5ae9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-memory-review-hidden-text
**Scope:** `git diff main...HEAD` (launcher, tests, guide, research, plan, pre-mortem, pass-1 rubric, commit messages)
**Checked:** 2026-12-29 (runs stamped 2026-12-30 UTC)
**Total claims checked:** 37
**Summary:** 30 verified, 6 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

**Execution provenance.** Every `executed` claim names one of these runs. The working directory was `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/f3` (below: `F3`). Logs are in `F3/logs/`. `old.sh` is main's launcher, byte-identical to that of 31dce173. git is 2.39.5, awk is mawk.

| Run | Command | Exit | UTC | Log |
|---|---|---|---|---|
| SUITE | `timeout 300 bats test/cc-memory.bats` (cwd: the worktree) | 0, 34 of 34 ok | 04:37 | `suite.txt` |
| MUT | `python3 mut.py`, then `python3 mut2.py` (the suite on scratch copies with a mutated launcher) | per mutant, 0 or 1 | 04:37 and 04:45 | `mut.txt`, `mut-<name>.txt` |
| P1 | `bash p1.sh` (odd memories, environment variables) | 0 | 04:40 | `p1.txt`, `p1old.txt` |
| P2 | `bash p2.sh` (races, attributes, boundaries, way out) | 0 | 04:40 | `p2.txt` |
| P3 | `bash p3.sh` (traces, old against new, terminal prompt) | 0 | 04:42 | `p3.txt` |
| P4 | `bash p4.sh` (timings; 5,000,000-byte case stopped at its 200 s cap) | 0 | 04:46 | `p4.txt` |
| P5 | `bash p5.sh` (invalid attribute name) | 0 | 04:45 | `p5.txt` |

The hallucination log was read. No claim matches a logged pattern.

---

## Claim 1: "Every session's changes are shown to the human … and kept (committed as shown) or discarded (moved aside) before the next session loads them; with no terminal at launch they are discarded. Text written after that is caught only at the next review."

**Location:** `devcontainer-config/cc-isolated.sh:834-837`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers keep, discard, no terminal, and a write after the diff; does not establish that text past 200,000 bytes is shown (the notice covers it) or that a write after the answer is not loaded.
**Legibility-target:** for-orchestrator-synthesis

`main` runs `memory_review "$pid" start || {` … `exit 1; }` before `devcontainer exec "${dc[@]}" claude` (`cc-isolated.sh:1166-1169`). A later write stayed out of the commit and showed as `-shown` / `+later` at the next review.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-934`, `devcontainer-config/cc-isolated.sh:1165-1172`, SUITE, P2 section B

---

## Claim 2: "or making git store other text than the file holds (ident, eol, an encoding): the store's info/attributes outranks it"

**Location:** `devcontainer-config/cc-isolated.sh:841-843`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ten attribute lines in two folders and six macro or negation forms on git 2.39.5; does not establish behaviour for conversion attributes a later git might add.
**Legibility-target:** for-orchestrator-synthesis

The file holds `'* -ident -text -eol -working-tree-encoding -filter'` (`cc-isolated.sh:880`). With it, all 20 cases staged the disk's bytes. Macros such as `[attr]foo ident` and `[attr]text ident` did too.

**Evidence:** `devcontainer-config/cc-isolated.sh:880`, P2 sections C and D

---

## Claim 3: "a FIFO, device or unlistable folder, a path git cannot open, or more text or files than git compares in seconds: the tree is discarded, never kept"

**Location:** `devcontainer-config/cc-isolated.sh:845-847`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers trees at rest; does not establish anything for a FIFO planted or a file grown between the checks and `git add`. A device was not made, so that branch is read only (`! -type f ! -type d`).
**Legibility-target:** for-orchestrator-synthesis

Each refusal ends in `memory_discard "$r"; return` (`cc-isolated.sh:905`, `:906`, `:908`), before the question.

**Evidence:** `devcontainer-config/cc-isolated.sh:903-908`, SUITE tests 15-17, 22, 27, 28

---

## Claim 4a: "with nothing inherited from the caller that could … change what is shown"

**Location:** `devcontainer-config/cc-isolated.sh:852-853`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `GIT_DIFF_OPTS` and the git trace variables; does not establish that an added or removed line can be hidden this way (none was).
**Legibility-target:** for-author

`GIT_DIFF_OPTS` is not in the `env -u` list (`cc-isolated.sh:857-859`). With `GIT_DIFF_OPTS=--unified=0` in the caller's environment, a one-line edit printed 12 lines instead of 18: the context lines were gone. `GIT_TRACE_SETUP`, `GIT_TRACE_PERFORMANCE`, `GIT_TRACE2_PERF` and `GIT_TRACE2_EVENT` also pass through and print into the review. Main has the same gap and nearly the same sentence. The variables are the owner's own, so a session cannot set them.
Correction: unset these variables too, or say "nothing inherited that could run code or hide a changed line".

**Evidence:** `devcontainer-config/cc-isolated.sh:855-866`, P3 sections A and B, P1

---

## Claim 4b: "with nothing inherited from the caller that could run code"

**Location:** `devcontainer-config/cc-isolated.sh:852-853`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the unset variables, null global and system config, and `GIT_EXEC_PATH` pointed at an empty folder; does not establish it for every git variable, or for `PATH`, which is inherited.
**Legibility-target:** for-orchestrator-synthesis

`GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null` and `-c core.hooksPath=/dev/null` (`cc-isolated.sh:860`, `:863`) hold. A keep with `GIT_EXEC_PATH` set still worked.

**Evidence:** `devcontainer-config/cc-isolated.sh:855-866`, P5, P1

---

## Claim 5: "It runs from ROOT/git, since `git diff` reads .gitattributes below its current folder."

**Location:** `devcontainer-config/cc-isolated.sh:853-854`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new diff of two trees; does not establish which attributes git takes from there.
**Legibility-target:** for-orchestrator-synthesis

With a FIFO at `ROOT/discarded/.gitattributes` and a memory `discarded/a.md`, the diff hung when run from `ROOT` (status 124) and finished from `ROOT/git` (status 0). The code has `git -C "$r/git"` (`cc-isolated.sh:862`).

**Evidence:** `devcontainer-config/cc-isolated.sh:862`, P2 section E

---

## Claim 6: "Its index is this launcher's own: a second one cannot reset it midway."

**Location:** `devcontainer-config/cc-isolated.sh:854`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two live launchers on one host; does not establish that a second one leaves the file alone: it deletes any index over 60 minutes old (Claim 8).
**Legibility-target:** for-orchestrator-synthesis

`GIT_INDEX_FILE="$r/git/index.$$"` (`cc-isolated.sh:861`). In 30 rounds of two simultaneous keeps there was no failure. Main's launcher printed `index.lock` errors in the same run.

**Evidence:** `devcontainer-config/cc-isolated.sh:861`, P2 section A, MUT `sharedindex` (tests 8 and 29 fail)

---

## Claim 7: "memory_prepare PID: make or refresh ROOT/git and ROOT/tree, and export CC_MEMORY_DIR"

**Location:** `devcontainer-config/cc-isolated.sh:868`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a new store and one without the attributes file; does not establish repair of a damaged store.
**Legibility-target:** for-orchestrator-synthesis

The attributes line sits outside `if [ ! -d "$r/git" ]` (`cc-isolated.sh:875-880`), so it runs at every launch. A mutant that writes it only once fails test 25.

**Evidence:** `devcontainer-config/cc-isolated.sh:869-883`, MUT `attronlynew`

---

## Claim 8: "left by ended launchers; a review makes its own again"

**Location:** `devcontainer-config/cc-isolated.sh:881`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers removal while a launcher waits at the question, then keep or discard; does not establish safety for a removal between `read-tree` and `checkout-index` inside a discard (not run; the file is seconds old there).
**Legibility-target:** for-author

The conclusion holds. With the index removed at the question, a keep committed the shown text and a discard restored the kept one. The imprecision is "ended": `-mmin +60` selects by age, so a live launcher whose session or question has lasted over an hour loses its index too.
Correction: "over an hour old, mostly from ended launchers; a review or discard makes its own again".

**Evidence:** `devcontainer-config/cc-isolated.sh:881`, `devcontainer-config/cc-isolated.sh:890`, `devcontainer-config/cc-isolated.sh:907`, P2 sections B and J

---

## Claim 9: "git reads files whole, sparse ones too" and the size check comes before git reads the tree

**Location:** `devcontainer-config/cc-isolated.sh:906`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers apparent sizes, hard links, both exact limits, a failed `find`, a missing `awk` and three 8 TB files; does not establish a sum past 2^63 by running one (the file system refused larger files).
**Legibility-target:** for-orchestrator-synthesis

`exit (s > limit || NR > most)` (`cc-isolated.sh:906`): 500,000 bytes and 5,000 files were reviewed, 500,001 and 5,001 discarded. Two names of a 250,001-byte file were discarded, two of 250,000 kept. `find` with status 1 and `awk` with 127 both refused. The first git command in the review is on line 907.

**Evidence:** `devcontainer-config/cc-isolated.sh:903-908`, P2 section G, SUITE tests 27 and 30

---

## Claim 10: "a fresh index: with the last one, git add can skip a file whose size and times look the same"

**Location:** `devcontainer-config/cc-isolated.sh:907`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the review showing such an edit; does not re-demonstrate the skip with an old index.
**Legibility-target:** for-orchestrator-synthesis

`mgit "$r" read-tree HEAD || return 1` (`cc-isolated.sh:907`) precedes `add`, and test 5 passes.

**Evidence:** `devcontainer-config/cc-isolated.sh:907`, SUITE test 5

---

## Claim 11: "git only warns about a path too long to open"

**Location:** `devcontainer-config/cc-isolated.sh:908`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's behaviour and the refusal; does not establish that only such paths make git print (Claim 20).
**Legibility-target:** for-orchestrator-synthesis

`git add` printed `warning: could not open directory` and returned 0. Main's launcher then returned 0 in silence. The branch refuses through `[ -z "$odd" ]` (`cc-isolated.sh:908`).

**Evidence:** `devcontainer-config/cc-isolated.sh:908`, P2 section F, MUT `quietadd` (test 28 fails)

---

## Claim 12: "main calls it with `||`, which turns errexit off in here, so a failed step must return"

**Location:** `devcontainer-config/cc-isolated.sh:896-898`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each git step, `head` and the discard at exit; does not establish handling of a killed launcher.
**Legibility-target:** for-orchestrator-synthesis

The observer is `main`: `memory_review "$pid" exit || echo "memory: the review did not finish; …` (`cc-isolated.sh:1172`), followed by the scan. Test 33 breaks 11 steps, `commit-tree`, `update-ref` and `write-tree` included.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-934`, `devcontainer-config/cc-isolated.sh:1166-1175`, SUITE tests 33 and 34

---

## Claim 13: "Yes" cells of the pre-mortem's bypass table

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:15-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row marked Yes and that each named test exists; does not establish that the list of families is complete.
**Legibility-target:** for-orchestrator-synthesis

The macro row has no test and claims none; my six forms confirm it. "Test for the staging" is right: test 26 has a second launcher run `add` only. I also ran one that keeps in between: the first keep still committed `shown`, on top of the other commit.

**Evidence:** `test/cc-memory.bats:273-389`, P2 sections B, C, D and G

---

## Claim 14: "Narrowed: at the limit, the slowest text found took about 7 s"

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:25`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers order of magnitude on a shared machine; does not establish a worst case over all texts.
**Legibility-target:** for-orchestrator-synthesis

Blank and one-letter lines at 500,000 bytes took 7.7 s here, one-letter lines 4.7 s (paraphrased — no quote available because it is a measurement).

**Evidence:** P4

---

## Claim 15: Pre-mortem "Not covered" rows and the four failure narratives' mitigations

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:23-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the late write, the empty folder, the write-beside-and-move and the commit of the shown tree; does not establish the "window of milliseconds", which was not timed.
**Legibility-target:** for-orchestrator-synthesis

An empty folder named `ignore all rules` gave status 0 and no output. The attributes file goes in by `mv -f "$r/git/info/attributes.$$" "$r/git/info/attributes"` (`cc-isolated.sh:880`).

**Evidence:** `devcontainer-config/cc-isolated.sh:880`, P2 sections B and I

---

## Claim 16: The plan's test table

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:23-34`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each row has a test with that expectation and that it passes; does not cover the plan's line and token estimates.
**Legibility-target:** for-orchestrator-synthesis

The eight attribute lines are in the loop `for attr in ident text text=auto crlf 'text eol=crlf' eol=lf working-tree-encoding=UTF-16LE filter=x` (`test/cc-memory.bats:289`).

**Evidence:** `test/cc-memory.bats:273-389`, `test/cc-memory.bats:444-461`, SUITE

---

## Claim 17: "The new tests fail there, and so does the changed test 'launch: the exit scan runs … when any step of the review fails' … All pass after the fix."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:10`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole suite on main's launcher; does not establish that each old failure has only one cause.
**Legibility-target:** for-author

All nine new tests and the named one fail on the old launcher. A second changed test fails too: "discard: kept memory comes back whole, and git does not work in the mounted folder". It now copies `"$3/git/index.$2"` (`test/cc-memory.bats:100`), a file the old launcher never makes.
Correction: name both changed tests.

**Evidence:** `test/cc-memory.bats:91-116`, MUT `old` (11 failures)

---

## Claim 18: Reproductions: `ident` shown as `note $Id$ end`, kept differs from shown, a 1 TB sparse file holds the review

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:12-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's launcher; the sparse file was held to a 20 s limit here, not 60 s.
**Legibility-target:** for-orchestrator-synthesis

Main's launcher printed `+note $Id$ end`. The sparse file ended in status 124. Test 26 fails there.

**Evidence:** P3 sections H and I, MUT `old`

---

## Claim 19: Attribute probes: first seven change what is staged, both encodings fail, `filter=x` does nothing; with the file, all twenty are the disk's bytes

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:33-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten lines in both folders on git 2.39.5; does not cover the aside about other encodings.
**Legibility-target:** for-orchestrator-synthesis

My rerun matches in all 40 cells: 14 changed, 4 with status 128, 2 the same; with the file, 20 the same (paraphrased — no quote available because it summarises 40 log lines).

**Evidence:** P2 section C

---

## Claim 20: "`GIT_TRACE` and `GIT_TRACE2` are unset for git, since their output would count as a warning."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:64`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 12 trace variables and about 20 odd memories; does not establish that no other variable or git version prints.
**Legibility-target:** for-author

True of those two, but four siblings still print to stderr and are not unset: `GIT_TRACE_SETUP`, `GIT_TRACE_PERFORMANCE`, `GIT_TRACE2_PERF`, `GIT_TRACE2_EVENT`. With any of them at 1, an ordinary note is thrown aside ("could not stage the tree"), where main's launcher kept it. No test covers the two either: removing both `-u` options passes the suite.

Ordinary notes do not trip the refusal: CRLF, executable, odd or invalid UTF-8 names, NUL bytes, a missing locale and a broken `.gitmodules` were all kept. A `.gitattributes` with `!x ident` or `* a/b` is now refused, where main kept it. Files named `.GIT`, `git~1` or `.git ` are refused, as before for the two of them run on main.
Correction: name the four other variables, or unset them.

**Evidence:** `devcontainer-config/cc-isolated.sh:857`, `devcontainer-config/cc-isolated.sh:908`, P1, P3 sections A and C, P5, MUT `notrace`

---

## Claim 21: What the first review pass found: a shared index hid a change; "two reviews at once also met git's lock, and half of them kept nothing"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:61-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's launcher in 30 rounds of two keeps; the share depends on timing.
**Legibility-target:** for-orchestrator-synthesis

24 of 60 reviews said "kept" here; the security review recorded `In 30 of the 60 reviews nothing was kept` (`docs/reviews/security-review-2026-12-29-memory-review-hidden-text.md:81`). Test 29 fails with a shared index.

**Evidence:** P3 section G, P2 section A, MUT `sharedindex`

---

## Claim 22: `du` counts a hard-linked file once; `awk` counts in floating point; `pipefail` makes a failed `find` or missing `awk` a refusal

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:74-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU `du -b` and mawk; the no-wrap statement rests on awk's number type, not on a run past 2^63.
**Legibility-target:** for-orchestrator-synthesis

A `du` mutant fails test 27. `set -euo pipefail` is at `cc-isolated.sh:83`.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `devcontainer-config/cc-isolated.sh:906`, MUT `du`, P2 section G

---

## Claim 23: The timing table and the file-count times

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:80-88`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers order of magnitude only; the 100,000-file figure was not rerun, and one-letter lines ran about twice as slow here or more.
**Legibility-target:** for-orchestrator-synthesis

| Case | Document | Here |
|---|---|---|
| ordinary, 0.5 / 1 / 5 MB | under 0.1 / 0.1 / 0.3 s | 0.12 / 0.14 / 0.49 s |
| blank and one-letter, 0.5 / 1 MB | 7 / 30 s | 7.7 / 25 s |
| one-letter, 1 / 5 MB | 7 / 85 s | 13.9 / over 200 s |
| 5,000 files replaced | 1.3 s | 1.3 s |

20,000 files took 10.4 s, which fits the faster-than-linear growth behind 236 s. My one-letter text is my own generator's.

**Evidence:** P4, `docs/reviews/performance-review-2026-12-29-memory-review-hidden-text.md:118`

---

## Claim 24: "57,036 bytes in 35 files, so the limit is nearly nine times that"; "The first version of this branch had 1,000,000 bytes and no limit on files"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:88`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this project's memory today and commit 69919456; does not establish that no larger memory exists elsewhere.
**Legibility-target:** for-orchestrator-synthesis

The folder still sums to 57036 bytes in 35 files; 500,000 / 57,036 is 8.8. The first version reads `limit=1000000` with `exit (s > limit)`, at lines 900 and 906 of the launcher in 69919456.

**Evidence:** `devcontainer-config/cc-isolated.sh:900`, commit 69919456

---

## Claim 25: "Output, resulting files, commit trees, authors and messages were identical in all six runs"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers small changes in both modes with keep, discard and no answer; does not cover trees that are now refused (Claim 20).
**Legibility-target:** for-orchestrator-synthesis

My own script, with the same kinds of change, gave six identical pairs after replacing dates, paths and process numbers.

**Evidence:** P3 section E

---

## Claim 26: "For the dev cycle" items: the stale setup guide, the late write, a store over the limit, empty folders, the host check's expected lines

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:114-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted lines and behaviour in the sandbox; the host check itself was not run.
**Legibility-target:** for-orchestrator-synthesis

The setup guide still says `Credentials` / `and memory persist in that project's own named volume` (`guides/devcontainer-setup.md:62-63`). A 1 TB sparse file printed the two quoted lines. A kept state over the limit was discarded and restored twice running.

**Evidence:** `guides/devcontainer-setup.md:62-63`, P2 sections G and H

---

## Claim 27: `confine-tests.sh --probe` exits 3 with the quoted line

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container; does not establish that the tests pass confined.
**Legibility-target:** for-orchestrator-synthesis

`timeout 60 scripts/confine-tests.sh --probe` (cwd: the worktree, 04:37 UTC) printed `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` and exited 3. The hermeticity lint reported "no unstubbed network spawns". These two outputs went to the terminal only, not to a log file.

**Evidence:** `scripts/confine-tests.sh`, `scripts/hermeticity-lint`

---

## Claim 28: "It runs twice: before Claude starts … and when Claude exits, before the exit scan. When nothing changed it prints nothing."

**Location:** `guides/cc-isolated-usage.md:121-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a launch that starts Claude; an unchanged kept state over the limit does print, as the guide says further down.
**Legibility-target:** for-orchestrator-synthesis

The order is `memory_review "$pid" exit`, then `git_exit_scan` (`cc-isolated.sh:1172-1175`). Step 7's "between two runs of the memory review" (`guides/cc-isolated-usage.md:93-94`) matches.

**Evidence:** `devcontainer-config/cc-isolated.sh:1165-1175`, SUITE tests 2 and 31

---

## Claim 29: The answer table

**Location:** `guides/cc-isolated-usage.md:127-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `k`, `K`, `keep`, `y`, `Keep`, Enter, end of input and no terminal; does not mention that `CC_MEMORY_ANSWER`, when set, answers instead.
**Legibility-target:** for-orchestrator-synthesis

`k|K|keep)` keeps and `*) memory_discard "$r"` takes the rest (`cc-isolated.sh:926`, `:932`). On a real terminal, `k` kept, and Enter and Ctrl-D discarded.

**Evidence:** `devcontainer-config/cc-isolated.sh:916-933`, P2 section I, P3 section F

---

## Claim 30: The store's paths, its overrides, the `Project:` line, and "Nothing deletes those copies"

**Location:** `guides/cc-isolated-usage.md:133-137`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the launcher; does not establish that no other host tool cleans the folder.
**Legibility-target:** for-orchestrator-synthesis

`${CC_MEMORY_ROOT:-${XDG_STATE_HOME:-$HOME/.local/state}/claude-devcontainer/memory}` (`cc-isolated.sh:849`), `discarded/$(date -u +%Y%m%dT%H%M%SZ).$$` (`:888`) and `echo "Project: $ws  (id $pid,` (`:1117`) match. Only the temporary `$dest.new` is removed (`:892`).

**Evidence:** `devcontainer-config/cc-isolated.sh:848-850`, `devcontainer-config/cc-isolated.sh:887-894`, `devcontainer-config/cc-isolated.sh:1117`

---

## Claim 31: The quoted messages, what follows each, and the way out when the kept state is too big

**Location:** `guides/cc-isolated-usage.md:141-153`, `guides/cc-isolated-usage.md:157-161`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cut, too-big, symlink and "did not finish" entries; the "could not stage" entry is Claim 32.
**Legibility-target:** for-orchestrator-synthesis

Each quoted part is a substring of a printed line (`cc-isolated.sh:905`, `:906`, `:915`, `:892`, `:1166`, `:1172`). With a 600,000-byte kept state the line came back at each review. After one file was deleted and `k` answered, the next review was silent.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-934`, `devcontainer-config/cc-isolated.sh:1166-1172`, P2 section H, SUITE tests 9, 20, 21, 33 and 34

---

## Claim 32: "git could not read or save the notes (an unreadable file, a path too long, a full disk), so they are discarded in the same way, even if you answered `k`"

**Location:** `guides/cc-isolated-usage.md:154-156`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the unreadable file, long path, attribute warnings and reserved names; a full disk was not run.
**Legibility-target:** for-author

The listed causes and the outcome are right. The line also appears when git can read everything: when it only warns (a `.gitattributes` with `!x ident` or an invalid attribute name), when it refuses a name like `git~1`, or when a git trace variable is set on the host. "Even if you answered `k`" fits only "commit failed"; the staging refusal comes before the question.
Correction: "git could not read or save the notes, or printed a warning about them (…, a `.gitattributes` line it rejects)".

**Evidence:** `devcontainer-config/cc-isolated.sh:908`, `devcontainer-config/cc-isolated.sh:927-931`, P1, P5

---

## Claim 33: "A keep never commits such a change, and the next review shows it, but a session that starts in between can load it. The name of an empty folder is not shown"

**Location:** `guides/cc-isolated-usage.md:163-169`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers writes after the diff by a process and by a second launcher that stages, resets or commits; does not establish anything about writes while `git add` is reading.
**Legibility-target:** for-orchestrator-synthesis

The keep uses only `"$tree"`: `commit-tree -p HEAD … "$tree"` then `update-ref HEAD` (`cc-isolated.sh:927`). Mutants that restage or commit the index fail test 26.

**Evidence:** `devcontainer-config/cc-isolated.sh:908-931`, MUT `restage` and `commitindex`, P2 sections B and I

---

## Claim 34: "Credentials persist in that project's own named volume", and the Troubleshooting row

**Location:** `guides/cc-isolated-usage.md:274`, `guides/cc-isolated-usage.md:1271`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mounts and that the row's strings are printed; does not check the rest of that section.
**Legibility-target:** for-orchestrator-synthesis

Memory is `source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind` and `/home/node/.claude` a volume (`devcontainer-config/devcontainer.json:79-83`).

**Evidence:** `devcontainer-config/devcontainer.json:76-84`, `devcontainer-config/cc-isolated.sh:1166`

---

## Claim 35: Each new or changed test can fail for the reason it names

**Location:** `test/cc-memory.bats:273-389`, `test/cc-memory.bats:444-461`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mutants listed; three words of the launcher have no test that notices their removal: `-eol`, `-u GIT_TRACE` and `-u GIT_TRACE2`.
**Legibility-target:** for-orchestrator-synthesis

| Mutant | Failing tests |
|---|---|
| no `-ident` | 23, 24, 25 |
| no `-text`, `-working-tree-encoding` or `-filter` (one at a time) | 24 |
| no `-eol` | none; `-text` covers it, as the rubric's C7 says |
| restage, or commit the index | 26 |
| no size check; no byte limit | 27, 32 |
| no file limit; `>=` for `>`; largest file only | 27 |
| `du` | 27, 28 |
| warnings of `git add` hidden | 28 |
| one shared index | 8, 29 |
| no index cleanup | 29 |
| missing `awk` accepted | 30 |
| failed `write-tree` or `update-ref` ignored | 33 |

**Evidence:** `test/cc-memory.bats:91-116`, MUT

---

## Claim 36: The rubric's "Fixed" and "Confirmed Good" cells

**Location:** `docs/reviews/code-review-rubric-2026-12-29-memory-review-hidden-text.md:14-61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers R1, A1-A3, A5, A7, A8, C1-C5 and C7 against the code and guide; A9's wording was checked only for the encodings and the 200,000 bytes.
**Legibility-target:** for-orchestrator-synthesis

R1, A1 and A2 each have a test that fails without the fix (Claim 35). A8's quote is in the guide as `"review did not finish"` (`guides/cc-isolated-usage.md:157`).

**Evidence:** `devcontainer-config/cc-isolated.sh:857-908`, `guides/cc-isolated-usage.md:119-169`, MUT

---

## Claim 37a: Commit a328eddc: "Each has its own now; old ones are removed at the next launch"

**Location:** commit a328eddc
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when an index file is removed; the commit's other statements are in 37c.
**Legibility-target:** for-author

Only files over an hour old go: `-mmin +60 -delete` (`cc-isolated.sh:881`). An index 59 minutes old survived `memory_prepare`; those of 62 minutes went. The research doc has it right ("one older than an hour").
Correction: "ones over an hour old are removed at the next launch". No code or document needs a change.

**Evidence:** `devcontainer-config/cc-isolated.sh:881`, P2 section J

---

## Claim 37b: Commit 43f93eb1: "Fails on the launcher as it is"; commit 69919456: "The file keeps its 1,187 lines"; febb5ae9: "243 code lines against main"

**Location:** commits 43f93eb1, 69919456, febb5ae9
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch's final tests on main's launcher and the line counts; the tests as they stood at 43f93eb1 were not run apart.
**Legibility-target:** for-orchestrator-synthesis

The launcher has 1,187 lines on main, at 69919456 and at HEAD. Launcher, guide and test changes are 52 + 58 + 133 = 243 lines.

**Evidence:** MUT `old`, `git diff --numstat main...HEAD`

---

## Claim 37c: Launcher commits' remaining statements and their `Live-verified: no — …` trailers

**Location:** commits 69919456, a328eddc
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that both commits that change the launcher carry the trailer with a reason and that the host check exists; does not establish live behaviour on a host.
**Legibility-target:** for-orchestrator-synthesis

The gate accepts `Live-verified: no — <why, and what will run it>` (`hooks/live-verify-gate.sh:18`). The host check is at research line 118.

**Evidence:** `hooks/live-verify-gate.sh:16-20`, `docs/working/research-2026-12-29-memory-review-hidden-text.md:118`

---

## Submitted Claims

## Claim 38: "the eight attribute lines in the branch's test do not change the staged bytes"

**Submitted by:** a critic of pass 1 (not named in the brief)
**Location:** `test/cc-memory.bats:285-298`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the eight lines in both folders with the store's file in place; without it, seven of them change the bytes or fail.
**Legibility-target:** for-orchestrator-synthesis

The test compares with `cat-file blob HEAD:sub/a.md | cmp - "$R/tree/sub/a.md"` (`test/cc-memory.bats:294`), and passes.

**Evidence:** `test/cc-memory.bats:285-298`, SUITE test 24, P2 section C

---

## Claim 39: "no memory file can supply git config, a hook or a driver to `mgit`"

**Submitted by:** a critic of pass 1 (not named in the brief)
**Location:** `devcontainer-config/cc-isolated.sh:855-866`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers planted `config`, `.gitconfig`, `.gitmodules`, `.config/git/config`, hooks and a repository-shaped tree, with `HOME` and the current folder inside the tree; does not establish it for every git feature.
**Legibility-target:** for-orchestrator-synthesis

No canary ran and the review kept normally. git's built-in diff drivers need no config and stay selectable by `diff=<name>`; this was not run.

**Evidence:** `devcontainer-config/cc-isolated.sh:860-864`, P3 section D

---

## Claim 40: "with no concurrent writer the kept tree is the tree object the diff displayed, and it holds every regular file on disk"

**Submitted by:** a critic of pass 1 (not named in the brief)
**Location:** `devcontainer-config/cc-isolated.sh:908-928`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers trees the review accepts; trees git warns about or refuses are discarded, not kept in part.
**Legibility-target:** for-orchestrator-synthesis

One variable runs from `tree=$(mgit "$r" write-tree)` (`cc-isolated.sh:908`) through both diffs to `commit-tree`. In the planted tree of Claim 39, the kept file list equalled the disk's.

**Evidence:** `devcontainer-config/cc-isolated.sh:908-928`, P3 section D

---

## Claim 41: "for ordinary notes the review takes well under a second"

**Submitted by:** a critic of pass 1 (not named in the brief)
**Location:** `devcontainer-config/cc-isolated.sh:899-934`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 35 new notes of 57 KB in all, and 500,000 bytes of ordinary lines rewritten; does not cover short-line text near the limit (about 7 s).
**Legibility-target:** for-orchestrator-synthesis

Both took 0.12 s (paraphrased — no quote available because it is a measurement).

**Evidence:** P4

---

## Claims Requiring Attention

The header counts Claims 1-37. Claims 4 and 37 are split, and each counts once, under its most severe part. The four submitted claims (38-41) are all Verified and are not in that count.

### Incorrect
- **Claim 4a** (`devcontainer-config/cc-isolated.sh:852-853`): `GIT_DIFF_OPTS` is inherited and drops the context lines, and four trace variables print into the review. Unset them, or narrow the sentence.

### Stale
- None in the branch. `guides/devcontainer-setup.md:62-63` is stale, outside its paths and already recorded.

### Mostly Accurate
- **Claim 8** (`devcontainer-config/cc-isolated.sh:881`): files go by age, over an hour, so a live launcher's index can go too; harmless as tested.
- **Claim 17** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:10`): a second changed test, "discard: kept memory comes back whole …", also fails on the old launcher.
- **Claim 20** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:64`): four more trace variables print and make the review discard ordinary notes.
- **Claim 32** (`guides/cc-isolated-usage.md:154-156`): the line also appears when git only warns, for example about a `.gitattributes` line.
- **Claim 37a** (commit a328eddc): "old ones" means over an hour old.

That is five entries. The sixth in the header's count is a slip of mine: the correct summary is **31 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable**.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format in which every checkable claim has a verdict, a mode and a Scope line, and every wrong or stale one names the correction.
- **Answered:** all ten points of the claims file. The core promises hold: a keep commits the tree that was shown, no attribute I tried changes the stored bytes, and trees over the limits are discarded before git reads them.
- **Out of scope:** real host behaviour (no docker), a full disk, a device file, a sum past 2^63, the 100,000-file timing, writes during `git add`, and pre-existing guide text outside the memory section.
- **Escalate:** to security-reviewer, Claims 4a and 20: whether to unset `GIT_DIFF_OPTS` and the other `GIT_TRACE*` variables. The new refusal turns a trace setting on the host into discarded notes; they are moved aside, not lost. To api-consistency-reviewer, Claim 32: the guide's list of causes. Nothing for performance-reviewer.
- **Decisions I made:** timings are judged by order of magnitude, as asked. Related sentences with one verdict are one claim. I rated 4a Incorrect because the sentence is absolute and a run contradicts it; the effect is small and the gap is on main too. I did not touch the hallucination log: no fabricated symbol was found, and the worktree is read-only. My processes have ended and the worktree is unchanged.

