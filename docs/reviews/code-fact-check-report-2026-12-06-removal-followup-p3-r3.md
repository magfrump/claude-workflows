Commit: 3d202192

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-followup-corrections`)
**Scope:** branch `docs/removal-followup-corrections`, full branch `680e0daa..3d202192` (pass 3, final confirming pass, replicate r3); `docs/reviews/` context only; commit messages of 7c02808e, 11645436, 3d202192
**Checked:** 2026-12-06
**Total claims checked:** 15
**Summary:** 13 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable
**Replication:** k=3, this is r3

Hallucination log `docs/reviews/hallucination-patterns.md`: no claim here resembles a logged pattern (every symbol named exists).

Execution logs (scratch, not committed): `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-3/fc3/gate-probe.txt`, `.../fc3/lint-probe.txt`, `.../fc3/sur-probe.txt`.

---

## Claim 1: "with a size-cap waiver for this 11,010-line deletion (removal commit 9c392ac1, 10,764 of those lines in its 33 deleted files; corrected 2026-12-06 from the 2026-12-03 estimate of ~10,600)"

**Location:** `docs/decisions/log.md:116` (row 93)
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner reading the decision log
**Scope:** Covers the three numbers and the estimate's provenance; does not establish that the merge dc54a442 deletes 11,010 (it deletes 11,016, see Claim 6), which the row does not claim.

Command `git diff --shortstat 9c392ac1^ 9c392ac1` (cwd worktree, exit 0, 2026-12-07T05:2xZ) printed `60 files changed, 101 insertions(+), 11010 deletions(-)`; `git show --numstat --format= --diff-filter=D 9c392ac1 | awk '{a+=$2;n++} END{print a, n}'` printed `10764 33`. The estimate: `docs/working/research-2026-12-03-retire-self-improvement-research.md:204` "The deletions above come to about 10,600 counted lines". Output was read inline in the session (paraphrased — no quote available because these git one-liners were not captured to a file; the commands above are exact and reproducible).

**Evidence:** `docs/decisions/log.md:116`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:204`

---

## Claim 2: "FP-168 ... is the bare `! grep` entry; FP-023 is a `run !` assertion without a version floor" (and the replaced grep line / bullet)

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:141-147`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** later reader of the removal research doc
**Scope:** Covers the two FP identities; does not re-judge whether FP-008/FP-024 belong in the grep list.

`docs/failure-patterns.md:165`: "**FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor"; `docs/failure-patterns.md:310`: "**FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion". At 680e0daa the doc read "Failure-pattern grep: FP-008, FP-023, FP-024" and "- FP-023 (a bare `! grep` in bats is ambiguous)" (`git show 680e0daa:...` lines 135, 139), so the note's "not FP-023 as first written" is accurate.

**Evidence:** `docs/failure-patterns.md:165`, `docs/failure-patterns.md:310`, `docs/working/research-2026-12-06-retire-self-improvement-removal.md:141-147`

---

## Claim 3: "commit 36f4deee, which addressed review pass 2, added two more clauses, 'live ones:' before the list of calls and '(`scripts/lite-review.py` does not pass it yet)' after the `--strict-mcp-config` clause"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:21-24` and `:127-130`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** later reader of the removal research doc
**Scope:** Covers 36f4deee's change to `CLAUDE.md` and its subject; does not establish what 30aa4603 (pass 1) changed beyond its touching line 10 too.

`git show 36f4deee -- CLAUDE.md` replaces exactly line 10: `-- A headless \`claude -p\` call (\`scripts/lite-review.py\`, ...` with `+- A headless \`claude -p\` call (live ones: \`scripts/lite-review.py\`, ...` and `\`--strict-mcp-config\` does (\`scripts/lite-review.py\` does not pass it yet);`; the rest of the line is unchanged. Its subject is "docs: address review pass 2 (search_dirs wording, citations, counts)". Current `CLAUDE.md:10` carries both clauses.

**Evidence:** `CLAUDE.md:10`, commit 36f4deee

---

