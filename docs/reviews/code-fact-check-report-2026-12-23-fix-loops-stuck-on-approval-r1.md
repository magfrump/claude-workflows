# Code Fact-Check Report

**Commit:** e5a0d1c2

**Repository:** /workspace/.worktrees/wt-2026-12-23-loops-stuck-on-approval
**Scope:** full branch `fix/loops-stuck-on-approval` at e5a0d1c2a against main (merge-base diff), including the branch's rubric and override-log rows
**Checked:** 2026-12-23 (runs at 2026-12-24T01:12Z to 01:16Z)
**Total claims checked:** 38
**Summary:** 30 verified, 4 mostly accurate, 1 stale, 1 incorrect, 2 unverifiable

The one Incorrect and the Stale are in earlier commit messages, and the tree at HEAD already corrects both. No sentence of the refusal text is false. The hallucination log was read; no claim matches a pattern in it. The earlier pass's verdicts were not used.

**Execution provenance.** S = `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/r1`. Cwd is the checkout unless noted.

| ID | Command | Exit | UTC | Output |
|---|---|---|---|---|
| E1 | `TMPDIR=S/bt timeout 120 bats test/hooks/guard-subagent-deny.bats` | Not captured (my echo was blank); 8 `ok`, 0 `not ok` | 01:12:48 | `S/bats-head.txt` |
| E2 | The same test file on the guard at 8077cfd5 (copied tree), once as at HEAD and once as at 6aa5b6e6b | Not captured (piped); 5 `not ok`, 3 `ok` each | about 01:13 | `S/bats-base-head.txt`, `S/bats-base-first.txt` |
| E3 | `timeout 120 bats test/hooks/web-taint-mark.bats test/hooks/guard-trusted-writes.bats --jobs 4` | 0 | about 01:13 | `S/bats-old.txt` |
| E4 | `timeout 120 python3 -I S/probe.py` (JSON piped to the HEAD and base guards; HOME and CC_WEB_TAINT_DIR in S) | 0 | 01:14:35 | `S/probe.txt` |
| E5 | `timeout 120 python3 S/mkreplay.py` (replay script on a transcript I made) | 0 for each of 3 inner runs | 01:15:53 | `S/replay-synthetic.txt` |

`git status --short` was empty afterwards. `run-live.sh.txt` was not run, and no private transcript was opened.

---

## Claim 1: "ask on soft policy paths when the session is web-tainted (a subagent's Bash command is denied there instead of asked)"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Bash and file-tool decisions in a tainted session; does not mention the unreadable-marker case, which behaves the same way.
**Legibility-target:** for-orchestrator-synthesis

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

Both categories exist: `environment-divergence` (`docs/failure-patterns.md:63`) and `rekey-the-guard` (`:89`). The ref file exists. The brief says "The 12 waits were 10 to 87 minutes".

**Evidence:** `docs/failure-patterns.md:63`, `docs/failure-patterns.md:89`, `docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`

---

## Claim 3: "What exists" (soft tier, `soft_gate` asks, one marker per session, the quoted `agent_id` description)

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:18-21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Describes the guard before the change. "Nothing in the hook reads who is calling" is no longer true at HEAD, by design.
**Legibility-target:** for-orchestrator-synthesis

- The kinds match `SOFT_FRAG`: `\.claude/(skills|memories|commands|agents)` and `(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)` (`hooks/guard-trusted-writes.py:639-641`).
- The installed 2.1.357 binary holds the text: "Present only when the hook fires from within a subagent (e.g., a tool called by an AgentTool worker). Absent for the main thread, even in --agent sessions. Use this field (not agent_type) to distinguish subagent calls from main-thread calls."

**Evidence:** `hooks/guard-trusted-writes.py:639-658`, `hooks/web-taint-mark.py:52-60`, `/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe`

---

