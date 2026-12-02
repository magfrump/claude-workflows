Commit: a5b40578

# Code Fact-Check Report

**Repository:** claude-workflows (branch feat/dev-cycle-one-decision-entries, worktree /workspace/.worktrees/wt-2026-11-26-dev-cycle-one-decision-entries)
**Replication:** k=1 (loop pass, decision 031)
**Scope:** `git diff c6c5f843..HEAD -- skills test docs/working` (HEAD a5b40578; commits 983413a8 and 9e9dba9f: `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md`)
**Checked:** 2026-12-02
**Total claims checked:** 16
**Summary:** 14 verified, 1 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Hallucination pattern log read (`docs/reviews/hallucination-patterns.md`, 10 entries). No claim here matches a logged pattern; the nearest, "`build-loop.sh --check-answer` claimed ... but the option is `scripts/dev-cycle.sh`'s", does not recur: the range names `--check-answer` without a script and `approval()` correctly in `scripts/build-loop.sh`, and the executed probe below ran `scripts/dev-cycle.sh --check-answer`.

---

## Claim 1: "The owner answered [2], amended ... the loop's pick stays a default, with no separate pick entry and no reader across steps 3, 6 and 8, but when a loop made a small bundled choice the merge entry spells out the alternative as its own option, `[4] merge with <alternative>`, and `[1] merge` still accepts the pick in one answer."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrase of Q-391's answer line (its recorded "Reading") in `docs/working/questions-archive.md` at 47cabb98; does not establish that the owner's own words ("more often") mean [4] only when the pick "needs the owner by the Rules' test", which is the loop's narrowing.
**Legibility-target:** for-orchestrator-synthesis

The archive at 47cabb98, under `### Q-391 · blocked-2026-11-26-dev-cycle-one-decision-entries-1`, holds: `Q-391: [2], amended. Owner, verbatim: "... I'd like to see the specific alternative written like as a 4: merge with (alternate phrasing) more often. ..." Reading: the loop's pick stays a default (no separate pick entry, no reader across steps 3, 6 and 8), but when a loop made a small bundled choice, the merge entry spells out the alternative as its own option, e.g. [4] merge with <the alternative, written out>; [1] merge still accepts the pick in one answer.` The research line restates the Reading nearly word for word. The condition at `skills/dev-cycle/SKILL.md:912` ("if it needs the owner by the Rules' test") is the loop's own reading of "more often" (paraphrased — no quote available because this compares two texts' intent, not code).

**Evidence:** `git show 47cabb98:docs/working/questions-archive.md` (`### Q-391`), `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:46`

---

## Claim 2: "`--check-answer` reads `[4]` as `unrecognized`, and `approval()` in `scripts/build-loop.sh` merges only on `keep` (option 1) for the one TIP in the heading."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers OPTION_AWK's reading of `[4]`-led and bare-`4` text and `approval()`'s keep-plus-exact-heading test; does not establish `--merge`'s other refusals after approval.
**Legibility-target:** for-orchestrator-synthesis

OPTION_AWK maps only `[1]`-`[3]` or a leading `1|2|3|keep|drop|done`:

```awk
# scripts/lib/dev-cycle-read.sh:1157-1162
  if (substr(s, 1, 3) == "[1]") return "keep"
  if (substr(s, 1, 3) == "[2]") return "drop"
  if (substr(s, 1, 3) == "[3]") return "done"
  if (!match(s, /^(1|2|3|keep|drop|done)/)) return "unrecognized"
```
(excerpt ends :1162; enclosing option() continues to :1169 — read)

