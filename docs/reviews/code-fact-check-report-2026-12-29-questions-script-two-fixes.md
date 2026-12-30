# Code Fact-Check Report

**Commit:** 95cd814a
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-29-questions-script-two-fixes
**Scope:** `git diff main...HEAD` at 95cd814a, less docs/reviews/, plus the five commit messages
**Checked:** 2026-12-29
**Total claims checked:** 39
**Summary:** 33 verified, 3 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

Merged from three replicates, the most severe verdict winning. Each claim's text is the winning replicate's; "research doc" is `docs/working/research-2026-12-29-questions-script-two-fixes.md`, and the logs named are defined in the head of that replicate's own report (`code-fact-check-report-r1-`, `-r2-`, `-r3-2026-12-29-questions-script-two-fixes.md`). `(compound)` marks a replicate that judged a wider claim. r1 and r3 say that they saw the earlier passes' rubric while checking commit messages, so they are not fully blind; r2 did not.

---

## Claim 1: FP-227, "next-id-ran-a-command-hidden-in-a-malformed-heading-because-bash-arithmetic-expands-a-subscript…"

**Location:** `docs/failure-patterns.md:370`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 1): "Covers the field order, hyphenation, sequence number, vocabulary and ref; does not establish that `structural-parse` is the best label for a digits-only match." · r3 (its claim 1): "Covers the form, sequence, vocabulary and ref target; does not establish that the count tables above the entries are current."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 2): "Covers the two quoted `bats` commands on the old script and the same tests on the new one; does not establish the behavior under confinement." · r3 (its claim 2): "Covers both reproduction commands on the old script and all 93 cases on the new one; does not establish confined behaviour, since no confinement primitive exists here."
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two documented commands on the old and new scripts; does not establish that every sub-case of a multi-case test fails, since each stops at its first failure (see claim 31).
**Legibility-target:** for-orchestrator-synthesis

R4 on the old script: three `next-id` tests and the `counts` test are `not ok`, and "next-id gives Q-001 when no file has an entry" is `ok`. R6 on the new script: 93 ok, 0 not ok.

**Evidence:** F/hist2.txt, F/suite.txt

---

## Claim 3a: The reproduction table, every row, old and new

**Location:** research doc `:12-20`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2 (its claim 3): "Covers every heading in the table, each alone beside Q-003; does not establish results for several malformed headings at once." · r3 (its claim 3a): "Covers all the listed headings on both scripts under bash 5.2.15; does not establish the exact error wording on other bash versions."
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all listed headings in a file whose only other entry is Q-003; does not establish headings the table does not list (claim 23).
**Legibility-target:** for-orchestrator-synthesis

Every cell reproduced in R1, including the marker file created, `follow: unbound variable`, Q-083, Q-004, Q-001 for 2^64, and the new refusal naming the ID.

**Evidence:** F/p1.txt

---

## Claim 3b: "Q-001: the sum wrapped to 0"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:20`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r1 (its claim 3): "Covers all listed headings in a file whose only other entry is Q-003; does not establish headings the table does not list (claim 23)." · r2 (its claim 3): "Covers every heading in the table, each alone beside Q-003; does not establish results for several malformed headings at once."
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which quantity wraps for 2^64; does not affect the cell's result (Q-001), which is right.
**Legibility-target:** for-author

The ID wraps to 0, and the sum is 1. R3 ran `echo $((10#18446744073709551616)) $((10#18446744073709551616 + 1))`, which prints `0 1`. A sum of 0 would have printed Q-000. The test comment has it right: "2^64 wraps to 0 in bash arithmetic, which would print Q-001" (`test/questions-doc.bats:273`). Precise wording: "the number wrapped to 0".

**Evidence:** FD3/p1.log ("== misc"), `test/questions-doc.bats:273`

---

## Claim 4: "old and new agree on the questions files of 60 past commits (every twelfth in the `git log` …, the newest 60 of them), and both give Q-561 at 01a51b2e"

