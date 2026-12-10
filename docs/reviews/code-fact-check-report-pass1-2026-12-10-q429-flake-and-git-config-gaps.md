Commit: d60148b1

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-10-q429-flake-and-git-config-gaps, branch test/q429-flake-git-config-gaps)
**Scope:** `git diff f54fe7db..d60148b1 -- test/` (test/cc-isolated-functions.bats, test/hooks/hermetic-git.bats, test/scripts/board.bats) plus commit messages c1bedf38 and d60148b1
**Checked:** 2026-12-10
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 21
**Summary:** 16 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Execution note: every executed verdict ran in a scratch copy of the tree at d60148b1 (`git archive d60148b1 | tar -x` into `$S/repo`, where `$S` = `/tmp/claude-1000/s/324121258647/scratchpad/2026-12-10-q429-flake-and-git-config-gaps/review1/fc`), never in the worktree. Mutants were applied with `sed -i` in that copy, one at a time, and reverted with `git checkout -- .` after each run. Raw output is in `$S/logs/`. No logged hallucination pattern (docs/reviews/hallucination-patterns.md) matches any claim below.

---

## Claim 1: "shim the network tools themselves, so neither depends on setup() doing it: each records that it ran and fails, and the case wants no record."

**Location:** `test/cc-isolated-functions.bats:2163-2165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that both new C4 cases call `net_shims` and `no_net`, that the shims append a record and exit 97, and that setup() stubs none of claude/curl/gh/wget; does not establish that no other network-capable binary is reached (confine-tests.sh is the ground truth for that).

```bash
# test/cc-isolated-functions.bats:2166-2175
net_shims() {
  local b
  mkdir -p "$TEST_TMPDIR/netshim"
  for b in claude curl gh wget; do
    printf '#!/bin/sh\necho "%s $*" >> "%s/network-called"\nexit 97\n' "$b" "$TEST_TMPDIR" > "$TEST_TMPDIR/netshim/$b"
    chmod +x "$TEST_TMPDIR/netshim/$b"
  done
  PATH="$TEST_TMPDIR/netshim:$PATH"
}
no_net() { [ ! -e "$TEST_TMPDIR/network-called" ] || { echo "a network tool ran:"; cat "$TEST_TMPDIR/network-called"; return 1; }; }
```

setup() stubs only `devcontainer`, `pgrep` and `docker` (`test/cc-isolated-functions.bats:56-64`: `printf '#!/usr/bin/env bash\nexit 0\n' > "$TEST_TMPDIR/bin/devcontainer"` … `PATH="$TEST_TMPDIR/bin:$PATH"`), so "does not depend on setup()" is literally true. Both cases open with `net_shims` and close with `no_net` (`:2181`/`:2193`, `:2198`/`:2219`, diff lines).

**Evidence:** `test/cc-isolated-functions.bats:21-65`, `test/cc-isolated-functions.bats:2166-2175`, `test/cc-isolated-functions.bats:2177-2220`

---

## Claim 2: "with it git skips .git/hooks, but a plant there runs again once the setting goes, so the scan must still name it" (and the case name: a global core.hooksPath outside the checkout "does not hide a hook planted in .git/hooks")

**Location:** `test/cc-isolated-functions.bats:2178-2179`
**Type:** Behavioral
**Verification mode:** executed
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that git_exit_scan reports a .git/hooks plant whatever the global hooksPath says (the scan walks `<gitdir>/hooks` unconditionally) and that the case fails against a scan that skips .git/hooks under a global hooksPath; does not establish behaviour for a global hooksPath that resolves inside the checkout (other cases cover that).

The scan walks each git dir's own hooks dir with no condition on any hooksPath:

```bash
# devcontainer-config/cc-exit-scan.sh:875-880 (excerpt ends :880; enclosing _snap_gitdir() continues to :937 — read)
  for f in config config.worktree; do
    _snap_opt config "$real/$f" || return 1
    if [ -f "$real/$f" ]; then _snap_config "$real/$f" || return 1; fi
  done
  _snap_opt attributes "$real/info/attributes" || return 1
  _snap_hooks "$real/hooks" || return 1
