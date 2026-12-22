# Security Review — feat/git-exec-state-c2 (pass 1)

**Scope:** full branch, `git diff e9e38cce..HEAD` (scripts/lib/git-exec-state.sh, scripts/dev-cycle.sh, scripts/lib/dev-cycle-read.sh GATE_CODE, devcontainer-config/install.sh, skills/dev-cycle/SKILL.md, tests), with the sourced devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh read as enclosing code
**Date:** 2026-12-07
**Based on:** the Stage 1 code-fact-check findings in the brief (remote userinfo via a relative insteadOf base; silent `set -u` death; std-worktree hook drop by path prefix)
**Threat model:** H1 and S1 from `docs/constraints.md` on main, as pasted in the brief (a hostile loop, branch or planted config is out of scope; honest slips by a same-uid loop are in scope)

Commit: a0585514

## Trust Boundary Map

```
B1 (new): [main checkout's .git, worktrees, embedded repos, hooks, config — loop-writable]  → [git_exec_snapshot + GES_PERL filter/hash]   → [section 7c text, copied into you: fyi entries and cycle records (committed)]
B2 (new): [container ~/.gitconfig, XDG git config/attributes — loop-writable]               → [ges_global (_snap_config) + GES_PERL]        → [section 7c text, committed]
B3 (new): [questions.md / questions-archive.md on main's commit (owner + agents)]           → [check_answer + GES_ENTRY_AWK]                → [baseline write in <common dir>/cw-git-exec-state]
B4 (new): [<common dir>/cw-git-exec-state — loop-writable]                                   → [ges_section header/regular-file check]       → [unchanged / changed verdict]
B5 (new): [lib's own location (image /opt/claude-workflows or a checkout's scripts/)]        → [cd -P physical resolution, -f/! -L/bash -n] → [sourced cc-exit-scan.sh + cc-gitdir.sh (gate logic, H1)]
B6 (moved): [repo commit at STAGED_COMMIT]                                                   → [install.sh extract_commit, review, tree_hash] → [image claude-home/devcontainer-config, root-owned 0555]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | repo config values (remote URLs, insteadOf rules, hooksPath, includes) in the main checkout and embedded/linked repos | runtime-mutable (any loop) | UNTRUSTED for exec sinks (never run: H1) and for output sinks (may carry credentials; output is committed) |
| S2 | container global config (~/.gitconfig, XDG) | runtime-mutable | UNTRUSTED for exec and output sinks; commonly holds credential-bearing `url.<base>.insteadOf` rules |
| S3 | file-system layout under .git and the working tree (hooks, worktrees/, .git files) | runtime-mutable | UNTRUSTED for the std-worktree drop decision (path prefixes decide what is hidden) |
| S4 | questions files on main (entry status, answer line, hash lines) | runtime-mutable (owner; agents via merges) | trusted for "owner has read this" only as far as the answer text says so |
| S5 | baseline file in the common git dir | runtime-mutable | untrusted (header and type checked; hostile edits out of scope, S1) |
| S6 | GES_SCAN path (lib location) | deploy-time in the image; runtime-mutable in a checkout run | trusted only from the image (root-owned); checkout run is H1's stated interim exception |
| S7 | Q-NNN argument | request-time (CLI) | validated `^Q-[0-9]+$` before use |

The diff reads loop-writable git state (B1, B2) and turns it into text that the skill tells the agent to quote into committed entries, so the output boundary (secrets in committed text) matters as much as the exec boundary. The approval boundary (B3) converts an owner answer into a baseline that silences the section afterwards. Gate logic is sourced from the image by physical path (B5), which I confirmed holds through a symlinked `~/.claude/scripts`.

## Findings

#### 1. Any answer, including a refusal, approves the baseline

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:139-144`; `skills/dev-cycle/SKILL.md` step 4 (section 7c lines)
**Boundary:** B3
**Move:** 5 (invert the access-control model)
**Confidence:** High

