# Code Fact-Check Report

**Commit:** aee9f856
**Repository:** claude-workflows, worktree `wt-2026-12-23-write-guard-write-detection`
**Scope:** `docs/working/research-2026-12-23-write-guard-write-detection.md` at HEAD, full document (`git diff main...HEAD`)
**Checked:** 2026-12-23
**Total claims checked:** 21
**Summary:** 17 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

"The document" is `docs/working/research-2026-12-23-write-guard-write-detection.md`. "Old guard" is `hooks/guard-trusted-writes.py` on `fix/guard-redirect-no-space`; its line numbers are that branch's. "Patched copy" is that file with `patch_copy2.py` applied.

**Execution provenance.** Every `executed` verdict rests on runs made between 2026-12-24T06:28:56Z and 06:45Z in `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-write-guard-write-detection` (called S), each with exit code 0. The output is in `S/code-fact-checker/logs/` (called LOGS). It stays in scratch, not in the repo, because some of it holds text from private transcripts. This report holds counts and invented commands only.

| Log | Command (cwd S) | Made by |
|---|---|---|
| try2.txt, v2.txt, crit.txt, rules.txt | `python3 try2.py . <old> <patched>`, `python3 v2.py`, `python3 crit.py`, `python3 rules.py` | the study's scripts, re-run |
| cross.txt, ft.txt, narrow.txt | `python3 cross.py`, `python3 ft.py`, `python3 narrow.py` | the study's scripts, re-run |
| p1.txt, p2.txt | `python3 code-fact-checker/p1.py`, `p2.py` | this check: own fuzz, growth, probes and recounts |
| bats.txt | `bats test/hooks/guard-trusted-writes.bats test/hooks/guard-subagent-deny.bats` (cwd the patched tree) | this check |
| floor.txt | `bash code-fact-checker/floor.sh` | this check |

The old guard's file, `../guard_branch.py` and `git show` of the branch are byte-identical, and so are `guard_main.py` and main's copy. No claim matches an entry of `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "55 more commands match a rule in 30 days, and stopped 32 of them (31 by the hard rules, 1 in a marked session). Three of the 55 wrote a file the guard protects ... None of the 31 wrote a file the hard rules are for."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:10-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the replay of recorded commands and the study's target reader; does not establish what a script run by path, or the 2 unresolved ones of the 55, wrote.

The replay gives 55 new matches: hard 31 (main 4, subagent 27), soft 24 (3 and 21), of which 1 soft is marked. Three have a protected target, all in unmarked sessions: two instruction files and one skill file. The one hard match among them is a file the soft rules cover (paraphrased — no quote available because the evidence is counts over private records).

**Evidence:** LOGS/rules.txt, LOGS/p2.txt

---

## Claim 2: "Together they alone cause 98 of the 678 matches, 53 of which really fire. None of the 98 wrote a protected file, as far as the measurement can see"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:12`, `docs/working/research-2026-12-23-write-guard-write-detection.md:61-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count changed since the first pass, recomputed by a one-regex version of the narrowing written for this check; does not establish the effect of scripts run by path beyond the five read below.

| Narrowing | Stops removed | Fire |
|---|---|---|
| `node/` | 35 | 13 |
| `install.sh` | 44 | 30 |
| `>=` and a space or digit | 18 | 9 |
| All three | 98 (51 hard, 47 soft) | 53 (2 main and 49 subagent hard, 2 soft) |

50 of the 53 are refusals on record. All 98 have the target class "none", with 0 protected and 0 unresolved. Five of the 98 also run a script or test tool by path, which the measurement cannot follow. I read those five: a syntax check, two version or count calls, a sandbox probe and a replay script, none a write to a protected file. So "No recorded command was such a case" (`:16`) holds too.

**Evidence:** LOGS/try2.txt, LOGS/v2.txt, LOGS/p1.txt, LOGS/p2.txt

---

## Claim 3: "the misread words can never be the command, or a redirect to a protected name"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:12`, `docs/working/research-2026-12-23-write-guard-write-detection.md:125`, `docs/working/research-2026-12-23-write-guard-write-detection.md:171`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the redirect half, which has a counterexample, and the command half read as "the word is not the command `cp`, `mv`, `install`, `rsync` or the interpreter", which holds; programs whose own name starts with such a word are Claim 12.
**Legibility-target:** for-author
**Severity:** Low

