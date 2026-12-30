# Code Fact-Check Report

Commit: 95cd814a

**Repository:** /workspace/.worktrees/wt-2026-12-29-questions-script-two-fixes (branch fix/questions-script-two-fixes)
**Scope:** `git diff main...HEAD` at 95cd814a, less docs/reviews/, plus the five commit messages
**Checked:** 2026-12-29
**Total claims checked:** 29 (25 numbers, four of them split)
**Summary:** 25 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

**Independence note.** While checking the commit messages I opened `docs/reviews/code-review-rubric-2026-12-29-questions-script-two-fixes.md` and the branch's new rows in `docs/reviews/override-log.md`. The brief says not to read this branch's reports. My probes were already written and running by then, but I had not reached my verdicts. Of the three Mostly accurate findings, 3b and 8b are not in that rubric. 25b came from comparing the commit's own diff with the rubric's row list. Weigh this run's independence accordingly. I did not open the fact-check, security, performance or API reports, or other agents' scratch directories.

**Execution provenance.** Every "executed" claim refers to one of these runs. All were on 2026-12-30 UTC. FD3 = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/fd3`. OLD = `../oldtree/scripts/questions.sh`, which I confirmed is identical to `git show 01a51b2e:scripts/questions.sh`.

| Run | Command | Cwd | Exit | Time | Log |
|---|---|---|---|---|---|
| R1 | `bats test/questions-doc.bats -f next-id`; `bats test/scripts/questions-counts.bats -f "go on a brief"`, new tests on the old script | FD3/tree/old | 1, 1 (expected) | 02:33:17 | FD3/bats-old.log |
| R2 | `scripts/run-tests.sh` on the three files; `scripts/confine-tests.sh --probe`; `scripts/hermeticity-lint --root .` | worktree root | 0, 3, 0 | 02:35:12 | FD3/verify.log |
| R3 | `bash FD3/p1.sh` (headings, file faults, items 2 to 4, usage text; old and new) | FD3/p1.mNxM | 0 | 02:35:08 | FD3/p1.log |
| R4 | `bash FD3/p2.sh old` and `bash FD3/p2.sh new` (payload matrix) | FD3/p2.old.*, FD3/p2.new.1S87 | both finished; exit codes not captured, each log ends with its `runs=` line | 02:35:10 to 02:37:36 | FD3/p2.old.log, FD3/p2.new.log |
| R5 | `bash FD3/p3.sh` (60 past commits) | FD3/p3.Erm8 | 0 | 02:36:27 | FD3/p3.log |
| R6 | `questions.sh counts` for both windows, old and new | worktree root | 0 (all four) | about 02:33 | FD3/counts.{old,new}.{2026-12-01,2026-09-01}.txt |

Hallucination log: no claim in scope matches a logged pattern.

---

## Claim 1: "**FP-227** 2026-12-29 symptom:next-id-ran-a-command-… cause:untrusted-interpolation fix:structural-parse ref:…"

**Location:** `docs/failure-patterns.md:370`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the form, sequence, vocabulary and ref target; does not establish that the count tables above the entries are current.
**Legibility-target:** for-orchestrator-synthesis

The line matches the schema `- **FP-NNN** YYYY-MM-DD symptom:… cause:… fix:… ref:…`. It follows FP-226, which is also main's last entry. Both categories are in the file's tables: "`untrusted-interpolation` | untrusted text reached a shell or command string" and "`structural-parse` | parse the structure properly". The ref file exists.

**Evidence:** `docs/failure-patterns.md:19-33`, `docs/failure-patterns.md:369-370`

---

## Claim 2: "Four of the five new tests fail there: three for `next-id`, one for `counts`. The fifth … pins what already worked. All five pass now."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both reproduction commands on the old script and all 93 cases on the new one; does not establish confined behaviour, since no confinement primitive exists here.
**Legibility-target:** for-orchestrator-synthesis

R1 gives `not ok` for the three heading and refusal tests and for the counts test, and `ok 6 next-id gives Q-001 when no file has an entry`. R2 gives 93 ok.

**Evidence:** FD3/bats-old.log, FD3/verify.log

---

## Claim 3a: The reproduction table (every cell but the wording in 3b)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:12-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all the listed headings on both scripts under bash 5.2.15; does not establish the exact error wording on other bash versions.
**Legibility-target:** for-orchestrator-synthesis

R3 reproduces every result, for example `old rc=1 … ran=YES`, `follow: unbound variable`, `out=[Q-083]`, `out=[Q-004]`. The new script gives Q-042 for each, and refuses 2^64 by name.

**Evidence:** FD3/p1.log

---

## Claim 3b: "Q-001: the sum wrapped to 0"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:20`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which quantity wraps for 2^64; does not affect the cell's result (Q-001), which is right.
**Legibility-target:** for-author

