# Research: the guides' paste check as a committed test

- **Goal**: Commit a bats suite that pastes every fenced shell block of `guides/*.md` into an interactive zsh with every command stubbed, so a later edit cannot put a note back after a command, and fix the guide blocks that fail it.
- **Problem framing**: The check that found 19 broken example blocks is a scratch script printed in a research doc, so nothing runs it and two blocks it still fails were left as they were. Considered and discarded: the fault is in the two blocks only, and fixing them by hand closes the matter (the earlier unit fixed 17 blocks by hand and the same fault was already back in view in two more; without a test the next guide edit reopens it).
- **Project state**: Adds `test/guides-paste-check.bats` and its helper `test/guides-paste-check.py`, fixes three guide blocks and adds one sentence to `guides/README.md` · follows the guides unit merged at 41b33eba, whose research doc printed the scratch check · not blocked (cite: docs/working/briefs/2026-11-25-guides-paste-check-test.md)
- **Task status**: complete (implemented and tested; three review passes, the loop's cap; the fixes of the third pass were tested and drift-checked but not reviewed again, see "Review")

Brief: `docs/working/briefs/2026-11-25-guides-paste-check-test.md` at 8bb91b9a · Branch: `test/guides-paste-check` (dispatched at 7280404f, dispatch 2; dispatch 1 ended with no commit) · Date: 2026-11-25

## What exists

- The scratch check ("the paste oracle") is the appendix of `docs/working/research-2026-11-25-guides-pasted-examples.md`: a python3 script that feeds each shell block to `zsh -f -i` on stdin twice, with `interactive_comments` off and on, with `PATH=/nonexistent` and a `command_not_found_handler` that logs each command's arguments, and passes a block when both runs log the same commands (sorted) and leave files of the same names. [observed: read whole, and run]
- At 7280404f it reports `41 shell blocks, 2 fail`: `guides/bare-host-hook-wiring.md:138` and `guides/claude-config-security-checkup.md:60`. [observed]
- `guides/` holds 29 files and 70 fences at 7280404f: 34 tagged `bash` or `sh`, 13 tagged `markdown`, `yaml`, `json`, `python` or `text`, and 23 with no tag. Of the 23, 7 hold commands (`cross-project-board.md` at lines 21, 60, 82, 111 and `harness-feedback.md` at 24, 83, 120) and 16 hold diagrams, sample output, file excerpts, templates, a prompt and two slash commands. [observed: a scratch script over every fence, each untagged block read]
- What the oracle leaves open, each seen by running it or reading it: [observed]
  - It runs builtins for real. `kill`, `source`, `eval`, `exec` and `command -p` are builtins, and `PATH=/usr/bin:$PATH` in a block would turn every later command real.
  - A block with a line that starts with an absolute path is printed as `SKIP` and counted as nothing (no block trips it today).
  - Only `~/`, `./`, `.venv/` and `scripts/` paths get a stub file. Any other command given by path prints `no such file or directory` in both runs and is not compared.
  - A block zsh refuses in both runs passes with `commands=0`: `cross-project-board.md:60` (`board.sh html [OUT]`: "no matches found: [OUT]") and `doc-freshness.md:49` (`-- <relevant paths>`, a parse error, because the placeholder holds a space).
  - It does not compare zsh's error lines. `guides/skill-trigger-guide.md:177` has the `#` line `# (skills live at skills/<name>/SKILL.md; flat files under skills/ are not loaded as skills)`, which with `interactive_comments` off is a parse error ("parse error near `)'"); the oracle prints PASS for the block.
- What a one-buffer paste (how a terminal delivers one) does with such lines, from a pty probe this unit ran (`zsh -f -i` 5.9 on a pty, three or four lines sent as one bracketed paste, commands logged by `command_not_found_handler`, default options): [observed]

  | Block sent | Commands that ran | zsh said |
  |---|---|---|
  | `alpha one` / `# the old manifest` / `beta two` | `alpha one`, `# the old manifest`, `beta two` | nothing |
  | `alpha one` / `# Guard: this must be denied (no file created):` / `beta two` | `alpha one`, `beta two` | `no matches found: (no file created):` |
  | `alpha one` / `# (skills live at skills/x/SKILL.md; flat files are not loaded)` / `beta two` | none | ``parse error near `)'`` |
  | `alpha one` / `# this repo IS the store's backing, so sweep both:` / `beta two` / `gamma three` | none (zsh waits for the closing quote) | nothing |
  | `alpha one` / `beta two   # a note` / `gamma three` | `alpha one`, `beta two # a note`, `gamma three` | nothing |

  So a `#` line that is a parse error stops the whole pasted buffer, and the skill-trigger block runs nothing when pasted into a default zsh. Comparing zsh's error lines between the two runs catches this from stdin, without a pty.
- zsh facts the committed check rests on, each from a probe (`zsh -f -i` 5.9, script on stdin): [observed]
  - `disable NAME` on a builtin sends later uses of that name to `command_not_found_handler`: `cd`, `exit`, `kill`, `source`, `.`, `eval`, `exec`, `command` (with `-p` too), `builtin`, `setopt`, `zmodload`, `enable`, `hash` and `noglob` were all logged and none ran.
  - A function may be named by an absolute path, and zsh calls it instead of the file: `function /usr/bin/id { … }` logged `/usr/bin/id -u`. An absolute path with no such function runs (`/usr/bin/env true` did).
  - `typeset -r PATH path` makes `PATH=/usr/bin` and `export PATH=…` fail with `read-only variable: PATH`; `export` and `typeset` are reserved words as well as builtins, so `disable` does not reach them (so are `declare`, `readonly`, `integer` and `float`). The helper used this at entry; since design choice 4 the restricted shell protects `PATH` and the helper has no `typeset -r`.
  - With `PS1` to `RPS2` empty and `prompt_sp`/`prompt_cr` unset, stderr holds zsh's error lines and nothing from the prompt; `time cmd` writes its timing there. At entry the helper compared only the lines holding `zsh: `; since review it compares every line of stderr that is not blank.
  - Added in review, the facts design choice 4 rests on. With `setopt restricted` (zsh's restricted shell), a command whose name holds a `/` is refused after expansion, whatever built the name (`zsh: /tmp/…/real.sh: restricted` for a literal path, a quoted one, `$d/real.sh` in a `for` loop, `$(print …)/real.sh`); every redirect of output to a file is refused, `2>/dev/null` and `<>` included (`zsh: writing redirection not allowed in restricted mode`), while `>&2`, `2>&1` and pipes still work; `PATH=`, `path=(…)`, `options[restricted]=off` and `commands[x]=/usr/bin/id` are refused. A function whose name is a path (`function './rel/tool' '/abs/x y/tool' { … }`, names quoted) is still called for that word. A file descriptor opened before the option is set stays writable (`exec 3>>log`, then `print -u3`).
- `scripts/run-tests.sh` runs every `test/**/*.bats` that carries `# @category fast|slow` (a suite without the tag fails the run), and `scripts/health-check.sh` (check 5) runs it twice, `--fast` then `--slow`, so a new suite under `test/` needs no wiring. Check 6 runs `shellcheck -S warning` over every `.bats`. [observed: `scripts/run-tests.sh:215-302`, `scripts/health-check.sh:434-442,506-530`]
- Twelve suites name `guides/` (`rg -l 'guides/' test/`). The ones that read a guide's text: `test/guide-index-sync.bats` (every guide linked from `guides/README.md`), `test/cross-reference-integrity.bats` (markdown links resolve), `test/scripts/harness-feedback.bats:62` (the ```` ```markdown ```` block of `guides/harness-feedback.md`), `test/sandbox-tool-map-drift.bats` (marker lines of `guides/sandbox-tool-map.md`), `test/install-host.bats:1041,1147` (three phrases in `guides/bare-host-hook-wiring.md`: `Q-058`, `cc-isolated container`, `decision 037, "Trust model"`). None reads a block this unit edits. [observed]
- No guide tells authors how to write example blocks: `rg -n -i 'example block|fenced|code block' guides/` finds three lines: `cc-isolated-usage.md:14` (a false hit, "Claude Code blocks AF_UNIX sockets"), `cc-isolated-usage.md:19` (why its command reference is a table) and `sandbox-tool-map.md:49` (its marker block). `cc-isolated-usage.md:44-48` tells readers what to copy. So the sentence of brief criterion 7 goes in `guides/README.md`. [observed]
- zsh is in the sandbox image (`devcontainer-config/Dockerfile:28`) and here (`/usr/bin/zsh`, 5.9). `scripts/confine-tests.sh --probe` exits 3 here. [observed]

## Invariants

- No command in a guide changes (brief criterion 4): only `#` lines and fence lines move. Checked by the diff of each guide.
- `test/guide-index-sync.bats`, `test/cross-reference-integrity.bats` and `test/install-host.bats:1041,1147` keep passing: no guide is added or renamed, new prose uses code spans, and the three phrases `install-host.bats` greps stay in `bare-host-hook-wiring.md`.
- `guides/bare-host-hook-wiring.md` must not hold the joined form of the config-audit payload: the guide splits it "so this guide doesn't flag itself" (`scripts/claude_config_audit.py` sweeps `~/.claude`, where guides are installed).
- The new suite runs under `scripts/run-tests.sh` with no network and no real command from a guide (brief criterion 2, repo H3).
- Every change stays under `guides/` or `test/` (the brief's `Paths:`), plus this doc, this unit's review file and the brief's Status line.

## Prior art

- `test/cc-sni-proxy-unittest.bats`: a thin bats suite that runs a python file under `test/` so the runners gate on it, asserts the exit status, and asserts the run was not empty ("Guard against a vacuous run").
- `test/fixture-hermeticity.bats`: "a zero-file scan is not a pass", an assertion on the count beside the exit status.
- `test/sandbox-tool-map-drift.bats`: a suite that reads marker lines in a guide; its fixture cases "prove each check can go red".
- `test/scripts/build-loop-orchestrator.bats:575`: runs a paste under zsh "where there is one" and under bash and sh otherwise. That test's subject works in three shells; this one's subject is zsh's own behaviour, so there is no other shell to fall back to.
- The oracle itself, and the earlier unit's rule for where a note goes (its "Design choice 1": a `#` line above the command when the note's words use only letters, digits, spaces and `. , : / + -`, otherwise a sentence beside the block).

## Design choice 1: what the committed check runs and compares (divergent design)

Prior pruning grep: no matches found for [paste, zsh, interactive_comments, fence, pty, guide example] (`docs/decisions/*.md` "Pruned candidates" sections). Candidate 0 is the adjacent prior choice, the earlier unit's oracle; its record also pruned "tell readers to `setopt interactive_comments`", carried here as candidate 10.

Candidates:

0. The oracle as the earlier unit ran it: lines on stdin, commands and file names compared.
1. Do nothing: the oracle stays a script in a research doc.
2. Commit the oracle unchanged behind a bats wrapper.
3. A text rule with no zsh: in a shell fence, no `#` after other text on a line, and no `#` line with a character outside letters, digits, spaces and `. , : / + -`.
4. The oracle, widened and contained: also compare file contents, builtin output and zsh's error lines; fail a block the check cannot model (a zsh error with comments on, nothing to compare, a timeout, a redirect to an absolute path); disable builtins, make `PATH` read-only, stub every relative path, shadow literal absolute paths with functions.
5. A one-buffer paste on a pty with bracketed paste, commands stubbed.
6. Candidates 4 and 5 together (ideal if effort were free).
7. `zsh -n` on each block: a syntax check only.
8. Run each block for real in a throwaway container or network namespace.
9. A fixer that rewrites trailing notes on commit instead of a test.
10. Tell readers to `setopt interactive_comments` [carried from the earlier unit's design choice 1, candidate 8: fails that unit's hard constraints and repo S10].
11. Candidate 4 plus a run with `extendedglob`.
12. `shellcheck` on each block.
13. A model reads each guide edit and judges the blocks.

Health check: 0, 2, 4, 5, 6 and 11 cluster on "run the block in zsh"; 3, 7 and 12 are static; 8 is real execution; 9 and 10 move the fix elsewhere; 13 is a judgment; 1 is do-nothing. The dimensions that vary are what is compared, how the block reaches zsh, and what happens to input the check cannot model. No gap added.

Constraints:

- C1 hard (brief criterion 2): every block a reader would paste is pasted into zsh with every command stubbed, and a failure names the guide and the block. success: bats case "a note after a command fails…" finds `FAIL guides/zz-fixture.md:2 (alpha one   # a trailing note)` and the line `only with comments off: CMD alpha [one] [#] [a] [trailing] [note]`.
- C2 hard (brief criterion 2, repo H3): no network and no real command from a guide. success: the bats case on the absolute redirect asserts the target file was not created, `kill`, `source`, `exec` and `command -p` are logged in the probe above, and `scripts/hermeticity-lint --root .` exits 0.
- C3 hard (repo H2, brief criterion 3): a missing tool or input the check cannot model fails and says what went unchecked. success: bats cases for no zsh on `PATH` (exit 2), a directory with no shell block (exit 2), a fence nobody classed, a block zsh refuses with comments on, a block with nothing to compare, and a block that does not finish.
- C4 hard (brief criteria 4 and 5): it fails the two known blocks at 7280404f and a trailing note put back. success: the run on 7280404f's `guides/` names both blocks, and the scratch-copy run under "Tests".
- C5 hard (brief `Paths:`, repo S8): files under `test/` only, python3 stdlib and bash, no new package. success: `git diff --stat main...HEAD` lists no path outside `guides/`, `test/` and this unit's docs; the helper's imports are stdlib.
- C6 hard (brief out of scope): no `extendedglob` case.
- soft a (repo S3): reuse the oracle's design and the wrapper pattern of `test/cc-sni-proxy-unittest.bats`.
- soft b (repo S8, decision log row 62): the unit stays under 400 changed lines outside `docs/`.
- soft c: no flake and a few seconds at most in the health check.
- soft d (repo S6): a benefit with an observable that could come out negative.

| # | Candidate | C1 | C2 | C3 | C4 | C5 | C6 | a | b | c |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | do nothing | ✗ | ✓ | ✗ | ✗ | ✓ | ✓ | ~ | ✓ | ✓ |
| 2 (0) | oracle unchanged | ✓ | ✗ | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 3 | text rule | ✗ | ✓ | ~ | ~ | ✓ | ✓ | ✗ | ✓ | ✓ |
| 4 | oracle, widened and contained | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ |
| 5 | pty paste | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ~ | ~ |
| 6 | 4 and 5 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ~ |
| 7 | `zsh -n` | ✗ | ✓ | ~ | ✗ | ✓ | ✓ | ✗ | ✓ | ✓ |
| 8 | real execution | ✗ | ✗ | ✓ | ✓ | ✗ | ✓ | ✗ | ✗ | ✗ |
| 9 | a fixer | ✗ | ✓ | ✗ | ~ | ✓ | ✓ | ✗ | ~ | ✓ |
| 10 | tell readers | ✗ | ✓ | ✗ | ✗ | ✓ | ✓ | ✗ | ✓ | ✓ |
| 11 | 4 plus `extendedglob` | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | ~ | ✓ |
| 12 | shellcheck | ✗ | ✓ | ~ | ✗ | ✓ | ✓ | ✗ | ✓ | ✓ |
| 13 | a model judges | ✗ | ✓ | ✗ | ~ | ✗ | ✓ | ✗ | ✓ | ✗ |

Survivors: 4, 5, 6.

| Approach | Effort | Risk | Hard constraints met | Key downside |
|---|---|---|---|---|
| 4 widened and contained | about 3 hours, a helper of about 230 lines | low to medium: stricter comparisons can fail blocks the oracle passed (one does: `skill-trigger-guide.md:177`) | 6/6 | lines on stdin are not a terminal's one-buffer paste |
| 5 pty paste | about 5 hours, about 300 lines | medium: the check waits on a terminal's timing, so a loaded machine can time it out | 6/6 | slower and timing-dependent in a suite the health check gates on |
| 6 both | about 7 hours, about 450 lines | medium | 6/6 | over the 400-line cap for one unit |

Hypotheses:

- 4: if chosen, the suite passes on main's guides in every health check for 30 days and fails on any guide edit that adds a note after a command; counter-evidence: one failure of this suite on a guides tree that did not change (a flake), or a block reported broken in zsh that the suite passed.
- 5: if chosen, the same, with the block reaching zsh as a terminal sends it; counter-evidence: one timeout of the suite under `--jobs` in 30 days.
- 6: if chosen, the same and no class of one-buffer fault left to the error comparison; counter-evidence: the pty half failing where the stdin half passes without a real fault behind it.

Stress tests:

- Boring alternative (on 4): is candidate 2 enough? No: it fails C2 and C3 (a real `kill`, a `SKIP` that counts as nothing, a PASS with nothing compared). Is the text rule (3) enough? It never pastes anything (C1), and it encodes one author's list of unsafe characters where the oracle found what the list missed.
- Invert the thesis (for 5 against 4): only a pty shows what a terminal paste does. What survives: the faults that differ in a buffer are a parse error (the whole buffer is dropped) and an unclosed quote (zsh waits), and both show on stdin as a zsh error line that the comments-on run does not have. So 4 gets the error comparison, and the pty probe's table above is the evidence that it covers them.
- Push to extreme (on 4): a block that never ends (`while true`) is killed at the timeout and fails. A block whose arguments differ between two runs (`$$`, `$RANDOM`) fails with both argument lists printed; none exists today. A block that sets `PATH` at top level is refused by zsh and fails as not modelled; inside a function zsh prints the error under the function's name, which the check did not count at entry and has counted since review (every stderr line with comments on fails the block as not modelled), and `PATH` stays `/nonexistent` either way.
- Failure-driven (on 4): new failure categories it brings. (a) A false failure blocks a guide edit whose brief has `Paths: guides/` only: the message says how to pass without touching `test/` (tag the fence, or reword). (b) A command escapes the stubs: an absolute path built from a variable would run. The guides are this repo's reviewed files and the health check runs in the sandbox, so this is an honest-slip guard, not a sandbox (repo S1); the helper's header names the gap. (Review showed this category was wider than one form and ordinary enough to matter: see design choice 4, which closes it.)

```
┌─ DECISION: what the committed paste check runs and compares ───────────────┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes           │
└────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                    effort      risk     coverage     key downside
  ───  ──────────────────────────  ──────────  ───────  ───────────  ──────────────────────────────
   4 ★ oracle, widened, contained  ◐ ~3 h      ● low    ● 6/6 hard   ◐ stdin, not one buffer (mitig.)
   5    pty paste                   ○ ~5 h      ◐ med    ● 6/6 hard   ○ timing-dependent in a gate
   6    both                        ○ ~7 h      ◐ med    ● 6/6 hard   ○ over the 400-line cap

╭─ [4] oracle, widened and contained   ★ recommended ───────────────────────╮
│ effort    ~3 h (a helper of about 230 lines)       risk   low            │
│ coverage  6/6 hard · 3/4 soft (b partial)                                 │
│ hypothesis  If chosen, the suite passes on main's guides in every health  │
│             check for 30 days and fails on any guide edit that adds a     │
│             note after a command; counter-evidence = one failure on an    │
│             unchanged guides tree, or a broken block the suite passed.    │
│ stress-tests applied                                                      │
│   · Boring alternative → candidates 2 and 3 stay pruned                   │
│   · Invert the thesis → zsh's error lines are compared                    │
│   · Push to extreme → timeout, PATH and unstable arguments fail loudly    │
│   · Failure-driven → the failure message names the fix inside guides/     │
│ key downside  lines on stdin are not a one-buffer paste; the error-line   │
│               comparison covers the two faults that differ (mitigated)    │
╰───────────────────────────────────────────────────────────────────────────╯
  expand another card by naming its #

▶ recommend [4] oracle, widened and contained · confidence 85%
```

Decision (Path A, one option dominates): candidate 4. It is the only survivor inside the size cap that needs no terminal timing, and the pty probe shows its error comparison sees the one-buffer faults. See alternatives considered → next paragraph.

Pruned candidates and why. Each entry is `[candidate]: one-line reason`; a later decision on guide checks can grep this. [1]: fails C1, C3, C4. [2], [0]: runs builtins for real and passes blocks it compared nothing for (C2, C3). [3]: pastes nothing (C1) and trusts a character list. [7]: sees syntax only, not a note that becomes arguments (C4). [8]: needs a container or namespace this sandbox does not have (C5, H3) and runs the guide's commands (C2). [9]: a rewrite is not a check, and a `#` line it writes can itself be unsafe. [10]: [carried from the earlier unit's design choice 1: fails its C1 and C3, and repo S10]. [11]: the brief puts `extendedglob` out of scope (C6). [12]: shellcheck reads bash, where a `#` is always a comment. [13]: a judgment cannot gate (repo H4). [5], [6]: survive; 5 loses on timing in a gate, 6 on size.

Stress-test mitigations. How to read: *Invert the thesis* mitigation: the argument for a pty paste added the comparison of zsh's error lines to candidate 4, which is what catches a parse error or an open quote in a `#` line. How to read: *Failure-driven* mitigation: the "not classed" and "cannot model" messages say what to change in the guide, so a guides-only brief can pass without editing `test/`.

Revisit triggers. Each entry is a condition that should reopen this choice: if the suite fails once on an unchanged guides tree; if a reader reports a block that fails in zsh and the suite passes it; if a unit takes up the `extendedglob` case (then candidate 11, or a pty paste, since "bad pattern: #" stops a buffer only when pasted whole); if a guide needs a block the check cannot model more than twice (then the model, not the left-out list, should grow).

Amended in review. Candidate 4 stands for what is pasted and compared, with one change: file contents are no longer compared, because a block can no longer write a file. How the check keeps a block's commands from running was re-decided as design choice 4, after two review passes ran real files through the stand-ins this section describes. Where this section says "stub", "shadow" or "refuse a redirect to an absolute path", read design choice 4.

## Design choice 2: how a fence is classed as pasted or left out (divergent design)

Prior pruning grep: no matches found for [fence, untagged, language tag, classify, paste-able].

Candidates:

0. The oracle's rule: shell tags, plus a list of first-line prefixes for untagged command blocks; every other fence ignored.
1. Tags only: `bash` and `sh` fences are pasted, untagged ones never.
2. A full census in the test: every fence listed by guide and first line with its class.
3. Tags decide; the 23 untagged fences that exist are classed by two lists in the test (pasted, not pasted), by guide and by how the first line starts; a fence with no class or an unknown tag fails; a list entry no guide matches fails.
4. Tag every fence in the guides (`sh` or `text` on the 23 untagged ones) and fail any untagged fence; no list for untagged fences.
5. A marker comment in the guide above a fence that is to be left out.
6. A heuristic: an untagged block whose first word looks like a command is pasted.
7. Paste every fence, whatever its tag.
8. Lists keyed by the fence's line number.
9. A manifest file under `guides/` listing each fence's class.
10. Tag the 7 untagged command blocks `sh` and ignore other untagged fences.
11. A model classes each fence.

Health check: 0, 1, 6, 10 leave some fences unclassed; 2, 3, 4 class every fence; 5 and 9 keep the class in `guides/`; 7 is the naive end; 11 is a judgment. The dimension that varies is where a fence's class is recorded (its tag, the test, the guide) and what an unclassed fence does. No gap added.

Constraints:

- K1 hard (brief criterion 2: "keep that list in the test, not in prose a later edit can drift from"): the left-out list is in the test. success: `NOT_PASTED` and `UNTAGGED_PASTED` are constants of `test/guides-paste-check.py`, and `rg -n 'paste-check' guides/` prints only the README sentence.
- K2 hard (repo H2): a fence nobody classed fails and is named. success: the bats case "a fence the lists do not class fails…" (no tag, an unknown tag, never closed, a stale entry).
- K3 hard (brief criterion 4): no command changes. success: the guide diffs touch no command line.
- soft K4 (repo S1, "no restriction may stop all self-merges"): a brief with `Paths: guides/` can add a fence without editing `test/`.
- soft K5 (repo S8): smallest diff; no edit to a guide the unit has no other reason to touch.
- soft K6: an entry survives lines moving in its guide.
- soft K7 (repo S3): one place states the rule.

| # | Candidate | K1 | K2 | K3 | K4 | K5 | K6 | K7 |
|---|---|---|---|---|---|---|---|---|
| 0 | oracle's rule | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 1 | tags only | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 2 | full census | ✓ | ✓ | ✓ | ✗ | ~ | ~ | ✓ |
| 3 | tags, lists for the untagged, fail the unclassed | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 4 | tag every fence | ~ | ✓ | ✓ | ✓ | ✗ | ✓ | ✓ |
| 5 | marker comments | ✗ | ~ | ✓ | ✓ | ~ | ✓ | ~ |
| 6 | heuristic | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ | ✗ |
| 7 | paste everything | ✓ | ⚠ | ✓ | ✗ | ✓ | ✓ | ✓ |
| 8 | line numbers | ✓ | ✓ | ✓ | ✗ | ✓ | ✗ | ✓ |
| 9 | manifest in `guides/` | ✗ | ✓ | ✓ | ✓ | ~ | ~ | ✗ |
| 10 | tag the 7, ignore the rest | ✓ | ✗ | ✓ | ✓ | ~ | ✓ | ✓ |
| 11 | a model | ✗ | ✗ | ✓ | ✓ | ✓ | ✓ | ✗ |

Survivors: 3, 4, 2.

| Approach | Effort | Risk | Hard constraints met | Key downside |
|---|---|---|---|---|
| 3 tags, lists, fail the unclassed | 22 list entries in the helper | low | 3/3 | an entry goes stale when its fence's first line changes |
| 4 tag every fence | 23 fence lines in 12 guides | low to medium: twelve guides touched for a change no reader sees | 3/3 (K1 partial: the class of an untagged fence moves into the guide) | a wide diff, and it uses 23 of the cap's 400 lines |
| 2 full census | 74 entries | medium: every new fence needs a test edit | 3/3 | a guides-only brief cannot add a fence |

Hypotheses:

- 3: if chosen, by 2026-12-31 no guide edit is blocked for longer than one fence tag, and the lists shrink or hold at 22 entries; counter-evidence: the lists growing past 30 entries, or two failures in a month that are stale entries only.
- 4: if chosen, the same with no list to go stale; counter-evidence: a command block tagged `text` that the suite therefore never pastes.
- 2: if chosen, every fence is classed by hand; counter-evidence: a build loop stopping because its `Paths:` has no `test/`.

Stress tests:

- Boring alternative (on 3): is candidate 1 enough? No: the 7 untagged command blocks (two guides the owner pastes from on the host) would go unchecked, and a new untagged one silently too.
- Invert the thesis (for 4 against 3): one rule, no lists. What survives: for a new fence, a tag is the better record, and 3 already says so in its failure message and in the README sentence; the lists only cover fences that exist. They converge: whenever an entry goes stale, the fence can take a tag instead of a new entry.
- Revealed preferences: the brief asks for "that list in the test"; the earlier unit left the 7 command blocks untagged and listed them in its script.
- Push to extreme (on 3): a guide is renamed or deleted: its entries match no fence and the run fails naming each (bats case). Two fences in one guide start alike: both take the entry's class (`== /home/me/code/other-project` twice in `cross-project-board.md`, both sample output).

```
┌─ DECISION: how a fence in guides/ is classed as pasted or left out ────────┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes           │
└────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                    effort            risk     coverage     key downside
  ───  ──────────────────────────  ────────────────  ───────  ───────────  ─────────────────────────────
   3 ★ tags, lists, fail unclassed ● 22 entries      ● low    ● 3/3 hard   ◐ entries go stale (mitig.)
   4    tag every fence             ◐ 23 guide lines  ◐ med    ◐ 3/3 hard   ○ 12 guides touched
   2    full census                 ○ 74 entries      ◐ med    ● 3/3 hard   ○ every fence needs test/

╭─ [3] tags, lists for the untagged, fail the unclassed   ★ recommended ────╮
│ effort    22 list entries in the helper            risk   low            │
│ coverage  3/3 hard · 4/4 soft                                             │
│ hypothesis  If chosen, by 2026-12-31 no guide edit is blocked for longer  │
│             than one fence tag and the lists hold at 22 entries or fewer; │
│             counter-evidence = lists past 30 entries, or two stale-entry  │
│             failures in a month.                                          │
│ stress-tests applied                                                      │
│   · Boring alternative → tags only stays pruned (7 blocks unchecked)      │
│   · Invert the thesis → a new fence is told to take a tag, not an entry   │
│   · Push to extreme → a renamed guide fails by name, not silently         │
│ key downside  an entry goes stale when a first line changes; the run      │
│               fails naming it, and entries match a prefix (mitigated)     │
╰───────────────────────────────────────────────────────────────────────────╯
  expand another card by naming its #

▶ recommend [3] tags, lists, fail the unclassed · confidence 85% · runner-up [4], axis = where an untagged fence's class is recorded
```

Decision (Path A): candidate 3. The project states a preference on the axis that separates it from candidate 4: the brief's criterion 2 asks for the list "in the test", and candidate 3 changes no guide for it. See alternatives considered → next paragraph.

Pruned candidates and why. Each entry is `[candidate]: one-line reason`. [0], [1], [10]: a new untagged command block is never pasted and nothing says so (K2). [5], [9]: the list would live in `guides/` (K1). [6]: a guess where K2 wants a refusal. [7]: every diagram and sample fails as "cannot model", so every guide edit needs the left-out list. [8]: an entry breaks whenever a line is added above it. [11]: a judgment cannot gate (repo H4). [2]: survives the hard constraints and stops guides-only briefs (K4). [4]: survives; loses on K1 and K5.

Stress-test mitigations. How to read: *Invert the thesis* mitigation: the "not classed" message and the README sentence tell an author to tag a new fence, so the lists cover only fences that exist today. How to read: *Push to extreme* mitigation: a list entry no guide matches is a failure, so the lists cannot keep dead entries.

Revisit triggers. Each entry is a condition that should reopen this choice: if the two lists pass 30 entries; if stale entries fail the suite twice in one month (then candidate 4: tag the remaining untagged fences and delete the lists); if a guide gains a third kind of fence that is neither pasted nor inert (a transcript with prompts, say).

How a fence is classed, as built (the lists are in `test/guides-paste-check.py`; this is a description, not a second copy):

1. A fence whose guide and first line match an entry of `NOT_PASTED` is left out, and the run prints `LEFT OUT` with the entry's reason. 16 entries, 18 fences: 14 entries for the 16 untagged fences that hold no commands (diagrams, sample output, file excerpts, a line format, a template, a prompt, two slash commands), plus two blocks that hold shell text and are not pasted: `test-hermeticity.md` `setup() {` (a bats file excerpt: it defines a function and runs nothing) and `cross-project-board.md` `board.sh html [OUT]` (a synopsis: zsh reads the optional `[OUT]` as a pattern and refuses the line in both runs).
2. Otherwise a fence tagged `bash`, `sh`, `zsh` or `shell`, or an untagged one matching `UNTAGGED_PASTED` (6 entries: the command blocks of `cross-project-board.md` and `harness-feedback.md`), is pasted.
3. Otherwise a fence tagged `json`, `markdown`, `python`, `text` or `yaml` is not shell and is counted.
4. Anything else (no tag and no entry, or another tag) fails as "not classed".

## Design choice 3: where the check's code lives (divergent design)

Prior pruning grep: no matches found for [helper, bats wrapper, unittest, test helper].

Candidates: 1. a python helper `test/guides-paste-check.py` and a bats suite that runs it. 2. All bash inside the `.bats` file. 3. A zsh script and a bats suite. 4. Python in a heredoc inside the `.bats` file. 5. A python `unittest` file with a bats wrapper that asserts "OK", as `test/test_cc_sni_proxy.py` has. 6. A script under `scripts/` with its suite under `test/`. 7. A new check inside `scripts/health-check.sh`. 8. Do nothing (the appendix). 9. A git pre-commit hook. 10. A bats file that generates one test per block. 11. An awk and zsh pipeline in the `.bats` file. Health check: 1, 3, 5 put the logic in a helper file; 2, 4, 10, 11 put it in the suite; 6, 7, 9 put it outside `test/`; 8 is do-nothing. No gap added.

Constraints: P1 hard (brief `Paths:`): every file is under `test/`. success: `git diff --stat` shows `test/guides-paste-check.bats` and `test/guides-paste-check.py` and nothing under `scripts/` or `hooks/`. P2 hard (brief criterion 6): `scripts/run-tests.sh` runs it. success: a `.bats` file with `# @category slow`, run by name through the runner. P3 hard (repo S8): python3 stdlib and bash. success: every import of the helper is from the standard library (`argparse, collections, os, re, shutil, subprocess, sys, tempfile` at entry; `resource`, `shlex`, `signal` and `time` came in review). P4 hard (repo H2's success line): each failure path has a bats case. success: thirteen `@test` cases, ten of which assert a failure, an exit 2 or that nothing is left running (seven cases, five of them on failure paths, when the unit entered review). Soft: P5 (repo S3) follow an existing pattern; P6 a reviewer can read it (shellcheck covers `.bats`); P7 size.

| # | Candidate | P1 | P2 | P3 | P4 | P5 | P6 | P7 |
|---|---|---|---|---|---|---|---|---|
| 1 | python helper + bats suite | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 2 | all bash in the suite | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ✗ |
| 3 | zsh script + suite | ✓ | ✓ | ~ | ✓ | ✗ | ✗ | ~ |
| 4 | python heredoc in the suite | ✓ | ✓ | ✓ | ✓ | ✗ | ✗ | ✓ |
| 5 | unittest file + wrapper | ✓ | ✓ | ✓ | ~ | ✓ | ✓ | ~ |
| 6 | script under `scripts/` | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 7 | inside the health check | ✗ | ✗ | ✓ | ✗ | ✗ | ~ | ✗ |
| 8 | do nothing | ✓ | ✗ | ✓ | ✗ | ~ | ✓ | ✓ |
| 9 | pre-commit hook | ✗ | ✗ | ✓ | ✗ | ✗ | ~ | ✓ |
| 10 | one generated test per block | ✓ | ✓ | ✓ | ✓ | ✗ | ~ | ~ |
| 11 | awk and zsh pipeline | ✓ | ✓ | ✓ | ✓ | ✗ | ✗ | ~ |

Survivors: 1, 5, 2.

| Approach | Effort | Risk | Hard constraints met | Key downside |
|---|---|---|---|---|
| 1 python helper + bats suite | 227 + 127 lines | low | 4/4 | two files |
| 5 unittest file + wrapper | about 300 + 20 lines | low | 4/4 (P4 partial: the failure cases are unittest cases behind one bats case) | two test frameworks for one check |
| 2 all bash in the suite | about 350 lines of bash | medium: fence parsing and a counted comparison of two logs in bash | 4/4 | hard to read and to review |

Hypotheses: 1: if chosen, a later change to the check (a new tag, a new list entry) is a one-line edit to the helper that the bats cases cover; counter-evidence: an edit that needs both files changed in step more than once by 2026-12-31. 5: the same; counter-evidence: a failure whose bats output does not show which unittest case failed. 2: the same; counter-evidence: a review finding on the bash parsing itself.

Stress tests: Revealed preferences: the repo wraps a python file under `test/` in a thin bats suite once already (`test/cc-sni-proxy-unittest.bats`), and keeps probes' logic in python where it parses text (`scripts/hermeticity-lint`). Boring alternative: is one file enough (candidate 4)? The heredoc hides the python from any reader's editor and from an import in a probe; nothing is saved but a file. Invert the thesis (for 5): a unittest file gives one named case per failure path; so do seven bats cases, which is what H2's success line names.

```
┌─ DECISION: where the paste check's code lives ─────────────────────────────┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes           │
└────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                    effort          risk     coverage     key downside
  ───  ──────────────────────────  ──────────────  ───────  ───────────  ───────────────────────────
   1 ★ python helper + bats suite  ● 354 lines     ● low    ● 4/4 hard   ● two files
   5    unittest file + wrapper     ● ~320 lines    ● low    ◐ 4/4 hard   ◐ two test frameworks
   2    all bash in the suite       ◐ ~350 lines    ◐ med    ● 4/4 hard   ○ hard to read

╭─ [1] python helper + bats suite   ★ recommended ──────────────────────────╮
│ effort    354 lines (helper 227, suite 127)        risk   low            │
│ coverage  4/4 hard · 3/3 soft                                             │
│ hypothesis  If chosen, a later change to the check is a one-line edit to  │
│             the helper that the bats cases cover; counter-evidence = an   │
│             edit needing both files changed in step more than once by     │
│             2026-12-31.                                                   │
│ stress-tests applied                                                      │
│   · Revealed preferences → the repo already wraps a python test file      │
│   · Boring alternative → a heredoc saves a file and hides the code        │
│ key downside  two files where the oracle was one                          │
╰───────────────────────────────────────────────────────────────────────────╯
  expand another card by naming its #

▶ recommend [1] python helper + bats suite · confidence 90%
```

The line counts in this section and in the plan are the unit's when it entered review (helper 227, suite 127); the review's changes took them to about 310 and 290 (the exact counts are in "Review").

Decision (Path A): candidate 1. Pruned: [6], [7], [9] are outside `Paths:` (P1), and 9 would put a check in a hook a session can edit (repo H1); [8] is the status quo the brief exists to end; [3] adds a second scripting language nobody lints; [4], [11] hide the logic in a heredoc or a pipeline; [10] needs bats' dynamic test registration, which no suite here uses; [5] and [2] survive and lose on P4/P5 and on P6. Revisit triggers: if a second suite needs the fence parser (then it moves to `test/lib/`); if the helper passes 300 lines.

## Design choice 4: how the check keeps a block from running a program or writing a file (divergent design, in review)

Why it was reopened: design choice 1's candidate 4 kept commands from running with stand-ins found by two regexes. Review pass 1 ran real files through it in blocks that passed (a `..` path, an absolute path after `{` or a backtick, `//`); the fix added three refusal regexes, `nounset` and a `..` rule; review pass 2 then found sixteen more forms that ran a marker script or wrote a file, three of them ordinary shell (a quoted path with a blank, `for d in /abs; do "$d/x"; done`, `>../x` with no blank). A hard constraint the first decision assumed met (C2) was not, twice.

Prior pruning grep: no matches found for [restricted shell, containment, stand-in, stub] (`docs/decisions/*.md` "Pruned candidates" sections). Candidate 0 is this unit's own prior choice.

Candidates:

0. As built at entry: stand-ins found by two regexes (a stub file for a relative path, a function for an absolute one), `PATH=/nonexistent`, builtins disabled.
1. Keep 0 and say in the header that it is best effort.
2. Keep 0 and add a refusal rule for each form found to escape (the state after review pass 1).
3. zsh's restricted shell: zsh itself refuses any command name that holds a `/` and any redirect of output to a file, after expansion; the path words the two regexes see become functions that log; the log goes through a descriptor opened beforehand.
4. Split each block with zsh's own lexer (`${(z)…}`) and refuse every word that holds a `/` and is not a plain path.
5. Leave path commands out of the model: refuse any block that uses a `/` in a command name.
6. A kernel boundary: run zsh in a mount and network namespace (bwrap, unshare).
7. An `LD_PRELOAD` or seccomp shim that fails `execve` outside the temp dir.
8. Do not execute at all: a `DEBUG` trap that logs `$ZSH_DEBUG_CMD` and skips every command.
9. Lower `RLIMIT_NPROC` so zsh cannot fork.
10. Run the suite only where a confinement primitive exists, and skip elsewhere.
11. Candidate 3, plus a second unrestricted run for the lines that redirect (ideal fidelity if it were safe).

Health check: 0, 1, 2 and 4 are text rules; 3, 8 and 9 use what zsh or the kernel refuses at run time; 6, 7 are boundaries outside zsh; 5 and 10 shrink what is checked; 11 is the ideal. The dimension that varies is who decides that a word is a path about to be run or written: a regex over the text, zsh after expansion, or the kernel. No gap added.

Constraints:

- Q1 hard (brief criterion 2): no real command from a guide runs and no file outside the temp dirs is written, whatever form the block writes it in. success: the bats case "a path the helper's rules do not see is refused by zsh, and nothing runs or is written" (seven command forms and four redirects, twelve marker scripts across it and the case before it, none run), and that case failing when `setopt restricted` is removed from the helper.
- Q2 hard (repo H3): it runs in the sandbox with no container, namespace or compiled code. success: the suite passes under `scripts/run-tests.sh` here, where `scripts/confine-tests.sh --probe` exits 3.
- Q3 hard (repo H2): what the mechanism cannot check is refused or counted in the output. success: the "cannot model the block … restricted" failure and the `[N redirect(s) refused]` note, each asserted by a bats case ("a block the check cannot model fails…", "a command that redirects to a file is not run and is counted…").
- Q4 hard (brief criteria 4 and 5): it still fails the three blocks at 7280404f and a trailing note put back. success: the runs under "Tests".
- soft Q5 (repo S8): no list of patterns that grows with each review.
- soft Q6: every line of a block is compared.
- soft Q7 (repo S11): a text mechanism over a kernel or platform primitive.

| # | Candidate | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 | Q7 |
|---|---|---|---|---|---|---|---|---|
| 0 | stand-ins by regex | ✗ | ✓ | ~ | ✓ | ✓ | ✓ | ✓ |
| 1 | 0, called best effort | ✗ | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ |
| 2 | 0 plus refusal rules | ✗ | ✓ | ~ | ✓ | ✗ | ✓ | ✓ |
| 3 | restricted shell | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ |
| 4 | lex and refuse | ~ | ✓ | ✓ | ✓ | ~ | ~ | ✓ |
| 5 | no path commands | ~ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ |
| 6 | namespace | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ | ✗ |
| 7 | preload or seccomp shim | ✓ | ✗ | ~ | ✓ | ✓ | ✓ | ✗ |
| 8 | `DEBUG` trap, no execution | ✓ | ✓ | ~ | ~ | ✓ | ✗ | ✓ |
| 9 | no fork | ✓ | ✓ | ✗ | ✗ | ✓ | ✗ | ~ |
| 10 | skip without a primitive | ✓ | ✗ | ✗ | ✓ | ✓ | ✓ | ✗ |
| 11 | 3 plus an unrestricted run | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |

Survivors: 3, 4, 5.

| Approach | Effort | Risk | Hard constraints met | Key downside |
|---|---|---|---|---|
| 3 restricted shell | done in review; no pattern list to keep (candidate 2's refusal regexes, `nounset`, `..` rule and stub files all went) | low | 4/4 | a line that redirects to a file is refused in both runs, so its arguments are not compared (2 lines in today's guides) |
| 4 lex and refuse | about 4 hours, about 60 more lines | medium: it must refuse every `$var/…` word (failing today's `"$T/settings.json"`) or keep a list of trusted variables | 3/4 (Q1 partial) | another list to keep |
| 5 no path commands | about 1 hour | low | 3/4 (Q1 partial: command position is itself a text guess) | most blocks call a script by path and would be left out |

Hypotheses:

- 3: if chosen, the final review pass and 30 days of health checks find no form of command or redirect in a fenced block that runs a program or writes a file; counter-evidence: one such form, shown by a marker file.
- 4: if chosen, the same; counter-evidence: a harmless block refused more than twice, or a real run through a trusted variable.
- 5: if chosen, the same; counter-evidence: pasted blocks falling under half of today's 43.

Stress tests:

- Boring alternative (on 3): is candidate 1 enough, an honest "best effort" in the header? The brief's criterion 2 says the test "runs no real command from a guide", and pass 2's forms are ones a guide could hold by an honest slip.
- Invert the thesis (for 2 against 3): text rules keep redirect lines compared. What survives: the fault the check exists for can still reach such a line, so candidate 3 gets a text rule for a `#` after a redirect on one line, and a `#` line whose words redirect still shows, as a refusal zsh prints with comments off only.
- Failure-driven (on 3): new failure categories. (a) The log is file descriptor 3, so a block that writes to descriptor 3 writes into the log, in both runs alike; nothing leaves the temp dir. (b) The helper matches zsh's redirect refusal by its whole message; a zsh that rewords it makes every redirect line "cannot model", loudly. (c) A reader's shell is not restricted, so the model departs from a real paste exactly where zsh refuses, and each departure is a failure or a counted line, not a silent pass.
- Push to extreme (on 3): what can a builtin left enabled do? `echo`, `printf` and `print` write to descriptors only; `read` reads; the rest (`typeset`, `export`, `local`, `unset`, `let`, `test`, `[`, `:`, `true`, `false`, `pwd`, `wait`, `break`, `continue`, `return`, `shift`) take no file or program. With redirects refused, none can create a file. Four more run although they are outside the helper's `KEEP` list, because zsh reads them as reserved words that `disable` does not reach (`declare`, `readonly`, `integer`, `float`); they are forms of `typeset` and cannot run a program or write a file either.

```
┌─ DECISION: how the check keeps a block from running or writing ────────────┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes           │
└────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                effort            risk     coverage     key downside
  ───  ──────────────────────  ────────────────  ───────  ───────────  ──────────────────────────────
   3 ★ restricted shell        ● done            ● low    ● 4/4 hard   ◐ redirect lines not compared (mitig.)
   4    lex and refuse          ○ ~4 h, +60 lines ◐ med    ◐ 3/4 hard   ○ a list of trusted variables
   5    no path commands        ● ~1 h            ● low    ◐ 3/4 hard   ○ most blocks left out

╭─ [3] restricted shell   ★ recommended ────────────────────────────────────╮
│ effort    done in review (no pattern list to keep)   risk   low           │
│ coverage  4/4 hard · 2/3 soft (Q6 partial)                                │
│ hypothesis  If chosen, the final review pass and 30 days of health checks │
│             find no form of command or redirect in a fenced block that    │
│             runs a program or writes a file; counter-evidence = one such  │
│             form, shown by a marker file.                                 │
│ stress-tests applied                                                      │
│   · Boring alternative → "best effort" does not meet the brief            │
│   · Invert the thesis → a text rule for a # after a redirect              │
│   · Failure-driven → refusals are failures or counted lines, never silent │
│   · Push to extreme → no enabled builtin can run a program or write       │
│ key downside  a line that redirects to a file is not compared; a text     │
│               rule covers the note-after-redirect fault (mitigated)       │
╰───────────────────────────────────────────────────────────────────────────╯
  expand another card by naming its #

▶ recommend [3] restricted shell · confidence 85%
```

Decision (Path A): candidate 3. It is the only candidate where the decision that a word is a path about to be run or written is made by zsh after expansion, which is the one place every form arrives. See alternatives considered → next paragraph.

Pruned candidates and why. Each entry is `[candidate]: one-line reason`. [0], [1], [2]: real files ran in passing blocks in two review passes (Q1); 2 also grows a pattern list each pass (Q5). [6], [10]: this sandbox has no confinement primitive (Q2), and a skip is a silent pass. [7]: compiled code, or a syscall filter the sandbox may already hold (Q2). [8]: not probed; it never expands a word, so what a note does to a command's arguments is not seen (Q4, Q6). [9]: pipelines and `$( )` need a fork, so most blocks would be unmodelled (Q3, Q4). [11]: its second run is candidate 0 for the lines that matter (Q1). [4], [5]: survive; 4 needs a list of trusted variables, 5 leaves most blocks out.

Stress-test mitigations. How to read: *Invert the thesis* mitigation: the case for text rules produced `NOTE_AFTER_REDIRECT`, the one text rule candidate 3 keeps, for the lines zsh will not run.

Revisit triggers. Each entry is a condition that should reopen this choice: if a form is found that runs a program or writes a file under the restricted shell; if a zsh release changes what RESTRICTED refuses or the wording of its two messages (bats cases fail then: the guides run, the `#` line that redirects and the redirect case for a reworded redirect refusal; the not-modelled case and the unseen-paths case for a reworded `restricted`); if the redirects zsh refuses in pasted blocks, the count on the helper's summary line, pass 10 (today 2), since comparing those commands safely is then worth a unit of its own.

## Other choices (fewer than three viable options)

- Where zsh is absent the helper exits 2 ("zsh is not on PATH, so no block was pasted and nothing was checked") and the suite's first case fails on the exit status; it never skips. A skip is a silent pass (brief criterion 3, repo H2), a skip unless an environment variable is set depends on someone remembering it (repo S10), and falling back to a text rule is a degraded check that reports green (H2). That leaves failing. It costs nothing in the health check, which runs in the sandbox image, and the image installs zsh (`devcontainer-config/Dockerfile:28`).
- The sentence for authors goes in `guides/README.md`: the brief's criterion 7 names it for the case that no guide tells authors how to write example blocks, and none does (see "What exists").
- The two blocks the brief names are split into one fence per group of commands, each under its note as a sentence. The earlier unit's rule gives two forms (a `#` line when the words are plain, otherwise a sentence beside the block), and its revisit trigger names this case: a block whose notes all need prose "may read better" as one fence per command. In `bare-host-hook-wiring.md` four of the five notes hold `(`, `>`, `"` or `'`, and the fifth is the first half of a two-sentence note; in `claude-config-security-checkup.md` all three do. One block with a paragraph after it (the earlier unit's usual form) would have to name multi-line `printf` pipelines in prose, and the security-checkup block's three commands are alternatives, not a sequence. The other option, rewording the notes into plain `#` lines, changes their words, which the earlier rule does not allow.
- `skill-trigger-guide.md:177` is fixed too, although the brief names two blocks: the committed check compares zsh's error lines and the oracle did not, and that block's parenthesised `#` line is a parse error that stops a pasted buffer (see the pty table). Its note moves into the sentence above the block, words kept. The other option was to leave the block out of the check, which would leave a block that runs nothing in zsh.
- The suite is `# @category slow`: it starts about 210 zsh processes and one fixture block waits out a 3-second timeout.
- The failure cases share one run of the helper (in `setup_file`) over a copy of the real guides plus fixture guides, instead of a fixture-only directory: the stale-entry rule needs the real guides present, and a flag to switch the rule off for fixtures would be a way to weaken the check.
- Repo H1 (gate code runs from a copy the change cannot edit) does not add a `GATE_CODE` entry here: the suite is a test under `test/`, which the health check runs from the change's own tree under H1's stated interim exception (Q-149 [2], the owner's answer that keeps `scripts/` and `test/` on the change's side).
- No separate plan or checkpoint doc: the plan is the section below, as the earlier guides unit did.

## Plan

Approach: commit the widened oracle as `test/guides-paste-check.py` with a bats suite whose fixture cases prove each failure path, then fix the three blocks it fails, each guide in its own commit, then add the README sentence. The suite is committed before the guide fixes, so at its own commit it fails on the three blocks, which is the test-first order.

Steps:

1. `test/guides-paste-check.py` (227 lines) and `test/guides-paste-check.bats` (127 lines). At this commit the first case fails on three blocks.
2. `guides/bare-host-hook-wiring.md`: "4. Verify" becomes a sentence and three fences. About 22 changed lines.
3. `guides/claude-config-security-checkup.md`: the sweep block becomes three fences, each under its note. About 18 changed lines.
4. `guides/skill-trigger-guide.md`: the parenthesised note moves into the sentence above the block. 3 changed lines.
5. `guides/README.md`: one sentence naming the test.
6. Tests (below); record them here, with the scratch-copy run of brief criterion 5.
7. pr-prep's Step 0 advisory and review-fix loop; then the brief's Status line to done.

Implementation order: `1 → [2, 3, 4] → 5 → 6 → 7`.

Size at entry to review: 399 changed lines outside `docs/` (354 under `test/`, 45 under `guides/`), against the cap of 400. The review's changes took it to about 650 (the exact count is in "Review"), against the loop's limit of 800.

Estimated context cost: Research ~120k, Implementation ~40k, Review ~60k in this session plus the reviewers' own.
Actual context cost (post-implementation): __

Test specification (the `test-strategy` skill was not run: the unit's product is the test, and its cases are the specification; manual specification follows):

| Test case | Expected | Level | On failure shows |
|---|---|---|---|
| every shell block in `guides/` pastes the same | exit 0, at least one block pasted, `0 fail` | behaviour, real zsh | the run's whole output: each failing block with the commands, output or zsh errors that differ |
| a note after a command | exit 1; `FAIL guides/zz-fixture.md:2`, with the extra arguments | fixture | the fixture run's output |
| a `#` line with a quote, a redirect, a pattern | three FAILs: the swallowed command, "unmatched '" and a last line never reached; zsh's refusal of the redirect with comments off; a zsh error | fixture | same |
| a fence with no tag, an unknown tag, never closed; a guide that is not UTF-8; a stale entry | five FAILs naming each | fixture | same |
| stderr with comments on: a zsh error, a command path built from a variable, a line that sets `PATH`; nothing to compare | four FAILs, with `no matches found: [OUT]`, `/bin/tool: restricted`, `export: PATH: restricted` | fixture | same |
| a loop in a pipeline; a loop that prints (added in review) | two FAILs, "did not finish in 3 s" and "bytes or more to its out", and no process is left whose working directory is under the run's temp dir | fixture, `/proc` | same, and the process left running |
| a command that redirects to a file; a `#` after a blank on a line that redirects (with and without a blank after the `#`, on a `\` continuation, after a quoted `#`) or that only assigns; a `#` line that ends in `\` (added in review) | `PASS … [1 redirect(s) refused]`; six FAILs by the two text rules | fixture | same |
| a helper sent SIGTERM while its zsh runs a loop (added in review) | no process is left whose working directory is under the run's temp dir | behaviour, `/proc` | the process left running |
| `cd` and `kill` with a note after them (added in review) | a FAIL whose lines show both logged as commands, so neither ran as a builtin | fixture | same |
| a block with a safe `#` line; one whose `#` line has no blank after the `#`; one whose background job logs 0.4 s late | three `PASS` lines, beside the failing ones | fixture | same |
| a path written out plainly: bare, in backticks, in `$( )`, in braces, with `//` (added in review) | `PASS`, and none of five marker scripts ran | fixture | same |
| eleven forms the helper's path rules do not see: seven command paths, four redirects (added in review) | a FAIL with zsh's `restricted` refusals, and no marker script ran and no file was written | fixture | same |
| no zsh on `PATH`; no shell block; no such directory; bad usage | exit 2 each; the first three say "nothing was checked", bad usage prints argparse's usage line | behaviour | the helper's message |

Failure modes considered:

| Failure mode | Guard |
|---|---|
| The suite passes having pasted nothing (a moved directory, a broken fence parser) | the helper exits 2 when no block was pasted, a directory it cannot read included (since review pass 1; before it, a missing directory was a traceback and exit 1); case 1 asserts `[1-9][0-9]* blocks pass` (FP-024) |
| A fixture case passes because every fixture block fails by construction | the safe-`#`-line case asserts a `PASS` in the same run |
| A guide's command runs for real during the test | zsh's restricted shell (design choice 4): no command name with a `/` runs and no output is redirected to a file, whatever form the block writes them in; `PATH=/nonexistent`; builtins outside the helper's `KEEP` list disabled. Two bats cases run twelve marker scripts' worth of forms and assert none ran and nothing was written; removing `setopt restricted`, or the `disable` line, from the helper fails cases of the suite |
| A new untagged command block is never pasted | "not classed" fails it by name |
| A flake fails the health check | 240 runs in six parallel workers, all exit 0 (see "Tests") |
| A block forks a loop or a job that outlives the test, or prints without end (found in review) | zsh runs in a session of its own that is killed after every run; the run waits for background jobs; `RLIMIT_FSIZE` caps what a run writes at 1 MiB. A bats case scans `/proc` for a process left in the run's temp dir, and fails when `killpg` is replaced by a kill of zsh alone |
| The helper is interrupted or told to stop while a block loops, and its zsh runs on (found in review) | `try/finally` around the wait, and SIGTERM and SIGHUP raise `SystemExit`, so the session is killed on the way out. A bats case sends SIGTERM mid-run and scans `/proc`, and fails without the handler. Not covered: SIGKILL of the helper, which nothing can catch |

`/pre-mortem`: not triggered (no enforcement file: `hooks/live-verify-gate.sh`'s `enforcement` and `host_tools` patterns name `devcontainer-config/` files only; no trust boundary; under 500 lines). `/architecture-review`: not triggered (a test under `test/` and the prose it checks under `guides/`; no module structure, public API or data model changes).

Risks: the check models a paste as lines on stdin (see design choice 1). The containment rests on zsh's restricted shell (design choice 4), which guards against slips in a guide and is not a sandbox for hostile text; a block can still read real files. It costs fidelity in two places: a command that redirects output to a file is not run in either mode, so its arguments are not compared (two such commands in today's guides), and a command path the helper's two path rules do not see fails the block as not modelled instead of being compared. Two text rules stand in where the log shows nothing, for a `#` after a blank on a line that redirects or only assigns and for a `#` line that ends in `\`; they are plain regexes, so they can fail a harmless line (a `#` after a blank inside quotes) and they are the part of the check most likely to have a form nobody has thought of. The lists go stale as guides change, by design loudly. A block whose comments-on run prints anything to stderr fails as not modelled, which covers a builtin's error and a refused `PATH` change and also a harmless `echo … >&2`. The helper depends on zsh's wording of one message (the redirect refusal, matched whole), and the suite's fixture assertions on six more (`no matches found: [OUT]`, `unmatched '`, `/bin/tool: restricted`, `export: PATH: restricted`, `real-12.sh: restricted`, `writing redirection not allowed`); a zsh that rewords them fails those cases, and a reworded redirect refusal also fails the two guide blocks that redirect, as not modelled. Two suite cases read `/proc` and fail where there is none (a macOS host), by design: they would otherwise pass unchecked. The fixes of the last review pass were tested and drift-checked but not reviewed (see "Review").

Rollback: `git revert` of this branch's merge commit on main removes the suite and its helper and restores the three guide blocks and the README. Guides reach other repos through `install.sh` at the next release, so a revert before that release undoes everything and after it the next release carries the revert. Nothing else to undo: no schema, state or installed tool changes, and the test files are not installed anywhere.

## Tests

The helper and the suite changed in review (design choice 4 and the fixes under "Review"), so every run below was repeated on the final code (794258bd, the branch's last change under `test/` or `guides/`), in the worktree on 2026-11-25. The runs at d74be737, before review, gave the same verdicts on the guides (43 pass at the tip, 3 fail at the base) and are in this file's history.

- The helper on the guides, `python3 test/guides-paste-check.py guides`:

  | Tree | Pasted | Pass | Fail | Left out | Not shell | Redirects refused |
  |---|---|---|---|---|---|---|
  | 7280404f (`git archive` into a scratch dir) | 39 | 36 | 3: `bare-host-hook-wiring.md:138`, `claude-config-security-checkup.md:60`, `skill-trigger-guide.md:177` | 18 | 13 | 2 |
  | the branch | 43 | 43 | 0 | 18 | 13 | 2 |

  The two blocks the brief names became three fences each, which is why 39 became 43. The two refused redirects are `printf … > "$T/settings.json"` in `bare-host-hook-wiring.md` and `board.sh > ~/answers.txt` in `cross-project-board.md`. The scratch oracle (the earlier appendix's copy) on the same two trees, run before review: `41 shell blocks, 2 fail` and `45 shell blocks, 0 fail`; it counts the two blocks the helper leaves out.
- What the helper prints for the three failing blocks at 7280404f:

  ```text
  FAIL guides/bare-host-hook-wiring.md:138 (# Guard: inside a session, this must be denied before it run…) [1 redirect(s) refused]
      with comments off its last line is never reached: a `#` line opens a quote that is never closed
      only with comments on:  CMD bash [ROOT/home/.claude/hooks/claude-config-audit.sh]
      only with comments on:  CMD rm [ROOT/tmp/settings.json]
      stderr only with comments off: zsh: no matches found: (no file created):
      stderr only with comments off: zsh: no matches found: (simulated payload, outside a session):
      stderr only with comments off: zsh: unmatched '
      stderr only with comments off: zsh: writing redirection not allowed in restricted mode
      output differs: 'exit=0\n' with comments on, '' off
      to fix: a note belongs on a `#` line of its own above the command, and only if its words are plain; any other note belongs in a sentence beside the block (guides/README.md)
  FAIL guides/claude-config-security-checkup.md:60 (# Default roots: ./.claude, ~/.claude, ./CLAUDE.md, ./global…)
      with comments off its last line is never reached: a `#` line opens a quote that is never closed
      only with comments on:  CMD python3 [ROOT/home/.claude/scripts/claude_config_audit.py] [--summary] [ROOT/home/.claude]
      only with comments on:  CMD python3 [ROOT/home/.claude/scripts/claude_config_audit.py] [ROOT/home/.claude] [ROOT/home/claude-workflows]
      stderr only with comments off: zsh: unknown file attribute: b
      stderr only with comments off: zsh: unmatched '
      to fix: a note belongs on a `#` line of its own above the command, and only if its words are plain; any other note belongs in a sentence beside the block (guides/README.md)
  FAIL guides/skill-trigger-guide.md:177 (# Every skill in skills/ must appear in this guide)
      stderr only with comments off: zsh: parse error near `)'
      to fix: a note belongs on a `#` line of its own above the command, and only if its words are plain; any other note belongs in a sentence beside the block (guides/README.md)
  ```

  The fourth `stderr only with comments off` line of the first block is about redirects. With comments off zsh refuses two there, both in comment lines whose words are live then (the `# echo canary > …` line and the `->` of another), where the first design let them create two files; with comments on it refuses one, the `printf … >` line, which the apostrophe's open quote swallows with comments off. The helper prints the difference in the two counts, one line.
- Brief criterion 5, the test can fail: in a scratch copy of `guides/` (under the session's scratch directory, removed afterwards), the note of `guides/devcontainer-setup.md`'s "who has what" line was put back after its command, as it was before 41b33eba:

  ```text
  $ diff guides/devcontainer-setup.md SCRATCH/guides/devcontainer-setup.md
  85,86c85
  < # who has what
  < cc-isolated --list
  ---
  > cc-isolated --list                                     # who has what
  $ python3 test/guides-paste-check.py SCRATCH/guides     (PASS and LEFT OUT lines omitted)
  FAIL guides/devcontainer-setup.md:80 (# base + PyPI)
      only with comments on:  CMD cc-isolated [--list]
      only with comments off: CMD cc-isolated [--list] [#] [who] [has] [what]
      to fix: a note belongs on a `#` line of its own above the command, and only if its words are plain; any other note belongs in a sentence beside the block (guides/README.md)
  guides-paste-check: 42 blocks pass, 1 fail, 18 left out, 13 not shell; 2 redirect(s) refused
  exit=1
  ```
- `bats test/guides-paste-check.bats`: 13 of 13 ok; three runs took 6.0 s each at a load average of about 2 (the reviewers measured 6.7 to 8.4 s for the twelve cases of pass 3 at a load of 13 to 26). About 3 s is the fixture block that waits out its timeout, and up to half a second the case that waits for a helper's zsh before it sends SIGTERM.
- Mutations of the final helper, each in a scratch copy of `test/` and `guides/`, with the cases of the suite that then fail: without `setopt restricted`, four (the `#` line that redirects, the block the check cannot model, the redirect case, the paths the rules do not see); without the `disable` line, two (the guides run and the builtin case); with `killpg` replaced by a kill of zsh alone, one (the forked loop); without the signal handler, one (the SIGTERM case); without the `wait` after the block, one (the late background job); with only `OSError` caught, three (the guide that is not UTF-8, and the two cases that read the output after the traceback cut it short). A narrower rule for where a path word starts failed the plainly-written-paths case when it was tried, before the last fixes. The processes two of these mutations left behind were stopped by PID.
- Flake check on the final code: 240 runs of the helper on `guides/`, in six parallel workers of 40 on a 16-core machine, 240 exit 0; then the suite six times side by side, six passes.
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the suites ran through `scripts/run-tests.sh`, plus the hermeticity lint (brief criterion 6).
- `scripts/hermeticity-lint --root .`: exit 0, `154 test file(s) checked, no unstubbed network spawns`.
- `scripts/health-check.sh` at 1bf2bf6f (the final code and a docs commit): exit 0, "All checks passed", 2972 `ok`, 0 `not ok`, the two report-dependent suites NOT RUN as on main (`skills/code-review-format.bats`, `skills/draft-review-format.bats`), 458 s in all with the default `--jobs 8` (783 s for the run at d74be737, on a busier machine). It runs every suite through `scripts/run-tests.sh`, the new one and the twelve others that name `guides/` among them; the new suite's share is its 6 s, and `test/guides-paste-check.bats` also passes check 6 (shellcheck).
- `scripts/build-loop.sh --check` from this branch (advisory): the expected refusal for the checkout, the path lines, and `rubric … clean`.

## Review

Rubric: `docs/reviews/code-review-rubric-2026-11-25-guides-paste-check-test.md`. Reviewers return their reports as messages on a build-loop branch (their files would be reviews that are not this unit's own), so the rubric is the record.

- pr-prep step 0: no `fix(...)` commit when the loop started. Step 1a: 399 lines at entry. Step 1c (the fallback pre-mortem trigger): by its literal count the branch is 930 lines, 531 of them this doc, so the trigger's size test fires; no pre-mortem was run, because the code and guides are 399 lines, none on an auth, crypto or migration path, and the plan's failure-mode table covers the same ground.
- Failure-pattern skip: the fix(...) commits of this loop correct code and prose this branch itself adds, which never ran on main; each fault was found by review before merge and none has a root cause outside this unit.
- Pass 1 (loop pass, whole branch at f7e5292e): one fact-check agent, 53 claims: 35 Verified, 9 Mostly accurate, 7 Incorrect, 2 Unverifiable (the 240-run flake check and the two long test runs, taken on record). One Incorrect is behavioural (the helper's exit contract: a missing directory was a traceback and exit 1, not 2), so the pass stopped there under the code-review skill's first-red rule and the critics moved to pass 2. The other six Incorrect verdicts are prose that said more than the code did: "no command from a guide runs" while a `..` path, an absolute path in backticks or braces or with `//`, a pattern or a brace list ran the real file (and the block passed), and the README's "the file's language" while only five tags are known.
- Pass 2, stage 1 (loop pass, whole branch at 28d2c739): one fact-check agent, 66 claims: 41 Verified, 11 Mostly accurate, 2 Stale, 9 Incorrect, 3 Unverifiable. The exit contract held on every input it tried. The containment did not: it found sixteen more forms of command or redirect that ran a marker script or wrote a file outside the temp dirs, several in blocks that passed, three of them ordinary shell. That is the second pass in which a list of text rules lost to a form nobody had listed, so the mechanism was re-decided (design choice 4, the restricted shell) before the critics ran: the refusal regexes, `nounset`, the `..` rule, the stub files and the file comparison all went, and the suite's containment cases now run every form both passes found. The rest of the pass 1 fixes below stand (exit codes, `--timeout`, the labels, the README's tags).
- Pass 2, stage 2 (whole branch at b9ee375f, after the redesign): the security, performance and api-consistency critics, in parallel. Security: the restricted shell held against every form it tried, the sixteen of stage 1 included (nothing ran, nothing was written), and its mutations of the helper failed the suite's containment cases; two Medium findings. Performance: one Medium, one Low. API consistency: four Minor. No red by any critic's own scale; the process-lifetime finding came from two critics with a reproduction each, so it is recorded as red and fixed.
- Fixes after stage 2: zsh runs in a session of its own and the helper kills that session after every run, so a loop a block forks cannot outlive it (before, a polling loop in a pipeline left a busy process behind after the timeout, and a job that closed its pipes left one behind after a PASS); the helper waits for a block's background jobs, and fails a block whose last line is never reached; a run may write at most 1 MiB; every stderr line counts, not only those with `zsh: `, so a refused `export PATH=…` line fails the block as not modelled instead of hiding the rest of its line; a `#` after a redirect is found across `\` continuations; an open fence and an unreadable guide print in the same `FAIL guides/NAME:LINE` shape as a block; the summary line starts `guides-paste-check:` like the exit-2 message; a comparison failure ends with a line saying how to fix the guide; the "not classed" message offers `sh` or `bash` and no longer a list entry. In the suite: twelve cases, with new ones for the forked loop (it scans `/proc`), the printing loop, the `PATH` line, the continued redirect and a background job. Declined, with reasons in the rubric: naming the split-fence form in the README sentence, ending one lead-in with a colon, a shorter fixture timeout, a read-only `TMPPREFIX`.
- Fixes after pass 1 (the containment parts later replaced, as the line above says), in the helper: `nounset`; a wider rule for where a path word starts (after `{`, a backtick or `!` too) and `//` inside an absolute path; a `..` path gets a stub when it stays inside the temp dirs and the block is refused when it leaves; two more refusals (a variable given an absolute path; an absolute path with a pattern, a brace list, a variable or `~user` in it); exit 2 for a directory it cannot read and for `--timeout` below 1; the header rewritten to say what is contained, what is refused and what is neither. In the suite: one marker script per form of absolute command path, so the containment case fails when a form stops being covered (shown by two mutations of the helper: narrowing the rule for where a path word starts, and dropping `//`, each fail that case and no other). In the README: the tags the test knows, the left-out list and the three reasons a block fails.
- Pass 3 (the final pass, whole branch at 4e1f5004): three fact-check replicates on identical briefs (84, 61 and 62 claims), then the three critics. All three replicates and the security critic tried again to break the containment by execution and none found a block that ran a program, wrote outside the run's temp dir or left a process behind after a normal run. The pass was not clean. Two behavioural faults: the text rule for a note on a redirect line missed `#note` (no blank after the `#`), a note after a quoted `#`, and a `#` line continued onto the redirect line (all three replicates and security); and a guide that is not UTF-8 was a traceback (one replicate, and api-consistency). Three Medium findings from security: an interrupted helper left its zsh session running; `VAR=value   # note` passed although the assignment is lost with comments off; the text-rule gap above. One Low from performance (the cap fixture could lose a race with the timeout on a machine oversubscribed four times), six Minor from api-consistency (messages and labels), and prose in this doc, the helper and the rubric that was stale or wrong.
- Fixes after pass 3 (794258bd for the helper and suite, 1bf2bf6f and the commit after it for this doc and the rubric): `try/finally` and a handler for SIGTERM and SIGHUP, so the zsh session dies with the helper; the text rule widened to any `#` after a blank on a line that redirects or that starts with `NAME=`, plus a rule for a `#` line that ends in `\`; a guide that is not UTF-8 is a FAIL line; a `#` line with no blank after the `#` is ignored like any other comment line; the cap is reported before the timeout and the fixture reaches it in about 40 writes; the count is called refused redirects; six messages reworded; the header says what runs unlogged and what each output line looks like. Thirteen suite cases. Declined, with reasons in the rubric: a narrower regex for the text rule (the critic advised no change), dropping `preexec_fn`, and the two out-of-scope items (`TMPPREFIX`, lines forged on descriptor 3).
- Where the loop ends: at its cap of three passes. By the rubric's rows nothing is open (five red rows over the three passes, all fixed; the ambers fixed or, for three commit messages, accepted as uneditable). But pass 3 was meant to confirm a clean branch and did not, and its fixes include new behaviour (the signal handling, the widened text rules) that no reviewer has read: they were tested (the suite, six mutations, 240 helper runs, the health check) and drift-checked, no more. Passes 1 and 2 each found faults in the fixes of the pass before, so the same may be true here. The exposure is a test under `test/`: a fault in it either fails the health check loudly or lets a guide block through that a stricter check would have caught; it cannot make a guide worse, and one revert removes it.
- Sizes after pass 3's fixes: the helper 311 lines, the suite 290, 646 changed lines outside `docs/` (`git diff --numstat main...HEAD -- ':(top)' ':(top,exclude)docs/'`, summed; 572 after pass 2). The body of commit feae38c6 says 835: that count used a two-dot diff after main had moved, and so counted main's own changes.
- Fix-drift checks (`scripts/lite-review.py --mode fix-drift`) after each fix batch: one "unverified claim" after pass 1 (the README's tag list; it checked out against the helper), two Low findings after pass 2 (a reference to a section of this doc not yet written, and a suite comment that said "one per line"; both dealt with in the commit after), three after pass 3, each checked against the files and found to need no edit (this doc already says `subprocess.Popen`; the suite does add four fixture guides; it does hold thirteen cases).

## For the dev cycle

Things this unit saw and did not do. None needs the owner.

1. The check feeds lines on stdin. A terminal's one-buffer paste differs in two ways the error comparison covers (a parse error, an open quote) and one it does not: under `extendedglob` without `interactive_comments`, a whole-block paste stops at the first `#` line. The brief leaves that case to a unit of its own; when it is taken up, the 20 pasted blocks that hold a `#` line (34 such lines) are the ones at stake, and by the earlier unit's probe the form that pastes whole there is a block with no `#` line.
2. `guides/cross-project-board.md` (`board.sh html [OUT]; echo "board exit $?"`) is in the helper's left-out list because zsh refuses the line: `[OUT]` reads as a pattern. A reader who pastes it gets "no matches found: [OUT]". Writing the command without the bracket and saying in the sentence above that `OUT` is optional would let the check paste it; that changes a command line, which this brief forbids.
3. The suite reads `guides/` only. The root `README.md` (two shell fences) and the fenced blocks of `skills/` and `workflows/` are not pasted by anything. The helper takes a directory, but its two lists, its stale-entry rule and the `guides/` prefix it prints are for `guides/` alone: pointed at another directory today it fails on 22 stale entries. Covering another tree means scoping those three per directory.
4. The 22 list entries in the helper class fences that have no tag. Each time one of them goes stale, tagging the fence in the guide (`sh` or `text`) is the fix that shrinks the lists.
5. Three items of the earlier unit's "For the dev cycle" list are untouched and still stand: the `# inside: …` comments in `guides/devcontainer-setup.md` that hold the only copy of an in-container command (its item 4), `cc-push --help`'s examples (item 5), and the blocks that read as a sequence but are alternatives (item 6; the security-checkup sweep this unit split is a block of the same kind, not one of the three that item lists).

## Gotchas

- Failure-pattern grep: FP-024, FP-065, FP-070, FP-163, FP-168, FP-172, FP-179 (see Prior failures section)
- `zsh -f` still reads the global zshenv (`/etc/zsh/zshenv` on Debian, `/etc/zshenv` in zsh's own build), so the helper's preamble resets options (`emulate -R zsh`), aliases and functions before it defines its own.
- `export` and `typeset` are reserved words in zsh 5.9 as well as builtins: `disable export` does not stop `export PATH=…`; the restricted shell does.
- The restricted shell refuses `2>/dev/null` like any other redirect to a file, so a guide line that hides errors that way is one of the lines the check does not run.
- `setopt restricted` has to come before the helper disables `setopt`, and the log's descriptor has to be opened before `setopt restricted`: the first spike of design choice 4 had them the other way round and restricted nothing.
- A stubbed command returns 0, so `while some-command; do …; done` never ends under the check; it fails at the timeout as "did not finish".
- `subprocess.Popen(…, env={'PATH': '/nonexistent'})` still starts zsh, because the helper passes zsh's absolute path from `shutil.which`.
- In bats, a bare `! cmd` on a line that is not the last cannot fail the test (FP-168); the suite asserts with `[[ … ]]`, `grep -q` and `[ -z "$output" ]` after a `run`, each as the only command of its line.
- A `read` with no input of its own takes the block's next line, in both runs alike and as it would in a real paste, so that line is never run or compared.
- A bats case that starts a background process has to close descriptor 3 for it (`3>&-`), or bats waits for it; the interrupt case does.

## Prior failures

The grep was `grep -inE 'paste|zsh|interactive.comments|trailing-note|guides/|fenced|vacuous|skip|stub|unstubbed|cannot-fail|could-not-fail|silent-pass|silently-pass|absent-tool|missing-tool' docs/failure-patterns.md`. It matched 30 lines, most on `vacuous` and `skip`; the entries that bear on a new test:

- FP-024 (a lint gate green having scanned zero files): the helper exits 2 when it pasted no block, and the suite asserts a count of at least one.
- FP-065 (a hard-coded path made a suite skip, not fail) and FP-070 (a gate failed open on a missing sentinel and recorded a skip): no `skip` anywhere in the suite; a missing zsh is exit 2.
- FP-163 (every test relocated the subject, so the real default was untested): case 1 runs the helper on the repo's own `guides/`, not a copy.
- FP-168 (a bare `! grep` cannot fail a bats test): see Gotchas.
- FP-172 (an empty report let absence-only checks pass every negative control): the fixture cases assert lines that must be present (`FAIL …` with its reason), not the absence of a `PASS`.
- FP-179 (a one-line host paste broken into lines printed its refusal and then ran the installer): in a pasted block a failing line does not stop the next, which is why every command a block runs is compared, not only the line with the note.

## Files read

Last verified: 2026-11-25
docs/working/briefs/2026-11-25-guides-paste-check-test.md
docs/working/research-2026-11-25-guides-pasted-examples.md
docs/working/cycles/cycle-2026-11-25.md
docs/constraints.md
docs/failure-patterns.md
docs/decisions/log.md
docs/decisions/
guides/
scripts/run-tests.sh
scripts/health-check.sh
scripts/confine-tests.sh
scripts/hermeticity-lint
scripts/claude_config_audit.py
hooks/web-taint-mark.py
hooks/guard-trusted-writes.py
hooks/live-verify-gate.sh
devcontainer-config/Dockerfile
test/cc-sni-proxy-unittest.bats
test/sandbox-tool-map-drift.bats
test/fixture-hermeticity.bats
test/guide-index-sync.bats
test/install-host.bats
test/scripts/harness-feedback.bats
test/scripts/build-loop-orchestrator.bats
test/lib/hermetic-env.bash
workflows/research-plan-implement.md
workflows/divergent-design.md
workflows/pr-prep.md
workflows/review-fix-loop.md
