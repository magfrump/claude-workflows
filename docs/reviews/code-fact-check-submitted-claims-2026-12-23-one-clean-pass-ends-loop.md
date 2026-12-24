# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-23-one-clean-pass-ends-loop`)
**Commit:** dd2a8ba3
**Scope:** the six claims marked `route: code-fact-check` in `docs/reviews/security-review-2026-12-23-one-clean-pass-ends-loop.md`, checked against the files as committed at dd2a8ba3 (merge base with main: 39a21299)
**Checked:** 2026-12-23
**Total claims checked:** 6
**Summary:** 4 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`. Paths and line numbers are those of dd2a8ba3. `<scratch>` is `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/sc3`, which holds the raw output of the executed checks. It is not permanent, so the output that matters is also quoted here.

---

## Submitted Claims

## Claim 1: "As worded, none of exits 1 to 3 accepts a loop that fixed a Must Fix or Must Address finding after a pass that was not its last allowed one."

**Submitted by:** security-reviewer
**Location:** `workflows/review-fix-loop.md:63-69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the written rule that such a loop cannot exit at the pass whose findings it fixed; does not establish that the loop can never exit (after one more clean pass, exit 1 accepts it, as intended), that fixes to Consider items or a split's cut need another pass, or that a running loop obeys the text.

The natural reading is "exit without a further pass", and the text refuses that. The limit is stated once, above the list:

> `A pass after which a Must Fix or Must Address finding was fixed is followed by another pass, unless it was the last.` (`workflows/review-fix-loop.md:63`)

The list then opens `Within those limits, exit the loop at the end of any iteration where:` (`workflows/review-fix-loop.md:65`), so the limit binds all three exits.

Attempts to refute it:

- **"The last" read as "the last one run".** The sentence before defines it: `the last pass (the third, or the last of a granted bound)` (`workflows/review-fix-loop.md:63`). Pass 3 of a granted five is therefore not the last.
- **Exit 2 after a mix of fixes and acknowledgements.** The limit quoted above applies as soon as one such finding was fixed, whatever happened to the others.
- **Exit 3 on an early pass.** It opens `The last pass raised Must Fix or Must Address findings` (`workflows/review-fix-loop.md:69`), so it cannot hold earlier.
- **The send-back exemption** (`workflows/review-fix-loop.md:32-47`) goes to Phase 2 without a counted pass, but it is not one of exits 1 to 3, and it exits 0 only when nothing outside `docs/` changed beyond what the default branch brought in (paraphrased — no quote available because the condition is a ten-line shell block).

Read with no context, the sentence would also deny that an ordinary loop (fix after pass 1, clean pass 2) can end. If it is reused, "accepts, without another pass, a loop that..." is tighter.

**Evidence:** `workflows/review-fix-loop.md:32-47`, `workflows/review-fix-loop.md:61-73`, `workflows/pr-prep.md:235-255`

---

## Claim 2: "Under exits 1 to 3 and the rubric's status words, a red is closed by a fix, a tracked split, a carry to a newer rubric where it stays open, or the owner's `Q-NNN`."

**Submitted by:** security-reviewer
**Location:** `workflows/review-fix-loop.md:67-69`; `skills/code-review/references/rubric.md:226-240`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the written ways to close a red row and how `rubric_parse` classes each; does not establish that a finding matched to an old `Won't-Fix` override-log row ever becomes a red, that a cited `Q-NNN` is about that red, or that any merge is refused (the parser is advisory).

The list of four ways is right. The qualifier "where it stays open" is not what the text says.

**The four ways hold.** ``A 🔴 closed by anything but `Fixed`, `Split` or `Carried` needs the owner's `Q-NNN` `` (`skills/code-review/references/rubric.md:237`), and any other first word `reads as open` (`skills/code-review/references/rubric.md:223`). Exit 2 agrees: ``A 🔴 never ships open: one closed by waiver or deferral cites the owner's answer (`Q-NNN`) in its Status cell, never an agent's own call`` (`workflows/review-fix-loop.md:68`).

**The qualifier does not.** A carried red may be recorded as already closed in the newer rubric:

- `It lists every such row by its old ID, either carried (with its ID in the new tables) or closed with a reason.` (`workflows/review-fix-loop.md:49`)
- ``It holds one row for every 🔴/🟡 row the branch's previous rubric file leaves open; that file's rows then read `Carried`.`` (`skills/code-review/references/rubric.md:246-247`)
- `` `Now` is a row ID in this file's tables or a [status word](#status-words) that closes it. `` (`skills/code-review/references/rubric.md:260`)

The old row thus reads `Carried` even when the new table closes it. For a red, that closing word must still meet line 237 of the rubric reference, so no fifth way opens. The text also does not say that a carried red keeps its tier in the new file (paraphrased — no quote available because the claim covers absence of text). The parser covers that case: `a red carried to an amber row is read on its own, as a red, so the amber's closure never stands in for it` (`scripts/lib/rubric-check.sh:60-61`).

