# Code Fact-Check Report

**Commit:** e5a0d1c2
**Replication:** k=3

**Repository:** claude-workflows
**Scope:** branch `fix/loops-stuck-on-approval`, full branch against main
**Checked:** 2026-12-23
**Total claims checked:** 47
**Summary:** 30 verified, 11 mostly accurate, 1 stale, 2 incorrect, 3 unverifiable

Merged by script from the `-r1`, `-r2` and `-r3` reports, most severe verdict first. `S/`, `R3/`, `probe.log` and similar name each run's own scratch files; each replicate's report has its table of commands.

## Claim 1: "ask on soft policy paths when the session is web-tainted (a subagent's Bash command is denied there instead of asked)"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Bash and file-tool decisions in a tainted session; does not mention the unreadable-marker case, which behaves the same way.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (1): "Covers soft Bash commands with and without `agent_id` in a marked session; does not establish the unreadable-marker case, which the line omits." · r3 (1): "Covers the soft tier in a marked session for both callers; does not establish the unreadable-marker case, which the line omits."
**Text from:** r1, its claim 1

`if subagent_bash and (err or tainted):` leads to `emit("deny", …)` (`hooks/guard-trusted-writes.py:300-305`; whole function read). E4 gives deny for the subagent and ask for the main thread.

**Evidence:** `hooks/guard-trusted-writes.py:294-314`, `S/probe.txt`


---

## Claim 2: FP-217 row

**Location:** `docs/failure-patterns.md:359`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the categories, the number, the ref and the described cause; "87 minutes" matches the brief but was not re-measured.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (2): "Covers vocabulary, the ref's existence and the mechanism ("the guard asked every caller"); does not establish the 87-minute figure (Claim 6)." · r3 (2): "Covers the number, the vocabulary, the ref and the match with the fix; "87 minutes" is only traced to the brief, not to a transcript."
**Text from:** r1, its claim 2

Both categories exist: `environment-divergence` (`docs/failure-patterns.md:63`) and `rekey-the-guard` (`:89`). The ref file exists. The brief says "The 12 waits were 10 to 87 minutes".

**Evidence:** `docs/failure-patterns.md:63`, `docs/failure-patterns.md:89`, `docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`


---

## Claim 3: Rubric counts and "Fixed" rows

**Location:** `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md:8-50`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tallies and every Fixed row against HEAD; not the severities or the critics' reasoning.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (3): "Covers whether each named fix is present at HEAD; does not establish that the new wording is free of other faults (Claims 8, 20 and 22)." · r2 (35): "Covers the counts; the "PASSES REVIEW" status is for pass 1 only, and "Confirmed Good" still reads "Pending the final pass."" · r3 (3): "Covers each Fixed row against HEAD and the "0 red, 10 amber, 12 green" count; does not endorse severities or the "PASSES REVIEW" status. "Confirmed Good" still reads "Pending the final pass.""
**Text from:** r1, its claim 31

- Tallies: 0 red, A1 to A10, C1 to C12, as stated.
- A1, A2, A5, A6, A7, C4: present in the refusal (claims 19 to 23); A7 also in the research doc at `:18`.
- A3: claims 16 and 18. A4: claim 26. A8: claim 14. A9: claim 10. A10: claim 28.
- C1: the file exists. C2: claim 15. C3: the list now appears only in the ask. C6: the script is stored. C12: claim 30.
- "Adds about 40 lines" to the hook: 43 added, 6 removed.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md:20-50`, `S/probe.txt`


---

## Claim 4: Six override-log rows

**Location:** `docs/reviews/override-log.md` (the last six rows)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with rubric rows C5 and C7 to C11 and the factual parts of each reason. "Three pieces of advice" leaves out a fourth shared one, the Edit or Write route.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (4): "Covers the match to rubric C5, C7, C8, C9, C10 and C11 and their factual parts; does not judge the dispositions or the "about 30 lines" count." · r3 (4): "Covers the row-to-rubric mapping (C5, C7, C8, C9, C10, C11) and the code facts stated; does not judge the dispositions."
**Text from:** r1, its claim 32

- Every disposition matches its rubric row.
- "One caller sets it": only `hooks/guard-trusted-writes.py:716` passes `subagent_bash`.
- "A mismatch stops the script at an assertion": `assert src.count(old) == 1, old`, followed by `|| exit 1`.
- "Over 1,500 lines": the older test file has 1523.

**Evidence:** `hooks/guard-trusted-writes.py:710-716`, `:764-766`; `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:30-47`


---

## Claim 5: "What exists" (soft tier, `soft_gate` asks, one marker per session, the quoted `agent_id` description)

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:18-21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Describes the guard before the change. "Nothing in the hook reads who is calling" is no longer true at HEAD, by design.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (5): "Covers the regexes, the marker key and the text in the installed 2.1.357 binary; does not establish that every kind of subagent sets the field." · r3 (5): "Covers the guard before this change and the text in the installed binary; "Nothing in the hook reads who is calling" describes 8077cfd5, not HEAD, where `:716` reads it."
**Text from:** r1, its claim 3

- The kinds match `SOFT_FRAG`: `\.claude/(skills|memories|commands|agents)` and `(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)` (`hooks/guard-trusted-writes.py:639-641`).
- The installed 2.1.357 binary holds the text: "Present only when the hook fires from within a subagent (e.g., a tool called by an AgentTool worker). Absent for the main thread, even in --agent sessions. Use this field (not agent_type) to distinguish subagent calls from main-thread calls."

**Evidence:** `hooks/guard-trusted-writes.py:639-658`, `hooks/web-taint-mark.py:52-60`, `/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe`


---

## Claim 6: The measured table and the replay result ("no Bash call of the session asks, and the two Write asks stay")

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:27-30`, `:189`; `runs/guard-subagent-deny-2026-12-23/results/replay.txt`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between the document and the recorded output, and the record's internal sums; does not re-derive the counts from the private transcripts.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (15): "Covers the test runs and the agreement of doc and records; does not re-run the replay on the real transcripts or the live run." · r3 (6): "Covers agreement between the doc and the stored record; does not establish that the record matches the private transcripts."
**Text from:** r1, its claim 4a

