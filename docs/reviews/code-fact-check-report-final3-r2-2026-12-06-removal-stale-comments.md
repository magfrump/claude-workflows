Commit: 54e02917

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-06-removal-stale-comments`)
**Scope:** branch `docs/removal-stale-comments`, `git diff 0853c71f...54e02917` (five non-record files) plus the four commit messages; review records checked only for rubric-vs-git consistency and merged-vs-replicate consistency
**Checked:** 2026-12-06
**Commit:** 54e02917
**Replication:** final confirming pass, replicate r2 of k=3
**Total claims checked:** 29
**Summary:** 26 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first; no claim below matches a logged pattern. Executed-claim output was captured to `/tmp/claude-1000/s/476936678491/scratchpad/fc-final3-r2/` (bats.txt, lint.txt, closure.txt, ts.txt) rather than `docs/reviews/execution-logs/`, because this pass may write only its report. Timestamp of the executed runs: 2026-12-07T04:53:04Z (UTC; 2026-12-06 local). No process started by this pass is still running.

---

## Claim 1: Rubric `code-review-rubric-2026-12-06-removal-stale-comments.md` is consistent with git

**Location:** `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md:1-40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `Commit: dce0aea3` stamp, the 0853c71f...dce0aea3 range, A1-A8 commit/line citations, and "Fixed in the commit after dce0aea3" (= 54e02917); does not establish the rubric's severity judgements.
**Legibility-target:** for-orchestrator-synthesis

`git log --oneline 0853c71f..HEAD` gives `54e02917`, `dce0aea3`, `7542bc8f`, `d2f4decc` in that order, so "the commit after dce0aea3" is 54e02917, and `git show --stat 54e02917` touches exactly the spike doc, research doc and `bash.json` that A3-A6 claim fixed. A1's citation holds: `scripts/skill-usage-report.sh:115` reads `select(.event and .name and ...) | [.event, .name, .ts, .project] | @tsv`. A7 holds: the p1 report's header says `**Total claims checked:** 13` / `11 verified` (`:8-9`) while it has 15 `## Claim N` sections and 13 `**Verdict:** Verified` lines (paraphrased — no quote available because these are grep counts over the file). A8's subject (commit 7542bc8f text) is quoted in Claim 26.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md:1-40`, `scripts/skill-usage-report.sh:114-116`, `docs/reviews/code-fact-check-report-p1-2026-12-06-removal-stale-comments.md:8-9`

---

## Claim 2: Merged report `code-fact-check-report-final-...` matches its three replicates

**Location:** `docs/reviews/code-fact-check-report-final-2026-12-06-removal-stale-comments.md:1-201`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each merged claim's "Replicate verdicts" line against the replicates' `**Verdict:**` lines, and the 15/5/0/1/0 summary; does not re-verify the replicates' own claims, and does not cover header form (the merged file carries `**Commit:** dce0aea3` at `:5` but no bare `Commit:` line 1 as the replicates do).
**Legibility-target:** for-orchestrator-synthesis

Every replicate verdict the merged report cites matches the replicate files (paraphrased — no quote available because this is a cross-file tabulation of ~60 verdict lines): Claim 1 = r1 C1 Verified / r2 C2a Incorrect / r3 C2 Verified; Claim 3 = r1 C6 Mostly accurate / r2 C7, r3 C7 Verified; Claim 4 = r3 C16 Mostly accurate; Claim 5 = r1 C12 Mostly accurate; Claim 6 = r2 C1 Mostly accurate; Claim 7 = r2 C19 Mostly accurate. Replicate claim counts (r1 20, r2 23, r3 19) match their headers. The merged summary sums correctly: Claims 2, 8, 9, 10 and the 11-21 cluster Verified (15), Claims 3-7 Mostly accurate (5), Claim 1 Incorrect (1).

**Evidence:** `docs/reviews/code-fact-check-report-final-r1-2026-12-06-removal-stale-comments.md`, `-final-r2-`, `-final-r3-` (their `**Verdict:**` lines)

---

## Claim 3: "`scripts/lib/si-morning-summary.sh` read the `via` field to count invocations"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_preaggregate_usage_log` and `_count_invocations` at `9c392ac1^` (read in full); does not establish other consumers of `via` at that commit.
**Legibility-target:** for-orchestrator-synthesis