```

and a host hooksPath outside the checkout is never walked (`devcontainer-config/cc-exit-scan.sh:629-633`: `if _snap_inside_ws "$t"; then _snap_hooks "$t" || return 1; fi`). Run: `cd $S/repo && timeout 600 bats -f C4 test/cc-isolated-functions.bats test/hooks/hermetic-git.bats` at 2026-12-10T13:31:36-08:00, exit 0, all 3 cases ok. Mutant M2 (in `_snap_gitdir`, `_snap_hooks "$real/hooks"` guarded by `[ -z "$(cd / && git config --global core.hooksPath)" ]`), `bats -f C4 test/cc-isolated-functions.bats` at 13:32:30-08:00, exit 1: this case fails at `:2188` (`[ "$status" -eq 1 ]`), the system case still passes. The "git skips .git/hooks" half is git's documented core.hooksPath behaviour (paraphrased — no quote available because it is git's documented semantics, not repo code).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:870-937`, `devcontainer-config/cc-exit-scan.sh:606-650`, `test/cc-isolated-functions.bats:2177-2194`, `$S/logs/run1-c4.txt`, `$S/logs/m2.txt`

---

## Claim 3: "The scan reads config with a bare `git config --list` from / (cc-exit-scan.sh, _snap_host_config), so system config counts wherever git reads it."

**Location:** `test/cc-isolated-functions.bats:2195-2196`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the top-level `_snap_host_config` call (no `--file`, so no scope flag: system and global both read, from `/`); "bare" holds as "scope-unqualified" only — the call carries `--no-includes --show-origin --null`, and recursive calls for include targets pass `--file`; does not establish behaviour of the embedded-repo calls beyond reading the same scopes.

```bash
# devcontainer-config/cc-exit-scan.sh:606-614 (excerpt ends :614; enclosing _snap_host_config() continues to :650 — read)
_snap_host_config() {
  local gd="$1" lgd="$2" wt="$3" file="${4:-}" depth="${5:-0}" out origin rec key val t cond
  local -a src=()
  [ "$depth" -le 10 ] || return 0   # git's own include depth limit
  [ -z "$file" ] || src=(--file "$file")
  out="$_snap_tmp/host.$depth.${#_snap_seen[@]}.$RANDOM"
  if ! (cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list) > "$out" 2> "$out.err"; then
```

It is called with no file from `git_exec_snapshot` (`devcontainer-config/cc-exit-scan.sh:991`: `_snap_host_config "$_snap_gd" "$_snap_ws/.git" "$_snap_ws" &&`).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:598-650`, `devcontainer-config/cc-exit-scan.sh:954-1010`

---

## Claim 4: "The helper's GIT_CONFIG_NOSYSTEM=1 keeps a runner's system file out."

**Location:** `test/cc-isolated-functions.bats:2196-2197`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the GIT_CONFIG_SYSTEM file (the only system-file mechanism the case uses) under setup()'s pin; does not establish behaviour for /etc/gitconfig on a host where it exists (not testable without root here).

```bash
# test/hooks/hermetic-git.bash:41-43 (excerpt ends :43; enclosing pin_hermetic_git() continues to :45 — read)
  unset $(git rev-parse --local-env-vars)
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1
  export XDG_CONFIG_HOME="$empty" GIT_TEMPLATE_DIR="$empty"
```

setup() calls it first (`test/cc-isolated-functions.bats:22`: `pin_hermetic_git`). Mutant M4 (drop `GIT_CONFIG_NOSYSTEM=1` from the helper), `bats -f C4 test/cc-isolated-functions.bats` at 2026-12-10T13:32:44-08:00, exit 1: the system case fails at `:2203` (`[ -z "$(git -C "$SCAN_WS" config core.hooksPath)" ]`), i.e. without the pin git reads the GIT_CONFIG_SYSTEM file.

**Evidence:** `test/hooks/hermetic-git.bash:37-45`, `test/cc-isolated-functions.bats:21-26`, `$S/logs/m4.txt`

---

## Claim 5: "Pinned: git sees no hooksPath, so the scan does not walk .githooks." (the pinned half of the system case)

**Location:** `test/cc-isolated-functions.bats:2202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the pinned half's exit 0 follows from the system file being kept out, guarded by git's own read at `:2203`; does not establish that the pinned half alone would catch a scan that ignores system config entirely (it would also exit 0 then — the unpinned half, Claim 6, is what catches that).

