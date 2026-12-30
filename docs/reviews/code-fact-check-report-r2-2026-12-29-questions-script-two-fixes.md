# Code Fact-Check Report

Commit: d19fe28c

**Repository:** /workspace/.worktrees/wt-2026-12-29-questions-script-two-fixes
**Scope:** `git diff main...HEAD` at d19fe28c, less docs/reviews/ (failure-patterns line, research doc, scripts/questions.sh, two test files, three commit messages)
**Checked:** 2026-12-29
**Total claims checked:** 32
**Summary:** 25 verified, 2 mostly accurate, 1 stale, 0 incorrect, 4 unverifiable

The hallucination log was read. Its recurring shape is a specific measured number that the artifacts do not support. Two figures here (claims 5 and 14) could not be reproduced exactly; no contrary value was established. There are no fabrications to log.

**Provenance for every `executed` claim.** All logs and scripts are under `FC2` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/fc2`. `new/` is a clone at d19fe28c. `old/` is the same clone with 01a51b2e's `scripts/questions.sh`, so it has scripts/lib beside it. `base/` is a clone at 01a51b2e. The bash is 5.2.15.

| Tag | Command (cwd) | Exit | Time (-08:00) | Output |
|---|---|---|---|---|
| E1 | `timeout 500 bats test/questions-doc.bats test/scripts/questions-counts.bats test/scripts/questions-table.bats` (FC2/new; FC2/old) | 0; 1 | 17:34:05 to 17:35:15 | FC2/bats-new.log, FC2/bats-old.log |
| E2 | `timeout 500 bash probe1.sh` (FC2): `next-id` old and new on 38 cases, archive, migrate, check, open, usage | 0 | from 17:35:19 | FC2/p1.log |
| E3 | `timeout 590 bash probe2.sh` (FC2): `counts` windows, `next-id` over past commits | 0 | from 17:35:19 | FC2/p2.log |
| E4 | `timeout 590 bash probe3.sh` (FC2): array subscripts, own injection matrix | 0 | 17:35:19 to 17:44:37 | FC2/p3.log |
| E5 | `scripts/run-tests.sh` on the three test files (FC2/new) | 0 | by 17:42:37 | FC2/runtests.log |
| E6 | `scripts/confine-tests.sh --probe` (worktree) | 3 | by 17:42:37 | FC2/confine.log |
| E7 | `scripts/hermeticity-lint --root .` (worktree) | 0 | after 17:35 | FC2/lint.log |

---

## Claim 1: FP-227 line "cause:untrusted-interpolation fix:structural-parse ref:docs/working/research-…"

**Location:** `docs/failure-patterns.md:370`
**Type:** Reference / Configuration
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers field order, next number after FP-226, hyphenated fields, both categories being in the file's vocabulary, and the ref existing; does not establish that the number stays free on main until the merge.

It has the schema's form `**FP-NNN** YYYY-MM-DD symptom: cause: fix: ref:`. Both categories are in the vocabulary tables ("untrusted text reached a shell or command string"; "parse the structure properly instead of pattern-matching it"). E2 confirms the symptom.

**Evidence:** `docs/failure-patterns.md:369-370`, FC2/p1.log

---

## Claim 2: "Four of the five new tests fail there: three for `next-id`, one for `counts`. The fifth … pins what already worked. All five pass now."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five new tests and the two quoted commands on the old and new scripts; does not establish suites outside the three files.

E1, old: tests 17, 18, 19 and 81 are `not ok`, and "next-id gives Q-001 when no file has an entry" is `ok`. E1, new: 93 ok, 0 not ok. The two quoted commands, run on old, gave the same four failures.

**Evidence:** FC2/bats-old.log, FC2/bats-new.log

---

## Claim 3: The malformed-heading table (seven headings, old and new results)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:12-20`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every heading in the table, alone beside Q-003; does not establish headings not in the table (see claims 9 and 27).

E2 reproduced every cell: the old script ran `touch M` with exit 1, then `follow: unbound variable`, Q-083, Q-004 three times, and Q-001. The new script gave Q-042 for the first six and a refusal naming Q-18446744073709551616 for the last.

**Evidence:** FC2/p1.log ("research table")

---

## Claim 4: "An ordinary file gives the same answer … both give Q-561 at 01a51b2e"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 69 past commits of this repo's files plus the synthetic forms below; does not establish equality for malformed or oversized IDs, where the answers differ by design.

