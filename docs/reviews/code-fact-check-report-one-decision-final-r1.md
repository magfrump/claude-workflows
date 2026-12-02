Commit: 538eb49f

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-11-26-dev-cycle-one-decision-entries`)
**Scope:** `git diff refs/heads/main...HEAD -- skills test docs/working` at HEAD 538eb49f: `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md`, `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`
**Checked:** 2026-12-02 (UTC)
**Total claims checked:** 21
**Summary:** 19 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log read (`docs/reviews/hallucination-patterns.md`, 10 entries). Nearest logged pattern: "`build-loop.sh --check-answer` claimed ... but the option is `scripts/dev-cycle.sh`'s". No claim in this diff repeats it: the research doc ties `--check-answer` to `ANSWER_AWK` in `scripts/lib/dev-cycle-read.sh`, not to `build-loop.sh`.

Execution logs (scratchpad; this run may write no file but the report):
`/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/fc-r1-bats.txt`,
`/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/fc-r1-mig.txt`,
`/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/fc-r1-option.txt`.

---

## Claim 1: "Examples of today's shape: Q-385 (table after about 50 fenced, quoted lines), Q-386 (after about 80), Q-388 (after about 70). Q-386 already answered the board loop's question from the owner's Q-384 words in one line, with no second entry."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the table positions and the Q-386 one-line answer in `git show 47cabb98:docs/working/questions-archive.md`; does not establish that these entries were in `questions.md` (the research doc's "Files read" lists Q-388 under `questions.md`, and at 47cabb98 Q-388 is in the archive, an irrelevant location difference).

In the archive at 47cabb98, Q-385's options table starts at entry line 78, after fences opening at entry lines 28 and 52 and closing at 48 and 74. Q-386's table starts at entry line 107, after fences from 32 to 105. Q-388's starts at entry line 101, after fences from 28 to 97 (paraphrased — no quote available because these are line positions counted with `grep -n` over each entry, not a snippet). Q-386 entry line 21 reads: "`- **The loop's question, which I have not made a separate entry:** ... I read your Q-384 words, "full review-fix-loops on the changes that skipped it", as [1] ...`".

**Evidence:** `docs/working/questions-archive.md:11128-11213` (Q-385), `:11011-11127` (Q-386), `:11405-11509` (Q-388), all at 47cabb98
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "Q-376: 28 Ideas in one entry, lettered lines with defaults, as the Ideas audit suggested (... line 362). The owner answered 7 lines, could not answer B12 (its sentence did not say what it was), and A1-A6's "nothing has pointed at these" had not read `docs/working/feedback/`; A4 was wrong once it was read (philosophy-research F-008)."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each quoted fact against Q-376 in the archive and the audit doc at 47cabb98; does not establish the owner's intent beyond the recorded words.

The audit doc's line 362 begins "`One question could cover them: each line below, numbered, with a default ...`". Q-376's recording: "`"B1: I'd lean toward ... B2: yes absolutely. B5: yes. B7: let it read. B10: yes. B12: no, I don't know what that is. Park the rest for now."`" (seven statements), and "`**B12:** read as "nothing counts as accepted"; parked. The line did not say what it was.`" On A1-A6: "`the audit read this repo's code ... not the feedback files themselves. ... A4 was wrong as worded: philosophy-research F-008 (2026-11-01) asked for a per-repo setting of that kind`".

**Evidence:** `docs/working/questions-archive.md:10917-10980` (47cabb98), `docs/working/research-2026-11-25-roadmap-ideas-audit.md:362` (47cabb98), `docs/working/feedback/philosophy-research.md:61-67`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "`--check-answer` finds the entry by its `### Q-NNN` heading, reads the first `**Needs:**` line for Status and Opened, and the first line, outside fences, that starts `Q-NNN:` (or `- Q-NNN:`) or `**Answer`; any `#`/`##`/`###` line outside a fence ends the entry."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ANSWER_AWK's entry delimiting, header and answer-line rules; does not establish the answers-file path (`ANSWERS_FILE_AWK`, `check_answer`'s merge of the two sources), which this sentence does not describe.