- The record without `agent_id` gives Bash asks of 5, 6 and 12, and Write asks of 1, 0 and 1. That is the table.
- With `agent_id` set there is no `Bash ask` row, and two `Write ask` rows.
- The rows sum to the stated 3465 and 4191 calls. The named guard blob, 4fceec43, is HEAD's.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:1-33`


---

## Claim 7: Transcript details ("None writes a policy file", "Four hold no write at all", "324 calls … no ask", "17.7 minutes", some short ones preceded the first fetch)

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:32-34`, `:177`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the facts read from the session's transcripts; the record does not contradict any of them.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2 (6): "Covers agreement with the recorded counts only; does not establish the 87, 17.7 and 324 figures or the reading of the 23 commands." · r3 (8): "Covers only that no checked-in record settles these; the counts are consistent with the brief (12) and `replay.txt` (one Write ask over 10 minutes), and the `node -c` mechanism itself is confirmed in Claim 16."
**Text from:** r1, its claim 4b

Checking needs the private transcripts, which the brief puts off limits. The committed record holds counts by wait band only (paraphrased — no quote available because the claim covers absence of data).

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:1-33`


---

## Claim 8: "A replay of every Bash, Edit, Write and MultiEdit call of session 2d0ab6ea's subagents"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the kept script replays; does not establish whether any left-out row held a tool call, nor that the first measurement used this same script.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** none
**Text from:** r3, its claim 7

- The record says "1919 untimed rows left out" (`results/replay.txt:4`). The script skips any list-content message with no timestamp: `if "timestamp" not in row: untimed += 1; continue`.
- A tool call in such a row is not counted, and the doc does not mention it.
- Precise version: every such call in a row that has a timestamp, with 1,919 message rows left out.
- The conclusion that no subagent Bash call asks does not depend on this (Claim 6).

**Evidence:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:43-60`, `runs/guard-subagent-deny-2026-12-23/results/replay.txt:4`


---

## Claim 9: "There the target is known, so every ask is about a real policy file"

**Location:** research doc `:133` (the shorter "there the target is known" is also at `hooks/guard-trusted-writes.py:124`)
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "every ask is about a real policy file" half, which carries the verdict; the path being known is true. Does not judge the choice to keep the ask.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Incorrect · r3=— · single-replicate detection
**Replicate annotations:** none
**Text from:** r2, its claim 8

The file-tool tier goes by path segments, so scratch files and fixtures ask too:

```python
# hooks/guard-trusted-writes.py:421-426
    if set(low) & _SOFT_SEGS and suffix in (".md", ".txt", ""):
        return True
    if name in ("claude.md", "agents.md", "claude.local.md", "managed-settings.json") \
            or suffix == ".mdc":
        return True
    return ".claude" in low
```

P1, a subagent's Write in a marked session:
- `WRITE fixture settings ask` (`<scratchpad>/w/.claude/settings.json`)
- `WRITE scratch agents dir md ask` (`<scratchpad>/agents/brief.md`)
- `WRITE job tmp ask` (`~/.claude/jobs/j/tmp/a.py`)

The doc contradicts itself at `:177`: "One Write waited 17.7 minutes in the measured session, on a test fixture". The repo's open entry Q-515 (whether the guard should let scratch files pass without asking) says of 67 recorded prompts "None aimed at a file it protects", 37 of them scratch files.

This sentence is a stated reason for keeping the ask in subagents. A true version: the path is known, but the ask also catches scratch files and fixtures whose path looks like a policy path.

**Evidence:** `hooks/guard-trusted-writes.py:414-426`, research doc `:177`, `docs/working/questions.md` (Q-515), probe.log


---

## Claim 10: "`WRITE_PRIMITIVE` reads `/home/node/... -c` as `node -c`, so `head -c` on a skill counts as a write"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:223` (also `:33`, "as in `head -c 29000`")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of path and `-c`; does not dispute that four of the asks came from this pattern.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (10): "Covers the regex's behavior; does not establish that four of the 23 asks came from it." · r3 (16): "Covers the pattern and two orders of the command; does not check the "four of the 23" count."
**Text from:** r1, its claim 5

The pattern needs `node` before ` -c`: `\b(python[0-9.]*|node|perl|ruby)\b[^\n]*\s-[ce]\b` (`hooks/guard-trusted-writes.py:616`). E4, HEAD guard, subagent:

- `head -c 29000 /home/node/.claude/skills/s/SKILL.md`: no opinion
- `cat /home/node/.claude/skills/s/SKILL.md | head -c 100`: deny

Precise version: a `head -c` that comes after a `/home/node/…` path on the same line counts as a write. The wording at `:197` ("with a later ` -c`") is already right.

**Evidence:** `hooks/guard-trusted-writes.py:609-617`, `S/probe.txt`


---

## Claim 11: "5 of the 8 cases fail there; the other 3 pin what must not change"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test file both as first committed and at HEAD, against the guard at 8077cfd5.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (7): "Covers the test file at HEAD against both guards; each failing case stops at its first failure, so later assertions in it are not shown failing." · r3 (9): "Covers the test file as first committed, at 6aeac81f and at HEAD, against the 8077cfd5 guard; on that guard, that the first case's shapes give `ask` is shown by the probe's equivalent, not the exact three strings."
**Text from:** r1, its claim 6a

It still holds at HEAD. In E2, cases 1, 2, 4, 5 and 7 fail and 3, 6 and 8 pass, for both versions of the file.

**Evidence:** `S/bats-base-head.txt`, `S/bats-base-first.txt`


---

