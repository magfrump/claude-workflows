# Security Review — feat/git-exec-state-c2 at 88bd68ab (pass 3)

**Scope:** full branch, `git diff e9e38cce..88bd68ab`, with a focus on the latest GES_PERL drop and hash rules
**Date:** 2026-12-07
**Based on:** `docs/reviews/code-review-rubric-2026-12-07-feat-git-exec-state-c2.md` (prior dispositions A1 to A12, C1 to C17); threat model H1 and S1 from the brief
Commit: 88bd68ab
**User goal:** Find security problems in the branch that the earlier rounds did not already report and disposition. The newest GES_PERL rules get the most attention.

> ⚠️ **No code fact-check report provided.** Claims about security properties in comments and
> documentation have not been independently verified. For full verification, run the
> `code-fact-check` skill first or use the code-review orchestrator.

Already dispositioned and not re-reported: A4, A5, A7, A12, C5, C11, C15.

## Trust Boundary Map

```
B1: [main checkout .git, embedded repos, local remotes, loop worktrees (agent-writable)] → [cc-exit-scan git_exec_snapshot (image copy)] → [F/C/W records]
B2: [container ~/.gitconfig, XDG git config/attributes (agent-writable)] → [ges_global via _snap_config] → [F/C records]
B3: [records (raw config values, paths)] → [GES_PERL: drop rules (@rel, @rr, std-worktree candidates) + hashing] → [kept records → sort -u → ges_hash / 7c text]
B4: [7c text and hash line] → [skill: you: fyi entry, cycle record (committed)] → [owner, git history]
B5: [questions files on main's commit + current snapshot] → [ges_baseline (check_answer, hash match)] → [cw-git-exec-state baseline in the common git dir]
```

| Label | Source | Mutability | Trust per sink |
|---|---|---|---|
| S1 | Repo config values (main's `.git/config`, includes, embedded repos', bare remotes') | runtime-mutable (any same-uid loop) | UNTRUSTED for the drop-rule parameters (they decide what is filtered out of the check) and for the display/commit sink (may hold secrets) |
| S2 | Container global config (`~/.gitconfig`, XDG) | runtime-mutable | the same as S1 |
| S3 | File paths in records (working-tree layout, URL-derived remote paths) | runtime-mutable | UNTRUSTED for the display/commit sink (an insteadOf rewrite can turn a URL into a path) |
| S4 | The baseline file in the common git dir | runtime-mutable | input to the comparison. A forged baseline is out of scope (S1). |
| S5 | `GES_PERL`, the scan, `GIT_EXIT_SCAN_CONTAINER_WS` | code-constant (image copy, H1) | trusted |
| S6 | Questions files at `MAIN_SHA` | git history | trusted as the owner's answer, within A4's known limits |

Agent-writable config (S1, S2) does two things here. It is the data being checked, and through `@rel` and `@rr` it also sets which records GES_PERL drops before hashing. The new rules narrowed those parameters, but two gaps remain. When main's config sets no hooksPath, the fallback still uses every config's values. And the record set drops both the order and the multiplicity of config entries.

## Findings

#### 1. A repeated or reordered config entry changes git's effective value without changing the hash

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:61` (the config/include content hash is stripped), `:73` (`sort -u`)
**Boundary:** B3
**Move:** 11 (bypass enumeration on the comparison), 4
**Confidence:** Medium. The mechanism is executed. Reaching it needs a baseline that already holds two values of a single-valued key.

GES_PERL removes the content hash from every `config` and `include` F record, on the grounds that each entry is already a C record. Then `sort -u` turns the C records into a set. A set keeps neither the order of entries nor how many times an entry appears. For single-valued keys (`core.fsmonitor`, `core.hooksPath`, `core.sshCommand`, `core.pager`), git uses the last value, so order is exactly what decides which program runs. The probe accepted a baseline of `core.fsmonitor = ./mon.sh` followed by `core.fsmonitor = false` (effective: off). It then ran `git config --add core.fsmonitor ./mon.sh`, which makes `./mon.sh` effective, and section 7c printed `unchanged` with the same hash (`run-p1`). A reorder, or moving an `include.path` above or below a local key, behaves the same way. The host exit scan does not have this gap, because it keeps the file hash. The gap was introduced by the wrapper's design choice (research §2).

**Recommendation:** Keep an order-sensitive digest per config file computed over its hashed entries. For example, emit one extra record per config file that hashes its non-allowlisted C entries in `git config --list` order, or prefix each C record with its index in the file. Data-only keys still stay outside the hash.

#### 2. When main's config sets no core.hooksPath, an embedded repo's relative value still hides hooks in a loop worktree (A9's fix covers only the case where main sets one)

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:41-42` (`@hp = @lp if @lp`), `:58`
**Boundary:** B3, B1
**Move:** 11, 5 (invert the model: what does the fallback allow?)
**Confidence:** Low. The mechanism is executed. It needs one config's relative value to coincide with another config's absolute path into a loop worktree.

If main's `.git/config` has no `core.hooksPath`, `@rel` falls back to the relative values of every recorded config. That includes embedded repos, bare local remotes, `config.worktree` and includes. Git in a linked worktree reads none of these except the includes and the global config. The probe set up an embedded repo `sub/e` with `core.hooksPath h`, a bare local remote `up.git` with an absolute `core.hooksPath` of `<repo>/.worktrees/in/h`, and main with no hooksPath. A new `.worktrees/in/h/pre-receive`, which a host push to `up.git` would run, was `unchanged` (`run-p2`). The control without `sub/e` reports `+ hook …/.worktrees/in/h/pre-receive` (`run-p2c`). This is A3 and A9's own test case, reached through the branch A9's fix left open. Embedded repos with relative hooksPath values are common (husky's `.husky`).