The heading, Needs and entry-end rules match: "`heading($0) { count++; inside = (count == 1); ...`", "`/^(#|##|###) / { inside = 0; next }`", "`!header && /^\*\*Needs:\*\*/ { header = 1; ...`" (`scripts/lib/dev-cycle-read.sh:1184-1187`). The label is narrower than "starts `**Answer`": "`if (low !~ /^\*\*answer(:|ed| \()/) next`" (`scripts/lib/dev-cycle-read.sh:1201`) — only `**Answer:`, `**Answered` and `**Answer (`, any case. A line such as `**Answer note**` is not read. Precise version: "or a bold `**Answer:`, `**Answer (` or `**Answered` label (any case)". The section's conclusion (Claim 9) does not depend on the difference.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1173-1217`
**Legibility-target:** for-author

---

## Claim 4: "`--approved` compares only the heading text with `merge-[gate-]STEM-SHA12`."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how `approval()` identifies the entry (exact heading match); does not establish the other condition approval needs, an answer read as `keep`, which the sentence does not deny and Claim 10 covers.

```bash
# scripts/build-loop.sh:1768-1781
  [[ -z "${VERDICT[gate]}" ]] || { s="merge-gate-"; g=" (the merge changes the gate's own code)"; }
  s+="${VERDICT[stem]}-${VERDICT[tip]:0:12}"
  ...
  [[ "$ANSWER_HEADING" == "$1 · $s" ]] \
    || { MERGE_WHY="$1 approves no merge of this tip: its heading must read \"$1 · $s\"$g"; return 1; }
```
(excerpt ends :1781; enclosing `approval()` ends :1782 — read)

**Evidence:** `scripts/build-loop.sh:1759-1782`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "`--cycle-diff` compares, per entry, only key lines: heading, Needs lines, answer lines (same labels), outside fences, in file order."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers QKEYS_AWK's emitted lines and QDIFF_AWK's per-ID string comparison; does not establish the `m` (migration) lines or the image-lag `cleared` exception, which add cases but no new key-line kind.

"`fence($0) { next }`", "`/^### Q-[0123456789]+([ \t]|$)/ { ... print id "\t" f "\th\t" $0 ...`", "`/^\*\*Needs:\*\*/ { print id "\t" f "\tn\t" $0; next }`", "`{ t = $0; sub(/^- /, "", t); if (t ~ /^Q-[0123456789]+:/ || tolower(t) ~ /^\*\*answer(:|ed| \()/) print id "\t" f "\ta\t" $0 }`" (`scripts/build-loop.sh:2396-2407`). QDIFF_AWK concatenates them per ID in input order and compares: "`if ((id in ok) || o[id] == nw[id]) continue`" (`scripts/build-loop.sh:2475`).

**Evidence:** `scripts/build-loop.sh:2388-2484`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "`questions.sh index` takes ID, slug, route, Opened and Status from the heading and Needs lines, and its summary from the first prose line after them (it does not track fences): the question, unless a `Q-NNN:` answer line sits under Needs, and the same in either order."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `parse_entries` as `render_index` calls it; does not establish `questions.sh check`'s other readers.

`render_index` pipes `parse_entries "$file"` (`scripts/questions.sh:532-543`). `parse_entries` takes the summary from "`want_summary && status != "" && /[^[:space:]]/ && !/^\*\*/ && !/^###/ && !/^</`" (`scripts/questions.sh:254`), with no fence state anywhere in the program (`scripts/questions.sh:220-275`). A `Q-NNN:` line directly under Needs passes those tests and becomes the summary; table rows and quoted lines below the question are never reached once the question line sets `want_summary = 0`.

**Evidence:** `scripts/questions.sh:220-275`, `scripts/questions.sh:522-555`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "Answers are written directly under the Needs line (Q-385, Q-386, Q-374 and step 0.1's close all do), so they precede every body line in either order."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three named entries at 47cabb98 and the shape QDIFF_AWK's `cleared` requires for step 0.1's close; does not establish that every past answer was so placed.

