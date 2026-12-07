Commit: dce0aea3

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-stale-comments`)
**Scope:** branch `docs/removal-stale-comments`, `git diff 0853c71f...HEAD` (7 files, HEAD dce0aea3) plus the three commit messages `0853c71f..HEAD`. Paths are as committed at dce0aea3; during this pass the index gained two staged renames of the review artifacts (p1 report and rubric), made by another process, not by this review
**Checked:** 2026-12-06
**Replication:** final confirming pass, replicate r3 of k=3
**Total claims checked:** 19
**Summary:** 18 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 10 entries) read first. No claim below matches a logged pattern. The nearest class ("a specific measured value/denominator quoted in a commit or doc") was checked explicitly at Claim 12 (10,764 / 11,010), and both numbers reproduce.

Executed probes (all under `timeout`, all exited before this report was written; captured output in `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r3/`):
- P1 `timeout 60 python3 -I probe.py` (loads `scripts/hermeticity-lint` and calls `_resolve_basename_in_dirs` with the real `bash.json` closure config on a temp tree), cwd the cfc-r3 dir, exit 0, 2026-12-07T04:43:44Z, output `probe-out.txt`.
- P2 `USAGE_LOG_FILE=<cfc-r3>/usage.jsonl SKILLS_DIR=<cfc-r3>/none WORKFLOWS_DIR=<cfc-r3>/none timeout 60 scripts/skill-usage-report.sh` on a two-line synthetic log (one `skill` pre-event, one `skill_completed`), cwd the cfc-r3 dir, exit 0, 2026-12-07T04:44:24Z, output `report-out.txt`.
- P3 `timeout 120 scripts/hermeticity-lint --root .` exit 0; `timeout 30 python3 -I -c 'import json;json.load(open("scripts/hermeticity/adapters/bash.json"))'` exit 0; `timeout 550 bats test/hermeticity-lint.bats` exit 0 (52 `ok`, 0 `not ok`), cwd the worktree, 2026-12-07T04:45:19Z to 04:46:07Z, outputs `lint.txt`, `json.txt`, `bats.txt`.

(Times are UTC; local date 2026-12-06.)

---

## Claim 1: Review artifacts added by this branch are internally consistent (p1 report header counts; rubric "2 amber fixed at 7542bc8f", "5 files", `Fact-check runs: 1`)

**Location:** `docs/reviews/code-review-rubric-2026-12-06-docs-removal-stale-comments.md:1-6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the records' consistency with each other and with git (commit ids, file count, verdict tallies); does not re-verify the p1 report's per-claim verdicts beyond where they overlap claims below.
**Legibility-target:** for-orchestrator-synthesis

