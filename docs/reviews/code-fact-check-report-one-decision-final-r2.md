Commit: 538eb49f

# Code Fact-Check Report

**Repository:** claude-workflows (branch feat/dev-cycle-one-decision-entries, worktree /workspace/.worktrees/wt-2026-11-26-dev-cycle-one-decision-entries)
**Replication:** k=3 (replicate r2 of the final confirming pass)
**Scope:** `git diff refs/heads/main...HEAD -- skills test docs/working` (HEAD 538eb49f): `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md`, `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`
**Checked:** 2026-12-02
**Total claims checked:** 30
**Summary:** 26 verified, 1 mostly accurate, 3 stale, 0 incorrect, 0 unverifiable

Hallucination pattern log read (`docs/reviews/hallucination-patterns.md`, 7 pattern entries). Nearest patterns: "`build-loop.sh --check-answer` claimed ... but the option is `scripts/dev-cycle.sh`'s" does not recur (the diff names `--check-answer` without a script, and `scripts/dev-cycle.sh:123` is where the option lives); "All 85 tests ... pass ... but the suites hold 97" (a stale test tally) resembles Claim 21 below, which is a stale tally from before a main merge, not a fabrication.

Execution logs (scratchpad, not committed): `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/fc-final-r2-logs/` holding `bats-one-decision.txt`, `bats-six.txt`, `fc-one-decision-final-r2-migrations-check.txt`, `migrations-rider-probe.txt`, `option-awk-probe.txt`. Every process started has exited; the rider probe's scratch copy was removed.

---

## Claim 1: "the global instructions already hold "One judgment per entry"" (cite: 639ad062)

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bullet's presence in `global-instructions/CLAUDE.md` at 639ad062 and HEAD; does not establish that the skill's Rules bullet applies it identically.
**Legibility-target:** for-orchestrator-synthesis

`global-instructions/CLAUDE.md:281`: `- **One judgment per entry.** If an entry's options split along two independent axes, it is two entries — split it`. `git show 639ad062:global-instructions/CLAUDE.md | grep -c 'One judgment per entry'` printed 1.

**Evidence:** `global-instructions/CLAUDE.md:281`

---

## Claim 2: "What exists" lines on main's skill: Rules carry `**If you say no:**`, step 6's one entry "never one entry per Idea", step 4b "(one `you: judgment` entry)", step 7 "so [1] accepts the pick", blocked entries' options "in the quoted body", and the Final message rule forbidding a call with no entry

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:12-16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted sentences against main's `skills/dev-cycle/SKILL.md` (identical at 47cabb98 and refs/heads/main); does not establish the doc's judgement that each is "a bundle".
**Legibility-target:** for-orchestrator-synthesis

Main's skill (the diff's removed lines) holds `put it in this iteration's one \`you: judgment\` entry, which numbers every such Idea and asks about them at once (build all, build these numbers, park the rest), never one entry per Idea`, `(one \`you: judgment\` entry; the revision is a \`constraints-builder\` amend run)`, `a review brief's merge entry quotes it under the \`--check\` lines, so [1] accepts the pick`, and `A blocked entry's options are the loop's, in the quoted body;`. Main's `:112` holds `its one-line question, with a line \`**If you say no:** WHAT\``, and the unchanged Final message line (HEAD `skills/dev-cycle/SKILL.md:1262`) holds `It may list an owner call only beside the questions-file entry that asks it (step 8), never as the call's only record.` `git diff --quiet 47cabb98 refs/heads/main -- skills/dev-cycle/SKILL.md` succeeded.

**Evidence:** `git show refs/heads/main:skills/dev-cycle/SKILL.md` (:112, step 4b, 6, 7), `skills/dev-cycle/SKILL.md:1262`

---

## Claim 3: "Q-385 (table after about 50 fenced, quoted lines), Q-386 (after about 80), Q-388 (after about 70). Q-386 already answered the board loop's question from the owner's Q-384 words in one line, with no second entry."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the approximate positions of the `[1]` table row relative to the entries' fences in `docs/working/questions-archive.md` at 47cabb98 and Q-386's one bullet; does not establish an exact line count (the doc says "about").
**Legibility-target:** for-orchestrator-synthesis

Counting from each heading (paraphrased — no quote available because these are line offsets computed by an awk scan, not text): Q-385's fences open at +27 and close at +73, `[1]` row at +77; Q-386's at +31 to +104, row at +108; Q-388's at +27 to +96, row at +100. So about 48, 75 and 70 lines precede each table. Q-386 holds one bullet `**The loop's question, which I have not made a separate entry:** ... I read your Q-384 words, "full review-fix-loops on the changes that skipped it", as [1] ...`.

