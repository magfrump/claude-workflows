# Code Fact-Check Report

**Repository:** claude-workflows (branch `feat/owner-entry-table-check`)
**Scope:** `git diff main...HEAD` except `docs/reviews/`, plus the branch's commit messages
**Checked:** 2026-12-26 (UTC)
**Total claims checked:** 26
**Summary:** 20 verified, 4 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable
**Commit:** a9a4feaf
**Replication:** k=3

Merged from the three replicate reports beside this one; the most severe verdict wins, and each section is the winning replicate's text. The run tables and log paths are in the replicate reports.

---

## Claim 1: "Everything below the line was moved from there on 2026-12-25, unchanged except that a phrase about where the text sits is gone, another is reworded, and the code fence has a language tag."

**Location:** `guides/owner-questions.md:3`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers this branch's effect on the sentence; does not establish that it was exact before the branch, which I did not diff.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=—
**Replicate annotations:** r2: "does not establish that the list was complete before it."

This branch adds a sentence below that line which was never in the global instructions:

> It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table. (`guides/owner-questions.md:54`)

So "everything below the line was moved ... unchanged except" three things no longer describes the text. Read strictly as an account of the move on that date it still holds, hence medium confidence. The doc line itself is not in the diff; the new sentence is what dates it. A fourth exception, or "later additions aside", would fix it.

**Evidence:** `guides/owner-questions.md:3`, `guides/owner-questions.md:54`

---

## Claim 2: "has no options table (no row starts like '| **[1] name**')"

**Location:** `scripts/questions.sh:501`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parenthesis when the entry's only table sits in a code fence; does not dispute the warning itself, which is intended there, nor the message for entries with no such row at all.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers which entries get which message, the exit status and what the guide holds; "no row starts like" means no row read as text, so it is also printed when such a row exists only inside a code fence." · r3: "does not establish that a flagged entry has no table of another shape (the parenthesis says which row was looked for)." · r1+r3: (compound)

R3 gave `check` an entry whose table, `| **[1] a** | b |`, is inside a closed code fence. The message said no row starts like that, though one does, at column 0. The reader skips it: `!f && l ~ row { tabled = 1 }` (`scripts/questions.sh:356`). The precise version is "no row outside a code fence starts like …". For a missing or quoted table the wording is exact.

**Evidence:** `S/fc2p.Fbp7/run3.log`, `scripts/questions.sh:356`, `scripts/questions.sh:501`

---

## Claim 3: "Failure-pattern skip: the fix commits reword messages, comments and records after review; none had a root cause worth an entry."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:53`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the branch's fix commit changed; does not judge whether a failure-pattern entry was warranted.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

The branch has one `fix(` commit, 35204076, and it did more than reword. It turned the load-time variable `GUIDE="$(realpath -m -- ...)"` into a function called only where the path is printed (`guide() { realpath -m -- ...; }`, `scripts/questions.sh:100`), and added an assertion, `[ "$status" -eq 0 ] || { show; return 1; }`, to the installed-copy test. The precise version: "the fix commit rewords messages, comments and records, computes the guide's path only where it is printed, and adds one test assertion".

**Evidence:** `scripts/questions.sh:98-100`, `test/scripts/questions-table.bats:135`

---

## Claim 4: "All in this script or its readers: FP-194 (a guard that missed one source of text), FP-202 ..., FP-205 ... and FP-206 ..."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:59`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r1: "does not re-verify the original fixes."
**Scope:** Covers where each of the four recorded defects sat and the one-phrase summaries; does not establish that these four are the only relevant entries.

All four entries exist and the summaries match their symptoms. FP-202, FP-205 and FP-206 are `migrate`'s in this script. FP-194 was not in the script or in something that reads its files: the rule that missed a source was the dev cycle's own instruction for copying text into them. Its source record says "**The owner's reply, copied into a watch, is held to the rule for subjects** ... Step 0.1 guarded an ask copied from a watch into the release entry". The script's `index` is where the damage showed: "made-questions-index-drop-the-rest-of-the-watch-file". Precise version: "in this script, or (FP-194) in the dev cycle's rule for text it writes into the files this script reads". Nothing in the branch rests on the difference.