```bash
# git show 9c392ac1^:scripts/lib/si-morning-summary.sh :1246-1248
        (if (.event == "skill" and .via == "skill_tool")
            or (.event == "workflow" and .via == "file_read") then
            "INVOKE\t\(.event)\t\(.name)"
```

and the fallback path `local via_filter=".via == \"skill_tool\""` (`:1295`) inside `_count_invocations` (`:1268-1303`), whose output is the invocation count.

**Evidence:** `git show 9c392ac1^:scripts/lib/si-morning-summary.sh` lines 1225-1303

---

## Claim 4: "and looked for `duration_ms`/`total_tokens` (as METRIC rows ...) only on `skill` and `workflow` events, so it never read the completed events' fields"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both paths of `_check_metric_logged` (fast pre-aggregated and fallback) and the target kinds fed to it; does not establish behaviour at commits before `9c392ac1^`.
**Legibility-target:** for-orchestrator-synthesis

Fast path's source:

```bash
# git show 9c392ac1^:scripts/lib/si-morning-summary.sh :1253-1258
        (select((.event == "skill" or .event == "workflow")
                and (.duration_ms? // null) != null)
            | "METRIC\t\(.event)\t\(.name)\tduration_ms"),
        (select((.event == "skill" or .event == "workflow")
                and (.total_tokens? // null) != null)
            | "METRIC\t\(.event)\t\(.name)\ttotal_tokens")
```

The fallback in `_check_metric_logged` (`:1309-1338`) selects `.event == $e` with `$e` the target kind, and targets come only from `_resolve_hypothesis_target`, which emits only `skill:*|workflow:*` (`:1126-1127`, `case "$classified" in skill:*|workflow:*) printf ...`). The completed events carry other names: `hooks/log-usage-post.sh:10-11` documents `skill_completed` / `agent_completed`, and it is `log_completion` (`:25-38`) that adds `duration_ms`/`total_tokens`, while `hooks/log-usage.sh:45-47` writes pre-events with no such fields.

**Evidence:** `git show 9c392ac1^:scripts/lib/si-morning-summary.sh` lines 1105-1130, 1225-1338; `hooks/log-usage-post.sh:10-38`; `hooks/log-usage.sh:28-47`

---

## Claim 5: "the self-improvement loop that ran it was retired at dc54a442 (2026-12-06)"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the merge id, its date and that it brings in the deletion; does not establish anything about the loop's runtime history.
**Legibility-target:** for-orchestrator-synthesis

`git log -1 dc54a442` → `dc54a442 Sun Dec 6 20:32:58 2026 -0800 Merge branch 'chore/retire-self-improvement'`; `git log --diff-filter=D -- scripts/self-improvement.sh scripts/lib/si-morning-summary.sh` → `9c392ac1 ... chore: retire and remove the self-improvement loop`, and `git merge-base --is-ancestor 9c392ac1 dc54a442` succeeds. At `4d39475`, `scripts/self-improvement.sh:154` reads `source "$SCRIPT_DIR/lib/si-morning-summary.sh"`.

**Evidence:** `git log -1 dc54a442`, `git log --diff-filter=D`, `git grep -n source 4d39475 -- scripts/self-improvement.sh`

---

## Claim 6: "No script reads `via`, `duration_ms` or `total_tokens` now; `scripts/skill-usage-report.sh` counts the events by name."

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every tracked file outside `docs/`, `archive/`, `runs/`, `test/`, `skills/`, `workflows/`, `evals/` and every reader of `usage.jsonl` in `scripts/` and `hooks/`; does not cover test suites (`test/hooks/log-usage*.bats` read the fields to assert the hooks write them) or readers outside the repo.
**Legibility-target:** for-orchestrator-synthesis

`git grep -l -E '\.via\b|"via"|duration_ms|total_tokens'` over those paths returns only `hooks/log-usage-post.sh`, a writer (paraphrased — no quote available because the claim is about absence of matches). The only `usage.jsonl` consumers in `scripts/`/`hooks/` are `hooks/lib/usage-common.sh` (shared hook preamble) and `scripts/skill-usage-report.sh`, whose reader is `select(.event and .name and ...) | [.event, .name, .ts, .project] | @tsv` (`:115`), grouping by event and name.

**Evidence:** `scripts/skill-usage-report.sh:114-116`, `git grep` as above

---

