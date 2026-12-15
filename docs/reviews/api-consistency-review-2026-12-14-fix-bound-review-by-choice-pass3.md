Commit: 2ffecdd9

# API Consistency Review — fix/bound-review-by-choice (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD` (read via diff-final3-noreviews.patch), with the enclosing units of `skills/dev-cycle/SKILL.md` (Rules' "One decision per entry" bullet, step 6 In flight bullet, step 7 merge/ready bullets, step 8 brief block and Riders, step 9 template `8.` line), `test/scripts/build-loop-orchestrator.bats` cases at 505-565, `docs/failure-patterns.md` vocabulary tables, recent `8.` lines of `docs/working/cycles/cycle-2026-12-1*.md`, and the override log's last rows
**Date:** 2026-12-14
**Based on:** fc-summary-final3.md (Stage 1 merged fact-check, 0 Incorrect, 0 Stale)

## Baseline Conventions

- Owner-option labels are bold, numbered, lower-case: `**[1] merge**`, `**[2] drop**`, `**[3] changes needed**` (SKILL.md:930-931), `**[4] merge with ALT**` (:946), `**[1] re-dispatch**`/`**[2] drop**` for stopped entries (:992).
- Cross-references to Rules bullets use `the Rules' "Bullet name"` (:653, :716, :826, :924, :1459); "the Rules' test" for the needs-the-owner test (:945).
- Placeholders are upper-case words (`REASON`, `PATH`, `WHAT`, `IDEA`, `ALT`); an owner answer is cited "quoting it with its PATH:LINE" (Rules, :134-135).
- Worktree terms: WT, MAIN_WT, "merging main into WT" (:88); steps referenced as "(step N)".
- The record's `8.` line template is fixed (:1312); annotations go in prose "inside its `briefs:` text" (Riders, :1131-1133). Records already write `(review: REASON)` for plain review (cycle-2026-12-14.md:19, :98).
- bats: `@test "SKILL.md ... (brief YYYY-MM-DD-slug)"`, local `want()`, `sect '### N. Title'`, and the Rules-bullet awk extraction (identical to build-loop-orchestrator.bats:513).
- Failure-pattern lines: `- **FP-NNN** DATE symptom:... cause:<vocab> fix:<vocab> ref:<path|sha>`; vocab tables at docs/failure-patterns.md:65-96.

## Name-Pattern Audit

| New name / form | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**[2] drop**`, `**[3] changes needed**` (step 8) | option label | step 7's merge-entry options | `skills/dev-cycle/SKILL.md:930-931` | Consistent: same bold, same words |
| `(review by choice: REASON)` | record-line form | `(review: REASON)`, `(review by choice)` in records; token `review by choice:` | `docs/working/cycles/cycle-2026-12-14.md:19,98`; SKILL.md:1103 | Consistent: keeps the pinned token, adds `: REASON` in the existing parenthesis style |
| `(review: REASON)` | record-line form | the same form already written by cycles | `docs/working/cycles/cycle-2026-12-14.md:19,98` | Consistent: codifies existing practice |
| `REASON` | placeholder | `REASON`, `WHAT`, `PATH`, `IDEA` | SKILL.md:986-987, :951 | Consistent |
| `the Rules' "One decision per entry"` | cross-ref | same form | SKILL.md:716, :826, :924 | Consistent |
| "a never glob" / "the floor" | term | "the self-merge floor and the never globs" | SKILL.md:1089 | Consistent (short forms after first mention) |
| "a self-merged brief" (Rules) | term | "a self-merge brief" | SKILL.md:947 | Consistent: different on purpose (merged vs policy); the fall-through case is covered by "where a merge entry names it" |
| "WT's copy", "main is merged into WT" | term | "merging main into WT" | SKILL.md:88 | Consistent |
| @test name "(brief 2026-12-15-bound-review-by-choice)" | test name | neighbouring cases | test/scripts/build-loop-orchestrator.bats:395, 505-539 | Consistent |
| FP-212 `cause:overbroad-guard fix:narrow-the-guard` | FP vocab | 13 / 17 prior uses | docs/failure-patterns.md:68, :93 | Consistent (fit settled: override-log 2026-12-14 row) |
| FP-213 `cause:ordering fix:reorder` | FP vocab | 11 / 9 prior uses | docs/failure-patterns.md:65, :96 | Consistent |

## Findings

#### F1. The by-choice record form is placed "directly after the brief's path", but records also name a brief by its stem

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1119-1122`
**Move:** 7 (asymmetry) / 3 (consumer contract: the watch reading the records)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: `8.` lines naming a brief by stem, not path, used in `docs/working/cycles/cycle-2026-12-10.md:122` ("8. briefs: 2026-12-10-q429-flake-and-git-config-gaps (self-merge; ...)")

The new rule says "in a parenthesis of its own directly after the brief's path". The template (`8. briefs: <written this iteration, or none>`, SKILL.md:1312) does not say path, and a 2026-12-10 record names a brief by stem. A cycle that writes the stem can still satisfy the rule's intent; nothing parses the position (the watch counts `review by choice` lines and reads them). Low impact; it is a word choice, not a new contract. Distinct from the settled override row on placement beside rider/provenance notes (C10).

**Recommendation:** Optional: "after the brief's path or name". Leaving it is defensible.

#### F2. The one allowed example is "an answer of theirs", directly after a test that requires "no answer or decision of theirs has settled" the choice

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1104-1107`
**Move:** 3 (consumer contract: an agent reader applying the test)
**Confidence:** Medium
**Legibility-target:** for-author

