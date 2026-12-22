Commit: 258c310c

# Tech-debt triage: fix/critic-report-names (final confirming pass)

- **Scope:** `git diff main...HEAD -- . ':!docs/reviews'` at 258c310c (merge base e832cdb4), 534 changed lines. Only debt this diff adds or touches is triaged. Pre-existing debt the diff merely sits beside is out of scope unless the diff rewrites it.
- **Role:** contextual critic, advisory (Consider tier). Nothing here blocks the merge.
- **Inputs:** shared.md, the full diff, the Stage-1 merged fact-check summary (k=3), and the enclosing units read in the worktree: SKILL.md Step 1 (:111-125), the short-circuit's once-per-loop step (:752-762), Output Locations (:1288-1329); `rubric_lines` (scripts/lib/rubric-check.sh:281-306); `latest_rubric` (test/skills/helpers.bash:91-107); the new bats file in full.
- **Prior-fix check:** the pass-1/pass-2 fixes (the `-_` marker that keeps the gate's dated-rubric pattern, the `Branch:`-line route, `--pr` never taking a brief's key, the leftover date-stamp wording, test pinning of the key examples) still hold at 258c310c. None of them regressed into new debt.

## Findings

### TD1: the non-loop key encoding is restated in Step 1, and the "stated once" test cannot see it

- **Severity:** Low
- **Location:** skills/code-review/SKILL.md:114-116 (Step 1) vs :1293 and :1307-1308 (Output Locations); test/skills/code-review-report-names.bats:626-629
- **Evidence:**
  - SKILL.md:1293: `**Per-review names.** This is the one statement of the rule; Step 1, the stage steps and`
  - SKILL.md:115-116: `` exactly `code-review-rubric-<date>-_<branch>.md`, `<branch>` this branch written as the key `` / `` writes it (each `/` as `..`). Several dated files for one branch ``
  - bats:628: ``n=$(grep -rnF -- 'with each `/` written as `..`' "$REPO_ROOT/skills/code-review" | wc -l)``
- **Nature:** duplication, plus a test whose pin is narrower than its title.
- **Cost of Deferral:** `+0 — inert` until the key rule next changes. Each change then has to edit two prose sites, and no test catches a missed one (fact-check escalation E1).
- **Carrying cost:** Low. The two sites agree today. The test counts one exact phrase, so Step 1's reworded copy ("each `/` as `..`") passes it.
- **Fix cost:** Hours. One file. Either Step 1 refers to "this review's non-loop key (Output Locations) for each date" without spelling out the encoding, or the test also asserts that Step 1's `code-review-rubric-<date>-_<branch>.md` form appears in Output Locations. Risk is low.
- **Urgency triggers:** the next edit to the key encoding.
- **Recommendation:** Fix opportunistically
- **Confidence:** High
- **Legibility-target:** for-author

### TD2: the key is derived from prose by agents, with a third copy of the rule in the test helper

- **Severity:** Low
- **Location:** test/skills/code-review-report-names.bats:596-598; SKILL.md:1300-1312; docs/working/research-2026-12-15-critic-report-names.md:130, :182
- **Evidence:**
  - bats:596-598: `# This test's copy of the key rule, held to the skill's own worked examples in` / `# the "worked examples" test below: a non-loop key is <date>-_<branch>, each / as ..` / `branch_key() { printf '%s-_%s' "$1" "${2//\//..}"; }`
  - research :182: `- **Agents derive the key from prose** (performance F1): a pass that spells it differently finds no rubric and falls back to full-branch scope, which costs time and loses no recall.`
