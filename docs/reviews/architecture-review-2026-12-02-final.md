Commit: 201a4f87

# Architecture Review: feat/runtime-log-trigger-route (final confirming pass)

**Scope:** `git diff de858aa0...201a4f87` excluding docs/reviews: new `scripts/lib/runtime-log.sh`, its loader and dispatch in `scripts/dev-cycle.sh` section 2, `skills/dev-cycle/SKILL.md` step 2, `test/scripts/dev-cycle-runtime-log.bats`, the research doc, and the branch's commit messages. Writers read for context: `devcontainer-config/cc-sni-proxy.py`, `devcontainer-config/init-firewall.sh`.
**Date:** 2026-12-02
**Based on:** `docs/reviews/code-fact-check-report.md` (merged, k=3) and the escalations in the shared review context; earlier passes `docs/reviews/architecture-review-2026-12-02.md` and `-pass2.md` (context).
**Severity mapping:** Structural = Must Fix, Coupling = Must Address, Minor/Informational = Consider. **Legibility-target** names the reader who must be able to see the rule or the dependency after the fix.

Trigger categories: module structure (a new lib) and a cross-cutting concern (a read outside the repo, wired into the digest's composition root). Both apply, so this is a full review.

Trust-boundary cross-reference: the newest security review for this branch is `docs/reviews/security-review-2026-12-02-pass2.md` (Commit: `a8978063`; it predates this diff's last fix commit `d3662b70`, so its boundaries may be stale). Its map has B1 (proxy log → `rt_open` → awk → digest text), B2 (pins file → `rt_open` → awk pin table), B3 (record trigger text → substring test → whether `rt_section` runs), B4 (caller environment → section-2 `source` → dispatch) and B5 (digest output → `scrub_reexec`). No finding below moves a crossing. F1 sits on B1/B2's read stage and notes this under its recommendation.

## Dependency Map

- `scripts/dev-cycle.sh` is the digest's composition root. At the top of section 2 (`:296-304`) it clears `RT_LOG`/`RT_PINS`, sources `lib/runtime-log.sh` once if it is a regular, non-symlinked file that parses, and records the result in its own flag `rt_loaded`. Inside the per-record loop (`:343-346`) it captures the trigger text once and calls `rt_section` only when `rt_loaded` is set and the text contains the lib's `RT_LOG`. Dependencies point from the orchestrator to the lib; the lib calls nothing in the repo.
- `lib/runtime-log.sh` exposes two constants (`RT_LOG`, `RT_PINS`), one entry point (`rt_section`) and two helpers (`rt_open`, which leaves an fd in `RT_FD` or a reason in `RT_WHY`, and `rt_refused`). It depends on bash, `stat`, `cat`, awk, and on `sort | cut | head` spawned from inside the awk program.
- Data dependencies run outward to two files that other subsystems own: the proxy's log format (`cc-sni-proxy.py` `log()`/FAIL f-string) and the resolver's `host-record=` lines (`init-firewall.sh` `compose_dnsmasq_conf`). Those writers do not depend on the lib. The tie is a bats case that greps the writers' format strings, plus runtime counts of unrecognised lines on both sides.
- `skills/dev-cycle/SKILL.md` step 2 is the policy reader: it maps the lib's classes and bold lines to fired / not fired / cannot tell.

Both pass-2 Coupling findings are fixed as claimed. F1 (dispatch keyed on `RT_LOG`) is now keyed on the caller-owned `rt_loaded`, and the lib-missing bats case exports `RT_LOG` (`:147-156`). F2 (no pins-side tripwire) is fixed: the summary prints `Pins read: N`, with a bold "cannot tell" when FAIL lines meet zero pins (`runtime-log.sh:95-97`, bats `:166-171`).

## Findings

#### F1. The lib's "never a partial zero" guarantee depends on the caller's `pipefail`, and the awk-spawned sort pipe is not covered by it

**Severity:** Minor
**Location:** `scripts/lib/runtime-log.sh:57-62` and `:103-104`; caller option at `scripts/dev-cycle.sh:111`
**Move:** 3 (module boundary: an unstated precondition), 7 (coupling to caller state)
**Confidence:** High (executed; output in the scratch dir `arch/probe-pipefail.txt`)
**Legibility-target:** the next caller or maintainer of `rt_section`, who reads the lib header for its contract and finds no shell-option precondition

Evidence:
```bash
# runtime-log.sh:57-62
  # One stream, read straight from the checked fds: the pins, a lone US
  # (\037) line, then the log. The summary (about 40 lines) prints only if
  # every read and awk succeeded; otherwise the refusal, never a partial zero.
  # Pairs sort by class rank, so the trigger's pairs are listed first.
  local out
  if ! out="$( { cat <&"$pfd" && printf '\n\037\n' && cat <&"$lfd"; } | LC_ALL=C awk '
```
```awk
# runtime-log.sh:103-104
      for (k in by) { nk++; split(k, K, " "); print rank[K[1]] "\t- " k ": " by[k] | "sort | cut -f 2- | head -n 30" }
      close("sort | cut -f 2- | head -n 30")
```
Probe: the lib sourced directly with a `cat` shim that exits 1 and a log holding one unpinned FAIL line. Under `set -euo pipefail` it prints the bold "**Runtime evidence was NOT read** — … a read or awk failed partway." Under `set -eu` it prints `FAIL lines: 0 of 0 lines. unpinned …: 0; … Pins read: 0 host-record line(s).` This is the zero the brief forbids, and nothing in bold marks it (the no-pins line needs `fails > 0`). The `if !` test sees only the pipeline's status, which without `pipefail` is awk's. Separately, with `pipefail` on and a `sort` shim that exits 3, the summary still prints `unpinned …: 1` and the pair list is dropped without a word. The counts survive, so the verdict does not change. But the comment's "every read … succeeded" does not cover that subprocess.

The only caller sets `pipefail` at `dev-cycle.sh:111`, 185 lines before the `source`, and the refusal test (`bats:173-182`) runs under `set -euo pipefail`. So nothing is wrong today. The point is the boundary. The lib's header lists its other contract points: fixed paths, the refusal shape, the test overrides. This one is not stated anywhere. It lives in the caller's global options, and a second caller (a standalone runner, or a test sourcing the lib without the option) would reintroduce the silent zero, with the comment still claiming otherwise.

**Recommendation:** Make the guarantee local to the lib: `local -; set -o pipefail` at the top of `rt_section` (bash 4.4+, already relied on by `{RT_FD}`), or test `PIPESTATUS` after the assignment. Optionally, have the END block check `close(...)`'s return and print a bold line when the pair list's pipe fails. Either is a one- or two-line change inside B1/B2's read stage that moves no crossing. Calling it out in the header ("relies on the caller's pipefail") is the minimum.

#### F2. `no-pin` cannot separate a zone name from an exact name that has no pin, because that fact lives in a file outside the lib's two inputs

**Severity:** Informational
**Location:** `scripts/lib/runtime-log.sh:89` and `:95`; `skills/dev-cycle/SKILL.md:623-624`
**Move:** 2 (responsibility boundary: where the verdict policy lives)
**Confidence:** Medium
**Legibility-target:** the cycle deciding decision 039's trigger from a `no-pin` count, and the author of any third input

Evidence:
```awk
# runtime-log.sh:89
      else if (!(name in named)) c = "no-pin"
```
```text
# SKILL.md:623-624
zero fires the trigger; `pinned` is residual 1 (a dead pin), not the trigger; `no-pin` (a
zone name, or a name never pinned) is evidence only.
```
```text
# decision 039, ## Revisit triggers
shows `FAIL sni=<exact name>` for an address that is NOT among that name's `host-record` lines
```
Exact names and `.zone` entries are told apart only by the proxy's allowlist (`cc-sni-proxy.py:137-156`), which the lib does not read. So `no-pin` merges two cases: a zone name, which is outside the trigger, and an exact name with zero `host-record` lines, where the literal reading of the trigger would fire. The lib's printed label is honest ("a zone name, or one not pinned"). The policy call that both are "evidence only" is made in the skill text. That call follows the record's own rationale ("That would mean the pin is not being served", which presumes a pin) rather than its literal wording. Architecturally this is the cost of the two-file boundary, and the split is clean: the lib classifies, the skill decides. Whether the policy reading is right belongs to the orchestrator, per the escalation.

**Recommendation:** No change for this unit. If the orchestrator rules that an exact never-pinned name fires the trigger, the structural fix is a third fixed input (the proxy's allowlist), read through `rt_open` like the other two. That fix would also argue for pass 2's F3 (awk file operands instead of an in-band separator).

#### F3. Residual size and duplication: `dev-cycle.sh` +17 lines, a fourth hand-written lib-loader guard, and one rewrapped header line

**Severity:** Informational
**Location:** `scripts/dev-cycle.sh:94-98`, `:296-304` (compare `:651-657`, `:755-763`)
**Move:** 2; S8 (small units)
**Confidence:** High (counted)
**Legibility-target:** the next author adding a lib-backed digest section

Evidence: `git show de858aa0:scripts/dev-cycle.sh | wc -l` gives 784 and the branch gives 801. The loader is the `-f`/`! -L`/`bash -n`/`source` idiom a third time at section level (6b and 7b carry the others), now with its own `rt_loaded` flag. Header line 98 is 123 characters against its 68-79-character neighbours:
```text
# Section 6b lists each first-parent commit in the window that changes skills/, workflows/, scripts/ or hooks/ and is not a
```
**Recommendation:** Rewrap line 98 when the file is next touched. A shared `load_lib NAME BANNER` helper for the three loaders belongs to a cleanup unit, not this one. S8's no-growth list does not name `dev-cycle.sh`.

#### F4. The research doc's Plan still describes the pre-review module surface

**Severity:** Informational
**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:44`
**Move:** 3 (the module's documented public surface)
**Confidence:** High
**Legibility-target:** a reader who opens the research doc to learn the lib's interface

Evidence:
```text
2. `scripts/lib/runtime-log.sh` with `rt_read` and `rt_section`; `dev-cycle.sh` sources it after a record whose trigger names the log, and says "NOT read" if the lib is missing or does not parse.
```
The shipped surface is `rt_open`/`RT_FD`, and the lib is sourced once at section level. The "Review round 1/2" sections below the Plan record both changes, so the doc is accurate as a history. Only the Plan line reads as current.

**Recommendation:** Add "(superseded: see Review round 1)" to step 2, or leave it, since a reader of the whole doc is not misled.

## What Looks Good

- **The caller owns its load state.** `rt_loaded` replaces the pass-2 sentinel, `unset RT_LOG RT_PINS` keeps an ambient value from reaching the dispatch, and the bats case exports `RT_LOG` with the lib removed and counts the NOT-read line exactly once. The B4 input the security review added no longer decides dispatch.
- **Both sides of the content coupling now have a runtime tripwire.** The log side counts and quotes lines in none of the proxy's shapes. The pins side prints `Pins read: N`, and a bold cannot-tell line appears when FAILs meet zero pins. This separates "no pins configured" from "pins not recognised" without refusing the writer's legitimate empty case.
- **Output is all-or-refusal at the section level.** The summary is captured and printed only after the pipeline succeeds (given F1's precondition), so a failure partway can no longer leave a zero summary above a dead digest.
- **Narrow, fixed surface.** Repo text decides only whether the section runs, never what it reads. The two paths are constants. Text streams from fds checked after the open and never passes through the caller. Every refusal shares `rt_refused`'s shape, and the skill names the same classes and strings the lib prints.
- **The separator decision is recorded.** The in-band `\037` was kept with a stated reason in the commit body and the research doc (a collision turns into loud "other" lines; the root writer cannot emit one). That is a proportionate close of pass 2's Minor F3.
- **Enforcement file untouched.** `cc-sni-proxy.py` is not edited for a comment. The writer-strings bats case is the tie that fails.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | "Never a partial zero" depends on the caller's `pipefail` (probe: `FAIL lines: 0 of 0` without it); the awk-spawned sort pipe is unchecked | Minor | `scripts/lib/runtime-log.sh:57-62,103-104` | High |
| F2 | `no-pin` merges zone names and exact never-pinned names; telling them apart needs the proxy allowlist, a third input | Informational | `scripts/lib/runtime-log.sh:89`; `skills/dev-cycle/SKILL.md:623-624` | Medium |
| F3 | `dev-cycle.sh` +17 lines, a fourth loader guard, one 123-char header line | Informational | `scripts/dev-cycle.sh:94-98,296-304` | High |
| F4 | Research doc Plan names the pre-review `rt_read` surface | Informational | `docs/working/research-2026-12-02-runtime-log-trigger-route.md:44` | High |

## Overall Assessment

The branch keeps the system's structure sound and leaves it clearer than the first pass found it. Its parts are a single-purpose lib with a fixed, read-only surface, a section-level load in the shape the digest's other lib-backed sections use, a dispatch the caller owns, and tripwires on both sides of the content coupling to the image's writers. Nothing is Structural or Coupling, so no rubric row is Must Fix or Must Address. The most important remaining concern is F1. The lib states its no-zero guarantee as its own but gets it from the caller's `set -o pipefail`. That is harmless with today's single caller, and a one-line `local -; set -o pipefail` would make the contract self-contained. F2 is a policy question for the orchestrator, not a structural defect. F3 and F4 are housekeeping.

## Goal-Alignment Note

The goal is a readable route for decision 039's revisit trigger: the fixed proxy log, classed against the fixed pins, and never reporting an unread or unrecognised input as zero. At `201a4f87` the route meets that goal through the shipped entry point (`dev-cycle.sh`, which runs under `pipefail`). Every file-level refusal, a missing lib, an ambient `RT_LOG`, a failed read or awk, a pins-format skew, address-less FAILs and unknown line shapes all surface in bold with a verdict. The remaining gaps sit outside the shipped path. F1 is the one way the lib, sourced on its own without `pipefail`, could still print the forbidden zero. F2 is a reading of the trigger's wording that the orchestrator owns. Neither needs to block the merge. F1 is worth one line if the branch gets another commit.
