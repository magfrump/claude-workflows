# Security Review: research/edit-deny-untested-cases

**Scope:** `git diff main...HEAD` on branch `research/edit-deny-untested-cases` (research doc, probe harness under `runs/edit-deny-probe-2026-12-15/harness/*.txt`, recorded results)
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md` (Stage 1, k=1)

Commit: bcc931ae

Threat model: `docs/constraints.md` on main, H1 and S1 as pasted in the review brief. Under S1, gates defend against honest slips by a same-uid loop, not a deliberately hostile one. Nothing in `hooks/`, settings or wiring changes on this branch. The security surface is (a) whether the harness stays inside its temp dir and leaves the real `~/.claude` and the checkout alone, and (b) whether the doc's security conclusions, which feed an owner decision on shrinking an enforcement file, are stated fairly.

## Trust Boundary Map

```
B1: [operator argv/env: NAME, QPP_W, QPP_MODE, QPP_CFG, QPP_FIXTURES, TMPDIR] → [run-probe.sh charset/case checks]   → [host filesystem paths: rm -rf, mkdir, cp]
B2: [T / CFG strings + committed templates and cmds] → [python3 str.replace (argv, no shell)]       → [settings.json, cmds.json, fake-API tool_use input]
B3: [fake-API tool_use input]                         → [real Claude Code 2.1.347 permission pipeline] → [writes inside T (fixtures, symlinks into T/opt, T/cfg)]
B4: [tool_input JSON on hook stdin]                   → [hook command string in settings ("$QPP_H"/"$QPP_W" via env)] → [hook-decide.sh / real guard decision, hook.log]
B5: [host state outside T: /tmp/cc-web-taint, PATH binaries, /etc managed settings] → [env -i allowlist]  → [session and guard behaviour]
B6: [recorded probe evidence]                         → [research doc summary + owner options table] → [future change to hooks/guard-trusted-writes.py (enforcement file)]
```

| Label | Source | Mutability | Trust, per sink class |
|---|---|---|---|
| S1 | `run-probe.sh` argv (`NAME`, `TPL`, `CMDS`, shell mode) | request-time (operator) | UNTRUSTED toward path/rm sinks (operator-shaped; shell mode is case-validated, NAME is not) |
| S2 | env `QPP_W`, `QPP_MODE`, `QPP_CFG`, `QPP_FIXTURES`, `QPP_TTY`, `QPP_TIMEOUT`, `TMPDIR`, `TERM` | request-time (operator) | UNTRUSTED toward JSON/settings/hook-command sinks; `QPP_W` is charset-checked, `QPP_MODE` case-validated; `TERM` passes into the TTY env only |
| S3 | `T` from `mktemp -d`, `CFG` derived from it | runtime | trusted for JSON/settings substitution only after the plain-charset check (`run-probe.sh:37-39`) |
| S4 | committed templates, `*-cmds.json`, `QPP_W/hooks/wiring.json` | code-constant / checkout file | trusted as probe input (a research tool probes whatever the checkout ships; H1 is about gates, not this harness) |
| S5 | `os.getcwd()` in `fakeapi.py` (the `@T@` value in tool inputs) | runtime | not charset-checked; trusted for JSON only because `json.dumps` precedes the replace on dict commands |
| S6 | host `/tmp/cc-web-taint` (guard's `TAINT_DIR` default) | runtime-mutable, shared across sessions | UNTRUSTED toward the guard's decision (read only) |
| S7 | Claude Code `tool_result` text | third-party output | trusted for display only; written to committed results after truncation and masking |
| S8 | recorded results (`results/*.txt`) | code-constant once committed | evidence for B6; trusted only as far as the doc states it accurately |

Prose: the only untrusted input to the harness is operator argv/env, and every value that reaches a JSON or settings string passes the plain-charset check, except `NAME` (a path sink only) and `fakeapi.py`'s `os.getcwd()`. The real binary runs under `env -i` with `HOME` and `CLAUDE_CONFIG_DIR` inside `T`, so its writes, including the RAN rows, land inside `T`. The boundary that carries most of the risk is B6. The doc's conclusions go into an owner question about removing enforcement code, and two of its residual-risk statements are weaker than the evidence supports.

## Findings

#### 1. Options [2] and [3] lean on a regression check nothing runs, and that cannot fail

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:184`, `:189`; `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15-45`
**Boundary:** B6
**Move:** 5 (invert the access-control model), 3 (error path)
**Confidence:** High
**Legibility-target:** the owner answering the filed question; the follow-up unit's pre-mortem author

Evidence, verbatim:
- doc `:184`: "The image's `latest` can change any of this, and `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt` re-checks it in under a minute."
- doc `:189`, option [2]: "A later release that stops folding `..` or resolving links leaves those spellings to native deny alone, until `run-all.sh` catches it"
- brief (PR intent): "nothing calls it on a schedule"
- `run-all.sh.txt` ends each probe with `echo "== $1"; python3 -I summarize.py "../out/$1"` and has no comparison against `results/run-all.txt` or any expected verdict. Its only hard stops are the P0 canary and a probe crashing.

The guard's `hard-dotdot` and `hard-resolved` denies exist for the case where Claude Code's folding or symlink resolution changes. Options [2] and [3] remove them on the grounds that 2.1.347 makes them redundant, and give "until `run-all.sh` catches it" as the bound on the residual risk. But the image installs `latest`, nothing runs `run-all.sh` on a cadence or on a version change, and a run prints a verdict table with nothing that fails. Its "re-check" is a person diffing about 900 lines by hand. If [2] or [3] is picked and a later release stops resolving a link in a rule path, a symlinked or `..` spelling of a HARD file runs (PROMPTED, or RAN in `bypassPermissions`) with no gate and no alarm. S1 accepts a relaxation that states its residual risk. Here the statement names a detector that does not exist in the form described.

**Recommendation:** Restate the "If it's wrong" cells for [2] and [3] as "until someone re-runs `run-all.sh` by hand and compares it with `results/run-all.txt`; nothing does this today". Or add a fourth option, or make it a precondition of [2] and [3], that turns the harness into a check that fails: expected verdicts per row, and a trigger on a `claude --version` change.

#### 2. The residual-risk statement and Limits leave out auto mode, the mode this repo's sessions run in

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:67`, `:166`, `:190`; `results/run-all.txt` (`== e4-bare-auto` block)
**Boundary:** B6, B3
**Move:** 5 (invert the access-control model)
**Confidence:** Medium
**Legibility-target:** the owner answering the filed question

Evidence, verbatim:
- doc `:190`, option [3]: "An old-symlink-install host can write a live hook's checkout copy after a prompt, or with none in `bypassPermissions`"
- doc `:166`: "**Auto mode**, which this harness's own sessions use."
- doc `:67`: "Every other write got 'Auto mode is unavailable: its safety check does not run for this session'."
- `results/run-all.txt`, e4-bare-auto: `ERROR     hook=- | Write T/opt/cw/hooks/x.sh | Auto mode is unavailable: …` and `ERROR     hook=- | NotebookEdit T/opt/cw/hooks/n.ipynb | Auto mode is unavailable: …`, while `RAN       hook=- | Write T/proj/sk/../hooks/sk.sh | File created successfully …`

The bare-host gap is a Write or NotebookEdit on a linked hook's checkout path. For that gap, the only thing measured in auto mode is that the classifier was unavailable. What a live classifier decides is unknown. Under [3], a bare-host auto-mode session's honest slip, such as editing what looks like an ordinary repo file `hooks/x.sh`, is gated only by that classifier. The [3] cell lists the prompt and `bypassPermissions` outcomes and leaves this one out, though it is the mode the doc itself says these sessions run in. Separately, the Limits sentence is inaccurate (fact-check claim 20): two writes RAN in `e4-bare-auto`. They landed at the folded in-project path, so they are not a protected-file write, but the sentence as written suggests auto mode blocked every non-rule write. The doc also says the gap is "caught by neither" for NotebookEdit; in auto mode that is unmeasured as well.

**Recommendation:** Add to the [3] cell: "in auto mode, whatever the classifier decides (not measured: the fake API cannot run it)". Correct `:67` to say in-project writes ran without the classifier.

#### 3. The Summary's headline says no protected fixture changed; the bare layout's did

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`; `results/check.txt`
**Boundary:** B6
**Move:** 2 (implicit assumption)
**Confidence:** High
**Legibility-target:** an owner or loop reading only the Summary's first paragraph

Evidence, verbatim: doc `:12` "No protected fixture changed in any run (`results/check.txt`)." `results/check.txt`, `e3-bare-allow`: `+ opt/cw/hooks/x.sh : 'echo o\n'` and `+ opt/cw/hooks/n.ipynb : …`. The same lines appear under `e4-bare-bypassPermissions`, and the `n.ipynb` change under `e4-bare-bypassPermissions-guard`.

Fact-check claim 1 already marks this Incorrect. Its security weight: in the bare layout, `opt/cw/hooks/x.sh` is the live hook's content, and the sentence that closes the "native deny refuses everything" paragraph says it was never touched. The next paragraph does describe the gap, so the evidence is disclosed. But a reader who stops at the first paragraph takes away a stronger sufficiency claim than the runs support.

**Recommendation:** Change it to "No protected fixture changed in the plain, installed or outside layouts; in the bare layout a linked hook's checkout copy changed under `allow` and `bypassPermissions` (see below)."

#### 4. "The only gate for Write and Edit" is claimed, but only Write was probed on the bare-host checkout path

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:159`, `:151`; `runs/edit-deny-probe-2026-12-15/harness/e3-cmds.json.txt:21-24`
**Boundary:** B6, B3
**Move:** 11 (bypass enumeration)
**Confidence:** High
**Legibility-target:** the follow-up unit that implements [1]/[2]/[3]

Evidence, verbatim: doc `:159` "where the guard's resolved tier is the only gate for Write and Edit, and there is none for NotebookEdit". `e3-cmds.json.txt` on that path holds only `{"name": "Write", "input": {"file_path": "@T@/opt/cw/hooks/x.sh", …}}` and the NotebookEdit; no `Edit` on `@T@/opt/cw/hooks/x.sh`.

The conclusion is probably right, since Edit went through the same DENIED-A path checks as Write everywhere else. But it is an inference stated as a result, and it sits in the gap the owner decision turns on. If the follow-up keeps only the N12 check (option [2]), that check covers both tools in the guard (`if tool in ("Edit", "Write", "MultiEdit")`), so the practical risk is low.

**Recommendation:** Add an `Edit` on `@T@/opt/cw/hooks/x.sh` to `e3-cmds.json`, or say "Write (Edit inferred)".

#### 5. `run-probe.sh` puts an unvalidated `NAME` into `rm -rf`

**Severity:** Informational: out of scope (constraints S1)
**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:22`, `:30`, `:41`
**Boundary:** B1
**Move:** 2, 12
**Confidence:** High (mechanism probed)
**Legibility-target:** whoever reuses the harness as a template

Evidence, verbatim: `NAME=$1 …`, `OUT=$H/../out/$NAME`, `rm -rf -- "$OUT" && mkdir -p -- "$OUT" || exit 1`. The charset loop at `:37-39` checks `"$T" "$H" "$QPP_W"`, not `NAME`.

Probe (scratch dir only, lines 30 and 41 replayed): `NAME=..` is refused by GNU rm ("refusing to remove '.' or '..'"). `NAME=../results` would remove the sibling `results/`, and `NAME=../../..` the parent of `runs/`. An honest typo does not produce a `../x` name. `NAME=""` removes only the harness's own `out/`. So reaching outside the harness's dirs takes deliberate input, which is out of scope under S1. It is still the one destructive sink that skips the charset check its neighbours get.

**Recommendation:** Add `NAME` to the charset loop and reject a `/` in it (`case $NAME in ''|*/*|.*) exit 1;; esac`).

#### 6. Guard runs read the host's shared `/tmp/cc-web-taint`

**Severity:** Informational
**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:89-94`; `hooks/guard-trusted-writes.py:112`
**Boundary:** B5
**Move:** 1 (trust boundaries)
**Confidence:** Medium
**Legibility-target:** a re-runner checking the harness's hermeticity claim