"a real choice of theirs ... that no answer or decision of theirs has settled ... ; an answer of theirs that asks to see the unit before it lands is one, quoted with its PATH:LINE." Read carefully it is consistent (an answer asking to see the unit leaves open whether it lands), and the bats case pins both clauses. But it also does not point at the Rules' list of where a counting answer may sit (default branch; questions answer line, answers file or `docs/decisions/` record; never a loop's branch or marker, SKILL.md:132-135), though it reuses that bullet's "quoted with its PATH:LINE" form. A reader could quote an answer from somewhere the Rules exclude. The record form is the same as the Rules', so the gap is only that the pointer is implicit. route: code-fact-check (whether "an answer of theirs" is read with the Rules' homes is an interpretation, not executable).

**Recommendation:** Optional: "an answer of theirs (where the Rules' "One decision per entry" reads one)". No change needed if the reviewers judge the shared PATH:LINE form enough of a pointer.

#### F3. "while an answer can still stop it" in the Rules clause reads two ways

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:136-138`
**Move:** 3 (consumer contract)
**Confidence:** Low
**Legibility-target:** for-author

"The test governs asking before an act (a spend, an edit to what is theirs), while an answer can still stop it, not the merge of work already done". "while" is meant as "during the time that"; read as "whereas", the sentence loses sense, so a model reader will most likely take the intended reading. Recorded only so the author can choose; the wording is pinned by the bats case at build-loop-orchestrator.bats:563.

**Recommendation:** Optional: "before an act ..., when an answer can still stop it". Changing it means updating the pin.

## Contradiction checks (cleared, with scope)

- Rules clause vs step 7 (SKILL.md:938-949): step 7 still tests a loop's pick "if it needs the owner by the Rules' test" inside a merge entry; the clause says the pick "is still put to it where a merge entry names it", and that a self-merged brief's pick is named under its `merged` line, which matches :947-948, including the fall-through case (an entry, so covered). No contradiction.
- Step 8 option labels vs step 7: the same labels as merge entries (:930-931). A stopped entry's `[2] drop` (:992) is a different entry type and the step 8 text names "the merge entry", so no clash.
- Step 6 rider vs step 6/7/9: "merging main into WT" (:88), step 7's `Applied:` edit (:1046) and the existing "stage it again by name before step 9's commit" sentence all still read true beside the rider; the rider names only a merged brief, and a drop is not a merge (the existing step 7 drop path is unchanged). Matches the fact-check's executed probe.
- Step 8 paragraph vs the fingerprinted brief block: it sits after the block's last line (`line a loop's merge changes.`, one occurrence, so the bats `-gt` comparison is well-defined).
- `(review: REASON)` vs `(review by choice: REASON)`: the plain-review form cannot match the watch's `review by choice` search, so the two forms stay distinguishable.
- bats case: helpers, extraction awk and `missing:` diagnostic are byte-for-byte the neighbours' conventions (:510-527).
- FP-212/213: schema, vocab, dated-before-ref pattern match FP-211 (:353).

Not re-raised (settled in `docs/reviews/override-log.md`, premises unchanged at HEAD): token placement and the Rules bullet name (2026-12-01); e808eecc's "one sentence"; FP-212's cause; paragraph size; no record form under a repo-wide review policy; by-choice parenthesis beside other notes (C10). F1 concerns path vs stem, not placement beside notes.

## What Looks Good

- Option labels, cross-reference form, placeholder style and PATH:LINE citation all reuse existing forms; no new vocabulary.
- The record forms codify what cycles already write (`(review: ...)`) and keep the pinned `review by choice:` token, so existing `rg` counts keep working.
- The Rules clause points at step 7 and step 8 rather than restating the merge checks (pass 2's change), which removes the earlier drift surface.
- The test follows the file's established pin pattern and fails with a named phrase.
- Failure-pattern entries use established vocabulary with many prior uses.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | By-choice form placed "after the brief's path"; records sometimes use the stem | Informational | `skills/dev-cycle/SKILL.md:1119-1122` | Medium |
| 2 | Allowed example "an answer of theirs" does not point at the Rules' homes for an answer | Informational | `skills/dev-cycle/SKILL.md:1104-1107` | Medium |
| 3 | "while an answer can still stop it" reads two ways | Informational | `skills/dev-cycle/SKILL.md:136-138` | Low |

## Overall Assessment

Consistent. The branch's new text reuses the skill's existing option labels, cross-reference forms, placeholders and record-line style, and the record forms it adds codify what cycles already write. I found no contradiction with steps 6, 7, 8 or 9 or the Rules. The three findings are Informational wording choices that the author may take or leave; none blocks merge, and none affects a gate, since nothing parses these lines.

## Goal-Alignment Note

- **Success criterion (verbatim):** "Every place where the new skill text, test or failure-pattern entries depart from this repo's existing conventions (names, formats, option labels, record-line shapes, the terms other steps of the skill use) or contradict another step of the skill is either reported as a finding with verbatim evidence and a severity, or explicitly cleared with the scope that was checked."
- **Answered:** Yes. Three Informational findings; every other new name and form is cleared in the audit table or the contradiction checks, each with its scope.
- **Out of scope:** the research doc's prose (the fact-check's N1-N4 are there, not on the public surface), the `docs/reviews/` records, and whether cycles will follow the new text (the watch).
- **Escalate:** nothing.
- **Decisions I made:** I treated the research doc as a record, not public surface. I did not re-raise the settled override rows; F1 is distinct from C10 (path vs stem, not placement beside other notes).