**Recommendation:** When main sets no value, fall back only to the configs git reads in a linked worktree: main's include targets (followed from main's `include.path` C records), `$HOME/.gitconfig` and the XDG config. Never use embedded repos', remotes' or `config.worktree` values. Add the p2 case to test 2.

#### 3. A token that is not userinfo (a query string or path segment) reaches section 7c and the committed fyi entry in plain text

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:66` (only `@` parts are hashed)
**Boundary:** B3 → B4
**Move:** 6 (follow the secrets), 11
**Confidence:** Low. The mechanism is executed. It needs a relative insteadOf base, as A2 and A8 do, plus a remote URL that carries its secret outside userinfo.

The A2 and A8 fixes hash any path part that holds an `@`. When an insteadOf rule with a relative base (`url.m/.insteadOf https://`) rewrites a remote such as `https://host/r.git?private_token=SECRET123` or `https://host/SECRET456/r.git`, the scan records local `remote` F paths like `…/m/host/r.git\?private_token=SECRET123` and `…/m/host/SECRET456/r.git`. GES_PERL passes these through, and section 7c lists them under `changed:` (`run-p3`: four lines carry the secrets). The skill files a `you: fyi` entry that quotes those records into `questions.md` on main, so the secret lands in git history. The C records' values are hashed correctly. Only the derived F paths leak.

**Recommendation:** Hash the URL-derived part of a `remote` F record whenever it does not come from a value that was a plain local path. The simplest form hashes everything after the first part that contains `:` or `?`, or hashes the whole path of every `remote` record that has no existing target. Otherwise, record this in the research doc's residuals next to A7.

## Untested bypass candidates

