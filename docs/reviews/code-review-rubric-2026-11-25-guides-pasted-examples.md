Commit: 82bf1144

# Code Review Rubric

**Scope:** docs/guides-pasted-examples, 914cec89..82bf1144 (7 guides under `guides/`, one research doc; no code) | **Reviewed:** 2026-11-25 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

This file is named after the brief's stem, not the branch slug, because a build-loop branch may add only reviews named for its brief. Reviewers returned their reports as messages (their files would be reviews that are not this unit's own), so this rubric is the record of both passes. Delivery mode: one frozen shared-context file per pass with the diff inlined (about 18k and 20k tokens), enclosing files read by each agent.

Iteration 1 of 3 (loop pass, whole branch at f706a75f): one code-fact-check agent (opus), 34 claims: 25 Verified, 8 Mostly accurate, 1 Incorrect (in the research doc). Then the security and api-consistency critics in parallel (opus): 2 Inconsistent, 1 Low, 3 Minor, 6 Informational. No red, so no short-circuit. Fixed in 151ea644 (guides) and 1f5232a1 (research doc). Fix-drift check (`scripts/lite-review.py --mode fix-drift`, f706a75f..1f5232a1): 2 Low "unverified claim" findings on `guides/parallel-sessions.md:49` (the slug's characters; the `Branch:` line); both check out against `scripts/lib/dev-cycle-read.sh:225` and `scripts/build-loop.sh:1170-1180`, no edit.

Iteration 2 of 3 (full pass, whole branch at 1f5232a1): three code-fact-check replicates on identical briefs (opus; 30, 31 and 49 claims), merged most-severe-wins: 3 Incorrect, 3 Mostly accurate, 1 Unverifiable; the replicates disagreed on 5 of the 7 merged rows below (A7, A9, A10, A11, A12) and agreed on A13 and C9. Then the security and api-consistency critics in parallel (opus): 1 Minor, 6 Informational. Then one submitted-claims fact-check (opus) on the five endorsement claims the critics routed: 5 Verified, all by execution. No red. Fixed in 42499847 (guides) and 82bf1144 (research doc, with this file). Fix-drift check, 1f5232a1..82bf1144: no findings.

Iteration 3 of 3 (incremental scope, 1f5232a1..82bf1144 over `guides/` and the research doc): one code-fact-check agent (opus), 24 claims: 20 Verified, 1 Mostly accurate (A14, in the research doc), 3 Unverifiable (a replicate's observation it could not see, and suite counts it was told it could take on record). It marked all eight pass 2 findings it was given (A7, A9, A10, A11, A12, C9, C10, C14) resolved, and found no fenced block and no guide text changed by the fixes beyond the three sentences. A14 is fixed in 2a444669; fix-drift check, 82bf1144..2a444669: no findings. The loop exits at its cap under the clean-convergence condition (no red; every amber fixed or closed). Not done: a re-review of A14's one-clause fix, which the fix-drift check alone read, and a second full three-replicate pass after the pass 2 fixes; the critics ran in passes 1 and 2 only.

Tokens: pass 1 fc 197k, critics 135k + 145k; pass 2 fc 208k + 211k + 220k, critics 140k + 139k, submitted claims 125k; pass 3 fc 155k; about 1.7M in all.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

No red items in either pass.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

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

"Doc" is `docs/working/research-2026-11-25-guides-pasted-examples.md`.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `guides/parallel-sessions.md:49` said a `Status: open` line was enough for the cycle to dispatch a hand-written brief; `build-loop.sh --status` skips a brief with no exact `Branch: NAME` line (`scripts/build-loop.sh:1170-1171`), and a slug outside lowercase letters, digits and hyphens is not a brief (`scripts/lib/dev-cycle-read.sh:225-226`). Convergence: api-consistency + fact-check + security; no corroboration beyond them, tier kept. | API consistency | Inconsistent | api-consistency (pass 1 F1); fact-check (pass 1 claim 31b, Mostly accurate); security (pass 1 F4, Informational) | for-author | — | Fixed (151ea644; reworded again under A9) | — |
| A2 | `guides/cc-isolated-usage.md:250-253`: once the note became prose, "or from inside it: `cc-push`" followed "the session's container" and read as "run cc-push inside the container"; cc-push runs on the host (`devcontainer-config/cc-push.sh:5`). Convergence: api-consistency + fact-check + security; tier kept. | API consistency | Inconsistent | api-consistency (pass 1 F2); fact-check (pass 1 claim 27, Mostly accurate); security (pass 1 F1, Low) | for-author | — | Fixed (151ea644; reworded again under C10) | — |
| A3 | Doc, "What exists": "`uv venv # .venv …` runs `uv` with five extra words"; the note's apostrophe opens a quote, so nothing runs. | Fact-check | Incorrect (high), doc only | fact-check (pass 1 claim 4) | for-author | — | Fixed (1f5232a1) | — |
| A4 | Doc: the usage guide's sentence was at l. 44-48 at the base, not 43-47, and its wording came from 5a821383, not a54bb3b0; "A table rather than…" is at l. 19-20, not 20-21. | Fact-check | Mostly accurate | fact-check (pass 1 claims 3, 13) | for-author | — | Fixed (1f5232a1) | — |
| A5 | Doc, soft e: "17 of 41 shell blocks fail the oracle at 914cec89"; 19 fail, 17 of them through trailing notes. | Fact-check | Mostly accurate | fact-check (pass 1 claim 12) | for-author | — | Fixed (1f5232a1) | — |
| A6 | Doc: `parallel-sessions.md:73` is l. 75 at the tip (the branch's own insertion moved it). | Fact-check | Mostly accurate | fact-check (pass 1 claim 16) | for-author | — | Fixed (1f5232a1) | — |
| A7 | Doc, Tests, "Diff check": the census of removed guide lines that are not notes. Pass 1: it left out the "Who commits" line. Pass 2: the corrected census still accounted for 39 of 41 lines (the sentence spans five removed lines and two more were re-wrapped). | Fact-check | Incorrect (high), doc only | fact-check (pass 1 claim 19, Mostly accurate; pass 2 M2: r1=Verified · r2=Incorrect · r3=Incorrect) | for-author | — | Fixed (82bf1144) | — |
| A8 | Doc, appendix: "It runs no real command"; builtins and redirections do run inside the temp dirs, and a PASS compares logged commands and file names, not builtin output or file contents. | Fact-check | Mostly accurate | fact-check (pass 1 claim 22) | for-author | — | Fixed (1f5232a1) | — |
| A9 | `guides/parallel-sessions.md:49`: "dispatches a build loop for it when a loop slot is free and the brief has a `Branch: NAME` line that no other open brief uses" named two conditions as if they were all of them; dispatch also needs the repo's constraints to read ok, a brief the readers trust, a `Dispatched:` count under the cap, and a branch that does not exist yet reads differently from one that does (`scripts/build-loop.sh:1182-1186`, `:1941-1953`). | Fact-check | Mostly accurate | fact-check (pass 2 M4: r1=Mostly accurate · r2=Verified · r3=Mostly accurate) | for-author | — | Fixed (42499847) | — |
| A10 | `guides/cc-isolated-usage.md:46-48`: "a `cc-isolated` line that carries a note exits 2"; `--help` before the note exits 0 first (`devcontainer-config/cc-isolated.sh:812` before `:817`). | Fact-check | Mostly accurate | fact-check (pass 2 M5: r1=Mostly accurate · r2=Verified · r3=Verified) | for-author | — | Fixed (42499847) | — |
| A11 | Doc (l. 17, 142, 334 at 1f5232a1): "A trailing note fails the same way under that option, so the base was no better there" / "candidate 4 loses nothing there" / "nothing got worse". In one pasted buffer under `extendedglob`, a line with a trailing note loses only itself and later lines run; a `#` line stops every later line. The base ran the lines without notes (later steps without earlier ones); the tip stops at the first `#` line. Convergence: fact-check + security; the only corroboration is the fact-check verdict that makes the row, so the tier is kept. | Fact-check | Incorrect (high), doc only | fact-check (pass 2 M1: r1=Incorrect · r2=Verified · r3=Verified); security (pass 2 F1, Informational) | for-author | — | Fixed (82bf1144) | — |
| A12 | Doc, "What exists": quotes `scripts/lib/si-commit.sh:55` without `--path-format=absolute`. | Fact-check | Mostly accurate | fact-check (pass 2 M6: r1=Verified · r2=Mostly accurate · r3=Verified) | for-author | — | Fixed (82bf1144) | — |
| A13 | The body of commit 151ea644 says "82 guide lines added, 39 removed"; `git diff --shortstat 914cec89 151ea644 -- guides/` gives 85 and 41. | Fact-check | Incorrect (high), commit message | fact-check (pass 2 M3: r1=Incorrect · r2=Incorrect · r3=Incorrect) | for-author | — | Accepted-immutable (commit 151ea644's message) | [auto: code-review] a commit message cannot be edited by a new commit, and this branch only adds commits; the doc's "Diff check" bullet records the right counts and names the miscount. |
| A14 | Doc, "For the dev cycle" item 6: "bash passes on as the word `[OUT]`" holds only while the current directory has no file named `O`, `U` or `T`; `[OUT]` is a bracket pattern in bash too. | Fact-check | Mostly accurate | fact-check (pass 3 claim 14) | for-author | — | Fixed (2a444669) | — |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

The override log cannot be edited on a self-merge build-loop branch, so a `Deferred` or `Acknowledged` row carries its reason here. "Dev-cycle item N" is item N of the doc's "For the dev cycle" section, which the loop's final report hands to the dev cycle.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `guides/cc-isolated-usage.md:44-48`: "such a line exits 2" could be read to cover a `#` line and cc-push, neither of which exits 2 naming the value. | api-consistency (pass 1 F3); fact-check (pass 1 claims 25/26, caveat) | Minor | for-author | — | Fixed (151ea644) |
| C2 | Two moved-note sentences pointed at "the first line" / "the second line" where the others name the command. | api-consistency (pass 1 F4) | Minor | for-author | — | Fixed (151ea644) |
| C3 | `guides/devcontainer-setup.md:46-51`: "opens the repo" reused the guides' verb for egress, and "# or an explicit repo" was split from its partner note and read as the first command's note. | api-consistency (pass 1 F5) | Minor | for-author | — | Fixed (151ea644): the launcher's own phrase, both notes in one sentence |
| C4 | A `#` line sits directly under a command whose own note moved to prose: `guides/test-hermeticity.md:137-139` (`--probe`, then `# ground truth`), `guides/cc-isolated-usage.md:244-245`. | api-consistency (pass 1 F6; pass 2 F2) | Informational | for-author | — | Acknowledged: the critic recommends no change; every `#` line in these blocks sits above its command. Revisit trigger: the next edit to either block (a blank line before the `#` line would separate them). |
| C5 | `guides/devcontainer-setup.md:165,187`: `# inside: ./gradlew assembleDebug` and `# inside: dotnet test …` give the in-container command only inside a `#` line, which the usage guide now says not to copy; and the setup guide has no copy rule of its own. | api-consistency (pass 1 F7; pass 2 F4) | Informational | for-orchestrator-synthesis | — | Deferred: older than this branch and outside the brief (not trailing notes; adding a sentence there exceeds the three named). Tracked as dev-cycle item 4. |
| C6 | `devcontainer-config/cc-push.sh:7-10`: `cc-push --help` still prints four examples ending in `# note`. | api-consistency (pass 1 F8) | Informational | for-orchestrator-synthesis | — | Deferred: a script, outside the brief's `Paths:`. Tracked as dev-cycle item 5, beside the roadmap Idea on cc-push's `#` guard. |
| C7 | With `extendedglob` and without `interactive_comments`, a block pasted as one buffer stops at its first `#` line ("bad pattern: #"). | security (pass 1 F2) | Informational | for-orchestrator-synthesis | — | Acknowledged: recorded in the doc ("What exists", "Tests", design choice 1); the guide's sentence now says zsh "tries to run" a `#` line (151ea644). Revisit trigger: a reader report of a pasted block stopping at "bad pattern: #" (dev-cycle item 3). |
| C8 | The doc's "For the dev cycle" items reach the roadmap only if the orchestrator reads them; no skill text names that section. | security (pass 1 F3) | Informational | for-orchestrator-synthesis | — | Acknowledged: the loop's final report to the dev cycle lists the six items. Revisit trigger: a cycle record after this unit lands that carries none of them. |
| C9 | Doc, Review section: cites this rubric and gives pass 1 counts, neither checkable at 1f5232a1. | fact-check (pass 2 U1, Unverifiable, all three replicates) | Unverifiable | for-orchestrator-synthesis | — | Fixed (82bf1144) |
| C10 | `guides/cc-isolated-usage.md:252-253`: the pass 1 gloss "the checkout on the host" was a third phrasing beside the tool's "the checkout containing $PWD" and the command table's "the checkout holding `$PWD`". | api-consistency (pass 2 F1) | Minor | for-author | — | Fixed (42499847) |
| C11 | The 13 prose sentences name their command at four levels of detail (full command, mode, flag, label above two commands). | api-consistency (pass 2 F3) | Informational | for-author | — | Acknowledged: the critic recommends no change; each is unambiguous in its block and follows a local precedent. Revisit trigger: a later unit that adds prose notes to these guides. |
| C12 | `guides/cc-isolated-usage.md:244-249`: the three `cc-push` lines are alternatives shown as a sequence; a whole paste into default zsh now runs all three, as bash always did (the base's apostrophes swallowed them). Each `cc-push` asks before it pushes (`devcontainer-config/cc-push.sh:570-575`). | security (pass 2 F2) | Informational | for-orchestrator-synthesis | — | Deferred: the block's shape is older than this branch and rewriting it exceeds the brief. Tracked as dev-cycle item 6. |
| C13 | `guides/cross-project-board.md:112-115`: pasted whole, the block runs the real `answer-file` straight after saving the listing, skipping the edit step; and `:60` shows an optional argument as `[OUT]`, which zsh refuses as a pattern. Both older than this branch. | security (pass 2 F3); submitted-claims check (aside) | Informational | for-orchestrator-synthesis | — | Deferred: unchanged by this branch. Tracked as dev-cycle item 6. |
| C14 | The paste oracle compared the two runs' logs in order; the two members of a pipeline log concurrently, so one base run in five reported a 20th FAIL (`cc-isolated-usage.md:838`). | fact-check (pass 2, r1 escalation) | Informational | for-author | — | Fixed (82bf1144): the appendix's copy compares sorted logs; six base runs each gave 19. |

The **Status** column is the cheapest calibration instrument in this document. 🟢 is ~70%
of everything the pipeline emits, and it was the only tier with no disposition recorded —
so three quarters of the corpus was unadjudicatable after the fact and precision in the
advisory band could never be estimated. Mark each row `🟢 Open`, `Fixed`, `Won't-Fix`, or
`Deferred` as it is resolved; a `Won't-Fix` here should also become an override-log row.

---

## ↩️ Considered Overrides

Rows lifted from `docs/reviews/override-log.md` that matched the current diff per the
Step 3.5 scan. Each row records how the current run treated the prior call.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/cc-isolated-one-workspace` / 2026-10-15 | Copyable `cmd  # note` lines remain in `guides/devcontainer-setup.md` and `guides/cc-isolated-usage.md`'s example blocks (api-consistency F1, Inconsistent High; security info 3) | 🟡 Must Address → Acknowledged (partly fixed) | "every remaining line fails safe, exit 2 naming the value … Revisit trigger: the next edit to any of those blocks, or a user report of the exit-2 pasted-note error." | Trigger fired: this branch is that edit, and it moves every such note off its command line. Not re-flagged; the reviewers were told of the row. |

Three other rows name these guides (2026-10-15, `fix/doc-drift-cycle1`: the cached Claude Code layer, "rebuild" against "recreates", the D1 qualifier's parenthesis); none is within 20 lines of a changed hunk or on this diff's subject.

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.
Every row carries `Evidence` and has passed the Confirmed-Good cross-check — see
[Confirmed Good is a claim, not an output](#confirmed-good-is-a-claim-not-an-output).

All at 1f5232a1; the blocks and the `validation-gates.md` sentence are unchanged by 42499847.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| In each of the 17 changed fenced blocks, every command is byte-identical to 914cec89 apart from the removed note and trailing spaces, and each of the 20 new `#` lines sits directly above the command its note was on. | ✅ Confirmed | `guides/devcontainer-setup.md:367-368` — "# the old per-repo manifest" / "rm -f ~/.config/claude-devcontainer/claude-workflows.sha256". Enumeration: each replicate's block diff over `git archive 914cec89 guides` against the tip, 33 removed note lines, "problems 0". Final-pass fact-check claims r1-21, r2-12, r3-42 (executed; scope: all 33 note lines, not prose outside fences). | fact-check (3 replicates) | for-orchestrator-synthesis |
| Of the 33 moved notes, 20 are `#` lines that use only letters, digits, spaces and `. , : / + -`; 13 are in prose, 12 of them holding `'`, a backtick, `;`, `(`, `?` or `$`, the 13th being "or an explicit repo". | ✅ Confirmed | `guides/cc-isolated-usage.md:245` — "# first time: names the real remote". Enumeration: `git diff -U0 914cec89..1f5232a1 -- guides/`, 33 removed note lines classified, 20 above / 13 elsewhere. Submitted claim S4 (executed; scope: count, position and character class, not verbatim wording of each sentence). | api-consistency endorsement, verified by fact-check | for-orchestrator-synthesis |
| Fed line by line to an interactive bash and to a default interactive zsh, each of the 17 changed blocks runs the same commands with the same arguments, apart from the `#` pseudo-commands zsh logs. | ✅ Confirmed | `guides/cc-isolated-usage.md:244-245` — "docker stop <container>" / "# first time: names the real remote". Enumeration: a harness over all 17 blocks, bash `--norc -i` against `zsh -f -i`, 17 of 17 "SAME". Submitted claim S2 (executed; scope: non-builtin commands and their arguments, lines on stdin, placeholders replaced by a word; not one-buffer delivery, not non-default zsh options, on which see A11 and C7). | security endorsement, verified by fact-check | for-orchestrator-synthesis |
| In the legacy-cleanup block, default zsh hands `rm -f` exactly one target, after `git rm -r …`; at 914cec89 it also handed `rm` the words `#`, `the`, `old`, `per-repo`, `manifest`. | ✅ Confirmed | `guides/devcontainer-setup.md:368` — "rm -f ~/.config/claude-devcontainer/claude-workflows.sha256". Submitted claim S1 (executed, on stdin and as one bracketed paste on a pty; scope: default zsh 5.9). | security endorsement, verified by fact-check | for-orchestrator-synthesis |
| `si_commit_child_work` runs its add, its staged-changes check and its commit with `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY` and `GIT_ALTERNATE_OBJECT_DIRECTORIES` dropped, as `guides/validation-gates.md:33` says; with all three exported to decoys the commit lands in the worktree and the decoys stay empty, and an exported `GIT_COMMON_DIR` naming another repo makes the helper refuse. | ✅ Confirmed | `scripts/lib/si-commit.sh:88` — "local -a g=(env -u GIT_INDEX_FILE -u GIT_OBJECT_DIRECTORY -u GIT_ALTERNATE_OBJECT_DIRECTORIES". Submitted claim S3 and final-pass fact-check claims r1-19b, r2-11 (executed; scope: those three variables on those three calls, and `GIT_COMMON_DIR` pointed at a repo with no record of the worktree; not other git environment variables). | security endorsement, verified by fact-check | for-orchestrator-synthesis |
| The 12 suites `rg -l 'guides/' test/` lists pass at 1f5232a1: 664 ok, 0 not ok. | ✅ Confirmed | `test/guide-index-sync.bats:14` — "@test \"every guide in guides/ is linked from guides/README.md\" {". Submitted claim S5 (executed: `scripts/run-tests.sh --all --jobs 3` on the 12 files, exit 0; scope: one unconfined run in this sandbox). | api-consistency endorsement, verified by fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

Findings whose **Evidence** block could not be located at the cited location (after
basename resolution) per [Evidence grounding](#evidence-grounding). These are advisory
only: they may not be 🔴 or 🟡 and do not count toward convergence.

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

Core critics downgraded by the Stage 1.5 critic gate (diff-shape skip and/or absence of
corroborating fact-check evidence). This section makes coverage limits auditable across runs.

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is prose and fenced example blocks only, with no logic, query, loop or dependency change; no fact-check claim or diff content in its domain (both passes) | `git diff --stat 914cec89..1f5232a1`: 7 files under `guides/` and one under `docs/working/` |

---

## 🧩 Composition check

Multi-source co-located clusters found by the Fragment-Composition cross-check, with
the forced question's disposition for each.

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `guides/cc-isolated-usage.md:250-253` | fact-check pass 1 claim 27, api-consistency pass 1 F2, security pass 1 F1 | distinct defects: each fragment states the same mechanism and fix whole, so there is nothing only the conjunction implies; convergence recorded on A2 |
| 2 | `guides/parallel-sessions.md:49` | fact-check pass 1 claim 31b, api-consistency pass 1 F1, security pass 1 F4, fact-check pass 2 M4 | distinct defects: the same point stated whole by each; convergence recorded on A1, the pass 2 residue is A9 |
| 3 | `guides/cc-isolated-usage.md:44-48` | fact-check pass 1 claims 25/26, api-consistency pass 1 F3, security pass 1 F2, fact-check pass 2 M5 | distinct defects: three separate inaccuracies of one sentence (which line "such a line" meant, what zsh does with a `#` line, `--help`), each fixed on its own (C1, C7, A10) |
| 4 | the research doc, l. 17, 142, 334 | fact-check pass 2 M1, security pass 2 F1 | distinct defects: both state the same correction whole; convergence recorded on A11 |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
