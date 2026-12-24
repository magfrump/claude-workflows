Commit: a962abd8

# Security Review — fix/guard-redirect-no-space

**Scope:** branch diff `main...HEAD` (5 commits). I read `hooks/guard-trusted-writes.py` (main and branch), `test/hooks/guard-subagent-deny.bats`, the research doc, and the FP and override-log rows.
**Date:** 2026-12-23
**Based on:** the fact-check summary in shared3.md (k=3). I did not re-verify its verdicts.

My first read of shared3.md failed because the file was still being written. I read it whole before reviewing any code.

**Result:** no finding above Low. The wider pattern let nothing through that main stops, in the replaced pattern or in 400,000 generated commands. There is one Low finding, about an undocumented class of false stop, and it needs at most a line of text.

## Trust Boundary Map

```
B1: [Bash command text from an agent that may have read web text] → [bash_targets: WRITE_PRIMITIVE, hard rules, SOFT_FRAG (widened)] → [shell write to an instruction file]
B2: [web-taint marker on disk]     → [taint_state / soft_gate (unchanged)]            → [ask / deny / no opinion]
B3: [SUBAGENT_BASH refusal text (one clause added)] → [subagent reads it and picks a route] → [Write/Edit tool, judged by classify_path]
```

```
S1: tool_input.command — request-time    — UNTRUSTED toward instruction-file writes; only regex-searched here, never executed
S2: taint marker       — runtime-mutable — trusted to decide ask/deny; an unreadable state stops the call (H2);
                                            marker removal by the agent is a known, documented residual
S3: agent_id           — request-time    — set by Claude Code; it selects deny over ask, and its absence means ask
S4: SOFT_FRAG, SUBAGENT_BASH — code-constant — trusted (all sinks)
```

The diff adds, moves and removes no boundary. It widens what B1 recognises in the soft tier and changes one clause of the text at B3. The hard rules still run first, and their patterns are identical to main's.

## Findings

#### 1. A closing HTML tag or an arrow before the name now counts as a redirect, and no doc says so

**Severity:** Low
**Location:** `hooks/guard-trusted-writes.py:664` (comment at 657-661; header at 122-133)
**Boundary:** B1
**Move:** #11 (enumerate, turned towards honest input)
**Confidence:** High on the behaviour; Low on how often it will matter
**Legibility-target:** for-author

Evidence (verbatim): `r"|(^|[\s\"'=/\\{},)]|>[|&!]*)(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)", re.I)`

The new `>` alternative cannot tell a redirect from a `>` in prose. In a marked session these went from no opinion on main to ask (main thread) or deny (subagent):
- a heredoc to a scratch file holding `<code>CLAUDE.md</code>` (run end to end for both callers)
- a heredoc holding `<li>CLAUDE.md</li>` (classifier only)
- `echo 'a =>CLAUDE.md' > note` (classifier only)

The pinned tests and the research doc's criterion-3 table show only `${D}CLAUDE.md` and a quoted `'>CLAUDE.md'`. A maintainer could therefore take tag-wrapped prose for a pass, as backticked prose is.

This is friction, not a hole, and it is proportionate under S1:
- The recorded-command replay found 5 newly stopped commands, none of this kind.
- An unmarked session is unaffected.
- The refusal's own way round works: a Write to `/tmp/s/msg.txt` got no opinion in all three taint states.

**Recommendation:** Leave the pattern alone. If the text is edited anyway, add a clause to the header or to the criterion-3 table, for example "a `>` that closes an HTML tag or an arrow counts too". This does not block.

## Bypass candidates tried (all tested)

I ran each in real bash and zsh in a temp directory and compared main's classifier with the branch's.

