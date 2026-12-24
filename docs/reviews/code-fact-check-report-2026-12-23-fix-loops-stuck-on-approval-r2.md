# Code Fact-Check Report

**Commit:** c6514336

**Repository:** /workspace/.worktrees/wt-2026-12-23-loops-stuck-on-approval (claude-workflows)
**Scope:** full branch `fix/loops-stuck-on-approval` at c6514336d against main, plus the guard, callers, tests and recorded runs its claims rest on
**Checked:** 2026-12-23 (container clock 2026-12-24T01:27Z to 01:31Z)
**Total claims checked:** 43
**Summary:** 35 verified, 4 mostly accurate, 1 stale, 1 incorrect, 2 unverifiable

The stale and incorrect verdicts are both in commit messages and already recorded as rubric C13. No text in the hooks, guides or refusal is wrong. The one new point is Claims 11, 21b and 37b, which share a cause: a redirect with no space, such as `echo x >CLAUDE.md`, gets no opinion. The base guard does the same, but three texts read wider than that.

**Shared provenance for "executed" claims.** Files are in `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/t2/`. Every script changes into `t2/w` first. HOME and CC_WEB_TAINT_DIR were always inside it.
- **[P1]** `bash t2/run.sh`, 01:27:31Z to 01:28:11Z. It covers four runs:

| Run | Exit | Output file |
|---|---|---|
| `probe.py` | 0 | `w/probe.log` |
| New bats file on HEAD | 0 | `w/head.log` |
| Same file on the guard at 8077cfd5 | 1 | `w/basebats.log` |
| `web-taint-mark.bats` | 0 | `w/mark.log` |

- **[P2]** `bash t2/run2.sh`, 01:29:24Z to 01:30:38Z. `probe2.py` exit 0 (`w/probe2.log`); `guard-trusted-writes.bats` exit 0, 127 of 127 ok (`w/guard.log`).
- **[P3]** `python3 -B t2/probe3.py t2/w`, 01:31:07Z, exit 0. Its output was not saved to a file, so the decisive lines are quoted in Claim 11. Rerun the script to repeat it.

I did not run `run-live.sh.txt` and opened no private transcript. No logged hallucination pattern matches any claim below.

---

## Claim 1: "(a subagent's Bash command is denied there instead of asked)"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft-tier Bash commands in a tainted session; does not establish that the text rules see every write (Claim 21b).
**Legibility-target:** for-orchestrator-synthesis

P1, agent then main thread: `deny | ask | ask | none(rc0) :: echo x > …/a; cat ~/.claude/skills/s/SKILL.md`. The columns are HEAD agent, HEAD main, base agent, HEAD agent in a clean session.

**Evidence:** `hooks/guard-trusted-writes.py:304-309`, `hooks/guard-trusted-writes.py:714-720`, `w/probe.log`

## Claim 2: FP-217 entry

**Location:** `docs/failure-patterns.md:359`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers number, order, vocabulary, cause and ref; does not establish the "87 minutes" (Claim 21c).
**Legibility-target:** for-orchestrator-synthesis

FP-216 is the last entry on main, so 217 is free. Both categories exist: "`environment-divergence` | the code assumed a default the target environment does not have" (`docs/failure-patterns.md:63`) and "`rekey-the-guard` | key the check on the property that actually discriminates" (`docs/failure-patterns.md:89`). The ref file exists.

**Evidence:** `docs/failure-patterns.md:63`, `docs/failure-patterns.md:89`

## Claim 3: the eight override-log rows

**Location:** `docs/reviews/override-log.md:1204-1211`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rows' statements about the code and their match with rubric C5, C7 to C11, C13 and C17; does not judge the dispositions.
**Legibility-target:** for-orchestrator-synthesis

- "One caller sets it": only `subagent_bash=bool(data.get("agent_id"))` (`hooks/guard-trusted-writes.py:720`).
- `what` and `review` are unused on that path: the `emit("deny", …)` at `:307-309` uses only `why` and `err`.
- "A mismatch stops the script at an assertion": `assert src.count(old) == 1, old` in `run-live.sh.txt`.
- "Over 1,500 lines": `wc -l` gives 1523.

