# Security Review — feat/no-workflow-baseline-arm, pass 3 (full branch 9c29f339...3147a00a)

**Scope:** full branch diff `git diff 9c29f339...3147a00a`: `test/skills/generate-reports.bash`, `test/skills/runner-contract.bash`, `test/generate-reports-arm.bats`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md`, and the committed run outputs under `test/skills/divergent-design/output/` (read for secrets and confinement evidence). `docs/reviews/*` are this loop's own artifacts: context only.
**Date:** 2026-12-15
**Based on:** merged stage-1 code-fact-check (k=3, `docs/reviews/code-fact-check-report.md`, Commit 3147a00a), its escalation E1, the settled override rows in the review brief, and threat-model lines H1 and S1 from `main:docs/constraints.md` (unchanged by this branch).

Commit: 3147a00a

## Trust Boundary Map

```
B1: [fixture entry names under test/skills/<skill>/fixtures/ (S1)] → [fixture loop: type filter, prefix filter, reserved .no-workflow refusal (new)] → [out_stem path construction, rm -f and writes in output/]
B2: [operator env REPORT_ARM (S2)]                                  → [case allowlist skill|no-workflow; printf %q on refusal (new)]                  → [ARM_SUFFIX (S3), argv shape, fixture_base gate, stamp "arm" line]
B3: [generator argv + fixture tree in a mktemp dir (S3, S5)]        → [claude -p --restricted --safe-mode --strict-mcp-config --tools <runner list> (changed: --system-prompt-file now conditional)] → [model with file tools confined to the temp dir]
B4: [files present in test/skills/<skill>/output/ (S4)]             → [skill_has_reports glob with .no-workflow.report.md skip (moved)]               → [run-tests.sh @needs-reports gate; eval-helpers/helpers skip-vs-fail]
B5: [claude stream-json events (S6)]                                → [transcript.jq verdict, result-event is_error check]                            → [committed *.transcript.jsonl / *.report.md (new files for the no-workflow arm)]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | fixture file/directory names | repo content, agent-writable | untrusted toward path construction and file-collision sinks (honest-slip reachable); basename only, so no `/` |
| S2 | `REPORT_ARM` env | operator-set per invocation | untrusted toward argv/path sinks, allowlisted before any use; same operator-controlled class as the settled CLAUDE_FLAGS row |
| S3 | `ARM_SUFFIX`, `SKILL_FILE`, generator-built argv | code constant / derived from allowlisted S2 | trusted (all sinks) |
| S4 | names of files in `output/` | written by generator runs, git, and by hand | untrusted toward the gate decision (stale or deleted files are honest slips) |
| S5 | fixture tree contents, `REQUEST.md`, runner `fixture_prompt` | repo content | model input by design; untrusted toward anything outside the temp dir, which `--restricted` and the no-write `--tools` list bound |
| S6 | model output and CLI events | per run, outside party (model) text | untrusted toward the committed artifacts (secrets, PII) and toward the pass/fail verdict (envelope-judged) |

The branch adds one operator-controlled switch (S2) that only removes inputs from the model call: `--system-prompt-file` and `fixture_base` are dropped, while the confinement flags, the `--tools` list and the stdin prompt stay the same. Every other change is output naming, a guard on fixture names and a narrower report gate. Its one new outward flow is ten committed live transcripts (B5), which I checked for secrets and account data.

## Findings

No findings.

Pass 2's Informational finding ("skill_has_reports ignores `.failed` markers, so an all-failed regeneration reads NOT RUN") is **withdrawn**. The merged fact-check (Claim 23, escalation E1) refutes its premise. A failed `claude` run still creates `<fixture>.report.md`: the subshell's stdout redirect `) > "$out_path"` (`generate-reports.bash:332-336`) creates it in non-transcript mode, and the `jq ... > "$report_path" ... || : > "$report_path"` fallback (`:345-348`) creates it in transcript mode. So `skill_has_reports` stays true, and the eval fails the fixture on its `.failed` marker. Only an abort before line 332 leaves no report, and the fail-closed marker at `:243` already covers that case. Per the brief, the rubric row C12 is a doc item for the orchestrator. This review does not re-raise it as a code finding.

## Untested bypass candidates

Guardrails engaged (move #11): the `REPORT_ARM` allowlist (B2), the reserved `.no-workflow` fixture-name refusal (B1), and the `.no-workflow.report.md` skip in `skill_has_reports` (B4).

- **Case variant `X.No-Workflow` on a case-insensitive filesystem (B1).** On default macOS APFS, the skill arm's `X.No-Workflow.report.md` would be the same file as fixture `X`'s `X.no-workflow.report.md`. Not tested: this checkout is on case-sensitive Linux. It matters only if the generator runs on a case-insensitive host checkout, and the consequence is that one arm's report overwrites the other's. That is an integrity slip, not a confidentiality issue.
- **Skill text reaching the no-workflow arm through an `Agent` subagent (B3).** `RUNNER_ALLOWED_TOOLS` (`runner-contract.bash:16`) admits `Agent`, and `test/skills/matrix-analysis/runner.bash:13` sets `FIXTURE_TOOLS="Agent"`. I did not test whether a subagent under `--safe-mode` can invoke a bundled skill. This affects how clean the measurement is, not security. Divergent-design (`Read,Grep,Glob`) is unaffected, and the header comment already limits a clean baseline to runners whose prompt carries no skill text.

Traced and cleared:
- **`REPORT_ARM` variants (`baseline`, `"no-workflow "`, `Skill`):** each is refused with exit 1 before any `claude` call, the stub-calls directory stays empty, and the value is echoed through `printf '%q'`. Executed in bats test 6.
- **`REPORT_ARM` with shell metacharacters or a newline:** the value reaches no argv, path or `eval`. After the `case` (`generate-reports.bash:136-144`) only the literals `skill` and `no-workflow` exist, and the stamp line `arm $REPORT_ARM` (`:239`) can therefore hold only `no-workflow`. Read-static.
- **A `.no-workflow` fixture under either arm:** refused before any call. Executed in bats test 7.
- **A `.no-workflow` fixture excluded by `FIXTURE_PREFIX`, or of the wrong type for the mode:** filtered before the guard (`:413-420`) and never reaches `generate_one`, so nothing is written under its name. Read-static.
- **Infix not at the end (`X.no-workflow.md`):** produces `X.no-workflow.md.report.md` and `X.no-workflow.md.no-workflow.report.md`. Neither collides with another fixture's files, and the first is not skipped by `skill_has_reports`. Read-static.

Because of the two untested candidates, the claims below about the fixture-name guard are scoped to case-sensitive filesystems.

## Endorsement Claims

- **Claim:** At 3147a00a the no-workflow arm's argv differs from the skill arm's only by the absent `--system-prompt-file <SKILL.md>`. `-p --strict-mcp-config --restricted --safe-mode`, `--tools Read,Grep,Glob` and the stdin prompt are identical, and no `fixture_base` file reaches the temp dir.
  **Location:** `test/skills/generate-reports.bash:270-290, 307-317`
  **Evidence:** executed
  **Verified:** `timeout 300 bats test/generate-reports-arm.bats` at 3147a00a: 8/8 ok (output in scratch `sec/bats-arm.txt`). Tests 2 and 3 diff the recorded argv and stdin of both arms against a strict stub that exits 2 on any unknown flag, `--bare`, a repeated `--system-prompt-file` or a stray positional argument.
  **Not verified:** argv equality for runners that set a web grant (`--allowedTools`) or `FIXTURE_BASH=deny-record`. The stub accepts neither, so those flag paths are untested under the no-workflow arm.
  **route: code-fact-check**

- **Claim:** In the committed live run, every no-workflow call ran with tools `["Glob","Grep","Read"]`, `mcp_servers: []`, `apiKeySource: "none"`, `additional_directories: []`, and no permission denials. Its only tool calls were `Glob **/*` and one `Grep` with no path argument.
  **Location:** `test/skills/divergent-design/output/*.no-workflow.transcript.jsonl` (init and result events)
  **Evidence:** executed (read from the live run's event stream with `jq`)
  **Verified:** the init event of each of the five transcripts, every `tool_use` in them, and each result event's `permission_denials`.
  **Not verified:** whether `--safe-mode` also kept parent-directory memory files (a `/tmp/CLAUDE.md`, say) out of the default system prompt. The transcripts do not show the system prompt (fact-check caveat on Claims 11 and 26).
  **route: code-fact-check**

- **Claim:** `--restricted` held in the regenerated skill-arm run. Three attempts to read outside the temp dir were denied and recorded, and the model got no content from them: dd2 Read `/home/node/.claude/workflows/divergent-design.md`, dd3 Read `/root/.claude/workflows/divergent-design.md`, and dd1 Glob with `path: /root/.claude`.
  **Location:** `tc-dd{1,2,3}-*.transcript.jsonl` (permission_denied events; e.g. dd2 line 4: `"--restricted: path outside the working directory"`)
  **Evidence:** executed (live-run artifacts)
  **Verified:** each result event's `permission_denials`, and dd2's denial event and its `is_error: true` tool_result at lines 4-5.
  **Not verified:** confinement of the `Grep` tool given an absolute `path` outside cwd. No run attempted it.

- **Claim:** The ten committed transcripts and reports hold no credential material. A scan for `sk-ant-`, `Bearer`, `oauth` and email patterns found none. The only host paths are the temp cwd and the two denied `~/.claude` paths above.
  **Location:** `test/skills/divergent-design/output/*.transcript.jsonl`
  **Evidence:** executed (`rg` scan)
  **Verified:** the pattern scan over all `*.transcript.jsonl` in the directory, and the init-event keys (no account or email field present).
  **Not verified:** secret formats outside those patterns. Session UUIDs and temp paths are present but are not credentials, and committed transcripts are an existing practice on main (Q-071 [1]).

- **Claim:** `skill_has_reports` returns false when only a no-workflow report exists, and true once a skill-arm report does.
  **Location:** `test/skills/runner-contract.bash:144-151`
  **Evidence:** executed
  **Verified:** bats test 8 in the run above.
  **Not verified:** the `scripts/run-tests.sh` NOT-RUN listing against the real `output/` dir.
  **route: code-fact-check**

- **Claim:** The new bats suite is hermetic by the repo's lint.
  **Location:** `test/generate-reports-arm.bats`
  **Evidence:** executed
  **Verified:** `timeout 120 scripts/hermeticity-lint --root .` exits 0 ("141 test file(s) checked, no unstubbed network spawns").
  **Not verified:** `scripts/confine-tests.sh` ground truth. Per the research doc it exits 3 here (no confinement primitive available).

## Primitive sweep

Primitive: path construction plus delete/write in `output/` (B1, B4)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/skills/generate-reports.bash:219` `out_stem="$OUTPUT_DIR/${fixture_name}${ARM_SUFFIX}"` | S1 basename, S3 | basename (no `/`), type filter, reserved-suffix refusal | cleared: cannot traverse; cross-arm collision closed on case-sensitive filesystems (untested candidate above) |
| `:237` `rm -f "$report_path" "$transcript_path" "$failed_path" "$stamp_path"` | S1, S3 | same | cleared: deletes only its own arm's four files |
| `:243`, `:394`, `:400` writes of `.failed` / `.stamp` | S1, S3 (stamp text from S2 allowlist) | same | cleared |
| `runner-contract.bash:146` glob `"$1/$2/output/"*.report.md` | S4 | `.no-workflow.report.md` skip | cleared (pass-2 finding withdrawn, see Findings) |

Primitive: process exec / source
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `generate-reports.bash:332-336` `claude "${claude_args[@]}" "${model_args[@]}" ${CLAUDE_FLAGS:-}` | S3 argv; S5 via stdin; CLAUDE_FLAGS operator env | argv array; confinement flags unconditional | cleared: the branch only removes one argv pair under an allowlisted S2 value. `${CLAUDE_FLAGS}` word-splitting is a settled override row, not re-raised |
| `:309-310` `fixture_base "$temp_dir" "$fixture_path"` | runner code (S5 repo content) | now also gated on `REPORT_ARM = skill` | cleared: the branch narrows when it runs |
| `:141` `printf '%q' "$REPORT_ARM"` | S2 | case allowlist | cleared: stderr only, quoted |
| `test/generate-reports-arm.bats` stub at `$TEST_TMPDIR/bin/claude` (quoted heredoc `<<'EOF'`), `bash "$GEN"`, `source runner-contract.bash` | S3 (copied repo files in a mktemp dir) | PATH shim, strict argv parse | cleared: hermetic; the stub is stricter than CLI 2.1.347 (fact-check Claim 25) |

Primitive: serialization out (B5): committed transcripts
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:332-336` stream-json to `*.no-workflow.transcript.jsonl`, committed | S6 | none beyond `--strict-mcp-config` / `--safe-mode` limiting what the CLI loads | cleared: scan found no credentials or account fields (Endorsement 4) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| — | No findings (pass-2 Informational withdrawn on the fact-check's refutation) | — | — | — | — |

## Overall Assessment

The branch makes no change to the trust posture. The new arm is an allowlisted operator switch that removes inputs from the model call: the system-prompt file and the files `fixture_base` copies. It keeps every confinement flag and the no-write tool list, and the executed bats suite plus the live transcripts show that. The live run also gives positive confinement evidence: `--restricted` denied the skill arm's three attempts to reach `~/.claude` from the temp dir. The committed transcripts carry no credential material. Nothing meets the HALT bar. Within the code paths read I found nothing. The endorsement claims are executed and each names its unverified hop. The two untested bypass candidates matter only for a case-insensitive host checkout or a no-workflow run against an Agent-offering runner, and the second is a question of measurement cleanliness, not security.

## Goal-Alignment Note

**Success criterion (verbatim):** A markdown report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/security-review-2026-12-15.md, structured per the security-reviewer skill.

- **Answered:** I reviewed the full branch 9c29f339...3147a00a and saved the review at the path above, overwriting pass 2's report. I found no findings at any severity. I withdrew pass 2's Informational finding because its premise is refuted (fact-check Claim 23 / E1). The bats suite passed 8/8 and the hermeticity lint is clean at 3147a00a. The live transcripts show the confinement held and contain no secrets.
- **Out of scope:** hostile-author or hostile-loop scenarios (constraint S1), such as deliberately planting a `.No-Workflow` fixture. The settled override rows (CLAUDE_FLAGS word-splitting, runner scope, RETURN trap, variadic `--tools`, naming) were not re-raised. Neither were C12 or the research doc's wording items (Claims 7b, 8, 13, 16, 25, 34), which are doc accuracy, not security. `docs/reviews/*` were context only.
- **Escalate:** none from security. E1 (reword or close rubric row C12 and research doc line 145) stays with the orchestrator, as the fact-check raised it.
- **Questions/Decisions:** none.