## Claim 4a: The measured table and the replay result ("no Bash call of the session asks, and the two Write asks stay")

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:27-30`, `:189`; `runs/guard-subagent-deny-2026-12-23/results/replay.txt`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between the document and the recorded output, and the record's internal sums; does not re-derive the counts from the private transcripts.
**Legibility-target:** for-orchestrator-synthesis

- The record without `agent_id` gives Bash asks of 5, 6 and 12, and Write asks of 1, 0 and 1. That is the table.
- With `agent_id` set there is no `Bash ask` row, and two `Write ask` rows.
- The rows sum to the stated 3465 and 4191 calls. The named guard blob, 4fceec43, is HEAD's.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:1-33`

---

## Claim 4b: Transcript details ("None writes a policy file", "Four hold no write at all", "324 calls … no ask", "17.7 minutes", some short ones preceded the first fetch)

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:32-34`, `:177`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the facts read from the session's transcripts; the record does not contradict any of them.
**Legibility-target:** for-orchestrator-synthesis

Checking needs the private transcripts, which the brief puts off limits. The committed record holds counts by wait band only (paraphrased — no quote available because the claim covers absence of data).

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:1-33`

---

## Claim 5: "`WRITE_PRIMITIVE` reads `/home/node/... -c` as `node -c`, so `head -c` on a skill counts as a write"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:223` (also `:33`, "as in `head -c 29000`")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of path and `-c`; does not dispute that four of the asks came from this pattern.
**Legibility-target:** for-author

The pattern needs `node` before ` -c`: `\b(python[0-9.]*|node|perl|ruby)\b[^\n]*\s-[ce]\b` (`hooks/guard-trusted-writes.py:616`). E4, HEAD guard, subagent:

- `head -c 29000 /home/node/.claude/skills/s/SKILL.md`: no opinion
- `cat /home/node/.claude/skills/s/SKILL.md | head -c 100`: deny

Precise version: a `head -c` that comes after a `/home/node/…` path on the same line counts as a write. The wording at `:197` ("with a later ` -c`") is already right.

**Evidence:** `hooks/guard-trusted-writes.py:609-617`, `S/probe.txt`

---

## Claim 6a: "5 of the 8 cases fail there; the other 3 pin what must not change"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test file both as first committed and at HEAD, against the guard at 8077cfd5.
**Legibility-target:** for-orchestrator-synthesis

It still holds at HEAD. In E2, cases 1, 2, 4, 5 and 7 fail and 3, 6 and 8 pass, for both versions of the file.

**Evidence:** `S/bats-base-head.txt`, `S/bats-base-first.txt`

---

## Claim 6b: "the first case shows `ask` for the brief's three shapes with an `agent_id`"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:38`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test output shows on the old guard; the underlying fact, that all three asked, is right.
**Legibility-target:** for-author

The case stops at its first mismatch, so on the old guard it shows `ask` for the first shape only: "want '0 deny', got '0 ask' (agent 'agent1') for: cat > /tmp/scratch/a.py …". The other two follow from the code. The old guard never reads `agent_id`, and all three shapes ask on the main thread in E1. Precise version: "the first case fails with `ask` at the first of the brief's three shapes; all three ask on that guard".

**Evidence:** `S/bats-base-head.txt`, `test/hooks/guard-subagent-deny.bats:92-99`

---

## Claim 7: Prior failures, the Q-048 withdrawal, and decision 014's pruned option

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:58-61`, `:65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the entries exist and say what is attributed to them; not whether other relevant patterns were missed.
**Legibility-target:** for-orchestrator-synthesis

- FP-055, FP-127 and FP-185 carry `cause:overbroad-guard fix:narrow-the-guard`.
- FP-073 is "guard-defers-to-deny-rules-that-were-never-wired". FP-203 is the raw-JSON reason that exited 1.
- 014 line 77 reads "[4 deny-with-guidance hook]: dominated by the post-failure hint hook — predicting denials duplicates settings".
- The Q-048 rubric file exists, and the guard header (`:103-108`) tells the same history.

**Evidence:** `docs/failure-patterns.md:197`, `:215`, `:269`, `:327`, `:345`; `hooks/guard-trusted-writes.py:103-111`

---

