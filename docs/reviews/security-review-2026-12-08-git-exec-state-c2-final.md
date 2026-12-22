Commit: 014fab74

# Security Review — feat/git-exec-state-c2 (final confirming pass, dispatch 2)

**Scope:** `git diff main...HEAD` (merge base e9e38cce), read as `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/final.diff`, plus the whole of `devcontainer-config/cc-exit-scan.sh` lines 160-1092 and the parts of `scripts/lib/dev-cycle-read.sh` (`git_harden`, `OPTION_AWK`, `ANSWER_AWK`, `ANSWERS_FILE_AWK`, `answers_index`, `check_answer`) and `devcontainer-config/install.sh` (`extract_commit`, `install_devcontainer`, `tree_hash`, `links_in`) that the diff calls into
**Date:** 2026-12-08
**Based on:** code-fact-check replicates `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final-r{1,2,3}.md` (as summarized in the brief); threat model H1, H2, S1 quoted from `main:docs/constraints.md` in the shared brief

## Trust Boundary Map

```
B1: [loop-writable main checkout + its .git (hooks, config, worktrees/, embedded repos)] → [git_exec_snapshot tag mode, read-only walk]           → [tagged raw records]
B2: [tagged raw records (paths and context tags the loop can shape)]                     → [GES_PERL: worktree-context drop, hashing, entry-order] → [kept records: digest output, hash, baseline]
B3: [container global config ~/.gitconfig, XDG config/attributes (loop-writable)]        → [_snap_extra, main context, base = main checkout]   → [kept records]
B4: [questions files + owner answers files on main's commit]                             → [check_answer, then GES_SEEN_AWK + ges_seen_files]     → [baseline write in the common git dir]
B5 (new): [repo commit STAGED_COMMIT]                                                     → [install.sh extract_commit → claude-home/devcontainer-config/, tree_hash, Dockerfile chown/chmod] → [root-owned /opt/claude-workflows/devcontainer-config/ sourced as gate code]
B6: [host launcher cc-isolated.sh, 2-arg git_exec_snapshot]                               → [same scan, tag mode off]                           → [host exit warning]
```

| Label | Source | Mutability | Trust, per sink class |
|---|---|---|---|
| S1 | files, links, dir names under the main checkout and its `.git` (hooks, configs, `worktrees/*`, `.git` files of embedded repos) | runtime-mutable (any same-uid loop) | UNTRUSTED for the drop decision, for exec (never executed: reads only) and for output (paths printed); the walk's subject |
| S2 | config values (remote URLs, insteadOf bases, aliases) | runtime-mutable | UNTRUSTED and SECRET-bearing toward output and baseline sinks (must be hashed) |
| S3 | context tag field (`-` or `%q` private git dir) | derived by the scan from S1 paths | trusted only as "which walk reached it"; the path text is S1-shaped, so a drop keyed on it is a guardrail (move 11) |
| S4 | `$HOME/.gitconfig`, `$XDG_CONFIG_HOME/git/{config,attributes}` | runtime-mutable inside the container | UNTRUSTED (all sinks); recorded as main-context records |
| S5 | questions-file entry text and answers files on `MAIN_SHA` | changes only through a merge to main | trusted for the owner's decision only as far as check_answer + GES_SEEN_AWK read it the same way; the Opened: field is hand-written (honest typos in scope) |
| S6 | `GES_PERL`, `GES_DATA`, `OPTION_AWK`-derived awk | code constants (image copy) | trusted |
| S7 | `cc-exit-scan.sh` / `cc-gitdir.sh` at `<lib>/../../devcontainer-config/` | deploy-time (image, root-owned) when run from `~/.claude/scripts`; repo copy when run from a checkout | trusted under H1 only via the image path (`cd -P` physical resolution) |

