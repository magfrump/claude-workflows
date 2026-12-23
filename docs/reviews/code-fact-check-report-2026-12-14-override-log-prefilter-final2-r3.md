Commit: 1ed1641f
# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-14-override-log-prefilter`)
**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...1ed1641f`, full branch `feat/override-log-prefilter`, excluding the review reports under `docs/reviews/` (the rubric `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md` is in scope), plus the messages of the branch's seven commits
**Replication:** k=3 replicate (final pass)
**Checked:** 2026-12-14
**Total claims checked:** 64
**Summary:** 52 verified, 7 mostly accurate, 2 stale, 2 incorrect, 1 unverifiable

Execution provenance (applies to every `executed` claim below). All runs used git 2.39.5 and Python 3.11.2, between 2026-12-15T00:57Z and 01:06Z UTC (2026-12-14 local). Scratch directory: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-override-log-prefilter/fcg3/`, abbreviated `$S` below. Commands ran in the worktree root unless a claim says otherwise. Captured outputs:
- `$S/bats-head.txt`: `bats test/scripts/override-log-prefilter.bats` at HEAD, cwd worktree, exit 0, 6/6 ok.
- `$S/bats-notext.txt`, `$S/bats-nohunk.txt`, `$S/bats-oldrow.txt`: the same suite in a copied tree (`$S/<mutant>/`), with the HEAD script mutated to drop `"--text"`, to drop `not in_hunk and`, or to restore `elif ROW_RE.match(line):`. Each exited 1.
- `$S/r3-<tests>-<script>.txt`: the bats file from one commit run against the script from another (`5789b3ff`/`437f11fe`, `437f11fe`/`7f10210e`, plus the self-pairs).
- `$S/meas-*.txt`: real-merge runs of `python3 scripts/override-log-prefilter.py --range <m>^1...<m>^2 --branch <branch>`, all exit 0.
- `$S/cmp-<merge>-<commit>.txt`: the same three merges run by each commit's script.
- `$S/probe-cfg.sh` and `$S/probe-cfg.txt`: a throwaway repo, 18 `GIT_CONFIG_COUNT` variants, all exit 0.
- `$S/probe-move.sh` and `$S/probe-move.txt`: a `scripts/` directory move timed on the HEAD and 5789b3ff scripts.
- `$S/equiv.py`: the old and new ident matchers compared on the real log.
- `$S/stats.py`: counts over the real log.
- `$S/revlist.txt`: `rev-list` with and without `--right-only`.
- `$S/help.txt`: `--help`, exit 0.
- `$S/above.out`: a dated row placed above `## Entries`, exit 0.
- `$S/bats-contracts.txt`: `bats test/skills/code-review-format.bats test/skills/code-review-assurance-contract.bats test/skills/code-review-format-contract.bats`, exit 0, 60 ok.

I read the hallucination pattern log (`docs/reviews/hallucination-patterns.md`, 8 patterns). No claim here asserts a symbol that does not exist. Claims 17 and 30b resemble the logged "a count claimed in prose that the source does not hold" family (for example "mode1-equiv 33 claimed... holds 25"), but they are drifted numbers, not fabrications. I add no new entry.

---

## Claim 1: "Status: 🔴 DOES NOT PASS at 3a725bde — 2 red items (R4, R5); fixed in the pass-3 fix commit"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:6`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this: 1ed1641f fixes R4 and R5, and each fix is load-bearing for the golden test. Does not establish that no other exit-0 loss remains (see Claim 35's residue).
**Legibility-target:** for-orchestrator-synthesis

1ed1641f adds `"--text"` to the content diff (`scripts/override-log-prefilter.py:195`) and gates header parsing on `if not in_hunk and line.startswith(("--- ", "+++ ")):` (`scripts/override-log-prefilter.py:84`). Removing either one makes the golden test fail with `8 of 12` dropping to `7 of 12 rows` (`$S/bats-notext.txt`, `$S/bats-nohunk.txt`).

**Evidence:** `scripts/override-log-prefilter.py:84`, `scripts/override-log-prefilter.py:195`, `$S/bats-notext.txt`, `$S/bats-nohunk.txt`

---

## Claim 2: "printing those rows is filed as an open question (research doc, last section)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:18`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the location of the open question in the research doc. Does not establish the question's content (Claims 30a and 30b).
**Legibility-target:** for-author

The open question is `## Open question: rows that name only their branch` (`docs/working/research-2026-12-14-override-log-prefilter.md:101`). It is followed by `## Files read` (`docs/working/research-2026-12-14-override-log-prefilter.md:111`). It is therefore the last content section, not the last section. Precise version: "(research doc, Open question section)".

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:101`, `docs/working/research-2026-12-14-override-log-prefilter.md:111`

---

## Claim 3: R2 status: "new bats case 'binary files and both sides of a rename count as changed paths' fails on 7f10210e and passes after"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 437f11fe bats file run against the 7f10210e script (test 4 fails) and against its own script (all pass). Does not establish mode-only changes, which no test exercises.
**Legibility-target:** for-orchestrator-synthesis

The tests@437f11fe/script@7f10210e run gives `not ok 4 binary files and both sides of a rename count as changed paths`. The tests@437f11fe/script@437f11fe run is 6/6 ok (`$S/r3-437f11fe-7f10210e.txt`, `$S/r3-437f11fe-437f11fe.txt`).

**Evidence:** `test/scripts/override-log-prefilter.bats:119-127`, `$S/r3-437f11fe-7f10210e.txt`, `$S/r3-437f11fe-437f11fe.txt`

---

## Claim 4: R3 status: "Fixed in 5789b3ff: content diff passes `--src-prefix=a/ --dst-prefix=b/ --no-textconv`; the golden test runs under `diff.noprefix=true` (fails on 437f11fe)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:20`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 5789b3ff golden test against the 437f11fe script (fails) and against its own script (passes). Does not separate which of tests 1, 5 and 6 failed because of noprefix and which because of the other 5789b3ff additions. Test 1 is the noprefix one.
**Legibility-target:** for-orchestrator-synthesis

The tests@5789b3ff/script@437f11fe run gives `not ok 1 golden: ...`, and its own pair is 6/6 ok. At HEAD the flags are still present: `"--no-textconv", "--text", "-M",` / `"--src-prefix=a/", "--dst-prefix=b/"` (`scripts/override-log-prefilter.py:195-196`). The noprefix probe in `$S/probe-cfg.txt` gives the same rows as the baseline.

**Evidence:** `scripts/override-log-prefilter.py:195-196`, `$S/r3-5789b3ff-437f11fe.txt`, `$S/r3-5789b3ff-5789b3ff.txt`, `$S/probe-cfg.txt`

---

## Claim 5: R4 status: "the content diff passes `--text`; the golden test runs with `*.sh -diff` in `.git/info/attributes` and fails without `--text`"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `-diff` attribute and `diff.<driver>.binary=true` (probe `binary`). Does not establish behavior for a `diff.<driver>.xfuncname`, which narrows `ident` (rubric C12, Won't-Fix).
**Legibility-target:** for-orchestrator-synthesis

The golden test writes `printf '*.sh -diff\n' > .git/info/attributes` (`test/scripts/override-log-prefilter.bats:74`). The `--text`-less mutant fails it (`$S/bats-notext.txt`). In the config probe, `diff.drv.binary true` with `*.sh diff=drv` gives the baseline rows (`$S/probe-cfg.txt`).

