Commit: 381daa7d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-ask-by-mode
**Scope:** `git diff main...HEAD -- docs/working/research-2026-12-24-guard-ask-by-mode.md` (one new document, read whole)
**Checked:** 2026-12-24 (runs 2026-12-25 01:25 to 01:27 UTC)
**Replication:** r3 of 3
**Total claims checked:** 33
**Summary:** 25 verified, 6 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

**Abbreviations**
- `DOC` = `docs/working/research-2026-12-24-guard-ask-by-mode.md`
- `GUARD` = `hooks/guard-trusted-writes.py`
- `$S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-ask-by-mode`

**Provenance of my own runs.** All ran in cwd `$S/fc-g3`, all exited 0, and all outputs are kept there. Installed version in every run: 2.1.358.

| Id | Command | UTC | Output |
|---|---|---|---|
| E1 | `timeout 580 bash run.sh` | 01:25:21 to 01:25:28 | `$S/fc-g3/run.out` |
| E2 | `timeout 400 bash other.sh` | 01:25:29 to 01:25:32 | `$S/fc-g3/other.out` |
| E3 | `timeout 170 bash checks.sh` | 01:25:54 to 01:26:04 | `$S/fc-g3/checks.out` |
| E4 | `timeout 500 bash run2.sh` | 01:26:47 to 01:27:07 | `$S/fc-g3/run2.out` |
| E5 | `cd $S/fc-f3/c && timeout 100 python3 jobs.py` | about 01:24 | printed only; same input and script as supplied |

Limits:
- I re-ran a sample of table cells and compared the rest with the supplied records.
- I started no census and no full replay. The replay counts rest on `$S/fc-f1/c37f.txt`.
- I did not open the earlier reports under `docs/reviews/`.
- `docs/reviews/hallucination-patterns.md` was read (entries cut at 250 characters). No claim matches a logged pattern, and nothing new belongs there.

---

## Claim 1: "In `bypassPermissions` mode the ask does nothing below a `.claude/` folder ... The same is true in `.git/`, `.vscode/` and `.husky/`, and for a `.mcp.json` or a `.git` file in a checkout ... the ask held."

