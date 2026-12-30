# Security Review — research/fact-check-replicates-yield (pass 1)

**Scope:** `git diff main...HEAD`: one new file, `docs/working/research-2026-12-29-fact-check-replicates-yield.md` (485 lines, read whole)
**Date:** 2026-12-29
**Based on:** the fact-check results in the review brief (29 claims) and the claim list of `docs/reviews/code-fact-check-report-2026-12-29-fact-check-replicates-yield.md`
Commit: bfcc9d97

## Trust Boundary Map

```
B1 (new): [review reports, rubrics, merge subjects in git history] → [git() argv calls, regex parsing in count.py] → [counts on stdout]
B2 (new): [operator's COMMIT argument]                             → [sys.argv[1], unvalidated]                    → [git log argv element]
B3 (new): [counts plus hand readings]                              → [the doc's verdict and owner question]        → [decision on how much review is made]
```

| Source | Mutability | Trust per sink class |
|---|---|---|
| S1: committed report and rubric text, file names, merge subjects | runtime-mutable (any build commits them) | UNTRUSTED for exec, path and format sinks. For the counts it is the evidence itself, so a mis-parse gives a wrong figure. |
| S2: the `COMMIT` argument | request-time, typed by the person running the script | Trusted for exec: that person already has a shell. |
| S3: `HAND` table and regexes in the script | code-constant | Trusted for exec. For the figures they are the author's judgment. |
| S4: git config and attributes of the checkout | runtime-mutable | The script is a hand-run count, not a gate, so H1 does not bind it. Planted config is out of scope (S1 of `docs/constraints.md`). |

The script turns repo text into numbers. S1 text is not evaluated, written to disk or sent anywhere. B3 matters most: a figure that understates what the extra runs find could justify less review.

## Findings

#### 1. The paste-ready owner question omits that both cuts fail the project's own test

**Severity:** Informational
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:477-483`
**Boundary:** B3
**Move:** #2, an assumed safeguard that sits somewhere else
**Confidence:** Medium. The omission is certain; whether it would sway the owner is a judgment.
**Legibility-target:** for-author

**Evidence:**

Line 482, one of the two cut options:
> `| **[2] two** | Saves about 9% of a day like that one. About one red in eight would have been missed (2 to 4 of the 29). |`

Line 135, which the question leaves out:
> `This count is that check, and both cuts fail it.`

Line 113, also left out:
> `Most are false-pass faults: a check that says all is well when it is not.`

The question is written to be copied out of this doc. Once copied, options [2] and [3] read as ordinary cost trades. The owner would not see that the doc judges both cuts to fail S7 (a review cut must lose no findings, or pass a measured check). They would also not see that most of the reds only one run found were checks reporting success wrongly. One of those let a command be auto-approved (line 103). The question does recommend three runs and does state the miss rates, so it is not misleading. This is a hardening suggestion and does not block the merge.

**Recommendation:** Add one sentence to the question before the options, for example: "Most of the 11 were checks that said all was well when it was not, and by the rule that a review cut must pass a measured check, this count supports neither cut." This can go in the same edit as the line 477 wording fix the fact-check asks for ("whose reporters are known").

### Fact-check items, seen from security

These are not new findings. None of the corrections weakens the case for three runs.

- **Lines 33 and 133 (228 should be about 218).** The error overstates the tokens a cut would save, so it leans towards cutting review. It is about 4%, and the savings table (lines 127-131) does not use it. Correct it.
- **Line 10 (5 should be 6).** The error understates the loss from one run. Correcting it strengthens the recommendation.

## Endorsement Claims

- **Claim:** The printed script, run at the commit the doc names, reproduces the printed output exactly.
  **Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:174-470`
  **Evidence:** executed
  **Verified:** I extracted the block, added a listing of the red rows after `main()`, and ran it with `python3 -I`. It exited 0. With the `RED k=` lines removed, its output had no differences from lines 434-469.
  **Not verified:** a run under another git version or a user git config that changes `git log` or `git blame` output.
  Already Verified as fact-check claim 1, so no new routing.

- **Claim:** That run left the worktree status (ignored files included) and the repository's refs unchanged.
  **Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:172-183`
  **Evidence:** executed
  **Verified:** checksums of `git status --porcelain --ignored` and `git for-each-ref` were the same before and after.
  **Not verified:** files outside the worktree and inside `.git` other than refs were not compared. In the source I saw no file-write or network call.

- **Claim:** The 11 / 4 / 14 split of the 29 reds matches the run attributions in the rubric rows I could compare.
  **Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:72,97-111`
  **Evidence:** executed
  **Verified:** I printed the Source and Status cells of all 29 rows. Of the 11 single-run reds, nine name one run in the row, and two (override-log-prefilter R4, claude-version-reprobe R2) rest on a match to a claim that one run reported. One single-run red is marked "Carried" rather than "Fixed", which is why the script prints 10/11 where line 119 says all 11 were fixed. Its status cell names the fix commit, 36a87982.
  **Not verified:** the hand-set values in `HAND` against each per-run report, and whether each fix commit works.

## Primitive sweep

Primitive: process execution (`subprocess.run`)

There is one `subprocess.run`, at line 181. It takes a list, with no `shell=True`. Every caller is listed below.

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| line 184, `git show <commit>:docs/reviews/<name>` | S1 file name | the element starts with a commit hash; the name is one argv element | cleared: cannot be read as an option |
| line 216, `git log … TIP` | S2 | none | cleared: operator's own argument, no privilege gained |
| line 221, `git log … -- docs/reviews/` | hashes from git | fixed path after `--` | cleared |
| line 258, `git rev-list`, failure tolerated | S1 `Commit:` value | must match `[0-9a-f]{7}` (line 233) | cleared: if a revision is bad, line 260 uses the same ones without tolerance and exits |
| line 259, `git ls-tree` | S1 `Commit:` value | same hex match | cleared |
| line 260, `git log` | S1 `Commit:` value | same hex match | cleared |
| line 269, `git blame`, failure tolerated | S1 path | must be in the commit's own tree (line 264); placed after `--` | cleared: a failure gives an empty list, so the claim counts as "unknown", not "untouched" |

No `eval`, deserialization, file-open, fetch or HTML sink is in the script.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Owner question omits that both cuts fail S7 | Informational | B3 | `docs/working/research-2026-12-29-fact-check-replicates-yield.md:477-483` | Medium |

## Overall Assessment

I found no vulnerability in the code paths read. The change adds no enforcement code, and nothing in it runs unless a person or agent copies the script out. The script passes repo text to git as separate arguments and prints counts. The conclusion, keep three runs, does not weaken review, and the known count errors do not change it. The most useful edit is to make the owner question carry its own S7 caveat, together with the fact-check's corrections. Nothing here blocks the merge on security grounds, within the unverified steps named above.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown security review, structured per the security-reviewer skill, that a reader can act on.
- Answered: whether the printed script is a risk to run (no finding; executed), and whether the doc could wrongly lead to less review (one Informational finding on the owner question; the known count errors do not change the recommendation).
- Out of scope: planted git config, attributes or hostile commits (constraints S1); how many runs the review should make, which is the owner's decision; the fact-check's Unverifiable items (lines 83, 146, 148, 161), which I did not re-check.
- Escalate: none.
