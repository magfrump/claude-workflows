# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-stale-comments`)
**Scope:** branch `docs/removal-stale-comments`, `git diff 0853c71f...HEAD` (5 files) plus the HEAD commit message
**Checked:** 2026-12-06
**Commit:** d2f4decc
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 13
**Summary:** 11 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim below matches a logged pattern; the closest class (a specific number quoted from an artifact set, entry "shortest real review ... 3 KB") is noted at Claim 8.

---

## Claim 1a: "`scripts/lib/si-morning-summary.sh` consumed both as METRIC rows for script-evaluator precondition gating (decision 012), until the self-improvement loop that ran it was retired at dc54a442 (2026-12-06)"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the pre-removal `si-morning-summary.sh` emitted METRIC rows from `duration_ms`/`total_tokens` and read the `via` field, and that the file was deleted in the branch merged at dc54a442 on 2026-12-06; does not establish the "precondition gating" purpose beyond the function names seen.
**Legibility-target:** for-orchestrator-synthesis

The file at the parent of the removal commit reads the fields:

```
# git show 9c392ac1^:scripts/lib/si-morning-summary.sh, lines 1240-1254 (excerpt; enclosing jq/awk block — read to the lines shown only)
            METRIC)
        (if (.event == "skill" and .via == "skill_tool")
        # Emit METRIC rows for any non-null duration_ms / total_tokens
                and (.duration_ms? // null) != null)
```

`git show --stat 9c392ac1` lists `scripts/lib/si-morning-summary.sh | 1678 ----` (deleted); `9c392ac1` is dated 2026-12-06 and is on the second parent of `dc54a442 Merge branch 'chore/retire-self-improvement'` (2026-12-06).

**Evidence:** `git show 9c392ac1^:scripts/lib/si-morning-summary.sh:1240-1254`, `git show --stat 9c392ac1`, `git log -1 dc54a442`

---

## Claim 1b: "the events now have no reader"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers readers in `scripts/` and `hooks/` of the `skill_completed`/`agent_completed` events and their `duration_ms`/`total_tokens`/`via` fields; does not establish readers outside the repo (e.g. ad-hoc user scripts).
**Legibility-target:** for-author

The events still have a reader: `scripts/skill-usage-report.sh` reads every log line with an `.event` and `.name`, which includes the completed events `hooks/log-usage-post.sh` writes (`{ts:$ts,event:$event,name:$name,project:$project,branch:$branch}`, `hooks/log-usage-post.sh:36`):

```
# scripts/skill-usage-report.sh:114-115 (excerpt; the pipeline continues to the awk aggregation at :116-135 — read)
usage_data=$(jq -rR --arg pf "$PROJECT_FILTER" \
  'fromjson? | objects | select(.event and .name and (if $pf != "" then .project == $pf else true end)) | [.event, .name, .ts, .project] | @tsv' "$USAGE_LOG" \
```

so each `skill_completed`/`agent_completed` (event, name) pair is counted as a frequency row in the report. What has no reader is the payload the sentence is about: a grep of `scripts/` and `hooks/` for `duration_ms`, `total_tokens` and `.via` finds only the writers (`hooks/log-usage-post.sh`, `hooks/lib/usage-common.sh`) (paraphrased — no quote available because the claim covers absence of code: no reader hits). Precise version: "the `duration_ms`/`total_tokens` fields (and `via`) now have no reader; `scripts/skill-usage-report.sh` still counts the events by name." A reader acting on "no reader" could remove the post hook and silently drop rows from the usage report.

**Evidence:** `scripts/skill-usage-report.sh:114-135`, `hooks/log-usage-post.sh:25-37`, `rg -n 'duration_ms|total_tokens|"via"|\.via\b' scripts hooks`

---

## Claim 2: "`_resolve_basename_in_dirs` in `scripts/hermeticity-lint` (lines ~582-602) runs the relative lookup and then, unconditionally, the basename search over every `search_dirs` entry, so the search is additive" and "The lint's own docstring (line 569, 'as the fallback')"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:32`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the whole of `_resolve_basename_in_dirs` (`:561-602`) and its token source `_shell_refs` (`:527-558`); does not establish behaviour of `_segments`/`_command_of` tokenization beyond what `_shell_refs` returns, nor how callers dedupe the returned list.
**Legibility-target:** for-orchestrator-synthesis

The function body, read signature to return:

```
# scripts/hermeticity-lint:581-602
    out = []
    exts = cfg.get("extensions", [""])
    for tok in _shell_refs(text, cfg):
        # (1) literal, relative to the referring file — only for a plain path
        # (no $VAR / brace expansion, which we cannot evaluate statically).
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            ...
                    out.append(cand.resolve())

        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
            for ext in exts:
                cand = root / d / (base + ext)
                if cand.is_file():
                    out.append(cand.resolve())
    return out
```

