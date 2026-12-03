Commit: de790c91
Loop closed at de790c91
Loop-pass short-circuit: used at 21cae484
Fact-check runs: 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3

# Code Review Rubric: feat/reader-test-high-stakes-entries

**Scope:** pass 1 `git diff 1f326f56...21cae484` (full branch, `--loop-pass`); pass 2 `git diff 1f326f56...86a97f3e` (full branch, `--loop-pass`: widened from the delta because pass 1 short-circuited before any critic ran). Files: `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/working/research-2026-12-03-reader-test-high-stakes-entries.md`.
**Pass 1:** code-fact-check k=1 (23 claims: 19 Verified, 2 Mostly accurate, 2 Incorrect); short-circuited on the Incorrect skill line (behavioral: the cycle acts on the skill text).
**Pass 2:** code-fact-check k=1 (33 claims: 23 Verified, 8 Mostly accurate, 2 Incorrect); security, performance and API-consistency critics (opus), run in full (short-circuit already used). Delivery mode: inline-diff-only (one shared patch file). Contextual critics: none triggered (tests changed with the text; 3 files; no manifest, UI or module-structure change).
**Pass 3:** `--loop-pass`, delta `86a97f3e..d3fa218b` (partial scope, the rest of the branch labelled context only): code-fact-check k=1 (17 claims: 11 Verified, 4 Mostly accurate, 2 Incorrect; `--cycle-diff` acceptance of a new run folder verified by execution); security, performance and API-consistency critics in full (short-circuit already used).
**Pass 4:** `--loop-pass`, delta `d3fa218b..29bb984d` (partial scope, rest of the branch context only): code-fact-check k=1 (20 verdicts: 14 Verified, 3 Mostly accurate, 1 Stale, 1 Incorrect, 1 Unverifiable; the Incorrect and Stale are research-doc prose); security, performance and API-consistency critics in full.
**Pass 5 (final confirming, not clean):** full branch `1f326f56...c2b4dcf1`, no `--loop-pass`: code-fact-check k=3 on opus, merged most-severe-wins (39, 34 and 33 claims; the same two Incorrect claims in all three); security, performance and API-consistency critics in full. Not clean, so no `Loop closed at` line; fixed at dda52dd4 and the final pass runs again.
**Pass 6 (final confirming, not clean):** full branch `1f326f56...dfb7f362`, no `--loop-pass`: code-fact-check k=3 on opus, merged most-severe-wins (24, 24 and 31 claims; the write-check coverage sentence Incorrect in all three, the option-row fix Verified); security, performance and API-consistency critics in full. Not clean; fixed at e2d89a80 and the final pass runs again.
**Pass 7 (final confirming, not clean):** full branch `1f326f56...29a913ec`, no `--loop-pass`: code-fact-check k=3 on opus, merged most-severe-wins (29, 24 and 30 claims; the write check's "does not see" list Incorrect in all three, research-doc ordering Incorrect in one). First-red short-circuit: critics not dispatched. The health check at 29a913ec failed the record convention's fingerprint (`test/scripts/convention-migrations.bats` 1370, 1373, 1375). Fixed at 3769ac22 and dc7ed0bc; the final pass runs again.
**Pass 8 (final confirming, no red; ambers open):** full branch `1f326f56...07d9ee58`, no `--loop-pass`: code-fact-check k=3 on opus (25, 23 and 28 claims; 0 Incorrect; 1 Stale; Mostly accurate on the coverage wording), then security, performance and API-consistency critics on opus. Health check and hermeticity lint pass at 07d9ee58. Ambers fixed at 3094472c; the final pass runs again to confirm.
**Pass 9 (final confirming, no red; ambers open):** full branch `1f326f56...db8c5f5d`, no `--loop-pass`: code-fact-check k=3 on opus (24, 27 and 26 claims; 0 Incorrect, 0 Stale; Mostly accurate on the does-not-see list), then security, performance and API-consistency critics on opus. Health check and hermeticity lint pass at db8c5f5d. Ambers fixed at 58e5c2aa; the final pass runs again to confirm.
**Pass 10 (final confirming, no red; ambers open):** full branch `1f326f56...acb227ee`, no `--loop-pass`: code-fact-check k=3 on opus (30, 31 and 29 claims; 0 Incorrect, 0 Stale; Mostly accurate on list wording and research D5), then security (2 Medium), performance (no findings) and API-consistency (2 Minor) critics on opus. Health check and hermeticity lint pass at acb227ee. Ambers fixed at eabe5985; the final pass runs again to confirm.
**Pass 11 (final confirming, no red; ambers open):** full branch `1f326f56...9d7ce403`, no `--loop-pass`: code-fact-check k=3 on opus (29, 29 and 20 claims; 0 Incorrect, 0 Stale; Mostly accurate on wording, mostly the research doc), then security (no findings; one hardening idea), performance (no findings) and API-consistency (1 Inconsistent, 3 Minor) critics on opus. Health check and hermeticity lint pass at 9d7ce403. Ambers fixed at the next commit; the final pass runs again to confirm.
**Pass 12 (final confirming, no red; loop closed, conditional):** full branch `1f326f56...de790c91`, no `--loop-pass`: code-fact-check k=3 on opus, merged most-severe-wins (0 Incorrect, 0 Stale; Mostly accurate on the `.git` item and research D3's pass citation), then security (1 Informational), performance (no findings) and API-consistency (2 Minor) critics on opus. Health check and hermeticity lint pass at de790c91. No red; the one open amber (A35) carries an author note, so the loop closes as a conditional pass.
**Considered overrides:** no prior overrides matched this diff.
**Agent reports:** returned as messages; this branch lands only its own review record, so the per-critic and fact-check files are not committed.
**Reviewed:** 2026-12-02 | **Status: 🟡 CONDITIONAL PASS** — 0 red items at de790c91; A33 and A34 confirmed fixed; 1 amber row (A35) ships open with an author note; green rows C29 and C30 open

## 🔴 Must Fix

| # | Finding | Source | Severity | Location | Status |
|---|---|---|---|---|---|
| R1 | "Step 10's entries (settings faults) are never high stakes": step 10 also files `capped-STEM-N` keep-or-drop entries | pass-1 fact-check claims 20, 5b | Incorrect | `skills/dev-cycle/SKILL.md` step 9; research doc | Fixed at 370c184b; confirmed by pass-2 fact-check (27a) |
| R3 | Record-line list made `claims changed: ITEM` a standalone fourth outcome; df7d5b0d's message called it one shape | pass-3 fact-check 14, 17; API 2 | Incorrect | `skills/dev-cycle/SKILL.md` step 9 | Fixed at 4622e198 (three outcomes, pinned) |
| R4 | The write check (`git status --porcelain` in WT) cannot see the readers' folders, ignored paths or the main checkout, yet the residual named only reads and `.git` | pass-5 fact-check k=3 (claims 30, 21, 19) | Incorrect | step 9 | Fixed at dda52dd4 (both checkouts, `--ignored`, before and after; residual names what goes unchecked) |
| R5 | "An answer naming a struck row is read as unrecognized": `--check-answer` reads `[1]`-`[3]` by number with fixed meanings, and an appended `[3]` means done | pass-5 fact-check k=3 (claims 32, 25, 23); API F1 | Incorrect / Inconsistent | step 9 | Fixed at dda52dd4 (no row removed or added; a wrong option gets a gloss) |
| R6 | "This sees writes in both checkouts, ignored paths included": a status listing misses a second edit to an already-changed file (the questions files), files inside a folder git lists as one line, and edits to untracked or ignored files | pass-6 fact-check k=3 (claims 14, 17, 24); security 1 | Incorrect / Medium | step 9; research D3 | Fixed at e2d89a80 (HEADs, listings and sha256 of WT's changed and untracked files; coverage sentence names the rest; probed) |
| R7 | The write check's "does not see" list omitted a second write to a file MAIN_WT already lists (the owner's answer files today) and a branch switch at the same commit | pass-7 fact-check k=3 (fc1 claim 21, fc2 claims 20/8b/28, fc3 claims 19b/9b/27) | Incorrect / Medium | step 9; research D3 | Fixed at 3769ac22 (hash every file either checkout lists; `--branch` status; vanished line counts) |
| R8 | Health check red: the template example line added in dda52dd4 changed step 9's record template, whose migration registry is in `scripts/lib/` (out of scope) | health check at 29a913ec | Incorrect / High | record template | Fixed at 3769ac22 (line removed; grammar stays in step 9's prose; fingerprint matches 8e5db9c25b607a70) |
| R2 | The run folder "lands with the iteration", but land step 1 stages only the cycle's own files and `--check-fix` ok paths, and `--check-fix` skips `docs/working/` | pass-2 fact-check 8b, 25; API 1; security 3 | Incorrect / Inconsistent / Medium | `skills/dev-cycle/SKILL.md` step 9, Rules own-files list | Fixed at df7d5b0d (named among the cycle's own files, .md only; test pin) |