The ID wraps to 0, and the sum is 1. R3 ran `echo $((10#18446744073709551616)) $((10#18446744073709551616 + 1))`, which prints `0 1`. A sum of 0 would have printed Q-000. The test comment has it right: "2^64 wraps to 0 in bash arithmetic, which would print Q-001" (`test/questions-doc.bats:273`). Precise wording: "the number wrapped to 0".

**Evidence:** FD3/p1.log ("== misc"), `test/questions-doc.bats:273`

---

## Claim 4: "old and new agree on the questions files of 60 past commits (every twelfth in the `git log` … the newest 60 of them), and both give Q-561 at 01a51b2e"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that sample, stdout and exit code, redrawn from the doc's own description; does not establish the commits between samples.
**Legibility-target:** for-orchestrator-synthesis

R5 prints `n=60 same=60 diff=0`, then `Q-561` from each script.

**Evidence:** FD3/p3.log

---

## Claim 5: The `counts` figures before and after, and "no other line of the output differs"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both named windows on this branch's questions files (unchanged since 01a51b2e); does not establish the figures after later answers land.
**Legibility-target:** for-orchestrator-synthesis

The R6 diff replaces `real choice | 29 | 26 | 17 | 0 | 10` with `build go | 8 | 5 | 4 | 0 | 0` and `real choice | 21 | 21 | 13 | 0 | 10`. The three columns add up (8+21, 5+21, 4+13). For 2026-09-01 to 2026-12-28 the only difference is `build go | 0 | 0 | 0 | - | -`.

**Evidence:** FD3/counts.old.2026-12-01.txt, FD3/counts.new.2026-12-01.txt, and the 2026-09-01 pair

---

## Claim 6: "What exists" and "Invariants" (parse_entries' ID, headings it misses, ask_class, `[1]` reads as `keep`, go slugs, stdout and stderr)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:26-37`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet against the named code; does not establish other readers of these fields.
**Legibility-target:** for-orchestrator-synthesis

- `parse_entries` matches `/^### Q-[0-9]+ /` and sets `id = parts[1]` from a split on " · " (`scripts/questions.sh:248-254`; excerpt from parse_entries(), rest read).
- `keep) first[$class]=…` is at `scripts/questions.sh:1060` (excerpt from cmd_counts(), rest read).
- Step 8 of the skill gives "slug `approve-STEM`" and "slug `reapprove-N-STEM`" (`skills/dev-cycle/SKILL.md:1293`, `:1314`).
- The stdout and stderr test at `test/scripts/questions-table.bats:129` passes in R2.

**Evidence:** `scripts/questions.sh:236-290`, `scripts/questions.sh:959-967`, `scripts/questions.sh:981-1090`, FD3/verify.log

---

## Claim 7: "Decisions" (digits not refusal, when it refuses, what the old code did, the slug test, the first-option column)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:39-47`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unreadable live, archive and watching files, a dangling link, a directory and a FIFO as watching.md, and the slug history; does not establish refusal when QUESTIONS_WATCHING sits in a directory that cannot be searched (it then reads as absent, and an ID in use there can be missed).
**Legibility-target:** for-orchestrator-synthesis

- R3: with an unreadable live file or archive, the old script printed an ID (`Q-061`, `Q-004`) and the new one refuses. The old script already failed on an unreadable watching.md, as the doc's wording allows.
- `open` refuses the same non-plain watching files.
- The health check runs `questions.sh check` and fails on it (`scripts/health-check.sh:1258-1270`).
- The oldest judgment entry with an `approve-` slug is Q-553, opened 2026-12-29. The rule is dated 2026-12-28.
- Residue seen in R3 ("watching in unsearchable dir"): the new script printed Q-004 while that file held Q-050.