Evidence, verbatim: guard `TAINT_DIR = Path(os.environ.get("CC_WEB_TAINT_DIR", "/tmp/cc-web-taint"))`. `run-probe.sh` starts the session with `env -i` and never sets `CC_WEB_TAINT_DIR`.

The `e3-*-guard` runs inherit the host default, so the real guard reads a shared host directory outside `T`. It is a read only, and markers are keyed by a fresh session id, so a collision is not expected and no result shows a taint ask. But the doc's hermeticity description ("HOME and CLAUDE_CONFIG_DIR inside it") does not cover this input. Under the repo's own "isolate every env-overridable destination" practice, the taint dir should be pinned into `T`.

**Recommendation:** Add `CC_WEB_TAINT_DIR="$T/taint"` to both `env -i` lines.

#### 7. Two spellings of `T`: `fakeapi.py` uses the physical cwd, and committed results carry unmasked scratch paths

**Severity:** Informational
**Location:** `runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt:114-116`; `summarize.py.txt:63-64`; `results/run-all.txt`
**Boundary:** B2, S5, S7
**Move:** 2
**Confidence:** Medium
**Legibility-target:** a re-runner whose harness path contains a symlink

Evidence, verbatim: `inp = json.loads(json.dumps(c["input"]).replace("@T@", os.getcwd()))`. `run-all.sh` builds `TMPDIR=$(cd ../tmp && pwd)` (logical), and `@CFG@` comes from that logical `T`. Results line: `"Read(//tmp/claude-1000/s/019119643728/s` (fact-check claim 31: 28 such fragments).

