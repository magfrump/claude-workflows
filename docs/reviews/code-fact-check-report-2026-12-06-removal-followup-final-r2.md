Commit: 11645436

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-followup-corrections`)
**Scope:** branch `docs/removal-followup-corrections`, full branch `680e0daa..11645436` (final confirming pass, replicate 2 of 3); files under `docs/reviews/` treated as context only; commit messages of 7c02808e and 11645436 included
**Checked:** 2026-12-06
**Total claims checked:** 20
**Summary:** 18 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first; no claim below matches a logged pattern.

Execution provenance (all runs by this replicate; captured output in the scratch dir
`/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-2/fc2/`, abbreviated `FC2/` below; every process exited before this report was written):

| Run | Command | cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 60 python3 -I probe1.py <worktree>` (loads `scripts/hermeticity-lint`, calls `_shell_refs` and `_resolve_basename_in_dirs` on three token shapes and with empty `search_dirs`) | `FC2/` | 0 | 2026-12-07T05:21:30Z | `FC2/probe1-out.txt` (script `FC2/probe1.py`) |
| E2 | `USAGE_LOG_FILE=$PWD/usage.jsonl SKILLS_DIR=$PWD/none WORKFLOWS_DIR=$PWD/none timeout 60 bash <worktree>/scripts/skill-usage-report.sh` on a 3-line log (one `skill`, two `skill_completed`) | `FC2/` | 0 | 2026-12-07T05:21:42Z | `FC2/report-out.txt` (input `FC2/usage.jsonl`) |
| E3 | `timeout 300 bats test/hooks/log-usage-post.bats` | worktree | 0 (14 ok) | 2026-12-07T05:22:34Z | `FC2/bats-hook.txt` |
| E4 | `timeout 300 scripts/hermeticity-lint --root .` | worktree | 0 | 2026-12-07T05:22:34Z | `FC2/hlint.txt` |
| E5 | `timeout 500 bats test/hermeticity-lint.bats` | worktree | 0 (52 ok, 0 not ok) | 2026-12-07T05:22:51Z | `FC2/bats-hlint.txt` |
| G1 | `git diff --shortstat 9c392ac1^ 9c392ac1`; `git diff --shortstat dc54a442^1 dc54a442`; `git show --numstat --format= --diff-filter=D 9c392ac1 \| awk '{s+=$2;n++} END{print n,s}'`; per-commit `git diff --shortstat` over `9c392ac1..dc54a442^2` | worktree | 0 | 2026-12-07T05:21Z | quoted inline (Claims 1, 2, 8, 9) |

---

## Claim 1: "a size-cap waiver for this 11,010-line deletion (removal commit 9c392ac1 ..."

**Location:** `docs/decisions/log.md:116`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the deletion count of removal commit 9c392ac1 against its first parent; does not establish the count for the merge dc54a442 (11,016, see Claim 9) or anything about the waiver's terms.
**Legibility-target:** for-future-reader

G1 output: `git diff --shortstat 9c392ac1^ 9c392ac1` → ` 60 files changed, 101 insertions(+), 11010 deletions(-)`. `git log -1 9c392ac1` subject: `chore: retire and remove the self-improvement loop (Q-423 [2])`.

**Evidence:** `docs/decisions/log.md:116`; G1

---

## Claim 2: "10,764 of those lines in its 33 deleted files"

**Location:** `docs/decisions/log.md:116`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the summed deletion column of 9c392ac1's `--diff-filter=D` numstat; does not establish which files those are (not claimed).
**Legibility-target:** for-future-reader

G1 output of the numstat sum: `33 10764`.

**Evidence:** `docs/decisions/log.md:116`; G1

---

## Claim 3: "corrected 2026-12-06 from the 2026-12-03 estimate of ~10,600"

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the 2026-12-03 research doc and the row's prior text both said ~10,600; does not establish anything about the date beyond the commit date of 7c02808e (2026-12-06).
**Legibility-target:** for-future-reader

`docs/working/research-2026-12-03-retire-self-improvement-research.md:204`: "The deletions above come to about 10,600 counted lines"; the row at 680e0daa read "with a size-cap waiver for this ~10,600-line deletion" (`git show 680e0daa:docs/decisions/log.md`, line 116).

