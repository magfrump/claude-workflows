Commit: 3797b4fa

# API Consistency Review — feat/git-exec-state-accept-rule (pass 1)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (c0072034, 3797b4fa); focus on 3797b4fa's accept rule and its public surfaces
**Date:** 2026-12-10
**Based on:** docs/reviews/code-fact-check-report.md at 3797b4fa (k=1), as summarized in the review's shared context

## Baseline Conventions

- **dev-cycle.sh modes** (`scripts/dev-cycle.sh:8-14, 22-90`): every non-digest mode is a read-only `--check-*` flag that takes one or more arguments and prints one line per argument: `ok ...`, `absent ...`, `skip ARG: WHY`, or `<option> Q-NNN [from PATH:LINE]`. Exit 0 whenever every argument got a line ("a skip is an answer, not an error"). Exit 1 is for bad usage, a missing default branch and similar faults.
- **Write modes elsewhere** (`scripts/build-loop.sh:9-20, 554-620, 812-823`): these are mostly verb-named (`--merge`, `--land-cycle`, `--start`, `--free-worktrees`). The success line leads with a past-tense verb (`merged BRIEF TIP TREE NEW`, `landed B HEAD TREE NEW`, `restored PATH`). A refusal is `refuse NOUN: WHY` (`refuse state`, `refuse index`, `refuse worktrees`; `scripts/lib/migrations.sh:122-135` has `refuse registry:`). A refuse line exits 2: "a caller reads any exit but 0 as nothing decided".
- **Digest sections** (`scripts/dev-cycle.sh:306-813`): `## N. Title` headings. A failed section prints a bold `**X was NOT checked** — WHY` or `**X was NOT read** — WHY` line (`scripts/lib/landings.sh:59`, `scripts/lib/runtime-log.sh:126`).
- **How the cycle records answers** (`skills/dev-cycle/SKILL.md:372-373, 642-643, 993-1011`; `scripts/build-loop.sh:225-262`):
  - In-session answers land with `--answered`.
  - An answers-file answer is closed only as `**Status:** ANSWERED` plus one line `Q-NNN: [N] (from PATH:LINE)`, landed with `--file-answered`. The gate rebuilds that line byte for byte and refuses any other shape.
  - A watch's or image-lag close is `Q-NNN: met — ...`.
  - The option reader (`--check-answer`) takes `[1]`, `1` or `keep`, alone or before `.,;:!)*` or a blank and a dash, as `keep`.
  - Per CLAUDE.md, a `you: fyi` entry is "answered `seen`", and "the user writes `Q-NNN: <answer>` anywhere — a reply, a file, a commit".
