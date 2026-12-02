Commit: 5be5d979

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-11-26-dev-cycle-one-decision-entries (branch feat/dev-cycle-one-decision-entries)
**Scope:** `git diff 129b8036...HEAD` (skills/dev-cycle/SKILL.md, test/scripts/build-loop-orchestrator.bats, docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md) and the commit message of 5be5d979
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-01
**Total claims checked:** 22
**Summary:** 17 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Three of its nine entries are miscounted test tallies or counts in commit messages and research docs; every count in scope (233 tests, 1250/1274 lines, 43/19, the Q-entry line counts) was therefore recounted, not read. No claim below repeats a logged pattern.

Execution logs: `docs/reviews/execution-logs/one-decision-pass1-*.txt` (untracked, not committed).

---

## Claim 1: "Step 6 ... 'put it in this iteration's one `you: judgment` entry ... never one entry per Idea'. A bundle by design." / "Step 4b ... '(one `you: judgment` entry)'" / "Step 7 ... 'so [1] accepts the pick'"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:13-16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the quoted sentences are in the base skill (129b8036) and the branch removes or replaces them. It does not establish that no other step of the base skill also filed bundles.
**Legibility-target:** for-orchestrator-synthesis

The diff's removed lines carry each quote: `-  can make); then put it in this iteration's one \`you: judgment\` entry, which numbers every` / `-  such Idea and asks about them at once ... never one entry per Idea` (old step 6); `-more widely and asks the user, per constraint, to promote it, keep it soft or drop it (one` / `-\`you: judgment\` entry; ...` (old 4b); `-  review brief's merge entry quotes it under the \`--check\` lines, so [1] accepts the pick` (old step 7). The blocked-entry text "A blocked entry's options are the loop's, in the quoted body;" is also a removed line.

**Evidence:** `git diff 129b8036...HEAD -- skills/dev-cycle/SKILL.md` hunks @@ -660, @@ -768, @@ -880, @@ -924

---

## Claim 2: "For a self-merge brief the question went only to the record and the final message, with no entry, which the Final message rule ... already forbids."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the base text routed a self-merge pick to record and final message only, and that the Final-message rule existed at the base. It does not establish that a pick is always an "owner call" in that rule's sense.
**Legibility-target:** for-orchestrator-synthesis

Base text (removed line): "for a self-merge brief, the record and the final message quote it under the brief's `merged` line (or its fall-through entry, as review)". The Final-message rule "never as the call's only record" is present once at the base (`git show 129b8036:skills/dev-cycle/SKILL.md | grep -c 'never as the call.s only record'` → 1). The current text is at `skills/dev-cycle/SKILL.md:1254`: "It may list an owner call only beside the questions-file entry that asks it (step 8), never as the call's only record."

**Evidence:** `skills/dev-cycle/SKILL.md:1254`, base 129b8036 same rule

---

## Claim 3: "Q-385 (table after about 50 fenced, quoted lines), Q-386 (after about 80), Q-388 (after about 70)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of lines between each entry's `TIP:` line and its `| Option` table header at 639ad062. Counting only fenced or `> `-quoted lines gives 44 / 71 / 67, still close to "about", but a reader recounting that way gets lower numbers.
**Legibility-target:** for-orchestrator-synthesis