The rubric reads `Commit: d2f4decc` / `Fact-check runs: 1` and `full branch, 0853c71f...d2f4decc, 5 files` (`code-review-rubric-...:1-2,6`); `git show --stat --format= d2f4decc` → `5 files changed, 49 insertions(+), 7 deletions(-)`, and the two amber rows (A1, A2) map to p1 Claims 1b and 8, both edited by `7542bc8f` (`git log -S'10,600'` lists 7542bc8f). The p1 header `Total claims checked: 13` / `11 verified, 1 mostly accurate, ... 1 incorrect` counts numbered claims 1-13 with split claims 1a/1b and 12a/12b each counted once at their most severe verdict (1 → Incorrect, 12 → Verified), which tallies to 13 (paraphrased — no quote available because the check is a count across fifteen claim headings in the p1 report).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-06-docs-removal-stale-comments.md:1-6,29-30`, `docs/reviews/code-fact-check-report-2026-12-06-removal-stale-comments-p1.md:1-15`, `git show --stat d2f4decc`

---

## Claim 2: "`scripts/lib/si-morning-summary.sh` consumed both as METRIC rows for script-evaluator precondition gating (decision 012), until the self-improvement loop that ran it was retired at dc54a442 (2026-12-06)"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the pre-removal file read `via`, `duration_ms` and `total_tokens` from `usage.jsonl` into METRIC rows, and that it was deleted by 9c392ac1, an ancestor of merge dc54a442 dated 2026-12-06; does not establish the decision-012 "precondition gating" purpose beyond the function names and comments read.
**Legibility-target:** for-orchestrator-synthesis

```
# git show 9c392ac1^:scripts/lib/si-morning-summary.sh:1230, 1246-1258 (excerpt; enclosing log-metrics function continues past :1258 — read to :1330)
    local log="${USAGE_LOG_FILE:-$HOME/.claude/logs/usage.jsonl}"
        (if (.event == "skill" and .via == "skill_tool")
            or (.event == "workflow" and .via == "file_read") then
        # Emit METRIC rows for any non-null duration_ms / total_tokens
                and (.duration_ms? // null) != null)
            | "METRIC\t\(.event)\t\(.name)\tduration_ms"),
                and (.total_tokens? // null) != null)
            | "METRIC\t\(.event)\t\(.name)\ttotal_tokens")
```

`git show --stat 9c392ac1` → `scripts/lib/si-morning-summary.sh | 1678 ----` and `scripts/self-improvement.sh | 2052 ----`; `git log -1 dc54a442` → `2026-12-06 ... Merge branch 'chore/retire-self-improvement'`; `git merge-base --is-ancestor 9c392ac1 dc54a442` → true.

**Evidence:** `git show 9c392ac1^:scripts/lib/si-morning-summary.sh:1216-1330`, `git show --stat 9c392ac1`, `git log -1 dc54a442`

---

## Claim 3: "their `duration_ms`, `total_tokens` and `via` fields now have no reader, and `scripts/skill-usage-report.sh` still counts the events by name"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every reader of `usage.jsonl` / `USAGE_LOG_FILE` in the repo outside `docs/` and `archive/` (hits: `hooks/lib/usage-common.sh`, `hooks/log-usage.sh`, `hooks/log-usage-post.sh` as writers; `scripts/skill-usage-report.sh` as the one reader; tests that read their own temp logs); does not establish readers outside the repo (an installed `~/.claude` copy, ad-hoc user scripts).
**Legibility-target:** for-orchestrator-synthesis

The one reader selects only `.event`, `.name`, `.ts`, `.project` (and `.branch` for workflow rows):

```
# scripts/skill-usage-report.sh:114-115 (excerpt; script read in full, :1-299)
usage_data=$(jq -rR --arg pf "$PROJECT_FILTER" \
  'fromjson? | objects | select(.event and .name and (if $pf != "" then .project == $pf else true end)) | [.event, .name, .ts, .project] | @tsv' "$USAGE_LOG" \
```

Its other jq passes (`:139-141` date range, `:166-168` workflow branches) read `.ts`, `.name`, `.branch` only. `rg '\bvia\b' hooks scripts` finds `via` only at the writer `hooks/log-usage.sh:36-47` (and unrelated prose); `duration_ms`/`total_tokens` appear only in the writer `hooks/log-usage-post.sh:25-38` (paraphrased — no quote available because the claim covers absence of code: no reader hits). P2 confirms the counting by name: the report printed `code-review  skill_completed  1 ...` and `code-review  skill  1 ...` rows (`report-out.txt`), with no field beyond event/name/ts/project.

**Evidence:** `scripts/skill-usage-report.sh:1-299`, `hooks/log-usage-post.sh:25-40`, `hooks/log-usage.sh:36-47`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r3/report-out.txt`

---

## Claim 4: "`_resolve_basename_in_dirs` in `scripts/hermeticity-lint` (lines ~582-602) runs the relative lookup and then, unconditionally, the basename search over every `search_dirs` entry, so the search is additive ... The lint's own docstring (line 569, 'as the fallback')"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:13`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole function (`:561-602`, signature to `return out`) and its token source `_shell_refs` (`:527-558`); does not establish dedup by callers (`:826`) and treats "~582-602" as the body range (signature is at `:561`).
**Legibility-target:** for-orchestrator-synthesis

```
# scripts/hermeticity-lint:583-602 (function from :561; read to its last line)
    for tok in _shell_refs(text, cfg):
        # (1) literal, relative to the referring file — only for a plain path
        # (no $VAR / brace expansion, which we cannot evaluate statically).
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            base_dir = root if tok.startswith("/") else f.parent
            for ext in exts:
                cand = base_dir / (tok.lstrip("/") + ext)
                if cand.is_file() and _inside(cand, root):
                    out.append(cand.resolve())

        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
            ...
                if cand.is_file():
                    out.append(cand.resolve())
    return out
```

`scripts/hermeticity-lint:569` reads `2. BASENAME IN \`search_dirs\`, as the fallback for a path built from a variable`. P1: for `source x.sh` in `test/s.bats` with `test/x.sh` and `scripts/x.sh` present, the resolver returned `['test/x.sh', 'scripts/x.sh', 'test/x.sh']`: (1) hit and (2) still ran (`probe-out.txt`).

**Evidence:** `scripts/hermeticity-lint:527-602`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r3/probe-out.txt`

---

## Claim 5: "`docs/failure-patterns.md:310` FP-168 is 'bare-bang-grep-cannot-fail-a-bats-test'; FP-023 (`:165`) is `run !` without a version floor"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both entries' line numbers and symptoms; does not establish that no other FP entry also concerns a bare `! grep`.
**Legibility-target:** for-orchestrator-synthesis

```
# docs/failure-patterns.md:165
- **FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor cause:vacuous-assertion fix:arm-the-assertion ref:7dfd8d7
# docs/failure-patterns.md:310
- **FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion cause:vacuous-assertion fix:arm-the-assertion ref:da4811b
```

**Evidence:** `docs/failure-patterns.md:165`, `docs/failure-patterns.md:310`

---

## Claim 6: "`test/skills/generate-reports.bash` has one `claude` invocation (line 286)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:15`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `claude` token in the generator (comments, the `claude_args` array, one command position inside `generate_one()` `:174-360`); does not establish counts in other `test/skills/` files (`eval-helpers.bash`, `runner-contract.bash` mention `claude`, not traced).
**Legibility-target:** for-orchestrator-synthesis

```
# test/skills/generate-reports.bash:285-288 (excerpt; enclosing generate_one() runs :174-360 — read)
  (cd "$temp_dir" && printf '%s' "$stdin_text" \
    | claude "${claude_args[@]}" \
      "${model_args[@]}" \
      ${CLAUDE_FLAGS:-} \
```

`claude_args` starts `(-p --system-prompt-file "$SKILL_FILE"` at `:227`; every other `claude` hit in `grep -n claude` is a comment, an array append, or a string (`:291` `failure="claude exited $rc"`).

**Evidence:** `test/skills/generate-reports.bash:174-360`

---

## Claim 7: A17 description (`:16`), the bash.json history note (`:19`) and the design notes (`:24` "the newer paragraph at ~line 69"; `:25` "the 2026-09-24 re-verification note already records the file's removal")

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:16-25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each note matches the edited files; for `:25`, covers that the removal sentence sits inside the paragraph that opens "Re-verification note (2026-09-24)", and does not establish that it was written on 2026-09-24 (it records a 2026-12-06 event, appended later).
**Legibility-target:** for-orchestrator-synthesis

The README phrase is at `scripts/hermeticity/adapters/README.md:70-71` ("searched as / well, by basename, for every reference"), within "~line 69". The spike doc paragraph `:9-20` opens `Re-verification note (2026-09-24): checked against the seven commits` and ends `` `scripts/lib/si-morning-summary.sh` was removed on 2026-12-06 with the self-improvement / loop, and left Relevant paths then: the METRIC rows below no longer have a reader.`` (`docs/spikes/invocation-logger-hook-point.md:19-20`). The A17 text matches the edited line in Claims 2-3, and the bash.json note matches Claim 15.

**Evidence:** `scripts/hermeticity/adapters/README.md:66-73`, `docs/spikes/invocation-logger-hook-point.md:9-20,29`

---

## Claim 8: Verification — "`bats test/hermeticity-lint.bats`: 52/52 ok", "`scripts/hermeticity-lint --root .`: exit 0", "`bash.json` parses as JSON", "No behaviour change"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:29-32`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three commands at dce0aea3 in this worktree (P3) and that the only non-Markdown changes are a JSON `_comment` value and a bats `#` line; does not establish the rest of the test suite or `scripts/confine-tests.sh`.
**Legibility-target:** for-orchestrator-synthesis

P3: lint exit 0, JSON load exit 0, bats exit 0 with `1..52` and last line `ok 52 anchor: the generate-reports suites' stubs are recognized, so the tree is green` (`bats.txt`). The diff touches `bash.json:24` (`"_comment"` value only; `"resolve": "basename_in_dirs"` and the following keys are context lines) and `test/hermeticity-lint.bats:897` (a `#` comment) (paraphrased — no quote available because the claim is about the diff's file structure; see `diff.txt` hunks for those two files).

**Evidence:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r3/bats.txt`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r3/lint.txt`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r3/json.txt`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/diff.txt`

---

## Claim 9: Out-of-path item 1 — replace the `:569` docstring line with "searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:38`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `:569` holds the quoted text and that the proposed wording matches the code (Claim 4) and P1; does not establish the merits of editing a gate file.
**Legibility-target:** for-orchestrator-synthesis

`scripts/hermeticity-lint:569` holds the quoted "as the fallback" line (see Claim 4). P1's second case, `source "$BATS_TEST_DIRNAME/../nowhere/x.sh"`, resolved to `['scripts/x.sh', 'test/x.sh']` only via (2): the `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)` gate at `:586` rejects `$`, so (1) never runs for a variable-built token.

**Evidence:** `scripts/hermeticity-lint:569`, `scripts/hermeticity-lint:586`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r3/probe-out.txt`

---

## Claim 10: Out-of-path item 2 — removal research doc `:135` and `:139` label a bare `! grep` FP-023; should read FP-168

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line numbers and the mislabel; does not establish that line 135's curated list should drop FP-023 as a grep hit (FP-023 does match the line's own keywords via `vacuous-assertion`, as does FP-168; 19 FPs match in all, so the line is a hand-picked subset).
**Legibility-target:** for-orchestrator-synthesis

```
# docs/working/research-2026-12-06-retire-self-improvement-removal.md:135
Failure-pattern grep: FP-008, FP-023, FP-024 (keywords: `hermeticity|anchor|vacuous|removal|deleted file`)
# same file :139
- FP-023 (a bare `! grep` in bats is ambiguous): the indirect anchor's negative check
```

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135-140`, `docs/failure-patterns.md:165,310`

---

## Claim 11: Out-of-path item 3 — removal research doc `:20-21` and `:117-124` list pass 1's three CLAUDE.md additions; CLAUDE.md now says "live ones:" and "(lite-review.py does not pass it yet)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited line ranges and the current CLAUDE.md:10 text on this branch and on main (identical line 10); does not establish whether the research doc should quote or point.
**Legibility-target:** for-orchestrator-synthesis

```
# docs/working/research-2026-12-06-retire-self-improvement-removal.md:20
- **Rewords** `CLAUDE.md` line 10 with section 4's wording, plus three clauses review pass 1
# same file :117 (paragraph runs to :124 "...wording stays.")
**`CLAUDE.md` line 10.** Section 4's wording (Path A there), with three additions from
# CLAUDE.md:10 (excerpt; line continues — read)
- A headless `claude -p` call (live ones: `scripts/lite-review.py`, `test/skills/generate-reports.bash`) never passes ...
```

CLAUDE.md:10 also contains `(\`scripts/lite-review.py\` does not pass it yet)`.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:18-23,115-124`, `CLAUDE.md:10`, `git show main:CLAUDE.md`

---

## Claim 12: Out-of-path item 4 — log row 93's "~10,600-line deletion" is the 2026-12-03 estimate; deleted files held 10,764 lines; the removal commit 9c392ac1 deleted 11,010 lines

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:41`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row's wording, the estimate's origin commit and both counts with their stated measures; does not establish the branch-wide figure (the merge-base-to-tip diff, not claimed here).
**Legibility-target:** for-orchestrator-synthesis

```
# docs/decisions/log.md:116 (row 93; excerpt — read in full)
... with a size-cap waiver for this ~10,600-line deletion.
```

Run in the worktree at 2026-12-07T04:44Z, exit 0 each (one-line outputs reproduced verbatim here; no separate capture file because each is a single summary line): `git show --shortstat --format= 9c392ac1` → `60 files changed, 101 insertions(+), 11010 deletions(-)`; `git show --numstat --format= --diff-filter=D 9c392ac1 | awk '{s+=$2} END{print s}'` → `10764`. The estimate: `git show eb3c27372` (dated 2026-12-03) adds `The removal deletes about 10,600 lines and edits about 280`.

**Evidence:** `docs/decisions/log.md:116`, `git show --shortstat 9c392ac1`, `git show eb3c27372`

---

## Claim 13: README closure bullet — "resolves relative to the referring file first ..., and also searches the token's basename in `search_dirs`, for every reference and on top of the first lookup — that search exists because a source path is usually built from a variable ... and cannot be resolved literally"

**Location:** `scripts/hermeticity/adapters/README.md:50-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_resolve_basename_in_dirs` and `_shell_refs` in full plus P1; "first" holds as append order only (both results are kept), and "every reference" excludes a token whose basename is empty (`if not base: continue`, `:595-596`).
**Legibility-target:** for-orchestrator-synthesis

See Claim 4's quote (`scripts/hermeticity-lint:583-602`): (2) runs after (1) for each `tok` with no condition on (1)'s result, and P1 showed a literal reference collecting matches from both. The variable-path rationale matches the `:586` gate (Claim 9).

**Evidence:** `scripts/hermeticity-lint:527-602`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r3/probe-out.txt`

---

## Claim 14: "the generator inside it holds a live `claude -p`"

**Location:** `scripts/hermeticity/adapters/README.md:69`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the single invocation in `test/skills/generate-reports.bash`; does not establish that no other `test/skills/` file spawns `claude`.
**Legibility-target:** for-orchestrator-synthesis

See Claim 6: `claude_args=(-p ...` at `test/skills/generate-reports.bash:227` and the one command position `| claude "${claude_args[@]}"` at `:286`. The bats anchor that the lint reports `test/skills/generate-reports.bash ... spawns: ... claude` passed in P3 (`test/hermeticity-lint.bats:891-903`, `bats.txt`).

**Evidence:** `test/skills/generate-reports.bash:227,286`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r3/bats.txt`

---

## Claim 15: "4d39475 was INDIRECT: the suite sourced self-improvement.sh (deleted since, with the self-improvement loop)"

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the suites 4d39475 fixed sourced the script and that 9c392ac1 deleted it; "the suite" is singular while 4d39475 touched two suites, both of which sourced it.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 4d39475` → `test/round-log-functions.bats | 9`, `test/scripts/self-improvement-smoke.bats | 9`. Both source it:

```
# git show 4d39475:test/round-log-functions.bats:12
  source "$BATS_TEST_DIRNAME/../scripts/self-improvement.sh"
# git show 4d39475:test/scripts/self-improvement-smoke.bats:22
  source "$REPO_ROOT/scripts/self-improvement.sh"
```

`ls scripts/self-improvement.sh` → `No such file or directory`; `git show --stat 9c392ac1` → `scripts/self-improvement.sh | 2052 ----`, subject `chore: retire and remove the self-improvement loop (Q-423 [2])`.

**Evidence:** `git show --stat 4d39475`, `git show --stat 9c392ac1`

---

## Claim 16: "... self-improvement.sh ..., which held the live `claude -p`" (pre-existing clause, unchanged by this branch)

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the call 4d39475 diagnosed lived at that commit; does not establish anything the branch introduced (the clause predates it and the file is now deleted, so no reader can act on it).
**Legibility-target:** for-author

The call 4d39475's message names (`finalize_round_log -> generate_morning_summary -> _compute_contrastive_pair ... invoked the real claude -p`) was defined in the library `self-improvement.sh` sources, not in `self-improvement.sh` itself:

```
# git grep at 4d39475
scripts/lib/si-morning-summary.sh:784:_compute_contrastive_pair() {
scripts/self-improvement.sh:154:source "$SCRIPT_DIR/lib/si-morning-summary.sh"
```

`self-improvement.sh` did hold other `claude -p` calls (e.g. `:457`, `:574` at 4d39475). Precise version: "which reached the live `claude -p` (through `scripts/lib/si-morning-summary.sh`)". Low priority: historical, pre-existing, and outside this branch's stated fixes.

**Evidence:** `git show 4d39475` (message), `git grep -n '_compute_contrastive_pair()' 4d39475 -- scripts`, `git show 4d39475:scripts/self-improvement.sh:153-154`

---

## Claim 17: "Resolution is relative to the referring file first ..., and search_dirs is searched as well, by basename, for every reference: it is the only lookup that resolves a variable-built path"

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shell resolver this adapter selects (`"resolve": "basename_in_dirs"`, `bash.json:25`, dispatched via `RESOLVERS` at `scripts/hermeticity-lint:668-671,826`); does not establish the Python `module_path` resolver, which this adapter does not use.
**Legibility-target:** for-orchestrator-synthesis

Same code as Claim 4; P1 case 2 resolved a `$BATS_TEST_DIRNAME/...` path only through (2). It agrees with the sibling `_search_dirs_comment` and the README paragraph at `:70-73` ("searched as well, by basename, for every reference (literal ones included)").

**Evidence:** `scripts/hermeticity-lint:561-602,668-671,826`, `scripts/hermeticity/adapters/bash.json:24-30`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r3/probe-out.txt`

---

## Claim 18: "Not a bare `! grep` (FP-168): fail explicitly if the suite's own line spawns."

**Location:** `test/hermeticity-lint.bats:897`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP label and that the following lines are an explicit `if ... return 1` (read to the end of the `@test`, `:891-903`); does not establish the test's other assertions beyond P3 passing.
**Legibility-target:** for-orchestrator-synthesis

```
# test/hermeticity-lint.bats:897-902 (enclosing @test :891-903 — read)
  # Not a bare `! grep` (FP-168): fail explicitly if the suite's own line spawns.
  if echo "$output" | grep -qE '^test/generate-reports\.bats[[:space:]]+spawns:'; then
    echo "generate-reports.bats itself is reported as a spawn site: the anchor is no longer indirect" >&2
    return 1
  fi
}
```

FP-168 is the bare-bang-grep entry (Claim 5).

**Evidence:** `test/hermeticity-lint.bats:891-903`, `docs/failure-patterns.md:310`

---

## Claim 19: Commit messages (d2f4decc, 7542bc8f, dce0aea3)

**Location:** `git log --format=%B 0853c71f..dce0aea3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each factual clause of the three messages against Claims 1-18 and the diff; does not establish the "Confidence: high" self-ratings.
**Legibility-target:** for-orchestrator-synthesis

- d2f4decc: "search_dirs is additive, not a fallback; FP-168, not FP-023, for a bare ! grep; one live claude -p in the generator; the spike doc consumer is retired. Comment and doc changes only." → Claims 13/17, 18, 6/14, 2, 8. "out-of-path rows (lint docstring, removal research doc, log row 93) listed in the research doc" → Claims 9-12.
- 7542bc8f: "scripts/skill-usage-report.sh still counts the usage events by name, so only their duration_ms, total_tokens and via fields lost their reader; the 10,764 figure counts deleted files only (the removal commit deleted 11,010 lines)" → Claims 3, 12.
- dce0aea3: "core critics skipped as copy-only diff (rubric lists signals)" → the rubric's `## ⏭️ Skipped Core Critics` table lists security, performance and API-consistency with a signal each (`code-review-rubric-...:63-72`).

**Evidence:** `git log --format=%B 0853c71f..HEAD`, `docs/reviews/code-review-rubric-2026-12-06-docs-removal-stale-comments.md:63-72`

---

## Claims Requiring Attention

### Incorrect
- (none)

### Stale
- (none)

### Mostly Accurate
- **Claim 16** (`scripts/hermeticity/adapters/bash.json:24`): pre-existing clause; the `claude -p` 4d39475 diagnosed lived in `scripts/lib/si-morning-summary.sh`, which `self-improvement.sh` sourced. Optional: "which reached the live `claude -p`". Not introduced by this branch.

### Unverifiable
- (none)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at /workspace/.worktrees/wt-2026-12-06-removal-stale-comments/docs/reviews/code-fact-check-report-2026-12-06-removal-stale-comments-final-r3.md, structured per the code-fact-check skill, with `Commit: dce0aea3` at the top, and its full content also returned in your final message.
- Answered: all seven brief items. (1) The `search_dirs` basename search runs for every reference in addition to the relative lookup and is the only lookup that resolves a variable-built path: Verified, by reading the whole of `_resolve_basename_in_dirs`/`_shell_refs` and by calling the function (Claims 4, 13, 17). (2) One live `claude -p` in the generator: Verified (6, 14). (3) 4d39475's suites sourced the now-deleted `self-improvement.sh`: Verified (15). (4) FP-168, not FP-023: Verified (5, 18). (5) Spike note: the past consumer and "fields have no reader; skill-usage-report.sh still counts events by name" are Verified; `skill-usage-report.sh` is the only reader of `usage.jsonl` in the repo, and running it confirmed the by-name counting (2, 3). (6) Research doc line references and out-of-path corrections: all Verified (4-12). (7) Commit messages: Verified (19). Executed checks reproduced at dce0aea3: lint exit 0, JSON parses, bats 52/52.
- Out of scope: the pre-existing "which held the live `claude -p`" clause (Claim 16, Mostly accurate, not this branch's change); readers of `usage.jsonl` outside the repo; other `test/skills/` files that mention `claude`; whether the out-of-path edits should be made. No hallucination-pattern entry added (no Incorrect verdicts).
- Escalate: none. All probes ran under `timeout` and exited before the report was written; no file other than this report was edited, and nothing was committed.
