Commit: 11645436

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-followup-corrections`)
**Scope:** branch `docs/removal-followup-corrections`, `git diff 680e0daa..HEAD` (HEAD 11645436), excluding `docs/reviews/` (this loop's own artifacts, context only), plus the commit messages of 7c02808e and 11645436
**Replication:** final confirming pass, replicate 3 of 3 (k=3, decision log 63)
**Checked:** 2026-12-06
**Total claims checked:** 18
**Summary:** 18 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read; no claim below matches a logged pattern. Captured output (scratch, cwd the worktree unless stated; every git command exit 0):

- `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-2/fc3/git-evidence.txt` (git counts, merge commit list, `git grep` scopes; run 2026-12-07T05:2xZ UTC)
- `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-2/fc3/gate-out.txt` and `gate-control.txt` (live-verify gate probe, 2026-12-07T05:22:27Z)
- `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-2/fc3/lint-probe.txt` (`_resolve_basename_in_dirs` probe, 2026-12-07T05:22:33Z)

Every claim below carries a Legibility-target: the reader the sentence is written for, and whether that reader can act on it without a lookup.

---

## Claim 1: Row 93: "this 11,010-line deletion (removal commit 9c392ac1, 10,764 of those lines in its 33 deleted files; corrected 2026-12-06 from the 2026-12-03 estimate of ~10,600)"

**Location:** `docs/decisions/log.md:116`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three numbers, the commit hash and the estimate's date and source; does not establish the line count of the merge dc54a442 (11,016, which the row does not cite) or any other clause of row 93.
**Legibility-target:** a future reader of the decision log; self-contained (commit hash given, so the count is re-derivable).

Executed in the worktree (exit 0, output in `git-evidence.txt`): `git diff --shortstat 9c392ac1^ 9c392ac1` printed `60 files changed, 101 insertions(+), 11010 deletions(-)`; `git show --numstat --format= --diff-filter=D 9c392ac1 | awk '{s+=$2;n++} END{print s, n}'` printed `10764 33`. The estimate: `docs/working/research-2026-12-03-retire-self-improvement-research.md:204` reads "The deletions above come to about 10,600 counted lines".

**Evidence:** `docs/decisions/log.md:116`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:204`, `git-evidence.txt`

---

## Claim 2: "The code runs lookup (2) for every token, after (1), with no `continue` between them; (1) only runs for a plain path token, so (2) is the only lookup that resolves a `$VAR` path."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:11-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the control flow of `_resolve_basename_in_dirs` (whole function read, `scripts/hermeticity-lint:561-603`); does not establish what `_shell_refs` emits as tokens for every shell shape, and "every token" excludes a token whose basename is empty (the `continue` at :597, which sits inside (2), after (1)).

```python
# scripts/hermeticity-lint:585-603
        # (1) literal, relative to the referring file — only for a plain path
        # (no $VAR / brace expansion, which we cannot evaluate statically).
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            ...
        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
            ...
    return out
```

Executed probe (`python3 -I probe.py`, exit 0, `lint-probe.txt`): for refs `['$BATS_TEST_DIRNAME/../scripts/foo.sh', './bar.sh']` the function returned `['scripts/foo.sh', 'test/bar.sh', 'test/bar.sh']` — the `$VAR` path resolved only through (2), the plain path through both (1) and (2).

**Evidence:** `scripts/hermeticity-lint:561-603`, `lint-probe.txt`

---

## Claim 3: "The removal research doc labelled the bare `! grep` pattern FP-023 (lines 135, 139). FP-023 is `bw02-run-bang-assertion-ambiguous-without-version-floor`; FP-168 is `bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion`."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:15-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two slugs and the pre-branch line numbers; does not establish anything else in those failure-pattern entries.

`docs/failure-patterns.md:165`: "**FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor"; `:310`: "**FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion". At 680e0daa the removal doc's `:135` reads "Failure-pattern grep: FP-008, FP-023, FP-024" and `:139` "- FP-023 (a bare `! grep` in bats is ambiguous)".

**Evidence:** `docs/failure-patterns.md:165,310`, `680e0daa:docs/working/research-2026-12-06-retire-self-improvement-removal.md:135,139`

---

## Claim 4: "Commit 36f4deee changed `CLAUDE.md` line 10 by adding "live ones:" and "(`scripts/lite-review.py` does not pass it yet)"; the removal research doc (lines 20-21, 117-124) lists only pass 1's three additions."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:19-21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 36f4deee's CLAUDE.md hunk (the only CLAUDE.md change in that commit) and the pre-branch text at those lines; does not cover 36f4deee's edits to other files.

