Commit: 0db1227d

# API Consistency Review: feat/git-exec-state-c2, final confirming pass 3

**Scope:** the whole branch, `git diff main...HEAD` (merge base e9e38cce), as saved at `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/final3.diff` (review reports excluded). Read whole.
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final3-r{1,2,3}.md` (k=3). The prior pass `docs/reviews/api-consistency-review-2026-12-08-git-exec-state-c2-final.md` and the rubric `docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md` were read as advisory input.

## Baseline Conventions

The baseline is unchanged from the previous pass. I re-checked it against `scripts/dev-cycle.sh` (header, argument loop, check-mode gate), `scripts/build-loop.sh` (`refuse worktrees:`, `refuse index:`), `scripts/lib/migrations.sh` (`refuse registry:`), `scripts/lib/dev-cycle-read.sh` (`check_answer`, `answers_index`, `realday`, `GATE_CODE`), `devcontainer-config/cc-exit-scan.sh` (header, `_snap_*` helpers, `git_exec_snapshot`) and `skills/dev-cycle/SKILL.md` steps 0.1 and 0.4.

- **CLI modes.** Flags are kebab-case `--long-flags`, and every mode is listed in the header's `Usage:` block. The header's `Exit:` paragraph names the modes that need a default branch.
- **Result lines.** A mode prints one result line per argument and exits 0 when every argument was answered. Bad usage exits 1.
- **Refusals and policy outcomes are different words.** `refuse <noun>: WHY` (stdout, `migrations.sh:122`, `build-loop.sh:2421`) means the tool could not decide: a fault, or an input that is not ready. A decision about the input gets its own word: `keep`, `drop` and `skip` in the check modes; `declined:` in this branch.
- **Digest sections.** Headings are `## <n><letter>. <Title>`. A lib that cannot run prints `**<Thing> was NOT checked** — WHY`.
- **Lib globals.** Each global is a prefix plus a role (`*_WHY`). A lib's header lists the reader-lib names it uses (its import contract).
- **Scan internals.** Helpers are `_snap_<verb>`. Record kinds are kebab-case. Every unreadable input goes through `_snap_fail`, and an unknown argument is refused, not ignored (`unknown extra file kind %s`).
- **Questions-file readers.** Each program is `FENCE_AWK` plus a body, so fenced content is never read.
- **GATE_CODE.** It is one regex. Its copies (the skill's PATHS line and merge-entry rule, the paste count, the `build-loop.sh` header and the bats literals) are pinned by tests.

## Name-Pattern Audit

None of the new public names are new since the last pass; 721552cc added only a refusal message. The table repeats the previous pass's rows, condensed, and adds the names introduced since pass 1 of dispatch 2.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--git-exec-baseline Q-NNN` | CLI flag | `--check-answer`, `--land-cycle`, `--free-worktrees` | `scripts/dev-cycle.sh:8-15`, `scripts/build-loop.sh` header | Acceptable (assessed in the previous pass: a noun-phrase name for a mode that writes, with a single argument; the header documents both) |
| `refuse baseline: WHY` | outcome word | `refuse registry:`, `refuse worktrees:`, `refuse index:` | `scripts/lib/migrations.sh:122`, `scripts/build-loop.sh:2421,2782` | Consistent shape. Its meaning does not match its documentation in one case (Finding 1). |
| `declined:`, `changed again:`, `baseline written:` | outcome words | `keep`, `drop`, `skip` | `scripts/dev-cycle.sh:21-90` | New category, listed in the header. `declined:` also covers a read fault (Finding 1). |
| `## 7c. Git exec state`, `**Git exec state was NOT checked** —` | digest section and line | `## 7b. Pending migrations`, `**Migrations were NOT checked** —` | `scripts/dev-cycle.sh` (section printfs) | Consistent |
| `Git exec state hash:` | record and entry line | `Main at:` | `docs/working/cycles/cycle-2026-12-07.md:5` | Consistent: a plain label with a colon. The skill now keeps it outside fences (A11 holds). |
| `entry-order` F kind | record kind | `gitdir-valid`, `root-repo`, `commondir-file` | `devcontainer-config/cc-exit-scan.sh` | Consistent |
| `tags` (third argument), `config`/`attributes <file>` extras | function parameters | `_snap_opt config`, `_snap_opt attributes` | `devcontainer-config/cc-exit-scan.sh:974-999` | Consistent. A misspelt mode is now refused (`unknown snapshot mode %s`), matching `unknown extra file kind %s`. C11 holds. |
| `_snap_add`, `_snap_once`, `_snap_extra` | private helpers | `_snap_opt`, `_snap_file`, `_snap_fail` | `devcontainer-config/cc-exit-scan.sh` | Consistent |
| `ges_section`, `ges_run`, `ges_baseline`, `ges_seen_files`, `ges_refuse` | lib functions | `rt_section`, `landings_section`, `mig_reset` | `scripts/lib/{runtime-log,landings,migrations}.sh` | Consistent |
| `GES_WHY`, `GES_NC`, `GES_SEEN_OPT`, `GES_SEEN_AWK`, `GES_ENTRY_AWK` | lib globals | `RT_WHY`, `FLOOR_WHY`, `OPTION_AWK`, `ANSWER_AWK` | `scripts/lib/dev-cycle-read.sh` | Consistent: the `*_AWK` suffix for awk programs and `*_WHY` for a reason |
| `cw-git-exec-state` | on-disk name | `cw-devc-stage.XXXXXX` | `devcontainer-config/install.sh:506` | Consistent `cw-` prefix |
| GATE_CODE `^devcontainer-config/cc-(exit-scan\|gitdir)\.sh$` | config regex | `^scripts/(build-loop\|d6\|dev-cycle\|questions)\.sh$` | `scripts/lib/dev-cycle-read.sh:1064` | Consistent. Every pinned copy matches: SKILL.md PATHS line and merge-entry rule, paste count 11 (cd + tip + 8 PATHS + installer), the `build-loop.sh:556` prose, and the bats literal. |

## Previous-pass fixes

- **A11 holds.** SKILL.md:446 now says "with the hash line on its own line outside any fence (the baseline mode reads no fenced line)". The lib's reader is still `"$FENCE_AWK$GES_ENTRY_AWK"` (`git-exec-state.sh:151`), so the skill and the reader agree. The reader matches the label anywhere in a line, so an inline-code span also works.
- **C11 holds.** `[ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' "$3"; return 1; }` (`cc-exit-scan.sh:1003`) refuses before anything is read. bats test 7 pins `tag` (misspelt). The launcher calls it with two arguments (`cc-exit-scan.sh:1341`).
- **A9 holds.** `realday "$o" || o=""` (`git-exec-state.sh:155`) comes before `ges_seen_files`. The fact-check (r1 E7) shows the bats case fails without it.
- **Consistency across the four descriptions.** These all agree on the flag, the one-line exit-0 contract, the four outcome words and the accept words (`seen`, `[1]`, `keep`): the `dev-cycle.sh` header (lines 15, 91-94, 106-113), the lib comments, SKILL.md 7c and the scan's tag-mode header block. They diverge on what the outcome words mean (Finding 1) and on the scan's top-of-file header (Finding 4).

## Findings

#### 1. Which outcome word an owner's objection gets depends on its form, and a read fault prints `declined:`

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:127-134`, `:139`, `:145-147`, `:156`; contract text at `docs/working/research-2026-12-07-git-exec-state-c2.md:31` and `skills/dev-cycle/SKILL.md:446`
**Move:** 4 (error consistency), 3 (consumer contract), 7 (asymmetry)
**Confidence:** High. The fact-check executed both refuse cases (r1 Claim 12 and 28, E6). The fault path is read statically.
**Legibility-target:** for-author

The lib documents a split: `declined` means "another answer" and `refuse` means "a fault or an entry not ready". The code does not follow that split in two places.

**(a) An objection in an answers file gets one of two words.** If the objection is an option (`[2]`, `drop`), `check_answer` reports a conflict and returns `skip`. `ges_baseline` turns that skip into `refuse baseline:`. If the objection is prose, it passes `check_answer` and reaches `ges_seen_files`, which prints `declined:`. Both are the owner saying no.

**(b) A read fault inside `ges_seen_files` prints `declined:`.** The fault is either `answers_index || return 1`, re-run there because `check_answer` ran inside `$(...)`, or a failed `git cat-file`. Either one returns 1 into the `declined` branch.

Neither case writes a baseline, so the mode still fails closed. The skill, however, routes by word. Only `declined:` comes with an action ("revert the change, or file the explanation…"). So a transient read fault tells the agent to revert a change the owner accepted. An option-form objection reaches the agent as a generic refusal with no direction.

**Evidence:**
- `git-exec-state.sh:139`: `# One line, exit 0: written, changed again, declined (another answer), or refuse (a fault or an entry not ready).`
- `:147`: `*) out="${out#"skip $1: "}"; ges_refuse "${out//$'\n'/ }"; return ;;`
- `:128`: `local row id p l d c x; answers_index || return 1`
- `:132`: `x="$(git cat-file blob "$MAIN_SHA:$p" | … )" || return 1`
- `:156`: `[[ "$w" == keep ]] && ges_seen_files "$1" "$o" || { echo "declined: $1's answer does not start seen, [1] or keep, …"; return; }`
- Fact-check r1 E6: entry `seen` plus `Q-001: [2]` in an answers file gives `refuse baseline: its entry in docs/working/questions.md reads unrecognized but docs/human-author/answers-a.txt:1 reads drop`.
- Research :31: "Anything else, `drop`, `[3]`, prose … prints `declined: ...`".

**Recommendation:** Make `ges_seen_files` return a distinct status (2) on a read fault, and have `ges_baseline` call `ges_refuse` for it. Then do one of two things: (i) turn `check_answer`'s option-conflict skip into `declined:`, or (ii) keep the code and correct the lib comment at :139 and research :31 to say "conflicting options refuse". With (ii), also add a skill clause for that refusal: "ask the owner which answer stands".

#### 2. A lib comment says `scan_std_worktrees`' layout test is "looser"; it is stricter

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:27` (added in 721552cc)
**Move:** 3 (documentation drift on the contract between two layout rules)
**Confidence:** High. This is fact-check r1 and r2 Claim 24, verdict Incorrect, executed in E8.
**Legibility-target:** for-author

Rubric C5 defers the fact that the two "standard worktree" rules differ, and this finding does not re-file that. The problem is that the comment states the direction of the difference wrongly. `scan_std_worktrees` requires three things that GES_PERL does not: the `.git` file must hold exactly `gitdir: P`, `P/gitdir` must point back to a working tree inside the checkout, and P must contain no symlink. GES_PERL drops an outside linked worktree that `scan_std_worktrees` reports (E8). A maintainer who trusts the comment could take the exit warning as the safe fallback, when it is in fact the narrower rule.

**Evidence:** `git-exec-state.sh:27`: `# The scan's scan_std_worktrees has its own, looser layout test (the exit warning's); the two are not shared.` Compare `cc-exit-scan.sh:1284`, `:1291-1295` and `:1305-1309` with `git-exec-state.sh:43`: `next if $odd || !$c || !$h || @d > 1;`.

**Recommendation:** Reword the comment as "its own layout test, stricter on the `.git` content, the back-pointer and links, and looser only on path bytes".

#### 3. The lib's import list omits `realday`

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:8-9`
**Move:** 3 (consumer contract: a lib's declared dependencies)
**Confidence:** High. This is fact-check r1 and r3, verdict Stale.
**Legibility-target:** for-author

Since 721552cc the lib calls `realday` (`:155`). The header's "uses …" list is how a maintainer of `dev-cycle-read.sh` finds out which names are load-bearing elsewhere, and `realday` is not in it. The list also leaves out `ANS_ROWS`, though `answers_index` implies it. A rename of `realday` would only be caught when the bats accept test failed.

**Evidence:** `:8-9`: `uses check_answer, OPTION_AWK, ANSWER_AWK, answers_index, main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh).` `:155`: `realday "$o" || o=""`.

**Recommendation:** Add `realday` and `ANS_ROWS` to the list.

#### 4. The scan's file header and two function comments do not describe the tag-mode consumer or the per-context dedupe

**Severity:** Informational
**Location:** `devcontainer-config/cc-exit-scan.sh:1-6`, `:443`, `:491-492`; the claim at `docs/working/research-2026-12-07-git-exec-state-c2.md:122` (the "For the dev cycle" bullet)
**Move:** 3 (documentation drift)
**Confidence:** High. This is fact-check r3 Claims 23 and the `_snap_url` and `_snap_walk_hits` claims, read statically.
**Legibility-target:** for-author

The file's own header is unchanged on this branch. It still says the file is "sourced by cc-isolated.sh … not run on its own" and that the bless hashes it "into host-tools.sha256, not the boundary manifest". The staged copy is now in `claude-home/` (the boundary manifest), and `scripts/lib/git-exec-state.sh` sources it. The second consumer is named only in the tag-mode block (`:180-182`). The research doc says "The scan's header now names the second consumer and the coupling", and rubric A8 says "the header half is done", so the top-of-file header partly contradicts both. Separately, `_snap_url` ("once each") and `_snap_walk_hits` ("once") are now once per context in tag mode, as the tag-mode block itself states (`:191-192`).

**Evidence:** `cc-exit-scan.sh:1-6`: `sourced by cc-isolated.sh from the directory it is installed in; not run on its own … so the bless hashes it into host-tools.sha256, not the boundary manifest`. `:443`: `queued for the insteadOf rules (_snap_match), once each.` `:491-492`: `walk each rewritten URL _snap_match found, like any remote, once;`.

**Recommendation:** Do this the next time the scan changes, since a scan change needs a host test. Add one header sentence: "also sourced, in tag mode, by scripts/lib/git-exec-state.sh from the image's staged copy (GATE_CODE)". Change "once" to "once per context (once in launcher mode)". Until then, narrow the research doc's sentence to "the tag-mode comment names it".

## What Looks Good

- The outcome surface is closed. Every path through `ges_baseline` and `ges_section` prints exactly one line and returns 0. `ges_run` turns a death into the same prefix (`refuse baseline: the state was NOT checked:`, or the NOT checked line). The missing-lib case in `dev-cycle.sh:237` uses the same `refuse baseline:` prefix.
- `git_exec_snapshot` now refuses an unknown mode word with the same `unknown … %s` shape as `_snap_extra`. Launcher mode is byte-identical (fact-check r1 to r3), so the host consumer is unaffected.
- The GATE_CODE copies are consistent everywhere and test-pinned, including the paste's 11-check count and the "eleven checks / PATHS' eight" prose.
- The `dev-cycle.sh` header updates every list that names the default-branch-needing modes (the usage list, the `Exit:` paragraph and the in-code gate comment), not just one of them.
- The skill's 7c lines now agree with the reader on fences (A11), and the fyi accept word (`seen`) matches `GES_SEEN_OPT`.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Outcome word for an owner objection depends on its form; a read fault prints `declined:` | Minor | `scripts/lib/git-exec-state.sh:127-134,139,147,156` | High |
| 2 | "looser" layout-test comment is the wrong direction | Minor | `scripts/lib/git-exec-state.sh:27` | High |
| 3 | Import list omits `realday` (and `ANS_ROWS`) | Minor | `scripts/lib/git-exec-state.sh:8-9` | High |
| 4 | Scan file header and "once" comments do not describe tag mode's consumer or per-context dedupe | Informational | `devcontainer-config/cc-exit-scan.sh:1-6,443,491-492` | High |

## Overall Assessment

The branch's public surface follows the repo's conventions: the flag and its header entries, the four outcome words, section 7c and its NOT checked line, `git_exec_snapshot`'s optional third argument and its misspelt-mode refusal, the skill's 7c lines, GATE_CODE and its pinned copies, and the install.sh staging. The previous pass's fixes (A9, A11, C11) hold. No finding is Breaking or Inconsistent. Finding 1 is the only one about behaviour: the `declined:`/`refuse` split routes two owner-objection forms and one fault path to the wrong skill action. No baseline is written on any of these paths, so the mode still fails closed. The rest is comment and doc drift, fixable in place. Nothing here should block the merge. Finding 1's comment-only fix (option ii) and Findings 2-3 are a few lines in the lib; Finding 4 can wait for the next scan change.

## Goal-Alignment Note

- **Success criterion (restated):** a markdown report saved to `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2/docs/reviews/api-consistency-review-2026-12-08-git-exec-state-c2-final3.md`, structured per the api-consistency-reviewer skill, with first line `Commit: 0db1227d`.
- **Answered:** yes. I covered every public surface named in the brief, checked the previous pass's fixes (A9, A11, C11), and compared the `dev-cycle.sh` header, lib comments, skill and scan header with each other.
- **Not re-filed:** the rubric's acknowledged or deferred items (A7, A8's decision-log row, A10, C5's two rules existing, C12's install.sh ERROR line, C14). Finding 2 is about the direction stated in a comment added after C5. Finding 4 notes that A8's "header half is done" is only partly true.
- **Out of scope:** behaviour on the host (the launcher on host git) and the built image's file modes. Both are research-doc host steps.
- **Decisions I made:** I rated Finding 1 Minor, not Inconsistent, because every path still writes no baseline and the skill files one agent work item for both words. Only the suggested action differs. I wrote no probes of my own: the fact-check's executed E6 and E8 cover the behaviour, and the fault path is plain from the code.
