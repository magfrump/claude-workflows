Commit: acf02de3

# Security Review — research/which-code-review-runs (final confirming pass)

**Scope:** `git diff main...HEAD` (5 files, docs only; review target is `docs/working/research-2026-12-15-which-code-review-runs.md` plus the brief's status line; `docs/reviews/*` loop-pass-1 artifacts read as context)
**Date:** 2026-12-14
**Based on:** code-fact-check k=3 merged result (no Incorrect; two Mostly accurate; three Unverifiable), supplied in the review brief; prior security review `docs/reviews/security-review-2026-12-14-which-code-review-runs.md` (F1-F4)
**Threat model:** `main:docs/constraints.md` H1, S1 (read from main, not the branch copy; the diff does not touch constraints.md)

Note on the first line: the orchestrator's success criterion requires `Commit: acf02de3` as line 1, which overrides the skill's title-first rule for this artifact.

## Trust Boundary Map

```
B1: [probe script text quoted in the doc]   → [future agent/operator copies and reruns it] → [headless `claude -p` with owner's subscription quota, writes to OUTDIR]
B2: [Claude Code skill/command registry]    → [name resolution of `code-review`]           → [which review logic a gate runs (harness skill vs built-in)]
B3: [doc's verdict + "For the dev cycle"]   → [dev cycle reads it, closes triage A3]       → [no watch filed; future gate trust rests on the verdict]
B4: [interactive pty probe in the worktree] → [`claude --strict-mcp-config`, no Enter]     → [nothing sent to the model; process killed by PID]
```

Input-source classification:

```
S1: probe.sh as quoted (doc lines 30-56) — code-constant in the doc, operator-shaped when reused
                                           — trusted for exec only after the reuse fixes at :60 are applied
S2: OUTDIR / MODE argv                   — request-time (operator)  — honest-slip source; reaches path sinks (`> "$OUT/$MODE.jsonl"`), quoted, no shell re-parse
S3: ~/.claude/skills symlink → /opt/claude-workflows/skills (root-owned target)
                                         — deploy-time target, link itself same-uid-writable
                                         — trusted for gate logic only per H1's image payload; hostile relink out of scope (S1)
S4: project-level .claude/skills|commands in a checkout — runtime-mutable (any branch can add one)
                                         — UNTRUSTED as a source of gate logic (H1); not probed, and the doc says so
S5: Claude Code version / precedence rules — deploy-time (image bump) — trusted for this verdict only at 2.1.347
```

What crosses: the doc ships no executable file. Its security weight is (1) a quoted probe that a later loop may rerun against the owner's quota (B1), and (2) a precedence verdict that the dev cycle will rely on when it assumes review gates run the harness skill (B2/B3). The diff assumes that verdict is scoped to the probed case, which the doc now states explicitly.

## Prior findings (loop pass 1): disposition

- **F1 relative OUTDIR** — adequately handled: `:60` states "OUTDIR must be an absolute path, because the script changes directory before it writes". Not re-filed.
- **F2 no temp-dir cleanup / mktemp before mode check** — adequately handled: `:60` names both weaknesses and `:28` says the dirs were removed by hand. Not re-filed.
- **F3 verdict broader than probes** — adequately handled in the Verdict: `:13` scopes it to the user-level skill with no project-level skill/command, confirms this repo has none (verified: no `.claude/` directory in the worktree, `git ls-files .claude` empty), and cites H1. One residual on the dev-cycle line is filed below as Finding 1 (Informational).
- **F4 `--tools ""` in a non-empty cwd** — adequately handled: `:58` explains the fair-comparison reason and that with no tools nothing could act on the repo. Not re-filed.

## Findings

#### 1. The dev-cycle close-out line drops the verdict's scope qualifier

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:113`
**Boundary:** B3
**Move:** 1 (trace the trust boundary), 5 (invert: what does the verdict not cover)
**Confidence:** Medium
**Legibility-target:** dev-cycle orchestrator reading "For the dev cycle"

Evidence: `- **Close A3 (triage item: which `code-review` wins) as "harness wins on 2.1.347".** No owner question and no rename.` The Verdict section (`:13`) carries the scope ("covers the user-level skill against the built-in, from a directory with no project-level `.claude/skills/code-review` or `.claude/commands/code-review.md`"), but the action line the dev cycle actually executes does not. A loop that closes A3 from this line records an unscoped "harness wins", and a later branch that adds a project-level `code-review` (S4, an honest slip such as vendoring a skill) would sit outside the verdict without anything flagging it. No mechanism is exploitable today (no project-level skill exists), so this is legibility, not a vulnerability.

**Recommendation:** Append the scope to the close-out wording, e.g. "harness wins on 2.1.347 for the user-level skill; project-level same-name skill/command not probed".

#### 2. "The script is quoted as it ran" is not byte-exact

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:32`, `:60`
**Boundary:** B1
**Move:** 2 (implicit assumption about what a reuser receives)
**Confidence:** Medium (rests on the fact-check's Mostly-accurate verdict; the saved script is not committed, so not independently re-read)
**Legibility-target:** a future loop rerunning the probe

Evidence: `# Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed | baseline)` against `:60` "The script is quoted as it ran." Per the fact-check, the saved script's usage comment lacks `| baseline`. The difference is a comment only, so behaviour is unaffected; but "as it ran" is the claim a reuser relies on when deciding the quote is the audited artifact.

**Recommendation:** Say "quoted as it ran, except the usage comment now lists `baseline`", or drop "as it ran".

## Untested bypass candidates

The diff adds no guardrail, matcher or filter; move #11 does not engage. For the verdict's own boundary (B2), the bypass inputs that would make the built-in or another body win are listed rather than tested, matching the doc's own scope statement:
- project-level `.claude/commands/code-review.md` in the checkout — not probed (doc `:13` says so);
- project-level `.claude/skills/code-review/SKILL.md` — not probed (same);
- plugin- or managed-settings-shipped `code-review` — not probed; the binary string quoted at `:81` ("A custom /code-review, such as one in the managed settings folder, replaced Claude Code's own") shows such a source exists;
- a Claude Code version after 2.1.347 reordering precedence — residual risk stated at `:114`.

## Endorsement Claims

- **Claim:** The quoted probe passes the prompt and mode-selected flags to `claude` as argv/stdin elements with no shell re-parse of operator text.
  **Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:43-53`
  **Evidence:** read-static
  **Verified:** read the whole quoted script; `args` is an array expanded as `"${args[@]}"`, the prompt goes through `printf '%s\n' "$prompt" |`, `$OUT`/`$MODE` appear only quoted in redirections, no `eval`/`sh -c`.
  **Not verified:** the saved on-disk script (not committed) beyond the fact-check's comment-only difference.
- **Claim:** Each headless call in the quote omits `--bare`, passes `--strict-mcp-config`, runs under `timeout 300`, and restricts tools to `""` or `"Skill"`.
  **Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:43-53`
  **Evidence:** read-static
  **Verified:** the `common` array and every `case` arm.
  **Not verified:** whether `--max-budget-usd 1` is enforced under subscription auth (noted in the prior review; reported costs stayed under it).
- **Claim:** The verdict's scope statement matches the current repo state for project-level skills/commands.
  **Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`
  **Evidence:** executed
  **Verified:** `ls -a .claude` (absent) and `git ls-files .claude` (empty) in the worktree at acf02de3.
  **Not verified:** other worktrees/branches of the repo.
- **Claim:** The diff contains no credential-shaped strings.
  **Location:** whole diff
  **Evidence:** executed
  **Verified:** `git diff main...HEAD | grep -inE 'sk-ant|api[_-]?key|token=|password|secret|BEGIN .*PRIVATE|oauth'` matched only a prose line about `--max-budget-usd` under subscription auth.
  **Not verified:** encoded or split secrets (no decoding was attempted).

## Primitive sweep

Primitive: process exec (`claude` invocation in quoted script; doc-only, not shipped)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `research-…md:53` `timeout 300 claude "${args[@]}"` | S1 code-constant args, S2 MODE (selects arm) | `case` allowlist with `*) exit 2` | cleared — array argv, no re-parse |
| `research-…md:66` (prose) interactive `claude --strict-mcp-config` via pty | S1 | no Enter pressed; killed by PID | cleared — no model input sent |

Primitive: path construction / file write
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `research-…md:53-55` `> "$OUT/$MODE.jsonl"` etc. | S2 OUTDIR, MODE | MODE via `case`; OUTDIR none | cleared — relative-OUTDIR reliability slip documented at `:60` (prior F1) |
| `research-…md:40,42` `> calc.py` | S1 constant | inside `cd "$T"/repo` with abort | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Dev-cycle close-out line drops the verdict's scope qualifier | Informational | B3 | `research-…md:113` | Medium |
| 2 | "Quoted as it ran" is not byte-exact (usage comment) | Informational | B1 | `research-…md:32,60` | Medium |

## Overall Assessment

Docs-only change; no executable file ships and no enforcement file is touched. All four loop-pass-1 security findings are adequately handled in the doc: OUTDIR and temp-dir weaknesses are named for reusers, the verdict is scoped with the H1 caveat, and the non-empty cwd is explained. The two remaining items are Informational legibility nits; the more useful one is carrying the scope qualifier into the dev-cycle close-out line at `:113`, so the triage record does not outlive its scope. No findings within the code paths read; endorsement claims marked read-static are pending execution verification. Safe to land from a security standpoint.

## Goal-Alignment Note

The user goal is to review this branch before it lands. The branch's purpose (answer which `code-review` runs, scoped, without shipping code) is met, and the security-relevant parts of that answer (scope, H1 caveat, reuse warnings for a quota-spending probe) are present. Nothing here blocks landing; Finding 1 is a one-line wording fix worth taking if another edit round happens anyway.
