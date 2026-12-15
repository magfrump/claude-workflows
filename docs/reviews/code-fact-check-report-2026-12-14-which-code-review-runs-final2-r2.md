Commit: 885297cd

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-which-code-review-runs (branch research/which-code-review-runs)
**Scope:** `git diff main...HEAD`: `docs/working/research-2026-12-15-which-code-review-runs.md` and the Status line of `docs/working/briefs/2026-12-15-which-code-review-runs.md`; commit messages `git log main..HEAD`; `docs/reviews/` artifacts only for rubric header/status consistency. Replicate r2 of a k=3 confirming pass (iteration 3).
**Checked:** 2026-12-14
**Total claims checked:** 35
**Summary:** 29 verified, 4 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) read first. No claim below matches a logged pattern.

Execution provenance (all runs: cwd `/workspace/.worktrees/wt-2026-12-15-which-code-review-runs`, 2026-12-14T17:50:31-08:00, scratch dir `S=/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/review3/code-fact-check-report-2026-12-14-which-code-review-runs-final2-r2/`):

- `python3 -I $S/an.py <probes dir>` (per-run envelope, usage, registry counts) → exit 0, output `$S/an.out`
- `python3 -I $S/an2.py <probes dir>` (built-in prompt bytes, skill message length, string presence, typed-run reply) → exit 0, output `$S/an2.out`
- `rg -a -o -c '<string>' .../claude-code/bin/claude.exe` (two strings) → exit 0 each, count 1 each, output `$S/binary.out`
- `diff $S/quoted.sh probes/probe.sh` (doc lines 31-55 against the saved script), `ls -la --time-style=full-iso probes/`, `ls -d` of the four temp dirs → diff exit 1 (one line differs), ls of temp dirs exit 2 (all absent), output `$S/script.out`
- `timeout 30 claude --help | grep -A2 -- '--tools <'` → exit 0, output `$S/help.out`

---

## Claim 1: "Motive: roadmap item filed under Now (In flight since this brief)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which roadmap section held the item at filing (f2f9bb34) and on main now; does not establish when it moved.
**Legibility-target:** for-author

At f2f9bb34 (`docs(feedback): triage the three Duet audits of 2026-12-14`) the item sat under `## Now` (paraphrased — no quote available because the evidence is an awk scan of the historical file that printed only the section heading `## Now`). On main, `docs/roadmap.md:46` is `## In flight` and `:48` holds `- **Agent: which `code-review` runs, the harness skill or the built-in?** (filed 2026-12-14, triage A3).`

**Evidence:** `git show f2f9bb34:docs/roadmap.md`, `docs/roadmap.md:46-48` (main)

---

## Claim 2: "`probe.sh OUTDIR typed|skilltool|safemode-typed|baseline`"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the four modes named are the four `case` arms of the saved script; does not establish the script's reuse safety (see Claim 15).
**Legibility-target:** for-author

