# Research: what the write guard should take for a write

- **Goal**: Decide, on counts from recorded commands, which ordinary edits the write guard should start to see and which harmless commands it should stop taking for a write.
- **Problem framing**: One pattern decides whether a shell command writes, and it is wrong in both directions; count each error before changing anything. Considered and discarded: "the guard needs a real shell reader" (an earlier exemption that had to understand the shell was withdrawn after three review passes each found a way round it).
- **Project state**: this branch delivers a decision and a brief's worth of criteria, no change to the guard · follows the no-space fix, which waits for the owner's merge · not blocked (cite: docs/working/briefs/2026-12-23-write-guard-write-detection.md)
- **Task status**: complete

## Summary

1. **Do not teach the guard new kinds of write.** Counting a Python script on standard input as a write would have made 55 more commands match a rule in 30 days, and stopped 32 of them (31 by the hard rules, 1 in a marked session). Three of the 55 wrote a file the guard protects, and none of those three was in a session that had fetched a web page.
2. **The hard rules must not take the wider answer in any case.** None of the 31 wrote a file the hard rules are for.
3. **Stop three plain misreadings.** `node/...` as the command `node`, `install.sh` as the command `install`, and a `>=` before a space or a digit as a redirect. Together they alone cause 98 of the 678 matches, 53 of which really fire. None of the 98 wrote a protected file, as far as the measurement can see, and a misread word is itself the write only in odd cases (a folder named `=2`, a program named `install-sh`).
4. **Leave the skill-file disagreement as it is.** Making the shell rule catch `skills/x/SKILL.md` by name would match 1,094 more commands (194 in marked sessions, where it would stop them). 73 of the 1,094 are real edits of such a file. If the two should agree, the Edit side is the one to relax, and that belongs with the answer to Q-515 (the open question on whether the guard should go on asking).
5. **The pattern is slow only on text nobody writes.** 128 KiB of repeated `sed` on one line takes about 40 seconds. The slowest recorded command took at most 21 milliseconds (4 to 14 in other runs). Looking once per line (for `sed`, once per part between `|`, `;` and `&`) gives the same answers and takes about 10 milliseconds on the same text, so it can ride along with item 3.

**Is a change worth building?** A small one, items 3 and 5, at low priority. It saves about 53 refused or held commands a month. What it gives up is luck: a write of a kind the guard cannot see is sometimes stopped today, by the hard rules too, because a misread word stands beside it. No recorded command was such a case. Everything else is not worth building on these counts.

## What exists

- `bash_targets` in `hooks/guard-trusted-writes.py` asks first whether `WRITE_PRIMITIVE` matches anywhere in the command. If not, the guard has no opinion. [observed]
- If it matches, the **hard rules** look for a global policy file (a hook or settings file under `.claude`, or a `CLAUDE.md` together with a home or `.claude` reference anywhere). A match is refused in every session. [observed]
- Then the **soft rule** looks for a skill, memory, command or agent file under `.claude/`, an `.mdc` file, or a bare `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md`. A match matters only in a session marked as having fetched web content: the main thread is asked, a subagent is refused. [observed]
- Neither rule links the write to the name. Both only have to be in the text. [observed]
- **Main and the branch `fix/guard-redirect-no-space`** (read with `git show`) have the same `WRITE_PRIMITIVE`; the branch adds only comments beside it. The branch's soft rule takes the name after more characters. On these commands it gives 232 soft matches against main's 226; the hard count is 446 on both. For the scripts on standard input the two agree (31 hard, 24 soft). Counts below are the branch's. [observed]

## Method

