Commit: acf02de3

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-which-code-review-runs (branch research/which-code-review-runs)
**Scope:** `git diff main...HEAD` — claims in `docs/working/research-2026-12-15-which-code-review-runs.md`, the Status line of `docs/working/briefs/2026-12-15-which-code-review-runs.md`, the rubric header lines, and the four branch commit messages (`git log main..HEAD`). Final confirming pass, replicate r1 of k=3.
**Checked:** 2026-12-14
**Total claims checked:** 31
**Summary:** 28 verified, 1 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The logged patterns closest to this diff are miscounted numbers in docs and commit messages (e.g. "the fast suite (2481 ok)" vs 2435, line 33). Every number in the doc was therefore recomputed from the saved probe outputs; none matches a logged pattern.

Probe artifacts: `PROBES` = `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/probes/`. Analysis scripts: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-which-code-review-runs/review2/code-fact-check-report-2026-12-14-which-code-review-runs-final-r1/{an.py,an2.py}` (read-only JSON parsing of the `.jsonl` files; their output is summarised below, not saved, so claims that rest on them are tagged static-with-parse, see each claim's mode).

---

## Claim 1: "Status: done"

**Location:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the diff's only change to the brief is `Status: open` → `Status: done`; does not establish that the brief's success criteria are all met (that is the rest of this report).
**Legibility-target:** for-author

`git diff main...HEAD -- docs/working/briefs/` shows exactly `-Status: open` / `+Status: done` (paraphrased — no quote available because the evidence is diff output, not a file line).

**Evidence:** `docs/working/briefs/2026-12-15-which-code-review-runs.md:1`

---

## Claim 2: "Branch: research/which-code-review-runs, from 456a58f6"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:4`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the merge base of HEAD with main; does not establish anything about main's later commits.
**Legibility-target:** for-author

`git merge-base main HEAD` returns `456a58f6…` (paraphrased — no quote available because the evidence is git command output).

**Evidence:** `docs/working/research-2026-12-15-which-code-review-runs.md:4`

---

## Claim 3: "roadmap item filed under Now (In flight since this brief), triage … item A3 (drift audit finding 4)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the item's roadmap section history, the triage A3 entry and its tie to finding 4; does not establish the roadmap's state after this branch lands.
**Legibility-target:** for-author

On main the item sits under `## In flight` (`docs/roadmap.md:46-48`: "**Agent: which `code-review` runs, the harness skill or the built-in?** (filed 2026-12-14, triage A3)"). Walking the roadmap's history, it is under `## Now` at c32b1c9c and earlier and under `## In flight` from dfcea810 (paraphrased — no quote available because the evidence is a loop over `git show <c>:docs/roadmap.md`). Triage line `docs/working/triage-2026-12-14-duet-audits.md:56` reads "**A3 · Does the harness `code-review` or the built-in `/code-review` win?** ([D4], …)", and the drift audit's row 4 (`…upstream-drift audit.md:213`) is the code-review collision row.

**Evidence:** `docs/roadmap.md:46-48`, `docs/working/triage-2026-12-14-duet-audits.md:56`, `docs/working/feedback/claude-workflows upstream-drift audit.md:213`

---

## Claim 4: "On Claude Code 2.1.347 … `~/.claude/skills` is a symlink to the root-owned `/opt/claude-workflows/skills/`" (also line 64: version and `claude_code_version: 2.1.347` in every init event)

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`, `:64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed CC version, the symlink target and its ownership, and the init events' version field; does not establish that the version will not auto-update later.
**Legibility-target:** for-author

`claude --version` → `2.1.347 (Claude Code)`; `ls -ld` → `/home/node/.claude/skills -> /opt/claude-workflows/skills` and `dr-xr-xr-x 1 root root … /opt/claude-workflows/skills`. Each of the four `PROBES/*.jsonl` init events carries `claude_code_version` 2.1.347 (paraphrased — no quote available because these are command outputs, captured inline in this session; cwd the worktree, exit 0, 2026-12-14).

