Commit: 2b75de53

# Architecture Review — feat/git-exec-state-answer-filter (pass 2, fix round)

**Scope:** `c74f03ff..HEAD` (partial: the fix round `b1c37eac`, `7397ff0e`, `2b75de53`), i.e. `git diff c74f03ff..HEAD -- . ':!docs/reviews'` plus this round's override-log rows and rubric cells. Enclosing code read: `ges_load`, `ges_baseline`, `ges_tail` and the accept-rule comment (`scripts/lib/git-exec-state.sh:1-158`); `OPTION_AWK` and the option-rule comment, `check_answer`'s contract table, `answer_word` and `check_answer` (`scripts/lib/dev-cycle-read.sh:1150-1186`, `:1340-1487`); `approval()` (`scripts/build-loop.sh:1990-2009`); `dev-cycle.sh`'s usage block and section 7c (`:85-95`, `:807-815`); the skill's 7c lines and its answers-file paragraph (`skills/dev-cycle/SKILL.md:446-447`, `:1003-1015`); the test file's `both()`, the first-run test and the tie test.
**Date:** 2026-12-15
**Based on:** this pass's fact-check (`docs/reviews/code-fact-check-report.md`, 66 claims, summary from the orchestrator); trust boundaries from `docs/reviews/security-review-2026-12-15-git-exec-state-answer-filter-p1.md` (Commit: `c74f03ff`, the base of this round, so current for it).

Trigger categories: public API / data model (the `declined:` and `refuse baseline:` lines' wording, which the skill now routes on; `check_answer`'s contract gains a stated property), cross-cutting (the skill's filing route for 7c entries; the digest's timing line). In scope.

## Dependency Map

- `scripts/lib/git-exec-state.sh` → `scripts/lib/dev-cycle-read.sh`: `check_answer` + `ANSWER_HEADING` (as in pass 1), and now `answer_word` in `ges_baseline`'s `*)` arm to classify the ` from PATH:LINE` suffix. That is consumer → producer's exported helper. `approval()` (`build-loop.sh:1996`) and `build-loop.sh:3057` already use the same helper, so the producer keeps the one parse of its own suffix. The direction is correct.
- `dev-cycle-read.sh` → `git-exec-state.sh`: comment only (`:1370`, "ges_baseline relies on that"). No code edge, so no cycle.
- `skills/dev-cycle/SKILL.md` (prose an agent follows) → the text of `ges_baseline`'s output lines. The new routing for each outcome keys on words *inside* the message, not only on its prefix: the reading after `declined:`, and "picks no option" after `refuse baseline:`. This is a new protocol edge, and Finding 1 is about it.
- `test/scripts/git-exec-state.bats` ties three lists by text: `ges_load`'s source text, `install.sh`'s `extract_commit` line and `GATE_CODE`.
- `scripts/dev-cycle.sh` section 7c now measures the section's time around `ges_run`. Its comment states the scan's cost per repository.

Where "what counts as accept" lives now:
- **Decision:** `OPTION_AWK` alone (`dev-cycle-read.sh:1168-1183`), read through `check_answer`. `ges_baseline` compares the printed line whole and makes no decision of its own.
- **Description:** in five other places. The reader's own comment (`dev-cycle-read.sh:1154-1156`, the one precise statement), `approval()`'s refusal message (`build-loop.sh:2005`, pre-existing), `ges_baseline`'s two messages (`:134`, `:142`) and the skill's 7c lines (`SKILL.md:446-447`).
- **What the cycle may record:** the skill alone ("says more than its option"), which is by design a grammar-free detector.

## Findings

#### 1. The skill routes `declined:` and `refuse baseline:` on words inside the message, a contract no usage line declares and, for `declined:`, no test holds

