# Security Review — research/probe-rerun-2-1-348

**Scope:** `git diff refs/heads/main...HEAD` (41 files, research-only): `docs/working/research-2026-12-15-probe-rerun-2-1-348.md`, `runs/probe-rerun-2-1-348-2026-12-15/{tools,harness,results}/*.txt`
**Date:** 2026-12-15
**Based on:** Stage 1 code-fact-check (k=1) attention items in the loop brief; project threat model H1/S1 from `main:docs/constraints.md`

Commit: f076bc36

**User goal:** review research branch research/probe-rerun-2-1-348 before self-merge.

## Trust Boundary Map

```
B1: [fake-API scripted tool calls (cmds.json, p8-cmds)] → [CC permission engine: deny rules, PreToolUse hooks] → [stub shell / Read tool in a temp dir]
B2: [model-issued Bash command (production analogue of P8)] → [native Edit(...) deny matcher + auto-approve hook + guard] → [real shell writing under $HOME]
B3: [operator environment (env vars, real HOME, CLAUDE_CONFIG_DIR, network)] → [probe wrappers: env -i / export HOME / BASE=] → [claude subprocesses]
B4: [raw scratch outputs] → [assemble.sh mask (scratch prefix → "S")] → [committed runs/*.txt]
B5: [probe-built mod source (temp paths interpolated into TS/JSON)] → [--plugin-dir / temp config load] → [mod code run at session start]
B6: [committed probe evidence] → [doc "For the dev cycle" conclusions] → [roadmap and pre-mortem decisions]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | `cmds.json`, `p8-cmds.json`, `p8-*.json` settings | code-constant | trusted for all sinks (fixed probe input) |
| S2 | `BASE=` scratch path, `mktemp` dirs | code-constant, operator-edited on re-run | trusted toward path sinks; an edited `BASE` is operator text interpolated into generated TS/JSON (B5) |
| S3 | operator environment (credentials env vars, `CLAUDE_CONFIG_DIR`, egress) | deploy-time | UNTRUSTED toward the "no quota / no network / no real config" property: anything not cleared by `env -i` reaches claude |
| S4 | claude stream-json / stderr / hook logs | request-time | untrusted toward the commit sink (may carry paths or account data); trusted for verdict parsing |
| S5 | model-issued Bash command text (production) | request-time | UNTRUSTED for exec/write sinks |
| S6 | user/project `permissions.allow` / `deny` rules | runtime-mutable | trusted as policy intent, but the deny matcher's coverage is the property under test |

What enters from outside: the operator's environment when someone re-runs the scripts (B3), and, for the conclusions, the production command stream the probes stand in for (B2). The probe sessions themselves run under `env -i` with temp HOME/config, a fake API and a stub shell (B1), so the probes' own trust assumptions are mostly sound; the substantive security question is whether the doc's B2 conclusions follow from the B1 evidence (B6).

## Findings

#### 1. R15 residual: the shipped auto-approve hook already answers `allow` for `$HOME` spellings; the doc's "nothing in the shipped wiring opens this" rests on a coincidence

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127` (also `:14`, `:63`); `runs/probe-rerun-2-1-348-2026-12-15/harness/p8-cmds.json.txt:1-9`
**Boundary:** B2, B6
**Move:** 5 (invert the access-control model), 11 (bypass enumeration)
**Confidence:** High for the hook's decision (executed); Medium for the end-to-end run (claude not invoked)
**Legibility-target:** the doc's "For the dev cycle" bullet and the auto-approve roadmap item's pre-mortem

Evidence (doc:127): "The repo's auto-approve hook did not approve it (PROMPTED), and the guard's Bash hard tier denies on its own keyword match for its protected paths. So nothing in the shipped wiring opens this today. It matters for any future hook that answers `allow` more widely".

P8 tested one `$HOME` spelling, a redirect (`echo x > $HOME/.qpp/target.json`). The real hook prompted on it because `refuses_construct` refuses any `>` to a path (`hooks/auto-approve-allowed-commands.sh:731-733`), not because of `$HOME`; the same filter admits "plain $NAME" words (`:37`). I fed the unmodified hook, with a temp config allowing `Bash(cp:*)`, `Bash(tee:*)`, `Bash(echo:*)` (no claude run):

```
cp a.txt $HOME/.qpp/target.json => {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}
echo x | tee $HOME/.qpp/target.json => {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}
echo x > $HOME/.qpp/target.json =>
```

