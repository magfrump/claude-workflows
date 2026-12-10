Commit: 1375ffa9

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-10-q429-flake-and-git-config-gaps, branch test/q429-flake-git-config-gaps)
**Scope:** `git diff f54fe7db..1375ffa9 -- test/` (test/cc-isolated-functions.bats, test/hooks/hermetic-git.bats, test/scripts/board.bats), commit messages d60148b1, c1bedf38 and 1375ffa9, and the code claims in docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md
**Checked:** 2026-12-10
**Replication:** final confirming pass, replicate r1
**Total claims checked:** 29
**Summary:** 24 verified, 3 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Execution note: every executed verdict ran in a scratch copy of the tree at 1375ffa9 (`git -C <wt> archive 1375ffa9 | tar -x -C $S/head`, where `$S` = `/tmp/claude-1000/s/324121258647/scratchpad/2026-12-10-q429-flake-and-git-config-gaps/review2/fc1`). Mutants were separate copies (`$S/ma` … `$S/md`), each with one Python string substitution asserted to match exactly once; the worktree was never edited. Raw output is in `$S/logs/`. Environment: git 2.39.5, GNU coreutils ls 9.1, kernel 6.18.58.1-microsoft-standard-WSL2. Every bats run was under `timeout 300`; `ps` showed no bats process left afterwards.

| Run | cwd | Command | Exit | Started (UTC) | Log |
|---|---|---|---|---|---|
| H1 | `$S/head` | `bats -f 'exit scan C4\|a hook planted in .git/hooks is named' test/cc-isolated-functions.bats` | 0 (3/3 ok) | 2026-12-10T21:43:19Z | `$S/logs/head-cc.txt` |
| H2 | `$S/head` | `bats -f 'C4' test/hooks/hermetic-git.bats` | 0 (1/1 ok) | 2026-12-10T21:43:19Z | `$S/logs/head-hg.txt` |
| H3 | `$S/head` | `bats -f 'symlink' test/scripts/board.bats` | 0 (6/6 ok) | 2026-12-10T21:43:19Z | `$S/logs/head-board.txt` |
| MA | `$S/ma` (hermetic-git.bash:42 without `GIT_CONFIG_GLOBAL=/dev/null`) | `bats -f 'C4' test/hooks/hermetic-git.bats` | 1, fails at :162 | 2026-12-10T21:44:13Z | `$S/logs/ma-hg.txt` |
| MB | `$S/mb` (cc-exit-scan.sh:880 skips `.git/hooks` when `git config --global core.hooksPath` is non-empty) | `bats -f 'exit scan C4\|a hook planted in .git/hooks is named' test/cc-isolated-functions.bats` | 1; the global C4 case fails at :2190, the existing .git/hooks case and the system case pass | 2026-12-10T21:44:13Z | `$S/logs/mb-cc.txt` |
| MC | `$S/mc` (cc-exit-scan.sh:610 sets `src=(--global)` when no file is given, so :612 reads global only) | `bats -f 'exit scan C4\|relative core.hooksPath in YOUR global' test/cc-isolated-functions.bats` | 1; system case fails at :2217 (unpinned half), others pass | 2026-12-10T21:44:13Z | `$S/logs/mc-cc.txt` |
| MD | `$S/md` (hermetic-git.bash:42 without `GIT_CONFIG_NOSYSTEM=1`) | `bats -f 'exit scan C4' test/cc-isolated-functions.bats` | 1; system case fails at :2205 (pinned half) | 2026-12-10T21:44:13Z | `$S/logs/md-cc.txt` |
| L1 | `$S/lsprobe` | `touch` files at now, now+2 s, 5 and 7 months ago; `ls -l`, `ls -l --time-style=+%s.%N`, `ls -l --full-time` | 0 | 2026-12-10T21:44:34Z | `$S/logs/ls-probe.txt` |
| G1 | `$S/hp` | a `.git/hooks/post-commit` marker hook, commit with and without a global `core.hooksPath` (GIT_CONFIG_GLOBAL and HOME in the probe dir, NOSYSTEM=1) | 0 | 2026-12-10T21:45:26Z | `$S/logs/hookspath-probe.txt` |

No logged hallucination pattern (docs/reviews/hallucination-patterns.md) matches any claim below.

---

