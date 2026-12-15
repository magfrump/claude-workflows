Commit: 885297cd

# Security Review — research/which-code-review-runs (final confirming pass 2, iteration 3)

**Scope:** `git diff main...HEAD` (10 files, all under `docs/`; review targets are `docs/working/research-2026-12-15-which-code-review-runs.md` and the brief's `Status:` line; `docs/reviews/*` read as context only). Delta since the previous pass: `acf02de3..885297cd`, four sentences at `:60`, `:72`, `:109`, `:113`.
**Date:** 2026-12-14
**Based on:** code-fact-check k=3 merged result, iteration 3 (no Incorrect; four Mostly accurate; three Unverifiable), supplied in the review brief; prior security reviews `docs/reviews/security-review-2026-12-14-which-code-review-runs.md` (F1-F4) and `docs/reviews/security-review-2026-12-14-which-code-review-runs-final.md` (findings 1-2)
**Threat model:** `main:docs/constraints.md` H1, S1 (read from main; `git diff main HEAD -- docs/constraints.md` is empty)

Note on the first line: the orchestrator's success criterion requires `Commit: 885297cd` as line 1, which overrides the skill's title-first rule for this artifact.

## Trust Boundary Map

```
B1: [probe script text quoted in the doc]   → [future agent/operator copies and reruns it] → [headless `claude -p` on owner's quota, writes to OUTDIR]
B2: [Claude Code skill/command registry]    → [name resolution of `code-review`]           → [which review logic a gate runs (harness skill vs built-in)]
B3: [doc's verdict + "For the dev cycle"]   → [dev cycle closes triage A3 from it]         → [future trust that review gates run the harness skill]
B4: [interactive pty probe in the worktree] → [`claude --strict-mcp-config`, no Enter]     → [nothing sent to the model; process killed by PID]
```

Input-source classification:

```
S1: probe.sh as quoted (doc :30-56)       — code-constant in the doc, operator-shaped when reused
                                            — trusted for exec only after the reuse fixes at :60
S2: OUTDIR / MODE argv                    — request-time (operator) — honest-slip source; reaches path
                                            sinks quoted, no shell re-parse
S3: ~/.claude/skills → /opt/claude-workflows/skills (root-owned target)
                                            — deploy-time; trusted as gate logic per H1's image payload;
                                              hostile relink out of scope (S1)
S4: project-level .claude/skills|commands in a checkout or its parent dirs
                                            — runtime-mutable (any branch or session can add one)
                                            — UNTRUSTED as a source of gate logic (H1); not probed, doc says so
S5: Claude Code version / precedence      — deploy-time (image bump) — verdict trusted at 2.1.347 only
```

What crosses: no executable file ships, and no enforcement file is touched. The security weight is (1) a quoted, quota-spending probe that a later loop may rerun (B1), and (2) a precedence verdict the dev cycle will use to close A3 and to assume review passes run the harness skill (B2/B3). The 885297cd delta changes only prose on B1 (provenance), B3 (scope on the close-out line) and the evidence trail for B2 (`:109`).

## Prior findings: disposition

- **Pass 1 F1 (relative OUTDIR), F2 (no temp-dir cleanup; mktemp before mode check), F4 (`--tools ""` in a non-empty cwd)**: still stated at `:58` and `:60`, unchanged. Not re-filed.
- **Pass 1 F3 (verdict broader than probes)**: `:13` scope paragraph unchanged and adequate; see Finding 1 for a small residual on its "this repo" sentence.
- **Pass 2 finding 1 (close-out line drops scope)**: addressed. `:113` now reads "harness wins on 2.1.347, for the user-level skill against the built-in, with no project-level `code-review` skill or command present". The scope the dev cycle records now matches the Verdict. Not re-filed.
- **Pass 2 finding 2 (quote provenance)**: addressed. `:60` now says the `baseline` mode and its usage-comment mention were added after the other three runs, and that the executable lines those runs used are otherwise identical. The fact-check's Mostly-accurate note (the usage comment's `| baseline` never appeared in any saved script) is consistent with this sentence: it describes a doc-only addition, which `:60` now discloses. Not re-filed.
- **`:72` size wording and `:109` evidence location**: `:109` now says the per-pass evidence is the orchestrating session's Skill tool results "which no committed file records", and points to the committed artifacts' format as the corroborating trace. That is an honest statement of the B3 evidence gap, not a security issue. `:72` is a number-precision change with no security bearing.

## Findings