**Location:** research doc `:22`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 4): "Covers that sample (819 commits touch the two files, so 60 is a cut of every twelfth) and 01a51b2e; does not establish agreement on the commits not sampled." · r3 (its claim 4): "Covers that sample, stdout and exit code, redrawn from the doc's own description; does not establish the commits between samples."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 5): "Covers both windows on a clone checked out at 01a51b2e, stdout and stderr; does not establish later figures, which change as entries are archived." · r3 (its claim 5): "Covers both named windows on this branch's questions files (unchanged since 01a51b2e); does not establish the figures after later answers land."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 6): "Covers the mechanisms named; does not establish that "a blank" includes a tab, since the pattern takes a space only (a tab after the digits was unseen by the old `next-id` as well)." · r3 (its claim 6): "Covers each bullet against the named code; does not establish other readers of these fields."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 6): "Covers the mechanisms named; does not establish that "a blank" includes a tab, since the pattern takes a space only (a tab after the digits was unseen by the old `next-id` as well)." · r3 (its claim 6): "Covers each bullet against the named code; does not establish other readers of these fields."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 7): "Covers each stated behavior; does not establish that every refused number would have given a used ID (19 digits below 2^63 do not wrap, and the doc says only "could")." · r3 (its claim 7): "Covers unreadable live, archive and watching files, a dangling link, a directory and a FIFO as watching.md, and the slug history; does not establish refusal when QUESTIONS_WATCHING sits in a directory that cannot be searched (it then reads as absent, and an ID in use there can be missed)."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 7): "Covers each stated behavior; does not establish that every refused number would have given a used ID (19 digits below 2^63 do not wrap, and the doc says only "could")." · r3 (its claim 7): "Covers unreadable live, archive and watching files, a dangling link, a directory and a FIFO as watching.md, and the slug history; does not establish refusal when QUESTIONS_WATCHING sits in a directory that cannot be searched (it then reads as absent, and an ID in use there can be missed)."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 7): "Covers each stated behavior; does not establish that every refused number would have given a used ID (19 digits below 2^63 do not wrap, and the doc says only "could")." · r3 (its claim 7): "Covers unreadable live, archive and watching files, a dangling link, a directory and a FIFO as watching.md, and the slug history; does not establish refusal when QUESTIONS_WATCHING sits in a directory that cannot be searched (it then reads as absent, and an ID in use there can be missed)."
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
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified (compound)
**Replicate annotations:** r3 (its claim 7): "Covers unreadable live, archive and watching files, a dangling link, a directory and a FIFO as watching.md, and the slug history; does not establish refusal when QUESTIONS_WATCHING sits in a directory that cannot be searched (it then reads as absent, and an ID in use there can be missed)."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 8): "Covers the safe-or-not verdict and reason of every row except the two wordings in Claim 9; does not establish anything about the sourced lib beyond `oddwhy` and a search for `eval` and `sh -c`." · r3 (its claim 8a): "Covers every row's reason, and that no unsafe place is missing; does not cover the sourced lib's own code beyond what these commands use."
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
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 9): "Covers the completeness wording of these two rows and the `printf` row; does not put the safety conclusion in doubt, which holds for all of them." · r3 (its claim 8b): "Covers whether the list is complete; both places left out are safe, so the table's safety conclusion stands."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 10): "Covers my own rebuild of the described matrix; does not establish that the author's fixtures were identical to mine." · r3 (its claim 9): "Covers my own rebuild of the described matrix (7 commands, 6 payloads, 7 fields, 3 routes, 2 statuses); does not establish payload shapes outside those six."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 11): "Covers a `git grep` for the class name and the command over skills, scripts, hooks, guides, workflows, tests, decisions, watches and digests; does not establish readers in other repositories that use the installed script." · r3 (its claim 10): "Covers every live reader found by `git grep`, and each row's statement; does not list past research docs, closed briefs, and the roadmap and questions entries for this very task, which only mention the names in prose."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 12): "Covers the list, both cited patterns and the `set -e` mechanism; does not extend to the watching file, whose read came last, so its failure did stop the old script (exit 2)." · r3 (its claim 11): "Covers the grep's result, the two entries' text and bash's default; does not cover a shell with `inherit_errexit` set."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2 (its claim 13): "Covers these figures at 95cd814a in this sandbox; does not establish a confined run, which is unavailable here." · r3 (its claim 12): "Covers the hook's file list and the diff size; does not judge whether the review triggers themselves are right."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2 (its claim 13): "Covers these figures at 95cd814a in this sandbox; does not establish a confined run, which is unavailable here." · r3 (its claim 13a): "Covers these three commands in this container; does not establish a confined run."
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
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2 (its claim 18): "Covers the five commits up to 95cd814a; does not establish whether a later commit will carry the result." · r3 (its claim 13b): "Covers only whether that commit exists at 95cd814a; does not say anything about the health check's result, which I did not run."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 15): "Covers that both anchor texts exist in the watch (the second anchor also in main's copy), that the result reads on into "3/14, 5/15, …", and that a reader gets the right N with or without a `build go` row; does not establish future slug forms." · r3 (its claim 14): "Covers that the replaced span exists, that the result reads whole, and that N comes out right with and without the new row; does not establish that the cycle applies it when this merges (until then the old wording would subtract twice)."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 16): "Covers `\t`, on both scripts, and the same false success from `migrate`; does not establish other backslash sequences." · r3 (its claim 15): "Covers the `a\tb` heading on both scripts, and by reading that `migrate` calls the same two readers; does not establish what `migrate` prints for such an entry."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 17): "Covers all three shapes with `index`, `check` and `open`; does not establish what an older project's files hold." · r3 (its claim 16): "Covers those three shapes; does not predict which older projects would turn red."
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three shapes; does not establish what widening `check` would do to other projects.
**Legibility-target:** for-orchestrator-synthesis