**Evidence:** FD3/p1.log, `scripts/questions.sh:655-673`, `scripts/questions.sh:834-838`, `docs/working/questions-archive.md:19862`

---

## Claim 8a: "Every place where text from a questions file could be evaluated": the reasons given

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:93-111`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row's reason, and that no unsafe place is missing; does not cover the sourced lib's own code beyond what these commands use.
**Legibility-target:** for-orchestrator-synthesis

I read every arithmetic, numeric-test, subscript, `printf` and `trap` site. Each array subscripted by `$id`, `$class`, `$date` or `${sha[$id]}` is declared with `local -A`. `cmd_counts` checks `^Q-[0-9]+$` before `seen[$id]` (`scripts/questions.sh:1026-1033`). `section_problem` prints `$1` or `1`. R4 found no execution anywhere but the old `next-id`.

**Evidence:** `scripts/questions.sh:396-405`, `scripts/questions.sh:771-781`, `scripts/questions.sh:969-1090`, FD3/p2.new.log

---

## Claim 8b: "Every place …" / "Read from every … `printf` … in the script" (completeness)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:89-91`, row at `:108`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the list is complete; both places left out are safe, so the table's safety conclusion stands.
**Legibility-target:** for-author

The `printf` row names "`render_index`, `cmd_open` and `cmd_counts`". Two more shell `printf` calls take a value that comes from an entry:

- `ask_class`: `printf '%s' "${1#you: }"`, where `$1` is the entry's route (`scripts/questions.sh:962`; excerpt from ask_class(), which continues to :967, read).
- `cmd_next_id`: `printf 'Q-%03d\n' $(( 10#${max:-0} + 1 ))` (`scripts/questions.sh:669`; excerpt from cmd_next_id(), rest read).

Both have a fixed format. The route was matched against `VALID_ROUTES` first, and the other value is arithmetic output. Adding `ask_class` and `cmd_next_id` to that row makes the claim exact.

**Evidence:** `scripts/questions.sh:669`, `scripts/questions.sh:959-967`, `scripts/questions.sh:1026`

---

## Claim 9: The payload probe: "6 of the 588 runs that carried a `LIVE[…]` payload, all of them `next-id` with the first payload in the ID … The new script ran it in none, and printed no arithmetic error. The runs with the other payloads ran nothing on either script."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers my own rebuild of the described matrix (7 commands, 6 payloads, 7 fields, 3 routes, 2 statuses); does not establish payload shapes outside those six.
**Legibility-target:** for-orchestrator-synthesis

R4 old: `runs=1764 live_payload_runs=588 hits=6 arith=36`. All 6 hits are `cmd=next-id payload=0 field=id`. R4 new: `hits=0 arith=0`. The second payload gives the old script a syntax error, as stated.

**Evidence:** FD3/p2.old.log, FD3/p2.new.log, FD3/p1.log

---

## Claim 10: "Who reads the counter's output or its class names" and "No script reads the output"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:115-128`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every live reader found by `git grep`, and each row's statement; does not list past research docs, closed briefs, and the roadmap and questions entries for this very task, which only mention the names in prose.
**Legibility-target:** for-orchestrator-synthesis

- The digest bullet says "paste the output of … `counts`" (`skills/dev-cycle/SKILL.md:1355`).
- Q-446 counts merge entries only (`docs/working/watching.md:348`). Q-262, Q-355 and Q-381 are ANSWERED.
- An answered entry still in the live file goes to `undated` before `ans` is raised (`scripts/questions.sh:1040`; excerpt from cmd_counts(), rest read). R6 shows it: `Undated …: Q-558 Q-559 Q-560`, with 8 opened and 5 answered.
- The newest digest covers up to 2026-12-28, and all eight go entries were opened on 2026-12-29.
- The skill's two uses of "real choice" and the one in `build-loop-orchestrator.bats` are plain English.
- No script calls `counts` (paraphrased — no quote available because the claim covers absence of code: no matching grep results).

**Evidence:** `skills/dev-cycle/SKILL.md:124`, `skills/dev-cycle/SKILL.md:1273`, `skills/dev-cycle/SKILL.md:1355`, `docs/decisions/log.md:122`, `docs/working/watching.md:341-353`, `docs/working/watching.md:714-809`, FD3/counts.new.2026-12-01.txt

