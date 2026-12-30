# Code Fact-Check Report

Commit: 95cd814a

**Repository:** /workspace/.worktrees/wt-2026-12-29-questions-script-two-fixes (branch fix/questions-script-two-fixes)
**Scope:** full branch, `git diff main...HEAD` at 95cd814a, without docs/reviews/; plus the five commit messages
**Checked:** 2026-12-29
**Total claims checked:** 36
**Summary:** 33 verified, 2 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

**Independence note.** The brief says not to read this branch's reports under docs/reviews/. To check the commit messages that cite "rubric rows A1-A9", I printed this branch's rubric (first 95 lines, long lines cut) before my own probes ran. I also printed the lines pass 2 added to `override-log.md`. I had therefore seen the earlier passes' finding titles. The verdicts below rest on my own runs and reading, but this replicate is not fully blind. I read none of the fact-check or critic reports, and no other agent's scratch directory beyond a listing of the shared parent. I did read the author's `probe.sh`, `hist.sh` and `out*.txt` there, then wrote and ran my own probes.

**Execution log.** Scripts and output are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/fd1/`, written F/ below. "Old" is `oldtree/scripts/questions.sh`, which I diffed as identical to `git show 01a51b2e:scripts/questions.sh`.

| Run | Command | Working directory | Exit | Time (-08:00) | Output |
|---|---|---|---|---|---|
| R1 | `bash F/p1.sh`: headings, ordinary variants, refusals, usage text | temp dir under F/ | not recorded; ran to its last line | 2026-12-29T18:23:59 | F/p1.txt |
| R2 | `bash F/p2.sh`: archive and migrate with a backslash; migrate, then next-id | temp dir under F/ | not recorded; ran to its last line | 18:24:05 | F/p2.txt |
| R3 | `bash F/counts.sh`: old and new `counts` on four windows | worktree | each `counts` run 0 | 18:24:06 | F/counts.txt, F/co-*.txt, F/cn-*.txt |
| R4 | `bash F/hist2.sh`: 60 past commits; new tests on the old script | temp dir under F/ | whole command 0 | 18:25:39 | F/hist2.txt |
| R5 | `bash F/p3.sh OLD` and `bash F/p3.sh NEW`: 1,764 runs each | temp dirs under F/ | whole command 0 | 18:25:39 | F/p3-old.txt, F/p3-new.txt |
| R6 | `bash F/gate.sh`: three test files, confinement probe, hermeticity lint | worktree | 0 / 3 / 0 | 18:28:45 | F/suite.txt, F/confine.txt, F/lint.txt |
| R7 | `bash F/p4.sh`: more headings; 150 random well-formed file sets | temp dir under F/ | 0 | 18:30:19 | F/p4.txt |

`docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern, and there is nothing to add.

In claim locations, "research doc" is `docs/working/research-2026-12-29-questions-script-two-fixes.md`.

---

## Claim 1: FP-227, "next-id-ran-a-command-hidden-in-a-malformed-heading-because-bash-arithmetic-expands-a-subscript…"

**Location:** `docs/failure-patterns.md:370`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the schema form, numbering, both category tokens, the ref path and the stated cause; does not establish that no other category fits better.
**Legibility-target:** for-orchestrator-synthesis

The number follows FP-226. `untrusted-interpolation` and `structural-parse` are both in the file's vocabulary, and the ref exists. The old script ran the hidden command (R1).

**Evidence:** `docs/failure-patterns.md:369-370`, F/p1.txt

---

## Claim 2: "Four of the five new tests fail there: three for `next-id`, one for `counts`. The fifth … pins what already worked. All five pass now."

