# Code Fact-Check Report

**Commit:** e5a0d1c2

**Repository:** /workspace/.worktrees/wt-2026-12-23-loops-stuck-on-approval (claude-workflows)
**Scope:** full branch `fix/loops-stuck-on-approval` at e5a0d1c2 against main (`git diff refs/heads/main...HEAD`)
**Checked:** 2026-12-24 (UTC; 2026-12-23 local)
**Total claims checked:** 34
**Summary:** 28 verified, 5 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Nothing found blocks the merge. The five "mostly accurate" items are wording. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

**Provenance for "executed" claims.** cwd is the checkout. Every command exited 0. `R3` = `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/r3`.

| Log | Command | Started (UTC, 2026-12-24) |
|---|---|---|
| `R3/probe.log` | `timeout 120 python3 -I R3/probe.py` (guard at 8077cfd5 and HEAD, HOME and taint dir in a temp dir) | 01:13:38 |
| `R3/tests.log` | `timeout 120 bash R3/tests.sh` (new test file at three commits × two guards) | 01:13:57 |
| `R3/mark.log` | `timeout 118 bats test/hooks/web-taint-mark.bats` (17 cases, last two shown ok) | 01:14:42 |
| `R3/guard.log` | `timeout 119 bats --jobs 4 test/hooks/guard-trusted-writes.bats` (`1..127`, 127 ok) | 01:15:43 |

I read `hooks/guard-trusted-writes.py` whole. No quoted excerpt below hides an unread remainder. The checkout is clean, and none of my processes is running.

---

## Claim 1: "ask on soft policy paths when the session is web-tainted (a subagent's Bash command is denied there instead of asked)"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the soft tier in a marked session for both callers; does not establish the unreadable-marker case, which the line omits.
**Legibility-target:** for-orchestrator-synthesis

`if subagent_bash and (err or tainted):` … `emit("deny", …)` (`hooks/guard-trusted-writes.py:300-303`). Probe "combined": base ask, HEAD subagent deny, HEAD main ask.

**Evidence:** `hooks/guard-trusted-writes.py:294-314`, `R3/probe.log`

---

## Claim 2: FP-217 (symptom, cause, fix, ref)

**Location:** `docs/failure-patterns.md:359`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number, the vocabulary, the ref and the match with the fix; "87 minutes" is only traced to the brief, not to a transcript.
**Legibility-target:** for-orchestrator-synthesis

- It follows FP-216, and the ref file exists.
- Both categories are in the vocabulary: `| 13 | \`environment-divergence\` |` (`:63`) and `| 18 | \`rekey-the-guard\` | key the check on the property that actually discriminates |` (`:89`). The fix keys on `agent_id`.
- The brief says "The 12 waits were 10 to 87 minutes."

**Evidence:** `docs/failure-patterns.md:63`, `docs/failure-patterns.md:89`, `docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`

---

## Claim 3: The rubric's "Fixed" rows (A1 to A10, C1 to C4, C6, C12) and its counts

**Location:** `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md:6-50`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each Fixed row against HEAD and the "0 red, 10 amber, 12 green" count; does not endorse severities or the "PASSES REVIEW" status. "Confirmed Good" still reads "Pending the final pass."
**Legibility-target:** for-orchestrator-synthesis

- **A1:** with a marker naming `example.test`, the refusal omits it and the main ask lists it (probe).
- **A2:** "In this session Bash must not change such a file, directly or through a script" and "a script that only reads it" (`hooks/guard-trusted-writes.py:285-289`).
- **A3:** `:61-62` and `:261` are updated.
- **A4:** "will ask for review or be refused" (`hooks/web-taint-mark.py:86`).
- **A5, A6, A7:** "looks like it writes", "where the owner can be asked", "CLAUDE.local.md" (`:281-291`).
- **A8:** "its Edit or Write still asks" (`guides/cc-isolated-usage.md`).
- **A9:** the research doc now says "shells and wrappers such as `bash`, `env` or `xargs`".
- **A10:** the header no longer states an order for the two callers.
- **C1, C2, C6:** the rubric, the tool-map row and `replay.py.txt` exist.
- **C3:** true, because only the ask lists fetches.
- **C4:** the tail asks for the error to be reported.
- **C12:** the test loops over `Edit Write MultiEdit` (`test/hooks/guard-subagent-deny.bats`, last case).