- E3: both scripts give Q-561. At every twelfth commit touching the three files, 69 agree, 0 differ, and 1 lacks a needed file.
- E2: the scripts agree on zero-padded IDs, no entries, empty files, no watching.md, CRLF, a NUL byte, invalid UTF-8 in the body, no final newline, a fenced entry, and a watching.md that links to a file.
- They differ on an invalid byte directly after the digits (`### Q-030\xff · y`): old Q-004, new Q-031. That heading is malformed, and the new answer is the safe one.

**Evidence:** FC2/p2.log, FC2/p1.log ("ordinary-file forms")

---

## Claim 5: "the questions files of 60 past commits (every twelfth commit that touched them)"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:22` (repeated as "the 60 commits above" at :97)
**Type:** Reference
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers only the count 60 and its sampling rule; does not weaken the agreement itself, which claim 4 confirms on a larger sample.

The doc does not say which files or history walk were used. `git log --format=%h 01a51b2e -- …` gives 840 commits for the three files (755 first-parent), 819 for live plus archive (739), and 803 for live alone (728). A twelfth of these is about 61 to 70. Skipped commits could explain 60. The exact command is needed.

**Evidence:** FC2/p2.log

---

## Claim 6: The `counts` figures for 2026-12-01 to 12-31 and for 2026-09-01 to 12-28

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both windows at 01a51b2e, stdout and stderr; does not establish other repositories.

E3 diff: old `| real choice | 29 | 26 | 17 | 0 | 10 |`; new `| build go | 8 | 5 | 4 | 0 | 0 |` and `| real choice | 21 | 21 | 13 | 0 | 10 |`. The three count cells add up, and nothing else differs. The second window adds only `| build go | 0 | 0 | 0 | - | - |`. Its wait cells are `-`, which is how the script prints no waits.

**Evidence:** FC2/p2.log

---

## Claim 7: "What exists" and "Invariants"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:28-37`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parse_entries, old cmd_next_id, ask_class, ANSWER_AWK and slug-form statements; does not establish parse_entries' handling of tabs (out of scope in the brief).

`split(line, parts, " · "); id = parts[1]` follows the pattern `/^### Q-[0-9]+ /` (`scripts/questions.sh:247-252`; excerpt, parse_entries continues to :291, read). `keep) first[$class]=…` is at :1060. Step 8 of the skill defines both slug forms. The stdout and stderr test passes in E1.

**Evidence:** `scripts/questions.sh:236-291`, `scripts/questions.sh:960-967`, `scripts/questions.sh:1055-1064`, `skills/dev-cycle/SKILL.md:1293-1316`, FC2/bats-new.log

---

## Claim 8: When it refuses, and "The old code printed an ID from the other files when the live file or the archive could not be read"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:44`
**Type:** Error-handling
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unreadable live, archive and watching files, a directory, a dangling link, and over 18 digits; does not say every refused case would have given a wrong ID (22 zero-padded digits worth 41 are refused although old gave the right Q-042).

E2, old script: unreadable live gives Q-001 with exit 0; unreadable archive gives Q-004 with exit 0; unreadable watching gives exit 2 and no ID. New script: exit 1, empty stdout and a named reason in every case. `open` refuses the same watching shapes: `die "not a regular file: $WATCHING"` (`scripts/questions.sh:836-838`; excerpt, cmd_open continues to :846, read).

**Evidence:** `scripts/questions.sh:655-672`, `scripts/questions.sh:834-846`, FC2/p1.log ("file errors")

---

## Claim 9: "The digits are read from every Markdown heading that starts with an ID, at any level"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:43`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which heading forms the pattern matches; the rest of the bullet (nothing stops, `check` fails the health check on a malformed `### Q-` heading, `next-id` gates nothing) holds.

The pattern is `'^ {0,3}#+[[:blank:]]+Q-[0-9]+'` (`scripts/questions.sh:661`; excerpt, cmd_next_id continues to :672, read). It reads `#` headings that begin their own line. A Markdown heading inside a blockquote or list item is not read: `> ### Q-041 · a-slug` and `- ### Q-041 · a-slug` both gave Q-004 (E2). By the pattern, an underlined (setext) heading is not read either.

Precise version: "from every `#` heading at the start of a line (up to three spaces in)". No command reads such an entry as one, so the practical effect is nil.

