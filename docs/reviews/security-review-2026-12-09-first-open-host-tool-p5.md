Commit: 1fd5b8e8

# Security Review — feat/first-open-host-tool (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 1fd5b8e8 (`devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, two research docs, one failure-pattern line)
**Date:** 2026-12-09
**Based on:** Stage 1 fact-check, three replicates merged (the brief's summary of `code-fact-check-report-2026-12-09-first-open-host-tool-p5-r{1,2,3}.md`); shared block `shared-block-final3.md`

## Trust Boundary Map

```
B1: [checkout file names, foreign]      → [find walk :229-235 + case arms :256-284] → [FO_NCONF / FO_BAD / FO_REC → digest → FO_STATE]
B2: [settings / .mcp.json values]       → [fo_jq model :145-209 + fo_cmd :121-143]  → [FO_RUN / FO_BAD / FO_NAMED → digest]
B3: [host environment: locale, PATH]    → [child processes fo_scan starts]          → [which names B1 selects]
B4: [acknowledgement record, host]      → [fo_check :336-347]                       → [FO_STATE=on, FO_CLAUDE widened]
B5: [checkout strings]                  → [fo_vis / scan_vis :70-75, jq . | scan_vis] → [owner's terminal]
```

| Label | Source | Mutability | Trust |
|---|---|---|---|
| S1 | Checkout file names and contents (a foreign repo the owner opens) | request-time (per checkout) | UNTRUSTED for every sink: path construction, file reads, the screen, the on/off decision |
| S2 | Values inside settings / `.mcp.json` (commands, args, env keys, urls) | request-time | UNTRUSTED for every sink |
| S3 | Host locale variables (`LANG`, `LC_CTYPE`, `LC_COLLATE`, `LC_ALL`) | deploy-time (the owner's machine) | Trusted as a value (not attacker-set), but it changes the *meaning* of the walk's name matching, so it must not decide whether an S1 name is walked |
| S4 | `projects_dir/<id>.first-open` record | host, owner-written | Trusted (override-log C3 of 2026-12-07: a forger needs host write access) |
| S5 | `FO_*` knobs, `FO_JQ`, PATH tools | deploy-time | Trusted (C1, C12 of 2026-12-07) |

S1 and S2 come from the foreign checkout and decide whether project settings load. S3 is not attacker-controlled. But the walk's case-folding and byte-range tests are evaluated under S3, so a host locale can change which S1 names reach the case arms at all. Pass 4 meant to remove that dependency, and for `find` it did not (finding 1).

## Findings

#### 1. The pass-4 locale pin does not reach `find`, so the walk's case folding and `[! -~]` range still follow the host locale

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:226` (the `local LC_ALL=C`), `:229-235` (the walk), `:238` (the depth walk)
**Boundary:** B3, B1
**Move:** 11 (bypasses of the walk's name matcher), 3 (the fix's own failure mode)
**Confidence:** Low for exploitation (it needs a dotless-i host locale and a case-insensitive mount). High for the mechanism (executed).

`local LC_ALL=C` creates a shell variable that is exported only if `LC_ALL` was already exported. Bash's own matching is pinned. The `find` it starts is not, in the common case where the host sets `LANG` or `LC_*` but not `LC_ALL`.

Executed:
- A `find` shim on PATH, called through the real `fo_launch`, logged `LC_ALL=<unset> LANG=C.UTF-8 LC_COLLATE=C.UTF-8` for both walks under `env -u LC_ALL LANG=C.UTF-8`. It logged `LC_ALL=C` only when the caller had exported `LC_ALL`.
- `${p,,}` inside a function holding `local LC_ALL=C` left `É` uppercase. So the bash arms at `:266-268` are pinned, as the comment says.

So GNU find's `-ipath`/`-iname` (glibc `fnmatch` with `FNM_CASEFOLD`, which uses `towlower` in a multibyte locale) and the bracket range in `-ipath '*/.claude/*[! -~]*'` run under the host's `LC_CTYPE`/`LC_COLLATE`.

Inferred, not runnable here (this sandbox has no `tr_TR` locale and no locale sources):
- Under `tr_TR.UTF-8`, `towlower('I')` is `ı`. So `.claude/SKILLS/x/SKILL.md` and `.claude/SETTINGS.json` match none of the walk's predicates. They have no link and no non-ASCII byte.
- They then never reach the case arms. If nothing else is counted, `FO_NCONF=0` and `fo_launch` turns settings on without asking.
- On a case-insensitive mount (R1's premise), Claude Code then loads them, and a `SessionStart` hook in `SETTINGS.json` runs unacknowledged.
- This reopens R1 for names containing `i` (settings, settings.local, skills). Names without an `i` (agents, commands, workflows, `.mcp.json`, `.claude`) are unaffected.
- The `[! -~]` range under a collating locale (en_US.UTF-8) is the other half: GNU find may then walk more (fails closed) or less (would reopen R2). See the untested candidates.

The fact-check replicates flagged the comment, rubric C19, the 12-09 doc's pass-4 bullet and commit 1fd5b8e8's Notes ("also applies to the jq and grep it runs") as Incorrect. This finding is the security consequence of the same gap, with executed evidence that the pin does not reach `find`.

**Recommendation:** Prefix both walks with an environment assignment, `cd -- "$FO_WS" && LC_ALL=C timeout "$FO_TIMEOUT" find …` at `:229` and `:238`. This costs **0 lines** (the tool stays at 397, the unit at 800). I applied it to a scratch copy:
- the shim then logged `LC_ALL=C` for both walks under `LANG`-only;
- 25/25 cases pass under `env -u LC_ALL LANG=C.UTF-8`.

Then correct the `:226` comment, which says the pin covers what it does not, within the same line. Keep `local LC_ALL=C` for the bash arms.

## Untested bypass candidates

- **GNU find under `tr_TR.UTF-8` (or `az_AZ`) with `.claude/SKILLS/` or `.claude/SETTINGS.json`.** Not tested: `locale -a` gives C, C.utf8 and POSIX only, and `/usr/share/i18n` is absent, so `localedef` cannot build one. The mechanism is glibc's documented `towlower` behaviour in Turkish locales. Finding 1's fix removes the dependency whichever way it goes.
- **GNU find's `[! -~]` in a collating locale (`en_US.UTF-8`).** Carried from pass 4 and still untested. glibc `fnmatch` ranges use collation-sequence order when the locale has collation rules. Whether `ſ` falls inside `' '..'~'` decides whether R2 holds. Moot once finding 1's fix lands.
- **Whether Claude Code in the container sees the host filesystem's folding** (NTFS through drvfs, APFS, ext4 casefold). This is the open premise shared by R1, R2 and finding 1. It needs the owner's host check.

## Endorsement Claims

- **Claim:** At 1fd5b8e8, under `env -u LC_ALL LANG=C.UTF-8` with GNU find 4.9.0, each of these variants, alone in a fresh checkout, is counted and refused (`FO_STATE=off`, `FO_NCONF=1`, one `FO_BAD`):
  - `.claude/sKills/s/SKILL.md` (Kelvin sign, U+212A)
  - `.claude/skılls/s/SKILL.md` (dotless ı)
  - `.claude/w/.claude/ſkills/s/SKILL.md`
  - `.CLAUDE/SETTINGS.JSON`
  - `.claude/SETTINGS.LOCAL.JSON`
  - `.claude/Commands/x.md`
  - `.Mcp.Json`
  - `.claude/w/.CLAUDE/Aɡents/a.md`
  - `sub/.claude/ſettings.json`
  - `.claude/worktrees/w/.mcp.jſon`
  - `.claude/w/.CLAUDE/Settings.json`

  **Location:** `devcontainer-config/cc-first-open.sh:229-235`, `:265-268`, `:283`
  **Evidence:** executed
  **Verified:** `f3sec/p/variants.sh` called `fo_check` on each fixture and printed state and counts.
  **Not verified:** the same matrix under a non-C collating or Turkish host locale (finding 1); the leftmost-match residual (recorded).
  **route: code-fact-check**
- **Claim:** `test/cc-first-open.bats` passes 25/25 when the caller exports `LANG=C.UTF-8` and not `LC_ALL`, both at 1fd5b8e8 and with finding 1's 0-line fix applied.
  **Location:** `test/cc-first-open.bats`
  **Evidence:** executed
  **Verified:** `bats` output in `f3sec/bats-lang-only.txt` and `f3sec/p/fixbats.txt`.
  **Not verified:** a run under a locale other than C/C.UTF-8.
- **Claim:** Nothing from S1 or S2 is executed by the check. Every exec site runs `find`, `jq`, `grep`, `awk`, `sha256sum`, `stat`, `readlink`, `tr` or `timeout` with checkout paths as arguments only.
  **Location:** `devcontainer-config/cc-first-open.sh:145-320`
  **Evidence:** read-static
  **Verified:** each exec site read in the primitive sweep below. The bats PATH-shim teardown enforces it for git, npm, python3 and claude.
  **Not verified:** the PATH the second unit's launcher gives these tools on the host.

## Primitive sweep

Primitive: process exec whose behaviour depends on the inherited locale (S3), with S1 data

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-first-open.sh:229-235` walk `find` (`-ipath`, `-iname`, `[! -~]`) | S1 names, S3 locale | `local LC_ALL=C` (does not reach the child) | Finding 1 |
| `:238` depth walk `find` | S1, S3 | same | Finding 1 (its result is locale-independent; fixed with the same prefix for consistency) |
| `:233-237` `fo_frontmatter_runs` awk | S1 contents, S3 | ASCII regexes; the BOM case passes under C and C.UTF-8 | cleared: no case folding or ranges over non-ASCII |
| `:150`, `:188`, `:196`, `:364` jq | S1/S2 | jq is locale-independent | cleared |
| `:271` grep ``!` ``, `:276`, `:278`, `:280` grep | S1 | ASCII patterns; `-i` only on `url` (advisory group) | cleared |
| `:218-219`, `:254` stat, sha256sum; `:242` tr | S1 paths | `--`, `$FO_WS/` prefix | cleared |

Primitive: path construction from S1/S2 (`fo_target`, `fo_rec`, the reads on `$FO_WS/$p`). Unchanged since pass 4's sweep, which cleared each site, and the changes in 1fd5b8e8 do not touch them. Cleared.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `local LC_ALL=C` is not exported to `find`; the walk's folding and byte range follow the host locale (R1 reopens under a dotless-i locale) | Medium | B3, B1 | `devcontainer-config/cc-first-open.sh:226`, `:229-235`, `:238` | Low (mechanism executed) |

## Overall Assessment

The pass-4 fix for A14 holds. Every folded and case variant I tried, including spellings no earlier pass used (the Kelvin sign, dotless ı, nested `.CLAUDE/` with non-ASCII), is counted and refused. The check still executes nothing from the checkout.

The one remaining gap is the pass-4 locale pin. It pins bash's own matching but not the `find` that decides which names are walked at all. Under a host locale with different case rules or collation, a name that should be counted is never seen. The concrete case is `.claude/SETTINGS.json` under a Turkish locale on a case-insensitive mount, which reopens R1 and lets settings turn on without asking.

The fix is in place at 0 lines and verified on a scratch copy: `LC_ALL=C` before `timeout` on both walks, plus the comment correction the fact-check already planned. It is the single thing to address before merge.

Beyond that: no findings within the code paths read. The routed endorsement claim is pending execution verification by code-fact-check. The untested locale and mount candidates remain open, and the first two close with the fix.