```bash
# test/cc-isolated-functions.bats:2202-2208 (excerpt ends :2208; enclosing @test continues to :2220 — read)
  # Pinned: git sees no hooksPath, so the scan does not walk .githooks.
  [ -z "$(git -C "$SCAN_WS" config core.hooksPath)" ]
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.githooks" pre-push
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ] || { echo "pinned: $output"; false; }
  rm "$SCAN_WS/.githooks/pre-push"
```

`.githooks` is reached only through a hooksPath value (paraphrased — no quote available because the claim covers absence: no other `_snap_*` walker names `.githooks`; the working-tree `_snap_find` at `cc-exit-scan.sh:996` matches only `-name .git`). So exit 0 here is the "kept out" outcome, and under M4 (Claim 4) the case fails at `:2203` before reaching the scan.

**Evidence:** `test/cc-isolated-functions.bats:2194-2220`, `devcontainer-config/cc-exit-scan.sh:990-997`, `$S/logs/run1-c4.txt`, `$S/logs/m4.txt`

---

## Claim 6: "Unpinned: the system file's relative hooksPath is walked inside the checkout."

**Location:** `test/cc-isolated-functions.bats:2209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a relative hooksPath in the GIT_CONFIG_SYSTEM file, resolved against the working tree; does not establish the git-dir resolution (`$gd`) branch of the same loop, which this case does not plant into.

```bash
# devcontainer-config/cc-exit-scan.sh:628-633 (excerpt ends :633; enclosing _snap_host_config() continues to :650 — read)
      core.hookspath)
        # In the working tree, and in the git dir, where receive hooks run (A16).
        for t in "$wt" "$gd"; do
          t="$(_snap_path "$val" "$t")"
          if _snap_inside_ws "$t"; then _snap_hooks "$t" || return 1; fi
        done ;;
```

The case asserts the scope first (`:2211`: `[ "$(git -C "$SCAN_WS" config --show-scope core.hooksPath)" = "system	.githooks" ]`). Mutant M3 (top-level read becomes `src=(--global)`), `bats -f C4 test/cc-isolated-functions.bats` at 2026-12-10T13:32:35-08:00, exit 1: fails at `:2215` (`[ "$status" -eq 1 ]`), the global case still passes.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:606-650`, `test/cc-isolated-functions.bats:2209-2220`, `$S/logs/m3.txt`

---

## Claim 7: "The hook exits 0, so only its marker can show it ran; the refusing hooks of the cases below would also show as a failed inner case."

**Location:** `test/hooks/hermetic-git.bats:134-135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the new case's hook (writes a marker, no `exit 1`) and the suite's `refusing_hook` (`exit 1`); does not establish which specific later cases use refusing hooks beyond `hostile_git`'s callers.

```bash
# test/hooks/hermetic-git.bats:146 (diff line)
  printf '#!/bin/sh\necho ran >> "%s"\n' "$marker" > "$hk/post-commit"
```

```bash
# test/hooks/hermetic-git.bats:49-53
refusing_hook() {
  mkdir -p "$1"
  printf '%s\n' '#!/bin/sh' 'echo ran >> "$CALLER_HOOK_LOG"' 'exit 1' > "$1/pre-commit"
  chmod +x "$1/pre-commit"
}
```

**Evidence:** `test/hooks/hermetic-git.bats:47-67`, `test/hooks/hermetic-git.bats:132-161`

---

## Claim 8: "Network tools are shimmed to record and fail, as CLAUDE.md asks."

**Location:** `test/hooks/hermetic-git.bats:135-136`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers that claude/curl/gh/wget are shimmed in-case to record and exit 97 and that hermeticity-lint accepts the file; does not establish conformance to CLAUDE.md's literal placement (`setup()`).

The shims record and fail (`test/hooks/hermetic-git.bats:139-143`: `printf '#!/bin/sh\necho "%s $*" >> "%s/network-called"\nexit 97\n'`, at :140). CLAUDE.md, though, asks for the shim in `setup()` (`CLAUDE.md:15`: "Stub `claude`, `curl`, `gh` and `wget` in `setup()` with a PATH shim, or carry `# @network: allowed — <reason>`"); this case shims in its own body and setup() (`test/hooks/hermetic-git.bats:24-29`) does not. `timeout 120 scripts/hermeticity-lint --root .` in `$S/repo` at 2026-12-10T13:32:59-08:00 exited 0. Precise version: "shimmed in this case (CLAUDE.md's rule names setup(); the lint accepts this)".

