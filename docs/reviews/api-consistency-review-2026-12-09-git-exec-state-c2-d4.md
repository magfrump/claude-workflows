Commit: 0b5479ec

# API Consistency Review — feat/git-exec-state-c2, final confirming pass (dispatch 4)

**Scope:** `git diff e9e38cce...0b5479ec` (full branch, docs/reviews/ left out), read whole; focus on the dispatch-4 fix (1681d9e4..0b5479ec). Surfaces: `dev-cycle.sh --git-exec-baseline` and its four outcome lines, section 7c's digest output, the reader lib's new `LABEL_AWK` / `label_text`, the entry reader `GES_ENTRY_AWK`, and the SKILL.md and research-doc lines that describe them.
**Date:** 2026-12-09
**Based on:** the Stage 1 merged code-fact-check summary (k=3; `docs/reviews/code-fact-check-report-2026-12-09-git-exec-state-c2-d4-r{1,2,3}.md`) in the shared context. Behaviour Stage 1 verified is not re-verified here. Prior greens C24-C30 are known and are not re-raised: their code did not change (`ges_baseline`'s check order, the help text at `scripts/dev-cycle.sh:91-92`, and the `declined:` wording are as they were at dispatch 3).

## Baseline Conventions

- **Refusal lines:** a mode that cannot act prints one stdout line, `refuse <noun>: WHY` (`scripts/d6.sh:39`, `scripts/build-loop.sh:1007-1016`, `scripts/lib/migrations.sh`). `dev-cycle.sh`'s check modes exit 0 on a refusal ("a skip is an answer, not an error", `scripts/dev-cycle.sh:110-111`), and `--git-exec-baseline` follows that.
- **Check-mode answers:** one line per argument, a leading word, then the subject (`ok PATH`, `skip ID: WHY`, `keep|drop|done|open|unrecognized Q-NNN`). Every outcome word is defined in the mode's help (`scripts/dev-cycle.sh:60-89`).
- **Digest sections:** a `## <n><letter>. Title` heading; a section that could not run prints `**<Thing> was/were NOT checked** — WHY` (`scripts/dev-cycle.sh:415,447,667,772`).
- **Answer reading (S3, one rule):** `OPTION_AWK` decides what an answer's text means. `ANSWER_AWK` picks the first answer line in an entry: an `ID:` line after an optional `- `, or a bold `**answer(:|ed| \()` label (`scripts/lib/dev-cycle-read.sh:1222-1229`). build-loop.sh's `ANSWERS_AWK` and `QKEYS_AWK` copy that label regex, and a bats test pins the copies (`test/scripts/build-loop-orchestrator.bats:1207-1210`).
- **Reusable awk pieces:** `*_AWK` shell variables that hold awk text and are joined into programs (`FENCE_AWK`, `OPTION_AWK`, `ANSWER_AWK`, `ANSWERS_FILE_AWK`). Function names are lower-case nouns (`option`, `heading`, `fence`).
- **Owner answer vocabulary in practice** (main's `docs/working/questions-archive.md`): `**Answered:** [1] (owner, …)` (25 lines), `**Answered (docs/human-author/answers-…):**` (22), `**Answered YYYY-MM-DD: …**` (about 40), `**Answer (date, source):**` (10), bare `Q-NNN: [1]` under the header (Q-448), and once `- **Answering "<quote>" (date):**` (line 768).

## Name-Pattern Audit

| New name (dispatch 4) | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `LABEL_AWK` | lib awk fragment (shell var) | `OPTION_AWK`, `FENCE_AWK`, `ANSWER_AWK` | `scripts/lib/dev-cycle-read.sh:1169,1201` | Consistent: a `*_AWK` fragment holding one function, like `OPTION_AWK` |
| `label_text(line)` | awk function | `option(span)`, `heading(l)`, `fence(l)` | `scripts/lib/dev-cycle-read.sh:1170,1202` | Consistent: a lower-case noun. Its `"\n"` "no label" sentinel is new, documented in its comment, and safe (an awk record holds no newline) |
| `mentioned`, `unrecognized` as entry-reader readings | reading word | `keep`/`drop`/`done`/`unrecognized` (`option()`), `mentioned` (`GES_FILE_AWK`, dispatch 3) | `scripts/lib/git-exec-state.sh:136-148` | Consistent with the answers-file reader; it reaches an outcome line in a new place (Finding 1) |
| `k` (marker-stripped, lower-cased line) | awk local | `low`, `line` in `ANSWER_AWK` | `scripts/lib/dev-cycle-read.sh:1224-1226` | Private; no finding |

Carried unchanged from dispatch 3 and re-checked as unchanged: `--git-exec-baseline Q-NNN`, `baseline written:`, `changed again:`, `declined:` (C27), `refuse baseline:`, `## 7c. Git exec state`, `**Git exec state was NOT checked** —`, `Git exec state hash:`, the `tags` mode of `git_exec_snapshot` (C30), and the `ges_*`/`GES_*` prefixes.

## Findings

#### 1. `declined:` now also fires on the filing agent's own entry text, but its wording and the SKILL's remedy still assume an owner objection

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:124-128` (`GES_ENTRY_AWK`), `:174`, `:191` (`ges_decline`); `skills/dev-cycle/SKILL.md:447`
**Move:** 3 (consumer contract), 4 (error consistency)
**Confidence:** High (code read in full; I ran the reader on probe lines, scratch `api/probe.txt`; the end-to-end decline was not run)
**Legibility-target:** the cycle agent acting on a `declined:` line, and the owner, whose attention a wrong remedy spends

Evidence:
```
  s = toupper(l); while (match(s, /Q-[0123456789]+/)) { if (substr(s, RSTART, RLENGTH) == id) { print "A\t" NR "\tmentioned"; next } s = substr(s, RSTART + RLENGTH) } }'
```
```
ges_decline() { echo "declined: $1, so the state is not accepted; revert or explain the change"; }
```
```
    [[ -z "$l" ]] || { ges_decline "$1's answer at $l, not seen, [1] or keep"; return; }
```
SKILL.md:447: `a `refuse baseline:` or `declined:` line is one agent work item unless one names that entry (for `declined:`: revert the change, or file the explanation as a new `you: fyi` entry carrying the hash line).`

Probe output (entry with `- **Answer:** seen` first):
```
A	7	mentioned      <- "Answer `Q-001:` with seen to accept."
A	8	mentioned      <- "See docs/working/questions.md#q-001--x"
```

Before dispatch 4, an entry line produced a `declined:` reading only when it was an answer line. Now any body line that names the ID, in any case, reads `mentioned`, and any line shaped like a label reads its text. That includes text the filing agent wrote: a "how to answer" hint, or a link to the entry's own anchor. The outcome then reads `declined: Q-001's answer at docs/working/questions.md:7 reads mentioned, …; revert or explain the change`, and SKILL.md:447 routes it to "revert the change, or file … a new `you: fyi` entry". So an agent slip, after the owner answered `seen`, costs the owner a second fyi entry (or a needless revert), and the line calls the agent's sentence "Q-001's answer". Failing closed is correct here (dispatch 4 chose it: research doc :43). The finding is about the outcome's wording and routing, not about whether it declines. The answers-file decline (`:197`) has the same wording, but the owner writes that text, so it fits there.

**Recommendation:** Name the reading in the message, for example `declined: line PATH:N names Q-001 (reads mentioned), not seen, [1] or keep`, and add one clause to SKILL.md:447: on a `reads mentioned` or `reads unrecognized` decline, read the line first. If the agent wrote it, remove that body line and rerun; there is no new entry. Otherwise, revert or explain as now.

#### 2. The contract's "a line that answers" is narrower than the answer shapes this repo has actually recorded (cross-reference to Stage 1's escalation list)

**Severity:** Minor (Stage 1 owns the class as escalation-shaped; this adds one shape this repo really used)
**Location:** `scripts/lib/git-exec-state.sh:110-115,125-126`; `docs/working/research-2026-12-07-git-exec-state-c2.md:39-41,129`
**Move:** 3 (consumer contract)
**Confidence:** High (probe run)
**Legibility-target:** the orchestrator's rubric (dedupe against Stage 1's escalation row) and the owner deciding merge or escalate

