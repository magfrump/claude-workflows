Commit: b9ee375f
Loop-pass short-circuit: used at f7e5292e

# Code Review Rubric

**Scope:** test/guides-paste-check, main...b9ee375f (merge base 7280404f: `test/guides-paste-check.py`, `test/guides-paste-check.bats`, four guides, one research doc, commit messages) | **Reviewed:** 2026-11-25 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) awaiting resolution; two loop passes found and fixed 3 red and 16 amber rows, and the final confirming pass (pass 3) follows

This file is named after the brief's stem, not the branch slug, because a build-loop branch may add only reviews named for its brief. Reviewers return their reports as messages (their files would be reviews that are not this unit's own), so this rubric is the record. "Doc" is `docs/working/research-2026-11-25-guides-paste-check-test.md`.

Iteration 1 of 3 (loop pass, whole branch at f7e5292e; delivery mode inline-diff-only, one frozen shared-context file of about 21k tokens): one code-fact-check agent (opus, k=1), 53 claims: 35 Verified, 9 Mostly accurate, 7 Incorrect, 2 Unverifiable. One Incorrect is behavioural (R1), so the pass short-circuited and the critics did not run. Fixed in 2733a638 (helper and suite), 958a7694 (README) and 757a8310 (Doc). Fix-drift check (`scripts/lite-review.py --mode fix-drift`, f7e5292e..757a8310): one Medium "unverified claim" on `guides/README.md` (the tags the helper knows); it checked out against `OTHER_TAGS`, no edit.