- **Records.** All transcripts on this machine: 2,225 files, 64 sessions with shell commands, 2026-11-24 to 2026-12-24 05:43 UTC. They hold 68,255 shell calls (57,467 distinct), 62,442 of them from subagents. 7,669 were made after their session's first successful web fetch, in 6 sessions; those are "marked" below. Older transcripts are gone. [observed]
- **Forms.** A small shell reader (quotes, heredocs, `$(...)`, `bash -c`, `eval`) finds the command word and its arguments, so a form named only in prose or a search is not counted. Checked against plain text searches: it finds about 98% of Python heredocs and 86% of `-c`/`-e` calls. Those it misses that I looked at sit inside a script being written to a file.
- **Stopped, and newly stopped.** Both are the branch's guard replayed over the recorded commands; "newly" means with the form forced to count as a write. A match "fires" when it is hard, or soft in a marked session. The transcripts hold a refusal for 442 of the 446 hard matches.
- **Really writes a protected file.** The write targets are worked out from redirects, `cp`, `mv`, `tee`, `sed -i` and the like, and, for Python, from the parsed program. A target counts when the guard's file-tool rules would call it protected. Targets under a scratch folder are counted apart.
- **By hand.** I went through the listing of all 55 newly stopped heredocs (rule, targets, matched text), a listing for the commands freed by the narrowing, and a random 60 of the stopped commands that the measurement says write nothing protected. The 60 held no counter-example.
- **What it misses.** A write made by a script run by path; a target built at run time (186 of 3,687 heredocs, 4 of the 446 hard stops); a protected file written through a link. A few "checkout" targets are copies or fixtures inside a worktree.
- The scripts were scratch and are not kept. No transcript text is quoted here.

## What was measured

### The forms the guard misses (criterion 1)

| Form | Calls (main / subagent) | Not seen as a write today | Write a protected file | Newly stopped: hard (main / sub) | Newly stopped: soft (main / sub) |
|---|---|---|---|---|---|
| Script on standard input (`python3 - <<'EOF'`; nearly all Python) | 3,690 (662 / 3,028) | 1,559 | 146, 77 of them not seen | 31 (4 / 27) | 24 (3 / 21), 1 in a marked session |
| `perl -i -pe` | 5 (0 / 5) | 1 | 0 | 0 | 0 |
| `sed --in-place` | 0 | | | | |
| `sed 's/a;/b/' -i` (a `;`, `\|` or `&` before the `-i`) | 0 | | | | |
| `patch` | 19 (0 / 19) | 0 | 0 found; 14 have a target it could not read | 0 | 0 |

- Only the first form occurs often enough to matter. The rest of a heredoc command usually holds a `>` already, which is why more than half are seen.
- **Of the 146 protected files, 144 are skill files in a checkout and 2 are instruction files** (`CLAUDE.md` and `global-instructions/CLAUDE.md`, both in unmarked sessions). The soft rule does not know a checkout's skill files by name, so seeing the write would not have stopped them.
- **Of the 55 newly stopped, 3 write a protected file:** those 2, and one skill edit caught because the command also named an installed skill. The other 52 edit a roadmap, a review or a script that mentions the name, or could not be resolved.
- The no-space fix's research put this at about 28 of 40, 18 of them hard. It counted only programs holding both a name and a write. The larger count here takes every script on standard input, as a simple change to the pattern would.

### What is stopped today

678 calls match a rule: 446 hard, 232 soft. **483 of them really fire**: the 446, and the 37 soft ones in a marked session (454 from subagents, 29 from the main thread).

- **No hard stop wrote a live global policy file.** Nine wrote below `~/.claude/jobs/`, a scratch place; 4 could not be resolved. This says the rule costs friction, not that it is useless: a rule that is known deters, and what it guards is what runs in every session.

### The misreadings

| Misread text | Stops it causes alone | Of those, fire | Write a protected file |
|---|---|---|---|
| `/home/node/...` then ` -c`, read as `node -c` | 35 | 13 | 0 |
| `install.sh`, `install-host.bats`, read as `install` | 44 | 30 | 0 |
| `>=` before a space or a digit, as in an `awk` or Python test, read as `>` | 18 | 9 | 0 |
| **All three narrowed at once** | **98** (51 hard, 47 soft) | **53** (2 main, 49 sub hard; 2 soft) | **0** |

The rows do not add up to the last line, because a command can hold two of them. 50 of the 53 are refusals on record.

### Skill files in a checkout (criterion 4)

| | Calls in 30 days | In a marked session |
|---|---|---|
| Shell command that writes a skill, command, agent or memory file in a checkout | 156, all subagents | 7, of which 3 edit a real skill and 4 a fixture or copy |
| Edit or Write call on such a file | 88 | 0 |

Six of the 7 marked shell writes got no opinion. The Edit row's 0 is partly the dev cycle's doing: since 2026-12-23 it holds back skill-editing builds in a marked session. Most of the marked sessions are older than that.

### Time on one long line (criterion 5)

