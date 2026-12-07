Commit: 54e02917

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-stale-comments`)
**Scope:** branch `docs/removal-stale-comments`, `git diff 0853c71f...54e02917` (five non-record files), the four commit messages, and the review records' consistency (rubric vs git; merged final report vs its three replicates)
**Checked:** 2026-12-06
**Replication:** final confirming pass k=3, replicate r1
**Total claims checked:** 27
**Summary:** 20 verified, 4 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Closest class: the `build-loop.sh --check-answer` entry (a name asserted from memory of where it is used) resembles Claim 17b (a file called "gate's own code" that the gate's own definition does not list); no claim fabricates a symbol, so nothing is appended to the log.

Execution logs (captured outside the repo because this pass may write only its report): `/tmp/claude-1000/s/476936678491/scratchpad/fc-final3-r1/{bats.out,lint.out,json.out,probe.out,probe/probe.py}`. All probes ran under `timeout` and exited; none is left running.

---

## Claim 1: Rubric `code-review-rubric-2026-12-06-removal-stale-comments.md` is consistent with git

**Location:** `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md:1-35`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `Commit:`/`Fact-check runs:` header, A1-A8's "Fixed at" commits and A7's counts; does not establish that rubric rows A1-A8 are the complete set of findings (Claims 5 and 17b below are new).
**Legibility-target:** for-orchestrator-synthesis

The rubric says `Commit: dce0aea3` / `Fact-check runs: 1, 3`, A1-A2 "✅ Fixed at 7542bc8f", A3-A6 "✅ Fixed in the commit after dce0aea3". `git log --oneline 0853c71f..HEAD` gives `7542bc8f`, `dce0aea3`, `54e02917` in that order, and the A3-A6 fixes are in 54e02917's diff (spike doc :29, bash.json `_comment`, research doc). A7 ("p1 fact-check report header says 13 claims, 11 verified; body has 15 sections, 13 Verified"): `grep -c '^## Claim '` gives 15 and `grep -c '^\*\*Verdict:\*\* Verified'` gives 13 on the p1 report, whose header reads `**Total claims checked:** 13` / `**Summary:** 11 verified, ...`. The renames in 54e02917 (`R100 ...-p1.md`, `R054 ...docs-removal-stale-comments.md`) match the commit message.

**Evidence:** `git log --name-status 0853c71f..HEAD -- docs/reviews`, `docs/reviews/code-fact-check-report-p1-2026-12-06-removal-stale-comments.md:1-9`

---

## Claim 2: Merged report `code-fact-check-report-final-2026-12-06-removal-stale-comments.md` matches its three replicates

**Location:** `docs/reviews/code-fact-check-report-final-2026-12-06-removal-stale-comments.md:1-201`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each merged cluster's "Replicate verdicts" line and the most-severe-wins verdict against the replicates' `**Verdict:**` lines, and the header arithmetic; does not re-check the replicates' own claims.
**Legibility-target:** for-orchestrator-synthesis

Replicate non-Verified verdicts: r1 Claim 6 and 12 Mostly accurate; r2 Claim 1 and 19 Mostly accurate, 2a Incorrect; r3 Claim 16 Mostly accurate (paraphrased — no quote available because the claim is a tabulation of `grep '^\*\*Verdict'` output over three files). The merged report maps them to its Claim 3 (r1 MA), 5 (r1 MA), 6 (r2 MA), 7 (r2 MA), 1 (r2 Incorrect), 4 (r3 MA), each with the most severe verdict. Header "21 ... 15 verified, 5 mostly accurate, 1 incorrect" = Claim 1 (I) + Claims 3-7 (5 MA) + Claims 2, 8-10 and the 11-21 cluster (15 V). Replicate headers (r1 20 = 18+2; r2 23 = 20+2+1; r3 19 = 18+1) match their section counts.

**Evidence:** `docs/reviews/code-fact-check-report-final-2026-12-06-removal-stale-comments.md:9,24,42,60,76,92,108,124,188`; replicate files `-final-r1-`, `-final-r2-`, `-final-r3-`

---

## Claim 3: "the METRIC rows below no longer have a reader"

**Location:** `docs/spikes/invocation-logger-hook-point.md:19-20`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether a reader of METRIC rows exists now and whether the rows "below" (gap #5, :57) ever had one; does not cover line 29 (Claims 4a-4e).
**Legibility-target:** for-author

Literally true: the only METRIC reader, `_LOG_METRIC_FLAGS` in the removed library, is gone (`ls scripts/lib/si-morning-summary.sh` → "No such file"). But "no longer" and "the METRIC rows below" point at :57's claim that the completion events' fields fed them, which the old code refutes (Claim 5): the rows were only ever emitted for `skill`/`workflow` events, which `hooks/log-usage.sh` never writes with `duration_ms`. Pre-existing line (written by 9c392ac1, `git blame`), unchanged by this branch. Precise version: "the METRIC aggregation below was removed with it" or drop the sentence now that :29 says the fields were never read.

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:19-20`, `git show 9c392ac1^:scripts/lib/si-morning-summary.sh` lines 1225-1259