- **Nature:** a mechanical step kept as prose (constraint S4, partly met, per research :130). The executable copy lives only in the test.
- **Cost of Deferral:** `+0 — inert` per merge. The real cost is per misspelt-key pass, and none has been observed yet.
- **Failure Cost:** `Low × Med`. A misspelt key finds no rubric. The pass then falls back to full scope and, per fact-check claim 36, also loses the short-circuit's once-per-loop bound (SKILL.md:752-758: no marker is found, so a second short-circuit is allowed). Research :182's "loses no recall" understates that second effect. Recall loss is bounded because only loop passes short-circuit and the final pass runs in full.
- **Carrying cost:** Low.
- **Fix cost:** About a day. A small key helper with a real call site (S6), plus moving `branch_key` to it. Risk is low, but it would be the first script under skills/code-review/ (research :130).
- **Urgency triggers:** the revisit trigger already recorded at research :182 (a loop record whose plan summary says full scope while a rubric with the key exists), or a loop that short-circuits twice.
- **Recommendation:** Defer and monitor
- **Confidence:** Medium. The once-per-loop effect is inferred from SKILL.md:752-758 and fact-check claim 36, not reproduced.
- **Legibility-target:** for-orchestrator-synthesis. Research :182 should add the short-circuit-bound effect to its trigger so the watch is honest.

### TD3: the gate's dated-rubric regex is copied by text into the test, and the gate libs' headers do not list the test

- **Severity:** Low
- **Location:** test/skills/code-review-report-names.bats:722-725; scripts/lib/rubric-check.sh:291; scripts/lib/dev-cycle-read.sh:13-14
- **Evidence:**
  - bats:723-724: `local re='^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$' k n` / `grep -qF -- "$re" "$REPO_ROOT/scripts/lib/rubric-check.sh" \`
  - rubric-check.sh:291: `if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then`
  - dev-cycle-read.sh:13-14: `# of scripts/ with its lib/ is self-contained. A change here must pass` / `# test/scripts/dev-cycle.bats and build-loop.sh's suites (build-loop-*.bats).`
- **Nature:** a test that pins gate code by its text rather than its behaviour, and cross-boundary coupling the gate side does not document.
- **Cost of Deferral:** `+0 — inert`. A reformatted but equivalent gate regex fails the test loudly, so it fails closed. A gate author who reads only the header's suite list learns about the test from that failure, not before it.
- **Carrying cost:** Low.
- **Fix cost:** Hours. About ten lines to call the real `rubric_lines` (research :174), plus one header line in each lib. Those are gate files, and the brief forbids changing `scripts/` (B4), so the fix belongs to the next gate change.
- **Urgency triggers:** any edit to `rubric_lines` or `ownfile`.
- **Recommendation:** Carry intentionally. It is already recorded for the dev cycle at research :174.
- **Confidence:** High
- **Legibility-target:** for-orchestrator-synthesis

### TD4: "slug" (gate) and "key" (skill) now name the same thing differently, and the gate's slug drops the brief's date

- **Severity:** Low
- **Location:** scripts/lib/rubric-check.sh:242, :292-294; scripts/build-loop.sh:530-531; research :171, :173
- **Evidence:**
  - rubric-check.sh:242: `# (code-review-rubric-DATE-SLUG.md) only the newest DATE per SLUG is read, the`
  - rubric-check.sh:292: `d="${BASH_REMATCH[1]}"; k="${BASH_REMATCH[2]}"`
  - research :173: ``- **The gate groups stems by slug** (security F4): `2026-12-14-foo` and `2026-12-15-foo` are two briefs to the skill but one slug to `rubric_lines`, which then reads only the newer rubric. Advisory output only.``
- **Nature:** a vocabulary split across a boundary. The skill's `<key>` (a whole stem) is the gate's DATE + SLUG, so two briefs that share a slug collapse into one group in the gate.
- **Cost of Deferral:** `+0 — inert`. Only advisory digest output is affected, and only when two briefs share a slug.
- **Carrying cost:** Low.
- **Fix cost:** Hours, as a comment-only wording change in gate files. Out of this brief's Paths (B4).
- **Urgency triggers:** dev-cycle writing two open briefs with the same slug on different dates.
- **Recommendation:** Carry intentionally. Fold it into the gate change in TD3.
- **Confidence:** High
- **Legibility-target:** for-orchestrator-synthesis

### TD5: `latest_rubric` got a rewritten comment, but no suite calls it and a test forbids format suites from using it

