# Research: the mod check as gate code

- **Goal**: Treat `scripts/cc-mod-check.sh`, the check that refuses planted mods, as gate code everywhere the repo lists gate code.
- **Problem framing**: A script whose exit status decides whether an image builds and a session starts can be changed by a self-merge and does not show as gate drift at a release. Considered and discarded: "the check is too weak" (what it does and its exit codes are out of scope).
- **Project state**: This branch adds one path to the gate-code and enforcement lists · follow-up to the two units that built the check (merges f54d2405 and df82044d) · not blocked (cite: docs/working/briefs/2026-12-23-mod-check-gate-code.md)
- **Task status**: in-progress (implementation and review)

## What exists

- **`GATE_CODE`** in `scripts/lib/dev-cycle-read.sh` is one regular expression. `scripts/build-loop.sh` reads it for the self-merge floor (`floor`), for the heading an approved merge needs (`merge-gate-…`), for in-cycle fixes, and to check a closing line that says the image holds main's gate code. [observed]
- **Copies of that pattern.** Searched with `rg --hidden` over the tree without `docs/reviews/`, `docs/working/` and `archive/`, for `GATE_CODE`, `cc-exit-scan`, `cc-gitdir`, `eleven checks` and `11 checks`:

  | Copy | Pinned by a test before this work |
  |---|---|
  | `skills/dev-cycle/SKILL.md` step 0.1, the PATHS line | yes, `build-loop-orchestrator.bats` |
  | the same step's paste, its check count, and the prose "all eleven checks … PATHS' eight" | yes, except "PATHS' eight" |
  | step 7's merge-entry heading rule | yes |
  | `test/scripts/build-loop-orchestrator.bats`, the literal | it is the pin |
  | `scripts/build-loop.sh` header, `--approved` paragraph (prose) | no |
  | the comment above `GATE_CODE` (why each path is there) | no |

  `test/scripts/git-exec-state.bats` reads the lib's pattern at run time and holds no copy. `docs/constraints.md` names the variable, not its value. [observed]
- **The hook** `hooks/live-verify-gate.sh` has two pattern lines: `enforcement` (asks for `Live-verified:`) and `host_tools` (asks for `Host-tool-tested:`). `scripts/live-verify-trailer-scan.sh` reads both lines from the default branch's tip and from its cursor. [observed]
- **Where the script runs.** The Dockerfile runs it twice during the build. The launcher runs it in the container before each session and on `--probe-only` (`probe_mods` in `devcontainer-config/cc-isolated.sh`), and refuses to start on a non-zero exit. [observed]
- **How it is hashed.** `install.sh` stages `scripts/` into `claude-home/`, which `enforcement_files()` walks, so the bless covers the installed copy. The repo path was in no list. [observed]

## Design choices

**Which trailer (divergent design, short form).** Constraints: H2 (a gate fails closed and names what it lacks), H3 (tests run in the sandbox), S1 (friction in proportion), S3 (one mechanism per job), S8 (small).

| Candidate | Says the right thing? | Cost | Result |
|---|---|---|---|
| **A. `Live-verified:`** (add the path to `enforcement`) | Yes: `cc-isolated --probe-only` runs this very script in a container and records a pass, which is what the trailer's value reports | one alternative in one pattern | **chosen** |
| B. `Host-tool-tested:` (add to `host_tools`) | No: that trailer means "no live probe can exercise this" (decision log row 71), and a test holds the pattern to `host_tool_files()`, so the launcher would have to hash a file it never runs on the host | a second list, a test's literal | pruned: false statement |
| C. Both trailers | Half of it false, as B | two lists | pruned, as B |
| D. A third trailer for scripts under `scripts/` | Yes, but it says no more than A | new code in the hook, the scan and two suites | pruned by S3 and S8 |
| E. List it in `enforcement_files()` and derive the hook's set | That function lists paths in the installed config directory, where `scripts/` is not at the root | changes the bless | pruned by S8; no gain, since `claude-home/` is hashed already |

A is the only survivor (Path A): decided without a question.

One-line notes on the smaller choices:

- **Anchored pattern.** `^scripts/cc-mod-check\.sh$`, as `install.sh$` is: a stray sibling such as `cc-mod-check.sh.orig` runs nowhere.
- **The test file stays out.** `test/scripts/cc-mod-check.bats` decides no build and no launch, and no other gate's test is in the lists.
- **The `cc-verify.sh` text.** The brief calls it a comment. It is the heading the tool prints for step 6, the only text in that step that names the probe, so that heading is what changes.
- **A decision-log row** records that the script is in both lists, as row 95 does for the two scan files.

## Invariants

- The PATHS line, `GATE_CODE` and the paste's count agree. [observed: `build-loop-orchestrator.bats` computes the count from PATHS]
- The scan models exactly one set line and one applying line per pattern, so the hook's new path goes inside the existing quotes. [observed: `patterns()` in the scan]
- The digest in `test/scripts/live-verify-trailer-scan.bats` blanks both pattern values, so a pattern-only change leaves it as it is. **The brief expected both to change; they need not.** The digest stays, and a new case shows the scan judging the new path. [observed: the suite passes]
- `skills/dev-cycle/SKILL.md` is edited by another build now, so only the pinned lines and the counts change here.

## Prior art

`devcontainer-config/cc-exit-scan.sh` and `cc-gitdir.sh` joined `GATE_CODE` and its copies in merge 6977b1a4 (decision log row 95); the hook already listed them as host tools.

## Gotchas

- Failure-pattern grep: FP-153, FP-192
  - Command: `grep -inE 'gate_code|gate-code|live-verify|trailer|mod-check|pinned|digest|count' docs/failure-patterns.md`; the other hits concern evals and other counts.
  - FP-153: counts written from memory. The paste's count is computed in the test, and "PATHS' nine" gets a pin here.
  - FP-192: a paste broken at a path argument ran something else. The paste keeps its shape; only its numbers and PATHS change, and the test breaks it at every word.
- `scripts/cc-mod-check.sh --help` prints its header, so the header is output as well as comment.
- The hook lets a comment-only change through without a trailer, and the scan lists it. The commits here carry their trailers anyway.

## Pre-mortem

`docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md`.

## Files read

Last verified: 2026-12-23

scripts/cc-mod-check.sh
scripts/lib/dev-cycle-read.sh
scripts/build-loop.sh
scripts/live-verify-trailer-scan.sh
hooks/live-verify-gate.sh
hooks/wiring.json
skills/dev-cycle/SKILL.md
devcontainer-config/Dockerfile
devcontainer-config/cc-isolated.sh
devcontainer-config/cc-verify.sh
guides/devcontainer-setup.md
guides/cc-isolated-usage.md
README.md
docs/decisions/log.md
docs/constraints.md
docs/working/watching.md
docs/working/research-2026-12-23-mod-check-at-launch.md
test/hooks/live-verify-gate.bats
test/scripts/live-verify-trailer-scan.bats
test/scripts/build-loop-orchestrator.bats
test/scripts/build-loop-check.bats
test/scripts/build-loop-merge.bats
test/scripts/git-exec-state.bats

## For the dev cycle

- **Release.** This merge changes gate code (`scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh`, `skills/dev-cycle/`), so it needs a `merge-gate-` entry and shows as image lag. Until the release is installed, the gate that runs is the old one: it would still self-merge a change to `scripts/cc-mod-check.sh`.
- **Live check owed.** The commits say `Live-verified: no` and `Host-tool-tested: no`. The next `cc-isolated --probe-only` after the release covers the first (watch Q-511, the mod check's first run at a launch on the owner's machine, already asks for that run). The next `cc-verify` run covers the second; only a printed heading changed there.
- **Watch Q-387** (commits on main that lack a trailer): its next reading after this merge prints a fourth note, that the hook's patterns differ between the cursor and the tip. That is expected once. The older commits to the script all lie before the current cursor, 09bb6e06.
- **Still open, for the owner if wanted:** the lines that call the check (two in `devcontainer-config/Dockerfile`, one in `devcontainer-config/cc-isolated.sh`) are not gate code, so a self-merge could drop them with only a trailer. Listing those files would cost the owner a merge entry for every launcher or Dockerfile change. Nothing here proposes it.
