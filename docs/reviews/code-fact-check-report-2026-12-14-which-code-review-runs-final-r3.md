Commit: acf02de3

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-which-code-review-runs (branch research/which-code-review-runs)
**Scope:** `git diff main...HEAD` — `docs/working/research-2026-12-15-which-code-review-runs.md` (claims), the Status line of `docs/working/briefs/2026-12-15-which-code-review-runs.md`, the pass-1 rubric header lines, and the four commit messages in `git log main..HEAD`. Final confirming pass, replicate r3 of k=3.
**Checked:** 2026-12-14 (run 2026-12-15T01:43Z)
**Total claims checked:** 32
**Summary:** 29 verified, 2 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Abbreviations: `DOC` = `docs/working/research-2026-12-15-which-code-review-runs.md`; `PROBES` = `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/probes`; `LOGS` = `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/review2/code-fact-check-report-2026-12-14-which-code-review-runs-final-r3`. Executed checks ran with cwd `/workspace/.worktrees/wt-2026-12-15-which-code-review-runs` (or `LOGS`), 2026-12-15T01:43Z; outputs in `LOGS/probes-analysis.txt`, `LOGS/misc.txt`, `LOGS/binary-strings.txt`. No `claude -p` or interactive session was started by this check.

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 11 entries). The nearest logged family is "count claimed in a commit message differs from the artifact" (e.g. commit 59ca38f's "85 tests"); Claim 30's "7 amber, 6 advisory" was checked against that pattern and does not match it (counts hold).

---

## Claim 1: "Motive: roadmap item filed under Now (In flight since this brief), triage `docs/working/triage-2026-12-14-duet-audits.md` item A3 (drift audit finding 4)."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the item's current roadmap section and the A3→finding-4 link; does not establish that the item was ever under `## Now` (git history of the roadmap not read).
**Legibility-target:** for-author

`docs/roadmap.md:46` is `## In flight` and `:48` holds "**Agent: which `code-review` runs, the harness skill or the built-in?** (filed 2026-12-14, triage A3)". `docs/working/triage-2026-12-14-duet-audits.md:56`: "**A3 · Does the harness `code-review` or the built-in `/code-review` win?** ([D4], collision-related)", and D4 is the drift audit's row 4 (`docs/working/feedback/claude-workflows upstream-drift audit.md:213`, "| 4 | Functional conflict | ...").

**Evidence:** `docs/roadmap.md:46-48`, `docs/working/triage-2026-12-14-duet-audits.md:56`, `docs/working/feedback/claude-workflows upstream-drift audit.md:213`

---

## Claim 2: "Branch: research/which-code-review-runs, from 456a58f6"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:4`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge base of the branch with main; does not establish anything about later main commits.
**Legibility-target:** for-author

`git merge-base main HEAD` printed `456a58f60f0998d03f354e613bf46d394f78d6a5`, and `git log -1 --format=%h 02f2e135^` printed `456a58f6` (exit 0, cwd the worktree, 2026-12-15T01:4xZ; output not separately captured — paraphrased — no quote available because the two lines are reproduced here verbatim as the whole output).

**Evidence:** `git merge-base main HEAD`; `git log -1 02f2e135^`

---

## Claim 3: "On Claude Code **2.1.347**, the version in the container today" / "`claude --version` inside the container: `2.1.347 (Claude Code)`. Each run's `system/init` event also reports `claude_code_version: 2.1.347`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`, `:64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed version now and the version in all four saved init events; does not establish the version the TUI probe ran on (its raw capture has no version line).
**Legibility-target:** for-author

`claude --version` → `2.1.347 (Claude Code)` (`LOGS/misc.txt`). Each of the four `init` events prints `init ver 2.1.347` (`LOGS/probes-analysis.txt`).

**Evidence:** `LOGS/misc.txt`, `LOGS/probes-analysis.txt`, `PROBES/{baseline,typed,skilltool,safemode-typed}.jsonl`

---

## Claim 4: "`~/.claude/skills` is a symlink to the root-owned `/opt/claude-workflows/skills/`"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the link target and the target directory's owner; does not establish ownership of every file beneath it.
**Legibility-target:** for-author

`readlink ~/.claude/skills` → `/opt/claude-workflows/skills`; `ls -ld` → `dr-xr-xr-x 1 root root ... /opt/claude-workflows/skills` (`LOGS/misc.txt`). (Fixes pass-1 A4.)

**Evidence:** `LOGS/misc.txt`

---

## Claim 5: "This repo has no `.claude/skills/` or `.claude/commands/` today, so its worktrees are covered by the probed case. Even so, the verdict does not settle precedence for review gates in general (constraint H1: a gate's logic runs from a copy the change cannot edit)."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked files on HEAD and main and the worktree's directory listing, and H1's wording; does not establish anything about other checkouts or a user's untracked files.
**Legibility-target:** for-author

`ls -a .claude` → "No such file or directory"; `git ls-tree -r --name-only main | grep -c '^\.claude/'` → `0`. `docs/constraints.md:3`: "H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit (the root-owned image payload or the host)" (excerpt ends mid-entry; H1 continues with the Q-149 exception — read).

**Evidence:** `docs/constraints.md:3`

---

## Claim 6: "(a) Skill tool ... The tool's loaded text opens `Base directory for this skill: /home/node/.claude/skills/code-review` and contains `# Code Review Orchestrator`. It does not contain `REVIEW.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved skilltool run's injected user message (line 5 of the JSONL); does not establish that a run in another cwd or version would load the same text.
**Legibility-target:** for-author

Script output: `True False True` for (`# Code Review Orchestrator` in text, `REVIEW.md` in text, text starts with `Base directory for this skill: /home/node/.claude/skills/code-review`) (`LOGS/probes-analysis.txt`). The message begins `"Base directory for this skill: /home/node/.claude/skills/code-review\n\n## Dependencies` (`PROBES/skilltool.jsonl:5`).

**Evidence:** `PROBES/skilltool.jsonl:5`, `LOGS/probes-analysis.txt`

---

## Claim 7: "Typing `/code-review` adds 37,854 input tokens over a baseline prompt. That matches the 106,292-byte harness SKILL.md (2.81 bytes per token). The built-in's prompt is 6,912 bytes, about 2.5k tokens."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:18`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each number and the arithmetic; "matches" is an inference (bytes/token plausibility), corroborated but not proven by the skilltool run's second-turn cache creation of 37,995 tokens.
**Legibility-target:** for-author

`cache_creation_input_tokens` 16447 (baseline) and 54301 (typed); 54301−16447 = 37854; `wc -c` SKILL.md = `106292`; 106292/37854 = 2.808; built-in text `builtin bytes 6912 chars 6876`; 6912/2.81 ≈ 2460 (`LOGS/misc.txt`, `LOGS/probes-analysis.txt`). (Fixes pass-1 A5.)

**Evidence:** `PROBES/baseline.jsonl`, `PROBES/typed.jsonl`, `PROBES/safemode-typed.jsonl`, `LOGS/misc.txt`, `LOGS/probes-analysis.txt`

---

## Claim 8: "(b') Typing `/code-rev` in the TUI lists one `/code-review` entry, and its description is the harness skill's ('Orchestrate a full code review: code-fact-check, ...')." / the probe "typed `/code-rev` **without pressing Enter** ... then killed the process by its PID."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:19`, `:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the saved post-typing screen and the probe script; does not establish the cwd the probe was launched with (an argv not recorded) and rests on reading a redraw-fragmented terminal capture.
**Legibility-target:** for-author

ANSI-stripped `PROBES/tty.raw.after` shows `❯ /code-review ... · Orchestrate a full code review: code-fact-check, then security, performance, API-consistency and diff-selected critics in`, followed by `/loop` and `/dev-cycle`; no second `/code-review` line. `PROBES/tty_probe.py`: `for ch in "/code-rev": os.write(fd, ch.encode())` (no `\r` written) and `os.kill(pid, signal.SIGKILL)`; it runs `["claude", "--strict-mcp-config"]`.

**Evidence:** `PROBES/tty.raw.after`, `PROBES/tty_probe.py`

---

## Claim 9: "`pr-prep.md` (lines 181 and 259) tells an agent to run `/code-review --loop-pass`; `review-fix-loop.md` defers to the code-review skill and names no call of its own."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two pr-prep lines and every `code-review` mention in review-fix-loop.md; does not establish how an agent actually executes the instruction (the doc's "it invokes the Skill tool" is reasoning, see Claim 27b).
**Legibility-target:** for-author

`workflows/pr-prep.md:181`: "**Code review** (`/code-review --loop-pass`)"; `:259`: "Run `/code-review --loop-pass --range <sha>..HEAD`". `workflows/review-fix-loop.md:8`: "The code-review skill owns the tier definitions ..., and `--loop-pass`." Other matches in that file (`:32,:49,:65,:66,:212,:221,:245`) are links to the skill's references, none a slash-command call. (Fixes pass-1 A6.)

**Evidence:** `workflows/pr-prep.md:181`, `workflows/pr-prep.md:259`, `workflows/review-fix-loop.md:8`

---

## Claim 10: "under `--safe-mode`, which turns off user skills, the same typed `/code-review` expands to the **built-in** prompt. That prompt begins ``high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings``, contains `REVIEW.md`, and has neither `# Code Review Orchestrator` nor `code-fact-check`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved safemode-typed expansion; does not establish what `--safe-mode` disables beyond what `--help` states.
**Legibility-target:** for-author

Expansion starts `` '`high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings`\n\nYou are reviewing for **recall*' ``; `REVIEW.md True`, `# Code Review Orchestrator False`, `code-fact-check False` (`LOGS/probes-analysis.txt`). `claude --help:217`: "`--safe-mode  Start with all customizations`" (excerpt ends mid-entry; continues on following lines — read).

**Evidence:** `PROBES/safemode-typed.jsonl`, `LOGS/probes-analysis.txt`

---

## Claim 11: Method — fresh `mktemp -d` entered with `cd` in the same script, abort on failure; throwaway repo with one commit plus one uncommitted edit; `timeout 300`, `--no-session-persistence --strict-mcp-config --max-budget-usd 1`, stream-JSON; no `--bare`; `--tools ""` for typed/baseline, `--tools "Skill"` for skilltool; "The temp dirs were removed afterwards."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved probe.sh and the absence of the four recorded temp dirs; does not establish "Nothing was written into `~/.claude/` by hand" (no record exists to check it).
**Legibility-target:** for-author

`PROBES/probe.sh`: `T=$(mktemp -d) || exit 1` / `cd "$T" || exit 1`; `common=(-p --output-format stream-json --verbose --no-session-persistence --strict-mcp-config --max-budget-usd 1)`; `typed) args=("${common[@]}" --tools "" --max-turns 1)`; `skilltool) args=("${common[@]}" --tools "Skill" --max-turns 2)`; `timeout 300 claude "${args[@]}"`; no `--bare`. The `.exit` files record `tmp=/tmp/tmp.LC1YDRVk0e` etc.; `ls -d` on all four → "No such file or directory" (`LOGS/misc.txt`).

**Evidence:** `PROBES/probe.sh`, `PROBES/*.exit`, `LOGS/misc.txt`

---

## Claim 12: "The script is quoted as it ran."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a line-by-line diff of the quoted block against the saved `PROBES/probe.sh`; does not establish that the saved file is byte-identical to what ran (its mtime 17:28 matches the runs).
**Legibility-target:** for-author

`diff` of the doc's fenced block against `PROBES/probe.sh` (exit 1, `LOGS/misc.txt`) differs in one comment line only:

```
< # Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed | baseline)
> # Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed)
```

Code lines are identical. Precise version: "quoted as it ran, except that the usage comment now lists `baseline`".

**Evidence:** `DOC:32`, `PROBES/probe.sh:2`, `LOGS/misc.txt`

---

## Claim 13: "The prompt goes in on stdin, not as an argument, because `--tools` is variadic ... The typed and baseline runs use `--tools \"\"` in the throwaway repo ... so both see the same cwd"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:58`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--tools`'s declared arity and that both modes run from the same `repo` dir in the script; does not establish identical token content beyond the measured baseline.
**Legibility-target:** for-author

`claude --help:260`: "`--tools <tools...>`" (variadic). `PROBES/probe.sh`: `printf '%s\n' "$prompt" | timeout 300 claude ...`, after `cd repo || exit 1` for every mode.

**Evidence:** `PROBES/probe.sh`, `claude --help`

---

## Claim 14: "OUTDIR must be an absolute path, because the script changes directory before it writes; and the script does not remove its temp dir ..., and it creates the dir before checking the mode."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted script's ordering and absence of cleanup; does not establish other reuse weaknesses.
**Legibility-target:** for-author

`DOC:35-38` `T=$(mktemp -d)` / `cd "$T"` / `cd repo` precede `DOC:45` `case "$MODE"` and `DOC:51` `*) echo "bad mode"; exit 2`; `DOC:53` writes `> "$OUT/$MODE.jsonl"` relative to the new cwd; no `rm` anywhere in `DOC:30-56`.

**Evidence:** `DOC:30-56`

---

## Claim 15: Envelope column — baseline `false / success / 1`; typed `false / success / 1`; skilltool `false / success / 3`; safemode-typed `false / success / **0**`.

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:70-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four `result` events; does not establish process exit codes beyond the `.exit` files (all `exit=0`).
**Legibility-target:** for-author

`result {'is_error': False, 'subtype': 'success', 'num_turns': 1, ...}` (baseline, typed), `num_turns': 3` (skilltool), `num_turns': 0` (safemode-typed) (`LOGS/probes-analysis.txt`).

**Evidence:** `LOGS/probes-analysis.txt`

---

## Claim 16: Numbers — baseline `cache_creation_input_tokens` 16,447, reply `OK`, $0.132; typed 54,301, $0.465; skilltool $0.513; safemode $0.061; "Total probe spend: about $1.17".

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:70-75`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `total_cost_usd` and usage in the result events; does not cover the free TUI probe (no cost record) or quota accounting.
**Legibility-target:** for-author

`total_cost_usd`: 0.1317938, 0.4653858, 0.512803, 0.0612158; sum 1.1711984 (`LOGS/misc.txt`). Baseline result text `OK`.

**Evidence:** `LOGS/probes-analysis.txt`, `LOGS/misc.txt`

---

## Claim 17: "The reply uses vocabulary found only in the harness skill: '3 fact-check replicates plus up to 3 critics', '`--range`/`--files`', 'rubric'."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers presence in the typed reply, presence in harness SKILL.md, and absence from the 6,912-byte built-in prompt; does not establish absence from the model's general vocabulary.
**Legibility-target:** for-author

Typed result text: "A full run means 3 fact-check replicates plus up to 3 critics, all on opus."; the jsonl contains `` `--range`/`--files ``. Built-in prompt: `--range False`, `--files False`, `rubric False`, `replicate False`. Harness SKILL.md grep counts: `--range 6`, `--files 5`, `rubric 68`, `replicates 21`.

**Evidence:** `PROBES/typed.jsonl`, `PROBES/safemode-typed.jsonl`, `~/.claude/skills/code-review/SKILL.md`

---

## Claim 18: skilltool — "Tool use `{\"skill\": \"code-review\", \"args\": \"--loop-pass\"}`; result `Launching skill: code-review`. The next user message (108,918 JSON characters) opens `Base directory ...`"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:72`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tool_use input, the tool_result text and the message size; the size part is the only imprecise atom.
**Legibility-target:** for-author

`"name": "Skill", "input": {"skill": "code-review", "args": "--loop-pass"}`; tool_result `"content": "Launching skill: code-review"`. No serialization reproduced 108,918: the content array is 108,917 (compact) or 108,920 (default separators), the message object 108,949, the text alone 108,892 JSON characters (104,976 raw characters). Precise version: "about 108.9k JSON characters".

**Evidence:** `PROBES/skilltool.jsonl:3-5`, `LOGS/probes-analysis.txt`

---

## Claim 19: safemode-typed — "yes (once; 21 skills listed vs 61)"; expansion "contains `REVIEW.md`, `git diff origin/HEAD...HEAD`"; "blocked by an API safeguard (`[reasoning_extraction]`), so `num_turns` is 0 even though `is_error` is false."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved run; does not establish the causal link between the safeguard and `num_turns` 0 beyond their co-occurrence.
**Legibility-target:** for-author

`nskills 21` (safe mode) vs `nskills 61` (other three); `skills cr 1` in all. `git diff origin/HEAD...HEAD True`. Result text ends "Details: `[reasoning_extraction]`"; `is_error: False`, `num_turns: 0`.

**Evidence:** `PROBES/safemode-typed.jsonl`, `LOGS/probes-analysis.txt`

---

## Claim 20: "Under `--safe-mode` the built-in ran as a forked agent (`parent_tool_use_id: forked-command-code-review`) ... In the typed run ... the model wrote fake Bash calls as text and then described a docstring that the probe's `calc.py` never had."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two saved runs; does not establish why either happened.
**Legibility-target:** for-author

Safe mode: `user len 7178 ptu forked-command-code-review`, preceded by `task_started ... "description": "/code-review", "subagent_type": "general-purpose"`. Typed: an assistant text block holding four `<invoke name="Bash">`/`"Read"` blocks; the reply quotes `"""Return the sum of a and b."""`, while `PROBES/probe.sh` writes only `'def add(a, b):\n    return a + b\n'`.

**Evidence:** `PROBES/safemode-typed.jsonl`, `PROBES/typed.jsonl`, `PROBES/probe.sh`

---

## Claim 21: "In none of these runs does `slash_commands` or `skills` list `code-review` twice. ... The other built-in review commands, `ultrareview` and `security-review`, are separate entries present in every run. Under `--safe-mode` the built-in `code-review` takes its own entry."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers counts in the four init events; the sentence "resolved when the registry is built" is an interpretation of those counts, not separately tested.
**Legibility-target:** for-author

All four: `slash count cr 1 skills cr 1`, `ultrareview True security-review True` (`LOGS/probes-analysis.txt`). (Fixes pass-1 A1.)

**Evidence:** `LOGS/probes-analysis.txt`

---

## Claim 22: "the 2.1.347 binary contains the strings 'A custom /code-review, such as one in the managed settings folder, replaced Claude Code's own, so the eval can't read its findings. Rename or remove it' and 'a custom /code-review may have replaced it'"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers presence of both strings; does not establish the code path that emits them.
**Legibility-target:** for-author

`timeout 120 rg -a -o "<string>" .../claude-code/bin/claude.exe` printed each string, exit 0 both (`LOGS/binary-strings.txt`, 2026-12-15T01:43:15Z).

**Evidence:** `LOGS/binary-strings.txt`

---

## Claim 23: "Finding 4 of the drift audit ... paraphrases 2.1.346 as 'fixed the / menu running a same-name skill instead of the built-in'."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the audit's row text; does not establish the upstream changelog wording (no egress).
**Legibility-target:** for-author

`docs/working/feedback/claude-workflows upstream-drift audit.md:213`: "2.1.346: fixed the / menu running a same-name skill instead of the built-in."

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:213`

---

## Claim 24: "**FP-067** (`builtin-name-collision-disguises-missing-skill`, ref 2112dcb): the built-ins `review`/`security-review` once hid the fact that the harness skills were not installed at all, because the names read alike."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP entry and its referenced commit message; does not cover the commit's code.
**Legibility-target:** for-author

`docs/failure-patterns.md:209`: "**FP-067** 2026-07-29 symptom:builtin-name-collision-disguises-missing-skill ... ref:2112dcb". Commit 2112dcb: "Two things disguised it: the built-ins `review`/`security-review` read like `code-review`/`security-reviewer`".

**Evidence:** `docs/failure-patterns.md:209`, commit 2112dcb

---

## Claim 25: "It also matched FP-049 (mount ordering), FP-075, FP-076 and FP-097 (headless permissions and auth) and a table row about delimiter collisions (`docs/failure-patterns.md:76`)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact grep's match set; does not judge relevance.
**Legibility-target:** for-author

Running the quoted grep returned exactly lines 76 (`delimiter-handling`), 191 (FP-049 `tmpfs-mount-order-shadows-bind`), 209 (FP-067), 217 (FP-075 `headless-session-denied-write`), 218 (FP-076 `headless-read-confined`), 239 (FP-097 `bare-headless-mode-ignores-oauth-token`). (Fixes pass-1 A7.)

**Evidence:** `docs/failure-patterns.md:76,191,209,217,218,239`

---

## Claim 26: "No statement in `guides/` or `docs/` (outside `docs/decisions/`) says the built-in wins. The drift audit's assumption A7 ('Harness skill names (e.g. code-review) don't collide with built-in or bundled commands') ..."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers A7's text and a phrase grep; the absence claim is only as strong as the grep patterns (`built-?in (/)?code-review (wins|runs)|built-in wins`).
**Legibility-target:** for-author

Audit `:147-148`: "A7 Harness skill names (e.g. code-review) don't collide with built-in or / bundled commands." The grep over `guides` and `docs` (excluding decisions, reviews and this unit) returned no lines (paraphrased — no quote available because claim covers absence of code).

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:147-148`

---

## Claim 27a: "The rubric is `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and naming; does not establish that later passes write to the same file.
**Legibility-target:** for-author

File exists on HEAD. `~/.claude/skills/code-review/references/rubric.md:9`: "Save this as `docs/reviews/code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`"; date 2026-12-14 + slug `research-which-code-review-runs`. (Fixes pass-1 A2.)

**Evidence:** `~/.claude/skills/code-review/references/rubric.md:9`

---

## Claim 27b: "Each review pass of pr-prep's review-fix loop was a run of the Skill tool with `code-review`. In each, the loaded text opened `Base directory for this skill: ...` and contained `# Code Review Orchestrator`" (also `:20`, "This loop's own review passes went that way and loaded the harness skill").

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`, `:20`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what files can show; does not establish the claim — no committed artifact records a Skill tool result.
**Legibility-target:** for-author

The pass-1 artifacts mention the strings only as fact-check subjects (`docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-i1.md:92,434`), not as a record of the pass's own load; their format is consistent with the harness skill (a rubric with `Fact-check runs:` and `Legibility-target` columns, which the built-in prompt does not define — paraphrased — no quote available because consistency is inferred across the three files). Verifying needs the orchestrating session's transcript. Pass-1 C1 asked for exactly this confirmation.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-2`, `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-i1.md:434`

---

## Claim 28: "A cheap recheck exists: the `skilltool` probe above. It costs about $0.5"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:114`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the one observed run's cost; does not establish future pricing.
**Legibility-target:** for-author

`total_cost_usd: 0.512803` (skilltool).

**Evidence:** `LOGS/probes-analysis.txt`

---

## Claim 29: Brief `Status: open` → `Status: done`

**Location:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-line change and commit acf02de3's subject; does not judge whether the brief's work is complete.
**Legibility-target:** for-author

Diff: `-Status: open` / `+Status: done`; commit subject "docs(brief): which-code-review-runs status open -> done".

**Evidence:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`

---

## Claim 30: Commit messages 02f2e135 and 68c17114 — "Live probes (typed /code-review headless, Skill tool, TUI menu, and a --safe-mode control) show every call path reaches the harness skill; the built-in exists but the user skill hides it." / "Fact-check k=1 and security critic; 7 amber doc findings, 6 advisory." / "performance and API-consistency critics gated off (copy-only diff)."

**Location:** commits 02f2e135, 68c17114
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and statements against the rubric and probe artifacts; the call-path statement carries Claim 27b's residue for path (c).
**Legibility-target:** for-author

Rubric has rows A1–A7 (7 🟡) and C1–C6 (6 🟢); its header says "Reports: `...-i1.md` (k=1), `docs/reviews/security-review-...`"; Skipped Core Critics lists `performance-reviewer` ("copy-only diff") and `api-consistency-reviewer`. Rubric header lines `Commit: 02f2e135` and `Fact-check runs: 1` match the reviewed commit (both reports carry `Commit: 02f2e135`) and "one new 109-line markdown file" matches `git show --stat 02f2e135` ("109 insertions").

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-5,17-35,57-60`

---

## Claim 31: Commit f37de4b8 — "address loop pass 1 findings A1-A7, C1-C6 ... Notes: probe script kept as it ran, weaknesses noted rather than edited."

**Location:** commit f37de4b8
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that each rubric row has a corresponding doc change; does not establish that C1's request (confirm from each pass's Skill tool result) was met with evidence (see Claim 27b), and "kept as it ran" carries Claim 12's one-comment-line residue.
**Legibility-target:** for-author