**Evidence:** `scripts/questions.sh:661`, FC2/p1.log ("more headings")

---

## Claim 10: The slug test, the `auto-approve-…` slugs, and "no judgment entry with an `approve-` slug is older than the rule"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:46-47`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this repository's live and archive files at d19fe28c; does not establish other projects' slugs.

Judgment entries whose slug starts `approve-` are Q-553 to Q-560, all opened 2026-12-29. The rule, row 99, is dated 2026-12-28. The older ones (Q-070, Q-082, Q-475) start `auto-approve-`. The first-option column uses `local judged=${#classes[@]}`, taken before the ROUTES loop (`scripts/questions.sh:1073`; excerpt, cmd_counts continues to :1090, read).

**Evidence:** `docs/working/questions.md:36-97`, `docs/working/questions-archive.md:19862-19974`, `docs/decisions/log.md:122`, `scripts/questions.sh:1072-1083`

---

## Claim 11: The reason in each row of the "could be evaluated" table

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:55-68`
**Type:** Invariant
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the safety reason in all 14 rows, on bash 5.2.15; does not establish the table's completeness (claim 12) or other bash versions.

- **Subscripts (E4):** eight hostile keys, among them `Q-1 LIVE[$(touch HITS)]`, a backquoted command, `k]=$(touch HITS)`, `@` and `*`, were each stored and read back in an associative array. Nothing ran.
- **Next-id row:** gets digits only, at most 18.
- **`rc`:** section_problem prints `echo "$1"` or `echo 1` (`scripts/questions.sh:398-406`).
- **`dated`, `sha`:** filled from `$2` of lines matching `/^\+### Q-[0-9]+ /` (:954).
- **`seen`:** reached only after the `^Q-[0-9]+$` test (:1027).
- **`class`:** ask_class prints fixed names, or a route already matched against VALID_ROUTES.
- **Last row:** the backslash misread is confirmed under claim 21.

**Evidence:** `scripts/questions.sh:398-406`, `scripts/questions.sh:946-969`, `scripts/questions.sh:982-1090`, FC2/p3.log

---

## Claim 12: "Read from every `$(( ))`, `(( ))`, `-eq`-style test, subscript, command string and `awk -v` in the script. There is no `eval` and no `sh -c`."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:51`
**Type:** Architectural
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** static
**Scope:** Covers completeness of the list; every omitted place was read and is safe, so no unsafe place is missing.

The absence of `eval` and `sh -c` is true (paraphrased — no quote available because the claim covers absence of code, with no grep results). These places have no row:

- `waits[$class]` as a subscript, in `waits[$class]="${waits[$class]:-} $wait"` (:1050). The key is a fixed class name.
- The `printf` calls in cmd_counts that print entry IDs (:1086-1089) and class names (:1080). The formats are fixed. The printf row names only render_index and cmd_open.
- The change's own `(( $? == 1 ))` (:661), `(( ${#max} <= 18 ))` (:665) and `(( i < judged ))` (:1081). These hold a status, a length and an index.

To tighten: add these, or say the table lists only places that text could plausibly reach.

**Evidence:** `scripts/questions.sh:661-665`, `scripts/questions.sh:1050`, `scripts/questions.sh:1080-1089`

---

## Claim 13: Probe result: the old script ran the hidden command only in `next-id` with the payload in the ID; the new ran it in none, with no arithmetic error; the other payloads ran nothing

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:70`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the qualitative result, by an independent matrix of 6 payloads × 7 fields × 3 routes × 2 statuses × 7 commands per script; does not establish the doc's exact figures (claim 14).

E4, old: 1764 runs. Every hit was `next-id`, field ID, with a `LIVE[…]` payload. E4, new: 1764 runs, `hits=0 arith=0`.

**Evidence:** FC2/p3.log

---

## Claim 14: "in 6 of the 588 runs that carried a `LIVE[…]` payload"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:70`
**Type:** Reference
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers only the two figures; the conclusion they support is claim 13.

588 is what this matrix gives for two `LIVE[…]` payloads on one script (2 × 294). My two forms (`LIVE[$(touch HIT)]` and `+ LIVE[$(touch HIT)]`) both fired, for 12 hits of 588. Six hits means either that one of the doc's two forms does not fire, or that there was one such payload and 588 counts both scripts, in which case the old script's denominator is 294. The probe script is not on the branch, so its payload list is needed.

**Evidence:** FC2/p3.log

