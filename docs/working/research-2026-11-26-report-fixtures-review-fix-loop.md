# Research: a full review-fix loop for the report-findings change to the skill test helpers

- **Goal**: Give the hand-written part of the merged unit 58efb632 (`fix/report-findings-f8-f12`, 16 files under `test/skills/`) the full review-fix loop it skipped: every pass a code-review skill run, every open red and amber row fixed or routed, fixes tests first.
- **Problem framing**: The unit merged on 2026-11-20 after two passes by one hand-briefed reviewer, below the review policy on record, so defects a full pass would have found may be on main in the skill test helpers. Considered and discarded: "the unit's tests are green, so the review debt is only paperwork" (green suites say the committed reports pass the checks, not that the checks can fail when they should, which is what a review of a test helper is for).
- **Project state**: a review record, and fixes to test helpers, tests and fixtures under `test/skills/` · loop 5 of five in the roadmap item "Agent: full review-fix loops for the changes that merged on one-reviewer passes" · not blocked (cite: docs/working/briefs/2026-11-26-report-fixtures-review-fix-loop.md)
- **Task status**: complete (three review passes, the loop's cap; the final pass was not clean and its fixes are unreviewed; seven items routed to the dev cycle)

Words used here. The **unit** is merge commit 58efb632 of branch `fix/report-findings-f8-f12`. Its **hand-written part** is what `git diff 58efb632^1 58efb632 -- . ':!docs' ':!test/skills/*/output/*'` prints: 16 files, 195 lines added and 51 removed. A **report** is a file `test/skills/<skill>/output/<fixture>.report.md` that a headless model run wrote; its **stamp** is the `<fixture>.stamp` file beside it. The **owner's answer** is Q-384 (the archived question on review policy after the review measurement): "[1] and run full review-fix-loops on the changes that skipped it"; decision-log row 90 in `docs/decisions/log.md` records it.

## 1. What exists

The unit closed five findings (F8 to F12) of an earlier report-regeneration run. Its hand-written changes, as they stand on main [observed: no commit after 58efb632 touches any of the 16 files, `git log 58efb632..HEAD -- <the 16 files>` prints nothing]:

| File | What the unit changed |
|---|---|
| `test/skills/eval-helpers.bash` | New `graceful_decline` KEY_CHECK: `key_check_has_positive` counts it as a positive check (line 107), `eval_fixture` dispatches it to `assert_graceful_output` (line 225), and that function moved here from `fact-check-edge-cases.bats` (lines 600-628) with a narrower "empty" alternative and a new "no readable text" one |
| `test/skills/eval-helpers-graceful-decline.bats` | New suite, 5 cases, on a throwaway skill tree under a temp dir |
| `test/skills/fact-check-edge-cases.bats` | Drops its own `assert_graceful_output` for the shared one |
| `test/skills/code-fact-check-edge-cases.bats` | A comment: its own `assert_graceful_output` shadows the shared one on purpose |
| `test/skills/fact-check/expected-verdicts.bash` | tc-7.1 and tc-7.3 use `graceful_decline;;max_claims:0`; tc-3.3 allows 6 claims, not 5; the header documents the new check |
| `test/skills/fact-check/eval-criteria.md`, `fixtures/tc-7.2-no-claims.md` | Criteria reworded to match; the one factual sentence in tc-7.2 became a request |
| `test/skills/yglesias-critique/dimensions.bats`, `test/skills/critic-dimensions.bash` | "cost disease" is required only when the report has The Cost Disease Check section, and then in the section's body |
| `test/skills/tech-debt-triage/expected-verdicts.bash`, `eval-criteria.md`, `fixtures/tc-td2-statement-renderer.md` | The fixture pins today to 2026-10-05; the runway pattern accepts only runways near 87 days |
| `test/skills/test-strategy/fixtures/tc-ts6-duration-parser.py`, `expected-verdicts.bash`, `eval-criteria.md` | The "well-tested" parser fixture gained a 64-character cap and rows that close five real holes |
| `test/skills/business-plan-critique-moat/expected-verdicts.bash` | tc-moat4's pattern also accepts "weak categories" and "none of ... is a network effect" |

How the pieces connect [observed, `test/skills/eval-helpers.bash`]: a `<skill>-eval.bats` case calls `eval_fixture <skill> <fixture>`, which reads `KEY_CHECK[<fixture>]` from `<skill>/expected-verdicts.bash`, refuses a fixture with only absence checks (`assert_positive_check_or_allowlisted`), loads the report (`load_eval_report`, which fails on a missing report, a `.failed` marker or a stale stamp), then runs each `;;`-separated check. `dimensions.bats` does not use `eval_fixture`; it loads one report through `helpers.bash` and greps it.

**Where the helpers are documented.** The brief names `test/skills/README.md` or the helper's own header. There is no `test/skills/README.md` [observed]. Each check is described in two places today: the comment above its `assert_*` function in `test/skills/eval-helpers.bash`, and the "Formats" or "Check formats used here" list at the top of each `expected-verdicts.bash` that uses it. A fix that changes what a check means updates both.

## 2. The generated files, and how I checked they are generated

The unit added 98 files under `test/skills/*/output/` (49 reports and 49 stamps, 5,038 lines), which the brief sets outside the review and the size count (the owner's answer on the size cap, Q-376: generated report output does not count). The harness that writes them is `test/skills/generate-reports.bash`, which runs headless `claude` once per fixture and writes the report and, beside it, the stamp `report_stamp` computes (`test/skills/runner-contract.bash`: a format line and a sha256 each of the skill directory, the runner and the fixture). The stamp does not hash the report, so a stamp alone cannot show a report's bytes were never edited. What I checked instead [observed, commands run 2026-11-26]:

- **92 of the 98 are byte-identical to files an earlier commit held.** The unit's research doc says the reports were restored from the parent of the hold-back commit 577930d5. For each of the 98 paths I compared the blob at 58efb632 with the blob at `577930d5^`: 92 match. The unit restored them; it did not write them.
- **The other 6 are the three regenerated reports and their stamps** (fact-check tc-7.2, tech-debt-triage tc-td2, test-strategy tc-ts6), which is what the unit's regeneration ledger says. For each, the stamp's `fixture` and `runner` lines at 58efb632 equal the sha256 of the fixture and runner at that commit, and `git log` shows the report was written by exactly one commit (the one that changed its fixture) and never touched again in the unit.
- **Neither review-fix commit of the unit touched an output file.** `git log 58efb632^1..58efb632^2 -- 'test/skills/*/output/*'` lists the five finding commits and one merge of main (which changed none); 7b9c1dc4 and 69511c53, the two commits that answered review findings by hand, are not in it.
- Since the merge, one commit touched these paths: 822308de, which re-stamped five test-strategy reports (another unit's, out of scope per the brief). tc-ts6's stamp is not among the five.

Not checked, and not checkable from the tree: that the three regenerated reports are byte-for-byte what the model printed. Nothing in this loop depends on it.

## 3. Invariants

- **No report is regenerated** (brief criterion 5). A fix that changes what a helper accepts so that a committed report no longer passes is stopped and routed in "For the dev cycle" with the reports it would turn red. Guard: after each fix, the 37 suites that load `eval-helpers` or `critic-dimensions` run against the committed reports [observed baseline at 19b282d8: 363 tests, all ok, exit 0].
- **A fixture change stales its stamp** [observed, `check_report_stamp`]: editing any file under `test/skills/<skill>/fixtures/` makes that fixture's report fail as stale, which only a regeneration clears. So fixture findings (tc-ts6, tc-td2, tc-7.2) can be fixed here only in ways that leave the fixture bytes alone; anything else is routed.
- **`NEGATIVE_ONLY_ALLOWLIST` stays empty** (`test/skills/eval-helpers.bash:92`): every fixture keeps a positive check.
- **The health check's count of report-dependent suites NOT RUN equals main's** (brief criterion 8). Baseline run at 19b282d8: see section 9.
- **Paths**: every change is under `test/skills/`, plus this doc and one rubric under `docs/reviews/`. `docs/reviews/override-log.md` is not this brief's own file, so a declined finding's reason goes in its rubric row's Author note (the rubric reference's status-word table allows that "where the log cannot be edited") and in "For the dev cycle" here.

## 4. Prior art

- The unit's own review record: `docs/reviews/code-review-rubric-2026-11-20-report-findings-f8-f12.md` (4 amber rows, 5 green, all fixed) and `docs/working/research-2026-11-20-report-findings-f8-f12.md`. That file leaves no red or amber row open, so this loop's rubric needs no Carried forward table.
- `test/skills/eval-helpers-empty-report.bats`, `-gating.bats`, `-freshness.bats`: suites that build a throwaway skill tree under a temp dir and call `eval_fixture`; `eval-helpers-graceful-decline.bats` follows them, and new cases for a helper fix go in the suite that covers that helper.
- The rubric reference's rule "Review of code already on main" (`skills/code-review/references/rubric.md`): the commit that adds the rubric lands only after every open red and amber row is fixed or routed, and fixing the small ambers counts.

## 5. Gotchas

Failure-pattern grep: FP-060, FP-156, FP-168, FP-172, FP-186, FP-187 (see Prior failures section)

The grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'fixture|graceful|pattern-miss|false.pass|cannot.fail|vacuous|shadow|skip|eval-helpers|test/skills|regex|ERE|unanchored|substring'`, then read for the entries about a test check that cannot fail or a report fixture.

- `eval-helpers-graceful-decline.bats` points `BATS_TEST_DIRNAME` at a temp tree, so `load_eval_report` reads the throwaway skill, and the stamp it writes in `setup` is computed from that tree.
- `assert_graceful_output` is defined twice: the shared one, and a different-worded one in `code-fact-check-edge-cases.bats` that shadows it for that suite only. A change to the shared one does not reach code-fact-check's edge cases.
- pytest is not installed in the sandbox [observed], so tc-ts6's own test table cannot be run as pytest runs it; the unit's review ran it under a shim.
Failure-pattern skip: no entry is added because docs/failure-patterns.md is outside this self-merge brief's paths; the one reusable shape the fixes surfaced is written out under "For the dev cycle", item 7, for the cycle to add.

- `scripts/confine-tests.sh --probe` exits 3 here; its first line is "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So this loop relies on `scripts/run-tests.sh` plus `scripts/hermeticity-lint --root .`, as criterion 8 allows.

### Prior failures

- FP-060, FP-156, FP-168 (a bare-word or bare-substring grep that something unrelated satisfies; a bats assertion that cannot fail): the shape to look for in every pattern the unit widened, and what the unit's own A1, A2 and A4 were.
- FP-172 (a failed generation leaves an empty report and absence-only checks pass): why `graceful_decline` counting as a positive check deserves a hard look, since it is what lets tc-7.1 and tc-7.3 through `assert_positive_check_or_allowlisted`.
- FP-186, FP-187 (a planted-clean fixture had real holes; a fixture's expected figure moved with the run date): the unit's own two patterns, behind F9 and F11.

## 6. Design choices

None has three or more viable options, so each gets a one-line note.

- **What pass 1 reads**: the unit's hand-written diff (`58efb632^1..58efb632`, the two pathspec exclusions above), with the 16 files read as they stand on main. The other reading, the files alone with no diff, would lose which lines the unit is answerable for.
- **What the final confirming pass reads**: the same 16 files plus any file this loop adds, as they stand at this branch's tip, with one diff from `58efb632^1` to the tip over those paths, so the unit's change and this loop's fixes are read together (brief criterion 3).
- **Where the plan lives**: in section 7 of this doc, as the last self-merge loop did; a separate plan and checkpoint file for a review loop whose steps are fixed by the brief would add two files that say the same thing.
- **Rubric file name**: `docs/reviews/code-review-rubric-2026-11-26-report-fixtures-review-fix-loop.md`, the brief's stem, which is the name the build-loop gate takes as this brief's own review file.
- **Commit subjects**: tests land as `test(skills): ...` before the `fix(test): ...` commit they pin.

## 7. Plan

Approach: run the review-fix loop of `workflows/pr-prep.md` step 3 on code already on main, under `workflows/review-fix-loop.md`'s cap of three iterations.

1. Commit this doc (research and plan).
2. Iteration 1: `/code-review --loop-pass` on the unit's hand-written diff, files read at main. Write the rubric. Triage; for each red or amber, a failing test first in the suite that covers the helper or criterion, then the fix, then one mutation that makes the new or touched assertion fail (criterion 6), recorded in section 8.
3. Run the 37 suites after each fix batch. A committed report that turns red stops that fix (criterion 5).
4. Iteration 2: `/code-review --loop-pass --range <pass-1 commit>..HEAD` on the fixes. Triage and fix as above.
5. Final confirming pass: `/code-review` with no `--loop-pass`, three fact-check runs, over the 16 files and this loop's fixes together.
6. Close: rubric rows fixed or routed, `Fact-check runs:` line, "For the dev cycle", hermeticity lint, shellcheck and the full health check, brief Status to done, marker.

Implementation order: `1 → 2 → 3 → 4 → 5 → 6` (each step reads the last one's result).

Size estimate: unknown until pass 1; the unit's own review found 9 rows, so expect fixes of tens of lines, well under the 800-line re-check limit.

Test specification: written per finding after pass 1, in section 8, one row per fixed row: the test, the suite, and the mutation that turns it red. `test-strategy` auto-invoke: not run; the tests here are dictated by review findings, each of which names the behaviour to pin.

Failure modes considered (`/pre-mortem`: not triggered, no enforcement file, under 500 lines, no trust boundary; `/architecture-review`: not triggered, one module, `test/skills/`):

| Failure | Guard |
|---|---|
| A tightened pattern turns a committed report red, and the fix is kept by regenerating | Step 3 runs every report-dependent suite on the committed reports; criterion 5 stops the fix |
| A fixture edit stales a stamp | Invariant 2: no fixture bytes change; `eval-helpers-freshness` semantics checked by running the skill's eval suite |
| A new test cannot fail | Criterion 6: one mutation per fixed or touched assertion, recorded |
| A finding main already fixed is fixed again | Each finding is confirmed against the file at the branch tip before any edit |

Rollback: `git revert -m 1 <this branch's merge commit>` on main undoes every change; nothing here reaches an installed copy, a schema or a generated report, so nothing else needs undoing.

### Token estimate (criterion 7, written before the first pass)

I expect about **1.4M tokens** for the whole loop, against the 2.2M the cycle estimates for a 390-line unit. Why: the measured full pass on the board unit (Q-384's measurement, `runs/review-arms/q377-2026-11-25/results.md`) cost 1,267,118 tokens for three fact-check runs and four critics on a larger diff. This unit is about 250 changed lines in 16 small files, and a loop pass makes one fact-check run and may stop at the first red. So: pass 1 about 350k (one fact-check run of about 80k, up to four critics at 60k to 70k each), pass 2 about 250k (the fixes only), the final confirming pass about 500k (three fact-check runs, the full panel), and about 300k for this session's own reading, fixes and test runs. The largest uncertainty is the final pass: the helper file is 847 lines and every critic reads it whole.

## 8. Findings and what was done

The rubric is `docs/reviews/code-review-rubric-2026-11-26-report-fixtures-review-fix-loop.md`; its rows hold each finding's evidence and source. The IDs below are its row IDs: A rows are amber (Must Address), C rows green (Consider). No pass found a red.

### Pass 1 (Iteration 1 of 3; `--loop-pass`, reviewed at 0830c605)

One fact-check run and five critics (security, performance, api-consistency, test-strategy, tech-debt-triage), all opus. 0 red, 13 amber, 16 green.

| Row | Finding, in one line | What was done |
|---|---|---|
| A1 | `graceful_decline` passed refusals, tool errors and "I checked 10 claims" | Fixed: `graceful_decline_re`, every wording names what is missing or is tied to the input; the header alternative is a header line whose value is 0 |
| A2 | A Cost Disease section at any level but "## " read as omitted, so the test skipped | Fixed: `dimension_section_body` finds it at any level, numbered or not |
| A3 | Two `assert_graceful_output` definitions that disagreed, one behind a KEY_CHECK | Fixed: one function that takes the skill (see the design choice below) |
| A4 | A "MUST appear" keyword array with one entry made conditional by a string compare | Fixed: `YGLESIAS_CONDITIONAL_KEYWORDS`, and a guard that SKILL.md still says "If relevant" |
| A5 | The criteria promise "declines and asks for the draft"; the check accepts a wording list | Fixed by stating the contract in the criteria and the Formats entry; not widened |
| A6 | A comment quoted a rule from the wrong SKILL.md | Fixed |
| A7 | "every assertion below is absence-only" was untrue (outside the diff) | Fixed in both edge-case suites |
| A8 | Test name still said "(3-5)" | Fixed: "(3-6)" |
| A9 to A13 | Five comments that overstated or misnamed (moat, fact-check ×2, tc-td2, tc-ts6, yglesias) | Fixed |
| C1 | The graceful-decline suite did not pin the unit's own narrowing | Fixed: cases for committed wordings, non-declines, the pairing |
| C2 | tc-td2's first alternative matched "12 days" and "186 days" | Fixed: 86-88 days or 12-13 weeks, whole numbers |
| C3 | tc-moat4's widened alternatives matched lines that keep the network effect | Fixed |
| C6 | The positive-check comment and table test omitted `graceful_decline` | Fixed |
| C7 | Long patterns have no accept/reject samples | Fixed for tc-td2 and tc-moat4 (new suite); the rest routed |
| C11 | Report text through `echo` | Fixed where the loop touched it |
| C4, C5, C10, C13, C14, C16 | Heading-only keyword greps; a count-only bound; measured costs; a quoting bypass; an inert re-check; level-3 verdict headings | Not fixed; each row gives the reason |
| C8, C9, C12, C15 | Three statements per expectation; tc-ts6 checked only by model runs; its cap counts lowercased text; the format suite's level-2 sections | Deferred; C9, C12 and C15 are routed below |

**Design choice for A3** (three viable options, so divergent design, seeded with the constraints and the brief):

| Option | What it means | Against the constraints |
|---|---|---|
| [1] Rename the code-fact-check copy | Two functions with two names; `graceful_decline` always means the fact-check wording | Leaves two regimes for one job (S3), and a code-fact-check case that adopts the check is graded on prose wording ("no comments or docstrings" fails) |
| [2] One function that takes the skill (chosen) | Shared wordings plus a per-skill case, as `claim_heading_re` already does; the copy is deleted | One code path and one source of truth (S3); about 30 lines; the code-fact-check suite loses its bare "empty" too, checked against its four committed reports |
| [3] One union pattern for every skill | Every skill accepts every wording | Loosens fact-check's check ("not code", "no comments" would pass for a prose draft), against the point of A1 |

[2] dominates (Path A): it is the only one that leaves the check with one meaning and loosens nothing.

One-line notes for the other choices: A5 is fixed by stating the contract and not by widening the list, because each added wording is another way for a non-decline to pass; the Cowen keyword "market" is recorded and routed, not changed, because no cowen file is in the unit; the dimension helpers moved into `critic-dimensions.bash` so a suite can test them on hand-written reports.

**Tests first, and a mutation for each fixed or touched assertion** (criterion 6). ddba42af added the cases; 11 of its 23 were red before 125fe9fc. Each mutation below was applied to the fixed code alone, the named suite run, and the file restored [observed, 2026-11-26]:

| Mutation | Tests it turns red |
|---|---|
| Put a bare "0 claims", "no content", "empty", or "cannot process"/"unable to find" alternative back (four mutations) | "refusals, tool errors and analysing reports fail" (each) |
| Let "no claims" match with no end of clause after it | the same test |
| Drop "no draft (came/was)" | "the committed reports' decline wordings pass" |
| Restore the old header pattern | "only a header line whose value is 0 counts as the zero-claim header" |
| Default the skill to fact-check when it is missing | "the assertion needs the skill name" |
| Give every skill the code-fact-check wordings | "each skill's own wording passes for that skill only" |
| `eval_fixture` stops calling the assertion | "a blank report fails", "a report that analyses content without declining fails" |
| `graceful_decline` no longer counts as positive | 8 tests, among them the freshness suite's "which checks count as positive" |
| The code-fact-check edge suite calls the assertion with no skill | its four "output indicates graceful handling" tests |
| Section found only at "## " | "section at another heading level ...", "the phrase in a later section ..." |
| Heading number not stripped | "numbered section heading is still a section ..." |
| Body ends at any heading | "a subsection inside the section belongs to its body" |
| Keyword test greps the whole report; aggregate skips the body check (two mutations) | "section present, phrase only in the heading: both fail" and the level and number cases |
| The conditional entry names an unconditional section | "each conditional keyword's section opens with \"If relevant\" in SKILL.md" and 6 more |
| tc-td2's first alternative as before | "tc-td2: a runway counted from a later run date does not match" |
| tc-td2 loses 12-13 weeks | "tc-td2: a runway counted from the pinned date matches" |
| tc-moat4's alternatives as before; tc-moat4 loses "none of the ..." (two mutations) | the two tc-moat4 tests |

All 22 mutations failed at least one test. The fix-drift check (`scripts/lite-review.py --mode fix-drift`, 0830c605..125fe9fc) raised one "unverified claim", that tc-7.3's fixture is 187 bytes of a PNG file; `wc -c` and its first bytes confirm it.

### Pass 2 (Iteration 2 of 3; `--loop-pass`, reviewed at 99f4f0ae, the pass 1 fixes only)

One fact-check run (opus), 36 claims. It found two checks that still accepted what their comments said they rejected. Both are faults in the pattern, not only in the comment, so they are reds, and the code-review skill's loop-pass rule stops the pass there for the fix (its first-red short-circuit, allowed once per loop). The four critics this pass would have run (security, performance, api-consistency, tech-debt-triage) run on the final pass. 2 red, 6 amber, 3 green.

| Row | Finding, in one line | What was done |
|---|---|---|
| R1 | The rewritten decline list still passed a refusal ending "No claims." and four tool-error lines | Fixed: "no claims" needs its adjective or its verb; "not readable" removed; only the draft, file, input or text can be the empty thing; "unable to ..." names claims |
| R2 | tc-td2's EOL alternative accepted "under 2 months", true from any run date after October | Fixed: 3 months only |
| A14 to A19 | Six comments the loop wrote or kept that overstated (what the suite guarantees, "first lines", one old pattern, "a PNG file", "the first alternative", when a bare "! cmd" fails) | Fixed |
| C17, C18, C19 | tc-moat4 still matches some negated lines; the section reader matches by prefix and reads a "# " line in a code fence as a heading; the new suite's helper reads one pattern per case | Not fixed; each row gives the reason and, for C18 and C19, a revisit trigger |

Tests first: 17dfbeaf added eight reject lines and one new test, red before 82db3ab8. Mutations, each applied to the fixed code alone [observed]:

| Mutation | Tests it turns red |
|---|---|
| A bare "no claims" followed by punctuation passes again | "refusals, tool errors and analysing reports fail", "a bare \"no claims\" needs its adjective or its verb" |
| "not readable" back; "content" and "message" can be the empty thing; "empty message" back; "unable to find ... content" back (four mutations) | "refusals, tool errors and analysing reports fail" (each) |
| Drop the adjective form of "no claims" | "a bare \"no claims\" needs its adjective or its verb" |
| tc-td2 accepts 2 months again | "tc-td2: a runway counted from a later run date does not match" |

The fix-drift check on 99f4f0ae..82db3ab8 raised one finding, that the two new "2 months" lines are expected to match. They are in the test whose lines must not match (`all_cite fail`), so the comment, the pattern and the test agree; no edit.

### Pass 3 (Iteration 3 of 3; the final confirming pass, reviewed at 3e9a94ec)

No `--loop-pass`: three fact-check runs on one prompt, merged by the most severe verdict, then security, performance, api-consistency and tech-debt-triage, then one run on the five claims the critics submitted for verification. It read the unit's hand-written files and this loop's fixes together (21 files, 805 changed lines). **It was not clean**: 1 red, 7 amber, 14 green.

All three fact-check runs found that `graceful_decline_re` still passed lines that decline nothing. That is the same finding as A1 (pass 1) and R1 (pass 2), back after two fixes, which `workflows/review-fix-loop.md` calls a stuck loop and answers with a deeper read instead of a third patch. The security critic made that read and the submitted-claims run checked it [observed in their reports; I re-read `test/skills/generate-reports.bash:283-291` and `test/skills/fact-check/runner.bash`]: for a runner that keeps no transcript, which fact-check's is, the generator marks a run failed only when claude exits non-zero or the generation does not finish. A run that exits 0 and prints an error or a refusal becomes a report. So the wording list is the only thing that reads what a tc-7.1 or tc-7.3 report says, and a wording list cannot tell who wrote a line or what kind of statement it is.

| Row | Finding, in one line | What was done |
|---|---|---|
| R3 | The "is empty" wording had no word boundary and an 80-character gap, so "request context was empty", "the input message was empty" and "the draft says the reservoir is empty, but ..." passed | Fixed: the subject word is whole and sits right before the verb; "not text" needs a word end; "not parseable" removed |
| A20 | The wording list is the only content check on tc-7.1 and tc-7.3, because the generator sees only the exit status for fact-check | Split off: For the dev cycle, item 1 |
| A21 | The list's comment promised more than the list does | Fixed: it says what a match shows and what it does not |
| A22 | The zero-claim header took "Total claims" alone and any text after the 0 | Fixed |
| A23 | tc-td2's pinned numbers matched inside a decimal, and the comment called them "the runway itself" | Fixed: guarded on the left; the comment says they are tied to nothing |
| A24, A25 | Test names and comments that claimed a class a pattern does not decide; "a PNG file's header" | Fixed |
| A26 | An endorsement said both greps take `-e`; one did not (safe as it was) | Fixed: both do |
| C20 to C23, C26 | Four criteria or comment lines out of step with the checks; one judgment no test can check | Fixed |
| C24, C25, C27, C28, C29, C31 | A suite's name; a check written twice; awk escapes; measured cost; hand copies and a nested suite; lines that still match the list | Not fixed; each row gives the reason and a revisit trigger |
| C30, C32 | A check tied to tc-7.3's input; two section readers and the Cowen keyword | Deferred, routed below |

**Design choice: what to do with a wording list that three passes each found looser than its comment** (four options, so divergent design, seeded with the constraints and the brief):

| Option | What it means | Against the constraints and the evidence |
|---|---|---|
| [1] Keep narrowing the list | Another round of reject lines | Three rounds did not converge; a refusal-word veto fails the committed tc-7.1 report ("I won't comment on the argument"); each edit costs a review finding (S7: no measured gain) |
| [2] Keep it as a stated positive signal, close the one mechanical gap, write its limits down (chosen) | R3 and A21; no further edits for inputs nobody has seen a run produce | No report turns red, nothing regenerates; the check still fails a blank report and an analysing one; the limit is stated where an editor will read it (S1: a relaxation that states its residual risk is a valid design) |
| [3] Stop counting it as a positive check | tc-7.1 and tc-7.3 go on `NEGATIVE_ONLY_ALLOWLIST` | Drops real signal and re-opens a list the 2026-09-26 audit emptied and said to keep empty; makes neither fixture safer |
| [4] Catch a failed run where the information is: a transcript for fact-check's runner | The generator then reads the result event and marks an error run failed | The right fix, and outside this loop: a runner change makes all 23 fact-check reports stale, and a regeneration is a headless run (criterion 5). Routed as item 1 |

[2] dominates among what this loop may do (Path A), and both critics that weighed the options chose it; [4] is the follow-up, not a rival.

Tests first: 96ea9936 added seven reject lines, two header cases and two decimal lines, red before e4299f25. Mutations, each applied to the fixed code alone [observed]:

| Mutation | Tests it turns red |
|---|---|
| The subject word may sit 80 characters before "empty" again; no word boundary before it (two mutations) | "refusals, tool errors and analysing reports fail" (each) |
| "not text" followed by anything; "not parseable" back (two mutations) | the same test |
| The "is empty" wording removed | "the committed reports' decline wordings pass" |
| The header may carry text after the 0; the label "Total claims" alone accepted (two mutations) | "only a header line whose value is 0 counts as the zero-claim header" |
| tc-td2's numbers match inside a decimal | "tc-td2: lines the pattern must reject" |

The fix-drift check on 3e9a94ec..e4299f25 raised one "unverified claim", that a comment's "first four lines ... last three" does not match its test; the test has seven lines in that order, so no edit.

**What no reviewer has read.** The final pass's fixes (96ea9936, e4299f25). Three passes is the loop's cap. They are pattern edits pinned by the cases and mutations above, comment rewrites, and criteria lines; every suite passes on the committed reports after them.

**Where the helpers' meaning is documented** (criterion 9): `graceful_decline`'s meaning changed, so the comment above `graceful_decline_re` and `assert_graceful_output` in `test/skills/eval-helpers.bash`, the Formats entry at the top of `test/skills/fact-check/expected-verdicts.bash` and rows 7.1 and 7.3 of `test/skills/fact-check/eval-criteria.md` all say what it accepts now. The conditional keyword is documented in `test/skills/critic-dimensions.bash`'s header and at the array.

**Tokens, against the estimate above.** The estimate was about 1.4M for the whole loop. The loop's 16 review agents alone used 2,250,570: pass 1 787,904 (six agents), pass 2 179,915 (one; it stopped at fact-check), the final pass 1,282,751 (three fact-check runs 603,245, four critics 535,631, the submitted-claims run 143,875). That is 1.6 times the estimate before counting this session's own reading, fixes and test runs, which the session cannot measure, and just over the 2.2M the cycle estimates for a 390-line unit, on a unit of about 250 changed lines that the fixes grew to 758. The estimate was wrong in one way: it priced an agent at 60k to 80k, and each used 113k to 212k, because every one read the 847-line helper whole and ran its own probes. Pass 1's six agents used 787,904 (fact-check 169,398; critics 113,444 to 145,768 each), against about 350k expected. The estimate assumed four critics at 60k to 70k; the diff selected five, and each cost about twice that, because every one read the 847-line helper and ran its own probes. No scope has grown, so the loop continues.

## 9. Tests

All observed on this branch on 2026-11-26, after the last fix (e4299f25) and with this doc's final text in the tree.

- **The suites that load the changed helpers**: the 39 suites under `test/skills/` that load `eval-helpers` or `critic-dimensions` (37 at the start, plus the two new ones) pass through `scripts/run-tests.sh`: 383 tests, exit 0, on the committed reports. At the dispatch commit the 37 ran 363 tests.
- **`scripts/hermeticity-lint --root .`**: "158 test file(s) checked, no unstubbed network spawns.", exit 0.
- **shellcheck**: as `scripts/health-check.sh` runs it (`shellcheck -x -e SC1091 -s bash -S warning`), clean on every changed `.bash` and `.bats` file; the health check's own shellcheck gate passes.
- **`scripts/health-check.sh`**: "All checks passed.", exit 0, with "2 report-dependent BATS suite(s) NOT RUN", the same count as at the dispatch commit 19b282d8 (code-review's and draft-review's, which have no generator).
- **`scripts/confine-tests.sh --probe`**: exit 3; its first line is "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.". So the suites ran unconfined through `scripts/run-tests.sh`, with the hermeticity lint, as criterion 8 allows.
- **No report regenerated, no fixture changed**: `git diff --stat 19b282d8 HEAD -- 'test/skills/*/output/*' 'test/skills/*/fixtures/*'` prints nothing.
- **Size**: 758 changed code lines against main (pr-prep step 1a's count), under the review-fix loop's limit of about 800.

One thing went wrong on the way and is worth knowing. A first health-check run failed with "test-strategy: fixture __pycache__ has no expected-verdicts entry": a review agent had run the tc-ts6 fixture with python3 from inside the worktree, which left an ignored `__pycache__` directory in `test/skills/test-strategy/fixtures/`. Git does not show an ignored directory, the health check's fixture count does. I removed it and the next run passed. The agents' brief said the worktree was read-only; python's bytecode cache is a write nobody thinks of as one.

## For the dev cycle

Routed, not fixed. Each is outside what this loop may do (a regeneration, a fixture edit, a file that is not the unit's, or a new check that would land unreviewed).

1. **A transcript for fact-check's runner** (rubric row A20, the one amber split off). Set `FIXTURE_TRANSCRIPT=1` in `test/skills/fact-check/runner.bash`, as three other runners do (arithmetic-eval, divergent-design, matrix-analysis), so `test/skills/generate-reports.bash` reads the run's result event and leaves a `.failed` marker when claude exits 0 on an error. Today it sees only the exit status for fact-check, so the `graceful_decline` wording list is the only thing that reads what a tc-7.1 or tc-7.3 report says. Cost: the runner is a stamp input, so all 23 fact-check reports go stale and need a regeneration (a headless model run; the unit's research doc says the owner's answer Q-332 keeps the full fact-check regeneration for the host). A second gain: `web_search_used` could then read real tool calls instead of a "Sources:" line.
2. **The tc-ts6 fixture** (rows C9, C12). No committed suite runs the fixture's own test table (pytest is not installed; each reviewer ran it under a stub), and its 64-character cap counts the lowercased text, so 40 capital dotted I characters are rejected as "80 characters". Both need a fixture-side change or a new suite; do them before the next edit to `test/skills/test-strategy/fixtures/tc-ts6-duration-parser.py`, with the regeneration that edit needs anyway.
3. **Cowen's "market" keyword** (rows A4, C32). cowen-critique's SKILL.md opens What the Market Says with "If relevant", as yglesias-critique's does for The Cost Disease Check, but `test/skills/cowen-critique/dimensions.bats` requires "market" in every report. It passes only because the report it grades is about a farmers' market; the committed tc-cow6 report, a short one with no section headings, does not hold the word. `YGLESIAS_CONDITIONAL_KEYWORDS` and `dimension_section_body` in `test/skills/critic-dimensions.bash` are the mechanism to reuse.
4. **The format suite reads sections at level 2 only** (rows C15, C32). `test/skills/yglesias-critique-format.bats` skips a section rendered at "### " (the cowen format suite has its own `section_body` with the same rule): a level-3 section with no keyword in its body passes. `dimension_section_body` reads any level; one reader for both would close it.
5. **A check tied to tc-7.3's input** (row C30). tc-7.3 could require the report to name what it was sent (a PNG, an image, binary data), which a refusal or an error does not do. It is a new positive check, so it changes what the case means and wants its own review.
6. **Accept and reject lines for other long patterns** (row C7). About 40 KEY_CHECK lines with a `cites_pattern` are over 300 characters (43 counted on 2026-11-26) and are tested only by whichever report is committed. `test/skills/eval-helpers-cites-patterns.bats` now holds lines for tc-td2 and tc-moat4; add a pattern to it when a review round edits that pattern by hand a second time.
7. **A candidate failure-pattern entry**, for the cycle to add if it agrees (`docs/failure-patterns.md` is outside this brief's paths). Symptom: a wording-list check that each review pass finds looser than its comment, however it is narrowed. Cause: the list stood in for a failure signal the stage before it did not read (a generator that judged a headless run by exit status alone). Fix: state what the list can show, and read the failure where the information is.
8. **The final pass's fixes are unreviewed** (96ea9936, e4299f25), because the loop's cap is three passes. If the cycle wants them read, one code-review pass over `3e9a94ec..` this branch's tip, `test/skills/` only, covers them.

## Files read

Last verified: 2026-11-26

docs/working/briefs/2026-11-26-report-fixtures-review-fix-loop.md
docs/working/research-2026-11-20-report-findings-f8-f12.md
docs/reviews/code-review-rubric-2026-11-20-report-findings-f8-f12.md
docs/working/research-2026-11-25-fact-check-policy-practice.md
docs/decisions/log.md
docs/working/questions-archive.md
docs/constraints.md
docs/failure-patterns.md
skills/code-review/references/rubric.md
workflows/research-plan-implement.md
workflows/pr-prep.md
workflows/review-fix-loop.md
scripts/build-loop.sh
scripts/run-tests.sh
scripts/health-check.sh
test/skills/eval-helpers.bash
test/skills/critic-dimensions.bash
test/skills/runner-contract.bash
test/skills/eval-helpers-graceful-decline.bats
test/skills/fact-check-edge-cases.bats
test/skills/code-fact-check-edge-cases.bats
test/skills/yglesias-critique/dimensions.bats
test/skills/business-plan-critique-moat/expected-verdicts.bash
test/skills/fact-check/
test/skills/tech-debt-triage/
test/skills/test-strategy/
test/skills/generate-reports.bash
test/skills/helpers.bash
test/skills/eval-helpers-freshness.bats
test/skills/yglesias-critique/
test/skills/yglesias-critique-format.bats
test/skills/cowen-critique/dimensions.bats
docs/reviews/override-log.md
skills/code-review/SKILL.md
skills/code-review/references/chat-synthesis.md
skills/code-review/references/override-log.md
scripts/lite-review.py
