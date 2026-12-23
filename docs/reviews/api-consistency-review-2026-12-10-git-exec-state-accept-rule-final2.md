Commit: 35f2a398

# API Consistency Review — feat/git-exec-state-accept-rule (final confirming pass 2)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 35f2a398; focus on b1ac2e78's skill 7c file-answer route, the `reads_ok` rename, and the Status contract
**Date:** 2026-12-10
**Based on:** code-fact-check-report-2026-12-10-git-exec-state-accept-rule-final2-r{1,2,3}.md (k=3, via the pass's shared brief)

## Baseline Conventions

- **dev-cycle.sh modes** (`scripts/dev-cycle.sh:8-15`): `--check-*` modes take one or more IDs/paths, print one answer line per argument, exit 0 when every argument was answered (a skip or refusal is an answer), exit 1 only for bad usage or a missing default branch. `--git-exec-baseline Q-NNN` follows this: one ID, one line, exit 0 for every outcome including refusals, exit 1 for usage/no default branch.
- **Refusal wording**: `refuse <what>: WHY` (build-loop.sh `refuse HEAD:`, `refuse docs/working/F:`; the release paste's `release refused:`). The new `refuse baseline:` and `declined:` lines fit.
- **Lib naming**: each sourced lib prefixes its shell functions (`mig_*` in `scripts/lib/migrations.sh`); reader-lib awk programs are `NAME_AWK` strings (`ANSWER_AWK`, `OPTION_AWK`, `FENCE_AWK`) whose inner awk functions are unprefixed (`option`, `heading`, `fence`).
- **Answer grammar**: two readers exist for an owner's answer line. `check_answer`/`OPTION_AWK` read `1`, `keep`, `[1]` followed by `.,;:!)*` or a blank and a dash as keep (`skills/dev-cycle/SKILL.md:995`); the new `reads_ok` reads only the exact words `seen`, `[1]`, `keep` after optional `- ` / `ID:` and before an optional `(from docs/human-author/answers-...:N)` (`scripts/lib/git-exec-state.sh:116-118`). The narrower one is deliberate (research-2026-12-07 section 8, "What reads ok").
- **File-answer close**: step 7 writes `Q-NNN: [N] (from PATH:LINE)`; `build-loop.sh --file-answered` (`file_cleared`, `scripts/build-loop.sh:3048-3063`) rebuilds that line from `check_answer` and compares byte for byte.
- **Status**: `check_answer` reads the entry's header Status from the first unfenced `**Needs:**` line (dev-cycle-read.sh's ANSWER_AWK).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--git-exec-baseline Q-NNN` | CLI flag | `--check-answer Q-NNN...`, `--check-brief`, `--check-fix` | `scripts/dev-cycle.sh:8-15` | Consistent — not `--check-*` because it writes; single ID matches its one write; exit contract matches |
| `refuse baseline:` / `declined:` / `changed again:` / `baseline written:` | output lines | `refuse HEAD:`, `refuse docs/working/F:`, `release refused:` | `scripts/build-loop.sh:2934,3060,3119-3121`, `skills/dev-cycle/SKILL.md:321` | Consistent |
| `ges_*` shell functions (`ges_entry`, `ges_at`, `ges_filed`, `ges_files`, `ges_baseline`, `ges_run`) | lib functions | `mig_reset`, `mig`, `conv_source` | `scripts/lib/migrations.sh:50-120` | Consistent — module prefix |
| `GES_OK_AWK`, `GES_ENTRY_AWK`, `GES_ADDED_AWK`, `GES_FILE_AWK` | awk program vars | `ANSWER_AWK`, `OPTION_AWK`, `FENCE_AWK` | `scripts/lib/dev-cycle-read.sh` | Consistent |
| `reads_ok` (awk fn, renamed from `ges_ok`) | awk function | `option`, `heading`, `fence` | `scripts/lib/dev-cycle-read.sh:304,1172,1189` | Consistent — unprefixed like reader-lib awk functions; no longer collides in name with dev-cycle.sh's shell `ges_ok` (lib loader); sits beside prefixed `ges_ids`/`ges_names` in one block (Informational 4) |
| `cw-git-exec-state` | file in common git dir | `cw-new`, `cw-devc-stage`, `cw-docker-err` | `devcontainer-config/install.sh:377,507,1400` | Consistent — `cw-` prefix |

## Findings

#### 1. The 7c file-answer route closes answers the baseline then declines

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:447` (route), `skills/dev-cycle/SKILL.md:995,1006-1011` (step 7's option rule and close), `scripts/lib/git-exec-state.sh:116-118,154-159`
**Move:** 7 (asymmetry), 3 (consumer contract)
**Confidence:** High

The 7c sentence added in b1ac2e78 says: when `--check-answer` reads the open entry from an answers file (`keep Q-NNN from PATH:LINE`), close it as step 7 does and land it with `--file-answered`. `check_answer` prints `keep` for `Q-001: 1`, `Q-001: keep.`, `Q-001: Keep - fine` (step 7's rule: `.,;:!)*` or a blank and a dash after the option). Step 7 then writes `Q-001: [1] (from PATH:LINE)`, which `reads_ok` accepts — but `GES_FILE_AWK` re-reads the source file line, and `reads_ok` rejects all three (probed: `Q-001: 1`, `Q-001: keep.`, `Q-001: Keep - fine` → not ok; `[1] (from docs/human-author/answers-…:4)` and `seen` → ok). So the cycle closes and lands an entry that the next `--git-exec-baseline` run declines with "revert or explain the change", although the owner accepted. Only a file line reading exactly `[1]` or `keep` takes the documented path end to end. The research doc and fact-check note the decline is consistent with the 7c sentence's own grammar sentence. But the route sentence is the one an agent acts on, and it is keyed to `check_answer`'s wider reading. The follow-up instruction ("one agent work item unless one names that entry (for `declined:`: revert the change…)") does not say what to do when the declining entry is one the cycle itself just closed from an owner's acceptance, and "unless one names that entry" has no clear antecedent.

**Recommendation:** In the 7c route, close a file answer only when its file line reads ok (exactly `[1]` or `keep`, optional `- `/`Q-NNN:`); otherwise leave it open and name it in the final message, as for a file `seen`. Alternatively, say plainly that a file `1`/`keep.` declines, and route that decline to a new `you: fyi` entry asking for the exact word, not to "revert". Either way, make the antecedent of "unless one names that entry" explicit.

#### 2. The Status contract is documented as the Needs line's end, but the code reads any recorded line

**Severity:** Inconsistent
**Location:** `scripts/lib/git-exec-state.sh:199,224-226,140-144`; `scripts/lib/dev-cycle-read.sh:1163-1165`; `docs/working/research-2026-12-07-git-exec-state-c2.md:175`
**Move:** 3 (documentation drift), 7 (asymmetry with `check_answer`)
**Confidence:** High (behaviour executed by all three fact-check replicates)

Three places state one contract. Lib :199 ("entry ID is ANSWERED"), :224 ("the Status is read here too (end of the Needs line)") and research rule 1 ("the entry's Needs line ends `**Status:** ANSWERED`") say R1's fix reads the entry's own Status. The reader-lib comment (dev-cycle-read.sh:1164-1165) calls the new reads "narrower, so they refuse or decline more". The grep at :225 matches any `L` record, and `GES_ENTRY_AWK` emits `L` records for fenced lines too. `check_answer` reads the first unfenced Needs line. So the baseline mode's Status reader accepts more than `check_answer`'s, not less: an OPEN entry with a fenced Needs line ending ANSWERED, plus a row-17 conflict, writes the baseline (fact-check Incorrect finding). `GES_ADDED_AWK`'s ANSWERED→OPEN normalisation has the same breadth. A maintainer who keeps the three readers in step from the reader-lib comment would get the direction wrong.

**Recommendation:** Restrict both reads to the first unfenced `**Needs:**` line, for example with a distinct record type from `GES_ENTRY_AWK` (it already knows `f`), which makes "narrower" true. Then keep the four comments as they are. If the code stays, correct the reader-lib comment's "narrower" and the lib/research wording.

#### 3. "The owner accepts with `seen`" does not hold on the answers-file channel

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:447`; `docs/working/research-2026-12-07-git-exec-state-c2.md` section 8 Residuals (last bullet)
**Move:** 3 (consumer contract)
**Confidence:** Medium

The 7c sentence tells the filer that the owner accepts with `seen`. The same paragraph says a file `seen` reads `unrecognized`, stays open and is only named in the final message. A11's disposition says the owner never edits the questions files, so an answers file is the owner's usual channel. On that channel the advertised word leaves the entry open every iteration until someone transcribes it in a session. The residual is acknowledged in the research doc, but the user-facing advice in the skill still names `seen` first.

**Recommendation:** Have the 7c `you: fyi` entry say how to accept: `seen` in a session, `[1]` or `keep` in an answers file. Or extend step 7's file close to a file `seen` for 7c entries.

#### 4. `reads_ok` sits beside prefixed siblings in one awk block

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:116-120`
**Move:** 2 (naming)
**Confidence:** High

Precedent: unprefixed awk helper functions (`option`, `heading`, `fence`) used in `scripts/lib/dev-cycle-read.sh:304,1172,1189`

The A15 rename is complete: no `ges_ok` awk reference remains, and the shell `ges_ok` in `scripts/dev-cycle.sh:235,237,810` is the lib loader, a different thing. `reads_ok` matches the reader lib's unprefixed awk helpers. Its block-mates `ges_ids`/`ges_names` are prefixed, so the block mixes two styles. No collision with `FENCE_AWK`'s functions or variables was found.

**Recommendation:** None required. Optionally drop the `ges_` prefix from `ges_ids`/`ges_names`, or note in the comment why they keep it.

#### 5. A close line whose path holds `)` declines

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:117`; `scripts/lib/dev-cycle-read.sh:244`
**Move:** 7 (asymmetry)
**Confidence:** High (probed)

`isanswers` admits any `docs/human-author/answers-*` name. `reads_ok`'s close-suffix pattern `answers-[^)]*:N\)` does not strip `(from docs/human-author/answers-a)b.md:4)`, so a close that `--file-answered` lands byte for byte declines here. This fails closed and is unlikely in practice.

**Recommendation:** None needed. Note it if the answers-file naming rule is ever written down.

#### 6. Research doc pointer to a placeholder

**Severity:** Informational
**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:215`; `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:24-26`
**Move:** 3 (documentation drift)
**Confidence:** High (fact-check r2)

