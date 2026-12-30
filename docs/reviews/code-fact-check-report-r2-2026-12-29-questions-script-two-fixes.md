# Code Fact-Check Report

Commit: 95cd814a

**Repository:** /workspace/.worktrees/wt-2026-12-29-questions-script-two-fixes
**Scope:** branch diff `git diff main...HEAD` at 95cd814a, without docs/reviews/, plus the five commit messages
**Checked:** 2026-12-29
**Total claims checked:** 28
**Summary:** 24 verified, 1 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

(28 counts split claims 14a and 14b separately; the numbers run from 1 to 27.)

**In short:** the code comments, usage text, test comments and measured figures all hold. One sentence about item 4 for the dev cycle is wrong (Claim 14b): the ID reuse does not need an old project. One table wording is loose (Claim 9).

**Provenance of the executed claims.** Each run is a script I wrote. It makes its own temp directory in my scratch directory and changes into it. "Old" is `oldtree/scripts/questions.sh`, byte-identical to `git show 01a51b2e:scripts/questions.sh`, and its lib is identical too. All paths are under `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/fd2/`. Times are 2026-12-29, -08:00.

| Run | Command (cwd: fd2) | Exit | Started | Working dir of the run | Output |
|---|---|---|---|---|---|
| P1 | `timeout 110 bash p1.sh` (headings, edge inputs, refusals, items 2 to 4, usage) | 0 | 18:24:02 | fd2/p1.b2W8/w | fd2/p1.log |
| P2 | `timeout 900 bash p2.sh` (60 commits; `counts` old and new on a clone at 01a51b2e) | 0 | 18:24:02 | fd2/p2.iez7 | fd2/p2.log |
| P3 | `timeout 900 bash p3.sh` (payload matrix, 3528 runs) | 0 | 18:24:02 | fd2/p3.Wb9j | fd2/p3.log |
| P4 | `timeout 580 bash p4.sh` (new tests on the old script; three suites, confinement probe and lint on the new) | 0 | 18:24:09 | fd2/p4.jRfw, then the worktree | fd2/p4.log |
| P5 | `timeout 100 bash p5.sh` (follow-ups) | 0 | 18:26:44 | fd2/p5.x6bQ/w | fd2/p5.log |

The hallucination-pattern log was only partly read (its first 6,000 bytes). No claim matched an entry in that part.

---

## Claim 1: "**FP-227** 2026-12-29 symptom:… cause:untrusted-interpolation fix:structural-parse ref:docs/working/research-2026-12-29-questions-script-two-fixes.md"

**Location:** `docs/failure-patterns.md:370`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the field order, hyphenation, sequence number, vocabulary and ref; does not establish that `structural-parse` is the best label for a digits-only match.
**Legibility-target:** for-orchestrator-synthesis

The schema is `- **FP-NNN** YYYY-MM-DD symptom:<keywords> cause:<category> fix:<category> ref:<…>` (`docs/failure-patterns.md:19`), and the line fits it. Both categories are in the file's tables. FP-226 is the last entry on main, so the number is free.

**Evidence:** `docs/failure-patterns.md:15-30`, `docs/failure-patterns.md:369-370`

---

## Claim 2: "Four of the five new tests fail there: three for `next-id`, one for `counts`. The fifth … pins what already worked. All five pass now."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two quoted `bats` commands on the old script and the same tests on the new one; does not establish the behavior under confinement.
**Legibility-target:** for-orchestrator-synthesis

P4 on the old script printed `not ok 3`, `not ok 4`, `not ok 5` and `ok 6 next-id gives Q-001 when no file has an entry`, then `not ok 1` for `counts`. On the new script all pass.

**Evidence:** `test/questions-doc.bats:238-299`, `test/scripts/questions-counts.bats:251-281`, fd2/p4.log

---

## Claim 3: The reproduction table of malformed headings, old against new

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:14-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every heading in the table, each alone beside Q-003; does not establish results for several malformed headings at once.
**Legibility-target:** for-orchestrator-synthesis

Every cell reproduced in P1: `touch M` ran on the old script with exit 1; `follow: unbound variable`; Q-083; Q-004 for the three unseen headings; Q-001 for 2^64. The new script gave Q-042 for all but 2^64, which it refused by name.

