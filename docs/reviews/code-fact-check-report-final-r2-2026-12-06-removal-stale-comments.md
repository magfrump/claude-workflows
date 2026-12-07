Commit: dce0aea3

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-stale-comments`)
**Scope:** branch `docs/removal-stale-comments`, `git diff 0853c71f...HEAD` (7 files: 5 changed by the fix, 2 review records) plus the three commit messages `0853c71f..HEAD`
**Checked:** 2026-12-06
**Replication:** final confirming pass, replicate r2 of k=3
**Total claims checked:** 23
**Summary:** 20 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim below matches a logged pattern. The one Incorrect verdict (Claim 2a) is a wrong behavioural description of a real consumer, not a fabricated symbol, so no log entry is warranted (and this pass edits no file but this report).

Execution artifacts for this pass are in `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r2/` (abbreviated `$X` below). All probes ran under `timeout` and had exited before this report was written.

---

## Claim 1: Review records — p1 report header "**Total claims checked:** 13" / "**Summary:** 11 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable"; rubric "0 red, 2 amber fixed at 7542bc8f"

**Location:** `docs/reviews/code-fact-check-report-2026-12-06-removal-stale-comments-p1.md:8-9`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the internal consistency of the two records added by the branch (counts, commit ids, fix status); does not re-verify the p1 claims themselves, except that Claim 2a below contradicts p1's Claim 1a.
**Legibility-target:** for-author

The p1 report has 15 claim sections (`## Claim 1a`, `1b`, `2` … `11`, `12a`, `12b`, `13`), whose verdicts are 13 Verified, 1 Mostly accurate (Claim 8), 1 Incorrect (Claim 1b); the header says 13 claims and 11 verified (paraphrased — no quote available because the claim is about a count over the whole file's section headings). The rubric is consistent with git: `Commit: d2f4decc`, `Fact-check runs: 1`, A1 and A2 "✅ Fixed at 7542bc8f", and `git log` shows `7542bc8f docs: narrow the spike doc "no reader" line and the deletion count`. Precise version: p1 header "15 claims, 13 verified". Separately, p1's Claim 1a ("Verified": si-morning-summary consumed both as METRIC rows) is contradicted by this pass's Claim 2a; p1 quoted four non-contiguous lines of the jq program as one excerpt and did not read the `select(.event == "skill" or .event == "workflow")` filter.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-06-removal-stale-comments-p1.md:8-9`, `docs/reviews/code-review-rubric-2026-12-06-docs-removal-stale-comments.md:1-2,28-29`, `git log --oneline 0853c71f..HEAD`

---

## Claim 2a: "`scripts/lib/si-morning-summary.sh` consumed both as METRIC rows for script-evaluator precondition gating (decision 012)"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural / Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the whole of `_preaggregate_usage_log`, `_count_invocations`, `_check_metric_logged` and `_resolve_hypothesis_target` at `9c392ac1^` (the last tree holding the file) and the event names the hooks write; does not establish behaviour at commits between 2026-05-14 and 2026-12-06 beyond the `git log -S` searches named below.
**Legibility-target:** for-author

"Both" refers to the post-hook's `skill_completed`/`agent_completed` events with `duration_ms`/`total_tokens`, and the pre-hook's `via` field. The removed consumer emitted METRIC rows only for events named `skill` or `workflow`:

```
# git show 9c392ac1^:scripts/lib/si-morning-summary.sh:1250-1258 (excerpt; enclosing _preaggregate_usage_log() runs :1225-1260 — read)
        # Emit METRIC rows for any non-null duration_ms / total_tokens
        # on a skill/workflow entry — the original _check_metric_logged
        # matched .event == kind, so we mirror that here.
        (select((.event == "skill" or .event == "workflow")
                and (.duration_ms? // null) != null)
            | "METRIC\t\(.event)\t\(.name)\tduration_ms"),
        (select((.event == "skill" or .event == "workflow")
                and (.total_tokens? // null) != null)
            | "METRIC\t\(.event)\t\(.name)\ttotal_tokens")
```

The only writer of `duration_ms`/`total_tokens` writes other event names:

```
# hooks/log-usage-post.sh:52, :66
    [[ -n "$NAME" ]] && log_completion "skill_completed" "$NAME" "$DURATION_MS" "$TOTAL_TOKENS"
    [[ -n "$NAME" ]] && log_completion "agent_completed" "$NAME" "$DURATION_MS" "$TOTAL_TOKENS"
```

