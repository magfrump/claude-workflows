# API Consistency Review — fix/auto-send-back-skips-cap-gate (loop pass 2)

**Scope:** partial, `git diff 91cea010..2e41610f` (fix commit 2e41610f: `workflows/review-fix-loop.md` § Hard cap send-back paragraph and block, `test/skills/review-fix-discipline.bats`, the research doc). 91cea010 and pass 1's agent reports are context only.
**Date:** 2026-12-01
**Based on:** Stage-1 code fact-check (`docs/reviews/code-fact-check-report.md`, k=1) and its escalations (Claims 2b/8b, 26); pass 1's rubric rows A1-A5, C1-C10; pass 1's API report (advisory).
**Public surface:** the hard-cap contract as read by loops, pr-prep, code-review (rubric `Commit:` / `Loop closed at` lines) and dev-cycle step 7; the record lines a later reader greps (`Cap-exempt:`, `Size:`).

## Baseline Conventions

Read in full: `workflows/review-fix-loop.md` § Hard cap (3 iterations) through § Size re-check; `workflows/pr-prep.md` step 1a; `skills/code-review/SKILL.md` Step 1 (lines 95-132); `skills/dev-cycle/SKILL.md` step 7 Auto send-back (lines 807-825); `test/skills/review-fix-discipline.bats` (whole file); `test/hooks/hermetic-git.bash`; `test/lib/build-loop-fixtures.bash` `bl_setup`; `test/scripts/fixture-git-env.bats`; `test/skills/arithmetic-eval-format.bats` and `test/skills/mode1-equiv.bats` (the other suites that run a workflow/skill bash block); `guides/sandbox-tool-map.md`.

