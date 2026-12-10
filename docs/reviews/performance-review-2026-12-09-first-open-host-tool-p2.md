Commit: d5079cdb

# Performance Review — feat/first-open-host-tool (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (the whole branch), focused on `devcontainer-config/cc-first-open.sh` and the pass-1 fixes A2 and C1
**Date:** 2026-12-09
**Based on:** the merged Stage 1 fact-check (`code-fact-check-report-2026-12-09-first-open-host-tool-p2-r1.md` to `-r3.md`); probes `probeF.txt`, `probeG.txt` and `probeL.txt` in `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/perfF/`

## Data Flow and Hot Paths

`fo_launch` and `fo_trust` each run `fo_check` once, on the host, before `devcontainer up`. On main the tool is inert; the second unit wires it. The path is cold, but the owner waits at the terminal while it runs, and the checkout's author picks the data sizes. So the hot-path gate's exception applies: it blocks a latency-sensitive step and runs over checkout-sized data.

The phases and their bounds:

1. **The walk.** Bounded by `timeout "$FO_TIMEOUT"` (60 s).
2. **The depth walk.** Also bounded by `timeout "$FO_TIMEOUT"` (60 s).
3. **The per-file loop.** It stops at FO_MAX_FILES (5000) matches, checks `fo_due` before each file, and checks FO_MAX_READ (64 MiB) before each read.
4. **Records and named scripts.** `fo_due` runs before each one.
5. **A final `fo_due`** at `:291`.
6. **`fo_screen`.** It runs after the deadline, as its comment now states.

Probes ran in this sandbox at load average 4 to 13 on 16 cores, while other sessions were running. Here `/usr/bin/grep` is ugrep 7.8.4. On the owner's host it is most likely GNU grep, which was not measured.

The overrides already logged are treated as settled, and nothing below re-raises them:

- 2026-12-07 rows C4-C6: jq processes per settings file, the walk's tests, the re-walk and re-hash.
- 2026-12-09 row C3: the hash taken before the 1 MiB check.
- C2: the screen's print runs outside the deadline, now documented.

## Findings

