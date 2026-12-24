# Code Fact-Check Report

**Commit:** c6514336
**Replication:** k=3

**Repository:** claude-workflows
**Scope:** branch `fix/loops-stuck-on-approval`, full branch against main
**Checked:** 2026-12-23
**Total claims checked:** 40
**Summary:** 30 verified, 6 mostly accurate, 2 stale, 1 incorrect, 1 unverifiable

Merged by script from the `-r1`, `-r2` and `-r3` reports, most severe verdict first. `S/`, `R3/`, `probe.log` and similar name each run's own scratch files; each replicate's report has its table of commands.

## Claim 1: README: "ask on soft policy paths when the session is web-tainted (a subagent's Bash command is denied there instead of asked)"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the main and subagent answers for soft Bash commands in a marked session; does not establish the unreadable-marker case, which the line leaves out.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (1): "Covers soft-tier Bash commands in a tainted session; does not establish that the text rules see every write (Claim 21b)." · r3 (1): "Covers soft-tier Bash in a tainted session; does not establish that every subagent call carries `agent_id`."
**Text from:** r1, its claim 1

`echo x > AGENTS.md` gives `deny` with an `agent_id` and `ask` without one (E1).

**Evidence:** `hooks/guard-trusted-writes.py:303-318`, `hooks/guard-trusted-writes.py:714-720`, `S/probe.log`


---

## Claim 2: FP-217: symptom, cause `environment-divergence`, fix `rekey-the-guard`, ref

**Location:** `docs/failure-patterns.md:359`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number, both vocabulary terms, the ref and the "asked every caller" cause; does not establish the 87 minutes (Claim 9).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (2): "Covers number, order, vocabulary, cause and ref; does not establish the "87 minutes" (Claim 21c)." · r3 (2): "Covers the ID (follows FP-216, no duplicate), the vocabulary, the ref and the cause; does not establish the 87-minute figure (Claim 22)."
**Text from:** r1, its claim 2

- Main's last entry is FP-216, so 217 is the next number.
- Both terms are in the file's vocabulary: "`environment-divergence` | the code assumed a default the target environment does not have" (`docs/failure-patterns.md:63`) and "`rekey-the-guard` | key the check on the property that actually discriminates" (`:89`).

**Evidence:** `docs/failure-patterns.md:63`, `docs/failure-patterns.md:89`, `docs/failure-patterns.md:359`


---

## Claim 3: The rubric's "Fixed" rows A1 to A17, C1 to C4, C6, C12, C14 to C16

**Location:** `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the stated fix is present at HEAD, and whether the fact-check numbers cited match the pass-1 and pass-2 reports; does not establish that the severities were right.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (4): "Covers each fixed row against HEAD; does not establish that the findings list is complete." · r2 (5): "Covers the row counts, the "no findings" statements and the fix commits; does not re-derive the findings." · r3 (4): "Covers each row's stated fix against HEAD, and the counts (10+7 amber, 12+5 green); does not establish the pass history, and the "Commit: e5a0d1c2" header still names the pass 2 commit."
**Text from:** r1, its claim 3

- **A1:** a fetch target is absent from the refusal and present in the main thread's ask (E1).
- **A2, A5, A6, A7, A12, A14:** the wording is in `SUBAGENT_BASH` and its tail: "directly or through a script", "looks like it writes something", "where the owner can be asked", "CLAUDE.local.md", "not below a folder named .claude, skills, memories, commands or agents", "leave the fix to the owner" (`hooks/guard-trusted-writes.py:282-309`).
- **A3, A13:** "the caller stops the call (H2)" (`:263`), "the other names in SOFT_FRAG" (`:117`), "stopped when tainted" (`:595`).
- **A4, A17:** "most later writes … will ask for review or be refused" (`hooks/web-taint-mark.py:85-86`).
- **C14:** `--bogus` and the shortened `--no-agent` both exit 2 (E1).
- **C16:** live.txt line 3 names the base blob.
- A8 to A11, A15, A16, C2, C6, C12 and C15 are in the texts they name (paraphrased — no quote available because they span five files; the claims below cover each).

**Evidence:** `hooks/guard-trusted-writes.py:117-128`, `hooks/guard-trusted-writes.py:258-309`, `hooks/web-taint-mark.py:85-86`, `S/probe.log`


---

## Claim 4: The eight override-log rows, and the rubric's "this branch adds about 40 lines to it"

**Location:** `docs/reviews/override-log.md` (the eight rows dated 2026-12-23 for this branch)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers one-to-one agreement with the rubric and the facts each row states about the code; does not establish that deferring was the right call.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (3): "Covers the rows' statements about the code and their match with rubric C5, C7 to C11, C13 and C17; does not judge the dispositions." · r3 (3): "Covers the match to the rubric's Won't-Fix and Deferred rows (C5, C7, C8, C9, C10, C11, C13, C17) and to HEAD; does not judge the dispositions."
**Text from:** r1, its claim 4

- The rows are C5, C7, C8, C9, C10, C11, C13 and C17, which are exactly the rubric's Won't-Fix and Deferred rows.
- "One caller sets it" holds: `subagent_bash=` is passed only at `hooks/guard-trusted-writes.py:720`.
- The live script stops on a mismatch: `assert src.count(old) == 1, old`.
- The older test file has 1,523 lines.
- The guard's numstat is +49/-8, so 41 net.

**Evidence:** `hooks/guard-trusted-writes.py:714-720`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:35-38`


---

## Claim 5: Research, Summary: "No command that is stopped today passes"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:10-14`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's decision for every Bash command and file-tool call; does not establish what an agent does after a refusal.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2 (6): "Covers the changed branch and the recorded 2.1.357 run; does not establish that every kind of subagent, or a later release, sends `agent_id`."
**Text from:** r1, its claim 5

The only new decision branch is `if subagent_bash and (err or tainted):` → `emit("deny", …)` (`hooks/guard-trusted-writes.py:304-309`). It runs exactly where one of the two asks below it would have. In E1 every old `ask` became `deny` for a subagent, and every other answer stayed the same.

**Evidence:** `hooks/guard-trusted-writes.py:298-318`, `S/probe.log`


---

## Claim 6: Research, What exists: the `SOFT_FRAG` list, one marker per `session_id`, a subagent carries the parent's id

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:18-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the regex, the marker key and the recorded Agent-tool run; "Nothing in the hook reads who is calling" describes the guard before this branch.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (7): "Covers the guard before this change (8077cfd5), the natural reading of a research doc's starting state; "Nothing in the hook reads who is calling" is not true at HEAD, and the section does not say which commit it describes." · r3 (5): "Covers the guard before this branch (8077cfd5), the section's natural reading; does not hold for HEAD, where `data.get("agent_id")` (`hooks/guard-trusted-writes.py:720`) reads the caller."
**Text from:** r1, its claim 6