#### 1. "This repo has no `.claude/skills/` or `.claude/commands/`" holds for the worktree, not for the main checkout's parent

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`
**Boundary:** B2, B3
**Move:** 5 (invert: what the verdict's precondition does not cover)
**Confidence:** Medium (directory state executed; whether Claude Code reads `.claude/commands/` from `/workspace` when the cwd is a worktree under `/workspace/.worktrees/` was not probed)
**Legibility-target:** dev-cycle orchestrator, and a future session deciding whether a new review gate is covered by this verdict

Evidence: `This repo has no `.claude/skills/` or `.claude/commands/` today, so its worktrees are covered by the probed case.` The tracked tree and this worktree have none (`git ls-files .claude` is empty; `ls -a .claude` fails). But `/workspace`, which is both the main checkout and the parent of every worktree, has a gitignored `/workspace/.claude/commands/` (empty today) beside `/workspace/.claude/agents/`. Today that is harmless: it is empty, so the probed precondition holds in practice. The residual is that the precondition lives in an untracked directory that no diff or review shows, so an honest slip (a session dropping a `code-review.md` there for a local experiment) would put review runs from `/workspace` outside the verdict without any committed change to flag it. This is legibility only; no mechanism is reachable today.

**Recommendation:** Optional wording: "This repo tracks no `.claude/skills/` or `.claude/commands/`, and the gitignored `/workspace/.claude/commands/` is empty today". Not worth a fix round on its own.

## Untested bypass candidates

The diff adds no guardrail, matcher or filter; move #11 does not engage. For the verdict's own boundary (B2), the inputs that would make another body win are listed, not tested, matching the doc's scope statement:
- project-level `.claude/commands/code-review.md` in a checkout, or in a parent dir such as `/workspace/.claude/commands/` (exists, empty) — not probed (doc `:13`);
- project-level `.claude/skills/code-review/SKILL.md` — not probed (same);
- a plugin- or managed-settings-shipped `code-review` — not probed; the binary string at `:81` shows such a source exists;
- a Claude Code version after 2.1.347 reordering precedence — residual risk stated at `:114`.

## Endorsement Claims

- **Claim:** The quoted probe passes the prompt and mode-selected flags to `claude` as argv/stdin elements with no shell re-parse of operator text.
  **Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:43-53`
  **Evidence:** read-static
  **Verified:** read the whole quoted script (`:30-56`) at 885297cd; `args` is an array expanded as `"${args[@]}"`, the prompt goes through `printf '%s\n' "$prompt" |`, `$OUT`/`$MODE` appear only quoted in redirections, no `eval`/`sh -c`. The 885297cd delta did not touch the script block.
  **Not verified:** the saved on-disk scripts (not committed) beyond the fact-check's comment-only difference.
- **Claim:** Each headless call in the quote omits `--bare`, passes `--strict-mcp-config`, runs under `timeout 300`, and restricts tools to `""` or `"Skill"`.
  **Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:43-53`
  **Evidence:** read-static
  **Verified:** the `common` array and every `case` arm.
  **Not verified:** whether `--max-budget-usd 1` is enforced under subscription auth (reported costs stayed under it).
- **Claim:** The dev-cycle close-out line at `:113` carries the same scope as the Verdict at `:13`.
  **Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`, `:113`
  **Evidence:** read-static
  **Verified:** both sentences read side by side; `:113` names the user-level skill, the built-in, and the absence of a project-level skill or command.
  **Not verified:** the wording the dev cycle will actually write into the triage/roadmap record when it closes A3.
- **Claim:** The diff contains no credential-shaped strings and touches no file outside `docs/`, and `docs/constraints.md` is unchanged against main.
  **Location:** whole diff
  **Evidence:** executed
  **Verified:** `git diff main...HEAD | grep -inE 'sk-ant|api[_-]?key|token=|password|secret|BEGIN .*PRIVATE|oauth'` matched only prose in review artifacts (grep commands, an `oauth-token` failure-pattern slug, a `--max-budget-usd` note); `git diff main...HEAD --name-only | grep -vE '^docs/'` is empty; `git diff --quiet main HEAD -- docs/constraints.md` succeeded.
  **Not verified:** encoded or split secrets (no decoding attempted).

## Primitive sweep

Primitive: process exec (`claude` invocation in the quoted script; doc-only, not shipped)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `research-…md:53` `timeout 300 claude "${args[@]}"` | S1 code-constant args, S2 MODE (selects arm) | `case` allowlist with `*) exit 2` | cleared — array argv, no re-parse |
| `research-…md:66` (prose) interactive `claude --strict-mcp-config` via pty | S1 | no Enter pressed; killed by PID | cleared — no model input sent |

Primitive: path construction / file write
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `research-…md:53-55` `> "$OUT/$MODE.jsonl"` etc. | S2 OUTDIR, MODE | MODE via `case`; OUTDIR none | cleared — relative-OUTDIR slip documented at `:60` (pass 1 F1) |
| `research-…md:40,42` `> calc.py` | S1 constant | inside `cd "$T"/repo` with abort | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | "This repo has no `.claude/…`" holds for the worktree, not for `/workspace`'s gitignored, empty `.claude/commands/` | Informational | B2, B3 | `research-…md:13` | Medium |

## Overall Assessment

Docs-only change; no executable file ships, no enforcement file or constraints line is touched. Both pass-2 findings are adequately addressed by 885297cd: the close-out line at `:113` now carries the verdict's scope, and `:60` discloses the post-run `baseline` addition. The pass-1 findings remain addressed. The one new item is an Informational wording nit about an untracked, empty `/workspace/.claude/commands/`, surfaced by the fact-check; it does not change the verdict today. No findings within the code paths read; endorsement claims marked read-static are pending execution verification, and each names its unverified hop. Safe to land from a security standpoint.

## Goal-Alignment Note

The user goal is to review this branch before it lands. The branch answers which `code-review` runs, scoped to the probed case, without shipping code, and the security-relevant parts of that answer (the scope on both the Verdict and the dev-cycle line, the H1 caveat, the reuse warnings for a quota-spending probe, the honest provenance and evidence-location notes) are all present. Nothing here blocks landing; Finding 1 is optional wording.
