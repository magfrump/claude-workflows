# Code Fact-Check Report

**Commit:** 003f19555
**Replication:** k=1 (loop pass, decision 031)

**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-23-loops-stuck-on-approval`
**Scope:** branch `fix/loops-stuck-on-approval` at 003f19555 against main (0a6bc9487)
**Checked:** 2026-12-24 (UTC)
**Total claims checked:** 35
**Summary:** 23 verified, 7 mostly accurate, 2 stale, 1 incorrect, 2 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`. The central safety claim holds: nothing the ask stopped now passes.

**Execution provenance.** Every `executed` claim cites one of these runs. FC1 = `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/fc1`. Each script was started from the checkout under `timeout 120` and made its own temp dir as cwd. The guard ran only on piped JSON, with HOME and CC_WEB_TAINT_DIR inside FC1.

| Tag | Command | cwd | Exit | Time (UTC) | Captured output |
|---|---|---|---|---|---|
| P | `python3 FC1/probe.py` (guard at HEAD and at 8077cfd5) | `FC1/probe-re1jer8i` | 0 | 2026-12-24T00:58:41 | `FC1/probe.log` |
| B | `bash FC1/bats.sh` (new test file at HEAD, then on the 8077cfd5 guard) | `FC1/bats-c1ZigZ` | script 0; bats 0, then 1 | 00:59:00 | `FC1/bats.log` |
| X | `bash FC1/existing.sh` (existing guard and marker suites) | `FC1/ex-1gCtl8` | 0; both suites 0 | 00:59:07 | `FC1/existing.log` |
| A | `bash FC1/aa.sh` (auto-approve hook with a custom allow list) | `FC1/aa-KDhSTG` | 0 | 01:01:37 | `FC1/aa.log` |

---

## Claim 1: "ask on soft policy paths when the session is web-tainted (a subagent's Bash command is denied there instead of asked)"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ask/deny split by caller in a tainted session; does not establish the unreadable-marker case, which the line omits.
**Legibility-target:** for-orchestrator-synthesis

All seven soft names tried gave `deny` with an `agent_id`, and `ask` without one. Code: `subagent_bash=bool(data.get("agent_id"))` (`hooks/guard-trusted-writes.py:711`).

**Evidence:** `hooks/guard-trusted-writes.py:705-712`, `FC1/probe.log` (P)

---

## Claim 2: "**FP-217** 2026-12-23 symptom:… cause:environment-divergence fix:rekey-the-guard ref:docs/working/research-2026-12-23-loops-stuck-on-approval.md"

**Location:** `docs/failure-patterns.md:359`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers unique number, vocabulary and ref; does not establish the "87 minutes" in the symptom (Claim 5).
**Legibility-target:** for-orchestrator-synthesis

- FP-217 occurs once and follows FP-216.
- Both categories are in the file's tables: `` `environment-divergence` | the code assumed a default the target environment does not have `` and `` `rekey-the-guard` | key the check on the property that actually discriminates ``.
- The ref file exists.

**Evidence:** `docs/failure-patterns.md:356-359`

---

## Claim 3: "one that names a soft one (`SOFT_FRAG`: a path below `.claude/skills`, `memories`, `commands` or `agents`, a `CLAUDE.md`, `AGENTS.md` or `.mdc` name) is `soft`"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list against the regex; does not establish that the pattern matches only policy files.
**Legibility-target:** for-author

The list leaves out `CLAUDE.local.md`: `(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)` (`hooks/guard-trusted-writes.py:634-636`). `echo x > CLAUDE.local.md` gives deny in a subagent and ask on the main thread. The same omission is in the refusal text (Claim 24).

**Evidence:** `hooks/guard-trusted-writes.py:634-653`, `FC1/probe.log` (P)

---

## Claim 4: "Nothing in the hook reads who is calling"; "A subagent's calls carry the parent's id"; "Present only when the hook fires from within a subagent …"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:19-21`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard before this branch, the quoted text in the installed 2.1.357 binary, and the id in the live record; does not establish later releases. The first sentence is true only of the pre-change guard.
**Legibility-target:** for-orchestrator-synthesis