`ges_baseline` accepts `check_answer` results `keep`, `drop`, `done` and `unrecognized` alike. `drop` is an answer of `[2]`/`2`/`drop`, and `unrecognized` is any prose (dev-cycle-read.sh:1157: "Anything else ... is unrecognized, and the user is asked again"). So an owner who answers the `you: fyi` entry with `Q-NNN: not mine, find out who added this hook` or `Q-NNN: [2]` has the baseline written by the next cycle anyway (the skill runs `--git-exec-baseline` for any ANSWERED entry carrying the hash). From then on section 7c reads "unchanged" with the hook still in place, which is the opposite of what the owner said. Only the record says otherwise; nothing re-asks. A related gap: the first-run list is cut at 50 lines (`ges_list`) and hides `GES_DEFAULTS` keys by name, but the hash the owner approves covers every record. An answer of "seen" therefore also approves records the owner was never shown.

**Recommendation:** Accept only an explicit acceptance: `keep` (`[1]` = "expected, baseline it") or an exact `seen` token. Make `drop` and other prose refuse with "the answer does not accept the state". When the list was cut, have the entry say so, or refuse to baseline a cut list until the owner answers with the count.

#### 2. A `set -u` death in the sourced scan fails silent, not closed (H2)

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:161` (`ges_run`), `scripts/dev-cycle.sh:810-811` and `237-238`
**Boundary:** B5 (and B1: the snapshot's inputs reach the dying code)
**Move:** 3 (error path)
**Confidence:** High (mechanism established by the Stage 1 fact-check; consequence traced here)

`ges_run` runs the function in `( ... ) || rc=$?`. Errexit is suppressed in that context, but `set -u` is not, so an unbound name kills the subshell. Section 7c then prints only its heading: no NOT-checked line and no hash line. The caller swallows the result with `|| true`, and the digest exits 0. The skill's instruction ("copy the hash line, or its NOT checked line") then has neither line to copy, so the record carries nothing and no work item is filed. The research doc's pre-mortem item 5 says a drift in the scan's private names fails closed under `set -u` ("NOT checked"). That is exactly the case that fails silent. The coupling is real: `ges_global` re-declares about 20 of `git_exec_snapshot`'s private locals by name. Baseline mode exits 1 with no output, which contradicts the "one line, exit 0" contract the skill relies on.

**Recommendation:** In both callers, treat a non-zero `ges_run` as NOT checked: `ges_run ges_section "$rec" || echo "$GES_NC the check stopped before it finished (exit $?)"`, and for baseline mode `|| ges_refuse "the check stopped before it finished"`. `ges_section` returns 0 on every handled path, so non-zero only ever means death. Add a bats case that unsets one `_snap_*` local and asserts the NOT checked line.

#### 3. Credential-bearing remote URLs reach committed text in plain text or as weak, unsalted hashes

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:42-73` (GES_PERL), `cc-exit-scan.sh` `_snap_remote`/`_snap_match`/`_snap_fail`; skill line "file one `you: fyi` entry quoting the records"
**Boundary:** B1, B2
**Move:** 6 (follow the secrets)
**Confidence:** Low (plain-text leak needs an unusual config); Medium (hash path)

