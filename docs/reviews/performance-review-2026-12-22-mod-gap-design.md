Commit: f5788ccc

# Performance Review — branch `research/mod-gap-design` (mod check at image build and launch)

**Scope:** `git diff main...HEAD`, judged as a design for shipped code: `cc-mod-check.sh.txt`, the Dockerfile sketch and the unit 2 plan. Also read: `probe_boundary` and the launch path of `cc-isolated.sh`, `Dockerfile`, and parts of `init-firewall.sh`.
**Date:** 2026-12-22
**Based on:** merged fact-check results (three replicates at f5788ccc) in `critic-shared.md`

DOC = `docs/working/research-2026-12-22-mod-gap-design.md`. SKETCH = `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt`.

My timings are from this sandbox: Claude Code 2.1.354, untraced, warm file cache, load average about 30. No Docker here, so nothing was timed through `devcontainer exec` or in a real image build.

## Data Flow and Hot Paths

The check starts `claude` three times in sequence: `--version`, `plugin validate`, then a logged-out `-p`. It runs in three places:
- twice per image build;
- once per launch, before the user gets a prompt;
- a second time on any launch where the first `probe_boundary` fails.

This is a cold path (startup), but at launch it blocks an interactive user. N is fixed: two mods, three processes. Nothing grows with data.

| Case | Cost of the check | Source |
|---|---|---|
| Normal, no managed file (`--control`) | 0.97–1.07 s | measured, 3 runs |
| Normal, refused (option passed by launch flag) | 0.76–0.90 s | measured, 3 runs |
| Phases of a run | `--version` ~0.02 s, `validate` ~0.52 s, `-p` ~0.42 s | measured, 3 runs |
| Refusing launch (a mod loaded) | 2 checks + a full firewall re-run + 2 rounds of the other probes | read from `main` |
| Stalled, only `-p` hangs | 1 × limit = 60 s per check | measured as 2.0 s at a 2 s limit |
| Stalled, every `claude` call hangs | 2 × limit = 120 s, or 130 s if TERM is ignored | measured as 4.0 s and 15.2 s at a 2 s limit |
| Stalled, worst sequence (`--version` and `-p` hang, `validate` ends just inside its limit) | up to 3 × 65 = 195 s | derived from `timeout -k 5 … 60` |

The normal case is cheap. The refusing and stalled cases need design changes.

## Findings

#### A refused or stalled mod check re-runs the firewall, which cannot fix it

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:251`; `devcontainer-config/cc-isolated.sh:997-1014`
**Move:** Work that moved to the wrong place; contention point
**Classification:** Macro (whole-step repetition with a side effect on shared state) / Cold path that blocks an interactive launch
**Confidence:** High on the control flow; Medium on the effect on a second session (read, not run)
**Legibility-target:** for-author
**Baseline:** no baseline available — flagged as speculative (`init-firewall.sh` was not timed)
**Evidence:**
> DOC:251: "A refusal makes `main` re-assert the firewall and probe again, so the check runs twice before the launch stops: harmless, and a few seconds."

> cc-isolated.sh:997-998: `if ! probe_boundary "$ws"; then` / `echo "Re-asserting firewall via baked init-firewall.sh, then re-probing …"`

> cc-isolated.sh:1007: `if ! devcontainer exec "${dc[@]}" sudo /usr/local/bin/init-firewall.sh; then`

- **The estimate leaves out the largest unknown.** `init-firewall.sh` resolves the allowlist, fetches GitHub's ranges (`--max-time 15`), restarts dnsmasq and runs several curl probes that are each allowed 15 s. "A few seconds" counts only the second mod check.
- **It is not clearly harmless.** The script flushes the live ruleset (`iptables -F`, lines 779-783) and fails closed. If another terminal has a session in the same container, a mod-check refusal interrupts that session's network. A transient failure during the re-run would leave that session with no network at all.
- **It buys nothing.** Whether a mod loads does not depend on the firewall, and the check attempts no connection. A real refusal gives the same answer twice.

**Recommendation:** Unit 2 should keep the mod check out of the firewall retry. Either run it once in `main` after `probe_boundary` has passed, or give `probe_boundary` a separate return status for "only the mod check failed" that stops without the re-run. `--probe-only` must run it too, because `rebuild_hint` relies on that path. If it moves to `main`, `record_verified_live` must not record the config until the check passes. Add a bats case that a mod-check refusal never calls `init-firewall.sh`.

#### A stalled check can hold a launch for 2 to 6.5 minutes with nothing on screen

**Severity:** Medium
**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:24-31`; `docs/working/research-2026-12-22-mod-gap-design.md:167,251`
**Move:** Hidden multiplications
**Classification:** Macro (timeout × calls × retries) / Cold path that blocks an interactive launch
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** 15.2 s for one check at `CC_MOD_CHECK_TIMEOUT=2` with a stub that ignores TERM (my run, 2026-12-22)
**Evidence:**
> SKETCH:26: `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 timeout -k 5 "${CC_MOD_CHECK_TIMEOUT:-60}" claude "$@"`

