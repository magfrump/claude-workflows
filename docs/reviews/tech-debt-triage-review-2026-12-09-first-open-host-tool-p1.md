Commit: 90b2e60d

# Tech-debt triage: feat/first-open-host-tool, pass 1

Scope: `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 90b2e60d (two commits: 4d48214a, 90b2e60d). Files: `devcontainer-config/cc-first-open.sh` (399 lines), `test/cc-first-open.bats` (392), `docs/working/research-2026-12-04-first-open-check-build.md`, `docs/working/research-2026-12-09-first-open-host-tool.md`. Inputs: the shared review block and the fact-check report's "Claims Requiring Attention" (`docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p1.md:623`).

Settled, not re-raised: override-log rows 2026-12-07 for `feat/first-open-check` (`docs/reviews/override-log.md:1095-1107`). Those cover A11 (four names), A20/C9 (allowlists pinned to Claude Code 2.1.336), C10 (two lists for `find` and `case`, jq in bash strings, a file near 400 lines, the host-tool list in several places) and C11 (front-matter line regex). D2 below touches the 400-line cap. It is raised only for new evidence C10 did not have: the file is now at 399 lines, and this pass's fact-check found comment fixes that have to fit in it.

---

## D1. An inert tool on main, waiting for unit 2

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:3-5`; `docs/working/research-2026-12-04-first-open-check-build.md:165-174` (§9 "What the second unit wires")
**Evidence:**
```
# NOT YET WIRED: nothing sources or runs it and install.sh does not ship it. The
# second unit (Q-435 [3]; research doc §9) makes it a host tool (decision log row 71):
# installed by PAYLOAD, hashed by the bless, checked by cc-isolated.sh before sourcing.
```
```
**What the second unit wires** (all at facc8648, `git diff 22e0d3bb facc8648 -- <path>`):

- `devcontainer-config/cc-isolated.sh` (+16 / -5): ...
```
**Confidence:** High. The header and §9 say the tool is inert. `docs/roadmap.md:54` tracks unit 2 ("briefed once unit 1 merges").
**Legibility-target:** for-orchestrator-synthesis
**Nature:** structural. The code ships without a caller, which is the owner's choice (Q-435 [3], split).
**Cost of Deferral:** `+1 stale wiring reference per main commit that touches cc-isolated.sh, install.sh or hooks/live-verify-gate.sh`. §9 tells the reader to take the wiring from `git diff 22e0d3bb facc8648`, and that diff moves further from main with every such commit. One count has already drifted: fact-check Claim 15 found `cc-isolated.sh` at +19 / -8, not the +16 / -5 that §9 says.

### Carrying Cost: Low
Main runs nothing new, so the tool costs nothing at run time. Its tests source `cc-isolated.sh` for `scan_vis` and `projects_dir`, so if main renames or changes either one, the fast suite fails. That catches interface drift. The cost that remains is the unit-2 handoff: §9 is a recipe pinned to an old base, and it goes stale as main moves. The roadmap entry keeps the debt visible, and FP-132/FP-075 (a mechanism inert in every reachable case) is answered by the header.

### Fix Cost
- **Scope:** cross-cutting. The fix is unit 2 itself: `cc-isolated.sh`, `install.sh`, the hook, three test files and the guide.
- **Effort:** days (one brief and one review loop).
- **Risk:** medium. Unit 2 replays the wiring against a moved main, and changes to the enforcement files need the owner's host check.
- **Incremental?** no. Unit 2 is the coordinated change.

### Urgency Triggers
- Unit 2 is not briefed within one or two dev-cycle iterations after this merge, because the roadmap makes the briefing conditional and nothing else watches for it.
- A main commit touches `host_tool_files()` in `cc-isolated.sh` or `hooks/live-verify-gate.sh`'s `host_tools`. §9's wiring then needs re-deriving instead of copying.

### Recommendation

**Recommendation:** Carry intentionally

The debt is the owner's chosen shape, it is tracked (`docs/roadmap.md:54`), and it is inert at run time. Fixing it means landing unit 2, which is already the plan. Fix §9's +16 / -5 count now (D3) so the handoff starts accurate.

---