- **Runnable blocks.** Workflow blocks set their inputs inside the block with a comment: `BASE=main   # a stacked unit whose lower unit has not merged yet: …` (`workflows/pr-prep.md:89`). Prose then says how the variable is set ("`BASE` is set as in step 1a", § Size re-check). Code means `':(top)' ':(top,exclude)docs/'`. The default branch is the literal `main`. No other block in `workflows/` or `skills/` uses `sed` (`rg -n 'sed -n' workflows skills`); `guides/sandbox-tool-map.md:35,76` lists `sed` as removed from the allowlist.
- **Record lines.** Commit-body and trailer lines are `Capitalized-hyphenated: <value>`: `Size: <count> code lines against <BASE>` (review-fix-loop.md:72), `Live-verified: <sha>` / `Live-verified: no — <why…>` (`hooks/live-verify-gate.sh:17-18`), `Failure-pattern skip: <reason>` (pr-prep.md:72), `Failure-pattern grep: <matches…>` (research-plan-implement.md:151). The value is a sha, count or reason, never a constant.
- **Counter.** The counter is "reconciled against the branch's review artifacts (closed rubrics included)" (review-fix-loop.md:30). That sentence is unchanged by this range.
- **Rubric contract.** The loop's rubric is the latest-dated canonical `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`. A clean final pass adds `Loop closed at <reviewed HEAD sha>` under `Commit:`. A loop pass that finds it starts a new loop with full-branch scope, whatever the sha (SKILL.md:121-123).
- **Terms.** Elsewhere in review-fix-loop.md, "the gate" means the cap-exceeded decision gate. The dev cycle's own digests call `build-loop.sh`'s `--merge`/`--check` "the merge gate" (`docs/working/weekly/2026-11-13.md:54`, `2026-11-20.md:21,63`). Dev-cycle step 7 itself says "refused below" and "the gate".
- **Bats git fixtures.** Every suite that builds a repo unsets `$(git rev-parse --local-env-vars)` and pins `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` before its first git command (`test/hooks/hermetic-git.bash` `pin_hermetic_git`, `test/lib/build-loop-fixtures.bash:15-16`, `test/scripts/fixture-git-env.bats:13-14`). Identities are `t@example.invalid` via `GIT_AUTHOR_*`/`-c`. `test/scripts/fixture-git-env.bats` runs one case of each guarded suite under a victim `GIT_DIR`.
- **Block extraction in bats.** `test/skills/arithmetic-eval-format.bats:176` extracts the first ```` ```bash ```` fence under a heading and stops at the next `## ` (`m && /^## / { exit }`).
- **Suite style.** `setup()` names the files under test (`LOOP`, `PRPREP`, `SKILL`, `RUBRIC`). Cases are lowercase sentences that fail with `|| fail "<file> does not …"`.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Cap-exempt: <REVIEWED sha>, exit 0` | commit-body record line | `Size: <count> code lines against <BASE>`, `Live-verified: <sha>`, `Failure-pattern skip: <reason>` | `workflows/review-fix-loop.md:72`, `hooks/live-verify-gate.sh:17`, `workflows/pr-prep.md:72` | Consistent key; the constant `, exit 0` tail is new (F5) |
| "the merge gate" | term | "the gate" (= cap decision gate), "the merge gate" (dev-cycle digests) | `workflows/review-fix-loop.md:53,99`; `docs/working/weekly/2026-11-*.md` | Consistent: resolves pass 1 F2 (A5); unlinked (see What Looks Good) |
| `REVIEWED` | block variable | `BASE` | `workflows/pr-prep.md:89` | Consistent (upper-case input, as `BASE`) |
| `RUBRIC` | block input (set by the caller) | `BASE` (set inside the block); suite var `RUBRIC` = `skills/code-review/references/rubric.md` | `workflows/pr-prep.md:89`; `test/skills/review-fix-discipline.bats:14` | Inconsistent: set outside the block (F3); collides with the suite's `RUBRIC` (F6) |
| `out` | block variable | none (pr-prep's blocks pipe without temporaries) | `workflows/pr-prep.md` blocks | Private local; no verdict |
| `sendback_block` | bats helper | `flat`, `section` | `test/skills/review-fix-discipline.bats:20-30` | Consistent (snake_case noun helper); bounded differently from its precedent (F7) |
| "the send-back block exits 0 only for an unchanged code diff" | bats case name | "an auto send-back with an unchanged code diff skips the cap decision" | `test/skills/review-fix-discipline.bats` | Consistent |
| `check` (nested in the case) | bats local function | `victim_unchanged` | `test/scripts/fixture-git-env.bats:22` | Consistent enough; case-local |

## Findings

#### F1. The run case builds and hard-resets a git repo without the suite family's git isolation

**Severity:** Inconsistent
**Location:** `test/skills/review-fix-discipline.bats:96-145` (case "the send-back block exits 0 only for an unchanged code diff"), `setup()` at :9-15
**Move:** 1 (baseline) / 3 (consumer contract: the test is how the block's contract is held)
**Confidence:** High
**Legibility-target:** the loop author and test-strategy; anyone running bats from a git hook

Precedent: `unset $(git rev-parse --local-env-vars)` plus `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, used in `test/hooks/hermetic-git.bash` (`pin_hermetic_git`), `test/lib/build-loop-fixtures.bash:15-16`, `test/scripts/fixture-git-env.bats:13-14`

Evidence: `git init -q -b main "$repo"` / `cd "$repo" || return 1` / `git config user.email t@t; git config user.name t` … `git reset -q --hard HEAD~1`. Neither `setup()` nor the case unsets the local env vars or pins global config. Every other suite in the repo that builds a fixture repo does both before its first git command, and `hermetic-git.bash` explains why ("An inherited GIT_DIR … sends the fixture's commits to that repository"). This confirms fact-check Claim 26 as a convention deviation. The case is also the first fixture-building case under `test/skills/`, so it is not in `fixture-git-env.bats`'s victim run. Its identity `t@t` (written via `git config`, which also lands in an inherited `GIT_DIR`'s config) differs from the suites' `t@example.invalid` env/`-c` form. My hermetic run passed 7/7, so the gap shows only with an inherited environment.