and the fallback path `_check_metric_logged` filters `select(.event == $e and .name == $n and has($f) ...)` with `$e` the target kind, which `_resolve_hypothesis_target` limits to `skill:*|workflow:*` (`9c392ac1^:scripts/lib/si-morning-summary.sh:1127-1128`). So no METRIC row was ever produced from a completed event. `git log -S'skill_completed' -- scripts` returns no commit: no script ever named the completed events (paraphrased — no quote available because the claim covers absence of code). The `via` field was read, but as an INVOKE filter, not a METRIC row: `(if (.event == "skill" and .via == "skill_tool") or (.event == "workflow" and .via == "file_read") then "INVOKE\t..."` (`9c392ac1^:scripts/lib/si-morning-summary.sh:1246-1248`). This sentence predates the branch ("consumes both as METRIC rows", 2026-06-24), but the branch rewrote it and kept the mechanism. Precise version: "`si-morning-summary.sh` read the `via` field to count invocations, and looked for `duration_ms`/`total_tokens` only on `skill`/`workflow` events, so it never read the completed events' fields; it was retired at dc54a442". A reader acting on the current text would believe the fields once had a working consumer.

**Evidence:** `git show 9c392ac1^:scripts/lib/si-morning-summary.sh:1102-1130,1215-1260,1262-1345`, `hooks/log-usage-post.sh:24-70`, `git log -S'skill_completed' -- scripts`

---