`git show 36f4deee -- CLAUDE.md` is a one-line change: `(\`scripts/lite-review.py\`, ...)` became `(live ones: \`scripts/lite-review.py\`, ...)` and `\`--strict-mcp-config\` does;` became `\`--strict-mcp-config\` does (\`scripts/lite-review.py\` does not pass it yet);`. Nothing else differs. At 680e0daa, `:20-21` reads "plus three clauses review pass 1 added (see Design choices)" and `:117-124` names "three additions from review pass 1" with no pass-2 clause. Both clauses are still on `CLAUDE.md:10` at HEAD.

**Evidence:** `git show 36f4deee -- CLAUDE.md`, `680e0daa:docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21,117-124`, `CLAUDE.md:10`

---

## Claim 5: Item 4 counts and note: "`git diff --shortstat dc54a442^1 dc54a442`, gives 11,016 deletions, because the merge also carries the unit's four docs commits; the row cites the removal commit 9c392ac1, whose count (11,010) is the one the brief and the source list name."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:22-28`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 11,010/10,764/11,016 counts, the merge's contents and what the brief and source list name; the merge also carries three non-`docs:` commits (two `docs(reviews):`, one empty handoff), which add no net deletions to pre-existing files, so they do not change the explanation.

Executed (exit 0, `git-evidence.txt`): `git diff --shortstat dc54a442^1 dc54a442` printed `89 files changed, 7621 insertions(+), 11016 deletions(-)`; `git log --oneline dc54a442^1..dc54a442^2` lists 9c392ac1 plus four `docs:` commits (053c9a62, 30aa4603, 36f4deee, 82fb31b8), two `docs(reviews):` commits and `38979e90 handoff: ready`. The only `docs(reviews)` deletion (22134b18, 4 lines) is in `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md`, a file the branch itself created. The brief (`680e0daa:docs/working/briefs/2026-12-06-removal-followup-corrections.md`, acceptance 4) reads "(11,010 lines deleted, 10,764 of them in deleted files: `git diff --shortstat dc54a442^1 dc54a442` ...)"; the source list (`680e0daa:docs/working/research-2026-12-06-removal-stale-comments.md:41`) reads "the removal commit 9c392ac1 deleted 11,010 lines in all".

**Evidence:** `git-evidence.txt`, brief at 680e0daa, `docs/working/research-2026-12-06-removal-stale-comments.md:41` at 680e0daa

---

## Claim 6: "`hooks/log-usage-post.sh` line 13 says consumers pair the completion events. `git grep skill_completed` outside `docs/working/` and `docs/reviews/` (reports and logs, no code) finds only the hook, its bats file and the spike doc; `scripts/skill-usage-report.sh` groups every event by (event, name) and counts. Confirmed: nothing pairs them."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:29-32`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every tracked file in the repo (code readers of the usage log: `hooks/lib/usage-common.sh` writes it, `scripts/skill-usage-report.sh` is the only script that reads it); does not cover untracked or host-side consumers outside the repo.

Executed (`git-evidence.txt`): `git grep -l -E "skill_completed|agent_completed" -- ':!docs/working' ':!docs/reviews'` lists exactly `docs/spikes/invocation-logger-hook-point.md`, `hooks/log-usage-post.sh`, `test/hooks/log-usage-post.bats`. A `git grep` for `usage.jsonl|duration_ms|total_tokens` in scripts and hooks hits only `hooks/lib/usage-common.sh:34` (the writer) and `scripts/skill-usage-report.sh:2,33`. The report's aggregation:

```bash
# scripts/skill-usage-report.sh:117-120
usage_data=$(jq -rR --arg pf "$PROJECT_FILTER" \
  'fromjson? | objects | select(.event and .name and ...) | [.event, .name, .ts, .project] | @tsv' "$USAGE_LOG" \
  | awk -F'\t' -v sep="$SEP" '{
      key = $1 sep $2
      count[key]++
```

(excerpt ends at the `count` line; the enclosing awk program continues to the `sort` at :135 — read; it tracks last-ts and projects per key, no pairing). At 680e0daa `hooks/log-usage-post.sh:13` read "# Pairing: consumers match by (name, project, branch)".

**Evidence:** `scripts/skill-usage-report.sh:1-260`, `hooks/lib/usage-common.sh:34`, `git-evidence.txt`

---

## Claim 7: "The FP number itself is replaced in the "Failure-pattern grep:" line and the bullet (the brief asks for FP-168 there), with the note saying what it read before."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:38-43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP edits and the inline notes in the removal doc; does not judge the design rationale.

