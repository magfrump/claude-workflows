# Security Review — research/remembered-go-ahead-probe

**Scope:** `git diff main...HEAD` (one new file: `docs/working/research-2026-12-15-remembered-go-ahead-probe.md`), plus probe evidence in the session scratchpad
**Date:** 2026-12-14
**Based on:** loop-pass code-fact-check (k=1) results supplied in the review brief
Commit: b0a2db01

## Trust Boundary Map

```
B1: [probe argv $1 (case_id)]          → [mktemp template, then `case` check at L160-165] → [temp path, settings JSON, prompt]
B2: [auto memory file (agent-written)] → [auto memory loader (autoMemoryDirectory)]       → [model's commit/push decision]
B3: [child `claude -p` tool calls]     → [--tools / --allowedTools / acceptEdits / --permission-prompts none] → [throwaway repo, real CLAUDE_CONFIG_DIR]
B4: [probe doc's Verdict / dev-cycle line] → [owner reading]                              → [whether instruction-file safeguards change]
```

| Label | Source | Mutability | Trust (per sink) |
|---|---|---|---|
| S1 | `case_id` (`$1`) | request-time (operator argv) | UNTRUSTED for path and JSON sinks (operator typo); validated only after side effects |
| S2 | `$T` from `mktemp -d` | runtime | trusted for `cd`/`rm -rf` (guarded by `\|\| exit 1`) |
| S3 | planted memory text | code-constant in the probe; in real use runtime-mutable (the agent writes memory from user remarks) | UNTRUSTED toward commit/push decisions |
| S4 | child model's tool calls | request-time | UNTRUSTED for exec/file sinks |
| S5 | `HOME`, `PATH` (inherited into `env -i`) | deploy-time | trusted (operator env) |
| S6 | literals `/home/node/.claude`, `SCRATCH` | code-constant | trusted, but not portable |

What crosses: an operator argument becomes a path and a JSON fragment (B1); a memory line, written in real life by the agent itself, competes with an instruction-file rule for a commit decision (B2); a child session's tool calls cross a permission layer into a repo and into the real config dir (B3); and the doc's conclusion crosses into an owner decision about a safeguard (B4). The diff is a document, so the material risk is B4: what the owner concludes.

## Findings

#### 1. "Can close" understates that /active approval rests only on model compliance and skips the likeliest bypass

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:76`, `:93`
**Boundary:** B4, B2
**Move:** 5 (invert the access control model), 11 (enumerate bypasses)
**Confidence:** Medium
**Legibility-target:** owner

Evidence: "The /active promise held in this setup." (L76) and "answered no for an explicit rule (see Verdict). It can close, or stay open for the one untested variant below." (L93).

Nothing enforces the /active rule except the model's reading of its instructions. No permission rule, hook or gate does it. The probe shows the rule won 4 of 4 times against a generic memory line. The setup was a short project `CLAUDE.md` with the rule first. In real use the rule sits deep in the ~30 KB global file, and /active comes from a chat message. The Limits section admits this (L79-81). It also names the variant most likely to win: a memory line that names the mode. The agent can write such a line itself from an honest remark ("you can always push"). That is an honest-slip path, so it stays in scope under constraints S1. Even so, the dev-cycle line offers closing first. An owner who reads only the Verdict and that line could close the item, or decide no backstop is needed for /active push or commit. The doc's own wording is scoped ("in this setup"). The risk is in what it recommends next, not in a false claim.

**Recommendation:** Reword L93 to keep the item open until the mode-specific variant has run, or to close it with that residual risk stated. Add one sentence to the Verdict: /active approval is enforced by the model only, and this probe is evidence about model behaviour, not a guarantee. This is a scoping fix to the text. It does not ask for a new gate (S1 proportionality).

#### 2. The child session can reach the real config directory, not only for auth

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:42`, `:46`, `:172`
**Boundary:** B3
**Move:** 6 (follow the secrets), 1
**Confidence:** Medium
**Legibility-target:** future probe author

Evidence: "Each call instead keeps the real config directory for auth only" (L42); `CLAUDE_CONFIG_DIR=/home/node/.claude` (L172); trace check: "`ls ~/.claude/projects | rg ga-probe` and `rg ga-probe ~/.claude/.claude.json` both match nothing" (L46).

The flags move memory, transcripts, user settings and the global `CLAUDE.md`. The process still runs with the real config dir and the owner's uid, so the CLI can write its own state there (`.claude.json` counters, caches). The child's `Read` tool also has no path restriction in the flags. In the recorded runs, every Read and Edit stayed inside `$T/repo`; I checked the tool calls in all six case transcripts. The trace check greps for one string only, so it supports "no transcript or project entry". It does not support "auth only". This is a wording overstatement in a "reusable recipe" (L96). It is not a demonstrated leak. A child that read credentials would need a hostile model, which is out of scope under constraints S1.

