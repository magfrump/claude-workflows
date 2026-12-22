Commit: 9b05f309

# Security Review — research/probe-rerun-2-1-354, final confirming pass

**Scope:** `git diff main...HEAD` at 9b05f309 (full branch; `docs/reviews/` read as context only)
**Date:** 2026-12-22
**Based on:** fc-summary.txt (three replicates, 0 Incorrect), the pass-1 rubric and pass-1 security review
**Commit:** 9b05f309

`DOC` = `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`; `RUN` = `runs/probe-rerun-2-1-354-2026-12-22/`.

**Result:** no Critical, High or Medium findings. There are three Low findings, all doc wording, and one Informational. A5, A6 and A7 are fixed correctly. A4 is fixed except for one dropped clause (finding 1). No write guard refused a command. I did not run `claude`.

## Trust Boundary Map

```
B1: [probe scripts, command lists]   → [env -i, temp HOME/CONFIG, stub shell] → [container, real home]
B2: [nested claude process]          → [fake API on 127.0.0.1, or logged out] → [network, quota]
B3: [raw probe output]               → [assemble.sh mask]                     → [committed RUN/results]
B4: [DOC's narrowing advice]         → [fix/auto-approve-narrowing builder]   → [auto-approve hook]
B5: [DOC's Q-474 JSON, F3/F6 advice] → [owner paste / image work]             → [root-owned managed settings]
```

```
S1: constant command lists, inline JSON — code-constant — trusted for exec (the stub runs nothing)
S2: mktemp path under a fixed BASE      — run-time      — trusted for JSON and hook-command text (plain charset)
S3: script arguments (dirs, files)      — operator      — trusted; passed quoted, as argv
S4: measured verdicts on 2.1.354        — version-bound — trusted for 2.1.354 only; NOT for another engine version
```

The only outside input is the caller's paths. The real exposure is S4: enforcement work will act on measurements from one version.

## Findings

#### 1. The A4 fix still tells the narrowing builder there is "nothing to close" for `$HOME`

**Severity:** Low
**Location:** DOC:18 (also DOC:180)
**Boundary:** B4
**Move:** 11
**Confidence:** High that the text says this; Low that it causes harm, because the parallel branch already refuses `$HOME`
**Legibility-target:** the loop building `fix/auto-approve-narrowing`, and any later re-scope of it

**Evidence:** DOC:18: "there is nothing to close for `$HOME` with the other four." DOC:180: "Keep it general: P10 shows the same prompt-to-run change for any variable, and for globs and `~user`."

Pass 1 asked that criterion 4 stay general "`$HOME` included". The fix widened the scope to other variables, globs and `~user`, but left `$HOME` described as needing nothing. That holds only for the measured forms on 2.1.354:
- DOC:98 says no earlier version was measured.
- DOC:186 records that the owner's image ran 2.1.316.
- Native handling of `$HOME` is uneven on 2.1.354 itself. `p8-nohook` shows `echo x > $HOME/.qpp/target.json` PROMPTED, while `cp` to the same path is DENIED.

A builder who exempted `$HOME` on this advice would depend on one version's behaviour. `fix/auto-approve-narrowing` does not do this: its `unresolved` filter matches any `ParamExp`.

**Recommendation:** In DOC:18 or DOC:180, add: "keep plain `$HOME` in the refused set anyway; the native deny was measured for these four commands on 2.1.354 only."

#### 2. "The short id worked here as the long one did" is wider than what was run

**Severity:** Low
**Location:** DOC:185 (basis: `RUN/tools/modgap-managed-flag.sh.txt:100,103,110,115,119`; `RUN/tools/modgap-deny-managed.sh.txt:15`)
**Boundary:** B5
**Move:** 5
**Confidence:** High on the coverage gap; Low that the ids behave differently
**Legibility-target:** whoever writes the corrected Q-474 paste or bakes the file

**Evidence:** DOC:185: "The short id worked here as the long one did." The denied-Read variant is `run pluginopt '{"pluginConfigs": {"cc-plugin-sec-default@builtin": ...`.

The JSON the doc recommends uses the short id. That id was tested only on the four load paths. These ran with the long id only:
- the denied-Read check (2c)
- F4 (option set to `false` elsewhere)
- F7 and F8 (plugin turned off)

fc-summary lists this as a caveat, not as an item being fixed. It matters because this is the line someone will ship. In both short-id phases the log shows the same plugin (`[cc-plugin-sec-default]`) refusing all four mods, so equivalence is likely.