## Claim 7: Status note still coherent: "Gaps #1 (duration), #2 (real-use vs consult), and #5 (metric stream) below are now implemented: `hooks/log-usage-post.sh` emits ..."

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the status note at `:29` read as one paragraph; does not cover the rest of the file (see Claim 8 for `:57`), and "implemented" is read as "the hooks emit the fields", which the code supports, not "a consumer used them".
**Legibility-target:** for-orchestrator-synthesis

The note's first half says the hooks emit the fields (true: `hooks/log-usage-post.sh:37-38` adds `duration_ms`/`total_tokens`; `hooks/log-usage.sh:47` adds `via`), and the rewritten half says the one consumer used `via` but never the completed events' fields. The two halves do not contradict each other: gap #5 "metric stream" is about the stream existing, which it does. Confidence Medium only because a reader could take "implemented" for gap #5 to include consumption.

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:29`, `hooks/log-usage-post.sh:36-38`, `hooks/log-usage.sh:45-47`

---

## Claim 8: (pre-existing, same file, in the brief's Paths) "`duration_ms`/`total_tokens` on the completion events now feed METRIC rows that `scripts/lib/si-morning-summary.sh` aggregated for precondition gating until the self-improvement loop was retired on 2026-12-06."

**Location:** `docs/spikes/invocation-logger-hook-point.md:57`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gap #5 resolution note at `:57` against the removed library and against `:29` as rewritten by this branch; does not establish whether `:19-20` ("the METRIC rows below no longer have a reader", which points at this line) also needs rewording.
**Legibility-target:** for-author

Same mechanism Claim 4 refutes: the removed library emitted METRIC rows only for `.event == "skill" or .event == "workflow"` (`git show 9c392ac1^:scripts/lib/si-morning-summary.sh` :1253-1258, quoted in Claim 4), and completion events are named `skill_completed`/`agent_completed` (`hooks/log-usage-post.sh:10-11`), so completion-event fields never fed a METRIC row. The line was written at 9c392ac1 (`git blame -L 57,57` → `9c392ac16c ... 2026-12-06`), not by this branch, but it now directly contradicts the branch's rewritten `:29` ("so it never read the completed events' fields") in the same doc, and the doc is in this brief's `Paths:`. Precise version: "(Resolved 2026-06-24: the completion events carry `duration_ms`/`total_tokens`; `scripts/lib/si-morning-summary.sh` looked for them only on `skill`/`workflow` events and so never read them; it was removed on 2026-12-06.)"

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:19-20,29,57`; `git show 9c392ac1^:scripts/lib/si-morning-summary.sh` lines 1243-1259; `hooks/log-usage-post.sh:10-11`

---

## Claim 9: "Failure-pattern grep: none relevant (... FP-190 is a false comment over a fail-open bug, not doc drift)"; "Branch: ... (dispatched at 0853c71f)"; Brief path

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:3-7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers FP-190's text, the brief file's existence and the base commit; does not judge the relevance call.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:332` reads `**FP-190** 2026-11-24 symptom:helper-called-inside-command-substitution-swallowed-its-awk-failure-errexit-not-inherited-so-a-comment-claiming-the-read-stops-was-false...`. `docs/working/briefs/2026-12-06-removal-stale-comments.md` exists; `0853c71f` is the base (`git log 0853c71f..HEAD` lists exactly the branch's four commits).

**Evidence:** `docs/failure-patterns.md:332`, `docs/working/briefs/2026-12-06-removal-stale-comments.md:23-26`

---

## Claim 10: A14: "`_resolve_basename_in_dirs` in `scripts/hermeticity-lint` (lines ~582-602) runs the relative lookup and then, unconditionally, the basename search over every `search_dirs` entry ... The lint's own docstring (line 569, 'as the fallback')"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:13`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_resolve_basename_in_dirs` in full (`:561-603`); "unconditionally" holds except for a token whose basename is empty (`if not base: continue`), which is not a real reference.
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/hermeticity-lint:594-602 (enclosing function :561-603 — read)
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

Step (2) sits outside the `if re.fullmatch(...)` of step (1) (`:585`), so it runs for every token. `:569` reads `2. BASENAME IN \`search_dirs\`, as the fallback for a path built from a variable`.

**Evidence:** `scripts/hermeticity-lint:561-603`

---

## Claim 11: A15: "`docs/failure-patterns.md:310` FP-168 is 'bare-bang-grep-cannot-fail-a-bats-test'; FP-023 (`:165`) is `run !` without a version floor ... The removal's research doc (:135, :139) carries the same label"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two FP entries and the two cited lines.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:165`: `**FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor`; `:310`: `**FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion`. Removal research doc `:135` `Failure-pattern grep: FP-008, FP-023, FP-024` and `:139` `- FP-023 (a bare \`! grep\` in bats is ambiguous)`.