**Evidence:** `docs/working/research-2026-12-03-retire-self-improvement-research.md:204,329,342`; `docs/decisions/log.md:116`

---

## Claim 4: "All five items still hold at 680e0daa; none is dropped."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:9`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each of the five stale texts existed at 680e0daa at the cited lines; does not establish the per-item reasoning (Claims 5-11 do).
**Legibility-target:** for-reviewer

At 680e0daa: `scripts/hermeticity-lint:569` "2. BASENAME IN `search_dirs`, as the fallback for a path built from a variable"; `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135` "Failure-pattern grep: FP-008, FP-023, FP-024" and `:139` "- FP-023 (a bare `! grep` in bats is ambiguous)"; `:20` "plus three clauses review pass 1" and `:117` "with three additions from"; `hooks/log-usage-post.sh:13` "# Pairing: consumers match by (name, project, branch) and pick the most recent"; `docs/decisions/log.md:116` "~10,600-line deletion" (all via `git show 680e0daa:<path>`).

**Evidence:** the five paths above at 680e0daa

---

## Claim 5: "The code runs lookup (2) for every token, after (1), with no `continue` between them; (1) only runs for a plain path token, so (2) is the only lookup that resolves a `$VAR` path."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:11-14`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the control flow of `_resolve_basename_in_dirs` (whole function, `scripts/hermeticity-lint:561-603`); does not establish behaviour of `_shell_refs`' tokenizer beyond the three shapes E1 ran.
**Legibility-target:** for-reviewer

The mechanism is right, but there is a literal `continue` between (1) and (2):

```python
# scripts/hermeticity-lint:586-603
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            ...
                    out.append(cand.resolve())

        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
```

So (2) is skipped for a token whose basename is empty (e.g. ending in `/`). The point the doc makes, that a successful (1) does not skip (2), holds: E1 shows `source ../scripts/confine-tests.sh` resolving `['scripts/confine-tests.sh', 'scripts/confine-tests.sh']`, once from each lookup. A `$VAR` token fails the `fullmatch` and resolves only through (2): `source "$BATS_TEST_DIRNAME/../scripts/confine-tests.sh"` → `['scripts/confine-tests.sh']`, and `[]` with empty `search_dirs` (E1). Precise version: "no `continue` after a successful (1); (2) is skipped only when the token's basename is empty".

**Evidence:** `scripts/hermeticity-lint:561-603`; `FC2/probe1-out.txt`

---

## Claim 6: "FP-023 is `bw02-run-bang-assertion-ambiguous-without-version-floor`; FP-168 is `bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion`."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:15-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries' symptom slugs; does not establish that FP-168 is the best-fitting entry for the anchor (judgment, not claim).
**Legibility-target:** for-reviewer

`docs/failure-patterns.md:165`: "- **FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor"; `docs/failure-patterns.md:310`: "- **FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion".

**Evidence:** `docs/failure-patterns.md:165,310`

---

## Claim 7: "Commit 36f4deee changed `CLAUDE.md` line 10 by adding "live ones:" and "(`scripts/lite-review.py` does not pass it yet)"; the removal research doc (lines 20-21, 117-124) lists only pass 1's three additions."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:19-21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the full `CLAUDE.md` hunk of 36f4deee (one line changed, two insertions and nothing else) and that no later commit on this worktree's history touched that line; does not establish that pass 1 added exactly three clauses (not re-derived here).
**Legibility-target:** for-reviewer

`git show 36f4deee -- CLAUDE.md`: the `-` line reads "A headless `claude -p` call (`scripts/lite-review.py`, ..." and the `+` line "A headless `claude -p` call (live ones: `scripts/lite-review.py`, ..." with "`--strict-mcp-config` does (`scripts/lite-review.py` does not pass it yet);" in place of "`--strict-mcp-config` does;"; the rest of the line is unchanged. `git log 36f4deee..HEAD -- CLAUDE.md` is empty and worktree `CLAUDE.md:10` equals the `+` line. 36f4deee's subject: "docs: address review pass 2 (search_dirs wording, citations, counts)", so "addressed review pass 2" (the review itself is dd782693) is right.