#### 1. Links inside a Claude Code worktree's `node_modules` are walked, counted and hashed as configuration: a cliff at FO_MAX_FILES

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:232` (walk clause `\( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \)`), `:265-266` (arm and `fo_rec`)
**Move:** What's the size of N? / Asymptotic behavior (graceful degradation vs cliff)
**Classification:** Macro (cost grows with the number of links under any `.claude/`, which a dependency install sets) / Cold path, but it blocks the launch and runs over large data (`node_modules`), so it is escalated under the gate's exception
**Confidence:** High for the mechanism (measured). Medium for the impact: it depends on how often a worktree under `.claude/worktrees/` has its JavaScript dependencies installed.
**Baseline:** 14.46 s for `fo_check` on a checkout whose only content beyond `.claude/CLAUDE.md` is one worktree at `.claude/worktrees/w/` with 1,000 `node_modules/.bin` file links. This gave `rec=1000` and `state=off`, with a digest to acknowledge. Measured by `probeL.txt 1000 bin`, 2026-12-09, at load average about 13.

The walk prints every link anywhere below any `.claude/` (`:232`). Each one lands in the generic arm (`:265`), adds 1 to FO_NCONF, and goes through `fo_rec` (`readlink`, `stat`, `sha256sum`, `cut`). Claude Code creates its own worktrees at `.claude/worktrees/<name>/`. A JavaScript worktree there with installed dependencies therefore turns every `node_modules/.bin` link into a configuration record.

The measured shapes:

| Probe | Result |
|---|---|
| `probeL.txt 200 bin` | 4.82 s, `rec=200` |
| `probeL.txt 1000 bin` | 14.46 s, `rec=1000` |
| `probeL.txt 6000 bin` | `FO_ERR=more than FO_MAX_FILES (5000) matching files`; settings off on every launch, for a reason the owner cannot fix by acknowledging |
| `probeL.txt 200 pnpm` (20 package-directory links in the pnpm layout) | `bad=20`, `.claude/worktrees/w/node_modules/q11 (not a regular file)`; the checkout is unacknowledgeable |

A pnpm install routinely makes thousands of directory links, so the 5000-file limit is reachable in one install. Up to that limit, the cost is about 10-15 ms per link under load, on every launch, and it counts against the FO_TIMEOUT read budget. Every `npm install` in the nested worktree also changes the digest, which withdraws the owner's acknowledgement of the outer repo.

The 2026-12-06 r3 fact-check (claim 23) noted that links inside `.claude/worktrees/` are digested but "does not establish how often such links occur". This is the measured cost, which is why it is new evidence rather than a re-raise. The owner's `/workspace` holds no such links today (`find` over `/workspace` returned none). The risk lies in the repositories where worktrees are used for JavaScript work.

**Recommendation:** Keep the link clause's purpose, a link where Claude Code reads configuration, and drop links under `node_modules` from it only. For example, change `:232`'s link clause to `\( \( -iname .claude -o -ipath '*/.claude/*' \) -type l ! -path '*/node_modules/*' \)`:

- Links under `.claude/{skills,agents,commands,workflows}/` are still matched by their own `-ipath` clauses, which do not exclude links.
- Scripts that a command names are still digested through FO_NAMED.

The security critic should confirm that no Claude Code loader reads a link below `node_modules` under a `.claude/`. If that cannot be confirmed, state the cliff as a residual in research §4 with a revisit trigger: the first acknowledged checkout whose worktree hits it.

**Line cost:** +0 in the tool (`:232` gets longer). +1 in the bats for a case with a `.bin` link inside `.claude/worktrees/w/node_modules/` that asserts `rec` is unchanged. That puts the unit at about 801 lines, unless the case is folded into the existing link case's fixture.

#### 2. One instruction file can overrun FO_TIMEOUT by about 17 s, because the import grep's cost grows with the length of a single token

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:275`
**Move:** Hidden multiplication (per-file work between two deadline checks)
**Classification:** Macro (linear in one file's size, up to FO_MAX_READ) / Cold path; the overrun is bounded and now reported
**Confidence:** Medium. It was measured with ugrep in this sandbox. GNU grep on the host was not measured, and its `-o` match-boundary search could be faster or slower.
**Baseline:** 17.39 s for `fo_check` with FO_TIMEOUT=2 on a checkout whose only file is a 63 MiB `AGENTS.md` holding one token, `@~/xxx…`. This gave `FO_ERR=reading the matched files took longer than FO_TIMEOUT (2s)` and `state=off`. Measured by `probeF.txt 63 onelineimp 2`, 2026-12-09, at load average about 5.

The A2 fix bounds what is kept. `head -n "$FO_SHOW"` keeps at most 20 matches and `cut -c1-500` cuts each one to 500 bytes. It does not bound grep's own work on one long match. `probeG.txt` timed the bare `grep -oE … | head -n 20` pipeline:

| File | Time |
|---|---|
| 4 MiB | 1.1-1.2 s |
| 16 MiB | 2.8-5.2 s (noisy) |
| 63 MiB | about 17 s in `probeF` |

`fo_due` runs only between files (`:250`), so this is how far one file can run past the deadline. Every other per-file step measured far less at the same size:

- `.gitattributes` with `grep -m` (63 MiB single line): 0.39 s
- the front-matter `awk`: 1.32 s
- `sha256sum`: 0.05 s at 16 MiB

The final `fo_due` (`:291`) reports the overrun, so the check fails closed. A checkout's author can still add about 17 s to each launch beyond the FO_TIMEOUT budget. That is the same order as each walk's own 60 s bound.

**Recommendation:** Optional. Bound grep's input on the same line, for example `head -c "$FO_MAX_BYTES" -- "$FO_WS/$p" | grep -oE '…'`. The import list is advisory (imports are "named, never read"), so listing only those in the first 1 MiB loses nothing the owner relies on. Otherwise, accept the overrun as bounded and reported. **Line cost:** +0 (`:275` gets longer), with no test needed beyond the existing case 25.

### Note on the planned R1 follow-up (fix shape)

The author's stated fix refuses "a path below `.claude/` whose first directory is not exactly skills/agents/commands/workflows". Every link from finding 1 reaches the same generic arm, so that wording would refuse all of them, `.bin` file links included. Any `.claude/worktrees/<name>/` with installed dependencies would then make the checkout unacknowledgeable. This agrees with this round's architecture, api-consistency and tech-debt reports.

The shape those reports propose carries no performance cost. It refuses only when the case-folded path matches a configuration name, which is one builtin `[[ =~ ]]` per path in that arm, on the existing line `:267`. Finding 1's `! -path '*/node_modules/*'` is independent of it and composes with it.

## Endorsements

- The A2 caps bound what is kept per file: at most FO_SHOW matches from each of the three greps, each cut to 500 bytes. Bats case 25 asserts this and fails on 90b2e60d's tool. [fact-check: claim 12 (r1, r2) / claim 13 (r3) — Verified]
- The C1 fix reports an overrun in the last file: the final `fo_due || true` at `:291` sets FO_ERR after the loop. Probe2 shows a single slow last record ending `STATE=off` with the deadline message. [fact-check: claim 5 (r2) / claim 14 (r3) — Verified]
- The 106 s and 425 MB measured on a 16 MiB `AGENTS.md` in pass 1 is gone. This pass measured 0.02 s and a 5.5 MB shell peak RSS for a 64 MiB file of `@~/a` lines, and 0.03 s with 20 entries kept for a 64 MiB `.gitattributes`. Scope: these are measured by `probeF.txt` in this sandbox with ugrep, not by the fact-check. [unverified — submitted as claim]
- A checkout of 1000 plain skills costs about 9 ms per file (9.22 s), and 1000 nested `AGENTS.md` files about 5 ms per file (5.33 s). So the 5000-file limit fits within the 60 s read budget at this load. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Links in a `.claude/worktrees/*/node_modules` are walked, counted and hashed: 14.5 s at 1000 links, FO_MAX_FILES error at 6000, pnpm directory links unacknowledgeable | Medium | `devcontainer-config/cc-first-open.sh:232`, `:265-266` | High (mechanism) / Medium (impact) |
| 2 | One 63 MiB single-token instruction file overruns FO_TIMEOUT by about 17 s (bounded, reported) | Low | `devcontainer-config/cc-first-open.sh:275` | Medium |

## Overall Assessment

The pass-1 performance fixes hold. The per-match loops are capped, and a 64 MiB instruction file now costs milliseconds where pass 1 measured 106 s for 16 MiB. An overrun in the last file is reported, and every phase is bounded and fails closed.

The one structural issue is older than this unit. It is the walk's "every link below any `.claude/`" clause, which degrades with an unrelated quantity: dependency links inside Claude Code's own worktree directory. It reaches a cliff at FO_MAX_FILES, and pnpm's directory links make the checkout unacknowledgeable. It is fixable in place at +0 tool lines, but the security critic should confirm the exclusion before it lands.

Finding 2 is optional. The planned R1 follow-up should take the case-folded-regex shape the sibling critics proposed, not the "first directory" wording, which would turn finding 1's links into refusals. Absolute timings are from a loaded sandbox with ugrep. A host run of `probeL.txt 1000 bin` and `probeF.txt 63 onelineimp 2` under GNU grep would firm up both baselines.

## Goal-Alignment Note

- **Success criterion:** a report at this path, structured per the performance-reviewer skill, with first line `Commit: d5079cdb`, and every finding carrying a file:line, a severity and evidence. Met.
- **Out of scope:**
  - override rows C3-C6 and C2 (no new evidence against their reasoning);
  - the second unit's wiring;
  - the `docs/reviews` copies;
  - whether a link below `node_modules` can be loaded by Claude Code, which belongs to the security critic.
- **Probes:** all ran under `timeout` in `mktemp` directories under `perfF/`, which were removed afterwards. No probe process was left running.
