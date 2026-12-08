# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-followup-corrections`)
**Scope:** branch `docs/removal-followup-corrections`, `git diff 680e0daa..HEAD` (5 files), plus the commit message of 7c02808e
**Commit:** 7c02808e
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-06
**Total claims checked:** 14
**Summary:** 11 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read; no claim below matches a logged pattern. Executed git commands' output is captured in `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-1/fc/git-counts.txt` (run 2026-12-07T05:18:24Z UTC, cwd the worktree, every command exit 0).

---

## Claim 1: "with a size-cap waiver for this 11,010-line deletion (removal commit 9c392ac1, 10,764 of those lines in its 33 deleted files; corrected 2026-12-06 from the 2026-12-03 estimate of ~10,600)"

**Location:** `docs/decisions/log.md:116`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three counts (11,010 total deletions, 10,764 lines in 33 deleted files) and the 2026-12-03 estimate's value; does not establish that the Q-423 waiver was granted for the exact figure (the row's rationale clause is unchanged and not re-checked).

Command `git diff --shortstat 9c392ac1^ 9c392ac1` (cwd worktree, exit 0, 2026-12-07T05:18:24Z) printed ` 60 files changed, 101 insertions(+), 11010 deletions(-)`. Command `git show --numstat --format= --diff-filter=D 9c392ac1 | awk '{s+=$2;n++} END{print s, n}'` printed `10764 33`. The estimate: `docs/working/research-2026-12-03-retire-self-improvement-research.md:204` reads "The deletions above come to about 10,600 counted lines", and `:329`, `:342` repeat "about 10,600".

**Evidence:** `docs/decisions/log.md:116`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:204,329,342`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-1/fc/git-counts.txt`

---

## Claim 2: "The code runs lookup (2) for every token, after (1), with no `continue` between them; (1) only runs for a plain path token, so (2) is the only lookup that resolves a `$VAR` path."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:11-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the control flow of `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:561-603`); does not establish how other resolvers (`_resolve_module_path`) treat variable paths, and (2) is skipped for a token whose basename is empty.

The whole function was read (`:561-603`). (1) is guarded by a plain-path regex and has no `continue`:

```python
# scripts/hermeticity-lint:587-602
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            base_dir = root if tok.startswith("/") else f.parent
            ...
        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
```
(excerpt ends :602; enclosing function continues to :603 `return out` — read)

A `$VAR` token fails the `fullmatch` (no `$`/`{` in the class), so only (2) can resolve it. The one `continue` fires inside (2) when the basename is empty (`:596-597`), not between (1) and (2).

**Evidence:** `scripts/hermeticity-lint:561-603`, `scripts/hermeticity-lint:527-558`

---

## Claim 3: "FP-023 is `bw02-run-bang-assertion-ambiguous-without-version-floor`; FP-168 is `bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion`" (and the removal doc labelled the bare `! grep` FP-023 at lines 135, 139)

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:15-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two FP entries' symptom slugs and the pre-branch line numbers; does not re-judge which FP best fits the removal unit's anchor check.

`docs/failure-patterns.md:165`: `**FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor`; `:310`: `**FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion`. At 680e0daa the removal doc's line 135 read "Failure-pattern grep: FP-008, FP-023, FP-024" and line 139 "- FP-023 (a bare `! grep` in bats is ambiguous)" (`git show 680e0daa:docs/working/research-2026-12-06-retire-self-improvement-removal.md`).

**Evidence:** `docs/failure-patterns.md:165,310`, `680e0daa:docs/working/research-2026-12-06-retire-self-improvement-removal.md:135,139`

---

## Claim 4: "Commit 36f4deee changed `CLAUDE.md` line 10 by adding "live ones:" and "(`scripts/lite-review.py` does not pass it yet)"; the removal research doc (lines 20-21, 117-124) lists only pass 1's three additions."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:19-21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the CLAUDE.md hunk of 36f4deee and the pre-branch text of the removal doc at those lines; does not cover 36f4deee's changes to other files.

