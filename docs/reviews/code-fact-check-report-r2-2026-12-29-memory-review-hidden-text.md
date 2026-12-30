Commit: c0ea35f5

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-memory-review-hidden-text (branch fix/memory-review-hidden-text)
**Scope:** `git diff main...HEAD`, full branch: launcher comments, docs, guide, tests, commit messages, and the claims in claims3.md
**Checked:** 2026-12-29 (the container clock read 2026-12-30 05:07–05:19 UTC)
**Total claims checked:** 33
**Summary:** 30 verified, 2 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`. No Incorrect verdict, so nothing to add there.

**Provenance for every `executed` claim.** All logs are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/g2/`, called `G2/` below. `W` is the worktree. Tools: git 2.39.5, bash 5.2.15, Bats 1.8.2. The machine was loaded (load average 8–23), so timings are orders of magnitude only.

| Log | Command (scripts sit beside the logs) | cwd | Exit | UTC |
|---|---|---|---|---|
| `suite.log` | `timeout 400 bats test/cc-memory.bats` | W | 0, 38 of 38 ok, 20 s | 05:07:35 |
| `mut.log`, `m/*.log` | `bash runm.sh G2 <mutant>`: the whole suite on 24 one-change copies of the launcher, plus main's launcher as `OLD` | G2/m/&lt;mutant&gt; | per line in the log | 05:08–05:15 |
| `p1.log` | `timeout 110 bash p1.sh G2 W` | fresh dir in G2 | 0 | 05:08 |
| `p2.log` | `timeout 170 bash p2.sh G2 W` (its three Ctrl-C/Enter probes failed on my own script's name; redone in p3) | fresh dir | 0 | 05:09–05:12 |
| `p3.log` | `timeout 110 bash p3.sh G2 W` | fresh dir | 0 | 05:12 |
| `p4.log`, `p5.log` | `timeout 60 bash p4.sh G2 W`, the same for p5 | fresh dirs | 0, 0 | 05:18 |
| `adv.log` | `xargs -P 4 … bash adv.sh G2 W {}` | fresh dirs | 0 | 05:19 |
| `slow.log`, `pat.log` | `bash slow.sh G2 W`, `bash pat.sh G2 W` | fresh dirs | ran to their last line; status not captured | 05:12–05:18 |
| `misc.log` | `scripts/confine-tests.sh --probe`; `scripts/hermeticity-lint --root .` | W | 3; 0 | 05:19 |

---

## Claim 1: "Every session's changes are shown to the human (of a tree it cannot vouch for, only the reason) and kept (committed as shown) or discarded (moved aside) before the next session loads them; with no terminal at launch they are discarded."

**Location:** `devcontainer-config/cc-isolated.sh:834-837`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers keep, discard and no terminal in both modes. Does not establish that every change is visible: an empty folder's name is silent, text past 200,000 bytes is counted but not printed, and a live process can write after the answer (all documented).
**Legibility-target:** for-author

The commit takes the shown object: `tree=$(mgit "$r" commit-tree -p HEAD -m … "$tree")` (`cc-isolated.sh:927`). Mutants that restage, or commit the index, fail test 26.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-934`, `G2/suite.log`, `G2/mut.log`, `G2/p1.log`

---

## Claim 2: "making git store other text than the file holds (ident, eol, an encoding): the store's info/attributes outranks it"

**Location:** `devcontainer-config/cc-isolated.sh:841-843`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 13 attribute lines, one of them a macro and one `crlf=input`, each in the top folder and a subfolder, on git 2.39.5. Does not establish that a later git adds no further attribute that changes staged text.
**Legibility-target:** for-author

With `echo '* -ident -text -eol -working-tree-encoding -filter'` (`cc-isolated.sh:880`), all 26 cases staged the disk's bytes. Without the file, the text and ident lines changed them.

**Evidence:** `devcontainer-config/cc-isolated.sh:880`, `G2/p2.log` ("attributes table")

---

## Claim 3: "a symlink …, an embedded .git …, a FIFO, device or unlistable folder, a path git cannot open, more than git compares in seconds, or a .gitattributes too slow to match: discarded, never kept"

**Location:** `devcontainer-config/cc-isolated.sh:845-847`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a symlink, FIFO, `.gIt`, mode-0 folder and file, 25-folder path, oversize tree and the 49-byte pattern, each answered `k`. Does not cover a real device node (static only), or a shape planted between the check and `git add`.
**Legibility-target:** for-author

Every one ended in "memory: changes discarded". At the size limit the slowest review took 6–12 s here, which fits "seconds".

**Evidence:** `devcontainer-config/cc-isolated.sh:904-908`, `G2/p1.log` ("shapes"), `G2/suite.log` tests 15–17, 22, 27–29, `G2/slow.log`, `G2/adv.log`

---

## Claim 4: "without the caller's GIT_ variables, which could run code or change what is shown"

**Location:** `devcontainer-config/cc-isolated.sh:852-853`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exported `GIT_` names with spaces, newlines and globs in the value, and none exported, under `set -euo pipefail`. Does not establish anything about variables outside `GIT_` and `PAGER`, or bash versions other than 5.2.
**Legibility-target:** for-author

A stub `git` that printed its environment saw only the seven `GIT_` variables `mgit` sets, with `mgit`'s own values. With none exported `compgen` returns 1, but `env -u PAGER $(compgen -P -u -e GIT_) \` (`cc-isolated.sh:859`; the command continues to `:865`, read) still ran with status 0.

**Evidence:** `devcontainer-config/cc-isolated.sh:856-866`, `G2/p1.log` (sections "2: GIT_ vars", "none exported"), `G2/mut.log` (`keepgit` fails test 31)

---

## Claim 5: "git add gets 30 seconds: one short line in a .gitattributes can keep it busy for hours" / "0: no limit, so a paused terminal cannot end a diff"

**Location:** `devcontainer-config/cc-isolated.sh:853-857`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the real 30 s limit, status pass-through (7, and 143 on a signal), and a terminal nobody read for 36 s. "Hours" is worked out from the growth, not observed.
**Legibility-target:** for-author

The real launcher ended the 49-byte case after 31.3 s with a discard. Five to eight repeats took 0.4, 4.3, 32 and 145 s, so ten or eleven repeats mean hours. The 36 s pause did not end the diff, and `k` then kept.

**Evidence:** `devcontainer-config/cc-isolated.sh:857-862`, `G2/pat.log`, `G2/p1.log` ("timeout 0"), `G2/p2.log` ("pty paused"), `G2/mut.log` (`nolimit`, `alllimit` fail test 29)

---

## Claim 6: "It runs from ROOT/git, since `git diff` reads .gitattributes below its current folder. Its index is this launcher's own: a second one cannot reset it midway."

**Location:** `devcontainer-config/cc-isolated.sh:854-855`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a FIFO `.gitattributes` in the caller's folder and two launchers at once. Does not cover two launchers with the same process number in separate PID namespaces.
**Legibility-target:** for-author

A copy without `-C "$r/git"` hung (status 124) from a folder holding that FIFO; the real one ended with 0. In 30 rounds of two reviews at once, main's launcher kept 30 of 60 and this one 60 of 60.

**Evidence:** `devcontainer-config/cc-isolated.sh:861-862`, `G2/p3.log` ("cwd attr"), `G2/p2.log` ("concurrency"), `G2/mut.log` (`sharedindex` fails tests 8 and 33)

---

## Claim 7: "make or refresh ROOT/git and ROOT/tree, and export CC_MEMORY_DIR" / "mostly from ended launchers; a review or discard makes its own again"

**Location:** `devcontainer-config/cc-isolated.sh:868`, `:881`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers index files 59 and 62 minutes old, and the re-creation of a missing index by a review or discard. Does not cover removal in the short time between one review's `read-tree` and its `write-tree`.
**Legibility-target:** for-author

The 62-minute files went and the 59-minute one stayed. Both users of an index start with `mgit "$r" read-tree HEAD` (`cc-isolated.sh:890`, `:907`), and a keep needs none.

**Evidence:** `devcontainer-config/cc-isolated.sh:869-883`, `G2/p1.log` ("idx age"), `G2/mut.log` (`nodelete` fails test 33)

---

## Claim 8: the locked-folder line: "moving a folder needs write access to it", with "errors ignored as before" (claims3.md item 3)

**Location:** `devcontainer-config/cc-isolated.sh:889`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tree at mode 000 and locked folders below it (both discarded, tree left at 700), and a `chmod` that fails. The code comment itself is right; only "as before" is imprecise, and no text in the branch says it.
**Legibility-target:** for-orchestrator-synthesis

Correction: a failure is still not fatal, but two things differ from main. In `chmod u+rwx "$r/tree" && find … 2>/dev/null || :` the redirect covers only `find`, so a failed `chmod` on the tree now prints its error. `find` is then skipped, so locked folders below are not opened. With a failing `chmod` stub, the new launcher printed "chmod: denied" and the old did not; both ended in "the discard did not finish".

**Evidence:** `devcontainer-config/cc-isolated.sh:887-894`, `G2/p3.log` ("chmod failing on tree"), `G2/p1.log` ("3 locked")

---

## Claim 9: "the tree is over $limit bytes or $most files and folders, too big to review, or its size could not be read." / "git reads files whole, sparse ones too"

**Location:** `devcontainer-config/cc-isolated.sh:906`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers apparent size, hard links, files and folders counted together, both limits exactly, newlines in 4,999 names, a failed `find` and a failed `awk`. Does not cover a file that grows after the check.
**Legibility-target:** for-author

The count uses `-type d -printf '0\n' -o -printf '%s\n'`, which prints no names, so a newline in a name counts once. 4,999 such files plus their folder were reviewed; one more was refused.

**Evidence:** `devcontainer-config/cc-isolated.sh:906`, `G2/p2.log` ("newline names", "awk floats"), `G2/p1.log` ("find fails"), `G2/mut.log` (`nomost`, `nofolders`, `blocks`, `du`, `gelimit`, `gemost` fail test 27; `awkok` fails test 34)

---

## Claim 10: "git only warns about a path too long to open"; "a failed step must return"; "cat: an unread pipe ends in 141"

**Location:** `devcontainer-config/cc-isolated.sh:898`, `:908`, `:913`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each git step failing after the session, and the long path. The "ends in 141" part rests on existing test 20 and on reading. Does not establish which guard catches a failed `write-tree` (see claim 27).
**Legibility-target:** for-author

A copy without `[ -z "$odd" ]` lets the long-path file through and fails test 28. Every broken step in test 37 ends in "the review did not finish", with the scan run.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-934`, `test/cc-memory.bats:499-509`, `G2/mut.log` (`nowarn`, `updref`)

---

## Claim 11: the pre-mortem's "Covered?" column

**Location:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:9-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row marked Yes, and the 7 s and half-hour figures as orders of magnitude. The FIFO-between-checks row is static, and a sum past 2^63 was tested on `awk` alone, not with real files.
**Legibility-target:** for-author

A macro in the tree is outranked. A second launcher that keeps in between leaves its file as a change at the next review ("+second"). `awk` refused a sum of three times 2^63. The slowest text at the limit took 6–12 s on this loaded machine, against "about 7 s".

**Evidence:** `docs/reviews/pre-mortem-2026-12-29-memory-review-hidden-text.md:9-32`, `G2/p2.log`, `G2/p5.log` ("keep in between"), `G2/slow.log`, `G2/adv.log`

---

## Claim 12: the rubric's "Fixed in …" cells

**Location:** `docs/reviews/code-review-rubric-2026-12-29-memory-review-hidden-text.md:1-99`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixes in R1–R3, A1–A3, A5, A7–A13, C1–C5, C8 and C9, checked at HEAD. Does not check the old critic reports they cite, or "120 of 1205 rows".
**Legibility-target:** for-orchestrator-synthesis

Each named code fix is present, and removing it fails its test. C7 is right: dropping `-eol` fails no test. C10 is right: `rg -l CC_MEMORY_ANSWER guides` finds nothing (paraphrased — no quote available because the claim is an absence).

**Evidence:** `G2/mut.log`, `devcontainer-config/cc-isolated.sh:856-934`, `guides/cc-isolated-usage.md:119-173`

---

## Claim 13: the plan's test table

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:23-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 14 rows against the tests and the suite run. Does not re-judge the line estimates in the steps (rubric A14, acknowledged).
**Legibility-target:** for-author

Each row has a test with the numbers stated: eight attribute lines, 300 folders with at most three `chmod` calls, a 3 s limit in the test, about 1.8 MB.

**Evidence:** `test/cc-memory.bats:273-509`, `G2/suite.log`

---

## Claim 14: "The attributes file stays in each store and does no harm: the old launcher then also stages the bytes on disk."

**Location:** `docs/working/plan-2026-12-29-memory-review-hidden-text.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's launcher on a store with the new file and `* ident` in the tree. Does not cover the host steps (`install.sh`, bless).
**Legibility-target:** for-author

The old launcher showed and committed `x $Id: hid $` in full.

**Evidence:** `G2/p2.log` ("old launcher + new store file")

---

## Claim 15: "The new tests fail there, and so do two changed ones … All pass after the fix."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:10-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the HEAD tests on the launcher of 31dce173, which is the same as main's. The sparse-file hold was confirmed with a 20 s limit, not 60 s.
**Legibility-target:** for-author

Failures there: 8, 23–34, 36 and 37. That is the 13 new tests plus exactly the two changed ones named. At HEAD, 38 of 38 pass.

**Evidence:** `G2/mut.log` (`OLD`), `G2/suite.log`, `G2/p3.log` ("old launcher, 1T sparse": status 124)

---

## Claim 16: "Without the file, the first seven change what is staged, both encoding lines make `git add` fail as probed (…), and `filter=x` does nothing" / "all twenty staged exactly the bytes on disk"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:33-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten lines in both folders, with and without the file, and `*.md working-tree-encoding=UTF-16LE`. The test file has CRLF ends and an `$Id$`; other contents were not tried.
**Legibility-target:** for-author

Reproduced row for row. The `*.md`-only encoding was staged with status 0 and stored other bytes, as the text says.

**Evidence:** `G2/p2.log` ("attributes table"), `G2/p5.log` ("encodings without file")

---

## Claim 17: what the first pass found: "about half of the 60 reviews kept nothing"; "A file 25 folders deep with 200-letter names is not staged; git only warns"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:63-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both faults on main's launcher and their absence now. The exact share depends on timing.
**Legibility-target:** for-author

Main's launcher: 30 of 60 kept, 25 discarded, 2 silent. This branch: 60 of 60 kept.

**Evidence:** `G2/p2.log` ("concurrency"), `G2/mut.log` (`nowarn`)

---

## Claim 18: the limit table and "100,000 kept empty files replaced by others took 236 s, 5,000 took 1.3 s"; "57,036 bytes in 35 files … nearly nine times"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:82-88`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers orders of magnitude at 500,000 and 1,000,000 bytes and both file counts. Does not cover the 5,000,000-byte column (claim 19) or prove that no slower text exists.
**Legibility-target:** for-author

Here: ordinary lines 0.3–0.4 s; blank and one-letter lines 8–12 s at 500,000 bytes and 29 s at 1,000,000; letters 14 s; 5,000 files 1.4 s; 100,000 files not done at my 200 s limit. `/claude-memory` holds 57,036 bytes in 35 files, and 500,000 / 57,036 is 8.8.

**Evidence:** `G2/slow.log`, `G2/adv.log`

---

## Claim 19: "lines of one letter … 85 s" at 5,000,000 bytes; "a million empty ones took 28 s"; "5,000 small files in 85,000 folders took 40 s"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:86`, `:99`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only these three figures, which I did not run; does not cast doubt on the limits, which rest on claim 18. Blocker: the 20-minute budget and the load on a shared machine.
**Legibility-target:** for-orchestrator-synthesis

To verify, run each once on a copy with the limits raised. The nearby figure, 20,000 locked folders in 32 s, fits what I saw: 2,000 took 9.7 s on main's launcher under load and 0.4 s now.

**Evidence:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:86`, `:99`, `G2/p3.log` ("2000 locked")

---

## Claim 20: "six times took 1.5 s, seven 15 s, eight more than 60 s; the half hour is worked out from that" / `git add` "is the only step seen to match the tree's patterns, except the restore of a kept tree"

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:90-99`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers per-step times of a keep and a discard with six repeats, and the growth to eight. The half hour itself was not observed. "The largest honest tree took about 1 s" was 2.7 s here under load.
**Legibility-target:** for-author

With six repeats, `add` took 2.5–3.8 s and `checkout-index` 1.2 s; every other step took at most 0.05 s. "found no switch for it in git 2.39" fits: the binary names only `GIT_ATTR_NOSYSTEM`.

**Evidence:** `G2/p4.log`, `G2/pat.log`, `G2/p3.log` ("honest largest add")

---

## Claim 21: "Output, resulting files, commit trees, authors and messages were identical in all six runs, after replacing the date and the process number."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both modes with keep, discard and no answer, on the kinds of change listed, with all `GIT_` variables unset. Does not cover a caller that exports `GIT_AUTHOR_NAME`; there the new launcher records `cc-isolated`, as the text says.
**Legibility-target:** for-author

My own comparison script gave six identical results with `cmp`.

**Evidence:** `G2/p2.log` ("old vs new compare"), `G2/p1.log` ("trace set": author `cc-isolated`)

---

## Claim 22: the research doc's other facts: the order of calls in `main`, the mount, "about four small objects", the confine probe, the quoted host-check lines

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:18-29`, `:117`, `:130-134`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these facts at HEAD and the 1,187 lines. Does not cover the host check itself, which needs a host with docker, or `git commit` starting a cleanup, which is git's documented behaviour and not run.
**Legibility-target:** for-author

A keep with one file in a subfolder added 4 objects (2 to 6). The mount is `source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind` (`devcontainer-config/devcontainer.json:83`). The probe exits 3 with the quoted line.

**Evidence:** `devcontainer-config/cc-isolated.sh:1055`, `:1166-1175`, `devcontainer-config/devcontainer.json:83`, `G2/p5.log`, `G2/misc.log`

---

## Claim 23: "It can also grow a file, or plant a FIFO, between the checks and `git add`, a window of milliseconds, and so hold the review up for the 30 seconds a git step gets."

**Location:** `docs/working/research-2026-12-29-memory-review-hidden-text.md:127`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which step has the limit. Does not re-test the race itself.
**Legibility-target:** for-author

Correction: "the 30 seconds `git add` gets". Only `add` is limited: `local r=$1 most=0; [ "$2" != add ] || most=30; shift` (`cc-isolated.sh:857`). The words "a git step" describe the first draft, which the same document turns down at line 96. The 30 s conclusion holds, since `git add` is the step that reads there.

**Evidence:** `devcontainer-config/cc-isolated.sh:857`, `G2/mut.log` (`alllimit` fails test 29)

---

## Claim 24: the guide's answer table and the store's layout

**Location:** `guides/cc-isolated-usage.md:119-137`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `k`, `K`, `keep`, `y`, `yes`, "k " and Enter (at a real pseudo-terminal), no terminal in both modes, and silence when nothing changed. Does not mention the `CC_MEMORY_ANSWER` override (rubric C10).
**Legibility-target:** for-author

The id is on the `Project:` line: `echo "Project: $ws  (id $pid, …` (`cc-isolated.sh:1117`; the line continues, read). The review runs after the probe and mod check, and again before the exit scan.

**Evidence:** `devcontainer-config/cc-isolated.sh:848-850`, `:916-933`, `:1117`, `G2/p1.log`, `G2/p3.log` ("pty Enter / k"), `G2/p5.log` ("quiet")

---

## Claim 25: the guide's "When the review is cut or refused" list

**Location:** `guides/cc-isolated-usage.md:139-164`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every quoted message and way out, and the causes listed except a full disk during `git add` or the commit, which was read, not run.
**Legibility-target:** for-author

All quoted strings match what the launcher prints. A kept state over the limit came back at each review, and deleting the file and answering `k` ended that. After a discard that failed halfway, the next review showed the kept note as deleted and `d` brought it back.

**Evidence:** `devcontainer-config/cc-isolated.sh:892`, `:905-915`, `:930`, `:1166`, `:1172`, `G2/p2.log` ("kept state over limit"), `G2/p5.log` ("failed discard"), `G2/p1.log`

---

## Claim 26: "What it cannot promise", the two Troubleshooting rows, and "Credentials persist in that project's own named volume"

**Location:** `guides/cc-isolated-usage.md:166-173`, `:277`, `:1274-1275`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a late write, an empty folder's name, and a store that cannot be prepared: full disk, no permission, a symlink, and `tree` being a file. Does not cover a missing `git` or `timeout` on the host.
**Legibility-target:** for-author

Each failed prepare printed its cause on the line above, for example "echo: write error: No space left on device". An empty folder gave no output. `guides/devcontainer-setup.md:62-63` still has the old memory claim (rubric A6, acknowledged).

**Evidence:** `devcontainer-config/cc-isolated.sh:869-883`, `devcontainer-config/devcontainer.json:79`, `G2/p5.log`, `G2/p2.log` ("prepare failures"), `G2/p1.log` ("empty folder")

---

## Claim 27: each new or changed test can fail for the reason it names

**Location:** `test/cc-memory.bats:273-509`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 22 mutants caught, each by the test named for it. Two were not caught: dropping `-eol` (rubric C7), and ignoring a failed `write-tree`.
**Legibility-target:** for-author

The row `':write-tree discard'` in test 37 also passes when the launcher ignores that failure, because the empty tree name makes the next `diff` fail and the review still ends in "did not finish". So the row shows the safe outcome, not that line 908 catches it.

**Evidence:** `test/cc-memory.bats:499-509`, `G2/mut.log`, `G2/m/wt.log`

---

## Claim 28: no new test depends on a quick machine

**Location:** `test/cc-memory.bats:335-394`; also `docs/working/research-2026-12-29-memory-review-hidden-text.md`, FP-221 bullet
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers runs of the suite with five copies at once and load above 20. Outer limits of 60 s remain, and the real 30 s limit applies to `git add` in ordinary tests, so a machine about ten times slower could still fail.
**Legibility-target:** for-author

The time-limit test uses an input that needs about half an hour, so only the limit can end it. The uncaught mutants `eol` and `wt` passed the whole suite under that load.

**Evidence:** `test/cc-memory.bats:369-388`, `G2/mut.log`, `G2/suite.log`

---

## Claim 29: commit messages and trailers

**Location:** commits 9fe42ca4 to c0ea35f5
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour named, "The file keeps its 1,187 lines", the red and amber counts, and both size trailers. The 1,000,000 bytes in 69919456 and 9fe42ca4 was replaced later by a328eddc. "Old ones" in a328eddc means over an hour old (rubric A14).
**Legibility-target:** for-orchestrator-synthesis

The launcher has 1,187 lines at each code commit. The sizes are right when the guide is counted: 26+26+129+4+56+2 = 243 and 32+32+177+4+60+2 = 307. "Live-verified: no" with its reason is on all three launcher commits.

**Evidence:** paraphrased — no quote available because the source is `git log` and `git diff --numstat` output, not a file; behaviour: `G2/mut.log`, `G2/p2.log`

---

## Submitted Claims

## Claim 30: "with GIT_TRACE_SETUP, GIT_TRACE2_PERF, GIT_DIFF_OPTS, GIT_NAMESPACE and GIT_LITERAL_PATHSPECS exported, an ordinary keep is kept"

**Submitted by:** a critic of pass 2 (10a)
**Location:** `devcontainer-config/cc-isolated.sh:859`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five plus `GIT_TRACE` together. Does not cover variables outside `GIT_`.
**Legibility-target:** for-orchestrator-synthesis

The change was shown and "memory: kept."; the commit went to `refs/heads/master`, not to a namespace.

**Evidence:** `G2/p1.log` ("trace set")

---

## Claim 31: "Ctrl-C during a slow `git add` leads to a discard and the step after the review still runs"

**Submitted by:** a critic of pass 2 (10b)
**Location:** `devcontainer-config/cc-isolated.sh:862`, `:908`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit review at a pseudo-terminal with an INT trap like `main`'s `trap ':' INT`. Does not cover the review before a session, where no trap is set yet and Ctrl-C would end the launcher.
**Legibility-target:** for-orchestrator-synthesis

Ctrl-C at 3 s gave "could not stage the tree; discarding it.", then the discard, then the next step, 3.1 s in all, with no lock left.

**Evidence:** `G2/p3.log` ("pty ctrl-c in slow add")

---

## Claim 32: "a bare repository or a `.gitmodules` in the tree runs no command"

**Submitted by:** a critic of pass 2 (10c)
**Location:** `devcontainer-config/cc-isolated.sh:856-866`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a bare repository in a subfolder and spread over the tree's top, with an executable `post-index-change` hook and `core.fsmonitor`, and a `.gitmodules` with `ext::` and `update=!`. Covers only the launcher's own git commands, not git run by hand in `tree/`.
**Legibility-target:** for-orchestrator-synthesis

A keep and a discard both finished, and the marker file each command would have made did not appear.

**Evidence:** `G2/p1.log` ("bare repo + gitmodules + hooks")

---

## Claim 33: "with `git add` alone limited, no content under both limits holds the review longer than about a minute here"

**Submitted by:** a critic of pass 2 (10d)
**Location:** `devcontainer-config/cc-isolated.sh:857`, `:906-913`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers 13 contents at the size limit, 1,000 replaced files, 5,000 replaced files and the 49-byte pattern. "No content" was sampled, not proved: the diffs and the restore have no time limit.
**Legibility-target:** for-orchestrator-synthesis

The longest was 31.3 s (the pattern); the slowest text took 12 s. By adding up: at most 30 s of `add`, about 12 s of diffs, and a restore that took a third to a half of the `add` time on the same pattern, which comes to about a minute.

**Evidence:** `G2/pat.log`, `G2/slow.log`, `G2/adv.log`, `G2/p4.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 8** (`devcontainer-config/cc-isolated.sh:889`): "errors ignored as before" is not exact. A failed `chmod` on the tree now prints its error and skips opening the folders below. No text in the branch makes the claim.
- **Claim 23** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:127`): "the 30 seconds a git step gets" should read "the 30 seconds `git add` gets".

### Unverifiable
- **Claim 19** (`docs/working/research-2026-12-29-memory-review-hidden-text.md:86`, `:99`): three timings (5,000,000 bytes, a million folders, 85,000 folders) were not re-run; each needs one run on a copy with the limits raised.

## Goal-Alignment Note

- **Success criterion restated:** every checkable claim has a verdict, a verification mode and a Scope line, and every wrong or stale one names its correction.
- **Answered:** all ten items of claims3.md, the four submitted claims included. No comment, doc or guide text contradicts the code.
- **Out of scope:** code quality; the pass 1 and 2 critic reports; anything that needs the host or docker.
- **Escalate:** nothing blocking. Optional, for whoever picks up test quality: the `write-tree` row in test 37 cannot tell a caught failure from an ignored one (claim 27). The outcome is safe either way.
- **Decisions I made:** I grouped claims with the same verdict and evidence. I gave claim 33 Verified at medium confidence, on samples plus an upper estimate. I did not open the other replicates' folders or any code-fact-check report. The worktree is unchanged and no process of mine is still running. My temp folders remain in the scratch folder: the clean-up command was refused by the safety check, and I did not retry it.