**Location:** research doc `:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two documented commands on the old and new scripts; does not establish that every sub-case of a multi-case test fails, since each stops at its first failure (see claim 31).
**Legibility-target:** for-orchestrator-synthesis

R4 on the old script: three `next-id` tests and the `counts` test are `not ok`, and "next-id gives Q-001 when no file has an entry" is `ok`. R6 on the new script: 93 ok, 0 not ok.

**Evidence:** F/hist2.txt, F/suite.txt

---

## Claim 3: The reproduction table, every row, old and new

**Location:** research doc `:12-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all listed headings in a file whose only other entry is Q-003; does not establish headings the table does not list (claim 23).
**Legibility-target:** for-orchestrator-synthesis

Every cell reproduced in R1, including the marker file created, `follow: unbound variable`, Q-083, Q-004, Q-001 for 2^64, and the new refusal naming the ID.

**Evidence:** F/p1.txt

---

## Claim 4: "old and new agree on the questions files of 60 past commits (every twelfth in the `git log` …, the newest 60 of them), and both give Q-561 at 01a51b2e"

**Location:** research doc `:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that sample as re-drawn from 01a51b2e, plus 150 random well-formed file sets of mine (LF and CRLF, 1 to 4 digits); does not establish agreement on malformed files, where the scripts differ by design.
**Legibility-target:** for-orchestrator-synthesis

R4: `n=60 same=60 diff=0`. R7: 0 disagreements. R3: Q-561 from both.

**Evidence:** F/hist2.txt, F/p4.txt, F/counts.txt

---

## Claim 5: The `counts` figures before and after, and "no other line of the output differs … the only difference is the new row, all zeros"

**Location:** research doc `:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both quoted windows on the branch's questions files; does not establish figures once later answers are archived.
**Legibility-target:** for-orchestrator-synthesis

R3 printed `29 | 26 | 17 | 0 | 10` on the old script, then `8 | 5 | 4 | 0 | 0` and `21 | 21 | 13 | 0 | 10` on the new. The September window differs only by `| build go | 0 | 0 | 0 | - | - |`; its counts are zeros and its wait cells are dashes.

**Evidence:** F/counts.txt

---

## Claim 6: "What exists": how `parse_entries`, `ask_class`, `cmd_counts`, `ANSWER_AWK` and the go slugs work

**Location:** research doc `:28-31`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four bullets; does not establish the tab handling the brief leaves out.
**Legibility-target:** for-orchestrator-synthesis

`/^### Q-[0-9]+ / {` and `split(line, parts, " · ")` (`scripts/questions.sh:248-252`; excerpt, rest of parse_entries read). `if (substr(s, 1, 3) == "[1]") return "keep"` (`scripts/lib/dev-cycle-read.sh:1172`; excerpt, rest of option() read). Both slug forms are at `skills/dev-cycle/SKILL.md:1293` and `:1314`.

**Evidence:** `scripts/questions.sh:234-289`, `scripts/questions.sh:959-967`, `scripts/lib/dev-cycle-read.sh:1168-1228`

---

## Claim 7: Invariants: only the ID on stdout and the rules' path on stderr; zero-padded IDs decimal; the columns and every line but the rows unchanged

**Location:** research doc `:35-37`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers successful `next-id` runs, IDs 008, 021 and 099, and the four `counts` windows; does not establish that a refusal prints the rules' path (it does not).
**Legibility-target:** for-orchestrator-synthesis

Shown by R1, R3 and `test/scripts/questions-table.bats:129-133`, which passed in R6.

**Evidence:** F/p1.txt, F/counts.txt, F/suite.txt

---

## Claim 8: "A malformed ID: its leading digits, not a refusal … read from every `#` heading that starts with an ID, at any level and up to three spaces in … `check` does not see it"

**Location:** research doc `:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers levels 1 to 7, up to three leading spaces, and a tab or two blanks after the `#`; does not establish `###Q-041` with no blank, four-space indents, `### **Q-041**`, or quoted and listed headings, none of which is counted.
**Legibility-target:** for-orchestrator-synthesis

R1 and R7 give Q-042 for each covered shape. `check` names `### Q-041· …` and `### Q-041` as malformed, and names none of the level-4, indented or two-blank ones.

**Evidence:** `scripts/questions.sh:661`, F/p1.txt, F/p4.txt

