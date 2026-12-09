Commit: 687f1d8a

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-09-counts-refusal-tests-and-comment`, branch `fix/counts-refusal-tests-and-comment`)
**Scope:** review-fix loop pass 2, `git diff 4341c2c9..687f1d8a` (scripts/questions.sh, test/scripts/questions-counts.bats, docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md, commit bodies of 83bf05d8, fbc44a35, 687f1d8a). The pass-1 review reports added in 83bf05d8 are review artifacts, not claims under check.
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-09 (executions 19:06Z-19:08Z UTC)
**Total claims checked:** 20
**Summary:** 13 verified, 4 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

`$S` below is `/tmp/claude-1000/s/725168986789/scratchpad/2026-12-09-counts-refusal-tests-and-comment/fc-p2`. `<wt>` is the worktree. Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read; no claim below matches a logged pattern (the closest family, test tallies in commits, checked out: see Claim 6).

## Executions

| ID | Command | Cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 300 bats test/scripts/questions-counts.bats` | `<wt>` (HEAD 687f1d8a) | 0 | 19:06:02Z | `$S/bats-head.txt` (16 ok) |
| E2 | `git archive 4341c2c9 \| tar -x -C $S/old`, HEAD's `test/scripts/questions-counts.bats` copied in, `timeout 300 bats test/scripts/questions-counts.bats` | `$S/old` | 1 | 19:06:05Z | `$S/bats-old.txt` (only test 13, the new separator case, fails) |
| E3 | `$S/probe.sh <script> <name> <heading> <needs> <summary> [<body>]`: fresh repo with one live entry, then `counts --since 2026-11-01` and `check` (cases: baseline, tab in slug/Status/route/Opened, trailing tab in Status, `\037` in summary, body only, summary past byte 107, Status) | `$S/p-<name>` | per case in output | 19:06:20Z | `$S/probe-out.txt` |
| E4 | Same fixture built with `questions.sh init` + `index` (so `check` has an index to compare), entries with Status `OPEN`, `OPEN<TAB>merge-x`, `OPEN<TAB>`; `check`, then `counts` | `$S/i-<name>` | check 0 for all three | 19:06:34Z | `$S/probe-out3.txt` (also `$S/probe-out2.txt`: the old script on the tab-in-Status case) |
| E5 | `git log --reverse -S'### Q-NNN ' -- docs/working/questions.md` per ID, then the adding commit's `%as`, its UTC date and the first-written `Opened:` | `<wt>` | 0 | 19:06:50Z | `$S/opened-spot.txt` |
| E6 | `rg -n -i 'ifs\|delimiter-handling\|empty-field\|field-shift\|questions\.sh\|ask-counter\|missing-slug' docs/failure-patterns.md`, FP IDs extracted | `<wt>` | 0 | 19:07:00Z | inline FP list reproduced in Claim 3 (`FP-080 FP-101 FP-122 FP-144 FP-169 FP-199 FP-208 FP-209`) |
| E7 | `timeout 500 scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats` | `<wt>` | 0 | 19:07:15Z | `$S/run-tests.txt` (76 ok, 0 not ok) |
| E8 | `$S/subst.sh docs/working/questions-archive.md` under `LC_ALL=C` and `LC_ALL=C.UTF-8` (times `${e//$'\t'/$'\037'}` on 161,487 bytes of row-shaped text) | `<wt>` | 0 | 19:07:47Z | `$S/subst-out.txt` (C 16 ms, C.UTF-8 247 ms) |
| E9 | `git diff --word-diff=porcelain <c>^ <c>` for fbc44a35 and 687f1d8a | `<wt>` | 0 | 19:08Z | inline: the only changed tokens are `#` comment markers |
| E10 | old script (4341c2c9), bats fixture `setup()` only, `counts --since 2026-11-01` with no added entry | `$S/old` | 0 | 19:08Z | `$S/baseline-merge.txt` (`\| merge \| 4 \|`) |

---

## Claim 1: "the pass-1 fact-check found that true of only 6 of the 186 entries whose adding commit straddled UTC midnight (Q-227, Q-228, Q-416 to Q-419); the other 180 carry the local date. No script writes Opened. ... A deviation from AC3's literal wording"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six named IDs being UTC-dated while recent straddling entries are local-dated, the absence of an Opened writer in scripts/skills/hooks, and AC3's wording; does not establish the 186/180 totals independently (taken from pass-1's E9 artifact, not re-run here).
**Legibility-target:** for-orchestrator-synthesis