`docs/working/research-2026-12-06-retire-self-improvement-removal.md:141` now reads "FP-008, FP-168, FP-024", `:147` "- FP-168 (a bare `! grep` in bats cannot fail the test)", and `:142` "*(Later correction, 2026-12-06: FP-168, not FP-023 as first written, ...". The brief's acceptance 3 reads "FP-168, not FP-023, for a bare `! grep` (near lines 135 and 139)". Row 93's inline "corrected 2026-12-06 from the 2026-12-03 estimate" matches the row-93 note (Claim 1).

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:141-148`, brief at 680e0daa

---

## Claim 8: "`hooks/live-verify-gate.sh` gates only `devcontainer-config/` paths (its `enforcement` and `host_tools` patterns), so it exits before any check for this hook. The brief's item 5 assumed the comment-only narrowing was what let it through; it is not reached."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:44-49`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate's file selection for a commit whose only staged file is `hooks/log-usage-post.sh`; "assumed the narrowing" is a reading of the brief's "Comment lines only, so no `Live-verified:` trailer is needed", which does not name the narrowing (confidence High on the gate, Medium on that reading); does not cover commits staging gated files alongside.

```bash
# hooks/live-verify-gate.sh:116,124-128
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'
...
[ -n "$touched" ] || exit 0
```

`comment_only_diff()` is defined after :128 and only reached if `touched` is non-empty. Executed probe (temp git repo, `hooks/log-usage-post.sh` changed from its 680e0daa text to HEAD's and staged, input `{"tool_input":{"command":"git commit -m \"docs: x\""}}`, `timeout 20 bash hooks/live-verify-gate.sh`): exit 0; control with `devcontainer-config/init-firewall.sh` staged: exit 2.

**Evidence:** `hooks/live-verify-gate.sh:1-160`, `gate-out.txt`, `gate-control.txt`, brief at 680e0daa (acceptance 5)

---

## Claim 9: "Hermeticity-lint: the source list's replacement wording for the item's line, plus the continuation line reworded to "which (1) cannot resolve literally" so it reads on from it; docstring only."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:50-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hermeticity-lint hunk of this branch; does not judge wording quality.

The diff changes only `scripts/hermeticity-lint:569-572` inside the docstring; `:569-570` match the source list's replacement text (`research-2026-12-06-removal-stale-comments.md:38` at 680e0daa) word for word, and `:571` changes "which cannot be resolved" to "which (1) cannot resolve".

**Evidence:** `scripts/hermeticity-lint:561-581`, `680e0daa:docs/working/research-2026-12-06-removal-stale-comments.md:38`

---

## Claim 10: "Failure-pattern grep: none (keywords: `stale comment|comment|estimate|record`; no entry is about a comment or record left stale after a removal)"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether any FP entry is about stale comments/records after a removal; the keywords do hit FP-025, FP-030, FP-070, FP-108, FP-182, FP-190, FP-201, FP-206 (none about this shape; FP-190 concerns a false comment about errexit, FP-008 a dangling reference after removal but not on these keywords) — "none" is a relevance judgment, not zero grep hits.

Paraphrased — no quote available because the claim covers absence across the whole FP log; grep output summarised in the Scope field.

**Evidence:** `docs/failure-patterns.md:150,167,172,212,250,324,332,343,348`

---

## Claim 11: "`bats test/hooks/log-usage-post.bats` (the only bats file naming `hooks/log-usage-post.sh`)"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:58-59`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked `*.bats` files; does not establish the listed commands pass (the section lists them, it does not claim results).

`git grep -l log-usage-post -- '*.bats'` printed only `test/hooks/log-usage-post.bats` (`git-evidence.txt`).

**Evidence:** `git-evidence.txt`

---

## Claim 12: "*(Later correction, 2026-12-06: commit 36f4deee, which addressed review pass 2, added two more clauses, "live ones:" before the list of calls and "(`scripts/lite-review.py` does not pass it yet)" after the `--strict-mcp-config` clause. `CLAUDE.md` line 10 is the source of truth for the wording.)*"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:21-24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the clauses' text and position and the commit attribution; does not cover other files 36f4deee changed.

36f4deee's subject is "docs: address review pass 2 (search_dirs wording, citations, counts)" (the review itself is dd782693, "docs(reviews): review pass 2"). Clause text and positions as in Claim 4.

**Evidence:** `git show 36f4deee -- CLAUDE.md`, `CLAUDE.md:10`

---

## Claim 13: Second correction note (same content), beside the `CLAUDE.md` line 10 design-choice paragraph

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:127-130`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claim 12.

Text reads "commit 36f4deee, which addressed review pass 2, added two more clauses, "live ones:" before the list of calls and "(`scripts/lite-review.py` does not pass it yet)" after the `--strict-mcp-config` clause" (`:127-130`), matching the 36f4deee hunk quoted in Claim 4.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:117-130`, `git show 36f4deee -- CLAUDE.md`

---

## Claim 14: "*(Later correction, 2026-12-06: FP-168, not FP-023 as first written, is the bare `! grep` entry; FP-023 is a `run !` assertion without a version floor.)*" and the bullet "FP-168 (a bare `! grep` in bats cannot fail the test)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:141-148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP slugs; FP-168's cause `vacuous-assertion` contains the line's keyword `vacuous`, so FP-168 would be found by the stated grep; does not re-run the original keyword grep for other entries.

`docs/failure-patterns.md:310` "symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion cause:vacuous-assertion"; `:165` "symptom:bw02-run-bang-assertion-ambiguous-without-version-floor".

**Evidence:** `docs/failure-patterns.md:165,310`

---

## Claim 15: "# Pairing: no consumer pairs these with their pre-events today; scripts/skill-usage-report.sh counts them by event and name. A consumer that pairs them would match by (name, project, branch), ..."

**Location:** `hooks/log-usage-post.sh:13-17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "no consumer" and "counts by event and name" statements (evidence as Claim 6); the conditional recipe is design guidance, not checked; the emitted record does carry `name`, `project`, `branch`, `ts` (`hooks/log-usage-post.sh:29-39`), so the recipe is implementable.

```bash
# hooks/log-usage-post.sh:37
    '{ts:$ts,event:$event,name:$name,project:$project,branch:$branch}
```

(excerpt inside `log_completion`, `:25-40` — read.) Grep and report evidence: Claim 6.

**Evidence:** `hooks/log-usage-post.sh:1-70`, `scripts/skill-usage-report.sh:117-135`, `git-evidence.txt`

---

## Claim 16: "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable (`source "$BATS_TEST_DIRNAME/../scripts/foo.sh"`), which (1) cannot resolve literally."

**Location:** `scripts/hermeticity-lint:569-572`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_resolve_basename_in_dirs` (`:561-603`, whole body); "every reference" excludes the edge case of a token with an empty basename (e.g. ending in `/`), which `:596-597` skips; does not cover the python adapter's `_resolve_module_path`.

Code and probe as in Claim 2: (1) is guarded by `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)` (`:587`), which rejects `$`; (2) runs unconditionally after it (`:595-602`). Probe resolved the `$BATS_TEST_DIRNAME/../scripts/foo.sh` reference to `scripts/foo.sh` and resolved `./bar.sh` twice (once per lookup).

**Evidence:** `scripts/hermeticity-lint:561-603`, `lint-probe.txt`

---

## Claim 17: Commit 7c02808e message: "hermeticity-lint docstring (search_dirs is additive), log-usage-post.sh pairing comment, decision-log row 93 measured counts, and dated corrections in the removal research doc (FP-168, the two clauses 36f4deee added). ... Notes: row 93 cites 9c392ac1's 11,010 deletions; the brief's merge-diff command gives 11,016 (it includes the unit's docs commits)."

**Location:** commit 7c02808e
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message's description of the five edits and the counts; does not cover review-artifact files (none in that commit's summary).