Evidence, main's `docs/working/questions-archive.md:768`, a real reply recorded under an entry:
```
- **Answering "I don't see what action" (2026-09-17):** my entry was wrong to imply a container. …
```
Probe, under `- **Answer:** seen` (no row printed, so the baseline would proceed):
```
- **Answering "why revert" (2026-12-09):** please revert, [2]
**Owner's answer:** [2]
**Resolution:** drop
```
The rule as written in the lib comment:
```
# an "ID:" line reads its text; a line that starts like an answer label (ANSWER_AWK's bold one, or after any "-*+>_"
# and blanks "answer" or "answered" and a colon, a parenthesis allowed before it) reads its text by label_text
```

The lib comment, the `ges_baseline` comment ("every line in the entry … that answers or names ID reads seen, [1] or keep") and the research doc's dispatch-4 section promise that an objection anywhere in the entry declines. But "answers" means one grammar (`answer`/`answered` followed by a colon). The archive shows recorders use other label words, `Answering` among them. The comment states the narrow rule accurately (Stage 1: Mostly accurate). The problem is that the consumer-facing promise (Q-434 [2], "an objection anywhere declines") is wider than that grammar. The standard template lines (`**If the answer differs:**`, 24 in the archive) are correctly not read, so widening the grammar has to keep excluding them.