## Claim 12: "the first case shows `ask` for the brief's three shapes with an `agent_id`"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:38`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test output shows on the old guard; the underlying fact, that all three asked, is right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2 (7): "Covers the test file at HEAD against both guards; each failing case stops at its first failure, so later assertions in it are not shown failing." · r3 (9): "Covers the test file as first committed, at 6aeac81f and at HEAD, against the 8077cfd5 guard; on that guard, that the first case's shapes give `ask` is shown by the probe's equivalent, not the exact three strings."
**Text from:** r1, its claim 6b

The case stops at its first mismatch, so on the old guard it shows `ask` for the first shape only: "want '0 deny', got '0 ask' (agent 'agent1') for: cat > /tmp/scratch/a.py …". The other two follow from the code. The old guard never reads `agent_id`, and all three shapes ask on the main thread in E1. Precise version: "the first case fails with `ask` at the first of the brief's three shapes; all three ask on that guard".

**Evidence:** `S/bats-base-head.txt`, `test/hooks/guard-subagent-deny.bats:92-99`


---

## Claim 13: Prior failures, the Q-048 withdrawal, and decision 014's pruned option

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:58-61`, `:65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the entries exist and say what is attributed to them; not whether other relevant patterns were missed.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2 (14): "Covers existence and gist; does not re-verify those records' own findings."
**Text from:** r1, its claim 7

- FP-055, FP-127 and FP-185 carry `cause:overbroad-guard fix:narrow-the-guard`.
- FP-073 is "guard-defers-to-deny-rules-that-were-never-wired". FP-203 is the raw-JSON reason that exited 1.
- 014 line 77 reads "[4 deny-with-guidance hook]: dominated by the post-failure hint hook — predicting denials duplicates settings".
- The Q-048 rubric file exists, and the guard header (`:103-108`) tells the same history.

**Evidence:** `docs/failure-patterns.md:197`, `:215`, `:269`, `:327`, `:345`; `hooks/guard-trusted-writes.py:103-111`


---

## Claim 14: Pre-mortem guards and the bypass table ("No family is newly open")

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:150-171`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed families and about 40 probe commands against both guards; not every possible command. The code-level argument covers the rest: the only changed branch turns an ask into a deny.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (13): "Covers the changed branch and sampled shapes; does not prove the text rules catch every spelling, which the table itself disclaims." · r3 (13): "Covers every row that names a command shape, a missing `agent_id` and an unreadable marker; "Removed by the agent: not covered" was read, not run."
**Text from:** r1, its claim 8

- In E4 no command goes from ask or deny on the base to no opinion at HEAD.
- `ln -sf`, `git checkout x -- CLAUDE.md`, `skil""ls` and a script by path get no opinion on both guards, as the table says.
- `sed -i … skills/x/SKILL.md` also gets no opinion, as `:133-134` and `:224` say.
- The new branch sits inside `if tier == "soft":` (`hooks/guard-trusted-writes.py:710`), after the hard check.

**Evidence:** `hooks/guard-trusted-writes.py:686-717`, `S/probe.txt`


---

## Claim 15: "These ways of writing one must still be stopped, and each is pinned (`real_writes`…)"; "No command that is stopped today passes"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:11`, `:40-52`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all listed shapes and the changed branch by reading; does not cover shapes the guard already missed (`TODO(A8)`, `TODO(N2)`).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none
**Text from:** r3, its claim 10

- Every listed shape has an entry in `REAL`, tested in both callers.
- The only new branch turns an `ask` condition into a `deny`: `if subagent_bash and (err or tainted):` (`:300`).
- Tier selection (`bash_targets`) is not in the diff.

**Evidence:** `test/hooks/guard-subagent-deny.bats:73-109`, `hooks/guard-trusted-writes.py:294-314`, `R3/tests.log`


---

## Claim 16: Which paths an Edit asks for

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all nine named paths in this checkout on the base and HEAD guards; the image's installed guard was not run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (11): "Covers all nine on both guards with a HOME that links to no checkout; on a bare host where `~/.claude/CLAUDE.md` links into the checkout, that file is denied instead." · r3 (11): "Covers the nine absolute paths in this checkout with an ordinary home, on the 8077cfd5 and HEAD guards; does not hold for `global-instructions/CLAUDE.md` on a bare host whose live global file links to it (denied there)."
**Text from:** r1, its claim 9

E4: the first five paths ask and the last four get no opinion, on both guards. All nine get no opinion in an unmarked session. All nine files exist.

**Evidence:** `S/probe.txt`


---

## Claim 17: "What else can hang a background agent"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:175-183`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every hook wired in `hooks/wiring.json`; Claude Code's own prompt under `.claude/` rests on the cited comment and was not re-measured.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (12): "Covers every hook in `hooks/wiring.json` and its `permissions` block; does not establish Claude Code's own prompts, or that the list names every scratch location the guard asks about (Claim 8)." · r3 (12): "Covers the wiring file and each hook's outputs; does not test Claude Code's own prompts. `web-taint-mark.py` is not in the "cannot hang" list, though it too gives no decision."
**Text from:** r1, its claim 10

- `permissions` in `hooks/wiring.json:135-147` holds only `"deny"`.
- The auto-approve hook "emits one decision, "allow", or nothing" (`hooks/auto-approve-allowed-commands.sh:53-54`). It refuses substitutions, loops, file redirects and the listed wrappers (`:734-736`, `:792`, `:924-944`).
- `live-verify-gate.sh` and `claude-config-audit.sh` answer by exit 0 or 2. No `permissionDecision` occurs in them, nor in the logging and reminder hooks (paraphrased — no quote available because the claim covers absence of matching grep results).
- `scripts/build-loop.sh:755-757`: "each Write there asks, and an allow rule does not stop that".

**Evidence:** `hooks/wiring.json:54-147`, `hooks/live-verify-gate.sh:86-250`, `hooks/claude-config-audit.sh:41-124`, `scripts/build-loop.sh:755-757`