**Evidence:** `hooks/guard-trusted-writes.py:280-314`, `hooks/web-taint-mark.py:84-86`, `R3/probe.log`, `R3/tests.log`

---

## Claim 4: The six override-log rows

**Location:** `docs/reviews/override-log.md` (last six rows)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row-to-rubric mapping (C5, C7, C8, C9, C10, C11) and the code facts stated; does not judge the dispositions.
**Legibility-target:** for-orchestrator-synthesis

- **C5:** `SUBAGENT_BASH` names only `git commit -F <file>`.
- **C7:** `what` and `review` are unused on the deny path (`:300-305`), and "One caller sets it" is `:716`.
- **C9:** "A mismatch stops the script at an assertion" is `assert src.count(old) == 1, old` in `run-live.sh.txt`.
- **C10:** the older test file has 1,523 lines.
- **C11:** a missing, empty or null `agent_id` gives ask (probe).

**Evidence:** `hooks/guard-trusted-writes.py:300-305`, `hooks/guard-trusted-writes.py:711-716`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt`, `R3/probe.log`

---

## Claim 5: "What exists": the tiers, one marker per session, and the quoted `agent_id` description in Claude Code 2.1.357

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:16-21`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard before this change and the text in the installed binary; "Nothing in the hook reads who is calling" describes 8077cfd5, not HEAD, where `:716` reads it.
**Legibility-target:** for-orchestrator-synthesis

- The installed package is version 2.1.357. Its binary holds: "Present only when the hook fires from within a subagent (e.g., a tool called by an AgentTool worker). Absent for the main thread, even in --agent sessions. Use this field (not agent_type) to distinguish subagent calls".
- `SOFT_FRAG` matches the kinds listed (`hooks/guard-trusted-writes.py:639-641`).

**Evidence:** `hooks/guard-trusted-writes.py:638-658`, `hooks/web-taint-mark.py:52-60`, paraphrased — no quote with path:line available because the source is a compiled binary (`/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe`)

---

## Claim 6: The "Measured" table and the Results sentence "With it, no Bash call of the session asks, and the two Write asks stay" match results/replay.txt

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:27-30`, `:189`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between the doc and the stored record; does not establish that the record matches the private transcripts.
**Legibility-target:** for-orchestrator-synthesis

- First run: Bash ask 5 / 6 / 12, Write ask 1 / 0 / 1, as in the table. Rows sum to 3465, the stated total.
- Second run: no `Bash ask` row, two `Write ask` rows. Rows sum to 4191, the stated total.
- By code, a Bash call with a non-empty `agent_id` cannot get "ask" (`:300-305` exits first).

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:3-33`, `hooks/guard-trusted-writes.py:300-305`

---

## Claim 7: "A replay of every Bash, Edit, Write and MultiEdit call of session 2d0ab6ea's subagents"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the kept script replays; does not establish whether any left-out row held a tool call, nor that the first measurement used this same script.
**Legibility-target:** for-author

- The record says "1919 untimed rows left out" (`results/replay.txt:4`). The script skips any list-content message with no timestamp: `if "timestamp" not in row: untimed += 1; continue`.
- A tool call in such a row is not counted, and the doc does not mention it.
- Precise version: every such call in a row that has a timestamp, with 1,919 message rows left out.
- The conclusion that no subagent Bash call asks does not depend on this (Claim 6).

**Evidence:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:43-60`, `runs/guard-subagent-deny-2026-12-23/results/replay.txt:4`

---

## Claim 8: Facts that rest only on the private transcripts

"The 12 are the brief's 12", "None writes a policy file", "Four hold no write at all" (as a count), "324 calls … no ask", "One Write waited 17.7 minutes", some short asks came before the first fetch

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:32-34`, `:177`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that no checked-in record settles these; the counts are consistent with the brief (12) and `replay.txt` (one Write ask over 10 minutes), and the `node -c` mechanism itself is confirmed in Claim 16.
**Legibility-target:** for-orchestrator-synthesis

