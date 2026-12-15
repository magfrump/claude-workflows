# Hypothesis record: why the 2026-12-14 cycle filed its judgment entries

Date: 2026-12-14. Method: `workflows/divergent-design.md`, epistemic variant (ranked explanations, no decision).

## Observation

`docs/working/questions.md` holds 13 open `you: judgment` entries (Q-459 to Q-471), all opened 2026-12-14 by one dev-cycle session. The repo runs `Build-loop policy: self-merge`. On a brief reading, the owner cannot see what decision most of them hold. The question: what does the cycle believe makes each one an owner entry?

## The entries, sorted by what put them in the queue

| Entry | What it is | What put it in the queue | Would it have reached the owner anyway? |
|---|---|---|---|
| Q-459 | Fifth review-fix pass for the git exec-state accept rule | The review cap: `workflows/review-fix-loop.md:100` says only the human's authorization permits a pass beyond the cap | Yes, by rule |
| Q-463 | Override-log pre-filter past its review cap | The same cap rule | Yes, by rule |
| Q-460 | Merge the dead-text sweep | `Self-merge never: workflows/` in `docs/dev-cycle.md`, plus a note in `docs/decisions/` | Yes, by gate |
| Q-462 | Merge the removal of the out-of-loop landings check | Gate code (`GATE_CODE` in `scripts/lib/dev-cycle-read.sh:1063`) | Yes, by gate |
| Q-469 | Merge the fact-check report names fix | A `SKILL.md` is an instruction file on the self-merge floor | Yes, by gate |
| Q-471 | Merge the lite-review parser fix | Brief said `review by choice`; the work then edited `CLAUDE.md`, `workflows/` and `docs/failure-patterns.md` | Yes, by gate |
| Q-461 | Add an `mv` clause to the repo `CLAUDE.md` | The owner's instruction file; the triage (item A7) said to ask | Yes, by rule |
| Q-470 | Merge the fix-drift replay and pick a model | `review by choice`; the branch also edits `skills/code-review/SKILL.md` | Yes, by gate; it also holds a real pick (which model) |
| Q-464 | Merge the no-workflow baseline arm | `review by choice` | Only by accident: it overwrote five shared fact-check reports, which the floor refuses |
| Q-466 | Merge the permission-premises re-test | `review by choice` | Only by the same accident |
| Q-468 | Merge the remembered go-ahead probe | `review by choice` | Only by the same accident |
| Q-465 | Merge the "which code-review runs" probe | `review by choice` | No: the branch holds only its own research doc and reviews |
| Q-467 | Merge the mod-gap probe | `review by choice` | No: the same |

So seven entries are forced by a written rule or by the gate, and six exist because the cycle wrote `Policy: review` on a brief that could have self-merged. The hypotheses below are about those six, plus the two briefs (override-log pre-filter, lite-review) that carried the same label but were forced anyway.

## Step 1: candidate explanations

Prior pruning grep: no matches found for [review by choice, merge entry, you: judgment, self-merge floor] in `docs/decisions/*.md` or `docs/decisions/log.md`.

1. **Null: gate mechanics.** No belief is involved; the gate or a workflow rule refused, and the entry is what the code files.
2. **The "needs the owner" test, applied to the merge.** The skill lists what makes an item need the owner (what is theirs, their time or quota, their priorities, a fact only they have). The cycle ran that test on each brief and, where it matched, set `Policy: review`.
3. **Ownership by reach.** A probe whose finding will later lead to a change in an owner file is treated as already touching the owner's file.
4. **The merge entry as a delivery channel.** The cycle wants the owner to read the findings, and a merge entry is the one channel it trusts the owner to read.
5. **Copy-forward inside one session.** The first by-choice brief set a pattern, and later iterations of the same session repeated its reason sentence.
6. **Unknown paths.** A probe's paths are not known when the brief is written, so the `Paths:` line self-merge needs cannot be filled, and review is the fallback.
7. **Blast radius.** The change alters something every loop runs, so the cycle wants a human look.
8. **Distrust of its own review.** Ambers, unreviewed last fixes and "the loop's own count, not checked" make the cycle use the owner as a backstop.
9. **Results that no test can vouch for.** A live probe's findings cannot be re-run hermetically (constraint H3 in `docs/constraints.md`), so only the owner can accept them.
10. **Report back to the asker.** The items came from the owner's triage and the owner's Q-456 answer, so the results go back to the owner to close.
11. **No price on attention at the step that sets policy (systemic).** The skill lets a brief be review "by choice" with one sentence of reason, gives no criteria, and does not ask what the entry costs the owner. The choice only ever moves towards review.
12. **The cycle thinks the repo's policy is review.** (Unlikely.)
13. **Security topics need a sign-off.** The triage filed A1 to A4 under "Security ... behind the enforcement-file gate", and the cycle read that as owner review for the probes too. (Unlikely.)
14. **The entry format manufactures a decision (systemic).** Every merge entry gets "If you say no" and a three-option table, so an entry with one live option still looks like a judgment and nothing flags it as a rubber stamp.

