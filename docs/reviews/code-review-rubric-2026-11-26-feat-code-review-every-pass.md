Commit: 32e8678d
Loop-pass short-circuit: used at 32e8678d
Fact-check runs: 1, 1

# Code Review Rubric

**Scope:** `feat/code-review-every-pass`, whole branch `main...0b71c4d1` (14 files, 656 insertions, 9 deletions; 253 changed lines outside `docs/`) | **Reviewed:** 2026-11-26 | **Status: 🟡 CONDITIONAL PASS** — after pass 2's fixes, 0 red and 0 amber item(s) awaiting resolution or justification (1 red fixed; 14 amber fixed, 1 acknowledged with a note); the confirming pass has not run

**Passes.** Pass 1 (this one): `/code-review --loop-pass`, full-branch scope because the loop had no earlier rubric; one fact-check run (Opus), then security, performance, API-consistency, architecture-review and tech-debt-triage (all Opus), in parallel. No behavioural red, so no short-circuit. Stage 2.5 does not run on a loop pass: the critics' routed claims are pending execution verification.

**Pass 2** (`/code-review --loop-pass`, at `32e8678d`): scope `0b71c4d1..32e8678d`, the fixes since pass 1, taken from this file's `Commit:` stamp; one fact-check run (Opus), 68 claims: 1 Incorrect at high confidence, 6 Mostly accurate, 7 Unverifiable. The Incorrect is in the rubric format, a rule each pass follows when it writes the line, so it is tiered as a behavioural red (a contract a later pass binds to), not as a doc-only amber. First-red short-circuit, used once in this loop: the critics did not run on this pass (see Skipped Core Critics); the confirming pass runs the whole panel over the whole branch. Rows R1, A10 to A15 and C14 are this pass's. Tokens, pass 2: fact-check 180k.

**Pass 2's fixes** (one `fix(...)` commit; the seven suites below pass, 224 cases): R1 and A10 to A15 as their rows say.

**Pass 1's fixes** (one `fix(...)` commit, with a full run of the touched suites): rows A1 to A9 and C1 to C13 below carry what was done with each. One commit message on the branch cannot be edited and is recorded in the override log as Accepted-immutable (f4597df5 says the prompt line is "467 bytes at most"; it was 456). Size re-check after the fixes: 290 code lines against main.

**Departures from the skill, pass 1.** (1) Delivery: every agent read one shared diff file and one shared context file, the same bytes for all, in place of the diff inlined in each prompt; inlining would have had the orchestrating session re-emit about 19.5k tokens per agent. (2) Reports came back as the agents' final messages and are not committed: `docs/reviews/code-fact-check-report.md` and the dated critic files are names other loops running today also write, so the rows below carry each finding with its location. (3) The override log (949 lines) was scanned by a helper agent, which read lines 1 to 440 and 886 to 949 in full and lines 441 to 885 by keyword only.