**Evidence:** `PROBES/baseline.jsonl`, `PROBES/typed.jsonl`, `PROBES/skilltool.jsonl`, `PROBES/safemode-typed.jsonl` (init events)

---

## Claim 5: "Its own registry shows only one `code-review`" / "In none of these runs does `slash_commands` or `skills` list `code-review` twice"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:11`, `:79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four saved init events; does not establish registry behaviour with project-level skills present (the doc scopes that out at :13).
**Legibility-target:** for-author

Parsing each init event: `code-review` count is 1 in `slash_commands` and 1 in `skills` in all four runs (paraphrased — no quote available because the evidence is a JSON parse of `PROBES/*.jsonl`, an.py).

**Evidence:** `PROBES/*.jsonl` init events

---

## Claim 6: "This repo has no `.claude/skills/` or `.claude/commands/` today … (constraint H1: a gate's logic runs from a copy the change cannot edit)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the worktree at HEAD and the H1 text on main; does not establish that no other checkout or branch carries such a directory.
**Legibility-target:** for-author

`ls -d .claude/skills .claude/commands` → "No such file or directory" for both; `git ls-tree main .claude/` is empty. `docs/constraints.md:3` (identical on main): "H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit (the root-owned image payload or the host)…" — the doc's paraphrase is faithful.

**Evidence:** `docs/constraints.md:3`

---

## Claim 7: "(a) Skill tool … loaded text opens `Base directory for this skill: /home/node/.claude/skills/code-review` and contains `# Code Review Orchestrator`. It does not contain `REVIEW.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:17`, `:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skilltool run's tool_use input, tool result and following synthetic user message, including the "108,918 JSON characters" figure; does not establish behaviour of the skill after loading.
**Legibility-target:** for-author

In `PROBES/skilltool.jsonl` the assistant tool_use is `"name": "Skill", "input": {"skill": "code-review", "args": "--loop-pass"}`, the result is `"content": "Launching skill: code-review"`, and the next user text begins `Base directory for this skill: /home/node/.claude/skills/code-review\n\n## Dependencies`. That text contains `# Code Review Orchestrator` (True) and not `REVIEW.md` (False). `json.dumps` of that content block is 108,918 characters (paraphrased — no quote available because the length is a computed value; raw text is 104,976 chars).

**Evidence:** `PROBES/skilltool.jsonl` (events 3–4)

---

## Claim 8: "Typing `/code-review` adds 37,854 input tokens over a baseline prompt. That matches the 106,292-byte harness SKILL.md (2.81 bytes per token). The built-in's prompt is 6,912 bytes, about 2.5k tokens."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:18`, `:70-71`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and each source number; does not establish that the delta is solely the skill text (the inference is the doc's, and is consistent).
**Legibility-target:** for-author

Result events: baseline `cache_creation_input_tokens` 16447, typed 54301; 54301 − 16447 = 37,854. `wc -c ~/.claude/skills/code-review/SKILL.md` → `106292`; 106292 / 37854 = 2.808. The safemode-typed expanded user text is 6,912 UTF-8 bytes (6,876 chars); 6912 / 2.81 ≈ 2,460 tokens (python3; paraphrased — no quote available because these are computed values, cwd PROBES, exit 0, 2026-12-14).

**Evidence:** `PROBES/baseline.jsonl`, `PROBES/typed.jsonl`, `PROBES/safemode-typed.jsonl` (result / user events), `/home/node/.claude/skills/code-review/SKILL.md`

---

## Claim 9: "(b') Typing `/code-rev` in the TUI lists one `/code-review` entry, and its description is the harness skill's"; the probe typed without Enter and killed by PID

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:19`, `:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the saved screen capture and the probe script; does not establish the probe's cwd (passed as argv, not recorded) or menu behaviour with project-level skills.
**Legibility-target:** for-author