- **Severity:** Low
- **Location:** test/skills/helpers.bash:93-107; test/skills/eval-helpers-freshness.bats:511-512
- **Evidence:**
  - helpers.bash:96-98: `# an ISO date, so glob order follows the dates in the names (a build loop's key keeps` / `# its brief's date for the loop's whole life), and the last match is taken as newest. Falls back to the legacy undated name for artifacts predating` / `# the date-stamping change.`
  - helpers.bash:101: `for f in docs/reviews/code-review-rubric-*.md; do`
  - eval-helpers-freshness.bats:511-512: `if [[ "$body" == *docs/* || "$body" == *latest_rubric* ]]; then` / `echo "$f setup still names a committed report"; return 1`
- **Nature:** dead code whose comment the diff kept current. `rg latest_rubric` finds only the definition and the freshness test that bans it. The rewritten comment describes the function's choice as "newest". In fact it picks the lexically last rubric across *all* reviews in the repo (the glob at :101 is not keyed). On one date that is the lexically greatest key, and a build loop's rubric sorts by its brief's date, not by when it was written. The comment still ends on the old "date-stamping change" wording.
- **Cost of Deferral:** `+0 — inert`. There are no callers.
- **Failure Cost:** none (no callers).
- **Carrying cost:** Low. Comment upkeep is the only cost, and this branch has already paid it once.
- **Fix cost:** Under 15 lines, one file: delete the function and its comment, keeping the freshness test's guard. If kept, narrow the comment to "the lexically last rubric in docs/reviews/". Risk is low.
- **Urgency triggers:** none.
- **Recommendation:** Fix opportunistically. It is a trivial single-file fix, but pre-existing dead code is outside this brief's goal.
- **Confidence:** High (callers checked with `rg -n latest_rubric --glob '!docs/**'` at 258c310c)
- **Legibility-target:** for-author

### TD6: two naming regimes stay in place, because the critic skills' standalone defaults are left date-only or fixed

- **Severity:** Low
- **Location:** skills/security-reviewer/SKILL.md:578; research :148, :179
- **Evidence:**
  - security-reviewer/SKILL.md:578: `` When run standalone, save your critique as `docs/reviews/security-review-{date}.md` (e.g., `security-review-2025-01-15.md`) in the project root with a `Commit: <hash>` metadata line at the top; create `docs/reviews/` if it doesn't exist. ``
  - research :179: ``- The four critic skills' standalone defaults (`security-review-{date}.md`, `performance-review.md`, `api-consistency-review.md`, `architecture-review.md`) can still collide when a critic runs standalone, outside code-review. Changing them stales 30 eval reports, so it needs an owner-side regeneration (`bash test/skills/generate-reports.bash <skill>`).``
- **Nature:** a deliberate, recorded deferral. Standalone critic runs can still produce the 2026-12-14 add/add collision class.
- **Cost of Deferral:** `+0 — inert` per merge. The rate rises with how often critics run standalone on parallel branches, which is rare now that code-review passes the name in.
- **Carrying cost:** Low.
- **Fix cost:** Hours of edits across four skills, but it is gated on a host-side live regeneration of about 30 eval reports (H3 keeps that out of a loop).
- **Urgency triggers:** the next regeneration of any of those four skills' eval reports, or a standalone-critic add/add conflict under docs/reviews/.
- **Recommendation:** Defer and monitor
- **Confidence:** High
- **Legibility-target:** for-orchestrator-synthesis. The regeneration trigger has to be on the roadmap to be seen. The research doc alone is not watched.

### TD7: the research doc's prune record carries an incorrect verdict and a stale label, in the section future DDs are told to grep

- **Severity:** Low
- **Location:** docs/working/research-2026-12-15-critic-report-names.md:88, :108, :132
- **Evidence:**
  - :88: `- [5] passes the hard lines, but collisions are only improbable, the names are unreadable (S10: the owner reads these paths in merge entries), and the name has to be computed rather than read. It survives, weakly.`
  - :108: ``   6 ★ stem or date.branch    ● ~1 day   ● low   ● 4/4 hard  ◐ `..` reads oddly in a name``
  - :132: `Pruned candidates and why (how to read: each entry is `[candidate-ID]: one-line reason for discard`; future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches): … [5]: unreadable, and collisions are only improbable.`
