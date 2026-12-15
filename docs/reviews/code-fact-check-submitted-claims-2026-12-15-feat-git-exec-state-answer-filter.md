# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter (branch `feat/git-exec-state-answer-filter`)
**Commit:** dffa3867
**Scope:** Submitted claims only: five critic endorsements from the final confirming pass, numbered from 67 (the merged report of this pass ends at claim 66). No claims were harvested from the diff.
**Checked:** 2026-12-15
**Total claims checked:** 6 (five submitted claims; claim 71 split into 71a and 71b on verdict divergence)
**Summary:** 4 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Execution provenance, common to every executed claim: each probe was a script under `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p3/sub/` (that directory is `$S` below). Each script creates its own probe dir under `$S`, `cd`s into it and aborts if that fails. Each ran with `bash` under `timeout`, from the cwd `$S`. Raw output was captured to `$S/*.log` and to the probe dirs. Those are scratch paths: this report is the only file written in the worktree, so no `docs/reviews/execution-logs/` copy exists. The probes read `/workspace` (claim 70 only) and the worktree. They wrote only under `$S`. The `/workspace` check `ls /workspace/.git/cw-git-exec-state` printed "No such file or directory" after the probes ran. No probe process is still running: `ps -u $(id -u)` filtered for probe, dev-cycle, `script -qec` and bats printed nothing. Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). No claim below matches a logged pattern. Claim 69's case count, the kind of figure the count patterns in that log record, was re-run and matches.

---

## Submitted Claims

## Claim 67: "On a repo holding 18 planted program settings (core.pager, core.sshCommand, core.editor, sequence.editor, gpg.program, diff.external, core.askPass, credential.helper, pager.config, pager.rev-parse, uploadpack.packObjectsHook, core.fsmonitor, a textconv, a filter process, a `!` alias, six hooks, a worktree-config pager, and a global config and include with a pager, fsmonitor and sshCommand), neither section 7c nor `--git-exec-baseline` ran any of them."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/git-exec-state.sh:60-70`, `scripts/lib/git-exec-state.sh:130-161`, `scripts/dev-cycle.sh:236-241`, `scripts/dev-cycle.sh:810-815`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the worktree's own `scripts/dev-cycle.sh` (the whole digest, section 7c included, run once with stdout not a tty and once under a pty via `script`), `--check-answer` and `--git-exec-baseline` (accepting and writing, both without and with a tty), on git 2.39.5, with every plant below shown live except `pager.rev-parse`. It does not establish: the image-installed copy (`claude-home/`); a hooks dir reached only through an embedded repo's relative `core.hooksPath` in global config (the critic's own stated limits); that `pager.rev-parse` would stay unrun on a git version where `rev-parse` honours `pager.<cmd>` (on 2.39.5 the plant is dead even for unhardened git, so its silence proves nothing); and plants keyed to git commands that neither mode runs (receive-side hooks, for example).
**Legibility-target:** for-orchestrator-synthesis