---

## Claim 15: The "Who reads the counter's output" table

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:74-83`
**Type:** Architectural / Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all eight rows and a repo search for further readers outside runs/ and docs/reviews/; does not cover readers in other repositories.

- **Digest bullet:** says "paste the output of `~/.claude/scripts/questions.sh counts …`" (`skills/dev-cycle/SKILL.md:1355`).
- **Q-498 condition 4:** adds the two rows and leaves go entries out by hand.
- **Q-446:** uses merge entries only.
- **Q-381 and Q-355:** in the closed part of watching.md.
- **Digests:** the newest window ends 2026-12-28; the first go entry opened 2026-12-29.
- **Older counts tests:** no line changed, and all pass (E1).
- **Other hits:** the roadmap, briefs and archive hits are descriptions, not readers.

**Evidence:** `skills/dev-cycle/SKILL.md:1355`, `docs/working/watching.md:341-352`, `docs/working/watching.md:404`, `docs/working/watching.md:714-803`, `docs/working/weekly/2026-12-29.md:1`, `docs/decisions/log.md:122`

---

## Claim 16: "No script reads the output."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:85`
**Type:** Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers scripts, hooks, workflows, guides, skills, tests and devcontainer-config here; does not cover ad-hoc commands run by a session.

The only callers of `counts` are the skill's paste line and questions-counts.bats (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `skills/dev-cycle/SKILL.md:1355`, `test/scripts/questions-counts.bats:58`

---

## Claim 17: Gotchas: the failure-pattern list, FP-171 and FP-032, and "`$(...)` clears `set -e` inside itself, so the old three-reader pipeline hid an unreadable live file or archive"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:89-91`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism on this bash and the listed IDs; does not cover bash run with inherit_errexit or posix mode, where it does not apply.

E2: with an unreadable archive, the old script prints Q-004 and exits 0. Under `bash -O inherit_errexit` the same script stops with exit 2, which confirms the mechanism. The quoted grep returns exactly the nine listed IDs plus FP-227.

**Evidence:** FC2/p1.log, `docs/failure-patterns.md:175`, `docs/failure-patterns.md:314`

---

## Claim 18: "not triggered (no enforcement file by `hooks/live-verify-gate.sh`, about 120 lines)"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:97`
**Type:** Staleness
**Verdict:** Stale
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the size figure; the enforcement-file half is right, and no size threshold for a pre-mortem was checked.

`git diff --numstat` against main sums to 123 code lines at 7c65e7f9, and to 138 at e13c114d and d19fe28c. d19fe28c's own message says 138. The gate's `enforcement=` pattern does not match scripts/questions.sh (`hooks/live-verify-gate.sh:119`).

**Evidence:** `hooks/live-verify-gate.sh:119`, `scripts/questions.sh:1`, `test/questions-doc.bats:245-311`, `test/scripts/questions-counts.bats:247-281`

---

## Claim 19: Verification section: "93 ok, 0 not ok"; the confine probe's exit 3 and first line; the lint's exit 0 over 151 files

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:103-104`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three commands named; does not establish the full fast suite or the health check.

E5: exit 0, 93 ok, 0 not ok. E6: exit 3 with the quoted first line. E7: exit 0, "151 test file(s) checked, no unstubbed network spawns."

**Evidence:** FC2/runtests.log, FC2/confine.log, FC2/lint.log

---

## Claim 20: "The health check's result is in the marker commit."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:105`
**Type:** Reference
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of that commit; says nothing about whether the health check passes.

The branch holds three commits, and none is a marker or records a health-check result. The statement points to a later commit. It can be checked once that commit exists.

**Evidence:** `git log main..HEAD` (7c65e7f9, e13c114d, d19fe28c)

---

## Claim 21: "For the dev cycle", items 1 to 3

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:109-115`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether a reader of the new Q-498 wording counts right and whether items 2 and 3 reproduce; does not establish older projects' files.

- **Item 1:** both anchor phrases exist in condition 4, in order, and the text joins cleanly to "3/14, 5/15, …". The "When it is read" phrase exists. With the new script, N from the two rows excludes go entries once. With the old script, the fallback names the same slugs ask_class matches. For 2026-12-21 to 12-28 both scripts give the recorded N of 12. A reader would count right.
- **Item 2 (E2):** `archive` printed "archived 1 entry", exit 0. The entry stayed in questions.md. The archive gained only a blank line, apart from the regenerated index. `check` called the heading malformed. `migrate` misreports the same way ("migrated 1 entry", nothing moved).
- **Item 3 (E2):** for `####`, indented and two-blank headings, `check` prints ✓ and `open` does not list the entry. `next-id` counts such headings (E1).

