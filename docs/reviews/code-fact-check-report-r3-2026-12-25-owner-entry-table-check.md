# Code Fact-Check Report

Commit: a9a4feaf

**Repository:** claude-workflows (worktree wt-2026-12-25-owner-entry-table-check, branch feat/owner-entry-table-check)
**Scope:** `git diff main...HEAD` (merge base d1f35fb1), `docs/reviews/` records left out; plus the branch's four commit messages
**Checked:** 2026-12-26 (UTC)
**Total claims checked:** 22
**Summary:** 20 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Execution provenance. Every executed claim ran with working directory `/workspace/.worktrees/wt-2026-12-25-owner-entry-table-check`; captured output is in the scratch directory `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-owner-entry-table-check/fc3.90R4` (called `$D` below; it is outside the repo because this pass may write only this report, and it does not outlive the session). All times are 2026-12-26 UTC.

| Log | Command | Exit | Time |
|---|---|---|---|
| `$D/log-table.txt` | `timeout 60 bats test/scripts/questions-table.bats` | 0 | 02:22:40 |
| `$D/log-old.txt` | `timeout 60 bats $D/main/test/scripts/first.bats` (700b2d57's test file beside `git show main:scripts/questions.sh`, `scripts/lib` and the guide) | 1 | 02:22:46 |
| `$D/log-archive.txt` | `timeout 60 bash $D/arch.sh $D` (the archive at d1f35fb1, every status set to OPEN, as the live file) | 0 | 02:22:47 |
| `$D/log-probe.txt` | `timeout 60 bash $D/probe.sh $D` (reader, pattern, `migrate` and `next-id` probes on copies) | 0 | 02:22:52 |
| `$D/log-misc.txt` | `bash scripts/lib/migrations.sh check`; `bash scripts/confine-tests.sh --probe` | 0; 3 | 02:22:54 |
| `$D/log-doc.txt` | `timeout 170 bats test/questions-doc.bats` | 0 | 02:22:54 |

The hallucination pattern log was read. Its test-tally and corpus-count patterns were compared with claims 12, 13 and 21; no claim matches a logged pattern.

---

## Claim 1: "It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table."

**Location:** `guides/owner-questions.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the added sentence for entries placed in a section of the live file; does not establish that an entry inside a code fence or after a refused line gets this warning (it does not, see claims 4 and 6).

The condition is `if [[ "$status" == OPEN && "$route" == "${ROUTES[0]}" && -n "${tableless[$id]-}" ]]; then` (`scripts/questions.sh:496`), and `ROUTES=('you: judgment' ...` makes `ROUTES[0]` that route. `tableless` is filled only for the live file: `[[ "$file" != "$LIVE" ]] || tableless[$id]="$kind$text"`. The block sets no `rc`. The suite's "warned" cases exit 0 with the warning.

**Evidence:** `scripts/questions.sh:493-503`, `scripts/questions.sh:419-425`, `$D/log-table.txt`

---

## Claim 2: "warns, and never fails, on an open `you: judgment` entry in questions.md with no options table"

**Location:** `scripts/questions.sh:32-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the usage text of `check` against the new block's effect on the exit status; does not establish that `check` passes when another rule refuses the same entry (it exits 1, as test 9 shows).

Both branches of the block only `echo ... >&2`; neither assigns `rc` (paraphrased — no quote available because the claim is about the absence of an assignment in lines 493-503). Test 9, "the warning does not hide or change a refusal", shows exit 1 from a bad date with the warning still printed.

**Evidence:** `scripts/questions.sh:493-503`, `$D/log-table.txt`

---

## Claim 3: "print the next free Q-NNN (and, on stderr, the path of the rules for entries)"

**Location:** `scripts/questions.sh:37-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two streams of a successful `next-id`; does not establish anything for a caller that merges them (claim 11).

The function ends:

```bash
# scripts/questions.sh:656-657
    printf 'Q-%03d\n' $(( 10#${max:-0} + 1 ))
    echo "  → the rules for entries: $(guide)" >&2
```

Run on an empty doc, stdout was exactly `Q-001$` under `cat -A`, and stderr was `  → the rules for entries: .../guides/owner-questions.md`.

**Evidence:** `scripts/questions.sh:644-658`, `$D/log-probe.txt`

---

## Claim 4: "guides/ sits beside scripts/ in a checkout and in an installed ~/.claude alike, so it is found from this file."

**Location:** `scripts/questions.sh:98-100`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a checkout, the container's linked install, the installer's list and the image copy `d6.sh` runs; does not establish that an older install already holds `owner-questions.md` (this container's does not), nor the path when the single script file is itself a symlink.

The installer copies both directories: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`), and the container links both: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`). In this container `guides` and `scripts` in the home directory are links to `/opt/claude-workflows/guides` and `/opt/claude-workflows/scripts` (paraphrased — no quote available because the claim is about directory layout). Test 11 builds the linked layout and opens the printed path.

**Evidence:** `devcontainer-config/install.sh:146`, `devcontainer-config/link-claude-home.sh:50`, `$D/log-table.txt`

---

## Claim 5: "An options table is known by one row, at column 0 (so not in a table quoted with "> "), whose first cell starts with what the owner answers: the [1] of the guide's format, bold or not, or a letter, as an older entry has (Q-170)."

**Location:** `scripts/questions.sh:328-331`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pattern as mawk receives it through `-v`; does not establish that a matching row belongs to a real options table (a lone `| [1] footnote |` matches, an accepted limit) nor behavior under another awk.

The pattern is `OPTION_ROW='^\\|[ \\t]*[*]*\\[([0-9]+|[A-Za-z])\\]'`; `-v` turns `\\` into `\`. Matched: `| **[1] a** | b |`, `| [1] a | b |`, `|[12] a|`, a tab before `**[A] a**`, `| [b] x |`. Not matched: `| [AB] x |`, `| [docs](x.md) |`, `> | [1] a |`, a row with a leading space, `| Option [1] |`, `| 1 | a |`, `prose [1] |`. Q-170 in the archive has the row `| **[A] Keep Docker; amend 015; verify-before-merge** (recommended) | ...`.

**Evidence:** `scripts/questions.sh:331`, `$D/log-probe.txt`

---

## Claim 6: "An entry with a section and no OPTION_ROW outside a fence also gets "ID<TAB>n<TAB>why": why is empty, or one of those two reasons when the reader stopped before or at the line that ends the entry, so a table may be there unread."

**Location:** `scripts/questions.sh:340-343`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers when an `n` line is printed and which reason it carries; does not establish that a table really is there when a reason is given.

```awk
# scripts/questions.sh:349-352
        function ends() {   # the entry being read ends here
            if (cur != "" && !tabled) print cur "\tn\t" (odd ? "odd " odd " " oddwhy : infence ? "open " fline : "")
            cur = ""
        }
```

`cur` is set only where the `h` line is printed: `if (!f) { ends(); cur = p[1]; tabled = 0; print p[1] "\th\t" head }`. After a refused line `fence()` returns 1 for every line (`if (odd) return 1`, `scripts/lib/dev-cycle-read.sh:305`), so an open entry then reaches `ends()` only in `END`, with the reason set. Observed: the refused line being the heading that ends the entry gives `odd 37 comment`; an entry ended by a heading above the refused line gives an empty reason; an unclosed fence with a refused line inside gives `odd`, so that reason wins there too; an entry in a closed fence gives no `n` line; an entry after a refused line gives `u` and no `n`.

**Evidence:** `scripts/questions.sh:347-371`, `scripts/lib/dev-cycle-read.sh:304-318`, `$D/log-probe.txt`

---

## Claim 7: "Only a warning: an entry may have no option space, and no session should stop on this. An entry that could not be placed is named below, and one inside a fence is an example."

**Location:** `scripts/questions.sh:493-495`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two kinds of entry the condition skips; does not establish anything about a fenced example that reuses a real entry's ID.

The next statement handles an unplaced entry: `place="${sect[$id]-}"`, then `elif [[ "$place" == u* ]]; then rc="$(section_problem ...`. The probe of an entry after a refused line drew `✗ Q-001 in questions.md: not placed in a section` and no table warning. An entry in a closed fence drew no table warning and exit 0.

**Evidence:** `scripts/questions.sh:493-512`, `$D/log-probe.txt`

---

## Claim 8: The two messages: "has no options table (no row starts like '| **[1] name**'); the format, and when an entry needs none: GUIDE" and "whether it has an options table is unchecked: WHY"

**Location:** `scripts/questions.sh:499-501`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers when each message prints and that the guide holds what the first one promises; does not establish that a flagged entry has no table of another shape (the parenthesis says which row was looked for).

The guide has the format (`| **[1] <name>** | <what changes> | ...`) and the exception: "Omit it only when the question has no option space (a fact only they can supply), and then the entry is a `you: terminal` paste instead." The second message prints only when the reason is not empty: `if [[ -n "$text" ]]; then`. Its words come from `unplaced_why`, and the line numbers it printed matched the probes' refused lines.

**Evidence:** `scripts/questions.sh:496-503`, `guides/owner-questions.md:11-37`, `$D/log-probe.txt`, `$D/log-table.txt`

---

## Claim 9: The other consumer of `entry_sections`, `cmd_migrate`, is unaffected by the new line kind

**Location:** `scripts/questions.sh:808-811`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every caller of `entry_sections` in the repo's code (two); does not establish `migrate`'s behavior on inputs other than the one compared.

`migrate` keeps only `h` lines: `[[ "$kind" == h && ! "$h" =~ ^\#\#\ Open[[:space:]]*$ ]] || continue`. A search for `entry_sections` finds no caller outside this file (paraphrased — no quote available because the claim covers absence of code). On one input with a table-less judgment entry, a trigger entry and a misfiled entry, main's script and this one printed the same output and left files with the same hash.

**Evidence:** `scripts/questions.sh:421`, `scripts/questions.sh:808-811`, `$D/log-probe.txt`

---

## Claim 10: "The "Entry grammar" block of the script's header (up to `# Usage:`) and what `init` writes are hashed as a convention other repos follow (`conv_source` in `scripts/lib/migrations.sh`). Neither changes here."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:18`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `questions` convention's source and its fingerprint at HEAD; does not establish the other conventions' sources beyond the registry check passing.

`conv_source` reads `awk '/^# Entry grammar/ { on = 1 } on && /^# Usage:/ { e = 1; exit } on { print } ...'` and then runs `questions.sh init` in an empty repo and prints its files. The fingerprint at HEAD is `47e9bd8f3916be62`, the value in the registry's newest questions line (`mig questions-owner-routes-040 questions 47e9bd8f3916be62`), and `migrations.sh check` exits 0.

**Evidence:** `scripts/lib/migrations.sh:85-94`, `scripts/lib/migrations.sh:155`, `$D/log-misc.txt`

---

## Claim 11: "no script calls it. The callers are agents following [four texts], and none of those texts merges the two streams. `scripts/d6.sh` runs `questions.sh` with both streams left apart. The tests that read the ID ... use `run --separate-stderr`."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a repo-wide search outside `docs/`, `runs/`, `archive/` and saved transcripts; does not establish what an agent types, nor callers in other repos.

The hits are the script itself, `scripts/harness-feedback.py`, its guide, the four named texts and test files; none of the four texts contains `2>&1` (paraphrased — no quote available because the claim covers absence of code). `d6.sh` ends with `exec env -u BASH_ENV ... bash "$D6_OPT/scripts/$s" "$@" </dev/null`, which redirects only stdin. The ID-reading tests use `run --separate-stderr bash "$QS" next-id`.

**Evidence:** `guides/owner-questions.md:9`, `workflows/divergent-design.md:301`, `skills/constraints-builder/SKILL.md:345`, `skills/dev-cycle/SKILL.md:165`, `test/questions-doc.bats:219-632`, `test/scripts/build-loop-orchestrator.bats:182`

---

## Claim 12: "405 judgment entries, 13 flagged ... Last 100 judgment entries (in file order, Q-404 to Q-547): 0 flagged ... A pattern of numbers only gives 14 too: it adds Q-170 ... All 176 `merge-` entries have a table."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:29-38`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every count in the section, recomputed by the stated method on the archive at d1f35fb1; does not establish how the earlier 14-of-401 count was made (the brief states it).

The rerun gave 405 judgment entries, 13 flagged and none "unchecked"; the 13 IDs are exactly the ones listed. The last 100 in file order run from Q-404 to Q-547 with 0 flagged; the last 100 by ID (from Q-408) also have 0. With the letter branch removed the count is 14 and the added ID is Q-170. There are 176 `merge-` entries, all judgment, none flagged. The brief says "counted 14 of 401 archived entries without one, by a simple pattern".

**Evidence:** `$D/log-archive.txt`, `docs/working/briefs/2026-12-25-owner-entry-table-check.md`

---

## Claim 13: "The 13, all right by the guide's format": the reasons given for each group

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:33-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text of the 13 entries and the skill's current rule for blocked entries; does not establish that Q-017, Q-018 and Q-021 were written before Q-020's answer within the shared date 2026-09-17.

The nine early entries were opened on 2026-09-12 or 2026-09-17 and hold no table row at column 0. Q-121 asks "Does any Claude Code session that might read this repo's instruction files run with a working directory outside `/workspace` ...", a fact. In Q-254, Q-294 and Q-295 every option row starts with `> |`, such as `> | [1] narrow, one more pass | ...`. The skill now places the table itself: "then the options table, then `--marker`'s lines verbatim, if any" (`skills/dev-cycle/SKILL.md:1107`).

**Evidence:** `docs/working/questions-archive.md`, `skills/dev-cycle/SKILL.md:155`, `skills/dev-cycle/SKILL.md:1107`, `guides/owner-questions.md:30-37`

---

## Claim 14: "`board.sh` takes the first `✗` line of a failed `check` and ignores the output of one that passes, so a `⚠` line changes nothing there. `health-check.sh` prints the output either way."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:19`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both consumers' handling of `check`'s merged output; does not establish a run of the board. A failed `check` with no `✗` line would fall back to its first line, but `check` prints a `✗` wherever it sets `rc=1`.

`read_main` has `if ! out="$(qs check 2>&1)"; then WHY="UNREADABLE (questions.sh check: $(first_refusal "$out" "$d"))"; return 3`, and `out` is not used after a pass. `first_refusal` is `grep -a -m1 '✗' <<< "$1" || head -n1 <<< "$1"`. In `check_questions_doc` both branches run `echo "$out"`.

**Evidence:** `scripts/lib/board-collect.sh:61-92`, `scripts/health-check.sh:1258-1273`

---

## Claim 15: The other statements about existing code: "What exists", "Where it is read", "The path", "Merge entries"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:10-13`, `docs/working/research-2026-12-25-owner-entry-table-check.md:44-48`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the script's readers do and print; does not establish the design reasoning in those bullets, which is not checkable.

`check` walks `files=("$LIVE" "$ARCHIVE")` plus `files+=("$WATCHING")` when it exists. `parse_entries` matches lines directly (`/^### Q-[0-9]+ / {`) and uses no `FENCE_AWK`; `entry_sections` starts `awk -v row="$OPTION_ROW" "$FENCE_AWK"'`. Warnings and refusals in `check` both end in `>&2`, and only refusals set `rc=1`. The remark that a fixed home spelling is false in a checkout with an older install holds here: this container's installed `guides/` has no `owner-questions.md` (paraphrased — no quote available because the claim is about a directory listing).

**Evidence:** `scripts/questions.sh:232-287`, `scripts/questions.sh:347-371`, `scripts/questions.sh:402-551`

---

## Claim 16: The Gotchas: the shared fixture, and "`scripts/confine-tests.sh --probe` exits 3 here"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:54-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fixture change, the no-warning assertion and the probe's exit and first line; does not establish which runner the author used (claim 17).

The assertion is `[[ "$output" != *"⚠"* ]] || { echo "$output"; return 1; }` (`test/questions-doc.bats:678`). A table-less entry like the old fixture's draws the warning in the probe, and `test/questions-doc.bats` passes 60 of 60 with the new fixture. The probe exits 3 and prints `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `test/questions-doc.bats:35-37`, `test/questions-doc.bats:678`, `$D/log-misc.txt`, `$D/log-doc.txt`, `$D/log-probe.txt`

---

## Claim 17: "The tests ran through `scripts/run-tests.sh`, unconfined, with the hermeticity lint."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:55`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only the statement about a past run; does not question that the tests pass (they do, claims 16 and 20).

This is a record of what the author did. No captured output of that run was among the material checked, and this pass was told not to run the full suite (paraphrased — no quote available because the claim is about a past action, not code). The gate output of that run would settle it.

**Evidence:** `docs/working/research-2026-12-25-owner-entry-table-check.md:55`

---

## Claim 18: "All in this script or its readers: FP-194 (a guard that missed one source of text), FP-202 ..., FP-205 ... and FP-206 ..."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:59`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers where each of the four recorded defects sat and the one-phrase summaries; does not establish that these four are the only relevant entries.

All four entries exist and the summaries match their symptoms. FP-202, FP-205 and FP-206 are `migrate`'s in this script. FP-194 was not in the script or in something that reads its files: the rule that missed a source was the dev cycle's own instruction for copying text into them. Its source record says "**The owner's reply, copied into a watch, is held to the rule for subjects** ... Step 0.1 guarded an ask copied from a watch into the release entry". The script's `index` is where the damage showed: "made-questions-index-drop-the-rest-of-the-watch-file". Precise version: "in this script, or (FP-194) in the dev cycle's rule for text it writes into the files this script reads". Nothing in the branch rests on the difference.

**Evidence:** `docs/failure-patterns.md:337`, `docs/failure-patterns.md:345-349`, `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:629`

---

## Claim 19: "In other repos no script runs `check` and shows a session its output (the board runs it on the host, and drops the output of a pass): a session runs it when the global instructions, the guide or the dev-cycle skill tell it to."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:67`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every script and hook in this repo that runs `questions.sh`, and the three texts named; does not establish what scripts of their own other repos have, nor the section's predictions about whether the warning will help.

The scripts that run it use other subcommands: `dev-cycle.sh` runs `bash "$QS" open`, `build-loop.sh:2080` runs `bash "$SCRIPT_DIR/questions.sh" archive`, and `migrations.sh:92` runs `init`. `health-check.sh` pins this repo's own files with `$REPO_ROOT/docs/working/questions.md`. The board's header says "Host only, no LLM." The texts: "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md:117`); "Run `index` after editing entries and `check` before committing them" (`guides/owner-questions.md:54`); "then `questions.sh check`" (`skills/dev-cycle/SKILL.md:590`).

**Evidence:** `scripts/dev-cycle.sh:485`, `scripts/build-loop.sh:2080`, `scripts/lib/migrations.sh:91-92`, `scripts/board.sh:2`, `global-instructions/CLAUDE.md:117`, `guides/owner-questions.md:54`, `skills/dev-cycle/SKILL.md:590`

---

## Claim 20: The plan's checkable statements (step sizes, "Each is a bats case that also asserts the exit status and that fails on the old script", the guard table, the `/pre-mortem` reason, "The second starts with blanks and no `Q-`")

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:9-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the statements about code and tests; does not establish the token costs, which have no record here, and reads "every warned case asserts exit 0" as the cases that use the `warned` helper (test 9 deliberately expects exit 1 beside the warning).

The test file has 139 lines, `scripts/questions.sh` gains 44 lines and was 1,053 before, and `test/questions-doc.bats` is 1,068 (paraphrased — no quote available because these are line counts). `warned` and `quiet` both begin `check; [ "$status" -eq 0 ] &&`, and the cases that use neither assert `$status` themselves. The `next-id` case has `[ "$output" = Q-002 ]`; the installed-copy case has `[ -f "$p" ]`. The enforcement and host-tool patterns of `hooks/live-verify-gate.sh:119-127` name only `devcontainer-config/` files and `scripts/cc-mod-check.sh`. The stderr line is `  → the rules for entries: PATH`.

**Evidence:** `test/scripts/questions-table.bats:31-32`, `test/scripts/questions-table.bats:121-139`, `hooks/live-verify-gate.sh:119-127`, `$D/log-table.txt`, `$D/log-old.txt`

---

## Claim 21: The commit messages: "All 11 fail on the script as it stands" (700b2d57); "the pattern flags 13, all rightly, and none of the last 100" (f33239db); the changes listed in 35204076 and a9a4feaf

**Location:** `test/scripts/questions-table.bats:1-139`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four commits' factual statements; does not establish that each old-script failure is for the test's own reason beyond the four whose failure output was read (tests 1, 8, 10 and 11, each failing on the missing warning or missing guide line).

Against main's script the test file of 700b2d57 gives `1..11` and 11 `not ok`. f33239db's counts are claim 12. 35204076's diff changes the message to name the row, the `next-id` line to start with `→`, and the load-time `GUIDE=` to the function `guide()`. It adds the two override-log rows for C6 and C7. a9a4feaf changes only the research doc's Limit and adds the "Failure-pattern skip" line (paraphrased — no quote available because these describe whole diffs).

**Evidence:** `$D/log-old.txt`, `$D/log-archive.txt`, `scripts/questions.sh:100`, `scripts/questions.sh:501`, `scripts/questions.sh:657`, `docs/reviews/override-log.md:80-81`

---

## Claim 22: The test file's names and comments, including "Every test that expects no warning first changes one thing and expects one, so a check that never warns fails here too."

**Location:** `test/scripts/questions-table.bats:3-7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guarantee (each test with a no-warning case also requires a warning, so a script that never warns fails all of them) and the test names; does not establish a strict "one thing" reading: test 2's two fixtures differ in header, row count and first cell, and test 8's contrast is the "unchecked" message.

Tests 1 to 8 each reach a `warned` or an explicit warning assertion before their first `quiet`, and all fail against main's script, which never warns. "refused in this file, for their route alone" holds: with route `agent`, the only stderr line was `✗ Q-001: route 'agent' is refused in questions.md`. "The table comes before the line the reader stops at: seen, so no warning" passes as the last case of test 8.

**Evidence:** `test/scripts/questions-table.bats:22-139`, `$D/log-table.txt`, `$D/log-old.txt`, `$D/log-probe.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 18** (`docs/working/research-2026-12-25-owner-entry-table-check.md:59`): "All in this script or its readers" does not fit FP-194, whose missed source was in the dev cycle's rule for text it writes into the files; say so, or drop "All".

### Unverifiable
- **Claim 17** (`docs/working/research-2026-12-25-owner-entry-table-check.md:55`): which runner the author used; the gate output of that run would settle it.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to the path given last, structured per the code-fact-check skill.
- Answered: yes, all eight items of the brief were checked and the executable ones were run
- Out of scope: the token costs in the plan, design reasoning, predictions in "For the dev cycle", and the records under `docs/reviews/`
- Escalate: nothing