## D2. No line headroom left under the ~400-line cap

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh` (399 lines); `docs/working/research-2026-12-09-first-open-host-tool.md:20`
**Evidence:**
```
- **Header:** says "NOT YET WIRED" and points at §9; reworded to keep the tool at 399 lines (S8's ~400 cap).
```
`wc -l devcontainer-config/cc-first-open.sh` at 90b2e60d: `399`. `docs/constraints.md:22`: "S8: Keep units small and dependency-free: under the ~400-line cap (log row 62)".
**Confidence:** High for the count. Medium for the claim that the comment fixes in D3 need more than one line: claims 5 and 7 fit on their existing lines, but claim 6 (the `fo_screen` read) and claim 17 (the anchoring reason) may each need a line, or a code change.
**Legibility-target:** for-orchestrator-synthesis
**Nature:** structural (size budget).
**Cost of Deferral:** `+1 line over the cap per comment or behaviour fix that cannot be reworded in place`. Each review pass so far has added at least one comment correction (pass 2: A7-A10; pass 3: A16-A19; this pass: D3).

### Carrying Cost: Medium
At 399 lines, each fix either goes over S8 or squeezes a comment shorter, and the header has already been squeezed once. That tradeoff is how comment drift gets accepted ("it doesn't fit"). C10 recorded "file near 400 lines" at 398 lines with a check at each change. What is new here: the margin is 1 line, and four fact-check comment items (D3) are open against this file now. Relief is scheduled: when unit 2 wires the tool, it deletes the three-line NOT-YET-WIRED header (`:3-5`), so the file regains a few lines.

### Fix Cost
- **Scope:** localized, comments only (or a split of the file, which C10 calls its own unit).
- **Effort:** hours.
- **Risk:** low. Comments only. Any code change for claim 6 or 17 has to come with a test.
- **Incremental?** yes.

### Urgency Triggers
- This pass's fix round. If D3's fixes cost more than one net line, S8 is breached at review time, not later.
- Unit 2 frees the header lines; after it lands, the pressure goes back to what C10 recorded.

### Recommendation

**Recommendation:** Defer and monitor

Do not split the file now (C10 stands). In this pass's fix round, net-count the lines of D3's comment fixes. If they go past 400, either move claim-13 wording to unit 2 (D3 explains why it becomes true there) or file a waiver line under S8, instead of cutting more from the header. Revisit when unit 2 lands.

---

## D3. Comment and doc drift the fact-check found

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:16-18`, `:27`, `:29`, `:113-118`, `:344`, `:347`, `:392`; `docs/working/research-2026-12-04-first-open-check-build.md:133`, `:135`, `:167`; `docs/working/research-2026-12-09-first-open-host-tool.md:13`
**Evidence:**
```
FO_MAX_READ="${FO_MAX_READ:-67108864}"  # size of any other file the check reads
FO_TIMEOUT="${FO_TIMEOUT:-60}"          # seconds for each walk, and for the reads after
# them (checked between files and records; FO_MAX_READ bounds any single read)
```
```
# when the checkout holds no settings file, .mcp.json, skill, subagent, command or
# workflow (instruction files alone do not count), or when the owner acknowledged
```
```
# fo_launch WS PID: called by the launch action before the container starts. Sets
# shellcheck disable=SC2034  # FO_CLAUDE is read by cc-isolated.sh
  # Each step checked: the launcher calls this left of `||`, where errexit is off.
```
```
    if [[ -n "$t" && "$t" != [-/@]* && "$t" != *://* ]]; then FO_BAD+=("$2: $3 (a relative path follows the session's current directory; anchor it at \"\$CLAUDE_PROJECT_DIR\")")
```
```
    "$FO_JQ" . "$FO_WS/$f" 2>/dev/null | scan_vis \
```
(`:339`, inside `fo_screen`, which runs after the `FO_END` deadline and is not checked against it.)
**Confidence:** High. Every item is a fact-check verdict (Claim 15 Stale; Claims 3, 5, 6, 7, 13, 16, 17, 19, 23 Mostly accurate). None is Incorrect.
**Legibility-target:** for-author
**Nature:** documentation drift, mostly in a security-relevant file. Claims 6 and 17 also describe behaviour.
**Cost of Deferral:** `+0 — inert` for claims 3, 5, 7, 16, 19, 23 (stable wording, nothing builds on it). `+1 stale handoff number per unit-2 brief` for claim 15. Claim 13's present-tense caller comments become true when unit 2 lands, so their drift shrinks to zero.

### Carrying Cost: Low
The comments are near-misses, not lies, but this file is an enforcement tool whose comments a security reviewer relies on. Two stand out:
- Claim 6: "the reads after them" suggests every read is under the deadline, but the screen's full `jq .` print is not (probe P6: 4 s with FO_TIMEOUT=1, no error).
- Claim 17: the anchoring message tells the owner to anchor words like `npx some-tool`, where anchoring cannot help. That is a user-facing misdirection, not only a comment problem.

Claim 15 matters because unit 2's brief will be written from §9.

### Fix Cost
- **Scope:** localized. One code file plus two research docs.
- **Effort:** hours.
- **Risk:** low for wording. Claim 17, if fixed in code (send the anchoring reason only for words that contain a `/`), changes a `FO_BAD` message and needs a test case, since the A17 test does not pin non-path second words.
- **Incremental?** yes.

### Urgency Triggers
- The unit-2 brief is written from §9 (claim 15).
- The line budget in D2 decides how many fit in this pass.

### Recommendation

**Recommendation:** Fix opportunistically

Fix in this pass's round wherever a fix rewords an existing line:
- claim 5/16: "size of any other checkout file the check reads" / "any single checkout read";
- claim 7: name the `${…}` and bare forms;
- claim 3: "plain instruction files";
- claim 15: +19 / -8 in §9, or drop the count;
- claim 23: "23 of 24".

Claim 6 needs a decision: either bound `fo_screen`'s print by the deadline, or state the exemption in the comment. Claim 17 should be fixed in code together with a test, or recorded as an override row. Leave claim 13 for unit 2, where it becomes true.

---

## D4. The narrowed-flag literal appears five times

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:42`, `:349`, `:359`, `:365`; `test/cc-first-open.bats:57` (`narrowed()`)
**Evidence:**
```
FO_CLAUDE=(--setting-sources user)          # narrowed until fo_launch widens it
```
```
  FO_CLAUDE=(--setting-sources user)
```
```
    echo "  claude starts with --setting-sources user: the project's CLAUDE.md, skills, hooks, env and MCP servers do not load."
```
```
  echo "Project settings: OFF for this session: claude starts with --setting-sources user, so the"
```
**Confidence:** Medium on materiality. The two assignments are pinned by tests (the "FO_CLAUDE starts narrowed" case and `narrowed()`), but the two printed strings are not tied to the array.
**Legibility-target:** for-author
**Nature:** duplication. C10 covers the walk lists and the host-tool list, not this.
**Cost of Deferral:** `+0 — inert`. The flag changes only if Claude Code renames it, which is already A20's revisit trigger.

### Carrying Cost: Low
If the flag ever changes, the screen text could say one thing while `FO_CLAUDE` holds another. That is a cosmetic risk, and the tests catch the array side.

### Fix Cost
- **Scope:** localized. One readonly array, with the echoes using `${FO_NARROW[*]}`.
- **Effort:** hours.
- **Risk:** low.
- **Incremental?** yes.

### Urgency Triggers
- A20's trigger fires (the installed Claude Code version differs from 2.1.336) and the flag's spelling changes.

### Recommendation

**Recommendation:** Carry intentionally

A new variable would cost about one line in a file that has none to spare (D2). The duplication only matters on a trigger that A20 already watches.

---

## D5. Test scaffolding that unit 2 must undo, which fails silently if it does not

**Severity:** Low
**Location:** `test/cc-first-open.bats:3-6`, `:26-30`, `:260`
**Evidence:**
```
# The first-open check (devcontainer-config/cc-first-open.sh). Nothing wires it
# into the launcher yet, so each test sources cc-isolated.sh for the two functions
# the tool needs (scan_vis, projects_dir), then the tool itself, which is the order
# the launcher will use once the second unit wires it. Fixture checkouts are plain
```
```
  # shellcheck source=../devcontainer-config/cc-first-open.sh
  source "$CONFIG_SRC/cc-first-open.sh"
```
```
  timeout 20 bash -c 'source "$1/cc-isolated.sh" && source "$1/cc-first-open.sh" && fo_launch "$2" pid123' _ "$CONFIG_SRC" "$WS" > "$OUT" 2>&1 \
```
**Confidence:** High that §9's last bullet lists the removal. Medium on the silent-failure point: sourcing the tool a second time after `cc-isolated.sh` has sourced it only redefines the functions and resets `FO_CLAUDE` to the same value, so a missed removal leaves no failing test.
**Legibility-target:** for-orchestrator-synthesis
**Nature:** testing (temporary scaffolding).
**Cost of Deferral:** `+0 — inert` until unit 2. After that, `+1 stale test header` if the §9 bullet is missed.

### Carrying Cost: Low
The scaffolding is correct for now and documented. Its only risk is that nothing forces its removal: after unit 2, the tests would source the installed-path tool twice, and the header would still say "Nothing wires it". The tests would not notice, although a reader would.

### Fix Cost
- **Scope:** localized, part of unit 2.
- **Effort:** hours.
- **Risk:** low.
- **Incremental?** yes.

### Urgency Triggers
- Unit 2's brief. Carry §9's bullet into the brief's criteria so the reviewer checks it, rather than leaving it as a line only in the research doc.

### Recommendation

**Recommendation:** Carry intentionally

It is correct today and already listed for removal. Copying the §9 bullet into the unit-2 brief's criteria covers the silent case.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| D1 | Inert tool on main until unit 2; §9 handoff pinned to an old base | Low | +1 stale wiring reference per main commit to the wired files | | Days (unit 2) | On unit-2 briefing | Carry intentionally |
| D2 | 1 line of headroom under the ~400-line cap (new evidence vs C10) | Medium | +1 over-cap line per fix that cannot reword in place | | Hours | This pass's fix round | Defer and monitor |
| D3 | Comment/doc drift from the fact-check (claims 3, 5, 6, 7, 13, 15, 16, 17, 19, 23) | Low | +0 (inert), except claim 15: +1 stale number per unit-2 brief | | Hours | Unit-2 brief | Fix opportunistically |
| D4 | `--setting-sources user` literal five times | Low | +0 (inert) | | Hours | A20 trigger | Carry intentionally |
| D5 | Test scaffolding unit 2 must undo; a miss fails silently | Low | +0 (inert) | | Hours | Unit-2 brief | Carry intentionally |

Failure Cost is blank throughout. None of these items changes what the check decides (the tool is inert on main), and claim 17 misdirects the owner without widening anything.

### Recommended Order
1. This pass's fix round: D3's in-place rewordings (claims 3, 5/16, 7, 15, 23), with D2's net line count as the gate. Decide claims 6 and 17: change the code with a test, or record an override row.
2. Unit-2 brief: carry D5's bullet and D3 claim 13 into its criteria, and re-derive §9's counts against main at brief time (D1).
3. After unit 2: re-check D2's headroom (the header lines come back) and close D1.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-09-first-open-host-tool/docs/reviews/tech-debt-triage-review-2026-12-09-first-open-host-tool-p1.md, structured per the tech-debt-triage skill, with `Commit: 90b2e60d` as its first line.
- Answered: yes. Five debt items, each with Severity, Location, Evidence, Confidence and Legibility-target, plus the skill's per-item sections and the summary table. All four focus areas are covered: inert tool (D1), 399-line size (D2), duplicated lists (D4; the walk and host-tool lists are C10's, not re-raised), and comment drift (D3).
- Out of scope: the copied `docs/reviews/` records (context only); the security and behaviour merits of A12-A19, which other critics own; settled rows A11, A20/C9, C10, C11.
- Escalate: nothing blocking. For the author: D2's line budget gates D3's fixes, and claims 6 and 17 each need a code-or-override decision.
- Decisions I made: D2 is raised despite C10 because the margin (1 line) and the open comment fixes are new evidence; Failure Cost is left blank throughout as not material; claim 13 is deferred to unit 2 instead of fixed, since unit 2 makes it true.
