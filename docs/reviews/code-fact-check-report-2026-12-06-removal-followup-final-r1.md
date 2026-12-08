# Code Fact-Check Report

Commit: 11645436

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-followup-corrections`)
**Scope:** branch `docs/removal-followup-corrections`, full branch `git diff 680e0daa..HEAD` (HEAD 11645436): `docs/decisions/log.md`, `docs/working/research-2026-12-06-removal-followup-corrections.md`, `docs/working/research-2026-12-06-retire-self-improvement-removal.md`, `hooks/log-usage-post.sh`, `scripts/hermeticity-lint`; plus the commit messages of 7c02808e and 11645436. The two `docs/reviews/` files in the diff are this loop's own review artifacts and were read as context only.
**Replication:** k=3 final confirming pass, replicate 1
**Checked:** 2026-12-06
**Total claims checked:** 17
**Summary:** 16 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 10 entries) read. Two logged shapes are near this diff's claims: count claims in commit/record text (the "85 tests" and "mode1-equiv 33" entries) and an over-broad consumer enumeration (the `dd-cross-model-sweep.py` consumer entry). Claims 1, 6 and 16 (counts) and Claims 7 and 14 (consumers) were checked against them; none matches.

Executed provenance: every command below ran in cwd `/workspace/.worktrees/wt-2026-12-06-removal-followup-corrections` under `timeout 60`, at 2026-12-07T05:22:47Z to 05:22:50Z UTC, each exit 0 (the first attempt at the two `git diff --shortstat` lines failed with exit 127 because `timeout` was handed the whole command as one word; the rerun at 05:22:50Z is the one cited). Output captured in `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-2/fc1/git-counts.txt`. No process was left running.

---

## Claim 1: "a size-cap waiver for this 11,010-line deletion (removal commit 9c392ac1, 10,764 of those lines in its 33 deleted files; corrected 2026-12-06 from the 2026-12-03 estimate of ~10,600)"

**Location:** `docs/decisions/log.md:116`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a reader of the decision log weighing the size of the removal the waiver covered
**Scope:** Covers the three counts (11,010 total deletions in 9c392ac1, 10,764 lines in its 33 deleted files) and that the ~10,600 figure is the 2026-12-03 research estimate; does not establish anything about the rest of row 93 (unchanged by this branch) or the merge dc54a442's own count (11,016, see Claim 6).

Executed output: `$ git diff --shortstat 9c392ac1^ 9c392ac1` → ` 60 files changed, 101 insertions(+), 11010 deletions(-)`; `git show --numstat --format= --diff-filter=D 9c392ac1 | awk '{s+=$2;n++}END{print s,n}'` → `10764 33`. The estimate: `docs/working/research-2026-12-03-retire-self-improvement-research.md:204` reads "The deletions above come to about 10,600 counted lines", and that doc was added by 54d23ce7, dated 2026-12-03 (`git log -S'10,600'`). 9c392ac1's subject is "chore: retire and remove the self-improvement loop (Q-423 [2])", so it is the removal commit.

**Evidence:** `docs/decisions/log.md:116`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:204`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-2/fc1/git-counts.txt`

---

## Claim 2: "All five items still hold at 680e0daa; none is dropped."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:9`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the reviewer checking acceptance item 1 of the brief
**Scope:** Covers that each of the five source-list texts was present at 680e0daa; does not establish the correctness of each fix (Claims 12 to 15).

At 680e0daa: `scripts/hermeticity-lint:569` read "2. BASENAME IN `search_dirs`, as the fallback for a path built from a variable"; the retire research doc's line 135 read "Failure-pattern grep: FP-008, FP-023, FP-024" and line 139 "- FP-023 (a bare `! grep` in bats is ambiguous)"; its lines 20-21 and 117-124 named only the three pass-1 additions; `hooks/log-usage-post.sh:13` read "# Pairing: consumers match by (name, project, branch) and pick the most recent"; row 93 read "this ~10,600-line deletion" (all from `git show 680e0daa:<path>`).

**Evidence:** `git show 680e0daa:scripts/hermeticity-lint` lines 569-571; `git show 680e0daa:docs/working/research-2026-12-06-retire-self-improvement-removal.md` lines 20-21, 117-124, 135, 139; `git show 680e0daa:hooks/log-usage-post.sh` line 13

