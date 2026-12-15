Commit: 885297cd

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-which-code-review-runs (branch research/which-code-review-runs)
**Scope:** `git diff main...HEAD`: claims in `docs/working/research-2026-12-15-which-code-review-runs.md`, the Status line of `docs/working/briefs/2026-12-15-which-code-review-runs.md`, rubric header/status consistency in `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`, and the six commit messages in `git log main..HEAD`. Replicate 3 of k=3, final confirming pass (iteration 3).
**Checked:** 2026-12-14
**Total claims checked:** 35
**Summary:** 30 verified, 2 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The closest logged class is "a specific measured value quoted from an artifact set that does not contain it" (entries first seen 2026-08-18, 2026-09-12, 2026-09-25). Every measured value in the research doc was recomputed from the saved probe outputs below; none matches that pattern.

Execution provenance for all `executed` claims: cwd `/workspace/.worktrees/wt-2026-12-15-which-code-review-runs` (shell) and `.../probes/` (JSON parse), run 2026-12-15T01:5x UTC (local 2026-12-14 17:5x -0800), exit 0 for every command. Captured output:
- `exec-log-1.txt`: `claude --version`, `wc -c` of SKILL.md, `readlink ~/.claude/skills`, the two `rg -a -o -c` binary-string counts, `diff probe.sh <doc's quoted script>`, `ls -la --time-style=full-iso probes/`.
- `exec-log-2.txt`: a `python3 -I` parse of the four `probes/*.jsonl` files (init event, result envelope, expanded user message, marker strings).

Both are in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/review3/code-fact-check-report-2026-12-14-which-code-review-runs-final2-r3/`. `doc-script.sh` in the same directory is lines 31-55 of the research doc, extracted for the diff. No `claude -p` session was run. `claude --version` and `claude --help` were the only `claude` calls.

---

## Claim 1: "Status: done"

**Location:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the diff changes only the brief's status line from `open` to `done`, and that the brief asks for that in the merging change. Does not establish that the unit meets every acceptance criterion.
**Legibility-target:** for-author

The diff is one line: `-Status: open` / `+Status: done`. The brief itself (`docs/working/briefs/2026-12-15-which-code-review-runs.md:20`) says: "In the change that merges this work, change this brief's status line from open to done."

**Evidence:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`, `:20`

---

## Claim 2: "Branch: research/which-code-review-runs, from 456a58f6"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:4`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch's fork point. Does not establish anything about later merges from main (there are none on the branch).
**Legibility-target:** for-author

