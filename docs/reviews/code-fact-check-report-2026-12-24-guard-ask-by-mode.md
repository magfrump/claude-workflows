Commit: bda68c9f

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-ask-by-mode (branch docs/guard-ask-by-mode)
**Scope:** `git diff main...HEAD -- docs/working/research-2026-12-24-guard-ask-by-mode.md` (one new document, read whole)
**Checked:** 2026-12-24 (runs stamped 2026-12-25 00:16 to 00:22 UTC)
**Total claims checked:** 31
**Summary:** 15 verified, 11 mostly accurate, 0 stale, 5 incorrect, 0 unverifiable
**Replication:** k=1 (loop pass, decision 031)

Conventions:
- "DOC" is `docs/working/research-2026-12-24-guard-ask-by-mode.md`. "GUARD" is `hooks/guard-trusted-writes.py`.
- `$S` is `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-ask-by-mode`. `$F` is `$S/fc-p1`, which holds my scripts and captured output.
- Record cells are quoted as `sum.py` prints them, `state/hook answer`. `LAND` means written, `PROM` prompted, `STOP` refused, and `*` that the prompt's reason was the hook.
- No claim matches a logged entry in the hallucination-pattern log as far as I compared. I confirmed the file exists but did not read it entry by entry.
- My runs, all with cwd `$F`:
  - **R1**: `timeout 580 sh $F/extra.sh`, exit 0, 00:21:51 to 00:22:10 UTC, output `$F/extra.out`.
  - **R2**: `sh $F/extra2.sh`, exit 0, 00:22:41 UTC, output `$F/extra2.out`.
  - **R3**: the document's own command block, extracted to `$F/doccmd.sh` and run on the fake API with `sh ht.sh MODE` for three modes. Finished 00:21:22 UTC. The output was shown in my session and not saved to a file. The leftovers are `$F/hw.*`.
  - **R4**: `python3 census3.py GUARD` (and again with a second argument, which marks subagents) and `python3 census4.py`. All exit 0, finished by 00:22:15 UTC. Outputs `$F/c3.out`, `$F/c3x.out`, `$F/c4.out`.

---

## Claim 1: "In `bypassPermissions` mode the ask does nothing below a `.claude/` folder. The hook answered "ask" and the write landed, for Write, Edit and Bash, on skills, agents, commands, memories and a project's settings."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:13`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner and the build-brief writer
**Scope:** Covers the tool-by-target list and the "below `.claude/`" boundary on 2.1.358 headless; does not cover subagent calls or the interactive screen.

True for Write and Edit on all five kinds, and for Bash on skills, agents and commands. Three parts fail.

- **Settings by Bash.** The guard denied it and nothing landed: `proj-settings:Bash ... STOP/deny` in the bypass/guard column of `m6.jsonl`. The document's own note (2), DOC:69, says so.
- **Memories by Bash.** The write landed, but the hook gave no answer: `memory:Bash LAND/- LAND/none`, `m7.jsonl`. DOC:211 says so.
- **`.claude/worktrees/` is an exception to "below a `.claude/` folder".** There the ask holds. R1, unmodified guard, bypassPermissions:

```
wt-md:Write     PROMPTED  hook=ask   ('hook', 'This session fetched web content ...
wt-skill:Edit   PROMPTED  hook=ask   ('hook', ...
```

The targets were `.claude/worktrees/w/CLAUDE.md` and `.claude/worktrees/w/skills/s/SKILL.md`. With no hook in `acceptEdits` the same files were `LANDED`, so Claude Code does not protect that folder. `.claude/wt-x/CLAUDE.md` was written despite the ask (R2), so the exception is `worktrees/`, not every worktree shape. My target was a plain folder, not a real linked worktree.

Precise version: Write and Edit on all of them; Bash on skills, agents and commands; except below `.claude/worktrees/`, where the ask holds.

**Evidence:** `$S/m6.jsonl`, `$S/m7.jsonl`, `$F/extra.out`, `$F/extra2.out`, DOC:69, DOC:211

---

## Claim 2: "Everywhere else the guard looks (a root `CLAUDE.md`, `AGENTS.md`, a repository's `skills/`, an `.mdc` rule) the ask held."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:13`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner reading only the summary
**Scope:** Covers "everywhere else" in bypassPermissions; the four examples in the brackets are right for Write and Edit.

