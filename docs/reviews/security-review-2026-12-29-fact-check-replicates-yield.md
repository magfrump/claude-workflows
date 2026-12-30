# Security Review: research/fact-check-replicates-yield (pass 3)

**Scope:** `git diff main...HEAD -- docs/working/`: one new file, `docs/working/research-2026-12-29-fact-check-replicates-yield.md`, read whole at the commit
**Date:** 2026-12-29
Commit: 752f7855
**Based on:** the fact-check results in the brief (19 claims, 15 Verified)

## Trust Boundary Map

```
B1: [merged review reports, rubrics, branch names in git] → [count.py regex parsing]   → [figures in the doc] (new)
B2: [strings parsed from those reports: hash, path]       → [git argv, no shell]       → [git subprocess] (new)
B3: [figures in the doc]                                  → [Verdict, owner question]  → [how much review is made] (new)
```

```
S1: COMMIT argument (sys.argv[1])       - request-time    - typed by the person re-running; trusted for git argv
S2: `Commit:` value in a report         - runtime-mutable - untrusted for exec/path; cut to 7 hex characters before use
S3: file names and `Location` paths     - runtime-mutable - untrusted for exec/path; reach git after a hash or after `--`
S4: verdict, Source and Status text     - runtime-mutable - untrusted for exec; used for counting and printing only
S5: git config, attributes, hooks       - runtime-mutable - input to git; hostile planting is out of scope (S1 in docs/constraints.md)
```

The script reads text that agents wrote and passes parts of it to git as separate argv elements. It has no shell, `eval`, file write, network call or deserialization. The boundary that matters most is B3, because an owner may set the amount of review from these figures.

## Findings

#### 1. The owner question describes faults that would go unreported as "still seen but rated lower"

**Severity:** Low
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:497`
**Boundary:** B3
**Move:** #1, trace the trust boundaries (builds on the fact-check's Mostly accurate verdict for this line)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> `Some faults would still be seen but rated lower: of 160 claims judged Incorrect, one run would have lost that verdict on 45%, and two runs on 19%.`

The doc's own table (line 91) and script output (lines 454-455) show that these percentages mix two outcomes:

| Runs | Lost the Incorrect verdict | Not reported at all | Reported, but rated lower |
|---|---|---|---|
| One | 72.0 of 160 (45%) | 39.0 (24%) | 33.0 (21%) |
| Two | 30.7 of 160 (19%) | 13.0 (8%) | 17.7 (11%) |

An owner who reads only the quoted question would take the whole 45% or 19% as downgraded but visible, so the text understates what a cut loses. That is the unsafe direction. The effect is limited: the question separately gives the reds that would pass unseen, recommends three runs, keeps three as the interim, and says the count supports neither cut. That is why this is Low and does not undermine the verdict.

**Recommendation:** Replace the sentence with: "Of 160 claims judged Incorrect, one run would have lost that verdict on 45% (24% not reported at all, 21% rated lower), and two runs on 19% (8% and 11%)."

## Endorsement Claims

- **Claim:** The git calls that read report blobs and list changed files do not start a configured textconv program, and the blame call as written does not either.
  **Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:181-185,222,270`
  **Evidence:** executed
  **Verified:** In a scratch repo with a textconv driver that leaves a marker file, `git show <hash>:<path>`, `git log --name-status` and `git blame --no-textconv` left no marker. A control `git blame` without the flag did.
  **Not verified:** Other git settings that change output, such as `blame.ignoreRevsFile`.

- **Claim:** Values parsed from reports reach git as argv elements and not as option strings: the report hash is matched as `[0-9a-f]{7}`, blame paths follow `--` and must be in the commit's tree, and blob paths follow a hash.
  **Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:182-185,234-236,259-270`
  **Evidence:** read-static
  **Verified:** Read `git`, `show`, `files`, the report loop and `state` whole, and followed each value to its use.
  **Not verified:** The operator's own `COMMIT` argument, which has no option guard.

- **Claim:** A revision that git cannot resolve in the "touched by a fix" step stops the script instead of counting the text as untouched.
  **Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:259-261`
  **Evidence:** read-static
  **Verified:** `rev-list` tolerates errors (`ok=True`), but the `git log` two lines later uses the same revisions without it, and `git()` exits on a non-zero code. In the scratch repo, that form of `git log` returned 128 on an unknown revision.
  **Not verified:** The whole script against a repository with missing objects.

None of these needs routing: a reader of the doc's conclusion does not rely on them, and the fact-check already confirmed that the output reproduces. My own re-run at the documented commit exited 0 and left `git status` clean; I did not compare its output again.

## Primitive sweep

Primitive: process execution (`subprocess.run`, argv list, no shell). There is one `subprocess.run`, at line 182. Every caller is listed.

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:185` `git show` | S2/S3 | hash prefix; hash comes from `git log` | cleared: does not start textconv |
| `:217` `git log --merges` | S1 | none | cleared: typed by the operator, and the doc prints the exact value |
| `:222` `git log --name-status` | git hashes | fixed path after `--` | cleared |
| `:259` `git rev-list` | S2 | 7 hex characters | cleared: errors caught at `:261` |
| `:260` `git ls-tree` | S2 | 7 hex characters | cleared: exits on error |
| `:261` `git log --name-only` | S2 | 7 hex characters | cleared: exits on error |
| `:270` `git blame` | S2/S3 | path in tree, `--`, `--no-textconv` | cleared: a failure gives "unknown", not "untouched" |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Owner question describes unreported faults as "still seen but rated lower" | Low | B3 | `docs/working/research-2026-12-29-fact-check-replicates-yield.md:497` | High |

## Overall Assessment

I found no exploitable flaw in the script within the code paths read, and no conclusion in the doc that weakens review. The verdict keeps the stricter setting, and the doc says what the count cannot show, including defects that all three runs missed. The one thing worth fixing is the sentence at line 497, because it is written to be pasted to the owner without the table that corrects it. It is a wording fix and does not block the merge on security grounds. The other fact-check notes (16 ambers from passes where only two runs reported, one miscounted amber, and who read the rows) do not change the direction of the verdict.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown security review, structured per the security-reviewer skill, that a reader can act on.
- Answered: whether the printed script is reasonable to re-run by hand, and whether the doc's conclusions could wrongly weaken review. One Low finding, with replacement text.
- Out of scope: hostile git config, hooks, refs or commits (constraints S1); this review's own records under `docs/reviews/`; re-verifying the figures the fact-check covered.
- Escalate: nothing. Fix line 497 before the question is copied to the owner.