> SKETCH:28: `v=$(run --version 2>&1 | head -1)`

This extends the fact-check's "a minute or more per probe".
- **The limit is per call, not per check.** The `--version` exit status is discarded, so a `claude` that hangs there goes on to hang in `validate` as well.
- **`main` then repeats the whole check.** That gives 120 s when only `-p` stalls, and up to 390 s in the worst sequence, plus the firewall re-run each time.
- **The user sees nothing.** The script prints only at the end, so a stalled launch looks like a hung launcher and invites a Ctrl-C.
- **The limit is loose.** 60 s is more than 50 times the normal time of the whole check.

**Recommendation:**
- Use one deadline for the whole check, for example 60 s shared by the three calls.
- Stop with exit 3 at the first call that times out (124 or 137), including `--version`.
- Print one line before starting, such as "checking that planted mods are refused (about a second, at most 60 s)".
- With the previous finding fixed, the worst stall drops from about 390 s to about 65 s. I would not go far below 60 s without a cold-start measurement, because a false refusal costs more than a slow one.

#### Fixing the launch-check blind spot needs no extra session

**Severity:** Informational
**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:31-42`
**Move:** Price the deployment environment (cost of the likely fix)
**Classification:** Micro / Cold path
**Confidence:** High for 2.1.354; Low that the log wording survives updates
**Legibility-target:** for-author
**Baseline:** 824 ms mean for a refused check with a debug log (my 3 runs, 2026-12-22)
**Evidence:**
> SKETCH:31: `run -p hi --output-format json --tools "" --strict-mcp-config --plugin-dir "$T/m1" --settings "$T/live.json" > out.json 2> err.txt`

The fact-check found that launch mode reports "refused" when the mod loads but its file write fails. Adding `--debug-file` to the session that already runs gives positive evidence of refusal at no visible cost: 806, 812 and 853 ms with it, against 777, 763 and 904 ms without. The log was 39 KB. With the long-id option passed through `--managed-settings`, it named both refusals:

> `plugin.register: cc-probe-m1 (user, cc-probe-m1@inline), judged by cc-plugin-sec-default: hooks module left out by cc-plugin-sec-default`

> `plugin.register: cc-probe-m2 (user, cc-probe-m2@skills-dir), judged by cc-plugin-sec-default: hooks module left out by cc-plugin-sec-default`

**Recommendation:** Unit 1 can require a "left out" line for each probe mod before exit 0, and return exit 3 when the lines are missing. Cost is no reason to skip this. The trade-off is that a changed log message would refuse launches until the script is updated. The image build would catch that only for the version in the image. I tested the flag, not the file; the first build would confirm the file gives the same lines.

#### The "under 5 seconds" hypothesis has no measurement behind its two unknown parts

**Severity:** Informational
**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:88,167`
**Move:** Price the deployment environment
**Classification:** Micro / Cold path
**Confidence:** Medium
**Legibility-target:** for-author
**Baseline:** 1.07 s, slowest of my 3 warm untraced `--control` runs, 2026-12-22
**Evidence:**
> DOC:88: "Time through `devcontainer exec` is not measured."

