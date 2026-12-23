Commit: 486b3096

# Architecture Review — feat/git-exec-state-accept-rule (final confirming pass 3, iteration 4)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 486b3096 (13 files). Focus: the boundary between `scripts/lib/git-exec-state.sh` and `scripts/lib/dev-cycle-read.sh` (the copied entry grammar, the coupling to `check_answer`'s row wording, `GATE_CODE`'s growth), and whether iteration 4's S-record design closes the convergence problem.
**Date:** 2026-12-14
**Based on:** Stage-1 merged fact-check summary (k=3; `docs/reviews/code-fact-check-report-2026-12-14-git-exec-state-accept-rule-final3-r{1,2,3}.md`), especially F1 (Incorrect, executed). Trust boundaries are cited from `docs/reviews/security-review-2026-12-10-git-exec-state-accept-rule-final2.md` (Commit: `35f2a398`). That security review predates this diff, so its boundaries may be stale.

## Dependency Map

- `scripts/dev-cycle.sh` → `scripts/lib/dev-cycle-read.sh` (sourced first) → `scripts/lib/git-exec-state.sh`. The second source is checked with `ges_ok`: a regular file that parses. It is used for section 7c and `--git-exec-baseline`.
- `git-exec-state.sh` → `dev-cycle-read.sh`. It reads the lib's globals and functions by name: `check_answer`, `answers_index` (`ANS_BAD`, `ANS_WHY`), `isanswers`, `nul_list`, `main_file` (`FILE_OUT`, `FILE_WHY`), `main_entry`, `FENCE_AWK`, `rawfile` and `MAIN_SHA` (header at :8-9). The dependency points one way: the reader lib never names the new lib, apart from two comments, at :1163-1165 and :1371-1372.
- `git-exec-state.sh` → `devcontainer-config/cc-exit-scan.sh` → `cc-gitdir.sh`. Both are sourced inside `ges_run`'s subshell. The path is resolved physically, from `../..` of the lib. `install.sh` stages both files into `claude-home/devcontainer-config/` so the image keeps the repo's layout. Both files are now `GATE_CODE`.
- Output contract: `ges_baseline` turns `check_answer`'s one-line prose output into an accept or a refusal with a `case` table on its wording (:218-224).

So the direction is sound. A new leaf lib depends on the reader lib, and the gate depends on a host tool. The open question is how the leaf composes the reader's verdict with its own grammar.

## Findings

#### 1. The accept rule is not a narrowing of `check_answer`: the entry as filed is chosen in the direction that accepts more, so the convergence problem recurs at a new seam