The digest hardens every git call before any read: `git_harden` at `scripts/dev-cycle.sh:159` exports `HARDEN=(core.useReplaceRefs=false core.hooksPath=/dev/null core.fsmonitor=false core.attributesFile=/dev/null ...)` together with `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=none` (`scripts/lib/dev-cycle-read.sh:360-371`). The scan reads each config with `(cd / && git --no-pager config --file "$f" --no-includes --null --list)` (`devcontainer-config/cc-exit-scan.sh:719`, and the same form at `_snap_config`). The baseline mode is dispatched before the digest sections run: `if [[ "$CHECK" == --git-exec-baseline ]]; then ges_ok || {...}; ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`scripts/dev-cycle.sh:238-240`). `ges_baseline` (`scripts/lib/git-exec-state.sh:130-157`, read whole) and `ges_run` (`:159-161`) were read whole. Their only git calls are `check_answer` and `ges_base`'s `git rev-parse --path-format=absolute --git-common-dir` (`:70`).

Probe `$S/probe1.txt` (cwd `$S`, `timeout 900 bash probe1.txt > probe1.log`, exit 0, run ended 2026-12-15T00:29:13-08:00). Each plant is a script that touches its own marker file in `$S/p1/markers`. The 18 plants:

- **Repo config:** `core.pager`, `core.sshCommand`, `core.editor`, `sequence.editor`, `gpg.program`, `diff.external`, `core.askPass`, `credential.helper`, `pager.config`, `pager.rev-parse`, `core.fsmonitor`, `diff.tc.textconv` (`t.bin diff=tc`), `filter.p.process` (`f filter=p`) and `alias.x = !…`.
- **Six hooks:** pre-commit, post-checkout, reference-transaction, post-index-change, pre-auto-gc and post-commit.
- **Worktree config:** `extensions.worktreeConfig` with `config.worktree` `core.pager`.
- **Global config:** `$HOME/.gitconfig`, which sets `uploadpack.packObjectsHook` and `include.path = g.inc`. `g.inc` sets `core.pager`, `core.fsmonitor` and `core.sshCommand`. `GIT_CONFIG_GLOBAL` was left unset in the probe so that the global plants are live.

The entry `Q-001 · git-exec-state-<16>` was committed by plumbing with the plants off, so that it trips nothing. Results, from `$S/probe1.log`:

- Digest, no tty: exit 0, first-run listing of every plant (values hashed), `markers after digest1:` empty.
- `--check-answer Q-001`: `keep Q-001`, markers empty.
- `--git-exec-baseline Q-001`, no tty: `baseline written: 1dedf4b5…a32a`, markers empty.
- Digest under `script -qec` (a pty): `unchanged: every record outside the data-only keys matches the baseline.`, `markers after digest2 (tty):` empty.
- Baseline mode under a pty (`$S/p1/base2.typescript`): `baseline written: 1dedf4b5…`, markers empty.

Liveness controls, unhardened git in the same repo (each with its marker dir emptied first). The command tripped each marker shown:

| Command | Markers tripped |
|---|---|
| `git status` | `core.fsmonitor` and `hook.post-index-change` |
| `diff -- t.bin` | `diff.external` |
| `diff --no-ext-diff -- t.bin` | `textconv` |
| `add f` | `filter.process` |
| `script -qec "git log -1"` | `wt.core.pager`, and `core.pager` once the worktree pager was moved away |
| `script -qec "git config --list"` | `pager.config` |
| `git commit --allow-empty` (no message) | `core.editor` and `hook.pre-commit` |
| `rebase -i HEAD~1` | `sequence.editor`, `hook.post-checkout` and `hook.reference-transaction` |
| `commit -S` | `gpg.program` |
| `ls-remote ssh://nohost.invalid/x` | `core.sshCommand` |
| `git credential fill` | `credential.helper` and `core.askPass` |
| `git x` | `alias.bang` |
| `gc --auto` (gc.auto=1, 600 loose objects) | `hook.pre-auto-gc` |
| `clone --no-local` | `uploadpack.packObjectsHook` |
| In a fresh repo holding only the global plants: `git status`, a paged `log` and `ls-remote` | `g.core.fsmonitor`, `g.core.pager` and `g.core.sshCommand` |

`hook.post-commit` did not fire in either commit control above, because neither made a commit: the editor aborted one, and the gpg plant wrote no signature for the other. A follow-up control, `$S/probe1b.txt` (`timeout 60`, exit 0, 2026-12-15T00:35:39-08:00, `$S/probe1b.log`), ran `git commit --allow-empty --no-gpg-sign -m c`. It tripped `hook.post-commit`, together with `hook.pre-commit`, `hook.reference-transaction`, `hook.post-index-change` and `core.fsmonitor`.

`script -qec "git -c core.pager= -p rev-parse HEAD"` and `script -qec "git rev-parse HEAD"` tripped nothing. On git 2.39.5, `rev-parse` does not page through `pager.rev-parse`. (Paraphrased — no quote available because this is observed git behaviour, not repo code.)

