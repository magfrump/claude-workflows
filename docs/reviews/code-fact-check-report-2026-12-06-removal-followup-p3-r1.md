Commit: 3d202192

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-followup-corrections`)
**Scope:** branch `docs/removal-followup-corrections`, full branch `680e0daa..3d202192` (pass 3, final confirming pass, replicate r1); `docs/reviews/` context only; commit messages of 7c02808e, 11645436, 3d202192
**Checked:** 2026-12-06
**Total claims checked:** 16
**Summary:** 15 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read; Claim 6 resembles its "specific measured value quoted from an artifact set that does not contain it" class (the "All 85 tests" entry, first seen 2026-09-12) but is a qualifier slip, not a fabrication, so nothing is appended.

Execution logs for this replicate are in `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-3/fc1/` (`git-counts.txt`, `probe.py` + `probe-out.txt`, `gate-hook-only.txt`, `gate-control.txt`).

---

## Claim 1: "a size-cap waiver for this 11,010-line deletion (removal commit 9c392ac1, 10,764 of those lines in its 33 deleted files; corrected 2026-12-06 from the 2026-12-03 estimate of ~10,600)"

**Location:** `docs/decisions/log.md:116`
**Type:** Reference / Configuration
**Legibility-target:** owner reading the decision log
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 11,010 total, the 10,764/33 deleted-file count for 9c392ac1, and that the 2026-12-03 research doc estimated about 10,600; does not establish the merge dc54a442's own count (11,016, which the row does not cite) or re-read the rest of row 93.

Command (cwd the worktree, 2026-12-07T05:28:58Z, exit 0, output in `git-counts.txt`): `git diff --shortstat 9c392ac1^ 9c392ac1` → ` 60 files changed, 101 insertions(+), 11010 deletions(-)`; `git show --numstat --format= --diff-filter=D 9c392ac1` summed → `33 10764`. The estimate: `docs/working/research-2026-12-03-retire-self-improvement-research.md:204` "The deletions above come to about 10,600 counted lines".

**Evidence:** `docs/decisions/log.md:116`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:204`, `git-counts.txt`

---

## Claim 2: "The code runs lookup (2) after (1) for every token with a non-empty basename (the function's one `continue` skips only an empty one, which names no file); (1) only runs for a plain path token, so (2) is the only lookup that resolves a `$VAR` path."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:11-15`
**Type:** Behavioral
**Legibility-target:** reviewer of the hermeticity-lint docstring change
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the control flow of `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:561-603`, read whole) for the four token shapes probed; does not establish what `_shell_refs` emits for every shell construct.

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
(excerpt ends :602; enclosing `_resolve_basename_in_dirs` continues to :603 `return out` — read). The only `continue` in the function is at :597. Probe (`probe.py`, cwd the scratch dir, 2026-12-07T05:28:16Z, exit 0, `probe-out.txt`): a `$BATS_TEST_DIRNAME/../scripts/skill-usage-report.sh` token resolves with `search_dirs=["scripts"]` and resolves to nothing with `search_dirs=[]`; a plain relative token resolves twice (once per lookup); `load foo/` resolves to nothing.

**Evidence:** `scripts/hermeticity-lint:561-603`, `probe-out.txt`

---

## Claim 3: "FP-023 is `bw02-run-bang-assertion-ambiguous-without-version-floor`; FP-168 is `bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion`" (and the removal doc's lines 135, 139 used FP-023)

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:16-19`
**Type:** Reference
**Legibility-target:** reviewer of the research-doc corrections
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries' symptom slugs and the pre-change line numbers at 680e0daa; does not establish anything else about those entries.

`docs/failure-patterns.md:165` "**FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor"; `:310` "**FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion". `git show 680e0daa:docs/working/research-2026-12-06-retire-self-improvement-removal.md` has FP-023 at lines 135 and 139.

**Evidence:** `docs/failure-patterns.md:165`, `docs/failure-patterns.md:310`

---

## Claim 4: "Commit 36f4deee changed `CLAUDE.md` line 10 by adding "live ones:" and "(`scripts/lite-review.py` does not pass it yet)"; the removal research doc (lines 20-21, 117-124) lists only pass 1's three additions."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:20-22`
**Type:** Reference
**Legibility-target:** reviewer of the research-doc corrections
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 36f4deee's `CLAUDE.md` diff (one line, exactly those two insertions) and the pre-change doc's lines; does not establish the accuracy of the CLAUDE.md rule's content.

