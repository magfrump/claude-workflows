Commit: c74f03ff

# API Consistency Review — feat/git-exec-state-answer-filter (pass 1)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (14 files), public surface: `dev-cycle.sh --git-exec-baseline Q-NNN`, digest section `## 7c. Git exec state`, the `Q-NNN · git-exec-state-<16 hex>` heading, `ges_*` lib functions, `git_exec_snapshot`'s `tags` argument, and the skill text in `skills/dev-cycle/SKILL.md` step 0.4
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report.md` (Stage 1, 54 claims), plus one probe run of mine (below)

## Baseline Conventions

- **dev-cycle.sh modes.** Read-only `--check-*` modes take one or more arguments, print one line per argument of the form `<word> ARG` or `skip ARG: WHY`, and exit 0 when every argument got an answer (a skip counts as an answer). Bad usage goes to stderr with exit 1 (`"$CHECK needs at least one argument"`, `scripts/dev-cycle.sh:139`). Modes that read main's commit need a default branch found by name (`:231`).
- **Writer modes elsewhere.** `build-loop.sh` writer modes are verbs (`--merge`, `--start`, `--land-cycle`, `--free-worktrees`; usage at `scripts/build-loop.sh:889`). Refusals read `refuse ARG: WHY` (`:3230-3232`), or `refuse <object>: WHY` where the object is a fixed noun (`refuse registry:` in `scripts/lib/migrations.sh:122-135`, `refuse health-prep:`, `refuse state WHAT:` in build-loop.sh's header).
- **Answer-gated actions.** `build-loop.sh`'s `approval()` (`:1990-2010`) runs `check_answer` in its own shell, normalises an answers-file reading with `answer_word`, and maps each word to its own message: `open` → not answered, `drop`/`done` → "option 2/3", anything else → "not read as an option ([1], 1 or keep approve)". Every refusal of a file answer carries `(from PATH:LINE)`. The heading is pinned exactly, as `Q-NNN · merge-STEM-SHA12`.
- **Digest sections.** A section that could not run prints `**<Thing> was/were NOT checked** — WHY` (`scripts/dev-cycle.sh:448, 668, 773`). A sourced lib that fails its pre-check prints "lib/X.sh is missing beside this script, a symlink, or does not parse" (`:317`, the runtime-log lib).
- **Lib naming.** Each lib uses a short prefix for its functions (`mig_*`/`conv_*` in `scripts/lib/migrations.sh`; `_snap_*` in `cc-exit-scan.sh`). `dev-cycle-read.sh` is the shared reader and has no prefix.
- **Questions routes.** `you: fyi` is "A quick read to acknowledge, not decide. Answer `seen`" (`scripts/questions.sh:186`, and the global questions protocol).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--git-exec-baseline Q-NNN` | CLI mode | `--check-answer Q-NNN...`, `--merge … --approved Q-NNN`, `--land-cycle` | `scripts/dev-cycle.sh:8-14`, `scripts/build-loop.sh:889` | Minor: the only writing mode in dev-cycle.sh is named as a noun phrase. Writer modes elsewhere are verbs, and dev-cycle's other modes are `--check-*` reads (F5) |
| `baseline written: HASH` | output prefix | `merged BRIEF TIP TREE NEW`, `keep Q-NNN` | `scripts/build-loop.sh:3232` | Consistent enough: a new success word for a new action |
| `refuse baseline: WHY` | output prefix | `refuse registry: WHY`, `refuse health-prep: WHY`, `refuse BRIEF: WHY` | `scripts/lib/migrations.sh:122-135`, `scripts/build-loop.sh:3230` | Consistent: matches the `refuse <object>:` form |
| `declined: …`, `changed again: …` | output prefix | `skip ID: WHY`; approval's "does not approve this merge" | `scripts/lib/dev-cycle-read.sh:477-489`, `scripts/build-loop.sh:2001-2006` | New outcome words with no ID in the prefix. Acceptable, since the mode takes one ID. The skill matches the prefixes exactly |
| `## 7c. Git exec state` | digest section | `## 7b. Pending migrations`, `## 8. Skipped inputs` | `scripts/dev-cycle.sh` section printfs | Consistent |
| `**Git exec state was NOT checked** —` | digest line | `**Migrations were NOT checked** —`, `**Watched questions were NOT checked** —` | `scripts/dev-cycle.sh:448, 773` | Consistent |
| `Git exec state hash:` / `Entry heading: Q-NNN · git-exec-state-<16>` | digest lines | (first digest line that tells the cycle a heading to file) | none — searched `scripts/dev-cycle.sh` for `heading` output lines | New convention. Clear, and the test pins it (`git-exec-state.bats:66`) |
| `Q-NNN · git-exec-state-<16 hex>` | entry-heading grammar | `Q-NNN · merge-STEM-SHA12`, `merge-gate-STEM-SHA12` | `skills/dev-cycle/SKILL.md:914-916`, `scripts/build-loop.sh:1990` | Consistent in form (slug plus a pinned hex prefix, compared exactly). 16 digits rather than 12 because it is a sha256 prefix, not a git SHA (F6, Informational) |
| `ges_load`, `ges_snapshot`, `ges_hash`, `ges_base`, `ges_split`, `ges_list`, `ges_tail`, `ges_section`, `ges_recorded`, `ges_refuse`, `ges_decline`, `ges_baseline`, `ges_run`, `GES_*` | lib functions/vars | `mig_reset`, `mig`, `conv_check`, `MIG_*` | `scripts/lib/migrations.sh:50-133` | Consistent: a per-lib prefix, and the loaded-and-checked pattern (`ges_ok`) mirrors the migrations/runtime-log one |
| `git_exec_snapshot WS WS tags …` | positional mode word | `git_exec_snapshot WS WS config F …` (kind/path pairs) | `devcontainer-config/cc-exit-scan.sh` | Acceptable. A misspelt mode is refused, not read as launcher mode (`git-exec-state.bats:220-221`). A positional keyword among kind/path pairs is a new shape (Informational, not filed) |

