# Research: the write guard misses a redirect with no space

**In a session that has fetched a web page, `echo x >CLAUDE.md` is now treated as `echo x > CLAUDE.md`: the main conversation is asked, a subagent is refused.** The six failure-pattern entries (five owed, one for this fix) are in `docs/failure-patterns.md`.

- **Goal**: Make the write guard stop a shell write to a bare instruction-file name when no space comes before the name.
- **Problem framing**: the guard's list of characters that may stand before the name is shorter than the shell's. Considered and discarded: "the guard should work out which file a command writes" (a shell reader inside an enforcement file; one was withdrawn after three review passes, Q-048, an earlier try at exempting some worktrees).
- **Project state**: this branch delivers the wider pattern, its tests and the owed entries · standalone, from the last review pass of the loops-stuck-on-approval work · not blocked (cite: docs/working/briefs/2026-12-23-guard-redirect-no-space.md)
- **Task status**: complete (built and reviewed)

## What exists

- `bash_targets` in `hooks/guard-trusted-writes.py` reads the command's text. With any write in it (`WRITE_PRIMITIVE`), a name matched by `SOFT_FRAG` makes it `soft`: asked about in a marked session, refused in a subagent. The hard rules are checked first and do not use `SOFT_FRAG`. [observed]
- `SOFT_FRAG` took a bare `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` only at the start of the command or after whitespace, a quote, `=` or `/`. [observed]

### Reproduction

`bats test/hooks/guard-subagent-deny.bats`, at the commit that adds the tests: "a write to a bare instruction-file name with no space before it is stopped, for both callers" fails with `want '0 ask', got '0 none' (agent '') for: echo x >CLAUDE.md`. Asked one by one, the old guard let all 17 spellings of that test through. [observed]

### What a shell allows before the name

`runs/guard-redirect-no-space-2026-12-23/enumerate.py.txt` ran every string of up to two punctuation marks, spaces or tabs between `>` (or `tee `) and a name, in bash and zsh, 1,191 strings each. The name was written when the last character before it was: [observed]

