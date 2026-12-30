# Code Fact-Check Report

Commit: 7c65e7f9
**Replication:** k=1 (loop pass, decision 031)

**Repository:** /workspace/.worktrees/wt-2026-12-29-questions-script-two-fixes
**Scope:** full branch, `git diff main...HEAD` (5 files) plus the commit message
**Checked:** 2026-12-29 (runs 2026-12-30T01:12Z to 01:25Z)
**Total claims checked:** 28
**Summary:** 18 verified, 6 mostly accurate, 0 stale, 3 incorrect, 1 unverifiable

**Main result:** the code does what the change intends. No probe made the new `next-id` run heading text or print an ID held by a heading that starts with one. The problems are in the prose:
- `check` is said, twice, to name every malformed heading that `next-id` counts. It does not, and it exits 0 on some of them (Claims 7b, 20).
- One test comment is false for one of its four headings (Claim 24).

**Execution provenance.** `$S` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/fc`. `$S/old` and `$S/new` hold `scripts/questions.sh` from 01a51b2e and 7c65e7f9, each beside its `scripts/lib` and `guides`. `$S/oldtree` is the 7c65e7f9 tree with the old script. bash is 5.2.15, awk is mawk 1.3.4, uid is 1000. Each run used a fresh directory under `$S` unless noted.

| Log | Command | cwd | Exit | UTC |
|---|---|---|---|---|
| L1 `$S/nextid.log` | `bash nextid.sh` | `$S/nid.*` | 0 | 01:12:21–01:12:34 |
| L2 `$S/hist.log` | `bash hist.sh` | `$S/hist.*`; `counts` ran in the worktree | 0 | 01:12:34–01:14:22 |
| L3 `$S/old.nextid.log`, `$S/old.counts.log` | the two `bats` commands of the research doc's line 10 | `$S/oldtree` | 1, 1 | between L2 and L5 |
| L4 `$S/suite.new.log`, `$S/lint.log`, `$S/confine.log` | `scripts/run-tests.sh` on the 3 test files; `scripts/hermeticity-lint --root .`; `scripts/confine-tests.sh --probe` | worktree | 0, 0, 3 | between L2 and L5 |
| L5 `$S/p6.old.log`, `$S/p6.new.log` | `bash probe6.sh QS $S` (the author's `probe.sh` with all six payloads) | `$S/run.*` | 0, 0 | 01:18:16–01:24:37 |
| L6 `$S/open.log` | `bash open.sh` | `$S/open.*` | 0 | 01:18:17 |
| L7 `$S/ck.log` | `bash ck.sh $S` (`check` after `index`, so the index is current) | `$S/ck.*` | 0 | 01:24:50 |

`docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern, and no Incorrect verdict here is a fabrication, so nothing needs adding.

---

## Claim 1: FP-227 line, against the file's own schema

**Location:** `docs/failure-patterns.md:370`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers form, numbering, vocabulary, ref target and the symptom's truth; does not establish that `structural-parse` is the best label for a regex-based fix (FP-171, the same line of code, uses it too).
**Legibility-target:** for-orchestrator-synthesis

It is one list item in the order `FP-NNN date symptom: cause: fix: ref:`. It follows FP-226 and its values are hyphenated. `untrusted-interpolation` ("untrusted text reached a shell or command string") and `structural-parse` are existing categories, and the ref file exists. The old script ran the hidden command (L1).

**Evidence:** `docs/failure-patterns.md:369-370`, L1

---

## Claim 2: "Four of the five new tests fail there: three for `next-id`, one for `counts`. The fifth … pins what already worked. All five pass now."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two quoted commands on the old script and the three suites on the new one; the first command also selects three older tests, which pass on the old script.
**Legibility-target:** for-orchestrator-synthesis

On the old script, `next-id` tests 3, 4 and 5 are `not ok`, test 6 (Q-001) is `ok`, and the `counts` test is `not ok`. On the new script everything passes.

**Evidence:** L3, L4

---

## Claim 3: The table of malformed headings, before and after

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:12-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every heading in the table, each alone beside Q-003; does not cover other malformed shapes (see Claim 23).
**Legibility-target:** for-orchestrator-synthesis

All rows reproduce, including `follow: unbound variable`, Q-083, Q-004, Q-001 and the refusal that names the 2^64 ID.

**Evidence:** L1

---