R1 shows 0 malformed lines for each. `check` reads `grep -a '^### Q-' "$file"`, which this branch does not change.

**Evidence:** `scripts/questions.sh:417-561`, F/p1.txt

---

## Claim 21a: Item 4, "it gave Q-042 before `migrate` and Q-004 after it, on the old script and the new one"

**Location:** research doc `:119`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 14a): "Covers the sequence on both scripts, that this repository has no such file, and that `check` refuses agent entries opened from 2026-10-30; does not establish the stated condition for it (Claim 14b)." · r3 (its claim 17): "Covers the described sequence on both scripts, and that this repo has no such file; "reading the file is one line" is an estimate I did not test."
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Q-003 (owner) with Q-041 (agent), the refusal of agent entries opened from 2026-10-30, and the file's absence here; does not establish deferred or trigger entries, which go to watching.md and stay counted.
**Legibility-target:** for-orchestrator-synthesis

R2 gave Q-042, then Q-004, on both scripts, with `### Q-041 · b` in `roadmap-from-questions.md`. That file does not exist in this repo.

**Evidence:** `scripts/questions.sh:752-826`, F/p2.txt

---

## Claim 21b: "It needs an old project that is migrated with its newest entry an agent entry; `check` has refused new ones since 2026-10-30"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:119`
**Type:** Behavioral
**Verdict:** Incorrect
**Replicate verdicts:** r1=Verified (compound) · r2=Incorrect · r3=Verified (compound)
**Replicate annotations:** r1 (its claim 21): "Covers Q-003 (owner) with Q-041 (agent), the refusal of agent entries opened from 2026-10-30, and the file's absence here; does not establish deferred or trigger entries, which go to watching.md and stay counted." · r3 (its claim 17): "Covers the described sequence on both scripts, and that this repo has no such file; "reading the file is one line" is an estimate I did not test."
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

## Claim 22: The usage text prints for an unknown command, with the new `next-id` and `counts` wording

