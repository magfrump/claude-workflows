Commit: 2b75de53
Fact-check runs: 1, 1
# Code Review Rubric

**Scope:** feat/git-exec-state-answer-filter. Loop pass 2 (iteration 2 of 3): `c74f03ff..HEAD` at 2b75de53, the fix round after pass 1 (partial scope, labelled; k=1; delivery mode: one shared file with the diff, enclosing files by self-read). Loop pass 1: `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at c74f03ff (full branch, k=1, self-read) | **Reviewed:** 2026-12-15 | **Status: 🟡 CONDITIONAL PASS** — 8 amber item(s) awaiting resolution or justification

Pass 1 artifacts: `code-fact-check-report-2026-12-15-git-exec-state-answer-filter-p1.md` (54 claims: 41 Verified, 8 Mostly accurate, 2 Stale, 3 Incorrect), and `security-review-`, `performance-review-`, `api-consistency-review-`, `architecture-review-`, `tech-debt-triage-review-2026-12-15-git-exec-state-answer-filter-p1.md`, all in this directory. Stage 2.5 did not run (loop pass): the critics' routed endorsement claims are pending execution verification.

Pass 2 artifacts: `code-fact-check-report-2026-12-15-git-exec-state-answer-filter-p2.md` (66 claims: 51 Verified, 12 Mostly accurate, 2 Stale, 0 Incorrect, 1 Unverifiable; none behavioural), and `security-review-`, `performance-review-`, `api-consistency-review-`, `architecture-review-2026-12-15-git-exec-state-answer-filter-p2.md`. Tech-debt triage and test-strategy were not triggered on this delta (8 files, about 130 lines, tests changed with the code). Stage 2.5 did not run (loop pass): security's three routed endorsement claims and performance's two submitted claims are pending execution verification. Pass 2 rows are A13 to A20 and C16 to C20; every pass 1 Fixed row the fact-check re-read (A1 to A12, C1, C2, C6) holds as its note says, with A1 and A6 narrowed by A13, A14 and A18 below.

---

## ⤴️ Carried forward

This branch replaces `feat/git-exec-state-accept-rule` (6df3f0f4) and carries its rubrics. From `docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md`:

| Prior ID | Tier | Now | Reason |
|---|---|---|---|
| R3 | 🔴 | Fixed | 6c96f1b8 removed the rule's own reading of the entry and of history; the baseline is written only on `check_answer`'s `keep ID`. Pass 1 fact-check claims 8, 32 and 48 (executed: the four R3 corpus cases, a widening mutation) |
| A20 | 🟡 | Fixed | f9b1bac7 rewrote the skill's 7c lines; what pass 1 finds in the new text is A1, A2, A4 and C2 here |
| A21 | 🟡 | Fixed | 6c96f1b8 removed the row 17 to 19 wording globs |
| A22 | 🟡 | Fixed | 6c96f1b8 removed GES_ENTRY_AWK, the copy of the entry grammar |
| A23 | 🟡 | Fixed | 6c96f1b8 rewrote the header and comments that described the added-lines rule; the new text's one overstatement is A4 here |
| A24 | 🟡 | Fixed | 6c96f1b8 removed `ges_names` |

From `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md`:

| Prior ID | Tier | Now | Reason |
|---|---|---|---|
| A19 | 🟡 | Fixed | 6c96f1b8: no text of the entry is parsed by the rule any more; every A19 shape is a corpus case (`test/scripts/git-exec-state.bats`, the differential test) and writes only when `--check-answer` prints keep. What the answer grammar itself accepts beside an accept word is A1 here |
| A20 | 🟡 | Fixed | 6c96f1b8 and 74f620c3 replaced the lines it names (the lib comment, research section 8, the skill's 7c line) |

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red items.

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
| A1 | An owner's objection beside or after an accept word writes the baseline, and f9b1bac7's skill text dropped the carried condition that the cycle close a 7c file answer only on an exact `Q-NNN: [1]` or `Q-NNN: keep`. Executed: an open entry with the file line `Q-001: [1], but revert the hooksPath change first` reads `keep Q-001 from ...`; after the step-7 close the skill prescribes, `baseline written:`. An entry answered `[1]` then a file line `Q-001: no wait, revert it instead` reads `keep Q-001` (row 22) and writes. Section 7c then prints "unchanged" for the change the owner objected to. `docs/working/research-2026-12-07-git-exec-state-c2.md:211` still says the exact-line close exists. `skills/dev-cycle/SKILL.md:447`; `scripts/lib/git-exec-state.sh:127-129`. Fix: restore the exact-line close in the skill, or file 7c entries as `you: judgment` with `[1] accept` / `[2] revert` so an objection has an option word the reader honours; correct `:211` and say in section 9 which narrowing remains. | Security (approval) | Medium | security 1 (executed); fact-check escalation | for-author | — | ✅ Fixed b1c37eac, 7397ff0e | Fixed the reviewer's second way: 7c entries are filed as `you: judgment` with `[1] accept` and `[2] not accepted`, so an objection has an option word the reader honours, and one skill sentence has the cycle leave open, and quote, any answer that says more than its option. `:211` is marked as replaced, and section 9 ("the entry's route") says which narrowing holds. A leading `[1]` with text after it still reads keep to the reader, as for a merge entry; revisit trigger (section 9): a 7c baseline is ever written while the owner's line held words beyond the option. |
| A2 | 7c entries are filed as `you: fyi`, whose documented answer is `seen` (`scripts/questions.sh:186`: "Answer `seen`"), and `seen` now declines; the skill then routes `declined:` to "revert the change, or file the owner's explanation", so an acknowledgement sends the cycle toward a revert. Only a line of body prose bridges the two contracts. `skills/dev-cycle/SKILL.md:446`; `scripts/lib/git-exec-state.sh:118,131`. Fix: file 7c entries as `you: judgment` with `[1] accept` / `[2] revert`, and say what a declined `seen` gets. | API contract | Coupling; Inconsistent | architecture 1; api-consistency F2 | for-author | — | ✅ Fixed b1c37eac, 7397ff0e | The entry is `you: judgment` with two options; `declined:` on any reading but `drop` now says: revert nothing, quote the answer, ask again. The decline line no longer says "revert or explain". Design: research-2026-12-07 section 9, "the entry's route" (it reverses the route Q-434 passed over, and says why and how to go back). |
| A3 | An open entry whose answers-file line reads `seen` or `[2]` (`unrecognized Q-001 from PATH:LINE`, `drop ... from`) gets "refuse baseline: ... an answers file answers it, and the cycle closes the entry first", but the cycle never closes an `unrecognized` file answer (`skills/dev-cycle/SKILL.md:1008-1013`), so the same refusal returns every iteration as an agent work item that cannot clear, and the owner is never told the `seen` did not count. The corpus covers only a file `[1]`. `scripts/lib/git-exec-state.sh:134-137`. Fix: branch on `answer_word`'s word; add the two corpus cases; have the skill name a file `seen` in the final message. | API contract | Inconsistent | api-consistency F1 (executed) | for-author | — | ✅ Fixed b1c37eac | `ges_baseline` branches on `answer_word`'s word: an option says the cycle closes the entry first, a line that picks no option says the entry stays open, each with the file and line; two corpus cases; the skill puts the second in the final message, not on the work list. |
| A4 | "It is build-loop.sh's approval(): check_answer's printed line compared whole" overstates the match: `approval()` runs `answer_word` first (`scripts/build-loop.sh:1996-2000`) and accepts `keep ID from PATH:LINE` for an open entry, which `ges_baseline` refuses. A maintainer who unifies the two on the comment's word would let an open entry write. Same wording at `skills/dev-cycle/SKILL.md:447` ("`--approved`'s check"), research-2026-12-07 `:241`, research-2026-12-15 `:17`, `:31`. `scripts/lib/git-exec-state.sh:115-117`. Fix: "approval()'s pattern without its answers-file acceptance". | Docs (contract) | Incorrect (medium, comment); Mostly accurate; Minor; Informational | fact-check 33, 42, 9, 16; api-consistency F3; security 4; tech-debt D1 | for-author | — | ✅ Fixed b1c37eac, 7397ff0e | The lib comment, the skill line and both research docs now say approval()'s pattern without its answers-file acceptance. |
| A5 | The rule refuses open entries only through an unstated property of `check_answer`'s output: a bare `keep ID` means the entry is closed, and ` from PATH:LINE` appears exactly when it is open (row 21, `scripts/lib/dev-cycle-read.sh:1486`). If row 21 ever printed bare, 7c would accept an answers-file answer to an open entry and the differential test (writes implies keep) would still pass; one case (`test/scripts/git-exec-state.bats:202`) would catch it. Fix: state the dependency in `check_answer`'s contract and pin row 21 to that case. `scripts/lib/git-exec-state.sh:128-137` | Architecture | Coupling | architecture 2 | for-author | — | ✅ Fixed b1c37eac | `check_answer`'s contract states that a line ends ` from PATH:LINE` exactly when the entry is open and that `ges_baseline` relies on it; three corpus cases (a file `seen`, `[2]`, `[1]` on an open entry) hold the refusal and its wording. |
| A6 | The digest lib sources a launcher tool, so each file the scan sources must be listed in three places that move together: `ges_load` (`scripts/lib/git-exec-state.sh:13-21`), `devcontainer-config/install.sh:510-512` and GATE_CODE (`scripts/lib/dev-cycle-read.sh:1064`). Fix: document the scan's consumers in its header; drive the lists from one list or one test. | Architecture | Coupling | architecture 3 | for-author | — | ✅ Fixed b1c37eac | A test ties the three lists: each file the scan sources must be checked by `ges_load`, staged by `install.sh` and matched by GATE_CODE (`test/scripts/git-exec-state.bats`, "the scan and each file it sources ..."). The scan's own header is left alone (a host tool); the test's messages name the three places. |
| A7 | GES_PERL copies the scan's worktree-layout rule and parses the scan's attribute text (`file MODE`, `link -> T KIND`); no test pins those formats, so a scan change would give loud false `changed:` lines or stop link-target hashing. `scripts/lib/git-exec-state.sh:25-28,39-45,53-54`. Fix: have tag mode emit the standard-worktree decision, or add a test that pins the formats GES_PERL parses. | Architecture | Coupling | architecture 4; tech-debt D4 | for-author | — | 🟡 Acknowledged | Override-log row of 2026-12-15 (`feat/git-exec-state-answer-filter`, A7). The reviewer's fallback is done: the formats GES_PERL parses are held by the loop-worktrees test and a new link-target assertion in the first-run test. The shared layout rule stands. Revisit trigger: the next edit to `scan_std_worktrees` or to the tag-mode record fields. |
| A8 | Section 7c takes about 85 to 90% of the digest's time on the real checkout (sections 1 to 7b: 1.4 s; 7c: 7 to 9 s warm, 19.75 s on a cold cache), almost all in the scan's walk over 77 `.git` entries at 70 to 90 ms each; every new worktree or cloned repo adds about 0.1 s per digest, and nothing shows the growth. `scripts/dev-cycle.sh:812`; `scripts/lib/git-exec-state.sh:64-67`; `devcontainer-config/cc-exit-scan.sh:1044`. Fix: print the section's elapsed seconds or note the cost in the header. | Performance | Medium | performance 1 (measured) | for-author | 2026-09-27 `integrate/q076` Defer (scan cost grows with embedded repos; "revisit if a real checkout exceeds ~10 s per snapshot"): see Considered Overrides | ✅ Fixed b1c37eac | The digest prints `Section 7c took N s.` after the section, with a comment giving the per-repository cost. The cost itself is the scan's; the research doc's "For the dev cycle" hands the roadmap the measured numbers and the cut the reviewer names. Revisit trigger: the printed time passes 30 s on the owner's checkout. |
| A9 | The research doc's failure-modes table says the `*)` arm "refuses, naming the line"; it prints only the ID (`scripts/lib/git-exec-state.sh:135`), so a reader diagnosing an unknown `--check-answer` shape will not find the line in the refusal. `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:88` | Docs | Incorrect (high, doc only) | fact-check 19 | for-author | — | ✅ Fixed 7397ff0e | The table now says the arm names the ID and that the line has no known shape. |
| A10 | Research-doc statements about the code that are short of exact: research-2026-12-07 `:227` restates when `check_answer` prints keep without its skip rows (row 20 and the rest); `:300` "41 ... have an objection-shaped line" is the shapes loop's count, and 42 to 44 writing cases carry objection text; research-2026-12-15 `:87` places the `changed again` case in the corpus (it is in the baseline-mode test). | Docs | Mostly accurate | fact-check 7, 12b, 20 | for-author | — | ✅ Fixed 7397ff0e | `:227` names the skip rows; the count sentence gives 44 with its three sources and the two added cases; the `changed again` case is placed in the baseline-mode test. |
| A11 | The decline line "(only [1], 1 or keep accept; seen does not)" claims a complete list; `- Q-001: Keep.` and `**Answer:** [1]` also write. It is runtime text the cycle relays to the owner. `scripts/lib/git-exec-state.sh:131` | API contract | Mostly accurate; Informational | fact-check 38; api-consistency F7 | for-author | — | ✅ Fixed b1c37eac | "an answer that leads with [1], 1 or keep accepts; seen or prose picks no option". |
| A12 | Test title "the baseline mode refuses unless the entry's heading pins the current hash": another hash prints `changed again:`, not a refusal, and the title omits what else the test checks. `test/scripts/git-exec-state.bats:219` | Tests | Mostly accurate | fact-check 49 | for-author | — | ✅ Fixed b1c37eac | Retitled: "writes only under a heading that pins the current hash (another heading refuses, another hash is changed again) and writes only its own file; ...". |
| A13 | A caveated accept in an answers file still reaches the baseline, and this round's own text steers the close. `--check-answer` prints `keep Q-NNN from PATH:LINE` for `Q-001: [1], but revert the hooksPath change first` as for `Q-001: [1]`; the skill gives that printed line as its example of "an option alone" and never says to read PATH:LINE; and the new refusal says "and the cycle closes the entry first" for it. Executed by security: refusal, then after the described close `baseline written`. A file `done` gets the same promise while the skill's close list names only keep and drop, so the OPEN branch waits on it with no final-message line. `scripts/lib/git-exec-state.sh:141` (`"keep $1"\|"drop $1"\|"done $1") ges_refuse "$b: an answers file answers it (...), and the cycle closes the entry first"`), `skills/dev-cycle/SKILL.md:447` | Security / API | Medium; Inconsistent; Mostly accurate | security 1, api-consistency F1, fact-check 49 | for-author | — | 🟡 Open | — |
| A14 | A prose retraction in an answers file after a recorded `[1]` still writes the baseline: the entry reads `keep` (row 22: an unrecognized file line cannot change a recorded option), and on an ANSWERED entry the cycle runs the mode without reading answers files; the close and the baseline run are an iteration apart. Executed: recorded `[1]`, then file line `Q-001: no, revert it`, `baseline written`. A residual the research doc records; the skill's new sentence does not reach it. `scripts/lib/dev-cycle-read.sh:1365`, `skills/dev-cycle/SKILL.md:446` | Security | Medium | security 2 | for-orchestrator-synthesis | — | 🟡 Open | — |
| A15 | The skill routes on words inside the mode's messages (`declined:` "with `drop`" against "any other reading"; a `refuse baseline:` line "that says an answers file line picks no option"), while the usage line declares only the four prefixes and the corpus asserts only `"declined: "*`. A reworded decline line breaks no test and sends an owner's `[2]` to the re-ask arm. `skills/dev-cycle/SKILL.md:447`, `scripts/lib/git-exec-state.sh:134`, `scripts/dev-cycle.sh:93`, `test/scripts/git-exec-state.bats:57` | Architecture | Coupling | architecture 1 | for-author | — | 🟡 Open | — |
| A16 | The option rule is restated as "leads with [1], 1 or keep accepts" in the decline line, the picks-no-option refusal, the lib comment ("its leading option, whatever text follows it") and three places of the skill line; `1 yes` and `keep it` read `unrecognized` (a bare word needs the end, punctuation or a dash after it), and the refusal prints the hint for exactly such a line. The lib's messages also predict what the cycle will do. Fails safe. `scripts/lib/git-exec-state.sh:120-121,134,142`, `skills/dev-cycle/SKILL.md:447`; the one precise statement is `scripts/lib/dev-cycle-read.sh:1155-1156` | Documentation / API | Mostly accurate; Minor; Informational | fact-check 45, 47, 50b, 55; api-consistency F2; architecture 2; security 3 | for-author | — | 🟡 Open | — |
| A17 | The new contract line says a line ends ` from PATH:LINE` "exactly when the entry is open"; only one direction holds (an open entry with no file line prints `open ID`). `ges_baseline` needs only the true direction and the second sentence. The pin column of rows 21 and 22 still names only this file's own tests. `scripts/lib/dev-cycle-read.sh:1364,1368-1371` | Documentation | Mostly accurate; Minor | fact-check 39, api-consistency F5, architecture 4 | for-author | — | 🟡 Open | — |
| A18 | The tie test (pass 1's A6) passes when `ges_load` stops checking the scan itself: its `grep -B1 -A3 '^ges_load()'` window takes in the `GES_SCAN=` definition, which supplies `/cc-exit-scan.sh`. Mutants run by the fact-check: scan dropped from `ges_load` passes, the other four fail. The `sed` that lists sourced files matches one line shape only. `test/scripts/git-exec-state.bats:255-264` | Tests | Mostly accurate; Minor; Informational | fact-check 61, architecture 3, security 4 | for-automated-gate | — | 🟡 Open | — |
| A19 | "close it as step 7 closes a file answer": step 7's close is conditioned on the ID going on a brief's `Applied:` line, which a 7c entry never has; and the `declined:` gloss "(an entry closed on `seen` or prose)" omits `done` and an entry with no answer line. `skills/dev-cycle/SKILL.md:447,1008-1011` | Documentation | Mostly accurate; Minor | fact-check 56, 58; api-consistency F4 | for-author | — | 🟡 Open | — |
| A20 | Research docs: the unit doc's live "For the dev cycle" bullet still says "file the `you: fyi` entry" (`docs/working/research-2026-12-07-git-exec-state-c2.md:133`, Stale; section 8's `:210` too, which is history); "44 of the 64 carry objection text" where five of the shapes carry `seen` or another question's line (`:313`); "Two revisit triggers" where this loop's rows carry five (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:116`) | Documentation | Stale; Mostly accurate | fact-check 20, 27, 35; api-consistency F3 | for-author | — | 🟡 Open | — |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The loop's own research doc: "three awk programs" names four and "five functions" were seven (`research-2026-12-15-...:14`); `check_answer` is at `dev-cycle-read.sh:1414`, not `:1419` (`:15`); test numbers drifted (`:23`, `:27`: now tests 9 to 11 and 8). `research-2026-12-09-git-exec-state-accept-rule.md` has no line saying it is superseded. Name tests instead of numbering them. | fact-check 14, 15, 17; tech-debt D6 | Incorrect (doc count); Stale | for-author | — | ✅ Fixed 7397ff0e |
| C2 | The skill's "OPEN: wait for its answer" stops an agent before the next paragraph, which has the cycle act on an open entry a file answers. `skills/dev-cycle/SKILL.md:446-447` | api-consistency F4 | Minor | for-author | — | ✅ Fixed b1c37eac |
| C3 | The one writing mode of `dev-cycle.sh` is named as a noun (`--git-exec-baseline`) among `--check-*` read modes; `build-loop.sh`'s writers are verbs. Optional: a verb name or a "(writes)" marker in the usage line. `scripts/dev-cycle.sh:15,146-147` | api-consistency F5 | Minor | for-author | — | Won't-Fix (override-log row of 2026-12-15; the usage line now marks the mode as the one that writes) |
| C4 | The heading pins 16 hex digits where `merge-STEM-SHA12` pins 12; justified (a sha256 prefix, and the digest prints the exact heading). No change asked. `scripts/lib/git-exec-state.sh:83,139` | api-consistency F6 | Informational | for-orchestrator-synthesis | — | 🟢 Acknowledged (no change asked) |
| C5 | Each config value is shown as the first 16 hex digits of an unsalted SHA-256, and the entry that quotes the records is committed: a dictionary oracle for a low-entropy secret (a proxy password). Low while the repo is not published. Fix: a per-repo salt beside the baseline, or keep values out of the entry. `scripts/lib/git-exec-state.sh:33,51,57` | security 3 | Low | for-author | — | Deferred (override-log row of 2026-12-15; revisit before the repo or its questions files are published) |
| C6 | The owner accepts a listing of hashes cut at 50 lines while the pin accepts the whole state; for a key flagged "can run a program" the entry does not show what would run. Fix: the entry body tells the owner how to read a flagged key's value on the host. `scripts/lib/git-exec-state.sh:79,104` | security 2 | Informational | for-author | — | ✅ Fixed b1c37eac: the skill has the entry body say how to read a flagged key on the host |
| C7 | Any same-uid session can write `cw-git-exec-state` directly; only a hostile loop would (out of scope, constraints S1). `scripts/lib/git-exec-state.sh:145-146` | security 5 | Informational | for-orchestrator-synthesis | — | 🟢 Acknowledged (out of scope, constraints S1) |
| C8 | Untested candidates: a silent short write by awk on a full TMPDIR in `ges_split` could cut both files alike and print "unchanged" (`scripts/lib/git-exec-state.sh:73-77`); a token in an existing made-local remote path without `@` prints raw (`:55,58`); git's own error text reaching `GES_WHY` is not checked for query-string tokens (`:66`). | security (untested bypass candidates) | Informational | for-author | — | Deferred (override-log row of 2026-12-15; the first candidate was checked: mawk exits 2 on a failed write or close, which prints NOT checked) |
| C9 | The differential test takes 47 to 52 s of the file's about 90 s (0.41 s per case; 66 of the 114 cases are the 22 objection shapes in 3 placements), a serial floor for a parallel suite run; the file carries `# @category fast` as its siblings do. Options: its own `.bats` file, or one placement per shape. `test/scripts/git-exec-state.bats:2,144-207` | performance 2; tech-debt D3, D7 | Low | for-author | — | Deferred (override-log row of 2026-12-15) |
| C10 | `ges_recorded` reads every cycle record oldest first on each digest (0.13 s over 40 records, growing by one per cycle). `scripts/lib/git-exec-state.sh:112` | performance 3 | Informational | for-author | — | Deferred (override-log row of 2026-12-15) |
| C11 | A digest interrupted inside section 7c leaves `ges_run`'s temp directory behind (a few tens of KB); the script's exit traps do not cover it. `scripts/lib/git-exec-state.sh:151` | performance 4 (speculative) | Informational | for-author | — | Won't-Fix (override-log row of 2026-12-15) |
| C12 | `approval()` and `ges_baseline` repeat one pattern (in-shell `check_answer` to a file, a case on the line, the heading compared); two callers with different accept policies is the right number now. At a third caller, give the reader lib one helper that sets the line and the heading. `scripts/build-loop.sh:1990-2009`; `scripts/lib/git-exec-state.sh:124-141` | architecture 5; tech-debt D2 | Informational | for-author | 2026-10-10 `feat/build-loop-u3a3` Defer (approval reads the answer back from a temp file): see Considered Overrides | 🟢 Acknowledged (no change asked; revisit trigger: a third caller of the pattern) |
| C13 | One file holds the state measurement and the acceptance policy; acceptable at 152 lines, with a clean one-way seam. `scripts/lib/git-exec-state.sh:113` | architecture 6 | Informational | for-orchestrator-synthesis | — | 🟢 Acknowledged (no change asked) |
| C14 | 11 of the lib's 152 lines exceed 160 characters, and `A && B || C` chains run under a file-wide SC2015 disable; every chain read has the intended C arm. `scripts/lib/git-exec-state.sh:2,13,17,135-136,145` | tech-debt D5 | — | for-author | — | 🟢 Acknowledged (the critic: carry intentionally; revisit trigger: a second author edits the lib) |
| C15 | Scope gaps the fact-check named on Verified claims: the core property rests on one in-process `check_answer` call and says nothing about a separate `--check-answer` process if main moves between runs (claim 32); the reads-run-nothing test plants hooks, fsmonitor and a filter but not `core.sshCommand` (claim 29); `install.sh`'s staging was read, not run on a host (claims 3, 6). | fact-check (scope lines) | — | for-orchestrator-synthesis | — | 🟢 Acknowledged (scope gaps of Verified claims, for the final pass to re-check) |
| C16 | This loop's own override-log rows: the C11 row cites `git-exec-state.sh:151`, now `ges_baseline`'s mktemp (`ges_run` is `:156-158`); the C8 row says "the third candidate" where the rubric says the first; the C9 row's trigger "the corpus passes 150 cases" has no counter (only writes are counted, `test/scripts/git-exec-state.bats:214`); the C10 row's second clause cannot be seen from one integer of seconds. `docs/reviews/override-log.md` (rows of 2026-12-15, this branch) | fact-check 19a (Stale), 17b; performance 2, 3 | Informational | for-author | 2026-12-15 rows C8 to C11: under review here | 🟢 Open |
| C17 | The 7c entry's route changed from `you: fyi` (the 2026-12-07 brief's criterion 6; the owner's Q-434 [2] over [3]) to `you: judgment` without an owner question; pass 1's F2 recommended escalating it. The merge entry should name the change with the fyi route as its own option. `skills/dev-cycle/SKILL.md:446` | api-consistency F3 | Minor | for-orchestrator-synthesis | — | 🟢 Open |
| C18 | A conflict skip on a 7c entry (the owner's later file `[2]` against a recorded `[1]`) reaches the cycle as a `refuse baseline:` line and goes to "one agent work item", where step 7 sends a skip to the record and the final message; the route design counts that refusal as part of how `[2]` is honoured. `skills/dev-cycle/SKILL.md:447,1023-1024` | api-consistency F7 | Minor | for-author | — | 🟢 Open |
| C19 | The timing line: A8's "30 s" revisit trigger lives only in a rubric cell, nothing records the printed time, and it differs from the 2026-09-27 row's ~10 s without a reason; the digest's comment carries the scan's cost model and the lib's `ges_tail` comment describes what its caller prints; it is the digest's first per-section timing line (no consumer affected; not printed when the lib is missing). `scripts/dev-cycle.sh:812-814`, `scripts/lib/git-exec-state.sh:81` | performance 1 (Low), architecture 5, api-consistency F6 | Low | for-author | `integrate/q076` 2026-09-27 (scan cost, Defer): its trigger is the one to keep | 🟢 Open |
| C20 | Scope caveats the fact-check and security named on Verified claims: a key whose subsection is hashed in the listing (`url.#...`) cannot be named for `git config --show-origin --get-all KEY`; a two-line `--check-answer` output would print a two-line refusal from the `*)` arm (no reachable branch prints one); the mawk exit code holds for mawk 1.3.4; "the handoff marker says how to go back" (b1c37eac's Notes) cannot be checked until the marker exists. `skills/dev-cycle/SKILL.md:446`, `scripts/lib/git-exec-state.sh:137-143` | fact-check 15, 51, 17a, 62b (Unverifiable) | — | for-orchestrator-synthesis | — | 🟢 Open |

---

## ↩️ Considered Overrides

Rows lifted from `docs/reviews/override-log.md` that matched the current diff per the
Step 3.5 scan. Each row records how the current run treated the prior call.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `integrate/q076` / 2026-09-27 | Scan cost grows with embedded repos and hooks (~29 ms each), `devcontainer-config/cc-exit-scan.sh` (performance 3, 4) | 🟢 Consider → Defer (documented limit) | "Fail-closed by design; numbers are in the guide. Revisit if a real checkout exceeds ~10 s per snapshot." | Departed from: this unit runs that scan on every digest, and the performance critic measured 7 to 9 s warm and 19.75 s cold on the real checkout, at or past the row's own trigger. Raised as A8. |
| `integrate/q076` / 2026-09-27 | The scan reads `commondir`'s first line itself instead of via cc-gitdir.sh (architecture 2 remainder) | 🟡 Must-Address → Acknowledged | "fold into cc-gitdir.sh at the next scan change" | Not applicable: this unit's scan change is tag mode only, and no critic re-raised it. |
| `integrate/q076` / 2026-09-27 | A bare-layout repository in a directory not named `.git` is not walked (fact-check r3 C10a) | 🟢 Consider → Defer (documented limit) | "the scan is a tripwire, cc-push is the safe path" | Inherited: 7c takes the scan's walk as it is; not re-flagged. |
| `feat/build-loop-u3a3` / 2026-10-10 | `approval` reads `check_answer`'s result back from `$GATE_TMP/answer`, so a same-uid writer racing that file can turn an open entry into `keep` (final security 1) | 🟢 Consider (Informational) → Defer (routed) | "The R8 race class ... a same-uid writer can move main directly" | Inherited: `ges_baseline` reads `$2/answer` back the same way, inside `ges_run`'s private `mktemp -d`; the security critic cleared the temp files and did not re-raise it. Noted on C12. |
| `fix/q439-hermetic-git` / 2026-12-08 | No test models a global `core.hooksPath` outside the checkout; none sets `GIT_CONFIG_SYSTEM` (security I1, I2) | 🟢 Consider → Defer | "Coverage gaps the branch did not open" | Not applicable to this diff's tests; C15 names the nearest gap (no `core.sshCommand` plant). |
| `feat/git-exec-state-answer-filter` / 2026-12-15 | This loop's seven rows (A7, C3, C5, C8 to C11) | as each row says | as each row says | Pass 2: the fact-check and performance read them as claims (C16 here); architecture and security hold A7's, C5's and C11's dispositions |

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.
Every row carries `Evidence` and has passed the Confirmed-Good cross-check — see
[Confirmed Good is a claim, not an output](#confirmed-good-is-a-claim-not-an-output).

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|

No rows on a loop pass: Confirmed Good rows are the final confirming pass's output, after its Stage 2.5 run.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

Multi-source co-located clusters found by the Fragment-Composition cross-check, with
the forced question's disposition for each.

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/lib/git-exec-state.sh:113-137` | fact-check 33, 38; security 4; api-consistency F1, F3, F7; architecture 2; tech-debt D1 | distinct defects: the comment's overstated parity (A4), the unstated suffix dependency (A5), the refusal wording for a file `seen` (A3) and the decline line's list (A11) each state their own mechanism and fix |
| 2 | `skills/dev-cycle/SKILL.md:446-447` | security 1; api-consistency F2, F4; architecture 1; fact-check 42 | distinct defects with one shared fix that a fragment already states: security 1 names the `you: judgment` route as its alternative fix, which is also A2's fix; nothing is implied only by the conjunction |
| 3 | `scripts/lib/git-exec-state.sh:25-58` | architecture 4; tech-debt D4; security 3 | distinct defects: the copied layout rule (A7) and the unsalted hash (C5) share only the perl program |
| 4 | `test/scripts/git-exec-state.bats:144-219` | performance 2; tech-debt D3; fact-check 49, 20 | distinct defects: run time (C9) and a title's wording (A12) |
| 5 (pass 2) | `scripts/lib/git-exec-state.sh:134-142`, `skills/dev-cycle/SKILL.md:447` | security 1, 3; api-consistency F1, F2; architecture 1, 2; fact-check 47, 49, 50b | distinct defects with a shared fix one fragment already states: architecture 2 says the lib should state facts and leave the option rule and the cycle's action to their one source, which covers A13's promise and A16's restatement; A15 (the skill reading words in the messages) is its own coupling |
| 6 (pass 2) | `test/scripts/git-exec-state.bats:255-264` | fact-check 61; architecture 3; security 4 | distinct defects: one finding from three sources (A18), nothing implied only by the conjunction |
| 7 (pass 2) | `scripts/lib/dev-cycle-read.sh:1364-1371` | fact-check 39; api-consistency F5; architecture 4 | distinct defects: one finding from three sources (A17) |
| 8 (pass 2) | `skills/dev-cycle/SKILL.md:446-447` | security 2; api-consistency F3, F4, F7; fact-check 55, 56, 58 | distinct defects: the retraction residual (A14), the borrowed close (A19), the conflict-skip route (C18) and the unasked route change (C17) share only the two lines |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
