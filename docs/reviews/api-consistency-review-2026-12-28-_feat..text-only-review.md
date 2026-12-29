Commit: 8746af78

# API Consistency Review: feat/text-only-review

**Scope:** `git diff main...HEAD` (whole branch), plus unchanged consumers in skills/, workflows/, guides/, scripts/, AGENTS.md and GEMINI.md
**Date:** 2026-12-28
**Based on:** fc-summary-p1.md (code fact-check, k=1). I read the rules statically and ran no loop.

### Baseline Conventions
- `--loop-pass` sets four things: k=1, the delta range, the first-red short-circuit and `--no-gate`. It also skips Stage 2.5.
- A run without the flag is the confirming pass: k=3, full panel, and it writes `Loop closed at` when clean.
- Each rule has one owner and other files link to it (`workflows/review-fix-loop.md:8`).
- A skipped core critic is recorded with a reason and an observed signal.
- `Fact-check runs:` is a strict numeric line, and the cycle quotes it to the owner.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Text-only scope` | skill section | `Large diff triage`, "Loop-pass default range" | `skills/code-review/SKILL.md`, Step 1 | Consistent |
| `Text-only branches` | workflow section | `Early split trigger`, `Exit conditions` | `workflows/review-fix-loop.md` | Consistent. "Branch" and "scope" differ on purpose, and the two link to each other |
| `k=1 (text-only scope, decision log 100)` | report header value | `k=1 (loop pass, decision 031)`, `k=2 (one replicate failed)` | `skills/code-review/SKILL.md:511,684` | Consistent |
| `text-only scope` | skip reason | `loop-pass short-circuit (behavioral red confirmed)` | `skills/code-review/SKILL.md:837` | Name is consistent; the signal is missing (finding 6) |
| `text-only` / `full` | command output | `--full` | `skills/code-review/SKILL.md:129` | Consistent |

### Findings

#### 1. The cap and send-back rules still count to three, but a text-only loop's last pass is the second
**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:82` against `:30`, `:32`, `:75`, `:107`; also `guides/pr-prep-quick-ref.md:53`
**Move:** 3 (consumer contract)
**Confidence:** High on the gap, Medium on how a loop would resolve it
**Legibility-target:** for-author

**Evidence:**
- `:82` "The last pass is the second. It is the third only when the second raised a Must Fix finding."
- `:75` "If none of these conditions holds at the end of iteration 3, you have hit the cap."
- `:30` "A loop whose branch has used its three iterations (or a granted bound's) and has no cap decision recorded for the next one writes the [cap decision]"
- `:32` "When the dev cycle sends a ready branch at its review cap back to its loop"

Two cases have no answer:
- **Second pass meets no exit, with no red.** An example is an amber left open without an author note. No third pass is allowed and no gate fires. This extends fact-check item 18.
- **Text-only branch that finished at pass 2 is sent back** for a conflict or a failure-pattern gap. It has not used three iterations, so neither the cap decision nor the `Cap-exempt` route clearly applies. `:82` also denies it another pass. One reader would merge the fix unreviewed, and another would run a forbidden third pass.

**Recommendation:** Say in "Text-only branches" that its last pass is "the cap" wherever this document says three iterations, for the gate and for send-backs. No other file then needs to change.

#### 2. "`--loop-pass` changes nothing but the pause" contradicts Stage 2.5
**Severity:** Inconsistent
**Location:** `skills/code-review/SKILL.md:190` against `:1109` and `:302-307`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `:190` "`--loop-pass` changes nothing but the Fact-Check Gate's pause, which it still skips"
- `:1109` "On a `--loop-pass`, skip it too: routed claims stay *pending execution verification*"
- `:303-305` "Enables the [first-red short-circuit] … and the [loop-pass default range]"

With the flag on a text-only scope, one rule runs the submitted-claims pass and the other skips it. The flag's own definition in Step 6 has no exception and no link. This matters when someone passes the flag by habit, which `pr-prep.md:243` still tells them to do (finding 3).

**Recommendation:** Add "and Stage 2.5 runs" to `:190`, or name it as a second effect. Add a short "(on a text-only scope, see …)" to the Step 6 entry.

