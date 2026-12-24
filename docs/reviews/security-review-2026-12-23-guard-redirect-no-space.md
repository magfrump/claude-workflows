Commit: bea6b97b

# Security Review — fix/guard-redirect-no-space (pass 3)

**Scope:** branch diff `main...HEAD` (6 commits). I read in full: `hooks/guard-trusted-writes.py` and the diffs of the bats file, the bare-host guide, the failure patterns and the override log. I also read the research doc and the stored run scripts and results. From the earlier review records I read only the security one.
**Date:** 2026-12-23
**Based on:** the fact-check summary in shared5.md (k=3). I did not re-verify its verdicts.

**Result:** no findings. In everything I ran, the branch never gave a weaker answer than main.

## Trust Boundary Map

```
B1: [Bash command text from an agent that may have read web text] → [bash_targets: WRITE_PRIMITIVE, hard rules, SOFT_FRAG (widened)] → [shell write to an instruction file]
B2: [web-taint marker on disk] → [taint_state / soft_gate (unchanged)] → [ask / deny / no opinion]
B3: [SUBAGENT_BASH refusal text (reworded)] → [subagent picks a route] → [Write/Edit tool, judged by classify_path]
```

```
S1: tool_input.command — request-time — UNTRUSTED toward instruction-file writes; regex-searched here, not executed
S2: taint marker — runtime-mutable — decides ask/deny/no opinion; an unreadable state stops the call (H2);
                                     removal by the agent is a documented residual
S3: agent_id — request-time — set by Claude Code; present means deny, absent means ask
S4: SOFT_FRAG, SUBAGENT_BASH — code-constant — trusted (all sinks)
```

No boundary is added, moved or removed. The diff widens what the soft tier recognises at B1 and rewords the text at B3. The hard rules still run first, and their patterns are the same as main's.

## Findings

No findings.

Three points I considered and did not raise:
- **Newly stopped reads and prose (B1).** With a real write or a quoted `>` in the command, these go from no opinion to stopped in a marked session:
  - `grep -n x {README.md,CLAUDE.md} > h`
  - `cat ${R}CLAUDE.md | tee c`
  - `git log -- README.md,CLAUDE.md > g`
  - `rg 'a->CLAUDE.md' .`

  The header names every one of these preceding characters, including the arrow. The same commands with a space before the name are already stopped on main. The stored replay shows 5 changes in 58,943 commands, and the refusal's way round works. This is proportionate under S1.
- **Names glued to an option or program letter.** `sed -i wCLAUDE.md f` gets no opinion on the branch, and `sort -oCLAUDE.md b` gets none on either guard. Both are rare. The header says some other preceding characters "still write the file, among them", so it does not claim a complete list.
- **Coverage wording for maintainers.** The header, `TODO(N2)`, `TODO(A8)` and the bare-host guide now all say that ordinary writes get past. I found no sentence that overstates coverage, beyond the header sentence the fact-check already reported.

## Bypass candidates tried (all tested)

I ran the shell spellings in real bash and zsh in throwaway directories and asked both guards about each. `N` stands for the name.