The Size line points review pass 1's fixes to the 12-09 doc's review record, whose Review section still reads "(Filled in by the review-fix loop below.)".

**Recommendation:** Fill the Review section, or point at the rubric `docs/reviews/code-review-rubric-2026-12-10-feat-git-exec-state-accept-rule.md`.

## What Looks Good

- `--git-exec-baseline` matches the check modes' exit contract (refusals exit 0, usage exits 1), its default-branch-by-name requirement, and the one-line output style. The usage header, the exit paragraph and the `main_by_name` guard were all updated together (`scripts/dev-cycle.sh:15,91-93,109-113,226-239`).
- GATE_CODE's extension to `cc-exit-scan.sh`/`cc-gitdir.sh` is mirrored in all four copies (reader lib, build-loop.sh header, skill step-0 PATHS and the merge-gate regex). The paste's check count moves from nine to eleven in both the code and the prose.
- The `(from PATH:LINE)` suffix that `reads_ok` strips is exactly what step 7 writes and `file_cleared` rebuilds, so a file `[1]`/`keep` close passes `--file-answered` and the baseline mode alike.
- `ges_baseline`'s two "not marked ANSWERED" refusals share one wording. `ges_run` maps a subshell death onto the mode's own `refuse baseline:` prefix, so every outcome stays one of the four documented line types.
- Coupling to `check_answer`'s rows 17 to 19 by wording is documented on both sides (dev-cycle-read.sh:1371-1372, lib :202-203).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | 7c file route closes answers (`1`, `keep.`) the baseline then declines | Inconsistent | `skills/dev-cycle/SKILL.md:447` | High |
| 2 | Status contract documented as the Needs line's end ("narrower"); code reads any line, fenced included | Inconsistent | `scripts/lib/git-exec-state.sh:224-226` | High |
| 3 | "owner accepts with `seen`" fails on the answers-file channel | Minor | `skills/dev-cycle/SKILL.md:447` | Medium |
| 4 | `reads_ok` beside prefixed `ges_ids`/`ges_names` | Informational | `scripts/lib/git-exec-state.sh:116-120` | High |
| 5 | Close line with `)` in the path declines | Informational | `scripts/lib/git-exec-state.sh:117` | High |
| 6 | Research size line points at a placeholder review record | Informational | `docs/working/research-2026-12-07-git-exec-state-c2.md:215` | High |