What crosses: S1/S2/S4 enter the scan (B1, B3), are reduced by GES_PERL (B2) to what the owner sees and to what the baseline stores; S5 decides whether a snapshot becomes the accepted baseline (B4); S7's staging (B5) is what makes the scan gate code under H1. The design's load-bearing assumptions are that the B2 drop removes only a standard loop worktree's own files, that hashing covers every secret-bearing field, and that the B4 accept rule reads every owner objection that check_answer compares.

## Findings

#### 1. ges_seen_files windows answers files by the raw Opened: text, so an objection in an answers file is skipped when Opened: is not a real day (fact-check finding, security implication)

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:129` and `:151` (consumer of `check_answer`, `scripts/lib/dev-cycle-read.sh:1436-1437`)
**Boundary:** B4
**Move:** 2 (implicit sanitization assumption), 4 (check/use in different functions)
**Confidence:** High (executed by all three fact-check replicates; mechanism re-read here)
**Legibility-target:** the decline path in `ges_baseline` and the "every answers-file line check_answer compares" claim in the research doc section 6

Evidence (verbatim): `[[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue` with `$2` set from `o="$(sed -n 3p <<<"$t")"`, the raw Opened: text, while `check_answer` does `realday "$opened" || opened=""  # the lib's one date rule`. With `Opened: 2026-13-45` (or any text realday rejects whose prefix sorts high, e.g. `2026-12-01 (est.)`, which sorts after `2026-12-01`), check_answer compares every answers-file line but reads a prose objection as `unrecognized`, which never conflicts; ges_seen_files then skips that file because its date sorts below the raw text, so `Q-NNN: no, find out who added this` is not seen and the baseline is written, accepting whatever the hash covers, a plant included. A typo in a hand-written Opened: field is an honest slip, so this is in scope.

**Recommendation:** Apply `realday` to `o` before calling `ges_seen_files` (`realday "$o" || o=""`), so its window is check_answer's; add the `2026-13-45` case to the accept-rule test.

#### 2. A relative core.hooksPath in the container's global config is resolved only in the main checkout, so hooks it names in an embedded repo are never recorded

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:62-63` (extras passed as `config "$HOME/.gitconfig" ...`), `devcontainer-config/cc-exit-scan.sh:977-978` (`_snap_config "$2" "$_snap_ws"`), `:1054` (`_snap_host_config` per embedded repo, which reads nothing under `git_harden`'s `GIT_CONFIG_GLOBAL=/dev/null`)
**Boundary:** B3, B1
**Move:** 5 (invert the model: what does the extras path not cover?)
**Confidence:** Medium (mechanism executed; it needs a relative global `core.hooksPath` that the owner has already accepted into a baseline, whose value the digest shows only as a hash)
**Legibility-target:** the research doc's Residuals list, which names only "a loop worktree's own relative-hooksPath hooks"

Evidence (executed, `fsec/probe2.sh`): with `~/.gitconfig` holding `core.hooksPath = .hk` and an embedded repo `sub/e`, adding `sub/e/.hk/pre-commit` left the kept records identical (`KEPT IDENTICAL (hidden)`), while the control `.hk/pre-commit` in the main checkout appeared as `+ F hook .../repo/.hk/pre-commit`; `git commit` in `sub/e` then ran the hook (marker written). On the host, the launcher's `_snap_host_config` resolves the user's global hooksPath in each embedded repo's working tree (`for t in "$wt" "$gd"`), but in the digest that walk reads `/dev/null`, and the replacement `_snap_extra` resolves relative values only against `$_snap_ws`. A loop that adds a hook, in good faith, to an embedded repo under `external/` (85% of the walk) is the case this section exists to surface. The same holds for a relative global `core.attributesFile`.

**Recommendation:** In tag mode, resolve the extras' relative `core.hooksPath`/`core.attributesFile` values in each embedded repo's working tree too (the embedded pass already iterates them; recording them in main context keeps them undropped), or list "embedded repos under a relative global hooksPath" as a residual beside the loop-worktree one.

#### 3. A .git file in the main checkout naming an outside linked worktree's private dir is dropped, with everything walked through it

**Severity:** Informational — out of scope (constraints S1)
**Location:** `scripts/lib/git-exec-state.sh:37-43` (the drop rule), `devcontainer-config/cc-exit-scan.sh:1051-1052` (the context a `.git` naming `*/worktrees/*` gets)
**Boundary:** B2
**Move:** 11 (bypass of the drop guardrail)
**Confidence:** High (executed)
**Legibility-target:** the research doc's pre-mortem item 2 ("a second `.git` naming it keeps them all") and the test case `x/.git  file`

Evidence (executed, `fsec/probe1.sh`): with a linked worktree outside the checkout (`$T/lw`, so its real `.git` is never walked) and a relative `core.hooksPath .githooks` in main's config, `mkdir x && cp "$T/lw/.git" x/.git` plus `x/.githooks/pre-commit` produced three tagged raw records (`F dotgit .../repo/x/.git`, `F hooksdir .../x/.githooks`, `F hook .../x/.githooks/pre-commit`, all in context `.../.git/worktrees/lw`), and GES_PERL kept none (`KEPT IDENTICAL (hidden)`); `git commit` in `x` ran the hook. The rule `@d > 1` counts only `.git` files found inside the checkout, so for a worktree outside it the first copy is taken as its working tree W. The test only covers an inside worktree (`.worktrees/in`), where the copy is the second `.git`. It needs a deliberately written `gitdir:` file, so it is out of scope under S1; an honest `cp -r` of an outside worktree into the checkout reaches the same drop but only carries that worktree's own tracked hooks.

**Recommendation:** Have the drop also require that W/.git is the path the worktree's own `P/gitdir` file names (the scan would record that file's first line in tag mode), or narrow the pre-mortem claim to worktrees inside the checkout.

#### 4. Config values are compared with line breaks and tabs folded to "?", and GES_PERL drops the config file's content hash

**Severity:** Informational — out of scope (constraints S1)
**Location:** `devcontainer-config/cc-exit-scan.sh:520-521` (`t="${val//$'\n'/?}"`, `${t//$'\t'/?}`), `scripts/lib/git-exec-state.sh:52` (`... if $f->[1] eq "config" || $f->[1] eq "include";  # entry-order stands in`)
**Boundary:** B2
**Move:** 11
**Confidence:** High (executed)
**Legibility-target:** the research doc section 2 sentence "The config file's own content hash is dropped from its F record, because every entry is already a C record"

Evidence (executed, `fsec/probe4.sh`): `alias.t = !echo a?touch ran` changed to `!echo a<LF>touch ran` left the kept records identical, and `git t` then ran the second command. The host report keeps the F content hash, which catches this; the digest relies on C records alone, which are lossy for these two bytes. Changing a `?` to a line break inside an alias is deliberate, not a slip, hence out of scope.

**Recommendation:** Hash the raw value in the scan's tag mode (or keep the F content hash and let entry-order explain it), so the C record is lossless where it is the only witness.

## Untested bypass candidates

- **Drop rule (B2):** a symlinked `.git/worktrees` dir (`_snap_nested` skips links, and the link loop walks it untagged, so main context, which over-reports); traced but not executed.
- **Drop rule:** a non-plain worktree or checkout path (spaces). The regex refuses it, so the records are never dropped (over-report); traced, not executed.
- **Accept rule (B4):** `seen — but revert X` and `seen, no` read as keep under the leading-token rule GES_SEEN_OPT inherits from OPTION_AWK. That is the documented Q-434 [2] grammar ("starting seen"), so this is not a finding. Not executed.
- **Secrets:** a token without `@` in an existing made-local remote path, or in a `_snap_fail` reason (`cannot enter <path>`) shown through GES_WHY. These are the stated residual class, not executed again.
- **Launcher, temp names:** moving the `u:`/`t:` keys into `_snap_seen` changes the `${#_snap_seen[@]}` counter used in temp-file names. Traced as still unique (the counter only grows, and each name is taken after an insertion), and probe3 showed identical records. Collisions under deep nesting were not tested specifically.

## Endorsement Claims

- **Claim:** With the third argument absent, the branch's `git_exec_snapshot` emitted byte-identical records to main's on one repo with an inside and an outside linked worktree, an embedded repo, a bare relative remote, path-like `remote.pushDefault`/`branch.*.pushRemote`, a global insteadOf rule and relative hooksPath, an include, and a worktree's untracked hook dir.
  **Location:** `devcontainer-config/cc-exit-scan.sh:998-1092`
  **Evidence:** executed (`fsec/probe3.sh`: 65 lines each, `LAUNCHER IDENTICAL`)
  **Verified:** old (`main:`) and new scan, sourced in separate bash processes, on that one fixture, with GNU tools in this container
  **Not verified:** the host's bash and git versions, plus the error-text path. Error text changes because the embedded loop now reads `_snap_dotgit_target` before `_snap_dotgit`: an over-cap `.git` file fails with "too large to read" where it used to fail with "too large to hash".
  **route: code-fact-check**

- **Claim:** `install_devcontainer` extracts the two scan files from `STAGED_COMMIT` (not the working tree) into `claude-home/devcontainer-config/` by basename, inside the tree that `links_in` and `tree_hash` cover, and the Dockerfile's `chown -R root:root /opt/claude-workflows` plus the `*.sh` 0555 find cover them.
  **Location:** `devcontainer-config/install.sh:507-512`, `:268-298`, `:689-716`; `devcontainer-config/Dockerfile:508, 523-528`
  **Evidence:** read-static
  **Verified:** `extract_commit` uses `git archive "$commit"` and `mv ... "$dir/$(basename "$item")"`; `tree_hash`/`links_in` run `find` over `$dir/$pfx$name` for `claude-home`
  **Not verified:** the built image's actual modes (the research doc's `stat` host step); `link-claude-home.sh` not linking `devcontainer-config/` into `~/.claude`
  **route: code-fact-check**

- **Claim:** `ges_baseline` writes exactly the snapshot whose hash it compared with the entry's hash line, through `mktemp` in the common dir and `mv -f`. That replaces a link at the baseline path rather than writing through it.
  **Location:** `scripts/lib/git-exec-state.sh` (`ges_baseline`, the `h=`/`[[ "$h" == "$hs" ]]`/`mv -f -- "$t" "$b"` lines)
  **Evidence:** read-static
  **Verified:** `$2/now` is hashed and then copied with no re-snapshot in between; `[[ ! -d "$b" ]]` comes before `mktemp -- "$b.XXXXXX"`
  **Not verified:** `ges_section`'s reading of a baseline that is a link. That path refuses through `[[ -f "$b" && ! -L "$b" ]]`, which was read but not run.

- **Claim:** Every C value, non-plain key subsection, W path, link target, missing remote path and `@`-holding path segment is hashed before output or baseline, as far as the records GES_PERL accepts.
  **Location:** `scripts/lib/git-exec-state.sh:30-56`
  **Evidence:** read-static (plus the branch's own SECRET1-4 test)
  **Verified:** each record class's rewrite in GES_PERL and the final `s{[^/\t]*\@[^/\t]*}{hn($&)}ge`
  **Not verified:** existing made-local remote paths and `_snap_fail` reasons carrying a token without `@` (stated residual)
  **route: code-fact-check**

## Primitive sweep

Primitive: process exec / interpreter with built program text
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git-exec-state.sh` `perl -e "$GES_PERL" "$GES_DATA"` | S6 | code constants; records on stdin | cleared |
| `git-exec-state.sh` `awk -v id="$1" "$GES_SEEN_OPT"'NR == n ...'` / `"$FENCE_AWK$GES_SEEN_AWK"` | S6 program; id from S5 | `^Q-[0-9]+$` checked at `dev-cycle.sh` arg parse; program built from OPTION_AWK, emptied if reshaped | cleared |
| `git-exec-state.sh` `git cat-file blob "$MAIN_SHA:$p"` | S5 path from `ls-tree` | argv element; `isanswers` path form | cleared |
| `cc-exit-scan.sh` `git config --file "$f" --no-includes --list` (from `/`) | S1/S4 paths | argv; no repo discovery; reads only | cleared (probe: plants did not run; the branch test agrees) |
| `cc-exit-scan.sh` `git config ... --list` (no `--file`, `_snap_host_config`) | environment | under `git_harden`, reads `/dev/null` + command-line pairs | cleared; it is why Finding 2 exists |
| `cc-exit-scan.sh` `find -P "$@"` | S1 | `-P`, NUL-separated | cleared |
| `dev-cycle.sh` / lib `source "$GES_LIB"`, `source "$GES_SCAN"` | S7 | regular file, not a link, `bash -n`; physical `cd -P` path | cleared for the image path; a checkout-run copy has the same trust as the lib itself |

Primitive: file write / path construction
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `ges_baseline` `mktemp -- "$b.XXXXXX"`, `mv -f -- "$t" "$b"` | `git rev-parse --git-common-dir` (S1-influenced) | `! -d`; mv renames over a link | cleared (a loop editing the baseline is out of scope S1) |
| `ges_snapshot` `> "$1.raw"`, `.why`, `.kept` | ges_run's `mktemp -d` | TMPDIR exported to it; `rm -rf` after | cleared (raw values sit in a 0700 dir until removal) |
| `install.sh` `mkdir`/`extract_commit` into `$stage/claude-home/devcontainer-config` | STAGED_COMMIT | private `mktemp -d` stage; link checks | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Raw Opened: windows answers files; objection skipped, baseline written | Medium | B4 | `scripts/lib/git-exec-state.sh:129,151` | High |
| 2 | Relative global hooksPath: hooks in embedded repos unrecorded | Medium | B3, B1 | `scripts/lib/git-exec-state.sh:62`; `cc-exit-scan.sh:977-978,1054` | Medium |
| 3 | `.git` copy naming an outside worktree hides itself and its hooks | Informational (out of scope S1) | B2 | `scripts/lib/git-exec-state.sh:37-43` | High |
| 4 | Values folded `\n`/`\t`→`?`, config content hash dropped | Informational (out of scope S1) | B2 | `cc-exit-scan.sh:520-521`; `git-exec-state.sh:52` | High |

## Overall Assessment

The core trust story holds on the paths read and run. The scan runs nothing. Launcher mode emitted identical records on a varied fixture (B6), so the host boundary looks unchanged. Main-context records are never dropped, because `_snap_once` lets main re-walk anything a worktree reached first, and GES_PERL drops only non-`-` contexts. Secrets are hashed in every record class apart from the stated residuals. The install.sh staging extracts from the commit into the hashed, root-owned image tree, as H1 requires. Two in-scope gaps remain, and both can be fixed in place. Finding 1, the raw Opened: window, can let an owner's objection pass when the entry carries a malformed date. It is a one-line fix and the single most important item, because it lets a plant become the accepted baseline. Finding 2 means the container-global relative hooksPath is resolved only in the main checkout. It needs a fix or a named residual. Findings 3 and 4 need deliberate crafting and are out of scope under S1. They are worth narrowing in the docs, because the pre-mortem claims coverage the code gives only to worktrees inside the checkout. The review found nothing else within the code paths read. The endorsement claims marked `route: code-fact-check` still await execution verification, apart from the launcher-equivalence probe.

## Goal-Alignment Note

The goal is a final confirming pass before merge. This review read the whole diff and the scan's whole walk, and it executed four probes (`/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/fsec/probe{1..4}.sh`, each in its own temp dir, all finished under `timeout`). It is not clean. There are two Medium findings at B4 and B3. Finding 1 is the fact-check's known Opened: case, confirmed here as security-relevant. Finding 2 is new. No red-level (Critical/High) issue was found. The two Informational items are reported once, as the S1 rule requires, and do not count toward a fix round.
