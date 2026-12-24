# Code Fact-Check Report

**Commit:** c6514336

**Repository:** /workspace/.worktrees/wt-2026-12-23-loops-stuck-on-approval (branch `fix/loops-stuck-on-approval`, HEAD c6514336)
**Scope:** full branch, `git diff refs/heads/main...HEAD`, confirming pass
**Checked:** 2026-12-24 01:27 to 01:32 UTC (container clock)
**Total claims checked:** 42 (38 numbers, three of them split)
**Summary:** 35 verified, 3 mostly accurate, 1 stale, 1 incorrect, 2 unverifiable

- **No factual error in the guard's code comments, the refusal text or the hook docstrings.**
- **Two small new points in documents:** 20b (one guide-row clause) and 33b (`--until` crashes on a time with no zone).
- **The Stale and Incorrect verdicts, and one Mostly accurate, are old commit messages.** Rubric row C13 already records all three as Won't-Fix.
- `docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern, and nothing new qualifies for it.

**Provenance for `executed` claims.** All ran under `timeout`, with HOME and CC_WEB_TAINT_DIR inside my scratch folder T3 = `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/t3`.

| Log | Command | Cwd | Exit | Time (UTC) |
|---|---|---|---|---|
| P1 = `T3/probe.out` | `timeout 118 python3 probe.py` | T3, then T3/w | 0 | 01:28:42 to 01:29:14 |
| P2 = `T3/probe2.out` | `timeout 60 python3 probe2.py` (the image's guard) | T3, then T3/w | 0 | 01:30:46 |
| P3 = `T3/bats-existing.out` | `timeout 118 bats --jobs 6 test/hooks/guard-trusted-writes.bats test/hooks/web-taint-mark.bats` | checkout | 0 (144 ok, 0 not ok) | ended 01:31:29 |

P1 also holds two runs of the new test file: at HEAD (exit 0) and against the 8077cfd5 guard (exit 1, expected). The checkout was clean afterwards and no probe was left running.

---

## Claim 1: "(a subagent's Bash command is denied there instead of asked)"
**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft-tier Bash in a tainted session; does not establish that every subagent call carries `agent_id`.
**Legibility-target:** for-orchestrator-synthesis

`if subagent_bash and (err or tainted):` … `emit("deny", …)` (`hooks/guard-trusted-writes.py:304-309`). In P1 the same command gives `deny` for a subagent and `ask` for the main thread.
**Evidence:** `hooks/guard-trusted-writes.py:298-318`, P1

## Claim 2: FP-217's symptom, cause, fix and ref
**Location:** `docs/failure-patterns.md:359`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ID (follows FP-216, no duplicate), the vocabulary, the ref and the cause; does not establish the 87-minute figure (Claim 22).
**Legibility-target:** for-orchestrator-synthesis

Both categories exist: `environment-divergence` (`docs/failure-patterns.md:63`) and `rekey-the-guard` (`:89`, "key the check on the property that actually discriminates"). The ref file exists.
**Evidence:** `docs/failure-patterns.md:63`, `:89`, `:356-359`

## Claim 3: the eight new override-log rows
**Location:** `docs/reviews/override-log.md:1204-1211`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match to the rubric's Won't-Fix and Deferred rows (C5, C7, C8, C9, C10, C11, C13, C17) and to HEAD; does not judge the dispositions.
**Legibility-target:** for-orchestrator-synthesis

- **C5:** the text gives only `` `git commit -F <file>` `` (`hooks/guard-trusted-writes.py:292`).
- **C7:** the deny at `:307` uses neither `what` nor `review`.
- **C9:** `assert src.count(old) == 1, old` stops the script (`run-live.sh.txt`, `sub()`).
- **C10:** the older test file has 1,523 lines.
- **C11:** an absent `agent_id` gives `ask` (P1).

**Evidence:** `docs/reviews/override-log.md:1204-1211`, `hooks/guard-trusted-writes.py:282-318`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt`