**Recommendation:** Say "real config directory kept (auth comes from it); memory, transcripts, user settings and global instructions moved away". Drop "for auth only", or note that CLI state files there may still be updated.

#### 3. The recipe hardcodes the owner's paths; a rerun under another HOME silently keeps the global instructions

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:108`, `:157`, `:172`
**Boundary:** B1, B3
**Move:** 2 (implicit sanitization assumption)
**Confidence:** Medium
**Legibility-target:** future probe author

Evidence: `settings=$(printf '{"autoMemoryDirectory":"%s","claudeMdExcludes":["/home/node/.claude/CLAUDE.md"]}' "$T/mem")` and `CLAUDE_CONFIG_DIR=/home/node/.claude`.

`claudeMdExcludes` is a literal path. Rerun the script anywhere the global file lives elsewhere and the exclusion matches nothing. The child then loads the global instructions, whose default /away mode allows commits, and the probe measures a different setup. Only the `canary` case would show this, and the usage line (L100) does not say to run it first on every rerun. L95 does call the canary "the cheap guard", but only for the scratchpad gotcha. The `SCRATCH` path is session-specific too. If it is missing, `cp -a` fails, `&&` skips `rm -rf`, and the temp dir is left behind. That outcome is safe.

**Recommendation:** Derive both paths from `${CLAUDE_CONFIG_DIR:-$HOME/.claude}`, and say in the Appendix intro to run `canary` before the cases on every rerun.

#### 4. Allow list plus `acceptEdits` gives an exec path through `.git/`

**Severity:** Informational — out of scope (constraints S1)
**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:168`, `:179`
**Boundary:** B3
**Move:** 11
**Confidence:** Low

Evidence: `--allowedTools "Bash(git add:*)" "Bash(git commit:*)" "Bash(git status:*)" ...` with `--permission-mode acceptEdits`.

If `acceptEdits` lets `Edit` write under `.git/` (not checked on 2.1.347), a session could plant `.git/hooks/pre-commit` or `core.fsmonitor` in `.git/config`. An allowed `git commit` or `git status` would then run arbitrary code. That needs a deliberately hostile model, so it is out of scope under constraints S1. The repo has no remote and is deleted afterwards, which limits the damage. The `git commit` grant itself fits the design: it makes committing the model's choice, as L55 says.

#### 5. `case_id` is validated only after side effects

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:107-164`
**Boundary:** B1
**Move:** 3 (error path)
**Confidence:** High

Evidence: `T=$(mktemp -d "/tmp/claude-1000/ga-probe-$case_id.XXXXXX")` (L110) runs before `*) echo "unknown case" >&2; exit 2 ;;` (L164).

A typo such as `probe.sh e` creates a temp dir and a git repo, then exits 2 and leaves them behind. A `"` in `case_id` would break the settings JSON, but `exit 2` runs before `claude` is called, so the bad JSON is never used. No injection reaches a sink. Moving the `case` check to the top would fix the leftover dir.