Command run from the scratchpad (2026-12-01 ~19:28Z) on `git show 639ad062:docs/working/questions-archive.md` and `...questions.md`: lines from `TIP:` to the table are 78 (Q-386), 51 (Q-385) and 74 (Q-388). The fenced-or-quoted-only counts are 71, 44 and 67. Q-388 is in questions.md at 639ad062 (`q.md:124: ### Q-388 · merge-2026-11-26-egress-android-review-fix-loop-637a84e23385`). The other two are in the archive. (Paraphrased because the counts come from an awk run over the whole entries; the run is recorded in this report's transcript, not in a separate log file.)

**Evidence:** `639ad062:docs/working/questions-archive.md:11003-11119`, `:11120-11205`, `639ad062:docs/working/questions.md:124-230`

---

## Claim 4: "Q-386 already answered the board loop's question from the owner's Q-384 words in one line, with no second entry."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what Q-386's text says it did. It does not establish that no second entry was filed elsewhere later.
**Legibility-target:** for-orchestrator-synthesis

`639ad062:docs/working/questions-archive.md:11023`: "**The loop's question, which I have not made a separate entry:** ... I read your Q-384 words, "full review-fix-loops on the changes that skipped it", as [1], and the later loops' briefs say so. One line from you changes it."

**Evidence:** `639ad062:docs/working/questions-archive.md:11023`, `:10976`

---

## Claim 5: "Q-376: 28 Ideas in one entry, lettered lines with defaults, as the Ideas audit suggested (... line 362). The owner answered 7 lines, could not answer B12 ..., and A1-A6's 'nothing has pointed at these' had not read `docs/working/feedback/`; A4 was wrong once it was read (philosophy-research F-008)."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entry's shape, the B12 and A1-A6 outcomes, and the audit line. "7 lines" is right only if "park the rest" (or the A1-A6 question) counts as a line. The owner gave six per-Idea answers (B1, B2, B5, B7, B10, B12).
**Legibility-target:** for-orchestrator-synthesis

`questions-archive.md:10912` (639ad062): "Twenty-eight roadmap Ideas need a word from you before a build loop may touch them." Recorded words: "B1: ... B2: yes absolutely. B5: yes. B7: let it read. B10: yes. B12: no, I don't know what that is. Park the rest for now." On A1-A6: "the audit read this repo's code, decision log, questions archive and idea log, and one triage of six feedback entries, not the feedback files themselves ... A4 was wrong as worded: philosophy-research F-008 (2026-11-01) asked for a per-repo setting of that kind". Audit doc line 362: "One question could cover them: each line below, numbered, with a default, so the owner can answer "defaults" or name the lines to change."

**Evidence:** `639ad062:docs/working/questions-archive.md:10909-10973`, `docs/working/research-2026-11-25-roadmap-ideas-audit.md:362`

---

## Claim 6: "philosophy-research F-007 ('judgment-entry-buries-the-decision'): an entry referring to sixteen sub-decisions held elsewhere."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the slug and the D1–D16 reference. It does not establish anything about the feedback entry's other fields.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/feedback/philosophy-research.md:53`: "### F-007 · judgment-entry-buries-the-decision"; `:56`: "Its options were "answer D1–D16 first", ...".

**Evidence:** `docs/working/feedback/philosophy-research.md:53-59`

---

## Claim 7: "`--check-answer` finds the entry by its `### Q-NNN` heading, reads the first `**Needs:**` line for Status and Opened, and the first line, outside fences, that starts `Q-NNN:` (or `- Q-NNN:`) or `**Answer`; any `#`/`##`/`###` line outside a fence ends the entry. `--approved` compares only the heading text with `merge-[gate-]STEM-SHA12`."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the whole of ANSWER_AWK (`scripts/lib/dev-cycle-read.sh:1173-1218`) and `approval()` (`scripts/build-loop.sh:1737-1754`). "Compares only the heading" is right for the entry's text. `--approved` also requires check_answer's result to be `keep`, which comes from the answer line covered in the first sentence. It does not establish the answers-file path (`ANSWERS_FILE_AWK`).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/dev-cycle-read.sh:1180-1185
fence($0) { next }
heading($0) { count++; inside = (count == 1); header = 0; if (inside) head = substr($0, 5); next }
/^(#|##|###) / { inside = 0; next }
!inside { next }
!header && /^\*\*Needs:\*\*/ {
```
(excerpt ends :1185; enclosing ANSWER_AWK continues to :1218 — read: the `!done` block takes the first line that, after `sub(/^- /, "", line)`, starts `id ":"` or matches `^\*\*answer(:|ed| \()`)

```bash
# scripts/build-loop.sh:1752-1753
  [[ "$ANSWER_HEADING" == "$1 · $s" ]] \
    || { MERGE_WHY="$1 approves no merge of this tip: its heading must read \"$1 · $s\"$g"; return 1; }
```

**Evidence:** `scripts/lib/dev-cycle-read.sh:1173-1218`, `scripts/build-loop.sh:1737-1754`

---

## Claim 8: "`--cycle-diff` compares, per entry, only key lines: heading, Needs lines, answer lines (same labels), outside fences, in file order."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers QKEYS_AWK (`scripts/build-loop.sh:2303-2314`) and QDIFF_AWK's per-entry order comparison. QKEYS also emits `m` lines for line numbers a `--migrated` ERE matched on the base, but only for base entries, never for a newly filed one. It does not establish `--land-cycle`'s other checks.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/build-loop.sh:2306-2313
fence($0) { next }
/^### Q-[0123456789]+([ \t]|$)/ { id = substr($0, 5); ... print id "\t" f "\th\t" $0; ...; next }
/^(#|##|###) / { id = ""; next }
id == "" { next }
NR in mark { print id "\t" f "\tm\t" $0 }
/^\*\*Needs:\*\*/ { print id "\t" f "\tn\t" $0; next }
{ t = $0; sub(/^- /, "", t); if (t ~ /^Q-[0123456789]+:/ || tolower(t) ~ /^\*\*answer(:|ed| \()/) print id "\t" f "\ta\t" $0 }
```
The QDIFF comment at `:2316-2318` reads: "An entry's key lines are compared in file order".

**Evidence:** `scripts/build-loop.sh:2296-2345`

---

## Claim 9: "`questions.sh index` takes ID, route, Opened and slug from the heading and Needs lines."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `parse_entries`/`render_index` in full. The claim leaves out that the index also takes a **summary** (the first prose line after the header pair), and that parse_entries is not fence-aware. Neither changes the research doc's conclusion: the question line stays the first prose line in both orders, and a fenced `### Q-` heading already makes `--check-answer` skip the file.
**Legibility-target:** for-author

```awk
# scripts/questions.sh:248-250
        # First prose line after the header pair becomes the index summary.
        want_summary && status != "" && /[^[:space:]]/ && !/^\*\*/ && !/^###/ && !/^</ {
            summary = $0
```
(excerpt ends :250; enclosing parse_entries continues to :268 — read). render_index prints that summary into the index's Question column (`scripts/questions.sh:509-510`: `printf '| [%s](#%s--%s) | %s | %s | %s |\n' "$id" "${id,,}" "$slug" "$route" "$summary" "$opened"`). parse_entries has no `fence()` call (paraphrased — no quote available because the claim covers absence of code: the awk body at `:216-267` has no fence test).

A more precise version: "takes ID, slug, route, Opened and Status from the heading and Needs lines, and the summary from the first prose line after them (the question, in either order)".

**Evidence:** `scripts/questions.sh:213-268`, `scripts/questions.sh:493-530`

---

## Claim 10: "Answers are written directly under the Needs line (Q-385, Q-386, Q-374 and step 0.1's close all do), so they precede every body line in either order."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named entries at 639ad062. It does not establish that every recorder writes answers there.
**Legibility-target:** for-orchestrator-synthesis

At 639ad062, the archive line under each Needs line is `Q-385: [1]` (:11122), `Q-386: [1]` (:11005) and `Q-374: met — image 26824ebe... holds the gate code of main 26824ebe...` (:11208).

**Evidence:** `639ad062:docs/working/questions-archive.md:11005`, `:11122`, `:11208`

---

## Claim 11: "Quoted material is either inside a fence ... or `> `-prefixed (`--marker` prefixes every line with `> `, `scripts/build-loop.sh` lines 131, 1206, 1215; ...)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:29`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoting step of `marker()`. An empty body line is printed as a bare `>`, not `> `, as the cited lines 131 and 1215 themselves say. A bare `>` is also not a key line, so the conclusion holds. It does not establish what an orchestrator does if it re-types the body by hand.
**Legibility-target:** for-author

```perl
# scripts/build-loop.sh:1251
      print $s eq "" ? ">\n" : "> $s\n";
```
(excerpt ends :1251; enclosing marker() continues past :1260 — read through the FENCE_AWK re-check). The comment at `:1215` says: `every line "> "-prefixed (an empty one ">")`. Precise version: "every line `> `-prefixed, an empty one `>`".

**Evidence:** `scripts/build-loop.sh:125-140`, `:1203-1260`

---

## Claim 12: "So moving the table above the quoted material changes no key line and no key-line order: none of the three readers sees a difference."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ANSWER_AWK, QKEYS/QDIFF/ANSWERS_AWK and parse_entries for a reorder that keeps the question first and the answer under Needs. It does not establish safety for a gloss line the orchestrator writes above the table that itself starts `Q-NNN:` or `**Answer`. The global grammar forbids such a line, but the move puts orchestrator prose before the body where ANSWER_AWK's "first answer line" scan reaches it earlier.
**Legibility-target:** for-orchestrator-synthesis

No reader keys on table rows or line positions (`|` rows match no pattern in Claims 7-9). ANSWERS_AWK (`scripts/build-loop.sh:2180-2198`) reads diff hunks for answer and Needs lines only. A reorder moves lines that none of these readers match, so the key-line sequence is unchanged (paraphrased — no quote available because the conclusion follows from the four readers' patterns quoted in Claims 7-9 together).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1173-1218`, `scripts/build-loop.sh:2180-2198`, `:2303-2345`, `scripts/questions.sh:213-268`

---

## Claim 13: "Rider 'review by choice:' sits after step 8's brief-lines block: inside it, it changes the `brief` convention's fingerprint (`scripts/lib/migrations.sh check` refused)" / "The `brief` convention is fingerprinted from step 8's block between 'For each, write' and 'line a loop's merge changes.'"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:53` (also `:79`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fingerprint anchors, the branch's block being byte-identical to the base's, and a refusal when the rider is moved inside. It does not establish anything about the other four conventions.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/migrations.sh:105
      out="$(awk '/^### 8\. Build briefs$/ { s = 1; next } s && /^### / { exit } s == 1 && /^For each, write `docs\/working\/briefs\// { s = 2 } s == 2 { print } s == 2 && /line a loop.s merge changes\./ { e = 1; exit } END { exit !e }' \
```
That awk, run on the base and branch SKILL.md, gives identical output (`diff` printed nothing). Probe: in a copy holding the branch's SKILL.md, build-loop.sh and questions.sh, `check` exits 0. With the rider moved before "`Status:` line a loop's merge changes.", it prints `refuse brief: its source's fingerprint is 7d0cea75d7980e07, its newest registry line's e46e5dd05e85ad95 ...` and exits 1. Command `bash scripts/lib/migrations.sh check ROOT` (cwd: mktemp dir under the scratchpad, removed after), 2026-12-01T19:30:38Z.

**Evidence:** `scripts/lib/migrations.sh:104-107`, `skills/dev-cycle/SKILL.md:1041-1045`, `docs/reviews/execution-logs/one-decision-pass1-rider-inside-probe.txt`

---

## Claim 14: "`skills/dev-cycle/SKILL.md` goes from 1250 to 1274 lines: net +24 (43 added, 19 removed), under the 30-line aim."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:61`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line counts. It does not establish anything about byte size.
**Legibility-target:** for-orchestrator-synthesis

`git show 129b8036:skills/dev-cycle/SKILL.md | wc -l` → 1250; `wc -l skills/dev-cycle/SKILL.md` → 1274; `git diff --numstat 129b8036...HEAD` → `43	19	skills/dev-cycle/SKILL.md` (cwd: the worktree, 2026-12-01 ~19:24Z, exit 0; output in this run's transcript, small enough to quote whole here).

**Evidence:** `skills/dev-cycle/SKILL.md:1-1274`

---

## Claim 15: "Most of it is the 16-line Rules bullet; step 6 and step 7's pick text shrank or held even."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:61-62`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the per-hunk line deltas. The 16-line bullet and step 6's "held even" are right. Step 7's pick text grew by two lines. Low stakes: the total, +24, is right.
**Legibility-target:** for-author

The Rules bullet is 16 lines (`skills/dev-cycle/SKILL.md:116-131`). Step 6's hunk `@@ -787,10 +787,10 @@` is even. The step 7 pick hunk is `@@ -880,12 +900,14 @@`: 6 removed lines ("is a question the loop proceeded past ... merge goes ahead.") replaced by 8 (`skills/dev-cycle/SKILL.md:903-910`), net +2. Per-hunk sum: 16 + 1 (0.1) + 1 (3) + 1 (4b) + 0 (6) + 1 (7 merge body) + 2 (7 pick) + 0 (blocked) + 2 (8) + 0 (final) = 24. Fix: "step 6 held even; step 7's pick text grew by two lines".

**Evidence:** `skills/dev-cycle/SKILL.md:116-131`, `:901-910`; `git diff 129b8036...HEAD -- skills/dev-cycle/SKILL.md`

---

## Claim 16: "`bash scripts/lib/migrations.sh check` exits 0." / "Every existing pin in `test/scripts/build-loop-orchestrator.bats` passes." / "Ran: [six suites]: 233 of 233 pass. `scripts/hermeticity-lint --root .` passes. `scripts/confine-tests.sh --probe` exits 3"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:70-72`, `:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these commands at 5be5d979 in this sandbox, unconfined. It does not establish the full health check or a confined run.
**Legibility-target:** for-orchestrator-synthesis

Re-run in cwd `/workspace/.worktrees/wt-2026-11-26-dev-cycle-one-decision-entries`:
- `timeout 120 bash scripts/lib/migrations.sh check`: exit 0, no output, 2026-12-01T19:25:20Z.
- `timeout 900 bats test/scripts/build-loop-orchestrator.bats test/questions-doc.bats test/scripts/convention-migrations.bats test/scripts/build-loop-free.bats test/scripts/build-loop-health-prep.bats test/scripts/build-loop-check.bats`: exit 0, `1..233`, 233 `ok`, no `not ok`, 2026-12-01T19:25:45Z.
- `timeout 300 scripts/hermeticity-lint --root .`: exit 0, "158 test file(s) checked, no unstubbed network spawns", 2026-12-01T19:29:59Z.
- `timeout 60 scripts/confine-tests.sh --probe`: exit 3, "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."

**Evidence:** `docs/reviews/execution-logs/one-decision-pass1-migrations-check.txt`, `docs/reviews/execution-logs/one-decision-pass1-bats.txt`, `docs/reviews/execution-logs/one-decision-pass1-hermeticity.txt`, `docs/reviews/execution-logs/one-decision-pass1-confine-probe.txt`

---

## Claim 17: "Failure-pattern grep: no matches found"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:76-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated grep on the branch's `docs/failure-patterns.md`. It does not establish that the pattern list was well chosen.
**Legibility-target:** for-orchestrator-synthesis

The stated `grep -n -i -E 'bundl|one-decision|...|answer-line' docs/failure-patterns.md` printed nothing (cwd: the worktree, 2026-12-01 ~19:27Z). Paraphrased — no quote available because the claim covers absence (no matching grep results); the empty output was not saved to a file.

**Evidence:** `docs/failure-patterns.md`

---

## Claim 18: "Step 8's sentence 'a call any step produces is filed this iteration (the Rules' "Attention is the budget"), and one no entry asks holds nothing.' is pinned whole."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:78` (also `:47`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pin's existence. It does not establish whether adding a pointer would have broken it (the pin uses substring matching).
**Legibility-target:** for-orchestrator-synthesis

`test/scripts/build-loop-orchestrator.bats:695`: `"An owner call holds an item only when a questions-file entry asks it: a call any step produces is filed this iteration (the Rules' \"Attention is the budget\"), and one no entry asks holds nothing." \`

**Evidence:** `test/scripts/build-loop-orchestrator.bats:695`, `skills/dev-cycle/SKILL.md:1008-1010`

---

## Claim 19: Rules bullet "One decision per entry", the step 7 tentative-pick handling and the Final-message line are consistent with the rest of step 7 (Asked:/Applied:, the `--check-answer` option rule, "A blocked entry's options are the loop's")

**Location:** `skills/dev-cycle/SKILL.md:116-131`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the agreement between the Rules bullet, step 7 :901-910, :941-990 and the Final message :1254-1256. It does not establish which step reads and acts on the answer to the new tentative-pick `you: judgment` entry. It gets no `Asked:` item (that line is "for blocked, stopped and capped entries only") and no merge heading, so step 7's `--check-answer` call does not read it. The text says only "a different pick the user names becomes a roadmap item". See Claim 20 for the one ordering tension.
**Legibility-target:** for-orchestrator-synthesis

The Rules say a loop's pick default is written per step 7: "(a loop's pick: step 7)" (:122). Step 7: "else the pick stands, the `7.` line and the final message saying so" (:908). Final message: "each default the Rules' "One decision per entry" took, by where it is written" (:1256). The applied-from-record route matches between "one that does is applied, one line quoting it" (:126) and "one line of the merge entry (self-merged: of the record under its `merged` line) quoting those words" (:905-906). The new entry is not a merge entry, so the `--check-answer` option rule ("[1] merge" etc., :958-960) does not touch it, and "[1] merge" no longer accepts a pick ("merging takes no side", :909). Blocked: "its table gives them in the loop's numbers, attributed to the loop" (:950) agrees with ":974 a loop's options may run past [3], or the answer be a fact": any answer re-dispatches. A tentative-pick judgment entry also meets the Final-message rule (:1254) that an owner call has its own entry, which the old self-merge route broke (Claim 2).

**Evidence:** `skills/dev-cycle/SKILL.md:116-131`, `:901-910`, `:941-990`, `:1254-1256`

---

## Claim 20: Blocked/stopped entry order "question, If-you-say-no, `> Reason:`, options table, then `--marker`'s lines verbatim" follows the Rules' one-screen order ("text quoted verbatim (gate lines, a marker body) goes last")

**Location:** `skills/dev-cycle/SKILL.md:944-950`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the ordering text at :946-950 against :128-131. The `> Reason: REASON` line is loop text: for a stopped marker, `reason="${kind#stopped }"` (`scripts/build-loop.sh:1194`), from the marker's subject. It is quoted, and it sits above the table. The Rules put verbatim quoted text last, and the skill states no exception. The research doc (:51) records the choice ("it is one line and the thing decided on"), but the skill text does not. It does not establish whether any reader is affected: none is (Claim 12).
**Legibility-target:** for-author

`skills/dev-cycle/SKILL.md:946-949`: "then its `**If you say no:**` line, then the reason, if any, as a line `> Reason: REASON` ... then the options table, then `--marker`'s lines verbatim". Rules :129-131: "the lines needed to decide and the options table come first, then the grammar's closing lines; text quoted verbatim (gate lines, a marker body) goes last." Tighten: name the one-line Reason as the exception in either place. The blocked-entry text also leaves out where the grammar's closing lines (Blocks/Interim/If the answer differs) go relative to the marker body.

**Evidence:** `skills/dev-cycle/SKILL.md:128-131`, `:944-950`, `scripts/build-loop.sh:1194`, `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:51`

---

## Claim 21: "(of `docs/` and each other top-level directory the image does not hold, `/opt/claude-workflows` showing those it does, give a count, not its paths; `devcontainer-config/`, which the installer reads, is listed)" (with the research doc's reading that the image holds no `docs/`, `runs/` or `test/`)

**Location:** `skills/dev-cycle/SKILL.md:303-305`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container's `/opt/claude-workflows` and `devcontainer-config/install.sh`. It does not establish the contents of an image built from a different commit.
**Legibility-target:** for-orchestrator-synthesis

`ls /opt/claude-workflows` (2026-12-01 ~19:26Z, exit 0) → `CLAUDE.md guides hooks patterns scripts skills workflows`: no `docs/`, `runs/`, `test/` (nor `archive/`, `devcontainer-config/`, `global-instructions/`, `profiles/`, `templates/`). The installer reads devcontainer-config: `devcontainer-config/install.sh:5`: "1. the devcontainer config the cc-isolated launcher reads, then bless it", and `:57-58`: "every devcontainer-config/ PAYLOAD item". The paste names it: `skills/dev-cycle/SKILL.md:310` `for p in PATHS devcontainer-config/install.sh; ... ./devcontainer-config/install.sh`.

**Evidence:** `devcontainer-config/install.sh:1-60`, `skills/dev-cycle/SKILL.md:310`

---

## Claim 22: Test comments "# The rule, once, in the Rules: split, many items, the test for 'needs the owner', no-signal claims, one screen." and "# Steps that filed bundles now point at the rule; the old bundling sentences are gone." (with the research doc's "New case ... pins the rule, step 7's new lines, the removed bundling sentences and the three riders")

**Location:** `test/scripts/build-loop-orchestrator.bats:491`, `:499`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the assertions in the new case at :487-510 and the fact that it passes (`ok 26`). The research doc's one-line description (`research...md:83`) is accurate. The comments promise more than the case asserts. Location "in the Rules" is not checked: the phrases are matched against the whole file `$s`, and only the bullet's count is pinned. "Steps that filed bundles now point at the rule" is asserted only for step 7. The pointers in steps 3, 4b and 6 are unpinned. One phrase under the first comment ("one line from you overrules any of them") is from the Final message, not the Rules.
**Legibility-target:** for-author

```bash
# test/scripts/build-loop-orchestrator.bats:490-498
    s="$(tr '\n' ' ' < "$K" | tr -s ' ')"
    # The rule, once, in the Rules: split, many items, the test for "needs the owner", no-signal claims, one screen.
    [ "$(grep -c '^- \*\*One decision per entry\*\*' "$K")" -eq 1 ] || return 1
    ...
        "with the words \"one line from you overrules any of them\""; do want "$s" "$f" || return 1; done
    # Steps that filed bundles now point at the rule; the old bundling sentences are gone.
    ! grep -nF 'never one entry per Idea' "$K" || return 1
    ! grep -nF 'so [1] accepts the pick' "$K" || return 1
    a="$(sect '### 7. Collect')"
```
(excerpt ends :501; enclosing @test continues to :510 — read: rider checks on `sect` of steps 8, 0 and 6). Tighten: either assert the step 3, 4b and 6 pointers (e.g. "one decision per entry: the Rules" in `sect '### 3. Watched questions'`) and match the Rules phrases against the Rules section, or narrow the comments. The bats run passed this case: `ok 26 SKILL.md files one decision per owner entry, ...` (cwd: the worktree, 2026-12-01T19:25:45Z, exit 0).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:487-510`, `test/scripts/build-loop-orchestrator.bats:24`, `docs/reviews/execution-logs/one-decision-pass1-bats.txt`

---

Commit-message claims ("Steps 3, 4b, 6 and 7 point to it; step 6 no longer bundles friction Ideas; step 7 no longer lets [1] merge accept a loop's tentative pick. Three riders: ... step 8, ... step 0.1, ... step 6") were checked against the diff and hold: the step 3 pointer is at `skills/dev-cycle/SKILL.md:619-620`, 4b at `:681-683`, 6 at `:790`, 7 at `:887`, `:904`, and the riders at `:303-305`, `:790-792` and `:1044-1045`. They are covered by Claims 1, 19 and 21 and are not counted separately.

## Claims Requiring Attention

### Incorrect
- **Claim 15** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:61-62`): "step 6 and step 7's pick text shrank or held even". Step 7's pick text went from 6 to 8 lines (+2, hunk @@ -880,12 +900,14 @@). Say "step 6 held even; step 7's pick text grew by two lines". The +24 total is right.

### Stale
- (none)

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:27`): `questions.sh index` also takes a summary from the first prose line after the header pair and is not fence-aware. The conclusion is unaffected because the question stays first.
- **Claim 11** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:29`): `--marker` prefixes `> `, except that an empty line becomes a bare `>` (`scripts/build-loop.sh:1251`).
- **Claim 20** (`skills/dev-cycle/SKILL.md:944-950`): the blocked/stopped order keeps the quoted `> Reason:` loop text above the table, against the Rules' "text quoted verbatim ... goes last" (:130-131). The exception is stated only in the research doc. Name it in the skill.
- **Claim 22** (`test/scripts/build-loop-orchestrator.bats:491`, `:499`): the comments say "in the Rules" and "Steps ... point at the rule", but the case checks phrases against the whole file and asserts only step 7's pointer. Either pin steps 3, 4b and 6 and scope the Rules phrases, or narrow the comments.

### Unverifiable
- (none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-one-decision-pass1.md in that checkout, per the skill's schema, with "Commit: 5be5d979" at the top and "**Replication:** k=1 (loop pass, decision 031)" in its header.
- Answered: all seven focus areas. (1) the readers: Claims 7-12. (2) the migrations fingerprint and the rider placement, executed: Claim 13. (3) size: Claims 14-15. (4) step 0.1 /opt and the installer: Claim 21. (5) step 7 consistency and the Final message: Claims 19-20. (6) the bats case and the test statement: Claims 16, 22. (7) Q-376/385/386/388, the audit line 362 and F-007: Claims 3-6, 10.
- Out of scope: whether the design (option 3 for tentative picks, the "needs the owner" test) is a good choice; code quality; the `docs/dev-cycle.md` follow-up the research doc lists. Execution logs under `docs/reviews/execution-logs/` are left untracked. Nothing is committed.
- Escalate: no blocker. One gap for the orchestrator, outside fact-check verdicts: the skill does not say which step reads and acts on the answer to a tentative-pick `you: judgment` entry, since it has no `Asked:` item and no merge heading (Claim 19, Scope).
