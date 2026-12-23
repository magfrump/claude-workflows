# Research and plan: the managed file that refuses mods, and its build check (unit 1)

- **Goal**: Build unit 1 of the mod-gap design: a root-owned managed settings file in the cc-isolated image that makes Claude Code refuse mods, and a check that stops the image build when a planted mod still loads.
- **Problem framing**: The control is one line of JSON that did nothing under two plausible spellings, so the work is mostly a check that cannot pass for the wrong reason. Considered and discarded: "add the setting and assert its text", which would have passed with either dead spelling.
- **Project state**: delivers unit 1 · unit 2 (the launch check in `cc-isolated.sh`) follows · not blocked (cite: docs/working/research-2026-12-22-mod-gap-design.md)
- **Task status**: complete

## What was built

- `scripts/cc-mod-check.sh`: plants four mods, starts one logged-out session, reads Claude Code's verdict on each. Exit 0 as expected, 2 usage, 3 the opposite, 4 cannot tell.
- `devcontainer-config/Dockerfile`: the control step, the file, the check, at the end; `CLAUDE_CODE_REFRESH` on the install line.
- `test/scripts/cc-mod-check.bats`: 21 cases, with a stub `claude`.
- `guides/devcontainer-setup.md`: "Mods do not load", "When the mod check fails", "Refreshing the image's Claude Code", and the image-lifecycle item.

## The design still holds on 2.1.356 (criterion 6)

The design measured Claude Code 2.1.354; the container now has 2.1.356. Its stored harness was re-run in a temp dir, with `HOME` and `CLAUDE_CONFIG_DIR` inside it, logged out, under the design's tracer (which points reads of `/etc/claude-code` at a stand-in directory). [observed]

- `managed-file.sh`: 521 lines of output, as in the stored run. A diff that ignores times, versions and temp names, read for its first 40 lines, showed only the optional installed plugins that were not copied in this time.
- `mod-check-cases.sh`, with the design's sketch and then with the finished script: every case ended with the exit code of the design's table. The long-id file stopped all four planted mods; the short id and the top-level key stopped none. For the finished script one `sed` address in the harness was changed, because the line it matched is gone.
- Unchanged from the design: the stand-in file was not root-owned and not at the real path. The first image build is what shows that.

## The sketch, read afresh (criterion 3)

The method holds. The main changes, and why (smaller ones: `timeout`'s own exit 125 also counts as "did not start", and the version is printed without its suffix):

| In the sketch | Now |
|---|---|
| A mod with one "left out" line and one line in unknown words counted as refused | Unknown words make the mod unclear: exit 4 |
| A refusal was any line containing "left out" | The whole phrase `: hooks module left out by ` |
| `claude` crashing (signal other than KILL) after logging four refusals passed | Any death by signal is exit 4 |
| No message gave a way forward, which criterion 4 asks for | Exits 3 and 4 name one and the guide section |
| Ctrl-C while `claude` ran: if `claude` caught the signal and exited by itself, bash carried on, and a stub that had logged four refusals passed | A trap ends the check with exit 4 once `claude` has ended, and then removes the temp dir |
| A relative `TMPDIR` gave relative paths, and a cleanup from `/` that missed the dir | The temp path is resolved first |
| A failed write of a config file made the script say only "no verdict" | It stops with its own message |
| Up to 300 bytes of `claude`'s stderr were printed as they came, so a line of it could look like the script's own | One line, control bytes replaced |
| The control's exit 3 said "with no managed file", which it does not know | It names both possible causes |

## Choices

None had three viable options, so divergent design was not run.

- *Where the steps go in the Dockerfile:* the end, as the design says. The script arrives with the per-project payload layer, so the check runs again for each egress profile and each blessed config (about a second here).
- *The way forward on exit 4:* "run it once more", then the guide. A slow machine is the likeliest cause that a retry mends.
- *The plan lives in this doc:* a separate plan file is outside the brief's Paths line.
- *The JSON is tested as text,* not by running the `RUN` line: that would write `/etc`.

## Plan

Steps: 1 re-run the harness; 2 script; 3 Dockerfile; 4 tests; 5 guide; 6 review. Order: `1 → 2 → [3, 4, 5] → 6`. The test table is the design's (its "Build plan"), so `test-strategy` was not run again.

**Pre-mortem**: the design doc's "Pre-mortem" section, four stories. This unit carries the mitigations of 1 (the refresh argument, with a test) and 3 (a refusal needs Claude Code's own line).

