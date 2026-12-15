Commit: 486b3096

# API Consistency Review — feat/git-exec-state-accept-rule (final confirming pass, iteration 4)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (13 files). Focus: the `--git-exec-baseline` CLI mode and its output lines; the skill's section 7c contract with `--check-answer`, `--file-answered` and step 7; `scripts/lib/git-exec-state.sh`'s interfaces with `scripts/lib/dev-cycle-read.sh`.
**Date:** 2026-12-14
**Based on:** the Stage-1 merged fact-check summary (k=3; replicate reports `docs/reviews/code-fact-check-report-2026-12-14-git-exec-state-accept-rule-final3-r{1,2,3}.md`), F1 and F2 in particular. Behaviour the fact-check verified is not re-verified here.

## Baseline Conventions

- **CLI modes of `scripts/dev-cycle.sh`** (`--check-path`, `--check-write`, `--check-brief`, `--check-branch`, `--check-fix`, `--check-answer`): read-only, one line per argument, an answer of `ok ...` / `<option> Q-NNN` or `skip ARG: reason`, exit 0 for every answered argument ("a skip is an answer, not an error"), exit 1 for bad usage. Modes that read the default branch need it found by name (`main_by_name`).
- **Write modes elsewhere** (`scripts/build-loop.sh --land-cycle`, `--merge`, `--start`, `--free-worktrees`; `scripts/lib/migrations.sh`): a refusal is a line `refuse <object>: why` (`refuse HEAD:` at build-loop.sh:3137-3164, `refuse registry:` at migrations.sh:122-135); write modes are named verb-first.
- **Question IDs at a CLI boundary** are validated as `^Q-[0123456789]+$` (`check_answer`, dev-cycle-read.sh:1422; `--file-answered`, build-loop.sh:915), the explicit digit list being the repo's locale-safe form.
- **Answer grammar**: one option rule (`OPTION_AWK`) shared by `ANSWER_AWK` (entries) and `ANSWERS_FILE_AWK` (answers files); `--check-answer` maps `[1]`/`1`/`keep` to keep, 2 to drop, 3 to done, else `unrecognized`. Step 7 closes a file answer only for keep/drop/done, writing `Q-NNN: [N] (from PATH:LINE)`, which step 9's `--file-answered` rebuilds from main.
- **Lib prefixes**: helper libs prefix their names (`mig_`, `conv_`, `MIG_ID` in migrations.sh; `ANS_*`, `FILE_OUT` in dev-cycle-read.sh).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--git-exec-baseline Q-NNN` | CLI flag | `--check-answer Q-NNN...`, `--land-cycle`, `--merge BRIEF` | `scripts/dev-cycle.sh:12-14`, `scripts/build-loop.sh:12-13,889` | Minor — the only writing mode of dev-cycle.sh, named noun-first where build-loop's write modes are verb-first; takes one ID where the `--check-*` siblings take many (documented). See Finding 5 |
| `baseline written: HASH`, `changed again: ...`, `declined: ...` | output line | `ok ...`, `skip ARG: ...`, `landed B HEAD TREE NEW` | `scripts/dev-cycle.sh:23-90`, `skills/dev-cycle/SKILL.md:1364` | New category — first accept/decline outcome; documented in the header and the skill |
| `refuse baseline: WHY` | output line | `refuse HEAD: ...`, `refuse registry: ...` | `scripts/build-loop.sh:3137-3164`, `scripts/lib/migrations.sh:122-135` | Consistent — `refuse <object>:` shape |
| `ges_*` functions, `GES_*` variables/awk programs | lib functions | `mig_*`, `conv_*`, `ANS_*`, `ANSWER_AWK`, `OPTION_AWK` | `scripts/lib/migrations.sh`, `scripts/lib/dev-cycle-read.sh:1171-1265` | Consistent — prefixed lib names, `*_AWK` program strings |
| `## 7c. Git exec state` | digest section | `## 7b. ...`, `## 8. Skipped inputs` | `scripts/dev-cycle.sh` (digest headings) | Consistent |
| `Git exec state hash:` | record/entry line | `Main at:` (cycle record line) | `skills/dev-cycle/SKILL.md:448` | Consistent — a labelled line the skill copies into the record |

## Findings

#### 1. `--git-exec-baseline` writes the baseline for an entry that the sibling `--check-answer` reads as `drop` (fact-check F1)

**Severity:** Inconsistent
**Location:** `scripts/lib/git-exec-state.sh:218-219`; contract at `scripts/dev-cycle.sh:91-92`; claim at `docs/working/research-2026-12-07-git-exec-state-c2.md:191`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High (executed end to end by fact-check r1; probe output in `fc1/probe2.txt`)
**Legibility-target:** the owner and the dev-cycle agent reading two modes of the same script