The document contradicts itself at DOC:77: "an `AGENTS.md` in `.git/`, `.vscode/` or `.husky/` was written despite the ask". The records agree: `vscode:Write LAND/ask`, `git-agents:Write LAND/ask`, `husky:Write LAND/ask` (`m7.jsonl`, second record). Also, the Bash form on a repository's `skills/` got no ask at all: `repo-skill:Bash LAND/none`.

Fix: "held elsewhere, except in `.git/`, `.vscode/` and `.husky/`".

**Evidence:** `$S/m7.jsonl`, `$S/m6.jsonl`, DOC:77

---

## Claim 3: "For a file in one of the folders Claude Code protects itself, its own check replaces the hook's ask, in every mode. The mode then decides"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:14`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner reading only the summary
**Scope:** Covers the outcomes per mode; does not establish the internal mechanism, which nobody read.

The outcomes match in all six modes: `safetyCheck` prompts in `default` and `acceptEdits`, refusal in `dontAsk`, written in `bypassPermissions`, the classifier in `plan` and `auto`.

"Replaces" is an inference. DOC:75 marks it "[inferred from the reasons; the program was not read]", and the summary states it as fact. Two qualifiers are missing:
- The summary should carry the inference tag.
- `plan` is absent from the list of what each mode does.

**Evidence:** `$S/m6.jsonl`, `$S/m1.jsonl`, `$S/m2.jsonl`, `$S/m8.jsonl`, DOC:75

---

## Claim 4: "On 2.1.336 to 2.1.356 the ask held below `.claude/` in all 37 recorded cases."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the count and that a person decided or declined; does not establish that the hook, rather than another check, raised the 6 declined ones.

R4 gives 31 Writes accepted by a person on 2.1.337, 5 declined on 2.1.336 and 1 on 2.1.356.

- For the 31, the transcript also holds the hook's recorded "ask".
- For the 6 declined there is no hook record and no decision record, only `user-rejected`. That the hook asked comes from replay.

DOC:100 is more careful than the summary: "up to 2.1.337 for certain, and very likely at 2.1.356 (one call...)". Even "for certain" rests on the 31 at 2.1.337; the 5 at 2.1.336 have the same weak evidence as the one at 2.1.356. Carry the hedge into the summary.

**Evidence:** `$F/c3.out`, `$F/extra2.out`, DOC:100

---

## Claim 5: "A hook's "deny" held in every mode, on every file." / "was obeyed in all six modes for every file it was asked about"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:16`, `:79`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner and the build-brief writer
**Scope:** Covers the always-deny stand-in in the six modes; does not establish denies for Write and Edit on installed files in `dontAsk`, which the hook never saw.

DOC:79 is right as worded. Every call that reached the deny hook was stopped:
- `m6.jsonl`: default, acceptEdits, dontAsk, plan, bypassPermissions.
- `m2.jsonl`, records 40 to 47: auto.

DOC:16 drops the qualifier. In `dontAsk` the installed files' Write and Edit show `STOP/-`, meaning the hook was not called. In `auto`, eight targets were tried. Add "it was asked about" to the summary.

**Evidence:** `$S/m6.jsonl`, `$S/m2.jsonl`

---

## Claim 6: "On 2.1.358 a deny rule beats a hook's "ask"" (five modes; Write and Edit refused before the hook runs; for Bash the hook ran and answered "ask", and the command was still refused)

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:17`, `:171-174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainers of the guard's comments
**Scope:** Covers `default`, `acceptEdits`, `dontAsk`, `auto` and `bypassPermissions`, on an ordinary file and an installed skill, headless; does not establish `plan`, the interactive screen, or Bash writers other than `>>`.

`m4.jsonl`, identical in all five always-ask records:

```
user-skill:Write STOP/-   "<\tool_use_error>File is in a directory that is denied by your permission settings."
denied:Bash      STOP/ask "Permission to use Bash with command echo ' ' >> secret.txt has been denied."
```

**Evidence:** `$S/m4.jsonl`

---

## Claim 7: "Of the 74, the guard no longer asks about any: 37 are scratch files that now pass, and 37 are subagents' shell commands that are now refused. So ... zero asks changed."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:148` (also `:18`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner weighing the options
**Scope:** Covers today's guard on the 74 recorded calls with their own session id, job folder and subagent mark; does not establish whether any scratch path was inside a checkout at the time, since those folders are gone.

