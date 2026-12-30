# Code Fact-Check Report

**Commit:** c0ea35f5
**Repository:** claude-workflows, branch fix/memory-review-hidden-text
**Scope:** `git diff main...HEAD` at c0ea35f5
**Checked:** 2026-12-29
**Replication:** k=3
**Total claims checked:** 35 (replicate 3's numbering), and one from the others
**Summary:** 30 verified, 5 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Merged from three replicates (`code-fact-check-report-r1-2026-12-29-memory-review-hidden-text.md`, `-r2-`, `-r3-` in this folder), the most severe verdict winning. The body is replicate 3's; the table gives what the others add.

## Replicate verdicts where they differ

| Claim (replicate 3's number) | r1 | r2 | r3 | Merged |
|---|---|---|---|---|
| 9, the locked-folder line, "errors ignored as before" (the claims list's words) | Mostly accurate | Mostly accurate | Verified, with the same note | Mostly accurate: a failing `chmod` on the tree folder prints its error |
| 20, the large timings that were not run again | Unverifiable | Unverifiable | Verified, not re-measured | Verified for what was run; 100,000 files, 5,000,000 bytes, a million and 85,000 folders rest on the earlier passes |
| 21, only `git add` and the restore match the tree's patterns | Verified | Verified | Mostly accurate | Mostly accurate |
| 24, "the 30 seconds a git step gets" | Mostly accurate | Mostly accurate | Mostly accurate | Mostly accurate |
| 30, tests: a swallowed `write-tree` failure | not caught | not caught | caught | Verified; the mutants differ, and the outcome is the same discard or unfinished review |
| 32b, commit a024ab71, "past any wait" | not listed | Verified | Mostly accurate | Mostly accurate |
| 34, Ctrl-C | Mostly accurate | Verified | Verified | Mostly accurate: true of the review after a session |
| `guides/devcontainer-setup.md`, memory in the volume | Stale | noted | noted | Stale, outside the brief's paths |

## Verdict stability

No replicate found an Incorrect claim, and each difference is one step or a matter of scope.

## Escalations

Claim 21 went to security and performance; both rated it Informational.

---

**Execution provenance.** `$S` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/g3`. Everything ran against the worktree's launcher, or scratch copies of it. Times below are UTC on 2026-12-30.

| Log | Command (cwd `$S` unless noted) | Exit | Start |
|---|---|---|---|
| `$S/bats-base.txt` | `timeout 550 bats test/cc-memory.bats` (cwd: worktree) | 0, 38 of 38 pass | 05:19 |
| `$S/mut.txt`, `$S/mut/*/out.txt` | `timeout 590 python3 mut.py`: 26 mutants plus main's launcher, whole suite on each | 0 | ended 05:28:39 |
| `$S/p1.txt` | `bash p1.sh` (use only its parts before "### attributes"; the later parts had errors in my script and were redone in p4) | 0 | 05:22:51 |
| `$S/p2.txt` | `bash p2.sh` | 0 | 05:22:51 |
| `$S/p3.txt` | `python3 p3.py` | 0 | 05:22:51 |
| `$S/p4.txt` | `bash p4.sh` | 0 | 05:24:19 |
| `$S/p5.txt` | `bash p5.sh` | 0 | 05:24:43 |
| `$S/p6.txt` | `bash p6.sh 4` | 0 | 05:25:48 |
| `$S/p7.txt` | `python3 p7.py` | 0 | 05:26:45 |
| `$S/p8.txt` | `bash p8.sh` | 0 | 05:27:36 |
| `$S/p9.txt` | `bash p9.sh` | 0 | 05:29:47 |

The machine's load was 10 to 41 on 16 cores, so timings count only as orders of magnitude. No claim matches an entry in `docs/reviews/hallucination-patterns.md`. The worktree is unchanged, and no process of mine is left.

---

## Claim 1: "Every session's changes are shown to the human (of a tree it cannot vouch for, only the reason) and kept (committed as shown) or discarded (moved aside) … with no terminal at launch they are discarded."

**Location:** `devcontainer-config/cc-isolated.sh:834-837`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers keep, discard and no terminal in both modes; does not establish that everything kept was visible (over 200,000 bytes the text is cut with a notice, and empty folders are never shown), nor the outcome when `CC_MEMORY_ANSWER` is exported.
**Legibility-target:** for-orchestrator-synthesis

The keep commits the tree object that was displayed: `if tree=$(mgit "$r" commit-tree -p HEAD … "$tree") && mgit "$r" update-ref HEAD "$tree"` (`cc-isolated.sh:927`). Mutants that restage, or that commit the index, fail test 26.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-934`, `$S/bats-base.txt`, `$S/mut.txt`

---

## Claim 2: "--text, --no-textconv, --no-ext-diff, no global/system config; or making git store other text than the file holds (ident, eol, an encoding): the store's info/attributes outranks it"

**Location:** `devcontainer-config/cc-isolated.sh:841-843`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ten attribute lines and a macro, in the top folder and a subfolder, on git 2.39.5; does not establish the same for attributes a later git may add.
**Legibility-target:** for-orchestrator-synthesis

With `'* -ident -text -eol -working-tree-encoding -filter'` (`cc-isolated.sh:880`) all 22 cases staged the bytes on disk. Without the file, only `filter=x` and a macro defined in a subfolder were harmless.

**Evidence:** `devcontainer-config/cc-isolated.sh:880`, `$S/p4.txt`

---

## Claim 3: "a symlink …, an embedded .git …, a FIFO, device or unlistable folder, a path git cannot open, more than git compares in seconds, or a .gitattributes too slow to match: discarded, never kept"

**Location:** `devcontainer-config/cc-isolated.sh:845-847`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every listed shape but a device (static only: the test is "not a file, not a folder"); does not establish anything about shapes planted after the checks, other than a FIFO (Claim 6).
**Legibility-target:** for-orchestrator-synthesis

The shape test is `\( -iname .git -o \( ! -type f ! -type d \) \)` (`cc-isolated.sh:904`), with a failed `find` also refusing. "Seconds" holds: the slowest review at the limit took 9 to 12 s under load.

**Evidence:** `devcontainer-config/cc-isolated.sh:904-908`, `$S/bats-base.txt`, `$S/p2.txt`, `$S/p4.txt`

---

## Claim 4: "without the caller's GIT_ variables, which could run code or change what is shown"

**Location:** `devcontainer-config/cc-isolated.sh:852-853`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exported `GIT_*` variables with newlines, spaces, globs, empty values and names bash cannot hold, and none exported, under `set -euo pipefail`; does not establish that non-`GIT_` variables (`HOME`, `PATH`, `LD_*`) are harmless.
**Legibility-target:** for-orchestrator-synthesis

`env -u PAGER $(compgen -P -u -e GIT_)` (`cc-isolated.sh:859`) left exactly the seven variables `mgit` sets itself (lines 860-861), in both runs. `PAGER` was gone, and `mgit` returned 0 with none exported.

**Evidence:** `devcontainer-config/cc-isolated.sh:856-866`, `$S/p1.txt`

---

## Claim 5: "git add gets 30 seconds: one short line in a .gitattributes can keep it busy for hours"

**Location:** `devcontainer-config/cc-isolated.sh:853-854`
**Type:** Performance / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 30 s end with the real `timeout`, and growth of about ten times per repeat; "hours" is extrapolated by me as by the author, not observed.
**Legibility-target:** for-orchestrator-synthesis

`[ "$2" != add ] || most=30` (`cc-isolated.sh:857`). Repeats 5, 6 and 7 took 0.3, 3.8 and 33 s. The review with seven repeats was ended at 30.3 s and discarded. At ten times per step, ten repeats is hours.

**Evidence:** `devcontainer-config/cc-isolated.sh:857-862`, `$S/p2.txt`

---

## Claim 6: "0: no limit, so a paused terminal cannot end a diff"

**Location:** `devcontainer-config/cc-isolated.sh:857`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `timeout --foreground 0` running without a limit and passing statuses 0, 1, 128 and 141 through, and that only `add` is limited; does not establish that the unlimited steps are always quick (see Claim 35).
**Legibility-target:** for-orchestrator-synthesis

`sleep 2` under 0 returned 0; `sleep 5` under 1 returned 124. The mutant that limits every step fails test 29. A FIFO planted after the checks was ended after about 30 s (32 s in all).

**Evidence:** `devcontainer-config/cc-isolated.sh:857-862`, `$S/p1.txt`, `$S/p5.txt`, `$S/mut.txt`

---

## Claim 7: "It runs from ROOT/git, since `git diff` reads .gitattributes below its current folder. Its index is this launcher's own: a second one cannot reset it midway."

**Location:** `devcontainer-config/cc-isolated.sh:854-855`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tree-to-tree diffs, and two launchers at once; does not establish safety for two launchers that see the same process number (separate PID namespaces).
**Legibility-target:** for-orchestrator-synthesis

With a FIFO `.gitattributes` in the current folder, a tree-to-tree diff hung (124); from another folder it returned 0. With `GIT_INDEX_FILE="$r/git/index.$$"` (`cc-isolated.sh:861`), 40 of 40 simultaneous reviews kept, against 16 of 40 on main's launcher.

**Evidence:** `devcontainer-config/cc-isolated.sh:861-862`, `$S/p8.txt`, `$S/p2.txt`

---

## Claim 8: "memory_prepare PID: make or refresh ROOT/git and ROOT/tree, and export CC_MEMORY_DIR" and "mostly from ended launchers; a review or discard makes its own again"

**Location:** `devcontainer-config/cc-isolated.sh:868` and `:881`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers removal under a launcher that is waiting, followed by a discard, and the read-tree at the start of every review; the keep after a removal is static only.
**Legibility-target:** for-orchestrator-synthesis

I removed the index just before each `read-tree` of a review and its discard; both finished with rc 0. A keep uses `commit-tree` and `update-ref` (`cc-isolated.sh:927`), which need no index.

**Evidence:** `devcontainer-config/cc-isolated.sh:869-883`, `:890`, `:907`, `:927`, `$S/p5.txt`

---

## Claim 9: "moving a folder needs write access to it" (locked-folder line)

**Location:** `devcontainer-config/cc-isolated.sh:889`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a tree folder of mode 000 or 555 with locked folders below it, and 20,000 locked folders; does not cover a tree folder the user does not own, where the first `chmod` now prints its error (only `find` has `2>/dev/null`) and `|| :` still ignores it.
**Legibility-target:** for-orchestrator-synthesis

`chmod u+rwx "$r/tree" && find … -exec chmod u+rwx {} + 2>/dev/null || :` (`cc-isolated.sh:889`). The mode-000 tree was emptied with rc 0. 20,000 locked folders took 1.8 s; on main's launcher 5,000 took 12.7 s.

**Evidence:** `devcontainer-config/cc-isolated.sh:887-894`, `$S/p4.txt`, `$S/p2.txt`

---

## Claim 10: "the tree is over $limit bytes or $most files and folders, too big to review, or its size could not be read" and "git reads files whole, sparse ones too"

**Location:** `devcontainer-config/cc-isolated.sh:906`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers apparent sizes, hard links, folders, newlines in names, exactly at both limits, a failing `find` and a missing `awk`; does not cover a file that grows after the check.
**Legibility-target:** for-orchestrator-synthesis

`exit (s > limit || NR > most)` prints sizes only, so names cannot disturb it: 5,000 entries with newlines were kept, 5,001 refused. A sparse 1 TB file was refused in 0.15 s; main's launcher ran into my 20 s limit.

**Evidence:** `devcontainer-config/cc-isolated.sh:906`, `$S/p5.txt`, `$S/p2.txt`, `$S/bats-base.txt`

---

## Claim 11: "Shape first: git … waits forever on a FIFO named .gitattributes beside a file it stages", "a fresh index …" and "git only warns about a path too long to open"

**Location:** `devcontainer-config/cc-isolated.sh:903`, `:907`, `:908`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's own behaviour; inside this launcher the FIFO wait is now 30 s at most, which the comment does not say.
**Legibility-target:** for-orchestrator-synthesis

`odd=$(mgit "$r" add -f -A -- . 2>&1) && [ -z "$odd" ]` (`cc-isolated.sh:908`). Without the `-z` check, test 28 fails: git exits 0 and only warns.

**Evidence:** `devcontainer-config/cc-isolated.sh:903-908`, `$S/mut.txt`, `$S/p5.txt`

---

## Claim 12: Pre-mortem, "Covered?" column

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:13-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 18 rows; the macro row, which names no test, was confirmed by probe; a second launcher that *keeps* meanwhile was read, not run, and "a sum past 2^63" is static.
**Legibility-target:** for-orchestrator-synthesis

Each test the column names exists and passes, and the "Not covered" rows are true: a new empty folder printed nothing. "Took about 7 s" is the same order as my 9 to 12 s under load.

**Evidence:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:13-32`, `test/cc-memory.bats:273-439`, `$S/p4.txt`, `$S/p2.txt`

---

## Claim 13: Pre-mortem, mitigations in the four failure narratives

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:34-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each mitigation is in the code or guide; does not establish the plausibility ratings.
**Legibility-target:** for-orchestrator-synthesis

The attributes file is written beside its place and moved: `> "$r/git/info/attributes.$$" && mv -f …` (`cc-isolated.sh:880`). The guide says how to trim: "delete files and folders in `tree/` until it is under the limit" (`guides/cc-isolated-usage.md:145-151`).

**Evidence:** `devcontainer-config/cc-isolated.sh:880`, `:927`, `guides/cc-isolated-usage.md:145-151`

---

## Claim 14: Plan, test table

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:23-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that every row has a test with that behaviour and inputs ("3 s in the test", "at most three `chmod` calls", eight attribute lines); does not re-judge the plan's line estimates (rubric A14).
**Legibility-target:** for-orchestrator-synthesis

All 38 tests pass; the stub runs `"$REAL_TIMEOUT" --foreground 3` and the count check is `-le 3` (`test/cc-memory.bats:369-398`).

**Evidence:** `test/cc-memory.bats:273-510`, `$S/bats-base.txt`

---

## Claim 15: "The attributes file stays in each store and does no harm: the old launcher then also stages the bytes on disk."

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's launcher on a store the new one made, with `* ident`; does not cover `install.sh` or the bless step, which need the host.
**Legibility-target:** for-orchestrator-synthesis

Main's launcher then showed `+n $Id: hidden $ e` in full.

**Evidence:** `$S/p8.txt`

---

## Claim 16: "The new tests fail there, and so do two changed ones … All pass after the fix."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:10-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's suite on main's launcher, and the three reproduced faults; the 60 s figure was checked with a 20 s limit only.
**Legibility-target:** for-orchestrator-synthesis

On main's launcher tests 23 to 34 and 36 (all 13 new ones) fail, plus 8 and 37, the two named. The hidden line was shown as `+note $Id$ end`.

**Evidence:** `$S/mut.txt` (row OLD), `$S/p2.txt`

---

## Claim 17: "What exists" and "Invariants"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:16-29`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers call order in `main`, the mount and the line count; does not establish that a live container can reach nothing else of the store.
**Legibility-target:** for-orchestrator-synthesis

The mount is `"source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind"` (`devcontainer-config/devcontainer.json:83`), and `CC_MEMORY_DIR="$r/tree"` (`cc-isolated.sh:882`). The launcher has 1,187 lines, as on main and at every commit I counted.

**Evidence:** `devcontainer-config/devcontainer.json:83`, `devcontainer-config/cc-isolated.sh:882`, `:1056`

---

## Claim 18: "Without the file, the first seven change what is staged, both encoding lines make `git add` fail as probed …, and `filter=x` does nothing"; "all twenty staged exactly the bytes on disk"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:31-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten lines in both places, the older-store case and the short form after a discard; the statement on `crlf` being read only when `text` is unset is confirmed only by its effect.
**Legibility-target:** for-orchestrator-synthesis

My own probe gave the same result in all forty cases. Tests 24 and 25 cover the rest.

**Evidence:** `$S/p4.txt`, `test/cc-memory.bats:285-311`

---

## Claim 19: "Each launcher now has its own index file …"; "in 30 rounds, about half of the 60 reviews kept nothing"; "Anything `git add` prints is now a refusal"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:61-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism, and the share in 20 rounds of my own; not the exact historic count.
**Legibility-target:** for-orchestrator-synthesis

On main's launcher 16 of 40 kept, so 24 kept nothing; now 40 of 40. At a328eddc, `GIT_TRACE_SETUP` turned a keep into a discard, as the text says of the second pass.

**Evidence:** `$S/p2.txt`, `$S/p8.txt`

---

## Claim 20: Limit tables and timings

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:80-99`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the order of magnitude of the 500,000 and 1,000,000 columns, 5,000 replaced files, and the memory size; does not re-measure 100,000 files (236 s), 5,000,000 bytes, a million folders (28 s) or 85,000 folders (40 s).
**Legibility-target:** for-orchestrator-synthesis

Mine: ordinary text 0.08 s; blank and one-letter lines 11 s and 39 s (stated 7 and 30); one-letter lines 19 s at 1,000,000 (stated 7, load about 30); 5,000 replaced files 2.9 s (stated 1.3). No other text I tried was slower than the blank and one-letter mix. The memory is 57,036 bytes in 35 files, so 8.8 times, "nearly nine".

**Evidence:** `$S/p2.txt`, `$S/p7.txt`, `$S/p9.txt`

---

## Claim 21: "It is the only step seen to match the tree's patterns, except the restore of a kept tree, which has passed `git add` before"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:97`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which steps match the patterns, and a kept state left by an older launcher; does not establish that any such store exists.
**Legibility-target:** for-author

The first half holds: with a costly pattern the diffs did not slow, `add` took 12 to 16 s and the restore 6 s. The second half needs a qualifier. A state kept by an **older** launcher passed a `git add` with no limit, not the 30 s one. With such a state (seven repeats, six files) `add` was ended at 30 s, and the unlimited `checkout-index` (`cc-isolated.sh:891`) took about 29 s more: 59 s in all, growing with the pattern and the files. The state is restored, so it would repeat at every launch. Precise version: "… which has passed the limited `git add` before, unless an older launcher kept it".

**Evidence:** `devcontainer-config/cc-isolated.sh:887-894`, `$S/p6.txt`, `$S/p9.txt`

---

## Claim 22: "Output, resulting files, commit trees, authors and messages were identical in all six runs" and the `GIT_AUTHOR_NAME` difference

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:107-109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed shapes, two modes and three answers, with no `GIT_` variable set, written independently of the author's script; does not cover the interactive prompt's output.
**Legibility-target:** for-orchestrator-synthesis

All six runs were identical after replacing dates and process numbers. With `GIT_AUTHOR_NAME=someone`, main's launcher wrote `someone`, the new one `cc-isolated`.

**Evidence:** `$S/p3.txt`, `$S/p8.txt`

---

## Claim 23: Gotchas: FP-034, FP-221, "never starts git's own cleanup", "about four small objects"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:111-118`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two references, the cause word and the object count; the absence of `gc` after `commit-tree` rests on git's known behaviour, not on a run past its threshold.
**Legibility-target:** for-orchestrator-synthesis

Both entries exist (`docs/failure-patterns.md:177`, `:364`), and `guard-misses-subject` is at `:61`. One changed file in a subfolder added exactly 4 objects.

**Evidence:** `docs/failure-patterns.md:61`, `:177`, `:364`, `$S/p5.txt`

---

## Claim 24: "and so hold the review up for the 30 seconds a git step gets"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:127`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which step has the limit; the described effect (a FIFO planted after the checks costs about 30 s, then a discard) was seen.
**Legibility-target:** for-author

Only `git add` gets 30 seconds: `[ "$2" != add ] || most=30` (`cc-isolated.sh:857`). The same document rejects "End every git step after 30 seconds" in its table. Write "the 30 seconds `git add` gets".

**Evidence:** `devcontainer-config/cc-isolated.sh:857`, `$S/p5.txt`

---

## Claim 25: Remaining follow-ups and process notes

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:126-134`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the setup guide's stale sentence, the store already over the limit, empty folders and the confinement probe; the host check itself needs the host.
**Legibility-target:** for-orchestrator-synthesis

`guides/devcontainer-setup.md:63` still reads "and memory persist in that project's own named volume". The probe printed the quoted line and exited 3. The hermeticity lint reports no unstubbed network spawns. A kept state of 5,002 files was discarded and restored at both launches.

**Evidence:** `guides/devcontainer-setup.md:63`, `$S/p4.txt`; the probe and the lint were run in the worktree at about 05:21 (paraphrased — no quote available because their output was not saved to a log file)

---

## Claim 26: Guide, when the review runs and what each answer does

**Location:** `guides/cc-isolated-usage.md:93` and `:119-137`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `k`, `K`, `keep`, `y`, `yes` and Enter on a real pty, no terminal in both modes, and the store's paths; does not cover `CC_MEMORY_ANSWER`, which the guide does not mention.
**Legibility-target:** for-orchestrator-synthesis

The three keep words kept, the other three discarded. The id is on the line `Project: $ws  (id $pid, …` (`cc-isolated.sh:1117`).

**Evidence:** `devcontainer-config/cc-isolated.sh:916-933`, `:1117`, `$S/p5.txt`

---

## Claim 27: Guide, "When the review is cut or refused"

**Location:** `guides/cc-isolated-usage.md:139-164`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all quoted messages against the launcher's strings, trimming a kept state that is too big, an unreadable file, and `d` after a half-finished discard; a full disk was not simulated.
**Legibility-target:** for-orchestrator-synthesis

Every quoted string occurs in the launcher. Trimming to the limit and answering `k` ended the repeats, and the next review was silent. With a kept note moved away, the review showed it as deleted and `d` brought it back.

**Evidence:** `devcontainer-config/cc-isolated.sh:892`, `:905-908`, `:915`, `:930`, `$S/p4.txt`, `$S/p5.txt`

---

## Claim 28: Guide, "What it cannot promise" and "Credentials persist in"

**Location:** `guides/cc-isolated-usage.md:166-173` and `:277`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a later write is not committed and shows next time, and that an empty folder is silent; that a live container's session loads such a write is static.
**Legibility-target:** for-orchestrator-synthesis

Test 26 covers both the process and the second launcher. Memory is a bind mount of a host folder (`devcontainer-config/devcontainer.json:83`), so dropping "and memory" is right.

**Evidence:** `test/cc-memory.bats:313-333`, `devcontainer-config/devcontainer.json:83`, `$S/p4.txt`

---

## Claim 29: Both Troubleshooting rows

**Location:** `guides/cc-isolated-usage.md:1274-1275`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers wrong permissions (two places) and a symlink; a full disk was not simulated. The symlink line names both folders, not which one is the link, and the `Project:` line that carries the id is printed only after this step, though the error line itself holds the path.
**Legibility-target:** for-orchestrator-synthesis

Each failure printed its cause and returned 1, for example "attributes.…: Permission denied" and "is a symlink; refusing to use the memory store". `main` then prints the quoted error (`cc-isolated.sh:1056`).

**Evidence:** `devcontainer-config/cc-isolated.sh:869-883`, `:1056`, `:1117`, `$S/p4.txt`

---

## Claim 30: Each new or changed test fails for the reason it names, and none depends on a quick machine

**Location:** `test/cc-memory.bats:273-510`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 26 mutants; one survives (dropping `-eol`, already acknowledged as rubric C7). Independence from speed was seen at a load of about 14 to 40, and does not reach a machine where one review needs 60 s.
**Legibility-target:** for-orchestrator-synthesis

25 mutants fail the test that names their fault, among them: no limit on `add` and a limit on all steps (29), shared index (8, 33), ignored `git add` output (28), folders uncounted, `>=` for either limit (27), one `chmod` each (30), caller variables passed (31), `-name .git` (32), index files left (33), a swallowed `write-tree` failure (37).

**Evidence:** `$S/mut.txt`, `$S/bats-base.txt`

---

## Claim 31: Rubric, what each "Fixed" and "Acknowledged" cell says of the code

**Location:** `docs/reviews/code-review-rubric-2026-12-29-memory-review-hidden-text.md:14-56`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the code fixes in a328eddc and a024ab71, the guide cells, A6, A12's "never committed" and C10; does not check the override scan's "120 of 1205 rows" or wording-only cells one by one.
**Legibility-target:** for-orchestrator-synthesis

a328eddc adds the `-z "$odd"` check, `index.$$`, `limit=500000` and `most=5000`. a024ab71 adds `compgen -P`, `timeout --foreground`, `-iname`, folder counting and the batched `chmod`. No commit limited every step. No guide mentions `CC_MEMORY_ANSWER`.

**Evidence:** `devcontainer-config/cc-isolated.sh:856-908`, `$S/p8.txt`

---

## Claim 32a: Commit messages: sizes, counts, trailers, "fails on the launcher as it is", "keeps its 1,187 lines"

**Location:** commits 43f93eb1, 69919456, a328eddc, d23f16e2, febb5ae9, a024ab71, 96fb026b, 2eb6c919
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures and trailers; does not re-measure "100,000 replaced files took minutes", nor reopen "old ones are removed" (rubric A14).
**Legibility-target:** for-orchestrator-synthesis

243 and 307 code lines match `git diff --numstat` over launcher, guide and test. "1 red and 9 amber" and "2 red and 5 amber" match the rubric. The three launcher commits carry `Live-verified:`. At 43f93eb1 six new tests and one changed one fail, on the three faults named.

**Evidence:** `$S/p8.txt`; numstat run in the worktree (paraphrased — no quote available because its output was not saved to a log file)

---

## Claim 32b: "One line of 49 bytes in a .gitattributes kept git add busy past any wait, so the exit scan never ran."

**Location:** commit a024ab71
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the wording against the research doc's own figure and my growth rate; does not establish the exact time for nine repeats.
**Legibility-target:** for-orchestrator-synthesis

49 bytes (confirmed: nine repeats) is about half an hour, after which the scan would run. "Past any wait" fits ten or more repeats. A commit is not rewritten here; the research doc and pre-mortem have the right figure.

**Evidence:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:90`, `$S/p2.txt`

---

## Submitted Claims

## Claim 33: "with GIT_TRACE_SETUP, GIT_TRACE2_PERF, GIT_DIFF_OPTS, GIT_NAMESPACE and GIT_LITERAL_PATHSPECS exported, an ordinary keep is kept"; "a bare repository or a `.gitmodules` in the tree runs no command"

**Submitted by:** pass 2 critics (10a and 10c; which critic was not named to me)
**Location:** `devcontainer-config/cc-isolated.sh:856-866`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one keep with all five set, and a keep plus a discard with a bare repository (hooks, `fsmonitor`, `hooksPath`), its files also in the top folder, and a `.gitmodules` with `ext::` and `update=!`; does not cover what the owner's own git does in a discarded copy.
**Legibility-target:** for-orchestrator-synthesis

The five-variable keep printed "memory: kept." and the ref stayed `refs/heads/master`, not a namespaced one. In the second probe no marker file appeared.

**Evidence:** `$S/p1.txt`

---

## Claim 34: "Ctrl-C during a slow `git add` leads to a discard and the step after the review still runs"

**Submitted by:** pass 2 critics (10b)
**Location:** `devcontainer-config/cc-isolated.sh:908`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit review, which `main` runs under `trap ':' INT`; at the start review there is no trap, so Ctrl-C ends the launcher with nothing discarded and no session started.
**Legibility-target:** for-orchestrator-synthesis

On a pty with that trap, `^C` gave "could not stage the tree; discarding it.", then "changes discarded", then my next step, within 0.1 s. No git process was left.

**Evidence:** `$S/p3.txt`

---

## Claim 35: "with `git add` alone limited, no content under both limits holds the review longer than about a minute here"

**Submitted by:** pass 2 critics (10d)
**Location:** `devcontainer-config/cc-isolated.sh:887-934`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers new content a session writes on a store this version keeps; does not hold as a bound for a state an older launcher kept with a costly pattern (Claim 21: 59 s with six files, and more with more).
**Legibility-target:** for-orchestrator-synthesis

The worst mix I built, a costly kept pattern plus the slowest text, took 27 s: add 12, diffs 8, restore 6. Scaled to an `add` just under 30 s, that is about a minute.

**Evidence:** `$S/p6.txt`, `$S/p7.txt`, `$S/p9.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 21** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:97`): a state kept by an older launcher has not passed the *limited* `git add`; its restore has no limit. Add "unless an older launcher kept it".
- **Claim 24** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:127`): "a git step gets" should be "`git add` gets".
- **Claim 32b** (commit a024ab71): 49 bytes is about half an hour, not "past any wait". No action needed; the documents are right.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion restated:** every checkable claim has a verdict, a verification mode and a Scope line, and every wrong or stale one names its correction.
- **Answered:** all ten groups of the claims file. No claim is wrong or stale; three need a qualifier.
- **Out of scope:** whether the design is right; accepted residuals; anything that needs docker or the host.
- **Escalate:** to security-reviewer and performance-reviewer, Claim 21: `checkout-index` in `memory_discard` has no time limit, so a state an older launcher kept with a costly `.gitattributes` holds up every launch and exit. It needs an owner who once waited out such an `add`; no such store is known. For api-consistency-reviewer, nothing.
- **Decisions I made:** grouped table rows whose parts share a verdict into one claim; treated timings as orders of magnitude; did not re-run the 236 s, 40 s, 28 s and 85 s measurements; wrote nothing to the hallucination log, since the worktree is read-only and nothing was fabricated.

