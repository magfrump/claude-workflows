Commit: 258c310c

# Architecture Review — fix/critic-report-names (final confirming pass)

**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` (merge base e832cdb4, HEAD 258c310c, full branch)
**Date:** 2026-12-15
**Based on:** Stage-1 merged fact-check `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md` (k=3, 258c310c); pass-2 architecture report at 40b5fa1d (`git show 258c310c:docs/reviews/architecture-review-2026-12-15-critic-report-names.md`)

**Scope check:** in scope under *Data models*. The branch changes the persisted name grammar of every report code-review writes (`<kind>[-r<N>]-<key>.md`). Gate code reads these names: `ownfile` in `scripts/lib/dev-cycle-read.sh`, and `rubric_lines` in `scripts/lib/rubric-check.sh`, which `landings.sh` also calls. The branch does not change either function.

**Trust-boundary cross-reference:** active for F3 only. The source is `docs/reviews/security-review-2026-12-15-critic-report-names.md` (Commit: `40b5fa1d`). The security review predates this diff, so the boundary may be stale. A new security review is being written in parallel. No finding below recommends moving a boundary.

## Earlier architecture findings, rechecked at 258c310c

| Earlier finding | Status at 258c310c | Evidence |
|---|---|---|
| p1 A1: non-loop key missed `rubric_lines`'s dated regex | Holds | `SKILL.md:1321-1323` keeps the `-` after the date. Bats test 8 matches all five key forms against the regex it copies (base run on an archive copy: 27/27 ok across report-names and replication suites). |
| p1 A2 / p2 A2: a review was keyed to a loop by prompt wording, and "in a build loop" no longer matched the `Branch:` route | Holds, with a residue (F3) | `SKILL.md:1299-1301` adds the `Branch:` route and excludes `--pr`. `SKILL.md:1305-1306` redefines "In a build loop" for Output Locations, Step 1 and rubric.md. |
| p1 A3: `ownfile` is a suffix match | Holds (recorded) | Test 7 checks the real `ownfile` both ways. Research doc :166 records the gap and how to tighten it. |
| p1 A4 / p2 A1 (header part): gate libs do not list the new suite | Deferred as intended | Research doc :168 now names both libs. |
| p2 A1: `.pr<N>`/`.<sha>` literals were not tied to the skill | Fixed | `report-names.bats:167-170` greps both examples out of Output Locations. The gate side is still pinned by text, not by behaviour (F2). |

## Dependency Map

- **Rule owner:** `skills/code-review/SKILL.md` § Output Locations (:1293-1329). Step 1 (:112-117), the stage steps (:454, :498, :506-508, :556, :1063, :1068), the short-circuit (:760), Deliverable 2 (:1259) and `references/rubric.md` (:9-12, :17-18, :28, :248, :322) consume it. dev-cycle does not name review files: its brief template says the brief's reviews "land unlisted" (`skills/dev-cycle/SKILL.md:1090-1091`), so code-review is the only writer of the grammar.
- **Skill → gate (by fact, not by call):** two edges. (1) `ownfile`: a loop's names must end `-<stem>.md`. (2) `rubric_lines`: every key must keep `DATE-` after `code-review-rubric-`. The skill names both functions in prose (:1303-1304, :1322-1323). The gate does not depend on the skill. The dependency points from a skill installed in every project to gate code that is also installed (`~/.claude/scripts/lib/dev-cycle-read.sh` exists), so the edge holds outside this repo.
- **Skill → dev-cycle brief grammar:** the stem route reads `docs/working/briefs/<stem>.md` and its column-0 `Branch:` line, both owned by dev-cycle (`skills/dev-cycle/SKILL.md:1086-1087`).
- **Contract tests (consumer side):** `test/skills/code-review-report-names.bats` sources the real `dev-cycle-read.sh` and calls `ownfile` (behavioural). It pins `rubric_lines`'s regex by grepping its text. It holds its own `branch_key` to Output Locations' worked examples. `code-review-factcheck-replication.bats` pins the fact-check path placeholders.
- **Unchanged consumers that read the names by glob:** `test/skills/helpers.bash:101` (`latest_rubric`), `workflows/pr-prep.md:237` (`code-review-rubric-*.md`), and architecture-review's `security-review-*.md` scan. All of them still match the new names. Their "newest by glob order" assumption is recorded as C15 and in the fact-check's caveats.

## Findings

#### F1. Step 1 and rubric.md restate the non-loop key form, and no test ties either copy to Output Locations

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:113-116`; `skills/code-review/references/rubric.md:9-12`; `test/skills/code-review-report-names.bats:66-69`
**Move:** 7 (coupling surface), 2 (responsibility)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
- `SKILL.md:1293-1295`: `**Per-review names.** This is the one statement of the rule; Step 1, the stage steps and` / `[references/rubric.md](references/rubric.md#deliverable-2-code-review-rubric) use it by its` / `` `<key>`. Every file in the tree but `override-log.md` is named `<kind>[-r<N>]-<key>.md`: its `` (the paragraph continues to :1296)
- `SKILL.md:113-116`: `` `<key>` this review's key per [Output Locations](#output-locations): in a build loop, the one file `` / `named after its brief's stem; otherwise the file with the latest date among those whose name is` / ``exactly `code-review-rubric-<date>-_<branch>.md`, `<branch>` this branch written as the key`` / ``writes it (each `/` as `..`). Several dated files for one branch`` (the paragraph continues to :130)
- `rubric.md:9-11`: ``Save this as `docs/reviews/code-review-rubric-<key>.md`, `<key>` this review's key per`` / `[SKILL.md's Output Locations](../SKILL.md#output-locations) (e.g.` / ``` `code-review-rubric-2026-07-29-_feat..auth-tokens.md` for branch `feat/auth-tokens`, or``` (the paragraph continues to :13)
- `report-names.bats:68-69`: ``n=$(grep -rnF -- 'with each `/` written as `..`' "$REPO_ROOT/skills/code-review" | wc -l)`` / `[ "$n" -eq 1 ] || fail "the key rule's defining phrase appears $n times, want 1"` (the test continues to :84)
- Fact-check claim 42 (Mostly accurate) and escalation E1 reach the same result.

Step 1 needs a pattern, not a single key: outside a loop it picks the latest of several dated files. So the restatement is functional, not decorative. It is still a second copy of the non-loop grammar (`-_`, `/` as `..`). It uses different wording ("each `/` as `..`"), so the once-only count in test 3 does not see it. rubric.md's example is a third copy. A probe on an archive copy of 258c310c changed Step 1 to `code-review-rubric-<date>.<branch>.md` (the pass-1 form the gate misreads) and rubric.md's example to the old `-feat-auth-tokens` slug. All 27 tests in `code-review-report-names.bats` and `code-review-factcheck-replication.bats` still passed. The coupling this creates: a future change to the key grammar in Output Locations has to be repeated by hand in Step 1, whose loop-pass lookup silently falls back to full scope if it drifts, and in rubric.md. Nothing flags a miss, and "the one statement" claim at :1293 stops being true without any test failing.

**Recommendation:** Add one assertion to test 3 or test 5. Pull Step 1's `code-review-rubric-<date>-_<branch>.md` and rubric.md's `feat/auth-tokens` example and check them against `branch_key`, as test 5 already does for Output Locations' examples. Alternatively, reword Step 1 to "among those whose key is this branch's non-loop key with any date" and drop the inline form. The test is cheaper and keeps Step 1 readable.

#### F2. The `rubric_lines` contract is still pinned by the gate's text, not by calling it

**Severity:** Informational
**Location:** `test/skills/code-review-report-names.bats:162-176`; `docs/working/research-2026-12-15-critic-report-names.md:168`
**Move:** 7 (coupling surface), 1 (dependency direction)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence:
- `report-names.bats:163-165`: `local re='^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$' k n` / `grep -qF -- "$re" "$REPO_ROOT/scripts/lib/rubric-check.sh" \` / `|| fail "scripts/lib/rubric-check.sh no longer holds the pattern this test copies"` (the test continues to :176)
- `rubric-check.sh:291`: `if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then` (the loop body continues to :295)
- Research doc :168: ``That test checks the pattern by its text; calling the real `rubric_lines` would test behaviour instead (about ten lines, per pass 2).``

Pass 2's A1 had two parts. This branch fixed the part about skill-side literals. It recorded the gate-side part as a choice, not a gap. The residual coupling: a behaviour-preserving rewrite of the regex in the gate fails a skills test. A change to grouping that leaves this string alone, such as an earlier filter in `rubric_lines`, passes. The `ownfile` case next to it calls the real function. This is now documented in the doc the dev cycle reads, and with the regex unchanged it costs nothing today.

**Recommendation:** No change on this branch. At the next gate change, the follow-up listed at research :168 can turn this into a behavioural case (stub `fp_blob`, assert one `superseded` line per key form).

#### F3. The redefinition of "in a build loop" names its scope, and the scope list omits the short-circuit that also uses the term

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:1305-1306`, `:760`
**Move:** 3 (module boundary), 2 (responsibility)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
- `SKILL.md:1305-1306`: `across days and dispatches. "In a build loop", here, in Step 1 and in` / `` `references/rubric.md`, means a review keyed this way, whether a loop or a person runs it.``
- `SKILL.md:760`: `` be read, so do not short-circuit. When the loop's rubric is a new day's file (outside a build loop), the pass that `` (step 6 continues to :762)
- `SKILL.md:691`: `In /away mode or any run with no user to answer (a build loop, a headless or scheduled run), do not ask:` (the literal meaning, correctly outside the scope list)
- Fact-check claim 44 (Mostly accurate): the scope list omits the short-circuit's use at :760.

The fix for pass 2's A2 overloads "build loop" with a key-scoped meaning and limits that meaning to named places. That is the right shape, because :691 needs the literal meaning. The short-circuit at :760 uses the key-scoped meaning but is not in the list. If a reader takes the literal meaning there, a person's review of a brief's branch counts as "outside a build loop" and would expect a new day's file that the stem key never creates. The carry-forward step then has nothing to do, so the only cost is a misreading. This sits on `B2` (brief `Branch:` line → stem key) from `docs/reviews/security-review-2026-12-15-critic-report-names.md` (Commit: `40b5fa1d`), and that security review predates this diff, so the boundary may be stale. The wording change below moves no boundary.

**Recommendation:** Add "the short-circuit" to the scope list at :1305, or write :760 as "(outside a stem key)". Neither is needed for the merge.

## What Looks Good

- **One owner for the grammar.** dev-cycle, pr-prep and the critic skills do not restate the rule. dev-cycle leaves review names to code-review, and the critics take their path from Stage 2 step 6. Leaving the critic skills' standalone defaults alone keeps 30 recorded eval reports valid and keeps the edit inside Paths. That trade is recorded (research :173).
- **The gate is fitted, not changed.** Both constraints on the grammar come from unchanged gate functions (`ownfile`'s `-<stem>.md` suffix, and `rubric_lines`'s `DATE-` group). The grammar satisfies both and needs no gate review. The test pins both from the consumer side, one of them by calling the real function, including an armed negative case.
- **The key spaces are disjoint by construction.** Stem keys have no `_`, every non-loop key starts `-_` after the date, and `.pr<N>` and `.<sha>` cannot be any encoded branch. Labels go before the key, so none is a suffix of another review's name. The collision test covers this across 11 kinds × 4 labels × 13 keys.
- **The pass-2 fixes landed where they belong.** `--pr` is excluded from the `Branch:` route in the rule itself. The test's `.pr42` and detached literals are now pulled from Output Locations. The research doc's "For the dev cycle" list gathers every gate-side follow-up in one place.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Step 1 and rubric.md restate the non-loop key form; drift fails no test (mutation probe: 27/27 still pass) | Minor | `SKILL.md:113-116`; `rubric.md:9-12`; `report-names.bats:66-69` | High |
| F2 | `rubric_lines` contract pinned by text, not behaviour (recorded as a follow-up choice) | Informational | `report-names.bats:162-176`; research :168 | High |
| F3 | "In a build loop" redefinition's scope list omits the short-circuit's use at :760 (touches `B2`) | Informational | `SKILL.md:1305-1306`, `:760` | Medium |

## Overall Assessment

The branch keeps the system's structure sound. One section of code-review owns the name grammar. Every other step and file cites it. The grammar fits the two gate functions it depends on without changing them, and a test holds both dependencies from the consumer side. All five earlier architecture findings hold or are deferred as recorded. Nothing Structural or Coupling-tier remains. The most important remaining point is F1: the one-statement rule has two unpinned restatements, and a mutation probe shows that drift in Step 1's lookup pattern, the one copy with a behavioural consequence (a silent fall-back to full scope), fails no test. A single bats assertion would fix it in place. It is Minor and does not block the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-critic-report-names/docs/reviews/architecture-review-2026-12-15-critic-report-names.md (overwrite the pass-2 file there), structured per the architecture-review skill (Structural / Coupling / Minor / Informational), with Commit: 258c310c as its first line.
- Answered: yes. The report covers the full branch diff at 258c310c, how the naming rule couples to `ownfile` and `rubric_lines` (both read, neither changed), the tests, and other skills and workflows (dev-cycle, pr-prep, the critic skills, helpers.bash). It rechecks the earlier architecture findings. It files 3 findings: 0 Structural, 0 Coupling, 1 Minor, 2 Informational.
- Out of scope: gate code changes (`scripts/` is outside the brief's Paths); security, performance and API naming (other critics); the immutable commit-message staleness (fact-check E6); the research doc's prose accuracy (fact-check claims 17, 21 and others), which is not structural.
- Escalate: nothing blocking. F1 is a cheap in-place fix that the merge decision may take or defer.
