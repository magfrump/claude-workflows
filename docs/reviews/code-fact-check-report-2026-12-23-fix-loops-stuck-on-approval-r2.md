# Code Fact-Check Report

**Commit:** e5a0d1c2

**Repository:** /workspace/.worktrees/wt-2026-12-23-loops-stuck-on-approval (claude-workflows)
**Scope:** branch `fix/loops-stuck-on-approval` at e5a0d1c2a, `git diff refs/heads/main...HEAD` (full branch)
**Checked:** 2026-12-23 (session date; container clock 2026-12-24T01:12Z to 01:15Z)
**Total claims checked:** 35
**Summary:** 26 verified, 5 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

**Provenance for every claim marked `executed`** (called P1 and P2 below). The working directory was the checkout unless stated.
- **P1:** `timeout 115 python3 $R/probe.py > $R/probe.log 2>&1`, started 2026-12-24T01:13:39Z, exit 0.
  - `$R` is `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/r2`. Output is in `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/r2/probe.log`, script beside it.
  - It feeds JSON to the guard at HEAD and at 8077cfd5, with HOME and `CC_WEB_TAINT_DIR` in a fresh temp dir. It also runs `replay.py.txt` on an invented transcript, and the new bats file against both guards.
- **P2:** `TMPDIR=$R timeout 118 bats --jobs 8 test/hooks/guard-trusted-writes.bats test/hooks/web-taint-mark.bats`, about 01:14Z, exit 0, 144 ok. Output is in `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/r2/bats2.log`.

---

## Claim 1: "ask on soft policy paths when the session is web-tainted (a subagent's Bash command is denied there instead of asked)"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft Bash commands with and without `agent_id` in a marked session; does not establish the unreadable-marker case, which the line omits.
**Legibility-target:** for-orchestrator-synthesis

P1: `BASH combined | new sub deny | new main ask | old sub ask | clean sub none`.

**Evidence:** `hooks/guard-trusted-writes.py:300-314`, `hooks/guard-trusted-writes.py:710-716`, probe.log

---

## Claim 2: FP-217 (symptom, cause `environment-divergence`, fix `rekey-the-guard`, ref)

**Location:** `docs/failure-patterns.md:359`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers vocabulary, the ref's existence and the mechanism ("the guard asked every caller"); does not establish the 87-minute figure (Claim 6).
**Legibility-target:** for-orchestrator-synthesis

Both tags are in the file's tables: "`rekey-the-guard` | key the check on the property that actually discriminates" (`docs/failure-patterns.md:89`) and "`environment-divergence` | the code assumed a default the target environment does not have" (`:63`). The guard at 8077cfd5 has no `agent_id` (`grep -c` gives 0).

**Evidence:** `docs/failure-patterns.md:63`, `docs/failure-patterns.md:89`

---

## Claim 3: Rubric "✅ Fixed" rows A1-A10, C1-C4, C6, C12

**Location:** `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md` (Must Address and Consider tables)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether each named fix is present at HEAD; does not establish that the new wording is free of other faults (Claims 8, 20 and 22).
**Legibility-target:** for-orchestrator-synthesis

- **A1:** the deny has no fetch list (P1: `fetch-list in deny: False`), and the test pins it: `[[ "$(reason)" != *"example.test"* ]]` (`test/hooks/guard-subagent-deny.bats:133`).
- **A2, A5, A6, A7, C4:** the new phrases are at `hooks/guard-trusted-writes.py:281-292` and `:304-305`.
- **A3:** `:61-62` and `:261`.
- **A4:** `hooks/web-taint-mark.py:86`.
- **A8:** "its Edit or Write still asks" (`guides/cc-isolated-usage.md:207`).
- **A9:** "shells and wrappers such as `bash`, `env` or `xargs`" (research doc `:179`).
- **A10:** `run-live.sh.txt:4-6`.
- **C1, C2, C6:** the files or row exist.
- **C3:** true through A1.
- **C12:** the test loops `for tool in Edit Write MultiEdit` (`test/hooks/guard-subagent-deny.bats:164`).

**Evidence:** the locations above, probe.log

---

## Claim 4: The six new override-log rows

**Location:** `docs/reviews/override-log.md` (the six rows dated 2026-12-23 for this branch)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match to rubric C5, C7, C8, C9, C10 and C11 and their factual parts; does not judge the dispositions or the "about 30 lines" count.
**Legibility-target:** for-orchestrator-synthesis