- The regex is `\.claude/(skills|memories|commands|agents)` or `(AGENTS|CLAUDE|CLAUDE\.local)\.md` or `\.mdc` (`hooks/guard-trusted-writes.py:643-645`).
- The marker is `marker = TAINT_DIR / sid` (`hooks/web-taint-mark.py`).
- In live.txt the rows with `has_agent_id` false and true share one `session_id` in each run.

**Evidence:** `hooks/guard-trusted-writes.py:643-662`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:6-8`


---

## Claim 7: Claude Code 2.1.357 describes `agent_id` as "Present only when the hook fires from within a subagent … Absent for the main thread, even in --agent sessions …"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:21`; also the comment at `hooks/guard-trusted-writes.py:717-719`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text in the installed binary and the recorded run; does not establish that every kind of subagent sends the field.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1 (26): "Covers the binary's description and the guard's answer for absent, empty, null and type-only input; I did not run an `--agent` session." · r2 (31): "Covers Claude Code 2.1.357's own description and the guard's handling; the `--agent` main thread was not run live." · r3 (6): "Covers the string in the installed binary and one general-purpose subagent in the live run; does not establish that every kind of agent sends the field."
**Text from:** r1, its claim 7

The installed binary (`claude --version` prints 2.1.357) holds: "Present only when the hook fires from within a subagent (e.g., a tool called by an AgentTool worker). Absent for the main thread, even in --agent sessions. Use this field (not agent_type) to distinguish subagent calls from main-thread calls."

**Evidence:** `/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe`, `hooks/guard-trusted-writes.py:714-720`


---

## Claim 8: The "Measured" table (Bash ask 5/6/12, Write ask 1/0/1) and "Results: Replay"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:25-30` and `:189`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between the doc and results/replay.txt, and that file's own sums; does not establish the counts against the private transcripts (Claim 9).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (8): "Covers agreement with `results/replay.txt`; does not establish that the transcripts yield those counts." · r3 (7): "Covers agreement between the doc and `results/replay.txt`, and that file's arithmetic; does not re-run the private transcripts."
**Text from:** r1, its claim 8

- replay.txt's first section has `Bash ask` 5, 6 and 12 and `Write ask` 1 and 1. Its rows sum to its stated 3465 calls.
- The second section has no `Bash ask` row and the same two Write asks. Its rows sum to 4191.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:1-33`, `S/probe.log`


---

## Claim 9: Facts that rest on the transcripts: "The 12 are the brief's 12", "None writes a policy file", "Four hold no write at all", "324 calls … no ask", "17.7 minutes", and the 10 to 87 minutes

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:32-34` and `:177`; the 10 to 87 minutes also at `hooks/guard-trusted-writes.py:124-125`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these facts only; the repo's records agree with them (12 rows over 10 minutes; the brief states "The 12 waits were 10 to 87 minutes") but cannot prove them.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2 (9): "Covers the facts that rest only on the private transcripts; the mechanism (`/home/node/…` plus ` -c` read as `node -c`) is confirmed in Claim 16." · r2 (21c): "The count of 12 over 10 minutes matches `replay.txt`; the upper bound of 87 minutes rests on the brief and the private transcripts." · r3 (8): "Covers only that these need the private transcripts; does not suggest that they are wrong." · r3 (22): "Covers agreement with committed records; the source is private transcripts, which were not opened."
**Text from:** r1, its claim 9

Checking needs the private transcripts, which my brief rules out. The mechanism behind "four hold no write" does hold (Claim 15). Rubric row C17 already records this.

**Evidence:** `docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`, `runs/guard-subagent-deny-2026-12-23/results/replay.txt:4-20`


---

## Claim 10: "On the guard at 8077cfd5 … the first case fails at the first of them (5 of the 8 cases fail there; the other 3 pin what must not change)"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's test file against the 8077cfd5 guard in a scratch tree, and against HEAD's guard; does not cover the test file as first committed.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (10): "Covers the test file at HEAD run against the guard at 8077cfd5; does not cover earlier versions of the test file." · r3 (10): "Covers the test file at HEAD against the 8077cfd5 guard; does not cover earlier versions of the test file."
**Text from:** r1, its claim 10

- **Old guard:** cases 1, 2, 4, 5 and 7 are `not ok`; 3, 6 and 8 are `ok`. Case 1 stops at the heredoc shape: "want '0 deny', got '0 ask'".
- **HEAD's guard:** 8 of 8 `ok`.

**Evidence:** `test/hooks/guard-subagent-deny.bats`, `S/probe.log`


---

## Claim 11: "These ways of writing one must still be stopped, and each is pinned … and a bare `AGENTS.md`, `CLAUDE.md` or `.mdc`"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:49`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the spellings in `real_writes`, all stopped and pinned; does not hold for a bare name straight after `>`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1 (11): "Covers the existence and content of the references, and that all listed shapes are in `real_writes`; the 014 quotation replaces a dash with a comma." · r3 (11): "Covers every spelling the paragraph lists; does not cover other write commands (`mv`, `install`, `rsync`, `dd`, `truncate`, `perl -e`), which it does not claim."
**Text from:** r2, its claim 11

Every listed way is in `real_writes` and is denied or asked. The bare names are pinned only with a space before them (`'echo x > AGENTS.md'`, `'cd sub && echo x > CLAUDE.md'`). `SOFT_FRAG` needs a space, quote, `=` or `/` before the name:

```python
# hooks/guard-trusted-writes.py:643-645
SOFT_FRAG = re.compile(
    r"\.claude/(skills|memories|commands|agents)"
    r"|(^|[\s\"'=/])(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)", re.I)
```

P3, tainted session:
```
HEAD agent/main ['none', 'none'] base agent/main ['none', 'none'] :: echo x >CLAUDE.md
HEAD agent/main ['none', 'none'] base agent/main ['none', 'none'] :: echo x >>AGENTS.md
HEAD agent/main ['none', 'none'] base agent/main ['none', 'none'] :: echo x >CLAUDE.local.md
HEAD agent/main ['deny', 'ask'] base agent/main ['ask', 'ask'] :: echo x >./AGENTS.md
```

This predates the branch, so "No family is newly open" stays true. Precise version: a bare `AGENTS.md` or `CLAUDE.md` after a space, quote, `=` or `/`. The table's row "A name the text rules miss (`skil""ls`, a glob)" is the place to add `>CLAUDE.md`.

**Evidence:** `hooks/guard-trusted-writes.py:643-662`, `test/hooks/guard-subagent-deny.bats:72-90`, `t2/probe3.py`

---