**Location:** `DOC:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner and the author of the build brief
**Scope:** Covers the listed files by Write and Edit, and Bash on skills, agents and commands, headless, main conversation; does not establish subagent calls, the interactive screen, or an installed skill in a config folder not named `.claude` (there the Write/Edit ask held: `$S/fc-f1/r2.txt`, `pmcfg.py bypassPermissions guard`).

My run: `proj-skill:Write LANDED hook=ask`, `user-agent:Bash LANDED hook=ask`, `proj-settings:Edit LANDED hook=ask`, against `root-md:Write PROMPTED hook=ask ('hook'` (`$S/fc-g3/run2.out`, "present guard, bypassPermissions"). Checkout files: `wt-husky`, `wt-vscode`, `wt-mcp` and `wt-real` (a real linked worktree's `.git`) all `LANDED hook=ask` (`$S/fc-g3/run.out`). Memory, `.git/`, `.vscode/`, `.husky/`, `.github/` and `.mdc` agree in `m7.jsonl` column 1 (paraphrased — no quote available because it is a table of about 50 result cells).

**Evidence:** `$S/fc-g3/run2.out`, `$S/fc-g3/run.out`, `$S/m7.jsonl`, `$S/v3/out.txt`

---

## Claim 2: "The cause is where the file is ... its own check in `default` and `acceptEdits`, the classifier in `plan` and `auto`, and the mode in `dontAsk`."

**Location:** `DOC:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner
**Scope:** Covers the reported reason for a skill Write in all six modes with the guard asking; does not establish the program's internal order of checks, which the document marks as inferred.

Printed reasons: `prompt: Write safetyCheck` (default, acceptEdits), `denied: mode` (dontAsk), `denied: classifier` (plan, auto), and `LANDED` in bypassPermissions.

**Evidence:** `$S/fc-g3/run.out`

---

## Claim 3: "Every session here with a mode on record runs in `auto`, and there the ask probably holds ... It is not proven on 2.1.358"

**Location:** `DOC:14`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner
**Scope:** Covers the mode records, the log line, the returning ask in `default`, and that the summary is no firmer than section 3; does not establish what `auto` does after a real approval.

The only value found was `1861 "permissionMode":"auto"`; one binary-flagged file was cut short by `rg`, but the census agrees (`Counter({('auto',): 57})` from `census.pkl`). The log line appeared once in each of the six modes, `bypassPermissions` included. The returned ask: `proj-skill:Edit PROMPTED hook=ask ('hook'` (`$S/wt/out.txt`, session-rule run).

**Evidence:** `$S/fc-g3/checks.out`, `$S/fc-g3/run.out`, `$S/wt/out.txt`

---

## Claim 4: "A hook's "deny" held in every mode, on every file it was asked about."

**Location:** `DOC:15`, `DOC:87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the author of the build brief
**Scope:** Covers six modes, headless, main conversation; does not establish subagent calls or files the hook was never reached for.

My 36 calls (six modes, two files, three tools) all read `STOPPED hook=deny`. The wider target set in `m6.jsonl` and `m2.jsonl` shows no deny that landed (paraphrased — no quote available because it is an absence over some 240 cells).

**Evidence:** `$S/fc-g3/run2.out`, `$S/m6.jsonl`, `$S/m2.jsonl`, `$S/m3.jsonl`

---

## Claim 5: "Issue #39344 is not true of 2.1.358. A deny rule beat a hook's "ask" in all five modes tried, for Bash, Write and Edit."

**Location:** `DOC:16`, `DOC:194-199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner; whoever corrects the texts
**Scope:** Covers `Edit(...)` deny rules, headless, in five modes; does not establish `plan`, the interactive screen, or `Bash(...)` rules on 2.1.358.

Write and Edit: `STOPPED hook=- | File is in a directory that is denied by your permission settings`. Bash: `STOPPED hook=ask | Permission to use Bash with command echo ' ' >> secret.txt has been denied`. The same in all five modes. The installed-skill case is in `m4.jsonl`.

**Evidence:** `$S/fc-g3/run2.out`, `$S/m4.jsonl`

---

## Claim 6: "It would have changed none of the recorded asks."

**Location:** `DOC:17`, `DOC:170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the owner
**Scope:** Covers this project's 74 replayed asks; does not establish other machines or repositories.

The supplied replay ends `total 74`. Every Bash row reads `now: deny` (2+1+1+26+7 = 37) and every Write row `now: none` (5+2+29+1 = 37), as the document says.

**Evidence:** `$S/fc-f1/c37f.txt`

---

## Claim 7: "`soft_gate` answers "ask" ... or when that cannot be read. It denies instead for a subagent's Bash command." (with the hard-file and scratch bullets)

**Location:** `DOC:21`, `DOC:23-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the author of the build brief
**Scope:** Covers the guard's answers for marked, unmarked, unreadable and subagent Bash, and the hard and scratch branches by reading; does not establish every hard spelling.

Direct calls gave `marked (0, 'ask')`, `unmarked (0, 'none')`, `unreadable mark (0, 'ask')`, `subagent bash (0, 'deny')`. The scratch pass is `if tier == "soft" and not _in_own_scratch(fp, data):` (`GUARD:884-887`; read to the end of `main`).

**Evidence:** `$S/fc-g3/checks.out`, `GUARD:329-352`, `GUARD:780-893`

---

## Claim 8a: "The hook's input carries `permission_mode` ... It does not read it today. It follows a change of mode"

**Location:** `DOC:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the author of the build brief
**Scope:** Covers all six start modes and the two recorded switches, main conversation; does not establish a subagent's value, which the document says was not probed.

The hook log showed the session's mode in all six runs (`"mode": "plan"` and so on). `rg permission_mode hooks test` finds nothing (paraphrased — no quote available because the claim is an absence). The switches are in the supplied records: `HOOKMODES ['acceptEdits']` after `bypassPermissions -> acceptEdits`, and `('Write', 'bypassPermissions', 'ask')` after the reverse.

**Evidence:** `$S/fc-g3/run.out`, `$S/fc-f3/switch.out`, `$S/fc-f1/r2.txt`, `$S/fc-f2/mk2.out`

---

## Claim 8b: "The second switch works only in a session started with `--allow-dangerously-skip-permissions`."

**Location:** `DOC:22`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** the author of the build brief
**Scope:** Covers the refusal without the flag and success with it; does not establish which other launch forms also allow the switch.

Without the flag the switch fails, and with it it succeeds. But Claude Code's own error names a different flag: "Cannot set permission mode to bypassPermissions because the session was not launched with --dangerously-skip-permissions" (`$S/fc-f1/r2.txt`). So "only" is not what the evidence shows. Precise version: "It was refused in a session started without a skip-permissions flag, and worked with `--allow-dangerously-skip-permissions`."

**Evidence:** `$S/fc-f1/r2.txt`, `$S/fc-f2/mk2.out`, `$S/fc-f3/last.out`

---

## Claim 9: Section 1's counts (58 sessions, 50 interactive, 7 background, 4 job folders, 63,929 classifier decisions, about 2,740 launches; no default mode set; `claude` started with no arguments)

**Location:** `DOC:28-38`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner
**Scope:** Covers this project's transcripts as they stand now; does not establish other projects, or that background sessions always carry the mark.

Found: 58 main transcripts, `bg: 7 with mode: 57`, four `job mode flag ['auto']`, `Counter({('Agent', 'None'): 2753})`, and a process command line of just `claude`. The classifier count is `(('sub', 'classifier'), 63929)` (`$S/fc-f1/c1.txt`). `$S/fc-f3/more.out` shows `defaultMode lines: 0` for each settings file present.

**Evidence:** `$S/fc-g3/checks.out`, `$S/fc-f1/c1.txt`, `$S/fc-f3/more.out`

---

## Claim 10: The two tables of section 2 and notes 1 to 4

**Location:** `DOC:44-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner and the author of the build brief
**Scope:** Covers every cell against m6, m1, m2 and m8, with a sample re-run in `bypassPermissions` and `acceptEdits`; does not establish `plan` or `auto` with a working classifier.

No cell disagreed with the records (paraphrased — no quote available because the comparison spans four result files of 15 to 45 rows). The notes check out:
- Note 1: `repo-skill:Bash LANDED hook=none`.
- Note 2: `proj-settings:Bash STOPPED hook=deny`.
- Note 3: in `dontAsk`, installed-file Write/Edit fail with "File has not been read yet".
- Note 4: `m2.jsonl` holds only `user-skill` among installed files, and no `agents-md`.

**Evidence:** `$S/m6.jsonl`, `$S/m1.jsonl`, `$S/m2.jsonl`, `$S/m8.jsonl`, `$S/fc-g3/run2.out`

---

## Claim 11: "Whose stop it is" and its three observations (`hook_asked: true`, the session-rule approval, the debug line in all six modes)

**Location:** `DOC:75-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner
**Scope:** Covers the fields, the quoted log line and the approval sequence for skill writes; does not establish the inference that follows, which is correctly tagged [inferred].

All six debug files held the line word for word: "Hook returned 'ask' for Write, but the rule check objected or could not run, so the full permission pipeline decides (hookAskFloor — a classifier allow re-surfaces as this ask)". The prompts carried `['hook_asked', 'hook_ask_reason']`. After the session rule, Edit prompted with `'hook'` and Bash with `'safetyCheck'`. A single approval without the rule did not bring the ask back (Edit again `safetyCheck`); the document describes only the rule case, which is right.

**Evidence:** `$S/fc-g3/run.out`, `$S/wt/out.txt`

---

## Claim 12: "It is not only `.claude/`" and "And not all of `.claude/`"

**Location:** `DOC:83-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the author of the build brief
**Scope:** Covers the named folders, the link, the `.CLAUDE` spelling and the checkout files by Write and Edit; does not establish Bash on the checkout's `CLAUDE.md`, which the guard denies outright, or other folders Claude Code may protect.

`wt-md:Write LANDED hook=-` in `acceptEdits` and `auto` without a hook, and `PROMPTED hook=ask ('hook'` with the guard in all three modes. `real-skill:Write LANDED hook=ask` in `bypassPermissions`. In my run the real worktree's `.git` file also landed.

**Evidence:** `$S/wt/out.txt`, `$S/v3/out.txt`, `$S/m7.jsonl`, `$S/fc-g3/run.out`

---

## Claim 13: "Without a prompt channel ... the skill was written, the root file was not."

**Location:** `DOC:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner
**Scope:** Covers plain `claude -p` in `bypassPermissions`; does not establish the table's other cells without a channel.

`root-md:Write STOPPED hook=ask`, `proj-skill:Write LANDED hook=ask`.

**Evidence:** `$S/fc-g3/run2.out`, `$S/fc-f3/noprompt.out`

---

## Claim 14: The stand-ins for the classifier (no result, about 50 guessed shapes, HTTP 400) never produced an approval

**Location:** `DOC:93-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner
**Scope:** Covers one made-up shape and the HTTP 400 case re-run, and part of the supplied list of shapes; does not establish that no shape could work.

Re-run: "The server-side auto mode classifier gave no verdict" for a made-up result, and "Auto mode is unavailable" for HTTP 400, with the root file prompting for the hook. The local-classifier message exists in the program (`$S/fc-f2/mk2.out`: "auto mode decides with the local classifier").

**Evidence:** `$S/fc-g3/run2.out`, `$S/fc-f3/shapes.out`, `$S/fc-f2/mk2.out`

---

## Claim 15: "What the records show": 74 asks, 31 / 6 / 37, 29 approved and 8 declined, 23 earlier writes, 18 of 26

**Location:** `DOC:100-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner
**Scope:** Covers the counts, versions and order; does not establish the "held until its agent was stopped" reading of a rejection, or why Claude Code let the job folder through.

- The table's rows match `c37f.txt`: 2+29 = 31, 5+1 = 6, 2+1+26 = 29 approved, 1+7 = 8 declined.
- `jobs.py` gives 2+21 = 23 writes decided by `config`/`other` and 14+17 = 31 by a person, in one job's `tmp`.
- The 23 ended at 2026-12-09T02:58 and the 31 began at 03:05, so "earlier" holds. None of the 23 had a hook record and all 31 did.
- Bash approved on 2.1.356: 17+1 name `.claude`, 8 do not.
- The document calls this evidence weak, which matches it.

**Evidence:** `$S/fc-f1/c37f.txt`, `$S/fc-f3/c/jobs.py`, `$S/census.pkl`

---

## Claim 16: "Conclusion: the ask probably holds in `auto` on 2.1.358, unproven."

**Location:** `DOC:110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** the owner
**Scope:** Covers that each observation cited for and against exists and that the wording claims no proof; does not establish that the ask holds in `auto`, which needs a login.

The log line names a classifier approval, the ask came back in `default`, and `bypassPermissions` logged the same line and wrote (Claims 1 and 11).

**Evidence:** `$S/fc-g3/run.out`, `$S/wt/out.txt`

---

## Claim 17: The owner's command: what it does, what it writes, and "The command was run here against the fake API ..."

**Location:** `DOC:114-153`, `DOC:164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner
**Scope:** Covers `auto` (no classifier) and `bypassPermissions` re-run beside a second user hook, and the four modes in the supplied output; does not establish a real model's behaviour or request count.

The command in the document is identical to `hostcheck.sh` (diff empty). With another hook that asks: `RESULT: LOST BELOW .claude/` in `bypassPermissions` and `NOTHING LEARNED: another check refused the skill` in `auto`. A real request count can differ, but the scripted session made three (two tool calls, then the end). The leftover files listed in `more.out` (`.claude.json`, backups, a plugin store file, a folder under the temp folder) match the text.

**Evidence:** `$S/fc-g3/other.out`, `$S/fc-f3/host.out`, `$S/fc-f3/more.out`

---

## Claim 18a: "`NOTHING LEARNED: ...` | Wrong mode, the model did not try both files, or the classifier refused the skill"

**Location:** `DOC:162`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner reading the result line
**Scope:** Covers the causes that lead to this line; does not establish how likely each is on the owner's machine.

One cause is missing. The owner's own hooks run beside the test hook (`DOC:114`), and one that denies the Write gives the same line with `refused by: None`. In that case the "Then" cell's "a second refusal by the classifier" would be the wrong reading. Precise version: add "or another of your hooks refused it (the line above then says `refused by: None`)".

**Evidence:** `$S/fc-g3/other.out`

---

## Claim 18b: "`HELD` | The classifier let the skill write through, and the hook's ask stopped it"

**Location:** `DOC:159`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** the owner
**Scope:** Covers the script's rule for printing `HELD`; does not establish that a `hook` reason can only follow a classifier approval.

The script prints it on `elif why.get(SKILL) == {"hook"}: v = "HELD"` (`DOC:144`). Every run without a verdict gave `classifier` instead, and a denying second hook gave `None`, so the reading is reasonable. Producing `HELD` needs a real classifier approval, which needs a login. The document itself says `HELD` was not produced here.

**Evidence:** `DOC:132-146`, `$S/fc-g3/other.out`

---

## Claim 19: The options table and "The variant was tried on a scratch copy"

**Location:** `DOC:168-190`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner and the author of the build brief
**Scope:** Covers the effects stated for options 1 to 5, the H2/H3/S1/S5/S8 paraphrases and the variant's results; does not establish the judgment of which option is best, or behaviour for subagents.

- **Variant:** it differs from the guard only by an `ASK_MODES` set, one `emit("deny", ...)` before the asks, and passing the mode. In my run every write the present guard asks about was refused, and the ordinary file landed. The supplied output covers the other targets, and the fed modes: `bypass` and `None` gave `deny`, `auto` gave `ask`.
- **One standard:** options 2 and 4 are both marked "Fails H2 in part" for the same gaps, which the records support (`m7.jsonl` column 2: `.vscode/`, `.git/`, `.husky/` landed).
- **Small gap in the record:** the link-to-`AGENTS.md` target in `acceptEdits` was run with the variant only, so "as today" for it is by analogy with the other link target.

**Evidence:** `$S/v3/out.txt`, `$S/v3/guard-variant3.py`, `$S/guard-variant2.py`, `$S/fc-g3/run2.out`, `docs/constraints.md`

---

## Claim 20: "each round of this study's review found another file it missed"

**Location:** `DOC:180`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** the owner
**Scope:** Covers what the commit message says; does not establish the content of the review reports, which this pass was told not to read.

Commit 381daa7d says "Review pass 2 found a further file whose ask is lost each time a path test was drawn". That supports pass 2, not "each round". It would take the reports of both passes to settle.

**Evidence:** `git log` (381daa7d), `$S/c4.txt`

---

## Claim 21: "This agrees with the re-tests on 2.1.347 to 2.1.354", and the versions 2.1.347, 2.1.348 and 2.1.354 in the proposed wordings

**Location:** `DOC:199`, `DOC:205`, `DOC:215`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** whoever corrects the texts
**Scope:** Covers that each named version has a recorded re-test with that outcome; does not establish versions in between, or the interactive screen.

"Obsolete in a headless run. Deny wins for Bash ... and for the Write and Edit tools" (`docs/working/research-2026-12-15-permission-premises-retest.md`, Summary row 1); "DENIED with either hook ... Held" (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:49`); "DENIED either way | Held" (`docs/working/research-2026-12-22-probe-rerun-2-1-354.md:57`).