Iteration 2 of 3 (loop pass, full-branch scope because the pass 1 fixes touched most of the helper; the short-circuit was already used, so the whole panel ran). Stage 1 at 28d2c739 (delivery mode inline, about 24k tokens): one code-fact-check agent (opus, k=1), 66 claims: 41 Verified, 11 Mostly accurate, 2 Stale, 9 Incorrect, 3 Unverifiable. Two Incorrect verdicts are behavioural (R2): the containment by text rules still let sixteen forms run a marker script or write a file. That is a design fault, not a line to patch, so the containment was re-decided before the critics ran (Doc, "Design choice 4": zsh's restricted shell; 141d38b5), and stage 2 reviewed the redesigned branch at b9ee375f, which is a departure from the skill's one-commit-per-pass rule made so the critics did not review code about to be replaced. Stage 2 (delivery mode inline-diff-only, about 8k tokens of `test/` and `guides/` diff; the Doc read in the worktree): security, performance and api-consistency critics in parallel (opus): 3 Medium, 1 Low, 4 Minor and 9 Informational findings. The security critic's own probes found no form that ran or wrote under the restricted shell. Stage 2.5 (endorsement claims) is skipped on a loop pass: the four routed claims stay pending until pass 3. Fixed in 141d38b5 and cb92c46a (helper and suite), cc2f86e0 (README), b9ee375f and 9e8760b6 (Doc). Fix-drift check, 28d2c739..9e8760b6: two Low findings, a reference in the Doc to a section not yet written (written in the commit that carries this file) and a suite comment that said "one per line" where one fixture line holds two scripts (reworded in the same commit). Size after the fixes: 572 code lines against main (limit 800).

Not run: `tech-debt-triage`, whose size trigger (over 500 changed lines) the branch met at entry only through its research doc; it is advisory, and the three core critics covered the 572 code lines.

Tokens: pass 1 fc 217k; pass 2 fc 252k, critics 139k (security) + 108k (performance) + 125k (api-consistency); about 840k so far.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The helper's header said "Exit: 0 every block passes, 1 a block fails or is not classed, 2 nothing was pasted", and the Doc's failure-mode table said a moved directory exits 2. A missing directory raised `FileNotFoundError` from `os.listdir(args.guides)` and exited 1 with a traceback (a file path likewise); `--timeout 0` and `-1` were accepted and failed every block. | Fact-check | Incorrect (high), behavioural | fact-check (pass 1 claims 39, 13) | `test/guides-paste-check.py:19,188` at f7e5292e | for-author | — | Fixed (2733a638: an unreadable directory is exit 2 with a message; `--timeout` below 1 is a usage error; the header says 2 wins "whatever else failed"; a bats case covers both) |
| R2 | The helper's header said a path in a block "gets a stand-in that logs" and listed what was refused. By execution, sixteen forms ran a marker script or wrote a file outside the temp dirs, several in blocks that passed: a quoted path with a blank, a `:` in a path, `\/abs/x`, `for d in /abs; do $d/x; done`, `x=(/abs); $x/x`, `${x:+/abs}/x`, `>\/abs`, `>$'/abs'`, `>../…` with no blank, `$HOME/../…` and others. Pass 1 had filed the same class as comment-only (A1); after pass 1's rules it was still there. | Fact-check | Incorrect (high), behavioural | fact-check (pass 2 claims 39, 41, 42b; 17, 18a, 32 in prose that repeated it) | `test/guides-paste-check.py:17-29,88-97` at 28d2c739 | for-author | — | Fixed (141d38b5: each block runs in a restricted zsh, which refuses any command name with a `/` and any redirect to a file after expansion; two bats cases run every form both passes found against marker scripts; the security critic then found no form that got through) |
| R3 | A block that forks a loop left a busy process behind: `subprocess.run`'s timeout killed zsh alone, so a pipeline member, a `$( )` or a `&` job in a never-ending loop kept running with a deleted log growing behind it; a job that closed its pipes survived even a PASS; a `&` job that kept the pipes made a finished block wait out the whole timeout. Both critics reproduced it. Convergence: security + performance; corroborated by executed evidence from each, so escalated one tier from their Medium. | Security, Performance | Medium (security), Medium (performance); escalated | security-reviewer (pass 2 F1), performance-reviewer (pass 2 F1) | `test/guides-paste-check.py:141-144` at b9ee375f | for-author | — | Fixed (cb92c46a: zsh runs in a session of its own that is killed after every run; the run waits for background jobs; a bats case scans `/proc` for a process left in the run's temp dir and fails when `killpg` is replaced by a kill of zsh alone) |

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
| A1 | Pass 1's form of R2: the header said "No command from a guide runs" while a `..` path, and `/usr//bin/id`, `` `/usr/bin/id` ``, `{/usr/bin/id -u}`, `/usr/bin/[i]d`, `/usr/bin/ech?` and `/usr/bin/{echo,x}`, ran real binaries, and a redirect to a variable-built absolute path wrote for real. The suite header, a comment above the stub loop and the Doc's guard cell said the same. | Fact-check | Incorrect (high), comment and doc | fact-check (pass 1 claims 38b, 38c, 32b, 14; 42 Mostly accurate) | for-author | — | Fixed (2733a638 added rules for these forms; superseded by R2's fix, 141d38b5) | — |
| A2 | `guides/README.md:5` told authors to tag a fence "`text` or the file's language"; only `json`, `markdown`, `python`, `text` and `yaml` are known, and `toml`, `js`, `diff` or `ini` fail as not classed. | Fact-check | Incorrect (high), doc only | fact-check (pass 1 claim 26) | for-author | — | Fixed (958a7694) | — |
| A3 | `guides/README.md:5`: "pastes every shell block into zsh and fails on one that runs differently there"; one `bash` block is on the left-out list, and the check also fails a block it cannot model or whose fence is not classed. Pass 2: the reworded sentence named four of the six other tags and three of the reasons. | Fact-check | Mostly accurate | fact-check (pass 1 claim 27; pass 2 claims 28a, 28c) | for-author | — | Fixed (958a7694, then cc2f86e0: the sentence names `sh`, `bash` and `text` and points at the helper for the rest) | — |
| A4 | The helper's pass rule said "get the same zsh errors"; only stderr lines holding `zsh: ` were compared, so an error a builtin or function prints under its own name was not. The security critic showed the consequence: `export PATH="$HOME/.local/bin:$PATH"; mytool --version   # check it` printed `export: PATH: restricted`, the rest of the line never ran in either mode, and the block passed with its trailing note unseen. A note on the `\` continuation of a redirect line also passed the text rule. | Fact-check, Security | Mostly accurate (fact-check); Medium (security) | fact-check (pass 1 claims 37, 8; pass 2 claim 11), security-reviewer (pass 2 F2) | for-author | — | Fixed (2733a638 said which lines count; cb92c46a: every stderr line counts, so the `export PATH` line fails as not modelled, and the text rule joins `\` continuations; bats cases for both) | — |
| A5 | `NOT_PASTED` labelled `subtraction-checklist.md`'s "After merge:" block "a diagram"; it is a numbered checklist. | Fact-check | Mostly accurate | fact-check (pass 1 claim 41) | for-author | — | Fixed (2733a638) | — |
| A6 | Doc, "What exists": the `rg` for author guidance "finds only" two lines; it finds three, one a false hit (`cc-isolated-usage.md:14`). | Fact-check | Mostly accurate | fact-check (pass 1 claim 6) | for-author | — | Fixed (757a8310) | — |
| A7 | Doc, test specification: "exit 2 each, with "nothing was checked""; bad usage exits 2 with argparse's usage line. Pass 2: the row for the fourth case still listed the absolute redirect and lacked the unset variable (Stale). | Fact-check | Mostly accurate; Stale | fact-check (pass 1 claim 12; pass 2 claim 16) | for-author | — | Fixed (757a8310; b9ee375f and 9e8760b6 rewrote the table for the suite as it now is) | — |
| A8 | Doc, "For the dev cycle" item 3: "a second suite case could point it elsewhere"; pointed at another directory the helper fails on 22 stale list entries and prints a `guides/` prefix. | Fact-check | Mostly accurate | fact-check (pass 1 claim 24) | for-author | — | Fixed (757a8310) | — |
| A9 | Doc, "For the dev cycle" item 5: called the security-checkup sweep one of the blocks the earlier unit's item 6 lists; it is a block of the same kind. | Fact-check | Mostly accurate | fact-check (pass 1 claim 25) | for-author | — | Fixed (757a8310) | — |
| A10 | The helper's exit line: exit 1 also covers a stale list entry and a fence left open, which it did not name; a guide entry that cannot be opened (a directory named `x.md`) was a traceback and exit 1. | Fact-check | Mostly accurate, with a behavioural edge | fact-check (pass 2 claim 43) | for-author | — | Fixed (141d38b5: the header names them and `OSError` per guide is a FAIL line; cb92c46a gave that line the block shape) | — |
| A11 | Suite: the comment "one per form" counted five scripts for six named forms, and the case named "…after !…" did not exercise `!` (a mutation dropping it left the suite green); the header's "a logging stand-in for each command a block names" was refuted by R2. | Fact-check | Mostly accurate; Incorrect (comment) | fact-check (pass 2 claims 34, 35b, 32) | for-author | — | Fixed (141d38b5: the containment cases were rewritten around twelve marker scripts, and the case names say what each line holds) | — |
| A12 | Helper comments at 28d2c739: the `REFUSED` comment read as the full set; `stand_ins()`'s docstring said "stub paths" for `(path, is_dir)` pairs; "Each relative path word exists…" missed that a word that is another word's parent became a directory, giving a false "cannot model". | Fact-check | Mostly accurate | fact-check (pass 2 claims 46, 47, 49) | for-author | — | Fixed (141d38b5 removed `REFUSED` and `stand_ins()`; a path word is now a function by name, and the files exist only so a glob has a match) | — |
| A13 | Doc: "23 fence lines in 13 guides" / "thirteen guides" (the 23 untagged fences are in 12 guides); the failure-mode guard cell and Risks named one open hole where R2 showed many; "two messages" the suite depends on (more now); "A block that sets `PATH` at top level fails as not modelled" (it was refused); "the 12 suites `rg -l …` lists" (the command lists 13, the new one included); `/etc/zshenv` (it is `/etc/zsh/zshenv` here). | Fact-check | Incorrect (high), doc only; Stale; Mostly accurate | fact-check (pass 2 claims 12, 17, 18a, 18c, 11, 21, 27a) | for-author | — | Fixed (b9ee375f, 9e8760b6 and the Doc commit that carries this file, which rewrites "Tests") | — |
| A14 | The body of commit 2733a638 says an absolute path "after {, a backtick or !" ran the real file (`! /abs` was already contained at f7e5292e), that "a .. path is … refused when it leaves" (`>../…` with no blank was not) and that "the header says what is contained, what is refused and what is not" (R2). | Fact-check | Incorrect (high), commit message | fact-check (pass 2 claims 53b, 54) | for-author | — | Accepted-immutable (commit 2733a638's message) | [auto: code-review] a commit message cannot be edited by a new commit, and this branch only adds commits; the Doc's "Review" section and R2 above record what that commit did and did not achieve. |
| A16 | The body of commit feae38c6 says "Size: 835 code lines against main"; the unit is 572 (`git diff --numstat main...HEAD`, three dots). The author's count used a two-dot diff after main had moved and counted main's own changes. Found by the author, not a reviewer. | Fact-check | Incorrect, commit message | author (after pass 2) | for-author | — | Accepted-immutable (commit feae38c6's message) | [auto: code-review] a commit message cannot be edited by a new commit, and this branch only adds commits; the Doc's "Review" section gives the right count and names the miscount. |
| A15 | A printing loop (`while true; do echo waiting…; done`, with `sleep` stubbed) was buffered whole in Python memory until the timeout: 102 MB at 3 s, 252 MB at 6 s, about 1.5 GB projected at the default 30 s. | Performance | Low | performance-reviewer (pass 2 F2) | for-author | — | Fixed (cb92c46a: output goes to files under the run's temp dir and `RLIMIT_FSIZE` caps each at 1 MiB; a block that hits the cap fails, with a bats case) | Listed here although Low maps to 🟢: it was fixed with R3 in one change to `run()`. |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Doc, Tests: "240 runs of the helper … 240 exit 0" was not re-run by the reviewers (it would load a shared machine). | fact-check (pass 1 claim 19; pass 2 claim 22) | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: taken on record; re-run by the author on the final code (240 exit 0), and the performance critic's own 80 runs at 16 wide were clean |
| C2 | Doc, Tests: the 13-suite runner total, the health check totals and the advisory `--check` output were not re-run by the reviewers (the review rules forbid the full gate on a shared machine). | fact-check (pass 1 claim 20; pass 2 claims 23, 24) | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: taken on record; the health check was re-run at 9e8760b6 (exit 0, 2971 ok) |
| C3 | Suite at f7e5292e: case 3's "a pattern" assertion matches any stderr line from zsh; case 5's "target file absent" assertion held by construction. | fact-check (pass 1 claim 36, noted under a Verified verdict) | Informational | for-author | — | Acknowledged: the generic match is deliberate (zsh's wording for a bad glob qualifier varies with the word); the absent-file assertions now follow a real attempt, since zsh, not a text rule, refuses the redirect |
| C4 | `NOTE_AFTER_REDIRECT` is quadratic in the number of `>` on a line (752 ms at 32,000 characters of ` a >`); no practical effect. | performance-reviewer (pass 2 F3) | Informational | for-author | — | Fixed (cb92c46a: `[^\n#]*` after the redirect, the critic's suggestion) |
| C5 | The suite's time is mostly the fixture block that waits out `--timeout 3`; `--timeout 2` would save about 1 s. | performance-reviewer (pass 2 F4) | Informational | for-author | — | Won't-Fix: 3 s keeps a wider margin for an ordinary block on a loaded machine than 1 s of a 440 s health check is worth; revisit if the fixture run ever reports "did not finish" for a block other than the two loops |
| C6 | No timing flake found under parallel load; temp dirs are per run. | performance-reviewer (pass 2 F5) | Informational | for-orchestrator-synthesis | — | Acknowledged (a coverage note) |
| C7 | The tool's name was spelled two ways in its output: `guides-paste-check:` on stderr, `guides paste check:` on the summary line. | api-consistency-reviewer (pass 2 F1) | Minor | for-author | — | Fixed (cb92c46a) |
| C8 | The comparison failure reasons said what differed but not what to change in the guide. | api-consistency-reviewer (pass 2 F2) | Minor | for-author | — | Fixed (cb92c46a: a `to fix:` line ends a comparison failure) |
| C9 | The "not classed" message offered "or list it in test/guides-paste-check.py", against the comment above the lists; an `UNTAGGED_PASTED` entry that matched only a tagged fence was marked used; the message said `sh` where the README says `sh` or `bash`. | api-consistency-reviewer (pass 2 F3, F6) | Minor; Informational | for-author | — | Fixed (cb92c46a) |
| C10 | Three result-line shapes: a fence left open had no `:LINE`, and a first line cut at 60 characters carried no ellipsis. | api-consistency-reviewer (pass 2 F4) | Minor | for-author | — | Fixed (cb92c46a; the stale-entry line stays the one line that names the helper, and the header says so) |
| C11 | Every location prints under `guides/`, whatever directory was passed. | api-consistency-reviewer (pass 2 F5) | Informational | for-author | — | Fixed (cb92c46a: `--help` says GUIDES is `guides/` or a copy of it) |
| C12 | The README rule is one long sentence and does not name the split-fence form the two edited guides use. | api-consistency-reviewer (pass 2 F7) | Informational | for-author | — | Won't-Fix: the brief asks for one sentence, and "a sentence beside the block" is what each split fence has; the Doc's "Other choices" records why the two blocks were split |
| C13 | In `guides/bare-host-hook-wiring.md` two lead-ins end with `:` and the config-audit one with `.)`; the split form is a third form beside the earlier unit's two. | api-consistency-reviewer (pass 2 F8) | Informational | for-author | — | Won't-Fix: the lead-in is the old note's two sentences with their words kept, which the brief's rule asks for; reordering them to end on a colon changes the note |
| C14 | The suite's header had no `# Usage:` line (26 of 47 suites have one). | api-consistency-reviewer (pass 2 F9) | Informational | for-author | — | Fixed (cb92c46a) |
| C15 | A block that sets `TMPPREFIX` makes zsh write its temp files (`=( )`, here-documents) wherever it names. | security-reviewer (pass 2 F3) | Informational, out of scope (constraints S1: needs a deliberate author) | for-orchestrator-synthesis | — | Won't-Fix: out of scope by the project's threat model; no honest guide sets `TMPPREFIX` |
| C16 | Coverage notes: a `read` takes the block's next line in both runs, as in a real paste, so that line is not checked; `zsh -f` still sources the global zshenv before the helper's preamble; in `bare-host-hook-wiring.md` the taint cleanup now sits in the block after the one that creates the marker. | security-reviewer (pass 2 F4) | Informational | for-orchestrator-synthesis | — | Acknowledged: the first two are in the Doc's "Gotchas" and the helper's header; the third is what the added clause "(after the block above, which taints the session `testsid`)" tells the reader |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

No rows yet: ✅ rows are terminal-pass output. Four endorsement claims routed by the pass 2 critics are pending execution verification in pass 3: that no form tried ran a program or wrote a file under the restricted shell; that the suite's containment cases fail when the mechanism is removed; that the suite leaves no process or file behind; that no zsh outlives a block that ends normally.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer, performance-reviewer, api-consistency-reviewer (pass 1 only) | loop-pass short-circuit (behavioral red confirmed) | R1; the diff touches no enforcement file. All three ran in pass 2 |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `test/guides-paste-check.py:141-149` at b9ee375f (`run()`: the zsh call and the stderr filter) | security F1, performance F1, performance F2, security F2 | distinct defects: the two F1 fragments each state the process-lifetime fault and its fix in full (one row, R3); the output buffering (A15) and the stderr filter (A4) are separate mechanisms in the same function |
| 2 | `test/guides-paste-check.py:210-239` at b9ee375f (`main()`: result and summary lines) | api-consistency F1, F3, F4, F5; fact-check pass 2 claim 43 | distinct defects: each fragment names its own line shape or message and its own fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