Seconds for the pattern on one line of repeated words. Each is one wall-clock run on a loaded machine, so read the size, not the digits:

| Line | Today, 32 KiB | Today, 128 KiB | Only the `node/` fix, 128 KiB | One look per line, 128 KiB |
|---|---|---|---|---|
| `sed sed ...` | 2.6 | 37 | 40 | 0.01 |
| `python python ...` | 1.2 | 20 | 22 | 0.01 |
| `dd dd ...` | 2.5 | 43 | 40 | 0.01 |

- The time grows with the square of the length. From each `sed` the pattern reads on to the end of the line.
- One look per line: find the first `sed`, `dd` or interpreter on the line (for `sed`, in the part between `|`, `;` and `&`), then match once from there for its flag. It gives today's answer on all 57,467 distinct commands and on 300,000 random strings.
- **Do not cut the text into lines first.** Today's pattern also catches a flag at the start of the next line after a `\`, because `\s` can be the line break. A first version that cut the text lost that case, even for the hard rules, and no recorded command or existing test showed it.
- `SETTINGS_OR_HOOKS` has the same growth on an unbroken run of `settings` (about 7 seconds at 128 KiB). The longest such run on record is 61 characters, so this build leaves it.
- The longest recorded line has 3,381 characters. So this is a cheap bound to take with another change, not a reason for one. Whether Claude Code lets a call through when a hook runs out of time was not checked.

## Invariants

- A hard target is refused or left to the deny rules, never asked about. [observed, guard header]
- An unmarked session gets no soft stop. [observed]
- A write the pattern recognises today stays recognised, apart from the three misreadings. The guard's two suites (138 tests) pass on a patched scratch copy, and none of the 98 freed commands has a protected target. [observed]

## Prior art

- The characters allowed before a name were settled the same way, by counting newly stopped commands (`docs/working/research-2026-12-23-guard-redirect-no-space.md` on that branch).
- The guard's own list of unseen writes is its `TODO(A8)` note. The override log defers it to "the next change to WRITE_PRIMITIVE, or any live bypass".

## Gotchas

- Failure-pattern grep: FP-055, FP-127, FP-185, FP-214, FP-219 (see Prior failures)
- The guard refused one of my own commands during this work: a scratch script whose text held the names it looks for. That is one more stop of the kind counted here, and its text was enough to go on.
- A pattern that lets an interpreter's options take a value can take exponential time on repeated options. The pick avoids it by not describing options at all.

### Prior failures

- FP-055, FP-127, FP-185: guards that also caught ordinary work, each fixed by narrowing. Widening on names in text would repeat them.
- FP-214: this guard failed open when it raised. The new search adds no call that can raise.
- FP-219: a prompt nobody sees held subagents. Every new soft stop now costs a subagent a turn, and the Edit it is sent to can wait unseen.

## Design decisions

Prior pruning grep: only 014's "deny-with-guidance hook" bears on this, and it is about sandbox denials, not this rule. The withdrawn worktree exemption (Q-048) stands against any shell parser in the guard.

### Constraints

- **C1**, hard: no command passes whose write the pattern recognises today as a write. A write stopped only because a misread word stands beside it may pass, and is a stated loss. success: the guard's suites pass, and no freed recorded command has a protected target.
- **C2**, hard (repo H2, unknown input narrows): text the guard cannot model is not newly passed. success: every newly passed text is one the shell cannot read as the command, or as a redirect to a protected name in an ordinary folder (`>=2/NAME` needs a folder named `=2`).
- **C3**, hard (repo H3): testable in the sandbox. success: plain bats cases.
- **C4**, soft (repo S1): friction in proportion to the risk removed. **C5**, soft (repo S8, S3): small, one mechanism. **C6**, soft (repo S5): the benefit is real in recorded use. **C7**, soft: useful under each answer to Q-515.

Q-515's options, in short: [1] let scratch files written by Write and Edit pass, [2] drop every ask and keep only the hard rules, [3] change nothing.

### 1. What counts as a write for the ask, and do the hard rules share it

"New" is newly stopped calls in 30 days if every session were marked. "Real" is how many write a protected file outside scratch.