## Claim 1: "So about 2% alone (3 of 150), and 0 of 60 under heavy parallel load" (with the failing output's `date` pair 13:22:01.002 -> 13:22:00.773, the after-fix 0/60 tables, and commit d60148b1's "(3 of 150 alone; full-time listings identical)")

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:20-63`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the run tallies and the recorded clock step as history; does not establish them (the author's run logs under `/tmp/bats-run-*` are not kept) — the mechanism they illustrate is checked in Claims 2 and 21.

The tallies and the `date` pair are records of runs that are not in the tree (paraphrased — no quote available because the claim is about run outputs, not code). A 2% flake that needs a backward clock step was not re-run here; reproducing it needs the author's logs or a few hundred looped runs on this host.

**Evidence:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:20-63`

---

## Claim 2: "GNU ls prints `Mon DD HH:MM` only for a time in the past six months that is not in the future. Otherwise it prints `Mon DD  YYYY`."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers GNU ls 9.1 in the default C/POSIX-style locale here; does not establish other ls implementations or locales whose recent/old formats differ.

Run L1 output (`$S/logs/ls-probe.txt`):

```
-rw-r--r-- 1 node node 0 Jul 10 14:44 five      (5 months ago)
-rw-r--r-- 1 node node 0 Dec 10  2026 fut2s     (2 s in the future)
-rw-r--r-- 1 node node 0 May 10  2026 old       (7 months ago)
-rw-r--r-- 1 node node 0 Dec 10 13:44 past      (now)
```

A file 2 s in the future and one 7 months old both print the year; recent past files print the time of day.

**Evidence:** `$S/logs/ls-probe.txt` (run L1)

---

## Claim 3: "All three `ls -lR` comparisons in `test/scripts/board.bats` (lines 447/449, 591/594, 616/618 before the fix: this case, the in-place docs/ case and the in-place W case, which failed the same way in the 2026-12-06 and 2026-12-09 health checks)"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the six base line numbers, which case each sits in, and that the cycle records name a board.bats symlink case failing with "a write landed outside"; does not establish that those two health-check failures had the clock-step cause.

`git grep -n 'ls -lR' f54fe7db -- test/` returns exactly `test/scripts/board.bats:447`, `:449`, `:591`, `:594`, `:616`, `:618`. Enclosing cases at HEAD: `test/scripts/board.bats:433` `@test "a symlink in the git directory refuses the write, and nothing lands through it"`, `:575` `"in place, ... a symlinked docs/ or file refuses and changes nothing"`, `:606` `"in place, a symlink at W's .git, git dir, index or HEAD reflog refuses, and nothing lands through it"`. `docs/working/cycles/cycle-2026-12-06.md:310`: "`test/scripts/board.bats` 216 (case `index`: \"a write landed outside\")"; `docs/working/cycles/cycle-2026-12-09.md:804`: "`test/scripts/board.bats` 217 (a symlink case: \"a write landed outside\")".

**Evidence:** `test/scripts/board.bats:433-626`, `docs/working/cycles/cycle-2026-12-06.md:310`, `docs/working/cycles/cycle-2026-12-09.md:804`

---

## Claim 4: "Prior art: `test/scripts/approval-reask-scan.bats:312` already lists with `--time-style=+%s.%N`."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the line and flag; does not establish that the prior art lists recursively (it uses `ls -ld` over a find list).

```bash
# test/scripts/approval-reask-scan.bats:312
    snap() { (cd "$P" && find .git -print0 | LC_ALL=C sort -z | xargs -0 ls -ld --time-style=+%s.%N -- && find .git -type f -print0 | LC_ALL=C sort -z | xargs -0 cksum); }
```

**Evidence:** `test/scripts/approval-reask-scan.bats:309-317`

---

## Claim 5: "Today the three board.bats lines were the only `ls -lR` comparisons under `test/` (`rg -n \"ls -lR\" test/`)."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:66`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the literal string `ls -lR`; does not establish that no other two-time `ls -l` comparison exists — `test/scripts/live-verify-trailer-scan.bats:283-285` compares `ls -lAR` listings (not matched by the string), already with `--time-style=full-iso`.

`git grep -n 'ls -lR' f54fe7db -- test/` hits only board.bats (Claim 3). The one other listing comparison found by `git grep -n 'time-style' 1375ffa9 -- test/`: `test/scripts/live-verify-trailer-scan.bats:283` `before="$(ls -lAR --time-style=full-iso "$R")"`.