**Severity:** Structural
**Location:** `scripts/lib/git-exec-state.sh:180-193` (`ges_filed`), `:219` (case arm), `:235-240`; `docs/working/research-2026-12-07-git-exec-state-c2.md:191`
**Move:** 2 (responsibility boundaries), 7 (coupling surface)
**Confidence:** High (executed: fact-check F1 with a `[2]` objection, plus this review's prose-objection variant below)
**Legibility-target:** the lib's accept-rule header comment (:109-114, :207-212) and research §8 "Newest filing, not oldest"

This sits on `B3` ("git history of the questions files → ges_filed → 'entry as filed' copy") and `B4` ("check_answer's reading → ges_baseline case table") from `docs/reviews/security-review-2026-12-10-git-exec-state-accept-rule-final2.md` (Commit: `35f2a398`). That security review predates this diff, so the boundary may be stale.

Iteration 4's S record closes the Status copy. `GES_ENTRY_AWK` reads the Status only from the header, which is `ANSWER_AWK`'s rule: the first unfenced `**Needs:**` line, last `**Status:** ` field, trailing blanks trimmed. The fact-check executed 21 to 33 entry shapes, and the S record matched `ANSWER_AWK` on all of them. I audited the remaining copies of the reader's grammar, and each now matches `check_answer` or is narrower (table below).

The convergence problem is not closed, though. It has moved to a piece with no counterpart in the reader lib: the choice of which copy counts as "filed". The module's safety argument needs one invariant: *never accept what `check_answer` would read as an objection*. The structure does not enforce that invariant anywhere:

- The case arm discards `check_answer`'s reading: `"keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;` (:219). So the lib's own added-lines diff is the only thing standing between an objection and a baseline.
- That diff subtracts the newest filing: `# So an entry re-filed, or moved in two commits, counts from its newest filing.` (:183). The comment does not say this, but the result is that an objection written before a re-filing becomes part of the "filed" text and is never seen.
- The design record argued for this choice on a premise that does not hold: "Newest filing, not oldest: ... the cost is that a pre-filled answer in a re-filing adds nothing, which declines" (research :191). Fact-check F1 shows that a later `seen` accepts.

Narrowing the case arm to `keep` and `unrecognized` would not close it either, because a prose objection reads `unrecognized`. I probed this as a variant of F1, starting from an empty repo (script `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/arch/probe-prose.txt`, output in `out-prose.txt` beside it):
1. File Q-001 OPEN.
2. Append `Q-001: no, revert the hook` and leave the entry OPEN.
3. Remove the entry from questions.md in one commit and add it to questions-archive.md in the next.
4. Mark it ANSWERED and append `Q-001: seen`.

```
-- moved in two commits, then seen:
unrecognized Q-001
baseline written: 2462ec08…
```

This is the same class as R2 and its predecessors. Each fix aligned one copy, and the next pass found another place where the lib accepts more than the reader would. As long as the lib defines "what the owner said" in parallel with `check_answer` instead of as a filter on top of it, every new concept it adds (here, "filing") is a fresh chance for that breadth error.

**Recommendation:** Give every ambiguous choice in the lib the variant that accepts less, and say so in the header as the module's invariant. Concretely:
- Take the **oldest** filing in `ges_filed`, or refuse when more than one commit files the ID. An ID collision then only adds lines, so it declines.
- Narrow the case arm to `keep` and `unrecognized`, with rows 18 and 19 passing only when their H is one of those. This is defence in depth for the S1 residual.
- Correct research :191, and add the probe above to `git-exec-state.bats` as a regression test.

#### 2. `ges_baseline` keys on `check_answer`'s prose with globs wider than the rows they name, so a row-20 skip passes as row 18/19

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:221-222`; `scripts/lib/dev-cycle-read.sh:1371-1372`
**Move:** 7 (coupling surface: content coupling on output wording)
**Confidence:** High (executed)
**Legibility-target:** the case table at `git-exec-state.sh:218-224` and the reader-lib comment at :1371-1372

This sits on `B4` from the same security review (Commit: `35f2a398`). That review predates this diff, so the boundary may be stale.

The reader lib's comment states the contract: `lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19).` That covers rewording, which fails closed. It does not cover the opposite case: the glob `"skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*` also matches any skip that embeds text of that shape. Row 20 embeds the recorded closing line verbatim, so a recorded line holding ` reads … but docs/human-author/answers-` turns row 20's refusal into a pass. I probed this (`/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/arch/probe-row20.txt`, output in `out-row20.txt` beside it):

```
skip Q-001: its entry in docs/working/questions.md records "Q-001: [1] (from docs/human-author/answers-x reads y but docs/human-author/answers-z:3)", but no line of that answers file … reads that option …
baseline written: e16f0aab…
```

The natural row-20 case, where the cited file is gone, still refuses. The trigger is contrived text, and under S1 (hostile authors out of scope) its likelihood is low. The structural point is that the two libs share a contract whose only interface is English sentences matched by `*`. Row 18 has no test, and any new skip row that quotes owner text could match too.

**Recommendation:** Have `check_answer` set a row number alongside its line, as it already sets `ANSWER_HEADING` (for example `ANSWER_ROW=17`), and have `ges_baseline` switch on that number instead of the wording. Until then, anchor the globs on text that only rows 17 to 19 can produce. Each row needs a test.

#### 3. The copied entry grammar is held in step only by comments: no test compares `GES_ENTRY_AWK` with `ANSWER_AWK`

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:124-145`; `scripts/lib/dev-cycle-read.sh:1163-1165`; `test/scripts/git-exec-state.bats`
**Move:** 3 (module boundary), 7
**Confidence:** High (read; grep of the test file)
**Legibility-target:** the reader-lib comment at :1163-1165

`dev-cycle-read.sh:1163-1165` says: `lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end, the "quoted" refusal and the header line's Status field (ges_baseline reads only that one): change them with these.` The copies agree today (table below), and the fact-check showed it by running 21 to 33 shapes. Those runs live in review scratch, not in the suite. `git-exec-state.bats` has no case that runs both programs over the same entries. GATE_CODE's copies are the precedent for a better pattern: `build-loop-orchestrator.bats:611-617` makes a change fail until the copy follows. The next edit to `ANSWER_AWK`'s heading or header rule can therefore drift from its copy silently. That drift is exactly the failure this unit has needed four iterations to chase down.