## Claim 2b: "until the self-improvement loop that ran it was retired at dc54a442 (2026-12-06)"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the deletion commit, its date and its ancestry to dc54a442; does not establish anything about the consumer's behaviour (Claim 2a).
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 9c392ac1` → `9c392ac16 Sun Dec 6 12:36:49 2026 -0800 chore: retire and remove the self-improvement loop (Q-423 [2])` with `scripts/lib/si-morning-summary.sh | 1678 ----`; `git log -1 dc54a442` → `Merge branch 'chore/retire-self-improvement' (build-loop approved merge)`, Sun Dec 6 2026; `git merge-base --is-ancestor 9c392ac1 dc54a442` → true. The file is absent from the worktree (`ls: cannot access 'scripts/lib/si-morning-summary.sh'`).

**Evidence:** `git show --stat 9c392ac1`, `git log -1 dc54a442`

---

## Claim 2c: "their `duration_ms`, `total_tokens` and `via` fields now have no reader, and `scripts/skill-usage-report.sh` still counts the events by name"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every file in the repo that names `usage.jsonl` or `USAGE_LOG` (only `scripts/skill-usage-report.sh` reads it; `hooks/lib/usage-common.sh` and the hooks write it; the rest are tests and docs) and every `duration_ms|total_tokens|via` hit in `scripts/` and `hooks/`; does not establish readers outside the repo (ad-hoc user scripts on the host).
**Legibility-target:** for-orchestrator-synthesis

`scripts/skill-usage-report.sh` (read whole, :1-299) projects each line to four fields and counts by (event, name):

```
# scripts/skill-usage-report.sh:114-115 (excerpt; pipeline continues to :136, output loops :210-217 and :272-279 — read)
usage_data=$(jq -rR --arg pf "$PROJECT_FILTER" \
  'fromjson? | objects | select(.event and .name and (if $pf != "" then .project == $pf else true end)) | [.event, .name, .ts, .project] | @tsv' "$USAGE_LOG" \
```

No other field is read. `rg -n 'duration_ms|total_tokens|\.via\b|"via"' scripts hooks` hits only the writers `hooks/log-usage-post.sh` and `hooks/log-usage.sh` (paraphrased — no quote available because the claim covers absence of readers). Executed: a two-line fixture log (`skill` with `via`, `skill_completed` with `duration_ms`) fed via `USAGE_LOG_FILE`; command `USAGE_LOG_FILE=$X/usage.jsonl timeout 60 scripts/skill-usage-report.sh`, cwd the worktree, 2026-12-07T04:44:30Z, exit 0; output row `spike  skill_completed  1  2026-12-01T00:00:05Z  p`. The completed event is counted by name; its numeric fields appear nowhere.

**Evidence:** `scripts/skill-usage-report.sh:1-299`, `hooks/log-usage.sh:29-47`, `hooks/log-usage-post.sh:24-40`, `$X/usage-report.txt`, `$X/usage.jsonl`

---

## Claim 3: "`_resolve_basename_in_dirs` in `scripts/hermeticity-lint` (lines ~582-602) runs the relative lookup and then, unconditionally, the basename search over every `search_dirs` entry, so the search is additive" … "The lint's own docstring (line 569, 'as the fallback')"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:13`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole of `_resolve_basename_in_dirs` (`:561-602`), its token source `_shell_refs` (`:527-558`) and its registration (`RESOLVERS`, `:668-671`); does not establish `_segments`/`_command_of` tokenization internals or how the closure walker dedupes the duplicate paths the function can return.
**Legibility-target:** for-orchestrator-synthesis

```
# scripts/hermeticity-lint:581-602 (end of function)
    out = []
    exts = cfg.get("extensions", [""])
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
            for ext in exts:
                cand = root / d / (base + ext)
                if cand.is_file():
                    out.append(cand.resolve())
    return out
```

Step (2) is not gated on (1); its only skip is an empty basename. `:569` reads `2. BASENAME IN \`search_dirs\`, as the fallback for a path built from a variable`. Executed: the function loaded from the lint with the real `bash.json` closure config, against a temp tree holding `test/x.sh`, `scripts/x.sh`, `scripts/y.sh`, referring file `test/suite.bats`; `timeout 60 python3 -I probe_resolve.py <wt> <tmp>`, cwd `$X`, 2026-12-07T04:44:30Z, exit 0. Output: `'source x.sh' -> ['test/x.sh', 'scripts/x.sh', 'test/x.sh']` (relative hit, then basename hits in addition), `'source "$DIR/y.sh"' -> ['scripts/y.sh']`.

**Evidence:** `scripts/hermeticity-lint:527-602`, `scripts/hermeticity-lint:668-671`, `$X/probe_resolve.py`, `$X/resolve.txt`

---

## Claim 4: "`docs/failure-patterns.md:310` FP-168 is 'bare-bang-grep-cannot-fail-a-bats-test'; FP-023 (`:165`) is `run !` without a version floor" … "The removal's research doc (:135, :139) carries the same label"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two FP entries' lines and symptoms and the two lines of the removal research doc; does not establish that no other FP entry describes a bare `! grep`.
**Legibility-target:** for-orchestrator-synthesis

```
# docs/failure-patterns.md:165
- **FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor cause:vacuous-assertion ...
# docs/failure-patterns.md:310
- **FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion cause:vacuous-assertion ...
# docs/working/research-2026-12-06-retire-self-improvement-removal.md:135, :139
Failure-pattern grep: FP-008, FP-023, FP-024 (keywords: ...)
- FP-023 (a bare `! grep` in bats is ambiguous): the indirect anchor's negative check
```

**Evidence:** `docs/failure-patterns.md:165`, `docs/failure-patterns.md:310`, `docs/working/research-2026-12-06-retire-self-improvement-removal.md:133-140`

---

## Claim 5: "`test/skills/generate-reports.bash` has one `claude` invocation (line 286)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:15`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `claude` token in the generator; does not establish counts in other `test/skills/` files.
**Legibility-target:** for-orchestrator-synthesis

`grep -n claude test/skills/generate-reports.bash` returns comments, `claude_args` array building (`:227-243`, starting `local -a claude_args=(-p --system-prompt-file "$SKILL_FILE"`), messages, and one command position:

```
# test/skills/generate-reports.bash:286
    | claude "${claude_args[@]}" \
```

**Evidence:** `test/skills/generate-reports.bash:227-291`

---

## Claim 6: A17 summary — "Changed to past tense, naming the retirement merge dc54a442 and that the events' `duration_ms`, `total_tokens` and `via` fields now have no reader; `scripts/skill-usage-report.sh` still counts the events by name"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the line accurately describes the edit made to the spike doc; does not establish the edited sentence's own accuracy (Claims 2a-2c; the retained "consumed both as METRIC rows" is Incorrect).
**Legibility-target:** for-orchestrator-synthesis

The diff's new spike-doc line contains `consumed both as METRIC rows ... until the self-improvement loop that ran it was retired at dc54a442 (2026-12-06); their \`duration_ms\`, \`total_tokens\` and \`via\` fields now have no reader, and \`scripts/skill-usage-report.sh\` still counts the events by name` (`docs/spikes/invocation-logger-hook-point.md:29`).

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:29`

---

## Claim 7: "`bash.json` also said, in the present tense, that the 4d39475 suite 'sourced self-improvement.sh'; kept as history with '(deleted since, with the self-improvement loop)'"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the before/after text of the `_comment`; does not establish the history itself (Claim 16a).
**Legibility-target:** for-orchestrator-synthesis

Diff of `scripts/hermeticity/adapters/bash.json:24`: `-… the suite sourced self-improvement.sh, which held …` / `+… the suite sourced self-improvement.sh (deleted since, with the self-improvement loop), which held …`. ("present tense" is loose: "sourced" was past tense; the line lacked any note of the deletion.)

**Evidence:** `scripts/hermeticity/adapters/bash.json:24`

---

## Claim 8: "matching the newer paragraph at ~line 69 ('searched as well, by basename, for every reference')"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paragraph's location; does not establish its accuracy (Claim 15 and Claim 3 cover the behaviour).
**Legibility-target:** for-orchestrator-synthesis

```
# scripts/hermeticity/adapters/README.md:70-71
the way the runtime does, relative to the referring file. The adapter's `search_dirs` list is searched as
well, by basename, for every reference (literal ones included), and its matches are added to the closure; it
```

**Evidence:** `scripts/hermeticity/adapters/README.md:68-73`

---

## Claim 9: Verification — "`bats test/hermeticity-lint.bats`: 52/52 ok", "`scripts/hermeticity-lint --root .`: exit 0", "`bash.json` parses as JSON", "No behaviour change: only a JSON `_comment` string, Markdown, and a bats comment changed"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:29-32`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three commands at dce0aea3 in this worktree and the diff's file shapes; does not establish the rest of the test suite or `scripts/confine-tests.sh`, nor tools outside the lint that might read `bash.json`'s `_comment` key.
**Legibility-target:** for-orchestrator-synthesis

Run in cwd `/workspace/.worktrees/wt-2026-12-06-removal-stale-comments`, 2026-12-07T04:44:35Z to 04:45:24Z:
- `timeout 120 scripts/hermeticity-lint --root .` → exit 0
- `timeout 30 python3 -I -c 'import json,sys;json.load(open(sys.argv[1]));print("ok")' scripts/hermeticity/adapters/bash.json` → exit 0
- `timeout 550 bats test/hermeticity-lint.bats` → exit 0; 52 `ok`, 0 `not ok`

The non-Markdown changes are one `_comment` value (`bash.json:24`) and one `#` line (`test/hermeticity-lint.bats:897`) (paraphrased — no quote available because the claim is about the diff's file structure; both lines are quoted at Claims 16 and 17).

**Evidence:** `$X/lint.txt`, `$X/json.txt`, `$X/bats.txt`

---

## Claim 10: Out-of-path row 1 — "`scripts/hermeticity-lint:569` (A14, docstring of `_resolve_basename_in_dirs`): replace '… as the fallback for a path built from a variable' with '… searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable'"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:38`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that :569 holds the quoted text and the replacement matches the code; does not establish whether the docstring's continuation lines (:570-571) need rewording to fit.
**Legibility-target:** for-orchestrator-synthesis

```
# scripts/hermeticity-lint:569-571 (excerpt; docstring of _resolve_basename_in_dirs continues to :580 — read)
    2. BASENAME IN `search_dirs`, as the fallback for a path built from a variable
       (`source "$BATS_TEST_DIRNAME/../scripts/foo.sh"`), which cannot be resolved
       literally.
```

The replacement matches the behaviour shown at Claim 3 (step (1) is gated by `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)`, so a `$VAR` token reaches only step (2); executed probe output `'source "$DIR/y.sh"' -> ['scripts/y.sh']`).

**Evidence:** `scripts/hermeticity-lint:561-602`, `$X/resolve.txt`

---

## Claim 11: Out-of-path row 2 — "`…retire-self-improvement-removal.md:135` and `:139` (A15): 'FP-023' should read 'FP-168'"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines and the correct FP id; does not establish whether line 135's grep list (a list of grep hits, not a label) should be rewritten.
**Legibility-target:** for-orchestrator-synthesis

See the quotes at Claim 4 (`:135` `Failure-pattern grep: FP-008, FP-023, FP-024`, `:139` `- FP-023 (a bare \`! grep\` in bats is ambiguous)`; FP-168 at `docs/failure-patterns.md:310`).

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135,139`

---

## Claim 12: Out-of-path row 3 — "Same research doc `:20-21` and `:117-124` (A18): they list pass 1's three CLAUDE.md additions; pass 2 reworded them to 'live ones:' and '(lite-review.py does not pass it yet)'"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the cited lines' content and the current CLAUDE.md:10 wording; does not establish that the rewording happened in "pass 2" specifically (not traced through the removal branch's history).
**Legibility-target:** for-orchestrator-synthesis

```
# docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21
 - **Rewords** `CLAUDE.md` line 10 with section 4's wording, plus three clauses review pass 1
   added (see Design choices).
# same doc :117-118 (excerpt; paragraph continues to :124 — read)
**`CLAUDE.md` line 10.** Section 4's wording (Path A there), with three additions from
review pass 1: Bash counts as a write tool unless `--disallowedTools` denies it; ...
# CLAUDE.md:10 (excerpt; single line, continues — read)
- A headless `claude -p` call (live ones: `scripts/lite-review.py`, `test/skills/generate-reports.bash`) never passes `--bare`, ...
```

CLAUDE.md:10 also contains `(\`scripts/lite-review.py\` does not pass it yet)`.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:18-23,115-125`, `CLAUDE.md:10`

---

## Claim 13: Out-of-path row 4 — "`docs/decisions/log.md` row 93 (A19): '~10,600-line deletion' is the 2026-12-03 estimate; the removal's deleted files held 10,764 lines (`git show --numstat --diff-filter=D 9c392ac1`, summed), and the removal commit 9c392ac1 deleted 11,010 lines in all"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:41`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row's wording, the source of the estimate and both counts; does not establish which measure row 93 should use.
**Legibility-target:** for-orchestrator-synthesis

Row 93 (`docs/decisions/log.md:116`) contains `with a size-cap waiver for this ~10,600-line deletion`. The estimate's source: `The deletions above come to about 10,600 counted lines` (`docs/working/research-2026-12-03-retire-self-improvement-research.md:204`). Executed in the worktree at 2026-12-07T04:4xZ, exit 0 each: `git show --numstat --diff-filter=D --format= 9c392ac1 | awk '{s+=$2} END{print s}'` → `10764`; `git show --shortstat --format= 9c392ac1` → `60 files changed, 101 insertions(+), 11010 deletions(-)` (one-line outputs reproduced verbatim here; no separate capture file).

**Evidence:** `docs/decisions/log.md:116`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:204`, `git show --shortstat 9c392ac1`

---

## Claim 14: README closure bullet — "resolves **relative to the referring file first** …, and also searches the token's basename in `search_dirs`, for every reference and on top of the first lookup — that search exists because a source path is usually built from a variable … and cannot be resolved literally"

**Location:** `scripts/hermeticity/adapters/README.md:50-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_resolve_basename_in_dirs` and `_shell_refs` whole; "first" is verified as append order only (both results are kept), and "every reference" omits the empty-basename skip (a token ending in `/`); does not establish the closure walker's dedupe.
**Legibility-target:** for-orchestrator-synthesis

See the full function quote at Claim 3 (`scripts/hermeticity-lint:581-602`) and the executed probe: `'source x.sh' -> ['test/x.sh', 'scripts/x.sh', 'test/x.sh']` — the relative hit comes first and the basename hits are added on top; a `$DIR/…` token resolves only through `search_dirs`.

**Evidence:** `scripts/hermeticity-lint:527-602`, `$X/resolve.txt`

---

## Claim 15: "the generator inside it holds a live `claude -p`"

**Location:** `scripts/hermeticity/adapters/README.md:69`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the single invocation in `test/skills/generate-reports.bash`; does not establish that no other `test/skills/` file spawns `claude`.
**Legibility-target:** for-orchestrator-synthesis

See Claim 5: `local -a claude_args=(-p ...` (`test/skills/generate-reports.bash:227`) and the one call `| claude "${claude_args[@]}" \` (`:286`).

**Evidence:** `test/skills/generate-reports.bash:227`, `test/skills/generate-reports.bash:286`

---

## Claim 16a: "4d39475 was INDIRECT: the suite sourced self-improvement.sh (deleted since, with the self-improvement loop)"

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what 4d39475 touched, that its suites sourced the script, and the script's deletion; does not establish the unchanged clause "which held the live `claude -p`".
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 4d39475` → `fix(test): stub the claude CLI in suites that reach finalize_round_log`, touching `test/round-log-functions.bats` and `test/scripts/self-improvement-smoke.bats`. Both sourced it at that commit:

```
# git show 4d39475:test/round-log-functions.bats:12
  source "$BATS_TEST_DIRNAME/../scripts/self-improvement.sh"
# git show 4d39475:test/scripts/self-improvement-smoke.bats:22
  source "$REPO_ROOT/scripts/self-improvement.sh"
```

`git show --stat 9c392ac1` lists `scripts/self-improvement.sh | 2052 ----`; the file is absent from the worktree. ("the suite" is singular; two suites were touched, both sourcing it.)

**Evidence:** `git show --stat 4d39475`, `git show --stat 9c392ac1`

---

## Claim 16b: "and search_dirs is searched as well, by basename, for every reference: it is the only lookup that resolves a variable-built path"

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shell resolver this adapter selects (`"resolve": "basename_in_dirs"`, `bash.json:25`); does not establish the Python `module_path` resolver.
**Legibility-target:** for-orchestrator-synthesis

Step (1) requires `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)` (`scripts/hermeticity-lint:586`), which rejects `$`, `{` and quotes; step (2) (`:593-601`) runs for every token. Probe: `'source "$DIR/y.sh"' -> ['scripts/y.sh']` (only (2) can match). Agrees with the sibling `_search_dirs_comment` ("additive, not a fallback", `bash.json:29`).

**Evidence:** `scripts/hermeticity-lint:583-602`, `scripts/hermeticity/adapters/bash.json:24-30`, `$X/resolve.txt`

---

## Claim 17: "Not a bare `! grep` (FP-168): fail explicitly if the suite's own line spawns."

**Location:** `test/hermeticity-lint.bats:897`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP label and that the next lines fail explicitly; does not establish the test's other assertions.
**Legibility-target:** for-orchestrator-synthesis

```
# test/hermeticity-lint.bats:897-901 (excerpt; enclosing @test continues past :901 — read)
  # Not a bare `! grep` (FP-168): fail explicitly if the suite's own line spawns.
  if echo "$output" | grep -qE '^test/generate-reports\.bats[[:space:]]+spawns:'; then
    echo "generate-reports.bats itself is reported as a spawn site: the anchor is no longer indirect" >&2
    return 1
```

FP-168 is the bare-bang-grep pattern (`docs/failure-patterns.md:310`).

**Evidence:** `test/hermeticity-lint.bats:894-901`, `docs/failure-patterns.md:310`

---

## Claim 18: Commit d2f4decc — "search_dirs is additive, not a fallback; FP-168, not FP-023, for a bare ! grep; one live claude -p in the generator; the spike doc consumer is retired. Comment and doc changes only." / "out-of-path rows (lint docstring, removal research doc, log row 93) listed in the research doc"

**Location:** `git log -1 --format=%B d2f4decc`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed assertion against Claims 3, 4, 5, 2b, 9 and 10-13; does not establish the full accuracy of the spike-doc sentence it introduced (Claim 2a).
**Legibility-target:** for-orchestrator-synthesis

Each item maps to a Verified claim above (paraphrased — no quote available because the commit message is a summary of claims quoted individually elsewhere in this report).

**Evidence:** `git log --format=%B 0853c71f..HEAD`

---

## Claim 19: Commit 7542bc8f — "scripts/skill-usage-report.sh still counts the usage events by name, so only their duration_ms, total_tokens and via fields lost their reader; the 10,764 figure counts deleted files only (the removal commit deleted 11,010 lines)"

**Location:** `git log -1 --format=%B 7542bc8f`
**Type:** Architectural / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the present-state assertions (Claim 2c) and the counts (Claim 13); does not establish anything beyond what Claim 2a found about the removed consumer.
**Legibility-target:** for-author

Present state and counts are right (Claims 2c, 13). "lost their reader" is imprecise for `duration_ms`/`total_tokens` on the completed events: the removed consumer only looked for those fields on `skill`/`workflow` events (`select((.event == "skill" or .event == "workflow") and (.duration_ms? // null) != null)`, `9c392ac1^:scripts/lib/si-morning-summary.sh:1253-1254`), so they never had a working reader; `via` did lose one (the INVOKE filter at `:1246-1247`). Precise version: "only `via` lost its reader; `duration_ms`/`total_tokens` were never read". A commit message is a history record; nothing to amend unless the author rewrites history.

**Evidence:** `git show 9c392ac1^:scripts/lib/si-morning-summary.sh:1240-1260`, `scripts/skill-usage-report.sh:114-115`

---

## Claim 20: Commit dce0aea3 — "core critics skipped as copy-only diff (rubric lists signals)"

**Location:** `git log -1 --format=%B dce0aea3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the rubric records the skips with signals; does not judge whether skipping was right.
**Legibility-target:** for-orchestrator-synthesis

```
# docs/reviews/code-review-rubric-2026-12-06-docs-removal-stale-comments.md:55-57 (excerpt; table of the "Skipped Core Critics" section — read)
| security-reviewer | Diff is copy-only; no string in an HTML, SQL, shell, regex, auth, error-message or URL context changed | `git diff --stat`: ...
| performance-reviewer | Diff is copy-only with no logic changes | same |
| api-consistency-reviewer | No public surface touched: `bash.json` keys unchanged, only its `_comment` string | ...
```

**Evidence:** `docs/reviews/code-review-rubric-2026-12-06-docs-removal-stale-comments.md:48-58`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2a** (`docs/spikes/invocation-logger-hook-point.md:29`): `si-morning-summary.sh` never consumed the completed events as METRIC rows. Its METRIC filter matched only `skill`/`workflow` events, and the hooks write `duration_ms`/`total_tokens` only on `skill_completed`/`agent_completed`. It read `via` as an invocation-count filter. Reword the consumer clause. The sentence's mechanism predates the branch, but the branch rewrote the sentence.

### Stale
- (none)

### Mostly Accurate
- **Claim 1** (`docs/reviews/code-fact-check-report-2026-12-06-removal-stale-comments-p1.md:8-9`): the header says 13 claims and 11 verified; the body has 15 sections and 13 Verified. p1's Claim 1a is contradicted by Claim 2a.
- **Claim 19** (commit 7542bc8f): "lost their reader" holds for `via` only; `duration_ms`/`total_tokens` on completed events never had a working reader.

### Unverifiable
- (none)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at /workspace/.worktrees/wt-2026-12-06-removal-stale-comments/docs/reviews/code-fact-check-report-2026-12-06-removal-stale-comments-final-r2.md, structured per the code-fact-check skill, with `Commit: dce0aea3` at the top, and its full content also returned in your final message.
- Answered: all seven brief items. (1) The `search_dirs` lookup runs for every reference, in addition to the relative lookup, and is the only one that resolves a variable path: Verified, by running the function (Claims 3, 14, 16b). (2) One live `claude -p` in the generator: Verified (Claims 5, 15). (3) The suites changed by 4d39475 sourced `self-improvement.sh`, now deleted: Verified (Claim 16a). (4) FP-168, not FP-023: Verified (Claims 4, 17). (5) The retirement date and the "no reader / still counted by name" part are Verified, by running the report on a sample log (Claims 2b, 2c). The "consumed as METRIC rows" part is Incorrect (Claim 2a), which diverges from the first review's Claim 1a. (6) Every line reference and correction in the research doc is Verified (Claims 3-13). (7) Commit messages: d2f4decc and dce0aea3 Verified, 7542bc8f Mostly accurate (Claim 19). The lint, the JSON parse and the 52-test bats suite were re-run at dce0aea3 and all pass.
- Out of scope: other `test/skills/` files that mention `claude`; readers of `~/.claude/logs/usage.jsonl` outside the repo; whether the proposed out-of-path edits are worth making; who made the CLAUDE.md rewording ("pass 2"). No hallucination-pattern entry was added, because Claim 2a describes a real consumer wrongly and invents no symbol.
- Escalate: none to the owner. For the orchestrator, Claim 2a is a new for-author finding that the first review marked Verified, so the replicates disagree. The fix is one clause on this branch's own line. All probes ran under `timeout` and had exited before this report was written.