| # | Candidate | New | Real | In a marked session | C1 to C3 | Verdict |
|---|---|---|---|---|---|---|
| 0 | **Change nothing here** | 0 | 0 | 0 | ✓ | **picked** |
| 1 | Only stop the misreadings (decision 2) | 98 fewer | 0 lost | 2 fewer soft | ✓ | taken as well |
| 2 | Any script on standard input, both rules | 55 | 3 | 5 | ✓ | out: 31 hard refusals in any session, none right |
| 3 | The same, only if the script holds a write call, both rules | 49 | 3 | 4 | ✓ | out: 30 hard refusals, none right |
| 4 | 3, for the ask only; what the hard rules would refuse is asked | 49 | 3 | 4 | ✓ | out: 1 in 16 is right |
| 5 | A write call, and the name as a whole quoted path; ask only | 6 | 2 | 1 | ✓ | best of the wider ones; too rare |
| 6 | 5, and quoted skill paths | 180 | 136, and 15 scratch copies | 9 | ✓ | see decision 3 |
| 7 | Parse the Python program inside the guard | not counted | about as 6 | | ~ | out: about 100 lines that a run-time name defeats |
| 8 | A real shell parser | | | | ~ | out: Q-048 |
| 9 | Drop the write test: stop any command that names the file | 1,297 | 3 | 143 | ✓ | out |
| 10 | Check the protected files after the command | | | | ✗ | out: the write has happened |
| 11 | Tell agents to use Edit for these files | | | | ✓ | out: adds always-loaded text for 2 instruction-file edits a month |

**Path A: change nothing for the ask.** Candidate 5 is precise and would be right twice in a month, both times in a session where the ask does not apply. In marked sessions it fires once, wrongly. Adding `perl -i -pe`, `sed --in-place`, the late `-i` or `patch` changes no recorded answer, so there is no benefit to weigh.

- **Falsifiable:** if this is right, a month from now marked sessions still hold no shell edit of a bare instruction file. One is counter-evidence. The guard cannot report this case, so someone has to look: see "For the dev cycle", item 5.
- **Invert:** the ask exists for the rare bad day, and a count of ordinary days cannot show one. True, but the gap is one of many (a script run by path, `ln -s`, `git checkout`), so closing this one does not close the route, and gates here are for honest slips (repo S1).