**Recommendation:** Add a differential test to `git-exec-state.bats`. It should feed one corpus of entry shapes (the fact-check's shapes are a ready start) to `FENCE_AWK$ANSWER_AWK` and `FENCE_AWK$GES_ENTRY_AWK`, then assert that refusal kind, entry presence, and `S ANSWERED` ⇔ not `open` all agree. That turns the comment's "change them with these" into a failing test.

#### 4. `GATE_CODE` now spans a host-tool directory, and each gate-sourced file adds hand-kept copies

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1064`; `skills/dev-cycle/SKILL.md:301, :321-327, :918`; `scripts/build-loop.sh:576-577`
**Move:** 1 (dependency direction), 8 (extension points)
**Confidence:** High (read)
**Legibility-target:** the `GATE_CODE` comment at `dev-cycle-read.sh:1056-1063`

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`. The gate now depends on a module whose main consumer is the container exit warning. Edits made for that consumer now raise `merge-gate-` entries and image-lag releases, and they need a `Host-tool-tested:` trailer.

Research option J chose this deliberately: S3, one copy of the scan, beat a vendored copy. The failure modes are documented (research :119-122), and the tests pin the literals (`build-loop-orchestrator.bats:611-617, :867`). The cost is in how it extends. One more sourced file means edits to:
- the regex;
- two SKILL.md literals;
- the build-loop header prose;
- the paste's spelled-out count ("all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)").

Today these are pinned, not derived.

**Recommendation:** None needed before merge. If a third host file is ever sourced, derive the SKILL.md count and lists from `GATE_CODE` in one generator, or move the scan's shared reader into `scripts/lib/` and have the exit hook source it from there.

### Breadth audit of the remaining copies (the question the convergence diagnosis asks)

| Copy in `git-exec-state.sh` | Reader-lib counterpart | Breadth vs. counterpart | Direction |
|---|---|---|---|
| Heading rule (:136) | `ANSWER_AWK` `heading()` | equal | — |
| Entry end (:136-137, unfenced `#`/`##`/other `###`) | `/^(#\|##\|###) /` after `fence(){next}` | equal | — |
| Second heading (:136 `heads`) | `count > 1` → `dup` | equal (both refuse) | — |
| `quoted` (:134) | `infence && /^### Q-[0-9]+ /` | wider (also a bare `### ID` in a fence) | refuses more: safe |
| Status, S record (:139-142) | first unfenced `**Needs:**` line, last Status, trimmed | equal (fact-check: 21 to 33 shapes) | — |
| CR handling (:133) | `sub(/\r$/, "")` | equal | — |
| `reads_ok` (:117-119) | `option()` | narrower (an exact allowlist against a leading token) | declines more: safe |
| `GES_FILE_AWK` + `ges_names` (:120-122, :162-167) | `ANSWERS_FILE_AWK` | wider (any case, no hyphen needed, fenced lines and continuations included) | declines more: safe |
| `ges_filed` newest filing (:180-193) | none | — | **accepts more** (finding 1) |
| Case arm `drop`/`done` (:219) | `check_answer`'s reading | discards it | **accepts more** (finding 1; reachable only through `ges_filed` or the S1 residual) |
| Row 17-19 globs (:221-222) | rows 17-19 wording | wider (also matches row 20 text) | **accepts more** (finding 2; contrived text) |

## What Looks Good

- **The S record** puts the Status decision on the exact line `ANSWER_AWK` reads. Leaving the last Status field out of the header's L record makes "mark answered" a zero-line diff without a second rewrite pass, so the separate `GES_ADDED_AWK` rewrite that R2 found is gone.
- **The allowlist over added lines** (`reads_ok`) replaces the old denylist of objection shapes. Wherever it differs from the reader's grammar it declines more, which is the right direction for this module.
- **`FENCE_AWK` is shared, not copied**, so fence semantics cannot drift between the libs.
- **Isolation and loading.** `ges_run` runs each mode in a subshell with its own `TMPDIR`. The scan's sourced names stay out of `dev-cycle.sh`'s shell, and a death reports "NOT checked" instead of passing. `GES_SCAN` resolves the path physically, so a link to `scripts/` cannot redirect the sourced code.
- **One write path.** `ges_baseline` is the only writer, behind a single CLI mode, with an atomic `mktemp` + `mv`. The reader lib gains no write responsibility.
- **Staging.** Option J keeps the scan in a single copy (S3) and places it in the boundary manifest. That respects decision-log row 71 better than a `COPY` of a host tool would.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The accept rule is not a narrowing of `check_answer`: `ges_filed` takes the newest filing, and the case arm ignores `drop`/`done`, so an objection written before a two-commit move (`[2]` or prose) is subtracted and a later `seen` writes the baseline. The S record does not close the convergence problem; it moved to the filing seam | Structural | `scripts/lib/git-exec-state.sh:180-193, :219`; research :191 | High (executed) |
| 2 | Row 17-19 globs on `check_answer`'s prose also match a row-20 skip that embeds the matching shape, which passes to the rule; there is no row-number interface | Coupling | `scripts/lib/git-exec-state.sh:221-222`; `dev-cycle-read.sh:1371-1372` | High (executed) |
| 3 | The copied entry grammar is held only by a comment; no differential test against `ANSWER_AWK` | Coupling | `scripts/lib/git-exec-state.sh:124-145`; `dev-cycle-read.sh:1163-1165` | High |
| 4 | `GATE_CODE` spans a host-tool directory; each sourced file adds pinned (not derived) copies, including a spelled-out count | Minor | `dev-cycle-read.sh:1064`; `SKILL.md:301, :321-327, :918` | High |

## Overall Assessment

The module structure is sound. A leaf lib depends one way on the reader lib, there is one writer, the sourced scan is isolated, and fence handling is shared. Iteration 4's S record does what it claims: every remaining copy of `ANSWER_AWK`'s grammar is now equal to it or narrower.

The convergence problem is not closed, however. The lib still reaches its accept decision in parallel with `check_answer` rather than as a filter on it. Its one new concept, the "entry as filed", was chosen in the direction that accepts more, on a stated premise ("which declines") that the fact-check and this review both disproved by execution. The fix is local and small: take the oldest filing or refuse on more than one filing, narrow the case arm, and add a regression test. The durable fix is to state "never accept what `check_answer` reads as objection, and resolve every ambiguity toward declining" as the module's invariant, backed by a differential test against `ANSWER_AWK` (finding 3) and a row-number interface instead of prose globs (finding 2). The single most important concern is finding 1. This review's boundary placement agrees with the security review's `B3` and `B4`.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a markdown report saved to /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule/docs/reviews/architecture-review-2026-12-14-git-exec-state-accept-rule-final3.md (first line `Commit: 486b3096`), structured per the architecture-review skill."
- Answered:
  - Module boundaries between the two libs: direction sound. The copied grammar was audited copy by copy (table): all equal or narrower except the three "accepts more" rows.
  - `check_answer` row-wording coupling: finding 2, executed.
  - `GATE_CODE` growth: finding 4.
  - Whether iteration 4's S-record design closes the convergence problem: it closes the Status copy, but not the problem. The same class recurs at `ges_filed` (finding 1, executed, extending fact-check F1 to a prose objection that narrowing the case arm alone would not catch).
- Out of scope: correctness beyond the structural shape of the accept rule; security severity of findings 1 and 2 (security-reviewer); performance; section 7c's snapshot and hashing (`GES_PERL`, `cc-exit-scan.sh` tag mode), apart from the dependency edge; the research doc's Review and Size lines (to be updated after this pass, per shared.md). The bats suite was not run.
- Escalate: finding 1 (Structural, red) blocks merge from this lens. Owner or orchestrator decision: oldest filing, or refuse when more than one filing commit exists. Both decline on the probes above; refusing is the narrower choice. This is the same question as fact-check F1's escalation. Finding 2's row-number interface touches `check_answer`, which is gate code in the reader lib, so it may belong in a follow-up rather than this unit.
