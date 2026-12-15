# Code Fact-Check Report

**Commit:** fe2dd03c
**Replication:** k=3
**Repository:** claude-workflows
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at fe2dd03c (17 files) plus the branch's commit messages; final confirming pass, merged most-severe-wins from `-r1.md`, `-r2.md`, `-r3.md`
**Checked:** 2026-12-15
**Total claims checked:** 37
**Summary:** 31 verified, 2 mostly accurate, 3 stale, 0 incorrect, 1 unverifiable

Merged by the orchestrator (mechanical collation; evidence and probes are in the replicate reports). No claim is Incorrect.

## Claim 1: "For an open entry a file answers, `--check-answer` prints the same `keep ID from PATH:LINE` with or without a caveat"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Stale (claim 1) · single-replicate detection
**Replicate annotations:** none

True for a line of the entry's own (`Q-NNN:`). Since the merge brought main's range-line reader, a range line with text after its option, or a text line under it, prints a skip (row 23, `scripts/lib/dev-cycle-read.sh:1610-1631`); r3's probe: `Q-001..002: [1] but revert it` against an open entry printed `skip Q-001: ..., a range line, answers with something other than one plain option ...`. Safe direction: a skip refuses.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 2: "A later roadmap item has `check_answer` read a range line (`Q-A..B: [N]`) ... accepts a range line as that backing, which is that change's own job"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:307-309 (and the revisit trigger at :277)`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale (claim 1a) · r2=Stale (claim 4a) · r3=Stale (claim 2a)
**Replicate annotations:** r1+r2+r3: the account of where the two touch (claim below) still holds; only tense and the open conditionals are stale. r3: the :277 revisit trigger has not fired (no new printed shape for an answered entry).

The range-line reader is on main and in this branch through fe2dd03c (rows 23 to 25, changed row 20, tests t21/t22). Row 20 accepts a plain range line as backing (`dev-cycle-read.sh:1599-1600`, `:1621`); r1, r2 and r3 probes: an entry closed from `Q-001..002: [1]` prints `keep Q-001` and `--git-exec-baseline` writes.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:307-309 (and the revisit trigger at :277)`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 3: "The rule touches the reader lib at three points only ... a new printed shape for an answered entry ... refuses as a line in no known shape"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 1b) · r2=Verified (claim 4b) · r3=Verified (claim 2b)
**Replicate annotations:** none

Range lines add only skip shapes and no new printed shape for an answered entry; in 6 to 10 range-line histories per replicate, the baseline was written exactly when `--check-answer` printed `keep Q-001`.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 4: "the corpus ... 116 in all: 64 write, 39 decline and 13 refuse"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md (section 9)`
**Type:** Quantitative
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 2) · r2=Verified (claim 5) · r3=Verified (claim 3)
**Replicate annotations:** none

Instrumented copies of the corpus test printed NT=116 NW=64 ND=39 NR=13.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md (section 9)`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 5: "`--git-exec-baseline` writes the baseline only when `--check-answer` reads keep Q-NNN and the heading pins the current hash; one line, exit 0"

**Location:** `scripts/dev-cycle.sh (usage block)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 3) · r2=Verified (claim 7) · r3=Verified (claim 5)
**Replicate annotations:** none

Matches `ges_baseline` and the baseline-mode tests.

**Evidence:** `scripts/dev-cycle.sh (usage block)`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 6: "Read-only but for --git-exec-baseline: writes nothing to the repo"

**Location:** `scripts/lib/git-exec-state.sh (header)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 4) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

Temp files and directories only; the one write is the baseline in the common git dir.

**Evidence:** `scripts/lib/git-exec-state.sh (header)`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 7: "Caller: dev-cycle.sh after git_harden and resolve_main; uses check_answer, ANSWER_HEADING, answer_word and rawfile"

**Location:** `scripts/lib/git-exec-state.sh (header)`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 5) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

Call sites match.

**Evidence:** `scripts/lib/git-exec-state.sh (header)`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 8: "for every entry text and history, if ges_baseline writes the baseline, then check_answer on the same commit printed keep ID"

**Location:** `scripts/lib/git-exec-state.sh:113-116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 6) · r2=Verified (claim 13, compound) · r3=Verified (claim 8, compound)
**Replicate annotations:** none

Every arm but a bare `keep ID` returns before the write; t20 passes; range-line probes held.

**Evidence:** `scripts/lib/git-exec-state.sh:113-116`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 9: "the pattern of build-loop.sh's approval() without its answers-file acceptance ... a bare keep ID is an entry marked ANSWERED"