**Evidence:** `docs/failure-patterns.md:337`, `docs/failure-patterns.md:345-349`, `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:629`

---

## Claim 5: "a session runs it when the global instructions, the guide or the dev-cycle skill tell it to. One that skips that step sees only `next-id`'s line."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:67`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which installed texts tell a session to run `check`; does not establish that sessions comply.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish that sessions follow them, and the section's suggested `grep 'no options table'` does not match the separate "unchecked" warning." · r3: "does not establish what scripts of their own other repos have, nor the section's predictions about whether the warning will help." · r2+r3: (compound)

The three named texts do say it, for example "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md:117`). The list leaves one out: the constraints-builder skill, meant for other repos, says "Run its `index` and `check`, and leave `check` passing" (`skills/constraints-builder/SKILL.md:356`). Adding it makes the sentence exact.

**Evidence:** `global-instructions/CLAUDE.md:117`, `guides/owner-questions.md:54`, `skills/dev-cycle/SKILL.md:1472`, `skills/constraints-builder/SKILL.md:339-356`

---

## Claim 6: "In other repos no script runs `check` and shows a session its output"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:67`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every script in this repo that runs `questions.sh check`, and the three texts named; does not establish that sessions follow them, and the section's suggested `grep 'no options table'` does not match the separate "unchecked" warning.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not cover scripts that live in the other repos." · r3: "does not establish what scripts of their own other repos have, nor the section's predictions about whether the warning will help." · r2+r3: (compound)

Only `scripts/lib/board-collect.sh:86` and `scripts/health-check.sh:1266` run `check` (paraphrased — no quote available because the claim covers absence of other matches). `scripts/board.sh:2` says "Host only, no LLM." The three texts say so: "Run `~/.claude/scripts/questions.sh check` before c…" (`global-instructions/CLAUDE.md:117`, line continues, not quoted further), "`check` before committing them" (`guides/owner-questions.md:54`), "then `questions.sh check`" (`skills/dev-cycle/SKILL.md:590`).

**Evidence:** `scripts/lib/board-collect.sh:86`, `scripts/health-check.sh:1266`, `scripts/board.sh:2`

---

## Claim 7: "The tests ran through `scripts/run-tests.sh`, unconfined, with the hermeticity lint."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:55`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Unverifiable · single-replicate detection
**Replicate annotations:** none
**Scope:** Covers only the statement about a past run; does not question that the tests pass (they do, claims 16 and 20).

This is a record of what the author did. No captured output of that run was among the material checked, and this pass was told not to run the full suite (paraphrased — no quote available because the claim is about a past action, not code). The gate output of that run would settle it.

**Evidence:** `docs/working/research-2026-12-25-owner-entry-table-check.md:55`

---

## Claim 8: "The check for one file is `questions.sh check 2>&1 | grep 'no options table'`" ... "the last 100 had none missing"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:63-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the grep finds each table-less entry in the live file; it does not match the "unchecked" wording, so an entry the fence reader stopped in does not show, and it does not see archived entries.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

On a fixture with two table-less entries, one the reader stopped in, one unplaced and one fenced, the grep printed exactly the two table-less ones. The message it relies on is ``⚠ $id has no options table`` (`scripts/questions.sh:501`); the other branch prints ``whether it has an options table is unchecked`` (`scripts/questions.sh:499`). The zero among the last 100 is from Claim 4's run.

**Evidence:** `scripts/questions.sh:496-503`, `$S/fcr1.PGHX/err`

---

## Claim 9: "It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table."