The saved script's `case "$MODE" in` has arms `typed)`, `safemode-typed)`, `skilltool)`, `baseline)` and `*) echo "bad mode"; exit 2` (`probes/probe.sh:15-22`).

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/probes/probe.sh:15-22`

---

## Claim 3: "On Claude Code **2.1.347** ... `~/.claude/skills` is a symlink to the root-owned `/opt/claude-workflows/skills/`"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the version and symlink target/ownership in this container now; does not establish they were identical at probe time beyond the `claude_code_version` recorded in each run's init event.
**Legibility-target:** for-author

`claude --version` printed `2.1.347 (Claude Code)`; `ls -ld` printed `lrwxrwxrwx ... /home/node/.claude/skills -> /opt/claude-workflows/skills` and `dr-xr-xr-x 1 root root ... /opt/claude-workflows/skills`. Every run's init event reports `version 2.1.347` (`$S/an.out`).

**Evidence:** `$S/an.out`; commands run 2026-12-14T17:4x, cwd as above, exit 0 (outputs quoted above)

---

## Claim 4: "Its own registry shows only one `code-review`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `slash_commands` and `skills` of the init event in all four saved runs; does not establish other registries (the TUI menu is Claude 9).
**Legibility-target:** for-author

`$S/an.out` prints for every run `cr count 1` (slash_commands) and `skills cr 1`; baseline/typed/skilltool `slash n 98 ... skills n 61`, safemode-typed `slash n 57 ... skills n 21`.

**Evidence:** `$S/an.out`

---

## Claim 5: "This repo has no `.claude/skills/` or `.claude/commands/` today, so its worktrees are covered by the probed case."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked files on main and HEAD, this worktree, and the main checkout's untracked `.claude/`; does not establish whether Claude Code reads `.claude/commands` from a parent directory of a worktree.
**Legibility-target:** for-author

Tracked: `git ls-tree -d main .claude` prints nothing and `git ls-tree -r --name-only HEAD | grep -c '^\.claude/'` prints `0`; the worktree has no `.claude` (`ls: cannot access '.claude'`). But the main checkout has an untracked, gitignored `.claude/commands/` directory: `ls -la /workspace/.claude/commands` shows only `.` and `..` (empty), and `git check-ignore -v` gives `.gitignore:39:.claude/	.claude/commands`. The precise version: "No `.claude/skills/` or `.claude/commands/` is tracked, and the main checkout's ignored `.claude/commands/` is empty." The conclusion (no project-level `code-review`) holds; the literal "has no ... `.claude/commands/`" does not for `/workspace` itself, which is the parent of every worktree under `.worktrees/`.

**Evidence:** `/workspace/.gitignore:39`, `/workspace/.claude/commands/` (directory listing)

---

## Claim 6: "constraint H1: a gate's logic runs from a copy the change cannot edit"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrase of H1 on main; does not establish H1's interim exception, which the doc does not invoke.
**Legibility-target:** for-author

`docs/constraints.md:3` (main): `H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit (the root-owned image payload or the host); ...`

**Evidence:** `docs/constraints.md:3`

---

## Claim 7: Path (a): loaded text "opens `Base directory for this skill: /home/node/.claude/skills/code-review` and contains `# Code Review Orchestrator`. It does not contain `REVIEW.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skilltool run's post-launch user message; does not establish behavior on other versions or with a project-level skill.
**Legibility-target:** for-author

`$S/an2.out`: `# Code Review Orchestrator True`, `REVIEW.md False`, and the startswith check on `Base directory for this skill: /home/node/.claude/skills/code-review` printed `True`.

**Evidence:** `$S/an2.out`, `probes/skilltool.jsonl`

---

## Claim 8: Path (b): "adds 37,854 input tokens over a baseline prompt ... 106,292-byte harness SKILL.md (2.81 bytes per token). The built-in's prompt is 6,912 bytes, about 2.5k tokens."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:18`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and the measured inputs; does not establish that the whole delta is SKILL.md text (an inference the doc states as "matches").
**Legibility-target:** for-author

`$S/an.out`: baseline `cache_creation_input_tokens: 16447`, typed `54301`; 54301 - 16447 = 37854; `wc -c ~/.claude/skills/code-review/SKILL.md` = `106292`; 106292/37854 = 2.808; built-in prompt `builtin bytes 6912` (`$S/an2.out`); 6912/2.808 = 2,462 tokens (python3).

**Evidence:** `$S/an.out`, `$S/an2.out`, `~/.claude/skills/code-review/SKILL.md`

---

## Claim 9: Path (b'): "Typing `/code-rev` in the TUI lists one `/code-review` entry, and its description is the harness skill's"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved screen capture `tty.raw.after`; does not establish the cwd the probe ran in (passed as argv, not recorded).
**Legibility-target:** for-author

Stripping ANSI from `probes/tty.raw.after` gives (repeated across redraws) a single entry `❯ /code-review    3 free /ultrareview · Orchestrate a full code review: code-fact-check, then security, performance, API-consistency and diff-selected critics in`, matching `~/.claude/skills/code-review/SKILL.md:4` `Orchestrate a full code review: code-fact-check, then security, performance, API-consistency`.

**Evidence:** `probes/tty.raw.after`, `probes/tty_probe.py:22-23`, `~/.claude/skills/code-review/SKILL.md:3-5`