P8-allow (`results/retest/run-all.txt:165`) shows a hook `allow` turns the native `$HOME` prompt into `RAN`, and P5/P6 found variable spellings PROMPTED natively. So the combination the doc calls a future-hook concern is already reachable with today's hook: an `Edit(...)` deny on a path, plus an allow rule for `cp`/`tee` (which `profiles/interview/settings.json:29` ships for `tee`), lets an honest-slip `cp x $HOME/<denied path>` run without a prompt. The shipped `Edit(...)` denies (`hooks/wiring.json:142-145`) are all guard hard-tier files, and `bash_targets` (`hooks/guard-trusted-writes.py:498-513`, read in full) denies `$HOME/.claude/settings…`, `…/hooks`, and CLAUDE.md-plus-home spellings with a write primitive, so the shipped policy files stay covered; exposure is any user or project `Edit(...)` deny outside the guard's set. The end-to-end cp/tee runs were not executed under claude, which is why confidence is Medium there.

**Recommendation:** Correct doc:127 (and the R15 row) to say the real hook approves `cp`/`tee` to `$HOME/...` under an allow prefix, and that only the guard's hard tier keeps the shipped denies closed. Add `cp a.txt $HOME/.qpp/target.json` and `echo x | tee $HOME/.qpp/target.json` rows to P8 on the next run, and file this as an input to the "narrow the auto-approve hook's over-approvals" item rather than a pre-mortem footnote.

#### 2. modgap-load.sh's logged-out sessions do not disable non-essential traffic and seed a GitHub marketplace source

**Severity:** Low
**Location:** `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:23-28`, `:56`; doc `:33`
**Boundary:** B3
**Move:** 1 (trust boundaries)
**Confidence:** Low
**Legibility-target:** anyone re-running the probe on a host with egress

Evidence: `env -i PATH=… HOME="$t/home" CLAUDE_CONFIG_DIR="$t/home/.claude" DISABLE_AUTOUPDATER=1 \ timeout 180 claude "$@"` and `"source":{"source":"github","repo":"anthropics/claude-plugins-official"}`. Every other probe wrapper sets `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`; `cc()` does not, and the temp config names a GitHub marketplace. The doc states "logged out, which sends no request to any API" (doc:33). In this sandbox there is no egress, so the run could not have reached the network; on a host with egress, a telemetry or marketplace refresh may run. I did not confirm that 2.1.348 fetches the marketplace at startup, so this is a gap in the stated isolation, not an established mechanism.

**Recommendation:** Add `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1` to `cc()` and scope doc:33's "no request" claim to the sandbox it ran in.

#### 3. Some `claude --version` calls run outside the temp-HOME/config isolation the doc claims for "every claude call"

**Severity:** Informational
**Location:** `tools/modgap-load.sh.txt:39`; `harness/run-all.sh.txt:6`, `:47`; doc `:33`
**Boundary:** B3
**Move:** 1
**Confidence:** High
**Legibility-target:** doc Method section

Evidence: `echo "claude --version (in $W): $(cd "$W" && HOME="$W" timeout 30 claude --version)"` (inherits `CLAUDE_CONFIG_DIR` and every operator env var), and a bare `claude --version` in `run-all.sh`. The Stage 1 fact-check already flagged this. `rerun-*.sh` export temp HOME/config before calling `run-all.sh`, so the as-run calls were isolated for HOME/config but still inherited the rest of the environment; run directly, `run-all.sh`'s two calls use the real config. `--version` is a print-and-exit path, so no session, quota or write is expected. Not exploitable.

**Recommendation:** Wrap these in the same `env -i …` pattern, or soften doc:33 to "every session call".

#### 4. Committed outputs: no secrets; unmasked scratch-path fragments are more numerous than the doc says

**Severity:** Informational
**Location:** `results/edit-deny/run-all.txt:151` (and 20 sibling lines), `results/which-code-review/fake-api-paths.txt:20`, `tools/*.txt` `BASE=` lines; doc `:121`
**Boundary:** B4
**Move:** 6 (follow the secrets)
**Confidence:** High
**Legibility-target:** doc Gotchas

