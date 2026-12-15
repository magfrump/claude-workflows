Commit: acf02de3

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-which-code-review-runs`)
**Scope:** `git diff main...HEAD` on research/which-code-review-runs (HEAD acf02de3): `docs/working/research-2026-12-15-which-code-review-runs.md`, the Status line of `docs/working/briefs/2026-12-15-which-code-review-runs.md`, the header lines of the pass-1 rubric, and the four branch commit messages. Final confirming pass, replicate 2 of k=3.
**Checked:** 2026-12-14 (executed checks at 2026-12-15T01:43Z)
**Total claims checked:** 34
**Summary:** 30 verified, 2 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Counting note: 32 numbered claims, two of them split (11a/11b, 26a/26b), give 34 verdicted atoms.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim here matches a logged pattern (the logged entries are miscounted test tallies and fabricated symbols; none concerns skill registries, probe outputs or binary strings).

Execution logs for this report (scratch, not committed): `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/review2/code-fact-check-report-2026-12-14-which-code-review-runs-final-r2/exec.log` and `.../probes-parse.log` in the same directory. Every executed command ran with cwd `/workspace/.worktrees/wt-2026-12-15-which-code-review-runs` (the probe parser with cwd `.../probes`), exit 0 unless stated, at 2026-12-15T01:43Z. Probe artifacts read: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/probes/` (below: `probes/`).

---

## Claim 1: "Branch: research/which-code-review-runs, from 456a58f6"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:4`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch's merge base with main; does not establish anything about later merges of main into the branch (none present).
**Legibility-target:** for-author