---

## Claim 4a: "`scripts/lib/si-morning-summary.sh` read the `via` field to count invocations"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both paths of `_count_invocations` (pre-aggregated and per-call fallback) at `9c392ac1^`; does not establish behaviour at earlier commits.
**Legibility-target:** for-orchestrator-synthesis

```bash
# git show 9c392ac1^:scripts/lib/si-morning-summary.sh:1246-1248 (excerpt ends :1248; enclosing _preaggregate_usage_log continues to :1259 — read)
        (if (.event == "skill" and .via == "skill_tool")
            or (.event == "workflow" and .via == "file_read") then
            "INVOKE\t\(.event)\t\(.name)"
```

```bash
# same file :1295-1296 (excerpt ends :1296; enclosing _count_invocations continues to :1304 — read)
        local via_filter=".via == \"skill_tool\""
        [ "$kind" = "workflow" ] && via_filter=".via == \"file_read\""
```

INVOKE rows feed `_LOG_INVOKE_COUNTS`, read by `_count_invocations`, called from `_evaluate_script_preconditions` at :1464.

**Evidence:** `git show 9c392ac1^:scripts/lib/si-morning-summary.sh` lines 1225-1304, 1418-1480

---

## Claim 4b: "looked for `duration_ms`/`total_tokens` (as METRIC rows for script-evaluator precondition gating, decision 012) only on `skill` and `workflow` events, so it never read the completed events' fields"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both lookups (`_preaggregate_usage_log` jq block and `_check_metric_logged`'s fallback), the target kinds they receive, and the event names both hooks write; does not establish what a hand-written usage.jsonl line could have held.
**Legibility-target:** for-orchestrator-synthesis

```bash
# git show 9c392ac1^:scripts/lib/si-morning-summary.sh:1253-1258 (excerpt ends :1258; enclosing _preaggregate_usage_log continues to :1259 — read)
        (select((.event == "skill" or .event == "workflow")
                and (.duration_ms? // null) != null)
            | "METRIC\t\(.event)\t\(.name)\tduration_ms"),
        (select((.event == "skill" or .event == "workflow")
                and (.total_tokens? // null) != null)
            | "METRIC\t\(.event)\t\(.name)\ttotal_tokens")
```

The fallback selects `.event == $e` where `$e` is the target's kind, and targets come only from `_resolve_hypothesis_target`, which emits `skill:*|workflow:*) printf '%s\n' "$classified"` (same file :1127-1128). The fields are written only on completed events: `hooks/log-usage-post.sh:52` `log_completion "skill_completed" ...` and `:66` `log_completion "agent_completed" ...`; `hooks/log-usage.sh:45-47` builds skill/workflow events from `{ts,event,name,project,branch}` plus optional `args` and `via`, never `duration_ms`. Consumer `_check_metric_logged` is called from `_evaluate_script_preconditions` (:1475), the script-evaluator gate.

**Evidence:** `git show 9c392ac1^:scripts/lib/si-morning-summary.sh` lines 1107-1130, 1225-1259, 1309-1340, 1418-1480; `hooks/log-usage-post.sh:25-66`; `hooks/log-usage.sh:28-48`

---

## Claim 4c: "the self-improvement loop that ran it was retired at dc54a442 (2026-12-06)"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit id, date and that the loop sourced/called the library; does not establish the retirement's other effects.
**Legibility-target:** for-orchestrator-synthesis