- **Pinned copies of GATE_CODE:** the lib (`scripts/lib/dev-cycle-read.sh:1064`), the build-loop header (`scripts/build-loop.sh:573-577`), SKILL.md step 0.1's PATHS line (`:301`), the release paste's check count (`:321`, `:326-327`) and the merge-slug regex (`:918`). Tests hold the copies to the lib (`test/scripts/build-loop-orchestrator.bats:611-617, 757, 867-869`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--git-exec-baseline Q-NNN` | CLI flag (write mode) | `--merge BRIEF … [--approved Q-NNN]`, `--land-cycle`, `--free-worktrees`; in dev-cycle.sh, `--check-answer Q-NNN…` | `scripts/build-loop.sh:9-20`, `scripts/dev-cycle.sh:8-14` | Informational: a noun-phrase name for the script's only write, where write modes are mostly verbs. Precedent is mixed (`--health-prep` writes), so noted here only, not filed as a finding |
| `baseline written: HASH` | output line (success) | `merged BRIEF TIP TREE NEW`, `landed B HEAD TREE NEW`, `restored PATH` | `scripts/build-loop.sh:560, 598`, `skills/dev-cycle/SKILL.md:1364` | Inconsistent: noun first and a colon, where existing success lines lead with a past-tense verb and no colon (Finding 5) |
| `refuse baseline: WHY` | output line (fault) | `refuse state WHAT: WHY`, `refuse index:`, `refuse registry:` | `scripts/build-loop.sh:148, 2844`, `scripts/lib/migrations.sh:122` | Consistent: matches the `refuse NOUN:` shape |
| `declined: WHY` | output line (owner objection) | `refuse NOUN:`, `skip ARG: WHY` | same as above; `scripts/dev-cycle.sh:24-90` | Minor: past tense with no noun, unlike the `refuse NOUN:` family it sits beside (Finding 5) |
| `changed again: ...` | output line | the digest's own `changed:` / `unchanged:` / `no baseline:` | `scripts/lib/git-exec-state.sh:86, 97, 100` | Consistent, but it shares the `changed` stem with the digest's status word. Benign, because the skill quotes both literally |
| `## 7c. Git exec state` | digest heading | `## 7b. Pending migrations`, `## 6b. Code landings outside the build loop` | `scripts/dev-cycle.sh:664, 766` | Consistent |
| `**Git exec state was NOT checked** —` | digest fault line | `**Out-of-loop landings were NOT checked** —`, `**Runtime evidence was NOT read** —` | `scripts/lib/landings.sh:59`, `scripts/lib/runtime-log.sh:126` | Consistent |
| `Git exec state hash:` | record/entry line | `Main at:`, `Model:` record lines | `skills/dev-cycle/SKILL.md:1271-1278` | Consistent in form; missing from the record template (Finding 4) |
| `GES_OK_AWK`, `GES_ENTRY_AWK`, `GES_ADDED_AWK`, `GES_FILE_AWK`, `ges_entry`, `ges_at`, `ges_filed`, `ges_files` | lib names | `FENCE_AWK`, `ANSWER_AWK`, `CONSTRAINTS_AWK`; `ges_*` from C1/C2 | `scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh:979` | Consistent: `PREFIX_X_AWK` and `prefix_verb` |
| GATE_CODE alternative `^devcontainer-config/cc-(exit-scan\|gitdir)\.sh$` | config regex | the `(build-loop\|d6\|dev-cycle\|questions)` grouping | `scripts/lib/dev-cycle-read.sh:1064` | Consistent; every pinned copy is updated in lockstep |

## Findings

#### 1. The 7c accept grammar rejects the cycle's only answers-file close line, so an answers-file answer can never write the baseline

**Severity:** Inconsistent
**Location:** `scripts/lib/git-exec-state.sh:114-116, 203-205`; `skills/dev-cycle/SKILL.md:447` vs `:1009-1011`; `scripts/build-loop.sh:243-262`
**Move:** #3 (consumer contract), #7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**

The skill's only route for closing an entry from an answers file:

```
line, `Q-NNN: [N] (from PATH:LINE)`, N the option's number and PATH:LINE as printed, nothing
else; step 9 lands it with `--file-answered`, which rebuilds that line from main and refuses
```

What 7c tells the cycle to write:

```
record the answer as one such line, change no filed line but the Status, and file a rewrite as a new entry
```

A probe repo (main, one filed `you: fyi` entry with the current hash line):

```
1 open entry, answers file [1]:
keep Q-001 from docs/human-author/answers-12-9-26.txt:1
refuse baseline: Q-001 is not marked ANSWERED in the questions files on the default branch
2 step-7 style close:
keep Q-001
declined: Q-001's answer at docs/working/questions.md:5, a line added after filing that is not seen, [1] or keep, so the state is not accepted; revert or explain the change
3 open entry, answers file seen:
unrecognized Q-001 from docs/human-author/answers-12-9-26.txt:1
refuse baseline: Q-001 is not marked ANSWERED in the questions files on the default branch
```

The owner's documented one-line answer route is `Q-NNN: <answer>` in an answers file. For a 7c entry it dead-ends three ways:

- **Entry left open:** `ges_baseline` refuses any `… from PATH:LINE` reading as "not marked ANSWERED".
- **Closed the way the cycle closes every other file answer:** the gate-mandated line `Q-001: [1] (from …)` is an added line that `GES_OK_AWK` declines. The decline then tells the agent to "revert or explain the change" when the owner had accepted.
- **Owner wrote `seen`:** `--check-answer` reads `unrecognized`, which `--file-answered` cannot close (SKILL.md:1012 keeps it open), and `--answered` is reserved for in-session answers.

The 7c line's "record the answer as one such line" therefore has no landing route for file answers: `--cycle-diff` accepts a bare `Q-NNN: seen` under neither flag. The tests (`test/scripts/git-exec-state.bats:152-174`) cover only answers files that sit beside an entry already closed in-file with `Q-001: seen`.

**Recommendation:** Make one of the two surfaces accept the other's shape. Either let the accept rule read `Q-NNN: [1] (from docs/human-author/answers-…:N)` (with its cited file line itself reading ok), or give 7c an explicit answers-file route: close with `--file-answered` and accept that line, or tell the cycle to leave a file-only answer for an in-session `--answered` close and say so in the `you: fyi` entry. Then add a bats case for an entry closed from an answers file.

#### 2. The accept grammar is narrower than the cycle's option grammar for the same answer line

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:115-116` vs `skills/dev-cycle/SKILL.md:994-995`
**Move:** #7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**

```
An answer starting `[1]`, or that is `1` or `keep` (any case) alone or before one of
`.,;:!)*` or a blank and a dash, reads `keep`; likewise 2 or `drop`, 3 or `done`; anything else, `unrecognized`
```

```
  gsub(/^[ \t]+|[ \t]+$/, "", l); l = tolower(l); return l == "seen" || l == "[1]" || l == "keep" }