(2) is not conditioned on (1) producing nothing. The only skip is an empty basename (a token ending in `/`). The docstring at `:569` reads `2. BASENAME IN \`search_dirs\`, as the fallback for a path built from a variable`.

**Evidence:** `scripts/hermeticity-lint:527-558`, `scripts/hermeticity-lint:561-602`

---

## Claim 3: "`docs/failure-patterns.md:310` FP-168 is 'bare-bang-grep-cannot-fail-a-bats-test'; FP-023 (`:165`) is `run !` without a version floor"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries' line numbers and symptoms; does not establish that no other FP entry also describes a bare `! grep`.
**Legibility-target:** for-orchestrator-synthesis

```
# docs/failure-patterns.md:165
- **FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor ...
# docs/failure-patterns.md:310
- **FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion ...
```

**Evidence:** `docs/failure-patterns.md:165`, `docs/failure-patterns.md:310`

---

## Claim 4: "`test/skills/generate-reports.bash` has one `claude` invocation (line 286)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:34`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `claude` token in the generator; does not establish the count in other `test/skills/` files (`runner-contract.bash`, `eval-helpers.bash`, `malformed-transcripts.bash` mention `claude` and were not traced).
**Legibility-target:** for-orchestrator-synthesis

`grep -n claude test/skills/generate-reports.bash` returns comments, the `claude_args` array (`:227` `local -a claude_args=(-p --system-prompt-file "$SKILL_FILE"`), and a single command position:

```
# test/skills/generate-reports.bash:286
    | claude "${claude_args[@]}" \
```

**Evidence:** `test/skills/generate-reports.bash:227-291`

---

## Claim 5: README wording "matching the newer paragraph at ~line 69 ('searched as well, by basename, for every reference')"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited paragraph's presence near line 69; does not establish anything about the paragraph's own accuracy (see Claim 10).
**Legibility-target:** for-orchestrator-synthesis

```
# scripts/hermeticity/adapters/README.md:70
the way the runtime does, relative to the referring file. The adapter's `search_dirs` list is searched as
```

The phrase spans `:70-71`; "~line 69" is within the approximation.

**Evidence:** `scripts/hermeticity/adapters/README.md:70-73`

---

## Claim 6: Verification — "`bats test/hermeticity-lint.bats`: 52/52 ok", "`scripts/hermeticity-lint --root .`: exit 0", "`bash.json` parses as JSON"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:48-50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three commands at d2f4decc in this worktree; does not establish the rest of the suite or `scripts/confine-tests.sh`.
**Legibility-target:** for-orchestrator-synthesis

Run in cwd `/workspace/.worktrees/wt-2026-12-06-removal-stale-comments`, 2026-12-07T04:39:50Z to 04:40:30Z (UTC; local date 2026-12-06), each under `timeout`:
- `timeout 120 scripts/hermeticity-lint --root .` → exit 0
- `timeout 30 python3 -c 'import json;json.load(open("scripts/hermeticity/adapters/bash.json"));print("ok")'` → exit 0
- `timeout 550 bats test/hermeticity-lint.bats` → exit 0; 52 `ok`, 0 `not ok`. Last line: `ok 52 anchor: the generate-reports suites' stubs are recognized, so the tree is green`.

**Evidence:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-pass1/cfc-exec/lint.txt`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-pass1/cfc-exec/json.txt`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-pass1/cfc-exec/bats.txt`

---

## Claim 7: "No behaviour change: only a JSON `_comment` string, Markdown, and a bats comment changed" (also the commit message's "Comment and doc changes only")

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:51`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five-file diff and whether the lint reads the `_comment` key; does not establish whether other tools parse `bash.json`'s `_comment`.
**Legibility-target:** for-orchestrator-synthesis