---

## Claim 9: "When it does refuse: a file it cannot read, a watching file that is not a plain file (as `open` refuses it), and a highest ID of more than 18 digits … The old code printed an ID … when the live file or the archive could not be read."

**Location:** research doc `:44`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unreadable live, archive and watching files, a dangling link, a directory, a FIFO, and 19 and 20 digits; does not establish a `QUESTIONS_WATCHING` file inside a directory that cannot be searched, which reads as absent (Q-004 printed with Q-050 in that file, old and new alike).
**Legibility-target:** for-orchestrator-synthesis

Every covered case exits 1 with nothing on stdout. The old script printed Q-004 with the archive unreadable and Q-001 with the live file unreadable. With watching.md unreadable it exited 2 and printed no ID, which fits the doc's narrower wording. A small ID padded to 20 digits is also refused, where the old script answered Q-042.

**Evidence:** `scripts/questions.sh:655-672`, F/p1.txt

---

## Claim 10: "The archive's older `auto-approve-…` slugs do not match, and no judgment entry with an `approve-` slug is older than the rule."

**Location:** research doc `:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the questions files at this commit; does not establish other projects' files.
**Legibility-target:** for-orchestrator-synthesis

The first `approve-` entry is Q-553, opened 2026-12-29; the rule is dated 2026-12-28 (paraphrased — no quote available because it is a grep over both questions files). The `approve-*` pattern is anchored at the slug's start.

**Evidence:** `scripts/questions.sh:965`, `docs/decisions/log.md:122`

---

## Claim 11: "The first-option column is printed for the first rows of the class list, up to a count taken before the other routes are added"

**Location:** research doc `:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which rows print a number and which print `n/a`; does not establish how answers are read.
**Legibility-target:** for-orchestrator-synthesis

`local judged=${#classes[@]}` comes before the loop that appends routes, and the cell tests `(( i < judged ))` (`scripts/questions.sh:1072-1083`).

**Evidence:** `scripts/questions.sh:1072-1083`

---

## Claim 12a: "Every place where text from a questions file could be evaluated": is each row's reason true?

**Location:** research doc `:51-71`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reason in every row, read against its whole function, with R5 behind it; does not establish payload shapes beyond the six tried.
**Legibility-target:** for-orchestrator-synthesis

All reasons hold. The subscripted arrays are all `local -A`. `section_problem` prints `$1` or `1`. `counts` requires `^Q-[0-9]+$` before it uses an ID. There is no `eval` and no `sh -c`. No unsafe place is missing.

**Evidence:** `scripts/questions.sh:404-413`, `:417-561`, `:752-826`, `:969`, `:982-1090`, F/p3-new.txt

---

## Claim 12b: The table lists "every place", "Read from every … `printf` and `awk -v` in the script"