**Location:** `scripts/lib/git-exec-state.sh:116-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 7) · r2=Verified (claim 13, compound) · r3=Verified (claim 8, compound)
**Replicate annotations:** none

approval() takes `keep ID from PATH:LINE`; ges_baseline compares the line whole.

**Evidence:** `scripts/lib/git-exec-state.sh:116-118`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 10: ""seen" or prose is unrecognized, which declines"

**Location:** `scripts/lib/git-exec-state.sh:122`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (claim 8) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: holds only for an entry marked ANSWERED; for an open entry `seen` refuses (corpus case at `test/scripts/git-exec-state.bats:207`; a range-line probe). Never a write.

Mechanism right; the word 'declines' covers the closed case only.

**Evidence:** `scripts/lib/git-exec-state.sh:122`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 11: "ges_baseline output contract (baseline written / declined / changed again / refuse baseline)"

**Location:** `scripts/lib/git-exec-state.sh:126-129`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 9) · r2=Verified (claim 15) · r3=Verified (claim 10)
**Replicate annotations:** none

Each line shape is produced by the arm named.

**Evidence:** `scripts/lib/git-exec-state.sh:126-129`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 12: "The heading first, so another entry's answer is never read as a reading of this state"

**Location:** `scripts/lib/git-exec-state.sh (ges_baseline)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 10) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

Heading check precedes the word check.

**Evidence:** `scripts/lib/git-exec-state.sh (ges_baseline)`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 13: "answer_word (the reader lib) is the one classifier of an answers file's " from PATH:LINE" suffix"

**Location:** `scripts/lib/git-exec-state.sh (ges_baseline)`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 11) · r2=Verified (claim 14) · r3=Verified (claim 9)
**Replicate annotations:** none

Every caller in scripts/ goes through answer_word; no own glob.

**Evidence:** `scripts/lib/git-exec-state.sh (ges_baseline)`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 14: "answer_word LINE ID: the suffix dropped; any other line printed as it is"

**Location:** `scripts/lib/dev-cycle-read.sh (answer_word)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified (claim 12) · r3=— · single-replicate detection
**Replicate annotations:** none

Matches the function.

**Evidence:** `scripts/lib/dev-cycle-read.sh (answer_word)`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 15: "A bare keep/drop/done ID is an entry marked ANSWERED (row 22), and a line ends " from PATH:LINE" only when the entry is open (row 21)"

**Location:** `scripts/lib/dev-cycle-read.sh:1434-1437`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 12) · r2=Verified (claim 11) · r3=Verified (claim 7)
**Replicate annotations:** none

check_answer prints a non-skip line in two places only (`:1563`, `:1622`); range lines add skip shapes only.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1434-1437`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 16: "Contract table test columns after the merge, and each tN prefix starts exactly one @test title"

**Location:** `scripts/lib/dev-cycle-read.sh:1419-1461`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 13) · r2=Verified (claim 10) · r3=Verified (claim 6)
**Replicate annotations:** none