**Evidence:** `docs/working/watching.md:399-404`, `scripts/questions.sh:304-315`, `scripts/questions.sh:461`, `scripts/questions.sh:618-628`, FC2/p1.log, FC2/p2.log

---

## Claim 22: Usage text of `next-id`

**Location:** `scripts/questions.sh:37-41`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `#` headings starting a line with up to three spaces, malformed and fenced ones, and both refusals; does not cover headings inside a blockquote or list, or an ID in brackets, bold or lower case, none of which is counted.

E2: a fenced Q-050 gives Q-051; malformed ones count; unreadable, directory and dangling files are refused with empty stdout. The digit limit counts leading zeros, as "digits" says. An unknown command prints this text.

**Evidence:** `scripts/questions.sh:655-672`, `scripts/questions.sh:1101-1104`, FC2/p1.log

---

## Claim 23: Usage text of `counts`: the `build go` and `real choice` rows

**Location:** `scripts/questions.sh:54-57`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers classification by route and slug; does not establish that a slug starting `approve-` really is a go question, since any judgment entry with that prefix lands in the row.

`elif [[ "$2" == approve-* || "$2" == reapprove-* ]]; then printf 'build go'`, then `else printf 'real choice'` (`scripts/questions.sh:965-966`; ask_class is :960-967, read). Non-judgment routes return earlier, at :962. The comment "the judgment rows, which have a first option" (:1073) is right as well.

**Evidence:** `scripts/questions.sh:960-967`, `scripts/questions.sh:1072-1083`, FC2/bats-new.log

---

## Claim 24: "`$(( ))` runs a command hidden in what it is given, and parse_entries' ID is everything up to the first " · ""

**Location:** `scripts/questions.sh:653-654`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a command substitution inside a subscript; does not mean every command text runs (a bare `$(…)` or backquotes in the ID did not).

E2 and E4 show the old script running it. `split(line, parts, " · "); id = parts[1]` (:251-252) shows the second half.

**Evidence:** `scripts/questions.sh:236-291`, FC2/p1.log, FC2/p3.log

---

## Claim 25: "grep exits 1 for no heading (the first ID) and 2 for a file it cannot read."

**Location:** `scripts/questions.sh:660`
**Type:** Error-handling
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU grep here, under this script's set -e and pipefail; does not establish other grep builds.

With a match in one file and the other unreadable, grep printed the match and exited 2 (E2). The `|| (( $? == 1 )) || die` chain keeps set -e from ending the script on status 1, and status 2 reaches `die`. With no heading, the sed/sort/tail pipeline yields an empty `max`, which gives Q-001.

**Evidence:** `scripts/questions.sh:655-672`, FC2/p1.log

---

## Claim 26: "Past 18 digits bash arithmetic can wrap, and give an ID in use." and the `10#` comment

**Location:** `scripts/questions.sh:664-668`
**Type:** Invariant
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bound as sufficient; "can" is right, since some 19-digit values do not wrap.

Eighteen nines gives Q-1000000000000000000 without wrapping. The old script on 2^64 gives Q-001. Q-021 gives Q-022.

**Evidence:** `scripts/questions.sh:664-669`, FC2/p1.log

---

## Claim 27: `next-id` never prints an ID that any heading in the three files already uses

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:43-44`
**Type:** Invariant
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `#` headings at the start of a line whose text begins `Q-` and digits; does not cover IDs in a quoted, list-nested, bracketed, bold or lower-case heading, which `next-id` skips as the old script did and no command lists.

The output is the numeric maximum of all matched digits plus one, and every read failure refuses. A printed ID therefore exceeds every counted one.

**Evidence:** `scripts/questions.sh:655-672`, FC2/p1.log

---

## Claim 28: Names and comments of the four new `next-id` tests

**Location:** `test/questions-doc.bats:245-311`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated reason for failing on the old script, with later cases probed separately because bats stops at the first failure; does not establish behaviour when run as root, where chmod 000 blocks nothing.