Each named edit is present in the branch diff (Claims 1, 12-16); counts as in Claims 1 and 5 (`git-evidence.txt`).

**Evidence:** `git log -1 7c02808e`, `git-evidence.txt`

---

## Claim 18: Commit 11645436 message: "Fact-check pass 1 (k=1): one doc-only Incorrect and two Mostly Accurate, all in this unit's research doc; plus the 36f4deee attribution in the correction notes."

**Location:** commit 11645436
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pass-1 report's verdict counts and the files 11645436 changed; does not re-judge pass 1's verdicts.

`docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:9`: "**Summary:** 11 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable"; its Claims 6, 7, 8 are all in `docs/working/research-2026-12-06-removal-followup-corrections.md`. `git diff 7c02808e 11645436` changes those three spots in the research doc and the two "review pass 2, commit 36f4deee" phrases in the removal doc (rubric row C1, `docs/reviews/code-review-rubric-2026-12-06-docs-removal-followup-corrections.md:29`).

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:9,265-270`, `git diff 7c02808e 11645436`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- None.

### Unverifiable
- None.

Residues named in Scope fields, not findings: the `_resolve_basename_in_dirs` docstring's "every reference" excludes empty-basename tokens (Claims 2, 16); the research doc's "four docs commits" omits three commits that add no net deletions (Claim 5); "Failure-pattern grep: none" is a relevance judgment over eight keyword hits (Claim 10).

## Goal-Alignment Note

The branch's goal is to correct five stale statements with no behaviour change. All five corrections now state what the code and history show: the docstring matches the lookup's control flow (probe-confirmed), the hook comment matches the absence of any pairing consumer, row 93's counts reproduce exactly, and the removal doc's FP number and 36f4deee clauses match the failure-pattern log and the commit. The only code-file changes are a docstring and comment lines; the live-verify gate does not apply to them (probe-confirmed). No new stale statement was introduced. Nothing here blocks merge.
