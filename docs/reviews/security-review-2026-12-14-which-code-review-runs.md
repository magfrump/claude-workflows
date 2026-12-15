Commit: 02f2e135

# Security Review: research/which-code-review-runs

**Scope:** `git diff main...HEAD`, one new file: `docs/working/research-2026-12-15-which-code-review-runs.md` (109 lines). Focus: the probe script quoted at lines 28-54, which the doc recommends as a future recheck.
**Date:** 2026-12-14
**Based on:** `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-i1.md` (k=1); threat model H1 and S1 from `main:docs/constraints.md` as pasted in the brief.

> **Note on placement.** The orchestrator asked for `Commit: 02f2e135` as the first line, so it comes before the title. The skill would otherwise put the title first. The User-goal anchor is pinned upstream by the orchestrator's preamble.

## Trust Boundary Map

```
B1: [operator argv: OUTDIR ($1), MODE ($2)]       → [case allowlist on MODE; quoted expansion]   → [output file paths under OUTDIR]
B2: [script constants: calc.py, prompts, flags]   → [temp git repo + stdin + argv array]         → [headless `claude -p` process]
B3: [user config: ~/.claude/skills (node-owned symlink) → /opt/claude-workflows/skills (root-owned)] → [Claude Code skill registry] → [model context / reviewer logic]  (H1-relevant)
B4: [claude stdout/stderr (stream-JSON)]          → [shell redirect, no parsing]                 → [OUTDIR/*.jsonl, *.stderr, *.exit]
B5: [doc verdict and "For the dev cycle" guidance] → [dev-cycle reader]                         → [beliefs about which reviewer judges merges]
```

Input-source classification:

```
S1: $1 OUTDIR                         — request-time (operator) — trusted for content (the operator's own argument);
                                                                  path shape is unchecked (relative path fails, see F1)
S2: $2 MODE                           — request-time (operator) — UNTRUSTED for path construction until the case
                                                                  allowlist runs; used in paths only after it
S3: calc.py text, prompts, flag array — code-constant           — trusted (all sinks)
S4: ~/.claude/skills symlink target   — runtime-mutable (same uid can repoint the node-owned link) — trusted toward
                                                                  "which reviewer runs" only under S1 (hostile same-uid
                                                                  loop out of scope); the target dir is root-owned (deploy-time)
S5: claude stdout/stderr              — third-party output      — UNTRUSTED toward exec/parse; the script only writes it to files
S6: $TMPDIR, global git config        — environment             — trusted (operator's environment); TMPDIR unset here
                                                                  means mktemp falls back to /tmp
```

Everything that reaches the headless process (B2) is a code constant (S3). The only outside text is operator argv (S1, S2) and Claude Code's own output (S5), which the script never re-parses or executes. The one H1-relevant boundary is B3: the reviewer's logic comes from the root-owned `/opt` copy, but through a same-uid-writable symlink.

## Findings

#### F1: A relative OUTDIR makes every run write nothing, and the doc does not say OUTDIR must be absolute

**Severity:** Informational (reliability, not a security property)
**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:7`, `:32-34`, `:51-53`
**Boundary:** B1, B4
**Move:** 3 (error path)
**Confidence:** High (executed)
**Legibility-target:** a future dev-cycle agent rerunning the "cheap recheck" from line 108

Evidence: `OUT=$1; MODE=$2` … `cd "$T" || exit 1` … `cd repo || exit 1` … `> "$OUT/$MODE.jsonl" 2> "$OUT/$MODE.stderr"`. The script changes directory before it writes, so a relative OUTDIR resolves inside the fresh temp repo, where it does not exist. I ran the script with a PATH-shim `claude` stub (no network) and `out` as OUTDIR. Bash reported `out/typed.jsonl: No such file or directory` and returned rc=1. The stub was never invoked, and no `.exit` file was written anywhere. The reproduction line (`probe.sh OUTDIR typed|...`) does not say OUTDIR must be absolute. The failure is loud on stderr and fails closed: nothing runs and no quota is spent. So it cannot produce a false "harness wins" result. But an unattended recheck would come back empty.

**Recommendation:** Resolve OUTDIR before the `cd`, for example `OUT=$(cd "$1" && pwd) || exit 1`, or state "absolute OUTDIR" in the usage line.

#### F2: The script never removes its temp dir, and invalid modes leak one without recording where

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:26`, `:33`, `:49`, `:53`
**Boundary:** B2
**Move:** 8 (resource cleanup)
**Confidence:** High (executed)
**Legibility-target:** whoever reruns the probe from line 108