The pick frees `>` before `=` and a digit:

```python
# the document, :179
r">>?(?!=[\s\d]|&\s*(?:\d|-)|\s*/dev/null\b)"      # not `>= 2`
```

`:171` says such a redirect "would name a file `=` or `=2`". It can also name a path that starts there. With a folder named `=2` present, `echo hi >=2/../out.md` in bash wrote `out.md` in the current folder (run on a dummy file). In zsh, the shell used here, it fails with "not found". The same text ending in `CLAUDE.md` goes from soft to no opinion. An honest slip will not produce this, so the pick stands; only "never" is too strong.

Correction: "or, unless a folder named `=` or `=2` exists, a redirect to a protected name".

**Evidence:** LOGS/p1.txt (probe `echo x >=2/../CLAUDE.md`), `docs/working/research-2026-12-23-write-guard-write-detection.md:179`

---

## Claim 4: "would match 1,094 more commands (194 in marked sessions, where it would stop them). 73 of the 1,094 are real edits"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:13`, `docs/working/research-2026-12-23-write-guard-write-detection.md:72-77`, `docs/working/research-2026-12-23-write-guard-write-detection.md:193-200`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts in the Summary, the checkout table and decision 3's rows 1 to 3; does not establish the split of the 7 marked writes into 3 real and 4 copies, which rests on reading paths.

- Rows: 1,094 new, 73 real, 194 marked. 1,226 new, 147 real. 180 new, 136 real, 15 scratch copies, 9 marked.
- Table: 156 shell writes to skill-type files in a checkout, 7 marked, 6 of those with no opinion. 88 Edit or Write calls, 0 marked.
- "Most of the marked sessions are older than that": 4 of the 6 are before 2026-12-23. By calls it is the other way round, since 5,977 of the 7,669 marked calls fall on 2026-12-23 or later. The sentence speaks of sessions, so it holds.

(paraphrased — no quote available because the evidence is counts over private records)

**Evidence:** LOGS/rules.txt, LOGS/ft.txt, LOGS/p2.txt

---

## Claim 5: How `bash_targets` decides, and "Main and the branch ... have the same `WRITE_PRIMITIVE`"; 232 against 226 soft, 446 hard on both

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:20-24`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bash_targets` in full and both guards on all recorded calls; "only in a session marked" leaves out that the soft rule also stops a call when the mark cannot be read.

```python
# hooks/guard-trusted-writes.py, bash_targets (branch)
has_write = bool(WRITE_PRIMITIVE.search(cmd))
if not has_write:
    return None
if HARD_FRAG.search(cmd):
    return "hard"
```

(excerpt; the function continues to `return None` — read)

The compiled pattern strings are equal. The replay gives hard 446 and soft 232 on the branch, 446 and 226 on main, and 31 hard and 24 soft on main for unseen scripts on standard input.

**Evidence:** LOGS/p1.txt, `hooks/guard-trusted-writes.py` (branch, `bash_targets` and `soft_gate`)

---

## Claim 6: Records and method: 64 sessions, 68,255 calls, 57,467 distinct, 62,442 from subagents, 7,669 marked in 6 sessions, 442 of 446 on record, 98% and 86%

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:28-33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts held in the scratch records; the figure of 2,225 transcript files was not recounted, since the folder has grown since.

All match. The reader finds 3,684 distinct commands against 3,739 by text search for heredocs (98.5%), and 866 against 1,001 for inline scripts (86.5%). The 186 unresolved heredoc calls and 4 unresolved hard stops match (paraphrased — no quote available because the evidence is counts over private records).

**Evidence:** LOGS/p1.txt, LOGS/p2.txt, LOGS/cross.txt

---

## Claim 7: "I went through the listing of all 55 ..., a listing for the commands freed by the narrowing, and a random 60 of the stopped commands ... The 60 held no counter-example."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:32`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the hand reading can be confirmed; does not doubt it, and the counts it backs are verified elsewhere.
**Legibility-target:** for-orchestrator-synthesis
**Severity:** Informational

No record of the reading is kept (paraphrased — no quote available because the claim covers the absence of a record). The rubric already settles this as C6, Won't-Fix, because a record would hold private text. No action needed.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-write-guard-write-detection.md` (row C6)

---