Q-374: "`**Needs:** you: terminal · ... · **Status:** ANSWERED`" then "`Q-374: met — image 26824ebe... holds the gate code of main 26824ebe...`"; Q-385 and Q-386 each have "`Q-385: [1]`" / "`Q-386: [1]`" on the line after Needs (archive at 47cabb98).

**Evidence:** `docs/working/questions-archive.md:11214-11216`, `:11128-11130`, `:11011-11013` (47cabb98)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "Quoted material is either inside a fence (the `--check` lines, the marker body in Q-385/386/388) or `> `-prefixed (`--marker` prefixes every line with `> `, an empty one with a bare `>`, `scripts/build-loop.sh` lines 131, 1206, 1215; the `> Reason:` line), so no quoted line is a heading, a Needs line or an answer line, wherever it sits. Table rows start with `|`."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:29`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `> ` prefixing mechanism and its line citations; does not establish that the skill requires `--check`'s lines to be fenced (it does not say so; the examples fence them).

The mechanism is right: "`print $s eq "" ? ">\n" : "> $s\n";`" (`scripts/build-loop.sh:1283`), described in the header comment at `scripts/build-loop.sh:131` ("`each line prefixed "> " (an empty one ">")`") and the `marker()` comment at `scripts/build-loop.sh:1244`. Lines 1206 and 1215 are in `status_fields` (`sha=- ahead=0 date=- loop=absent` and nearby), with no prefixing; `scripts/` is identical between main and HEAD, so the citations were never right on this branch's base. Precise version: "lines 131, 1244, 1283". Also, the skill does not require `--check`'s lines to be fenced (paraphrased — no quote available because the claim is about the absence of such a rule: `grep -n -i fence skills/dev-cycle/SKILL.md` has no hit in step 7). Unfenced, they still start with the gate's fixed verdict words such as `ok`, `path`, `deny` or `rubric` (paraphrased — no quote available because `--check`'s output forms are spread across the script's usage header), so the conclusion holds either way.

**Evidence:** `scripts/build-loop.sh:131`, `:1206`, `:1215`, `:1244`, `:1254-1290`
**Legibility-target:** for-author

---

## Claim 9: "So moving the table above the quoted material changes no key line and no key-line order: none of the three readers sees a difference."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ANSWER_AWK, QKEYS_AWK/QDIFF_AWK and `parse_entries` for an entry whose answer sits under Needs and whose moved blocks are table rows (`|`), fenced lines or `> ` lines; does not establish the result for an entry whose answer line is written below the body, or for unfenced quoted text a writer puts at column 0 (the Rules forbid it: "never at column 0").

Each reader's key-line tests (Claims 3, 5, 6) need a line starting `### `, `**Needs:**`, `Q-NNN:`/`- Q-NNN:` or `**Answer…`; a `|` row and a `> ` line match none of them, and fenced lines are skipped by `fence($0) { next }` in ANSWER_AWK and QKEYS_AWK. ANSWERS_AWK, which the section also names, classifies a commit's diff lines and refuses any changed line that is not blank, an answer or a header (`bad = 1`, `scripts/build-loop.sh:2283-2290`); a reorder of body lines is therefore an `other` commit, not an answer, which is the existing behaviour for any body edit (paraphrased — no quote available because this inference combines the classifier with what a reorder diff contains).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1173-1217`, `scripts/build-loop.sh:2273-2290`, `:2396-2407`, `scripts/questions.sh:220-275`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "`--check-answer` reads `[4]` as `unrecognized`, and `approval()` in `scripts/build-loop.sh` merges only on `keep` (option 1) for the one TIP in the heading."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers OPTION_AWK's reading of `[4]`-shaped and "merge"-shaped answers and `approval()`'s case table; does not establish `--check-answer`'s answers-file merge rules beyond what Claim 14 cites.