| Group | Result |
|---|---|
| Closed by the branch; each writes the file in at least one shell: `>N`, `3<>N`, `2>&1>N` (bash only), `2>/dev/null>N`, `>&N`, `>${D:-}N`, `tee {a,N}`, `tee {N,a}` | main: no opinion; branch: soft |
| Already stopped, still stopped: `>$'N'`, `>$"N"`, `>\` + newline + `N`, `>./N`, `${F:=N}`, `${F/a/N}`, `$(echo N)`, a function argument | soft on both |
| Still open and named in the header: `$1N`, `$@N`, `$*N`, `` `true`N ``, `${F:-N}`, `F=(N)` | no opinion on both |
| Still open, not named one by one: `${F-N}`, `${1:+N}`, `$D[1]N` (zsh), `read F <<<N`, `F=a:N` split on `:`, `$(echo a:N \| cut ...)` | no opinion on both |

The last group is no worse than main. The header introduces its list with "among them", so it does not claim to be complete, and these are rare, built spellings. I do not raise them as a finding.

## Untested bypass candidates

None of my own. I did not re-run the header's `node -e` backtick and `perl -e q(...)` forms. The header already calls both open.

## Endorsement Claims

- **Claim:** No command that main's guard classifies as `soft` or `hard` gets a weaker answer on the branch.
  **Location:** `hooks/guard-trusted-writes.py:662-684`
  **Evidence:** executed
  **Verified:** 400,000 random strings built from 35 shell and name tokens gave only four (old, new) pairs: none/none 340,281; soft/soft 40,051; none/soft 11,262; hard/hard 8,406. `WRITE_PRIMITIVE`, `HARD_FRAG`, `CLAUDE_MD`, `HOME_INDICATOR`, `SETTINGS_OR_HOOKS` and `CFG_INDICATOR` have the same pattern text on both sides.
  **Not verified:** the author's replay of 58,235 recorded commands, which I did not re-run.
  **route: code-fact-check**
  Legibility-target: for-orchestrator-synthesis

- **Claim:** `echo x >CLAUDE.md` gives ask on the main thread and deny from a subagent when the marker exists or its state cannot be read, and no opinion in an unmarked session.
  **Location:** `hooks/guard-trusted-writes.py:310-334`, `666-684`
  **Evidence:** executed
  **Verified:** I ran both guards as processes with an isolated HOME and `CC_WEB_TAINT_DIR`. Main's guard gave no opinion in all six cases. With a home reference added (`; ls ~`), both guards deny in every state, so the hard rule still wins.
  **Not verified:** the same call through a live Claude Code session; the branch's `results/live.txt` covers that and I did not repeat it.
  Legibility-target: for-orchestrator-synthesis

- **Claim:** The added refusal clause matches what the Write tool does for the names it warns about.
  **Location:** `hooks/guard-trusted-writes.py:304-305`
  **Evidence:** executed
  **Verified:** in a marked session a Write to a scratch `CLAUDE.md`, or below `agents/`, asks, and `msg.txt` gets no opinion. `rule.mdc` also asks; the fact-check already notes the clause does not mention that. That gap costs an extra prompt and opens nothing.
  **Not verified:** whether a live subagent follows the text.
  Legibility-target: for-orchestrator-synthesis

- **Claim:** The new alternation adds no super-linear slowdown on the 128 KiB inputs tried.
  **Location:** `hooks/guard-trusted-writes.py:662-664`
  **Evidence:** executed
  **Verified:** `SOFT_FRAG.search` took 12 to 23 ms, against 6 to 8.5 ms on main, on runs of `>`, `>&`, `>&&&…`, `>|!&`, `\` and `>CLAUDE.m`. Other work was running on the machine.
  **Not verified:** growth across several sizes, and `WRITE_PRIMITIVE`'s quadratic case, which is older than the branch and deferred.
  Legibility-target: for-orchestrator-synthesis

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The hook only regex-searches S1. `SOFT_FRAG` has one call site, in `bash_targets`. The `runs/*.txt` scripts are stored evidence, not run by anything in the diff.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A `>` that closes an HTML tag or an arrow counts as a redirect, undocumented | Low | B1 | `hooks/guard-trusted-writes.py:664` | High (behaviour) |

## Overall Assessment

The branch narrows a real gap and I found nothing it weakens. It adds alternatives to one soft-tier pattern, runs after the unchanged hard rules, and keeps the stop-on-unreadable-marker behaviour (H2). The added friction is limited to marked sessions and has a working way round, so it is proportionate under S1. The header is honest that the list of open spellings is partial and points to the larger known gap, writes the guard does not see as writes (`TODO(A8)`). That gap remains the most important follow-up, and it is already deferred with a log row. No findings above Low within the code paths read; the endorsement claims are executed, each with its nearest unverified hop named.

## Goal-Alignment Note

- **Success criterion restated:** a security design review structured per the skill, returned as the final message, covering whether the branch lets through anything main stops, over-stops honest work, or misleads about coverage.
- **Answered:**
  - Lets through what main stops: no.
  - Stops honest work out of proportion: no; finding 1 is a small extra class.
  - Misleads an agent: no. The new clause is accurate but does not mention `.mdc`.
  - Misleads a maintainer: only slightly, through finding 1 and the `TODO(N2)` pointer the fact-check already reported.
- **Out of scope:** the deferred A8 and N2 forms, `WRITE_PRIMITIVE`'s quadratic time, and a hostile loop (S1). I did not run the bats suites, because a full run was in progress in that worktree.
- **Escalate:** nothing. I changed nothing in the worktree. My probes are `probe.py` and `e2e.py` in /tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/sec2; both have finished.
