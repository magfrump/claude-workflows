# Research: the merge gate runs a repository's filter drivers

Brief: `docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md` (read at d76eb925). Branch `fix/gate-pin-filter-drivers`, dispatched at d76eb925. Policy: review.

Reproduction: `bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats` run against main's `scripts/build-loop.sh` (a `git archive d76eb925 scripts test` copy with this branch's test files dropped in) fails 9 of the 10 cases it now selects, all but the lfs fast-forward case, which passes on both; on this branch all pass. The first seven are the original reproduction (6 of 7 fail at main); the GIT_CONFIG case (review pass 1) and the two GIT_DIR cases (review passes 2 and 3) were added with their fixes.

## What the code does at main

`git_harden` (`scripts/lib/dev-cycle-read.sh`) exports `HARDEN`'s config pairs as `GIT_CONFIG_KEY_n`/`GIT_CONFIG_VALUE_n` for every git call in the process. It pins hooks, fsmonitor and `core.attributesFile`, but no filter driver. A filter is chosen by an attribute (`.gitattributes`, `info/attributes`) and defined in config (`filter.<name>.clean|smudge|process|required`), so any repository config the gate's own git calls read can make them run a command. The design pass merged at ab327abf (`docs/working/research-2026-12-03-git-hooks-config-writes-design.md`, its residual section) named five calls. This pass found seven:

| Site (line at main) | Mode | Call | Kind | Confirmed at main by |
|---|---|---|---|---|
| `checkout_gate` (1642) | `--check`, self-merge | `git status` in the checkout | read | check case "runs no filter driver planted ...": main refuses ("git status failed") because the planted process filter ran; the lfs case: main passes a stat-stale file the pin reads raw |
| `land` W check (2038) | `--merge` into W (and `--land-cycle`) | `git -C W status` | read | merge case "a planted clean filter cannot hide an edit": main merges and the fast-forward overwrites the owner's same-size edit, which the lying clean filter hid from that status |
| `land` restore (2063) | `--merge` into W (and `--land-cycle`) | `checkout-index -f` | write | scratch probe: a smudge filter's marker appears |
| `land` fast-forward (2073) | `--merge` into W (and `--land-cycle`) | `merge --ff-only` | write (and reads: its up-to-date check runs clean) | merge lfs case (smudge marker, content written); the existing "ordinary git setup" case's clean marker |
| `free_one` (2261) | `--free-worktrees` | `worktree remove` (its clean check is a child `git status`) | read | free case: main leaves the clean marker |
| `wt_base` (2222), not in the design's list | `--start`, `--prompt`, `--worktree-base` | `git -C MAINWT status -- .worktrees` | read | dispatch case: main leaves the clean marker (a tracked file in the base) |
| `dispatch` (2187), not in the design's list | `--start`, `--prompt` | `git worktree add` | write | dispatch case: smudge marker, content in the loop's worktree |

The ff case also shows the harm is not only execution: at main a planted clean filter that prints main's bytes hid an owner's edit from the W status, and the fast-forward then overwrote it.

## Design (divergent design, seeded with docs/constraints.md and the brief)

Motive (S5): real. H1 says gate logic never comes from config an agent session writes, and the status calls' verdicts come straight from the filter's output. A same-uid loop's honest slips (`git lfs install --local`, `nbstripout --install`, following repo text) write exactly these keys (S1 scope).

Options:

- **A. Pin all seven.** No filter runs anywhere in the gate. But an empty smudge in the fast-forward, the restore and `worktree add` writes git-lfs pointer files where the owner (or the loop) expects content: every merge into the owner's main checkout of an lfs repository set up with `git lfs install --local` would leave pointers until the owner runs `git lfs checkout`. (With lfs in global config, as plain `git lfs install` writes it, that already happens at main, since git_harden reads no global config: see residuals.) That changes what the owner's checkout receives, silently (S10, S5's real-use value).
- **B. Pin the four read-only calls (both statuses, the base status, `worktree remove`); leave the three writes (restore, fast-forward, `worktree add`) unpinned.** Every gate verdict read from a work tree comes from git's raw view, not from a filter. For a filter defined in the repository's own config and chosen by its own attributes, the writes produce what the owner's own git would. The fast-forward writes again (or deletes) every path the restore wrote (restored paths are paths the merge changes), so pinning the restore would not keep the filter off those paths (S1: no restriction whose bypass is already allowed).
- **B'. B plus the restore** (the brief's "all but the fast-forward"). Dominated by B: the filter still runs in the very next call, and the restore's output (in the failure window between them) would differ from what the owner's git writes.
- **C. Status quo, comment corrected.** Fails H1: the status verdicts stay filter-sourced, and the edit-overwrite case above stays live.
- **D. Refuse a repository with any `filter.*` key** (as `install.sh`'s `git_state_gate` does). Refuses every lfs or nbstripout repository: FP-113's shape (an overbroad guard failing every existing clone), and S1 friction for no gain over B.

Path A: B dominates. It survives H1 for every verdict, H2 (a failed read refuses and names the gap; a status refusal names the way forward), H3 (bats only), H4 (no judgment), S3 (git_harden's own pair mechanism), S8 (one function, one `git revert`). It does not change what the owner's main checkout receives (the writes are unpinned), so per the brief's criterion 2 it is not a tentative pick and there is no owner question. This departs from criterion 1's "no marker at each of the five sites" for the two write sites, on purpose, per criterion 2's lfs weighing.

Smaller choices, one line each:
- Pair transport: `GIT_CONFIG_KEY_n` env pairs after `HARDEN`'s, not `git -c`: `-c` splits at the first `=`, so a driver named `a=b` would pin the wrong key (tested).
- Name source: `git config --name-only -z --get-regexp '^filter\.'`, run with `GIT_CONFIG` unset (git config alone reads that legacy variable's one file in place of the repository's; review pass 1 security F1), at the call's own directory (includes and `config.worktree` counted, as the call itself reads them), plus each populated submodule below it, since status recurses into submodules and git passes the pairs to that child (probed, tested).
- Values: `clean`, `smudge`, `process` empty (git treats an empty command as no filter) and `required=false`, without which `filter.lfs.required=true` makes status exit 128 (the design's probe; the lfs cases here pass).
- A failed name read refuses (`FGIT_WHY`), never runs the call unpinned (H2); tested with a git shim.
- In `wt_base` fgit writes to a file, not `$(...)`, so its reason (`FGIT_WHY`) and the false-refusal note survive into the refusal (review pass 3).
- fgit refuses when `GIT_DIR`, `GIT_WORK_TREE`, `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY` or `GIT_COMMON_DIR` is set (`stray_vars`, as the state gate): its name reads would follow the variable while a submodule's status drops it and runs its own filter unpinned (final review security F1). Before, only the self-merge `--check`/`--merge` path (checkout_gate) and the modes behind caller_gate refused them. Now `--merge --approved` and `--land-cycle` refuse them when the default branch is checked out in a worktree (W), and `--start` and `--prompt` on the default worktree base; with `--dir`, a reused worktree or no such checkout no fgit call runs, and no call there reads a work tree with filters (review pass 3 security). The orchestrator's `--state` refuses them each iteration.

## Residuals (stated, not closed)

- Global lfs config (for the cycle, pre-existing at main): git_harden sets `GIT_CONFIG_GLOBAL=/dev/null`, so a filter defined only in the owner's global config (plain `git lfs install`) is read by no gate call. The fast-forward into the owner's main checkout then writes lfs pointer files where the owner's own git writes content (review pass 1 fact-check claim 9b, probed). This branch neither causes nor fixes it; it may deserve its own brief.
- Enumeration window: a filter name written to the shared config, or a submodule populated, between fgit's read and its call is not pinned. Under S1 an honest concurrent filter gives the owner's own answer; a lying one is a hostile author. git has no wildcard key to close it.
- Cost: fgit lists the whole index (and each populated submodule's) even for `wt_base`'s status limited to `.worktrees`; about 0.02 to 0.05 s per 100k entries after the grep pre-filter, by host (review passes 3 and 4) (review pass 1 performance F3, rubric C3). Revisit if `--start` is measured slow.
- Relocated submodule work tree: fgit finds nested submodules by a `.git` under DIR/PATH, so a nested submodule populated only under a submodule's `core.worktree` elsewhere is not pinned (review pass 3 submitted claim 13b, probed). An unusual layout; revisit if a repository the gate serves uses `core.worktree` in a submodule.
- A smudge or process filter that fails (git-lfs missing from the gate's PATH with `required=true`) or hangs can stop the fast-forward part way through W, as at main.

- A filter still runs in the three write calls: land's `checkout-index` and `merge --ff-only` in the owner's main checkout, and the `worktree add` of `--start` and `--prompt`. For a filter in the repository's own config, chosen by its own attributes, that is what the owner's own `git merge` or `git worktree add` would run; the gate's verdicts no longer depend on it, because the W status that guards the fast-forward is pinned.
- False refusal: under the pin git reads a filtered file whose stat changed (or is racily clean, as files just written in the same second as the index are) raw, so in an lfs or nbstripout repository it can read as modified where the owner's git sees it clean. The gate then refuses (fail closed), and the checkout, merge and free refusals now end with the way forward: the owner's own `git status` there refreshes the index (one run a second or more after the write; in the same second the file stays racily clean, review pass 4). In `wt_base` (`--start`, `--prompt`, `--worktree-base`) the refusal still names `.gitignore`, and the note follows it when git status listed a tracked entry (review pass 4: never for untracked entries alone). Revisit if this fires in real use more than rarely.
- Other config families (brief's out-of-scope note): none found that the gate's work-tree calls would run once hooks, fsmonitor and filters are pinned. `diff.*.textconv`/`diff.external` are kept off by `--no-textconv --no-ext-diff` in gate_repo's diffs; merge drivers do not run in a fast-forward; no transport (so no `core.sshCommand`, credential helper or askpass); `log.showSignature` and `commit.gpgSign` pinned. The `install.sh`/`git_state_gate` side is untouched.

## Failure patterns

Failure-pattern grep: FP-030, FP-051, FP-052, FP-055, FP-084, FP-113, FP-127, FP-162, FP-174, FP-178, FP-185, FP-188, FP-207

(`grep -inE 'filter|lfs|git-status|gitattributes|repo-local|hooksPath|fsmonitor|build-loop.sh|overbroad-guard' docs/failure-patterns.md`.) The bearing ones: FP-188 (hardened git still honouring a repo-local key: this bug's class) and FP-113 (a guard refusing every existing clone: why `required=false` is pinned and option D was dropped).

Failure-pattern skip: a recurrence of FP-188's class (hardened git honouring a repo-local key), found by design review before it caused harm, so no new shape to record.
