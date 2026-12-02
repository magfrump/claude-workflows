Commit: 538eb49f
Loop-pass short-circuit: used at 983413a8

# Code Review Rubric

**Scope:** feat/dev-cycle-one-decision-entries; pass 1: 129b8036...5be5d979 (full branch); pass 2: 5be5d979..c17bcbb8 pass 3: c17bcbb8..1f0a4929 pass 4: 1f0a4929..ccf305cb pass 5: ccf305cb..292e1adb pass 6: c6c5f843..983413a8 (dispatch 4, after merging main) pass 7: c6c5f843..a5b40578 and pass 8 (final): main...538eb49f, full branch, each on the branch's three paths (`skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, the research doc; the merge of main in c17bcbb8 touches none of them) | **Reviewed:** 2026-12-01 | **Status: 🟡 MUST ADDRESS** — the final pass (8 of 8) found no red; its ambers A24-A27 are fixed in e7e31b6e, unreviewed, and the loop is at its bound: decision `escalate`, the merge entry being the human review (below). Single-sample review; absence of findings is not an attestation.

Fact-check runs: 1, 1, 1, 1, 1, 1, 1, 3

- **Pass 1 of the loop** (`/code-review --loop-pass`, full branch: no earlier rubric for this branch). Delivery mode: self-read (the skill is 105 KB, over the shared-block budget; each agent ran `git diff 129b8036...HEAD`). Stage 1: one code-fact-check agent (k=1, opus), 22 claims: 17 Verified, 4 Mostly accurate, 1 Incorrect (a line count in the research doc; doc only, so no short-circuit), 0 Unverifiable. Stage 2, in parallel (opus): security (3 Low, 2 Informational), API consistency (4 Inconsistent, 5 Minor, 2 Informational). Performance skipped (below). Stage 2.5 skipped (loop pass). Tokens: fact-check 176k, security 122k, API consistency 112k, about 410k in agents.
- Reports: `docs/reviews/code-fact-check-report-one-decision-pass1.md`, `docs/reviews/security-review-2026-12-01-one-decision-pass1.md`, `docs/reviews/api-consistency-review-2026-12-01-one-decision-pass1.md`.
- **Pass 2** (`/code-review --loop-pass`, delta since the stamp 5be5d979, partial scope labelled for every agent). Delivery mode: self-read. Stage 1: one code-fact-check agent (k=1, opus), 15 claims: 13 Verified, 2 Mostly accurate, 0 Incorrect; one escalation (the pick entry's reader), routed to both critics. Stage 2, in parallel (opus): security (1 Low, 1 Informational; pass-1 findings 1, 3, 5 closed, 2 mostly, 4 partly), API consistency (1 Inconsistent, 5 Minor, 2 Informational). Performance skipped (copy-only, as pass 1). Stage 2.5 skipped (loop pass; two security endorsement claims pending). Tokens: fact-check 127k, security 108k, API consistency 114k, about 350k in agents.
- Pass 2 reports: `docs/reviews/code-fact-check-report-one-decision-pass2.md`, `docs/reviews/security-review-2026-12-01-one-decision-pass2.md`, `docs/reviews/api-consistency-review-2026-12-01-one-decision-pass2.md`.
- **Pass 3** (`/code-review --loop-pass`, delta since the stamp c17bcbb8, the branch's three paths, partial scope labelled). Delivery mode: self-read. Stage 1: one code-fact-check agent (k=1, opus), 15 claims: 13 Verified, 2 Mostly accurate, 0 Incorrect; two escalations (step 6 closes an answered pick item first; `--check-answer` does not print what the outcome needs), routed to both critics. Stage 2, in parallel (opus): security (2 Low), API consistency (2 Inconsistent, 2 Minor, 1 Informational). Performance skipped (copy-only). Stage 2.5 skipped (loop pass). Tokens: fact-check 120k, security 97k, API consistency 98k, about 315k in agents.
- Pass 3 reports: `docs/reviews/code-fact-check-report-one-decision-pass3.md`, `docs/reviews/security-review-2026-12-01-one-decision-pass3.md`, `docs/reviews/api-consistency-review-2026-12-01-one-decision-pass3.md`.
- **Pass 4** (`/code-review --loop-pass`, delta since the stamp 1f0a4929, three paths, partial scope labelled; critics read the skill at ccf305cb by `git show`). Delivery mode: self-read. Stage 1: k=1 (opus), 12 claims: 10 Verified, 2 Mostly accurate, 0 Incorrect; three escalations, routed to both critics. Stage 2 (opus, parallel): security (3 Low, 1 Informational; pass-3 1 and 2 closed), API consistency (3 Inconsistent, 2 Minor, 2 Informational). Performance skipped (copy-only). Tokens: fact-check 127k, security 92k, API consistency 89k, about 310k.
- Pass 4 reports: `docs/reviews/code-fact-check-report-one-decision-pass4.md`, `docs/reviews/security-review-2026-12-01-one-decision-pass4.md`, `docs/reviews/api-consistency-review-2026-12-01-one-decision-pass4.md`.
- **Pass 5** (`/code-review --loop-pass`, delta since the stamp ccf305cb, three paths; agents read files at 292e1adb). Delivery mode: self-read. Stage 1: k=1 (opus), 14 claims: 12 Verified, 2 Mostly accurate, 0 Incorrect; escalations routed to both critics. Stage 2 (opus, parallel): security (2 Low, 2 Informational; pass-4 1-3 closed), API consistency (3 Inconsistent, 2 Minor). Performance skipped (copy-only). Tokens: fact-check 116k, security 95k, API consistency 96k, about 307k.
- Pass 5 reports: `docs/reviews/code-fact-check-report-one-decision-pass5.md`, `docs/reviews/security-review-2026-12-01-one-decision-pass5.md`, `docs/reviews/api-consistency-review-2026-12-01-one-decision-pass5.md`.
- **Pass 6, Iteration 6 of 8** (`/code-review --loop-pass --range c6c5f843..HEAD`: dispatch 4's rework of step 7 per Q-391, the owner's answer to the escalation, which granted a re-review; the bound of 8 is this loop's reading of that grant). Delivery mode: the diff by path (31 KB). Stage 1: k=1 (opus), 15 claims: 12 Verified, 1 Mostly accurate, 2 Incorrect. Claim 12b is behavioural (the skill tells the cycle to act on an answer "starting `[4]`" that `--check-answer` cannot show it), so the pass short-circuited before the critics (first use in this loop). Tokens: fact-check 151k.
- Pass 6 report: `docs/reviews/code-fact-check-report-one-decision-pass6.md`.
- **Pass 7, Iteration 7 of 8** (`/code-review --loop-pass --range c6c5f843..HEAD`: all of dispatch 4, since pass 6's critics never ran). Delivery mode: the diff by path. Stage 1: k=1 (opus), 16 claims: 14 Verified, 1 Mostly accurate, 1 Stale, 0 Incorrect. Stage 2 (opus, parallel): security (1 Medium low-confidence, 2 Low, 1 Informational; no HALT), API consistency (2 Inconsistent High, 1 Inconsistent Medium, 1 Minor, 1 Informational). Performance skipped (copy-only). Stage 2.5 skipped (loop pass). Tokens: fact-check 151k, security 108k, API consistency 96k, about 355k.
- Pass 7 reports: `docs/reviews/code-fact-check-report-one-decision-pass7.md`, `docs/reviews/security-review-2026-12-01-one-decision-pass7.md`, `docs/reviews/api-consistency-review-2026-12-01-one-decision-pass7.md`.
- **Pass 8, Iteration 8 of 8, final** (`/code-review`, no `--loop-pass`, full branch `git diff main...538eb49f -- skills test docs/working`). Delivery mode: the diff by path (46 KB). Stage 1: k=3 (opus), merged most-severe-wins: 0 Incorrect, 4 Stale, 4 Mostly accurate, all in the research doc; the skill text and pins Verified by all three; one escalation (r2: the loop is never told what [4] means), routed to API consistency. Stage 2 (opus, parallel): security (2 Low, 1 Informational; no HALT), API consistency (1 Inconsistent, 1 Minor, 1 Informational). Performance skipped (copy-only). Stage 2.5: one routed security endorsement (a [4] cannot reach `--approved`), already Verified by all three replicates' executed option-rule probes, so no extra dispatch. Tokens: fact-check 175k + 209k + 197k, security 115k, API consistency 103k, about 800k.
- Pass 8 reports: `docs/reviews/code-fact-check-report-one-decision-final.md` (merged; replicates `-final-r1.md`, `-r2.md`, `-r3.md`), `docs/reviews/security-review-2026-12-01-one-decision-final.md`, `docs/reviews/api-consistency-review-2026-12-01-one-decision-final.md`.

"Skill" is `skills/dev-cycle/SKILL.md`, "doc" the research doc `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md`, "suite" `test/scripts/build-loop-orchestrator.bats`; line numbers are at 5be5d979.

---

## Cap decision: escalate

Decision: `escalate` (workflows/review-fix-loop.md, "Iteration 4: cap-exceeded decision gate").

## Iterations (8 completed)

The cap is 3. Pass 1 ran in dispatch 2 and passes 2-5 in dispatch 3, without the "Iteration N of 3" header, so passes 4 and 5 ran past the cap without the gate's written decision. That is this loop's slip, recorded here. The first escalation went to the owner as Q-391; its answer ([2], amended) granted the rework and a re-review, which dispatch 4 ran as passes 6-8 under the headers "Iteration N of 8". Pass 8, the final pass, was not clean; its fixes (e7e31b6e) are unreviewed and the bound is reached, so this is escalated again: decision `escalate`.

## Remaining Must Fix

None open. Pass 6's red (R1) is fixed and was re-reviewed by passes 7 and 8.

## Remaining Must Address

None open as rows. A24-A27 (pass 8) are fixed in e7e31b6e; no pass has reviewed that fix.

## Convergence diagnosis (one sentence)

Dispatch 4: dropping the pick entry per Q-391 left one mechanism, the [4] answer's route back to the loop, which drew one red (pass 6) and shrinking ambers (passes 7, 8) because the gate reads only options 1-3. Before Q-391: The rule, the one-screen order and the riders settled by pass 2, while the reader for a loop's tentative-pick entry (step 7, criterion 6) drew a new gap on every pass from 2 to 5 (step 6 first, then options past [3], step 3, step 8, the retitle): prose that routes one answer through four steps keeps leaking.

## Recommended action (ship-with-issues / split-PR / pause for redesign)

Ship-with-issues to the owner's merge review: no red is open, the last fixes are small and named in the merge entry; a later gate unit (`--check-answer` reading [4]) would remove the [4] route's residuals. Earlier (dispatch 3): pause for redesign, answered by Q-391.

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| R1 | Step 7 re-dispatches on "an answer starting `[4]`", but step 7 reads answers only through `--check-answer`, which prints `unrecognized Q-NNN` for a [4] as for prose, so a [4] is never acted on; the Applied paragraph also records `unrecognized` as `noted` (skill, step 7's merge-entry outcome and Applied paragraph) | Contract | Incorrect (behavioural) | Pass 6: fact-check claims 12b and 12a | for-author | — | ✅ Fixed in 9e9dba9f | The cycle reads the answer line itself at main's commit (D8 holds); a [4] answer's item is `redispatch` |
| R2 | Research doc calls gate code "an enforcement file needing a live-verify trailer"; the enforcement set is `devcontainer-config/` (doc, option 2 of "What [4] does") | Docs | Incorrect (doc only, 🟡 under tier policy T) | Pass 6: fact-check claim 3 | for-author | — | ✅ Fixed in 9e9dba9f | Now names GATE_CODE and the `merge-gate-` entry |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A24 | Step 10's "Answered for you" line names a merge entry only when its answer carries a note; a [4] carries none, so the re-dispatched loop gets no pointer to the [4] row and nothing says how to read it (skill step 10, with step 7) | Contract | Inconsistent Medium; Low | Pass 8: API 1; security 1; fact-check escalation (r2) | for-author | — | ✅ Fixed in e7e31b6e (unreviewed) | The line names an entry that offered [4] and says its first `Q-NNN:` line or PATH:LINE decides; no line keeps the pick |
| A25 | An answers file's PATH:LINE lives only in step 7's output and is lost if the send-back slips an iteration (skill steps 7, 10) | Contract | Minor | Pass 8: API 2 | for-author | — | ✅ Fixed in e7e31b6e (unreviewed) | A printed PATH:LINE goes on the `7.` line |
| A26 | An owner answer on record that settles a pick against the loop is only quoted, and the tip still merges (skill step 7, ready body) | Contract/Security | Low | Pass 8: security 2 | for-author | — | ✅ Fixed in e7e31b6e (unreviewed) | One against the pick re-dispatches as `done` before any merge or merge entry |
| A27 | Research doc: stale line references, tallies (233, five passes), Riders sentence, Q-386 and Q-376 counts, Q-388's file | Docs | Stale / Mostly accurate | Pass 8: merged fact-check claims 1-8 | for-author | — | ✅ Fixed in e7e31b6e | Refreshed |
| A20 | Pass 6's hand read of "the answer line" for a [4] names no line, misses bare `4` and `**[4]**`, is not pinned to the commit `--check-answer` read, and contradicts the Rules' "read only through `--check-answer`" (skill, step 7 merge outcome) | Contract/Security | Inconsistent High; Medium (low confidence) | Pass 7: API F3, F4; security 1, 4; fact-check escalation | for-author | — | ✅ Fixed in 79fe11ed | Hand read removed: on an entry offering [4], any `unrecognized` answer re-dispatches and the loop reads the answer from main |
| A21 | A [4] given in session is announced "merge approved in session: merges next iteration", and step 9's "merge" label is ambiguous between [1] and [4] (skill steps 7, 9, final message) | Contract | Inconsistent High; Medium; Low | Pass 7: fact-check claim 13; API F1, F2; security 3 | for-author | — | ✅ Fixed in 79fe11ed | "merge" alone is [1]; a batch never answers a [4]; the mark depends on the option; "acts on it next" |
| A22 | A [4] given in an answers file never reaches the re-dispatched loop: step 10's line names only the questions files (skill step 10) | Contract | Low | Pass 7: security 2 | for-author | — | ✅ Fixed in 79fe11ed | Step 10's line adds an answers file's PATH:LINE |
| A23 | Research doc line count stale after 9e9dba9f | Docs | Stale | Pass 7: fact-check claim 5 | for-author | — | ✅ Fixed in 79fe11ed | 1282, net +32 after the pass-7 fix |
| A1 | The new tentative-pick `you: judgment` entry has no reader: step 7 reads answers only for `Asked:` items and merge headings, so an owner's different pick is never applied (skill `:901-910`, `:949-958`) | Contract | Inconsistent | Pass 1: API consistency F1; security 4; fact-check escalation | for-author | — | ✅ Fixed in dcb0cf3b | A Now item `- **Agent: apply Q-NNN, STEM's pick**` names the entry; step 6 acts on it once answered. Not `Asked:`, which would stop the tip's merge |
| A2 | The final message promises "one line from you overrules any of them" for defaults that have no ID, so no reader takes an overrule (skill `:1255-1256`) | Contract | Inconsistent | Pass 1: API consistency F2 | for-author | — | ✅ Fixed in dcb0cf3b | Now "one line from you, in session, overrules any of them": a session instruction the cycle acts on, as for any roadmap change |
| A3 | `Default DATE: WHAT` has no stated place relative to `Signal:`; a WHAT holding "parked" before it reads as parked, and a friction Idea "left as it is" is moved again next iteration (skill `:119-122`) | Contract | Inconsistent | Pass 1: API consistency F3 | for-author | — | ✅ Fixed in dcb0cf3b | Written after the signal, never saying parked or dropped; a friction Idea's case points to step 6 |
| A4 | Step 6's own test for an owner call ("reorder their stated priorities, or a choice only they can make") is narrower than the Rules' test (skill `:787-790`) | Contract | Inconsistent | Pass 1: API consistency F4 | for-author | — | ✅ Fixed in dcb0cf3b | Step 6 now points at the Rules' test |
| A5 | "Step 6 and step 7's pick text shrank or held even": step 7's grew by two lines (doc `:61-62`) | Docs | Incorrect | Pass 1: fact-check claim 15 | for-author | — | ✅ Fixed in dcb0cf3b | Size paragraph rewritten with the new totals (+29) |
| A6 | `questions.sh index` also takes its summary from the first prose line and does not track fences (doc `:27`) | Docs | Mostly accurate | Pass 1: fact-check claim 9 | for-author | — | ✅ Fixed in dcb0cf3b | Reworded |
| A7 | `--marker` writes an empty line as a bare `>` (doc `:29`) | Docs | Mostly accurate | Pass 1: fact-check claim 11 | for-author | — | ✅ Fixed in dcb0cf3b | Reworded |
| A8 | The blocked/stopped order keeps the loop-quoted `> Reason:` line above the table, against the Rules' "quoted verbatim goes last", with no exception in the skill (skill `:944-950`, `:128-131`) | Contract | Mostly accurate / Minor | Pass 1: fact-check claim 20; API consistency F5 | for-author | — | ✅ Fixed in dcb0cf3b | The Rules name the one-line reason as the exception |
| A9 | The new case's comments claim the phrases are checked in the Rules and that steps point at the rule; it matched the whole file and pinned only step 7's pointer (suite `:491`, `:499`) | Tests | Mostly accurate | Pass 1: fact-check claim 22 | for-author | — | ✅ Fixed in dcb0cf3b | Rules phrases now matched against the bullet alone; steps 3, 4b and 6 pointers pinned |
| A10 | The tentative-pick entry's answer still had no working reader: step 7's `--check-answer` call left its ID out, so an answers-file reply was never read, and step 6 has no outcome for a pick the owner changes (skill `:908-914`, `:764-775`, `:960-962`; `scripts/dev-cycle.sh:506-512`) | Contract | Inconsistent | Pass 2: API consistency N1; fact-check claim 13 (Mostly accurate) and its escalation; security 2 | for-author | — | ✅ Fixed in e8e1f655 | The call takes each `apply Q-NNN` item's ID; a new outcome: the loop's pick → Done, another option → agent work citing the answer's PATH:LINE (so the digest no longer counts it held), for step 3 or 8 |
| A11 | `questions.sh index` takes a `Q-NNN:` answer line under Needs as the summary, so the summary is "the question" only on unanswered entries (doc `:27`) | Docs | Mostly accurate | Pass 2: fact-check claim 1 | for-author | — | ✅ Fixed in e8e1f655 | Reworded |
| A12 | The pick outcome needed facts `--check-answer` does not print: which number the loop's pick had, and a line for an answer in the entry; `unrecognized` had no outcome (skill `:913-914`, `:962`, `:983-985`) | Contract | Inconsistent | Pass 3: API consistency F1; fact-check claim 10b (Mostly accurate) and escalation; security 2 | for-author | — | ✅ Fixed in bd471767 | The pick is listed first as [1]; `keep` → Done, `drop`/`done` → agent work filed that day citing the printed PATH:LINE or the answered ID, `unrecognized` → record and final message |
| A13 | An answer in the entry frees the `apply Q-NNN` item in the digest, so step 6 could move it to Done or park it before step 7 reads the option (skill `:776-779`, `:983-985`) | Contract | Inconsistent | Pass 3: API consistency F2; fact-check claim 3 (Mostly accurate) and escalation; security 1 | for-author | — | ✅ Fixed in bd471767 | Step 6 leaves `apply Q-NNN` items to step 7; pinned |
| A14 | Pick items had no once-only handling: a rewritten item kept no defined title, an `unrecognized` item stayed open to step 3's stale rule, which could file a second entry (skill `:623-627`, `:965`, `:984-987`) | Contract | Inconsistent | Pass 4: API consistency F1; security 1, 2; fact-check escalations 1, 3 | for-author | — | ✅ Fixed in d86ddbcb | Steps 3, 6, 7 recognise the exact `apply Q-NNN, STEM's pick` title; a rewrite drops `STEM's pick`; step 3 skips the item; `unrecognized` is named in each final message until answered by number |
| A15 | The pick entry renumbered the loop's options silently, and options past [3] (or `drop`/`done` read as actions) had no outcome (skill `:914-915`, `:966-968`) | Contract | Inconsistent | Pass 4: API consistency F2, F3; security 3; fact-check claim 8b (Mostly accurate) | for-author | — | ✅ Fixed in d86ddbcb | At most three options, the loop's number beside each; `drop`/`done` named as options [2]/[3], not actions |
| A16 | The size paragraph's 60/24 are the file's counts, not the bullet's (doc `:67`) | Docs | Mostly accurate | Pass 4: fact-check claim 3; API consistency F7 | for-author | — | ✅ Fixed in d86ddbcb | Labelled "the file:" |
| A17 | Step 8 had no pick-item exception, so it could brief an item whose prose answer step 7 could not read (skill `:1013-1014`) | Contract | Inconsistent | Pass 5: API consistency F1; security 1; fact-check claim 10 (Mostly accurate) | for-author | — | ✅ Fixed in d07ed883 | Step 8 leaves the item to step 7; pinned |
| A18 | Options past [3] were not stated and an `unrecognized` answer had no exit (skill `:914-918`, `:984-987`) | Contract | Inconsistent | Pass 5: API consistency F2; security 2; fact-check claim 13 (Mostly accurate) | for-author | — | ✅ Fixed in d07ed883 | Others named below the table, not offered; `unrecognized` (prose) takes the merge entry's different-pick rule, the item to Done |
| A19 | After an answers-file drop or done the entry stays open, and the retitle's title was unspecified, so the new item could stay held (skill `:985-986`) | Contract | Inconsistent | Pass 5: API consistency F3; security 3; fact-check residue | for-author | — | ✅ Fixed in d07ed883 | Retitled `- **Agent: STEM, option OPTION**`, no ID when `from PATH:LINE` was printed |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C60 | On an entry offering [4], a committed "merge" re-dispatches the loop while "merge" given in session merges (skill steps 7, 9) | Pass 8: API 3 (Informational) | Informational | for-author | — | Won't-Fix: the research doc's stated residual; nothing merges without a [1] |
| C61 | "A questions file's answer line" also matches the cycle's own fixed `met —` close (skill Rules, step 0.1) | Pass 8: security 3 (Informational) | Informational | for-author | — | Won't-Fix: that line's text is fixed and speaks only to image freshness |
| C1 | The count rule keyed on `/opt/claude-workflows` names would count, not list, `global-instructions/CLAUDE.md`, which the installer ships as every session's instructions (skill `:303-305`; `devcontainer-config/install.sh:146`) | Pass 1: security 1 | Low | for-author | — | ✅ Fixed in dcb0cf3b: keyed on what the installer reads (`devcontainer-config/` and `CLAUDE_HOME_SRC`), pinned |
| C2 | Owner words "on record" that settle an item have no named source, and an applied pick on the self-merge path never reached the final message (skill `:120-126`, `:902-910`, `:1256`) | Pass 1: security 2 | Low | for-author | — | ✅ Fixed in dcb0cf3b: default branch's questions files, answers files or `docs/decisions/`, never a loop's branch or marker, quoted with PATH:LINE; the final message names applied answers |
| C3 | Loop options restated above the quote, and quoted owner words, had no `<!--` or column-0 rule; a slip fails closed at `--cycle-diff` (probe run) (skill `:946-951`) | Pass 1: security 3 | Low | for-author | — | ✅ Fixed in dcb0cf3b: loop text and quoted owner words sit in table cells or on `> ` lines, a `<!--` replaced as in the reason line |
| C4 | An Idea's own "closed" text keeps it out of Now with no checkable reason (skill `:790-792`) | Pass 1: security 5 | Informational | for-author | — | ✅ Fixed in dcb0cf3b: the `6.` line names the commit or entry that closed it |
| C5 | The merge entry body does not place the How-it-was-reviewed line and path notes (skill `:887-891`) | Pass 1: API consistency F6 | Minor | for-author | — | ✅ Fixed in dcb0cf3b: every line above the table but the TIP and `--check`'s lines |
| C6 | `review by choice:` looks like a key line but nothing reads it, and it sits outside the `brief` fingerprint (skill `:1044-1045`) | Pass 1: API consistency F7 | Minor | for-author | — | Declined: the brief asks for a sentence holding those words; placed outside the fingerprinted block so no migration line in gate code is needed (doc, design notes) |
| C7 | The diff named the new bullet three ways ("one decision per entry: the Rules", "the Rules' one-screen order", the quoted name) (skill `:619-620`, `:887`) | Pass 1: API consistency F8 | Minor | for-author | — | ✅ Fixed in dcb0cf3b: the quoted name throughout |
| C8 | The Rules said a loop's pick goes on a roadmap line; step 7 writes it on the `7.` line (skill `:121-122`, `:908`) | Pass 1: API consistency F10 | Minor | for-author | — | ✅ Fixed in dcb0cf3b: the Rules now say "a loop's pick: step 7", which says where |
| C9 | The bullet's name differs from the global rule's ("One judgment per entry") | Pass 1: API consistency F9 | Informational | for-author | — | Declined: the bullet names the global rule it applies |
| C10 | The re-ranking entry (unchanged text) does not point at the new rule | Pass 1: API consistency F11 | Informational | for-author | — | Declined: a re-ranking is one decision |
| C11 | Owner words' source allowlist is by file; the questions files also hold quoted loop text and agent Interim lines, and decision records are often agent-written (skill `:125-135`) | Pass 2: security 1 | Low | for-author | — | ✅ Fixed in e8e1f655: a questions file's answer line, an answers file, or a decision record naming the owner's call |
| C12 | The pick's Now item lacked the agent-work `(filed DATE, step N).` suffix step 3 reads (skill `:910-911`) | Pass 2: API consistency N2 | Minor | for-author | — | ✅ Fixed in e8e1f655 |
| C13 | "After the signal" had no anchor on Now or Next lines, and the loop's-pick pointer sat in the roadmap-line clause (skill `:120-123`) | Pass 2: API consistency N3 | Minor | for-author | — | ✅ Fixed in e8e1f655: "(Now, Next: the motive)"; the pick "goes on the `7.` line" |
| C14 | "A friction Idea: step 6" pointed at a step silent on defaults (skill `:123`) | Pass 2: API consistency N4 | Minor | for-author | — | ✅ Fixed in e8e1f655: "a friction Idea takes none (step 6)" |
| C15 | Step 7's copy of the apply-an-answer rule lacked the source limit and PATH:LINE (skill `:908-910`) | Pass 2: API consistency N5 | Minor | for-author | — | ✅ Fixed in e8e1f655 |
| C16 | The merge parenthetical put the grammar's closing lines above the table (skill `:891-892`) | Pass 2: API consistency N6 | Minor | for-author | — | ✅ Fixed in e8e1f655 |
| C17 | The unit replaced for `<!--` in a cell or quote was unclear (skill `:134-135`) | Pass 2: API consistency N7 | Informational | for-author | — | ✅ Fixed in e8e1f655: the cell or line, a quote keeping its PATH:LINE |
| C18 | Defaults can be overruled only in session | Pass 2: API consistency N8 | Informational | for-author | — | Declined: a default has no ID, and an asynchronous route would be a new channel |
| C19 | Step 3's stale rule did not exempt an item an open entry holds; the rewritten item's filed date was unstated (skill `:623-627`, `:985`) | Pass 3: API consistency F3; fact-check claim 3 | Minor | for-author | — | ✅ Fixed in bd471767: "and named by no open entry"; "filed that day, step 7" |
| C20 | No place for a Done default (skill `:120-122`) | Pass 3: API consistency F4 | Minor | for-author | — | ✅ Fixed in bd471767: "Done: what finished it" |
| C21 | Marker body's place relative to the TIP and `--check` lines unstated (skill `:893-894`) | Pass 3: API consistency F5; fact-check claim 11 | Informational | for-author | — | ✅ Fixed in bd471767 |
| C22 | Step 3's predicate dropped "or watch" (skill `:623`) | Pass 4: API consistency F4; security 4 | Minor | for-author | — | ✅ Fixed in d86ddbcb: "no open entry or watch"; the "in passing" narrowing declined, since an item naming an open entry in its history is left for step 6, which already reads the digest's list |
| C23 | "Filed that day" had no antecedent (skill `:985`) | Pass 4: API consistency F5 | Minor | for-author | — | ✅ Fixed in d86ddbcb |
| C24 | A Done default could have no anchor (skill `:122`) | Pass 4: API consistency F6; fact-check claim 4 | Informational | for-author | — | ✅ Fixed in d86ddbcb: "Done: at the line's end" |
| C25 | Whether the `Applied:` rule covers pick entries was unclear (skill `:999-1002`) | Pass 5: API consistency F4 | Minor | for-author | — | ✅ Fixed in d07ed883: "its own record: no `Applied:` item" |
| C26 | The research doc kept the old Done placement (doc `:56`) | Pass 5: API consistency F5 | Minor | for-author | — | ✅ Fixed in d07ed883 |
| C27 | Step 3 counts an open ID named only in passing (skill `:623`) | Pass 4 security 4, pass 5 security 4 | Informational | for-author | — | Declined: step 3 sends every other Now item to step 6, which applies the "in passing" rule (API pass 5 agreed nothing is lost) |

---

## ↩️ Considered Overrides

Step 3.5 scan of `docs/reviews/override-log.md`: rows 940-947 (`feat/dev-cycle-owner-facing-fixes`, 2026-11-26) name `skills/dev-cycle/SKILL.md`. Row 940 (the skill's size growth, Won't-Fix) matches by substance: this branch grows the skill by 36 lines after pass 3 (29 after pass 1, 34 after pass 2), 6 over the brief's 30-line aim, recorded with its reason in the doc's size paragraph; treatment: inherited. Pass 2 also matched this branch's own pass-1 rows (C6, C9, C10: `review by choice:`, the bullet's name, the re-ranking pointer): none re-raised; treatment: inherited. Rows 941-947 concern step 0.1's grep, riders and the Rules' list filter, which this diff does not touch; no match.

---

## ✅ Confirmed Good

None claimed on a loop pass (Stage 2.5 runs on the final pass).

---

## ⚠️ Unverified Findings

None.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only | `git diff --stat 129b8036...HEAD`: two markdown files and one bats case of string assertions; no loop, query or dependency; no fact-check claim in the domain |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | skill `:901-910`, `:949-958` | fact-check escalation, security 4, API consistency F1 | distinct defects: each fragment states the whole finding (the same one); one row, A1 |
| 2 | skill `:944-950` | fact-check 20, API consistency F5 | distinct defects: each states the whole finding; one row, A8 |
| 3 | skill `:120-126` | security 2, security 3, API consistency F3 | distinct defects: source of owner words, column-0 placement, Default placement; rows C2, C3, A3 |
| 4 | skill `:908-914` (pass 2) | fact-check 13 and escalation, security 2, API consistency N1 | distinct defects: N1 states the whole finding (the others are its step-6 half); one row, A10 |
| 5 | skill `:120-135` (pass 2) | security 1, API consistency N3, N4, N7 | distinct defects: source of owner words, Default placement, friction-Idea default, `<!--` unit; rows C11, C13, C14, C17 |
| 6 | skill `:962-985` (pass 3) | fact-check 10b, security 2, API consistency F1 | distinct defects: F1 states the whole finding; one row, A12 |
| 7 | skill `:776-779`, `:983-985` (pass 3) | fact-check 3, security 1, API consistency F2 | distinct defects: each states the whole finding; one row, A13 |
| 8 | skill `:965`, `:984-987`, `:623-627` (pass 4) | fact-check escalations, security 1, 2, API consistency F1 | distinct defects: F1 states the whole finding; one row, A14 |
| 9 | skill `:914-915`, `:966-968` (pass 4) | fact-check 8b, security 3, API consistency F2, F3 | distinct defects: renumbering and the [4]+ case share the fix; one row, A15 |
| 10 | skill `:984-987`, `:1013` (pass 5) | fact-check 10, 13 and residue, security 1-3, API consistency F1-F3 | distinct defects: three exits (step 8, the fourth option and prose, the retitle), each stated whole by one API finding; rows A17-A19 |