Evidence (lib, the full `case` at 218-224 read; the arm passes drop and done on to the rule):
```
  case "$out" in
    "keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;
```
Header contract (dev-cycle.sh:91): `write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the`
Probe output (r1, after an objection `Q-001: [2]` was folded into the "filed" copy by a remove-then-re-add in two commits, then `Q-001: seen` appended):
```
-- seen added after:
drop Q-001
baseline written: dbf0ac74fec443acb1ada4d1350ca53ff16835aa9fc6f8cdc20e35fd0bd66da9
```
The same entry at the same main commit reads `drop` through `--check-answer` and writes the baseline through `--git-exec-baseline`. The header promises a write only "once Q-NNN is ANSWERED seen, [1] or keep", and every other consumer of the entry (step 7, the merge gate) treats `drop` as the owner's objection. The mechanism is that GES_ADDED_AWK subtracts the filed copy (lib:153-154), so an objection inside the copy `ges_filed` picks is invisible to the rule, while the case arm lets the `drop` reading through. No legitimate accept path needs drop or done to pass: a `seen` answer reads `unrecognized`, a `[1]` or `keep` answer reads `keep`.

**Recommendation:** Refuse (or decline) on `"drop $1"|"done $1"` in the case arm, so the baseline mode never accepts what `--check-answer` reads as an objection, and add the probe2 sequence as a test. Correct research :191 either way.

#### 2. The skill's 7c close rule says a `seen` file answer "would decline"; the baseline accepts it, and accepts case/blank variants the skill does not close (fact-check F2)

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:447`; `scripts/lib/git-exec-state.sh:117-119`
**Move:** 3 (documentation drift), 7 (asymmetry)
**Confidence:** High (executed by r1, r2 and r3)
**Legibility-target:** the dev-cycle agent following the skill

Evidence (skill): `any other file answer (`Q-NNN: 1`, `keep, fine`, or a `seen`, which reads `unrecognized`) would decline, so it stays open`
Evidence (lib, reads_ok, the whole function):
```
function reads_ok(l) { sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") l = substr(l, length(id) + 2)
  sub(/[ \t]*\(from docs\/human-author\/answers-[^)]*:[0123456789]+\)[ \t]*$/, "", l)
  gsub(/^[ \t]+|[ \t]+$/, "", l); l = tolower(l); return l == "seen" || l == "[1]" || l == "keep" }
```
`Q-NNN: 1` and `keep, fine` do decline (check_answer reads keep, the close line `Q-NNN: [1] (from ...)` reads ok, the file line does not). A file `Q-NNN: seen` does not: it reads ok. It stays open only because `--check-answer` reads it `unrecognized` and step 7 never closes that; were the baseline run, it would refuse (`not marked ANSWERED`), not decline. Likewise `Q-NNN: Keep`, `Q-NNN:keep` and `Q-NNN:   [1]   ` read ok (case-insensitive, blank-trimmed) but fall outside the skill's "reads `Q-NNN: [1]` or `Q-NNN: keep` and nothing more", so they are re-asked. Both directions fail safe (no wrong baseline), but the stated reason is wrong, and the skill's close test is narrower than the rule it is meant to mirror.

**Recommendation:** Reword the parenthetical to "or a `seen`, which reads `unrecognized` and step 7 never closes"; either state that the close test is case-insensitive and blank-tolerant, as reads_ok is, or say it is deliberately narrower.

#### 3. 7c's file-answer close borrows step 7's close, which is defined for brief entries on an `Applied:` line

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:447`, `:1008-1015`, `:1325`
**Move:** 3 (consumer contract)
**Confidence:** Medium (read, not executed)
**Legibility-target:** the dev-cycle agent

Evidence (7c): `close it as step 7 closes a file answer and land it with `--file-answered``
Evidence (step 7): `When OPTION is `keep`, `drop` or `done` and the ID goes on an `Applied:` line below, close the entry in WT`
Evidence (step 9): `--file-answered Q-NNN` for each entry step 7 closed from an answers file`
A 7c entry has no brief and no `Applied:` line, and is closed in section 7c's handling, not step 7, so a literal reader of step 9 does not list it; 7c's own "land it with `--file-answered`" covers that, but step 7's image guard (`grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh`) is not restated, so it is unclear whether it binds the 7c close. A missed `--file-answered` refuses at `--cycle-diff` (fails safe, costs an iteration).

**Recommendation:** In 7c, say "close it with step 7's close line (no `Applied:` item) and add the ID to step 9's `--file-answered`, under step 7's image guard", or add "or section 7c closed" to step 9's sentence.

#### 4. The baseline mode matches `check_answer`'s conflict rows by their wording; row 18's wording is untested

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:221-222`; `scripts/lib/dev-cycle-read.sh:1371-1372`, `:1478`, `:1485`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** a maintainer rewording check_answer's skip lines

Evidence: `"skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;` and the reader lib's note `lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19).`
An internal string contract, documented on both sides; a rewording fails safe (refuse). Row 18 is reachable only for ANSWERED entries and is uncovered, so a rewording there is caught by no test.

