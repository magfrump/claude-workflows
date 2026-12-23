**Commit:** f9051aae
**Replication:** k=1 (loop pass, decision 031)

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-missing-tools (claude-workflows)
**Scope:** `main...HEAD` of fix/health-check-missing-tools (d419440c, f9051aae): scripts/health-check.sh, test/scripts/health-check.bats, the research doc and both commit messages
**Checked:** 2026-12-23 (single replicate, loop pass)
**Total claims checked:** 25
**Summary:** 17 verified, 7 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

As the brief asks, claims that are not Verified come first and in full. Verified claims are short. "RD" is `docs/working/research-2026-12-23-health-check-missing-tools.md`.

**Execution record.** Scripts and raw output are in `F=/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-missing-tools/fc1/`. All ran in that directory with GNU findutils 4.9.0, uid 1000.
- **E1:** `timeout 100 bash p1.sh`, 10:29:37, `p1.log`: find, stat, rm and shellcheck exits, and old against new listings.
- **E2:** `timeout 110 bash p2.sh`, 10:30:55, `p2.log`: single checks sourced from the branch script against fixture trees.
- **E3:** `timeout 210 bash p3.sh`, 10:30:10, `p3.log`: the new bats file against the old script (0e6c7173) and the new one.
- **E4:** `timeout 60 bash p4.sh F`, 10:31:36, `p4.log`: the old script's behaviour.

The scripts were piped to `tee`, so their own exit codes were not captured. The exit codes that matter are printed inside the logs. In E3, `setup_file`'s full health-check run was stubbed out as the ground rules require. The 7 tests that read that cached output therefore fail in both arms, and bats exits 1 in both. That is my stub, not the branch.

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and nothing here qualifies as a new one.

---

## Claim 1: "`top_files` in `scripts/lib/dev-cycle-read.sh` (commit d2dc88c9) met the same race: it lists up to three times and uses only a listing without errors."

**Location:** `docs/working/research-2026-12-23-health-check-missing-tools.md:22` (relied on at `:52`: "it is the repo's reviewed answer to this race (S3)")
**Type:** Staleness / Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a maintainer looking for the prior art, or judging the S3 (reuse) argument
**Scope:** Covers whether the function exists at the merge base and HEAD, and what d2dc88c9 did; does not establish that the retry design is a poor choice.

The function is gone. `git grep top_files -- scripts test` at HEAD, and `-- scripts` at 0e6c7173, return nothing (paraphrased — no quote available because the claim covers absence of code). `git log -S'top_files'` shows afa1c15a5 (2026-11-03, "the import walk reads plain @path imports only") removed it. That commit's body lists "Removed: the outside seeds, …", whose top-level listing was this function's caller.

The description is right for d2dc88c9, whose message says "runs it up to three times" and "Only a listing that completes without any error is used". RD:110 also lists this file as read, "Last verified: 2026-12-23".

Precise version: "`top_files`, added in d2dc88c9 and removed with its caller in afa1c15a5, met the same race…". The repo has a past reviewed answer, not a live mechanism being reused.

**Evidence:** commits d2dc88c9 and afa1c15a5; `docs/working/research-2026-12-23-health-check-missing-tools.md:22`

---

## Claim 2: "`rg 'health-check\.sh'` over the repo, dot files included, finds these callers: `skills/dev-cycle/SKILL.md` and `workflows/pr-prep.md` …, and the two bats suites"

**Location:** `docs/working/research-2026-12-23-health-check-missing-tools.md:79`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the reviewer relying on "nobody runs it without the tools"
**Scope:** Covers callers in tracked files outside dated records; does not establish what people run by hand on a host.

The list omits one runnable instruction, `guides/subtraction-checklist.md:45`: `bash scripts/health-check.sh 2>&1 | grep -A2 'Workflow complexity'`. Line 146 of the same guide repeats it: "run scripts/health-check.sh, note complexity warnings". Nothing ties that guide to the devcontainer.

The conclusion "Nobody found" still holds, because the guide does not say the tools may be absent. The other parts hold:
- The Dockerfile installs `bats` (`:42`) and `shellcheck` (`:45`).
- There is no CI configuration.
- `health-check-lock.bats` builds a throwaway repo and never asserts exit 0. It asserts 1, 75 or `-ne 75`.

