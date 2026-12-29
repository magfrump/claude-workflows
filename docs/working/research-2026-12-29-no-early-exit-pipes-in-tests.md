# Research: test searches that can fail on a match, under `pipefail`

Brief: `docs/working/briefs/2026-12-29-no-early-exit-pipes-in-tests.md` · Date: 2026-12-29 · Branch: test/no-early-exit-pipes

## Result

- 12 unsafe searches, all in `test/cc-isolated-functions.bats`. All 12 now read a here-string.
- Ten expect a match and could fail wrongly. Two expect no match and could pass wrongly.
- No unsafe place found in any other file under `test/`, inside or outside the brief's `Paths:`.
- One script under test has the same fault: `memory_review` in `devcontainer-config/cc-isolated.sh` (see "For the dev cycle"). Not changed.

## Cause

`test/cc-isolated-functions.bats` sources `devcontainer-config/cc-isolated.sh` in `setup()`. That script runs `set -euo pipefail`, and bats runs `setup()` and the test in one shell, so every test in the file has `pipefail` on. `grep -q` stops at its first match. If the writer still has text to write, it dies of a broken pipe (141), and `pipefail` makes that the pipeline's status.

This is FP-175. The mechanism was measured in `docs/working/research-2026-10-29-skill-frontmatter-flake.md` and is not measured again here.

- H1: with text longer than a pipe holds after the match, these searches misread their match every time · tested: the reproduction below, five runs · result: confirmed · learned: the first wrong search in a test hides those after it, so the "before" run shows one failure per test, not one per search.

## Reproduction

A scratch script (not committed) copies the `setup()` and helpers of `test/cc-isolated-functions.bats` and seven of its tests into a new file, next to links to `devcontainer-config/` and `test/hooks/`. In each test it adds 30,000 filler lines (about 470 KB) to the end of the searched text, after the text the test looks for. Two extra copies of the PAYLOAD test have a fault planted, for the searches that expect no match. The rebuild-hint test holds a `head -1` read judged safe below.

Reproduction: `python3 mk.py "$PWD" OUT && bats OUT/test/padded.bats`, run five times on the old file and five times on the new one. The five runs agreed each time.

| Padded test | Before | After |
|---|---|---|
| compute_manifest covers the config files (5 searches) | fails, status 141 at the first search | passes |
| claude-home files are hashed file by file | fails, 141 | passes |
| compute_manifest covers claude-home, under errexit | fails, 141 | passes |
| a symlink in claude-home is blessed by its target | fails, 141 | passes |
| a fresh bless is NOT verified live | fails, 141 | passes |
| every regular file in PAYLOAD is hashed (the lookup) | fails: "PAYLOAD item not hashed: devcontainer.json", though it is | passes |
| rebuild_hint names the launcher (`head -1`) | passes | passes |
| planted: `cc-push.sh` in both lists | the "in both lists" check misses it; the test fails later, on the lookup's false report | fails: "in both lists: cc-push.sh" |
| planted: the image COPYs a tool from the host list | **passes** | fails: "the image COPYs host tool init-firewall.sh" |

The last two rows also show that the two searches that expect no match still fail when they should. For searches that expect a match, a second scratch file takes the wanted text out of what is searched. The `cc-sni-proxy.py`, `claude-home/hooks/h.sh`, `claude-home/link` and `Next: cc-isolated` searches each then fail.

## Every place looked at

How: `rg pipefail test` for each file, helper and body that sets it; every `source`, `.` and `load` line in `test/` against the list of scripts that set it; then every single `|` in the shells found. `rg SHELLOPTS` finds nothing in the tests or the scripts, so no child shell inherits the option that way. bats 1.8.2 sets it in its own launcher process, not in the shell that runs a test.

### The test's own shell has `pipefail`

| Place | Reader | Verdict |
|---|---|---|
| `cc-isolated-functions.bats`, "compute_manifest covers the config files": 5 searches | `grep -q` | fixed |
| same file, "claude-home files are hashed", "covers claude-home even when projects/ is empty", "a symlink in claude-home": 1 each | `grep -q` | fixed |
| same file, "a fresh bless is NOT verified live" | `grep -qx` | fixed |
| same file, PAYLOAD test: the item lookup | `grep -qx` | fixed |
| same file, PAYLOAD test: "in both lists" and "the image COPYs host tool" (expect no match) | `grep -qx` | fixed |
| same file, by-hand command test and rebuild-hint test: `"$(echo "$output" \| head -1)"` compared with a string | `head -1` | safe: the test reads the printed line, and the status of a `$(…)` inside `[ ]` or `[[ ]]` is dropped. The padded run shows it for the second |
| same file, every other pipe | `sort`, `sed` without `q`, `wc`, `tail -n +2`, `sha256sum`, `grep -v`, `cut`, `awk` without `exit` | safe: each reads to the end |
| same file, and a `cc-push.bats` test whose shell has no `pipefail`: `head -c 300 /dev/zero \| tr` | `tr` | safe: `head` is the writer here, and `tr` reads to the end |
| `cc-memory.bats` | none | safe: no pipe in the file |
| `cc-first-open.bats` | `tee` | safe: reads to the end |
| `cc-push.bats`: two tests source `cc-push.sh` | none in those two tests | safe |

