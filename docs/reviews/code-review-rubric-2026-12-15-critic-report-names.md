Commit: 258c310c
Loop closed at 258c310c
Fact-check runs: 1, 1, 3
# Code Review Rubric

**Scope:** fix/critic-report-names, pass 1 main...4fc5f9ac (full branch); pass 2 4fc5f9ac..40b5fa1d (loop-pass range from this file's stamp); final confirming pass main...258c310c (full branch, k=3, no --loop-pass) | **Reviewed:** 2026-12-15 | **Status: 🟡 CONDITIONAL PASS** — no red; the final pass's 13 ambers (A15-A27) are fixed in 6cfd5a3d or acknowledged with notes; that fix commit follows the third and last review pass and was not re-reviewed (3-iteration cap). Single-sample review; absence of findings is not an attestation.

Reports (final pass; each `<kind>[-r<N>]-2026-12-15-critic-report-names.md` in `docs/reviews/`): `code-fact-check-report-` (merged k=3, replicates `-r1`..`-r3`, plus the Stage 2.5 submitted claims 74-79), `code-fact-check-submitted-claims-`, `security-review-`, `performance-review-`, `api-consistency-review-`, `architecture-review-`, `tech-debt-triage-review-`. The k=3 replicates were run by the previous dispatch against 258c310c and reused here (their `Commit:` lines match the reviewed HEAD); the merge, critics, Stage 2.5 and this synthesis ran in this dispatch.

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
| A15 | Research doc says DD candidate [5] (date + hash) "passes the hard lines"; it fails B2, since loop names would not end in `-<stem>.md`. `research doc:82` | Docs | Incorrect (medium) | Fact-check final claim 17 (single-replicate) | for-author | — | ✅ Fixed (6cfd5a3d) | — |
| A16 | DD matrix label "stem or date.branch" shows the pass-1 key form. `research doc:102` | Docs | Stale | Fact-check final claim 21 | for-author | — | ✅ Fixed (6cfd5a3d) | — |
| A17 | Commit messages carry superseded or overstated text: 4fc5f9ac's `<date>.<branch>` key (claim 68, Stale) and "stage steps cite it" (claim 69); 40b5fa1d's fix map lists C7 as fixed (claim 71). | Docs | Stale / Mostly Accurate | Fact-check final claims 68, 69, 71; escalation E6 | for-author | Row 1133 (same class, Accepted-immutable) | Acknowledged | Accepted-immutable: rewriting them would move the branch below its dispatch commit. The later commits and this rubric record the corrections. Revisit trigger: if the branch is squashed for merge, drop these sentences from the squashed message. |
| A18 | Research doc's list of files naming a critic report path omits 7 recorded architecture-review eval outputs. `research doc:38-44` | Docs | Mostly Accurate | Fact-check final claim 11 | for-author | — | ✅ Fixed (6cfd5a3d) | — |
| A19 | Research doc's plan overstates what the new test checks and omits test 8 and the `code-review-format.bats:7` fix. `research doc:158-159` | Docs | Mostly Accurate | Fact-check final claim 26 | for-author | — | ✅ Fixed (6cfd5a3d) | — |
| A20 | Transition: most loops in flight named their rubric after the branch slug (3 of 4 open loop branches), so after merge their next pass finds no `<stem>` rubric, reviews the full branch and misses an old file's short-circuit marker (may short-circuit once more). The "today only" window is also wrong: it lasts until briefs dated on or before the merge day close. | Docs / Behaviour (transition) | Incorrect (high, endorsement) / Mostly Accurate | Performance endorsement 3 refuted by Stage 2.5 claim 78; fact-check final claim 35 | for-author | — | Acknowledged | Documented in the research doc's For the dev cycle (two transition bullets) with the remedy (rename the rubric to the stem on the next pass). Recall stays bounded: each loop's terminal pass runs the full panel at k=3 and never short-circuits. Revisit trigger: a loop in flight at merge whose rubric gains a second `Loop-pass short-circuit` marker, or a loop record showing two skipped critic panels. |
| A21 | A misspelt key also loses the short-circuit's once-per-loop bound, not only the range ("loses no recall" understates). `research doc:176` | Docs | Mostly Accurate | Fact-check final claim 36 + performance F1 + tech-debt TD2 | for-author | — | ✅ Fixed (6cfd5a3d: doc states it; helper stays a watched follow-up) | — |
| A22 | "This is the one statement of the rule", but Step 1 restated the non-loop key form and its `/` encoding, and no test tied the two (mutation passed 27/27). `SKILL.md:114-116` | Docs / Tests | Mostly Accurate / Minor | Fact-check final claim 42, escalation E1; architecture F1; api-consistency F2; tech-debt TD1 | for-author | Row 1133 (same class) | ✅ Fixed (6cfd5a3d: Step 1 names the rubric by this review's key with another date; test 3 fails if Step 1 restates the form) | — |
| A23 | The "In a build loop" definition's scope list omits the first-red short-circuit, which uses the phrase at :760. `SKILL.md:1305-1306` | Docs | Mostly Accurate / Minor | Fact-check final claim 44; api-consistency F1; architecture F3 | for-author | — | ✅ Fixed (6cfd5a3d) | — |
| A24 | Replication suite's "does not list the replicate reports" assertion greps the whole skill, so the guard's text keeps it green if the tree drops r1. `test/skills/code-review-factcheck-replication.bats:57-59` | Tests | Mostly Accurate | Fact-check final claim 54 | for-author | — | Acknowledged | The gap predates this branch (the grep is main's); `code-review-report-names.bats` test 1 checks the tree itself for r1-r3. Revisit trigger: when report-names test 1 is removed or narrowed, or the replication suite is next edited, scope that grep to Output Locations. |
| A25 | Test titles overclaim: test 1 "names every report" (checks required kinds), test 2 "no date-only … name" (placeholder forms only), test 3 "stated once" (one phrase). `code-review-report-names.bats:45,59,66` | Tests | Mostly Accurate | Fact-check final claims 59, 60, 61 | for-author | — | ✅ Fixed (6cfd5a3d: titles say what is checked) | — |
| A26 | Test 8 comment says a change to either key form fails; only a change to the examples does. `code-review-report-names.bats:155-161` | Tests | Mostly Accurate | Fact-check final claim 65 | for-author | — | ✅ Fixed (6cfd5a3d) | — |
| A27 | The `--pr` exclusion guarded only the `Branch:` route: a `--pr` run whose instructions name a brief took the stem key and could rewrite the loop's rubric stamp; no test pinned the clause (mutation stayed green). `SKILL.md:1299-1301` | Security / Tests | Mostly Accurate (endorsement) / Informational | Stage 2.5 claim 77; security final F1; fact-check escalation E2 | for-author | — | ✅ Fixed (6cfd5a3d: the no-`--pr` condition covers both routes; test 3 pins it, mutation-checked) | — |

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
| C22 | Short-circuit step 6 said "rubrics for this branch … the canonical name", older than the key and silent on `.pr<N>`. `SKILL.md:757-758` | api-consistency final F3 | Informational | for-author | — | ✅ Fixed (6cfd5a3d) |
| C23 | The `rubric_lines` contract is pinned by the regex's text, not by calling the function. `code-review-report-names.bats:162-176` | architecture final F2; tech-debt TD3 | Informational | for-orchestrator-synthesis | — | Acknowledged (research doc, For the dev cycle: next gate change) |
| C24 | Gate comments say SLUG where the skill says key (`rubric-check.sh:242`, `build-loop.sh:530`). | tech-debt TD4 | Low | for-orchestrator-synthesis | — | Acknowledged (research doc, For the dev cycle) |
| C25 | `latest_rubric` in `test/skills/helpers.bash:93-107` has no caller, and its rewritten comment calls the lexically last rubric "newest". | tech-debt TD5 | Low | for-author | — | 🟢 Open |
| C26 | Critic skills' standalone save paths keep date-only or fixed names (two naming schemes). | tech-debt TD6 | Low | for-orchestrator-synthesis | — | Acknowledged (research doc: at the next eval regeneration) |
| C27 | Case-only branch collision claim needs a case-insensitive host check. `research doc:91` | Fact-check final claim 20 (Unverifiable), escalation E4 | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |
| C28 | The `<sha>..HEAD` range holds within one loop only; a second loop on the same brief also starts full-branch, since a stem key never changes. | Stage 2.5 claim 76 (Mostly Accurate) | Informational | for-orchestrator-synthesis | — | Acknowledged (by design: `Loop closed at`) |
| C29 | Test-time trims still optional (case 7 re-sources the gate lib 88 times); timings taken under load. | performance final F2 (= C13) | Informational | for-author | — | 🟢 Open |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/fact-check-report-names` / 2026-12-14 | Commit cdecb6a6 says Output Locations states the names once; the stage steps restate them | 🟡 Must Address → Accepted-immutable | commit cannot be edited; SKILL.md sentence reworded | Same class recurs (A5, C9); not inherited as a waiver: A5 is fixable in this branch's text. |
| `feat/code-review-every-pass` / 2026-11-26 (rows 1060, 1078) | The `Fact-check runs:` rule lives in references/rubric.md alone; the count is the loop's own report | 🟢 Consider → Deferred / Acknowledged | no second statement wanted; no check compares the line with agents started | Matched on the `Fact-check runs:` line; this rubric's `1, 1, 3` counts the final pass's three replicates, run by the previous dispatch against 258c310c and reused here (see the Reports line). |

---

## ✅ Confirmed Good

| # | Claim | Evidence | Backing |
|---|---|---|---|
| G1 | A key built from any branch name git accepts holds no `/`, so a stale-replicate delete path is one file directly under `docs/reviews/`. | `git check-ref-format` probes plus the `/`→`..` swap (`SKILL.md:1307-1312`, guard `:504-507`) | Stage 2.5 claim 74, Verified, executed; scope excludes how an agent computes the key and 255-byte name limits |
| G2 | All 44 loop names (11 kinds × 4 labels) pass the real `ownfile` with status A, and all 44 under this branch's non-loop key are refused. | `code-review-report-names.bats:138-153` 8/8 ok; `dev-cycle-read.sh:1049-1054` | Stage 2.5 claim 75, Verified, executed; scope excludes status M/D and branches ending in `-<stem>` |
| G3 | `rubric_lines` picks candidates only from the merge's changed paths, and `ownfile` runs no subprocess. | `rubric-check.sh:281-361`; `ownfile` with `PATH=/nonexistent` | Stage 2.5 claim 79, Verified, executed |

Narrowed: claim 76 (loop range) and claim 77 (`--pr`) are Mostly Accurate (C28, A27); claim 78 is refuted (A20).

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied. Final pass also ran architecture-review and tech-debt-triage (diff over 500 changed lines).

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/code-review/SKILL.md:111-122` | api-consistency F1, performance F1 | composed → X1: Step 1 names the non-loop rubric with a bare `<branch>`, so an agent can look up a raw or slugged name that differs from Output Locations' encoded key and the loop-pass silently falls back to full scope; fix: name the encoded form in Step 1 (inherits 🟢, recorded as C3) |
| 2 | `skills/code-review/SKILL.md:1298-1316` | security F1, api-consistency F2, F5, architecture A2 | distinct defects: `--pr` fork collision (C1), overclaim wording (C2) and loop detection (A2) each state their own mechanism and fix |
| 3 | `scripts/lib/rubric-check.sh:289-296` | architecture A1, performance F4, api-consistency F7, security F4 | distinct defects: A1 states the landings consequence and fix; the others restate the regex mismatch or a separate stem-grouping gap (C12) |
| 4 | `test/skills/code-review-report-names.bats:131-146` | fact-check 35, architecture A3, performance F3 | distinct defects: title overclaim (A8) vs runtime (C13) |
| 5 (final) | `skills/code-review/SKILL.md:111-118` | fact-check 42/E1, architecture F1, api-consistency F2, tech-debt TD1 | distinct defects: one restatement, each fragment states it and the fix (A22) |
| 6 (final) | `skills/code-review/SKILL.md:1299-1306`, `:757-760` | fact-check 44, api-consistency F1, F3, architecture F3, Stage 2.5 claim 77, security F1 | distinct defects: definition scope (A23), step 6 wording (C22), `--pr` route (A27) |
| 7 (final) | `docs/working/research-2026-12-15-critic-report-names.md:175-176` | fact-check 35, 36, performance F1, Stage 2.5 claim 78, tech-debt TD2 | composed → A20 (inherits 🟡): loops in flight at merge and misspelt keys both reach the same mechanism, a rubric not found under `<stem>` loses both the range and the short-circuit marker; fix: rename to the stem on the next pass, documented |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