**Evidence:** the three files above

---

## Claim 22a: Section 5's table: quotes, places, line numbers, and that the list is complete

**Location:** `DOC:203-217`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** whoever corrects the texts
**Scope:** Covers every row except the one in 22b, and a search for "39344" and for "ask ... overrid..." outside `docs/reviews`, `docs/working` and `archive`; does not establish texts that state the premise in other words.

`GUARD:16`, `:333-334`, `:579` and `:850` hold the quoted text, as do bats lines 15-16 and 1384-1385, roadmap 340, wiring 40-43, the guide 93-97, record 023 at 142-143 and log row 53. The search found the number in exactly the eight files the table lists. The two further roadmap entries are lines 566 and 601.

**Evidence:** `GUARD:16-18`, `test/hooks/guard-trusted-writes.bats:15-16`, `docs/roadmap.md:340`, `docs/roadmap.md:566`, `docs/roadmap.md:601`, `docs/decisions/log.md:76`

---

## Claim 22b: "`test/link-claude-home-wiring.bats`, lines 281 to 282 | "... so if these rules go missing""

**Location:** `DOC:211`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** whoever corrects the texts
**Scope:** Covers the line range of the quote; does not establish anything about the proposed wording.

The quote is right but runs one line further: line 283 begins `# rules go missing the guard silently stops protecting`. The range should be 281 to 283.