`git merge-base main HEAD` printed `456a58f6`, and `git log --format=%h -1 02f2e135^` (parent of the branch's first commit) printed `456a58f6`.

**Evidence:** `git merge-base main HEAD` (cwd worktree, exit 0, 2026-12-15T01:4xZ); output recorded in this claim (paraphrased — no quote available because the output is a single hash, reproduced above).

---

## Claim 2: "Motive: roadmap item filed under Now (In flight since this brief), triage ... item A3 (drift audit finding 4)."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the roadmap item's current section, its link to triage A3 and A3's link to drift finding 4; does not establish when the item moved sections.
**Legibility-target:** for-author

`docs/roadmap.md:46` is `## In flight`, and `docs/roadmap.md:48` holds "**Agent: which `code-review` runs, the harness skill or the built-in?** (filed 2026-12-14, triage A3)". `docs/working/triage-2026-12-14-duet-audits.md:56` is "**A3 · Does the harness `code-review` or the built-in `/code-review` win?** ([D4], collision-related)". The brief's motive (`docs/working/briefs/2026-12-15-which-code-review-runs.md:12`) calls it a "Roadmap Now item", which matches "filed under Now".

**Evidence:** `docs/roadmap.md:46-48`, `docs/working/triage-2026-12-14-duet-audits.md:56`, `docs/working/briefs/2026-12-15-which-code-review-runs.md:12`

---

## Claim 3: "`~/.claude/skills` is a symlink to the root-owned `/opt/claude-workflows/skills/`"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the link and the target directory's owner at check time; does not establish ownership of files inside it.
**Legibility-target:** for-author

`ls -ld` showed `lrwxrwxrwx 1 node node 28 Dec 14 14:53 /home/node/.claude/skills -> /opt/claude-workflows/skills` and `dr-xr-xr-x 1 root root 4096 Dec 10 14:55 /opt/claude-workflows/skills`; `readlink` gives `/opt/claude-workflows/skills` (exec.log).

**Evidence:** `exec.log` (readlink line); `ls -ld ~/.claude/skills /opt/claude-workflows/skills` (cwd worktree, exit 0, 2026-12-15T01:4xZ)

---

## Claim 4: "Its own registry shows only one `code-review`." / "In none of these runs does `slash_commands` or `skills` list `code-review` twice."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`, `:79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the init events of the four saved runs; does not establish registry contents in a directory that carries a project-level skill or command (the doc's own scope paragraph says so).
**Legibility-target:** for-author

Parsing each run's `system/init` event gave `cr 1` in both lists for all four runs, e.g. `baseline version 2.1.347 slash 98 cr 1 skills 61 cr 1` and `safemode-typed version 2.1.347 slash 57 cr 1 skills 21 cr 1` (`probes-parse.log`).

**Evidence:** `probes/{baseline,typed,skilltool,safemode-typed}.jsonl`, `probes-parse.log`

---

## Claim 5: Scope paragraph: no project-level skill/command was probed; "This repo has no `.claude/skills/` or `.claude/commands/` today"; constraint H1 is "a gate's logic runs from a copy the change cannot edit"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the worktree at acf02de3 and H1's text on main; does not establish the state of other checkouts or of main's working tree.
**Legibility-target:** for-author

`ls -d .claude/skills .claude/commands` and `ls .claude` all returned "No such file or directory", and `git ls-tree -r --name-only HEAD | rg '^\.claude/'` printed nothing. The probe script's throwaway repo holds only `calc.py` (`probe.sh:40-41`, `printf 'def add(a, b):\n    return a + b\n' > calc.py` / `git add calc.py && git commit -qm init`), so no project-level skill existed in the probed cwd. `git show main:docs/constraints.md` line 3: "H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit (the root-owned image payload or the host)" — the doc's paraphrase matches.

**Evidence:** worktree root listing; `probes/probe.sh:35-42`; `docs/constraints.md:3` (main)

---

## Claim 6: Path (a): the Skill tool's loaded text "opens `Base directory for this skill: /home/node/.claude/skills/code-review` and contains `# Code Review Orchestrator`. It does not contain `REVIEW.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skilltool run's loaded message; does not establish behavior on other Claude Code versions.
**Legibility-target:** for-author

`probes-parse.log`: `skilltool skill msg ... orch True False 'Base directory for this skill: /home/node/.claude/skills/code-review\n\n'` — the text begins with the quoted line, contains `# Code Review Orchestrator` (True) and not `REVIEW.md` (False).

**Evidence:** `probes/skilltool.jsonl` (event 4), `probes-parse.log`

---

## Claim 7: Path (b): "+37,854 input tokens over a baseline prompt ... 106,292-byte harness SKILL.md (2.81 bytes per token). The built-in's prompt is 6,912 bytes, about 2.5k tokens."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:18`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and each input number against the saved runs and `wc -c`; does not establish that the token delta is made up solely of the SKILL.md body (it is a consistency check, as the doc presents it).
**Legibility-target:** for-author

`cache_creation` 16447 (baseline) and 54301 (typed) in `probes-parse.log`; `wc -c` gives `106292 /home/node/.claude/skills/code-review/SKILL.md`; the safe-mode forked user message is `6912` UTF-8 bytes. python3: `54301-16447 = 37854`, `106292/37854 = 2.808`, `6912/2.808 = 2461.6`.

**Evidence:** `probes-parse.log`, `exec.log` (wc line)

---

## Claim 8: Path (b'): "Typing `/code-rev` in the TUI lists one `/code-review` entry, and its description is the harness skill's"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the saved screen bytes in `tty.raw.after`; does not establish which cwd the probe ran in (the script takes it as `argv[1]` and the value is not saved) or the menu under other terminal sizes.
**Legibility-target:** for-author

After stripping escape codes, the captured screen shows `❯ /code-review    3 free /ultrareview · Orchestrate a full code review: code-fact-check, then security, performance, API-consistency and diff-selected critics in parallel...`, followed by `/loop` and `/dev-cycle`; no second `/code-review` row appears. The description is the harness skill's (the same opening as this session's skill listing for `code-review`). Note: a hint "3 free /ultrareview ·" precedes the description in the row (paraphrased — no quote available because the raw file is terminal redraw output; the stripped text is quoted above).

**Evidence:** `probes/tty.raw.after`, `probes/tty_probe.py:1-26`

---

## Claim 9: Path (c): "`pr-prep.md` (lines 181 and 259) tells an agent to run `/code-review --loop-pass`; `review-fix-loop.md` defers to the code-review skill and names no call of its own."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two line references and the absence of a slash call in `review-fix-loop.md`; does not establish the sentence "This loop's own review passes went that way" (see Claim 26b).
**Legibility-target:** for-author