## 🟡 Must Address

| # | Finding | Source | Severity | Location | Status |
|---|---|---|---|---|---|
| A1 | B10 paraphrase; step list missed 1b | pass-1 fact-check 1, 5a | Mostly accurate | research doc | Fixed at 370c184b |
| A2 | `rg` case-sensitive, no input named | pass-1 fact-check (annotation) | Verified (caveat) | step 9 | Fixed at 370c184b |
| A3 | A revision may reword or reorder option rows and loop text that `--check-answer` and loops act on by number | security 1 | Medium | step 9 revision sentence | Fixed at df7d5b0d (rows and loop text frozen; gloss above them; test pin) |
| A4 | Readers get loop-quoted text and tools with no evidence line; Rules list omits step 9 | security 2 | Medium | step 9; Rules first bullet | Fixed at df7d5b0d (readers read-only `Explore`; grader and verifier named in the Rules' list) |
| A5 | "The Rules' first line" cites a rule by position | API 2 | Inconsistent | step 9 | Fixed at df7d5b0d (quotes the line) |
| A6 | Cost modelled as a flat 250k per run; excludes the verifier; "75% more" unsound | performance 1 | Medium | research doc :35, :61, :73 | Fixed at df7d5b0d (lower bound, multi-entry unmeasured; 75% dropped) |
| A7 | No bound on a slow run that blocks the land and dispatch | performance 2 | Medium | step 9 | Fixed at df7d5b0d (30 minutes per subagent, then not run) |
| A8 | Constraints-doc entry reason too narrow; grep matches Q-325, Q-391 unlisted; step list gaps; S7 label; 26 lines not 28 | pass-2 fact-check 27b, 12b, others | Mostly accurate | research doc; step 9 | Fixed at df7d5b0d |
| A9 | Explore readers called read-only but keep Bash | pass-3 security 1; API 6 | Medium | step 9 | Fixed at 4622e198 (stated as no Edit or Write, Bash kept as the residual the after-session write check covers; S1) |
| A10 | The 30-minute bound was per subagent (about 90 minutes in series) and abandoned subagents were not stopped | pass-3 performance 1, 2; security 4 | Medium | step 9 | Fixed at 4622e198 (45 minutes for the whole run; stop by task ID) |
| A11 | Run folder added to the prose own-files list gave the term two meanings and claimed a section-8 check that does not run | pass-3 API 1 | Inconsistent | Rules, land step 1 | Fixed at 4622e198 (staged beside the own files in both staging sentences) |

| A12 | The 45-minute bound had no wakeup or background spawn, so nothing enforced it | pass-4 performance 1 | Medium | step 9 | Fixed at fb6b34ac (background spawn, task IDs, wakeup at 45 minutes) |
| A13 | Write check skipped on abandoned and failed runs; stop not confirmed | pass-4 security 1 | Medium | step 9 | Fixed at fb6b34ac (confirm ended; check on every exit; `writes:` on the record line) |
| A14 | Bash residual called covered; the check only detects writes, reads and `.git` unchecked | pass-4 security 2; fact-check 3, 8 | Medium / Mostly accurate | step 9; research D3 | Fixed at fb6b34ac (stated as detect-only, residual named) |
| A15 | Run folder in the staging sentence but not the write sentence | pass-4 API F1 | Inconsistent | Rules | Fixed at fb6b34ac |
| A16 | The 45-minute wakeup would start the next iteration, never cancelled; bound unenforced | pass-5 performance 1, 2; API F2; fact-check (unverifiable) | Medium / Inconsistent | step 9 | Fixed at dda52dd4 (checked inside the iteration, no wakeup) |
| A17 | `rg` over entry text unspecified, inviting shell interpolation of backtick-dense text | pass-5 security 1 | Medium | step 9 | Fixed at dda52dd4 (Write-tool file, `-- FILE`) |
| A18 | Readers keep web and MCP tools with no evidence line; residual understated | pass-5 security 2; API F5; fact-check (mostly accurate) | Medium / Minor | step 9; research D3 | Fixed at dda52dd4 (full residual stated, disclosed in the findings header) |
| A19 | Reader transcripts staged unscanned; run folder exempt from the check, `post.md` unverified | pass-5 security 3, 4 | Medium | step 9 | Fixed at dda52dd4 (session-file read, sha256 check, files staged by name as listed) |
| A20 | Credential scan only on sessions/ at exit, after the grader quoted them; non-abandon exits did not stop subagents; run folder staged as a directory, symlink `.md` passes | pass-6 security 2, 3, 4 | Medium | step 9 | Fixed at e2d89a80 (scan before grading and of every run-folder file; stop and confirm on every exit; `git ls-files` regular files only) |
| A21 | The 540 s wait had no mechanism the harness allows | pass-6 performance 2; fact-check (unverifiable) | Medium | step 9 | Fixed at e2d89a80 (background `timeout 540` whose exit notifies) |
| A22 | One-group release not among the disclosed shortfalls | pass-6 API F1; fact-check (mostly accurate) | Inconsistent | step 9 | Fixed at e2d89a80 (fourth shortfall) |
| A23 | Reader Bash writes inside the run folder went unrecorded yet landed; the does-not-see list omitted it | pass-8 security F1 | Medium | step 9 | Fixed at 3094472c (orchestrator notes each run-folder file's sha256 as it writes it; others deleted and recorded) |
| A24 | Step 9 overrode reader-testing's "Part A blocks posting" undisclosed, with no record field for an open item | pass-8 API F1 | Inconsistent | step 9 | Fixed at 3094472c (fifth shortfall; gloss; `open:` field; final message) |
| A25 | Orphaned bats comment "The record template shows the suffix." | pass-8 fact-check k=3 (Stale, 3/3) | Stale | bats | Fixed at 3094472c |
| A26 | Coverage wording: untracked folders are hashed, index and new ignored paths are seen, mode-only changes unseen, run folder line; Explore's other missing tools | pass-8 fact-check (Mostly accurate) | Mostly accurate | step 9; research D3 | Fixed at 3094472c |
| A27 | Reader-chosen run-folder file names reached the orchestrator's shell after the snapshot (repo argv rule) | pass-9 security F1 | Medium | step 9 | Fixed at 58e5c2aa (names compared before any shell; static script, argv or NUL-separated) |
| A28 | Write check ended before staging; a late write could land unchecked, undisclosed | pass-9 security F2 | Medium | step 9 | Fixed at 58e5c2aa (kept files re-hashed just before staging; other late writes named as unseen) |
| A29 | Does-not-see list: deletions (missing hash), mode scope, index flags, ignored names in the run folder | pass-9 fact-check k=3 (Mostly accurate) | Mostly accurate | step 9; research D3 | Fixed at 58e5c2aa |
| A30 | Snapshot hashing and the removal's "as argv" option still let a reader-chosen name reach a typed command line | pass-10 security F1 | Medium | step 9 | Fixed at eabe5985 (static scripts read `git ... -z` themselves; "as argv" dropped); a tested `scripts/` helper filed as follow-up in the research doc |
| A31 | Re-hash before staging left a check/add window | pass-10 security F2 | Medium | step 9 | Fixed at eabe5985 (staged blobs checked after staging, before the commit; mismatches unstaged) |
| A32 | Coverage wording (clean tracked edits, mode scope, new run-folder file after the check); research D5 and line 9 | pass-10 fact-check k=3 (Mostly accurate) | Mostly accurate | step 9; research doc | Fixed at eabe5985 |
| A33 | Land step 1 never named the staged-blob check; its order against `### Paths landed` and the record's last write was unstated | pass-11 API F1 | Inconsistent | land step 1; step 9 | Fixed at 6f49122b (land step 1 runs it before listing paths and the record's last write; bats pin); confirmed by pass 12 |
| A34 | Wording: research line 9 (C1 later settled), D3 (ignored names), D5 (`--check-answer` forms); skill's `.git` item (index content is seen) | pass-11 fact-check k=3 (Mostly accurate) | Mostly accurate | research doc; step 9 | Fixed at 6f49122b; confirmed by pass 12 |
| A35 | The `.git` item implies index content is seen, but a new staged blob on an already-listed MM or AM path changes no status line or worktree hash; research D3 cites "passes 1 to 6" where pass 7 also found it | pass-12 fact-check k=3 (Mostly accurate) | Mostly accurate | step 9; research D3 | 🟡 Acknowledged. Author note: narrow residual (a reader must restage a path the owner already has staged and modified, inside the S1 same-uid residual). Tracked follow-up: the tested `scripts/` snapshot-and-removal helper in the research doc's "For the dev cycle" section, which should hash index blobs (`git ls-files -s`) too. Revisit trigger: any reader-test record line with `writes:` other than `none`, or the helper being built |

## 🟢 Consider

| # | Finding | Source | Severity | Location | Status |
|---|---|---|---|---|---|
| C1 | Record line grammar underspecified; tokens and minutes not recorded | API 3; performance 3 | Minor / Low | step 9 | Fixed at df7d5b0d (one literal shape with FOLDER, tokens, minutes) |
| C2 | Run folder slug and date unsourced; same-day collision | API 4 | Minor | step 9 | Fixed at df7d5b0d (`qNNN-YYYY-MM-DD`, `date +%F`, `-2`) |
| C3 | Rules pointer reads as unconditional | API 5; pass-2 fact-check | Minor | Rules | Fixed at df7d5b0d |
| C4 | New citation forms point at the answer and the findings file loosely | API 6 | Informational | step 9 | Fixed at df7d5b0d |
| C5 | Claim-preservation list goes unchecked by a fresh grader, undisclosed | API 7 | Informational | step 9 | Fixed at df7d5b0d (disclosed in the findings header) |
| C9 | Removing an option vs frozen numbering undefined; glosses above frozen rows unlisted; loop text in table cells unnamed | pass-3 fact-check 12; security 2, 3; API 8 | Mostly accurate / Informational / Minor | step 9 | Fixed at 4622e198 |
| C10 | Folder name gave `q-NNN`; `-2` per run, not per collision; step-10 list paraphrased and missed `none-hard`; did-not-run lines carried no cost; `whose briefs` ambiguous | pass-3 API 3, 4, 5, 7, 9; fact-check 11, 15; performance 3 | Minor | step 9; Rules | Fixed at 4622e198 |
| C11 | Explore readers may not match the 250k baseline's conditions | pass-3 performance 4 | Informational | research doc | Fixed at 4622e198 (baseline named as general-purpose readers) |
| C12 | Record grammar: `(or ...)` inside code spans, no no-`;` rule; N and M undefined for abandoned runs; M omitted the orchestrator's time | pass-4 API F2, F3; performance 2, 3; fact-check 14 | Minor / Low | step 9 | Fixed at fb6b34ac |
| C13 | Research doc: section 8 reason wrong; pre-mortem 2 stale; "at least 1M" unsupported | pass-4 fact-check 1b, 5; performance 4 | Incorrect / Stale / Low | research doc | Fixed at fb6b34ac |
| C14 | "own files to the scripts"; an answer naming a struck row | pass-4 API F4; security 4 | Informational | step 9 | Fixed at fb6b34ac |
| C15 | Run-folder files land with no mode or blob check in `cycle_rules` | pass-4 security 3 | Informational | `scripts/build-loop.sh` | Open: gate code, out of this brief's scope; a separate brief with a live-verify trailer |
| C16 | "task ID" vs reader-testing's "agent ID"; Q-278 reader type unverifiable | pass-4 API F5; fact-check 2 | Informational / Unverifiable | step 9; research doc | Open: accepted |
| C17 | Serial releases scale with entries; `did not run (WHY)` vocabulary; template lacked the suffix; N unknown for stopped runs; task vs agent ID | pass-5 performance 3, 6; API F3, F4, F7 | Low / Minor / Informational | step 9; template | Fixed at dda52dd4 |
| C18 | Research doc: `--cycle-diff` "any .md", section 8 "hand-kept list", S8 claim, Q-278 reader type, classifier spellings | pass-5 fact-check (mostly accurate, unverifiable); security 5 | Mostly accurate / Informational | research doc | Fixed at dda52dd4 |
| C19 | Abandoned run discards finished reader sessions; Explore-reader cost unmeasured; run folder named for the first entry | pass-5 performance 4, 5; API F6 | Low / Informational | step 9 | Open: accepted (a few runs a month; record lines measure it) |
| C20 | Record line did not name the test; `?` in a sum; build-loop notifications during the wait; frozen-rows reason; FILE location; `stopped` overloaded; Explore's missing tools; delay wording | pass-6 API F2-F6, F8; fact-check (mostly accurate) | Minor / Informational | step 9; research doc | Fixed at e2d89a80 |
| C21 | Hash fix must not walk MAIN_WT's ignored trees | pass-6 performance 1 | Medium (advisory) | step 9 | Addressed at e2d89a80 (hashes only files WT lists) |
| C22 | reader-testing's tier table not told of multi-entry light runs; finished reader sessions lost on abandon; dispatch waits behind the test; task ID = agent ID unverified | pass-6 API F7; performance 3, 5; fact-check (unverifiable) | Informational / Low | reader-testing; step 9 | Open: accepted (outside this brief's files or measured by the first runs) |
| C23 | Research doc placed the write check after the last revision; `--check-answer` mapping said for stopped entries only; "the record among them"; "none in the last 14 days" boundary | pass-7 fact-check (fc2 claim 10, 23, 16; fc1 claim 6) | Medium / Minor | step 9; research doc | Fixed at 3769ac22 and dc7ed0bc |
| C24 | MAIN_WT changes attributed to readers; `unchecked` vs `not checked: WHY`; TEST single-valued; run totals per line; D3's two shortfalls; status taking the index lock; unbounded MAIN_WT hash list | pass-8 security F2; API F2-F6; performance F1, F2 | Minor / Low / Informational | step 9; research doc | Fixed at 3094472c, except the hash-list bound (performance F2: accepted, 27 files today) |
| C25 | Staging named "the files the check listed" (deleted ones included); comma lists collided with `abandoned` and the next label; research TEST values; --check-answer reason scope | pass-9 API F1-F4 | Minor / Informational | step 9; research doc | Fixed at 58e5c2aa |
| C26 | Orchestrator's own reads not in N; abandon rate not aggregated across records | pass-9 performance F1, F2 | Informational | step 9 | Open: accepted, the first real runs measure both |
| C27 | `not checked: WHY` case; orchestrator's own later run-folder writes (findings.md revision brief) lacked a re-note rule | pass-10 API F1, F2 | Minor | step 9 | Fixed at eabe5985 |
| C28 | Blob-check mismatch kept on disk; rewritten entries lacked a record line; `not run` lacked FOLDER; staged paths beyond noted names unchecked | pass-11 API F2-F4; security hardening idea | Minor / advisory | step 9 | Fixed at 6f49122b |
| C29 | Who runs the unstage-and-delete of an extra staged path is unstated, so an unnoted (reader-chosen) name could be typed into a command line; land step 1's "the reader-test run folder" vs step 9's "by name" | pass-12 security F1 | Informational | step 9; land step 1 | Open: accepted for this unit (gives nothing beyond the S1 same-uid residual); one-clause fix folded into the `scripts/` helper follow-up, where the static script does the unstage and delete |
| C30 | "Graded ... unsettled" is not a reader-testing grade (*pending reader*); PATHS does not say how a path with `;`, `,` or a newline is written (git's C-quoted form would match `### Paths landed`) | pass-12 API F1, F2 | Minor | step 9 | Open: accepted for this unit; C1's example fixes the misread intent, and the first real record line with a non-`none` PATHS is the revisit trigger |
| C6 | Staged continuations grow input tokens faster than linearly | performance 4 | Low | step 9 | Open: folded into A6's "unmeasured" caveat; no change |
| C7 | Each run adds a run folder (~112K) | performance 5 | Informational | step 9 | Open: accepted |
| C8 | Keyword grep misses are silent (advisory) | security 4 | Informational | step 9 | Open: accepted; record line states each verdict |

## ↩️ Considered Overrides

No prior overrides matched this diff.

## ✅ Confirmed Good

None yet (✅ rows are terminal-pass output).

## ⏭️ Skipped Core Critics

Pass 1 only: security, performance and API-consistency critics, loop-pass short-circuit (behavioral red confirmed). Pass 2 ran all three.

## 🧩 Composition check

Pass 7: cluster at the write check's coverage sentence again (third pass): fixed by widening the check, not only the sentence. Pass 6: cluster at the write-check sentences (fact-check k=3, security 1-4, performance 1): distinct defects of one mechanism, rewritten together (R6, A20). Pass 5: cluster at step 9's write-check sentence (fact-check k=3, security 3, 4): distinct defects (coverage, transcript content, post.md), each fixed (R4, A19). Pass 4: cluster at step 9's bound and exit sentences (performance 1, security 1): distinct defects, the wakeup and the write check, each fixed (A12, A13). Pass 3: cluster at step 9's bound sentence (performance 1, 2; security 4): distinct defects, each with its own fix (A10). Pass 2: cluster at `skills/dev-cycle/SKILL.md:1140-1141` (fact-check 8b, API 1, security 3, performance 5): distinct defects — all state the same complete mechanism (R2), nothing composed.