Checking needs the session's transcripts, which are private and off limits to this review.

**Evidence:** `docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`, `runs/guard-subagent-deny-2026-12-23/results/replay.txt`

---

## Claim 9: "5 of the 8 cases fail there; the other 3 pin what must not change"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test file as first committed, at 6aeac81f and at HEAD, against the 8077cfd5 guard; on that guard, that the first case's shapes give `ask` is shown by the probe's equivalent, not the exact three strings.
**Legibility-target:** for-orchestrator-synthesis

It still holds for the HEAD test file. Cases 1, 2, 4, 5 and 7 fail, and 3, 6 and 8 pass. All 8 pass on the HEAD guard.

**Evidence:** `R3/tests.log`, `R3/probe.log`

---

## Claim 10: "These ways of writing one must still be stopped, and each is pinned (`real_writes`…)"; "No command that is stopped today passes"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:11`, `:40-52`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all listed shapes and the changed branch by reading; does not cover shapes the guard already missed (`TODO(A8)`, `TODO(N2)`).
**Legibility-target:** for-orchestrator-synthesis

- Every listed shape has an entry in `REAL`, tested in both callers.
- The only new branch turns an `ask` condition into a `deny`: `if subagent_bash and (err or tainted):` (`:300`).
- Tier selection (`bash_targets`) is not in the diff.

**Evidence:** `test/hooks/guard-subagent-deny.bats:73-109`, `hooks/guard-trusted-writes.py:294-314`, `R3/tests.log`

---

## Claim 11: In a checkout an Edit asks for five named files, and gets no opinion for four others, nor for any of the nine in a session that fetched nothing

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the nine absolute paths in this checkout with an ordinary home, on the 8077cfd5 and HEAD guards; does not hold for `global-instructions/CLAUDE.md` on a bare host whose live global file links to it (denied there).
**Legibility-target:** for-orchestrator-synthesis

All nine exist and behave as stated on both guards. With a home whose global file links to the checkout's copy, that Edit is `deny` ("hard-resolved", `:563-567`), as the guard's header says.

**Evidence:** `R3/probe.log`, `hooks/guard-trusted-writes.py:561-585`

---

## Claim 12: The rest of "What else can hang a background agent"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:179-183`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wiring file and each hook's outputs; does not test Claude Code's own prompts. `web-taint-mark.py` is not in the "cannot hang" list, though it too gives no decision.
**Legibility-target:** for-orchestrator-synthesis

- `permissions` in `hooks/wiring.json` holds only `deny`.
- The auto-approve hook's only decision is `"permissionDecision":"allow"` (`hooks/auto-approve-allowed-commands.sh:504`).
- Run with all commands allow-listed, that hook was silent on `echo $(date)`, `git status > /tmp/a`, a `for` loop, `bash -c ls`, `env ls` and `ls | xargs ls`. It approved `git status` and `python3 x.py`. This one-off ran 2026-12-24 about 01:16 UTC with inline output, not a log file.
- `live-verify-gate.sh` and `claude-config-audit.sh` answer with exit 0 or 2.
- The `build-loop.sh` comment reads "each Write there asks, and an allow rule does not stop that" (`:755-757`).

**Evidence:** `hooks/wiring.json`, `hooks/auto-approve-allowed-commands.sh:504`, `hooks/live-verify-gate.sh:250`, `hooks/claude-config-audit.sh:121`, `scripts/build-loop.sh:750-758`

---

## Claim 13: The pre-mortem's guards and the bypass table

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:150-171`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row that names a command shape, a missing `agent_id` and an unreadable marker; "Removed by the agent: not covered" was read, not run.
**Legibility-target:** for-orchestrator-synthesis

- `ln -s` alone, `git checkout` of a skill, a quoted name and a glob get no opinion on both guards, so those gaps are as before.
- A missing, empty or null `agent_id` asks. An over-long session id, and a taint dir that is a file, both stop the call.
- The hard text in a subagent is pinned by the last test case.

**Evidence:** `R3/probe.log`, `R3/tests.log`, `hooks/guard-trusted-writes.py:587-608`

---

## Claim 14: Results: tests pass unchanged; the live run's outcome; both callers share a `session_id`

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:187-188`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a rerun of the three test files and a reading of the live record; the live run itself was not repeated (the brief forbids it).
**Legibility-target:** for-orchestrator-synthesis