## Claim 4: "old and new agree on the questions files of 60 past commits … and both give Q-561 at 01a51b2e"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement on sampled history; "every twelfth commit" is a capped sample (the author's script ends in `head -60`), not the whole every-twelfth series.
**Legibility-target:** for-orchestrator-synthesis

An independent sample took every twelfth of the 840 commits touching the three files. It compared 69, skipped 1 and found 0 differences. Both scripts print Q-561 in the worktree.

**Evidence:** L2

---

## Claim 5: The `counts` figures for 2026-12 and for 2026-09-01 to 2026-12-28

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two quoted windows on this worktree's files; the December figures are as of this checkout and will grow.
**Legibility-target:** for-orchestrator-synthesis

- **December, old:** `real choice | 29 | 26 | 17 | 0 | 10`.
- **December, new:** `build go | 8 | 5 | 4 | 0 | 0` and `real choice | 21 | 21 | 13 | 0 | 10`. The sums are 8+21=29, 5+21=26 and 4+13=17, and no other line differs.
- **Second window:** the only difference is `build go | 0 | 0 | 0 | - | - |`. Stderr is the same in both.

**Evidence:** L2

---

## Claim 6: "What exists" and "Invariants"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:26-37`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the descriptions of `parse_entries`, the old `cmd_next_id`, `ask_class`, `ANSWER_AWK`, the slug forms, and stdout/stderr; "blank after the digits" means a space only, since a tab does not match.
**Legibility-target:** for-orchestrator-synthesis

- `parse_entries` matches `/^### Q-[0-9]+ /`, then runs `split(line, parts, " · "); id = parts[1]` (`scripts/questions.sh:237-243`; excerpt ends inside `parse_entries()`, rest read).
- The option rule has `if (substr(s, 1, 3) == "[1]") return "keep"` (`scripts/lib/dev-cycle-read.sh:1172`; excerpt ends inside `option()`, rest read).
- Both slug forms are in `skills/dev-cycle/SKILL.md:1293` and `:1314`.
- Watch Q-498 reads "column `Opened`" by name (`docs/working/watching.md:404`).

**Evidence:** `scripts/questions.sh:223-287`, `scripts/lib/dev-cycle-read.sh:1169-1229`, `test/scripts/questions-table.bats:129-135`

---

## Claim 7a: "With the digits, the number counts as used, so it is never handed out again … The digits are read from every Markdown heading that starts with an ID, at any level"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `#`-style headings indented 0 to 3 spaces whose text begins `Q-` and digits; does not cover underlined (setext) headings, or `### **Q-041**`, `###Q-041`, or headings inside quotes and lists.
**Legibility-target:** for-orchestrator-synthesis

The pattern is `'^ {0,3}#+[[:blank:]]+Q-[0-9]+'` (`scripts/questions.sh:659`). L1 confirms it for `###`, `####`, two blanks, a tab and an indented heading. `#######`, which Markdown does not treat as a heading, is also counted, which is the safe side. An underlined `Q-041 · x` is a Markdown heading starting with an ID and is not counted. That form appears nowhere in the script's grammar.

**Evidence:** `scripts/questions.sh:654-671`, L1

---

## Claim 7b: "`check` already names the heading and fails the health check"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:43`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headings that `next-id` now counts but `check` does not read; the sentence is true for lines starting exactly `### Q-`, and nothing here says `next-id`'s own answer is wrong.
**Legibility-target:** for-author

`check` looks only at `grep -a '^### Q-' "$file"` (`scripts/questions.sh:470`; excerpt ends inside `cmd_check()`, rest read to `:558`). With a current index, these three headings each give `✓ questions: structure valid, indexes current` and exit 0:
- `#### Q-041 · a-slug`
- `  ### Q-041: a slug`
- `###  Q-041 · a-slug`

The control, `### Q-041 follow-up · a-slug`, is named and exits 1.

This sentence is a stated reason for not refusing, and the next sentence extends the reading to exactly these headings. So for them nothing reports the slip: neither `next-id` nor `check`.

**Precise version:** "`check` names one that starts `### Q-` and fails the health check; a heading at another level, indented, or with two blanks is counted here but `check` does not see it."

**Evidence:** `scripts/questions.sh:465-470`, L7

---

## Claim 8: "The old code printed an ID from the other files when one could not be read" / "`$(...)` clears `set -e` inside itself, so the old three-reader pipeline hid an unreadable file"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:44`, `:91`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old script with each file made unreadable in turn; the new script refuses in all three cases with "no ID given".
**Legibility-target:** for-author