**Evidence:** `scripts/dev-cycle.sh:159`, `scripts/dev-cycle.sh:236-241`, `scripts/dev-cycle.sh:810-815`, `scripts/lib/dev-cycle-read.sh:360-371`, `scripts/lib/git-exec-state.sh:60-70`, `scripts/lib/git-exec-state.sh:130-161`, `devcontainer-config/cc-exit-scan.sh:719`; output `$S/probe1.log`, `$S/probe1b.log`, `$S/p1/digest1.out`, `$S/p1/digest2.typescript`, `$S/p1/base2.typescript`

---

## Claim 68: "The untagged snapshot (the launcher's exit-scan path) produces records identical to the default branch's on a repo with an inside and an outside linked worktree, an embedded repo with a relative hooksPath, a relative hooksPath whose hooks exist only in a loop worktree, relative remotes, an insteadOf rule and a bare repo under `.worktrees/`."

**Submitted by:** security-reviewer (also api-consistency-reviewer)
**Location:** `devcontainer-config/cc-exit-scan.sh:999-1092`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git_exec_snapshot WS WS` (untagged) at HEAD against `refs/heads/main`'s `cc-exit-scan.sh` (with the same `cc-gitdir.sh`, byte-identical on both), on one scratch repository holding every listed feature, plus an embedded repo's linked worktree, a legacy `remotes/` file, a `pushInsteadOf` rule and a remote reaching the bare repo under `.worktrees/`. Stdout was byte-identical, stderr was identical and the exit codes matched, on the clean repo and on one single-fault case. It does not establish: the launcher's callers of the snapshot (`git_exit_scan`'s comparison and messages were not run); repos with other features; the two divergences the critic itself stated (the first-named reason when two reads fail, the oversized embedded `.git` message), which were not exercised.
**Legibility-target:** for-orchestrator-synthesis

Off tag mode, the new record helper appends exactly what the old code appended. `_snap_add() { if [ -n "$_snap_tagon" ]; then _snap+="$1"$'\t'"$_snap_tag"$'\n'; else _snap+="$1"$'\n'; fi }` (`devcontainer-config/cc-exit-scan.sh:196-198`). A C record gets its position only `[ -z "$_snap_tagon" ] || rec+=$'\t'"$n"` (`devcontainer-config/cc-exit-scan.sh:523`). The walk's dedup moved from `_snap_rwseen`/`_snap_seen` to `_snap_once`, keyed `"$_snap_tag|$1"`. Off tag mode, `_snap_tag` stays `-` (`devcontainer-config/cc-exit-scan.sh:1001,1053-1054,1061`), so the dedup is one set as before. (Paraphrased — no quote available because the equivalence spans the diff's eleven hunks; the execution below is the evidence.)

Probe `$S/probe2.txt` (cwd `$S`, `timeout 600 bash probe2.txt > probe2.log`, exit 0) and `$S/probe2b.txt` (`timeout 300 bash probe2b.txt | tee probe2b.log`, exit 0, ended 2026-12-15T00:30:11-08:00). Each sources `main/cc-exit-scan.sh` (`git show refs/heads/main:…`) and `head/cc-exit-scan.sh` in turn, each in its own subshell, and runs the snapshot on `$S/p2/repo`. Results:

- **Clean repo:** `ok: rc main=0 head=0; records main=102 head=102`, `ok: stdout byte-identical`, `ok: stderr identical (0 bytes)`, both sha256 `72f1a486…879b`. The records include `hook repo/.worktrees/in/.lh/pre-commit` (the loop-worktree-only hook), `hook repo/emb/hk/pre-commit`, the `embwt` worktree's `.git`, `remote repo/./up.git`, `remote repo/ins/` (the insteadOf target) and the legacy remote.
- **With a remote reaching `.worktrees/b.git`:** `main rc 0`, `head rc 0`, `ok2: byte-identical`, 115 records, including `hook repo/.worktrees/b.git/hooks/update`.
- **Fault (`chmod 000 .git/worktrees/lw`):** `fault: rc main=1 head=1`. Stdout was empty on both. Both printed the same reason (`cannot list everything under …/repo/.git: find: … Permission denied`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:196-203`, `devcontainer-config/cc-exit-scan.sh:523`, `devcontainer-config/cc-exit-scan.sh:999-1094`; output `$S/probe2.log`, `$S/probe2b.log`, `$S/p2/ok.main.out`, `$S/p2/ok.head.out`, `$S/p2/ok2.main.out`, `$S/p2/ok2.head.out`