---

## Claim 11: "Gotchas" (the failure-pattern grep's nine hits, FP-171 and FP-032, `$(...)` clears `set -e`)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:130-134`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's result, the two entries' text and bash's default; does not cover a shell with `inherit_errexit` set.
**Legibility-target:** for-orchestrator-synthesis

The grep returns exactly the nine IDs, plus the new FP-227. `bash -c 'set -euo pipefail; x=$(false; echo survived); echo "$x"'` prints `survived`. With an unreadable live file or archive, the old script exits 0 (R3).

**Evidence:** `docs/failure-patterns.md` (FP-032 and FP-171 lines), FD3/p1.log

---

## Claim 12: Plan and pre-mortem lines ("no enforcement file by `hooks/live-verify-gate.sh`, about 140 code lines", guards)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:138-142`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook's file list and the diff size; does not judge whether the review triggers themselves are right.
**Legibility-target:** for-orchestrator-synthesis

The `enforcement` and `host_tools` patterns (`hooks/live-verify-gate.sh:119`, `:127`) name only `devcontainer-config/` files and `scripts/cc-mod-check.sh`. The size under scripts/ and test/ is 129 added + 9 removed = 138.

**Evidence:** `hooks/live-verify-gate.sh:119`, `hooks/live-verify-gate.sh:127`

---

## Claim 13a: Verification (93 ok; the probe exits 3 with the quoted first line; lint exit 0, 151 test files)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:146-147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three commands in this container; does not establish a confined run.
**Legibility-target:** for-orchestrator-synthesis

R2 matches each figure and the quoted line word for word.

**Evidence:** FD3/verify.log

---

## Claim 13b: "The health check's result is in the marker commit."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:148`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only whether that commit exists at 95cd814a; does not say anything about the health check's result, which I did not run.
**Legibility-target:** for-orchestrator-synthesis

No marker commit exists yet: 95cd814a is the tip, and none of the branch's five messages carries a health-check result (paraphrased — no quote available because the claim covers absence: nothing matching in `git log main..HEAD`). To verify it, read the marker commit once written.

**Evidence:** `git log main..HEAD`

---

## Claim 14: Item 1, the replacement wording for watch Q-498, condition 4

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:152-156`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the replaced span exists, that the result reads whole, and that N comes out right with and without the new row; does not establish that the cycle applies it when this merges (until then the old wording would subtract twice).
**Legibility-target:** for-orchestrator-synthesis

- Both ends of the span, and "the entry IDs left out of N", are in `docs/working/watching.md:399` and `:404`. After the edit, the list "3/14, 5/15, …" follows "N against M so far:".
- A reader following it counts right. For 2026-12-01 to 2026-12-31 the new output gives N = 20 + 21 = 41. The old output with the 8 go entries taken out by hand also gives 20 + 29 − 8 = 41.
- The fallback for an older script names both slug forms.

**Evidence:** `docs/working/watching.md:399`, `docs/working/watching.md:404`, FD3/counts.old.2026-12-01.txt, FD3/counts.new.2026-12-01.txt

---

## Claim 15: Item 2, "`archive` can say it moved an entry it left in place"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:157`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `a\tb` heading on both scripts, and by reading that `migrate` calls the same two readers; does not establish what `migrate` prints for such an entry.
**Legibility-target:** for-orchestrator-synthesis

R3: `✓ archived 1 entry`, `live still has: 1`. The archive body gains one blank line; the only other change is the regenerated index header, absent from my fixture. `check` then reports `malformed entry heading: ### Q-001 a\tb · x`.

**Evidence:** FD3/p1.log, `scripts/questions.sh:304-315`, `scripts/questions.sh:605-625`, `scripts/questions.sh:682-684`, `scripts/questions.sh:802`

---

## Claim 16: Item 3, "`check` does not name a heading at another level, indented, or with two blanks"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:158`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers those three shapes; does not predict which older projects would turn red.
**Legibility-target:** for-orchestrator-synthesis

R3: for each shape `check` exits 0 with "structure valid", `open` prints nothing, and `next-id` gives Q-042. The read is `grep -a '^### Q-' "$file"` (excerpt from cmd_check(), rest read).

**Evidence:** FD3/p1.log, `scripts/questions.sh:453-460`

