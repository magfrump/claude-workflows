# Code Fact-Check Report

Commit: a9a4feaf

**Repository:** claude-workflows, worktree wt-2026-12-25-owner-entry-table-check, branch feat/owner-entry-table-check
**Scope:** `git diff main...HEAD` (merge base d1f35fb1), docs/reviews/ left out, plus the branch's four commit messages
**Checked:** 2026-12-25
**Total claims checked:** 22
**Summary:** 20 verified, 1 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Executed claims name one of these runs. All ran on 2026-12-25 (times are -08:00) from a temp directory under `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-owner-entry-table-check/`, called `S` below. The raw output stays there, since this review may write only this file.

| Run | Command (cwd) | Exit | Time | Output |
|---|---|---|---|---|
| R1 | `bash measure.sh WT T`: the archive at d1f35fb1 with every status set to OPEN, given to HEAD's `questions.sh check` as the live file; then a separate Python count (cwd `S/fc2.nBqb`) | `check` 1, from section placement only | 18:13:58 | `S/fc2.nBqb/run1.log` |
| R2 | `bats questions-table.bats`: 700b2d57's copy and HEAD's copy on main's script, then HEAD on HEAD; `confine-tests.sh --probe`; `migrations.sh fingerprint` (cwd `S/fc2t.WXgR`) | HEAD on HEAD 0; probe 3; the two old-script runs printed 11 `not ok` each (exit not captured) | 18:14:05 | `S/fc2t.WXgR/run2.log` |
| R3 | `bash probe.sh WT old`: row shapes, messages, routes, fences, raw `entry_sections`, `migrate` old against new (cwd `S/fc2p.Fbp7`) | per case, in the log | 18:15:13 | `S/fc2p.Fbp7/run3.log` |
| R4 | `bats test/questions-doc.bats` at HEAD (cwd `S/fc2d.OL8u`) | not captured; `1..60`, no `not ok` line | 18:15:34 | `S/fc2d.OL8u/run4.log` |
| R5 | `bats` on main's `test/questions-doc.bats` beside HEAD's script (cwd `S/fc2f.Zg2q`) | 1 | 18:15:59 | `S/fc2f.Zg2q/run5.log` |

No claim matches an entry in `docs/reviews/hallucination-patterns.md`. The measured numbers were recomputed because that log holds several false tallies.

---