## Claim 8: Pre-mortem guards and the bypass table ("No family is newly open")

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:150-171`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed families and about 40 probe commands against both guards; not every possible command. The code-level argument covers the rest: the only changed branch turns an ask into a deny.
**Legibility-target:** for-orchestrator-synthesis

- In E4 no command goes from ask or deny on the base to no opinion at HEAD.
- `ln -sf`, `git checkout x -- CLAUDE.md`, `skil""ls` and a script by path get no opinion on both guards, as the table says.
- `sed -i … skills/x/SKILL.md` also gets no opinion, as `:133-134` and `:224` say.
- The new branch sits inside `if tier == "soft":` (`hooks/guard-trusted-writes.py:710`), after the hard check.

**Evidence:** `hooks/guard-trusted-writes.py:686-717`, `S/probe.txt`

---

## Claim 9: Which paths an Edit asks for

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all nine named paths in this checkout on the base and HEAD guards; the image's installed guard was not run.
**Legibility-target:** for-orchestrator-synthesis

E4: the first five paths ask and the last four get no opinion, on both guards. All nine get no opinion in an unmarked session. All nine files exist.

**Evidence:** `S/probe.txt`

---

## Claim 10: "What else can hang a background agent"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:175-183`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every hook wired in `hooks/wiring.json`; Claude Code's own prompt under `.claude/` rests on the cited comment and was not re-measured.
**Legibility-target:** for-orchestrator-synthesis

- `permissions` in `hooks/wiring.json:135-147` holds only `"deny"`.
- The auto-approve hook "emits one decision, "allow", or nothing" (`hooks/auto-approve-allowed-commands.sh:53-54`). It refuses substitutions, loops, file redirects and the listed wrappers (`:734-736`, `:792`, `:924-944`).
- `live-verify-gate.sh` and `claude-config-audit.sh` answer by exit 0 or 2. No `permissionDecision` occurs in them, nor in the logging and reminder hooks (paraphrased — no quote available because the claim covers absence of matching grep results).
- `scripts/build-loop.sh:755-757`: "each Write there asks, and an allow rule does not stop that".

**Evidence:** `hooks/wiring.json:54-147`, `hooks/live-verify-gate.sh:86-250`, `hooks/claude-config-audit.sh:41-124`, `scripts/build-loop.sh:755-757`

---

## Claim 11: Results: tests pass, and the live-run summary

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:187-188`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Tests were executed; the live run was checked from its record, not repeated.
**Legibility-target:** for-orchestrator-synthesis

E1 passes 8 of 8 and E3 passes 144 of 144. Neither older test file is in the branch diff. `live.txt` shows two prompts on the base and one on the new guard, and the same `session_id` for both callers in each run. The main thread's call is logged before the subagent's (`live.txt:5-6`), which fits a background agent.

**Evidence:** `S/bats-head.txt`, `S/bats-old.txt`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:3-29`

---

## Claim 12: "Review state"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:191-197`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Q-506 account, the rubric pointer, the text changes and the two example reads; not the first reviewer's own files.
**Legibility-target:** for-orchestrator-synthesis

- Q-506: "the reviewer sent two commands together, one came back, and the other gets `ask` when replayed through the guard" (`docs/working/questions-archive.md:17030`).
- E4: a skill `cat` with a later ` -c`, and `grep -n '->'` on a skill, are each denied alone. A Read call gets no opinion.
- The rubric file exists.

**Evidence:** `docs/working/questions-archive.md:17018-17031`, `S/probe.txt`

---

## Claim 13: "Agent-tool subagents do too (Claude Code 2.1.357)" and the bullet on subagents

**Location:** `guides/bare-host-hook-wiring.md:199-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shared session id on 2.1.357 and the guard's answers; not other releases.
**Legibility-target:** for-orchestrator-synthesis

Main and subagent rows share one id in both runs (`live.txt:5-7`, `:19-21`). In E1, case 8 asks for a subagent's Edit, Write and MultiEdit. The guide's manual check at `:170` sends no `agent_id`, so its "ask" still holds.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:5-21`, `S/bats-head.txt`

---

