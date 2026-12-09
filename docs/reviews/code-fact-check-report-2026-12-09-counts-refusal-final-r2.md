Commit: 4cdad66f

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-09-counts-refusal-tests-and-comment`, branch `fix/counts-refusal-tests-and-comment`)
**Scope:** `git diff main...HEAD -- scripts test docs/failure-patterns.md docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md` plus every commit message in `git log main..HEAD` (15b761a0, 444f5853, 4341c2c9, 83bf05d8, fbc44a35, 687f1d8a, 4cdad66f), checked against the brief `main:docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md`. Final confirming pass, replicate r2 of k=3. docs/reviews/ files were read for context only.
**Checked:** 2026-12-09
**Total claims checked:** 32
**Summary:** 26 verified, 3 mostly accurate, 1 stale, 2 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Three logged entries are test tallies taken from combined counts ("All 85 tests", "mode1-equiv 33", "the fast suite (2481 ok)"). Claim 12 has the same shape (75/76 ok), so I checked it against the `1..N` plan lines of separate runs. It is right. No claim in scope matches a logged fabrication.

Execution environment for every `executed` claim: cwd `/workspace/.worktrees/wt-2026-12-09-counts-refusal-tests-and-comment` unless stated. Scratch dir `S=/tmp/claude-1000/s/725168986789/scratchpad/2026-12-09-counts-refusal-tests-and-comment/fc-final-2`. `$S/main` is `git archive main`, `$S/p1` is `git archive 83bf05d8^` (= 4341c2c9, the pass-1 script) and `$S/s444` is `git archive 444f5853`. HEAD's `test/scripts/questions-counts.bats` was copied into `$S/main` and `$S/p1`. Several probe outputs print paths under `fc-final-3/`. That is where they first ran, before I moved my own files to `fc-final-2` (see the Goal-Alignment Note).

---

## Claim 1: "FP-209 2026-12-09 symptom:tab-separated-read-collapsed-an-empty-slug-field-so-the-summary-shifted-into-it-and-the-missing-slug-refusal-fired-only-when-the-summary-was-empty-too cause:delimiter-handling fix:structural-parse ref:15b761a0"

**Location:** `docs/failure-patterns.md:351`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the symptom (reproduced on main's script), the existence of ref 15b761a0 and that both categories are existing vocabulary rows; does not establish that `structural-parse` is the best fix category (a judgment) or that the vocabulary count tables were updated.
**Legibility-target:** for-orchestrator-synthesis

On main's script, the new missing-slug case fails because the entry is counted and the command exits 0 (`$S/main-bats.txt`: `not ok 12 ... [ "$status" -eq 1 ] ... failed`, followed by a printed table `| merge | 4 | 2 | 2 | 1 | 1 |`). Main read the rows with `while IFS=$'\t' read -r id route opened status slug _` (main's `scripts/questions.sh`, the line replaced at `scripts/questions.sh:975`). `ref:15b761a0` is the first branch commit (`git log main..HEAD`). `delimiter-handling` is row 4 of the cause vocabulary (`docs/failure-patterns.md:76`) and `structural-parse` is a fix row (`docs/failure-patterns.md:91`).

**Evidence:** `docs/failure-patterns.md:76`, `docs/failure-patterns.md:91`, `docs/failure-patterns.md:351`. Command `cd $S/main && timeout 300 bats test/scripts/questions-counts.bats`, exit 1, 2026-12-09T19:15:12Z, output `$S/main-bats.txt`.

---

## Claim 2: "Brief: docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md (dispatched at 22354e65). Source findings: rubric rows C11 and C12 of docs/reviews/code-review-rubric-2026-12-09-fix-counts-skips-inconsistent-entry.md."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:3-4`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the brief first appears at merge 22354e65 and that rows C11/C12 exist with that content; does not establish what else 22354e65 dispatched.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 22354e65` lists `.../2026-12-09-counts-refusal-tests-and-comment.md | 35 ++++++`. The brief is absent from that merge's first parent and present at the merge. The rubric has `| C11 | Pre-existing on main: the missing-slug refusal fires only when the entry also has no summary line, because \`read\` with a tab IFS folds an empty slug field...` and `| C12 | Pre-existing: the \`archive_dates\` comment glosses the author date "as the dev cycle's local \`date +%F\`"...` (`docs/reviews/code-review-rubric-2026-12-09-fix-counts-skips-inconsistent-entry.md:41-42`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-fix-counts-skips-inconsistent-entry.md:41-42`; `git show --stat 22354e65`

---

## Claim 3: "A tab is IFS whitespace, so consecutive tabs collapse: an empty slug let the summary land in `slug`, and the `[[ -n "$slug" ]]` refusal fired only when the summary was empty too. Reproduced: the new bats case fails on main's script (the entry is counted, exit 0)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the with-summary shape on main's script; does not establish the no-summary half's outcome on main separately, because the bats case stops at its first failing assertion.
**Legibility-target:** for-orchestrator-synthesis

`parse_entries` emits `printf "%s\t%s\t%s\t%s\t%s\t%s\n", id, route, opened, status, slug, summary` (`scripts/questions.sh:229`, inside `parse_entries` `:223-281`, read in full). On main's script, test 12 fails at `[ "$status" -eq 1 ]` with the table printed (`$S/main-bats.txt`), i.e. exit 0 and the entry counted. The same shape is refused at HEAD (`$S/probe-out.txt`: `Q-106: no slug in its heading; nothing counted`, exit 1).

**Evidence:** `scripts/questions.sh:223-281`, `scripts/questions.sh:975-980`. bats run as in Claim 1. Probe `timeout 300 bash $S/probe.txt $S $PWD/scripts/questions.sh`, exit 0, 2026-12-09T19:15:45Z, output `$S/probe-out.txt`.

---

## Claim 4: "Empty route, Opened or Status shift too, but each shift lands in a field whose regex refuses it (malformed Needs line), so only the slug case was silent."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers empty route, empty Opened and empty Status (each with a summary) on main's script. Also covers the contrived case of an empty Status with a slug literally `OPEN`: it is still refused, but by the slug check rather than a regex, because `parse_entries` takes no summary while Status is empty. Does not establish shapes with two empty fields at once.
**Legibility-target:** for-orchestrator-synthesis

Main's script results: `Q-120: malformed Needs line (route '2026-11-03', Opened 'OPEN', Status 'pick-me')`, `Q-121: malformed Needs line (route 'you: judgment', Opened 'OPEN', Status 'pick-me')` and `Q-122: malformed Needs line (route 'you: judgment', Opened '2026-11-03', Status 'pick-me')`, all exit 1. The edge case gives `Q-123: no slug in its heading`, exit 1 (`$S/probe2-out.txt`). The summary rule is `want_summary && status != "" && ...` (`scripts/questions.sh:259`).

**Evidence:** `scripts/questions.sh:259`. Probe `timeout 120 bash $S/probe2.txt $S $S/main/scripts/questions.sh`, exit 0, ≈2026-12-09T19:16Z, output `$S/probe2-out.txt`.

---

## Claim 5: "The unreadable-answer refusal ... fires when ANSWER_AWK prints something other than keep/drop/done/unrecognized ...: `odd`, `unbalanced`, `quoted`, `dup`, `open` or nothing. An unclosed fence at the end of the archive gives `unbalanced N`; that is the test's trigger. Not a behaviour change, so its case passes on main as well."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ANSWER_AWK's END outputs and the `case` that consumes them; does not establish every input that yields `quoted` or `odd`.
**Legibility-target:** for-orchestrator-synthesis

ANSWER_AWK's END block prints `if (odd) print "odd " ...`, `else if (infence) print "unbalanced " fline`, `else if (qline) print "quoted " qline`, `else if (count > 1) print "dup"` and `else if (count) { print (!answered ? "open" : done ? result : "unrecognized"); ...}`. With count 0 it prints nothing (`scripts/lib/dev-cycle-read.sh:1222-1226`). `cmd_counts` dies on any first line other than `keep`, `drop|done` or `unrecognized`: `*) die "$(basename -- "$ARCHIVE") cannot be read for $id's answer (${r:-no entry}); nothing counted"` (`scripts/questions.sh:1013-1018`). Test 14 passes on main (`$S/main-bats.txt`: `ok 14 counts refuses an archive whose answers it cannot read, naming the entry`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1222-1226`, `scripts/questions.sh:1011-1018`, `$S/main-bats.txt`