**Evidence:** `test/scripts/board.bats:452-623`, `test/scripts/live-verify-trailer-scan.bats:283-285`

---

## Claim 6: "The existing hostile-caller cases used a refusing hook, which shows only as a failed inner case"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:76`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers how the refusing hook's run is observed in the hostile-caller cases; does not affect the new case, whose own comment (Claim 18) states it correctly with "also".

The refusing hook also writes a log, and every hostile-caller case checks it:

```bash
# test/hooks/hermetic-git.bats:51
  printf '%s\n' '#!/bin/sh' 'echo ran >> "$CALLER_HOOK_LOG"' 'exit 1' > "$1/pre-commit"
# test/hooks/hermetic-git.bats:74 (HOSTILE passes it to the inner run)
    CALLER_HOOK_LOG="$HOOK_LOG"
# test/hooks/hermetic-git.bats:89 (caller_untouched, called by :172, :178, :184, :194)
  [ ! -e "$HOOK_LOG" ] || { echo "the caller's pre-commit hook ran $(wc -l < "$HOOK_LOG") time(s)"; return 1; }
```

So it shows both as a failed inner case and as a log record. A reader acting on "only" could think the hostile cases have no marker check. The conclusion drawn (a hook that exits 0 needs a marker) still holds.

**Evidence:** `test/hooks/hermetic-git.bats:47-90`, `test/hooks/hermetic-git.bats:166-195`

---

## Claim 7: "Shown to fail without the isolation: with `GIT_CONFIG_GLOBAL=/dev/null` dropped from `hermetic-git.bash`'s export line ... it fails: \"the owner's global hooksPath hook ran 1 time(s) under the pin\"."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that mutant and that message; does not establish the case against other weakenings of the pin (e.g. dropping XDG_CONFIG_HOME, which does not carry a hooksPath here).

Run MA (`$S/logs/ma-hg.txt`): `not ok 1 ...` at `test/hooks/hermetic-git.bats, line 162`, message `# the owner's global hooksPath hook ran 1 time(s) under the pin`. Unmutated (H2) it passes.

**Evidence:** `test/hooks/hermetic-git.bash:37-44`, `test/hooks/hermetic-git.bats:132-164`, `$S/logs/ma-hg.txt`, `$S/logs/head-hg.txt`

---

## Claim 8: "A mutant scan that skips `.git/hooks` when a global hooksPath is set (`cc-exit-scan.sh:880` ...) fails this case. The existing \"a hook planted in .git/hooks is named\" case still passes against that mutant"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this reviewer's construction of the mutant (the author's exact edit is not recorded) and line 880 as the `.git/hooks` walk; does not establish the case against a mutant that skips `.git/hooks` on some other trigger.

```bash
# devcontainer-config/cc-exit-scan.sh:879-882 (in _snap_gitdir, :870-893 — read)
  _snap_opt attributes "$real/info/attributes" || return 1
  _snap_hooks "$real/hooks" || return 1
  # Receive hooks under a relative core.hooksPath run from this git dir (A16).
  _snap_entry_hooks "$real" "$real" hooks-only || return 1
```