**Precise version:** "...a carry to a newer rubric, which gives it a row there or a status word that closes it, ...".

**The parser, which the critic did not read.** It is stricter than the table on splits and carries, because every red that is not fixed goes through this line:

```perl
# scripts/lib/rubric-check.sh:138
return ($qids ne "-" ? "qref" : "open", $qids) if $tier eq "red";
```

(excerpt ends :138; enclosing `classify` continues to :143 — read)

Sample rows run through `rubric_parse` gave:

| Red row's Status / Author note | Class |
|---|---|
| `Fixed` | fixed |
| `Split` / roadmap item; `Carried` / new file and row | open |
| `Waived` / `Q-001` | qref (closed only once that entry is answered) |
| `Waived` / override-log row; `Deferred` / revisit trigger; `Acknowledged` / TODO; `Accepted-immutable`; `Withdrawn` | open |
| `Open` / `see Q-001` | qref |
| `superseded by R1`, R1 a fixed red | fixed |
| `superseded by A1`, A1 a fixed amber | open |

It is looser than the table in two places. A red marked `Open` that mentions an answered `Q-NNN` counts as closed. And `superseded by` a closed red row takes that row's class, though "superseded" is not a status word; the parser's header documents this one (`scripts/lib/rubric-check.sh:95-98`). Neither lets a red close on an agent's bare word. The parser is also ``Advisory: its "rubric BRIEF: ..." lines never change a verdict or an exit code`` (`scripts/lib/rubric-check.sh:4-5`).

**One path beside the claim.** A finding that matches a `Won't-Fix` or `Accepted-immutable` override-log row `does **not** enter the Must Fix / Must Address / Consider triage` (`workflows/review-fix-loop.md:243`) and `does **not** block exit from the loop` (`workflows/review-fix-loop.md:249`). It never becomes a red row, so the claim stands, but that filter asks for no `Q-NNN`. This diff does not change it.

Execution: cwd `<scratch>/tree` (a `git archive` copy of dd2a8ba3); `timeout 20 bash -c '. scripts/lib/rubric-check.sh; rubric_parse "$1"' _ <sample>` on two samples (`<scratch>/r.md`, `<scratch>/r2.md`); exit 0 both times; 2026-12-23T14:38:41-08:00 and 14:38:52-08:00. The answer lookup in `rubric_lines` was read, not run.

**Evidence:** `workflows/review-fix-loop.md:49`, `workflows/review-fix-loop.md:67-69`, `workflows/review-fix-loop.md:237-249`, `skills/code-review/references/rubric.md:219-260`, `scripts/lib/rubric-check.sh:1-231`, `scripts/lib/rubric-check.sh:318-339`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/sc3/parse.log`

---

## Claim 3: "After a loop ends on exit 3, a later `--loop-pass` run on the same rubric takes a range that includes the unread fixes."

**Submitted by:** security-reviewer
**Location:** `skills/code-review/SKILL.md:112-133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the first later `--loop-pass` run, given committed fixes, the rubric's own stamp and none of the scope flags (`--range`, `--files`, `--pr`, `--staged`); does not establish that such a run ever happens, or that an agent computes the range as written.

An exit 3 pass raised findings, so it is not the clean one that closes the rubric: ``when it is clean, it adds `Loop closed at <reviewed HEAD sha>` under the rubric's `Commit:` line`` (`skills/code-review/SKILL.md:129-130`). Its stamp predates the fixes: ``Each pass rewrites the rubric's `Commit:` line to the HEAD it reviewed`` (`skills/code-review/SKILL.md:130-131`). The next run then falls in this case:

> ``If that file exists, its stamp is an ancestor of HEAD (`git merge-base --is-ancestor <sha> HEAD`) and differs from HEAD, the scope is `<sha>..HEAD` `` (`skills/code-review/SKILL.md:119-121`)

That range starts before the fixes and ends after them.

Attempts to refute it:

- **The stamp is missing, or is no ancestor after a rebase.** The rule is `use full-branch scope` (`skills/code-review/SKILL.md:123`), which holds the fixes too while the branch is unmerged.
- **The loop writes `Loop closed at` anyway** (the case the critic left open). The rule is again `use full-branch scope` (`skills/code-review/SKILL.md:124-125`), with the same result while the branch is unmerged. Once it has landed, `main...HEAD` would no longer show the fixes, but the loop must first break the rule on lines 129-130.
- **A new dated file.** ``the new file copies the `Commit:` stamp and any marker line from the previous one`` (`skills/code-review/references/rubric.md:19`), so the start point carries over.

**Evidence:** `skills/code-review/SKILL.md:112-133`, `skills/code-review/references/rubric.md:15-30`, `workflows/review-fix-loop.md:63`, `workflows/review-fix-loop.md:69`