```

Probe of `ges_ok` (id Q-451):

```
Q-451: 1             declines
Q-451: keep.         declines
Q-451: [1] keep      declines
Q-451: seen.         declines
```

The same entry line reads `keep` to `--check-answer` (and so to `ges_baseline`'s own first gate, `check_answer`), then declines in `GES_ADDED_AWK`. That is the safe direction, since it fails closed. But the owner, told that "a bare `[2]` is a complete instruction", gets a `declined:` whose remedy ("revert or explain the change") misdescribes a punctuation difference. The research doc chose an exact allowlist on purpose (A19: a denylist did not converge), so this may be deliberate. If so, the contract text should say the line must be exactly one of the three words.

**Recommendation:** Either keep the strict grammar and have SKILL.md:447 and the `you: fyi` entry text say "exactly `seen`, `[1]` or `keep`, nothing after it (not `1`, not `seen.`)", or admit trailing `.`/`!` and bare `1` to match the option reader. Either way, make the decline text for a recognized-but-punctuated line say so instead of "revert or explain".

#### 3. A write mode that exits 0 on every outcome, and the skill's "one answer line, exit 0" is not exact

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:91-92, 236-239`; `scripts/lib/git-exec-state.sh:238-240`; `skills/dev-cycle/SKILL.md:446`
**Move:** #4 (error consistency)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**

```
#             default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY".
```

```
# --merge, --start, --prompt, --worktree-base or --health-prep verdict line, --free-worktrees' refuse line, --main-log's other or refuse
# line, a --cycle-diff refuse line, a --check-constraints line other than ok, or the state gate (--state's included) not ok. A --check,
# --merge or --free-worktrees can also stop part way, after the lines before, with 1
# (need_root) or a failed command's own status: a caller reads any exit but 0
# as nothing decided.
```

```
  [[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"; }
```

The repo's other gated write (`build-loop.sh --merge … --approved Q-NNN`) signals "nothing written" with exit 2. The new mode follows dev-cycle.sh's read-only check modes instead: exit 0 for written, declined, changed again and refused alike. The header documents this, so it is not a bug. But the one script that writes on an owner's answer now uses the opposite exit convention from the other. A caller (d6, or a future wrapper) that applies build-loop's "exit 0 = done" reading would treat a refusal as a write. The skill's "(one answer line, exit 0)" also omits two cases. When the subshell dies after printing its own line, `ges_run` prints a second `refuse baseline: …` line. And bad usage or no default branch exits 1 with a stderr line.

**Recommendation:** Either exit non-zero for every outcome but `baseline written:`, matching `--merge`, or keep exit 0 and state in SKILL.md:446 that only the first word decides and that exit 1 means nothing ran. "One answer line" could read "one line (two when the check died)".

#### 4. The record template omits the line 7c tells the cycle to copy below `Main at:`

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:448` vs `:1271-1278`
**Move:** #3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**

```
Copy section 7c's `Git exec state hash:` line, or its NOT checked line, into the record below `Main at:`; NOT checked is an agent work item. If the digest says the repo has no
```

```
Main at: MAIN
<the digest's Window line, as printed>
Model: <the model id running this cycle>
```

`ges_recorded` (`scripts/lib/git-exec-state.sh:108`) relies on the record holding the hash line: its absence later reads as "a first run". The template that agents copy shows the Window line directly after `Main at:` and has no slot for it, so an agent that follows the template rather than the prose drops the line. The cost of a dropped line is a later missing baseline reading as a first run instead of `changed:`.

**Recommendation:** Add `<section 7c's Git exec state hash: line, or its NOT checked line>` to the template below `Main at:`.