| Group | Main → branch (marked session) |
|---|---|
| Closed: `>N`, `>$(true)N`, `tee {x,N}`, `perl -e 'open F,">N"'`, zsh's `>>\|N` and `>&!N` | none → ask (main thread) / deny (subagent) |
| Already stopped, still stopped: `>$'N'`, `>\`+newline+`N`, `${F:=N}`, `>$PWD/N`, `tee<<<y N`, `awk '{print >"N"}'`, `perl "+<N"` with a space elsewhere, `cp b -- N`, `xargs cp` | ask → ask / deny |
| Open, named in the header or `TODO(N2)`: `` >`true`N ``, `>$1N`, `${F:-N}`, `F=(N)`, `C''LAUDE.md`, `{CLAUDE,x}.md` | none → none |
| Open, not listed one by one: `${F-N}`, `sort -oN`, `sed -n wN` | none → none |

## Untested bypass candidates

- The header's `node -e` backtick and `perl -e q(...)` forms: not re-run, because the header already calls them open.

Because known open spellings remain, I make no claim below that the guard is complete.

## Endorsement Claims

- **Claim:** In every command tried, the branch's classifier gives an answer at least as strict as main's.
  **Location:** `hooks/guard-trusted-writes.py:666-685`
  **Evidence:** executed
  **Verified:** 400,000 random strings built from shell and name tokens gave 0 weaker answers. The only change was none → soft (9,019). The other six classifier patterns (`WRITE_PRIMITIVE`, `HARD_FRAG`, `CLAUDE_MD`, `HOME_INDICATOR`, `SETTINGS_OR_HOOKS`, `CFG_INDICATOR`) are identical. By reading, the new alternation keeps every old alternative.
  **Not verified:** the author's replay over recorded commands, which I did not re-run.
  **route: code-fact-check**
  Legibility-target: for-orchestrator-synthesis

- **Claim:** `echo x >CLAUDE.md` gives ask on the main thread and deny from a subagent when the marker exists or cannot be read, and no opinion in an unmarked session. With a home reference added, it is denied in all of these states.
  **Location:** `hooks/guard-trusted-writes.py:312-332`, `670-685`, `713-744`
  **Evidence:** executed
  **Verified:** I ran the hook as a process with an isolated HOME and taint directory, for both callers in all three states.
  **Not verified:** a live Claude Code session; I read `results/live.txt` but did not repeat that run.
  Legibility-target: for-orchestrator-synthesis

- **Claim:** The reworded refusal matches what the Write tool does for the scratch names it warns about, and the route it offers is open.
  **Location:** `hooks/guard-trusted-writes.py:303-307`
  **Evidence:** executed
  **Verified:** in marked and unreadable states, a Write to a scratch `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md` or `rule.mdc`, or to an `a.md` below `skills`, `memories`, `commands` or `agents`, or to any file below `.claude`, asks. `msg.txt` and `brief.md` get no opinion, nor do `git commit -F /tmp/s/msg.txt` and `bash /tmp/s/check.sh`. A `.py` file below `skills` does not ask, which fits the text's "can ask".
  **Not verified:** whether a live subagent follows the text.
  Legibility-target: for-orchestrator-synthesis

- **Claim:** The new pattern stays under 5 ms on the 20–27 KB repeated-character inputs tried.
  **Location:** `hooks/guard-trusted-writes.py:666-668`
  **Evidence:** executed
  **Verified:** worst case 4.26 ms, against 0.72 ms on main, for `>|&!` repeated 5,000 times.
  **Not verified:** larger inputs, and `WRITE_PRIMITIVE`'s older quadratic case (settled).
  Legibility-target: for-orchestrator-synthesis

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The hook only regex-searches S1, and `SOFT_FRAG` has one call site, in `bash_targets`. The `runs/*.txt` scripts are stored evidence that nothing in the diff executes.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| — | No findings | — | — | — | — |

## Overall Assessment

The branch closes a real honest-slip gap by adding alternatives to one soft-tier pattern. The hard rules and the fail-closed handling of an unreadable marker are unchanged. The extra friction falls only on marked sessions and has a working way round. The text now states its limits plainly to both agents and maintainers. The most important remaining gap is writes the guard does not recognise as writes (`TODO(A8)`, above all Python heredocs). It is older than this branch and already deferred with a log row. No findings within the code paths read; every endorsement claim is executed and names its nearest unverified hop.

## Goal-Alignment Note

- **Success criterion restated:** a security design review structured per the skill, returned as the final message and not saved to a file, within 20 minutes.
- **Answered:**
  - Lets through what main stops: no case found.
  - Stops honest work out of proportion: no.
  - Misleads an agent or a maintainer about coverage: no, apart from the header sentence the fact-check already reported.
- **Out of scope:** the deferred A8 and N2 forms, `WRITE_PRIMITIVE`'s quadratic time, and a hostile loop (S1). I did not run the bats suites, because a full run was in progress in that worktree.
- **Escalate:** nothing. I changed nothing in the worktree and no probe is still running. The probes are /tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/sec3/probe.py and /tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/sec3/e2e.py.