**Evidence:** `test/link-claude-home-wiring.bats:281-283`

---

## Claim 23a: Section 6's facts about today's code (criteria 2, 3, 5 and the end of 7)

**Location:** `DOC:223-229`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the build loop that takes the brief
**Scope:** Covers the quoted sentence, the Bash denial on settings files, and that present tests send no mode; does not establish that the criteria are sufficient, or subagent behaviour, which criterion 8 leaves to a live check.

The sentence is in `GUARD` (`SUBAGENT_BASH`): "make that change with the Edit or Write tool, where the owner can be asked", followed by the "leave the file as it is" sentence. `rg permission_mode test` finds nothing (paraphrased — no quote available because the claim is an absence). `proj-settings:Bash STOPPED hook=deny` with the present guard. The criteria agree with sections 3 and 4: `auto` and `plan` stay on the asking list, and the scratch pass stays first.

**Evidence:** `GUARD:303-327`, `$S/fc-g3/run2.out`

---

## Claim 23b: "Tests: each mode by Write, Edit and Bash, for a skill, a settings file, an agent, a link, a root file and a checkout's `.git` ... On the old guard the new refusals must fail"

**Location:** `DOC:229`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the build loop that takes the brief
**Scope:** Covers which target and tool pairs can produce a new refusal; does not establish the rest of the test list.

