Commit: 1681d9e4

# Architecture Review — feat/git-exec-state-c2, dispatch 3 final confirming pass

**Scope:** the whole branch, `git diff e9e38cce...HEAD` (docs/reviews/ excluded), read whole from the saved diff. Code changed since the last architecture pass (0db1227d..1681d9e4): `scripts/lib/git-exec-state.sh` (+79/-26), its bats file and the research doc.
**Date:** 2026-12-09
**Based on:** `docs/reviews/code-fact-check-report-2026-12-09-git-exec-state-c2-d3-r{1,2,3}.md` (k=3, merged in the shared brief). Trust boundaries: `docs/reviews/security-review-2026-12-08-git-exec-state-c2-final3.md` (Commit: `0db1227d`). That review predates 1681d9e4, so its B4 boundary may be stale: B4's transition point now runs through `GES_ENTRY_AWK`, `GES_FILE_AWK` and `ges_objection` rather than `ges_seen_files`.

Scope check: in scope on all four trigger categories, as in earlier passes. Dispatch 3 adds two new parsers of owner-answer text and a new edge into `check_answer`'s output wording. Both fall under cross-cutting concerns (the answer-reading pipeline that `check_answer`, `build-loop.sh` and this lib share) and public contracts.

## Dependency Map

- `scripts/dev-cycle.sh` sources `scripts/lib/dev-cycle-read.sh`. It sources `scripts/lib/git-exec-state.sh` lazily, through `ges_ok`.
- `git-exec-state.sh` → `devcontainer-config/cc-exit-scan.sh` → `cc-gitdir.sh`, found by physical path. The lib calls only `git_exec_snapshot` (tag mode plus extra files), `scan_diff` and `scan_vis`. Nothing here changed in dispatch 3.
- `git-exec-state.sh` → `dev-cycle-read.sh`. Dispatch 3 widened this surface:
  - functions: `check_answer` (its result and now its skip-message wording), `answers_index` (now read only for `ANS_BAD`, `ANS_WHY` and its row layout), `isanswers`, `nul_list`, `main_file` (with `FILE_OUT`, `FILE_WHY`), `main_entry`, `rawfile`
  - values: `MAIN_SHA`, `FENCE_AWK`
  - awk text: `OPTION_AWK` and `ANSWER_AWK`, from which `GES_SEEN_OPT` and `GES_SEEN_AWK` are built by text, with a shape guard
  - `realday` is no longer used.
- **New in dispatch 3:** two awk programs that read the same owner grammar the reader lib parses, written fresh rather than taken by text.
  - `GES_ENTRY_AWK` restates `ANSWER_AWK`'s heading rule, its `- ` strip and its answer-label regex, but uses a different span rule.
  - `GES_FILE_AWK` restates `ANSWERS_FILE_AWK`'s `ID:` line and HINT rule, and adds a "mentioned" fallback.
- Other consumers of the same answer-label grammar: `build-loop.sh`'s `ANSWERS_AWK` and `QKEYS_AWK`/`QDIFF_AWK`. A test pins those copies by count (`build-loop-orchestrator.bats:1207-1209`). `GES_ENTRY_AWK` is not counted there.

**Direction.** Correct, with no cycle. Nothing depends back on `git-exec-state.sh`. `dev-cycle-read.sh` names the lib only in comments (`:1060`, `:1166`).

**One code path per job (S3).** The scan side is unchanged and still has one path. On the answer side, dispatch 3 traded one restatement for two:
- **Gone:** `ges_seen_files`' restated window. The Opened: window was dropped, so rubric C20's fail-open window drift no longer exists.
- **Added:** an entry-line parser and an answers-file-line parser.
- **The two new parsers have opposite drift properties.** `GES_FILE_AWK` fails closed on any shape it does not parse, because a line naming the ID reads "mentioned" and declines. `GES_ENTRY_AWK` silently drops a line it does not recognise. Its "can only decline" claim therefore depends on parsing at least as tightly as `ANSWER_AWK`, and today it does not (finding 1).

## Findings