---

## Claim 18: Results: tests pass, and the live-run summary

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:187-188`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Tests were executed; the live run was checked from its record, not repeated.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (15): "Covers the test runs and the agreement of doc and records; does not re-run the replay on the real transcripts or the live run." · r3 (14): "Covers a rerun of the three test files and a reading of the live record; the live run itself was not repeated (the brief forbids it)."
**Text from:** r1, its claim 11

E1 passes 8 of 8 and E3 passes 144 of 144. Neither older test file is in the branch diff. `live.txt` shows two prompts on the base and one on the new guard, and the same `session_id` for both callers in each run. The main thread's call is logged before the subagent's (`live.txt:5-6`), which fits a background agent.

**Evidence:** `S/bats-head.txt`, `S/bats-old.txt`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:3-29`


---

## Claim 19: "Review state"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:191-197`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Q-506 account, the rubric pointer, the text changes and the two example reads; not the first reviewer's own files.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (16): "Covers agreement with the archive, history and guard; does not establish from the transcript that the reviewer was held." · r3 (15): "Covers the history as the repo records it, the changes to the refusal, and the two reads refused alone; that the stopped reviewer was held rests on the dev cycle's notes, not a transcript I saw."
**Text from:** r1, its claim 12

- Q-506: "the reviewer sent two commands together, one came back, and the other gets `ask` when replayed through the guard" (`docs/working/questions-archive.md:17030`).
- E4: a skill `cat` with a later ` -c`, and `grep -n '->'` on a skill, are each denied alone. A Read call gets no opinion.
- The rubric file exists.

**Evidence:** `docs/working/questions-archive.md:17018-17031`, `S/probe.txt`


---

## Claim 20: "Agent-tool subagents do too (Claude Code 2.1.357)" and the bullet on subagents

**Location:** `guides/bare-host-hook-wiring.md:199-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shared session id on 2.1.357 and the guard's answers; not other releases.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (17): "Covers one recorded Agent-tool run and the guard's answers; does not establish other releases or agent kinds." · r3 (18): "Covers the decisions by probe and the shared id by the stored live record for 2.1.357; not other releases."
**Text from:** r1, its claim 13

Main and subagent rows share one id in both runs (`live.txt:5-7`, `:19-21`). In E1, case 8 asks for a subagent's Edit, Write and MultiEdit. The guide's manual check at `:170` sends no `agent_id`, so its "ask" still holds.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:5-21`, `S/bats-head.txt`


---

## Claim 21: "The main thread is asked; a subagent's Bash command is refused instead … its Edit or Write still asks"

**Location:** `guides/cc-isolated-usage.md:205-207`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft-tier files; hard-tier writes are refused for every caller, which this paragraph does not discuss.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (18): "Covers soft files; global hooks, settings and instruction files are denied or deferred for every caller, which the paragraph does not say." · r3 (19): "Covers the three decisions and "lists the last five" for the review prompt; does not cover files the guard denies for everyone."
**Text from:** r1, its claim 14

Same evidence as claims 1 and 13. "Lists the last five" matches `_LOG_SHOWN = 5` (`hooks/guard-trusted-writes.py:213`), and the list now appears only in the ask.

**Evidence:** `hooks/guard-trusted-writes.py:213`, `:294-314`


---

## Claim 22: "In a subagent, after any web fetch in the session: a Bash command that writes something and names a skill or instruction file" is refused