**Evidence:** `docs/failure-patterns.md:165,310`; `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135,139`

---

## Claim 12: A16: "`test/skills/generate-reports.bash` has one `claude` invocation (line 286)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:15`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `claude` token in the file (all others are comments or the `claude_args` array built at `:227-243`); does not establish how many times the call runs per invocation.
**Legibility-target:** for-orchestrator-synthesis

`grep -n claude test/skills/generate-reports.bash` shows one command use, `:286` `    | claude "${claude_args[@]}" \`; every other hit is a comment or `claude_args` assignment (paraphrased — no quote available because the claim covers absence of other invocations across 20 grep hits).

**Evidence:** `test/skills/generate-reports.bash:227-291`

---

## Claim 13: A17: "Review passes corrected two drafts: ... the removed library read `via` but looked for `duration_ms`/`total_tokens` only on `skill`/`workflow` events ... (pass 2, from `git show 9c392ac1^:scripts/lib/si-morning-summary.sh`, the jq block near line 1245)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mechanism and the line pointer; does not re-check pass 1's finding beyond Claim 6.
**Legibility-target:** for-orchestrator-synthesis

The jq program runs `:1243-1259` of `9c392ac1^:scripts/lib/si-morning-summary.sh`, with the INVOKE filter at `:1246` and METRIC selects at `:1253-1258` (quoted in Claims 3-4), so "near line 1245" is accurate.

**Evidence:** `git show 9c392ac1^:scripts/lib/si-morning-summary.sh` lines 1243-1259

---

## Claim 14: "`bash.json` also named the deleted `self-improvement.sh` without saying it is gone, in the singular (4d39475 fixed two suites), and said that script 'held' the live `claude -p` (the call was in `scripts/lib/si-morning-summary.sh`, which it sourced)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old `_comment` and 4d39475's history; see Claim 22 for the new text.
**Legibility-target:** for-orchestrator-synthesis

Old text (branch diff `-` line): `4d39475 was INDIRECT: the suite sourced self-improvement.sh, which held the live \`claude -p\``. `git show --stat 4d39475` lists `test/round-log-functions.bats` and `test/scripts/self-improvement-smoke.bats`. The call: `4d39475:scripts/lib/si-morning-summary.sh:861` `raw=$(claude -p "$prompt" 2>/dev/null | tr -d '\r') || raw=""` inside `_compute_contrastive_pair` (`:784`).

**Evidence:** `git show 0853c71f:scripts/hermeticity/adapters/bash.json` line 24; `git show --stat 4d39475`; `git grep -n claude 4d39475 -- scripts/lib/si-morning-summary.sh`

---

## Claim 15: Design notes: "matching the newer paragraph at ~line 69 ('searched as well, by basename, for every reference')"; "the 2026-09-24 re-verification note already records the file's removal"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:24-25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two pointers.
**Legibility-target:** for-orchestrator-synthesis

`scripts/hermeticity/adapters/README.md:70-71`: `The adapter's \`search_dirs\` list is searched as / well, by basename, for every reference`. Spike doc `:19-20`, closing the re-verification paragraph: `` `scripts/lib/si-morning-summary.sh` was removed on 2026-12-06 with the self-improvement / loop``.

**Evidence:** `scripts/hermeticity/adapters/README.md:66-74`; `docs/spikes/invocation-logger-hook-point.md:9-20`

---

## Claim 16: Verification: "`bats test/hermeticity-lint.bats`: 52/52 ok", "`scripts/hermeticity-lint --root .`: exit 0", "`bash.json` parses as JSON", "No behaviour change"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:29-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three commands at 54e02917 and the diff's file kinds; does not establish the full test suite.
**Legibility-target:** for-orchestrator-synthesis

Commands, cwd `/workspace/.worktrees/wt-2026-12-06-removal-stale-comments`, 2026-12-07T04:53:04Z UTC: `timeout 600 bats test/hermeticity-lint.bats` exit 0, 52 `ok`, 0 `not ok`; `timeout 300 scripts/hermeticity-lint --root .` exit 0; `python3 -I -c 'import json,sys;json.load(open(sys.argv[1]))' scripts/hermeticity/adapters/bash.json` exit 0. The diff of the five non-record files changes only Markdown, one bats `#` comment line (`test/hermeticity-lint.bats:897`) and one `_comment` string in `bash.json` (paraphrased — no quote available because this is a whole-diff property, shown in Claims 19-23).

