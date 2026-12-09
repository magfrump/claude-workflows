# Research and plan: first-open check, unit 1 (the host tool alone)

Brief: `docs/working/briefs/2026-12-09-first-open-host-tool.md` (read at b716675e)
Branch: feat/first-open-host-tool
Date: 2026-12-09
Design, pre-mortem and earlier review history: `docs/working/research-2026-12-04-first-open-check-build.md` §2 to §8; this unit's own section there is §9 (inert on main, what the second unit wires).

Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'inert|wired|call site|split|unwired|dead|host tool|pin|lockstep|keep in step'` matched FP-029, 072, 073, 075, 118, 119, 120, 132, 144, 157, 164, 170, 178, 202, 205. Two bear on this unit: FP-029 (a markdown link to a file only an unmerged branch holds): the tool's header and the imported docs cite only files on main or this branch, and the guide section is named as the second unit's, not linked; FP-132 / FP-075 (a mechanism inert in every reachable case): the tool is inert on main by the owner's choice (Q-435 [3]), so the header says so and §9 names exactly what wires it, rather than leaving it looking live.

## Research

- At facc8648 the old branch's own diff (against its merge base 22e0d3bb) is the tool (398 lines), its tests (388), the wiring in `cc-isolated.sh`, `install.sh`, the hook, three other test files and the guide, plus docs. Main has not touched `hooks/live-verify-gate.sh` since 22e0d3bb; `docs/reviews/override-log.md` gained rows on main, so the old branch's 13 rows were applied after them, not copied over the file.
- `test/cc-first-open.bats` reached the tool only through `cc-isolated.sh`, which sourced it on the old branch. On main it does not, so all 24 cases failed with `fo_launch: command not found` until setup sourced the tool directly.
- `test/hooks/live-verify-gate.bats:396` pins the hook's `host_tools` regex to `cc-isolated.sh`'s `host_tool_files()` in both directions.

## Decisions (no choice had 3 or more viable options)

- **Hook pattern change: with the second unit.** Options: add it now and loosen the pin test (weakens the test that keeps the lists together), or add it now with `host_tool_files()` (out of scope: the brief keeps `cc-isolated.sh` as main has it). Carrying it with the wiring dominates, and the installed hook gates commits anyway (H1), so a branch edit would not have gated this unit's commits. Detail in §9 of the old research doc.
- **Tests reach the tool:** source `cc-isolated.sh` then the tool, the order the wiring will use; no other change to the cases.
- **Header:** says "NOT YET WIRED" and points at §9; reworded to keep the tool at 399 lines (S8's ~400 cap).

## Verification

- `scripts/confine-tests.sh --probe` exit 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the gate is `bats` plus `scripts/hermeticity-lint --root .` (passes, 140 files).
- Suites: `test/cc-first-open.bats` (24 pass), and the neighbours the tool or the hook could touch: `test/cc-isolated-functions.bats`, `test/cc-host-tool-sources.bats`, `test/cc-verify.bats`, `test/install-host.bats`, `test/hooks/live-verify-gate.bats`.
- Size: 791 changed code lines against main (`cc-first-open.sh` 399, `test/cc-first-open.bats` 392), under the ~800 limit.

## Review-fix loop

(Filled in per pass below.)