**Evidence:** `CLAUDE.md:10`; commit 36f4deee; `docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21,117-124` at 680e0daa

---

## Claim 8: "`git diff --shortstat 9c392ac1^ 9c392ac1` gives 11,010 deletions; `git show --numstat --format= --diff-filter=D 9c392ac1`, summed, gives 10,764 lines in 33 deleted files."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:22-25`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands' output as of 11645436's history; does not establish anything about the brief's own wording.
**Legibility-target:** for-reviewer

G1: `11010 deletions(-)` and `33 10764`.

**Evidence:** G1

---

## Claim 9: "the brief's cited command, `git diff --shortstat dc54a442^1 dc54a442`, gives 11,016 deletions, because the merge also carries the unit's four docs commits"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:26-29`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 11,016 figure and the reason it differs from 11,010; does not establish a per-commit attribution of the six extra net deletions (net diffs are not additive).
**Legibility-target:** for-future-reader

G1: `git diff --shortstat dc54a442^1 dc54a442` → ` 89 files changed, 7621 insertions(+), 11016 deletions(-)`, equal to `git diff --shortstat 9c392ac1^ dc54a442^2`. The merge carries eight commits after 9c392ac1, not four: `git log --oneline dc54a442^1..dc54a442^2` lists four `docs:` commits (053c9a62, 30aa4603, 36f4deee, 82fb31b8), three `docs(reviews):` commits (a3740e8f, dd782693, 22134b18) and the empty `handoff: ready` (38979e90). The extra net deletions sit in files the `docs:` commits edited (`git diff --numstat 9c392ac1 dc54a442^2` lists deletions only in non-review paths such as `.shellcheckrc`, `scripts/health-check.sh`, `scripts/hermeticity/adapters/README.md`), so the mechanism is right; the count of commits carried is understated. Precise version: "because the merge also carries the unit's eight later commits (four of them `docs:` edits, which hold the extra deletions)".

**Evidence:** G1; `git log dc54a442^1..dc54a442^2`

---

## Claim 10: "`git grep skill_completed` outside `docs/working/` and `docs/reviews/` (reports and logs, no code) finds only the hook, its bats file and the spike doc"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:30-33`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked files on this branch for `skill_completed` and `agent_completed`; does not establish anything about untracked files or `~/.claude` outside the repo.
**Legibility-target:** for-reviewer

`git grep -l -e skill_completed -e agent_completed -- ':!docs/reviews' ':!docs/working'` → `docs/spikes/invocation-logger-hook-point.md`, `hooks/log-usage-post.sh`, `test/hooks/log-usage-post.bats`. Inside the two excluded dirs every hit is `.md`, `.txt` or `.log` (paraphrased — no quote available because the claim covers a 32-file listing; the listing has no `.sh`/`.py`/`.bats` path), so "reports and logs, no code" holds.

**Evidence:** `git grep` as above

---

## Claim 11: "`scripts/skill-usage-report.sh` groups every event by (event, name) and counts. Confirmed: nothing pairs them."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:33-34`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the report script's whole parse path (read end to end) and every tracked reader of the usage log; does not establish behaviour of consumers outside the repo.
**Legibility-target:** for-reviewer

```awk
# scripts/skill-usage-report.sh:115-118
  'fromjson? | objects | select(.event and .name and ...) | [.event, .name, .ts, .project] | @tsv' "$USAGE_LOG" \
  | awk -F'\t' -v sep="$SEP" '{
      key = $1 sep $2
      count[key]++
```

E2: two `skill_completed` lines and one `skill` line give `x skill_completed 2` and `x skill 1`; no duration or pairing output. The other tracked files naming the log (`hooks/log-usage.sh`, `hooks/lib/usage-common.sh`) write it; the script's only other passes read `.ts` bounds and `workflow` branches (read; the date-range and workflow-branch passes follow the counting pass).

**Evidence:** `scripts/skill-usage-report.sh:1-299`; `FC2/report-out.txt`

---

## Claim 12: "`hooks/live-verify-gate.sh` gates only `devcontainer-config/` paths (its `enforcement` and `host_tools` patterns), so it exits before any check for this hook."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:44-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate's file selection and its exit before the comment-only check for a commit touching only `hooks/log-usage-post.sh` (and the other files of this branch); does not establish the brief author's intent behind item 5 (the doc's "assumed" reading is interpretation).
**Legibility-target:** for-reviewer

