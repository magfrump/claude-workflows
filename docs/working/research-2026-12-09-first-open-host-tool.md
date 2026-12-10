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
- Suites: `test/cc-first-open.bats` (24 pass at 90b2e60d; 25 after the pass-1 fixes and after the final-pass fixes), and the neighbours the tool or the hook could touch: `test/cc-isolated-functions.bats`, `test/cc-host-tool-sources.bats`, `test/cc-verify.bats`, `test/install-host.bats`, `test/hooks/live-verify-gate.bats`.
- Size: 791 changed code lines against main at 90b2e60d (`cc-first-open.sh` 399, `test/cc-first-open.bats` 392); 800 after the pass-1 fixes (396 and 404), 800 after the pass-5 fixes (397 and 403), 800 after 5fd11eaa (396 and 404) and 800 after the pass-7 fix (398 and 402), at the ~800 limit (pr-prep step 1a's count).

## Pre-mortem fallback (pr-prep step 1c)

The trigger's condition holds (over 500 lines, and no `docs/working/pre-mortem-*.md` for this branch; the one present belongs to another), but the plan-time pre-mortem of bypass families exists: §4 of `docs/working/research-2026-12-04-first-open-check-build.md`, written under CLAUDE.md's rule for enforcement-file plans. Running it again under another name is the duplicate run the step's R2 note says to avoid, so it was not rerun.

## Size

Q-435 [3] chose this unit as the lower half of the split, named at 786 lines in the question (§8 of the 2026-12-04 doc), and the brief sets the ~800-line limit (pr-prep step 1a's re-check) as its criterion 3; no other split of a tool and its tests exists. The pass-1 fixes were fitted under it: new cases folded into existing ones, and comments tightened.

## Review-fix loop

Rubric: `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md`.

**Pass 1** (`/code-review --loop-pass`, full branch at 90b2e60d, fact-check k=1, all five critics; no short-circuit: no fact-check red). One red, seven ambers, eleven greens:

- R1 (security #1): configuration names matched case-sensitively, so `.MCP.json` read as "no configuration". The walk now matches those names in any case; a variant counts as configuration and cannot be acknowledged; the walk's fall-through arm counts too, so it can no longer leave settings on.
- A1 (security #2): `node inspect tools/x.js` digested a root file `inspect`; an interpreter's script argument must now hold a slash.
- A2 (performance #1): per-match loops had no cap; at most FO_SHOW matches per file are kept, each cut to 500 bytes. C1 (performance #2): a final `fo_due` reports an overrun in the last file.
- A6 (fact-check 17, api F4): the anchoring reason is printed only for a relative path or an interpreter's script.
- A3, A4, A7: doc and comment corrections. A5: acknowledged, with §9's to-do list extended for the second unit.
- Each fix has a test that fails on 90b2e60d's tool (run with this branch's tests against that tool; the timing cases 12 and 13 are load-sensitive there).
- Declined findings: ten override-log rows dated 2026-12-09.

**Pass 2** (`/code-review` without `--loop-pass`, meant as the final confirming pass: full branch at d5079cdb, fact-check k=3, all five critics; the terminal pass never short-circuits). Two reds, five ambers, five greens; it does not close the loop:

- R2 (security final #1): spellings that fold to a gated name only under Unicode folding (`.mcp.jſon`, `.claude/ſkills/`) were never walked, so the launch said "on". The walk now takes `.mcp.j*on` and any non-ASCII path under `.claude/`, and the generic arm refuses a non-ASCII path. Whether a given filesystem folds U+017F was not testable here; the fix fails closed either way.
- R3 (all three fact-check replicates, security #2, architecture #1, api F1, tech-debt D1): R1 left case variants below an exact `.claude/` acknowledgeable. The generic arm now refuses a path whose lowercase form holds a gated segment (`settings.json`, `skills/`, `agents/`, `commands/`, `workflows/`, `.mcp.json`) that its own spelling lacks. Four critics warned that the first planned shape (refuse any directory below `.claude/` but the four) would also refuse links and nested worktrees, which this arm receives too; the segment test does not, and the owner's checkout scans as before (34 counted, none refused). A residual class: only the leftmost lowercase match is tested, so an exact gated segment earlier in a path hides a variant later (`.claude/Skills/a/.claude/skills/b/x`, `.claude/skills/a/.CLAUDE/Skills/x`); such files are still counted and digested.
- A8: the allowlist reason now names the slash rule; decision 3 of the 12-04 doc corrected. A10, A11, C12: doc, comment and test fixes, including a lone `.MCP.json` case that kills the fall-through mutant. A9 (links under `node_modules` in a worktree under `.claude/`): deferred with a revisit trigger. A12: an immutable commit message, accepted.
- Six override-log rows dated 2026-12-09 for the declined findings.

**Pass 3** (`/code-review --loop-pass`, scope d5079cdb..ce4da075, fact-check k=1). Both reds held under `LC_ALL=C` and `C.UTF-8`. Four Incorrect claims, all in the new text: the allowlist reason was false for an anchored path to a missing file or a directory; the `fo_cmd` comment said quoted-and-braced is never modelled (a wholly quoted `"${CLAUDE_PROJECT_DIR}/x"` is); the non-ASCII refusal reached every path under any `.claude/`, so a worktree there holding `docs/café.md` became unacknowledgeable, against the stated intent; and the rubric and commit ce4da075 said so too. The pass short-circuited (the loop's one short-circuit) and the fixes followed: the reason says "file named by a path with a slash", the comment names the one refused shape, and the non-ASCII refusal applies only to the path segment right after a `.claude/` (a worktree's own files are still walked and counted, not refused; a case pins that). The header lists what the walk counts again, including linked instruction files. The owner's checkout still scans as 34 counted, none refused.

**Pass 4** (`/code-review` without `--loop-pass`, the second attempt at a final confirming pass: full branch at bee9faa8, fact-check k=3, all five critics). No red; four ambers it does not close without a change, so it does not close the loop either:

- Security #1 and architecture #1 (one defect): pass 3's narrowing reopened part of R2. Below a `.claude/` deeper in the path, `.Claude/ſettings.json` or `.mcp.jſon` was counted and digested but neither refused nor modelled nor shown. The generic arm now tests the lowercase path for a non-ASCII character in the segment after any `.claude/`, and refuses any `.mcp.j…on` that reaches it (an exact `.mcp.json` leaves at the first arm); two fixtures in the case-and-spelling case pin it, and both were acknowledgeable at bee9faa8.
- The three fact-check replicates: the header's settings-on list claimed every file under `.claude/` counts; it is the enumerated list again, and pass 3's paragraph above (and commit bee9faa8) overstated it.
- Tech-debt D5 and the security critic's Turkish-locale candidate: `fo_scan` runs with `LC_ALL=C`, so the byte ranges and `${p,,}` do not depend on the host's locale; the suite passes under `C` and `C.UTF-8`.
- API F1 and F3: one refusal text for every variant, and no anchoring advice when the interpreter's script is already anchored (`node inspect x.js` unanchored still gets it: a residual).
- Deferred to the second unit with A9: performance #1 and architecture #2 (every non-ASCII-named file inside a worktree under `.claude/` is walked and counted, so it slows the check and churns the digest; fails closed). §9 of the 12-04 doc now lists the deferred items (tech-debt D1).

**Pass 5** (`/code-review` without `--loop-pass`, the third attempt at a final confirming pass: full branch at 1fd5b8e8, fact-check k=3, all five critics). No red; ambers that needed a change:

- The pass-4 locale pin was not exported (`local LC_ALL=C`), so the walk's `find` (its case folding and `[! -~]` range), `grep`, `awk` and `jq` still followed the host's locale when the caller had not exported `LC_ALL`; the pass-4 bullet above, rubric C19 and commit 1fd5b8e8's Notes overstated it (fact-check replicates 2 and 3; security, performance, architecture, api-consistency and tech-debt all found it). Now `local -x LC_ALL=C`. On a UTF-8 host this also halves the walk's time (performance: 5.0-5.8 s to 3.4 s on the owner's checkout under bfs). Under a dotless-i locale the old walk might have missed `.claude/SKILLS/` (inferred; no such locale here).
- The header's settings-on list again disagreed with the arms (`.claude/AGENTS.md` is counted; `.claude/rules/café.md` is not); it now points at the walk and case arms as the list and names what counts without claiming the list is complete. The instruction-file clause names the exception.
- Two refusal texts remain, sharing their lead (rubric C17 said one); the record is corrected.

**Pass 6** (`/code-review` without `--loop-pass`, full branch at 3b73e745, fact-check k=3; Stage 1 only). The pass-5 fix holds, by execution in all three replicates: every child of `fo_scan` sees `LC_ALL=C`, the caller's `LC_ALL` comes back as it was, and 25 cases pass under `C`, `C.UTF-8` and `LANG=C.UTF-8` alone. No red. Open: A19 (the new instruction-file clause also covers `.claude/CLAUDE.md`, which is listed, not counted; one replicate Incorrect, two Mostly accurate), A20 (`@` imports are searched only in the three root-style instruction names, not `.claude/CLAUDE.md` or rules), A21 (commit 3b73e745's "find here is bfs": in bash it is GNU find; immutable), C22 (no test pins the export, and smaller comment points). The pass-5 bullet's "halves" is 1.6-1.7x measured.

## Cap decision: escalate

The review-fix loop's hard cap is 3 iterations per branch (`workflows/review-fix-loop.md`, "Hard cap"). Pass 1 generated; iterations 1 to 3 ended with passes 2, 3 and 4. Passes 5 and 6 ran past the cap with no written decision (dispatch 1 ran pass 5; dispatch 2 dispatched pass 6's fact-check before noticing). Decision recorded now: **escalate**. `split` does not apply (the unit is already the lower half of Q-435's split, a tool and its tests), and `abandon` does not fit a unit with no red. No critic, fix or further pass runs until the owner answers.

### Iterations (6 passes, 5 fix rounds)
Passes 1-5 as above; pass 6 Stage 1 only.
### Remaining Must Fix
None.
### Remaining Must Address
A19, A20 (header comment wording, no behaviour change to what turns settings off); A21 (immutable commit note); A5, A9, A15 deferred to the second unit with revisit triggers.
### Convergence diagnosis (one sentence)
Code findings converged by pass 4; each later pass finds new drift in the header's prose restatement of `fo_scan`'s walk and case arms, because the header keeps a second copy of a list the code owns.
### Recommended action
Ship-with-issues: merge at 3b73e745 with A19 and A20 open, and have the second unit (which rewrites this header anyway, A5) state what counts once, by pointing at `fo_scan`, with a test that pins the locale export (C22).

## Q-449 [3]: fix, then fact-check only (dispatch 3)

The owner answered the escalation with [3]: fix A19, A20 and the locale-export test, then confirm on the three fact-check runs only, with no critics (the option's stated cost: the critics never re-read the last small fixes). The section above is the record of the cap decision as it stood; this section supersedes its "Remaining" and "Recommended action".

- **Fix 5fd11eaa.** A19 and A20: the header's instruction-file clause excepts `.claude/CLAUDE.md` as well as `.claude/rules`, "settings are on" needs the check to complete, and `@` imports are said to be searched only in CLAUDE.md, CLAUDE.local.md and AGENTS.md outside `.claude`. C22: the first case puts a `find` shim on PATH with the caller's `LC_ALL` unset; it fails on a plain `local LC_ALL=C` and passes with `local -x`. fo_rec's comment names the record's four fields. Headers were rewrapped to hold 800 lines. Main was merged in first (no conflict).
- **Pass 7** (`/code-review` without `--loop-pass`, full branch at 5fd11eaa, Stage 1 only, k=3; merged report `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p7.md`). All three replicates confirmed the A19, A20 and C22 fixes, each by running the mutant. No Incorrect, no red. New: A22 (r1, r3): the rules/CLAUDE.md arm came before the skills/agents/commands/workflows arm, so a nested `.claude/rules/*` or `.claude/CLAUDE.md` inside a skill tree was listed but not digested, and an edit to it left an acknowledged checkout's settings on; a `.Claude/skills/...` variant escaped the case refusal the same way. A23: this doc was stale (above). C23: "reads the checkout" (the import grep reads a linked instruction file's target) and "non-regular files all count" (a link at an advisory name does not).
- **Pass-7 fix.** A22 is a code fix, not wording: the rules arm now lists a path only when its lowercase form is not inside a skills, agents, commands or workflows tree, and otherwise falls through (`;&`) to the tree arm, which counts, digests and applies the case-variant refusal. The skills case pins both paths and fails on 5fd11eaa's tool. C23's two phrases are narrowed. This doc is brought up to date. Tests: 25/25 under no locale, `LC_ALL=C`, `LC_ALL=C.UTF-8` and `LANG=C.UTF-8`; hermeticity lint passes; 800 changed code lines (398 + 402).
- **Pass 8** (`/code-review` without `--loop-pass`, full branch at 6b5d901e, Stage 1 only, k=3; merged report `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p8.md`). All three replicates verified the A22 fix by execution (extglob off, `;&` and `continue` under `set -euo pipefail`; both new assertions fail on 5fd11eaa's tool). No red. Two more header-wording ambers, both comment-only: A24, "every file in skills ... in any case" is wrong for instruction or advisory names under a case-variant tree such as `.Claude/skills/a/` (listed or ignored; fails closed once the tree holds a SKILL.md); A25, the advisory arms also read a linked `.gitattributes`, `.gitmodules` or `.lfsconfig` target outside the checkout and print matching lines (listing only). A26: commit 6b5d901e says two launch/narrowed pairs were joined; it was five (immutable). C24: record points, and case 12 (`FO_TIMEOUT=1`) failed once under load, then passed.

### Where this stops (dispatch 3)

The convergence diagnosis above held again: passes 7 and 8 each found new drift in the header's prose copy of the case arms, while every code finding converged and is fixed with a test. HEAD's tool is the one pass 8 reviewed; editing the header again would need another confirming pass, which would likely find the next drift. A24 and A25 are left open for the owner, as a tentative pick (divergent design's Path C: two options, no clear winner on the constraints):

| Option | What happens | Cost to the owner | If it's wrong |
|---|---|---|---|
| [1] Merge with A24, A25 open (tentative pick) | Unit 1 lands at this tip; unit 2's brief rewrites the header to point at `fo_scan` instead of restating it (A5), fixing A24, A25 and C24 there | a merge entry | two wrong header clauses sit on main in a tool nothing runs, both failing closed or listing only |
| [2] One more round (dispatch 4, the brief's last) | Fix the two clauses (or cut the header's list to a pointer), then three more fact-check runs | about 450k tokens and another answer | that pass may find more drift, as passes 4-8 each did; dispatch 4 is the last |

Tiebreaker: S5 (value in real use): the tool is inert on main, and unit 2 replaces the header, so [2] buys correctness of comments nobody runs.

For the unit-2 brief: state what counts once, by pointing at `fo_scan`'s walk and case arms (A5, A24); name or drop the advisory arms' reads of link targets outside the checkout (A25); consider routing instruction and advisory names under any case of a configuration tree through the lowercase tree test (A24); and the residuals A9, A15 and C24.

Failure-pattern skip: A22 (a listing arm placed first took paths the counting arm should have had) is FP-210's class, a configuration path the gate's match misses (guard-misses-subject, fix fail-closed); FP-210 stays this branch's one entry.

Failure-pattern entry: FP-210 (a configuration name matched in one case while its consumer may match in any). Pass 2's R2 and R3 are the same pattern (the walk's fold and the case arms' differ from the filesystem's), so no new entry. The other fixes close gaps in this tool's own bounds and allowlist that FP-036 and FP-118 already describe.