**Evidence:** `/tmp/claude-1000/s/476936678491/scratchpad/fc-final3-r2/bats.txt`, `/tmp/claude-1000/s/476936678491/scratchpad/fc-final3-r2/lint.txt`, `/tmp/claude-1000/s/476936678491/scratchpad/fc-final3-r2/ts.txt`

---

## Claim 17: Out-of-path item 1: replace `:569` with "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the replacement against the code (Claim 10) and that step (1) cannot resolve a variable path; does not establish that the gate policy ("not editable on a self-merge brief") is right.
**Legibility-target:** for-orchestrator-synthesis

Step (1) is guarded by `if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):` (`scripts/hermeticity-lint:585`), which rejects `$`, so only step (2) can resolve a variable-built path. The current docstring continues `(\`source "$BATS_TEST_DIRNAME/../scripts/foo.sh"\`), which cannot be resolved / literally.` (`:570-571`), which still reads correctly after the proposed text.

**Evidence:** `scripts/hermeticity-lint:561-603`

---

## Claim 18: Out-of-path item 2: removal research doc `:135` and `:139` "FP-023" should read "FP-168"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** As Claim 11.
**Legibility-target:** for-orchestrator-synthesis

See Claim 11's quotes of `:135` and `:139`; FP-168 is the bare-`! grep` entry.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135,139`; `docs/failure-patterns.md:310`

---

## Claim 19: Out-of-path item 3: removal research doc `:20-21` and `:117-124` list pass 1's three CLAUDE.md additions but not the two clauses pass 2 added (commit 36f4deee): "live ones:" and "(lite-review.py does not pass it yet)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's CLAUDE.md hunk and the cited lines.
**Legibility-target:** for-orchestrator-synthesis

`git show 36f4deee -- CLAUDE.md` changes only `(\`scripts/lite-review.py\`, ...)` → `(live ones: \`scripts/lite-review.py\`, ...)` and `\`--strict-mcp-config\` does;` → `\`--strict-mcp-config\` does (\`scripts/lite-review.py\` does not pass it yet);`. Removal doc `:20` `plus three clauses review pass 1` and `:117` `**\`CLAUDE.md\` line 10.** Section 4's wording (Path A there), with three additions from` through `:124`; neither mentions the two clauses.

**Evidence:** `git show 36f4deee -- CLAUDE.md`; `docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21,117-124`

---

## Claim 20: Out-of-path item 4: row 93 "~10,600-line deletion"; "the removal's deleted files held 10,764 lines ... the removal commit 9c392ac1 deleted 11,010 lines in all"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:41`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two sums and row 93's text; does not verify the "2026-12-03 estimate" provenance.
**Legibility-target:** for-orchestrator-synthesis

