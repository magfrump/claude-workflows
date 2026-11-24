# Research: report findings F8 to F12 (five held-back skills)

Brief: `docs/working/briefs/2026-11-20-report-findings-f8-f12.md` (at a8bcff67).
Findings source: `docs/working/research-2026-11-19-regenerate-skill-reports.md`, Dispatch 2, F8-F12.
Branch: `fix/report-findings-f8-f12`. Date: 2026-11-20.

Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'fixture|run.date|date|pattern-miss|wording|conditional|negative-eval'` -> FP-186 (a planted-clean fixture had real holes the model found; check the fixture before calling it skill drift) is the shape of F9 and F12's tc-7.2; FP-093 (instruction surfaces contradict a conditional rule) is the shape of F10. Nothing matched F11 (a fixture whose expected figure depends on the run date), which gets a new entry, FP-187.

Reproduction: restore the held-back reports (`git checkout 577930d5^ -- test/skills/<skill>/output/` for the five skills; 577930d5 is the hold-back commit, so its parent holds the newest reports), then `bats test/skills/{business-plan-critique-moat,test-strategy,yglesias-critique,tech-debt-triage,fact-check}-*.bats test/skills/yglesias-critique/dimensions.bats`: 14 failing cases, as the findings say (moat 4; ts 6; td 2; fact-check eval 14, 20, 21, 22 and edge 6-9, 14; dimensions 6 and 8).

## Verdicts

| Finding | Verdict | Reason | Change |
|---|---|---|---|
| F8 moat tc-moat4 | check-side | The report's judgment is right ("None of the three mechanisms it describes is a network effect"; "All three claimed network effects fall into the weak categories") and uses SKILL.md's own strong/weak framing in other words | The case's pattern also accepts `weak (form\|categor\|kind\|type)` and `(none\|neither) of ... (is\|are) a network effect` |
| F9 test-strategy tc-ts6 | fixture-side | Per FP-186: each high the model gave was a real hole in the "well-tested" parser, so the fixture's claim that nothing meets SKILL.md step 5's high bar was false | Five fixture rounds, each from what the last run found (see the ledger): a `ValueError` catch test; a Kelvin-sign case-fold row; a 64-character input cap (closing a quadratic scan on a unit-less digit run and unbounded echo in two messages); rows on both sides of that new cap, measured after strip; non-space whitespace rows |
| F10 yglesias tc-ygl7 | check-side | SKILL.md says The Cost Disease Check applies "If relevant", and the format suite already lets it be omitted; only `dimensions.bats` required it, on a library-fines draft that is not a cost-diseased sector | `dimensions.bats` requires "cost disease" only when the report has that section (case 6 skips, naming why, otherwise; case 8 drops it from the required list) |
| F11 tech-debt tc-td2 | fixture-side | The model counted the runway from its environment date, so the right answer moved with the run date | The fixture's last line pins today: "Today is 2026-10-05, the day this was written." The regenerated report says "about 12 weeks from 2026-10-05" |
| F12 fact-check tc-3.3 | check-side | SKILL.md Pass 1 rule 6 ("one claim per ID") splits the Denmark-vs-US sentence into two claims, so six checkable claims is what the skill asks for | `max_claims:5` -> `max_claims:6` |
| F12 fact-check tc-7.1, tc-7.3 | check-side | No draft is sent (empty; PNG bytes). SKILL.md has no rule for a missing draft and lets a standalone run ask when the request is ambiguous; "no draft came through, please send it" is the right answer for a real user | New `graceful_decline` KEY_CHECK that reuses `assert_graceful_output` (moved from the edge-case suite to `eval-helpers.bash`, one source for both), which also learns "no readable text"; it counts as a positive check |
| F12 fact-check tc-7.2 | fixture-side | Per FP-186: "The conference room has been reserved for 2pm" is a statement of fact, so counting it was the skill applied correctly | That line is now a request ("Can someone book the conference room for 2pm?"); the regenerated report checks 0 claims |

## Design choices

F12 tc-7.1/7.3 had three or more viable options (divergent design, seeded with the brief and docs/constraints.md):

| Option | Outcome |
|---|---|
| [1] Check accepts a decline or the zero-claim header (chosen) | No regeneration; keeps a positive check; matches what a user should get |
| [2] Skill rule: always print the header with 0 | Changes the skill hash, so all 23 fact-check reports go stale and need regeneration (Q-332 keeps the full fact-check regeneration for the host); forces a report about nothing |
| [3] Runner prompt asks for the header | Same 23-report cost (runner hash), and puts skill behaviour in the harness (S3) |

[1] dominates (Path A).

F11 (tc-td2): [1] pin the date in the fixture (chosen: one regeneration, the expected 87 days holds on any run date, even after the EOL date passes); [2] widen the pattern to any spelled-out runway (still breaks once 2026-12-31 has passed); [3] drop the runway requirement (weakens the case). [1] dominates. The F7 widening of the runway pattern stays as it was.

One-line notes for the rest: F8 and F10 are check-side because a skill change would stale every report of that skill to fix a pattern the reports already satisfy in substance; F9 is fixture repair rather than loosening `no_field:Priority=high`, per FP-186 and eval-criteria.md's own note.

## Regeneration ledger

Fixture changes stale only that fixture's stamp, so only these three were regenerated (headless `claude` 2.1.330 in the sandbox, `bash test/skills/generate-reports.bash <skill> <fixture>`); no skill text changed, so no other report went stale. All runs exited 0 with no `.failed` marker.

| Fixture | Runs | Result |
|---|---|---|
| tech-debt-triage tc-td2 | 1 | pass ("about 12 weeks from 2026-10-05"; it also notes the environment date differs) |
| fact-check tc-7.2 | 1 | pass (Total claims checked: 0) |
| test-strategy tc-ts6 | 6 | the dispatch-2 report rated `ValueError` catchability high (fixed first, no run); run 1: Kelvin case fold named under "unknown unit"; run 2: quadratic digit scan high plus unbounded echo; run 3: the boundary of run 2's new cap high (a hole the repair made); run 4: trailing newline/CRLF high; runs 5 and 6 on the final fixture both pass. Each failure was a real hole the next round closed. The committed report is run 6 |

Every other report is restored unchanged from 577930d5^ (b4f458c9 for fact-check, 0d51e240/956bb566 for the others).

## Review

One review round (a fresh subagent, given the diff): nothing blocking. Fixed: the cost-disease case now checks the section body, not the heading (it could not fail); tc-td2's EOL alternative now accepts only a runway near the pinned 87 days; `graceful_decline`'s bare "empty" now has to refer to the input; `\b` before `(is|are)` in the moat pattern; a shadowing note in code-fact-check-edge-cases.bats; the tc-ts6 CLAIM_ACCURACY comment; this doc's round counts.

Re-review of those fixes: nothing blocking; the aggregate dimensions case had the same heading hole and now fails on a missing body phrase directly; the tc-td2 comment no longer overstates the narrowing. Rubric: docs/reviews/code-review-rubric-2026-11-20-report-findings-f8-f12.md.

## Tests

All five skills' report suites pass on the restored and regenerated reports: moat 7+18, test-strategy 6+19, yglesias 7+9 and dimensions 8 (+3 offline), tech-debt 6+16, fact-check 23+20+22. New `test/skills/eval-helpers-graceful-decline.bats` (5 cases: positive check, decline passes, header passes, blank fails, analysis without a decline fails); the other eval-helpers suites still pass. `scripts/hermeticity-lint --root .` passes (151 files). `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.", so the run relies on `scripts/run-tests.sh` (inside the health check) plus the lint. `scripts/health-check.sh` passes ("All checks passed."); its only NOT RUN report suites are code-review's and draft-review's, which have no generator.

## Still failing

None of the five skills' cases. No reports are held back.