**Bypass families** (from the design's threat table): a mod planted by a script write; a symlink swapped for a real directory; a synced account plugin; a plugin cache rewrite or new install record; the project skills folder; `--plugin-dir` or `--plugin-url`; the dev-mods auto-enable; a Claude Code that is replaced or updates itself; a `claude` or `python3` earlier on `PATH`; a mod arriving by merge. The file covers every load path measured. Not covered here: a self-update after the build (unit 2), and the logged-in-only paths (synced plugins, dev-mods, server flags: inferred refused, not seen).

**Failure modes and their guards:** a cached old Claude Code stops the first build (refresh argument, tested); the file is unreadable to `node` (both checks run as `node`, tested); a dead spelling (the check reads behaviour, and the long id is tested); the check passes with no session (exit 4 cases).

## Invariants

- The image still ends as `USER node`. [observed: tested]
- Every `COPY` source and the per-project tail stay as they were. [observed: `test/cc-isolated-functions.bats` passes]
- The owner's choice of `latest` stands. [observed: `CLAUDE_CODE_VERSION` unchanged]

## Prior art

The `/etc/cc-egress-profile` lines write a root-owned file the same way. The design's sketch is the script's ancestor.

## Gotchas

- Failure-pattern grep: FP-120, FP-150, FP-162, FP-168 (see Prior failures section)
- Failure-pattern skip: the fix commits mend this unit's own review findings before it merges; none is a shipped bug with a cause worth grepping for
- The write guard refuses a Bash command whose text names a managed settings file or a protected `.claude` path (hooks, settings), even when it writes elsewhere. The script, the Dockerfile lines and this doc were written with the Write and Edit tools.
- bats may start tests with SIGINT ignored, which bash cannot trap. The Ctrl-C test restores the default first.

### Prior failures

- **FP-120** (an empty observation judged ok) and **FP-162** (a probe that could never pass): a refusal needs a line for every mod, and the control step shows the mods can load.
- **FP-150** (a probe that ran with its subject missing): the control step is tested to come before the file.
- **FP-168** (a bare `! grep` cannot fail a bats test): negative checks here use `[[ ]]` or an explicit `return 1`.

## For the dev cycle

- **Unit 2 (the launch check in `devcontainer-config/cc-isolated.sh`) can be filed.** What it needs to know:
  - Call `/opt/claude-workflows/scripts/cc-mod-check.sh` with no argument, as `node`. Never `--control`: with the file in place it exits 3. On exit 4, show the script's own lines and do not add that the control may still hold: one kind of exit 4 (`admitted, did not run`) means that a mod got in.
  - A failure with exit 3 or 4 prints its finding on stderr (after bash's own `Killed` line, if `claude` was killed), then a line starting `cc-mod-check: way forward:`. The launcher should print its own rebuild commands after that. Success prints one line on stdout, ending with the seconds taken.
  - The version is printed as `2.1.356`, without `(Claude Code)`.
  - It can take 65 seconds (a limit of 60, then 5 before a kill). A SIGTERM is acted on once `claude` has ended, so within the same limit.
  - Branch on the exit code, never on the text, and do not pass 3 and 4 on as the launcher's own status (there they describe the exit scan). Text from `claude` is cut to 300 bytes, on one line, printable ASCII only; the design's `scan_vis` step does no harm.
  - The guide says in "Mods do not load" that the check does not cover a Claude Code that updated itself. Unit 2 changes that.
  - The script runs logged out, so unit 2 cannot see managed settings that an organization sends to the account. By default those replace the file (the guide says so). The logged-in half of Q-494, below, is what would show it.
- **Q-494 (the watch for the file seen working in a real image) needs different words.** Its first observation is a line in the image build's output, which only the host sees. A loop inside the new container can make an equal one: `/etc/claude-code/managed-settings.json` is there, root-owned and mode 0444, and `/opt/claude-workflows/scripts/cc-mod-check.sh` prints "refused all four planted mods" and exits 0. Its second observation (a logged-in session logs `hooks module left out by` for a planted mod) stands. Its interim line should say that mods still load until the image is rebuilt from a release holding this unit.
- **Wanted, and refused to this unit by the self-merge floor:** adding `scripts/cc-mod-check.sh` to the gate-code list `GATE_CODE` in `scripts/lib/dev-cycle-read.sh` and to the enforcement list in `hooks/live-verify-gate.sh`, and naming it among the live headless `claude -p` callers in the repo's instruction file.
- **The next release reinstalls Claude Code** (the refresh date), and rebuilds the small Lean layer. Moving `ARG CLAUDE_CODE_VERSION` down beside it would make a version hold cheap, at the cost of one full rebuild: worth doing with the next change that rebuilds the upper layers anyway. If `latest` on that day fails the check, no session starts; the guide has the edits that get past it.

## Files read

Last verified: 2026-12-22

docs/working/briefs/2026-12-22-cc-mod-check-build.md
docs/working/research-2026-12-22-mod-gap-design.md
docs/working/watching.md
runs/mod-gap-design-2026-12-22/
devcontainer-config/Dockerfile
devcontainer-config/devcontainer.json
devcontainer-config/install.sh
guides/devcontainer-setup.md
hooks/live-verify-gate.sh
docs/failure-patterns.md
test/cc-isolated-functions.bats
