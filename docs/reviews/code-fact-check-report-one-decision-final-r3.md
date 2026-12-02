Commit: 538eb49f

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-11-26-dev-cycle-one-decision-entries (branch feat/dev-cycle-one-decision-entries)
**Scope:** `git diff refs/heads/main...HEAD -- skills test docs/working` at HEAD 538eb49f (docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md, skills/dev-cycle/SKILL.md, test/scripts/build-loop-orchestrator.bats); final confirming pass, replicate 3 of 3
**Checked:** 2026-12-02
**Total claims checked:** 30
**Summary:** 25 verified, 2 mostly accurate, 3 stale, 0 incorrect, 0 unverifiable

Execution logs: the brief allows edits to this report only, so captured output lives in the session scratchpad, `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/fc-r3-logs/` (named per claim below), not under `docs/reviews/execution-logs/`.

Hallucination-pattern log read first. The one entry closest to this branch (`build-loop.sh --check-answer` named when the option is `scripts/dev-cycle.sh`'s, 2026-11-26) does not recur: the research doc attributes `--check-answer` to `ANSWER_AWK` in `scripts/lib/dev-cycle-read.sh` and the approval path to `approval()` in `scripts/build-loop.sh` (research :29, :54), both correct (`scripts/dev-cycle.sh:223` `--check-answer) check_answer "$a" ;;`; `scripts/build-loop.sh:1766` `approval() {`).

---

## Claim 1: "Q-385 (table after about 50 fenced, quoted lines), Q-386 (after about 80), Q-388 (after about 70)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:23`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the count of fenced or `>`-quoted lines (fence markers included) above each entry's `| Option` row in the questions files at 47cabb98; does not establish which counting rule the author used, so a different rule (all lines above the table) gives other figures.
**Legibility-target:** for-author

Counted with an awk pass over `git show 47cabb98:docs/working/questions-archive.md` and `questions.md` (command: per entry, count lines inside ``` fences or starting `>` before the first `^| Option` line; cwd the worktree; exit 0; 2026-12-02T06:2xZ). Results (paraphrased — no quote available because the figures are computed counts, not file text): Q-385 40 quoted/fenced lines + 4 fence markers = 44 (table at line +75 of the entry); Q-386 67 + 4 = 71 (+106); Q-388 63 + 4 = 67 (+98). Q-385 and Q-388 fit "about 50" and "about 70"; Q-386's "about 80" overstates 71. The direction (tables under tens of quoted lines) holds; the research doc's own line 10 says "up to seventy", which matches the measurement better. Precise version: about 45, 70 and 65.

**Evidence:** `docs/working/questions-archive.md` (at 47cabb98) entries `### Q-385`, `### Q-386`; `docs/working/questions.md` (at 47cabb98) `### Q-388`

---

## Claim 2: "Q-386 already answered the board loop's question from the owner's Q-384 words in one line, with no second entry."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Q-386 entry's text at 47cabb98; does not establish that no other entry anywhere asked the same question.
**Legibility-target:** for-orchestrator-synthesis

Q-386's body at 47cabb98 (archive, entry line 20): "`- **The loop's question, which I have not made a separate entry:** ... I read your Q-384 words, "full review-fix-loops on the changes that skipped it", as [1], and the later loops' briefs say so. One line from you changes it.`"

**Evidence:** `docs/working/questions-archive.md` (47cabb98) `### Q-386`, its 20th line

---

## Claim 3a: Q-376 held 28 Ideas in one entry, lettered with defaults, as the Ideas audit suggested (line 362); B12 could not be answered; A1-A6's no-signal line had not read `docs/working/feedback/`; A4 was wrong per philosophy-research F-008

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Q-376 entry text, the audit doc's line 362 and F-008's existence at 47cabb98; does not establish F-008's content beyond its title and Q-376's description of it.
**Legibility-target:** for-orchestrator-synthesis

Q-376 asks "Twenty-eight roadmap Ideas need a word from you ... Take my default for each (drop 6, park 14, wait on 8)" with lines A1-A6, B1-B12, C1-C8. Audit doc line 362 (47cabb98): "One question could cover them: each line below, numbered, with a default ... a single judgment entry". Q-376's record: "B12: no, I don't know what that is" and "**A1 to A6 are not dropped.** ... not the feedback files themselves ... A4 was wrong as worded: philosophy-research F-008 (2026-11-01) asked for a per-repo setting of that kind". `docs/working/feedback/philosophy-research.md:61` `### F-008 · self-merge-floor-refuses-routine-research-output`.

**Evidence:** `docs/working/questions-archive.md` (47cabb98) `### Q-376`; `docs/working/research-2026-11-25-roadmap-ideas-audit.md:362`; `docs/working/feedback/philosophy-research.md:61`

---

## Claim 3b: "The owner answered 7 lines"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:24`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the count of Ideas Q-376's answer line and recorded words answer individually; does not establish what the author counted as a "line".
**Legibility-target:** for-author

Q-376's answer line: "`Q-376: [2] B1 no, B2 yes, B5 yes, B7 read, B10 yes, B12 no; A1-A6 not dropped (the owner asked a question back); the rest parked`"; the recorded words: "B1: ... B2: yes absolutely. B5: yes. B7: let it read. B10: yes. B12: no, I don't know what that is. Park the rest for now." Six Ideas are answered by name (B1, B2, B5, B7, B10, B12), one of them (B12) the one "could not answer". Seven fits only if "park the rest" counts as a line. The brief carries the same figure. Precise version: "answered six lines by name, one of which (B12) it could not answer, and parked the rest".

**Evidence:** `docs/working/questions-archive.md` (47cabb98) `### Q-376`, answer and **Recorded 2026-11-25** lines

---

## Claim 4: "philosophy-research F-007 ("judgment-entry-buries-the-decision"): an entry referring to sixteen sub-decisions held elsewhere."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers F-007's heading and its Context/Observed lines; does not establish anything about Q-133 beyond what F-007 records.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/feedback/philosophy-research.md:53` `### F-007 · judgment-entry-buries-the-decision`; :55 "Its options were "answer D1–D16 first" ..."; :57 "D1–D16 are buried in an enormous markdown sheet".

**Evidence:** `docs/working/feedback/philosophy-research.md:53-58`

---

## Claim 5: "`--check-answer` finds the entry by its `### Q-NNN` heading, reads the first `**Needs:**` line for Status and Opened, and the first line, outside fences, that starts `Q-NNN:` (or `- Q-NNN:`) or `**Answer`; any `#`/`##`/`###` line outside a fence ends the entry."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ANSWER_AWK's heading, header, answer and entry-end rules; does not establish the answers-file path (ANSWERS_FILE_AWK) and the `**Answer` label is precisely `**Answer:`, `**Answer (` or `**Answered` (any case), not any `**Answer` prefix.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/dev-cycle-read.sh:1174-1178, 1182-1183, 1194-1197
function heading(l,   h) {
  if (substr(l, 1, 4) != "### ") return 0
  h = substr(l, 5)
  return h == id || index(h, id " ") == 1 || index(h, id "\t") == 1
}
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
(excerpt ends :1197; enclosing ANSWER_AWK continues to :1214 — read)
```

The header block takes `**Status:** ` and `**Opened:** ` fields from the first Needs line only (`!header` guard, :1185-1193); END prints `open` unless the Status is ANSWERED (:1213).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1173-1214`

---

## Claim 6: "`--approved` compares only the heading text with `merge-[gate-]STEM-SHA12`."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how `approval()` identifies the entry (exact heading `Q-NNN · merge[-gate]-STEM-SHA12`); does not establish the rest of `--merge`'s checks, and "only" is about identification: it also requires the answer to read `keep`.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/build-loop.sh:1767-1782
  local r s="merge-" g=""
  [[ -z "${VERDICT[gate]}" ]] || { s="merge-gate-"; g=" (the merge changes the gate's own code)"; }
  s+="${VERDICT[stem]}-${VERDICT[tip]:0:12}"
  ...
  [[ "$ANSWER_HEADING" == "$1 · $s" ]] \
    || { MERGE_WHY="$1 approves no merge of this tip: its heading must read \"$1 · $s\"$g"; return 1; }
```

**Evidence:** `scripts/build-loop.sh:1759-1783`

---

## Claim 7: "`--cycle-diff` compares, per entry, only key lines: heading, Needs lines, answer lines (same labels), outside fences, in file order."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers QKEYS_AWK's key-line extraction and QDIFF_AWK's comment on order; does not establish the `m` (migration-mark) lines, which are a fourth kind kept apart from the comparison.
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

`scripts/build-loop.sh:2409` "An entry's key lines are compared in file order".

**Evidence:** `scripts/build-loop.sh:2388-2407`, `scripts/build-loop.sh:2408-2470`

---

## Claim 8: "`questions.sh index` takes ID, slug, route, Opened and Status from the heading and Needs lines, and its summary from the first prose line after them (it does not track fences)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `parse_entries` as `render_index` calls it; does not establish `check`'s other readers. "Prose line" means non-blank and not starting `**`, `###` or `<`.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/questions.sh:236-246, 260
/^### Q-[0-9]+ / { flush(); line = $0; sub(/^### /, "", line); split(line, parts, " · "); id = parts[1]; slug = parts[2]; want_summary = 1; next }
...
want_summary && status != "" && /[^[:space:]]/ && !/^\*\*/ && !/^###/ && !/^</ {
```

No fence state is kept in the program (`scripts/questions.sh:222-282`, read whole). A `Q-NNN:` answer line is not excluded, so it becomes the summary when it sits under Needs, as the claim says.

**Evidence:** `scripts/questions.sh:220-282`, `scripts/questions.sh:522-559`

---

## Claim 9: "Answers are written directly under the Needs line (Q-385, Q-386, Q-374 and step 0.1's close all do)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:34`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named archive entries at 47cabb98; does not establish that every answered entry follows this placement (none of the readers requires it).
**Legibility-target:** for-orchestrator-synthesis

At 47cabb98 each entry's third line is the answer: Q-374 "`Q-374: met — image 26824ebe... holds the gate code of main 26824ebe...`" (Q-374 is `image-lag`, step 0.1's close), Q-385 "`Q-385: [1]`", Q-386 "`Q-386: [1]`".

**Evidence:** `docs/working/questions-archive.md` (47cabb98) lines 11214-11216, 11128-11130, 11011-11013

---

## Claim 10a: "`--marker` prefixes every line with `> `, an empty one with a bare `>`" (so no quoted line is a heading, Needs or answer line)

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `--marker`'s body prefixing and the three readers' column-0 anchors; does not establish what a hand-quoted line the orchestrator writes looks like (skill prose governs that).
**Legibility-target:** for-orchestrator-synthesis

```perl
# scripts/build-loop.sh:1282
      print $s eq "" ? ">\n" : "> $s\n";
```

ANSWER_AWK's answer test is `index(line, id ":") == 1` after stripping only `- ` (`scripts/lib/dev-cycle-read.sh:1195-1196`); QKEYS_AWK and parse_entries anchor `^###`, `^\*\*Needs` and `^Q-` at column 0 (quoted in claims 5, 7, 8).

**Evidence:** `scripts/build-loop.sh:124-135`, `scripts/build-loop.sh:1235-1285`

---

## Claim 10b: "`scripts/build-loop.sh` lines 131, 1206, 1215"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:35`
**Type:** Reference / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cited line numbers at HEAD and at 5be5d979; does not affect the mechanism (claim 10a).
**Legibility-target:** for-author

Run: `git show "${c}:scripts/build-loop.sh" | grep -nF -e 'each line prefixed' -e '"> "-prefixed' -e 'print $s eq ""'` for c in 5be5d979^, 5be5d979, c17bcbb8, c6c5f843, 47cabb98, HEAD (cwd the worktree, exit 0, 2026-12-02). At 5be5d979 the hits are 131, 1215 and the code line 1253 (1206 was the comment then at today's 1235: "`with "> ", and the questions readers anchor at column 0`"). From the main merge c6c5f843 on, they are 131, 1244 and code 1282; at HEAD line 1206 is `--status` code (`STATUS=([line]="ok $a new review - absent ...`), 1215 `[[ "$POLICY" == self-merge && ...`. Fix: "lines 131, 1235, 1244 (code at 1282)".

**Evidence:** `scripts/build-loop.sh:131`, `scripts/build-loop.sh:1235`, `scripts/build-loop.sh:1244`, `scripts/build-loop.sh:1282`

---

## Claim 11: "So moving the table above the quoted material changes no key line and no key-line order: none of the three readers sees a difference."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `--check-answer` (ANSWER_AWK), `--cycle-diff`/`--land-cycle` (QKEYS_AWK/QDIFF_AWK) and `questions.sh index` (parse_entries) on entries written in the new order, given the answer sits under Needs and quoted text is fenced or `> `-prefixed; does not establish behaviour when an orchestrator writes loop text at column 0 against the Rules (the Rules bullet forbids it), nor `--main-log`'s ANSWERS_AWK, which reads commit hunks rather than entry order.
**Legibility-target:** for-orchestrator-synthesis

The moved material is table rows (start `|`), `**If you say no:**`/`**How it was reviewed:**`-style lines (start `**` but not `**Needs:**` or `**Answer`), `- **Blocks:**`-style closing lines, fences and `> ` lines. None matches ANSWER_AWK's heading/Needs/answer tests (claim 5), QKEYS_AWK's `h`/`n`/`a` tests (claim 7), or becomes parse_entries' summary ahead of the question, which still follows the Needs line (claim 8) (paraphrased — no quote available because the conclusion is inferred from the three programs quoted in claims 5, 7 and 8).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1173-1214`, `scripts/build-loop.sh:2396-2407`, `scripts/questions.sh:220-282`

---

## Claim 12: "`--check-answer` reads `[4]` as `unrecognized`, and `approval()` in `scripts/build-loop.sh` merges only on `keep` (option 1) for the one TIP in the heading." / "`--check-answer` prints only `unrecognized Q-NNN` (and `from PATH:LINE` for an answers file) for a [4]"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:54-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers OPTION_AWK's reading of `[4]`, `4`, `**[4]** merge with X`, `merge` and `[1]`-forms, check_answer's output shapes and approval()'s case; does not establish what a loop does with the answer once re-dispatched.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/dev-cycle-read.sh:1159-1163
  s = tolower(span); sub(/^[ \t*]+/, "", s)
  if (substr(s, 1, 3) == "[1]") return "keep"
  if (substr(s, 1, 3) == "[2]") return "drop"
  if (substr(s, 1, 3) == "[3]") return "done"
  if (!match(s, /^(1|2|3|keep|drop|done)/)) return "unrecognized"
(excerpt ends :1163; enclosing option() continues to :1170 — read)
```

```bash
# scripts/lib/dev-cycle-read.sh:1386 (end of check_answer)
  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi
# scripts/build-loop.sh:1773-1774
  case "$r" in
    "keep $1") ;;
```

Executed: `timeout 30 bash -c 'set -euo pipefail; source scripts/lib/dev-cycle-read.sh; for a in ...; do awk -v s="$a" "$OPTION_AWK"' BEGIN { print option(s) }'; done'`, cwd the worktree, exit 0, 2026-12-02T06:27:34Z: `[4]`, `4`, `**[4]** merge with X`, `[4] merge with X`, `merge`, `merge with X` → unrecognized; `[1]`, `1`, `keep`, `[1] merge` → keep.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1155-1171`, `scripts/lib/dev-cycle-read.sh:1324-1387`, `scripts/build-loop.sh:1766-1783`, fc-r3-logs/option-awk.txt

---

## Claim 13: "a change to gate code (GATE_CODE in `scripts/lib/dev-cycle-read.sh`, whose merge takes a `merge-gate-` entry)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:56`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers GATE_CODE's definition and `approval()`'s `merge-gate-` heading; does not establish every reader of GATE_CODE.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1052` `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'`; `scripts/build-loop.sh:1768` `[[ -z "${VERDICT[gate]}" ]] || { s="merge-gate-"; ...`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1052`, `scripts/build-loop.sh:1768`

---

## Claim 14: "Step 8's pointer was not added: a pin in `test/scripts/build-loop-orchestrator.bats` holds its sentence whole" (also Gotchas: the sentence "is pinned whole")

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:63`, `:101`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pin's existence; does not establish that a pointer could not have been added elsewhere in step 8.
**Legibility-target:** for-orchestrator-synthesis

`test/scripts/build-loop-orchestrator.bats:724` `"An owner call holds an item only when a questions-file entry asks it: a call any step produces is filed this iteration (the Rules' \"Attention is the budget\"), and one no entry asks holds nothing." \`

**Evidence:** `test/scripts/build-loop-orchestrator.bats:724`

---

## Claim 15: "Rider "review by choice:" sits after step 8's brief-lines block: inside it, it changes the `brief` convention's fingerprint (`scripts/lib/migrations.sh check` refused)" / "The `brief` convention is fingerprinted from step 8's block between "For each, write" and "line a loop's merge changes."; a sentence inside it needs a migration registry line in gate code."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:69`, `:102`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fingerprint window, the rider's position after it, and `check`'s refusal of a sentence moved inside; does not establish the other four conventions' sources.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/migrations.sh:105
out="$(awk '/^### 8\. Build briefs$/ { s = 1; next } s && /^### / { exit } s == 1 && /^For each, write `docs\/working\/briefs\// { s = 2 } s == 2 { print } s == 2 && /line a loop.s merge changes\./ { e = 1; exit } END { exit !e }' \
```

The block ends at `skills/dev-cycle/SKILL.md:1050` ("`Status:` line a loop's merge changes. Move the item..."); the rider is at :1052-1053. Probe: copied the skill into a fresh `mktemp -d` dir under the scratchpad, ran `timeout 60 bash scripts/lib/migrations.sh check DIR` (exit 1 either way, since the probe dir lacks the other conventions' sources) before and after moving the rider sentence into the block; the base output holds 0 `refuse brief` lines, the mutant 1: "refuse brief: its source's fingerprint is 5c7e2deb54442f77, its newest registry line's e46e5dd05e85ad95: the convention changed". `scripts/lib/` is in GATE_CODE (claim 13). Probe dir removed.

**Evidence:** `scripts/lib/migrations.sh:104-106`, `skills/dev-cycle/SKILL.md:1029-1053`, fc-r3-logs/mig-probe-base.txt, fc-r3-logs/mig-probe-mut.txt

---

## Claim 16: "The release entry's count rule keys on what the installer reads (`devcontainer-config/` and `CLAUDE_HOME_SRC` in `devcontainer-config/install.sh`), not on `/opt/claude-workflows`: keyed on the image, `global-instructions/CLAUDE.md` ... would have been counted, not listed"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:74`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers CLAUDE_HOME_SRC, PAYLOAD and the image copy; does not establish that the installer reads all of `devcontainer-config/` (it installs the PAYLOAD items under it), which only makes the skill's rule list more than it needs.
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/install.sh:146` `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`; `:121` `PAYLOAD=(devcontainer.json Dockerfile ... egress claude-home)`; `devcontainer-config/Dockerfile:508` `COPY claude-home/ /opt/claude-workflows/`. The image holds the assembled claude-home, whose entries are basenames (`install.sh:1493` `for item in "${CLAUDE_HOME_SRC[@]}"; do CLAUDE_HOME_NAMES+=("$(basename "$item")"); done`), so `/opt/claude-workflows` has `CLAUDE.md` but no `global-instructions/` directory.

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:141-146`, `devcontainer-config/install.sh:1489-1493`, `devcontainer-config/Dockerfile:508`

---

## Claim 17: "step 0.1 (a count for `docs/` and each other top-level directory `/opt/claude-workflows` does not hold, `devcontainer-config/` still listed because the installer reads it)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:79`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this Riders-section description against the skill's rider at HEAD; does not affect the skill text (claim 22), which is right.
**Legibility-target:** for-author

The skill's rider now keys on the installer, not the image: `skills/dev-cycle/SKILL.md:308-311` "(of `docs/` and each other top-level directory the installer does not read, give a count, not its paths; it reads `devcontainer-config/` and the paths `CLAUDE_HOME_SRC` names in `devcontainer-config/install.sh`, `global-instructions/CLAUDE.md` among them)". The same research doc's line 74 says the rule was moved off `/opt/claude-workflows` (security pass 1, finding 1); line 79 still describes the earlier keying. Fix: "each other top-level directory the installer does not read".

**Evidence:** `skills/dev-cycle/SKILL.md:307-311`, `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:74`

---

## Claim 18: "`skills/dev-cycle/SKILL.md` goes from 1250 lines (main at 47cabb98) to 1282: net +32 ... the 21-line Rules bullet"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:83`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two line counts and the Rules bullet's length; does not establish the "+5" attributed to the riders, which mixes rider text with pointer rewrites in the same hunks.
**Legibility-target:** for-orchestrator-synthesis

`git show 47cabb98:skills/dev-cycle/SKILL.md | wc -l` → 1250; `wc -l skills/dev-cycle/SKILL.md` → 1282 (cwd the worktree, exit 0, 2026-12-02). The bullet runs `skills/dev-cycle/SKILL.md:116-136`, 21 lines (`- **One decision per entry** (the global instructions' ...` to `reason, a quote keeping its PATH:LINE.`).

**Evidence:** `skills/dev-cycle/SKILL.md:116-136` (command output recorded inline above; no separate log)

---

## Claim 19: "`bash scripts/lib/migrations.sh check` exits 0."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the check at HEAD 538eb49f in this worktree; does not establish it on the merge result with a moved main.
**Legibility-target:** for-orchestrator-synthesis

`timeout 120 bash scripts/lib/migrations.sh check`, cwd the worktree, exit 0, 2026-12-02T06:25:53Z, no output (captured, 0 bytes).

**Evidence:** `scripts/lib/migrations.sh:40`, fc-r3-logs/migrations-check.txt

---

## Claim 20: "Ran: [six suites] ... (the suites that read the skill): 233 of 233 pass."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:107`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six named suites' test count at each commit and their pass state at HEAD; does not establish the health check or the hermeticity lint the same line names.
**Legibility-target:** for-author

The line was written at 5be5d979 (`git log -S'233 of 233'`), when the six suites held 233 `@test` cases (also at dcb0cf3b and c17bcbb8); from 983413a8 on (after the main merge c6c5f843) they hold 247 (`bats --count`: 61 + 60 + 15 + 18 + 9 + 84). The doc's "Last verified: 2026-12-01 (dispatch 4)" footer dates the file after the count changed. The pass half holds: `timeout 590 bats` over the six files, cwd the worktree, 2026-12-02T06:27:06Z-06:29:19Z, exit 0, output `1..247`, 247 `ok`, 0 `not ok`. Fix: "247 of 247".

**Evidence:** `test/scripts/build-loop-orchestrator.bats`, `test/questions-doc.bats`, `test/scripts/convention-migrations.bats`, `test/scripts/build-loop-free.bats`, `test/scripts/build-loop-health-prep.bats`, `test/scripts/build-loop-check.bats`, fc-r3-logs/six-suites.txt

---

## Claim 21: "Five passes, over the 3-iteration cap ...; decision `escalate` ... Fact-check runs: 1, 1, 1, 1, 1. Tokens: about 3.3M across five passes"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:115`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the section's pass count and fact-check-run line against the branch's review records; does not establish token totals.
**Legibility-target:** for-author

The branch now holds pass 6 and pass 7 records (`docs/reviews/code-fact-check-report-one-decision-pass6.md`, `...-pass7.md`; commits a5b40578 "code-review pass 6", 538eb49f "code-review pass 7"), and the rubric reads `docs/reviews/code-review-rubric-2026-12-01-feat-dev-cycle-one-decision-entries.md:8` "`Fact-check runs: 1, 1, 1, 1, 1, 1, 1`". The same doc's lines 12, 55 and 83 already speak of dispatch 4 and passes 6-7; this section still describes dispatch 3's escalation only.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-dev-cycle-one-decision-entries.md:8`, `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:113-115`

---

## Claim 22: "`docs/dev-cycle.md`, the policy paragraph: "the orchestrator files one merge entry ... holding `--check`'s output, and merges only on your `[1] merge`" stays true but is now incomplete"; Q-391 answer as quoted (line 52)

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:52`, `:119`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted words in docs/dev-cycle.md and Q-391 at 47cabb98; does not establish the owner's intent beyond the recorded text.
**Legibility-target:** for-orchestrator-synthesis

`docs/dev-cycle.md:27-30` (47cabb98) "Under `review`, the orchestrator files one merge entry (`merge-STEM-SHA12`, ...) holding `--check`'s output, and merges only on your `[1] merge`." Q-391's answer (archive, 47cabb98): "`Q-391: [2], amended. ... I'd like to see the specific alternative written like as a 4: merge with (alternate phrasing) more often ... [1] merge still accepts the pick in one answer. Note for the loop: step 7 reads a merge entry's [4] as unrecognized and --merge --approved takes option 1 only`" — matches the research doc's paraphrase.

**Evidence:** `docs/dev-cycle.md:27-30`, `docs/working/questions-archive.md` (47cabb98) `### Q-391`

---

## Claim 23: Rules bullet: owner words count only "in a questions file's answer line, an answers file (`docs/human-author/answers-*`) or a `docs/decisions/` record"

**Location:** `skills/dev-cycle/SKILL.md:127-129`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the answers-file path form against `answers_index`; does not establish how the orchestrator reads a `docs/decisions/` record (prose rule, no code).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1266` `[[ "$p" == docs/human-author/answers-* && "$p" != docs/human-author/answers-*/* ]] || continue`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1246-1277`

---

## Claim 24: Step 0.1 rider: "it reads `devcontainer-config/` and the paths `CLAUDE_HOME_SRC` names in `devcontainer-config/install.sh`, `global-instructions/CLAUDE.md` among them"

**Location:** `skills/dev-cycle/SKILL.md:308-311`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers CLAUDE_HOME_SRC's contents and that the installer's payload comes from `devcontainer-config/`; does not establish that every file under `devcontainer-config/` is installed (only PAYLOAD items and install.sh itself are), which errs toward listing.
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/install.sh:146` `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`; `:57-58` "Both targets install COMMITTED content (HEAD, via git archive): every devcontainer-config/ PAYLOAD item and the seven ~/.claude sources." `docs/` is in neither.

**Evidence:** `devcontainer-config/install.sh:57-58`, `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:146`

---

## Claim 25: Step 7: "`unrecognized`: the record and the final message, but on an entry offering [4] it re-dispatches as `done` (the loop reads the answer from the default branch: a [4] has it apply ALT; `--approved` reads only [1], for one tip, so the new tip gets its own merge entry)"

**Location:** `skills/dev-cycle/SKILL.md:988-991`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate side: `[4]` reads `unrecognized`, and `approval()` accepts only `keep` under a heading carrying the tip's SHA12; "[1]" here means option 1, which `[1]`, `1` or `keep` all express. Does not establish the loop-side reading of ALT (prose; no script reads `Applied:` or `redispatch`, `grep` finds neither in `scripts/build-loop.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`).
**Legibility-target:** for-orchestrator-synthesis

See claim 12's quotes and execution (`[4]` → unrecognized; `[1]`, `1`, `keep` → keep) and claim 6's heading compare (`"$1 · $s"`, `s` ending `${VERDICT[tip]:0:12}`). The step's opening (`skills/dev-cycle/SKILL.md:820-825`: "once every such ID is on its `Applied:` line, the last one applied asked for a re-dispatch (its item reads `Q-NNN=redispatch`) ... step 10 re-dispatches it") and :997 ("`noted` (`unrecognized`, but `redispatch` on an entry offering [4])") route the Applied item consistently.

**Evidence:** `skills/dev-cycle/SKILL.md:814-829`, `skills/dev-cycle/SKILL.md:961-998`, `scripts/build-loop.sh:1766-1783`, fc-r3-logs/option-awk.txt

---

## Claim 26: Step 7 ready: "A review brief's merge entry names the pick in [1]'s cell and, if it needs the owner by the Rules' test, offers the loop's strongest other option written out as **[4] merge with ALT** ..., the body quoted below its table"; merge-entry body order (:892-893); blocked entry: "then the options table, then `--marker`'s lines verbatim" (:955)

**Location:** `skills/dev-cycle/SKILL.md:892-899`, `skills/dev-cycle/SKILL.md:906-916`, `skills/dev-cycle/SKILL.md:950-957`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the Rules bullet's one-screen order and with the gate's heading-only identification of merge entries; does not establish how a future entry is laid out in practice.
**Legibility-target:** for-orchestrator-synthesis

Rules :131-134 "the question, its `**If you say no:**` line, the lines needed to decide and the options table come first, then the grammar's closing lines; text quoted verbatim (gate lines, a marker body; not step 7's one-line reason) goes last"; step 7 :892-893 "(the lines named here above the table, the grammar's closing lines below it, then the TIP, `--check`'s lines and any marker body)" and :952-955 "`> Reason: REASON` ... then the options table, then `--marker`'s lines verbatim". Heading shapes unchanged (:887 `### Q-NNN · merge-STEM-SHA12`; :948-949 `blocked-STEM-N`/`stopped-STEM-N`).

**Evidence:** `skills/dev-cycle/SKILL.md:116-136`, `skills/dev-cycle/SKILL.md:886-916`, `skills/dev-cycle/SKILL.md:947-959`

---

## Claim 27: Step 9: "Q-NNN merge", the option's whole label, "merge" alone being [1]; ... "nor answers a [4]"; "Write each as `Q-NNN: [N]` ... while step 7 reads a committed "merge" as `unrecognized`"

**Location:** `skills/dev-cycle/SKILL.md:1165-1172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with the option reader (a committed `merge` or `merge with X` is `unrecognized`; `[4]` is `unrecognized`) and with the final message's batch offer (`[1]` only); does not establish the orchestrator's in-session translation, which is prose.
**Legibility-target:** for-orchestrator-synthesis

Executed reading in claim 12 (`merge` → unrecognized, `[1] merge` → keep). The batch offered is "`Q-235..237: [1]` or `all but Q-236: [1]`" (`skills/dev-cycle/SKILL.md:1260-1261`), so "nor answers a [4]" agrees with what is offered; an in-session `[4]` is written `Q-NNN: [4]` and reaches step 7 as `unrecognized`, which :988-991 re-dispatches on an entry offering [4].

**Evidence:** `skills/dev-cycle/SKILL.md:1161-1174`, `skills/dev-cycle/SKILL.md:1258-1263`, fc-r3-logs/option-awk.txt

---

## Claim 28: Step 10: "Answered for you: Q-NNN, ..., read from the default branch's questions files." (an answers file's answer: its PATH:LINE added)

**Location:** `skills/dev-cycle/SKILL.md:1237-1238`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that check_answer prints `from PATH:LINE` for an open entry an answers file answers, so the orchestrator has the PATH:LINE to add; does not establish an entry both answered in place and in a file (then only `RESULT Q-NNN` prints, and the questions file holds the answer).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1386` `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi`, `src` set at :1379 `fr="$res"; src="$p:$l"`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1370-1387`

---

## Claim 29: Final message: "each default the Rules' "One decision per entry" took ... with the words "one line from you, in session, overrules any of them"", "a [4] "re-dispatch with ALT, in session""

**Location:** `skills/dev-cycle/SKILL.md:1262`, `skills/dev-cycle/SKILL.md:1266`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 9's `--answered` handling and step 7's [4] route; does not establish anything executable.
**Legibility-target:** for-orchestrator-synthesis

:1266 "the `--answered` IDs (a merge entry's [1] marked "merge approved in session: merges next iteration", a [4] "re-dispatch with ALT, in session")"; :1278 "(step 7 acts on it next)" replaces "merges it next", consistent with a [4] not merging.

**Evidence:** `skills/dev-cycle/SKILL.md:1258-1282`

---

## Claim 30: The "one decision" bats case pins the Rules bullet, steps 3, 4b, 6, 7's new lines, the removed bundling sentences and the three riders, and passes

**Location:** `test/scripts/build-loop-orchestrator.bats:507-539`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case's pass at HEAD and that each pinned string is present in the skill (the case's `want` fails on any missing one); does not establish that the case would catch a rewording outside its pinned strings.
**Legibility-target:** for-orchestrator-synthesis

`timeout 600 bats test/scripts/build-loop-orchestrator.bats -f 'one decision'`, cwd the worktree, exit 0, 2026-12-02T06:25:53Z-06:25:54Z: "`ok 1 SKILL.md files one decision per owner entry, answerable from one screen, and carries the three riders (brief 2026-11-26-dev-cycle-one-decision-entries)`". The case's removed-text pins (`! grep -nF 'never one entry per Idea'`, `'so [1] accepts the pick'`, `"STEM's pick"`) hold, and `sect` reads a whole `### ` section (`test/scripts/build-loop-orchestrator.bats:24`).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:24`, `test/scripts/build-loop-orchestrator.bats:507-539`, fc-r3-logs/bats-one-decision.txt

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 10b** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:35`): `scripts/build-loop.sh` "lines 131, 1206, 1215" were right at 5be5d979; since the main merge they are 131, 1235, 1244 (code at 1282).
- **Claim 17** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:79`): the Riders section still keys the step 0.1 count on "`/opt/claude-workflows` does not hold"; the skill (and the doc's own line 74) key it on what the installer reads.
- **Claim 20** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:107`): "233 of 233" was the six suites' size at 5be5d979; they hold 247 since the main merge.
- **Claim 21** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:115`): "Five passes ... Fact-check runs: 1, 1, 1, 1, 1" predates dispatch 4; the rubric records seven passes (`Fact-check runs: 1, 1, 1, 1, 1, 1, 1`).

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:23`): Q-386's quoted block above its table is about 71 lines, not "about 80" (Q-385 ~44, Q-388 ~67).
- **Claim 3b** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:24`): Q-376's answer names six Ideas (B1, B2, B5, B7, B10, B12) plus "park the rest", not seven answered lines.

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved at the path named at the end of this prompt, in the code-fact-check skill's format, first line `Commit: 538eb49f`.
- Answered: yes — all seven focus claims checked; the gate-side claims (criterion 5, [4] reading, `--approved`, riders, migrations check, bats pins) verified, four stale and two imprecise statements in the research doc.
- Out of scope: docs/reviews/ records (not under review); design merit of the [4] route; whether a typed "merge" re-dispatching on a [4] entry is acceptable (the research doc names it as a residual).
- Escalate: nothing blocking; the four Stale research-doc lines (35, 79, 107, 115) are one-line doc fixes.
- Decisions I made: execution logs kept in the session scratchpad, since the brief allows editing only this report; "lines 131, 1206, 1215" verdicted Stale (true at 5be5d979, moved by the main merge) rather than Incorrect.