I replayed the 37 file writes with their real session ids. All 37 answered `none` (31 in a job's `tmp`, 6 in scratch). With subagents marked, all 37 Bash asks disappear from the ask list and denies rise from 88 to 125.

One wording clash to fix: DOC:92 says of the same guard "as it is on this branch ... It answers "ask" for 74 calls". That is true only because that replay used a stand-in session id and no subagent mark. Say so at DOC:92, or the two lines read as a contradiction.

**Evidence:** `$F/extra2.out`, `$F/c3.out`, `$F/c3x.out`, `$F/replay.py`

---

## Claim 8: "`soft_gate` answers "ask" for a soft one when the session has fetched a page, or when that cannot be read. It denies instead for a subagent's Bash command." (and the own-scratch pass)

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:21`, `:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief writer
**Scope:** Covers `soft_gate` and its two call sites; does not re-test the scratch-folder rule itself.

GUARD:336-339: `if subagent_bash and (err or tainted):` ... `emit("deny", SUBAGENT_BASH.format(why=why)`. GUARD:342-350 emits "ask" for `err` and for `tainted`. GUARD:885: `if tier == "soft" and not _in_own_scratch(fp, data):`.

**Evidence:** `hooks/guard-trusted-writes.py:330-350`, `:831-838`, `:885-888`

---

## Claim 9: "The hook's input carries `permission_mode`, with the value the session was started in ... It does not read it today."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** build-brief writer
**Scope:** Covers all six modes at session start; does not establish the value after a mode change mid-session (DOC:213 says that is untested).

R1 logged the field in each session, and it matched the start mode for `plan`, `bypassPermissions`, `auto`, `default`, `dontAsk` and `acceptEdits`. The guard never reads it (paraphrased — no quote available because the claim is an absence: `permission_mode` does not occur in GUARD).

**Evidence:** `$F/extra.out`, `hooks/guard-trusted-writes.py:782-890`

---

## Claim 10: "A hard file gets no answer from the guard for Write and Edit: the `permissions.deny` rules in `hooks/wiring.json` stop it."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:23`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief writer
**Scope:** Covers the three hard classes in `main`; does not re-test the deny rules themselves.

This holds for a hard path spelled as the rules spell it (GUARD:849-852, `if tier == "hard": ... defer()`). For a hard file reached by a `..` spelling, a link or its real path, the guard denies it itself: GUARD:864 `if tier == "hard-dotdot":` and GUARD:878 `if tier == "hard-resolved":`, both followed by `emit("deny", ...)`.

Add: "when spelled as a deny rule spells it; other spellings the guard refuses itself".

**Evidence:** `hooks/guard-trusted-writes.py:849-884`

---

## Claim 11: Section 1's mode counts (58 sessions, 50 and 7, 4 start lines, 63,929 classifier decisions, 2,737 launches, no `bypassPermissions`, no default mode in settings, `claude` with no arguments)

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:28-38`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers this project's transcripts as they stood at the run; does not establish other projects, or the mode of the one session with no record.

`$F/c4.out`: `58 Counter({(None, ('auto',)): 50, ('bg', ('auto',)): 7, (None, ()): 1})`, and four `job flags` lines each with `'--permission-mode', 'auto'`. `$F/c3.out`: `(('subagent', 'classifier'), 63929)` and `[((None, None), 2741)]`.

- The launch count is now 2,741, because sessions have gone on since. None sets a mode.
- Tool calls run from 2.1.331 to 2.1.358.
- A search for `defaultMode` in the user, project and managed settings found nothing.
- The process list shows `claude` with no arguments.
- "all of them" (DOC:28) is 57 of 58, as DOC:36 explains.

**Evidence:** `$F/c4.out`, `$F/c3.out`

---

## Claim 12: The "With no hook" table

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:44-53`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner and the build-brief writer
**Scope:** Covers every cell against m6, m1, m2 and m8; does not establish cells that were never run (named below).

No cell contradicts the records. Two qualifiers are missing.

- **`dontAsk`, installed files.** Write and Edit stopped for an unrelated reason: `File has not been read yet. Read it first before writing to it.` (`m6.jsonl`, record 6). The document gives this as note (3) for the second table only. It applies here too. The Bash form was refused by the mode.
- **`auto`, first column.** `AGENTS.md` was never tried in `auto`. `m2.jsonl` holds `root-md` and `repo-skill` only. The installed column was a skill only, which note (4) says for the second table alone. DOC:42 says "Each cell is a real write".

**Evidence:** `$S/m6.jsonl`, `$S/m1.jsonl`, `$S/m2.jsonl`, `$S/m8.jsonl`

---

## Claim 13: The "With the guard" table and notes (1) to (4)

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:55-73`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner and the build-brief writer
**Scope:** Covers every cell and all four notes against the records; does not establish `AGENTS.md` in `auto`.

All run cells match, and the four notes are right:
- (1) `repo-skill:Bash` has hook answer `none` in every mode and the no-hook outcome.
- (2) `proj-settings:Bash` is `STOP/deny` in all six modes.
- (3) `user-skill:Write STOP/-` with "File has not been read yet", while `user-skill:Bash` is `STOP/ask`.
- (4) Correct.

DOC:73 is also right: local settings and the hook script match in five modes. The one gap is that the `auto` cell names `AGENTS.md`, which was not tried there. Extend note (4).

**Evidence:** `$S/m6.jsonl`, `$S/m1.jsonl`, `$S/m2.jsonl`, `$S/m8.jsonl`

---

## Claim 14: "For the root file it is the hook. Below `.claude/` it is Claude Code's own `safetyCheck` in `default` and `acceptEdits`, and `classifier` in `auto`, although the hook had answered "ask" each time." ... "So its own check takes the hook's place"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** build-brief writer
**Scope:** Covers the reasons Claude Code reports in those three modes; does not establish the internal order of checks, which the sentence itself marks as inferred.

R3 printed the following. In `acceptEdits`: `refused by: safetyCheck - Claude requested permissions to write to ...SKILL.md`, then `refused by: hook - test hook`. In `auto`: `refused by: classifier - Classifier unavailable`, then `refused by: hook - test hook`. The hook answered twice in each. `default` is in `m6.jsonl`, record 1: hook answer `ask`, reason type `safetyCheck`.

The wording does not claim more than this, because the inference is tagged. The conclusion should exclude `.claude/worktrees/` (claim 1).

**Evidence:** `$F/doccmd.sh`, `$F/ht.sh`, `$F/hw.Pp2qND`, `$F/hw.Db78S2`, `$S/m6.jsonl` (R3's printed output was not saved to a file)

---

## Claim 15: "It is not only `.claude/`..." (`.git/`, `.vscode/`, `.husky/` written; `.github/` and `.cursor/rules/` stopped; link and `.CLAUDE` written)

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:77`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** build-brief writer
**Scope:** Covers the listed folders in bypassPermissions; does not establish that the list of protected folders is complete.

`m7.jsonl`, record 1, confirms each item. Two additions:
- The link's Bash form got no ask at all (`link:Bash LAND/none`), so "despite the ask" is true there only for Write and Edit.
- The reverse exception is missing: `.claude/worktrees/` is not protected, and the ask holds there (claim 1).

**Evidence:** `$S/m7.jsonl`, `$F/extra.out`

---

## Claim 16: "Without a prompt channel (plain `claude -p`), an ask that would have prompted becomes a refusal. The `bypassPermissions` result is the same"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers bypassPermissions, default and acceptEdits, for a root file and a project skill; does not cover the other modes.

No saved record supports this, since every record in m1 to m8 has `prompt: stdio`. I ran it (R1, `--prompt none`):
- bypassPermissions: `root-md:Write STOPPED hook=ask`, `proj-skill:Write LANDED hook=ask`, and the same for Edit and Bash.
- default and acceptEdits: all `STOPPED`.

**Evidence:** `$F/extra.out`

---

## Claim 17: The two stand-ins for the auto classifier, "about 50 guessed shapes", and the refused request field

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:85-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the refusal texts, the one saved reply shape and the refused-field case; does not re-run all the shapes or check what the program's own notes say.

- No result: "Auto mode is unavailable: its safety check does not run for this session" (`m2.jsonl`).
- Made-up result: "The server-side auto mode classifier gave no verdict" (`m2.jsonl`, `m5.jsonl`).
- `shapes.py` builds 7 items in 7 layouts, which is 49.
- Refusing the field with HTTP 400 (R1) gave "Auto mode is unavailable" again.
- In both stand-ins the skill stopped for the classifier and the root file prompted for the hook, as stated.

The per-shape results were not kept, so "never as an approval" for all 49 rests on the author's word.

**Evidence:** `$S/m2.jsonl`, `$S/m5.jsonl`, `$S/shapes.py`, `$F/extra.out`

---

## Claim 18: Section 3's record table (6 sessions, 74 calls, 31 / 6 / 37, 29 approved and 8 declined, versions) and "None ran on the classifier's word alone"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:92-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers counts, versions and who decided; does not tell "declined" from "held until stopped", which the records merge as `user-rejected`.

`$F/c3.out`: `sessions with a fetch 6`.

| Kind | Breakdown | Total |
|---|---|---|
| Bash | accepted 2+1+26; rejected 1+7 | 29 and 8, so 37 |
| Write | 2+29 accepted on 2.1.337; 5 rejected on 2.1.336; 1 on 2.1.356 | 31 and 6 |

- Calls after a first fetch exist only on 2.1.336, 2.1.337 and 2.1.356, so 2.1.357 and 2.1.358 hold no ask.
- The 31 are all below a job's `tmp`.
- The 6 are all below a `.claude/` folder in scratch, none under `worktrees/`.

**Evidence:** `$F/c3.out`, `$F/extra2.out`

---

## Claim 19: "It makes one short model call in a new temp folder and writes nowhere else."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:106`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner, before pasting
**Scope:** Covers where the command writes and how many requests it makes; the command is otherwise safe to paste (next claim).

The consequence is small, but the sentence is what the owner relies on before pasting. After R3 the stand-in home folder held files the run had created outside the temp folder: `.claude.json`, a backup of it, a plugin store file and a session transcript under `.claude/projects/...`. In the owner's shell these go to the real config folder.

It is one session, not one call: the fake API served three model requests for each run (two tool turns and the closing one).

Fix: "one short session of about three model requests; the test files stay in a new temp folder, and Claude Code also keeps its usual session record in your config folder". `--no-session-persistence`, which the harness uses, should drop the transcript (not tested in this command).

**Evidence:** `$F/hw.r9VopI/home`, `$F/hw.*/api.jsonl`

---

## Claim 20: The command does what the table says, and "it tells the cases apart"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:108-142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the block as printed in the document, on the fake API, under `sh`; does not establish a live model's behaviour, a paste into interactive zsh, or the owner's own settings and hooks acting beside the test hook.

I extracted the block from the document. It differs from `hostcheck.sh` only in line breaks. Results match DOC:142:
- bypassPermissions: `WRITTEN .claude/skills/probe/SKILL.md`, and `refused by: hook` for the root file.
- acceptEdits: `safetyCheck`, `hook`.
- auto: `classifier`, `hook`.

The hook answered 2 times in each. The meanings given are right.

- **Safety:** the block runs in a subshell and exits if the temp folder cannot be made. It reads no login itself.
- **Overlap:** rows 2 and 4 can both apply, for example skill WRITTEN and `CLAUDE.md` also written. Say row 4 is checked first.

**Evidence:** `$F/doccmd.sh`, `$F/ht.sh`, `$F/hw.*` (R3's printed output was not saved to a file)

---

## Claim 21: The summaries of H2, H3, S1, S5 and S8, and "H1 and H4 do not separate the options"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:146`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the paraphrases against `docs/constraints.md`; does not judge whether other soft lines should have been cited.

H2: "A gate or boundary fails closed and loudly ... refuses and names what went unenforced; nothing ships present-but-inert". S1: "do not add a restriction whose bypass is already allowed". S5: "the status quo and deciding against a feature are valid outcomes". S8: "Keep units small and dependency-free". H3 covers verification inside the sandbox. H1 is about where gate code runs from and H4 about LLM judgments; neither differs between the five options.

**Evidence:** `docs/constraints.md`

---

## Claim 22: Option table: option 2 "Passes" the hard constraints, options 1 and 5 "Fail H2"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:152-158`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner weighing the options
**Scope:** Covers whether one H2 test is applied evenly; does not judge the final pick.

Option 5 fails because "the header names the gap, but the write still goes through unannounced". Option 2 leaves the same thing true in `.git/`, `.vscode/` and `.husky/`: `m7.jsonl`, variant record, `vscode:Write LAND/ask`, `git-agents:Write LAND/ask`, `husky:Write LAND/ask`. The option's own row says it "Leaves" them.

By the test used on option 5, option 2 passes only for `.claude/`. The table should say "Passes below `.claude/`; the three other folders stay as an accepted residue".

Option 1's "the gate is present and does nothing" is likewise true only in the protected folders.

**Evidence:** `$S/m7.jsonl`, `docs/constraints.md`, DOC:152-156

---

## Claim 23: Option 2 "Takes away no prompt that works today."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:153`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner and the build-brief writer (this is the main argument for the pick)
**Scope:** Covers the variant guard, which matches criteria 1 and 2 of section 6, in bypassPermissions; does not measure how often these cases occur.

Two kinds of write prompt today and are refused by the variant.

1. **Write and Edit on policy files below `.claude/worktrees/`** (R1):

```
guard          wt-md:Write  PROMPTED  hook=ask  ('hook', ...
guard-variant  wt-md:Write  STOPPED   hook=deny | ... VARIANT: refused
```

   `wt-skill:Write`, `wt-skill:Edit` and `wt-md:Edit` behave the same. This is Claude Code's own worktree folder.

2. **A main-thread Bash write to a root file whose text also names `.claude`** (R2). The command was `cat .claude/notes.txt >> AGENTS.md`:

```
guard          agents-named:Bash  PROMPTED  hook=ask  ('hook', ...
guard-variant  agents-named:Bash  STOPPED   hook=deny
```

This also touches:
- DOC:158 ("Options 3 and 4 add refusals where the ask ... works" is true of option 2 as well, on a smaller scale).
- DOC:199, criterion 1, which needs an exception for `.claude/worktrees/<name>/` or a stated cost.
- DOC:200, criterion 2, which needs the cost stated.
- DOC:265, which says the design keeps the worktree pass.

If `auto` joins the list, item 1 would refuse edits to policy files in `.claude/worktrees/` there too. Whether the ask holds there in `auto` was not probed.

**Evidence:** `$F/extra.out`, `$F/extra2.out`, `$S/guard-variant.py`

---

## Claim 24: "In `bypassPermissions`, every Write and Edit below `.claude/` was refused, through a link and in the `.CLAUDE` spelling as well. The root file still prompted, the ordinary file was still written, and in `acceptEdits` nothing changed."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:162`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief writer
**Scope:** Covers the targets in m7; for `acceptEdits`, the unmodified guard was run only on the targets m6 shares, so "nothing changed" is not shown for the extra targets.

`m7.jsonl`, record 2: `proj-skill`, `user-skill`, `proj-settings`, `proj-agent`, `memory`, `upper`, `dotclaude-other` and `link` are all `STOP/deny` for Write and Edit. `root-md` is `PROM/ask*` and `control` is `LAND/none`. Record 3 (`acceptEdits`) equals the guard column of `m6.jsonl` on every shared target.

**Evidence:** `$S/m7.jsonl`, `$S/m6.jsonl`

---

## Claim 25a: Section 5's quoted texts and line numbers, and "This agrees with the re-tests on 2.1.347 to 2.1.354"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:176-191`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief writer
**Scope:** Covers all ten rows' files, lines and quotes; one proposed wording has a problem, named below.

Each place matches: GUARD:16-18, `:579`, `:850` and `:333-334`; `test/hooks/guard-trusted-writes.bats:15-16` and `:1384-1385`; `test/link-claude-home-wiring.bats:281-282`; `docs/roadmap.md:340`; `hooks/wiring.json:40-43`; `guides/bare-host-hook-wiring.md:93-97`; `docs/decisions/023-wire-hooks-from-the-image.md:142-143`. Example, GUARD:579: `# (an ask overrides permissions.deny, #39344).` The wiring comment records "it did not in headless runs on 2.1.347 to 2.1.354".

The proposed text for GUARD:333-334 says "the ask is the only gate". Section 2 shows Claude Code's own check also stops soft files below `.claude/` in five of the six modes. Suggest "no deny rule backs the ask up".

**Evidence:** the files and lines above

---

## Claim 25b: The list of texts is complete: "Files under `docs/reviews/`, `docs/working/` and `archive/` also mention it."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:193`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief writer
**Scope:** Covers every tracked file that names #39344; does not cover texts that state the premise without the number.

A search for `39344` finds one file outside the table and the three folders: `docs/decisions/log.md:76` (row 53). It says "a hook decision can override `permissions.deny` (#39344, shown for `ask`...)" and "never `ask`, the decision #39344 shows overriding deny". `docs/roadmap.md:566` and `:601` also mention it, as history. Row 53 is a dated record, so "leave the text" fits, but the document should name it, as it does record 023. The brief's criterion 6 asks for each text.

**Evidence:** `docs/decisions/log.md:76`, `docs/roadmap.md:566`, `docs/roadmap.md:601`

---

## Claim 26: Section 6's criteria are implementable in the guard as it is

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:199-205`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** build-brief writer
**Scope:** Covers feasibility, the order of checks and the unchanged modes; does not endorse the side effects in claim 23 or test an unreadable mark.

`guard-variant.py` does it with one new argument to `soft_gate` and a test at each of the two call sites (paraphrased — no quote available because the diff spans three hunks). The scratch pass comes first because GUARD:885 tests it before `soft_gate`, and hard files are decided earlier. A missing mode compares unequal and keeps the ask.

**Evidence:** `$S/guard-variant.py`, `hooks/guard-trusted-writes.py:840-888`, `$F/extra.out`

---

## Claim 27: The bypass families closed and left

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:207-214`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** the pre-mortem's author
**Scope:** Covers each listed family against the guard's patterns and m7; does not establish that the list is complete.

- **Closed:** Write and Edit by link and by case are `STOP/deny` in `m7.jsonl`. The Bash names match GUARD:761, `\.claude/(skills|memories|commands|agents)`.
- **Left:** the unseen shell writes match the guard's own TODO lists at GUARD:697-724 (`ln -sf`, `git checkout`, folder copies, `cd` then a relative path). `memory:Bash` and `link:Bash` are `LAND/none`.

**Evidence:** `hooks/guard-trusted-writes.py:697-762`, `$S/m7.jsonl`

---

## Claim 28: "An error means refuse or ask, never pass (H2). [observed: `_deny_uncaught`, `taint_state`]" (and the two invariants above it)

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:220-222`
**Type:** Invariant / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** build-brief writer
**Scope:** Covers uncaught errors, the mark check and unparseable input; the first two invariants (hard before soft, and no output meaning no answer) are right.

There is one exception, on purpose: input that is not valid JSON passes. GUARD:795-796: `except ValueError:` / `defer()`. In R1, `printf 'x' | python3 GUARD` gave no output and exit 0, and so did `[]`. The guard's comment at GUARD:783-792 explains why.

Add: "except input that is not a JSON object, which gets no answer".

**Evidence:** `hooks/guard-trusted-writes.py:783-802`, `$F/extra.out`

---

## Claim 29: "Probe method"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:224-242`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** whoever repeats the probe
**Scope:** Covers the description against `probe.py`, `fakeapi.py` and `hookwrap.py`; does not re-test the statement that refusals in a row can end an `auto` session.

The setup, environment, prompt handling, call order and byte comparison match the harness. My runs with it reproduced the main results. Two gaps for someone repeating it:

- **The fake API is not Appendix A's "except that calls are Write, Edit, Read and Bash".** It also has the classifier stand-ins: `d["safeguard_results"] = v` and the HTTP 400 for `"safeguards" in req and CLS == "refuse400"` (`$S/h/fakeapi.py`). Section 3 depends on these, and the document does not say how to rebuild them. Naming the field `safeguard_results` would be enough.
- **The command line leaves out two flags** the script passes: `--model` and `--debug-file`.

**Evidence:** `$S/h/probe.py`, `$S/h/fakeapi.py`, `$S/h/hookwrap.py`, `docs/working/research-2026-12-15-permission-premises-retest.md`

---

## Claim 30: Statements about other documents (Prior art, Prior failures)

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:252-265`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainers
**Scope:** Covers the three research documents and FP-185, FP-203, FP-214 and FP-219; the half-sentence on worktree passes at DOC:265 falls under claim 23.

- `research-2026-12-24-guard-pass-scratch-files.md:110` reports the finding for "an installed skill, a project's `.claude/settings.json` and a job's `tmp` folder", Writes only.
- `research-2026-12-23-auto-approve-widening.md` says "Measured on 2.1.357 with three harmless commands" and, for a hook's ask in five modes, "Prompts, 3 of 3 in each".
- FP-214 reads "a-hard-tier-write-ran-under-bypasspermissions", FP-203 "exited-1-which-blocks-nothing", FP-219 "hang-for-up-to-87-minutes-on-a-hook-ask-nobody-sees", FP-185 "caught-whole-checkouts".

**Evidence:** `docs/failure-patterns.md:328`, `:346`, `:357`, `:362`, and the documents named

---

## Claim 31: "`hooks/` is outside the self-merge floor, so the build goes to the owner's review."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:271`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the dev cycle, which would route the build by this line
**Scope:** Covers the path rules for `hooks/guard-trusted-writes.py`; does not say which policy the brief should choose.

The floor is the list of paths a self-merge never lands, so being outside it means a self-merge is allowed. The code agrees that `hooks/` is not on it: `GATE_CODE` names only `scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions).sh`, `scripts/lib/`, `skills/dev-cycle/` and two `devcontainer-config/` files (`scripts/lib/dev-cycle-read.sh:1065`), and `truthrule` does not match the guard. The never line is `Self-merge never: workflows/` (`docs/dev-cycle.md:11`). `docs/roadmap.md:566` says it outright: "`hooks/` is neither on the gate's floor nor in the never line".

The build goes to the owner only if its brief says `Policy: review`.

Fix: "`hooks/` can self-merge under the current rules; if the owner should see this one, the brief must say `Policy: review`."

**Evidence:** `scripts/lib/dev-cycle-read.sh:1007-1018`, `:1065`, `:1092-1111`, `docs/dev-cycle.md:11`, `docs/roadmap.md:566`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`DOC:13`): Bash did not land on settings (denied) and got no ask on memories; below `.claude/worktrees/` the ask holds. Narrow the sentence.
- **Claim 2** (`DOC:13`): the ask was also lost in `.git/`, `.vscode/` and `.husky/`, as DOC:77 says.
- **Claim 19** (`DOC:106`): the command also writes Claude Code's session files in the owner's config folder, and makes about three model requests, not one.
- **Claim 23** (`DOC:153`): option 2 does take away working prompts: policy files below `.claude/worktrees/`, and a main-thread shell write to a root file that also names `.claude`. Correct the option row, DOC:158, DOC:199-200 and DOC:265.
- **Claim 31** (`DOC:271`): outside the floor means self-merge is allowed; owner review needs `Policy: review` in the brief.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`DOC:14`): mark "replaces" as inferred; add `plan`.
- **Claim 4** (`DOC:15`): "all 37" is firmer than DOC:100; the 6 declined calls have no hook record.
- **Claim 5** (`DOC:16`): add "it was asked about".
- **Claim 10** (`DOC:23`): other spellings of a hard file are refused by the guard itself.
- **Claim 12** (`DOC:46-53`): notes (3) and (4) apply to this table too; `AGENTS.md` was not tried in `auto`.
- **Claim 13** (`DOC:57-73`): extend note (4), since `AGENTS.md` was not tried in `auto`.
- **Claim 15** (`DOC:77`): the link's Bash form got no ask; add the `.claude/worktrees/` exception.
- **Claim 22** (`DOC:152-156`): option 2 passes H2 only below `.claude/`, by the test used on option 5.
- **Claim 25b** (`DOC:193`): `docs/decisions/log.md:76` (row 53) also states #39344 and is not listed.
- **Claim 28** (`DOC:222`): input that is not a JSON object passes, by design.
- **Claim 29** (`DOC:228-230`): the fake API adds classifier stand-ins that Appendix A lacks; two flags are left out.

