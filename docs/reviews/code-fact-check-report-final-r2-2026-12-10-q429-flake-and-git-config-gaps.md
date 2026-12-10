Commit: 1375ffa9

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-10-q429-flake-and-git-config-gaps`, branch `test/q429-flake-git-config-gaps`)
**Scope:** `git diff f54fe7db..1375ffa9 -- test/` (test/cc-isolated-functions.bats, test/hooks/hermetic-git.bats, test/scripts/board.bats), the three commit messages f54fe7db..1375ffa9, and the code claims in docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md
**Checked:** 2026-12-10
**Total claims checked:** 28
**Summary:** 22 verified, 4 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Execution provenance: every executed run used a scratch copy built with `git -C <wt> archive 1375ffa9 | tar -x -C <dir>` under `/tmp/claude-1000/s/324121258647/scratchpad/2026-12-10-q429-flake-and-git-config-gaps/review2/fc2/` (called `$FC` below). No tracked worktree file was edited. Mutants (each a one-line change in its own copy; diffs verified with `diff -r head mN`):

- **M1** (`$FC/m1`): `test/hooks/hermetic-git.bash:42` `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1` → `export GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1`.
- **M2** (`$FC/m2`): `devcontainer-config/cc-exit-scan.sh:880` `_snap_hooks "$real/hooks" || return 1` → `if [ -z "$(cd / && git config --global core.hooksPath)" ]; then _snap_hooks "$real/hooks" || return 1; fi`.
- **M3** (`$FC/m3`): `cc-exit-scan.sh:610` `[ -z "$file" ] || src=(--file "$file")` → `if [ -z "$file" ]; then src=(--global); else src=(--file "$file"); fi` (the top-level host-config read becomes `--global` only).
- **M4** (`$FC/m4`): `cc-exit-scan.sh:612` `(cd / && git --no-pager config …` → `(cd / && unset GIT_CONFIG_NOSYSTEM && git --no-pager config …` (the scan ignores the pin).

Logs: `$FC/logs/runs.txt` (head + M1-M3, 2026-12-10T13:43:08-08:00 to 13:43:27), `$FC/logs/m4.txt` (13:43:42), `$FC/logs/board.txt` (13:43:49), `$FC/logs/ls-style.txt` (13:42:43, GNU coreutils 9.1), `$FC/logs/hookspath.txt` (13:45:31).

---

## Claim 1: "So about 2% alone (3 of 150), and 0 of 60 under heavy parallel load" / "The clock in this container steps back" / "The full-time listings were byte-identical"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:20-49` (also commit d60148b1 body: "3 of 150 alone; full-time listings identical", "a probe's `date` went 13:22:01.002 -> 13:22:00.773")
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the internal consistency of the run table and the quoted failing output; does not establish that the runs happened or that the clock stepped, which are historical observations of probe runs whose logs are not in the repo.

The table rows are internally consistent: `| ... | 60 | 1 (run 6, case `heads`) |`, `| ... | 16 | 1 |`, `| ... | 74 | 1 |` (`research…md:22-24`) sum to 150 runs and 3 failures, matching "3 of 150" (`:27`) and the commit message. The quoted output shows `# 13:22:01.002557038 date before the heads case's listing` then `# 13:22:00.773451351 date after it` (`research…md:34-35`), consistent with the commit's "13:22:01.002 -> 13:22:00.773". The original probe output lives under `/tmp/bats-run-*` (paraphrased — no quote available because the run directories are not in the repo or the scratchpad), so the observation itself cannot be re-read. Verifying it needs the probe logs or a fresh multi-hour repro loop; the mechanism it relies on is checked in Claims 2 and 5.

**Evidence:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:20-45`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "GNU ls prints `Mon DD HH:MM` only for a time in the past six months that is not in the future. Otherwise it prints `Mon DD  YYYY`."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU ls 9.1's default (`LC_ALL=C`) long-format time column for a now, +30 s future, -5 month and -7 month mtime; does not establish other locales or non-GNU ls.

Command (cwd `$FC/lsprobe`, 2026-12-10T13:42:43-08:00, exit 0): `touch f_now; touch -d '+30 seconds' f_future; touch -d '-7 months' f_old; touch -d '-5 months' f_5mo; LC_ALL=C ls -l; LC_ALL=C ls -l --time-style=+%s.%N`. Output (`$FC/logs/ls-style.txt`):

```
-rw-r--r-- 1 node node 0 Jul 10 14:42 f_5mo
-rw-r--r-- 1 node node 0 Dec 10  2026 f_future
-rw-r--r-- 1 node node 0 Dec 10 13:42 f_now
-rw-r--r-- 1 node node 0 May 10  2026 f_old
```

A +30 s mtime and a 7-month-old mtime print the year; now and 5 months ago print the time of day.

**Evidence:** `$FC/logs/ls-style.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "All three `ls -lR` comparisons in `test/scripts/board.bats` (lines 447/449, 591/594, 616/618 before the fix …)"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line numbers of the listing pairs at base f54fe7db and that all six now carry the flag; does not establish anything about other `ls` uses in the file.

`git show f54fe7db:test/scripts/board.bats | grep -n "ls -lR"` prints exactly `447:`, `449:`, `591:`, `594:`, `616:`, `618:`, each `ls -lR "$BATS_TEST_TMPDIR/out"`. At HEAD the same six are at `test/scripts/board.bats:452,454,596,599,621,623`, each `ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out"`.

**Evidence:** `test/scripts/board.bats:452-454`, `test/scripts/board.bats:596-599`, `test/scripts/board.bats:621-623`, `git show f54fe7db:test/scripts/board.bats` lines 447-618
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "this case, the in-place docs/ case and the in-place W case, which failed the same way in the 2026-12-06 and 2026-12-09 health checks"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:57`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which board.bats case the two cycle records name; does not establish that the in-place docs/ case ever failed, nor that the recorded failures had the clock-step cause.

The 2026-12-06 record names `test/scripts/board.bats` 216 "(case `index`: "a write landed outside")" (`docs/working/cycles/cycle-2026-12-06.md:310`), and the 2026-12-09 record names board.bats 217 "("gitfile: a write landed outside")" (`docs/working/cycles/cycle-2026-12-09.md:303`, again at `:804`). Both `index` and `gitfile` are kinds of the in-place W case only: `for k in gitfile wtdir wtindex wtlog index log; do` (`test/scripts/board.bats:609`, inside the `@test "in place, a symlink at W's .git, …"` at `:606`). If "which" covers the docs/ case too, nothing records it failing; the precise version is "the in-place W case, which failed the same way in the 2026-12-06 and 2026-12-09 health checks".

**Evidence:** `docs/working/cycles/cycle-2026-12-06.md:310`, `docs/working/cycles/cycle-2026-12-09.md:303`, `docs/working/cycles/cycle-2026-12-09.md:804`, `test/scripts/board.bats:606-623`
**Legibility-target:** for-author

---

## Claim 5: "That prints the epoch time with nanoseconds whatever the clock says now, so a clock step cannot change it, and a write within the same minute now shows."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `--time-style=+%s.%N` renders every mtime (future, recent, old) in one now-independent format at ns resolution; does not establish that every write under out/ changes a listed field (a write that restores mtime would still be invisible).

Same run as Claim 2 (`$FC/logs/ls-style.txt`): with `--time-style=+%s.%N` all four files print epoch.ns regardless of age or future-ness, e.g. `-rw-r--r-- 1 node node 0 1796938993.674124896 f_future` and `… 1796938963.668519142 f_now`. Two mtimes 30 s apart, which the default style would render at minute (or year) resolution, differ in the listing. The board suite passes with the new style at HEAD: `timeout 500 bats -f 'nothing lands through it|symlinked docs/ or file refuses' test/scripts/board.bats` (cwd `$FC/head`, 13:43:49, exit 0, `ok 1..3`, `$FC/logs/board.txt`).

**Evidence:** `$FC/logs/ls-style.txt`, `$FC/logs/board.txt`, `test/scripts/board.bats:452-454`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "Prior art: `test/scripts/approval-reask-scan.bats:312` already lists with `--time-style=+%s.%N`."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:57` (also commit d60148b1: "the prior art in approval-reask-scan.bats")
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line and flag; does not establish that the prior art uses `-R` (it uses `ls -ld` per entry).

`snap() { (cd "$P" && find .git -print0 | LC_ALL=C sort -z | xargs -0 ls -ld --time-style=+%s.%N -- && …); }` (`test/scripts/approval-reask-scan.bats:312`).

**Evidence:** `test/scripts/approval-reask-scan.bats:312`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "Today the three board.bats lines were the only `ls -lR` comparisons under `test/` (`rg -n "ls -lR" test/`)."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:66`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the literal `ls -lR` pattern across test/; does not establish that board.bats held the only two-time `ls -l` listing comparisons (other spellings exist, already clock-safe).

`rg -n "ls -lR" test/` matches only board.bats, and there are six lines, three pairs (Claim 3), not "three lines". The sentence before it states the pattern for "any test that compares `ls -l` output taken at two times"; one more such comparison exists under another spelling, `before="$(ls -lAR --time-style=full-iso "$R")"` … `[ "$(ls -lAR --time-style=full-iso "$R")" = "$before" ]` (`test/scripts/live-verify-trailer-scan.bats:283,285`), which the `ls -lR` pattern misses but which already uses a full time style. Precise version: "the three board.bats listing pairs were the only `ls -lR` comparisons; the other two-time `ls` comparisons (`approval-reask-scan.bats:312`, `live-verify-trailer-scan.bats:283-285`) already use a full time style."

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:283-285`, `test/scripts/approval-reask-scan.bats:312`, `test/scripts/board.bats:452-623`
**Legibility-target:** for-author

---

## Claim 8: "with `GIT_CONFIG_GLOBAL=/dev/null` dropped from `hermetic-git.bash`'s export line …, it fails: "the owner's global hooksPath hook ran 1 time(s) under the pin""

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hermetic-git C4 case against M1; does not establish the case against other partial pins (e.g. one that drops GIT_CONFIG_NOSYSTEM only, which this case does not model).

Command: `timeout 300 bats -f 'global core.hooksPath outside the checkout' test/hooks/hermetic-git.bats`. At HEAD (cwd `$FC/head`, 13:43:08): `ok 1`, exit 0. Under M1 (cwd `$FC/m1`, 13:43:16): `not ok 1`, exit 1, failing at `(in test file test/hooks/hermetic-git.bats, line 162)` with `# the owner's global hooksPath hook ran 1 time(s) under the pin`.

**Evidence:** `$FC/logs/runs.txt` (head-hg, m1-hg), `test/hooks/hermetic-git.bash:42`, `test/hooks/hermetic-git.bats:162`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "A mutant scan that skips `.git/hooks` when a global hooksPath is set (`cc-exit-scan.sh:880` …) fails this case. The existing "a hook planted in .git/hooks is named" case still passes against that mutant"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:79`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that :880 is the `.git/hooks` walk and the two case outcomes under M2 (built from the prose; the author's mutant text is not recorded); does not establish other mutant shapes.

`_snap_hooks "$real/hooks" || return 1` is `devcontainer-config/cc-exit-scan.sh:880`, inside `_snap_gitdir()` (`:870`, read to `:900+`). Under M2: `timeout 300 bats -f 'exit scan C4' test/cc-isolated-functions.bats` (cwd `$FC/m2`, 13:43:17, exit 1) gives `not ok 1 exit scan C4: YOUR absolute global core.hooksPath …` failing at `line 2190` (`[ "$status" -eq 1 ]`), while `ok 2` (the system case is unaffected). `timeout 300 bats -f 'a hook planted in .git/hooks is named' …` under M2 (13:43:21) gives `ok 1`, exit 0. At HEAD both pass (13:43:08, 13:43:13).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:870-882`, `test/cc-isolated-functions.bats:2190`, `$FC/logs/runs.txt` (head-c4, head-base, m2-c4, m2-base)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "`devcontainer-config/cc-exit-scan.sh:612` reads config with `(cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list)`, which has no scope flag … the comment at `:599` ("your own global and system config") is accurate."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:83`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted line, its line number, the :599 comment, and that the top-level call (empty `src`) reads system config; does not establish the include-recursion path, which passes `--file`.

`if ! (cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list) > "$out" 2> "$out.err"; then` (`cc-exit-scan.sh:612`), with `src` empty unless `[ -z "$file" ] || src=(--file "$file")` (`:610`); callers at `:991` and `:1004` pass no file. `# your own global and system config (read from /, so no repo is discovered), with` (`:599`). Executed: M3 (adds `--global`) fails the unpinned half of the system case (Claim 12), so the unscoped read is what reaches system config.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:598-650`, `devcontainer-config/cc-exit-scan.sh:991`, `devcontainer-config/cc-exit-scan.sh:1004`, `$FC/logs/runs.txt` (m3-c4)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "The test helper's `GIT_CONFIG_NOSYSTEM=1` (`test/hooks/hermetic-git.bash:40`)"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:83`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line reference; does not affect the behavioral claim (that the helper sets it), which is right.

The export is on line 42: `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1` (`test/hooks/hermetic-git.bash:42`). Line 40 is `# shellcheck disable=SC2046  # word splitting is wanted: one name per line` (`:40`). The file is unchanged on this branch (`git diff --stat f54fe7db..HEAD -- test/hooks/hermetic-git.bash` is empty), so the reference was never :40. Fix: `:42`.

**Evidence:** `test/hooks/hermetic-git.bash:37-44`
**Legibility-target:** for-author

---

## Claim 12: "Pinned: … git sees no hooksPath, and a hook planted in `.githooks` leaves the scan at exit 0. With `GIT_CONFIG_NOSYSTEM` unset: … `system	.githooks`, and the scan names … A mutant that reads `--global` only at `:612` … fails the unpinned half."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:87-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both halves at HEAD and M3's failure point; does not establish anything about a real host's system file (the case uses a test-owned GIT_CONFIG_SYSTEM).

At HEAD the case passes (`ok 2`, 13:43:08). Under M3 (cwd `$FC/m3`, 13:43:23, exit 1) it fails at `line 2217` — `[ "$status" -eq 1 ]` after `unset GIT_CONFIG_NOSYSTEM` (`test/cc-isolated-functions.bats:2212`) — i.e. the unpinned half; the pinned `[ "$status" -eq 0 ]` at `:2209` passed. The relative-global case still passes under M3 (13:43:27), so M3 changes only the system read.

**Evidence:** `test/cc-isolated-functions.bats:2196-2221`, `$FC/logs/runs.txt` (m3-c4, m3-relglobal)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "`guides/test-hermeticity.md` does not describe the git-config pin. The pin is described in `test/hooks/hermetic-git.bash`'s header (the "A global or system config can name a hooks path" bullet)."

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:93`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guide's text and the header bullet; does not establish whether other guides mention the pin.

`grep -n "hermetic\|GIT_CONFIG" guides/test-hermeticity.md` finds only general hermeticity text (title, lint, decision 017) and no `GIT_CONFIG` or `pin_hermetic_git` (paraphrased — no quote available because the claim is about absence of a match). The header reads `#   - A global or system config can name a hooks path or a signing setting,` / `#     and both apply to the fixture's commits.` (`test/hooks/hermetic-git.bash:19-20`).

**Evidence:** `guides/test-hermeticity.md`, `test/hooks/hermetic-git.bash:19-20`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "C2, the pin's second copy in `test/lib/build-loop-fixtures.bash:15-16` …; C6, board.bats repeats the listing command six times"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two locators; does not evaluate the follow-ups themselves.

`unset $(git rev-parse --local-env-vars)` and `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` are lines 15 and 16 of `test/lib/build-loop-fixtures.bash`. The listing command appears six times (Claim 3).

**Evidence:** `test/lib/build-loop-fixtures.bash:15-16`, `test/scripts/board.bats:452-623`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "shim the network tools in their own body, not in setup() as CLAUDE.md asks, so the rest of this suite is unchanged: each shim records that it ran and fails, and the case wants no record."

**Location:** `test/cc-isolated-functions.bats:2163-2176`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the shim and check functions and their call sites; does not establish whether hermeticity-lint accepts this placement.

`printf '#!/bin/sh\necho "%s $*" >> "%s/network-called"\nexit 97\n' …` for `claude curl gh wget` (`:2170-2173`), prepended to PATH (`:2174`); `no_net() { [ ! -e "$TEST_TMPDIR/network-called" ] || { echo "a network tool was called:"; …; return 1; }; }` (`:2176`). `net_shims`/`no_net` are called only at `:2181/:2193` and `:2200/:2220`; `setup()` (`:21-65`, read) installs only devcontainer/pgrep/docker stubs. Workspace `CLAUDE.md` says "Stub `claude`, `curl`, `gh` and `wget` in `setup()` with a PATH shim".

**Evidence:** `test/cc-isolated-functions.bats:21-65`, `test/cc-isolated-functions.bats:2163-2220`, `CLAUDE.md` (Tests section)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "with it git skips .git/hooks, but a plant there runs again once the setting goes, so the scan must still name it."

**Location:** `test/cc-isolated-functions.bats:2179-2180`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's behavior for an absolute global hooksPath and its removal; does not establish behavior for repo-level hooksPath.

Probe (cwd `$FC/hp`, 2026-12-10T13:45:31-08:00, exit 0, `$FC/logs/hookspath.txt`): with `GIT_CONFIG_GLOBAL=$PWD/g.cfg`, `core.hooksPath=$PWD/oh` and an executable `r/.git/hooks/post-commit` that echoes `planted-ran`, a commit prints nothing; after `git config --global --unset core.hooksPath` the next commit prints `planted-ran`.

**Evidence:** `$FC/logs/hookspath.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: Test name "exit scan C4: YOUR absolute global core.hooksPath outside the checkout does not hide a hook planted in .git/hooks", including the new `--show-scope` assertion

**Location:** `test/cc-isolated-functions.bats:2178-2194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the setting is in force as global (asserted), outside the checkout, and that the case binds against M2; does not establish the scan's handling of a global hooksPath that points inside the checkout (covered by the existing relative case at :2150).

`git config --global core.hooksPath "$TEST_TMPDIR/owner-hooks"` with `GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"` (`:2183-2185`); `[ "$(git -C "$SCAN_WS" config --show-scope core.hooksPath)" = "global	$TEST_TMPDIR/owner-hooks" ]` (`:2186`); `SCAN_WS` is `$TEST_TMPDIR/proj` (`scan_repo`, `:1632-1636`), so the hooks dir is outside it. The case asserts `[ "$status" -eq 1 ]` and `*"+ hook $SCAN_WS/.git/hooks/pre-push  file 755 "*` (`:2190-2191`), and fails under M2 (Claim 9).

**Evidence:** `test/cc-isolated-functions.bats:1632-1642`, `test/cc-isolated-functions.bats:2178-2194`, `$FC/logs/runs.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "The scan reads config with a bare `git config --list` from / (cc-exit-scan.sh, _snap_host_config), so system config counts wherever git reads it. The helper's GIT_CONFIG_NOSYSTEM=1 keeps a runner's system file out."

**Location:** `test/cc-isolated-functions.bats:2197-2199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "bare" in the sense of no scope flag (the call also passes `--no-includes --show-origin --null`) and both halves of the conclusion; does not establish system-file reading for the include recursion, which uses `--file`.

See Claim 10 for the line. Removing the scope-free read (M3) makes the unpinned half fail (Claim 12). Making the scan ignore the pin (M4: `unset GIT_CONFIG_NOSYSTEM` inside the subshell) makes the pinned half fail: cwd `$FC/m4`, `timeout 300 bats -f 'exit scan C4: YOUR system' test/cc-isolated-functions.bats`, 13:43:42, exit 1, `line 2209`, output `+ hook /tmp/tmp.p6ygVHinSu/proj/.githooks/pre-push  file 755 …` (`$FC/logs/m4.txt`). So the helper's `GIT_CONFIG_NOSYSTEM=1` (`hermetic-git.bash:42`) is what keeps the system file out of the scan.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:606-650`, `test/hooks/hermetic-git.bash:42`, `$FC/logs/m4.txt`, `$FC/logs/runs.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: Test name "exit scan C4: YOUR system config (GIT_CONFIG_SYSTEM) is read once the pin lets git read it; pinned, it is kept out"

**Location:** `test/cc-isolated-functions.bats:2196-2221`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each half is load-bearing (M3 fails the unpinned half, M4 the pinned half) and that the pinned half re-takes no new snapshot problem (the hook is removed and a fresh `before` is taken before the unpinned plant); does not establish behavior with a real `/etc/gitconfig`.

Pinned: `[ -z "$(git -C "$SCAN_WS" config core.hooksPath)" ]` (`:2205`), plant, `[ "$status" -eq 0 ] || { echo "pinned: $output"; false; }` (`:2209`), `rm "$SCAN_WS/.githooks/pre-push"` (`:2210`). Unpinned: `unset GIT_CONFIG_NOSYSTEM` (`:2212`), `--show-scope` = `system	.githooks` (`:2213`), new `before` (`:2214`), plant, `[ "$status" -eq 1 ]` (`:2217`) and the `+ hook $SCAN_WS/.githooks/pre-push ` match. M3 fails at `:2217`, M4 at `:2209` (Claims 12, 18).

**Evidence:** `test/cc-isolated-functions.bats:2196-2221`, `$FC/logs/runs.txt`, `$FC/logs/m4.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "The hook exits 0, so only its marker can show it ran; the refusing hooks of the cases below would also show as a failed inner case. The network tools are shimmed … in this case's body, not in setup() as CLAUDE.md asks, so the suite's other cases are unchanged."

**Location:** `test/hooks/hermetic-git.bats:133-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook body, refusing_hook, and the shim placement; does not establish hermeticity-lint's view of the placement.

Hook: `printf '#!/bin/sh\necho ran >> "%s"\n' "$marker" > "$hk/post-commit"` (`:146`), whose last command is a successful `echo`. `refusing_hook` writes `'echo ran >> "$CALLER_HOOK_LOG"' 'exit 1'` (`:49-53`) and is used by `hostile_git` (`:66-67`), called by the inner-suite cases at `:170, :176, :182, :192`, which are below the new case (`:132`; the control at `:92` above it also uses it). The shims are built at `:140-144` inside the case; `setup()` (`:23-28`) only pins and sets `T`.

**Evidence:** `test/hooks/hermetic-git.bats:23-28`, `test/hooks/hermetic-git.bats:47-67`, `test/hooks/hermetic-git.bats:132-164`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "The control: with the owner's global config in place of the pin's /dev/null (setup() pinned the rest), the owner's hook runs on a commit."

**Location:** `test/hooks/hermetic-git.bats:150-155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the control subshell overrides only GIT_CONFIG_GLOBAL on top of setup()'s pin and that its assertion passed at HEAD; does not establish that the control would catch a hook that runs but fails to write the marker.

`setup() { pin_hermetic_git; T="$BATS_TEST_TMPDIR"; }` (`:23-28`); control: `(export GIT_CONFIG_GLOBAL="$T/owner/gitconfig"` / `git init -q "$T/ctl" && git -C "$T/ctl" "${id[@]}" commit -q --allow-empty -m x)` (`:152-153`), then `[ "$(cat "$marker" 2>/dev/null)" = ran ] || { echo "control: …"; return 1; }` (`:154`). At HEAD this passed (head-hg `ok 1`), and M1 failed only later at `:162`, so the control's marker was written.

**Evidence:** `test/hooks/hermetic-git.bats:23-28`, `test/hooks/hermetic-git.bats:150-155`, `$FC/logs/runs.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: "Pinned after the owner's setting is in the environment, as a suite's setup() is." (and the case name "… runs no hook in a pinned fixture (C4)")

**Location:** `test/hooks/hermetic-git.bats:157-163`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that pin_hermetic_git runs after the owner's GIT_CONFIG_GLOBAL is exported and that the no-marker assertion binds against M1; does not establish that the pin also covers a system-config hooksPath in this case (not modelled here; the system case in cc-isolated-functions covers the scan side).

`(export GIT_CONFIG_GLOBAL="$T/owner/gitconfig"` / `pin_hermetic_git` / `git init -q "$T/fixture" && git -C "$T/fixture" "${id[@]}" commit -q --allow-empty -m x)` (`:158-160`); `[ "$(git -C "$T/fixture" rev-list --count HEAD)" = 1 ]` (`:161`) confirms the commit landed; `[ ! -e "$marker" ] || …` (`:162`) fails under M1 (Claim 8).

**Evidence:** `test/hooks/hermetic-git.bats:157-163`, `$FC/logs/runs.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23a: "ls's default … prints a time of day only for an mtime in the last six months and not in the future, so a clock that steps back … turned an unchanged entry's time into a year; and it hides a write within the minute. The three listing pairs in this file share this style."

**Location:** `test/scripts/board.bats:447-451`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ls rule, the minute-resolution blind spot, and that all three pairs use the flag; does not establish the specific historical instance (Claim 23b).

Rule and new style: Claims 2 and 5. The six listings at `:452,454,596,599,621,623` all read `ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out"` (Claim 3). The default `%b %e %H:%M` style cannot show a change inside one minute (paraphrased — no quote available because this follows from the format string shown in `$FC/logs/ls-style.txt`, which prints no seconds).

**Evidence:** `test/scripts/board.bats:447-454`, `$FC/logs/ls-style.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23b: "(seen under WSL2) turned an unchanged entry's "13:17" into "2026""

**Location:** `test/scripts/board.bats:449-450`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the platform (the kernel is `6.18.58.1-microsoft-standard-WSL2`); does not establish the "13:17" instance, which matches no recorded output on the branch (the research doc's failure shows `13:22`).

The research doc's only quoted failure shows `# < drwxr-xr-x 2 node node 4096 Dec 10 13:22 heads` / `# > … Dec 10  2026 heads` (`research…md:38-39`); no "13:17" listing is in the repo (paraphrased — no quote available because `grep -rln "13:17" docs/` finds only review reports discussing this comment). Verifying needs the run that showed 13:17; the illustrative time does not affect what the test does.

**Evidence:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:38-39`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: "GNU ls prints "Mon DD HH:MM" only for an mtime that is not in the future, else "Mon DD  YYYY"."

**Location:** commit `d60148b1` message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit message's statement of the ls rule; does not affect the code, which pass-1 already aligned (the comment and research doc now name the six-month rule).

The rule also prints the year for an mtime older than six months: `-rw-r--r-- 1 node node 0 May 10  2026 f_old` for a 7-month-old file (`$FC/logs/ls-style.txt`). Precise version: "only for an mtime within the past six months that is not in the future". A commit message cannot be amended without a history rewrite; recorded for completeness.

**Evidence:** `$FC/logs/ls-style.txt`, `git log -1 d60148b1`
**Legibility-target:** for-author

---

## Claim 25: "Notes: test-only; scripts/board.sh unchanged."

**Location:** commit `d60148b1` message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the whole branch's diff of scripts/ and devcontainer-config/; does not establish anything about docs changes.

`git diff --stat f54fe7db..HEAD -- scripts/ devcontainer-config/ test/hooks/hermetic-git.bash` prints nothing (paraphrased — no quote available because the claim is about the absence of a diff). The branch's `--stat` lists only six docs files and the three test files.

**Evidence:** `git diff --stat f54fe7db..1375ffa9`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "Fails against a helper that drops GIT_CONFIG_GLOBAL=/dev/null." / "(fails against a scan that skips .git/hooks when a global hooksPath is set)" / "(fails against a scan reading --global only). Each new case shims claude, curl, gh and wget."

**Location:** commit `c1bedf38` message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named mutants as rebuilt here from the prose (M1, M2, M3) and the shim lists; does not establish that the author's own mutant edits matched these.

M1 fails the hermetic-git case (Claim 8), M2 the global case (Claim 9), M3 the system case (Claim 12). Shim loops: `for b in claude curl gh wget; do` (`test/cc-isolated-functions.bats:2170`, used by both scan cases) and `for b in claude curl gh wget; do` (`test/hooks/hermetic-git.bats:141`).

**Evidence:** `$FC/logs/runs.txt`, `test/cc-isolated-functions.bats:2167-2176`, `test/hooks/hermetic-git.bats:140-144`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: "The global-hooksPath scan case asserts git sees the setting (`--show-scope`), as the system case does" / "The shim failure text matches board.bats's" / "the (C4) label names its rubric"

**Location:** commit `1375ffa9` message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three listed changes as present at HEAD; does not re-verdict the review findings they answer.

`--show-scope` assertions at `test/cc-isolated-functions.bats:2186` and `:2213`. board.bats: `[ ! -e "$SENTINEL" ] || { echo "a network tool was called:"; cat "$SENTINEL"; return 1; }` (`test/scripts/board.bats:31`); the new cases print the same `echo "a network tool was called:"` (`test/cc-isolated-functions.bats:2176`, `test/hooks/hermetic-git.bats:163`). Rubric named: `# The two C4 cases below (docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md)` (`test/cc-isolated-functions.bats:2163`) and `# C4 of docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md:` (`test/hooks/hermetic-git.bats:133`); that file's row reads `| C4 | No test models the owner's global `core.hooksPath` outside the checkout, and system-config reading is untested. | security I1, I2 | …` (`docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md:26`).

**Evidence:** `test/cc-isolated-functions.bats:2163-2213`, `test/hooks/hermetic-git.bats:133-163`, `test/scripts/board.bats:31`, `docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md:26`
**Legibility-target:** for-orchestrator-synthesis

---

## Not a claim: unfilled placeholder

`docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:95-97` is a `## Checks` heading followed by the literal line `PLACEHOLDER_CHECKS`, at HEAD (`git show HEAD:… | grep -n PLACEHOLDER` → `97:PLACEHOLDER_CHECKS`). No script or workflow in the repo or `~/.claude` fills that token (`rg -l PLACEHOLDER_CHECKS` finds only this doc). It asserts nothing, so it has no verdict, but the section is empty unless the author fills it before merge.

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- none

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:57`): both recorded health-check failures (`index`, `gitfile`) are kinds of the in-place W case; nothing records the in-place docs/ case failing. Say "the in-place W case, which failed …".
- **Claim 7** (`docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:66`): six lines (three pairs), not "three lines"; `live-verify-trailer-scan.bats:283-285` also compares two `ls -lAR` listings (already `--time-style=full-iso`), which the `ls -lR` grep misses.
- **Claim 11** (`docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:83`): `GIT_CONFIG_NOSYSTEM=1` is at `test/hooks/hermetic-git.bash:42`, not `:40`.
- **Claim 24** (commit `d60148b1`): the ls rule omits the six-month window; history-only, already fixed in the comment and doc.

### Unverifiable
- **Claim 1** (`docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:20-49`): the 3-of-150 rate and the clock step are historical probe results; needs the probe logs or a fresh repro loop.
- **Claim 23b** (`test/scripts/board.bats:449-450`): the "13:17" instance matches no recorded output; needs the run that showed it.

Also flagged (no verdict): `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:97` still reads `PLACEHOLDER_CHECKS`.

Hallucination pattern log: not updated (no Incorrect verdicts; the brief allows writing only this report).

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-final-r2-2026-12-10-q429-flake-and-git-config-gaps.md, structured per the code-fact-check skill, with `Commit: 1375ffa9` as its first line.
- Answered: yes — all five requested claim areas checked; mutants M1-M4 and the board cases run on scratch copies of 1375ffa9.
- Out of scope: execution logs kept in the scratchpad, not docs/reviews/execution-logs/, since only this report may be written; hallucination-patterns.md not touched.
- Escalate: the `PLACEHOLDER_CHECKS` line at research doc :97 should be filled (or removed) before merge; the four Mostly-accurate items are doc wording only and change nothing a test proves.
- Decisions I made: built M2/M3 from the commit prose (author's mutant text is not recorded); added M4 (scan ignores the pin) to test whether the system case's pinned half is load-bearing; split the board.bats comment into 23a/23b because the "13:17" instance cannot be checked while the mechanism can.
