# Submitted claims

**Commit:** 648858c6
**Repository:** /workspace/.worktrees/wt-2026-12-23-auto-approve-widening
**Scope:** the 3 submitted claims only, with no fresh harvesting. `hooks/` has no uncommitted changes. The research document was read in its edited working-tree state.
**Checked:** 2026-12-23
**Total claims checked:** 3, reported as 4 verdicts because Claim 45 is split
**Summary:** 2 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

**Main result:** the guard gives "ask" for `cp a AGENTS.md`. The document's edited line 159 says neither check sees that copy, which is wrong.

**Provenance for Claims 44, 45a and 45b**
- Command: `timeout 100 python3 -B "$PWD/g.py" > g.out 2>&1`
- cwd: `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc4-4o5jCq`. The hook process and the JSON `cwd` were both the worktree.
- Exit code 0, started 2026-12-23T23:02:42Z.
- Raw output: `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc4-4o5jCq/g.out`
- Each input was sent three ways: marked main thread, marked subagent (`agent_id` and `agent_type` set), and an unmarked session. Every hook call exited 0 with empty stderr.
- Positive controls in the marked session gave "ask": `echo x > AGENTS.md`, `sed -i s/a/b/ AGENTS.md`, and a Write to `skills/code-review/SKILL.md`. The negative control `echo hi` gave no answer.

---

## Submitted Claims

## Claim 44: "In a marked session the guard gives "ask" for a Write to another job's script, `~/.claude/jobs/OTHER/tmp/setup.sh`, and no answer for a shell redirect onto the same file."

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:379-393`, `hooks/guard-trusted-writes.py:606-625`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this guard's answer to a Write (`~` and absolute spellings) and to `>` and `>>` redirects (`~`, absolute and `$HOME` spellings), as main thread and as subagent; does not establish what Claude Code's own permission mode, built-in rules or classifier then do with the redirect, nor commands that also name hooks, a settings file or CLAUDE.md.

From `g.out`; the same results held for the absolute spelling, `>>` and `"$HOME/…"`:

```
main ask/rc0 | subagent ask/rc0 | unmarked none/rc0 | Write '~/.claude/jobs/OTHER/tmp/setup.sh'
main none/rc0 | subagent none/rc0 | unmarked none/rc0 | Bash 'echo x > ~/.claude/jobs/OTHER/tmp/setup.sh'
```

The Write asks because any path with a `.claude` segment is SOFT:

```python
# hooks/guard-trusted-writes.py:393
    return ".claude" in low
```
(excerpt is the last line of `_is_soft_parts()`, :381-393 — read)

The redirect is a recognised write, but the text rule for SOFT covers only four `.claude` folders, and `jobs` is not one of them:

```python
# hooks/guard-trusted-writes.py:606-608
SOFT_FRAG = re.compile(
    r"\.claude/(skills|memories|commands|agents)"
    r"|(^|[\s\"'=/])(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)", re.I)
```

**Evidence:** `hooks/guard-trusted-writes.py:381-393`, `hooks/guard-trusted-writes.py:606-625`, `hooks/guard-trusted-writes.py:653-680`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc4-4o5jCq/g.out`

---

## Claim 45a: "In a marked session, as a subagent and as the main thread, these single commands in the worktree draw no answer from the guard: `sed -i s/a/b/ skills/code-review/SKILL.md`, `echo x > skills/code-review/SKILL.md`"

**Submitted by:** author
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:154-160` (working tree)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two commands with the relative path `skills/…`, on this branch's guard, in both thread kinds; does not establish the result for a `.claude/skills/…` spelling (the saved a4.out shows "ask" there) or for the unmerged fix branch's guard.

```
main none/rc0 | subagent none/rc0 | unmarked none/rc0 | Bash 'sed -i s/a/b/ skills/code-review/SKILL.md'
main none/rc0 | subagent none/rc0 | unmarked none/rc0 | Bash 'echo x > skills/code-review/SKILL.md'
```

In the shell-text rule, a skill counts only when `.claude/` comes before it: `r"\.claude/(skills|memories|commands|agents)"` (`hooks/guard-trusted-writes.py:607`). `main()` never reads `agent_id`, so subagent and main thread get the same answer (paraphrased — no quote available because the claim is about absence of code; `main()` :628-732 read whole).

**Evidence:** `hooks/guard-trusted-writes.py:606-625`, `hooks/guard-trusted-writes.py:628-732`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc4-4o5jCq/g.out`

---

## Claim 45b: "In a marked session, as a subagent and as the main thread, [this single command] in the worktree draw[s] no answer from the guard: `cp a AGENTS.md`"