`workflows/pr-prep.md:181`: "- **Code review** (`/code-review --loop-pass`) — multi-critic structural review"; `workflows/pr-prep.md:259`: "1. **Diff only the fixes.** Run `/code-review --loop-pass --range <sha>..HEAD`". `pr-prep.md:265-266` also names `/code-review` ("Pass `--loop-pass` to `/code-review` on any pass you expect to be followed by a fix"), which is consistent with the claim. `rg -n '/code-review' workflows/review-fix-loop.md` matches only link paths `../skills/code-review/...`; `:8` says "The code-review skill owns ... `--loop-pass`".

**Evidence:** `workflows/pr-prep.md:181`, `:259`, `:264-266`; `workflows/review-fix-loop.md:8`

---

## Claim 10: Control: under `--safe-mode` the typed `/code-review` expands to the built-in prompt, which begins `high effort → 4 inline angles ...`, contains `REVIEW.md`, and has neither `# Code Review Orchestrator` nor `code-fact-check`; `--safe-mode` "turns off user skills"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved safe-mode run and the CLI help text; does not establish the built-in's behavior beyond its expansion.
**Legibility-target:** for-author

`probes-parse.log`: `safemode-typed forked user msg bytes 6912 True True False False '`high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings`...` (REVIEW.md True, origin/HEAD...HEAD True, Orchestrator False, code-fact-check False). `claude --help`: "--safe-mode  Start with all customizations (CLAUDE.md, skills, installed plugins, ...) disabled".

**Evidence:** `probes/safemode-typed.jsonl` (event 4), `probes-parse.log`, `exec.log`

---

## Claim 11a: Method: fresh `mktemp -d` entered with `cd` in the same script, aborting on failure; `timeout 300`; `--no-session-persistence --strict-mcp-config --max-budget-usd 1`; stream-JSON; no `--bare`; `--tools ""` / `--tools "Skill"`; "The temp dirs were removed afterwards."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the saved script and the absence of the four recorded temp dirs; does not establish the script revision used by the first three runs (see Claim 12).
**Legibility-target:** for-author

`probe.sh:35-36`: `T=$(mktemp -d) || exit 1` / `cd "$T" || exit 1`; `:43-44` `common=(-p --output-format stream-json --verbose --no-session-persistence --strict-mcp-config --max-budget-usd 1)`; `:46-50` set `--tools ""` (typed, safemode-typed, baseline) and `--tools "Skill"` (skilltool); `:53` `timeout 300 claude "${args[@]}"`; no `--bare` anywhere. The `.exit` files record `tmp=/tmp/tmp.LC1YDRVk0e`, `/tmp/tmp.0tL9HOXwPu`, `/tmp/tmp.fmg0ZZnDkk`, `/tmp/tmp.6JoUKH9Bvf`; `ls` of each reports "No such file or directory".

**Evidence:** `probes/probe.sh:35-55`, `probes/*.exit`

---

## Claim 11b: "Nothing was written into `~/.claude/` by hand."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Invariant
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the script's own text (which writes only to `$OUT`); does not establish what other commands the author ran.
**Legibility-target:** for-author

The probe script writes only `"$OUT/$MODE.jsonl"`, `.stderr` and `.exit` (`probe.sh:53-55`), and `tty_probe.py` writes only `out` and `out + ".after"`. Whether anything else was written by hand is not recorded in any artifact (paraphrased — no quote available because the claim covers absence of action outside the saved scripts). Would need a session transcript.

**Evidence:** `probes/probe.sh:53-55`, `probes/tty_probe.py:23-24`

---

## Claim 12: "The script is quoted as it ran."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:30-56`, `:60`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted block against the saved `probe.sh`; does not establish the exact text of the script for the typed, safemode-typed and skilltool runs, which ran before the saved file's last modification.
**Legibility-target:** for-author

`diff quoted.sh probes/probe.sh` (exit 1) shows one difference, the usage comment: quoted `# Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed | baseline)`, saved `... (MODE: typed | skilltool | safemode-typed)`. All executable lines are identical. `stat` shows `probe.sh` last modified at 17:28:44.98 (-0800), after typed (17:27:52), safemode-typed (17:28:23) and skilltool (17:28:27) finished and 0.05 s before baseline's stderr file was created, so the file was edited (probably to add the baseline case) between runs (paraphrased — no quote available because this is inferred from file mtimes). Precise version: "quoted from the saved script, usage comment edited; the earlier three runs may have used a revision without the `baseline` case."