**Evidence:** `CLAUDE.md:15`, `test/hooks/hermetic-git.bats:24-29`, `test/hooks/hermetic-git.bats:137-144`, `$S/logs/lint.txt`

---

## Claim 9: "The control: unpinned, the owner's hook runs on a fixture's commit."

**Location:** `test/hooks/hermetic-git.bats:148`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers that the control does exercise the owner's global config (the marker is written and asserted); does not hold for "unpinned" in the full sense — only the global-config pin is lifted.

```bash
# test/hooks/hermetic-git.bats:148-152
  # The control: unpinned, the owner's hook runs on a fixture's commit.
  (export GIT_CONFIG_GLOBAL="$T/owner/gitconfig"
   git init -q "$T/ctl" && git -C "$T/ctl" "${id[@]}" commit -q --allow-empty -m x)
  [ "$(cat "$marker" 2>/dev/null)" = ran ] || { echo "control: the owner's global hooksPath hook did not run"; return 1; }
  rm "$marker"
```

setup() has already run `pin_hermetic_git` (`test/hooks/hermetic-git.bats:27`), so GIT_CONFIG_NOSYSTEM, XDG_CONFIG_HOME, GIT_TEMPLATE_DIR and the local-env unset still hold in the control; only GIT_CONFIG_GLOBAL is overridden. The case passed (run at 2026-12-10T13:31:36-08:00, exit 0), so the control's marker assertion held. Precise version: "with the global-config pin overridden".

**Evidence:** `test/hooks/hermetic-git.bats:24-29`, `test/hooks/hermetic-git.bats:148-152`, `test/hooks/hermetic-git.bash:37-45`, `$S/logs/run1-c4.txt`

---

## Claim 10: "Pinned after the owner's setting is in the environment, as a suite's setup() is." (pin_hermetic_git overrides the exported GIT_CONFIG_GLOBAL)

**Location:** `test/hooks/hermetic-git.bats:154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the helper exports GIT_CONFIG_GLOBAL=/dev/null unconditionally, overriding the subshell's export, and that removing that export makes the case fail; does not establish the other pins' contributions (not exercised by this case).

```bash
# test/hooks/hermetic-git.bats:155-158 (excerpt ends :158; enclosing @test continues to :161 — read)
  (export GIT_CONFIG_GLOBAL="$T/owner/gitconfig"
   pin_hermetic_git
   git init -q "$T/fixture" && git -C "$T/fixture" "${id[@]}" commit -q --allow-empty -m x)
  [ "$(git -C "$T/fixture" rev-list --count HEAD)" = 1 ]