**Recommendation:** Fold this into Stage 1's escalation row. If a fix is made, the answers-file rule's fallback (any line naming the ID declines) has no entry-side equivalent for unlabelled objections. Either accept that and state it in Residuals (:129) as "a label word other than answer/answered, or bare prose", naming `Answering` as an observed shape, or widen the label test to any bold `**…answer…:**` label that is not the template's `If the answer differs`.

#### 3. The `ID:` test strips only `- ` and matches case-sensitively, while the label test strips any `-*+>_` and ignores case

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:124-125`
**Move:** 7 (asymmetry)
**Confidence:** High (code read)
**Legibility-target:** whoever next edits the entry reader

Evidence:
```
{ l = $0; sub(/^- /, "", l); k = tolower(l); sub(/^[-*+>_ \t]+/, "", k)
  if (index(l, id ":") == 1) { print "A\t" NR "\t" option(substr(l, length(id) + 2)); next }
```

An acceptance written `* Q-001: seen`, `> Q-001: seen` or `q-001: seen` falls through to the mention scan and reads `mentioned`, so it declines, while `* Answer: seen` and `> **answer:** seen` read as keep. This fails closed, and the `ID:` side matches `ANSWER_AWK` (`dev-cycle-read.sh:1224-1225`) and `GES_FILE_AWK` (`:146`), so it follows precedent. The cost is a re-ask when the owner answers in a quoted or bulleted shape. Finding 1's message change would make the cause visible.

**Recommendation:** None required. If Finding 1's wording lands, this case explains itself in the output.

#### 4. Cross-reference: SKILL.md:447's parenthetical omits "unless it reads seen, [1] or keep"

**Severity:** Informational (counted in Stage 1; not re-counted)
**Location:** `skills/dev-cycle/SKILL.md:447`; `docs/working/research-2026-12-07-git-exec-state-c2.md:43`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** the filing agent following step 0.4's section 7c lines

Evidence:
```
and its ID only in its heading (a body line naming it, or one starting like an answer label, declines)
```

Read literally, this makes the cycle's own recorded answer lines (`Q-NNN: seen`, which names the ID, and `**Answered:** seen`, which starts like a label) decline as well. Both are the accepting shape. The rule the filer needs is narrower: put no other line that names the ID or starts like an answer label in the body. Stage 1 already asks for "unless it reads seen, [1] or keep".

**Recommendation:** As Stage 1 proposes. Optionally phrase it from the filer's side: "write no other body line naming its ID or starting like an answer label; such a line declines unless it reads seen, [1] or keep".

## What Looks Good

- **`LABEL_AWK` / `label_text` is the right refactor.** One function for the bold-label text rule now serves `ANSWER_AWK` and the entry reader. No other copy of the eight lines exists anywhere in `scripts/` (`rg 'inbold|":\*\*"'` finds only the function). Every `ANSWER_AWK` consumer uses it as a whole program (`board-collect.sh:104`, `questions.sh:975`, `build-loop.sh:3007`, `dev-cycle-read.sh:1428`), so none can define `label_text` twice. Stage 1 found zero behaviour diffs over 9093 generated entries and all 400 real IDs.
- **`GES_SEEN_AWK` still fails closed** if `ANSWER_AWK`'s layout changes. It strips the `$OPTION_AWK` prefix, so `label_text` comes along, and the `"$OPTION_AWK"?*` guard turns any reordering into `refuse baseline: the answer reader could not be built`.
- **Template lines stay quiet.** None of the 24 archived `**If the answer differs:**` lines, nor `**Needs:** … **Status:** ANSWERED`, reads as an answer under the widened label test (archive scan).
- **The case-insensitive mention scans** (`toupper` before matching `Q-[0-9]+`) are applied the same way in both readers, so the A16 fix is symmetric.
- **The CLI surface is unchanged in dispatch 4.** The usage line, the four outcome words, the exit-0 convention, the 7c heading and the NOT-checked line still match their neighbours (dispatch 3's audit holds).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `declined:` fires on the filer's own entry text, worded and routed as an owner objection | Minor | `scripts/lib/git-exec-state.sh:124-128,174,191`; `skills/dev-cycle/SKILL.md:447` | High |
| 2 | "A line that answers" is narrower than the repo's recorded answer shapes (`**Answering …:**`); cross-ref to Stage 1 escalation | Minor | `scripts/lib/git-exec-state.sh:110-115,125-126`; research doc :39-41,129 | High |
| 3 | `ID:` test strips only `- ` and is case-sensitive; label test strips markers and ignores case | Informational | `scripts/lib/git-exec-state.sh:124-125` | High |
| 4 | SKILL.md:447 parenthetical omits "unless it reads seen, [1] or keep" (Stage 1 counted) | Informational | `skills/dev-cycle/SKILL.md:447` | High |

## Overall Assessment

Dispatch 4's interface additions are consistent with the codebase. `LABEL_AWK`/`label_text` follows the `*_AWK` fragment and lower-case function conventions and removes a duplicate instead of adding one. The `--git-exec-baseline` surface and section 7c's output did not change. The remaining issues are about the accept contract, not naming. Finding 2 is a further instance of Stage 1's escalation class: the reader's idea of "a line that answers" is narrower than the promise "an objection anywhere declines", now with a shape from this repo's own archive. Finding 1 is a new routing cost that the stricter rule brings: a fail-closed decline caused by the agent's own entry text is reported and routed as if the owner objected. Both can be fixed in place: a message clause plus one SKILL clause, and a Residuals line or a wider label test. Neither breaks an existing consumer. Every one fails closed except Finding 2, which is the open-objection class the owner is already weighing.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a markdown report saved to docs/reviews/api-consistency-review-2026-12-09-git-exec-state-c2-d4.md, structured per the api-consistency-reviewer skill."
- **Answered:** Yes. This report is saved at that path, with the header, baseline conventions, name-pattern audit, findings (each with Severity, Location, verbatim Evidence, Confidence and Legibility-target), what looks good, summary table and overall assessment. It covers the full branch diff, with the focus on dispatch 4's `LABEL_AWK`/`label_text`, `GES_ENTRY_AWK`, the outcome lines and SKILL.md:447.
- **Out of scope:** security exploitability of the unread shapes (Stage 1 and security own that); the C24-C30 greens (unchanged code, not re-raised); performance.
- **Escalate:** Finding 2 joins Stage 1's escalation-shaped list. The open question for the owner (an objection in an unread shape lets the baseline through) is unchanged by this review, which adds one shape this repo has really used (`**Answering …:**`, questions-archive.md:768 on main).
- **Questions / Decisions:** none new. Finding 1's wording fix is an agent-level change and needs no owner call.