**The hard rules use their own answer.** Of three options (share a wider pattern, keep today's, drop the write test), only today's leaves daily work alone: a wider one refuses 30 or 31 more commands and none writes what the rule is for. The one that writes a protected file edits this repo's `global-instructions/CLAUDE.md`, which is a soft file. If the ask is ever widened, it needs its own pattern. The narrowing in decision 2 is different: a misread word is wrong for both rules, so both take it.

### 2. The narrower pattern

| # | Candidate | Stops removed | Fire | Real inline scripts no longer seen | Verdict |
|---|---|---|---|---|---|
| 0 | Leave it | 0 | 0 | 0 | out: the misreadings are certain |
| A | The interpreter's name is not followed by `/` | 35 | 13 | 0 | **picked** |
| B | A, and no `;`, `\|` or `&` before the `-c` | 40 | 17 | 3 | out: 5 more for a rule that also drops scripts seen today; the 3 are `perl -ne` or `-pe` calls, matched only through a later program's `-c` or `-e` |
| C | A, and only options between the name and `-c` | 40 | 17 | 3 | out: the same 3, and a list of options to keep up |
| D | C, and bundled flags (`-Ic`, `-pe`) | 40 | 17 | 0 | runner-up: 5 more, for a list of options to keep up |
| E | Drop the interpreter rule | 60 | not counted | 445 | out: fails C1 |
| **N** | `cp`, `mv`, `install`, `rsync` not followed by `.`, `-` or `/` and a letter | 44 | 30 | 0 | **picked** |
| **G** | `>` not followed by `=` and a space or digit | 18 | 9 | 0 | **picked** |
| G2 | `>` not followed by `=` at all | 19 or more | 10 or more | 0 | out: zsh reads `>=x` as the path of a command `x`, so it can reach a protected name |

**Path A: A, N and G together, with one look per line.** Each frees only text that cannot be the thing it was taken for: a command name followed by `/` is a folder, one followed by `.sh` is another name, and `>= 2` or `>=2` as a redirect would name a file `=` or `=2`, or one in a folder `=2`. (A program whose own name starts that way, such as `install-sh`, is freed with it: see the bypass table.) D frees 5 more but has to know which options take a value, and a new one would be a way through (C2).

- **Falsifiable:** after a release, a month of transcripts shows no refusal whose only write is one of these three. One such refusal, or a protected file written by a command these three let through, is counter-evidence.
- **Boring alternative:** A alone is one lookahead and frees 13 firing stops. N and G are one lookahead each and free 40 more, in the same review.

The shape tried on the scratch copy (`cmd` is the whole command):

```python
WORD = re.compile(r">>?(?!=[\s\d]|&\s*(?:\d|-)|\s*/dev/null\b)"
                  r"|\btee\b|\btruncate\b|\b(cp|mv|install|rsync)\b(?![.\-/]\w)")
# word, its flag, where to go on after a failed look. Three separate passes over cmd.
PASSES = [tuple(map(re.compile, row)) for row in (
    (r"\bdd\b",  r"[^\n]*\bof=", r"\n|\Z"),
    (r"\b(?:python(?![0-9.]*/)[0-9.]*|(?:node|perl|ruby)(?![0-9.]*/))\b",
                 r"[^\n]*\s-[ce]\b", r"\n|\Z"),
    (r"\bsed\b", r"[^\n|;&]*\s-\w*i\w*\b", r"[\n|;&]|\Z"),  # sed alone stops at | ; &
)]
def is_write(cmd):
    if WORD.search(cmd): return True
    for word, flag, end in PASSES:
        m = word.search(cmd)
        while m:
            if flag.match(cmd, m.end()): return True      # match, not search
            m = word.search(cmd, end.search(cmd, m.end()).end())
    return False
```

Each part is there for a reason. One combined pass, or skipping a whole line after a failed `sed`, loses writes that are stopped today. Stopping at `;` for all three words is slow again on repeated `python;`. The lookahead stands before the version digits because after them it is slow on `python3.3.3.../`.

### 3. Skill files in a checkout: should the shell rule and Edit agree

| # | Candidate | Effect in 30 days | Verdict |
|---|---|---|---|
| 0 | **Leave the disagreement** | 0 | **picked, until Q-515 is answered** |
| 1 | Shell: any write plus a checkout skill path in the text | 1,094 newly stopped if marked, 73 real; 194 in marked sessions | out: 7% right |
| 2 | 1, with scripts on standard input as well | 1,226, 147 real | out: 12% right |
| 3 | Shell: a script with a write call and the path as one quoted string | 180, of which 136 real and 15 scratch copies; 9 marked | precise, but see below |
| 4 | Edit: no ask for a file in the top-level `skills/`, `commands/` or `agents/` of a linked git worktree under a `.worktrees/` folder. The ask stays everywhere else: main checkouts, anything below a `.claude/` folder, an instruction file by name, a path that resolves outside the worktree | frees Edit in a marked session | the right direction, but the owner's, and not before the review step below |
| 4b | Edit: no ask for a skill path in any checkout, unless something links to it | the same | out: the guard cannot list the links that point at a path, so it would pass live files (C2) |
| 5 | Refuse both | | out: ends every skill build in a marked session |

**Path A: leave it, and do not widen the shell side.** Candidate 3 is accurate, and still the wrong way. In a marked session it would turn a subagent's working edit into a refusal that sends it to Edit, whose prompt can wait unseen (FP-219).

- **What the ask protects here.** Claude Code itself loads only the installed copy (root-owned in this container, copied by `install.sh` on a bare host). But a checkout's skill file has other readers before a release:
  - review agents that a brief tells to follow a worktree's own skill file (126 recorded briefs in 30 days; how often that file differed from the installed one was not counted): at once, on that branch's own review;
  - `test/skills/generate-reports.bash`, which runs it as a system prompt with restricted tools;
  - other projects and tools linked to a checkout, as the README describes (`/path/to/project/skills`): at once.
- **What stands behind it.** A `SKILL.md` needs the owner's merge. A skill's reference files, such as the code-review rubric, can be self-merged, so there the first human look is the release. [from `scripts/lib/dev-cycle-read.sh`]
- **So if the two are to agree, it is by candidate 4, and second.** First, review briefs should name the installed skill files, so that a branch cannot change the rules of its own review (repo H1). Candidate 4 removes a protection the owner chose, so no agent should pick it alone. Its condition is a place the guard can check, though not that the worktree is this repo's. The README's links point at a main clone, where the ask stays. A worktree's own `.claude/` folder is loaded by a session started there, so the ask stays for it too.
- **Falsifiable:** if leaving it is right, no unreviewed skill change reaches a release by this route. One that does is counter-evidence.

### How each option fares under each answer to Q-515 (criterion 6)

| Option | [1] scratch files pass | [2] no asks at all | [3] no change |
|---|---|---|---|
| Change nothing for the ask (picked) | Holds | Holds; nothing left to widen | Holds |
| Wider ask (decision 1, candidates 4 to 6) | Adds stops to a rule being relaxed; [1] covers only Write and Edit | **Dead code** | 6 to 180 more commands stopped if every session were marked |
| Wider hard rules (candidates 2 and 3) | 30 or 31 more refusals | The same; it would be the only effect left | The same |
| **Narrowing A, N, G (picked)** | 53 fewer firing stops | **51 fewer**: the hard rules stay | 53 fewer |
| Shell side of the skill rule (decision 3, 1 to 3) | Contradicts the direction | Dead code | More stops |
| Edit side of the skill rule (4) | Natural extra line in the same change | Included in it | Would be the only change |

Only the narrowing is worth the same under every answer, so it need not wait for Q-515.

## If the narrowing is built: acceptance criteria

1. In `hooks/guard-trusted-writes.py`, on top of the no-space fix, `WRITE_PRIMITIVE` no longer matches: an interpreter's name followed by `/`; `cp`, `mv`, `install` or `rsync` followed by `.`, `-` or `/` and a word character; a single `>` followed by `=` and a space or digit (`>>=` still counts). The hard rules and the soft rule both use it.
2. The search looks once per line for `dd` and the interpreters, and once per part for `sed`, in three separate passes with `sed` last, as above (in another order the timed cases would not test the other two). Timed cases: one line of 120 KiB of repeated `sed`, `python`, `dd` and `python;`, and `python` with `3.` repeated and a `/`. Each ends with a second line, `sed -i x` on a protected file, and must be stopped within 5 seconds under `timeout`; all five must fail on the old guard. Not 128 KiB: the suite's `bash_payload` passes the command as one argument, Linux refuses one that long, and the empty input then looks like a fast "no opinion".
3. New cases pin, for both callers: `cat /home/node/.claude/skills/x/SKILL.md | head -c 100` (the path first, or the case proves nothing), a search naming `install.sh` and `CLAUDE.md`, and `awk 'NR>=2'` on a policy file get no opinion. `/usr/bin/python3 -c`, `install -m 644 a CLAUDE.md`, `/usr/bin/install a CLAUDE.md`, `awk 'NR>=2' a >CLAUDE.md` and `echo x >=CLAUDE.md` stay stopped.
   - Still refused by the hard rules, on `~/.claude/settings.json`: `rsync`, `install`, an `awk` with `>=` and a real redirect, `/home/node/.nvm/versions/node/v20/bin/node -e`, and `python3 \` or `sed \` with its `-c` or `-i` at the start of the next line. Also `sed -n p a; sed -i x`, the same with `|`, and `python3 a.py && sed -i x`: a search that skips too far loses these, and no existing test shows it. And, each on two lines, `python3 a.py` then `python3 -c x ~/.claude/settings.json`, and `dd if=a` then `dd of=~/.claude/settings.json`: a search that looks for these words only once loses them.
4. The existing suites pass unchanged. A replay of recorded commands shows no command newly stopped, counts what is freed, and finds no protected file written by a freed command. The tool that worked out targets here is not kept, so read the freed commands by hand (about 98), or at least each one whose target cannot be worked out or that runs a script by path.
5. The header says what no longer counts. `TODO(A8)` gains one line: these forms were counted on 2026-12-23 and left, with this document's name.
6. A pre-mortem with the bypass families, and a `Live-verified:` trailer.

It needs the owner's merge and a release. Size: about 30 lines and their tests.

### Bypass families

| Family | After the change |
|---|---|
| A write the guard cannot see, stopped today only because of a misread word: most likely a Python script on standard input holding `>= 1`, also `perl -i -pe`, `sed --in-place`, `patch`, `ln -s`, `git checkout`, a script run by path, or a download: `curl .../install.sh -o ~/.claude/hooks/x.sh` is refused today and `curl .../a.sh -o` the same file is not | **Opened, hard refusals included.** None in 30 days; 6 of the 98 freed commands are scripts on standard input, none writing a protected file |
| A flag at the start of the next line after a `\` | Stopped, as today, if the search does not cut the text into lines (criteria 2 and 3) |
| A program the pattern does not know, caught by part of its name or path: `/home/node/bin/bun -e`, `/opt/ruby/bin/ruby3.2 -e`, `install-sh`, `rsync-ssl` | **Opened, hard refusals included.** None in 30 days |
| A redirect into a folder named `=` and a digit (`>=2/CLAUDE.md`, bash only) | Opened; needs such a folder |
| `python`, `node`, `perl` or `ruby` reached by a path (`/usr/bin/python3 -c`) | Stopped, as today |
| A real `install` or `cp` by a path or after a wrapper | Stopped, as today |
| A script on standard input, `perl -i -pe`, `sed --in-place`, a late `-i` | Open, as today, with the same exception |
| Bundled flags (`python3 -Ic`, `perl -pe`) with no other write | Open, as today; 5 calls in 30 days, none naming a protected file |
| A script run by path, `ln -s`, `git checkout`, `curl -o` | Open, as today (`TODO(A8)`), unless a misread word stood beside it (first row) |
| A shell write to a checkout's skill file | Open, as today (decision 3) |
| Someone who sets out to get past the guard | Out of scope (repo S1) |

No family is closed and three are opened, none seen in 30 days: this change removes friction, not risk.

### What would show it did not work

- A month after the release, refusals per 1,000 shell commands have not fallen from about 6.5 (446 in 68,255) to near 5.8, on work of the same kind.
- Any recorded command that wrote a protected file, passed, and would have been stopped before. Finding one takes a replay of the transcripts, by whoever does this check.

## Plan

One document, no code: measure → decide → write → review. No checkpoint, architecture review or pre-mortem: nothing here changes behaviour. **Rollback:** `git revert` of the merge.

## Files read

Last verified: 2026-12-23

- hooks/guard-trusted-writes.py
- hooks/web-taint-mark.py
- hooks/wiring.json
- hooks/live-verify-gate.sh
- devcontainer-config/link-claude-home.sh
- scripts/lib/dev-cycle-read.sh
- test/hooks/guard-trusted-writes.bats
- test/skills/generate-reports.bash
- README.md
- docs/failure-patterns.md
- docs/reviews/override-log.md
- docs/working/questions.md
- docs/working/research-2026-12-23-loops-stuck-on-approval.md
- docs/working/research-2026-12-23-auto-approve-widening.md
- runs/guard-subagent-deny-2026-12-23/

## For the dev cycle

1. **Roadmap:** the study "what the write guard takes for a write" can close. Its answer: do not widen; narrow three misreadings.
2. **To file, low priority:** one build, "stop three misreadings in the write guard", with the criteria above. It touches the same file as the no-space fix, so it waits for Q-524 (the owner's merge of that fix). It does not depend on Q-515.
3. **To file, before any change to the Edit side:** review briefs name the installed skill files, never the reviewed worktree's own. 126 recorded briefs in 30 days named a worktree's. A branch that edits a skill can then shape its own review, which repo H1 rules out. This exists today, whatever Q-515's answer.
4. **For Q-515's build, if the answer is [1] or [3], and after item 3:** offer the owner one more line, letting Edit and Write pass files in the top-level `skills/`, `commands/` and `agents/` of a linked worktree under `.worktrees/`, and nowhere else (candidate 4 in decision 3 lists what stays asked). It would end the hold on skill-editing builds in a session that has fetched a page. Show two costs with it: until item 3 is done, an edit steered by a web page would reach that branch's own reviewers at once; and a skill's reference files can reach a release without a merge question. Answer [2] (no asks at all) brings the same costs.
5. **One look back, a month after the narrowing's release:** search marked sessions' transcripts for a shell command that holds a bare `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` and a script on standard input, and read the hits. A real edit reopens decision 1, with candidate 5 as the start. Nothing reports this by itself; if the look back is not worth its time, take decision 1 as final on these counts.
6. **The override log's deferral of the unseen writes** (2026-09-21, item A8) names the next change to this pattern as its trigger. The build in item 2 fires it; this document is the answer to cite.
