# Research: which `code-review` runs, the harness skill or the built-in?

Date: 2026-12-14 (build loop for `docs/working/briefs/2026-12-15-which-code-review-runs.md`, dispatch 1)
Branch: research/which-code-review-runs, from 456a58f6
Motive: roadmap item filed under Now (In flight since this brief), triage `docs/working/triage-2026-12-14-duet-audits.md` item A3 (drift audit finding 4).

Reproduction: `probe.sh OUTDIR typed|skilltool|safemode-typed|baseline` (script under "Method" below), then read the `system/init`, `user` and `result` events of `OUTDIR/MODE.jsonl`.

## Verdict

On Claude Code **2.1.347**, the version in the container today, **every call path reaches the harness skill** (`~/.claude/skills/code-review/SKILL.md`; `~/.claude/skills` is a symlink to the root-owned `/opt/claude-workflows/skills/`). Claude Code's built-in `/code-review` does exist in this version, but the user-level skill of the same name hides it everywhere that was checked. Its own registry shows only one `code-review`.

Scope of that verdict: it covers the user-level skill against the built-in, from a directory with no project-level `.claude/skills/code-review` or `.claude/commands/code-review.md`. What wins when a checkout carries a project-level skill or command of that name was not probed. This repo has no `.claude/skills/` or `.claude/commands/` today, so its worktrees are covered by the probed case. Even so, the verdict does not settle precedence for review gates in general (constraint H1: a gate's logic runs from a copy the change cannot edit).

| Path | Resolves to | Observable that only the harness skill produces |
|---|---|---|
| (a) Skill tool called with `code-review` | harness skill | The tool's loaded text opens `Base directory for this skill: /home/node/.claude/skills/code-review` and contains `# Code Review Orchestrator`. It does not contain `REVIEW.md`. |
| (b) `/code-review` typed into a headless `claude -p` | harness skill | Typing `/code-review` adds 37,854 input tokens over a baseline prompt. That matches the 106,292-byte harness SKILL.md (2.81 bytes per token). The built-in's prompt is 6,912 bytes, about 2.5k tokens. |
| (b') `/code-review` in the interactive `/` menu (not in the brief; probed because of the 2.1.346 menu change) | harness skill | Typing `/code-rev` in the TUI lists one `/code-review` entry, and its description is the harness skill's ("Orchestrate a full code review: code-fact-check, ..."). |
| (c) The call that `workflows/pr-prep.md` and `workflows/review-fix-loop.md` make | harness skill (same as (a)) | `pr-prep.md` (lines 181 and 259) tells an agent to run `/code-review --loop-pass`; `review-fix-loop.md` defers to the code-review skill and names no call of its own. An agent cannot type a slash command. It invokes the Skill tool, which is path (a). This loop's own review passes went that way and loaded the harness skill (see "Review passes in this unit"). |

Control: under `--safe-mode`, which turns off user skills, the same typed `/code-review` expands to the **built-in** prompt. That prompt begins ``high effort → 4 inline angles (bugs + conventions) → dedup (no verify) → ≤10 findings``, contains `REVIEW.md`, and has neither `# Code Review Orchestrator` nor `code-fact-check`. So the built-in is present in 2.1.347, and the probes above can tell the two apart.

The built-in does not win on any path, so **this unit asks the owner nothing**. No rename is proposed.

## Method

Every live call ran from a fresh `mktemp -d` directory, entered with `cd` in the same script, which aborts if either step fails. Inside it the script creates a throwaway git repo: one commit of `calc.py` plus one uncommitted edit to it. Each call runs under `timeout 300` with `--no-session-persistence --strict-mcp-config --max-budget-usd 1` and stream-JSON output. None passes `--bare`. Each gets the fewest tools it needs: `--tools ""` for the typed and baseline runs, `--tools "Skill"` for the Skill-tool run. Each run is judged by its JSON envelope (`is_error`, `subtype`, `num_turns`). The temp dirs were removed afterwards. Nothing was written into `~/.claude/` by hand. Claude Code's own start-up bookkeeping (for example `.claude.json`) cannot be avoided without moving the config dir, and that would drop both auth and the user skills under test.

```bash
#!/usr/bin/env bash
# Usage: probe.sh OUTDIR MODE   (MODE: typed | skilltool | safemode-typed | baseline)
set -u
OUT=$1; MODE=$2
T=$(mktemp -d) || exit 1
cd "$T" || exit 1
git init -q repo || exit 1
cd repo || exit 1
git config user.email p@example.invalid; git config user.name probe
printf 'def add(a, b):\n    return a + b\n' > calc.py
git add calc.py && git commit -qm init || exit 1
printf 'def add(a, b):\n    return a - b\n' > calc.py
common=(-p --output-format stream-json --verbose --no-session-persistence
        --strict-mcp-config --max-budget-usd 1)
case "$MODE" in
  typed)        args=("${common[@]}" --tools "" --max-turns 1); prompt='/code-review' ;;
  safemode-typed) args=("${common[@]}" --safe-mode --tools "" --max-turns 1); prompt='/code-review' ;;
  skilltool)    args=("${common[@]}" --tools "Skill" --max-turns 2)
                prompt='Call the Skill tool exactly once with skill "code-review" and args "--loop-pass". Do nothing else after it returns; reply DONE.' ;;
  baseline)     args=("${common[@]}" --tools "" --max-turns 1); prompt='Reply with the single word OK.' ;;
  *) echo "bad mode"; exit 2 ;;
esac
printf '%s\n' "$prompt" | timeout 300 claude "${args[@]}" > "$OUT/$MODE.jsonl" 2> "$OUT/$MODE.stderr"
echo "exit=$?" > "$OUT/$MODE.exit"
echo "tmp=$T" >> "$OUT/$MODE.exit"
```

The prompt goes in on stdin, not as an argument, because `--tools` is variadic and would take a following argument as a tool name. The typed and baseline runs use `--tools ""` in the throwaway repo, not an empty directory, so both see the same cwd and their token counts compare fairly; with no tools, nothing could act on the repo.

The script is quoted as it ran, except that the `baseline` mode and its mention in the usage comment were added after the typed, safemode-typed and skilltool runs; the executable lines those three runs used are otherwise identical. Before reusing it, fix two weaknesses the review found: OUTDIR must be an absolute path, because the script changes directory before it writes; and the script does not remove its temp dir (for this research that was done by hand), and it creates the dir before checking the mode.

### Evidence

`claude --version` inside the container: `2.1.347 (Claude Code)`. Each run's `system/init` event also reports `claude_code_version: 2.1.347`.

The interactive menu probe used Python's `pty` module. It started `claude --strict-mcp-config` in this worktree, typed `/code-rev` **without pressing Enter** (so nothing was sent to the model and no quota was spent), saved the screen, then killed the process by its PID.

| Run | Envelope (`is_error` / `subtype` / `num_turns`) | `code-review` in `slash_commands` | Key observation | Cost (USD, API-equivalent) |
|---|---|---|---|---|
| baseline | false / success / 1 | yes (once) | `cache_creation_input_tokens` 16,447; reply `OK` | 0.132 |
| typed | false / success / 1 | yes (once) | `cache_creation_input_tokens` 54,301 (+37,854 over baseline). The reply uses vocabulary found only in the harness skill: "3 fact-check replicates plus up to 3 critics", "`--range`/`--files`", "rubric". | 0.465 |
| skilltool | false / success / 3 | yes (once) | Tool use `{"skill": "code-review", "args": "--loop-pass"}`; result `Launching skill: code-review`. The next user message (about 108.9k JSON characters) opens `Base directory for this skill: /home/node/.claude/skills/code-review` and contains `# Code Review Orchestrator`. | 0.513 |
| safemode-typed (control) | false / success / **0** | yes (once; 21 skills listed vs 61) | The expanded user message is the built-in prompt (contains `REVIEW.md`, `git diff origin/HEAD...HEAD`). The model's reply was then blocked by an API safeguard (`[reasoning_extraction]`), so `num_turns` is 0 even though `is_error` is false. Only the expansion matters here. | 0.061 |

Total probe spend: about $1.17 API-equivalent, from the owner's subscription quota.

Two side observations, neither bearing on the verdict. Under `--safe-mode` the built-in ran as a forked agent (`parent_tool_use_id: forked-command-code-review`), not in the main thread. In the typed run, which had no tools, the model wrote fake Bash calls as text and then described a docstring that the probe's `calc.py` never had. Its review content is therefore not evidence of anything; only its vocabulary and the token delta are used above.

In none of these runs does `slash_commands` or `skills` list `code-review` twice. The name collision is resolved when the registry is built, and the user skill takes the slot. The other built-in review commands, `ultrareview` and `security-review`, are separate entries present in every run. Under `--safe-mode` the built-in `code-review` takes its own entry.

Supporting static evidence, weaker than the live runs: the 2.1.347 binary contains the strings "A custom /code-review, such as one in the managed settings folder, replaced Claude Code's own, so the eval can't read its findings. Rename or remove it" and "a custom /code-review may have replaced it". So Claude Code expects a custom skill to override the built-in.

### The 2.1.346 menu change

Finding 4 of the drift audit (`docs/working/feedback/claude-workflows upstream-drift audit.md`) paraphrases 2.1.346 as "fixed the / menu running a same-name skill instead of the built-in". On 2.1.347 the menu does not offer the built-in at all: it lists the harness skill alone. Whatever that changelog line covers, it does not make the built-in win here. The changelog itself was not re-read, because the sandbox has no egress. If the fix concerns a case where both entries are listed (for example a plugin or bundled skill, not a user skill), it does not touch this harness.

## Gotchas

Failure-pattern grep: FP-067

- **FP-067** (`builtin-name-collision-disguises-missing-skill`, ref 2112dcb): the built-ins `review`/`security-review` once hid the fact that the harness skills were not installed at all, because the names read alike. The lesson for this unit was to verify the artifact, not the name. So each verdict above rests on the loaded skill's base directory, its text or its token size, and the probes ran from a temp dir outside this repo. That way the result does not depend on `$PWD` being claude-workflows.

Grep used: `grep -inE 'code-review|skill tool|built-?in|slash|name clash|shadow|collid|headless' docs/failure-patterns.md`. It also matched FP-049 (mount ordering), FP-075, FP-076 and FP-097 (headless permissions and auth) and a table row about delimiter collisions (`docs/failure-patterns.md:76`); none bears on name resolution.

## Design choices

No choice in this unit had 3 or more viable options, so divergent design did not run.

- Discriminator: the loaded skill's text, path and token size, not the rubric file. A full review run would cost several dollars per path, and the loaded text already identifies the skill without relying on the model's account of itself.
- Interactive menu: probed by typing without Enter, which costs no quota, instead of leaving it unprobed.
- Rename question: not filed, because the brief makes it conditional on the built-in winning.

## Doc corrections

None needed. No statement in `guides/` or `docs/` (outside `docs/decisions/`) says the built-in wins. The drift audit's assumption A7 ("Harness skill names (e.g. code-review) don't collide with built-in or bundled commands") is literally false, since the names do collide, but the collision is harmless on 2.1.347. That file is an audit input that this unit does not own, so it is left as it is. The verdict above is the correction.

## Review passes in this unit

Each review pass of pr-prep's review-fix loop was a run of the Skill tool with `code-review`. In each, the loaded text opened `Base directory for this skill: /home/node/.claude/skills/code-review` and contained `# Code Review Orchestrator`, so the passes ran the **harness skill**, not the built-in. That evidence is the orchestrating session's Skill tool results, which no committed file records; the committed review artifacts are in the harness skill's format (k=1/k=3 fact-check replicates, a red/amber/green rubric with a `Fact-check runs:` line), which the built-in does not produce. The rubric is `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`.

## For the dev cycle

- **Close A3 (triage item: which `code-review` wins) as "harness wins on 2.1.347, for the user-level skill against the built-in, with no project-level `code-review` skill or command present".** No owner question and no rename.
- **Residual risk: a later Claude Code version could reorder the precedence.** 2.1.346 already touched name-clash handling. A cheap recheck exists: the `skilltool` probe above. It costs about $0.5, and the loaded text either opens with the harness skill's base directory or it does not. If the cycle wants that as a watch on Claude Code version bumps, it files one. This unit does not write the watch file.
- **Optional cheaper discriminator for a future health check:** the `/code-review` description in the init event's `slash_commands` is not exposed, but the TUI menu and the Skill tool listing both show the description. A model-free check could compare the menu text, which costs no quota, against the harness skill's `description:`. That is an idea only, with no brief.