Precise version: add `guides/subtraction-checklist.md` to the list.

**Evidence:** `guides/subtraction-checklist.md:45`, `guides/subtraction-checklist.md:146`, `skills/dev-cycle/SKILL.md:496`, `workflows/pr-prep.md:315`, `devcontainer-config/Dockerfile:42-45`, `test/scripts/health-check-lock.bats:14-52`

---

## Claim 3: "checks 1 and 4 find their directories with shell globs, which skip an unreadable one without a word. The same gap as the lint's"

**Location:** `docs/working/research-2026-12-23-health-check-missing-tools.md:121` (also table rows `:65`, `:68`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the dev cycle, which would file this as a follow-up
**Scope:** Covers modes 000, 444 and 311 on one skill directory and one `test/skills/` directory; does not establish behaviour for an unreadable file inside a readable directory.

Each check does skip silently. With mode 000, check 1 printed "✓ 1 skill(s) checked" of 2, and check 4 passed only `foo`; both gave `FAIL=0` (E2).

It is no longer the same gap for the run as a whole. This branch's check 6 walks the same directories and fails: `find: ‘…/q/skills/bad’: Permission denied`, `FAIL=1` (E2). What remains is narrow: a skill directory with read but no search permission (444) that holds no subdirectory. There check 1 skips the skill and check 6 gives `FAIL=0`. A directory with search but no read permission (311) is not skipped by checks 1 and 4 at all.

Precise version: "…skip one they cannot search without a word; check 6 now fails the run for most such directories, except one with read but no search permission and no subdirectory."

**Evidence:** `F/p2.log`, `scripts/health-check.sh:327-373`

---

## Claim 4: "14 questions doc … No: `questions.sh check` fails when a file is missing"

**Location:** `docs/working/research-2026-12-23-health-check-missing-tools.md:72`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a reader using the table to decide check 14 needs nothing
**Scope:** Covers each of the three docs missing in turn; does not establish handling of unreadable files.

A missing `questions.md` or `questions-archive.md` gives `✗ missing: …` and `FAIL=1`. A missing `watching.md` passes with "✓ questions: structure valid, indexes current" and `FAIL=0` (E2). That is by design: "The watching file is optional (no file, no entry to check)" (`scripts/questions.sh:386`).

Precise version: "fails when the live or archive file is missing; the watching file is optional".

**Evidence:** `F/p2.log`, `scripts/questions.sh:386-393`

---

## Claim 5: check 8's wiring half "never fails a run" / "7, 8's wiring half, 9, 11, 12, 13 | no, only warn"

**Location:** `scripts/health-check.sh:13-14`; `docs/working/research-2026-12-23-health-check-missing-tools.md:73`
**Type:** Error-handling / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** someone reading a run that stopped in check 8
**Scope:** Covers the no-jq path, a malformed `hooks/wiring.json`, and the absence of `fail` calls in the listed checks; does not establish that no other command in them can trip errexit, or that check 5's suites pass without jq.

Without jq the header is right: "⚠ jq not found — skipping wiring comparison", `FAIL=0`, exit 0 (E2). None of the listed checks calls `fail` (paraphrased — no quote available because the claim covers absence of code).

The unconditional reading has one exception. With jq present and `hooks/wiring.json` not valid JSON, `want_deny=$(jq -r '.permissions.deny // [] | length' "$wiring")` (`:718`) fails under `set -euo pipefail`. The shell exited 4 before `FAIL=` was printed (E2). A run would stop there, non-zero and with no summary: closed, but not "only warn".

Precise version: "it calls no `fail`; only an unparseable wiring.json stops the run".

**Evidence:** `F/p2.log`, `scripts/health-check.sh:718`

---

## Claim 6: "Only the first kind fails every try"

**Location:** `scripts/health-check.sh:530-531` (RD:52 has the qualified form)
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a maintainer triaging "could not list every shell file"
**Scope:** Covers one directory deleted once, and a different directory deleted on each try; does not establish how likely the latter is under real load.

A single deleted directory fails one try and the next succeeds (E3, the race test). When a different directory was deleted on each of the three tries, all three failed and the gate reported `FAIL=1`, naming `…/q/d3: No such file or directory` (E2). RD:52 already says so: "What it can get wrong is a listing in which something vanishes three times running, which fails the check".

Precise version: "An unreadable directory fails every try; a deleted one fails again only if another vanishes during the next try."

**Evidence:** `F/p2.log`, `F/p3.log`, `scripts/health-check.sh:529-538`

---

## Claim 7: "A directory with read but no search permission lists its files without an error. `shellcheck` then exits 2 on each, as it does for a deleted file, and `[[ -e ]]` is false for both. Only the error text of `stat` tells them apart."

**Location:** `docs/working/research-2026-12-23-health-check-missing-tools.md:28`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a maintainer tempted to simplify the `stat` test
**Scope:** Covers findutils 4.9.0 and the installed shellcheck on this filesystem; does not establish filesystems whose directory entries carry no file type.

The first three parts are confirmed in E1:
- find returned rc 0 and listed the file.
- shellcheck exited 2 for both the unsearchable and the deleted file.
- `[[ -e ]]` was false for the unsearchable file.

`stat` said "Permission denied" for one and "No such file or directory" for the other.

Two parts are too strong. "Only": shellcheck's own message also differs ("permission denied" against "does not exist"), though the gate discards it with `2>/dev/null`. "Without an error" holds only when the directory has no subdirectory; with one, find reports `‘a/dirsub/s’: Permission denied`, rc 1.

**Evidence:** `F/p1.log`, `scripts/health-check.sh:555`, `scripts/health-check.sh:576-582`

---

## Claim 8: "A run without bats or shellcheck, or with a directory find could not read, warned or said nothing and could end "All checks passed.". … The listing is tried three times"

**Location:** commit d419440c, message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a reader of `git log`
**Scope:** Covers the old script's check 5 and 6 behaviour and the new retry loop; does not establish a full old run ending "All checks passed.", which was read from `main`, not run.

The old script passed with an unreadable directory (`FAIL=0`, E4). It was not silent, though: find's own `find: ‘…/q/locked’: Permission denied` reached stderr, twice. The script itself added nothing. The listing is tried *up to* three times: `then listed=$try; break; fi`.

The message's other statements are Verified:
- Each of the three cases now fails and names what was not checked.
- find no longer enters the skipped directories.
- Checks 2, 4 and 8 fail when they find nothing to check.
- A file deleted between the listing and its lint is now a warning; in E4 the old script printed `✗ a.sh`, `FAIL=1`.

**Evidence:** `F/p4.log`, `F/p3.log`, `scripts/health-check.sh:532-534`

---

# Verified claims

All have Confidence High.

## Claim 9: header "Missing tools: without bats … or shellcheck … the run fails and says what went unchecked; so does a directory check 6 cannot read … HEALTH_CHECK_SKIP_BATS=1 only warns"
**Location:** `scripts/health-check.sh:11-13` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** someone running the script on a host
**Scope:** Covers each check setting `FAIL=1` with its message, and `main` ending `exit "$FAIL"`; does not establish a full end-to-end run. An unreadable directory inside the five skipped ones does not fail, by design.
**Evidence:** `F/p3.log` (new tests 15, 28, 29), `F/p2.log`

## Claim 10: header "shellcheck passes on all .sh/.bash/.bats files"
**Location:** `scripts/health-check.sh:60` · **Type:** Configuration · **Verdict:** Verified · **Verification mode:** static · **Legibility-target:** header readers
**Scope:** Covers the three name patterns; does not mention the five skipped directories.
**Evidence:** `scripts/health-check.sh:483-488`

## Claim 11: `_list_shell_files`: "NUL-separated, .bats last … Non-zero when either find reported an error"
**Location:** `scripts/health-check.sh:481-482` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** maintainers
**Scope:** Covers `|| rc=1` on both finds and the output order; does not establish the case where writing the output fails.
**Evidence:** `F/p1.log`, `F/p2.log`, `scripts/health-check.sh:483-488`

## Claim 12: "find never enters a pruned directory, so nothing unreadable or short-lived in one can fail the listing"
**Location:** `scripts/health-check.sh:516-517` (and RD:56) · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** maintainers
**Scope:** Covers contents of the five directories, and those directories themselves at mode 000 (new listing: rc 0, no error lines; old: 4 error lines); does not establish the skipped directory itself being deleted mid-walk.
**Evidence:** `F/p1.log` ("pruned-000"), `F/p3.log` test 29

## Claim 13: "find fails on a directory it cannot read, and also on one another session deletes during the walk"
**Location:** `scripts/health-check.sh:529-530`; RD:27 · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** maintainers
**Scope:** Covers exit 1 and both messages on findutils 4.9.0, and that `-ignore_readdir_race` leaves the deleted-directory case at rc 1, for deletion before entry and for a sibling deleted before its stat; does not establish other findutils versions.
**Evidence:** `F/p1.log`

## Claim 14: "stat, not -e: a file behind a permission error still exists, and fails"; "2: it could not read the file"
**Location:** `scripts/health-check.sh:576-577` · **Type:** Error-handling · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** maintainers
**Scope:** Covers the commands' behaviour and the `case` branch as read; does not establish an end-to-end gate run on a read-but-not-search directory. The bats case uses a readable file whose stub exits 2, so it would also pass with `-e`.
**Evidence:** `F/p1.log`, `F/p3.log` test 31

## Claim 15: "`rm -rf` removes an empty directory of mode 000, but not one with files in it"; the matching bats comment
**Location:** RD:29; `test/scripts/health-check.bats:596-597` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** test maintainers
**Scope:** Covers rc 0 when empty and rc 1 when not, as non-root; also that find fails on an empty locked directory.
**Evidence:** `F/p1.log`

## Claim 16: "What exists" and "Invariants"
**Location:** RD:10-18 · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** reviewers
**Scope:** Covers the old warn-and-return, the status lost through process substitution, old find walking into the skipped directories, and SKIP_BATS still only warning. The gate 5 tests deliberately unset SKIP_BATS for their own calls.
**Evidence:** `F/p1.log`, `F/p3.log`, `F/old.sh`, `test/scripts/health-check.bats:19`

## Claim 17: FP-147, FP-174 and FP-190 summaries, and the grep that finds them
**Location:** RD:33-37 · **Type:** Reference · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** reviewers
**Scope:** Covers that the grep returns all three and each summary matches its entry; also that a failed listing sets a failure without depending on error text. FP-174's ref is d2dc88c9, the code Claim 1 says is gone.
**Evidence:** `docs/failure-patterns.md:289`, `docs/failure-patterns.md:316`, `docs/failure-patterns.md:332`, `scripts/health-check.sh:535-538`

## Claim 18: option 2 "d2dc88c9 rejected it for that"; option 3 "Does not cover directories"
**Location:** RD:46-47 · **Type:** Reference · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** reviewers
**Scope:** Covers the commit's words ("parsing is locale- and quoting-dependent") and the race flag; does not assess the choice, or options 4 to 6.
**Evidence:** commit d2dc88c9, `F/p1.log`

## Claim 19: checks table, rows 2, 3, 5, 6 and 8, and the "no skills" and "no fixtures" halves of rows 1 and 4
**Location:** RD:65-71 · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** reviewers
**Scope:** Covers "can fail", whether the gap existed, and the fix. For check 4 "nothing" means no `fixtures/` directory; empty `fixtures/` directories also end non-zero, but with verdict files holding no keys check 4 exits 1 without a message.
**Evidence:** `F/p2.log`, `F/p3.log`, `scripts/health-check.sh:245-373`

## Claim 20: "without `flock` the script exits 127 with bash's "command not found", having checked nothing"
**Location:** RD:75 (tagged inferred) · **Type:** Error-handling · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** reviewers
**Scope:** Covers a run inside a git repository without `HEALTH_CHECK_LOCK_HELD=1`: "line 1137: flock: command not found", exit 127. Outside a repository, or with the variable set, flock is never called and the checks run.
**Evidence:** `F/p2.log`

## Claim 21: "Same files": outputs identical, order included, 402 and 438 files
**Location:** RD:97 (and RD:16) · **Type:** Invariant · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** reviewers
**Scope:** Covers the two listings compared with `cmp`: 402 in this worktree and 438 in /workspace, both the same. Also the same for `.git` as a file, skipped names that are symlinks or plain files, same-named nested directories, a newline in a name, a root with brackets, a root under `.claude/`, a symlinked root and skipped directories at mode 000. The old find expression was retyped in the probe; the new function was taken from the script.
**Evidence:** `F/p1.log`

## Claim 22: "Six new cases. Five fail on the old script. The sixth … passes on both"
**Location:** RD:101 · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** reviewers
**Scope:** Covers 45 to 51 tests; tests 15, 28, 29, 30 and 32 fail on the old script, 31 passes on both, and all six pass on the new one. Each old-script failure is at an assertion about the new message.
**Evidence:** `F/p3.log`

## Claim 23: new bats test names and comments
**Location:** `test/scripts/health-check.bats:283-284`, `:382`, `:587`, `:598`, `:613-617`, `:632`, `:640` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Legibility-target:** test maintainers
**Scope:** Covers each name against its assertions, and that the shim deletes `doomed/` before find enters it (first logged status is 1). In the "gates 2, 4 and 8" test, gate 2 means one file with no references, not all three.
**Evidence:** `F/p3.log`, `F/p1.log`

## Claim 24: "No guide says a missing tool is skipped"; the roadmap item exists; not an enforcement file
**Location:** RD:93, RD:119-120 · **Type:** Reference · **Verdict:** Verified · **Verification mode:** static · **Legibility-target:** the dev cycle
**Scope:** Covers guides, workflows, skills, the instruction files, README, `docs/*.md` and `docs/decisions` for both names within 80 characters of "missing", "not installed", "skip" or "absent". The only hits are roadmap lines 50 and 56. Differently worded statements are not ruled out.
**Evidence:** `docs/roadmap.md:56`, `hooks/live-verify-gate.sh:116`, `hooks/live-verify-gate.sh:124`

## Claim 25: commit f9051aae "Row A13 of the parallel-lint build's rubric asked for this at the next header edit"
**Location:** commit f9051aae · **Type:** Reference · **Verdict:** Verified · **Verification mode:** static · **Legibility-target:** `git log` readers
**Scope:** Covers A13's text ("it also lints .bats … Revisit when the header list is next edited") and the one-line diff.
**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-parallel-shellcheck.md:35`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 1** (`docs/working/research-2026-12-23-health-check-missing-tools.md:22`, `:52`): `top_files` was removed on 2026-11-03 by afa1c15a5. Say it is past prior art, and reword "the repo's reviewed answer".

### Mostly Accurate
- **Claim 2** (RD:79): the caller list omits `guides/subtraction-checklist.md:45`.
- **Claim 3** (RD:121, rows `:65` and `:68`): check 6 now fails the run for most directories checks 1 and 4 skip. The follow-up is nearly moot.
- **Claim 4** (RD:72): a missing `watching.md` passes.
- **Claim 5** (`scripts/health-check.sh:14`, RD:73): a malformed `hooks/wiring.json` aborts the run in check 8's wiring half.
- **Claim 6** (`scripts/health-check.sh:530`): a different directory vanishing on each try also fails all three.
- **Claim 7** (RD:28): "only" and "without an error" each need a qualifier.
- **Claim 8** (commit d419440c): find's own error did reach stderr before. The listing is tried *up to* three times.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion (restated):** a code-fact-check-format report on the branch, returned in this message.
- **Answered:** all six areas in the brief. The code comments, new tests and "same files" claim hold; the one stale claim is in the research doc.
- **Out of scope:** code quality and design; a full `scripts/health-check.sh` or `run-tests.sh` run (ruled out by the ground rules), so "All checks passed." end to end was read, not run.
- **Escalate:** nothing blocks the merge on factual grounds. Claim 1 is worth fixing first, because the S3 argument for option 1 leans on it. Claim 3 matters before the follow-up is filed.
- **Process note:** one probe command was refused by a write guard because it created a scratch settings file. I rewrote the probe to create none. No checkout was changed and no process was left running.