`git show --numstat --format= --diff-filter=D 9c392ac1 | awk '{s+=$2} END{print s}'` → `10764`; `git show --shortstat --format= 9c392ac1` → `60 files changed, 101 insertions(+), 11010 deletions(-)` (cwd as Claim 16, exit 0, output inline in this pass's transcript only). `docs/decisions/log.md:116` (row 93) contains `with a size-cap waiver for this ~10,600-line deletion`.

**Evidence:** `docs/decisions/log.md:116`, `git show --numstat 9c392ac1`

---

## Claim 21: README closure bullet: "resolves relative to the referring file first ..., and also searches the token's basename in `search_dirs`, for every reference and on top of the first lookup — that search exists because a source path is usually built from a variable ... and cannot be resolved literally"

**Location:** `scripts/hermeticity/adapters/README.md:50-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_resolve_basename_in_dirs` and `_shell_refs` (both read in full, `:527-558`, `:561-603`) and one real closure run; does not cover the empty-basename skip.
**Legibility-target:** for-orchestrator-synthesis

Code as quoted in Claim 10. `_shell_refs` returns each directive target, assignment value and script-command token without filtering (`out.append(tokens[1][0])`, `out.append(value)`, `out.append(cmd)` at `:546`, `:552`, `:557`), and every returned token goes through step (2). Execution: `timeout 120 scripts/hermeticity-lint --root . --closure test/generate-reports.bats` (cwd as Claim 16, exit 0) lists `test/skills/generate-reports.bash  spawns: claude`, reached via `GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"` (`test/generate-reports.bats:14`), a variable-built path resolvable only by basename in `search_dirs` (which include `test/skills`).

**Evidence:** `scripts/hermeticity-lint:527-603`; `test/generate-reports.bats:14`; `/tmp/claude-1000/s/476936678491/scratchpad/fc-final3-r2/closure.txt`

---

## Claim 22: "(`test/skills/` was: 20 suites `load` from it, and the generator inside it holds a live `claude -p`.)"

**Location:** `scripts/hermeticity/adapters/README.md:69`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the changed "a live `claude -p`" part (Claim 12); the unchanged "20 suites" count is not re-checked.
**Legibility-target:** for-orchestrator-synthesis

One invocation at `test/skills/generate-reports.bash:286` (`| claude "${claude_args[@]}" \`).

**Evidence:** `test/skills/generate-reports.bash:286`

---

## Claim 23: bash.json: "4d39475 was INDIRECT: its two suites sourced self-improvement.sh (deleted since, with the self-improvement loop), which reached the live `claude -p` through a library it sourced."

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 4d39475's two suites, their `source` lines, the sourced library and the call path; does not establish the round-log suite actually reached the call (4d39475 says it was skipping by fixture accident, but "could reach" is the closure's own sense).
**Legibility-target:** for-orchestrator-synthesis

`git show 4d39475:test/round-log-functions.bats` line 12 `source "$BATS_TEST_DIRNAME/../scripts/self-improvement.sh"`; `git show 4d39475:test/scripts/self-improvement-smoke.bats` line 22 `source "$REPO_ROOT/scripts/self-improvement.sh"`. Path: `finalize_round_log` (`4d39475:scripts/self-improvement.sh:125`) calls `generate_morning_summary` (`:138`), defined in `scripts/lib/si-morning-summary.sh:90`, sourced at `self-improvement.sh:154`, which reaches `_compute_contrastive_pair` (`:761`) and `claude -p` (`:861`); the 4d39475 message names the same chain `finalize_round_log -> generate_morning_summary -> _compute_contrastive_pair`. Deleted at 9c392ac1 (`ls scripts/self-improvement.sh` → no such file).

**Evidence:** `git show 4d39475`; `git grep -n 'finalize_round_log()\|generate_morning_summary' 4d39475 -- scripts`

---

## Claim 24: bash.json: "Resolution is relative to the referring file first ..., and search_dirs is searched as well, by basename, for every reference: it is the only lookup that resolves a variable-built path."

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 21.
**Legibility-target:** for-orchestrator-synthesis

Same code (`scripts/hermeticity-lint:585` guard on step 1; `:594-602` step 2, quoted in Claim 10) and the same closure run as Claim 21.

**Evidence:** `scripts/hermeticity-lint:561-603`; `/tmp/claude-1000/s/476936678491/scratchpad/fc-final3-r2/closure.txt`

---

## Claim 25: "# Not a bare `! grep` (FP-168): fail explicitly if the suite's own line spawns."

**Location:** `test/hermeticity-lint.bats:897`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP id and that the following lines fail explicitly; the test's pass is in Claim 16.
**Legibility-target:** for-orchestrator-synthesis

`:898-901` `if echo "$output" | grep -qE '^test/generate-reports\.bats[[:space:]]+spawns:'; then ... return 1` (excerpt ends :901; enclosing @test continues past it — read); FP-168 per `docs/failure-patterns.md:310`.

**Evidence:** `test/hermeticity-lint.bats:893-902`; `docs/failure-patterns.md:310`

---

## Claim 26: Commit 7542bc8f: "scripts/skill-usage-report.sh still counts the usage events by name, so only their duration_ms, total_tokens and via fields lost their reader; the 10,764 figure counts deleted files only (the removal commit deleted 11,010 lines)"

**Location:** `git log -1 --format=%B 7542bc8f`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against the removed library; the counts are Verified (Claim 20).
**Legibility-target:** for-author

Only `via` had a reader that was removed (Claim 3); `duration_ms`/`total_tokens` on the completed events never had one (Claim 4), so "lost their reader" is right for the conclusion (no reader now) but imprecise for two of the three fields. Already acknowledged as rubric A8; commit history is not rewritten.

**Evidence:** `git log -1 --format=%B 7542bc8f`; Claims 3-4

---

## Claim 27: Commit 54e02917: "si-morning-summary.sh never read the completed events' duration_ms/total_tokens (its METRIC filter matched only skill/workflow events) and read via as an invocation filter; the spike doc now says so. bash.json names both suites 4d39475 fixed and says the deleted script reached claude -p through a library. ... review files renamed to end in the brief stem"

**Location:** `git log -1 --format=%B 54e02917`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every factual clause; the "Notes:" line is checked against rubric A7/A8.
**Legibility-target:** for-author

The mechanism clauses hold (Claims 3-4), and the renames hold (`git show --stat -M 54e02917`: `...report-p1-2026-12-06-removal-stale-comments.md}` and `...ew-rubric-2026-12-06-removal-stale-comments.md}` renamed, from `-removal-stale-comments-p1.md` and `-docs-removal-stale-comments.md` per `git show --stat dce0aea3`/`7542bc8f`). Imprecise: `bash.json` does not *name* the suites; it says "its two suites" (`bash.json:24`). Precise version: "bash.json says 4d39475 fixed two suites". "the spike doc now says so" holds for `:29`, though `:57` still says the opposite (Claim 8).

**Evidence:** `git show --stat -M 54e02917`; `scripts/hermeticity/adapters/bash.json:24`

---

## Claim 28: Commit d2f4decc: "search_dirs is additive, not a fallback; FP-168, not FP-023, for a bare ! grep; one live claude -p in the generator; the spike doc consumer is retired. Comment and doc changes only." Notes: "out-of-path rows (lint docstring, removal research doc, log row 93) listed in the research doc"

**Location:** `git log -1 --format=%B d2f4decc`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each clause against Claims 10-12, 20, 25 and `git show --stat d2f4decc`.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat d2f4decc` touches the spike doc, research doc, README, `bash.json` and `test/hermeticity-lint.bats` only (paraphrased — no quote available because this is a file-list property); out-of-path items 1, 2 and 4 of the research doc are the three it names.