It is true for `questions.md` (old printed Q-021) and the archive (old printed Q-004). It is not true for `watching.md`: that was the last reader in the group, so its status reached `pipefail`, and the old script printed no ID and exited 2. awk's "Permission denied" was on stderr in every case.

**Precise version:** "when the live file or the archive could not be read".

**Evidence:** `git show 01a51b2e:scripts/questions.sh` (`cmd_next_id`), L1

---

## Claim 9: Slug-test decision ("beside `merge-*`"; "the archive's older `auto-approve-…` slugs do not match, and no judgment entry with an `approve-` slug is older than the rule")

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all headings in the three files at this commit.
**Legibility-target:** for-orchestrator-synthesis

The entries with an `approve-` slug are Q-553 to Q-560, all opened 2026-12-29. The rule dates from 2026-12-28. Q-070, Q-082 and Q-475 start with `auto-approve-`.

**Evidence:** L2, `scripts/questions.sh:959-965`

---

## Claim 10: "The first-option column is printed for the first rows of the class list, up to a count taken before the other routes are added"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all seven printed rows.
**Legibility-target:** for-orchestrator-synthesis

`local judged=${#classes[@]}` comes before the loop that appends routes, and the cell tests `(( i < judged ))` (`scripts/questions.sh:1070-1081`; excerpt ends inside `cmd_counts()`, rest read). In the output, merge, re-dispatch, build go and real choice print a number. Walkthrough, terminal and fyi print `n/a`. `first[…]` is only filled after `[[ "$route" == "${ROUTES[0]}" ]] || continue`, so no `n/a` hides a count.

**Evidence:** `scripts/questions.sh:976-1090`, L2

---

## Claim 11: The table "Every place where text from a questions file could be evaluated", with its reasons and "There is no `eval` and no `sh -c`"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:49-68`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every arithmetic, `-eq`, subscript, regex, printf format, `awk -v`, sed and command-string site in the script on bash 5.2.15; does not establish the behavior of other bash versions.
**Legibility-target:** for-orchestrator-synthesis

- **Subscripts:** an ID holding `[$(touch M)]`, a backquoted command, `]` and both quote marks ran nothing. It was used as `sect[$id]=…`, inside `[[ -n "${sect[$id]-}" ]]`, and in the `[[ … ]] || cut[$id]=…` form (L1).
- **No unsafe place is missing.** These sites are not listed, and all are safe:
  - `(( $? == 1 ))`, `(( ${#max} <= 18 ))`, `(( i < judged ))` and `(( $# ))` see only a status, a length or a counter.
  - The one command string besides awk and sed programs is `trap 'rm -f -- "$MIGRATE_TMP"' EXIT` (`:779`). It is fixed text over a `mktemp` path.
  - `replace_with` runs `"$@"`, whose command word is always the script's own.
- `awk -v id="$id"` in `cmd_counts` is covered by the general awk row. Its ID has already matched `^Q-[0-9]+$`.

**Evidence:** `scripts/questions.sh:159-170, 380-558, 747-832, 927-1090`, L1, L5

---

## Claim 12: "all seven commands … ran the hidden command in 6 of the 588 runs that carried a `LIVE[…]` payload, all of them `next-id` with the payload in the ID. The new script ran it in none, and printed no arithmetic error. The runs with the other payloads ran nothing on either script."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:70`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the author's probe re-run with all six payloads on both scripts; does not cover `init`, or a payload combined across two fields.
**Legibility-target:** for-author

The results reproduce: 1,764 runs per script (588 of them with the two `LIVE[…]` payloads), 6 hits on the old script, all `next-id` with the payload in the ID, and 0 on the new. Arithmetic errors were 36 old, 0 new.

The imprecise part is "all seven commands". The script has eight, and the probe leaves out `init`. That does not weaken the conclusion, because `init` reads no entry text.

**Precise version:** "all commands but `init`, which reads no entry".

**Evidence:** `scripts/questions.sh:1092-1103`, L5

---

## Claim 13a: "Who reads the counter's output or its class names", all rows but the one for decision-log row 99, and "No script reads the output"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:72-85`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers live readers found by `rg 'real choice|questions\.sh counts'`; reviews, closed briefs, cycle records, `docs/roadmap.md`, the idea log and trial T5's description of the digest also hold the words but take no reading from them.
**Legibility-target:** for-orchestrator-synthesis