`approval()` accepts only `"keep $1"` and then requires `[[ "$ANSWER_HEADING" == "$1 · $s" ]]`, `s` being `merge-`/`merge-gate-` plus `${VERDICT[stem]}-${VERDICT[tip]:0:12}` (`scripts/build-loop.sh:1766-1782`). Executed: the probe below prints `unrecognized` for `Q-500: [4] merge with B`, `**Answer:** **[4]** merge with C` and `- Q-503: 4`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1156-1170`, `scripts/build-loop.sh:1759-1782`, docs/reviews/execution-logs/code-fact-check-one-decision-pass7-check-answer.txt (command `timeout 60 bash scripts/dev-cycle.sh --check-answer Q-500 Q-501 Q-502 Q-503`, cwd a scratch git repo recorded in the log, exit 0, 2026-12-02T06:14Z)

---

## Claim 3: "`--check-answer` prints only `unrecognized Q-NNN` (and `from PATH:LINE` for an answers file) for a [4], so the cycle reads that answer line itself at main's commit (D8 holds: still main's, never a working tree)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two printed forms for a [4] (an answered entry's own line: no suffix; an open entry answered by an answers file: ` from PATH:LINE`); does not establish the conflict cases, which print a `skip` instead (an answered entry's [4] against a file's `keep`), nor which line is printed when several file lines all read `unrecognized` (the first, so a second differing [4] text is not shown).
**Legibility-target:** for-orchestrator-synthesis

`check_answer` ends:

```bash
# scripts/lib/dev-cycle-read.sh:1379-1382
  if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]; then echo "skip $a: its entry in $where reads $hit but $src reads $fr"; return; fi
  ANSWER_HEADING="$head"
  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi
}
```

Executed output: `unrecognized Q-500` (answered entry, `Q-500: [4] merge with B`), `unrecognized Q-501 from docs/human-author/answers-12-01-26.txt:1` (open entry, answers file `Q-501: [4] merge with ALT2`). Both sources are read from `git cat-file blob "$MAIN_SHA:$f"` (`:1337`) and `main_file` (`:1281`), main's commit.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1324-1382`, docs/reviews/execution-logs/code-fact-check-one-decision-pass7-check-answer.txt

---

## Claim 4: "a change to gate code (GATE_CODE in `scripts/lib/dev-cycle-read.sh`, whose merge takes a `merge-gate-` entry)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:50`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers GATE_CODE's location, its match of `scripts/build-loop.sh` and `scripts/lib/`, and the `merge-gate-` heading rule; does not establish anything about enforcement-file status (correctly no longer claimed).
**Legibility-target:** for-orchestrator-synthesis

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'` (`scripts/lib/dev-cycle-read.sh:1052`); its floor reason reads `"the gate's own code, which lands only through a merge-gate- review entry"` (`:1108`); `approval()` sets `s="merge-gate-"` when `VERDICT[gate]` is set (`scripts/build-loop.sh:1768`), and `[[ ! "${lps[$i]}" =~ $GATE_CODE ]] || gc=1` (`:1733`). The research doc holds no "enforcement" wording (grep: no match), as 9e9dba9f's message says.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1044-1052`, `:1108`, `scripts/build-loop.sh:1733`, `:1766-1768`

---

## Claim 5: "`skills/dev-cycle/SKILL.md` goes from 1250 lines (main at 47cabb98) to 1282: net +32 after dispatch 4 ... took it to +32, 2 over the 30-line aim: the 21-line Rules bullet ..."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:77`
**Type:** Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the base and HEAD line counts and the Rules bullet's length; does not establish the "three riders (+5)" split.
**Legibility-target:** for-author

`git show 47cabb98:skills/dev-cycle/SKILL.md | wc -l` → 1250 (main today also 1250); at 983413a8 → 1282; at HEAD `wc -l skills/dev-cycle/SKILL.md` → 1283. 9e9dba9f added one line (`skills/dev-cycle/SKILL.md | 11 ++++++-----`, 6 in, 5 out), so the doc should read 1283, net +33, 3 over the aim. The Rules bullet is 21 lines (`skills/dev-cycle/SKILL.md:110-130`), as stated (paraphrased — no quote available because these are counts from commands run in the worktree, not code text).