**Evidence:** `test/scripts/override-log-prefilter.bats:73-76`, `$S/bats-notext.txt`, `$S/probe-cfg.txt`

---

## Claim 6: R5 status: "headers are read only before a file's first hunk; the golden fixture's research line starts `++ ` and fails without the fix"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--- `/`+++ ` lookalikes inside a hunk. Does not establish handling of non-`diff --git` diff formats, which this script never requests.
**Legibility-target:** for-orchestrator-synthesis

`in_hunk` is reset on `diff --git ` (`scripts/override-log-prefilter.py:81-82`) and set on a hunk header (`text, in_hunk = m.group(1), True`, `scripts/override-log-prefilter.py:92`). The fixture line is `printf '++ The design reads ...'` (`test/scripts/override-log-prefilter.bats:34`). The mutant without `not in_hunk` fails tests 1 and 2 (`$S/bats-nohunk.txt`).

**Evidence:** `scripts/override-log-prefilter.py:74-102`, `test/scripts/override-log-prefilter.bats:33-34`, `$S/bats-nohunk.txt`

---

## Claim 7: A6: "5789b3ff refuses it (exit 2) with a bats case"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:35`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 5789b3ff refusal case failing on the 437f11fe script. Does not establish rows above the `## Entries` heading (Claim 35).
**Legibility-target:** for-orchestrator-synthesis

The tests@5789b3ff/script@437f11fe run gives `not ok 6 refuses: ...misplaced-row...` (`$S/r3-5789b3ff-437f11fe.txt`).

**Evidence:** `$S/r3-5789b3ff-437f11fe.txt`

---

## Claim 8: A7: "5789b3ff calls `~/.claude/scripts/override-log-prefilter.py` (the root-owned image copy). Until an image ships it, the missing file exits non-zero"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:36`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this host: the link target, its ownership and the missing-file exit. Does not establish other hosts' install layout.
**Legibility-target:** for-orchestrator-synthesis

`ls -la ~/.claude/scripts` prints `/home/node/.claude/scripts -> /opt/claude-workflows/scripts`, and that directory is `dr-xr-xr-x 1 root root`. Running `python3 /home/node/.claude/scripts/override-log-prefilter.py --range main...HEAD` (cwd `$S`) printed `can't open file ... No such file or directory` and exited 2 (paraphrased — no quote available because this is terminal output from an ad-hoc command, not repo text; the exact lines are reproduced here).

**Evidence:** `skills/code-review/SKILL.md:173`, terminal run of 2026-12-15T00:59Z (command above, exit 2)

---

## Claim 9: A10: "One `[\w-]+` token set per row, the same match; a `scripts/` directory move now finishes in seconds."

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:39`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one real `scripts/` move (76 changed paths) on today's log, and match equality over 1,052 rows × 855 idents. Does not establish the 45 s / 8,000-ident timings recorded in the finding cell (C16, uncommitted inputs).
**Legibility-target:** for-orchestrator-synthesis

On a shared clone with `git mv scripts scripts-moved`, the HEAD script finished in 0.3 s and the 5789b3ff script in 69.8 s (77.1 s on a first run) (`$S/probe-move.txt`). The old matcher `re.search(r"(?<![\w-])" + re.escape(i) + r"(?![\w-])", row)` and the new `idents & set(re.findall(r"[\w-]+", row))` (`scripts/override-log-prefilter.py:160`) disagree on 0 rows (`$S/equiv.py`: `disagreements 0`). The 855 idents came from 150 commits of history plus adversarial `foo-`, `x-y_z`.

**Evidence:** `scripts/override-log-prefilter.py:160`, `$S/probe-move.txt`, `$S/equiv.py`

---

## Claim 10: A12: "405 not 408 PR-ref-only rows (158 KB), 259 not 202 `path` rows ... a range without `..` is now refused with a bats case"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:41`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts on today's log and the c62c12bc run with its own log, plus the one-revision refusal. Does not re-verify the other doc rewordings this row lists (each is checked in its own claim).
**Legibility-target:** for-orchestrator-synthesis

