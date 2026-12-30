# Code Fact-Check Report

Commit: d19fe28c

**Repository:** /workspace/.worktrees/wt-2026-12-29-questions-script-two-fixes
**Scope:** `git diff main...HEAD` at d19fe28c, less docs/reviews/
**Checked:** 2026-12-29
**Total claims checked:** 27
**Summary:** 22 verified, 2 mostly accurate, 1 stale, 0 incorrect, 2 unverifiable

No claim matches a pattern logged in `docs/reviews/hallucination-patterns.md`. No hallucination entry is due.

**Execution provenance (applies to every "executed" claim below).** The scripts and captured output are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/fc3/`. The old script is `git show 01a51b2e:scripts/questions.sh` with `scripts/lib` beside it. All probes ended and nothing is left running.

| Tag | Command (cwd = that directory) | Exit | Start | Output |
|---|---|---|---|---|
| P1 | `timeout 100 bash p1.sh`: old and new `next-id` on 23 headings and 15 odd-file cases, bash and grep facts, subscripts, `archive`, `check` | 0 | 2026-12-29 17:46:05 PST | `p1.out` |
| P2 | `timeout 580 bash p2.sh`: `counts` old and new, past commits, new tests on the old script, the three test files, confine probe, lint | 0 | 2026-12-29 17:46:10 PST | `p2.out` |
| P3 | `timeout 580 bash p3.sh`: my own payload sweep, 3528 runs | 0 | 2026-12-29 17:46:10 PST | `p3.out` |

---

## Claim 1: FP-227 line, against the file's own schema

**Location:** `docs/failure-patterns.md:370`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers form, numbering, vocabulary and the ref path; does not establish that the symptom tokens are the best grep terms.
**Legibility-target:** for-orchestrator-synthesis

It is the next number after FP-226, one line, with hyphenated fields. Both categories are in the file's tables: `untrusted-interpolation` is "untrusted text reached a shell or command string", and `structural-parse` is listed. The ref file exists.

**Evidence:** `docs/failure-patterns.md:18-35`, `docs/failure-patterns.md:369-370`

---

## Claim 2: "Four of the five new tests fail there: three for `next-id`, one for `counts`. The fifth … pins what already worked. All five pass now."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two quoted bats commands on both scripts; the `-f next-id` filter also selects three older tests, which pass on both.
**Legibility-target:** for-orchestrator-synthesis

On the old script P2 shows `not ok` 3, 4 and 5 for `next-id`, `ok 6` for the Q-001 case, and `not ok 1` for `counts`. On the branch all pass.

**Evidence:** P2 (`p2.out`), `test/questions-doc.bats:250-311`, `test/scripts/questions-counts.bats:328-358`

---

## Claim 3: The reproduction table (heading, old result, new result)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:14-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all seven headings in the table's five rows, each alone beside Q-003; does not establish other malformed shapes (see claim 17).
**Legibility-target:** for-orchestrator-synthesis

Every cell reproduced: file M created and exit 1; `follow: unbound variable`; Q-083; Q-004 three times; Q-001 for 2^64. The new script gives Q-042, or a refusal naming the ID.

**Evidence:** P1 (`p1.out`)

---

## Claim 4: "old and new agree on the questions files of 60 past commits (every twelfth commit that touched them), and both give Q-561 at 01a51b2e"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium (the exact commit list is not recorded)
**Verification mode:** executed
**Scope:** Covers agreement and the Q-561 figure; does not establish which 60 commits were used.
**Legibility-target:** for-orchestrator-synthesis

My stride-12 sample over the three files gave 70 commits. One had no questions files, and the other 69 all agreed. Both scripts give Q-561 at 01a51b2e. The doc's 60 fits a capped or differently selected sample.

**Evidence:** P2 (`p2.out`)

---

## Claim 5: The `counts` figures for both windows, and "no other line of the output differs"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two quoted windows on the branch's questions files and history; figures move once entries are archived.
**Legibility-target:** for-orchestrator-synthesis

The diff is exactly `real choice | 29 | 26 | 17 | 0 | 10` becoming `build go | 8 | 5 | 4 | 0 | 0` and `real choice | 21 | 21 | 13 | 0 | 10`. For the earlier window only `| build go | 0 | 0 | 0 | - | - |` is added, so "all zeros" means the three count cells; the two wait cells are `-`.

**Evidence:** P2 (`p2.out`)

---

## Claim 6: "What exists", "Invariants" and "Gotchas" (parse_entries' ID, the blank after the digits, ANSWER_AWK's `keep`, FP-171 and FP-032, `$(...)` clears `set -e`)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:28-39`, `:87-91`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated mechanism, and that the quoted failure-pattern grep returns the nine listed IDs (plus the new FP-227); does not establish that no other pattern bears on the work.
**Legibility-target:** for-orchestrator-synthesis