---

## Claim 3: "The code runs lookup (2) for every token, after (1), with no `continue` between them; (1) only runs for a plain path token, so (2) is the only lookup that resolves a `$VAR` path."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:12-14`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the reviewer judging whether the docstring's old "the fallback" wording was stale
**Scope:** Covers the control flow of `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:582-603`) for every token `_shell_refs` returns; does not establish what `_shell_refs` returns for a given file.

The conclusion holds: (1) is gated on a plain-path regex and (2) follows it unconditionally, and nothing jumps from (1) past (2):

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

The literal "no `continue` between them" is slightly off: the function's only `continue` (`:596-597`, `if not base: continue`) sits after (1) and before the `search_dirs` loop, so (2) is skipped for a token whose basename is empty (one ending in `/`). Such a token cannot name a file, so the claim's conclusion is unaffected. Precise version: "(2) runs for every token with a non-empty basename". `$` and `{` are outside the `:587` character class, so (1) never runs for a `$VAR` path.

**Evidence:** `scripts/hermeticity-lint:561-603`, `scripts/hermeticity-lint:527-558`

---

## Claim 4: "FP-023 is `bw02-run-bang-assertion-ambiguous-without-version-floor`; FP-168 is `bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion`."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:15-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a reader cross-checking FP numbers in `docs/failure-patterns.md`
**Scope:** Covers the two entries' symptom slugs and the original lines 135 and 139 holding FP-023; does not establish anything about other FP citations in the retire doc (FP-008, FP-024 unchanged).

`docs/failure-patterns.md:165`: "- **FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor cause:vacuous-assertion"; `docs/failure-patterns.md:310`: "- **FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion".

**Evidence:** `docs/failure-patterns.md:165`, `docs/failure-patterns.md:310`

---

## Claim 5: "Commit 36f4deee changed `CLAUDE.md` line 10 by adding "live ones:" and "(`scripts/lite-review.py` does not pass it yet)"; the removal research doc (lines 20-21, 117-124) lists only pass 1's three additions."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:19-21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a reader reconciling the removal doc with the current `CLAUDE.md` rule
**Scope:** Covers 36f4deee's whole `CLAUDE.md` hunk (one line changed, exactly those two insertions) and the pre-branch text of the retire doc; does not establish the accuracy of the pass-1 additions themselves.

`git show 36f4deee -- CLAUDE.md` changes one line; the `-`/`+` pair differs only in "(live ones: `scripts/lite-review.py`, ..." and "`--strict-mcp-config` does (`scripts/lite-review.py` does not pass it yet);". `git log -- CLAUDE.md` shows 36f4deee as the latest commit to touch the file, and `CLAUDE.md:10` begins "- A headless `claude -p` call (live ones:". At 680e0daa the retire doc's lines 117-124 read "with three additions from review pass 1: ..." with no mention of either clause.

**Evidence:** `CLAUDE.md:10`; `git show 36f4deee -- CLAUDE.md`; `git show 680e0daa:docs/working/research-2026-12-06-retire-self-improvement-removal.md` lines 20-21, 117-124

---

## Claim 6: "`git diff --shortstat 9c392ac1^ 9c392ac1` gives 11,010 deletions; ... 10,764 lines in 33 deleted files. Note: the brief's cited command, `git diff --shortstat dc54a442^1 dc54a442`, gives 11,016 deletions, because the merge also carries the unit's four docs commits"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:22-28`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a reviewer reconciling the brief's command with the row's number
**Scope:** Covers the three counts and that the 6-line difference comes from the unit's `docs:` commits; does not establish that all four `docs:` commits contribute deletions (053c9a62 adds only).

Executed: 9c392ac1 → `11010 deletions`; dc54a442^1..dc54a442 → ` 89 files changed, 7621 insertions(+), 11016 deletions(-)`. Per-file comparison of the two numstats (captured) differs only in four files: `docs/working/briefs/2026-12-06-retire-self-improvement-removal.md` 0→1, `guides/cross-project-setup.md` 3→4, `scripts/hermeticity/adapters/README.md` 0→3, `scripts/lite-review.py` 0→1, total 6. Those come from 30aa4603, 36f4deee and 82fb31b8 (`git show --numstat`), three of the four `docs:` commits in `dc54a442^1..dc54a442^2` (the fourth, 053c9a62, adds 158 lines and deletes none). Although dc54a442^1 (d5142e20) is not 9c392ac1's parent (d077d614), main's intervening commits change no deletion count in those files, so the attribution holds.

