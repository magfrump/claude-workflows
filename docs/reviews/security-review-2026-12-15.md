# Security Review — feat/no-workflow-baseline-arm

**Scope:** branch diff 9c29f339...f9aeebed (`test/skills/generate-reports.bash`, `test/generate-reports-arm.bats`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md`; generated run data under `test/skills/divergent-design/output/` treated as data)
**Date:** 2026-12-15
**Based on:** pass-1 code-fact-check summary and matching override-log rows (stage2-extra.md); threat-model lines H1, S1 from `main:docs/constraints.md`

Commit: f9aeebed

## Trust Boundary Map

```
B1: [operator env REPORT_ARM]                 → [case validator, generate-reports.bash:125-133] → [ARM_SUFFIX, claude argv, out paths]
B2: [repo fixture dir + runner.bash]          → [generate_one, fixture_base guard :298]          → [temp repo, claude stdin/argv]
B3 (moved): [system-prompt source]            → [--system-prompt-file only in skill arm :259-263] → [CLI default prompt in no-workflow arm]
B4: [model stream-json output]                → [transcript.jq checks :329-380]                  → [committed output/*.no-workflow.* files]
```

Input-source classification:

```
S1: REPORT_ARM env            — request-time (operator) — trusted for availability; validated (allowlist) before path/argv use
S2: fixture_name (dir name)   — repo file, agent-writable — trusted toward path construction only as a repo-authored name (honest-slip reachable)
S3: runner.bash / fixture_base — repo file, agent-writable — sourced into generator scope (settled: override-log C6)
S4: CLAUDE_FLAGS / CLAUDE_MODEL — request-time (operator) — operator-controlled, settled Won't-Fix (override-log C4)
S5: model output (transcript) — request-time (model) — UNTRUSTED toward exec/eval sinks; only written to files and parsed by jq as data
S6: skills/<skill>/SKILL.md   — repo file — trusted as prompt text; no longer reaches the model in the no-workflow arm
```

What enters: an operator env var selecting the arm (S1), repo-authored fixtures and runners (S2, S3), and model output (S5). The diff adds S1 and moves the system-prompt boundary (B3); it does not change tools, `--restricted`, `--safe-mode`, `--strict-mcp-config`, the web grant, or `DENY_RECORD_FLAGS`, which still apply in both arms.

## Findings

#### Arm suffix is not reserved, so a fixture name ending in `.no-workflow` shares output paths with the baseline arm

**Severity:** Informational
**Location:** `test/skills/generate-reports.bash:208-226`
**Boundary:** B2
**Move:** #12 (path construction sweep), #4
**Confidence:** Low
**Legibility-target:** for-author

Evidence (verbatim):
```
  local out_stem="$OUTPUT_DIR/${fixture_name}${ARM_SUFFIX}"
  ...
  rm -f "$report_path" "$transcript_path" "$failed_path" "$stamp_path"
```

A skill-arm fixture directory named `tc-x.no-workflow` writes `tc-x.no-workflow.{report.md,stamp,...}`, the same names the no-workflow arm writes for fixture `tc-x`; whichever runs second deletes and overwrites the other's files. No fixture is named that way today, and the failure direction is fail-closed for grading: a cross-written stamp carries (or lacks) the `arm no-workflow` line, so `check_report_stamp` would see a mismatch rather than grade the wrong run. The only consequence is a silently overwritten measurement artifact, not a security property; recorded so the naming contract is explicit.

**Recommendation:** Optional: refuse fixture names ending in `.no-workflow` in `check_runner_settings` or the fixture loop, or note the reserved suffix in the "Arms" comment.

## Untested bypass candidates

None. Every candidate for the one guardrail the diff adds (the REPORT_ARM allowlist, :125-133) was traced or executed:

| Candidate | Dispatch | Outcome |
|---|---|---|
| `no-workflow ` (trailing space), `Skill` (case), `baseline` | executed (`test/generate-reports-arm.bats` test 6, run 6/6 ok) | refused, exit 1, no claude call, no output files |
| empty string `REPORT_ARM=` | traced: `${REPORT_ARM:-skill}` maps it to `skill` | default arm; benign (fact-check residue, not a bypass) |
| value with newline / control chars | traced: `case` is an exact match; error message uses `printf '%q'` | refused; no terminal escape echoed |
| runner reassigns `REPORT_ARM` after validation (runner is sourced at :153, after the case) | traced: `ARM_SUFFIX` stays `""`, so an unvalidated arm would write unsuffixed files with an `arm <x>` stamp line, which fails stamp freshness (fail-closed) | covered by settled override-log row C6 (runners share generator scope); not re-raised |
| `CLAUDE_FLAGS` adds `--system-prompt-file`/`--append-system-prompt` in the no-workflow arm | traced: passed through at :324 | operator-controlled, settled override-log row C4; not re-raised |

## Endorsement Claims

- **Claim:** The no-workflow arm passes the same confinement flags as the skill arm (`-p --strict-mcp-config --restricted --safe-mode --tools <runner list>`, web grant and deny-record flags unchanged), differing only by the absent `--system-prompt-file`.
  **Location:** `test/skills/generate-reports.bash:259-279`
  **Evidence:** executed
  **Verified:** read lines 259-279; ran `bats test/generate-reports-arm.bats` (6/6 ok), whose test 3 diffs the recorded argv of both arms with SYSPROMPT/FILES lines removed.
  **Not verified:** a runner with `FIXTURE_BASH=deny-record` or a web tool under the no-workflow arm (the bats demo runner uses Read,Grep,Glob only).
  **route: code-fact-check**

- **Claim:** In the committed baseline run, the CLI init event's tools, permission mode, MCP servers, agents and plugins match the skill arm's exactly, and the result events show no permission denials.
  **Location:** `test/skills/divergent-design/output/*.no-workflow.transcript.jsonl:1`
  **Evidence:** executed
  **Verified:** `jq` over dd1 init events of both arms (tools `["Glob","Grep","Read"]`, permissionMode `default`, `mcp_servers: []`, identical plugin list); all five baseline result events `is_error:false, permission_denials:[]`; the only tool calls were `Glob **/*` and `Grep (?i)recieve`.
  **Not verified:** dd2-dd5 skill-arm init events (only dd1 compared across arms).

- **Claim:** The five committed baseline transcripts contain no home-directory path, email address, or `sk-ant` token; `apiKeySource` is `"none"` in each.
  **Location:** `test/skills/divergent-design/output/*.no-workflow.transcript.jsonl`
  **Evidence:** executed
  **Verified:** `rg -i` for `/home/<user>`, `@<domain>.(com|io)`, `sk-ant`, `oauth`, `apiKeySource` over the five files.
  **Not verified:** other secret shapes (bearer tokens, hostnames) in the skill-arm transcripts regenerated by this branch.

- **Claim:** `fixture_base` is skipped in the no-workflow arm only, and no other generator step depends on it for confinement.
  **Location:** `test/skills/generate-reports.bash:296-306`
  **Evidence:** read-static
  **Verified:** read the tree-mode block and both committed `fixture_base` definitions are located in `test/skills/{divergent-design,self-eval}/runner.bash` (grep); the generator's `.fixture-*` removal and REQUEST.md removal run regardless of arm.
  **Not verified:** the body of `test/skills/self-eval/runner.bash` `fixture_base` (whether a self-eval fixture relies on it to create a `.fixture-*` marker the base consumes).

## Primitive sweep

Primitive: process exec / filesystem path construction and deletion (in `generate_one`)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `generate-reports.bash:321-325` `claude "${claude_args[@]}" ... ${CLAUDE_FLAGS:-}` | S1 (arm selects argv), S4 | arm allowlist; argv array | cleared — S1 validated; S4 settled (C4) |
| `generate-reports.bash:208-226` `out_stem` + `rm -f` | S1 (via ARM_SUFFIX), S2 | allowlisted suffix; fixture name from repo dir | Finding 1 (Informational, suffix collision) |
| `generate-reports.bash:298-299` `fixture_base "$temp_dir" ...` | S3 | `REPORT_ARM = skill` | cleared — narrows execution, not widens |
| `generate-reports.bash:301,306` `cp -R`, `rm -rf "$temp_dir"/.fixture-*` | S2 | quoted temp_dir from mktemp | cleared — unchanged by diff, arm-independent |
| `generate-reports.bash:311-314` `git -C "$temp_dir"` | S2 | quoted path | cleared — unchanged by diff |
| `generate-reports.bash:334-371` `jq ... "$transcript_path"` | S5 | jq parses as data; path from S1/S2 | cleared — model output never reaches a shell |
| `test/generate-reports-arm.bats` stub `claude` (heredoc `<<'EOF'`) | test-local | quoted heredoc, strict argv parser | cleared — test-only, refuses `--bare` and unknown flags |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Arm suffix not reserved; `X.no-workflow` fixture collides with baseline of `X` | Informational | B2 | `test/skills/generate-reports.bash:208-226` | Low |

## Overall Assessment

The change narrows rather than widens what reaches the model: the new arm removes the system-prompt file and the `fixture_base` copy, keeps every confinement flag, validates `REPORT_ARM` against a two-value allowlist before any side effect, and writes to suffixed paths with its own fail-closed `.failed` marker. No mechanism violating a security property was found at Medium or above; the single Informational item is a naming-contract hardening. Endorsement claims are executed or scoped with their `Not verified` hop named; the argv-parity claim is routed to code-fact-check. Safe to merge from a security standpoint within the code paths read. The doc-accuracy points that touch security comments (claim 26, built-in plugins still load under `--safe-mode`; claim 27, "no skill text reaches the model" holds for DD only; claim 22, stub flag coverage) are already in the fact-check and not duplicated here.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/security-review-2026-12-15.md, structured per the security-reviewer skill."
- **Answered:** yes — security design review of 9c29f339...f9aeebed, with trust-boundary map, source table, bypass enumeration for the new guardrail, primitive sweep, and endorsement claims; `test/skills/generate-reports.bash` read in full; `test/generate-reports-arm.bats` executed (6/6 ok, output in the review scratch dir `bats-arm.txt`).
- **Out of scope:** a hostile author/loop (S1), including a runner deliberately rewriting `REPORT_ARM` after validation; settled override-log rows C4 and C6; generated run data content (read only for secret leakage and init-event parity).
- **Escalate:** nothing. No HALT pattern matched.
- **Questions/Decisions:** none.