**Location:** `guides/sandbox-tool-map.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the trigger; the row's three substitutes and its reason are right (Claim 24).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1 (15): "Covers the soft tier and the three alternatives; "skill or instruction file" is shorthand that leaves out memory, command and agent files. The global instruction file is refused for the main thread too." · r2 (19): "Covers trigger, reason and the split, Read and by-path routes; does not mention an unreadable marker, and its Write route has the limit in Claim 22."
**Text from:** r3, its claim 20

- "Names a skill" holds only for a path under `.claude/`. `echo > skills/x/SKILL.md` in a checkout gets no opinion.
- `memories`, `commands` and `agents` under `.claude/` also trigger it.
- Precise version: "names an installed skill, memory, command or agent file (`.claude/…`) or an instruction file".
- The error is on the cautious side.

**Evidence:** `hooks/guard-trusted-writes.py:639-641`, `R3/probe.log`


---

## Claim 23: Header, Bash tiers: "SOFT = a CLAUDE.md with no home/global indicator anywhere … From a subagent … a SOFT command that would ask is denied instead"

**Location:** `hooks/guard-trusted-writes.py:117-126`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tier definition the new paragraph rests on and the deny itself; the 12 and 87 figures are Claim 6.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1 (16): "Covers the tier behaviour, "a deny lets nothing through that the ask stopped", and the 12 commands over ten minutes; the 87-minute maximum comes from the brief only." · r3 (21): "Covers the added text; "12 such commands waited 10 to 87 minutes" is traced to the brief only. The unchanged opening of the Bash SOFT tier (`:117`) still names only a CLAUDE.md, though the code's soft tier is wider."
**Text from:** r2, its claim 20

The new sentences are right, including "A deny lets nothing through that the ask stopped" and "The file tools still ask, in a subagent too". The definition above them predates this branch and names only CLAUDE.md. The code's soft tier also holds `\.claude/(skills|memories|commands|agents)`, `AGENTS.md`, `CLAUDE.local.md` and `.mdc` (`:640-641`), which is the case that hung agents. The precise version lists them.

**Evidence:** `hooks/guard-trusted-writes.py:117-126`, `:639-657`, probe.log


---

## Claim 24: "The first two shapes name a CLAUDE.md, so they are SOFT (ask when tainted, Q-035)"

**Location:** `hooks/guard-trusted-writes.py:590-591`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the parenthesis, in a Bash comment the branch did not touch; the tier named is right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Text from:** r1, its claim 17

"Ask when tainted" now lacks a qualifier: for a subagent the same shapes are denied (`subagent_bash=bool(data.get("agent_id"))`, `:716`). Precise version: "SOFT (when tainted: ask, or deny in a subagent)". The similar comment at `:570` ("SOFT never denies") sits in `classify_path`, which serves only the file tools, and stays true there.

**Evidence:** `hooks/guard-trusted-writes.py:588-601`, `:710-716`, `:568-571`


---

## Claim 25: `taint_state` docstring, "the caller stops the call (H2)"

**Location:** `hooks/guard-trusted-writes.py:257-265`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a too-long name and a taint dir that is a file; the unsearchable-dir case was read, not run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (21): "Covers marked, missing, unreadable and no-session-id states and the `agent_id` variants; "only for a subagent's call" rests on the binary's description and one live run." · r3 (22): "Covers missing marker, missing dir, no session id, over-long id, and dir-is-a-file, for both callers; an unsearchable dir (permissions) and the docstring's Python 3.11 remark were not run."
**Text from:** r1, its claim 18

`except (OSError, ValueError) as e: return None, …` (`:273-274`) leads `soft_gate` to deny (`:300`) or ask (`:306`). E4 shows both callers stopped and the error named. `soft_gate` is the only caller.

**Evidence:** `hooks/guard-trusted-writes.py:256-314`, `S/probe.txt`


---

## Claim 26: Comment above `SUBAGENT_BASH` ("It leaves out the ask's fetch list")

**Location:** `hooks/guard-trusted-writes.py:276-279`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal's own text; not other places an agent could see fetch targets, such as the marker file.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (21): "Covers marked, missing, unreadable and no-session-id states and the `agent_id` variants; "only for a subagent's call" rests on the binary's description and one live run." · r3 (22): "Covers missing marker, missing dir, no session id, over-long id, and dir-is-a-file, for both callers; an unsearchable dir (permissions) and the docstring's Python 3.11 remark were not run."
**Text from:** r1, its claim 19

`fetch_summary` is called only in the `if tainted:` ask (`:312-314`). Case 5 pins `!= *"example.test"*` in the refusal and its presence in the ask.

**Evidence:** `hooks/guard-trusted-writes.py:294-314`, `test/hooks/guard-subagent-deny.bats:127-137`


---

## Claim 27: `soft_gate` docstring

**Location:** `hooks/guard-trusted-writes.py:295-298`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three outcomes and the shipped deny rules; a user's own added deny rules are not considered.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (21): "Covers marked, missing, unreadable and no-session-id states and the `agent_id` variants; "only for a subagent's call" rests on the binary's description and one live run." · r3 (22): "Covers missing marker, missing dir, no session id, over-long id, and dir-is-a-file, for both callers; an unsearchable dir (permissions) and the docstring's Python 3.11 remark were not run."
**Text from:** r1, its claim 24

The deny condition, `err or tainted`, is the union of the two ask conditions below it (`:300`, `:306`, `:312`). The Edit denies in `hooks/wiring.json:142-145` name only hard paths.

**Evidence:** `hooks/guard-trusted-writes.py:294-314`, `hooks/wiring.json:135-147`


---

## Claim 28: Comment on `agent_id`, `agent_type` and absence

**Location:** `hooks/guard-trusted-writes.py:713-715`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Claude Code 2.1.357's own description and the guard's answer to absent, empty and null values; an `--agent` session was not run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (21): "Covers marked, missing, unreadable and no-session-id states and the `agent_id` variants; "only for a subagent's call" rests on the binary's description and one live run." · r3 (27): "Covers the binary's own description at 2.1.357 and the guard's answer; an `--agent` session was not run."
**Text from:** r1, its claim 25

The binary's text (claim 3) says the same. Case 6 shows ask for `agent_type` alone and for an empty or null `agent_id`. `live.txt` has `has_agent_id` true only on subagent rows.

**Evidence:** `test/hooks/guard-subagent-deny.bats:139-147`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:5-7`


---

## Claim 29: Refusal: "Put prose that names the file …, or a script that only reads it, in a file with the Write tool and pass that file by path"

**Location:** `hooks/guard-trusted-writes.py:288-290`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answer to the Write and to the by-path command for several scratch locations; does not establish Claude Code's own permission prompts.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1 (20): "Covers each named route on simple examples with scratch paths; does not establish that every reading command can be split. `grep … skills > hits` and `cp <skill> /tmp/x` are single acts, and for those the Read tool or a read-only script is the working route." · r3 (24): "Covers the write alone, the read alone, the Read tool, `git commit -F`, Write of prose or a script to a scratch path, and running it by path; "no opinion" does not mean Claude Code's own permission rules allow it."
**Text from:** r2, its claim 22

For an ordinary scratch path the route works. P1 gives `none` for a Write of prose, `.md`, extensionless or `.py` files, for `git commit -F`, and for `python3 <file>` and `bash <file>`.

The text sets no limit on where the file goes, and in some places the Write itself asks, which is the unseen prompt this change exists to avoid:
- a job's own scratch folder: `WRITE job tmp ask` (`~/.claude/jobs/j/tmp/a.py`)
- a scratch folder named `agents`, `skills`, `commands` or `memories` holding `.md`, `.txt` or extensionless files: `WRITE scratch agents dir md ask`

Q-515 (whether scratch files should pass without an ask) counts 31 recorded asks in the first location. The precise version adds "at a path outside any `.claude`, skills or agents folder".

**Evidence:** `hooks/guard-trusted-writes.py:414-426`, `docs/working/questions.md` (Q-515), probe.log


---

## Claim 30: "(a skill, memory, command or agent file, a CLAUDE.md, CLAUDE.local.md or AGENTS.md, or an .mdc rule)"