Health check: 2, 3 and 10 cluster on "the cycle thinks this is the owner's", so 5, 11 and 14 were added on other layers (session dynamics, skill text, entry format). Null (1), unlikely (12, 13) and systemic (11, 14) candidates are present.

## Step 2: evidence

- **E1 [observed]** The briefs' own reason sentences. Six of the eight by-choice briefs cite quota ("the run spends the owner's model quota", "the probes spend the owner's quota"). Five cite a later change to the owner's files ("a finding that the built-in wins leads to a rename in the owner's instruction files"). Two cite blast radius (override-log pre-filter, lite-review).
- **E2 [observed]** `skills/dev-cycle/SKILL.md:128-131`: "An item needs the owner when acting on it would change what is theirs (an instruction file, `docs/constraints.md`, `docs/decisions/`, `docs/dev-cycle.md`, their host), spend their time or quota, reorder priorities they stated, or rest on a fact only they have, and no answer or decision of theirs settles it". The briefs' sentences use the same two terms, quota and the owner's files.
- **E3 [observed]** The cycle's final messages in the session transcript say it outright, four times: "I sent it to your review even though it could merge itself, because it spends your quota and its findings set up later changes to the safety files" (and the same shape for the permission re-test, the code-review probe and the baseline arm).
- **E4 [observed]** Timing. A review brief's entry is asked after the loop has run. Q-464's run was "already spent" ($1.69), Q-465 cost $1.17 and Q-470 $3.43 before their entries existed. Q-466 used a fake API and spent no quota at all, and its entry was filed anyway.
- **E5 [observed]** Q-456 [1] ("measure first") was the owner's own answer authorizing the baseline measurement, and its entry named the compute cost. The skill's test ends "and no answer or decision of theirs settles it".
- **E6 [observed]** One session (`2923ff90`, the same session ID in every commit trailer) wrote all eight by-choice briefs between 15:50 and 19:17 on 2026-12-14. Before that day the repo had one by-choice brief, the one that introduced the rule (5be5d979, 2026-12-01).
- **E7 [observed]** The cycle record labels each "(review by choice)", and the final messages say "even though it could merge itself".
- **E8 [observed]** In the by-choice entries, option [1] costs "None more" (Q-464, Q-465, Q-468), "one host paste later" (Q-467) or "two later questions" (Q-466). The real decisions are routed to separate later entries. A final message said "One line approves all three: `Q-460, Q-462, Q-464: [1]`".
- **E9 [observed]** Q-465 and Q-467 change no path outside their own research doc and reviews. `Paths: none` lands a brief's own files (`scripts/build-loop.sh:519`).
- **E10 [observed]** The policy is set when the brief is written, before any review exists. Four of the six by-choice rubrics came back clean.
- **E11 [observed]** The triage's own routing: "Retiring a hook is an owner question that comes after the data"; "A rename touches the owner's instruction files, so it is an owner question only if the probe shows the wrong one wins" (`docs/working/triage-2026-12-14-duet-audits.md`, A2 and A3).
- **E12 [observed]** The by-choice sentence in the skill (`SKILL.md:1094`) has no criteria and no cost line; constraint S10 ("spend the user's attention last") is not cited at that step.
- **E13 [assumed]** The owner would read a research finding in a final message or the roadmap if it were not a merge entry. Not checked.

## Step 3: evidence matrix

