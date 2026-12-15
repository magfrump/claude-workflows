Commit: 885297cd

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-which-code-review-runs (branch research/which-code-review-runs)
**Scope:** `git diff main...HEAD` (merge-base 456a58f6): `docs/working/research-2026-12-15-which-code-review-runs.md`, the Status line of `docs/working/briefs/2026-12-15-which-code-review-runs.md`, commit messages `git log main..HEAD` (6 commits), and the header lines and row statuses of `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`. Confirming pass 3, replicate r1 of k=3.
**Checked:** 2026-12-15T01:50:15Z (2026-12-14 local)
**Total claims checked:** 36
**Summary:** 32 verified, 2 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The closest logged class is "a specific measured value quoted from a checked-in artifact set that does not contain it" (entries first seen 2026-08-18 and 2026-09-12). Every measured value in this doc was recomputed from the saved probe outputs; none matches that pattern.

Execution provenance (applies to every `executed` claim below): cwd `/workspace/.worktrees/wt-2026-12-15-which-code-review-runs`, run 2026-12-15T01:50:15Z (±5 min), all exit 0 unless stated. Captured output lives in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/review3/code-fact-check-report-2026-12-14-which-code-review-runs-final2-r1/` (abbreviated `$R/` below): `probe-analysis.txt` (python3 -I parse of the four `probes/*.jsonl`), `script-diff.txt` (`diff` of the doc's quoted script vs `probes/probe.sh`, exit 1 = one hunk), `probes-ls.txt` (`ls -la --time-style=full-iso probes/`), `wc.txt` (`wc -c ~/.claude/skills/code-review/SKILL.md`), `claude-help.txt` (`timeout 30 claude --help`), `doc-script.sh` (the script extracted from the doc). `probes/` = `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/probes/`. No `claude -p` or session was started.

---

## Claim 1: "Status: done"

**Location:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the diff changes only line 1 from `Status: open` to `Status: done` (commit acf02de3); does not establish that every deliverable the brief lists is complete.
**Legibility-target:** for-author

`git diff main...HEAD -- docs/working/briefs/` shows exactly `-Status: open` / `+Status: done`, and `git show --stat acf02de3` reports `1 file changed, 1 insertion(+), 1 deletion(-)`.

**Evidence:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`, commit acf02de3

---

## Claim 2: "Branch: research/which-code-review-runs, from 456a58f6" / "Motive: ... triage ... item A3 (drift audit finding 4)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:4-5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge-base and that triage item A3 concerns this question and cites the drift audit; does not establish the roadmap placement wording ("In flight") against `docs/roadmap.md`.
**Legibility-target:** for-author

`git merge-base main HEAD` prints `456a58f6...`. `docs/working/triage-2026-12-14-duet-audits.md:56` reads "**A3 · Does the harness `code-review` or the built-in `/code-review` win?** ([D4], collision-related). 2.1.346 changed which one the `/` menu runs." The drift audit's table row 4 is at `docs/working/feedback/claude-workflows upstream-drift audit.md:213`.

**Evidence:** `docs/working/triage-2026-12-14-duet-audits.md:56`, `docs/working/feedback/claude-workflows upstream-drift audit.md:213`

---

## Claim 3: "`~/.claude/skills` is a symlink to the root-owned `/opt/claude-workflows/skills/`"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the symlink target and the target directory's ownership today; does not establish ownership of every file beneath it.
**Legibility-target:** for-author

`ls -ld` output: `lrwxrwxrwx 1 node node 28 Dec 14 14:53 /home/node/.claude/skills -> /opt/claude-workflows/skills` and `dr-xr-xr-x 1 root root 4096 Dec 10 14:55 /opt/claude-workflows/skills`.

**Evidence:** command `ls -ld ~/.claude/skills /opt/claude-workflows/skills; readlink -f ~/.claude/skills` (output quoted above; inline, not captured to file)

---

## Claim 4: "Claude Code's built-in `/code-review` does exist in this version ... Its own registry shows only one `code-review`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four saved init events (each lists `code-review` once in `slash_commands` and once in `skills`) and the safe-mode expansion to a non-harness prompt; does not establish registry behavior on other versions or with a project-level skill present.
**Legibility-target:** for-author

`$R/probe-analysis.txt`: each of baseline, typed, skilltool, safemode-typed prints `slash code-review count 1 skills code-review count 1`; the safemode-typed expanded message starts "`high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings`".

**Evidence:** `$R/probe-analysis.txt`, `probes/*.jsonl`

---

## Claim 5: "This repo has no `.claude/skills/` or `.claude/commands/` today ... (constraint H1: a gate's logic runs from a copy the change cannot edit)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers absence of a `.claude/` directory in the worktree and in `main`'s tree, and that the H1 gloss matches `docs/constraints.md` on main; does not establish what a project-level skill would do (the doc itself says this was not probed).
**Legibility-target:** for-author

`ls -la .claude` → `ls: cannot access '.claude': No such file or directory`; `git ls-tree -r --name-only main | rg '^\.claude/'` prints nothing. `git show main:docs/constraints.md` line 3: "H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit (the root-owned image payload or the host)".

**Evidence:** `docs/constraints.md:3` (main)

---

## Claim 6: "(a) ... The tool's loaded text opens `Base directory for this skill: /home/node/.claude/skills/code-review` and contains `# Code Review Orchestrator`. It does not contain `REVIEW.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skilltool run's loaded user message; does not establish the Skill tool's resolution on other versions.
**Legibility-target:** for-author

`$R/probe-analysis.txt`: "starts 'Base directory for this skill: /home/node/.claude/skills/code-review\n\n' Orchestrator True REVIEW.md False". `~/.claude/skills/code-review/SKILL.md:41` is `# Code Review Orchestrator`.

**Evidence:** `$R/probe-analysis.txt`, `probes/skilltool.jsonl` (line 5), `~/.claude/skills/code-review/SKILL.md:41`

---

## Claim 7: "Typing `/code-review` adds 37,854 input tokens over a baseline prompt. That matches the 106,292-byte harness SKILL.md (2.81 bytes per token). The built-in's prompt is 6,912 bytes, about 2.5k tokens."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:18` (also `:70-71`)
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and each input figure; does not establish that the 2.81 ratio is a calibrated tokenizer constant (it is derived from this same delta, so "matches" is a consistency observation, not an independent test).
**Legibility-target:** for-author

`$R/probe-analysis.txt`: baseline `cache_creation 16447`, typed `cache_creation 54301`, "delta 37854 ratio 2.807946320071855 builtin tokens est 2461.585519135965", "builtin bytes 6912". `$R/wc.txt`: `106292 /home/node/.claude/skills/code-review/SKILL.md`.

**Evidence:** `$R/probe-analysis.txt`, `$R/wc.txt`

---

## Claim 8: "(b') Typing `/code-rev` in the TUI lists one `/code-review` entry, and its description is the harness skill's"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved screen capture `probes/tty.raw.after`; does not establish what pressing Enter would have run (not tested, by design).
**Legibility-target:** for-author

ANSI-stripped `probes/tty.raw.after` shows `❯ /code-review                               3 free /ultrareview · Orchestrate a full code review: code-fact-check, then security, performance, API-consistency and diff-selected critics in` and no second `/code-review` row (the line recurs only as a redraw of the same selected row). The harness `description:` begins "Orchestrate a full code review: code-fact-check, then security, performance, API-consistency" (`~/.claude/skills/code-review/SKILL.md:3-4`).

**Evidence:** `probes/tty.raw.after`, `probes/tty_probe.py`, `~/.claude/skills/code-review/SKILL.md:3-4`

---

## Claim 9: "`pr-prep.md` (lines 181 and 259) tells an agent to run `/code-review --loop-pass`; `review-fix-loop.md` defers to the code-review skill and names no call of its own."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line numbers and wording; does not establish (and the doc does not claim from files) that an agent's call goes through the Skill tool — that is an inference, see Claim 33.
**Legibility-target:** for-author

`workflows/pr-prep.md:181`: "- **Code review** (`/code-review --loop-pass`) — multi-critic structural review"; `workflows/pr-prep.md:259`: "1. **Diff only the fixes.** Run `/code-review --loop-pass --range <sha>..HEAD`". `workflows/review-fix-loop.md:8`: "The code-review skill owns the tier definitions ..., the override-log format and verdicts ..., and `--loop-pass`." No `/code-review` invocation occurs in review-fix-loop.md (paraphrased — no quote available because the claim covers absence: `rg -n '/code-review' workflows/review-fix-loop.md` returns only skill links, no command).

**Evidence:** `workflows/pr-prep.md:181`, `workflows/pr-prep.md:259`, `workflows/review-fix-loop.md:8`

---

## Claim 10: "Control: under `--safe-mode`, which turns off user skills, the same typed `/code-review` expands to the built-in prompt. That prompt begins `high effort → 4 inline angles ...`, contains `REVIEW.md`, and has neither `# Code Review Orchestrator` nor `code-fact-check`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the safemode-typed expansion and the `--help` description of `--safe-mode`; does not establish the built-in's behavior outside safe mode.
**Legibility-target:** for-author

`$R/probe-analysis.txt`: "start '`high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings`\n\nY' {'REVIEW.md': True, 'git diff origin/HEAD...HEAD': True, '# Code Review Orchestrator': False, 'code-fact-check': False, ...}". `$R/claude-help.txt:217-221`: "--safe-mode  Start with all customizations (CLAUDE.md, skills, installed plugins, hooks, MCP servers, custom commands and agents, ...) disabled". Init lists 21 skills vs 61.

**Evidence:** `$R/probe-analysis.txt`, `$R/claude-help.txt:217-221`, `probes/safemode-typed.jsonl`

---

## Claim 11a: "Every live call ran from a fresh `mktemp -d` directory, entered with `cd` in the same script, which aborts if either step fails ... `timeout 300` with `--no-session-persistence --strict-mcp-config --max-budget-usd 1` ... None passes `--bare` ... `--tools \"\"` for the typed and baseline runs, `--tools \"Skill\"` for the Skill-tool run ... The temp dirs were removed afterwards."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved `probes/probe.sh`, the init events' tool lists, and absence of the four temp dirs recorded in `probes/*.exit`; does not establish that no other copy of the script was used.
**Legibility-target:** for-author

`probes/probe.sh:5-6`: `T=$(mktemp -d) || exit 1` / `cd "$T" || exit 1`; `:13-14`: `common=(-p --output-format stream-json --verbose --no-session-persistence` / `--strict-mcp-config --max-budget-usd 1)`; `:23`: `... | timeout 300 claude "${args[@]}" ...`. Init `tools` were `[]` for baseline/typed and `['Skill']` for skilltool. `ls -d /tmp/tmp.LC1YDRVk0e /tmp/tmp.0tL9HOXwPu /tmp/tmp.fmg0ZZnDkk /tmp/tmp.6JoUKH9Bvf` → four "No such file or directory".

**Evidence:** `probes/probe.sh:5-23`, `probes/*.exit`, `$R/probe-analysis.txt`

---

## Claim 11b: "Nothing was written into `~/.claude/` by hand."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond noting the claim concerns session actions; does not establish either way whether files under `~/.claude/` were edited manually.
**Legibility-target:** for-orchestrator-synthesis

(paraphrased — no quote available because the claim is about actions in the orchestrating session, which no file records.) Already carried as rubric C9. Would need the session transcript.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md` (row C9)

---

## Claim 12: "The prompt goes in on stdin ... because `--tools` is variadic and would take a following argument as a tool name."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that `--help` declares `--tools <tools...>` (variadic); does not establish by execution that a trailing positional prompt would be swallowed (no `claude -p` was run).
**Legibility-target:** for-author

`$R/claude-help.txt:260`: `--tools <tools...>                    Built-in tools to make available: "" for`.

**Evidence:** `$R/claude-help.txt:260-262`

---

## Claim 13a: "The script is quoted as it ran, except that the `baseline` mode ... [was] added after the typed, safemode-typed and skilltool runs; the executable lines those three runs used are otherwise identical."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the saved script's executable lines equal the quoted ones and that `probe.sh` was last modified after the first three runs ended and before baseline started; does not establish the content of the earlier, overwritten version (only mtimes bear on it).
**Legibility-target:** for-author

`$R/script-diff.txt` shows the only difference is line 2 (the comment). `$R/probes-ls.txt`: `typed.exit 17:27:52.31`, `safemode-typed.exit 17:28:23.77`, `skilltool.exit 17:28:27.96`, `probe.sh 17:28:44.98`, `baseline.stderr 17:28:45.03`. Order is consistent with the claim.

**Evidence:** `$R/script-diff.txt`, `$R/probes-ls.txt`, `docs/working/research-2026-12-15-which-code-review-runs.md:30-56`

---

## Claim 13b: "... the `baseline` mode and its mention in the usage comment were added after the typed, safemode-typed and skilltool runs"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60` (quoted comment at `:32`)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the usage-comment line only; does not affect any executable line.
**Legibility-target:** for-author

The saved script that the baseline run used never carried the usage-comment mention. `$R/script-diff.txt`:

```
< # Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed | baseline)
---
> # Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed)
```

So the quoted line 32 matches no version that ran; the `| baseline` comment text was added to the doc's copy only. Precise version: "the `baseline` mode was added after those three runs, and the usage comment's `| baseline` was added to this copy afterwards." Comment-only; no reader acting on the script is misled about behavior.

**Evidence:** `$R/script-diff.txt`, `probes/probe.sh:2`, `docs/working/research-2026-12-15-which-code-review-runs.md:32`

---

## Claim 14: "OUTDIR must be an absolute path, because the script changes directory before it writes; and the script does not remove its temp dir ..., and it creates the dir before checking the mode."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three stated weaknesses in `probes/probe.sh`; does not claim these are the only weaknesses.
**Legibility-target:** for-author

`probes/probe.sh:5-8` runs `mktemp -d`, `cd "$T"`, `cd repo` before `:23` writes `> "$OUT/$MODE.jsonl"` (relative OUT resolves inside the temp repo); no `rm` appears anywhere in the script; the `case` with `*) echo "bad mode"; exit 2` is at `:15-22`, after `mktemp` at `:5`.

**Evidence:** `probes/probe.sh:1-25`

---

## Claim 15: "`claude --version` inside the container: `2.1.347 (Claude Code)`. Each run's `system/init` event also reports `claude_code_version: 2.1.347`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's binary and the four saved init events; does not establish the version at a later auto-update.
**Legibility-target:** for-author

`timeout 20 claude --version` → `2.1.347 (Claude Code)`; `$R/probe-analysis.txt` prints `version 2.1.347` for all four runs.

**Evidence:** `$R/probe-analysis.txt`

---

## Claim 16: "The interactive menu probe used Python's `pty` module. It started `claude --strict-mcp-config` ..., typed `/code-rev` without pressing Enter ..., saved the screen, then killed the process by its PID."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `probes/tty_probe.py`; does not establish which cwd it was given ("in this worktree" is an argv value not recorded).
**Legibility-target:** for-author

`probes/tty_probe.py`: `pid, fd = pty.fork()`, `os.execvp("claude", ["claude", "--strict-mcp-config"])`, `for ch in "/code-rev": os.write(fd, ch.encode())` (no `\r`), `os.kill(pid, signal.SIGKILL)`.

**Evidence:** `probes/tty_probe.py:1-27`

---

## Claim 17: Evidence table envelopes, slash_commands, cache tokens and costs (baseline false/success/1, 16,447, 0.132; typed false/success/1, 54,301, 0.465; skilltool false/success/3, 0.513; safemode-typed false/success/0, 21 vs 61 skills, 0.061)

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:70-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every numeric and envelope cell; does not cover the "about 108.9k" cell (Claim 19).
**Legibility-target:** for-author

`$R/probe-analysis.txt` lines 1-4, e.g. "safemode-typed ... is_error False subtype success num_turns 0 cost 0.061215799999999994 ... skills 21" and "baseline ... num_turns 1 cost 0.1317938 cache_creation 16447 skills 61". Baseline `result` is `'OK'`.

**Evidence:** `$R/probe-analysis.txt`

---

## Claim 18: "The reply uses vocabulary found only in the harness skill: \"3 fact-check replicates plus up to 3 critics\", \"`--range`/`--files`\", \"rubric\"."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers presence of the three strings in the typed reply and their absence from the built-in prompt; "only in the harness skill" is verified against the two candidates (harness, built-in), not against the model's general vocabulary.
**Legibility-target:** for-author

`$R/probe-analysis.txt`: "typed vocab {'3 fact-check replicates plus up to 3 critics': True, '`--range`/`--files': True, 'rubric': True ...}" and built-in "'rubric': False, '--range': False". `~/.claude/skills/code-review/SKILL.md:106`: "- **Commit range:** `--range abc123..def456`".

**Evidence:** `$R/probe-analysis.txt`, `~/.claude/skills/code-review/SKILL.md:106`, `:257`

---

## Claim 19: "The next user message (about 108.9k JSON characters)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:72`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size of the skilltool run's 5th JSONL event under several serializations; does not bear on the verdict.
**Legibility-target:** for-author

The figure holds only under ASCII-escaped re-serialization. As saved on disk, that JSONL line is 106,717 characters (107,608 bytes); Python `json.dumps` of `message` gives 108,949 with default `ensure_ascii=True` but 106,515 with `ensure_ascii=False` (`$R/probe-analysis.txt`: "skilltool msg json.dumps(message) 108949 content 108920 raw line chars 106717"). Precise version: "about 107k characters as saved (108.9k with non-ASCII escaped)", or just "about 105k characters of skill text" (the text field is 104,976 chars). Immaterial to the conclusion; this is the residue of A9.

**Evidence:** `$R/probe-analysis.txt`, `probes/skilltool.jsonl` (line 5)

---

## Claim 20: "The expanded user message is the built-in prompt (contains `REVIEW.md`, `git diff origin/HEAD...HEAD`). The model's reply was then blocked by an API safeguard (`[reasoning_extraction]`), so `num_turns` is 0 even though `is_error` is false."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved safemode-typed result; does not establish why the safeguard fired.
**Legibility-target:** for-author

`$R/probe-analysis.txt`: result text ends "Details: `[reasoning_extraction]`"; envelope `is_error False ... num_turns 0`; built-in flags `'REVIEW.md': True, 'git diff origin/HEAD...HEAD': True`.

**Evidence:** `$R/probe-analysis.txt`, `probes/safemode-typed.jsonl`

---

## Claim 21: "Total probe spend: about $1.17 API-equivalent"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:75`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four headless runs' `total_cost_usd`; the TTY probe sent nothing to the model (Claim 16).
**Legibility-target:** for-author

`$R/probe-analysis.txt`: "total cost 1.1711984".

**Evidence:** `$R/probe-analysis.txt`

---

## Claim 22: "Under `--safe-mode` the built-in ran as a forked agent (`parent_tool_use_id: forked-command-code-review`) ... In the typed run, which had no tools, the model wrote fake Bash calls as text and then described a docstring that the probe's `calc.py` never had."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two side observations; does not assess them further.
**Legibility-target:** for-author

`$R/probe-analysis.txt`: "builtin ... ptu forked-command-code-review"; the safemode `task_started` event has `"subagent_type": "general-purpose"`. Typed: "typed fake bash True" (assistant text holds `<invoke name="Bash">`), and the reply quotes `"""Return the sum of a and b."""`, while `probes/probe.sh:10` writes `printf 'def add(a, b):\n    return a + b\n'` (no docstring).

**Evidence:** `$R/probe-analysis.txt`, `probes/probe.sh:10`, `probes/typed.jsonl`

---

## Claim 23: "In none of these runs does `slash_commands` or `skills` list `code-review` twice ... The other built-in review commands, `ultrareview` and `security-review`, are separate entries present in every run. Under `--safe-mode` the built-in `code-review` takes its own entry."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four init events; "resolved when the registry is built" is an interpretation of the single entry, not separately tested.
**Legibility-target:** for-author

`$R/probe-analysis.txt` shows `ultrareview True security-review True` and code-review count 1 for all four runs; safe-mode `slash_commands` review entries are `['code-review', 'ultrareview', 'security-review']`.

**Evidence:** `$R/probe-analysis.txt`

---

## Claim 24: Binary strings "A custom /code-review, such as one in the managed settings folder, replaced Claude Code's own, so the eval can't read its findings. Rename or remove it" and "a custom /code-review may have replaced it"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the strings' presence in the installed 2.1.347 binary; does not establish under which code path they are shown.
**Legibility-target:** for-author

`timeout 120 rg -a -o "<first string>" .../claude-code/bin/claude.exe` printed the string verbatim; `rg -a -o -c "a custom /code-review may have replaced it"` → `1`.

**Evidence:** `/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe` (inline output)

---

## Claim 25: "Finding 4 of the drift audit ... paraphrases 2.1.346 as \"fixed the / menu running a same-name skill instead of the built-in\"."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotation from the audit file; does not establish the upstream changelog text (the doc states it was not re-read).
**Legibility-target:** for-author

`docs/working/feedback/claude-workflows upstream-drift audit.md:213`: "| 4 | Functional conflict | ... 2.1.346: fixed the / menu running a same-name skill instead of the built-in. | `skills/code-review`, called by `pr-prep` (A7) |".

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:213`

---

## Claim 26: "FP-067 (`builtin-name-collision-disguises-missing-skill`, ref 2112dcb): the built-ins `review`/`security-review` once hid the fact that the harness skills were not installed at all"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP entry and the commit message it cites.
**Legibility-target:** for-author

`docs/failure-patterns.md:209`: "- **FP-067** 2026-07-29 symptom:builtin-name-collision-disguises-missing-skill cause:environment-divergence fix:verify-the-artifact ref:2112dcb". Commit 2112dcb body: "`claude -p` listed only Claude Code built-ins, none of the repo's 25 skills. Two things disguised it: the built-ins `review`/`security-review` read like `code-review`/`security-reviewer`".

**Evidence:** `docs/failure-patterns.md:209`, commit 2112dcb

---

## Claim 27: "Grep used: ... It also matched FP-049 (mount ordering), FP-075, FP-076 and FP-097 (headless permissions and auth) and a table row about delimiter collisions (`docs/failure-patterns.md:76`)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the full match set of the stated grep (lines 76, 191, 209, 217, 218, 239).
**Legibility-target:** for-author

Running the doc's exact grep returned `76:| 4 | \`delimiter-handling\` | a delimiter collided...`, `191:- **FP-049** ... tmpfs-mount-order-shadows-bind-hiding-script`, `209: FP-067`, `217: FP-075 ... headless-session-denied-write`, `218: FP-076 ... headless-read-confined-to-cwd`, `239: FP-097 ... bare-headless-mode-ignores-oauth-token`. No other matches.

**Evidence:** `docs/failure-patterns.md:76`, `:191`, `:209`, `:217-218`, `:239`

---

## Claim 28: "No statement in `guides/` or `docs/` (outside `docs/decisions/`) says the built-in wins. The drift audit's assumption A7 (\"Harness skill names (e.g. code-review) don't collide with built-in or bundled commands\")"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the A7 quote and a keyword grep for "built-in ... wins" phrasings; an absence claim over free prose is only as strong as the grep's phrasings.
**Legibility-target:** for-author

`docs/working/feedback/claude-workflows upstream-drift audit.md:147-148`: " A7 Harness skill names (e.g. code-review) don't collide with built-in or / bundled commands." `rg -i 'built-?in (/code-review|code-review).*win|built-in wins' guides docs` (excluding decisions/reviews) matched only this research doc and the brief's conditional "If the built-in wins anywhere".

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:147-148`, `docs/working/briefs/2026-12-15-which-code-review-runs.md:12`

---

## Claim 29a: "Each review pass ... was a run of the Skill tool with `code-review`. In each, the loaded text opened `Base directory for this skill: ...` and contained `# Code Review Orchestrator`"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109` (and `:20` last sentence)
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing about the passes' Skill tool results; the doc now says so itself ("which no committed file records"). Judged as stated, per brief.
**Legibility-target:** for-orchestrator-synthesis

(paraphrased — no quote available because the evidence is the orchestrating session's tool results, absent from every file.) Rubric row C8 already carries this. Needs the session transcript.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md` (row C8)

---

## Claim 29b: "the committed review artifacts are in the harness skill's format (k=1/k=3 fact-check replicates, a red/amber/green rubric with a `Fact-check runs:` line), which the built-in does not produce. The rubric is `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the artifacts' format, the rubric path's existence and conformance to the naming rule, and that the built-in prompt asks for no rubric; does not prove which skill produced them.
**Legibility-target:** for-author

Rubric lines 1-2: `Commit: acf02de3` / `Fact-check runs: 1, 3`; files `...-i1.md` and `...-final-r1/r2/r3.md` exist. `~/.claude/skills/code-review/references/rubric.md:9-11`: "Save this as `docs/reviews/code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md` ... where `<branch-slug>` is the branch name with `/` replaced by `-`" — `research/which-code-review-runs` → `research-which-code-review-runs`. Built-in prompt contains no "rubric" (`$R/probe-analysis.txt`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-2`, `~/.claude/skills/code-review/references/rubric.md:9-11`

---

## Claim 30: "Close A3 ... as \"harness wins on 2.1.347, for the user-level skill against the built-in, with no project-level `code-review` skill or command present\"."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the verdict's scope paragraph at `:13`.
**Legibility-target:** for-author

`:13` says "it covers the user-level skill against the built-in, from a directory with no project-level `.claude/skills/code-review` or `.claude/commands/code-review.md`", matching the `:113` wording.

**Evidence:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`, `:113`

---

## Claim 31: "the `skilltool` probe above. It costs about $0.5" / "the `/code-review` description in the init event's `slash_commands` is not exposed"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:114-115`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved skilltool cost and that `slash_commands` is a list of bare names; does not establish cost on a future version.
**Legibility-target:** for-author

`$R/probe-analysis.txt`: skilltool "cost 0.512803"; `init['slash_commands'].count('code-review')` works on plain strings (list of names, no descriptions).

**Evidence:** `$R/probe-analysis.txt`

---

## Claim 32: Commit 68c17114: "Fact-check k=1 and security critic; 7 amber doc findings, 6 advisory."

**Location:** commit 68c17114
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric as committed in 68c17114 (and the A1-A7 / C1-C6 rows that survive at HEAD).
**Legibility-target:** for-author

`git show 68c17114:docs/reviews/code-review-rubric-...md` header: "`Fact-check runs: 1`" and "**Status: 🟡 CONDITIONAL PASS** — 7 amber item(s)"; HEAD rubric lists A1-A7 and C1-C6 from pass 1.

**Evidence:** commit 68c17114, `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`

---

## Claim 33: Commit f37de4b8: "address loop pass 1 findings A1-A7, C1-C6"

**Location:** commit f37de4b8
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each row has a matching textual change in f37de4b8's word diff; C1 was answered by rewording, not new evidence (rubric C10 already records that), so this does not establish C1's underlying claim (see Claim 29a).
**Legibility-target:** for-author

Word diff of f37de4b8: A1 "`[-sits next to it in the registry as-]{+review commands,+}`"; A2 rubric path `[-...2026-12-15-which-code-review-runs.md-]{+...2026-12-14-research-which-code-review-runs.md+}`; A3 `{+(In flight since this brief),+}`; A4 `{+`~/.claude/skills` is a symlink+}`; A5 `[-7,147-]{+6,912+}`; A6 `{+`pr-prep.md` (lines 181 and 259) tells+}`; A7 `{+delimiter collisions (`docs/failure-patterns.md:76`)+}`; C1 `[-The-]{+In each, the+}`; C2/C3 the reuse-weakness sentence; C4 the "Scope of that verdict" paragraph; C5 the `--tools ""` sentence; C6 the "Two side observations" paragraph.

**Evidence:** `git show f37de4b8 --word-diff=plain`

---

## Claim 34: Commit ade71329: "Fact-check k=3 (0 Incorrect) and security critic; 2 amber doc wording findings (A8, A9) and 4 advisory." / "performance and API-consistency critics gated off"

**Location:** commit ade71329
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the merged report's summary line and the rubric rows added in ade71329.
**Legibility-target:** for-author

`docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final.md:9`: "**Summary:** 0 Incorrect, 0 Stale, 2 Mostly accurate, 3 Unverifiable; the rest Verified". Rubric adds A8, A9 (amber) and C7-C10 (four advisory); "⏭️ Skipped Core Critics" lists performance-reviewer and api-consistency-reviewer.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final.md:9`, rubric rows A8-A9, C7-C10

---

## Claim 35: Commit 885297cd: "address confirming-pass findings A8, A9, C7, C8 ... Notes: C9 and C10 left open as advisory"

**Location:** commit 885297cd
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each of A8, A9, C7, C8 has a matching change; does not establish that A8's fix is exact (residue in Claim 13b) or that A9's rounding settles the serialization issue (residue in Claim 19).
**Legibility-target:** for-author

885297cd diff: A8 → `+The script is quoted as it ran, except that the \`baseline\` mode ...`; A9 → `(108,918 JSON characters)` → `(about 108.9k JSON characters)`; C7 → `+... "harness wins on 2.1.347, for the user-level skill against the built-in, with no project-level ..."`; C8 → `+That evidence is the orchestrating session's Skill tool results, which no committed file records`. The diff touches only the research doc (4 insertions, 4 deletions).

**Evidence:** `git show 885297cd`

---

## Claim 36: Rubric header and row statuses consistent with the commits

**Location:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-4`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `Commit: acf02de3`, `Fact-check runs: 1, 3`, the 🟡 status with "2 amber", and A1-A7/C2-C6 "Fixed (f37de4b8)" as a snapshot of pass 2; does not establish the post-885297cd state: A8, A9, C7, C8 still read "Open" because 885297cd did not touch the rubric, and this pass's rubric update is pending.
**Legibility-target:** for-orchestrator-synthesis

Header: "Commit: acf02de3 / Fact-check runs: 1, 3 / ... **Status: 🟡 CONDITIONAL PASS** — 2 amber item(s)". Pass 2 reviewed at acf02de3 (the tip when ade71329 was written), and A1-A7 changes are all in f37de4b8 (Claim 33). Row A8: "| 🟡 Open |"; 885297cd's stat: "docs/working/research-2026-12-15-which-code-review-runs.md | 8 ++++----" only.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-4`, rows A1-A9, C1-C10; commits f37de4b8, ade71329, 885297cd

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 13b** (`docs/working/research-2026-12-15-which-code-review-runs.md:60`, `:32`): the usage comment's `| baseline` never appeared in any script that ran (saved `probe.sh:2` lacks it); say it was added to the doc's copy only. Comment-only.
- **Claim 19** (`docs/working/research-2026-12-15-which-code-review-runs.md:72`): "about 108.9k JSON characters" holds only with non-ASCII escaped; on disk the event is 106.7k chars (message 106.5k). Immaterial.

### Unverifiable
- **Claim 11b** (`docs/working/research-2026-12-15-which-code-review-runs.md:28`): "Nothing was written into `~/.claude/` by hand" needs the session transcript (rubric C9).
- **Claim 29a** (`docs/working/research-2026-12-15-which-code-review-runs.md:109`, `:20`): that each review pass loaded the harness skill rests on session tool results no file records (rubric C8); the doc now says so.

## Goal-Alignment Note

The PR's goal is to establish, on Claude Code 2.1.347, which `code-review` each call path reaches. Every load-bearing observable for the verdict (path (a) base directory and orchestrator heading, path (b) +37,854-token delta vs a 6,912-byte built-in, path (b') single menu entry with harness description, the safe-mode control's built-in expansion, single registry entry) was recomputed from the saved probe outputs and matches the doc exactly. The two Mostly-accurate items are wording residues of A8/A9 that do not touch the verdict; the two Unverifiable items concern the orchestrating session, are already tracked as C8/C9, and are now honestly scoped in the doc. Path (c) rests on an inference (an agent calls the Skill tool), stated as such. Nothing found weakens the verdict or its stated scope. The rubric still marks A8, A9, C7, C8 Open at HEAD; that update falls to this pass's rubric.
