Commit: 01a51fe6

# API Consistency Review — feat/git-exec-state-accept-rule (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 01a51fe6 (c0072034, 3797b4fa, e898d91d); focus on `--git-exec-baseline` and its outputs, section 7c, the GATE_CODE copies, how the skill's 7c instruction fits the cycle's answer recording, the step-9 rider, and pass 1's F1 fix
**Date:** 2026-12-10
**Based on:** docs/reviews/code-fact-check-report-2026-12-10-git-exec-state-accept-rule-final.md (k=3, merged), as summarized in the review's shared context; pass 1 report docs/reviews/api-consistency-review-2026-12-10-git-exec-state-accept-rule-p1.md; rubric docs/reviews/code-review-rubric-2026-12-10-feat-git-exec-state-accept-rule.md

## Baseline Conventions

The baseline is unchanged from pass 1 (its Baseline Conventions section). The points this pass relies on:

- **dev-cycle.sh modes** (`scripts/dev-cycle.sh:8-15, 91-93`): flag-named modes print one line per argument and exit 0. Exit 1 means bad usage or no default branch. Each mode's header line states its contract, and the skill relies on that line.
- **How the cycle reads and closes answers** (`skills/dev-cycle/SKILL.md:991-1021, 1325-1327`):
  - Step 7 reads answers through `--check-answer`, for "every brief's `Asked:` items and merge entries".
  - Step 7 alone closes an answers-file answer, as `Q-NNN: [N] (from PATH:LINE)`.
  - Step 9 lands it with "`--file-answered Q-NNN` for each entry step 7 closed from an answers file".
  - An answers-file answer that is unrecognized stays open.
- **The ANSWERED gate.** Every consumer-facing statement of `--git-exec-baseline` makes the entry's Status the first condition:
  - the dev-cycle.sh header (`:91`): "once Q-NNN is ANSWERED";
  - the lib comment (`scripts/lib/git-exec-state.sh:197`): "only when entry ID is ANSWERED on main's commit";
  - SKILL.md:446: "if the newest entry ... is ANSWERED on main, run".
- **Lib naming:** `PREFIX_X_AWK` for awk program strings and `prefix_verb` for shell functions. Awk functions defined inside a program string share the prefix, for example `ges_ok`, `ges_ids` and `ges_names` in `GES_OK_AWK`.

## Name-Pattern Audit

e898d91d adds no new public names. It changes how existing names behave: `ges_files` now prints `none`, `ges_ok` accepts the close suffix, and `GES_ENTRY_AWK` gains a `quoted` result. The rows below re-audit pass 1's names at 01a51fe6 and add one name pass 1 did not list.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--git-exec-baseline Q-NNN` | CLI flag | `--check-answer Q-NNN…`, `--merge … --approved Q-NNN` | `scripts/dev-cycle.sh:8-15`, `scripts/build-loop.sh:9-20` | Informational, as pass 1 found. Usage is enforced as exactly one `Q-` plus digits; `q-1`, no argument and two arguments all exit 1 (probed) |
| `baseline written:` / `declined:` / `changed again:` / `refuse baseline:` | output lines | `merged …`, `refuse NOUN:` | `scripts/build-loop.sh:148, 560, 598` | Unchanged since pass 1: rubric C4 (Consider, open) |
| `none` (new `ges_files` result) | internal sentinel | `ok` from `GES_ADDED_AWK`; `--check-*`'s `absent` | `scripts/lib/git-exec-state.sh:148`, `scripts/dev-cycle.sh:24-90` | Consistent: internal only, matched literally at `:231` |
| `quoted` (new `GES_ENTRY_AWK` result) | internal sentinel | `odd`, `unbalanced`, `dup` beside it; ANSWER_AWK's "quoted" | `scripts/lib/git-exec-state.sh:135`, `scripts/lib/dev-cycle-read.sh:1163-1164` | Consistent with its neighbours. Its scope is narrower than ANSWER_AWK's (fact-check "mostly accurate"; not refiled) |
| `ges_ok` (shell function, dev-cycle.sh) | function | `ges_ok` (awk function, `GES_OK_AWK`); the inline `MIG_LIB` checks | `scripts/dev-cycle.sh:235`, `scripts/lib/git-exec-state.sh:116`, `scripts/dev-cycle.sh:771-779` | Minor: one name, two meanings (Finding 3) |
| GATE_CODE `…\|^devcontainer-config/cc-(exit-scan\|gitdir)\.sh$` | config regex | the earlier alternatives | `scripts/lib/dev-cycle-read.sh:1064` | Consistent. Every pinned copy matches: SKILL.md PATHS, the "eleven checks"/"PATHS' eight" text, the merge-slug regex and the build-loop header |

