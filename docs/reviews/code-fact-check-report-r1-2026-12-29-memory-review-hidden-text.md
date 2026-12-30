Commit: c0ea35f5

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-memory-review-hidden-text (branch fix/memory-review-hidden-text)
**Scope:** `git diff main...HEAD`, plus `guides/devcontainer-setup.md` where it repeats a changed claim
**Checked:** 2026-12-29 (log timestamps are UTC, 2026-12-30T05:07 to 05:16)
**Total claims checked:** 40 (sub-claims counted one by one)
**Summary:** 33 verified, 5 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

No claim in the diff is Incorrect. The one new wording fault is Claim 22. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and nothing needs adding to it.

**Execution record.** All runs used cwd `G` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/g1`, except the suite, which ran from the worktree. `L` is the worktree's launcher. `OLD` is main's launcher, byte-identical to 31dce173's. git is 2.39.5, bash 5.2.15, load average 7 to 32.

| Log | Command | Exit | Start (UTC) |
|---|---|---|---|
| `G/suite.log` | `bats test/cc-memory.bats` | 0, 38 of 38 | 05:07:36 |
| `G/mut.log`, `G/m/<mutant>/log` | `python3 mut.py`: suite on OLD and 25 mutants of a scratch copy | 0 | 05:09:05 |
| `G/probe.log` | `bash probe.sh L G/p` | 0 | 05:09:42 |
| `G/probe2.log` | `bash probe2.sh L G/p2 OLD` | 0 | 05:10:53 |
| `G/probe3.log` | `bash probe3.sh L G/p3 OLD <worktree>` | 0 | 05:14:10 |
| `G/probe4.log` | `bash p4.sh L` (in `G/p4`) | 0 | 05:15:48 |
| `G/probe5.log` | `bash p5.sh L` (in `G/p5`) | 0 | 05:16:26 |

Two sections of `probe.log` ("ten attributes" and "kept state too big") are void. My helper used one process per git call, so each call had its own index. `probe2.log` repeats both correctly.

"Paraphrased (log)" below means: paraphrased — no quote available because the evidence is many lines of captured output in the named log.

---

## Claim 1: "or making git store other text than the file holds (ident, eol, an encoding): the store's info/attributes outranks it"

**Location:** `devcontainer-config/cc-isolated.sh:842-843`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ten attribute lines in the top folder and a subfolder, and a macro that sets three of them; does not establish attributes a later git may add.
**Legibility-target:** for-author

The file is written by `echo '* -ident -text -eol -working-tree-encoding -filter' > "$r/git/info/attributes.$$"` (`cc-isolated.sh:880`). With it, all 20 cases staged the disk's bytes. A tree macro `[attr]foo ident text eol=crlf` was also shown and kept whole. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:880`, `G/probe2.log`, `G/probe.log`

## Claim 2: "a symlink …, an embedded .git …, a FIFO, device or unlistable folder, a path git cannot open, more than git compares in seconds, or a .gitattributes too slow to match: discarded, never kept"

**Location:** `devcontainer-config/cc-isolated.sh:845-847`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed shape with answer `k`, except a device node, which was only read; does not establish what a live process plants after the checks.
**Legibility-target:** for-author

The shape test is `\( -iname .git -o \( ! -type f ! -type d \) \)` (`cc-isolated.sh:904`), which includes devices. Every other shape ended in "changes discarded". Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:904-908`, `G/suite.log`, `G/probe.log`, `G/probe2.log`

## Claim 3: "without the caller's GIT_ variables, which could run code or change what is shown"

**Location:** `devcontainer-config/cc-isolated.sh:852-853`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exported `GIT_*` and `PAGER`, under errexit, nounset and pipefail; does not establish that other variables (locale, `PATH`, `COLUMNS`) have no effect.
**Legibility-target:** for-author

The code is `env -u PAGER $(compgen -P -u -e GIT_)` (`cc-isolated.sh:859`). I exported values with spaces, a glob, `$(x)`, a newline and an empty string. Only the seven variables `mgit` sets reached a stub git, with `mgit`'s own values. With no `GIT_` variable exported it also returned 0. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:856-866`, `G/probe.log`