**Evidence:** `hooks/guard-trusted-writes.py:298-318`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt`

## Claim 4: the rubric's "Fixed" rows

**Location:** `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md` (A1 to A17; C1 to C4, C6, C12, C14 to C16)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each fixed row against HEAD; does not establish that the findings list is complete.
**Legibility-target:** for-orchestrator-synthesis

- **A1:** the refusal has no fetch list, and the main thread's ask still prints `WebFetch https://example.test/p` (P1).
- **A2, A5, A6, A7, A12, A14:** the wording is in `hooks/guard-trusted-writes.py:282-309`.
- **A3, A13:** `:61-62`, `:117-128`, `:263`, `:595`.
- **A4, A17:** `hooks/web-taint-mark.py:85-86`.
- **A8, A16, C2:** the guide texts in Claims 18 and 19.
- **A9, A11, A15, C15:** the research doc's text, tested in Claims 10, 12 and 14.
- **A10:** the live script's header no longer gives an order.
- **C12:** the test loops over `Edit Write MultiEdit`.
- **C14:** `--bogus` and `--no-agent` exit 2 with "unrecognized arguments" (P2).
- **C16:** `live.txt:3` names the base blob and commit.

**Evidence:** `w/probe.log`, `w/probe2.log`

## Claim 5: the rubric's pass summaries

**Location:** `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md` (the paragraphs on pass 1 and pass 2)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row counts, the "no findings" statements and the fix commits; does not re-derive the findings.
**Legibility-target:** for-orchestrator-synthesis

A1 to A10 and C1 to C12 give 10 and 12; A11 to A17 and C13 to C17 give 7 and 5. The reviews say "**Result: no findings.**" (`docs/reviews/security-review-2026-12-23-fix-loops-stuck-on-approval.md:9`) and "No findings." (`docs/reviews/performance-review-2026-12-23-fix-loops-stuck-on-approval.md:35`). The header still says "Commit: e5a0d1c2", which is the commit pass 2 reviewed, not HEAD.

**Evidence:** the files cited above

## Claim 6: research doc Summary ("a refusal lets nothing through", "`agent_id` for a subagent's call and only then")

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:8-14`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed branch and the recorded 2.1.357 run; does not establish that every kind of subagent, or a later release, sends `agent_id`.
**Legibility-target:** for-orchestrator-synthesis

The new branch, `if subagent_bash and (err or tainted):` (`hooks/guard-trusted-writes.py:304`), fires only where one of the two asks below it would. In P1 every base `ask` for an agent's Bash call became `deny`, and no other value changed. `live.txt` has `"has_agent_id":false` for the main thread and `true` for the subagent.

**Evidence:** `hooks/guard-trusted-writes.py:298-318`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:6-8`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:20-22`

## Claim 7: "What exists" (four bullets)

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:16-21`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard before this change (8077cfd5), the natural reading of a research doc's starting state; "Nothing in the hook reads who is calling" is not true at HEAD, and the section does not say which commit it describes.
**Legibility-target:** for-orchestrator-synthesis

The base guard gives `ask` to agent and main thread alike (P1). The installed binary holds the quoted text verbatim: "Present only when the hook fires from within a subagent … Absent for the main thread, even in --agent sessions. Use this field (not agent_type) to distinguish subagent calls".

**Evidence:** `hooks/guard-trusted-writes.py:643-662`, `w/probe.log`, `/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe` (`claude --version`: 2.1.357)

## Claim 8: the "Measured" table

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:27-30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with `results/replay.txt`; does not establish that the transcripts yield those counts.
**Legibility-target:** for-orchestrator-synthesis

`replay.txt`'s first block has Bash ask 5 / 6 / 12 and Write ask 1 / (none) / 1 for under 1 minute, 1 to 10 minutes and over 10 minutes. The table has the same.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:5-18`