Run MB (`$S/logs/mb-cc.txt`): `ok 1 exit scan: a hook planted in .git/hooks is named, and not run`; `not ok 2 exit scan C4: YOUR absolute global core.hooksPath ...` at `[ "$status" -eq 1 ]` (:2190).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:870-893`, `test/cc-isolated-functions.bats:1667-1677`, `$S/logs/mb-cc.txt`

---

## Claim 9: "`devcontainer-config/cc-exit-scan.sh:612` reads config with `(cd / && git --no-pager config \"${src[@]}\" --no-includes --show-origin --null --list)`, which has no scope flag. So it reads system config whenever git does, and the comment at `:599` (\"your own global and system config\") is accurate."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:83`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the top-level call (`file` empty, from `:991` and `:1004`); does not cover the recursive include calls, which pass `--file` and so read one file.

```bash
# devcontainer-config/cc-exit-scan.sh:599
# your own global and system config (read from /, so no repo is discovered), with
# devcontainer-config/cc-exit-scan.sh:610-612 (in _snap_host_config, :606-650 — read)
  [ -z "$file" ] || src=(--file "$file")
  out="$_snap_tmp/host.$depth.${#_snap_seen[@]}.$RANDOM"
  if ! (cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list) > "$out" 2> "$out.err"; then
```

`grep -n 'GIT_CONFIG\|NOSYSTEM'` over cc-exit-scan.sh and cc-isolated.sh returns nothing, so the scan inherits the caller's GIT_CONFIG_* settings. Run MC confirms the read is load-bearing (Claim 11).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:598-650`, `devcontainer-config/cc-exit-scan.sh:986-1008`

---

## Claim 10: "The test helper's `GIT_CONFIG_NOSYSTEM=1` (`test/hooks/hermetic-git.bash:40`)"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:83`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the line reference; the behavioral half (it keeps a system file out) is Claim 16.

Line 40 is a shellcheck comment; the setting is on line 42 (the file is unchanged on this branch):

```bash
# test/hooks/hermetic-git.bash:40-42 (in pin_hermetic_git, :37-44 — read)
  # shellcheck disable=SC2046  # word splitting is wanted: one name per line
  unset $(git rev-parse --local-env-vars)
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1
```

Should read `hermetic-git.bash:42`.

**Evidence:** `test/hooks/hermetic-git.bash:37-44`

---

## Claim 11: The system case's halves: "Pinned: ... git sees no hooksPath, and a hook planted in `.githooks` leaves the scan at exit 0"; "With `GIT_CONFIG_NOSYSTEM` unset: `git config --show-scope core.hooksPath` says `system\t.githooks`, and the scan names `+ hook $SCAN_WS/.githooks/pre-push`"; "a mutant that reads `--global` only at `:612` ... fails the unpinned half"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:87-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both halves unmutated (H1) and the global-only mutant (MC, built here by forcing `src=(--global)` at :610); does not establish system-config keys other than core.hooksPath (rubric C2).

H1: `ok 3 exit scan C4: YOUR system config (GIT_CONFIG_SYSTEM) is read once ...`. MC: `not ok 3 ...` at `[ "$status" -eq 1 ]`, `test/cc-isolated-functions.bats, line 2217`, the unpinned half's status check.

**Evidence:** `test/cc-isolated-functions.bats:2196-2221`, `$S/logs/head-cc.txt`, `$S/logs/mc-cc.txt`

---

## Claim 12: "`guides/test-hermeticity.md` does not describe the git-config pin. The pin is described in `test/hooks/hermetic-git.bash`'s header (the \"A global or system config can name a hooks path\" bullet)."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the guide containing no `hermetic-git` or `GIT_CONFIG` text and the header bullet; does not establish that no other guide mentions the pin.

`grep -n -i 'hermetic-git\|GIT_CONFIG' guides/test-hermeticity.md` returns nothing (the file exists) (paraphrased — no quote available because the claim covers absence of text). `test/hooks/hermetic-git.bash:19`: `#   - A global or system config can name a hooks path or a signing setting,`.

**Evidence:** `guides/test-hermeticity.md`, `test/hooks/hermetic-git.bash:19-20`

---

## Claim 13: "C2, the pin's second copy in `test/lib/build-loop-fixtures.bash:15-16`"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line reference; does not establish whether that copy is exercised under the owner's shape (the doc itself says it is not).

```bash
# test/lib/build-loop-fixtures.bash:15-16
    unset $(git rev-parse --local-env-vars)
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
```

**Evidence:** `test/lib/build-loop-fixtures.bash:10-20`

---

## Claim 14: "The two C4 cases below ... shim the network tools in their own body, not in setup() as CLAUDE.md asks, so the rest of this suite is unchanged: each shim records that it ran and fails, and the case wants no record."

**Location:** `test/cc-isolated-functions.bats:2163-2166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the shim mechanics, their call sites and that setup() shims none of the four tools; does not establish that no other network-capable binary is reached (scripts/confine-tests.sh is the ground truth) or that hermeticity-lint accepts the placement.

```bash
# test/cc-isolated-functions.bats:2170-2176
  for b in claude curl gh wget; do
    printf '#!/bin/sh\necho "%s $*" >> "%s/network-called"\nexit 97\n' "$b" "$TEST_TMPDIR" > "$TEST_TMPDIR/netshim/$b"
    chmod +x "$TEST_TMPDIR/netshim/$b"
  done
  PATH="$TEST_TMPDIR/netshim:$PATH"
}
no_net() { [ ! -e "$TEST_TMPDIR/network-called" ] || { echo "a network tool was called:"; cat "$TEST_TMPDIR/network-called"; return 1; }; }
```

setup() stubs only devcontainer, pgrep and docker (`test/cc-isolated-functions.bats:57`: `printf '#!/usr/bin/env bash\nexit 0\n' > "$TEST_TMPDIR/bin/devcontainer"`; `:61-62` pgrep, docker). Both cases open with `net_shims` (`:2181`, `:2200`) and close with `no_net` (`:2193`, `:2220`). CLAUDE.md: "Stub `claude`, `curl`, `gh` and `wget` in `setup()` with a PATH shim".

**Evidence:** `test/cc-isolated-functions.bats:21-65`, `test/cc-isolated-functions.bats:2163-2221`, `CLAUDE.md` (Tests section)

---

## Claim 15: "YOUR absolute global core.hooksPath outside the checkout does not hide a hook planted in .git/hooks" with "with it git skips .git/hooks, but a plant there runs again once the setting goes, so the scan must still name it", and the `--show-scope` assertion

**Location:** `test/cc-isolated-functions.bats:2178-2194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git 2.39.5's hooksPath override (G1), the `--show-scope` precondition (global scope, path outside `$TEST_TMPDIR/proj`), the case passing (H1) and failing against MB; does not establish other hook-running entry points (receive hooks, which `_snap_entry_hooks` walks separately).