Evidence: line 26 says "The temp dirs were removed afterwards", but the script only records the path (`echo "tmp=$T" >> "$OUT/$MODE.exit"`). Removal was a manual step. Also, `T=$(mktemp -d)` runs before the `case`, so `*) echo "bad mode"; exit 2` leaves a temp dir behind and writes no `.exit` record pointing to it. My stub runs leaked 8 dirs: 4 valid modes, 3 bad modes, and 1 relative-OUT run. I removed them afterwards. The contents are constants only (S3): a two-line `calc.py` and a git repo. Nothing sensitive leaks. With `TMPDIR` unset, as in this container, the dirs land in bare `/tmp`, which the global tool rules ask agents to avoid.

**Recommendation:** Add `trap 'rm -rf -- "$T"' EXIT` after the `mktemp`, or move the `case` above the `mktemp`. Then change line 26 to say who removed the dirs.

#### F3: The verdict's scope omits project-scoped same-name commands, and the resolution chain runs through a same-uid-writable symlink

**Severity:** Informational: out of scope (constraints S1) for the hostile variant
**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`, `:85`, `:107-108`
**Boundary:** B3, B5
**Move:** 1 (trust boundaries), 5 (invert the model: what does the verdict *not* cover)
**Confidence:** Medium
**Legibility-target:** the dev cycle closing triage item A3; anyone reasoning about H1 for review gates

Evidence: line 11 says "every call path reaches the harness skill (`~/.claude/skills/code-review/SKILL.md`, which links to the root-owned `/opt/claude-workflows/skills/`)". Line 85 says "the probes ran from a temp dir outside this repo. That way the result does not depend on `$PWD` being claude-workflows." `ls -la` shows `~/.claude/skills -> /opt/claude-workflows/skills`, owned by `node:node`. The target is `dr-xr-xr-x root root`. The fact-check also flags the line-11 wording: the link is the skills dir, not SKILL.md.

There are two gaps relative to H1, under which a reviewer's logic must come from a copy the change cannot edit:
- **Project scope was not probed.** Live review passes run with the branch's worktree as cwd. The temp-dir probes contained no `.claude/skills/code-review` or `.claude/commands/code-review.md`, so they do not show what wins when a branch adds one. Only the TUI menu probe (line 62) ran in this worktree, which has no `.claude/` dir. That leaves the project-scope question open.
- **The link is same-uid writable.** Only a deliberately hostile same-uid loop would repoint it or plant a project-scoped skill to replace the reviewer. That is out of scope (constraints S1). An honest slip that creates exactly that file is implausible.

The security-relevant risk is in the reading. "Every call path reaches the harness skill" and "close A3" could later be cited as if project-scope precedence had been established for review gates. It was not.

**Recommendation:** Narrow line 11's claim to "from a cwd with no project-level `code-review` skill or command". Optionally add a note that project-scope precedence was not probed. Also fix the line-11 symlink description, as the fact-check noted.

#### F4: The typed and baseline runs use a non-empty cwd, and the Method section does not mention this departure from the least-access rule

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:26`, `:44`, `:48`
**Boundary:** B2
**Move:** 1 (least access)
**Confidence:** High (executed: stub printed `cwd=.../tmp.XXXX/repo` and ` M calc.py`)
**Legibility-target:** a reader checking the probe against the repo CLAUDE.md headless-call rule

Evidence: line 26 says "Each gets the fewest tools it needs: `--tools \"\"` for the typed and baseline runs". The repo rule says `--tools ""` *and an empty cwd* when no tools are needed. Here cwd is the temp git repo, whose git status Claude Code injects into context. The content is constant (S3) and no tool can act on it, so the exposure is nil. The non-empty cwd is plausibly deliberate, since it keeps the typed and baseline runs comparable for the token delta. The doc just does not say so.

**Recommendation:** Add a clause saying the cwd is a throwaway repo on purpose, or drop it for the typed and baseline runs if the token comparison does not need it.

## Untested bypass candidates

- **Skill-tool run reaching other tools through a forked skill.** In `skilltool` mode the model could call the Skill tool on a skill that runs as a forked agent (`context: fork`). I did not test whether a forked subagent inherits the `--tools "Skill"` restriction, because that needs a live `claude` run, which is out of bounds. A grep of `~/.claude/skills/*/SKILL.md` for `^(context|agent):` found no match, so no harness skill forks today.
- **Hooks in user settings.** The non-safe-mode runs load the owner's `~/.claude/settings.json` hooks (SessionStart, UserPromptSubmit), which execute with cwd set to the temp repo. That is the owner's own trusted code, not a bypass, but the doc's "nothing was written into `~/.claude/` by hand" does not cover hook side effects. Not tested.
- **`--max-budget-usd 1` under subscription auth.** I did not check that the cap is enforced under subscription (non-API-key) auth. The doc's reported costs ($0.06 to $0.51) stayed under it.

## Endorsement Claims