There are two channels into text the skill tells the agent to commit:
(a) **Plain text** (fact-check finding, confirmed by reading). The F-record path field is never hashed. A remote URL with userinfo that an insteadOf rule with a relative base rewrites (`${base}${url#value}`) becomes a "local path" inside the checkout. `_snap_remote` then records it as `F remote <path> missing`, userinfo included. The same string also reaches `_snap_fail` reasons (`cannot stat %s`), so it can appear in GES_WHY on the NOT checked line. A url.<base> subsection that is itself a local path inside the checkout is also printed raw, as an F path, even though `nm()` hashed it in the C record.
(b) **Offline-guessable hashes.** Each value becomes 16 hex of an unsalted SHA-256 (64 bits). For `remote.origin.url = https://user:pass@host/org/repo`, everything but the password can be inferred from the repo. A low-entropy password can then be recovered offline from a committed questions entry wherever that repo is pushed (the owner's other repos run the same dev cycle). Tokens (ghp_, glpat-) are high-entropy and safe under (b).

**Recommendation:** Hash F-record paths of kind `remote` (and any path derived from a URL or insteadOf base) as GES_PERL does W records. Pass GES_WHY through a filter that drops anything after `@`. Key the value hash with a per-repo secret, for example an HMAC key in `<common dir>/cw-git-exec-state.key`, created 0600 on first run and never printed. The hashes then stay comparable within a repo but can't be guessed offline.

#### 4. The std-worktree drop hides hooks that main's own config makes git run

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:59-65` (GES_PERL `@wt` drop)
**Boundary:** B1 (S3 decides what is hidden)
**Move:** 11 (bypass enumeration on a filter)
**Confidence:** Medium

The drop removes every `hooksdir`/`hook` record under a std worktree's working-tree prefix (`/workspace/.claude/worktrees/x/`, `/workspace/.worktrees/x/`), keeping only records with a `/.git/` component. The rule is meant to cover a worktree's own relative-hooksPath hooks, a stated residual. It also hides records that come from other walks:
- (i) An absolute `core.hooksPath` in main's config pointing into a loop worktree (fact-check). The C entry shows once, when it is set. Later edits to the hook files are invisible, though every git call in the main checkout runs them.
- (ii) A bare repo used as a local remote inside a loop worktree (`remote.x.url=./.worktrees/wt/up.git`). Its `hooks/pre-receive` path is `.../up.git/hooks/...`, which has no `/.git/` component, so it is dropped, though a push from main runs it.
- (iii) An embedded repo made with `--separate-git-dir` whose git dir sits inside a loop worktree.

All three are honest-slip reachable: a loop builds a fixture or helper repo in its own worktree and wires it into main's config. They are absent from the research doc's residual list.

**Recommendation:** Drop a `hook`/`hooksdir` record only when it came from the worktree-relative walk: when its path equals `<wt>/<rel>` for a relative `core.hooksPath` value seen in a C record. Never drop by bare prefix. Or keep the records and exclude them only from display. Failing either, list (i) to (iii) as residuals.

#### 5. A removed `branch.*` entry reads as data, not a change

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:92-95` (`ges_split`)
**Boundary:** B4
**Move:** 11
**Confidence:** Medium

Any baseline C record whose key starts with `branch.` and is absent now is classed as data-only. A branch's deletion therefore never flags. That includes `branch.<b>.pushremote`, whose removal changes which configured remote a push goes to. All remotes it could fall back to are already recorded, so this hides nothing new that can run. The section says "unchanged" while the hash line differs from the baseline's.

**Recommendation:** Limit the "removed branch is data" rule to keys under GES_ALLOW, or to branches whose `branch.<b>.merge` also went, i.e. the branch was deleted.

## Untested bypass candidates

- **GES_ALLOW data-only regex** (`branch\..*\.(vscode-merge-base|github-pr-base-branch|github-pr-owner-number) `). Traced, not executed: (1) a subsection with a space or `:` becomes `#hash` and cannot match; (2) a subsection ending in an allowlisted name (`branch.x.vscode-merge-base.remote`) does not match, because a space must follow the name; (3) case variants are lowercased by git before the regex. Not executed against a live `git config --list` of crafted keys, for example a subsection containing a literal tab, which `_snap_config` maps to `?`.
- **std-worktree candidate rule:** a `.git` file at a non-worktree location inside the checkout, naming `.git/worktrees/<n>`, makes that directory a "working tree" whose hooks are dropped. Traced only. A container-form `gitdir: /workspace/...` .git file when the host ws differs from `/workspace` was not exercised.
- **Plain-text F paths from `url.<base>.insteadOf` bases** that are local paths inside the checkout and carry userinfo-like text: traced, not executed.
- **GES_WHY carrying stderr from tools other than `_snap_fail`** (the scan's `{ ... } 2> why` takes the last stderr line of anything that wrote one): not enumerated tool by tool.

## Endorsement Claims

- **Claim:** The lib resolves the scan by physical path, so a run through `~/.claude/scripts` (a symlink into `/opt/claude-workflows/scripts`) sources `/opt/claude-workflows/devcontainer-config/cc-exit-scan.sh`, not a file beside the link.
  **Location:** `scripts/lib/git-exec-state.sh:14`
  **Evidence:** executed
  **Verified:** a probe in the scratch dir: `cd -P -- <home>/scripts/lib/../..`, with `<home>/scripts` a symlink to `<opt>/sc`, printed `<opt>` (bash resolves the links before `..`).
  **Not verified:** dev-cycle.sh's `SCRIPT_DIR` as computed when d6 invokes the image copy (whether it is the `/opt` path or the `~/.claude` link).
  **route: code-fact-check**
- **Claim:** `git config --file F --no-includes --list`, as the scan calls it, does not list the `GIT_CONFIG_COUNT` entries that `git_harden` exports, so the hardening keys do not show up as C records of the repo's config.
  **Location:** `cc-exit-scan.sh` `_snap_config`
  **Evidence:** executed
  **Verified:** with `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=core.hooksPath`, the listing of a one-entry file printed only `a.b=c`.
  **Not verified:** `_snap_host_config`'s `git config --list` without `--file`, which does include them (they resolve outside the checkout and are not walked; read, not run).
- **Claim:** install.sh's new staging goes through `extract_commit`, so the two files come from `STAGED_COMMIT` and pass its symlink and NUL refusals. They then sit inside the `claude-home` PAYLOAD item that `tree_hash`, `review_diff` and `links_in` cover before and after the copy.
  **Location:** `devcontainer-config/install.sh:510-512`, 268-325, 535-603
  **Evidence:** read-static
  **Verified:** the read of `install_devcontainer`, `extract_commit` and the PAYLOAD list; the Dockerfile's `COPY claude-home/ /opt/claude-workflows/` and its chown root / chmod 0555 RUN.
  **Not verified:** that the bless's boundary manifest (`cc-isolated.sh --bless`) hashes nested files under `claude-home/devcontainer-config/`, and the root:root 555 result in a built image (the research doc's host step).
  **route: code-fact-check**
- **Claim:** The baseline write replaces the target by rename (`mktemp` beside it, then `mv -f`), so a symlink at the baseline path is replaced, not written through. The written content is the same snapshot file whose hash was compared with the entry's.
  **Location:** `scripts/lib/git-exec-state.sh:153-158`
  **Evidence:** read-static
  **Verified:** the read of `ges_baseline` from the hash compare to the `mv`.
  **Not verified:** behaviour when `<common dir>` itself is not writable (the refuse path), not exercised.
- **Claim:** Every line that section 7c prints from records or reasons goes through `scan_vis`, or is fixed text.
  **Location:** `scripts/lib/git-exec-state.sh:80, 109, 120, 122`
  **Evidence:** read-static
  **Verified:** each echo and pipeline in `ges_section` and `ges_snapshot`.
  **Not verified:** `ges_refuse` lines in baseline mode, which print `check_answer`'s text (repo headings) without `scan_vis`.

## Primitive sweep

Primitive: process exec / sourcing (H1)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh:21` `source "$GES_SCAN"` | S6 | physical path, `-f`, `! -L`, `bash -n` | cleared: image copy root-owned; checkout run is H1's interim exception |
| `cc-exit-scan.sh:12` `source .../cc-gitdir.sh` | S6 | same dir, checked by ges_load | cleared |
| `dev-cycle.sh:235` `source "$GES_LIB"` | S6 | `-f`, `! -L`, `bash -n` | cleared (same reasoning) |
| `git config --file F --no-includes` (`_snap_config`, `_snap_cfg_hooks_file`, `_snap_worktree_of`) | S1, S2 | cwd `/`, `--no-pager`, no includes | cleared: reads only (executed probe for env config above) |
| `git config --list --show-origin` (`_snap_host_config`) | S2 (hardened to /dev/null) | cwd `/` | cleared |
| `git rev-parse --git-common-dir` (`ges_base`) | repo cwd | git_harden (hooksPath /dev/null, fsmonitor false) | cleared: rev-parse runs no hook or fsmonitor |
| `perl -e "$GES_PERL" "$ws"` | S1 records on stdin | static code; `$ws` used in `index`, not a regex | cleared |
| `awk -v id="$1"` (GES_ENTRY_AWK) | S7 | `^Q-[0-9]+$` | cleared |

Primitive: path construction / file write
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `ges_baseline` `mktemp "$b.XXXXXX"` + `mv -f` | S5 path from rev-parse | `! -d`, rename | cleared (endorsement above) |
| `ges_snapshot` `$1.raw/.why/.kept` | ges_run's mktemp -d | private temp dir | cleared |
| `ges_split` awk `print > d "/" ...` | ges_run's temp dir | fixed names | cleared |
| `install.sh` `mkdir "$stage/claude-home/devcontainer-config"` + `extract_commit` | repo commit | stage is fresh mktemp; mkdir fails on existing | cleared |

Primitive: output of secrets (committed text)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| GES_PERL C values / subsections | S1, S2 | `hn()` unsalted 64-bit | Finding 3(b) |
| GES_PERL F paths (`remote`, `include`, `hooksdir`, `attributes`) | S1, S2 | none (by design) | Finding 3(a) for `remote`; others cleared (paths, not credentials) |
| GES_WHY (`tail -n1 .why`) | `_snap_fail` reasons | `scan_vis` only | Finding 3(a) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Any answer, including a refusal, approves the baseline; a cut list is approved unseen | Medium | B3 | `git-exec-state.sh:139-144` | High |
| 2 | `set -u` death in the sourced scan prints neither NOT checked nor hash; baseline mode exits 1 silent | Medium | B5, B1 | `git-exec-state.sh:161`, `dev-cycle.sh:811, 238` | High |
| 3 | Credential URLs reach committed text: plain F `remote` paths and GES_WHY; unsalted 64-bit value hashes | Medium | B1, B2 | `git-exec-state.sh:42-73` | Low / Medium |
| 4 | Std-worktree prefix drop hides hooks main's config runs (absolute hooksPath, bare remotes, separate git dirs in a worktree) | Medium | B1 | `git-exec-state.sh:59-65` | Medium |
| 5 | Removed `branch.*` entries read as data | Informational | B4 | `git-exec-state.sh:92-95` | Medium |

## Overall Assessment

The exec side holds up within the paths read. The snapshot runs nothing from the repo (config is read with `--file --no-includes` from `/`, and files only with find/stat/sha256sum). The scan is sourced by physical path from the root-owned image copy (executed probe). install.sh's staging goes through the existing commit-only, link-refusing, review-hashed path. The problems are on the output and approval side. Owner approval is too loose (Finding 1): a refusal written as prose or `[2]` approves the baseline, which then silences the section. The section can fail silent instead of closed (Finding 2), contrary to the research doc's own pre-mortem. Credentials can reach committed entries, in plain text in an edge case and as offline-guessable hashes (Finding 3). The worktree filter hides more than the stated residual (Finding 4). All four can be fixed in place in `git-exec-state.sh` and the skill lines, with no architectural change. The most important fix is Finding 1: accept only an explicit acceptance answer, because every later "unchanged" rests on it. No findings beyond these within the code paths read; the endorsement claims are pending execution verification.