- The guard at 8077cfd5 has zero occurrences of `agent_id`.
- The binary holds the quoted text, including "Absent for the main thread, even in --agent sessions. Use this field (not agent_type)".
- In each live session all three hook inputs carry one `session_id`, for example `d91d1755-…` with `has_agent_id` false, true, true (`results/live.txt:5-7`).

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:5-7`, `runs/guard-subagent-deny-2026-12-23/results/live.txt:19-21`

---

## Claim 5: The replay table (5/6/12, 1/0/1), "the brief's 12", "None writes a policy file", "324 calls … no ask", "17.7 minutes", "no Bash call asks. The 23 that asked are refused"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:25-34`, `:177`, `:189`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all replay-derived numbers, including "12 … 10 to 87 minutes" in the guard header and commit 6aeac81f5; does not establish any of them.
**Legibility-target:** for-orchestrator-synthesis

The transcripts are not in the repo and the replay script "was not kept". The brief gives the same figures ("The 12 waits were 10 to 87 minutes"), but from the same source. Needed: the session's `subagents/*.jsonl` and a replay.

**Evidence:** `docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`

---

## Claim 6: "`/home/node/...` followed by ` -c` (as in `head -c 29000`) reads to `WRITE_PRIMITIVE` as `node -c`"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:33`, `:223`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern when ` -c` comes later on the same line; does not establish that four of the 23 had this shape.
**Legibility-target:** for-orchestrator-synthesis

Pattern: `\b(python[0-9.]*|node|perl|ruby)\b[^\n]*\s-[ce]\b` (`hooks/guard-trusted-writes.py:611`). `cat /home/node/….md | head -c 29000` is denied. The same command spelled with `~`, and `head -c 29000 /home/node/…`, get no opinion.

**Evidence:** `hooks/guard-trusted-writes.py:604-612`, `FC1/probe.log` (P)

---

## Claim 7: "On the guard at 8077cfd5 the first case shows `ask` for the brief's three shapes with an `agent_id` (5 of the 8 cases fail there; the other 3 pin what must not change)"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 5/3 split; the run shows `ask` for the first shape only, because the case stops at its first failure.
**Legibility-target:** for-orchestrator-synthesis

Cases 1, 2, 4, 5 and 7 fail and 3, 6 and 8 pass. Case 1 prints `want '0 deny', got '0 ask'`. The base guard has no caller logic, so the other two shapes ask as well (paraphrased — no quote available because the claim covers absence of code: no `agent_id` in the 8077cfd5 guard).

**Evidence:** `FC1/bats.log` (B), `test/hooks/guard-subagent-deny.bats:92-172`

---

## Claim 8: Prior failures FP-055/073/127/185/203, the Q-048 withdrawal, and decision 014's pruned "[4]"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:58-65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the references and their gist; does not establish that the grep found every relevant pattern.
**Legibility-target:** for-orchestrator-synthesis

- FP-055, FP-127 and FP-185 are `cause:overbroad-guard fix:narrow-the-guard`. FP-073 is `guard-defers-to-deny-rules-that-were-never-wired`. FP-203 is `hook-built-its-deny-reason-from-the-raw-json-value`.
- The Q-048 rubric records new routes in passes 2 and 3, then "The exemption is fully withdrawn" (`:12-14`).
- 014 has "[4 deny-with-guidance hook]: dominated by the post-failure hint hook — predicting denials duplicates settings". The doc changes only the punctuation.
- "`agent_id` is only tested for truth here, never formatted" matches `bool(data.get("agent_id"))`.

**Evidence:** `docs/failure-patterns.md:197`, `docs/failure-patterns.md:345`, `docs/decisions/014-secure-tool-guidance-layers.md:77`, `docs/reviews/code-review-rubric-2026-09-23-ans-guard-q048-q050.md:12-14`

---

## Claim 9: "No command that is stopped today passes" / "In an unmarked session nothing changes" / "No family is newly open"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:11`, `:43-45`, bypass table
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's own decision for every input; does not establish what a refused agent does next, such as running a script by path.
**Legibility-target:** for-orchestrator-synthesis

The only new branch is `if subagent_bash and (err or tainted): … emit("deny", …)` (`hooks/guard-trusted-writes.py:296-300`). It fires on exactly the two conditions that would otherwise ask, and `emit` exits. The hard check runs before it. In every probe the old guard's `ask` became `deny`, and `deny` and "no opinion" did not change.

**Evidence:** `hooks/guard-trusted-writes.py:290-309`, `hooks/guard-trusted-writes.py:681-712`, `FC1/probe.log` (P)