Contract-table bats case passes.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1419-1461`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 17: "a caller that reads it (build-loop.sh --approved, ges_baseline) calls check_answer in its own shell, its output to a file"

**Location:** `scripts/lib/dev-cycle-read.sh`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 14) · r2=Verified (claim 9) · r3=—
**Replicate annotations:** none

Both callers redirect to a file.

**Evidence:** `scripts/lib/dev-cycle-read.sh`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 18: "cc-exit-scan.sh and cc-gitdir.sh because section 7c sources them"

**Location:** `GATE_CODE comment`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 15) · r2=Verified (claim 8) · r3=—
**Replicate annotations:** none

ges_load sources both.

**Evidence:** `GATE_CODE comment`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 19: "lib/git-exec-state.sh is left out: dev-cycle.sh checks it (ges_ok) and it checks the scan (ges_load)"

**Location:** `scripts/d6.sh`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 16) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

· single-replicate detection

**Evidence:** `scripts/d6.sh`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 20: "mig record-7c-hash-line record 81cc4749eb504322"

**Location:** `scripts/lib/migrations.sh`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 17) · r2=Verified (claim 21) · r3=Verified (claim 16, compound)
**Replicate annotations:** none

`migrations.sh check` and `fingerprint` pass.

**Evidence:** `scripts/lib/migrations.sh`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 21: "Section 7c prints an `Entry heading:` line on changed or no baseline"

**Location:** `skills/dev-cycle/SKILL.md`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 18) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

· single-replicate detection

**Evidence:** `skills/dev-cycle/SKILL.md`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 22: "The baseline mode is a filter on the answer reader ... That is --approved's check without its answers-file acceptance"

**Location:** `skills/dev-cycle/SKILL.md`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 19) · r2=Verified (claim 16) · r3=Verified (claim 11)
**Replicate annotations:** none

Matches ges_baseline.

**Evidence:** `skills/dev-cycle/SKILL.md`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 23: "`[1] but hold it` reads keep; `keep it` reads unrecognized"

**Location:** `skills/dev-cycle/SKILL.md`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 20) · r2=Verified (claim 18) · r3=Verified (claim 12)
**Replicate annotations:** none

Option-rule probes confirm.

**Evidence:** `skills/dev-cycle/SKILL.md`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 24: "For an open entry an answers file answers, --check-answer prints the same keep Q-NNN from PATH:LINE whatever follows the option"

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (claim 21) · r2=Mostly accurate (claim 17) · r3=Stale (claim 13)
**Replicate annotations:** r2+r3: true for a single `Q-NNN:` line; a range line with text after its option (or a text line under it) is a skip (row 23, `dev-cycle-read.sh:1276`, `:1610-1631`). Safe direction: a skip refuses.

Same drift as the research doc's :305, in the text the cycle acts on.

**Evidence:** `skills/dev-cycle/SKILL.md:452`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 25: "the baseline mode reads only a closed entry; a declined: line carries --check-answer's word"

**Location:** `skills/dev-cycle/SKILL.md`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 22) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

· single-replicate detection

**Evidence:** `skills/dev-cycle/SKILL.md`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 26: "a day's file holds iterations past UTC midnight ... the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md (step 9)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 23) · r2=Verified (claim 20) · r3=Verified (claim 15)
**Replicate annotations:** none

Rider text present.

**Evidence:** `skills/dev-cycle/SKILL.md (step 9)`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 27: "Rider: already in the carried skill text, unchanged"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified (claim 4) · single-replicate detection
**Replicate annotations:** none

· single-replicate detection

**Evidence:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 28: "`check_answer` is unchanged ... dev-cycle.bats t1 to t19 pin it"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:25`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate (claim 6) · r3=— · single-replicate detection
**Replicate annotations:** r2: t21 and t22 now pin check_answer too; the branch still changes no code in check_answer.

· single-replicate detection

**Evidence:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:25`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 29: "the installer runs only after all eleven checks counted"

**Location:** `skills/dev-cycle/SKILL.md`
**Type:** Quantitative
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified (claim 19) · r3=Verified (claim 14)
**Replicate annotations:** none

As the replicates record.

**Evidence:** `skills/dev-cycle/SKILL.md`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 30: "Tag mode: section 7c is its one user and the launcher never sets it"

**Location:** `devcontainer-config/cc-exit-scan.sh`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified (claim 1) · r3=— · single-replicate detection
**Replicate annotations:** none

· single-replicate detection

**Evidence:** `devcontainer-config/cc-exit-scan.sh`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 31: "One order changed in both modes: the embedded-repo pass reads a .git's target before it records the .git; the return is the same"

**Location:** `devcontainer-config/cc-exit-scan.sh`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified (claim 2) · r3=— · single-replicate detection
**Replicate annotations:** none

· single-replicate detection

**Evidence:** `devcontainer-config/cc-exit-scan.sh`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 32: "Section 7c keeps these lines, filtered, in each repo's baseline file ... a new record type as NOT checked"

**Location:** `devcontainer-config/cc-exit-scan.sh / GES_PERL`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified (claim 3) · r3=— · single-replicate detection
**Replicate annotations:** none

· single-replicate detection

**Evidence:** `devcontainer-config/cc-exit-scan.sh / GES_PERL`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 33: "commit 6c96f1b8: dev-cycle-read.sh loses the two comments ...; check_answer itself is unchanged"

**Location:** `commit 6c96f1b8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 24) · r2=Verified (claim 22) · r3=Verified (claim 17)
**Replicate annotations:** none

As the replicates record.

**Evidence:** `commit 6c96f1b8`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 34: "commit 7de62b97: the heading before the answer's word; Host-tool-tested trailer"