- No script or hook other than `scripts/questions.sh` itself matched the `counts` search.
- The skill says "paste the output of `~/.claude/scripts/questions.sh counts …`" (`skills/dev-cycle/SKILL.md:1355`).
- Q-446 reads merge entries only. Q-381 and Q-355 are ANSWERED.
- The latest weekly digest ends 2026-12-28 and the first go entry opened 2026-12-29.
- The older cases in `questions-counts.bats` pass unchanged.

**Evidence:** L2, L4, `docs/working/watching.md:404`

---

## Claim 13b: Decision-log row 99's go-back condition "can now be read from the `build go` row's two wait columns"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:80`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the wait columns hold; does not judge whether whole days are fine enough for the owner's comparison.
**Legibility-target:** for-author

The columns cover answered entries only: a wait is added after `[[ "$status" == ANSWERED ]] || continue` (`scripts/questions.sh:1036`; excerpt ends inside `cmd_counts()`, rest read). A brief still waiting shows as `| build go | 1 | 0 | 0 | - | - |` (L6), so the longest current wait is the one the columns cannot show. The wait is also only half of row 99's condition; the saved quota has to come from elsewhere.

**Precise version:** "the wait of answered go questions can now be read …; one still open shows only as Opened minus Answered".

**Evidence:** `scripts/questions.sh:1036-1053`, `docs/decisions/log.md:122`, L6

---

