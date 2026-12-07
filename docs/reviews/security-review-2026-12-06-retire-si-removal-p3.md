Commit: 36f4deee

# Security Review — chore/retire-self-improvement (pass 3, final confirming pass)

**Scope:** branch diff `d077d614...HEAD` (33 deleted files, 10,764 lines; modified/added files as in the pass-3 shared block)
**Date:** 2026-12-06
**Based on:** Stage-1 fact-check, k=3 merged (`docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-p3.md`); previous passes `security-review-2026-12-06-retire-si-removal.md` (pass 1) and `-final.md` (pass 2); rubric `code-review-rubric-2026-12-06-chore-retire-self-improvement.md`

Threat model applied: `docs/constraints.md` on main, H1 and S1 as quoted in the review brief. A mechanism that needs a deliberately hostile loop, branch or commit is out of scope (S1); honest slips stay in scope.

Delta since pass 2 (30aa4603..36f4deee, non-review files): `.shellcheckrc` comment, `CLAUDE.md:10` rule text, decision-log row 93, `guides/cross-project-setup.md`, `scripts/hermeticity/adapters/README.md:66-73`, `bash.json:29` (`_search_dirs_comment`). No executable code changed in this delta; `scripts/hermeticity-lint` and `search_dirs` are byte-identical to pass 2.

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
| S2 | `scripts/hermeticity/adapters/bash.json` (`search_dirs`) | agent-writable, per branch (H1 interim exception Q-149 [2]) | trusted as gate config only within that interim exception |
| S3 | Diff text fed to `scripts/lite-review.py` | request-time, outside-party/branch text | UNTRUSTED toward tool/MCP sinks (prompt injection) |
| S4 | `.shellcheckrc` | code-constant per branch | trusted (lint config) |

The diff removes B3 entirely (the loop and every gate that bounded only it), widens B1's resolver by one directory, and rewrites the B2 rule text. No new runtime input path is introduced; the pass-3 delta is documentation only.

## Findings

#### 1. A top-level stub in any `test/skills/*.bash` would exempt unrelated suites that reference a same-basename path (carried, unchanged)