## Findings

#### F1. A `seen` (or any prose) answer in an answers file to an open 7c entry gives a refusal that promises a close the cycle never makes

**Severity:** Inconsistent
**Location:** `scripts/lib/git-exec-state.sh:134-137`
**Move:** 4 (error consistency), 3 (consumer contract)
**Confidence:** High (probe run, below)
**Legibility-target:** for-author

**Evidence:**
```
    *)  # answer_word (the reader lib) is the one classifier of an answers file's " from PATH:LINE" suffix
      [[ "$(answer_word "$out" "$1")" == "$out" ]] && ges_refuse "--check-answer printed a line in no known shape for $1" \
        || ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch: an answers file answers it, and the cycle closes the entry first"
```
And the skill's rule for which file answers the cycle closes (`skills/dev-cycle/SKILL.md:1008-1013`):
```
its file and line. When OPTION is `keep`, `drop` or `done` and the ID goes on an `Applied:`
...
any other. An `unrecognized` answer (prose or a [4]), a `skip` and an entry that already holds an answer
line of its own (the gate refuses that close) stay open, and so does every
```

Every `OPTION Q-NNN from PATH:LINE` reading gets the same message, whatever OPTION is. My probe (the suite's helpers, an open entry, one answers file) printed:
```
CA[Q-001: seen]: unrecognized Q-001 from docs/human-author/answers-12-9-26.txt:1
BL[Q-001: seen]: refuse baseline: Q-001 is not marked ANSWERED in the questions files on the default branch: an answers file answers it, and the cycle closes the entry first
CA[Q-001: [2]]: drop Q-001 from docs/human-author/answers-12-9-26.txt:1
BL[Q-001: [2]]: refuse baseline: … (same line)
```
For `unrecognized … from`, step 7 leaves the entry open, so "the cycle closes the entry first" is never true. Each iteration prints the same `refuse baseline:` line, and the skill routes that to "one agent work item" (`SKILL.md:447`). That item can never be cleared, and nothing tells the owner their `seen` did not count. `seen` is the answer the `you: fyi` route teaches (F2), so this is the case most likely to come up. The corpus covers "open entry + file `[1]`" only (`git-exec-state.bats:203`), not open + file `seen` or `[2]`. The precedent, `approval()` (`scripts/build-loop.sh:1996-2006`), maps the word first and appends `(from PATH:LINE)`. A file `drop` reads "option 2 (from …)", and a file prose line reads "not read as an option ([1], 1 or keep approve) (from …)".

**Recommendation:** Branch on `answer_word`'s word, as `approval()` does. For `keep ID` from a file, keep the current "close it first" refusal. For `drop`/`done`/`unrecognized` from a file, print a `declined:` line naming PATH:LINE (this writes nothing, so it narrows nothing), or at least a refusal that says the answer is not an accept word and the entry stays open. Add open + file `seen` and open + file `[2]` to the corpus with a pinned outcome. In the skill, say what to do with a file `seen` on a 7c entry: tell the owner in the final message that `seen` does not accept, as the session `seen` line already does.

#### F2. The 7c entry is filed as `you: fyi`, a route whose documented answer `seen` is now a decline

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:446`
**Move:** 3 (consumer contract), 7 (asymmetry between the route's answer and the reader's accept words)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
None: file one `you: fyi` entry under that heading (Q-NNN the new ID), quoting the records and the hash line; its body tells the owner that `Q-NNN: [1]` or `Q-NNN: keep` accepts this state as the new baseline and that `seen` does not.
```
`scripts/questions.sh:186`:
```
    'A quick read to acknowledge, not decide. Answer `seen`; an agent records a batched answer one entry at a time.'
```
`scripts/lib/git-exec-state.sh:131`:
```
      ges_decline "$1's answer on the default branch reads ${out% "$1"} to --check-answer, not keep (only [1], 1 or keep accept; seen does not)"; return ;;
```

The owner reads the entry inside the questions file's `you: fyi` section, whose header tells them to answer `seen`. Only the entry body overrides that. A `seen` recorded in the entry reads `unrecognized`, which gives `declined:`. The skill (`:447`) routes `declined:` to "revert the change, or file the owner's explanation as a new entry", so an acknowledgement sends the cycle down the revert path. The research doc records this as a residual and as the owner's call (`research-2026-12-15-git-exec-state-answer-filter.md:37, 93, 114`; Q-434 [3]), so this is not a code defect to fix inside the unit. It is still the contract a consumer trips on. The route now carries option words with no options table. That is the global grammar's sign of a judgment entry ("Omit [the table] only when the question has no option space").

**Recommendation:** No code change in this unit. Escalate to the owner as one judgment: keep `you: fyi` with the body override, or re-route 7c entries to `you: judgment` with a two-row table, [1] accept and [2] revert (the "one-line skill change" the research doc names). Either way, the skill's `declined:` line should say how to handle a declined `seen`: the owner acknowledged rather than objected, so re-file with the accept words explained rather than revert.

#### F3. The lib comment says the rule "is build-loop.sh's approval()", but the two accept different sets (claim 33; escalation)

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:115-117`; `skills/dev-cycle/SKILL.md:447`
**Move:** 3 (documentation drift)
**Confidence:** High (fact-check claim 33, and the probe's `keep … from` line)
**Legibility-target:** for-author

**Evidence:**
```
# check_answer on the same commit printed "keep ID" for that entry (git-exec-state.bats runs both over one corpus). It is
# build-loop.sh's approval(): check_answer's printed line compared whole, and the entry's heading (ANSWER_HEADING) pinning
# the answer to one state, as a merge entry's pins a tip: "ID · git-exec-state-" and the hash's first 16 digits. This lib
```
```
The baseline mode is a filter on the answer reader: it writes only when `--check-answer` prints `keep Q-NNN` for the entry and its heading names the current hash (`--approved`'s check, with the state's hash where a merge entry has the tip).
```
`approval()` (`scripts/build-loop.sh:1997`) runs `r="$(answer_word "$raw" "$1")"` before its `case`, so `keep Q-NNN from PATH:LINE` on an open entry approves a merge. `ges_baseline` refuses it (probe: `BL[Q-001: [1]]: refuse baseline: …`).

**Escalation answer (routed to api-consistency-reviewer).** Keeping the rule narrower is right, and a consumer is unlikely to trip on the difference itself. The skill already tells the cycle, two sentences later, to close a file `keep` with `--file-answered` and run the baseline mode at the next iteration. The `refuse baseline:` line names the cause, and nothing is written in error. The stated intent ("may narrow check_answer, never widen") favours the narrow side. The cost to the consumer is one extra iteration, which is acceptable for a write that changes what the digest trusts. What a consumer would trip on is the wording. A reader of the comment or of "(`--approved`'s check …)" would expect a file `[1]` to accept straight away, as it does for a merge, and would read the refusal as a bug. F1's message problem adds to this.

**Recommendation:** Comment: "It is build-loop.sh's approval() without its answers-file acceptance: check_answer's printed line compared whole (an open entry answered in a file refuses until the cycle closes it), and the entry's heading…". Skill: "(`--approved`'s check without its answers-file acceptance, with the state's hash where a merge entry has the tip)". The research docs' "approval()'s pattern" lines (`research-2026-12-07…:241`, `research-2026-12-15…:17, 31`) need the same qualifier.

#### F4. The skill's OPEN branch says "wait", but the next paragraph has the cycle act on an open entry

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:446-447`
**Move:** 3 (consumer contract: skill text as the API doc)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
ANSWERED on main: run `dev-cycle.sh --git-exec-baseline Q-NNN` with its ID through d6 from WT (one answer line, exit 0). OPEN: wait for its answer.
```
```
When `--check-answer` reads the open entry from an answers file (`keep Q-NNN from PATH:LINE`), close it as step 7 closes a file answer (under the same image guard) and land it with `--file-answered`; the baseline mode refuses an open entry, so it runs at the next iteration.
```
An agent following the three-way branch (ANSWERED / OPEN / None) stops at "wait" and has no reason to run `--check-answer` on the open entry. The file-answer case only works because step 7's generic loop also closes it. The 7c text reads as if the 7c branch handles it.

**Recommendation:** Make the OPEN branch read "OPEN: run `--check-answer Q-NNN`. On `keep Q-NNN from PATH:LINE`, close it as below. On any other file reading, name it in the final message (see F1). Otherwise wait for its answer."

#### F5. `--git-exec-baseline` names the only writing mode of dev-cycle.sh as a noun, among `--check-*` reads

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:15, 146-147`
**Move:** 2 (naming against the grain)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: writer modes are verbs (`--merge`, `--start`, `--land-cycle`, `--free-worktrees`) used in `scripts/build-loop.sh:889`. Read modes of this script are `--check-*` used in `scripts/dev-cycle.sh:8-14`.

**Evidence:**
```
#        scripts/dev-cycle.sh --git-exec-baseline Q-NNN
```
```
#   --git-exec-baseline  write section 7c's baseline (lib/git-exec-state.sh; its only write) when --check-answer's reading of Q-NNN is
```
In the usage list it sits beside six `--check-*` modes and reads like a seventh, one that prints the baseline. Only the header prose and the changed "Read-only but for --git-exec-baseline" line say that it writes. The script was read-only before this change, so a d6 or allowlist reader that treats dev-cycle.sh as read-only would be wrong. The header does say so.

**Recommendation:** Optional. A verb form (`--write-git-exec-baseline` or `--accept-git-exec-state`) would make the write visible in the usage line. If the name stays, the usage line could carry a marker, as the header's Read-only sentence now does. This is low cost now and costly once the skill text and the owner's habit settle on the name.

#### F6. The heading pins 16 hex digits where the sibling `merge-STEM-SHA12` pins 12

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:83, 139`
**Move:** 2
**Confidence:** High
**Legibility-target:** for-author

Precedent: `merge-STEM-SHA12` (12 hex digits of the tip) used in `skills/dev-cycle/SKILL.md:914` and `scripts/build-loop.sh:1993`.

**Evidence:**
```
ges_tail() { echo; echo "$GES_HASHLINE $1"; [[ -z "$2" ]] || echo "Entry heading: Q-NNN · $GES_SLUG${1:0:16}"; }
```
The difference is justified: the value is a sha256 of a snapshot, not a git object ID, and the digest prints the exact heading, so nobody has to count digits. The skill says "16 digits" in both places it states the heading, so it agrees. Noted only so the width is a deliberate convention for any later `*-<hash>` entry slug.

**Recommendation:** None required. If another hash-pinned entry type comes along, write down the width rule (git SHA: 12, sha256 state: 16) in one place.

#### F7. Decline wording lists the accept words more narrowly than the reader accepts

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:131`
**Move:** 4
**Confidence:** High (fact-check, `git-exec-state.sh:131` row)
**Legibility-target:** for-author

Precedent: `([1], 1 or keep approve)` used in `scripts/build-loop.sh:2006`.

**Evidence:**
```
      ges_decline "$1's answer on the default branch reads ${out% "$1"} to --check-answer, not keep (only [1], 1 or keep accept; seen does not)"; return ;;
```
This matches the precedent's list word for word, with "only" added. The fact-check notes that `- Q-001: Keep.` and `**Answer:** [1]` also accept. "only" makes the narrower list a claim of completeness, which the precedent does not make.

**Recommendation:** Drop "only", or say "[1], 1 or keep (by the cycle's option rule)".

## What Looks Good

- **Outcome prefixes match the skill word for word.** The header (`dev-cycle.sh:93`), the lib comment (`:121-123`), the printed strings and the skill (`SKILL.md:446-447`) all use `baseline written:`, `declined:`, `changed again:` and `refuse baseline:`. The tests pin each prefix (`git-exec-state.bats:57, 67, 225-236`).
- **Exit codes follow dev-cycle.sh's check-mode contract.** Exit 0 with one answer line, including refusals ("a skip is an answer"). Bad usage goes to stderr with exit 1, and the header documents both. Faults inside `ges_run` keep the `refuse baseline:` prefix (`:150`), so a consumer matching on prefixes never sees an unprefixed line.
- **`refuse baseline:`** follows the `refuse <object>:` form of `refuse registry:` (`migrations.sh`). The lib pre-check message is the same as the runtime-log lib's.
- **The digest's NOT-checked line** follows the bold "**X was NOT checked** —" form of its sibling sections. A missing baseline after a recorded hash prints `changed:`, as a real change does, and ends with the `Entry heading:` line, so the skill's rule "on changed or no baseline" covers both cases.
- **The heading check is exact** (`=~ ^"$1 · $GES_SLUG"([0123456789abcdef]{16})$`), the same strict whole-string comparison approval() makes. It is case-sensitive, so `Git-exec-state-` is refused (tested).
- **`git_exec_snapshot`'s `tags` mode** is additive (untagged output is unchanged, tested at `git-exec-state.bats:213-219`). A misspelt mode word fails loudly.
- **GATE_CODE grows in all three places it is copied** (the lib, build-loop.sh's header, the skill's PATHS and regex lines), and the check counts are updated with it (nine to eleven).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Open entry + file `seen`/`[2]`: refusal promises a close that never happens | Inconsistent | `scripts/lib/git-exec-state.sh:134-137` | High |
| F2 | `you: fyi` route teaches `seen`, which now declines (owner's call) | Inconsistent | `skills/dev-cycle/SKILL.md:446` | High |
| F3 | "It is approval()" overstates; narrower is right, wording should say so | Minor | `scripts/lib/git-exec-state.sh:115-117`, `SKILL.md:447` | High |
| F4 | Skill's OPEN branch says wait; next paragraph acts on open entries | Minor | `skills/dev-cycle/SKILL.md:446-447` | Medium |
| F5 | Writer mode named as a noun among `--check-*` reads | Minor | `scripts/dev-cycle.sh:15, 146-147` | Medium |
| F6 | 16-digit pin vs merge's 12 (justified) | Informational | `scripts/lib/git-exec-state.sh:83, 139` | High |
| F7 | "only [1], 1 or keep" claims more completeness than the precedent | Informational | `scripts/lib/git-exec-state.sh:131` | High |

## Overall Assessment

The new surface is mostly consistent with the repo's conventions. The output prefixes, exit codes, NOT-checked wording, lib prefix, load pre-check and heading-pin pattern all follow existing siblings. The code, header and skill agree on the four outcome prefixes word for word. The issues are contract-level, not naming. F1 is a real consumer trip: an answers-file `seen` or `[2]` on an open 7c entry gives a refusal that says the cycle will close the entry, the cycle's own step 7 never closes it, and the skill turns the recurring line into an agent work item that cannot be cleared. It is fixable in place by branching on `answer_word`'s word, as `approval()` does. F2 is the same mismatch at the route level, and it is the owner's decision. F3 answers the escalation: keep the narrower rule, and fix the "it is approval()" wording in the comment, the skill and the research docs. F4 to F7 are small edits to wording.

## Probe record

Scratch: `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p1-api/probe/probe.bats`. It holds the suite's setup and helpers (lines 1-43, `DC` pinned to the worktree) and one test that files Q-001 OPEN, writes one answers file (`Q-001: seen`, `[2]`, `[1]`), then prints `--check-answer` and `--git-exec-baseline`. It ran under `timeout 300` and exited with its test passing. It started no background processes, and the worktree was not touched.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/api-consistency-review-2026-12-15-git-exec-state-answer-filter-p1.md, structured per the api-consistency-reviewer skill.
- Answered: yes
- Out of scope: Whether text next to an accept word should count (security-reviewer's escalation). The research docs' stale counts (the fact-check covers them). The scan's internals beyond its `tags` argument.
- Escalate: F2 (the route for 7c entries, `you: fyi` vs `you: judgment`) is an owner judgment. F1 is the actionable fix for this loop's next round.
- Decisions I made: Treated the skill text as the consumer-facing API doc. Wrote a scratch copy of the suite's helpers to probe the open-entry and answers-file case that the corpus does not cover. Rated F2 Inconsistent even though it is a recorded residual, because the skill told me to judge residuals on their merits.