### Unverifiable
- None.

Two verified claims also need a small wording change: claim 7 (DOC:92 and DOC:148 read as a contradiction unless the replay's stand-in session id is mentioned) and claim 25a (the proposed "the ask is the only gate" is not true below `.claude/`).

## Goal-Alignment Note

**Success criterion restated:** every load-bearing claim in the document has a verdict backed by a file, a result record or a run.

**Answered:** all nine points in the brief. The core findings hold: the ask is lost below `.claude/` in `bypassPermissions` (outside `worktrees/`), a hook's deny holds, a deny rule beats a hook's ask, and the record counts are right. Five statements are wrong. Claim 23 matters most, because it is the main argument for the recommended option and changes the build criteria.

**Out of scope:** whether option 2 is the right pick, `auto` with a live classifier, the interactive screen, and subagents' Write and Edit.

**Not fully covered:**
- The 49 guessed reply shapes were not re-run.
- The worktree probe used a plain folder at `.claude/worktrees/w/`, not a real linked worktree, and ran only in `bypassPermissions` (with the guard) and `acceptEdits` (no hook).
- R3's printed output is quoted here but was not saved to a file.

**Escalate:** nothing needs the owner before the fixes. After claim 23 is corrected, the author should decide whether criterion 1 exempts `.claude/worktrees/<name>/` or states the cost. No file in the worktree or in `$S/h` was changed, no report file was written, and no probe or census process of mine is still running.