- **A `%q`-escaped space inside a userinfo segment** (`user:pa ss@host`, which `%q` writes as `pa\ ss@host`): the `@` rule splits on spaces, so `user:pa\` would print in clear. Not tested: a URL with a literal space in its password is invalid as written, and normally percent-encoded.
- **`$ws` (from `git rev-parse --git-common-dir`) differing from the scan's physical `_snap_ws`** (a checkout reached through a symlinked path): `@lp`'s `"$ws/.git/config"` would never match, so the code takes the Finding 2 fallback even when main does set a value. The container-form candidate hash would mismatch too, which only adds noise. Not tested: it needs a symlinked mount layout.
- **A `GES_ALLOW` data-only key set in the global config** (for example `branch.x.vscode-merge-base`, written by an IDE in `~/.gitconfig`): read only. The regex requires the exact last key component followed by the key/value space, and I found no exec-relevant key that matches.

## Endorsement Claims

- **Claim:** The new hook drop removes only the hooks dir record and its depth-1 entries at `<worktree>/<rel>`. A repo nested in that dir keeps its records.
  **Location:** `scripts/lib/git-exec-state.sh:58`
  **Evidence:** read-static
  **Verified:** the hook regex `\A<w><rel>/+[^/]+\z` and the hooksdir regex `\A<w><rel>/*\z`, against `_snap_hooks`' `-mindepth 1 -maxdepth 1` listing under the physical path. The `in/sub` case is in the bats file.
  **Not verified:** a `<rel>` with `..` or `.` parts, where the entries list under the physical path and are kept as noise. I read this, but no probe exercised it.
  **route: code-fact-check**
- **Claim:** A local-path remote drop removes only the `remote` F record. A repo that later appears at that path still shows its config and hooks.
  **Location:** `scripts/lib/git-exec-state.sh:43,59`
  **Evidence:** executed (`run-p4`: an embedded repo's relative remote `x`, and main's absolute remote into `.worktrees/in/x`; a new bare repo there showed `+ hooksdir` and `+ hook …/pre-receive`)
  **Verified:** that one layout
  **Not verified:** a remote whose resolved path is a symlink to a directory, which is out of scope as a planted link under S1.
- **Claim:** The baseline write uses the same snapshot file whose hash it compared with the entry (no TOCTOU between the hash check and the write).
  **Location:** `scripts/lib/git-exec-state.sh:145-149`
  **Evidence:** read-static
  **Verified:** `ges_hash "$2/now"` and `cat -- "$2/now"` read one file, and `mktemp` plus `mv -f` write it.
  **Not verified:** two concurrent baseline writers in one common dir. The last `mv` wins.

## Primitive sweep

Primitive: process exec / source

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/git-exec-state.sh:18` `source "$GES_SCAN"` | S5 | physical path (`cd -P`), `-f`, `! -L`, `bash -n` | cleared: the image copy (H1). The writable-copy case is C15. |
| `scripts/lib/git-exec-state.sh:73` `perl -e "$GES_PERL" "$ws" "$CWS"` | S5 code; values as argv | static code, values as argv | cleared |
| `scripts/lib/git-exec-state.sh:139` `git cat-file blob "$MAIN_SHA:$f"` | S6, constant `f` | `main_entry` = blob | cleared |
| `scripts/dev-cycle.sh` `source "$GES_LIB"` | S5 | `-f`, `! -L`, `bash -n` | cleared |
| scan `git config --file F --no-includes` (reached through `ges_global` and `_snap_config`) | S1, S2 as file paths | run from `/`, `--no-includes`, read-only | cleared: runs nothing (bats "the reads run nothing") |
| `skills/dev-cycle/SKILL.md` release paste `sh -c '…'` | constant; A and M substituted by the agent | pre-existing shape | cleared: only the check count changed (9 to 11) |

Primitive: path construction and file write

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/git-exec-state.sh:148-149` `mktemp "$b.XXXXXX"`, `mv -f` | `git rev-parse --git-common-dir` | `! -d "$b"` | cleared: `mv` replaces a link at `$b` instead of following it, and a forged baseline is out of scope (S1) |
| `scripts/lib/git-exec-state.sh:71-73` `$1.raw`, `.why`, `.kept` | the `ges_run` temp dir | `mktemp -d` | cleared |
| `devcontainer-config/install.sh:511-512` `mkdir`, `extract_commit` into the stage | constant paths | `mkdir` fails on an existing path | cleared |

Primitive: display and commit of agent-writable text (secrets)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `GES_PERL:63-64` C values, keys | S1, S2 | `hn`, `nm` | cleared |
| `GES_PERL:60` link targets | S3 | `hn` | cleared |
| `GES_PERL:66` path parts | S3 | an `@`-part hash only | **Finding 3** |
| `ges_snapshot:72` GES_WHY | scan stderr | `scan_vis`, `@` → `(hidden)` | the same non-`@` gap as Finding 3, if a reason names such a path. Not probed. |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | An entry's order or multiplicity is not in the hash, so the effective exec value can change unseen | Medium | B3 | `git-exec-state.sh:61,73` | Medium |
| 2 | When main sets no hooksPath, the fallback `@rel` uses every config's values and hides loop-worktree hooks that another repo runs | Medium | B3, B1 | `git-exec-state.sh:41-42,58` | Low |
| 3 | A non-userinfo URL token appears in plain text in `remote` F paths after a relative insteadOf rewrite | Medium | B3 → B4 | `git-exec-state.sh:66` | Low |

## Overall Assessment

The newest GES_PERL rules do what the A9, A10 and A11 fixes claim. The exact-depth hook drop keeps nested repos. A local-path remote drop removes only the `remote` record, and repos that later appear there stay visible (probe p4). The `@` rule now covers every field. Three gaps remain, and each is fixable in place within GES_PERL.

1. The record set drops entry order and multiplicity, because the wrapper strips the config file hash. So a same-uid loop's `git config --add` can turn on an already-accepted but previously overridden exec value with no change shown. This is the most important item to fix, because it breaks the "unchanged means git acts the same" reading of section 7c.
2. When main sets no hooksPath, A9's fallback reopens A9's own case.
3. The secrets rule is keyed to `@` alone.

No finding meets the HALT bar, and none depends on an attacker that S1 rules out. The endorsement claims are scoped and pending execution verification. Probe workdirs are `run-p1` to `run-p4` and `run-p2c` beside this report.
