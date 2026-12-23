Commit: 0b5479ec

# Architecture Review — feat/git-exec-state-c2, dispatch 4 final confirming pass

**Scope:** the whole branch, `git diff e9e38cce...0b5479ec` (docs/reviews/ left out), read whole from the saved diff. Changed since the last architecture pass (1681d9e4..0b5479ec): `scripts/lib/dev-cycle-read.sh` (`LABEL_AWK` factored out of `ANSWER_AWK`), `scripts/lib/git-exec-state.sh` (`GES_ENTRY_AWK`, `GES_FILE_AWK`'s mention scan, header), its bats file, the research doc and one SKILL.md line.
**Date:** 2026-12-09
**Based on:** `docs/reviews/code-fact-check-report-2026-12-09-git-exec-state-c2-d4-r{1,2,3}.md` (k=3, merged in the shared brief). Trust boundaries: `docs/reviews/security-review-2026-12-09-git-exec-state-c2-d3.md` (Commit: `1681d9e4`). That review predates this diff, so its boundaries may be stale.

Scope check: in scope. Dispatch 4 changes the reader lib's exported awk surface: it adds `LABEL_AWK` and changes how `ANSWER_AWK` is built. Four other consumers (`check_answer`, `board-collect.sh`, `questions.sh`, `build-loop.sh`) concatenate that text. The branch as a whole also adds a module (`scripts/lib/git-exec-state.sh`), a host-tool mode (tag mode in `cc-exit-scan.sh`), an image staging path and a gate-code list entry.

## Dependency Map

- `scripts/dev-cycle.sh` sources `scripts/lib/dev-cycle-read.sh`. It sources `scripts/lib/git-exec-state.sh` lazily, through `ges_ok`.
- `git-exec-state.sh` depends on `devcontainer-config/cc-exit-scan.sh`, which depends on `cc-gitdir.sh`. The lib finds both by physical path and calls only `git_exec_snapshot` (with `tags` and extra files), `scan_diff` and `scan_vis`. That part is unchanged since dispatch 2.
- `git-exec-state.sh` depends on `dev-cycle-read.sh`, through:
  - functions: `check_answer` (its result, plus the wording of rows 17-19), `answers_index` (with `ANS_BAD` and `ANS_WHY`), `isanswers`, `nul_list`, `main_file` (with `FILE_OUT` and `FILE_WHY`), `main_entry` and `rawfile`;
  - values: `MAIN_SHA` and `FENCE_AWK`;
  - awk text: `OPTION_AWK`, which it renames into `GES_SEEN_OPT`; `ANSWER_AWK`, which it builds into `GES_SEEN_AWK`; and, new in dispatch 4, `LABEL_AWK`.
- **New in dispatch 4:** `LABEL_AWK` (`label_text`) is a shared leaf. `ANSWER_AWK` is now `OPTION_AWK` followed by `LABEL_AWK` and then its own body. `GES_ENTRY_AWK` runs after `GES_SEEN_OPT` and `LABEL_AWK`. `GES_SEEN_AWK`'s suffix strip (`${ANSWER_AWK#"$OPTION_AWK"}`) still works, because the remainder now starts with `LABEL_AWK`. The shape guard is unchanged.
- **Copies of the answer grammar that remain:**
  - `ANSWER_AWK`'s label regex `/^\*\*answer(:|ed| \()/` now appears in three files: one copy in the reader lib, two in `build-loop.sh` (`ANSWERS_AWK`, `QKEYS_AWK`), and one in `GES_ENTRY_AWK`. Only the first two files are pinned (finding 2).
  - The heading rule is restated in `GES_ENTRY_AWK`.

**Direction.** Correct, with no cycle. Nothing depends back on `git-exec-state.sh`, and the reader lib names it only in comments. The lib consumes the reader lib's leaf awk text (`OPTION_AWK`, `LABEL_AWK`) by concatenation, and consumes `ANSWER_AWK` only through a guarded suffix strip.

## Findings

#### 1. The entry reader's acceptance is a negative grammar over owner prose, so it does not converge; acceptance should be positive over the owner's delta

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:110-128` (`GES_ENTRY_AWK` and its comment), `:139-150` (`GES_FILE_AWK`), `:175-200` (`ges_baseline`); compare `scripts/build-loop.sh:2633-2665` (`QDIFF_AWK`'s `cleared()`) and `:2478-2500` (`ANSWERS_AWK`)
**Move:** 2 (responsibility), 8 (extension points: a rule that grows a case with every new shape)
**Confidence:** High on the mechanism and on the non-convergence. Medium on the cost estimates for the alternatives, which are not built.
**Legibility-target:** for-orchestrator-synthesis

**Evidence.** The rule decides by recognising shapes:
```
# "A LINE READING" per line that answers or names ID (the answers-file rule, GES_FILE_AWK's): after an optional "- ",
# an "ID:" line reads its text; a line that starts like an answer label (ANSWER_AWK's bold one, or after any "-*+>_"
# and blanks "answer" or "answered" and a colon, a parenthesis allowed before it) reads its text by label_text
```
```
  if (tolower(l) ~ /^\*\*answer(:|ed| \()/ || k ~ /^answer(ed)?[^a-z:(]*(\([^)]*\))?[^a-z:]*:/) {
    r = label_text("**" k); print "A\t" NR "\t" (r == "\n" ? "unrecognized" : option(r)); next }
  s = toupper(l); while (match(s, /Q-[0123456789]+/)) { if (substr(s, RSTART, RLENGTH) == id) { print "A\t" NR "\tmentioned"; next } s = substr(s, RSTART + RLENGTH) } }'
```
A line that matches none of the three branches prints nothing, so it can neither accept nor decline. The fact-check (all three replicates, run end to end) lists seventeen more shapes that still print `baseline written` under `- **Answer:** seen`. Among them: `1. **Answer:** [2]`, `**Answer** [2]`, `**Reply:** [2]`, `| Answer | [2] |`, `Q‑001: [2]` (with a non-ASCII hyphen) and a bare `No, revert this.`

The history is one class found again each time:
- Dispatch 2's A12: a second answer line.
- Dispatch 3's A15 and A16: label variants and lowercase IDs.
- Now: list markers, tables, synonyms, Unicode and bare prose.

Each fix widened the recognised set. None changed the default for an unrecognised line, which is to ignore it.

**Why this is structural rather than one more amber.**
- **The design.** The security review's trust map (S2, `security-review-2026-12-09-git-exec-state-c2-d3.md`, Commit `1681d9e4`, which predates this diff) says acceptance "must be positive". The code makes acceptance the absence of a recognised objection. That is a parser over natural language, so its completeness can never be shown.
- **The cost of keeping it.** Every review pass can find another shape. The reader grows a branch per shape (OCP). The bound is the owner's patience, not the code.
- **The answers-file side has the same open class, more narrowly.** `GES_FILE_AWK` reads only lines that name the ID, plus the line after a bare `ID:`. So an objection on the next line under `Q-001: seen`, or with a non-ASCII hyphen, is not read.

**The convergence question: what a closing rule needs.** It has to read the owner's whole contribution, not scan for objections in it. The table compares the candidate rules.

| Option | What it takes | Does it converge? | Cost |
|---|---|---|---|
| **A. Status quo plus more shapes** | One more branch per shape found | No. Free prose has no closed grammar | A review round per shape. The residual stays open |
| **B. The brief's suggestion: decline on any unrecognised non-blank line after the first answer line** | A positional rule in `GES_ENTRY_AWK` | Only if the answer line is last, which it is not | **Not workable as stated.** The recorder puts the answer line near the top of the entry, and the agent-written body follows it. In the archive on main, 91 of 240 answer lines are the entry's 4th line, and 153 entries have body lines after the answer. So B would decline almost every 7c entry. To make it work, the 7c template would have to put the answer last and the recorder would have to add nothing after it: a special case in the recording protocol, with no check that it is followed |
| **C. Positive acceptance over the entry's delta** | Find the entry as filed (at the commit whose diff added its `Git exec state hash:` line), then compare its key lines with the entry on main. Accept only when the change is the Status field going OPEN to ANSWERED plus exactly one added answer line that reads seen, `[1]` or keep. Anything else declines. | Yes, for the entry: every owner or recorder line is part of the delta, whatever its shape | **Prior art:** `QDIFF_AWK`'s `cleared()` (`build-loop.sh:2633ff`) is this exact rule for image-lag entries ("its one Status field OPEN becomes ANSWERED and one line ... is added, nothing else"). `ANSWERS_AWK` classifies answer-only diffs the same way. It replaces `GES_ENTRY_AWK`'s shape branches, at an estimated +20 to +40 net lines, which fits under the ~800 re-check against the 699 measured. It needs one history lookup, and it refuses if the filing commit is not found. Fail-closed cost: a recorder note or a body edit on a 7c entry declines, so the skill line must say "record a 7c answer as one line, change nothing else". Sharing `cleared()` with `build-loop.sh` means moving it into the reader lib (gate code, a `merge-gate-` entry) or restating it (S3) |
| **D. A token tied to the hash** | The owner accepts with a line carrying the hash prefix, for example `Q-NNN: seen 3f2a9c`. Only that line accepts, and any other answer line declines | Yes, on the accept side: acceptance is a specific positive act | Changes Q-434 [2] (`seen`, `[1]` or `keep`), so it needs the owner. Each 7c answer costs the owner a copy-paste. An objection written on the same line as the token is still read by the leading-token rule (C29) |
| **E. Keep A, and record the class as a residual with a revisit trigger** | Fix the research doc's residual text, which today names only bare prose. Acknowledge the class | Not by code. It converges by stopping the search | Zero code. Consequence: a baseline can be written over an objection the owner phrased oddly. The next change still flags, and the owner can revert. This is S1-bounded (an honest owner, an unusual shape) |

**Where the options stand.**
- **C is the structural fix for the entry side.** It closes the class by construction and has in-repo prior art. Combined with C29's leading-token rule, it still accepts `seen, but revert it`, which is the owner's chosen rule.
- **The answers-file side has no equivalent delta.** Answers files are free-form, and the questions protocol accepts in-chat answers. That side converges only through D, or through a stricter whole-paragraph form: the ID's line and every line up to the next `Q-NNN:` line or blank line must read exactly the accept token. The stricter form tightens what Q-434 [2] grants, so it is an owner decision.

**Recommendation:** Stop extending the shape grammar. Two paths, both outside the current dispatch's grant:
- **C plus E for the answers file:** build C, keep `GES_FILE_AWK` as it is, and record the answers-file class as a named residual.
- **Ship as is under E:** land now, correct the residual text to name the whole class (the fact-check's list), and add a revisit trigger: "a 7c baseline written while the entry or an answers file holds a non-keep line".

Choosing between them, or D, is the owner's call (see the Goal-Alignment Note).

**Security implication:** C moves B3's transition point (security review d3, Commit `1681d9e4`, which predates this diff, so the boundary may be stale). It moves from "parse each entry line" to "diff the entry against its filed form", and it adds git history as an input to the accept decision. The security reviewer should weigh this: the filing commit is on main's first-parent history, which S1 treats as honest.

#### 2. The answer-label regex is restated a third time in `GES_ENTRY_AWK`, outside the pin test and the copy list

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:126`, `:120` (heading rule); `scripts/lib/dev-cycle-read.sh:1158-1162` (the "change all of them together" list); `test/scripts/build-loop-orchestrator.bats:1207-1209`
**Move:** 7 (coupling surface)
**Confidence:** High. Executed: `grep -cF '/^\*\*answer(:|ed| \()/'` returns 1 for `dev-cycle-read.sh`, 2 for `build-loop.sh` and 1 for `git-exec-state.sh`. The test checks only the first two files.
**Legibility-target:** for-author

**Evidence:**
```
  if (tolower(l) ~ /^\*\*answer(:|ed| \()/ || k ~ /^answer(ed)?[^a-z:(]*(\([^)]*\))?[^a-z:]*:/) {
```
```
# build-loop.sh's ANSWERS_AWK (--main-log's answers class), QKEYS_AWK and
# QDIFF_AWK (--cycle-diff: also this heading rule and entry end) copy these
# labels and the header line's Status field: change all of them together (a
```
```
    [ "$(grep -cF "$r" "$REPO_ROOT/scripts/lib/dev-cycle-read.sh")" -eq 1 ] && [ "$(grep -cF "$r" "$BL")" -eq 2 ]
```

**What dispatch 4 fixed and what it left.** It shared the label's text extraction through `LABEL_AWK`, which closes the span half of the previous pass's finding 1. It did not share which lines count as labels.

**How drift would fail.** Suppose `ANSWER_AWK` gains a label (say `**Reply:`), and the test forces `build-loop.sh`'s copies to follow. Then:
- `GES_SEEN_AWK` reads the new label only when it is the entry's first answer line.
- A later `**Reply:** [2]` line is not read, because the broader second regex requires `answer`.

That drift fails open. The heading rule is restated too ("the heading rule copied from ANSWER_AWK"), but its drift fails closed: no entry is found, so no hash line is found, so the mode refuses.

If finding 1's option C is built, this finding goes away with the shape branches.

**Recommendation:** If the shape reader stays, add `lib/git-exec-state.sh`'s `GES_ENTRY_AWK` to the copy list at `dev-cycle-read.sh:1158` and to the pin test's count. Better, move the label predicate into `LABEL_AWK` (for example `is_label(low)`) so that all four copies have one source.

#### 3. `label_text` is called with a synthesized bold prefix on lowercased, non-bold text

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:125-127`; `scripts/lib/dev-cycle-read.sh:1185-1199`
**Move:** 3 (module boundary: a function's contract stretched by a new caller)
**Confidence:** Medium. Traced by hand for `Answer: **seen** no wait [2]`: it reads `""`, then `unrecognized`, then declines. Not probed across shapes.
**Legibility-target:** for-author

**Evidence:**
```
# LABEL_AWK: label_text(LINE), a bold answer label's text by the rule above (LINE
# starts at the "**"), or "\n" when it has neither ":**" nor ": ". ANSWER_AWK and
```
```
    r = label_text("**" k); print "A\t" NR "\t" (r == "\n" ? "unrecognized" : option(r)); next }