---

## Claim 10a: Path (c): "`pr-prep.md` (lines 181 and 259) tells an agent to run `/code-review --loop-pass`; `review-fix-loop.md` defers to the code-review skill and names no call of its own."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two cited lines and review-fix-loop.md's mentions of code-review; does not establish other workflow files' calls.
**Legibility-target:** for-author

`workflows/pr-prep.md:181`: `- **Code review** (`/code-review --loop-pass`) — ...`; `:259`: `1. **Diff only the fixes.** Run `/code-review --loop-pass --range <sha>..HEAD`...`. `workflows/review-fix-loop.md:8`: `The code-review skill owns ... and `--loop-pass`.`; no other line of that file writes a `/code-review` invocation (paraphrased — no quote available because claim covers absence: grep of `code-review|loop-pass` returned only ownership/link mentions at :8, :32, :49, :65, :66, :212, :221, :245).

**Evidence:** `workflows/pr-prep.md:181`, `workflows/pr-prep.md:259`, `workflows/review-fix-loop.md:8`

---

## Claim 10b: "This loop's own review passes went that way and loaded the harness skill"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:20`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what committed files can show; does not establish the Skill tool results of the orchestrating session, which only its transcript holds.
**Legibility-target:** for-orchestrator-synthesis

No committed file records a Skill tool result (paraphrased — no quote available because claim covers absence of a record). The doc itself says so at `:109`: `That evidence is the orchestrating session's Skill tool results, which no committed file records`. Indirect support: artifacts in the harness skill's format (Claim 28). Same as rubric C8.

**Evidence:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`

---

## Claim 11: Control: built-in prompt "begins ``high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings``, contains `REVIEW.md`, and has neither `# Code Review Orchestrator` nor `code-fact-check`"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the safemode-typed expanded message; does not establish the built-in's behavior beyond its expansion.
**Legibility-target:** for-author

`$S/an2.out`: `first line: `high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings``, `REVIEW.md True`, `# Code Review Orchestrator False`, `code-fact-check False`.

**Evidence:** `$S/an2.out`, `probes/safemode-typed.jsonl`

---

## Claim 12a: Method: fresh `mktemp -d` entered with `cd` in the same script, aborting on failure; `timeout 300`; flags; no `--bare`; `--tools ""` / `--tools "Skill"`; temp dirs removed afterwards

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved script and the absence of the four recorded temp dirs now; does not establish when they were removed.
**Legibility-target:** for-author

`probes/probe.sh:5-6`: `T=$(mktemp -d) || exit 1` / `cd "$T" || exit 1`; `:13-14`: `common=(-p --output-format stream-json --verbose --no-session-persistence` / `--strict-mcp-config --max-budget-usd 1)`; `:16`,`:20` use `--tools ""`, `:18` `--tools "Skill"`; `:23` `timeout 300 claude "${args[@]}"`; no `--bare` anywhere in the file. The four `tmp=` dirs from the `.exit` files (`/tmp/tmp.6JoUKH9Bvf`, `0tL9HOXwPu`, `fmg0ZZnDkk`, `LC1YDRVk0e`) are absent (`$S/script.out`).

**Evidence:** `probes/probe.sh:5-23`, `probes/*.exit`, `$S/script.out`

---

## Claim 12b: "Nothing was written into `~/.claude/` by hand."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Invariant
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers that the probe script writes nothing there; does not establish what the session did outside the script.
**Legibility-target:** for-orchestrator-synthesis

The script writes only to `$OUT/$MODE.*` and the temp repo (`probes/probe.sh:23-25`); a negative about the session's hand actions needs the transcript (paraphrased — no quote available because claim covers absence of an action). Same as rubric C9.

**Evidence:** `probes/probe.sh:23-25`

---

## Claim 13: "The script is quoted as it ran, except that the `baseline` mode and its mention in the usage comment were added after the typed, safemode-typed and skilltool runs; the executable lines those three runs used are otherwise identical."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60` (quote at `:30-56`)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the doc quote against the saved `probe.sh` and file mtimes; does not establish the content of the pre-baseline script version, which was overwritten.
**Legibility-target:** for-author