## Claim 14: Replacement wording for watch Q-498, condition 4

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:109-112`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the anchors, the fit with the text left in place, and the count a reader would reach with either script version; does not re-derive the seven older N/M pairs.
**Legibility-target:** for-orchestrator-synthesis

- Both anchor phrases occur in `docs/working/watching.md:404`, and so does "the entry IDs left out of N" in the "When it is read" line.
- The part kept in front still says "column `Opened`", and the part kept behind is the N/M list.
- **New script:** N = re-dispatch + real choice, with nothing taken out. That equals the old rule's count, because the row holds exactly the judgment entries starting `approve-` or `reapprove-`.
- **Older script:** the fallback names the same two prefixes.
- The 2026-12-29 reading (N 12) is unaffected, since its window ends 2026-12-28.

**Evidence:** `docs/working/watching.md:404`, `scripts/questions.sh:959-965`

---

## Claim 15: "Failure-pattern grep: FP-171 (grep: …)"

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:89-90`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list the quoted grep returns; the descriptions of FP-171 and FP-032 are right (FP-032's fix was in the arithmetic-eval skill).
**Legibility-target:** for-author

Leaving out the new FP-227, the quoted pattern returns nine entries, not one: FP-032, 171, 184, 194, 202, 203, 204, 205 and 206. `workflows/research-plan-implement.md:139` defines the value as the "list of FP-NNN IDs that the grep returned". FP-171 and FP-032 are the relevant ones.

**Precise version:** list all nine, or say "relevant of nine".

**Evidence:** L2, `workflows/research-plan-implement.md:139`

---

## Claim 16: Plan and verification figures (93 ok; `--probe` exit 3 and its first line; lint exit 0, 151 files; no enforcement file; about 120 lines)

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:97-104`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named suites, the lint and the probe; does not establish that the tests pass confined, or that the health check passes.
**Legibility-target:** for-orchestrator-synthesis

The suites print `1..93` with 93 ok. The lint reports 151 files and exit 0. The probe exits 3 with the quoted first line. The `enforcement` pattern (`hooks/live-verify-gate.sh:119`) does not match `scripts/questions.sh`.

**Evidence:** L4, `hooks/live-verify-gate.sh:119`

---

## Claim 17: "The health check's result is in the marker commit."

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:105`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch at 7c65e7f9 only; does not say whether the health check passes.
**Legibility-target:** for-orchestrator-synthesis

The branch has one commit over main and no marker commit yet. To verify it, look for the marker commit after the review loop.

**Evidence:** `git log --oneline main..HEAD` (paraphrased — no quote available because the claim is about a commit that does not exist yet)

---

## Claim 18: The `archive` and backslash claim

**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:114`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `### Q-001 a\tb · x` ANSWERED through `archive`, and an OPEN trigger entry through `migrate`; other escape sequences were not run.
**Legibility-target:** for-author

- **Holds:** it prints `✓ archived 1 entry`, the entry stays in `questions.md`, no text is lost, and `check` names the heading as malformed. Old and new behave the same. `migrate` likewise prints `✓ migrated 1 entry` and leaves the entry in place.
- **Imprecise:** "the archive gets nothing". It gets one blank line, from the bare `echo` at the end of `archive_with_entry` (`scripts/questions.sh:607-611`), so each re-run adds another.

**Precise version:** "the archive gets only a blank line".

**Evidence:** `scripts/questions.sh:606-648`, L1, L6

---

## Claim 19: Usage header: the `build go` row, and "`real choice` is every judgment entry no other row holds"

**Location:** `scripts/questions.sh:51-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every value `ask_class` can return and every printed row; the test is by prefix, so any judgment slug starting `reapprove-` counts, with or without the N.
**Legibility-target:** for-orchestrator-synthesis

- For `you: judgment`, the branches are `merge-*`, `stopped-*`/`blocked-*`, `approve-*`/`reapprove-*`, then `else printf 'real choice'` (`scripts/questions.sh:959-965`).
- The other owner routes return walkthrough, terminal and fyi, and the row loop appends exactly those.
- Non-owner routes return nothing and are listed as "Not counted".
- So every class has one row and every entry has one class.

**Evidence:** `scripts/questions.sh:957-965, 1070-1084`, L2, L4

---

## Claim 20: "So a malformed heading's number still counts as used, and naming the heading stays check's job."

**Location:** `scripts/questions.sh:650-653`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** The part that fails is "naming the heading stays check's job", for headings not starting `### Q-`; the rest of the comment (digits only, `$(( ))` running a hidden command, `parse_entries`' ID) is confirmed by L1.
**Legibility-target:** for-author

This is the same fact as Claim 7b. `check` reads only `^### Q-` lines and exits 0 on `#### Q-041 · a-slug`, `  ### Q-041: a slug` and `###  Q-041 · a-slug`, all of which this function counts. A maintainer reading the comment would expect `check` to report every heading counted here.

**Precise version:** "`check` names it if it starts `### Q-`".

**Evidence:** `scripts/questions.sh:470, 650-671`, L1, L7

---

## Claim 21: "grep exits 1 for no heading (the first ID) and 2 for a file it cannot read."

**Location:** `scripts/questions.sh:658`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU grep as installed, with `set -euo pipefail` on, for each of the three files; does not cover other grep implementations.
**Legibility-target:** for-orchestrator-synthesis

- One readable file that matches plus one unreadable file: grep prints the match and exits 2, and the script dies with no ID.
- No match: exit 1, which gives Q-001.
- `(( $? == 1 ))` sits in an `||` list, so `set -e` does not fire. The grep is not in a pipeline, so `pipefail` plays no part.

**Evidence:** `scripts/questions.sh:654-671`, L1

---

## Claim 22: "Past 18 digits bash arithmetic wraps, and could give an ID in use."

**Location:** `scripts/questions.sh:662`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bound's safety (18 nines + 1 is exact); does not question the bound itself.
**Legibility-target:** for-author

Wrapping starts at 2^63, not at the 19th digit: `10#9223372036854775807` is exact, and adding 1 gives `-9223372036854775808`. The old script also answered Q-1000000000000000000 correctly. The bound is therefore safe but conservative. It counts digits as written, so a zero-padded `Q-0000000000000000000041` is refused too, where the old script gave Q-042.

**Precise version:** "Past 18 digits bash arithmetic can wrap".

**Evidence:** `scripts/questions.sh:662-663`, L1

---

## Claim 23: `next-id` never prints an ID a heading in the three files already uses, and answers an ordinary file as before (task item 2; the doc's "In both a printed ID could be one in use, so it prints none")

**Location:** `scripts/questions.sh:654-671`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headings whose text begins with the ID, in all three files; does not cover an ID that is not the start of a `#` heading (`### **Q-041**`, `###Q-041`, `> ### Q-041`, `- ### Q-041`, indented 4 spaces, lower-case `q-`, underlined), where old and new both print Q-004 and would later reach 041.
**Legibility-target:** for-orchestrator-synthesis

Old and new give the same answer for:
- zero-padded 021 and 009, and no entries at all
- `watching.md` absent, a directory, a dangling link or a FIFO
- CRLF lines, a NUL byte, invalid UTF-8, and no final newline
- a missing archive (the same refusal)

**Evidence:** L1, L2

---

## Claim 24: "The first is the brief's reproduction: bash arithmetic runs the subscript. The others gave an arithmetic error or a wrong ID."

**Location:** `test/questions-doc.bats:241-242`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** The part that fails is "the others", for the fourth heading, `### Q-041 · `; the first three behave as described, and the test as a whole does fail on the old script for the stated reason.
**Legibility-target:** for-author

On the old script `### Q-041 · ` (no slug) gives Q-042, exit 0 and no error, which is the right answer. Its text contains the full ` · ` separator, so `parse_entries` already took `Q-041` as the ID. That case pins behavior that already worked. The author's own malformed-heading script covers this heading, but the research doc's table does not list it. A small aside: the brief's heading uses `Q-001`, not `Q-041`.

**Precise version:** "The next two gave an arithmetic error and a wrong ID; the last already worked."

**Evidence:** `test/questions-doc.bats:234-251`, L1, L3

---

## Claim 25: The other new comments and names in `test/questions-doc.bats` ("check still names each of them as malformed"; "a heading the entry readers skip, in each of the three files"; "2^64 wraps to 0 … would print Q-001, in use here"; the Q-001 test)

**Location:** `test/questions-doc.bats:229-286`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four headings `check` is asserted on and all five skipped headings; the comment at `:260` names three shapes and does not mention the fifth heading's two blanks.
**Legibility-target:** for-orchestrator-synthesis

On the old script:
- Test 3 fails with "ran the command in".
- Test 4 fails with Q-004. Each of its five headings, run alone, gave Q-004.
- Test 5 fails with `0 Q-001`. Its second half would fail too, since an unreadable archive gave Q-004.
- The Q-001 test passes, as the research doc says.

**Evidence:** L1, L3

---

## Claim 26: Comments and name of the new `counts` test (waits 1, 1 and 4; 8 opened, 8 answered; prefix only at the start and only on judgment entries; numbers move to real choice)

**Location:** `test/scripts/questions-counts.bats:246-279`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture's arithmetic and the failure on the old script, which stops at the first `build go` assertion, so the later ones were not reached there.
**Legibility-target:** for-orchestrator-synthesis

The old script prints `real choice | 6 | 5 | 3 | 1 | 4` and no `build go` row, so the test fails for the stated reason. The 8 answered are Q-030 to Q-036 plus setup's Q-013, which the fixture's first `git add -A` commits. Q-011 is undated.

**Evidence:** `test/scripts/questions-counts.bats:22-56, 246-279`, L3, L4

---

## Claim 27: Commit message of 7c65e7f9

**Location:** commit 7c65e7f9
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both behavior paragraphs and the size line; "every heading that starts with an ID" carries the limits in Claim 7a.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat main...HEAD` gives 22+7 (script), 59 and 35 (tests), which is 123. The reason for using leading digits is in the research doc, though part of that reason is Claim 7b.

**Evidence:** L2, L1

---

## Claims Requiring Attention

### Incorrect
- **Claim 7b** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:43`): `check` does not name `####`, indented or two-blank headings, and exits 0 on them. Narrow the sentence to headings starting `### Q-`.
- **Claim 20** (`scripts/questions.sh:650-653`): same fact in the code comment. Narrow it the same way.
- **Claim 24** (`test/questions-doc.bats:242`): `### Q-041 · ` gave the right ID on the old script. Say the last case already worked.