**Evidence:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:77`, `skills/dev-cycle/SKILL.md:110-130`; counts run in the worktree 2026-12-02T06:12Z (`git show REV:skills/dev-cycle/SKILL.md | wc -l` for 47cabb98, c6c5f843, 983413a8; `git diff 983413a8 9e9dba9f --stat`)

---

## Claim 6: "`docs/dev-cycle.md`, the policy paragraph: "the orchestrator files one merge entry ... holding `--check`'s output, and merges only on your `[1] merge`" stays true but is now incomplete"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted paragraph's presence and the "incomplete" note; does not establish that `docs/dev-cycle.md` is updated (it is not, and the doc says it is the cycle's to do).
**Legibility-target:** for-orchestrator-synthesis

`docs/dev-cycle.md:28` reads `orchestrator files one merge entry (\`merge-STEM-SHA12\`, or \`merge-gate-STEM-SHA12\` when` and `:30` `your \`[1] merge\`.`; it says nothing of a [4] (grep `\[4\]`: no match).

**Evidence:** `docs/dev-cycle.md:28-30`

---

## Claim 7: "A gate unit could let `--approved` read a merge entry's `[4]` ... It changes `approval()` in `scripts/build-loop.sh` and `ANSWER_AWK`'s option rule (gate code)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:117`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the named pieces live and that both are gate code; does not establish the proposed unit's design.
**Legibility-target:** for-orchestrator-synthesis

The lib's comment names the option rule as ANSWER_AWK's: `# OPTION_AWK is the option rule alone (the leading-token reading above), which # ANSWER_AWK starts with` (`scripts/lib/dev-cycle-read.sh:1152-1153`); `ANSWER_AWK="$OPTION_AWK"'` (`:1173`). Both files match GATE_CODE (Claim 4).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1152-1173`, `scripts/build-loop.sh:1766`

---

## Claim 8: "Options **[1] merge**, **[2] drop**, **[3] changes needed** (the answer's note goes back to the loop), and [4] for a loop's pick (below)."

**Location:** `skills/dev-cycle/SKILL.md:898-899`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that "(below)" resolves to the ready-with-body bullet that defines [4]; does not establish anything about the outcome rules (Claims 10-14).
**Legibility-target:** for-orchestrator-synthesis

The bullet "below" says `offers the loop's strongest other option written out as **[4] merge with ALT** (others named below the table)` (`skills/dev-cycle/SKILL.md:912-913`).

**Evidence:** `skills/dev-cycle/SKILL.md:886-901`, `:906-916`

---

## Claim 9: "its pick a default, never its own entry (Q-391): an owner answer the Rules name that settles it is applied ...; else it stands, named on the `7.` line. A review brief's merge entry names the pick in [1]'s cell and, if it needs the owner by the Rules' test, offers ... **[4] merge with ALT**"

**Location:** `skills/dev-cycle/SKILL.md:908-913`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the Rules bullet it cites (the owner-answer sources, the "needs the owner" test, the pick on the `7.` line); does not establish the Q-391 narrowing (Claim 1).
**Legibility-target:** for-orchestrator-synthesis

The Rules bullet says `a loop's pick goes on the \`7.\` line (step 7). An item needs the owner when acting on it would change what is theirs` (`skills/dev-cycle/SKILL.md:123-124`) and names the applicable answer sources (`:125-128`). The bullet's words are unchanged by the rewrap (whitespace-normalised old and new text compare equal; paraphrased — no quote available because the check was a `cmp` of two normalised extracts of the diff, scratch only).

**Evidence:** `skills/dev-cycle/SKILL.md:110-130`, `:906-916`

---

## Claim 10: "`unrecognized`: read the answer line itself at main's commit (the entry's, or the PATH:LINE printed)"

**Location:** `skills/dev-cycle/SKILL.md:988-989`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `--check-answer` prints a PATH:LINE exactly when an answers-file line is the answer and nothing for an entry's own, so the two cases are told apart; does not establish that the cycle locates the entry's own line the way ANSWER_AWK does (the first `Q-NNN:`/`- Q-NNN:`/`**Answer`-labelled line outside fences after the `**Needs:**` header, `scripts/lib/dev-cycle-read.sh:1192-1206`), since the skill does not restate that rule here, nor the case of an ANSWERED entry with no answer line (also printed `unrecognized`, nothing to read).
**Legibility-target:** for-orchestrator-synthesis

Executed: `unrecognized Q-500` for the entry's own `Q-500: [4] merge with B`; `unrecognized Q-501 from docs/human-author/answers-12-01-26.txt:1` for an answers-file line (Claim 3's code). The entry's line is reachable on main by its heading (`### Q-NNN`), which step 7 already uses to find merge entries (`skills/dev-cycle/SKILL.md:820-821`); the lib's rule for which line counts is in its comment: `The answer is the first line in the entry, outside fences, that starts, after an optional "- ", with "Q-NNN:" or a bold "**Answer:", "**Answer (" or "**Answered" label` (`scripts/lib/dev-cycle-read.sh:1136-1138`), and is restated in the research doc (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:25`).

**Evidence:** `skills/dev-cycle/SKILL.md:961-976`, `:984-994`, `scripts/lib/dev-cycle-read.sh:1117-1213`, `:1324-1382`, docs/reviews/execution-logs/code-fact-check-one-decision-pass7-check-answer.txt

---

## Claim 11: "one starting `[4]` where offered re-dispatches as `done`, [4]'s ALT its note"

**Location:** `skills/dev-cycle/SKILL.md:989-990`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that a [4] answer recorded `Q-NNN=redispatch` reaches step 10 by the same route as `done`, with the answer carried to the loop as a note; does not establish handling of answers that mean [4] but do not start with `[4]` (`4`, `4 merge with X`, `**[4]**`): for options 1-3 the option rule accepts a bare digit and strips leading `*`, but this sentence names only `[4]`, so a bare `4` goes to the record and the final message.
**Legibility-target:** for-orchestrator-synthesis

`done` re-dispatches (`\`done\` re-dispatches it, naming the ID`, `skills/dev-cycle/SKILL.md:988`). Step 7's opening: `once every such ID is on its \`Applied:\` line, the last one applied asked for a re-dispatch (its item reads \`Q-NNN=redispatch\`, below), the brief is still open and no subagent of this session runs it, step 10 re-dispatches it` (`:821-825`). Step 10 adds for a send-back `"Answered for you: Q-NNN, ..., read from the default branch's questions files.", the \`Applied:\` IDs for TIP, its merge entry's included, whose answer carries a note for the loop` (`:1237-1240`), which is how ALT reaches the loop.

