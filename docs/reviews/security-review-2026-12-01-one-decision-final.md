Commit: 538eb49f

# Security Review — feat/dev-cycle-one-decision-entries, final confirming pass (full branch)

**Scope:** `git diff refs/heads/main...HEAD -- skills test docs/working` (HEAD 538eb49f): skills/dev-cycle/SKILL.md, test/scripts/build-loop-orchestrator.bats, docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md. `docs/reviews/` is out of scope.
**Date:** 2026-12-01
**Based on:** docs/reviews/code-fact-check-report-one-decision-final.md (k=3 merged: 0 Incorrect; skill text and bats pins Verified by all three). Threat model: H1, S1, S10 from `git show main:docs/constraints.md`.

## Trust Boundary Map

```
B1:       [owner answer line / answers file on main] → [--check-answer (ANSWER_AWK, gate code)] → [step 7 action: keep / drop / done / unrecognized]
B2 (new): [unrecognized answer on an entry offering [4]] → [step 7: Applied Q-NNN=redispatch, step 10 "Answered for you" (+PATH:LINE)] → [re-dispatched loop reads the answer and the [4] cell from main itself]
B3 (new): [loop marker body (loop text, --marker-scrubbed)] → [cycle picks the loop's "strongest other option"] → [[4] merge with ALT cell, committed on main]
B4:       [owner answer on main] → [--merge --approved (approval(): keep + exact merge[-gate]-STEM-SHA12 heading)] → [default branch]
B5 (new): ["owner words on record" (answer line, answers file, decisions record on main)] → [cycle judges it "settles" an item] → [item applied, one quoted PATH:LINE line; or a loop's pick overridden]
B6:       [user message in session] → [step 9 label → "Q-NNN: [N]" ("merge" alone = [1]; batch never answers a [4])] → [questions file on main]
B7 (moved): [paths changed C→M] → [step 0.1 release entry: list vs count, keyed on install.sh's CLAUDE_HOME_SRC + devcontainer-config/] → [owner's install decision]
```

Input-source classification:

```
S1: answer line in a questions file at main      — runtime-mutable (owner commits; also cycle-written: step 9 session
                                                    translations, step 0.1's "Q-NNN: met — image C ..." close)
                                                    — trusted as owner authority only where the owner wrote it or step 9
                                                    transcribed their words; untrusted toward "settles an item" otherwise
S2: answers file docs/human-author/answers-* at main — runtime-mutable (owner) — trusted as owner words (read via PATH:LINE)
S3: --marker body (loop text from the loop's branch) — per-loop — UNTRUSTED toward the cycle's decisions; data in cells / "> " lines
                                                    (scrubbed, "<!--" refused, 100x300-byte cap by build-loop.sh --marker)
S4: ALT text in the [4] cell (cycle-written from S3, on main) — runtime-mutable — UNTRUSTED toward merge decisions; owner-visible
S5: --check-answer / approval() output             — code (gate, image copy per H1) — trusted
S6: user message in session                         — request-time — trusted only by step 9's ID-plus-option rule
S7: CLAUDE_HOME_SRC / PAYLOAD in devcontainer-config/install.sh — code-constant (on main) — trusted for the list/count split
```

The branch changes no file under `scripts/` (verified: `git diff --name-only main...HEAD` outside `docs/reviews/` is the three files above), so every gate (B1, B4) is unchanged and H1 holds. The new crossings are prose the orchestrating agent follows: [4] answers become re-dispatches (B2) carrying loop-sourced ALT text (B3), and the cycle may now apply "owner words on record" to settle an item without an entry (B5). Pass 7's findings 1 and 4 (the cycle's own read of the answer line) are resolved by 79fe11ed: step 7 no longer reads the line; pass 7's finding 2 is resolved by the PATH:LINE addition at step 10 (:1238); finding 3 by step 9's "whole label, "merge" alone being [1]", "nor answers a [4]" and the final message's separate [4] wording (:1166-1170, :1268).

## Findings