## Claim 12: "Smaller choices": the file-tool ask also catches scratch files and fixtures; `sed -i` on `skills/x/SKILL.md` is unseen in a checkout; Q-515 covers these prompts

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:133-136`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answers and Q-515's text; does not judge the choice to keep the ask.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (12): "Covers the ask on scratch files below policy-named folders, the unseen `sed -i skills/x/SKILL.md`, and Q-515 being open; does not establish what an agent would do after a refusal." · r3 (12): "Covers the nine named paths on HEAD, 8077cfd5 and the image's guard; does not hold for `global-instructions/CLAUDE.md` where it is the live linked global file (there: deny)."
**Text from:** r1, its claim 12

- `/tmp/s/skills/a.md` and `/tmp/s/.claude/a.py` give `ask`. `sed -i s/a/b/ skills/x/SKILL.md` gives no opinion (E1).
- Q-515 says "37 were scratch files, and that fix leaves them". None of its three options refuses these writes in a subagent, as the doc says under "For the dev cycle".

**Evidence:** `hooks/guard-trusted-writes.py:418-430`, `docs/working/questions.md:42-66`, `S/probe.log`


---

## Claim 13: The pre-mortem's guards and the bypass table ("No family is newly open")

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md` ("Pre-mortem", "Bypass families")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rows I ran and the guards the four stories name; the split test uses one mixed command and four single ones, not all three of the brief's shapes.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (13): "Covers each row's stated coverage at HEAD and that no row got weaker; does not establish that the families are exhaustive, or that the first row covers a redirect without a space (Claim 11)." · r3 (13): "Covers one sample per family; does not prove that the family list is complete."
**Text from:** r1, its claim 13

- No `agent_id`, an empty one or a null one gives `ask`.
- An unreadable marker gives `deny` to a subagent and `ask` to the main thread.
- `ln -sf`, `git checkout CLAUDE.md`, a script run by path and `skil""ls` get no opinion on the old guard and the new one.
- The hard text in a subagent is pinned by test case 8.

**Evidence:** `test/hooks/guard-subagent-deny.bats:119-178`, `S/probe.log`, `S/probe2.log`


---

## Claim 14: "What else can hang a background agent": the nine Edit paths, the other prompts, and the hooks that cannot hang one

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:177-183`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the nine paths on both guards and every hook in wiring.json; does not establish Claude Code's own prompting, which the doc takes from a comment in `scripts/build-loop.sh`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (14): "Covers the nine paths, `wiring.json` and the hooks' answers; does not establish Claude Code's own prompting under `.claude/` beyond the cited comment." · r3 (14): "Covers every hook in `hooks/wiring.json`; does not establish Claude Code's own prompting rules, which the doc cites from a script comment."
**Text from:** r1, its claim 14

- The five named paths give `ask` and the four others no opinion. All nine get no opinion in an unmarked session (E1).
- `hooks/wiring.json` has only a `deny` key under `permissions`.
- The auto-approve hook emits only `"permissionDecision":"allow"`. It refuses any node type outside `"File","CallExpr","BinaryCmd","Lit","SglQuoted","DblQuoted","ParamExp"`, and its `wrappers` list has bash, env and xargs.
- `live-verify-gate.sh` and `claude-config-audit.sh` answer with exit 0 or 2. The logging and reminder hooks contain no `permissionDecision` (paraphrased — no quote available because the claim is an absence of matches).
- "an allow rule does not stop that" is in the `--worktree-base` comment (`scripts/build-loop.sh:756-757`).

**Evidence:** `hooks/wiring.json`, `hooks/auto-approve-allowed-commands.sh`, `hooks/live-verify-gate.sh:250`, `hooks/claude-config-audit.sh:121`, `scripts/build-loop.sh:750-763`, `S/probe.log`


---

## Claim 15: Reads refused even alone, and the two "Idea, not built" facts

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:33`, `:197`, `:223-224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex behaviour and the Read-tool route; does not establish how many such reads happened.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3 (9): "Covers the mechanism, the same-line limit, the `->` case and the Read tool as the way out; does not establish how many of the 23 commands did this."
**Text from:** r1, its claim 15

- `cat /home/node/.claude/skills/x/SKILL.md | head -c 29000` is denied to a subagent. The same command under `/srv/x` gets no opinion, and so does one with the `head -c` on a later line or before the path. That matches the doc's "after such a path on the same line".
- `grep -- '->' <skill>` is denied.
- The Read tool gets no opinion.
- `echo x > skills/x/SKILL.md` gets no opinion, while an Edit of such a file asks.

**Evidence:** `hooks/guard-trusted-writes.py:613-621`, `S/probe.log`


---

## Claim 16: "Results" (suites pass, live run) and "Review state"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:187-197`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three test files, the live record's contents and agreement with Q-506; does not independently establish what the stopped reviewer was waiting on.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (15): "Covers the three test files at HEAD and agreement with the recorded live run and replay; the live run and the real replay were not repeated." · r3 (15): "Covers the tests (run here) and the recorded live run (read, not repeated); "its next call runs" means it reached the harness's stub shell, not that a file was read."
**Text from:** r1, its claim 16

- The new file passes 8 of 8 (E1). The guard's 127 and the marker's 17 pass (E3), and the branch does not change those two files.
- Q-506 says "the reviewer sent two commands together, one came back, and the other gets `ask` when replayed".
- The first pass's text changes are in the diff as described.

**Evidence:** `S/probe.log`, `S/suites.log`, `docs/working/questions-archive.md:17018-17040`


---

## Claim 17: "For the dev cycle": the refusal text to search for, the script's limits, and `--no-agent-id` for the 50-a-session trigger

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:220-225`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the search phrase and the flag's effect; does not establish the result after a release.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (16): "Covers Q-506's account, the reads refused alone, the replay flags and the two "Idea" notes; the section describes only pass 1's text changes and leaves pass 2's to the rubric." · r3 (16): "Covers agreement with Q-506, the rubric and the FP renumbering; does not re-check the stopped reviewer's transcript." · r3 (17): "Covers the search phrase, the `--no-agent-id` recipe, the Q-515 statement and both unbuilt ideas; does not predict what the next release shows."
**Text from:** r1, its claim 17

"you are a subagent, whose prompt can wait unseen" appears verbatim in the emitted reason. With `--no-agent-id` the soft commands show as `ask` and the hard one stays `deny`, so the `ask` rows are the soft refusals.

**Evidence:** `hooks/guard-trusted-writes.py:286`, `S/probe.log`


---

## Claim 18: Bare-host guide: Agent-tool subagents share the parent's id; a subagent's Bash command that would ask is denied; its Edit or Write still asks

**Location:** `guides/bare-host-hook-wiring.md:199-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three statements at HEAD; the shared id rests on the 2.1.357 record.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (17): "Covers the guard's answers and the shared id in the recorded run; does not establish other Claude Code versions." · r3 (18): "Covers soft-tier Bash and soft-file edits; the shared id was seen for one general-purpose agent on 2.1.357."
**Text from:** r1, its claim 18

E1 gives `deny` for Bash and `ask` for Edit and Write on a skill with an `agent_id`. live.txt shows the shared id.

**Evidence:** `S/probe.log`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:6-8`


---

## Claim 19: cc-isolated guide: "The main thread is asked; a subagent's Bash command is refused instead … its Edit or Write still asks"

**Location:** `guides/cc-isolated-usage.md:205-209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new sentence and its fit with "lists the last five"; does not cover the paragraph's egress statements.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (18): "Covers the soft tier in a tainted session; hard-tier Bash is denied to both callers, which this sentence does not address." · r3 (19): "Covers writes that would raise the review prompt, the paragraph's subject; does not describe hard targets."
**Text from:** r1, its claim 19

