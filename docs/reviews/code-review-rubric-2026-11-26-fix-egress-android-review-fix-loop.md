Commit: a983ea9a

# Code Review Rubric

**Scope:** two units already on main, by their merge diffs outside `docs/`: 65c65bc5 `fix/egress-android-probe-results` (`devcontainer-config/egress/android.txt`, `guides/cc-isolated-usage.md`) and f96bdadd `docs/validation-gates-literal-pathspecs` (`guides/validation-gates.md`), read against the tree at a96d25dc, with this branch's fixes (`fix/egress-android-review-fix-loop`) | **Reviewed:** 2026-11-26 | **Status: 🟡 CONDITIONAL PASS** — 4 amber item(s) awaiting resolution or justification

This is a review of code already on main (`skills/code-review/references/rubric.md`, "Review of code already on main"): every red and amber row below is to be fixed or routed, with the route named in the row. Brief: `docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md`. Record of the loop in prose: `docs/working/research-2026-11-26-egress-android-review-fix-loop.md`, "Review rounds".

Fact-check runs: 1, 1

One number per pass, in order: pass 1 (a loop pass over the two merge diffs) and pass 2 (a loop pass over pass 1's fixes).

**Iteration 1 of 3.** `/code-review --loop-pass`, scope the two merge diffs (`git diff 65c65bc5^1 65c65bc5 -- . ':!docs'` and `git diff f96bdadd^1 f96bdadd -- . ':!docs'`), partial: the rest of the tree was labelled as already committed, context only. Delivery mode: inline (one frozen shared file of 34 KB, about 8.4k tokens, that every agent read by path: the diffs, the units' commit messages, `android.txt` whole, the guide sections, `scripts/lib/si-commit.sh:30-110` and `compose_domains`). Stage 1: one code-fact-check agent (k=1, opus), 28 claims: 18 Verified, 6 Mostly accurate, 1 Stale (a dated decision-log row outside the diff), 1 Incorrect (a merged commit message), 2 Unverifiable (test counts in merged commit messages). It ran `init-firewall.sh --print-domains` for base plus android (17 names, no comment text), the changed-non-comment-line grep on the merge diff (nothing), the unit's `git add` under an exported `GIT_LITERAL_PATHSPECS=1` with and without the `=0` prefix (git 2.39.5), and `test/si-commit-child-work.bats` (16 of 16). No behavioural red, so no short-circuit. Stage 1.5: security runs because the scope reads an enforcement file; api-consistency runs on the fact-check's cross-document findings; performance skipped (below). Stage 2, in parallel (opus): security-reviewer (1 Low, 2 Informational; it ran the add under four inherited pathspec variables and with a child-written `.gitignore`) and api-consistency-reviewer (5 Minor, 5 Informational; verdict NO-CONTRACT-CHANGE). Stage 2.5 skipped (loop pass): two security endorsement claims and one api-consistency claim stay pending execution verification until the final pass. Scope of this pass: full for both units; nothing to verify as resolved yet. The agents returned their reports as messages (the build loop's rule), so this rubric is the saved record. Tokens: fact-check 164,433; critics 118,405 and 112,927; 395,765 in all (estimate 0.40M to 0.50M).

Coverage notes from the agents' Goal-Alignment Notes: the owner's raw output of the 2026-11-07 test (`docs/human-author/answers-11-7-26.txt`) is not in the tree or its history, so the fact-check's verdicts on that test rest on the transcription in `docs/working/history-terminal-entries-2026-11-18.md` (A2). The security critic left three candidates against the `git add` guard untested (an operator-exported `GIT_CONFIG_COUNT` or `GIT_CONFIG_PARAMETERS`; a `.si-commit-msg` already tracked on the base branch; a message file in a subdirectory); none is in the units' diffs, and its endorsement of the guide's sentence does not extend to them.

**Iteration 2 of 3.** `/code-review --loop-pass`, the default range from this rubric's stamp, `a96d25dc..a983ea9a` outside `docs/` (four files: the profile's comment blocks, two guide passages, the new composition case): partial scope, the units' other text and the branch's records labelled as already reviewed or context. Delivery mode: inline (one frozen shared file of 47 KB, about 11.8k tokens, read by path, with pass 1's rows and the fixes claimed for them as advisory prior findings). Stage 1: one code-fact-check agent (k=1, opus), 24 claims: 17 Verified, 4 Mostly accurate, 0 Stale, 0 Incorrect, 3 Unverifiable. It composed base plus android at a96d25dc, a983ea9a and main (byte-identical, 17 names, base alone 10), ran the new case and six mutants of it on a copy (four caught; the two not caught leave the composed set unchanged), and ran `si_commit_child_work` itself under an inherited `GIT_LITERAL_PATHSPECS=1` with a child-written `.gitignore`, `.gitattributes` and nested repo. No behavioural red, so no short-circuit (the loop never used its one). Stage 2, in parallel (opus): security-reviewer (2 Low, 3 Informational; three more mutants on a copy: a lost `#`, a port suffix and a zone entry each fail the case) and api-consistency-reviewer (5 Minor, 5 Informational; verdict NO-CONTRACT-CHANGE, by its own run of the composition). Stage 2.5 skipped (loop pass): two security endorsement claims and five api-consistency claims stay pending. Verification of iteration 1: the fact-check found A1 to A6 fixed at efbaf62c, A1 with a residue (the fourth limit the row named, that only one of the four Hosts may be on the name's own front end, is stated nowhere). **Re-fire (review-fix-loop.md, divergence detection): A1.** The security critic raised the same limit again at the same paragraph (C9). The deeper read: efbaf62c stated the three limits its sources state and left out the fourth because no record in the repo says which front end the name sits on; the fix for C9 says exactly that ("which of the four Hosts, if any, that front end serves is not on record") instead of asserting it either way, and the probe that would settle it is routed. Scope of this pass: incremental. Tokens: fact-check 164,335; critics 118,603 and 124,282; 407,220 in all, and 802,985 for the loop so far (estimate for this pass 0.25M to 0.45M).