**Location:** `scripts/questions.sh:28-58`, `:1101-1104`
**Type:** Behavioral
**Verdict:** Verified
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 19): "Covers all heading levels, up to three leading spaces, a tab or several blanks, column-0 fences, and each refusal; does not cover a quoted (`> ###`) heading or one indented four or more spaces, which are not counted." · r3 (its claim 18): "Covers `#` headings up to three spaces in, malformed and fenced ones, unreadable files and the 18-digit bound; does not cover quoted, listed or underlined headings, `### **Q-041**`, or a watching file in a directory that cannot be searched (it reads as absent), and the bound counts digits as written, so a zero-padded 19-digit Q-0…041 is refused too."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 19): "Covers all heading levels, up to three leading spaces, a tab or several blanks, column-0 fences, and each refusal; does not cover a quoted (`> ###`) heading or one indented four or more spaces, which are not counted." · r2 (its claim 23): "Covers zero-padded IDs, no entries, empty files, no watching.md, CRLF, a NUL byte, invalid UTF-8, a watching file that is a link to a file, a directory, a FIFO or a dangling link; does not cover headings in `roadmap-from-questions.md` (Claim 14a)." · r3 (its claim 18): "Covers `#` headings up to three spaces in, malformed and fenced ones, unreadable files and the 18-digit bound; does not cover quoted, listed or underlined headings, `### **Q-041**`, or a watching file in a directory that cannot be searched (it reads as absent), and the bound counts digits as written, so a zero-padded 19-digit Q-0…041 is refused too." · r3 (its claim 21): "Covers `#` headings that start with an ID, in files the script can see; does not cover the exceptions in claim 18's scope or the file `migrate` fills (claim 17)."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 19): "Covers all heading levels, up to three leading spaces, a tab or several blanks, column-0 fences, and each refusal; does not cover a quoted (`> ###`) heading or one indented four or more spaces, which are not counted." · r3 (its claim 18): "Covers `#` headings up to three spaces in, malformed and fenced ones, unreadable files and the 18-digit bound; does not cover quoted, listed or underlined headings, `### **Q-041**`, or a watching file in a directory that cannot be searched (it reads as absent), and the bound counts digits as written, so a zero-padded 19-digit Q-0…041 is refused too."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 20): "Covers `ask_class`, `cmd_counts` and step 8 of the skill; does not establish that every slug starting `approve-` is a brief's go, since the match is by prefix only." · r3 (its claim 19): "Covers the class rule against `ask_class`, `cmd_counts` and step 8; does not establish that every future `approve-` judgment entry is a build go, since the code tests only the prefix."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 21): "Covers a command hidden in a subscript; does not cover a bare `$(…)` in the value, which bash rejects as a syntax error without running it." · r3 (its claim 20): "Covers all four comments under GNU grep 3.8 and bash 5.2.15 with `set -euo pipefail`; does not establish another grep's exit codes."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 22): "Covers GNU grep 3.8, each of the three files unreadable while another matches, an unreadable file with no match anywhere, and no heading at all, under `set -euo pipefail`; does not establish other grep builds." · r3 (its claim 20): "Covers all four comments under GNU grep 3.8 and bash 5.2.15 with `set -euo pipefail`; does not establish another grep's exit codes."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 22): "Covers GNU grep 3.8, each of the three files unreadable while another matches, an unreadable file with no match anywhere, and no heading at all, under `set -euo pipefail`; does not establish other grep builds." · r3 (its claim 20): "Covers all four comments under GNU grep 3.8 and bash 5.2.15 with `set -euo pipefail`; does not establish another grep's exit codes."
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
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3 (its claim 22): "Covers which rows print a count and which print `n/a`; does not judge the answer reader."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 24): "Covers each comment and each heading or file tried separately on the old script, not only the first that fails; does not claim the exact text of the brief's example, which used Q-001 where the test uses Q-041." · r3 (its claim 23): "Covers that each fails on the old script for the reason it gives (the fourth passes there, as the doc says), and each later sub-case; "cannot be read" is tested on the archive only, not the live or watching file."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 24): "Covers each comment and each heading or file tried separately on the old script, not only the first that fails; does not claim the exact text of the brief's example, which used Q-001 where the test uses Q-041." · r3 (its claim 23): "Covers that each fails on the old script for the reason it gives (the fourth passes there, as the doc says), and each later sub-case; "cannot be read" is tested on the archive only, not the live or watching file."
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
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 25): "Covers the waits, option counts, the 8 and 8 totals, and the move to `real choice` under plain slugs; does not establish the totals for entries with a malformed route, which stop the count." · r3 (its claim 24): "Covers the stated waits, answers, totals and the plain-slug rerun; does not test an entry answered before its Opened date in the new row."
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
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2 (its claim 26): "Covers the described code changes, "123 code lines" at 7c65e7f9, "138 code lines" later, and "only comments and the research doc change" at 9c4c62fe; does not cover their counts of review findings (Claim 27)." · r3 (its claim 25a): "Covers the behaviour described, the sizes, and the finding counts against the branch's rubric; does not establish what the drift checks asked, which only the loop's own records show. 9c4c62fe's "names every place its text claims to" is subject to 8b."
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
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 26): "Covers the described code changes, "123 code lines" at 7c65e7f9, "138 code lines" later, and "only comments and the research doc change" at 9c4c62fe; does not cover their counts of review findings (Claim 27)." · r3 (its claim 25b): "Covers the count of comments only; does not affect any described behaviour."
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