#### 5. Output vocabulary: `baseline written:` and `declined:` break the success-verb and `refuse NOUN:` shapes

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:198-199, 232, 235`
**Move:** #2 (naming)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: past-tense verb first, no colon, for a write's success line (`merged BRIEF TIP TREE NEW`, `landed B HEAD TREE NEW`, `restored PATH`) used in `scripts/build-loop.sh:560, 598` and `skills/dev-cycle/SKILL.md:1364`; `refuse NOUN: WHY` for a write's non-success used in `scripts/build-loop.sh:148, 2443, 2844` and `scripts/lib/migrations.sh:122-135`

**Evidence:**

```
ges_refuse() { echo "refuse baseline: $1"; }
ges_decline() { echo "declined: $1, so the state is not accepted; revert or explain the change"; }
```

```
  echo "baseline written: $h"
```

`refuse baseline:` fits the family. Its siblings do not: `baseline written:` puts the noun first and adds a colon, and `declined:` carries no noun. A caller matching on the first word sees four different shapes from one mode: `baseline`, `changed`, `declined`, `refuse`. Callers only match literally and the skill quotes every form, so the impact is small.

**Recommendation:** If the lines are touched again, consider `written HASH` (or `wrote baseline HASH`) and `decline baseline: WHY`. Otherwise leave them, since the skill and tests pin the current forms.

#### 6. SKILL.md:447 describes the answers-file rule as lines "naming the ID" only; the code also reads continuation lines

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:447`; `scripts/lib/git-exec-state.sh:145-153`
**Move:** #3 (documentation drift)
**Confidence:** High (fact-check item (i))
**Legibility-target:** for-author

**Evidence:**

```
and so does every answers-file line naming the ID: record the answer as one such line
```

```
# One answers file: the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one
# starting with a question ID), and does not read ok, as its line number; fenced lines too. Nothing when there is none.
```

An owner who writes `Q-001: seen` and then a reason on the next line gets `declined: … at …:2`, which the skill's description of the contract does not predict. The commit message and research doc state the continuation rule; the skill, which is what the cycle reads, does not.

**Recommendation:** Append "or continuing one (the lines after it up to a blank line or another ID)" to SKILL.md:447.

#### 7. The step-9 rider says to find a block "by its local date", but the block's only date is the UTC one

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1268-1269, 1274`
**Move:** #3 (documentation drift)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**

```
all day). So a day's file holds iterations past UTC midnight, because the file takes the local date and the
branch name UTC: find a block by its local date, not its branch's:
```

```
## Iteration DATE-HHMM
```

Blocks carry `## Iteration DATE-HHMM`, the branch's UTC date. The local date exists only in the file name. "Find a block by its local date" is therefore actionable only as "find the file by the local date". Also, "past UTC midnight" holds only west of UTC (fact-check (j)). It is true for this repo's America/Los_Angeles but not for the installed copy in other projects.

**Recommendation:** Reword to "look for an iteration in the file named by its local date (`date +%F`); its heading's DATE is UTC and can be the next day's (the previous day's east of UTC)."