**Evidence:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-followup-corrections/review-2/fc1/git-counts.txt`; `git log --oneline dc54a442^1..dc54a442^2`

---

## Claim 7: "`git grep skill_completed` outside `docs/working/` and `docs/reviews/` (reports and logs, no code) finds only the hook, its bats file and the spike doc; `scripts/skill-usage-report.sh` groups every event by (event, name) and counts. Confirmed: nothing pairs them."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:29-32`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a reviewer confirming the hook comment's "no consumer" claim
**Scope:** Covers every tracked file in this repo at HEAD and the full body of `scripts/skill-usage-report.sh`; does not establish anything about untracked consumers outside the repo reading `~/.claude/logs/usage.jsonl`.

Executed `git grep -l -e skill_completed -e agent_completed` (captured): outside `docs/reviews/` and `docs/working/` the hits are `docs/spikes/invocation-logger-hook-point.md`, `hooks/log-usage-post.sh`, `test/hooks/log-usage-post.bats`; the `docs/reviews/` hits are `.md` reports and `execution-logs/*.txt|.log` files. The only script reading the usage log (`git grep usage.jsonl` / `USAGE_LOG`) is `scripts/skill-usage-report.sh`, which keys by event and name:

```bash
# scripts/skill-usage-report.sh:114-118
usage_data=$(jq -rR --arg pf "$PROJECT_FILTER" \
  'fromjson? | objects | select(.event and .name and (...)) | [.event, .name, .ts, .project] | @tsv' "$USAGE_LOG" \
  | awk -F'\t' -v sep="$SEP" '{
      key = $1 sep $2
      count[key]++
```

(excerpt ends :118; the awk program and the rest of the script, to the end of file, read — no pre/post pairing anywhere; the only other per-event pass, `:178-181`, reads `workflow` events only.) "Every event" is every line that has both `.event` and `.name`.

**Evidence:** `scripts/skill-usage-report.sh:1-299`, `hooks/lib/usage-common.sh:34`, captured grep in `git-counts.txt`

---

## Claim 8: "`hooks/live-verify-gate.sh` gates only `devcontainer-config/` paths (its `enforcement` and `host_tools` patterns), so it exits before any check for this hook. The brief's item 5 assumed the comment-only narrowing was what let it through; it is not reached."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:45-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a future editor of `hooks/log-usage-post.sh` deciding whether a trailer is needed
**Scope:** Covers the gate's path sets and its early exit for a commit with no matching path; does not establish behavior for commits that stage `devcontainer-config/` files alongside the hook.

```bash
# hooks/live-verify-gate.sh:116-128
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
...
host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'
...
[ -n "$touched" ] || exit 0
```

The comment-only check `comment_only_diff()` is defined after `:128` (`:137`), so a commit staging only `hooks/log-usage-post.sh` exits at `:128`. The brief (at 680e0daa) said "Comment lines only, so no `Live-verified:` trailer is needed", which is the reading the doc describes.

**Evidence:** `hooks/live-verify-gate.sh:1-150`; `git show 680e0daa:docs/working/briefs/2026-12-06-removal-followup-corrections.md` item 5

---

## Claim 9: "Hermeticity-lint: the source list's replacement wording for the item's line, plus the continuation line reworded to "which (1) cannot resolve literally" so it reads on from it; docstring only."

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:50-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a reviewer matching the edit to the source list
**Scope:** Covers the branch's hunk in `scripts/hermeticity-lint`; does not establish the docstring's accuracy (Claim 16).

The source list (`research-2026-12-06-removal-stale-comments.md:38` at 680e0daa) gives "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable"; `scripts/hermeticity-lint:569-572` now reads that plus "(`source \"$BATS_TEST_DIRNAME/../scripts/foo.sh\"`), which (1) cannot resolve / literally." The hunk (`@@ -566,8 +566,9 @@`) touches only docstring lines.

**Evidence:** `scripts/hermeticity-lint:569-572`; `git diff 680e0daa..HEAD -- scripts/hermeticity-lint`

