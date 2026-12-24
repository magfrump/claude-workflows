Commit: 26e12c37

# API Consistency Review — feat/dev-cycle-skill-read-back

**Scope:** whole branch, `main...HEAD` (one commit): `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md`
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check summary (`fcsum.md`). I read code and ran `git grep`, but did not run the tests.

### Baseline Conventions

- **Stops:** the Rules define a stop once: it ends the iteration, is filed once, and is named in the final message. Other steps point back with "a stop (the Rules)" (line 1052) or "as the Rules say" (lines 305, 553, 561, 1540). A step adds only what is specific to it.
- **Steps:** cited by number in lower case ("step 9's land", "step 10's wait"). The final message and Wait are unnumbered paragraphs after step 10.
- **Image copies:** named by absolute path under `/opt/claude-workflows/` (d6.sh, `.manifest`, `build-loop.sh` in step 7's grep). Working-tree copies are ruled out explicitly ("Never `~/.claude/scripts/`, a working-tree copy, or a `source`").
- **Waits:** a "wakeup" starts the next iteration. Waits inside an iteration use notifications, "never by a wakeup" (steps 9 and 10).
- **Tests:** `K=`, `q=$'\x60'`, a local `want()` helper, `|| return 1` after each check, and the brief's name in the title.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**Is this text whole?**` | bold lead-in paragraph | `**Project settings.**`, `**Constraints.**`, `**Seeding is always on.**` | `skills/dev-cycle/SKILL.md:171,203,271` | Consistent in form. It is a question where the others are statements; nothing keys on that |
| `@test "the skill says how to notice ..."` | test title | 23 titles opening `SKILL.md ...` or `SKILL.md's ...`; `the skill's d6 call ...` | `test/scripts/build-loop-orchestrator.bats` | Small deviation (finding 3) |
| `@test "the Wait paragraph gives every wakeup ..."` | test title | same | same | Small deviation (finding 3) |

### Findings

#### 1. The test does not pin the check that triggers the second stop

**Severity:** Minor
**Location:** `test/scripts/build-loop-orchestrator.bats:1840`
**Move:** #3, consumer contract (test drift)
**Confidence:** High (the fact-check found the test stays green without the clause)
**Legibility-target:** for-author

**Evidence:** the pinned phrase ends early:
`"Read ${q}/opt/claude-workflows/skills/dev-cycle/SKILL.md${q} now, from the last heading you can see in the copy to the end of the file" \`
The skill's sentence goes on:
`as line ranges with no gap between them, all in one message, and check that the last sentence came.`

The suite pins the operative clauses of the skill's rules. This test pins the stop ("or the last sentence did not come, that is a stop"), but not the instruction to check. The other stated exclusion, "a summary's own mention of it does not count", is also unpinned. The research doc presents that one as a deliberate addition. A later edit could drop either and leave the suite green.

**Recommendation:** extend the pinned Read phrase through "check that the last sentence came", and the "Look in" phrase through "does not count".

#### 2. The Wait insertion separates "With none running" from the loop case it contrasts with

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1596-1598`
**Move:** #7, asymmetry
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
`Every wakeup's prompt is `/loop /dev-cycle`, never bare `/dev-cycle`, which adds this whole`
`skill to the conversation again each time.`
`With none running but a dispatch`

The paragraph was a run of cases: "with a loop running ...", then "With none running ...". "None" means no loop. The new sentence now comes between them, and its nouns are "wakeup" and "skill". It also comes before the paragraph's second wakeup (1200-1800 s). "Every" still covers that one, so the rule is correct and only the reading order suffers.

**Recommendation:** optional. Move the sentence to just after "one wakeup in 1200-1800 s runs the next iteration." The last sentence stays last and the second test still passes, since it searches the whole paragraph.

#### 3. The new test titles do not open with `SKILL.md`, and one claims more than is known

**Severity:** Informational
**Location:** `test/scripts/build-loop-orchestrator.bats:1831` and `:1853`
**Move:** #2, naming
**Confidence:** High on the pattern, low on impact
**Legibility-target:** for-author

Precedent: `SKILL.md ...` / `SKILL.md's ...` title openings used in `test/scripts/build-loop-orchestrator.bats` (23 titles, e.g. lines 877, 893, 1760)

**Evidence:**
`@test "the Wait paragraph gives every wakeup the prompt that does not load the skill again (brief 2026-12-23-dev-cycle-skill-read-back)" {`

Filtering the suite by `SKILL.md` misses both tests. One older title (line 314, "the skill's d6 call ...") also departs from the pattern, so it is not absolute. Separately, "does not load the skill again" states as fact what the fact-check found observed only up to Claude Code 2.1.337. The skill text and research doc avoid that claim.

**Recommendation:** if the file is edited anyway, use "SKILL.md says how to notice ..." and "SKILL.md's Wait paragraph gives every wakeup the prompt `/loop /dev-cycle`, never bare `/dev-cycle`".

### What Looks Good

- **The stop follows the existing form.** "that is a stop (the Rules)" matches line 1052 and restates nothing.
- **The stop is safe at each named occasion.**
  - Before step 9's land, no record lands, as the Rules say.
  - After step 10's wait, the check's result goes unrecorded, and step 1 then runs the check again.
- **Step names are exact.** Steps 7, 9 and 10, "step 9's land" and "step 10's wait for the health check" all exist and fall where the rule needs them.
- **The image path agrees with the d6 rule's reasoning:** the root-owned copy, never a worktree's.
- **The `--check-path` rule is not contradicted.** It governs files named by repo text, and this path is fixed in the skill.
- **Step 2's "the only reads outside the repo" is not a new conflict.** It describes the digest's runtime-log evidence, and step 0.1 already reads `/opt/claude-workflows/.manifest`.
- **The wakeup prompt agrees with the rest of the repo.** The skill's description and closing line, and decision log row 72, already say `/loop /dev-cycle`. I found no tracked text giving bare `/dev-cycle` as a wakeup prompt.
- **"Every wakeup" does not clash with steps 9 and 10,** whose in-iteration waits are explicitly not wakeups.
- **The tests reuse `sect`, `want`, `K` and `q` as their neighbours do.** They print what is missing and never `skip`.

### Summary Table

| # | Finding | Severity | Location | Confidence | Legibility-target |
|---|---|---|---|---|---|
| 1 | Check that triggers the second stop is not pinned | Minor | `test/scripts/build-loop-orchestrator.bats:1840` | High | for-author |
| 2 | Wait insertion splits the running / none-running contrast | Informational | `skills/dev-cycle/SKILL.md:1596-1598` | Medium | for-author |
| 3 | Test titles off the `SKILL.md` pattern; one overclaims | Informational | `test/scripts/build-loop-orchestrator.bats:1831,1853` | High | for-author |

### Overall Assessment

The change is consistent with the skill's existing terms and rules, and I found nothing in the skill or the searched repo text that contradicts it. Nothing is Breaking or Inconsistent. Finding 1 is worth a small in-place edit to the test's phrase list. Findings 2 and 3 are optional wording changes, and none of the three needs to block the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): a critique structured per the api-consistency-reviewer skill, returned as your final message.
- Answered: yes. Terms, step names, stops, waits, d6 and path rules, repo-wide agreement and test conventions were all checked.
- Out of scope: running the tests and re-verifying the research doc's counts (the fact-check covers claims); whether a model will follow the rule (the filed watch covers that).
- Escalate: nothing
- Decisions I made: treated step 2's "only reads outside the repo" as scoped to the digest's evidence, so not a finding.
