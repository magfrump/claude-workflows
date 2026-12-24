# Code Fact-Check Report

**Commit:** c6514336

**Repository:** claude-workflows, checkout /workspace/.worktrees/wt-2026-12-23-loops-stuck-on-approval
**Scope:** full branch `fix/loops-stuck-on-approval` at c6514336d against main
**Checked:** 2026-12-24 (UTC)
**Total claims checked:** 34
**Summary:** 29 verified, 1 mostly accurate, 2 stale, 1 incorrect, 1 unverifiable

The four claims that are not verified or unverifiable are all sentences in commit messages. Three of them are already recorded in rubric row C13; the fourth (Claim 31) is new. I found no wrong statement in the code, tests, guides, research doc, rubric or override log at HEAD.

**Executed runs.** Working directory of each command: the checkout. S = `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/t1`.
- **E1**: `timeout 120 python3 S/probe.py`, 2026-12-24T01:28:18Z, exit 0, output `S/probe.log`. It covers:
  - about 35 Bash commands and 41 file paths through the guard, both HEAD's and 8077cfd5's
  - a comparison of the refusal text with live.txt, and the taint-mark message
  - replay.py on a transcript I made myself
  - the new bats file on both guards
- **E2**: `timeout 60 python3 S/probe2.py`, 01:30:54Z, exit 0, output `S/probe2.log`. Unreadable, missing and wrong-type taint directories, and the two N2 shapes.
- **E3**: `timeout 118 bats --jobs 6 test/hooks/guard-trusted-writes.bats test/hooks/web-taint-mark.bats`, 01:31:20Z, exit 0, output `S/suites.log`. 144 ok, 0 not ok.

I compared the claims with `docs/reviews/hallucination-patterns.md`. None matches a logged pattern.

---

## Claim 1: README: "ask on soft policy paths when the session is web-tainted (a subagent's Bash command is denied there instead of asked)"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the main and subagent answers for soft Bash commands in a marked session; does not establish the unreadable-marker case, which the line leaves out.
**Legibility-target:** for-orchestrator-synthesis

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

- **Old guard:** cases 1, 2, 4, 5 and 7 are `not ok`; 3, 6 and 8 are `ok`. Case 1 stops at the heredoc shape: "want '0 deny', got '0 ask'".
- **HEAD's guard:** 8 of 8 `ok`.

**Evidence:** `test/hooks/guard-subagent-deny.bats`, `S/probe.log`

---

## Claim 11: Prior failures, the 014 quotation, "What the ask protects" (each shape pinned) and the Q-048 reference

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md` ("What the ask protects", "Prior failures", "Divergent design")
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the existence and content of the references, and that all listed shapes are in `real_writes`; the 014 quotation replaces a dash with a comma.
**Legibility-target:** for-orchestrator-synthesis

- FP-055, FP-127 and FP-185 have `cause:overbroad-guard fix:narrow-the-guard`. FP-073 is "guard-defers-to-deny-rules-that-were-never-wired". FP-203 is the hook that "exited-1-which-blocks-nothing".
- `docs/decisions/014-secure-tool-guidance-layers.md:77` reads "dominated by the post-failure hint hook — predicting denials duplicates settings".
- The Q-048 rubric exists.
- Test case 2 runs all 14 shapes for both callers and passes.

**Evidence:** `docs/failure-patterns.md`, `docs/decisions/014-secure-tool-guidance-layers.md:77`, `test/hooks/guard-subagent-deny.bats:72-92`

---

## Claim 12: "Smaller choices": the file-tool ask also catches scratch files and fixtures; `sed -i` on `skills/x/SKILL.md` is unseen in a checkout; Q-515 covers these prompts

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:133-136`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answers and Q-515's text; does not judge the choice to keep the ask.
**Legibility-target:** for-orchestrator-synthesis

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

The split read and write, the Read tool, a Write to `/tmp/s/msg.txt` and `git commit -F` all get no opinion. `.md`, `.txt` and extensionless files below each of the five folders ask.

**Evidence:** `S/probe.log`

---

## Claim 21: The guard header: the SOFT paragraph and the Bash tiers