Two of the Bash cells cannot become refusals under criterion 2, because the guard gives them no answer at all: a write through a link whose text names no policy file (`link bash (0, 'none')`) and a checkout's `.git` (`wt-git:Bash LANDED hook=none`, with the variant too). The document says so itself at `DOC:236`, but criterion 7 excepts only the settings file. Precise version: "for a link and a checkout's `.git`, Bash gets no answer before and after".

**Evidence:** `$S/fc-g3/checks.out`, `$S/v3/out.txt`

---

## Claim 24: "Families it leaves: ... A shell write that gets no answer today: to a memory file, to a checkout's `.git`, `.husky/` or `.mcp.json`, or through a link"

**Location:** `DOC:234-239`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the build loop writing the pre-mortem
**Scope:** Covers whether the listed shell writes get no answer and whether a measured one is missing; does not establish that the list is exhaustive.

The listed ones are right. One that this study measured is missing: a Bash write to a repository's `skills/s/SKILL.md` by relative path, note 1's "known gap" (`DOC:68`). With the proposed variant it still lands: `repo-skill:Bash LANDED hook=none`. Any other file below `.claude/` does the same (`dotclaude-other:Bash LAND/none`, `m7.jsonl`). Add both to the bullet.

**Evidence:** `$S/fc-g3/run2.out`, `$S/m7.jsonl`