- **Test 17** fails with "ran the command in: ### Q-041 + LIVE[…]". The next two headings gave an error and Q-083, and the last gave Q-042, as the comment says.
- **Test 18** fails on Q-004.
- **Test 19** fails on `0 Q-001`, matching the "2^64 wraps to 0" comment. The old script also wrongly printed Q-004 for its unreadable-archive, dangling-link and directory cases.
- **Test 20** passes on both scripts and claims no more.

**Evidence:** FC2/bats-old.log, FC2/p1.log

---

## Claim 29: Name and comments of the new `counts` test

**Location:** `test/scripts/questions-counts.bats:247-281`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comments' arithmetic and the old-script failure; does not test an unreadable or withdrawn answer on a go entry.

On the old script it fails at the missing `build go` row, with `| real choice | 6 | 5 | 3 | 1 | 4 |`. The comments match the fixture: waits 1, 1 and 4; `[1]` twice and `[2]` once; 8 opened (Q-030 to Q-037); 8 answered (Q-030 to Q-036 plus Q-013, dated by the first commit).

**Evidence:** `test/scripts/questions-counts.bats:14-58`, FC2/bats-old.log, FC2/bats-new.log

---

## Claim 30: Commit 7c65e7f9's message, "Size: 123 code lines" included

**Location:** commit 7c65e7f9
**Type:** Behavioral / Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against that commit's code; its "gives no ID when a file cannot be read" did not yet hold for a watching.md that is a directory or dangling link, which e13c114d says and fixes.

numstat: 22+7+59+35 = 123. That commit's cmd_next_id has the digit pattern, the grep-status `die` and the 18-digit bound.

**Evidence:** `git show 7c65e7f9:scripts/questions.sh` (cmd_next_id, whole)

---

## Claim 31: Commit e13c114d: "a watching.md that is a dangling link or a directory was passed over"; the usage text did not say which headings count or when it refuses

**Location:** commit e13c114d
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the described code change; the tallies ("two comments and six research-doc sentences", "rubric rows A1-A9 and C1-C4") were not checked, because this brief bars reading the branch's review files.

At 7c65e7f9 the line was `[[ ! -f "$WATCHING" ]] || files+=("$WATCHING")`, which skips both shapes silently. e13c114d adds the `elif … die` and the usage text.

**Evidence:** `git show 7c65e7f9:scripts/questions.sh` (cmd_next_id, whole), `scripts/questions.sh:658-659`

---

## Claim 32: Commit d19fe28c: "no red, nine ambers fixed"; "The fix-drift check named two unverified claims"

**Location:** commit d19fe28c
**Type:** Reference
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the review tallies only; the message's "Size: 138 code lines against main" is right (26+9+68+35).

The tallies live in docs/reviews/ files that this brief told me not to read. The parts visible in the diff fit: one research-doc sentence was reworded (row 99's "One still waiting…"), and the archive's blank line reproduces (claim 21).

**Evidence:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:80`, FC2/p1.log

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 18** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:97`): "about 120 lines" was right at 7c65e7f9 (123); the branch is now 138.

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:43`): "every Markdown heading" should be "every `#` heading at the start of a line (up to three spaces in)"; quoted, list-nested and underlined headings are not read.
- **Claim 12** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:51`): "every … subscript" omits `waits[$class]`, the printfs in cmd_counts, and the change's own three `(( ))` tests; all are safe.

### Unverifiable
- **Claim 5** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:22`): "60 past commits, every twelfth" needs the exact file set and git command; my counts give 61 to 70. The agreement itself holds on 69.
- **Claim 14** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:70`): "6 of the 588" needs the probe's payload list, or a check that 588 is not both scripts together.
- **Claim 20** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:105`): the marker commit does not exist yet.
- **Claim 32** (commit d19fe28c): the review tallies sit in files I was told not to read.

## Goal-Alignment Note
- Success criterion (restated verbatim): a complete code-fact-check report, in the skill's format, returned as your final message (not written to a file).
- Answered: all eight listed points. Both fixes behave as described. The four tests said to fail on the old script do, for the reasons they give. The Q-498 wording would be counted right. No unsafe evaluation place is missing from the table.
- Out of scope: docs/reviews/ files, code quality, how parse_entries splits on tabs, and the full health check (not run).
- Escalate: nothing blocks landing. Claims 9, 12 and 18 are one-line wording fixes in the research doc. The author can settle claims 5 and 14 by quoting the commands used. No tracked file was changed, and all my probes have ended.
