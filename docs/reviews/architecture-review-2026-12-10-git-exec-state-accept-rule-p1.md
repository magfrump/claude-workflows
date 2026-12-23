Commit: 3797b4fa

# Architecture Review — feat/git-exec-state-accept-rule, pass 1

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` in `/workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule`. The focus is commit 3797b4fa (the added-lines accept rule). Commit c0072034, the C2 copy from 82c52102, is read for context only. Enclosing units were read whole: `scripts/lib/git-exec-state.sh`, and in `scripts/lib/dev-cycle-read.sh` `FENCE_AWK`, `main_entry`, `main_file`, `ANSWER_AWK`, `ANSWERS_FILE_AWK`, `answers_index` and `check_answer`. Also read: `QDIFF_AWK`'s `flip`, `fileclosed` and `cleared`, plus `image_cleared` and `file_cleared` in `scripts/build-loop.sh`, and `EDIT_AWK` and `ALLOW_AWK` in `scripts/lib/board-answer.sh`.
**Date:** 2026-12-10
**Based on:** `docs/reviews/code-fact-check-report.md` (k=1, Commit 3797b4fa), as summarized in the shared brief. Trust boundaries come from `docs/reviews/security-review-2026-12-09-git-exec-state-c2-d4.md` (Commit: `0b5479ec`). That review predates this diff, so its boundaries may be stale: its B1 and B2 still name `GES_SEEN_AWK` and `ges_objection`, which this commit removes.

Scope check: in scope. 3797b4fa changes the new module's exported surface. It removes `ges_objection`, `GES_SEEN_OPT` and `GES_SEEN_AWK`. It adds `GES_OK_AWK`, `GES_ADDED_AWK`, `ges_entry`, `ges_at`, `ges_filed` and `ges_files`. It also changes how the module depends on the reader lib (no more `OPTION_AWK`/`ANSWER_AWK` text), and it reverts a refactor of the reader lib's exported awk text (`LABEL_AWK`).

## Dependency Map

- `scripts/dev-cycle.sh` sources `scripts/lib/dev-cycle-read.sh`. It loads `scripts/lib/git-exec-state.sh` lazily through `ges_ok`, for section 7c and `--git-exec-baseline`. Nothing depends back on `git-exec-state.sh`; the reader lib names it only in comments (the `GATE_CODE` note at `:1059-1060`).
- `git-exec-state.sh` depends on `devcontainer-config/cc-exit-scan.sh` and `cc-gitdir.sh`. It uses them only through `git_exec_snapshot`, `scan_diff` and `scan_vis`, unchanged since c0072034.
- `git-exec-state.sh` → `dev-cycle-read.sh` **after 3797b4fa**:
  - **Functions:**
    - `check_answer`, both its first word and the wording of rows 17-19;
    - `answers_index`, used only for `ANS_BAD` and `ANS_WHY`, since `ANS_ROWS` is not read;
    - `isanswers`, `nul_list`, `main_file` (with `FILE_OUT` and `FILE_WHY`), `main_entry` and `rawfile`.
  - **Values:** `MAIN_SHA` and `FENCE_AWK`. The lib also reads `FENCE_AWK`'s internal awk state (`odd`, `oddwhy`, `infence`, `fline`) in two END blocks. `ANSWERS_FILE_AWK` and `approval-reask-scan.sh`'s `ENTRY_AWK` already do the same, so this follows existing practice.
  - **Gone in 3797b4fa:** every dependency on `OPTION_AWK`, `ANSWER_AWK` and `LABEL_AWK` text. The guarded suffix-strip (`${ANSWER_AWK#"$OPTION_AWK"}`) is gone too. The module no longer consumes any part of the answer grammar.
- **Text the module restates rather than imports:**
  - `ANSWER_AWK`'s heading and entry-end rule, in `GES_ENTRY_AWK` (finding 1);
  - the Needs line's Status field, in `GES_ADDED_AWK` (finding 5);
  - the "Q-NNN:" line prefix, in `GES_OK_AWK`. This is deliberate: the rule is an exact-match allowlist, not `option()`'s leading-token reading.
- **History reads.** `ges_filed` adds one `git log -S` walk over both questions files. The existing history reads answer other questions:
  - `answers_index` gives an answers file's add and change dates, first-parent;
  - `check_brief` gives a brief's Status commit (`-G`, first-parent);
  - `QDIFF_AWK`'s `cleared()` and `fileclosed()` compare the merge base against the side in the merge gate, with no history walk.
  
  No existing function finds the commit that filed an entry. `check_answer` stands in for that time with the `Opened:` date.

**Direction:** correct, with no cycle. The volatile module (section 7c) depends on the stable reader lib, and the lib gains nothing but the `GATE_CODE` entry from c0072034.

## Findings

#### 1. `GES_ENTRY_AWK` restates `ANSWER_AWK`'s heading and entry-end rule, is missing from the reader lib's "change all of them together" list, and has already drifted (no `quoted` refusal)

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:120-131`; `scripts/lib/dev-cycle-read.sh:1158-1162` and `:1186-1199`; `scripts/lib/board-answer.sh:152-155`
**Move:** 7 (coupling surface), 3 (module boundary)
**Confidence:** High
**Legibility-target:** for-author

**Evidence.** The copy says where it came from:
```
# Entry ID's body (after FENCE_AWK; the heading rule copied from ANSWER_AWK): "L<TAB>NR<TAB>LINE" per line, fenced ones
...
!f && substr($0, 1, 4) == "### " { h = substr($0, 5); inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1); heads += inside; next }
!f && /^(#|##) / { inside = 0; next }
```
The reader lib's list of copies does not name it:
```
# build-loop.sh's ANSWERS_AWK (--main-log's answers class), QKEYS_AWK and
# QDIFF_AWK (--cycle-diff: also this heading rule and entry end) copy these
# labels and the header line's Status field: change all of them together
```
`ANSWER_AWK` has a refusal that the copy does not have:
```
infence && /^### Q-[0123456789]+ / { if (!qline) qline = NR; inside = 0 }
...
  else if (qline) print "quoted " qline
```

**Why it matters.** `ges_baseline` reads the same entry twice: once through `check_answer` (`ANSWER_AWK`) and once through `ges_entry` (`GES_ENTRY_AWK`). It then uses the second reading's extent for the added-line diff and the hash line. Today the two agree on the entry's bounds on main, because `check_answer` refuses the `quoted` shape first.

At historical commits (`ges_filed`, `ges_at`), only the copy runs. A question heading inside a fence there is passed over rather than refused. `questions.sh archive` splits entries at such a heading, so the entry as filed would not be the entry the rest of the toolchain saw.

The next change to the heading rule in `ANSWER_AWK` will be made against a list that omits this file. This is rubric C31 (`code-review-rubric-2026-12-09-feat-git-exec-state-c2.md:48`) in narrower form. The label-regex half is gone with this commit, but the heading-rule half and the missing list entry remain. `board-answer.sh`'s `EDIT_AWK` is a third copy that is also missing from the list.

This is constraint S3 ("one source of truth per rule or grammar, never restated"). The cheapest version that still honours it is to make every copy visible from the source.

The finding sits on B1 of the security review (Commit `0b5479ec`, which predates this diff, so the boundary may be stale): the entry text reaching the accept decision. The recommendation below does not move that boundary.

**Recommendation:**
- Add `lib/git-exec-state.sh`'s `GES_ENTRY_AWK` and `GES_ADDED_AWK` (Status field), and `board-answer.sh`'s `EDIT_AWK`, to the list at `dev-cycle-read.sh:1158-1162`.
- Add the `quoted` refusal to `GES_ENTRY_AWK`, or state in its comment why it is not needed.
- The structural fix would be a `HEADING_AWK` fragment prepended the way `FENCE_AWK` is. The cost is touching `ANSWER_AWK` again, which the `LABEL_AWK` revert deliberately avoided. That fits a follow-up better than this unit.

#### 2. `ges_baseline` branches on the prose of `check_answer`'s conflict rows

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:202-209`; `scripts/lib/dev-cycle-read.sh:1360-1362` (rows 17-19 of `check_answer`'s table)
**Move:** 7 (coupling surface: content coupling on output wording)
**Confidence:** High on the coupling. Medium on the cost, since this code is carried unchanged from c0072034 and was not raised as its own row in the predecessor's rubric.
**Legibility-target:** for-author

**Evidence.**
```
  out="$(check_answer "$1")"
  case "$out" in
    "keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;
    "open $1"|*" $1 from "*) ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return ;;
    "skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
```

**Why it matters.**
- `check_answer`'s contract is a first word plus human-readable text. The table at `dev-cycle-read.sh:1344-1365` names the tests that pin each row, but not this consumer.
- A rewording of rows 17-19 makes every conflict case fall to `*)` and refuse. That fails closed, so it is safe, but it is a silent behaviour change in another module.
- Row 19 is pinned here by `test/scripts/git-exec-state.bats:159`. Rows 17 and 18 have no `git-exec-state` test.
- The other `check_answer` consumers parse its output through `answer_word`, so the lib has one parser for the suffix (FP-208). This is a second parser, for the skip lines.

**Recommendation:**
- Name `ges_baseline` beside rows 17-19 in `check_answer`'s table, and add one `git-exec-state.bats` case for row 17 (two answers files disagreeing).
- A machine-readable row tag on skip lines would remove the coupling, but that is a reader-lib change, not part of this unit.

#### 3. `ges_filed` walks a different history than the reader lib's "default branch's history", and its candidate filter uses a different grammar than its reader

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:166-178`; compare `scripts/lib/dev-cycle-read.sh:513` and `:1294-1295`
**Move:** 1 (dependency direction / data source), 7
**Confidence:** Medium. The mechanism is read from the code, and the pickaxe gaps are fact-check item (c). The practical exposure is low under S1.
**Legibility-target:** for-orchestrator-synthesis

**Evidence.**
```
  mapfile -t cs < <(git log --no-textconv --no-ext-diff --format=%H -S"### $GES_ID" "$MAIN_SHA" -- docs/working/questions.md docs/working/questions-archive.md && echo ok)
```
The lib's other history reads are first-parent, with merges diffed against their first parent:
```
  c="$(git log -1 --format=%H --first-parent --diff-merges=first-parent -s --no-textconv --no-show-signature --no-follow -G'^Status: ' "$MAIN_SHA" -- "$a")"
```
```
    nul_list toks git log --first-parent --diff-merges=first-parent --root --no-renames --diff-filter="$flt" \
```

**Why it matters.**
- **A third meaning of "history".** The comment and research §8 say "the newest commit on the default branch". The walk actually covers all ancestors, side-branch commits included, and pickaxe skips merges. The lib's documented convention is first-parent, so an "on the default branch" read here does not mean what it means in `answers_index` or `check_brief`.
- **A prior assumption no longer holds.** The predecessor's architecture review justified option C in its security-implication note with "the filing commit is on main's first-parent history, which S1 treats as honest" (`architecture-review-2026-12-09-git-exec-state-c2-d4.md:81`). The code does not hold to that.
- **The filter and the reader disagree.** The candidate list is keyed on a substring count (`### Q-001` also matches `#### Q-001` and `### Q-0010`). The reader that confirms a candidate uses the heading rule. A superset is harmless. The miss is a filing commit whose substring count does not change. A missed filing either refuses or compares against an older filing, which almost always declines, so the module still fails closed.

**Recommendation:**
- Either pass `--first-parent --diff-merges=first-parent`, matching the lib, or reword the comment and research §8 to "any commit reachable from main" and say why.
- Note in the comment that `-S` only pre-filters candidates and `ges_at` decides.

#### 4. `ges_entry` re-implements `main_entry`/`main_file` for an arbitrary commit, with weaker path checks, and re-checks refusals `check_answer` already made

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:156-165`, `:187`, `:210-217`; compare `scripts/lib/dev-cycle-read.sh:393-410`, `:602-617`
**Move:** 3 (module boundary), 7
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence.**
```
ges_entry() { local m; GES_OUT=""
  m="$(git ls-tree --full-tree "$1" -- "$2")" || { GES_WHY="$2 could not be listed at ${1:0:12}"; return 1; }
  [[ -n "$m" ]] || return 0
  [[ "$m" == 100644\ blob\ * || "$m" == 100755\ blob\ * ]] || { GES_WHY="$2 is not a regular file at ${1:0:12}"; return 1; }
```
```
    main_file "$p" "$(printf 'BEGIN { id = "%s" }' "$1")$GES_OK_AWK$GES_FILE_AWK" || { echo "$FILE_WHY"; return 2; }
```
```
    [[ -z "$a" ]] || { ges_refuse "$1 has an entry in both questions files"; return; }
```

**Why it matters.**
- **The commit is hard-wired.** `main_entry` and `main_file` always read `MAIN_SHA`, and `main_file` takes no awk variables. So the module copies the read path for historical commits and builds the ID into awk program text instead of passing it with `-v`.
- **The copy drops checks.** It keeps the mode test but not `main_entry`'s directory-above checks (`notdir`, `-t`) or its check for a name listed twice. At a historical commit, a missing path reads as "no entry", which only shifts which commit counts as the filing.
- **Duplicate refusals.** The checks for an entry in both files and for a `dup` entry on `MAIN_SHA` repeat rows 8-9 of `check_answer`, which already ran. The module's copies can be reached only if the two readers drift (finding 1).
- **The cost.** Each copy is one more place a future hardening of `main_entry` must reach.

**Recommendation:**
- Accept for this unit (S8, size).
- File a follow-up: a commit parameter (and awk `-v` pass-through) on `main_entry`/`main_file`, so `ges_entry` becomes a call rather than a copy.
- Until then, add a one-line comment at `ges_entry` saying it is `main_file` at an arbitrary commit, and which checks it leaves out.

#### 5. The Status normalisation is a third restatement, with a different parse of the Needs line

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:138`; compare `scripts/lib/dev-cycle-read.sh:1197-1206` (`ANSWER_AWK`), `scripts/build-loop.sh` `QDIFF_AWK` `flip()`, `scripts/lib/board-answer.sh` `ALLOW_AWK`
**Move:** 7
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence.**
```
{ t = $0; sub(/^[^\t]*\t[^\t]*\t/, "", t); k = t; if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k) }
```
`ANSWER_AWK` reads Status from any field of the line split on " · ":
```
  header = 1; v = ""; opened = ""; n = split($0, fld, " · ")
  for (i = 1; i <= n; i++) {
    f = fld[i]; sub(/^[ \t]+/, "", f)
    if (substr(f, 1, 12) == "**Status:** ") v = substr(f, 13)
```

**Why it matters.**
- Three modules normalise "the Status flip" independently: the merge gate's `flip()`, the board's `ALLOW_AWK`, and now `GES_ADDED_AWK`. Each parses the field its own way.
- This module's version anchors at the end of the line. So a Needs line with Status in any position but last counts as a rewritten filed line, and the entry declines. That fails closed, but it disagrees with how `check_answer` reads the same line.
- This is not a reuse failure: none of the three can import the others today, because `QDIFF_AWK` lives in `build-loop.sh`. But it is another copy of the questions grammar that the list in finding 1 should name.

**Recommendation:** Name it in the copy list (finding 1). Optionally, match `ANSWER_AWK`'s field split so that both readers agree on which line is the Status flip.

## What Looks Good

- **Reverting `LABEL_AWK` was the right call.** The new rule reads no answer labels and runs no `option()`, so the shared fragment no longer had two consumers. Keeping it would have been a gate-code refactor of `ANSWER_AWK` with only the original consumer, plus four concatenating callers to re-verify, which dispatch 4's fact-check had to do. After the revert, `dev-cycle-read.sh` differs from main only in `GATE_CODE` (verified in the fact-check). The comment at `:1163-1166` no longer points at `GES_SEEN_OPT`, and nothing outside docs refers to `LABEL_AWK`, `GES_SEEN_*`, `ges_objection` or `label_text`.
- **The lib depends on less of the reader lib.** The fragile coupling the predecessor's architecture reviews flagged is gone: renaming `function option(` inside `OPTION_AWK` and suffix-stripping `ANSWER_AWK`. The module now consumes only stable function contracts and `FENCE_AWK`.
- **The allowlist replaces an open-ended set of cases.** `GES_ADDED_AWK` plus `GES_OK_AWK` is a closed grammar: three words, two optional prefixes. A new objection shape needs no new branch. This resolves the predecessor's Coupling finding 1 (OCP: one branch per shape) in the way that review's option C proposed.
- **No existing mechanism was duplicated.** No existing mechanism finds the commit that filed an entry:
  - `cleared()` and `fileclosed()` diff a merge base against a side branch inside the merge gate;
  - `answers_index` dates files, not entries;
  - `check_brief`'s `-G` walk finds a brief's Status commit.
  
  The research doc credits `cleared()` as prior art for the *idea* (compare against an as-committed copy and allow only listed additions). That is accurate, and borrowing the idea is not an S3 restatement. The new *notion* of filing time (the filing commit), alongside `check_answer`'s `Opened:`, is used for a different purpose. `ges_files` deliberately does not apply the `Opened:` window, and the comment says why.
- **Every failure path ends in refuse or decline.** Each read in the new functions does; none silently accepts. The single exit in `ges_run` treats a death as "NOT checked".

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Heading and entry-end rule restated in `GES_ENTRY_AWK`, missing from the copy list, already drifted (no `quoted`) | Coupling | `scripts/lib/git-exec-state.sh:120-131`; `dev-cycle-read.sh:1158-1162` | High |
| 2 | `ges_baseline` branches on the prose of `check_answer` rows 17-19; rows 17 and 18 not pinned here | Coupling | `scripts/lib/git-exec-state.sh:202-209` | High |
| 3 | `ges_filed` walks all-ancestor, merge-skipping history, unlike the lib's first-parent convention; substring filter vs heading-rule reader | Minor | `scripts/lib/git-exec-state.sh:166-178` | Medium |
| 4 | `ges_entry` copies `main_entry`/`main_file` for an arbitrary commit with weaker path checks; re-checks rows 8-9 | Minor | `scripts/lib/git-exec-state.sh:156-165, :187, :210-217` | Medium |
| 5 | Status normalisation restated a third time, end-anchored instead of field-split | Minor | `scripts/lib/git-exec-state.sh:138` | Medium |

## Overall Assessment

3797b4fa leaves the unit better structured than 82c52102 was. The module stops consuming the answer grammar's internals, the reader lib returns to main's `ANSWER_AWK`, and acceptance becomes a closed allowlist instead of an open set of cases.

None of the findings is Structural. All are fixable in place, and every one fails closed today.

The most important concern is S3 legibility, not mechanism (finding 1). The module still restates the questions grammar (heading, entry end, Status field) in two awk programs. The reader lib's "change all of them together" list does not name them, and one copy has already lost a refusal. That is the path by which a later change to `ANSWER_AWK` silently splits the two readers' view of the entry.

A list entry plus the `quoted` refusal is a small fix. Extracting a shared heading fragment, and giving `main_file` a commit parameter (finding 4), is the real cure, but it belongs in a follow-up that touches the reader lib on purpose.

No disagreement with the security review's boundary placement. Its B1 and B2 should be re-labelled for the new readers on the next security pass.

## Goal-Alignment Note

**Success criterion (verbatim):** "A markdown report saved to docs/reviews/architecture-review-2026-12-10-git-exec-state-accept-rule-p1.md in that worktree (first line "Commit: 3797b4fa"), structured per the architecture-review skill (Structural / Coupling / Minor severities), every finding with Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note."

**Answered (the brief's focus):**
- **Coupling to `dev-cycle-read.sh`.** Mapped above. The lib now uses only function contracts and `FENCE_AWK`. Two couplings remain: on `check_answer`'s prose (finding 2) and on a restated heading rule (finding 1).
- **Reuse vs restatement (S3).** The heading/entry-end rule and the Status field are restated, unlisted (findings 1 and 5). The read path at an arbitrary commit is copied (finding 4). The ok-word grammar is a deliberate new rule, not a restatement.
- **The `LABEL_AWK` revert.** Endorsed (What Looks Good).
- **Whether `ges_filed` duplicates an existing history read.** It does not. `cleared()` and `check_answer`'s history reads answer different questions. Its history *model* differs from the lib's first-parent convention (finding 3).

**Not assessed:** correctness of the accept rule's edge cases beyond their structural shape (fact-check items a-j cover those), security and performance (other critics), and `cc-exit-scan.sh` and `install.sh` (unchanged since c0072034 and reviewed in the predecessor's passes).

**Merge readiness from this lens:** no Structural blocker. The two Coupling findings are small comment and test additions (the copy-list entry, the `quoted` refusal or a note on its absence, and a row-17 test).