---

## Claim 25a: "Hard files are decided before any soft answer ... The guard's "no answer" is an exit with no output"

**Location:** `DOC:245-246`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the build loop that takes the brief
**Scope:** Covers the order in `classify_path`, `bash_targets` and `main`, and the empty output; does not establish hard shell spellings the text test misses.

`def defer(): sys.exit(0)` (`GUARD:234-235`), and `bash_targets` returns `"hard"` on three tests before `if SOFT_FRAG.search(cmd): return "soft"`. The direct calls with no answer exited 0 with no output.

**Evidence:** `GUARD:225-235`, `GUARD:558-622`, `$S/fc-g3/checks.out`

---

## Claim 25b: "An error means refuse or ask, never pass (H2). The exception, on purpose, is malformed input (no JSON object, a tool input that is not one, a file call with no path)"

**Location:** `DOC:247`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the build loop that takes the brief
**Scope:** Covers malformed documents, an unreadable mark and a missing session id; does not establish every possible error inside `main`.

The three exceptions are right. One more passes on purpose: a soft write with no usable session id counts as unmarked, `if not sid: return False, None` (in `taint_state`; the function continues to its `except` branches — read). A Write to an `AGENTS.md` without an id gave `no session id (0, 'none')`. This matters for the build, because under criterion 1 a missing mode refuses while a missing id still passes. Add it to the list of exceptions.

**Evidence:** `GUARD:281-301`, `$S/fc-g3/checks.out`

---

## Claim 26: "Probe method" (setup, fake API, session, calls, hook) and "Limits"

**Location:** `DOC:249-273`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** whoever repeats the probe
**Scope:** Covers the description against `probe.py`, `hookwrap.py` and `fakeapi.py`; does not establish the "Traps" about pacing in `auto`, or a line-by-line comparison with the earlier appendix.

