Commit: 8b0dbed7
Fact-check runs: 1, 1

# Code Review Rubric

**Scope:** three merges already on main, read at this branch: 3422221b (`feat/answers-file-route`), b62a25c2 (`fix/head-readers-set-e`) and f68df711 (`fix/board-weekly-future-date`, its cycle half); board files excluded | **Reviewed:** 2026-12-02 | **Status: 🟡 CONDITIONAL PASS** — passes 1 and 2: every amber row fixed or justified; final confirming pass pending

This is the review-fix loop these units skipped (the owner's answer Q-384: "[1] and run full review-fix-loops on the changes that skipped it"). Every pass is a run of the code-review skill.

Passes so far:

- **Pass 1** (`--loop-pass`, reviewed 8536e350): one fact-check run (29 claims: 21 Verified, 7 Mostly accurate, 1 Incorrect) and five critics (security, performance, api-consistency, architecture-review, tech-debt-triage), all opus. No red; 14 amber, 24 green. Delivery mode: self-read (the diff file supplied; enclosing files over the 25k budget). Tokens: fact-check 188,624; security 146,660; performance 120,634; api-consistency 136,170; architecture 118,061; tech-debt 121,604; total 831,753.
- **Pass 2** (`--loop-pass`, reviewed 8b0dbed7, range `8536e350..8b0dbed7`, the pass 1 fixes; partial scope labelled): one fact-check run (16 claims: 12 Verified, 3 Mostly accurate, 1 Incorrect) and four critics (security, performance, api-consistency, architecture-review), all opus. No red, 6 amber (B1-B6), 12 green (D1-D12). Tokens: fact-check 115,687; security 142,030; performance 83,100; api-consistency 111,840; architecture 93,317; total 545,974. Not clean: pass 3 is the final confirming pass.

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
