# Security Review — docs/size-cap-excludes-generated-output (pass 2, iteration 1 fix commit)

**Scope:** `git diff a1d52f7a..HEAD` (fix commit dcbac065), excluding the pass-1 records under `docs/reviews/`; commit a1d52f7a is context only
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report-2026-12-01-size-cap-pass2.md` (11 Verified, 1 Mostly Accurate); pass-1 record `docs/reviews/security-review-2026-12-01-size-cap-pass1.md`
Commit: dcbac0651323f62837a43f2c4b7c6167669aeab2

Threat model: `docs/constraints.md` on main, as pasted in the brief (H1; S1: gates defend against honest slips by a same-uid loop, not a hostile one).

## Trust Boundary Map

```
B1: [caller's environment: inherited GIT_* vars, global/system git config,
     XDG_CONFIG_HOME git ignore/attributes, GIT_TEMPLATE_DIR]
        → [test/pr-prep-size-gate.bats setup(): unset local-env-vars,
           GIT_CONFIG_GLOBAL=/dev/null, GIT_CONFIG_NOSYSTEM=1]        → [scratch repo the doc's count line runs in]
B2: [workflows/pr-prep.md step 1a count line, chosen via WORKFLOW_DIR (moved: now env-overridable)]
        → [grep -F, exactly-one-line check, written to count.sh]   → [bash -- count.sh, cwd = scratch repo]
B3: [unit's changed paths (agent-written)]
        → [step 1a pathspec: exclude docs/, runs/, test/skills/*/output/**] → [size-cap count the loop acts on]
```

| Label | Source | Mutability | Trust (per sink class) |
|---|---|---|---|
| S1 | Caller's git environment (env vars, global/XDG config, ignore, attributes, template dir) | request-time (per run) | Same uid as the test, so trusted for exec (it is the caller's own code); UNTRUSTED as an input to the test's *verdict* (an assertion must not take its answer from it) |
| S2 | `WORKFLOW_DIR` env var | request-time | Trusted for exec at the caller's own trust (whoever sets it already runs the suite); same convention as `test/pivot-consistency.bats:19`, `test/workflow-required-sections.bats:15` |
| S3 | `workflows/pr-prep.md` text (branch copy) | agent-writable | Exec'd by the test; covered by the Q-149 [2] interim exception (health check runs the change's own `test/`), hostile edits out of scope (S1) |
| S4 | Unit's changed paths | agent-writable | Input to the count; a hostile placement under `runs/` is out of scope (S1) |

The fix commit adds one boundary-shaping change: B1's shield (new `unset`/config pins) and B2's doc path becoming env-overridable. Its doc edits (B3) reword the exclusion rule but leave the pathspec byte-identical. No new trust boundary carries data into a privileged context; the residual question is whether B1's shield does what its comment says.

## Findings

#### 1. The test's git shield leaves out the XDG ignore/attributes files and the template dir, so a caller's honest global ignore lets a removed exclusion pass

**Severity:** Low
**Location:** `test/pr-prep-size-gate.bats:12-16`
**Boundary:** B1
**Move:** 11 (enumerate bypasses for every guardrail), 2 (implicit sanitization assumption)
**Confidence:** High (executed)
**Legibility-target:** the setup() comment at `test/pr-prep-size-gate.bats:12-13`, which reads as a complete shield

Evidence (verbatim):
```
  # Shield the scratch repo from the caller's git: an inherited GIT_DIR (a run
  # from a git hook) or a global config would otherwise reach it.
  # shellcheck disable=SC2046  # word splitting is wanted: one name per line
  unset $(git rev-parse --local-env-vars)
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
```

`GIT_CONFIG_GLOBAL=/dev/null` blocks the global config file, but git still reads the global ignore and attributes files from `$XDG_CONFIG_HOME/git/` (they are not config), and `git init` still copies `GIT_TEMPLATE_DIR`'s hooks. The repo already has the complete pattern, with exactly these lines and their reasons: `test/hooks/hermetic-git.bash:39-41` adds `GIT_ATTR_NOSYSTEM=1`, `XDG_CONFIG_HOME="$empty"` and `GIT_TEMPLATE_DIR="$empty"`. Executed probes (scratch dir, `timeout`):
- Doc mutated to drop `':(top,exclude)runs/'` (via `WORKFLOW_DIR`): clean env fails case 2, as intended. Same mutant with a caller `XDG_CONFIG_HOME/git/ignore` holding `runs/`: **all 3 cases pass** (`git add -A` never adds the `runs/` fixture, so the dropped exclusion is invisible).
- Unmutated doc with a caller global attributes `*.sh -diff`: cases 2 and 3 fail (a false failure).
- Inherited `GIT_TEMPLATE_DIR` with a `pre-commit` hook: the hook ran 5 times inside the scratch repos.
- Inherited `GIT_DIR` pointing at another repo: that repo stayed untouched (the fix works for the case it names; agrees with fact-check).

No confidentiality or integrity property is broken: the template hooks are the caller's own code at the caller's trust, and the size cap is a review-size control rather than a security boundary (pass-1 reasoning). The effect is that the pin's verdict partly comes from the caller's environment, which is the thing the fix set out to stop, and in one honest configuration (a global ignore of a common name such as `runs/`) it false-passes the mutation the test exists to catch. Low, not Informational, because the mechanism is concrete and reachable by an honest environment; not Medium, because no security property is at stake.

**Recommendation:** Add `GIT_ATTR_NOSYSTEM=1` and point `XDG_CONFIG_HOME` and `GIT_TEMPLATE_DIR` at an empty dir under `$BATS_TEST_TMPDIR`, matching `test/hooks/hermetic-git.bash`, or load a shared helper from `test/lib/` so the third copy does not drift again. Narrow the comment to what is shielded.

#### 2. Step 1a's new `runs/` wording still does not say the excluded code includes host-run scripts and probes

**Severity:** Informational
**Location:** `workflows/pr-prep.md:86`
**Boundary:** B3
**Move:** 1 (trust boundaries), follow-up of pass-1 Finding 1
**Confidence:** High
**Legibility-target:** the `runs/` parenthetical in step 1a

Evidence (verbatim):
```
and `runs/` (review-arm and cross-model run data, with the harness scripts and corpus fixtures of those runs, which review still reads but the count leaves out)
```

The fix removes "small" and states that review still reads the excluded code, which answers most of pass-1 Finding 1. Two gaps remain: fact-check Claim 8 shows `runs/` also holds review probes (`.mjs`, 274 lines) and merge tooling (`fc_*.py`, 118 lines) the phrase under-names, and pass-1 noted some of these scripts run on the host (`runs/review-arms/e7-fable-3x/run-host.sh`). A reader can still take `runs/` as inert record data when choosing where new host-run code lives. No mechanism breaks a property; a hostile placement is out of scope (constraints S1).

**Recommendation:** Take fact-check Claim 8's wording ("the harness scripts, probes and corpus fixtures of those runs"), optionally noting that some run on the host.

## Untested bypass candidates

Guardrail: the test's B1 shield (move 11). Candidates tested are in Finding 1 (XDG ignore, XDG attributes, `GIT_TEMPLATE_DIR`, inherited `GIT_DIR`). Not tested:

| Input | Why not tested |
|---|---|
| `GIT_EXEC_PATH` / a `git` earlier on `PATH` | Replaces git itself; the caller controls the binary, so no test-level shield applies |
| `GIT_EXTERNAL_DIFF` | `--numstat` does not use an external diff driver; `test/hooks/hermetic-git.bash:26-28` reasons the same way |
| System gitattributes (`/etc/gitattributes`, no `GIT_ATTR_NOSYSTEM`) | Root-owned in this image; same effect class as the XDG attributes probe |

Guardrail: step 1a's pathspec (B3) is byte-identical to pass 1; its bypass candidates were dispositioned there (pass-1 record, Untested bypass candidates and Finding 2).

## Endorsement Claims

- **Claim:** The new `unset $(git rev-parse --local-env-vars)` keeps an inherited `GIT_DIR` from receiving the scratch repo's commits.
  **Location:** `test/pr-prep-size-gate.bats:15`
  **Evidence:** executed
  **Verified:** ran the suite with `GIT_DIR` set to a fresh scratch repo; all 3 cases passed and that repo still had no commits.
  **Not verified:** an inherited `GIT_INDEX_FILE` or `GIT_OBJECT_DIRECTORY` alone (same unset list, not probed separately).

- **Claim:** The fix commit leaves step 1a's count command unchanged; only the prose before it changed.
  **Location:** `workflows/pr-prep.md:86-91`
  **Evidence:** read-static
  **Verified:** the `git diff a1d52f7a..HEAD -- workflows/pr-prep.md` hunk touches line 86 only; line 91 (the pathspec) is outside it.
  **Not verified:** other quoters of the command outside `workflows/` in this commit (the chat-synthesis hunk removes a restatement and adds none).

- **Claim:** The `WORKFLOW_DIR` override follows the existing suite convention and adds no exec source beyond what the caller already controls.
  **Location:** `test/pr-prep-size-gate.bats:17-18`
  **Evidence:** read-static
  **Verified:** same `${WORKFLOW_DIR:-$BATS_TEST_DIRNAME/../workflows}` form at `test/pivot-consistency.bats:19` and `test/workflow-required-sections.bats:15`.
  **Not verified:** whether `scripts/run-tests.sh` or the health check ever sets `WORKFLOW_DIR` (not grepped).

## Primitive sweep

Primitive: process exec of doc-sourced text
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/pr-prep-size-gate.bats:41-42` `bash -- count.sh` | S3 via S2 | `grep -F` exactly-one-line check (`:21-23`); argv form, no `-c`; cwd = scratch repo | cleared: unchanged from pass 1 except the doc path is now S2-overridable, which is the caller's own trust |

Primitive: process exec via git hooks
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/pr-prep-size-gate.bats:27,30` `git init`, `git commit` (and the per-test commits at `:63`, `:74`) | S1 `GIT_TEMPLATE_DIR` | none | Finding 1 (verdict integrity, not privilege: the hooks are the caller's own code) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Git shield misses XDG ignore/attributes and template dir; a caller's global `runs/` ignore false-passes a dropped exclusion | Low | B1 | `test/pr-prep-size-gate.bats:12-16` | High |
| 2 | `runs/` wording still under-names probes, tooling and host-run scripts | Informational | B3 | `workflows/pr-prep.md:86` | High |

## Overall Assessment

The fix commit adds no new trust boundary and leaves the size-cap pathspec unchanged. Its test hardening works for the cases it names (inherited `GIT_DIR`, global config), but it is a narrower copy of the repo's existing `test/hooks/hermetic-git.bash` pin, and the gap is executable: an honest caller with a global git ignore of `runs/` makes the mutation check pass when the `runs/` exclusion is removed. Both findings can be fixed in place in a few lines. The most important one is Finding 1: copy the three missing pins (or share the helper). No findings above Low within the code paths read. The executed claim stands; the two read-static claims are scoped with their Not-verified hops named.

## Goal-Alignment Note

**User goal:** review branch docs/size-cap-excludes-generated-output before it merges.
**Alignment:** The fix commit does what iteration 1 set out to do. The step 1a wording now matches what `runs/` holds, chat-synthesis rule 2 no longer restates the list, and the test pins locale, `WORKFLOW_DIR` and the nested-glob case. Finding 1 is the one place where a fix falls short of its own stated aim (keeping the caller's git out of the test). Prior art in the repo closes the gap. Nothing here weakens a security boundary or touches the H1 constraint.