#### 8. Expanding GATE_CODE changes two other consumers' behavior for the two scan files

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1059-1064`; `scripts/build-loop.sh:573-577`
**Move:** #6 (versioning impact)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**

```
GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'
```

The regex has three consumers, and the expansion reaches two besides the image-lag paste. The self-merge floor now refuses any branch touching `devcontainer-config/cc-exit-scan.sh` or `cc-gitdir.sh`. `--approved` now requires the `merge-gate-STEM-SHA12` heading for such a branch, so an in-flight `merge-STEM-SHA12` entry would be refused. I checked the one open merge entry on main (Q-453, `merge-2026-12-09-first-open-wiring-02428ccb06c7`): its branch touches `devcontainer-config/install.sh` but neither scan file, so nothing in flight is affected. All five pinned copies match, and the release paste's count moves from 9 to 11 consistently.

**Recommendation:** None required. The release entry's notes could mention that the scan files are now gate code.

## What Looks Good

- `refuse baseline:` follows the repo's `refuse NOUN:` refusal shape. The digest's `**Git exec state was NOT checked** —` line and the `## 7c.` heading match the sibling sections exactly.
- GATE_CODE's expansion is propagated to every pinned copy in lockstep: the lib, the build-loop header, step 0.1's PATHS, the paste's `11` and "eleven checks", and the merge-slug regex. The existing tests hold them together.
- `--git-exec-baseline` reuses `--check-answer`'s reader (`check_answer`) and its "default branch by name" rule. It joins the existing list of modes that need one, rather than inventing a second answer reader for the ANSWERED gate.
- The `ges_*` / `GES_*_AWK` names follow the lib's established `PREFIX_X_AWK` and `prefix_verb` naming.
- Failing closed: every new non-acceptance path prints exactly one of the documented prefixes, and no path writes the baseline on a fault.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | 7c grammar rejects the cycle's only answers-file close line; an answers-file answer never writes the baseline | Inconsistent | `scripts/lib/git-exec-state.sh:114-116, 203-205`; `skills/dev-cycle/SKILL.md:447` | High |
| 2 | Accept grammar narrower than the option reader (`1`, `keep.`, `seen.`) | Minor | `scripts/lib/git-exec-state.sh:115-116` | High |
| 3 | Write mode exits 0 on every outcome; "one answer line, exit 0" not exact | Minor | `scripts/dev-cycle.sh:91-92`; `scripts/lib/git-exec-state.sh:238-240` | Medium |
| 4 | Record template lacks the hash line 7c places below `Main at:` | Minor | `skills/dev-cycle/SKILL.md:448, 1271-1278` | High |
| 5 | `baseline written:` / `declined:` break the success-verb and `refuse NOUN:` shapes | Minor | `scripts/lib/git-exec-state.sh:198-199, 235` | Medium |
| 6 | SKILL.md omits answers-file continuation lines | Minor | `skills/dev-cycle/SKILL.md:447` | High |
| 7 | Step-9 rider: "by its local date" vs a UTC-dated block heading; west-of-UTC only | Informational | `skills/dev-cycle/SKILL.md:1268-1269` | Medium |
| 8 | GATE_CODE expansion reaches the self-merge floor and `--approved`'s heading; no in-flight entry affected | Informational | `scripts/lib/dev-cycle-read.sh:1064` | High |

## Overall Assessment

The new surfaces mostly follow the repo's conventions: the refusal prefix, the digest section and its NOT-checked line, the lib naming, and GATE_CODE with its pinned copies. The real problem is Finding 1. The cycle now has two answer-recording contracts that do not compose. Step 7 and `--file-answered` close an answers-file answer only as `Q-NNN: [N] (from PATH:LINE)`. The 7c accept rule declines exactly that line and refuses an entry still open. So the owner's documented one-line answer in an answers file can never land a baseline, and the agent is told to "revert or explain" a state the owner accepted. The rule fails closed, so nothing unsafe happens. The cost is owner attention: a `you: fyi` that keeps coming back. The fix is local, either to the grammar or to the skill's 7c route, plus one test. Findings 2-7 are wording and template fixes. None suggests the author skipped the conventions; they come from the accept rule being designed against the entry text alone rather than against the cycle's other writers of that text.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/api-consistency-review-2026-12-10-git-exec-state-accept-rule-p1.md in that worktree (first line "Commit: 3797b4fa"), structured per the api-consistency-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note.
- Answered: yes. All five focus surfaces were checked: the baseline mode's four output lines, the 7c digest text, GATE_CODE and its pinned copies, the skill's 7c instruction against how the cycle records answers elsewhere (step 7 / `--file-answered`, step 3, step 0.1, questions.sh), and the step-9 rider. The headline finding was probed end to end in a scratch repo.
- Out of scope: the exploitability of the accept rule's bypasses (fact-check (a), the U+00AD hyphen, belongs to security; S1 hostile-author is out of scope); the cost of the `git log -S` walk (performance); the C2 code carried over from 82c52102, which had four review dispatches.
- Escalate: Finding 1. Whether 7c should accept answers-file answers at all is a design choice (grammar change vs a skill-route change) for the author.
- Decisions I made: I rated Finding 1 Inconsistent rather than Breaking, because no existing consumer breaks; the new rule cannot accept one existing answer route. I treated `--file-answered`'s fixed line as the cycle's answer-recording convention, because it is the only gate-accepted close for a file answer.
