Commit: 99f4f0ae
Loop-pass short-circuit: used at 99f4f0ae

# Code Review Rubric

**Scope:** the hand-written part of merge 58efb632 (`fix/report-findings-f8-f12`, 16 files under `test/skills/`), code already on main, read at this branch | **Reviewed:** 2026-11-26 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

This is the review-fix loop the unit skipped (the owner's answer Q-384: "[1] and run full review-fix-loops on the changes that skipped it"). Every pass is a run of the code-review skill. The loop is not closed yet: the status above is the state after pass 2's fixes; the final confirming pass, with the full panel, is next.

Fact-check runs: 1, 1

Passes so far:

- **Pass 1** (`--loop-pass`, reviewed at 0830c605; scope: `git diff 58efb632^1 58efb632 -- . ':!docs' ':!test/skills/*/output/*'`, the 16 files read as they stand). One fact-check run (opus), 31 claims: 20 Verified, 9 Mostly accurate, 1 Stale, 2 Incorrect (both comments). No behavioural red, so no short-circuit. Five critics (opus): security, performance, api-consistency, and the two contextual critics the diff selects, test-strategy and tech-debt-triage (16 files). architecture-review was not selected (no module structure change). Stage 2.5 does not run on a loop pass. Delivery: the diff inline in one shared file every agent read whole (diff plus enclosing files is 133 KB, over the 100 KB budget), enclosing files self-read. Tokens: fact-check 169,398; security 113,444; performance 117,034; api-consistency 125,380; test-strategy 145,768; tech-debt-triage 116,880; 787,904 in all. Result: 0 red, 13 amber, 16 green. Fixes: ddba42af (failing tests first), 125fe9fc (the fixes). Fix-drift check on 0830c605..125fe9fc: one "unverified claim" (the 187 bytes of tc-7.3's fixture), checked with `wc -c` and true.

- **Pass 2** (`--loop-pass`, reviewed at 99f4f0ae; scope: the loop-pass default range from this file's stamp, `git diff 0830c605..99f4f0ae -- test/skills`, the pass 1 fixes). One fact-check run (opus), 36 claims: 27 Verified, 7 Mostly accurate, 2 Incorrect. Both Incorrect verdicts are on what a check accepts, not only on a comment, so they are behavioural reds (R1, R2), and the pass stopped there for the fix: the loop's one short-circuit, marked under the stamp above. The critics did not run on this pass (see Skipped Core Critics) and run on the final one. Tokens: fact-check 179,915. Result: 2 red, 6 amber, 3 green. Fixes: 17dfbeaf (failing tests first), 82db3ab8 (the fixes).

The reviewers' reports came back as messages and are not files; what each found is in the rows below and in `docs/working/research-2026-11-26-report-fixtures-review-fix-loop.md`, section 8. `docs/reviews/override-log.md` is not one of this branch's own files, so a declined row's reason is in the row.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | After pass 1's fix, `graceful_decline_re` still passed what its comment said it left out: a refusal ending "No claims." (a bare "no claims" followed by punctuation), and tool errors "draft.md is not readable.", "response content was empty.", "received empty message from upstream." and "unable to find content-type header." Executed on the helper at 99f4f0ae. A failed run with no `.failed` marker would grade as a correct decline. | Tests (integrity) | Incorrect (high confidence), behavioural | Fact-check (pass 2, claims 18a, 18b, 12) | `test/skills/eval-helpers.bash:616-620` (at 99f4f0ae) | for-author | — | ✅ Fixed (82db3ab8): "no claims" needs its adjective or its verb; "not readable" removed; only the draft, file, input or text can be the empty thing; "unable to ..." names claims. Tests first (17dfbeaf). The eight committed decline reports still pass. |
| R2 | tc-td2's EOL alternative accepted "2 months" after "under", "less than" or "within", so "end of life on 2026-12-31, under 2 months away" matched: true from any run date after October, the drift the fixture's date pin exists to catch, and the opposite of what the comment said. Executed. | Tests (integrity) | Incorrect (high confidence), behavioural | Fact-check (pass 2, claims 32, 11) | `test/skills/tech-debt-triage/expected-verdicts.bash:54` (at 99f4f0ae) | for-author | — | ✅ Fixed (82db3ab8): 3 months only; two reject lines added first (17dfbeaf). The committed report still passes. |

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand. Each must carry a resolution or a **qualifying author note**. A qualifying note
does not just explain the finding — it records where the deferred work will be found
again, so a yellow finding cannot get lost in the codebase: either (a) a **discoverable
TODO** — a `TODO` comment in code at the finding's site, or a tracked follow-up entry
(issue, `docs/working/questions.md` entry, or similar) the note links to — or (b) a
**concrete revisit trigger** — a named, observable condition under which the finding must
be reopened (e.g. "if this handler starts accepting user uploads", "if p99 > 200ms"). A
note with neither ("known, acceptable for now") is not qualifying; the row stays open for
[next-action derivation](chat-synthesis.md#next-action-derivation).

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `graceful_decline` passed reports that decline nothing. Its pattern was unanchored and several alternatives named no object, so "I cannot process requests of this kind.", "Error: unable to find /tmp/x (ENOENT).", "No content." and "I checked 10 claims" (the substring "0 claims") all passed, and the header alternative matched any line where "claims checked" came before a first digit 0. The unit made this a positive check, which is what exempts tc-7.1 and tc-7.3 from the rule that a refusal must not pass (`test/skills/eval-helpers.bash:615-623` at 0830c605). Executed by three reviewers. | Security (integrity) | Medium; Contested-Soundness (the rule at `eval-helpers.bash:84-86` says a refusal must not pass) | security-reviewer F1; fact-check 6 and 9 (Mostly accurate); test-strategy G1. Convergence: security + fact-check | for-author | — | ✅ Fixed (125fe9fc) | The wordings are `graceful_decline_re`: each names what is missing or is tied to the input, with word boundaries; the header is a line whose value is 0. Tests first (ddba42af): 14 non-declines must fail. Residual: a report that says "no claims." and then judges one still passes; `max_claims:0` and the edge suite's no-verdict assertion are the backstop. |
| A2 | The Cost Disease section was found only at a level-2 heading. SKILL.md's template writes it at level 3, so a report that kept that level, or numbered its headings, read as "section omitted": the keyword test skipped (bats counts a skip as ok) and the aggregate test dropped the keyword (`test/skills/yglesias-critique/dimensions.bats:56-67` at 0830c605). test-strategy ran it: a level-3 heading-only section passed. | Security (integrity) | Medium (confidence Low: every committed report uses level 2) | security-reviewer F2; fact-check 29 (scope note); test-strategy G8 | for-author | — | ✅ Fixed (125fe9fc) | `dimension_section_body` in `critic-dimensions.bash` finds the section at any level, numbered or not, and ends its body at the next heading of the same or a higher level. New suite `dimensions-conditional.bats` runs `dimensions.bats` on hand-written reports. |
| A3 | `assert_graceful_output` had two definitions that disagreed in both directions: the shared one behind the `graceful_decline` check, and a copy in `code-fact-check-edge-cases.bats` that shadowed it and still accepted a bare "empty". The check meant one thing in an eval suite and another in a suite with its own copy (`eval-helpers.bash:225-226`, `:607`; `code-fact-check-edge-cases.bats:76` at 0830c605). | API consistency | Inconsistent | api-consistency F1; tech-debt-triage D1; fact-check 2 (scope note) | for-author | 2026-09-24 `skill-fixtures` C11, Won't-Fix (carry), "overlapping assert helpers": departed from. That row carried overlap that misscored nothing; this unit made one copy the backing of a KEY_CHECK and the two now give different verdicts on the same sentence. | ✅ Fixed (125fe9fc) | One function, which takes the skill; the code-fact-check wordings are a case in `graceful_decline_re`. A call without the skill fails and says so. The four committed tc-c8 reports still pass. |
| A4 | `YGLESIAS_DIMENSION_KEYWORDS` is documented as keywords that "MUST appear", but one consumer treated "cost disease" as conditional by comparing the literal string; renaming the keyword or adding a second conditional one would silently change which keywords are required (`test/skills/critic-dimensions.bash:4,28`; `dimensions.bats:78` at 0830c605). | API consistency | Inconsistent | api-consistency F2; tech-debt-triage D3 | for-author | — | ✅ Fixed (125fe9fc) | `YGLESIAS_CONDITIONAL_KEYWORDS` holds the keyword and its section; the header says so; `dimensions-skill.bats` checks SKILL.md still opens the section with "If relevant". Cowen's "market" is equally conditional in its SKILL.md and stays required: routed (For the dev cycle, item 3). |
| A5 | The criteria say tc-7.1 passes when the skill "declines and asks for the draft", but the check accepts only a list of wordings: "I need the draft before I can start. Could you send it?" fails (`test/skills/fact-check/eval-criteria.md:71`; `expected-verdicts.bash:138-142` at 0830c605). | API consistency | Inconsistent (confidence Medium) | api-consistency F3; test-strategy G4 | for-author | — | ✅ Fixed (125fe9fc) | Fixed by stating the contract, not by widening it: the criteria rows and the Formats entry now say the wording list is the contract and where it lives. Each added wording is another way for a non-decline to pass, so one is added with a test when a report needs it. Revisit trigger: a regenerated tc-7.1 or tc-7.3 report that declines in words the list lacks. |
| A6 | A comment under "in fact-check's wording" quoted a SKILL.md rule ("when the orchestrator allows it") that is in code-fact-check's SKILL.md; fact-check's has no empty-report rule (`eval-helpers.bash:605` at 0830c605). | Documentation | Incorrect (high confidence), comment only | fact-check 7b | for-author | — | ✅ Fixed (125fe9fc) | The comment names both files and what each says. |
| A7 | "every assertion below is absence-only" was untrue: the graceful-handling assertion is positive and fails a blank report (`test/skills/fact-check-edge-cases.bats:22-25`; outside the diff and untrue before it; the same sentence in `code-fact-check-edge-cases.bats`). | Documentation | Incorrect (high confidence), comment only | fact-check 10 | for-author | — | ✅ Fixed (125fe9fc) | Both suites' comments now say all but that assertion are absence-only. |
| A8 | The test name still said "(3-5)" after the unit raised tc-3.3's bound to 6; the committed report has 6 claims (`test/skills/fact-check-eval.bats:84`). | Documentation | Stale | fact-check 12; api-consistency F4 (Minor) | for-author | — | ✅ Fixed (125fe9fc) | Renamed to "(3-6)". |
| A9 | tc-moat4's CLAIM_ACCURACY comment listed "brand, volume pricing and word of mouth"; in the fixture brand and word of mouth are one mechanism and the third is message tuning (`test/skills/business-plan-critique-moat/expected-verdicts.bash:42`). | Documentation | Mostly accurate | fact-check 1 | for-author | — | ✅ Fixed (125fe9fc) | — |
| A10 | Two comments overstated: "a seventh claim means an opinion sentence was checked" (a finer factual split also gives one) and "7.1 and 7.3 send no draft at all" (tc-7.3 sends 187 bytes of a PNG file) (`test/skills/fact-check/expected-verdicts.bash:101,138`). | Documentation | Mostly accurate | fact-check 15b, 16a | for-author | — | ✅ Fixed (125fe9fc) | — |
| A11 | tc-td2's comment said the runway "is 87 days whenever the case runs" and that the pattern "no longer accepts a runway counted from the run date". The committed report still adds a run-date note, and a run within about three weeks of the pin still passes (`test/skills/tech-debt-triage/expected-verdicts.bash:40-45`; `eval-criteria.md:57-58`). | Documentation | Mostly accurate | fact-check 18, 19 | for-author | — | ✅ Fixed (125fe9fc) | The comment says what the pin does and what each alternative accepts; C2 narrows the pattern itself. |
| A12 | "every error branch is in the parametrized reject table": the type check is covered by a separate parametrized test (`test/skills/test-strategy/expected-verdicts.bash:55`). | Documentation | Mostly accurate | fact-check 23 | for-author | — | ✅ Fixed (125fe9fc) | — |
| A13 | "The other six sections carry no such condition": SKILL.md lets any section be omitted; only the per-section "If relevant" is unique to Cost Disease (`test/skills/yglesias-critique/dimensions.bats:54-55` at 0830c605). | Documentation | Mostly accurate | fact-check 28 | for-author | — | ✅ Fixed (125fe9fc) | The comment now says no other section opens with "If relevant". |
| A14 | The suite header said the check "must fail" what a refused, failed or off-topic run leaves, which held only for the lines listed (`test/skills/eval-helpers-graceful-decline.bats:3-9` at 99f4f0ae). | Documentation | Mostly accurate | fact-check (pass 2, claim 12) | for-author | — | ✅ Fixed (82db3ab8) | The header says no wording list can promise that and names what the cases hold. |
| A15 | "The first lines of the four committed fact-check tc-7.x reports": for tc-7.2 and tc-7.4 the quoted sentence is the report's third line, and the lines are hand copies (`eval-helpers-graceful-decline.bats:95-97` at 99f4f0ae). | Documentation | Mostly accurate | fact-check (pass 2, claim 13) | for-author | — | ✅ Fixed (82db3ab8) | — |
| A16 | "Each line held one of the old pattern's unanchored substrings": there were two old patterns; the two bare-"empty" lines passed only the code-fact-check copy (`eval-helpers-graceful-decline.bats:125-128` at 99f4f0ae). | Documentation | Mostly accurate | fact-check (pass 2, claim 14) | for-author | — | ✅ Fixed (82db3ab8) | — |
| A17 | "187 bytes of a PNG file": the fixture is 187 bytes of ASCII text left from a PNG header (`test/skills/fact-check/expected-verdicts.bash:143` at 99f4f0ae). | Documentation | Mostly accurate | fact-check (pass 2, claim 27) | for-author | — | ✅ Fixed (82db3ab8) | — |
| A18 | "The first alternative is the pinned runway itself": it is two alternatives now (`test/skills/tech-debt-triage/expected-verdicts.bash:44-46` at 99f4f0ae). | Documentation | Mostly accurate | fact-check (pass 2, claim 30) | for-author | — | ✅ Fixed (82db3ab8) | Rewritten with R2. |
| A19 | 'A bare "! cmd" line cannot fail a bats test': it does as the last command of a test or helper (`test/skills/yglesias-critique/dimensions-conditional.bats:45-46` at 99f4f0ae). | Documentation | Mostly accurate | fact-check (pass 2, claim 35) | for-author | — | ✅ Fixed (82db3ab8) | — |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The graceful-decline suite did not pin what the unit changed: putting the bare "empty" alternative back passed all 5 tests, deleting the wordings the committed tc-7.1 report relies on passed all 5, and the pairing with `max_claims:0` was never run under fact-check's own heading shape. | test-strategy G2, G3, G5 (executed) | medium, low, low | for-author | — | ✅ Fixed (ddba42af, 125fe9fc): cases for the committed wordings, the non-declines and the pairing under the name fact-check |
| C2 | tc-td2's first alternative paired 12 and 13 with days as well as weeks and had no word boundary, so "only 12 days away" and "just 186 days away" passed as the pinned runway (`test/skills/tech-debt-triage/expected-verdicts.bash:49`; the alternative predates the unit). | test-strategy G6 (executed); security-reviewer (untested candidate) | medium | for-author | — | ✅ Fixed (125fe9fc): 86-88 days or 12-13 weeks, each a whole number; the committed report still passes |
| C3 | tc-moat4's two widened alternatives matched lines that keep the network effect: "None of this changes the fact that the referral loop is a network effect" and "Brand is a weak form of moat, but the network effect here is real" (`test/skills/business-plan-critique-moat/expected-verdicts.bash:43`). | test-strategy G7 (executed); security-reviewer (untested candidate) | low | for-author | — | ✅ Fixed (125fe9fc): "none of the/these ... is a network effect" and "network effects ... weak form/category"; the committed report still passes |
| C4 | The other six keyword tests in `dimensions.bats` grep the whole report, so a section heading alone satisfies each (`test/skills/yglesias-critique/dimensions.bats:30-48,69-71`). | fact-check escalation to test-strategy; test-strategy G9 (executed) | low | for-orchestrator-synthesis | — | Won't-Fix: `yglesias-critique-format.bats` already fails a headings-only report on main (its body-keyword test; test-strategy ran both), so these greps are a second, weaker look, not a hole |
| C5 | tc-3.3's `max_claims:6` is a count: five factual claims and one opinion claim would pass (`test/skills/fact-check/expected-verdicts.bash:103`). | test-strategy G10 (reasoned, not run) | low | for-orchestrator-synthesis | — | Won't-Fix: a content check on which sentences were checked is a new check that needs the committed report graded against it; the count is what the criteria promise |
| C6 | The comment listing what counts as a positive check, and the table test naming every positive check, both omitted `graceful_decline`; the check and its function have different stems (`test/skills/eval-helpers.bash:94-96`; `eval-helpers-freshness.bats:431-433`). | api-consistency F5 | Minor | for-author | 2026-09-24 `skill-fixtures` C5, Deferred, check-name drift: inherited for the stem; not re-flagged | ✅ Fixed (125fe9fc): the comment and the table test name it; no rename |
| C7 | Long single-line pattern alternations are edited by hand each review round and nothing pins what each accepts or rejects (about 30 KEY_CHECK lines over 300 characters, repo-wide; tc-td2 and tc-moat4 were edited five times on 2026-11-20). | tech-debt-triage D2 | Medium carrying cost | for-author | — | ✅ Fixed for tc-td2 and tc-moat4 (ddba42af: `eval-helpers-cites-patterns.bats`); Deferred for the rest, routed (For the dev cycle, item 1) |
| C8 | The same expectation is stated in three places per case (criteria, the KEY_CHECK comment, the test name), which produced A8. | tech-debt-triage D5 | Medium carrying cost | for-automated-gate | — | Deferred: the critic's own call is to carry it, since a gate over prose criteria costs more than an occasional stale test name. Revisit trigger: a stale restatement leads someone to loosen or tighten the wrong check |
| C9 | The tc-ts6 negative fixture is checked only by model runs: no committed suite runs its own test table (pytest is not installed), and each repair has needed a fresh run. | tech-debt-triage D6 | Medium carrying cost | for-orchestrator-synthesis | — | Deferred, routed (For the dev cycle, item 2). Revisit trigger: the next edit to `tc-ts6-duration-parser.py` |
| C10 | Measured cost of the unit's test code: the new suite about 0.35 s per health check; the widened moat pattern 23 ms more per call (and 0.58 s faster on its own report, which now matches early); `assert_graceful_output` 1.0 to 3.8 ms per call; one test's `setup` builds a stamp it never reads. No pattern backtracks badly. | performance-reviewer F1 to F4 | Low, Informational | for-orchestrator-synthesis | 2026-09-24 `skill-fixtures` C9, Deferred, `format_check` spawning a nested bats: not applicable here | Won't-Fix: the critic measured each and recommends no change at this size |
| C11 | Report text reached `echo`, which reads a report that is only "-n" as an option; it fails closed (`test/skills/eval-helpers.bash:615,621,626` at 0830c605). | security-reviewer F3 | Informational | for-orchestrator-synthesis | — | ✅ Fixed (125fe9fc): `assert_graceful_output` and `dimension_section_body` use `printf '%s\n'` |
| C12 | The tc-ts6 fixture's 64-character cap counts the lowercased text, so 40 capital dotted I characters are rejected as "80 characters", and error positions refer to the lowercased text (`test/skills/test-strategy/fixtures/tc-ts6-duration-parser.py:34-38`). | performance-reviewer (note); fact-check 25 (scope note) | Informational | for-orchestrator-synthesis | — | Deferred, routed (For the dev cycle, item 2): a fixture edit makes the committed report stale, and this loop regenerates nothing |
| C13 | A long off-topic answer that quotes the empty prompt ("The text after ... is empty. Anyway, here is an essay") passes `graceful_decline` through the "is empty" alternative. | security-reviewer (untested bypass candidate) | — | for-author | — | Won't-Fix: the committed tc-7.1 report relies on that alternative, and a regex cannot tell the two apart. Revisit trigger: a committed report that declines and then analyses |
| C14 | `load_edge_report` re-checks the `.failed` marker that `load_eval_report` already fails on; the lines never run (`test/skills/fact-check-edge-cases.bats:26-33`; predates the unit). | tech-debt-triage D4 | Low carrying cost | for-author | — | Won't-Fix: inert and older than the unit; the comment above it now says it is a second look at the same marker (A7) |
| C15 | `yglesias-critique-format.bats` also finds sections only at level 2, for every section: a section demoted to level 3 with no keyword in its body passes the format suite too (test-strategy ran it on a mutated report). | test-strategy G8 | low | for-author | — | Deferred, routed (For the dev cycle, item 4): that suite is not one of the unit's files |
| C16 | A report with a "Total claims checked: 0" header and a level-3 "### Verdict for C1" heading passes `graceful_decline` with `max_claims:0`, because the claim count reads level-2 headings only. | test-strategy G1 (last case, executed) | medium | for-author | — | Won't-Fix: `claim_heading_re` predates the unit, and for tc-7.1 and tc-7.3 the edge suite's no-verdict-field assertion fails such a report on main |
| C17 | tc-moat4's pattern still matches some lines that keep the network effect: "None of these objections changes the fact that the referral loop is a network effect." and "The network effects are strong, not a weak form of moat." | fact-check (pass 2, claim 2, scope note; executed) | — | for-author | — | Won't-Fix: no pattern reads negation; the case also needs a Weak or Absent verdict on the lens (`verdict_match`), which a report that keeps the network effect does not give |
| C18 | `dimension_section_body` matches a heading by prefix ("The Cost Disease Checklist" counts) and takes a "# " line inside a fenced code block for a heading, ending the body early. | fact-check (pass 2, claim 7, scope note; executed) | — | for-author | — | Won't-Fix: critique sections hold prose, and the format suite's own section reader has the same two limits. Revisit trigger: a committed report with a fenced block inside a conditional section |
| C19 | The new pattern suite's `cites` helper reads the first `cites_pattern` of a KEY_CHECK and cuts it at ";;", which equals `eval_fixture` for tc-td2 and tc-moat4 but not for a KEY_CHECK with two patterns. | fact-check (pass 2, claim 9, scope note) | — | for-orchestrator-synthesis | — | Won't-Fix: both cases it runs have one pattern, and the helper fails loudly when it finds none. Revisit trigger: a case with two patterns is added to that suite |

The **Status** column is the cheapest calibration instrument in this document. 🟢 is ~70%
of everything the pipeline emits, and it was the only tier with no disposition recorded —
so three quarters of the corpus was unadjudicatable after the fact and precision in the
advisory band could never be estimated. Mark each row `🟢 Open`, `Fixed`, `Won't-Fix`, or
`Deferred` as it is resolved; a `Won't-Fix` here should also become an override-log row.

---

## ↩️ Considered Overrides

Rows lifted from `docs/reviews/override-log.md` that matched the current diff per the
Step 3.5 scan. Each row records how the current run treated the prior call.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `skill-fixtures` / 2026-09-24 (C5) | Eval check-name drift in `test/skills/eval-helpers.bash` | 🟢 Consider → Deferred | "Renames touch 22 expected-verdicts files and no report has been generated yet; do it with the first calibration pass" | Inherited: the `graceful_decline` / `assert_graceful_output` stem difference is not re-flagged (C6). |
| `skill-fixtures` / 2026-09-24 (C11) | Misc minors, among them overlapping assert helpers | 🟢 Consider → Won't-Fix (carry) | "Each critic itself rated these carry/defer; none misscores a fixture today." | Departed from for A3: the two `assert_graceful_output` copies give different verdicts on the same sentence, and one now backs a KEY_CHECK. |
| `skill-fixtures` / 2026-09-24 (C9) | `format_check` spawns a nested bats per eval case | 🟢 Consider → Deferred | "Unmeasured; no reports exist yet." | Not applicable: the unit adds no `format_check`; performance measured the suites and found nothing to fix (C10). |

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.
Every row carries `Evidence` and has passed the Confirmed-Good cross-check — see
[Confirmed Good is a claim, not an output](#confirmed-good-is-a-claim-not-an-output).

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| At 0830c605, each of the graceful-decline suite's five tests fails under a mutation of the behaviour its name states (positive check, dispatch, blank report, header, always-pass). | ✅ Confirmed | `test/skills/eval-helpers-graceful-decline.bats:36` (at 0830c605) — "graceful_decline counts as a positive check"; FC claim 5 (executed: five mutants of a copied helper, each failing at least one test) | fact-check | for-orchestrator-synthesis |
| The tc-ts6 fixture's 59 table cases pass against its parser, and the 64-character cap sits before the token scan. | ✅ Confirmed | `test/skills/test-strategy/fixtures/tc-ts6-duration-parser.py:37` — "if len(s) > MAX_LENGTH:"; FC claim 21 (executed under a pytest stub) | fact-check | for-orchestrator-synthesis |
| 2026-10-05 to 2026-12-31 is 87 days, and tc-td2's last line pins that date. | ✅ Confirmed | `test/skills/tech-debt-triage/fixtures/tc-td2-statement-renderer.md:54` — "Today is 2026-10-05, the day this was written."; FC claim 17 (executed) | fact-check | for-orchestrator-synthesis |

The critics' own endorsements (security: the blank-report rejection, patterns reaching grep as operands, the temp tree; performance: the cap placement, no super-linear pattern) were routed for verification and stay pending until the final pass's Stage 2.5.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

Pass 1: all core critics ran; no skips applied. Pass 2:

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | loop-pass short-circuit (behavioral red confirmed) | fact-check claims 18b and 32 at 99f4f0ae; no enforcement file in the diff |
| performance-reviewer | loop-pass short-circuit (behavioral red confirmed) | the same |
| api-consistency-reviewer | loop-pass short-circuit (behavioral red confirmed) | the same |
| tech-debt-triage (contextual) | loop-pass short-circuit (behavioral red confirmed) | the same |

---

## 🧩 Composition check

Multi-source co-located clusters found by the Fragment-Composition cross-check, with
the forced question's disposition for each.

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `test/skills/eval-helpers.bash:600-628` | FC 6, 7b, 9; security F1, F3; api F1, F3; test-strategy G1 to G5; tech-debt D1; performance F3 | distinct defects: the loose pattern (A1), the second definition (A3) and the misplaced quote (A6) each state their own mechanism and fix |
| 2 | `test/skills/yglesias-critique/dimensions.bats:50-90` | FC 28, 29; security F2; api F2; test-strategy G8, G9; tech-debt D3 | distinct defects: heading-level detection (A2), the string-compared exception (A4) and the comment (A13) |
| 3 | `test/skills/tech-debt-triage/expected-verdicts.bash:40-49` | FC 18, 19; test-strategy G6; tech-debt D2; performance F2 | distinct defects: the comment's overstatement (A11) and the first alternative's pairing (C2) |
| 4 | `test/skills/business-plan-critique-moat/expected-verdicts.bash:42-43` | FC 1; test-strategy G7; tech-debt D2; performance F1 | distinct defects: the comment (A9) and the widened alternatives (C3) |

Pass 2: no multi-source co-located clusters qualified (one source, the fact-check).

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