## Claim 9: "None writes a policy file. Four hold no write at all"; "The main thread's 324 calls … no ask"; "waited 17.7 minutes"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:32-34`, `docs/working/research-2026-12-23-loops-stuck-on-approval.md:177`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the facts that rest only on the private transcripts; the mechanism (`/home/node/…` plus ` -c` read as `node -c`) is confirmed in Claim 16.
**Legibility-target:** for-orchestrator-synthesis

Verifying this needs the transcripts, which are out of bounds. `replay.txt` is consistent with it: one Write ask is over 10 minutes. Already accepted as rubric C17.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:16-17`

## Claim 10: "the first case fails at the first of them (5 of the 8 cases fail there; the other 3 pin what must not change)"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:36-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test file at HEAD run against the guard at 8077cfd5; does not cover earlier versions of the test file.
**Legibility-target:** for-orchestrator-synthesis

It still holds at HEAD. Cases 1, 2, 4, 5 and 7 fail; 3, 6 and 8 pass. Case 1 stops at the first shape: `want '0 deny', got '0 ask' (agent 'agent1') for: cat > /tmp/scratch/a.py <<'EOF'`. All three shapes ask on the main thread at HEAD, where the first case checks each one.

**Evidence:** `w/basebats.log`, `w/head.log`

## Claim 11: "These ways of writing one must still be stopped, and each is pinned … and a bare `AGENTS.md`, `CLAUDE.md` or `.mdc`"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:49`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the spellings in `real_writes`, all stopped and pinned; does not hold for a bare name straight after `>`.
**Legibility-target:** for-author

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

## Claim 12: "Smaller choices" on the file tools

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ask on scratch files below policy-named folders, the unseen `sed -i skills/x/SKILL.md`, and Q-515 being open; does not establish what an agent would do after a refusal.
**Legibility-target:** for-orchestrator-synthesis

P1: `sed -i s/a/b/ skills/x/SKILL.md` gets none, and a Write to `…/scratchpad/skills/a.md` gets ask. Q-515 reads "**Status:** OPEN" and covers scratch files (`docs/working/questions.md:42-43`).

**Evidence:** `w/probe.log`, `docs/working/questions.md:42-65`

## Claim 13: pre-mortem guards and the bypass table

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:150-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's stated coverage at HEAD and that no row got weaker; does not establish that the families are exhaustive, or that the first row covers a redirect without a space (Claim 11).
**Legibility-target:** for-orchestrator-synthesis

- A missing `agent_id` asks (bats case 6).
- The hard text is unchanged in a subagent (case 8).
- `ln -s …`, `git checkout x -- AGENTS.md`, a script by path, `skil""ls`, a glob and `rm` of a marker all get none on base and HEAD (P1, P3).
- An unreadable marker gives deny or ask (P1).

**Evidence:** `w/probe.log`, `w/head.log`, `t2/probe3.py`

## Claim 14: "What else can hang a background agent"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:173-183`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the nine paths, `wiring.json` and the hooks' answers; does not establish Claude Code's own prompting under `.claude/` beyond the cited comment.
**Legibility-target:** for-orchestrator-synthesis

- **Edit paths (P1):** the five named files ask and the four named files get none. All nine get none in a clean session, and base and HEAD agree.
- **`wiring.json`:** its `permissions` holds only `deny`.
- **Auto-approve (P2):** it allows `ls | head` and `python3 x.py`, and stays silent on `echo "$(ls)"`, `ls > /t/x`, a `for` loop, `bash x.sh`, `env ls` and `xargs ls`, even with rules for them.
- **Other hooks:** only the guard and the auto-approve hook contain `permissionDecision`. The live-verify gate and the config audit use `exit 0` or `exit 2`.
- **`.claude/` prompt:** "each Write there asks, and an allow rule does not stop that" (`scripts/build-loop.sh:755-757`).