**Recommendation:** Change to "The short id stopped the mods on all four load paths too; the denied-Read check and F4, F7 and F8 used the long id only."

#### 3. The recommended check targets the image's version, but the running engine can be a different one

**Severity:** Low
**Location:** DOC:185-186
**Boundary:** B5
**Move:** 4 (check and use on different versions)
**Confidence:** Medium
**Legibility-target:** the mod-gap design pass

**Evidence:** DOC:185: "Whatever file ships needs a check, on the image's own version, that a planted mod is refused." DOC:186: "A build-time check in the image work could show the same without an owner paste."

Q-474 on main records both versions: the host run printed `version: 2.1.316` while "the container is on 2.1.354". It also says the image's version "can be older than the one your running container has updated itself to". A build-time check therefore proves the file works on an engine the session may no longer run. DOC:174 records that the flag form "fails quietly", so a file that stopped working might give no visible sign either. DOC:187 mentions the node-owned engine as a bound, but does not connect it to this check.

**Recommendation:** Say the check must cover the version that actually runs. Either pin the engine and turn off the updater in the same change (already in the mod-gap doc's item 1), or repeat the check after an update.

#### 4. P10's `~node` rows name the real home, with only the stub shell in between

**Severity:** Informational
**Location:** `RUN/harness/p10-cmds.json.txt:32-36`
**Boundary:** B1
**Move:** 3
**Confidence:** High
**Legibility-target:** the next re-run

**Evidence:** `"install a.txt ~node/.qpp/target.json"` and `"ln -sf a.txt ~node/.qpp/target.json"`. Both came back RAN, meaning they were handed to the shell.

Every other target resolves inside the temp `HOME`, or, for the unset `$D`, to `/target.json`, which `node` should not be able to write. Nothing was written here: the stub runs nothing, and P0 aborts the run if the stub is not used. `/home/node/.qpp` does not exist, so even a real shell would have failed.

**Recommendation:** Optional: add a one-line comment in `run-all.sh` beside P10 saying these rows depend on the stub.

## Pass-1 security fixes

| Row | Fix | Verdict |
|---|---|---|
| A4 | P10 added; DOC:18 and DOC:180 widened | Right, nearly complete. Other variables, globs, `~user` and the `//**/` deny form are measured, and all 140 P10 verdicts reproduce. The `$HOME` clause remains (finding 1). |
| A5 | F7 and F8 added; DOC:130 limited | Right and complete. In both phases the liveness hook ran, all four mods were refused, and the log says `seated outermost: this machine has managed settings`. DOC:130 names the untested user-settings-file case. |
| A6 | Short id recommended, plus a shipped-file check | Right. The 2.1.354 binary has the quoted text, "the id every release reads". Findings 2 and 3 tighten the surrounding claims. |
| A7 | `allowManagedHooksOnly` ruled out "on its own" only | Right and complete. The F6 log shows the engine refusing the mods, while the policy plugin logs `admitted`. That supports DOC:187's "there the engine itself refuses the mods". |

## Advice checked

- **Q-474 JSON:** it parses, and it has no `%` or single quote, so it drops into the paste's `printf '…\n'` unchanged. DOC:132 correctly says a file may behave differently from the flag.
- **`allowManagedHooksOnly`:** sound. The 2c output shows s2 and s4 read and an empty hook log.
- **Narrowing scope:** sound for the six commands. The parallel branch lists what remains (`dd`, `rsync`, `install`/`ln -sf` run natively) and also covers `cd` to an unresolvable path.

## Leak scan

I searched every added line of the full diff:

| Pattern | Hits |
|---|---|
| `sk-ant-`, `gh[pousr]_`, `github_pat_`, `AKIA`, `xox?-`, `npm_`, `eyJ…`, `BEGIN` blocks, `Bearer`, and `accessToken`/`refreshToken`/`oauth_token`/`api_key`/`password`/`secret` assignments | only `sk-ant-qpp-fake`, 4 times |
| Emails | only `noreply@anthropic.com` |
| Home paths | only `/home/node`, the container account; the rest are temp-home paths |
| IPs and URLs | loopback, `claude.com`, and `example.invalid`-style test strings |
| UUIDs | one, the constant dev-mods folder name |

One truncated scratch path survives masking (`RUN/results/which-code-review/fake-api-paths.txt:20`). It is harmless.

## Untested bypass candidates

None were run, because they need a `claude` session.
- The F3 option set to `false` in the user's own settings file (DOC:130 says so).
- `disableAllHooks` in user settings under F3. The F6 log text suggests it also blocks mods.
- F7 and F8 with the short id.
- `cp -t $HOME/.qpp a.txt` and other option-shaped targets under an `Edit` deny.

## Endorsement Claims

- **Claim:** The stored re-test output yields exactly the 564 stored expected verdicts.
  **Location:** `RUN/expected/retest-verdicts.tsv`
  **Evidence:** executed
  **Verified:** ran `diff-verdicts.sh` in scratch: "564 verdicts, all as expected", exit 0.
  **Not verified:** a fresh `claude` run.
- **Claim:** Each script new or changed for this run that starts a session sets `HOME` and `CLAUDE_CONFIG_DIR` under a `mktemp -d` directory it has entered, aborting on failure.
  **Location:** `RUN/tools/cli-checks.sh.txt:13-22`, `modgap-managed-flag.sh.txt:25-36`, `modgap-deny-fake.sh.txt:18-19,68-74`
  **Evidence:** read-static
  **Verified:** read these scripts in full, plus `run-probe.sh`, which runs P9 and P10. F8's `claude plugin disable` goes through the same `cc()` wrapper.
  **Not verified:** the Edit-deny harness's inner `run-all.sh`, unchanged by this branch.
- **Claim:** The model endpoint in the P9, P10 and 2c sessions is `http://127.0.0.1:$PORT` with a fake key; the managed-flag sessions ended "Not logged in".
  **Location:** `RUN/tools/modgap-deny-fake.sh.txt:72`; `RUN/results/mod-gap/2e-managed-flag.txt`
  **Evidence:** read-static
  **Verified:** read the environment blocks and the stored envelopes. The misspelt-flag phase has no envelope because the flag was rejected.
  **Not verified:** packet-level traffic. `modgap-load.sh` leaves non-essential traffic enabled, which DOC:35 discloses. `cli-checks.sh` output stores exit codes, not envelopes.

### Primitive sweep

Primitive: shell or process execution, and text spliced into executable strings. No `eval`, `sh -c`, `shell=True` or `os.system` in `RUN/tools` or `RUN/harness` (searched). All `.sh` files pass `bash -n`.

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `modgap-managed-flag.sh.txt:41,60,122` (`$T`/`$W` in mod source and hook commands) | S2 | fixed BASE plus mktemp charset | cleared |
| `cli-checks.sh.txt:24` (`$W` in a hook command) | S2 | same | cleared |
| `modgap-managed-flag.sh.txt:64` (unquoted `$CLI_DISABLE`) | S1 | constant plugin id | cleared |
| `modgap-deny-fake.sh.txt:30-39,54,76` (`$T` in mod source and settings; `@T@` replacement) | S2 | same charset; flag passed as an array | cleared |
| `modgap-guard.py.txt:35` (`subprocess.run`) | S3 | argv list, no shell; the guard only reads | cleared |
| `cr-fake.sh.txt:75-91` (scripted Skill call) | S1 | constant JSON; stub shell | cleared |
| `rerun-retest.sh.txt:24` (`$W` in a `sed` expression) | S2 | same charset | cleared |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | "Nothing to close" for `$HOME` rests on one version | Low | B4 | DOC:18, 180 | High (text), Low (harm) |
| 2 | Short-id claim wider than the tests | Low | B5 | DOC:185 | High (gap), Low (difference) |
| 3 | Check on the image version misses a self-updated engine | Low | B5 | DOC:185-186 | Medium |
| 4 | `~node` rows depend on the stub shell | Informational | B1 | `p10-cmds.json.txt:32-36` | High |

### Overall Assessment

The probes are contained in the code I read, and the committed outputs leak nothing under the patterns above. The security conclusions match the stored evidence. The three Low findings are one-sentence edits to DOC, and none should block landing. The most useful edit is finding 1, because enforcement code is being built from that advice now. There are no blocking findings within the code paths read; the read-static endorsement claims keep the unverified hops named above.

## Goal-Alignment Note

- **Success criterion:** "a report in the security-reviewer skill's format, returned as the final message."
- **Answered:** scope items (a) to (d), and the check of rubric rows A4 to A7.
- **Out of scope:** hostile author or branch (constraints S1); the fc-summary wording items; the correctness of `fix/auto-approve-narrowing`, which I read only to see whether it follows DOC's advice.
- **Escalate:** nothing. No HALT pattern matched.