`git log -1 dc54a442` → "2026-12-06 Merge branch 'chore/retire-self-improvement'"; its second parent contains 9c392ac1 ("chore: retire and remove the self-improvement loop"), which deletes `scripts/lib/si-morning-summary.sh` (1678 lines) and `scripts/self-improvement.sh`. At 4d39475 `scripts/self-improvement.sh:154` reads `source "$SCRIPT_DIR/lib/si-morning-summary.sh"` and `finalize_round_log` calls `generate_morning_summary` (:138).

**Evidence:** `git log -1 dc54a442`, `git show --stat 9c392ac1`, `git show 4d39475:scripts/self-improvement.sh` lines 125-154

---

## Claim 4d: "No script reads `via`, `duration_ms` or `total_tokens` now; `scripts/skill-usage-report.sh` counts the events by name"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked files outside `docs/` and `runs/` reading those fields from the usage log; does not cover `hooks/log-usage-post.sh` reading `duration_ms`/`total_tokens` from the tool_response in order to write them (a producer, not a reader of the log), nor untracked user scripts.
**Legibility-target:** for-orchestrator-synthesis

`git grep -lE 'duration_ms|total_tokens|\.via\b|"via"'` outside `docs/` lists only `hooks/log-usage-post.sh` and data files under `runs/` (paraphrased — no quote available because the claim covers absence of code). `scripts/skill-usage-report.sh:115` counts by event and name: `select(.event and .name and ...) | [.event, .name, .ts, .project] | @tsv`.

**Evidence:** `scripts/skill-usage-report.sh:114-115`, `hooks/log-usage-post.sh:43-66`

---