**Location:** `hooks/guard-trusted-writes.py:59-64` and `:117-128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the SOFT names, the subagent deny, the unchanged file tools and the count of 12; does not establish the 87 minutes (Claim 9).
**Legibility-target:** for-orchestrator-synthesis

- `.claude/memories`, `.claude/commands`, `.claude/agents`, `AGENTS.md`, `~/AGENTS.md`, `CLAUDE.local.md`, `a.mdc` and a bare `CLAUDE.md` are all soft. `~/CLAUDE.md` is hard.
- The two shapes in the `TODO(N2)` comment (`:592-596`) are stopped when tainted: `deny` for a subagent, `ask` for the main thread (E2).

**Evidence:** `hooks/guard-trusted-writes.py:647-662`, `S/probe.log`, `S/probe2.log`

---

## Claim 22: `taint_state`'s docstring: "tainted is None and error names it, and the caller stops the call (H2)"

**Location:** `hooks/guard-trusted-writes.py:259-267`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a too-long id, an unsearchable directory, a taint path that is a file, a missing directory and a missing id; does not cover ELOOP.
**Legibility-target:** for-orchestrator-synthesis

The first three give `deny` to a subagent and `ask` to the main thread. The last two give no opinion.

**Evidence:** `hooks/guard-trusted-writes.py:268-276`, `S/probe2.log`

---

## Claim 23: The comment above `SUBAGENT_BASH`: "It leaves out the ask's fetch list"

**Location:** `hooks/guard-trusted-writes.py:278-281`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the emitted text with a logged fetch; the error text on an unreadable marker is still included, and it holds a path and no fetch data.
**Legibility-target:** for-orchestrator-synthesis

`example.test` is absent from the refusal and present in the main thread's ask.

**Evidence:** `hooks/guard-trusted-writes.py:304-318`, `S/probe.log`

---

## Claim 24: The refusal `SUBAGENT_BASH`, every sentence

**Location:** `hooks/guard-trusted-writes.py:282-296`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file kinds, each way round, the folder warning and "can be asked"; does not say that a scratch file itself named `CLAUDE.md`, `AGENTS.md` or `*.mdc` asks anywhere (E1), nor that Edit is denied for the global CLAUDE.md, which "can" allows for.
**Legibility-target:** for-orchestrator-synthesis

- **File kinds:** they match `SOFT_FRAG` one for one.
- **Two commands:** `echo x > /tmp/s/a` and `cat <skill>` each get no opinion. So does the `grep` over the skills folder alone.
- **Read tool:** no opinion.
- **`git commit -F <file>`, and a Write of prose or of a `.py` script to a scratch path:** no opinion.
- **Running that script by path,** with or without the skill's path as an argument, and with its output sent to a scratch file: no opinion.
- **Folder warning:** `.md`, `.txt` and extensionless files below each of the five folders ask. A `.py` file asks only below `.claude`, so "can ask" is the right strength. `hooks` is rightly absent: a file below it gets no opinion.
- **"nothing ran":** live.txt's shell log for the new guard has only the follow-up `cat`.

**Evidence:** `hooks/guard-trusted-writes.py:418-430`, `hooks/guard-trusted-writes.py:643-645`, `S/probe.log`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:29-30`

---

## Claim 25: `soft_gate`'s docstring, and the refusal's tail for an unreadable marker

**Location:** `hooks/guard-trusted-writes.py:298-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when it asks, denies or returns, and the tail's text; does not establish that an agent will report the error.
**Legibility-target:** for-orchestrator-synthesis

With a 300-character id the reason names "OSError: [Errno 36] File name too long" and ends "Name the guard's error in your report too, and leave the fix to the owner, outside Claude." The shipped deny rules name only settings, hooks and the two global CLAUDE.md files, so none names a soft path.

**Evidence:** `hooks/wiring.json`, `S/probe.log`

---

## Claim 26: "Claude Code sets agent_id only for a subagent's call; agent_type is also set on the main thread of an --agent session. Absent … means ask"

**Location:** `hooks/guard-trusted-writes.py:717-719`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the binary's description and the guard's answer for absent, empty, null and type-only input; I did not run an `--agent` session.
**Legibility-target:** for-orchestrator-synthesis

The description is quoted in Claim 7. The code is `subagent_bash=bool(data.get("agent_id"))`. The type-only, empty and null cases all give `ask`.

**Evidence:** `hooks/guard-trusted-writes.py:714-720`, `S/probe.log`

---

## Claim 27: web-taint-mark.py: the docstring on Agent-tool subagents, and "most later writes to policy files … will ask for review or be refused"

**Location:** `hooks/web-taint-mark.py:9-10` and `:85-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the printed message and the ordinary routes; "most" is loose, since a shell write to `.claude/foo.txt` and a file-tool write to a `.py` file below `skills/` get no opinion.
**Legibility-target:** for-orchestrator-synthesis

The hook prints the quoted sentence. An Edit of a skill, `CLAUDE.md` or a project's `.claude/` file asks. A Bash write that names one asks or is refused. The global settings and CLAUDE.md are deferred to the deny rules.

**Evidence:** `hooks/web-taint-mark.py:85-86`, `S/probe.log`

---

## Claim 28: replay.py.txt's header against its code

**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:1-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers usage, all three options, what is left out, the wait and the output, on my own transcript; "as the guard before 2026-12-23 saw every call" describes the answers, since the old guard did receive the field and ignored it (live.txt, base run).
**Legibility-target:** for-orchestrator-synthesis