**Recommendation:** None required; optionally add a row-18 case so all three matched wordings are pinned.

#### 5. `--git-exec-baseline` is a writing mode named and validated unlike its siblings

**Severity:** Informational
**Location:** `scripts/dev-cycle.sh:145-146`
**Move:** 2 (naming), 1 (baseline)
**Confidence:** High

Precedent: verb-first write modes (`--land-cycle`, `--merge`, `--start`, `--free-worktrees`) and `^Q-[0123456789]+$` ID validation used in `scripts/build-loop.sh:12-13,915` and `scripts/lib/dev-cycle-read.sh:1422`

Evidence: `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0-9]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }; break ;;`
The flag reads as a noun, like the read-only `--check-*` modes, though it is the script's only write (the header says so). The ID check uses `[0-9]` where the repo spells digits out; `check_answer` re-validates first and the refuse arm catches it, so nothing reaches the awk `id` string. Kept Informational: the flag is consumed only by the skill's one sentence, and renaming it now costs a skill/test edit for no behavioural gain.

**Recommendation:** Optional: spell the class `[0123456789]` for consistency. Leave the name unless a second baseline-writing mode appears.

## What Looks Good

- Output lines follow the check modes' "one line, exit 0, the refusal is an answer" contract, and `refuse baseline:` matches the `refuse <object>:` shape of build-loop and migrations. A death in the subshell still prints a `refuse baseline:` line (`ges_run`), so a caller never sees silence.
- The default-branch-by-name requirement is extended to the new mode in all three places (header, the guard at dev-cycle.sh:230, its comment).
- The lib's dependencies on dev-cycle-read.sh are listed in its header (line 8-9), and the reader lib's comments name the copies made of its grammar (dev-cycle-read.sh:1163-1165) and the matched rows (:1371-1372), so a change to either side is signposted.
- Every place the new lib reads the entry grammar more broadly than ANSWER_AWK/ANSWERS_FILE_AWK (any-case and hyphenless IDs, fenced lines in answers files, continuation lines) widens declines only. The one remaining place where the lib accepts what the reader does not is the case arm in Finding 1, not a grammar copy. The S record's Status matches ANSWER_AWK on 33 executed shapes (fact-check r2).
- The GATE_CODE extension is mirrored in the skill's copy, the release paste (11 checks) and build-loop's header, keeping the "one list" contract.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Baseline written while `--check-answer` reads `drop` (F1) | Inconsistent | `scripts/lib/git-exec-state.sh:219` | High |
| 2 | Skill's "seen would decline" is wrong; the close test is narrower than reads_ok (F2) | Minor | `skills/dev-cycle/SKILL.md:447` | High |
| 3 | 7c close borrows step 7's `Applied:`-bound close; step 9 and the image guard are not restated | Minor | `skills/dev-cycle/SKILL.md:447,1008,1325` | Medium |
| 4 | Wording match on check_answer rows 17-19; row 18 untested | Informational | `scripts/lib/git-exec-state.sh:221-222` | Medium |
| 5 | Noun-named write mode; `[0-9]` ID class | Informational | `scripts/dev-cycle.sh:145-146` | High |

## Overall Assessment

The new mode fits the script's CLI conventions (one line, exit 0 on refusal, default branch by name, `refuse <object>:`), and iteration 4's fixes leave no grammar copy that accepts more than the reader lib does. One contract asymmetry remains: `--git-exec-baseline` passes `drop` and `done` readings from `--check-answer` on to its added-lines rule, so with an objection folded into the filed copy (F1's re-filing sequence) the two modes of one script disagree and the baseline is written. The fix is a one-arm change plus a test, and in place. The skill-side findings (2, 3) fail safe and are wording fixes. Consumer impact: Finding 1 is a wrong accept in a narrow, agent-produced history shape; the rest cost at most a re-asked question or an extra iteration.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule/docs/reviews/api-consistency-review-2026-12-14-git-exec-state-accept-rule-final3.md (first line `Commit: 486b3096`), structured per the api-consistency-reviewer skill.
- Answered: the CLI mode and its output lines (consistent; Finding 5 Informational); the 7c contract with `--check-answer`, `--file-answered` and step 7 (Findings 2, 3); the lib's interfaces with dev-cycle-read.sh (Finding 4; no remaining grammar copy accepts more); F1 weighed as Finding 1 (Inconsistent, fix in place); F2 weighed as Finding 2 (Minor, fails safe).
- Out of scope: security exploitability of the snapshot and the GES_PERL hashing; performance; hostile-author shapes (S1); the stale Review/Size lines in research-2026-12-09 (excluded by the brief). The bats suite was not re-run (the fact-check ran it).
- Escalate: Finding 1 to the orchestrator: whether the baseline mode should refuse or decline on a `drop`/`done` reading of `--check-answer` (recommended: refuse, the fail-closed choice consistent with the header contract), or instead compare against the oldest filing (F1's open question).