- **Nature:** documentation drift in a record designed to be reused. Per fact-check claim 17 (Incorrect, single replicate), [5] as defined fails B2, because `ownfile` needs a loop name to end in `-<stem>.md`. Claim 21 notes the matrix label still shows pass 1's `date.branch`.
- **Cost of Deferral:** `+0 — inert`, with a small chance that a future DD revives date-hash on the wrong ground, or rejects it for soft reasons only.
- **Carrying cost:** Low.
- **Fix cost:** Minutes. Three lines in one working doc: mark [5] as failing B2 for loops, relabel the matrix row `stem or date-_branch`, and add "fails B2" to the [5] prune entry.
- **Urgency triggers:** none. It is cheapest now, before the doc moves out of docs/working/.
- **Recommendation:** Fix now. It is trivial and single-file, so fix it in place rather than routing through RPI.
- **Confidence:** Medium. The claim-17 verdict rests on one replicate, but its reasoning matches `ownfile` as cited at SKILL.md:1304-1305.
- **Legibility-target:** for-author

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| TD1 | Step 1 restates the key encoding; the "stated once" test misses it | Low | +0 (inert) until the rule changes | | Hours | None | Fix opportunistically |
| TD2 | Key derived from prose; test holds the only executable copy | Low | +0 (inert) | Low × Med: misspelt key lifts the once-per-loop bound | ~1 day | None (trigger recorded) | Defer and monitor |
| TD3 | Gate regex pinned by text; gate headers don't list the test | Low | +0 (inert) | | Hours (gate change) | Next gate edit | Carry intentionally |
| TD4 | Gate SLUG vs skill key vocabulary; same-slug briefs collapse | Low | +0 (inert) | | Hours (gate change) | None | Carry intentionally |
| TD5 | Dead `latest_rubric` with a rewritten, inaccurate comment | Low | +0 (inert) | | <15 LOC | None | Fix opportunistically |
| TD6 | Critic skills' standalone names still date-only or fixed | Low | +0 (inert) | | Hours + host regen | Next eval regen | Defer and monitor |
| TD7 | Research doc's [5] verdict and matrix label are wrong or stale | Low | +0 (inert) | | Minutes | None | Fix now |

### Recommended Order

1. **TD7** now, in this branch. It is a three-line edit to a file the branch adds.
2. **TD1** and the research-doc wording in TD2 together, if a fix round runs anyway: one SKILL.md sentence, one bats assertion and one research-doc line. Otherwise leave them for the next edit to the key rule.
3. **TD3 and TD4** as one gate change. They share files (rubric-check.sh, dev-cycle-read.sh, build-loop.sh), which this brief may not touch.
4. **TD6** when the four critic skills' eval reports are next regenerated on the host.
5. **TD5** whenever someone is next in helpers.bash.

None of the items compounds. None of them justifies holding the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-critic-report-names/docs/reviews/tech-debt-triage-review-2026-12-15-critic-report-names.md, structured per the tech-debt-triage skill, with Commit: 258c310c as its first line.
- Answered: Yes. Seven debt items that the branch's diff adds or touches. Each is triaged on carrying cost, cost of deferral, failure cost where material, fix cost, urgency and a recommendation. Each carries Severity, Location, verbatim Evidence, Confidence and a Legibility-target. A summary ranking and an order follow. All items are Low, and all are advisory.
- Out of scope: Correctness of the key rule's no-collision argument (the fact-check and the core critics own it). The `ownfile` suffix ambiguity (research :172), which is gate behaviour this brief may not change and is not debt the diff adds. Pre-existing debt the diff only sits beside (the dependency-upgrade per-branch evidence directory, the replication.bats whole-skill grep from fact-check claim 54). Accuracy of immutable commit messages (fact-check claims 68, 69 and 71).
- Escalate: TD6's regeneration trigger and TD3/TD4's gate follow-up live only in the research doc's "For the dev cycle" section. The orchestrator should make sure they reach the roadmap or watching file, or nobody will see them. TD2's watch should add the once-per-loop short-circuit effect (fact-check claim 36), which research :182 omits.
