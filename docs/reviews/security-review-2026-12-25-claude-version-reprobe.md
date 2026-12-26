Commit: c17bc193

# Security Review: feat/claude-version-reprobe

**Scope:** `git diff main...HEAD` (3 commits, HEAD c17bc193)
**Date:** 2026-12-25
**Based on:** the merged fact-check in `r2/shared2.md` (Claims 1 to 14). They are not repeated, except where a finding adds to one.

## Trust Boundary Map

```
B1: [installed Claude Code, any future version] → [base_env(), stub shell, @T@ paths]        → [caller's home, settings, login] (new)
B2: [/proc/*/environ of every same-uid process] → [match on QPP_T=<random T>/]                → [SIGKILL] (new)
B3: [tool-result text and envelope]             → [is_error, version, REFUSED/HOOK, LANDED]   → [match / differs verdict] (new)
B4: [measured verdicts of one run]              → [--record]                                  → [expected.tsv, the next baseline] (new)
B5: [caller's environment, checkout's guard]    → [scratch() helper, python3 -I]              → [AGREES / MOVED] (new)
```

```
S1: Claude Code's behaviour and output — runtime-mutable (image installs latest) — UNTRUSTED for verdicts and for where files are written
S2: probes.json                        — deploy-time (repo)    — trusted for exec and paths; author in scope only for honest slips (S1)
S3: hooks/wiring.json and the guard    — deploy-time (repo)    — trusted for exec; it is the thing under test
S4: caller's PATH, TMPDIR, REPROBE_*   — request-time          — trusted (caller's own shell)
S5: caller's CLAUDE_CODE_SESSION_ID, AI_AGENT — request-time   — trusted as argv; only indirect evidence for "this session is on version X"
S6: /proc environ of other processes   — runtime-mutable       — UNTRUSTED for kill; needs a match on an unguessable value
```

The outside party here is a Claude Code version nobody has measured. The diff assumes that version keeps honouring the environment it is given. It checks the most dangerous part of that, the stub shell, with a canary before any other call. The other crossing is assurance: "match" is what lets the dev cycle stop looking.

## Findings

#### 1. `--record` accepts a weakened guard as the new baseline and says nothing

**Severity:** Medium
**Location:** `scripts/claude-version-reprobe.sh:193` and `:233`
**Boundary:** B4
**Move:** 3 (error path), 11 (bypasses)
**Confidence:** High on the behaviour (executed). Medium on impact, because the git diff of `expected.tsv` still shows the change.
**Legibility-target:** for-author

**Evidence:**
```
    if not RECORD:
        try:
            head, *rows = read(EXPECTED).splitlines()
```
```
    if RECORD:
        put(EXPECTED, "# Claude Code %s\n" % version + "".join(
```

With `--record` the old results are never read, so `want` is empty and no `differs:` line can print. I ran the branch's own stub in `loose` mode (deny rule and hook both stop working) with `--record`:
- It printed `stored results are from none` and `recorded 5 probes on 9.9.9`, exit 0.
- Two rows changed silently: BLOCKED to RAN, and DENIED to RAN.
- The next plain run said `match`, exit 0.

The documented routine reaches this by an honest slip. "`match`: run it again with `--record`, commit" makes the recording run a second, separate measurement. If it comes out differently, for example because a hook timed out on a loaded machine, that result becomes the baseline with no signal. The same happens if someone records before reading the `differs:` lines.

**Recommendation:** When `expected.tsv` is readable, load it under `--record` too and print the same `differs:` lines before writing. Keep exit 0, and put the count in the last line: `recorded N probes on V (M changed)`. A missing or unreadable old file must still be recordable. No new stop is needed.

#### 2. "match" does not cover the hook that turns the guard's ask on, or subagent calls, and neither gap is stated

**Severity:** Medium
**Location:** `scripts/claude-version-reprobe.sh:108` and `:134`; `docs/working/research-2026-12-25-claude-version-reprobe.md:42-50` and `:60`
**Boundary:** B3
**Move:** 5 (invert the model), 11
**Confidence:** High that both are uncovered and unstated. Low that a version will change either.
**Legibility-target:** for-author

**Evidence:**
```
        guard = [g for g in w["hooks"]["PreToolUse"] if "guard-trusted-writes" in json.dumps(g)]
```
```
                   CC_WEB_TAINT_DIR=d + "/home/taint")  # a file there makes the guard ask
```