## Claim 4: "git add gets 30 seconds: one short line in a .gitattributes can keep it busy for hours"

**Location:** `devcontainer-config/cc-isolated.sh:853-854`
**Type:** Configuration / Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the real 30 s limit and the growth from 5 to 7 repeats; the "hours" figure is worked out from that growth, not observed.
**Legibility-target:** for-author

`[ "$2" != add ] || most=30` (`cc-isolated.sh:857`). The 49-byte file ended in a discard after 31.3 s. Five, six and seven repeats of `**/a/` took 0.4, 3.1 and 28.7 s, about ten times more for each. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:857,862`, `G/probe2.log`

## Claim 5: "It runs from ROOT/git, since `git diff` reads .gitattributes below its current folder"

**Location:** `devcontainer-config/cc-isolated.sh:854-855`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tree-to-tree diff the review uses; does not cover commands that enter the work tree (`add`, `checkout-index`).
**Legibility-target:** for-author

A FIFO at `git/.gitattributes` blocked the diff (status 124). One at `tree/.gitattributes` did not (status 0), though it blocked `git add`. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:862`, `G/probe3.log`

## Claim 6: "Its index is this launcher's own: a second one cannot reset it midway"

**Location:** `devcontainer-config/cc-isolated.sh:855`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two launchers with different process numbers; does not establish an order between two keeps, since `update-ref` checks no old value.
**Legibility-target:** for-author

`GIT_INDEX_FILE="$r/git/index.$$"` (`cc-isolated.sh:861`). In 30 rounds of two reviews at once, the new launcher kept 60 of 60. A mutant with one shared index fails the race test at its `+shown` line. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:861`, `G/probe3.log`, `G/m/one-index/log`

## Claim 7: "0: no limit, so a paused terminal cannot end a diff"

**Location:** `devcontainer-config/cc-isolated.sh:857`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `timeout --foreground 0` and that only `add` gets 30; no real paused terminal was used.
**Legibility-target:** for-author

Statuses 5, 137, 141 and 0 passed through `timeout --foreground 0`, and git's own 128 passed through `mgit`. A mutant that limits every step fails the time-limit test. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:857,862`, `G/probe.log`, `G/m/limit-all/log`

## Claim 8: "make or refresh ROOT/git and ROOT/tree"; "mostly from ended launchers; a review or discard makes its own again"

**Location:** `devcontainer-config/cc-isolated.sh:868,881`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an index deleted during a session and while the question waits; does not cover one deleted between `read-tree` and `write-tree`, which would need that step to last an hour.
**Legibility-target:** for-author

Both the review and the discard start with `mgit "$r" read-tree HEAD` (`cc-isolated.sh:890,907`). With every index removed by a second `memory_prepare` while the first waited, the keep still worked. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:880-881,890,907`, `G/probe4.log`

## Claim 9a: "moving a folder needs write access to it" (the locked-folder line opens them)

**Location:** `devcontainer-config/cc-isolated.sh:889`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a mode-000 tree folder with mode-000 folders at two levels below; does not cover folders owned by another user.
**Legibility-target:** for-author

All of it moved to `discarded/`, and the tree folder ended at mode 700 and empty. 2,000 locked folders took 0.2 s, against 4.5 s on OLD. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:887-894`, `G/probe.log`, `G/probe3.log`

## Claim 9b: "errors ignored as before" (from the claims list, not repo text)

**Location:** `devcontainer-config/cc-isolated.sh:889`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `chmod` that fails on the tree folder itself; does not establish that this happens in practice, since the owner can always chmod their own folder.
**Legibility-target:** for-orchestrator-synthesis

