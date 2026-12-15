Commit: 40b5fa1d
Fact-check runs: 1 + 1
# Code Review Rubric

**Scope:** fix/critic-report-names, pass 1 main...4fc5f9ac (full branch); pass 2 4fc5f9ac..40b5fa1d (loop-pass range from this file's stamp) | **Reviewed:** 2026-12-15 | **Status: 🟡 CONDITIONAL PASS** — pass 1's 9 ambers fixed in 40b5fa1d; pass 2's 5 ambers fixed in 7a86f525, awaiting the confirming pass

Reports: `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md` (k=1), `security-review-…`, `performance-review-…`, `api-consistency-review-…`, `architecture-review-2026-12-15-critic-report-names.md`.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red findings.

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
| A1 | Non-loop key `<date>.<branch>` does not match the gate's canonical rubric regex (`scripts/lib/rubric-check.sh:291`), so `rubric_lines` reads every dated rubric of an out-of-loop review; its second caller `scripts/lib/landings.sh` (digest 6b) then prints an older file's `Carried` reds as open. The research doc's "harmless" note is wrong. | Architecture | Coupling | architecture-review A1 (+ performance F4, api-consistency F7, security F4) | for-author | — | ✅ Fixed (40b5fa1d) | — |
| A2 | "In a build loop" is inferred from "the loop's instructions"; nothing mechanical names the key. A brief's `Branch:` line already is the signal. `skills/code-review/SKILL.md:1298-1303` | Architecture | Coupling | architecture-review A2 (+ api-consistency F5) | for-author | — | ✅ Fixed (40b5fa1d) | — |
| A3 | Research doc says earlier passes stay in `git log` because pr-prep commits review artifacts; pr-prep commits them before merging, not per pass. `docs/working/research-2026-12-15-critic-report-names.md:134` | Docs | Mostly Accurate | Fact-check claim 17 | for-author | — | ✅ Fixed (40b5fa1d) | — |
| A4 | Stale-replicate guard's unchanged phrase "glob `r*.md`" describes the old `-r<N>.md` tail. `skills/code-review/SKILL.md:508` | Docs | Mostly Accurate | Fact-check claim 21 | for-author | — | ✅ Fixed (40b5fa1d) | — |
| A5 | "The stage steps … cite it": the guard (:504), merge (:555) and Stage 2.5 steps 3-4 (:1062, :1067) use `<key>` without linking Output Locations. `skills/code-review/SKILL.md:1292-1293` | Docs | Mostly Accurate | Fact-check claim 22 | for-author | Row 1133 (2026-12-14, `fix/fact-check-report-names`): same class, "stated once" while steps restate | ✅ Fixed (40b5fa1d) | — |
| A6 | Test 4's "does not rule out the skill name" assertion only checks the string is present. `test/skills/code-review-report-names.bats:88-89` | Tests | Mostly Accurate | Fact-check claim 32 | for-author | — | ✅ Fixed (40b5fa1d) | — |
| A7 | Comment "a part may end with ." is true only for a part that is not last. `test/skills/code-review-report-names.bats:115-116` | Tests | Mostly Accurate | Fact-check claim 34 | for-author | — | ✅ Fixed (40b5fa1d) | — |
| A8 | Test 7 title says "other keys do not" pass `ownfile` but checks one key; a branch ending `-<stem>` does pass (suffix match). `test/skills/code-review-report-names.bats:131` | Tests | Mostly Accurate | Fact-check claim 35 (+ architecture-review A3, security note) | for-author | — | ✅ Fixed (40b5fa1d) | — |
| A9 | helpers.bash comment: "lexical glob order is date order" — a loop key keeps its brief's date, and `-`/`.` order differs within a date. `test/skills/helpers.bash:95-96` | Tests | Mostly Accurate | Fact-check claim 37 (+ architecture-review A5) | for-author | — | ✅ Fixed (40b5fa1d) | — |
| A10 | `--pr` review could take a brief's stem key through the `Branch:` route (a fork PR named like a brief's branch), overwriting the loop's rubric and replicates. `skills/code-review/SKILL.md:1299-1300` | Security | Low (pass 2) | security-reviewer p2 F1 | for-author | — | ✅ Fixed (7a86f525) | — |
| A11 | "In a build loop" (Step 1, rubric.md, Output Locations) no longer matches the stem rule's `Branch:` route, which also covers a hand-run review. `SKILL.md:113,117,760,1327`; `rubric.md:17-18,28` | API / Architecture | Minor (pass 2) | api-consistency p2 F1 + architecture p2 A2 | for-author | — | ✅ Fixed (7a86f525) | — |
| A12 | Research doc's C7 fix "8 or 4 for later units" still wrong (4 to 24). `research doc:19` | Docs | Incorrect (high) | Fact-check p2 claim 1 | for-author | — | ✅ Fixed (7a86f525) | — |
| A13 | "a PR number is not hex" is false; `pr<N>` is not hex because of `p`, `r`. Also "a stem continues with a letter or digit" omits a leading hyphen. `research doc:88-89` | Docs | Incorrect (high) / Mostly Accurate | Fact-check p2 claims 5b, 4 | for-author | — | ✅ Fixed (7a86f525) | — |
| A14 | Test 8 "every key form" pins only test-local `.pr42`/`.a1b2c3d` literals; changing the skill's forms fails no test (mutations M2, M3). `test/skills/code-review-report-names.bats:160-169` | Tests | Mostly Accurate / Minor | Fact-check p2 claim 36 + security p2 F2 + architecture p2 A1 | for-author | — | ✅ Fixed (7a86f525: skill examples pinned) | — |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `--pr` keys on the PR's head branch, which repeats across forks (`patch-1`); two such reviews on one day share files and the stale-replicate guard deletes the other's replicates. Key `--pr` reviews by PR number. `SKILL.md:1304-1316` | security-reviewer F1 (+ api-consistency F2) | Low | for-author | — | ✅ Fixed (40b5fa1d) |
| C2 | "No two reviews share a name" overclaims: two reviews of one branch on one day share files on purpose (continuation). `SKILL.md:1310-1316` | api-consistency F2 | Minor | for-author | — | ✅ Fixed (40b5fa1d) |
| C3 | Step 1 writes the non-loop rubric as `code-review-rubric-<date>.<branch>.md`, readable as the raw branch (a subdirectory for `feat/x`); a wrong spelling silently falls back to full scope. `SKILL.md:114-115` | api-consistency F1 + performance F1 (composed → X1) | Minor / Low | for-author | — | ✅ Fixed (40b5fa1d) |
| C4 | Leftover date-stamp wording: rubric.md:17-18 ("A new date mid-loop … copies") reads as applying to build loops; :54-58 rationale ("every other artifact … is already date-stamped") is no longer true. | api-consistency F3 | Minor | for-author | — | ✅ Fixed (40b5fa1d) |
| C5 | A build loop's key never changes, so "the one case" of in-place update of a prior loop's rubric (rubric.md:27) is every later loop's case; review-fix-loop.md:49's Carried-forward trigger never fires for a loop. | api-consistency F4 | Informational | for-author | — | ✅ Fixed (40b5fa1d; review-fix-loop.md note in research doc) |
| C6 | `test/skills/code-review-format.bats:7` usage comment still shows the old rubric name. | api-consistency F8, fact-check note | Informational | for-author | — | ✅ Fixed (40b5fa1d) |
| C7 | Research doc "(6 per unit)" for skill-named reports is wrong (12/8/4 per unit). `research doc:19` | Fact-check claim 3 (Incorrect, loop's own record) | Incorrect (high) | for-author | — | ✅ Fixed (7a86f525; 40b5fa1d still miscounted, see A12) |
| C8 | Research doc "about 40 other critic shapes" has no counting rule; case-only branch collision claim unverifiable in sandbox. | Fact-check claims 6, 16 | Unverifiable | for-orchestrator-synthesis | — | ✅ Fixed (40b5fa1d) |
| C9 | Commit 4fc5f9ac's "Stage steps … cite it" has claim 22's gap (loop's own record; branch unmerged, fixed by the skill text). | Fact-check claim 41 | Mostly Accurate | for-author | Row 1133 (same class) | Acknowledged (commit history) |
| C10 | Branch names keep every character, including shell metacharacters, in paths the guard deletes; only a hostile name reaches it (S1, out of scope). | security-reviewer F2 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C11 | Loop passes now get a real partial range from the agent-written `Commit:` stamp; decision log 63's full k=3 final pass bounds it. | security-reviewer F3, performance endorsement | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C12 | Gate groups `2026-12-14-foo` and `2026-12-15-foo` stems as one slug; skill treats them as two loops (advisory reader only). | security-reviewer F4 | Informational | for-orchestrator-synthesis | — | Acknowledged (research doc, For the dev cycle) |
| C13 | Collision test spends ~910 ms in 440 substitutions; own-file test sources the gate lib 88 times (~650 ms). Optional trims. | performance F2, F3 | Informational | for-author | — | 🟢 Open |
| C14 | SKILL.md grew ~370 tokens, read on every run; proportionate. | performance F5 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C15 | architecture-review's "most recent `security-review-*.md`" is not well defined (already so on main); exact lookup waits on eval regeneration (H3). | api-consistency F6, architecture-review A5 | Informational | for-orchestrator-synthesis | — | Acknowledged (research doc, H3) |
| C16 | The gate lib's header does not list the new suite that sources it; add in the gate follow-up. `scripts/lib/dev-cycle-read.sh:13-14` | architecture-review A4 | Informational | for-orchestrator-synthesis | — | Acknowledged (research doc, For the dev cycle) |
| C17 | Two leftover date-stamp phrases: "same dated file" (`SKILL.md:126`), "date-stamped per review" (`:1371`). | api-consistency p2 F2 (+ fact-check p2 note) | Informational | for-author | — | ✅ Fixed (7a86f525) |
| C18 | `_` is a new character in `docs/reviews/` names; no consumer breaks (`ownfile`, `rubric_lines`, `pathform`, pr-prep's scan checked). | api-consistency p2 F3 | Informational | for-orchestrator-synthesis | — | Acknowledged |
| C19 | Test comment "a build loop is recognised mechanically, by its brief's Branch: line" omits the instructions route. `bats:73` | Fact-check p2 claim 30 | Mostly Accurate | for-author | — | ✅ Fixed (7a86f525) |
| C20 | Key derivation from prose can still fall back to full scope silently; plan summary could name the rubric path looked up. | performance p2 F1 | Informational | for-orchestrator-synthesis | — | Acknowledged (research doc trigger) |
| C21 | Research doc "most of them a loop's own" cannot be read from names. `research doc:23` | Fact-check p2 claim 2b | Unverifiable | for-orchestrator-synthesis | — | Acknowledged |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/fact-check-report-names` / 2026-12-14 | Commit cdecb6a6 says Output Locations states the names once; the stage steps restate them | 🟡 Must Address → Accepted-immutable | commit cannot be edited; SKILL.md sentence reworded | Same class recurs (A5, C9); not inherited as a waiver: A5 is fixable in this branch's text. |

---

## ✅ Confirmed Good

No ✅ rows on a loop pass: endorsements stay pending execution verification until the terminal pass's Stage 2.5.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/code-review/SKILL.md:111-122` | api-consistency F1, performance F1 | composed → X1: Step 1 names the non-loop rubric with a bare `<branch>`, so an agent can look up a raw or slugged name that differs from Output Locations' encoded key and the loop-pass silently falls back to full scope; fix: name the encoded form in Step 1 (inherits 🟢, recorded as C3) |
| 2 | `skills/code-review/SKILL.md:1298-1316` | security F1, api-consistency F2, F5, architecture A2 | distinct defects: `--pr` fork collision (C1), overclaim wording (C2) and loop detection (A2) each state their own mechanism and fix |
| 3 | `scripts/lib/rubric-check.sh:289-296` | architecture A1, performance F4, api-consistency F7, security F4 | distinct defects: A1 states the landings consequence and fix; the others restate the regex mismatch or a separate stem-grouping gap (C12) |
| 4 | `test/skills/code-review-report-names.bats:131-146` | fact-check 35, architecture A3, performance F3 | distinct defects: title overclaim (A8) vs runtime (C13) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