## Claim 35: The commit messages' review tallies ("no red, nine ambers", "six ambers fixed", "rubric rows A1-A9 and C1-C4", "five sentences and one stale size")

**Location:** commits e13c114d, d19fe28c, 9c4c62fe, 95cd814a
**Type:** Reference
**Verdict:** Unverifiable
**Replicate verdicts:** r1=Verified · r2=Unverifiable · r3=Verified (compound)
**Replicate annotations:** r1 (its claim 35): "Covers the counts and which files each commit touches; does not establish what the drift checks said, which left no separate record I read." · r3 (its claim 25a): "Covers the behaviour described, the sizes, and the finding counts against the branch's rubric; does not establish what the drift checks asked, which only the loop's own records show. 9c4c62fe's "names every place its text claims to" is subject to 8b."
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing beyond the fact that those commits do change the rubric and override-log files; does not establish any tally.
**Legibility-target:** for-orchestrator-synthesis

The tallies come from this branch's review files, which the brief told me not to read. Comparing them with the rubric would settle it.

**Evidence:** `git show --stat d19fe28c`, `git show --stat 95cd814a`

---

## Submitted Claims

From the security critic, checked by one agent after the critics ran; its report is `code-fact-check-submitted-claims-2026-12-29-questions-script-two-fixes.md`. They are not in the totals above.

## Claim 36: "`next-id` runs no command and raises no arithmetic error on a malformed heading, where the old script ran the hidden command in `### Q-041 + LIVE[$(touch HIT)] · a`."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:655-672`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers heading text reaching `cmd_next_id` through GNU grep 3.8 (17 heading shapes, plus the matrix's ID payloads) and ugrep 7.8.4 (4 headings); does not establish behavior under BSD or busybox grep, or under a `grep` that ignores `-o` and passes whole lines on, nor that every malformed heading yields an ID (one over 18 digits is refused).

Only the matched prefix leaves grep, and sed then cuts it to its digits:

```bash
# scripts/questions.sh:661-663
ids="$(grep -ahoE '^ {0,3}#+[[:blank:]]+Q-[0-9]+' -- "${files[@]}")" || (( $? == 1 )) \
    || die "cannot read one of ${files[*]}; no ID given"
max="$(sed 's/.*Q-//' <<<"$ids" | sort -n | tail -1)"
```
(excerpt ends :663; enclosing `cmd_next_id()` continues to :672, read)

The value's first uses are a length test, `(( ${#max} <= 18 ))` (:665), and `$(( 10#${max:-0} + 1 ))` (:669). Both therefore receive digits or nothing.