**Location:** research doc `:49-71` (the `printf` row, `:68`, and the awk row, `:70`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the table's completeness and labels only; does not affect safety, since the omitted place is safe.
**Legibility-target:** for-author

- **Missing place:** the `printf` row names `render_index`, `cmd_open` and `cmd_counts`. `ask_class` also prints entry text, the route: `printf '%s' "${1#you: }"` (`scripts/questions.sh:962`; excerpt, rest of ask_class read). It is safe: the format is fixed and the route is already validated.
- **Label:** the awk row says the programs' "text is the script's own". `FENCE_AWK` and `ANSWER_AWK` come from the sourced `scripts/lib/dev-cycle-read.sh`.
- **Precise version:** add `ask_class` to the `printf` row, and say "the script's own or its lib's".

**Evidence:** `scripts/questions.sh:959-967`, `scripts/questions.sh:1057`, `scripts/lib/dev-cycle-read.sh:1188`

---

## Claim 13: The probe paragraph: six payloads, seven fields, "6 of the 588 runs that carried a `LIVE[…]` payload, all of them `next-id` …", none on the new script

**Location:** research doc `:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an independent rebuild of the described matrix; does not establish other payloads or `init`.
**Legibility-target:** for-orchestrator-synthesis

R5 made 1,764 runs per script, 588 of them with a `LIVE[…]` payload. The old script ran the command 6 times, all `next-id`, first payload, ID field. The new script ran it 0 times and printed no arithmetic error. The other four payloads ran nothing on either script.

**Evidence:** F/p3-old.txt, F/p3-new.txt

---

## Claim 14: "Who reads the counter's output or its class names", and "No script reads the output."

**Location:** research doc `:75-88`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked files in this repo; does not establish readers in other projects or installed copies.
**Legibility-target:** for-orchestrator-synthesis

- In `scripts/`, `hooks/`, `workflows/` and `guides/`, only `scripts/questions.sh` itself matches (paraphrased — no quote available because the claim is about absent matches).
- Q-498 is the only open watch that reads `real choice`. Q-446 reads the merge row. Q-262, Q-355 and Q-381 are ANSWERED.
- The "Undated" line names Q-558 to Q-560, as the row-99 entry says.
- The older digests' windows end by 2026-12-28, before the first go entry.

**Evidence:** `docs/working/watching.md:341-353`, `:404`, `:714-727`, `:767-768`, `:801-802`, `skills/dev-cycle/SKILL.md:1355`, F/counts.txt

---

## Claim 15: Gotchas: the grep returns those nine entries; FP-171 and FP-032 bear on this work; "`$(...)` clears `set -e` inside itself …"

**Location:** research doc `:92-94`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep on main's file and bash's default; does not establish shells with `inherit_errexit`, where the pipeline does stop.
**Legibility-target:** for-orchestrator-synthesis

The grep on main lists exactly the nine; the branch adds FP-227. A `false` inside `$( { … } | tail )` was passed over (R1, last lines).

**Evidence:** `docs/failure-patterns.md:175`, `:314`, F/p1.txt

---

## Claim 16: "no enforcement file by `hooks/live-verify-gate.sh`, about 140 code lines"

**Location:** research doc `:100`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate's enforcement pattern and the line count; does not establish other gates' path lists.
**Legibility-target:** for-orchestrator-synthesis

The `enforcement=` pattern (`hooks/live-verify-gate.sh:119`) holds no `questions.sh`. Script and tests total 35 + 68 + 35 = 138 changed lines.

**Evidence:** `hooks/live-verify-gate.sh:119`

---

## Claim 17a: "93 ok, 0 not ok"; "`--probe` exits 3; its first line: …"; the lint "exit 0, 151 test files, no unstubbed network spawns"

**Location:** research doc `:106-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three commands in this container; does not establish a confined run.
**Legibility-target:** for-orchestrator-synthesis

All three reproduced in R6, with the quoted first line exact.

**Evidence:** F/suite.txt, F/confine.txt, F/lint.txt

---

## Claim 17b: "The health check's result is in the marker commit."

**Location:** research doc `:108`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether that commit exists yet; does not establish the health check's result, which I did not run.
**Legibility-target:** for-orchestrator-synthesis

No marker commit exists at 95cd814a (paraphrased — no quote available because the claim is about an absent commit). It can be checked once the marker is written.

**Evidence:** `git log main..HEAD` (five commits, none a marker)

---

## Claim 18: Item 1, the replacement wording for watch Q-498, condition 4

**Location:** research doc `:112-116`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the anchors, the arithmetic and the fallback for an older script; does not establish a go question filed under some other slug, which would stay in `real choice`.
**Legibility-target:** for-orchestrator-synthesis

- Both anchor phrases exist once in condition 4 (`docs/working/watching.md:404`), and "the entry IDs left out of N" is in the "When it is read" line (`:399`).
- A reader following the new text counts right. `counts` always prints a `build go` row, even all zeros, so "no such row" does mean an older script. The fallback names the same slugs `ask_class` tests.
- For 2026-12-29 the new text gives N = 0; the old output without the hand step would give 8.
- The seven N/M pairs that follow the replaced text stay in place and read on correctly.

**Evidence:** `docs/working/watching.md:399-404`, `scripts/questions.sh:959-967`, `:1072-1083`, F/counts.txt

---

## Claim 19: Item 2, "`archive` can say it moved an entry it left in place"

**Location:** research doc `:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `\t` in an ANSWERED entry's ID for `archive` and in a trigger entry's ID for `migrate`; does not establish other backslash sequences.
**Legibility-target:** for-orchestrator-synthesis

R2: "archived 1 entry", the entry still in the live file, one blank line added to the archive (its index table is also regenerated), and `check` names the heading. `migrate` likewise prints "migrated 1 entry" and leaves the entry. Old and new are the same.

**Evidence:** `scripts/questions.sh:304-315`, `:610-630`, F/p2.txt

---

## Claim 20: Item 3, "`check` does not name a heading at another level, indented, or with two blanks"

**Location:** research doc `:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three shapes; does not establish what widening `check` would do to other projects.
**Legibility-target:** for-orchestrator-synthesis

R1 shows 0 malformed lines for each. `check` reads `grep -a '^### Q-' "$file"`, which this branch does not change.

**Evidence:** `scripts/questions.sh:417-561`, F/p1.txt

---

## Claim 21: Item 4, "it gave Q-042 before `migrate` and Q-004 after it, on the old script and the new one"

**Location:** research doc `:119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Q-003 (owner) with Q-041 (agent), the refusal of agent entries opened from 2026-10-30, and the file's absence here; does not establish deferred or trigger entries, which go to watching.md and stay counted.
**Legibility-target:** for-orchestrator-synthesis

R2 gave Q-042, then Q-004, on both scripts, with `### Q-041 · b` in `roadmap-from-questions.md`. That file does not exist in this repo.

**Evidence:** `scripts/questions.sh:752-826`, F/p2.txt

---

## Claim 22: The usage text prints for an unknown command, with the new `next-id` and `counts` wording

**Location:** `scripts/questions.sh:28-58`, `:1101-1104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the text is printed; does not establish its content (claims 23 to 25).
**Legibility-target:** for-orchestrator-synthesis

R1: `questions.sh nosuch` prints both passages in full.

**Evidence:** F/p1.txt

---

## Claim 23: "print the next free Q-NNN, one past the highest in any `#` heading that starts with an ID, malformed or fenced ones included"

**Location:** `scripts/questions.sh:37-39`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Markdown `#` headings (a blank after the `#`, at most three spaces in) in the live, archive and watching files; does not establish `###Q-041` with no blank (passed over, and not named by `check`), four-space indents, quoted, listed or bold headings, one after a NUL byte on its line, or `roadmap-from-questions.md` (claim 21).
**Legibility-target:** for-orchestrator-synthesis

No covered shape gave an ID in use. CRLF, NUL and invalid UTF-8 files, no entries, no watching.md, and padded IDs answered as on the old script. The one difference was a bare `### Q-041` with a CR, which the old script missed.

**Evidence:** `scripts/questions.sh:655-672`, F/p1.txt, F/p4.txt

---

## Claim 24: "refused, with no ID, when a file cannot be read or that number has more than 18 digits"

**Location:** `scripts/questions.sh:40-41`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusals of claim 9; does not establish a watching file in an unsearchable directory, reachable only by an override, where an ID is still printed.
**Legibility-target:** for-orchestrator-synthesis

Every covered case printed nothing on stdout and exited 1.

**Evidence:** F/p1.txt

---

## Claim 25: "The `build go` row is the owner's go on a brief before its build starts, or runs again (a judgment entry, slug approve-STEM or reapprove-N-STEM); `real choice` is every judgment entry no other row holds"

**Location:** `scripts/questions.sh:54-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ask_class` and `skills/dev-cycle/SKILL.md` step 8; does not establish that a slug starting `approve-` is about a brief, since the code tests only the prefix.
**Legibility-target:** for-orchestrator-synthesis

`elif [[ "$2" == approve-* || "$2" == reapprove-* ]]; then printf 'build go'` comes after the route test, and `else printf 'real choice'` is the last branch. Step 8 says a brief that "would run again gets a new entry, slug `reapprove-N-STEM`".

**Evidence:** `scripts/questions.sh:959-967`, `skills/dev-cycle/SKILL.md:1292-1316`, F/suite.txt

---

## Claim 26: "`$(( ))` runs a command hidden in what it is given, and parse_entries' ID is everything up to the first " · ""

**Location:** `scripts/questions.sh:653-654`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a command substitution inside an array subscript; does not establish that a bare `$(…)` in the text runs (it does not).
**Legibility-target:** for-orchestrator-synthesis

Shown by R1 and R5.

**Evidence:** `scripts/questions.sh:248-252`, F/p3-old.txt

---

## Claim 27: "grep exits 1 for no heading (the first ID) and 2 for a file it cannot read."

**Location:** `scripts/questions.sh:660`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU grep here, including one unreadable file while another matches, under `set -e` and pipefail; does not establish other grep implementations.
**Legibility-target:** for-orchestrator-synthesis

No heading gives Q-001. An unreadable archive beside a matching live file gives the refusal, with grep's own line naming the file. The `||` list keeps `set -e` from ending the script before the test on `$?`.

**Evidence:** `scripts/questions.sh:655-672`, F/p1.txt

---

## Claim 28: "Past 18 digits bash arithmetic can wrap, and give an ID in use."

**Location:** `scripts/questions.sh:664`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bound: 18 nines plus one is right, 2^63-1 and 2^64 wrap on the old script; does not establish that every longer ID would wrap (a padded small one would not, and is refused too).
**Legibility-target:** for-orchestrator-synthesis

R1 gives Q-1000000000000000000 for 18 nines. The old script gave Q--9223372036854775808 and Q-001 for the other two.

**Evidence:** F/p1.txt

---

## Claim 29: "the judgment rows, which have a first option"

**Location:** `scripts/questions.sh:1073`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which rows show a number; does not establish the numbers themselves.
**Legibility-target:** for-orchestrator-synthesis

R3 shows numbers for the four judgment rows and `n/a` for walkthrough, terminal and fyi.

**Evidence:** `scripts/questions.sh:1072-1083`, F/counts.txt

---

## Claim 30: "The first is the brief's reproduction … The next two gave an arithmetic error and a wrong ID; the last was right." and "check still names each of them as malformed."

**Location:** `test/questions-doc.bats:257-258`, `:266`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four headings, each alone; does not establish that the test reaches the later ones on the old script, where it stops at the first.
**Legibility-target:** for-orchestrator-synthesis

On the old script: `unbound variable`, Q-083, and Q-042 for `### Q-041 · ` with its trailing blank (R7). The new test passes, `check` lines included.

**Evidence:** F/p1.txt, F/p4.txt, F/suite.txt

---

## Claim 31: "an ID in a heading the entry readers skip, in each of the three files" and "2^64 wraps to 0 … which would print Q-001, in use here … A dangling link, then a directory"

**Location:** `test/questions-doc.bats:273-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated reason; does not establish per-case failure from the tests alone, so I ran the later cases separately in R1, with the skipped headings in the live file only.
**Legibility-target:** for-orchestrator-synthesis

On the old script the first test fails with Q-004 and the second with Q-001, which the fixture holds. The later sub-cases also give a wrong ID there: Q-004 for every other skipped heading, the unreadable archive, the dangling link and the directory.

**Evidence:** F/hist2.txt, F/p1.txt

---

## Claim 32: The counts test: "Waits 1, 1 and 4; [1] twice, [2] once", "8 opened …, 8 answered (all but Q-037, and setup's Q-013, which the first commit above dates)", "the go row's numbers move to real choice"

**Location:** `test/scripts/questions-counts.bats:329-364`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture's arithmetic and the reason it fails on the old script; does not establish the real files' totals (claim 5).
**Legibility-target:** for-orchestrator-synthesis

Seven of Q-030 to Q-036 plus Q-013 make 8 answered. The old script fails for want of the row, with `| real choice | 6 | 5 | 3 | 1 | 4 |`, the same 6 and 5 the test expects after renaming.

**Evidence:** F/hist2.txt, F/suite.txt

---

## Claim 33: Commit 7c65e7f9: "takes the digits of every heading that starts with an ID, and gives no ID when a file cannot be read …", "123 code lines"

**Location:** commit 7c65e7f9
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script at that commit and the size (29 + 59 + 35 = 123); does not establish a watching.md that was a directory or dangling link, which that commit passed over and e13c114d fixed.
**Legibility-target:** for-orchestrator-synthesis

At that commit: `[[ ! -f "$WATCHING" ]] || files+=("$WATCHING")` (excerpt, rest of cmd_next_id read).

**Evidence:** `git show 7c65e7f9:scripts/questions.sh` lines 654-670

---

## Claim 34: Commit e13c114d: "two comments and six research-doc sentences said more than the code does", "rubric rows A1-A9 and C1-C4"

**Location:** commit e13c114d
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the count of corrected comments and the rows cited; does not affect the code or any file at HEAD.
**Legibility-target:** for-author

The commit corrects three overstated comments, not two:

- the one above `cmd_next_id` ("naming the heading stays check's job");
- "Past 18 digits bash arithmetic wraps", now "can wrap";
- the test comment "The others gave an arithmetic error or a wrong ID", now "The next two … the last was right".

"Two" holds only for the script's own comments. The six research-doc sentences and the row range match the rubric. Correcting this would mean rewriting the commit; no file needs an edit.

**Evidence:** `git show e13c114d -- scripts test`

---

## Claim 35: Commits d19fe28c, 9c4c62fe and 95cd814a: sizes, finding counts, "only comments and the research doc change"

**Location:** commits d19fe28c, 9c4c62fe, 95cd814a
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and which files each commit touches; does not establish what the drift checks said, which left no separate record I read.
**Legibility-target:** for-orchestrator-synthesis

138 lines at each commit. 9c4c62fe touches the research doc and only comment lines of the script. The rubric has nine ambers from pass 1 and six from pass 2, one of them the stale size. The declined findings are in `docs/reviews/override-log.md`.

**Evidence:** `git show --stat` of the three commits, `git diff --numstat main...COMMIT -- scripts test`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 12b** (research doc `:68`, `:70`): the "every place" table omits `ask_class`'s `printf '%s' "${1#you: }"`, a safe place, and calls awk programs sourced from `scripts/lib/dev-cycle-read.sh` "the script's own". Add `ask_class` to the `printf` row and say "or its lib's".
- **Claim 34** (commit e13c114d): "two comments" were three, counting the test comment. Commit message only; no file to edit.

### Unverifiable
- **Claim 17b** (research doc `:108`): the marker commit does not exist yet. Check it once written.

## Goal-Alignment Note

- **Success criterion:** "a complete code-fact-check report, in the skill's format, returned as your final message (not written to a file)."
- **Answered:** all eight items of the brief. No behaviour claim is wrong. `next-id` evaluated no heading text in 1,764 probe runs. It printed no ID that a Markdown `#` heading in the three files uses, except in the override-only unsearchable-directory case (claim 9). It matched the old script on 60 past commits and 150 random well-formed file sets. The new Q-498 wording counts right.
- **Out of scope:** code quality, whether to widen `check` or to read `roadmap-from-questions.md`, and the review files under docs/reviews/. I did not run the health check.
- **Escalate:** nothing blocks. Two things to weigh. This replicate saw the branch's rubric, so it is not fully independent. And `###Q-041 · slug`, with no blank after the `#`, is counted by neither `next-id` nor `check`; it is not a Markdown heading, so the usage text holds, but it is a plausible slip that the listed gaps do not name.