`git show 36f4deee -- CLAUDE.md` is a one-line change whose only differences are `(live ones: \`scripts/lite-review.py\`, ...)` replacing `(\`scripts/lite-review.py\`, ...)` and `\`--strict-mcp-config\` does (\`scripts/lite-review.py\` does not pass it yet);` replacing `\`--strict-mcp-config\` does;`. At 680e0daa the doc's lines 20-21 read "plus three clauses review pass 1 added" and lines 117-124 enumerate the three pass-1 additions (Bash as a write tool; MCP connectors/`--restricted --safe-mode`; the envelope clause), with no mention of pass 2.

**Evidence:** `git show 36f4deee -- CLAUDE.md`, `680e0daa:docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21,117-124`

---

## Claim 5: "`git diff --shortstat 9c392ac1^ 9c392ac1` gives 11,010 deletions; ... summed, gives 10,764 lines in 33 deleted files. Note: the brief's cited command, `git diff --shortstat dc54a442^1 dc54a442`, gives 11,016 deletions, because the merge also carries the unit's four docs commits"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:22-28`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the three numbers and that the six extra deletions come from the branch commits after 9c392ac1 that touch pre-existing files (the four `docs:` commits); does not establish a line-by-line attribution of the six lines, and the merge also carries three `docs(reviews):` commits and a `handoff:` commit, which the sentence does not name.

Executed (log file below): `git diff --shortstat dc54a442^1 dc54a442` printed `89 files changed, 7621 insertions(+), 11016 deletions(-)`. The merge's second-parent side holds nine commits: 9c392ac1 plus `053c9a62 docs:`, `a3740e8f docs(reviews):`, `30aa4603 docs:`, `dd782693 docs(reviews):`, `36f4deee docs:`, `22134b18 docs(reviews):`, `82fb31b8 docs:`, `38979e90 handoff:`. The merge base equals `9c392ac1^` (`d077d614`), and `git diff --shortstat d077d614 dc54a442^2` also gives 11,016 deletions, so the six extra lines come from the branch side after 9c392ac1. The only `docs(reviews):` deletions (22134b18, `-4`) are in `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md`, a file the branch itself added, so they cannot count against the base; the remaining deletions are in the `docs:` commits (paraphrased — no quote available because the attribution is inferred from per-commit numstat totals across nine commits, captured in the log file).

**Evidence:** `docs/working/research-2026-12-06-removal-followup-corrections.md:22-28`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-1/fc/git-counts.txt`

---

## Claim 6: "`git grep skill_completed` outside working docs finds only the hook, its bats file and the spike doc; `scripts/skill-usage-report.sh` groups every event by (event, name) and counts. Confirmed: nothing pairs them."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:29-32`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every tracked file outside `docs/working/` that names `skill_completed`, and the report script's grouping; does not establish readers outside the repo.

Executed `git grep -l skill_completed -- . ':!docs/working'` (log file below, exit 0) lists 32 files: the three named (`docs/spikes/invocation-logger-hook-point.md`, `hooks/log-usage-post.sh`, `test/hooks/log-usage-post.bats`) plus 29 under `docs/reviews/` (fact-check reports and execution logs, e.g. `docs/reviews/code-fact-check-report-final3-r3-2026-12-06-removal-stale-comments.md`). None of those is code, so the conclusion holds; the "finds only" wording is true only with `docs/reviews/` also excluded. The grouping is as stated:

```bash
# scripts/skill-usage-report.sh:115-118
  'fromjson? | objects | select(.event and .name and ...) | [.event, .name, .ts, .project] | @tsv' "$USAGE_LOG" \
  | awk -F'\t' -v sep="$SEP" '{
      key = $1 sep $2
      count[key]++
```
(excerpt ends :118; the awk/sort pipeline continues to :134 — read)

Precise version: "outside `docs/working/` and `docs/reviews/`, `git grep skill_completed` finds only ...".

**Evidence:** `scripts/skill-usage-report.sh:108-134`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-1/fc/git-counts.txt`

---

## Claim 7: "Hook comment: ... Comment lines only, so `hooks/live-verify-gate.sh`'s comment-only narrowing applies."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:44-46`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether a change to `hooks/log-usage-post.sh` reaches the gate's comment-only check; does not affect the conclusion that no trailer is needed (that holds, for a different reason).

The gate only considers files matching two `devcontainer-config/` patterns and exits before the narrowing for anything else:

```bash
# hooks/live-verify-gate.sh:116,124-128
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'
boundary_touched="$(printf '%s\n' "$files" | grep -E "$enforcement" | sort -u)"
host_touched="$(printf '%s\n' "$files" | grep -E "$host_tools" | sort -u)"
touched="$(printf '%s\n%s\n' "$boundary_touched" "$host_touched" | grep -v '^$' | sort -u)"
[ -n "$touched" ] || exit 0
```

`hooks/log-usage-post.sh` matches neither, so the gate exits at `:128` and `comment_only_diff` (`:137`) never runs. The stated mechanism is wrong; the file is simply not an enforcement file. Precise version: "`hooks/log-usage-post.sh` is not in `hooks/live-verify-gate.sh`'s enforcement or host-tool sets, so no trailer is needed whatever the edit." (The brief's acceptance item 5 carries the same premise; it is not in this diff.)

**Evidence:** `hooks/live-verify-gate.sh:113-128,130-196`

---

## Claim 8: "Hermeticity-lint: the source list's exact replacement wording, kept to the docstring."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:47`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comparison between the source list's replacement and the diff hunk; does not judge the extra wording (Claim 13 verdicts its truth).

The source list (`680e0daa:docs/working/research-2026-12-06-removal-stale-comments.md:38`) replaces only the line "2. BASENAME IN `search_dirs`, as the fallback for a path built from a variable" with "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable". The diff uses that text and also changes the next line, "which cannot be resolved" to "which (1) cannot resolve" (`scripts/hermeticity-lint:571`). "Kept to the docstring" holds. Precise version: "the source list's replacement wording, plus "(1)" in the following line".

**Evidence:** `680e0daa:docs/working/research-2026-12-06-removal-stale-comments.md:38`, `scripts/hermeticity-lint:569-572`

---

## Claim 9: "Failure-pattern grep: none (keywords: `stale comment|comment|estimate|record`; no entry is about a comment or record left stale after a removal)"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:49`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the FP index symptom slugs matching stale/comment/estimate/record; does not establish that no FP body text discusses the case, and FP-091 (stale pricing note) and FP-190 (a false comment) are near neighbours, not after-removal cases.

A grep of `^- **FP` lines for `stale|comment|estimate|record` returns entries such as `FP-091 ... symptom:stale-pricing-note-inverts-cheap-arm-premise` (`docs/failure-patterns.md:233`) and `FP-008 ... symptom:dangling-reference-test-failure-after-removal` (`:150`, a test failure, not a stale comment); none names a comment or record left stale by a removal (paraphrased — no quote available because the claim covers the absence of a matching entry).

**Evidence:** `docs/failure-patterns.md:150,233,332`

---

## Claim 10: "`bats test/hooks/log-usage-post.bats` (the only bats file naming `hooks/log-usage-post.sh`)"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:53-54`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked files under `test/` naming `log-usage-post`; does not establish that no other test exercises the hook indirectly (e.g. through `hooks/wiring.json`).

`git grep -n "log-usage-post" -- test` returns hits only in `test/hooks/log-usage-post.bats` (paraphrased — no quote available because the claim covers absence of other hits).

**Evidence:** `test/hooks/log-usage-post.bats`

---

## Claim 11: Removal-doc corrections: "review pass 2, commit 36f4deee, added two more clauses, "live ones:" before the list of calls and "(`scripts/lite-review.py` does not pass it yet)" after the `--strict-mcp-config` clause"; "FP-168, not FP-023 as first written, is the bare `! grep` entry; FP-023 is a `run !` assertion without a version floor"; "FP-168 (a bare `! grep` in bats cannot fail the test)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:21-24,127-130,141-143,147`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two clauses' text and positions, the commit attribution, and the FP slugs; does not establish that "review pass 2" is the review commit itself (36f4deee is the commit that addressed pass 2's findings; the review is dd782693).

CLAUDE.md line 10 at HEAD reads "A headless `claude -p` call (live ones: `scripts/lite-review.py`, ...)" and "`--strict-mcp-config` does (`scripts/lite-review.py` does not pass it yet);" (`CLAUDE.md:10`, worktree). 36f4deee's subject is "docs: address review pass 2 (search_dirs wording, citations, counts)", and its CLAUDE.md hunk adds exactly those two clauses (Claim 4). FP slugs as in Claim 3 (`docs/failure-patterns.md:165,310`).

**Evidence:** `CLAUDE.md:10`, `git show 36f4deee -- CLAUDE.md`, `docs/failure-patterns.md:165,310`

---

## Claim 12: "Pairing: no consumer pairs these with their pre-events today; scripts/skill-usage-report.sh counts them by event and name."

**Location:** `hooks/log-usage-post.sh:13-17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked readers of the usage log in `scripts/`, `hooks/`, `skills/`, `workflows/`, `guides/`, `global-instructions/` and `devcontainer-config/`; does not establish readers outside the repo, and the conditional recipe after it describes a hypothetical consumer, not checked code.

The only tracked reader of the log is `scripts/skill-usage-report.sh` (`USAGE_LOG="${USAGE_LOG_FILE:-$HOME/.claude/logs/usage.jsonl}"`, `:33`); `hooks/lib/usage-common.sh:34` sets the writer's path. A grep for `usage.jsonl|USAGE_LOG` across those dirs (excluding `test/`) hits only those two files, and a grep for `_completed` outside tests and docs hits only the writer `hooks/log-usage-post.sh:10-11,54,68` (paraphrased — no quote available because the claim covers absence of a pairing reader). The report's jq passes read `.event`, `.name`, `.ts`, `.project`, `.branch` and key on event+name (`:115-118`, quoted in Claim 6); no pass computes durations or matches pre-events (`:108-180` read).

**Evidence:** `hooks/log-usage-post.sh:1-17`, `scripts/skill-usage-report.sh:33,108-180`, `hooks/lib/usage-common.sh:34`

---

## Claim 13: "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable (`source "$BATS_TEST_DIRNAME/../scripts/foo.sh"`), which (1) cannot resolve literally."

**Location:** `scripts/hermeticity-lint:569-572`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_resolve_basename_in_dirs` (`:561-603`) as called for each token from `_shell_refs`; does not cover a token whose basename is empty (e.g. ending in `/`), which (2) skips via `continue` at `:596-597`.

See Claim 2's quote of `:587-602`. (2) runs unconditionally after (1) for each `tok in _shell_refs(text, cfg)` (`:584`), and (1)'s `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)` rejects `$BATS_TEST_DIRNAME/...`, whose basename `foo.sh` (2) then looks up in each `search_dirs` entry.

**Evidence:** `scripts/hermeticity-lint:561-603`

---

## Claim 14: Commit message of 7c02808e: "hermeticity-lint docstring (search_dirs is additive), log-usage-post.sh pairing comment, decision-log row 93 measured counts, and dated corrections in the removal research doc (FP-168, the two clauses 36f4deee added)" / "Notes: row 93 cites 9c392ac1's 11,010 deletions; the brief's merge-diff command gives 11,016 (it includes the unit's docs commits)."

**Location:** commit `7c02808e` message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the message's file list matches the diff and its numbers match the executed counts; does not cover the "Confidence: high" self-assessment.

`git log --oneline 680e0daa..HEAD` holds only 7c02808e, and its diff touches exactly the five files named (log.md, the new research doc, the removal research doc, `hooks/log-usage-post.sh`, `scripts/hermeticity-lint`). The numbers match Claims 1 and 5.

**Evidence:** `git show 7c02808e`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-1/fc/git-counts.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7** (`docs/working/research-2026-12-06-removal-followup-corrections.md:44-46`): `hooks/log-usage-post.sh` is not in `hooks/live-verify-gate.sh`'s enforcement or host-tool sets (`:116,124`), so the gate exits at `:128` and its comment-only narrowing never runs. Say the file is outside the gate's sets.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-06-removal-followup-corrections.md:30`): `git grep skill_completed` outside `docs/working/` also hits 29 files under `docs/reviews/`; add `docs/reviews/` to the exclusion.
- **Claim 8** (`docs/working/research-2026-12-06-removal-followup-corrections.md:47`): the docstring edit also changed line 571 ("which (1) cannot resolve"), beyond the source list's exact wording.