```bash
# hooks/live-verify-gate.sh:116,124-128
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'
boundary_touched="$(printf '%s\n' "$files" | grep -E "$enforcement" | sort -u)"
host_touched="$(printf '%s\n' "$files" | grep -E "$host_tools" | sort -u)"
touched=...
[ -n "$touched" ] || exit 0
```

`comment_only_diff` is defined after this line and called only at `:191-192`, so for a non-`devcontainer-config/` file the gate exits first. Whole script read (`:1-250`).

**Evidence:** `hooks/live-verify-gate.sh:116-128,191-193`

---

## Claim 13: "Hermeticity-lint: the source list's replacement wording for the item's line, plus the continuation line reworded to "which (1) cannot resolve literally""

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:49-51`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the docstring edit against the source list's item 1; does not establish that the docstring is the only edit in the file (it is, per the diff).
**Legibility-target:** for-reviewer

Source list (`docs/working/research-2026-12-06-removal-stale-comments.md`, "For the dev cycle" item 1): "replace ... with "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable"". `scripts/hermeticity-lint:569-572` now reads that text, then "(`source "$BATS_TEST_DIRNAME/../scripts/foo.sh"`), which (1) cannot resolve / literally." (was "which cannot be resolved").

**Evidence:** `scripts/hermeticity-lint:569-572`; `docs/working/research-2026-12-06-removal-stale-comments.md` "For the dev cycle"

---

## Claim 14: "Failure-pattern grep: none (... no entry is about a comment or record left stale after a removal)"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the keyword grep over `docs/failure-patterns.md`; does not establish that no entry matches under other keywords.
**Legibility-target:** for-author

`grep -i -E 'stale.?comment|comment|estimate|record'` over the FP entries hits FP-025, FP-030, FP-070, FP-108, FP-182, FP-190, FP-201, FP-206 (paraphrased — no quote available because the eight slugs are long; none is about text left stale after a removal: e.g. FP-190 is a false comment about a swallowed awk failure, FP-108 a wrong denominator). Medium: "about" is a judgment over slugs.

**Evidence:** `docs/failure-patterns.md:167,172,212,250,324,332,343,348`

---

## Claim 15: "`bats test/hooks/log-usage-post.bats` (the only bats file naming `hooks/log-usage-post.sh`)" (Verification list)

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:57-59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "only bats file" claim and that the three listed commands pass at 11645436; does not establish the full suite.
**Legibility-target:** for-reviewer

`git grep -l 'log-usage-post' -- '*.bats'` → `test/hooks/log-usage-post.bats` only. E3 (14 ok), E4 ("139 test file(s) checked, no unstubbed network spawns."), E5 (52 ok, 0 not ok) all exit 0.

**Evidence:** `FC2/bats-hook.txt`, `FC2/hlint.txt`, `FC2/bats-hlint.txt`

---

## Claim 16: "commit 36f4deee, which addressed review pass 2, added two more clauses, "live ones:" before the list of calls and "(`scripts/lite-review.py` does not pass it yet)" after the `--strict-mcp-config` clause"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:21-24` and `:127-130`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both dated correction notes against 36f4deee's `CLAUDE.md` hunk (see Claim 7); does not establish the original paragraphs' other statements (not in the diff).
**Legibility-target:** for-future-reader

Same evidence as Claim 7: "(live ones: `scripts/lite-review.py`, ..." and "`--strict-mcp-config` does (`scripts/lite-review.py` does not pass it yet);" in `CLAUDE.md:10`, added by 36f4deee whose subject is "docs: address review pass 2 ...".

**Evidence:** `CLAUDE.md:10`; commit 36f4deee

---

## Claim 17: "FP-168, not FP-023 as first written, is the bare `! grep` entry; FP-023 is a `run !` assertion without a version floor." / "FP-168 (a bare `! grep` in bats cannot fail the test)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:141-143,147`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP labels and their glosses; does not establish that the indirect anchor's negative check is shaped as the bullet says (unchanged text).
**Legibility-target:** for-future-reader