Coverage notes from the agents' Goal-Alignment Notes (pass 2): the 2026-11-07 result still rests on a transcription (the owner's file is untracked); the fact-check traced no call path by which the dev-cycle reader's export of `GIT_LITERAL_PATHSPECS=1` reaches the commit helper (the guide's clause, like the lib's header, names the source only); the security critic did not test other profiles' composition or the image payload's copy of the list.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red rows: no pass has found one.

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
| A1 | `devcontainer-config/egress/android.txt:56` says "Fronting: refused." without the limit its evidence has: four Hosts, one run, no direct comparison, and only one of the four (`www.cloudflare.com`) on the name's own front end. The 2026-09-23 record states the limit for its own 403s ("not that it would for every tenant", `docs/working/questions-archive.md:1281-1282`); the new comment and the guide bullet (`guides/cc-isolated-usage.md:1028-1032`) drop it, so a reader takes cross-tenant fronting through the name as closed when it is untested | Security record | Mostly accurate; Low | Fact-check claim 2 + security finding 1 (Convergence: fact-check + security) | for-author | — | ✅ Fixed in efbaf62c | The profile now reads "FRONTING. Refused for the four Hosts tried" and says the 403s are "not for every tenant of the name's front end ... and the test had no direct comparison"; the guide says "A 403 here is a refusal for the Hosts tried ... not for every tenant of that front end". The probe that would settle the untested part is named as one paste in the research doc's "For the dev cycle", item 1 |
| A2 | `android.txt:58-59` cites "questions-archive Q-255, first half; full record in docs/working/history-terminal-entries-2026-11-18.md". The archive entry never says "first half" (it says "the other half passed on 2026-11-07", `questions-archive.md:8763`) and lists no Host; the working doc holds the probe command and a one-line transcription, not the owner's four output lines, whose file was never committed | Documentation | Mostly accurate; Minor | Fact-check claim 3 + api-consistency F4 | for-author | — | ✅ Fixed in efbaf62c | The citation now quotes the archive entry's own words ("the other half passed on 2026-11-07") and says what the working doc holds ("the probe command and a one-line record of the result"). The owner's uncommitted answer file is routed in "For the dev cycle", item 3 |
| A3 | `android.txt:59-60`: "plugins.gradle.org refused the same test (403, 2026-09-23)". Name, date and status are right (`docs/human-author/answers-9-23-26.txt:228-232`); the test was not the same: five Hosts and a direct comparison then, four Hosts and none on 2026-11-07 | Documentation | Mostly accurate | Fact-check claim 4 + security finding 1 | for-author | — | ✅ Fixed in efbaf62c | Now "plugins.gradle.org got 403 in a similar test on 2026-09-23 (Q-045: five Hosts, each with a direct comparison)" |
| A4 | `android.txt:61-62`: "the 2026-10-28 resolver-pin fix that added this name (decision 039, ROTATION above)". The pin and the name were committed on 2026-10-20 (9ad2de46d); 2026-10-28 is when the release was recorded (`docs/decisions/039-pin-resolver-to-phase-a.md:4`); decision 039 does not mention the name, decision-log row 76 does (`docs/decisions/log.md:99`) | Documentation | Mostly accurate; Minor | Fact-check claim 6 + api-consistency F2, F3 + security finding 2 | for-author | — | ✅ Fixed in efbaf62c | The name's addition is now its own sentence ("added on 2026-10-20 (decision log #76), in the commit that added the resolver pin"), and the ROTATION paragraph carries the pin's dates ("committed on 2026-10-20; its release was recorded on 2026-10-28 (questions-archive Q-214)") |
| A5 | `guides/cc-isolated-usage.md:1013-1014`: the list's lead-in "A host test on 2026-09-23 (questions-archive Q-045) found:" now heads a bullet from the 2026-11-07 test, and that bullet (`:1028`, "Refuses (403), probed later") is labelled by when the name was probed in a list labelled by result, beside an existing "Refuses (403) or ignores Host" bullet | Documentation | Mostly accurate; Minor | Fact-check claim 13 + api-consistency F1 | for-author | — | ✅ Fixed in efbaf62c | The bullet is folded into "Refuses (403) or ignores Host" with its own date and question ID, and the lead-in reads "Host tests (2026-09-23, questions-archive Q-045, unless a bullet names another) found:" |
| A6 | The guide says the name was "added to `android` on 2026-10-20" (`guides/cc-isolated-usage.md:1028-1029`); the profile says "the 2026-10-28 resolver-pin fix that added this name" (`android.txt:61`): two dates for one event, neither labelled as commit or release | Documentation | Mostly accurate; Minor | Fact-check claim 15 + api-consistency F2 | for-author | — | ✅ Fixed in efbaf62c | Both files now date the addition 2026-10-20; 2026-10-28 appears only as the date the release was recorded |
| A7 | Decision-log row 76 (`docs/decisions/log.md:99`, dated 2026-10-20, outside the diff) still says "The fronting probe for the new name is queued with the release"; the probe ran on 2026-11-07 | Documentation | Stale | Fact-check claim 10 + api-consistency F8 | for-author | — | Deferred: override-log row of 2026-11-26 (`fix/egress-android-review-fix-loop`, row 76) | `docs/decisions/` is the cycle's and the owner's to edit (the brief's out-of-scope list), so the row is routed, not edited: the research doc's "For the dev cycle", item 2, for the cycle to file as a roadmap item. Revisit trigger: the next edit of `docs/decisions/log.md` |
| A8 | New with the fix: `devcontainer-config/egress/android.txt:62` cites "(questions-archive Q-255)" for "it answered 200 to all 79 of herald's probes", but the archive entry holds no count; it points to the owner's paste, where the number is (`docs/human-author/answers-11-20-26.txt:78`) | Documentation | Mostly accurate; Informational | Fact-check claim 5b (pass 2) + api-consistency F6 + security finding 5 | for-author | — | 🟡 Open | — |
| A9 | Context, in the profile the fix edited: the ACCEPTED RISK paragraph (`android.txt:30-31`) still says "Maven Central and Gradle's front ends refused the same test (403)" without the limit the fix gave the paragraph below it, and "Gradle's front ends" reads as covering `plugins-artifacts.gradle.org`, which that test never probed | Security record | Mostly accurate; Minor; Informational | Fact-check claim 10 (pass 2) + api-consistency F1 + security finding 2 (Convergence: fact-check + api-consistency + security) | for-author | — | 🟡 Open | — |
| A10 | New with the fix: the parenthetical in `guides/validation-gates.md:33` names a child-written `.gitignore` as what still decides what the add stages; by execution a child's `.gitattributes` (an eol rule rewrote the staged blob) and a nested repo (staged as a gitlink, not its files) do too | Documentation | Mostly accurate | Fact-check claim 15c (pass 2, executed) + api-consistency F4 + security finding 3 | for-author | — | 🟡 Open | — |
| A11 | Record: this rubric's row A1 and the research doc's table cited `docs/working/questions-archive.md:1281-1282` for "not that it would for every tenant"; the phrase is at `:1279-1280` | Documentation | Mostly accurate | Fact-check claim 23 (pass 2) | for-author | — | 🟡 Open | — |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Herald's result (the resolver pin holding: 0 rejected addresses, a finished build) is evidence about the `dl.google.com` rotation fix, but sits under the plugin portal's "Fronting: refused." label (`android.txt:60-63`), where it reads as backing for the fronting claim; the `ROTATION.` paragraph (`:34-37`) it points back to gives no live result | api-consistency F5 + security finding 2 | Minor; Informational | for-author | — | ✅ Fixed in efbaf62c: the herald result moved to the end of the `ROTATION.` paragraph |
| C2 | The one herald fact about this name is left out: the owner's paste shows `plugins-artifacts.gradle.org` admitted at two addresses and answering 200 in the probe (`docs/human-author/answers-11-20-26.txt:30-31`, `:78`) | Fact-check claim 7 (annotation) + security finding 2 + api-consistency F5 | Informational | for-author | — | ✅ Fixed in efbaf62c: "From inside herald's sandbox it answered 200 to all 79 of herald's probes on 2026-11-20 (questions-archive Q-255)" |
| C3 | The comment cites a dated working doc (`android.txt:59`) that may be moved while the profile stays; the path cannot be resolved from where the payload is installed (`devcontainer-config/install.sh:121`, `Dockerfile:494`), as is true of every repo citation in the payload | api-consistency F6 | Informational | for-author | — | ✅ Fixed in efbaf62c: the archive entry is the first citation and the working doc is named for what it holds; the path stays, as the payload's other repo citations do |
| C4 | `Fronting:` (`android.txt:56`) is the only mixed-case paragraph label among the profiles (`ACCEPTED RISK`, `ROTATION.`, lean's `DOMAIN FRONTING (...)`); it predates the unit (9ad2de46d) | api-consistency F7 | Informational | for-author | — | ✅ Fixed in efbaf62c: the label is `FRONTING.`, as `ROTATION.` above it |
| C5 | Two more records outside the diff state the same facts as they stood before: decision 039's Project state line, "live result not on record, tracked in Q-255" (`docs/decisions/039-pin-resolver-to-phase-a.md:4`), which the profile's herald result now contradicts; and the RESIDUAL comment in `devcontainer-config/init-firewall.sh:1248-1252`, which names no 2026-11-07 result (incomplete, not contradictory) | api-consistency F8 + fact-check claim 10 (note) + security (escalation) | Informational | for-orchestrator-synthesis | — | Deferred: override-log row of 2026-11-26 (decision 039's state line and the firewall script's RESIDUAL comment); routed in the research doc's "For the dev cycle", item 2 |
| C6 | The unit's two sentences in `guides/validation-gates.md:33` agree with the lib's header (`scripts/lib/si-commit.sh:39-42`) but leave out where an inherited `GIT_LITERAL_PATHSPECS=1` comes from (the dev-cycle reader exports it, `scripts/lib/dev-cycle-read.sh:359`), so the case reads as hypothetical | api-consistency F9 | Informational | for-author | — | ✅ Fixed in efbaf62c: "(the dev-cycle reader exports it)" added |
| C7 | Context, in the paragraph the unit edited but older than it: `guides/validation-gates.md:33` says "These git calls run as the script, so the child's files do not steer them", but a `.gitignore` the child writes decides what `add -A` stages (`scripts/lib/si-commit.sh:99`); executed by the critic and again by the orchestrator on git 2.39.5: with `b` ignored, the add staged `.gitignore` and `a` only | security finding 3 (executed) | Informational | for-author | — | ✅ Fixed in efbaf62c: the sentence now names what the child's files do not choose (git dir, hooks, fsmonitor) and says a child-written `.gitignore` still decides what the add stages |
| C8 | Two test-run counts in merged commit messages cannot be checked: 362c7f12 "full suite 2766/2766 at b9f737b8" and e7f23333 "the five egress suites passed unconfined (469 ok)" (the five are not named) | Fact-check claims 21, 25 | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix: override-log row of 2026-11-26; merged commit messages cannot be edited and the counts cannot be recomputed |
| C9 | Re-fire of A1's fourth limit: the FRONTING paragraph (`android.txt:63-71`) counts four Hosts but does not say that, if the name's front end is a shared edge, only a Host that edge serves tests co-tenant routing; the name's addresses on 2026-11-20 were `104.16.72.101` and `104.16.73.101` (`docs/human-author/answers-11-20-26.txt:30-31`), and no record says which of the four Hosts that front end serves | security finding 1 (pass 2) + fact-check claim 8 (annotation) | Low | for-author | — | 🟢 Open |
| C10 | "As in any commit" (`guides/validation-gates.md:33`) hides a consequence specific to this flow, older than the unit: Gate 1e runs `bats test/` in the worktree (`scripts/self-improvement.sh:1388-1389`), which still holds whatever the add left out, and nothing checks for paths left behind, so a child's broad ignore pattern or a stray nested repo yields a commit whose tests passed on files it does not carry | security finding 3 (pass 2) | Low | for-author | — | 🟢 Open |
| C11 | The new composition case guards `android.txt` only: a lost `#` in `base.txt` appears in both lists and `comm -13` hides it, the other profiles have no exact-set case, and `hooks/live-verify-gate.sh` accepts a `Live-verified: no` trailer for a non-comment change; the one existing exact-set pin (`test/init-firewall-rules.bats:427-444`, claude-config) sits in another file and uses another hook | security finding 4 (pass 2) + api-consistency F8 + fact-check claim 17 (scope) | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C12 | The two herald sentences read as stronger availability evidence than their source: in the check's window `dl.google.com`'s answers stayed in one /24 (no rotation to survive), and each of the 79 probes was a HEAD of the root path while the build fetched nothing from the name | security finding 5 (pass 2) + fact-check claims 3, 5a (annotations) | Informational | for-author | — | 🟢 Open |
| C13 | The label `FRONTING.` (`android.txt:63`) names the topic lean's profile labels `DOMAIN FRONTING (host tests ..., questions-archive ...).` (`devcontainer-config/egress/lean.txt:14`), runs on from the lines above it with no `#` separator line, and puts its source after the result where the profile's other probe sentence (`:26-27`) and the guide put it after the date | api-consistency F2, F7 (pass 2) | Minor; Informational | for-author | — | 🟢 Open |
| C14 | The guide's new lead-in "unless a bullet names another" (`guides/cc-isolated-usage.md:1013-1014`) misreads against its bullets: the Routes bullet names Q-051 and Q-052, which are decisions, and the Refuses bullet names Q-255 for its last sentence only | api-consistency F3 (pass 2) + fact-check claim 11 (annotation) | Minor | for-author | — | 🟢 Open |
| C15 | The guide now narrows a claim the lib's own header still states in full: `scripts/lib/si-commit.sh:28-29`, "so nothing the child could write may steer them" | api-consistency F4 (pass 2) | Minor | for-author | — | 🟢 Open |
| C16 | "the dev-cycle reader" (`guides/validation-gates.md:33`) names no file and is defined in no guide; the exporter is `git_harden` in `scripts/lib/dev-cycle-read.sh:359` | api-consistency F5 (pass 2) | Minor | for-author | — | 🟢 Open |
| C17 | In the guide's Refuses bullet (`cc-isolated-usage.md:1024-1028`) the appended "Also ..." sentence breaks the bullet's list-and-semicolon shape, "that front end" (`:1033`) has no single antecedent, and the profile's "no direct comparison" is missing from the guide; in the profile the quotation of the archive entry (`android.txt:66`) is a citation form no profile uses and Q-255 carries the `questions-archive` prefix twice in one block | api-consistency F6, F9 (pass 2) + fact-check claim 14 (annotation) | Informational | for-author | — | 🟢 Open |
| C18 | Two claims in this branch's own commit messages have no recorded output: c73e609d "checked against a mutant of line 57, then restored" and a983ea9a "lite fix-drift check over c4ffb10d..efbaf62c: no findings" (the fact-check's own mutants of the same shape fail the case) | Fact-check claims 18a, 21 (pass 2) | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |

---

## ↩️ Considered Overrides

Pass 1: No prior overrides matched this diff. Pass 2: the only matching rows are this loop's own, written after pass 1.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/egress-android-review-fix-loop` / 2026-11-26 | Commit e7f23333's message misstates what the roadmap said (pass 1, fact-check claim 27) | Fact-check Incorrect → Accepted-immutable | "[auto: code-review] merged commit e7f23333's message cannot be edited" | Inherited — not re-flagged. |
| `fix/egress-android-review-fix-loop` / 2026-11-26 | Decision-log row 76 stale, `docs/decisions/log.md:99` (A7) | 🟡 Must-Address → Defer | the cycle's and the owner's file; routed | Inherited — pass 2's agents set it aside as deferred. |
| `fix/egress-android-review-fix-loop` / 2026-11-26 | Decision 039's state line and the firewall script's RESIDUAL comment (C5) | 🟢 Consider → Defer | outside the units' diffs; routed | Inherited — not re-flagged. |
| `fix/egress-android-review-fix-loop` / 2026-11-26 | Two test counts in merged commit messages (C8) | 🟢 Consider → Won't-Fix | merged commit messages cannot be edited | Inherited — not re-flagged. |

(`docs/reviews/override-log.md` is 387 KB; it was scanned by pattern for the three files, `fronting`, `plugins-artifacts`, `si-commit`, `LITERAL_PATHSPEC`, `Q-255`, `herald` and the guide's lines 950 to 1099, not read end to end.)

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.
Every row carries `Evidence` and has passed the Confirmed-Good cross-check — see
[Confirmed Good is a claim, not an output](#confirmed-good-is-a-claim-not-an-output).

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The merge 65c65bc5 changed no non-comment line of `android.txt`, and at a96d25dc base plus android composes 17 names (10 of base, and `dl.google.com`, `maven.google.com`, `repo.maven.apache.org`, `repo1.maven.org`, `services.gradle.org`, `plugins.gradle.org`, `plugins-artifacts.gradle.org`) with no comment text | ✅ Confirmed | `devcontainer-config/init-firewall.sh:75` — "grep -hvE '^[[:space:]]*(#\/$)' "${files[@]}" \/ sort -u" (the two bars written as slashes here); `git diff 65c65bc5^1 65c65bc5 -- devcontainer-config/egress/android.txt`, filtered for changed non-comment lines, prints nothing; FC claim 9 (executed; it counted base as 11, the orchestrator's own run of the same command prints 10 for base and 17 in all). Not established: what the live firewall resolves or admits at runtime | Fact-check | for-orchestrator-synthesis |
| On git 2.39.5, under an exported `GIT_LITERAL_PATHSPECS=1`, the unit's add without the prefix fails ("fatal: pathspec ':(exclude).si-commit-msg' did not match any files", exit 128) and with the `=0` prefix stages everything but the message file | ✅ Confirmed | `scripts/lib/si-commit.sh:99` — "GIT_LITERAL_PATHSPECS=0 "${g[@]}" add -A -- . ":(exclude)$SI_COMMIT_MSG_FILE"" ; FC claim 18 (executed). Not established: other git versions | Fact-check | for-orchestrator-synthesis |
| `scripts/lib/si-commit.sh` has one `git add`; the variable is a prefix on that call and the caller's value survives it | ✅ Confirmed | `test/si-commit-child-work.bats:47` — "an inherited GIT_LITERAL_PATHSPECS=1 still excludes the message file" (16 of 16 pass); FC claim 17 (executed). Not established: that the lib's other git calls are unaffected by an inherited `=1` (they take no pathspec; an inference) | Fact-check | for-orchestrator-synthesis |
| After the fix (a983ea9a) base plus android composes the same 17 lines as at a96d25dc and on main, and no non-comment line of `android.txt` changed in `a96d25dc..a983ea9a` | ✅ Confirmed | `devcontainer-config/egress/android.txt:72-73` — "plugins.gradle.org" / "plugins-artifacts.gradle.org" (the last of the seven bare names); pass 2 FC claim 19 (executed: `cmp` identical, same sha256). Not established: the live firewall, or the bless hash, which does change | Fact-check (pass 2) | for-orchestrator-synthesis |
| The new case "the android profile adds exactly its seven names to base, and no comment text" passes on the tree and fails on a comment line that lost its `#` (two shapes), a removed host line and an added new name | ✅ Confirmed | `test/cc-isolated-functions.bats:714` — "added="$(LC_ALL=C comm -13 "$TEST_TMPDIR/base.list" "$TEST_TMPDIR/android.list")"" ; pass 2 FC claim 17 (executed, mutants on a copy). Not established: a name `base` already lists, a lost `#` whose text equals a listed name, `base.txt`, other profiles (C11) | Fact-check (pass 2) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

Core critics downgraded by the Stage 1.5 critic gate (diff-shape skip and/or absence of
corroborating fact-check evidence). This section makes coverage limits auditable across runs.

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Both diffs are copy-only (comment lines of a config file and guide prose), with no logic, loop, query or dependency change; no fact-check claim or diff content in its domain | `git diff --stat 65c65bc5^1 65c65bc5 -- . ':!docs'`: `android.txt` 11 lines (all `#` lines), `guides/cc-isolated-usage.md` 16; `git diff --stat f96bdadd^1 f96bdadd -- . ':!docs'`: `guides/validation-gates.md` 2 |

---

## 🧩 Composition check

Multi-source co-located clusters found by the Fragment-Composition cross-check, with
the forced question's disposition for each.

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `devcontainer-config/egress/android.txt:56-63` | A1, A2, A3, A4, C1, C2, C3, C4 | distinct defects: each fragment names its own sentence, its own source and its own rewording; nothing follows only from their conjunction |
| 2 | `guides/cc-isolated-usage.md:1013-1036` | A1 (guide half), A5, A6 | distinct defects: the lead-in and label (A5), the missing limit (A1) and the date (A6) are separate statements |
| 3 (pass 2) | `devcontainer-config/egress/android.txt:60-71` | A8, C9, C12, C13, C17 | distinct defects: a citation, an unstated limit, two availability caveats and a label's form, each with its own rewording |
| 4 (pass 2) | `guides/validation-gates.md:33` with `scripts/lib/si-commit.sh:28-29` and `:99` | A10, C10, C15, C16 | distinct defects: each fragment states its own mechanism and fix; the shared subject (what the child's files still shape) is stated by A10 itself |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