**Evidence:** `git show 47cabb98:docs/working/questions-archive.md` (lines 11011-11127, 11128-11213, 11405-11513)

---

## Claim 4: "Q-376: 28 Ideas in one entry, lettered lines with defaults, as the Ideas audit suggested (... line 362). The owner answered 7 lines, could not answer B12 ..., and A1-A6's "nothing has pointed at these" had not read `docs/working/feedback/`; A4 was wrong once it was read (philosophy-research F-008)."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers each fact against Q-376 in the archive at 47cabb98 and the audit doc; "7 lines" is verified only under the reading that counts the owner's six lettered answers plus "Park the rest".
**Legibility-target:** for-orchestrator-synthesis

Q-376 (archive at 47cabb98, line 10921): `Twenty-eight roadmap Ideas need a word from you`; groups `**A. Drop unless you object** (nothing has pointed at these since they were filed)`, B "(default: park ...)", C "(default: wait ...)". Recorded words: `"B1: ... B2: yes absolutely. B5: yes. B7: let it read. B10: yes. B12: no, I don't know what that is. Park the rest for now."` and `A1 to A6 are not dropped. ... It did not: the audit read ... not the feedback files themselves. ... A4 was wrong as worded: philosophy-research F-008 (2026-11-01) asked for a per-repo setting`. The audit doc line 362: `One question could cover them: each line below, numbered, with a default`.

**Evidence:** `git show 47cabb98:docs/working/questions-archive.md` (lines 10917-11000), `docs/working/research-2026-11-25-roadmap-ideas-audit.md:362`

---

## Claim 5: "philosophy-research F-007 ("judgment-entry-buries-the-decision"): an entry referring to sixteen sub-decisions held elsewhere."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entry's slug and its D1-D16 content; nothing further.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/feedback/philosophy-research.md:53` `### F-007 · judgment-entry-buries-the-decision`; its Observed line: `D1–D16 are buried in an enormous markdown sheet`.

**Evidence:** `docs/working/feedback/philosophy-research.md:53-59`

---