- The refusal has no `--body-file` (`hooks/guard-trusted-writes.py:290`).
- On the subagent path `what` and `review` are not read (`:300-305`).
- The older test file has 1,523 lines.
- The live script asserts each replacement: `assert src.count(old) == 1, old` (`run-live.sh.txt:36`).
- "A break gives an ask or a refusal, never a pass": P1 gave `ask` for absent, empty and null `agent_id`, and `deny` for a number or an object.

**Evidence:** `hooks/guard-trusted-writes.py:290-305`, probe.log

---

## Claim 5: Research doc on the existing code and Claude Code: tiers, `soft_gate`, one marker per `session_id`, the quoted `agent_id` description

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:18-21`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regexes, the marker key and the text in the installed 2.1.357 binary; does not establish that every kind of subagent sets the field.
**Legibility-target:** for-orchestrator-synthesis

`claude --version` gives 2.1.357. A `grep -a` of the binary gives "Present only when the hook fires from within a subagent (e.g., a tool called by an AgentTool worker). Absent for the main thread, even in --agent sessions. Use this field (not agent_type) to distinguish subagent calls from main-thread calls." The doc's ellipsis is fair. All listed file kinds are in `SOFT_FRAG` (`hooks/guard-trusted-writes.py:639-641`), and P1 got `deny` for each.

**Evidence:** `hooks/guard-trusted-writes.py:639-658`, `hooks/web-taint-mark.py:53-57`, probe.log (binary text: paraphrased location, no path:line because it is a compiled file)

---

## Claim 6: "12 such commands waited 10 to 87 minutes"; "None writes a policy file"; "324 calls … no ask"; "One Write waited 17.7 minutes"; "Some of the short ones came before the session's first fetch"

**Location:** `hooks/guard-trusted-writes.py:122-123`; research doc `:32-34`, `:177`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the recorded counts only; does not establish the 87, 17.7 and 324 figures or the reading of the 23 commands.
**Legibility-target:** for-orchestrator-synthesis

The record supports "12 over 10 minutes": `Bash       ask   over 10 min  12` (`results/replay.txt:6`). The 10-to-87 range matches the brief ("The 12 waits were 10 to 87 minutes"). Verifying the rest needs the private transcripts.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:5-18`, `docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`

---

## Claim 7: "On the guard at 8077cfd5 … `ask` for the brief's three shapes …(5 of the 8 cases fail there; the other 3 pin what must not change)"

**Location:** research doc `:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test file at HEAD against both guards; each failing case stops at its first failure, so later assertions in it are not shown failing.
**Legibility-target:** for-orchestrator-synthesis

It still holds at HEAD. P1 with the old guard: cases 1, 2, 4, 5 and 7 are `not ok`; 3, 6 and 8 are `ok`. With HEAD's guard all 8 are ok. Case 1 stops at the first shape. The `old sub ask` probes show the same answer for other read-plus-write shapes.

**Evidence:** probe.log ("BATS OLD", "BATS NEW")

---

## Claim 8: "There the target is known, so every ask is about a real policy file"

**Location:** research doc `:133` (the shorter "there the target is known" is also at `hooks/guard-trusted-writes.py:124`)
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "every ask is about a real policy file" half, which carries the verdict; the path being known is true. Does not judge the choice to keep the ask.
**Legibility-target:** for-author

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

## Claim 9: "It would also push the agent to `sed -i` on `skills/x/SKILL.md`, which the guard does not see in a checkout"

**Location:** research doc `:133`, `:224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `sed -i` and `cp` on a checkout's `skills/x/SKILL.md`; does not establish how an agent would react.
**Legibility-target:** for-orchestrator-synthesis

P1: `checkout skill` and `checkout skill cp` give `none` for every caller; an Edit of a checkout skill gives `ask`.

**Evidence:** `hooks/guard-trusted-writes.py:640`, probe.log

---

## Claim 10: "`WRITE_PRIMITIVE` reads `/home/node/... -c` as `node -c`, so `head -c` on a skill counts as a write"