```

The helper's `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1` (`test/hooks/hermetic-git.bash:42`) has no condition. Mutant M1 (drop `GIT_CONFIG_GLOBAL=/dev/null`), `bats -f C4 test/hooks/hermetic-git.bats` at 2026-12-10T13:32:29-08:00, exit 1, fails at `:159` ("the owner's global hooksPath hook ran … under the pin").

**Evidence:** `test/hooks/hermetic-git.bash:37-45`, `test/hooks/hermetic-git.bats:154-161`, `$S/logs/m1.txt`

---

## Claim 11: "Epoch times, not ls's default: that prints a time only for an mtime not in the future"

**Location:** `test/scripts/board.bats:447-448`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers GNU coreutils 9.1 ls's default long format for future and past mtimes; does not establish other ls implementations or locales.

Probe (cwd `$S/ls2`, 2026-12-10T13:34:37-08:00, exit 0): files touched `+1 min`, `+2 sec`, `-1 min`, `-7 months` listed by default as `Dec 10  2026 fut`, `Dec 10  2026 fut2`, `Dec 10 13:33 past`, `May 10  2026 old`. So the future half is right (even 2 s ahead prints the year), but the default also prints the year for an mtime more than about six months old, which the comment omits. Precise version: "prints a time only for an mtime within the past six months and not in the future". The omitted half cannot occur in this test (fresh files), so the mechanism the comment relies on holds.

**Evidence:** `test/scripts/board.bats:447-451`, `$S/logs/ls-probe.txt`

---

## Claim 12: "so a clock that steps back (seen under WSL2) turned an unchanged entry's "13:17" into "2026""

**Location:** `test/scripts/board.bats:448-449`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism (a backward wall-clock step makes a just-written mtime "future", which the default format renders as a year) and that this container's clock does step back; does not establish the specific observed "13:17" instance, which is historical.

A 15 s `time.time()` sampling loop (`timeout 20 python3 -I -c …`, cwd `$S`, 2026-12-10T13:33:38-08:00, exit 0) saw `backward steps: 1 max: 0.5354390144348145`. Combined with Claim 11's probe (a +2 s mtime prints `2026`), an entry written just before a step-back lists as `HH:MM` before and as the year after once it is in the future relative to a later `ls` — paraphrased — no quote available because the claim is about the interaction of the system clock with coreutils, not a code snippet. Confidence Medium: the step direction/size varies run to run.

**Evidence:** `test/scripts/board.bats:447-453`, `$S/logs/clock.txt`, `$S/logs/ls-probe.txt`

---

## Claim 13: "and it hides a write within the minute"

**Location:** `test/scripts/board.bats:449-450`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers mtime resolution of the two formats (minutes vs nanoseconds); does not establish that every write changes another listed field (size can still differ in the old format).

The probe shows default recent entries as `Dec 10 13:33 past` (minute resolution) and `--time-style=+%s.%N` as `1796938417.992507485 past` (`$S/logs/ls-probe.txt`), so a same-size rewrite within the minute was invisible to the old listing and visible to the new one.

**Evidence:** `test/scripts/board.bats:451-453`, `$S/logs/ls-probe.txt`

---

## Claim 14: "The three listings in this file share this style."

**Location:** `test/scripts/board.bats:450`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every `ls -l` in board.bats: exactly three before/after listing pairs (six calls), all with `--time-style=+%s.%N`; does not establish other suites' listings.

`rg -n 'ls -l' test/scripts/board.bats` returns six lines only: `:451`, `:453`, `:595`, `:598`, `:620`, `:622`, each `ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out"` (e.g. `test/scripts/board.bats:620`: `ls -lR --time-style=+%s.%N "$BATS_TEST_TMPDIR/out" > "$BATS_TEST_TMPDIR/out.before"`). "Three listings" means three comparisons. The symlink-filtered run (`bats -f symlink test/scripts/board.bats`, `$S/repo`, 2026-12-10T13:31:42-08:00, exit 0, 6 ok) covers all three.

**Evidence:** `test/scripts/board.bats:451-453`, `test/scripts/board.bats:595-598`, `test/scripts/board.bats:620-622`, `$S/logs/run2-board.txt`

---

## Claim 15: "GNU ls prints "Mon DD HH:MM" only for an mtime that is not in the future, else "Mon DD  YYYY"" … "--time-style=+%s.%N … which is clock-independent"

**Location:** commit d60148b1 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers coreutils 9.1 default and `+%s.%N` formats; does not establish other ls versions.

Same omission as Claim 11: an mtime older than about six months also prints `Mon DD  YYYY` (`May 10  2026 old` in `$S/logs/ls-probe.txt`). The clock-independence half is right: `+%s.%N` has no newline, so one format applies to every mtime, and the probe shows epoch.ns for future, recent and old files alike.

**Evidence:** `$S/logs/ls-probe.txt`

---

## Claim 16: "a probe's `date` went 13:22:01.002 -> 13:22:00.773 … (3 of 150 alone; full-time listings identical)"

**Location:** commit d60148b1 message
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that backward steps of this size occur here (one 0.54 s step in 15 s); does not establish the author's specific timestamps or the 3/150 failure rate, which are records of a past run.

Consistent with `$S/logs/clock.txt` (`backward steps: 1 max: 0.5354390144348145`), but the 150-run tally and the specific `date` pair are not reproducible (paraphrased — no quote available because the claim is a measurement of a past run with no captured log in the diff). Would need the author's run logs.

**Evidence:** `$S/logs/clock.txt`

---

## Claim 17: "the prior art in approval-reask-scan.bats" (uses `--time-style=+%s.%N`)

**Location:** commit d60148b1 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the time-style flag; does not establish identical usage (prior art is `ls -ld` per path, not `ls -lR`).

```bash
# test/scripts/approval-reask-scan.bats:312
    snap() { (cd "$P" && find .git -print0 | LC_ALL=C sort -z | xargs -0 ls -ld --time-style=+%s.%N -- && find .git -type f -print0 | LC_ALL=C sort -z | xargs -0 cksum); }
```

**Evidence:** `test/scripts/approval-reask-scan.bats:312`

---

## Claim 18: "test-only; scripts/board.sh unchanged."