---

## Claim 10: "`sed -i` on `skills/x/SKILL.md`, which the guard does not see in a checkout"; the uncovered families (script by path, `ln -s`, `git checkout`, `skil""ls`, a glob)

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:133`, `:224`, bypass table
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one probe per family; does not establish that the list of uncovered families is complete.
**Legibility-target:** for-orchestrator-synthesis

Each gets no opinion on both guards, in both callers. `TODO(A8)` and `TODO(N2)` exist at `hooks/guard-trusted-writes.py:583` and `:598`.

**Evidence:** `hooks/guard-trusted-writes.py:583-603`, `FC1/probe.log` (P)

---

## Claim 11: "`guard-trusted-writes.bats` has over 1,500 lines"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:135`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line count only; nothing else about the file.
**Legibility-target:** for-orchestrator-synthesis

`wc -l` gives 1523 (paraphrased — no quote available because the claim is about file size).

**Evidence:** `test/hooks/guard-trusted-writes.bats:1523`

---

## Claim 12: "an Edit asks for `skills/dev-cycle/SKILL.md`, … It gets no opinion for `hooks/guard-trusted-writes.py`, … nor for any of the nine in a session that fetched nothing"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all nine existing files with an unlinked config dir; does not establish a host whose live CLAUDE.md or hooks link into the checkout, where two of the nine would be denied (Claim 27).
**Legibility-target:** for-orchestrator-synthesis

All five "asks" paths gave ask and all four others gave no opinion, for Edit, Write and MultiEdit, on both guards, as subagent and as main thread. All nine gave no opinion in the clean session.

**Evidence:** `hooks/guard-trusted-writes.py:521-580`, `FC1/probe.log` (P)

---

## Claim 13: "`hooks/wiring.json` ships only `deny` rules … `auto-approve-allowed-commands.sh` can only allow, and stays silent on substitutions, redirects to a file, loops and interpreters"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:179`
**Type:** Behavioral / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wiring's permission block and one probe per listed shape; does not establish other silent shapes.
**Legibility-target:** for-author

- Everything holds except "interpreters", which is true only of shells and wrappers.
- With `Bash(python3:*)` allow-listed, `python3 s.py | cat` gets `"permissionDecision":"allow"`. `bash s.sh | cat` is silent.
- The refused list is `["bash","sh","zsh","dash","ksh","fish","env","xargs","sudo","nohup","nice", "timeout",…` (`hooks/auto-approve-allowed-commands.sh:735-736`), with no python, node or perl.
- Precise wording: "shells and wrappers such as `env` or `xargs`".

**Evidence:** `hooks/wiring.json` (`permissions` block), `hooks/auto-approve-allowed-commands.sh:733-737`, `FC1/aa.log` (A)

---