- **Claim:** MODE reaches a path only after the case allowlist accepts it. The three off-list values `"typed "`, `""` and `"../x"` each exit with `bad mode` and rc=2 before any output path is written.
  **Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:43-51`
  **Evidence:** executed
  **Verified:** I extracted the quoted script and ran it with a PATH-shim `claude` stub, `TMPDIR` set to scratch and each of the three values; none wrote under OUTDIR.
  **Not verified:** the temp dir is still created for those inputs (F2).

- **Claim:** For all four modes, every flag and the prompt reach `claude` as separate argv elements or as stdin. No value passes through a string that a shell re-parses, and `--tools ""` arrives as one empty argument.
  **Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:41-51`
  **Evidence:** executed
  **Verified:** the stub printed argv for `typed` (`argv[8]=<--tools> argv[9]=<>`, stdin `</code-review>`) and for `skilltool` (`argv[9]=<Skill>`). `--bare` was absent and `--strict-mcp-config` was present in every mode.
  **Not verified:** how the real `claude` 2.1.347 parses the variadic `--tools ""` (the doc reports its init events, which I did not re-read).
  **route: code-fact-check**

- **Claim:** Temp-dir creation and both `cd` steps abort the script on failure (`|| exit 1`), so a failed `mktemp` or `cd` cannot leave git or `claude` running in the caller's cwd.
  **Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:33-36`
  **Evidence:** read-static
  **Verified:** read lines 33-39; each of `mktemp`, `cd "$T"`, `git init`, `cd repo` and the commit carries `|| exit 1`.
  **Not verified:** the failure branches were not forced in execution (for example a read-only TMPDIR).

- **Claim:** Git config writes in the probe are repo-local.
  **Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:37`
  **Evidence:** read-static
  **Verified:** `git config user.email …; git config user.name probe` run after `cd repo` with no `--global`. The global and system git config here set no `core.hooksPath` or `commit.gpgsign` that could run hooks or hang the untimed `git commit`.
  **Not verified:** another host's global git config, where a signing prompt would hang `git commit`, which runs outside `timeout`.

## Primitive sweep

```
Primitive: process exec
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| research doc :33 `mktemp -d`             | S6 TMPDIR       | `|| exit 1`              | cleared; F2 (no cleanup) |
| research doc :35-39 `git init/config/add/commit` | S3 constants | `|| exit 1`, repo-local config | cleared |
| research doc :51 `timeout 300 claude "${args[@]}"` | S3 constants via argv array, prompt via stdin | `timeout 300`, `--max-budget-usd 1`, `--strict-mcp-config`, minimal `--tools` | cleared; F4 (cwd non-empty) |

Primitive: path construction (shell redirects)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| research doc :38, :40 `> calc.py`                 | S3 constant    | cwd is the temp repo           | cleared |
| research doc :51 `> "$OUT/$MODE.jsonl"`, `2> "$OUT/$MODE.stderr"` | S1, S2 | MODE allowlist; quoted | F1 (relative OUT) |
| research doc :52-53 `> / >> "$OUT/$MODE.exit"`    | S1, S2         | MODE allowlist; quoted         | F1 (relative OUT) |
```

Deserialization, eval, network fetch and HTML sinks: none in scope. The script writes the stream-JSON output and never parses it.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Relative OUTDIR makes runs write nothing; usage does not say it must be absolute | Informational | B1, B4 | `research…md:7,32-34,51-53` | High |
| 2 | Temp dir never removed by the script; invalid modes leak one unrecorded | Informational | B2 | `research…md:26,33,49,53` | High |
| 3 | Verdict omits project-scope precedence; resolution runs through a same-uid symlink (out of scope, constraints S1) | Informational | B3, B5 | `research…md:11,85,107-108` | Medium |
| 4 | Non-empty cwd for no-tool runs, not stated as a deliberate departure | Informational | B2 | `research…md:26,44,48` | High |

## Overall Assessment

The diff ships no executable code. The probe script it quotes is sound for its purpose. Every input to the headless process is a code constant. Operator argv is quoted, and MODE is allowlisted before use. The flags follow the repo's headless-call rules: no `--bare`, `--strict-mcp-config`, minimal `--tools`, `timeout`, a budget cap and judgment by the JSON envelope. Nothing it writes outside the temp dir goes anywhere except OUTDIR and Claude Code's own start-up bookkeeping, which the doc discloses. All four findings are Informational: two rerun-hygiene gaps (F1, F2) and two scoping clarifications (F3, F4). The most important is F3. The doc should narrow "every call path reaches the harness skill" to the cwd conditions actually probed, so closing A3 is not later read as settling project-scope precedence for review gates under H1. No findings within the code paths read; endorsement claims pending execution verification for the routed argv claim.

## Goal-Alignment Note

The goal is to review this branch before it lands. The review covers the whole diff: one doc, with its quoted script read in full (lines 28-54, no truncation). No finding blocks landing. F1 and F2 matter only if the dev cycle adopts the line-108 recheck. F3 is a one-sentence scope edit that keeps the A3 closure from being over-read. I ran no live `claude` calls; the executed evidence comes from a PATH-shim stub in the scratch dir, whose temp dirs I removed.