## Claim 1: "`test/questions-doc.bats` is past 1,000 lines … The file was already past 500 lines … `/pre-mortem`: not triggered (no enforcement file by `hooks/live-verify-gate.sh`'s lists, under 500 lines, advisory output)"

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:13-30`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file and diff sizes, the enforcement list and the ">500 LOC" trigger; does not establish the token-cost estimates, which leave no trace in the repo.
**Legibility-target:** for-orchestrator-synthesis

On main, `wc -l` gives 1064 lines for `test/questions-doc.bats` and 1053 for `scripts/questions.sh`; the new test file has 139 and the script's diff is +44/-9 (paraphrased — no quote available because these are counts). The gate's `enforcement` pattern names no file of this branch: `^devcontainer-config/(…)|^scripts/cc-mod-check\.sh$` (`hooks/live-verify-gate.sh:119`, middle elided). The trigger text is "*irreversible operation, >500 LOC, security/auth boundary, or public API contract*" (`workflows/research-plan-implement.md:233`).

**Evidence:** `hooks/live-verify-gate.sh:119`, `workflows/research-plan-implement.md:233`

---

## Claim 2: "Each is a bats case that also asserts the exit status and that fails on the old script."

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 11 cases of HEAD's test file against main's script and their status assertions; does not establish which assertion fails first in each case.
**Legibility-target:** for-automated-gate

R2: HEAD's 11 tests on main's script print 11 `not ok`; on HEAD's script, 11 `ok`, exit 0. The helpers carry the status check: `warned() { check; [ "$status" -eq 0 ] && …` and `quiet() { check; [ "$status" -eq 0 ] && …` (`test/scripts/questions-table.bats:31-32`, one-line functions, tails elided, read). Cases that do not use them test `$status` directly (paraphrased — no quote available because it spans five tests).

**Evidence:** `S/fc2t.WXgR/run2.log`, `test/scripts/questions-table.bats:31-32`

---

## Claim 3: "The 'Entry grammar' block … and what `init` writes are hashed … Neither changes here. … `board.sh` takes the first `✗` line of a failed `check` and ignores the output of one that passes … `health-check.sh` prints the output either way."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:18-19`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the questions fingerprint and the two scripts that capture `check`'s output; does not establish what the board prints if `check` dies without a `✗` line (it then falls back to the first line).
**Legibility-target:** for-orchestrator-synthesis

R2's fingerprint is `questions 47e9bd8f3916be62`, the value in the registry line `mig questions-owner-routes-040 questions 47e9bd8f3916be62` (`scripts/lib/migrations.sh:155`). The hashed range ends at `on && /^# Usage:/ { e = 1; exit }` (`scripts/lib/migrations.sh:86`), above the edited usage text.

The board uses the output only on failure:

```bash
# scripts/lib/board-collect.sh:86-88 (excerpt ends :88; enclosing read_main() continues to its closing brace — read)
  if ! out="$(qs check 2>&1)"; then
    WHY="UNREADABLE (questions.sh check: $(first_refusal "$out" "$d"))"; return 3
  fi
```

`first_refusal` picks `grep -a -m1 '✗' <<< "$1" || head -n1 <<< "$1"` (`scripts/lib/board-collect.sh:64`). `check_questions_doc` has `echo "$out"` in both branches (`scripts/health-check.sh:1259-1273`).

**Evidence:** `S/fc2t.WXgR/run2.log`, `scripts/lib/migrations.sh:77-94`, `scripts/lib/board-collect.sh:61-92`, `scripts/health-check.sh:1259-1273`

---

## Claim 4: "no script calls it. The callers are agents following `guides/owner-questions.md`, `workflows/divergent-design.md`, `skills/constraints-builder/SKILL.md` and `skills/dev-cycle/SKILL.md`, and none of those texts merges the two streams."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every text match of `next-id` in this repo outside docs/, runs/ and transcripts, plus `d6.sh` and the tests; does not establish how an agent types the command in practice, or callers in other repos.
**Legibility-target:** for-orchestrator-synthesis

`rg next-id` finds those four texts, the tests, the script itself and `harness-feedback` (paraphrased — no quote available because the claim covers absence of other matches). `d6.sh` ends with `… bash "$D6_OPT/scripts/$s" "$@" </dev/null`, its last line, with no output redirect. The tests that read the ID use `run --separate-stderr bash "$QS" next-id` (`test/questions-doc.bats:219`, `:228`, `:389`, `:632`; `test/scripts/build-loop-orchestrator.bats:182`).

**Evidence:** `guides/owner-questions.md:9`, `workflows/divergent-design.md:301`, `skills/constraints-builder/SKILL.md:105`, `skills/constraints-builder/SKILL.md:345`, `skills/dev-cycle/SKILL.md:165`, `scripts/d6.sh`

---

## Claim 5: "405 judgment entries, 13 flagged. Last 100 … (in file order, Q-404 to Q-547): 0 flagged … A pattern of numbers only gives 14 too: it adds Q-170 … All 176 `merge-` entries have a table."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:31-38`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the archive at d1f35fb1, by the shipped code and by an independent count; does not establish the brief's own "14 of 401", whose pattern is not recorded.
**Legibility-target:** for-orchestrator-synthesis

R1 printed `flagged: 13; unchecked: 0`, and the Python count `judgment 405 last100 Q-404 Q-547`, `merge- all 176 judgment 176`, `merge flagged []` and `numbers only 14 {'Q-170'}`. Both methods flag the same 13 IDs, the ones the doc lists.

**Evidence:** `S/fc2.nBqb/run1.log`

---

## Claim 6: "The 13, all right by the guide's format: [Q-001 … Q-021] options in prose, from before the table became the format … Q-121: asks for a fact only the owner has … Q-254, Q-294, Q-295: the only table is inside a build loop's quoted (`> `) text."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:33-36`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that none of the 13 has an unquoted options table and that each group's reason fits; does not establish that the first nine list options as such: several ask a yes/no question and say what changes "if the answer differs".
**Legibility-target:** for-author

The first nine were opened 2026-09-12 or 2026-09-17, the day the format was confirmed, and hold no table (paraphrased — no quote available because it covers nine entries; their text is in run1.log). Q-121 says "only you know where you start sessions". Q-254's option rows all start with `> |`, as in `> | [1] Fix the branch first (recommended) |`; Q-294's and Q-295's do too. The dev-cycle skill now puts "then the options table, then `--marker`'s lines verbatim" in such an entry (`skills/dev-cycle/SKILL.md:1107`).

**Evidence:** `S/fc2.nBqb/run1.log`, `docs/working/questions-archive.md`, `skills/dev-cycle/SKILL.md:1105-1109`

---

## Claim 7: "The shared fixture … had a judgment entry with no table, and one test there asserts that a clean file draws no `⚠`. … `scripts/confine-tests.sh --probe` exits 3 here"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:54-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture's effect, the probe's exit status and first line, and a clean hermeticity lint; does not establish that the author's own runs went through `run-tests.sh`.
**Legibility-target:** for-orchestrator-synthesis

With main's fixture and HEAD's script (R5), test 41 fails; it is the migrate test, whose check step asserts `[[ "$output" != *"⚠"* ]]` (`test/questions-doc.bats:678`). Test 60 also failed in R5, because the temp copy lacked the global instructions directory; it passes at HEAD. With HEAD's fixture, no test of the 60 fails (R4). The probe exited 3 with the quoted first line (R2). `scripts/hermeticity-lint --root .` exits 0 (checked in the worktree; result line in run3.log).

**Evidence:** `S/fc2f.Zg2q/run5.log`, `S/fc2d.OL8u/run4.log`, `S/fc2t.WXgR/run2.log`, `S/fc2p.Fbp7/run3.log`, `test/questions-doc.bats:678`

---

## Claim 8: "In other repos no script runs `check` and shows a session its output (the board runs it on the host, and drops the output of a pass): a session runs it when the global instructions, the guide or the dev-cycle skill tell it to."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:67`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every script in this repo that runs `questions.sh check`, and the three texts named; does not establish that sessions follow them, and the section's suggested `grep 'no options table'` does not match the separate "unchecked" warning.
**Legibility-target:** for-orchestrator-synthesis

Only `scripts/lib/board-collect.sh:86` and `scripts/health-check.sh:1266` run `check` (paraphrased — no quote available because the claim covers absence of other matches). `scripts/board.sh:2` says "Host only, no LLM." The three texts say so: "Run `~/.claude/scripts/questions.sh check` before c…" (`global-instructions/CLAUDE.md:117`, line continues, not quoted further), "`check` before committing them" (`guides/owner-questions.md:54`), "then `questions.sh check`" (`skills/dev-cycle/SKILL.md:590`).

**Evidence:** `scripts/lib/board-collect.sh:86`, `scripts/health-check.sh:1266`, `scripts/board.sh:2`

---

## Claim 9: "Everything below the line was moved from there on 2026-12-25, unchanged except that a phrase about where the text sits is gone, another is reworded, and the code fence has a language tag."

**Location:** `guides/owner-questions.md:3`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the header's list of differences still holds after this branch; does not establish that the list was complete before it.
**Legibility-target:** for-author

This branch adds a sentence below the line that did not come from the global instructions: "It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table." (`guides/owner-questions.md:54`). The header, which the branch does not touch, does not list it. A precise version would name the added sentence, or say the text was unchanged when it was moved. The effect is small: no behavior depends on it.

**Evidence:** `guides/owner-questions.md:3`, `guides/owner-questions.md:54`

---

## Claim 10: "It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table."

**Location:** `guides/owner-questions.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers live OPEN judgment entries, answered and archived ones, the other six routes and a watching-file entry; does not establish detection of every markdown table shape (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

R3's table-less entry drew the warning with exit 0. The routes `agent`, `deferred` and `trigger`, and a table-less watch, drew no table warning. The gate is `"$status" == OPEN && "$route" == "${ROUTES[0]}" && -n "${tableless[$id]-}"` (`scripts/questions.sh:496`), and `tableless` is filled only for the live file: `[[ "$file" != "$LIVE" ]] || tableless[$id]="$kind$text"` (`scripts/questions.sh:425`). No `rc=1` sits in the block (`scripts/questions.sh:496-503`).

**Evidence:** `S/fc2p.Fbp7/run3.log`, `S/fc2t.WXgR/run2.log`, `scripts/questions.sh:402-556`

---

## Claim 11: "warns, and never fails, on an open `you: judgment` entry in questions.md with no options table … print the next free Q-NNN (and, on stderr, the path of the rules for entries)"

**Location:** `scripts/questions.sh:32-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two edited usage entries; does not establish the rest of the usage block, which the branch leaves as it was.
**Legibility-target:** for-orchestrator-synthesis

R3: `next-id`'s stdout is the six bytes `Q-002\n`, and its stderr is one line, `  → the rules for entries: <path>/guides/owner-questions.md`. The code is `printf 'Q-%03d\n' …` followed by `echo "  → the rules for entries: $(guide)" >&2` (`scripts/questions.sh:656-657`, the end of `cmd_next_id`). The `check` half is Claim 10.

**Evidence:** `S/fc2p.Fbp7/run3.log`, `scripts/questions.sh:648-658`

---

## Claim 12: "guides/ sits beside scripts/ in a checkout and in an installed ~/.claude alike, so it is found from this file."

**Location:** `scripts/questions.sh:98-100`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a checkout and an install that links whole directories; does not establish a layout where `questions.sh` alone is linked elsewhere, since `BASH_SOURCE` is not resolved before `dirname`.
**Legibility-target:** for-orchestrator-synthesis

The linker's list holds both: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`). In this container both `guides` and `scripts` are links into `/opt/claude-workflows` (paraphrased — no quote available because the claim is about directory layout). The function is `realpath -m -- "$(dirname -- "${BASH_SOURCE[0]}")/../guides/owner-questions.md"` (`scripts/questions.sh:100`). Test 11 runs the script through such links and checks that the printed file exists; it passes (R2).

**Evidence:** `S/fc2t.WXgR/run2.log`, `devcontainer-config/link-claude-home.sh:50`, `scripts/questions.sh:100`

---

## Claim 13: "An options table is known by one row, at column 0 (so not in a table quoted with "> "), whose first cell starts with what the owner answers: the [1] of the guide's format, bold or not, or a letter, as an older entry has (Q-170)."

**Location:** `scripts/questions.sh:328-331`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern as awk receives it through `-v`; does not establish that every row a renderer shows is matched: a row indented by one space is not, nor is `[1a]` or `[ab]`.
**Legibility-target:** for-orchestrator-synthesis

The value is `'^\\|[ \\t]*[*]*\\[([0-9]+|[A-Za-z])\\]'` (`scripts/questions.sh:331`); `-v` halves the backslashes, and awk then matches a literal `|` and `[`. R3 accepted `| **[1] a**`, `|[1]|`, a tab before `**[12] a**`, `| [B] x` and `| *[1] a*`. It flagged `> | [1] a`, `| [ab] x`, `| [1a] x`, ` | **[1] a**` and `1. [1] a`. Q-170's rows are `| **[A] Keep Docker; …` (archive, in run1.log).

**Evidence:** `S/fc2p.Fbp7/run3.log`, `S/fc2.nBqb/run1.log`, `scripts/questions.sh:331`, `scripts/questions.sh:348`

---

## Claim 14: "An entry with a section and no OPTION_ROW outside a fence also gets "ID<TAB>n<TAB>why": why is empty, or one of those two reasons when the reader stopped before or at the line that ends the entry, so a table may be there unread."

**Location:** `scripts/questions.sh:340-343`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when the `n` line is printed and each value of `why`; does not establish anything for entries the reader cannot place or that sit in a closed fence, which get no `n` line.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/questions.sh:349-352 (excerpt ends :352; enclosing entry_sections() continues to :371 — read)
        function ends() {   # the entry being read ends here
            if (cur != "" && !tabled) print cur "\tn\t" (odd ? "odd " odd " " oddwhy : infence ? "open " fline : "")
            cur = ""
        }
```

`cur` is set only on the placed branch: `if (!f) { ends(); cur = p[1]; tabled = 0; print p[1] "\th\t" head }` (`scripts/questions.sh:359`). After a refused line `fence()` returns 1 for every line (`if (odd) return 1`, in `scripts/lib/dev-cycle-read.sh`'s `FENCE_AWK`), so `ends()` then runs only from `END`, with the reason. In R3 an entry closed by `## Notes` before a refused line printed `Q-001	n	` with an empty reason. Test 8 covers both reasons and passes.

**Evidence:** `S/fc2p.Fbp7/run3.log`, `S/fc2t.WXgR/run2.log`, `scripts/questions.sh:347-371`, `scripts/lib/dev-cycle-read.sh:288-319`

---

## Claim 15: "An entry that could not be placed is named below, and one inside a fence is an example."

**Location:** `scripts/questions.sh:493-495`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a judgment entry inside a closed fence and one inside a fence that never closes; does not establish the design reasons in the same comment, which are not checkable.
**Legibility-target:** for-orchestrator-synthesis

R3: the entry in a closed fence drew no line of its own. The one in an unclosed fence drew no table warning and was named by the later branch: `✗ Q-002 in live.md: not placed in a section, so where it sits is unchecked: the code fence opened at line 21 is never closed`. That branch is `elif [[ "$place" == u* ]]; then` (`scripts/questions.sh:510`).

**Evidence:** `S/fc2p.Fbp7/run3.log`, `scripts/questions.sh:493-520`

---

## Claim 16: "has no options table (no row starts like '| **[1] name**')"

**Location:** `scripts/questions.sh:501`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parenthesis when the entry's only table sits in a code fence; does not dispute the warning itself, which is intended there, nor the message for entries with no such row at all.
**Legibility-target:** for-author

R3 gave `check` an entry whose table, `| **[1] a** | b |`, is inside a closed code fence. The message said no row starts like that, though one does, at column 0. The reader skips it: `!f && l ~ row { tabled = 1 }` (`scripts/questions.sh:356`). The precise version is "no row outside a code fence starts like …". For a missing or quoted table the wording is exact.

**Evidence:** `S/fc2p.Fbp7/run3.log`, `scripts/questions.sh:356`, `scripts/questions.sh:501`

---

## Claim 17: "whether it has an options table is unchecked: …" and "the format, and when an entry needs none: [guide]"

**Location:** `scripts/questions.sh:499-501`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the unchecked wording for both reader stops and that the guide holds both things named; does not establish the parenthesis judged in Claim 16.
**Legibility-target:** for-orchestrator-synthesis

Test 8 asserts the unchecked message for a refused line and an unclosed fence, and passes (R2). The guide has the format (`| **[1] <name>** | …`, in the grammar block) and the exception: "Omit it only when the question has no option space (a fact only they can supply), and then the entry is a `you: terminal` paste instead" (`guides/owner-questions.md:30-35`, line breaks joined).

**Evidence:** `S/fc2t.WXgR/run2.log`, `guides/owner-questions.md:11-35`

---

## Claim 18: every other consumer of `entry_sections` (`cmd_migrate`) is unaffected by the new line kind (from the brief for this pass)

**Location:** `scripts/questions.sh:347`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the only other caller, by reading and by one old-against-new run; does not establish behavior on files `migrate` refuses, where the branch changes no code.
**Legibility-target:** for-orchestrator-synthesis

`entry_sections` has two callers, `cmd_check` and the last loop of `cmd_migrate`; no other file under scripts, test, hooks, skills, workflows or guides names it (paraphrased — no quote available because the claim covers absence of matches). That loop drops any kind but `h`: `[[ "$kind" == h && ! "$h" =~ ^\#\#\ Open[[:space:]]*$ ]] || continue`. In R3, main's and HEAD's `migrate` gave byte-identical output and files on a live file with two table-less judgment entries, one of them outside `## Open`.

**Evidence:** `S/fc2p.Fbp7/run3.log`, `scripts/questions.sh:347-371`

---

## Claim 19: "Every test that expects no warning first changes one thing and expects one, so a check that never warns fails here too." (and the test names)

**Location:** `test/scripts/questions-table.bats:3-7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 11 tests against main's script, which never warns, and each name against its body; does not establish that every single assertion would catch a mutation.
**Legibility-target:** for-automated-gate

Each `quiet` follows a `warned` in the same test, except in test 8, where it follows two asserted "unchecked" warnings (paraphrased — no quote available because it spans the file). All 11 fail on the script that never warns (R2). "refused in this file, for their route alone" holds: R3 shows one `✗` line for each of `agent`, `deferred` and `trigger`.

**Evidence:** `S/fc2t.WXgR/run2.log`, `S/fc2p.Fbp7/run3.log`, `test/scripts/questions-table.bats:34-139`

---

## Claim 20: "All 11 fail on the script as it stands."

**Location:** commit 700b2d57
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that commit's test file on that commit's script, which is identical to main's; does not establish anything about later commits.
**Legibility-target:** for-orchestrator-synthesis

R2: `cmp` found the script the same as main's, `bats --count` gave 11, and all 11 printed `not ok`.

**Evidence:** `S/fc2t.WXgR/run2.log`

---

## Claim 21: "Over the archive's 405 judgment entries the pattern flags 13, all rightly, and none of the last 100. … one test there asserts that a clean file draws no warning. … all 176 in the archive have a table."

**Location:** commit f33239db
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit's numbers and its fixture reason, measured with HEAD's script; that commit's own script was not run, but its `OPTION_ROW` line is unchanged since.
**Legibility-target:** for-orchestrator-synthesis

The numbers are Claim 5's, the reasons Claim 6's and the fixture Claim 7's. In `git show 35204076`, `OPTION_ROW='^\\|[ \\t]*[*]*\\[([0-9]+|[A-Za-z])\\]'` is a context line.

**Evidence:** `S/fc2.nBqb/run1.log`, `S/fc2f.Zg2q/run5.log`, `scripts/questions.sh:331`

---

## Claim 22: "The warning says which row it looked for, `next-id`'s stderr line starts with the script's arrow, and the guide's path is computed only where it is printed. … C6 and C7 declined, with override-log rows." and "adds the failure-pattern skip line for this branch's fix commits"

**Location:** commits 35204076 and a9a4feaf
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the two commits changed; does not establish that the review findings they cite were judged rightly.
**Legibility-target:** for-orchestrator-synthesis

35204076 replaces the start-up assignment `GUIDE="$(realpath -m …)"` with the function `guide() { … }`, called only in the two `echo` lines (`scripts/questions.sh:501`, `:657`), and adds `(no row starts like …)` and the `→`. `docs/reviews/override-log.md` has rows naming "rubric C6" and "rubric C7". a9a4feaf rewrites the **Limit** paragraph and adds "Failure-pattern skip: the fix commits reword messages, comments and records after review".

**Evidence:** `scripts/questions.sh:100`, `scripts/questions.sh:501`, `scripts/questions.sh:657`, `docs/reviews/override-log.md:80-81`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 9** (`guides/owner-questions.md:3`): the header says everything below the line was moved unchanged but for three edits; this branch adds a sentence at line 54 that the list does not name.

### Mostly Accurate
- **Claim 16** (`scripts/questions.sh:501`): when the only options table is inside a code fence, "no row starts like '| **[1] name**'" is literally false; "no row outside a code fence" is exact.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to the path given last, structured per the code-fact-check skill.
- Answered: yes, all eight items of the fact-check brief are covered
- Out of scope: the token-cost estimates in the plan, and which runner the author used for the tests
- Escalate: nothing