## Claim 6: "`--check-answer` finds the entry by its `### Q-NNN` heading, reads the first `**Needs:**` line for Status and Opened, and the first line, outside fences, that starts `Q-NNN:` (or `- Q-NNN:`) or `**Answer`; any `#`/`##`/`###` line outside a fence ends the entry. `--approved` compares only the heading text with `merge-[gate-]STEM-SHA12`."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ANSWER_AWK's heading, header, answer and entry-end rules and approval()'s heading comparison; "`**Answer`" stands for the three bold labels the code accepts (`**answer:`, `**answered`, `**answer (`, any case), and "compares only the heading" leaves out that approval() first needs `keep`.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/dev-cycle-read.sh:1181-1199
fence($0) { next }
heading($0) { count++; inside = (count == 1); header = 0; if (inside) head = substr($0, 5); next }
/^(#|##|###) / { inside = 0; next }
!inside { next }
!header && /^\*\*Needs:\*\*/ {
...
!done {
  line = $0; sub(/^- /, "", line)
  if (index(line, id ":") == 1) { result = option(substr(line, length(id) + 2)); done = 1; next }
  low = tolower(line)
  if (low !~ /^\*\*answer(:|ed| \()/) next
(excerpt ends :1199; the ANSWER_AWK program continues to :1216 — read)
```

`scripts/build-loop.sh:1781-1782`: `[[ "$ANSWER_HEADING" == "$1 · $s" ]] || { MERGE_WHY="$1 approves no merge of this tip: its heading must read \"$1 · $s\"$g"; return 1; }`, with `s` built at `:1768-1769` as `merge-`/`merge-gate-` + stem + `${VERDICT[tip]:0:12}`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1117-1216`, `scripts/build-loop.sh:1760-1787`

---

## Claim 7: "`--cycle-diff` compares, per entry, only key lines: heading, Needs lines, answer lines (same labels), outside fences, in file order."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers QKEYS_AWK's key-line extraction and QDIFF_AWK's per-ID comparison; does not cover the `m` lines a `--migrated` ERE adds (not relevant to entry layout).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/build-loop.sh:2399-2406
fence($0) { next }
/^### Q-[0123456789]+([ \t]|$)/ { id = substr($0, 5); ... print id "\t" f "\th\t" $0; ... next }
/^(#|##|###) / { id = ""; next }
id == "" { next }
NR in mark { print id "\t" f "\tm\t" $0 }
/^\*\*Needs:\*\*/ { print id "\t" f "\tn\t" $0; next }
{ t = $0; sub(/^- /, "", t); if (t ~ /^Q-[0123456789]+:/ || tolower(t) ~ /^\*\*answer(:|ed| \()/) print id "\t" f "\ta\t" $0 }
```

QDIFF_AWK (`:2468-2476`) concatenates each ID's key lines in input order and compares `o[id] == nw[id]`.

**Evidence:** `scripts/build-loop.sh:2389-2483`

---

## Claim 8: "`questions.sh index` takes ID, slug, route, Opened and Status from the heading and Needs lines, and its summary from the first prose line after them (it does not track fences): the question, unless a `Q-NNN:` answer line sits under Needs, and the same in either order."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers parse_entries (which render_index calls); "the same in either order" holds because the question line stays first in both layouts, not because table rows are skipped (a `|` row would be read as prose if it came first).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/questions.sh:254
want_summary && status != "" && /[^[:space:]]/ && !/^\*\*/ && !/^###/ && !/^</ {
```

No fence state exists in the program (paraphrased — no quote available because the claim is an absence: no fence variable in `scripts/questions.sh:220-279`). render_index (`:522-557`) reads `parse_entries "$file"` for every column.

**Evidence:** `scripts/questions.sh:220-279`, `scripts/questions.sh:522-557`

---

## Claim 9: "Answers are written directly under the Needs line (Q-385, Q-386, Q-374 and step 0.1's close all do)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named entries at 47cabb98 and step 0.1's close rule; does not establish that every answered entry follows this.
**Legibility-target:** for-orchestrator-synthesis

Archive at 47cabb98: line 11215-11216 `**Needs:** you: terminal ... **Status:** ANSWERED` / `Q-374: met — image ...`; 11129-11130 `... ANSWERED` / `Q-385: [1]`; 11012-11013 `... ANSWERED` / `Q-386: [1]`. `skills/dev-cycle/SKILL.md:367-368`: `\`**Status:** ANSWERED\` in its **Needs:** line and, under that line, \`Q-NNN: met — image C holds the gate code of main M\``.

**Evidence:** `git show 47cabb98:docs/working/questions-archive.md`, `skills/dev-cycle/SKILL.md:366-369`

---

## Claim 10: "`--marker` prefixes every line with `> `, an empty one with a bare `>`, `scripts/build-loop.sh` lines 131, 1206, 1215"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:29`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the prefixing behaviour and the three cited line numbers at HEAD and at 47cabb98 (the file is identical in both); does not establish where the numbers came from.
**Legibility-target:** for-author

The behaviour is right: `scripts/build-loop.sh:1282` `print $s eq "" ? ">\n" : "> $s\n";` and the cut note at `:1284` is also `> `-prefixed. Line 131 is the header comment (`each line prefixed "> " (an empty one ">")`). Lines 1206 and 1215 are not about the marker: `:1206` reads `[[ "$POLICY" == self-merge && "${BRIEF[policy]-}" == "Policy: self-merge" ]] && pol=self-merge` and `:1215` reads `"ok "*) read -r _ _ sha ahead date <<<"$out"; loop=working ;;` (both inside status_fields). The precise cite is lines 131, 1244 (marker()'s comment) and 1282.

**Evidence:** `scripts/build-loop.sh:125-135`, `scripts/build-loop.sh:1195-1222`, `scripts/build-loop.sh:1232-1287`

---

## Claim 11: "So moving the table above the quoted material changes no key line and no key-line order: none of the three readers sees a difference."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ANSWER_AWK, QKEYS_AWK/QDIFF_AWK and parse_entries over an entry whose question line stays first, whose answer line stays under Needs, whose table rows start `|` and whose quoted lines are fenced or `> `-prefixed; does not establish safety for an unquoted body line starting `Q-NNN:`/`- Q-NNN:` placed above the table (QKEYS_AWK reads any ID's answer label as a key line), which the skill's Rules (`skills/dev-cycle/SKILL.md:134-135`, "never at column 0") and the global gloss rule forbid rather than the code.
**Legibility-target:** for-orchestrator-synthesis

Every reader keys only on lines starting `### Q-`, `**Needs:**`, `Q-NNN:`/`- Q-NNN:` or a bold answer label (Claims 6-8, quoted there). A `|` row and a `> ` line match none of them, and fenced lines are skipped by `fence($0) { next }` in both awk readers (`scripts/lib/dev-cycle-read.sh:1181`, `scripts/build-loop.sh:2399`). The marker body is `> `-prefixed by `scripts/build-loop.sh:1282`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1173-1216`, `scripts/build-loop.sh:2396-2406`, `scripts/questions.sh:254`, `scripts/build-loop.sh:1282`

---

## Claim 12: "The owner answered [2], amended ...: the loop's pick stays a default, with no separate pick entry and no reader across steps 3, 6 and 8, but ... `[4] merge with <alternative>`, and `[1] merge` still accepts the pick in one answer."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrase of Q-391's recorded Reading; does not establish that the owner's "more often" means [4] only when the pick needs the owner by the Rules' test (the loop's narrowing at `skills/dev-cycle/SKILL.md:912`).
**Legibility-target:** for-orchestrator-synthesis

Archive at 47cabb98, line 11770: `Q-391: [2], amended. ... Reading: the loop's pick stays a default (no separate pick entry, no reader across steps 3, 6 and 8), but when a loop made a small bundled choice, the merge entry spells out the alternative as its own option, e.g. [4] merge with <the alternative, written out>; [1] merge still accepts the pick in one answer.`

**Evidence:** `git show 47cabb98:docs/working/questions-archive.md` (line 11770)

---

## Claim 13: "`--check-answer` reads `[4]` as `unrecognized`, and `approval()` in `scripts/build-loop.sh` merges only on `keep` (option 1) for the one TIP in the heading." and option 1's "`--check-answer` prints only `unrecognized Q-NNN` (and `from PATH:LINE` for an answers file) for a [4]"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:48-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers OPTION_AWK's reading of `[4] ...`, `4`, `**[4]**` and `merge` (all `unrecognized`), check_answer's print shapes and approval()'s `keep`-only case; does not run check_answer end to end against a git repository (the print shape is read statically).
**Legibility-target:** for-orchestrator-synthesis

Executed: OPTION_AWK extracted from `scripts/lib/dev-cycle-read.sh:1156-1171` and run with `timeout 10 env LC_ALL=C awk` over sample answer texts, cwd the worktree, exit 0, 2026-12-02T06:31:05Z: `[ [4] merge with ALT] -> unrecognized`, `[ 4] -> unrecognized`, `[ **[4]** merge with ALT] -> unrecognized`, `[ merge] -> unrecognized`, `[ [1] merge] -> keep`. check_answer's last line, `scripts/lib/dev-cycle-read.sh:1382`: `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi`. approval(), `scripts/build-loop.sh:1774-1781`: `"keep $1") ;;` and every other result sets MERGE_WHY and returns 1.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1156-1171`, `scripts/lib/dev-cycle-read.sh:1322-1385`, `scripts/build-loop.sh:1766-1787`, option-awk-probe.txt (in the scratchpad log directory named above)

---

## Claim 14: "[4] approves this merge ...: needs `--approved` to accept [4], a change to gate code (GATE_CODE in `scripts/lib/dev-cycle-read.sh`, whose merge takes a `merge-gate-` entry)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:50`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that approval() and OPTION_AWK lie inside GATE_CODE; does not establish the size of such a change.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1052`: `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'`, which matches `scripts/build-loop.sh` (approval()) and `scripts/lib/dev-cycle-read.sh` (OPTION_AWK); `scripts/build-loop.sh:1768` sets `s="merge-gate-"` when `VERDICT[gate]` is set.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1052`, `scripts/build-loop.sh:1766-1769`

---

## Claim 15: "Step 8's pointer was not added: a pin in `test/scripts/build-loop-orchestrator.bats` holds its sentence whole" (also Gotchas: "is pinned whole")

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:57` (and `:95`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pin's existence and whole-sentence match; does not establish that the pin would be the only obstacle.
**Legibility-target:** for-orchestrator-synthesis

`test/scripts/build-loop-orchestrator.bats:724`: `"An owner call holds an item only when a questions-file entry asks it: a call any step produces is filed this iteration (the Rules' \"Attention is the budget\"), and one no entry asks holds nothing." \`, checked with `[[ "$a" == *"$f"* ]]` against step 8's section (`:729`).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:720-731`

---

## Claim 16: "WHAT never saying parked or dropped (the digest reads those words before `Signal:`)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the digest's Ideas reading in `scripts/dev-cycle.sh`; does not establish that a default placed after the signal would ever reach that head text (the rule is a margin).
**Legibility-target:** for-orchestrator-synthesis

`scripts/dev-cycle.sh:534-535`: `head = lt; if (index(head, "signal:")) head = substr(head, 1, index(head, "signal:") - 1)` / `parked = (head ~ /(^|[^a-z])(parked|dropped)([^a-z]|$)/)`.

**Evidence:** `scripts/dev-cycle.sh:518-535`, `scripts/dev-cycle.sh:576`

---

## Claim 17: "Rider "review by choice:" sits after step 8's brief-lines block: inside it, it changes the `brief` convention's fingerprint (`scripts/lib/migrations.sh check` refused)" and "The `brief` convention is fingerprinted from step 8's block between "For each, write" and "line a loop's merge changes.""

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:63` (and `:96`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fingerprint anchors and a counterfactual run with the rider moved inside the block; does not establish the result for other placements.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/migrations.sh:105`: `awk '/^### 8\. Build briefs$/ { s = 1; next } ... s == 1 && /^For each, write \`docs\/working\/briefs\// { s = 2 } s == 2 { print } s == 2 && /line a loop.s merge changes\./ { e = 1; exit } ...`. In the skill the block runs `:1029` to `:1050`; the rider is `:1052-1053`. Executed in a scratch copy (scripts/questions.sh, scripts/build-loop.sh, scripts/lib/migrations.sh, the skill), 2026-12-02T06:30:35Z: `timeout 60 bash scripts/lib/migrations.sh check DIR` exit 0 as copied; after moving the rider sentence into the block (before "Later iterations add"), exit 1 with `refuse brief: its source's fingerprint is 69d5335b3f88b5fc, its newest registry line's e46e5dd05e85ad95: the convention changed`.

**Evidence:** `scripts/lib/migrations.sh:104-107`, `skills/dev-cycle/SKILL.md:1029-1053`, migrations-rider-probe.txt (scratchpad log directory)

---

## Claim 18: "The release entry's count rule keys on what the installer reads (`devcontainer-config/` and `CLAUDE_HOME_SRC` in `devcontainer-config/install.sh`), not on `/opt/claude-workflows`: keyed on the image, `global-instructions/CLAUDE.md` ... would have been counted, not listed"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:68`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers CLAUDE_HOME_SRC, PAYLOAD, the installer's extra `dc_paths`, and what the image copies to `/opt/claude-workflows`; does not establish that no other installer reads repo paths.
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/install.sh:146`: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`; `:121` `PAYLOAD=(devcontainer.json Dockerfile ... claude-home)`, staged as `devcontainer-config/ITEM` (`:490` `dc_paths+=("$(basename "$SRC")/$item")`). `devcontainer-config/Dockerfile:508`: `COPY claude-home/ /opt/claude-workflows/` (the stage holds entries under their basename, so `global-instructions/` is not a top-level directory there).

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:128-146`, `devcontainer-config/install.sh:330-357`, `devcontainer-config/install.sh:486-510`, `devcontainer-config/Dockerfile:508`

---

## Claim 19: "step 0.1 (a count for `docs/` and each other top-level directory `/opt/claude-workflows` does not hold, `devcontainer-config/` still listed because the installer reads it)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:73`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Riders section's description of the step 0.1 rider against the skill at HEAD and the doc's own `:68`; does not judge which rule is better.
**Legibility-target:** for-author

The skill now keys on the installer, not the image: `skills/dev-cycle/SKILL.md:308-311` `(of \`docs/\` and each other top-level directory the installer does not read, give a count, not its paths; it reads \`devcontainer-config/\` and the paths \`CLAUDE_HOME_SRC\` names in \`devcontainer-config/install.sh\`, \`global-instructions/CLAUDE.md\` among them)`. The doc's own `:68` says the rule was changed away from `/opt/claude-workflows` (security pass 1, finding 1). Under the `:73` wording `global-instructions/` (not held in `/opt/claude-workflows`, Claim 18) would be counted, the case `:68` says was fixed. It should say "each other top-level directory the installer does not read".

**Evidence:** `skills/dev-cycle/SKILL.md:306-311`, `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:68`, `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:73`

---

## Claim 20: "`skills/dev-cycle/SKILL.md` goes from 1250 lines (main at 47cabb98) to 1282: net +32 ... the 21-line Rules bullet and the three riders (+5)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two line counts and the Rules bullet's length; the riders' "+5" is an attribution across mixed hunks and is checked only as plausible (step 0.1 hunk +2, step 8 +2, the step 6 rider about +1).
**Legibility-target:** for-orchestrator-synthesis

`wc -l skills/dev-cycle/SKILL.md` printed `1282`; `git show 47cabb98:skills/dev-cycle/SKILL.md | wc -l` and the same at refs/heads/main printed `1250` (cwd the worktree, exit 0, 2026-12-02). The bullet runs `skills/dev-cycle/SKILL.md:116` (`- **One decision per entry** ...`) to `:136` (`reason, a quote keeping its PATH:LINE.`), 21 lines; `:137` starts `- **Three homes**`.

**Evidence:** `skills/dev-cycle/SKILL.md:116-137` (counts printed inline in this session; no file captured — re-run `wc -l` to reproduce)

---

## Claim 21: "Ran: [the six suites]: 233 of 233 pass."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:101`
**Type:** Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and pass state of the six named suites at 538eb49f; does not cover the hermeticity lint or `confine-tests.sh --probe` sentences on the same line.
**Legibility-target:** for-author

The six suites hold 233 `@test`s at 7696642f (before dispatch 4's merge of main, c6c5f843) and 247 at c6c5f843 and HEAD. Executed: `timeout 580 bats test/scripts/build-loop-orchestrator.bats test/questions-doc.bats test/scripts/convention-migrations.bats test/scripts/build-loop-free.bats test/scripts/build-loop-health-prep.bats test/scripts/build-loop-check.bats`, cwd the worktree, 2026-12-02T06:26:45Z, exit 0, `1..247`, 247 `ok`, no `not ok`. The doc's `Last verified: 2026-12-01 (dispatch 4)` line covers it, so it should read 247 of 247.

**Evidence:** bats-six.txt (scratchpad log directory), `git show 7696642f:<suite>` / `git show c6c5f843:<suite>` `@test` counts

---

## Claim 22: "`bash scripts/lib/migrations.sh check` exits 0."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:81`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the check at 538eb49f in the worktree; does not cover the registry's other conventions' semantic correctness.
**Legibility-target:** for-orchestrator-synthesis

`timeout 120 bash scripts/lib/migrations.sh check`, cwd the worktree, 2026-12-02T06:26:21Z, exit 0, no output.

**Evidence:** fc-one-decision-final-r2-migrations-check.txt (scratchpad log directory; empty)

---

## Claim 23: "Failure-pattern grep: no matches found (`grep -n -i -E 'bundl|one-decision|...|answer-line' docs/failure-patterns.md`)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:93-94`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated grep at HEAD and at 47cabb98; does not judge whether the pattern list was broad enough.
**Legibility-target:** for-orchestrator-synthesis

The command as written, cwd the worktree, 2026-12-02, exit 1 with no output; the same pattern over `git show 47cabb98:docs/failure-patterns.md` counted 0.

**Evidence:** `docs/failure-patterns.md` (output inline: none; exit 1)

---

## Claim 24: "Five passes, over the 3-iteration cap ...; decision `escalate` ... Fact-check runs: 1, 1, 1, 1, 1. Tokens: about 3.3M across five passes against the 2M estimate."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:109`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the section against the branch's rubric at HEAD; does not check the token figures.
**Legibility-target:** for-author

The rubric at HEAD records seven passes: `docs/reviews/code-review-rubric-2026-12-01-feat-dev-cycle-one-decision-entries.md:8` `Fact-check runs: 1, 1, 1, 1, 1, 1, 1`, and `:20`/`:22` describe `Pass 6, Iteration 6 of 8` and `Pass 7, Iteration 7 of 8` (dispatch 4, after Q-391 granted re-review). The section was true at b3ab97ab (dispatch 3's escalation) and was not updated for passes 6 and 7, although `:6` and `:12` of the same doc describe dispatch 4.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-dev-cycle-one-decision-entries.md:6-23`

---

## Claim 25: "`docs/dev-cycle.md`, the policy paragraph: "the orchestrator files one merge entry ... holding `--check`'s output, and merges only on your `[1] merge`""

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotation (with its elision); does not judge the doc's claim that the paragraph is now incomplete.
**Legibility-target:** for-orchestrator-synthesis

`docs/dev-cycle.md:28-30`: `orchestrator files one merge entry (\`merge-STEM-SHA12\`, or \`merge-gate-STEM-SHA12\` when the change touches the gate's own code) holding \`--check\`'s output, and merges only on your \`[1] merge\`.`

**Evidence:** `docs/dev-cycle.md:24-36`

---

## Claim 26: "A gate unit could let `--approved` read a merge entry's `[4]` ... It changes `approval()` in `scripts/build-loop.sh` and `ANSWER_AWK`'s option rule (gate code)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:117`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two named locations and their gate-code status; does not establish that no other reader (ANSWERS_FILE_AWK shares OPTION_AWK) would need a change.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1173` `ANSWER_AWK="$OPTION_AWK"'` (the option rule is OPTION_AWK, which ANSWER_AWK starts with), `scripts/build-loop.sh:1766` `approval() {`; both paths match GATE_CODE (Claim 14).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1152-1173`, `scripts/build-loop.sh:1766-1787`

---

## Claim 27: Step 0.1 rider: "of `docs/` and each other top-level directory the installer does not read, give a count ...; it reads `devcontainer-config/` and the paths `CLAUDE_HOME_SRC` names in `devcontainer-config/install.sh`, `global-instructions/CLAUDE.md` among them"

**Location:** `skills/dev-cycle/SKILL.md:308-311`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installer's inputs as Claim 18 quotes them; does not establish the release entry's other counting rules.
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/install.sh:146` `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` and PAYLOAD under `devcontainer-config/` (`:121`, `:490`).

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:146`, `devcontainer-config/install.sh:486-510`

---

## Claim 28: Step 7: "`unrecognized`: the record and the final message, but on an entry offering [4] it re-dispatches as `done` (the loop reads the answer from the default branch: a [4] has it apply ALT; `--approved` reads only [1], for one tip, so the new tip gets its own merge entry)" with Applied "`redispatch` on an entry offering [4]", taking the opening's re-dispatch route and step 10's send-back line ("an answers file's answer: its PATH:LINE added")

**Location:** `skills/dev-cycle/SKILL.md:988-991`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `--check-answer` gives a [4] (any spelling) as `unrecognized`, with ` from PATH:LINE` for an answers file; that approval() accepts option 1 only and only for the heading's SHA12; that a `Q-NNN=redispatch` item feeds step 7's opening rule (`:820-825`) and step 10; does not establish that the loop's own prompt says what a [4] means (`loop_prompt`, `scripts/build-loop.sh:2236-2262`, has no [4] or "Answered for you" text: the loop learns ALT only by reading the entry the step 10 line names).
**Legibility-target:** for-orchestrator-synthesis

The option probe (Claim 13) prints `unrecognized` for `[4] merge with ALT`, `4` and `**[4]**`; approval()'s `"keep $1") ;;` and heading check `[[ "$ANSWER_HEADING" == "$1 · $s" ]]` (`scripts/build-loop.sh:1774`, `:1781`) tie approval to option 1 and one TIP12. Step 7's opening (`skills/dev-cycle/SKILL.md:820-825`): `once every such ID is on its \`Applied:\` line, the last one applied asked for a re-dispatch (its item reads \`Q-NNN=redispatch\`, below), the brief is still open and no subagent of this session runs it, step 10 re-dispatches it`. Step 10 (`:1237-1238`): `"Answered for you: Q-NNN, ..., read from the default branch's questions files." (an answers file's answer: its PATH:LINE added)`, and check_answer prints `"$fr $a from $src"` for an open entry an answers file answers (`scripts/lib/dev-cycle-read.sh:1382`).

**Evidence:** `skills/dev-cycle/SKILL.md:816-829`, `skills/dev-cycle/SKILL.md:984-998`, `skills/dev-cycle/SKILL.md:1235-1243`, `scripts/build-loop.sh:1766-1787`, `scripts/lib/dev-cycle-read.sh:1322-1385`, option-awk-probe.txt

---

## Claim 29: Step 9 and the final message: ""Q-NNN merge", the option's whole label, "merge" alone being [1]"; a batch "nor answers a [4]"; "Write each as `Q-NNN: [N]`" (a [4] thus read `unrecognized` and re-dispatched); final message marks "a merge entry's [1] ... "merge approved in session: merges next iteration", a [4] "re-dispatch with ALT, in session""; wait rule "step 7 acts on it next"

**Location:** `skills/dev-cycle/SKILL.md:1166`, `:1170`, `:1268`, `:1279`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the consistency of these session-answer rules with what step 7 and the gate do with `Q-NNN: [4]` and `Q-NNN: [1]` once landed through `--answered`; does not establish that `--cycle-diff` checks the option an `--answered` line carries (it does not: QDIFF_AWK skips any ID in `ok` whole).
**Legibility-target:** for-orchestrator-synthesis

A committed `Q-NNN: [4]` reads `unrecognized` (Claim 13), which on an entry offering [4] is re-dispatched (`skills/dev-cycle/SKILL.md:989`), so "re-dispatch with ALT" and "acts on it next" describe what follows; a `Q-NNN: [1]` reads `keep` and merges. `scripts/build-loop.sh:2475`: `if ((id in ok) || o[id] == nw[id]) continue`, so an `--answered` ID's new answer line passes whatever its option.

**Evidence:** `skills/dev-cycle/SKILL.md:1161-1174`, `skills/dev-cycle/SKILL.md:1262-1281`, `scripts/build-loop.sh:2467-2482`

---

## Claim 30: The "one decision" test case pins the Rules bullet, step 7's new lines, the removed bundling sentences and the three riders, and passes

**Location:** `test/scripts/build-loop-orchestrator.bats:507-538`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this case passing at 538eb49f and its pins being substrings of the skill (and its negative greps holding); does not establish behaviour beyond wording (the pins are substring checks).
**Legibility-target:** for-orchestrator-synthesis

`timeout 600 bats test/scripts/build-loop-orchestrator.bats -f 'one decision'`, cwd the worktree, 2026-12-02T06:26:38Z, exit 0: `ok 1 SKILL.md files one decision per owner entry, answerable from one screen, and carries the three riders (brief 2026-11-26-dev-cycle-one-decision-entries)`. Its negative pins `! grep -nF 'never one entry per Idea'`, `! grep -nF 'so [1] accepts the pick'` and `! grep -nF "STEM's pick"` (`:523-524`, `:534`) hold; the full six-suite run (Claim 21) also passes with it.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:507-538`, bats-one-decision.txt (scratchpad log directory)

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- **Claim 19** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:73`): the Riders section still describes the step 0.1 rider as counting directories "`/opt/claude-workflows` does not hold"; the skill (`skills/dev-cycle/SKILL.md:308-311`) and the doc's own `:68` key it on what the installer reads. Reword to "each other top-level directory the installer does not read".
- **Claim 21** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:101`): "233 of 233" predates dispatch 4's merge of main; the six suites now hold and pass 247.
- **Claim 24** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:109`): "Five passes ... Fact-check runs: 1, 1, 1, 1, 1" predates passes 6 and 7; the rubric reads seven passes, `1, 1, 1, 1, 1, 1, 1`.

### Mostly Accurate
- **Claim 10** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:29`): the `> ` prefixing is right, but lines 1206 and 1215 of `scripts/build-loop.sh` are status_fields code; cite 131, 1244 and 1282.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved at the path named at the end of this prompt, in the code-fact-check skill's format, first line `Commit: 538eb49f`.
- Answered: yes; all seven listed claim areas checked, seven claims in executed mode (option-rule probe, migrations check and rider counterfactual, line counts, failure-pattern grep, the pinned case, the six suites).
- Out of scope: `docs/reviews/` records (not under review, read only for Claim 24); commit messages; behaviour of a re-dispatched loop after a [4] (needs a live loop run).
- Escalate: Claim 28's scope residue: `loop_prompt` (`scripts/build-loop.sh:2236-2262`) carries no definition of a [4] answer, so a re-dispatched loop learns to apply ALT only by reading the merge entry the step 10 line names. A design note for the author, not a fact error.
- Decisions I made: counted Q-376's "7 lines" as six lettered answers plus "Park the rest" (Claim 4, Medium); verdicted Claim 10 Mostly accurate, not Incorrect, because the mechanism is right and only two navigation line numbers are wrong; kept execution logs in the session scratchpad, not `docs/reviews/execution-logs/`, because the brief allows editing only this report.