## Claim 8: The table of forms the guard misses, and what is stopped today (483 fire, 454 and 29; nine below `jobs/`)

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:40-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all counts in the two sections; does not establish targets of the 14 unread `patch` calls.

Standard input: 3,690 calls (662 main), 1,559 unseen, 146 writing a protected file in a checkout (144 skill-type, 2 instruction files), 77 of them unseen. `perl -i -pe` 5, 1 unseen. Long and late `sed` forms 0. `patch` 19, all from subagents, 0 unseen, 14 with no readable target. Firing: 483, of them 454 from subagents. The 9 hard stops with a live target are all below `~/.claude/jobs/` (paraphrased — no quote available because the evidence is counts over private records).

**Evidence:** LOGS/p1.txt, LOGS/p2.txt

---

## Claim 9: "One look per line" and the code block: today's answer apart from the three misreadings, and linear, on any text

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:14`, `docs/working/research-2026-12-23-write-guard-write-detection.md:89-93`, `docs/working/research-2026-12-23-write-guard-write-detection.md:176-189`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shape as the comments describe it and as `patch_copy2.py` builds it, for recorded and generated text; does not establish the "Only the `node/` fix" column or the old pattern at 128 KiB, which were not re-run.

The comments match the code that was tested: find the word, match its flag from the word's end, then go on after the next line break, or for `sed` also after `|`, `;` or `&`.

```python
# S/patch_copy2.py, _WritePrimitive.search
m = word.search(cmd)
while m:
    if flag.match(cmd, m.end()):
        return True
    m = word.search(cmd, end.search(cmd, m.end()).end())
```

(excerpt; the method starts with the `_WRITE_WORD` test and ends with `return False` — read)

- **Same answer, un-narrowed:** 0 differences from today's pattern on 57,467 commands and 300,000 random strings (the study's own test, re-run).
- **Same answer, narrowed:** 0 differences between the patched search and today's pattern with only the three lookaheads added, on 57,467 commands and on 1.5 million random strings of my own. Those included line breaks, backslash continuations, tabs, non-ASCII spaces and digits with dots.
- **Why it is the same:** nothing between the word and the flag may be a line break (or, for `sed`, a separator), except the one `\s` before the flag. So a later word on the line cannot succeed where the first failed.
- **Linear:** 25 repeated shapes with three prefixes, up to 128 KiB, each took under 0.1 s. The old pattern takes 2.3, 1.0 and 2.3 s at 32 KiB.
- **The lookahead's place:** after the digits, `python3.3...` takes 0.08, 0.33 and 1.35 s at 8, 16 and 32 KiB. Before them it takes under 1 ms.
- **`SETTINGS_OR_HOOKS`:** 5.1 s at 128 KiB here; the longest run on record is 61 characters. The slowest recorded command took 6 ms in this run against the document's 21, which fits its note on loaded single runs. The longest line is 3,381 characters.

**Evidence:** LOGS/v2.txt, LOGS/p1.txt, LOGS/p2.txt, `docs/working/research-2026-12-23-write-guard-write-detection.md:179-186`

---

## Claim 10: C1, C2 and the invariant: "A write the pattern recognises today stays recognised, apart from the three misreadings. The guard's two suites (138 tests) pass on a patched scratch copy"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:97-99`, `docs/working/research-2026-12-23-write-guard-write-detection.md:124-126`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers writes by the commands the pattern names, including after a path, a wrapper or a continued line; the `=2/` path is Claim 3, and programs whose own name begins with `install-` or `rsync-` are Claim 12.

138 passed, 0 failed, exit 0. Claim 9's reference comparison shows that the patched copy differs from today only by the three lookaheads, so no other kind of recognised write is lost. The continued-line cases that the first version lost are kept: `python3 \` and `sed \` with the flag first on the next line are hard on both guards. On record, 0 commands are newly stopped and 0 freed ones have a protected target (paraphrased — no quote available because the evidence is test output and counts).

**Evidence:** LOGS/bats.txt, LOGS/try2.txt, LOGS/crit.txt, LOGS/p1.txt

---

## Claim 11: Decision 1's and decision 2's tables

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:135-174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count in both tables and the text below them; the rows that hold judgments (decision 1, rows 7, 8, 10 and 11) were not measured by the study either.