**Severity:** Coupling
**Location:** `skills/dev-cycle/SKILL.md:447`; `scripts/lib/git-exec-state.sh:134`, `:142`; `scripts/dev-cycle.sh:93`; `test/scripts/git-exec-state.bats:57`
**Move:** 7 (coupling surface), 3 (module boundary: tool output ↔ agent protocol)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
- `SKILL.md:447` (excerpt): ``` `declined:` with `drop` (the owner's [2]): the change is an agent work item: find what made it, revert it or record why it stands, and file a new entry if the section then still prints "changed". `declined:` with any other reading (an entry closed on `seen` or prose): revert nothing, quote the answer in the final message, and file a new entry under the same heading that asks again.```
- `SKILL.md:447` (excerpt): ```A `refuse baseline:` line that says an answers file line picks no option goes in the final message with its file and line (a `[1]` or `keep` there accepts); any other is one agent work item unless an entry already names it.```
- `git-exec-state.sh:134`: `      ges_decline "$1's answer on the default branch reads ${out% "$1"} to --check-answer, not keep (an answer that leads with [1], 1 or keep accepts; seen or prose picks no option)"; return ;;`
- `dev-cycle.sh:93`: `#             One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY".`
- `git-exec-state.bats:57`: `    case "$2" in w) [[ "$rule" == "baseline written: $h" ]] ;; d) [[ "$rule" == "declined: "* ]] ;; r) [[ "$rule" == "refuse baseline: "* ]] ;; -) : ;; *) false ;; esac \`

The outcome protocol used to be four prefixes, and the skill acted on the prefix. This round splits two prefixes by text inside the line:
- `declined:` by the reading word that `${out% "$1"}` interpolates;
- `refuse baseline:` by the phrase "picks no option".

The declared interface (`dev-cycle.sh:93`) still says `"declined: ..."`. The corpus asserts only the prefix for every `d` case. So the word the skill branches on is free text. Suppose a later edit rewords `:134` (for example "reads option 2", the wording `approval()` uses at `build-loop.sh:2003`, or a fix for fact-check claims 47/50b that rewrites the sentence). Then no test fails, and the agent following `SKILL.md:447` sends an owner's `[2]` down the "any other reading" arm: revert nothing, re-ask. The failure is silent and lands on the owner's attention (a second entry for a decision already made), the cost the route change was meant to remove.

The "picks no option" phrase is pinned by `git-exec-state.bats:207`, so that half is held. But it is a second channel for information the skill already gets in structured form: the OPEN branch of `SKILL.md:446` runs `--check-answer` and acts on its `OPTION Q-NNN from PATH:LINE` line. The baseline mode is only run on entries the cycle reads as ANSWERED. In the normal flow, the open-entry refusals are a defensive path for a cycle that misread the entry.

**Recommendation:**
- Make the reading a declared field of the decline line, for example `declined: READING ...`, in `dev-cycle.sh:93` and in the lib header at `:124-126`.
- Assert it in the corpus, so a `d` case checks `"declined: "*"reads drop "*` or the new fixed form.
- Or have the skill branch on `--check-answer Q-NNN`'s first word (the structured source) and read the `declined:` line only as text for the owner.

#### 2. Library messages restate the option rule and narrate the cycle's policy; knowledge of "what accepts" and "what the cycle does next" sits in three places

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:134`, `:141-142`, comment `:120-121`; `skills/dev-cycle/SKILL.md:446-447`; source of truth `scripts/lib/dev-cycle-read.sh:1154-1156`
**Move:** 2 (responsibility boundaries), 7 (coupling)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
- `dev-cycle-read.sh:1155-1156`: `# token decides: [1], 1 or keep; [2], 2 or drop; [3], 3 or done (a word must be` / `# followed by the end, punctuation or a dash). Anything else, including a hedge`
- `git-exec-state.sh:141`: `        "keep $1"|"drop $1"|"done $1") ges_refuse "$b: an answers file answers it (${out/ "$1" / }), and the cycle closes the entry first" ;;`
- `git-exec-state.sh:142`: `        *) ges_refuse "$b, and its answers file line (${out/ "$1" / }) picks no option, so the cycle leaves the entry open: a line that leads with [1], 1 or keep accepts" ;;`
- `git-exec-state.sh:121`: `# check_answer reads: its leading option, whatever text follows it, and "seen" or prose is unrecognized, which declines.`
- `SKILL.md:447` (excerpt): ``an answer that says more than its option (`[1], but revert the hook first`), in session or in an answers file, is not recorded or closed, and the mode is not run on it.``

The boundary for the *decision* is right. `OPTION_AWK` owns it, `ges_baseline` reads no answer text, and candidate e (a lib-level refusal) was correctly pruned. Two kinds of descriptive text now cross that boundary.

(a) **The option rule restated.** It appears at `:134`, `:142`, `:121` and in the skill's parentheticals, each without the word-boundary qualifier that the reader's own comment carries. That is why `1 yes` and `keep it` are mis-described (fact-check claims 45, 47, 50b, 55). It is message text and fails safe: no restatement feeds a decision. But it is the same drift class as the 2026-12-14 rubric's A20, prose drifting from code, now in four copies, and `approval()`'s `([1], 1 or keep approve)` at `build-loop.sh:2005` is the precedent being copied.

