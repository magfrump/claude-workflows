Commit: 1681d9e4

# API Consistency Review — feat/git-exec-state-c2, final confirming pass (dispatch 3)

**Scope:** `git diff e9e38cce...HEAD` (full branch, docs/reviews/ excluded); surfaces: `dev-cycle.sh --git-exec-baseline` outcome words and their documented split (lib comments, `dev-cycle.sh` help, `skills/dev-cycle/SKILL.md` section 7c lines, research doc section 6), `git_exec_snapshot`'s tags mode, the section 7c digest output.
**Date:** 2026-12-09
**Based on:** Stage 1 merged code-fact-check summary (k=3; `docs/reviews/code-fact-check-report-2026-12-09-git-exec-state-c2-d3-r{1,2,3}.md`) in the review's shared.md. Behaviour that Stage 1 verified is not re-verified here.

## Baseline Conventions

- **Refusal lines:** a script mode that cannot act prints one stdout line `refuse <noun>: WHY` and the caller reads its prefix: `refuse d6:` (`scripts/d6.sh:39`), `refuse registry:` / `refuse <conv>:` (`scripts/lib/migrations.sh:122-142`), `refuse main-log:`, `refuse worktree-base:`, `refuse state` (`skills/dev-cycle/SKILL.md:46,407,977`).
- **Check-mode answers:** one line per argument, a leading word then the subject: `ok PATH ...`, `skip ID: WHY`, `keep|drop|done|open|unrecognized Q-NNN` (`scripts/lib/dev-cycle-read.sh:477-516`, `check_answer` table). Every outcome word is defined in the `dev-cycle.sh` header help (`--check-answer`, `scripts/dev-cycle.sh:60-89`).
- **Digest sections:** `## <n><letter>. Title` headings; a section that could not run prints a bold `**<Thing> was/were NOT checked** — WHY` line (`scripts/dev-cycle.sh:415,447,667,772`).
- **Option vocabulary:** answers are read by one option rule (`OPTION_AWK`): `[1]`/`keep`, `[2]`/`drop`, `done`, else `unrecognized` (S3: one rule for what an answer means).
- **Snapshot API:** `git_exec_snapshot <ws> [<logical ws>]`, launcher callers pass one or two positional args (`test/cc-isolated-functions.bats:1638-1680`); failures go through `_snap_fail` to stderr, return 1.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--git-exec-baseline Q-NNN` | CLI flag | `--check-answer Q-NNN...`, `--check-brief`, `--check-branch` | `scripts/dev-cycle.sh:12-14,60-95` | Consistent in shape (long flag, Q-NNN arg, needs a default branch by name); the one write mode among `--check-*` read modes, and its name says so (no `--check-` prefix). |
| `refuse baseline: WHY` | outcome line | `refuse d6: WHY`, `refuse registry: WHY`, `refuse main-log:` | `scripts/d6.sh:39`, `scripts/lib/migrations.sh:122-142` | Consistent — `refuse <noun>:` shape. |
| `declined: ...` | outcome line | `refuse <noun>:`, `skip ID: WHY`; no "declined" word anywhere in scripts/ | none — searched `scripts/`, `skills/dev-cycle/` for `declined` | New category (no subject noun, unlike `refuse baseline:`); see Finding 4. |
| `changed again: ...` | outcome line | section 7c's own `changed:` / `unchanged:` / `no baseline:` | `scripts/lib/git-exec-state.sh:87,98,101` | Consistent with the section's own words; SKILL routes it distinctly. |
| `baseline written: HASH` | outcome line | `ok PATH ...` | `scripts/lib/dev-cycle-read.sh:487,516` | Acceptable — success word differs from `ok`, but the mode is a write, and `--git-exec-baseline` has no per-argument loop. |
| `## 7c. Git exec state` | digest heading | `## 7b. Pending migrations`, `## 8. Skipped inputs` | `scripts/dev-cycle.sh:766`, `test/scripts/dev-cycle.bats:45` | Consistent. |
| `**Git exec state was NOT checked** —` | digest line | `**Migrations were NOT checked** —`, `**Watched questions were NOT checked** —` | `scripts/dev-cycle.sh:447,772` | Consistent. |
| `Git exec state hash: <64 hex>` | record line | `Main at:` record lines | `skills/dev-cycle/SKILL.md:448` | Consistent (label: value). |
| `tags` (3rd positional of `git_exec_snapshot`) | function mode | `<ws> [<logical ws>]` | `devcontainer-config/cc-exit-scan.sh:988-1003` | First mode word; see Finding 5. |
| `ges_*` functions, `GES_*` vars | lib-private names | `MIG_*`/`mig` in migrations.sh, `ANS_*`/`answers_index` in dev-cycle-read.sh | `scripts/lib/migrations.sh`, `scripts/lib/dev-cycle-read.sh` | Consistent — per-lib upper-case prefix. |