The diff changes one `_comment` value in `bash.json`, a `#` line in `test/hermeticity-lint.bats:897`, and Markdown (paraphrased — no quote available because the claim is about the diff's file structure). `grep -n '_comment' scripts/hermeticity-lint` hits only `_strip_comments` (`:55`, `:451`, `:803`), never the `_comment` key.

**Evidence:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-pass1/diff.txt`, `scripts/hermeticity-lint:55`

---

## Claim 8: "`docs/decisions/log.md` row 93 (A19): '~10,600-line deletion' is the 2026-12-03 estimate; the branch deleted 10,764 lines."

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:60`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row's wording and the deletion counts of the removal branch; does not establish where the 2026-12-03 estimate came from.
**Legibility-target:** for-author

Row 93 does say `with a size-cap waiver for this ~10,600-line deletion` (`docs/decisions/log.md:116`). But 10,764 is the line count of the *deleted files* only, not the branch's deletions:
- `git diff --shortstat d077d614 dc54a442^2` (merge base → branch tip) → `89 files changed, 7621 insertions(+), 11016 deletions(-)`
- `git show --shortstat 9c392ac1` (the removal commit) → `60 files changed, 101 insertions(+), 11010 deletions(-)`
- `git show --numstat --diff-filter=D 9c392ac1` summed → `10764`

Run in the worktree cwd at 2026-12-07T04:3xZ; output is in this report as quoted (paraphrased provenance — no separate capture file, because these are one-line git summaries reproduced verbatim above). Precise version: "the branch deleted 10,764 lines in deleted files (11,010 in the removal commit)". Close to the logged class "a specific measured value quoted ... that does not contain it", though here the number is real under a narrower measure.

**Evidence:** `docs/decisions/log.md:116`, `git show --shortstat 9c392ac1`, `git diff --shortstat d077d614 dc54a442^2`

---

## Claim 9: Out-of-path corrections: lint docstring `:569`; removal research doc `:135`/`:139` cite FP-023; `:20-21`/`:117-124` list pass 1's CLAUDE.md additions, whereas CLAUDE.md now says "live ones:" and "(lite-review.py does not pass it yet)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:57-59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each cited line holds the stated text and that each proposed replacement matches the code or source of truth; does not establish whether line 135's list (a grep-hit list, not a label) should change.
**Legibility-target:** for-orchestrator-synthesis

```
# docs/working/research-2026-12-06-retire-self-improvement-removal.md:135, :139
Failure-pattern grep: FP-008, FP-023, FP-024 (keywords: ...)
- FP-023 (a bare `! grep` in bats is ambiguous): the indirect anchor's negative check
# same doc :20-21, :117-118
 - **Rewords** `CLAUDE.md` line 10 with section 4's wording, plus three clauses review pass 1
**`CLAUDE.md` line 10.** Section 4's wording (Path A there), with three additions from
# CLAUDE.md:10 (excerpt)
- A headless `claude -p` call (live ones: `scripts/lite-review.py`, `test/skills/generate-reports.bash`) never passes
```

CLAUDE.md:10 also carries `(`scripts/lite-review.py` does not pass it yet)`. The proposed docstring replacement for `:569` matches the code in Claim 2.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:18-23,117-124,133-140`, `CLAUDE.md:10`, `scripts/hermeticity-lint:569-571`

---

## Claim 10: README closure bullet — "resolves relative to the referring file first ..., and also searches the token's basename in `search_dirs`, for every reference and on top of the first lookup — that search exists because a source path is usually built from a variable ... and cannot be resolved literally"

**Location:** `scripts/hermeticity/adapters/README.md:50-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_resolve_basename_in_dirs` and `_shell_refs` in full; does not establish the "first" ordering as more than append order (both results are kept), and the "every reference" wording omits the empty-basename skip (a token ending in `/`).
**Legibility-target:** for-orchestrator-synthesis

See the quote at Claim 2 (`scripts/hermeticity-lint:581-602`): every token from `_shell_refs` goes through (2) regardless of (1). (1) runs only when `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)`, so a `$VAR` path reaches only (2), which supports "cannot be resolved literally".

**Evidence:** `scripts/hermeticity-lint:527-602`

---

## Claim 11: "the generator inside it holds a live `claude -p`"

**Location:** `scripts/hermeticity/adapters/README.md:69`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the single invocation in `test/skills/generate-reports.bash`; does not establish that no other `test/skills/` file spawns `claude`.
**Legibility-target:** for-orchestrator-synthesis

See Claim 4: `claude_args=(-p ...` at `:227` and the one invocation `| claude "${claude_args[@]}"` at `:286`.

**Evidence:** `test/skills/generate-reports.bash:227`, `test/skills/generate-reports.bash:286`

---

## Claim 12a: "4d39475 was INDIRECT: the suite sourced self-improvement.sh (deleted since, with the self-improvement loop)"

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what 4d39475 changed and whether the sourced script still exists; does not establish the pre-existing clause "which held the live `claude -p`" (unchanged on this branch).
**Legibility-target:** for-orchestrator-synthesis

`git show 4d39475 --stat` → `fix(test): stub the claude CLI in suites that reach finalize_round_log`, touching `test/round-log-functions.bats` and `test/scripts/self-improvement-smoke.bats`. Both suites sourced the script at that commit:

```
# git show 4d39475:test/round-log-functions.bats:12
  source "$BATS_TEST_DIRNAME/../scripts/self-improvement.sh"
# git show 4d39475:test/scripts/self-improvement-smoke.bats:22
  source "$REPO_ROOT/scripts/self-improvement.sh"
```

`ls scripts/self-improvement.sh` → `No such file or directory`; `git show --stat 9c392ac1` lists `scripts/self-improvement.sh | 2052 ----`. ("the suite" is singular, but 4d39475 touched two suites; both sourced it.)

**Evidence:** `git show --stat 4d39475`, `git show --stat 9c392ac1`

---

## Claim 12b: "search_dirs is searched as well, by basename, for every reference: it is the only lookup that resolves a variable-built path"

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the shell resolver `_resolve_basename_in_dirs`; does not establish the Python `module_path` resolver, which this adapter does not use (`"resolve": "basename_in_dirs"`, `bash.json:25`).
**Legibility-target:** for-orchestrator-synthesis

Same code as Claim 2: (1) is gated by `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)` (`scripts/hermeticity-lint:586`), which rejects `$`, `{` and quotes, so only (2) (`:593-601`) can match a variable-built token. It now agrees with the sibling `_search_dirs_comment` (`bash.json:29`: "The lookup is additive, not a fallback").

**Evidence:** `scripts/hermeticity-lint:583-602`, `scripts/hermeticity/adapters/bash.json:24-30`

---

## Claim 13: "Not a bare `! grep` (FP-168)"

**Location:** `test/hermeticity-lint.bats:897`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP label and that the next lines are an explicit `if ... return 1`; does not establish the test's other assertions.
**Legibility-target:** for-orchestrator-synthesis

```
# test/hermeticity-lint.bats:897-901 (excerpt; enclosing @test continues past :901 — read)
  # Not a bare `! grep` (FP-168): fail explicitly if the suite's own line spawns.
  if echo "$output" | grep -qE '^test/generate-reports\.bats[[:space:]]+spawns:'; then
    echo "generate-reports.bats itself is reported as a spawn site: the anchor is no longer indirect" >&2
    return 1
```

FP-168 is the bare-bang-grep pattern (`docs/failure-patterns.md:310`, Claim 3).

**Evidence:** `test/hermeticity-lint.bats:894-901`, `docs/failure-patterns.md:310`

---

## Commit message (d2f4decc)

Its claims ("search_dirs is additive, not a fallback; FP-168, not FP-023, for a bare ! grep; one live claude -p in the generator; the spike doc consumer is retired. Comment and doc changes only.", and out-of-path rows listed in the research doc) are covered by Claims 2, 3, 4, 1a, 7 and 9: all Verified. "The spike doc consumer is retired" is true; the edit it describes carries Claim 1b's error.

---

## Claims Requiring Attention

### Incorrect
- **Claim 1b** (`docs/spikes/invocation-logger-hook-point.md:29`): "the events now have no reader" is false; `scripts/skill-usage-report.sh:114-115` still counts `skill_completed`/`agent_completed` events by name. Say the `duration_ms`/`total_tokens` (and `via`) fields have no reader.

### Stale
- (none)

### Mostly Accurate
- **Claim 8** (`docs/working/research-2026-12-06-removal-stale-comments.md:60`): 10,764 is the line count of deleted files. The removal commit deleted 11,010 lines (11,016 across the branch). Name the measure.

### Unverifiable
- (none)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at /workspace/.worktrees/wt-2026-12-06-removal-stale-comments/docs/reviews/code-fact-check-report-2026-12-06-removal-stale-comments-p1.md, structured per the code-fact-check skill, with `**Commit:** d2f4decc` and `**Replication:** k=1 (loop pass, decision 031)` in the header, and its full content also returned in your final message.
- Answered: all seven brief items. (1) search_dirs is additive and the only variable-path lookup: Verified. (2) one live `claude -p` in the generator: Verified. (3) 4d39475 suites sourced the now-deleted `self-improvement.sh`: Verified. (4) FP-168, not FP-023: Verified. (5) past consumer: Verified, but "no reader": Incorrect (`skill-usage-report.sh`). (6) research doc line references: all Verified, except the 10,764 measure: Mostly accurate. (7) commit message: Verified. Executed checks (bats 52/52, lint exit 0, JSON parse) reproduced.
- Out of scope: other `test/skills/` files that mention `claude`; readers of `usage.jsonl` outside the repo; the merits of the proposed out-of-path edits. No hallucination-pattern entry added (no fabricated symbol found).
- Escalate: none. Claim 1b is a one-line doc fix on this branch's own edit. All probes ran under `timeout` and exited before the report was written.