See Claim 6 for `docs/failure-patterns.md:165,310`. FP-168's slug carries `vacuous`, so it also matches the line's keyword list (`hermeticity|anchor|vacuous|...`).

**Evidence:** `docs/failure-patterns.md:165,310`

---

## Claim 18: "Pairing: no consumer pairs these with their pre-events today; scripts/skill-usage-report.sh counts them by event and name."

**Location:** `hooks/log-usage-post.sh:13-14`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked consumers in this repo (Claims 10-11); the following conditional ("A consumer that pairs them would match by (name, project, branch) ...", `:14-17`) is guidance, checked only for feasibility — the event carries `name`, `project`, `branch` (`hooks/log-usage-post.sh:38` `'{ts:$ts,event:$event,name:$name,project:$project,branch:$branch}'`); does not establish consumers outside the repo.
**Legibility-target:** for-future-reader

See Claims 10 and 11 (E2, `git grep`).

**Evidence:** `hooks/log-usage-post.sh:1-45`; `scripts/skill-usage-report.sh:115-118`; `FC2/report-out.txt`

---

## Claim 19: "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable (`source "$BATS_TEST_DIRNAME/../scripts/foo.sh"`), which (1) cannot resolve literally."

**Location:** `scripts/hermeticity-lint:569-572`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that (2) runs whether or not (1) matched, and that only (2) resolves a `$VAR` path (E1); does not establish the residue that (2) is skipped for a token with an empty basename (`if not base: continue`, `:596-597`), an edge a docstring reader is unlikely to act on.
**Legibility-target:** for-future-reader

```python
# scripts/hermeticity-lint:584-603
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

E1: the `$BATS_TEST_DIRNAME` token resolves via (2) only, and to `[]` with no `search_dirs`; a plain token is resolved by both.

**Evidence:** `scripts/hermeticity-lint:561-603`; `FC2/probe1-out.txt`

---

## Claim 20: Commit messages of 7c02808e and 11645436

**Location:** commit 7c02808e; commit 11645436
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each message's stated contents against its diff and the pass-1 report; does not establish the pass-1 report's own verdicts.
**Legibility-target:** for-reviewer

7c02808e: "hermeticity-lint docstring (search_dirs is additive), log-usage-post.sh pairing comment, decision-log row 93 measured counts, and dated corrections in the removal research doc (FP-168, the two clauses 36f4deee added)" and Notes "row 93 cites 9c392ac1's 11,010 deletions; the brief's merge-diff command gives 11,016 (it includes the unit's docs commits)" — match the diff and G1. 11645436: "Fact-check pass 1 (k=1): one doc-only Incorrect and two Mostly Accurate, all in this unit's research doc; plus the 36f4deee attribution in the correction notes." — `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:9` "**Summary:** 11 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable", its three rows all at `docs/working/research-2026-12-06-removal-followup-corrections.md`, and rubric row C1 is the 36f4deee attribution; `git diff --stat 7c02808e 11645436` touches only those docs.

**Evidence:** `git log -2 --format=%B 11645436`; `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:9,265-270`; `docs/reviews/code-review-rubric-2026-12-06-docs-removal-followup-corrections.md:29`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-06-removal-followup-corrections.md:11-14`): "with no `continue` between them" is literally false — `if not base: continue` (`scripts/hermeticity-lint:596-597`) sits between (1) and (2); say "no `continue` after a successful (1)".
- **Claim 9** (`docs/working/research-2026-12-06-removal-followup-corrections.md:26-29`): the merge carries eight commits after 9c392ac1 (four `docs:`, three `docs(reviews):`, one empty handoff), not four; the mechanism (later docs edits add net deletions) is right.

### Unverifiable
(none)

---

## Goal-Alignment Note

The branch's goal is a docs/comment-only correction of five stale statements. All five corrected statements (Claims 1-3, 16-19) verify against code and history, two by execution, and the three named tests pass. The two Mostly accurate rows are both in this unit's own research doc, are wording-level, and neither touches a corrected file or would mislead a reader acting on the five corrections; neither blocks the merge. No behaviour change was found in the diff (`scripts/hermeticity-lint` and `hooks/log-usage-post.sh` hunks are docstring/comment lines only).