**Tokens, pass 1:** fact-check 199k, critics 112k + 126k + 119k + 135k + 137k = 629k, override-log scan 160k; 988k in all.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The rubric format said a pass "whose file opens with the Carried forward table" starts a new loop and writes the `Fact-check runs:` line afresh. That table also opens a new dated file within a loop when the previous file leaves rows open ("A new date mid-loop is a continuation, not a new review", same file; `workflows/review-fix-loop.md:30`: "a new loop, or a new dated rubric file"), and the skill's Step 1 treats only `Loop closed at` or no file as a loop boundary. A loop that crossed a date with an amber open would have had to restart its count under one sentence and copy it under the one before. | Docs (a format rule passes follow) | Incorrect (high confidence) | Fact-check, pass 2, claim 52b | `skills/code-review/references/rubric.md:39-41` (as of `32e8678d`) | for-author | — | ✅ Fixed (the commit that records pass 2's fixes here): the clause is gone; a new dated file within the loop copies the line "whether or not it opens with the Carried forward table" |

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
| A1 | The new line is printed for every rubric read, and that changes what the unchanged dev-cycle skill's kind-keyed rules produce, beyond the one gap the research doc names (no wording for the kind). (a) A rubric with no red or amber table used to print one `unread` line, the case the skill answers with "so no review record is committed that the gate could use" (`skills/dev-cycle/SKILL.md:901-903`: "`unread` lines alone"); it now also prints a `fact-check-runs` line (`scripts/lib/rubric-check.sh:326`), so "alone" is no longer true. (b) The final message "names each one but `clean`" (`skills/dev-cycle/SKILL.md:859`), so every self-merge's final message gains the line. (c) "a clause for each line it printed" (`:892`) has none for it. Convergence: architecture + api-consistency. | Architecture, API consistency | Coupling; Inconsistent | architecture-review 1, api-consistency F1 | for-author | — | Acknowledged | (a) Fixed in the commit that records pass 1's fixes here: a file with no red or amber table gets no `fact-check-runs` line, so its `unread` line stands alone as before (`scripts/lib/rubric-check.sh:337`; a bats case holds it). (b) and (c) need wording in `skills/dev-cycle/SKILL.md`, which this brief may not edit: override-log row of 2026-11-26, and the ready marker asks the cycle to file the follow-up as a roadmap item. Revisit trigger: the first merge entry or final message whose `**How it was reviewed:**` line drops or garbles a `fact-check-runs` line. |
| A2 | The line's grammar has several holders that already disagree (constraint S3): `skills/code-review/references/rubric.md:36-38` says "nothing else on the line"; the parser's `$FCG` (`scripts/lib/rubric-check.sh:105`) also takes trailing blanks, tabs and a CR; the contract test's own regex (`test/skills/code-review-format-contract.bats:48`) rejects them. No test holds the parser to the reference's sentence. Convergence: architecture + api-consistency + fact-check. | Architecture | Coupling | architecture-review 2, tech-debt F2, api-consistency F7, fact-check claim 34 | for-author | — | ✅ Fixed (the commit that records pass 1's fixes here) | `rubric.md` now says blanks at the line's end are ignored, the contract test dropped its own pattern (it holds where the line sits; the parser's cases hold the grammar), and the malformed wording has one holder, `rubric_lines`. |
| A3 | The kind-word guard's comment says "an eighth kind still fails this count" (`test/scripts/build-loop-orchestrator.bats:1310`), but the count is of `[a-z]*` prefixes (`:1312`), so a later kind that shares a first word with one in place (`fact-…`, `clean-…`, `open-…`) passes at 7. Stated intent against mechanism (soundness channel); confirmed by running the named command: four kinds, two of them hyphenated, count as 2 with `[a-z]*` and 4 with `[a-z-]*` (executable-defect channel). The comment above it (`:1302`, "Every kind word the rubric check prints has a wording above") is no longer true either. | Testing | Composed from a contextual critic (tech-debt, no scale) and Minor | tech-debt F1, api-consistency F4, fact-check claim 44 | for-author | 2026-11-25 `feat/dev-cycle-owner-facing-fixes`, wording pins in this suite, Won't-Fix: not the same finding (this is the guard's own pattern) | ✅ Fixed (the commit that records pass 1's fixes here) | The guard reads kind words whole (`[a-z-]*`) and holds them to a list of seven; both comments rewritten. |
| A4 | The prompt line every loop receives says the count's line is one "which the gate prints in your merge entry or reports missing" (`scripts/build-loop.sh:2161`). The gate prints it in `--check`/`--merge` output; the dev cycle copies those lines into a review brief's merge entry (`skills/dev-cycle/SKILL.md:869`), and a self-merge brief has a record under its `merged` line, not an entry (`:858-859`). The gate also says malformed and repeated. | Docs (instruction text) | Mostly accurate; Minor | fact-check claim 24, api-consistency F6 | for-author | 2026-10-10 `feat/build-loop-u3d`, the prompt restates rules the code owns, Defer: inherited, not re-flagged | ✅ Fixed (the commit that records pass 1's fixes here) | The clause now reads "the gate prints it, or says it is missing, malformed or repeated, and the cycle quotes that where it records your merge". |
| A5 | pr-prep step 3a now reads "(`/code-review --loop-pass`) — multi-critic structural review of the diff vs main" (`workflows/pr-prep.md:181`). With the flag the first pass takes the skill's loop-pass range: the whole branch only when the loop has no earlier rubric; a loop a later dispatch continues, whose earlier rubric is open, reviews `<stamp>..HEAD` (`skills/code-review/SKILL.md:117-125`). The confirming pass still reads the whole branch. | Docs (workflow) | Mostly accurate; Minor | fact-check claim 50, api-consistency F2 | for-author | — | ✅ Fixed (the commit that records pass 1's fixes here) | Step 3a now says the skill's Step 1 sets a loop pass's range, and gives both cases. |
| A6 | The research doc's decision gives the repeated-line wording as "repeated on lines N and M, where one line is expected" (`docs/working/research-2026-11-26-code-review-every-pass.md:270`); the code prints "repeated on lines N, M (K lines, where one is expected)" (`scripts/lib/rubric-check.sh:221-223`). | Docs | Stale | fact-check claim 9 | for-author | — | ✅ Fixed (the commit that records pass 1's fixes here) | The decision lists the four forms as printed. |
| A7 | Three numbers in the research doc: "11 of the last 14" rubrics open with `Commit:` holds in name order, 10 of 14 by commit time (`:40`, `:120`); `scripts/build-loop.sh` "grows by 11" is 11 lines gained and 1 lost (`:316`); "this doc's 400" lines is 412 (`:365`). | Docs | Mostly accurate | fact-check claims 5, 17, 20 | for-author | — | ✅ Fixed (the commit that records pass 1's fixes here) | Name order and commit-time order both given; "gains 12 lines and loses 1"; 412. |
| A8 | The lib's header comment and the research doc list what may stand before the colon of an attempt at the line and leave out blanks; `$FCA`'s `\s*` takes `Fact-check runs : 1, 3` as an attempt (`scripts/lib/rubric-check.sh:33-36`, `:104`; research `:284`). | Docs (code comment) | Mostly accurate | fact-check claims 11, 26 | for-author | — | ✅ Fixed (the commit that records pass 1's fixes here) | Comment and research doc name blanks before the colon (and the non-ASCII lead, C6). |
| A9 | The comment above `loop_prompt` says "until it did, loops reviewed with one hand-briefed reviewer per pass" (`scripts/build-loop.sh:2148-2150`); the record says nine of the last ten code merges (`docs/working/research-2026-11-25-fact-check-policy-practice.md:15`), since about 2026-11-20 (`docs/decisions/log.md:113`). | Docs (code comment) | Mostly accurate | fact-check claim 22 | for-author | — | ✅ Fixed (the commit that records pass 1's fixes here) | The comment carries both qualifiers. |
| A10 | This file's row A9 cited `docs/decisions/log.md:113` for "nine of the last ten"; that row has only the date, and the count is in the 2026-11-25 research doc, line 15. | Docs | Mostly accurate | Fact-check, pass 2, claim 16 | for-author | — | ✅ Fixed (the commit that records pass 2's fixes here) | Row A9 now cites both. |
| A11 | The override-log row for C11 gave `test/scripts/build-loop-check.bats:1181`, `:1281`, `:1449-1457` as the three `rubric_parse` calls; `:1181` is `rubis`, and the calls are at `:1281`, `:1455` and `:1557`. | Docs | Mostly accurate | Fact-check, pass 2, claim 31 | for-author | — | ✅ Fixed (the commit that records pass 2's fixes here) | The row names each line for what it is. |
| A12 | The override-log row for C1 cited `skills/code-review/references/rubric.md:29-45`; after the same commit's edit the paragraph ran from line 30 to line 48. | Docs | Mostly accurate | Fact-check, pass 2, claim 33 | for-author | — | ✅ Fixed (the commit that records pass 2's fixes here) | The row names the paragraph by its first words, not by a range. |
| A13 | The prompt clause "the gate prints it, or says it is missing, malformed or repeated" (`scripts/build-loop.sh:2162`) left out that a file with no red or amber table, a superseded one and one it cannot read get no such line (`scripts/lib/rubric-check.sh:295-298`, `:337`). | Docs (instruction text) | Mostly accurate | Fact-check, pass 2, claim 46 | for-author | — | ✅ Fixed (the commit that records pass 2's fixes here) | The clause now starts "for a rubric it reads". |
| A14 | The rubric format said "a rubric without the line prints as `missing`" (`skills/code-review/references/rubric.md:44`); since pass 1's fix that holds only for a rubric with a red or amber table. | Docs (a format rule) | Mostly accurate | Fact-check, pass 2, claim 54 | for-author | — | ✅ Fixed (the commit that records pass 2's fixes here) | It now reads "a rubric the check reads (one with a red or amber table) that has no such line". |
| A15 | pr-prep step 3a's range sentence gave two cases and passed over Step 1's other full-branch fallbacks: a stamp that is missing, is no ancestor of HEAD or equals it (`workflows/pr-prep.md:181`; `skills/code-review/SKILL.md:119-121`). | Docs (workflow) | Mostly accurate | Fact-check, pass 2, claim 59 | for-author | — | ✅ Fixed (the commit that records pass 2's fixes here) | The sentence now gives the delta case exactly and "otherwise the whole branch". |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The new header line's rules live in `rubric.md` alone, while `skills/code-review/SKILL.md:755-757` owns what a pass copies ("any marker line") and removes; and the line is kept across loops where the marker lines are reset, so a branch with two loops reads `1, 3, 1, 1, 3` with nothing marking where the first ends. Neither file says what a new branch's file or a superseding file does with it (`skills/code-review/references/rubric.md:26-27`, `:38-41`). | architecture-review 3, api-consistency F3, fact-check claim 35 | Minor | for-author | — | Fixed in `rubric.md` (the line counts one loop: a pass that starts a new loop writes it afresh; a new dated file within the loop copies it); Deferred for `skills/code-review/SKILL.md` naming the line beside its marker rules, out of this brief's scope (override-log row of 2026-11-26; in the ready marker for the cycle) |
| C2 | The `runs` record carries either data or a finished sentence in one field, with no state word, and the wording is split: `missing` in the shell (`scripts/lib/rubric-check.sh:295`), the other three outcomes in perl (`:220-223`). | architecture-review 4 | Minor | for-author | — | Fixed (the commit that records pass 1's fixes here): `runs ok NUMBERS`, `runs malformed N`, `runs repeated LINES K`; `rubric_lines` owns every printed word |
| C3 | `malformed line N` puts the line number after the PATH colon (`scripts/lib/rubric-check.sh:220`), where the existing form is `unread PATH line N: WHY` (`:314`). No consumer breaks. | api-consistency F5 | Minor | for-author | — | Won't-Fix (override-log row of 2026-11-26): the part after `PATH:` is the line's value in every form, the numbers form included |
| C4 | The usage comment nests the placeholder WHAT inside WHAT (`scripts/build-loop.sh:465`, `:489`; `scripts/lib/rubric-check.sh:244`). | api-consistency F8 | Informational | for-author | — | Fixed (the commit that records pass 1's fixes here): the inner placeholder is RUNS |
| C5 | The printed line shows the loop's own count under the gate's prefix with no word that it is unchecked (`scripts/lib/rubric-check.sh:326`); only comments and `rubric.md` say so, and a merge entry quotes the line as printed. H4 holds: no verdict reads it. | security 1 | Informational | for-author | — | Fixed (the commit that records pass 1's fixes here): the count prints as `1, 1, 3 (the loop's own count, not checked)` |
| C6 | A line led by an invisible non-ASCII byte is no attempt at the line: `\xC2\xA0Fact-check runs: 1` reads `missing`, and a second copy led by a zero-width space goes unnamed as `repeated` (`scripts/lib/rubric-check.sh:104`, `:147`; run, not read). A copy-paste slip, advisory output. | security 2 | Informational | for-author | — | Fixed (the commit that records pass 1's fixes here): bytes outside ASCII may lead an attempt, so both probes now read `malformed` and `repeated`; bats holds them |
| C7 | Outside this diff: up to 200 bytes of an open row's Status cell, control bytes included, reach the `open` line (`scripts/lib/rubric-check.sh:113`, `:313`; `cut` replaces tabs only). The new line adds no such path. | security 3 | Informational | for-orchestrator-synthesis | — | Deferred (override-log row of 2026-11-26): outside this diff; in the ready marker for the cycle to file |
| C8 | `@fcr` keeps the whole text of every attempt, though only the first one's text is ever read (`scripts/lib/rubric-check.sh:147`, `:218-223`). Measured cost: nil on real rubrics. | performance 1 | Informational | for-author | — | Fixed (the commit that records pass 1's fixes here): only line numbers and the first attempt's text are kept |
| C9 | A near-miss case whose only content is a trailing space (`test/scripts/build-loop-check.bats:1518`) becomes a copy of the line above it if an editor strips trailing blanks, and the test still passes. | tech-debt F4 | (no scale) | for-author | — | Fixed (the commit that records pass 1's fixes here): the case is written out, not a heredoc line |
| C10 | The four outcomes are restated in two lib comments, the `build-loop.sh` usage comment and `rubric.md` (`scripts/lib/rubric-check.sh:28-41`, `:247-256`; `scripts/build-loop.sh:488-494`). | tech-debt F5 | (no scale) | for-author | — | Fixed (the commit that records pass 1's fixes here): the usage comment points at the lib for the forms |
| C11 | `fcris` copies `rubis`'s verdict assertion, and `source …; rubric_parse` now appears three times in the suite (`test/scripts/build-loop-check.bats:1181`, `:1281`, `:1448-1456`). | tech-debt F6 | (no scale) | for-author | 2026-10-14 `feat/q102-parallel-gates` and `fix/q145-ancestor-vanish`, this suite's size and run time: measured here at +1.6 s of 33.6 s | Won't-Fix (override-log row of 2026-11-26): revisit when the suite is next split |
| C12 | `scripts/build-loop.sh` grows from 2865 to 2875 lines; S8's no-growth rule names two other files and the brief directs the change. | tech-debt F7 | (no scale) | for-orchestrator-synthesis | — | Deferred (override-log row of 2026-11-26) |
| C13 | The whole 456-byte prompt sentence is pinned by equality (`test/scripts/build-loop-dispatch.bats:77`), where the sibling cases pin chosen fragments (`:86-99`). | tech-debt F3 | (no scale) | for-author | 2026-11-25 `feat/dev-cycle-owner-facing-fixes`, wording pins, Won't-Fix: departs, since this pin is new here and A4 rewords the sentence anyway | Fixed (the commit that records pass 1's fixes here): four fragments and the line's position are pinned |
| C14 | Commit 2857de7b's note says "the touched suites pass (224 cases)"; the six suites the branch changes hold 206. The 224 is the count over seven suites: those six and `test/scripts/build-loop-merge.bats`, which the branch does not change but whose `mrg` helper calls the changed `unrubric` (`bats --count` over the seven prints 224). | Fact-check, pass 2, claim 63b | Unverifiable (by the fact-check; the count is reproduced here) | for-orchestrator-synthesis | — | Acknowledged: a commit message cannot be edited; this row is the correction |

The **Status** column is the cheapest calibration instrument in this document. Mark each row `🟢 Open`, `Fixed`, `Won't-Fix`, or
`Deferred` as it is resolved; a `Won't-Fix` here should also become an override-log row.

---

## ↩️ Considered Overrides

Rows lifted from `docs/reviews/override-log.md` that matched the current diff per the
Step 3.5 scan. Each row records how the current run treated the prior call. The scan found no row by location; these matched by category or substance.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/build-loop-u3d` / 2026-10-10 | The prompt restates rules the code owns, and a body rule no code enforces | 🟢 Consider → Defer | Revisit at the marker rule's unit | Inherited: the new prompt line is prose by the brief's design; A4 is about its accuracy, not its being prose. |
| `feat/dev-cycle-owner-facing-fixes` / 2026-11-25 | About 40 more test pins on exact wording, `test/scripts/build-loop-orchestrator.bats` | 🟢 Consider → Won't-Fix | "The repo's accepted way to guard prose an agent follows" | Inherited for the pr-prep and grammar pins; departs for C13 (a whole-sentence pin where fragments are the suite's habit). |
| `feat/q102-parallel-gates` / 2026-10-14 | `build-loop-check.bats` (fast-tagged) bounded the fast run | 🟡 Must Address → Measured, reverted; deferred | Retagging was tried and reverted | Inherited: performance measured the four new cases at 1.6 s of the suite's 33.6 s. |
| `fix/q145-ancestor-vanish` / 2026-10-14 | A test adds about 7 s to `build-loop-check.bats` | 🟢 Consider → Won't-Fix | Revisit when the fast run's bound bites | Inherited, same measurement. |
| `review/q087` / 2026-09-28 | The replication test pins the new phrase, not the absence of stale wording | 🟢 Consider → Won't-Fix | "Absence-greps over prose are brittle" | Not applicable: the new pin in that suite is a positive one. |
| `fix/q160-iteration-cap` / 2026-10-15 | The size re-check is done by hand | 🟢 Consider → Won't-Fix | Enforcing it is its own unit | Not applicable to a finding here. |
| `feat/build-loop-u2c1` / 2026-10-10 | A loop's advisory `--check` carries a checkout refusal | 🟢 Consider → Defer | `--help` says so | Not applicable. |
| `feat/build-loop-u1d` / 2026-10-06 | `bl_setup` does not clear an inherited `GIT_DIR` | 🟢 Consider → Defer | Revisit at the next edit of `test/lib/build-loop-fixtures.bash` | This branch edits that file (`unrubric`), which is the row's revisit trigger; no critic raised it. Named in the marker body for the cycle. |

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.
Every row carries `Evidence` and has passed the Confirmed-Good cross-check.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A malformed line's text never reaches the gate's output; only its line number does | ✅ Confirmed | `rubric_parse` prints only `runs malformed N` (the line number) and `rubric_lines`' `malformed` arm builds a fixed string around it (`scripts/lib/rubric-check.sh:222`, `:324` as of pass 2; `:220` at pass 1); executed: the bats case "named malformed with its line number" passes, and security's probes with ESC, NUL, tab and CR printed only the fixed text | fact-check claim 28 (executed) | for-orchestrator-synthesis |
| Every new case fails before the implementation and passes after it | ✅ Confirmed | executed: the nine new or changed cases are all `not ok` on a snapshot of `0e1500ae` and `ok` at `0b71c4d1` | fact-check claim 52 (executed) | for-orchestrator-synthesis |
| The older rubric cases are unchanged by the helper's split | ✅ Confirmed | executed: `bats -f "^rubric" test/scripts/build-loop-check.bats`, 17 of 17 ok | fact-check claims 13, 37 (executed) | for-orchestrator-synthesis |

Pending execution verification (routed by critics, not verified on a loop pass): that the line's WHAT carries only digits, separators and parser line numbers from the rubric; that the prompt line holds no `$`, backtick or backslash; that the `runs` record assigns `fcr` and nothing else (all security); that the cases added to four other suites cost little (performance).

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

Pass 1: all core critics ran; no skips applied. Pass 2:

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | loop-pass short-circuit (behavioral red confirmed) | R1, fact-check claim 52b; the diff touches no enforcement file (`hooks/live-verify-gate.sh`'s patterns name `devcontainer-config/` paths), so security is not forced |
| performance-reviewer | loop-pass short-circuit (behavioral red confirmed) | R1 |
| api-consistency-reviewer | loop-pass short-circuit (behavioral red confirmed) | R1 |
| architecture-review, tech-debt-triage (selected on the delta) | loop-pass short-circuit (behavioral red confirmed) | R1 |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/lib/rubric-check.sh:326`, `test/scripts/build-loop-orchestrator.bats:1308-1312` | A1 (architecture, api), A3 (tech-debt, api, fact-check) | distinct defects: A1 states the consumer effect in full, A3 the guard's pattern |
| 2 | `scripts/lib/rubric-check.sh:105,220`, `rubric.md:36-38` | A2 (architecture, tech-debt, api, fact-check) | distinct defects: one finding, stated whole by each source |
| 3 | `scripts/build-loop.sh:2161` | A4 (fact-check, api), C5 (security), C13 (tech-debt) | distinct defects: wrong consumer named, count unqualified, pin too wide |
| 4 | `workflows/pr-prep.md:181` | A5 (fact-check, api) | distinct defects: one finding from two sources |
| 5 | `scripts/lib/rubric-check.sh:104,147` | A8 (fact-check), C6 (security), C8 (performance) | distinct defects: comment, matcher's byte class, memory |
| 6 | `rubric.md:26-41`, `SKILL.md:755-757` | C1 (architecture, api, fact-check) | distinct defects: one finding from three sources |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