Same runs as Claim 18. The fetch list is attached only to the ask: `"before allowing." + fetch_summary(TAINT_DIR / sid)` (`hooks/guard-trusted-writes.py:318`), with `_LOG_SHOWN = 5`.

**Evidence:** `hooks/guard-trusted-writes.py:215`, `hooks/guard-trusted-writes.py:316-318`


---

## Claim 20: The new sandbox-tool-map row

**Location:** `guides/sandbox-tool-map.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the trigger, each route and the five folder names; the row does not say that a scratch file itself named `CLAUDE.md`, `AGENTS.md` or `*.mdc` also asks.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (19): "Covers the trigger, the routes and the folder list; "any web fetch" means WebFetch or WebSearch only (a `curl` in Bash sets no marker), and the row leaves out the unreadable-marker trigger." · r3 (20a): "Covers every route and folder named; a scratch file itself *named* like an instruction file (`AGENTS.md`, `CLAUDE.md`, `*.mdc`) also asks, which the row does not say."
**Text from:** r1, its claim 20

The split read and write, the Read tool, a Write to `/tmp/s/msg.txt` and `git commit -F` all get no opinion. `.md`, `.txt` and extensionless files below each of the five folders ask.

**Evidence:** `S/probe.log`


---

## Claim 21: "For a real change use Edit or Write, which still asks"
**Location:** `guides/sandbox-tool-map.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "still asks" clause; true for skills, memories and ordinary project instruction files, not for a checkout's `CLAUDE.md` that is the live linked global file.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** none
**Text from:** r3, its claim 20b

With `~/.claude/CLAUDE.md` linked to the checkout's `global-instructions/CLAUDE.md`, an Edit of the checkout path gives `deny` (P1, "linked global Edit"), by `return "hard-resolved"` (`hooks/guard-trusted-writes.py:571`). This is the edge that rubric row A6 fixed in the refusal ("where the owner can be asked"). Precise version: "which can still ask". Low materiality, since the deny text explains itself.
**Evidence:** `hooks/guard-trusted-writes.py:565-571`, `:761-767`, P1

---

## Claim 22: The guard header: the SOFT paragraph and the Bash tiers

