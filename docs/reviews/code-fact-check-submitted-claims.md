Commit: 3147a00a

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm (branch feat/no-workflow-baseline-arm)
**Scope:** full branch `git diff 9c29f339...3147a00a`; submitted claims 35-38 only (no harvested claims). Verdicted against 3147a00a's code. The working tree's uncommitted edits (comment text in `test/generate-reports-arm.bats`, `REPORT_ARM` added to unset lines in two bats files, research-doc prose) touch neither `test/skills/generate-reports.bash`, `test/skills/runner-contract.bash`, nor `test/skills/divergent-design/output/` (`git diff --quiet 3147a00a -- test/skills/divergent-design/output/` exits 0; `git diff 3147a00a --stat -- test/skills/` is empty), and do not change any verdict below.
**Checked:** 2026-12-15
**Total claims checked:** 4
**Summary:** 4 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read first; no logged pattern matches these claims.

Execution provenance (all probes ran under `timeout`, finished, and left no process running). Captured outputs live in the review scratch dir, not in the repo, because this pass may modify no repo file but this report:

- P1 argv probe: cwd `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-no-workflow-baseline-arm/review-3/sub/cfc-submitted`, a `git archive 3147a00a` export of the generator, runner contract, transcript.jq, the DD skill, workflow, runner and fixtures under `tree/`, and a `claude` PATH stub recording every raw argv element, the temp-dir file list and stdin. Commands: `CLAUDE_MODEL=claude-opus-5-5 timeout 120 bash tree/test/skills/generate-reports.bash divergent-design tc-dd1` (exit 0), then the same with `REPORT_ARM=no-workflow` (exit 0); 2026-12-15T01:20:18Z. Output: `.../cfc-submitted/argv-probe.txt`.
- P2 bats at 3147a00a: `git show 3147a00a:test/generate-reports-arm.bats` into `tree/test/`, then `(cd tree && timeout 300 bats test/generate-reports-arm.bats)`, exit 0, 8/8 ok; 2026-12-15T01:20:23Z. Output: `.../cfc-submitted/bats-arm-3147a00a.txt`.
- P3 skill_has_reports probe: `timeout 30 bash -c 'source tree/test/skills/runner-contract.bash; ...'` in the same cwd, exit 0; 2026-12-15T01:20:35Z. Output: `.../cfc-submitted/shr-probe.txt`.
- P4 transcript extraction: `jq` over `test/skills/divergent-design/output/*.no-workflow.transcript.jsonl`, cwd the worktree root, exit 0; 2026-12-15T01:20:40Z. Output: `.../cfc-submitted/nw-transcripts.txt`.
- P5 cost sums: `jq -s` over each arm's five transcripts' result events, cwd `test/skills/divergent-design/output`, exit 0; 2026-12-15T01:20:53Z. Output: `.../cfc-submitted/cost-sums.txt`. Ratios by `python3 -c "print(0.222677/1.469809, 46463/231304)"` → `0.1515… 0.2008…`.

---

## Submitted Claims

## Claim 35: "At 3147a00a the no-workflow arm's argv differs from the skill arm's only by the absent `--system-prompt-file <SKILL.md>`. `-p --strict-mcp-config --restricted --safe-mode`, `--tools Read,Grep,Glob` and the stdin prompt are identical, and no `fixture_base` file reaches the temp dir."