#### 1. The re-dispatched loop, not the gate, now decides whether an answer means [4]

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:988-991`, `:1237-1239`
**Boundary:** B2, B3
**Move:** 2 (implicit sanitization assumption), 3 (error path)
**Confidence:** Low

**Evidence:**
> `unrecognized`: the record and the final message, but on an entry offering [4] it re-dispatches as `done` (the loop reads the answer from the default branch: a [4] has it apply ALT; `--approved` reads only [1], for one tip, so the new tip gets its own merge entry)

The fix for pass 7's finding 1 moved the hand read of the answer line from the cycle to the re-dispatched loop. Every `unrecognized` result on a [4] entry is routed back, so the loop alone decides what the answer means. That includes the case the gate also prints `unrecognized`: an entry set ANSWERED with no answer line, an honest slip. The loop prompt never says what a [4] means (the fact-check's r2 escalation). The loop therefore learns it from the merge entry, and a `> `-quoted marker body below that entry's table can hold the loop's own option list (`[4] ...`). A loop that takes a quoted line, or prose such as "merge", for the answer would apply an ALT the owner did not choose. This fails closed for merging: the changed tip gets its own merge entry (B4 unchanged). The cost is one dispatch of the cap and a misapplied owner choice that the owner must catch on the next entry. No security property is breached. That is why this sits at Low, and only because it is an integrity gap that could land.

**Recommendation:** Have step 10's "Answered for you" line for a [4] redispatch say which line the gate read (the entry's first `Q-NNN:` line, or the answers file's PATH:LINE) and that a missing line means "no [4]: keep the pick". The gate unit the research doc proposes (`--check-answer` printing `alt` for `[4]`) removes this read entirely.

#### 2. A pick that owner words on record contradict still self-merges

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:908-917`
**Boundary:** B5
**Move:** 5 (invert the access-control model)
**Confidence:** Medium

**Evidence:**
> an owner answer the Rules name that settles it is applied, one line of the merge entry or record quoting it with its PATH:LINE; else it stands, named on the `7.` line. [...] a self-merge brief's record and final message name it under its `merged` line [...] A different pick the user names later becomes a roadmap item. A skip is recorded, and the merge goes ahead.

"Applied" is defined only as quoting a line. When the owner's recorded words settle the question against the loop's pick, the tip still embodies the pick. For a self-merge brief, "the merge goes ahead" with no step that returns it to the loop. The owner's recorded call is quoted beside a merge that contradicts it, and only "a different pick the user names later" becomes a roadmap item. Self-merge's floor still keeps instruction files, gate code and dot paths out of self-merge, so the reachable impact is limited to floor-allowed paths. In those paths, code lands on main that the owner's recorded decision rejected. This is an honest-slip path, because the loop simply did not see the answer.

**Recommendation:** One clause: an owner answer that settles the pick against the loop goes back to the loop as a `done` re-dispatch (or, for a self-merge, a roadmap agent item filed in the same iteration, quoting the PATH:LINE) and is never merged as-is under that quote.

#### 3. "A questions file's answer line" also matches cycle-written answer lines

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:126-129` (Rules), against `:367-368` (step 0.1's close)
**Boundary:** B5
**Move:** 1 (trust per consequence)
**Confidence:** Medium

**Evidence:**
> no answer or decision of theirs settles it: one on the default branch, in a questions file's answer line, an answers file (`docs/human-author/answers-*`) or a `docs/decisions/` record naming the owner's call, never a loop's branch or marker, is applied

and step 0.1: "under that line, `Q-NNN: met — image C holds the gate code of main M`".

"Naming the owner's call" qualifies only the decisions record. The cycle itself writes some answer lines in the questions files. Step 0.1's image-lag close writes one, and step 9 writes session answers (the owner's words, so those are fine). Read literally, the source list counts the cycle's own `met —` line as "an answer of theirs". That line's text is fixed (`--cycle-diff` accepts exactly that change on those slugs), and it speaks only to image freshness. It cannot plausibly settle a loop's pick or a roadmap item, so no reachable mechanism results. This is a wording hardening note. The cheap fix is to qualify the whole source list, not only the decisions record.

**Recommendation:** "...an answer line the owner wrote or step 9 transcribed, an answers file or a `docs/decisions/` record naming the owner's call...".

## Untested bypass candidates

Guardrail: "owner words that settle an item come only from the default branch's answer lines, answers files or decisions records" (B5). Candidates:
- A cycle-written `Q-NNN: met — ...` answer line (Finding 3). Traced in the text. Not executed: the reader is an agent.
- An untracked `docs/human-author/answers-*` file in MAIN_WT (several exist in /workspace's working tree today). The rule says "on the default branch", and the final message's "an answer written only in a working tree is not applied" agrees. The cycle's own read of an answers file for "settling" does not go through `--check-answer`, though. Not executed.
- An owner quote inside a `> `-quoted marker body on main (loop text that quotes the owner). It is excluded by "never a loop's branch or marker", but the quote sits in a questions file on main. Traced: the Rules limit sources to answer lines, and a `> ` line is not one. Not executed.

Guardrail: "on an entry offering [4], `unrecognized` re-dispatches" (B2). Candidates:
- ANSWERED with no answer line: re-dispatches (Finding 1). Traced.
- `**[4]**` or ` [4]` written by the owner: the gate prints `unrecognized` (only [1]-[3] are recognised), so it re-dispatches. Traced against pass 7's reading of `option()`. Not executed.
- `[4]` on an entry whose table has no [4]: the result is `noted`, with no re-dispatch. Traced in the text.

## Endorsement Claims

- **Claim:** The branch changes no gate code. `scripts/`, `hooks/` and `devcontainer-config/` are absent from `git diff --name-only refs/heads/main...HEAD` outside `docs/reviews/`.
  **Location:** branch diff
  **Evidence:** executed
  **Verified:** the name-only diff lists only the skill, the bats file and the research doc.
  **Not verified:** whether the merge entry for this branch is filed `merge-gate-` (the skill path is in GATE_CODE).
- **Claim:** A `[4]` answer cannot reach `--merge --approved`: step 7 routes it to `redispatch`, and `approval()` approves only `keep` for the exact heading.
  **Location:** `skills/dev-cycle/SKILL.md:988-991`; `scripts/build-loop.sh` `approval()` (context)
  **Evidence:** read-static
  **Verified:** step 7's text and pass 7's read of `approval()`. The fact-check final pass verified the step 7 sentences.
  **Not verified:** `answer_word`'s rewrite of a `from PATH:LINE` result before `approval()`'s `case`.
  **route: code-fact-check**
- **Claim:** The release entry's list/count split matches what the installer stages: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`, plus `devcontainer-config/` PAYLOAD items (`dc_paths` = basename of SRC/ITEM).
  **Location:** `skills/dev-cycle/SKILL.md:308-311`; `devcontainer-config/install.sh:121`, `:146`, `:488-510`
  **Evidence:** read-static
  **Verified:** the two arrays and `assemble`'s callers (`:509`, `:909`).
  **Not verified:** any later installer read of a repo path outside `assemble`/`extract_commit` (grep found none by `$REPO`-style variable).
