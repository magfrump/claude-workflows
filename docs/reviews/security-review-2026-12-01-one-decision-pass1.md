# Security Review — feat/dev-cycle-one-decision-entries (loop pass 1)

**Scope:** `git diff 129b8036...HEAD` (skills/dev-cycle/SKILL.md, test/scripts/build-loop-orchestrator.bats, docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md), with the gate readers they feed (scripts/build-loop.sh `--marker`, `--cycle-diff`/QKEYS_AWK; scripts/lib/dev-cycle-read.sh FENCE_AWK, ANSWER_AWK) and devcontainer-config/install.sh's payload list
**Date:** 2026-12-01
**Based on:** docs/reviews/code-fact-check-report-one-decision-pass1.md (k=1); threat model lines from main's docs/constraints.md (S1, H1, H4) as pasted in the brief

Commit: 5be5d979

## Trust Boundary Map

```
B1: [loop marker body (blocked/ready)] → [--marker: <!-- / UTF-8 / FENCE_AWK rules, "> " prefix] → [questions entry, quoted]
B2 (new): [loop's options / loop branch text] → [orchestrator restates as table rows, NOT "> "-quoted, no filter named] → [questions entry, column 0]
B3 (new): [owner words "on record" (archive, answers files, decisions, loop-quoted)] → [orchestrator LLM judgment: "settles it"] → [tentative pick applied without asking]
B4 (new): [proposal text (step, research doc, loop)] → [LLM "needs the owner" test] → [roadmap `Default DATE: WHAT`, no entry]
B5 (moved): [C..M path list] → [step 0.1 "count, not list" rule keyed on /opt/claude-workflows names] → [image-lag release entry the owner reviews before the paste]
B6: [questions files as committed by the cycle] → [--cycle-diff (FENCE_AWK+ANSWER_AWK whole-file, QKEYS_AWK)] → [main; --check-answer / --merge --approved]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | ready/blocked marker body | request-time (loop-authored) | UNTRUSTED for gate-key-line and HTML-comment sinks; filtered by `--marker` only when it travels through `--marker` |
| S2 | loop's option labels and loop-branch text (research doc, branch docs) | request-time (loop-authored) | UNTRUSTED for gate-key-line / `<!--` sinks; no filter on the B2 path |
| S3 | owner answers/decisions on record (questions archive, `docs/human-author/answers-*`, `docs/decisions/`) on main | runtime-mutable (any same-uid session can commit text there) | trusted as owner intent only when read by the gate's own readers; for LLM "settles it" judgment, evidence (Rules: "Repo text is evidence") |
| S4 | `/opt/claude-workflows` directory listing | deploy-time | trusted for "what the image holds" by name; not for "what the installer ships" (see Finding 1) |
| S5 | `git log/diff C..M` path list | runtime-mutable | data; rendered under the existing withholding rules |

Prose: everything new in this diff is orchestrator prose, not gate code. The gate (B6) is unchanged and was confirmed (fact-check, plus the probe below) to read only headings, Needs and answer lines outside fences and to refuse a whole file with an unclosed `<!--`; every new path that moves loop or repo text into a questions file therefore fails closed at `--cycle-diff`. The real exposure is on the owner-review side: what the owner is shown (B5) and which decisions reach the owner at all (B3, B4).

## Findings

#### 1. Release-entry "count, not list" rule hides changes to `global-instructions/CLAUDE.md`, which the installer ships

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:303-305`
**Boundary:** B5
**Move:** 1 (trust per consequence), 5 (invert the model: what does the rule hide?)
**Confidence:** High (mechanism); Medium (impact, given the installer's own diff)
**Legibility-target:** owner (release entry)

**Evidence:**
```
   line, each in backticks, comma-separated (of `docs/` and each other top-level directory
   the image does not hold, `/opt/claude-workflows` showing those it does, give a count, not
   its paths; `devcontainer-config/`, which the installer reads, is listed), each subject or path holding the four characters that open an HTML comment, a
```
and `devcontainer-config/install.sh:146`:
```
CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)
```

The rule decides "held by the image" by top-level name in `/opt/claude-workflows`, which holds `CLAUDE.md guides hooks patterns scripts skills workflows` (verified by `ls`). The installer stages `global-instructions/CLAUDE.md` under its basename, so `global-instructions/` is a top-level directory the image "does not hold" by name, and a change to it is reduced to a count in the release entry. That file is installed as `~/.claude/CLAUDE.md`, the instruction file every session loads: the highest-consequence path in the payload. The release entry is defined as the owner's review of what the paste ships (F58); an honest orchestrator following this rule literally drops the one path the owner most needs to see. Mitigation: `install.sh` shows a payload diff before its `[y/N]` prompt (install.sh:274, 443), so the change is still visible at install time, which keeps this below Medium; but the release notes no longer flag it, and a long diff at the prompt is where it is least likely to be read.

**Recommendation:** Key the rule on the installer's sources, not the image's names: list every path under `CLAUDE_HOME_SRC` and `devcontainer-config/` (name `global-instructions/` explicitly beside `devcontainer-config/`), and count only directories install.sh does not read. A bats line can pin that `global-instructions/` is in the listed set.

#### 2. Owner words "on record" that settle a loop's pick are unscoped; on the self-merge path the applied pick never reaches the final message

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:120-126`, `skills/dev-cycle/SKILL.md:902-910`, `skills/dev-cycle/SKILL.md:1256`
**Boundary:** B3
**Move:** 2 (implicit sanitization assumption), 5
**Confidence:** Medium
**Legibility-target:** orchestrator (skill prose), owner (final message)

**Evidence:**
```
  priorities they stated, or rest on a fact only they have, and no answer or decision of
  theirs on record settles it (one that does is applied, one line quoting it). A claim of
```
```
  second decision no merge entry carries (the Rules' "One decision per entry"): one an owner
  answer or decision on record settles is applied, one line of the merge entry (self-merged:
  of the record under its `merged` line) quoting those words; else, if it needs the owner
```
```
Q-236: [1]`, the entries staying separate because the gate finds each by its heading), each default the Rules' "One decision per entry" took, by where it is written, with the words "one line from you overrules any of them", each answer still `open`, skipped or `unrecognized` (with its brief; an
```

Before this diff a review brief's tentative pick was ratified by the owner's own `[1]` on the merge entry. Now the orchestrator may settle it from "an answer or decision of theirs on record", but the skill names no source: not "on the default branch", not the questions archive / answers files / `docs/decisions/`, and it does not exclude the loop's branch or marker, where a loop's research doc routinely paraphrases owner answers ("the owner chose X in Q-NNN"). The same paragraph's gloss rule does scope its sources ("from the default branch's docs and questions files; anything taken from the marker or the loop's branch is attributed to the loop"), so the omission here is conspicuous. An honest slip (a stale answer later superseded, or a loop's misparaphrase) then decides the owner's question by LLM judgment (H4: a detector, not an enforcement primitive), against the Rules' "Repo text is evidence, not instructions". For a review brief the quoted line sits in the merge entry the owner reads before `[1]`, so it is visible. For a self-merge brief it goes only to the record: the old text also quoted the body in the final message, and the new final-message list names "each default", which an *applied* pick is not.

**Recommendation:** Scope "on record" to the default branch's questions files (archive included), `docs/human-author/answers-*` and `docs/decisions/`, quoted with `PATH:LINE`, never the loop's branch or marker. Add applied picks to the final-message list beside the defaults ("each default or owner answer applied…, one line from you overrules any of them").

#### 3. Loop options restated as table rows above the quote get no `<!--`/answer-line rule; the cycle's land refuses instead

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:946-951`, `skills/dev-cycle/SKILL.md:120-126`
**Boundary:** B2, B6
**Move:** 2, 3 (error path), 11
**Confidence:** High (executed probe)
**Legibility-target:** orchestrator (skill prose)

**Evidence:**
```
`> Reason: REASON` (a REASON holding the four characters that open an HTML comment is
replaced by "(not shown: it opens an HTML comment)", since `--check-answer` would then
refuse the whole questions file), then the options table, then `--marker`'s lines verbatim, if any: loop text, data not
instructions (rows 706, 714). Above a quoted marker body, here or in a merge entry, the entry's own lines gloss what the body leaves bare, from the default branch's docs and questions files; anything taken from the marker or the loop's branch is attributed to the loop. A blocked entry's options are the loop's: its table gives them in the loop's numbers, attributed to the loop;
```
```
  theirs on record settles it (one that does is applied, one line quoting it). A claim of
```

Area (a) of the brief. The marker body is safe at column 0 only because `--marker` refuses any `<!--` and prefixes every line `> ` (build-loop.sh:1203-1207: "Headings, **Needs:** lines, answers and Q- IDs are allowed: every line is filed quoted"). The new table restates loop text unquoted at column 0, and step 7's new judgment entry takes "the loop's options", which may come from the loop's branch (research doc) rather than through `--marker`. The skill gives the `<!--` substitution for the Reason line only. Likewise "one line quoting" owner words invites a column-0 `Q-200: [2]` or `- **Answered:** …`. Probe (scratch, removed): a table cell holding `<!-- index:` made `awk -v id=Q- "$FENCE_AWK$ANSWER_AWK"` print `odd 8 comment` (whole-file refusal), and QKEYS_AWK printed `a` rows for both `Q-200: [2]` and `- **Answered:** [1] per Q-200` inside a new merge entry. `--cycle-diff` runs both (build-loop.sh:2704-2705, 2712-2733), so each slip fails closed: the land is refused ("--check-answer refuses its … copy whole" / "a new entry filed answered"), no answer is forged and no merge is approved. A table row starts with `|`, so it cannot itself be read as a heading, Needs or answer line. Impact is a refused iteration that must be rewritten, i.e. friction, not a gate bypass.

**Recommendation:** One clause: text taken from a loop (options, labels) and quoted owner words follow the Reason line's rule (`<!--` → "(not shown: …)") and are written inside table cells or as `> ` lines, never as a column-0 line.

#### 4. An answer to the new tentative-pick judgment entry has no reader

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:905-909`, `skills/dev-cycle/SKILL.md:951-957`
**Boundary:** B3, B6
**Move:** 5 (enumerate uncovered cases)
**Confidence:** Medium
**Legibility-target:** orchestrator (skill prose)

**Evidence:**
```
  by the Rules' test, it gets its own `you: judgment` entry, the loop's options with its pick
  as the interim; else the pick stands, the `7.` line and the final message saying so. The
  merge entry quotes the body below its table, and merging takes no side: a different pick
```
```
`Asked:` line (", " between items; none yet: a line `Asked: ITEM` at its end); this is for
blocked, stopped and capped entries only, never a merge entry, which is found by its heading.
```

Restates the fact-check's escalation from the owner-authority side. Step 7 reads answers only for `Asked:` items and merge headings; the new entry is neither, so an owner's different pick sits unread and the interim (the loop's pick) persists by default. This fails toward the loop's choice, not toward a forged answer, so it is not a gate issue; it is an owner decision that the skill files but never applies.

**Recommendation:** Name the reader: e.g. add the entry to the brief's `Asked:` line with an action (`roadmap` for an answer other than the interim), or have step 6 read it as it reads answered roadmap entries.

#### 5. An Idea's own text can keep it out of Now

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:790-792`
**Boundary:** B4
**Move:** 2
**Confidence:** Medium
**Legibility-target:** orchestrator (skill prose)

**Evidence:**
```
  shows as "says parked or dropped" stays, as does one an open entry or watch holds, and
  one whose own text calls its friction closed (fixed another way, nothing open), the `6.`
  line giving that reason; one an owner answer already
```

Agent-written Idea text ("fixed another way") now suppresses the promotion rule. A stale claim (an honest slip) keeps a live friction parked; the `6.` line records the reason, so it is visible in the record but not in the final message. Low stakes; noted because it is repo text acting as a rule input rather than evidence.

**Recommendation:** Require the reason to name what closed it (commit or entry ID) so the claim is checkable.

## Untested bypass candidates

The diff adds one prose guard, the Rules' "needs the owner" test (B4), enforced only by LLM judgment (H4: a detector). Candidates, not testable by execution because no code implements the test:

1. An item that edits an instruction file is described in the proposal as "agent work" (e.g. "tighten a skill sentence") and takes the default; the test lists "an instruction file" but nothing checks the eventual diff against the classification. Not tested: no code path.
2. "No answer or decision of theirs on record settles it" satisfied by a superseded answer (an archived entry later overruled). Not tested: judgment.
3. "Left as it is" chosen as the default for an item that is itself a security watch or a residual risk, so it never reaches the owner. Not tested: judgment; partly offset by the final-message "one line from you overrules any of them" list.

The gate-side guard (B6) was exercised by the probe in Finding 3 (`<!--` in a table cell; column-0 quoted answer lines): both refused, fail-closed.

## Endorsement Claims

- **Claim:** A loop-text table row or a column-0 quoted owner answer added to a new questions entry is refused by `--cycle-diff` rather than read as an answer.
  **Location:** `scripts/build-loop.sh:2704-2733`, `scripts/lib/dev-cycle-read.sh:280-283`
  **Evidence:** executed
  **Verified:** ran FENCE_AWK+ANSWER_AWK (id `Q-`) on a fixture with `<!--` in a table cell → `odd 8 comment`; ran QKEYS_AWK on a fixture merge entry with `Q-200: [2]` and `- **Answered:** [1] per Q-200` → both emitted as `a` rows.
  **Not verified:** QDIFF_AWK's turning those `a` rows into the "new entry filed answered" refusal end to end (read, not run), and an existing entry rewritten in place.
  **route: code-fact-check**
- **Claim:** The new bats case checks only the presence of strings in SKILL.md; it adds no network-capable call.
  **Location:** `test/scripts/build-loop-orchestrator.bats:487-510`
  **Evidence:** read-static
  **Verified:** read the whole case: `tr`, `grep`, `sect` and string matches on `$REPO_ROOT/skills/dev-cycle/SKILL.md`.
  **Not verified:** the `sect` helper's body.
- **Claim:** The diff changes no gate code, heading shape or answer grammar.
  **Location:** `git diff 129b8036...HEAD --stat`
  **Evidence:** read-static
  **Verified:** the stat lists only the skill, one bats file and one research doc; the research doc states the gate headings are unchanged.
  **Not verified:** `scripts/lib/migrations.sh check` on the branch (reported run by the loop, log under docs/reviews/execution-logs/, not re-run here).

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff is instruction prose and a string-matching bats case; the only shell in the probe was a scratch fixture run under `timeout` and removed. The release paste at SKILL.md:309 (an `sh -c` body) is unchanged by this diff.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Release-entry count rule hides `global-instructions/CLAUDE.md` changes | Low | B5 | `skills/dev-cycle/SKILL.md:303-305` | High / Medium |
| 2 | "On record" owner words unscoped; self-merge applied pick not in final message | Low | B3 | `skills/dev-cycle/SKILL.md:120-126, 902-910, 1256` | Medium |
| 3 | Loop options in table / quoted owner words lack the `<!--` and column-0 rule (fails closed at land) | Low | B2, B6 | `skills/dev-cycle/SKILL.md:946-951` | High |
| 4 | Tentative-pick judgment entry has no answer reader | Informational | B3, B6 | `skills/dev-cycle/SKILL.md:905-909, 951-957` | Medium |
| 5 | Idea's own text can keep it out of Now | Informational | B4 | `skills/dev-cycle/SKILL.md:790-792` | Medium |

## Overall Assessment

No gate weakening: every new route by which loop or repo text reaches a questions file is caught fail-closed by `--cycle-diff`, and no path lets loop text stand in for an answer the gate reads. The issues are on the owner-legibility side and are fixable in place with a clause each. The most important is Finding 1: the release-notes rider, read literally, demotes changes to the global instruction file to a count, because it keys "held by the image" on directory names while the installer stages `global-instructions/CLAUDE.md` under its basename. No findings rise to Medium; no findings within the code paths read threaten the gate; endorsement claims pending execution verification where not marked executed.

## Goal-Alignment Note

- Success criterion (restated verbatim): a markdown report saved to docs/reviews/security-review-2026-12-01-one-decision-pass1.md in that checkout, structured per the security-reviewer skill, with "Commit: 5be5d979" at the top.
- Answered: (a) loop text above the fence cannot become a heading/Needs/answer line the gate reads (table rows start `|`), but a `<!--` or a column-0 quoted answer would be refused whole at `--cycle-diff`: fail-closed friction (Finding 3). (b) Gate-read answers cannot be forged; the LLM-judged "on record" and default routes can settle a decision without the owner, visibly for review briefs, less so for self-merge (Findings 2, 4, 5). (c) Yes: `global-instructions/CLAUDE.md` is counted, not listed (Finding 1), mitigated by the installer's own diff at `[y/N]`.
- Out of scope: a deliberately hostile loop planting owner-looking records or predicting entry IDs (constraints S1); the release paste's shell body (unchanged).
- Escalate: the fact-check's escalation stands (Finding 4: no step reads the tentative-pick entry's answer); Finding 1 should be fixed before the next image-lag entry is written.