**Submitted by:** security-reviewer
**Legibility-target:** security-reviewer (and the merge rubric's argv-parity row)
**Location:** `test/skills/generate-reports.bash:270-290`, `test/skills/generate-reports.bash:307-317`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the full argv, temp-dir file list and stdin of one skill-arm and one no-workflow call for the divergent-design runner (tc-dd1, `CLAUDE_MODEL` set, `CLAUDE_FLAGS` unset) at 3147a00a, plus the demo-runner bats parity tests; does not establish parity when `CLAUDE_FLAGS` is set (appended identically in both arms by the same line, not executed here), for runners with a web grant or deny-record flags (lines 285-290, same code path for both arms but not executed), or for inline/repo-mode runners.

The arm switch touches only the system-prompt flag; every later flag is appended unconditionally:

```bash
# test/skills/generate-reports.bash:270-290 (at 3147a00a)
  local -a claude_args=(-p)
  if [ "$REPORT_ARM" = skill ]; then
    claude_args+=(--system-prompt-file "$SKILL_FILE")
  fi
  claude_args+=(--strict-mcp-config --restricted --safe-mode)
  ...
  claude_args+=(--tools "$TOOLS_ARG")
  if [ -n "$WEB_GRANT" ]; then
    claude_args+=(--allowedTools "$WEB_GRANT")
  fi
  if [ "$FIXTURE_BASH" = "deny-record" ]; then
    claude_args+=("${DENY_RECORD_FLAGS[@]}")
  fi
```
(excerpt elides :275-281, the transcript-flag block, which is arm-independent; enclosing `generate_one` continues to :407 — read.)

`fixture_base` is gated on the arm; the fixture tree and REQUEST.md handling are not:

```bash
# test/skills/generate-reports.bash:307-317 (at 3147a00a)
    if [ "$FIXTURE_MODE" = "tree" ]; then
      # The no-workflow arm skips it: what it copies is skill or workflow text.
      if [ "$REPORT_ARM" = skill ] && declare -F fixture_base >/dev/null; then
        fixture_base "$temp_dir" "$fixture_path"
      fi
      cp -R "$fixture_path"/. "$temp_dir"/
      if [ -f "$temp_dir/REQUEST.md" ]; then
        stdin_text="$prompt"$'\n\n'"$(cat "$temp_dir/REQUEST.md")"
        rm "$temp_dir/REQUEST.md"
      fi
      rm -rf "$temp_dir"/.fixture-*
```

Executed (P1) against the real divergent-design runner, the recorded calls diff only in the system-prompt pair and the file list; stdin is byte-identical (no stdin hunk in the diff):

```
2,3d1
< ARG: --system-prompt-file
< ARG: .../tree/test/skills/../../skills/divergent-design/SKILL.md
14c12
< FILES: ./workflows/divergent-design.md
---
> FILES:
```

Both calls carry `-p --strict-mcp-config --restricted --safe-mode --output-format stream-json --verbose --tools Read,Grep,Glob --model claude-opus-5-5` in the same order. P2's tests 2 and 3 ("no system prompt file and no fixture_base files reach the model", "keeps every other flag and the same prompt") pass at 3147a00a. The DD fixtures each hold only `REQUEST.md` (paraphrased — no quote available because the claim is about directory contents: `ls -a test/skills/divergent-design/fixtures/*/` lists `REQUEST.md` alone in all five), so the no-workflow temp dir is empty apart from `.git`.

**Evidence:** `test/skills/generate-reports.bash:270-290`, `test/skills/generate-reports.bash:307-317`, `test/skills/divergent-design/runner.bash:17-20`, `test/generate-reports-arm.bats:297-325`, `.../cfc-submitted/argv-probe.txt`, `.../cfc-submitted/bats-arm-3147a00a.txt`

---

## Claim 36: "In the committed live run, every no-workflow call ran with tools [\"Glob\",\"Grep\",\"Read\"], mcp_servers: [], apiKeySource: \"none\", additional_directories: [], and no permission denials. Its only tool calls were `Glob **/*` and one `Grep` with no path argument."

**Submitted by:** security-reviewer
**Legibility-target:** security-reviewer (and the research doc's "Every baseline init event lists tools …" sentence)
**Location:** `test/skills/divergent-design/output/*.no-workflow.transcript.jsonl` (init and result events)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the init, result and every tool_use object (at any depth) in the five committed no-workflow transcripts, which are unchanged between 3147a00a and the working tree; does not establish what the CLI did outside what it wrote to the stream (e.g. filesystem access not logged as a tool call), nor anything about the skill-arm transcripts.

Each of the five transcripts holds exactly one init and one result event. Every init event (P4) reads:

```json
{"tools":["Glob","Grep","Read"],"mcp_servers":[],"apiKeySource":"none","additional_directories":[],"model":"claude-opus-5-5",...,"permissionMode":"default"}
```

Every result event has `"is_error":false,"subtype":"success"` and `"permission_denials":[]`. The census `.. | objects | select(.type=="tool_use")` across all five finds exactly two calls:

```json
dd1: {"name":"Glob","input":{"pattern":"**/*"}}
dd5: {"name":"Grep","input":{"pattern":"(?i)recieve","output_mode":"content"}}
```

The Grep input has no `path` key, so it searched the cwd (the empty temp repo). dd2, dd3 and dd4 made no tool call. This matches the research doc's run-table count of 2 tool calls for the arm.

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.transcript.jsonl`, `test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.transcript.jsonl`, the other three `*.no-workflow.transcript.jsonl`, `.../cfc-submitted/nw-transcripts.txt`

---

## Claim 37: "`skill_has_reports` returns false when only a no-workflow report exists, and true once a skill-arm report does."

**Submitted by:** security-reviewer
**Legibility-target:** security-reviewer (and `scripts/run-tests.sh`'s per-skill gate readers)
**Location:** `test/skills/runner-contract.bash:144-151`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function's return code for an output dir holding nothing, only `*.no-workflow.report.md`, that plus `.failed`/`.no-workflow.stamp` files, and then a skill-arm `*.report.md`; does not establish that a skill-arm report whose run failed is excluded (it is not: `.failed` markers are ignored, the pre-existing gap the research doc records), nor how callers in `scripts/run-tests.sh` act on the result.

```bash
# test/skills/runner-contract.bash:144-151 (at 3147a00a)
skill_has_reports() {
  local f
  for f in "$1/$2/output/"*.report.md; do
    [[ "$f" == *.no-workflow.report.md ]] && continue
    [ -f "$f" ] && return 0
  done
  return 1
}
```

Executed (P3), sourcing the 3147a00a file under bash:

```
empty dir: rc=1
only no-workflow report: rc=1
nw report + skill .failed: rc=1
plus skill-arm report: rc=0
```

P2's test 8 ("skill_has_reports counts skill-arm reports, never no-workflow ones") also passes at 3147a00a, using reports the generator itself wrote.

**Evidence:** `test/skills/runner-contract.bash:144-151`, `test/generate-reports-arm.bats:382-392`, `.../cfc-submitted/shr-probe.txt`, `.../cfc-submitted/bats-arm-3147a00a.txt`

---

## Claim 38: "The baseline arm costs 46,463 tokens and 0.22 USD for 5 calls against the skill arm's 231,304 tokens and 1.47 USD, so adding this arm to a regeneration costs about 15% of the skill arm's spend."

**Submitted by:** performance-reviewer
**Legibility-target:** performance-reviewer (and the research doc's run table)
**Location:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:72-76` (run table; same lines at 3147a00a and in the working tree); transcripts' result events
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sums of the ten committed result events' `usage` (input + cache-creation + cache-read + output) and CLI-reported `total_cost_usd` for the divergent-design fixtures, and the 15% being the USD ratio; does not establish the ratio for other skills, run-to-run variance (one sample per cell), or that CLI-reported cost equals billed cost. By tokens the baseline is 20%, not 15%; the claim's "spend" reads as USD, which the research doc states the same way.

P5 sums per arm (five result events each):

```
skill:       calls 5, total tokens 231304, cost 1.469809, turns 20
no-workflow: calls 5, total tokens 46463,  cost 0.222677, turns 7
```

`modelUsage` gives the same totals and names only `claude-opus-5-5`. Rounded, 0.22 and 1.47 USD; `0.222677/1.469809 = 0.1515`, `46463/231304 = 0.2009`. The research doc's run table at 3147a00a matches:

```
| skill | 5 | 20 | 15 | 38,533 | 192,771 | 231,304 | 1.47 |
| no-workflow | 5 | 7 | 2 | 8,090 | 38,373 | 46,463 | 0.22 |
```

The working tree only adds per-negative costs to the line after the table; the figures are unchanged.

**Evidence:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:72-76`, `test/skills/divergent-design/output/*.transcript.jsonl` (result events), `.../cfc-submitted/cost-sums.txt`

---

## Claims Requiring Attention

None. All four submitted claims are Verified. Scope residues worth carrying: claim 35 was executed without `CLAUDE_FLAGS` and without a web-grant or deny-record runner; claim 37's function still ignores `.failed` markers (pre-existing, recorded in the research doc); claim 38's 15% is the USD ratio (tokens: 20%).

## Goal-Alignment Note

- **Success criterion (verbatim):** "A report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/code-fact-check-submitted-claims.md with a `## Submitted Claims` section verdicting each claim below."
- **Answered:** claims 35-38 each verdicted, all by executed verification against 3147a00a's code and the committed transcripts.
- **Out of scope:** harvesting new claims; the skill-arm transcripts' contents beyond their cost totals; the research doc's per-cluster findings.
- **Escalate:** nothing. Note: this file previously held a report from an unrelated branch (`feat/test-run-resume` at 5f42828d, committed in 56e3f75a); it was overwritten here as instructed, so the caller should commit or restore as intended.