**Location:** research doc `:223` (also `:33`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex's behavior; does not establish that four of the 23 asks came from it.
**Legibility-target:** for-author

The mechanism is right: `\b(python[0-9.]*|node|perl|ruby)\b[^\n]*\s-[ce]\b` (`hooks/guard-trusted-writes.py:616`). The conclusion is too broad: the ` -c` must come after the path.
- `head -c 29000 /home/node/.claude/skills/s/SKILL.md` gets `none`.
- `cat /home/node/.claude/skills/s/SKILL.md | head -c 200` gets `deny` for a subagent and `ask` on the main thread.

Line 33 ("followed by ` -c`") is correct. Line 223 should say "a `head -c` later on the line".

**Evidence:** `hooks/guard-trusted-writes.py:616`, probe.log ("node head -c", "cat then -c")

---

## Claim 11: The nine Edit paths: five ask, four get no opinion, none asks in a session that fetched nothing

**Location:** research doc `:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all nine on both guards with a HOME that links to no checkout; on a bare host where `~/.claude/CLAUDE.md` links into the checkout, that file is denied instead.
**Legibility-target:** for-orchestrator-synthesis

P1 `EDIT` lines: `new ask old ask clean none` for the five, `none` throughout for the four. All nine files exist.

**Evidence:** `hooks/guard-trusted-writes.py:563-585`, probe.log

---

## Claim 12: The rest of "What else can hang a background agent"

**Location:** research doc `:179-183`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers every hook in `hooks/wiring.json` and its `permissions` block; does not establish Claude Code's own prompts, or that the list names every scratch location the guard asks about (Claim 8).
**Legibility-target:** for-orchestrator-synthesis

- `permissions` holds only a `"deny"` list.
- The auto-approve hook "never emits "ask", "deny" or "defer"" (`hooks/auto-approve-allowed-commands.sh:56`). It refuses `["bash","sh",…,"env","xargs","sudo",…]` (`:735`).
- `live-verify-gate.sh` ends in `exit 0` or `exit 2` (`:250`), as does `claude-config-audit.sh` (`:121`, `:124`).
- The logging and reminder hooks contain no `permissionDecision` (paraphrased — no quote available because the claim is about absence; no grep hits).
- The `scripts/build-loop.sh:755-757` comment says "each Write there asks, and an allow rule does not stop that".

**Evidence:** `hooks/wiring.json`, `hooks/auto-approve-allowed-commands.sh:56`, `:735`, `:881-889`, `scripts/build-loop.sh:755-757`

---

## Claim 13: Pre-mortem and bypass table ("No family is newly open"; each family's coverage)

**Location:** research doc `:150-171`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed branch and sampled shapes; does not prove the text rules catch every spelling, which the table itself disclaims.
**Legibility-target:** for-orchestrator-synthesis

The only behavior change is an `emit("deny", …)` in `soft_gate`, reached exactly where one of the two asks would follow (`if subagent_bash and (err or tainted):`, `hooks/guard-trusted-writes.py:300`). P1: a quote-split `skil""ls` gets `none` on both guards, as the table says. A hard command stays `deny` for every caller.

**Evidence:** `hooks/guard-trusted-writes.py:294-314`, probe.log

---

## Claim 14: Prior-art references (FP-055, 073, 127, 185, 203; record 014's quote; the Q-048 withdrawal; H2, H3, S1, S3, S8, S10; "over 1,500 lines"; "~40 lines")

**Location:** research doc `:53-65`, `:84-90`, `:118`, `:135`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and gist; does not re-verify those records' own findings.
**Legibility-target:** for-orchestrator-synthesis

FP-055, 127 and 185 are all `overbroad-guard` / `narrow-the-guard`. Record 014 has "[4 deny-with-guidance hook]: dominated by the post-failure hint hook — predicting denials duplicates settings" (`:77`), which the doc quotes with small punctuation changes. The hook diff is +43/-6.

**Evidence:** `docs/failure-patterns.md:197`, `:215`, `:269`, `:327`, `:345`; `docs/decisions/014-secure-tool-guidance-layers.md:77`; `docs/constraints.md:6-23`

---

## Claim 15: "Results": tests pass, the live run, and the replay against the "Measured" table

**Location:** research doc `:187-189`, table `:27-30`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test runs and the agreement of doc and records; does not re-run the replay on the real transcripts or the live run.
**Legibility-target:** for-orchestrator-synthesis

- P1: 8 ok. P2: 144 ok.
- `results/replay.txt:5-7` gives Bash asks of 6, 12 and 5, and `:15-16` gives Write asks of 1 and 1. These equal the table.
- The `agent_id` section has no `Bash ask` row and the same two `Write ask` rows (`:29-30`).
- The rows add up to the stated totals, 3465 and 4191.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:3-33`, probe.log, bats2.log

---

## Claim 16: "Review state": the first reviewer was held after all; the entry became FP-217; what pass 1 changed

**Location:** research doc `:193-197`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with the archive, history and guard; does not establish from the transcript that the reviewer was held.
**Legibility-target:** for-orchestrator-synthesis

- The archive entry for Q-506 (whether to re-dispatch this branch) says "The cycle checked, and it was: the reviewer sent two commands together, one came back, and the other gets `ask`" (`docs/working/questions-archive.md:17030`).
- At 6aeac81f5 the entry was FP-214; it is FP-217 now.
- P1 confirms both reads refused on their own (`cat then -c` and `grep ->`), and that the guard gives the Read tool `none`.

**Evidence:** `docs/working/questions-archive.md:17018-17060`, probe.log

---

## Claim 17: "Agent-tool subagents do too (Claude Code 2.1.357)" and the subagent bullet after it

**Location:** `guides/bare-host-hook-wiring.md:199-202`; same fact at `hooks/web-taint-mark.py:7-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one recorded Agent-tool run and the guard's answers; does not establish other releases or agent kinds.
**Legibility-target:** for-orchestrator-synthesis

In `results/live.txt:5-7` the calls with `has_agent_id` false and true share `session_id` "b5844816-…"; lines 19-21 share "93d187b3-…". P1: a subagent's Write to an installed skill gives `ask`.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:5-7`, `:19-21`, probe.log

---

## Claim 18: "The main thread is asked; a subagent's Bash command is refused instead … its Edit or Write still asks"

**Location:** `guides/cc-isolated-usage.md:205-208`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft files; global hooks, settings and instruction files are denied or deferred for every caller, which the paragraph does not say.
**Legibility-target:** for-orchestrator-synthesis

Same probes as Claims 1 and 17. "Lists the last five" matches `_LOG_SHOWN = 5` (`hooks/guard-trusted-writes.py:213`).

**Evidence:** `hooks/guard-trusted-writes.py:213`, `:294-314`, probe.log

---

## Claim 19: The new sandbox-tool-map row

**Location:** `guides/sandbox-tool-map.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers trigger, reason and the split, Read and by-path routes; does not mention an unreadable marker, and its Write route has the limit in Claim 22.
**Legibility-target:** for-orchestrator-synthesis

P1: write alone, read alone, `git commit -F` and the Read tool all give `none`; the combined command gives `deny`.

**Evidence:** `hooks/guard-trusted-writes.py:643-658`, probe.log

---

## Claim 20: Header, Bash tiers: "SOFT = a CLAUDE.md with no home/global indicator anywhere … From a subagent … a SOFT command that would ask is denied instead"

**Location:** `hooks/guard-trusted-writes.py:117-126`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tier definition the new paragraph rests on and the deny itself; the 12 and 87 figures are Claim 6.
**Legibility-target:** for-author

The new sentences are right, including "A deny lets nothing through that the ask stopped" and "The file tools still ask, in a subagent too". The definition above them predates this branch and names only CLAUDE.md. The code's soft tier also holds `\.claude/(skills|memories|commands|agents)`, `AGENTS.md`, `CLAUDE.local.md` and `.mdc` (`:640-641`), which is the case that hung agents. The precise version lists them.

**Evidence:** `hooks/guard-trusted-writes.py:117-126`, `:639-657`, probe.log

---

## Claim 21: SOFT paragraph, `taint_state` docstring, comment above `SUBAGENT_BASH`, `soft_gate` docstring, comment on `agent_id` / `agent_type` / absent

**Location:** `hooks/guard-trusted-writes.py:59-64`, `:257-265`, `:276-279`, `:295-298`, `:713-715`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers marked, missing, unreadable and no-session-id states and the `agent_id` variants; "only for a subagent's call" rests on the binary's description and one live run.
**Legibility-target:** for-orchestrator-synthesis

- P1 states, given as subagent then main: not a directory `deny`/`ask`; name too long `deny`/`ask`; missing dir `none`/`none`; no session id `none`/`none`.
- `agent_type` alone gives `ask`.
- The binary says of `agent_type`: "or on the main thread of a session started with --agent (without agent_id)".
- The deny appends no `fetch_summary` (`:303-305`).

**Evidence:** `hooks/guard-trusted-writes.py:256-314`, probe.log

---

## Claim 22: Refusal: "Put prose that names the file …, or a script that only reads it, in a file with the Write tool and pass that file by path"

**Location:** `hooks/guard-trusted-writes.py:288-290`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answer to the Write and to the by-path command for several scratch locations; does not establish Claude Code's own permission prompts.
**Legibility-target:** for-author

For an ordinary scratch path the route works. P1 gives `none` for a Write of prose, `.md`, extensionless or `.py` files, for `git commit -F`, and for `python3 <file>` and `bash <file>`.

The text sets no limit on where the file goes, and in some places the Write itself asks, which is the unseen prompt this change exists to avoid:
- a job's own scratch folder: `WRITE job tmp ask` (`~/.claude/jobs/j/tmp/a.py`)
- a scratch folder named `agents`, `skills`, `commands` or `memories` holding `.md`, `.txt` or extensionless files: `WRITE scratch agents dir md ask`

Q-515 (whether scratch files should pass without an ask) counts 31 recorded asks in the first location. The precise version adds "at a path outside any `.claude`, skills or agents folder".

**Evidence:** `hooks/guard-trusted-writes.py:414-426`, `docs/working/questions.md` (Q-515), probe.log

---

## Claim 23: The refusal's other sentences: "looks like it writes", the list of file kinds, "nothing ran", two separate commands, the Read tool, "where the owner can be asked"

**Location:** `hooks/guard-trusted-writes.py:281-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each route's answer from the guard and the list against `SOFT_FRAG`; a read whose own output is redirected (`grep … > log`) splits only by dropping the redirect, which the text does not spell out.
**Legibility-target:** for-orchestrator-synthesis

- **File kinds:** the list matches `SOFT_FRAG` item for item. "Memory" means `.claude/memories` only: `~/.claude/projects/p/memory/MEMORY.md` gets `none`.
- **Two commands:** write alone `none`, read alone `none`, also with `2>&1` or `2>/dev/null`.
- **Read tool:** `none`, and the wiring matcher is `Edit|Write|MultiEdit|Bash`.
- **"Can be asked":** Edit and Write ask for soft files. A checkout file that is the live global instruction file is denied (`EDIT live-linked CLAUDE.md deny`), which "can" allows for.
- **"Nothing ran":** in `results/live.txt:28-29` the shell got only the follow-up `cat`.

**Evidence:** `hooks/guard-trusted-writes.py:639-641`, `hooks/wiring.json`, `results/live.txt:17-29`, probe.log

---

## Claim 24: Unreadable-marker tail: "Name the guard's error in your report too: only the owner can fix it, outside Claude."

**Location:** `hooks/guard-trusted-writes.py:304-305`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers when the tail appears and that the error is named; whether an agent ought to repair it is a rule, not a fact.
**Legibility-target:** for-author

The tail appears only on an error, and the text names it (P1: "NotADirectoryError: [Errno 20] Not a directory: …"). "Only the owner can" is a rule worded as a fact. The marker directory defaults to `/tmp/cc-web-taint` (`:193`), and no guard rule stops the same user's process from repairing it. A session id too long for a file name is not something the owner can repair in place either. Minor; "leave the fix to the owner" would be exact.

**Evidence:** `hooks/guard-trusted-writes.py:193`, `:273-274`, `:300-305`, probe.log

---

## Claim 25: "later writes to policy files (skills, CLAUDE.md, .claude/) will ask for review or be refused"

**Location:** `hooks/web-taint-mark.py:85-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file tools and the Bash spellings the guard recognises; does not cover the documented gaps (scripts by path, a checkout's `skills/` through Bash), which get no opinion.
**Legibility-target:** for-orchestrator-synthesis

See the probes in Claims 1, 9 and 11. The marker's tests pass (P2).

**Evidence:** `hooks/web-taint-mark.py:79-87`, probe.log, bats2.log

---

## Claim 26: replay.py.txt header: usage, options, wait definition, "Every Bash, Edit, Write and MultiEdit call is asked", "Prints counts only"

**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:1-15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script on an invented transcript; whether real sessions keep transcripts in subfolders was not checked, since the private directory is off limits.
**Legibility-target:** for-author

These work as described:
- Read calls are left out.
- `--until` and `--list` behave as stated; `--list` prints tool, answer, seconds and agent, with no content.
- 59 s, 600 s and 601 s fall in the three buckets.
- Rows with no timestamp are counted as left out.

"Every … call" is limited to transcripts directly in the folder: `files = sorted(root.glob("*.jsonl"))` (`:40`). P1 put a second transcript with one Bash call in a subfolder, and the script reported "1 transcripts, 4 calls". Calls from any nested transcript are skipped without a message. This matters because the research doc tells the next cycle to use this script as its check for remaining asks.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:40-72`, probe.log ("REPLAY")

---

## Claim 27: results/replay.txt: "Counts … (guard blob 4fceec43)", over session 2d0ab6ea

**Location:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:1-33`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers internal consistency only; does not establish that the counts came from those transcripts and that blob.
**Legibility-target:** for-orchestrator-synthesis

The format is what the script prints, both sections add up, and the blob is HEAD's guard. Confirming the source needs a re-run on private transcripts.

**Evidence:** `results/replay.txt:1-33`

---

## Claim 28: `Live-verified:` trailer of e5a0d1c2 (base 8077cfd5, guard blob 4fceec43, and the outcomes)

**Location:** commit e5a0d1c2a message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blob, the refusal text and the recorded outcomes; the live run was not repeated, and that the subagent ran in the background is inferred.
**Legibility-target:** for-orchestrator-synthesis

- **Blob:** `git hash-object hooks/guard-trusted-writes.py` gives 4fceec434226cd79a77bba54f0058e173c3425fe, the same as `results/live.txt:2`.
- **Text:** P1 reports `live text == HEAD text: True`.
- **Base:** two prompts and `toolu_sub_000 … QPP-PROMPTED` (`:8-13`).
- **New guard:** one prompt, `toolu_sub_000` carries the refusal, `toolu_sub_001 … QPP-RAN`, and `toolu_main_001` was prompted (`:22-27`).
- **Background:** the record has no such field. The main thread's command is logged before the subagent's (`:5-6`, `:19-20`), and the 2.1.357 binary says agents run in the background by default. Both fit the claim.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-29`, probe.log

---

## Claim 29: run-live.sh.txt header: fake API, one session per guard, both callers send the same command, "runs the guard unchanged"

**Location:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:2-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script and harness by reading, as the brief forbids running it; "no network" means only the loopback fake API is configured, not that egress is blocked.
**Legibility-target:** for-orchestrator-synthesis

`"main"` holds an `Agent` call then `hold`; `"sub"` holds `hold` then the `cat` (`:51-54`). The hook command creates the marker, logs the fields with `jq` and pipes the saved input to the guard (`:59-64`). The harness sets `ANTHROPIC_BASE_URL="http://127.0.0.1:$PORT"`.

**Evidence:** `run-live.sh.txt:16-85`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt`, `driver.py.txt`

---

## Claim 30: Test names and comments in guard-subagent-deny.bats

**Location:** `test/hooks/guard-subagent-deny.bats:1-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each case asserts; case 4 tests the split and `git commit -F` but not the Write or script-by-path routes, and case 7 uses only a too-long name.
**Legibility-target:** for-orchestrator-synthesis

- All eight titles match their assertions, and all pass at HEAD (P1).
- `real_writes` holds every shape the research doc lists as pinned.
- Case 8 loops all three file tools and checks the hard text both marked and unmarked.
- "Too long for a file name, for any uid" is right: P1's 300-character id gave `deny` and `ask`.

**Evidence:** `test/hooks/guard-subagent-deny.bats:60-177`, probe.log

---

## Claim 31: Commit 6aeac81f5: guard blob e09e64d3; "nothing that was stopped before passes"

**Location:** commit 6aeac81f5 message
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blob and the no-new-pass property at HEAD; that commit's own live record was later overwritten and not re-read.
**Legibility-target:** for-orchestrator-synthesis

`git rev-parse 6aeac81f5:hooks/guard-trusted-writes.py` gives e09e64d3…. In P1 every Bash probe the old guard asked about is `deny` for a subagent and `ask` on the main thread at HEAD.

**Evidence:** probe.log

---

## Claim 32: Commit 6aa5b6e6b: "Failing first: the shapes from the brief ask with an agent_id set"

**Location:** commit 6aa5b6e6b message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers HEAD's test file against the old guard; that commit's own version (also 8 cases) was not run.
**Legibility-target:** for-orchestrator-synthesis

See Claim 7.

**Evidence:** probe.log ("BATS OLD")

---

## Claim 33: Commit 16a315f59: "The subagent was not waiting on an approval"

**Location:** commit 16a315f59 message
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the repo records say; settling it needs the private transcript.
**Legibility-target:** for-orchestrator-synthesis

The later records contradict it: "The cycle checked, and it was" (`docs/working/questions-archive.md:17030`), and the research doc's "Review state" corrects it. The message is history and needs no edit.

**Evidence:** `docs/working/questions-archive.md:17030`, research doc `:193`

---

## Claim 34: Commit e5a0d1c2a body: the changes to the refusal; "The decision itself is unchanged"

**Location:** commit e5a0d1c2a message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text changes and the decision condition; does not establish how agents respond to the new text.
**Legibility-target:** for-orchestrator-synthesis

Each named change is at `hooks/guard-trusted-writes.py:281-292` and `:303-305`. The branch still denies exactly where the ask would come (`:300`).

**Evidence:** `hooks/guard-trusted-writes.py:280-305`

---

## Claim 35: Rubric header and tallies: "0 red, 10 amber, 12 green"; "this branch adds about 40 lines" to the hook

**Location:** `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md` (header, Considered Overrides)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts; the "PASSES REVIEW" status is for pass 1 only, and "Confirmed Good" still reads "Pending the final pass."
**Legibility-target:** for-orchestrator-synthesis

The rows are A1-A10 and C1-C12. `git diff --numstat` gives 43 added and 6 removed.

**Evidence:** the rubric file

---

## Claims Requiring Attention

### Incorrect
- **Claim 8** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:133`): "every ask is about a real policy file" is false. File-tool asks also fire on scratch files and fixtures under a `.claude`, `agents` or `skills` folder, as the doc's own line 177 and Q-515 show. It is a stated reason for keeping that ask.

### Stale
- None.

### Mostly Accurate
- **Claim 22** (`hooks/guard-trusted-writes.py:288-290`): say where the file must go. A Write to a job's scratch folder under `~/.claude/jobs`, or to a folder named `agents` or `skills`, asks and can wait unseen.
- **Claim 26** (`runs/guard-subagent-deny-2026-12-23/replay.py.txt:9`): "every call" covers only transcripts directly in the folder; nested ones are skipped silently.
- **Claim 20** (`hooks/guard-trusted-writes.py:117`): the Bash SOFT definition names only CLAUDE.md, not the skill, memory, command, agent, `AGENTS.md`, `CLAUDE.local.md` and `.mdc` names. This predates the branch.
- **Claim 10** (research doc `:223`): `head -c` counts as a write only when the ` -c` comes after the `/home/node` path.
- **Claim 24** (`hooks/guard-trusted-writes.py:304-305`): "only the owner can fix it" is a rule, not a fact. Minor.

### Unverifiable
- **Claim 6** (`hooks/guard-trusted-writes.py:122-123`, research doc `:32-34`, `:177`): the 87-minute, 17.7-minute and 324-call figures and the reading of the 23 commands need the private transcripts.
- **Claim 27** (`results/replay.txt`): the source of the counts needs the same transcripts.
- **Claim 33** (commit 16a315f59): needs the stopped reviewer's transcript; later repo records contradict it and the doc already corrects it.

## Goal-Alignment Note

- **Success criterion:** "a code fact-check report in the skill's format, returned as your final message, giving every checkable claim in the diff a verdict."
- **Answered:** every item on the brief's list has a verdict. Related claims that earned the same verdict are grouped. The five other new review reports under `docs/reviews/` were not fact-checked line by line; only the rubric and the override-log rows were. Two smaller statements were left unverdicted because they can't be checked from the repo: the author's note about a refused `sed -i`, and the predictions in the tradeoff section.
- **Out of scope:** whether keeping the Edit and Write ask in subagents is the right choice, and the repeat of the live run. Nothing in the checkout was changed, and no process from this check was left running.
- **Escalate:** api-consistency-reviewer for Claim 22 (the refusal's Write route can lead to the unseen prompt). Otherwise nothing.