**Location:** `commit 7de62b97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 25) · r2=Verified (claim 23) · r3=Verified (claim 18)
**Replicate annotations:** none

As the replicates record.

**Evidence:** `commit 7de62b97`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 35: "commit 6c54e869: the tie test's title says what it reads"

**Location:** `commit 6c54e869`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified (claim 19) · single-replicate detection
**Replicate annotations:** none

· single-replicate detection

**Evidence:** `commit 6c54e869`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 36: "merge fe2dd03c: Conflicts: docs/reviews/override-log.md, scripts/lib/dev-cycle-read.sh"

**Location:** `commit fe2dd03c`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (claim 26) · r2=Verified (claim 24) · r3=Verified (claim 20)
**Replicate annotations:** none

Resolution keeps both sides of the contract table.

**Evidence:** `commit fe2dd03c`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Claim 37: "Size: 728 code lines against main"

**Location:** `commit 7de62b97; docs/working/research-2026-12-15-git-exec-state-answer-filter.md:128`
**Type:** Quantitative
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** as the winning replicate's claim states (see the replicate report named in Replicate verdicts)
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable (claim 27) · r2=Unverifiable (claim 25) · r3=—
**Replicate annotations:** r1+r2: pr-prep step 1a's count was not re-run; the merge may change it against the new default branch.

As the replicates record.

**Evidence:** `commit 7de62b97; docs/working/research-2026-12-15-git-exec-state-answer-filter.md:128`; replicate reports `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`

---

## Submitted Claims

(Stage 2.5, appended from `code-fact-check-submitted-claims-2026-12-15-feat-git-exec-state-answer-filter.md`.)

## Claim 38: "For the 18 range-line histories run, `--git-exec-baseline` wrote the baseline only where `--check-answer` on the same commit printed `keep Q-001`, and every ` from PATH:LINE` line came from an entry still OPEN."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/git-exec-state.sh:130-157`, `scripts/lib/dev-cycle-read.sh:1642`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the critic's 18 range-line histories (probe2.bats test 1: 14; test 2: 2 of 3; probe3.bats: 2 of 4) at fe2dd03c, re-run with `--check-answer`'s line printed beside the rule's line, plus a reading of `check_answer`'s final print. It does not establish: range-line histories outside that corpus; the converse (that every `keep Q-001` writes, which the "changed again" and heading checks deliberately break); or whether `check_answer`'s own reading is the right one. Under that reading, an ANSWERED `[1]` entry followed by an answers-file range line `[2]` plus a note or trailing text yields `keep Q-001`, and the baseline is written (see the Goal-Alignment Note).
**Legibility-target:** for-orchestrator-synthesis

Static part. `ges_baseline` (read whole, `scripts/lib/git-exec-state.sh:130-157`) reaches the write only through the first case arm, and that arm returns unless the line is exactly `keep ID`:

```bash
# scripts/lib/git-exec-state.sh:133-141
  check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"
  case "$out" in
    "keep $1"|"drop $1"|"done $1"|"unrecognized $1")
      ...
      [[ "$out" == "keep $1" ]] \
        || { ges_decline "..."; return; } ;;
```

(excerpt ends :141; the enclosing `ges_baseline` continues to :157, read. Every other arm, `open`, `skip` and `*` at :142-150, ends in `return` after `ges_refuse`, before the write at :154-156.) `check_answer` prints a ` from` suffix only for an open entry:

```bash
# scripts/lib/dev-cycle-read.sh:1642
  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi
```

(The enclosing `check_answer` runs from :1538 to :1643. Lines :1560-1643 were read, including the range-line branch at :1597-1619.)

Executed part. Copies of the critic's probes were made with one line added to `both()`: `echo "## CA[$1] => [$ca] RULE => [$rule]" >&3`. They were run from cwd `$S` as `timeout 600 bats --verbose-run probe2.bats > probe2.out` and the same for probe3. Both exited 0. The runs went from 2026-12-15T22:33:50Z to 22:34:05Z (`$S/ts.txt`). Each `both()` call asserts the filter itself: written implies `ca == "keep Q-001"` and the baseline file exists; not written implies `ca != "keep Q-001"` and no file. Every case passed (`ok 1 range-line probe`, `NT=14 NW=4`, `ok 2 plain prose exception control`, `ok 1 later [2] with a note`). The 18 range-line histories, as printed:

- Writes (6): `answered, agreeing range`, `answered, range noted with own [2]`, `answered, range noted prose`, `closed from a range line`, `range [2] then note` and `range [2] with trailing text`. Every one printed `CA[...] => [keep Q-001] RULE => [baseline written: ...]`.
- ` from` lines (2): `open, range [1]` printed `[keep Q-001 from docs/human-author/answers-12-9-26.txt:1]` and the rule refused ("...and this mode reads only a closed entry"). `open, range [2]` printed `[drop Q-001 from ...:1]` and was refused. Both entries were filed `OPEN` by `entry OPEN`.
- The other 10 (4 open-entry skips, 5 answered-entry skips and 1 `drop Q-001`) each refused or declined, with no baseline file.

**Evidence:** `scripts/lib/git-exec-state.sh:130-157`, `scripts/lib/dev-cycle-read.sh:1597-1619`, `scripts/lib/dev-cycle-read.sh:1642`, `$S/probe2.bats`, `$S/probe2.out`, `$S/probe3.bats`, `$S/probe3.out`, `$S/ts.txt`

---

## Claim 39: "Section 7c's digest path does not call `check_answer`, so main's range-line reader (per-range-line `git blame`) adds no cost to the digest."

**Submitted by:** performance-reviewer
**Location:** `scripts/dev-cycle.sh:817-822`, `scripts/lib/git-exec-state.sh:85-110`
**Type:** Architectural / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole plain digest at fe2dd03c (section 7c and every other section) on a repo holding an open entry and an answers-file range line that reaches it: neither `check_answer`, `answers_index` nor `git blame` runs. It does not establish the cost of `--check-answer` or `--git-exec-baseline` themselves, which do run the reader (the positive control below), or the cost that the dev cycle's own per-entry `--check-answer` calls add outside the digest.

Section 7c calls only `ges_ok`, `ges_recorded` and `ges_run ges_section`:

```bash
# scripts/dev-cycle.sh:819-822
if ! ges_ok; then echo "**Git exec state was NOT checked** — ..."
else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true
  # Shown because the scan's walk of the checkout is most of a digest's time.
  echo "Section 7c took $((SECONDS - ges_t)) s."; fi
```

`ges_recorded` is `rawfile` plus `grep` over cycle records (`scripts/lib/git-exec-state.sh:112`), and `rawfile` is a `realpath` check (`scripts/lib/dev-cycle-read.sh:162`). `ges_section` (`:85-110`, read whole) calls `ges_load`, `ges_snapshot`, `ges_hash`, `ges_base`, `ges_split`, `scan_diff`, `scan_vis`, `ges_list` and `ges_tail`, and no `check_answer`. The only `check_answer` call in `scripts/dev-cycle.sh` is the `--check-answer)` mode arm at :257 (paraphrased — no quote available because the claim covers the absence of a call: `grep -n 'check_answer\|answers_index' scripts/dev-cycle.sh devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` hits only :257 and two header comments).

Executed. A temp repo `$S/c39/repo` was given Q-001 and Q-002 OPEN and `docs/human-author/answers-12-9-26.txt` holding `Q-001..002: [1]`. From that repo as cwd, two runs were traced with `bash -x`. `DEV_CYCLE_SCRUBBED=1` was set because without it `scrub_reexec` re-runs the script without `-x`. The commands were `DEV_CYCLE_SCRUBBED=1 timeout 300 bash -x <wt>/scripts/dev-cycle.sh > ../digest.out 2> ../trace.txt` (exit 0) and the same with `--check-answer Q-001` (exit 0, `../trace-ca.txt`). Both ran between 2026-12-15T22:34:37Z and 22:34:38Z. Results: the digest trace has 2,359 lines, 1 `ges_section` call, and 0 `check_answer`, 0 `answers_index` and 0 `git blame`. It printed `## 7c`. The `--check-answer` control trace has 1 of each of `check_answer`, `answers_index` and `git blame`, and printed `keep Q-001 from docs/human-author/answers-12-9-26.txt:1`.

**Evidence:** `scripts/dev-cycle.sh:257`, `scripts/dev-cycle.sh:817-822`, `scripts/lib/git-exec-state.sh:85-112`, `scripts/lib/dev-cycle-read.sh:162`, `$S/c39/trace.txt`, `$S/c39/trace-ca.txt`, `$S/c39/digest.out`, `$S/c39/ca.out`

---

## Claim 40: "The merge of main did not change the t20 differential test's run time measurably: 78 s at dffa3867 and 75 s at fe2dd03c, back to back under the same load."

**Submitted by:** performance-reviewer
**Location:** `test/scripts/git-exec-state.bats:147-218`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers t20's wall time at dffa3867 against fe2dd03c on this host (16 cores, load average 12 to 18): no difference shows above a same-commit spread of about 14 s. It does not establish that the merge alone is the change measured, because the two endpoints also differ by 7de62b97, which edits `scripts/lib/git-exec-state.sh`. It also does not establish that a difference smaller than about 15 to 20% would show, or the timing of any test other than t20.