**Evidence:** `scripts/questions.sh:655-673`, fd2/p1.log

---

## Claim 4: "old and new agree on the questions files of 60 past commits (every twelfth …, the newest 60 of them), and both give Q-561 at 01a51b2e"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that sample (819 commits touch the two files, so 60 is a cut of every twelfth) and 01a51b2e; does not establish agreement on the commits not sampled.
**Legibility-target:** for-orchestrator-synthesis

P2 printed `same=60 (both failing: 0) diff=0` and `old Q-561 new Q-561`.

**Evidence:** `scripts/questions.sh:655-673`, fd2/p2.log

---

## Claim 5: The `counts` figures: 29/26/17 split into 8/5/4 and 21/21/13; no other line differs; for 2026-09-01 to 2026-12-28 only an all-zero row is new

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both windows on a clone checked out at 01a51b2e, stdout and stderr; does not establish later figures, which change as entries are archived.
**Legibility-target:** for-orchestrator-synthesis

P2's `diff` shows exactly the quoted rows, and stderr is the same. The new row for the second window is `| build go | 0 | 0 | 0 | - | - |`: the counts are zero and the waits are dashes, as for any empty row.

**Evidence:** `scripts/questions.sh:982-1090`, fd2/p2.log

---

## Claim 6: "What exists" and "Invariants": what `parse_entries` takes as an ID and what it sees, how `ask_class` and `ANSWER_AWK` are used, the go slugs, unchanged columns

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:28-37`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanisms named; does not establish that "a blank" includes a tab, since the pattern takes a space only (a tab after the digits was unseen by the old `next-id` as well).
**Legibility-target:** for-orchestrator-synthesis

`parse_entries` matches `/^### Q-[0-9]+ /` and takes `id = parts[1]` after `split(line, parts, " · ")` (in `parse_entries`; the function continues to its closing brace — read). `[1]` gives `return "keep"` in `OPTION_AWK`. The slugs match step 8 of the skill.

**Evidence:** `scripts/questions.sh:234-289`, `scripts/questions.sh:959-967`, `scripts/lib/dev-cycle-read.sh:1170-1185`, `skills/dev-cycle/SKILL.md:1291-1318`, fd2/p1.log

---

## Claim 7: "Decisions": `check` names a `### Q-` slip and fails the health check; what `check` does not see; when `next-id` refuses; the old code printed an ID when the live file or archive could not be read; no judgment entry with an `approve-` slug is older than the rule

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:43-47`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated behavior; does not establish that every refused number would have given a used ID (19 digits below 2^63 do not wrap, and the doc says only "could").
**Legibility-target:** for-orchestrator-synthesis

- In P1 the old script printed Q-051 with either file at mode 000. The new one exits 1 with no ID.
- `open` and `next-id` both refuse a dangling watching link with "not a regular file".
- The health check runs `"$REPO_ROOT/scripts/questions.sh" check` and calls `fail` when it is red (`scripts/health-check.sh:1266-1271`).
- Judgment entries with an `approve-` slug are Q-553 to Q-560, all opened 2026-12-29.

**Evidence:** `scripts/questions.sh:655-673`, `scripts/questions.sh:834-846`, `scripts/health-check.sh:1258-1272`, fd2/p1.log

---

## Claim 8: The evaluation table's rows: each place is safe for the reason given

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:53-71`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the safe-or-not verdict and reason of every row except the two wordings in Claim 9; does not establish anything about the sourced lib beyond `oddwhy` and a search for `eval` and `sh -c`.
**Legibility-target:** for-orchestrator-synthesis

I listed every `(( ))`, `-eq`-style test, subscript, `-c`, `trap`, `printf` and `awk -v` in the script and found no unsafe place missing. `section_problem` ends in `echo "$1"` or `echo 1`. `cmd_counts` refuses an ID that fails `^Q-[0-9]+$` before using it as a subscript. P3 found no evaluation in the new script.

**Evidence:** `scripts/questions.sh:408-562`, `scripts/questions.sh:755-832`, `scripts/questions.sh:982-1090`, fd2/p3.log

---