## Claim 4: "The code runs lookup (2) after (1) for every token with a non-empty basename (the function's one `continue` skips only an empty one, which names no file); (1) only runs for a plain path token, so (2) is the only lookup that resolves a `$VAR` path."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:11-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer of this unit
**Scope:** Covers `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:561-603`, read in full) control flow; does not establish `_shell_refs`' tokenizer output for real files.

```python
# scripts/hermeticity-lint:586-602
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            ...
        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
```
(excerpt ends :602; enclosing function continues to `return out` :603 — read). The only `continue` is `if not base`. Probe (`python3 -I probe.py`, cwd `.../fc3/lint`, exit 0, 2026-12-07T05:28:05Z) with `_shell_refs` stubbed: `'$BATS_TEST_DIRNAME/../scripts/foo.sh' ['scripts/foo.sh']` (only (2)), `'foo.sh' ['test/foo.sh', 'scripts/foo.sh']` (both), `'scripts/' []` (skipped).

**Evidence:** `scripts/hermeticity-lint:561-603`, `.../fc3/lint-probe.txt`

---

## Claim 5: "FP-023 is `bw02-run-bang-...`; FP-168 is `bare-bang-grep-...`" and "Commit 36f4deee changed `CLAUDE.md` line 10 by adding ...; the removal research doc (lines 20-21, 117-124) lists only pass 1's three additions"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:16-22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer of this unit
**Scope:** Covers the FP identities and the pre-edit state of the removal doc at 680e0daa; does not re-verify line numbers beyond "near".

Same evidence as Claims 2 and 3; at 680e0daa the removal doc's line 20 read "plus three clauses review pass 1 added" and line 120-121 "with three additions from review pass 1" with no mention of 36f4deee (paraphrased — no quote available because the pre-edit text is quoted in Claim 3's diff context and the current file still holds it unchanged at `:20` and `:120-121`).

**Evidence:** `docs/failure-patterns.md:165`, `:310`; `docs/working/research-2026-12-06-retire-self-improvement-removal.md:20`, `:120-121`

---

## Claim 6: "the brief's cited command ... gives 11,016 deletions, because the merge also carries the eight commits after 9c392ac1 (docs fixes, review artifacts and the handoff marker), three of which delete lines"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:23-30`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer of this unit
**Scope:** Covers the 11,016 figure, the eight-commit count and the source of the six extra deletions; does not establish anything about main's own commits between the merge base d077d614 and dc54a442^1.

`git diff --shortstat dc54a442^1 dc54a442` → `89 files changed, 7621 insertions(+), 11016 deletions(-)` (same as `d077d614..dc54a442^2`). `git log --oneline dc54a442^1..dc54a442^2` lists 9c392ac1 plus eight: 053c9a62, a3740e8f, 30aa4603, dd782693, 36f4deee, 22134b18, 82fb31b8, 38979e90 (`handoff: ready`, empty). Per-commit `--shortstat`, **four** of the eight delete lines: 30aa4603 (41), 36f4deee (21), 22134b18 (4), 82fb31b8 (1). 22134b18's four deletions are all in `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md`, a file the branch itself created, so they do not reach the merge diff; the six extra pre-branch deletions come from 30aa4603, 36f4deee and 82fb31b8 (`guides/cross-project-setup.md` +1, `scripts/hermeticity/adapters/README.md` +3, `scripts/lite-review.py` +1, the removal brief's status line +1). Precise version: "three of which delete lines that were on main" (or "four delete lines, three of them pre-existing lines"). Outputs read inline (paraphrased — no quote available because these git one-liners were not captured to a file; commands named here are exact).

**Evidence:** commits listed; `git diff --numstat d077d614 9c392ac1` vs `d077d614 dc54a442^2`

---

## Claim 7: "`git grep skill_completed` outside `docs/working/` and `docs/reviews/` ... finds only the hook, its bats file and the spike doc; `scripts/skill-usage-report.sh` groups every event by (event, name) and counts. Confirmed: nothing pairs them."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:31-35`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer of this unit
**Scope:** Covers in-repo consumers of the completion events; does not establish that no out-of-repo consumer of `~/.claude/logs/usage.jsonl` exists.

