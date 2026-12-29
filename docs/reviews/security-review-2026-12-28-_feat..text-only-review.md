Commit: 8746af78

# Security Review: feat/text-only-review

**Scope:** `git diff main...HEAD` (whole branch, 11 files)
**Date:** 2026-12-28
**Based on:** fact-check summary, pass 1 (k=1)

## Trust Boundary Map

```
B1 (new): [branch's changed paths + tests] → [text-only command + condition 2] → [k=1, 2 critics, short loop]
B2 (new): [one pass's findings and severity] → [last-pass rule: Must Fix? records only?] → [loop ends, branch goes to merge]
B3:       [loop's own record of its review] → [rubric, build-loop.sh --check] → [orchestrator / owner merges]
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: changed file names, tests | per commit | UNTRUSTED for choosing review depth (honest slips) |
| S2: checkout git config, cwd | runtime-mutable | UNTRUSTED for choosing review depth |
| S3: one fact-check run's verdict and tier | per pass, varies by run | UNTRUSTED as sole trigger for more review |
| S4: installed skill and workflow copies | deploy-time | trusted; the branch cannot edit them (H1) |

The loop sorts its own branch into the smaller review, and one pass's severity ratings then decide whether anyone reads the fixes. The classifier leans toward `full`. The ending rules are the weaker half.

## Findings

#### 1. A last-pass fix that adds a script can end the loop with that script unreviewed

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md`, "Text-only branches" (bullet 2 and the "Everything else" paragraph), with "Exit conditions", exit 3
**Boundary:** B1, B2
**Move:** #4 (check to use), #3
**Confidence:** High on the text, Medium that a loop reads it this way
**Legibility-target:** for-author
**Evidence:**
> The last pass is the second. It is the third only when the second raised a Must Fix finding.

> A fix that ends the text-only case, by adding a script say, puts the next pass and the rest of the loop under the full rules, with the same counter.

> **Last pass's findings fixed.** […] The loop ends without a further pass or a cap decision; proceed to Phase 2.

Say pass 2 raises only a Must Address, and its fix adds a helper script or hook. Pass 2 was the last pass, so exit 3 holds and there is no "next pass" for the full rules to govern. The code merges with no fact-check and no critic, and the performance critic and k=3 never ran on the branch. The records-only bullet does not cover this case. No step re-runs the scope command after the last fixes. In the full loop this gap opens only at pass 3; here it opens at pass 2, with a pass still unused.

**Recommendation:** Say that before the loop ends, the scope check is run again on the tip. If it is no longer text-only, the pass just made was not the last, and a full-rules pass follows.

#### 2. The third pass hangs on a red that the tier table seldom gives a text fault

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md`, "Text-only branches", bullet 2; `skills/code-review/references/rubric.md`, "Unified Severity Mapping"
**Boundary:** B2
**Move:** #5 (invert the control), #11
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
> It is the third only when the second raised a Must Fix finding.

> 🟡 Must Address | […] Incorrect (medium confidence), Stale, Mostly Accurate, **Incorrect (high) on a comment/doc only**

> A fact-check `Incorrect (high confidence)` is 🔴 only when the *code behaves wrong*

On a text-only branch every changed product file is a `.md`, so a loop can honestly file a wrong instruction as "doc only", which is amber. The rubric keeps red for a doc that "documents a contract/security rationale a future change would bind to", but nothing says that instruction text an agent executes counts as behavior. Pass 2 also has only one run to make the call. The fact-check found that one of three runs rated the `feat/loop-spend-approval` red Incorrect. So the fault the owner named (A15, a [2] announced as a stop while the loop ran on), found only in pass 3, is kept only on that draw. When the draw misses, pass 2's amber fixes go unread and A15 ships.

**Recommendation:** State in "Text-only scope" that an Incorrect about what an instruction makes an agent do, or about a quoted command, is behavioral and maps to 🔴. Consider also running the third pass when pass 2's fixes change such an instruction; measure that on the same five branches first (S2).

#### 3. One k=1 pass can now be the whole review, and the replay never tested that

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md`, "Text-only branches", bullets 1 and 3; `docs/decisions/log.md` row 100
**Boundary:** B2
**Move:** #5
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
> Every pass is a confirming pass: run it without `--loop-pass`. It makes one fact-check run.