## Claim 4: the rubric's "✅ Fixed" rows (A1 to A17, C1 to C4, C6, C12, C14 to C16)
**Location:** `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md` (amber and green tables)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's stated fix against HEAD, and the counts (10+7 amber, 12+5 green); does not establish the pass history, and the "Commit: e5a0d1c2" header still names the pass 2 commit.
**Legibility-target:** for-orchestrator-synthesis

- **A1:** a marker holding `https://example.test/p` leaves `example.test` out of the refusal, and the main thread's ask lists it (P1).
- **A2, A5, A6, A7, A12, A14:** the phrases are at `hooks/guard-trusted-writes.py:283-296` and `:308-309`.
- **A3:** "the caller stops the call (H2)" (`:263`).
- **A4, A17:** "most later writes … will ask for review or be refused" (`hooks/web-taint-mark.py:85-86`).
- **A13:** `:117-121` and `:595`.
- **C14:** `--bogus` and `--no-agent` both exit 2 (P1).
- **C16:** live.txt line 3 names the base blob.
- **"Adds about 40 lines":** `git diff --numstat` gives 49 added, 8 removed.

**Evidence:** P1, `hooks/guard-trusted-writes.py:117-128`, `:258-309`, `hooks/web-taint-mark.py:85-86`

## Claim 5: "What exists" (tiers, `soft_gate`, "Nothing in the hook reads who is calling", the shared marker)
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:16-20`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard before this branch (8077cfd5), the section's natural reading; does not hold for HEAD, where `data.get("agent_id")` (`hooks/guard-trusted-writes.py:720`) reads the caller.
**Legibility-target:** for-orchestrator-synthesis

The file-kind list matches `SOFT_FRAG` (`hooks/guard-trusted-writes.py:643-645`). The base guard answers `ask` whether or not `agent_id` is set (P1; live.txt).
**Evidence:** `hooks/guard-trusted-writes.py:613-662`, P1

## Claim 6: the quoted `agent_id` description from Claude Code 2.1.357
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:21`; also `hooks/guard-trusted-writes.py:717-719`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the string in the installed binary and one general-purpose subagent in the live run; does not establish that every kind of agent sends the field.
**Legibility-target:** for-orchestrator-synthesis

The binary (package version 2.1.357) holds: "Present only when the hook fires from within a subagent (e.g., a tool called by an AgentTool worker). Absent for the main thread, even in --agent sessions. Use this field (not agent_type) to distinguish subagent calls from main-thread calls." The doc's ellipsis is fair. "Absent … means ask" follows from `bool(data.get("agent_id"))` (`:720`), and test 6 covers it.
**Evidence:** installed `claude.exe` string, `runs/guard-subagent-deny-2026-12-23/results/live.txt:6-8`, P1

## Claim 7: the "Measured" table and the Results counts
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:23-31`, `:189`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement between the doc and `results/replay.txt`, and that file's arithmetic; does not re-run the private transcripts.
**Legibility-target:** for-orchestrator-synthesis

Bash ask is 5, 6 and 12, and Write ask is 1, 0 and 1, in both places. The second block has no Bash `ask` row and keeps the two Write asks. The rows sum to the stated totals, 3465 and 4191 (P1).
**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt`, P1

## Claim 8: transcript-only facts ("None writes a policy file", "Four hold no write at all", 324 main-thread calls, 17.7 minutes)
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:32-34`, `:177`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that these need the private transcripts; does not suggest that they are wrong.
**Legibility-target:** for-orchestrator-synthesis

Q-515 agrees on the wait ("18 on 2026-12-23", `docs/working/questions.md:59`). The brief agrees on the 12. Already recorded as C17.
**Evidence:** `docs/working/questions.md:59`, `docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`

## Claim 9: "`/home/node/...` followed by ` -c` … reads to `WRITE_PRIMITIVE` as `node -c`", "on the same line"
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:33`, `:197`, `:223`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism, the same-line limit, the `->` case and the Read tool as the way out; does not establish how many of the 23 commands did this.
**Legibility-target:** for-orchestrator-synthesis

