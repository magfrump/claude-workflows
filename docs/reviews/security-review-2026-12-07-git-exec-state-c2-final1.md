# Security Review — feat/git-exec-state-c2 (pass 2, c0c5e0af)

**Scope:** `git diff e9e38cce..c0c5e0af` (focus: c0c5e0af's ges_run, the @rel worktree hook drop, GES_WHY's sed filter, the drop refusal), files read as `git show c0c5e0af:<path>`
**Date:** 2026-12-07
**Based on:** this pass's fact-check items as listed in the brief (four known items, not re-derived); pass-1 rubric `docs/reviews/code-review-rubric-2026-12-07-feat-git-exec-state-c2.md`
Commit: c0c5e0af
**Threat model:** H1 and S1 (brief's threat.txt). Hostile author out of scope; honest slips by a same-uid loop in scope.

## Trust Boundary Map

```
B1: [main checkout .git/, working tree, embedded repos' configs] → [git_exec_snapshot → GES_PERL filter/drop rule] → [7c records, hash, baseline]
B2: [owner/agent text in questions files on main]              → [check_answer + GES_ENTRY_AWK in ges_baseline]  → [baseline write in common git dir]
B3: [scan stderr (paths a session chose)]                       → [tail | scan_vis | sed @-filter (GES_WHY)]        → [digest NOT checked line / refuse line]
B4: [baseline file cw-git-exec-state (session-writable)]        → [header + regular-file check, ges_split]          → [unchanged / changed verdict]
B5: [~/.gitconfig, XDG git config/attributes]                    → [ges_global via _snap_config]                     → [7c records]
```

Sources:

```
S1: repo git dirs/config/hooks/worktree layout — runtime-mutable (any session) — UNTRUSTED for the drop/allow decision and for output (paths may hold tokens)
S2: questions.md / -archive.md on MAIN_SHA     — runtime-mutable (agent-recorded) — UNTRUSTED as an approval signal beyond the option token
S3: scan stderr text                             — runtime-mutable — UNTRUSTED for display (may carry URL userinfo)
S4: baseline file in common git dir              — runtime-mutable — data only; trusted for nothing but comparison
S5: user global git config                       — host/user-mutable — data for the scan
S6: GES_PERL / awk / sed programs                — code-constant — trusted
```

The diff adds no exec of repo-chosen code: S1 is read by file tests and `git config --file` from `/`. The security-relevant decisions are which S1 records are dropped (B1) and which S2 answers write the baseline (B2); both turn out wider than intended.

## Findings

#### 1. The @rel hook drop matches resolved paths, so hooks the main checkout runs can be hidden by routes other than the known global-config one

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:43,57,61` (GES_PERL `@rel`, `@wt`, the hook/hooksdir `next`)
**Boundary:** B1
**Move:** 11 (bypass enumeration), 1
**Confidence:** High (executed)

`@rel` collects every relative `core.hookspath` value from *every* C record, and hook records carry the hooks dir's resolved path (`_snap_hooks` records entries under `pwd -P`, deduplicated by real path). A hook is dropped whenever its resolved path is under `<loop wt>/<any rel>/`, whatever walk reached it. Executed in a fixture (`probe.bash`, cases `symlink` and `embedded`), both read `unchanged:` after a hook was added, and a plain `git commit` in the **main checkout** then ran it:
- **embedded:** a fixture repo in the tree with `core.hooksPath h` (relative) plus main config `core.hooksPath=<ws>/.worktrees/in/h` (absolute). Same shape as the known global-config item, but through an embedded repo's config. A fix that only stops reading global config's values into `@rel` leaves this route open.
- **symlink:** main config `core.hooksPath hooks` plus `hooks -> .worktrees/in/hooks`. The main checkout's hooks resolve into the loop worktree, and the entries are recorded under the worktree path and dropped. Creating the link reads as one change. After the owner accepts it, every later hook edit in that loop worktree is hidden.

The honest-slip route is the embedded one: a loop that runs `git config core.hooksPath "$PWD/hooks"` inside its worktree writes the shared `.git/config`, and test fixtures with relative hooksPath are common. The symlink route needs a planted link, so on that route alone it is out of scope (constraints S1). It shares the root cause.

**Recommendation:** Drop a hook record only when it was reached from the loop worktree's own walk of the *main* config's relative hooksPath. Either have the scan tag a record with the base it was walked from, or refuse the drop when any non-worktree hooksdir/link/absolute-hookspath record resolves into `<wt>/`. Take `@rel` only from C records whose config file is the common dir's `config` (or its includes), never from embedded repos' or global config. Add both probe cases as tests.

#### 2. Any answer other than a `drop` token approves the baseline, including a prose rejection or no answer at all

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:134-139` (ges_baseline's `case`); `skills/dev-cycle/SKILL.md` 7c paragraph (files the entry as `you: fyi`)
**Boundary:** B2
**Move:** 5 (invert the access control model), 3
**Confidence:** High (executed)

`ges_baseline` accepts `keep`, `done` and `unrecognized`. `unrecognized` covers every prose answer and also an entry marked ANSWERED with no answer line (ANSWER_AWK END: `answered && !done` → unrecognized). Executed: `- **Answer:** no, do not accept this; I did not make that change` → `unrecognized Q-001` → `baseline written`, and an ANSWERED entry with no answer line → `baseline written`. The entry is a `you: fyi`, which has no options table, so an owner who objects will write prose, not `[2]`/`drop`. The new drop refusal therefore covers the one form an fyi reader is least likely to use. The honest-slip path runs like this: the owner writes "no, investigate", or a loop marks the entry ANSWERED while tidying. The next cycle's agent, following SKILL.md ("if an entry carrying its hash line is ANSWERED on main, run --git-exec-baseline"), then accepts the unreviewed exec state as baseline, and section 7c reads `unchanged` from then on. c0c5e0af's Notes record prose acceptance as deliberate. The finding is that the deferral leaves the baseline's only approval gate default-allow.

**Recommendation:** Make acceptance an allowlist. Either file the entry as `you: judgment` with `[1] accept` / `[2] investigate` and accept only `keep`, or keep fyi but accept only an answer whose leading token is `seen` (or `[1]`/`keep`), refusing `unrecognized` otherwise. At minimum, refuse an ANSWERED entry with no answer line.

#### 3. GES_WHY's @-filter splits on spaces, unlike the F-path hashing, so part of an @-segment can survive

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:76`
**Boundary:** B3
**Move:** 2, 11
**Confidence:** High (executed)

The sed `s#[^/ ]*@[^/ ]*#(hidden)#g` stops at a space, while GES_PERL hashes the whole `/`-delimited segment (`[^/]*\@[^/]*`). Executed with an unreadable hooks dir at `<repo>/sec ret@host/h`: the digest printed `cannot enter …/repo/sec (hidden)/h`, so `sec ` (the userinfo before the space) leaked. It is Informational because real credentials and URL userinfo carry no raw spaces (they would be percent-encoded), so no realistic token leaks this way. It is still a second, divergent rule for the same property.

**Recommendation:** Use the same segment rule as GES_PERL (`s#[^/]*@[^/]*#(hidden)#g`), so one definition of "an @ part" governs every output.

## Untested bypass candidates

- **@rel drop, `..` in a relative hooksPath** (`../../hooks` from a loop worktree resolves into the main checkout's tree). Traced, not executed: only the unnormalised `hooksdir` record is dropped, while hook entries are recorded under their resolved path and kept. Listed because the trace did not cover every dedup order of `_snap_seen["h:…"]`.
- **@rel drop, a dotgit file pointing at `worktrees/<n>` from outside `.worktrees/`.** The rule treats any git-layout linked worktree in the checkout as a "standard loop worktree", wherever it sits. Not tested whether a worktree placed at a path that the main config's relative hooksPath reaches can widen the drop.
- **ges_run, death after partial output** (for example after `unchanged:` was printed, during the data-only diff on line 117). The section would carry both `unchanged:` and a NOT checked line, with no hash line. No realistic trigger was found, so it was not executed.
- **ges_base under an inherited `GIT_DIR`/`GIT_COMMON_DIR`.** `git_harden` does not unset them, so the baseline read/write path follows the caller's env. Not tested.

## Endorsement Claims

- **Claim:** ges_run turns a non-zero subshell exit into a NOT checked (digest) or refuse (baseline) line and returns 0, with every temp dir under its own.
  **Location:** `scripts/lib/git-exec-state.sh:157-159`
  **Evidence:** read-static
  **Verified:** read ges_run. The subshell runs on the left of `||`, so set -e is off inside and set -u deaths surface as rc. TMPDIR is exported into the subshell before git_exec_snapshot's `mktemp -d`. cc-exit-scan.sh and cc-gitdir.sh contain no `exit` or `trap` (grep).
  **Not verified:** death after a partial print (listed above); a signal delivered to the parent rather than the subshell.
- **Claim:** ges_baseline writes exactly the snapshot it hashed (no check/use gap between hash and content).
  **Location:** `scripts/lib/git-exec-state.sh:149-153`
  **Evidence:** read-static
  **Verified:** `$2/now` is hashed, then the same file is copied into a mktemp sibling and moved into place.
  **Not verified:** concurrent ges_baseline runs from two sessions racing on `mv -f` (last writer wins; both wrote an approved state).
  **route: code-fact-check**
- **Claim:** The drop refusal and the open/answers-file-only cases refuse (`drop Q`, `open Q`, `… from …`, every `skip`).
  **Location:** `scripts/lib/git-exec-state.sh:135-139`
  **Evidence:** read-static
  **Verified:** the case arms against check_answer's output forms in `dev-cycle-read.sh:1406-1478`.
  **Not verified:** see Finding 2. The arms are correct, but the allow side is too wide.

## Primitive sweep

Primitive: process exec / source
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:18` `source "$GES_SCAN"` | S6 (path from the lib's physical location) | regular file, not link, `bash -n` | cleared beyond the known owner/mode item |
| `dev-cycle.sh` `ges_ok` `source "$GES_LIB"` | S6 | same | cleared, same note |
| `git-exec-state.sh:77` `perl -e "$GES_PERL" "$ws" "$cws"` | S6 code, S1 path as argv | static program, argv | cleared |
| scan's `git config --file` (via ges_global) | S5 | `cd /`, `--no-includes` | cleared (pre-existing scan code) |

Primitive: file write / path construction
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:152-153` mktemp+`mv -f` into `$b` | rev-parse common dir (env-influenced) | `! -d "$b"` | cleared for S1 (see untested GIT_DIR note) |
| `git-exec-state.sh:158` `rm -rf -- "$d"` | mktemp output | `--` | cleared |
| `install.sh` mkdir+extract_commit of two fixed paths | S6 | `|| exit 1` | cleared |

Primitive: awk/sed with external values
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:143` awk `-v id=` | CLI arg | `^Q-[0-9]+$` in dev-cycle.sh | cleared |
| `git-exec-state.sh:76` sed @-filter | S3 | scan_vis | Finding 3 |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | @rel drop on resolved paths hides main-checkout hooks (embedded-repo and symlink routes beyond the known global one) | Medium | B1 | `git-exec-state.sh:43,57,61` | High |
| 2 | Prose or missing answers approve the baseline; drop refusal is the only refusal | Medium | B2 | `git-exec-state.sh:134-139` | High |
| 3 | GES_WHY @-filter splits on spaces, unlike GES_PERL | Informational | B3 | `git-exec-state.sh:76` | High |

## Overall Assessment

c0c5e0af's fixes do what they say on the paths I read: ges_run fails closed, F paths hash their @ parts, and a drop answer refuses. Two design-level gaps remain, and both are fixable in place. First, the worktree hook drop keys on resolved paths and on relative hooksPath values from any config. Fixing only the known global-config route leaves the embedded-repo route, executed above, with the main checkout running a hidden hook. Second, the baseline's approval accepts anything but a drop token. The single most important change is the second: make acceptance an allowlist (`seen`/`[1]` only, no empty answer), because it is the gate that turns any unreviewed state into "unchanged" for good. No HALT patterns. Endorsement claims are read-static, pending execution verification.
