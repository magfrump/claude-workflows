Commit: 78a05213

# Performance Review — research/mod-gap-design

**Scope:** full branch diff (`git diff main...HEAD`), judged as the design for units 1 and 2: `cc-mod-check.sh.txt`, the Dockerfile sketch, and the `probe_mods` plan
**Date:** 2026-12-22
**Based on:** the merged three-replicate fact-check at 78a05213

DOC = `docs/working/research-2026-12-22-mod-gap-design.md`; CHK = `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt`

## Data Flow and Hot Paths

The check starts `claude` twice (`--version`, then one logged-out `-p`), writes four tiny mods, and greps one log four times. N is fixed at 4. It runs in two places, both cold paths:
- **Image build:** twice per image build that does not hit the Docker cache.
- **Launch:** once per launch, in the foreground, with a person waiting.

I ran the sketch in this sandbox with Claude Code 2.1.354, on 16 cores at load average about 30:

| Case | Result |
|---|---|
| Untraced, `--control`, 5 runs in sequence | 0.61, 0.62, 0.69, 0.72, 2.01 s wall; about 0.7 s CPU each |
| Traced, with the long-id file, 3 runs | 1.5 to 1.6 s |
| 8 at once, untraced, `--control` | all exit 0, 0.82 to 0.93 s |
| Temp dir | 328 KB, of which the debug log is 44 KB |
| Left behind after normal exits | nothing new in the temp dir; in the sequential and traced runs, nothing new at the top level of `/tmp` or the home folder |
| Stub that ignores TERM, 2 s limit | exit 3 after 7.06 s, temp dir removed |

The last row agrees with DOC:261 (60 s limit plus 5 s kill delay = 65 s).

Not measured: a cold page cache (the binary is 326 MB), a real container, `devcontainer exec`, and a real image build.

## Findings

#### 1. Ctrl-C does not stop a stalled check when it runs on a terminal

**Severity:** Low
**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:55-56`
**Evidence:**
```
  env -i PATH="$PATH" HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG" TMPDIR="$T" DISABLE_AUTOUPDATER=1 \
    CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 timeout -k 5 "$left" claude "$@" > "$T/out" 2> "$T/err"
```
**Move:** Trace the resource lifecycle
**Classification:** Micro / Cold path that blocks an interactive launch, hence Low and not Informational
**Confidence:** High for the script on a terminal (executed); Medium that unit 2 meets it, because that depends on how it calls the script
**Baseline:** 6.6 s from Ctrl-C to exit, with `CC_MOD_CHECK_TIMEOUT=8` and a hanging stub on a pty (this review's probe)
**Legibility-target:** for-author

- **Cause:** `timeout` puts itself and `claude` in their own process group, so a terminal's Ctrl-C reaches only the script's shell. Bash then waits for its child.
- **Effect:** the check ran on to its limit and exited 3, "out of time". At the shipped limit that is up to 65 s in which the user cannot cancel.
- **Killing the script has a related effect:** TERM or HUP to the script removed the temp dir but left the `claude` stub running. It stays until `timeout`'s own limit, so the orphan is bounded.
- **When it applies:** if `probe_mods` gives the script a terminal. If it captures the output, as DOC:260's test for the `LOADED` line implies, there is probably no terminal. Ctrl-C would then stop the host side and leave a bounded orphan in the container. I could not test that, as there is no devcontainer CLI here.

**Recommendation:** Use `timeout --foreground -k 5`. With that one change the same probe ended 0.0 s after Ctrl-C with no temp dir left, and a real `--control` run still exited 0. The trade-off is that `--foreground` does not time out grandchildren of `claude`, so unit 1 should keep its hang test. A bats case could assert the flag.

#### 2. The launch cost is a stated hypothesis that unit 2 makes unobservable

**Severity:** Low
**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:261` (with `:169` and `:89`)
**Evidence:**
- `:261` "**It prints one line before it starts,** because a stalled check takes up to 65 seconds, and nothing more on success."
- `:169` "Hypothesis: it adds under 5 seconds to a launch and never fires without a real change in Claude Code."
- `:89` "Time through `devcontainer exec` is not measured."

**Move:** Price the deployment environment
**Classification:** Micro / Cold path that blocks an interactive launch
**Confidence:** High
**Baseline:** 0.61 to 2.01 s untraced in the sandbox (this review), against 0.48 to 0.63 s in `results/mod-check-cases.txt`; no container measurement exists
**Legibility-target:** for-author