---

## Claim 4: "The diff changes nothing under `skills/`, `hooks/` or `scripts/`, nor `docs/constraints.md`, so H1 is not engaged."

**Submitted by:** security-reviewer
**Location:** `docs/constraints.md:3`
**Type:** Configuration / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which paths `main...dd2a8ba3` changes and whether that alone settles H1; does not establish anything about the installed copies' contents or about later commits on the branch.

The first half is exact. `git diff --quiet main...dd2a8ba3 -- skills hooks scripts docs/constraints.md` exits 0, and the full name list holds only `docs/`, `guides/`, `workflows/`, the two deleted probes and one test file.

The "so" leaves out that test file. H1 names `test/` itself: ``Known interim exception (Q-149 [2]): the health check runs the change's own `scripts/` and `test/` `` (`docs/constraints.md:3`), and the diff modifies `test/skills/review-fix-discipline.bats`. The four paths checked therefore do not settle H1 alone.

The practical conclusion stands:

- The test edit falls under the exception H1 already grants.
- No changed path matches the repo's list of gate code, `^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$` (`scripts/lib/dev-cycle-read.sh:1064`).
- The changed `workflows/` text is prose, and in this sandbox sessions read it from an installed copy that is root-owned and read-only (paraphrased — no quote available because this is directory structure, not a snippet).

**Precise version:** "The diff changes no gate or reviewer code. It does change one test, which the health check runs from the change's own tree under H1's stated interim exception."

Execution: cwd the worktree root; the command above, exit 0; then `git diff --name-status main...dd2a8ba3`, exit 0; 2026-12-23T14:38:27-08:00.

**Evidence:** `docs/constraints.md:3-4`, `scripts/lib/dev-cycle-read.sh:1055-1064`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/sc3/git.log`

---

## Claim 5: "No tracked file outside `docs/` names either deleted probe script."

**Submitted by:** security-reviewer
**Location:** `.apir5-probe.sh`, `.apir5-probe2.sh` (deleted)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers literal mentions in files tracked at dd2a8ba3; does not establish that no untracked or host-side file, or name built at run time, refers to them.

`git grep -ln apir5 dd2a8ba3 -- . ':!docs'` prints nothing and exits 1 (no match). The search term is shorter than either name, so it would also catch partial mentions. As a control, the same search on `main`, ignoring case, finds only the two scripts themselves, so no other tracked file outside `docs/` named them before the deletion either.

Execution: cwd the worktree root; exit 1 at dd2a8ba3, exit 0 for the control; 2026-12-23T14:38:27-08:00.

**Evidence:** `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/sc3/git.log`

---

## Claim 6: "The pinned wording is present at this commit."

**Submitted by:** security-reviewer
**Location:** `test/skills/review-fix-discipline.bats`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten tests of this one file against a clean copy of dd2a8ba3, unconfined; does not establish that every exit rule is pinned, or that the wider suite passes.

The worktree was being edited, so the test ran on a `git archive` copy of the commit. All ten tests pass (`1..10`, `ok 1` to `ok 10`).

The gap the critic names is real. Exit 3's condition, `each of them is now fixed, and none from an earlier pass is open` (`workflows/review-fix-loop.md:69`), appears in no pin. Neither does `Within those limits` (`workflows/review-fix-loop.md:65`), the words that make claim 1's rule bind the list. (Both absences: paraphrased — no quote available because `grep` found no match in the test file.)

Execution: cwd `<scratch>/tree`; `timeout 300 scripts/run-tests.sh test/skills/review-fix-discipline.bats`; exit 0; 2026-12-23T14:38:32-08:00.

**Evidence:** `test/skills/review-fix-discipline.bats:86-134`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/sc3/bats.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 2** (`skills/code-review/references/rubric.md:246-260`): "where it stays open" is too narrow; the newer rubric may instead record the carried red with a status word that closes it. No fifth way to close a red follows.
- **Claim 4** (`docs/constraints.md:3`): the paths are right, but "so H1 is not engaged" passes over the changed bats file, which falls under H1's stated interim exception.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** this report, in the code-fact-check format, with `**Commit:** dd2a8ba3` in the header and one `## Claim N:` section per submitted claim.
- **Answered:** all six claims, including two points the critic left unchecked: the parser in `scripts/lib/rubric-check.sh` (claim 2) and a `Loop closed at` line written after exit 3 (claim 3).
- **Out of scope:** the review's findings, its other statements, and edits made after dd2a8ba3.
- **Escalate:** nothing. Both Mostly accurate verdicts concern the review's wording and point to no defect in the branch.
- **Decisions I made:** kept each claim as one section, so claim 4 takes the verdict of its weaker half. Read claim 1 as "without another pass". Left the execution logs in the scratch directory, since the brief allows no other file in the worktree.