The diff of doc lines 31-55 against the saved script is one line (`$S/script.out`):

```
< # Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed | baseline)
> # Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed)
```

So the `| baseline` in the usage comment was never in the script that ran, not even for the baseline run; it exists only in the doc's quote. Mtimes fit the rest of the note: `typed.exit` 17:27:52, `safemode-typed.exit` 17:28:23, `skilltool.exit` 17:28:27, `probe.sh` 17:28:44.98, `baseline.stderr` 17:28:45.03. The precise version: "quoted as it ran for the baseline run, except that the usage comment in the quote also lists `baseline`; the `baseline` arm was added after the other three runs." Whether the earlier three runs' lines were otherwise identical cannot be checked from files (overwritten). This is the residue of rubric A8, which 885297cd marks as addressed.

**Evidence:** `research-2026-12-15-which-code-review-runs.md:32`, `probes/probe.sh:2`, `$S/script.out`

---

## Claim 14: "`--tools` is variadic and would take a following argument as a tool name"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the help text's variadic signature; does not establish by test that a trailing prompt would be consumed.
**Legibility-target:** for-author

`claude --help`: `--tools <tools...>   Built-in tools to make available: "" for none, "default" for the default set, or tool names` (`$S/help.out`); `<tools...>` is commander's variadic form.

**Evidence:** `$S/help.out`

---

## Claim 15: Reuse weaknesses: "OUTDIR must be an absolute path, because the script changes directory before it writes; ... does not remove its temp dir ... creates the dir before checking the mode."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three stated weaknesses; does not establish that they are the only ones.
**Legibility-target:** for-author

`probes/probe.sh:6`,`:8` `cd "$T"`, `cd repo` precede `:23` `> "$OUT/$MODE.jsonl"`; `:5` `mktemp -d` precedes `:15` `case`, whose `*)` arm `exit 2`s; no `rm` in the file (paraphrased — no quote available because claim covers absence of a cleanup line).

**Evidence:** `probes/probe.sh:5-25`

---

## Claim 16: "`claude --version` inside the container: `2.1.347 (Claude Code)`. Each run's `system/init` event also reports `claude_code_version: 2.1.347`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four saved runs; does not establish the TTY probe's version (no init event).
**Legibility-target:** for-author

`$S/an.out`: `version 2.1.347` on all four runs.

**Evidence:** `$S/an.out`

---

## Claim 17: Menu probe "used Python's `pty` module ... typed `/code-rev` **without pressing Enter** ... then killed the process by its PID"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the saved `tty_probe.py`; does not establish its cwd ("in this worktree"), which is argv[1] and not recorded.
**Legibility-target:** for-author

`probes/tty_probe.py:4` `pid, fd = pty.fork()`; `:8` `os.execvp("claude", ["claude", "--strict-mcp-config"])`; `:22-23` `for ch in "/code-rev": os.write(fd, ch.encode())` (no `\r`); `:27` `os.kill(pid, signal.SIGKILL)`.

**Evidence:** `probes/tty_probe.py:1-28`

---

