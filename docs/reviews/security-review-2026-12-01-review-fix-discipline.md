# Security Review — feat/review-fix-discipline (loop pass 1)

**Scope:** full branch, `git diff main...HEAD` (main 1ef81488 → HEAD 684c34b7), 7 files
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report-review-fix-discipline-pass1.md` (Stage 1, k=1)
Commit: 684c34b7

## Trust Boundary Map

This is a prose change to review-gate instructions plus one bats file. Nothing here runs as a gate script. The boundaries are where agent-written text (loop records, branch prose) becomes input to a review or merge decision, and where repo files become input to the test.

```
B1: [critic / fact-check finding about loop records] → [rubric.md record-finding 🟢 rule (new), orchestrator's tiering judgment] → [rubric tier → merge decision (exit cond. 1/2)]
B2: [loop's clean-pass history]                       → [exit rule: SKILL.md now links review-fix-loop.md exit conditions (moved)] → [merge allowed]
B3: [loop's rubric lines: Commit: stamp, markers, Fact-check runs:] → [SKILL.md Step 1 range / mechanic 6 / build-loop gate] → [next pass's scope, merge record]
B4: [workflow/skill markdown in repo]                 → [bats grep/awk in test/skills/review-fix-discipline.bats (new)] → [test pass/fail]
```

Input-source classification:

```
S1: critic/fact-check finding text      — request-time (per pass) — UNTRUSTED as a tiering verdict: LLM judgment, a detector only (H4)
S2: loop rubric file docs/reviews/code-review-rubric-*.md — runtime-mutable (agent-written each pass)
                                          — UNTRUSTED toward scope/merge sinks (an honest slip mis-stamps it);
                                            read as input, never as gate logic (H1)
S3: branch research doc (docs/working/research-*.md) — runtime-mutable (agent-written)
                                          — UNTRUSTED toward build-loop --check's Failure-pattern skip parse
S4: workflow/skill markdown (review-fix-loop.md, SKILL.md, rubric.md) — branch-mutable
                                          — trusted as instructions only after merge; input to the bats test
S5: bats constants (headings, fixed strings) — code-constant — trusted
```

Agent-written text (S1-S3) flows into tiering and scope decisions that end at a merge. The branch moves the exit rule's single statement to the workflow (B2) and adds a demotion path for one class of findings (B1). It assumes the orchestrator can tell a "record" finding from a finding about behaviour or a gate-read line. No new executable trust boundary is added.

## Findings

#### 1. Dropping the 2-clean statement removes the security critic's second pre-merge draw, which the branch's own replacement claim does not cover

**Severity:** Low
**Location:** `skills/code-review/SKILL.md` Stage 1 "Replication is loop-aware" paragraph; Important Reminders first bullet; `docs/working/research-2026-12-01-review-fix-discipline.md` "For the dev cycle"
**Boundary:** B2
**Move:** 5 (invert the access control model: what does the exit rule no longer prevent?)
**Confidence:** Medium
**Legibility-target:** owner (decision-record reconciliation)

Evidence (verbatim):
- removed, SKILL.md: `(which requires **2 consecutive clean passes** before merge) runs **k=1**.`
- added, SKILL.md: `(whose exit rule is [review-fix-loop.md's](../../workflows/review-fix-loop.md#exit-conditions-iterations-13)) runs **k=1**.`
- research doc: `Decision-log row 63's k=3 final pass is what now supplies a second, replicated draw.`
- decision 031 (unchanged): `k=1 + 2-consecutive-clean gives every finding — fact-check *and* critics, not just fact-check — a second independent draw before merge, which is broader resampling than k=3 ever provided (k only replicated the fact-check stage).`
- decision 031: `2-clean scoped as the default for behavior/security/contract-touching branches`

After this branch, no instruction requires a second clean pass. Workflow exit condition 1 is met on one clean iteration, so on a security-touching branch the security critic runs once over the final state. Decision 031 relied on 2-clean to give that critic, not only the fact-check, a second draw. The research doc says row 63's k=3 final pass replaces 2-clean, but k=3 replicates only the fact-check stage, as 031 notes. So a variance-class security finding now gets one draw where 031 priced two. This is recall in a detector (H4), not an enforcement bypass. The workflow, which owns the exit rule, never required 2-clean on main either, so the branch makes the documented rule match the rule a loop already followed. That is why this is rated below the floor rule's Medium: the branch adds no new reachable mechanism; it removes a contradicting statement. The author flagged the 031 conflict for the owner in the research doc and the commit `Notes:`. That note, and the fact-check's "Mostly accurate" on the 031 citation without its proviso, both understate one point: the replacement claim is wrong for the critic stages. This is the owner's call under S1. Removing a round can be proportionate. But the residual risk should be stated accurately when it is recorded.

**Recommendation:** Correct the research doc's line to say row 63's k=3 replaces the second draw for the fact-check stage only, and that critics, security included, now get one draw over untouched code on the final pass. Carry that residual-risk sentence into the owner's decision-log row amending 031 C. Do not add a gate for it.

#### 2. The record-finding 🟢 test asks what a reader would do, but loop records carry lines that a pass or gate reads

**Severity:** Low
**Location:** `skills/code-review/references/rubric.md`, "Findings about the loop's own records are 🟢." paragraph
**Boundary:** B1, B3
**Move:** 11 (enumerate bypasses for a guardrail), 2 (implicit sanitization assumption)
**Confidence:** Medium
**Legibility-target:** orchestrator applying the tier rule

Evidence (verbatim):
- `A finding whose only subject is the review-fix loop's own records (its rubric, research doc or override-log rows) is tiered 🟢 Consider, whatever its mapped tier, unless it misstates a verdict or a fact a reader acts on.`
- `a stale line number, typo or loose wording that changes no such action is 🟢`
- SKILL.md Step 1: `The rubric's stamp is its first line, \`Commit: <sha>\`. If that file exists, its stamp is an ancestor of HEAD ... the scope is \`<sha>..HEAD\``
- pr-prep.md 1: `\`scripts/build-loop.sh --check\` refuses fix(...) commits with neither a new FP-NNN entry ... nor a \`Failure-pattern skip: <reason>\` line in the research doc.`

The carve-out lists the action-bearing items a human acts on: tier, Status cell, count, claim about code. Some lines in the same records are read by machinery instead. In the rubric these are the `Commit:` stamp (it sets the next pass's delta range), the `Loop-pass short-circuit: used at` and `Loop closed at` markers, and `Fact-check runs:`. In the research doc it is `Failure-pattern skip:` / the FP-NNN line, which build-loop `--check` counts. The orchestrator can make an honest slip here. For example, it reads a mis-stamped sha in `Commit:` as a "typo" and tiers it 🟢, and then the next `--loop-pass` reviews a narrower range than the fixes span. The damage is limited. A non-ancestor sha falls back to full-branch scope, and the terminal pass is always full-branch at k=3, so the skipped code is reviewed before merge. That is why this is Low and not higher. A secondary ambiguity: "its rubric" could be read as `skills/code-review/references/rubric.md` (tiering logic) on a branch that edits that file, as this one does. In claude-workflows that file is review logic, not a loop record. This branch's own fact-check finding on the research doc's FP grep line (Incorrect) is a live case. It is the line that justifies the `Failure-pattern skip:` reason, and it is unclear under the new rule whether it keeps its tier.

**Recommendation:** Add to the carve-out "or a line a pass or gate reads (the `Commit:` stamp, marker lines, `Fact-check runs:`, `Failure-pattern skip:`)". Name the loop's rubric by path (`docs/reviews/code-review-rubric-*.md`) so the skill's `references/rubric.md` cannot be read as a loop record.

#### 3. A second exit statement ("0R+0A merge standard") survives the "one exit rule" change (pre-existing)

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md` first-red short-circuit mechanics 4 and 5; `skills/code-review/references/rubric.md` "Fact-check red is scoped by subject" paragraph
**Boundary:** B2
**Move:** 5
**Confidence:** High
**Legibility-target:** branch author

Evidence (verbatim):
- SKILL.md mechanic 4: `Ambers gate merge only on the final pass (0R+0A, decision 031)`
- SKILL.md mechanic 5: `the amber inventory is complete for the 0R+0A merge decision.`
- review-fix-loop.md exit 2: `No Must Fix items remain, but Must Address or Consider items persist. ... needs a filled \`Author note\` in every open 🟡 row`

This confirms the fact-check's escalation. These lines predate the branch and are stricter than exit condition 2. An honest reader who follows them errs on the safe side (they keep fixing ambers), so no defect slips through. The only cost is that the branch's goal, a single exit statement, is not fully met. I list it so the cap and convergence work does not treat it as a second source.

**Recommendation:** In a follow-up, change "0R+0A" in these two places to a link to the workflow's exit conditions, as Stage 1 now does. Not a fix round for this branch.

## Untested bypass candidates

None. The candidates for the two guardrails in scope were traced:
- Record-tier rule (rubric.md): (a) a mis-stamped `Commit:` sha tiered as "typo": traced, see Finding 2. (b) The `Failure-pattern skip:` line in the research doc: traced, see Finding 2. (c) A finding about `references/rubric.md` read as "its rubric": traced, see Finding 2. (d) A false security claim in a research doc ("the gate refuses X"): traced. It is covered by the carve-out's "claim about what the code or a fix does keeps its mapped tier".
- The bats negative guard `(2|two)[- ](consecutive[- ])?clean` (case 5): run against sample strings. It catches "2 consecutive clean passes", "two clean passes", "2-clean" and "N=2 clean". It misses "two successive clean passes" and "a second clean pass". That is a recall limit of a doc pin, not a security control, so it is not a finding.

## Endorsement Claims

- **Claim:** The new bats file passes every repo-derived value to grep as a quoted argument with `-F` fixed strings. The only regex it uses (`-E`) is a constant, so no file content is re-parsed by a shell.
  **Location:** `test/skills/review-fix-discipline.bats` (whole file)
  **Evidence:** read-static
  **Verified:** read all 82 lines. `flat`/`section` take quoted `"$1"`, and awk gets the heading through `-v h=`. Every `grep` has a literal pattern and quoted `"$s"` input. No `eval`, `sh -c` or unquoted expansion.
  **Not verified:** the shared `bats` runtime's handling of `local` plus command-substitution failure under its errexit mode (not exercised with a missing file).
- **Claim:** The touched suites pass at 684c34b7.
  **Location:** `test/skills/review-fix-discipline.bats`, `test/skills/code-review-factcheck-replication.bats`
  **Evidence:** executed
  **Verified:** `timeout 120 bats` on both files, all cases ok (5 + 18).
  **Not verified:** the full suite under `scripts/confine-tests.sh` (the research doc reports no confinement primitive here).
- **Claim:** The new test calls no network-capable binary (`claude`, `curl`, `gh`, `wget`), so it needs no PATH shim.
  **Location:** `test/skills/review-fix-discipline.bats`
  **Evidence:** read-static
  **Verified:** the only commands are tr, awk, grep, head and echo.
  **Not verified:** `scripts/hermeticity-lint --root .` was not re-run in this pass.
- **Claim:** The counter-carry rule only adds pressure toward the cap decision and adds no path that resets the counter.
  **Location:** `workflows/review-fix-loop.md`, "The counter carries across dispatches on one branch." paragraph
  **Evidence:** read-static
  **Verified:** read the whole Hard cap section. The only fresh-counter paths named are a split's new branch and a different branch (line 28's per-loop paragraph, which the fact-check notes is not reconciled in wording).
  **Not verified:** how a new session recovers the count. It relies on the per-iteration header's "reconcile against the prior review artifacts", which I did not test against a real re-dispatch.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The bats file uses grep, awk and tr on repo files with constant patterns. No exec of interpolated text, no deserialization, no fetch.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | 2-clean removal drops the critics' second draw; the stated k=3 replacement covers fact-check only | Low | B2 | `skills/code-review/SKILL.md` Stage 1; research doc "For the dev cycle" | Medium |
| 2 | Record-tier test ignores gate- and pass-read lines in records; "its rubric" is ambiguous | Low | B1, B3 | `skills/code-review/references/rubric.md` record-finding paragraph | Medium |
| 3 | "0R+0A merge standard" is a second, stricter exit statement (pre-existing) | Informational | B2 | `skills/code-review/SKILL.md` mechanics 4-5; `rubric.md` | High |

## Overall Assessment

The change is prose about review policy, and no executable gate depends on it. No build-loop or hook script greps for a clean-pass count. The `Commit:` stamp and marker mechanics are unchanged. The bats file is quoted safely and hermetic. The demotion rule cannot hide a behaviour or security defect as long as the orchestrator applies its carve-out. The gap is that the carve-out names only what a reader acts on, not the record lines that machinery reads (Finding 2). The terminal full-branch k=3 pass limits the damage of a slip there. The most important thing to get right is Finding 1. The branch removes the only statement of decision 031's 2-clean requirement for security-touching branches. That is a legitimate S1 relaxation, and the workflow never enforced 2-clean anyway. But the branch's stated replacement (row 63's k=3) covers only the fact-check, so the owner's amendment to 031 should say that the security critic now gets one draw. Both Low findings can be fixed in place with one sentence each. No findings within the code paths read rise to Medium. Endorsement claims are scoped with their unverified hops named.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/security-review-2026-12-01-review-fix-discipline.md in the worktree, structured per the security-reviewer skill."
- **Answered:** Yes. Saved at that path. Covers the record-finding 🟢 tier (Finding 2: no behaviour or security defect can be demoted under the carve-out, but gate-read record lines are not named), the 2-clean removal (Finding 1: no gate relies on it, but the critics lose the second draw 031 priced), the bats quoting and regexes (clean, endorsed), and the fact-check's escalated 0R+0A second exit statement (Finding 3).
- **Out of scope:** hostile-author paths (constraints S1). The other fact-check accuracy items (the FP grep line, the commit message saying "pins all of the above", the size line) are not security issues, except as noted in Finding 2.
- **Escalate:** the decision-031 C amendment (2-clean superseded) belongs to the owner in `docs/decisions/`. The branch already flags it. Finding 1 asks that the amendment state the critic-stage residual risk correctly.
