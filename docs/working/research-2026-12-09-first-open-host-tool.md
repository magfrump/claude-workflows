# Research and plan: first-open check, unit 1 (the host tool alone)

Brief: `docs/working/briefs/2026-12-09-first-open-host-tool.md` (read at b716675e)
Branch: feat/first-open-host-tool
Date: 2026-12-09
Design, pre-mortem and earlier review history: `docs/working/research-2026-12-04-first-open-check-build.md` §2 to §8; this unit's own section there is §9 (inert on main, what the second unit wires).

Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'inert|wired|call site|split|unwired|dead|host tool|pin|lockstep|keep in step'` matched FP-029, 072, 073, 075, 118, 119, 120, 132, 144, 157, 164, 170, 178, 202, 205. Two bear on this unit: FP-029 (a markdown link to a file only an unmerged branch holds): the tool's header and the imported docs cite only files on main or this branch, and the guide section is named as the second unit's, not linked; FP-132 / FP-075 (a mechanism inert in every reachable case): the tool is inert on main by the owner's choice (Q-435 [3]), so the header says so and §9 names exactly what wires it, rather than leaving it looking live.

## Research

- At facc8648 the old branch's own diff (against its merge base 22e0d3bb) is the tool (398 lines), its tests (388), the wiring in `cc-isolated.sh`, `install.sh`, the hook, three other test files and the guide, plus docs. Main has not touched `hooks/live-verify-gate.sh` since 22e0d3bb; `docs/reviews/override-log.md` gained rows on main, so the old branch's 13 rows were applied after them, not copied over the file.
- `test/cc-first-open.bats` reached the tool only through `cc-isolated.sh`, which sourced it on the old branch. On main it does not, so all 24 cases failed until setup sourced the tool directly (23 with `fo_launch: command not found`, one on an unset `FO_CLAUDE`).
- `test/hooks/live-verify-gate.bats:396` pins the hook's `host_tools` regex to `cc-isolated.sh`'s `host_tool_files()` in both directions.

## Decisions (no choice had 3 or more viable options)

- **Hook pattern change: with the second unit.** Options: add it now and loosen the pin test (weakens the test that keeps the lists together), or add it now with `host_tool_files()` (out of scope: the brief keeps `cc-isolated.sh` as main has it). Carrying it with the wiring dominates, and the installed hook gates commits anyway (H1), so a branch edit would not have gated this unit's commits. Detail in §9 of the old research doc.
- **Tests reach the tool:** source `cc-isolated.sh` then the tool, the order the wiring will use; the device-link case's `bash -c` sources it too, and no other case changed.
- **Header:** says "NOT YET WIRED" and points at §9, within the ~400-line cap for one file (constraint S8 in `docs/constraints.md`).

## Verification

- `scripts/confine-tests.sh --probe` exit 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the gate is `bats` plus `scripts/hermeticity-lint --root .` (passes, 140 files).
- Suites: `test/cc-first-open.bats` (24 pass at 90b2e60d; 25 after the pass-1 fixes), and the neighbours the tool or the hook could touch: `test/cc-isolated-functions.bats`, `test/cc-host-tool-sources.bats`, `test/cc-verify.bats`, `test/install-host.bats`, `test/hooks/live-verify-gate.bats`.
- Size: 791 changed code lines against main at 90b2e60d (`cc-first-open.sh` 399, `test/cc-first-open.bats` 392); 800 after the pass-1 fixes (396 and 404), at the ~800 limit (pr-prep step 1a's count).

## Pre-mortem fallback (pr-prep step 1c)

The trigger's condition holds (over 500 lines, no `docs/working/pre-mortem-*.md`), but the plan-time pre-mortem of bypass families exists: §4 of `docs/working/research-2026-12-04-first-open-check-build.md`, written under CLAUDE.md's rule for enforcement-file plans. Running it again under another name is the duplicate run the step's R2 note says to avoid, so it was not rerun.

## Size

Q-435 [3] chose this unit as the lower half of the split, named at 786 lines in the question (§8 of the 2026-12-04 doc), and the brief sets the ~800-line limit (pr-prep step 1a's re-check) as its criterion 3; no other split of a tool and its tests exists. The pass-1 fixes were fitted under it: new cases folded into existing ones, and comments tightened.

## Review-fix loop

Rubric: `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md`.

**Pass 1** (`/code-review --loop-pass`, full branch at 90b2e60d, fact-check k=1, all five critics; no short-circuit: no fact-check red). One red, six ambers, eleven greens:

- R1 (security #1): configuration names matched case-sensitively, so `.MCP.json` read as "no configuration". The walk now matches those names in any case; a variant counts as configuration and cannot be acknowledged; the walk's fall-through arm counts too, so it can no longer leave settings on.
- A1 (security #2): `node inspect tools/x.js` digested a root file `inspect`; an interpreter's script argument must now hold a slash.
- A2 (performance #1): per-match loops had no cap; at most FO_SHOW matches per file are kept, each cut to 500 bytes. C1 (performance #2): a final `fo_due` reports an overrun in the last file.
- A6 (fact-check 17, api F4): the anchoring reason is printed only for a path with a slash or an interpreter's script.
- A3, A4, A7: doc and comment corrections. A5: acknowledged, with §9's to-do list extended for the second unit.
- Each fix has a test that fails on 90b2e60d's tool (run with this branch's tests against that tool; the timing cases 12 and 13 are load-sensitive there).
- Declined findings: ten override-log rows dated 2026-12-09.

Failure-pattern entry: FP-210 (a configuration name matched in one case while its consumer may match in any). The other fixes close gaps in this tool's own bounds and allowlist that FP-036 and FP-118 already describe.