ANSI-stripped `PROBES/tty.raw.after` shows `❯ /code-review … Orchestrate a full code review: code-fact-check, then security, performance, API-consistency and diff-selected critics in` (drawn twice — a redraw of the same single entry; no second `/code-review` entry). That matches `SKILL.md` `description:` "Orchestrate a full code review: code-fact-check, then security, performance, API-consistency and diff-selected critics in parallel…". `PROBES/tty_probe.py` writes only `for ch in "/code-rev": os.write(fd, ch.encode())` (no `\r`), then `os.kill(pid, signal.SIGKILL)`, and execs `["claude", "--strict-mcp-config"]`.

**Evidence:** `PROBES/tty.raw.after`, `PROBES/tty_probe.py:1-31`, `/home/node/.claude/skills/code-review/SKILL.md` (description)

---

## Claim 10: "(c) `pr-prep.md` (lines 181 and 259) tells an agent to run `/code-review --loop-pass`; `review-fix-loop.md` defers to the code-review skill and names no call of its own."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:20`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two workflow files at HEAD; does not establish what call an agent actually makes (that inference is the doc's, backed by claim 7).
**Legibility-target:** for-author

`workflows/pr-prep.md:181`: "- **Code review** (`/code-review --loop-pass`) — multi-critic structural review…"; `workflows/pr-prep.md:259`: "Run `/code-review --loop-pass --range <sha>..HEAD`…". `grep -n 'code-review\|loop-pass' workflows/review-fix-loop.md` hits only links to the skill and its references (e.g. `:8` "The code-review skill owns … `--loop-pass`"); no `/code-review` invocation (paraphrased — no quote available because the claim is about absence of a matching grep line).

**Evidence:** `workflows/pr-prep.md:181`, `workflows/pr-prep.md:259`, `workflows/review-fix-loop.md:8`

---

## Claim 11: "Control: under `--safe-mode` … the same typed `/code-review` expands to the built-in prompt. That prompt begins ``high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings``, contains `REVIEW.md`, and has neither `# Code Review Orchestrator` nor `code-fact-check`." Also the table row's `git diff origin/HEAD...HEAD`.

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:22`, `:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the expanded user message in the safemode-typed run; does not establish what the built-in would have produced (the model reply was blocked).
**Legibility-target:** for-author

The safemode user text begins `` `high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings` ``; membership tests: `REVIEW.md` True, `git diff origin/HEAD...HEAD` True, `# Code Review Orchestrator` False, `code-fact-check` False (paraphrased — no quote available because these are substring tests run by an2.py). `claude --help` confirms `--safe-mode` disables "skills, installed plugins, … custom commands".

**Evidence:** `PROBES/safemode-typed.jsonl` (user event with `parent_tool_use_id: forked-command-code-review`)

---