### Stale
- None.

### Mostly Accurate
- **Claim 8** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:44`, `:91`): true for the live file and the archive. With `watching.md` unreadable, the old script printed no ID and exited 2.
- **Claim 12** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:70`): "all seven commands" should be "all but `init`"; there are eight.
- **Claim 13b** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:80`): the wait columns leave out go questions still open.
- **Claim 15** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:89`): the quoted grep returns nine entries, not one.
- **Claim 18** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:114`): the archive gets a blank line, not nothing.
- **Claim 22** (`scripts/questions.sh:662`): "wraps" should be "can wrap".

### Unverifiable
- **Claim 17** (`docs/working/research-2026-12-29-questions-script-two-fixes.md:105`): needs the marker commit, which does not exist yet.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a complete code-fact-check report, in the skill's format, returned as your final message (not written to a file)."
- Answered: all eight items on the task's list, with both script versions executed.
- Out of scope: the health check was not run; the seven older N/M pairs in Q-498 were not re-derived; code quality was not judged. No tracked file was edited, and no probe is still running.
- Escalate: Claims 7b and 20 need more than a wording check. The doc's case for not refusing rests partly on `check` reporting the heading, and for the headings `next-id` newly counts nothing reports it. The author can narrow the two sentences, or widen `check`, which this brief does not ask for and which could be named under "For the dev cycle".