`/^### Q-[0-9]+ /` with `split(line, parts, " · ")` is as described. The old script, with an unreadable live file or archive, printed an ID and exited 0. With an unreadable `watching.md` it already failed (exit 2), so the doc's "live file or archive" is exact.

**Evidence:** P1 (`p1.out`), `scripts/questions.sh:237-291` (parse_entries, read whole), `docs/failure-patterns.md:175`, `docs/failure-patterns.md:314`

---

## Claim 7: Decisions: leading digits; what `check` names; "When it does refuse"; the slug test; the first-option column

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:43-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated behaviour of `next-id`, `check`, `open`, `ask_class` and the `judged` count; "in each a printed ID could be one in use" holds for the class, not for every member (below).
**Legibility-target:** for-orchestrator-synthesis

- `cmd_open` refuses the same non-regular watching paths.
- No judgment entry with an `approve-` slug was opened before 2026-12-29. The older slugs are `auto-approve-…` (Q-070, Q-082, Q-475).
- The 18-digit test counts written digits. `Q-00000000000000000000041` and `Q-1000000000000000000` are refused although the old script answered both correctly. Neither is an ordinary ID.

**Evidence:** P1 (`p1.out`), `scripts/questions.sh:655-672`, `scripts/questions.sh:835-838`, `scripts/questions.sh:961-967`, `scripts/questions.sh:1072-1083`

---

## Claim 8: The table "Every place where text from a questions file could be evaluated"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:51-70`
**Type:** Architectural / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `(( ))`, `$(( ))`, `-eq`, subscript, `awk -v`, `printf` and regex in the script, on bash 5.2.15; does not establish behaviour on another bash version.
**Legibility-target:** for-author

Every reason given is true, and no unsafe place is missing. There is no `eval` or `sh -c`. My run of associative subscripts with `$(touch HIT)`, backquotes, `]`, `@`, `*` and quotes ran nothing and stored each key literally.

The imprecision is in "Read from every … `(( ))`". One place whose operand derives from heading text has no row: `(( ${#max} <= 18 )) || die …` (`scripts/questions.sh:665`). It is safe, because a length is always a number. `(( i < judged ))`, `(( $? == 1 ))` and `(( $# ))` also have no row, and none carries entry text. A precise version adds `${#max}` to the `cmd_next_id` row, and `judged` to the script's-own-counters row.

**Evidence:** P1 (`p1.out`, "assoc subscripts"), `scripts/questions.sh:665`, `scripts/questions.sh:984`, `scripts/questions.sh:1081`

---

## Claim 9: The probe result (588 `LIVE[…]` runs, 6 hits on the old script, all `next-id` with the payload in the ID; none on the new; other payloads ran nothing)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium (the original payload list is not recorded, so the "6" itself was not re-derived)
**Verification mode:** executed
**Scope:** Covers the conclusion and the arithmetic of 588; does not establish the exact 6.
**Legibility-target:** for-orchestrator-synthesis

Two payloads × 7 fields × 3 routes × 2 statuses × 7 commands = 588. In my sweep the old script ran the command only in `next-id` with the payload in the ID, 6 times for each of two `LIVE[$(…)]` forms. The new script ran it in none of its 1764 runs and printed no arithmetic error. The other four payloads ran nothing on either. A backquoted subscript did not run on the old script in P1, so 6 fits if the second `LIVE[…]` payload was of that kind.

**Evidence:** P3 (`p3.out`), P1 (`p1.out`)

---

## Claim 10: "Who reads the counter's output or its class names"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:74-87`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row and "No script reads the output"; does not cover other repositories that use the installed script.
**Legibility-target:** for-author