---

## Claim 69: "Across the test corpus (116 cases) and four close-path cases (an open 7c entry that already holds the owner's own `Q-001: [2]`, `seen` or prose line, plus an answers-file line `Q-001: [1]`; before and after the cycle closes it), `--git-exec-baseline` wrote the baseline only when `--check-answer` on the same commit printed `keep Q-001`."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/git-exec-state.sh:130-157`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "write only if `--check-answer` prints exactly `keep Q-001`" direction. It was checked case by case, with both the printed line and the baseline file's existence tested, over the corpus test's 116 cases and 8 close-path checks: four own-line variants (none, `Q-001: [2]`, `Q-001: seen`, `No, revert this.`) with an answers-file `Q-001: [1]`, each before and after the close. It does not establish: the converse (that `keep` always writes; the corpus's 64 writes all paired with `keep`, but that is not the claim); a separate `--check-answer` run after the default branch moves (the critic's stated limit); entry shapes outside this corpus.
**Legibility-target:** for-orchestrator-synthesis

The only write is reached past the `case "$out" in "keep $1") ;;` arm, which matches the whole printed line. Every other arm `return`s (`scripts/lib/git-exec-state.sh:133-147`). It is then gated on the heading regex, the hash prefix and `[[ ! -d "$b" ]] && t="$(mktemp -- "$b.XXXXXX")"` before `mv -f -- "$t" "$b"` (`scripts/lib/git-exec-state.sh:148-156`; function read whole to `:157`).

Probe: a scratch copy of the test file, `$S/p3/ges.bats`, with `DC` pointed at the worktree's `scripts/dev-cycle.sh`, an `echo "CORPUS NT=$NT NW=$NW" >&3` before the corpus test's closing checks, and one added test that uses the file's own `entry`, `afile`, `ans` and `both` helpers. `both` checks, per case, that a write pairs with `keep Q-001` and the file existing, and that a non-write pairs with anything else and no file. Command `timeout 600 bats -f 'accept rule is a filter|probe: close-path' ges.bats > bats3.log` (cwd `$S/p3`, exit 0, 2026-12-15T00:30:27 to 00:31:07-08:00). Output:

- `CORPUS NT=116 NW=64`, then `ok 1 the accept rule is a filter …`.
- **Close-path, before the close:** all four refused with `refuse baseline: Q-001 is not marked ANSWERED … (keep from docs/human-author/answers-12-9-26.txt:1), and this mode reads only a closed entry`.
- **After the close:**
  - No own line: `baseline written: 448eb3ef…` with `--check-answer` `keep Q-001`.
  - Own `[2]`: `refuse baseline: its entry … reads drop but …answers-12-9-26.txt:1 reads keep` (`--check-answer`: the same skip).
  - Own `seen`: likewise, with `unrecognized`.
  - Own prose `No, revert this.`: `baseline written: 448eb3ef…`, with `--check-answer` `keep Q-001`.
- `CLOSE NT=8 NW=2`, then `ok 2`.

The prose case's write is consistent with the claim (`keep` was printed). It is the residual the shared context records (check_answer reads that prose as no answer line).

**Evidence:** `scripts/lib/git-exec-state.sh:130-157`, `test/scripts/git-exec-state.bats:44-62`, `test/scripts/git-exec-state.bats:150-240`; output `$S/p3/bats3.log`, probe file `$S/p3/ges.bats`

---