#### 3. pr-prep still tells every non-final pass to use `--loop-pass`
**Severity:** Inconsistent
**Location:** `workflows/pr-prep.md:243` (not in the diff)
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `pr-prep.md:243-244` "Pass `--loop-pass` to `/code-review` on any pass you expect to be followed by a fix — i.e., every pass except the one you run to *confirm* the branch is clean"
- `review-fix-loop.md:81` "Every pass is a confirming pass: run it without `--loop-pass`."

The exception at `:235` covers only "item 1", and this paragraph is a separate one below the list. Fact-check item 17 confirms it. Dropping item 1 also drops its sentence that sets the range for other review skills ("Brief any other review skill … on the same range"), so `/self-eval` has no stated range on a text-only second pass.

**Recommendation:** Widen the `:235` clause to "item 1 and the short-circuit paragraph below do not apply: run every review skill on the full branch, without `--loop-pass`".

#### 4. The `Loop closed at` lifecycle depends on a flag that text-only loops never pass
**Severity:** Inconsistent
**Location:** `skills/code-review/SKILL.md:143-150`; `skills/code-review/references/rubric.md:26-28`, and its paragraph on the `Fact-check runs:` line
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `SKILL.md:132` "On a `--loop-pass` run with none of the flags above", which governs `:143-146` "If that file carries a `Loop closed at <sha>` line … remove both marker lines"
- `SKILL.md:148-149` "Only the final confirming pass … runs without `--loop-pass`"
- `rubric.md` "a later loop pass that finds it starts a new loop with full-branch scope and removes both marker lines"

**Writing the line** still works, because a clean text-only pass is a confirming pass. **Removing it** has no owner. When a closed text-only branch is reopened, its next pass rewrites `Commit:` but may leave the old `Loop closed at`, so an unclean rubric reads as closed. It is also unclear whether `Fact-check runs:` restarts or appends.

The failures I traced are on the safe side. The send-back block requires the two shas to match, and a later `--loop-pass` falls back to full scope.

**Recommendation:** Add one sentence to "Text-only scope": a pass that finds `Loop closed at` starts a new loop as Step 1 describes, with or without the flag.

#### 5. A correct text-only loop's output reads as a missing confirming pass
**Severity:** Inconsistent
**Location:** `skills/code-review/references/rubric.md:35-37`; consumers `skills/dev-cycle/SKILL.md:1041-1043` and `scripts/lib/rubric-check.sh:359`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `rubric.md` "two loop passes and a confirming pass read `Fact-check runs: 1, 1, 3` and a standalone review reads `Fact-check runs: 3`"
- `dev-cycle/SKILL.md:1041-1043` "A `fact-check-runs` line: "fact-check runs per pass in PATH: WORDS", WORDS the line's own words after the PATH"

A text-only loop writes `1`, `1, 1` or `1, 1, 1`. The gate accepts all of them, so nothing breaks mechanically. The merge entry then shows the owner "1, 1", which is also what a loop that skipped row 63's three-run pass would show. The new section puts "text-only" in the plan summary, the fact-check header and the skip reason, but the cycle's review line quotes none of those.

**Recommendation:** Add a text-only example (`1, 1`) to `rubric.md`. Have the rubric's `**Scope:**` line say "text-only", and have the dev cycle's `fact-check-runs` clause add "(text-only)" when it does. The count line's grammar forbids notes, so do not put it there.

#### 6. The performance skip has a reason but no signal, and the section's definition excludes it
**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:188-189` against `:896`; `skills/code-review/references/rubric.md:175-180`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `SKILL.md:896` "with the critic name, the skip reason, and the specific signal observed"
- `rubric.md:175` "Core critics downgraded by the Stage 1.5 critic gate"

The table has three columns and the new rule fills two. The text-only skip is also not a Stage 1.5 downgrade.

**Recommendation:** Name the signal as the scope command's `text-only` output, and add "or by a text-only scope" to the `rubric.md` sentence.

#### 7. `--all-critics` has two definitions
**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:193` against `:294-295`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `:294` "`--all-critics` — disable the Stage 1.5 critic gate (run every core critic regardless of diff-shape or fact-check evidence signals)."
- `:193` "`--all-critics` turns this section off: the user wants the full review, three fact-check runs included."