## Claim 9: "`trap 'rm -f -- "$MIGRATE_TMP"' EXIT`, the one command string" and "awk and sed programs … their text is the script's own"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:69-70`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the completeness wording of these two rows and the `printf` row; does not put the safety conclusion in doubt, which holds for all of them.
**Legibility-target:** for-author

The conclusion holds: no entry text becomes program text. The enumeration is loose in three small ways:

- The trap is the only *shell* command string. `cmd_check` also passes a fixed program string to Python: `python3 -c 'import sys; open(sys.argv[1],"rb").read().decode("utf-8")' "$file"` (`scripts/questions.sh:449`; excerpt ends inside `cmd_check`, which continues to :562 — read). It is safe because its text is constant and it gets only a path.
- Some awk text is the lib's, not the script's: `"$FENCE_AWK"` and `"$FENCE_AWK$ANSWER_AWK"` (`scripts/questions.sh:354`, `:1057`) come from `scripts/lib/dev-cycle-read.sh`.
- The `printf` row omits `ask_class`, whose `printf '%s' "${1#you: }"` (`scripts/questions.sh:962`) prints an entry's route. It is safe: the format is fixed and the route is already validated.

A precise version: "the one shell command string (`python3 -c` in `cmd_check` is fixed text too)" and "the script's own or its lib's".

**Evidence:** `scripts/questions.sh:354`, `scripts/questions.sh:449`, `scripts/questions.sh:781`, `scripts/questions.sh:959-967`, `scripts/questions.sh:1057`

---

## Claim 10: The probe: six payloads, seven fields, 588 `LIVE[…]` runs, 6 hits on the old script, all `next-id` with the first payload in the ID, none on the new one

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers my own rebuild of the described matrix; does not establish that the author's fixtures were identical to mine.
**Legibility-target:** for-orchestrator-synthesis

2 payloads × 7 fields × 3 routes × 2 statuses × 7 commands = 588. P3 printed `HIT old payload0 id next-id = 6`, no other hit, and `new arith errors: 0`. P1 shows the payload with a second `]` gives a syntax error on the old script.

**Evidence:** `scripts/questions.sh:655-673`, fd2/p3.log, fd2/p1.log

---

## Claim 11: "Who reads the counter's output or its class names" and "No script reads the output"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:79-88`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a `git grep` for the class name and the command over skills, scripts, hooks, guides, workflows, tests, decisions, watches and digests; does not establish readers in other repositories that use the installed script.
**Legibility-target:** for-orchestrator-synthesis

No live reader is missing (paraphrased — no quote available because the claim covers absence of matches). Q-446 reads merge entries only. Q-262, Q-355 and Q-381 are ANSWERED. The newest digest ends 2026-12-28, before the first go entry. An answered entry still in the live file goes to `undated` and is not counted as answered (`scripts/questions.sh:1040`). P2 shows this for Q-558 to Q-560.

**Evidence:** `docs/working/watching.md:348`, `docs/working/watching.md:404`, `skills/dev-cycle/SKILL.md:1355`, `docs/decisions/log.md:122`, `scripts/questions.sh:1033-1043`

---

## Claim 12: The Gotchas: the failure-pattern grep's list, FP-171 and FP-032, and "`$(...)` clears `set -e` inside itself, so the old three-reader pipeline hid an unreadable live file or archive"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:92-94`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list, both cited patterns and the `set -e` mechanism; does not extend to the watching file, whose read came last, so its failure did stop the old script (exit 2).
**Legibility-target:** for-orchestrator-synthesis

The grep returns the nine listed patterns. P5 ran the old script on an unreadable archive: Q-004 with exit 0 as shipped, but exit 2 under `bash -O inherit_errexit`, which confirms the mechanism.

**Evidence:** `docs/failure-patterns.md`, fd2/p5.log, fd2/p1.log

---

## Claim 13: Plan and Verification: "no enforcement file", "about 140 code lines", "93 ok, 0 not ok", the probe's exit 3 and first line, "151 test files"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:100-107`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these figures at 95cd814a in this sandbox; does not establish a confined run, which is unavailable here.
**Legibility-target:** for-orchestrator-synthesis

P4 gave 93 ok and 0 not ok, the quoted probe line with exit 3, and `151 test file(s) checked, no unstubbed network spawns` with exit 0. `scripts/questions.sh` is not in the gate's `enforcement` pattern. The diff is 138 lines.