```
**What the call does.** The new caller satisfies the contract's letter ("LINE starts at the `**`") by prepending `**` to a line that may not be bold. So `label_text`'s "is the bold still open at `: `" logic now runs on plain labels. Every case traced lands on keep only when the text really starts with seen, `[1]` or keep, so nothing found fails open.

**Why it is worth noting.** The function's comment describes bold labels only. A later edit to `label_text` made with bold labels in mind could change how plain labels read, and nothing would flag it.

**Recommendation:** Add to `LABEL_AWK`'s comment that the entry reader passes plain labels with a synthesized `**`, or give the function a `bold` argument. Moot under finding 1's option C.

#### 4. Carried items

**Severity:** Informational
**Location:** rubric `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md` rows A8, A17, C24, C25, C28; `scripts/lib/git-exec-state.sh:8-10`, `:184-193`
**Move:** 1, 7
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
# Residuals: the research doc's. Caller: dev-cycle.sh after git_harden; uses check_answer, OPTION_AWK, LABEL_AWK,
# ANSWER_AWK, answers_index (ANS_BAD, ANS_WHY), isanswers, nul_list, main_file (FILE_OUT, FILE_WHY), main_entry, FENCE_AWK, rawfile and MAIN_SHA
```

**Status of each:**
- **A17 (the header list):** closed, and `LABEL_AWK` is added to the list.
- **A8, C25, C28:** acknowledged or known, and unchanged.
- **C24 (an OPEN entry through row 17 prints `declined:` before the readiness refusal):** still present. The per-file decline loop still runs before the `w` check. It fails closed.
- **The scan, `GES_PERL`, the staging, `GATE_CODE` and its copies:** unchanged since the last pass.