`git show 36f4deee -- CLAUDE.md` changes line 10 only: `call (\`scripts/lite-review.py\`, ...` → `call (live ones: \`scripts/lite-review.py\`, ...` and `--strict-mcp-config\` does;` → `--strict-mcp-config\` does (\`scripts/lite-review.py\` does not pass it yet);`. Pre-change doc line 20: "plus three clauses review pass 1"; line 118: "review pass 1: Bash counts as a write tool ...".

**Evidence:** `CLAUDE.md:10`, `git show 36f4deee -- CLAUDE.md`

---

## Claim 5: "`git diff --shortstat 9c392ac1^ 9c392ac1` gives 11,010 deletions; ... summed, gives 10,764 lines in 33 deleted files. ... `git diff --shortstat dc54a442^1 dc54a442`, gives 11,016 deletions"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:23-27`
**Type:** Reference
**Legibility-target:** reviewer of the row-93 count
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three counts; the explanation of the 11,016 figure is Claim 6.

Same run as Claim 1 (`git-counts.txt`): ` 89 files changed, 7621 insertions(+), 11016 deletions(-)` for the merge.

**Evidence:** `git-counts.txt`

---

## Claim 6: "because the merge also carries the eight commits after 9c392ac1 (docs fixes, review artifacts and the handoff marker), three of which delete lines"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:27-28`
**Type:** Reference
**Legibility-target:** reviewer of the row-93 count
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit count and each commit's deletions; establishes that three commits delete lines that existed before the branch; does not attribute each of the six extra net deletions line by line.

The eight-commit count holds: `git log --oneline dc54a442^1..dc54a442^2` lists nine commits, 9c392ac1 plus eight after it, and `dc54a442^1..dc54a442` merge-base is `d077d614` = `9c392ac1^`. But per-commit deletions (`git-counts.txt`) are: `82fb31b8 deletions=1`, `22134b18 deletions=4`, `36f4deee deletions=21`, `30aa4603 deletions=41`, the rest 0 — four commits delete lines, not three. 22134b18's four deletions are in `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md`, a file the branch itself added in a3740e8f, so they do not show in the merge diff. The six extra net deletions fall in pre-branch files touched by 30aa4603, 36f4deee and 82fb31b8 (paraphrased — no quote available because the attribution comes from a per-file numstat comparison of `d077d614..9c392ac1` against `d077d614..dc54a442^2`: `guides/cross-project-setup.md`, `scripts/hermeticity/adapters/README.md`, `scripts/lite-review.py`, the removal brief). Precise version: "three of which delete lines that existed before the branch" (a fourth, 22134b18, deletes only lines the branch had added). Conclusion (the eight commits explain 11,016 vs 11,010) is right.

**Evidence:** `git-counts.txt`, `docs/working/research-2026-12-06-removal-followup-corrections.md:26-30`

---

## Claim 7: "`git grep skill_completed` outside `docs/working/` and `docs/reviews/` (reports and logs, no code) finds only the hook, its bats file and the spike doc; `scripts/skill-usage-report.sh` groups every event by (event, name) and counts. Confirmed: nothing pairs them."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:31-34`
**Type:** Architectural
**Legibility-target:** reviewer of the hook comment change
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consumers inside this repo (git-tracked files); does not establish that no out-of-repo consumer reads `~/.claude/logs/usage.jsonl`.

`git grep -n -e skill_completed -e agent_completed -- ':!docs/working' ':!docs/reviews'` hits only `docs/spikes/invocation-logger-hook-point.md`, `hooks/log-usage-post.sh` and `test/hooks/log-usage-post.bats`. Inside the two excluded dirs the hits are `.md` reports and `.txt`/`.log` execution logs plus this unit's research doc (no code). `scripts/skill-usage-report.sh:115-119`: `key = $1 sep $2` / `count[key]++` over `[.event, .name, .ts, .project]`; `grep -n "completed\|duration\|pair"` over the 299-line script finds only the comment at :95.

**Evidence:** `scripts/skill-usage-report.sh:95-135`, `hooks/log-usage-post.sh:54,68`

---