**Location:** `hooks/guard-trusted-writes.py:59-64` and `:117-128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the SOFT names, the subagent deny, the unchanged file tools and the count of 12; does not establish the 87 minutes (Claim 9).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (20): "Covers tainted and unreadable-marker states for both callers; does not cover the pre-existing worktree text below it." · r2 (21a): "Covers the caller branch; does not establish that SOFT detection is complete (21b)." · r3 (21): "Covers the tier's membership, the deny for `agent_id` callers, "lets nothing through that the ask stopped" and the file tools' ask; the measured numbers are Claim 22."
**Text from:** r1, its claim 21

- `.claude/memories`, `.claude/commands`, `.claude/agents`, `AGENTS.md`, `~/AGENTS.md`, `CLAUDE.local.md`, `a.mdc` and a bare `CLAUDE.md` are all soft. `~/CLAUDE.md` is hard.
- The two shapes in the `TODO(N2)` comment (`:592-596`) are stopped when tainted: `deny` for a subagent, `ask` for the main thread (E2).

**Evidence:** `hooks/guard-trusted-writes.py:647-662`, `S/probe.log`, `S/probe2.log`


---

## Claim 23: "SOFT = the other names in SOFT_FRAG (…), and a CLAUDE.md with no home/global indicator anywhere (Q-035)"

**Location:** `hooks/guard-trusted-writes.py:117-121`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names after a space, quote, `=`, `/` or at the start of the text; does not hold for `CLAUDE.md`, `AGENTS.md` or `CLAUDE.local.md` after any other character.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none
**Text from:** r2, its claim 21b

The list of kinds is right. The `CLAUDE.md` half reads as "any mention", but `SOFT_FRAG` anchors the name with `(^|[\s\"'=/])` (`:645`). So `echo x >CLAUDE.md`, a real write, is not SOFT, and neither is `(CLAUDE.md)` or a backticked name (P3, quoted in Claim 11). The same gap is absent from the `TODO(N2)` list at `:592-606`. Precise version: a CLAUDE.md after a space, quote, `=` or `/`. The code is unchanged by this branch; the branch edited this paragraph.

**Evidence:** `hooks/guard-trusted-writes.py:643-662`, `t2/probe3.py`

---

## Claim 24: "The first two shapes name a CLAUDE.md, so they are SOFT (stopped when tainted, Q-035)"

**Location:** `hooks/guard-trusted-writes.py:594-596`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two shapes as spelled there; the no-space spelling of the first is not SOFT (21b).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3 (30): "Covers those two shapes and two globbed or quoted ones; does not run the copy-into-config shapes."
**Text from:** r2, its claim 30

`cd; echo x > CLAUDE.md` has a space before the name and `/home/$USER/CLAUDE.md` a `/`. Neither holds an indicator from `_HOME_INDICATORS` (`:628-635`) unless HOME's literal path is in the text.

**Evidence:** `hooks/guard-trusted-writes.py:628-662`

---

## Claim 25: `taint_state`'s docstring: "tainted is None and error names it, and the caller stops the call (H2)"

**Location:** `hooks/guard-trusted-writes.py:259-267`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a too-long id, an unsearchable directory, a taint path that is a file, a missing directory and a missing id; does not cover ELOOP.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (22): "Covers the missing marker, missing dir, no session id, name too long and dir-is-a-file cases; the unsearchable-dir case and the Python 3.11 aside were read, not run." · r3 (23): "Covers the name-too-long path for Bash (both callers) and for Write; the unsearchable-dir and not-a-dir cases were read and are exercised by the existing suite."
**Text from:** r1, its claim 22

The first three give `deny` to a subagent and `ask` to the main thread. The last two give no opinion.

**Evidence:** `hooks/guard-trusted-writes.py:268-276`, `S/probe2.log`


---

## Claim 26: The comment above `SUBAGENT_BASH`: "It leaves out the ask's fetch list"

**Location:** `hooks/guard-trusted-writes.py:278-281`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the emitted text with a logged fetch; the error text on an unreadable marker is still included, and it holds a path and no fetch data.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (23): "Covers that the fetch list is left out of the refusal; does not cover the marker path, which an unreadable-marker error can show." · r3 (24): "Covers the refusal; the only variable text is the OS error, whose path holds the session id and taint dir, not a fetch target."
**Text from:** r1, its claim 23

`example.test` is absent from the refusal and present in the main thread's ask.

**Evidence:** `hooks/guard-trusted-writes.py:304-318`, `S/probe.log`


---

## Claim 27: The refusal `SUBAGENT_BASH`, every sentence

**Location:** `hooks/guard-trusted-writes.py:282-296`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file kinds, each way round, the folder warning and "can be asked"; does not say that a scratch file itself named `CLAUDE.md`, `AGENTS.md` or `*.mdc` asks anywhere (E1), nor that Edit is denied for the global CLAUDE.md, which "can" allows for.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (24): "Covers the guard's answer to each route in a tainted session with `agent_id` set; does not establish that Claude Code's own rules allow them." · r2 (25): "Covers the folder list against `_is_soft_parts`; does not say, and the text does not claim, that folders are the only trigger, since a scratch file itself named `CLAUDE.md`, `AGENTS.md`, `CLAUDE.local.md`, `managed-settings.json` or `*.mdc` asks anywhere." · r2 (26): "Covers the match with `SOFT_FRAG`'s alternatives; does not say that skill, memory, command and agent files count only below `.claude/`." · r2 (27): "Covers soft policy files; a file that turns out to be a live global one is left to the deny rule or denied, which "can be" allows for." · r3 (25): "Covers the kinds against `SOFT_FRAG`; the skill, memory, command and agent kinds match only below `.claude/`, which the refusal does not say." · r3 (26): "Covers this guard's answer; does not establish that Claude Code's own permission rules let the call run unasked." · r3 (27): "Covers the five folders; does not mention that a file *named* `AGENTS.md`, `CLAUDE.md`, `x.mdc` or `managed-settings.json` asks anywhere, nor help an agent whose own scratch folder lies below `.claude/`, such as the `~/.claude/jobs` tmp folders that Q-515 describes."
**Text from:** r1, its claim 24

- **File kinds:** they match `SOFT_FRAG` one for one.
- **Two commands:** `echo x > /tmp/s/a` and `cat <skill>` each get no opinion. So does the `grep` over the skills folder alone.
- **Read tool:** no opinion.
- **`git commit -F <file>`, and a Write of prose or of a `.py` script to a scratch path:** no opinion.
- **Running that script by path,** with or without the skill's path as an argument, and with its output sent to a scratch file: no opinion.
- **Folder warning:** `.md`, `.txt` and extensionless files below each of the five folders ask. A `.py` file asks only below `.claude`, so "can ask" is the right strength. `hooks` is rightly absent: a file below it gets no opinion.
- **"nothing ran":** live.txt's shell log for the new guard has only the follow-up `cat`.

**Evidence:** `hooks/guard-trusted-writes.py:418-430`, `hooks/guard-trusted-writes.py:643-645`, `S/probe.log`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:29-30`


---

## Claim 28: `soft_gate`'s docstring, and the refusal's tail for an unreadable marker

**Location:** `hooks/guard-trusted-writes.py:298-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when it asks, denies or returns, and the tail's text; does not establish that an agent will report the error.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (28): "Covers that the error is named and the tail appears only then; "leave the fix to the owner" is an instruction, not a checkable claim." · r2 (29): "Covers all three outcomes and the shipped deny rules; a user's own added deny rules are not covered." · r3 (28): "Covers soft files (ask) and the linked live global file (deny, which "can be" allows for); does not establish that anyone sees the prompt, and the text itself warns of that." · r3 (29): "Covers all four outcomes, and "no deny rule names a SOFT path" for this repo's `hooks/wiring.json`; not for deny rules an owner adds."
**Text from:** r1, its claim 25

With a 300-character id the reason names "OSError: [Errno 36] File name too long" and ends "Name the guard's error in your report too, and leave the fix to the owner, outside Claude." The shipped deny rules name only settings, hooks and the two global CLAUDE.md files, so none names a soft path.

**Evidence:** `hooks/wiring.json`, `S/probe.log`


---

## Claim 29: web-taint-mark.py: the docstring on Agent-tool subagents, and "most later writes to policy files … will ask for review or be refused"

**Location:** `hooks/web-taint-mark.py:9-10` and `:85-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the printed message and the ordinary routes; "most" is loose, since a shell write to `.claude/foo.txt` and a file-tool write to a `.py` file below `skills/` get no opinion.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (32): "Covers the emitted message, the shared session id, and that some writes ask, some are refused and some pass; "most" is a loose quantity, not measured." · r3 (31): "Covers the shared `session_id` in the recorded run; "one subagent's fetch taints the parent" follows from the marker being keyed on that id, and no Agent-tool fetch was run." · r3 (32): "Covers the hook's printed text and that all three outcomes exist; "most" is a loose word, not a measured share."
**Text from:** r1, its claim 27

The hook prints the quoted sentence. An Edit of a skill, `CLAUDE.md` or a project's `.claude/` file asks. A Bash write that names one asks or is refused. The global settings and CLAUDE.md are deferred to the deny rules.

**Evidence:** `hooks/web-taint-mark.py:85-86`, `S/probe.log`


---

## Claim 30: replay.py.txt's header against its code

**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:1-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers usage, all three options, what is left out, the wait and the output, on my own transcript; "as the guard before 2026-12-23 saw every call" describes the answers, since the old guard did receive the field and ignored it (live.txt, base run).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (33): "Covers flags, file selection, untimed rows, waits and output on a transcript I made; "as the guard before 2026-12-23 saw every call" is right about the answers, though Claude Code already sent `agent_id` then and the old guard ignored it." · r3 (33a): "Covers selection, the marker, `agent_id`, both modes, waits, `--list` and the `.txt` suffix, on a transcript I made; "Prints counts only" is about the default, since `--list` adds tool, wait and agent names, as documented."
**Text from:** r1, its claim 28

- A nested file, a row with no timestamp and a Read call were left out, with "1 untimed rows left out" printed.
- `--until` dropped the later call.
- `--list` printed tool, answer, seconds and agent, and no content.
- The hard command stayed `deny` in both modes.
- Unknown and shortened flags exit 2.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:21-85`, `S/probe.log`


---

## Claim 31: "[--until=ISO_TIME]" / "--until=TIME only calls made before TIME"
**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:3`, `:7`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers times with and without a zone; the recorded results used a `Z` time and are unaffected.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** none
**Text from:** r3, its claim 33b

`--until=2026-12-23T08:46:00Z` works. The equally valid ISO time `2026-12-23T08:46:00` exits 1 with `TypeError: can't compare offset-naive and offset-aware datetimes`. It fails loudly and gives no wrong count. Precise version: "ISO_TIME with a zone, such as …Z".
**Evidence:** P1, `runs/guard-subagent-deny-2026-12-23/replay.py.txt` (`parse`, `if until is None or at < until`)

---

## Claim 32: `results/replay.txt`

**Location:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:1-33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers internal consistency, format and the named blob; does not establish the counts, which need the private transcripts.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Text from:** r2, its claim 34

The rows add up to the stated 3465 and 4191 calls (P2). Blob 471738a2 is HEAD's guard. The first block ran the new guard without `agent_id`; "as the old guard saw them" holds, since base and HEAD agree there.

**Evidence:** `w/probe2.log`

---

## Claim 33: The live record, run-live.sh.txt's header, and the Live-verified trailer of c6514336

**Location:** commit c6514336d (trailer); `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-30`; `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:2-15`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the record shows what the trailer says, for the guard at HEAD; does not independently reproduce the live run, which my brief rules out.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (35): "Covers the blobs, the recorded behaviour and that the recorded refusal is HEAD's text; the live run was not repeated (barred by the brief), and "ran" means the command reached the harness's stub shell." · r2 (36): "Covers the script's text and its harness launcher; not executed, by the brief's rule." · r3 (34): "Covers the script as read with the harness it copies; not run, by instruction. "No network" means loopback to the fake API, with nonessential traffic turned off." · r3 (35): "Covers the blobs, the recorded outcomes and the refusal text; does not re-run the live check, and "its follow-up read ran" means the stub shell received it (`QPP-RAN`)."
**Text from:** r1, its claim 29

- HEAD's guard is blob `471738a26dff956cf90f631a4bcb4a822ef96a60`, as live.txt line 2 and the trailer say. The base blob `279d869e…` is 8077cfd5's.
- **Base run:** two prompts, and both callers' calls return `QPP-PROMPTED`.
- **New run:** one prompt, for the main thread. The subagent's result is the refusal, and `toolu_sub_001` returns `QPP-RAN`.
- The refusal in live.txt equals, character for character, the one HEAD's guard emits (E1).
- The script's five replacement strings each occur once in the harness, so its assertions would hold.
- The trailers of 6aeac81f5 and e5a0d1c2 also name the guard blobs of their own commits (`e09e64d3`, `4fceec43`).

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-30`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:16-86`, `S/probe.log`


---

## Claim 34: The test file's names and comments

**Location:** `test/hooks/guard-subagent-deny.bats:3-178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each case's name against its assertions; case 8 checks "unchanged" on one soft path and one hard path per file tool and one hard Bash shape, not every rule.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (37a): "Covers cases 1 and 3 to 8 against their assertions; case 4 checks the guard's answer to each route, not the Read or Write tool." · r3 (36): "Covers each name against its assertions; "file tools … are unchanged" is one skill path and one settings path for each of the three tools, and "the hard rules" is one Bash command."
**Text from:** r1, its claim 30

- Case 6 runs type-only, empty and null input.
- Case 7 uses a 300-character id: "too long for a file name, for any uid".
- Case 8 loops over Edit, Write and MultiEdit, and over a marked and a clean session for the hard rule.
- All 8 pass at HEAD.

**Evidence:** `test/hooks/guard-subagent-deny.bats:92-178`, `S/probe.log`


---

## Claim 35: "a real write to a policy file never passes: ask on the main thread, deny in a subagent"

**Location:** `test/hooks/guard-subagent-deny.bats:101`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 14 listed spellings; does not establish "never" for other spellings.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none
**Text from:** r2, its claim 37b

The case asserts 14 commands. The comment above the list limits it well: "by each way of spelling the target the guard's text rules catch". The test's name does not: `echo x >CLAUDE.md` passes for both callers (Claim 11). Precise version: "a real write the text rules catch never passes".

**Evidence:** `test/hooks/guard-subagent-deny.bats:70-108`, `t2/probe3.py`

---

## Claim 36: Commit 6aa5b6e6b: "Edit/Write asks in a subagent stay, as a question for the owner in the ready marker"

**Location:** commit 6aa5b6e6b (Notes)
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the plan to ask the owner; the first half (the asks stay) still holds.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Text from:** r1, its claim 31

A later commit dropped the question. c6514336d says "no question to the owner about a subagent's Edit and Write asks. Q-515, open, already covers those prompts", and the research doc says "this unit asks nothing more" (`:133`). Rubric row C13 lists three other commit-message statements and not this one. The current facts are in the research doc, so nothing at HEAD needs a change.

**Evidence:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:133`


---

## Claim 37: Commit 6aeac81f5: "adds FP-214"

**Location:** commit 6aeac81f5
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number only.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r2 (38a): "Covers the number only." · r3 (37a): "Covers the ID only; already recorded as rubric C13 (Won't-Fix, history cannot be rewritten)."
**Text from:** r1, its claim 32

The entry is now "**FP-217** 2026-12-23" (`docs/failure-patterns.md:359`); FP-214 is another entry, from main. Already recorded in rubric row C13 as Won't-Fix.

**Evidence:** `docs/failure-patterns.md:356-359`


---

## Claim 38: Commit 6aeac81f5: "one Write to a fixture under .claude/ still asks"

**Location:** commit 6aeac81f5 (Notes)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count only.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (38b): "Covers the count in the stored replay; which files they were is private." · r3 (37b): "Covers the count; already recorded as rubric C13."
**Text from:** r1, its claim 33

Two Writes ask: replay.txt has `Write ask over 10 min 1` and `Write ask under 1 min 1`. The doc at HEAD says "the two Write asks stay". Already recorded in rubric row C13.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:17-18`, `runs/guard-subagent-deny-2026-12-23/results/replay.txt:29-30`


---

## Claim 39: Commit 16a315f59: "The subagent was not waiting on an approval"

**Location:** commit 16a315f59
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the statement against the repo's later record; I did not open the transcript.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2 (38c): "Rests on Q-506's written account, not on the transcript." · r3 (37c): "Covers the claim against the dev cycle's later check; the transcript was not opened. Already recorded as rubric C13 and corrected in the research doc's "Review state"."
**Text from:** r1, its claim 34

Q-506 says "The cycle checked, and it was: the reviewer sent two commands together, one came back, and the other gets `ask` when replayed through the guard." The research doc's "Review state" carries the correction. Already recorded in rubric row C13 as Won't-Fix. This is a wrong reading and not an invented symbol, so it does not belong in the hallucination log.

**Evidence:** `docs/working/questions-archive.md:17030`, `docs/working/research-2026-12-23-loops-stuck-on-approval.md:193`


---

## Claim 40: the bodies of e5a0d1c2 and c6514336 ("The decision itself is unchanged", "refuses unknown flags", Q-515 "already covers those prompts")
**Location:** commits e5a0d1c2 and c6514336
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed changes and the trailer's blob in e5a0d1c2 (4fceec43, confirmed); "from a copy in a scratch dir" cannot be seen in the record.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none
**Text from:** r3, its claim 38

- The branch's only decision change is the `subagent_bash` branch and its call site.
- `--bogus` exits 2 (P1).
- Q-515 is open. Its option [1] covers scratch files, and its [2] would free skill edits.

**Evidence:** P1, `docs/working/questions.md:42-66`, `git rev-parse e5a0d1c2:hooks/guard-trusted-writes.py`


---

## Claims Requiring Attention

### Incorrect
- **Claim 39** (commit 16a315f59): Commit 16a315f59: "The subagent was not waiting on an approval"

### Stale
- **Claim 36** (commit 6aa5b6e6b (Notes)): Commit 6aa5b6e6b: "Edit/Write asks in a subagent stay, as a question for the owner in the ready marker"
- **Claim 37** (commit 6aeac81f5): Commit 6aeac81f5: "adds FP-214"

### Mostly Accurate
- **Claim 11** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:49`): "These ways of writing one must still be stopped, and each is pinned … and a bare `AGENTS.md`, `CLAUDE.md` or `.mdc`"
- **Claim 21** (`guides/sandbox-tool-map.md:44`): "For a real change use Edit or Write, which still asks"
- **Claim 23** (`hooks/guard-trusted-writes.py:117-121`): "SOFT = the other names in SOFT_FRAG (…), and a CLAUDE.md with no home/global indicator anywhere (Q-035)"
- **Claim 31** (`runs/guard-subagent-deny-2026-12-23/replay.py.txt:3`, `:7`): "[--until=ISO_TIME]" / "--until=TIME only calls made before TIME"
- **Claim 35** (`test/hooks/guard-subagent-deny.bats:101`): "a real write to a policy file never passes: ask on the main thread, deny in a subagent"
- **Claim 38** (commit 6aeac81f5 (Notes)): Commit 6aeac81f5: "one Write to a fixture under .claude/ still asks"

## Escalations

- r2, to security-reviewer: in a session that has fetched web content, `echo x >CLAUDE.md`, `>>AGENTS.md` and `>CLAUDE.local.md` (no space after the redirect) get no opinion from the guard, for both callers, on main and on this branch (`hooks/guard-trusted-writes.py:643-645`). Passed to all four critics.
- r3, to api-consistency-reviewer: whether the refusal and the guide row should also warn about a scratch file named like an instruction file, and about a scratch folder below `.claude/` (`hooks/guard-trusted-writes.py:292-293`, `guides/sandbox-tool-map.md:44`). Passed to all four critics.

## Verdict stability

40 clusters; 39 where every reporting run agreed, 1 where they did not (agreement 98%).

- Claim 11: r1=Verified · r2=Mostly accurate · r3=Verified

## Submitted Claims

### Submitted claim 1: "HEAD's guard differs from main's only by turning a subagent's Bash 'ask' into 'deny'"

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:298-318`, `:714-720`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the decision for Bash, Edit, Write, MultiEdit, NotebookEdit and Read across eight taint-marker states and with CLAUDE_CONFIG_DIR unset, empty and set to an absolute directory; does not establish a relative CLAUDE_CONFIG_DIR, what Claude Code really sends as `agent_id`, or identical text in the internal-error deny (see claim 4).

The code diff adds one new branch, reached only from the Bash call site:

```python
# hooks/guard-trusted-writes.py:304-307
    if subagent_bash and (err or tainted):
        why = (...)
        emit("deny", SUBAGENT_BASH.format(why=why)
```
(first lines of the branch, `why` expression elided; excerpt ends :307; enclosing soft_gate() continues to :318 — read)

```python
# hooks/guard-trusted-writes.py:720
                      subagent_bash=bool(data.get("agent_id")))
```

The two inputs the author had not run (main → HEAD):

| Input | main thread | subagent |
|---|---|---|
| MultiEdit, config dir set | ask 22, deny 3, none 29: all identical | same counts: all identical |
| MultiEdit, default or empty config dir | ask 32, deny 12, none 64: all identical | same counts: all identical |
| Bash, config dir set | ask 22, deny 14, none 12: all identical | 22 ask→deny; 14 deny and 12 none unchanged |

In the default config, 88 subagent Bash asks became denies; 40 denies and 83 "none" were unchanged. No input went from ask or deny to "none".

`agent_id` is judged by truthiness: absent, `null`, `""`, `0`, `false` and `[]` keep the ask; `"0"`, `" "`, `7` and `["x"]` are denied.

**Evidence:** `hooks/guard-trusted-writes.py:298-318`, `:665-773`; `S/probe.log`

---

### Submitted claim 2: "The subagent refusal is built without the fetch log's URLs and queries"

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:304-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 110 subagent refusals in Run A, including unreadable markers and a 2000-line log; does not establish that the text holds no session-specific data, since the error form includes the OS error and marker path (claim 3).

`fetch_summary` is called in only one place, the main-thread ask: `"before allowing." + fetch_summary(TAINT_DIR / sid))` (`hooks/guard-trusted-writes.py:318`). The refusal's only variable part is `why`: a fixed phrase, or `({err})` from `taint_state`, which calls `os.stat(TAINT_DIR / sid)` (`:271`) and never opens the file.

A planted URL and query appeared in 0 of the 110 refusals. Main's ask showed them in 45 of the same cases, so the check could have detected a leak. A taint directory whose name contains `{why}` was not re-expanded.

**Evidence:** `hooks/guard-trusted-writes.py:223-276`, `:282-318`; `S/probe.log`

---

### Submitted claim 3: "With a readable marker the refusal contains neither the logged fetch URL nor the marker's path"

**Submitted by:** security-reviewer (pass 2)
**Location:** `hooks/guard-trusted-writes.py:304-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers markers that can be stat'ed (normal, 2000-line, empty, and mode 000); does not establish the same when the stat fails, where the refusal does print the marker's full path.

