Commit: 54e02917

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-06-removal-stale-comments`)
**Scope:** branch `docs/removal-stale-comments`, `git diff 0853c71f963ac9c0c161fa18293413fdbc0d7f28...HEAD` (HEAD = 54e02917) in the five non-record files, the four commit messages, plus the rubric's consistency with git and the merged final report against its three replicates
**Checked:** 2026-12-06
**Commit:** 54e02917
**Replication:** final confirming pass 3, replicate r3 of k=3
**Total claims checked:** 26
**Summary:** 23 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 10 entries) read first; no claim below matches a logged pattern. The one Incorrect (Claim 11) is a wrong consumer mechanism over symbols that exist, not a fabricated symbol, so it does not qualify for the log (and this pass may not edit other files).

Execution provenance: outputs were captured to the session scratchpad, since this pass may write no file in the repo other than this report. The relevant output is also quoted in each executed claim.
- `/tmp/claude-1000/s/476936678491/scratchpad/fc3/probe-out.txt`: resolver probe (`probe.py` beside it), cwd = worktree, exit 0, 2026-12-07T04:52:03Z
- `/tmp/claude-1000/s/476936678491/scratchpad/fc3/closure-out.txt`: `scripts/hermeticity-lint --root . --closure test/generate-reports.bats`, exit 0, 2026-12-07T04:52:11Z
- `/tmp/claude-1000/s/476936678491/scratchpad/fc3/bats.txt`: `timeout 500 bats test/hermeticity-lint.bats`, exit 0, 2026-12-07T04:53:53Z
- `/tmp/claude-1000/s/476936678491/scratchpad/fc3/lint.txt`: `timeout 300 scripts/hermeticity-lint --root .`, exit 0, 2026-12-07T04:54Z
- `/tmp/claude-1000/s/476936678491/scratchpad/fc3/counts.txt`: `git show --numstat` sums for 9c392ac1, 2026-12-07T04:55Z

---

## Claim 1: README closure bullet and bash.json closure `_comment`: the basename search over `search_dirs` runs "for every reference and on top of the first lookup", and "is the only lookup that resolves a variable-built path"

**Location:** `scripts/hermeticity/adapters/README.md:50-55`, `scripts/hermeticity/adapters/bash.json:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_resolve_basename_in_dirs` (whole function, `scripts/hermeticity-lint:561-602`) and the tokens `_shell_refs` (`:527-558`, read whole) feeds it; does not establish that every variable-built path resolves (a token whose basename is itself a variable, e.g. `"$X"`, resolves nowhere) or anything about the `module_path` resolver.

Step (1) runs only for a plain literal token; step (2) sits outside that `if` and runs for every token:

```python
# scripts/hermeticity-lint:583-602
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            base_dir = root if tok.startswith("/") else f.parent
            ...
        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
```

A token containing `$` fails the `fullmatch`, so only step (2) can resolve it. The executed probe confirms both halves: `'load helpers'` yields `['test/skills/helpers.bash', 'test/skills/helpers.bash']` (both lookups fire, additive), and `'source "$DIR/generate-reports.bash"'` yields `['test/skills/generate-reports.bash']` via the basename search alone (`probe-out.txt`). The only exception to "every reference" is an empty basename (`if not base: continue`), a token ending in `/`, which no real reference is.

**Evidence:** `scripts/hermeticity-lint:527-602`, `/tmp/claude-1000/s/476936678491/scratchpad/fc3/probe-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "the generator inside it holds a live `claude -p`"

**Location:** `scripts/hermeticity/adapters/README.md:69`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number of `claude` invocations in `test/skills/generate-reports.bash`; does not establish whether that call is stubbed in any given suite.

`grep -n claude test/skills/generate-reports.bash` returns one command-position invocation, `test/skills/generate-reports.bash:286` `| claude "${claude_args[@]}" \`; every other hit is a comment or the `claude_args` array. The closure run reports exactly one spawn site: `test/skills/generate-reports.bash  spawns: claude` (`closure-out.txt`).

**Evidence:** `test/skills/generate-reports.bash:227-291`, `/tmp/claude-1000/s/476936678491/scratchpad/fc3/closure-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "4d39475 was INDIRECT: its two suites sourced self-improvement.sh (deleted since, with the self-improvement loop), which reached the live `claude -p` through a library it sourced"

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two suites 4d39475 changed, their `source` of the script, and the call path to the `claude -p` they hit; does not claim self-improvement.sh had no `claude -p` of its own (it had many, e.g. `4d39475:scripts/self-improvement.sh:457`, but they sat behind the `if [[ "${BASH_SOURCE[0]}" == "${0}" ]]` guard at `:188` and were not the call reached).