- New file 8/8, guard file 127/127, marker file exit 0. The two older test files are not in the diff.
- In each section of `live.txt`, all three hook inputs carry one `session_id`.
- "Background" is supported by order: the main thread's second command is logged before the subagent's first, so it did not wait.

**Evidence:** `R3/tests.log`, `R3/guard.log`, `R3/mark.log`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:3-29`

---

## Claim 15: "Review state"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:191-197`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the history as the repo records it, the changes to the refusal, and the two reads refused alone; that the stopped reviewer was held rests on the dev cycle's notes, not a transcript I saw.
**Legibility-target:** for-orchestrator-synthesis

- `docs/roadmap.md:516` records that the loop reported "not waiting on an approval" while "a second call sent beside it was still pending".
- `cat /home/node/.claude/skills/… | head -c 29000` and `grep -n -- '->' <skill>` are each refused alone.
- The Read tool is outside the guard's matcher (`Edit|Write|MultiEdit|Bash`), and the guard gives it no opinion.

**Evidence:** `docs/roadmap.md:516`, `hooks/wiring.json`, `R3/probe.log`

---

## Claim 16: "`WRITE_PRIMITIVE` reads `/home/node/... -c` as `node -c`, so `head -c` on a skill counts as a write"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:223`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern and two orders of the command; does not check the "four of the 23" count.
**Legibility-target:** for-author

- The mechanism is right: `\b(python[0-9.]*|node|perl|ruby)\b[^\n]*\s-[ce]\b` (`hooks/guard-trusted-writes.py:616`).
- It needs the `/home/node` path before the ` -c`. `cat /home/node/…/SKILL.md | head -c 29000` counts as a write, but `head -c 29000 /home/node/…/SKILL.md` gets no opinion.
- Precise version: "so a `head -c` that comes after a `/home/node/…` path on the same line counts as a write". Line 33 of the doc already says "followed by".

**Evidence:** `hooks/guard-trusted-writes.py:609-617`, `R3/probe.log`

---

## Claim 17: "`SOFT_FRAG` names `.claude/skills` only, so a shell write to `skills/x/SKILL.md` in a checkout gets no opinion while an Edit of the same file asks"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `>` and `sed -i`; "only" is about skills, since the pattern also names memories, commands and agents.
**Legibility-target:** for-orchestrator-synthesis

Both shell writes: none. Edit of a checkout skill: ask.

**Evidence:** `hooks/guard-trusted-writes.py:639-641`, `R3/probe.log`

---

## Claim 18: Agent-tool subagents share the parent's id; a subagent's Bash command that would ask is denied; its `Edit` or `Write` still asks

**Location:** `guides/bare-host-hook-wiring.md:197-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the decisions by probe and the shared id by the stored live record for 2.1.357; not other releases.
**Legibility-target:** for-orchestrator-synthesis

`live.txt` shows one `session_id` with `has_agent_id` false and true.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:5-7`, `R3/probe.log`

---

## Claim 19: "The main thread is asked; a subagent's Bash command is refused instead … its Edit or Write still asks"

**Location:** `guides/cc-isolated-usage.md:203-208`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three decisions and "lists the last five" for the review prompt; does not cover files the guard denies for everyone.
**Legibility-target:** for-orchestrator-synthesis

`_LOG_SHOWN = 5` (`hooks/guard-trusted-writes.py:213`), used only by `fetch_summary`, which only the ask calls (`:314`).

**Evidence:** `hooks/guard-trusted-writes.py:213`, `hooks/guard-trusted-writes.py:306-314`, `R3/probe.log`

---

## Claim 20: "In a subagent, after any web fetch in the session: a Bash command that writes something and names a skill or instruction file" is refused