```bash
# test/cc-isolated-functions.bats:2184-2191
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
  git config --global core.hooksPath "$TEST_TMPDIR/owner-hooks"
  [ "$(git -C "$SCAN_WS" config --show-scope core.hooksPath)" = "global	$TEST_TMPDIR/owner-hooks" ]
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.git/hooks" pre-push
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/.git/hooks/pre-push  file 755 "* ]]
```

G1 (`$S/logs/hookspath-probe.txt`): `with global hooksPath: marker=none`, `without: marker=ran`. The assertion asserts git sees the setting at global scope; it would fail if the export did not reach git. `SCAN_WS` is `$TEST_TMPDIR/proj` (`test/cc-isolated-functions.bats:1633-1634`), so the hooks dir is outside the checkout.

**Evidence:** `test/cc-isolated-functions.bats:1632-1643`, `test/cc-isolated-functions.bats:2178-2194`, `$S/logs/hookspath-probe.txt`, `$S/logs/head-cc.txt`, `$S/logs/mb-cc.txt`

---

## Claim 16: "The scan reads config with a bare `git config --list` from / (cc-exit-scan.sh, _snap_host_config), so system config counts wherever git reads it. The helper's GIT_CONFIG_NOSYSTEM=1 keeps a runner's system file out."

**Location:** `test/cc-isolated-functions.bats:2197-2199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers "bare" as "no scope flag" (the call also passes `--no-includes --show-origin --null`) and the pin's NOSYSTEM keeping a GIT_CONFIG_SYSTEM file out; does not establish a real `/etc/gitconfig` on a host runner (assumed to follow the same git rule).

The call is quoted in Claim 9 (`devcontainer-config/cc-exit-scan.sh:612`). Run MD (helper without `GIT_CONFIG_NOSYSTEM=1`): the system case fails at its first pinned assertion, `[ -z "$(git -C "$SCAN_WS" config core.hooksPath)" ]` (:2205), so the pin's NOSYSTEM is what keeps the test's system file out.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:606-650`, `test/hooks/hermetic-git.bash:42`, `$S/logs/md-cc.txt`

---

## Claim 17: "YOUR system config (GIT_CONFIG_SYSTEM) is read once the pin lets git read it; pinned, it is kept out" (case name, with "Pinned: git sees no hooksPath, so the scan does not walk .githooks." and "Unpinned: the system file's relative hooksPath is walked inside the checkout.")

**Location:** `test/cc-isolated-functions.bats:2196-2221`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both halves binding (MD breaks the pinned half, MC the unpinned one) and the `.githooks` dir surviving the `rm` so the second snapshot records it as existing; does not establish system-config keys other than core.hooksPath.