## Claim 12: Method paragraph: fresh `mktemp -d` + `cd` with abort, throwaway repo with one commit plus one uncommitted edit, `timeout 300`, the listed flags, no `--bare`, tool lists per mode, temp dirs removed afterwards

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the saved probe.sh and the four temp dirs recorded in `*.exit`; does not establish that nothing else under `~/.claude` changed (the doc itself says CC's start-up bookkeeping cannot be avoided).
**Legibility-target:** for-author

`PROBES/probe.sh` has `T=$(mktemp -d) || exit 1` / `cd "$T" || exit 1`, `common=(-p --output-format stream-json --verbose --no-session-persistence --strict-mcp-config --max-budget-usd 1)`, `timeout 300 claude "${args[@]}"`, `--tools ""` for typed/safemode-typed/baseline and `--tools "Skill"` for skilltool, and no `--bare`. The four `tmp=` dirs in `PROBES/*.exit` (`/tmp/tmp.LC1YDRVk0e` etc.) no longer exist (`ls -d` → "No such file or directory").

**Evidence:** `PROBES/probe.sh:4-55`, `PROBES/*.exit`

---

## Claim 13: "The script is quoted as it ran." (and commit f37de4b8 Notes: "probe script kept as it ran")

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:30-56`, `:60`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a line diff of the quoted block against the saved `PROBES/probe.sh`; does not establish that the saved file is byte-identical to the one executed (it is the only copy).
**Legibility-target:** for-author

`diff <(quoted block) PROBES/probe.sh` (cwd the worktree, exit 1, 2026-12-14) reports one difference, in the usage comment only:

```
< # Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed | baseline)
---
> # Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed)
```

All executable lines match. The quoted copy adds `| baseline` to the comment; precise wording would be "quoted as it ran, except the usage comment now lists `baseline`". The line was already so in 02f2e135, so f37de4b8 did not introduce it.

**Evidence:** `docs/working/research-2026-12-15-which-code-review-runs.md:32`, `PROBES/probe.sh:2`

---

## Claim 14: "The prompt goes in on stdin … because `--tools` is variadic and would take a following argument as a tool name."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that `--tools` is declared variadic in 2.1.347's help; does not establish the parse outcome by running it (doing so would start a session).
**Legibility-target:** for-author

`claude --help` (exit 0, 2026-12-14): `--tools <tools...>   Built-in tools to make available: "" for none…`. The `<tools...>` form is commander's variadic syntax.

**Evidence:** `claude --help` output (line 260 of help text)

---

## Claim 15: "OUTDIR must be an absolute path, because the script changes directory before it writes; and the script does not remove its temp dir …, and it creates the dir before checking the mode."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three stated weaknesses; does not establish that these are the only weaknesses.
**Legibility-target:** for-author

`:35-38` `T=$(mktemp -d)` … `cd repo` precede `:45` `case "$MODE" in` and `:53` `> "$OUT/$MODE.jsonl"` (relative OUT resolves inside `$T/repo`); no `rm` appears anywhere in the script (paraphrased — no quote available because the latter is an absence-of-code claim).

**Evidence:** `docs/working/research-2026-12-15-which-code-review-runs.md:35-55`

---

## Claim 16: Evidence table — envelopes (false/success/1, false/success/1, false/success/3, false/success/0), `cache_creation_input_tokens` 16,447 / 54,301, costs 0.132 / 0.465 / 0.513 / 0.061, `code-review` in `slash_commands` once, 21 skills vs 61

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:68-73`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every cell's number against the result and init events; does not establish the API-equivalent cost basis.
**Legibility-target:** for-author

Result events: baseline is_error False / success / 1 / 0.1317938 / ccit 16447; typed False / success / 1 / 0.4653858 / 54301; skilltool False / success / 3 / 0.512803; safemode-typed False / success / 0 / 0.0612158. Init `skills` length 61 in the three normal runs, 21 under safe mode (paraphrased — no quote available because these are fields from a JSON parse, an.py). Baseline reply `OK` ✓.

**Evidence:** `PROBES/*.jsonl` (init and result events)

---

## Claim 17: "The reply uses vocabulary found only in the harness skill: '3 fact-check replicates plus up to 3 critics', '`--range`/`--files`', 'rubric'."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers presence in the typed reply and in the harness SKILL.md, absence in the built-in prompt; does not establish the phrase is verbatim in SKILL.md (it is the model's wording of skill content).
**Legibility-target:** for-author

Typed result text contains "A full run means 3 fact-check replicates plus up to 3 critics", "(or pass `--range`/`--files calc.py`)" and "incomplete rubric". The harness SKILL.md has `replicate` (73 lines), `--range` (6), `--files` (5), `rubric` (68); the built-in prompt has none of `rubric`, `--range`, `--files`, `critics`, `fact-check replicates` (paraphrased — no quote available because these are grep counts and substring tests).

**Evidence:** `PROBES/typed.jsonl` (result), `/home/node/.claude/skills/code-review/SKILL.md`

---

## Claim 18: "The model's reply was then blocked by an API safeguard (`[reasoning_extraction]`), so `num_turns` is 0 even though `is_error` is false."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the result event of the safemode run; does not establish why the safeguard fired.
**Legibility-target:** for-author

Result text: "API Error: Opus 5.5's safeguards flagged this message … Details: `[reasoning_extraction]`", with `"is_error": false, … "num_turns": 0`.

**Evidence:** `PROBES/safemode-typed.jsonl` (result event)

---

## Claim 19: "Total probe spend: about $1.17 API-equivalent"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:75`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sum of the four `total_cost_usd`; does not include the TTY probe (no model call) or this review's own spend.
**Legibility-target:** for-author

Sum = 1.1711984 (python3 in an2.py, exit 0, 2026-12-14; paraphrased — no quote available because it is a computed value).

**Evidence:** `PROBES/*.jsonl` (result events)

---

## Claim 20: Side observations — built-in ran as a forked agent (`parent_tool_use_id: forked-command-code-review`); typed run wrote fake Bash calls as text and described a docstring `calc.py` never had

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both observations against the saved events and the probe's file content; does not establish anything about the forked agent's own run (its task notification reports `status: failed`, consistent with the safeguard block).
**Legibility-target:** for-author

Safemode user event carries `ptu forked-command-code-review` and a `task_started` event with `"subagent_type": "general-purpose"`. Typed assistant text: `<invoke name="Bash">\n<parameter name="command">cd /tmp/tmp.6JoUKH9Bvf/repo && git branch -a …`, and the reply's diff shows `"""Return the sum of a and b."""`, whereas probe.sh writes only `printf 'def add(a, b):\n    return a + b\n'` (`PROBES/probe.sh:40`).

**Evidence:** `PROBES/safemode-typed.jsonl`, `PROBES/typed.jsonl`, `PROBES/probe.sh:40-42`

---

## Claim 21: "The other built-in review commands, `ultrareview` and `security-review`, are separate entries present in every run. Under `--safe-mode` the built-in `code-review` takes its own entry."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four init events' `slash_commands`; does not establish whether `ultrareview`/`security-review` are themselves built-ins vs. something else beyond their presence in safe mode.
**Legibility-target:** for-author

`ultrareview` and `security-review` are in `slash_commands` in all four runs (True ×4), and the safemode init lists `code-review` once among 57 slash commands, with the expansion being the built-in prompt (claim 11) (paraphrased — no quote available because these are JSON membership tests, an.py).

**Evidence:** `PROBES/*.jsonl` init events

---

## Claim 22: The 2.1.347 binary contains "A custom /code-review, such as one in the managed settings folder, replaced Claude Code's own, so the eval can't read its findings. Rename or remove it" and "a custom /code-review may have replaced it"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers presence of both strings verbatim; does not establish the code path that emits them.
**Legibility-target:** for-author

`timeout 120 rg -a -o -F "<string>" /usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe` (exit 0, 2026-12-14) printed each string verbatim.

**Evidence:** `/usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe`

---

## Claim 23: "Finding 4 of the drift audit … paraphrases 2.1.346 as 'fixed the / menu running a same-name skill instead of the built-in'."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the audit row's wording; does not establish the upstream changelog line (no egress; the doc says so).
**Legibility-target:** for-author

`…upstream-drift audit.md:213`: "| 4 | Functional conflict | … 2.1.346: fixed the / menu running a same-name skill instead of the built-in. | `skills/code-review`, called by `pr-prep` (A7) |".

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:213`

---

## Claim 24: "FP-067 (`builtin-name-collision-disguises-missing-skill`, ref 2112dcb): the built-ins `review`/`security-review` once hid the fact that the harness skills were not installed at all"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP row and the commit's description; does not establish the lesson's application beyond this unit.
**Legibility-target:** for-author

`docs/failure-patterns.md:209`: "- **FP-067** 2026-07-29 symptom:builtin-name-collision-disguises-missing-skill cause:environment-divergence fix:verify-the-artifact ref:2112dcb". Commit 2112dcb body: "`claude -p` listed only Claude Code built-ins, none of the repo's 25 skills. Two things disguised it: the built-ins `review`/`security-review` read like `code-review`/`security-reviewer`…".

**Evidence:** `docs/failure-patterns.md:209`, commit 2112dcb

---

## Claim 25: The grep "also matched FP-049 (mount ordering), FP-075, FP-076 and FP-097 (headless permissions and auth) and a table row about delimiter collisions (`docs/failure-patterns.md:76`)"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the complete match set of the quoted grep; does not establish relevance judgments beyond reading each row.
**Legibility-target:** for-author

Running the quoted `grep -inE …` (cwd worktree, exit 0, 2026-12-14) returns exactly lines 76 (`| 4 | \`delimiter-handling\` | a delimiter collided…`), 191 (FP-049 `tmpfs-mount-order-shadows-bind…`), 209 (FP-067), 217 (FP-075 `headless-session-denied-write…`), 218 (FP-076 `headless-read-confined…`), 239 (FP-097 `bare-headless-mode-ignores-oauth-token`).