With a readable marker, `why` is the constant `"this session fetched web content"` (`hooks/guard-trusted-writes.py:306`). None of those refusals held the URL or path.

When the stat fails, the path is shown: `PermissionError: [Errno 13] Permission denied: '<taint dir>/sess'`. This happened in all 40 refusals with an unsearchable directory or a taint "dir" that is a file, and in the one with a 300-character session id. The claim's qualifier excludes these, and the URL was absent there too.

**Evidence:** `hooks/guard-trusted-writes.py:258-276`, `:304-309`; `S/probe.log`

---

### Submitted claim 4: "Main-thread output (exit code, decision, reason) is identical on main and HEAD"

**Submitted by:** security-reviewer (pass 2)
**Location:** `hooks/guard-trusted-writes.py:298-318`, `:160-191`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exit code, decision, reason and stderr for 819 main-thread inputs plus six malformed or deeply nested ones; does not establish other internal-error routes, such as a missing working directory.

All 819 were byte-identical, including an `--agent` session (`agent_type` only). Malformed JSON, a BOM, a list and bad UTF-8 were also identical.

**Counterexample:** JSON nested 200,000 deep. Both guards exit 0 and deny, but the reason says `hit an error at line 640` on main and `line 677` on HEAD. The error handler prints its own source line: `f"line {where} before it could judge this call ({what}), so it refuses the "` (`hooks/guard-trusted-writes.py:183`). The cause is only that lines moved.