**Location:** `hooks/guard-trusted-writes.py:281-283`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the kinds in `SOFT_FRAG`; the four folder kinds count only under `.claude/`, so a checkout's own `skills/x/SKILL.md` never triggers this text.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (23): "Covers each route's answer from the guard and the list against `SOFT_FRAG`; a read whose own output is redirected (`grep … > log`) splits only by dropping the redirect, which the text does not spell out." · r3 (23): "Covers the list against `SOFT_FRAG` in both directions; it does not mean every such file is caught, because "memory" is `.claude/memories` only and a write under `.claude/projects/x/memory/` gets no opinion."
**Text from:** r1, its claim 21

The list matches `SOFT_FRAG` (`:639-641`) kind for kind, and E4 denies one example of each.

**Evidence:** `hooks/guard-trusted-writes.py:639-641`, `S/probe.txt`


---

## Claim 31: "make that change with the Edit or Write tool, where the owner can be asked"

**Location:** `hooks/guard-trusted-writes.py:290-291`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "can be"; does not mean an ask always follows. A bare `CLAUDE.md` with the working directory at home is denied for Edit too.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (23): "Covers each route's answer from the guard and the list against `SOFT_FRAG`; a read whose own output is redirected (`grep … > log`) splits only by dropping the redirect, which the text does not spell out." · r3 (25): "Covers soft files by Edit, Write and MultiEdit in a marked session and by Edit with an unreadable marker; "can be" is right rather than "is", since a file that turns out to be the live global one is denied or deferred to a deny rule."
**Text from:** r1, its claim 22

Edit or Write asks on skill, agent, `.mdc`, `CLAUDE.local.md`, `AGENTS.md` and project `CLAUDE.md` paths (E4). The exception in the scope line was reproduced: Bash deny, then Edit deny.

**Evidence:** `S/probe.txt`, `hooks/guard-trusted-writes.py:757-766`


---

## Claim 32: Unreadable-marker tail: "Name the guard's error in your report too: only the owner can fix it, outside Claude."

**Location:** `hooks/guard-trusted-writes.py:304-305`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers when the tail appears and that the error is named; whether an agent ought to repair it is a rule, not a fact.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1 (23): "Covers that the tail and the error text appear exactly when `err` is set; "only the owner can fix it" is a practical statement that matches the ask's own "outside Claude", not a tested limit." · r3 (26): "Covers that the error is in the text and the tail appears only then; "only the owner can fix it" agrees with the ask's "fix what the error names, outside Claude" but is guidance, not something the code enforces."
**Text from:** r2, its claim 24

The tail appears only on an error, and the text names it (P1: "NotADirectoryError: [Errno 20] Not a directory: …"). "Only the owner can" is a rule worded as a fact. The marker directory defaults to `/tmp/cc-web-taint` (`:193`), and no guard rule stops the same user's process from repairing it. A session id too long for a file name is not something the owner can repair in place either. Minor; "leave the fix to the owner" would be exact.

**Evidence:** `hooks/guard-trusted-writes.py:193`, `:273-274`, `:300-305`, probe.log


---

## Claim 33: Marker hook docstring, and "will ask for review or be refused"

**Location:** `hooks/web-taint-mark.py:7-8`, `:85-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers writes the guard recognises; a write its text rules miss is neither asked nor refused, as `TODO(N2)` and `TODO(A8)` say.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (17): "Covers one recorded Agent-tool run and the guard's answers; does not establish other releases or agent kinds." · r3 (28): "Covers the shared session id in the named record; the marker hook itself did not run there, since the wrapper creates the marker."
**Text from:** r1, its claim 26

Both outcomes occur in E4, and the marker suite passes in E3. The docstring's cited folder exists and shows the shared id.

**Evidence:** `S/probe.txt`, `S/bats-old.txt`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:5-7`


---

## Claim 34: "later writes to policy files (skills, CLAUDE.md, .claude/) will ask for review or be refused"

**Location:** `hooks/web-taint-mark.py:85-86`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against the guard for file tools and Bash; the added words "or be refused" are right, and the rest is older than this branch.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1 (26): "Covers writes the guard recognises; a write its text rules miss is neither asked nor refused, as `TODO(N2)` and `TODO(A8)` say." · r2 (25): "Covers the file tools and the Bash spellings the guard recognises; does not cover the documented gaps (scripts by path, a checkout's `skills/` through Bash), which get no opinion."
**Text from:** r3, its claim 29

- True for Edit and Write.
- For Bash the list is too wide. `echo > .claude/x`, `echo > ~/.claude/projects/x/memory/a.md` and `echo > skills/x/SKILL.md` get no opinion.
- A precise version would say "most later writes", or name the file tools. Low consequence: the message overstates the protection to the owner.

**Evidence:** `hooks/guard-trusted-writes.py:638-658`, `R3/probe.log`


---

## Claim 35: replay.py.txt header: usage, options, wait definition, "Every Bash, Edit, Write and MultiEdit call is asked", "Prints counts only"

**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:1-15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script on an invented transcript; whether real sessions keep transcripts in subfolders was not checked, since the private directory is off limits.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1 (27): "Covers all options and the wait definition on a transcript I made. Not stated in the header: the guard runs with the caller's HOME, and `--list` also prints the answer and one line per call beside the counts. No content is printed." · r3 (30): "Covers usage, options, marker, wait and output on a transcript I made; not its behaviour on real transcripts."
**Text from:** r2, its claim 26

These work as described:
- Read calls are left out.
- `--until` and `--list` behave as stated; `--list` prints tool, answer, seconds and agent, with no content.
- 59 s, 600 s and 601 s fall in the three buckets.
- Rows with no timestamp are counted as left out.