**Evidence:** `docs/failure-patterns.md:76`, `:191`, `:209`, `:217-218`, `:239`

---

## Claim 26: Drift audit assumption A7 ("Harness skill names (e.g. code-review) don't collide with built-in or bundled commands")

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted text; does not establish the "no statement in guides/ or docs/ says the built-in wins" sweep (not re-run in full).
**Legibility-target:** for-author

`…upstream-drift audit.md:147-148`: " A7 Harness skill names (e.g. code-review) don't collide with built-in or / bundled commands." — matches the quote across the line wrap.

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:147-148`

---

## Claim 27a: "The rubric is `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and the naming rule (review date + branch with `/`→`-`); does not establish rubric content state.
**Legibility-target:** for-author

The file exists in the diff. `~/.claude/skills/code-review/references/rubric.md:9-11`: "Save this as `docs/reviews/code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md` … where `<branch-slug>` is the branch name with `/` replaced by `-`." Branch `research/which-code-review-runs` → `research-which-code-review-runs`; date 2026-12-14 matches the rubric's `**Reviewed:** 2026-12-14`.

**Evidence:** `/home/node/.claude/skills/code-review/references/rubric.md:9-11`, `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:4`

---

## Claim 27b: "Each review pass … was a run of the Skill tool with `code-review`. In each, the loaded text opened `Base directory for this skill: …` and contained `# Code Review Orchestrator`, so the passes ran the harness skill" (also line 20: "This loop's own review passes went that way")

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`, `:20`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond plausibility; does not establish what the orchestrating session's Skill tool returned on either pass.
**Legibility-target:** for-author

No committed artifact records a pass's Skill tool result: `grep -c 'Base directory'` is 0 in the rubric and the security review, and the 3 hits in the pass-1 fact-check report (e.g. `…-i1.md:92`, `:102`) concern the probe output, not the review session; claim 24b at `…-i1.md:434` already marked this Unverifiable. Indirect support: the pass-1 rubric has the harness format (Legibility-target, Considered overrides, Composition check), which the built-in prompt does not mention (paraphrased — no quote available because this is an inference across the rubric template and the built-in prompt). Verifying needs the orchestrating session's transcript of each Skill call.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`, `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-i1.md:434`