---

## Claim 6a: "the pass-1 fact-check found that true of only 6 of the 186 entries whose adding commit straddled UTC midnight (Q-227, Q-228, Q-416 to Q-419); the other 180 carry the local date. No script writes Opened."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headings first added to `docs/working/questions.md` on main (first-parent history), comparing the Opened field on the added Needs line with the adding commit's author-local date and UTC date. Does not establish where Q-009 to Q-014 were opened: their Opened predates their first commit to this file.
**Legibility-target:** for-orchestrator-synthesis

Tally over main's history (`$S/fc-opened-tally.txt`): `entries with Opened: 399 ... straddle: 186 Opened=UTC: 6 Opened=local: 180 other: 0`, and the UTC list is `Q-417 Q-419 Q-227 Q-228 Q-416 Q-418`. A spot check by `git log -S` agrees. Q-416: commit 2617b060, author `2026-12-02 16:47:15 -0800`, UTC 2026-12-03, Opened 2026-12-03, so UTC. Q-227: commit 907d762b, author `2026-10-28 19:26:43 -0700`, Opened 2026-10-29, so UTC. Q-439: commit b58e38e0, author `2026-12-08 19:36:08 -0800`, UTC 2026-12-09, Opened 2026-12-08, so local.

"No script writes Opened" is paraphrased — no quote available because the claim covers absence of code. `rg 'Opened' scripts` piped through `rg 'printf|echo|cat <<|>>'` finds only messages and table headers, and every `**Opened:**` match in scripts is a reader (`scripts/lib/dev-cycle-read.sh:1201`, `scripts/approval-reask-scan.sh:190`, `scripts/questions.sh:251`).

**Evidence:** Command `git log main --reverse --diff-merges=first-parent -U0 -p --format='@%H %ad %cd' --date=format:%F -- docs/working/questions.md` (and a `TZ=UTC ... --date=format-local:%F` pass), joined with awk, exit 0, ≈2026-12-09T19:17Z, outputs `$S/qlog.txt`, `$S/qutc.txt`, `$S/fc-opened-tally.txt`.

---

## Claim 6b: "So the comment now says Opened is usually the same local date and the cycle has written some from its UTC stamp"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the research doc's description of the comment's wording; does not affect the comment itself, which is correct (Claim 15).
**Legibility-target:** for-author