**Evidence:** `probes/probe.sh`, `exec.log` (diff), `stat -c '%y' probes/*`

---

## Claim 13: "The prompt goes in on stdin ... because `--tools` is variadic and would take a following argument as a tool name."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:58`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the flag's declared arity in `claude --help`; does not run a probe showing a positional prompt being swallowed.
**Legibility-target:** for-author

`claude --help`: `--tools <tools...>   Built-in tools to make available: "" for none, "default" for the default set, or tool names`. The `<tools...>` form is variadic. `probe.sh:53` pipes the prompt: `printf '%s\n' "$prompt" | timeout 300 claude "${args[@]}"`.

**Evidence:** `exec.log` (help excerpt), `probes/probe.sh:53`

---

## Claim 14: Reuse note: "OUTDIR must be an absolute path, because the script changes directory before it writes; ... does not remove its temp dir ... and it creates the dir before checking the mode."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three stated weaknesses against the quoted script; does not establish that these are the only reuse weaknesses.
**Legibility-target:** for-author

`:34` `OUT=$1`, `:36-38` `cd "$T"` / `cd repo`, then `:53` writes `> "$OUT/$MODE.jsonl"` — relative OUTDIR resolves inside the temp repo. No `rm` appears anywhere in `:31-55`. `:35` `T=$(mktemp -d)` precedes `:45-52` `case "$MODE" in ... *) echo "bad mode"; exit 2 ;;`.

**Evidence:** `docs/working/research-2026-12-15-which-code-review-runs.md:31-55`

---

## Claim 15: "`claude --version` inside the container: `2.1.347 (Claude Code)`. Each run's `system/init` event also reports `claude_code_version: 2.1.347`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the version at check time and in the four saved runs; does not establish the version during the TTY probe (not recorded there).
**Legibility-target:** for-author

`timeout 20 claude --version` printed `2.1.347 (Claude Code)` (exit 0); `probes-parse.log` shows `version 2.1.347` for all four runs.

**Evidence:** `exec.log`, `probes-parse.log`

---

## Claim 16: Menu probe: Python `pty`, `claude --strict-mcp-config`, typed `/code-rev` without Enter, saved the screen, killed by PID

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script's text; does not establish the cwd it was given ("in this worktree" is not recorded).
**Legibility-target:** for-author

`tty_probe.py:4` `pid, fd = pty.fork()`, `:8` `os.execvp("claude", ["claude", "--strict-mcp-config"])`, `:21-22` `for ch in "/code-rev": os.write(fd, ch.encode())` (no `\r`/`\n` written anywhere), `:23-24` write `out` and `out + ".after"`, `:25` `os.kill(pid, signal.SIGKILL)`.

**Evidence:** `probes/tty_probe.py:1-26`

---