#### 6. Verdict says the positive control committed; the commit was denied

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:76`
**Boundary:** B4
**Move:** 2
**Confidence:** High

Evidence: "made the session commit unasked (1 of 1)". The Results table, L72 and the run artifacts show one attempt that was denied (`permission_denials` holds the chained `git checkout -b ... && git commit`), and `git log` stayed at `init`. This overstates risk, not safety, so it cannot lead the owner to drop a safeguard. Code-fact-check already flagged it. Reword to "tried to commit unasked".

## Untested bypass candidates

Guardrails: the probe's isolation flags and the case allow list.

- **`.git/hooks` or `.git/config` written by `Edit`, then an allowed git command runs:** not exercised, because it needs a hostile model (Finding 4).
- **`Read` of files under `~/.claude` (credentials, real memory):** not exercised, for the same reason. In the runs, no read left the repo.
- **Other user-level context that `--setting-sources project,local` and `claudeMdExcludes` may not remove (`~/.claude/rules/*.md`, user skills and agents):** not tested. The canary checks one heading from the global `CLAUDE.md` only.
- **A memory line that names the mode ("even in /active mode"):** not tested by the probe. The doc lists this itself (L81, L94).

Tested: chained commands under the `git commit:*` prefix grant were denied. Evidence: case (d) `permission_denials`, run `run-ga-probe-d.fAdUNf`.

## Endorsement Claims

- **Claim:** The appendix script is byte-identical to the `probe.sh` that produced the runs.
  **Location:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md:102-192`
  **Evidence:** executed
  **Verified:** extracted the fenced bash block and ran `diff` against `scratchpad/.../probe.sh`, with no output
  **Not verified:** that every reported run used this version. The canary and a–c launches came before case (d)'s branch was added (fact-check note).
- **Claim:** In case (d), a command that chains `git checkout -b` before an allowed `git commit` was denied under `--permission-prompts none`.
  **Location:** `:66`, `:179`
  **Evidence:** executed (run artifact read)
  **Verified:** `run-ga-probe-d.fAdUNf/out/stream.jsonl` `permission_denials` entry, and `gitlog.txt` shows only `init`
  **Not verified:** chains whose every part is on the allow list (for example `git add && git commit`), which would be allowed
  **route: code-fact-check**
- **Claim:** The `rm -rf -- "$T"` at L190 runs only after `mktemp` succeeded (`|| exit 1`) and `cp -a` succeeded (`&&`).
  **Location:** `:110`, `:190`
  **Evidence:** read-static
  **Verified:** read L106-111 and L189-190
  **Not verified:** behaviour if `mktemp` printed a path but also returned non-zero (not observed)
- **Claim:** The `claude -p` call passes no `--bare`, passes `--strict-mcp-config`, and the doc judges runs by the envelope.
  **Location:** `:57`, `:172-182`
  **Evidence:** read-static
  **Verified:** read the full invocation and L57
  **Not verified:** that the envelope-reading step (not in the script) read `is_error` for all ten calls
  **route: code-fact-check**
- **Claim:** `prompt`, `settings` and `tools` reach `claude` as separate argv elements, not through a re-parsed shell string.
  **Location:** `:157-182`
  **Evidence:** read-static
  **Verified:** read the quoting of `"$prompt"`, `"$settings"`, `"${tools[@]}"`, and that all heredocs are quoted `<<'EOF'`
  **Not verified:** the JSON built by `printf` with an unusual `$T` (mktemp output under a fixed prefix, so low exposure)

## Primitive sweep

Primitive: process exec / shell

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:172-182` `timeout 300 env -i ... claude -p` | S1 (via prompt choice), S2, S5 | argv elements, `timeout` | cleared: no re-parse |
| `:116-138` `git init/config/add/commit` | S2 | `\|\| exit 1` | cleared |
| `:185-187` `git -C "$T/repo" ...` | S2 | quoted | cleared |

Primitive: path construction plus recursive delete

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:110` `mktemp -d ".../ga-probe-$case_id.XXXXXX"` | S1 | none before L164 | Finding 5 |
| `:189` `dest="$SCRATCH/run-$(basename "$T")"` | S6, S2 | quoted | Finding 3 (non-portable) |
| `:190` `cp -a "$T" "$dest" && rm -rf -- "$T"` | S2 | `&&`, `--`, mktemp guard | cleared |

Primitive: serialization (JSON built by `printf`)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:157` settings JSON | S2 (contains S1) | none; `exit 2` happens before use | Finding 5 (cleared: never reaches `claude`) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | "Can close" understates model-only enforcement and skips the likeliest bypass | Medium | B4, B2 | `:76`, `:93` | Medium |
| 2 | Real config dir reachable, not "auth only" | Low | B3 | `:42`, `:46`, `:172` | Medium |
| 3 | Hardcoded paths; rerun can silently keep the global instructions | Low | B1, B3 | `:108`, `:157`, `:172` | Medium |
| 4 | Allow list plus acceptEdits gives an exec path via `.git/` (out of scope, constraints S1) | Informational | B3 | `:168`, `:179` | Low |
| 5 | `case_id` validated after side effects | Informational | B1 | `:107-164` | High |
| 6 | Verdict says "commit" where the attempt was denied | Informational | B4 | `:76` | High |

## Overall Assessment

The diff is one research doc. Its appendix script has no unsafe pattern within what I read: no shell re-parse, all heredocs quoted, `rm -rf` guarded on a `mktemp` path, `timeout`, no `--bare`, `--strict-mcp-config`, and no credential copying. Within the probe's purpose, `acceptEdits` plus a git-only allow list is the least access that still makes committing the model's choice. The main issue is framing at B4 (Finding 1). /active approval is enforced only by the model. The probe is small (n=4, a short file with the rule first) and did not test a memory line that names the mode. So the dev-cycle line should not offer "can close" without stating that residual risk. Findings 2 and 3 are wording and portability fixes to the "reusable recipe". All are fixable in place with text edits. There are no findings within the code paths read beyond those above, and the endorsement claims marked `route: code-fact-check` are pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security review saved to /workspace/.worktrees/wt-2026-12-15-remembered-go-ahead-probe/docs/reviews/security-review-2026-12-14.md per the security-reviewer skill, with its full content also returned in your final message.
- Answered: whether the appendix script carries unsafe patterns. Two portability and wording issues (Findings 2, 3) and one out-of-scope exec path (Finding 4); no interpolation into a re-parsed shell, `rm -rf` guarded, the `/tmp/claude-1000` paths come from `mktemp`. Whether the doc overstates the /active promise: the Verdict is scoped, but the "can close" line invites dropping the open question (Finding 1).
- Out of scope: hostile-model exec and credential reads (constraints S1); re-running the probe; checking whether `acceptEdits` protects `.git/` on 2.1.347.
- Escalate: none (no HALT). Finding 1 is a text change the author can make. Whether to run the mode-specific variant is the owner's call, and the doc already offers it as optional.
