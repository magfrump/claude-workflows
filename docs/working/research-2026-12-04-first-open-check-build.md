# Research and plan: the first-open check, built

Brief: `docs/working/briefs/2026-12-04-first-open-check-build.md` (read at c6a35023; since moved to `docs/working/briefs/closed/`)
Branch: feat/first-open-check
Date: 2026-12-04
Design source: `docs/working/research-2026-12-03-foreign-repo-first-open-check.md` §5 ("The unit", design B+E)

Failure-pattern grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'setting-sources|headless|claude -p|fail.?open|host tool|digest|allowlist|newline|forge|mark'` matched FP-009, 014, 015, 017, 018, 029, 036, 039, 056, 058, 065, 070, 075, 076, 079, 096, 097, 103, 118, 120. Three shaped the build: FP-039 (a missing helper swallowed, then a fallback): `si-morning-summary.sh` can be sourced without `scripts/self-improvement.sh` (`scripts/flag-removal-candidates.sh` does, though it never reaches the contrastive call), so that call skips with a recorded reason if `claude_headless_flags()` is not defined instead of running `claude -p` without the flags (dispatch 2; that code went with the self-improvement loop, §7); FP-118 (a pipeline's status kills a shell under errexit): the check runs inside `cc-isolated.sh`'s `set -euo pipefail`, so every pipeline in it that can fail is guarded; a print or `mktemp` failure does end the launcher (review pass 1, fact-check claim 12), but before any `claude` starts, so it fails closed; FP-036 (an unmodelled value treated as allowed): every settings key, hook type, `env` key and command shape the check does not model makes the checkout unacknowledgeable.

## 1. The probe (brief criterion 1)

The brief asked for a host probe, answered from Claude Code's documentation first, and for a `handoff: blocked` with the probe as one paste if the design rested on an answer the documentation does not settle. Documentation first, then the probe itself: this build loop runs inside a cc-isolated container with Claude Code 2.1.336 logged in, the same place the launcher's `claude` runs, so the probe ran here and the owner's paste was not needed (S10: the owner's attention last).

### What the documentation says (fetched 2026-12-04 from code.claude.com)

- `docs/en/agent-sdk/claude-code-features.md`, table "Control filesystem settings with settingSources": the `project` source loads "Project `settings.json` and hooks; project CLAUDE.md and `.claude/rules/*.md`; project skills, commands, and subagents", and the CLAUDE.md load-location table marks project, parent-directory and child-directory `CLAUDE.md` as loaded only when `settingSources` includes `"project"`. So excluding `project` drops `CLAUDE.md` too, which the 2026-12-03 research doc left open ("whether `CLAUDE.md` still loads").
- `docs/en/permissions.md`: `--setting-sources user` reads "neither the project's settings files nor its `.mcp.json`"; skills, commands and subagents from an `--add-dir` directory "load through the `project` setting source, so they don't load when you exclude that source".
- `docs/en/memory.md`: "Project rules are skipped if you exclude `project` from `--setting-sources`."
- `docs/en/cli-reference.md` and `docs/en/agent-view.md`: backgrounded sessions and agent teams inherit `--setting-sources`. `docs/en/sub-agents.md` says hooks from settings files fire inside subagents and that subagents load the main conversation's CLAUDE.md hierarchy, but nothing about the flag or a subagent working in another worktree: not settled by documentation.
- What the interactive startup trust dialog lists: not stated (as the 2026-12-03 doc found). The design does not rest on it.

### What the probe found (Claude Code 2.1.336, 2026-12-04)

Script: a fixture repository with a `CLAUDE.md` and `.claude/rules/` canary, `.claude/settings.json` (a `SessionStart` and a `PreToolUse` hook each touching a marker file, and an `env` entry), a project skill, a project subagent, and a `.mcp.json` stdio server that touches a marker; a second branch with its own canaries and hooks checked out as a worktree; and an `--add-dir` directory holding a skill. Each run was `claude -p --output-format json --allowedTools Bash,Read,Agent`, with and without `--setting-sources user`, outside the session scratchpad (Claude Code refuses to load a `CLAUDE.md` inside a scratchpad folder, which made the first run's control inconclusive; its debug log said so).

| Run | Project hooks fired | Project `env` | `.mcp.json` server started | Project `CLAUDE.md`/rules in context | Project skill, subagent listed |
|---|---|---|---|---|---|
| Control, no flag | SessionStart, PreToolUse | set | yes | both canaries | both |
| `--setting-sources user` (+ `--add-dir`) | none | unset | no | none | neither; the `--add-dir` skill not listed, its file still readable |
| Flag; an Agent-tool subagent that `cd`s into the other branch's worktree and runs Bash there | none (neither branch's) | unset | no | none | — |
| Flag; an Agent-tool subagent with `isolation: worktree` | none | unset | no | none | — |

So: the flag leaves no command route on that the fixture exercised (hooks, `env`, stdio MCP), and Agent-tool subagents inherit it, including one in a worktree of another branch. Neither of the brief's stop conditions holds, and the design stands. One condition the 2026-12-03 doc hoped for does not: **`CLAUDE.md` does not load under the flag** (documented by the SDK page and observed). That changes the owner's cost, not the security design (§2, decision 1). Not exercised: `.claude/workflows/*.js` (the check digests them and prints them as commands either way) and skill front-matter hooks (the check treats them as unacknowledgeable, so they never load unread). The code-review run of `scripts/self-improvement.sh` names its skill by path in the prompt and reads it with `--add-dir`; the probe shows the file stays readable, and the critics it names are user-level skills, which the flag keeps.

Because the probe ran in a container and not through the launcher, the launcher's own `claude --setting-sources user` call is verified only by the hermetic tests (stubbed `devcontainer`). The commits that touch `cc-isolated.sh`, `install.sh` and the new host tool therefore carry `Live-verified: no` and `Host-tool-tested: no` with the one host check that pays them (§5).

## 2. Design decisions

Seeded with `docs/constraints.md` (H1 to H4, S1 to S11) and the brief's own criteria (S8 caps of 25 lines in `cc-isolated.sh` and 5 in `install.sh`, a host tool under 400 lines).

**Decision 1 (divergent design, three options): a checkout with no project configuration.** Under §5 as written every checkout not acknowledged runs with the flag. With the probe's finding, that drops `CLAUDE.md` from every repository the owner has not acknowledged, including ones with nothing to run.

| Option | H2 (fails closed) | S10 (owner's attention) | What it protects |
|---|---|---|---|
| A. On without asking when the walk finds no `.claude/` configuration (settings, skills, subagents, commands, workflows) and no `.mcp.json` at any depth | Yes: anything the walk cannot read keeps it off | Nothing for repositories with nothing to run | Same as B except: a configuration added by a pull inside a running container loads until the next launch, which is §5's stated residual for an acknowledged repository |
| B. Off until acknowledged, always (§5 literally) | Yes | One acknowledgement per repository the owner opens, own repositories included, or every session there runs without its `CLAUDE.md` | That mid-container case, for owners who never acknowledge; an owner who acknowledges the empty set lands at A |
| C. Off, and feed `CLAUDE.md` back with `--append-system-prompt-file` | Partly: imports, nested and parent files, and subagents do not follow | Nothing | It would load the foreign instruction text the flag happens to drop, and re-implement Claude Code's loader (S3) |

Path A: option A dominates. B's extra protection is the narrow mid-container window, which an owner closes away by acknowledging the empty set to get `CLAUDE.md` back; C fails S3 and partly H2. The launch says which case applied ("no settings file, .mcp.json, skill, subagent, command or workflow"). This deviates from §5's wording, not its intent, and the ready marker names it.

Other choices, one line each (fewer than three viable options, or one dominant):

- **Where the mark lives:** `devcontainer exec --remote-env CC_PROJECT_SETTINGS=on` on the launcher's own exec only, never a file (§5); `claude_headless_flags()` treats any other value as absent. (Removed in dispatch 3 with the helper: §7.)
- **The four direct `claude -p` calls** print only, so they get a new `--read-only` first argument that leaves out `acceptEdits`; routing them through the plain helper would have widened them to edits. Their own commit, so Q-423 (retire the self-improvement loop) can drop it. (Gone in dispatch 3 with the files they lived in: §7.)
- **Acknowledging command:** `cc-isolated --trust-config DIGEST [REPO]` (REPO last, defaulting like every other action), not `REPO DIGEST`.
- **Record:** `~/.config/claude-devcontainer/projects/<project-id>.first-open`, not in the blessed manifest: adding it would make every acknowledgement re-bless and rebuild the container, and a forger needs host write access, which beats every other check too.
- **What the digest covers:** `.claude/settings*.json`, `.mcp.json`, everything under `.claude/{skills,agents,commands,workflows}/` at any depth, every symlink under a `.claude/` and every linked instruction file, and every in-checkout script a command names; not `.claude/worktrees/` itself, nor locks and caches, which churn (the owner's checkout holds both; settings and links inside a worktree are still walked).
- **Plugins and remote MCP servers:** printed as "fetched from outside, not inspected" and acknowledgeable, as §5's residual list implies; a stdio server's command follows the command allowlist.
- **Instruction findings:** the check does not run `scripts/claude_config_audit.py` (§5 "What it prints"), because the brief's tests require a `python3` shim that fails if called, and the host tool must run no Python; it lists instruction files and `@` imports that may leave the checkout. Recorded as a gap.
- **GATE_CODE (brief criterion 6): not added.** `GATE_CODE` in `scripts/lib/dev-cycle-read.sh` names the dev cycle's merge-gate code. The new file gates what a session loads, not what a merge lands; like `cc-isolated.sh` and the four existing host tools, it reaches the host only through `install.sh`'s reviewed diff and runs from the installed, hash-checked copy (H1), and `hooks/live-verify-gate.sh` now asks its commits for `Host-tool-tested:`.

## 3. Plan as built

1. `devcontainer-config/cc-first-open.sh` (new host tool, under 400 lines): walk, model, digest, screen, launch decision, acknowledgement.
2. `devcontainer-config/cc-isolated.sh` (+19 / -8 against its merge base after the pass-3 fixes): host-tool list and check, source, `--trust-config`, the call before `devcontainer up`, the flags on the `claude` exec, usage, `--list`.
3. `devcontainer-config/install.sh` (one line changed): PAYLOAD. `hooks/live-verify-gate.sh` (one line changed, and its header comment): host-tool pattern.
4. `scripts/self-improvement.sh`: `claude_headless_flags()` adds `--setting-sources user` without the mark, and takes `--read-only`. (Deleted on main; dropped in dispatch 3, §7.)
5. Own commit: the four direct `claude -p` calls (`self-improvement.sh` PROBLEMS, OVERLAP, SOLVED; `si-morning-summary.sh` the contrastive pair) through the helper. (Same.)
6. Tests: `test/cc-first-open.bats` (new), `test/cc-isolated-functions.bats`, `test/install-host.bats` (and `test/claude-headless-flags.bats` until dispatch 3).
7. `guides/cc-isolated-usage.md`: the section "Project settings: the first-open check".

## 4. Pre-mortem: bypass families (CLAUDE.md rule for enforcement-file plans)

Assume it shipped and a foreign repository's command ran unread anyway. The routes:

1. **Flag not carried.** A `claude` the launcher did not start (a second `devcontainer exec` shell, a tmux pane started by hand). Not closed; stated in the guide. A headless `claude -p` started inside the session gets no flag either; the harness's two keep project settings out by running in a temp directory (§7).
2. **Mark forged.** (Dispatch 2 only: the mark is gone, §7.) Code in the container exported `CC_PROJECT_SETTINGS=on` for a child `claude -p`. It needed code already running, which reaches the same things directly.
3. **Digest blind spots.** A command that resolves outside what is digested: closed by the allowlist (in-checkout file or reviewed interpreter plus in-checkout file; no variables but `$CLAUDE_PROJECT_DIR`, no shell syntax), the `env` allowlist, symlink checks and NUL handling in jq output. Open: what a digested script imports, sources or reads (stated residual).
4. **Unmodelled configuration.** A settings key, hook type or front-matter key the check does not know: unacknowledgeable. A new Claude Code configuration file outside the walked names (`.claude/` files other than the digested set) would load once acknowledged without being digested: residual; the walk's name list is the place to extend.
5. **User-level persistence.** A hook planted in the per-project `~/.claude/settings.json` by code that did run: the flag keeps user settings. Stated residual, as in §5.
6. **Check degraded.** No `jq`, unreadable path, cap or timeout, unparseable file: settings off with the reason printed; tested.
7. **Screen forgery.** Newlines and control bytes in paths and values: escaped and passed through `scan_vis`; tested.
8. **Race between reading and acknowledging.** `--trust-config` recomputes and refuses on a mismatch; tested.
9. **Tool replaced on the host.** The installed copy is hash-checked by `verify_host_tools` before it is sourced; a mismatch refuses every launch, as for `cc-exit-scan.sh` and `cc-gitdir.sh`, and `--list` names it.

## 5. Verification

- Hermetic: `bats test/cc-first-open.bats test/cc-isolated-functions.bats test/cc-verify.bats test/cc-host-tool-sources.bats test/hooks/live-verify-gate.bats test/install-host.bats test/guides-paste-check.bats`; `scripts/hermeticity-lint --root .`. Results are in the review rubric.
- Live, owner's one host check (pays the `Live-verified: no` and `Host-tool-tested: no` trailers): after `install.sh`, run `cc-isolated` on a checkout with a `.claude/settings.json` hook anchored at `"$CLAUDE_PROJECT_DIR"`; the screen prints, and inside the session `ps -o args= -C claude` shows `--setting-sources user`; then `cc-isolated --trust-config <digest> <repo>` and relaunch: the line says on, and `ps -o args= -C claude` shows no `--setting-sources`.
- A smoke run of the check against the owner's main checkout (read-only, from this worktree, record dir in the scratchpad): 4.4 s, acknowledgeable, digest printed; 464 lines of screen, mostly nested benchmark repositories' `settings.local.json` printed in full.

## 6. Review-fix loop

Failure-pattern skip: the branch's fixes close gaps in this branch's own new check (allowlist spellings, unchecked statuses), which FP-036 (an unmodelled value treated as allowed) and FP-039 (a failure swallowed) already describe; no new class.

Pass 1 (code-review `--loop-pass`, fact-check k=1 at 9d40f980; short-circuited on behavioural reds, security critic dispatched under the enforcement-file rule). Fixed in the pass-1 fix commit:

- Fact-check claims 3, 5, 18: a digested file could differ from the one that runs. `fo_cmd` now refuses any literal `@` before `@R` stands in for `$CLAUDE_PROJECT_DIR`, and a first word holding `=` (a leading assignment); an MCP server whose command or args hold `$` or `@` (Claude Code expands `${VAR}` there) is unacknowledgeable.
- Claim 2b: `fo_jq` writes jq's whole output to a file and refuses on a non-zero status, and the per-server argv parse refuses an unreadable list.
- Claim 2c: the depth walk's status is read; a failure or timeout is an error.
- Claim 2d: front-matter `hooks`/`mcpServers` are matched in the listed key spellings (pass 2 found that "any YAML key spelling" overclaimed: quoted, indented, a blank before the colon, a flow mapping, CRLF, a byte-order mark); a linked instruction file or rule counts as configuration, is digested, and one leaving the checkout cannot be acknowledged.
- Claims 6, 10, 12, 16, 20, 24, 25, 26, 29, 30: comment, guide and test-name text corrected.
- Claims 11 and 33: the wrong caller named here (FP-039 line above) is corrected; commit 9d40f980's message is history and stays as written.

Each new path has a bats case in `test/cc-first-open.bats`, checked to fail against the pre-fix `cc-first-open.sh`. The slow suite's other failures were this branch's own: the implementer stub in `test/scripts/self-improvement-clean-state.bats` (now accepts `--setting-sources user`, only `user`), the `--trust-config` shape block in the guide (now `text`), and `test/cc-verify.bats`'s self-check copy (now includes `cc-first-open.sh`).

The pass-1 security critic did not report within the 30-minute cap, so dispatch 2 ended stopped; the next dispatch reruns the loop from pass 2.

## 7. Dispatch 3: main retired the self-improvement loop

The owner answered Q-427 (the stop of dispatch 2) with [1], re-dispatch. Meanwhile main retired the self-improvement loop (Q-423 [2], commit 9c392ac1) and deleted `scripts/self-improvement.sh`, `scripts/lib/si-morning-summary.sh`, `claude_headless_flags()` and their tests. Merging main (b9602221) hit modify/delete conflicts on those four files; each was resolved by taking the deletion, which is what criterion 3's separate commit was for.

**Decision 2 (one line, one dominant option): the headless half and the launcher's mark go.** With `claude_headless_flags()` gone, nothing reads `CC_PROJECT_SETTINGS=on`, so it would ship present-but-inert (H2); the commit after the merge removes it from `cc-first-open.sh` and `cc-isolated.sh` (one line there rewritten in place). The two live headless calls on main keep a checkout's project settings out already: `scripts/lite-review.py` runs `claude -p` in an empty temp directory, and `test/skills/generate-reports.bash` in a temp copy of its fixture with `--restricted --safe-mode`; adding a flag there is outside this brief's Paths and buys nothing. Criterion 3's test (every `claude -p` under `scripts/` takes its flags from the helper) went with the helper. The other options (keep the mark for a future helper; add `--setting-sources user` to the two calls) fail H2 and S6, or the brief's Paths.

**Decision 3 (one line, one dominant option): relative command scripts cannot be acknowledged.** Claude Code runs hooks, helpers and the status line from the session's current directory, so a relative script digested at the settings root can differ from the one that runs after a `cd` (security pass 2, finding 2). Requiring `"$CLAUDE_PROJECT_DIR"/` or `/workspace/` (what Claude Code's hook documentation recommends) is the only option that keeps "the digested file is the one that runs"; modelling the cwd is not possible statically. Relative paths that hold a slash (`tools/srv.js`, `./srv.js`) stay acknowledgeable for `.mcp.json` stdio servers, which start once from the project root; since review pass 1 of the 2026-12-09 unit (rubric A1), a bare `node srv.js` is refused, because an interpreter's first argument without a slash can be an option's value (`node inspect x.js`).

Pass 2 (code-review `--loop-pass`, fact-check k=1 at 6f46d46a and all five critics: the loop's one short-circuit was spent in pass 1). No red; eleven amber rows (rubric `docs/reviews/code-review-rubric-2026-12-06-feat-first-open-check.md`). Fixed in the pass-2 fix commit, each new path with a bats case checked to fail against 6f46d46a's `cc-first-open.sh`:

- A1: front-matter lines that could spell a key another way (a backslash escape; `?`, `*`, `&`, `%` where a key starts) count as naming `hooks`, so they keep settings off; "any YAML spelling" is gone from the comment, guide and test name.
- A2: decision 3 above.
- A3: a device, FIFO or socket where a file is expected (a link to `/dev/zero`) is never read and cannot be acknowledged; a rejected settings file or skill is not read further; reading the matched files has its own `FO_TIMEOUT` deadline.
- A4: `fo_trust` checks each write step itself and says "Nothing recorded" on a failure, since the launcher calls it where errexit is off.
- A5: `--list` looks for `*.profile` files, so `.first-open` records no longer break it (`cc-isolated.sh`, no new line).
- A6: `FO_CLAUDE` is set narrowed when the tool is sourced, not only in `fo_launch`.
- A7 to A10: header comment, on line, guide, research doc and test names corrected (fact-check claims 4, 5b, 9, 13, 14, 17, 18, 22, 24b, 25b, 26, 33, 34, 36; api-consistency F5).
- A11 (four names for one concept): kept, with a revisit trigger in the rubric: rename before the first owner acknowledgement outside this repo, if the owner finds the names confusing at the host check.

Failure-pattern skip (pass 2): the fixes close gaps in this branch's own new check (a key spelling the matcher did not model, a status errexit does not see), which FP-036 and FP-118 already describe; no new class.


Pass 3 (the final confirming review at d7a87e99, k=3 fact-check) found nine amber rows, A12-A20 in `docs/reviews/code-review-rubric-2026-12-06-feat-first-open-check.md`. The fix commit after d7a87e99 closes A12-A19:
- `--list` checks `cc-first-open.sh` like the launch does; the guide's refusal row names the three tools the launcher runs or sources.
- `fo_due` checks the FO_TIMEOUT deadline per record inside one settings file and per named script, and stops once FO_ERR is set; FO_MAX_READ (64 MiB) bounds any single read.
- The walk prunes `.git` only outside `.claude/`.
- The anchoring reason is printed only for relative words; the rest get the allowlist reason. The unreachable linked-directory branch is gone.
- Header, guide, this doc and test names corrected.
A20 (allowlists track Claude Code `latest`) is acknowledged: the version watch belongs to the dev cycle. The loop's 3-iteration cap is reached, so these fixes are tested (each new test fails on d7a87e99) but not re-reviewed.

Failure-pattern skip (pass 3): the fixes close gaps in this branch's own new check (an unextended host-tool list, an unbounded read, an over-broad prune); no shipped failure pattern describes them.

## 8. Dispatch 4: cap and size

Dispatch 3 ended without a marker after writing the pass-3 fixes. Dispatch 4 ran the named suites (421 tests, all pass; `scripts/hermeticity-lint --root .` passes), committed the fixes (e1db5b7c) with override-log rows for A11, A20 and C1-C12, and ran the size re-check: **972 changed code lines against main** (`cc-first-open.sh` 398, `test/cc-first-open.bats` 388, `guides/cc-isolated-usage.md` 95, the rest 91), past the ~800 limit. No earlier pass ran the re-check (no `Size:` line on the branch); the brief's own shape (a host tool under 400 lines plus the tests §5 lists) already sits above it. The fix-drift lite review refused the range (324 KB > 192 KB, the pass-3 review reports included), so the fix commit was not drift-checked either.

Cap decision: **escalate** (review-fix-loop's default when the branch has no part that merges usefully alone). A split exists on paper: the host tool and its tests (786 lines) as a lower unit, the launcher wiring and guide (about 190) above it. But the lower unit is inert on main until the upper lands (S6, a call site something runs), and doing it needs history this loop may not move. So the owner decides, as one question:

How should this branch land, given the 3-pass review cap is reached and it is 972 changed code lines against an ~800 limit?

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Waive to ~1000, review once more (pick)** | Grant a size waiver and one more review pass (iteration 4 of 4) over the pass-3 fix commit only, then merge | One answer; one more loop dispatch | A small extra review cost if the fixes were fine |
| **[2] Waive to ~1000, merge after your review** | Your merge review covers the A12-A19 fixes, which no critic has re-read | Reading the fix commit e1db5b7c yourself | An unreviewed fix bug ships (each fix has a test that fails without it) |
| **[3] Split** | Host tool and tests land first, inert; launcher wiring and guide follow on a new branch | Two more review loops | The inert tool sits on main until the second unit lands |

Tentative pick [1]; tiebreaker: it keeps the "every fix re-reviewed" property at the cost of one bounded pass, and the brief's own scope set the size.

## 9. Unit 1 of the split: the host tool alone (brief 2026-12-09-first-open-host-tool)

The owner answered the §8 question with [3], split (Q-435, `docs/human-author/answers-12-09-26.txt:14`). Branch `feat/first-open-host-tool`, from main at b716675e, brings over from facc8648 only `devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, this doc, the review records it cites (the 2026-12-06 rubric and pass reports) and the override-log rows for `feat/first-open-check`.

**Inert on main.** Nothing sources or runs `cc-first-open.sh`: `cc-isolated.sh` does not source it, `install.sh`'s PAYLOAD does not ship it, the bless does not hash it, and no `claude` gets `FO_CLAUDE`. The tool's header comment says so. Its tests source `cc-isolated.sh` for `scan_vis` and `projects_dir`, then the tool itself, the order the wiring will use; the cases are otherwise as at facc8648, except the device-link case's `bash -c`, which sources the tool too. This unit's own review-fix loop then changed the tool and added cases: `docs/working/research-2026-12-09-first-open-host-tool.md` lists them.

**The hook's host-tool pattern stays with the wiring.** `test/hooks/live-verify-gate.bats` ("the hook's host_tools regex names exactly host_tool_files, no more") pins `hooks/live-verify-gate.sh`'s `host_tools` regex to `cc-isolated.sh`'s `host_tool_files()`, and this unit may not touch `cc-isolated.sh`. Adding the name to the hook alone fails that pin, and loosening the pin would weaken the test that keeps the two lists together. The hook that gates commits is also the installed copy (constraint H1), so a branch edit would not have asked this unit's own commits for the trailer; they carry `Host-tool-tested: no` by hand.

**What the second unit wires** (all at facc8648, `git diff 22e0d3bb facc8648 -- <path>`):

- `devcontainer-config/cc-isolated.sh` (+19 / -8): `cc-first-open.sh` in `host_tool_files()`, in both `verify_host_tools` calls (launch and `--list`), and sourced after `cc-exit-scan.sh`; `--trust-config DIGEST [WS]` in usage, argument parsing and dispatch to `fo_trust`; `fo_launch` before `devcontainer up`; `"${FO_CLAUDE[@]}"` on the `claude` exec; the refusal text names "acknowledge"; `--list` counts only `*.profile` files (rubric A5).
- `devcontainer-config/install.sh`: `cc-first-open.sh` in PAYLOAD.
- `hooks/live-verify-gate.sh`: `cc-first-open.sh` in `host_tools` and its header list.
- Tests: `test/cc-isolated-functions.bats` (stub file in setup, the host list pins, `--list` output, the no-configuration and narrowed-launch cases; facc8648 adds no `--trust-config` case, so the launcher's parsing of it needs one), `test/cc-verify.bats` (the self-check copy), `test/install-host.bats` (the payload list).
- `guides/cc-isolated-usage.md`: the section "Project settings: the first-open check" and the refusal row (rubric A13).
- `test/cc-first-open.bats`: drop the direct `source` of the tool in setup and in the device-link case's `bash -c` once `cc-isolated.sh` sources it, and the header sentence saying nothing wires it.
- `devcontainer-config/cc-first-open.sh` itself, which facc8648 adds but its wiring does not edit: replace the "NOT YET WIRED" header lines, and check that the present-tense caller comments (`fo_launch` "called by the launch action", `FO_CLAUDE` "read by cc-isolated.sh", `fo_trust` "the launcher calls this") are true of the wiring as built (rubric A5 of `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md`).
- The items the 2026-12-09 review loop deferred to this unit (rubric `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md`): A9 (links under a worktree's `node_modules` inside `.claude/` are configuration records), A15 (every non-ASCII-named file in such a worktree is walked and counted), C15 (advisory names in such a worktree are counted), all three one missing idea of a checkout nested under `.claude/`; the leftmost-match residual of R3; and the reason texts' and the case rules' copies (architecture final #3), which one table-driven test could pin once the header lines are free.
- Then the owner's one host check, §5 "Live", which pays this unit's `Host-tool-tested: no`.