The flag now also changes the fact-check count and contextual selection. Someone reading the flag list will not learn that it triples Stage 1 on a text-only scope. `--all-critics --loop-pass` is also ambiguous: `:193` says three runs, while the loop-pass rule says one.

**Recommendation:** Add the text-only effect to the Step 6 entry, and end `:193` with "unless `--loop-pass` sets one".

#### 8. Other places state the old rule without the exception
**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:255-257`, `guides/skill-trigger-guide.md:15,43`, `scripts/build-loop.sh:2465-2466`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `SKILL.md:255` "**Core critics (always run in Stage 2):**", listing `performance-reviewer.md`. The same list at `:25-27` did get the exception.
- `skill-trigger-guide.md:43` "Stage 2: three core critics (`security-reviewer`, `performance-reviewer`, `api-consistency-reviewer`)"
- `build-loop.sh:2465` "decision-log rows # 63 and 90) names the code-review skill for every review pass"

**Recommendation:** Fix `SKILL.md:257`, because an orchestrator acts on it. Add row 100 to the script comment. The guide is a summary that Stage 1.5 already qualifies, so changing it is optional. `AGENTS.md:30` and `GEMINI.md:30` have the same summary and need no change.

#### 9. The go question's size scale assumes three passes
**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1298-1299`
**Move:** 3
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** "small: one area and one review pass; medium: a few files with tests, or two passes; large: gate code, several areas, or all three passes"

The scale still works, but past `spent:` totals for text-only loops were earned under the full review. They will overstate the next one until new totals are logged.

**Recommendation:** No change needed on this branch.

### What Looks Good
- The scope test and the pass count each have one owner. pr-prep, the quick reference and the build-loop prompt link to them instead of restating them, and all the new relative links and anchors resolve.
- The exception is stated at Stage 1's k rule, the plan-summary count, the reminders and the `Fact-check runs:` definition.
- The build-loop prompt depends on the installed skill having the section, so an older installed copy falls through to the full review.
- `Fact-check runs:` keeps its grammar, so `rubric-check.sh` needs no change.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Cap and send-back rules still count to three | Inconsistent | `workflows/review-fix-loop.md:82` | High |
| 2 | `--loop-pass` claim contradicts Stage 2.5 | Inconsistent | `skills/code-review/SKILL.md:190` | High |
| 3 | pr-prep `--loop-pass` paragraph lacks the exception | Inconsistent | `workflows/pr-prep.md:243` | High |
| 4 | Nothing removes `Loop closed at` without the flag | Inconsistent | `skills/code-review/SKILL.md:143-150` | Medium |
| 5 | `1, 1` reads as a skipped confirming pass | Inconsistent | `skills/code-review/references/rubric.md:35-37` | Medium |
| 6 | Performance skip lacks a signal | Minor | `skills/code-review/SKILL.md:188` | High |
| 7 | `--all-critics` defined two ways | Minor | `skills/code-review/SKILL.md:193` | High |
| 8 | Old rule left in three places | Minor | `skills/code-review/SKILL.md:255` | High |
| 9 | Size scale assumes three passes | Informational | `skills/dev-cycle/SKILL.md:1298` | Medium |

### Overall Assessment
The change follows the repo's naming and one-owner conventions, and I found nothing Breaking. The weak spot is that `--loop-pass` used to stand for "not the final pass", and several rules still rely on that. Text-only loops drop the flag, so those rules (Stage 2.5, `Loop closed at`, pr-prep's paragraph, the cap) need a word each. Findings 1 to 4 can be fixed with about one sentence each in the two owner sections, plus the clause in pr-prep.

### Goal-Alignment Note
- **Success criterion restated:** a critique structured per the api-consistency-reviewer skill, returned in full.
- **Answered:** yes. I checked consumers in skills/code-review and its references, workflows/, guides/, skills/dev-cycle, scripts/build-loop.sh, scripts/lib, AGENTS.md and GEMINI.md.
- **Out of scope:** the replay's figures, and how the scope command handles symlinks, executables and submodules (routed to security by the fact-check). I ran no tests.
- **Escalate:** to the orchestrator, finding 1 needs a choice: does a text-only branch sent back after pass 2 get a third pass, or the cap route?