`git grep -n -e skill_completed -e agent_completed -- ':!docs/working' ':!docs/reviews'` hits only `docs/spikes/invocation-logger-hook-point.md`, `hooks/log-usage-post.sh`, `test/hooks/log-usage-post.bats`. `scripts/skill-usage-report.sh:115-119`: `key = $1 sep $2` / `count[key]++` on `[.event, .name, .ts, .project]`. Running it on a three-line log (cwd `.../fc3/sur`, exit 0, 2026-12-07T05:28:14Z) printed separate rows `a skill_completed 2` and `a skill 1`, with no pairing or duration.

**Evidence:** `scripts/skill-usage-report.sh:113-134`, `.../fc3/sur-probe.txt`

---

## Claim 8: "`hooks/live-verify-gate.sh` gates only `devcontainer-config/` paths (its `enforcement` and `host_tools` patterns), so it exits before any check for this hook."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:44-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer of this unit
**Scope:** Covers the gate's path filter for a commit staging only `hooks/log-usage-post.sh`; does not establish the comment-only escape's behaviour (not reached).

`hooks/live-verify-gate.sh:116`: `enforcement='^devcontainer-config/(Dockerfile|...|egress/)'`; `:124`: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|...)'`; `:128`: `[ -n "$touched" ] || exit 0`. Probe in a temp git repo (cwd `.../fc3/repo`, 2026-12-07T05:27:59Z): hook-only staged → `hook-only exit=0`; control with `devcontainer-config/Dockerfile` staged → `BLOCKED ...` `control exit=2`.

**Evidence:** `hooks/live-verify-gate.sh:106-128`, `.../fc3/gate-probe.txt`

---

## Claim 9: "Hermeticity-lint: the source list's replacement wording for the item's line, plus the continuation line reworded to 'which (1) cannot resolve literally'"; and "`test/hooks/log-usage-post.bats` (the only bats file naming `hooks/log-usage-post.sh`)"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:50-52`, `:58-59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer of this unit
**Scope:** Covers wording provenance and the bats-file count; does not establish that the named tests pass (not run here).

`docs/working/research-2026-12-06-removal-stale-comments.md:38`: replacement "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable" matches `scripts/hermeticity-lint:569-570`; `:571` reads "which (1) cannot resolve". `git grep -l "log-usage-post.sh" -- '*.bats'` → only `test/hooks/log-usage-post.bats`.

**Evidence:** `scripts/hermeticity-lint:569-572`, `docs/working/research-2026-12-06-removal-stale-comments.md:38`

---

## Claim 10: "Pairing: no consumer pairs these with their pre-events today; scripts/skill-usage-report.sh counts them by event and name."

**Location:** `hooks/log-usage-post.sh:13-17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer of the usage hooks
**Scope:** Covers in-repo consumers; the conditional "A consumer that pairs them would ..." is a recipe, not a claim; does not establish out-of-repo consumers.

Same evidence as Claim 7 (grep, `scripts/skill-usage-report.sh:115-119`, executed probe).

**Evidence:** `hooks/log-usage-post.sh:13-17`, `scripts/skill-usage-report.sh:113-134`, `.../fc3/sur-probe.txt`

---

## Claim 11: "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable ..., which (1) cannot resolve literally."

**Location:** `scripts/hermeticity-lint:569-572`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer of hermeticity-lint
**Scope:** Covers the additive ordering and the `$VAR` resolution; does not establish `_shell_refs`' token set.

Additive and only-`$VAR` parts confirmed (Claim 4's probe: `'foo.sh'` resolves both ways, `'$BATS_TEST_DIRNAME/../scripts/foo.sh'` only via (2)). Imprecision: "for every reference" omits the `if not base: continue` skip (`scripts/hermeticity-lint:596-597`) for a token with an empty basename (probe: `'scripts/' []`). Such a token names no file, so no reader is misled about what resolves; precise version: "for every reference with a non-empty basename" — which this unit's research doc (Claim 4) already says.

**Evidence:** `scripts/hermeticity-lint:561-603`, `.../fc3/lint-probe.txt`

---

## Claim 12: Commit 7c02808e message

**Location:** commit 7c02808e
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** git-log reader
**Scope:** Covers the five-item list and the Notes line; does not cover later commits' rewording.

"hermeticity-lint docstring (search_dirs is additive), log-usage-post.sh pairing comment, decision-log row 93 measured counts, and dated corrections in the removal research doc (FP-168, the two clauses 36f4deee added)" matches its `--stat` (those four files plus the new research doc). Notes "the brief's merge-diff command gives 11,016 (it includes the unit's docs commits)" matches Claim 6's measurement (the included commits are docs and review commits).

**Evidence:** commit 7c02808e

---

## Claim 13: Commit 11645436 message — "Fact-check pass 1 (k=1): one doc-only Incorrect and two Mostly Accurate, all in this unit's research doc; plus the 36f4deee attribution in the correction notes."

**Location:** commit 11645436
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** git-log reader
**Scope:** Covers the tally and where the fixes landed; does not re-judge pass 1's verdicts.

`docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:9`: "**Summary:** 11 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable"; Claims 6, 7, 8 (`:105-162`) are all located in `docs/working/research-2026-12-06-removal-followup-corrections.md`. `git diff 7c02808e 11645436` on the removal doc only changes "review pass 2, commit 36f4deee" to "commit 36f4deee, which addressed review pass 2".

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:9`, `:107`, `:133`, `:160`