Per row: A1 `DOC:79`; A2 `DOC:109`; A3 `DOC:5` "(In flight since this brief)"; A4 `DOC:11`; A5 `DOC:18` "6,912 bytes"; A6 `DOC:20`; A7 `DOC:93`; C1 `DOC:109` restated as observed; C2/C3 `DOC:60`; C4 `DOC:13`; C5 `DOC:58`; C6 `DOC:77`. The 02f2e135 versions of `:11,:73,:103` held the pre-fix wording (e.g. "which links to the root-owned", "The built-in sits next t...").

**Evidence:** `DOC:5-93,109`, `git show 02f2e135:docs/working/research-2026-12-15-which-code-review-runs.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-15-which-code-review-runs.md:60`): "quoted as it ran" — the quoted usage comment adds `| baseline`, which the saved `probe.sh:2` lacks; code lines identical.
- **Claim 18** (`docs/working/research-2026-12-15-which-code-review-runs.md:72`): "108,918 JSON characters" does not reproduce under any serialization tried (108,917 / 108,920 / 108,949); say "about 108.9k".

### Unverifiable
- **Claim 27b** (`docs/working/research-2026-12-15-which-code-review-runs.md:109`, `:20`): that every review pass loaded the harness skill needs the orchestrating session's Skill tool results; no committed artifact records them.

## Goal-Alignment Note

The PR's goal is a trustworthy answer to "which `code-review` runs" on 2.1.347. Every load-bearing claim behind the verdict (Claims 6, 7, 8, 10, 19, 21) reproduces from the saved probe outputs, and all seven pass-1 amber rows are fixed. The three residues are small: two are precision nits that do not affect the verdict, and 27b is a self-report about this loop's own passes. Path (c)'s verdict rests on the reasoning "an agent cannot type a slash command, so it is path (a)", which 27b would corroborate if true but which the files cannot confirm.