## Claim 8: "`hooks/live-verify-gate.sh` gates only `devcontainer-config/` paths (its `enforcement` and `host_tools` patterns), so it exits before any check for this hook."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:46-51`
**Type:** Behavioral
**Legibility-target:** reviewer deciding whether a `Live-verified:` trailer is owed
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate's behaviour on a commit staging only `hooks/log-usage-post.sh`; does not establish its behaviour for other paths or under `CC_LIVE_VERIFY_GATE_DISABLE`.

`hooks/live-verify-gate.sh:116` `enforcement='^devcontainer-config/(...)'`, `:124` `host_tools='^devcontainer-config/(...)'`, `:128` `[ -n "$touched" ] || exit 0`. Execution (cwd a fresh temp repo under the scratch dir, 2026-12-07T05:28:51Z): `echo '{"tool_input":{"command":"git commit -m x"}}' | timeout 30 bash hooks/live-verify-gate.sh` with only `hooks/log-usage-post.sh` staged → exit 0, empty output (`gate-hook-only.txt`); control with `devcontainer-config/Dockerfile` also staged → exit 2, "BLOCKED: this commit changes the cc-isolated boundary" (`gate-control.txt`).

**Evidence:** `hooks/live-verify-gate.sh:113-128`, `gate-hook-only.txt`, `gate-control.txt`

---

## Claim 9: "Hermeticity-lint: the source list's replacement wording for the item's line, plus the continuation line reworded to "which (1) cannot resolve literally""

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:52-54`
**Type:** Reference
**Legibility-target:** reviewer of the hermeticity-lint docstring change
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match between the edit and the source list's wording; does not establish the wording's truth (Claim 14).

`docs/working/research-2026-12-06-removal-stale-comments.md:38` gives "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable", which `scripts/hermeticity-lint:569-570` carries verbatim; `:571` now reads "which (1) cannot resolve".

**Evidence:** `docs/working/research-2026-12-06-removal-stale-comments.md:38`, `scripts/hermeticity-lint:569-572`

---

## Claim 10: "`bats test/hooks/log-usage-post.bats` (the only bats file naming `hooks/log-usage-post.sh`)"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:60-61`
**Type:** Architectural
**Legibility-target:** reviewer checking test coverage
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked `.bats` files; does not establish that the listed commands pass (the doc lists them, it does not report results).

`git grep -l "log-usage-post" -- '*.bats'` → `test/hooks/log-usage-post.bats` only.

**Evidence:** `test/hooks/log-usage-post.bats`

---

## Claim 11: "(Later correction, 2026-12-06: commit 36f4deee, which addressed review pass 2, added two more clauses, "live ones:" before the list of calls and "(`scripts/lite-review.py` does not pass it yet)" after the `--strict-mcp-config` clause. ...)" (both notes)

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:21-24`, `docs/working/research-2026-12-06-retire-self-improvement-removal.md:127-130`
**Type:** Reference
**Legibility-target:** later reader of the removal research record
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit, its pass, the two clauses and their positions; does not re-verify the rule's own content.

36f4deee's subject: "docs: address review pass 2 (search_dirs wording, citations, counts)"; its `CLAUDE.md` diff is the two insertions quoted in Claim 4, "live ones:" before `scripts/lite-review.py` in the call list and the parenthetical directly after "`--strict-mcp-config` does". Current `CLAUDE.md:10` holds both.

**Evidence:** `CLAUDE.md:10`, `git show 36f4deee`

---

## Claim 12: "Failure-pattern grep: FP-008, FP-168, FP-024" and "(Later correction, 2026-12-06: FP-168, not FP-023 as first written, is the bare `! grep` entry; FP-023 is a `run !` assertion without a version floor.)" and "FP-168 (a bare `! grep` in bats cannot fail the test)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:141-148`
**Type:** Reference
**Legibility-target:** later reader of the removal research record
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP numbers and descriptions; does not establish that the grep keywords would surface exactly these three entries.

As Claim 3: `docs/failure-patterns.md:165` (FP-023, `run-bang ... without-version-floor`) and `:310` (FP-168, `bare-bang-grep-cannot-fail-a-bats-test`). FP-008 (`:150`, dangling-reference-after-removal) and FP-024 (`:166`, lint-gate-green-having-scanned-zero-files) match their bullets.

**Evidence:** `docs/failure-patterns.md:150,165,166,310`

---

## Claim 13: "Pairing: no consumer pairs these with their pre-events today; scripts/skill-usage-report.sh counts them by event and name. A consumer that pairs them would match by (name, project, branch) ..."