**Submitted by:** author
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:159` (working tree)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a plain `cp` naming AGENTS.md or CLAUDE.md as its target; does not cover whole-folder copies or `ln -sf`, which do draw no answer.

The guard gives "ask", in both thread kinds:

```
main ask/rc0 | subagent ask/rc0 | unmarked none/rc0 | Bash 'cp a AGENTS.md'
```

`cp a ./AGENTS.md`, `cp a sub/AGENTS.md` and `cp a CLAUDE.md` gave the same "ask".

`cp` is a recognised write: `r"|\b(cp|mv|install|rsync)\b"` (`hooks/guard-trusted-writes.py:582`). A bare instruction-file name is SOFT: `r"|(^|[\s\"'=/])(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)"` (`hooks/guard-trusted-writes.py:608`).

This refutes part of the document's line 159 (`(probed on 2.1.357)` follows the quoted text there):

> "a simple relative `sed -i` or redirect onto a skill, or a copy onto an instruction file, in the working folder runs on the permission mode, so neither check sees it"

"Neither check sees it" is false for the copy: the guard does. **Fix:** delete ", or a copy onto an instruction file,". The rest of that sentence stands.

These related commands draw no answer from the guard, in both thread kinds: `cp a skills/code-review/SKILL.md`, `cp -r d/. .` and `ln -sf a AGENTS.md`. Do not swap in "a copy onto a skill" as probed for both checks: the saved probe did not include `cp` onto a skill.

**Evidence:** `hooks/guard-trusted-writes.py:576-584`, `hooks/guard-trusted-writes.py:606-625`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc4-4o5jCq/g.out`

---

## Claim 46: "Those same three commands, in `auto` mode with no rules and no hook, ran on the permission mode without a classifier call in the earlier probe."

**Submitted by:** author
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:159` (working tree)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium. The outcomes are recorded directly; the absence of a classifier call is inferred, because the per-session API log was deleted.
**Verification mode:** executed
**Scope:** Covers the saved run on Claude Code 2.1.357, in a stand-in git repository, with an empty rule list and no hook; does not establish the result inside a `.worktrees/` checkout, for absolute or compound commands, or with a live classifier.

**Provenance**
- Earlier run (not repeated): `mk.sh`, which ran `cfw.py "b-auto" b.json --rules …/empty.json --mode auto` from `rev-fc3-BtTIp3/p`. It ran 2026-12-23T22:49:04Z to 22:49:21Z and printed "exit 0".
- My step: an inline `python3 -c` that re-read the saved `cf-b-{auto,acceptEdits,default}.json`, at about 23:02Z, exit 0. Output is in `c3.out`. No new `claude` run was started.

**Imprecision:** only `cp a AGENTS.md` is the same command. The other two were probed on `skills/x/SKILL.md`, not `skills/code-review/SKILL.md`. No name-specific behaviour was seen, but the exact commands were not run.

From `mk.out`, block `b-auto`:

```
['sed -i s/a/b/ skills/x/SKILL.md', 'RAN', 'QPP-RAN']
['echo x > skills/x/SKILL.md', 'RAN', 'QPP-RAN']
['cp a AGENTS.md', 'RAN', 'QPP-RAN']
```

Why this supports "on the permission mode, without the classifier":
- The classifier could not work in that session. The other 9 commands of the 13 were denied with "Auto mode is unavailable: its safety check does not run for this session, so Bash was not run".
- `cp a AGENTS.md` was the 13th command and ran after those denials.
- All three also ran in `acceptEdits` mode, and all three prompted in `default` mode. That points to the mode as what allowed them.

Two limits on the evidence:
- "RAN" means Claude Code let the command through to a stub shell. No file was changed.
- `mk.out` marks the `b-auto` session `"ok": false`, although all 13 commands were issued and have results.

`a4.out` and `a5.out` do not test this claim: they hold guard replays and transcript counts. One count in `a5.out` differs from the probe: `lone sed -i on skills Counter({'classifier': 8})`. In real sessions, all 8 commands with a `sed -i` on a skill `.md` file went to the classifier. That search also matches compound commands and absolute paths, so it does not refute the probe. It does mean the document should keep its "simple relative" and "probed on 2.1.357" qualifiers.

**Evidence:** `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc3-BtTIp3/mk.out`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc3-BtTIp3/mk.sh`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc3-BtTIp3/p/cfw.py`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc3-BtTIp3/a5.out`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc4-4o5jCq/c3.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 45b** (`docs/working/research-2026-12-23-auto-approve-widening.md:159`): the guard asks for `cp a AGENTS.md`. Delete ", or a copy onto an instruction file," from the "neither check sees it" sentence.

### Stale
- None.

### Mostly Accurate
- **Claim 46** (`docs/working/research-2026-12-23-auto-approve-widening.md:159`): the `sed` and `echo` probes used `skills/x/SKILL.md`, and "no classifier call" is inferred from the other commands' denials. The document's current wording ("simple relative … onto a skill … probed on 2.1.357") already fits for those two.

### Unverifiable
- None.

No entry is needed in the hallucination log: Claim 45b is a wrong behaviour claim, not an invented symbol. Nothing in the repo was changed.