**Evidence:** `hooks/live-verify-gate.sh:119`, fd2/p4.log

---

## Claim 14a: Item 4: "with Q-003 and an agent entry Q-041, it gave Q-042 before `migrate` and Q-004 after it, on the old script and the new one"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sequence on both scripts, that this repository has no such file, and that `check` refuses agent entries opened from 2026-10-30; does not establish the stated condition for it (Claim 14b).
**Legibility-target:** for-orchestrator-synthesis

P1 printed Q-042, then `moved Q-041 (agent) to …/roadmap-from-questions.md`, then Q-004, on both scripts.

**Evidence:** `scripts/questions.sh:755-832`, `scripts/questions.sh:655-673`, fd2/p1.log

---

## Claim 14b: "It needs an old project that is migrated with its newest entry an agent entry; `check` has refused new ones since 2026-10-30"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:119`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated precondition for the ID reuse; does not establish how often agents file such an entry, nor dispute leaving the fix out of this branch.
**Legibility-target:** for-author

An old project is not needed. A single agent entry misfiled today in any project is enough, because `check`'s refusal tells the reader to run the command that causes the reuse:

```bash
# scripts/questions.sh, cmd_check
echo "  ✗ $id: route '$route' is refused in questions.md; it belongs in $home — run: $QS_CMD migrate" >&2; rc=1
```

(excerpt is one line of `cmd_check`, which ends at :562 — read)

P5 used a fresh fixture with Q-003 and an agent entry Q-041 opened **2026-12-29**, on both scripts:

1. `check` exits 1 and prints "run: … migrate".
2. `next-id` gives Q-042.
3. `migrate` moves Q-041.
4. `check` exits 0, "structure valid".
5. `next-id` gives **Q-004**, though Q-041 is still a heading in `roadmap-from-questions.md`, and that text keeps its ID when folded into the roadmap.

So the refusal since 2026-10-30 does not close the path: following it leads there. The dev cycle would rank this item too low on the present wording. A precise version: "It needs an agent entry with the highest ID, moved by `migrate`: an old project, or a new entry misfiled in `questions.md`, since `check` refuses that one by telling the reader to run `migrate`."

**Evidence:** `scripts/questions.sh:408-562`, `scripts/questions.sh:755-832`, fd2/p5.log

---

## Claim 15: Item 1, the replacement wording for watch Q-498, condition 4 and "When it is read"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:112-116`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both anchor texts exist in the watch (the second anchor also in main's copy), that the result reads on into "3/14, 5/15, …", and that a reader gets the right N with or without a `build go` row; does not establish future slug forms.
**Legibility-target:** for-orchestrator-synthesis

With the row, `real choice` already leaves out `approve-*` and `reapprove-*` (`scripts/questions.sh:965-966`), so N needs no hand subtraction. Without it, the wording restores the old rule.

**Evidence:** `docs/working/watching.md:393-408`, `scripts/questions.sh:959-967`

---

## Claim 16: Item 2: with a backslash sequence in the heading, `archive` prints "archived 1 entry", the entry stays, the archive gets only a blank line, and `check` calls the heading malformed

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `\t`, on both scripts, and the same false success from `migrate`; does not establish other backslash sequences.
**Legibility-target:** for-orchestrator-synthesis

P1 shows each step. The archive's only other change is its regenerated index table. `migrate` likewise printed "migrated 1 entry" and left the entry in place.

**Evidence:** `scripts/questions.sh:304-315`, `scripts/questions.sh:618-651`, fd2/p1.log

---

## Claim 17: Item 3: "`check` does not name a heading at another level, indented, or with two blanks …, though no command lists such an entry and `next-id` now counts its number"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three shapes with `index`, `check` and `open`; does not establish what an older project's files hold.
**Legibility-target:** for-orchestrator-synthesis

P1: `check` exits 0 with all three shapes present, and `open` lists only Q-003. `check` greps `'^### Q-'`.

**Evidence:** `scripts/questions.sh:408-562`, fd2/p1.log

---

## Claim 18: "The health check's result is in the marker commit."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:108`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the five commits up to 95cd814a; does not establish whether a later commit will carry the result.
**Legibility-target:** for-orchestrator-synthesis