| # | Hypothesis | E1 reasons | E2/E3 skill words, cycle's own words | E4/E5 timing, prior answer | E6 one session | E7 knew it could self-merge | E8 no live option | E9/E10 paths, review timing |
|---|---|---|---|---|---|---|---|---|
| 1 | Null: gate mechanics | ✗ for the six | ✗ | ~ | ~ | ✗ | ~ | ✗ (Q-465, Q-467) |
| 2 | "Needs the owner" test on the merge | ✓ | ✓ | ✓ (explains why the timing went unnoticed) | ~ | ✓ | ✓ | ~ |
| 3 | Ownership by reach | ✓ | ✓ | ~ | ~ | ✓ | ✓ | ~ |
| 4 | Delivery channel | ~ | ~ ("so the owner reads it before it lands") | ~ | ~ | ✓ | ✓ | ~ |
| 5 | Copy-forward in one session | ✓ (wording converges) | ~ | ~ | ✓ | ~ | ~ | ~ |
| 6 | Unknown paths | ✗ (never cited) | ✗ | ~ | ~ | ✗ | ~ | ✗ |
| 7 | Blast radius | ✓ for 2 of 8, both forced anyway | ~ | ~ | ~ | ~ | ~ | ~ |
| 8 | Distrust of its own review | ✗ | ✗ | ~ | ~ | ~ | ~ | ✗ (policy set before review) |
| 9 | Unverifiable results | ? | ? | ? | ? | ? | ? | ? |
| 10 | Report back to the asker | ~ | ~ | ✗ (E11: the triage put owner questions after the data) | ~ | ~ | ~ | ~ |
| 11 | No price on attention | ✓ | ✓ (E12) | ✓ | ✓ (1 brief became 8 with no brake) | ✓ | ✓ | ~ |
| 12 | Thinks policy is review | ✗ | ✗ | ~ | ~ | ✗ | ~ | ~ |
| 13 | Security sign-off | ~ | ~ | ~ | ~ | ~ | ~ | ✗ (three of the six are not security) |
| 14 | Format manufactures a decision | ~ | ~ | ~ | ~ | ~ | ✓ | ~ |

## Step 4: ranked hypotheses

| Rank | Hypothesis | Confidence | Key supporting evidence | Critical evidence gap |
|---|---|---|---|---|
| 1 | 2 + 3, one belief with two legs: "this spends the owner's quota, and its findings lead to the owner's files, so it is the owner's" | high | E1, E2, E3: the cycle says so in its own words | None needed for the claim. Whether the skill sentence was the source or only matched is [inferred] |
| 2 | 11: nothing at the brief step prices the owner's attention or bounds "by choice" | high (as the enabling condition) | E12, E6 | A count of by-choice briefs after a criteria line is added |
| 3 | 5: copy-forward inside one long session | medium | E6, converging wording in E1 | A fresh session writing the same briefs from the same roadmap |
| 4 | 14: the entry format hides that only [1] is live | medium | E8 | Whether the owner would have spotted these sooner with a "nothing to decide" marker |
| 5 | 4: merge entry as delivery channel | low to medium | E8; entries read as findings reports | E13: whether findings reach the owner by another route |
| 6 | 1: gate mechanics | high for the seven forced entries, refuted for the six | the classification table | None |
| 7 | 9: unverifiable results | INCONCLUSIVE | none gathered; no brief cites it | Ask a cycle to state its reason before writing the sentence |
| 8 | 10: report back to the asker | low | "your Duet-audit triage" wording | Contradicted by E11 |

### Why the top belief is wrong on its own terms

- **Quota.** The skill's test is about acting: an item needs the owner when *acting on it* would spend their quota. A review brief does not ask before the spend. The loop runs, spends, and only then files the entry, so the entry authorizes nothing (E4). For Q-466 the predicted spend never happened and the entry stayed. For Q-464 the owner's Q-456 answer had already settled it (E5), which the test's last clause exempts.
- **The owner's files.** No probe edits an owner file. The later unit that would edit one is on the floor by itself and gets its own entry, and the triage said those questions come after the data (E11). Reviewing the probe's merge adds a second stop in front of a stop that already exists.

### Eliminated

- **6, unknown paths:** no brief cites paths, and `Paths: none` would have landed Q-465 and Q-467.
- **7, blast radius, as a cause of the six:** it appears only on two briefs that the floor forced anyway. On those two the label "by choice" was simply wrong.
- **8, distrust of its own review:** the policy is set before any review runs.
- **12, thinks policy is review:** the cycle wrote "even though it could merge itself".
- **13, security sign-off:** three of the six by-choice entries are not security work.

## Recommended next steps, by information value

1. **Answer the six by-choice entries as a batch** if the findings read fine; none holds a decision except Q-470's model pick. This costs nothing to test and clears the queue.
2. **Bound "by choice" in the skill** (one sentence at `SKILL.md:1094`): quota a loop will spend, and a finding that leads to an owner file, are not reasons; the test at line 128 governs asking before the act, not the merge after it. This is gate code, so it reaches the owner as one merge entry.
3. **Watch the count** of by-choice briefs for the next ten cycles; a non-zero count with a reason outside the bounded list is the falsifier for rank 2.
4. **Separately:** the review cap sends every capped loop to the owner (Q-459, Q-463). That is a written rule, not a belief, and changing it is its own question.