## Findings

#### 1. `declined:` printed for an entry not marked ANSWERED (the documented split says `refuse`), and the skill then tells the agent to revert

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:165-188`
**Move:** 3 (consumer contract), 4 (error consistency)
**Confidence:** Medium (path read in full; the outcome itself is Stage 1 r2's "mostly accurate" verdict, not re-run here)
**Legibility-target:** the owner and the cycle agent reading a `declined:` line

Evidence:
```
# One line, exit 0: written, changed again, declined (an answer other than those: revert or explain), or refuse (a fault,
# or an entry not ready).
```
```
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
```
```
    [[ -z "$l" ]] || { ges_decline "$1's answer at $l, not seen, [1] or keep"; return; }
  done
  [[ "$w" != open && -n "$w" ]] || { ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return; }
```
SKILL.md:447: `a `refuse baseline:` or `declined:` line is one agent work item unless one names that entry (for `declined:`: revert the change, or file the explanation as a new `you: fyi` entry carrying the hash line).`

check_answer's row 17 (two answers-file lines disagreeing) can be reached with the entry still OPEN, and the case passes it on. The per-file loop then declines on any non-keep answer-like line in the entry before the `w != open` test can refuse. The lib's own split puts "an entry not ready" under refuse; the consumer (SKILL 7c) maps `declined:` to "revert the change", so an agent can be told to revert a change the owner has not finished answering. It fails closed either way (no baseline is written), so the effect is routing, not safety.

**Recommendation:** Move the `w`/open test (or an OPEN check from `check_answer`'s heading) ahead of the per-line decline, so an OPEN entry always prints `refuse baseline: ... not marked ANSWERED`; or widen the lib comment to say an objection in an OPEN entry also declines.

#### 2. `--git-exec-baseline` help lists the four outcome words without what they mean, unlike `--check-answer`'s help

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:91-92`
**Move:** 3 (documentation drift), 2 (naming against the grain)
**Confidence:** High
**Legibility-target:** a reader of `dev-cycle.sh --help` (the cycle agent and the owner at release review)

Precedent: every outcome word defined in the mode's help, used in `scripts/dev-cycle.sh:60-89` (`--check-answer`: "keep, drop, done, open (not marked ANSWERED yet) or unrecognized (...)"; "skip Q-NNN: <reason> when ...")

Evidence:
```
#   --git-exec-baseline  write section 7c's baseline (lib/git-exec-state.sh; its only write) once Q-NNN is ANSWERED seen, [1] or keep on the
#             default branch with the current hash. One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." or "refuse baseline: WHY".
```

The help gives the acceptance condition as the entry's answer only; since dispatch 3 every answer-like line in the entry and every answers-file line on main that answers or names the ID must also read keep, and the split that a consumer acts on (declined = an objection, revert or explain; refuse = a fault or an entry not ready) lives only in the lib comment (`git-exec-state.sh:165-166`), the research doc (:31) and, as actions, SKILL.md:447. A help reader cannot tell `declined:` from `refuse baseline:`.

**Recommendation:** Add one clause per word to the help, e.g. "declined: an answer line in the entry or the owner's answers files that is not seen, [1] or keep (revert or explain); refuse baseline: a fault, or the entry is not ready", and "every answer line" to the acceptance sentence.