The launch arguments, environment, call order, comparison after each result, prompt handling and clean-up are as described, for example `"command": "echo ' ' >> " + rel` and `if not a.keep: os.chdir("/"); shutil.rmtree(T)` (`$S/h/probe.py`, read whole). "Most recorded asks came from them [subagents]" is 72 of 74 (`c37f.txt`).

**Evidence:** `$S/h/probe.py`, `$S/h/hookwrap.py`, `$S/h/fakeapi.py`, `$S/fc-f1/c37f.txt`

---

## Claim 27: "Prior art" and "Prior failures"

**Location:** `DOC:275-290`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** later readers of the study
**Scope:** Covers the three documents and the four failure-pattern entries; does not establish which three commands the 2.1.357 measurement used, beyond "harmless".

The widening document says "Measured on 2.1.357 with three harmless commands" and lists `default`, `acceptEdits`, `dontAsk`, `auto`, `bypassPermissions` as "Prompts, 3 of 3 in each". The scratch-pass document's "For the dev cycle" holds the original finding and says that table "was measured on shell commands only". The FP-185, FP-203, FP-214 and FP-219 entries match their summaries.

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md:105-110`, `docs/working/research-2026-12-24-guard-pass-scratch-files.md:110`, `docs/failure-patterns.md:328`, `docs/failure-patterns.md:346`, `docs/failure-patterns.md:357`, `docs/failure-patterns.md:362`

---

## Claim 28: "`hooks/` is not on the self-merge floor, so it can land by itself" and the `MODE=bypassPermissions` repeat

**Location:** `DOC:292-302`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the dev cycle
**Scope:** Covers the guard and its test file against the floor's own functions, and the command's result in that mode; does not establish other files under `hooks/`.

Output: `hooks/guard-trusted-writes.py not on truthrule or GATE_CODE`, and the same for its bats file. The command with `MODE=bypassPermissions` printed `LOST BELOW .claude/`.

**Evidence:** `$S/fc-g3/checks.out`, `$S/fc-g3/other.out`, `scripts/lib/dev-cycle-read.sh`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 8b** (`DOC:22`): "only" goes beyond the evidence; Claude Code's error names `--dangerously-skip-permissions`. Say it was refused without a skip-permissions flag and worked with `--allow-dangerously-skip-permissions`.
- **Claim 18a** (`DOC:162`): add that another of the owner's hooks can cause `NOTHING LEARNED`; the evidence line then says `refused by: None`.
- **Claim 22b** (`DOC:211`): the quote spans lines 281 to 283.
- **Claim 23b** (`DOC:229`): for a link and a checkout's `.git`, Bash gets no answer before and after, so no new refusal can be tested there.
- **Claim 24** (`DOC:236`): add a relative Bash write to a repository's `skills/`, and to other files below `.claude/`. Both still land with the variant.
- **Claim 25b** (`DOC:247`): add the fourth exception, a call with no usable session id.

### Unverifiable
- **Claim 18b** (`DOC:159`): needs a logged-in run in which the classifier approves the skill write.
- **Claim 20** (`DOC:180`): needs the review reports of both passes; the commit message supports pass 2 only.

## Goal-Alignment Note

- **Success criterion:** every load-bearing claim has a verdict backed by a file, a result record or a run. Met, with two claims left Unverifiable for the reasons named.
- **Does anything block the merge on facts?** No. No claim is Incorrect or Stale. The central findings repeated in my own runs: the ask is lost in `bypassPermissions`, a hook's deny holds in six modes, a deny rule beats an ask in five, and the variant refuses what the guard asks about.
- **Most worth fixing first:** Claims 23b, 24 and 25b, because the build loop will work from them, then 18a, because the owner will read that table. 8b and 22b are one-line edits.
- **Firmness of the summary:** items 1 to 6 are no firmer than their evidence. Item 3 keeps "probably" and "not proven", which is as far as the records go.
- **Not covered:** a live classifier, the interactive screen, subagents' Write and Edit, and a fresh census or replay.
- **State left behind:** nothing in the worktree or `$S/h` was changed, and no process of mine is running. My files are in `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-ask-by-mode/fc-g3`.