**Recommendation:** At the top of the case (or in `setup()`), add the same three lines `bl_setup` uses: the unset, `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, and `GIT_AUTHOR_*`/`GIT_COMMITTER_*`=`t@example.invalid` in place of `git config`. Optionally add a victim case for this suite to `test/scripts/fixture-git-env.bats`.

#### F2. The workflow's only `sed` invocation sits in a block the loop runs under the shipped allowlist

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:35`
**Move:** 3 (consumer contract)
**Confidence:** Low (`~/.claude/settings.json` in this environment has no `permissions.allow` to check against, so the live allowlist could not be read)
**Legibility-target:** the loop agent running the block in /away mode

Precedent: no `sed` in any runnable block under `workflows/*.md` or `skills/**/*.md` (`rg -n 'sed -n' workflows skills`, only this line). `guides/sandbox-tool-map.md:35,76`: "`sed` removed from allowlist", `deny-prefix: sed`.

Evidence: "`REVIEWED=$(sed -n 's/^Loop closed at //p' "$RUBRIC"); …`" and "run with `bash`". If the loop pastes the block into its Bash tool, or runs `bash <file>`, under the documented allowlist that can prompt. In /away mode a prompt nobody answers, or a denial, is a non-zero exit. That routes a qualifying send-back to the cap decision, and so to the owner question the brief exists to remove. It fails closed (H2) but defeats the purpose. The repo rule "Test a check … under the permission model it ships with" (CLAUDE.md, log row 50) is the relevant bar. The bats case runs the block outside the permission model.

**Recommendation:** Read the marker with an allowlisted tool, e.g. `REVIEWED=$(grep -m1 '^Loop closed at ' "$RUBRIC" | cut -d' ' -f4)` (`grep` is `allow-prefix`), or confirm in one live /away run that `bash` on the block does not prompt. Then name the run form in the prose.

#### F3. `RUBRIC` is set outside the block, unlike `BASE`; an unset `RUBRIC` looks like a real "not exempt"

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:32` (prose "run with `bash` and `RUBRIC` set to the loop's rubric") and `:35`
**Move:** 2 (naming/form of runnable blocks)
**Confidence:** High
**Legibility-target:** the loop agent running the block

Precedent: in-block input assignment with a comment, `BASE=main   # a stacked unit whose lower unit has not merged yet: …`, used in `workflows/pr-prep.md:89`

Evidence: The block reads `"$RUBRIC"` but never sets or checks it. Probe (scratch repo, `RUBRIC` unset): `sed: can't read : No such file or directory` / `fatal: Not a valid object name` / exit 1. That is the same exit a real code change gives, so an operator slip is indistinguishable from a legitimate cap decision. Pass 1's F5 raised this for `REVIEWED`. The fix moved the gap to `RUBRIC`. It still fails closed.

**Recommendation:** Open the block with `: "${RUBRIC:?set RUBRIC to the loop's rubric (code-review Step 1)}"`. That keeps the bats export working, gives the slip its own message, and mirrors pr-prep's practice of naming the input inside the block.

#### F4. The `Cap-exempt:` line has no reader: the counter rule and its "before any further pass" still ignore it

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:30` (unchanged) against `:41`
**Move:** 3 (consumer contract) / 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** a re-dispatched loop reconciling its counter; an auditor checking cap discipline

Evidence: :41 "writes `Cap-exempt: <REVIEWED sha>, exit 0` in the commit body". :30 "continues the branch's count, reconciled against the branch's review artifacts (closed rubrics included) … writes the cap decision before any further pass". Rubric A4 is marked "Fixed (`Cap-exempt:` line)". The line now exists and is pinned (bats :82), which meets half of pass 1's F4. The other half, naming it where the counter is reconciled and qualifying "before any further pass", was not done. Neither `scripts/build-loop.sh` nor dev-cycle step 7 reads it (`rg 'Cap-exempt'` outside docs/reviews/: only the workflow line and the bats pin). In practice an exempt pass writes no rubric, so the count is still right. But a reader of :30 alone sees a past-cap pass with no cap decision, and nothing tells them to look for `Cap-exempt:` in the commit body.

**Recommendation:** Add "(a send-back pass with a `Cap-exempt:` line, below, excepted)" after "before any further pass" on :30. That one clause closes the asymmetry. It is the optional half of pass 1's F8b.

#### F5. `Cap-exempt:` carries a constant `, exit 0` tail; sibling lines carry only a value

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:41`; pin at `test/skills/review-fix-discipline.bats:82`
**Move:** 2 (naming)
**Confidence:** High
**Legibility-target:** a later reader grepping commit bodies