---

## Claim 28: "the `skilltool` probe above. It costs about $0.5"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:114`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the measured cost of the one run; does not establish future cost.
**Legibility-target:** for-author

skilltool `total_cost_usd` 0.512803 (paraphrased — no quote available because it is a JSON field, an.py).

**Evidence:** `PROBES/skilltool.jsonl` (result)

---

## Claim 29: Rubric header "Commit: 02f2e135" / "Fact-check runs: 1"; commit 68c17114 "Fact-check k=1 and security critic; 7 amber doc findings, 6 advisory. … performance and API-consistency critics gated off (copy-only diff)."

**Location:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-2`; commit 68c17114
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers header lines and row counts against the branch commits; does not re-review the pass-1 findings themselves.
**Legibility-target:** for-author

Pass 1 reviewed 02f2e135, the only content commit before 68c17114 (`git log main..HEAD`); the rubric reports `(k=1)` and one security review. Rows A1–A7 (7 🟡) and C1–C6 (6 🟢); the Skipped Core Critics table lists performance-reviewer and api-consistency-reviewer with "copy-only diff" / "no public surface touched" (paraphrased — no quote available because this is a row count across tables).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:1-2`, `:17-25`, `:31-38`, `:57-60`

---

## Claim 30a: Commit f37de4b8 "address loop pass 1 findings A1-A7, C2-C6" (the 12 rows other than C1)