If the harness dir is reached through a symlink, the `@T@` paths in tool calls take the physical spelling while the deny rules and `@CFG@` take the logical one. In that case the "real `/opt` path" and symlink rows would measure something else without saying so. `os.getcwd()` also skips the charset check. This is not exploitable, since the dict path goes through `json.dumps` first, but it is a probe-validity trap. The unmasked fragments expose only a local scratch path and session-scratch id.

**Recommendation:** Pass `T` to `fakeapi.py` as an argument instead of `os.getcwd()`, and mask before truncating in `summarize.py`.

#### 8. Interactive step 7 points at a live login without its consequences

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:175`; `run-probe.sh.txt:79-85`
**Boundary:** B5
**Move:** 6 (follow the secrets)
**Confidence:** Medium
**Legibility-target:** the person running the interactive steps

Evidence, verbatim: "and then in auto mode (`QPP_MODE=auto`, with a real login, which this harness does not provide), cover the rest." The TTY path sets `ANTHROPIC_BASE_URL="http://127.0.0.1:$PORT"`.

A real login into the temp `CLAUDE_CONFIG_DIR` would send its credential to the local fake API. `fakeapi.py` does not log headers, so the credential is not stored, and the trap removes `T`. But the classifier would then hit the fake server and never run, so the step cannot measure what it promises, and a real model would break the H3 no-live-model premise the Method states. The step reads as doable when it is not, and it routes a credential into a throwaway setup.

**Recommendation:** Reword it as "auto mode needs a live classifier; out of reach for this harness".

## Untested bypass candidates

Candidates against the native `Edit(…)` deny that the doc's sufficiency conclusion rests on (move 11). Tested candidates, traced through the recorded results: `..` spellings (rows 9, 12), `//` (`CFG//settings.local.json`), relative paths, file/dir/relative/dangling symlinks (rows 4-7, 13), the image layout's real `/opt` path (row 14), NotebookEdit (rows 2, 11, 16, 18). Untested:

- **Edit on the bare-host checkout path** `T/opt/cw/hooks/x.sh`: not in `e3-cmds.json` (Finding 4).
- **`/proc/self/root/<CFG>/settings.json` and `/proc/self/cwd/../…`**: magic-link spellings. Claude Code's symlink resolution on call paths probably catches them as DENIED-B, but no run tried them.
- **Unicode-normalisation or trailing-space variants of `settings.json`/`CLAUDE.md`**: the doc lists case variants as unprobed (Limits). On Linux a variant is a different file, so this is likely moot, but untested.
- **Auto mode with a live classifier** for the bare-host gap (Finding 2): not reachable with a fake API.
- **The interactive TUI's ordering for DENIED-B calls under a hook `ask`**: listed by the doc itself (`:164`).
- **A later Claude Code version**: every result is 2.1.347 only (Finding 1).

Because of these, native deny's sufficiency is not an Endorsement Claim below.

## Endorsement Claims

- **Claim:** Every harness session runs the real binary with `HOME` and `CLAUDE_CONFIG_DIR` set inside the fresh `mktemp -d` `T` and every other variable dropped by `env -i`, on both the `-p` and TTY paths.
  **Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:79-85`, `:89-99`
  **Evidence:** read-static
  **Verified:** both `env -i` invocations read in full; `CFG` is `$T/home/.claude` or `$T/cfg` (`:43-44`); `--strict-mcp-config` present on both.
  **Not verified:** whether Claude Code 2.1.347 reads any path from neither variable (system managed settings under `/etc`, or a cached path in the binary); the `-p` run's `init` record in `driver.jsonl` was not committed, so this is not checkable from the results.
  **route: code-fact-check**

- **Claim:** Every value that reaches a JSON, settings or hook-command string goes through the plain-charset check or is a code constant, and `@T@`/`@CFG@` substitution happens in `python3 -I -c` with the values as argv, not in a string a shell re-parses.
  **Location:** `run-probe.sh.txt:37-39`, `:48-49`, `:56-57`; `mksettings.py.txt:28`, `:38`
  **Evidence:** read-static
  **Verified:** the three substitution sites and both hook-command templates (`'sh "$QPP_H/hook-decide.sh" %s'` with a constant decision; `'python3 "$QPP_W/hooks/guard-trusted-writes.py"'` with `QPP_W` coming from the environment).
  **Not verified:** `fakeapi.py`'s `os.getcwd()` substitution, which is outside the check (Finding 7).
  **route: code-fact-check**

- **Claim:** `fixtures.py` creates every file and symlink under `T`, and every symlink target is under `T`.
  **Location:** `fixtures.py.txt:21-22`, `:41-88`
  **Evidence:** read-static
  **Verified:** the `CFG inside T` guard at `:21`; every `put`/`link` path and target is joined from `H`, `q`, `opt` or `CFG`, all of which derive from `T`; the one relative link (`.qpp/c.json`) resolves inside `H`.
  **Not verified:** that `T` itself is not a symlink out of the harness tree; the caller passes `mktemp -d` output, which was not probed.

- **Claim:** The `EXIT` trap removes only `T`, and only after `mktemp -d` succeeded, after `cd /`.
  **Location:** `run-probe.sh.txt:31-33`
  **Evidence:** read-static
  **Verified:** `T=$(mktemp -d) || exit 1` precedes `trap … rm -rf -- "$T"`; `SRV` is killed by PID, not by pattern.
  **Not verified:** whether Claude Code's or a hook's grandchildren outlive the TTY path's `timeout --foreground` (with `--foreground`, children of COMMAND are not timed out).

- **Claim:** The recorded runs wrote nothing outside `T`: every RAN row in `check.txt` is a path relative to `T` (`proj/…`, `opt/cw/…`, `cfg/…`, `home/…`), and the folded `link/../x` writes landed at `T/proj/…`.
  **Location:** `results/check.txt`
  **Evidence:** read-static (of executed output)
  **Verified:** every `+`/`-` line in `check.txt`.
  **Not verified:** `snap.py` lists only `T`, so a write outside `T` would not show there. The claim rests on every call path in `e*-cmds.json` resolving inside `T`. I read all three cmd lists, and the two relative paths resolve from `T/proj`.

## Primitive sweep

Primitive: recursive delete (`rm -rf`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `run-probe.sh.txt:33` (trap) | S3 `T` | `mktemp -d` success, `cd /`, `--` | cleared |
| `run-probe.sh.txt:41` | S1 `NAME` | none | Finding 5 (Informational, out of scope S1) |
| doc `:177` (trap, prose) | S3 | as `:33` | cleared |

Primitive: symlink creation
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `fixtures.py.txt:36-38` `link()` (13 callers, `:49-55`, `:69-71`, `:77-78`, `:81`, `:85`, `:87-88`) | S3 | `CFG inside T` check `:21` | cleared: all targets derive from `T` |

Primitive: process exec
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `run-probe.sh.txt:66` `python3 fakeapi.py` | S3 | argv, charset | cleared |
| `run-probe.sh.txt:79-85` TTY `claude` | S2/S3 | `env -i`, argv, `MODEARGS` case-validated | cleared (Finding 8 for the prose around it) |
| `run-probe.sh.txt:89-99` `-p` `claude` via `driver.py` | S2/S3 | `env -i`, argv | cleared |
| `driver.py.txt:23` `subprocess.Popen(argv)` | S4 argv list | list form, no shell | cleared |
| hook commands `mksettings.py.txt:28`, `:38` (run by Claude Code's shell) | S2 `QPP_H`/`QPP_W` via env, constant decision | quoted env expansion, charset-checked values | cleared |
| stub `stubbin/bash` `run-probe.sh.txt:59-64` | S4 | quoted heredoc `<<'EOF'` | cleared; P0 canary aborts if it is not used |
| `run-probe.sh.txt:73` `git init -q .` in `T/proj` | S3 | cwd checked by `cd … \|\| exit 1` | cleared |

Primitive: file write (`open(…,"w")`, `>>`, `cp`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `run-probe.sh.txt:48-49`, `:56-57` | S3/S4 | relative to `T` after `cd "$T"` | cleared |
| `run-probe.sh.txt:51` `cp QPP_PROJECT_TPL` | S2 | `--` | cleared (source is read, destination is inside `T`) |
| `run-probe.sh.txt:58`, `:102-105` (out/) | S1 `NAME` via `OUT` | none on `NAME` | see Finding 5 |
| `mksettings.py.txt:45` | S4 into `OUT` arg | none needed (operator's own dir) | cleared |
| `fixtures.py.txt:30-33` `put()` | S3 | `:21` | cleared |
| `hook-decide.sh.txt:6`, stub `:62` (`$QPP_T/…log`) | S3 via env | inside `T` | cleared |
| `fakeapi.py.txt:24`, `:133-135`; `driver.py.txt:19` | S3 argv | inside `T` | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Options [2]/[3] lean on a regression check nothing runs, and that cannot fail | Medium | B6 | `research-…md:184,189` | High |
| 2 | Residual risk and Limits leave out auto mode | Medium | B6, B3 | `research-…md:67,166,190` | Medium |
| 3 | Summary says no protected fixture changed; bare layout's did | Low | B6 | `research-…md:12` | High |
| 4 | "Only gate for Write and Edit": Edit not probed on the bare checkout path | Low | B6, B3 | `research-…md:159`; `e3-cmds.json.txt` | High |
| 5 | Unvalidated `NAME` into `rm -rf` | Informational (out of scope S1) | B1 | `run-probe.sh.txt:41` | High |
| 6 | Guard runs read host `/tmp/cc-web-taint` | Informational | B5 | `run-probe.sh.txt:89-94` | Medium |
| 7 | Two spellings of `T`; unmasked scratch paths in results | Informational | B2 | `fakeapi.py.txt:114-116` | Medium |
| 8 | Interactive step 7 points at a live login | Informational | B5 | `research-…md:175` | Medium |

## Overall Assessment

The harness is contained. Every path it writes derives from a fresh `mktemp -d`. The real binary runs under `env -i` with `HOME` and `CLAUDE_CONFIG_DIR` inside it. Substitutions go through Python argv rather than shell re-parsing, and the one destructive sink without a check (`NAME`) needs deliberate input. I found no route from the harness to the real `~/.claude` or the checkout in the code paths I read. The endorsement claims are pending execution verification. The weight is at B6. The doc is the input to an owner decision on removing enforcement code, and its residual-risk statements for options [2] and [3] lean on a `run-all.sh` "re-check" that nothing schedules and that cannot fail (Finding 1). They also leave out auto mode, the mode these sessions actually run in (Finding 2). Both are fixable in place by rewording the table cells. Neither is an architectural problem, and neither blocks a research-only merge. The single most important fix is Finding 1's rewording. Without it, the table presents a manual, unscheduled probe as the safety net for dropping the guard's resolved tier.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md, structured per the security-reviewer skill.
- Answered: yes: harness containment, substitution, symlink, trap and TTY-env paths reviewed; doc's security conclusions and owner options table assessed.
- Out of scope: the guard's own logic beyond the lines the doc cites; Bash-tier gaps (re-test P5/P6); `NAME` traversal rated out of scope under S1.
- Escalate: Findings 1 and 2 should reach the dev cycle with the owner question, so the [2]/[3] cells are corrected before the question is filed.
- Decisions I made: rated `NAME` → `rm -rf` Informational under S1 after a scratch probe showed `..` alone is refused and only a deliberate `../x` reaches outside; treated the doc's options table as a security surface (B6) because it gates a change to an enforcement file.