---

## Claim 10: "Failure-pattern grep: none (keywords: `stale comment|comment|estimate|record`; no entry is about a comment or record left stale after a removal)"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** a later loop reusing this unit's failure-pattern search
**Scope:** Covers the FP entries matching those keywords; does not establish that no differently-worded entry fits.

The keyword grep over `- **FP-` lines hits FP-025, FP-030, FP-070, FP-108, FP-182, FP-190, FP-201, FP-206; none is about a comment or record left stale after a removal (closest: FP-190 "...so-a-comment-claiming-the-read-stops-was-false...", a false comment from an errexit gap, not a removal). Medium confidence because the "about" judgment is semantic.

**Evidence:** `docs/failure-patterns.md:167,172,212,250,324,332,343,348`

---

## Claim 11: "`bats test/hooks/log-usage-post.bats` (the only bats file naming `hooks/log-usage-post.sh`)"

**Location:** `docs/working/research-2026-12-06-removal-followup-corrections.md:58-59`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a reviewer choosing which tests cover the hook
**Scope:** Covers tracked `*.bats` files; does not establish that the listed tests pass (no pass claim is made here).

`git grep -l 'log-usage-post' -- '*.bats'` returns only `test/hooks/log-usage-post.bats` (paraphrased — no quote available because the claim is about the absence of other grep hits).

**Evidence:** `test/hooks/log-usage-post.bats`

---

## Claim 12: "*(Later correction, 2026-12-06: commit 36f4deee, which addressed review pass 2, added two more clauses, "live ones:" before the list of calls and "(`scripts/lite-review.py` does not pass it yet)" after the `--strict-mcp-config` clause. ...)*"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:21-24`, `:127-130`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a reader of the removal record comparing it to `CLAUDE.md`
**Scope:** Covers both correction notes (same text) against 36f4deee's hunk and subject; does not establish anything about the pass-1 additions the surrounding text lists.

36f4deee's subject is "docs: address review pass 2 (search_dirs wording, citations, counts)", and the review itself is dd782693 "docs(reviews): review pass 2 for the self-improvement removal", so "which addressed review pass 2" is right. Placement: "live ones:" precedes the `scripts/lite-review.py`, `test/skills/generate-reports.bash` list, and the parenthetical follows "`--strict-mcp-config` does" (`CLAUDE.md:10`). Two clauses only, per Claim 5.

**Evidence:** `CLAUDE.md:10`; `git show 36f4deee -- CLAUDE.md`; `git log --oneline dc54a442^1..dc54a442^2`

---

## Claim 13: "Failure-pattern grep: FP-008, FP-168, FP-024 ... *(Later correction, 2026-12-06: FP-168, not FP-023 as first written, is the bare `! grep` entry; FP-023 is a `run !` assertion without a version floor.)* ... FP-168 (a bare `! grep` in bats cannot fail the test)"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:141-148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a reader following the FP citation to the pattern log
**Scope:** Covers the FP-168/FP-023 labels and that FP-023 was the original text; does not re-check FP-008 or FP-024 (untouched).

`docs/failure-patterns.md:310` FP-168 "symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion"; `:165` FP-023 "symptom:bw02-run-bang-assertion-ambiguous-without-version-floor". At 680e0daa line 135 read "FP-008, FP-023, FP-024".

**Evidence:** `docs/failure-patterns.md:165`, `docs/failure-patterns.md:310`

---

## Claim 14: "# Pairing: no consumer pairs these with their pre-events today; scripts/skill-usage-report.sh counts them by event and name."

**Location:** `hooks/log-usage-post.sh:13-14`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a future maintainer of the usage-logging hooks
**Scope:** Covers every tracked consumer of the usage log in this repo; does not establish the absence of untracked out-of-repo readers, and the conditional recipe on lines 14-17 ("A consumer that pairs them would match ...") is guidance, not a behavioral claim.

Per Claim 7: the only in-repo reader of `usage.jsonl` is `scripts/skill-usage-report.sh`, keying `key = $1 sep $2` over `[.event, .name, ...]` (`scripts/skill-usage-report.sh:115-117`); no code references `skill_completed` or `agent_completed` except the emitting hook and its bats file. The emitted record carries `event` and `name` (`hooks/log-usage-post.sh:38` `'{ts:$ts,event:$event,name:$name,project:$project,branch:$branch}`), so the report does count them by event and name. The emitting body to the end of file (`:72`) was read; it is unchanged by this branch.