## Claim 18: Evidence table: envelopes `false / success / 1|1|3|0`; `cache_creation_input_tokens` 16,447 / 54,301; skilltool tool use and `Launching skill: code-review`; message "about 108.9k JSON characters"; safemode `REVIEW.md`, `git diff origin/HEAD...HEAD`, `[reasoning_extraction]`; 21 vs 61 skills; costs 0.132 / 0.465 / 0.513 / 0.061

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:70-73`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every number and quoted string in the four rows; does not establish costs as billed (they are the envelope's `total_cost_usd`).
**Legibility-target:** for-author

`$S/an.out`: `result False success 1 0.1317938` (baseline), `result False success 1 0.4653858` (typed), `result False success 3 0.512803` (skilltool), `result False success 0 0.0612158` (safemode-typed); ` tool_use {"skill": "code-review", "args": "--loop-pass"}`; skilltool user message `len(json content) 108920` (`$S/an2.out` also `compact 106483`, so "about 108.9k" fits the default serialization); `skills n 21` vs `61`. `$S/an2.out`: `git diff origin/HEAD...HEAD True`, `REVIEW.md True`; raw grep `"[reasoning_extraction]" in raw` → `True`. Typed reply contains `3 fact-check replicates plus up to 3 critics`, `--range`, `--files`, `rubric` (all `True`).

**Evidence:** `$S/an.out`, `$S/an2.out`, `probes/*.jsonl`

---

## Claim 19: "Total probe spend: about $1.17 API-equivalent"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:75`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sum of the four envelopes; does not establish the TTY probe's cost (no request was sent).
**Legibility-target:** for-author

python3: `0.1317938+0.4653858+0.512803+0.0612158` = `1.1711984`.

**Evidence:** `$S/an.out`

---

## Claim 20: Side observations: built-in "ran as a forked agent (`parent_tool_use_id: forked-command-code-review`)"; typed run "wrote fake Bash calls as text and then described a docstring that the probe's `calc.py` never had"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved transcripts; does not establish why the fork occurred.
**Legibility-target:** for-author

`$S/an.out`: safemode user event `ptu forked-command-code-review`; typed assistant text ` <invoke name="Bash"> | <parameter name="command">cd /tmp/tmp.6JoUKH9Bvf/repo && git branch -a ...`; typed reply quotes `"""Return the sum of a and b."""` while `probes/probe.sh:10` writes `def add(a, b):\n    return a + b\n` (no docstring).

**Evidence:** `$S/an.out`, `$S/an2.out`, `probes/probe.sh:10-12`

---

## Claim 21: "The other built-in review commands, `ultrareview` and `security-review`, are separate entries present in every run. Under `--safe-mode` the built-in `code-review` takes its own entry."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:79`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `slash_commands` in all four runs; does not establish presence in the `skills` list, where neither appears.
**Legibility-target:** for-author

`$S/an.out` prints `True True` for `"ultrareview" in sc, "security-review" in sc` in every run and `skills has ultra/sec (False, False)`; safemode `cr count 1`.

**Evidence:** `$S/an.out`

---

## Claim 22: Binary contains "A custom /code-review, such as one in the managed settings folder, replaced Claude Code's own, so the eval can't read its findings. Rename or remove it" and "a custom /code-review may have replaced it"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the strings' presence in the installed binary; does not establish the code path that emits them.
**Legibility-target:** for-author

`rg -a -o -c` returned `1` and `1`, exit 0 (`$S/binary.out`).

**Evidence:** `$S/binary.out`

---

## Claim 23: "Finding 4 of the drift audit ... paraphrases 2.1.346 as 'fixed the / menu running a same-name skill instead of the built-in'"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the audit file's row 4; does not establish the upstream changelog wording (no egress, as the doc says).
**Legibility-target:** for-author

`docs/working/feedback/claude-workflows upstream-drift audit.md:213`: `| 4 | Functional conflict | ... 2.1.346: fixed the / menu running a same-name skill instead of the built-in. | `skills/code-review`, called by `pr-prep` (A7) |`.

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:213`

---

## Claim 24: FP-067 "(`builtin-name-collision-disguises-missing-skill`, ref 2112dcb): the built-ins `review`/`security-review` once hid the fact that the harness skills were not installed at all"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP entry and the commit message; does not establish the commit's code changes.
**Legibility-target:** for-author

`docs/failure-patterns.md:209`: `- **FP-067** 2026-07-29 symptom:builtin-name-collision-disguises-missing-skill cause:environment-divergence fix:verify-the-artifact ref:2112dcb`. Commit 2112dcb1b body: `Two things disguised it: the built-ins `review`/`security-review` read like `code-review`/`security-reviewer``.

**Evidence:** `docs/failure-patterns.md:209`, commit `2112dcb`

---

## Claim 25: Grep "also matched FP-049 (mount ordering), FP-075, FP-076 and FP-097 (headless permissions and auth) and a table row about delimiter collisions (`docs/failure-patterns.md:76`)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated grep on this worktree's file; does not establish the "none bears on name resolution" judgment beyond the entries' symptom slugs.
**Legibility-target:** for-author

The grep returns exactly `:76` `| 4 | `delimiter-handling` | a delimiter collided ...`, `:191` FP-049 `tmpfs-mount-order-shadows-bind-hiding-script`, `:209` FP-067, `:217` FP-075 `headless-session-denied-write...`, `:218` FP-076 `headless-read-confined-to-cwd...`, `:239` FP-097 `bare-headless-mode-ignores-oauth-token`.

**Evidence:** `docs/failure-patterns.md:76,191,209,217,218,239`

---

## Claim 26: "No statement in `guides/` or `docs/` (outside `docs/decisions/`) says the built-in wins. The drift audit's assumption A7 ('Harness skill names (e.g. code-review) don't collide with built-in or bundled commands')"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers an `rg` for "built-in ... wins/runs" phrasings plus the A7 quote; does not establish absence under every possible phrasing.
**Legibility-target:** for-author

The audit at `:147-148`: `A7 Harness skill names (e.g. code-review) don't collide with built-in or` / `bundled commands.` The rg over `guides docs` (excluding decisions, reviews) hit only the brief's conditional sentences and this doc (paraphrased — no quote available because claim covers absence of matching statements).

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:147-148`

---

## Claim 27: Rubric is `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and the naming rule; does not establish the rubric's content beyond Claim 33.
**Legibility-target:** for-author

The file exists at HEAD. `~/.claude/skills/code-review/references/rubric.md:9-11`: `docs/reviews/code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md ... where <branch-slug> is the branch name with / replaced by -`; branch `research/which-code-review-runs` → `research-which-code-review-runs`.

**Evidence:** `~/.claude/skills/code-review/references/rubric.md:9-11`

---

## Claim 28: "the committed review artifacts are in the harness skill's format (k=1/k=3 fact-check replicates, a red/amber/green rubric with a `Fact-check runs:` line), which the built-in does not produce"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the artifacts' format and the built-in prompt's lack of those terms; does not establish which skill produced them (Claim 10b).
**Legibility-target:** for-author

Rubric `:2` `Fact-check runs: 1, 3`; reports `-i1.md` (k=1) and `-final-r1/r2/r3.md` (k=3) exist. The built-in prompt contains neither `code-fact-check` nor `# Code Review Orchestrator` (`$S/an2.out`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-7`, `$S/an2.out`

---

## Claim 29: Dev-cycle lines: A3 close-out "for the user-level skill against the built-in, with no project-level `code-review` skill or command present"; skilltool recheck "costs about $0.5"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:113-114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the Scope paragraph (`:13`) and the skilltool cost; does not establish the dev cycle's acceptance.
**Legibility-target:** for-author

`:113` carries the same two qualifiers as `:13` (`covers the user-level skill against the built-in, from a directory with no project-level ...`); skilltool `total_cost_usd 0.512803` (`$S/an.out`).

**Evidence:** `research-2026-12-15-which-code-review-runs.md:13,113-114`, `$S/an.out`

---

## Claim 30: Brief Status `open` → `done`

**Location:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-line diff (commit acf02de3); does not establish the brief's step completion beyond the research doc's existence.
**Legibility-target:** for-author

`-Status: open` / `+Status: done`.

**Evidence:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`

---

## Claim 31: Commit messages 02f2e135, 68c17114, ade71329: "Live probes (typed /code-review headless, Skill tool, TUI menu, and a --safe-mode control)"; "Fact-check k=1 and security critic; 7 amber doc findings, 6 advisory"; "Fact-check k=3 (0 Incorrect) and security critic; 2 amber doc wording findings (A8, A9) and 4 advisory"

**Location:** commits `02f2e135`, `68c17114`, `ade71329`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers counts against the rubric at each commit and the merged report's summary; does not establish the critics' content.
**Legibility-target:** for-author

Rubric at 68c17114: `7 amber item(s)`, rows A1-A7 and C1-C6. Merged report at ade71329 `:9`: `**Summary:** 0 Incorrect, 0 Stale, 2 Mostly accurate, 3 Unverifiable`; rubric adds A8, A9 and C7-C10. Saved probes cover typed, skilltool, safemode-typed and TTY.

**Evidence:** `git show 68c17114:docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`, `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final.md:9`

---

## Claim 32: Commit f37de4b8 "address loop pass 1 findings A1-A7, C1-C6"; commit 885297cd "address confirming-pass findings A8, A9, C7, C8"

**Location:** commits `f37de4b8`, `885297cd`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each named row against the doc diff of that commit; does not establish the rubric's later status updates.
**Legibility-target:** for-author

Addressed in the doc: A1 (`:79` registry sentence), A2 (`:109` path), A3 (`:5`), A4 (`:11`), A5 (`:18` `6,912`), A6 (`:20`), A7 (`:93`), C2/C3 (`:60`, noted rather than edited, as the commit body says), C4 (`:13`), C5 (`:58`), C6 (`:77`); A9 (`:72` `about 108.9k`), C7 (`:113`), C8 (`:109` `That evidence is the orchestrating session's Skill tool results`). Two looser cases: f37de4b8's only change for C1 was `The loaded text` → `In each, the loaded text` (no new evidence; the rubric records C1 as `Carried to C8`, not Fixed); and 885297cd's A8 fix leaves the usage-comment residue in Claim 13.

**Evidence:** `git diff 02f2e135 f37de4b8`, `git diff f37de4b8 885297cd` (research doc), rubric `:38`

---

## Claim 33: Rubric header lines and row statuses consistent with the commits

**Location:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-48`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `Commit:`, `Fact-check runs:`, pass attributions and Status cells against branch history; does not establish the rubric's tiering judgments.
**Legibility-target:** for-orchestrator-synthesis

Consistent: `:1` `Commit: acf02de3` and `:7` `Pass 2 (confirming, acf02de3)`, the commit reviewed before ade71329; `:2` `Fact-check runs: 1, 3` (k=1 pass 1, k=3 pass 2); A1-A7 `Fixed (f37de4b8)` match that commit's diff. Not current at HEAD: A8, A9 (`🟡 Open`) and C7, C8 (`🟢 Open`) are addressed by 885297cd but still read Open, as expected before this pass updates them. C2/C3 read `Fixed (f37de4b8)` though the script was only annotated, not changed (commit body: `probe script kept as it ran, weaknesses noted rather than edited`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-2,7,29-30,39-40,45-46`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-15-which-code-review-runs.md:13`): nothing tracked, but the main checkout `/workspace` (parent of every worktree) has an empty, gitignored `.claude/commands/`; say "no tracked `.claude/skills/` or `.claude/commands/`, and the ignored one in the main checkout is empty".
- **Claim 13** (`:60`, `:32`): the quote's usage comment lists `| baseline`, but the saved script's comment never did, even for the baseline run; the A8 fix still overstates "quoted as it ran".
- **Claim 32** (commits f37de4b8, 885297cd): C1 was reworded, not resolved (rubric: Carried to C8); A8 residue as in Claim 13.
- **Claim 33** (rubric): A8/A9/C7/C8 still Open at HEAD (update on this pass); C2/C3 marked Fixed though only documented.

### Unverifiable
- **Claim 10b** (`:20`, `:109`): the review passes' Skill tool results are only in the orchestrating session's transcript (rubric C8).
- **Claim 12b** (`:28`): "nothing written into `~/.claude/` by hand" needs the session transcript (rubric C9).

## Goal-Alignment Note

The PR's goal is a trustworthy verdict on which `code-review` each call path reaches on 2.1.347. Every load-bearing number and string behind that verdict (token delta, byte counts, envelopes, registry counts, loaded-text markers, safe-mode control, TTY screen, binary strings) checks out against the saved artifacts, and the scope qualifier now carries through to the dev-cycle line. The open items are wording: Claim 13's residue, which is A8 again, and Claim 5's untracked empty `.claude/commands/` in `/workspace`. That directory does not change the verdict, but a later project-level-precedence recheck should know it exists in the parent of the worktrees. Neither affects the "harness wins" conclusion.