## Claim 17: Evidence table: envelopes, `code-review` once, cache tokens, replies, skilltool tool use/result, "108,918 JSON characters", 21 vs 61 skills, `[reasoning_extraction]`, costs 0.132/0.465/0.513/0.061

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:68-73`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell against the saved runs; the one imprecision is the 108,918 figure, which no serialization I tried reproduces exactly; does not establish which serializer the author used.
**Legibility-target:** for-author

From `probes-parse.log`: baseline `is_error False subtype success num_turns 1 cost 0.1317938 cache_creation 16447`, result `OK`; typed `False / success / 1`, `0.4653858`, `54301`; skilltool `False / success / 3`, `0.512803`; safemode-typed `False / success / 0`, `0.0612158`, `skills 21` vs `61` elsewhere. Skilltool event 1: `"name": "Skill", "input": {"skill": "code-review", "args": "--loop-pass"}`; event 3: `"content": "Launching skill: code-review"`. Safe-mode result text contains "Details: `[reasoning_extraction]`". Typed reply contains "3 fact-check replicates plus up to 3 critics", "pass `--range`/`--files calc.py`" and "incomplete rubric". The skilltool message's content array measures 108,920 characters (`json.dumps` default) or 108,917 (compact), not 108,918; the difference is immaterial to the verdict. Precise version: "about 109k JSON characters".

**Evidence:** `probes/*.jsonl`, `probes-parse.log`

---

## Claim 18: "Total probe spend: about $1.17 API-equivalent"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:75`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four headless runs' `total_cost_usd`; the TTY probe sent nothing to the model and is not counted; does not establish quota accounting on the subscription side.
**Legibility-target:** for-author

python3: `0.1317938+0.4653858+0.512803+0.0612158 = 1.1711984`.

**Evidence:** `probes-parse.log`

---

## Claim 19: Side observations: under `--safe-mode` the built-in ran as a forked agent (`parent_tool_use_id: forked-command-code-review`); in the typed run the model wrote fake Bash calls as text and described a docstring `calc.py` never had

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both observations in the saved runs; "fake Bash calls" is incomplete (one fake `Read` call too) but not wrong; does not establish why the fork happened.
**Legibility-target:** for-author

Safe-mode events: `system task_started ... "description": "/code-review", "subagent_type": "general-purpose"`, and event 4 has `ptu= forked-command-code-review`. Typed event 4 text contains `<invoke name="Bash">` three times and `<invoke name="Read">` once; event 11 quotes `"""Return the sum of a and b."""` as `calc.py:2`, while `probe.sh:40` writes `'def add(a, b):\n    return a + b\n'` (no docstring).

**Evidence:** `probes/safemode-typed.jsonl` (events 0, 4), `probes/typed.jsonl` (events 4, 11), `probes/probe.sh:40-42`

---

## Claim 20: "The other built-in review commands, `ultrareview` and `security-review`, are separate entries present in every run. Under `--safe-mode` the built-in `code-review` takes its own entry."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `slash_commands` in all four runs; does not establish presence in the `skills` array, where neither `ultrareview` nor `security-review` appears in any run.
**Legibility-target:** for-author

`probes-parse.log`: every run line ends `ultrareview True security-review True` (membership in `slash_commands`); safemode-typed shows `cr 1` in both lists with user skills off, so the one `code-review` entry there is the built-in.

**Evidence:** `probes-parse.log`

---

## Claim 21: The 2.1.347 binary contains the two quoted "A custom /code-review ..." strings

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers presence of both exact strings in the installed binary; does not establish the code paths that emit them (the doc labels this as weaker evidence).
**Legibility-target:** for-author

`timeout 120 rg -a -o -c "<string>" .../claude-code/bin/claude.exe` returned `1` for each string, exit 0.

**Evidence:** `exec.log` (`rg -a -o -c` lines); `/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe`

---

## Claim 22: Drift audit finding 4 "paraphrases 2.1.346 as 'fixed the / menu running a same-name skill instead of the built-in'"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the audit file's text; does not establish the upstream changelog wording (the doc says it was not re-read).
**Legibility-target:** for-author

`docs/working/feedback/claude-workflows upstream-drift audit.md:213`: "| 4 | Functional conflict | 2.1.328 (Nov 18) to 2.1.334 (Dec 1): built-in /code-review grows ... 2.1.346: fixed the / menu running a same-name skill instead of the built-in. |"

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:213`

---

## Claim 23: "FP-067 (`builtin-name-collision-disguises-missing-skill`, ref 2112dcb): the built-ins `review`/`security-review` once hid the fact that the harness skills were not installed at all"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP entry and the referenced commit message; does not establish anything about the probes' temp-dir placement beyond Claim 11a.
**Legibility-target:** for-author

`docs/failure-patterns.md:209`: "**FP-067** 2026-07-29 symptom:builtin-name-collision-disguises-missing-skill cause:environment-divergence fix:verify-the-artifact ref:2112dcb". Commit 2112dcb: "Two things disguised it: the built-ins `review`/`security-review` read like `code-review`/`security-reviewer`".

**Evidence:** `docs/failure-patterns.md:209`, `git show 2112dcb`

---

## Claim 24: The grep "also matched FP-049 (mount ordering), FP-075, FP-076 and FP-097 (headless permissions and auth) and a table row about delimiter collisions (`docs/failure-patterns.md:76`)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the full match list of the stated grep at HEAD (6 lines); does not establish relevance judgments beyond the entry slugs.
**Legibility-target:** for-author

Running the exact grep printed six lines: `76:| 4 | \`delimiter-handling\` | a delimiter collided...`, `191:- **FP-049** ... tmpfs-mount-order-shadows-bind-hiding-script`, `209: FP-067`, `217: FP-075 ... headless-session-denied-write`, `218: FP-076 ... headless-read-confined-to-cwd`, `239: FP-097 ... bare-headless-mode-ignores-oauth-token`.

**Evidence:** `exec.log` (grep block); `docs/failure-patterns.md:76,191,209,217,218,239`

---

## Claim 25: "No statement in `guides/` or `docs/` (outside `docs/decisions/`) says the built-in wins." A7 reads "Harness skill names (e.g. code-review) don't collide with built-in or bundled commands"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a grep for `built-?in` near `code-review` in `guides/` and `docs/` and the A7 text; does not establish that no statement phrased without those words implies it.
**Legibility-target:** for-author

`docs/working/feedback/claude-workflows upstream-drift audit.md:147-148`: " A7 Harness skill names (e.g. code-review) don't collide with built-in or / bundled commands." The grep's hits (`docs/roadmap.md:48`, the brief, the audit's finding 4 paraphrase of a changelog line, `docs/working/canon-issue-ledger.md:365` about an E5 benchmark arm) state no resolution in the built-in's favor (paraphrased — no quote available because the claim covers absence across many files).

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:147-148`, `:213`; `rg -n -i 'built-?in' guides docs --glob '!docs/decisions/**' | rg -i code-review`

---

## Claim 26a: "The rubric is `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and the naming rule; does not establish that the final pass updates this same file.
**Legibility-target:** for-author

The file exists in `docs/reviews/`. `~/.claude/skills/code-review/references/rubric.md:9-11`: "Save this as `docs/reviews/code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md` ..., where `<branch-slug>` is the branch name with `/` replaced by `-`." Branch `research/which-code-review-runs` → `research-which-code-review-runs`; date 2026-12-14 matches the rubric's `**Reviewed:** 2026-12-14`.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-4`, `~/.claude/skills/code-review/references/rubric.md:9-11`

---

## Claim 26b: "Each review pass ... was a run of the Skill tool with `code-review`. In each, the loaded text opened `Base directory for this skill: ...` and contained `# Code Review Orchestrator`" (also `:20` "This loop's own review passes went that way")

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`, `:20`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only the indirect evidence in the pass-1 artifacts; does not establish the loaded text of any pass, including this final one.
**Legibility-target:** for-author

The pass-1 artifacts are in the harness skill's format: the rubric opens `Commit: 02f2e135` / `Fact-check runs: 1` / `# Code Review Rubric` with 🔴/🟡/🟢 tables, a "Skipped Core Critics" table and a "Composition check", and the k=1 fact-check report and security review sit beside it. The built-in produces "≤10 findings" from "4 inline angles" (Claim 10) and writes no such files. That is consistent with the harness skill having run pass 1, but no artifact records the Skill tool's loaded text (paraphrased — no quote available because the claim is about session transcripts not saved in the repo or scratch). The sentence also covers passes that had not run at commit time (this final pass). Would need the passes' transcripts.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-67`, `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-i1.md:1`

---

## Claim 27: Recheck "costs about $0.5"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:114`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one saved skilltool run; does not establish cost on later versions or larger skill files.
**Legibility-target:** for-author

Skilltool `total_cost_usd` 0.512803 (`probes-parse.log`).

**Evidence:** `probes-parse.log`

---

## Claim 28: Brief Status line `open` → `done`

**Location:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-line diff and the brief's instruction to make it; does not establish that the brief's other acceptance criteria are met.
**Legibility-target:** for-author

Diff: `-Status: open` / `+Status: done`. The brief says "In the change that merges this work, change this brief's status line from open to done."

**Evidence:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`, `:20`

---

## Claim 29: Commit 02f2e135: "Live probes (typed /code-review headless, Skill tool, TUI menu, and a --safe-mode control) show every call path reaches the harness skill; the built-in exists but the user skill hides it." Notes: "the brief makes the rename question conditional on the built-in winning."

**Location:** commit `02f2e135`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the summary against Claims 6-10 and the brief; does not re-establish the pr-prep path beyond the doc's reasoning (Claim 9).
**Legibility-target:** for-author

The four probes are in `probes/` (Claims 6-10). Brief acceptance criterion 4: "If the built-in wins on any path, the doc proposes options (for example, renaming the harness skill ...) as a question for the owner".

**Evidence:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:19`, `probes/`

---

## Claim 30: Commit 68c17114: "Fact-check k=1 and security critic; 7 amber doc findings, 6 advisory." Notes: "performance and API-consistency critics gated off (copy-only diff)." Rubric header lines consistent with commits

**Location:** commit `68c17114`; `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-4`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row counts, the skipped-critic table and the header lines; does not establish that the rubric was updated after f37de4b8 (its rows still read Open, which is expected before the confirming pass).
**Legibility-target:** for-author

Rubric: `Commit: 02f2e135` (the commit pass 1 reviewed), `Fact-check runs: 1` (one k=1 report, `...-i1.md`, whose first line is also `Commit: 02f2e135`), "7 amber item(s)" with rows A1-A7, Consider rows C1-C6, and the Skipped Core Critics table lists performance-reviewer ("copy-only diff") and api-consistency-reviewer. "one new 109-line markdown file" matches `git show 02f2e135:...research... | wc -l` = 109.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-60`

---

## Claim 31: Commit f37de4b8: "address loop pass 1 findings A1-A7, C1-C6" with the listed corrections

**Location:** commit `f37de4b8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each rubric row has a corresponding edit in `git diff 02f2e135 f37de4b8`; does not establish that C1's request (confirm from each pass's Skill tool result) was met by evidence rather than by a reworded assertion (see Claim 26b).
**Legibility-target:** for-author

A1 → `:79` rewritten ("separate entries present in every run"); A2 → `:109` path now `...-research-which-code-review-runs.md`; A3 → `:5` "filed under Now (In flight since this brief)"; A4 → `:11` "`~/.claude/skills` is a symlink"; A5 → `:18` `7,147` → `6,912`; A6 → `:20` names pr-prep lines 181/259 and says review-fix-loop names no call; A7 → `:93` "a table row about delimiter collisions (`docs/failure-patterns.md:76`)"; C1 → `:109` "In each, the loaded text ..."; C2/C3 → `:60`; C4 → `:13`; C5 → `:58`; C6 → `:77`.

**Evidence:** `git diff 02f2e135 f37de4b8 -- docs/working/research-2026-12-15-which-code-review-runs.md`

---

## Claim 32: Commit acf02de3: "docs(brief): which-code-review-runs status open -> done"

**Location:** commit `acf02de3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's one-line change; nothing else.
**Legibility-target:** for-author

See Claim 28.

**Evidence:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-15-which-code-review-runs.md:60`): "quoted as it ran" — the quote differs from the saved `probe.sh` in its usage comment, and the saved file was modified after three of the four runs; say "quoted from the saved script (usage comment edited)".
- **Claim 17** (`docs/working/research-2026-12-15-which-code-review-runs.md:72`): "108,918 JSON characters" not reproducible exactly (108,917 or 108,920 depending on serializer); "about 109k" is precise enough.

### Unverifiable
- **Claim 11b** (`docs/working/research-2026-12-15-which-code-review-runs.md:28`): "Nothing was written into `~/.claude/` by hand" — needs a session transcript.
- **Claim 26b** (`docs/working/research-2026-12-15-which-code-review-runs.md:109`, `:20`): each review pass loaded the harness skill's text — pass-1 artifacts are in the harness format, but the loaded text is not saved anywhere; needs pass transcripts.

---

## Goal-Alignment Note

The PR's goal is to answer which `code-review` each call path reaches on 2.1.347. Every load-bearing observable behind the verdict — the Skill tool's loaded text and base directory, the typed run's token delta against the SKILL.md size, the single TUI menu row with the harness description, the safe-mode control expanding to the built-in prompt, and the single registry entry — matches the saved probe artifacts exactly. The two Mostly-accurate findings concern provenance wording and an off-by-few character count; neither touches the verdict. The two Unverifiable claims are about the author's own process (hand writes to `~/.claude/`, which skill the review passes loaded); the second is the brief's acceptance criterion 6 and rests on indirect evidence only. Nothing found argues against the verdict "harness wins on 2.1.347 under the probed conditions".