| Last character | How | Now |
|---|---|---|
| none, space, tab, quote, `/` | plain | as before, but `>` with nothing after it is closed |
| `>`, `\|`, `&`, `!` | parts of an operator: `>>`, `>\|`, `>&`, zsh's `>!`, `>&\|` | closed, only right after a `>` |
| `\` | `>\CLAUDE.md` is `CLAUDE.md` | closed |
| `@`, `*`, `!` after a `$` (`$!` in bash only), and a closing backtick | an expansion that gives nothing | left |

Longer strings were tried by hand (`spell.sh.txt` beside it): `${D}`, `$(git rev-parse --show-cdup)` and brace lists (`{AGENTS.md,x}`) write the name too, and are closed. `${F:-NAME}`, `F=(NAME)`, `$1NAME`, a backtick substitution and `*NAME` do so as well, and are left. So does a name quoted by a backtick in `node -e` or by `q(...)` in `perl -e` (found by the first review pass).

## Invariants

- What was stopped stays stopped: the change only adds alternatives to one pattern. [observed: 58,235 recorded commands, none went from stopped to passed]
- An unmarked session gets no opinion. [observed, pinned]
- The hard rules and the file tools do not change. The subagent's refusal gains one clause: which names a scratch file must not have. [observed: the diff]

## Prior art

`CLAUDE_MD`, the hard rule's pattern, takes the name after any character. It can afford to: it also needs a home or config-folder reference in the command.

## Gotchas

- Failure-pattern grep: FP-185, FP-214, FP-219 (see Prior failures)
- A backslash in the guard's header is an invalid escape in that docstring. The header says "a backslash".

### Prior failures

Pattern: `write-guard|guard-hook|taint|redirect-|hook-ask|heredoc|incomplete-regex` (FP-080 matched on "heredoc" only).

- FP-185: a rule of this guard that also caught ordinary work. So the choice below was measured on recorded commands.
- FP-214: the guard failed open on an error. No new code path here can raise.
- FP-219: a refusal costs an agent a turn. So prose and searches that name the file should not be caught without need.

## Design choice: which characters may stand before the name

Prior pruning grep: no matches found for [guard, redirect, regex] about this pattern. Q-048's withdrawn exemption is the closest record.

**Constraints.** Hard: C1, each spelling the brief names is stopped (success: `>CLAUDE.md`, `>>AGENTS.md` and `>CLAUDE.local.md` ask); C2, nothing stopped today passes (success: a replay of recorded commands shows no such change); C3, no command the existing tests let through is stopped unless it writes such a file (success: the existing suites pass unchanged, and `echo x >MY-CLAUDE.md` gets no opinion); C4, tested without a live session (repo H3; success: bats passes in the sandbox). Soft: C5, friction in proportion (repo S1); C6, small, one mechanism (repo S3, S8).

"Newly stopped" counts recorded commands from this project's transcripts (58,204 distinct at the time; `measure.py.txt`). Each holds the name in prose, a search, a read or an argument, so each is a false stop.

| # | Candidate | C1 | C2 | C3 | C4 | Newly stopped | C6 | Verdict |
|---|---|---|---|---|---|---|---|---|
| 0 | Leave it | ✗ | ✓ | ✓ | ✓ | 0 | ✓ | out |
| 1 | Add `>`, `\|`, `&` to the set (the security review's try) | ✓ | ✓ | ✓ | ✓ | 11 | ✓ | works, but stops `rg 'a\|CLAUDE.md' > hits` and misses `>!`, `>\` |
| 2 | Add a redirect operator, `>[\|&!]*` | ✓ | ✓ | ✓ | ✓ | 5 | ✓ | survives |
| 3 | 2, and `\`, `{`, `}`, `,`, `)` | ✓ | ✓ | ✓ | ✓ | 5 | ✓ | **picked** |
| 4 | Any character that cannot be in a name, except `(` and backtick | ✓ | ✓ | ✓ | ✓ | 15 | ✓ | stops `git show HEAD:CLAUDE.md > f` |
| 5 | Any character that cannot be in a name | ✓ | ✓ | ✓ | ✓ | 29 | ✓ | stops prose with the name in backticks |
| 6 | Take the name anywhere, as the hard rule does | ✓ | ✓ | ✗ | ✓ | not counted, 29 or more | ✓ | out: `MY-CLAUDE.md` is another file |
| 7 | Put a space after each operator, then match | ✓ | ✓ | ✓ | ✓ | not counted | ~ | same reach as 2, with a second step |
| 8 | A real shell parser | ✓ | ~ | ✓ | ✓ | not counted | ✗ | out: see Q-048 |
| 9 | Drop the shell rule and check the files afterwards | ⚠ | ✗ | ✓ | ~ | 0 | ✗ | out |

**Path A: 3 dominates.** It stops the same 5 recorded commands as 2 and closes five more ways to write the name. All 5 are this gap's own notes, with the text `>CLAUDE.md`. Against 4 and 5: both would also close `$@`, and 5 the backtick forms, but they would refuse a subagent's ordinary commit text and searches. If 3 is right, a later replay finds almost no newly stopped command that is not about this pattern; more than a few in a month of transcripts is counter-evidence.

One smaller choice: the new cases sit in `test/hooks/guard-subagent-deny.bats`, whose helper already asks as both callers.

## A command that reads the file and writes elsewhere (criterion 3)

The guard cannot tell it from a write, so it follows the text:

| Command | Before | Now |
|---|---|---|
| `cat CLAUDE.md > /tmp/x` | stopped | stopped |
| `cat <CLAUDE.md >/tmp/x`, `git show HEAD:CLAUDE.md >/tmp/x`, `rg 'a\|CLAUDE.md' docs >/tmp/x`, prose with the name in backticks or after `(` | passes | passes (pinned) |
| `cat ${D}CLAUDE.md >/tmp/x`, `grep '>CLAUDE.md' notes >/tmp/x` | passes | **stopped** (pinned) |

So a few such reads are newly stopped: those with the name straight after one of the added characters. The way round is the same as for a space: run the read and the write as two commands.

No existing test's expectation changed, and the guard's three suites pass.

## Plan

1. The failing tests. 2. The pattern and the header. 3. The live run. 4. The failure-pattern entries. 5. pr-prep's review-fix loop. Order: 1 → 2 → [3, 4] → 5.

Failures to prevent: a stop that is lost (replay); ordinary work refused (the pinned reads, the counts); a slow pattern (it stays linear; 128 KiB of `>` takes two to three times as long as before, about 12 ms against 5, and `&` or `|` alone about the same; the whole hook takes about 44 ms either way, by the performance reviews of passes 1 and 2, as stored at 5c04ccab and bea6b97b).

**Rollback:** `git revert` of the merge, then an image release (a bare host re-runs `install.sh`). No state is kept.

## Pre-mortem

It is June 2027 and the change failed. What happened?

1. **Agents were refused for ordinary text.** Subagents met refusals on commit messages and searches. Guard: `|` and `&` count only after a `>`; backtick, `(` and `:` are left out; the counts above.
2. **The next spelling came.** Someone wrote the file with a form nobody had listed. Guard: the shells were asked, not only the reader's memory; the header names what is left.
3. **The wider pattern slowed every Bash call.** Guard: measured on worst-case lines.
4. **A hard target became an ask.** Guard: the hard rules run first and were not touched.

### Bypass families

| Family | Covered? |
|---|---|
| No space after a redirect: `>`, `>>`, `1>`, `&>`, `>&`, `>\|`, `<>`, and zsh's `>!`, `>&\|`, `>>&!` | Yes, new (pinned) |
| The name after a backslash, `${...}`, `$(...)`, or in a brace list | Yes, new (pinned) |
| An expansion ending in another character: `$1`, `$@`, `$*`, a closing backtick (and bash's `$!`, too rare for the header) | No, as before; named in the header |
| The name as a default (`${F:-CLAUDE.md}`), in an array (`F=(CLAUDE.md)`), matched by a glob (`*CLAUDE.md`), or quoted by a backtick or `q(...)` in `node -e` or `perl -e` | No, as before; named in the header |
| A name the text does not hold whole: `{CLAUDE,AGENTS}.md`, `*.md`, quoted inside, built from parts | No, as before; named in the header (`TODO(N2)`) |
| A write the guard does not know as one: a Python heredoc, `perl -i -pe`, `sed --in-place`, `patch`, `ln -s`, `git checkout`, a script by path, `curl -o` | No, as before (`TODO(A8)`, which gained the first four and `sed 's/a;/b/' -i`); see "For the dev cycle" |
| `skills/x/SKILL.md` in a checkout, by a shell write | No, as before; its own unit (the brief) |
| The marker removed by the agent | No, as before |
| A hostile loop that sets out to get past the guard | Out of scope (repo S1: gates defend against honest slips) |

## Results

- **Live run** (`runs/guard-redirect-no-space-2026-12-23/`, real Claude Code 2.1.358, and 2.1.357 before the last edits to comments and refusal text, fake API, a stub shell, `acceptEdits` mode): with the old guard, `echo x >CLAUDE.md` reached the shell from both callers with no prompt. With the new one, the main thread is prompted and the subagent gets the refusal. [observed]
- **Replay** of 58,235 recorded commands through both guards: 5 went from no opinion to stopped (those above), and no other answer changed. With the final guard, 6 of 59,207: the same 5 and one test input of the review (`results/replay.txt`). [observed]
- **Guides** (criterion 5): `guides/sandbox-tool-map.md`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md` and the README speak of naming, or writing to, an instruction or policy file. None speaks of a space, so none needed an edit for that. The bare-host guide said only an obfuscated write gets past the guard; it now names two ordinary ones. [observed]

## The owed failure-pattern entries

Each was checked against its document.

| Entry | Pattern | Source of the wording |
|---|---|---|
| FP-220 | a killed bats test records itself as failed | the draft in its research doc |
| FP-221 | a time limit measures waiting, so load fails the test | the draft |
| FP-222 | a time taken from now, and the clock steps back | written here from section 2 of the doc |
| FP-223 | `git add -A` misses a same-size edit | written here from section 3 and "For the dev cycle" item 2 |
| FP-224 | a hidden process makes other tests fail | the draft |
| FP-225 | this fix | |

## Files read

Last verified: 2026-12-23

- hooks/guard-trusted-writes.py
- test/hooks/guard-subagent-deny.bats
- test/hooks/guard-trusted-writes.bats
- runs/guard-subagent-deny-2026-12-23/
- runs/edit-deny-probe-2026-12-15/harness/
- guides/sandbox-tool-map.md
- guides/bare-host-hook-wiring.md
- guides/cc-isolated-usage.md
- docs/failure-patterns.md
- docs/working/research-2026-12-23-loops-stuck-on-approval.md
- docs/working/research-2026-12-22-killed-resume-test-race.md
- docs/working/research-2026-12-22-scrub-test-load-flake.md
- docs/working/research-2026-12-23-health-suite-cost-and-clock.md
- docs/working/research-2026-12-23-clock-step-tests.md
- docs/working/research-2026-12-23-installer-test-hidden-process.md

## For the dev cycle

1. **The roadmap item for this gap can close**, and with it the five owed failure-pattern entries.
2. **To file: the guard does not know some ordinary edits as writes.** In a marked session a Python heredoc (`python3 - <<'EOF'` with a `write_text` or an `open(..., 'w')`), `perl -i -pe`, `sed --in-place`, `sed 's/a;/b/' -i` and `patch` can change a bare `CLAUDE.md` with no question asked, before this branch too. The security review found it and ran each form. The heredoc matters most, because agents here edit files that way: it found one recorded command that edited this repo's own `CLAUDE.md` so (whether that session was marked was not checked).
   - It is `WRITE_PRIMITIVE`, not the name, so it is not in this branch: that pattern also feeds the hard rules, which the brief leaves out. It can share a unit with the known `node/... -c` misreading and with the pattern's quadratic time on repeated `sed`, `python` or `dd` on one line.
   - Measure first: about 40 recorded Python heredocs name one of these files, hold a write (`write_text`, `.write(` or an `open` for writing after the name) and get no opinion today, most of them ordinary edits of another file. Other ways to pick them give up to 47. If a heredoc counted as a write, about 28 of the 40 would be stopped, 18 of them by the hard rules in any session; the rest hold the name after a backtick, `(` or `:`.
   - The deferral it falls under (override log, 2026-09-21, A8) is to be reopened at "the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands".
   - The characters left open before the name need no unit: each is a rare form, and closing them costs refusals of ordinary text (candidates 4 and 5).
3. **After the next release**, the guard in the image should ask about `echo x >CLAUDE.md` in a marked session; the live script shows how to check.
