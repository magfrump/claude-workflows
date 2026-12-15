# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases (claude-workflows)
**Scope:** full branch `git diff main...HEAD` (research/edit-deny-untested-cases): the research doc, `runs/edit-deny-probe-2026-12-15/{harness,results}/*.txt`, and the commit messages; `docs/reviews/` excluded (the loop's own records)
**Checked:** 2026-12-15
**Commit:** 47f4152d
**Replication:** k=3
**Total claims checked:** 12 merged clusters reported below (r1 43, r2 50, r3 50 verdict blocks; every cluster not listed was Verified by every replicate that surfaced it)
**Summary:** 1 incorrect, 8 mostly accurate, 3 unverifiable; all other clusters verified

Pass 3 of 3 (final confirming pass). Merged by the orchestrator from `code-fact-check-report-r1-…`, `-r2-…` and `-r3-2026-12-15-edit-deny-untested-cases.md` (all `Commit: 47f4152d`), most severe verdict wins, annotations by union. Pass 2's merged report is in commit 47f4152d.

---

## Claim 1: Limits "the guard settles a HARD path before it reads taint state, so no HARD-tier result depends on it"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `main()`'s order and the HARD branches' use of `tainted`. Does not establish how often the taint check errors on a real host.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "`main()` reads `(TAINT_DIR / sid).exists()` at `hooks/guard-trusted-writes.py:528` on every call and classifies at `:568`; the HARD branches (`:569-604`) never use `tainted`." · r2: "executed: with an unsearchable taint dir the guard exits 1 with `PermissionError` before its HARD deny (installed and bare layouts), so 'no HARD-tier result depends on it' needs 'unless that check errors'; on the bare-host gap that removes the only gate." · r1: "every guard call, HARD ones included, touches the host's `/tmp/cc-web-taint`."

**Evidence:** `hooks/guard-trusted-writes.py:528`, `:568`

---

## Claim 2: Summary "refused every … call that names one of the guard's HARD-tier files, by every spelling tried"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`, `:160`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bare-layout calls.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "the sentence's parenthesis names only the symlink-refusal exception; the bare checkout path, a guard HARD file, was not refused (`run-all.txt:518`, `:632`); the next paragraph states it." · r3: "`:160` likewise: native deny does not refuse `cfg-link/hooks/x.sh` in bare; the symlink-write check does."

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt`

---

## Claim 3: guard line refs `:197`, `:203-208` for the unprobed linked layouts

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Line ranges only.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "settings targets are added at `:209`." · r3: "`:197-198`."

**Evidence:** `hooks/guard-trusted-writes.py:197-209`

---

## Claim 4: "the committed lines are cut at 220 characters before the target"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:158`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The seven refusal lines.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2+r3: "cut partway into the target path (the raw `/tmp/claude-10` prefix is kept), not before it."

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt`

---

## Claim 5: `hooks/../skills/s/SKILL.md` "folds onto an ordinary path"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:184`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Guard classification of the folded path.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2+r3: "folds onto a SOFT skills path (`_is_soft_parts`, `:280-281`); the guard defers on the folded form and denies the raw `..` form."

**Evidence:** `hooks/guard-trusted-writes.py:273-285`

---

## Claim 6: Q-476's "Read line names only the re-test's harness"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:185`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** `docs/working/watching.md` on main.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "names three research docs and a roadmap idea; this unit's harness is not among them, which is the point that stands."

**Evidence:** `git show main:docs/working/watching.md` (Q-476)

---

## Claim 7: N12 cite `hooks/guard-trusted-writes.py:210-215`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:190`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Line range.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "`:210-215` is mostly the comment; the per-entry check is `:211-228`/`:219-228`, used at `:420-422`."

**Evidence:** `hooks/guard-trusted-writes.py:210-228`, `:420-422`

---

## Claim 8: E2 block labelled "abridged"

**Location:** research doc, E2 section
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Formatting.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** r3: "reordered as well as abridged."

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt` (`== e2-ask`)

---

## Claim 9: harness header comments (`run-all.sh.txt` omits E4; `run-probe.sh.txt:14-16` omits `QPP_MODE`, `QPP_TTY`) and commit-message history (83169c97's one-call gap as Claim 2; 368b6af2 calls pass 2 "final")

**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt`, `run-probe.sh.txt:14-16`; commits 83169c97, 368b6af2
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Header comments and merged-history wording.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (commit) · r2=Mostly accurate (headers) · r3=Mostly accurate (header, commit)
**Replicate annotations:** r2+r3: "for the record only; the harness is kept as it ran and the doc discloses the `run-probe.sh` gap."

**Evidence:** harness headers; `git log main..HEAD`

---

## Claim 10: passes 1-6 history and "under a minute"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Only pass 7 is stored.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/`

---

## Claim 11: Gotchas on Edit's trailing-whitespace strip and the pty smoke test

**Location:** research doc, Gotchas
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Needs pass 1 output or a live session.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none

**Evidence:** none committed

---

## Claim 12: interactive steps 4-7 end to end

**Location:** research doc, "What only an interactive run can show"
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Steps 1-3 executed by all three replicates; 4-7 need the TUI.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1: "expected outcomes consistent with the headless results."

**Evidence:** replicate scratch logs

---

## Escalations

- `research…md:68` (r2) → orchestrator / security-reviewer: a taint-check error leaves the guard with no decision, which on the bare-host gap removes the only gate. Routed into the security critic's prompt this pass.

## Verdict stability

12 clusters: 8 agreed across all replicates that reported them (Claims 2, 3, 6, 7, 8 single-replicate, 10, 11, 12), 4 disagreed (Claims 1, 4, 5, 9 by subject split). Agreement 8/12 (67%) on reported clusters. All three replicates verified the summary table, every E1-E3 cell, the guard column (by running the guard on folded and raw paths), the counts, the orphan paths and Appendix A identity.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report at that path, structured per the code-fact-check skill.
- Answered: yes; merged three replicates most-severe-wins.
- Out of scope: running interactive steps 4-7.
- Escalate: Claim 1 to the doc fix round and the security critic.