## Claim 14: Claude Code's own prompt under `.claude/` ("which an allow rule does not stop"), and "These cannot hang one"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:180-183`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the cited comment and the hooks' output kinds; does not establish Claude Code's own prompting, nor that the list of what can hang is complete.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/build-loop.sh:755-757`: "Claude Code protects .claude/, apart from a few exceptions of its own: each Write there asks, and an allow rule does not stop that." The doc drops "apart from a few exceptions".
- The two named gates end in `exit 2` or `exit 0`. No `permissionDecision` appears in the logging or reminder hooks (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `scripts/build-loop.sh:751-759`, `hooks/live-verify-gate.sh:250`, `hooks/claude-config-audit.sh:121-124`, `hooks/log-usage.sh:91`

---

## Claim 15: "The new test file passes, and so do the guard's and the marker's existing ones, unchanged"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:187`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three files; does not establish the full test gate.
**Legibility-target:** for-orchestrator-synthesis

8/8, 127/127 and 17/17 pass. The diff against main under `test/hooks/` is the one new file.

**Evidence:** `FC1/bats.log` (B), `FC1/existing.log` (X)

---

## Claim 16: "A background subagent and the main thread each send the same command. With the old guard both prompt. With the new one the subagent gets the refusal text and its next call runs; the main thread still prompts"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:188`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the stored record shows; the live script was not re-run (as briefed), and "background" is inferred, since neither the script nor the record states it.
**Legibility-target:** for-orchestrator-synthesis

- Base: two `can_use_tool` prompts, and `toolu_main_001` and `toolu_sub_000` are both `QPP-PROMPTED`.
- New: one prompt; `toolu_sub_000` holds the refusal and `toolu_sub_001` is `QPP-RAN`.
- The refusal in the record matches SUBAGENT_BASH at HEAD.
- The main thread's hook input is logged before the subagent's first in both runs. That fits a background agent and not a blocking one.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:3-29`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt`

---

## Claim 17: "The dev cycle checked and found that it was: it had sent two commands together … (Q-506, the question that sent this branch back)"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:193`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that Q-506 says this and was answered [1] re-dispatch; does not repeat the replay behind it.
**Legibility-target:** for-orchestrator-synthesis

Q-506: "The cycle checked, and it was: the reviewer sent two commands together, one came back, and the other gets `ask` when replayed through the guard."

**Evidence:** `docs/working/questions-archive.md:17018-17030`

---

## Claim 18: "The rubric in `docs/reviews/` has the passes"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:195`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers HEAD 003f19555; does not establish what the running review will add.
**Legibility-target:** for-author

No rubric for this branch exists at HEAD: no name in `docs/reviews/` matches `loops-stuck`, and the diff adds no file there (paraphrased — no quote available because the claim covers absence of a file). The sentence looks forward. It becomes true if this review's rubric is committed before merge; naming the file would make it checkable.

**Evidence:** `docs/reviews/`

---

## Claim 19: "a few reads are refused even alone (`cat` of a skill under `/home/node` with a later ` -c`, a `grep` for `->`), so splitting does not free them. The refusal's other route, the Read tool, does"

**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:197`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both shapes and the Read tool; the two shapes are examples, not the full set.
**Legibility-target:** for-orchestrator-synthesis

Both are denied alone. More read-only shapes denied alone: `grep -n install <skill>`, `grep -n 'cp' <skill>`, `cat <skill> >>/dev/null`, and `cd /home/node/x && wc -c .claude/skills/…`. Read gets no opinion and is not in the guard's matcher (`"Edit|Write|MultiEdit|Bash"`).

**Evidence:** `hooks/guard-trusted-writes.py:604-612`, `hooks/wiring.json`, `FC1/probe.log` (P)

---

## Claim 20: "Agent-tool subagents do too (Claude Code 2.1.357)"; "a subagent's Bash command that would ask is denied, with the way round in the message … Its `Edit` or `Write` to a soft policy file still asks, and can still wait"

**Location:** `guides/bare-host-hook-wiring.md:199-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers guard decisions and the id in the live record; does not establish other releases or how long a prompt waits.
**Legibility-target:** for-orchestrator-synthesis

Probes: soft Bash is denied and soft Edit/Write/MultiEdit ask, all with an `agent_id`. For the session id see Claim 4. The guide cites no evidence path; the marker's docstring does.

**Evidence:** `FC1/probe.log` (P), `runs/guard-subagent-deny-2026-12-23/results/live.txt:5-7`

---

## Claim 21: "The main thread is asked; a subagent's Bash command is refused instead … since a background agent's prompt can wait unseen"

**Location:** `guides/cc-isolated-usage.md:205-207`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both stated halves, which are true; does not establish the third case, which the text leaves out.
**Legibility-target:** for-author

A subagent's Edit or Write to a soft file is still asked, and that prompt can wait unseen. This passage splits the world into "main thread asked" and "subagent refused", so a reader can conclude that no subagent prompt remains. The bare-host guide states the third case. Add: "its Edit or Write still asks".

**Evidence:** `hooks/guard-trusted-writes.py:759-762`, `FC1/probe.log` (P)

---

## Claim 22: "A deny lets nothing through that the ask stopped. The file tools still ask, in a subagent too"

**Location:** `hooks/guard-trusted-writes.py:119-125`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's output for soft Bash and soft file-tool calls; does not establish the "12 … 10 to 87 minutes" figure (Claim 5) or how Claude Code combines several hooks' answers.
**Legibility-target:** for-orchestrator-synthesis

For the first sentence see Claim 9. For the second, the file-tool branch calls `soft_gate(sid, f"this write targets…", "injected instructions")` with no `subagent_bash`, so the default `False` holds. Every soft path tried asks with an `agent_id`.

**Evidence:** `hooks/guard-trusted-writes.py:290-309`, `hooks/guard-trusted-writes.py:759-762`, `FC1/probe.log` (P)

---

## Claim 23: "Gated to "ask" only when the session is web-tainted, or when its taint marker cannot be read …"; "error names it, and the caller asks (H2)"

**Location:** `hooks/guard-trusted-writes.py:59-61`, `:260`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two sentences the branch did not touch; does not cover the new header paragraph, which is right.
**Legibility-target:** for-author

- `taint_state`'s docstring says that on an unreadable marker "the caller asks". Its only caller, `soft_gate`, now denies when `subagent_bash` is set. An over-long session id gives `deny` for a subagent's Bash and `ask` for its Write.
- The SOFT-tier header paragraph likewise names only "ask". The new paragraph at `:119` corrects it for a reader who gets that far.
- Suggested: "the caller asks, or denies a subagent's Bash command".
- Not a finding: "SOFT never denies" at `:565` sits in `classify_path`, which serves only the file tools, and is still true there.

**Evidence:** `hooks/guard-trusted-writes.py:255-273`, `hooks/guard-trusted-writes.py:290-309`, `FC1/probe.log` (P)

---

## Claim 24: "names a trusted-policy file (a skill, memory, command or agent file, a CLAUDE.md or AGENTS.md, or an .mdc rule)"

**Location:** `hooks/guard-trusted-writes.py:278-279`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list against SOFT_FRAG; does not establish that a match is always a policy file.
**Legibility-target:** for-author

Every listed kind is right, but `CLAUDE.local.md` also triggers the refusal and is not listed (regex in Claim 3). "A skill" means a path below `.claude/skills` only; a checkout's `skills/x/SKILL.md` never triggers it.

**Evidence:** `hooks/guard-trusted-writes.py:634-636`, `FC1/probe.log` (P)

---

## Claim 25: "This Bash command writes something … If the policy file is only read or named, run the read and the write as two separate commands"

**Location:** `hooks/guard-trusted-writes.py:278-283`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers splitting for ordinary reads and for reads the pattern misreads as writes; does not establish how an agent reacts to the text.
**Legibility-target:** for-author

- For a command that does write, splitting works: `echo x > /tmp/a`, `cat`, `grep -n Step`, `sed -n`, and reads with `2>/dev/null` or `2>&1` each get no opinion.
- For the read-only shapes in Claim 19, "writes something" is false and there is no write to split off, so the first route fails. The second route in the same sentence, "or read it with the Read tool", works.
- Precise wording would say the command *looks like* it writes, and that a read refused on its own should go to the Read tool.

**Evidence:** `hooks/guard-trusted-writes.py:277-288`, `hooks/guard-trusted-writes.py:604-612`, `FC1/probe.log` (P)

---

## Claim 26: "read it with the Read tool. Put text that names it (a script, a brief, a commit message) in a file with the Write tool and pass that file by path, as in `git commit -F <file>`"

**Location:** `hooks/guard-trusted-writes.py:283-285`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this guard's answer for an ordinary scratch path; does not establish Claude Code's own prompts, nor a scratch file whose own path is soft.
**Legibility-target:** for-orchestrator-synthesis

- No opinion for: Read; Write to `/tmp/scratch/msg` and `/tmp/scratch/s.py` with content naming policy files; `git commit -F /tmp/msg`; `git add CLAUDE.md && git commit -F …`; and `python3` or `bash` on a script path.
- Residue: Write judges the path, so a scratch file below a `.claude/` dir, or a `.md`, `.txt` or extensionless file below a `skills/` dir, still asks (`/p/.claude/scratch/x.py` and `/tmp/scratch/skills/note.md` both asked).

**Evidence:** `hooks/guard-trusted-writes.py:409-421`, `hooks/guard-trusted-writes.py:714-762`, `FC1/probe.log` (P)

---

## Claim 27: "make that change with the Edit or Write tool, which asks the owner"

**Location:** `hooks/guard-trusted-writes.py:285-286`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each soft kind plus a linked CLAUDE.md; does not establish how Claude Code presents the ask in each permission mode.
**Legibility-target:** for-author

- It holds for every soft kind tried: `.claude/skills`, `memories`, `commands`, `agents`, project `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`, `.mdc`.
- Exception: Bash sees only text, so a bare `CLAUDE.md` with no home hint is soft even when it is the live global file. With `~/.claude/CLAUDE.md` linked to a checkout's `gi/CLAUDE.md`, the Bash write gets this refusal, and Edit on that file gets `deny`, not an ask.
- `echo x > CLAUDE.md` run from the home folder is similar: Edit of `~/CLAUDE.md` gets no opinion here and falls to the shipped `Edit(~/CLAUDE.md)` deny rule.
- The exception only narrows, so nothing unsafe follows.

**Evidence:** `hooks/guard-trusted-writes.py:521-580`, `hooks/guard-trusted-writes.py:638-653`, `FC1/probe.log` (P)

---

## Claim 28: soft_gate docstring: "With `subagent_bash`, deny with SUBAGENT_BASH where it would ask. An ask is safe here: no deny rule names a SOFT path"

**Location:** `hooks/guard-trusted-writes.py:291-294`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three outcomes and the shipped deny list; does not establish deny rules an owner adds.
**Legibility-target:** for-orchestrator-synthesis

The deny condition `(err or tainted)` is the union of the two ask conditions below it. The shipped Edit rules name only settings, hooks and the two global CLAUDE.md files.

**Evidence:** `hooks/guard-trusted-writes.py:290-309`, `hooks/wiring.json` (`permissions.deny`), `FC1/probe.log` (P)

---

## Claim 29: "Claude Code sets agent_id only for a subagent's call; agent_type is also set on the main thread of an --agent session. Absent, as in a release that drops it, means ask"

**Location:** `hooks/guard-trusted-writes.py:708-710`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers absent and empty values, and the binary's own description; does not establish an observed `--agent` session, since none was run.
**Legibility-target:** for-orchestrator-synthesis

Absent, null, `""`, `0`, `[]` and `{}` ask; any other value denies. The binary text in Claim 4 supports both statements about the fields. In the live record the main thread has `"has_agent_id":false,"agent_type":null`.

**Evidence:** `test/hooks/guard-subagent-deny.bats:136-144`, `FC1/probe.log` (P)

---

## Claim 30: "Agent-tool subagents do the same (Claude Code 2.1.357, runs/guard-subagent-deny-2026-12-23/)"

**Location:** `hooks/web-taint-mark.py:7-8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that an Agent-tool subagent reports the parent's session id; the live run made the marker in its hook wrapper, so a real fetch by a subagent marking its parent is inferred.
**Legibility-target:** for-orchestrator-synthesis

The record shows version 2.1.357 and one `session_id` for both callers. The run script starts the subagent with `"name": "Agent"`. The marker is keyed on that id alone: `marker = TAINT_DIR / sid`.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-7`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:52`

---

## Claim 31: "later writes to policy files (skills, CLAUDE.md, .claude/) will ask for review"

**Location:** `hooks/web-taint-mark.py:85-86`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the runtime message printed on each fetch, which the branch did not touch; does not cover the docstring (Claim 30).
**Legibility-target:** for-author

A subagent's Bash write is now refused, not put up for review. The message still holds for the main thread and for the file tools. Suggested: "will ask for review (a subagent's shell command is refused)". Before the branch it was already loose about hard files, which are denied.

**Evidence:** `hooks/guard-trusted-writes.py:296-300`, `FC1/probe.log` (P)

---

## Claim 32: run-live header: "no model, no quota, no network … the subagent issues a Bash command …, then the main thread issues the same one … logs the session id and whether agent_id is set, then runs the guard unchanged"

**Location:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:2-15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the header against the script, harness and record; does not establish a repeat run.
**Legibility-target:** for-author

The order is wrong in the record: in both sessions the main thread's hook input is logged before the subagent's first (`results/live.txt:5-6`, `:19-20`). The rest matches: the API is at `http://127.0.0.1:$PORT`, and the wrapper ends in `python3 "$QPP_W/hooks/guard-trusted-writes.py" < "$QPP_T/in.$$"`.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:50-66`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt`

---

## Claim 33: The test file's names and comments

**Location:** `test/hooks/guard-subagent-deny.bats:3-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its assertions; does not establish that these shapes held real agents (`:60-61`, see Claim 5), and three names are wider than their cases, as listed.
**Legibility-target:** for-orchestrator-synthesis

All eight pass and assert what they name. Residues:
- "a subagent's file tools … are unchanged" tests Write only, on two paths. Edit and MultiEdit are not covered; my probes show them unchanged.
- "the way round the deny names works" covers the split and `git commit -F`, not the Write or Read routes.
- "offers no script route" is pinned by the caveat sentence ("a script that writes … breaks the same rule"), not by absence of the word "script".

**Evidence:** `test/hooks/guard-subagent-deny.bats:92-172`, `FC1/bats.log` (B)

---

## Claim 34: "Live-verified: … base 8077cfd5 against guard blob e09e64d3: the background subagent's command prompted on the base and is a PreToolUse deny on the new guard, its follow-up read ran, and the main thread's same command prompted on both"

**Location:** commit 6aeac81f5 (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers blob identity and the recorded results; `live.txt` does not record the base commit, so "base 8077cfd5" rests on the trailer alone.
**Legibility-target:** for-orchestrator-synthesis

- The guard is blob `e09e64d3dde46d4e32649cbc26c62e7a0b8ba6c3` at 6aeac81f5 and at HEAD, and `live.txt:2` names the same blob. The live evidence therefore applies to HEAD.
- The guard at 8077cfd5 is blob 279d869eb, the same as main's now. 8077cfd5 is an ancestor of HEAD and the parent of the branch's first commit.
- For the results see Claim 16.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/results/live.txt:1-29`

---

## Claim 35: "The subagent was not waiting on an approval: its last command had returned 22 minutes before it was stopped"

**Location:** commit 16a315f59 (message)
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the handoff statement; does not establish the reviewer's true state, which needs its transcript.
**Legibility-target:** for-orchestrator-synthesis

Q-506 and the research doc (`:193`) both say the opposite (Claim 17). The doc at HEAD already corrects it, so no change to the branch is needed. Do not carry the sentence into the merge message.

**Evidence:** `docs/working/questions-archive.md:17018-17030`, `docs/working/research-2026-12-23-loops-stuck-on-approval.md:193`

---

## Claims Requiring Attention

### Incorrect
- **Claim 18** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:195`): points to a rubric in `docs/reviews/` that does not exist at HEAD; true once this review's rubric is committed.

### Stale
- **Claim 23** (`hooks/guard-trusted-writes.py:59-61`, `:260`): "the caller asks" on an unreadable marker, and SOFT "gated to ask", no longer hold for a subagent's Bash command.
- **Claim 31** (`hooks/web-taint-mark.py:85-86`): the per-fetch message says later policy writes "will ask for review"; a subagent's shell write is now refused.

### Mostly Accurate
- **Claim 25** (`hooks/guard-trusted-writes.py:278-283`): some pure reads are refused as "writes something", and splitting cannot free them; only the Read route does.
- **Claim 27** (`hooks/guard-trusted-writes.py:285-286`): Edit/Write is denied, not asked, when a bare `CLAUDE.md` is the live global file.
- **Claim 24** (`hooks/guard-trusted-writes.py:278-279`): the list of kinds omits `CLAUDE.local.md`.
- **Claim 3** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:18`): same omission.
- **Claim 21** (`guides/cc-isolated-usage.md:205-207`): does not say a subagent's Edit or Write still asks and can wait.
- **Claim 13** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:179`): "interpreters" should be "shells and wrappers"; an allow-listed `python3` is approved.
- **Claim 32** (`runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:4-6`): the record shows the main thread's command first, not after the subagent's.

### Unverifiable
- **Claim 5** (`docs/working/research-2026-12-23-loops-stuck-on-approval.md:25-34`, `:177`, `:189`): needs the measured session's transcripts.
- **Claim 35** (commit 16a315f59): needs the stopped reviewer's transcript; Q-506 contradicts it.

## Goal-Alignment Note

- **Success criterion:** "a code fact-check report in the skill's format, returned as your final message, giving every checkable claim in the diff a verdict."
- **Answered:** every claim group you listed has a verdict. Closely related sentences with the same verdict are grouped under one number. The guard at HEAD is the live-verified blob, and "5 of the 8 cases fail" is reproduced.
- **Out of scope:** the replay counts (marked Unverifiable as briefed), a repeat of the live run, the full test gate, and the divergent-design scores and effort estimates (judgment, not checkable). I changed nothing in the checkout, did not write to the hallucination log (Claim 18 is a pending reference, not a fabricated symbol), and have no process left running.
- **Escalate:** nothing.