**Evidence:** `hooks/wiring.json`, `hooks/live-verify-gate.sh:250`, `hooks/claude-config-audit.sh:121`, `w/probe.log`, `w/probe2.log`

## Claim 15: "Results"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:185-189`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three test files at HEAD and agreement with the recorded live run and replay; the live run and the real replay were not repeated.
**Legibility-target:** for-orchestrator-synthesis

The new file passes 8 of 8, the guard's 127 of 127 and the marker's 17 of 17. The diff under `test/` holds only the new file, so the other two are unchanged. `replay.txt`'s second block has no "Bash ask" line and two "Write ask" lines.

**Evidence:** `w/head.log`, `w/guard.log`, `w/mark.log`, `runs/guard-subagent-deny-2026-12-23/results/replay.txt:20-33`

## Claim 16: "Review state" and "For the dev cycle"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:191-197`, `docs/working/research-2026-12-23-loops-stuck-on-approval.md:218-225`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Q-506's account, the reads refused alone, the replay flags and the two "Idea" notes; the section describes only pass 1's text changes and leaves pass 2's to the rubric.
**Legibility-target:** for-orchestrator-synthesis

- Q-506: "the reviewer sent two commands together, one came back, and the other gets `ask`".
- P1: `cat /home/node/.claude/skills/x/SKILL.md | head -c 29000` and `grep -n -- '->' ~/.claude/…` are denied alone. The same `cat` with `~` is not.
- P1: the Read tool gets no opinion.
- P1: `echo x > skills/x/SKILL.md` gets none, while an Edit of a checkout skill asks.

**Evidence:** `docs/working/questions-archive.md:17018`, `w/probe.log`

## Claim 17: "Agent-tool subagents do too … Its `Edit` or `Write` to a soft policy file still asks, and can still wait."

**Location:** `guides/bare-host-hook-wiring.md:199-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answers and the shared id in the recorded run; does not establish other Claude Code versions.
**Legibility-target:** for-orchestrator-synthesis

`live.txt:6-8` shows one `session_id` for both callers. Bats case 8 confirms the file tools ask with an `agent_id`.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:6-8`, `w/head.log`

## Claim 18: "The main thread is asked; a subagent's Bash command is refused instead … its Edit or Write still asks."

**Location:** `guides/cc-isolated-usage.md:205-208`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the soft tier in a tainted session; hard-tier Bash is denied to both callers, which this sentence does not address.
**Legibility-target:** for-orchestrator-synthesis

Same results as Claims 1 and 17. "Lists the last five" matches `_LOG_SHOWN = 5` (`hooks/guard-trusted-writes.py:215`).

**Evidence:** `w/probe.log`

## Claim 19: the new sandbox-tool-map row

**Location:** `guides/sandbox-tool-map.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the trigger, the routes and the folder list; "any web fetch" means WebFetch or WebSearch only (a `curl` in Bash sets no marker), and the row leaves out the unreadable-marker trigger.
**Legibility-target:** for-orchestrator-synthesis

Each named route gets no opinion (Claim 24). Each named folder can ask (Claim 25). `skills/x/SKILL.md` outside `.claude/` gets none, which matches "(below `.claude/`)".

**Evidence:** `w/probe.log`, `hooks/wiring.json`

## Claim 20: header SOFT paragraph, "(A subagent's Bash command is denied instead: see the Bash tiers below.)"

**Location:** `hooks/guard-trusted-writes.py:55-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tainted and unreadable-marker states for both callers; does not cover the pre-existing worktree text below it.
**Legibility-target:** for-orchestrator-synthesis

P1 gives ask (main) and deny (agent) in both states, and both texts name the error when the marker cannot be read.

**Evidence:** `hooks/guard-trusted-writes.py:298-318`, `w/probe.log`

## Claim 21a: "From a subagent … a SOFT command that would ask is denied instead … A deny lets nothing through that the ask stopped. The file tools still ask, in a subagent too"

**Location:** `hooks/guard-trusted-writes.py:122-128`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the caller branch; does not establish that SOFT detection is complete (21b).
**Legibility-target:** for-orchestrator-synthesis