The critic's two numbers fit its own artifacts (paraphrased — no quote available because the evidence is file timestamps, not code). `crit/perf/new` was extracted at 14:28:07-08:00. `t20-old.out` was last written at 14:29:25 (78 s later) and `t20-new.out` at 14:30:40 (75 s after that). Both read `ok 1 the accept rule is a filter on --check-answer: ...`. `crit/perf/old/.../git-exec-state.bats` is byte-identical to `git show dffa3867:test/scripts/git-exec-state.bats`, and `new` to fe2dd03c's copy. t20's body (`:147-218`) is unchanged between the two commits. `git diff dffa3867 fe2dd03c -- test/scripts/git-exec-state.bats` touches only :239-241 (t21) and the new tests at :260 and :268.

Executed re-measure. Both commits were extracted with `git archive <c> | tar -x -C $S/t-<c>`. From cwd `$S`, the runs alternated old, new, old, new: `timeout 280 bats -f '^the accept rule is a filter' t-<c>/test/scripts/git-exec-state.bats`. Every run exited 0. From `$S/timing.txt`:

| Commit | Start (UTC) | Seconds | Load (1/5/15) |
|---|---|---|---|
| dffa3867 | 22:35:08 | 70.8 | 15.93 18.17 17.57 |
| fe2dd03c | 22:36:19 | 64.5 | 11.86 16.69 17.10 |
| dffa3867 | 22:37:23 | 74.8 | 17.67 17.28 17.27 |
| fe2dd03c | 22:38:38 | 78.5 | 18.20 17.83 17.48 |

The cross-commit differences (-6.3 s and +3.7 s) point in opposite directions and are smaller than the 14 s between fe2dd03c's own two runs. "No measurable change" therefore holds at this noise floor. The precise version: "between dffa3867 and fe2dd03c (the merge plus 7de62b97 and 6c54e869), t20's time did not change beyond run-to-run noise of about 15 s on a loaded host". The attribution to "the merge" alone is not isolated, which keeps this claim at Mostly accurate.

**Evidence:** `test/scripts/git-exec-state.bats:147-218`, `$S/timing.txt`, `$S/t20-dffa3867-2026-12-15T22:35:08Z.out`, `$S/t20-fe2dd03c-2026-12-15T22:36:19Z.out`, `$S/t20-dffa3867-2026-12-15T22:37:23Z.out`, `$S/t20-fe2dd03c-2026-12-15T22:38:38Z.out`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/crit/perf/t20-old.out`, `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/crit/perf/t20-new.out`

---


## Claims Requiring Attention

- Claim 1 (Stale): `docs/working/research-2026-12-07-git-exec-state-c2.md:305`
- Claim 2 (Stale): `docs/working/research-2026-12-07-git-exec-state-c2.md:307-309 (and the revisit trigger at :277)`
- Claim 10 (Mostly accurate): `scripts/lib/git-exec-state.sh:122`
- Claim 24 (Stale): `skills/dev-cycle/SKILL.md:452`
- Claim 28 (Mostly accurate): `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:25`
- Claim 37 (Unverifiable)
- Claim 40 (Mostly accurate, submitted): `commit 7de62b97; docs/working/research-2026-12-15-git-exec-state-answer-filter.md:128`

## Escalations

- `orchestrator` (Stage 2.5, claim 38): an entry closed as `[1]` with a later answers-file range line `Q-001..002: [2]` followed by a note or trailing text: `--check-answer` prints `keep Q-001` and the baseline is written (`scripts/lib/dev-cycle-read.sh:1609-1613`); the same `[2]` on a line of the entry's own refuses. Same finding as the security critic's Finding 1.

- `orchestrator` (r1, r2): the t20 differential corpus has no range-line case; the replicates' own probes covered 6 to 10 range-line histories and the filter property held in each. Advisory, a test-strategy call.

## Verdict stability

Clusters: 37. Agreement among reporting replicates: 36 of 37. Disagreeing:
- Claim 24: r1=Verified (claim 21) · r2=Mostly accurate (claim 17) · r3=Stale (claim 13)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below, per the code-fact-check skill, with a Commit: fe2dd03c line at the top.
- Answered: yes (merged from three replicates)
- Out of scope: none
- Escalate: the range-line corpus gap (advisory)