- **Claim:** Loop text reaches the merge entry scrubbed. `--marker` prefixes each line with `> `, refuses a body line holding `<!--`, and caps the body at 100 lines of 300 bytes.
  **Location:** `scripts/build-loop.sh:124-140` (usage text)
  **Evidence:** read-static
  **Verified:** the `--marker` usage comment.
  **Not verified:** the scrub implementation itself, and the ALT cell, which the cycle writes from that output by hand.
- **Claim:** The new bats case reads only the repo's own skill file and invokes no network-capable binary.
  **Location:** `test/scripts/build-loop-orchestrator.bats:507-540`
  **Evidence:** read-static
  **Verified:** the test body (`tr`, `awk`, `grep`, `sect`).
  **Not verified:** `sect`'s definition earlier in the file.

Primitive sweep: no dangerous primitives in scope. The diff is instruction prose plus a grep/awk test over a repo file. There is no exec of variable text, no fetch, no deserialization and no path construction from input.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Re-dispatched loop, not the gate, decides whether an answer means [4] | Low | B2, B3 | `skills/dev-cycle/SKILL.md:988-991` | Low |
| 2 | A pick contradicted by owner words on record still self-merges | Low | B5 | `skills/dev-cycle/SKILL.md:908-917` | Medium |
| 3 | "a questions file's answer line" also matches cycle-written answer lines | Informational | B5 | `skills/dev-cycle/SKILL.md:126-129` | Medium |

## Overall Assessment

The branch is prose-only on the gate side: nothing under `scripts/` changes, `--approved` still merges only `keep` for one exact tip, and every new path fails closed for merging. Pass 7's four findings are resolved in the text. What remains is integrity rather than exploitability. The [4] meaning is read by a loop instead of the gate (Finding 1). A self-merge can land a pick that the owner's recorded words reject (Finding 2, the most worth a one-clause fix). The source list for owner words is one qualifier short (Finding 3). All are fixable in place, and none indicates an architectural problem. No findings at Medium or above within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

- **Success criterion (verbatim):** a critique saved at docs/reviews/security-review-2026-12-01-one-decision-final.md (first line `Commit: 538eb49f`), structured per the security-reviewer skill.
- **Answered:** a security design review of the full branch diff, with pass 7's findings checked against HEAD (all four resolved) and the release-entry rider checked against `install.sh`.
- **Out of scope:** `docs/reviews/`. Hostile-loop and hostile-branch-author mechanisms (S1). The research doc's line-number and tally staleness, which the fact-check owns.
- **Escalate:** none. No HALT pattern matched.
- **Questions:** whether Finding 2's override should go back to the loop or to a roadmap item is a design call for the branch author, not the owner.