> DOC:167: "Hypothesis: it adds under 5 seconds to a launch and never fires without a real change in Claude Code."

- **Warm cost fits easily.** It leaves about 4 s of headroom.
- **Two parts are unmeasured:** one more `devcontainer exec` round trip (the launch already makes 8 before `claude`: one config match and seven probes), and the first read of a 326 MB `claude` binary after a host or VM restart. Much of that read is probably moved forward from the session start that follows, not added.

**Recommendation:** Have the script print its own elapsed time on its result line. The first real launches then test the hypothesis with no owner chore.

#### Both build steps re-run for every project and every re-bless

**Severity:** Informational
**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:200-211`; `devcontainer-config/Dockerfile:481-492`
**Move:** Hidden multiplications
**Classification:** Micro / Cold path
**Confidence:** Medium (read from layer order, no build run)
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** about 1.0 s per check, my warm sandbox runs, 2026-12-22
**Evidence:**
> DOC:200: "a sketch, to go after the payload is made root-owned, which is where the file ends today"

> Dockerfile:481: "# --- Everything below is per-project. Keep it LAST."

The steps sit below the per-project `CC_EGRESS_PROFILE` and `CC_CONFIG_HASH` arguments, so they are not shared between projects. That is roughly 2 s per project per re-bless, plus layer overhead. A stalled build step ends within 195 s and fails the build.

The install-line change (DOC:216) sits below the Android, Rust and .NET layers. It should rebuild only Claude Code, elan and the per-project tail.

**Recommendation:** Keep the placement. Moving the steps higher would save seconds and lose the re-check on each re-bless.

## Endorsements (evidence-gated)

- The check removes its temp directory through an `EXIT` trap on its normal, refusing and cannot-tell exits. `[read: runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:14-46]`
- The planned install-line change leaves the large toolchain layers above it (Android, Rust, .NET) cached. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Refusal re-runs the firewall, which cannot fix it | Medium | DOC:251; `cc-isolated.sh:997-1014` | High (flow), Medium (second session) |
| 2 | Stalled check holds a launch 2 to 6.5 minutes, silently | Medium | SKETCH:24-31; DOC:167,251 | High |
| 3 | Blind-spot fix needs no extra session | Informational | SKETCH:31-42 | High for 2.1.354 |
| 4 | "Under 5 seconds" is unmeasured where it matters | Informational | DOC:88,167 | Medium |
| 5 | Build steps re-run per project and re-bless | Informational | DOC:200-211 | Medium |

## Overall Assessment

The normal case costs about a second per launch and about two per build, which is no reason to change the choice of control. The problems are in the failure paths, and both can be fixed inside the planned units. The most important is unit 2's plan to put the check inside the `probe_boundary` retry: it repeats a result that will not change and flushes a live firewall for a cause unrelated to the network. Next is a single deadline and a progress line for the check. DOC:251 should be corrected for both. Real `devcontainer exec` and cold-start times need a host run; having the script print its elapsed time would collect them.

## Goal-Alignment Note

- **Success criterion:** "a performance review structured per the performance-reviewer skill, returned in the final message."
- **Answered:** the added cost per launch and per image build, in the normal, refusing and stalled cases. Normal and stalled check times were measured. The refusing-launch and build totals were derived from the code.
- **Out of scope:** real image builds and `devcontainer exec` timing (no Docker here); `init-firewall.sh` run time; correctness of the control itself.
- **Escalate:**
  1. To security-reviewer: finding 3's "left out by cc-plugin-sec-default" log lines are a candidate fix for the launch-check defect. They were seen with the launch flag, not the file.
  2. To the orchestrator: finding 1 changes where unit 2's check goes, so unit 2's file table and test list (DOC:246-251) need updating with it.
  3. Process note: a hook refused my first command for the debug-log probe because it named the managed-settings option near policy-file text. I ran the probe from a script file in my scratch directory, the route the hook's message gives for read-only checks. It wrote only there, and no probe process is left running.
