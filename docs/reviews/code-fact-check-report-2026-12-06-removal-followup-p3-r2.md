Commit: 3d202192

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-followup-corrections`)
**Scope:** branch `docs/removal-followup-corrections`, full branch `680e0daa..3d202192` (pass 3, final confirming pass, replicate r2 of k=3), plus the commit messages of 7c02808e, 11645436 and 3d202192; `docs/reviews/` read as context only
**Checked:** 2026-12-06
**Total claims checked:** 19
**Summary:** 18 verified, 0 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read; no claim below matches a logged pattern (every symbol, commit and file named exists). The one Incorrect is a miscount, not a fabrication, so nothing is appended to the log.

Execution logs (not under `docs/reviews/`, because the brief allows editing only this report): `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-3/fc2/` (`bats.txt`, `lint.txt`, `gate/out1.txt`, `gate/out2.txt`). Every command below ran under `timeout` and had exited before this report was written.

---

## Claim 1: "a size-cap waiver for this 11,010-line deletion (removal commit 9c392ac1, 10,764 of those lines in its 33 deleted files; corrected 2026-12-06 from the 2026-12-03 estimate of ~10,600)"

**Location:** `docs/decisions/log.md:116`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three numbers (11,010 total deletions of 9c392ac1, 10,764 lines in 33 deleted files, the ~10,600 estimate in the 2026-12-03 research doc); does not establish that 11,010 is the right figure for the size-cap rule's own counting method (the merge diff gives 11,016, see Claim 6).
**Legibility-target:** a later reader of decision-log row 93 checking the waiver's size.

Executed in the worktree at 2026-12-07T05:27Z (output inline in the session; re-runnable): `git diff --shortstat 9c392ac1^ 9c392ac1` printed `60 files changed, 101 insertions(+), 11010 deletions(-)`; `git show --numstat --format= --diff-filter=D 9c392ac1 | awk '{a+=$2; n++} END{print a, n}'` printed `10764 33`. The estimate: `docs/working/research-2026-12-03-retire-self-improvement-research.md:204` reads "The deletions above come to about 10,600 counted lines", and that file's last commit is dated 2026-12-03.

**Evidence:** `docs/decisions/log.md:116`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:204`, commit 9c392ac1

---

## Claim 2: "The code runs lookup (2) after (1) for every token with a non-empty basename (the function's one `continue` skips only an empty one, which names no file); (1) only runs for a plain path token, so (2) is the only lookup that resolves a `$VAR` path."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:11-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the control flow of `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:561-603`, whole function read); does not establish what tokens `_shell_refs` emits, nor that (2) finds anything when `search_dirs` is empty (it is non-empty in `scripts/hermeticity/adapters/bash.json`).