---

## Claim 14: Commit 3d202192 message — "Pass 2 (k=3, full branch): 16 verified, 2 Mostly Accurate, both wording in this unit's research doc."

**Location:** commit 3d202192
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** git-log reader
**Scope:** Covers the merged tally; does not re-judge pass 2.

`docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final.md`: "**Summary:** 16 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable", "**Replication:** k=3"; both Mostly Accurate claims are located at `docs/working/research-2026-12-06-removal-followup-corrections.md:11-14` and `:25-28`. The commit's subject "(lookup wording, merge commit count)" matches the changes now at `:11-15` and `:27-28`.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final.md:7-8`, `:15`, `:30`

---

## Claim 15: "All five items still hold at 680e0daa; none is dropped." / "the row cites the removal commit 9c392ac1, whose count (11,010) is the one the brief and the source list name"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:9`, `:28-30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer of this unit
**Scope:** Covers each item's pre-edit state and the brief/source-list figures; does not establish the brief's command yields 11,010 (it yields 11,016, which the doc says).

Brief (680e0daa) item 4: "(11,010 lines deleted, 10,764 of them in deleted files: `git diff --shortstat dc54a442^1 dc54a442` ...)"; source list `docs/working/research-2026-12-06-removal-stale-comments.md:41`: "the removal commit 9c392ac1 deleted 11,010 lines in all". Pre-edit states confirmed in Claims 2, 3, 5, 7 and the 680e0daa diff ("the fallback", "Pairing: consumers match", "~10,600").

**Evidence:** brief at 680e0daa; `docs/working/research-2026-12-06-removal-stale-comments.md:38-42`

---

## Claims Requiring Attention

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-06-removal-followup-corrections.md:27-28`): four of the eight commits delete lines (22134b18 deletes 4 in a branch-created review rubric); three delete lines that were on main. Say "three of which delete lines that were on main".
- **Claim 11** (`scripts/hermeticity-lint:569`): "for every reference" omits the empty-basename skip at `:596-597`; harmless (such a token names no file).

---

## Goal-Alignment Note

- **Success criterion (verbatim):** "A code-fact-check report saved to docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p3-rN.md in that worktree, per the code-fact-check skill, with a `Commit: 3d202192` line at the top, and the report returned in your final message."
- **Answered:** All six claim groups in the brief: docstring (Claim 11, Mostly accurate), hook comment (10, Verified), row 93 (1, Verified), removal-doc corrections (2, 3, Verified), this unit's research doc (4-9, 15; one Mostly accurate, Claim 6), three commit messages (12-14, Verified).
- **Out of scope:** `docs/reviews/` artifacts as claims; running the bats suites; the "Failure-pattern grep: none" judgment.
- **Escalate:** None. No Incorrect or Stale; both findings are wording precision.