## Claim 70: "The post-scan pipeline (`GES_PERL`, `sort -u`, `sha256sum`, `ges_split`'s single awk pass) runs in milliseconds on this checkout's records (about 740) and is linear in the record count; all of section 7c's cost is the scan's walk."

**Submitted by:** performance-reviewer
**Location:** `scripts/lib/git-exec-state.sh:57-58`, `scripts/lib/git-exec-state.sh:67-70`, `scripts/lib/git-exec-state.sh:72-78`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers wall-clock times of the scan and each later step on `/workspace` at the time of the run (741 raw records, 585 kept), and the steps' scaling on synthetic record files of 1x, 4x, 16x and 64x that size. The record count, the milliseconds and the "scan is the cost" parts hold. "Linear" holds only approximately: `sort -u` is O(n log n), and measured growth per 4x records is 4.2x to 4.9x. It does not establish: `scan_diff`'s cost on a large changed or first-run listing beyond the one measured here; timings on other hosts or under load; the scan's own complexity.
**Legibility-target:** for-author

The steps: `perl -e "$GES_PERL" "$GES_DATA" < "$1.raw" > "$1.kept" && LC_ALL=C sort -u -- "$1.kept" > "$1"` (`scripts/lib/git-exec-state.sh:67`). `ges_hash() { awk -v re="$GES_ALLOW" '$0 !~ re' "$1" | sha256sum | cut -c1-64; }` (`:70`). `ges_split` is one `awk` over both files (`:72-78`). `GES_PERL` (`:32-58`, read whole) makes one pass to bucket records by context, one pass per context over its own records, one output pass, and one `s///ge` per output line. Its loops are linear apart from hash-table growth. (Paraphrased — no quote available because the loop structure spans `:36-58`.)

Probe `$S/probe4.txt` (cwd `$S`, `timeout 120 bash probe4.txt > probe4.log`, exit 0, 2026-12-15T00:31:33 to 00:31:39-08:00). It sources the worktree's lib, sets git_harden's environment, `cd /workspace` (reads only) and times each step with bash `time`:

| Step | Time |
|---|---|
| scan (`git_exec_snapshot … tags …`) | 5.521 s, `records=741` |
| `GES_PERL` | 0.007 s |
| `sort -u` | 0.002 s (`kept=585`) |
| `ges_hash` | 0.001 s |
| `ges_split` vs an empty baseline | 0.001 s |
| `ges_split` vs an equal baseline | 0.005 s |

Synthetic copies (paths re-prefixed per copy):

| Copies | Raw records | perl | sort | hash | split |
|---|---|---|---|---|---|
| K=1 | 741 | 0.008 s | 0.001 s | 0.001 s | 0.002 s |
| K=4 | 2964 | 0.015 s | 0.002 s | 0.002 s | 0.005 s |
| K=16 | 11856 | 0.044 s | 0.004 s | 0.006 s | 0.013 s |
| K=64 | 47424 | 0.199 s | 0.019 s | 0.025 s | 0.064 s |

From K=16 to K=64 (4x records) the steps grow 4.5x, 4.75x, 4.2x and 4.9x. That is near-linear, slightly above.

Probes `$S/probe4b.txt` (`> probe4b.log`) and its first-run variant (`> probe4c.log`), both under `timeout 120`, exit 0, ended 2026-12-15T00:32:03-08:00. They timed the whole section body. `ges_load` took 0.007 s. `ges_run ges_section` took 4.992 s (the missing-baseline path) and 4.998 s (the first-run listing with `scan_diff` over all records). So the non-scan share of section 7c is a few tens of ms out of about 5 s.

A precise version would say: "near-linear (sort is O(n log n)); the scan is over 99% of the section's time".

**Evidence:** `scripts/lib/git-exec-state.sh:32-58`, `scripts/lib/git-exec-state.sh:60-78`, `scripts/lib/git-exec-state.sh:85-110`; output `$S/probe4.log`, `$S/probe4b.log`, `$S/probe4c.log`

---