The pattern is `\b(python[0-9.]*|node|perl|ruby)\b[^\n]*\s-[ce]\b` (`hooks/guard-trusted-writes.py:620`). In P1:

| Command | Subagent |
|---|---|
| `cat /home/node/.claude/skills/x/SKILL.md \| head -c 29000` | deny |
| the same with `~` | none |
| `head -c` on the next line | none |
| `grep -e '->' <skill>` | deny |
| Read tool on a skill | none |

**Evidence:** `hooks/guard-trusted-writes.py:613-621`, P1

## Claim 10: "the first case fails at the first of them (5 of the 8 cases fail there; the other 3 pin what must not change)"
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test file at HEAD against the 8077cfd5 guard; does not cover earlier versions of the test file.
**Legibility-target:** for-orchestrator-synthesis

Cases 1, 2, 4, 5 and 7 fail, and 3, 6 and 8 pass. Case 1 fails at the first shape: `want '0 deny', got '0 ask' (agent 'agent1') for: cat > /tmp/scratch/a.py …`. At HEAD all 8 pass.
**Evidence:** P1

## Claim 11: "each is pinned (`real_writes` in the new test file)"
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md` ("What the ask protects")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every spelling the paragraph lists; does not cover other write commands (`mv`, `install`, `rsync`, `dd`, `truncate`, `perl -e`), which it does not claim.
**Legibility-target:** for-orchestrator-synthesis

All the listed shapes are among the 14 entries at `test/hooks/guard-subagent-deny.bats:74-89`. Test 2 passes with ask on the main thread and deny in a subagent.
**Evidence:** `test/hooks/guard-subagent-deny.bats:72-90`, P1

## Claim 12: why Edit and Write keep the ask, and which checkout paths an Edit asks for
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:133`, `:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the nine named paths on HEAD, 8077cfd5 and the image's guard; does not hold for `global-instructions/CLAUDE.md` where it is the live linked global file (there: deny).
**Legibility-target:** for-orchestrator-synthesis

The five named paths ask, the other four get none, and all nine get none in a clean session, on all three guards (P1, P2). `sed -i s/a/b/ skills/x/SKILL.md` gets no opinion. Scratch files under `skills/`, `agents/` and `.claude/` ask, as the paragraph says.
**Evidence:** P1, P2, `hooks/guard-trusted-writes.py:418-430`

## Claim 13: the pre-mortem's guards and the bypass table
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md` ("Pre-mortem", `:166-167`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one sample per family; does not prove that the family list is complete.
**Legibility-target:** for-orchestrator-synthesis

- **No opinion, as the table says:** a script by path, `ln -s <skill> /tmp/l`, `git checkout … <skill>`, `skil""ls`, `skill*`.
- **Still denied in every mode:** hard targets.
- **An unreadable marker:** deny in a subagent, ask on the main thread.
- **"It sits inside the soft branch":** true at `hooks/guard-trusted-writes.py:714-720`, after the hard check at `:693`.

**Evidence:** P1, `hooks/guard-trusted-writes.py:607-612`, `:690-721`

## Claim 14: "What else can hang a background agent" and "These cannot hang one"
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:173-183`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every hook in `hooks/wiring.json`; does not establish Claude Code's own prompting rules, which the doc cites from a script comment.
**Legibility-target:** for-orchestrator-synthesis

- **Permissions:** `hooks/wiring.json` has only `"deny"`.
- **Who emits a decision:** only the guard and the auto-approve hook emit a `permissionDecision`, and the latter only `"allow"` (`hooks/auto-approve-allowed-commands.sh:504`).
- **The other gates:** `live-verify-gate.sh` ends in `exit 2` or 0. `claude-config-audit.sh` runs PostToolUse and exits 2 or 0.
- **Auto-approve, run:** with everything allow-listed it stays silent on `$(…)`, `> f`, `for`, `bash`, `env` and `xargs`, and allows `ls | head`.
- **The `.claude/` prompt:** "each Write there asks, and an allow rule does not stop that" (`scripts/build-loop.sh:755-757`).

**Evidence:** `hooks/wiring.json`, `hooks/live-verify-gate.sh:250`, `hooks/claude-config-audit.sh:121`, P1

## Claim 15: Results (tests pass; the live run's outcome)
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:185-188`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tests (run here) and the recorded live run (read, not repeated); "its next call runs" means it reached the harness's stub shell, not that a file was read.
**Legibility-target:** for-orchestrator-synthesis

The new file gives 8 of 8, and the existing guard and marker suites give 144 of 144 (P3). The branch does not touch those two files. See Claim 35 for the live record.
**Evidence:** P1, P3, `runs/guard-subagent-deny-2026-12-23/results/live.txt`

## Claim 16: "Review state"
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:191-197`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Q-506, the rubric and the FP renumbering; does not re-check the stopped reviewer's transcript.
**Legibility-target:** for-orchestrator-synthesis

Q-506 says: "the reviewer sent two commands together, one came back, and the other gets `ask` when replayed through the guard" (`docs/working/questions-archive.md`, entry at 17018).
**Evidence:** `docs/working/questions-archive.md:17018`, `docs/failure-patterns.md:359`

## Claim 17: "For the dev cycle"
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:217-225`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the search phrase, the `--no-agent-id` recipe, the Q-515 statement and both unbuilt ideas; does not predict what the next release shows.
**Legibility-target:** for-orchestrator-synthesis

- "you are a subagent, whose prompt can wait unseen" is verbatim in `SUBAGENT_BASH` (`hooks/guard-trusted-writes.py:286`).
- With `--no-agent-id`, the soft command counts as `ask` and the hard one stays `deny` (P1).
- Q-515's options are pass scratch files, stop asking at all, and leave it. None refuses a subagent's Edit.
- `echo x > skills/x/SKILL.md` gets none, while an Edit of a checkout's skill asks.

**Evidence:** P1, `docs/working/questions.md:42-66`

## Claim 18: the new taint and refusal bullets
**Location:** `guides/bare-host-hook-wiring.md` (Known accepted gaps, second and third bullets)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft-tier Bash and soft-file edits; the shared id was seen for one general-purpose agent on 2.1.357.
**Legibility-target:** for-orchestrator-synthesis

live.txt shows the same `session_id` for both callers in each session. The guide's "`Edit` or `Write` to a soft policy file still asks" matches P1.
**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:6-8`, `:20-22`, P1

## Claim 19: "The main thread is asked; a subagent's Bash command is refused instead … its Edit or Write still asks"
**Location:** `guides/cc-isolated-usage.md:204-208`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers writes that would raise the review prompt, the paragraph's subject; does not describe hard targets.
**Legibility-target:** for-orchestrator-synthesis

"Lists the last five" matches `_LOG_SHOWN = 5` (`hooks/guard-trusted-writes.py:215`). The rest is as in Claim 1.
**Evidence:** `hooks/guard-trusted-writes.py:214-256`, P1

## Claim 20a: the new row's trigger, routes, folder list and reason
**Location:** `guides/sandbox-tool-map.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every route and folder named; a scratch file itself *named* like an instruction file (`AGENTS.md`, `CLAUDE.md`, `*.mdc`) also asks, which the row does not say.
**Legibility-target:** for-orchestrator-synthesis

Every route gets no opinion (table in Claim 26). Every listed folder can ask (Claim 27).
**Evidence:** P1

## Claim 20b: "For a real change use Edit or Write, which still asks"
**Location:** `guides/sandbox-tool-map.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "still asks" clause; true for skills, memories and ordinary project instruction files, not for a checkout's `CLAUDE.md` that is the live linked global file.
**Legibility-target:** for-author

With `~/.claude/CLAUDE.md` linked to the checkout's `global-instructions/CLAUDE.md`, an Edit of the checkout path gives `deny` (P1, "linked global Edit"), by `return "hard-resolved"` (`hooks/guard-trusted-writes.py:571`). This is the edge that rubric row A6 fixed in the refusal ("where the owner can be asked"). Precise version: "which can still ask". Low materiality, since the deny text explains itself.
**Evidence:** `hooks/guard-trusted-writes.py:565-571`, `:761-767`, P1

## Claim 21: the header's SOFT paragraph and Bash SOFT tier
**Location:** `hooks/guard-trusted-writes.py:59-62`, `:117-128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tier's membership, the deny for `agent_id` callers, "lets nothing through that the ask stopped" and the file tools' ask; the measured numbers are Claim 22.
**Legibility-target:** for-orchestrator-synthesis

- The names match `SOFT_FRAG` (`:643-645`). `~/p/AGENTS.md` and `~/CLAUDE.local.md` are soft even beside a home indicator, and a `CLAUDE.md` with one is hard, as the "no home/global indicator" wording says.
- In P1 every new subagent `deny` corresponds to an `ask` on the base guard. No command went from ask or deny to none.

**Evidence:** `hooks/guard-trusted-writes.py:643-662`, P1

## Claim 22: "12 such commands waited 10 to 87 minutes in one session (2026-12-23)"
**Location:** `hooks/guard-trusted-writes.py:124-125`; also FP-217
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with committed records; the source is private transcripts, which were not opened.
**Legibility-target:** for-orchestrator-synthesis

The count agrees with replay.txt (`Bash ask over 10 min 12`). The range agrees with the brief ("The 12 waits were 10 to 87 minutes").
**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt`, `docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`

## Claim 23: `taint_state`'s docstring ("the caller stops the call (H2)")
**Location:** `hooks/guard-trusted-writes.py:258-276`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the name-too-long path for Bash (both callers) and for Write; the unsearchable-dir and not-a-dir cases were read and are exercised by the existing suite.
**Legibility-target:** for-orchestrator-synthesis

`return None, _clean(…)` (`:276`) goes to `soft_gate`, which denies for a subagent's Bash and asks otherwise. Its only caller is `soft_gate`, reached only from the soft branches (`:715`, `:769`). P1: deny, ask, ask.
**Evidence:** `hooks/guard-trusted-writes.py:258-318`, P1, P3

## Claim 24: the comment above `SUBAGENT_BASH` ("It leaves out the ask's fetch list")
**Location:** `hooks/guard-trusted-writes.py:278-281`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal; the only variable text is the OS error, whose path holds the session id and taint dir, not a fetch target.
**Legibility-target:** for-orchestrator-synthesis

`SUBAGENT_BASH.format(why=why)` (`:307`) never calls `fetch_summary`. P1: `example.test` is not in the refusal and is in the ask.
**Evidence:** `hooks/guard-trusted-writes.py:304-309`, P1

## Claim 25: the refusal's opening (condition, list of file kinds, "The main thread would be asked … nothing ran")
**Location:** `hooks/guard-trusted-writes.py:282-287`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the kinds against `SOFT_FRAG`; the skill, memory, command and agent kinds match only below `.claude/`, which the refusal does not say.
**Legibility-target:** for-orchestrator-synthesis

Each kind was denied in P1: `.claude/skills`, `memories`, `commands` and `agents`, then `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md` and `.mdc`. The main thread was asked for each. In live.txt the refused command is absent from "commands the shell was given".
**Evidence:** `hooks/guard-trusted-writes.py:643-645`, P1, `runs/guard-subagent-deny-2026-12-23/results/live.txt`

## Claim 26: the refusal's routes (two commands, the Read tool, `git commit -F`, a scratch file by Write, a script by path)
**Location:** `hooks/guard-trusted-writes.py:288-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this guard's answer; does not establish that Claude Code's own permission rules let the call run unasked.
**Legibility-target:** for-orchestrator-synthesis

| Route, tainted, as a subagent | Answer |
|---|---|
| `echo x > /tmp/s/a` | none |
| `cat <skill>`, also with `2>/dev/null` or `2>&1 \| head -5` | none |
| `grep -rn v ~/.claude/skills` | none |
| Read tool on the skill | none |
| `git commit -F /tmp/s/msg` | none |
| Write of `…/scratch/msg.txt` or `…/scratch/read.py` | none |
| `python3 /tmp/s/read.py`, `bash /tmp/s/x.sh` | none |

File content is never read by the guard: only `file_path` or `path` is used (`:724`).
**Evidence:** P1, `hooks/guard-trusted-writes.py:723-731`

## Claim 27: "not below a folder named .claude, skills, memories, commands or agents: there a Write can ask too"
**Location:** `hooks/guard-trusted-writes.py:292-293`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five folders; does not mention that a file *named* `AGENTS.md`, `CLAUDE.md`, `x.mdc` or `managed-settings.json` asks anywhere, nor help an agent whose own scratch folder lies below `.claude/`, such as the `~/.claude/jobs` tmp folders that Q-515 describes.
**Legibility-target:** for-orchestrator-synthesis

`_SOFT_SEGS` plus `return ".claude" in low` (`:416`, `:430`). "Can" is right:

| Path | Answer |
|---|---|
| `skills/msg.txt` | ask |
| `skills/read.py`, `skills/m.json` | none |
| anything below `.claude/` | ask |

**Evidence:** `hooks/guard-trusted-writes.py:416-430`, P1, `docs/working/questions.md:52`

## Claim 28: "the Edit or Write tool, where the owner can be asked", and the unreadable-marker tail
**Location:** `hooks/guard-trusted-writes.py:293-296`, `:308-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft files (ask) and the linked live global file (deny, which "can be" allows for); does not establish that anyone sees the prompt, and the text itself warns of that.
**Legibility-target:** for-orchestrator-synthesis

With a 300-character session id, the refusal names `OSError: [Errno 36] File name too long` and ends "Name the guard's error in your report too, and leave the fix to the owner, outside Claude." (P1).
**Evidence:** P1

## Claim 29: `soft_gate`'s docstring
**Location:** `hooks/guard-trusted-writes.py:299-302`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four outcomes, and "no deny rule names a SOFT path" for this repo's `hooks/wiring.json`; not for deny rules an owner adds.
**Legibility-target:** for-orchestrator-synthesis

The shipped Edit denies are the config dir's `settings*.json`, `hooks/**` and `CLAUDE.md`, plus `~/CLAUDE.md`, all in the hard tier.
**Evidence:** `hooks/wiring.json` (permissions.deny), `hooks/guard-trusted-writes.py:298-318`, P1

## Claim 30: "The first two shapes name a CLAUDE.md, so they are SOFT (stopped when tainted, Q-035)"
**Location:** `hooks/guard-trusted-writes.py:594-596`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers those two shapes and two globbed or quoted ones; does not run the copy-into-config shapes.
**Legibility-target:** for-orchestrator-synthesis

`cd; echo x > CLAUDE.md` and `/home/$USER/CLAUDE.md` give ask on the main thread and deny in a subagent. The nearby "SOFT never denies" (`:574`) is still true where it stands, in the file tools' `classify_path`, but not of the Bash soft tier.
**Evidence:** P1, `hooks/guard-trusted-writes.py:572-575`

## Claim 31: "Agent-tool subagents do the same (Claude Code 2.1.357, …)"
**Location:** `hooks/web-taint-mark.py:7-8`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the shared `session_id` in the recorded run; "one subagent's fetch taints the parent" follows from the marker being keyed on that id, and no Agent-tool fetch was run.
**Legibility-target:** for-orchestrator-synthesis

Session d3812349 appears with `has_agent_id` false and true, and so does bd6e94a2. The marker is `TAINT_DIR / sid`.
**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:6-8`, `:20-22`, `hooks/web-taint-mark.py` (`marker = TAINT_DIR / sid`)

## Claim 32: "most later writes to policy files (skills, CLAUDE.md, .claude/) will ask for review or be refused"
**Location:** `hooks/web-taint-mark.py:85-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the hook's printed text and that all three outcomes exist; "most" is a loose word, not a measured share.
**Legibility-target:** for-orchestrator-synthesis

Asked or refused: every kind in Claim 25. No opinion: Bash `echo x > ~/.claude/foo.md`, Bash writes to a checkout's `skills/x/SKILL.md`, and a Write of `skills/read.py`. "Most" allows for these.
**Evidence:** P1

## Claim 33a: `replay.py.txt`'s header, apart from `ISO_TIME`
**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:1-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers selection, the marker, `agent_id`, both modes, waits, `--list` and the `.txt` suffix, on a transcript I made; "Prints counts only" is about the default, since `--list` adds tool, wait and agent names, as documented.
**Legibility-target:** for-orchestrator-synthesis

- My transcript had four gated calls, one of them without a timestamp, plus a Read call and a subfolder file. The script counted 3 calls and "1 untimed rows left out", and ignored the subfolder.
- A 20-minute wait printed as 1200 and `over 10 min`.
- The hard command was `deny` in both modes.
- The health check collects only `*.sh`, `*.bash` and `*.bats` (`scripts/health-check.sh:600-601`).

**Evidence:** P1, `runs/guard-subagent-deny-2026-12-23/replay.py.txt:39-85`

## Claim 33b: "[--until=ISO_TIME]" / "--until=TIME only calls made before TIME"
**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:3`, `:7`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers times with and without a zone; the recorded results used a `Z` time and are unaffected.
**Legibility-target:** for-author

`--until=2026-12-23T08:46:00Z` works. The equally valid ISO time `2026-12-23T08:46:00` exits 1 with `TypeError: can't compare offset-naive and offset-aware datetimes`. It fails loudly and gives no wrong count. Precise version: "ISO_TIME with a zone, such as …Z".
**Evidence:** P1, `runs/guard-subagent-deny-2026-12-23/replay.py.txt` (`parse`, `if until is None or at < until`)

## Claim 34: `run-live.sh.txt`'s header
**Location:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:2-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the script as read with the harness it copies; not run, by instruction. "No network" means loopback to the fake API, with nonessential traffic turned off.
**Legibility-target:** for-orchestrator-synthesis

- Both roles get the same `hold` command, and the subagent gets a second `cat`.
- The hook command touches the marker, logs `{session_id, has_agent_id, agent_type, command}`, then feeds the same input to the guard.
- `ANTHROPIC_BASE_URL="http://127.0.0.1:$PORT"` is set in the harness.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt`

## Claim 35: the `Live-verified:` trailer of c6514336 against `results/live.txt`
**Location:** commit c6514336 (trailer); `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-30`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blobs, the recorded outcomes and the refusal text; does not re-run the live check, and "its follow-up read ran" means the stub shell received it (`QPP-RAN`).
**Legibility-target:** for-orchestrator-synthesis

- **Guard under test:** `git hash-object hooks/guard-trusted-writes.py` at HEAD is 471738a26dff…, which is live.txt line 2 and the trailer's 471738a2.
- **Base guard:** `8077cfd5:hooks/guard-trusted-writes.py` is 279d869eb24c…, as recorded.
- **Refusal text:** the text in live.txt is identical to what HEAD's guard prints (string comparison in P1, 1,213 characters).
- **Base run:** two prompts, and both calls came back `QPP-PROMPTED`.
- **New run:** one prompt (main), the refusal for `toolu_sub_000`, and `QPP-RAN` for `toolu_sub_001`.
- **"Background":** the record does not label it so. It is inferred from order, since the main thread's next command reached the hook before the subagent's first.

**Evidence:** P1, `runs/guard-subagent-deny-2026-12-23/results/live.txt`

## Claim 36: the test file's header, comments and case names
**Location:** `test/hooks/guard-subagent-deny.bats:3-8`, `:60-178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its assertions; "file tools … are unchanged" is one skill path and one settings path for each of the three tools, and "the hard rules" is one Bash command.
**Legibility-target:** for-orchestrator-synthesis

- Case 4 asserts every route it names, plus the commit file and the script by path.
- Case 5 asserts both halves and the main thread's list.
- Case 6 covers type alone, empty and null.
- Case 7 asserts the error name and the tail.
- Case 8 now loops over Edit, Write and MultiEdit.

**Evidence:** P1, `test/hooks/guard-subagent-deny.bats:92-178`

## Claim 37a: "adds FP-214"
**Location:** commit 6aeac81f5 (body)
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ID only; already recorded as rubric C13 (Won't-Fix, history cannot be rewritten).
**Legibility-target:** for-author

After the merge of main the entry is FP-217. FP-214 is now the 2026-12-15 taint-check entry.
**Evidence:** `docs/failure-patterns.md:356`, `:359`

## Claim 37b: "one Write to a fixture under .claude/ still asks"
**Location:** commit 6aeac81f5 (Notes)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count; already recorded as rubric C13.
**Legibility-target:** for-author

Two Writes still ask: `Write ask over 10 min 1` and `Write ask under 1 min 1`.
**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt`

## Claim 37c: "The subagent was not waiting on an approval"
**Location:** commit 16a315f59 (body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the claim against the dev cycle's later check; the transcript was not opened. Already recorded as rubric C13 and corrected in the research doc's "Review state".
**Legibility-target:** for-author

Q-506: "The loop's note says its reviewer was not waiting on an approval. The cycle checked, and it was".
**Evidence:** `docs/working/questions-archive.md:17018`

## Claim 38: the bodies of e5a0d1c2 and c6514336 ("The decision itself is unchanged", "refuses unknown flags", Q-515 "already covers those prompts")
**Location:** commits e5a0d1c2 and c6514336
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed changes and the trailer's blob in e5a0d1c2 (4fceec43, confirmed); "from a copy in a scratch dir" cannot be seen in the record.
**Legibility-target:** for-orchestrator-synthesis

- The branch's only decision change is the `subagent_bash` branch and its call site.
- `--bogus` exits 2 (P1).
- Q-515 is open. Its option [1] covers scratch files, and its [2] would free skill edits.

**Evidence:** P1, `docs/working/questions.md:42-66`, `git rev-parse e5a0d1c2:hooks/guard-trusted-writes.py`

---

## Claims Requiring Attention

### Incorrect
- **Claim 37c** (commit 16a315f59): the reviewer was waiting on an approval. Already in rubric C13; no fix is possible in history.

### Stale
- **Claim 37a** (commit 6aeac81f5): FP-214 is now FP-217. Already in rubric C13.

### Mostly Accurate
- **Claim 20b** (`guides/sandbox-tool-map.md:44`): "which still asks" should be "which can still ask", since a linked live global `CLAUDE.md` is denied. New, minor.
- **Claim 33b** (`runs/guard-subagent-deny-2026-12-23/replay.py.txt:3`): say that the time needs a zone, because one without it raises a TypeError. New, minor.
- **Claim 37b** (commit 6aeac81f5): two Writes still ask, not one. Already in rubric C13.

### Unverifiable
- **Claim 8** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:32-34`): needs the private transcripts. Already C17.
- **Claim 22** (`hooks/guard-trusted-writes.py:124-125`): the 10 to 87 minute range needs the same transcripts. The count agrees with replay.txt and the range with the brief.

Two gaps in Verified claims that a critic may want to weigh:
- **Claim 27:** the refusal does not say that a scratch file *named* like an instruction file also asks. Its advice also cannot be followed by an agent whose scratch folder is itself below `.claude/`, such as `~/.claude/jobs/…/tmp`.
- **Claim 36:** the hard rules are pinned for a subagent by one command.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a code fact-check report in the skill's format, returned as your final message, giving every checkable claim in the diff a verdict."
- **Answered:** every item on the brief's list, with claims that share evidence and verdict grouped under one number. The guard at HEAD is the blob the trailer names, and the recorded refusal is identical to what HEAD prints. "5 of the 8 cases fail" on 8077cfd5 still holds for the test file at HEAD. No probed command that was stopped before now passes.
- **Out of scope:** the private transcripts, a repeat of the live run, and the earlier passes' own reports, which I did not open. Design-rationale and estimate statements (effort, "about 20 extra turns") got no verdict.
- **Escalate:** api-consistency-reviewer, for the Claim 27 gap (whether the refusal and the guide row should also warn about a scratch file's name, and about a scratch folder below `.claude/`). Nothing else.