None of the five commit messages mentions the health check (paraphrased — no quote available because the claim covers absence of matches). The sentence seems to point at a commit made when the loop finishes. To verify it, check that commit once it exists. I did not run the health check.

**Evidence:** `git log main..HEAD`

---

## Claim 19: Usage text of `next-id`: "one past the highest in any `#` heading that starts with an ID, malformed or fenced ones included …; refused, with no ID, when a file cannot be read or that number has more than 18 digits"

**Location:** `scripts/questions.sh:37-41`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all heading levels, up to three leading spaces, a tab or several blanks, column-0 fences, and each refusal; does not cover a quoted (`> ###`) heading or one indented four or more spaces, which are not counted.
**Legibility-target:** for-orchestrator-synthesis

The pattern is `'^ {0,3}#+[[:blank:]]+Q-[0-9]+'` (`scripts/questions.sh:661`; `cmd_next_id` continues to :673 — read). An unknown command prints this text and exits 1. The 18-digit test is on length, so a 22-digit zero-padded 41 is refused too, which fits the wording.

**Evidence:** `scripts/questions.sh:655-673`, fd2/p1.log

---

## Claim 20: Usage text of `counts`: what the `build go` and `real choice` rows hold

**Location:** `scripts/questions.sh:54-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ask_class`, `cmd_counts` and step 8 of the skill; does not establish that every slug starting `approve-` is a brief's go, since the match is by prefix only.
**Legibility-target:** for-orchestrator-synthesis

`elif [[ "$2" == approve-* || "$2" == reapprove-* ]]; then printf 'build go'` and `else printf 'real choice'` (`scripts/questions.sh:965-966`), reached only for `you: judgment`. The skill files `approve-STEM` before a build, and `reapprove-N-STEM` when a brief "would run again" after a substantial surprise.

**Evidence:** `scripts/questions.sh:959-967`, `scripts/questions.sh:982-1090`, `skills/dev-cycle/SKILL.md:1291-1318`, fd2/p2.log, fd2/p4.log

---

## Claim 21: "`$(( ))` runs a command hidden in what it is given, and parse_entries' ID is everything up to the first " · "."

**Location:** `scripts/questions.sh:653-654`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a command hidden in a subscript; does not cover a bare `$(…)` in the value, which bash rejects as a syntax error without running it.
**Legibility-target:** for-orchestrator-synthesis

P1: `LIVE[$(touch M)]` ran on the old script and `$(touch M)` alone did not. Neither runs on the new one.

**Evidence:** `scripts/questions.sh:655-673`, `scripts/questions.sh:234-289`, fd2/p1.log

---

## Claim 22: "grep exits 1 for no heading (the first ID) and 2 for a file it cannot read" and "Past 18 digits bash arithmetic can wrap, and give an ID in use"

**Location:** `scripts/questions.sh:660-664`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU grep 3.8, each of the three files unreadable while another matches, an unreadable file with no match anywhere, and no heading at all, under `set -euo pipefail`; does not establish other grep builds.
**Legibility-target:** for-orchestrator-synthesis

Each unreadable case exits 1 with no ID, and no heading gives Q-001. 18 nines plus 1 is right. 2^64 plus 1 gives 1, and 19 nines plus 1 gives a negative number.

**Evidence:** `scripts/questions.sh:655-673`, fd2/p1.log, fd2/p5.log

---

## Claim 23: `next-id` never prints an ID a `#` heading in the three files uses, and answers an ordinary file as before (submitted in the brief, item 3)

**Location:** `scripts/questions.sh:655`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers zero-padded IDs, no entries, empty files, no watching.md, CRLF, a NUL byte, invalid UTF-8, a watching file that is a link to a file, a directory, a FIFO or a dangling link; does not cover headings in `roadmap-from-questions.md` (Claim 14a).
**Legibility-target:** for-orchestrator-synthesis

Old and new gave the same answer on every ordinary case in P1 and on the 60 commits of P2. They differ only on malformed headings, unreadable or odd files, and IDs over 18 digits.

**Evidence:** `scripts/questions.sh:655-673`, fd2/p1.log, fd2/p2.log

---

## Claim 24: Comments and names of the four `next-id` tests