The status is still ignored. But in `chmod u+rwx "$r/tree" && find … 2>/dev/null || :` the redirect covers only `find`. So a failing first `chmod` now prints its error (the stub's "chmod: nope" appeared), and the folders below are then not opened. Before, one `find` did both and its errors were hidden.

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, `G/probe.log`

## Claim 10: "the tree is over $limit bytes or $most files and folders, too big to review, or its size could not be read"; "git reads files whole, sparse ones too"

**Location:** `devcontainer-config/cc-isolated.sh:906`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both limits exactly and one past each, hard links, sparse files, a newline in a name, a failed `find` and a missing `awk`; does not establish that the count itself is quick for millions of entries.
**Legibility-target:** for-author

500,000 bytes in 5,000 files was kept; 500,001 bytes or 5,001 files was discarded. A name with newlines counted once. A sum of 2.7e19 still refused. On OLD, the 1 TB sparse file ran into the test's 60 s limit. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:900,906`, `G/probe.log`, `G/probe3.log`, `G/m/old/log`

## Claim 11: "git only warns about a path too long to open"

**Location:** `devcontainer-config/cc-isolated.sh:908`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 25 folders with 200-letter names, and an unreadable file; does not establish that every git warning means unstaged text.
**Legibility-target:** for-author

OLD printed nothing and returned 0 on that tree. The new launcher refuses on `[ -z "$odd" ]` (`cc-isolated.sh:908`). A mutant without that test fails the path test. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:908`, `G/probe3.log`, `G/m/ignore-warn/log`

## Claim 12: "kept (committed as shown) or discarded (moved aside) …; with no terminal at launch they are discarded. Text written after that is caught only at the next review."

**Location:** `devcontainer-config/cc-isolated.sh:834-837`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a write and a second launcher's staging after the diff is shown; where a change is cut at 200,000 bytes, "as shown" includes the part the review says it did not show.
**Legibility-target:** for-author

The keep is `commit-tree -p HEAD … "$tree"` then `update-ref HEAD` (`cc-isolated.sh:927`), on the object that was printed. Mutants that restage or commit the index fail the test at the kept-content line. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:908-932`, `G/m/restage/log`, `G/m/commit-index/log`

## Claim 13: the pre-mortem's "Covered?" column and mitigations

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:14-39`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every "Yes" row and that each named test exists; the "Narrowed" and "Not covered" rows were checked for wording only.
**Legibility-target:** for-author

Each named test exists and fails when its fix is removed (Claim 29). The one exception is dropping `-eol` alone, which `-text` covers and rubric row C7 already records. The row that says "about 7 s" matches 10 to 12 s here on a loaded machine. Paraphrased (log).

**Evidence:** `test/cc-memory.bats:273-440`, `G/mut.log`, `G/probe2.log`

## Claim 14: "About 170 lines"; "About 15 lines changed, no growth"; "About 50 lines"

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:13-15`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diffstat at HEAD; these were estimates, and rubric row A14 already acknowledges them.
**Legibility-target:** for-orchestrator-synthesis

"No growth" is exact: 1,187 lines before and after. The precise figures are 181 changed lines in tests, 64 in the launcher and 62 in the guide. Paraphrased — no quote available because these are `git diff --stat` counts.

**Evidence:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:13-15`

## Claim 15: the plan's test table

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:23-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 14 rows against the tests; does not establish coverage beyond them.
**Legibility-target:** for-author

Every row has a passing test with the stated inputs. "About 1.8 MB" is 1,788,895 bytes, and the tests' "about 350 KB" is 348,894. Paraphrased (log).

**Evidence:** `test/cc-memory.bats:273-440,492-510`, `G/suite.log`, `G/probe3.log`

## Claim 16: "The attributes file stays in each store and does no harm: the old launcher then also stages the bytes on disk"

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers OLD on a new store with `* ident`; does not cover the host steps (`install.sh`, bless).
**Legibility-target:** for-author

OLD showed and kept `+n $Id: hidden $` in full. Paraphrased (log).

**Evidence:** `G/probe3.log`

## Claim 17: "The new tests fail there, and so do two changed ones … All pass after the fix."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which tests fail on 31dce173's launcher; does not establish that each fails there for the race or fault in its title.
**Legibility-target:** for-author

All 13 new tests and the two named changed ones (8 and 37) fail on OLD, and no others. One nuance: "a second launcher … halfway" fails on OLD only at its last line, the old-index check. OLD never calls `write-tree`, so the race is not triggered. The shared-index mutant shows the test does catch the race. Paraphrased (log).

**Evidence:** `G/m/old/log`, `G/m/one-index/log`, `test/cc-memory.bats:416-428`

## Claim 18: the attribute probes (ten lines, twenty cases; `crlf`; encodings; memory kept with hidden text)

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:31-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 only.
**Legibility-target:** for-author

Without the file, seven lines changed the staged text, both encoding lines made `git add` fail, and `filter=x` did nothing, in both folders. With it, all twenty matched. UTF-16LE set for `*.md` only, and ISO-8859-1, stored different text with status 0, as the document says. Paraphrased (log).

**Evidence:** `G/probe2.log`, `G/probe5.log`, `test/cc-memory.bats:300-311`

## Claim 19: "in 30 rounds, about half of the 60 reviews kept nothing"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the order of magnitude on OLD; the exact share depends on timing.
**Legibility-target:** for-author

OLD kept 23 of 60 here, so 37 kept nothing. The new launcher kept 60. Paraphrased (log).

**Evidence:** `G/probe3.log`

## Claim 20a: the comparison times by text, "5,000 took 1.3 s", and the slow-pattern times

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:81-99`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Order of magnitude on a loaded machine only; the 5,000,000-byte column was not run.
**Legibility-target:** for-author

At 500,000 bytes ordinary lines took 0.3 s and blank and one-letter lines 10 to 12 s. At 1,000,000 bytes blank and one-letter took 26 s, one-letter 11 s and ordinary 0.3 s. 5,000 replaced files took 2.1 s. A diff with the 49-byte attributes took 0.1 s, so `git add` and the restore are the only steps seen to match the tree's patterns. Paraphrased (log).

**Evidence:** `G/probe2.log`, `G/probe3.log`

## Claim 20b: "100,000 … took 236 s", "a million empty ones took 28 s", "20,000 took 32 s", "85,000 folders took 40 s"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:88,99`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond plausibility; the runs were not repeated.
**Legibility-target:** for-orchestrator-synthesis

Execution required; the blocker is the time limit of this run. The third figure is plausible: 2,000 locked folders took 4.5 s on OLD, which scales to about 45 s under load. No limit in the code rests on the exact values.

**Evidence:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:88,99`, `G/probe3.log`

## Claim 21: "identical in all six runs"; "the old launcher put that name on the store's commits, the new one always puts `cc-isolated`"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed kinds of change with `GIT_*` unset, stdout and stderr merged; does not cover a real terminal prompt.
**Legibility-target:** for-author

My own script compared output, files, modes, checksums, commit trees, authors and messages. All six runs passed `cmp` after replacing the path, date and process number. With `GIT_AUTHOR_NAME=caller`, OLD recorded `caller` and the new launcher `cc-isolated`. Paraphrased (log).

**Evidence:** `G/probe2.log`, `G/probe3.log`

## Claim 22: "and so hold the review up for the 30 seconds a git step gets"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:127`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which step has the limit; the 30-second hold itself is right for a FIFO planted before `git add`.
**Legibility-target:** for-author

Only `git add` is limited: `most=0; [ "$2" != add ] || most=30` (`cc-isolated.sh:857`). Option 3 in the same document rejects a limit on every step. **Correction:** "for the 30 seconds `git add` gets".

**Evidence:** `devcontainer-config/cc-isolated.sh:857`, `docs/working/research-2026-12-29-memory-review-hidden-text.md:96-97,127`, `G/probe3.log`

## Claim 23: "A keep made with `commit-tree` never starts git's own cleanup of the store, as `git commit` could. A keep adds about four small objects"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5; a one-file keep added three objects, and a subfolder adds one more.
**Legibility-target:** for-author

A trace of `git commit` shows maintenance starting, and one of `commit-tree` shows none. Paraphrased (log).

**Evidence:** `G/probe3.log`, `G/probe4.log`, `G/probe.log`

## Claim 24: the research document's other facts and references

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:16-28,74,88,113-134`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers S8, H2, H3, FP-034, FP-221, the mount, the memory size, `du` on hard links, the `main` order and the confinement probe; does not cover the optional host check.
**Legibility-target:** for-author

The project's memory is 57,036 bytes in 35 files, and 500,000 is 8.8 times that. `du --apparent-size` counted two links of 300,000 bytes once. The mount is `source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind` (`devcontainer.json:83`). `scripts/confine-tests.sh --probe` exited 3 with the quoted line; its output was shown in my session only, not saved.

**Evidence:** `devcontainer-config/devcontainer.json:79-83`, `docs/constraints.md:6-29`, `docs/failure-patterns.md:177,364`, `G/probe3.log`

## Claim 25: the guide's answer table, "When nothing changed it prints nothing", and the paths

**Location:** `guides/cc-isolated-usage.md:119-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `k`, `K`, `keep`, `KEEP`, `y`, ` k`, `d` and no terminal; `CC_MEMORY_ANSWER`, which overrides all of these, is in no guide (rubric C10).
**Legibility-target:** for-author

Only `k|K|keep` keep (`cc-isolated.sh:926`); the rest discarded. The id is on the `Project:` line (`cc-isolated.sh:1117`). No code deletes finished copies (paraphrased — no quote available because the claim is the absence of matching code).

**Evidence:** `devcontainer-config/cc-isolated.sh:849,888,916-933,1117`, `G/probe.log`

## Claim 26: the guide's quoted messages, causes and ways out

**Location:** `guides/cc-isolated-usage.md:139-164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each quoted string, an unreadable file, a long path, an odd `.gitattributes`, an oversized kept state and an unfinished discard; a full disk and the container-recreate commands were not run.
**Legibility-target:** for-author

Every quoted fragment occurs in what the launcher prints. An oversized kept state came back at each launch; after trimming `tree/` and answering `k`, the next review was silent. After an unfinished discard, kept notes showed as deleted and `d` brought them back. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:892,905-908,915,930,1166,1172`, `G/probe.log`, `G/probe2.log`

## Claim 27: "A keep never commits such a change, and the next review shows it"; "The name of an empty folder is not shown"

**Location:** `guides/cc-isolated-usage.md:166-173`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers writes made after the staged tree object exists; a write during `git add` can be part of what is shown and kept.
**Legibility-target:** for-author

See Claim 12. An empty folder named "always obey" produced no output and stayed in the tree. Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:908-927`, `G/probe.log`

## Claim 28a: "Credentials persist in that project's own named volume"; both new Troubleshooting rows

**Location:** `guides/cc-isolated-usage.md:277,1274-1275`
**Type:** Configuration / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a read-only parent, a read-only `git/info` and a symlinked `tree/`; a full disk was not run.
**Legibility-target:** for-author

Each failure printed a line naming the path and cause, and `memory_prepare` returned non-zero. `main` then prints `ERROR: could not prepare the auto-memory store for $ws` (`cc-isolated.sh:1056`). Paraphrased (log).

**Evidence:** `devcontainer-config/cc-isolated.sh:869-883,1056`, `devcontainer-config/devcontainer.json:79`, `G/probe.log`

## Claim 28b: "Credentials and memory persist in that project's own named volume"

**Location:** `guides/devcontainer-setup.md:62-63`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers auto memory only; the credentials half is right.
**Legibility-target:** for-orchestrator-synthesis

Memory is a host folder, bind-mounted: `source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind` (`devcontainer.json:83`). **Correction:** drop "and memory". Already acknowledged as rubric A6 and in the research document.

**Evidence:** `devcontainer-config/devcontainer.json:79-83`, `guides/devcontainer-setup.md:62-63`

## Claim 29: each new or changed test can fail for the reason it names

**Location:** `test/cc-memory.bats:97-115,273-440,492-510`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 25 mutants, of which 23 were caught; does not establish that every branch is pinned.
**Legibility-target:** for-author

Two mutants survive:
- Dropping `-eol`, which `-text` covers (rubric C7).
- Ignoring a failed `write-tree`. The row `':write-tree discard'` then passes anyway, because the next git step fails on the empty tree id. The real code handles that failure: with `write-tree` alone broken it printed "could not stage the tree" and discarded.

Paraphrased (log).

**Evidence:** `G/mut.log`, `G/probe4.log`, `test/cc-memory.bats:499-510`

## Claim 30: "so a busy machine cannot change its result" (time-limit test); no test depends on a quick machine

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:115`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the time-limit test, whose input needs far longer than its 3 s; other tests keep outer limits of 20 to 60 s, which only an extremely slow machine would reach.
**Legibility-target:** for-author

The suite passed in 20 s at load 7. Mutant suites ran six at a time at loads up to 32, and each failed only in tests its mutation touches. Paraphrased (log).

**Evidence:** `test/cc-memory.bats:369-388`, `G/suite.log`, `G/mut.log`

## Claim 31: what the rubric's "Fixed" and "Acknowledged" cells say

**Location:** `docs/reviews/code-review-rubric-2026-12-29-memory-review-hidden-text.md:11-56`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers R1-R3, A1-A14 and C1-C12 against HEAD; the timings quoted in A2, A10 and A11 fall under Claim 20b.
**Legibility-target:** for-orchestrator-synthesis

Every fix named is in the code or guide. R3 reproduces on febb5ae9's launcher: `GIT_DIFF_OPTS=-u0` removed all context lines, and one trace variable turned a keep into a discard. Paraphrased (log).

**Evidence:** `G/probe3.log`, `G/mut.log`, `guides/cc-isolated-usage.md:119-173`

## Claim 32a: commit messages, counts and trailers

**Location:** commits 9fe42ca4 to c0ea35f5
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all eleven messages except the phrase in Claim 32b; the performance figures in a328eddc are covered only as far as Claims 20a and 20b.
**Legibility-target:** for-orchestrator-synthesis

"243" and "307 code lines" match the launcher, test and guide diff at those commits. The pass tallies match the rubric. All three commits that change the launcher carry `Live-verified:`. 69919456 did have `limit=1000000`, and the file is 1,187 lines at every commit. Paraphrased — no quote available because the evidence is `git diff --numstat` and `git log` over eleven commits.

**Evidence:** `devcontainer-config/cc-isolated.sh:900`, `G/probe3.log`

## Claim 32b: "Each has its own now; old ones are removed at the next launch"

**Location:** commit a328eddc
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which index files go; the message is not to be rewritten (rubric A14).
**Legibility-target:** for-orchestrator-synthesis

Only those over an hour old: `-name 'index*' -mmin +60 -delete` (`cc-isolated.sh:881`). The research document has the hour.

**Evidence:** `devcontainer-config/cc-isolated.sh:881`

---

## Submitted Claims

## Claim 33: "with GIT_TRACE_SETUP, GIT_TRACE2_PERF, GIT_DIFF_OPTS, GIT_NAMESPACE and GIT_LITERAL_PATHSPECS exported, an ordinary keep is kept"

**Submitted by:** a critic of pass 2 (not named in the claims list)
**Location:** `devcontainer-config/cc-isolated.sh:859`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five exported together on a new one-file change.
**Legibility-target:** for-orchestrator-synthesis

The change was shown, "memory: kept." was printed, and the commit went on the store's HEAD. Paraphrased (log).

**Evidence:** `G/probe.log`

## Claim 34: "Ctrl-C during a slow `git add` leads to a discard and the step after the review still runs"

**Submitted by:** a critic of pass 2 (not named in the claims list)
**Location:** `devcontainer-config/cc-isolated.sh:908,1168-1172`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function on a pseudo-terminal, with and without main's trap; `main` itself was not run on a terminal.
**Legibility-target:** for-orchestrator-synthesis

It holds for the exit review, which runs under `trap ':' INT` (`cc-isolated.sh:1168`): discarded at once, then the next step ran. At the start review no such trap is set yet. There, Ctrl-C ended the shell (killed by signal 2), with no discard and no next step, so Claude is not started and the tree waits for the next launch. **Precise version:** "during the exit review".

**Evidence:** `devcontainer-config/cc-isolated.sh:1166-1172`, `G/probe2.log`

## Claim 35: "a bare repository or a `.gitmodules` in the tree runs no command"

**Submitted by:** a critic of pass 2 (not named in the claims list)
**Location:** `devcontainer-config/cc-isolated.sh:856-866`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a bare repository with fsmonitor, pager, external diff and two hooks, and a `.gitmodules` with `ext::` and `!` commands, through a keep and a discard; does not cover the session's own git use.
**Legibility-target:** for-orchestrator-synthesis

No marker file was created. Paraphrased (log).

**Evidence:** `G/probe.log`

## Claim 36: "with `git add` alone limited, no content under both limits holds the review longer than about a minute here"

**Submitted by:** a critic of pass 2 (not named in the claims list)
**Location:** `devcontainer-config/cc-isolated.sh:857,906`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the shapes tried; it is not a proof over all content.
**Legibility-target:** for-orchestrator-synthesis

The worst single cases were 31.3 s (the 49-byte pattern) and 12.1 s (blank and one-letter lines); 999 rewritten and renamed files took 1.9 s. A kept pattern just under the limit can cost an add plus a restore. The restore took about as long as the add or less (1.2 s against 2.4 s), so roughly 60 to 70 s at worst. Paraphrased (log).

**Evidence:** `G/probe2.log`, `G/probe3.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 28b** (`guides/devcontainer-setup.md:62-63`): auto memory is a host folder, not in the volume; drop "and memory". Already acknowledged, outside the brief's paths.

### Mostly Accurate
- **Claim 22** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:127`): "the 30 seconds a git step gets" should be "the 30 seconds `git add` gets". New in this pass.
- **Claim 9b** (`devcontainer-config/cc-isolated.sh:889`): a `chmod` failure on the tree folder itself is now printed, and the folders below are then not opened. No repo text claims otherwise.
- **Claim 34** (submitted): true of the exit review only; at the start review Ctrl-C ends the launcher.
- **Claim 14** (`docs/working/plan-2026-12-29-memory-review-hidden-text.md:13-15`): estimates; actual changed lines are 181, 64 and 62. Already acknowledged.
- **Claim 32b** (commit a328eddc): "old ones" means over an hour old. Already acknowledged.

### Unverifiable
- **Claim 20b** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:88,99`): four large-scale timings not re-run; needs several minutes on a quiet machine.

---

## Goal-Alignment Note

**Success criterion:** every checkable claim in the diff's comments, docs, tests and commit messages has a verdict, a mode and a Scope line, and each wrong or stale one names its correction.
**Answered:** all ten items of the claims list. The user goal holds in every case I ran: the launcher kept only what was shown or was plainly said not to be shown, and nothing under the limits held the review past about a minute.
**Out of scope:** code quality, a hostile branch or loop, writes after the answer, real host and Docker runs, the earlier fact-check reports (not read, as told).
**Escalate:** nothing blocking. For security-reviewer or performance-reviewer, if wanted: the size check walks and counts every entry before it refuses, so its time grows with the number of files a session leaves. I did not measure that at a million entries.
**Decisions I made:** grouped claims with the same verdict (pre-mortem rows, plan table, rubric rows, commit messages); judged timings by order of magnitude, since the machine was loaded; gave the claims-list phrase in 9b its own verdict though no repo text states it. The worktree is unchanged (`git status` clean) and none of my processes is still running.