(b) **The cycle's policy, which the lib narrates.** `:141` tells the reader that "the cycle closes the entry first", but the skill now owns a policy the lib cannot see: an answer that says more than its option is *not* closed (fact-check claim 49, `[1], but revert it` from a file). The lib asserts what another component will do, and that component has since changed its rule. The responsibility split is meant to be that the lib reports facts and the skill decides actions. These messages break it, which is why the skill's new detector sentence and the lib's message already disagree.

**Recommendation:**
- Have the lib's lines state only facts: the entry is open, an answers file at PATH:LINE reads X; the answer reads X, not keep. Drop the option-rule glosses and the predictions of what the cycle does.
- Where an owner-facing hint is wanted, use one wording that defers to the reader ("an answer `--check-answer` reads as keep") or cites `OPTION_AWK`'s comment.
- Do the same in the skill's parentheticals, with one pointer to the rule. Its "says more than its option" sentence needs no grammar and should stay as it is.

#### 3. The tie test does not hold `ges_load`'s check of the scan itself (B5), and it finds sourced files by one textual shape

**Severity:** Minor
**Location:** `test/scripts/git-exec-state.bats:255-264`; `scripts/lib/git-exec-state.sh:13-17`
**Move:** 7 (coupling), test as the guard of a cross-tree invariant
**Confidence:** High
**Legibility-target:** for-automated-gate
**Evidence:**
- `git-exec-state.bats:258` (excerpt, enclosing @test continues to `:264`): `    for f in cc-exit-scan.sh $(sed -n 's/^source .*\/\([a-z-]*\.sh\)"$/\1/p' "$top/devcontainer-config/cc-exit-scan.sh"); do`
- `git-exec-state.bats:260`: `        grep -qF -- "/$f" <(grep -B1 -A3 '^ges_load()' "$top/scripts/lib/git-exec-state.sh") || { echo "ges_load does not check $f"; return 1; }`
- `git-exec-state.sh:13`: `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)" && GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh" || GES_SCAN=""`
- `git-exec-state.sh:16`: `  for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"; do`

The `-B1` window includes line 13, the `GES_SCAN` definition, so `/cc-exit-scan.sh` is found there whatever `ges_load`'s loop lists. I ran the inner grep and its only match for `/cc-exit-scan.sh` is that definition line, which confirms fact-check claim 61. `ges_load`'s per-file check (regular file, not a link, `bash -n`) is the transition of `B5` in `docs/reviews/security-review-2026-12-15-git-exec-state-answer-filter-p1.md` (Commit: `c74f03ff`). So the one list entry the test cannot see is the one on the trust boundary.

The sourced-file discovery (`^source .*/NAME.sh"$`) also matches only the scan's current line shape. A new helper sourced with `.`, with indentation, or with a trailing `|| ...` is not tied, and `[ "$n" -ge 2 ]` still passes.

A grep-shaped test is a reasonable price for keeping the scan's header untouched (a host tool). But the invariant it names ("each file it sources is loaded by `ges_load`") is about behaviour, and text windows are a weak proxy for it.

**Recommendation:**
- Give `ges_load` its list as data (for example `GES_FILES=(cc-exit-scan.sh cc-gitdir.sh)`, iterated in `ges_load`) and have the test compare that array with the scan's sourced files.
- Or test the behaviour: for each sourced file, a copy of the tree with that file made a link or removed must print NOT checked naming it. This extends the existing "a missing scan prints NOT checked" test.
- At minimum, narrow the grep to the `for f in` line and widen the source regex to `^[[:space:]]*(source|\.) `.

No boundary moves. This only tightens the guard on `B5`.

#### 4. `check_answer`'s new contract sentence states a two-way property that holds one way, and row 21's pin column does not name the test that relies on it

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1364`, `:1368-1371`
**Move:** 3 (module boundary: a stated contract)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
- `dev-cycle-read.sh:1368`: `# A line ends " from PATH:LINE" exactly when the entry is open (row 21); a bare`
- `dev-cycle-read.sh:1369`: `# "keep ID", "drop ID" or "done ID" is an entry marked ANSWERED (row 22).`
- `dev-cycle-read.sh:1364`: `# 21 | H open, SRC set | R1 ID from SRC | t5 t7`
- `dev-cycle-read.sh:1486` (last line of `check_answer`, `:1418-1487`): `  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi`