OPTION_AWK: "`if (substr(s, 1, 3) == "[1]") return "keep"`" … "`if (!match(s, /^(1|2|3|keep|drop|done)/)) return "unrecognized"`" (`scripts/lib/dev-cycle-read.sh:1160-1164`). `approval()`: "`"keep $1") ;;`" and every other case sets MERGE_WHY and `return 1` (`scripts/build-loop.sh:1773-1779`). Run: command `timeout 60 bash -c '<extract OPTION_AWK from scripts/lib/dev-cycle-read.sh, apply option() to " [4] merge with ALT", " 4", " **[4]**", " merge", " merge with ALT", " [1] merge", " 1">'`, cwd the worktree, exit 0, 2026-12-02T06:27:15Z: the five `[4]`/merge forms print `unrecognized`, `[1] merge` and `1` print `keep`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1156-1171`, `scripts/build-loop.sh:1766-1782`, `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/fc-r1-option.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "**Q-391's answer (dispatch 4).** The owner answered [2], amended ...: the loop's pick stays a default, with no separate pick entry and no reader across steps 3, 6 and 8, but when a loop made a small bundled choice the merge entry spells out the alternative as its own option, `[4] merge with <alternative>`, and `[1] merge` still accepts the pick in one answer."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrase against Q-391's recorded answer and reading; does not establish whether the skill's added condition ("if it needs the owner by the Rules' test") matches the owner's "more often", a design judgment.

"`Q-391: [2], amended. ... Reading: the loop's pick stays a default (no separate pick entry, no reader across steps 3, 6 and 8), but when a loop made a small bundled choice, the merge entry spells out the alternative as its own option, e.g. [4] merge with <the alternative, written out>; [1] merge still accepts the pick in one answer.`"

**Evidence:** `docs/working/questions-archive.md:11768-11770` (47cabb98)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "Step 8's pointer was not added: a pin in `test/scripts/build-loop-orchestrator.bats` holds its sentence whole"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pin's existence and text; does not establish that the pin is the only reason no pointer was added.