The bullet describes the pass-1 comment (83bf05d8: `An entry's Opened is usually that same local date`). That wording read as the archiving commit's date, and review pass 2 (A4) found it wrong. 4cdad66f rewrote the comment to `# newest first). An entry's Opened is usually its opening commit's local date,` (`scripts/questions.sh:890`) but changed only the Design-notes line of the research doc (the `git show 4cdad66f` diff touches research line 21 only). So the doc still says "the same local date", the reading A4 corrected. Precise version: "the comment now says Opened is usually its opening commit's local date".

**Evidence:** `scripts/questions.sh:887-893`, `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`; `git show 4cdad66f -- docs/working`

---

## Claim 7: "Other `IFS=$'\t' read` loops over `parse_entries` exist in `check`, `index`, `open` and `migrate` ... `check` still catches an empty slug through its heading regex (its own missing-slug line has the FP-209 shape); `index` (lines ~541, ~548) builds the anchor from the summary and `open` prints the summary in the slug column."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:12`
**Type:** Architectural / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `IFS=$'\t' read` over `parse_entries` rows in `scripts/questions.sh` and the check, index and open behaviour on an empty slug with a summary; does not establish other scripts' readers of the same files.
**Legibility-target:** for-author

The list leaves out `cmd_archive`. It reads the same rows the same way: `while IFS=$'\t' read -r id _ _ status _ _; do` … `done < <(parse_entries "$LIVE")` (`scripts/questions.sh:595-608`). Its only field read is Status, which comes before the slug, so an empty slug does not shift it. The other sites exist: check `:434`, index `:541` and `:548`, archive `:595`, migrate `:723` and `:733`, open `:792`.

Executed (`$S/probe4-out.txt`) on an empty-slug entry with summary "The summary words.":
- `open` prints `Q-140  you: judgment     The summary words.`
- `index` writes `| [Q-140](#q-140--The summary words.) | you: judgment |  | 2026-11-03 |`
- `check` prints only `malformed entry heading: ### Q-140 · ` and no `missing slug` line, which is the FP-209 shape.

Precise version: add `archive` to the list (unaffected by an empty slug).

**Evidence:** `scripts/questions.sh:434`, `:541`, `:548`, `:595-608`, `:723`, `:733`, `:792`. Probe `timeout 120 bash $S/probe4.txt $S $PWD/scripts/questions.sh $S/main/scripts/questions.sh`, exit 0, ≈2026-12-09T19:19Z, output `$S/probe4-out.txt`.

---

## Claim 8: "grep: `ifs|delimiter-handling|empty-field|field-shift|questions\.sh|ask-counter|missing-slug`; hits were other delimiter bugs, FP-080, FP-101, FP-122, FP-144, FP-169, FP-199, FP-208, none about IFS-whitespace collapse"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:16-17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FP entries the stated case-insensitive grep hits on main's file. The grep also hits vocabulary table row 4, which is not an entry. Does not judge relevance beyond reading each symptom.
**Legibility-target:** for-orchestrator-synthesis

`git show main:docs/failure-patterns.md | grep -iE '<the regex>'` yields exactly FP-080, FP-101, FP-122, FP-144, FP-169, FP-199 and FP-208, plus the vocabulary row. FP-144 (`iptables-c-assertion-string-form-does-not-split-under-ifs`) is about IFS, but not about whitespace collapse.

**Evidence:** `docs/failure-patterns.md:76`. Command above, exit 0, ≈2026-12-09T19:19Z (output inline in the session; entries are reproducible with the command).

---

## Claim 9: "any `\037` in the parsed rows stops the count, named by the entry's ID ...; one only in the summary is refused too though it shifts nothing, and one in a body line is not read at all. Residual, unchanged from main: a tab typed inside a field still splits it; `check` catches that in the slug, route or Opened, but a tab in Status (`OPEN<TAB>merge-x`) passes `check` and `counts` counts it as a merge ... cheap only under the script's `LC_ALL=C` (3 ms today; quadratic under a UTF-8 locale ...)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:21`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every sub-claim by execution: summary-only, slug, Status and body-line `\037`; tab in slug, route, Opened and Status under `check`, and tab in Status under `counts` at HEAD and on main; the substitution's cost under C and C.UTF-8. The ID-field edge is in Claim 17. Does not establish "quadratic" exactly: measured doubling gives ≈2.85×.
**Legibility-target:** for-orchestrator-synthesis

Results from `$S/probe-out.txt`:
- Summary-only `\037` gives `Q-101: a \037 byte, counts' field separator, ...` with exit 1. On main the same file is counted with exit 0 (`$S/probe4-out.txt`), so the summary case is new behaviour, as the doc says.
- A body-line `\037` is counted with exit 0.
- A tab in Status: `check` prints `✓ questions: structure valid` (exit 0) and `counts` prints `| merge | 1 |` (exit 0). Main gives the same `| merge | 1 |` (`$S/probe2-out.txt`).
- A tab in Opened gives `✗ Q-109: invalid status 'x'`, a tab in route gives `✗ Q-110: invalid Opened date 'x'`, and a tab in the slug gives `malformed entry heading`.