Precedent: `Live-verified: <sha>` used in `hooks/live-verify-gate.sh:17`; `Size: <count> code lines against <BASE>` used in `workflows/review-fix-loop.md:72`

Evidence: "`Cap-exempt: <REVIEWED sha>, exit 0`". The line is written only on exit 0, so the tail can never vary and carries no information. It is a leftover of 91cea010's "puts that command and its exit in the commit body". Harmless to a `^Cap-exempt:` grep.

**Recommendation:** Optionally `Cap-exempt: <REVIEWED sha>`, as `Live-verified: <sha>`, with the pin updated. No action needed if the tail is kept deliberately as a self-describing audit line.

#### F6. The case reassigns the suite's `RUBRIC`, which `setup()` binds to the code-review rubric reference

**Severity:** Informational
**Location:** `test/skills/review-fix-discipline.bats:14` against `:112`
**Move:** 2 (naming)
**Confidence:** High
**Legibility-target:** the next author of a case in this suite

Precedent: `RUBRIC="$REPO_ROOT/skills/code-review/references/rubric.md"` used in `test/skills/review-fix-discipline.bats:14`

Evidence: `export RUBRIC="$repo/docs/reviews/rubric.md"`. The block's input name forces the reuse. Bats isolates each case, so nothing breaks today. But within this case `$RUBRIC` no longer means what every other case in the file means by it.

**Recommendation:** Pass it per call (`RUBRIC="$repo/docs/reviews/rubric.md" bash "$blk"` inside `check`) rather than exporting over the suite variable, or add a one-line comment.

#### F7. `sendback_block` is not bounded by its section, unlike the extraction it copies

**Severity:** Informational
**Location:** `test/skills/review-fix-discipline.bats:89-94`
**Move:** 1 (baseline)
**Confidence:** Medium
**Legibility-target:** whoever edits § Hard cap next

Precedent: `m && /^## / { exit }` section bound, used in `test/skills/arithmetic-eval-format.bats:176-180`

Evidence: `awk '/A send-back with an unchanged code diff needs no cap decision/ { on = 1 } on && /^```bash$/ { inb = 1; next } inb && /^```$/ { exit } inb'`. Today it is the only ```` ```bash ```` fence in the file, so it is correct. If the block were removed or turned into prose while a later section gained a bash fence, the case would run that fence instead and fail with an outcome message ("… exit 1, want 0") rather than "no bash block under the send-back paragraph". A false pass is unlikely because the seven outcomes need both exit 0 and non-zero. The failure mode is a misleading message.

**Recommendation:** Add `on && /^\*\*[A-Z]/ && !/send-back/ { exit }` or a `### ` / `## ` bound so the case says "no bash block under the send-back paragraph" when it is gone.

## What Looks Good