- Decision 1: 55, 3 and 5 marked. 49, 3 and 4 with 30 hard. 49, 3 and 4 as ask only. 6, 2 and 1. 180, 136 and 9. 1,297, 3 and 143 with the write test dropped. 3 of 49 is 1 in 16.
- Decision 2: A 35 and 13, B, C and D 40 stops, with 3, 3 and 0 inline scripts lost. E 60 and 445. G2 removes 22 and 12 here, which agrees with "19 or more" and "10 or more".
- "N and G ... free 40 more": 53 less 13 is 40.

(paraphrased — no quote available because the evidence is counts over private records)

**Evidence:** LOGS/rules.txt, LOGS/narrow.txt, LOGS/bcd.txt, LOGS/p1.txt

---

## Claim 12: The bypass table: what the change opens is "a write the guard cannot see, stopped today only because of a misread word: ... a script run by path beside `install.sh`"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:237`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers all rows, which were run or counted and hold, and one member the first row leaves out; that `install-sh` and `rsync-ssl` copy files is general knowledge, as neither is installed here.
**Legibility-target:** for-author
**Severity:** Low

The row speaks of a write that stands beside a misread word. The change also frees programs whose own name is the "misread" word and which write to their arguments:

| Command, on `~/.claude/settings.json` | Old | Patched |
|---|---|---|
| `./install-sh -m 644 a ...` (the copy script shipped with autoconf projects) | hard | none |
| `rsync-ssl a ...` (the wrapper shipped with rsync) | hard | none |
| `./install.sh ...` | hard | none |

Here the word is the writing program itself, not a bystander. The cause is the `-` and `.` in the pick's lookahead, `(?![.\-/]\w)` (`:181`). No freed recorded command runs a program of this kind, so the counts and the decision do not change.

The other rows hold: bundled flags with no other write are 5 calls, none with a protected target, and every "stopped, as today" row was run.

Correction: add to the first row "or a program whose own name starts with one of the four words, such as `install-sh` or `rsync-ssl`".

**Evidence:** LOGS/p1.txt (probes, and "freed commands that run an install.* or the like": none), LOGS/crit.txt

---

## Claim 13: "in this repo no interactive session loads a checkout's `skills/x/SKILL.md` before it is merged and released. One reader does", and candidate 4's exception covers the links the README describes ("hence its 'unless'")

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:199`, `docs/working/research-2026-12-23-write-guard-write-detection.md:204-205`, `docs/working/research-2026-12-23-write-guard-write-detection.md:282`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Claude Code sessions, for which the first sentence holds, and the README's links; does not establish that anyone here uses another tool or such a link.
**Legibility-target:** for-author
**Severity:** Medium

The text rightly says that an edit is live at once where "another tool" is linked to a checkout and that the README describes such links. But the exception that is meant to cover this names only `.claude/` folders:

> unless it is under `.claude/`, or any `.claude/` folder (the config folder, or a project's own) links to it (`:199`)

The links the README describes are not in a `.claude/` folder:

```bash
# README.md:84
ln -s ~/claude-workflows/skills    /path/to/project/skills
```

So candidate 4, and the condition item 3 of "For the dev cycle" asks to show the owner, would let an Edit through on exactly the linked checkout the sentence warns about. For the same reason "no interactive session" holds for Claude Code only. `AGENTS.md:24` tells other tools to "read the skill file" from `skills/`, and a tool started in this repo reads the checkout's copy.

Correction: say "no Claude Code session" at `:204`. At `:199`, `:205` and `:282`, either widen the condition to "or any project links to it", or state that links for other tools (`README.md:84`) stay uncovered.

**Evidence:** `README.md:77-101`, `AGENTS.md:24`, `docs/working/research-2026-12-23-write-guard-write-detection.md:199`, `docs/working/research-2026-12-23-write-guard-write-detection.md:282`

---

## Claim 14: The installed skills are a root-owned copy, and `test/skills/generate-reports.bash` "runs the checkout's file as a system prompt, with restricted tools"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:204`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this container's install and the script's default arm; the script was read, not run, since it calls a live model.

```bash
# test/skills/generate-reports.bash:146, and the claude_args lines of its generate function
SKILL_FILE="$SCRIPT_DIR/../../skills/${SKILL}/SKILL.md"
claude_args+=(--system-prompt-file "$SKILL_FILE")
claude_args+=(--strict-mcp-config --restricted --safe-mode)
```