**Evidence:** `git show --stat d2f4decc`

---

## Claim 29: Commit dce0aea3: "docs(review): rubric for review pass 1 ... Notes: core critics skipped as copy-only diff (rubric lists signals)"

**Location:** `git log -1 --format=%B dce0aea3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file the commit adds and the rubric's skipped-critics section.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat dce0aea3` adds one rubric file (83 lines); the rubric's "Skipped Core Critics" table lists security, performance and API-consistency with the signal `git diff --stat: Markdown, one bats comment line, one JSON _comment value`.

**Evidence:** `git show --stat dce0aea3`; `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md` (Skipped Core Critics section)

---

## Claims Requiring Attention

### Incorrect
- **Claim 8** (`docs/spikes/invocation-logger-hook-point.md:57`): gap #5's resolution note says completion-event `duration_ms`/`total_tokens` "feed METRIC rows that si-morning-summary.sh aggregated"; the removed library only matched `skill`/`workflow` events, and the line contradicts the branch's own rewritten `:29`. Pre-existing (9c392ac1) but in this brief's Paths; reword as suggested in Claim 8.

### Stale
- none

### Mostly Accurate
- **Claim 26** (commit 7542bc8f): "only ... duration_ms, total_tokens and via fields lost their reader"; only `via` lost one (already rubric A8, acknowledged).
- **Claim 27** (commit 54e02917): "bash.json names both suites"; it says "its two suites" without naming them. History; no action unless messages are rewritten.

### Unverifiable
- none

---

## Goal-Alignment Note

- **Success criterion (restated verbatim):** "A code-fact-check report saved at /workspace/.worktrees/wt-2026-12-06-removal-stale-comments/docs/reviews/code-fact-check-report-final3-r2-2026-12-06-removal-stale-comments.md, structured per the code-fact-check skill, with `Commit: 54e02917` at the top, and a short summary of non-Verified claims in your final message."
- **Answered:** all seven priority items: (1) Claims 10, 17, 21, 24; (2) Claims 12, 22; (3) Claims 14, 23; (4) Claim 25; (5) Claims 3-8; (6) Claims 9-20; (7) Claims 26-29; review records: Claims 1-2.
- **Out of scope:** each replicate's own claims; the "20 suites" count (unchanged text); policy judgements (self-merge editability, A-row severities).
- **Escalate:** Claim 8 — one Incorrect pre-existing line in a file inside the brief's Paths that now contradicts the branch's fix; the author should decide whether to fix it on this branch (recommended: it is in Paths and one sentence) before self-merge.