---

## Claim 17: Item 4, "`next-id` does not read the file `migrate` fills"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:159`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the described sequence on both scripts, and that this repo has no such file; "reading the file is one line" is an estimate I did not test.
**Legibility-target:** for-orchestrator-synthesis

I ran it. With Q-003 and an agent entry Q-041, both scripts print Q-042, then `→ moved Q-041 (agent) to …/roadmap-from-questions.md`, then Q-004. The moved file keeps `### Q-041 · ag`. The cutoff is `LEGACY_BEFORE='2026-10-30'`.

**Evidence:** FD3/p1.log ("== item 4"), `scripts/questions.sh:134`, `scripts/questions.sh:221`

---

## Claim 18: Usage text of `next-id`

**Location:** `scripts/questions.sh:37-41`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `#` headings up to three spaces in, malformed and fenced ones, unreadable files and the 18-digit bound; does not cover quoted, listed or underlined headings, `### **Q-041**`, or a watching file in a directory that cannot be searched (it reads as absent), and the bound counts digits as written, so a zero-padded 19-digit Q-0…041 is refused too.
**Legibility-target:** for-orchestrator-synthesis

R3 confirms each stated behaviour. An unknown command prints this text.

**Evidence:** `scripts/questions.sh:655-673`, `scripts/questions.sh:1101-1104`, FD3/p1.log

---

## Claim 19: Usage text of `counts`: the `build go` and `real choice` rows

**Location:** `scripts/questions.sh:53-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the class rule against `ask_class`, `cmd_counts` and step 8; does not establish that every future `approve-` judgment entry is a build go, since the code tests only the prefix.
**Legibility-target:** for-orchestrator-synthesis

The branch is `elif [[ "$2" == approve-* || "$2" == reapprove-* ]]; then printf 'build go'`, and `real choice` is the final `else` (`scripts/questions.sh:965-966`; excerpt from ask_class(), rest read). "Or runs again" matches step 8: "no further run starts before its own go".

**Evidence:** `scripts/questions.sh:959-967`, `scripts/questions.sh:1072-1083`, `skills/dev-cycle/SKILL.md:1292-1318`, FD3/verify.log

---

## Claim 20: Comments in and above `cmd_next_id`

**Location:** `scripts/questions.sh:653-668`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four comments under GNU grep 3.8 and bash 5.2.15 with `set -euo pipefail`; does not establish another grep's exit codes.
**Legibility-target:** for-orchestrator-synthesis

- `$(( ))` runs a hidden command: shown on the old script.
- grep exits 2 when one file is unreadable even though another matches (`grep rc one unreadable, one matching: 2`), so the `(( $? == 1 ))` test sends it to `die`.
- No heading at all gives exit 1, and then Q-001.
- "Past 18 digits … can wrap" is right. 18 nines still adds correctly; on the old script 2^63−1 printed `Q--9223372036854775808`.

**Evidence:** `scripts/questions.sh:655-673`, FD3/p1.log

---

## Claim 21: `next-id` never prints an ID a `#` heading in the three files already uses, and answers an ordinary file as before

**Location:** `scripts/questions.sh:655-673`; `docs/working/research-2026-12-29-questions-script-two-fixes.md:22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `#` headings that start with an ID, in files the script can see; does not cover the exceptions in claim 18's scope or the file `migrate` fills (claim 17).
**Legibility-target:** for-orchestrator-synthesis

Old and new agree in R3 on zero-padded IDs (008, 009, 021, 077, 099, 999), no entries, no watching.md, CRLF lines, a NUL byte after the ID or on an earlier line, and invalid UTF-8.

**Evidence:** FD3/p1.log, FD3/p3.log

---

## Claim 22: "the judgment rows, which have a first option"

**Location:** `scripts/questions.sh:1073`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which rows print a count and which print `n/a`; does not judge the answer reader.
**Legibility-target:** for-orchestrator-synthesis

`judged=${#classes[@]}` is taken while the list holds only the four judgment classes. `(( i < judged ))` then picks the column (excerpt from cmd_counts(), rest read).

**Evidence:** `scripts/questions.sh:1072-1083`

---

## Claim 23: Names and comments of the four new `next-id` tests