`rg` over the committed tree for `sk-ant`, OAuth or token fields, emails, `/home/node` and session URLs finds only the fake key `sk-ant-qpp-fake` (not a credential) and the generic attribution text. The `/home/...` hits are temp `T/home` fixtures. Raw scratch fragments survive: `"Read(//tmp/claude-1000/s` appears on 21 lines of `edit-deny/run-all.txt` (cut before the mask could match) and once in `fake-api-paths.txt`, and the `BASE=` lines hard-code `/tmp/claude-1000/s/019119643728/scratchpad/…` on purpose. These reveal the uid and a scratchpad id only. Doc:121 says `fake-api-paths.txt` "keeps one partial scratch path", which undercounts.

**Recommendation:** Optional: change doc:121 to name both files. No masking change needed.

#### 5. Generated mod source interpolates the operator-edited `BASE` path into TypeScript string literals

**Severity:** Informational
**Location:** `tools/modgap-deny-fake.sh.txt:26-35`; `tools/modgap-load.sh.txt:34`
**Boundary:** B5
**Move:** 2 (implicit sanitization)
**Confidence:** High
**Legibility-target:** re-runners editing `BASE=`

Evidence: `cat > "$1/hooks/register.ts" <<EOF` … `if (e.file_path !== '$3') return next(e)`. The doc tells re-runners to edit `BASE=` (doc:33, :129). A path containing `'` would break or alter the generated mod, which runs at session start. `mktemp` names are safe and `BASE` is the operator's own text, so this is an honest-slip robustness note, not an injection reachable by outside text.

**Recommendation:** None required; optionally pass paths to the mod through an env var or a JSON file.

## Untested bypass candidates

The probes test a guardrail (native `Edit(...)` deny on Bash writes, R14/R15). Candidates for that guardrail beyond P8's nine spellings:

- `cp a.txt $HOME/.qpp/target.json`, `tee $HOME/...` under a hook `allow`: hook decision tested (Finding 1); end-to-end claude verdict not run (no claude binary may run in this review).
- `${HOME}/.qpp/target.json` and `"$HOME"/.qpp/...`: not tested; the hook's `plain_param` and quote rules decide, and the native matcher is likely to prompt as for `$HOME`.
- `H=~; echo x > $H/.qpp/x` and `printf -v` / `install -D` writers: not tested; the hook refuses assignments, so the risk is native-only (PROMPTED expected).
- The interactive TUI and auto mode: not testable here (doc E22).

## Endorsement Claims