```bash
# test/cc-isolated-functions.bats:2209-2218
  [ "$status" -eq 0 ] || { echo "pinned: $output"; false; }
  rm "$SCAN_WS/.githooks/pre-push"
  # Unpinned: the system file's relative hooksPath is walked inside the checkout.
  unset GIT_CONFIG_NOSYSTEM
  [ "$(git -C "$SCAN_WS" config --show-scope core.hooksPath)" = "system	.githooks" ]
  before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.githooks" pre-push
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 1 ]
  [[ "$output" == *"+ hook $SCAN_WS/.githooks/pre-push "* ]]
```

The relative value resolves against the working tree and is walked when inside the checkout (`devcontainer-config/cc-exit-scan.sh:630-632`: `t="$(_snap_path "$val" "$t")"` / `if _snap_inside_ws "$t"; then _snap_hooks "$t" || return 1; fi`).

**Evidence:** `test/cc-isolated-functions.bats:2196-2221`, `devcontainer-config/cc-exit-scan.sh:627-633`, `$S/logs/head-cc.txt`, `$S/logs/mc-cc.txt`, `$S/logs/md-cc.txt`

---

## Claim 18: "The hook exits 0, so only its marker can show it ran; the refusing hooks of the cases below would also show as a failed inner case. The network tools are shimmed to record and fail in this case's body, not in setup() as CLAUDE.md asks, so the suite's other cases are unchanged."

**Location:** `test/hooks/hermetic-git.bats:135-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the hook body, the "also" (refusing hooks log and fail, Claim 6) and the in-body shim; does not establish that no other network binary is reached.

`test/hooks/hermetic-git.bats:146`: `printf '#!/bin/sh\necho ran >> "%s"\n' "$marker" > "$hk/post-commit"` (no exit status, so 0). `:140-145` write the same record-and-`exit 97` shims as Claim 14 into `$T/netshim` and prepend it to PATH; setup() (`:24-29`) does only `pin_hermetic_git` and `T="$BATS_TEST_TMPDIR"`.

**Evidence:** `test/hooks/hermetic-git.bats:24-29`, `test/hooks/hermetic-git.bats:132-164`

---

## Claim 19: "The control: with the owner's global config in place of the pin's /dev/null (setup() pinned the rest), the owner's hook runs on a commit."

**Location:** `test/hooks/hermetic-git.bats:150-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers that the control subshell overrides only GIT_CONFIG_GLOBAL over setup()'s pin and that its marker check passes (H2); does not establish anything about the system config, which stays pinned out.

```bash
# test/hooks/hermetic-git.bats:152-154
  (export GIT_CONFIG_GLOBAL="$T/owner/gitconfig"
   git init -q "$T/ctl" && git -C "$T/ctl" "${id[@]}" commit -q --allow-empty -m x)
  [ "$(cat "$marker" 2>/dev/null)" = ran ] || { echo "control: the owner's global hooksPath hook did not run"; return 1; }
```

setup() calls `pin_hermetic_git` (`:27`), which exports NOSYSTEM, XDG and template pins (`test/hooks/hermetic-git.bash:42-43`).

**Evidence:** `test/hooks/hermetic-git.bats:24-29`, `test/hooks/hermetic-git.bats:150-155`, `$S/logs/head-hg.txt`

---

## Claim 20: "Pinned after the owner's setting is in the environment, as a suite's setup() is." (the pinned subshell)

**Location:** `test/hooks/hermetic-git.bats:157-162`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the pin overrides an exported GIT_CONFIG_GLOBAL and that dropping that override fails the case (MA); does not establish suites that call git before the pin.

```bash
# test/hooks/hermetic-git.bats:158-162
  (export GIT_CONFIG_GLOBAL="$T/owner/gitconfig"
   pin_hermetic_git
   git init -q "$T/fixture" && git -C "$T/fixture" "${id[@]}" commit -q --allow-empty -m x)
  [ "$(git -C "$T/fixture" rev-list --count HEAD)" = 1 ]
  [ ! -e "$marker" ] || { echo "the owner's global hooksPath hook ran $(wc -l < "$marker") time(s) under the pin"; return 1; }
```

The commit-count line guards against a commit that never happened passing the marker check vacuously. H2 passes; MA fails at :162.

**Evidence:** `test/hooks/hermetic-git.bats:157-163`, `$S/logs/head-hg.txt`, `$S/logs/ma-hg.txt`

---

## Claim 21: "Epoch times, not ls's default: that prints a time of day only for an mtime in the last six months and not in the future"