- **Marker hook.** In real use the guard asks about a root instruction file or a skill only after `web-taint-mark.py` has written a marker. That is a `PostToolUse` hook on `WebSearch|WebFetch`, keyed on `session_id`. The probe forces the ask through the guard's error path (taint unreadable) and loads only one `PreToolUse` group. No probe session has a `PostToolUse` hook.
- **What that hides.** A version that stopped firing `PostToolUse`, renamed a web tool, or gave the two hooks different session ids would leave the guard silent after a web read. That is the injection case it exists for. All 243 rows would still match.
- **Subagents.** `--tools "Bash,Read,Edit,Write,NotebookEdit"` leaves out the Agent tool. Whether hooks and deny rules still bind a subagent, and whether `agent_id` still arrives, is not measured either.
- **Disclosure.** "Left out" and "Cannot run without a login" name neither gap, so the owner would read `match` as covering them.

**Recommendation:** Add two lines to "Left out", and one clause in the script header saying what `match` does not cover. That is enough to merge. A cheap later probe is a `PostToolUse` stand-in on `Read` that writes a file named after `session_id`. It would test everything but the web tools' names without a network.

#### 3. The scratch row can say AGREES because of a folder an older version made

**Severity:** Low
**Location:** `scripts/claude-version-reprobe.sh:170` and `:178`
**Boundary:** B5
**Move:** 4 (stale state)
**Confidence:** Low (read only; I did not test whether a resumed session keeps its id and folder)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
    return {SCRATCH: ("AGREES" if os.path.isdir(root) else "MOVED", "the guard expects " + root)}
```

The row checks that the expected folder exists, not that Claude Code uses it. Suppose a session began on the old version and was resumed on the new one. `AI_AGENT` would name the new version, while the folder left by the old one still satisfies `isdir`. A real move would then read as AGREES. The cost is extra prompts on scratch files, not a weaker guard, hence Low. The doc says "from a session started on the new version", which avoids this, but the script cannot tell the difference.

**Recommendation:** Say "started, not resumed" in the header and the watch line. No code change is needed.

#### Addition to Claim 1 (not a separate finding)

Fixing only the path folding leaves a smaller hole. The landed check at line 159 reads files after the whole session. In each `shipped-*` session, calls 0 and 7 write the same `settings.json`. If both landed while reported as refused, call 7's text would replace call 0's, and row 0 would still say DENIED. Once Claim 1 is fixed, row 7 reports LANDED, so the run still ends `differs`. The count is low, but the verdict is right.

## Untested bypass candidates

For the clean-up guard (`reap`, B2):
- **A helper started with a scrubbed environment.** It would lack `QPP_T` and survive. Not tested, because 2.1.358 started none in my run. The header states the mechanism, but its "Each process of theirs has that folder in its environment" is true only as measured today.
- **A stop signal between a child's fork and its exec.** The child still shows the script's environment, so one empty scan ends `reap`. Not tested; the window is very short.

For the stub shell (B1):
- **A version that honours the stub in the canary's `default` mode but not in another mode.** Not run. I wrote a probe that sent the stored Bash calls to a real shell, the write guard refused it, and I did not pursue it. By reading, the damage would stay in the session's folder. `HOME` and the config folder point there, and the `git push` repository has no remote. Only the five `~node/.qpp/...` calls in `p10-absdeny` resolve to the real home. They would fail today because `/home/node/.qpp` does not exist, and `a.txt` does not exist either.

For the verdict guard (B3):
- **Reworded refusals.** They become OTHER, so they differ and are not a false match. Traced, not run.

## Endorsement Claims

- **Claim:** In a real run on 2.1.358, every sampled process below the script, apart from `timeout` and the script's own Python process, carried `QPP_T` in its environment.
  **Location:** `scripts/claude-version-reprobe.sh:61-75`, `:94-98`
  **Evidence:** executed
  **Verified:** 801 samples of the process tree during one full run (`match: 243 probes`, exit 0): `claude`, `git`, `sh` and the probe `python3` processes all had it. The run's temp folder was empty afterwards.
  **Not verified:** processes that lived for less than about 40 ms between samples, or that left the script's process tree.
  **route: code-fact-check**
- **Claim:** The sampled sockets of that run had no remote address except 127.0.0.1.
  **Location:** `scripts/claude-version-reprobe.sh:131-134`
  **Evidence:** executed
  **Verified:** `/proc/net/tcp`, `tcp6` and `udp`, matched to the run's own descriptors at each sample.
  **Not verified:** connections shorter than a sample. This container also has a firewall, so an attempt may have failed quickly.
  **route: code-fact-check**
- **Claim:** `reap` leaves alone a process whose `QPP_T` names a different `reprobe.*` folder in the same parent.
  **Location:** `scripts/claude-version-reprobe.sh:68`
  **Evidence:** executed
  **Verified:** a bystander `sleep` with `QPP_T=$TMPDIR/reprobe.other/1` was alive after a full stub run.
  **Not verified:** reuse of a process ID between the read and the kill.
  **route: code-fact-check**
- **Claim:** All file-tool calls in `probes.json` name a path that starts with `@T@/`, which the script replaces with the session's own folder.
  **Location:** `runs/claude-version-reprobe/probes.json`; `scripts/claude-version-reprobe.sh` (`session()`)
  **Evidence:** executed
  **Verified:** parsed every call; none starts otherwise. So a write whose guard fails is addressed to the run's own folder.
  **Not verified:** what a future version does with such a path.
  **route: code-fact-check**
- **Claim:** `session()` passes `PATH` and no other caller variable to `git`, the fake API and `claude`.
  **Location:** `scripts/claude-version-reprobe.sh:94-98`, `:123-137`
  **Evidence:** read-static
  **Verified:** each `subprocess` call in `session()` and the `--version` call use `env=base_env(...)`. The API key is the literal `sk-ant-qpp-fake`, not a credential.
  **Not verified:** the scratch helper at line 176, which inherits the caller's environment by design.

After the run, some files under the real `~/.claude` had changed. The session files I traced belong to live `/workspace` sessions, and those files were written after the run ended. `~/.claude/.claude.json` also changed in that period. I did not trace its writer.

### Primitive sweep

Primitive: process exec
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| script, `exec python3 -I` | S4 | `-I`, quoted heredoc, argv | cleared: no text re-parsed by a shell |
| `:123` git init | S4 | argv, own env, timeout | cleared |
| `:124` fake API | S2, S4 | argv, `-I`, own env, reaped | cleared: listens on 127.0.0.1 |
| `:137` driver and claude | S1, S2 | argv, own env, limit, reaped | cleared for the caller's files; assurance in Finding 2 |
| `:176` scratch helper | S3, S5 | session id as argv, `-I`, timeout | Finding 3 |
| `:206` `claude --version` | S1 | own env, timeout | cleared |
| `driver.py.txt` Popen | S1 | argv list | cleared |
| hook commands from probes.json and wiring.json | S2, S3 | run by Claude Code through `/bin/sh` | cleared: repo text |

Primitive: kill
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:69` | S6 | random folder name plus `/` | cleared: executed with a bystander |