**Severity:** Informational
**Location:** `scripts/hermeticity/adapters/bash.json:30`; `scripts/hermeticity-lint:584-601`
**Boundary:** B1
**Move:** 11 (bypass enumeration)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
30:     "search_dirs": ["scripts", "scripts/lib", "hooks", "hooks/lib", "test", "test/lib", "test/skills"]
```
```
594:         # (2) basename, in the search dirs
595:         base = os.path.basename(tok)
596:         if not base:
597:             continue
598:         for d in cfg.get("search_dirs", []):
599:             for ext in exts:
600:                 cand = root / d / (base + ext)
601:                 if cand.is_file():
```
(excerpt ends inside `_resolve_basename_in_dirs`; the remainder appends `cand.resolve()` and returns `out`, no early return.)

Pass 2 executed this (a stub appended to `test/skills/runner-contract.bash` credited an unrelated suite that sourced a non-existent same-basename path). The resolver and `search_dirs` are unchanged since, so the result stands. No `test/skills/*.bash` holds a top-level stub at HEAD, so nothing is masked; it is a latent honest-slip hazard, and the lint is triage (`scripts/confine-tests.sh` is ground truth). The README now says each added dir "widens every suite's closure", which covers the reach half but not the stub-credit half.

**Recommendation:** None blocking. If the stub-credit region is ever tightened, credit a stub only from a file resolved by the literal (relative) rule.

#### 2. Two pre-existing "fallback" descriptions now contradict the branch's corrected wording in the same files

**Severity:** Informational
**Location:** `scripts/hermeticity/adapters/README.md:50-53`, `scripts/hermeticity/adapters/bash.json:24`, `scripts/hermeticity-lint:569-571`
**Boundary:** B1
**Move:** 2 (implicit assumption), building on fact-check p3 Claim 1 (Incorrect)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
50: - `resolve: "basename_in_dirs"` — resolves **relative to the referring file first** (what bats and the shell
51:   actually do: `load helpers` in `test/skills/foo.bats` means `test/skills/helpers.bash`), then falls back to
52:   the token's basename in `search_dirs` — the fallback exists because a source path is usually built from a
```

Pass 2's Finding 2 (README:69-70, bash.json:29) is fixed: those lines now say the lookup is additive for every reference. The older lines above, outside the diff, still say "fallback", so a maintainer reading the first description would still underestimate what a new `search_dirs` entry pulls into closures (Finding 1's mechanism). Doc-only; the gate over-approximates reach, the safe direction for spawn detection. Not re-reported as a new claim; cited from Stage 1.

**Recommendation:** Reword README:50-53, bash.json:24 and the lint docstring to "also" / "additively", matching README:69-71.

#### 3. `scripts/lite-review.py` lacks the `--strict-mcp-config` rung its own rule states; the gap is now named in CLAUDE.md but not filed on the roadmap (carried, pre-existing)

**Severity:** Informational
**Location:** `CLAUDE.md:10`; `scripts/lite-review.py:165-178` (`run_claude`, pre-existing, outside the diff)
**Boundary:** B2
**Move:** 1, 6
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
10: ... `--tools` does not remove account MCP connectors, `--strict-mcp-config` does (`scripts/lite-review.py` does not pass it yet); `--restricted --safe-mode` drop the user's settings and hooks. ...
```
```
170:                 "claude", "-p",
171:                 "--model", model,
172:                 "--output-format", "json",
173:                 "--system-prompt", SYSTEM_PROMPT,
174:                 "--tools", "",
175:                 "--no-session-persistence",
176:             ],
177:             input=prompt,
178:             cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery
```
(excerpt ends inside `run_claude`; the remainder parses `proc.stdout` as JSON and exits on decode failure.)

Diff text (S3) reaches a session with `--tools ""` but no `--strict-mcp-config`, so account MCP connectors remain reachable to an injection in the diff. Improvement since pass 2: the gap is now stated in CLAUDE.md, which every session loads, so it is no longer only in the research doc (`docs/working/research-2026-12-06-retire-self-improvement-removal.md:172`). It is still in no `docs/roadmap.md`, `questions.md` or `watching.md` entry on the branch (grep: no match), so nothing schedules the fix. Pre-existing and outside this unit; carried for synthesis, not a fix round.

**Recommendation:** At merge, add a roadmap Idea ("lite-review.py: add `--strict-mcp-config` after a live auth check").

## Untested bypass candidates

| Candidate | Why not tested |
|---|---|
| A spawn in a per-skill subdir `test/skills/<skill>/*.bash` reached only through a variable path | Pass 1 grepped these and found no spawn; not re-executed. `test/skills/<skill>` is not a search dir. |
| Pass 2's executed mutation candidates (anchor vacuity without `test/skills`; stub removal; same-basename credit) | Not re-executed this pass: the lint, `bash.json` `search_dirs` and `test/hermeticity-lint.bats` are unchanged since 30aa4603 (`git diff 30aa4603..36f4deee` touches only the `_search_dirs_comment` string). Results carried from pass 2. |

## Deletions (B3)

- `git diff --name-only --diff-filter=D d077d614...HEAD` lists 33 paths, all in the intended set (shared block lines 5-37).
- `git grep` for the deleted names over `install.sh`, `hooks`, `scripts`, `devcontainer-config`, `test`, `.shellcheckrc`, `CLAUDE.md` finds three comment lines only: `bash.json:24` (history of the 4d39475 incident), `skill-usage-report.sh:104`, `hermeticity-lint.bats:466`. No enforcement list, hook or gate references a deleted file.
- The only hook touched, `hooks/log-usage.sh`, changes one comment line.
- `.shellcheckrc`: SC1091 stays disabled (pre-existing); only its justification changed. Cleared.

## Endorsement Claims

- **Claim:** At HEAD the three real-tree hermeticity anchors pass, including the indirect one (`test/skills/generate-reports.bash spawns: claude` in the closure of `test/generate-reports.bats`).
  **Location:** `test/hermeticity-lint.bats:891-919`
  **Evidence:** executed
  **Verified:** `bats -f anchor test/hermeticity-lint.bats`: 3/3 ok; `hermeticity-lint --root . --lang bash` exit 0, "138 test file(s) checked, no unstubbed network spawns"; `--closure test/generate-reports.bats` prints that `spawns:` line.
  **Not verified:** the anchor's red path re-run at this commit (executed in pass 2 against unchanged code).
  **Legibility-target:** for-automated-gate
  **route: code-fact-check**
- **Claim:** The merged-report header contract test still asserts the `**Commit:**` and `**Replication:**` fields after its Gate 1h half was dropped.
  **Location:** `test/skills/code-review-factcheck-replication.bats` ("the merged-report header mandates the Commit and Replication fields")
  **Evidence:** executed
  **Verified:** `bats -f 'merged-report header'`: 1/1 ok.
  **Not verified:** whether any remaining reader parses those fields mechanically (none found by grep; the contract is now reviewer-facing).
  **Legibility-target:** for-orchestrator-synthesis
- **Claim:** No file under `install.sh`, `hooks/`, `scripts/`, `devcontainer-config/` or `test/` references a deleted path outside comments.
  **Location:** repo at 36f4deee
  **Evidence:** executed (`git grep -n`)
  **Verified:** three matches, each read as a comment.
  **Not verified:** the host-side installed payload under `/opt/claude-workflows` (updates at the next release).
  **Legibility-target:** for-orchestrator-synthesis

## Primitive sweep

Primitive: process exec (`claude -p`), engaged via the lint anchors and the CLAUDE.md rule.

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/skills/generate-reports.bash:286` (`--strict-mcp-config --restricted --safe-mode`, `--tools "$TOOLS_ARG"`) | S1 fixture prompts | flag set per CLAUDE.md:10; suite PATH-shim stub | cleared — unchanged by this diff, reached and stubbed per lint |
| `scripts/lite-review.py:170` `run_claude` | S3 diff text | `--tools ""`, empty cwd, prompt on stdin (argv-safe), no `--strict-mcp-config` | Finding 3 (carried, pre-existing) |
| `scripts/self-improvement.sh`, `scripts/lib/si-morning-summary.sh` | — | — | removed by this diff |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Basename lookup lets a `test/skills` top-level stub credit unrelated same-basename references (carried) | Informational | B1 | `bash.json:30`, `hermeticity-lint:584-601` | High |
| 2 | Older "fallback" wording contradicts the corrected additive wording in the same files | Informational | B1 | `README.md:50-53`, `bash.json:24` | High |
| 3 | lite-review.py lacks `--strict-mcp-config`; now named in CLAUDE.md, not on the roadmap (carried) | Informational | B2 | `CLAUDE.md:10`, `lite-review.py:165-178` | Medium |

## Status of earlier findings

- Pass 1 Medium (CLAUDE.md:10 omitted the MCP-connector and settings/hooks rungs): fixed in pass 2, still fixed.
- Pass 2 Finding 1 (stub credit via basename): unchanged, carried as Finding 1 here (Informational, latent).
- Pass 2 Finding 2 (README:69-70 / bash.json:29 said "only the fallback"): **fixed** at 36f4deee; the older sibling lines remain (Finding 2 here).
- Pass 2 Finding 3 (lite-review.py MCP gap only in the research doc): **partly addressed**; now stated in CLAUDE.md:10, still not on the roadmap.

## Overall Assessment

The change is a net reduction in attack surface: it deletes a self-merging loop with write-capable headless `claude -p` calls and the gate code that existed only to bound it, and no live enforcement path references the deleted files. The pass-3 delta is documentation only and fixes pass 2's doc finding. The hermeticity gate is green at HEAD with all three anchors passing (executed); its non-vacuity was shown by mutation in pass 2 against code that has not changed since. Everything remaining is Informational: a latent stub-credit widening, two pre-existing lines that still say "fallback", and the pre-existing lite-review.py MCP gap, which should get a roadmap Idea at merge. No findings at Medium or above within the code paths read and executed; the first endorsement claim is routed to code-fact-check for its verdict. From a security standpoint the branch is fit to merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A security review saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/security-review-2026-12-06-retire-si-removal-p3.md, structured per the security-reviewer skill, first line `Commit: 36f4deee`.
- Answered: yes
- Out of scope: hostile-branch bypasses of the lint (S1); the pre-existing variable-path-in-unlisted-dir blind spot
- Escalate: nothing