- **Run A, old script:** the claim's exact heading created `HIT`, then gave a syntax error, exit 1.
- **Run A, new script:** the same heading gave `Q-042`, exit 0, with no `HIT`. None of the 17 headings ran a command or raised an arithmetic error.
- **Run A, refusals:** 2 of the 17 were refused with the script's own message. They are `Q-9999999999999999999` and a 25-digit zero-padded `41`.
- **Run B:** all 294 `next-id` runs gave `Q-042`, with 0 hits and 0 arithmetic errors. Run B-old gave 24 hits and 60 arithmetic errors, all from `next-id`, so the detector works.
- **Run C (the critic's "another grep"):** ugrep gave the same answers and no hit.

**Evidence:** `scripts/questions.sh:655-672`, `SUB/unit.log`, `SUB/matrix-new.log`, `SUB/matrix-old.log`, `SUB/ug.log`

---

## Claim 37: "`check`, `index`, `next-id`, `open`, `counts`, `archive` and `migrate` run no payload placed in an entry's ID, slug, route, date, status or body."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:408-1090`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers four payload forms (`LIVE[$(touch HIT)]`, `$(touch HIT)`, backquotes, quoted `;touch HIT;`) singly in each field and in pairs across two fields, in the live, archive and watching files; does not establish that the commands handle such entries correctly, that every later line was reached at run time (many `counts` and some `migrate` runs stop early), or anything about hostile file paths, git configuration or three or more payloads at once.

- **Run B:** 2,058 runs over the seven commands, 0 hits and 0 arithmetic errors. Of these, 1,176 had one payload. The other 882 had payloads in two fields, which closes the critic's "not verified" gap for the 21 field pairs, with two payload pairings each. A payload in the section heading was included too.
- **Control:** run B-old found 24 hits with the same harness, all in `next-id`.

The run-time reach is limited in two places, so the verdict there rests on reading:

- **`counts`:** 188 of its 294 runs stopped at the validation, and 106 printed the table. The validation comes before any use of the ID as a subscript or in arithmetic:
  ```bash
  # scripts/questions.sh:1027-1028
  if [[ ! "$id" =~ ^Q-[0-9]+$ || ! "$route" =~ ^($VALID_ROUTES)$ || ! "$status" =~ ^(OPEN|ANSWERED)$ \
        || ! "$opened" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || ! date -u -d "$opened" >/dev/null 2>&1; then
  ```
  (excerpt ends :1028; enclosing `cmd_counts()` continues to :1090, read)
- **`migrate`:** 40 of its 294 runs exited 1, all with a payload in the route. The other 254 finished.

On reading, the remaining uses are inert:

- Raw IDs index associative arrays only: `local -A sect=() tableless=()` (:411) and `local -A cut=()` (:759).
- Entry text reaches `printf` as an argument to a fixed format, for example `printf '%s  %-16s  %s\n' "$id" "$route" "$slug"` (:844).
- The script has no `eval`, `sh -c` or awk `system(` (paraphrased — no quote available because the claim covers absence of code: a grep for these found nothing).

**Evidence:** `scripts/questions.sh:408-561`, `scripts/questions.sh:564-672`, `scripts/questions.sh:757-846`, `scripts/questions.sh:982-1090`, `SUB/matrix-new.log`, `SUB/matrix-old.log`, `SUB/matrix-new2.log`

---

## Claim 38: "`next-id` leaves stdout empty and exits non-zero when one of its files is unreadable or a tool in its pipeline (grep, sed, sort, tail) fails."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:655-672`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers permission-denied files, I/O errors at the first and at a later read, and each of the four tools failing with a status that means failure for it; does not establish the outcome when a broken or wrapped grep fails with status 1 (that is read as "no heading" and prints `Q-001`), when a tool returns wrong output with status 0, or that a message is printed when sed, sort or tail fails (none was).

- **grep:** any status but 0 and 1 reaches `die`, by `|| (( $? == 1 )) || die "cannot read one of …"` (:661-662).
- **sed, sort, tail:** `set -euo pipefail` (:85) ends the script at the assignment on :663, before the only write to stdout, `printf 'Q-%03d\n'` (:669). `max` is declared on its own line (:656), so `local` does not mask the status.

Run A, all with empty stdout:

| Fault | Exit |
|---|---|
| grep: exit 2, partial output then exit 2, exit 127, killed | 1 each |
| sed, sort, tail: the same four faults | 2, 2, 127, 137 |
| sed, sort, tail: exit 1 | 1 |
| live, archive or watching file at mode 000 | 1 each |
| I/O error at the first read (`/proc/self/mem` as the watching file) | 1 |
| I/O error at the second read of a 200 KB archive (preload shim) | 1 |

The last row closes the critic's "read error partway" gap. Without the shim, the same file gave `Q-100`.

**Limit, observed in run A:** a stub `grep` that exits 1 made `next-id` print `Q-001` with exit 0, although Q-003 was in use. Status 1 is grep's own "no match" status. Real read errors gave status 2 here, so I do not count this against the claim.

**Evidence:** `scripts/questions.sh:85`, `scripts/questions.sh:655-672`, `SUB/unit.log`, `SUB/ug.log`

---

## Claim 39: "A judgment entry with slug `approve-$(touch HIT)` is counted once, in the `build go` row, and runs nothing."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:959-967`, `scripts/questions.sh:1025-1083`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a well-formed `you: judgment` entry with that slug inside the window, open in the live file or answered and committed in the archive; "once" means one row, and an answered entry adds 1 to both that row's Opened and Answered cells; does not establish counting for an entry outside the window, or for one answered but not archived or committed (listed as undated).

The slug is only the subject of a pattern match:

```bash
# scripts/questions.sh:965
elif [[ "$2" == approve-* || "$2" == reapprove-* ]]; then printf 'build go'
```
(excerpt ends :965; enclosing `ask_class()` continues to :967, read)

The fixed name it returns indexes the counters, as in `opn[$class]=$(( ${opn[$class]:-0} + 1 ))` (:1036). The slug itself never enters arithmetic.

Run A, with the probed entry the only one in the files:

| Case | Result |
|---|---|
| live, OPEN | `build go \| 1 \| 0 \| 0`; all other rows zero |
| archive, ANSWERED | `build go \| 1 \| 1 \| 1 \| 2 \| 2`; all other rows zero |
| `reapprove-2-LIVE[$(touch HIT)]`, archive | same as above |
| tab after the prefix (`approve-a<TAB>$(touch HIT)`) | same as above |
| tab before the prefix (`<TAB>approve-…`) | exit 1, "no slug in its heading; nothing counted" |

No case created `HIT`. The last two rows cover the critic's "slug holding a tab" gap: the entry is either counted once or the whole count is refused.

**Evidence:** `scripts/questions.sh:959-967`, `scripts/questions.sh:1025-1083`, `SUB/unit.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 21b** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:119`): the reuse of an ID after `migrate` does not need an old project; an agent entry misfiled today gets there, because `check` says to run `migrate`.