#### 3. Cross-reference (counted in Stage 1, not re-counted): the documented "any other answer declines" contract has a shape that writes the baseline

**Severity:** Informational here (Stage 1: Incorrect, executed by r1-r3)
**Location:** `scripts/lib/git-exec-state.sh:110-123`; `docs/working/research-2026-12-07-git-exec-state-c2.md:31,121`
**Move:** 3 (consumer contract)
**Confidence:** High (Stage 1)
**Legibility-target:** the orchestrator's rubric (dedup against the fact-check row)

Evidence:
```
# first colon read by option(), GES_SEEN_OPT's). A shape this parses worse than ANSWER_AWK reads unrecognized: it can only decline.
```
```
  else if (tolower(l) ~ /^\*\*answer(:|ed| \()/) print "A\t" NR "\t" option(index(l, ":") ? substr(l, index(l, ":") + 1) : "") }'
```

From the outcome-word angle: the help, SKILL and research doc all promise that an answer other than seen/[1]/keep yields `declined:`; Stage 1 shows a second `**Answer:keep:** [2]`-shaped line yields `baseline written:`. The surface contract is right; the reader is not. Same for the header's omitted `ANS_WHY` (`git-exec-state.sh:8-10` vs `:148`): a dependency-list drift already in Stage 1.

