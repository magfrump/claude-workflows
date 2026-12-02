Commit: dd9cf13e
Fact-check runs: 1, 1, 3

# Code Review Rubric

**Scope:** three merges already on main, read at this branch: 3422221b (`feat/answers-file-route`), b62a25c2 (`fix/head-readers-set-e`) and f68df711 (`fix/board-weekly-future-date`, its cycle half); board files excluded | **Reviewed:** 2026-12-02 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

This is the review-fix loop these units skipped (the owner's answer Q-384: "[1] and run full review-fix-loops on the changes that skipped it"). Every pass is a run of the code-review skill.

Passes so far:

- **Pass 1** (`--loop-pass`, reviewed 8536e350): one fact-check run (29 claims: 21 Verified, 7 Mostly accurate, 1 Incorrect) and five critics (security, performance, api-consistency, architecture-review, tech-debt-triage), all opus. No red; 14 amber, 24 green. Delivery mode: self-read (the diff file supplied; enclosing files over the 25k budget). Tokens: fact-check 188,624; security 146,660; performance 120,634; api-consistency 136,170; architecture 118,061; tech-debt 121,604; total 831,753.
- **Pass 2** (`--loop-pass`, reviewed 8b0dbed7, range `8536e350..8b0dbed7`, the pass 1 fixes; partial scope labelled): one fact-check run (16 claims: 12 Verified, 3 Mostly accurate, 1 Incorrect) and four critics (security, performance, api-consistency, architecture-review), all opus. No red, 6 amber (B1-B6), 12 green (D1-D12). Tokens: fact-check 115,687; security 142,030; performance 83,100; api-consistency 111,840; architecture 93,317; total 545,974. Not clean: pass 3 is the final confirming pass.
- **Pass 3** (final confirming pass, no `--loop-pass`, reviewed dd9cf13e, full scope: the three units and the loop's fixes together): three fact-check runs (16, 24 and 25 claims; merged 1 Incorrect, 8 Mostly accurate) and five critics (security, performance, api-consistency, architecture-review, tech-debt-triage), all opus. No red, 12 amber (E1-E12), 6 green (G1-G6). Tokens: fact-check 159,150 + 166,991 + 164,138; security 102,943; performance 95,679; api-consistency 138,242; architecture 144,326; tech-debt 102,063; total 1,073,532. **Not clean, and the loop's cap of three iterations is reached**: E1, E2, E4-E12 were fixed after it (tests dd7f6dd7, fix e92c8b4f) and E3 stands as a documented limit; those fixes were not re-reviewed by a code-review run. Security, api-consistency, tech-debt and this loop each ran `--check-answer` on every entry on main with the old and new scripts: identical output.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | An answered entry's recorded option silently beats a later answers-file refusal when the file line reads `unrecognized`: a bare `Q-2:` line with `[2] changed my mind` on the next line printed `keep Q-2`, which `approval` accepts. 56 of the 124 answer lines on main are a bare `Q-NNN:` with the answer on the next line. `scripts/lib/dev-cycle-read.sh:1380` | Security / correctness | Medium (executed) | security-reviewer 1 | for-author | — | ✅ Fixed in a0d0975d | next-line hint; test dce93395 |
| A2 | `Opened:` is checked with a shape regex, not the lib's `realday`: a typo `2026-00-12` sorts before every real date, so an old answers file's colliding `Q-1: [1]` printed `keep Q-1 from ...` (wrong keep at the merge gate). `scripts/lib/dev-cycle-read.sh:1353` | Architecture / correctness | Coupling (executed) | architecture-review F2; fact-check FC8 caveat | for-author | — | ✅ Fixed in a0d0975d | realday; test dce93395 |
| A3 | An answered entry with no valid `Opened:` returns its recorded answer before any answers file is read, so a file line that disagrees (`Q-3: [2]` against a recorded `[1]`) prints `keep Q-3`, breaking the header's "any other disagreement is a skip". `scripts/lib/dev-cycle-read.sh:1354-1361` | Security / correctness | Medium (executed; low likelihood) | security-reviewer 3 | for-author | — | ✅ Fixed in a0d0975d | compared with no window; test dce93395 |
| A4 | Skill step 7 says "An `other` or `refuse` line holds no answer"; `--check-answer` reads answers files a merge, an executable file or a mixed commit brought in, all `other`. `skills/dev-cycle/SKILL.md:976` | Docs | Incorrect (medium), doc | fact-check FC17; security-reviewer 4; api-consistency F3 | for-author | — | ✅ Fixed in a0d0975d | skill step 7 |
| A5 | The answers-file path rule is written twice (`log_class`, `answers_index`) and the copies disagree on mode: an executable `answers-x.txt` is read as `keep Q-1 from ...` while `--main-log` lists its commit `other`. `scripts/build-loop.sh:2433-2434`, `scripts/lib/dev-cycle-read.sh:1278` | Architecture | Coupling (executed) | architecture-review F1; tech-debt D5 | for-author | — | ✅ Fixed in a0d0975d | isanswers; executable named unreadable |
| A6 | `unrecognized Q-NNN from PATH:LINE` (an open entry whose only answer is a prose file line) has no defined meaning; the header defines `unrecognized` as an answered entry, and consumers read it differently (rubric-check closes the row, approval refuses, the board hides it). `scripts/lib/dev-cycle-read.sh:1382`, `scripts/dev-cycle.sh:65-67` | API consistency | Inconsistent (executed) | api-consistency F1; security-reviewer 2; fact-check FC3, FC13, FC18 | for-author | — | ✅ Fixed in a0d0975d | defined as a prose file answer (design note in the research doc §7); tests dce93395 |
| A7 | `build-loop.sh`'s header lists merged-in and mixed commits as read but `other`, not executable files, mode changes, renames or deletes. `scripts/build-loop.sh:197-199` | Docs | Mostly accurate | fact-check FC1b | for-author | — | ✅ Fixed in a0d0975d | header |
| A8 | `dev-cycle.sh`'s `--check-answer` text: `<option>` can be `unrecognized`; the date is the newest first-parent add; an unrecognized file line does not skip against an answered entry; two skips unmentioned. `scripts/dev-cycle.sh:74-80` | Docs | Mostly accurate | fact-check FC3 | for-author | — | ✅ Fixed in a0d0975d | header |
| A9 | The lib header says check_answer reads the log "for when each answers file was added"; it also reads when each was last changed. `scripts/lib/dev-cycle-read.sh:43-44` | Docs | Mostly accurate | fact-check FC6 | for-author | — | ✅ Fixed in a0d0975d | comment |
| A10 | "read once per MAIN_SHA" holds only in the calling shell; a call inside `$(...)` (rubric-check, the board) rebuilds the index. `scripts/lib/dev-cycle-read.sh:1238-1239` | Docs | Mostly accurate | fact-check FC10b; performance F1 | for-author | — | ✅ Fixed in a0d0975d | comment |
| A11 | "the first such line" is the first in ls-tree byte order of paths, then line, so `answers-10-12-26-2.txt` is named before `answers-10-12-26.txt`. `scripts/lib/dev-cycle-read.sh:1302-1303` | Docs | Mostly accurate | fact-check FC11b | for-author | — | ✅ Fixed in a0d0975d | comment |
| A12 | Skill step 0.2's `answers` class text leaves out the 100644 and no-subdirectory limits and the executable, delete, rename and mode-change commits that are `other`. `skills/dev-cycle/SKILL.md:394-397` | Docs | Mostly accurate | fact-check FC16 | for-author | — | ✅ Fixed in a0d0975d | skill step 0.2 |
| A13 | Skill step 7's `--check-answer` text: OPTION can be `unrecognized`; the unrecognized-file-line exception, the no-Opened and changed-since skips, and that an unreadable file in the window blocks every ID are unmentioned. `skills/dev-cycle/SKILL.md:977-982` | Docs | Mostly accurate | fact-check FC18 | for-author | — | ✅ Fixed in a0d0975d | skill step 7 |
| B1 | Skill step 7 says a bare `Q-NNN:` line "counts by the option on its next line"; it reads as prose, and the next line only refuses a recorded option (`Q-1: [1]` in one file and `Q-1:` + `[1]` in another is a skip). `skills/dev-cycle/SKILL.md:983-984` | Docs | Incorrect (high), doc | fact-check FC1; api-consistency F1 | for-author | — | ✅ Fixed in c7ea4826 | reworded |
| B2 | `dev-cycle.sh`'s header: the bare-line exception does not apply to a recorded prose answer. `scripts/dev-cycle.sh:79-81` | Docs | Mostly accurate | fact-check FC2 | for-author | — | ✅ Fixed in c7ea4826 | header |
| B3 | The same header: the changed-since skip is for open entries only. `scripts/dev-cycle.sh:81-83` | Docs | Mostly accurate | fact-check FC3 | for-author | — | ✅ Fixed in c7ea4826 | header |
| B4 | "the script's header lists every case": three cases are only in the lib comment. `skills/dev-cycle/SKILL.md:986` | Docs | Mostly accurate | fact-check FC4 | for-author | — | ✅ Fixed in c7ea4826 | skill and header point to the lib comment |
| B5 | An answered entry dropped a refusal in an answers file added before it opened and changed since (`keep Q-5` against a later `[2]`), and an undated answered entry ignored an unreadable file. `scripts/lib/dev-cycle-read.sh:1385-1398` | Security / correctness | Medium (executed; pre-existing on main) | security-reviewer 1 | for-author | — | ✅ Fixed in c7ea4826 | compared with the recorded answer; ANS_BAD blocks; test 175b6c03; real data unchanged |
| B6 | The hint reads only a next line that starts with an option: "I'm inclined toward [2]", "  - [2]", "> [2]" under a bare line still leave a recorded keep standing. `scripts/lib/dev-cycle-read.sh:1240-1242` | Security / correctness | Medium (executed; not a regression) | security-reviewer 2 | for-author | — | Stands | documented as a known limit in the lib comment; a bracket scan was rejected in pass 1 (false skips, new owner stops, S10); revisit if an owner refusal in that form is ever read as agreement; routed to For the dev cycle |
| E1 | "questions.sh writes Opened: by date +%F": no script writes `Opened:`; entries are written by hand. `scripts/lib/dev-cycle-read.sh:1257-1258` | Docs | Incorrect (high), comment; 2 of 3 runs | fact-check pass 3 F1 | for-author | — | ✅ Fixed in e92c8b4f | comment |
| E2 | An answers file's "changed" date read statuses A and M only: a symlink made a regular file (status T) after an entry opened left a later refusal there unread, so a recorded keep stood (executed: `keep Q-1` against `[2]`). `scripts/lib/dev-cycle-read.sh:1280` | Architecture / security | Coupling; Medium (executed; pre-existing on main) | architecture-review F1; security-reviewer 1; fact-check F2 | for-author | — | ✅ Fixed in e92c8b4f | `--diff-filter=d` (every status but a delete); test dd7f6dd7; real data unchanged |
| E3 | A wrong but real `Opened:` (a year slip) opens the window to older files, where an ID collision could answer an open entry (executed: `keep Q-4 from ...`; needs two slips). `scripts/lib/dev-cycle-read.sh:1384,1403` | Security | Medium (executed; low likelihood; pre-existing) | security-reviewer 2 | for-orchestrator-synthesis | — | Stands | documented as a known limit in the lib comment (e92c8b4f); a guard (bound `Opened:` by the commit that added the heading) is design work, routed to For the dev cycle; revisit if an answers-file keep is ever read for the wrong question |
| E4 | The skip said "has no Opened: date" for an `Opened:` that is present but not a real day. `scripts/lib/dev-cycle-read.sh:1384-1388` | API consistency | Minor (executed) | api-consistency F1 | for-author | — | ✅ Fixed in e92c8b4f | "has an Opened: date that is not a real day"; the unit's own no-date text unchanged |
| E5 | Skill step 7's list of answer-holding `other` commits left out deletes (a delete can turn a skip into a keep). `skills/dev-cycle/SKILL.md:977-978` | API consistency | Minor (executed) | api-consistency F2 | for-author | — | ✅ Fixed in e92c8b4f | skill |
| E6 | Step 0.2: "made 100644" for "made 100644 from executable"; an executable add is `other` too. `skills/dev-cycle/SKILL.md:396` | Docs | Mostly accurate | fact-check F6 | for-author | — | ✅ Fixed in e92c8b4f | skill |
| E7 | Step 7: "a file it cannot read prints a skip" holds only in the entry's window. `skills/dev-cycle/SKILL.md:985-986` | Docs | Mostly accurate | fact-check F7 | for-author | — | ✅ Fixed in e92c8b4f | skill |
| E8 | `realday`'s list of users left out `check_answer`'s `Opened:` and the board's TODAY. `scripts/lib/dev-cycle-read.sh:241-243` | Docs | Mostly accurate | fact-check F3 | for-author | — | ✅ Fixed in e92c8b4f | comment |
| E9 | "each call inside a $(...)" reads afresh only if its caller had not read that MAIN_SHA. `scripts/lib/dev-cycle-read.sh:1251-1253` | Docs | Mostly accurate (executed) | fact-check F4 | for-author | — | ✅ Fixed in e92c8b4f | comment |
| E10 | HINT: "nothing after the colon" includes blanks; "gives no HINT" is a HINT of unrecognized. `scripts/lib/dev-cycle-read.sh:1229-1232,1344-1346` | Docs | Mostly accurate (executed) | fact-check F5 | for-author | — | ✅ Fixed in e92c8b4f | comment |
| E11 | The rubric test's name claimed an option line case it does not exercise. `test/scripts/build-loop-check.bats:1305` | Docs | Mostly accurate | fact-check F8 | for-author | — | ✅ Fixed in e92c8b4f | name |
| E12 | "about 150 KB" of open entries is about 140 KB. `test/scripts/dev-cycle.bats:2148` | Docs | Mostly accurate (executed) | fact-check F9 | for-author | — | ✅ Fixed in e92c8b4f | comment |
| X1 | Composed: every `Opened:` value check_answer cannot use takes the no-Opened branch, and for an answered entry that branch reads no answers file at all, so a typo in `Opened:` on an answered entry silences every file refusal; reuse `realday` (A2) and give that branch the disagreement check (A3). | Correctness | Composed (inherits Medium) | Composition cross-check (fragments: A2, A3) | for-author | — | ✅ Fixed in a0d0975d | by A2 and A3 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `skip` now also means "two readable answers disagree"; the header still says "when it cannot be read", and the board's collector shows such a skip as UNREADABLE. `scripts/dev-cycle.sh:67-68` | api-consistency F2 | Minor | for-author | — | 🟢 Open |
| C2 | `PATH:LINE` beside `line N of FILE` in one output channel. `scripts/lib/dev-cycle-read.sh:1376` | api-consistency F4 | Minor | for-author | — | 🟢 Open |
| C3 | `ANSWERS_FILE_AWK` sits one word from `ANSWER_AWK` and build-loop's `ANSWERS_AWK`. `scripts/lib/dev-cycle-read.sh:1226` | api-consistency F5 | Minor | for-author | — | 🟢 Open |
| C4 | `realday` drops the `is` prefix; `scripts/questions.sh:932,955` repeats the date rule inline. `scripts/lib/dev-cycle-read.sh:240` | api-consistency F6 | Informational | for-author | — | 🟢 Open |
| C5 | The ` from ` suffix is parsed by `answer_word` and again by the board's own globs (board, out of scope). `scripts/lib/board-answer.sh:235-236` | architecture-review F3 | Minor | for-orchestrator-synthesis | — | 🟢 Open |
| C6 | Unit 1 grew the lib by 142 lines; the answers reader is the seam to extract if it must shrink. `scripts/lib/dev-cycle-read.sh:1217-1321` | architecture-review F4 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C7 | Every `$(check_answer)` rebuilds the answers index: about 0.6 s a call against 0.13 s before the unit (measured, 20 calls 10.6 s against 2.8 s warmed). `scripts/lib/rubric-check.sh:329`, `scripts/lib/landings.sh:91` | performance F1; tech-debt D6 | Low | for-author | Row 989 (deferred `opened_of` re-parse, same family) | 🟢 Open |
| C8 | The cold index costs about 40 ms per answers file, linear in a set never pruned. `scripts/lib/dev-cycle-read.sh:1276-1285` | performance F2 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C9 | One here-string `read` per answer row, once per ID (about 5% of a call). `scripts/lib/dev-cycle-read.sh:1372-1374` | performance F3 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C10 | The window is keyed on when a file landed, not when it was written (late commits, merges, delete and re-add); no honest path to a wrong keep found. answers_index | security-reviewer 5 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C11 | Commit `fence-again` is set up and never checked. `test/scripts/dev-cycle.bats:1075` | tech-debt D1; fact-check FC25 | Low | for-author | — | ✅ Fixed in dce93395 |
| C12 | The clock-change tests pass on the old code on a host with no zone data (glibc reads an unknown zone as UTC). `test/scripts/dev-cycle.bats:354,363,368` | tech-debt D2 (executed) | Medium (test debt) | for-author | — | ✅ Fixed in dce93395 |
| C13 | rubric-check's `answer_word` call has no test, nor approval refusing a file `unrecognized` answer. `scripts/lib/rubric-check.sh:329` | tech-debt D3; fact-check FC13, FC20 | Low | for-orchestrator-synthesis | — | ✅ Fixed in dce93395 |
| C14 | Three `\| grep -q` readers in conditions on small bounded input, against the repo's here-string convention. `scripts/self-improvement.sh:824,1512`, `scripts/build-loop.sh:1191` | tech-debt D4 | Low | for-automated-gate | — | 🟢 Open |
| C15 | `check_answer` carries about 60 lines of branch logic. `scripts/lib/dev-cycle-read.sh:1324-1383` | tech-debt D7 | Low | for-author | — | 🟢 Open |
| C16 | `TODAY` (`DEV_CYCLE_TODAY`) is not checked by `realday` before `date -u -d "$TODAY - 14 days"`. `scripts/dev-cycle.sh:147,255` | fact-check FC4/FC7 caveat; security sweep | Informational | for-author | — | 🟢 Open |
| C17 | A sed read error on Gate 1h's report ends the run, though the check is advisory. `scripts/self-improvement.sh:1700` | fact-check FC14 caveat | Informational | for-author | — | 🟢 Open |
| D1 | The mode half of the answers rule is an allow-list in `log_class` and a deny-list in `answers_index`; they agree because git has no other blob mode. `scripts/build-loop.sh:2435`, `scripts/lib/dev-cycle-read.sh:1294` | architecture-review F1 | Minor | for-author | — | 🟢 Routed to For the dev cycle |
| D2 | ANS_ROWS stays correct only while HINT, its one empty field, is last. `scripts/lib/dev-cycle-read.sh:1257` | architecture-review F2 | Informational | for-author | — | ✅ Fixed in c7ea4826 (comment) |
| D3 | The answers rule is described in four places. `skills/dev-cycle/SKILL.md`, `scripts/dev-cycle.sh`, `scripts/build-loop.sh` headers | architecture-review F3 | Informational | for-orchestrator-synthesis | — | ✅ Fixed in c7ea4826 (skill and header point to the lib comment) |
| D4 | `check_answer` gains window modes as conditions inside its loops. `scripts/lib/dev-cycle-read.sh:1384-1400` | architecture-review F4 | Informational | for-author | — | 🟢 Routed (with C15) |
| D5 | A numbered list under a bare line ("1. denied") gives a hint, and the skip names an option the owner did not choose. `scripts/lib/dev-cycle-read.sh:1242` | api-consistency F2 | Minor | for-orchestrator-synthesis | — | ✅ Fixed in c7ea4826 (documented limit; can only refuse) |
| D6 | The skill's two lists of answer-holding `other` commits differ from the header's. `skills/dev-cycle/SKILL.md:396,976` | api-consistency F3 | Minor | for-author | — | ✅ Fixed in c7ea4826 |
| D7 | The header's list of read failures hung off "two answers disagree". `scripts/dev-cycle.sh:68-74` | api-consistency F4; fact-check caveat | Informational | for-author | — | ✅ Fixed in c7ea4826 |
| D8 | `realday` adds one `date` fork per call (about 2.2 ms). `scripts/lib/dev-cycle-read.sh:1377` | performance 1 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| D9 | An undated answered entry now scans every row (about 9 ms at 138 rows). `scripts/lib/dev-cycle-read.sh:1378-1395` | performance 2 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| D10 | `isanswers` says "any characters but a slash"; the reader also needs main_entry's path form. `scripts/lib/dev-cycle-read.sh:235` | security-reviewer 3 | Informational | for-orchestrator-synthesis | — | ✅ Fixed in c7ea4826 (comment) |
| D11 | One unreadable or executable answers file blocks every ID in its window. `scripts/lib/dev-cycle-read.sh:1294` | security-reviewer 4 | Informational | for-orchestrator-synthesis | — | 🟢 Open (H2 as intended) |
| D12 | The executable check matches 100755 only; a symlink goes through main_entry's own refusal. `scripts/lib/dev-cycle-read.sh:1294` | fact-check caveat | Informational | for-author | — | 🟢 Open |
| G1 | A refused `--approved` reports "its answer on the default branch is option 2" for an answers-file answer, without the file. `scripts/build-loop.sh:1851-1859` | api-consistency F3 | Informational | for-orchestrator-synthesis | — | 🟢 Routed to For the dev cycle |
| G2 | `ANSWERS_FILE_AWK` one token from build-loop's `ANSWERS_AWK`. `scripts/lib/dev-cycle-read.sh:1235` | api-consistency F4 (as C3) | Informational | for-author | — | 🟢 Open |
| G3 | The header's first definition of `unrecognized` covered only an answered entry. `scripts/dev-cycle.sh:61-67` | api-consistency F5 | Informational | for-orchestrator-synthesis | — | ✅ Fixed in e92c8b4f |
| G4 | The answered-entry skips now reach the board's post-write check (fails closed, untested there). `scripts/lib/board-answer.sh:276-278` | architecture-review F2 | Informational | for-orchestrator-synthesis | — | 🟢 Routed (board, out of scope) |
| G5 | check_answer's prose contract is the single spec and grows each pass (10 to 42 lines); rewrite as a case list naming the test for each case. `scripts/lib/dev-cycle-read.sh:1305-1346` | tech-debt-triage N1 | Low | for-orchestrator-synthesis | — | 🟢 Routed (with C15, D4) |
| G6 | Live count of the documented prose-against-option skips: 10 archived entries plus Q-045 (two files disagree); none cited by a rubric. | tech-debt-triage (evidence) | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C18 | The `--since=2026-02-30` case adds coverage but is no regression guard (the old code refused it too). `test/scripts/dev-cycle.bats:501` | fact-check FC23 | Informational | for-author | — | 🟢 Open |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/build-loop-u3a3` / 2026-10-10 (row 702) | approval reads check_answer's result back from `$GATE_TMP/answer`; a same-uid writer could race it | 🟢 → Won't-Fix | hostile same-uid, S1 | Inherited — not re-flagged. |
| `feat/build-loop-u4b2` / 2026-10-13 (row 816) | "[1] merge, once X is fixed" reads keep (`option()`) | 🟢 → Defer | the user's own words | Inherited — not re-flagged. |
| `fix/board-review-fix-loop` / 2026-11-26 (row 982) | if `date` cannot run, the board's weekly walk skips the newest edition | 🟢 → Defer | board | Inherited — not re-flagged. |
| `fix/board-review-fix-loop` / 2026-11-26 (row 989) | `opened_of` re-parses the questions file per entry; the cheap fix is in `check_answer` | 🟢 → Defer | outside that unit | Matched by C7 (same family). |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Unit 2's here-string no longer dies of SIGPIPE | ✅ Confirmed | `scripts/dev-cycle.sh:571` — "<<< \"$open_q\""; old code exits 141 on the bats fixture, new passes (executed) | fact-check FC5 | for-orchestrator-synthesis |
| Unit 2's sed readers take the first match and keep a read error loud | ✅ Confirmed | `scripts/self-improvement.sh:1700` — "{s///p;q;}"; both orders of the Commit forms and a read error rc=4 under pipefail (executed) | fact-check FC14, FC15 | for-orchestrator-synthesis |
| The loop changes no reading on real data | ✅ Confirmed | `--check-answer` over every entry on main (378 to 380 IDs, 17 to 21 answers files), old scripts against new: byte-identical (executed four times) | security-reviewer passes 2 and 3; api-consistency pass 2; tech-debt pass 3 | for-orchestrator-synthesis |
| A hint never reaches an approving output | ✅ Confirmed | `scripts/lib/dev-cycle-read.sh:1411` — the only echo using `$t` is a `skip` (executed probes) | security-reviewer pass 3; architecture-review pass 3 | for-orchestrator-synthesis |
| `realday` parses in UTC | ✅ Confirmed | `scripts/lib/dev-cycle-read.sh:240` — "date -u -d"; Santiago 2024-09-08 local rc=1, UTC rc=0 (executed) | fact-check FC4, FC7 | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

None: every core critic ran. Contextual: architecture-review (an output contract and a class rule changed) and tech-debt-triage (more than 10 files) ran; test-strategy did not (each unit changed its tests).

---

## 🧩 Composition check

| Cluster | Span | Fragments | Disposition |
|---|---|---|---|
| `scripts/lib/dev-cycle-read.sh` | 1353-1361 | A2 (architecture), A3 (security), FC8 caveat | composed → X1 |
| `scripts/lib/dev-cycle-read.sh` | 1376-1382 | A1 (security 1), A6 (api F1, security 2), A11 (FC11b) | distinct defects: A1 is a recorded answer beating a file refusal, A6 an open entry's output meaning, A11 a comment |
| `scripts/build-loop.sh` / `scripts/lib/dev-cycle-read.sh` | 2433-2434 / 1278 | A5 (architecture F1, debt D5), A4 (FC17), A7 (FC1b) | distinct defects: each states its own fix (one predicate; the skill line; the header list) |