The property `ges_baseline` needs is the second sentence, which is correct: a bare `keep ID` implies the entry is marked ANSWERED. It is the right contract and the right place for it. The first sentence says "exactly when", but an open entry with no file line prints `open ID` with no suffix (row 13, and `:1486`'s else arm), so the suffix appears *only* when the entry is open, not whenever it is (fact-check claim 39).

The guarantee is real: the three new corpus cases expect `r` for an open entry a file answers, so a row 21 printed bare would fail the `keep` case. But the row's pin column, which the contract-table test in `dev-cycle.bats` checks, still lists only `t5 t7`. Someone editing row 21 sees no hint of the second consumer except the prose three lines below.

**Recommendation:**
- Change "exactly when" to "only when", and put the load-bearing sentence (bare keep/drop/done means marked ANSWERED) first.
- If the legend allows a cross-file name, add `git-exec-state.bats` ("an open entry a file answers") to rows 21 and 22's pin column. Otherwise keep the prose pointer.

#### 5. The digest script now carries the scan's cost model, and the lib comments on its caller's output order

**Severity:** Informational
**Location:** `scripts/dev-cycle.sh:812-814`; `scripts/lib/git-exec-state.sh:81`
**Move:** 2 (responsibility boundaries)
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
- `dev-cycle.sh:813`: `  # The scan walks the whole checkout, about 0.1 s per repository or worktree in it: most of a digest's time, so it is shown.`
- `dev-cycle.sh:814`: `  echo "Section 7c took $((SECONDS - ges_t)) s."; fi`
- `git-exec-state.sh:81` (excerpt): `# ges_tail HASH ENTRY: the section's closing lines (dev-cycle.sh prints its elapsed time after them): the hash line and, when the state needs an entry (ENTRY non-empty: a change`

Timing the section in the caller is the right place, because the digest owns its own output, and the skill text was correctly changed from "ends with an `Entry heading:` line" to "prints". Two small leaks:
- The comment states a performance fact about `cc-exit-scan.sh`'s walk, which goes stale with the cut the research doc names (not walking loop worktrees in tag mode).
- The lib's `ges_tail` comment now describes what its caller prints after it, a callee knowing its caller's layout.

The line also makes the section's text vary from run to run. I found no consumer that compares digest text whole (the only other reader of "Section 7c took" is the first-run test), so this is harmless today.

**Recommendation:**
- Keep the line.
- Cut the comment to "the scan is most of a digest's time; the research doc's scan-cost note has the measurements".
- Drop the caller reference from `ges_tail`'s comment.

## What Looks Good

- **The route change puts the accept grammar back in one place.** A `you: judgment` entry with `[1] accept` / `[2] not accepted` makes the route's answers the reader's own option words. `[2]` reads `drop` and a later conflicting file line is a `check_answer` skip, so no new reader was added (candidate b). The added sentence ("says more than its option") names no grammar and can only narrow. That is the right shape for an H4 detector over a mechanical route. Pass 1's finding 1 is resolved structurally, not by more body text.
- **`answer_word` in the `*)` arm points the right way.** The producer's own exported classifier is reused (already shared with `approval()`), not a glob over the suffix. Unknown shapes still fail closed (`"$out")` arm, `:140`).
- **The contract is stated at the producer.** `check_answer`'s comment now names its second consumer and says "change them together". The corpus (three open-entry cases, two new) would fail if row 21 ever printed bare. This is the pin pass 1 asked for, modulo Finding 4's wording.
- **The accept-rule comment (`:116-118`)** now says "approval()'s pattern without its answers-file acceptance", which removes the misdirection pass 1 flagged.
- **A7's fallback is real.** The first-run test asserts that loop-worktree records are absent and that the link-target format is hashed (`git-exec-state.bats:63`, `:65`). A change in the scan's `commondir-file` or `link ->` text fails a test loudly instead of producing a false `changed:` in production.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Skill routes `declined:`/`refuse baseline:` on undeclared, partly untested words inside the message; a reword silently turns a `[2]` into a re-ask | Coupling | `skills/dev-cycle/SKILL.md:447`; `scripts/lib/git-exec-state.sh:134` | High |
| 2 | Lib messages restate the option rule imprecisely and narrate the cycle's policy (already contradicted by the skill's new sentence) | Minor | `scripts/lib/git-exec-state.sh:141-142` | Medium |
| 3 | Tie test's grep window passes on the `GES_SCAN` definition, so `ges_load`'s scan check (B5) is unguarded; source regex is one shape | Minor | `test/scripts/git-exec-state.bats:258-260` | High |
| 4 | Contract says "exactly when" (holds one way); row 21's pin column omits the relying test | Minor | `scripts/lib/dev-cycle-read.sh:1364-1371` | High |
| 5 | Digest comment carries the scan's cost model; lib comment describes its caller's output | Informational | `scripts/dev-cycle.sh:813`; `scripts/lib/git-exec-state.sh:81` | Medium |