Cost, from `$S/time.txt`: on the archive's 62 KB of parsed rows, `C bytes=62211 ms=3` against `C.UTF-8 bytes=62141 ms=1067`. Synthetic rows: 118892 B takes 586 ms and 238892 B takes 1669 ms under C.UTF-8. `export LC_ALL=C` is at `scripts/questions.sh:84`.

**Evidence:** `scripts/questions.sh:84`, `:970-975`. Probes `$S/probe.txt` (exit 0, 2026-12-09T19:15:45Z, `$S/probe-out.txt`) and `$S/probe2.txt` (`$S/probe2-out.txt`). Timing `timeout 120 bash $S/time.txt scripts/questions.sh docs/working/questions-archive.md`, exit 0, ≈2026-12-09T19:16Z, script `$S/time.txt` (its output is quoted above, not saved separately).

---

## Claim 10: "Tests: three `@test`s next to the other refusal cases; the missing-slug case covers both with and without a summary, and the separator-byte case (added after review) fails on the pass-1 script (exit 0, counted)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers placement, the two halves of the missing-slug case and the separator case's outcome on 4341c2c9; does not establish the no-summary half's own outcome on main.
**Legibility-target:** for-orchestrator-synthesis

The three cases are at `test/scripts/questions-counts.bats:176`, `:193` and `:205`, right after the other `counts refuses ...` cases (`:103-174`). The missing-slug case appends Q-020 with summary `'Q-020 has a summary.'` and then Q-021 with `printf '### Q-021 · \n**Needs:** ...\n\n'`, which has no summary (`:180`, `:186`). On the pass-1 script, test 13 fails at `[ "$status" -eq 1 ]` with a table printed: `| merge | 5 | 2 | 2 | 1 | 1 |` (`$S/p1-bats.txt`).

**Evidence:** `test/scripts/questions-counts.bats:176-215`. Command `cd $S/p1 && timeout 300 bats test/scripts/questions-counts.bats`, exit 1, 2026-12-09T19:15:12Z, output `$S/p1-bats.txt`.

---

## Claim 11: "AC5: the `counts` usage text in scripts/questions.sh names no refusals, and no user-facing doc describes them (skills/dev-cycle/SKILL.md only says to paste the counter's output)"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the usage block and the repo's references to `questions.sh counts` outside docs/reviews; does not establish docs outside this repo.
**Legibility-target:** for-orchestrator-synthesis

The usage text says only `the weekly digest's ask counter for that window; an entry answered before its Opened date is counted as opened and answered, adds no wait, and is named on stderr and on the "No wait" line`. That describes a non-refusal. `rg 'questions.sh counts|counts --since'` finds `skills/dev-cycle/SKILL.md:1122` (`paste the output of \`~/.claude/scripts/questions.sh counts --since FIRST --until LAST\``) and roadmap entries only.

**Evidence:** `scripts/questions.sh` usage block (`# Usage:` to the first blank line), `skills/dev-cycle/SKILL.md:1122`

---

## Claim 12: "`scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats`: 75 ok, 0 not ok at 444f5853; 76 ok, 0 not ok after the pass-1 fixes. `scripts/confine-tests.sh --probe` exit 3, first line: ... `scripts/hermeticity-lint --root .` (exit 0, 139 files ...). New missing-slug case run against main's scripts/questions.sh: fails (exit 0, table printed)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:27-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the plan-line counts at 444f5853 (via bats on an archive of that commit) and at HEAD (76, unchanged since the pass-1 fixes since pass 2 added no test), the probe exit and first line and the lint result; does not establish that run-tests.sh at 444f5853 behaves differently from bats directly.
**Legibility-target:** for-orchestrator-synthesis

At 444f5853 the plan line is `1..75` with 75 ok and no `not ok` (`$S/s444-bats.txt`). At HEAD it is `1..76`, 76 ok and no `not ok` (`$S/run-tests.txt`). `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` (exit 3, `$S/confine.txt`). `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.` (exit 0, `$S/lint.txt`). The missing-slug case on main: see Claim 3.

**Evidence:** Commands:
- `cd $S/s444 && timeout 600 bats test/scripts/questions-counts.bats test/questions-doc.bats`: exit 0, 2026-12-09T19:19:08Z, output `$S/s444-bats.txt`.
- `timeout 600 scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats`: exit 0, 2026-12-09T19:20:28Z, output `$S/run-tests.txt`.
- `timeout 60 scripts/confine-tests.sh --probe`: exit 3, output `$S/confine.txt`.
- `timeout 300 scripts/hermeticity-lint --root .`: exit 0, output `$S/lint.txt`.

---

## Claim 13: "a file it cannot read, a \037 byte (its field separator) in an entry's heading, Needs line or summary, a duplicate ID, a missing slug or a Needs line with a route outside ROUTES, an Opened that is not a date or a Status other than OPEN or ANSWERED stops the count, by ID"

**Location:** `scripts/questions.sh:878-883`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `\037` item and the missing-slug item against execution; the other items are unchanged from main and not re-verified here. Does not establish the refusal-list wording of other subcommands.
**Legibility-target:** for-author

The guard scans only the fields `parse_entries` captures: `if [[ "$entries" == *$'\037'* ]]; then` (`scripts/questions.sh:970`). A `\037` elsewhere in the heading or Needs line does not stop the count. Both of these were counted with exit 0 (`$S/probe3-out.txt`):
- the heading `### Q-130 · pick-me · extra\037tail`, where the byte is in the third ` · ` part, which `parse_entries` drops: `slug = parts[2]` (`:236`);
- `... · **Status:** OPEN · **Note:** x\037y`, an extra Needs field that `parse_entries` does not keep (`:247-252`).