- **A5 fixed.** "the merge gate" no longer collides with the file's "the gate" (cap decision), and it matches the dev cycle's digests (`docs/working/weekly/2026-11-13.md:54`). A link to `scripts/build-loop.sh` or step 7's "refused below" would pin the referent further (fact-check Claim 20 notes step 7 itself says "the gate"). This is informational and not a separate finding.
- **C1, C3, C5 fixed in the file's own idiom.** "send-back" now links `../skills/dev-cycle/SKILL.md#7-collect` (heading `### 7. Collect`). The exit is "proceeds to Phase 2 of pr-prep", matching § Exit conditions, so the 6c size re-check and its `Size:` line still run. The rubric is "the loop's rubric" linked to `#step-1-determine-scope`, which is code-review's exact definition.
- **C2 fixed.** `REVIEWED` is now a shell variable set by the block from the rubric's own `Loop closed at` line, upper-case like `BASE`. No new rubric marker was invented.
- **The code pathspec is unchanged** (`':(top)' ':(top,exclude)docs/'`, step 1a), and so is the literal `main` (C4 stays open, consistent with § Size re-check).
- **The record key `Cap-exempt:`** follows the `Capitalized-hyphenated:` shape of `Live-verified:` and `Failure-pattern skip:`, and it is pinned by phrase.
- **Testing the prose where it stands.** Extracting the documented block and running it has a precedent (`test/skills/arithmetic-eval-format.bats`, Mode 1). The seven outcomes cover both send-back kinds and each fail-closed path. Hermetically the suite passes 7/7 (my run, `bats rc=0`).
- **The pins match the new text verbatim**, including the "a missing `Loop closed at` line's included" clause, so a reword fails loudly.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Run case lacks the repo's git isolation (local-env unset, global-config pin); `t@t` via `git config` | Inconsistent | `test/skills/review-fix-discipline.bats:96-145` | High |
| F3 | `RUBRIC` set outside the block; unset gives the same exit 1 as a real cap decision | Minor | `workflows/review-fix-loop.md:32,35` | High |
| F4 | `Cap-exempt:` has no reader; :30's "before any further pass" not qualified | Minor | `workflows/review-fix-loop.md:30,41` | Medium |
| F2 | Only `sed` in any workflow/skill block; may prompt under the shipped allowlist | Minor | `workflows/review-fix-loop.md:35` | Low |
| F5 | Constant `, exit 0` tail on `Cap-exempt:` | Informational | `workflows/review-fix-loop.md:41` | High |
| F6 | Case reassigns suite-level `RUBRIC` | Informational | `test/skills/review-fix-discipline.bats:14,112` | High |
| F7 | `sendback_block` not section-bounded, unlike its precedent | Informational | `test/skills/review-fix-discipline.bats:89-94` | Medium |

## Overall Assessment

The fix commit resolves pass 1's API findings in the file's own vocabulary. A5 (the gate), C1, C2, C3 and C5 are closed by the terms, links and exit wording the rest of the section already uses. The block reuses step 1a's code pathspec and code-review's `Loop closed at` marker rather than inventing new contract. What remains is in form, not in the contract the dev cycle and pr-prep consume. Every remaining mismatch still fails closed into the cap decision. One Inconsistent: the new run case is the first fixture-building case under `test/skills/` and skips the git isolation every other fixture suite uses (confirming fact-check Claim 26). Three Minors: the block's input is set outside it and an unset value is silent; the record line has no named reader in the counter rule (A4 half-done); and the block's `sed` may prompt under the documented allowlist, which would turn a qualifying send-back back into the owner question the change exists to remove. Each is a one-to-three-line fix in place.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a markdown report saved to docs/reviews/api-consistency-review-2026-12-01-auto-send-back-pass2.md in the worktree, structured per the api-consistency-reviewer skill."
- **Answered:** Yes. Saved at that path with the skill's sections: header, Baseline Conventions, Name-Pattern Audit, Findings, What Looks Good, Summary Table, Overall Assessment. Every finding carries Severity, Location, verbatim Evidence, Confidence and Legibility-target, and every naming finding carries a `Precedent:` line. The brief's checks are covered: gate naming (What Looks Good, A5), the record line's form (F4, F5), runnable-block conventions (F2, F3), and the bats case's conventions and git isolation (F1, F6, F7).
- **Out of scope:** hostile-author findings (S1; e.g. a deliberately wrong `Loop closed at` sha). Fact-check Claims 2b/8b (a wrong rubric sha now exits 0, and the exposure is new) are a security/correctness escalation and are not restated here. Pass 1's agent reports are not reviewed.
- **Escalate:** F1 corroborates the test-strategy escalation on Claim 26 with the repo-wide precedent. F2 needs a host check of the live `permissions.allow` (unreadable here) before it is promoted or dropped.
- **Questions/Decisions:** none for the owner. Probes ran under `timeout` in a mktemp dir under `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/api2/`, with the local git env unset and global config pinned. No process was left running. Nothing was written in the worktree except this report.
