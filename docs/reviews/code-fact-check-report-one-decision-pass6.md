Commit: 983413a8

# Code Fact-Check Report

**Repository:** claude-workflows (branch feat/dev-cycle-one-decision-entries, worktree /workspace/.worktrees/wt-2026-11-26-dev-cycle-one-decision-entries)
**Replication:** k=1 (loop pass, decision 031)
**Scope:** `git diff c6c5f843..HEAD` (commit 983413a8: `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md`), plus its commit message
**Checked:** 2026-12-02
**Total claims checked:** 15
**Summary:** 12 verified, 1 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Hallucination pattern log read (`docs/reviews/hallucination-patterns.md`). No claim here matches a logged pattern; the closest, "`build-loop.sh --check-answer` claimed ... but the option is `scripts/dev-cycle.sh`'s", does not recur: the diff names `--check-answer` without a script, and `approval()` correctly in `scripts/build-loop.sh`.

---

## Claim 1: "The owner answered [2], amended ... the loop's pick stays a default, with no separate pick entry and no reader across steps 3, 6 and 8, but when a loop made a small bundled choice the merge entry spells out the alternative as its own option, `[4] merge with <alternative>`, and `[1] merge` still accepts the pick in one answer."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrase of Q-391's answer line in `docs/working/questions-archive.md` at 47cabb98; does not establish that the owner's amended words ("more often") mean [4] only when the pick "needs the owner by the Rules' test", which is the loop's narrowing.
**Legibility-target:** for-orchestrator-synthesis

The archive at 47cabb98 holds, under `### Q-391`: `Q-391: [2], amended. ... Reading: the loop's pick stays a default (no separate pick entry, no reader across steps 3, 6 and 8), but when a loop made a small bundled choice, the merge entry spells out the alternative as its own option, e.g. [4] merge with <the alternative, written out>; [1] merge still accepts the pick in one answer.` The research line matches it nearly word for word. The owner's verbatim words ask for the alternative "more often"; the skill's condition "if it needs the owner by the Rules' test" (`skills/dev-cycle/SKILL.md:912`) is the loop's own reading (paraphrased — no quote available because this compares two texts' intent, not code).

**Evidence:** `git show 47cabb98:docs/working/questions-archive.md` (`### Q-391`), `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:46`

---

## Claim 2: "`--check-answer` reads `[4]` as `unrecognized`, and `approval()` in `scripts/build-loop.sh` merges only on `keep` (option 1) for the one TIP in the heading."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers OPTION_AWK's reading of `[4]`-led text and `approval()`'s keep-plus-exact-heading test; does not establish how the orchestrator tells a `[4]` answer from other prose (see Claim 12b).
**Legibility-target:** for-orchestrator-synthesis

OPTION_AWK only maps `[1]`-`[3]` or a leading `1|2|3|keep|drop|done`:

```awk
# scripts/lib/dev-cycle-read.sh:1157-1162
function option(span,   s, w, r, t) {
  s = tolower(span); sub(/^[ \t*]+/, "", s)
  if (substr(s, 1, 3) == "[1]") return "keep"
  if (substr(s, 1, 3) == "[2]") return "drop"
  if (substr(s, 1, 3) == "[3]") return "done"
  if (!match(s, /^(1|2|3|keep|drop|done)/)) return "unrecognized"
```
(excerpt ends :1162; enclosing option() continues to :1170 — read)

`approval()` accepts only `keep` and then requires the exact heading:

```bash
# scripts/build-loop.sh:1773-1782
  case "$r" in
    "keep $1") ;;
    ...
    *) MERGE_WHY="$1 does not approve this merge: its answer on the default branch is not read as an option ([1], 1 or keep approve)"; return 1 ;;
  esac
  [[ "$ANSWER_HEADING" == "$1 · $s" ]] \
```
with `s+="${VERDICT[stem]}-${VERDICT[tip]:0:12}"` (`scripts/build-loop.sh:1768`). Executed: OPTION_AWK extracted from `scripts/lib/dev-cycle-read.sh:1156-1171` and run on five strings; `[4] merge with ALT`, `4` and `4 merge` print `unrecognized`, `[1] merge` prints `keep`, `[3] redo` prints `done`. Command: `env LC_ALL=C awk -v s="$s" -f option.awk -f begin.awk` per string, cwd the worktree, exit 0, 2026-12-02T06:07:49Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1156-1171`, `scripts/build-loop.sh:1759-1785`, docs/reviews/execution-logs/one-decision-pass6-option-awk.txt

---

## Claim 3: "[4] approves this merge and files ALT as a follow-up agent item: needs `--approved` to accept [4], a change to gate code (GATE_CODE, an enforcement file needing a live-verify trailer and pre-mortem), outside this brief's scope (the skill)."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:50`
**Type:** Architectural / Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the clause "an enforcement file needing a live-verify trailer and pre-mortem"; the rest (gate code under GATE_CODE, outside the brief's scope) holds, and the option's pruning stands on scope alone.
**Legibility-target:** for-author

`scripts/build-loop.sh` is gate code by GATE_CODE (`skills/dev-cycle/SKILL.md:891`: `` `^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/` ``), but it is not an enforcement file. The live-verify gate's set is:

```bash
# hooks/live-verify-gate.sh:83
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
```

and decision log row 61 ties the pre-mortem to that set: "A plan that changes an enforcement file (`hooks/live-verify-gate.sh`'s set) requires the pre-mortem" (`docs/decisions/log.md:84`). A change to `approval()` or OPTION_AWK needs neither a `Live-verified:` trailer nor the bypass-family pre-mortem; it needs a `merge-gate-` entry. Fix: drop "an enforcement file needing a live-verify trailer and pre-mortem", or say "gate code, reviewed under a `merge-gate-` entry".

**Evidence:** `hooks/live-verify-gate.sh:80-92`, `docs/decisions/log.md:84`, `skills/dev-cycle/SKILL.md:886-891`

---

## Claim 4: "`skills/dev-cycle/SKILL.md` goes from 1250 lines (main at 47cabb98) to 1282: net +32 after dispatch 4 (+37 at dispatch 3's pass 5 ...)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:77`; commit 983413a8 message ("Skill net growth +32 against the 30 aim")
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three line counts and the net figures; does not establish the per-part attribution (Claim 5).
**Legibility-target:** for-orchestrator-synthesis

`wc -l` gives 1282 at HEAD, 1250 at 47cabb98, 1287 at c6c5f843 (dispatch 3's tip merged with main); `git diff --numstat 47cabb98 HEAD` gives `55 23`, net +32. Command in the captured log, cwd the worktree, 2026-12-02T06:08:53Z, exit 1 (from the final `grep -c` finding 0 matches, the expected result for Claim 9; every count printed).

**Evidence:** docs/reviews/execution-logs/one-decision-pass6-counts.txt

---

## Claim 5: "the 21-line Rules bullet and the three riders (+5) are most of it"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the Rules bullet's length (exact) and the riders' +5 as an estimate; the step 6 rider shares a hunk with the bundling removal, so its share of +5 cannot be split exactly.
**Legibility-target:** for-orchestrator-synthesis

The bullet runs from `- **One decision per entry**` at `skills/dev-cycle/SKILL.md:116` to `reason, a quote keeping its PATH:LINE.` at `:136`, 21 lines, all added. Per-hunk net growth against 47cabb98 is +21, +2 (step 0.1 rider), +1, +1, -1 (step 6: bundling sentence removed and the closed-friction rider added), +1, +3, 0, +2, +2 (step 8 rider), 0 (paraphrased — no quote available because these are counts computed from the diff's hunks, not a code snippet). Two riders give +4; the step 6 rider's added text, "and one whose own text calls its friction closed (fixed another way, nothing open), the `6.` line giving that reason and the commit or entry that closed it" (`:796-798`), is about a line and a half, so +5 is a fair estimate. 21 + 5 = 26 of 32 is "most of it".

**Evidence:** `skills/dev-cycle/SKILL.md:116-136`, `skills/dev-cycle/SKILL.md:794-798`, `skills/dev-cycle/SKILL.md:1052-1053`, `skills/dev-cycle/SKILL.md:308-311`

---

## Claim 6: "`docs/dev-cycle.md`, the policy paragraph: 'the orchestrator files one merge entry ... holding `--check`'s output, and merges only on your `[1] merge`' stays true but is now incomplete: a merge entry ... may offer a fourth option, `[4] merge with ALT`, which sends the branch back to its loop to switch to ALT, and the changed tip gets its own merge entry."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:112`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted sentence's presence in `docs/dev-cycle.md` and the description of [4] against step 7; does not establish whether the doc must change in this unit (Undocumented-is-broken is a review call).
**Legibility-target:** for-orchestrator-synthesis

`docs/dev-cycle.md:27-30`: "Under `review`, the orchestrator files one merge entry (`merge-STEM-SHA12`, or `merge-gate-STEM-SHA12` when the change touches the gate's own code) holding `--check`'s output, and merges only on your `[1] merge`." Step 7's [4] route matches the description: "`done` re-dispatches it, naming the ID, as does an answer starting `[4]` where offered, [4]'s ALT its note (`--approved` reads only [1], for one tip: the new tip gets its own merge entry)" (`skills/dev-cycle/SKILL.md:988-990`).

**Evidence:** `docs/dev-cycle.md:27-34`, `skills/dev-cycle/SKILL.md:988-990`

---

## Claim 7: "A gate unit could let `--approved` read a merge entry's `[4]` ... It changes `approval()` in `scripts/build-loop.sh` and `ANSWER_AWK`'s option rule (gate code)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:116`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two places named and their being gate code; does not establish the unit's full blast radius: the option rule lives in OPTION_AWK, which the answers-file reader shares, so changing it changes answers-file reading too.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1152-1154`: "OPTION_AWK is the option rule alone ..., which ANSWER_AWK starts with and ANSWERS_FILE_AWK (an owner's answers file) shares", and `ANSWER_AWK="$OPTION_AWK"'` (`:1173`). Both files match GATE_CODE (`^scripts/(build-loop|...)\.sh$|^scripts/lib/`, `skills/dev-cycle/SKILL.md:891`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1152-1173`, `scripts/build-loop.sh:1766-1785`

---

## Claim 8: "a loop's pick goes on the `7.` line (step 7)" (Rules, "One decision per entry")

**Location:** `skills/dev-cycle/SKILL.md:123`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's ready paragraph naming the pick on the `7.` line; does not establish where the record's `7.` line sits relative to a self-merge's `merged` line (both are record lines).
**Legibility-target:** for-orchestrator-synthesis

Step 7: "an owner answer the Rules name that settles it is applied, one line of the merge entry or record quoting it with its PATH:LINE; else it stands, named on the `7.` line" (`skills/dev-cycle/SKILL.md:909-911`).

**Evidence:** `skills/dev-cycle/SKILL.md:116-136`, `skills/dev-cycle/SKILL.md:906-916`

---

## Claim 9: "drop the separate pick entry and its `apply Q-NNN, STEM's pick` reader with its step 3, 6 and 8 exceptions"

**Location:** commit 983413a8 message; `skills/dev-cycle/SKILL.md:625-626` (step 3), `:774-775` (step 6), `:961-963` (step 7), `:1009-1010` (step 8)
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every literal reference and the four sentences that depended on it; does not establish that no other file (outside the skill, test and research doc) still describes the pick entry, beyond the grep of `test/`, `skills/`, `workflows/` and `docs/dev-cycle.md`.
**Legibility-target:** for-orchestrator-synthesis

`grep -c "STEM's pick\|apply Q-NNN" skills/dev-cycle/SKILL.md` prints 0 (captured log). Step 3 now reads "One filed before the last cycle record is stale and gets an action now" (`:625-626`); step 6 ends its clause at "(history, not its hold):" (`:775`); step 7's answer call takes IDs "of every brief's `Asked:` items and merge entries, less those on its `Applied:` line." (`:963`); step 8 "(no open `you: judgment` names them)" (`:1009-1010`); the pick-entry outcome bullet is gone from `:978-993`. A grep of `test/`, `skills/`, `workflows/` and `docs/dev-cycle.md` finds the string only in the test's negative pin (`test/scripts/build-loop-orchestrator.bats:534`). "pick" now occurs in the skill only at `:123`, `:899`, `:908-915` (the new text) and unrelated senses (`:376`, `:638`, `:666`, `:712`, `:1094-1096`).

**Evidence:** `skills/dev-cycle/SKILL.md:620-630`, `skills/dev-cycle/SKILL.md:771-780`, `skills/dev-cycle/SKILL.md:961-993`, `skills/dev-cycle/SKILL.md:1007-1013`, docs/reviews/execution-logs/one-decision-pass6-counts.txt

---

## Claim 10: "Options **[1] merge**, **[2] drop**, **[3] changes needed** ..., and [4] for a loop's pick (below)."

**Location:** `skills/dev-cycle/SKILL.md:898-899`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the forward reference to the ready paragraph; does not establish anything about the gate, which never reads [4] (Claim 2).
**Legibility-target:** for-orchestrator-synthesis

The ready-paragraph bullet follows in the same list: "offers the loop's strongest other option written out as **[4] merge with ALT** (others named below the table)" (`skills/dev-cycle/SKILL.md:912-913`).

**Evidence:** `skills/dev-cycle/SKILL.md:886-916`

---

## Claim 11: "a self-merge brief's record and final message name it under its `merged` line (or its fall-through entry, as review). A different pick the user names later becomes a roadmap item."

**Location:** `skills/dev-cycle/SKILL.md:914-916`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with step 7's self-merge bullet (fall-through to a merge entry "as below") and the final message's defaults clause; does not establish that a self-merged pick that "needs the owner" ever reaches them before landing (by design it does not: it is a default overruled later).
**Legibility-target:** for-orchestrator-synthesis

The self-merge bullet says a path refusal "falls through to review: a merge entry as below" (`skills/dev-cycle/SKILL.md:873-874`), so "its fall-through entry, as review" gets the [1]-cell pick and the optional [4]. The final message lists "each default the Rules' "One decision per entry" took and each owner answer it applied, by where it is written" (`:1264`), and the ready paragraph calls the pick "a default" (`:909`). The ready paragraph runs before `--merge` ("first (before `--merge` or `--check`", `:906`), so the pick is known when the `merged` line is written.

**Evidence:** `skills/dev-cycle/SKILL.md:866-885`, `skills/dev-cycle/SKILL.md:906-916`, `skills/dev-cycle/SKILL.md:1262-1266`

---

## Claim 12a: "`done` re-dispatches it, naming the ID, as does an answer starting `[4]` where offered, [4]'s ALT its note"

**Location:** `skills/dev-cycle/SKILL.md:988-989`; commit 983413a8 message ("An answer starting [4] re-dispatches the brief as [3] does, ALT its note")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the redispatch route once the cycle has decided an answer is a [4]: the `Q-NNN=redispatch` item, the asked-at-TIP re-dispatch rule and step 10's "Answered for you" line; does not establish how the [4] is recognised (Claim 12b).
**Legibility-target:** for-author

Once recorded as `Q-NNN=redispatch`, the existing rules carry it: "once every such ID is on its `Applied:` line, the last one applied asked for a re-dispatch (its item reads `Q-NNN=redispatch`, below), ... step 10 re-dispatches it" (`:821-825`), and step 10's send-back prompt names "the `Applied:` IDs for TIP, its merge entry's included, whose answer carries a note for the loop" (`:1237-1239`), so ALT reaches the loop as `done`'s note does. The imprecision: the Applied paragraph, unchanged, maps answer words to actions as "ACTION being `redispatch`, `merged`, `drop` or `noted` (`unrecognized`)" (`:996-997`). A [4] reads `unrecognized` (Claim 2), so a reader following that gloss records `noted`, and the asked-at-TIP rule then never re-dispatches. Tighten: say a [4] answer's item is `Q-NNN=redispatch`.

**Evidence:** `skills/dev-cycle/SKILL.md:818-829`, `skills/dev-cycle/SKILL.md:984-998`, `skills/dev-cycle/SKILL.md:1235-1243`

---

## Claim 12b: "as does an answer starting `[4]` where offered" — an answer starting [4] is recognisable on step 7's answer path

**Location:** `skills/dev-cycle/SKILL.md:961-966` and `:988-991`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what step 7's sanctioned answer reader (`--check-answer`) prints for a [4]; does not establish whether an orchestrator could read the answer line from main's commit some other way, which the skill neither describes nor permits.
**Legibility-target:** for-author

Step 7 reads answers "only through `--check-answer` (main's commit: an answer in a working tree is not seen until it lands, D8)" (`:961-962`), and "anything else, `unrecognized`" (`:965`). `check_answer` prints only the word and the ID, or for an answers file the word, ID and source:

```bash
# scripts/lib/dev-cycle-read.sh:1381-1382
  ANSWER_HEADING="$head"
  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi
```

So `[4] merge with ALT` and any prose answer both print `unrecognized Q-NNN` (Claim 2, executed). Nothing in step 7 tells the cycle how to see that an answer "starts `[4]`" or to fetch ALT, and the obvious workaround, reading WT's questions file, reads an answer that may not have landed, which D8 forbids. A cycle following the text literally files a [4] under "any other `unrecognized`: the record and the final message" (`:990-991`), and the owner's choice is not acted on, the outcome the research doc prunes as its option 4 (S10). Fix: say how the [4] is read (for example, the answer line read from main's commit at the entry's PATH, for an `unrecognized` merge entry that offered [4]), or route [4] through a gate change.

**Evidence:** `skills/dev-cycle/SKILL.md:961-976`, `skills/dev-cycle/SKILL.md:984-993`, `scripts/lib/dev-cycle-read.sh:1324-1382`, docs/reviews/execution-logs/one-decision-pass6-option-awk.txt

---

## Claim 13: "`--approved` reads only [1], for one tip: the new tip gets its own merge entry"

**Location:** `skills/dev-cycle/SKILL.md:989-990`; commit 983413a8 message ("--approved reads only option 1 for one tip")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `approval()`'s keep-only test and its exact `merge-[gate-]STEM-SHA12` heading match; does not establish that a re-dispatched loop's new tip is reviewed (it gets a merge entry by step 7's ready/review path, not by `approval()`).
**Legibility-target:** for-orchestrator-synthesis

`approval()` returns 1 for anything but `"keep $1"` and then requires `[[ "$ANSWER_HEADING" == "$1 · $s" ]]`, `s` holding `${VERDICT[tip]:0:12}` (`scripts/build-loop.sh:1768-1783`). A `[4]` answer is `unrecognized` (executed, Claim 2), refused with "is not read as an option ([1], 1 or keep approve)" (`:1779`). A new tip changes SHA12, so the old heading cannot approve it.

**Evidence:** `scripts/build-loop.sh:1759-1785`, docs/reviews/execution-logs/one-decision-pass6-option-awk.txt

---

## Claim 14: The test pins in the "one decision per owner entry" case match the skill text, and `! grep -nF "STEM's pick" "$K"` holds

**Location:** `test/scripts/build-loop-orchestrator.bats:507-538`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this case passing at 983413a8; does not establish the rest of the suite or the other suites that read the skill (not run here), nor that the pins cover the Applied-line gap of Claim 12a or the reading gap of Claim 12b (they pin wording only).
**Legibility-target:** for-orchestrator-synthesis

Command `timeout 600 bats test/scripts/build-loop-orchestrator.bats -f 'one decision'`, cwd the worktree, exit 0, 2026-12-02T06:07:12Z: `ok 1 SKILL.md files one decision per owner entry, answerable from one screen, and carries the three riders`. The four new step 7 pins (`:530-532`) are substrings of `skills/dev-cycle/SKILL.md:899`, `:908-913` and `:988-990`, and `K="$REPO_ROOT/skills/dev-cycle/SKILL.md"` (`:508`).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:507-538`, docs/reviews/execution-logs/one-decision-pass6-bats.txt

---

## Claims Requiring Attention

### Incorrect
- **Claim 3** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:50`): `scripts/build-loop.sh` is gate code, not an enforcement file; the live-verify trailer and pre-mortem apply only to `hooks/live-verify-gate.sh`'s `devcontainer-config/` set. Drop the clause.
- **Claim 12b** (`skills/dev-cycle/SKILL.md:961-966`, `:988-991`): step 7 reads answers only through `--check-answer`, which prints `unrecognized Q-NNN` for both a [4] and prose; nothing says how the cycle sees "starts `[4]`" or gets ALT from main's commit, so a literal reading files a [4] as plain `unrecognized` and never acts on it.

### Mostly Accurate
- **Claim 12a** (`skills/dev-cycle/SKILL.md:988-989`, with `:996-997`): the redispatch route works once the item is `Q-NNN=redispatch`, but the Applied paragraph still glosses `unrecognized` as `noted`; say a [4] answer's item is `redispatch`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved at docs/reviews/code-fact-check-report-one-decision-pass6.md in the worktree, in the code-fact-check skill's format, with `Commit: 983413a8` as its first line and `**Replication:** k=1 (loop pass, decision 031)` in its header.
- Answered: yes; all seven listed claim areas checked, two in executed mode.
- Out of scope: commits before c6c5f843 (context only); the rest of the orchestrator suite and other suites reading the skill (not run).
- Escalate: Claim 12b (how a [4] answer is recognised without breaking D8); Claim 12a's Applied-line mapping; Claim 3's wrong enforcement-file clause.
- Decisions I made: treated the skill's prescriptive step 7 text as a claim about what its sanctioned readers can do, so the [4] reading gap is verdicted Incorrect rather than left to a code reviewer.