**Location:** commit d60148b1 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the whole branch diff f54fe7db..d60148b1; does not establish anything about uncommitted state.

`git diff --name-only f54fe7db..d60148b1` lists only `test/cc-isolated-functions.bats`, `test/hooks/hermetic-git.bats`, `test/scripts/board.bats` (paraphrased — no quote available because the claim covers absence of changes to scripts/board.sh).

**Evidence:** `test/scripts/board.bats:447-453`

---

## Claim 19: "hermetic-git.bats: … runs on an unpinned commit (control) and not on one made after pin_hermetic_git. Fails against a helper that drops GIT_CONFIG_GLOBAL=/dev/null."

**Location:** commit c1bedf38 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the named mutant (M1); "unpinned" carries Claim 9's imprecision; does not establish other helper mutants.

Unmutated run passed (2026-12-10T13:31:36-08:00, exit 0); M1 run failed at `test/hooks/hermetic-git.bats:159` (2026-12-10T13:32:29-08:00, exit 1): `` `[ ! -e "$marker" ] || { echo "the owner's global hooksPath hook ran …"; return 1; }' failed ``.

**Evidence:** `test/hooks/hermetic-git.bats:132-161`, `test/hooks/hermetic-git.bash:42`, `$S/logs/run1-c4.txt`, `$S/logs/m1.txt`

---

## Claim 20: "fails against a scan that skips .git/hooks when a global hooksPath is set" … "kept out while it is set (fails against a scan reading --global only)"

**Location:** commit c1bedf38 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers mutants M2 and M3 as I constructed them from the message's description; does not establish the author's exact mutant text.

M2 → global case `not ok` at `test/cc-isolated-functions.bats:2188`; M3 → system case `not ok` at `:2215`; each run left the other C4 case ok (`$S/logs/m2.txt`, `$S/logs/m3.txt`; commands `timeout 600 bats -f C4 test/cc-isolated-functions.bats`, cwd `$S/repo`, exit 1 both, 13:32:30 and 13:32:35 -08:00).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:610`, `devcontainer-config/cc-exit-scan.sh:880`, `$S/logs/m2.txt`, `$S/logs/m3.txt`

---

## Claim 21: "Each new case shims claude, curl, gh and wget."

**Location:** commit c1bedf38 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three new cases; does not establish binaries beyond those four.

`test/hooks/hermetic-git.bats:139`: `for b in claude curl gh wget; do`; the two scan cases call `net_shims` (Claim 1), whose loop is `for b in claude curl gh wget; do` (`test/cc-isolated-functions.bats:2169`).

**Evidence:** `test/hooks/hermetic-git.bats:137-144`, `test/cc-isolated-functions.bats:2166-2175`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 8** (`test/hooks/hermetic-git.bats:135-136`): "as CLAUDE.md asks" — CLAUDE.md:15 names `setup()`; this case shims in its own body (lint passes). Tighten to say the shim is per-case.
- **Claim 9** (`test/hooks/hermetic-git.bats:148`): "unpinned" — setup()'s pin still holds except GIT_CONFIG_GLOBAL; say "with the global-config pin overridden".
- **Claim 11** (`test/scripts/board.bats:447-448`): ls's default also prints the year for mtimes older than ~six months; "not in the future" is half the rule.
- **Claim 15** (commit d60148b1): same six-month omission in the commit message.

### Unverifiable
- **Claim 16** (commit d60148b1): the 3/150 flake rate and the specific `date` pair need the author's run logs; the backward-step mechanism itself was reproduced.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-pass1-2026-12-10-q429-flake-and-git-config-gaps.md, structured per the code-fact-check skill, with `Commit: d60148b1` as its first line and `**Replication:** k=1 (loop pass, decision 031)` in the header.
- Answered: yes — all six requested claim areas checked; mutants M1-M4 run in a scratch copy.
- Out of scope: hallucination-patterns.md not updated (no Incorrect verdicts; the brief also forbids modifying other files); execution logs kept in the scratchpad, not docs/reviews/execution-logs/, since only this report may be written.
- Escalate: nothing (all four Mostly-accurate items are comment wording; none affects what a test proves).
- Decisions I made: built mutants M2/M3 from the commit message's prose, since the author's mutant text is not recorded; added M4 (helper drops GIT_CONFIG_NOSYSTEM=1) to answer whether the pinned half of the system case is load-bearing.
