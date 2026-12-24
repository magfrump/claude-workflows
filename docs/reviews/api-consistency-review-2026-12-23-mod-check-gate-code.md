Commit: 68b55621

# API Consistency Review: feat/mod-check-gate-code (pass 3, confirming)

**Scope:** `git diff main...HEAD` at 68b55621, in `/workspace/.worktrees/wt-2026-12-23-mod-check-gate-code`
**Date:** 2026-12-23
**Based on:** the merged fact-check summary in `shared3/block-2.md` (three replicates; no Incorrect, no Stale)

**Result: no Breaking, Inconsistent or Minor findings. Two Informational findings; neither needs a change before landing.**

### Baseline Conventions

- **Gate-code list.** `GATE_CODE` in `scripts/lib/dev-cycle-read.sh:1065` is the source. Copies:
  - the PATHS line (`skills/dev-cycle/SKILL.md:306`), the paste and its count (`:326`), and the heading rule (`:932`), all pinned by `test/scripts/build-loop-orchestrator.bats`
  - the prose in the `scripts/build-loop.sh:574-577` header and the lib comment above the variable, both kept by hand
- **Pattern shape.** Single scripts are end-anchored alternatives, listed alphabetically. Directories are open prefixes.
- **Hook contract.** `enforcement` files need `Live-verified:` and `host_tools` files need `Host-tool-tested:`. Each set is judged on its own, and a change to comments or blank lines only is exempt. Exit 2 blocks.
- **Scan contract.** `scripts/live-verify-trailer-scan.sh` reads the hook's two pattern lines, one set line each.
- **Prior art.** Decision-log rows 71 and 95 record earlier list changes the same way row 96 does.

### Name-Pattern Audit

The diff adds no command, flag, exit code, trailer or variable. It adds one existing path to two lists.

| New entry | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `cc-mod-check` in `GATE_CODE` | pattern alternative | `build-loop`, `d6`, `dev-cycle` | `scripts/lib/dev-cycle-read.sh:1065` | Consistent: alphabetical, end-anchored |
| `^scripts/cc-mod-check\.sh$` in `enforcement` | pattern alternative | `install\.sh$`, `cc-isolated\.sh` | `hooks/live-verify-gate.sh:118` | Consistent: anchored as `install.sh` is |
| `scripts/cc-mod-check.sh` in PATHS | path list entry | `scripts/build-loop.sh`, `scripts/d6.sh` | `skills/dev-cycle/SKILL.md:306` | Consistent: same position as in the pattern |

### Findings

#### 1. The hook's refusal text gives a kernel reason that does not fit the mod check

**Severity:** Informational
**Location:** `hooks/live-verify-gate.sh:222` and `:232`
**Move:** #4, error consistency
**Confidence:** High on the text, Low that it misleads anyone
**Legibility-target:** for-author

**Evidence:**
```
      echo "BLOCKED: this commit changes the cc-isolated boundary but says nothing about live verification."
      echo "bats and shellcheck cannot see a kernel; only a container built from this config can"
```

A commit that changes only `scripts/cc-mod-check.sh` now gets this message. The instruction is correct: `--probe-only` runs the script. The stated reason is about the firewall. What bats cannot see for this script is the real Claude Code, because its suite uses a stub. The file list and the remedy in the message are both right, so the author still knows what to do.

**Recommendation:** None for this branch. At the next hook edit, "cannot see a kernel or the real Claude Code" would cover both. This fits the deferred row on restating what the hook gates.

#### 2. The rule's new example caller does not use an empty working directory

**Severity:** Informational
**Location:** `CLAUDE.md:10`, against `scripts/cc-mod-check.sh` (last line of `setup()`, and the `run -p hi` call)
**Move:** #3, consumer contract
**Confidence:** High on the fact, Low on impact
**Legibility-target:** for-author

**Evidence:**
- `CLAUDE.md:10`: ``gets the least access it needs: `--tools ""` and an empty cwd when it needs no tools``
- `scripts/cc-mod-check.sh`: `cd "$T/proj" || return 1`
- `scripts/cc-mod-check.sh`: `run -p hi --tools "" --strict-mcp-config --plugin-dir "$T/flag" --settings "$T/on.json" --debug-file "$T/debug.log"`

The rule lists this script among its live callers, and the script meets the no-`--bare` and `--tools ""` clauses. Its working directory is a throwaway project holding a planted mod, because loading that mod is what it tests. The line says "live ones", not "models to copy", so it stays true. The fact-check already limited its verdict to the caller list.

**Recommendation:** No change.

### What Looks Good

- **All gate-code copies agree:** the lib pattern, PATHS, the heading rule, the test literal, the `build-loop.sh` header and the lib comment. The paste's two `12`s, "twelve checks" and "PATHS' nine" match 9 paths + 3.
- **Trailer choice fits the contract.** `probe_mods` runs the script in the container on `--probe-only`, and `finish_probe` records the receipt only after it passes.
- **Every statement of what the hook gates now fits.** I searched the tree outside `docs/reviews/`, `docs/working/` and `archive/`, and found nothing left behind:
  - README, both guides and code-review's mechanic 7 name the script.
  - `workflows/research-plan-implement.md:235` and the scan's header refer to the hook's patterns, so they need no edit.
  - `docs/dev-cycle.md` and `docs/constraints.md` name the concept or the variable, not the values.
- **Earlier fixes hold:** the README exemption and five host tools, the "like most of" wording, the setup guide's unit-test step, and the `judge()` trailer sentence.
- **Backward compatible:** no exit code, flag or output format changed.

**Tests run, all passing:**
- `test/hooks/live-verify-gate.bats` and `test/scripts/live-verify-trailer-scan.bats`, in full
- the 10 orchestrator cases matching image-lag, paste, heading or `GATE_CODE`
- the 9 floor cases in `build-loop-check.bats`
- the `merge-gate-` heading case in `build-loop-merge.bats`

I did not run the full suite.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Refusal text gives a kernel reason for the mod check | Informational | `hooks/live-verify-gate.sh:222`, `:232` | High (text), Low (impact) |
| 2 | New example caller has a non-empty working directory by design | Informational | `CLAUDE.md:10` | High (fact), Low (impact) |

### Overall Assessment

The change matches the repo's conventions for both lists, and every contract copy I found agrees. The effect on consumers is the intended one: a change to the script now needs a `merge-gate-` entry and, unless it is comment-only, a `Live-verified:` trailer. From the consistency side, the branch is clean to land.

### Goal-Alignment Note

- **Success criterion restated:** a complete critique in the api-consistency-reviewer structure, returned as the final message, covering the `GATE_CODE` copies, the trailer contract, the release paste and the docs that state them.
- **Answered:** yes. All four contracts were checked against the code, with a search for text left behind and the relevant tests run.
- **Out of scope:** the settled override-log items (none re-filed; I found no new evidence), what the check itself does, and the real `devcontainer exec` run owed to the owner (watch Q-511).
- **Escalate:** nothing. For your information, the worktree has four uncommitted modified files, the merged and r1 to r3 `docs/reviews/code-fact-check-report*-2026-12-23-mod-check-gate-code.md`. They were already modified when I first checked, before my test runs. I wrote nothing in the worktree.