## Overall Assessment

The public surface (the new mode, its output lines, lib and awk naming, and GATE_CODE's copies) is consistent with the repo's conventions, and the A15 rename is clean. Two cross-surface contracts still disagree, both fixable in place. First, the skill's new 7c file route is keyed to `check_answer`'s wide option reading, while the baseline mode re-reads the file with the exact-word `reads_ok`. Owner acceptances such as `Q-NNN: 1` are closed and landed, then declined with "revert". Second, the Status contract is written in three places as the Needs line's end and "narrower", but the code reads any recorded line, which makes it broader than `check_answer` (the fact-check's Incorrect R1 finding, seen here as documentation drift). The consumer impact is on the cycle agent and the owner: wasted iterations and a misleading "revert" instruction (1), and a baseline written for an OPEN entry in a contrived shape (2).

## Goal-Alignment Note

The PR aims to replace a non-converging denylist with an allowlist that writes the baseline only on an unambiguous acknowledgement. The allowlist itself (`reads_ok`, added-lines diff, answers-file scan) does that and is consistently named. The gaps are at its seams with existing contracts. The skill's routing feeds it answers by a wider grammar than it accepts (finding 1, which fails closed but toward a wrong "revert" action), and its Status read is broader than the reader it claims to narrow (finding 2, which fails open in the R1 shape this pass set out to close). Fixing 2 in code and 1 in the skill sentence would make the branch match its stated goal.