Neither shifts a field, so nothing is miscounted. But the sentence reads as "any `\037` in the heading or Needs line stops the count". 4cdad66f's body has the qualifier "(the fields counts reads)" and the header comment does not. Precise version: "a `\037` byte in a field counts reads from an entry's heading, Needs line or summary". The missing-slug item is verified (Claim 20).

**Evidence:** `scripts/questions.sh:223-281`, `:870-883`, `:970-972`. Probe `timeout 120 bash $S/probe3.txt $S $PWD/scripts/questions.sh`, exit 0, ≈2026-12-09T19:18Z, output `$S/probe3-out.txt`.

---

## Claim 14: "archive_dates: ... its earliest author date (in the author's own offset, the archiving commit's local date), the older commit on a tie (git log lists newest first)"

**Location:** `scripts/questions.sh:887-890`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the date format and tie rule in `archive_dates` (`:897-909`, read in full) and its sole consumer loop at `:953-955`; does not establish behaviour under a rewritten history.
**Legibility-target:** for-orchestrator-synthesis

The log format is `--format='@%H %as'` (`scripts/questions.sh:901`). `%as` is the author date in the author's own offset. The tie rule is `if (!(id in bd) || d <= bd[id]) { bd[id] = d; bc[id] = c }` (`:906`): on an equal date the later-listed, older commit wins.

**Evidence:** `scripts/questions.sh:897-909`, `:952-955`

---

## Claim 15: "An entry's Opened is usually its opening commit's local date, but the cycle has written some from its UTC iteration stamp instead (Q-416), so the two can disagree by a day (cmd_counts names such an entry rather than counting a negative wait)."

**Location:** `scripts/questions.sh:890-893`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the history tally (180 local against 6 UTC among UTC-midnight-straddling openings), Q-416 being a UTC case, and the negative-wait handling; does not establish a rule for future entries, since no script writes Opened.
**Legibility-target:** for-orchestrator-synthesis

See Claim 6a for the tally. Q-416's opening commit 2617b060 has author time `2026-12-02 16:47:15 -0800` and Opened `2026-12-03`, the UTC date. Negative waits are handled by `if (( wait >= 0 )); then waits[$class]=...; else nowait="$nowait $id"; echo "  ⚠ questions.sh: $id: answered $date, before its Opened $opened; counted, but its wait is not" >&2` (`scripts/questions.sh:998-1004`).

**Evidence:** `scripts/questions.sh:990-1004`, `$S/fc-opened-tally.txt`

---

## Claim 16: "A tab is IFS whitespace, so read would collapse an empty field (a missing slug) and shift the summary into it; the unit separator (\037) is not whitespace, so an empty field keeps its place."

**Location:** `scripts/questions.sh:961-963`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an empty slug (with and without a summary) and empty route, Opened and Status at HEAD; does not establish behaviour for a tab inside a field (Claim 18).
**Legibility-target:** for-orchestrator-synthesis

HEAD converts the tabs, `entries="${entries//$'\t'/$'\037'}"`, then reads with `while IFS=$'\037' read -r id route opened status slug _; do` (`:974-975`). An empty slug with a summary is refused (`Q-106: no slug in its heading`, `$S/probe-out.txt`). An empty Status now leaves `status` empty and is refused as malformed (`Q-123: malformed Needs line (... Status '')`, HEAD run of probe2, output inline in the session). Main collapses the empty field (Claim 3).

**Evidence:** `scripts/questions.sh:957-980`, `$S/probe-out.txt`, `$S/head-bats.txt`

---

## Claim 17: "A \037 already in a parsed field would shift the fields after it unseen, so any \037 in the rows stops the count, named by the entry's ID (one in the summary too, though it shifts nothing)." — with the code `r="${entries%%$'\037'*}"; r="${r##*$'\n'}"; die "${r%%$'\t'*}: a \\037 byte, counts' field separator, in its heading, Needs line or summary in $file; nothing counted"`

**Location:** `scripts/questions.sh:963-966`, `:970-972`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ID extraction with the byte in the first row's summary, in a later row's slug, in a third row's Status and in the ID field itself, plus the shift mechanism on the pass-1 script. Does not establish anything for an archive-file `\037` beyond the same code path (the loop runs per file and the message names `$file`).
**Legibility-target:** for-author

The rows are separated by `\n` and no field holds a newline (each comes from one awk line), so `r` is the prefix of the row that holds the first `\037`. Results from `$S/probe-out.txt`:
- first-row summary byte: `Q-101: a \037 byte, ...`
- second-row slug byte: `Q-102: ...`
- third-row Status byte: `Q-103: ...`
- byte in the ID field: the heading `### Q-104 x\037y · ok` gives `parts[1]` = `Q-104 x\037y` (`id = parts[1]`, `:235`), and the message names `Q-104 x:`, the ID-field text up to the byte, not the bare ID.

The message still begins with the ID, and such a heading already fails `check`'s heading regex. So "named by the entry's ID" is right except for this one contrived shape. The shift mechanism is verified: on the pass-1 script (no guard) a Status `OPEN\037merge-x` was counted as a merge with exit 0 (`$S/p1-bats.txt`). All of these refusals exit 1.