- A nested file, a row with no timestamp and a Read call were left out, with "1 untimed rows left out" printed.
- `--until` dropped the later call.
- `--list` printed tool, answer, seconds and agent, and no content.
- The hard command stayed `deny` in both modes.
- Unknown and shortened flags exit 2.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:21-85`, `S/probe.log`

---

## Claim 29: The live record, run-live.sh.txt's header, and the Live-verified trailer of c6514336

**Location:** commit c6514336d (trailer); `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-30`; `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:2-15`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the record shows what the trailer says, for the guard at HEAD; does not independently reproduce the live run, which my brief rules out.
**Legibility-target:** for-orchestrator-synthesis

- HEAD's guard is blob `471738a26dff956cf90f631a4bcb4a822ef96a60`, as live.txt line 2 and the trailer say. The base blob `279d869e…` is 8077cfd5's.
- **Base run:** two prompts, and both callers' calls return `QPP-PROMPTED`.
- **New run:** one prompt, for the main thread. The subagent's result is the refusal, and `toolu_sub_001` returns `QPP-RAN`.
- The refusal in live.txt equals, character for character, the one HEAD's guard emits (E1).
- The script's five replacement strings each occur once in the harness, so its assertions would hold.
- The trailers of 6aeac81f5 and e5a0d1c2 also name the guard blobs of their own commits (`e09e64d3`, `4fceec43`).

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-30`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:16-86`, `S/probe.log`

---

## Claim 30: The test file's names and comments

**Location:** `test/hooks/guard-subagent-deny.bats:3-178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each case's name against its assertions; case 8 checks "unchanged" on one soft path and one hard path per file tool and one hard Bash shape, not every rule.
**Legibility-target:** for-orchestrator-synthesis

- Case 6 runs type-only, empty and null input.
- Case 7 uses a 300-character id: "too long for a file name, for any uid".
- Case 8 loops over Edit, Write and MultiEdit, and over a marked and a clean session for the hard rule.
- All 8 pass at HEAD.

**Evidence:** `test/hooks/guard-subagent-deny.bats:92-178`, `S/probe.log`

---

## Claim 31: Commit 6aa5b6e6b: "Edit/Write asks in a subagent stay, as a question for the owner in the ready marker"

**Location:** commit 6aa5b6e6b (Notes)
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the plan to ask the owner; the first half (the asks stay) still holds.
**Legibility-target:** for-author

A later commit dropped the question. c6514336d says "no question to the owner about a subagent's Edit and Write asks. Q-515, open, already covers those prompts", and the research doc says "this unit asks nothing more" (`:133`). Rubric row C13 lists three other commit-message statements and not this one. The current facts are in the research doc, so nothing at HEAD needs a change.

**Evidence:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:133`

---

## Claim 32: Commit 6aeac81f5: "adds FP-214"

**Location:** commit 6aeac81f5
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number only.
**Legibility-target:** for-author

The entry is now "**FP-217** 2026-12-23" (`docs/failure-patterns.md:359`); FP-214 is another entry, from main. Already recorded in rubric row C13 as Won't-Fix.

**Evidence:** `docs/failure-patterns.md:356-359`

---

## Claim 33: Commit 6aeac81f5: "one Write to a fixture under .claude/ still asks"

**Location:** commit 6aeac81f5 (Notes)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count only.
**Legibility-target:** for-author

Two Writes ask: replay.txt has `Write ask over 10 min 1` and `Write ask under 1 min 1`. The doc at HEAD says "the two Write asks stay". Already recorded in rubric row C13.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/replay.txt:17-18`, `runs/guard-subagent-deny-2026-12-23/results/replay.txt:29-30`

---

## Claim 34: Commit 16a315f59: "The subagent was not waiting on an approval"

**Location:** commit 16a315f59
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the statement against the repo's later record; I did not open the transcript.
**Legibility-target:** for-author

Q-506 says "The cycle checked, and it was: the reviewer sent two commands together, one came back, and the other gets `ask` when replayed through the guard." The research doc's "Review state" carries the correction. Already recorded in rubric row C13 as Won't-Fix. This is a wrong reading and not an invented symbol, so it does not belong in the hallucination log.

**Evidence:** `docs/working/questions-archive.md:17030`, `docs/working/research-2026-12-23-loops-stuck-on-approval.md:193`

---

## Claims Requiring Attention

### Incorrect
- **Claim 34** (commit 16a315f59): says the reviewer was not waiting on an approval; it was. Recorded in rubric row C13 and corrected in the research doc. No action needed.

### Stale
- **Claim 31** (commit 6aa5b6e6b): announces an owner question that was later dropped. New; optional: add it to rubric row C13.
- **Claim 32** (commit 6aeac81f5): FP-214 is now FP-217. Recorded in C13.

### Mostly Accurate
- **Claim 33** (commit 6aeac81f5): two Writes still ask, not one. Recorded in C13.

### Unverifiable
- **Claim 9** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:32-34`): needs the private transcripts. Recorded in C17.

## Goal-Alignment Note

**Success criterion:** "a code fact-check report in the skill's format, returned as your final message, giving every checkable claim in the diff a verdict."

**Answered:** every item on the brief's list has a verdict. Closely related sentences that earned the same verdict share one claim. The checkout is unchanged, and nothing I started is still running.

**Out of scope:** the private transcripts; repeating the live run against the real `claude`; the text of the branch's earlier review reports, which I used only to check the rubric's references; whether the design choices are right.

**Escalate:** nothing. One residue for the synthesis, not a defect: the refusal and the guide row warn about folder names only, while a scratch file itself named `CLAUDE.md`, `AGENTS.md` or `*.mdc` also asks (Claims 20 and 24).