(excerpts; the enclosing function continues to the run and its checks — read up to the call)

It is the only script under `scripts/`, `test/` and `devcontainer-config/` found to pass a checkout's `SKILL.md` to `claude -p`. `~/.claude/skills` links to `/opt/claude-workflows/skills`, owned by root and mode 0555. `README.md:21` says the bare-host entries are "copies, not symlinks".

**Evidence:** `test/skills/generate-reports.bash:146`, `README.md:17-23`, `devcontainer-config/link-claude-home.sh:50`

---

## Claim 15: "A self-merged build cannot change a `SKILL.md`, which needs the owner's merge; a skill's reference files it can."

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:204`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the self-merge floor's answer for four paths; does not cover the brief's `Paths:` line, and files below `skills/dev-cycle/` are an exception (that folder holds only its `SKILL.md` today).

| Path | Floor |
|---|---|
| `skills/code-review/SKILL.md` | refused, instruction file |
| `skills/code-review/references/rubric.md` | passes |
| `skills/ai-personas-critique/personas.md` | passes |
| a file below `skills/dev-cycle/` | refused, gate code |

```bash
# scripts/lib/dev-cycle-read.sh:681
INSTRUCTION_FILE='^(claude|agents?|gemini)(\.[abcdefghijklmnopqrstuvwxyz0123456789_-]+)?\.md$|^skill\.md$'
```

**Evidence:** LOGS/floor.txt, `scripts/lib/dev-cycle-read.sh:681`, `scripts/lib/dev-cycle-read.sh:1064`, `scripts/lib/dev-cycle-read.sh:1091-1108`

---

## Claim 16: Q-515's options, and the table of how each choice fares

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:129`, `docs/working/research-2026-12-23-write-guard-write-detection.md:210-219`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match with the open question and the counts; "contradicts the direction" and "natural extra line" are judgments.

The question reads: [1] "The guard no longer asks about files the Write and Edit tools put in those two folders", [2] "The guard keeps its outright refusals and drops every ask", [3] "No change" (`docs/working/questions.md:421-423`). Under [2] only hard stops count, and 51 of the 53 are hard. Under [1] and [3] the shell rules stay as they are, so 53 holds. The ranges 6 to 180 and 30 or 31 match decision 1's rows.

**Evidence:** `docs/working/questions.md:406-430`, LOGS/try2.txt, LOGS/rules.txt

---

## Claim 17: Acceptance criteria 1 and 3: what no longer matches, and the example commands on both guards

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:223`, `docs/working/research-2026-12-23-write-guard-write-detection.md:225-226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each example through `bash_targets` on both guards; the soft examples stop only in a marked session, and Python's `>>=` before a digit still counts as a write, since the first `>` is followed by another `>`.

| Examples | Old | Patched |
|---|---|---|
| `cat .../SKILL.md \| head -c 100`; a search naming `install.sh` and `CLAUDE.md`; `awk 'NR>=2' CLAUDE.md` | soft | none |
| `awk 'NR>=2'` on `~/.claude/settings.json` | hard | none |
| `/usr/bin/python3 -c`, both `install` forms, `awk` with a real redirect, `echo x >=CLAUDE.md` | soft | soft |
| The hard cases of `:226`, both continued-line forms included | hard | hard |

The "no opinion" cases fail on the old guard, so they pin the change (paraphrased — no quote available because the evidence is run output).

**Evidence:** LOGS/crit.txt, LOGS/p1.txt

---

## Claim 18: Acceptance criterion 2: the four timed cases, and what is said of `bash_payload`

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:224`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four cases sent to both guards as whole hook calls; does not establish the times under a parallel suite run.

All four are denied in 0.1 s on the patched copy and run past 5 s on the old guard. The helper does pass the command as one argument:

```bash
# test/hooks/guard-trusted-writes.bats:58-61
bash_payload() {  # $1 = command, $2 = session id (default: clean)
  jq -n -c --arg c "$1" --arg s "${2:-clean}" \
    '{"session_id":$s,"tool_name":"Bash","tool_input":{"command":$c}}'
}
```

With an argument of 131,072 bytes, `jq` fails with "Argument list too long". With 120 KiB and a second line it works. An empty payload is a JSON error, on which `main()` defers, so the guard would give a fast "no opinion" as the document says.

**Evidence:** LOGS/crit.txt, `test/hooks/guard-trusted-writes.bats:58-61`

---

## Claim 19: "refusals per 1,000 shell commands have not fallen from about 6.5 (446 in 68,255) to near 5.8"

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:251`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic for hard matches; does not establish that a later month's work is comparable.