**Evidence:** `scripts/questions.sh:232-238`, `:957-975`, `$S/probe-out.txt`, `$S/p1-bats.txt`

---

## Claim 18: "Not covered, as on main: a tab inside a field still splits it, and a tab in Status passes `check` too."

**Location:** `scripts/questions.sh:966-968`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a tab in Status (check passes; counts counts a merge at HEAD and on main) and in a summary (no shift, since the summary is the last field); does not establish other readers' handling.
**Legibility-target:** for-orchestrator-synthesis

At HEAD, `Q-107` with Status `OPEN<TAB>merge-x` gives `counts` → `| merge | 1 | 0 | 0 | - | - |` (exit 0) and `check` → `✓ questions: structure valid, indexes current` (exit 0) (`$S/probe-out.txt`). Main gives the same `| merge | 1 |` (`$S/probe2-out.txt`). The `check` loop reads `while IFS=$'\t' read -r id route opened status slug _; do` (`scripts/questions.sh:434`), so Status is `OPEN` and the slug is `merge-x`. Both pass.

**Evidence:** `scripts/questions.sh:381-523` (cmd_check, read in full), `$S/probe-out.txt`, `$S/probe2-out.txt`

---

## Claim 19: "The substitution is cheap only under the LC_ALL=C set above."

**Location:** `scripts/questions.sh:968-969`
**Type:** Performance / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `export LC_ALL=C` at script top (above `cmd_counts`) and the measured cost difference; does not establish how fast every bash version is.
**Legibility-target:** for-orchestrator-synthesis

`export LC_ALL=C` is at `scripts/questions.sh:84`, at top level and so in force for `cmd_counts`. Measured: 3 ms under C against 1067 ms under C.UTF-8 on today's archive rows (Claim 9).

**Evidence:** `scripts/questions.sh:84`, `$S/time.txt`

---

## Claim 20: Missing-slug case: "A summary line under the heading: a tab-separated read shifted it into the empty slug's place, and the entry was counted." / asserts `Q-020: no slug in its heading; nothing counted` and `Q-021: ...`

**Location:** `test/scripts/questions-counts.bats:176-191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case failing on main and passing at HEAD; does not establish that the Q-021 half fails on main (bats stops at the Q-020 assertion).
**Legibility-target:** for-orchestrator-synthesis

On main: `not ok 12 ... line 182 ... [ "$status" -eq 1 ] ... failed`, with the counted table printed (`$S/main-bats.txt`). At HEAD: `ok` (`$S/head-bats.txt`, 16/16).

**Evidence:** `test/scripts/questions-counts.bats:176-191`, `$S/main-bats.txt`. HEAD command `timeout 300 bats test/scripts/questions-counts.bats`, exit 0, 2026-12-09T19:15:12Z, output `$S/head-bats.txt`.

---

## Claim 21: Separator case: "A \037 in a Status would split it into status OPEN and slug merge-x, and the entry would count as a merge."

**Location:** `test/scripts/questions-counts.bats:193-203`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment's description of a guardless `\037` read (the pass-1 script) and the case failing on main and pass-1 while passing at HEAD. Does not claim main counted it: main refused it as a malformed Needs line.
**Legibility-target:** for-orchestrator-synthesis

The pass-1 script counts the entry (`$S/p1-bats.txt`, exit 0 with a table, merge 5 against the baseline 4). Main fails the case only on the message: `Q-022: malformed Needs line (route 'you: judgment', Opened '2026-11-03', Status 'OPENmerge-x')`, where the terminal drops the byte, so main still refused this shape, with a different message (`$S/main-bats.txt`). HEAD passes.

**Evidence:** `test/scripts/questions-counts.bats:193-203`, `$S/main-bats.txt`, `$S/p1-bats.txt`, `$S/head-bats.txt`

---

## Claim 22: Unreadable-answer case: "A fence that never closes: the answer reader (ANSWER_AWK) reads no entry of the file ("unbalanced"), so Q-001, the first judgment answer in the window, cannot be classed."

**Location:** `test/scripts/questions-counts.bats:205-215`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the iteration order that makes Q-001 the first archive judgment answer in the window and the assertion passing on main and HEAD; does not establish the `odd` or `quoted` branches.
**Legibility-target:** for-orchestrator-synthesis

In `cmd_counts`, the live file goes first: Q-011 is ANSWERED but `[[ "$file" == "$LIVE" || -z "$date" ]] && undated ...; continue` (`scripts/questions.sh:992`). Q-009 (dated 2026-10-25) is skipped by `[[ "$date" < "$since" ... ]] && continue` (`:993`). Q-001 (dated 2026-11-02, judgment route) reaches the ANSWER_AWK call at `:1011`. The case passes on both main and HEAD (`ok 14` in `$S/main-bats.txt` and `$S/head-bats.txt`).

**Evidence:** `test/scripts/questions-counts.bats:22-29`, `:205-215`; `scripts/questions.sh:988-1018`

---

## Claim 23: (Gate) the whole bats file passes at HEAD, and `scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats` passes

**Location:** `test/scripts/questions-counts.bats:1-16 (plan)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two suites unconfined (the confinement probe exits 3); does not establish the rest of the fast suite.
**Legibility-target:** for-automated-gate