**Location:** `guides/sandbox-tool-map.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the trigger; the row's three substitutes and its reason are right (Claim 24).
**Legibility-target:** for-author

- "Names a skill" holds only for a path under `.claude/`. `echo > skills/x/SKILL.md` in a checkout gets no opinion.
- `memories`, `commands` and `agents` under `.claude/` also trigger it.
- Precise version: "names an installed skill, memory, command or agent file (`.claude/…`) or an instruction file".
- The error is on the cautious side.

**Evidence:** `hooks/guard-trusted-writes.py:639-641`, `R3/probe.log`

---

## Claim 21: The guard header: the SOFT paragraph and the "From a subagent" paragraph

**Location:** `hooks/guard-trusted-writes.py:59-64`, `:120-126`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the added text; "12 such commands waited 10 to 87 minutes" is traced to the brief only. The unchanged opening of the Bash SOFT tier (`:117`) still names only a CLAUDE.md, though the code's soft tier is wider.
**Legibility-target:** for-orchestrator-synthesis

- "A deny lets nothing through that the ask stopped": see Claim 10.
- "The file tools still ask, in a subagent too": the Edit branch calls `soft_gate` without the flag (`:765-766`).

**Evidence:** `hooks/guard-trusted-writes.py:294-314`, `hooks/guard-trusted-writes.py:710-716`, `hooks/guard-trusted-writes.py:764-766`, `R3/probe.log`

---

## Claim 22: `taint_state`'s "the caller stops the call (H2)", the comment above `SUBAGENT_BASH`, and `soft_gate`'s docstring

**Location:** `hooks/guard-trusted-writes.py:257-265`, `:276-279`, `:295-298`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers missing marker, missing dir, no session id, over-long id, and dir-is-a-file, for both callers; an unsearchable dir (permissions) and the docstring's Python 3.11 remark were not run.
**Legibility-target:** for-orchestrator-synthesis

- Missing dir and empty id: no opinion. Over-long id and dir-is-a-file: deny for a subagent, ask for the main thread, each naming the error.
- `soft_gate` is the only caller (`:299`), and it is reached only for the soft tier.
- The refusal holds no fetch target (probe).

**Evidence:** `hooks/guard-trusted-writes.py:266-314`, `R3/probe.log`

---

## Claim 23: The refusal's description of the situation

"looks like it writes something and names a trusted-policy file (a skill, memory, command or agent file, a CLAUDE.md, CLAUDE.local.md or AGENTS.md, or an .mdc rule)", "The guard cannot tell from the text which file is written", "The main thread would be asked", "nothing ran"

**Location:** `hooks/guard-trusted-writes.py:281-285`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list against `SOFT_FRAG` in both directions; it does not mean every such file is caught, because "memory" is `.claude/memories` only and a write under `.claude/projects/x/memory/` gets no opinion.
**Legibility-target:** for-orchestrator-synthesis

- Each listed kind was refused, and `SOFT_FRAG` has no kind the list leaves out.
- The main thread got `ask` wherever a subagent got this text.
- "Nothing ran": in `live.txt`, the only command the shell received was the follow-up `cat`.

**Evidence:** `hooks/guard-trusted-writes.py:639-641`, `R3/probe.log`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:28-29`

---

## Claim 24: Each way round the refusal names is given no opinion by the guard

**Location:** `hooks/guard-trusted-writes.py:286-290`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the write alone, the read alone, the Read tool, `git commit -F`, Write of prose or a script to a scratch path, and running it by path; "no opinion" does not mean Claude Code's own permission rules allow it.
**Legibility-target:** for-orchestrator-synthesis

All gave none in a marked session with an `agent_id`. Two edges, neither contradicting the text:
- A script run by path is refused if the same command also names the skill as an argument and redirects output.
- A Write to a scratch path that has a folder called `skills` asks.

A read refused on its own (Claim 15) has the Read route, as the text says.

**Evidence:** `R3/probe.log`, `hooks/guard-trusted-writes.py:643-658`

---

## Claim 25: "make that change with the Edit or Write tool, where the owner can be asked"