## Pass-1 dispositions

| Pass-1 finding (rubric row) | Fix round's disposition | Holds? |
|---|---|---|
| 1. `you: fyi` route vs. `seen` declining (A2) | `you: judgment`, `[1] accept` / `[2] not accepted`; detector sentence; `declined:` split by reading | **Holds.** The boundary is now right: the reader owns what accepts and the skill owns what is recorded. The split it introduced creates Finding 1 (the routing word is undeclared). |
| 2. Unstated suffix property; comment misnames `approval()` (A5, A4) | Contract lines in `check_answer`'s comment; three corpus cases; comment corrected | **Holds.** The right contract (bare keep ⇒ ANSWERED) is stated and tested. Its wording is one-directional and the pin column is not updated (Finding 4). |
| 3. Three lists move together (A6) | Tie test over `ges_load`, `install.sh`, `GATE_CODE`; scan header left alone | **Partly.** It ties `cc-gitdir.sh` in all three places and the scan in two. It does not guard `ges_load`'s scan entry, the B5 check (Finding 3). Leaving the host tool's header alone is a defensible scope call. |
| 4. GES_PERL copies the layout rule (A7) | Acknowledged (override-log row), revisit trigger, link-format assertion | **Holds.** The tests now fail loudly on the format drift that mattered. Moving the decision into the scan needs the combined security read, so deferring it is correct. The revisit trigger has no detector of its own, but the tests are one. |
| 5. Shared consume-the-answer pattern (no row) | None needed | Unchanged. Still two callers. |
| 6. Measurement and policy in one file (no row) | None needed | Unchanged. The file is 158 lines and the seam is still clean. |

## Overall Assessment

The fix round improves the structure. The main pass-1 concern (finding 1) is fixed the right way. The route now uses the reader's own option words, so the accept grammar has one owner again, and the cycle's extra care is a grammar-free detector that can only narrow. No Structural finding.

The single most important concern is new and comes from the same change. The skill now branches on words inside `ges_baseline`'s messages, but the declared interface is still four prefixes and the corpus checks only the prefixes. The tool's output text has become an agent protocol without being declared as one, and a cosmetic reword (which fact-check claims 47/49/50b invite) would silently send the owner's `[2]` to a re-ask. Fix that by declaring and testing the reading field, or by routing the skill on `--check-answer`'s structured word. The fact-check's imprecise restatements are best fixed by removing them from the lib's messages, not by correcting them (Finding 2). The lib should report facts and leave the option rule to `OPTION_AWK` and what happens next to the skill.

Findings 3 and 4 are small, cheap tightenings. All are fixable in place.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/architecture-review-2026-12-15-git-exec-state-answer-filter-p2.md, structured per the architecture-review skill.
- Answered: yes
- Out of scope: correctness of each message's wording (the fact-check owns it), the security weight of Finding 3's unguarded `B5` check (security-reviewer's), the research docs' stale lines (fact-check claims 19a, 20, 35: doc accuracy, not structure). I did not run the full test file (the fact-check ran it). I ran one read-only grep to confirm claim 61.
- Escalate: Finding 1 should be weighed with api-consistency, because it is an output-contract question as much as a structural one. If the fix for claims 47/49/50b rewords `ges_baseline`'s messages before Finding 1 is addressed, the skill's `declined:` routing can break silently. Finding 3 touches `B5` (security review p1, Commit `c74f03ff`), so the security reviewer may want to rate the unguarded scan entry.
- Questions I would have asked: whether the owner-facing hint in `:142` ("a line that leads with [1], 1 or keep accepts") is wanted at all, since the skill puts that line in the final message.
- Decisions I made: I rated Finding 1 Coupling, not Structural. Its failure misroutes attention and cannot cause a wrong write. I rated the restatements Minor, not Coupling, because no restatement feeds a decision.