### A body or script that sets `pipefail`

| Place | Verdict |
|---|---|
| `bash -c 'set -euo pipefail; …'` bodies in `scripts/dev-cycle.bats`, `scripts/build-loop-check.bats`, `scripts/dev-cycle-landings.bats`; `bash -euo pipefail -c` in `hooks/live-verify-gate.bats` and `cc-isolated-functions.bats` | safe: no pipe in any body. In the first four files the checks on the output run in the test's shell, which has no `pipefail`; the last file is in the table above |
| `install-host.bats`, `run_pty` and `run_pty_feed`: `writer \| script … \| tr` | safe: not a search. The writer sends a few short answers, at once or at a prompt, and `tr` reads to the end |
| `bash -c 'source "$1"; …'` bodies that load a script which sets it (`scripts/health-check.bats`, `cc-memory.bats`, `cc-first-open.bats`, `cc-push.bats`, `cc-host-tool-sources.bats`, `cc-isolated-functions.bats`) | safe: no pipe in any body |
| bodies and subshells that load `scripts/lib/dev-cycle-read.sh` (`scripts/board.bats`, `scripts/dev-cycle.bats` and others) or `scripts/lib/runtime-log.sh` (`scripts/dev-cycle-runtime-log.bats`) | safe: each file sets `pipefail` only inside functions, with `local -` |
| `init-firewall-rules.bats`, `scripts/confine-tests.bats`, `scripts/board.bats`, `scripts/health-check.bats` | safe: the word is in a comment or in searched text; none sets it |
| `skills/generate-reports.bash` | safe: tests run this script and do not load it. Its one shell pipe goes into `claude`, not into a search |
| `test/lib/`, `hooks/hermetic-git.bash` | safe: neither sets it |

### `test/skills/`

45 files there use `| grep -q`. In the whole folder only `generate-reports.bash` sets `pipefail`, and nothing loads that script. No file from outside the folder that a test there loads into its own shell sets it either. So these searches are safe and unchanged.

## Design note

One form dominates, so no divergent-design pass: a here-string, the form used at the earlier FP-175 fixes. Hiding the 141 or turning `pipefail` off would keep the cause, and the brief rules the second out.

`grep -qx "$item" <<< "$enf"$'\n'"$host"` searches the same text as `printf '%s\n%s\n' "$enf" "$host"`, since a here-string adds the last newline. Patterns and options are unchanged. One comment in `setup()` says why, once for the file.

## Gotchas

- Failure-pattern grep: FP-009, FP-129, FP-175, FP-182 (see Prior failures section)
- Failure-pattern skip: FP-175 already records this mechanism, cause and fix; these are more places with it.
- The first version of the reproduction failed for its own reason: `yes | head` in a test of this file ends in 141 too.

## Prior failures

- FP-175 (`echo | grep -q` under `pipefail` reads a match as a failure): this bug.
- FP-009 (status 141 from `jq | sort | head`): the same broken pipe, there with lost output.
- FP-129 and FP-182 (another non-zero status under `pipefail` that changed what the script did next): not this bug. They show why the fix should not hide the pipeline's status, which would also hide a real "no match".

## Plan

One step: change the 12 searches, add the comment, run the padded copies before and after, then the file's suite, the hermeticity lint and the health check. The change is test-only and one `git revert` undoes it.

## Tests

- `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
- `scripts/run-tests.sh test/cc-isolated-functions.bats`: 224 of 224 pass.
- `scripts/hermeticity-lint --root .`: 151 files, no unstubbed network call.

## For the dev cycle

- **No lint or helper looks worth it.** All 12 places were in one file, and only four test files turn `pipefail` on in the test's own shell. A lint would have to follow `source` lines to know where the option is on, or else flag the 45 safe files under `test/skills/`.
- **The launcher has the same fault, with a worse result.** `memory_review` in `devcontainer-config/cc-isolated.sh` shows the change to Claude's saved memory with `mgit … diff … | cat -v | head -c 200000`. When the text is well past 200,000 bytes, `head` stops, the pipe ends in 141, and `set -e` ends the launcher there.
  - Tested: a 40,000-line memory file, answer "keep", the function called from a `bash -c` that sources the script. It printed the cut diff and ended with status 141, before it took the answer.
  - Read from the code: a launch would stop at this point before Claude starts. After a session, the same call comes before `git_exit_scan`, so the check of the checkout for planted git settings would not run. The security review saw that order with the scan stubbed; no full launch was tried.
  - This file is outside the brief's scope. It needs its own fix, and as an enforcement file a `Live-verified:` trailer.
- The other early-stopping readers found in `devcontainer-config/` look safe: they read a line or a few, or their status is not used. In `scripts/` and `hooks/`, `docs/working/research-2026-11-20-pipefail-grep-q.md` judged the `grep -q` and `grep -m` readers and left the `| head` ones for the cycle to weigh. This work judged neither again.