**Location:** `hooks/guard-trusted-writes.py:290-291`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft files by Edit, Write and MultiEdit in a marked session and by Edit with an unreadable marker; "can be" is right rather than "is", since a file that turns out to be the live global one is denied or deferred to a deny rule.
**Legibility-target:** for-orchestrator-synthesis

All three tools ask for a skill from a subagent (test case 8, passing).

**Evidence:** `R3/tests.log`, `R3/probe.log`, `hooks/guard-trusted-writes.py:764-766`

---

## Claim 26: The tail for an unreadable marker: "Name the guard's error in your report too: only the owner can fix it, outside Claude."

**Location:** `hooks/guard-trusted-writes.py:301-305`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the error is in the text and the tail appears only then; "only the owner can fix it" agrees with the ask's "fix what the error names, outside Claude" but is guidance, not something the code enforces.
**Legibility-target:** for-orchestrator-synthesis

The probe shows "could not read whether this session fetched web content (OSError: [Errno 36] File name too long: …" and the tail at the end. The text matching `live.txt` for a readable marker has no tail.

**Evidence:** `R3/probe.log`

---

## Claim 27: "Claude Code sets agent_id only for a subagent's call; agent_type is also set on the main thread of an --agent session. Absent … means ask."

**Location:** `hooks/guard-trusted-writes.py:713-715`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the binary's own description at 2.1.357 and the guard's answer; an `--agent` session was not run.
**Legibility-target:** for-orchestrator-synthesis

- Binary, on `agent_type`: "or on the main thread of a session started with --agent (without agent_id)".
- `agent_type` alone, or `agent_id` empty, null or 0: ask. A non-empty value, even an object: deny, with no crash.

**Evidence:** `R3/probe.log`, `hooks/guard-trusted-writes.py:716`, paraphrased — no path:line available because the source is a compiled binary

---

## Claim 28: "Agent-tool subagents do the same (Claude Code 2.1.357, runs/guard-subagent-deny-2026-12-23/)"

**Location:** `hooks/web-taint-mark.py:7-8`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the shared session id in the named record; the marker hook itself did not run there, since the wrapper creates the marker.
**Legibility-target:** for-orchestrator-synthesis

The marker is named by `session_id` alone (`marker = TAINT_DIR / sid`, `:55`), so a shared id is a shared mark.

**Evidence:** `hooks/web-taint-mark.py:52-60`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:5-7`

---

## Claim 29: "later writes to policy files (skills, CLAUDE.md, .claude/) will ask for review or be refused"

**Location:** `hooks/web-taint-mark.py:85-86`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against the guard for file tools and Bash; the added words "or be refused" are right, and the rest is older than this branch.
**Legibility-target:** for-author

- True for Edit and Write.
- For Bash the list is too wide. `echo > .claude/x`, `echo > ~/.claude/projects/x/memory/a.md` and `echo > skills/x/SKILL.md` get no opinion.
- A precise version would say "most later writes", or name the file tools. Low consequence: the message overstates the protection to the owner.

**Evidence:** `hooks/guard-trusted-writes.py:638-658`, `R3/probe.log`

---

## Claim 30: replay.py.txt's header

**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:1-15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers usage, options, marker, wait and output on a transcript I made; not its behaviour on real transcripts.
**Legibility-target:** for-author

- Right: `--no-agent-id`, `--until`, `--list` (tool, answer, wait, agent, no content), the temp marker, and the wait from request to result.
- "Every Bash, Edit, Write and MultiEdit call is asked" leaves out two groups:
  - calls in rows with no timestamp (my such call was skipped and reported as "1 untimed rows left out");
  - transcripts in subfolders, since it reads `root.glob("*.jsonl")` (my nested file was not read).
- The first is noted in a code comment and in the output, not in the header. The second is noted nowhere.
- Precise version: "Every … call in a timestamped row of the folder's own transcripts".

**Evidence:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:40-60`, `R3/probe.log`

---

## Claim 31: run-live.sh.txt's header and comments

**Location:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:2-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the script and the fake API by reading, and the record; it was not run, as instructed, so "no network" rests on the harness's design.
**Legibility-target:** for-orchestrator-synthesis