E5 output (`$S/opened-spot.txt`), quoted: `Q-416 2617b0602 local=2026-12-02 utc=2026-12-03 Opened:** 2026-12-03`, the same shape for Q-227, Q-228 (907d762b1), Q-417, Q-418, Q-419, against `Q-439 b58e38e05 local=2026-12-08 utc=2026-12-09 Opened:** 2026-12-08` and Q-440 likewise. The pass-1 report records the totals: `differ-days: opened=utc 6 opened=local 180 other 0` (`docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-p1.md:106`). No writer: `rg -n 'Opened:' scripts skills hooks` hits only readers and comments, among them `Opened: is written by hand (no script writes` (`scripts/lib/dev-cycle-read.sh:1265`). AC3 on main's brief: `3. The \`archive_dates\` comment says Opened comes from the cycle's UTC iteration stamp` (`docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md:21`), so the doc's "deviation" label is accurate.

**Evidence:** `$S/opened-spot.txt`, `docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-p1.md:106`, `scripts/lib/dev-cycle-read.sh:1265`, `docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md:21`

---

## Claim 2: "`check` still catches an empty slug through its heading regex (its own missing-slug line has the FP-209 shape); `index` (lines ~541, ~548) builds the anchor from the summary and `open` prints the summary in the slug column"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three readers' use of `IFS=$'\t'` and which variable lands in the anchor/slug column; does not establish any other `parse_entries` consumer (`migrate`, `archive`) beyond what the doc names.
**Legibility-target:** for-orchestrator-synthesis

`check`: heading regex `if [[ ! "$line" =~ ^\#\#\#\ Q-[0-9]{3}\ ·\ [a-z0-9-]+$ ]]` (`scripts/questions.sh:428`), then `while IFS=$'\t' read -r id route opened status slug _` with `if [[ -z "$slug" ]]` (`scripts/questions.sh:434-448`), so the latter has the collapse shape. `index`: `while IFS=$'\t' read -r id route opened _ slug summary` then `"$id" "${id,,}" "$slug" ...` (`scripts/questions.sh:541-543`) and `while IFS=$'\t' read -r id _ opened _ slug summary` (`scripts/questions.sh:548-550`). `open`: `while IFS=$'\t' read -r id route _ _ slug _; do ... printf '%s  %-16s  %s\n' "$id" "$route" "$slug"` (`scripts/questions.sh:792-795`). Each collapses an empty slug so the summary lands in `slug`.

**Evidence:** `scripts/questions.sh:428`, `scripts/questions.sh:434-448`, `scripts/questions.sh:535-551`, `scripts/questions.sh:785-797`

---

## Claim 3: "hits were other delimiter bugs, FP-080, FP-101, FP-122, FP-144, FP-169, FP-199, FP-208, none about IFS-whitespace collapse"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hit list for the stated grep over `docs/failure-patterns.md` (FP-209 is the branch's own entry); does not establish the "none about IFS collapse" reading for each hit beyond FP-199 and FP-208's symptom lines.
**Legibility-target:** for-author

E6 returned `FP-080 FP-101 FP-122 FP-144 FP-169 FP-199 FP-208 FP-209`. FP-199's symptom begins `a-path-a-repo-sets-held-a-line-break-...` (`docs/failure-patterns.md:341`) and FP-208's `board-answer-classified-the-answers-file-from-suffix-...` (`docs/failure-patterns.md:350`): neither is IFS collapse. Pass-1's C1 omission is fixed.

**Evidence:** `docs/failure-patterns.md:341`, `docs/failure-patterns.md:350`, E6

---

## Claim 4a: "a file holding one stops the count with its own refusal and bats case"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:21`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `\037` in a heading, Needs-line field or the summary's first 107 bytes; does not hold for a `\037` elsewhere in the file (same finding as Claim 7).
**Legibility-target:** for-author

Precise version: a `\037` in a field `parse_entries` emits stops the count. See Claim 7 for the executed cases (body-only and past-truncation `\037` counted, exit 0).

**Evidence:** `$S/probe-out.txt`, `scripts/questions.sh:967`

---

## Claim 4b: "Residual, unchanged from main: a tab typed inside a field still splits it; `check` refuses those shapes."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:21`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Same defect as Claim 9c (a tab in Status passes `check`); the "unchanged from main" half is Verified.
**Legibility-target:** for-author

See Claim 9c for the evidence. "Unchanged from main" holds: the 4341c2c9 script also counts a Status `OPEN<TAB>merge-x` as a merge (`$S/probe-out2.txt`: `| merge | 1 | 0 | 0 | - | - |`, rc=0).

**Evidence:** `$S/probe-out.txt`, `$S/probe-out2.txt`, `$S/probe-out3.txt`

---

## Claim 4c: "The substitution is cheap only under the script's `LC_ALL=C` (3 ms today; quadratic under a UTF-8 locale, per the pass-1 performance review)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:21`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the citation matching the pass-1 performance review and the direction of the locale gap on this host; does not re-establish the quadratic growth exponent.
**Legibility-target:** for-orchestrator-synthesis

The review says `3 ms for the substitution on the current archive` and `In the UTF-8 locale it is clearly quadratic` (`docs/reviews/performance-review-2026-12-09-counts-refusal-p1.md:29`, `:48`). E8 on a 161 KB row-shaped string: `locale=C bytes=161487 ms=16`, `locale=C.UTF-8 bytes=161487 ms=247` (`$S/subst-out.txt`).

**Evidence:** `docs/reviews/performance-review-2026-12-09-counts-refusal-p1.md:29`, `docs/reviews/performance-review-2026-12-09-counts-refusal-p1.md:48`, `$S/subst-out.txt`

---

## Claim 5: "Tests: three `@test`s next to the other refusal cases; ... the separator-byte case (added after review) fails on the pass-1 script (exit 0, counted)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch's added `@test` count and the new case failing at 4341c2c9 by counting the entry; does not establish the missing-slug case's behavior on main (pass 1's scope).
**Legibility-target:** for-orchestrator-synthesis

`git diff main...HEAD -- test/scripts/questions-counts.bats | grep '^+@test'` lists three: the missing-slug, separator-byte and unreadable-answer cases (paraphrased — no quote available because the evidence is inline command output). E2: `not ok 13 counts refuses a file holding its field separator byte instead of shifting fields`, failing at `` `[ "$status" -eq 1 ]` `` with the table printed and `| merge | 5 | 2 | 2 | 1 | 1 |` (`$S/bats-old.txt`), against a fixture baseline of `| merge | 4 |` (E10, `$S/baseline-merge.txt`): the entry was counted as a merge.

**Evidence:** `test/scripts/questions-counts.bats:193-202`, `$S/bats-old.txt`, `$S/baseline-merge.txt`

---

## Claim 6: "`scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats`: 75 ok, 0 not ok at 444f5853; 76 ok, 0 not ok after the pass-1 fixes."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 76 at HEAD 687f1d8a; does not re-run the 75 at 444f5853 (outside this range; 76 = 75 + the one new case is consistent).
**Legibility-target:** for-orchestrator-synthesis

E7: exit 0, `grep -c '^ok'` 76, `grep -c '^not ok'` 0, last line `ok 76 the Gloss every reference rule is defined once and all three pointers name it` (`$S/run-tests.txt`).

**Evidence:** `$S/run-tests.txt`

---

## Claim 7: "a file it cannot read or that holds a \037 byte (its field separator) ... stops the count"

**Location:** `scripts/questions.sh:879-882`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which `\037` placements stop `counts`; does not establish whether refusing a summary-only `\037` (which shifts no read field) is wanted.
**Legibility-target:** for-author

The guard tests the parsed rows, not the file: `[[ "$entries" != *$'\037'* ]] || die "$file holds a \\037 byte, counts' field separator; nothing counted"` (`scripts/questions.sh:967`), where `entries="$(parse_entries "$file")"` (`:959`) carries only id, route, opened, status, slug and a summary cut at 107 bytes (`summary = substr(summary, 1, 107)`, `scripts/questions.sh:255`; function read `:223-276`). E3: `\037` in Status and in the summary refuse (rc=1); `us-body-only` (a later bullet line) and `us-summary-past-107` count normally, `| real choice | 1 |`, rc=0 (`$S/probe-out.txt`). Neither unrefused case can shift a field, so the conclusion holds for every case that matters. Precise version: "a file whose parsed entry fields hold a \037 byte".

**Evidence:** `scripts/questions.sh:223-276`, `scripts/questions.sh:959-967`, `$S/probe-out.txt`

---

## Claim 8: "An entry's Opened is usually that same local date, but the cycle has written some from its UTC iteration stamp instead (Q-416), so the two can disagree by a day"

**Location:** `scripts/questions.sh:888-891`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers local-vs-UTC Opened dates and Q-416 being UTC-dated; does not endorse the literal antecedent of "that same local date", the archiving commit's date (see below and Claim 11a).
**Legibility-target:** for-author

The sentence follows `its earliest author date (in the author's own offset, the archiving commit's local date)` (`scripts/questions.sh:886-887`), so "that same local date" literally names the archiving commit's date. Opened is the date of the commit that opened the entry, not the one that archived it: Q-416's Opened `2026-12-03` comes from 2617b0602, which added it to questions.md (`$S/opened-spot.txt`). The two usually differ by the wait. The intended sense, the same local clock, is right, and so are Q-416 and "can disagree by a day": E5 shows `Q-416 ... local=2026-12-02 utc=2026-12-03 Opened:** 2026-12-03`. Precise version: "An entry's Opened is usually its opening commit's local date too, but ...".

**Evidence:** `scripts/questions.sh:884-893`, `$S/opened-spot.txt`

---

## Claim 9a: "the unit separator (\037) is not whitespace, so an empty field keeps its place"

**Location:** `scripts/questions.sh:961-963`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an empty slug with or without a summary (the bats case), plus a trailing-tab Status where the empty field reaches `slug`; does not cover fields holding a tab (Claim 9c).
**Legibility-target:** for-orchestrator-synthesis

`entries="${entries//$'\t'/$'\037'}"` then `while IFS=$'\037' read -r id route opened status slug _` (`scripts/questions.sh:968-969`). E1: `ok 12 counts refuses an entry with no slug by its ID, whether or not it has a summary` (`$S/bats-head.txt`). E3 `tab-status-trailing`: `Q-022: no slug in its heading; nothing counted` (`$S/probe-out.txt`), the empty field after `OPEN<TAB>` keeping its place.

**Evidence:** `scripts/questions.sh:968-969`, `$S/bats-head.txt`, `$S/probe-out.txt`

---

## Claim 9b: "A \037 already in the file would shift fields unseen, so it stops the count"

**Location:** `scripts/questions.sh:963-965`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same finding as Claim 7, at the guard itself; does not cover `check`, which flags a `\037` in Status (`invalid status 'OPEN<US>merge-x'`) but not one in the summary.
**Legibility-target:** for-author

The guard sees only `parse_entries` output (`scripts/questions.sh:967`; see Claim 7). Two things are imprecise. A `\037` outside the parsed fields is "in the file" but neither shifts anything nor stops the count (E3 `us-body-only`, rc=0). A `\037` only in the summary stops the count although it reaches the discarded `_` and shifts no field `counts` reads (E3 `us-summary`, rc=1). Precise version: "a \037 in a parsed field could shift fields unseen, so one stops the count".

**Evidence:** `scripts/questions.sh:967-969`, `$S/probe-out.txt`

---

## Claim 9c: "(a tab inside a field still splits it, as before; `check` refuses that)"

**Location:** `scripts/questions.sh:965-966`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a tab in the slug, route, Opened and Status (including a trailing one); "as before" is Verified; does not establish whether `check` should refuse a tab in Status.
**Legibility-target:** for-author

`check` refuses a tab in the slug (`malformed entry heading: ### Q-022 · pick	me`, from the heading regex at `scripts/questions.sh:428`), the route (`invalid Opened date 'x'`) and Opened (`invalid status 'x'`) (`$S/probe-out.txt`). It does not refuse a tab in Status. `check` reads the row with `while IFS=$'\t' read -r id route opened status slug _` (`scripts/questions.sh:434`), so `OPEN<TAB>merge-x` gives status `OPEN` and slug `merge-x`. Every field test passes, and the heading `### Q-022 · pick-me` is valid. E4, on a properly indexed fixture: `✓ questions: structure valid, indexes current`, rc=0 for Status `OPEN<TAB>merge-x` and for `OPEN<TAB>` (`$S/probe-out3.txt`). For the same entry, `counts` counts `| merge | 1 |`, rc=0, at HEAD (`$S/probe-out.txt`, `tab-status`) and at 4341c2c9 (`$S/probe-out2.txt`). That is the A2 mis-count, with a tab in place of the `\037`, and neither command reports it. (A trailing `OPEN<TAB>` is refused by `counts` as a missing slug but passes `check`, whose `run: check` hint then finds nothing.)

**Evidence:** `scripts/questions.sh:428`, `scripts/questions.sh:434-448`, `$S/probe-out.txt`, `$S/probe-out2.txt`, `$S/probe-out3.txt`

---

## Claim 9d: "The substitution is cheap only under the LC_ALL=C set above."

**Location:** `scripts/questions.sh:966`
**Type:** Configuration / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `LC_ALL=C` being exported at top level before dispatch and the locale gap on this host; does not establish behavior when a caller sources the script with a different locale (it is executed, not sourced, by the dev cycle).
**Legibility-target:** for-orchestrator-synthesis

`export LC_ALL=C` (`scripts/questions.sh:84`) runs at top level under `set -euo pipefail` (`:75`), before the dispatch `case "${1:-}" in` (`:1034`). `grep -n LC_ALL` finds no other assignment, only `:82` and `:966` (paraphrased — no quote available because the claim covers absence of a reassignment). E8: 16 ms under C against 247 ms under C.UTF-8 on the same input (`$S/subst-out.txt`).

**Evidence:** `scripts/questions.sh:75-84`, `scripts/questions.sh:1034`, `$S/subst-out.txt`

---

## Claim 10: `die "$file holds a \\037 byte, counts' field separator; nothing counted"` names the file by full path

**Location:** `scripts/questions.sh:967`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message text and that `$file` is the absolute `$LIVE`/`$ARCHIVE` path; does not cover `QUESTIONS_LIVE`/`QUESTIONS_ARCHIVE` overrides holding relative paths (printed as given).
**Legibility-target:** for-orchestrator-synthesis

`LIVE="${QUESTIONS_LIVE:-$PROJECT_ROOT/docs/working/questions.md}"` (`scripts/questions.sh:104`), iterated by `for file in "$LIVE" "$ARCHIVE"` (`:956`). E3 output: `✗ questions.sh: /tmp/claude-1000/.../p-us-status/docs/working/questions.md holds a \037 byte, counts' field separator; nothing counted` with a literal backslash-0-3-7 (`$S/probe-out.txt`), rc=1. The bats assertion `*"questions.md holds a \\037 byte, counts' field separator; nothing counted"*` (`test/scripts/questions-counts.bats:200`) matches that suffix.

**Evidence:** `scripts/questions.sh:104-105`, `scripts/questions.sh:956-967`, `test/scripts/questions-counts.bats:200`, `$S/probe-out.txt`

---

## Claim 11: "A \037 in a Status would split it into status OPEN and slug merge-x, and the entry would count as a merge."

**Location:** `test/scripts/questions-counts.bats:194-195`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 4341c2c9 script's behavior on the test's entry; at HEAD the case is refused (E1 ok 13).
**Legibility-target:** for-orchestrator-synthesis

E2 at 4341c2c9 prints `| merge | 5 | 2 | 2 | 1 | 1 |` for the test's window, against `| merge | 4 |` for the fixture without Q-022 (E10). `ask_class` gives `merge` for slug `merge-*`: `elif [[ "$2" == merge-* ]]; then printf merge` (`scripts/questions.sh:912`; function `:909-915` read).

**Evidence:** `test/scripts/questions-counts.bats:193-202`, `scripts/questions.sh:909-915`, `$S/bats-old.txt`, `$S/baseline-merge.txt`

---

## Claim 12a: Commit 83bf05d8 body — "Opened is usually the archiving commit's local date ... This corrects the body of 15b761a0 too."

**Location:** commit `83bf05d8` (message body, A1 paragraph)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which commit's date Opened usually carries; the local-vs-UTC point and the six IDs are Claim 12b.
**Legibility-target:** for-author

Opened is written when the entry is opened: Q-416's Opened `2026-12-03` matches the UTC date of 2617b0602, which added it to questions.md, and Q-439's `2026-12-08` matches the local date of its adding commit b58e38e05 (`$S/opened-spot.txt`). Neither is the archiving commit's date. If Opened usually equalled the archive date, waits would usually be 0. The fixture's first test expects median waits of 1 and 1.5 days (`test/scripts/questions-counts.bats:61-63`). The commit presents itself as the correction of 15b761a0's body, so the record of that correction is itself off. Precise version: "Opened is usually the opening commit's local date".

**Evidence:** `$S/opened-spot.txt`, `test/scripts/questions-counts.bats:58-64`

---

## Claim 12b: Commit 83bf05d8 body — "the cycle has written some from its UTC iteration stamp (Q-227, Q-228, Q-416 to Q-419), so the two can disagree by a day"; Notes: "AC3's literal wording ("Opened comes from the cycle's UTC iteration stamp")"; "Adds the pass-1 review reports and rubric"

**Location:** commit `83bf05d8` (message body)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six IDs, the AC3 quote and the added reports; the "from its UTC iteration stamp" source is inferred by pass 1 from matching dates, not traced to a writer.
**Legibility-target:** for-orchestrator-synthesis

All six IDs show `Opened` = the adding commit's UTC date (`$S/opened-spot.txt`). AC3 reads `says Opened comes from the cycle's UTC iteration stamp` (`docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md:21`). `git diff --stat 4341c2c9..687f1d8a` adds the api-consistency, fact-check, performance and security p1 reports and the rubric under docs/reviews/ (paraphrased — no quote available because the evidence is diffstat output).

**Evidence:** `$S/opened-spot.txt`, `docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md:21`

---

## Claim 12c: Commit 83bf05d8 body — "A2: a \037 byte already in a questions file would shift counts' fields unseen (a Status "OPEN\037merge-x" counted as a merge), so such a file now stops the count, with a bats case that fails on the pass-1 script."

**Location:** commit `83bf05d8` (message body, A2 paragraph)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Status example and the bats case's pass/fail; "such a file" carries Claim 7's imprecision (only a `\037` in a parsed field stops the count).
**Legibility-target:** for-orchestrator-synthesis

E1: `ok 13 counts refuses a file holding its field separator byte instead of shifting fields` (`$S/bats-head.txt`). E2: `not ok 13` at 4341c2c9 with merge counted 5 against a baseline of 4 (`$S/bats-old.txt`, `$S/baseline-merge.txt`).

**Evidence:** `$S/bats-head.txt`, `$S/bats-old.txt`, `$S/baseline-merge.txt`

---

## Claim 13: Commits fbc44a35 and 687f1d8a — "style(questions): rewrap the counts and archive_dates comments" / "rewrap the counts header comment"

**Location:** commits `fbc44a35`, `687f1d8a`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that neither commit changes a word or a code line; does not judge the wrapping.
**Legibility-target:** for-orchestrator-synthesis

E9: in `git diff --word-diff=porcelain`, every added or removed token in both commits is a bare `#`. No non-comment line changed (`git diff <c>^ <c> | grep -E '^[-+][^-+#]'` with comment lines excluded prints nothing). Both touch only `scripts/questions.sh` (6+/6- and 4+/3-) (paraphrased — no quote available because the evidence is diff output run inline).

**Evidence:** `scripts/questions.sh:870-893`, `scripts/questions.sh:960-966`

---

## Claims Requiring Attention

### Incorrect
- **Claim 4b** (`docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:21`): "`check` refuses those shapes" is false for a tab in Status. Say `check` refuses a tab in the slug, route or Opened, but not in Status.
- **Claim 9c** (`scripts/questions.sh:965-966`): "`check` refuses that" is false for a tab in Status. `OPEN<TAB>merge-x` passes `check` (rc=0) and `counts` counts it as a merge (rc=0), the A2 mis-count with a tab. Same before the branch.
- **Claim 12a** (commit 83bf05d8 body): "Opened is usually the archiving commit's local date". Opened is the opening commit's date. History cannot be edited, so record the correction where the next commit or the marker can carry it.

### Mostly Accurate
- **Claim 4a / Claim 7** (`scripts/questions.sh:879-882`, research doc :21): only a `\037` in a field `parse_entries` emits stops the count, not any `\037` in the file.
- **Claim 8** (`scripts/questions.sh:888-891`): "that same local date" literally names the archiving commit's date. Say "its opening commit's local date too".
- **Claim 9b** (`scripts/questions.sh:963-965`): the guard also refuses a summary-only `\037`, which shifts no read field, and misses `\037` outside parsed fields. Say "a \037 in a parsed field".

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-p2.md, structured per the code-fact-check skill, with Commit: 687f1d8a at the top and `**Replication:** k=1 (loop pass, decision 031)` in the header.
- Answered: yes. All four brief items were checked, with execution (bats at HEAD and at 4341c2c9, tab and `\037` probes against both `counts` and `check`, Opened spot check, run-tests 76 ok).
- Out of scope: the pass-1 review reports added in 83bf05d8 (artifacts, not claims); re-deriving the 186/180 Opened totals (pass-1 E9, spot-checked on 8 IDs).
- Escalate: Claim 9c / 4b. A tab in Status (`OPEN<TAB>merge-x`) passes `check` and is counted as a merge by `counts`. The new comment and the research doc say `check` refuses it. Fix the comment, or widen the refusal. Claim 12a: the fix commit's body misstates which commit's date Opened carries.
- Decisions I made: I verdicted the archive_dates comment's "that same local date" Mostly accurate (ambiguous antecedent, right intent) but the commit body's explicit "archiving commit's local date" Incorrect.