"Every … call" is limited to transcripts directly in the folder: `files = sorted(root.glob("*.jsonl"))` (`:40`). P1 put a second transcript with one Bash call in a subfolder, and the script reported "1 transcripts, 4 calls". Calls from any nested transcript are skipped without a message. This matters because the research doc tells the next cycle to use this script as its check for remaining asks.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:40-72`, probe.log ("REPLAY")


---

## Claim 36: results/replay.txt: "Counts … (guard blob 4fceec43)", over session 2d0ab6ea

**Location:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:1-33`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers internal consistency only; does not establish that the counts came from those transcripts and that blob.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Unverifiable · r3=— · single-replicate detection
**Replicate annotations:** none
**Text from:** r2, its claim 27

The format is what the script prints, both sections add up, and the blob is HEAD's guard. Confirming the source needs a re-run on private transcripts.

**Evidence:** `results/replay.txt:1-33`


---

## Claim 37: `run-live.sh.txt` header

**Location:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:2-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the script sets up and logs, read whole; "no network" was not tested, since running it was out of bounds.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (29): "Covers the script and harness by reading, as the brief forbids running it; "no network" means only the loopback fake API is configured, not that egress is blocked." · r3 (31): "Covers the script and the fake API by reading, and the record; it was not run, as instructed, so "no network" rests on the harness's design."
**Text from:** r1, its claim 28

The main script holds an `Agent` call then `hold`; the subagent's holds `hold` then the `cat` (`"sub": [hold, "cat @CFG@/skills/s/SKILL.md"]`). The hook command creates the marker, logs with `jq`, and pipes the saved input to the guard. It also logs `agent_type` and the command, which the header leaves out.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:16-85`


---

## Claim 38: Live-verified trailer of e5a0d1c2: guard blob 4fceec43 and the behaviour described

**Location:** commit e5a0d1c2a; `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-29`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blob, the refusal text and the recorded outcomes; the live run itself was not repeated.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (28): "Covers the blob, the refusal text and the recorded outcomes; the live run was not repeated, and that the subagent ran in the background is inferred." · r3 (32): "Covers the blob, version, outcomes and text; the record does not name the base commit, so "base 8077cfd5" and "from a copy in a scratch dir" rest on the trailer."
**Text from:** r1, its claim 29a

- `git hash-object hooks/guard-trusted-writes.py` at HEAD gives `4fceec434226cd79a77bba54f0058e173c3425fe`, which is line 2 of the record.
- The refusal in `live.txt:26` equals the text HEAD emits, character for character (E4: `live text == head text: True`).
- The subagent prompted on the base (`:13`) and got the deny on the new guard (`:26`). Its follow-up read ran (`:27`). The main thread prompted on both (`:12`, `:25`).
- The older trailer in 6aeac81f5 names e09e64d3, which is that commit's guard blob.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-29`, `S/probe.txt`


---

## Claim 39: The same trailer, "base 8077cfd5"

**Location:** commit e5a0d1c2a
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only which commit served as the base; the recorded base behaviour fits that commit.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Verified · r3=Verified
**Replicate annotations:** r2 (28): "Covers the blob, the refusal text and the recorded outcomes; the live run was not repeated, and that the subagent ran in the background is inferred." · r3 (32): "Covers the blob, version, outcomes and text; the record does not name the base commit, so "base 8077cfd5" and "from a copy in a scratch dir" rest on the trailer."
**Text from:** r1, its claim 29b

The record says only `== base guard` (`live.txt:3`). The script records the hash of the new guard and not of the base. 8077cfd5's guard blob is 279d869e, the same as main's. A record line with the base commit or blob would settle it.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-3`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:68-75`


---

## Claim 40: Test names and comments

**Location:** `test/hooks/guard-subagent-deny.bats:1-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its assertions. "Never passes" (case 2) means the 14 listed shapes, and "names the error" (case 7) is tested for one error.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (30): "Covers what each case asserts; case 4 tests the split and `git commit -F` but not the Write or script-by-path routes, and case 7 uses only a too-long name." · r3 (33): "Covers all eight names and the comments; case 4, "the way round the deny names works", asserts the two-command split and `git commit -F` only, so the Read tool, the Write tool and a script run by path are unpinned (my probe covers them)."
**Text from:** r1, its claim 30

- Case 4 also asserts that `git commit -F` gets no opinion.
- Case 5 asserts the rule sentence and that the fetch target is absent.
- Case 8 now loops over Edit, Write and MultiEdit, and checks the hard text in marked and unmarked sessions.

**Evidence:** `S/bats-head.txt`, `test/hooks/guard-subagent-deny.bats:92-177`


---

## Claim 41: "one Write to a fixture under .claude/ still asks, by choice"

**Location:** commit 6aeac81f5 (Notes)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count only; that a Write keeps its ask is right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Text from:** r1, its claim 33a

The record shows two Write asks: one over 10 minutes and one under 1 minute (`results/replay.txt:30-31`). The research doc at HEAD says "the two Write asks stay". This is history, so no file needs a change.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:30-31`


---

## Claim 42: "adds FP-214"

**Location:** commit 6aeac81f5
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number only.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Text from:** r1, its claim 33b

After the merge of main the entry is FP-217. FP-214 is now another entry, the taint-check PermissionError of 2026-12-15 (`docs/failure-patterns.md:356`). The research doc records the renumbering at `:195`.

**Evidence:** `docs/failure-patterns.md:356`, `docs/failure-patterns.md:359`


---

## Claim 43: "The subagent was not waiting on an approval: its last command had returned 22 minutes before it was stopped"

**Location:** commit 16a315f59
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Rests on the later written finding in Q-506, not on the transcript, which was not opened.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Unverifiable · r3=—
**Replicate annotations:** r2 (33): "Covers what the repo records say; settling it needs the private transcript."
**Text from:** r1, its claim 34

Q-506: "The loop's note says its reviewer was not waiting on an approval. The cycle checked, and it was" (`docs/working/questions-archive.md:17030`). The tree already corrects this at `docs/working/research-2026-12-23-loops-stuck-on-approval.md:193`. The claim is in a commit message, so nothing in the files needs a fix.

**Evidence:** `docs/working/questions-archive.md:17030`


---