**Evidence:** `hooks/log-usage-post.sh:1-72`, `scripts/skill-usage-report.sh:114-135`, captured grep in `git-counts.txt`

---

## Claim 15: "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable (`source "$BATS_TEST_DIRNAME/../scripts/foo.sh"`), which (1) cannot resolve literally."

**Location:** `scripts/hermeticity-lint:569-572`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a maintainer editing the bash adapter's `search_dirs`
**Scope:** Covers the whole `_resolve_basename_in_dirs` body (`:582-603`); does not establish the narrow exception that a token with an empty basename (ending in `/`) skips (2) via `:596-597` (such a token names no file), nor which tokens `_shell_refs` yields.

```python
# scripts/hermeticity-lint:584-602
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
            for ext in exts:
                cand = root / d / (base + ext)
                if cand.is_file():
                    out.append(cand.resolve())
```

(excerpt ends :602; enclosing function returns at :603 — read.) (2) is not conditioned on (1) failing, so "as well as (1)" is right; `$BATS_TEST_DIRNAME/...` fails the `:587` regex, so (1) cannot resolve it and (2) (basename `foo.sh`) is the only path.

**Evidence:** `scripts/hermeticity-lint:561-603`

---

## Claim 16: Commit 7c02808e message — "hermeticity-lint docstring (search_dirs is additive), log-usage-post.sh pairing comment, decision-log row 93 measured counts, and dated corrections in the removal research doc (FP-168, the two clauses 36f4deee added). ... Notes: row 93 cites 9c392ac1's 11,010 deletions; the brief's merge-diff command gives 11,016 (it includes the unit's docs commits)."

**Location:** commit 7c02808e
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a reader of `git log` for this unit
**Scope:** Covers the files 7c02808e touches and the two counts; does not establish the accuracy of each edit (Claims 1, 12-15).

`git show --stat 7c02808e`: `docs/decisions/log.md`, the new research doc, the retire research doc, `hooks/log-usage-post.sh`, `scripts/hermeticity-lint` — the four described edits plus this unit's research doc. Counts per Claim 6 (executed).

**Evidence:** `git show --stat 7c02808e`; `git-counts.txt`

---

## Claim 17: Commit 11645436 message — "Fact-check pass 1 (k=1): one doc-only Incorrect and two Mostly Accurate, all in this unit's research doc; plus the 36f4deee attribution in the correction notes."

**Location:** commit 11645436
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a reader of `git log` for this unit
**Scope:** Covers the pass-1 report's summary and the commit's research-doc hunks; does not establish that the pass-1 findings were correct.

`docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:7-9`: "**Replication:** k=1 ... **Summary:** 11 verified, 2 mostly accurate, 0 stale, 1 incorrect"; its "Claims Requiring Attention" lists Claims 6, 7, 8, all at `docs/working/research-2026-12-06-removal-followup-corrections.md`. The commit's hunks rewrite those three spots and change "review pass 2, commit 36f4deee" to "commit 36f4deee, which addressed review pass 2" in both correction notes (rubric row C1).

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md:1-9,263-270`; `git show 11645436 -- docs/working/`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-06-removal-followup-corrections.md:13`): "with no `continue` between them" — the function's one `continue` (`scripts/hermeticity-lint:596-597`) skips (2) for an empty-basename token; precise: "(2) runs for every token with a non-empty basename". Conclusion unaffected; optional tightening.

### Unverifiable
(none)

---

## Goal-Alignment Note

The PR's goal is to correct five stale statements without behaviour change. All five corrections are accurate against the code and history: the hermeticity-lint docstring (Claim 15), the hook comment (Claim 14), row 93's counts (Claim 1), and the FP-168 and 36f4deee notes (Claims 12, 13). The diff touches only comments, docstrings and docs (Claims 9, 16), so it stays within scope. The one Mostly-accurate item is a wording nuance in this unit's own research doc and does not affect any correction. The installed SKILL.md has no Goal-Alignment section, so this note follows the orchestrator brief's request.