**Recommendation:** As Stage 1/security propose (read the label's text after `:**` when present, as ANSWER_AWK); no surface change needed.

#### 4. `declined:` has no subject noun, unlike the codebase's `refuse <noun>:` lines

**Severity:** Informational (downgraded from Minor: no precedent for a decline outcome)
**Location:** `scripts/lib/git-exec-state.sh:167-168`
**Move:** 2
**Confidence:** Medium
**Legibility-target:** an agent grepping a cycle log or record for which mode produced a line

No existing precedent in `scripts/` and `skills/dev-cycle/` (searched `rg -n declined` and `rg -n '"(refuse|refused|declined|skip|ok|written)[ :]' scripts/`)

Evidence:
```
ges_refuse() { echo "refuse baseline: $1"; }
ges_decline() { echo "declined: $1, so the state is not accepted; revert or explain the change"; }
```

Every other outcome line in the tree names its subject (`refuse d6:`, `refuse registry:`, `skip Q-NNN:`). `declined:` is the first decline word and is the only `--git-exec-baseline` outcome a log reader cannot attribute without context; the body does name the Q-ID, so the cost is small. This is a convention being set, which is the point of reporting it.

**Recommendation:** Optional: `declined baseline: ...` (pairs with `refuse baseline:`), updating the help, SKILL.md:447, the research doc and the bats prefixes together; or keep it and accept the convention deliberately.

#### 5. `git_exec_snapshot`'s extra files exist only in tags mode

**Severity:** Informational (downgraded from Minor: first mode argument of this function)
**Location:** `devcontainer-config/cc-exit-scan.sh:988-1003`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** the next caller of the exit scan (host launcher maintainer)

No existing precedent in `devcontainer-config/cc-exit-scan.sh` (no other function of the scan takes a mode word; callers in `test/cc-isolated-functions.bats` and `scripts/lib/git-exec-state.sh:64` searched)

Evidence:
```
# git_exec_snapshot <ws> [<logical ws>] [tags [config|attributes <file>]...]:
```
```
  [ "${3:-}" != tags ] || _snap_tagon=1
  [ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' "$3"; return 1; }
```

Two orthogonal features (record tags; extra config/attributes files) share one positional switch, and tags mode needs `<logical ws>` spelled out. It is documented in the signature, fails closed on a misspelt mode (tested, `git-exec-state.bats:174`), and the launcher is unchanged, so no consumer breaks. Noted only so a future caller wanting extra files without tags knows it is a deliberate coupling.

**Recommendation:** None required; if a second mode ever appears, split the extras from the mode word.

#### 6. SKILL 7c says "one answer line" for the baseline mode's output

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:446`
**Move:** 2 (term collision)
**Confidence:** High
**Legibility-target:** the cycle agent following step 0.4 section 7c

Precedent: "answer line" means an owner's answer line in an entry, used in `scripts/lib/git-exec-state.sh:110-112,160-162` and `scripts/dev-cycle.sh:64-65`

Evidence:
```
run `dev-cycle.sh --git-exec-baseline Q-NNN` with that ID through d6 from WT (one answer line, exit 0).
```

Within the same paragraph and lib, "answer line" is the owner's answer in the entry; here it means the mode's single output line, which `dev-cycle.sh`'s help calls "One line". Low cost, but the two readings sit next to each other.

**Recommendation:** "(one output line, exit 0)".

## What Looks Good

- `refuse baseline:` follows the `refuse <noun>:` family; refusals stay on stdout with exit 0, matching `--check-*`'s "a skip is an answer, not an error", and the help's Exit section says so.
- The A14 split is otherwise consistent across all four documents: help (:92), lib (:165-168), research doc (:31) and SKILL (:447) agree on the four words and their routing; the bats pins the prefixes (`git-exec-state.bats:122-158`).
- `ges_run`'s death path prints the mode's own prefix (`refuse baseline: the state was NOT checked: ...` vs the digest's `**Git exec state was NOT checked** —`), so each consumer sees only its own words.
- Section 7c's heading, NOT-checked line, and `Git exec state hash:` line match the digest's existing shapes; the bats heading list was extended.
- `--git-exec-baseline` joins the default-branch-by-name gate and the help's list in every place the other `--check-*` modes appear; GATE_CODE's three copies (lib, build-loop header, SKILL) and the paste's 11 counts were updated together (Stage 1 verified).
- `[2]` reads as `drop` in `declined:` text: the shared option rule's vocabulary, as `check_answer` prints it (S3).
- tags mode is additive: launcher mode records are unchanged (tested: tag mode untagged equals launcher mode).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | OPEN entry with a non-keep answer line prints `declined:` (SKILL: revert) instead of the documented "not ready" `refuse` | Minor | `scripts/lib/git-exec-state.sh:165-188` | Medium |
| 2 | Help lists outcome words without meanings; acceptance sentence omits every-line/answers-file rule | Minor | `scripts/dev-cycle.sh:91-92` | High |
| 3 | Cross-ref Stage 1: `**Answer:x:**` second line writes the baseline despite "declines" contract; header omits ANS_WHY | Informational (Stage 1 owns) | `scripts/lib/git-exec-state.sh:110-123,8-10` | High |
| 4 | `declined:` lacks a subject noun (`refuse baseline:` has one) | Informational | `scripts/lib/git-exec-state.sh:167-168` | Medium |
| 5 | Extra files coupled to tags mode | Informational | `devcontainer-config/cc-exit-scan.sh:988-1003` | High |
| 6 | "one answer line" means the output line in SKILL 7c | Informational | `skills/dev-cycle/SKILL.md:446` | High |

## Overall Assessment

The branch's public surface is consistent with the repo's conventions: the new flag, the `refuse baseline:` line, the digest heading and NOT-checked line, and the gate-code lists all follow established shapes, and no existing consumer breaks (tags mode is additive and opt-in; launcher callers are unchanged). The dispatch-3 outcome split (A14) is carried consistently through help, lib, research doc, SKILL and tests, with one routing edge (Finding 1: an OPEN entry that carries an objection reads `declined:`, which the skill maps to "revert") and a help text that names the words without their meaning (Finding 2). Both are fixable in place in a few lines; neither lets a baseline through. The one contract break on this surface, a bold-label shape that writes the baseline, is Stage 1's and is only cross-referenced here.

## Goal-Alignment Note

The PR's goal is that `--git-exec-baseline` writes a baseline only on an unambiguous owner acceptance, and that its outcome words tell the cycle agent what to do (declined: revert or explain; refuse: fix a fault or wait). On the API surface that goal is met except: (a) Stage 1's bold-label shape, where the code contradicts the "anything but keep declines" contract that every document states (the merge-relevant item, owned by fact-check/security); (b) Finding 1, where the words' routing contradicts the lib's own split for an OPEN entry, which steers an agent toward reverting before the owner has answered. Findings 2, 4-6 are legibility only. No finding here is breaking.