See Claims 1, 6 and 17. The referenced doc exists and holds the reasons and the "what else can hang" list.

**Evidence:** `hooks/guard-trusted-writes.py:304-309`, `w/probe.log`

## Claim 21b: "SOFT = the other names in SOFT_FRAG (…), and a CLAUDE.md with no home/global indicator anywhere (Q-035)"

**Location:** `hooks/guard-trusted-writes.py:117-121`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names after a space, quote, `=`, `/` or at the start of the text; does not hold for `CLAUDE.md`, `AGENTS.md` or `CLAUDE.local.md` after any other character.
**Legibility-target:** for-author

The list of kinds is right. The `CLAUDE.md` half reads as "any mention", but `SOFT_FRAG` anchors the name with `(^|[\s\"'=/])` (`:645`). So `echo x >CLAUDE.md`, a real write, is not SOFT, and neither is `(CLAUDE.md)` or a backticked name (P3, quoted in Claim 11). The same gap is absent from the `TODO(N2)` list at `:592-606`. Precise version: a CLAUDE.md after a space, quote, `=` or `/`. The code is unchanged by this branch; the branch edited this paragraph.

**Evidence:** `hooks/guard-trusted-writes.py:643-662`, `t2/probe3.py`

## Claim 21c: "12 such commands waited 10 to 87 minutes in one session (2026-12-23)"

**Location:** `hooks/guard-trusted-writes.py:124-125`; also `docs/failure-patterns.md:359`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The count of 12 over 10 minutes matches `replay.txt`; the upper bound of 87 minutes rests on the brief and the private transcripts.
**Legibility-target:** for-orchestrator-synthesis

`replay.txt:7`: "Bash ask over 10 min 12". The brief says "The 12 waits were 10 to 87 minutes" (`docs/working/briefs/2026-12-23-loops-stuck-on-approval.md:18`). Checking 87 needs the transcripts.

**Evidence:** the files cited above

## Claim 22: `taint_state` docstring

**Location:** `hooks/guard-trusted-writes.py:259-267`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the missing marker, missing dir, no session id, name too long and dir-is-a-file cases; the unsearchable-dir case and the Python 3.11 aside were read, not run.
**Legibility-target:** for-orchestrator-synthesis

P1: a missing dir and an empty session id give none. A 300-character id gives `OSError: [Errno 36] File name too long`. A file as the dir gives `NotADirectoryError`. In the last two the call is stopped. Both calls to `soft_gate` sit after the hard decisions (`:714`, `:768`).

**Evidence:** `hooks/guard-trusted-writes.py:258-276`, `w/probe.log`

## Claim 23: comment above `SUBAGENT_BASH`

**Location:** `hooks/guard-trusted-writes.py:278-281`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the fetch list is left out of the refusal; does not cover the marker path, which an unreadable-marker error can show.
**Legibility-target:** for-orchestrator-synthesis

The refusal is built from `why` and a constant tail; `fetch_summary` is called only at `:318`. P1 shows no `example.test` in the refusal and shows it in the ask.

**Evidence:** `hooks/guard-trusted-writes.py:304-318`, `w/probe.log`

## Claim 24: every way round the refusal names gets no opinion