`$S/stats.py` gives `prref-only 405 bytes 157830`. With the log at `c62c12bc^2`, 259 rows carry a `path` tag (260 with today's log). `refuses "is not A..B or A...B" --range HEAD~1` (`test/scripts/override-log-prefilter.bats:145`) fails on the 437f11fe script (`$S/r3-5789b3ff-437f11fe.txt`, test 5).

**Evidence:** `test/scripts/override-log-prefilter.bats:139-147`, `$S/stats.py`, `$S/meas-c62own.txt`, `$S/r3-5789b3ff-437f11fe.txt`

---

## Claim 11: A13: "Any line starting `\|` above the header exits 2; the bats case uses ` \|2026-1-1\|`."

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines between `## Entries` and the table header. Does not cover lines above `## Entries`, which are never read (Claim 35).
**Legibility-target:** for-orchestrator-synthesis

`elif line.lstrip().startswith("|"):  # any table line, dated or not` (`scripts/override-log-prefilter.py:137`). The fixture is `printf '## Entries\n |2026-1-1| ...` (`test/scripts/override-log-prefilter.bats:159`). The mutant restoring `ROW_RE.match` fails test 6 (`$S/bats-oldrow.txt`).

**Evidence:** `scripts/override-log-prefilter.py:123-146`, `$S/bats-oldrow.txt`

---

## Claim 12: A14: "Step 3.5 now passes `--branch <branch under review>`."

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Step 3.5 command text. Does not establish how a run resolves "branch under review" on a detached HEAD.
**Legibility-target:** for-orchestrator-synthesis

`python3 ~/.claude/scripts/override-log-prefilter.py --range <scope> --branch <branch under review>` (`skills/code-review/SKILL.md:173`).

**Evidence:** `skills/code-review/SKILL.md:173`

---

## Claim 13: A15 status "Fixed": "the C15 recall row exists (31 counted, 30 printed) ... Corrected in the script header, SKILL.md, research doc and this rubric"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:44`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the 30-of-31 correction reached every recall figure in the research doc. Does not establish the recall totals themselves (Claim 24b).
**Legibility-target:** for-author

The Recall check section and options B and D were corrected (`31 citations, all counted`, `30 printed`, `30 of 31 cited rows`). Two figures still carry the old count: the open question's `the recall check (29 of 30 cited rows printed, none of the 29 by `nopath`)` (`docs/working/research-2026-12-14-override-log-prefilter.md:103`) and option A's `16 of the 30 citations below` (`docs/working/research-2026-12-14-override-log-prefilter.md:43`). Precise version: "Partly fixed: the open question and option A still say 29 of 30 / 30 citations."

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:43`, `:46`, `:82-86`, `:103`

---

## Claim 14: C3, C7, C10, C11 statuses: `--help` exit 0 and exit 1 documented; content diff uses `-M`, changed paths keep `--no-renames`; `--help` no longer prints one line with `RNG`; `--no-textconv`

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:55`, `:59`, `:62`, `:63`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four statuses at HEAD. Does not establish crash-path (exit 1) behavior beyond the header's statement; no crash was induced.
**Legibility-target:** for-orchestrator-synthesis

The header says `--help also exits 0` and `as on exit 1 (a crash)` (`scripts/override-log-prefilter.py:24-28`). `--help` exited 0 with 36 lines, beginning `usage: override-log-prefilter.py [-h] --range RANGE` (`$S/help.txt`). The flags `"--name-only", "-z", "--no-renames"` and `"--no-textconv", "--text", "-M"` are at `scripts/override-log-prefilter.py:192`, `:195`. With `diff.drv.textconv "sh -c true"`, the probe gives the baseline rows (`$S/probe-cfg.txt`).

**Evidence:** `scripts/override-log-prefilter.py:24-28`, `:171-221`, `$S/help.txt`, `$S/probe-cfg.txt`

---

## Claim 15: "Scan: pre-filter, 357 of 1052 rows" (run by hand, `--range ec055635...3a725bde`)

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:75-77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count from the HEAD script on that range. Does not establish which script copy produced the rubric's number (the 3a725bde and HEAD copies agree on the three measured merges, Claim 59).
**Legibility-target:** for-orchestrator-synthesis

The run printed `357 of 1052 rows (log 469397 bytes, rows below 177307 bytes); range ec0556...3a725bde` (`$S/meas-prev.txt`).

**Evidence:** `$S/meas-prev.txt`

---

## Claim 16: Considered-override rows: `review/q087` / 2026-09-28 at log line 101; `fix/q160-iteration-cap` / 2026-10-15 at log line 876

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:81-82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line numbers, the dates and that the pre-filter prints both rows. Does not establish the treatment judgments.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/override-log.md:101` is `| 2026-09-28 | `review/q087` | C5: Step 3.5 match rules ...`, and `:876` is `| 2026-10-15 | `fix/q160-iteration-cap` | Step 1a's count leaves out `docs/` ...`. Both appear as `L101 path,mention` and `L876 path,mention` in `$S/meas-prev.txt`.

**Evidence:** `docs/reviews/override-log.md:101`, `docs/reviews/override-log.md:876`, `$S/meas-prev.txt`

---

## Claim 17: "under 10 files and 500 lines by pr-prep step 1a's count, 526 lines by `git diff --stat` without the review reports"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:88`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both counts at 3a725bde and at HEAD. Does not establish which count the tech-debt row is meant to use.
**Legibility-target:** for-author

Step 1a leaves out `docs/` (`workflows/pr-prep.md:86`). That count is 400 lines over 5 files at both 3a725bde and HEAD, so the first half holds. `git diff --stat ec055635...3a725bde -- . ':!docs/reviews'` prints `6 files changed, 529 insertions(+), 3 deletions(-)`, which is 532 changed lines, not 526. The over-500 conclusion holds either way (paraphrased — no quote available because these are `git diff --stat`/`--numstat` outputs I ran, reproduced inline).

**Evidence:** `workflows/pr-prep.md:86`, `git diff --numstat ec0556357c5f899e3a90b0b3120805c1e119889f...3a725bde -- . ':!docs/reviews'` (run 2026-12-15T01:02Z, exit 0)

---

## Claim 18: "the log is 469,397 bytes, 1,052 rows, read whole at `skills/code-review/SKILL.md:173`" (at ec055635)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:3`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log at ec055635, which the branch does not change. Does not establish the log on main after other merges.
**Legibility-target:** for-orchestrator-synthesis

`wc -c` gives `469397`, `git diff --quiet ec055635 HEAD -- docs/reviews/override-log.md` succeeds, and `$S/stats.py` gives `rows 1052`. At ec055635, `SKILL.md:173` reads `Read `docs/reviews/override-log.md` in full **before** rendering any findings.`

**Evidence:** `docs/reviews/override-log.md`, `skills/code-review/SKILL.md:173` (at ec055635), `$S/stats.py`

---

## Claim 19: "`docs/roadmap.md` ... holds this item itself (line 54 ...) and eight token-saving Ideas filed 2026-12-09 (lines 142-149; the roadmap's intro line says seven)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the roadmap as it stands on this branch. Does not establish the roadmap on main today.
**Legibility-target:** for-orchestrator-synthesis

`docs/roadmap.md:54` begins `- **Agent: pre-filter the override log instead of reading it whole** (filed 2026-12-14, triage A6)`. The intro line reads `Seven token-saving Ideas, filed 2026-12-09`. Lines 142-149 hold the eight bullets this doc names.

**Evidence:** `docs/roadmap.md:54`, `docs/roadmap.md:140-149`

---

## Claim 20: "Step 3.5 (was line 173) ... Line 73 and the Important Reminders bullet restate 'read on every run'"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers SKILL.md at ec055635. Does not establish that no other restatement exists.
**Legibility-target:** for-orchestrator-synthesis

At ec055635, line 73 is `Read `docs/reviews/override-log.md` during Step 3.5 of "Before You Begin" and surface every`, and line 1330 is `- **The override log is append-only and must be read on every run.**`.

**Evidence:** `skills/code-review/SKILL.md:73`, `:173`, `:1330` (at ec055635)

---

## Claim 21: "not strictly reverse-chronological (2026-11-26 rows at the top, 2026-12-09 at the bottom). 16 rows have more than six cells ... (11 escaped, 5 bare) ... Three rows hold no path-like token at all; 405 more name no path outside their PR ref"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's log with the script's own `PATH_RE`/`clean_paths`. Does not establish the claim "only the PR ref (cell 2) is read by column" beyond `row_tags` (the `cells[2]` read at `scripts/override-log-prefilter.py:162`).
**Legibility-target:** for-orchestrator-synthesis

`$S/stats.py` prints `first | 2026-11-26 | last | 2026-12-09`, `nopath 3` and `prref-only 405`. A separate count gives `1052 16 11 5` (rows, wide, escaped, bare).

**Evidence:** `scripts/override-log-prefilter.py:149-168`, `$S/stats.py`

---

## Claim 22a: Invariants: the log is never written (golden case); `test/skills/code-review-assurance-contract.bats:235` still passes; both deliverables still cite rows or the sentinel (`test/skills/code-review-format.bats`)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:25-27`
**Type:** Invariant / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's read-only open, the golden hash check and the two suites passing. Does not establish the agent's runtime behavior.
**Legibility-target:** for-orchestrator-synthesis

`with open(log_path, encoding="utf-8") as fh:` is a read-mode open (`scripts/override-log-prefilter.py:125`). The golden compares `git hash-object` before and after (`test/scripts/override-log-prefilter.bats:72`, `:78`). `$S/bats-contracts.txt` shows exit 0 and 60 ok, including the test containing line 235 ("Accepted-immutable is a valid override verdict...").

**Evidence:** `scripts/override-log-prefilter.py:123-129`, `test/skills/code-review-assurance-contract.bats:230-238`, `$S/bats-contracts.txt`

---

## Claim 22b: "H2 ...: every failure exits 2 with a stderr line naming the gap"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:28`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the handled `PrefilterError` path and the unhandled path. Does not establish that a crash's traceback names the gap.
**Legibility-target:** for-author

Handled failures print `override-log-prefilter: {exc}` and `return 2` (`scripts/override-log-prefilter.py:206-208`). An uncaught exception (for example in `row_tags` or `os.path.getsize`, `scripts/override-log-prefilter.py:209-214`) exits 1 with a traceback. The script's own header says `as on exit 1 (a crash)` (`scripts/override-log-prefilter.py:28`). Step 3.5 falls through on any non-zero, so H2 holds. Precise version: "every handled failure exits 2 ...; a crash exits 1, and both fall through."

**Evidence:** `scripts/override-log-prefilter.py:171-221`

---

## Claim 23: Option A: "Fails: 16 of the 30 citations below are rows from September or October"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the denominator against the section it points to. Does not establish the "16" (the cases list is not committed).
**Legibility-target:** for-author

The section the claim points to now says `31 citations, all counted:` (`docs/working/research-2026-12-14-override-log-prefilter.md:82`). The adjacent option B was updated to `8 of 31 citations` in 1ed1641f, but this row kept `30`. The added C15 row is dated `2026-12-09` (`docs/reviews/override-log.md:1122`), so the count is presumably "16 of the 31".

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:43-46`, `:82`, `docs/reviews/override-log.md:1122`

---

## Claim 24a: Recall check specifics: the miss is `feat/run-tests-jobs` 2026-09-30 (install.sh's `/proc` scan), "Not applicable" in the 2026-12-08 test-run-resume rubric; C15's row is `override-log.md:1122`, PR ref `feat/first-open-host-tool`, "rubric C15", printed on 29eb7c4b by `path` and `mention`

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:85-86`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two named rows with today's log. Does not establish the recall method's "log as the branch left it" for C15: the log at `29eb7c4b^2` does not contain that row, so the `path,mention` result is from today's log.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/override-log.md:1122` begins `| 2026-12-09 | `feat/first-open-host-tool` | Advisory names ... (architecture final #2; rubric C15)`, and `$S/meas-29eb7c4b.txt` has `L1122 path,mention`. `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96` reads `| `feat/run-tests-jobs` / 2026-09-30 | install.sh `/proc` scan under `--jobs` | ... | Not applicable. |`.

**Evidence:** `docs/reviews/override-log.md:199`, `:1122`, `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96`, `$S/meas-29eb7c4b.txt`, `$S/meas-29own.txt`

---

## Claim 24b: Recall and size aggregates: "31 citations ... 30 printed. Eight of them only by `mention`, `ident` or `subsystem`"; "Over the 14 reviews ...: median 33.5%, mean 31.2%, range 11.3% to 51.9%"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`, `:82-84`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what can be reproduced from committed inputs. Does not establish the 14-review list, the per-citation matches or the median and mean, all of which rest on an uncommitted scratch cases list (rubric C6 and C16, Open).
**Legibility-target:** for-orchestrator-synthesis

The 11.3% floor matches 7cbad4ec (`52,866 / 469,397`, Claim 25). c62c12bc with its own log prints 49.1%, so the 51.9% maximum is another merge I could not identify. The doc says `Scratch inputs (cases list, outputs) were in the session scratchpad` (`docs/working/research-2026-12-14-override-log-prefilter.md:88`). Verifying this needs the 14 merge SHAs and the citation-to-row map.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:78-88`, `$S/meas-c62own.txt`

---

## Claim 25: Measurement table (184/96,032/20.5%; 108/52,866/11.3%; 262/133,965/28.5%; 326/162,531/34.6% at 7f10210e, 5 paths) and "about 117k tokens ... about 39k at the median, saving about 78k"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:71-78`
**Type:** Configuration / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four rows with the HEAD script (identical output to every earlier commit's script on the three merges) and the token arithmetic at 4 bytes per token. Does not establish real tokenizer counts.
**Legibility-target:** for-orchestrator-synthesis

The summary lines read `184 of 1052 rows (... rows below 96032 bytes) ... 19 changed paths`, `108 ... 52866 ... 17 changed paths`, `262 ... 133965 ... 66 changed paths` and `326 ... 162531 ... 5 changed paths` (`$S/meas-*.txt`). The arithmetic: 469,397/4 = 117,349 tokens; × 0.335 = 39.3k; 117.3k − 39.3k = 78k.

**Evidence:** `$S/meas-29eb7c4b.txt`, `$S/meas-7cbad4ec.txt`, `$S/meas-7c60c192.txt`, `$S/meas-thisbr.txt`

---

## Claim 26: "the c62c12bc diff, 11 paths including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`: 259 rows tagged `path`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this with the log at `c62c12bc^2`, per the paragraph's "log as its branch left it". With today's log the count is 260.
**Legibility-target:** for-orchestrator-synthesis

`git diff --name-only c62c12bc^1...c62c12bc^2` lists 11 paths, including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`. A tag-parsing count over `$S/meas-c62own.txt` gives 259.

**Evidence:** `$S/meas-c62own.txt`, `$S/meas-c62c12bc.txt`

---

## Claim 27: "over the last 40 merges the output median is 25.6% ... most of it comes from `mention` reading paths out of `docs/working/` research docs, briefs and `questions.md`, plus bare file names (`SKILL.md`) and `docs/` tokens ... Excluding those sources would bring the median to about 7% (the performance review's estimate...)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the attribution to the pass-2 performance review. Does not re-measure the 40 merges.
**Legibility-target:** for-author

The review says `dropping `mention` input from files under `docs/working/` and from `docs/roadmap.md` cuts the median from 25.6% to 6.7%` (`docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:101`). The 6.7% estimate therefore excludes `docs/working/` and `docs/roadmap.md` mention sources. It does not also exclude bare file names and `docs/` tokens, which the review treats separately (rubric C8). Precise version: "excluding mention sources under `docs/working/` and `docs/roadmap.md` would bring the median to about 7%."

**Evidence:** `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:17`, `:101`

---

## Claim 28: "The installed skill reaches the script at `~/.claude/scripts/` (a link to the root-owned `/opt/claude-workflows/scripts`) ... until then the missing file exits non-zero"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:95`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 8. Covers this host only.
**Legibility-target:** for-orchestrator-synthesis

The link target is `/opt/claude-workflows/scripts`, owned by `root root`. The installed file is absent, and `python3` on it exits 2 (Claim 8).

**Evidence:** `skills/code-review/SKILL.md:173`, terminal run 2026-12-15T00:59Z (exit 2)

---

## Claim 29: Gotchas: "an empty diff, an unreadable log or an undated line in the table exits 2, never '0 rows'"; "`git rev-list A...B` ... needs `--right-only`, or it lists the base side's commits too"; "The default `git diff` hunk header names a function only when the hunk starts below its definition line"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:97-99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three refusals, rev-list on a two-sided fork and the golden hunk-header case. Does not establish hunk headers under custom drivers (C12).
**Legibility-target:** for-orchestrator-synthesis

Bats tests 5 and 6 pass (`$S/bats-head.txt`). `$S/revlist.txt` shows `rev-list A...B: 2` and `--right-only: 1`. The golden's `L14 ident` row depends on the `do_thing() {` hunk header (`test/scripts/override-log-prefilter.bats:30-32`).

**Evidence:** `scripts/override-log-prefilter.py:197-199`, `$S/bats-head.txt`, `$S/revlist.txt`

---

## Claim 30a: "405 of today's 1,052 rows are like that (about 145 mention a fact-check and 48 a commit message, with overlap ...)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a case-insensitive `fact-check` / `commit message` grep over the 405 rows. Does not establish semantic classification.
**Legibility-target:** for-orchestrator-synthesis

`$S/stats.py` prints `prref-only 405`, `factcheck 145` and `commit msg 48`.

**Evidence:** `$S/stats.py`

---

## Claim 30b: "Tentative pick: [1], because the recall check (29 of 30 cited rows printed, none of the 29 by `nopath`)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this figure against the doc's own corrected Recall check. Does not establish the "none by nopath" part beyond the C15 row (printed by `path,mention`).
**Legibility-target:** for-author

The Recall check now reads `31 citations, all counted:` / `- 30 printed.` (`docs/working/research-2026-12-14-override-log-prefilter.md:82-84`), after 1ed1641f's C15 correction. This sentence kept the pre-correction 29 of 30. It should read "30 of 31 cited rows printed, none of the 30 by `nopath`".

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:82-86`, `:103`

---

## Claim 31: "[2] gives back most of the saving" / option [2] row: "about 158 KB (40k tokens) more per run | the saving falls from about two thirds to about a third"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`, `:108`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the byte figure and the arithmetic at the median. Does not establish per-run overlap with rows already printed by other rules.
**Legibility-target:** for-author

The PR-ref-only rows total 157,830 bytes (`$S/stats.py`), about 39.5k tokens at 4 bytes per token, so "158 KB (40k tokens)" and the table's "two thirds to about a third" hold. A median read of 33.5% plus 33.6% saves about 33% instead of 66.5%. That gives back about half the saving, not "most". Precise version: "[2] gives back about half the saving."

**Evidence:** `$S/stats.py`, `docs/working/research-2026-12-14-override-log-prefilter.md:78`

---

## Claim 32: "Step 3.5 of skills/code-review/SKILL.md runs this instead of reading the log whole; it never writes the log."

**Location:** `scripts/override-log-prefilter.py:3-4`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Step 3.5 reference and the absence of any write path. Does not establish that the installed copy exists (it does not yet, Claim 8).
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:173` names `override-log-prefilter.py`. The only file open is read-mode (`scripts/override-log-prefilter.py:125`), and the golden hash check passes.

**Evidence:** `scripts/override-log-prefilter.py:123-129`, `skills/code-review/SKILL.md:173`, `$S/bats-head.txt`

---

## Claim 33: The header's rule list: path (rename as both names, trailing part, directory), subsystem (other than directly in the record dirs), mention (outside docs/reviews/), ident (distinctive name from a code file: defined or snake/SCREAMING_CASE on a changed line, or in a hunk header, git's or a diff driver's), branch, commit, nopath

**Location:** `scripts/override-log-prefilter.py:9-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each rule through the golden case (one kept row per rule, four dropped rows) and the config probe (a rename's old name as `path`, a non-ASCII `.sh` file's `my_new_func` as `ident`, the `++ ` line as `mention`). Does not establish two edge behaviors: `subsystem` also fires on a directory token whose parent is a changed directory (`os.path.dirname("scripts/sub/")` is `scripts/sub`, so only a token like `scripts/sub` counts), and a diff driver's `xfuncname` can remove a hunk-header name (probe `xfunc`: `L7` loses `ident`), as the header itself says.
**Legibility-target:** for-orchestrator-synthesis

`if names_any(tokens, paths):` … `elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs for t in tokens):` (`scripts/override-log-prefilter.py:154-157`). `dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}` (`scripts/override-log-prefilter.py:204`). `if not review_record: mentions |= ...` (`scripts/override-log-prefilter.py:95-96`). `if not prose: idents.update(n for rx in NAME_RES ... if distinctive(n))` (`scripts/override-log-prefilter.py:99-101`). `cells[2].strip().strip("`") == branch` (`:162`). The `SHA_RE` prefix match against `commits` (`:164`). `if not tokens: tags.append("nopath")` (`:166-167`). (excerpt ends :167; enclosing `row_tags()` continues to :168 — read.)

**Evidence:** `scripts/override-log-prefilter.py:74-102`, `:149-168`, `:204`, `$S/bats-head.txt`, `$S/probe-cfg.txt`

---

## Claim 34: "A row whose only path is its PR ref (405 of 1052 on 2026-12-14)"

**Location:** `scripts/override-log-prefilter.py:21-23`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's log. Does not establish future counts.
**Legibility-target:** for-orchestrator-synthesis

`$S/stats.py` prints `prref-only 405`.

**Evidence:** `$S/stats.py`

---

## Claim 35: Exit contract: "Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, a table line above the header, an undated table line): a stderr line names the gap ... Unread input is never 'no rows' (FP-070, FP-120)."

**Location:** `scripts/override-log-prefilter.py:24-28`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these cases: every listed refusal (bats 5 and 6), the missing `## Entries` and missing-header cases, and 18 checkout git-config variants. The variants (`diff.noprefix`, `diff.mnemonicPrefix`, `diff.renames=false|copies`, `core.quotepath=false`, `color.ui|color.diff=always`, `diff.<drv>.textconv`, `diff.<drv>.binary`, `diff.external`, `diff.relative`, `diff.context=0`, `diff.srcPrefix/dstPrefix`, `diff.ignoreSubmodules`, `diff.algorithm`, `diff.colorMoved`) all gave the baseline rows with exit 0, except `diff.<drv>.xfuncname`, which narrows `ident` (C12, Won't-Fix). Does not establish this: dated rows placed **above the `## Entries` heading** are never read and do not trigger exit 2. A row put there was silently absent with exit 0 (`$S/above.out`, `7 of 8 rows`). "Above the header" in the header means within the Entries section. That is the log's format boundary: the real log carries a field table above `## Entries` (`docs/reviews/override-log.md:26-33`), so refusing it would break every run.
**Legibility-target:** for-orchestrator-synthesis

`if "## Entries" not in lines: raise PrefilterError(...)` and `for i in range(lines.index("## Entries") + 1, len(lines)):` (`scripts/override-log-prefilter.py:129-132`). `if not paths: raise PrefilterError(...)` (`:202-203`). `if args.rng.startswith("-") or ".." not in args.rng:` (`:185-186`). `except PrefilterError as exc: ... return 2` (`:206-208`).

**Evidence:** `scripts/override-log-prefilter.py:62-71`, `:123-146`, `:171-221`, `$S/bats-head.txt`, `$S/probe-cfg.txt`, `$S/above.out`

---

## Claim 36: diff_facts docstring: "Changed paths come from --name-only, which also lists binary, mode-only and quoted names."

**Location:** `scripts/override-log-prefilter.py:75-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers binary files (bats test 4) and a non-ASCII name (probe: 5 changed paths including `scripts/café.sh`). Mode-only rests on git's documented `--name-only` behavior; I did not run a mode-only case.
**Legibility-target:** for-orchestrator-synthesis

`names = git(["diff", "--name-only", "-z", "--no-renames", args.rng, "--"], top)` (`scripts/override-log-prefilter.py:192`). `-z` disables quoting. The probe's summary reports `5 changed paths`.

**Evidence:** `scripts/override-log-prefilter.py:192-193`, `$S/probe-cfg.txt`, `$S/bats-head.txt`

---

## Claim 37: "# file header, not '-- x'" and "# git quotes unusual names"

**Location:** `scripts/override-log-prefilter.py:84-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hunk gating and the quote strip. Does not establish handling of escaped octal sequences inside quoted names. Only the extension and the `docs/reviews/` prefix are read from them, and both survive.
**Legibility-target:** for-orchestrator-synthesis

`name = line[4:].strip().strip('"')` (`scripts/override-log-prefilter.py:85`). The quoted `café.sh` still yields `my_new_func` as an ident (probe `L9 ident`).

**Evidence:** `scripts/override-log-prefilter.py:84-89`, `$S/probe-cfg.txt`, `$S/bats-nohunk.txt`

---

## Claim 38: distinctive docstring: "a name needs _, -, a digit or an inner capital"

**Location:** `scripts/override-log-prefilter.py:106-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the predicate, plus its unmentioned conditions (length ≥ 4, not in `COMMON_IDENTS`). Does not establish recall effects.
**Legibility-target:** for-orchestrator-synthesis

`return (len(name) >= 4 and name not in COMMON_IDENTS and bool(re.search(r"[_\-0-9]|.[A-Z]", name)))` (`scripts/override-log-prefilter.py:109-110`). In the golden, `check` (new function) does not tag the row `the check word in elsewhere/w.sh`.

**Evidence:** `scripts/override-log-prefilter.py:105-110`, `$S/bats-head.txt`

---

## Claim 39: names_any docstring: "A token is one of paths, a trailing part of one, or a directory of one."

**Location:** `scripts/override-log-prefilter.py:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three predicates. Does not establish matching of partial directory names (it does not match them, by design).
**Legibility-target:** for-orchestrator-synthesis

`any(p == b or p.endswith("/" + b) or p.startswith(b + "/") ...)` (`scripts/override-log-prefilter.py:119-120`). The golden's `bare name tool.sh:9` is tagged `path`.

**Evidence:** `scripts/override-log-prefilter.py:117-120`, `$S/bats-head.txt`

---

## Claim 40: "# any table line, dated or not" and "# a row it cannot date, it might drop wrongly"

**Location:** `scripts/override-log-prefilter.py:137`, `:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines after `## Entries`. Does not cover lines above `## Entries` (Claim 35).
**Legibility-target:** for-orchestrator-synthesis

Both branches `raise PrefilterError`, and bats test 6 passes. The `oldrow` mutant fails it.

**Evidence:** `scripts/override-log-prefilter.py:133-146`, `$S/bats-oldrow.txt`

---

## Claim 41: "# whole-word match, one pass per row"

**Location:** `scripts/override-log-prefilter.py:160`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 9. Equality holds analytically too: every ident is made only of `[\w-]` characters (all four `NAME_RES` captures), so a `[\w-]`-bounded occurrence is exactly a maximal `[\w-]+` run.
**Legibility-target:** for-orchestrator-synthesis

`$S/equiv.py` prints `disagreements 0` over 1,052 rows and 855 idents.

**Evidence:** `scripts/override-log-prefilter.py:48-51`, `:160`, `$S/equiv.py`

---

## Claim 42: "if exc.code == 0:  # --help"

**Location:** `scripts/override-log-prefilter.py:180`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--help` (exit 0, the whole docstring printed). Does not cover `-h` separately (argparse treats it the same).
**Legibility-target:** for-orchestrator-synthesis

`$S/help.txt` holds 36 lines and the run exited 0.

**Evidence:** `scripts/override-log-prefilter.py:176-183`, `$S/help.txt`

---

## Claim 43: Comments "--no-renames: a renamed file is its old and its new path"; "Diff config is input: fixed prefixes, no textconv, all text; -M: a move is no edit"; "A...B lists both sides' commits unless asked for the right side only"

**Location:** `scripts/override-log-prefilter.py:191`, `:194`, `:197`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rename sides (bats test 4, probe `L6 path` on the old name), config immunity (Claim 35's variants), the move effect (the `scripts/` move prints 304 rows at HEAD versus 654 at 5789b3ff, whose content diff used `--no-renames`) and rev-list sides. Does not establish partial-similarity renames below git's 50% default.
**Legibility-target:** for-orchestrator-synthesis

The flags are at `scripts/override-log-prefilter.py:192`, `:195-196` and `:198-199`.

**Evidence:** `scripts/override-log-prefilter.py:191-199`, `$S/probe-cfg.txt`, `$S/probe-move.txt`, `$S/revlist.txt`

---

## Claim 44: "Scan `docs/reviews/override-log.md` during Step 3.5 ... (through its pre-filter script)"

**Location:** `skills/code-review/SKILL.md:73`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cross-reference to Step 3.5. Does not restate Step 3.5's fallbacks, which Step 3.5 owns.
**Legibility-target:** for-orchestrator-synthesis

Step 3.5 runs `python3 ~/.claude/scripts/override-log-prefilter.py` (`skills/code-review/SKILL.md:173`).

**Evidence:** `skills/code-review/SKILL.md:73`, `:173`

---

## Claim 45: Step 3.5 command: installed copy (never the branch's `scripts/`), run from the repository root, `--range <scope> --branch <branch under review>`, scope `main...HEAD` by default, `<sha>..HEAD` on a loop pass, or the `--range` value

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the scope mapping against Step 1 and the installed path's link. Does not establish that a reviewing agent obeys the instruction.
**Legibility-target:** for-orchestrator-synthesis

Step 1 has `git diff main...HEAD` as the default (`skills/code-review/SKILL.md:100`), `--range abc123..def456` (`:106`), and the loop-pass `<sha>..HEAD` (`:119`). The link `~/.claude/scripts -> /opt/claude-workflows/scripts` exists (Claim 8). The script resolves the toplevel itself (`git(["rev-parse", "--show-toplevel"], os.getcwd())`, `scripts/override-log-prefilter.py:187`), so any directory in the checkout works.

**Evidence:** `skills/code-review/SKILL.md:100-125`, `:173`, `scripts/override-log-prefilter.py:187`

---

## Claim 46: Step 3.5 output and fallback: "It prints a `#` summary line, the table header, and each row ... verbatim after `L<line> <rules>`, below its summary line (and a `# no row reaches this diff by any rule` line when none does) ... Read ... in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary ... a missing installed copy fails the same way ... `Scan: pre-filter, <N> of <M> rows` ... or `Scan: full read (...)`"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output layout and the exit and first-line signals. Does not establish agent compliance with "do not pipe it or drop its stderr".
**Legibility-target:** for-orchestrator-synthesis

`print(f"# override-log-prefilter: {len(out)} of {len(rows)} rows "` then `if not out: print("# no row reaches this diff by any rule")` then `sys.stdout.write(body)` (`scripts/override-log-prefilter.py:213-219`). `out` lines are `f"L{n} {','.join(tags)} {row}"` (`:211`). Every refusal leaves stdout empty (bats `refuses()` asserts `[ -z "$output" ]`), and a missing file exits 2 from `python3` itself.

**Evidence:** `scripts/override-log-prefilter.py:209-221`, `test/scripts/override-log-prefilter.bats:131-137`, `$S/bats-head.txt`

---

## Claim 47: Important Reminders: "Step 3.5 reads `docs/reviews/override-log.md` before any findings are rendered (the rows its pre-filter prints, or the whole file when the pre-filter cannot run)"

**Location:** `skills/code-review/SKILL.md:1330-1332`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reminder against Step 3.5's fallback list. Does not establish runtime behavior.
**Legibility-target:** for-author

Step 3.5 also reads in full `when the scope is not a git range (`--files`, `--staged`, `--pr`)` (`skills/code-review/SKILL.md:173`). On those scopes the pre-filter can run but is not used, and this parenthetical omits that case. Precise version: "(the rows its pre-filter prints, or the whole file when the scope is not a git range or the pre-filter fails)".

**Evidence:** `skills/code-review/SKILL.md:173`, `:1330-1333`

---

## Claim 48: rubric.md: "The `Scan:` line stays either way and has exactly two forms: `Scan: pre-filter, <N> of <M> rows` from its summary line, or `Scan: full read (<its stderr line, or the scope>)` (SKILL.md Step 3.5)", with the template and golden fixture carrying `Scan: pre-filter, 41 of 1052 rows`

**Location:** `skills/code-review/references/rubric.md:120`, `:131-132`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with SKILL.md's two forms and that the fixture and contract suites pass. Does not establish a contract test for `Scan:` (C13, none exists).
**Legibility-target:** for-orchestrator-synthesis

SKILL.md has `Scan: pre-filter, <N> of <M> rows` (from the summary line) and `Scan: full read (<the stderr line, or the scope>)` (`skills/code-review/SKILL.md:173`). `test/skills/code-review/rubric-current-format.md:48` is `Scan: pre-filter, 41 of 1052 rows`. `$S/bats-contracts.txt` is all ok.

**Evidence:** `skills/code-review/references/rubric.md:118-132`, `test/skills/code-review/rubric-current-format.md:48`, `$S/bats-contracts.txt`

---

## Claim 49: bats header: "the golden case pins each rule's kept and dropped rows; the refusals exit 2. Nothing networked runs."

**Location:** `test/scripts/override-log-prefilter.bats:4-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the golden's exact-row comparison (kept rows L11-L18; L19-L22 absent) and the refusals. "Nothing networked" rests on the file invoking only `python3`, `git`, `printf`, `sed`, `cp`, `wc` and `cat`.
**Legibility-target:** for-orchestrator-synthesis

The golden compares `"$(printf '%s\n' "${lines[@]:1}")" = "$expected"` (`test/scripts/override-log-prefilter.bats:96`). `refuses()` asserts `[ "$status" -eq 2 ]` (`:134`).

**Evidence:** `test/scripts/override-log-prefilter.bats:1-163`, `$S/bats-head.txt`

---

## Claim 50: setup comments: "do_thing's body changes below its own line, so only the hunk header names it; check() is new, a plain word the ident rule must not use"; "A changed line starting '++ ' is content, not a file header"; "One row per rule, then rows each rule must drop; SHA7 becomes the branch commit"

**Location:** `test/scripts/override-log-prefilter.bats:30-31`, `:33`, `:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture as written and its effect under the HEAD and mutated scripts. Does not establish behavior with a custom diff driver.
**Legibility-target:** for-orchestrator-synthesis

The research line also names `do_thing`, but in a `.md` (prose) file, so only the `.sh` hunk header supplies the ident (`L14 ident`). `sed -i "s/SHA7/$SHA7/"` (`test/scripts/override-log-prefilter.bats:67`) makes `L17 commit`. The `nohunk` mutant drops `L15 mention` (`$S/bats-nohunk.txt`: 7 of 12).

**Evidence:** `test/scripts/override-log-prefilter.bats:13-68`, `$S/bats-head.txt`, `$S/bats-nohunk.txt`

---

## Claim 51: golden test name and comment: "golden: each rule keeps its row and drops the rest; the log is unchanged" / "Checkout diff config (noprefix, a -diff attribute) must not change what is read."

**Location:** `test/scripts/override-log-prefilter.bats:70`, `:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the noprefix and `-diff` failure-without-fix evidence (Claims 4 and 5). Does not cover other config keys, which only my probe covers.
**Legibility-target:** for-orchestrator-synthesis

The test sets `GIT_CONFIG_KEY_0=diff.noprefix` and writes `*.sh -diff` (`test/scripts/override-log-prefilter.bats:74-75`). It fails without `--text` and with the 437f11fe script.

**Evidence:** `test/scripts/override-log-prefilter.bats:70-98`, `$S/bats-notext.txt`, `$S/r3-5789b3ff-437f11fe.txt`

---

## Claim 52: Test names "--branch, --log and a two-dot range"; "a diff no row names leaves only the row that names no file"; "binary files and both sides of a rename count as changed paths"

**Location:** `test/scripts/override-log-prefilter.bats:100`, `:109`, `:119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each body checking its name's subject. Test 4 proves the rename's new name and the binary only through the `3 changed paths` count, not through a row naming them.
**Legibility-target:** for-orchestrator-synthesis

Test 2 asserts `branch other` and the absence of `L16 branch` with `--log` on a copy (`:103-106`). Test 3 asserts `1 of 12 rows` and `L18 nopath` (`:115`). Test 4 asserts `", 3 changed paths,"` and `L13 path ` (`:126`). All pass.

**Evidence:** `test/scripts/override-log-prefilter.bats:100-127`, `$S/bats-head.txt`

---

## Claim 53: refuses() comment "Each refusal exits 2 with nothing on stdout and a stderr line naming the gap"; test names "refuses: an empty diff, a bad, option-like or one-revision range, no arguments" and "refuses: a missing, headless, tableless, misplaced-row, undated or non-UTF-8 log"

**Location:** `test/scripts/override-log-prefilter.bats:129-130`, `:139`, `:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named case having a `refuses` line. Does not cover rows above `## Entries` (Claim 35).
**Legibility-target:** for-orchestrator-synthesis

`refuses()` checks status 2, `[ -z "$output" ]` and the stderr prefix (`:131-137`). Test 5 has five refusals plus `[ ! -e x ]`. Test 6 has six refusals matching the six adjectives (`:151-162`).

**Evidence:** `test/scripts/override-log-prefilter.bats:129-163`, `$S/bats-head.txt`

---

## Claim 54: Commit b94b69ca message: rows that name "an edited function ... or no file"

**Location:** commit `b94b69ca` message
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** One-line note. Already recorded as rubric A5 (Accepted-immutable); not re-litigated.
**Legibility-target:** for-author

As recorded at A5 (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:34`), `nopath` keeps only rows with no path-like token, and `ident` is not "an edited function" (paraphrased — no quote available because the claim is in a commit message and the refuting code is Claim 33's).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:34`, `scripts/override-log-prefilter.py:149-168`

---

## Claim 55: Commit 0ec43acb message: "Path A on the filter design (option D); the indexed weak tier (E) is left as a follow-up that needs a live recall check."

**Location:** commit `0ec43acb` message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the research doc. Does not cover the recall numbers.
**Legibility-target:** for-orchestrator-synthesis

The doc has `E is the follow-up if the 33% read is still too much; it needs a live recall check first.` (`docs/working/research-2026-12-14-override-log-prefilter.md:49`).

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:37-49`

---

## Claim 56: Commit 7f10210e message: "Same selection on the measured diffs (184 of 1052 rows on 29eb7c4b); refusal cases table-driven through one helper; step 1a count 399."

**Location:** commit `7f10210e` message
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 7f10210e script on the three merges, the `refuses` helper and the step 1a count. Does not compare against b94b69ca's script.
**Legibility-target:** for-orchestrator-synthesis

`$S/cmp-29eb7c4b-7f10210e.txt` shows `184 of 1052 rows`. `git diff --numstat ec055635...7f10210e -- . ':!docs'` gives 227+13+4+155 = 399.

**Evidence:** `$S/cmp-29eb7c4b-7f10210e.txt`, `test/scripts/override-log-prefilter.bats:131`

---

## Claim 57a: Commit 437f11fe message: "a row whose only path is its PR ref (408 of 1052) is reached by branch, commit or ident or not at all"

**Location:** commit `437f11fe` message
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** One-line note. Already recorded as rubric A16 (Accepted-immutable).
**Legibility-target:** for-author

The count is 405 (`$S/stats.py`), and `mention` also reaches these rows, as A16 records (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:45`).

**Evidence:** `$S/stats.py`, `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:45`

---

## Claim 57b: Commit 437f11fe message: "a bats case that fails on the old code"; "same selection on the three measured merges"

**Location:** commit `437f11fe` message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the binary/rename case and the identical outputs. Does not cover other inputs.
**Legibility-target:** for-orchestrator-synthesis

Test 4 fails on 7f10210e (`$S/r3-437f11fe-7f10210e.txt`). The 7f10210e and 437f11fe outputs have identical md5 on all three merges (`$S/cmp-*`).

**Evidence:** `$S/r3-437f11fe-7f10210e.txt`, `$S/cmp-29eb7c4b-437f11fe.txt`, `$S/cmp-7cbad4ec-437f11fe.txt`, `$S/cmp-7c60c192-437f11fe.txt`

---

## Claim 58: Commit 5789b3ff message: fixed prefixes and `--no-textconv`; golden under `diff.noprefix=true`; a dated row above the header and a range without ".." refused with bats cases; SKILL.md calls the installed copy and checks the first line; `--help` prints the whole header; golden fixture carries `Scan:`; 405 and 259 corrected

**Location:** commit `5789b3ff` message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet at 5789b3ff. Does not cover the "--repo flag ... left as they are" note, which is a decision.
**Legibility-target:** for-orchestrator-synthesis

The 5789b3ff tests fail on the 437f11fe script (tests 1, 5 and 6) and pass on their own (`$S/r3-5789b3ff-*.txt`). The 5789b3ff `--help` prints 35 lines. The counts are Claim 10.

**Evidence:** `$S/r3-5789b3ff-437f11fe.txt`, `$S/r3-5789b3ff-5789b3ff.txt`, `$S/pf-5789b3ff.py`

---

## Claim 59: Commit 3a725bde message: "past Python's 512-pattern cache a large diff took 45 s to minutes. A [\w-]+ token set per row is the same whole-word match. The content diff uses -M ... (changed paths still list both names). The three measured merges give the same rows and bytes as before."

**Location:** commit `3a725bde` message
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these: the cache size (`re._MAXCACHE` is 512 on Python 3.11.2), a 69.8–77.1 s pre-fix run on a 76-path move, match equality, and byte-identical output between 5789b3ff and 3a725bde on the three merges. Does not establish the exact 45 s figure from the performance review.
**Legibility-target:** for-orchestrator-synthesis

Identical md5 across 5789b3ff, 3a725bde and 1ed1641f for 29eb7c4b, 7cbad4ec and 7c60c192 (`$S/cmp-*`). Timings are in `$S/probe-move.txt`, and equality in `$S/equiv.py`.

**Evidence:** `scripts/override-log-prefilter.py:160`, `:195`, `$S/probe-move.txt`, `$S/equiv.py`, `$S/cmp-29eb7c4b-3a725bde.txt`

---

## Claim 60: Commit 1ed1641f message: the content diff passes `--text`; headers read only before a file's first hunk; "each fails without its fix"; any table line above the header refused; Step 3.5 passes `--branch`; rubric.md states the two forms; "C15 recall row found: 30 of 31 printed; 48 commit-message rows"

**Location:** commit `1ed1641f` message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change. Does not establish completeness of the research-doc corrections, which missed two figures (Claims 23 and 30b). The message does not claim completeness.
**Legibility-target:** for-orchestrator-synthesis

The mutants fail the golden test (`$S/bats-notext.txt`, `$S/bats-nohunk.txt`) and test 6 (`$S/bats-oldrow.txt`). `$S/stats.py` gives `commit msg 48`. SKILL.md and rubric.md are as in Claims 12 and 48.

**Evidence:** `$S/bats-notext.txt`, `$S/bats-nohunk.txt`, `$S/bats-oldrow.txt`, `$S/stats.py`

---

## Claims Requiring Attention

### Incorrect
- **Claim 54** (commit `b94b69ca`): the rule wording ("an edited function", "or no file") was refuted earlier. It is already Accepted-immutable (rubric A5), so there is nothing new to do.
- **Claim 57a** (commit `437f11fe`): "408" should be 405, and `mention` also reaches these rows. It is already Accepted-immutable (rubric A16), so there is nothing new to do.

### Stale
- **Claim 23** (`docs/working/research-2026-12-14-override-log-prefilter.md:43`): option A says "16 of the 30 citations below". The section below now counts 31.
- **Claim 30b** (`docs/working/research-2026-12-14-override-log-prefilter.md:103`): the open question says "29 of 30 cited rows printed, none of the 29 by `nopath`". The Recall check now says 30 of 31.

### Mostly Accurate
- **Claim 2** (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:18`): the open question is not the research doc's last section. "Files read" follows it.
- **Claim 13** (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:44`): A15 is marked "Fixed", but the 30-of-31 correction missed research-doc lines 43 and 103.
- **Claim 17** (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:88`): `git diff --stat` without the review reports gives 529 insertions and 3 deletions (532 lines), not 526.
- **Claim 22b** (`docs/working/research-2026-12-14-override-log-prefilter.md:28`): "every failure exits 2". A crash exits 1, and both exits fall through.
- **Claim 27** (`docs/working/research-2026-12-14-override-log-prefilter.md:94`): the ~7% estimate drops mention input from `docs/working/` and `docs/roadmap.md`. It does not also drop bare names and `docs/` tokens.
- **Claim 31** (`docs/working/research-2026-12-14-override-log-prefilter.md:103`): option [2] gives back about half the saving, not "most".
- **Claim 47** (`skills/code-review/SKILL.md:1330-1332`): the reminder omits the full read when the scope is not a git range.

### Unverifiable
- **Claim 24b** (`docs/working/research-2026-12-14-override-log-prefilter.md:78-84`): the 14-review recall and size aggregates need the uncommitted cases list (rubric C6 and C16).

## Goal-Alignment Note

The PR's goal is to stop Step 3.5 from reading the ~470 KB override log whole, with constraint H2 as the binding rule: a cost-saving pre-step falls through to the full read and never reports "no rows" for input it did not read. On H2 the fixes in 1ed1641f hold under execution:
- `--text` on the content diff.
- Headers parsed only before a file's first hunk.
- Any `|` line above the table header refused.
- Step 3.5 passing `--branch`.

Each one is load-bearing: removing it fails the bats suite. 18 checkout git-config variants left the output unchanged, apart from the documented `xfuncname` narrowing (C12). The one place I found where log input is not read and the script still exits 0 is dated rows above the `## Entries` heading. That region is outside the log's entry format, and it holds a legitimate table in the real log. The saving claims reproduce on the three measured merges: 20.5%, 11.3% and 28.5% of the log, byte-identical across every commit's script. The remaining findings are documentation drift: two recall figures not updated to 30 of 31, a 526-versus-532 line count, and imprecise wording in a few summaries. None of them touches H2 or the selection behavior.