**Recommendation:** None beyond the rubric's existing rows.

## What Looks Good

- **`LABEL_AWK` is the right extraction.** It moves a leaf function, with no dependencies, into the module that owns the grammar. `ANSWER_AWK`'s consumers concatenate the same text with the same behaviour: the fact-check ran differentials over 9093 generated entries, 22 shapes plus all 400 real IDs, and a 616-line file, with 0 differences. The lib's guarded suffix strip survives the new layout without change. This is S3 done by sharing, not by copying, and it closes the span half of the previous pass's Coupling finding.
- **Both mention scans now fail closed on case.** Comparing the upper-cased token is one rule, applied the same way in `GES_ENTRY_AWK` and `GES_FILE_AWK`.
- **The structure outside the answer reader is unchanged and still sound:**
  - Tag mode stays opt-in in the host tool.
  - The lib is a leaf, sourced lazily with a parse check.
  - The physical-path lookup cannot reach a session-written file.
  - `GATE_CODE` and the release paste count move together, and tests pin them.
- **The reader lib names its consumers.** The `OPTION_AWK` and `LABEL_AWK` comments say who builds on their text.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The entry reader accepts unless it recognises an objection, a negative grammar over prose that does not converge. Option C (positive acceptance over the entry's delta, with prior art in `QDIFF_AWK`'s `cleared()`) closes the entry side by construction. The answers-file side needs an owner decision (D or a stricter form) or a residual | Coupling | `git-exec-state.sh:110-128, 139-150, 175-200` | High (mechanism); Medium (option costs) |
| 2 | The answer-label regex is restated in `GES_ENTRY_AWK`, outside the pin test and the copy list. Drift fails open for a new label on a non-first line | Minor | `git-exec-state.sh:126`; `dev-cycle-read.sh:1158-1162` | High |
| 3 | `label_text` is called on plain labels with a synthesized `**`, beyond its documented contract | Informational | `git-exec-state.sh:127` | Medium |
| 4 | A17 closed; A8, C24, C25, C28 carried | Informational | rubric | High |