**Location:** `hooks/guard-trusted-writes.py:287-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answer to each route in a tainted session with `agent_id` set; does not establish that Claude Code's own rules allow them.
**Legibility-target:** for-orchestrator-synthesis

All "none" in P1:
- the write alone, and the read alone
- the Read tool
- `git commit -F …/msg.txt`
- a Write of `msg.txt`, `brief.md` or `read.py` to the scratch path
- `python3 …/read.py` and `bash …/read.sh`, also with the policy file as an argument, or with output redirected to a scratch file

Combining the last two (policy path as an argument and a redirect) is denied, which fits "two separate commands". "Looks like it writes something" is right for the misread reads, and "if a read is refused on its own, use the Read tool" covers them (Claim 16).

**Evidence:** `w/probe.log`

## Claim 25: "not below a folder named .claude, skills, memories, commands or agents: there a Write can ask too"

**Location:** `hooks/guard-trusted-writes.py:292-293`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the folder list against `_is_soft_parts`; does not say, and the text does not claim, that folders are the only trigger, since a scratch file itself named `CLAUDE.md`, `AGENTS.md`, `CLAUDE.local.md`, `managed-settings.json` or `*.mdc` asks anywhere.
**Legibility-target:** for-orchestrator-synthesis

`_SOFT_SEGS = {"skills", "memories", "commands", "agents"}` (`:416`) and `return ".claude" in low` (`:430`) give exactly these five. "Can" is right: `…/skills/a.py` gets none while `…/skills/a.md` asks, because the suffix must be `.md`, `.txt` or empty (P1).

**Evidence:** `hooks/guard-trusted-writes.py:416-430`, `w/probe.log`

## Claim 26: the refusal's list of file kinds

**Location:** `hooks/guard-trusted-writes.py:283-285`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match with `SOFT_FRAG`'s alternatives; does not say that skill, memory, command and agent files count only below `.claude/`.
**Legibility-target:** for-orchestrator-synthesis

`SOFT_FRAG` (`:643-645`, quoted in Claim 11) names those four folders, the three `.md` names and `.mdc`. P1 denies one of each.

**Evidence:** `hooks/guard-trusted-writes.py:643-645`, `w/probe.log`

## Claim 27: "The main thread would be asked"; "make that change with the Edit or Write tool, where the owner can be asked"

**Location:** `hooks/guard-trusted-writes.py:285-286`, `hooks/guard-trusted-writes.py:293-295`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft policy files; a file that turns out to be a live global one is left to the deny rule or denied, which "can be" allows for.
**Legibility-target:** for-orchestrator-synthesis

P1 gives the main thread `ask` wherever the agent got the soft deny, and Edit and Write on soft files give `ask` with an `agent_id`.

**Evidence:** `w/probe.log`, `hooks/guard-trusted-writes.py:768-770`

## Claim 28: the tail for an unreadable marker

**Location:** `hooks/guard-trusted-writes.py:305-309`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the error is named and the tail appears only then; "leave the fix to the owner" is an instruction, not a checkable claim.
**Legibility-target:** for-orchestrator-synthesis

P1 ends "Name the guard's error in your report too, and leave the fix to the owner, outside Claude." for the 300-character id, and omits it for a readable marker.

**Evidence:** `w/probe.log`

## Claim 29: `soft_gate` docstring

**Location:** `hooks/guard-trusted-writes.py:299-302`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three outcomes and the shipped deny rules; a user's own added deny rules are not covered.
**Legibility-target:** for-orchestrator-synthesis

`wiring.json`'s Edit deny rules name only `settings*.json`, `hooks/**` and `CLAUDE.md` under the config dir, and `~/CLAUDE.md`. None is a SOFT path.

**Evidence:** `hooks/wiring.json`, `hooks/guard-trusted-writes.py:298-318`

## Claim 30: "The first two shapes name a CLAUDE.md, so they are SOFT (stopped when tainted, Q-035)"

**Location:** `hooks/guard-trusted-writes.py:594-596`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two shapes as spelled there; the no-space spelling of the first is not SOFT (21b).
**Legibility-target:** for-orchestrator-synthesis

`cd; echo x > CLAUDE.md` has a space before the name and `/home/$USER/CLAUDE.md` a `/`. Neither holds an indicator from `_HOME_INDICATORS` (`:628-635`) unless HOME's literal path is in the text.

**Evidence:** `hooks/guard-trusted-writes.py:628-662`

## Claim 31: comment on `agent_id`, `agent_type` and absence

**Location:** `hooks/guard-trusted-writes.py:717-719`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Claude Code 2.1.357's own description and the guard's handling; the `--agent` main thread was not run live.
**Legibility-target:** for-orchestrator-synthesis

The binary says of `agent_type`: "Present when the hook fires from within a subagent (alongside agent_id), or on the main thread of a session started with --agent (without agent_id)." Bats case 6 shows `agent_type` alone, `""` and `null` all ask.

**Evidence:** `w/head.log`, `/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe`

## Claim 32: the marker's docstring and "most later writes to policy files … will ask for review or be refused"

**Location:** `hooks/web-taint-mark.py:5-10`, `hooks/web-taint-mark.py:85-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the emitted message, the shared session id, and that some writes ask, some are refused and some pass; "most" is a loose quantity, not measured.
**Legibility-target:** for-orchestrator-synthesis

P1 printed the message as written. Shell writes to `~/.claude/rules/r.md`, `~/.claude/keybindings.json` and `~/.claude/workflows/w.md` get none, which is why "most" is needed. The run folder's record shows one id for both callers.

**Evidence:** `w/probe.log`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:6-8`

## Claim 33: `replay.py.txt` header

**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:1-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers flags, file selection, untimed rows, waits and output on a transcript I made; "as the guard before 2026-12-23 saw every call" is right about the answers, though Claude Code already sent `agent_id` then and the old guard ignored it.
**Legibility-target:** for-orchestrator-synthesis

P2, small transcript:
- The subfolder file and the untimed row were left out ("1 transcripts, 4 calls … 1 untimed rows left out").
- `--until` cut to 2 calls.
- `--list` printed `Bash deny 1200 agent-1`, with no content.
- The hard-rule call counted as deny in both modes, and the soft one moved from ask to deny.

**Evidence:** `w/probe2.log`

## Claim 34: `results/replay.txt`

**Location:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:1-33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers internal consistency, format and the named blob; does not establish the counts, which need the private transcripts.
**Legibility-target:** for-orchestrator-synthesis

The rows add up to the stated 3465 and 4191 calls (P2). Blob 471738a2 is HEAD's guard. The first block ran the new guard without `agent_id`; "as the old guard saw them" holds, since base and HEAD agree there.

**Evidence:** `w/probe2.log`

## Claim 35: the Live-verified trailer of c6514336 and `results/live.txt`

**Location:** commit c6514336d; `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-30`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blobs, the recorded behaviour and that the recorded refusal is HEAD's text; the live run was not repeated (barred by the brief), and "ran" means the command reached the harness's stub shell.
**Legibility-target:** for-orchestrator-synthesis

- **Blobs:** `git hash-object` at HEAD gives 471738a26dff…, the trailer's and `live.txt:2`'s blob. 8077cfd5's guard is 279d869eb24c…, as in `live.txt:3`.
- **Refusal text:** the recorded text equals what HEAD emits, character for character (P2: `live refusal equals HEAD's: 1 True`).
- **Base:** two prompts, one for each caller.
- **New guard:** one prompt (`toolu_main_001`), the refusal on `toolu_sub_000`, and `QPP-RAN` on `toolu_sub_001`.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt`, `w/probe2.log`

## Claim 36: `run-live.sh.txt` header

**Location:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:1-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the script's text and its harness launcher; not executed, by the brief's rule.
**Legibility-target:** for-orchestrator-synthesis

- Both callers get the same `hold` command.
- The hook command creates the marker, logs `has_agent_id`, then runs the guard on the same input file.
- The launcher uses `ANTHROPIC_BASE_URL="http://127.0.0.1:$PORT"` and a fake key.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt`

## Claim 37a: the other seven test names and the file's comments

**Location:** `test/hooks/guard-subagent-deny.bats:1-178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cases 1 and 3 to 8 against their assertions; case 4 checks the guard's answer to each route, not the Read or Write tool.
**Legibility-target:** for-orchestrator-synthesis

All 8 pass at HEAD. "As before" in case 3 holds: it passes on the base guard too. The Write route left out of case 4 was checked in Claim 24.

**Evidence:** `w/head.log`, `w/basebats.log`

## Claim 37b: "a real write to a policy file never passes: ask on the main thread, deny in a subagent"

**Location:** `test/hooks/guard-subagent-deny.bats:101`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 14 listed spellings; does not establish "never" for other spellings.
**Legibility-target:** for-author

The case asserts 14 commands. The comment above the list limits it well: "by each way of spelling the target the guard's text rules catch". The test's name does not: `echo x >CLAUDE.md` passes for both callers (Claim 11). Precise version: "a real write the text rules catch never passes".

**Evidence:** `test/hooks/guard-subagent-deny.bats:70-108`, `t2/probe3.py`

## Claim 38a: "adds FP-214"

**Location:** commit 6aeac81f5
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number only.
**Legibility-target:** for-author

The branch's entry is now FP-217; FP-214 on main is another bug. Already recorded as rubric C13, Won't-Fix, and the research doc has the right number.

**Evidence:** `docs/failure-patterns.md:356`, `docs/failure-patterns.md:359`

## Claim 38b: "one Write to a fixture under .claude/ still asks, by choice"

**Location:** commit 6aeac81f5
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the count in the stored replay; which files they were is private.
**Legibility-target:** for-author

`replay.txt:31-32` has two Write asks. Already recorded as C13.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:31-32`

## Claim 38c: "The subagent was not waiting on an approval"

**Location:** commit 16a315f59
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Rests on Q-506's written account, not on the transcript.
**Legibility-target:** for-author

Q-506: "The cycle checked, and it was". Already recorded as C13, and the research doc's "Review state" corrects it. This is not a fabricated symbol or API, so it does not belong in the hallucination log.

**Evidence:** `docs/working/questions-archive.md:17018`

---

## Claims Requiring Attention

### Incorrect
- **Claim 38c** (commit 16a315f59): the reviewer was waiting on an approval. Known (rubric C13), corrected in the research doc; the commit cannot be edited.

### Stale
- **Claim 38a** (commit 6aeac81f5): FP-214 is now FP-217. Known (rubric C13).

### Mostly Accurate
- **Claim 11** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:49`): a bare `AGENTS.md` or `CLAUDE.md` is stopped only after a space, quote, `=` or `/`. `echo x >CLAUDE.md` passes, on main too. Add it to the "name the text rules miss" row.
- **Claim 21b** (`hooks/guard-trusted-writes.py:117-121`): the same limit is missing from the SOFT definition, and from the `TODO(N2)` list. Editing this file changes the guard's blob, so the live record would need a new run.
- **Claim 37b** (`test/hooks/guard-subagent-deny.bats:101`): "never passes" is true of the 14 listed spellings only.
- **Claim 38b** (commit 6aeac81f5): two Writes still ask, not one. Known (rubric C13).

### Unverifiable
- **Claim 9** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:32-34`): needs the private transcripts. Known (rubric C17).
- **Claim 21c** (`hooks/guard-trusted-writes.py:124-125`): the 87-minute upper bound needs the same transcripts.

## Goal-Alignment Note

**Success criterion:** "a code fact-check report in the skill's format, returned as your final message, giving every checkable claim in the diff a verdict."

**Answered:** Every item on the brief's list has a verdict. Related sentences that earned the same verdict are grouped under one claim. The research doc's divergent-design matrix scores, effort estimates and predictions were treated as judgment and not given verdicts. I changed and committed nothing in the checkout, and all my foreground runs ended. Other bats runs on this machine belong to other sessions; one of them was running this checkout's guard and marker tests at 01:30Z.

**Out of scope:** the live run (barred), the private transcripts (barred), and Claude Code's behaviour on versions other than 2.1.357.

**Escalate:** security-reviewer, for one pre-existing gap: in a tainted session `echo x >CLAUDE.md`, `>>AGENTS.md` and `>CLAUDE.local.md` (no space after the redirect) get no opinion from the guard, for the main thread and subagents alike, on main and on this branch. The branch does not widen it, but neither TODO in the hook lists it.