`1..16` with 16 ok (`$S/head-bats.txt`). `1..76` with 76 ok and no `not ok` (`$S/run-tests.txt`). Each behaviour-change case fails on its pre-fix script: missing-slug on main, separator on main and on 4341c2c9.

**Evidence:** `$S/head-bats.txt`, `$S/run-tests.txt` (commands, exit codes and times in Claims 12 and 20)

---

## Claim 24a: 15b761a0 body: "cmd_counts read parse_entries' rows with IFS=$'\t'; a tab is IFS whitespace, so an empty slug field collapsed and the summary shifted into it ... Rows are now read with the unit separator (\037) ... Adds bats cases for the missing-slug refusal (with and without a summary) and the unreadable-answer refusal ... the answer date from the archiving commit's local date."

**Location:** commit 15b761a0 message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism, the two `@test`s the commit adds and the answer-date gloss; the Opened half of the same sentence is Claim 24b.
**Legibility-target:** for-orchestrator-synthesis

`git show 15b761a0 -- test | grep '^+@test'` gives the missing-slug and unreadable-answer cases. Mechanism: Claims 3 and 16. Answer date: Claim 14.

**Evidence:** `git show 15b761a0`; `scripts/questions.sh:901`

---

## Claim 24b: 15b761a0 body: "corrects the archive_dates comment: Opened comes from the cycle's UTC iteration stamp"

**Location:** commit 15b761a0 message
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the claim as a rule about Opened; does not need fixing in history, because 83bf05d8's body says it corrects this one.
**Legibility-target:** for-orchestrator-synthesis

Of 186 openings that straddle UTC midnight, 180 carry the local date and only 6 the UTC date (Claim 6a). 83bf05d8 says "This corrects the body of 15b761a0 too", and A1 there gives the right proportion. Immutable history, already corrected in-branch, so no action is needed.

**Evidence:** `$S/fc-opened-tally.txt`; `git log -1 --format=%B 83bf05d8`

---

## Claim 25: 444f5853: "docs: research doc and FP-209 for the counts missing-slug refusal ... FP-209 records the IFS-whitespace collapse of an empty field."

**Location:** commit 444f5853 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files the commit touches and FP-209's subject; does not re-verify the research doc as it stood then.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 444f5853` lists `docs/failure-patterns.md | 1 +` and the research doc `| 29 +++`. FP-209's text is Claim 1.

**Evidence:** `git show --stat 444f5853`, `docs/failure-patterns.md:351`

---

## Claim 26: 4341c2c9, fbc44a35, 687f1d8a: "style(questions): rewrap the ... comment(s)"

**Location:** commits 4341c2c9, fbc44a35, 687f1d8a
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each commit changes only line breaks inside comments in `scripts/questions.sh`; does not establish anything about wrap width.
**Legibility-target:** for-orchestrator-synthesis

`git show <c> --word-diff=porcelain` shows only `+#` and `-#` tokens (comment line starts) for all three, and each `--stat` touches only `scripts/questions.sh`.

**Evidence:** Command `git show {4341c2c9,fbc44a35,687f1d8a} --word-diff=porcelain --format= | grep -E '^[-+][^-+]'`, exit 0, ≈2026-12-09T19:19Z (output inline: only `+#`/`-#` lines).

---

## Claim 27a: 83bf05d8 body: "Opened is usually the archiving commit's local date"

**Location:** commit 83bf05d8 message
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this phrase only; 4cdad66f's body corrects it, so no action is needed beyond confirming that.
**Legibility-target:** for-orchestrator-synthesis