```python
# scripts/hermeticity-lint:585-603
    for tok in _shell_refs(text, cfg):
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

(excerpt elides the bodies of (1) and the inner loop at :589-593 and :599-602 — read; function ends :603 — read.) The `continue` at `:596-597` is the only one in the function, and it fires only on an empty basename. A `$VAR` token fails the `fullmatch` at `:588` (no `$` in the character class), so only (2) can resolve it.

**Evidence:** `scripts/hermeticity-lint:561-603`

---

## Claim 3: "FP-023 is `bw02-run-bang-assertion-ambiguous-without-version-floor`; FP-168 is `bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion`" and the removal doc "labelled the bare `! grep` pattern FP-023 (lines 135, 139)"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:16-19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two FP slugs and the pre-branch line numbers; does not assess whether FP-168 is the best-fitting entry beyond its slug.
**Legibility-target:** the next reader of the removal research doc's Gotchas.

`docs/failure-patterns.md:165`: "**FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor"; `:310`: "**FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion". At 680e0daa the removal doc read, line 135, "Failure-pattern grep: FP-008, FP-023, FP-024" and line 139, "- FP-023 (a bare `! grep` in bats is ambiguous)".

**Evidence:** `docs/failure-patterns.md:165`, `docs/failure-patterns.md:310`, `680e0daa:docs/working/research-2026-12-06-retire-self-improvement-removal.md:135-140`

---

## Claim 4: "Commit 36f4deee changed `CLAUDE.md` line 10 by adding "live ones:" and "(`scripts/lite-review.py` does not pass it yet)"; the removal research doc (lines 20-21, 117-124) lists only pass 1's three additions."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:20-22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 36f4deee's change to `CLAUDE.md` line 10 and the old doc text; does not establish that line 10 is unchanged since (checked: `git diff 36f4deee HEAD -- CLAUDE.md` is empty, so it is).
**Legibility-target:** a reader comparing the removal record with the live repo rule.

A word diff of `CLAUDE.md` line 10 at `36f4deee^` against `36f4deee` (run in the scratch dir, 2026-12-07T05:27Z) shows exactly two insertions: `[-(`scripts/lite-review.py`,-]{+(live ones: `scripts/lite-review.py`,+}` and `[-does;-]{+does (`scripts/lite-review.py` does not pass it yet);+}`. At 680e0daa the doc's line 20-21 read "plus three clauses review pass 1 added", and line 117-118 "with three additions from review pass 1". 36f4deee's subject is "docs: address review pass 2 (search_dirs wording, citations, counts)".

**Evidence:** `CLAUDE.md:10`, commit 36f4deee, `680e0daa:docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21,117-124`

---

## Claim 5: "Measured: `git diff --shortstat 9c392ac1^ 9c392ac1` gives 11,010 deletions; `git show --numstat --format= --diff-filter=D 9c392ac1`, summed, gives 10,764 lines in 33 deleted files."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:23-25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands' outputs; same runs as Claim 1.
**Legibility-target:** a reader re-deriving row 93's numbers.

Outputs: `60 files changed, 101 insertions(+), 11010 deletions(-)` and `10764 33` (see Claim 1).

**Evidence:** commit 9c392ac1

---

## Claim 6: "the brief's cited command, `git diff --shortstat dc54a442^1 dc54a442`, gives 11,016 deletions, because the merge also carries the eight commits after 9c392ac1 (docs fixes, review artifacts and the handoff marker)"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:26-28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 11,016 figure, the count and kinds of commits; does not cover the "three of which delete lines" clause (Claim 7).
**Legibility-target:** a reader reconciling the brief's command with row 93.

`git diff --shortstat dc54a442^1 dc54a442` printed `89 files changed, 7621 insertions(+), 11016 deletions(-)`. `git rev-list --count 9c392ac1..dc54a442^2` printed `8`, and each of the eight is a descendant of 9c392ac1: 053c9a62 (research doc), a3740e8f, dd782693, 22134b18 (`docs(reviews):`), 30aa4603, 36f4deee, 82fb31b8 (`docs:`), 38979e90 ("handoff: ready", empty). The merge-base of `dc54a442^1` and `^2` is `9c392ac1^` (d077d614), so the merge diff is the removal plus those eight.

**Evidence:** commits dc54a442, 9c392ac1..38979e90

---

## Claim 7: "three of which delete lines"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:28`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the per-commit deletion counts of the eight commits after 9c392ac1; does not change Claim 6 (11,016 and its cause stand).
**Legibility-target:** a reader attributing the six extra deletions in the merge diff.

`git show --shortstat --format= <c>` for each of the eight commits (2026-12-07T05:27Z) gives deletions in four of them, not three: 30aa4603 `41 deletions(-)`, 36f4deee `21 deletions(-)`, 22134b18 `4 deletions(-)`, 82fb31b8 `1 deletion(-)`. 22134b18's four are all in `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md` (`11	4` in its numstat), a file the branch itself added in a3740e8f (`git log --diff-filter=A`), so they do not reach the merge diff. That is presumably the count the sentence meant: three commits (30aa4603, 36f4deee, 82fb31b8) delete lines that are on main's side of the merge. Precise version: "four of which delete lines, three of them lines that predate the branch" — or drop the count. This clause is the one 3d202192 introduced to fix pass 2's commit-count finding. Low impact: no figure in row 93 depends on it.

**Evidence:** commits 30aa4603, 36f4deee, 22134b18, 82fb31b8, a3740e8f

---

## Claim 8: "the row cites the removal commit 9c392ac1, whose count (11,010) is the one the brief and the source list name"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:28-30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's and source list's figures; does not establish which command the brief intended.
**Legibility-target:** the reviewer of this unit against its brief.

Brief (`680e0daa:docs/working/briefs/2026-12-06-removal-followup-corrections.md`), acceptance item 4: "(11,010 lines deleted, 10,764 of them in deleted files: `git diff --shortstat dc54a442^1 dc54a442` ...)". Source list (`680e0daa:docs/working/research-2026-12-06-removal-stale-comments.md:41`): "the removal commit 9c392ac1 deleted 11,010 lines in all". Row 93 names 9c392ac1 (Claim 1).

**Evidence:** brief at 680e0daa, `docs/working/research-2026-12-06-removal-stale-comments.md:41`, `docs/decisions/log.md:116`

---

## Claim 9: "`git grep skill_completed` outside `docs/working/` and `docs/reviews/` ... finds only the hook, its bats file and the spike doc; `scripts/skill-usage-report.sh` groups every event by (event, name) and counts. Confirmed: nothing pairs them."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:31-34`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers in-repo readers of the completion events; does not establish anything about out-of-repo consumers of `~/.claude/logs/usage.jsonl`.
**Legibility-target:** a reader deciding whether a pairing consumer exists.

`git grep -l skill_completed -- ':!docs/working' ':!docs/reviews'` printed exactly `docs/spikes/invocation-logger-hook-point.md`, `hooks/log-usage-post.sh`, `test/hooks/log-usage-post.bats`. Grepping `_completed` outside `docs/` hits only the hook and its bats file. In the report script:

```awk
# scripts/skill-usage-report.sh:115-120
  'fromjson? | objects | select(.event and .name and ...) | [.event, .name, .ts, .project] | @tsv' "$USAGE_LOG" \
  | awk -F'\t' -v sep="$SEP" '{
      key = $1 sep $2
      count[key]++
```

(excerpt ends :120; the awk block continues to :135 with last-ts and project tracking — read; nothing in it reads `duration_ms` or pairs events.)

**Evidence:** `scripts/skill-usage-report.sh:105-135`, `hooks/log-usage-post.sh:54,68`

---

## Claim 10: "`hooks/live-verify-gate.sh` gates only `devcontainer-config/` paths (its `enforcement` and `host_tools` patterns), so it exits before any check for this hook."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:46-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate's file-set match and early exit for a staged `hooks/log-usage-post.sh`; does not cover the gate's documented blind spots (other worktrees, `git add && git commit`), which do not bear on this claim. The sentence "The brief's item 5 assumed the comment-only narrowing was what let it through" is a reading of the brief, consistent with its "Comment lines only, so no `Live-verified:` trailer is needed".
**Legibility-target:** a later editor of this hook wondering whether a trailer is due.

```bash
# hooks/live-verify-gate.sh:116,124-128
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'
boundary_touched="$(printf '%s\n' "$files" | grep -E "$enforcement" | sort -u)"
host_touched="$(printf '%s\n' "$files" | grep -E "$host_tools" | sort -u)"
touched="$(printf '%s\n%s\n' "$boundary_touched" "$host_touched" | grep -v '^$' | sort -u)"
[ -n "$touched" ] || exit 0
```

Executed 2026-12-07T05:28:02Z in a throwaway repo under the scratch dir `gate/`: with a non-comment change to `hooks/log-usage-post.sh` staged, `printf '{"tool_input":{"command":"git commit -m x"}}' | timeout 20 bash hooks/live-verify-gate.sh` exited 0 with empty output (`gate/out1.txt`); control with `devcontainer-config/install.sh` also staged exited 2 with "BLOCKED: this commit changes the cc-isolated boundary" (`gate/out2.txt`).

**Evidence:** `hooks/live-verify-gate.sh:84-128`, scratch `gate/out1.txt`, `gate/out2.txt`

---

## Claim 11: "Hermeticity-lint: the source list's replacement wording for the item's line, plus the continuation line reworded to "which (1) cannot resolve literally" so it reads on from it; docstring only."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:52-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hermeticity-lint diff; does not cover other files.
**Legibility-target:** the reviewer of this unit.

The branch diff to `scripts/hermeticity-lint` changes only docstring lines 569-572; line 569-570 match the source list's replacement text (`680e0daa:docs/working/research-2026-12-06-removal-stale-comments.md:38`) and line 571 reads "(`source "$BATS_TEST_DIRNAME/../scripts/foo.sh"`), which (1) cannot resolve".

**Evidence:** `scripts/hermeticity-lint:569-572`, `docs/working/research-2026-12-06-removal-stale-comments.md:38`

---

## Claim 12: "`bats test/hermeticity-lint.bats`, `bats test/hooks/log-usage-post.bats` (the only bats file naming `hooks/log-usage-post.sh`), `scripts/hermeticity-lint --root .`."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:59-61`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the bats file is the only one naming the hook and that the three commands pass at 3d202192; does not cover the rest of the suite.
**Legibility-target:** the reviewer re-running the unit's verification.

`git grep -l 'log-usage-post' -- '*.bats'` printed only `test/hooks/log-usage-post.bats`. At 2026-12-07T05:28:24Z in the worktree: `timeout 300 bats test/hermeticity-lint.bats test/hooks/log-usage-post.bats` exit 0, last line "ok 66 post-event name matches pre-event name for the same skill" (`bats.txt`); `timeout 120 scripts/hermeticity-lint --root .` exit 0 (`lint.txt`).

**Evidence:** scratch `bats.txt`, `lint.txt`

---

## Claim 13: "*(Later correction, 2026-12-06: commit 36f4deee, which addressed review pass 2, added two more clauses, "live ones:" before the list of calls and "(`scripts/lite-review.py` does not pass it yet)" after the `--strict-mcp-config` clause. `CLAUDE.md` line 10 is the source of truth for the wording.)*"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:21-24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two clauses, their positions and 36f4deee's role; same word diff as Claim 4.
**Legibility-target:** the next reader of the removal record.

"live ones:" sits immediately before `scripts/lite-review.py`, the first call listed; "(`scripts/lite-review.py` does not pass it yet)" follows "`--strict-mcp-config` does" (word diff in Claim 4).

**Evidence:** `CLAUDE.md:10`, commit 36f4deee

---

## Claim 14: the same correction note at the "`CLAUDE.md` line 10." design-choice paragraph

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:127-130`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 13.
**Legibility-target:** as Claim 13.

Same wording as Claim 13 ("commit 36f4deee, which addressed review pass 2, added two more clauses, "live ones:" before the list of calls and "(`scripts/lite-review.py` does not pass it yet)" after the `--strict-mcp-config` clause").

**Evidence:** `CLAUDE.md:10`, commit 36f4deee

---

## Claim 15: "FP-168, not FP-023 as first written, is the bare `! grep` entry; FP-023 is a `run !` assertion without a version floor." and "FP-168 (a bare `! grep` in bats cannot fail the test)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:141-148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the slug match; same evidence as Claim 3.
**Legibility-target:** the next reader of the removal record's Gotchas.

`docs/failure-patterns.md:310` slug "bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion"; `:165` slug "bw02-run-bang-assertion-ambiguous-without-version-floor".

**Evidence:** `docs/failure-patterns.md:165,310`

---

## Claim 16: "Pairing: no consumer pairs these with their pre-events today; scripts/skill-usage-report.sh counts them by event and name."

**Location:** `hooks/log-usage-post.sh:13-17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers in-repo consumers (same grep and code as Claim 9); does not establish anything about consumers outside this repo. The rest of the comment ("A consumer that pairs them would match by ...") is a conditional recipe, not a checkable claim.
**Legibility-target:** a maintainer of the usage hooks or a would-be consumer of the completion events.

See Claim 9: `scripts/skill-usage-report.sh:117-120` keys `count[key]++` on `$1 sep $2` (event, name); no other in-repo code names `skill_completed` or `agent_completed`.

**Evidence:** `hooks/log-usage-post.sh:9-17`, `scripts/skill-usage-report.sh:105-135`

---

## Claim 17: "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable (`source "$BATS_TEST_DIRNAME/../scripts/foo.sh"`), which (1) cannot resolve literally."

**Location:** `scripts/hermeticity-lint:569-572`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that (2) runs in addition to (1) and is the only path for a variable-built token; does not cover the edge where a token's basename is empty (skipped at `:596-597`, names no file) or a basename that itself holds a `$VAR` (neither lookup resolves it); nor `_shell_refs`' token selection.
**Legibility-target:** a maintainer of `scripts/hermeticity-lint` or of `bash.json`'s `search_dirs`.

Same function body as Claim 2 (`scripts/hermeticity-lint:585-603`): (2) is not inside an `else` of (1), so it runs whether or not (1) matched; (1) requires `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)` at `:588`, which rejects `$`. For the docstring's example, `os.path.basename("$BATS_TEST_DIRNAME/../scripts/foo.sh")` is `foo.sh`, which (2) looks up under `scripts` (listed in `bash.json`'s `search_dirs`). `scripts/hermeticity/adapters/bash.json` already says the same ("The lookup is additive, not a fallback").

**Evidence:** `scripts/hermeticity-lint:561-603`, `scripts/hermeticity/adapters/bash.json:25-31`

---

## Claim 18: Commit 7c02808e message — "hermeticity-lint docstring (search_dirs is additive), log-usage-post.sh pairing comment, decision-log row 93 measured counts, and dated corrections in the removal research doc (FP-168, the two clauses 36f4deee added)" and "row 93 cites 9c392ac1's 11,010 deletions; the brief's merge-diff command gives 11,016 (it includes the unit's docs commits)."

**Location:** commit 7c02808e
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against 7c02808e's stat and the counts; "the unit's docs commits" reads as all eight later commits (docs, review artifacts and the handoff), every one of which is docs-only.
**Legibility-target:** a reader of `git log` for this unit.

`git show --stat 7c02808e` touches exactly the five files named (log.md, the new research doc, the removal research doc, the hook, hermeticity-lint). Counts as in Claims 1 and 6.

**Evidence:** commit 7c02808e

---

## Claim 19: Commit 11645436 — "Fact-check pass 1 (k=1): one doc-only Incorrect and two Mostly Accurate, all in this unit's research doc; plus the 36f4deee attribution in the correction notes." and commit 3d202192 — "Pass 2 (k=3, full branch): 16 verified, 2 Mostly Accurate, both wording in this unit's research doc."

**Location:** commits 11645436, 3d202192
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts against the review artifacts and the files touched; does not re-judge the earlier passes' verdicts.
**Legibility-target:** a reader of `git log` auditing the review-fix loop.

`docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:9`: "**Summary:** 11 verified, 2 mostly accurate, 0 stale, 1 incorrect"; its Incorrect (Claim 7) and both Mostly Accurate (Claims 6, 8) are at `docs/working/research-2026-12-06-removal-followup-corrections.md`. 11645436 also rewords the removal doc's two notes from "review pass 2, commit 36f4deee, added" to "commit 36f4deee, which addressed review pass 2, added". `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final.md:9`: "**Summary:** 16 verified, 2 mostly accurate", both clusters located in this unit's research doc; the report records k=3.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:9,265-270`, `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final.md:1-40`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7** (`docs/working/research-2026-12-06-removal-followup-corrections.md:28`): "three of which delete lines" — four of the eight commits delete lines (30aa4603 41, 36f4deee 21, 22134b18 4, 82fb31b8 1); 22134b18's deletions are in a rubric file the branch added, so only three delete lines on main's side. Say "four of which delete lines, three of them lines that predate the branch", or drop the count.

### Stale
- None.

### Mostly Accurate
- None.

### Unverifiable
- None.

---

## Goal-Alignment Note

- **Success criterion (verbatim):** "A code-fact-check report saved to docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p3-rN.md in that worktree, per the code-fact-check skill, with a `Commit: 3d202192` line at the top, and the report returned in your final message."
- **Answered:** All six focus areas: the hermeticity-lint docstring (Claims 2, 17), the hook comment (Claims 9, 16), row 93's counts (Claims 1, 5), the FP and 36f4deee corrections (Claims 3, 4, 13-15), every factual statement in this unit's research doc including the reworded lookup sentence, the merge's commit count and the gate scope (Claims 2, 6-12), and the three commit messages (Claims 18, 19). One finding: Claim 7's "three of which delete lines" is a miscount.
- **Out of scope:** `docs/reviews/` artifacts as claims (used only to check commit-message counts); code quality; out-of-repo consumers of the usage log.
- **Escalate:** None. Claim 7 is a one-word doc fix with no effect on any figure in row 93.