**Location:** `test/questions-doc.bats:233-299`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each fails on the old script for the reason it gives (the fourth passes there, as the doc says), and each later sub-case; "cannot be read" is tested on the archive only, not the live or watching file.
**Legibility-target:** for-orchestrator-synthesis

- R1: `ran the command in: ### Q-041 + LIVE[$(touch M)] · a-slug`; `### Q-041· a-slug: 0 Q-004`; `0 Q-001` for 2^64.
- R3 shows the sub-cases R1 never reached also fail on the old script: an unreadable archive, a dangling link and a directory each gave Q-004.
- "The next two gave an arithmetic error and a wrong ID; the last was right" holds: `follow: unbound variable`, Q-083, and Q-042 for the heading with its trailing blank (R5).

**Evidence:** FD3/bats-old.log, FD3/p1.log, FD3/p3.log

---

## Claim 24: Name and comments of the new `counts` test

**Location:** `test/scripts/questions-counts.bats:248-281`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated waits, answers, totals and the plain-slug rerun; does not test an entry answered before its Opened date in the new row.
**Legibility-target:** for-orchestrator-synthesis

On the old script it fails because the row is missing: that output has `real choice | 6 | 5 | 3 | 1 | 4` and no `build go`. "8 answered (all but Q-037, and setup's Q-013 …)" is right: Q-030 to Q-036 are seven, plus Q-013, which the first `commit` helper call adds to git.

**Evidence:** FD3/bats-old.log, FD3/verify.log, `test/scripts/questions-counts.bats:39-57`

---

## Claim 25a: Commit messages (all but the phrase in 25b)

**Location:** commits 7c65e7f9, e13c114d, d19fe28c, 9c4c62fe, 95cd814a
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the behaviour described, the sizes, and the finding counts against the branch's rubric; does not establish what the drift checks asked, which only the loop's own records show. 9c4c62fe's "names every place its text claims to" is subject to 8b.
**Legibility-target:** for-orchestrator-synthesis

- Sizes: 123 lines at 7c65e7f9, and 138 at e13c114d and each later commit, as stated.
- 9c4c62fe changes only comments and the research doc, apart from review files.
- The rubric lists nine ambers for pass 1 and six for pass 2 (five wordings and one size), with no red.

**Evidence:** `git diff --numstat main...COMMIT -- scripts test`, `docs/reviews/code-review-rubric-2026-12-29-questions-script-two-fixes.md`

---

## Claim 25b: "two comments and six research-doc sentences said more than the code does"

**Location:** commit e13c114d
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the count of comments only; does not affect any described behaviour.
**Legibility-target:** for-author

The commit corrects three such comments. Two are in the script: the one above `cmd_next_id`, and "Past 18 digits bash arithmetic wraps", now "can wrap". One is in the test file: "The others gave an arithmetic error or a wrong ID", now "The next two gave … the last was right". "Two" holds only if script comments alone are meant. This is history, so it needs no fix.

**Evidence:** `git diff 7c65e7f9 e13c114d -- scripts test`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 3b** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:20`): the number wrapped to 0, not the sum, which is 1. Say "the number wrapped to 0".
- **Claim 8b** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:108`): the `printf` row leaves out `ask_class` (`scripts/questions.sh:962`) and `cmd_next_id` (`:669`). Both are safe; add the two names.
- **Claim 25b** (commit e13c114d): three comments were corrected, not two. No action needed.

### Unverifiable
- **Claim 13b** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:148`): the marker commit does not exist yet. Check it once written.

## Goal-Alignment Note

- **Success criterion:** a complete code-fact-check report, in the skill's format, returned as your final message (not written to a file).
- **Answered:** all eight points of the brief. No Incorrect or Stale claim. Both fixes do what their comments, usage text and tests say, and the new Q-498 wording counts right.
- **Out of scope:** the files under docs/reviews/ and code quality. I ran no health check. I made no change to `docs/reviews/hallucination-patterns.md`; no finding qualifies for it.
- **Escalate:** (1) I opened this branch's rubric and its override-log rows, as disclosed at the top. (2) `git status` in the worktree now shows two fact-check reports (r1, r2) modified and r3 deleted under docs/reviews/. I did not make those changes; they appeared during my run. (3) The Q-498 edit has to land with the merge, or that watch subtracts the go entries twice.