Rubric mapping: nothing 🔴. Finding 1 is 🟡 Must Address. Findings 2-4 are 🟢 Consider.

## Overall Assessment

Dispatch 4's refactor is a structural improvement. `LABEL_AWK` gives the bold-label rule one source, it causes no regression in `ANSWER_AWK` or its four consumers, and the branch's module structure (scan, lib, staging, gate list) remains sound.

The one concern that matters is the one the brief asked about. The accept rule decides "no objection" by recognising objection shapes in free text, so every pass can find another shape. That is why each dispatch since 2 has ended with a new amber in the same class.

The fix is not another regex. It is to read the owner's whole contribution. For the entry, that is achievable in place with prior art: diff the entry against its filed form, as `cleared()` already does for image-lag entries. For answers files, it needs either an owner-chosen stricter accept form or an acknowledged residual.

The impact of leaving it is bounded under S1: an honest owner, an odd phrasing, and a later change that still flags. So "ship with the class recorded as a residual" is a legitimate answer, as long as the residual text names the class rather than one example.

## Goal-Alignment Note

**Success criterion (verbatim):** "a markdown report saved to docs/reviews/architecture-review-2026-12-09-git-exec-state-c2-d4.md, structured per the architecture-review skill, each finding with its Structural / Coupling / Minor / Informational severity."

**Answered:**
- The whole-branch structure, and the dispatch-4 refactor: no regression from `LABEL_AWK`.
- The convergence question: option B as briefed does not work, because the archive shows the answer line sits above the agent body. Option C does converge for the entry, and has prior art. The answers-file side converges only by an owner decision.

**Out of scope:**
- Whether the seventeen shapes are plausible owner phrasings (the security reviewer's call).
- Exact line counts for option C. Not built.
- The doc corrections the fact-check already lists: research doc `:43`, `:47` and `:129`, and SKILL.md `:447`.

**Escalate:** Is "stop extending the shape grammar" a merge blocker, or a follow-up? The bound granted under Q-448 [1] covered "the entry reader takes the answers-file rule", which is built. A redesign to positive acceptance (C, and possibly D) is new design, so it is the owner's call. The three options:
- [1] ship now with the class recorded as a residual and a revisit trigger;
- [2] one more dispatch to build C, with the answers-file class as a residual;
- [3] C plus D, which changes Q-434 [2]'s accept words to a hash-bound token.

**Decisions:** none were made in this review. Acknowledged A8 and greens C25 and C28 are not re-raised.