## Claim 44: Commit 6aeac81f5: guard blob e09e64d3; "nothing that was stopped before passes"

**Location:** commit 6aeac81f5 message
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blob and the no-new-pass property at HEAD; that commit's own live record was later overwritten and not re-read.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Text from:** r2, its claim 31

`git rev-parse 6aeac81f5:hooks/guard-trusted-writes.py` gives e09e64d3…. In P1 every Bash probe the old guard asked about is `deny` for a subagent and `ask` on the main thread at HEAD.

**Evidence:** probe.log


---

## Claim 45: Commit 6aa5b6e6b: "Failing first: the shapes from the brief ask with an agent_id set"

**Location:** commit 6aa5b6e6b message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers HEAD's test file against the old guard; that commit's own version (also 8 cases) was not run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Text from:** r2, its claim 32

See Claim 7.

**Evidence:** probe.log ("BATS OLD")


---

## Claim 46: Commit e5a0d1c2a body: the changes to the refusal; "The decision itself is unchanged"

**Location:** commit e5a0d1c2a message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text changes and the decision condition; does not establish how agents respond to the new text.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3 (34): "Covers the guard's diff between 6aeac81f and e5a0d1c2; 6aeac81f's own message says "adds FP-214", which became FP-217 at the merge, as the research doc records."
**Text from:** r2, its claim 34

Each named change is at `hooks/guard-trusted-writes.py:281-292` and `:303-305`. The branch still denies exactly where the ask would come (`:300`).

**Evidence:** `hooks/guard-trusted-writes.py:280-305`


---

## Claim 47: Pre-mortem guards and the bypass table ("No family is newly open")

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:150-171`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed families and about 40 probe commands against both guards; not every possible command. The code-level argument covers the rest: the only changed branch turns an ask into a deny.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (9): "Covers `sed -i` and `cp` on a checkout's `skills/x/SKILL.md`; does not establish how an agent would react." · r3 (17): "Covers `>` and `sed -i`; "only" is about skills, since the pattern also names memories, commands and agents."
**Text from:** r1, its claim 8

- In E4 no command goes from ask or deny on the base to no opinion at HEAD.
- `ln -sf`, `git checkout x -- CLAUDE.md`, `skil""ls` and a script by path get no opinion on both guards, as the table says.
- `sed -i … skills/x/SKILL.md` also gets no opinion, as `:133-134` and `:224` say.
- The new branch sits inside `if tier == "soft":` (`hooks/guard-trusted-writes.py:710`), after the hard check.

**Evidence:** `hooks/guard-trusted-writes.py:686-717`, `S/probe.txt`


---

## Claims Requiring Attention

### Incorrect
- **Claim 9** (research doc `:133` (the shorter "there the target is known" is also at `hooks/guard-trusted-writes.py:124`)): "There the target is known, so every ask is about a real policy file"
- **Claim 43** (commit 16a315f59): "The subagent was not waiting on an approval: its last command had returned 22 minutes before it was stopped"

### Stale
- **Claim 42** (commit 6aeac81f5): "adds FP-214"

### Mostly Accurate
- **Claim 8** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:25`): "A replay of every Bash, Edit, Write and MultiEdit call of session 2d0ab6ea's subagents"
- **Claim 10** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:223` (also `:33`, "as in `head -c 29000`")): "`WRITE_PRIMITIVE` reads `/home/node/... -c` as `node -c`, so `head -c` on a skill counts as a write"
- **Claim 12** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:38`): "the first case shows `ask` for the brief's three shapes with an `agent_id`"
- **Claim 22** (`guides/sandbox-tool-map.md:44`): "In a subagent, after any web fetch in the session: a Bash command that writes something and names a skill or instruction file" is refused
- **Claim 23** (`hooks/guard-trusted-writes.py:117-126`): Header, Bash tiers: "SOFT = a CLAUDE.md with no home/global indicator anywhere … From a subagent … a SOFT command that would ask is denied instead"
- **Claim 24** (`hooks/guard-trusted-writes.py:590-591`): "The first two shapes name a CLAUDE.md, so they are SOFT (ask when tainted, Q-035)"
- **Claim 29** (`hooks/guard-trusted-writes.py:288-290`): Refusal: "Put prose that names the file …, or a script that only reads it, in a file with the Write tool and pass that file by path"
- **Claim 32** (`hooks/guard-trusted-writes.py:304-305`): Unreadable-marker tail: "Name the guard's error in your report too: only the owner can fix it, outside Claude."
- **Claim 34** (`hooks/web-taint-mark.py:85-86`): "later writes to policy files (skills, CLAUDE.md, .claude/) will ask for review or be refused"
- **Claim 35** (`runs/guard-subagent-deny-2026-12-23/replay.py.txt:1-15`): replay.py.txt header: usage, options, wait definition, "Every Bash, Edit, Write and MultiEdit call is asked", "Prints counts only"
- **Claim 41** (commit 6aeac81f5 (Notes)): "one Write to a fixture under .claude/ still asks, by choice"

## Escalations

- r2, to api-consistency-reviewer: the refusal's Write route can lead to the unseen prompt when the file goes below a folder the guard reads as a policy folder (`hooks/guard-trusted-writes.py`, `SUBAGENT_BASH`). Passed to all four critics.

## Verdict stability

47 clusters; 38 where every reporting run agreed, 9 where they did not (agreement 81%).

- Claim 12: r1=Mostly accurate · r2=Verified · r3=Verified
- Claim 22: r1=Verified · r2=Verified · r3=Mostly accurate
- Claim 23: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 29: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 32: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 34: r1=Verified · r2=Verified · r3=Mostly accurate
- Claim 35: r1=Verified · r2=Mostly accurate · r3=Mostly accurate
- Claim 39: r1=Unverifiable · r2=Verified · r3=Verified
- Claim 43: r1=Incorrect · r2=Unverifiable · r3=—
