# Security Review — research/fact-check-replicates-yield (pass 2)

**Scope:** `git diff main...HEAD -- docs/working/` (one new file, `docs/working/research-2026-12-29-fact-check-replicates-yield.md`, 496 lines)
**Date:** 2026-12-29
**Based on:** the fact-check results pasted in the brief (26 claims)
Commit: 27b8024c

### Trust Boundary Map

```
B1 (new): [committed review reports and rubrics]   → [count.py regexes and HAND table] → [printed figures]
B2 (new): [hashes, paths and names read from git]  → [git() argv list, no shell]       → [git subprocess]
B3 (new): [figures and the doc's reading of them]  → [verdict and drafted question]    → [owner's decision on review depth]
```

```
S1: report and rubric text        — runtime-mutable (agents commit it) — trusted for display and counting; UNTRUSTED for exec and argv sinks
S2: branch names, file names,     — runtime-mutable                    — UNTRUSTED for exec and argv sinks
    `Commit:` values
S3: argv[1] (TIP)                 — typed by the person running it     — trusted (the doc gives a fixed full hash)
S4: git config and attributes     — runtime-mutable                    — input only; the script gates nothing, so H1 is not engaged
S5: HAND table                    — code-constant                      — trusted for exec; a judgment input to the figures
```

The script turns repo text into numbers. No gate reads those numbers. B3 matters most, because an owner may cut the number of fact-check runs on the strength of them. Everywhere I looked, the doc argues against a cut and states what it cannot show.

### Findings

#### 1. The question drafted for the owner leaves out the loss of severity

**Severity:** Informational
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:489-492` (measured at line 95)
**Boundary:** B3
**Move:** 5 (invert the model: what does the figure not cover?)
**Confidence:** High that it is omitted; Medium that it would matter to the decision
**Legibility-target:** for-author

**Evidence:**

> `| **[2] two** | One run fewer in each such pass | None; saves about 9% of a day like that one | About 2 to 4 of the 29 reds would have passed that review unseen |`

> `With one run, 45% would have lost the Incorrect verdict, and with two, 19%.` (line 95)

A run counts as having "reported" a finding on any verdict except Verified. The option table therefore prices only findings that nobody saw. It says nothing about findings that would have been seen but rated lower, which line 95 measures. The owner reads the drafted question, not line 95, so the cost of options [2] and [3] looks a little smaller than the doc's own evidence shows.

The effect on the reds looks small. I printed the per-run verdicts behind them. Of the 10 reds counted at two or three runs that link to a parsed claim, one changes: `mod-gap-design` R3 was seen by all three runs and called Incorrect by one (`{1: 2, 2: 2, 3: 4}`). Seven other reds counted at two or three runs have no parsed claim, so this check does not cover them.

**Recommendation:** Add one sentence under the option table. For example: "Some faults would still be seen but rated lower: of 157 claims judged Incorrect, one run would have lost that verdict on 45% and two on 19%." This is not a reason to hold the merge, since the recommendation stays the same and gets slightly stronger.

#### 2. `git blame` in the script runs a configured textconv command

**Severity:** Informational, `out of scope (constraints S1)`
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:269`
**Boundary:** B2
**Move:** 12 (primitive sweep)
**Confidence:** High (executed in a throwaway repo)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**

> `if q not in memo: memo[q] = [l.split()[0].lstrip('^') for l in git('blame', '-s', '-l', r['first'] + '..' + k, '--', q, ok=True).splitlines()]`

With a `diff.x.textconv` command configured and a matching attribute, `git blame` ran the command. `git show <commit>:<path>` did not. Reaching this needs planted git config, which S1 puts out of scope. No textconv is configured here, and the script is not a gate, so H1 is not breached.

**Recommendation:** None needed. If the script is edited for another reason, `--no-textconv` on the blame call closes it.

### Untested bypass candidates

None. The diff adds no guardrail, matcher used as a control, or sanitizer.

### Endorsement Claims

- **Claim:** Running the printed script at the commit the doc names reproduces the printed output block and leaves `git status` unchanged.
  **Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:175-473`
  **Evidence:** executed
  **Verified:** I extracted the block from 27b8024c and ran it with `python3 -I` at 5f88b7d8. Its output, without the red list, matched the doc's text block exactly, and `git status --short` was the same before and after.
  **Not verified:** whether the figures are right. The fact-check already found that three merged reports are missed (lines 25-30).
  **route: code-fact-check**

- **Claim:** At that commit, none of the script's git calls fails silently.
  **Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:180-183`, with `ok=True` at 258 and 269
  **Evidence:** executed
  **Verified:** `ok=True` hides a failed `rev-list` or `blame`. I added a print on every non-zero exit, and the run showed 0 failures, so no "untouched" figure rests on a hidden error.
  **Not verified:** a run in a shallow clone, or at another commit.

- **Claim:** Repo text reaches git as separate argv elements, with no shell.
  **Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:180-184`
  **Evidence:** read-static
  **Verified:** the one `subprocess.run` call takes a list. A report's `Commit:` value is cut to seven hex characters before use (line 233), and blame paths follow `--`.
  **Not verified:** a `TIP` argument that starts with `-`, which git would read as an option. The person running the script types that value.

### Primitive sweep

Primitive: process exec (`subprocess.run`, reached through `git()`)

| Call site (doc line) | Source | Guard | Disposition |
|---|---|---|---|
| 181 `subprocess.run(['git', *a])` | all below | argv list | cleared: the single exec point |
| 184 `git show` | S2 | hash from `git log`, name after `<hash>:docs/reviews/` | cleared |
| 216 `git log … TIP` | S3 | none | cleared: typed by the operator |
| 221 `git log … -- docs/reviews/` | S2 | full hashes from git | cleared |
| 258 `git rev-list` | S1, S2 | seven hex characters; full hash | cleared |
| 259 `git ls-tree` | S1 | seven hex characters | cleared |
| 260 `git log --name-only` | S1, S2 | same as 258 | cleared |
| 269 `git blame` | S1, S2, S4 | path must be in the tree, after `--` | Finding 2 (out of scope) |

The script has no file writes, `eval`, network calls or deserialization.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Drafted owner question leaves out the loss of severity | Informational | B3 | doc:489-492 | High / Medium |
| 2 | `git blame` honours a configured textconv | Informational, out of scope (S1) | B2 | doc:269 | High |

### Overall Assessment

I found nothing that should block the merge on security grounds. The script gates nothing, and it ran without changing the working tree. The conclusion an owner could act on is the cautious one: keep three runs, with neither cut supported. The fact-check's corrections do not move the red or agreement figures. All 11 single-run reds, which name past weaknesses in hooks and gates, have a rubric status of fixed or carried to a named fix, so I see no open hole disclosed in the lines I read. The most useful change is the one sentence in Finding 1, so that the owner sees the full cost of fewer runs. This is not a categorical all-clear: no findings above Informational within the code paths read, and the first endorsement claim is routed to the fact-check.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown security review, structured per the security-reviewer skill, that a reader can act on.
- Answered: whether the script is safe to re-run by hand, whether the doc could wrongly weaken review, and whether it discloses an open weakness. Two Informational findings, one actionable.
- Out of scope: the accuracy of the counts (the fact-check covers it), planted git config or attributes (S1), and the earlier review records under `docs/reviews/`.
- Escalate: nothing.