Every row is true. The skill says to "paste the output". Q-446 reads merge entries only. The last digest's window ends 2026-12-28, and the first go entry opened 2026-12-29. No script calls `counts`.

Two tightenings:
- The closed-watch row names Q-381 and Q-355, but closed watch **Q-262** also took a reading from `questions.sh counts` (`docs/working/watching.md:769`). The effect is the same: closed, and it read merge entries only.
- Row 99: "One still waiting is in the Opened column only, with no wait" is true, but the converse is not. Q-558, Q-559 and Q-560 are ANSWERED and not yet archived, and they also show only as Opened (8 opened, 5 answered). They appear on the "Undated" line. A reader must not take Opened less Answered as the number still waiting.

**Evidence:** `docs/working/watching.md:340-356`, `docs/working/watching.md:769`, `skills/dev-cycle/SKILL.md:1355`, `docs/decisions/log.md:122`, P2 (`p2.out`)

---

## Claim 11: "Pre-mortem: not triggered (no enforcement file by `hooks/live-verify-gate.sh`, about 120 lines)"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:97`
**Type:** Configuration / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line count and the gate's pattern; does not establish whether any size threshold changes the pre-mortem decision.
**Legibility-target:** for-author

The gate has no pattern for `scripts/questions.sh`, so that half holds. The size was 123 code lines at 7c65e7f9 and is now 138 (26+9, 68, 35), as d19fe28c's own message says. Precise version: "about 140 lines".

**Evidence:** `hooks/live-verify-gate.sh:119`; `git diff --numstat main...d19fe28c -- scripts test` (paraphrased — no quote available because the figures are command output, not source)

---

## Claim 12: Verification: "93 ok, 0 not ok"; confine probe exits 3 with the quoted first line; hermeticity lint exit 0, 151 files

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:103-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three commands in this container; does not establish confined behaviour, which cannot run here.
**Legibility-target:** for-orchestrator-synthesis

All figures and the quoted line reproduced.

**Evidence:** P2 (`p2.out`)

---

## Claim 13: "The health check's result is in the marker commit."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:105`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch at d19fe28c; does not establish the health check's outcome, which I did not run.
**Legibility-target:** for-orchestrator-synthesis

The branch has three commits and none is a marker commit yet. Re-check once it exists.

**Evidence:** `git log main..HEAD` (paraphrased — no quote available because the claim is about a commit that is absent)

---

## Claim 14: "For the dev cycle" item 1, the replacement wording for watch Q-498, condition 4

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:109-113`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the edit fits the watch's text and gives the right N with either script; does not cover a judgment entry named `approve-…` that is not a go question, which both rules leave out of N.
**Legibility-target:** for-orchestrator-synthesis

Both anchor phrases, and "the entry IDs left out of N", are in the watch exactly as quoted. The spliced sentence reads on into the list "3/14, 5/15 …".

A reader would count right. With the new script on 2026-12-29, `real choice` is 0 and `build go` is 8, with nothing to subtract. With the old script it is 8, less the eight `approve-` entries. "N is 12 or more and N is over M" stays above the edit.

**Evidence:** `docs/working/watching.md:399`, `docs/working/watching.md:404`, P2 (`p2.out`, window 2026-12-29)

---

## Claim 15: "For the dev cycle" item 2, `archive` can say it moved an entry it left in place

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `\t` in a live ANSWERED heading; `migrate` was traced to the same readers, not run on this input.
**Legibility-target:** for-orchestrator-synthesis

It printed "archived 1 entry" with exit 0. The entry stayed in the live file, and the archive gained one blank line, besides the index header rows that every `archive` run writes. `check` then called the heading malformed.

**Evidence:** P1 (`p1.out`, "archive backslash"), `scripts/questions.sh:304-316`, `scripts/questions.sh:611-651`

---

## Claim 16: "For the dev cycle" item 3, `check` does not name a heading at another level, indented, or with two blanks

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:115`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three shapes with `check`, `index` and `open`; does not establish the effect of widening it on other projects.
**Legibility-target:** for-orchestrator-synthesis

With all three shapes in the file, `check` exits 0 and names none, and `open` does not list them.

**Evidence:** P1 (`p1.out`, "check on other levels"), `scripts/questions.sh:452-457`

---

