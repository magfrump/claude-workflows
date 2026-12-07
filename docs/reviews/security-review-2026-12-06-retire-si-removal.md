Commit: 053c9a62

# Security Review — chore/retire-self-improvement (self-improvement loop removal)

**Scope:** branch diff `git diff d077d614...HEAD` (commits 9c392ac1, 053c9a62): 33 deleted files, 28 modified/added
**Date:** 2026-12-06
**Based on:** Stage-1 code-fact-check summary (k=1, 36 claims; `docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal.md`); threat model H1 and S1 from `docs/constraints.md` on main (the diff does not touch that file)

## Trust Boundary Map

```
B1: [test suite text (bats)]             → [hermeticity-lint closure + stub scan (bash.json search_dirs)] → [gate verdict: "no unstubbed network spawn"]
B2: [diff / prompt text, may hold outside-party text] → [headless `claude -p` flags (CLAUDE.md:10 rule)] → [model with tools, MCP connectors, egress, writes]
B3 (removed): [loop branch under review]  → [Gate 1h / si-*.sh gates in self-improvement.sh]               → [merge to main]
B4: [repo tree under lint]                → [.shellcheckrc SC1091 suppression]                             → [health-check shellcheck gate]
```

Input-source classification:

```
S1: bats suite text + test-tree helpers   — agent-writable (branch)  — UNTRUSTED as a stub claim toward the hermeticity gate
                                                                       (an honest slip, e.g. a forgotten PATH shim, is the threat; S1 excludes a hostile loop)
S2: scripts/hermeticity/adapters/bash.json — agent-writable (branch) — gate logic sourced from the change itself; allowed by
                                                                       H1's interim exception (Q-149 [2]: health check runs the change's scripts/ and test/)
S3: diff text fed to lite-review.py / fixture text fed to generate-reports.bash — request-time — UNTRUSTED toward tool-use/egress/write sinks
                                                                       (outside parties' text can be in a diff)
S4: CLAUDE.md headless rule                — code-constant guidance  — trusted as instruction; its completeness is what is reviewed
```

