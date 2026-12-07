Commit: 30aa4603

# Security Review — chore/retire-self-improvement (final confirming pass)

**Scope:** branch diff `d077d614...HEAD` (33 deleted files, 37 modified/added)
**Date:** 2026-12-06
**Based on:** Stage-1 fact-check, k=3 merged (`docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-final-r{1,2,3}.md`); previous pass `docs/reviews/security-review-2026-12-06-retire-si-removal.md`

Threat model applied: `docs/constraints.md` on main, H1 and S1 as quoted in the review brief. A mechanism that needs a deliberately hostile loop, branch or commit is out of scope (S1); honest slips stay in scope.

## Trust Boundary Map

```
B1: [test suite text (agent-written .bats/.bash)] → [hermeticity-lint closure + stub scan, bash.json search_dirs] → [gate verdict: "no unstubbed network spawns"]
B2: [reviewed diff / prompt text (outside or branch text)] → [headless `claude -p` flags per CLAUDE.md:10] → [model session with tools, MCP connectors, settings/hooks]
B3 (removed): [loop task branch] → [Gate 1h, si-*.sh gate code, health check 10] → [loop self-merge to main]
B4: [repo shell scripts] → [shellcheck with .shellcheckrc SC1091 disabled] → [health check shellcheck gate]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | Test files and helpers under `test/` (incl. `test/skills/*.bash`) | agent-writable, per branch | UNTRUSTED toward the lint verdict (honest-slip input to a gate, H1); not hostile per S1 |
| S2 | `scripts/hermeticity/adapters/bash.json` (`search_dirs`) | agent-writable, per branch (interim exception Q-149 [2]: health check runs the change's own scripts) | trusted as gate config only within the H1 interim exception |
| S3 | Diff text fed to `scripts/lite-review.py` | request-time, outside-party/branch text | UNTRUSTED toward tool/MCP sinks (prompt injection) |
| S4 | `.shellcheckrc` | code-constant per branch | trusted (lint config) |

The diff removes B3 entirely (the loop and every gate that bounded only it), widens B1's resolver by one directory, and rewrites the B2 rule text in CLAUDE.md. No new runtime input path is introduced.

## Findings

#### 1. A top-level stub in any `test/skills/*.bash` would now exempt unrelated suites that source a same-basename path from elsewhere

**Severity:** Informational
**Location:** `scripts/hermeticity/adapters/bash.json:30`
**Boundary:** B1
**Move:** 11 (bypass enumeration), executed
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
30:     "search_dirs": ["scripts", "scripts/lib", "hooks", "hooks/lib", "test", "test/lib", "test/skills"]
```

The basename fallback in `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:560-601`) resolves every reference's basename in every search dir, additively. Executed in a `git archive HEAD` copy: I appended a top-level PATH-shim stub to `test/skills/runner-contract.bash` and added `test/other/zz-exempt.bats` that does `source "$BATS_TEST_DIRNAME/../somewhere/runner-contract.bash"` (a path that does not exist) and then `run claude -p hi`. The lint reported the control suite (same body, no source) but not `zz-exempt.bats`: the stub in an unrelated file credited it. This extends the previous pass's Finding 2 (stub-credit region) from "scripts a suite only runs" to "any same-basename reference". No `test/skills/*.bash` holds a top-level stub today (grep for the shim rule: no match), so nothing is masked at HEAD; it is a latent honest-slip hazard, and the lint is triage (`scripts/confine-tests.sh` is ground truth).

**Recommendation:** None blocking. If the stub-credit region is ever tightened, credit a stub only from a file resolved by the literal (relative) rule, not by the basename fallback.

#### 2. The search_dirs comment and README understate what the fallback does

**Severity:** Informational
**Location:** `scripts/hermeticity/adapters/README.md:69-70`, `scripts/hermeticity/adapters/bash.json:29`
**Boundary:** B1
**Move:** 2 (implicit assumption), building on fact-check r3 (Incorrect)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
69: the way the runtime does, relative to the referring file. The adapter's `search_dirs` list is only the fallback
70: for a path built from a variable, which cannot be resolved literally; `test/skills` joined it when the
```

The code applies the basename lookup to literal references too. The security consequence is Finding 1's: a maintainer reading "only the fallback for a variable path" would not expect a dir in this list to pull files into, and credit stubs from, closures of suites that never name that dir. Doc-only; the gate's behaviour errs toward over-approximating reach, which is the safe direction for spawn detection.

**Recommendation:** Reword to "basename lookup in these dirs, applied to every reference in addition to the relative rule".

#### 3. CLAUDE.md names `scripts/lite-review.py` as a headless caller while it lacks the `--strict-mcp-config` rung the same rule states (carried, filed)

**Severity:** Informational (carried from previous pass Finding 1, whose rule-text half is fixed; the code half is pre-existing and filed)
**Location:** `CLAUDE.md:10`; `scripts/lite-review.py` (`run_claude`, pre-existing)
**Boundary:** B2
**Move:** 1 (trust boundaries), 6
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
10: - A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) never passes `--bare`, which drops subscription auth, and gets the least access it needs: ... `--tools` does not remove account MCP connectors, `--strict-mcp-config` does; ...
```

The previous Medium is resolved in the rule text: it now states the MCP-connector and settings/hooks rungs. `lite-review.py` feeds diff text (S3) to a session with `--tools ""` but without `--strict-mcp-config`, so account connectors stay reachable to an injection in the diff. This is outside this unit, pre-existing, and recorded as a follow-up at `docs/working/research-2026-12-06-retire-self-improvement-removal.md:169-171` (needs a live auth check). I found it in no roadmap or questions entry on this branch; make sure the follow-up actually lands somewhere durable at merge.

**Recommendation:** Carry the research doc's follow-up into `docs/roadmap.md` as an Idea when the unit lands.

## Untested bypass candidates

| Candidate | Why not tested |
|---|---|
| A spawn in a per-skill subdir `test/skills/<skill>/*.bash` reached only through a variable path (`$RUNNER_FILE`) | Previous pass grepped these and found no spawn; not re-executed here. `test/skills/<skill>` is not a search dir. |

Tested (dispositioned) candidates for the B1 guardrail change:

| # | Candidate | How tested | Result |
|---|---|---|---|
| 1 | Anchor vacuous: indirect reach works without `test/skills` | Executed: copy with `test/skills` removed from `search_dirs`, `--closure test/generate-reports.bats` | Closure lists only `test/generate-reports.bats`; no `spawns:` line, so the new first anchor goes red. Non-vacuous. |
| 2 | Anchor stays green when the suite's own stub is removed | Executed: copy with the `PATH=` shim line in `test/generate-reports.bats` replaced by `:` | Lint exits 1: `test/generate-reports.bats: can spawn \`claude\` (via test/skills/generate-reports.bash)`. |
| 3 | A spawn hidden behind a variable path in a dir not in `search_dirs` (`test/fixtures-x/runit.bash`) | Executed | Missed (lint exit 0). Pre-existing class (the same miss existed before; README "Reference, not mention" names it); not introduced by this diff. Same helper under `test/skills/` is caught. |
| 4 | Same-basename stub credit through the widened dir | Executed | Exempts the suite: Finding 1. |
| 5 | New dir shadows an earlier match and drops a spawning file | Read `_resolve_basename_in_dirs` (lint:560-601) | Results are appended, no early return; adding a dir can only add closure members. |

## Deletions (B3)

- Gate 1h, the si-*.sh gate code and health check 10 bounded only the loop's own self-merges; with `scripts/self-improvement.sh` gone, no remaining caller reaches those paths. `git grep` over `install.sh hooks scripts devcontainer-config test` for the deleted names finds only comments (`bash.json:24`, `skill-usage-report.sh:104`, `hermeticity-lint.bats:466`) and recorded transcripts, so no enforcement-file list (`enforcement_files`/`host_tool_files`) or hook references a deleted file. Health check 10 was a soft warning (orphan detection), never a gate.
- The deleted `test/claude-headless-flags.bats` and the Gate 1h greps tested code that no longer exists; the remaining headless callers carry their own tests (`test/generate-reports.bats` asserts `--strict-mcp-config`, empty-cwd, deny-record).
- `.shellcheckrc`: SC1091 stays disabled (pre-existing); only the justification changed. SC1091 is "not following a source", not a correctness or injection rule, and each script is still linted on its own. Cleared; fact-check notes the examples are not exhaustive (doc accuracy only).

## Endorsement Claims

- **Claim:** The new first hermeticity anchor fails when `test/skills` is removed from the bash adapter's `search_dirs`.
  **Location:** `test/hermeticity-lint.bats` (anchor "the closure of generate-reports.bats reaches generate-reports.bash"), `scripts/hermeticity/adapters/bash.json:30`
  **Evidence:** executed
  **Verified:** `--closure test/generate-reports.bats` in a tree copy without `test/skills`: no `test/skills/generate-reports.bash spawns: claude` line; with it, the line is present.
  **Not verified:** the bats anchor run itself against the mutated tree (the closure command is what the anchor greps).
  **Legibility-target:** for-automated-gate
  **route: code-fact-check**
- **Claim:** At HEAD the bash lint is green and reports `test/skills/generate-reports.bash spawns: claude` in the closure of `test/generate-reports.bats`.
  **Location:** `scripts/hermeticity-lint`
  **Evidence:** executed
  **Verified:** `hermeticity-lint --root . --lang bash` exit 0 ("138 test file(s) checked"); `--closure` output as above.
  **Not verified:** `scripts/confine-tests.sh` ground-truth run of the suite.
  **Legibility-target:** for-orchestrator-synthesis
- **Claim:** No file under `install.sh`, `hooks/`, `scripts/`, `devcontainer-config/` or `test/` references a deleted path outside comments and recorded transcripts.
  **Location:** repo at 30aa4603
  **Evidence:** executed (`git grep -l`)
  **Verified:** six files match; each match read as comment/history/transcript.
  **Not verified:** the host-side installed payload under `/opt/claude-workflows` (updates at next release).
  **Legibility-target:** for-orchestrator-synthesis

## Primitive sweep

Primitive: process exec (`claude -p`) — engaged via the lint anchors and the CLAUDE.md rule.

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/skills/generate-reports.bash` (`claude_args` build, `--strict-mcp-config --restricted --safe-mode`, `--tools "$TOOLS_ARG"`) | S1 fixture prompts | flag set per CLAUDE.md:10; suite PATH-shim stub | cleared — unchanged by this diff, reached and stubbed per lint |
| `scripts/lite-review.py` `run_claude` | S3 diff text | `--tools ""`, empty cwd, no `--strict-mcp-config` | Finding 3 (carried, pre-existing) |
| `scripts/self-improvement.sh`, `scripts/lib/si-morning-summary.sh` | — | — | removed by this diff |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Basename fallback lets a test/skills top-level stub credit unrelated same-basename references | Informational | B1 | `scripts/hermeticity/adapters/bash.json:30` | High |
| 2 | search_dirs doc says "only the fallback for a variable path"; code applies it to all references | Informational | B1 | `scripts/hermeticity/adapters/README.md:69-70`, `bash.json:29` | High |
| 3 | lite-review.py, named in CLAUDE.md:10, lacks `--strict-mcp-config` (carried, filed in research doc only) | Informational | B2 | `CLAUDE.md:10`, `scripts/lite-review.py` | Medium |

## Overall Assessment

The change is a net reduction in attack surface: it removes a self-merging loop with write-capable headless `claude -p` calls and the gate code that existed only to bound it, and no live enforcement path still references the deleted files. The hermeticity gate stays non-vacuous after the repoint: removing `test/skills` from `search_dirs`, or removing the suite's stub, both turn it red (executed). The previous Medium (CLAUDE.md:10 omitting MCP connectors and settings/hooks) is resolved in the rule text. What remains is Informational: a latent stub-credit widening through the basename fallback, a doc that understates that fallback, and the pre-existing lite-review.py MCP gap, which should move from the research doc into the roadmap at merge. No findings at Medium or above within the code paths read and executed; the first endorsement claim is pending execution verification by code-fact-check.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/security-review-2026-12-06-retire-si-removal-final.md, structured per the security-reviewer skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: hostile-branch bypasses of the lint (S1); the pre-existing variable-path-in-unlisted-dir blind spot (candidate 3)
- Escalate: nothing