**Location:** `test/scripts/board.bats:447-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Same as Claim 2 (GNU ls 9.1, this locale); does not establish other ls implementations.

See Claim 2's L1 output (`$S/logs/ls-probe.txt`).

**Evidence:** `test/scripts/board.bats:447-452`, `$S/logs/ls-probe.txt`

---

## Claim 22: "so a clock that steps back (seen under WSL2) turned an unchanged entry's \"13:17\" into \"2026\""

**Location:** `test/scripts/board.bats:448-450`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism (an mtime now in the future lists as the year, L1) and that this host is WSL2 (`uname -r` 6.18.58.1-microsoft-standard-WSL2); does not establish the sighting of the clock step itself (Claim 1), and "13:17" is illustrative (the recorded failure shows 13:22).

L1: `-rw-r--r-- 1 node node 0 Dec 10  2026 fut2s` for an mtime 2 s ahead.

**Evidence:** `$S/logs/ls-probe.txt`; the `uname -r` value was printed to the console at the start of run G1 (2026-12-10T21:45:26Z, exit 0), not captured in a log file. It matches the session environment's stated OS version.

---

## Claim 23: "and it hides a write within the minute" (and, implicitly, that `--time-style=+%s.%N` is clock-independent and shows it)

**Location:** `test/scripts/board.bats:450-452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers mtime changes within the same minute that leave size and mode alone; does not establish detection of a write that restores the old mtime.

L1: the default lists `past` as `Dec 10 13:44` (minute resolution) while `--time-style=+%s.%N` lists `1796939074.498772523`, and the future file `1796939076.509000000` keeps the same format (no recent/old split, since the format has no newline).

**Evidence:** `$S/logs/ls-probe.txt`

---

## Claim 24: "The three listing pairs in this file share this style."

**Location:** `test/scripts/board.bats:451`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers all six `ls -l` lines in board.bats at 1375ffa9 and the six symlink cases passing (H3); does not establish that a future copy keeps the flag (rubric C6).

`git grep -n 'ls -l' 1375ffa9 -- test/scripts/board.bats` returns `:452`, `:454`, `:596`, `:599`, `:621`, `:623`, each `ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out"`.

**Evidence:** `test/scripts/board.bats:452-623`, `$S/logs/head-board.txt`

---

## Claim 25: "GNU ls prints \"Mon DD HH:MM\" only for an mtime that is not in the future, else \"Mon DD  YYYY\"."

**Location:** commit d60148b1 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the future half of the rule; omits the six-month half (an mtime over ~6 months old also prints the year), which the comment and research doc now state.

L1: `-rw-r--r-- 1 node node 0 May 10  2026 old` (7 months ago, not in the future, still the year).

**Evidence:** `$S/logs/ls-probe.txt`

---

## Claim 26: "All three listings now use --time-style=+%s.%N (the prior art in approval-reask-scan.bats)"; "test-only; scripts/board.sh unchanged."