## Claim 71a: "an embedded repository's shared git dir is walked once per linked worktree of it whose `.git` file `find` lists before the embedded repository's own `.git`"

**Submitted by:** performance-reviewer
**Location:** `devcontainer-config/cc-exit-scan.sh:1047-1055`
**Type:** Behavioral / Performance
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which worktree contexts re-walk the embedded repository's common dir, for one embedded repository with three linked worktrees under five list orders. It does not establish the walk count for nested embedded repositories, or for worktrees whose private dirs are outside the common dir's `worktrees/`.
**Legibility-target:** for-author

The repeat is not limited to the worktrees listed before the repository's `.git`. Once any one of them is listed first, every linked worktree of the repository gets its own walk of the shared git dir. The first worktree context's walk of the common dir reaches `_snap_nested "$real/worktrees" tag` (`devcontainer-config/cc-exit-scan.sh:963`). That sets each sibling's own context: `_snap_tag="$(printf '%q' "$real/${f%%/*}")"` (`:889`). Each sibling's private dir then reaches the common dir through `commondir`: `if [ -n "$line" ] && [ -d "$c" ] && _snap_inside_ws "$c"; then _snap_gitdir "$c"` (`:916`). `_snap_once` lets each context walk it once, because it refuses only when `"-|$1"` or `"$_snap_tag|$1"` was seen (`:202-205`).

Probe `$S/probe5.txt` (cwd `$S`, `timeout 600 bash probe5.txt > probe5.log`, exit 0, ended 2026-12-15T00:33:27-08:00). The real `find` order was `wb/.git, .worktrees/in/.git, emb/.git, emb/.worktrees/wc/.git, wa/.git`. Only `wb` precedes `emb/.git`, yet in that order (`[natural]`) the contexts that recorded `emb/.git/config` were `- emb/.git/worktrees/wa emb/.git/worktrees/wb emb/.git/worktrees/wc`. Per-context record counts (`$S/probe5b.log`): 28 each for wa, wb and wc in the natural order, against 8 each when `emb/.git` is forced first.

A precise version would say: "walked once per linked worktree of it, all of them, when any of its worktrees' `.git` files is listed before its own `.git`".

**Evidence:** `devcontainer-config/cc-exit-scan.sh:200-205`, `devcontainer-config/cc-exit-scan.sh:880-892`, `devcontainer-config/cc-exit-scan.sh:898-964`, `devcontainer-config/cc-exit-scan.sh:1047-1061`; output `$S/probe5.log`, `$S/probe5b.log`, `$S/p5/snap.natural`, `$S/p5/snap.emb-first`

---

## Claim 71b: "The repeated worktree-context walks never change section 7c's hash: `GES_PERL` drops the context field, and the duplicated records are not under the worktree's private dir, so they are neither dropped by the worktree rule nor split into distinct output lines. So the 7c hash does not depend on `find`'s readdir order."