`git show --stat 4d39475` lists `test/round-log-functions.bats` and `test/scripts/self-improvement-smoke.bats`. At 4d39475 they hold `source "$BATS_TEST_DIRNAME/../scripts/self-improvement.sh"` (`:12`) and `source "$REPO_ROOT/scripts/self-improvement.sh"` (`:22`). The script sources the library: `4d39475:scripts/self-improvement.sh:154` `source "$SCRIPT_DIR/lib/si-morning-summary.sh"`, where `_compute_contrastive_pair` (`:784`) runs `raw=$(claude -p "$prompt" 2>/dev/null | tr -d '\r') || raw=""` (`:861`); the commit message names the chain `finalize_round_log -> generate_morning_summary -> _compute_contrastive_pair`. `scripts/self-improvement.sh` is absent from the tree and was deleted by 9c392ac1 ("chore: retire and remove the self-improvement loop"), merged at dc54a442.

**Evidence:** `git show 4d39475`, `4d39475:scripts/lib/si-morning-summary.sh:784-866`, `4d39475:scripts/self-improvement.sh:146-154`, `git show --stat 9c392ac1`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "Not a bare `! grep` (FP-168)"

**Location:** `test/hermeticity-lint.bats:897`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP-number label; does not re-verify the test logic.

`docs/failure-patterns.md:310` reads `**FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion`; `:165` reads `**FP-023** ... symptom:bw02-run-bang-assertion-ambiguous-without-version-floor`. The code under the comment is an explicit `if ... grep -qE ...; then ... return 1; fi` (`test/hermeticity-lint.bats:898-901`), matching the "not a bare `! grep`" description.