Precise version: identical, except for the source line number in the internal-error deny.

**Evidence:** `hooks/guard-trusted-writes.py:160-191`, `:677`; `S/probe.log`

---

### Submitted claim 5: "The refusal and the guide row name the folders to avoid, and the row has the route for a real change"

**Submitted by:** api-consistency-reviewer
**Location:** `guides/sandbox-tool-map.md:44`, `hooks/guard-trusted-writes.py:292-296`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wording of both texts and that the five named folders are the ones where a scratch `.txt` Write asks; does not establish that avoiding the folders is enough, because file names matter too.

- Refusal: "not below a folder named .claude, skills, memories, commands or agents: there a Write can ask too" (`hooks/guard-trusted-writes.py:292-293`).
- Row: "(not below a folder named `.claude`, `skills`, `memories`, `commands` or `agents`)" and "For a real change use Edit or Write, which still asks, or leave it and report it" (`guides/sandbox-tool-map.md:44`).
- Run: a subagent's Write of `m.txt` asked below each of the five folders, and got no opinion in the scratch root, `notes/` and `hooks/`.

**Residue:** a scratch file named `CLAUDE.md` or `x.mdc` in an ordinary scratch folder also asks. Neither text says so.

**Evidence:** `guides/sandbox-tool-map.md:44`, `hooks/guard-trusted-writes.py:282-296`, `:416-430`; `S/probe.log`