446 / 68,255 is 6.53 per 1,000. With 51 hard stops fewer, 395 / 68,255 is 5.79 (paraphrased — no quote available because this is arithmetic on counts).

**Evidence:** LOGS/p1.txt

---

## Claim 20: Statements about the earlier documents, the override log and the open questions

**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:51`, `docs/working/research-2026-12-23-write-guard-write-detection.md:103-104`, `docs/working/research-2026-12-23-write-guard-write-detection.md:280-284`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the no-space research's figures, the A8 deferral, Q-524, Q-515 and the listed files; the failure-pattern entries were checked in the first pass and their text has not changed.

- The no-space research says "about 28 of the 40 would be stopped, 18 of them by the hard rules" for programs that hold a name and a write (its line 169, on the branch).
- The override log's A8 row, dated 2026-09-21, gives as its trigger "the next change to WRITE_PRIMITIVE" (`docs/reviews/override-log.md:121`).
- Q-524 is the open merge of the no-space fix (`docs/working/questions.md:43-46`).
- The files under "Files read" that were tested for existence are all present (paraphrased — no quote available because the claim is about file structure).

**Evidence:** `docs/reviews/override-log.md:121`, `docs/working/questions.md:43-55`, `docs/working/questions.md:406-430`

---

## Claim 21: The document answers each acceptance criterion of the brief

**Location:** `docs/working/briefs/2026-12-23-write-guard-write-detection.md` (Acceptance criteria), `docs/working/research-2026-12-23-write-guard-write-detection.md:1-284`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers criteria 1 to 7 and 9 against the document; criterion 8 (this review) is in progress, and criterion 10 (the brief's status line) is due in the merging change and not yet done.

| Criterion | Answered at |
|---|---|
| 1 counts per form, split by rule and caller | `:40-51` |
| 2 the branch's guard, and what differs on main | `:24` |
| 3 divergent design with the two required candidates | `:120-189` |
| 4 skill files in a checkout | `:70-77`, `:191-206` |
| 5 time on one long line, and the bound | `:79-93` |
| 6 each option under each answer to Q-515 | `:208-219` |
| 7 criteria, bypass families, what would show failure | `:221-252` |
| 9 ends with "For the dev cycle" | `:278-284` |

(paraphrased — no quote available because the claim is about the document's structure)

**Evidence:** `docs/working/briefs/2026-12-23-write-guard-write-detection.md`, `docs/working/research-2026-12-23-write-guard-write-detection.md:278`

---

## Claims Requiring Attention

### Incorrect

None.

### Stale

None.

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-23-write-guard-write-detection.md:12`): "never ... a redirect to a protected name" fails if a folder named `=2` exists. Add that qualifier here and at `:171`. Severity Low.
- **Claim 12** (`docs/working/research-2026-12-23-write-guard-write-detection.md:237`): the opened family also holds programs whose own name starts with one of the four words, such as `install-sh` and `rsync-ssl`. Add them to the row. Severity Low.
- **Claim 13** (`docs/working/research-2026-12-23-write-guard-write-detection.md:199`): candidate 4's exception covers only `.claude/` links, not the `project/skills` links the README describes. Widen it or state the gap, here and at `:205` and `:282`; say "no Claude Code session" at `:204`. Severity Medium.

### Unverifiable
- **Claim 7** (`docs/working/research-2026-12-23-write-guard-write-detection.md:32`): the hand reading left no record; already settled as Won't-Fix (rubric C6).

## Goal-Alignment Note

- **Success criterion:** A report in the skill's format, with `**Commit:** aee9f856` in its header, saved to the path given last in this prompt.
- **Answered:** yes. The changed counts, the search shape, C1, C2, the bypass table, the acceptance criteria, decision 3's statements, the Q-515 table and the brief's criteria were each checked, by running them where they can run.
- **Out of scope:** the old pattern's 128 KiB times and the "Only the `node/` fix" column were not re-run; the count of transcript files was not repeated.
- **Escalate:** nothing. Claim 13 matters before the owner is offered candidate 4, since the condition to be shown leaves out the links the README describes.