- The fake API "never calls a model" (`runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt:4`).
- Both scripts issue `hold`, the same command.
- The hook wrapper creates the marker, logs `session_id` and `has_agent_id`, then runs the guard on the saved input.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:50-66`, `runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt:1-10`

---

## Claim 32: The `Live-verified:` trailer of e5a0d1c2 against results/live.txt

**Location:** commit e5a0d1c2; `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-29`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blob, version, outcomes and text; the record does not name the base commit, so "base 8077cfd5" and "from a copy in a scratch dir" rest on the trailer.
**Legibility-target:** for-orchestrator-synthesis

- `git rev-parse HEAD:hooks/guard-trusted-writes.py` is `4fceec434226cd79a77bba54f0058e173c3425fe`, the hash on line 2 of the record.
- The refusal rendered by HEAD's guard is contained character for character in `live.txt`.
- Base section: two prompts, main and subagent. New section: one prompt (main), the subagent's command refused, and its follow-up read ran.
- 6aeac81f's trailer names blob e09e64d3, which also matches that commit and its own record.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-29`, `R3/probe.log`

---

## Claim 33: The new test file's header, names and comments against its assertions

**Location:** `test/hooks/guard-subagent-deny.bats:1-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all eight names and the comments; case 4, "the way round the deny names works", asserts the two-command split and `git commit -F` only, so the Read tool, the Write tool and a script run by path are unpinned (my probe covers them).
**Legibility-target:** for-orchestrator-synthesis

- Case 5's name matches its asserts: the rule sentence is present, `example.test` is absent, and the main ask still lists it.
- Case 7 asserts both "File name too long" and "error in your report".
- Case 8 checks all three file tools and the hard text in marked and clean sessions.

**Evidence:** `test/hooks/guard-subagent-deny.bats:92-177`, `R3/tests.log`

---

## Claim 34: e5a0d1c2's message: "The decision itself is unchanged" and the listed text changes

**Location:** commit e5a0d1c2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard's diff between 6aeac81f and e5a0d1c2; 6aeac81f's own message says "adds FP-214", which became FP-217 at the merge, as the research doc records.
**Legibility-target:** for-orchestrator-synthesis

The diff touches only docstrings, comments, the `SUBAGENT_BASH` string and the text appended to it: `+ (" Name the guard's error in your report too…` replaces `+ ("" if err else fetch_summary(TAINT_DIR / sid))`. No condition changed.

**Evidence:** `git diff 6aeac81f5 e5a0d1c2 -- hooks/guard-trusted-writes.py`, `hooks/guard-trusted-writes.py:300-305`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:25`): "every … call" leaves out 1,919 rows with no timestamp; say so.
- **Claim 16** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:223`): `head -c` counts as a write only when a `/home/node` path comes before the ` -c`.
- **Claim 20** (`guides/sandbox-tool-map.md:44`): "names a skill" is true only for a path under `.claude/`, and memory, command and agent files there trigger it too.
- **Claim 29** (`hooks/web-taint-mark.py:85-86`): Bash writes to other `.claude/` paths, or to a checkout's `skills/`, are neither asked nor refused. Older than this branch.
- **Claim 30** (`runs/guard-subagent-deny-2026-12-23/replay.py.txt:10`): "Every … call" leaves out untimed rows and transcripts in subfolders.

### Unverifiable
- **Claim 8** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:32-34`, `:177`): needs the session's private transcripts.

## Goal-Alignment Note

- **Success criterion:** "a code fact-check report in the skill's format, returned as your final message, giving every checkable claim in the diff a verdict."
- **Answered:** the claim groups the brief lists, plus the rest of the diff's checkable claims, grouped where they share a verdict. The divergent-design scores and tradeoff estimates were treated as rationale and not given verdicts. The earlier pass's four critic reports and its fact-check report, which the branch adds under `docs/reviews/`, were not fact-checked themselves.
- **Out of scope:** repeating the live run, the private transcripts, code quality, and whether the policy choice (deny Bash, keep the Edit and Write ask) is right.
- **Escalate:** nothing.