**Location:** commit f37de4b8
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the HEAD doc text resolves each named row; does not establish that the rubric Status cells were updated (they still read `Open` at HEAD; marking is the next pass's job per pr-prep 3d.2).
**Legibility-target:** for-author

A1 → `:79` ("separate entries … takes its own entry"); A2 → `:109` path (claim 27a); A3 → `:5` (claim 3); A4 → `:11` (claim 4); A5 → `:18` "6,912 bytes" (claim 8); A6 → `:20` (claim 10); A7 → `:93` (claim 25); C2/C3 → `:60` (claim 15); C4 → `:13` (claim 6); C5 → `:58` "so both see the same cwd and their token counts compare fairly"; C6 → `:77` (claim 20).

**Evidence:** `docs/working/research-2026-12-15-which-code-review-runs.md:5`, `:11`, `:13`, `:18`, `:20`, `:58`, `:60`, `:77`, `:79`, `:93`, `:109`

---

## Claim 30b: Commit f37de4b8 addresses C1 ("confirm from each pass's Skill tool result")

**Location:** commit f37de4b8; `docs/working/research-2026-12-15-which-code-review-runs.md:109`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the text was reworded to past tense; does not establish that the confirmation C1 asked for was performed.
**Legibility-target:** for-author

The section now states the outcome as observed, but no artifact on the branch carries the Skill tool result it cites (see claim 27b). Verifying needs the orchestrating session's tool result.

**Evidence:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`

---

## Claim 31: Commit 02f2e135 "Live probes (typed /code-review headless, Skill tool, TUI menu, and a --safe-mode control) show every call path reaches the harness skill; the built-in exists but the user skill hides it."

**Location:** commit 02f2e135
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the probe artifacts (claims 7–11); does not establish precedence with project-level skills (the doc's later scope note at `:13` narrows this).
**Legibility-target:** for-author

Backed by claims 7, 8, 9, 11 and 21 (paraphrased — no quote available because this summarises verdicts elsewhere in this report).

**Evidence:** `PROBES/*.jsonl`, `PROBES/tty.raw.after`

---

## Claims Requiring Attention

### Mostly Accurate
- **Claim 13** (`docs/working/research-2026-12-15-which-code-review-runs.md:32`, `:60`; commit f37de4b8 Notes): the quoted script's usage comment adds `| baseline`, which the saved `probe.sh` lacks; all executable lines match. Either drop `| baseline` from the comment or say "quoted as it ran, usage comment updated".

### Unverifiable
- **Claim 27b** (`docs/working/research-2026-12-15-which-code-review-runs.md:109`, `:20`): that each review pass loaded the harness skill rests on no committed artifact; needs the orchestrating session's Skill tool results.
- **Claim 30b** (commit f37de4b8): whether C1's requested confirmation was performed; same blocker as 27b.

## Goal-Alignment Note

The branch's goal is to establish, with artifacts, which `code-review` each call path reaches on CC 2.1.347. Every load-bearing claim for the verdict (paths a, b, b', c, and the safe-mode control) checks out against the saved probe outputs, the binary and the repo files, and the pass-1 findings A1–A7 and C2–C6 are resolved in the doc text. The remaining gaps do not touch the verdict: one comment line in the "quoted as it ran" script differs, and the self-referential claim about this loop's own review passes cannot be confirmed from files. The rubric's Status cells still read `Open` for all 13 rows; that is the confirming pass's job to mark, not a doc error.