What crosses: the diff changes B1 (the lint's closure grows by one search dir), rewrites the guidance governing B2, removes B3 together with the only code it guarded (the loop itself), and rewords the comment on B4 without changing its behaviour. No new runtime input path is added; the branch is net subtraction.

## Findings

#### 1. The reworded headless least-access rule omits account MCP connectors (and settings/hooks), and names an exemplar that lacks that rung

**Severity:** Medium
**Location:** `CLAUDE.md:10`; exemplar `scripts/lite-review.py:168-180` (pre-existing, not in the diff)
**Boundary:** B2
**Move:** 1 (trace trust boundaries), 5 (invert the access model: what does the ladder not cover?)
**Confidence:** Low (depends on which connectors the account has and whether user permission settings pre-approve them in a headless run)
**Legibility-target:** for-author

The new rule defines least access only in terms of `--tools`, `--allowedTools`, `--permission-mode`, `--add-dir` and cwd. The repo's own runner records that account MCP connectors (Claude Docs create/update/delete) appeared in every headless run *even under `--tools ""`* until `--strict-mcp-config` was added, and that user settings and hooks load unless `--restricted`/`--safe-mode` are passed. A new headless call written to the rule's lowest rung (`--tools ""` plus an empty cwd) therefore can still carry connector tools that write to or send data to outside services, under the user's own permission rules, while its prompt holds untrusted diff text (S3). `scripts/lite-review.py`, which the rule names as its exemplar, has exactly that shape. So an injection that starts in outside text could reach a connector write or egress path; this is the "outside parties' text" chain S1 keeps in scope. The old rule had no such rung either, so this is not a regression, but the new rule states itself as the complete least-access ladder ("A missing flag fails silently"). Separately (fact-check, mostly accurate): the ladder has no rung for a Bash-visible-but-denied runner (`--disallowedTools 'Bash(**)'`, generate-reports' deny-record mode), and `Bash` is not named as a write tool.

**Evidence:**
```
CLAUDE.md:10: - A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) never passes `--bare`, which drops subscription auth, and gets the least access it needs: `--tools ""` and an empty cwd when it needs no tools; a `--tools` list with no write tool, in a temp directory, when it only reads; `--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable. `--allowedTools` grants count too, and a web tool is network egress. ...
test/skills/generate-reports.bash:81: #   --strict-mcp-config no account MCP connectors (Claude Docs create/update/
test/skills/generate-reports.bash:82: #                       delete leaked into every run without it, even under
test/skills/generate-reports.bash:83: #                       --tools ""; not --bare, which breaks subscription auth,
scripts/lite-review.py:170:                 "claude", "-p",
scripts/lite-review.py:174:                 "--tools", "",
scripts/lite-review.py:175:                 "--no-session-persistence",
```

**Recommendation:** Add a rung to `CLAUDE.md:10` (one clause): every headless call passes `--strict-mcp-config` (MCP connectors are tools `--tools` does not remove), and `--restricted --safe-mode` where user settings, hooks and plugins should not apply; name Bash as a write tool unless it is denied. File a follow-up to add `--strict-mcp-config` to `scripts/lite-review.py` (outside this diff; it would need its own live check that subscription auth still works).

#### 2. Widening search_dirs also widens the stub-credit region: a test/skills script that a suite only runs (not sources) has its top-level code counted as a stub

**Severity:** Informational
**Location:** `scripts/hermeticity/adapters/bash.json:30`; mechanism in `scripts/hermeticity-lint:750-778` (`_running_text`, unchanged)
**Boundary:** B1
**Move:** 11 (enumerate bypasses), 12 (sweep)
**Confidence:** High (mechanism); no instance today
**Legibility-target:** for-orchestrator-synthesis

Resolution is additive (every match in every search dir is appended, not first match), so the new dir can only grow a closure, which is fail-closed for spawn detection. But `_running_text` credits the top-level code of every test-tree closure member as "helper code that runs on load", including a script the suite only executes as a subprocess (the `GEN=".../generate-reports.bash"` shape this change exists to follow). A future `test/skills/*.bash` with a top-level `PATH=...:$PATH` plus a `bin/claude` file write would mark as stubbed any suite whose variable-built path merely resolves to it. Today no `test/skills/*.bash` has such a line (checked: the only `PATH=` hits are `REPORT_PATH=` assignments, which do not match the rule `PATH=\S*:\$PATH`). This was already true for `test/` and `test/lib`; the change extends it to one more directory. It is an honest-slip hazard, not an exploit, and the reach this change adds is worth more than that.

**Evidence:**
```
scripts/hermeticity/adapters/bash.json:30:    "search_dirs": ["scripts", "scripts/lib", "hooks", "hooks/lib", "test", "test/lib", "test/skills"]
scripts/hermeticity-lint:752:    dirs = [Path(d).parts for d in adapter.spec.get("stub_scan_dirs", [])]
scripts/hermeticity-lint:763:        top, fns = _split_functions(text)
scripts/hermeticity-lint:764:        parts.append(top)  # top-level helper code runs on load
```

**Recommendation:** No change needed for this merge. If the lint is touched again, credit top-level stub text only from members reached by a `load`/`source`/`.` directive, not from scripts reached by assignment or command position.

## Untested bypass candidates

None left untested. Candidates enumerated for the modified guardrail (hermeticity-lint bash adapter), each traced or executed:

| # | Candidate | How dispatched | Outcome |
|---|---|---|---|
| 1 | The new dir shadows an earlier match and drops a spawning file from a closure | Read `_resolve_basename_in_dirs` (lint:561-601) | Resolution appends every match; no shadowing. Executed: per-suite `--closure` for all bats files, old vs new adapter; every difference is an addition (66× runner-contract.bash, 2× generate-reports.bash, 2× malformed-transcripts.bash) |
| 2 | A newly reached test/skills file supplies a stub that masks a real spawn | grep of the newly reached files and all `test/skills/*.bash` for the stub rule | No match (finding 2 records the latent hazard) |
| 3 | Anchor stays green when the indirect reach is lost (vacuous anchor) | Executed: tree copy with `test/generate-reports.bats`'s `PATH=` shim line removed | New adapter: lint exits 1, "test/generate-reports.bats: can spawn `claude` (via test/skills/generate-reports.bash)". Old adapter: exits 0, so the old adapter was blind there and the change closes that gap |
| 4 | A spawn in a per-skill subdir (`test/skills/<skill>/*.bash`, sourced via `$RUNNER_FILE`) that no search dir reaches | grep for network-binary command positions in `test/skills/*/*.bash` | One hit, `code-fact-check/expected-verdicts.bash:42`, a string inside a comment/value (`depends on gh availability`), not a spawn |

## Endorsement Claims

- **Claim:** With `test/skills` in search_dirs, removing the PATH shim from `test/generate-reports.bats` turns the whole-tree bash lint red; without it the lint stays green.
  **Location:** `scripts/hermeticity/adapters/bash.json:30`, `test/generate-reports.bats:41`
  **Evidence:** executed
  **Verified:** ran `scripts/hermeticity-lint --root <copy> --lang bash` against a scratch copy of test/, scripts/, hooks/ with that line replaced by `:`, once with the branch adapter (exit 1, one violation) and once with the adapter minus `test/skills` (exit 0).
  **Not verified:** the same mutation for `test/generate-reports-web-grant.bats`, which gained the same reach in the closure diff but whose stub was not removed in a probe.
  **Legibility-target:** for-automated-gate
  **route: code-fact-check**

- **Claim:** The search-dir addition only adds closure members; across every tracked bats file, no closure member present under the old adapter is absent under the new one.
  **Location:** `scripts/hermeticity-lint:561-601`
  **Evidence:** executed
  **Verified:** `--closure` run for each tracked `test/**/*.bats` under both adapters; all diffs are `>` additions only.
  **Not verified:** the python adapter (unchanged, not run).
  **Legibility-target:** for-orchestrator-synthesis

- **Claim:** Anchor "the closure of generate-reports.bats reaches generate-reports.bash" depends on `test/skills` being in search_dirs.
  **Location:** `test/hermeticity-lint.bats:897-904`
  **Evidence:** executed
  **Verified:** old-adapter closure of `test/generate-reports.bats` lacks the line `test/skills/generate-reports.bash  spawns: claude`; the new one has it. The Stage-1 fact-check reports the same.
  **Not verified:** the bats test itself was not run in this review (the commit message reports the health check passing).
  **Legibility-target:** for-author

- **Claim:** No remaining gate, hook, enforcement list or health check references the deleted scripts.
  **Location:** `hooks/`, `devcontainer-config/`, `scripts/health-check.sh`, `scripts/build-loop.sh`, `scripts/dev-cycle.sh`, `scripts/confine-tests.sh`, `scripts/lib/`
  **Evidence:** executed
  **Verified:** `git grep` for the deleted file names and `claude_headless_flags` / `check_feature_integration` over those paths; only history comments remain (`hooks/guard-trusted-writes.py:262`, `scripts/health-check.sh:60,482`). The `claude_headless_flags` hits in `docs/constraints.md:13` and `test/scripts/board.bats:231` are "must print nothing" greps, which the deletion keeps satisfied. Every deleted test sourced only deleted code (plus the kept helper `scripts/lib/log-format.sh`).
  **Not verified:** callers outside this repo (other projects or host scripts invoking `scripts/self-improvement.sh` by path).
  **Legibility-target:** for-orchestrator-synthesis

- **Claim:** The `.shellcheckrc` change alters the comment only; `disable=SC1091` is unchanged, so the shellcheck gate's behaviour is unchanged.
  **Location:** `.shellcheckrc:7-14`
  **Evidence:** read-static
  **Verified:** the diff hunk touches comment lines only. The fact-check marks the comment's "a path that has moved" reason as inaccurate (a cwd-resolution cause); that is a documentation defect, not a security change.
  **Not verified:** whether a narrower per-file `# shellcheck disable=SC1091` could replace the global one now that the loop's reason is gone (a hardening option, not a finding).
  **Legibility-target:** for-author

- **Claim:** Health check 10 was a soft warning with no gate effect, and its removal drops no failing condition.
  **Location:** `scripts/health-check.sh` (deleted `check_feature_integration`, d077d614 lines 721-798)
  **Evidence:** read-static
  **Verified:** the deleted function calls only `pass`/`warn`/`bold`, never `fail`; its only test (`test/scripts/health-check.bats` "gate 10") is removed with it.
  **Not verified:** whether any dev-cycle step parsed the "Feature integration: N/M" line from health-check output (grep of scripts/ skills/ workflows/ for "Feature integration" found nothing).
  **Legibility-target:** for-orchestrator-synthesis

## Primitive sweep

Primitive: process exec of a network binary (`claude -p`), engaged by finding 1 and the lint anchors.

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lite-review.py:168-180` | S3 diff text (stdin) | `--tools ""`, empty temp cwd, `--system-prompt`; no `--strict-mcp-config`/`--restricted`/`--safe-mode` | Finding 1 (pre-existing gap; the diff names it as the exemplar) |
| `test/skills/generate-reports.bash:285-289` | S3 fixture text (stdin) | `--restricted --safe-mode --strict-mcp-config`, `--tools` list from runner, web grant only by name, temp dir | cleared — has every rung the rule lacks |
| `scripts/self-improvement.sh` (all `claude -p` sites) | — | — | removed by this diff |
| `scripts/lib/si-morning-summary.sh` (claude call) | — | — | removed by this diff |

No other `claude -p` call site exists in `scripts/` (git grep over `scripts/*.py`, `scripts/*.sh`).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Headless least-access rule omits MCP connectors (`--strict-mcp-config`) and settings/hooks; its exemplar lite-review.py lacks that rung | Medium | B2 | `CLAUDE.md:10` (+ `scripts/lite-review.py:168-180`, pre-existing) | Low |
| 2 | test/skills in search_dirs extends the stub-credit region to scripts a suite only runs | Informational | B1 | `scripts/hermeticity/adapters/bash.json:30` | High |

## Overall Assessment

The branch is a net security improvement: it deletes ~10,700 lines of gate code together with the only thing that code guarded (the self-improvement loop's merges), and leaves nothing relying on them. The hermeticity change both keeps the anchors non-vacuous and closes a blind spot the old adapter had: executed probes show the old adapter missed an unstubbed `claude` reach from `test/generate-reports.bats`, and the new one catches it, and the new dir can only add closure members, so it cannot hide a spawn elsewhere. The one thing worth addressing is guidance, not code: the reworded headless rule in `CLAUDE.md:10` presents a least-access ladder without the MCP-connector rung (`--strict-mcp-config`) that the repo's own runner documents as necessary, and it names `lite-review.py`, which lacks that rung, as its exemplar. A one-clause addition to the rule fixes it in place. Adding the flag to lite-review.py is a separate follow-up. The executed endorsement claims are verified; the read-static claims are scoped to the paths read and still await execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/security-review-2026-12-06-retire-si-removal.md, structured per the security-reviewer skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: adding `--strict-mcp-config` to `scripts/lite-review.py` (pre-existing code outside the diff); `confine-tests.sh` ground-truth run (cannot run in this container, per the commit message)
- Escalate: nothing