**Evidence:** `skills/dev-cycle/SKILL.md:814-829`, `:984-999`, `:1208-1256`

---

## Claim 12: "(`--approved` reads only [1], for one tip: the new tip gets its own merge entry)"

**Location:** `skills/dev-cycle/SKILL.md:990-991`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `approval()`'s option and heading test and step 7's per-tip merge-entry heading; does not establish what happens when the re-dispatched loop ends with no new commit (step 7's opening routes that as a re-dispatch, not a merge entry).
**Legibility-target:** for-orchestrator-synthesis

`approval()`: `"keep $1") ;;` is the only accepting case, then `[[ "$ANSWER_HEADING" == "$1 · $s" ]]` with `s+="${VERDICT[stem]}-${VERDICT[tip]:0:12}"` (`scripts/build-loop.sh:1769-1781`). A merge entry's heading is `### Q-NNN · merge-STEM-SHA12` (SHA12: TIP's first 12 hex digits) (`skills/dev-cycle/SKILL.md:887`), so a new tip needs a new entry.

**Evidence:** `scripts/build-loop.sh:1759-1782`, `skills/dev-cycle/SKILL.md:886-891`

---

## Claim 13: "An answer the user gave in session is read here once step 9 has landed it (as `--answered`), so it merges in the next iteration, like one they committed."

**Location:** `skills/dev-cycle/SKILL.md:992-994`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the timing (a session answer is read next iteration, by the same outcomes as a committed one); does not establish "merges" for any answer but [1]; the same wording recurs at `:1269` (`a merge entry's marked "merge approved in session: merges next iteration"`) and `:1279` (`step 7 merges it next`).
**Legibility-target:** for-author

The sentence is unchanged context, but it now closes the bullet whose new clause routes [4] to a re-dispatch (`:989-991`); `drop` and `done` already did not merge. A [4] label begins with "merge" (`**[4] merge with ALT**`, `:913`), and step 9 translates a label to its number (`Write each as \`Q-NNN: [N]\`, N the number of that option in the entry's table`, `:1171`), so a session "Q-NNN merge with B" lands as `[4]`, is re-dispatched, and the final message's "merge approved in session: merges next iteration" mislabels it. Precise version: "so it is acted on in the next iteration" (and mark only a [1] as "merge approved").

**Evidence:** `skills/dev-cycle/SKILL.md:984-994`, `:1163-1172`, `:1265-1270`, `:1276-1280`

---

## Claim 14: "ACTION being `redispatch`, `merged`, `drop` or `noted` (`unrecognized`, but a [4] answer's `redispatch`)"

**Location:** `skills/dev-cycle/SKILL.md:996-998`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency of the Applied mapping with step 7's opening and step 10; does not establish how a later merge entry for the new tip is told apart from the [4]-answered one (it has a new heading and ID, Claim 12).
**Legibility-target:** for-orchestrator-synthesis

Step 7's opening re-dispatches when `the last one applied asked for a re-dispatch (its item reads \`Q-NNN=redispatch\`, below)` (`skills/dev-cycle/SKILL.md:822-823`), and step 10 fills slots with `briefs step 7 sends back first` (`:1226-1227`). A [4] item written `Q-NNN=redispatch` therefore takes the existing route; once applied it is excluded from the next `--check-answer` call (`less those on its \`Applied:\` line`, `:963`).

