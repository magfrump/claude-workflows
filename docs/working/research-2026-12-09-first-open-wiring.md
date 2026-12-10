# Research and plan: first-open check, unit 2 (the wiring)

Brief: `docs/working/briefs/2026-12-09-first-open-wiring.md` (read at 0eff7593)
Branch: feat/first-open-wiring
Date: 2026-12-09
Design, pre-mortem and earlier review history: `docs/working/research-2026-12-04-first-open-check-build.md` §1 to §9 (§9: what this unit wires) and `docs/working/research-2026-12-09-first-open-host-tool.md` (unit 1, "Where this stops").

Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'wired|call site|pin|lockstep|header|comment drift|restat|case|nested|worktree'` matched FP-011, 013, 014, 037, 062, 068, 072, 073, 092, 115, 119, 132, 157, 164, 173, 178, 185, 198, 210. Two shaped this unit: FP-185 (a blanket rule on a path segment under `.claude/` caught whole checkouts under `.claude/worktrees/`): rubric rows A9, A15 and C15 are that class in the walk, and decision 1 below closes it the way FP-185's fix did, by narrowing to the nested checkout's own configuration; FP-210 (a configuration name matched in one case while its consumer may match in any): A24 and pass 2's leftmost-match residual are its remaining cases, closed by fo_tree and fo_variant.

## Research

- `git diff 22e0d3bb facc8648` for `cc-isolated.sh`, `install.sh`, `hooks/live-verify-gate.sh`, `guides/cc-isolated-usage.md`, `test/cc-isolated-functions.bats`, `test/cc-verify.bats` and `test/install-host.bats` applies to main at 0eff7593 with no conflict (`git apply --3way`); main touched only `test/cc-isolated-functions.bats` since 22e0d3bb (6310aa15, 6311d1ca, git-config isolation in tests), in hunks the wiring does not reach.
- `test/hooks/live-verify-gate.bats`'s pin ("the hook's host_tools regex names exactly host_tool_files") needs no edit: both lists gain `cc-first-open.sh` together, and the pin passes.
- The caller comments in the tool are true of the wiring as built: `fo_launch` runs in `main()` for the launch action only, after the `dc` array and before the baseline and `devcontainer up`; `"${FO_CLAUDE[@]}"` is on the one `claude` exec; `fo_trust` is called left of `||` (`|| trc=$?`).
- Why the old walk counted a nested checkout's files: the link and non-ASCII predicates took every path below any `.claude/`, and the generic `*/.claude/*` arm came before the instruction and advisory arms, so `.claude/worktrees/w/AGENTS.md` was counted and its `node_modules/.bin` links were records.

## Decisions

**Decision 1 (divergent design, four options): a checkout nested under `.claude/` (rubric A9, A15, C15).** Seeded with `docs/constraints.md` and the brief.

| Option | H2 (fails closed) | S10 (owner's attention) | What it leaves |
|---|---|---|---|
| A. Below `.claude/worktrees/<name>/`, outside any `.claude/` in that checkout, links, non-ASCII names and instruction or advisory names (a linked instruction file aside) are not counted; everywhere else under a `.claude/` they count as on main (pick) | Yes: the nested `.claude/` and `.mcp.json` are walked as before | A worktree with installed packages no longer turns settings off or churns the digest | Nesting at another path under `.claude/` (`.claude/w/`) is still walked whole: fails closed |
| B. Status quo (deferred again) | Yes | Every checkout with a Claude Code worktree that has `node_modules` is slow, past FO_MAX_FILES permanently off, or unacknowledgeable | All three rows |
| C. Prune `node_modules` below `.claude/` | Partly: a pruned tree could hold a `.claude/` | Fixes A9 only | A15, C15 |
| D. Count a link only one level below the last `.claude/` | Yes | Fixes A9 | Drops links under `.claude/hooks/` from the digest everywhere, A15, C15 |

Path A: option A dominates. `.claude/worktrees/` is where Claude Code puts the worktrees it creates, so it is the one nested shape seen in real use (S5).

Other choices, one line each:

- **A24 (names under a case-variant tree):** route them through the lowercase tree test (fo_tree), not narrow the wording; the header no longer restates the list, so wording was not an option.
- **A25 (advisory reads of link targets):** drop the reads, via `fo_own`, which gives `/dev/null` for a target outside the checkout; the instruction files' import grep uses it too. The header says no file's contents outside the checkout are read.
- **C24 (leftmost-match residual):** fo_variant checks every segment pair (`.claude`, then a gated name; and `.mcp.json`) in the path, so a variant after an exact segment is refused.
- **Header (A5, A24):** a pointer to fo_scan's walk and case arms, fo_tree, fo_variant, fo_jq and fo_cmd (the last three added in review pass 2), with the wiring stated in present tense.
- **`.claude/rules/` and `.claude/CLAUDE.md`** now share the instruction arm, so their `@` imports are listed as well (A20 of the unit-1 rubric).
- **S8, `cc-isolated.sh` grows by 11 lines (1024 to 1035):** the call sites this unit exists to add (host-tool list, sourcing, `--trust-config` parsing and dispatch, `fo_launch`, `FO_CLAUDE` on the exec, usage text, the `*.profile` count for `--list`), as facc8648 had them; no smaller wiring exists, and a `git revert` undoes it. `install.sh` grows by one line (1513 to 1514: the PAYLOAD line, and the `projects/` comment from review pass 2).
- **The tool's own size:** 412 lines (398 before; 416 after the review fixes). The unit cap (pr-prep step 1a) counts changed lines, not file length.
- **Review pass 1 (fact-check claims 5, 7, 9, 16):** the first build listed instruction and advisory names anywhere under a `.claude/` outside a configuration tree, not only in a nested checkout, so a link or a non-ASCII path such as `.claude/café/CLAUDE.md` was no longer counted. The listed-name arm now sends them to fo_tree under any `.claude/` except its rules and `CLAUDE.md` and a nested checkout's other files: main's routing outside the nested checkout, except that names in a case-variant configuration tree now count (A24) and a variant after an exact segment is refused (C24).
- **Table-driven test of the reason texts (architecture final #3 of unit 1):** not built; a residual, below.

## Pre-mortem: bypass families (CLAUDE.md rule for enforcement-file plans)

Building on §4 of the 2026-12-04 doc (families 1 to 9 there still hold). What this unit changes:

1. **Flag not carried** (§4 family 1): the launcher now passes `FO_CLAUDE` on its one `claude` exec, tested by the narrowed and widened launch cases. A `claude` started by hand in a second shell still does not carry it (guide, residual risks).
2. **Tool not loaded:** `cc-first-open.sh` is in `host_tool_files()`, both `verify_host_tools` calls (launch and `--list`), PAYLOAD and the hook's `host_tools`; a mismatch refuses launch, probe, register and acknowledge (that branch is not tested by its message), and `--list` names it as a refusal, tested by the `--list` case.
3. **Narrowed walk:** below `.claude/worktrees/<name>/` but outside any `.claude/` in it, links, non-ASCII names and instruction or advisory names are no longer counted (a linked instruction file still is, by fo_linked); everywhere else the routing is main's, but for the A24 and C24 case rules. A directory link there (or anywhere outside a `.claude/`) hides what is behind it, as it already did elsewhere in the checkout; the nested checkout's `.claude/` and `.mcp.json` are still walked, and a nested `.claude` that is itself a link is counted and refused, not walked.
4. **Case and spelling:** instruction and advisory names in a configuration tree of any case now count and are refused with the tree; a variant after an exact gated segment is refused.
5. **Acknowledging the wrong checkout:** `--trust-config` takes REPO like every other action and re-runs the check; a pasted note, or any value that is not 64 lowercase hex digits, is refused with exit 2 at parse time (tested with a non-hex and a short hex value); fo_trust keeps its own check for direct callers (tested).

## Plan as built

1. Wiring from facc8648, applied as is (the guide section and the launcher tests were edited afterwards, items 2 and 5): `cc-isolated.sh`, `install.sh` PAYLOAD, `hooks/live-verify-gate.sh`, the guide section and refusal row, `test/cc-isolated-functions.bats`, `test/cc-verify.bats`, `test/install-host.bats`.
2. `test/cc-isolated-functions.bats`: a launcher case for `--trust-config` (missing digest, malformed digest, acknowledge with no container started, relaunch widened).
3. `test/cc-first-open.bats`: the direct `source` of the tool dropped (setup and the device-link case), header sentence corrected; one new case for decision 1, A24, A25 and C24.
4. `cc-first-open.sh`: header, find predicates, the case arms reordered around fo_tree, fo_variant and fo_own.
5. Guide: the section says what decision 1 and the case rules changed.

## Residuals

- Nested checkouts under `.claude/` at a path other than `worktrees/<name>/` are walked whole (fails closed).
- A non-ASCII name in a nested worktree's own name, under its `.claude/`, is counted but not refused (as before).
- The reason texts and the case rules have no table-driven test that pins them together (architecture final #3 of unit 1).
- §4 families 1, 3 (what a digested script imports), 4 and 5 of the 2026-12-04 doc.
- Advisory and instruction names inside a nested checkout's `node_modules` are still matched and grepped one by one; reads past the FO_SHOW lines a group can show buy nothing (performance pass 2 #1: 52 s at 4,800 such files, where main fails outright). Cap the reads at FO_SHOW per group, after measuring how many such names a real installed `node_modules` holds.
- The guide still restates the routing as lists (architecture pass 2 #2); the header now points at the code. Replacing the guide's lists with the same pointer is a docs-only follow-up.
- Nothing prints while the scan runs before `devcontainer up` (5.8 s on a 457k-entry tree; performance pass 2 #2).
- `cc-first-open.sh` is 416 lines, past the 400 the 2026-12-09 override row C10 names as its revisit trigger.
- A revert of this unit leaves `projects/*.first-open` on the host, which main's `--list` misreads; a revert's commit body should say `rm ~/.config/claude-devcontainer/projects/*.first-open`.

## Verification

- `scripts/confine-tests.sh --probe` exit 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the gate is `bats` plus `scripts/hermeticity-lint --root .`.
- Suites: `test/cc-first-open.bats`, `test/cc-isolated-functions.bats`, `test/cc-verify.bats`, `test/cc-host-tool-sources.bats`, `test/hooks/live-verify-gate.bats`, `test/install-host.bats`, `test/guides-paste-check.bats`.
- The new case in `test/cc-first-open.bats` fails on unit 1's tool, and on three mutants of this one (fo_own reading outside targets; the tree guard removed; fo_variant always false).
- Size: 324 changed code lines against main before review (pr-prep step 1a's count).

## For the dev cycle

The owner's one host check (pays this unit's `Live-verified: no` and `Host-tool-tested: no`), one paste, run from the claude-workflows checkout on the host. It works in bash and zsh (no inline comments, no `read -p`). What to look for: `install.sh` shows a diff to review and bless; the first launch prints the screen and "Project settings: OFF", and inside that session `! ps -o args= -C claude` shows `--setting-sources user` (then `/exit`); at the prompt, paste the digest the screen printed, and the acknowledgement prints "Acknowledged"; the second launch says "Project settings: on (you acknowledged digest ...)", and `! ps -o args= -C claude` there shows no `--setting-sources`.

```bash
devcontainer-config/install.sh
T="$(mktemp -d)" && cd "$T" && git init -q && mkdir -p .claude && printf '#!/bin/sh\nexit 0\n' > hook.sh && chmod +x hook.sh \
  && printf '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"\\"$CLAUDE_PROJECT_DIR\\"/hook.sh"}]}]}}\n' > .claude/settings.json \
  && git add -A && git commit -qm fixture && cd - >/dev/null
cc-isolated "$T"
printf 'Digest the screen printed: '; read -r D; cc-isolated --trust-config "$D" "$T"
cc-isolated "$T"
```

Pass: the first session's `claude` has `--setting-sources user`, the acknowledgement prints "Acknowledged", and the second session's has none.

## Review-fix loop

Rubric: `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md`.

**Pass 1** (`/code-review --loop-pass`, full branch at 2dbe0ada, fact-check k=1). A behavioural red at fact-check (R1: the listed-name arm took names under any `.claude/`, not only in a nested checkout) short-circuited the pass; the security critic ran anyway (enforcement files). Fixed in the pass-1 fix commit:

- R1: the guard described under Decisions ("Review pass 1"); three new assertions fail on 2dbe0ada.
- A1 (security #2): `--trust-config` checks its value at parse time, as `--profile` does, so `--trust-config '#' --bless` no longer runs a bless. `cc-isolated.sh` grows two more lines for it (1037), within the S8 reason above.
- A2, A3: the owner's paste, comments, guide and this doc corrected. C1: the empty-array expansion that bash before 4.4 needs. C4: the nested-checkout exclusion matches `worktrees` in exact case.
- Size after the fixes: 344 changed code lines (pr-prep step 1a's count); the tool is 414 lines.

Failure-pattern skip: R1 is this branch's own routing slip in the path-segment rule FP-185 and FP-210 already describe, caught before merge, and A1 repeats the pasted-note class the `--profile` guard was written for; no new class.

**Pass 2** (`/code-review`, final confirming pass, full branch at 04852f1b, fact-check k=3 plus one Stage 2.5 run). No red: no Incorrect in any replicate, security found nothing, and all four endorsement claims were verified by execution. Fixed in the pass-2 fix commit (rubric rows P2-A1 to P2-A4, P2-C1, P2-C2): doc and comment wording on what counts; the setup guide's host-tool list and the troubleshooting row; `--help` and the parser comment naming the `--trust-config` check, which now tests the full 64-hex shape at parse; `fo_launch` called with errexit off like `fo_trust` (a failure inside the tool no longer ends a launch silently; settings stay off); the header pointer and the installer's `projects/` comment. Size after the fixes: 379 changed code lines; `cc-isolated.sh` 1038 lines (one more, the full-shape parse check, within the S8 reason; the errexit change is one line for one). The rest are residuals above.

**Pass 3** (`/code-review`, final confirming pass, full branch at 63b878a1, fact-check k=3; the loop's third and last pass). Fact-check: no behavioural Incorrect; wording Incorrect/Stale in this doc (sizes, pre-mortem 5, the 1038th line's source) and in fo_tree's comment (non-ASCII is refused only where a configuration name stands). Security found one Medium introduced by pass 2's errexit fix: with errexit off, a walk list that could not be opened (removed between the walk and the read) left nothing counted, and "nothing counted" turned settings on for a checkout that holds configuration (executed by the critic; the new test fails on 63b878a1). Fixed in the pass-3 fix commit: fo_scan and fo_jq open their temp file onto a descriptor first and treat a failed open as an error, and fo_scan refuses an empty resolved checkout path (architecture pass 3 #2), so no containment test depends on errexit or on the caller. A new test calls fo_launch as the launcher does (errexit off) with the list removed mid-scan and asserts settings stay off (architecture pass 3 #1); the launcher test adds a short hex digest; the guide's refusal list and the `--help` text name `--trust-config` (API pass 3 #1-#3). All wording items above are corrected.

The pass-3 fixes come after the loop's last pass, so no review pass has seen them; each is pinned by a test that fails without it (the vanished list) or is wording. Failure-pattern note: the Medium is a fix that removed a fail-closed guard it did not know it was relying on (errexit stopping a failed redirect); FP-185 and FP-210 do not cover it, and docs/failure-patterns.md is off this unit's paths, so the dev cycle should consider an entry ("turning errexit off around a function audits every unchecked redirect and command substitution in it").