> A first or second pass is also the last when its fixes touch only the branch's own records

> | Total, 36 | 20 | 10 | 6 |

Before this change a loop's first pass carried `--loop-pass` and could not end the loop, so a k=3 pass always followed. Now a clean first pass, or one whose fixes touch only records, ends it after one fact-check run and two critics. In the replay every branch had at least one text fault in pass 1 (7, 2, 3, 1 and 7), so this exit never fired and "about 33 of 36" says nothing about it. Pass 1 missed both reds, so a quiet pass 1 is weak evidence. Row 100 says "two passes", which hides the one-pass case from the owner.

**Recommendation:** Either require a second pass whenever the branch changes text outside `docs/`, or state the one-pass exit and its unmeasured risk in row 100. S1 accepts a relaxation that states its residual risk.

#### 4. Nothing outside the loop shows, or checks, that the smaller review was allowed

**Severity:** Medium
**Location:** `skills/code-review/SKILL.md`, "Text-only scope", last line; `skills/code-review/references/rubric.md`, "Fact-check runs"; `scripts/build-loop.sh`, loop prompt
**Boundary:** B3
**Move:** #3, #11
**Confidence:** Medium (I read the rubric rules and `rubric-check.sh`'s run-count handling, not the whole gate)
**Legibility-target:** for-automated-gate
**Evidence:**
> The plan summary (Step 7) says that the scope is text-only.

> Nothing checks the count against the agents a pass started, and no merge waits on it.

A final `3` in `Fact-check runs:` used to show that the confirming pass ran in full. Now `1, 1` can be a valid text-only loop or a code branch that was misjudged, and the gate prints the same line for both. The plan summary is chat, which the merger does not see. The rubric's skipped-critic reason `text-only scope` is the only durable trace, and it does not record the command's result. H2 asks that a boundary name what went unenforced.

**Recommendation:** Have the rubric carry one line with the scope verdict, the tip it was run on and the condition 2 judgment. A later `--check` could run the path test itself and print a mismatch as advice.

#### 5. A text-only loop with an open finding after pass 2 has no stated way on

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md`, "Exit conditions", closing paragraphs
**Boundary:** B2
**Move:** #3
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> If none of these conditions holds at the end of iteration 3, you have hit the cap.

> The last pass is the second. It is the third only when the second raised a Must Fix finding.

Suppose a pass 1 Must Fix is still open after pass 2, and pass 2 lists it as carried rather than raising it anew. Pass 2 is the last, no exit holds, and the cap gate names only iteration 3. "A 🔴 never ships open" still bars the merge, so the likely harm is a loop that improvises. The one that matters is fixing the old red after pass 2 and ending with no pass having read the fix.

**Recommendation:** Make the trigger "raised a Must Fix finding, or one is still open", and have the cap gate apply at the end of the last pass, whichever it is.

#### 6. The path command prints `text-only` for some files that are neither text nor tests

**Severity:** Low (condition 2 must also hold, and names scripts and fixtures as full-review cases, so most of these need a second slip)
**Location:** `skills/code-review/SKILL.md`, "Text-only scope", condition 1
**Boundary:** B1
**Move:** #11
**Confidence:** High, executed
**Legibility-target:** for-author
**Evidence:**
> `/(\.bats|[._](test|spec)\.[a-z]+|(^|\/)test_[^\/]*\.py)$/ { next }`

> `/\.md$/ && !/(^|\/)tests?\// { text = 1; next }`

With `a.md` beside each of these, the command printed `text-only`: `scripts/deploy_test.sh`, `scripts/smoke.test.yml`, `conf/app.test.json`, `config.test.toml`, `hooks/test_gate.py`, `src/test_utils.py`, `fixtures/case.md`, `__tests__/fix.md`, and a deleted `test/z.bats`. With `diff.relative=true` and run from `docs/`, a branch that also added `run.sh` printed `text-only`; from the root it printed `full`. Condition 2 does not catch that last case if the loop trusts the output. The fact-check adds symlinks and submodules named `*.md`.

**Recommendation:** Add `--no-relative --ignore-submodules=none` to the `git diff`. Limit the test suffixes to known test languages, not `[a-z]+`. Add to condition 2 that a deleted or loosened test means the full review unless the text it pinned is gone too.

#### 7. Markdown that scripts parse, or that holds a gate's commands, counts as plain text

**Severity:** Low
**Location:** `skills/code-review/SKILL.md`, "Text-only scope", conditions 1 and 2
**Boundary:** B1
**Move:** #1
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
> A change to instructions or documents alone gets a smaller review

> `Self-merge never: workflows/ guides/owner-questions.md` (`docs/dev-cycle.md`, which says "The scripts read the three lines above")

`docs/dev-cycle.md` and `docs/constraints.md` are inputs to `scripts/build-loop.sh`. The cap-exemption block in `review-fix-loop.md` is a gate written as shell. Changing any of them, with no test touched, meets both conditions. The replay's second red was a wrong git command in skill text, so this class does produce reds. Severity stays Low because the merge gate has its own rules for the first two files and the security critic still runs on all of them.

**Recommendation:** Name the exceptions: settings that scripts read, `docs/constraints.md`, and a changed command block that decides a gate or a merge and has no test running it. Leave ordinary skill text in the smaller review, as the owner asked.

## Untested bypass candidates

- A symlink or submodule named `*.md`: taken from the fact-check, not re-run here.
- A stale local `main`: three-dot diff should only add files and lean to `full`; not run.

## Endorsement Claims

- **Claim:** For `.md` plus `requirements.txt`-type files, and when `main` is missing, the command does not print `text-only`.
  **Location:** `skills/code-review/SKILL.md`, "Text-only scope"
  **Evidence:** read-static
  **Verified:** the awk's `other` branch and the `&&` after the git call; the new bats test asserts both cases.
  **Not verified:** that bats test was not run in this review.
  **route: code-fact-check**
- **Claim:** The security critic is dispatched on each text-only pass, with no Stage 1.5 skip and no short-circuit.
  **Location:** `skills/code-review/SKILL.md`, "Text-only scope", bullets 2 and 3
  **Evidence:** read-static
  **Verified:** the section's wording.
  **Not verified:** `--exclude` or `--only` used with a text-only scope.
- **Claim:** The build loop's prompt sends the loop to the installed workflow copy for the text-only rule, in line with H1.
  **Location:** `scripts/build-loop.sh`, loop prompt
  **Evidence:** read-static
  **Verified:** the added sentence names `~/.claude/workflows/review-fix-loop.md`.
  **Not verified:** which copy the scope command is read from when the skill is not installed.

The path classifier gets no endorsement, because it has untested candidates.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The one new shell block passes paths to awk as data.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Last-pass fix adds unreviewed code | Medium | B1, B2 | `review-fix-loop.md`, Text-only branches | High / Medium |
| 2 | Third pass depends on a seldom-given red | Medium | B2 | same; `rubric.md` mapping | High |
| 3 | One k=1 pass can end the loop, unmeasured | Medium | B2 | same; log row 100 | High |
| 4 | Smaller review leaves no checkable record | Medium | B3 | `SKILL.md`, `rubric.md` | Medium |
| 5 | No way on after pass 2 with an open finding | Medium | B2 | `review-fix-loop.md`, Exit conditions | Medium |
| 6 | Path command accepts non-text files | Low | B1 | `SKILL.md`, condition 1 | High |
| 7 | Script-read and gate Markdown counts as text | Low | B1 | `SKILL.md`, conditions | Medium |

## Overall Assessment

The design is sound: doubt means the full review, the security critic always runs, and the rule comes from installed copies. No Critical or High finding, and no HALT pattern. Findings 1, 2, 3 and 5 can be fixed with a few sentences, and 4 with one rubric line. **Finding 1 matters most**, because there code, not text, can merge with no reviewer having read it. Endorsement claims are pending execution verification, so this is not an all-clear.

## Goal-Alignment Note

- **Success criterion restated:** a critique structured per the security-reviewer skill, returned in full.
- **Answered:** yes. What could slip in: findings 6 and 7, and 1 through a late fix. Where a loop could end with a fault unread: findings 1, 2, 3 and 5.
- **Out of scope:** a deliberately hostile author (S1); the replay's figures and doc contradictions, which the fact-check covers; running the bats suites.
- **Escalate:** the owner should see that one k=1 pass can now be a branch's whole review (finding 3), and that the fault they named is kept only if one run rates its neighbor red (finding 2). Row 100 says neither.