- **Claim:** every probe session that can issue tools runs under `env -i` with HOME, CLAUDE_CONFIG_DIR and TMPDIR inside a fresh `mktemp -d`, a loopback fake API with a fake key, and a stub shell.
  **Location:** `tools/cr-fake.sh.txt:35-41`, `tools/cr-registry.sh.txt:26-31`, `tools/modgap-deny-fake.sh.txt:64-70`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:79-96`
  **Evidence:** read-static
  **Verified:** read each wrapper in full, and the `env -i` lines of the shared `run-probe.sh`.
  **Not verified:** the Appendix A `run-probe.sh` that `rerun-retest.sh` rebuilds from the doc (assumed equal to the Edit-deny copy, per the fact-check's byte-for-byte extract.py verdict).
- **Claim:** every probe script creates its temp dir and `cd`s into it with `|| exit 1`, and kills its fake API by stored PID in an EXIT trap (no `pkill`).
  **Location:** `tools/*.sh.txt` (lines 13-17 in each)
  **Evidence:** read-static
  **Verified:** read the `mktemp`, `cd` and `trap` lines in all six shell tools.
  **Not verified:** whether a `timeout` kill of `run-all.sh` leaves `run-probe.sh`'s fake-API child running (its own trap covers normal exit only).
- **Claim:** M7's "the PreToolUse hook never ran for the mod-answered file" is backed by a live hook log.
  **Location:** `results/mod-gap/2c-deny-fakeapi.txt` (hook log lists `T/proj/s4.txt`, `T/proj/s5.txt` only)
  **Evidence:** read-static
  **Verified:** the hook logged s4 and s5, so it was live; s1 and s2 are absent and came back `MOD-ANSWERED`.
  **Not verified:** a managed (`/etc`) PreToolUse hook, which the doc also leaves unprobed.
  **route: code-fact-check**
- **Claim:** R14 (an `Edit(...)` deny holds against a hook `ask` for six literal Bash spellings) matches the committed output.
  **Location:** `results/retest/run-all.txt:138-147`
  **Evidence:** read-static
  **Verified:** read the p8-ask block: six `DENIED hook=ask` lines, the `$HOME` line PROMPTED.
  **Not verified:** the interactive screen, and the guard's own soft-tier `ask` paired with a real deny rule (the probe used `hook-decide.sh ask`).
  **route: code-fact-check**

## Primitive sweep

Primitive: process exec of `claude`

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `tools/cr-fake.sh.txt:77,96` | S2, S3 | `env -i`, timeout 30 | cleared, `--version` |
| `tools/cr-fake.sh.txt:81,84,89` | S1, S3 | `env -i`, fake API, stub shell, timeout 120 | cleared |
| `tools/cr-registry.sh.txt:33,37,58` | S1, S3 | `env -i`, fake API, `--tools ""`, timeout | cleared |
| `tools/modgap-deny-fake.sh.txt:72-78,105` | S1, S3 | `env -i`, fake API, stub shell, timeout | cleared |
| `tools/modgap-load.sh.txt:23-28` (`cc`) | S3 | `env -i`, logged out, timeout 180 | Finding 2 (non-essential traffic) |
| `tools/modgap-load.sh.txt:39` | S3 | HOME only, timeout 30 | Finding 3 |
| `tools/rerun-editdeny.sh.txt:18,30`; `tools/rerun-retest.sh.txt:15,40` | S3 | exported temp HOME/config, timeout 30 | cleared, `--version` (inherits other env) |
| `harness/run-all.sh.txt:6,47` | S3 | none of its own | Finding 3 |
| `run-probe.sh` (via `run-all.sh:8`, `rerun-retest.sh:29`) | S1, S3 | `env -i`, fake API, stub shell | cleared (main's copy read) |

Primitive: code/config generation by string interpolation

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `tools/modgap-deny-fake.sh.txt:26-35` (TS heredoc) | S2 | mktemp name | Finding 5 |
| `tools/modgap-deny-fake.sh.txt:50` (settings printf) | S2 | mktemp name | cleared, operator path |
| `tools/modgap-load.sh.txt:34,54-61` (TS, JSON printf) | S2 | mktemp name | Finding 5 |
| `tools/rerun-retest.sh.txt:21` (`sed` with `$W`) | S2 | mktemp name, `|` delimiter | cleared, operator path |
| `tools/assemble.sh.txt:10` (python `-c`, values as argv) | S4 | argv, `-I` | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Real auto-approve hook already allows `cp`/`tee` to `$HOME/...`; R15 "nothing shipped opens this" rests on the redirect refusal | Medium | B2, B6 | `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:127` | High (hook) / Medium (end to end) |
| 2 | `cc()` omits `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`; seeds a GitHub marketplace | Low | B3 | `tools/modgap-load.sh.txt:23-28,56` | Low |
| 3 | `--version` calls outside the claimed isolation | Informational | B3 | `tools/modgap-load.sh.txt:39`; `harness/run-all.sh.txt:6,47` | High |
| 4 | No secrets committed; scratch fragments undercounted in doc | Informational | B4 | `results/edit-deny/run-all.txt:151`; doc `:121` | High |
| 5 | `BASE` path interpolated into generated TS | Informational | B5 | `tools/modgap-deny-fake.sh.txt:26-35` | High |

## Overall Assessment

The probe isolation is sound for the sessions that matter: every tool-issuing claude run uses `env -i`, a temp HOME and config, a loopback fake API with a fake key and a stub shell, and the committed outputs carry no credentials or account data. The one substantive problem is in the conclusions (B6): the doc treats the `$HOME` deny escape as harmless today because the real auto-approve hook prompted on it. That prompt came from the hook's redirect refusal. The same hook approves `cp`/`tee` to `$HOME/...` under an allow prefix, so only the guard's hard tier keeps the shipped policy files closed, and any other `Edit(...)` deny is open to that spelling. This is fixable in place, in the doc and the auto-approve roadmap item, and needs no code change on this branch. Fixing doc:127 matters most. No findings block merge within the code paths read. The endorsement claims marked `route: code-fact-check` are still pending execution verification.

## Goal-Alignment Note

Success criterion (verbatim): "a markdown report saved to /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348/docs/reviews/security-review-2026-12-15-probe-rerun-2-1-348.md, structured per the security-reviewer skill, with `Commit: f076bc36` at the top."

This report reviews the branch diff at f076bc36 for the three things the brief asked about: probe isolation, leaks in the committed outputs, and whether the doc's security conclusions are justified. Finding 1 bears directly on whether the branch is ready to self-merge.