**Evidence:** `skills/dev-cycle/SKILL.md:814-829`, `:961-963`, `:996-999`, `:1222-1227`

---

## Claim 15: The range removes the pick entry and its `apply Q-NNN, STEM's pick` item, with its step 3, 6, 7 and 8 exceptions (983413a8 subject and research `:46`: "The `apply Q-NNN, STEM's pick` item, its answer reading and its step 3, 6 and 8 exceptions are gone.")

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:46`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `skills/` and `test/` mention of the pick item, its title and any "only [1]-[3]" wording for merge entries; does not establish `docs/dev-cycle.md` (Claim 6) or the research doc's "History" bullet, which keeps the old text on purpose.
**Legibility-target:** for-orchestrator-synthesis

`grep -rn "STEM's pick\|apply Q-NNN" skills test docs/dev-cycle.md workflows` → only the test's negative pin `! grep -nF "STEM's pick" "$K"` (`test/scripts/build-loop-orchestrator.bats:534`). In the skill, `[3]` appears at `:898` (merge options, now with [4] beside them), `:981` (blocked entry: "a loop's options may run past [3]") and `:1219` (policy entry), none limiting a merge entry to three options; `:966` ("a merge entry answered "merge" included: its options are answered by number") still holds, since [4] is answered by number (paraphrased — no quote available because this is a whole-file grep result).

**Evidence:** `skills/dev-cycle/SKILL.md:898-899`, `:964-966`, `:981`, `:1219`, `test/scripts/build-loop-orchestrator.bats:534`

---

## Claim 16: The test case pins the new step 7 sentences and the removal (`test/scripts/build-loop-orchestrator.bats`, "one decision" case)

**Location:** `test/scripts/build-loop-orchestrator.bats:507-538`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this case passing at a5b40578 and its pins matching the skill text; does not establish the rest of the suite or other suites reading the skill (not run), nor any behaviour beyond wording (the pins are substring checks).
**Legibility-target:** for-orchestrator-synthesis

Command `timeout 600 bats test/scripts/build-loop-orchestrator.bats -f 'one decision'`, cwd the worktree, exit 0, 2026-12-02T06:13:56Z: `ok 1 SKILL.md files one decision per owner entry, answerable from one screen, and carries the three riders (brief 2026-11-26-dev-cycle-one-decision-entries)`. The new pins (`:530-533`) are substrings of `skills/dev-cycle/SKILL.md:899`, `:908-913`, `:988-991` and `:998`; `! grep -nF "STEM's pick" "$K" || return 1` (`:534`) holds by Claim 15.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:507-538`, docs/reviews/execution-logs/code-fact-check-one-decision-pass7-bats.txt

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- **Claim 5** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:77`): 9e9dba9f added a line; the skill is 1283 lines, net +33, 3 over the 30-line aim, not 1282 / +32 / 2 over.

### Mostly Accurate
- **Claim 13** (`skills/dev-cycle/SKILL.md:992-994`, also `:1269`, `:1279`): a session answer to a merge entry "merges in the next iteration" only for [1]; a [4] (whose label also starts "merge") is re-dispatched, and the final message would mark it "merge approved in session". Say "is acted on in the next iteration" and mark only [1] as merge approved.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved at docs/reviews/code-fact-check-report-one-decision-pass7.md in the worktree, in the code-fact-check skill's format, first line `Commit: a5b40578`, header `**Replication:** k=1 (loop pass, decision 031)`.
- Answered: yes; all six listed claim areas checked, four claims in executed mode (a `--check-answer` probe in a scratch repo, the pinned bats case, line counts).
- Out of scope: commits before c6c5f843 (context only); commit messages (not in the pathspec scope, read only for context); the rest of the orchestrator suite and other suites reading the skill (not run).
- Escalate: Claim 13 (session-answer wording says "merges" for a [4]); Claim 11's scope residue: step 7 acts only on an answer "starting `[4]`", so a bare `4` (which the option rule would accept for 1-3) is only noted — a design call for the author, not a fact error.
- Decisions I made: treated Claim 13's unchanged sentence as in scope because it closes the bullet the range edited and [4] newly reaches it; verdicted Claim 10 Verified on what `--check-answer` prints, with the skill's not restating ANSWER_AWK's line rule left in its Scope residue.
