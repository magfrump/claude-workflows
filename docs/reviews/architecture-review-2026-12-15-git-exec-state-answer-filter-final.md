# Architecture Review — feat/git-exec-state-answer-filter (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at HEAD `dffa3867` (14 files, +1144/-65), enclosing files read; plus this branch's claims in `docs/reviews/` as listed in the shared context
**Date:** 2026-12-15
**Based on:** the Stage 1 fact-check summary of this pass (replicates `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`); security cross-reference `docs/reviews/security-review-2026-12-15-git-exec-state-answer-filter-p2.md` (Commit: `2b75de53` — security review predates this diff's HEAD; boundary may be stale)

Scope check: in scope. Module structure (new module `scripts/lib/git-exec-state.sh`), public API (a new mode `dev-cycle.sh --git-exec-baseline`, a new tag mode and extra-file arguments on `git_exec_snapshot`), data model (a persisted baseline file `<common git dir>/cw-git-exec-state` whose lines are the scan's records), cross-cutting (GATE_CODE, image staging).

## Dependency Map

- `scripts/dev-cycle.sh` (digest, entry point) → sources `scripts/lib/dev-cycle-read.sh` (reader lib, unchanged dependency) and, checked before use (`ges_ok`, same pattern as `lib/migrations.sh`), `scripts/lib/git-exec-state.sh`.
- `scripts/lib/git-exec-state.sh` → (a) `check_answer`, `answer_word`, `ANSWER_HEADING`, `rawfile`, `git` hardening from the reader lib, already in the caller's shell; (b) `devcontainer-config/cc-exit-scan.sh` and `cc-gitdir.sh`, by physical path, sourced only inside `ges_run`'s subshell (`git_exec_snapshot`, `scan_diff`, `scan_vis`); (c) `perl` with `Digest::SHA`.
- `devcontainer-config/cc-exit-scan.sh` (the launcher's session-exit scan, a host/security tool) gains a tag mode whose only caller is the digest lib; it does not reference the lib (grep: `ges_`/`GES_` occur nowhere in the scan, `cc-gitdir.sh`, the reader lib's code or `build-loop.sh`; the reader lib names `ges_baseline` only in its contract comment).
- `devcontainer-config/install.sh` stages the two scan files into `claude-home/devcontainer-config/`, so the image path `/opt/claude-workflows/devcontainer-config/` mirrors the repo layout the lib resolves.
- `GATE_CODE` (reader lib) now covers the two scan files; its copies in `skills/dev-cycle/SKILL.md` (step 0.1 PATHS, release paste count, merge-slug rule) and `build-loop.sh`'s header move with it; `test/scripts/build-loop-orchestrator.bats` and the tie test in `test/scripts/git-exec-state.bats` hold them.
- `skills/dev-cycle/SKILL.md` step 0.4 (lines 445-448) consumes the lib's printed lines (`Entry heading:`, `Git exec state hash:`, `declined:`, `changed again:`, `refuse baseline:`, `baseline written:`) and routes on them.

Direction: the digest (volatile, one consumer) depends on the reader lib and on the launcher's scan (both more stable, both gate code). No cycle. The new edge is cross-subsystem (dev-cycle → devcontainer launcher), and it is held both ways: GATE_CODE makes the scan gate code, and the tie test makes the load list, the staging list and GATE_CODE move together.

## Findings

#### 1. The scan's record text is now a persisted data model, but only the consumer says so

**Severity:** Minor
**Location:** `devcontainer-config/cc-exit-scan.sh:174-181`; `scripts/lib/git-exec-state.sh:37`, `:101`
**Move:** 7 (coupling surface), 3 (module boundary)
**Confidence:** Medium
**Legibility-target:** for-author
**Verified by:** reading (`ges_split` :72-78 and the `cmp` at :101 compare the scan's record lines byte-for-byte against the stored baseline; the perl filter's `die` at :37 rejects any record type it does not know). No mutation run.

**Evidence:**
```
# Records are tab-separated:
#   F <kind> <path %q> <attrs>     a file, dir or link host git reads
```
```
  die "an unknown record\n" unless ($f[0] eq "F" && @f == 5) || ($f[0] eq "C" && @f == 5 && $f[3] =~ /\A[0-9]+\z/) || ($f[0] eq "W" && @f == 4);
```
```
  if cmp -s -- "$D/bm" "$D/cm"; then echo "unchanged: every record outside the data-only keys matches the baseline."
```

The baseline file stores the scan's records (after hashing values) and compares them line by line, so the scan's record vocabulary (kinds, attrs wording such as `missing`, `file 755 <hash>`, field counts) has become a persisted contract across every repository that has a baseline. A change made for the launcher's own exit warning (a reworded attrs string, a new F kind, a new field) will, after the next image release, read as "changed" in every repo's section 7c and cost one `you: judgment` entry per repo, or, for a new record type or field count, turn 7c into NOT checked everywhere. Both fail loud, which is the right direction; the problem is that nothing on the scan's side says so. The tag-mode comment (`:179-192`) names the lib as its one user but not that its records are stored, and `GES_HDR`'s `v1` versions the lib's file, not the scan's record format, so a format change cannot be told apart from a real git-exec change. GATE_CODE puts any scan change in front of the owner, but the gate entry gives the owner no reason to know it re-asks every repo.

**Recommendation:** Add one line to the record list's comment in `cc-exit-scan.sh` stating that tag-mode records are stored in 7c's baseline, so a change to record text re-asks every repository. Optionally carry a record-format tag in the baseline header so the digest can print "the scan's record format changed" instead of a git-exec change.

#### 2. The skill routes on the mode's printed words, and no test ties the two

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:446-448`; `scripts/lib/git-exec-state.sh:124-125`, `:153`, `:83`
**Move:** 7 (coupling surface)
**Confidence:** High
**Legibility-target:** for-author
**Verified by:** execution: `grep -rln 'git-exec-baseline\|declined:\|changed again' test/` lists only `test/scripts/git-exec-state.bats` (and an unrelated `cc-verify.bats` "declined: nothing was built"); `grep -n SKILL.md test/scripts/git-exec-state.bats` finds nothing, while 31 lines in `test/scripts/*.bats` pin `skills/dev-cycle/SKILL.md` text elsewhere.

**Evidence:**
```
ges_refuse() { echo "refuse baseline: $1"; }
ges_decline() { echo "declined: $1, so the state is not accepted"; }
```
```
  [[ "${h:0:16}" == "$w" ]] || { echo "changed again: the state now hashes to $h, not the $w in $1's heading; file a new entry"; return; }
```
From the skill (line 447): "A `declined:` line carries `--check-answer`'s word after "reads" (the mode's usage line)."

The skill's step 0.4 routes the cycle on six printed shapes: `Entry heading:`, `Git exec state hash:`, `declined:` with the word after "reads", `changed again:`, `refuse baseline:` (and whether it names an answers file line), plus the section's `changed`/`no baseline` lines. The lib's side is held by the bats corpus (the `declined:` text and the word after "reads" are asserted in every decline case). The skill's side is held by nothing. The repository's own convention for this kind of copy (step 0.1's PATHS line against GATE_CODE, the release paste's check count) is a test that fails when either side moves. Here a rewording in the lib, which the review loop has already done twice (commits b1c37eac and 84d52584), leaves a skill that routes on a word no longer printed, and the cycle drops to the "any other" arms silently.

**Recommendation:** Add one test in `test/scripts/git-exec-state.bats` that takes the outcome prefixes from the lib's echo lines (or a list kept in the lib) and requires each in the skill's 7c paragraph, as `build-loop-orchestrator.bats` does for GATE_CODE's copy.

#### 3. The module states a message/skill split that its own messages cross

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:122-123`, `:137`, `:145`, `:153`
**Move:** 2 (responsibility boundaries)
**Confidence:** High
**Legibility-target:** for-author
**Verified by:** reading. The fact-check replicates (r1, r2, r3) independently found the `:153` contradiction. My point is where the responsibility should live.

**Evidence:**
```
# read, and "seen" or prose is unrecognized, which declines. The messages below state what was read, never what the
# cycle does next: that is the skill's 7c lines.
```
```
      ges_decline "$1's answer on the default branch reads ${out% "$1"} to --check-answer, not keep ([1] or keep alone accepts; seen or prose picks no option)"; return ;;
```
```
  [[ "${h:0:16}" == "$w" ]] || { echo "changed again: the state now hashes to $h, not the $w in $1's heading; file a new entry"; return; }
```

The design gives two owners two decisions: `check_answer`'s option rule decides what accepts (section 9: "without restating the reader's option rule"), and the skill decides what the cycle does next. The messages cross both lines. `; file a new entry` is the skill's instruction duplicated in the lib (it agrees today, and is a second place to update when the skill's routing changes). `[1] or keep alone accepts` is a prose restatement of the reader's option rule that is already inexact both ways: the fact-check found a bare `1`, `Keep.` and `**Answer:** [1]` accept, and text after `[1]` still accepts. Neither causes a wrong outcome today because nothing routes on these phrases. The cost is drift: the next change to `OPTION_AWK` or to the skill's 7c routing has a third, untested copy to keep in step.

**Recommendation:** Either drop `; file a new entry` and replace the parenthetical with a pointer such as "(accept is `--check-answer` reading keep)", or change the contract comment at `:122-123` to say the messages may name the next step. Do one, so the stated boundary and the code agree.

#### 4. The shared scan's untagged path changed to serve tag mode

**Severity:** Minor
**Location:** `devcontainer-config/cc-exit-scan.sh:1049-1055`, `:191-192`
**Move:** 3 (module boundary), 2
**Confidence:** Medium
**Legibility-target:** for-author
**Verified by:** reading the reorder. The behavioural difference is the fact-check's finding (r1, r3 executed: an oversized embedded `.git` is reported "too large to read" instead of "too large to hash"; exit 1 either way). I did not re-run it.

**Evidence:**
```
      g="$(_snap_dotgit_target "$f")" || { rc=1; break; }
```
```
      _snap_dotgit "$f" || { rc=1; break; }
```
```
# only worktree contexts reach is walked once per context. Off, the records and
# the walk are as before.
```

The tag mode's boundary promise to the launcher (its other, primary consumer) is "Off, the records and the walk are as before". To tag a worktree context before walking it, the embedded-repo loop now calls `_snap_dotgit_target` before `_snap_dotgit` in both modes, which changes the launcher's fault message for one input. The effect is small and fails closed, but it is the one place where a change for the digest leaked into the launcher's own behaviour, and the comment that promises otherwise is where a later launcher maintainer would look. The fact-check escalated this "to whoever reviews the launcher's scan".

**Recommendation:** Keep the old order when `_snap_tagon` is empty (compute the target first only in tag mode), or amend the comment to name the one changed fault message.

#### 5. Two definitions of a standard linked worktree, cross-referenced from one side only

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:25-28`, `:39-45`
**Move:** 7
**Confidence:** High
**Legibility-target:** for-author
**Verified by:** reading. `scan_std_worktrees` (`cc-exit-scan.sh:1208`) carries no mention of the lib's rule.

**Evidence:**
```
# The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared.
```

The lib's perl drop rule and the scan's `scan_std_worktrees` both decide "this is git's own linked-worktree layout, whose records do not count". The lib says they are deliberately separate; the scan does not know the lib's copy exists. The lib's rule fails safe (any unexpected record under the private dir sets `$odd` and keeps everything), so drift over-reports and does not hide. Recorded so the duplication is a known decision, not an accident.

**Recommendation:** One comment line beside `scan_std_worktrees` naming `GES_PERL`'s rule as a second, looser reading of the same layout.

#### 6. Section 9's "two touch points" leaves out `answer_word`

**Severity:** Informational
**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`
**Move:** 7
**Confidence:** High
**Legibility-target:** for-author
**Verified by:** reading `ges_baseline` whole (`git-exec-state.sh:130-157`) and `answer_word` (`dev-cycle-read.sh:1414-1416`), and tracing a hypothetical new printed shape through the `*)` arm.

**Evidence:**
```
A later roadmap item has `check_answer` read a range line (`Q-A..B: [N]`) in an answers file. The rule touches `check_answer` at two points only: the printed line, compared whole with `keep ID`, and `ANSWER_HEADING`.
```

`ges_baseline` also calls `answer_word` (`:141`) to classify a ` from PATH:LINE` suffix, so a range-line reader that changes that suffix's form or answer_word's case list touches the rule a third time. I traced the record's conclusion and it holds: any new shape `answer_word` leaves unchanged hits "a line in no known shape" and refuses, and any shape it strips refuses as an open entry. The statement a later reader would use to find the coupling points is incomplete, though. The reader lib's contract comment (`dev-cycle-read.sh:1368-1371`) does name the dependency on both sides and ties it to t20, which is the stronger record.

**Recommendation:** Name `answer_word` as the third touch point in section 9's range-reader paragraph.

#### 7. d6.sh's list of self-checked libs is not updated

**Severity:** Informational
**Location:** `scripts/d6.sh:49`
**Move:** 3
**Confidence:** Medium
**Legibility-target:** for-author
**Verified by:** reading d6.sh's file check (`:46-54`) against `dev-cycle.sh`'s `ges_ok` and the lib's `ges_load`.

**Evidence:**
```
# lib/migrations.sh is left out: both scripts check it themselves before use.
```

`lib/git-exec-state.sh` and the staged `devcontainer-config/cc-exit-scan.sh`/`cc-gitdir.sh` are in the same class as `migrations.sh`: files the image copy runs that d6 does not pre-check, because their caller checks them and degrades to a NOT checked or refuse line. The behaviour is consistent. The one place that enumerates the class leaves them out, so a reader auditing what d6 guarantees about the image will miss them.

**Recommendation:** Extend the comment to name `lib/git-exec-state.sh` and the two staged scan files.

## Security cross-reference

Module-boundary findings 2 and 3 sit on B1 and B2 from `docs/reviews/security-review-2026-12-15-git-exec-state-answer-filter-p2.md` (Commit: `2b75de53` — security review predates this diff's HEAD; boundary may be stale). B1 is the owner's answer, through the cycle's reading and `check_answer`, to the baseline write; B2 is `check_answer`'s printed line for an open entry, through the `*)` arm, to refusal text and cycle action. Neither recommendation moves a crossing: a test pinning the skill's routing words and a message wording change leave the write's single gate (`"keep $1")` then the heading pin) where it is. Finding 1's boundary, the scan as producer of persisted records, matches B3 (checkout state → `ges_section` → 7c verdict); the recommendation adds documentation and an optional header tag, with no relocation. No security implication to flag.

## What Looks Good

- **Filter, not a second reader.** `ges_baseline` writes only past an exact `"keep $1")` match on `check_answer`'s printed line and an `ANSWER_HEADING` pin, the same pattern as `build-loop.sh`'s `approval()`. One grammar owner (the reader lib), one consumer pattern reused, about 125 lines of entry-parsing removed. The coupling is stated on both sides (`git-exec-state.sh:113-123` and `dev-cycle-read.sh:1368-1371`, "change them together") and held by the t20 differential test, which the fact-check runs mutated in the widening direction without a survivor.
- **Dependency direction and isolation.** The digest depends on the scan and the reader lib, never the reverse. The scan is sourced only inside `ges_run`'s subshell, so its `_snap_*`/`scan_*` names and dynamic-scope locals never enter `dev-cycle.sh`'s shell. The lib is loaded behind a regular-file and parse check, and the scan by physical path with a symlink refusal.
- **Three lists tied by one test.** `ges_load`'s loop, `install.sh`'s staging and `GATE_CODE` are checked together, with the sourced-file list derived from the scan's own `source` lines. I ran `bats -f 'staged by install.sh' test/scripts/git-exec-state.bats`: 1/1 ok. GATE_CODE's skill copies and the release paste's count are pinned in `build-loop-orchestrator.bats`.
- **Additive mode on the shared tool.** Tag mode is opt-in by a positional word, names its one caller, and routes every record through `_snap_add`. Untagged records are byte-identical (fact-check, executed), apart from finding 4's fault message.
- **Fail-closed shape throughout.** Every read fault becomes one `NOT checked` / `refuse baseline:` line with exit 0. The single write is an atomic `mktemp` + `mv` in the common git dir.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The scan's record text is now a persisted data model, but only the consumer says so | Minor | `devcontainer-config/cc-exit-scan.sh:174-181` | Medium |
| 2 | The skill routes on the mode's printed words, and no test ties the two | Minor | `skills/dev-cycle/SKILL.md:446-448` | High |
| 3 | The module states a message/skill split that its own messages cross | Minor | `scripts/lib/git-exec-state.sh:122-123,153` | High |
| 4 | The shared scan's untagged path changed to serve tag mode | Minor | `devcontainer-config/cc-exit-scan.sh:1049-1055` | Medium |
| 5 | Two definitions of a standard linked worktree, cross-referenced from one side only | Informational | `scripts/lib/git-exec-state.sh:25-28` | High |
| 6 | Section 9's "two touch points" leaves out `answer_word` | Informational | `docs/working/research-2026-12-07-git-exec-state-c2.md:309` | High |
| 7 | d6.sh's list of self-checked libs is not updated | Informational | `scripts/d6.sh:49` | Medium |

## Overall Assessment

The change keeps the system's structure sound and improves it compared with the branch it replaces. The accept decision has one owner (`check_answer`) and a consumer that only filters its output, stated on both sides and held by a differential test. The new cross-subsystem edge to the launcher's scan points the right way and is held by GATE_CODE and a three-list tie test. There is no Structural or Coupling-tier finding. Every issue can be fixed in place with a comment, a test or a message wording. The most important structural concern is finding 1. The scan's record vocabulary is now persisted in every repository's baseline, but the launcher's side of that boundary does not say so. A launcher-motivated wording change would turn into one owner judgment entry per repository at the next release, and the owner's attention is this system's binding budget. Finding 2 is the cheapest to close and stops the skill's routing from silently drifting from the mode's words.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/architecture-review-2026-12-15-git-exec-state-answer-filter-final.md, structured per the architecture-review skill.
- Answered: yes
- Out of scope: correctness of the accept property, security of the write path, and scan cost (fact-check, security and performance critics). Rubric and override-log wording (Informational at most; the fact-check's stale-note findings cover them). Fact-check caveats on `GES_PERL` subsection hashing and the `set -e` difference: security and correctness rather than structure, so no finding here.
- Escalate: finding 4 joins the fact-check's escalation "to whoever reviews the launcher's scan"; finding 3 overlaps the fact-check's three-run Incorrect verdict on `git-exec-state.sh:122-123` (same lines, structural framing).
- Questions I would have asked: none
- Decisions I made: rated finding 1 Minor rather than Coupling because GATE_CODE already routes any scan change through an owner review and both failure modes are loud; treated the design record's accepted residuals (text after an accept word, the prose retraction) as decided, not as findings.
