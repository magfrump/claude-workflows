Commit: 1375ffa9

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-10-q429-flake-and-git-config-gaps`, branch `test/q429-flake-git-config-gaps`)
**Scope:** `git diff f54fe7db..1375ffa9 -- test/` (test/cc-isolated-functions.bats, test/hooks/hermetic-git.bats, test/scripts/board.bats), the three commit messages f54fe7db..1375ffa9, and the code claims in docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md
**Checked:** 2026-12-10
**Total claims checked:** 29
**Summary:** 25 verified, 2 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) read first; no claim below matches a logged pattern.

Execution root: `$S` = `/tmp/claude-1000/s/324121258647/scratchpad/2026-12-10-q429-flake-and-git-config-gaps/review2/fc3`. Each of `$S/head`, `$S/mA`..`$S/mD` is `git archive 1375ffa9 | tar -x` (no tracked worktree file touched). Mutants:
- **mA**: `test/hooks/hermetic-git.bash:42` export line without `GIT_CONFIG_GLOBAL=/dev/null`.
- **mB**: `cc-exit-scan.sh:880` becomes `if [ -z "$(cd / && git config --global core.hooksPath)" ]; then _snap_hooks "$real/hooks" || return 1; fi` (skip .git/hooks under a global hooksPath).
- **mC**: `cc-exit-scan.sh:612` passes `--global` when no `--file` is given (reads global only).
- **mD**: `cc-exit-scan.sh:612` runs `env -u GIT_CONFIG_NOSYSTEM git ...` (scan ignores the pin).

Runs (each `timeout 300 bats -f <filter> <suite>`, cwd the named copy, timestamps 2026-12-10T13:43:21–13:43:56-08:00, logs in `$S/logs/`):

| Copy / suite / filter | Exit | Result |
|---|---|---|
| head, hermetic-git.bats, `C4` | 0 | ok 1 (`head-hermetic.txt`) |
| head, cc-isolated-functions.bats, `C4\|hook planted in .git/hooks is named\|relative core.hooksPath in YOUR global` | 0 | ok 1–4 (`head-scan.txt`) |
| head, board.bats, `nothing lands through it\|symlinked docs/` | 0 | ok 1–3 (`head-board.txt`) |
| mA, hermetic-git.bats, `C4` | 1 | not ok at :162, "the owner's global hooksPath hook ran 1 time(s) under the pin" (`mA-hermetic.txt`) |
| mB, cc-isolated-functions.bats, `C4\|hook planted in .git/hooks is named` | 1 | existing .git/hooks case ok; global C4 case not ok at :2190; system C4 case ok (`mB-scan.txt`) |
| mC, cc-isolated-functions.bats, `C4` | 1 | global case ok; system case not ok at :2217 (unpinned half) (`mC-scan.txt`) |
| mD, cc-isolated-functions.bats, `C4` | 1 | global case ok; system case not ok, "pinned:" branch at :2209 (`mD-scan.txt`) |

Other probes: `$S/logs/ls-probe.txt` (GNU ls 9.1 time styles, 13:42:58), `$S/logs/git-hookspath-probe.txt` (git 2.39.5, 13:44:39), `$S/logs/clock.txt` (wall-clock step sampler, 13:45:10). All exited 0. No process started here is still running (checked with `ps`; the bats processes visible afterwards belong to another session's cwd).

---

## Claim 1: "All three `ls -lR` comparisons in `test/scripts/board.bats` (lines 447/449, 591/594, 616/618 before the fix: this case, the in-place docs/ case and the in-place W case ...)"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the six pre-fix line numbers and which tests enclose them; does not establish the doc's statement that the other two cases "failed the same way in the 2026-12-06 and 2026-12-09 health checks" (historical, not re-checked).

`git grep -n "ls -lR" f54fe7db -- test/` returns exactly `test/scripts/board.bats:447`, `:449`, `:591`, `:594`, `:616`, `:618`. At HEAD those pairs sit in `@test "a symlink in the git directory refuses the write, and nothing lands through it"` (`board.bats:433`), `@test "in place, ... a symlinked docs/ or file refuses and changes nothing"` (`board.bats:575`) and `@test "in place, a symlink at W's .git, git dir, index or HEAD reflog refuses, and nothing lands through it"` (`board.bats:606`).

**Evidence:** `test/scripts/board.bats:433-456`, `test/scripts/board.bats:575-625`, `git grep` output above

---

## Claim 2: "Prior art: `test/scripts/approval-reask-scan.bats:312` already lists with `--time-style=+%s.%N`."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line and flag; does not establish that the prior art is an `ls -lR` (it is `ls -ld` over a `find` list).

```bash
# test/scripts/approval-reask-scan.bats:312
snap() { (cd "$P" && find .git -print0 | LC_ALL=C sort -z | xargs -0 ls -ld --time-style=+%s.%N -- && ...
```

**Evidence:** `test/scripts/approval-reask-scan.bats:312`

---

## Claim 3: "Today the three board.bats lines were the only `ls -lR` comparisons under `test/` (`rg -n "ls -lR" test/`)."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:66`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the literal `ls -lR` grep at base f54fe7db; does not establish that no other suite compares `ls -l` listings over time (one does, already clock-safe).

The base-tree grep (Claim 1) hits only board.bats. A wider `rg -n "ls -l" test/` also finds `test/scripts/live-verify-trailer-scan.bats:283`, `before="$(ls -lAR --time-style=full-iso "$R")"`, compared at `:285`; it already carries an explicit full time style, so the doc's "pattern for other suites" is not violated there.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:283-285`, `git grep -n "ls -lR" f54fe7db -- test/`

---

## Claim 4: "GNU ls prints `Mon DD HH:MM` only for a time in the past six months that is not in the future. Otherwise it prints `Mon DD  YYYY`." (and the fix's "prints the epoch time with nanoseconds whatever the clock says now ... a write within the same minute now shows")

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers GNU coreutils 9.1 ls in this container for future (+1 s), 5-month and 7-month mtimes and a same-minute re-touch; does not establish other ls implementations (BSD ls), which the doc says the suite does not target.

Command (cwd `$S/lsprobe`, 2026-12-10T13:42:58-08:00, exit 0): `touch -d '+1 second' future; touch now; touch -d '-7 months' old; touch -d '-5 months' fivemo; ls -l ...; ls -l --time-style=+%s.%N ...`, then a re-touch of `now` 0.3 s later. Captured output:

```
-rw-r--r-- 1 node node 0 Jul 10 14:42 fivemo
-rw-r--r-- 1 node node 0 Dec 10  2026 future
-rw-r--r-- 1 node node 0 Dec 10 13:42 now
-rw-r--r-- 1 node node 0 May 10  2026 old
# +%s.%N
-rw-r--r-- 1 node node 0 1796938979.857384340 future
...
default: same after touch
epoch: differs after touch
```

**Evidence:** `$S/logs/ls-probe.txt`

---

## Claim 5: Run tallies and the captured failure: "about 2% alone (3 of 150), and 0 of 60 under heavy parallel load"; after the fix 0/60 alone and 0/60 under load; the `date` lines "go from 01.002 to 00.773"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:20-45`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers internal consistency only (60+16+74 = 150 runs, 1+1+1 = 3 failures); does not establish that the runs happened or that they had these outcomes.

The tallies are historical run outcomes; reproducing a ~2% flake with confidence would take hundreds of runs, which this pass did not spend. What the code and this pass do support is the mechanism: Claim 4 shows a future mtime renders as a year, and `$S/logs/clock.txt` recorded `backward steps: 1 max: 0.544858455657959` in a 15 s sample, so this container's wall clock does step back by about half a second. Re-running the probe loop from the doc would verify the tallies.

**Evidence:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:20-45`, `$S/logs/clock.txt`

---

## Claim 6: "Every failure was in `heads`, the case whose out/ entries are newest at listing time (`git checkout -b work` writes them just before the `mv`)."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the code ordering (offmain's `checkout -b work` runs right before the heads `mv`); does not establish the "every failure was in heads" tally, which is historical (Claim 5).

```bash
# test/scripts/board.bats:291
offmain() { mkrepo "$1"; git -C "$BATS_TEST_TMPDIR/$1" checkout -q -b work; ident; }
# test/scripts/board.bats:436,439
offmain alpha; c="$BATS_TEST_TMPDIR/alpha/.git"
heads) mv "$c/refs/heads" "$BATS_TEST_TMPDIR/out/heads"; ...
```

`ident` (`board.bats:292-296`) writes only a gitconfig under `$BATS_TEST_TMPDIR`, not under refs/heads.

**Evidence:** `test/scripts/board.bats:291-296`, `test/scripts/board.bats:433-446`

---

## Claim 7: "with `GIT_CONFIG_GLOBAL=/dev/null` dropped from `hermetic-git.bash`'s export line ... it fails: 'the owner's global hooksPath hook ran 1 time(s) under the pin'"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers mutant mA against the hermetic-git C4 case; does not establish behavior under other weakenings of the helper (e.g. dropping GIT_TEMPLATE_DIR).

Command `timeout 300 bats -f 'C4' test/hooks/hermetic-git.bats`, cwd `$S/mA`, 2026-12-10T13:43:43-08:00, exit 1. Output: `not ok 1 ...`, `(in test file test/hooks/hermetic-git.bats, line 162)`, `# the owner's global hooksPath hook ran 1 time(s) under the pin`. The same case passes at HEAD (`$S/logs/head-hermetic.txt`, exit 0).

**Evidence:** `$S/logs/mA-hermetic.txt`, `$S/logs/head-hermetic.txt`, `test/hooks/hermetic-git.bash:42`

---

## Claim 8: "A mutant scan that skips `.git/hooks` when a global hooksPath is set (`cc-exit-scan.sh:880` ...) fails this case. The existing 'a hook planted in .git/hooks is named' case still passes against that mutant"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:79`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers line 880 being the .git/hooks walk and the mB result; does not establish that the doc's own mutant was textually the same as mB.

```bash
# devcontainer-config/cc-exit-scan.sh:879-880 (inside _snap_gitdir, :870-937 — read)
  _snap_opt attributes "$real/info/attributes" || return 1
  _snap_hooks "$real/hooks" || return 1
```

mB run (cwd `$S/mB`, 13:43:44-08:00, exit 1): `ok 1 exit scan: a hook planted in .git/hooks is named, and not run`, `not ok 2 exit scan C4: YOUR absolute global core.hooksPath ...` at `line 2190` (`[ "$status" -eq 1 ]`), `ok 3` for the system case.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:870-937`, `$S/logs/mB-scan.txt`

---

## Claim 9: "`devcontainer-config/cc-exit-scan.sh:612` reads config with `(cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list)`, which has no scope flag. So it reads system config whenever git does"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:83`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the top-level call (no `<file>` argument, as at `:991` and `:1004`); does not establish the include recursion at `:647`, where `src=(--file "$file")` is a scope selector and reads only that file.

```bash
# devcontainer-config/cc-exit-scan.sh:610-612
  [ -z "$file" ] || src=(--file "$file")
  out="$_snap_tmp/host.$depth.${#_snap_seen[@]}.$RANDOM"
  if ! (cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list) > "$out" 2> "$out.err"; then
```

The quote matches byte for byte. Executed support: mC (global only at :612) and mD (pin ignored at :612) each flip the system case (Claims 17-18), so the system file reaches the scan through this line and no other.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:606-650`, `devcontainer-config/cc-exit-scan.sh:991`, `$S/logs/mC-scan.txt`, `$S/logs/mD-scan.txt`

---

## Claim 10: "the comment at `:599` ('your own global and system config') is accurate"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line number and the comment's scope statement; does not establish the rest of the `_snap_host_config` comment (includeIf evaluation, insteadOf queueing).

```bash
# devcontainer-config/cc-exit-scan.sh:598-599
# _snap_host_config <git dir> <logical git dir> <working tree> [<file> <depth>]:
# your own global and system config (read from /, so no repo is discovered), with
```

**Evidence:** `devcontainer-config/cc-exit-scan.sh:598-605`

---

## Claim 11: "The test helper's `GIT_CONFIG_NOSYSTEM=1` (`test/hooks/hermetic-git.bash:40`) keeps a runner's system file away from the scan in the suite."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:83`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the line citation and the mechanism; does not establish anything about the second pin copy in test/lib/build-loop-fixtures.bash.

The mechanism is right (see Claim 18), but the export is at line 42. Line 40 is a shellcheck directive. The file is unchanged on this branch, so the citation was never right:

```bash
# test/hooks/hermetic-git.bash:40-42
  # shellcheck disable=SC2046  # word splitting is wanted: one name per line
  unset $(git rev-parse --local-env-vars)
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1
```

Precise version: `test/hooks/hermetic-git.bash:42`.

**Evidence:** `test/hooks/hermetic-git.bash:37-44`

---

## Claim 12: Pinned half: "git sees no hooksPath, and a hook planted in `.githooks` leaves the scan at exit 0"; unpinned: "`--show-scope` says `system	.githooks`, and the scan names `+ hook $SCAN_WS/.githooks/pre-push`"; "a mutant that reads `--global` only at `:612` ... fails the unpinned half."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:87-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both halves at HEAD and mC's failure point; does not establish an absolute system hooksPath (only the relative `.githooks` form is exercised).

HEAD run passes (`ok 4`, `$S/logs/head-scan.txt`). mC run (cwd `$S/mC`, 13:43:50-08:00, exit 1) fails at `(in test file test/cc-isolated-functions.bats, line 2217)`, `` `[ "$status" -eq 1 ]' failed ``, which is the unpinned half's status assertion (`test/cc-isolated-functions.bats:2217`).

**Evidence:** `test/cc-isolated-functions.bats:2196-2221`, `$S/logs/head-scan.txt`, `$S/logs/mC-scan.txt`

---

## Claim 13: "`guides/test-hermeticity.md` does not describe the git-config pin. The pin is described in `test/hooks/hermetic-git.bash`'s header (the 'A global or system config can name a hooks path' bullet)."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a case-insensitive grep of the guide for `hermetic-git` and `GIT_CONFIG` (zero hits) and the header bullet; does not establish that the guide covers nothing related under other wording.

```bash
# test/hooks/hermetic-git.bash:19-20
#   - A global or system config can name a hooks path or a signing setting,
#     and both apply to the fixture's commits.
```

Guide absence: paraphrased — no quote available because the claim covers absence of text (`rg -n -i 'hermetic-git|GIT_CONFIG' guides/test-hermeticity.md` returned no lines).

**Evidence:** `test/hooks/hermetic-git.bash:19-20`, `guides/test-hermeticity.md`

---

## Claim 14: "The two C4 cases below ... shim the network tools in their own body, not in setup() as CLAUDE.md asks, so the rest of this suite is unchanged: each shim records that it ran and fails, and the case wants no record."

**Location:** `test/cc-isolated-functions.bats:2163-2166`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers net_shims/no_net and their calls in both C4 cases, and that setup() (`:21-65`) is untouched; does not establish that `scripts/hermeticity-lint` accepts body-level shims for this file.

```bash
# test/cc-isolated-functions.bats:2171,2174,2176
    printf '#!/bin/sh\necho "%s $*" >> "%s/network-called"\nexit 97\n' "$b" "$TEST_TMPDIR" > "$TEST_TMPDIR/netshim/$b"
  PATH="$TEST_TMPDIR/netshim:$PATH"
no_net() { [ ! -e "$TEST_TMPDIR/network-called" ] || { echo "a network tool was called:"; ...; return 1; }; }
```

`net_shims` is called at `:2181` and `:2200`; `no_net` at `:2193` and `:2220`. The repo CLAUDE.md says "Stub `claude`, `curl`, `gh` and `wget` in `setup()` with a PATH shim, or carry `# @network: allowed`".

**Evidence:** `test/cc-isolated-functions.bats:2163-2221`, `/workspace/CLAUDE.md` (Tests section)

---

## Claim 15: "with it git skips .git/hooks, but a plant there runs again once the setting goes"

**Location:** `test/cc-isolated-functions.bats:2179-2180`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git 2.39.5 with an absolute global hooksPath and a post-commit hook; does not establish other git versions or hook types.

Command (cwd `$S/gp`, 2026-12-10T13:44:39-08:00, exit 0): global `core.hooksPath` set to an empty dir, `.git/hooks/post-commit` planted, commit; then `git config --global --unset core.hooksPath`, commit. Output: `with global hooksPath: marker=none`, `setting removed: marker=planted`.

**Evidence:** `$S/logs/git-hookspath-probe.txt`

---

## Claim 16: Test name "exit scan C4: YOUR absolute global core.hooksPath outside the checkout does not hide a hook planted in .git/hooks", with the new `--show-scope` assertion

**Location:** `test/cc-isolated-functions.bats:2178-2194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that git sees the global setting (`:2186`), that the scan names the plant (`:2190-2191`), that nothing ran (`:2192`), and that mB fails the case; does not establish behavior for an absolute hooksPath *inside* the checkout.

```bash
# test/cc-isolated-functions.bats:2186
  [ "$(git -C "$SCAN_WS" config --show-scope core.hooksPath)" = "global	$TEST_TMPDIR/owner-hooks" ]
```

The `$TEST_TMPDIR/owner-hooks` dir is outside `$SCAN_WS` (`$TEST_TMPDIR/proj`, `:1633-1634`), so `_snap_host_config` does not walk it (`if _snap_inside_ws "$t"; then _snap_hooks "$t"`, `cc-exit-scan.sh:632`), and only the unconditional `.git/hooks` walk at `:880` can name the plant. mB fails at `:2190`; HEAD passes (`ok 3`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:628-633`, `devcontainer-config/cc-exit-scan.sh:880`, `$S/logs/head-scan.txt`, `$S/logs/mB-scan.txt`

---

## Claim 17: "The scan reads config with a bare `git config --list` from / (cc-exit-scan.sh, _snap_host_config), so system config counts wherever git reads it. The helper's GIT_CONFIG_NOSYSTEM=1 keeps a runner's system file out."

**Location:** `test/cc-isolated-functions.bats:2197-2199`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the scope-less top-level read in `_snap_host_config` and the helper's pin, with "bare" read as "no scope flag" (the call also passes `--no-includes --show-origin --null`); does not establish the include recursion, which reads with `--file` (Claim 9).

Quote at `cc-exit-scan.sh:612` in Claim 9; `GIT_CONFIG_NOSYSTEM=1` export at `hermetic-git.bash:42` in Claim 11, called from `setup()` at `cc-isolated-functions.bats:22`. mC (scope added) and mD (pin bypassed) each change the system case's outcome (Claim 18).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:606-615`, `test/hooks/hermetic-git.bash:42`, `test/cc-isolated-functions.bats:21-22`

---

## Claim 18: Test name "exit scan C4: YOUR system config (GIT_CONFIG_SYSTEM) is read once the pin lets git read it; pinned, it is kept out" (pinned and unpinned halves)

**Location:** `test/cc-isolated-functions.bats:2196-2221`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both halves: each is bound by a mutant (mD fails the pinned half, mC fails the unpinned half); does not establish GIT_CONFIG_SYSTEM files with an absolute hooksPath or with includes.

```bash
# test/cc-isolated-functions.bats:2209,2212-2213
  [ "$status" -eq 0 ] || { echo "pinned: $output"; false; }
  unset GIT_CONFIG_NOSYSTEM
  [ "$(git -C "$SCAN_WS" config --show-scope core.hooksPath)" = "system	.githooks" ]
```

mD (cwd `$S/mD`, 13:43:56-08:00, exit 1) fails on the `pinned:` branch. The scan then reports `+ hook /tmp/tmp.YAj3dit48q/proj/.githooks/pre-push  file 755 ...`, so the pinned half would catch a scan that read the system file despite the pin. mC fails at `:2217` (Claim 12). The `rm` at `:2210` leaves `.githooks/` as an empty dir before the unpinned `before` snapshot, so the unpinned `+ hook` line comes from the re-plant at `:2215`.

**Evidence:** `test/cc-isolated-functions.bats:2196-2221`, `$S/logs/mD-scan.txt`, `$S/logs/mC-scan.txt`

---

## Claim 19: "The hook exits 0, so only its marker can show it ran; the refusing hooks of the cases below would also show as a failed inner case."

**Location:** `test/hooks/hermetic-git.bats:135-136`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the new hook's body and refusing_hook/inner; does not establish which later cases use refusing_hook (they do so through hostile_git).

```bash
# test/hooks/hermetic-git.bats:146
  printf '#!/bin/sh\necho ran >> "%s"\n' "$marker" > "$hk/post-commit"
# test/hooks/hermetic-git.bats:51,43
  printf '%s\n' '#!/bin/sh' 'echo ran >> "$CALLER_HOOK_LOG"' 'exit 1' > "$1/pre-commit"
  [ "$status" -eq 0 ] && [[ "$output" == "1..$count"$'\n'* ]] && ...
```

A post-commit hook's exit status does not fail the commit; the marker is the only signal.

**Evidence:** `test/hooks/hermetic-git.bats:38-53`, `test/hooks/hermetic-git.bats:139-164`

---

## Claim 20: "The network tools are shimmed to record and fail in this case's body, not in setup() as CLAUDE.md asks, so the suite's other cases are unchanged."

**Location:** `test/hooks/hermetic-git.bats:136-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the shim loop (`:140-145`), its check (`:163`) and the untouched `setup()` (`:24-29`); does not establish that the shim's PATH change survives into the subshells (it does, being exported PATH set before them, but no network tool is invoked there either way).

```bash
# test/hooks/hermetic-git.bats:142,163
    printf '#!/bin/sh\necho "%s $*" >> "%s/network-called"\nexit 97\n' "$b" "$T" > "$T/netshim/$b"
  [ ! -e "$T/network-called" ] || { echo "a network tool was called:"; cat "$T/network-called"; return 1; }
```

**Evidence:** `test/hooks/hermetic-git.bats:24-29`, `test/hooks/hermetic-git.bats:139-164`

---

## Claim 21: "The control: with the owner's global config in place of the pin's /dev/null (setup() pinned the rest), the owner's hook runs on a commit."

**Location:** `test/hooks/hermetic-git.bats:150-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the subshell overrides only GIT_CONFIG_GLOBAL on top of setup()'s pin and that the control's marker assertion passes at HEAD; does not establish the control under a runner whose system config also sets hooksPath (the pin's NOSYSTEM keeps it out).

```bash
# test/hooks/hermetic-git.bats:27 (setup) and :152-154
  pin_hermetic_git
  (export GIT_CONFIG_GLOBAL="$T/owner/gitconfig"
   git init -q "$T/ctl" && git -C "$T/ctl" "${id[@]}" commit -q --allow-empty -m x)
  [ "$(cat "$marker" 2>/dev/null)" = ran ] || { echo "control: ..."; return 1; }
```

HEAD run passes (`$S/logs/head-hermetic.txt`), so the control's `= ran` held; in mA the case got past the control and failed only at `:162`.

**Evidence:** `test/hooks/hermetic-git.bats:24-29`, `test/hooks/hermetic-git.bats:150-155`, `$S/logs/head-hermetic.txt`, `$S/logs/mA-hermetic.txt`

---

## Claim 22: Test name "a caller's global core.hooksPath outside the checkout runs no hook in a pinned fixture (C4)", and "Pinned after the owner's setting is in the environment, as a suite's setup() is."

**Location:** `test/hooks/hermetic-git.bats:132`, `test/hooks/hermetic-git.bats:157-162`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers one post-commit hook on one `--allow-empty` commit in a fresh fixture, bound by mA; "runs no hook" does not establish other hook types (pre-commit, commit-msg) beyond that they share the same hooksPath lookup.

```bash
# test/hooks/hermetic-git.bats:158-162
  (export GIT_CONFIG_GLOBAL="$T/owner/gitconfig"
   pin_hermetic_git
   git init -q "$T/fixture" && git -C "$T/fixture" "${id[@]}" commit -q --allow-empty -m x)
  [ "$(git -C "$T/fixture" rev-list --count HEAD)" = 1 ]
  [ ! -e "$marker" ] || { ...; return 1; }
```

The `rev-list` check confirms the commit happened, so an absent marker is not a vacuous pass. mA fails at `:162` (Claim 7).

**Evidence:** `test/hooks/hermetic-git.bats:157-163`, `$S/logs/mA-hermetic.txt`

---

## Claim 23: "Epoch times, not ls's default: that prints a time of day only for an mtime in the last six months and not in the future, so a clock that steps back (seen under WSL2) turned an unchanged entry's "13:17" into "2026"; and it hides a write within the minute."

**Location:** `test/scripts/board.bats:447-450`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ls rule, the epoch style's same-minute sensitivity, and that this WSL2-kernel container's clock steps back; does not establish the specific "13:17" instance (the one captured log, research doc :37-45, shows 13:22), which is historical.

ls rule and same-minute write: Claim 4 (`$S/logs/ls-probe.txt`: `future` lists `Dec 10  2026`; the default listing is unchanged after a 0.3 s re-touch, the `+%s.%N` listing differs). Clock step: `$S/logs/clock.txt` (cwd `$S`, 2026-12-10T13:45:10-08:00, exit 0) reads `backward steps: 1 max: 0.544858455657959`. WSL2: the environment's kernel is `6.18.58.1-microsoft-standard-WSL2` (paraphrased — no quote available because this is session environment metadata, not a repo file).

**Evidence:** `test/scripts/board.bats:447-454`, `$S/logs/ls-probe.txt`, `$S/logs/clock.txt`

---

## Claim 24: "The three listing pairs in this file share this style."

**Location:** `test/scripts/board.bats:450-451`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every `ls -lR` in board.bats (six lines, all with the flag); does not establish that a future seventh copy keeps it (no shared helper).

`rg -n "ls -lR" test/scripts/board.bats` returns `:452`, `:454`, `:596`, `:599`, `:621`, `:623`, each `ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out"`. All three cases pass at HEAD (`$S/logs/head-board.txt`, exit 0).

**Evidence:** `test/scripts/board.bats:452-454`, `test/scripts/board.bats:596-599`, `test/scripts/board.bats:621-623`, `$S/logs/head-board.txt`

---

## Claim 25: "GNU ls prints 'Mon DD HH:MM' only for an mtime that is not in the future, else 'Mon DD  YYYY'."

**Location:** commit d60148b1 message, paragraph 1
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the commit message's statement of the ls rule; does not establish anything beyond Claim 4's probe.

The "only for" condition holds, but the "else" read as a full rule leaves out the six-month bound: a 7-month-old mtime also prints `May 10  2026` (`$S/logs/ls-probe.txt`). The precise version, which the board.bats comment (Claim 23) and research doc (Claim 4) already carry: "only for an mtime in the last six months and not in the future". Commit messages are immutable, so this is for the record only.

**Evidence:** `$S/logs/ls-probe.txt`, `git log --format=%B -1 d60148b1`

---

## Claim 26: "All three listings now use --time-style=+%s.%N (the prior art in approval-reask-scan.bats), which is clock-independent and also sees a write within the minute"; "Notes: test-only; scripts/board.sh unchanged."

**Location:** commit d60148b1 message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the prior art (Claim 2), the flag on all six lines (Claim 24), the ls behavior (Claim 4) and that `git diff --stat f54fe7db..HEAD` lists only docs/ and test/ files; does not establish anything about board.sh's behavior.

`git diff --stat f54fe7db..HEAD` lists six docs files plus `test/cc-isolated-functions.bats`, `test/hooks/hermetic-git.bats` and `test/scripts/board.bats` (paraphrased — no quote available because the claim covers absence of a `scripts/board.sh` line in the stat output).

**Evidence:** `test/scripts/approval-reask-scan.bats:312`, `test/scripts/board.bats:452-623`, `$S/logs/ls-probe.txt`

---

## Claim 27: "(a probe's `date` went 13:22:01.002 -> 13:22:00.773) ... a false 'a write landed outside' (3 of 150 alone; full-time listings identical)"

**Location:** commit d60148b1 message
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the research doc's log and table (same numbers); does not establish the historical runs themselves.

Same historical tallies as Claim 5; the mechanism is verified (Claims 4, 23). Re-running the doc's probe loop would be needed to verify the counts.

**Evidence:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:20-45`

---

## Claim 28: c1bedf38: the hermetic case "Fails against a helper that drops GIT_CONFIG_GLOBAL=/dev/null"; the global scan case "fails against a scan that skips .git/hooks when a global hooksPath is set"; the system case "(fails against a scan reading --global only)"; "Each new case shims claude, curl, gh and wget."

**Location:** commit c1bedf38 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers mA, mB and mC as built here (Claims 7, 8, 12) and the shim lists (`for b in claude curl gh wget` at `hermetic-git.bats:141` and `cc-isolated-functions.bats:2170`); does not establish that the author's mutants were textually identical.

**Evidence:** `$S/logs/mA-hermetic.txt`, `$S/logs/mB-scan.txt`, `$S/logs/mC-scan.txt`, `test/hooks/hermetic-git.bats:141`, `test/cc-isolated-functions.bats:2170`

---

## Claim 29: 1375ffa9: "The global-hooksPath scan case asserts git sees the setting (`--show-scope`), as the system case does"; "The shim failure text matches board.bats's; the (C4) label names its rubric"

**Location:** commit 1375ffa9 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two `--show-scope` assertions, the failure text and the rubric reference; does not establish that the review findings named (security F1, api-consistency F1/F4) asked for exactly these changes.

`--show-scope` at `cc-isolated-functions.bats:2186` and `:2213` (quoted in Claims 16, 18). Failure text: `test/scripts/board.bats:31` reads `[ ! -e "$SENTINEL" ] || { echo "a network tool was called:"; cat "$SENTINEL"; return 1; }`, the same string as `hermetic-git.bats:163` and `cc-isolated-functions.bats:2176`. Rubric: `hermetic-git.bats:133` reads `# C4 of docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md:`.

**Evidence:** `test/scripts/board.bats:31`, `test/hooks/hermetic-git.bats:132-133`, `test/cc-isolated-functions.bats:2163`, `test/cc-isolated-functions.bats:2176-2213`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 11** (`docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:83`): cites `test/hooks/hermetic-git.bash:40` for `GIT_CONFIG_NOSYSTEM=1`; the export is at `:42` (`:40` is a shellcheck directive).
- **Claim 25** (commit d60148b1 message): the ls rule leaves out the six-month bound ("else YYYY" also covers mtimes over six months old). The commit can't be amended, so this is for the record only; the code comment and research doc are already correct.

### Unverifiable
- **Claim 5** (`docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:20-45`): historical run tallies (3/150, 0/60 under load); verifying them means re-running the probe loop for hundreds of runs.
- **Claim 27** (commit d60148b1 message): the same historical tallies and the date-step numbers; same blocker.

No Incorrect verdict was a fabrication, so `docs/reviews/hallucination-patterns.md` gets no new entry.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-final-r3-2026-12-10-q429-flake-and-git-config-gaps.md, structured per the code-fact-check skill, with `Commit: 1375ffa9` as its first line.
- Answered: yes. All five listed claim groups were checked, and every mutant claim was re-run against a scratch copy.
- Out of scope: the review reports under docs/reviews/ added by the branch; the research doc's process notes (failure-pattern grep, dev-cycle candidates).
- Escalate: Claim 11's line number (`hermetic-git.bash:40` → `:42`) is a one-character doc fix if the author wants it.
- Decisions I made: I counted "bare `git config --list`" as "no scope flag" (Claim 17). I scoped the doc's "no scope flag" to the top-level call, because the include recursion passes `--file` (Claim 9).