#### 1. `GES_ENTRY_AWK` restates `ANSWER_AWK`'s answer-line parse with a different span rule and no fail-closed fallback; the difference already reads keep where the reader lib reads drop

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:110-123` (`GES_ENTRY_AWK` and its comment), `:181`, `:184-185` (`ges_baseline`'s use); `scripts/lib/dev-cycle-read.sh:1207-1219` (`ANSWER_AWK`'s label and span), `:1157-1161` (the "change all of them together" copy list); `test/scripts/build-loop-orchestrator.bats:1207-1209`
**Move:** 7 (coupling surface), 2 (responsibility); constraint S3
**Confidence:** High. I executed the divergence, and fact-check r1, r2 and r3 each rate the comment Incorrect by execution.
**Legibility-target:** for-author

**Evidence:**

`GES_ENTRY_AWK` (the program ends at `:123`, read whole):
```
# first colon read by option(), GES_SEEN_OPT's). A shape this parses worse than ANSWER_AWK reads unrecognized: it can only decline.
```
```
  else if (tolower(l) ~ /^\*\*answer(:|ed| \()/) print "A\t" NR "\t" option(index(l, ":") ? substr(l, index(l, ":") + 1) : "") }'
```
`ANSWER_AWK`'s span for the same label (the `!done` block runs to `:1219`, read):
```
  if ((c = index(rest, ":**")) > 0 && (c < (d = index(rest, ": ")) || !d)) {
    rest = substr(rest, c + 3)
```
`dev-cycle-read.sh`'s list of copies, which does not name this one:
```
# build-loop.sh's ANSWERS_AWK (--main-log's answers class), QKEYS_AWK and
# QDIFF_AWK (--cycle-diff: also this heading rule and entry end) copy these
# labels and the header line's Status field: change all of them together
```
The pinning test counts occurrences only in `dev-cycle-read.sh` and `build-loop.sh`:
```
    [ "$(grep -cF "$r" "$REPO_ROOT/scripts/lib/dev-cycle-read.sh")" -eq 1 ] && [ "$(grep -cF "$r" "$BL")" -eq 2 ]
```
Probe output. The entry holds `- **Answer:** seen` followed by `- **Answer:keep:** [2]`. `GES_ENTRY_AWK` prints `A 6 keep` and `A 7 keep`. On `- **Answer:keep:** [2]` as an entry's only answer line, `GES_SEEN_AWK` (which is `ANSWER_AWK`) reads `drop`.

**Why it is structural, not only a wrong comment.**
- **What the safety claim needs.** The dispatch-3 design says objections "can only decline". That holds only if every reader that can say keep parses no more loosely than the owner-facing grammar.
- **`GES_FILE_AWK` meets that by construction.** Any line naming the ID that it does not parse as an answer reads "mentioned" and declines.
- **`GES_ENTRY_AWK` does not.**
  - A line outside its two shapes is never printed, so it neither accepts nor declines.
  - A line inside its shapes is split at the first colon, where `ANSWER_AWK` splits at `:**`.
  - So its safety rests on parity with `ANSWER_AWK`, which it restates instead of reusing. That parity is already broken in the fail-open direction: an objection on a second answer line is read as keep, and the baseline is written.
- **Why it can drift further unnoticed.**
  - The copy lives outside the two files the label-regex test counts.
  - It is missing from the "change all of them together" list.
  - A future change to `ANSWER_AWK`'s span or labels would update `build-loop.sh` (which the test forces) and leave this copy behind.
- **Rubric history.** This is the same S3 failure that rubric C20 tracked for the answers-file window, moved to the entry reader. The previous pass's finding 1 already gave the remedy: take the parse by text, as `GES_SEEN_AWK` does.
- **Trust boundary.** It sits on B4 (owner text on main → `ges_baseline` writes `cw-git-exec-state`), from `docs/reviews/security-review-2026-12-08-git-exec-state-c2-final3.md` (Commit: `0db1227d`). That security review predates this diff, so the boundary may be stale.

**Recommendation:** Make the entry reader use `ANSWER_AWK`'s own span rule instead of a second one. One way: move the `!done` block's label match and span extraction in `ANSWER_AWK` into a function, say `answer_span(line)`, that returns the span or a sentinel. `ANSWER_AWK` calls it on its first answer line, and `GES_ENTRY_AWK` calls it on every line, taking it by text under the existing shape guard. The label-regex test's count stays one. A cheaper alternative is a fail-closed fallback that mirrors `GES_FILE_AWK`: any entry line whose label or `ID` prefix matches but whose span differs from `ANSWER_AWK`'s rule reads `unrecognized`. Either way, correct the `:112` comment and the research doc residual, and name this consumer in `dev-cycle-read.sh`'s copy list.
**Security implication:** none. The B4 crossing stays at `ges_baseline`. The change only tightens which owner lines read as keep.

#### 2. `ges_baseline` classifies `check_answer`'s result by matching its human-readable skip messages

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:171-178`, `:184-187`; `scripts/lib/dev-cycle-read.sh:1352-1356` (rows 17-19 of `check_answer`'s table), `:1455-1462` (the `echo` lines)
**Move:** 7 (control and content coupling), 3 (module boundary)
**Confidence:** High on the mechanism. Fact-check verified that the two patterns match exactly rows 17-19.
**Legibility-target:** for-author

**Evidence:**
```
    "skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
```
```
    elif [[ "$res" != "$fr" ]]; then echo "skip $a: $src reads $fr but $p:$l reads $res"; return; fi
```
```
    [[ -z "$l" ]] || { ges_decline "$1's answer at $l, not seen, [1] or keep"; return; }
  done
  [[ "$w" != open && -n "$w" ]] || { ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return; }
```

**Why it matters.**
- **What the lib really uses `check_answer` for.** It is now only a validity oracle: entry present, unique, fences sound, files listable. Its reading is discarded, because `ges_baseline` re-reads the entry and every answers file itself.
- **How it tells a validity skip from a reading skip.** Only by the wording of the skip message. That wording is an unversioned contract. The table at `dev-cycle-read.sh:1335-1360` documents it, but does not name this consumer. Contrast `OPTION_AWK`'s comment, which names `GES_SEEN_OPT`.
- **Drift is mostly safe.** A rewording refuses, and the lib's comment says so. A new row whose wording happens to match the patterns would pass through, but `ges_objection` re-reads `ANS_BAD`, so a fault still refuses.
- **A real side effect of the pass-through:**
  - Row 17 does not depend on the entry's state, so an OPEN entry can pass through.
  - The decline check on the entry's answer lines (`:184-185`) runs before the readiness check (`:187`).
  - Such an entry therefore prints `declined:`, not the not-ready `refuse baseline:` (fact-check r2, Mostly accurate).
  - Outcome precedence is set by statement order, not by one classification step. It fails closed either way.

**Recommendation:** Pick one, at low priority:
- Have `check_answer` expose the row it stopped at (for example, set `ANSWER_ROW=17`), so the lib switches on a number.
- At minimum, name `lib/git-exec-state.sh` as a consumer of rows 17-19's wording in `check_answer`'s table comment.

In either case, move the `w == open` refusal above the per-line decline so readiness is decided first.

#### 3. `ges_objection` relies on `answers_index` for faults and lists the tree a second time to read it, sharing an unstated invariant

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:147-158`; `scripts/lib/dev-cycle-read.sh:1306-1316` (`answers_index`' `ANS_BAD` rules)
**Move:** 7 (stamp coupling on `ANS_BAD`'s row layout), 2
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
  local ents=() e p n r; answers_index || { echo "$ANS_WHY"; return 2; }
  [[ ${#ANS_BAD[@]} -eq 0 ]] || { echo "an answers file cannot be read, and it may object: ${ANS_BAD[0]#*$'\t'}"; return 2; }
  nul_list ents git ls-tree -z --full-tree "$MAIN_SHA" -- docs/human-author/ || { echo "docs/human-author/ could not be listed on the default branch"; return 2; }
  for e in "${ents[@]}"; do
    p="${e#*$'\t'}"; isanswers "$p" "${e%% *}" || continue
```

**Why it matters.**
- **The invariant.** The loop silently skips an entry that is not mode 100644. It is safe only because `answers_index` has already put every such entry into `ANS_BAD`, and `ges_objection` refuses on a non-empty `ANS_BAD`. Neither function states this.
- **How it could break.** Suppose `answers_index` ever narrows what it reports as bad, for example by dating a non-regular entry differently or dropping one with no adding commit. The skip here would then become a silent pass.
- **Smaller couplings.** The lib also reads `ANS_BAD`'s internal `DATE<TAB>WHY` layout, and it lists the same tree twice. All of this is fail-closed today. This is a note for the next change to `answers_index`, not a defect.

**Recommendation:** Add a one-line comment at the `isanswers ... || continue` saying that the skipped entries are refused through `ANS_BAD` above. Or have `answers_index` also export the readable paths it saw (for example `ANS_PATHS`), so the loop walks those instead of a second listing.

#### 4. The lib header's dependency list omits `ANS_WHY`

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:8-10`, `:148`
**Move:** 1 (dependency map)
**Confidence:** High. Fact-check r1, r2 and r3 all rate this Mostly accurate. A probe count found `ANS_WHY` used once, at `:148`.
**Legibility-target:** for-author

**Evidence:**
```
# Residuals: the research doc's. Caller: dev-cycle.sh after git_harden; uses check_answer, OPTION_AWK, ANSWER_AWK,
# answers_index (ANS_BAD), isanswers, nul_list, main_file (FILE_OUT, FILE_WHY), main_entry, FENCE_AWK, rawfile and MAIN_SHA
```
```
  local ents=() e p n r; answers_index || { echo "$ANS_WHY"; return 2; }
```
The header is the lib's only declared surface on the reader lib, so rubric A13 is half closed. The list is otherwise complete and drops the now-unused `realday` correctly. An unset `ANS_WHY` would print an empty reason under `refuse baseline:`. That fails closed.

**Recommendation:** Change `answers_index (ANS_BAD)` to `answers_index (ANS_BAD, ANS_WHY)`. If finding 2 is acted on, also add "and check_answer's rows 17-19 wording".

#### 5. Carried and closed items

**Severity:** Informational
**Location:** rubric `docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md` rows A8, C5, C14, C20; previous architecture pass (`architecture-review-2026-12-08-git-exec-state-c2-final3.md`) findings 1-4
**Move:** 1, 7
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
# The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared.
```
```
  [[ "$rc" -ne 2 ]] || { ges_refuse "the owner's answers files could not be read: ${l//$'\n'/ }"; return; }
```

**Closed by 1681d9e4:**
- Previous finding 2, the "looser" comment: now reads "stricter but for path bytes". The fact-check verified it.
- Previous finding 3, a read fault printed `declined:`: `ges_objection`'s exit 2 now maps to `ges_refuse`.
- Previous finding 4, `realday` missing from the header list: moot, because `realday` is no longer used.
- Previous finding 1 and rubric C20, the restated window: the window is gone. The answers-file line parse is still restated in `GES_FILE_AWK`, but its "mentioned" fallback makes drift fail closed. C20's fail-open risk is closed for answers files and reappears for the entry only (finding 1).

**Still open, and the code does not contradict the rubric's notes:**
- A8 (Acknowledged): the decision-log row is due on landing.
- C5 (Deferred): the twin layout rule. There is still no back-pointer at `scan_std_worktrees`. `cc-exit-scan.sh` names the lib only in its tag-mode header (`:181`).
- C14 (Deferred): the scan file set is listed by hand in three places.

**Recommendation:** None for this pass beyond findings 1-4.

## What Looks Good

- **`GES_FILE_AWK` is the right shape for an objection reader.** It parses the grammar it knows, and treats any other line naming the ID as "mentioned", which declines. Its safety therefore does not depend on parity with `ANSWERS_FILE_AWK`, which is the property finding 1 asks the entry reader to adopt.
- **The window was removed rather than synchronised.** Dropping the Opened: window for objections deletes the restated `check_answer` logic (C20) instead of keeping a copy in step.
- **The outcome vocabulary now has one mapping.** `ges_objection` has a three-way exit contract (0 objection, 1 none, 2 fault). It maps onto `declined:` and `refuse baseline:` in one place, which closes the previous pass's control-coupling finding.
- **No regression outside the answer reader.** The scan, `GES_PERL`, the staging and `GATE_CODE` and its copies are unchanged since the last pass. Dependency direction and the single physical lookup path hold.
- **`GES_SEEN_OPT` still builds on `OPTION_AWK` by text, behind its shape guard.** `GES_FILE_AWK` and `GES_ENTRY_AWK` both take `option()` from it, so the option rule itself is not forked.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `GES_ENTRY_AWK` restates `ANSWER_AWK`'s answer-line parse with a different span rule and no fail-closed fallback. It reads keep where the reader lib reads drop. The label-regex test and the copy list do not cover it | Coupling | `git-exec-state.sh:110-123, 181-185` | High |
| 2 | `ges_baseline` partitions `check_answer` by message wording. An open entry through row 17 declines before the readiness check | Minor | `git-exec-state.sh:171-178, 184-187` | High |
| 3 | `ges_objection`'s skip of non-regular entries is safe only through `ANS_BAD`, an unstated invariant; the tree is listed twice | Informational | `git-exec-state.sh:147-158` | High |
| 4 | The header's dependency list omits `ANS_WHY` | Informational | `git-exec-state.sh:8-10` | High |
| 5 | Previous findings 2-4 closed; C20 closed for answers files; A8, C5, C14 carried | Informational | rubric | High |

Rubric mapping: nothing 🔴. Finding 1 is 🟡 Must Address. Findings 2-5 are 🟢 Consider.

## Overall Assessment

Dispatch 3 keeps the branch's structure sound outside the answer reader, and it improves the answer reader in two ways. It removes the restated window instead of synchronising it. It also gives the objection check a clean three-way outcome contract.

It also adds two parsers of the owner's answer grammar beside the reader lib's own. Only one of them, `GES_FILE_AWK`, fails closed on shapes it does not know. The other, `GES_ENTRY_AWK`, restates `ANSWER_AWK`'s label and span parse with a different span rule. It is outside the test and the comment list that keep the grammar's other copies in step, and it already reads an objection as keep in an unusual but honest shape (`**Answer:keep:** [2]` on a second line). That is the single most important structural concern. It can be fixed in place, either by sharing `ANSWER_AWK`'s span extraction by text, or by adding the same "unparsed means decline" fallback `GES_FILE_AWK` has. Neither needs a restructure.

The match on `check_answer`'s message wording is a weaker contract than the lib's other dependencies, but it drifts toward refusing. It is worth a row code or a back-reference when next touched.

## Goal-Alignment Note

The goal is the merge decision on a final confirming pass that was meant to close A12 to A14.

- **A13:** half closed. Finding 4, `ANS_WHY`, is a one-word fix.
- **A14:** closed. The fault and objection split holds, apart from finding 2's ordering edge, which fails closed.
- **A12:** closed for the three named shapes, which the tests pin, but not for the class. The commit and research doc say objections are read from "every answer-like line in the entry". The entry reader still has a fail-open gap, finding 1: a second bold-label line with a colon inside the label reads keep.

Fact-check r3 also escalated lines that neither reader treats as an answer: `**Answer**: [2]`, `Q-001 [2]` and `> Q-001: [2]` in the entry. Whether the accept rule should catch those is a scope question for the security reviewer and the orchestrator. Architecturally, both gaps have the same root as finding 1: the entry reader has no fail-closed fallback, unlike the file reader.

**Recommendation to the merge decision:**
- The shape in finding 1 is unusual and the outcome is bounded: a baseline written over an objection the owner wrote in a malformed label, and the next change still flags.
- Treat finding 1 as the one 🟡 item this pass raises. Fix it in place before merge, or record it as an acknowledged residual with a revisit trigger, "the next change to `ANSWER_AWK`'s labels or span".
- Correct the `:112` comment and the research doc residual, which state the opposite, either way.