## Claim 17: Usage text of `next-id`

**Location:** `scripts/questions.sh:37-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `#`-style headings indented 0 to 3 spaces whose text begins `Q-<digits>`, fenced ones included, in the three files; does not cover the shapes listed below.
**Legibility-target:** for-orchestrator-synthesis

An unknown command prints this text and exits 1.

Shapes that are not counted, on either script:
- an underlined (setext) heading
- a heading inside `> `
- `### [Q-041]`
- a heading on the first line after a byte-order mark

A missing `watching.md` reads as empty, as the later "Which files" text says. A `watching.md` that is a directory or a dangling link is refused under "cannot be read". "More than 18 digits" counts leading zeros.

**Evidence:** P1 (`p1.out`), `scripts/questions.sh:655-672` (cmd_next_id, read whole)

---

## Claim 18: Usage text of `counts`: what the `build go` and `real choice` rows hold

**Location:** `scripts/questions.sh:54-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both slug forms, judgment route only, and `real choice` as the remainder; does not establish that every `approve-*` slug is a go on a brief, since the code tests only the prefix.
**Legibility-target:** for-orchestrator-synthesis

The code is `elif [[ "$2" == approve-* || "$2" == reapprove-* ]]; then printf 'build go'` (`scripts/questions.sh:965`), reached only for the judgment route. `else printf 'real choice'` takes the rest.

**Evidence:** `scripts/questions.sh:961-967`, `scripts/questions.sh:981-1093`, P2 (`p2.out`)

---

## Claim 19: "`$(( ))` runs a command hidden in what it is given, and parse_entries' ID is everything up to the first " · ""

**Location:** `scripts/questions.sh:653-654`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a command substitution inside a subscript, the form that runs; plain `$(…)` or backquoted text in the value is a syntax error and does not run.
**Legibility-target:** for-orchestrator-synthesis

A bare `$(( x + 1 ))` with `x='A[$(touch HIT)]'` created the file. So did `[[ $x -eq 0 ]]`.

**Evidence:** P1 (`p1.out`), P3 (`p3.out`)

---

## Claim 20: "grep exits 1 for no heading (the first ID) and 2 for a file it cannot read"

**Location:** `scripts/questions.sh:660`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU grep 3.8, the one scripts get here; does not establish another grep's exit codes.
**Legibility-target:** for-orchestrator-synthesis

With one file matching and one unreadable, grep exits 2, so the ID is refused. No match exits 1 and gives Q-001. `$?` in `|| (( $? == 1 ))` is the assignment's status, which is grep's; the `||` list keeps `set -e` from stopping first; `die` runs in the main shell, so it ends the script. The later `sed | sort | tail` pipeline exits 0 on empty input, so `pipefail` does not fire.

**Evidence:** P1 (`p1.out`), `scripts/questions.sh:655-672`

---

## Claim 21: "Past 18 digits bash arithmetic can wrap, and give an ID in use"

**Location:** `scripts/questions.sh:664`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 64-bit bash arithmetic; 18 digits is a safe bound rather than the exact one.
**Legibility-target:** for-orchestrator-synthesis

Eighteen nines plus 1 is correct. 2^63−1 plus 1 goes negative. 2^64 plus 1 gives 1.

**Evidence:** P1 (`p1.out`)

---

## Claim 22: The refusal "not a regular file: $WATCHING; no ID given"

**Location:** `scripts/questions.sh:658-659`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a directory, a dangling link, a link to a plain file (followed) and an absent file (read as empty); FIFOs and devices were not run.
**Legibility-target:** for-orchestrator-synthesis

The first two exit 1 with empty stdout. The old script printed Q-004 for both.

**Evidence:** P1 (`p1.out`)

---

## Claim 23: `next-id` never prints an ID a heading in the three files uses, and answers an ordinary file as main does

**Location:** `scripts/questions.sh:655-672` (stated in the research doc, `:22` and `:43`)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the headings of claim 17's scope; the uncounted shapes listed there can still have their number handed out, as on main.
**Legibility-target:** for-orchestrator-synthesis

Old and new agree on:
- zero-padded IDs (Q-08 gives Q-009)
- no entries, no `watching.md`, and no final newline
- CRLF lines
- a NUL byte in a body
- invalid UTF-8 in a body or a heading
- fenced headings

They differ only on malformed input. One such case: a NUL inside the digits (`Q-04<NUL>1`) gives Q-005, where the old script gave Q-004.

**Evidence:** P1 (`p1.out`), P2 (`p2.out`)

---

## Claim 24: Comments and names in `test/questions-doc.bats`

**Location:** `test/questions-doc.bats:245-311`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated reason, checked heading by heading and file by file, because the tests stop at their first failure; does not cover running as root, where `chmod 000` would not block reading.
**Legibility-target:** for-orchestrator-synthesis

On the old script:
- The first heading ran the command.
- The next two gave an arithmetic error and a wrong ID (Q-083), and the fourth gave Q-042, "right" as the comment says.
- All five skipped-heading shapes gave Q-004.
- 2^64 gave Q-001, which is in use in that fixture.
- An unreadable archive, a dangling link and a directory each still gave an ID.

**Evidence:** P1 (`p1.out`), P2 (`p2.out`)

---

## Claim 25: Comments and name in `test/scripts/questions-counts.bats`

**Location:** `test/scripts/questions-counts.bats:325-358`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the waits, the "8 opened, 8 answered" sum with Q-013, and the reason for failing on the old script; the sum check itself is never reached there.
**Legibility-target:** for-orchestrator-synthesis

The old script fails at the `build go` assertion, printing `| real choice | 6 | 5 | 3 | 1 | 4 |`. That is the go entries hidden in that row, and it matches the test's own "6 5|0 0" after renaming.

**Evidence:** P2 (`p2.out`)

---

## Claim 26: Commit messages of 7c65e7f9 and e13c114d, and the size in d19fe28c

**Location:** commits 7c65e7f9, e13c114d, d19fe28c
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour described and the sizes 123 and 138; does not establish e13c114d's tally "two comments and six research-doc sentences", which depends on how sentences are counted.
**Legibility-target:** for-orchestrator-synthesis

Sizes are 22+7+59+35 = 123 and 26+9+68+35 = 138. The archive's blank line, which d19fe28c says checked out, did (claim 15). The reworded claim is the row 99 sentence in that commit's diff.

**Evidence:** P1 (`p1.out`), P2 (`p2.out`); `git diff --numstat main...COMMIT -- scripts test` (paraphrased — no quote available because the figures are command output, not source)

---

## Claim 27: "no red, nine ambers fixed" and "rubric rows A1-A9 and C1-C4"

**Location:** commits d19fe28c and e13c114d
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing beyond the rubric file's existence in the commit; does not establish its rows or their status.
**Legibility-target:** for-orchestrator-synthesis

The brief bars me from reading this branch's reports under docs/reviews/. The orchestrator can check the count against `docs/reviews/code-review-rubric-2026-12-29-questions-script-two-fixes.md`.

**Evidence:** `git show --stat d19fe28c` (paraphrased — no quote available because the claim's source was off limits)

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 11** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:97`): "about 120 lines" was right at the first commit; it is now 138 code lines.

### Mostly Accurate
- **Claim 8** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:51-70`): the table says it read every `(( ))` but has no row for `(( ${#max} <= 18 ))` (`scripts/questions.sh:665`), which derives from heading text and is safe, or for `judged`.
- **Claim 10** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:74-87`): add closed watch Q-262 beside Q-381 and Q-355. In the row 99 cell, say that an entry answered but not yet archived also shows only as Opened, and is named on the "Undated" line.

### Unverifiable
- **Claim 13** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:105`): needs the marker commit, which does not exist yet.
- **Claim 27** (commits d19fe28c, e13c114d): needs the rubric, which I was told not to read.

## Goal-Alignment Note
- Success criterion (restated verbatim): a complete code-fact-check report, in the skill's format, returned as your final message (not written to a file).
- Answered: all eight listed areas. No claim is refuted. The associative-array subscripts were executed on bash 5.2.15 and ran nothing. Each new test that should fail on the old script does so for its stated reason.
- Out of scope: code quality, the review files under docs/reviews/, the full health check (not run), and the tab separation in `parse_entries`.
- Escalate: nothing blocking. Three small wording fixes in the research doc (claims 8, 10, 11), and claim 13 to re-check once the marker commit exists.