**Location:** `test/questions-doc.bats:238-299`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment and each heading or file tried separately on the old script, not only the first that fails; does not claim the exact text of the brief's example, which used Q-001 where the test uses Q-041.
**Legibility-target:** for-orchestrator-synthesis

- "an arithmetic error and a wrong ID; the last was right": the old script gave `unbound variable`, Q-083 and Q-042.
- All five skipped headings gave Q-004 on the old script in each of the three files.
- 2^64 gave Q-001, which the fixture uses. An unreadable archive, a dangling link and a directory each gave an ID.

**Evidence:** fd2/p1.log, fd2/p4.log, fd2/p5.log

---

## Claim 25: Comments and name of the `counts` test

**Location:** `test/scripts/questions-counts.bats:251-281`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the waits, option counts, the 8 and 8 totals, and the move to `real choice` under plain slugs; does not establish the totals for entries with a malformed route, which stop the count.
**Legibility-target:** for-orchestrator-synthesis

On the old script it fails at the missing `build go` row, with `real choice | 6 | 5 | 3 | 1 | 4`. The merge row's second answer is setup's Q-013, as the comment says.

**Evidence:** `test/scripts/questions-counts.bats:12-55`, fd2/p4.log

---

## Claim 26: The commit messages' statements about code, files and sizes

**Location:** commits 7c65e7f9, e13c114d, d19fe28c, 9c4c62fe, 95cd814a
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the described code changes, "123 code lines" at 7c65e7f9, "138 code lines" later, and "only comments and the research doc change" at 9c4c62fe; does not cover their counts of review findings (Claim 27).
**Legibility-target:** for-orchestrator-synthesis

Added plus removed lines in scripts and tests are 22+7+59+35 = 123, then 26+9+68+35 = 138. Before e13c114d a watching file that was not a plain file was passed over: `[[ ! -f "$WATCHING" ]] || files+=("$WATCHING")`.

**Evidence:** `git diff --numstat 01a51b2e 7c65e7f9`, `git diff --numstat main...HEAD`, `git show e13c114d`, `git show 9c4c62fe`

---

## Claim 27: The commit messages' review tallies ("no red, nine ambers", "six ambers fixed", "rubric rows A1-A9 and C1-C4", "five sentences and one stale size")

**Location:** commits e13c114d, d19fe28c, 9c4c62fe, 95cd814a
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing beyond the fact that those commits do change the rubric and override-log files; does not establish any tally.
**Legibility-target:** for-orchestrator-synthesis

The tallies come from this branch's review files, which the brief told me not to read. Comparing them with the rubric would settle it.

**Evidence:** `git show --stat d19fe28c`, `git show --stat 95cd814a`

---

## Claims Requiring Attention

### Incorrect
- **Claim 14b** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:119`): the ID reuse after `migrate` does not need an old project. A new agent entry misfiled in `questions.md` reaches it, because `check`'s own refusal says to run `migrate`. Reword the condition.

### Stale
- None.

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:69-70`): the trap is the one *shell* command string (`python3 -c` at `scripts/questions.sh:449` is a fixed program string too), some awk text is the lib's, and the `printf` row omits `ask_class`. All are safe.

### Unverifiable
- **Claim 18** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:108`): no marker commit exists at 95cd814a. Check it when it is made.
- **Claim 27** (commit messages): needs the branch's rubric, which I was told not to read.

No fabricated symbol or option was found, so nothing belongs in the hallucination-pattern log.

## Goal-Alignment Note

- **Success criterion:** a complete code-fact-check report, in the skill's format, returned as your final message (not written to a file).
- **Answered:** all eight items of the brief. Items 1, 2, 3, 7 and 8 hold, except that the commit messages' review tallies were not checked. Item 4 found no unsafe place missing, with loose wording in Claim 9. Item 5 holds, the Q-498 wording included. Item 6 holds except the stated condition in "For the dev cycle" item 4 (Claim 14b).
- **Out of scope:** the files under docs/reviews/ named for this branch, code quality, and the health check, which I did not run. No tracked file was changed, and my probes have all ended.
- **Escalate:** Claim 14b, before the dev cycle ranks that item. The behavior is the same on main, so it is a wording fix here and not a regression.
