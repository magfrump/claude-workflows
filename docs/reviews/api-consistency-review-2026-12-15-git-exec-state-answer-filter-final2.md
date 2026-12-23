Commit: fe2dd03c

# API Consistency Review — feat/git-exec-state-answer-filter (final confirming pass 2, after the merge of main)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (17 files, 1,186 added lines), with extra attention on `dffa3867..fe2dd03c` (the final-pass fix round 7de62b97, test title 6c54e869, and the merge fe2dd03c that brought in `check_answer`'s range-line reader)
**Date:** 2026-12-15
**Based on:** Stage 1 merged fact-check summary (k=3 at fe2dd03c; `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`); override log rows 1144-1158 of `docs/reviews/override-log.md`

## Baseline Conventions

- **Script modes** (`scripts/dev-cycle.sh` usage block): `--check-*` modes are read-only, print one line per argument and exit 0, and a refusal is an answer (`skip ID: WHY`), not an error; exit 1 is bad usage or a missing default branch. Mode lines in the header give the printed shapes.
- **Refusal wording** (`scripts/build-loop.sh:148,208,217,246`): `refuse NOUN: WHY` lines.
- **Reader lib helpers** (`scripts/lib/*.sh`): short subsystem prefix per lib (`mig_`/`conv_` in `migrations.sh`; `ges_` here), globals UPPER_CASE with the same prefix.
- **The answer-reader contract** (`check_answer` in `scripts/lib/dev-cycle-read.sh:1538-1648` and its table at :1400-1431): printed shapes are exactly `skip ID: WHY`, `open ID`, `WORD ID from PATH:LINE` (open entry, a file answers it; rows 21), and `WORD ID` (entry marked ANSWERED, row 22), WORD one of `keep`, `drop`, `done`, `unrecognized`. `answer_word` (:1510-1512) strips the ` from ` suffix. Callers that compare whole lines: `build-loop.sh`'s `approval()` and, on this branch, `ges_baseline`.
- **Question-heading slugs** (`skills/dev-cycle/SKILL.md`): `merge-gate-STEM-SHA12`, `capped-`, `image-lag`; this branch adds `git-exec-state-` + 16 hex.

## Merge-specific contract check (the range-line reader)

I read `check_answer` end to end after the merge (dev-cycle-read.sh:1538-1648). The range-line code (rows 23 to 25) adds only `skip` outputs. A taken range line sets `src`/`fr` exactly as a single line does, so its open-entry output is still `"$fr $a from $src"`, and for an answered entry it is still `"$hit $a"`. The final echo is unchanged:

```
  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi
```

For an open entry, `fr` is only `keep|drop|done` from a range row (every other `res` hits `elif [[ "$hit" == open ]]; then echo "skip ..."; return`). So:

- Claim 1 (dev-cycle-read.sh:1434-1437): holds. No range-line path prints a ` from` suffix for a closed entry, and none prints a new shape.
- Claim 2 (git-exec-state.sh:113-124, the filter property; `answer_word` as the one classifier): holds. `ges_baseline`'s case arms (:133-150) still cover every shape `check_answer` can print, and the `"$out"` arm (no known shape) is still the fallback.
- Claim 4 (contract table test columns): `bats -f "contract table names only tests"` passes at fe2dd03c (output in the critic's scratch directory, `contract.txt`). `t20` is on rows 21 and 22 and `t21`/`t22` are on rows 23 to 25. Each prefix starts one `@test` title (`git-exec-state.bats:147`, `dev-cycle.bats:1173,1258`).

## Name-Pattern Audit

Since dffa3867 the only change to a public name is a wording change: `changed again:` lost its trailing "; file a new entry" (7de62b97). The new test title (6c54e869) is not public surface. The table re-audits the branch's whole public surface against main.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--git-exec-baseline` | CLI flag | `--check-answer`, `--check-brief`, `--check-fix` | `scripts/dev-cycle.sh:9-14` | A noun among `--check-*` read modes. Covered by override row 1145 (Won't-Fix); the usage line marks it as the one mode that writes |
| `## 7c. Git exec state` | digest section | `## 7b. Pending migrations`, `## 8. Skipped inputs` | `scripts/dev-cycle.sh` (section printf lines) | Consistent: the `N[letter]. Title` shape, and the section test lists it |
| `refuse baseline: WHY` | output word | `refuse state WHAT: WHY`, `refuse main-log: WHY`, `refuse PATH: WHY` | `scripts/build-loop.sh:148,208,217` | Consistent in shape. Exit 0 vs 2 is covered by override row 1152 (Won't-Fix) |
| `declined:`, `changed again:`, `baseline written:` | output words | `skip ID:`, `open ID` | `scripts/lib/dev-cycle-read.sh:1538-1648` | No existing precedent for these three words in `scripts/*.sh` / `scripts/lib/*.sh`. They are pinned by the usage line and the skill-words test (`git-exec-state.bats`, "the skill's 7c lines name each word") |
| `Git exec state hash:`, `Entry heading:` | digest line labels | `Main at:`, `Window` line | `skills/dev-cycle/SKILL.md` record template | Consistent: `Label:` then a value, copied into the record as `Main at:` is |
| `git-exec-state-` + 16 hex | heading slug | `merge-gate-STEM-SHA12`, `capped-`, `image-lag` | `skills/dev-cycle/SKILL.md` (step 9 and step 7) | Consistent: lower-kebab slug that pins its object by a hex prefix, as `merge-gate-` pins a tip |
| `ges_*` (`ges_baseline`, `ges_refuse`, `ges_decline`, `ges_run`, `ges_section`, `ges_recorded`, `ges_load`, `ges_ok`) | functions | `mig_reset`, `conv_check`, `check_answer` | `scripts/lib/migrations.sh` | Consistent: lib prefix plus a verb or noun |
| `GES_*` (`GES_SLUG`, `GES_HDR`, `GES_LIB`, ...) | globals | `GATE_CODE`, `ANSWER_HEADING`, `ANS_ROWS` | `scripts/lib/dev-cycle-read.sh` | Consistent |
| `cw-git-exec-state` | persisted file | none in the common git dir | none: searched `scripts/` and `devcontainer-config/` for `cw-` | First of its kind. Covered by override row 1155 (Won't-Fix) |

## Findings

#### 1. The c2 design record still calls the range-line reader a future change, and its revisit trigger expects the reader to add a shape

**Severity:** Minor
**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309` (and the trigger at :277)
**Move:** 3 (documentation drift in the consumer contract)
**Confidence:** High
**Legibility target:** A future maintainer of `ges_baseline` who reads section 9 to learn whether the reader change has landed and whether row 20 backs a range-line close. Today they would conclude that neither is true.

Evidence (verbatim):

```
A later roadmap item has `check_answer` read a range line (`Q-A..B: [N]`) in an answers file. ...
After the close, the entry prints `keep ID` only if `check_answer`'s row 20 (...) accepts a range line as that backing, which is that change's own job. If it adds a new printed shape for an answered entry, ...
```
(:309; truncated: the remainder of the paragraph names `ges_baseline`'s last case arm and the skill's one mention of the shape)

```
`check_answer` gains a printed shape for an answered entry other than `keep ID` (the range-line reader below);
```
(:277, one clause of the revisit-trigger line)

The reader is on main now (merged at fe2dd03c). Row 20 accepts a range line as backing: `dev-cycle-read.sh` sets `cl=1` for any `res` keep/drop/done row whose `P:` matches the recorded close, range rows included. It also added no printed shape (see "Merge-specific contract check" above). The account of where the two touch is still right. What is stale is the tense and the conditionals, and the trigger's parenthetical now points at a change that has landed without firing it. This is the Stage 1 Stale (high) item, raised here because section 9 is the written contract between the two callers. No override row covers it: the merge changed its premise.

**Recommendation:** Rewrite :309 in the present tense: the reader landed at the merge, row 20 accepts a range line as backing, and no new printed shape was added. Drop "(the range-line reader below)" from :277, or reword it to say the trigger did not fire when the reader landed.

#### 2. The skill's "whatever follows the option" is narrower than stated once range lines exist

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:452`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility target:** The cycle agent following the 7c paragraph. It needs to know what `--check-answer` prints for an open 7c entry an answers file answers, so that it reads PATH:LINE only when one is printed.

Evidence (verbatim, one sentence of the paragraph; truncated: the paragraph goes on to the close rule and the `declined:` / `changed again:` / `refuse baseline:` routes):

```
For an open entry an answers file answers, `--check-answer` prints the same `keep Q-NNN from PATH:LINE` whatever follows the option, so read the line at PATH:LINE itself.
```

This is still true for a line of the entry's own (`Q-NNN: [1], but ...`). A range line with any text after its option is refused (row 23: "answers with something other than one plain option ...", `dev-cycle-read.sh`, the `*)` arm of the range `case`), and so is a range line with text under it. That prints `skip Q-NNN: PATH:LINE, a range line, ..., so it is not read for Q-NNN`. The error is in the safe direction, because a skip is a refusal and the skill already routes skips. But the sentence is now a universal claim with an exception the agent can meet. The fact-check's replicates disagree on this (r3 Stale, r2 Mostly accurate); I side with r3 because the sentence carries no qualifier. The same wording appears in the c2 doc's "What still reads as accept" paragraph (around :305).

**Recommendation:** Qualify the claim to "for a line of the entry's own" (a range line with text after its option is a `skip`), or drop "whatever follows the option" and keep the instruction to read PATH:LINE.

#### 3. The contract comment ges_baseline relies on lists three bare words; the lib also relies on a fourth

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1434-1437`
**Move:** 8 (nullability/shape contract)
**Confidence:** High
**Legibility target:** Whoever next edits `check_answer`'s output. The "change them together" note should list every shape `ges_baseline` treats as closed.

Evidence (verbatim):

```
# A bare "keep ID", "drop ID" or "done ID" is an entry marked ANSWERED (row 22), and a line ends
# " from PATH:LINE" only when the entry is open (row 21; an open entry no file answers prints "open ID").
# lib/git-exec-state.sh's ges_baseline relies on both to refuse an open entry
# (t20, its cases "an open entry a file answers"): change them together.
```

`ges_baseline` (git-exec-state.sh:134) also treats a bare `unrecognized ID` as an answered entry:

```
    "keep $1"|"drop $1"|"done $1"|"unrecognized $1")
```

Row 22's H includes `unrecognized`, so the code is right. The comment just names three of the four bare words that `ges_baseline`'s first arm takes. The arm only declines on `unrecognized`, so no write depends on the gap. The range-line merge did not change this.

**Recommendation:** Optional: add `"unrecognized ID"` to the comment's list.

#### 4. The differential corpus (t20) has no range-line case, but the table now cites it on the rows range lines feed

**Severity:** Informational
**Location:** `test/scripts/git-exec-state.bats:147` (no match for `Q-00N..` in the file); `scripts/lib/dev-cycle-read.sh` table rows 21-22 (`| t5 t7 t20`, `| t1 t2 t3 t4 t7 t20`)
**Move:** 3 (test drift)
**Confidence:** High
**Legibility target:** A reader of the contract table who takes `t20` on rows 21 and 22 to mean that the filter property is tested for every way those rows are reached.

Evidence (verbatim):

```
# 21 | H open, SRC set | R1 ID from SRC | t5 t7 t20
# 22 | otherwise: H with every file line agreeing, or R1 unrecognized against a recorded H | H ID | t1 t2 t3 t4 t7 t20
```

Since the merge, a taken range line reaches rows 21 and 22 (an open entry the range answers, and a closed entry whose row-20 backing is a range line). The corpus that runs both readers over one history set has no such case. The Stage 1 replicates' own probes (6 to 10 range-line histories each) found that the filter property held, and the reader's own tests t21/t22 pin the printed shapes, so this is a coverage observation, not a defect. It is not covered by override row 1148, which concerns run time.

**Recommendation:** If the corpus is touched again, add two cases: an open 7c entry answered by `Q-001..002: [1]` (refuses), and the same entry closed `Q-001: [1] (from PATH:LINE)` citing that range line (writes).

## What Looks Good

- **The filter still holds after the merge.** `ges_baseline`'s arms match `check_answer`'s full set of printed shapes, and the reader added no shape, so the last-arm fallback ("a line in no known shape") remains a fallback only.
- **The heading check runs before the decline (7de62b97).** An entry with another heading can no longer print `declined:` for this state, which makes `declined:` mean exactly "a 7c entry answered, not keep", as the updated function comment says. The new corpus line (`entry OPEN ... merge-x-...; ans 'Q-001: [2]'`) pins it.
- **The messages restate no rule** (`changed again:` lost "; file a new entry"; `([1] accepts)` replaces "[1] or keep alone"). The routing lives only in the skill, and the new skill-words test checks that each word the skill routes on is a line start in the lib.
- **The merge resolution of the contract table is clean.** The legend lists t20 in order between t19 and t21, and the contract-table test passes.
- Usage-line output words (`baseline written:`, `changed again:`, `declined: ... reads WORD`, `refuse baseline:`) match the code word for word.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | c2 doc section 9 and its revisit trigger treat the range-line reader as future | Minor | `docs/working/research-2026-12-07-git-exec-state-c2.md:309` (:277) | High |
| 2 | "whatever follows the option" is false for a range line with text after it (a skip) | Minor | `skills/dev-cycle/SKILL.md:452` | High |
| 3 | Contract comment lists keep/drop/done, but not the bare `unrecognized ID` ges_baseline also takes | Informational | `scripts/lib/dev-cycle-read.sh:1434-1437` | High |
| 4 | t20 cited on rows 21/22 but its corpus has no range-line case | Informational | `test/scripts/git-exec-state.bats:147` | High |

## Overall Assessment

The branch's public surface is consistent with the repo's conventions, and the merge of main did not break its contract with `check_answer`. The range-line reader adds only `skip` lines and reuses the row 21 and row 22 shapes, which `ges_baseline` already classifies, so the filter property and the reader-lib comment's guarantees still hold. Every finding is in documentation or test coverage, and none of them can make the mode write when it should not. The two Minor items are prose the merge made stale: a design record in the future tense, and a skill sentence whose universal claim now has a safe-direction exception. Both can be fixed in place in a sentence each. Nothing here argues against landing.

## Goal-Alignment Note

**Success criterion (verbatim):** "a markdown report saved to docs/reviews/api-consistency-review-2026-12-15-git-exec-state-answer-filter-final2.md, structured per the api-consistency-reviewer skill."

**Answered:** Every printed shape `check_answer` can produce after the range-line merge is classified by `ges_baseline`, and claims 1, 2 and 4 hold. Claim 3 (c2 section 9) is stale in tense only (Finding 1). Claim 5's sentence at SKILL.md:452 is stale for range lines, in the safe direction (Finding 2). The step-9 rider and the template line are consistent. Claim 6: the merge commit message lists its two conflicted files and makes no other claim. The 7de62b97 subject ("the heading before the answer's word, no value hash in a committed entry, messages that restate no rule") matches its diff to `git-exec-state.sh` and the skill.

**Out of scope:** Exploitability (security critic), run time (performance; override row 1148), and the size count, which was not recounted after the merge (Stage 1 Unverifiable).

**Escalate:** None.

**Decisions:** No overridden finding was re-filed. Rows 1145, 1152 and 1155 are cited in the audit table as covering their names, and none of their revisit triggers has fired.
