Commit: b240972f

# Code Review Rubric

**Scope:** feat/dev-cycle-owner-facing-fixes, 4e006c48..b240972f (`skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, a research doc and a pre-mortem) | **Reviewed:** 2026-11-25 | **Status: 🟡 CONDITIONAL PASS** — pass 1 of the loop: 0 red, 10 amber, all fixed in the commit that adds this file; the confirming pass has not run yet

This file is named after the brief's stem. Reviewers returned their reports as messages (a subagent's report file is refused in this harness), so this rubric is the record of each pass; their working files stayed in the session's scratch directory. Delivery mode: self-read (the diff is 106 KB, over the 25k-token budget for an inlined block), every agent reading the same saved copy of the diff and then the enclosing files.

Iteration 1 of 3 (loop pass, whole branch at b240972f): one code-fact-check agent (opus), 33 claims: 26 Verified, 6 Mostly accurate, 1 Incorrect (a count in the pre-mortem doc). No behavioural red, so no short-circuit. Then the security, performance and api-consistency critics and the tech-debt triage (selected: the diff is over 500 lines) in parallel (opus): 1 Medium, 2 Inconsistent, 4 Low, 8 Minor, 6 Informational, and 6 triage items. Architecture-review was not selected: the diff changes prose inside one skill and one test file, with no module, internal API, data model or cross-cutting wiring. Stage 2.5 was skipped (a loop pass): the two endorsement claims routed to fact-check stay pending. A self-eval of the skill ran beside the pass (`docs/reviews/self-eval-dev-cycle.md`); its eight items are folded into the rows below.

Tokens: pass 1 fc 221k, critics 117k + 104k + 156k + 102k, self-eval 133k; about 830k.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

No red items in pass 1.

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
next-action derivation.

Line numbers are b240972f's.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The paste moves a file from outside the checkout when a parent directory is a link, and the gate's own refusal reaches the case: `scripts/build-loop.sh:1838` tests `-e "$w/$p"`, which follows a linked `data/`, so the refusal names `data/README`; `ls -d` lists it and `mv -- "./$p"` takes the outside folder's file (`skills/dev-cycle/SKILL.md:886-900`). Reproduced by the critic. | Security | Medium | security-reviewer (finding 1) | for-author | — | Fixed (pass 1 fix commit) | The program names the link and moves nothing behind it; the listing call reports the link, not the file; a bats case covers both. |
| A2 | MAIN_WT is redefined for one paragraph ("MAIN_WT stands here for the worktree the refusal is about") and then used in both senses, in the same sentence (`git -C MAIN_WT worktree list`) and at `:899` ("in MAIN_WT itself that is WTB") (`skills/dev-cycle/SKILL.md:884-886`). | API consistency | Inconsistent | api-consistency-reviewer (F1); self-eval item 4 | for-author | — | Fixed (pass 1 fix commit) | The refusal's worktree is DEF_WT; a pin refuses the old redefinition. |
| A3 | The new terminal paste carries the sandbox's path, so on the host the owner must edit one quoted word, and the entry's contents did not say so; the release paste and the global grammar ("the whole command, runnable as-is") are the precedent (`skills/dev-cycle/SKILL.md:893-897`). | API consistency | Inconsistent | api-consistency-reviewer (F2) | for-author | — | Fixed (pass 1 fix commit) | The entry's listed contents now include "that on the host its third quoted word becomes the checkout's path there"; the paste says "this shell cannot enter" when it is run unedited. |
| A4 | "Five of them led to a change in the branch before review": six narratives are marked Applied (`docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md:14`). | Fact-check | Incorrect (high confidence), a doc only | Fact-check (claim 2) | for-author | — | Fixed (pass 1 fix commit) | "Six". |
| A5 | Two citations in the research doc: `scripts/build-loop.sh:2650` is `:2653`, and `test/scripts/build-loop-merge.bats:131-136` pins two of the three refusal lines (the third is at `:169-170`). | Fact-check | Mostly accurate | Fact-check (claim 5) | for-author | — | Fixed (pass 1 fix commit) | Both corrected. |
| A6 | "a break before the 67th word ran the named script" matches no committed paste (the breaks that run it are before the `"./$p"` words); in the research doc and in commit 984a9830's message. | Fact-check | Mostly accurate | Fact-check (claim 9) | for-author | — | Accepted-immutable (the commit message); Fixed in the research doc (pass 1 fix commit) | [auto: code-review] commit 984a9830's message cannot be edited; the research doc now names the path words and says the number was a draft's. Override-log row of 2026-11-25. |
| A7 | "list them all" with `ls -d` misses any second file sitting where the merge adds a directory (the gate checks every directory above an added path, `scripts/build-loop.sh:1840-1844`), so each costs one more refusal, entry and paste (`skills/dev-cycle/SKILL.md:886-888`). Convergence: fact-check + performance (finding 3) + tech-debt triage (item 1). | Fact-check | Mostly accurate | Fact-check (claim 19); performance-reviewer; tech-debt-triage | for-author | — | Fixed (pass 1 fix commit) | One tested listing call mirrors the gate's loop and prints every file in the way; a bats case holds it to the gate's two tests by their text. |
| A8 | "name it on the In flight line (so a dropped brief returns it to Ideas)": step 6's drop move returns the rider only inside the dropped item's line, which the digest reads as dropped (`skills/dev-cycle/SKILL.md:1021-1022`). | Fact-check | Mostly accurate | Fact-check (claim 27); api-consistency-reviewer (F7); self-eval item 6 | for-author | — | Fixed (pass 1 fix commit) | Step 6 and step 8 both say each rider goes back as its own line with its signal. |
| A9 | The test comment says a break in the program word or a written-out word "is a control character the guard refuses"; a break between two of the four words is refused by the argument count instead (`test/scripts/build-loop-orchestrator.bats:1325-1326`). | Fact-check | Mostly accurate | Fact-check (claim 30) | for-author | — | Fixed (pass 1 fix commit) | The comment names both guards. |
| A10 | The test comment says "three shapes of a none line"; the paragraph told apart two and the test grepped two (`test/scripts/build-loop-orchestrator.bats:1386`). | Fact-check | Mostly accurate | Fact-check (claim 31) | for-author | — | Fixed (pass 1 fix commit) | The paragraph words all three, and the test checks all three and counts the kinds of line the rubric check prints. |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | An ASK copied into the release entry that itself opens `Q-NNN:` or `**Answer` becomes an answer line the gate reads (`scripts/build-loop.sh:2312`); the same for the reply written back into a watch (`skills/dev-cycle/SKILL.md:316-317`, `:327-329`). | security-reviewer (2); api-consistency-reviewer (F5) | Low / Minor | for-author | — | Fixed: an item opens `- Ask: `, and the watch line opens with the date. |
| C2 | Copied ASKs that are host commands sit beside the vetted release paste with none of its shape rules (`skills/dev-cycle/SKILL.md:306-318`). | security-reviewer (3) | Low | for-author | 2026-11-10 `fix/dev-cycle-skill-held-fixes` (planted git state reaches the release paste: Won't-Fix under S1) | Fixed: the block says the asks are the watches' own, not checked as the paste is, with commands in code spans. The planted-hook route stays out of scope, as that row settled. |
| C3 | MAIN_WT is written into a single-quoted word with no filter for `'` (`skills/dev-cycle/SKILL.md:893-895`). | security-reviewer (5) | Informational | for-author | — | Fixed: a DEF_WT outside the path characters means no call and no paste. |
| C4 | The paste test is the file's slowest case (8.9 s, about 330 shells) (`test/scripts/build-loop-orchestrator.bats:1329-1351`). | performance-reviewer (1) | Low | for-author | — | Fixed: breaks are sampled inside the program word and folds step by 16 (about 5 s). |
| C5 | "Read WT's copy of the file" re-reads the whole watches file on most iterations while the release entry is open (`skills/dev-cycle/SKILL.md:308-317`). | performance-reviewer (2) | Low | for-author | — | Fixed: one `grep` with three patterns, alone on its line and run by the test. |
| C6 | The paste is one line that grows with the files in the way; a terminal with no line editor may cut a line past about 4 KB (`skills/dev-cycle/SKILL.md:892-895`). | performance-reviewer (4) | Informational | for-orchestrator-synthesis | — | Won't-Fix (override-log row of 2026-11-25): a cut line is refused by the guard; revisit when an entry lists more than 60 files. |
| C7 | The wakeup rider pins a light or full iteration on every 1800 s fallback (`skills/dev-cycle/SKILL.md:1230-1233`). | performance-reviewer (5) | Informational | for-orchestrator-synthesis | — | Won't-Fix (override-log row of 2026-11-25): the critic's own recommendation is to keep it; the brief asks for this sentence. |
| C8 | The held folder is ignored by git only in the main worktree (`skills/dev-cycle/SKILL.md:898-899`). | api-consistency-reviewer (F3); self-eval item 5 | Minor | for-author | — | Fixed: the limit is stated ("in another worktree the held files show as untracked, which refuses nothing"). |
| C9 | "How it was reviewed" had no wording for `none: … changes no path`, `superseded`, or an `unread` beside a read rubric (`skills/dev-cycle/SKILL.md:867-876`). | api-consistency-reviewer (F4); tech-debt-triage (2); self-eval item 8 | Minor | for-author | — | Fixed: a clause for each kind of line; the test counts the kinds the rubric check prints. |
| C10 | "Rides with" names two rules that did not point at each other, and the `8.` line had no form for a rider left out (`skills/dev-cycle/SKILL.md:1014-1024`). | api-consistency-reviewer (F6) | Minor | for-author | — | Fixed: the Riders paragraph names the hold rule's domain, and the `8.` line ends `; riders left: IDEA (the test it failed)`. The record template is unchanged (it is fingerprinted). |
| C11 | The new entry's spec omitted its question, its `**If you say no:**` text and where the interim goes (`skills/dev-cycle/SKILL.md:890-892`). | api-consistency-reviewer (F8) | Minor | for-author | — | Fixed: the entry's contents are listed in order. |
| C12 | The release entry's order list did not name the new block, "Exit 0:" began mid-line, and the read before a close came after the close (`skills/dev-cycle/SKILL.md:277`, `:308-319`). | api-consistency-reviewer (F9) | Minor | for-author | — | Fixed. |
| C13 | The asks were not shown on an `image-off-main` rebuild, which is also a release (`skills/dev-cycle/SKILL.md:313-315`). | api-consistency-reviewer (F10) | Informational | for-author | — | Fixed: wherever the release paste is written into an entry. |
| C14 | A third separate terminal paste beside the global "collect into a single paste" rule (`skills/dev-cycle/SKILL.md:881`). | api-consistency-reviewer (F11) | Informational | for-orchestrator-synthesis | — | Fixed: one clause says why it stays apart. |
| C15 | The skill restates the gate's "what is in the way" rule; the proper home is `land()` printing every blocking path, and a mode that renders the paste (`skills/dev-cycle/SKILL.md:886-895`; `scripts/build-loop.sh:1836-1846`). | tech-debt-triage (1, 4) | — | for-author | — | Deferred (override-log row of 2026-11-25): the gate's scripts are out of this brief's scope; filed for the roadmap in the research doc's "For the dev cycle". |
| C16 | The release list's line shape had no producer for a watch written before the rule (Q-167), and no validator (`skills/dev-cycle/SKILL.md:308-310`). | tech-debt-triage (3); self-eval item 1 | — | for-orchestrator-synthesis | — | Fixed in part: a watch from before the rule gets its line when step 3 next reads it, and the research doc gives Q-167's line for the cycle to write. The `questions.sh check` lint is filed for the roadmap. |
| C17 | About 40 more test pins on exact wording (`test/scripts/build-loop-orchestrator.bats:1356-1418`). | tech-debt-triage (5) | — | for-author | — | Won't-Fix (override-log row of 2026-11-25): the repo's way of guarding prose an agent follows. |
| C18 | The skill grew to 97.8 KB, and three of the four rider tests are judgment in prose. | tech-debt-triage (6) | — | for-orchestrator-synthesis | — | Deferred (override-log row of 2026-11-25): revisit when an iteration skips a rule that is in the skill, or the file passes 110 KB. |
| C19 | Step 0.1 said "read WT's copy" before WT exists; the source of the owner's release replies was unclear; the xargs form hid the exit 2 a `build-loop.sh` answer rests on (`skills/dev-cycle/SKILL.md:314`, `:327-331`, `:214-220`). | self-eval items 2, 3, 7 | — | for-author | — | Fixed: "entries are written in WT, so once it exists"; the reply's source and line shape are stated; the xargs form is for `dev-cycle.sh` check modes only. |
| C20 | An empty line passes the list's `grep` and xargs then drops it, so it is neither an argument nor a recorded skip (`skills/dev-cycle/SKILL.md:217`). | Fact-check (edge under claim 11) | — | for-author | — | Fixed: `grep -xE '[…]+'`. |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/dev-cycle-skill-held-fixes` / 2026-11-10 | Planted git state reaches the release paste, `skills/dev-cycle/SKILL.md` step 0.1 (security 6) | 🟢 Consider → Won't-Fix | Out of scope under constraint S1 (a hostile session) | Inherited: the security critic set the hostile-branch cases (a `../x` tree entry, planted links under `.worktrees/`) out of scope on the same ground, and C2's planted-hook route is not re-flagged. |
| `feat/build-loop-u4b1` / 2026-10-13 | The installed SKILL.md cites this repo's Q-IDs and plan numbers, which dangle in other projects | 🟢 Consider → Defer | They point at the design record where the skill is maintained | Not applicable: the new text cites no Q-ID, decision or plan number. |

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.
Every row carries `Evidence` and has passed the Confirmed-Good cross-check.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| At b240972f, the paste run whole moved and kept each named file under sh (dash), bash and zsh for a bare name, a directory, names starting with `-`, an empty list and a list of only `:`; nothing was deleted or overwritten. | ✅ Confirmed | `skills/dev-cycle/SKILL.md:895` — `mv -- "./$p" "$d/$p"` after `test -e "$d/$p" \|\| test -L "$d/$p"`; FC claim 22 (executed; its scope excludes a `../` path, a linked parent and a list naming a file and its parent: see A1) | Fact-check | for-orchestrator-synthesis |
| At b240972f, a copy of the paste with a newline at each of 905 positions, piped into `sh` and typed into `bash -i` (1,810 runs), did the whole move or nothing and ran no named file. | ✅ Confirmed | `skills/dev-cycle/SKILL.md:895` — `case "$0$1$2$3" in *[[:cntrl:]]*)`; FC claims 24 and 25 (executed) | Fact-check | for-orchestrator-synthesis |
| The two refusal lines the skill quotes are the gate's text, and `--land-cycle` runs the same `land()`. | ✅ Confirmed | `scripts/build-loop.sh:1838` — `holds an untracked or ignored $(showpath "$p"), a path the merge adds`; `:2770` — `land cycle \|\| { echo "refuse HEAD: $MERGE_WHY"`; FC claims 6, 17 and 26 (static; scope covers the row) | Fact-check | for-orchestrator-synthesis |
| No fingerprinted shape changed at b240972f. | ✅ Confirmed | `bash scripts/lib/migrations.sh check` exit 0 with no output, and `test/scripts/convention-migrations.bats` 15 of 15; FC claim 10 (executed) | Fact-check | for-orchestrator-synthesis |

Pending execution verification (routed by critics, Stage 2.5 skipped on this loop pass): the security critic's claim that the xargs form passes each name as one argument with no shell re-parse; its claim that the paste's body is static and gets its values only as `$1` to `$3`; the performance critic's claim that no new mandatory agent dispatch is added per pass.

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
| 1 | `skills/dev-cycle/SKILL.md:884-900` | A1, A2, A3, A7, C3, C8, C15 | distinct defects: the shared root of A1 and A7 (the skill restates the gate's rule with `ls -d`, which neither walks the directories above a path nor tells a link from a folder) is stated whole by C15's own fragment; A2, A3, C3 and C8 are a naming and wording group with their own fixes. |
| 2 | `skills/dev-cycle/SKILL.md:1014-1026` | A8, C10 | distinct defects: A8 is the drop move's result, C10 the cross-reference and the record line. |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