"`"An owner call holds an item only when a questions-file entry asks it: a call any step produces is filed this iteration (the Rules' \"Attention is the budget\"), and one no entry asks holds nothing."`" (`test/scripts/build-loop-orchestrator.bats:724`), matching `skills/dev-cycle/SKILL.md:1016-1018`.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:724`, `skills/dev-cycle/SKILL.md:1016-1018`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "Rider "review by choice:" sits after step 8's brief-lines block: inside it, it changes the `brief` convention's fingerprint (`scripts/lib/migrations.sh check` refused)" / "The `brief` convention is fingerprinted from step 8's block between "For each, write" and "line a loop's merge changes."" / "`bash scripts/lib/migrations.sh check` exits 0."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:63`, `:81`, `:96`; `skills/dev-cycle/SKILL.md:1052-1053`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block bounds, the rider's position after them, and `check` exiting 0 at HEAD; does not re-run the counterfactual (rider inside the block refused), which is the doc's history, not checked.

```awk
# scripts/lib/migrations.sh:105
/^### 8\. Build briefs$/ { s = 1; next } s && /^### / { exit } s == 1 && /^For each, write `docs\/working\/briefs\// { s = 2 } s == 2 { print } s == 2 && /line a loop.s merge changes\./ { e = 1; exit }
```
The block ends at `skills/dev-cycle/SKILL.md:1050` ("`` `Status:` line a loop's merge changes. Move the item to In flight ``"); the rider is at `:1052-1053`. Run: `timeout 120 bash scripts/lib/migrations.sh check`, cwd the worktree, exit 0, 2026-12-02T06:24:41Z.

**Evidence:** `scripts/lib/migrations.sh:104-106`, `skills/dev-cycle/SKILL.md:1029-1053`, `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/fc-r1-mig.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: Step 0.1 rider: "of `docs/` and each other top-level directory the installer does not read, give a count, not its paths; it reads `devcontainer-config/` and the paths `CLAUDE_HOME_SRC` names in `devcontainer-config/install.sh`, `global-instructions/CLAUDE.md` among them" (and the research doc's matching note)

**Location:** `skills/dev-cycle/SKILL.md:308-311`; `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:68`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what `install.sh` stages (CLAUDE_HOME_SRC, and PAYLOAD under `devcontainer-config/`); does not establish what the image build (Dockerfile) copies, which the rider deliberately does not key on.

"`CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`" (`devcontainer-config/install.sh:146`); "`[ "$item" = claude-home ] || dc_paths+=("$(basename "$SRC")/$item")`" then "`assemble "$stage/claude-home" "${dc_paths[@]}"`" (`devcontainer-config/install.sh:490`, `:509`), the PAYLOAD items being `devcontainer-config/` files (`:121`).

**Evidence:** `devcontainer-config/install.sh:121`, `:146`, `:340-360`, `:486-510`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "`skills/dev-cycle/SKILL.md` goes from 1250 lines (main at 47cabb98) to 1282 ... the 21-line Rules bullet"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two `wc -l` counts and the bullet's line span; does not establish the "+37 at dispatch 3's pass 5" history figure.

`git show 47cabb98:skills/dev-cycle/SKILL.md | wc -l` → 1250; `wc -l skills/dev-cycle/SKILL.md` → 1282 (cwd the worktree, exit 0, 2026-12-02T06:2xZ; output shown inline by the Bash tool, not captured to a file — paraphrased — no quote available because the output is two integers). The bullet spans `skills/dev-cycle/SKILL.md:116-136`, 21 lines.

**Evidence:** `skills/dev-cycle/SKILL.md:116-136`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "`docs/dev-cycle.md`, the policy paragraph: "the orchestrator files one merge entry ... holding `--check`'s output, and merges only on your `[1] merge`""

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the elided quote; does not establish whether docs/dev-cycle.md should be updated (owner's file).

"`orchestrator files one merge entry (`merge-STEM-SHA12`, or `merge-gate-STEM-SHA12` when the change touches the gate's own code) holding `--check`'s output, and merges only on your `[1] merge`.`"

**Evidence:** `docs/dev-cycle.md:28-30`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: Rules bullet: an answer counts from "a questions file's answer line, an answers file (`docs/human-author/answers-*`) or a `docs/decisions/` record ... on the default branch"

**Location:** `skills/dev-cycle/SKILL.md:128-131`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the gate reads answers files under `docs/human-author/answers-*` from the default branch's commit; does not establish any mechanical reader of `docs/decisions/` records (the rule is orchestrator prose there).

"`nul_list ents git ls-tree -z --full-tree "$MAIN_SHA" -- docs/human-author/`" and the comment "`docs/human-author/answers-NAME (NAME any characters but a slash; any other file under docs/human-author/ is not read)`" (`scripts/lib/dev-cycle-read.sh:1259`, `:1218-1220`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1218-1262`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: Step 7: "`unrecognized`: the record and the final message, but on an entry offering [4] it re-dispatches as `done` (the loop reads the answer from the default branch: a [4] has it apply ALT; `--approved` reads only [1], for one tip, so the new tip gets its own merge entry)" and Applied "`noted` (`unrecognized`, but `redispatch` on an entry offering [4])"

**Location:** `skills/dev-cycle/SKILL.md:988-991`, `:997`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate facts (`[4]` → unrecognized; approval needs `keep` and the exact `merge-…-SHA12` heading of one TIP) and the skill's internal route from `Q-NNN=redispatch` to step 10; does not establish that a re-dispatched loop actually reads and applies ALT (loop behaviour, not code), nor that no script reads `Applied:` (none does: `grep -n Applied` over `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/dev-cycle.sh` has no hit, so the route is prose-only).

Gate facts: Claims 4 and 10. Route: step 7's opening reads "`once every such ID is on its `Applied:` line, the last one applied asked for a re-dispatch (its item reads `Q-NNN=redispatch`, below), the brief is still open and no subagent of this session runs it, step 10 re-dispatches it`" (`skills/dev-cycle/SKILL.md:821-825`), and a merge entry is found "`WT's questions files hold its merge entry's heading`" (`:820-821`), so a [4]-answered merge entry, recorded `Q-NNN=redispatch`, takes that route.

**Evidence:** `skills/dev-cycle/SKILL.md:814-829`, `:961-998`, `scripts/build-loop.sh:1766-1782`, `scripts/lib/dev-cycle-read.sh:1156-1171`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: Step 10: "Answered for you: Q-NNN, ..., read from the default branch's questions files." (an answers file's answer: its PATH:LINE added)

**Location:** `skills/dev-cycle/SKILL.md:1237-1238`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `--check-answer` prints a PATH:LINE for an answers-file answer to an open entry, so the orchestrator has it to add; does not establish the case of an entry already ANSWERED in the questions file, where no PATH:LINE is printed (the questions file's own line is then the answer, so the instruction's "questions files" covers it).

"`if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi`" with `src="$p:$l"` (`scripts/lib/dev-cycle-read.sh:1386`, `:1393`), including `fr` = `unrecognized` for a `[4]` line in an answers file.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1324-1394`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: Step 9: "Q-NNN merge", the option's whole label, "merge" alone being [1]; ... nor answers a [4]; and the final message's "a merge entry's [1] marked "merge approved in session: merges next iteration", a [4] "re-dispatch with ALT, in session""

**Location:** `skills/dev-cycle/SKILL.md:1166`, `:1170`, `:1268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the gate: a committed label is read `unrecognized` (so translation to `Q-NNN: [N]` must happen in session), a written `Q-NNN: [4]` reaches step 7 as `unrecognized` and is acted on next iteration as a re-dispatch, and `--cycle-diff` admits a changed answer line only for an `--answered` ID; does not establish how an orchestrator distinguishes "merge" from "merge with ALT" beyond the words "whole label".

Committed "merge" → `unrecognized` (executed in Claim 10). QDIFF_AWK skips only IDs in `ok` (the `--answered` list) or unchanged: "`if ((id in ok) || o[id] == nw[id]) continue`" (`scripts/build-loop.sh:2475`). Step 7 line 966: "`(a merge entry answered "merge" included: its options are answered by number)`" agrees.

**Evidence:** `skills/dev-cycle/SKILL.md:961-993`, `:1161-1174`, `:1262-1268`, `scripts/build-loop.sh:2473-2484`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: The "one decision" test's pins match the skill (`timeout 600 bats test/scripts/build-loop-orchestrator.bats -f 'one decision'`)

**Location:** `test/scripts/build-loop-orchestrator.bats:507-539`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that every pinned phrase is present and every banned phrase absent at HEAD; does not establish that the pins fail on a regression (no mutation run), nor the other suites the research doc says it ran.

Command `timeout 600 bats test/scripts/build-loop-orchestrator.bats -f 'one decision'`, cwd the worktree, exit 0, 2026-12-02T06:25:55Z: "`ok 1 SKILL.md files one decision per owner entry, answerable from one screen, and carries the three riders (brief 2026-11-26-dev-cycle-one-decision-entries)`". The test's `sect` helper stops at the next `### ` line (`test/scripts/build-loop-orchestrator.bats:24`), and the Rules-bullet extractor stops at the next `- **` bullet, so each pin is scoped to the section it names.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:24`, `:507-539`, `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/fc-r1-bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- none

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:25`): "or `**Answer`" is broader than the reader; it accepts only `**Answer:`, `**Answer (` and `**Answered` (any case).
- **Claim 8** (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:29`): the `> ` prefixing is at `scripts/build-loop.sh` lines 131, 1244 and 1283, not 1206 and 1215 (those lines are in `status_fields`).

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved at the path named at the end of this prompt, in the code-fact-check skill's format, first line `Commit: 538eb49f`.
- Answered: yes — all seven claim groups checked; two Mostly accurate (citation and label precision in the research doc), no Incorrect or Stale.
- Out of scope: docs/reviews/ records on the branch; the design merit of gating [4] on "the Rules' test"; whether a re-dispatched loop applies ALT (loop behaviour).
- Escalate: nothing
- Decisions I made: execution logs are kept in the session scratchpad, not `docs/reviews/execution-logs/`, because this run may write only its report.