## Claim 4e: Status note coherence: "Gaps #1 (duration), #2 (real-use vs consult), and #5 (metric stream) below are now implemented" alongside the rewritten sentence

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the reading that the hooks now emit the fields (gap #1, #5 as "a named metric exists somewhere queryable") and the `via` tag (gap #2); does not establish that #5 was ever consumed as gap #5 describes (it was not: Claim 4b), and the :57 resolution note contradicts this paragraph (Claim 5).
**Legibility-target:** for-author

Emission is live: `hooks/log-usage-post.sh:36-38` adds `duration_ms`/`total_tokens` to completion events, `hooks/log-usage.sh:47` adds `via`. Read as "emitted", the paragraph stays coherent with its new sentence ("never read the completed events' fields"). Medium because "#5 ... implemented" can also be read as "feeds precondition gating", which the new sentence itself refutes.

**Evidence:** `hooks/log-usage-post.sh:25-39`, `hooks/log-usage.sh:36-48`, `docs/spikes/invocation-logger-hook-point.md:57`

---

## Claim 5: "`duration_ms`/`total_tokens` on the completion events now feed METRIC rows that `scripts/lib/si-morning-summary.sh` aggregated for precondition gating until the self-improvement loop was retired on 2026-12-06."

**Location:** `docs/spikes/invocation-logger-hook-point.md:57`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the same code as Claim 4b; does not establish when the line was written beyond `git blame` (9c392ac1, the removal, not this branch).
**Legibility-target:** for-author

This is the mechanism rubric row A3 refuted and line 29 now corrects: completion events (`skill_completed`/`agent_completed`) never matched the METRIC filter `(.event == "skill" or .event == "workflow")` (`git show 9c392ac1^:scripts/lib/si-morning-summary.sh:1253`). The file now says both "never read the completed events' fields" (:29) and "on the completion events now feed METRIC rows" (:57). Not in this branch's diff, but the spike doc is on the brief's Paths line, so the branch can fix it. Precise version: "(Resolved 2026-06-24 at the source: the completion events carry `duration_ms`/`total_tokens`. The removed `si-morning-summary.sh` looked for them only on `skill`/`workflow` events, so no gate ever read them.)"

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:29,57`; `git blame -L 57,57 docs/spikes/invocation-logger-hook-point.md` → 9c392ac16c

---

## Claim 6: A14: "`_resolve_basename_in_dirs` in `scripts/hermeticity-lint` (lines ~582-602) runs the relative lookup and then, unconditionally, the basename search over every `search_dirs` entry ... The lint's own docstring (line 569, 'as the fallback')"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:12`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the resolver's two lookups and the line numbers; does not cover `_shell_refs`' choice of which tokens count as references (read, not exercised beyond the probe).
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/hermeticity-lint:581-602 (excerpt; enclosing _resolve_basename_in_dirs spans :561-603 — read)
    for tok in _shell_refs(text, cfg):
        # (1) literal, relative to the referring file — only for a plain path
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            ...
        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
```

Step (2) sits outside step (1)'s `if`. Line 569 reads "2. BASENAME IN `search_dirs`, as the fallback for a path built from a variable". Probe (command `timeout 60 python3 -I probe.py <WT>/scripts/hermeticity-lint <WT>/scripts/hermeticity/adapters/bash.json`, cwd `.../fc-final3-r1/probe`, 2026-12-07T04:55:18Z UTC, exit 0): `'load helpers' -> ['scripts/helpers.bash', 'test/sub/helpers.bash']` (both lookups run for a literal reference); the variable-built `source "$BATS_TEST_DIRNAME/../../scripts/foo.sh"` resolves to `scripts/foo.sh` with `search_dirs=["scripts"]` and to `[]` with `search_dirs=[]`.

**Evidence:** `scripts/hermeticity-lint:561-603`; `/tmp/claude-1000/s/476936678491/scratchpad/fc-final3-r1/probe.out`

---

## Claim 7: A15: "`docs/failure-patterns.md:310` FP-168 is 'bare-bang-grep-cannot-fail-a-bats-test'; FP-023 (`:165`) is `run !` without a version floor ... The removal's research doc (:135, :139) carries the same label"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries and the two removal-doc lines; does not cover other FP-023 mentions in the tree.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:165` `**FP-023** ... symptom:bw02-run-bang-assertion-ambiguous-without-version-floor`; `:310` `**FP-168** ... symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion`. Removal research doc `:135` "Failure-pattern grep: FP-008, FP-023, FP-024"; `:139` "- FP-023 (a bare `! grep` in bats is ambiguous)".

**Evidence:** `docs/failure-patterns.md:165,310`; `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135,139`

---

## Claim 8: A16: "`test/skills/generate-reports.bash` has one `claude` invocation (line 286)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:14`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers command-position `claude` in the file; does not cover what `CLAUDE_FLAGS` adds at runtime.
**Legibility-target:** for-orchestrator-synthesis

`grep -n claude` hits are comments, `claude_args` array building and messages, plus one invocation: `:286` `    | claude "${claude_args[@]}" \`.

**Evidence:** `test/skills/generate-reports.bash:227-291`

---

## Claim 9: A17: removed library "read `via` but looked for `duration_ms`/`total_tokens` only on `skill`/`workflow` events ... (pass 2, from `git show 9c392ac1^:scripts/lib/si-morning-summary.sh`, the jq block near line 1245)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the description and line pointer; the mechanism is verdicted in Claims 4a-4b.
**Legibility-target:** for-orchestrator-synthesis

The jq block spans `9c392ac1^:scripts/lib/si-morning-summary.sh:1244-1259` (`done < <(jq -r '` at :1244). Same mechanism as Claims 4a/4b.

**Evidence:** `git show 9c392ac1^:scripts/lib/si-morning-summary.sh` lines 1244-1259

---

## Claim 10: "`bash.json` ... said that script 'held' the live `claude -p` (the call was in `scripts/lib/si-morning-summary.sh`, which it sourced)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the call the 4d39475 suites reached; does not deny that `self-improvement.sh` held other `claude -p` calls in its main body, unreached when sourced.
**Legibility-target:** for-orchestrator-synthesis

At 4d39475 the reached call is `scripts/lib/si-morning-summary.sh:861` `raw=$(claude -p "$prompt" 2>/dev/null | tr -d '\r') || raw=""`, inside `_compute_contrastive_pair` (:784-875), reached through `finalize_round_log → generate_morning_summary → _compute_contrastive_pair` (commit body of 4d39475). `self-improvement.sh` held other `claude -p` calls (`:457`, `:574`, ...) in its main body, guarded by `:188` `if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then`, so a suite that sources it does not run them.

**Evidence:** `git grep -n 'claude -p' 4d39475 -- scripts/self-improvement.sh scripts/lib/si-morning-summary.sh`; `git show 4d39475:scripts/self-improvement.sh` lines 125-188

---

## Claim 11: Design note: "matching the newer paragraph at ~line 69 ('searched as well, by basename, for every reference')"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pointer; does not judge the wording choice.
**Legibility-target:** for-orchestrator-synthesis

`scripts/hermeticity/adapters/README.md:70-71`: "The adapter's `search_dirs` list is searched as / well, by basename, for every reference (literal ones included)".

**Evidence:** `scripts/hermeticity/adapters/README.md:68-73`

---

## Claim 12: Verification: "`bats test/hermeticity-lint.bats`: 52/52 ok", "`scripts/hermeticity-lint --root .`: exit 0", "`bash.json` parses as JSON", "No behaviour change"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:31-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three commands at 54e02917 and the diff's file types; does not cover the full test suite.
**Legibility-target:** for-orchestrator-synthesis

Commands, cwd `/workspace/.worktrees/wt-2026-12-06-removal-stale-comments`, started 2026-12-07T04:54:22Z UTC: `timeout 600 bats test/hermeticity-lint.bats` → `ok 52 ...`, exit 0; `timeout 300 scripts/hermeticity-lint --root .` → exit 0; `timeout 60 python3 -I -c 'import json,sys; json.load(open(sys.argv[1]))' scripts/hermeticity/adapters/bash.json` → `ok`, exit 0. The branch diff for the non-record files changes a JSON `_comment` value, Markdown lines and one bats `#` comment line (`git diff 0853c71f...HEAD -- scripts test docs/spikes`).

**Evidence:** `/tmp/claude-1000/s/476936678491/scratchpad/fc-final3-r1/bats.out`, `.../lint.out`, `.../json.out`

---

## Claim 13: "Failure-pattern grep: none relevant (... FP-190 is a false comment over a fail-open bug, not doc drift)"; "Brief: `docs/working/briefs/2026-12-06-removal-stale-comments.md`"; "dispatched at 0853c71f"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:3-7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP-190 description, the brief path and the base commit; does not judge "none relevant".
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:332` `**FP-190** ... a-comment-claiming-the-read-stops-was-false ... cause:fail-open`. The brief file exists; `git merge-base HEAD main` → `0853c71f963ac9c0...`.

**Evidence:** `docs/failure-patterns.md:332`, `docs/working/briefs/2026-12-06-removal-stale-comments.md:26`

---

## Claim 14: Out-of-path item 1, text: replace "2. BASENAME IN `search_dirs`, as the fallback for a path built from a variable" at `scripts/hermeticity-lint:569` with "... searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:38`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted old text and the replacement's accuracy (Claim 6 probe); does not cover the docstring's continuation lines :570-571; the item's stated reason is Claim 17b.
**Legibility-target:** for-orchestrator-synthesis

`scripts/hermeticity-lint:569` is verbatim the quoted old text. The replacement matches the code and the probe in Claim 6.

**Evidence:** `scripts/hermeticity-lint:569`; `/tmp/claude-1000/s/476936678491/scratchpad/fc-final3-r1/probe.out`

---

## Claim 15: Out-of-path item 2: removal research doc `:135` and `:139`: "FP-023" should read "FP-168"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence as Claim 7; does not judge whether :135's grep list should keep FP-023 as well.
**Legibility-target:** for-orchestrator-synthesis

See Claim 7 for the quoted lines.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135,139`; `docs/failure-patterns.md:165,310`

---

## Claim 16: Out-of-path item 3: removal doc `:20-21` and `:117-124` list pass 1's three additions, not the two clauses pass 2 added (36f4deee): "live ones:" and "(lite-review.py does not pass it yet)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:40`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line ranges, the commit and the clause text; does not judge whether the doc must change.
**Legibility-target:** for-author

Line ranges and commit are right: `:20-21` "plus three clauses review pass 1 / added", `:117-124` the "**`CLAUDE.md` line 10.**" paragraph; `git show 36f4deee -- CLAUDE.md` adds "(live ones: ..." and "(`scripts/lite-review.py` does not pass it yet)". The second clause is quoted without `scripts/` and backticks: CLAUDE.md:10 reads "`--strict-mcp-config` does (`scripts/lite-review.py` does not pass it yet)". A reader grepping the quoted text finds nothing.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21,117-124`; `CLAUDE.md:10`; `git show 36f4deee -- CLAUDE.md`

---

## Claim 17a: Out-of-path item 4: "~10,600-line deletion" is the 2026-12-03 estimate; deleted files held 10,764 lines; 9c392ac1 deleted 11,010 lines in all

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:41`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three figures; does not cover the rest of row 93.
**Legibility-target:** for-orchestrator-synthesis

`git show --numstat --format= --diff-filter=D 9c392ac1 | awk '{s+=$2}...'` → `10764`; without `--diff-filter` → `11010`; `git show --stat 9c392ac1` ends "60 files changed, 101 insertions(+), 11010 deletions(-)". `docs/decisions/log.md:116` holds "~10,600-line deletion"; `docs/working/research-2026-12-03-retire-self-improvement-research.md:204` "about 10,600 counted lines". (Run in the worktree, 2026-12-06, exit 0; output reproduced here in full, so no separate log file.)

**Evidence:** `docs/decisions/log.md:116`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:204`

---

## Claim 17b: Out-of-path item 1's reason: "Gate's own code, so not editable on a self-merge brief."

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:38`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the self-merge floor's own definition of gate code; does not establish another floor rule that would hold the file (none found in `floor`'s branches read), and the conclusion (not editable on this brief) holds because the file is outside the brief's Paths line.
**Legibility-target:** for-author

The floor's gate rule is `scripts/lib/dev-cycle-read.sh:1063` `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'`, used at `:1095` `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate`. `scripts/hermeticity-lint` does not match it, nor `truthrule`'s cases (`:1009-1018`: case, instr, dot, cycle, settings, user, record). The file is off-limits because the brief's `Paths:` line (`docs/working/briefs/2026-12-06-removal-stale-comments.md:26`) does not list it. Medium: "gate" could be meant loosely (the lint is itself a check), but the sentence ties it to the self-merge rule, whose "gate's own code" is `GATE_CODE`. Precise version: "Outside this brief's Paths:, so not editable here."

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1018,1063,1090-1100`; `docs/working/briefs/2026-12-06-removal-stale-comments.md:26`

---

## Claim 18: README closure bullet: "resolves relative to the referring file first ..., and also searches the token's basename in `search_dirs`, for every reference and on top of the first lookup — that search exists because a source path is usually built from a variable ... and cannot be resolved literally"; and :70-73 "it is the only lookup that can resolve a path built from a variable"

**Location:** `scripts/hermeticity/adapters/README.md:50-55,70-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_resolve_basename_in_dirs` (both lookups, every token from `_shell_refs`); does not cover the `module_path` resolver or tokens `_shell_refs` does not return (mentions).
**Legibility-target:** for-orchestrator-synthesis

Same code and probe as Claim 6: step (1) runs only when `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)` (no `$`), so a variable-built token can resolve only through step (2); step (2) runs for every token (`scripts/hermeticity-lint:595-602`). Probe: literal `load helpers` returned both the relative and the search-dir match; the variable-built path resolved only when `search_dirs` held its dir. Real tree: the anchor test `ok 50`/`ok 51` region in `bats.out` passes, where `generate-reports.bats`'s `GEN=".../test/skills/generate-reports.bash"` resolves through `test/skills` in `search_dirs` (`bash.json:30`).

**Evidence:** `scripts/hermeticity-lint:527-603`; `scripts/hermeticity/adapters/bash.json:30`; `/tmp/claude-1000/s/476936678491/scratchpad/fc-final3-r1/probe.out`, `.../bats.out`

---

## Claim 19: "the generator inside it holds a live `claude -p`"

**Location:** `scripts/hermeticity/adapters/README.md:69`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the changed atom ("a live", was "two live"); does not re-check the unchanged parenthetical "20 suites `load` from it" (past tense; 64 `test/skills/*.bats` have a `load` line today).
**Legibility-target:** for-orchestrator-synthesis

See Claim 8: one invocation at `test/skills/generate-reports.bash:286`.

**Evidence:** `test/skills/generate-reports.bash:286`

---

## Claim 20: bash.json closure `_comment`: "4d39475 was INDIRECT: its two suites sourced self-improvement.sh (deleted since, with the self-improvement loop), which reached the live `claude -p` through a library it sourced. ... search_dirs is searched as well, by basename, for every reference: it is the only lookup that resolves a variable-built path."

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 4d39475's suites, their `source` lines, the reached call site, the deletion and the resolver; does not cover the comment's unchanged clauses (regex history, "four honest suites").
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 4d39475` touches exactly `test/round-log-functions.bats` and `test/scripts/self-improvement-smoke.bats`. At 4d39475: `test/round-log-functions.bats:12` `source "$BATS_TEST_DIRNAME/../scripts/self-improvement.sh"`; `test/scripts/self-improvement-smoke.bats:22` `source "$REPO_ROOT/scripts/self-improvement.sh"`. `scripts/self-improvement.sh:154` `source "$SCRIPT_DIR/lib/si-morning-summary.sh"`, whose `:861` holds the reached `claude -p` (Claim 10). The script is gone at HEAD (`ls` → "No such file"), deleted by 9c392ac1. Resolver part: Claim 18.

**Evidence:** `git show 4d39475`; `git show 4d39475:scripts/self-improvement.sh` lines 125-188; `scripts/hermeticity-lint:561-603`

---

## Claim 21: "Not a bare `! grep` (FP-168): fail explicitly if the suite's own line spawns."

**Location:** `test/hermeticity-lint.bats:897`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP label and that the following lines fail explicitly; does not test the assertion's failure path.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:310` FP-168 "bare-bang-grep-cannot-fail-a-bats-test". `test/hermeticity-lint.bats:898-901`: `if echo "$output" | grep -qE '^test/generate-reports\.bats[[:space:]]+spawns:'; then ... return 1; fi`.

**Evidence:** `test/hermeticity-lint.bats:891-902`, `docs/failure-patterns.md:310`

---

## Claim 22: Commit d2f4decc: "search_dirs is additive, not a fallback; FP-168, not FP-023, for a bare ! grep; one live claude -p in the generator; the spike doc consumer is retired. Comment and doc changes only." Notes: out-of-path rows listed in the research doc

**Location:** commit `d2f4decc`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the subject claims against Claims 6-8, 4c, 12; does not cover the commit's first draft of the spike sentence, since corrected.
**Legibility-target:** for-orchestrator-synthesis

Each claim matches Claims 6, 7, 8, 4c and 12 (paraphrased — no quote available because this is a cross-reference to claims verdicted above).

**Evidence:** `git log -1 --format=%B d2f4decc`

---

## Claim 23: Commit 7542bc8f: "only their duration_ms, total_tokens and via fields lost their reader; the 10,764 figure counts deleted files only (the removal commit deleted 11,010 lines)"

**Location:** commit `7542bc8f`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reader statement and figures; history, not rewritable here (rubric A8 already acknowledges it).
**Legibility-target:** for-orchestrator-synthesis

Figures Verified (Claim 17a). Of the three fields only `via` lost a reader; the completed events' `duration_ms`/`total_tokens` never had one (Claim 4b).

**Evidence:** `git log -1 --format=%B 7542bc8f`; rubric A8

---

## Claim 24: Commit dce0aea3: "core critics skipped as copy-only diff (rubric lists signals)"

**Location:** commit `dce0aea3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's Skipped Core Critics table; does not judge the skip.
**Legibility-target:** for-orchestrator-synthesis

The rubric's "⏭️ Skipped Core Critics" table lists security, performance and API-consistency reviewers, each with a "Signal" column.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md` (Skipped Core Critics section)

---

## Claim 25: Commit 54e02917: "si-morning-summary.sh never read the completed events' duration_ms/total_tokens (its METRIC filter matched only skill/workflow events) and read via as an invocation filter; the spike doc now says so"

**Location:** commit `54e02917`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mechanism and the :29 edit; does not cover :20 and :57 of the same doc, which still say otherwise (Claims 3, 5).
**Legibility-target:** for-orchestrator-synthesis

Matches Claims 4a-4b and the :29 diff.

**Evidence:** `git show 54e02917 -- docs/spikes/invocation-logger-hook-point.md`

---

## Claim 26: Commit 54e02917: "bash.json names both suites 4d39475 fixed and says the deleted script reached claude -p through a library"

**Location:** commit `54e02917`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bash.json wording; does not affect the file's accuracy (Claim 20).
**Legibility-target:** for-author

The `_comment` says "its two suites sourced self-improvement.sh" (`bash.json:24`); it counts them but names neither (`test/round-log-functions.bats`, `test/scripts/self-improvement-smoke.bats`). The library part is right. Precise version: "says 4d39475 fixed two suites". History, not rewritable here.

**Evidence:** `scripts/hermeticity/adapters/bash.json:24`; `git show --stat 4d39475`

---

## Claim 27: Commit 54e02917: "review files renamed to end in the brief stem so the gate reads them as this brief's own"; Notes: "p1 report header miscount and commit 7542bc8f wording acknowledged in the rubric"

**Location:** commit `54e02917`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `ownfile`'s name test and the renames; does not run the gate.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/dev-cycle-read.sh:1053 (excerpt; enclosing ownfile spans :1049-1054 — read)
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
```

With stem `2026-12-06-removal-stale-comments`, the old names `...-removal-stale-comments-p1.md` and `code-review-rubric-2026-12-06-docs-removal-stale-comments.md` fail the `*"-$2.md"` test; every file now under `docs/reviews/` from this branch ends `-2026-12-06-removal-stale-comments.md`, and each is status A against the base. Floor use: `:1097` `elif [[ "$lp" == docs/reviews/* ]] && ! ownfile ...; then FLOOR_WHY=review`. Rubric rows A7 and A8 carry the two acknowledgements.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054,1097`; `git log --name-status 0853c71f..HEAD -- docs/reviews`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5** (`docs/spikes/invocation-logger-hook-point.md:57`): gap #5's resolution note says the completion events' fields "feed METRIC rows that `si-morning-summary.sh` aggregated", which contradicts the branch's corrected :29 (the filter matched only `skill`/`workflow` events). Line written by 9c392ac1, not this branch, but the file is on the brief's Paths. Reword as in the claim.
- **Claim 17b** (`docs/working/research-2026-12-06-removal-stale-comments.md:38`): "Gate's own code" is not the reason; `scripts/hermeticity-lint` is not in `GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1063`). It is off-limits because it is outside the brief's Paths line.

### Mostly Accurate
- **Claim 3** (`docs/spikes/invocation-logger-hook-point.md:19-20`): "the METRIC rows below no longer have a reader" implies the :57 rows once carried completion-event data; tighten or drop.
- **Claim 16** (research doc :40): quoted clause is "(`scripts/lite-review.py` does not pass it yet)" in CLAUDE.md:10, not "(lite-review.py does not pass it yet)".
- **Claim 23** (commit 7542bc8f): only `via` lost a reader; already rubric A8.
- **Claim 26** (commit 54e02917): bash.json counts the two suites but does not name them; history.

---

## Goal-Alignment Note

**Success criterion (verbatim):** A code-fact-check report saved at /workspace/.worktrees/wt-2026-12-06-removal-stale-comments/docs/reviews/code-fact-check-report-final3-r1-2026-12-06-removal-stale-comments.md, structured per the code-fact-check skill, with `Commit: 54e02917` at the top, and a short summary of non-Verified claims in your final message.

**Answered:** All seven focus items: (1) search_dirs additive and sole variable-path lookup, Verified by execution (Claims 6, 18, 20); (2) one live `claude -p`, Verified (8, 19); (3) 4d39475 two suites, library-reached call, Verified (10, 20); (4) FP-168, Verified (21); (5) spike :29 sentence Verified in all parts (4a-4e), but the same status note area is incoherent with :57 (Incorrect, Claim 5) and :20 (Mostly accurate, Claim 3); (6) research doc refs, counts and commit ids Verified, with item 3's clause quote Mostly accurate and item 1's reason Incorrect (16, 17b); (7) commit messages, two Mostly accurate (23, 26). Rubric and merged report consistent (1, 2).

**Out of scope:** Each replicate's individual claims; behaviour of the full test suite; whether docs-only branches need critics.

**Escalate:** None to a critic. Claim 5 is the one an author should act on before merge, since it sits on the brief's Paths and contradicts the branch's own fix two paragraphs up.