**Evidence:** `docs/failure-patterns.md:165`, `docs/failure-patterns.md:310`, `test/hermeticity-lint.bats:891-902`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "`scripts/lib/si-morning-summary.sh` read the `via` field to count invocations"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_preaggregate_usage_log` and `_count_invocations` in `9c392ac1^:scripts/lib/si-morning-summary.sh` (both read whole); does not establish how often the loop ran them.

```bash
# 9c392ac1^:scripts/lib/si-morning-summary.sh:1246-1248
        (if (.event == "skill" and .via == "skill_tool")
            or (.event == "workflow" and .via == "file_read") then
            "INVOKE\t\(.event)\t\(.name)"
```

The non-aggregated fallback in `_count_invocations` filters the same way: `local via_filter=".via == \"skill_tool\""` / `[ "$kind" = "workflow" ] && via_filter=".via == \"file_read\""` (`:1295-1296`).

**Evidence:** `9c392ac1^:scripts/lib/si-morning-summary.sh:1225-1304`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "and looked for `duration_ms`/`total_tokens` ... only on `skill` and `workflow` events, so it never read the completed events' fields"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both paths of `_check_metric_logged` (fast and fallback) and the targets they receive; does not establish whether any `skill`/`workflow` event ever carried those fields (from `hooks/log-usage.sh` none does, so the METRIC rows were in practice never emitted).

Fast path: METRIC rows only for skill/workflow events:

```jq
# 9c392ac1^:scripts/lib/si-morning-summary.sh:1253-1258
        (select((.event == "skill" or .event == "workflow")
                and (.duration_ms? // null) != null)
            | "METRIC\t\(.event)\t\(.name)\tduration_ms"),
        (select((.event == "skill" or .event == "workflow")
                and (.total_tokens? // null) != null)
```

Fallback path: `select(.event == $e and .name == $n and has($f) ...)` (`:1334-1335`), where `$e` is the target's kind; targets come from `_resolve_hypothesis_target`, which emits only `skill:*|workflow:*) printf '%s\n' "$classified"` (`:1126`). The completed events are written as `log_completion "skill_completed" ...` / `"agent_completed"` (`hooks/log-usage-post.sh:52`, `:66`), so neither path matches them. `hooks/log-usage.sh:45-47` writes only `ts,event,name,project,branch` plus optional `args`/`via`, with no duration or token field.

**Evidence:** `9c392ac1^:scripts/lib/si-morning-summary.sh:1108-1130`, `:1225-1259`, `:1309-1341`, `hooks/log-usage-post.sh:24-68`, `hooks/log-usage.sh:28-85`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "the self-improvement loop that ran it was retired at dc54a442 (2026-12-06)"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit id, date and that it removed the library; does not cover the Q-423 decision content.

`git log -1 --format='%h %ad %s' --date=short dc54a442` gives `dc54a442 2026-12-06 Merge branch 'chore/retire-self-improvement'`; 9c392ac1 (an ancestor, `merge-base --is-ancestor` true) deletes `scripts/lib/si-morning-summary.sh | 1678 ----` and `scripts/self-improvement.sh | 2052 ----`.

**Evidence:** `git log -1 dc54a442`, `git show --stat 9c392ac1`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "No script reads `via`, `duration_ms` or `total_tokens` now; `scripts/skill-usage-report.sh` counts the events by name"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers readers of these fields in logged usage events (the natural reading in context); does not cover `hooks/log-usage-post.sh`, which reads same-named fields from the tool *response* to write them (`pick("duration_ms"), pick("total_tokens")`, `:51`, `:61-62`), or `test/hooks/log-usage.bats:297`, which asserts on `.via` as a test of the writer.

Paraphrased — no quote available because the claim covers absence of code: `git grep -n 'duration_ms\|total_tokens'` over `*.sh`, `*.py`, `*.bash`, `scripts/`, `hooks/` hits only `hooks/log-usage-post.sh` (the writer); `git grep '\.via\b\|"via"\|via =='` outside docs hits only the two writer hooks and `test/hooks/log-usage.bats`. The report reads every event and groups by event and name: `select(.event and .name and ...) | [.event, .name, .ts, .project] | @tsv` (`scripts/skill-usage-report.sh:115`).

**Evidence:** `scripts/skill-usage-report.sh:114-116`, `hooks/log-usage-post.sh:42-66`, `test/hooks/log-usage.bats:293-302`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "`hooks/log-usage-post.sh` emits paired `skill_completed`/`agent_completed` events with `duration_ms`/`total_tokens`, and `hooks/log-usage.sh` tags each pre-event with a `via` field" (unchanged context of the rewritten sentence)

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the emitted event names and fields; "paired" is the emitter's own description, and no consumer does the pairing now (Claim 8); fields are omitted when the tool response carries no number (`hooks/log-usage-post.sh:37-38`).

`log_completion "skill_completed" "$NAME" "$DURATION_MS" "$TOTAL_TOKENS"` (`hooks/log-usage-post.sh:52`) and `log_event "skill" "$SKILL_NAME" "$SKILL_ARGS" "skill_tool"` (`hooks/log-usage.sh:56`).

**Evidence:** `hooks/log-usage-post.sh:24-68`, `hooks/log-usage.sh:28-85`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: Coherence: "Gaps #1 (duration), #2 (real-use vs consult), and #5 (metric stream) below are now implemented", read with the rewritten sentence

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the note still reads consistently after the amendment; does not judge whether the 2026-06-24 status note should be rewritten rather than amended.

Gap #5 is "a *named metric* exists somewhere queryable" for `requires: metric_logged:` (`docs/spikes/invocation-logger-hook-point.md:57`). The fields are emitted (Claim 9), but per the amended sentence, which is correct (Claim 6), the only `metric_logged` consumer never matched the events that carry them. So #5 was implemented on the emit side only. The note now says both "implemented" and "never read" without connecting them. A precise version: "#5 is emitted (the completed events carry the fields) but was never wired: si-morning-summary.sh looked for them only on skill/workflow events."

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:29`, `docs/spikes/invocation-logger-hook-point.md:57`
**Legibility-target:** for-author

---

## Claim 11: "*(Resolved 2026-06-24: `duration_ms`/`total_tokens` on the completion events now feed METRIC rows that `scripts/lib/si-morning-summary.sh` aggregated for precondition gating until the self-improvement loop was retired on 2026-12-06.)*"

**Location:** `docs/spikes/invocation-logger-hook-point.md:57`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers line 57's consumer mechanism; this line is outside the branch diff (last changed by 9c392ac1, per `git blame -L 57,57`) but in the same file and within the brief's `Paths:` (`docs/working/briefs/2026-12-06-removal-stale-comments.md:26`), and it now contradicts the branch's corrected line 29.

It is the same wrong mechanism rubric row A3 fixed on line 29: completion-event fields never fed METRIC rows. The METRIC `select` matches only `.event == "skill" or .event == "workflow"` (`9c392ac1^:scripts/lib/si-morning-summary.sh:1253-1258`, quoted in Claim 6), and the completion events are `skill_completed`/`agent_completed` (`hooks/log-usage-post.sh:52`, `:66`). A reader of the spike doc now finds line 29 saying "it never read the completed events' fields" and line 57 saying they "feed METRIC rows that ... aggregated". Line 20 ("the METRIC rows below no longer have a reader") points at this line and inherits its premise. Fix: line 57 should say the completion events carry the fields but the removed library looked for them only on `skill`/`workflow` events, so the gap was never closed end to end.

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:19-20`, `docs/spikes/invocation-logger-hook-point.md:57`, `9c392ac1^:scripts/lib/si-morning-summary.sh:1253-1258`, `hooks/log-usage-post.sh:52-66`
**Legibility-target:** for-author

---

## Claim 12: Research doc A14: "`_resolve_basename_in_dirs` ... (lines ~582-602) runs the relative lookup and then, unconditionally, the basename search ... The lint's own docstring (line 569, 'as the fallback')"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:13`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line references and the additive behaviour (Claim 1); "unconditionally" holds except for an empty basename (`:595-596`).

The function is `:561-602` and its loop body `:580-602`; `scripts/hermeticity-lint:569` reads `2. BASENAME IN \`search_dirs\`, as the fallback for a path built from a variable`.

**Evidence:** `scripts/hermeticity-lint:561-602`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: Research doc A15: "`docs/failure-patterns.md:310` FP-168 ... FP-023 (`:165`) ... The removal's research doc (:135, :139) carries the same label"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four line references.

`docs/working/research-2026-12-06-retire-self-improvement-removal.md:135` `Failure-pattern grep: FP-008, FP-023, FP-024` and `:139` `- FP-023 (a bare \`! grep\` in bats is ambiguous)`; failure-patterns lines quoted in Claim 4.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135-140`, `docs/failure-patterns.md:165`, `:310`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: Research doc A16: "`test/skills/generate-reports.bash` has one `claude` invocation (line 286)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence as Claim 2.

`test/skills/generate-reports.bash:286` `| claude "${claude_args[@]}" \`.

**Evidence:** `test/skills/generate-reports.bash:286`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: Research doc A17: review passes corrected two drafts; "the removed library read `via` but looked for `duration_ms`/`total_tokens` only on `skill`/`workflow` events ... the jq block near line 1245"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:16`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line pointer and the mechanism (Claims 5-6); does not cover line 57 of the spike doc, which the A17 fix left unchanged (Claim 11).

The jq program spans `9c392ac1^:scripts/lib/si-morning-summary.sh:1243-1259`. The two drafts match the history: 7542bc8f replaced "the events now have no reader" (pass 1), and 54e02917 replaced "consumed both as METRIC rows" (pass 2).

**Evidence:** `9c392ac1^:scripts/lib/si-morning-summary.sh:1243-1259`, `git show 7542bc8f`, `git show 54e02917 -- docs/spikes`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: Research doc: bash.json "named the deleted `self-improvement.sh` without saying it is gone, in the singular (4d39475 fixed two suites), and said that script 'held' the live `claude -p` (the call was in `scripts/lib/si-morning-summary.sh`, which it sourced)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old `_comment` text (`git diff` `-` line: "the suite sourced self-improvement.sh, which held the live `claude -p`") and the 4d39475 facts (Claim 3); "the call" means the call the suites reached, not every `claude -p` in the script.

**Evidence:** `git diff 0853c71f...HEAD -- scripts/hermeticity/adapters/bash.json`, `4d39475:scripts/lib/si-morning-summary.sh:861`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: Research doc design note: README wording matches "the newer paragraph at ~line 69 ('searched as well, by basename, for every reference')"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pointer.

The paragraph runs `scripts/hermeticity/adapters/README.md:69-73`; the quoted phrase spans `:70-71` ("is searched as / well, by basename, for every reference").

**Evidence:** `scripts/hermeticity/adapters/README.md:68-73`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: Research doc Verification: "`bats test/hermeticity-lint.bats`: 52/52 ok", "`scripts/hermeticity-lint --root .`: exit 0", "`bash.json` parses as JSON", "No behaviour change"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:30-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three commands at 54e02917 in this worktree, and the diff's file types; does not cover the full test suite.

Commands, cwd `/workspace/.worktrees/wt-2026-12-06-removal-stale-comments`, 2026-12-07T04:53:53Z to 04:54:36Z: `timeout 500 bats test/hermeticity-lint.bats` exited 0 with 52 `ok` and 0 `not ok` (`bats.txt`); `timeout 300 scripts/hermeticity-lint --root .` exited 0: `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.` (`lint.txt`); `python3 -I -c 'import json,sys;json.load(open(sys.argv[1]))' scripts/hermeticity/adapters/bash.json` printed `json ok`. `git diff --stat` shows only Markdown files, the bats comment line and the `_comment` line changed.

**Evidence:** `/tmp/claude-1000/s/476936678491/scratchpad/fc3/bats.txt`, `/tmp/claude-1000/s/476936678491/scratchpad/fc3/lint.txt`, `git diff 0853c71f...HEAD --stat`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: Out-of-path item 1: proposed docstring replacement for `scripts/hermeticity-lint:569`

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the accuracy of the proposed text against the code (Claim 1); does not cover the docstring's lines 570-571, which would carry on after the replacement (`(\`source "$BATS_TEST_DIRNAME/../scripts/foo.sh"\`), which cannot be resolved literally.`), and still read correctly after it.

The current text at `scripts/hermeticity-lint:569` matches the quoted "before" text, and the "after" text ("searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable") matches the code.

**Evidence:** `scripts/hermeticity-lint:561-602`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: Out-of-path item 2: removal research doc `:135` and `:139` "FP-023" should read "FP-168"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence as Claim 13.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135`, `:139`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: Out-of-path item 3: removal research doc `:20-21` and `:117-124` list pass 1's three CLAUDE.md additions but not the two clauses commit 36f4deee added, "live ones:" and "(lite-review.py does not pass it yet)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit, the two clauses and the line ranges.

`git show 36f4deee -- CLAUDE.md` changes `(\`scripts/lite-review.py\`, ...)` to `(live ones: \`scripts/lite-review.py\`, ...)` and adds `(\`scripts/lite-review.py\` does not pass it yet)`; `git log -S'does not pass it yet' -- CLAUDE.md` returns only 36f4deee. The removal research doc reads `plus three clauses review pass 1 / added` (`:20-21`) and `with three additions from / review pass 1` (`:117-118`), with neither 36f4deee clause.

**Evidence:** `git show 36f4deee -- CLAUDE.md`, `docs/working/research-2026-12-06-retire-self-improvement-removal.md:18-22`, `:115-125`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: Out-of-path item 4: "the removal's deleted files held 10,764 lines ... the removal commit 9c392ac1 deleted 11,010 lines in all"; log row 93's "~10,600-line deletion"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:41`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both counts and the row's wording; does not cover what the 2026-12-03 estimate measured.

`counts.txt` (cwd worktree, exit 0): `deleted files: 33 lines: 10764`, `all: +101 -11010`. `docs/decisions/log.md:116` (row `| 93 |`) contains `this ~10,600-line deletion`.

**Evidence:** `/tmp/claude-1000/s/476936678491/scratchpad/fc3/counts.txt`, `docs/decisions/log.md:116`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: Commit messages d2f4decc, dce0aea3 and 54e02917

**Location:** `git log --format=%B 0853c71f..HEAD`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each factual clause: d2f4decc ("search_dirs is additive", "FP-168, not FP-023", "one live claude -p", "the spike doc consumer is retired", "Comment and doc changes only", out-of-path rows listed); dce0aea3 ("core critics skipped as copy-only diff (rubric lists signals)", the rubric's Skipped Core Critics table); 54e02917 (METRIC filter skill/workflow only, `via` as an invocation filter, bash.json names both suites and "through a library", review files renamed, A7/A8 acknowledged). Does not re-verdict 7542bc8f (Claim 24).

The renames are recorded as `R100 ...-removal-stale-comments-p1.md -> ...-report-p1-2026-12-06-removal-stale-comments.md` and `R054 ...rubric-2026-12-06-docs-removal-stale-comments.md -> ...rubric-2026-12-06-removal-stale-comments.md` (`git log --name-status`). The rubric rows A7 and A8 carry `Acknowledged`.

**Evidence:** `git log --name-status 0853c71f..HEAD -- docs/reviews`, Claims 1-6, `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md:37-38`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: Commit 7542bc8f: "scripts/skill-usage-report.sh still counts the usage events by name, so only their duration_ms, total_tokens and via fields lost their reader"

**Location:** `git log -1 --format=%B 7542bc8f`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "lost their reader" clause; the 10,764 / 11,010 clause of the same message is Verified (Claim 22).

`via` lost its reader (Claim 5). The completed events' `duration_ms`/`total_tokens` never had one (Claim 6), so "lost" is wrong for those two fields. This is already acknowledged as rubric A8 ("A commit message is history and is not rewritten"), and the spike doc now carries the corrected statement.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md:38`, `9c392ac1^:scripts/lib/si-morning-summary.sh:1253-1258`
**Legibility-target:** for-author

---

## Claim 25: Rubric consistency with git

**Location:** `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md:1-38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit ids, fix attributions and file references; does not re-verdict each row's finding beyond Claims 5-8 and 24.

`Commit: dce0aea3` and `0853c71f...dce0aea3` name the commit pass 2 reviewed, and all three final replicates are stamped `Commit: dce0aea3`. "Fixed at 7542bc8f" (A1, A2) matches that commit's spike-doc and research-doc edits. "Fixed in the commit after dce0aea3" (A3-A6) matches 54e02917, the only later commit. A1's `scripts/skill-usage-report.sh:114-115` points at the `usage_data=$(jq ...` lines. The rubric does not yet record this third pass, which is expected while the pass runs.

**Evidence:** `git log --oneline 0853c71f..HEAD`, `git show 7542bc8f`, `scripts/skill-usage-report.sh:114-115`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: Merged report `code-fact-check-report-final-2026-12-06-removal-stale-comments.md` against its three replicates

**Location:** `docs/reviews/code-fact-check-report-final-2026-12-06-removal-stale-comments.md:1-201`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each merged non-Verified verdict traces to a replicate's verdict and that the header totals add up; does not re-verdict the replicates' claims.

Merged Claim 1 Incorrect ← r2 Claim 2a `Incorrect`; Claim 3 ← r1 Claim 6 `Mostly accurate`; Claim 4 ← r3 Claim 16 `Mostly accurate`; Claim 5 ← r1 Claim 12 `Mostly accurate`; Claims 6 and 7 ← r2 Claim 1 and Claim 19 `Mostly accurate`. No replicate has another non-Verified verdict (`grep '^\*\*Verdict'` per file: r1 18V/2MA, r2 20V/2MA/1I, r3 18V/1MA). Header `15 verified, 5 mostly accurate, ... 1 incorrect` = 4 Verified sections + the 11-claim "Claims 11-21" cluster, 5 MA, 1 I = 21. The cluster section folds 11 claims under one heading, a compression of the per-claim format, but it is disclosed and its per-replicate verdicts are given.

**Evidence:** `docs/reviews/code-fact-check-report-final-2026-12-06-removal-stale-comments.md:1-201`, the three `-final-r{1,2,3}-` replicates
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 11** (`docs/spikes/invocation-logger-hook-point.md:57`): the inline "Resolved" note still says completion-event `duration_ms`/`total_tokens` "feed METRIC rows that si-morning-summary.sh aggregated". This is the mechanism A3 removed from line 29, and it now contradicts line 29 in the same file. The line is inside the brief's `Paths:`, so it can be fixed on this branch.

### Mostly Accurate
- **Claim 10** (`docs/spikes/invocation-logger-hook-point.md:29`): "Gap #5 (metric stream) ... now implemented" sits beside "never read the completed events' fields" with nothing connecting them; say #5 was emitted but never wired end to end.
- **Claim 24** (commit 7542bc8f): "lost their reader" is wrong for `duration_ms`/`total_tokens`, which never had one. Already acknowledged as rubric A8.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A code-fact-check report saved at /workspace/.worktrees/wt-2026-12-06-removal-stale-comments/docs/reviews/code-fact-check-report-final3-r3-2026-12-06-removal-stale-comments.md, structured per the code-fact-check skill, with `Commit: 54e02917` at the top, and a short summary of non-Verified claims in your final message."
- **Answered:** All seven listed claim groups checked against the exercising code: closure lookup (executed probe), the single live `claude -p` (executed closure), the 4d39475 history, FP-168, the spike-doc sentence against the whole old library functions and both hooks, plus the note's coherence; every research-doc line, count, commit id and proposed correction (counts and the Verification section executed); all four commit messages; rubric against git; merged report against replicates.
- **Out of scope:** Each replicate's individual claims; files outside the branch except as evidence. `hooks/log-usage-post.sh:13` ("consumers match by (name, project, branch)") also describes a consumer that no longer exists, but the file is not in this diff or the brief's Paths, so it is noted here only.
- **Escalate:** None to a critic. Claim 11 is an in-Paths doc contradiction for the author, not blocking-grade code risk.