**Location:** `guides/owner-questions.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not say so." · r2: "does not establish detection of every markdown table shape (Claim 13)."
**Scope:** Covers the added sentence for entries placed in a section of the live file; does not establish that an entry inside a code fence or after a refused line gets this warning (it does not, see claims 4 and 6).

The condition is `if [[ "$status" == OPEN && "$route" == "${ROUTES[0]}" && -n "${tableless[$id]-}" ]]; then` (`scripts/questions.sh:496`), and `ROUTES=('you: judgment' ...` makes `ROUTES[0]` that route. `tableless` is filled only for the live file: `[[ "$file" != "$LIVE" ]] || tableless[$id]="$kind$text"`. The block sets no `rc`. The suite's "warned" cases exit 0 with the warning.

**Evidence:** `scripts/questions.sh:493-503`, `scripts/questions.sh:419-425`, `$D/log-table.txt`

---

## Claim 10: "warns, and never fails, on an open `you: judgment` entry in questions.md with no options table"

**Location:** `scripts/questions.sh:32-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers both subcommands' new output and streams on success; when the questions files are missing, `next-id` stops before the pointer line." · r2: "does not establish the rest of the usage block, which the branch leaves as it was."
**Scope:** Covers the usage text of `check` against the new block's effect on the exit status; does not establish that `check` passes when another rule refuses the same entry (it exits 1, as test 9 shows).

Both branches of the block only `echo ... >&2`; neither assigns `rc` (paraphrased — no quote available because the claim is about the absence of an assignment in lines 493-503). Test 9, "the warning does not hide or change a refusal", shows exit 1 from a bad date with the warning still printed.

**Evidence:** `scripts/questions.sh:493-503`, `$D/log-table.txt`

---

## Claim 11: "warns, and never fails, on an open `you: judgment` entry in questions.md with no options table … print the next free Q-NNN (and, on stderr, the path of the rules for entries)"

**Location:** `scripts/questions.sh:32-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two edited usage entries; does not establish the rest of the usage block, which the branch leaves as it was.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers both subcommands' new output and streams on success; when the questions files are missing, `next-id` stops before the pointer line." · r3: "does not establish anything for a caller that merges them (claim 11)."

R3: `next-id`'s stdout is the six bytes `Q-002\n`, and its stderr is one line, `  → the rules for entries: <path>/guides/owner-questions.md`. The code is `printf 'Q-%03d\n' …` followed by `echo "  → the rules for entries: $(guide)" >&2` (`scripts/questions.sh:656-657`, the end of `cmd_next_id`). The `check` half is Claim 10.

**Evidence:** `S/fc2p.Fbp7/run3.log`, `scripts/questions.sh:648-658`

---

## Claim 12: "guides/ sits beside scripts/ in a checkout and in an installed ~/.claude alike, so it is found from this file."

**Location:** `scripts/questions.sh:98-100`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish that the guide exists in an install older than the guide (this container's lacks it), nor a copy of the script run on its own." · r2: "does not establish a layout where `questions.sh` alone is linked elsewhere, since `BASH_SOURCE` is not resolved before `dirname`."
**Scope:** Covers a checkout, the container's linked install, the installer's list and the image copy `d6.sh` runs; does not establish that an older install already holds `owner-questions.md` (this container's does not), nor the path when the single script file is itself a symlink.

The installer copies both directories: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`), and the container links both: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`). In this container `guides` and `scripts` in the home directory are links to `/opt/claude-workflows/guides` and `/opt/claude-workflows/scripts` (paraphrased — no quote available because the claim is about directory layout). Test 11 builds the linked layout and opens the printed path.

**Evidence:** `devcontainer-config/install.sh:146`, `devcontainer-config/link-claude-home.sh:50`, `$D/log-table.txt`

---

## Claim 13: "An options table is known by one row, at column 0 (so not in a table quoted with "> "), whose first cell starts with what the owner answers: the [1] of the guide's format, bold or not, or a letter, as an older entry has (Q-170)."

**Location:** `scripts/questions.sh:328-331`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not match." · r2: "does not establish that every row a renderer shows is matched: a row indented by one space is not, nor is `[1a]` or `[ab]`."
**Scope:** Covers the pattern as mawk receives it through `-v`; does not establish that a matching row belongs to a real options table (a lone `| [1] footnote |` matches, an accepted limit) nor behavior under another awk.

The pattern is `OPTION_ROW='^\\|[ \\t]*[*]*\\[([0-9]+|[A-Za-z])\\]'`; `-v` turns `\\` into `\`. Matched: `| **[1] a** | b |`, `| [1] a | b |`, `|[12] a|`, a tab before `**[A] a**`, `| [b] x |`. Not matched: `| [AB] x |`, `| [docs](x.md) |`, `> | [1] a |`, a row with a leading space, `| Option [1] |`, `| 1 | a |`, `prose [1] |`. Q-170 in the archive has the row `| **[A] Keep Docker; amend 015; verify-before-merge** (recommended) | ...`.

**Evidence:** `scripts/questions.sh:331`, `$D/log-probe.txt`

---

## Claim 14: "An entry with a section and no OPTION_ROW outside a fence also gets "ID<TAB>n<TAB>why": why is empty, or one of those two reasons when the reader stopped before or at the line that ends the entry, so a table may be there unread."

**Location:** `scripts/questions.sh:340-343`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when the line is printed and each value of `why`, on 16 fixture files; does not cover a duplicated ID in the live file, where `check`'s map is keyed by ID alone (such a file is refused anyway).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish anything for entries the reader cannot place or that sit in a closed fence, which get no `n` line." · r3: "does not establish that a table really is there when a reason is given."

```awk
# scripts/questions.sh:349-352
function ends() {   # the entry being read ends here
    if (cur != "" && !tabled) print cur "\tn\t" (odd ? "odd " odd " " oddwhy : infence ? "open " fline : "")
    cur = ""
}
```

R5: a plain table-less entry gives an empty `why`; a refused line inside the entry gives `odd 3 fence`; a refused heading line that ends the entry gives `odd 5 cr` for the entry above it; a fence never closed gives `open 3`; both together give the `odd` reason. A refused line in the *next* entry leaves the first one's `why` empty. An unplaced entry gets `u` and no `n`. An entry with its table before the stop gets no `n` line.

**Evidence:** `scripts/questions.sh:347-371`, `scripts/lib/dev-cycle-read.sh:288-319`, `$S/fcr1c.JOTF/probe.log`

---

## Claim 15: "An entry that could not be placed is named below, and one inside a fence is an example."

**Location:** `scripts/questions.sh:493-495`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a judgment entry inside a closed fence and one inside a fence that never closes; does not establish the design reasons in the same comment, which are not checkable.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers which entries get which message, the exit status and what the guide holds; "no row starts like" means no row read as text, so it is also printed when such a row exists only inside a code fence." · r3: "does not establish anything about a fenced example that reuses a real entry's ID."

R3: the entry in a closed fence drew no line of its own. The one in an unclosed fence drew no table warning and was named by the later branch: `✗ Q-002 in live.md: not placed in a section, so where it sits is unchecked: the code fence opened at line 21 is never closed`. That branch is `elif [[ "$place" == u* ]]; then` (`scripts/questions.sh:510`).

**Evidence:** `S/fc2p.Fbp7/run3.log`, `scripts/questions.sh:493-520`

---

## Claim 16: "whether it has an options table is unchecked: ..."

**Location:** `scripts/questions.sh:499-501`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers which entries get which message, the exit status and what the guide holds; "no row starts like" means no row read as text, so it is also printed when such a row exists only inside a code fence." · r2: "does not establish the parenthesis judged in Claim 16."
**Scope:** Covers when each message prints and that the guide holds what the first one promises; does not establish that a flagged entry has no table of another shape (the parenthesis says which row was looked for).

The guide has the format (`| **[1] <name>** | <what changes> | ...`) and the exception: "Omit it only when the question has no option space (a fact only they can supply), and then the entry is a `you: terminal` paste instead." The second message prints only when the reason is not empty: `if [[ -n "$text" ]]; then`. Its words come from `unplaced_why`, and the line numbers it printed matched the probes' refused lines.

**Evidence:** `scripts/questions.sh:496-503`, `guides/owner-questions.md:11-37`, `$D/log-probe.txt`, `$D/log-table.txt`

---

## Claim 17: every other consumer of `entry_sections` (`cmd_migrate`) is unaffected by the new line kind (from the brief for this pass)

**Location:** `scripts/questions.sh:347`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the only other caller, by reading and by one old-against-new run; does not establish behavior on files `migrate` refuses, where the branch changes no code.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers both consumers of the function; there is no third in the repo." · r3: "does not establish `migrate`'s behavior on inputs other than the one compared."

`entry_sections` has two callers, `cmd_check` and the last loop of `cmd_migrate`; no other file under scripts, test, hooks, skills, workflows or guides names it (paraphrased — no quote available because the claim covers absence of matches). That loop drops any kind but `h`: `[[ "$kind" == h && ! "$h" =~ ^\#\#\ Open[[:space:]]*$ ]] || continue`. In R3, main's and HEAD's `migrate` gave byte-identical output and files on a live file with two table-less judgment entries, one of them outside `## Open`.

**Evidence:** `S/fc2p.Fbp7/run3.log`, `scripts/questions.sh:347-371`

---

## Claim 18: "The 'Entry grammar' block … and what `init` writes are hashed … Neither changes here. … `board.sh` takes the first `✗` line of a failed `check` and ignores the output of one that passes … `health-check.sh` prints the output either way."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:18-19`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the questions fingerprint and the two scripts that capture `check`'s output; does not establish what the board prints if `check` dies without a `✗` line (it then falls back to the first line).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish what the host's installed `board.sh` does, since it may be an older release." · r3: "does not establish the other conventions' sources beyond the registry check passing."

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

## Claim 19: "`board.sh` takes the first `✗` line of a failed `check` and ignores the output of one that passes, so a `⚠` line changes nothing there. `health-check.sh` prints the output either way."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:19`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish what the host's installed `board.sh` does, since it may be an older release." · r2: "does not establish what the board prints if `check` dies without a `✗` line (it then falls back to the first line)."
**Scope:** Covers both consumers' handling of `check`'s merged output; does not establish a run of the board. A failed `check` with no `✗` line would fall back to its first line, but `check` prints a `✗` wherever it sets `rc=1`.

`read_main` has `if ! out="$(qs check 2>&1)"; then WHY="UNREADABLE (questions.sh check: $(first_refusal "$out" "$d"))"; return 3`, and `out` is not used after a pass. `first_refusal` is `grep -a -m1 '✗' <<< "$1" || head -n1 <<< "$1"`. In `check_questions_doc` both branches run `echo "$out"`.

**Evidence:** `scripts/lib/board-collect.sh:61-92`, `scripts/health-check.sh:1258-1273`

---

## Claim 20: "no script calls it. The callers are agents following `guides/owner-questions.md`, `workflows/divergent-design.md`, `skills/constraints-builder/SKILL.md` and `skills/dev-cycle/SKILL.md`, and none of those texts merges the two streams."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every text match of `next-id` in this repo outside docs/, runs/ and transcripts, plus `d6.sh` and the tests; does not establish how an agent types the command in practice, or callers in other repos.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish how a live agent will redirect the command." · r3: "does not establish what an agent types, nor callers in other repos."

`rg next-id` finds those four texts, the tests, the script itself and `harness-feedback` (paraphrased — no quote available because the claim covers absence of other matches). `d6.sh` ends with `… bash "$D6_OPT/scripts/$s" "$@" </dev/null`, its last line, with no output redirect. The tests that read the ID use `run --separate-stderr bash "$QS" next-id` (`test/questions-doc.bats:219`, `:228`, `:389`, `:632`; `test/scripts/build-loop-orchestrator.bats:182`).

**Evidence:** `guides/owner-questions.md:9`, `workflows/divergent-design.md:301`, `skills/constraints-builder/SKILL.md:105`, `skills/constraints-builder/SKILL.md:345`, `skills/dev-cycle/SKILL.md:165`, `scripts/d6.sh`

---

## Claim 21: "405 judgment entries, 13 flagged"; "Last 100 ... (in file order, Q-404 to Q-547): 0 flagged"; "A pattern of numbers only gives 14 too: it adds Q-170"; "All 176 `merge-` entries have a table"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:27-38`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count, the ID range and the pattern's description at d1f35fb1; does not establish that each unflagged entry's table is complete, only that it has an option row.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish the brief's own "14 of 401", whose pattern is not recorded." · r3: "does not establish how the earlier 14-of-401 count was made (the brief states it)."

I repeated the stated method (R1). It gave 405 judgment entries and 13 `has no options table` lines, with the same 13 IDs as the doc. The last 100 judgment entries in file order run from Q-404 to Q-547 and none is flagged. All 176 `merge-` entries are `you: judgment` and none is flagged. No entry drew the "unchecked" wording. The numbers-only copy (R2) flagged 14, the extra one being Q-170, whose rows read `| **[A] Keep Docker; amend 015; verify-before-merge** (recommended) |`. The brief does say "14 of 401".

**Evidence:** `$S/fcr1.PGHX/err`, `$S/fcr1.PGHX/flagged`, `$S/fcr1.PGHX/f2`, `docs/working/briefs/2026-12-25-owner-entry-table-check.md:12`

---

## Claim 22: "The 13, all right by the guide's format: [Q-001 … Q-021] options in prose, from before the table became the format … Q-121: asks for a fact only the owner has … Q-254, Q-294, Q-295: the only table is inside a build loop's quoted (`> `) text."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:33-36`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that none of the 13 has an unquoted options table and that each group's reason fits; does not establish that the first nine list options as such: several ask a yes/no question and say what changes "if the answer differs".
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers all 13 entries' text and the dev-cycle skill's present rule; for Q-017 and Q-018, "before the table became the format" is established only to the day." · r3: "does not establish that Q-017, Q-018 and Q-021 were written before Q-020's answer within the shared date 2026-09-17."

The first nine were opened 2026-09-12 or 2026-09-17, the day the format was confirmed, and hold no table (paraphrased — no quote available because it covers nine entries; their text is in run1.log). Q-121 says "only you know where you start sessions". Q-254's option rows all start with `> |`, as in `> | [1] Fix the branch first (recommended) |`; Q-294's and Q-295's do too. The dev-cycle skill now puts "then the options table, then `--marker`'s lines verbatim" in such an entry (`skills/dev-cycle/SKILL.md:1107`).

**Evidence:** `S/fc2.nBqb/run1.log`, `docs/working/questions-archive.md`, `skills/dev-cycle/SKILL.md:1105-1109`

---

## Claim 23: "A fixed `~/.claude/...` spelling would be false in a checkout whose install is older"; the shared fixture "had a judgment entry with no table, and one test there asserts that a clean file draws no `⚠`"; "`scripts/confine-tests.sh --probe` exits 3 here"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:44-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the path rationale, the fixture and the probe's exit and first line; does not establish that the author's own test runs went through `scripts/run-tests.sh`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish that the author's own runs went through `run-tests.sh`." · r3: "does not establish the design reasoning in those bullets, which is not checkable." · r3: "does not establish which runner the author used (claim 17)."

In this container `ls ~/.claude/guides/owner-questions.md` fails: the installed release has no such guide yet. The no-warning assertion is ``[[ "$output" != *"⚠"* ]]`` (`test/questions-doc.bats:678`). With main's copy of `test/questions-doc.bats` beside the new script, the test that holds that line ("migrate moves every non-owner entry out without losing text, and is idempotent") fails; with the branch's fixture all 60 pass (R8). `timeout 60 scripts/confine-tests.sh --probe` exited 3 with the quoted first line.

**Evidence:** `test/questions-doc.bats:33-37`, `test/questions-doc.bats:678`, `$S/fcr1d.EE1d/qd.log`

---

## Claim 24: The plan's checkable statements (step sizes, "Each is a bats case that also asserts the exit status and that fails on the old script", the guard table, the `/pre-mortem` reason, "The second starts with blanks and no `Q-`")

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:9-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish the context-cost figures or that `test-strategy` was not run." · r2: "does not establish the token-cost estimates, which leave no trace in the repo." · r2: "does not establish which assertion fails first in each case."
**Scope:** Covers the statements about code and tests; does not establish the token costs, which have no record here, and reads "every warned case asserts exit 0" as the cases that use the `warned` helper (test 9 deliberately expects exit 1 beside the warning).

The test file has 139 lines, `scripts/questions.sh` gains 44 lines and was 1,053 before, and `test/questions-doc.bats` is 1,068 (paraphrased — no quote available because these are line counts). `warned` and `quiet` both begin `check; [ "$status" -eq 0 ] &&`, and the cases that use neither assert `$status` themselves. The `next-id` case has `[ "$output" = Q-002 ]`; the installed-copy case has `[ -f "$p" ]`. The enforcement and host-tool patterns of `hooks/live-verify-gate.sh:119-127` name only `devcontainer-config/` files and `scripts/cc-mod-check.sh`. The stderr line is `  → the rules for entries: PATH`.

**Evidence:** `test/scripts/questions-table.bats:31-32`, `test/scripts/questions-table.bats:121-139`, `hooks/live-verify-gate.sh:119-127`, `$D/log-table.txt`, `$D/log-old.txt`

---

## Claim 25: The commit messages: "All 11 fail on the script as it stands" (700b2d57); "the pattern flags 13, all rightly, and none of the last 100" (f33239db); the changes listed in 35204076 and a9a4feaf

**Location:** `test/scripts/questions-table.bats:1-139`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish that the review pass or drift check ran as described." · r2: "does not establish anything about later commits." · r2: "Covers the commit's numbers and its fixture reason, measured with HEAD's script; that commit's own script was not run, but its `OPTION_ROW` line is unchanged since." · r2: "does not establish that the review findings they cite were judged rightly."
**Scope:** Covers the four commits' factual statements; does not establish that each old-script failure is for the test's own reason beyond the four whose failure output was read (tests 1, 8, 10 and 11, each failing on the missing warning or missing guide line).

Against main's script the test file of 700b2d57 gives `1..11` and 11 `not ok`. f33239db's counts are claim 12. 35204076's diff changes the message to name the row, the `next-id` line to start with `→`, and the load-time `GUIDE=` to the function `guide()`. It adds the two override-log rows for C6 and C7. a9a4feaf changes only the research doc's Limit and adds the "Failure-pattern skip" line (paraphrased — no quote available because these describe whole diffs).

**Evidence:** `$D/log-old.txt`, `$D/log-archive.txt`, `scripts/questions.sh:100`, `scripts/questions.sh:501`, `scripts/questions.sh:657`, `docs/reviews/override-log.md:80-81`

---

## Claim 26: The test file's names and comments, including "Every test that expects no warning first changes one thing and expects one, so a check that never warns fails here too."

**Location:** `test/scripts/questions-table.bats:3-7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers every test's name and body; the `quiet` helper is stricter than its comment, since it rejects any "options table" text and not only Q-001's." · r2: "does not establish that every single assertion would catch a mutation."
**Scope:** Covers the guarantee (each test with a no-warning case also requires a warning, so a script that never warns fails all of them) and the test names; does not establish a strict "one thing" reading: test 2's two fixtures differ in header, row count and first cell, and test 8's contrast is the "unchecked" message.

Tests 1 to 8 each reach a `warned` or an explicit warning assertion before their first `quiet`, and all fail against main's script, which never warns. "refused in this file, for their route alone" holds: with route `agent`, the only stderr line was `✗ Q-001: route 'agent' is refused in questions.md`. "The table comes before the line the reader stops at: seen, so no warning" passes as the last case of test 8.

**Evidence:** `test/scripts/questions-table.bats:22-139`, `$D/log-table.txt`, `$D/log-old.txt`, `$D/log-probe.txt`

---

## Claims Requiring Attention

- Claim 1: Stale, `guides/owner-questions.md:3`
- Claim 2: Mostly accurate, `scripts/questions.sh:501`
- Claim 3: Mostly accurate, `docs/working/research-2026-12-25-owner-entry-table-check.md:53`
- Claim 4: Mostly accurate, `docs/working/research-2026-12-25-owner-entry-table-check.md:59`
- Claim 5: Mostly accurate, `docs/working/research-2026-12-25-owner-entry-table-check.md:67`
- Claim 7: Unverifiable, `docs/working/research-2026-12-25-owner-entry-table-check.md:55`

## Escalations

None: every replicate wrote `nothing`.

## Verdict stability

- Clusters: 26
- Reporting replicates agreed: 24
- Disagreed: 2
  - Claim 2: r1=Verified · r2=Mostly accurate · r3=Verified
  - Claim 5: r1=Mostly accurate · r2=Verified · r3=Verified
- Agreement rate: 92%