### Mostly Accurate
- **Claim 3b** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:20`): the number wrapped to 0, not the sum.
- **Claim 12b** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:68-70`): the table leaves out `printf` in `ask_class` and `cmd_next_id` and the fixed `python3 -c` text in `cmd_check`, and some awk text is the lib's. All safe.
- **Claim 34** (commit e13c114d): it corrected three comments, not two.

### Unverifiable
- **Claim 17b** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:108`): needs the marker commit.
- **Claim 35** (commits' tallies): r2 did not read the rubric; r1 and r3 did, and found them right.

## Escalations

- `docs/working/research-2026-12-29-questions-script-two-fixes.md:119`: reword before the dev cycle ranks the item (r2). Addressee: orchestrator.
- `docs/working/research-2026-12-29-questions-script-two-fixes.md:112-116`: the Q-498 edit has to land with the merge (r3). Addressee: orchestrator.
- `scripts/questions.sh:661`: `###Q-041 · slug`, with no blank, is counted by neither `next-id` nor `check`; not a Markdown heading, but a plausible slip (r1). Addressee: security-reviewer.
- `scripts/questions.sh:658`: a `QUESTIONS_WATCHING` file in a directory that cannot be searched reads as absent (r1, r3). Addressee: security-reviewer.

## Verdict stability

39 clusters; all reporting replicates agreed on 35; 4 disagreed; agreement 89%.

- Claim 3b: r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
- Claim 21b: r1=Verified (compound) · r2=Incorrect · r3=Verified (compound)
- Claim 34: r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate
- Claim 35: r1=Verified · r2=Unverifiable · r3=Verified (compound)