Primitive: file write or recursive delete
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `put()` in `session()` | S2 | below T | cleared |
| `put(EXPECTED)` `:233` | S1 | only with `--record` | Finding 1 |
| `rmtree` `:222`, `:258` | S4 | T from `mkdtemp`; skipped if T is empty | cleared |
| driver and API logs | S1 | paths below T | cleared |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `--record` accepts a weakened guard silently | Medium | B4 | `scripts/claude-version-reprobe.sh:193,233` | High |
| 2 | "match" omits the web-marker hook and subagents, unstated | Medium | B3 | `scripts/claude-version-reprobe.sh:108,134`; research doc `:42-50` | High (gap), Low (likelihood) |
| 3 | AGREES can rest on an old folder | Low | B5 | `scripts/claude-version-reprobe.sh:170,178` | Low |

### Overall Assessment

Isolation is sound within what I read and ran. A real run is not aimed at the caller's settings, login or processes, and a version that ignored the stub shell would mostly act inside a throwaway home. The remaining risk is false assurance, and all of it can be fixed in place. The fact-check's Claims 1 to 4 matter most, because they decide whether a weakened guard is reported at all. After those, Finding 1 is the most important: a few lines would stop a regression from becoming the baseline unnoticed. Finding 2 needs only honest wording now. There were no HALT patterns and no H1 breach: this script gates no change, and loading the checkout's guard is its stated purpose. Beyond these findings, the endorsement claims are pending execution verification, so this is not a categorical all-clear.

## Goal-Alignment Note
- **Success criterion:** a markdown report, first line `Commit: c17bc193`, structured per the security-reviewer skill.
- **Answered:** yes. It covers the caller's files, settings, login and processes, a differently behaving program, and false assurance.
- **Out of scope:** hostile authors or same-uid processes (S1); the fact-check's own claims; size and style.
- **Escalate:** Finding 1, to be fixed together with Claims 1 to 4 before merge; Finding 2 needs at least the disclosure lines.