Opened follows the opening commit, not the archiving commit. Example: Q-439 was opened by b58e38e0 on local date 2026-12-08, and Opened is 2026-12-08 (Claim 6a). 4cdad66f's body says "A4: Opened is usually its opening commit's local date (the body of 83bf05d8 wrongly said the archiving commit's; this corrects it)", which is what the brief asked to check.

**Evidence:** `git log -1 --format=%B 83bf05d8`, `git log -1 --format=%B 4cdad66f`, `$S/fc-opened-tally.txt`

---

## Claim 27b: 83bf05d8 body, the rest: "(Q-227, Q-228, Q-416 to Q-419) ... This corrects the body of 15b761a0 too. A2: a \037 byte ... now stops the count, with a bats case that fails on the pass-1 script. C1-C3: research doc grep list, tab-in-field residual, LC_ALL=C cost note. Adds the pass-1 review reports and rubric. ... The \037 refusal is new (H2), beyond the brief's list."

**Location:** commit 83bf05d8 message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six-entry list, the A2 test outcome on 4341c2c9 and the files touched; does not re-verify 83bf05d8's own interim comment text (later replaced).
**Legibility-target:** for-orchestrator-synthesis

The UTC list matches `$S/fc-opened-tally.txt`. The separator case fails on 4341c2c9 (`$S/p1-bats.txt`). `--stat` shows four `*-p1.md` review reports and the rubric, the research doc (12 lines changed), `scripts/questions.sh` and the bats file. The research diff adds the FP-199 and FP-208 hits (C1), the tab residual (C2) and the `LC_ALL=C` note (C3).

**Evidence:** `git show --stat 83bf05d8`, `git show 83bf05d8 -- docs/working scripts`, `$S/p1-bats.txt`

---

## Claim 28: 4cdad66f body: "A3: the counts comment and research doc said `check` refuses a tab inside a field; a tab in Status passes check and counts too, as on main. Both now say it is not covered ... A4: ... C5, C6: the \037 refusal now names the entry's ID and says the byte is in its heading, Needs line or summary (the fields counts reads); the header's refusal list says the same. Adds the pass-2 review reports. ... other subcommands read the same rows the same way."

**Location:** commit 4cdad66f message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each A/C item against the 4cdad66f diff and execution. "The header's refusal list says the same" holds for the header's wording but not for the parenthetical qualifier (Claim 13). Does not establish that the research doc's Findings bullet was updated for A4: it was not (Claim 6b).
**Legibility-target:** for-orchestrator-synthesis

The pre-4cdad66f comment said `(a tab inside a field still splits it, as before; \`check\` refuses that)`. After 4cdad66f it says `Not covered, as on main: a tab inside a field still splits it, and a tab in Status passes \`check\` too` (`scripts/questions.sh:966-968`), and the research doc's line 21 says the same. The tab-in-Status behaviour is in Claim 18. The ID naming is in Claim 17. `--stat` lists the four `*-p2.md` reports. The other `IFS=$'\t'` readers are in Claim 7.

**Evidence:** `git show 4cdad66f`, `scripts/questions.sh:876-893`, `:961-975`

---

## Claim 29: Brief acceptance criteria AC1-AC5 against the branch (AC1: "An entry with an empty slug is refused ... whether or not its summary is empty ... Every other refusal and every count stays as it is." AC2: a case per refusal, each failing on main where a behaviour change, each naming the entry. AC3: Opened from the UTC stamp. AC4: tests, probe, lint. AC5: usage text.)

**Location:** `main:docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md` (Acceptance criteria 1-5)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers AC1, AC2, AC4 and AC5 as delivered and AC3's deviation as disclosed. Two departures from AC1's "every other refusal and every count stays as it is" were disclosed in 83bf05d8's Notes ("The \037 refusal is new (H2), beyond the brief's list"): a summary-only `\037` that main counted now stops the count, and a Status-borne `\037` that main refused as a malformed Needs line now gets the `\037` refusal. AC6 (review loop and merge entry) and the brief-status edit happen at merge and are not established.
**Legibility-target:** for-orchestrator-synthesis

- AC1: Claims 16 and 20. Every pre-existing count case still passes (`$S/head-bats.txt`, 16/16).
- AC2: missing-slug fails on main (Claim 20). Unreadable-answer is not a behaviour change and passes on main (Claim 22). Both assert the ID. A third case, the separator, was added.
- AC3: the literal wording ("Opened comes from the cycle's UTC iteration stamp") is false of the history (Claim 6a). The comment states what the history shows, and research `:11` and 83bf05d8 record the deviation.
- AC4: Claim 12.
- AC5: Claim 11.

The departures from main are executed in Claim 9 and Claim 21.

**Evidence:** `git show main:docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md`, `$S/head-bats.txt`, `$S/probe4-out.txt`, `$S/main-bats.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 24b** (commit 15b761a0 body): states Opened comes from the UTC stamp as a rule (180 of 186 are local). Already corrected by 83bf05d8's body; history only, no action.
- **Claim 27a** (commit 83bf05d8 body): "Opened is usually the archiving commit's local date". It is the opening commit's. Already corrected by 4cdad66f's body; history only, no action.

### Stale
- **Claim 6b** (`docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`): still says the comment calls Opened "usually the same local date" (pass-1 wording, read as the archiving commit's); the comment now says "its opening commit's local date". The research doc was not updated for A4.

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:12`): the list of other `IFS=$'\t'` readers of `parse_entries` rows omits `archive` (`scripts/questions.sh:595`). It reads only Status, so an empty slug does not affect it.
- **Claim 13** (`scripts/questions.sh:878-883`): "a \037 byte ... in an entry's heading, Needs line or summary" stops the count only in the fields `parse_entries` captures. A `\037` in a third ` · ` heading part or an extra Needs field is counted (exit 0, harmlessly). Add "(the fields counts reads)" as in 4cdad66f's body.
- **Claim 17** (`scripts/questions.sh:963-972`): "named by the entry's ID" holds except when the `\037` is in the heading's ID part itself (`### Q-104 x\037y · ok`), where the message names `Q-104 x`. A contrived shape, which `check`'s heading regex also refuses.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to the output path given at the end of this prompt, structured per the code-fact-check skill, with Commit: 4cdad66f at the top.
- Answered: yes. All five focus areas were checked, the behaviour-change bats cases were run against main and the pass-1 script, and the two-suite gate gave 76/76.
- Out of scope: docs/reviews/ artifacts (context only); AC6 and the brief status edit (merge-time); the failure-patterns vocabulary count tables.
- Escalate: Claim 6b (one stale sentence in the research doc) and the Mostly-accurate qualifiers in Claims 7 and 13. None blocks the merge.
- Decisions I made: I took my replicate number as 2 from the output path's `-r2`. My first scratch files went to `fc-final-3/`, which another replicate also uses, so I moved my own files to `fc-final-2/` and re-ran the run-tests, probe and lint commands there. A few probe outputs still print `fc-final-3/` paths. Every report reference points at `fc-final-2/`. I did not update `docs/reviews/hallucination-patterns.md`, because neither Incorrect verdict is a fabricated symbol and the brief said to edit nothing but this report.