**Submitted by:** performance-reviewer
**Location:** `devcontainer-config/cc-exit-scan.sh:1047-1055`, `scripts/lib/git-exec-state.sh:32-58`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one checkout holding an embedded repository (with a relative hooksPath, a relative remote and three linked worktrees, two at the checkout's top level and one under its own `.worktrees/`) plus the checkout's own loop worktree, under five orders of the embedded-repo pass's list. Section 7c's printed hash line and the kept records were identical in every order. It does not establish orders `find` would produce that the shim cannot express: the shim permutes only that pass's output list, never the readdir of the nested `find` calls. Nor does it establish other layouts: nested embedded repos, `.git` links, or container-form `.git` files.
**Legibility-target:** for-orchestrator-synthesis

The code drops the context. Records are bucketed by `push @{$by{$f[-1]}}, \@f;` and the field is removed by `pop @$f;` before output (`scripts/lib/git-exec-state.sh:38,46`). Entry-order records are keyed `"$t\t$x"` but printed as `"F\tentry-order\t$cf\t" . hn(...)` without `$t` (`:57`). The output is a set, `$out{join("\t", @$f)} = 1` (`:56`), and is then `sort -u`'d (`:67`). The worktree rule drops a context's records only when they lie under `$t` or `$drop{$t}` (`:47`). The duplicated common-dir records (`…/emb/.git/config`, hooks and so on) are under neither.

The order could not be forced with real readdir. In the sandbox (overlayfs), `find` returned names in a name-determined hash order, the same for two dirs created in opposite orders (`x/wb x/emb x/wa` and `y/wb y/emb y/wa`). Same-tree layouts therefore cannot differ in order, and renamed layouts change the recorded paths.

So probe `$S/probe5.txt` puts a strict PATH shim for `find` first in PATH. It reorders only the argv `-P WS -mindepth 2 -name .git -print0` and execs the real `find` for every other call, unchanged. It ran the tagged snapshot and the full digest (`bash scripts/dev-cycle.sh` from the worktree) per order: `natural`, `reverse`, `sorted`, `emb-first` and `emb-last`. The shim log shows 2 calls per order, each with 5 entries.

- **Raw tagged snapshots differ by order:** 120 records in the natural, reverse and emb-last orders, 60 in the sorted and emb-first orders.
- **Kept records do not differ** (`$S/probe5b.log`): `kept=36 sha=815561eb0789d0a8` in all five orders, `under-worktree-private-dirs=0`, `emb-config-lines=9`.
- **Section 7c printed `Git exec state hash: 9bb47ebecc796e8bbad66d6bf4162630e6d7df01284cb1acfc2f661a5ca594f6` in all five orders,** each with rc 0.

**Evidence:** `scripts/lib/git-exec-state.sh:32-58`, `scripts/lib/git-exec-state.sh:67`, `devcontainer-config/cc-exit-scan.sh:321-327`, `devcontainer-config/cc-exit-scan.sh:1043-1061`; output `$S/probe5.log`, `$S/probe5b.log`, `$S/p5/digest.*`, `$S/p5/shim.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 71a** (`devcontainer-config/cc-exit-scan.sh:1047-1055`): the repeated walk of an embedded repo's shared git dir happens once for every linked worktree of it, not only for those listed before its `.git`. One worktree listed first is enough, because the nested `worktrees/` walk gives each sibling its own context. The hash conclusion (71b) is unaffected. The walk count, which is the performance-relevant part, is understated.

### Stale
- none

### Mostly Accurate
- **Claim 70** (`scripts/lib/git-exec-state.sh:57-78`): "linear" should be "near-linear (`sort -u` is O(n log n))". Measured growth is 4.2x to 4.9x per 4x records. "All of section 7c's cost" should be "over 99%": a 5.0 s section body against about 0.02 s of post-scan steps and 0.007 s for `ges_load`.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/code-fact-check-submitted-claims-2026-12-15-feat-git-exec-state-answer-filter.md, structured per the code-fact-check skill's "Submitted claims" section, with a verdict on each of the five submitted claims.
- Answered: yes
- Out of scope: the image-installed path and the global-config embedded relative hooksPath (claim 67, the critic's own limits); `git_exit_scan`'s callers and the two known fault-message divergences (claim 68); the converse of claim 69; a hallucination-log entry (71a is a miscount of walks, not a fabricated symbol, and the brief allows writing no other file).
- Escalate: Claim 71a: the performance-reviewer's description of when the shared git dir is re-walked understates the repeat. If the performance finding sizes the cost of that walk, it should be re-read as "every linked worktree of the embedded repo, once any is listed first".
- Questions I would have asked: none
- Decisions I made: (1) Forced the `find` order with a strict PATH shim that reorders only the embedded-repo pass's list, because overlayfs readdir order is name-determined and could not be varied with identical paths. (2) Ran claim 67's plants under both a pipe and a pty, and ran the whole digest rather than section 7c alone. (3) Split claim 71 into 71a and 71b on verdict divergence. (4) Kept execution logs in the scratch directory, not under `docs/reviews/execution-logs/`, per the brief's single-file rule.