## Findings

#### 1. `--git-exec-baseline` writes the baseline for an entry still OPEN on main when two answers files disagree (row 17), against its header, its lib comment and the skill's gate

**Severity:** Inconsistent
**Location:** `scripts/lib/git-exec-state.sh:208-214` (the arm at `:212`); contract text at `scripts/dev-cycle.sh:91`, `scripts/lib/git-exec-state.sh:197-202`, `skills/dev-cycle/SKILL.md:446`
**Move:** #3 (consumer contract)
**Confidence:** High (reproduced at 01a51fe6; the same result as fact-check r1's probe)
**Legibility-target:** for-author

**Evidence:**

```
    "open $1"|*" $1 from "*) ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return ;;
    "skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
```

```
#   --git-exec-baseline  write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the
```

```
# ges_baseline ID DIR: write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed
```

From check_answer's row table (`scripts/lib/dev-cycle-read.sh`): row 17 places no condition on H, while rows 18 and 19 require "H keep, drop or done" or "H answered".

```
# 17 | a file line (D and C before O: passed over, never read) whose R is not R1 | skip ID: SRC reads R1 but P:L reads R | t5 t8
```

Probe in a throwaway repo. The entry was filed with `**Status:** OPEN`, then `Q-001: seen` was added with the Status left OPEN. Then two answers files were added, `Q-001: [1]` and `Q-001: seen`:

```
--- check-answer:
skip Q-001: docs/human-author/answers-12-8-26.txt:1 reads keep but docs/human-author/answers-12-9-26.txt:1 reads unrecognized
--- baseline (entry OPEN):
baseline written: b982fb363f19523f392dd930ef149a656de14d0bd5df482a4b21e1725f8cea23
exit 0
**Needs:** you: fyi · **Opened:** 2026-12-01 · **Status:** OPEN
```

The comment at `:200-201` says the conflict rows "go on to that reading", as if every conflict row implied an answered entry. Rows 18 and 19 do, because they need H answered. Row 17 fires before any open/answered test (`dev-cycle-read.sh:1476-1477`), so an OPEN entry passes the case arm. Nothing after the arm checks the Status: `GES_ADDED_AWK` folds ANSWERED to OPEN, so it reads OPEN either way. The skill's 7c step will not call the mode on an OPEN entry. But the mode is a separate public entry point, and its own contract line says ANSWERED. Any other caller, including d6, a hand run or a future wrapper, gets a write the contract says cannot happen. The write is still bounded: every added entry line and every answers-file line had to read ok, and the hash had to match. That is why this is Inconsistent and not Breaking.

**Recommendation:** Check Status directly before the case arms. Either test the `**Status:** ANSWERED` field in the `E` records (`$a`), or refuse the row-17 arm unless the entry's own reading is answered. Add the OPEN-entry/row-17 case to the second `@test` in `test/scripts/git-exec-state.bats`; its row-17 case currently runs only with `entry ANSWERED`. If the arm is meant to pass OPEN entries, reword `scripts/dev-cycle.sh:91` and lib `:197` instead.

#### 2. Pass 1's F1 is fixed in the grammar, but no skill step produces or lands the line it now accepts for a 7c entry, and an owner's file `seen` stays open with nothing that reports it

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:447` vs `:991-993`, `:1008-1012`, `:1325-1327`
**Move:** #3 (consumer contract), #7 (asymmetry)
**Confidence:** Medium. This reading comes from the skill text; no cycle run was tested.
**Legibility-target:** for-author

**Evidence:**

The 7c sentence after e898d91d:

```
(optionally after `- ` and `Q-NNN:`, or before the `(from PATH:LINE)` of a file answer's close), and so does every answers-file line naming the ID or continuing one: record the answer as one such line, change no filed line but the Status, and file a rewrite as a new entry (an answers file's `seen` stays open, as any unrecognized file answer does)
```

Who reads answers in step 7, and who closes file answers:

```
Then answers, only through `--check-answer` (main's commit: an answer in a working tree is
not seen until it lands, D8), one call with the IDs (an `Asked:` item without its `@TIP`)
of every brief's `Asked:` items and merge entries, less those on its `Applied:` line.
```

```
its file and line. When OPTION is `keep`, `drop` or `done` and the ID goes on an `Applied:`
line below, close the entry in WT: its `Status` OPEN to ANSWERED and, under its `**Needs:**`
```

```
   then `--cycle-diff` (it reads the index, now HEAD's tree), with `--migrated ID` for each migration step 1b ran, `--file-answered Q-NNN` for each entry step 7
   closed from an answers file
```

The code side of pass 1's F1 is fixed and tested. `ges_ok` strips a trailing `(from docs/human-author/answers-…:N)`, and the bats case "the cycle's close of a file answer" writes the baseline. Rubric A2 is therefore correctly marked fixed.

The contract still leaves a gap. A 7c entry is a `you: fyi` with no brief, so it is neither an `Asked:` item nor a merge entry. Step 7 never reads its file answer, it has no `Applied:` line to qualify for step 7's close, and step 9's `--file-answered` is scoped to "each entry step 7 closed". The 7c sentence also does not tell the cycle to run `--check-answer` on its own entry. An agent that follows the text literally therefore never writes the `(from PATH:LINE)` line that the grammar now accepts. The gate itself, `file_cleared` in `scripts/build-loop.sh:3048-3060`, does not check which step closed the entry, so an agent that improvises still lands. For an owner who writes `Q-NNN: seen` in an answers file, which is the answer the 7c entry asks for ("the owner accepts with `seen`"), the new parenthesis documents that the entry stays open. Nothing then reports it. 7c sees an open entry carrying the hash line and files nothing new. The final message's "names each such answer with its file and line" covers only answers step 7 read. Step 0.2 lists the answers commit, but not that its line went unapplied.

**Recommendation:** Give 7c its own answers-file route in one clause. For example: "on an open 7c entry, run `--check-answer Q-NNN`; a `keep … from PATH:LINE` is closed as step 7 closes one and passed to step 9's `--file-answered`; an `unrecognized … from` (a file `seen`) is named in the final message with its PATH:LINE, asking for `[1]` or a session answer." Alternatively, have the filed 7c entry tell the owner that in an answers file they answer `[1]`, not `seen`.

#### 3. `ges_ok` names two different things: dev-cycle.sh's lib loader and the lib's awk accept predicate

**Severity:** Informational (floor reached after the no-precedent downgrade from Minor)
**Location:** `scripts/dev-cycle.sh:235, 237, 810`; `scripts/lib/git-exec-state.sh:109, 116, 146, 156`
**Move:** #2 (naming)
**Confidence:** High
**Legibility-target:** for-author

No existing precedent in `scripts/dev-cycle.sh`, `scripts/build-loop.sh` and `scripts/lib/*.sh` for a lib-loader shell function (grep `^[a-z_]*_ok()`; the only one is this `ges_ok`). The sibling `MIG_LIB` load at `scripts/dev-cycle.sh:771-779` is inline.

**Evidence:**

```
ges_ok() { [[ -f "$GES_LIB" && ! -L "$GES_LIB" ]] && bash -n -- "$GES_LIB" 2>/dev/null && source "$GES_LIB"; }
```

```
function ges_ok(l) { sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") l = substr(l, length(id) + 2)
```

```
# The accept rule (brief 2026-12-09-git-exec-state-accept-rule, research doc section 8): a line reads ok (ges_ok) when,
```

The two live in different namespaces (bash and awk), so nothing breaks. But "ges_ok" in the lib's comments, the research doc and review records means "a line reads seen, [1] or keep". In dev-cycle.sh the same name means "the lib exists, is not a symlink and parses". A reader who greps `ges_ok` to learn the accept rule lands on the loader first. The loader name came from C2 (c0072034) and the awk name from 3797b4fa, so this is a collision the accept-rule commit introduced.

**Recommendation:** Rename the dev-cycle.sh loader, for example to `ges_load_lib`. The lib already has a `ges_load`, so avoid that name. Alternatively, rename the awk function to `ges_accepts`. Either is a three-line change.

### Carried forward, unchanged at 01a51fe6 (already logged in the rubric; not refiled)

- Pass 1 F2, rubric C1: the accept grammar is stricter than `--check-answer`'s. Still open.
- Pass 1 F3, rubric C2: the write mode exits 0 on every outcome, and "one line" is not exact. Still open. The header at `scripts/dev-cycle.sh:91-92` and SKILL.md:446 are unchanged.
- Pass 1 F4, rubric C3: the record template at SKILL.md:1271-1278 still has no `Git exec state hash:` slot. Still open.
- Pass 1 F5, rubric C4: output vocabulary. Still open.
- Pass 1 F8, rubric C5: the reach of the GATE_CODE expansion. Every copy is still in sync.

### Pass 1 fixes confirmed

- **F1 (rubric A2):** the grammar fix is confirmed, with a residual in the skill route (Finding 2 above).
- **F6 (part of A9):** SKILL.md:447 now says "naming the ID or continuing one", which matches `GES_FILE_AWK`'s continuation rule.
- **F7 (part of A9):** the step-9 rider now reads "past UTC midnight (before it, east of UTC) … look for an iteration in the file of its local date, not its branch's date". It now holds for either side of UTC, and it locates the file rather than a heading.

## What Looks Good

- e898d91d's `ges_files` contract (`PATH:LINE` or `none` on exit 0, anything else a fault) removes pass 1's exit-code ambiguity. Its caller at `:230-231` reads it exactly as documented.
- The close-line suffix that `ges_ok` strips matches the shape `--file-answered` rebuilds, `Q-NNN: [N] (from PATH:LINE)` (fact-check verified against `build-loop.sh:3062`). The suffix is accepted only when what is left reads ok, and the cited file line is read separately.
- Usage validation for `--git-exec-baseline` is strict and follows the house pattern: exactly one `Q-` plus digits, and otherwise stderr and exit 1 (probed: no argument, two arguments, lower case).
- The GATE_CODE copies are all in lockstep. Of the new reader coupling, the change-together comment at `dev-cycle-read.sh:1163-1164` names the GES copies, and the comment at `:1370-1371` names the row-wording coupling.
- The section 7c heading and its NOT checked line still match the sibling sections.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Row-17 arm writes the baseline for an entry still OPEN on main, against the "ANSWERED" contract at three sites | Inconsistent | `scripts/lib/git-exec-state.sh:212`; `scripts/dev-cycle.sh:91` | High |
| 2 | F1's grammar fix landed, but no skill step reads, closes or lands a 7c entry's file answer; a file `seen` stays open and is reported nowhere | Minor | `skills/dev-cycle/SKILL.md:447, 991-993, 1325-1327` | Medium |
| 3 | `ges_ok` is both dev-cycle.sh's lib loader and the lib's awk accept predicate | Informational | `scripts/dev-cycle.sh:235`; `scripts/lib/git-exec-state.sh:116` | High |

## Overall Assessment

Pass 1's headline finding is fixed where it mattered most. The accept grammar and `--file-answered`'s close line now compose, and a test holds them together. The docs fixes (F6, F7) are accurate. The remaining API issue is one of contract fidelity. `--git-exec-baseline` promises in three places that it writes only for an ANSWERED entry, and the row-17 conflict arm breaks that promise for direct callers (Finding 1, reproduced). The fix is a local Status check plus one test. Finding 2 is the skill-level residue of pass 1's F1: the code accepts a file answer's close, but the skill never routes a 7c entry through the step that writes it. A file `seen` therefore sits open without anything reporting it. That costs owner attention, not safety, and one clause in 7c fixes it. Finding 3 is a naming tidy-up. Pass 1's other Consider items (C1-C5) stand unchanged.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/api-consistency-review-2026-12-10-git-exec-state-accept-rule-final.md in that worktree (first line "Commit: 01a51fe6"), structured per the api-consistency-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note.
- Answered: yes. I covered every focus surface:
  - `--git-exec-baseline`'s usage, outputs and contract lines;
  - section 7c;
  - the GATE_CODE copies;
  - the skill's 7c instruction against in-session recording, step 7's file close and step 9's `--file-answered`;
  - the step-9 rider;
  - pass 1's F1 fix.
- How Finding 1 was checked: I re-ran it in a throwaway repo under the scratch dir (never against /workspace). I also probed whether rows 18 and 19 let an OPEN entry through. They do not, because their H must be answered; that is code-read, confirmed by one probe.
- Out of scope:
  - the exploitability of the accept rule (security; S1 hostile author is out of scope);
  - the `git log -G` walk's cost (performance; the rubric's override log);
  - the narrower `quoted` refusal and the hand-resolved-merge filing case, which are fact-check items and are cited, not refiled;
  - the immutable 3797b4fa commit-message claims.
- Escalate: Finding 1. The author must choose between a code fix (check Status) and a contract rewording; the evidence favors the code fix.
- Decisions I made:
  - I rated Finding 1 Inconsistent, not Breaking. Every line still had to read ok, so the write is bounded, but the documented contract is violated.
  - I rated Finding 2 Minor and not a reopening of A2. The code half of A2 is fixed and tested; what remains is skill routing.
  - I carried pass 1's open Consider items forward by reference instead of refiling them.