---

### Submitted claim 6: "replay.py.txt: an unknown flag and an unparsable --until exit 2 with a message; '--until TIME' with a space is accepted; the summary line prints the cutoff"

**Submitted by:** api-consistency-reviewer
**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:30-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four stated behaviours on a four-call transcript I made; does not establish handling of a parsable `--until` without a timezone, which crashes, or the correctness of the recorded counts in `results/`.

The parser is strict: `ap = argparse.ArgumentParser(allow_abbrev=False)` and `ap.add_argument("--until", type=parse)` (both in `replay.py.txt`).

| Input | Result |
|---|---|
| `--bogus`, `-x`, `--unti=…`, extra positional | exit 2, "unrecognized arguments: …" |
| `--until yesterday`, `--until=`, `--until 2026-13-45T00:00:00Z` | exit 2, "argument --until: invalid parse value: …" |
| `--until` with no value | exit 2, "expected one argument" |
| `--until 2026-12-23T12:30:00Z` (space) and `--until=…` | exit 0, same output, 3 of 4 calls kept, "until 2026-12-23 12:30:00+00:00" |
| no `--until` | exit 0, "until the end" |

**Residue:** `--until 2026-12-23` and `--until 2026-12-23T12:30:00` (no timezone) exit 1 with a traceback: `TypeError: can't compare offset-naive and offset-aware datetimes`, at line 65, `if until is None or at < until:`. These values parse, so they fall outside the claim, but the usage text says only `ISO_TIME`.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:26-37`, `:65`; `S/replay_perf.log`

---

### Submitted claim 7: "The refusal uses the existing emit envelope, and subagent_bash defaults to off, so the file-tool caller of soft_gate is unaffected"

**Submitted by:** api-consistency-reviewer
**Location:** `hooks/guard-trusted-writes.py:298`, `:307`, `:769-770`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the envelope's keys and both `soft_gate` callers in this file; does not establish how Claude Code presents the deny to a subagent, or that a subagent's file-tool ask gets answered.

The signature is `def soft_gate(sid: str, what: str, review: str, subagent_bash: bool = False):` (`:298`). The refusal goes through `emit("deny", …)` (`:307`). The file-tool caller passes no fourth argument:

```python
# hooks/guard-trusted-writes.py:769-770
            soft_gate(sid, f"this write targets a trusted-policy file ({name})",
                      "injected instructions")
```
(excerpt ends :770; enclosing main() continues to :773 — read)

Every refusal had the same JSON keys as main's ask. All 162 subagent asks from Edit, Write and MultiEdit stayed asks with identical reasons.

**Evidence:** `hooks/guard-trusted-writes.py:197-202`, `:298-318`, `:714-720`, `:768-770`; `S/probe.log`

---

### Submitted claim 8: "'git commit -F <file>' by path gets no opinion for a subagent in a marked session, even when the file is named CLAUDE.md in a /tmp folder or lies below ~/.claude/jobs"

**Submitted by:** api-consistency-reviewer
**Location:** `hooks/guard-trusted-writes.py:613-662`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answer to the command text for 21 spellings; does not establish that the earlier Write of that file is unasked (a file named `CLAUDE.md` asks, claim 5), or that git accepts the file.

It holds for the plain form, because `git commit -F` matches no write pattern: `if not has_write: return None` (`:649-650`, joined). "No opinion" was confirmed for:
- `/tmp/scratch/CLAUDE.md`, a quoted path with a space, and `--file=`
- `~/.claude/jobs/j1/CLAUDE.md` and `~/.claude/jobs/j1/hooks-msg.txt`
- a chain with `git add -A &&`
- `2>&1`, `2>/dev/null` and `2>&1 | tail -3`

**Counterexamples:** the write pattern matches words anywhere in the text, including inside the path: `r"|\b(cp|mv|install|rsync)\b"` (`:619`).

| Command | main | HEAD |
|---|---|---|
| `git commit -F /tmp/install/CLAUDE.md` | ask | deny |
| `git commit -F /tmp/fix-install-docs/CLAUDE.md` | ask | deny |
| `git commit -F ~/.claude/jobs/cp-fix/CLAUDE.md` | deny | deny |
| `git commit -F ~/.claude/jobs/install-1/hooks.txt` | deny | deny |
| `git commit -F /tmp/s/CLAUDE.md > log` or `\| tee log` | ask | deny |

The matching is the same on main; HEAD changes only what follows from it. A neutral file name avoided it: `~/.claude/jobs/install-1/msg.txt` got no opinion.

Precise version: no opinion, unless the command redirects or tees to a file, or the path holds a write word (`cp`, `mv`, `install`, `rsync`, `tee`, …) along with a policy file name.

**Evidence:** `hooks/guard-trusted-writes.py:613-662`; `S/probe.log`

---

### Submitted claim 9: "The branch adds no measurable time per guard call" (ordinary, soft on the main thread, soft in a subagent)

**Submitted by:** performance-reviewer
**Location:** `hooks/guard-trusted-writes.py:298-318`, `:714-720`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers whole-process time for three Bash cases at 40 interleaved runs per guard, on a busy machine; does not establish that a difference below about 2 ms is absent, or cover file-tool calls.

| Case | Median main / HEAD (ms) | Paired difference, median | Mean ± standard error |
|---|---|---|---|
| ordinary (`ls -la`) | 25.10 / 25.17 | -0.11 | +0.88 ± 1.10 |
| soft, main thread | 29.10 / 28.61 | -0.33 | -0.92 ± 0.81 |
| soft, subagent | 22.88 / 22.45 | -0.33 | +0.27 ± 0.68 |

Each mean is within about 1.2 standard errors of zero. Confidence is Medium because the load average was 17 to 19. The code agrees: the added work is one dictionary lookup at `:720`, a branch, and one string format on the refusal path, which skips the log read at `:318`.

**Evidence:** `hooks/guard-trusted-writes.py:298-318`, `:714-720`; `S/replay_perf.log`