`git merge-base main HEAD` prints `456a58f6`, and `git log -1 02f2e135^` (the first branch commit's parent) is `456a58f6`.

**Evidence:** `git merge-base main HEAD`; commit `02f2e135`

---

## Claim 3: "Motive: roadmap item filed under Now (In flight since this brief), triage `docs/working/triage-2026-12-14-duet-audits.md` item A3 (drift audit finding 4)."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the roadmap item sits today and the triage item's ID and source. Does not establish when the item moved from Now to In flight.
**Legibility-target:** for-author

The roadmap has the item under `## In flight` (`docs/roadmap.md:46`), at `docs/roadmap.md:48`: "**Agent: which `code-review` runs, the harness skill or the built-in?** (filed 2026-12-14, triage A3)". The triage doc has it at `docs/working/triage-2026-12-14-duet-audits.md:56`: "**A3 · Does the harness `code-review` or the built-in `/code-review` win?** ([D4], collision-related)". Drift-audit row 4 (`docs/working/feedback/claude-workflows upstream-drift audit.md:213`) is the `/code-review` functional-conflict row.

**Evidence:** `docs/roadmap.md:46-48`, `docs/working/triage-2026-12-14-duet-audits.md:56`, `docs/working/feedback/claude-workflows upstream-drift audit.md:213`

---

## Claim 4: "On Claude Code **2.1.347** ... (`~/.claude/skills/code-review/SKILL.md`; `~/.claude/skills` is a symlink to the root-owned `/opt/claude-workflows/skills/`)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11` (also `:64`)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed CLI version, the version each run's init event reports, the symlink target and the target's ownership. Does not establish that the CLI will not auto-update later.
**Legibility-target:** for-author

`claude --version` prints `2.1.347 (Claude Code)`. `ls -ld` shows `/home/node/.claude/skills -> /opt/claude-workflows/skills` and `dr-xr-xr-x 1 root root ... /opt/claude-workflows/skills`. All four `system/init` events carry `claude_code_version` `2.1.347` (exec-log-2: `baseline 2.1.347 ...`, `typed 2.1.347 ...`, `skilltool 2.1.347 ...`, `safemode-typed 2.1.347 ...`).

**Evidence:** `exec-log-1.txt`, `exec-log-2.txt`; command `timeout 60 claude --version` (exit 0)

---

## Claim 5: "Its own registry shows only one `code-review`." / "In none of these runs does `slash_commands` or `skills` list `code-review` twice ... The other built-in review commands, `ultrareview` and `security-review`, are separate entries present in every run. Under `--safe-mode` the built-in `code-review` takes its own entry." / "yes (once; 21 skills listed vs 61)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`, `:73`, `:79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts in the four saved init events: `code-review` appears exactly once in `slash_commands` and in `skills`, there are 61 skills (21 under safe mode), and `ultrareview` and `security-review` appear in `slash_commands` in all four runs. Does not establish how the registry is built internally ("the name collision is resolved when the registry is built" is an inference from the single entry).
**Legibility-target:** for-author

exec-log-2 lines: `baseline ... slash 98 cr 1 skills 61 ultra True secrev True`, the same for typed and skilltool, and `safemode-typed ... slash 57 cr 1 skills 21 ultra True secrev True`. In the normal runs `ultrareview` and `security-review` are in `slash_commands` but not in `skills`. Under safe mode the only review-ish entries are `['code-review', 'ultrareview', 'security-review']`.

**Evidence:** `exec-log-2.txt`; `probes/{baseline,typed,skilltool,safemode-typed}.jsonl` (init events)

---

## Claim 6: "Scope of that verdict ... This repo has no `.claude/skills/` or `.claude/commands/` today, so its worktrees are covered by the probed case. Even so, the verdict does not settle precedence for review gates in general (constraint H1: a gate's logic runs from a copy the change cannot edit)."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the worktree has no `.claude/` directory, that no tracked path matches `.claude/skills/` or `.claude/commands/`, and that H1 on main says what the gloss says. Does not establish what other repos' checkouts contain.
**Legibility-target:** for-author

`ls -a .claude` gives "No such file or directory". `git ls-files | grep -E '(^|/)\.claude/(skills|commands)/'` returns nothing. `git show main:docs/constraints.md` line 3: "H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit (the root-owned image payload or the host)". The doc's gloss matches.

**Evidence:** `docs/constraints.md:3` (main), worktree root listing

---

## Claim 7: "(a) ... The tool's loaded text opens `Base directory for this skill: /home/node/.claude/skills/code-review` and contains `# Code Review Orchestrator`. It does not contain `REVIEW.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:17` (also `:72`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text of the user message that follows the Skill tool result in `skilltool.jsonl`. Does not establish the behavior of the Skill tool under other cwd or project-level skill conditions.
**Legibility-target:** for-author

exec-log-2, skilltool: head `'Base directory for this skill: /home/node/.claude/skills/code-review\n\n## Dependencies\n\nOrc'`, `# Code Review Orchestrator True`, `REVIEW.md False`.

**Evidence:** `exec-log-2.txt`; `probes/skilltool.jsonl`

---

## Claim 8: "Typing `/code-review` adds 37,854 input tokens over a baseline prompt. That matches the 106,292-byte harness SKILL.md (2.81 bytes per token). The built-in's prompt is 6,912 bytes, about 2.5k tokens." / table: `cache_creation_input_tokens` 16,447 and 54,301

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:18`, `:70-71`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and each input figure. Does not establish that the whole 37,854-token delta is SKILL.md text: the doc says "matches", which is a ratio argument, not a byte-for-byte accounting.
**Legibility-target:** for-author

Result envelopes: baseline `cache_creation_input_tokens 16447`, typed `54301`. `cache_read_input_tokens` is 649 in both. `wc -c` gives `106292 /home/node/.claude/skills/code-review/SKILL.md`. Python: `54301-16447 = 37854`, `106292/37854 = 2.808`, `6912/2.81 = 2460`. The built-in prompt (safemode user message) is `text bytes 6912` (exec-log-2).

**Evidence:** `exec-log-1.txt`, `exec-log-2.txt`; `probes/baseline.jsonl`, `probes/typed.jsonl`, `probes/safemode-typed.jsonl`

---

## Claim 9: "(b') ... Typing `/code-rev` in the TUI lists one `/code-review` entry, and its description is the harness skill's ('Orchestrate a full code review: code-fact-check, ...')."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the saved TTY capture. Does not establish what Enter would have run. Medium confidence because the raw escape stream was read without a terminal emulator (`pyte` is not installed), so "one entry" rests on the redraws showing a single `/code-review` row and no second review description.
**Legibility-target:** for-author

`tty.raw.after` contains `/code-review ... Orchestrate a full code review: code-fact-check, then security, performance, API-consistency and diff-selected critics in parallel, then a red/amber/green rubric.` After the later keystrokes the rows below it are `code-fact-check` and then `pr-prep`. `grep -a -c 'REVIEW.md'` on `tty.raw` and on `tty.raw.after` returns 0. `tty_probe.py` writes the keys `for ch in "/code-rev"` and sends no `\r`.

**Evidence:** `probes/tty.raw.after`, `probes/tty_probe.py:20-24`

---

## Claim 10: "`pr-prep.md` (lines 181 and 259) tells an agent to run `/code-review --loop-pass`; `review-fix-loop.md` defers to the code-review skill and names no call of its own."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both cited lines and review-fix-loop.md's wording. Does not establish that these are the only `/code-review` mentions in pr-prep.md: `:265-267` also tells the agent to run the final confirming pass of `/code-review` without `--loop-pass`. The same skill resolves either way, so the omission does not affect the verdict.
**Legibility-target:** for-author

`workflows/pr-prep.md:181`: "- **Code review** (`/code-review --loop-pass`) — multi-critic structural review". `workflows/pr-prep.md:259`: "1. **Diff only the fixes.** Run `/code-review --loop-pass --range <sha>..HEAD`". `workflows/review-fix-loop.md:8`: "The code-review skill owns the tier definitions ..., the override-log format and verdicts ..., and `--loop-pass`." A grep for `/code-review` in review-fix-loop.md matches nothing.

**Evidence:** `workflows/pr-prep.md:181`, `:259`, `:265-267`; `workflows/review-fix-loop.md:8`

---

## Claim 11: "An agent cannot type a slash command. It invokes the Skill tool, which is path (a)."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:20`
**Type:** Architectural
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** This is a claim about how a Claude Code agent turns a slash-command instruction into a tool call. No saved artifact shows a pr-prep agent doing it, and running a session to observe it is outside this brief (no `claude` session). Does not affect the row's conclusion: path (b), headless typed, also resolves to the harness skill, so either way the call reaches the harness.
**Legibility-target:** for-orchestrator-synthesis

(paraphrased — no quote available because the claim covers absence of a code path: no probe file records an agent's handling of a written `/code-review` instruction.) The only artifact that bears on it is the skilltool run, where a prompted model reached the harness skill through the Skill tool (`{"skill": "code-review", "args": "--loop-pass"}` in `probes/skilltool.jsonl`).

**Evidence:** `probes/skilltool.jsonl` (first assistant event)

---

## Claim 12: "Control: under `--safe-mode`, which turns off user skills, the same typed `/code-review` expands to the **built-in** prompt. That prompt begins ``high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings``, contains `REVIEW.md`, and has neither `# Code Review Orchestrator` nor `code-fact-check`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:22` (also `:73`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the expanded user message in `safemode-typed.jsonl` and `claude --help`'s definition of `--safe-mode`. Does not establish the built-in's behavior past expansion, because its forked run was blocked.
**Legibility-target:** for-author

exec-log-2, safemode-typed: head `` '`high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings`\n\nY' ``, `REVIEW.md True`, `git diff origin/HEAD...HEAD True`, `# Code Review Orchestrator False`, `code-fact-check False`. `claude --help`: "--safe-mode  Start with all customizations (CLAUDE.md, skills, installed plugins, hooks, MCP servers, custom commands and agents, ...) disabled".

**Evidence:** `exec-log-2.txt`; `probes/safemode-typed.jsonl`; `claude --help` (exit 0)

---

## Claim 13: "Every live call ran from a fresh `mktemp -d` directory ... Each call runs under `timeout 300` with `--no-session-persistence --strict-mcp-config --max-budget-usd 1` and stream-JSON output. None passes `--bare`. ... `--tools ""` for the typed and baseline runs, `--tools "Skill"` for the Skill-tool run. ... The temp dirs were removed afterwards."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the saved `probe.sh` and the absence today of the four temp dirs named in the `.exit` files. Does not establish the flags the first three runs used beyond the inference in Claim 15. Safemode-typed also uses `--tools ""`, which the sentence leaves unstated.
**Legibility-target:** for-author

`probes/probe.sh` (matching the doc's `:35-53`): `T=$(mktemp -d) || exit 1`, `cd "$T" || exit 1`, `common=(-p --output-format stream-json --verbose --no-session-persistence --strict-mcp-config --max-budget-usd 1)`, `timeout 300 claude "${args[@]}"`. No `--bare` anywhere. The `.exit` files name `tmp=/tmp/tmp.LC1YDRVk0e`, `/tmp/tmp.0tL9HOXwPu`, `/tmp/tmp.fmg0ZZnDkk` and `/tmp/tmp.6JoUKH9Bvf`, and `ls -d` on each returns "No such file or directory".

**Evidence:** `probes/probe.sh:5-23`, `probes/*.exit`

---

## Claim 14: "Nothing was written into `~/.claude/` by hand."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Invariant
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** This is a claim about the session's actions that no file records. Does not reach `~/.claude/` contents. Same as pass-2 row C9.
**Legibility-target:** for-orchestrator-synthesis

(paraphrased — no quote available because the claim covers absence of an action and no file records it.) Only the orchestrating session's transcript could settle it.

**Evidence:** research doc `:28`; rubric row C9 (`docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:47`)

---

## Claim 15: "The script is quoted as it ran, except that the `baseline` mode and its mention in the usage comment were added after the typed, safemode-typed and skilltool runs; the executable lines those three runs used are otherwise identical."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60` (script `:30-56`)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff between the saved `probe.sh` and the quoted script, and the file mtimes. Does not establish the content of the pre-baseline script, which was not saved; the "otherwise identical" half rests on the author's account.
**Legibility-target:** for-author

`diff probes/probe.sh doc-script.sh` differs on one line only:

```
< # Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed)
> # Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed | baseline)
```

The mtimes fit the timing claim. `typed.exit` is 17:27:52, `safemode-typed.exit` 17:28:23, `skilltool.exit` 17:28:27, then `probe.sh` 17:28:44.98, then `baseline.stderr` 17:28:45.03. The precise version: the `baseline` case was added before the baseline run, and the usage-comment mention of `baseline` was never in the script that ran. The file the baseline run used was last modified before that run, and it lacks the mention. So the doc's line 32 differs from what any run executed. A reader of "added after the ... runs" would assume both additions ran in the baseline run. The difference is comment-only and does not change behavior.

**Evidence:** `exec-log-1.txt` (diff and `ls --full-iso`); `probes/probe.sh:2`; research doc `:32`, `:60`

---

## Claim 16: "The prompt goes in on stdin, not as an argument, because `--tools` is variadic and would take a following argument as a tool name. The typed and baseline runs use `--tools ""` in the throwaway repo, not an empty directory, so both see the same cwd ..."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:58`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `--tools` is declared variadic and that both modes run in the same `repo` cwd. Does not establish by experiment that a trailing positional prompt would be swallowed.
**Legibility-target:** for-author

`claude --help`: `--tools <tools...>   Built-in tools to make available: "" for none, ...`. The `<tools...>` form is commander's variadic syntax. `probe.sh` runs every mode after `cd repo || exit 1`.

**Evidence:** `claude --help` (exit 0); `probes/probe.sh:8`

---

## Claim 17: "The interactive menu probe used Python's `pty` module. It started `claude --strict-mcp-config` in this worktree, typed `/code-rev` **without pressing Enter** ..., saved the screen, then killed the process by its PID."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script's logic and the cwd shown in the capture. Does not establish that the script that ran is byte-identical to the saved one.
**Legibility-target:** for-author

`probes/tty_probe.py`: `pid, fd = pty.fork()`, `os.execvp("claude", ["claude", "--strict-mcp-config"])`, `for ch in "/code-rev": os.write(fd, ch.encode())`, then `os.kill(pid, signal.SIGKILL)`. No carriage return is written. `tty.raw` contains the path `/workspace/.worktrees/wt-2026-12-15-which-code-review-runs`.

**Evidence:** `probes/tty_probe.py:4-29`, `probes/tty.raw`

---

## Claim 18: Evidence table envelopes: baseline `false / success / 1`, typed `false / success / 1`, skilltool `false / success / 3`, safemode-typed `false / success / 0`; costs 0.132 / 0.465 / 0.513 / 0.061

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:70-73`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each result envelope's `is_error`, `subtype`, `num_turns` and `total_cost_usd`. Does not establish what the costs map to in subscription terms.
**Legibility-target:** for-author

exec-log-2: `baseline ... False success 1 0.1317938`, `typed ... False success 1 0.4653858`, `skilltool ... False success 3 0.512803`, `safemode-typed ... False success 0 0.0612158`.

**Evidence:** `exec-log-2.txt`

---

## Claim 19: typed row: "The reply uses vocabulary found only in the harness skill: '3 fact-check replicates plus up to 3 critics', '`--range`/`--files`', 'rubric'."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the presence of these strings in the typed run's reply, their presence in the harness SKILL.md, and their absence from the built-in prompt. "Only in the harness skill" is checked against those two texts, not against every possible prompt.
**Legibility-target:** for-author

Typed reply: "A full run means 3 fact-check replicates plus up to 3 critics, all on opus.", "pass `--range`/`--files calc.py`", "an incomplete rubric". The check gives `--range`, `--files`, `rubric` and `replicates` as `builtin: False harness: True`.

**Evidence:** `probes/typed.jsonl` (final assistant text); `~/.claude/skills/code-review/SKILL.md`; `probes/safemode-typed.jsonl`

---

## Claim 20: skilltool row: "Tool use `{"skill": "code-review", "args": "--loop-pass"}`; result `Launching skill: code-review`. The next user message (about 108.9k JSON characters) ..."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:72`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tool input, the tool result and the message size under `json.dumps` of the message object. The figure depends on serialization: the raw line is 106,717 characters and `ensure_ascii=False` gives 106,515. "About 108.9k JSON characters" names the escaped form.
**Legibility-target:** for-author

`"input": {"skill": "code-review", "args": "--loop-pass"}`. Tool result `"content": "Launching skill: code-review"`. exec-log-2: `json(message) len 108949`.

**Evidence:** `exec-log-2.txt`; `probes/skilltool.jsonl`

---

## Claim 21: safemode row: "The model's reply was then blocked by an API safeguard (`[reasoning_extraction]`), so `num_turns` is 0 even though `is_error` is false."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the result event's text and fields. Does not establish why the safeguard fired.
**Legibility-target:** for-author

The result event has `'is_error': False`, `'num_turns': 0`, `'subtype': 'success'`, and `result` "API Error: Opus 5.5's safeguards flagged this message ... Details: `[reasoning_extraction]`". The `task_notification` event has `"status": "failed"`.

**Evidence:** `probes/safemode-typed.jsonl` (task_notification and result events)

---

## Claim 22: "Total probe spend: about $1.17 API-equivalent"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:75`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four headless runs. The TTY probe sent nothing to the model, so it adds no cost.
**Legibility-target:** for-author

`0.1317938 + 0.4653858 + 0.512803 + 0.0612158 = 1.1711984`.

**Evidence:** `exec-log-2.txt`

---

## Claim 23: "Under `--safe-mode` the built-in ran as a forked agent (`parent_tool_use_id: forked-command-code-review`) ... In the typed run, which had no tools, the model wrote fake Bash calls as text and then described a docstring that the probe's `calc.py` never had."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both observations. A minor residue: one of the fake calls is a `Read` call, not a Bash call.
**Legibility-target:** for-author

exec-log-2, safemode user message: `ptu forked-command-code-review`. The `task_started` event has `"subagent_type": "general-purpose"`. The typed assistant text contains `<invoke name="Bash">` blocks (three) and one `<invoke name="Read">`. The reply then shows `"""Return the sum of a and b."""`. `probe.sh` writes `calc.py` as `def add(a, b):\n    return a + b\n` with no docstring.

**Evidence:** `exec-log-2.txt`; `probes/typed.jsonl`; `probes/probe.sh:10-12`

---

## Claim 24: "the 2.1.347 binary contains the strings 'A custom /code-review, such as one in the managed settings folder, replaced Claude Code's own, so the eval can't read its findings. Rename or remove it' and 'a custom /code-review may have replaced it'."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the presence of both strings. "Claude Code expects a custom skill to override the built-in" is the author's reading of them, not a tested behavior.
**Legibility-target:** for-author

`rg -a -o` over `/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe` returns both strings verbatim, each at least once.

**Evidence:** `exec-log-1.txt`

---

## Claim 25: "Finding 4 of the drift audit ... paraphrases 2.1.346 as 'fixed the / menu running a same-name skill instead of the built-in'."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote. Does not establish what the upstream changelog says; the doc states it was not re-read.
**Legibility-target:** for-author

`docs/working/feedback/claude-workflows upstream-drift audit.md:213`: "| 4 | Functional conflict | ... 2.1.346: fixed the / menu running a same-name skill instead of the built-in. |"

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:213`

---

## Claim 26: "**FP-067** (`builtin-name-collision-disguises-missing-skill`, ref 2112dcb): the built-ins `review`/`security-review` once hid the fact that the harness skills were not installed at all, because the names read alike."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP entry and the commit body. Does not establish anything about later recurrences.
**Legibility-target:** for-author

`docs/failure-patterns.md:209`: "- **FP-067** 2026-07-29 symptom:builtin-name-collision-disguises-missing-skill cause:environment-divergence fix:verify-the-artifact ref:2112dcb". Commit 2112dcb's body: "`claude -p` listed only Claude Code built-ins, none of the repo's 25 skills. Two things disguised it: the built-ins `review`/`security-review` read like `code-review`/`security-reviewer`".

**Evidence:** `docs/failure-patterns.md:209`; commit `2112dcb` message

---

## Claim 27: "Grep used: `grep -inE 'code-review|skill tool|built-?in|slash|name clash|shadow|collid|headless' docs/failure-patterns.md`. It also matched FP-049 (mount ordering), FP-075, FP-076 and FP-097 (headless permissions and auth) and a table row about delimiter collisions (`docs/failure-patterns.md:76`); none bears on name resolution."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the full match set of that grep at HEAD (exactly six lines). Does not establish that a wider grep would find nothing relevant.
**Legibility-target:** for-author

The grep returns `:76` (`delimiter-handling` row), `:191` FP-049 `tmpfs-mount-order-shadows-bind-hiding-script`, `:209` FP-067, `:217` FP-075 `headless-session-denied-write...`, `:218` FP-076 `headless-read-confined-to-cwd...`, `:239` FP-097 `bare-headless-mode-ignores-oauth-token`.

**Evidence:** `docs/failure-patterns.md:76`, `:191`, `:209`, `:217-218`, `:239`

---

## Claim 28: "Rename question: not filed, because the brief makes it conditional on the built-in winning."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:101` (also `:24`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's acceptance criterion 4.
**Legibility-target:** for-author

`docs/working/briefs/2026-12-15-which-code-review-runs.md:19`: "If the built-in wins on any path, the doc proposes options (for example, renaming the harness skill ...) as a question for the owner".

**Evidence:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:19`

---

## Claim 29: "No statement in `guides/` or `docs/` (outside `docs/decisions/`) says the built-in wins. The drift audit's assumption A7 ('Harness skill names (e.g. code-review) don't collide with built-in or bundled commands') ..."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the A7 quote and a regex sweep (`built-?in` followed within 60 characters by wins/takes precedence/shadows/overrides) over `guides/` and `docs/`, excluding `docs/decisions/` and `docs/reviews/`. A negative claim over prose is only as strong as the patterns searched; medium confidence for that reason.
**Legibility-target:** for-author

The audit at `:147-148`: " A7 Harness skill names (e.g. code-review) don't collide with built-in or / bundled commands." The quote matches across the line wrap. The sweep's only hits are the brief and the research doc itself. Both mention the case only conditionally ("If the built-in wins ...").

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:147-148`

---

## Claim 30a: "Each review pass of pr-prep's review-fix loop was a run of the Skill tool with `code-review`. In each, the loaded text opened `Base directory for this skill: ...` and contained `# Code Review Orchestrator`, so the passes ran the **harness skill**" (also `:20` "This loop's own review passes went that way and loaded the harness skill")

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`, `:20`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The claim describes the orchestrating session's Skill tool results, which no committed file records (the doc now says so). Does not deny the claim: every committed artifact is in the harness format (Claim 30b). Same as pass-2 row C8.
**Legibility-target:** for-orchestrator-synthesis

(paraphrased — no quote available because the claim covers session tool results that exist in no file in scope.) A session transcript would settle it.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-7`

---

## Claim 30b: "That evidence is the orchestrating session's Skill tool results, which no committed file records; the committed review artifacts are in the harness skill's format (k=1/k=3 fact-check replicates, a red/amber/green rubric with a `Fact-check runs:` line), which the built-in does not produce. The rubric is `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the rubric exists, follows the naming rule, carries `Fact-check runs: 1, 3`, and that the built-in prompt contains no "rubric" or "fact-check". Does not establish which skill produced the artifacts.
**Legibility-target:** for-author

The rubric file exists. Its lines 1-3 are `Commit: acf02de3`, `Fact-check runs: 1, 3`, `# Code Review Rubric`. `~/.claude/skills/code-review/references/rubric.md:9`: "Save this as `docs/reviews/code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`". The branch `research/which-code-review-runs` slugs to `research-which-code-review-runs`. The diff holds an `-i1` k=1 report and `-final-r1/2/3` k=3 replicates. The built-in prompt has `rubric False` and `code-fact-check False` (exec-log-2).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-7`; `~/.claude/skills/code-review/references/rubric.md:9-10`; `exec-log-2.txt`

---

## Claim 31: "**Close A3 ... as 'harness wins on 2.1.347, for the user-level skill against the built-in, with no project-level `code-review` skill or command present'.**" / "A cheap recheck exists: the `skilltool` probe above. It costs about $0.5" / "the `/code-review` description in the init event's `slash_commands` is not exposed"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:113-115`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the closure line carries the verdict's scope from `:13`, the skilltool cost (0.513), and that `slash_commands` is a list of bare names. Does not evaluate the "idea only" health-check proposal.
**Legibility-target:** for-author

The closure line repeats the `:13` scope: user-level skill against the built-in, no project-level skill or command. That addresses pass-2 row C7. Skilltool `total_cost_usd` is `0.512803`. The init event's `slash_commands` entries are strings such as `'code-review'`, with no description field.

**Evidence:** research doc `:13`, `:113-115`; `probes/skilltool.jsonl`

---

## Claim 32: Rubric header lines and row statuses are consistent with the commits

**Location:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `Commit:` (acf02de3, the confirming pass's head), `Fact-check runs: 1, 3`, and the statuses: A1-A7 and C2-C6 `Fixed (f37de4b8)`, C1 `Carried to C8`, and A8, A9, C7-C10 Open. The rubric was not updated in 885297cd, so it still shows the rows that 885297cd addresses as Open. That is expected before the next pass records them.
**Legibility-target:** for-orchestrator-synthesis

Rubric `:1-2`: `Commit: acf02de3`, `Fact-check runs: 1, 3`. Rubric `:7`: "Pass 1 (loop pass, 02f2e135) ... Pass 2 (confirming, acf02de3)". Rows `:29-30` A8/A9 read `🟡 Open`, and rows `:45-48` C7-C10 read `🟢 Open`.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-48`

---

## Claim 33: Commit messages 02f2e135, 68c17114, f37de4b8, acf02de3 and ade71329: "every call path reaches the harness skill"; "7 amber doc findings, 6 advisory"; "address loop pass 1 findings A1-A7, C1-C6"; "status open -> done"; "Fact-check k=3 (0 Incorrect) and security critic; 2 amber doc wording findings (A8, A9) and 4 advisory"

**Location:** `git log main..HEAD` (commits 02f2e135, 68c17114, f37de4b8, acf02de3, ade71329)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts against the rubric, and that the research doc addresses each row f37de4b8 marked Fixed. Residue: f37de4b8's subject names C1, but C1 is `Carried to C8`, not Fixed. The doc reworded the claim rather than adding evidence (pass-2 row C10).
**Legibility-target:** for-author

At 68c17114 the rubric has rows A1-A7 and C1-C6 (7 amber, 6 consider). The doc at HEAD addresses each Fixed row:
- A1: `:79` registry sentence.
- A2: `:109` rubric path.
- A3: `:5` motive "In flight".
- A4: `:11` symlink.
- A5: `:18` 6,912 bytes.
- A6: `:20` workflow-call wording.
- A7: `:93` names `:76` as the delimiter row.
- C2/C3: `:60` weaknesses.
- C4: `:13` scope.
- C5: `:58`.
- C6: `:77`.

The merged pass-2 report `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final.md:9`: "**Summary:** 0 Incorrect, 0 Stale, 2 Mostly accurate, 3 Unverifiable". Pass 2 has A8, A9 and four advisory rows, C7-C10.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:21-48`; `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final.md:9`

---

## Claim 34: Commit 885297cd: "docs(research): address confirming-pass findings A8, A9, C7, C8 — Say which runs used the script before its baseline mode was added, round the message size, keep the verdict's scope in the dev-cycle line, and say where the review passes' skill evidence lives."

**Location:** commit `885297cd`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each of the four rows against the doc at HEAD. A9, C7 and C8 are fully addressed. A8 is addressed for the timing of the `baseline` case but leaves a residue (Claim 15).
**Legibility-target:** for-author

- A9 is addressed: `:72` reads "about 108.9k JSON characters".
- C7 is addressed: `:113` carries the scope.
- C8 is addressed: `:109` says the evidence lives in the session's Skill tool results, which no committed file records.
- A8 is only partly addressed. `:60` now says the `baseline` mode was added after the first three runs, which the mtimes support. But it also says the usage-comment mention was added then. The saved `probe.sh`, last modified before the baseline run, lacks that mention (`# Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed)`). So the quoted line 32 matches no run.

The commit's own "Notes: C9 and C10 left open as advisory" matches the rubric.

**Evidence:** research doc `:32`, `:60`, `:72`, `:109`, `:113`; `probes/probe.sh:2`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 15** (`docs/working/research-2026-12-15-which-code-review-runs.md:60`, `:32`): the usage-comment mention of `baseline` was never in the script that ran. The saved `probe.sh` has the `baseline` case but the usage line reads `(MODE: typed | skilltool | safemode-typed)`. Either say the usage-comment mention was added in this quote only, or quote line 2 as it ran.
- **Claim 34** (commit `885297cd`): claims to address A8. The baseline-timing half is fixed, but the usage-comment residue in Claim 15 remains.

### Unverifiable
- **Claim 11** (`:20`): "An agent cannot type a slash command. It invokes the Skill tool". No artifact records a pr-prep agent's handling; only a session observation would settle it. The row's conclusion holds either way, since (a) and (b) both resolve to the harness.
- **Claim 14** (`:28`): "Nothing was written into `~/.claude/` by hand". A session claim with no file record (rubric C9).
- **Claim 30a** (`:109`, `:20`): that each review pass loaded the harness skill. The evidence is session Skill tool results, which are not committed (rubric C8). The doc now states this itself.

---

## Goal-Alignment Note

The PR's goal is to establish, on 2.1.347, which `code-review` each call path reaches, and to close triage item A3 without an owner question. The load-bearing evidence holds up on re-derivation from the saved probe outputs: the skilltool base directory and text, the +37,854-token delta, the safe-mode control expanding to a 6,912-byte built-in prompt, the single registry entry, and the TTY menu showing the harness description. No Incorrect or Stale verdicts. The verdict's scope (user-level skill vs built-in, no project-level skill or command) is stated at `:13` and carried into the A3 closure at `:113`. The open items are wording-level: the probe-script provenance residue in Claim 15, and three session-only claims that files cannot settle. None changes the verdict or the decision to ask the owner nothing.