**Location:** `hooks/log-usage-post.sh:13-17`
**Type:** Architectural
**Legibility-target:** maintainer of the usage hooks
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers in-repo consumers and skill-usage-report's grouping key; the "would match" sentence is a recipe, not a claim; does not establish absence of out-of-repo consumers.

Same evidence as Claim 7: `scripts/skill-usage-report.sh:115-116` `key = $1 sep $2` / `count[key]++` where `$1,$2` are `.event, .name`; no other tracked code names `skill_completed` or `agent_completed`.

**Evidence:** `hooks/log-usage-post.sh:1-17`, `scripts/skill-usage-report.sh:110-135`

---

## Claim 14: "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable (...), which (1) cannot resolve literally."

**Location:** `scripts/hermeticity-lint:569-572`
**Type:** Behavioral
**Legibility-target:** maintainer of the hermeticity lint
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every token naming a file (non-empty basename) and the `$VAR` case; "every reference" does not cover a token with an empty basename (e.g. `load foo/`), which `:596-597` skips and which names no file.

See Claim 2's quote and probe. (1) is guarded by `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)` (`:586`), which rejects `$`, `{` and `"`, so a variable-built path reaches only (2); the probe resolved such a token only when `search_dirs` was non-empty.

**Evidence:** `scripts/hermeticity-lint:561-603`, `probe-out.txt`

---

## Claim 15: 7c02808e message: "hermeticity-lint docstring (search_dirs is additive), log-usage-post.sh pairing comment, decision-log row 93 measured counts, and dated corrections in the removal research doc (FP-168, the two clauses 36f4deee added)." / "Notes: row 93 cites 9c392ac1's 11,010 deletions; the brief's merge-diff command gives 11,016 (it includes the unit's docs commits)."

**Location:** commit 7c02808e
**Type:** Reference
**Legibility-target:** reader of git log
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files the commit touched and the two counts; "the unit's docs commits" is loose (the eight commits include review-artifact and handoff commits, see Claim 6) but not wrong in direction.

`git show --stat 7c02808e`: `docs/decisions/log.md`, the new research doc, the removal research doc, `hooks/log-usage-post.sh`, `scripts/hermeticity-lint`. Counts as Claims 1 and 5.

**Evidence:** `git show --stat 7c02808e`, `git-counts.txt`

---

## Claim 16: 11645436 "Fact-check pass 1 (k=1): one doc-only Incorrect and two Mostly Accurate, all in this unit's research doc; plus the 36f4deee attribution in the correction notes." and 3d202192 "Pass 2 (k=3, full branch): 16 verified, 2 Mostly Accurate, both wording in this unit's research doc."

**Location:** commits 11645436, 3d202192
**Type:** Reference
**Legibility-target:** reader of git log
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tallies against the pass reports and what each commit edited; does not re-judge those reports' verdicts.

`docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:9` "11 verified, 2 mostly accurate, 0 stale, 1 incorrect"; its attention list cites only `docs/working/research-2026-12-06-removal-followup-corrections.md` lines. 11645436 also edits the removal doc's two notes to "commit 36f4deee, which addressed review pass 2". `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final.md` header: "16 verified, 2 mostly accurate, 0 stale, 0 incorrect", k=3, both Mostly Accurate at the research doc's `:11-14` and `:25-28`; 3d202192 edits those lines.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:8-9,262-270`, `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final.md:1-40`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-06-removal-followup-corrections.md:28`): four of the eight commits delete lines (82fb31b8 1, 22134b18 4, 36f4deee 21, 30aa4603 41); say "three of which delete lines that existed before the branch" (22134b18 deletes only lines in a review rubric the branch itself added).

### Unverifiable
(none)

---

## Goal-Alignment Note

- **Success criterion (verbatim):** "A code-fact-check report saved to docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p3-rN.md in that worktree, per the code-fact-check skill, with a `Commit: 3d202192` line at the top, and the report returned in your final message."
- **Answered:** all six claim groups the brief named (docstring, hook comment, row 93, removal-doc corrections, this unit's research doc incl. lookup wording / eight commits / gate scope, three commit messages) are verdicted; one Mostly accurate (Claim 6, deleting-commit count), none Incorrect.
- **Out of scope:** `docs/reviews/` files as claims; out-of-repo consumers of `usage.jsonl`; running the bats suites the research doc lists (it lists them, it does not claim results); "Failure-pattern grep: none" (a judgment).
- **Escalate:** none.