This adds to the fact-check's DOC:133 item. The sandbox numbers are warm ones. The case that matters is the first launch after a recreate or an update, when a 326 MB binary is read cold, plus one more `devcontainer exec` round trip. The script already prints its own time (CHK:75, :79), but unit 2 discards it. So nobody can see the 5-second hypothesis fail, or see the check drift towards its 60 s limit, where it would start refusing launches.

**Recommendation:** On success, have `probe_mods` pass through the script's own line, "refused all four planted mods (N s)". That also makes the DOC:133 hypothesis true as written.

#### 3. Each refresh of Claude Code also re-runs the elan layer

**Severity:** Informational
**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:221`; `devcontainer-config/Dockerfile:411` and `:465-479`
**Evidence:**
- DOC:221 "Add `ARG CLAUDE_CODE_REFRESH=<date>` above the install `RUN`, use it in that command"
- Dockerfile:411 `RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}`
- Dockerfile:477 `for tc in ${LEAN_TOOLCHAINS}; do elan toolchain install "$tc"; done && \`

**Move:** Question the cache
**Classification:** Micro / Cold
**Confidence:** High on the layer order (read); the time is unknown
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-author

The elan `RUN` sits below the install, so every new refresh date downloads elan again, and every toolchain in `LEAN_TOOLCHAINS`. That list is empty today, so the cost is one small download. If it is ever filled, a "one-word edit" becomes a much larger download. The heavy layers (Android, Rust, .NET) sit above the install and stay cached. Each refresh also adds a new install layer of about 312 MB (the package's size here) until the old one is pruned.

**Recommendation:** Put the `ARG` directly above the install line, not near the top of the file, or it would invalidate the heavy layers too. Nothing else is needed while `LEAN_TOOLCHAINS` is empty. If it is filled, move the install below elan. One sentence in unit 1's guide text covers this.

**Coverage note (for-orchestrator-synthesis), not a finding.** The sketch puts both build checks after `CC_CONFIG_HASH`, so they re-run for each new pair of config hash and egress profile. At the times above that is a few seconds per rebuild, and the payload they need is only copied in at that point. I would not move them.

## Endorsements (evidence-gated)

- One deadline covers both `claude` calls: `left=$((LIMIT - SECONDS))` is recomputed on each call. `[read: runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:52-63]`
- Calling the check once, outside `probe_boundary`, avoids a second run and a firewall flush after a refusal, because `main` re-runs `init-firewall.sh` and re-probes whenever that function fails. `[read: devcontainer-config/cc-isolated.sh:997-1015]`
- The 60 s limit leaves wide room on a warm cache: the slowest stored run is 3.4 s, traced. Whether it does on a cold first launch is open. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Ctrl-C does not stop a stalled check on a terminal | Low | CHK:55-56 | High (script), Medium (launcher) |
| 2 | Launch time is a hypothesis that unit 2 hides | Low | DOC:261, :169 | High |
| 3 | A refresh also re-runs the elan layer | Informational | DOC:221; Dockerfile:411, :465-479 | High |

## Overall Assessment

Nothing here blocks landing, and nothing is structural. The check is small and fixed in size, and it cleaned up in every run except when the script itself was killed with KILL, which left one temp dir. The change most worth making is `--foreground` in unit 1. The second is to let unit 2 show the time the script already prints, since cold and in-container times can only come from real launches.

## Goal-Alignment Note

- **Success criterion:** "every performance or resource problem that should change units 1 or 2 is named with a severity and location, or the report says there is none."
- **Answered:** yes. Finding 1 changes unit 1, finding 2 changes unit 2, and finding 3 adds one sentence to unit 1's guide text. Build cost, launch cost, time limit, cleanup and layer design were each reviewed.
- **Out of scope:** real image build time, `devcontainer exec` time and cold-cache time, none of which can be measured in this sandbox; verdict correctness (the `tail -n 1` gap); security of the refused mod's code.
- **Escalate:** to whoever writes the unit 2 brief: say whether `probe_mods` captures the script's output or gives it a terminal, because that decides whether finding 1 reaches the user.

My probes are stopped, and I changed no repo file. During the review `git status` showed three modified `docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-22-mod-gap-design.md` files, which are not mine.