## Claim 14: "The main thread is asked; a subagent's Bash command is refused instead … its Edit or Write still asks"

**Location:** `guides/cc-isolated-usage.md:205-207`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft-tier files; hard-tier writes are refused for every caller, which this paragraph does not discuss.
**Legibility-target:** for-orchestrator-synthesis

Same evidence as claims 1 and 13. "Lists the last five" matches `_LOG_SHOWN = 5` (`hooks/guard-trusted-writes.py:213`), and the list now appears only in the ask.

**Evidence:** `hooks/guard-trusted-writes.py:213`, `:294-314`

---

## Claim 15: New row, "In a subagent, after any web fetch in the session …"

**Location:** `guides/sandbox-tool-map.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the soft tier and the three alternatives; "skill or instruction file" is shorthand that leaves out memory, command and agent files. The global instruction file is refused for the main thread too.
**Legibility-target:** for-orchestrator-synthesis

E4: the split commands, the Read tool, a Write to scratch and a pass by path all get no opinion.

**Evidence:** `S/probe.txt`

---

## Claim 16: Guard header, SOFT paragraph and Bash tiers

**Location:** `hooks/guard-trusted-writes.py:59-64`, `:120-126`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tier behaviour, "a deny lets nothing through that the ask stopped", and the 12 commands over ten minutes; the 87-minute maximum comes from the brief only.
**Legibility-target:** for-orchestrator-synthesis

The two passages now agree with each other and with `soft_gate`. `replay.txt:5` records `Bash ask over 10 min 12`.

**Evidence:** `hooks/guard-trusted-writes.py:294-314`, `runs/guard-subagent-deny-2026-12-23/results/replay.txt:5`

---

## Claim 17: "The first two shapes name a CLAUDE.md, so they are SOFT (ask when tainted, Q-035)"

**Location:** `hooks/guard-trusted-writes.py:590-591`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the parenthesis, in a Bash comment the branch did not touch; the tier named is right.
**Legibility-target:** for-author

"Ask when tainted" now lacks a qualifier: for a subagent the same shapes are denied (`subagent_bash=bool(data.get("agent_id"))`, `:716`). Precise version: "SOFT (when tainted: ask, or deny in a subagent)". The similar comment at `:570` ("SOFT never denies") sits in `classify_path`, which serves only the file tools, and stays true there.

**Evidence:** `hooks/guard-trusted-writes.py:588-601`, `:710-716`, `:568-571`

---

## Claim 18: `taint_state` docstring, "the caller stops the call (H2)"

**Location:** `hooks/guard-trusted-writes.py:257-265`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a too-long name and a taint dir that is a file; the unsearchable-dir case was read, not run.
**Legibility-target:** for-orchestrator-synthesis

`except (OSError, ValueError) as e: return None, …` (`:273-274`) leads `soft_gate` to deny (`:300`) or ask (`:306`). E4 shows both callers stopped and the error named. `soft_gate` is the only caller.

**Evidence:** `hooks/guard-trusted-writes.py:256-314`, `S/probe.txt`

---

## Claim 19: Comment above `SUBAGENT_BASH` ("It leaves out the ask's fetch list")

**Location:** `hooks/guard-trusted-writes.py:276-279`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal's own text; not other places an agent could see fetch targets, such as the marker file.
**Legibility-target:** for-orchestrator-synthesis

`fetch_summary` is called only in the `if tainted:` ask (`:312-314`). Case 5 pins `!= *"example.test"*` in the refusal and its presence in the ask.

**Evidence:** `hooks/guard-trusted-writes.py:294-314`, `test/hooks/guard-subagent-deny.bats:127-137`

---

## Claim 20: The refusal's opening statements and its ways round

**Location:** `hooks/guard-trusted-writes.py:281-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named route on simple examples with scratch paths; does not establish that every reading command can be split. `grep … skills > hits` and `cp <skill> /tmp/x` are single acts, and for those the Read tool or a read-only script is the working route.
**Legibility-target:** for-orchestrator-synthesis

E4, subagent in a tainted session, all no opinion:

- `cat` of a skill alone, and `echo x > /tmp/s/a` alone
- the Read tool on a policy path (it is also outside the hook's matcher)
- `git commit -F /tmp/s/msg`
- Write of `brief.md`, `msg.txt` and `read.py` to a scratch path
- `python3 /tmp/s/read.py`, also with its output redirected, and `bash /tmp/s/read.sh`

"The main thread would be asked" holds for every soft command probed. "Bash must not change such a file …" states a rule; the guard does not detect a script that breaks it, as the documents say.

**Evidence:** `S/probe.txt`, `hooks/guard-trusted-writes.py:643-658`

---

## Claim 21: "(a skill, memory, command or agent file, a CLAUDE.md, CLAUDE.local.md or AGENTS.md, or an .mdc rule)"

**Location:** `hooks/guard-trusted-writes.py:281-283`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the kinds in `SOFT_FRAG`; the four folder kinds count only under `.claude/`, so a checkout's own `skills/x/SKILL.md` never triggers this text.
**Legibility-target:** for-orchestrator-synthesis

The list matches `SOFT_FRAG` (`:639-641`) kind for kind, and E4 denies one example of each.

**Evidence:** `hooks/guard-trusted-writes.py:639-641`, `S/probe.txt`

---

## Claim 22: "make that change with the Edit or Write tool, where the owner can be asked"

**Location:** `hooks/guard-trusted-writes.py:290-291`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "can be"; does not mean an ask always follows. A bare `CLAUDE.md` with the working directory at home is denied for Edit too.
**Legibility-target:** for-orchestrator-synthesis

Edit or Write asks on skill, agent, `.mdc`, `CLAUDE.local.md`, `AGENTS.md` and project `CLAUDE.md` paths (E4). The exception in the scope line was reproduced: Bash deny, then Edit deny.

**Evidence:** `S/probe.txt`, `hooks/guard-trusted-writes.py:757-766`

---

## Claim 23: Tail for an unreadable marker ("Name the guard's error in your report too: only the owner can fix it, outside Claude")

**Location:** `hooks/guard-trusted-writes.py:301-305`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the tail and the error text appear exactly when `err` is set; "only the owner can fix it" is a practical statement that matches the ask's own "outside Claude", not a tested limit.
**Legibility-target:** for-orchestrator-synthesis

E4 shows the tail with `File name too long` and with `Not a directory`, and not in the ordinary tainted refusal.

**Evidence:** `S/probe.txt`, `test/hooks/guard-subagent-deny.bats:149-155`

---

## Claim 24: `soft_gate` docstring

**Location:** `hooks/guard-trusted-writes.py:295-298`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three outcomes and the shipped deny rules; a user's own added deny rules are not considered.
**Legibility-target:** for-orchestrator-synthesis

The deny condition, `err or tainted`, is the union of the two ask conditions below it (`:300`, `:306`, `:312`). The Edit denies in `hooks/wiring.json:142-145` name only hard paths.

**Evidence:** `hooks/guard-trusted-writes.py:294-314`, `hooks/wiring.json:135-147`

---

## Claim 25: Comment on `agent_id`, `agent_type` and absence

**Location:** `hooks/guard-trusted-writes.py:713-715`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Claude Code 2.1.357's own description and the guard's answer to absent, empty and null values; an `--agent` session was not run.
**Legibility-target:** for-orchestrator-synthesis

The binary's text (claim 3) says the same. Case 6 shows ask for `agent_type` alone and for an empty or null `agent_id`. `live.txt` has `has_agent_id` true only on subagent rows.

**Evidence:** `test/hooks/guard-subagent-deny.bats:139-147`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:5-7`

---

## Claim 26: Marker hook docstring, and "will ask for review or be refused"

**Location:** `hooks/web-taint-mark.py:7-8`, `:85-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers writes the guard recognises; a write its text rules miss is neither asked nor refused, as `TODO(N2)` and `TODO(A8)` say.
**Legibility-target:** for-orchestrator-synthesis

Both outcomes occur in E4, and the marker suite passes in E3. The docstring's cited folder exists and shows the shared id.

**Evidence:** `S/probe.txt`, `S/bats-old.txt`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:5-7`

---

## Claim 27: `replay.py.txt` header

**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:1-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all options and the wait definition on a transcript I made. Not stated in the header: the guard runs with the caller's HOME, and `--list` also prints the answer and one line per call beside the counts. No content is printed.
**Legibility-target:** for-orchestrator-synthesis

E5: `--no-agent-id` turns the denies back into asks. `--until` drops the call made at exactly TIME. A 600 s wait falls in "1 to 10 min" and 601 s in "over 10 min". A Read call is ignored. The marker is made by `pathlib.Path(taint, "replay").touch()`.

**Evidence:** `S/replay-synthetic.txt`, `runs/guard-subagent-deny-2026-12-23/replay.py.txt:16-75`

---

## Claim 28: `run-live.sh.txt` header

**Location:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:2-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the script sets up and logs, read whole; "no network" was not tested, since running it was out of bounds.
**Legibility-target:** for-orchestrator-synthesis

The main script holds an `Agent` call then `hold`; the subagent's holds `hold` then the `cat` (`"sub": [hold, "cat @CFG@/skills/s/SKILL.md"]`). The hook command creates the marker, logs with `jq`, and pipes the saved input to the guard. It also logs `agent_type` and the command, which the header leaves out.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:16-85`

---

## Claim 29a: Live-verified trailer of e5a0d1c2: guard blob 4fceec43 and the behaviour described

**Location:** commit e5a0d1c2a; `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-29`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blob, the refusal text and the recorded outcomes; the live run itself was not repeated.
**Legibility-target:** for-orchestrator-synthesis

- `git hash-object hooks/guard-trusted-writes.py` at HEAD gives `4fceec434226cd79a77bba54f0058e173c3425fe`, which is line 2 of the record.
- The refusal in `live.txt:26` equals the text HEAD emits, character for character (E4: `live text == head text: True`).
- The subagent prompted on the base (`:13`) and got the deny on the new guard (`:26`). Its follow-up read ran (`:27`). The main thread prompted on both (`:12`, `:25`).
- The older trailer in 6aeac81f5 names e09e64d3, which is that commit's guard blob.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-29`, `S/probe.txt`

---

## Claim 29b: The same trailer, "base 8077cfd5"

**Location:** commit e5a0d1c2a
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only which commit served as the base; the recorded base behaviour fits that commit.
**Legibility-target:** for-orchestrator-synthesis

The record says only `== base guard` (`live.txt:3`). The script records the hash of the new guard and not of the base. 8077cfd5's guard blob is 279d869e, the same as main's. A record line with the base commit or blob would settle it.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-3`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:68-75`

---

## Claim 30: Test names and comments

**Location:** `test/hooks/guard-subagent-deny.bats:1-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its assertions. "Never passes" (case 2) means the 14 listed shapes, and "names the error" (case 7) is tested for one error.
**Legibility-target:** for-orchestrator-synthesis

- Case 4 also asserts that `git commit -F` gets no opinion.
- Case 5 asserts the rule sentence and that the fetch target is absent.
- Case 8 now loops over Edit, Write and MultiEdit, and checks the hard text in marked and unmarked sessions.

**Evidence:** `S/bats-head.txt`, `test/hooks/guard-subagent-deny.bats:92-177`

---

## Claim 31: Rubric counts and "Fixed" rows

**Location:** `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md:8-50`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tallies and every Fixed row against HEAD; not the severities or the critics' reasoning.
**Legibility-target:** for-orchestrator-synthesis

- Tallies: 0 red, A1 to A10, C1 to C12, as stated.
- A1, A2, A5, A6, A7, C4: present in the refusal (claims 19 to 23); A7 also in the research doc at `:18`.
- A3: claims 16 and 18. A4: claim 26. A8: claim 14. A9: claim 10. A10: claim 28.
- C1: the file exists. C2: claim 15. C3: the list now appears only in the ask. C6: the script is stored. C12: claim 30.
- "Adds about 40 lines" to the hook: 43 added, 6 removed.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md:20-50`, `S/probe.txt`

---

## Claim 32: Six override-log rows

**Location:** `docs/reviews/override-log.md` (the last six rows)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with rubric rows C5 and C7 to C11 and the factual parts of each reason. "Three pieces of advice" leaves out a fourth shared one, the Edit or Write route.
**Legibility-target:** for-orchestrator-synthesis

- Every disposition matches its rubric row.
- "One caller sets it": only `hooks/guard-trusted-writes.py:716` passes `subagent_bash`.
- "A mismatch stops the script at an assertion": `assert src.count(old) == 1, old`, followed by `|| exit 1`.
- "Over 1,500 lines": the older test file has 1523.

**Evidence:** `hooks/guard-trusted-writes.py:710-716`, `:764-766`; `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:30-47`

---

## Claim 33a: "one Write to a fixture under .claude/ still asks, by choice"

**Location:** commit 6aeac81f5 (Notes)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count only; that a Write keeps its ask is right.
**Legibility-target:** for-author

The record shows two Write asks: one over 10 minutes and one under 1 minute (`results/replay.txt:30-31`). The research doc at HEAD says "the two Write asks stay". This is history, so no file needs a change.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:30-31`

---

## Claim 33b: "adds FP-214"

**Location:** commit 6aeac81f5
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number only.
**Legibility-target:** for-author

After the merge of main the entry is FP-217. FP-214 is now another entry, the taint-check PermissionError of 2026-12-15 (`docs/failure-patterns.md:356`). The research doc records the renumbering at `:195`.

**Evidence:** `docs/failure-patterns.md:356`, `docs/failure-patterns.md:359`

---

## Claim 34: "The subagent was not waiting on an approval: its last command had returned 22 minutes before it was stopped"

**Location:** commit 16a315f59
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Rests on the later written finding in Q-506, not on the transcript, which was not opened.
**Legibility-target:** for-author

Q-506: "The loop's note says its reviewer was not waiting on an approval. The cycle checked, and it was" (`docs/working/questions-archive.md:17030`). The tree already corrects this at `docs/working/research-2026-12-23-loops-stuck-on-approval.md:193`. The claim is in a commit message, so nothing in the files needs a fix.

**Evidence:** `docs/working/questions-archive.md:17030`

---

## Claims Requiring Attention

### Incorrect
- **Claim 34** (commit 16a315f59): says the first reviewer was not held by an approval; it was. Already corrected in the research doc.

### Stale
- **Claim 33b** (commit 6aeac81f5): "FP-214" is now FP-217. Already recorded in the research doc.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:223`, also `:33`): `head -c` counts as a write only when ` -c` comes after the `/home/node/…` path; `head -c N /home/node/…` gets no opinion.
- **Claim 6b** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:38`): on the old guard the first test case stops at the first shape, so it shows `ask` for one, not three.
- **Claim 17** (`hooks/guard-trusted-writes.py:591`): "ask when tainted" needs "or deny in a subagent". An edit here changes the guard blob, so the trailer and `live.txt` would no longer name HEAD's blob.
- **Claim 33a** (commit 6aeac81f5): two Write asks stay, not one. History only.

### Unverifiable
- **Claim 4b** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:32-34`, `:177`): needs the private transcripts.
- **Claim 29b** (commit e5a0d1c2a): `live.txt` does not record which commit the base guard came from.

## Goal-Alignment Note

- **Success criterion:** "a code fact-check report in the skill's format, returned as your final message, giving every checkable claim in the diff a verdict."
- **Answered:** every item on the brief's list, with verdicts from fresh runs of the guard, the tests and the replay script. Agreeing claims in one passage share a verdict. Not given a verdict: the divergent-design scores and predictions, which are judgments, and the author's anecdote about their own refused `sed -i`, which left no record.
- **Out of scope:** the private transcripts, repeating the live run, the image's installed guard, and the quality of the design.
- **Escalate:** nothing.