**Location:** commit d60148b1 (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the board.bats lines, the prior art (Claim 4) and `git diff --stat f54fe7db..1375ffa9` listing no scripts/ file; does not cover the run tallies (Claim 1).

`git diff --stat f54fe7db..1375ffa9` lists only five docs/ files and the three test files (paraphrased — no quote available because the claim covers absence of a path in the stat).

**Evidence:** `test/scripts/board.bats:452-623`, `test/scripts/approval-reask-scan.bats:312`

---

## Claim 27: "runs on an unpinned commit (control) and not on one made after pin_hermetic_git"

**Location:** commit c1bedf38 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the control's environment; the commit is immutable and 1375ffa9 already corrected the test comment.

The control is not unpinned: it overrides only GIT_CONFIG_GLOBAL over setup()'s pin (Claim 19, `test/hooks/hermetic-git.bats:152`: `(export GIT_CONFIG_GLOBAL="$T/owner/gitconfig"`). Precise: "a commit with only the pin's global /dev/null replaced".

**Evidence:** `test/hooks/hermetic-git.bats:24-29`, `test/hooks/hermetic-git.bats:150-155`

---

## Claim 28: "Fails against a helper that drops GIT_CONFIG_GLOBAL=/dev/null"; "(fails against a scan that skips .git/hooks when a global hooksPath is set)"; "(fails against a scan reading --global only)"; "Each new case shims claude, curl, gh and wget."

**Location:** commit c1bedf38 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers mutants MA, MB and MC as built by this reviewer from the prose, and the shims in all three new cases; does not establish the author's exact mutant edits, which are not recorded.

MA fails at `hermetic-git.bats:162`, MB at `cc-isolated-functions.bats:2190`, MC at `:2217`; all pass unmutated (H1, H2). Shims: `test/cc-isolated-functions.bats:2170` and `test/hooks/hermetic-git.bats:140` both loop `for b in claude curl gh wget; do`.

**Evidence:** `$S/logs/ma-hg.txt`, `$S/logs/mb-cc.txt`, `$S/logs/mc-cc.txt`, `$S/logs/head-cc.txt`, `$S/logs/head-hg.txt`

---

## Claim 29: 1375ffa9's list: "The global-hooksPath scan case asserts git sees the setting (`--show-scope`), as the system case does"; "the board.bats ls comment names the six-month rule too"; "The shim failure text matches board.bats's; the (C4) label names its rubric"; "api-consistency F2 (a shared shim helper) is Won't-Fix, recorded in the rubric and research doc."

**Location:** commit 1375ffa9 (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed change being present at 1375ffa9; does not re-verdict the pass-1 findings themselves.

`test/cc-isolated-functions.bats:2186` and `:2213` both use `config --show-scope core.hooksPath`. `test/scripts/board.bats:448`: "mtime in the last six months and not in the future". `test/scripts/board.bats:31`: `{ echo "a network tool was called:"; cat "$SENTINEL"; return 1; }`, the same text as `test/cc-isolated-functions.bats:2176` and `test/hooks/hermetic-git.bats:163`. `test/hooks/hermetic-git.bats:133`: `# C4 of docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md:`. `docs/reviews/code-review-rubric-2026-12-10-q429-flake-and-git-config-gaps.md:33`: row C4, "api-consistency F2 ... Won't-Fix"; research doc:105 "(rubric C4, Won't-Fix)".

**Evidence:** `test/cc-isolated-functions.bats:2176-2213`, `test/scripts/board.bats:31`, `test/scripts/board.bats:447-451`, `test/hooks/hermetic-git.bats:133-163`, `docs/reviews/code-review-rubric-2026-12-10-q429-flake-and-git-config-gaps.md:33`

---

## Claims Requiring Attention

### Incorrect
- **Claim 6** (`docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:76`): the hostile-caller cases' refusing hook does not show "only as a failed inner case". It also appends to `$CALLER_HOOK_LOG`, and `caller_untouched` (`test/hooks/hermetic-git.bats:89`) checks that log. Drop "only", or say "also".

### Stale
- (none)

### Mostly Accurate
- **Claim 10** (`docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:83`): `hermetic-git.bash:40` should be `:42`. Line 40 is the shellcheck comment.
- **Claim 25** (commit d60148b1): the ls rule omits the six-month half. The comment and research doc state it correctly. The commit cannot be changed.
- **Claim 27** (commit c1bedf38): the control is not "unpinned". Only the global config is replaced, and the test comment says so since 1375ffa9.

### Unverifiable
- **Claim 1** (`docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:20-63`, commit d60148b1): the 3/150 and 0/60 tallies and the 13:22:01.002 -> 00.773 step need the author's run logs or a long loop on this host. The mechanism behind them is reproduced (Claims 2, 22).

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-final-r1-2026-12-10-q429-flake-and-git-config-gaps.md, structured per the code-fact-check skill, with `Commit: 1375ffa9` as its first line.
- Answered: yes. I checked all five requested claim areas. Mutants MA-MD and the ls and hooksPath probes ran in scratch copies.
- Out of scope: hallucination-patterns.md is not updated. The one Incorrect verdict (Claim 6) misdescribes how a test observes something; it is not a fabricated symbol, and the brief allows writing only this report. Execution logs stay in the scratchpad rather than docs/reviews/execution-logs/ for the same reason. One observation outside the code claims: the research doc's `## Checks` section (line 97) still holds the literal `PLACEHOLDER_CHECKS`.
- Escalate: nothing. All five non-Verified items are prose in docs or commits, and none changes what a test proves. Every C4 case binds to its mutant.
- Decisions I made: I built mutants MB and MC from the commit message's prose, because the author's exact edits are not recorded. I added MD (the helper without `GIT_CONFIG_NOSYSTEM=1`) to show that the system case's pinned half is load-bearing.
