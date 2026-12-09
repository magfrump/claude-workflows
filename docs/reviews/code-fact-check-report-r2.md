Commit: 6310aa15

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-q439-hermetic (branch fix/q439-hermetic-git)
**Scope:** `git diff main...HEAD` at 6310aa15 (`test/cc-isolated-functions.bats`, +8 lines), the commit message of 6310aa15, and the enclosing helper `test/hooks/hermetic-git.bash`
**Checked:** 2026-12-09
**Total claims checked:** 12
**Summary:** 8 verified, 1 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Two entries bear on this pass: the `GIT_CONFIG_COUNT` entry (a claim made about a lib function without reading its caller's `unset $(git rev-parse --local-env-vars)`), and the three test-tally entries ("All 85 tests", "mode1-equiv 33", "fast suite 2481"), whose guard is to quote each run's own `1..N` plan line. Every count below is the plan line and `^not ok` count of a single-suite run log, and the unset list was printed by running it. No claim here matches a logged pattern.

Execution environment for every executed claim: container git 2.39.5, Bats 1.8.2, no `~/.gitconfig` and no `/etc/gitconfig` (`git config --global --list` and `--system --list` both answer "unable to read config file"). Trees were extracted by `git archive` into `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/trees/{main,head,nounset,emptyhooks}`; `nounset` is HEAD with only the `  unset GIT_TEMPLATE_DIR` line removed (the diff of the two files is that one line). The hostile global config is `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/hostile/gitconfig`: `core.hooksPath` naming an empty directory and `init.templateDir` naming a directory whose `hooks/post-checkout` is an executable `exit 0` script. Raw output stays in `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/logs/` (each `.out` has a `.meta` with start time, cwd, command and exit code), not under `docs/reviews/execution-logs/`, because the brief allows editing this report only.

---

## Claim 1a: "its ~/.gitconfig sets core.hooksPath, so the hooks a test plants in a bare repo never run"

**Location:** commit 6310aa15 message, paragraph 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that a global `core.hooksPath` keeps a bare repository's own `hooks/post-receive` from running on a push (git 2.39.5 here, and the host's own probe on 2.55.0), that the owner's host sets one in `~/.gitconfig`, and that this mechanism alone fails exactly the three push tests (relremote, A14, R3) on main; does not establish that it explains the other three of the six (it does not; see Claim 1b).

Direct probe (`gitprobe.sh` P1): a bare repo with a `post-receive` that touches a marker, pushed to from a fresh repo, once with the hostile global config and once with `GIT_CONFIG_GLOBAL=/dev/null`. Output, quoted from `gitprobe.out`:

```
hostile: hook did NOT run
clean: hook RAN
```

Host evidence, quoted from `/workspace/.bats/q439b.out:5-11`:

```
== git config that could block a push into a bare repo
file:/home/magfrump/.gitconfig	/home/magfrump/.config/git/hooks
...
push rc=0
hook did NOT run
```

Mechanism split on main (`split.sh`, exit-scan tests only, `-f 'exit scan'`, plan `1..89`): with a global config holding only `core.hooksPath`, the failures are exactly

```
not ok 69 exit scan relremote: an embedded repo's relative local remote resolves in that repo
not ok 86 exit scan A14: a relative remote URL, name and legacy URL are walked in a linked worktree present at launch
not ok 87 exit scan R3: an embedded repo made with --separate-git-dir resolves a relative remote and hooksPath in its working tree
```

Each of these three asserts a marker written by a hook in a bare repo after a push, e.g. `test/cc-isolated-functions.bats:2781-2782`:

```bash
  git -C "$SCAN_WS/sub" push -q origin HEAD:refs/heads/m 2>/dev/null
  [ -e "$TEST_TMPDIR/ran/hook-post-receive" ]
```

(and `:3210-3213`, `:3245-3247` for A14 and R3). On the host, A14 stopped one step earlier, at a push line itself (`` `git -C "$STD_WT" push -q old HEAD:refs/heads/m 2>/dev/null' failed ``, `/workspace/.bats/q439b.out:111`), next to a git-lfs message (`q439b.out:156`); its host hooks path is `~/.config/git/hooks`, not an empty dir, so what made that push exit non-zero on the host is not established here.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/gitprobe.sh`, `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/gitprobe.out` (run 2026-12-09T06:32:10Z, cwd `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2`, `timeout 60 bash gitprobe.sh`, exit 0); `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/logs/split-hookspath.out` and `.meta` (2026-12-09T06:43:12Z, `timeout 900 bats --print-output-on-failure -f 'exit scan' trees/main/test/cc-isolated-functions.bats` with `GIT_CONFIG_GLOBAL=split/hookspath.gitconfig`; the `.meta` rc field reads 0 because my script expanded `$?` after a command substitution, so read the TAP `not ok` lines, not that field); `/workspace/.bats/q439b.out:5-11`; `test/cc-isolated-functions.bats:2755-2783`, `:3185-3214`, `:3216-3248`

---

## Claim 1b: "(by the failures' "~ hook post-checkout") its init.templateDir carries a post-checkout hook into every new repository"

**Location:** commit 6310aa15 message, paragraph 1 (and the Notes line "the host's templateDir is inferred from the failure output, not read")
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the git mechanism (a template dir's `hooks/post-checkout` is copied into every `git init`, bare or not, and replaces the stock samples) and that this mechanism alone fails exactly the other three of the six tests on main; does not establish that the owner's host actually has an `init.templateDir`, which nobody has read (the commit's own Notes say so), so the host-side half stays Unverifiable.

The mechanism is right. `gitprobe.sh` P2, with the hostile global config, `git init` and `git init --bare` each produce a hooks dir holding only the template's hook (quoted from `gitprobe.out`):

```
== P2: init.templateDir copies hooks into a new repo (and replaces stock samples)
post-checkout
post-checkout
```

Mechanism split on main (`split.sh`, global config holding only `init.templateDir`, plan `1..89`): the failures are exactly

```
not ok 26 exit scan (c): a submodule git dir's config, hooks and attributes are named, and not run
not ok 46 exit scan P6: a nested worktree whose common dir is a bare repo in the checkout
not ok 56 exit scan Q-096: under a UTF-8 locale a name ending mid-character does not hide the next entry
```

which are the three host failures that print `~ hook .../post-checkout` where the test wants `+ hook` (`/workspace/.bats/q439b.out:17,26`, `:46,56`, `:80,88`), e.g.

```
#   `[[ "$output" == *"+ hook $m/hooks/post-checkout "* ]]' failed
...
#     ~ hook /tmp/tmp.sk4ZJYg96C/proj/.git/modules/sub/hooks/post-checkout  file 755 ae748d5f5ebb26d1
```

The host output is also consistent with a template in a second way: the bare repos A14 and R3 create after the baseline snapshot each show `+ hook .../hooks/post-checkout  file 755 4f1aa3e7ff690346`, the same hash in four repos (`q439b.out:126,133,140,216`), while relremote's bare repos, created before its snapshot (`test/cc-isolated-functions.bats:2758-2765`), show no post-checkout line (`/workspace/.bats/q439-exitscan.out:11-13`). The inference is well founded, but the host's config was not read: the host probe printed only `core.hooksPath` (`q439b.out:5-6`). The commit's Notes line states this plainly, so a reader is not misled; the verdict records only that the host fact is unconfirmed.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/gitprobe.out` (as Claim 1a); `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/logs/split-tpl.out` and `.meta` (2026-12-09T06:43:12Z, same command as Claim 1a with `GIT_CONFIG_GLOBAL=split/tpl.gitconfig`; rc field unreliable as noted there); `/workspace/.bats/q439b.out:5-6,15-27,44-56,78-91,121-141,202-217`; `/workspace/.bats/q439-exitscan.out:3-13`; `test/cc-isolated-functions.bats:2755-2765`

---

## Claim 2: "setup() now calls pin_hermetic_git (test/hooks/hermetic-git.bash), the repo's existing helper"

**Location:** commit 6310aa15 message, paragraph 1; `test/cc-isolated-functions.bats:17,20`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the helper exists on main unchanged by this diff and that setup() calls it first; does not establish that the helper's header ("Load it from a suite in test/hooks/ ... An empty one replaces the caller's and the system's") describes this caller, which loads it from `test/` and then undoes its template pin (see Claim 7).

`test/cc-isolated-functions.bats:17-20`:

```bash
load hooks/hermetic-git

setup() {
  pin_hermetic_git
```

The helper is on main (`git show main:test/hooks/hermetic-git.bash` prints it; last touched by 974fb263) and already loaded from outside `test/hooks/` by `test/pr-prep-size-gate.bats:9` (`load hooks/hermetic-git`) and `test/skills/review-fix-discipline.bats:17` (`load ../hooks/hermetic-git`). The diff stat shows only `test/cc-isolated-functions.bats` changed.

**Evidence:** `test/cc-isolated-functions.bats:17-20`, `test/hooks/hermetic-git.bash:99-106`, `test/pr-prep-size-gate.bats:9`, `test/skills/review-fix-discipline.bats:17`

---

## Claim 3: "but keeps git's stock templates, which these tests expect (.git/hooks and its *.sample hooks): an empty template dir broke 8 of them"

**Location:** commit 6310aa15 message, paragraph 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count (8) and that the cause is the empty template dir `pin_hermetic_git` exports, with or without the hostile config; the "*.sample hooks" part of the parenthesis is checked separately in Claims 9a and 9b, and this verdict does not establish that any test needs the sample files themselves rather than the `.git/hooks` directory.

With HEAD minus the one `unset GIT_TEMPLATE_DIR` line (`trees/nounset`), the whole file gives plan `1..208`, `ok=200 notok=8`, identically with no global config and with the hostile one. The eight, quoted from `logs/nounset-clean.out`:

```
not ok 116 exit scan: a *.sample hook is ignored (git never runs one)
not ok 145 exit scan (d): an unlistable hooks dir at launch refuses the baseline, not an empty one
not ok 147 exit scan (d): a hook that is a symlink is recorded with its target, whose change is a finding
not ok 152 exit scan (f): an unreadable hook with control bytes in its name is reported through '?'
not ok 153 exit scan (f): a launch whose baseline fails prints the container-chosen name through '?'
not ok 157 exit scan N13: a newline in an unreadable hook's name cannot forge a line in the warning
not ok 180 a launch whose session plants a hook exits 3 and names it
not ok 188 exit scan size cap: a huge (sparse) planted hook fails the scan fast as unsafe, unhashed
```

Their first failing lines are writes into, or a chmod of, a `.git/hooks` that does not exist, e.g. `` `chmod 0311 "$SCAN_WS/.git/hooks"' failed `` and `` `ln -s ../../tools/real-hook "$SCAN_WS/.git/hooks/pre-push"' failed ``. The probe confirms an empty template leaves no hooks dir at all (`gitprobe.out`, P3: `pin only: hooks dir: ls: cannot access 't2/.git/hooks': No such file or directory`). Note: the commit says "8 of them", and "them" reads as "these tests" (the file); seven of the eight are exit-scan tests and #180 is a launch test, which is consistent with that reading.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/logs/nounset-clean.out` and `.meta` (start 2026-12-09T06:30:09Z, end 06:36:55Z, cwd `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2`, `timeout 1500 bats --print-output-on-failure trees/nounset/test/cc-isolated-functions.bats`, `GIT_CONFIG_GLOBAL` unset, rc=1); `logs/nounset-hostile.out` and `.meta` (same, hostile config, end 06:36:56Z, rc=1); `gitprobe.out`; `test/hooks/hermetic-git.bash:100-105`

---

## Claim 4: "Reproduced here with a GIT_CONFIG_GLOBAL naming a core.hooksPath and a templateDir holding a post-checkout hook: all six fail on main"

**Location:** commit 6310aa15 message, paragraph 2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that main, under that config, fails exactly the six tests the host's Q-429 run failed, and no other exit-scan test; does not establish behavior under git 2.55 (the host's version) or that main fails nothing outside the exit-scan filter under this config (the main/hostile run was filtered to `exit scan`; main without the config passes the whole file, Claim 5).

My own replicate, not the author's log: main, hostile config, `-f 'exit scan'`, plan `1..89`, `ok=83 notok=6`:

```
not ok 26 exit scan (c): a submodule git dir's config, hooks and attributes are named, and not run
not ok 46 exit scan P6: a nested worktree whose common dir is a bare repo in the checkout
not ok 56 exit scan Q-096: under a UTF-8 locale a name ending mid-character does not hide the next entry
not ok 69 exit scan relremote: an embedded repo's relative local remote resolves in that repo
not ok 86 exit scan A14: a relative remote URL, name and legacy URL are walked in a linked worktree present at launch
not ok 87 exit scan R3: an embedded repo made with --separate-git-dir resolves a relative remote and hooksPath in its working tree
```

These are the six named in the host's run, quoted from `/workspace/.bats/q429-failing.out:189,211,224,242,284,333` (`not ok 178 exit scan (c)...`, `198 ... P6`, `208 ... Q-096: under a UTF-8 locale a name ending mid-character`, `224 ... relremote`, `242 ... A14`, `243 ... R3`). The author's own log (`/home/node/.claude/jobs/34c110b8/tmp/q439h/before-hostile.out`) agrees: `1..6`, six `not ok`, with its `-f` narrowed to the six.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/logs/main-hostile-exitscan.out` and `.meta` (start 2026-12-09T06:30:09Z, end 06:36:17Z, cwd `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2`, `timeout 1500 bats --print-output-on-failure -f 'exit scan' trees/main/test/cc-isolated-functions.bats`, hostile `GIT_CONFIG_GLOBAL`, rc=1); `/workspace/.bats/q429-failing.out:189-334`; `/home/node/.claude/jobs/34c110b8/tmp/q439h/before-hostile.out`

---

## Claim 5: "With the fix, the whole file passes, 1..208 with 0 not ok, with that config and without it"

**Location:** commit 6310aa15 message, paragraph 2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the whole file at 6310aa15 on git 2.39.5, with the hostile config and with no global or system config, plus main's baseline (also 1..208, all ok, without the config); does not establish the result on the owner's host (git 2.55.0, under `scripts/confine-tests.sh`), which is what Q-439 is about, nor "without it" on a runner whose own global config is not empty (this container has none).

Plan lines and counts, quoted from the logs:

```
head-hostile:  1..208  ok=208 notok=0  rc=0
head-clean:    1..208  ok=208 notok=0  rc=0
main-clean:    1..208  ok=208 notok=0  rc=0
```

`bats --count` gives 208 for both the main and HEAD versions of the file, so the fix adds no test and drops none.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/logs/head-hostile.out` and `.meta` (start 2026-12-09T06:30:09Z, end 06:37:03Z, `timeout 1500 bats --print-output-on-failure trees/head/test/cc-isolated-functions.bats`, hostile config, rc=0); `logs/head-clean.out` and `.meta` (same window, `GIT_CONFIG_GLOBAL` unset, rc=0); `logs/main-clean.out` and `.meta` (end 06:37:00Z, rc=0); all cwd `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2`

---

## Claim 6: "hermeticity-lint passes"

**Location:** commit 6310aa15 message, paragraph 2
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only that the author's captured log shows a pass; I did not re-run the lint (this pass's brief was the git and test claims), so this does not establish the lint result at 6310aa15 independently.

The author's log `/home/node/.claude/jobs/34c110b8/tmp/q439h/lint.out` reads `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.` The diff adds no `claude`, `curl`, `gh` or `wget` call (paraphrased — no quote available because the claim covers absence: the +8 lines are two comments, a `load`, a function call, two comments and an `unset`), so a pass is expected. Execution required to verify; not run in this pass.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q439h/lint.out`; `test/cc-isolated-functions.bats:15-23`

---

## Claim 7: "Tests that set their own GIT_CONFIG_GLOBAL still do, after setup."

**Location:** commit 6310aa15 message, Notes
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that every in-file `export GIT_CONFIG_GLOBAL=` sits in a test body (which bats runs after setup) and that those tests pass at HEAD; does not establish that they read nothing else setup now pins (`GIT_CONFIG_NOSYSTEM=1`, `XDG_CONFIG_HOME`), though the full-file pass shows none of them depends on it here.

The file sets its own global config at `test/cc-isolated-functions.bats:2151`, `:2279`, `:2299`, `:2304`, `:2423`, `:2440`, `:2567`, `:2718`, `:2733`, `:2745`, `:2892`, `:3272`, each of the form

```bash
  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"
```

all inside `@test` bodies (the only `setup()` is `:19-56`). They run after `pin_hermetic_git` exported `GIT_CONFIG_GLOBAL=/dev/null` (`test/hooks/hermetic-git.bash:104`), so the later export wins. Those tests are in the passing 1..208 runs of Claim 5.

**Evidence:** `test/cc-isolated-functions.bats:19-56`, the twelve lines above; `test/hooks/hermetic-git.bash:104`; `logs/head-hostile.out`, `logs/head-clean.out` (provenance in Claim 5)

---

## Claim 8: "# The exit-scan tests plant hooks and expect git to run them; a runner's global core.hooksPath or init.templateDir with hooks in it changes both (Q-439)."

**Location:** `test/cc-isolated-functions.bats:15-16`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which of the two settings breaks which expectation, from the split runs on main; does not establish that no other global setting breaks these tests (the helper pins several more, each untested here).

Read as "between them, the two settings change both what is planted and whether git runs it", the comment is right; read as "each setting changes both", it is not. The split runs (Claims 1a, 1b) show the settings break different expectations: `core.hooksPath` alone fails only the three tests that assert a hook ran after a push (relremote, A14, R3), and `init.templateDir` alone fails only the three that assert the scan names a planted hook as new (`+ hook`), because the template put a hook there before the baseline, so the scan reports `~ hook` ((c), P6, Q-096). The first clause names only the "expect git to run them" expectation, so a reader is not told that half of the six fail on what the scan prints, not on git running anything. Precise version: "The exit-scan tests plant hooks, expect the scan to name them as new, and expect git to run them; a runner's global core.hooksPath stops git running them, and an init.templateDir with hooks in it puts a hook there before the test does (Q-439)."

`test/cc-isolated-functions.bats:15-16` as written:

```bash
# The exit-scan tests plant hooks and expect git to run them; a runner's global
# core.hooksPath or init.templateDir with hooks in it changes both (Q-439).
```

**Evidence:** `test/cc-isolated-functions.bats:15-16`; `logs/split-hookspath.out`, `logs/split-tpl.out` (provenance in Claims 1a, 1b); `/workspace/.bats/q439b.out:17,26,46,56,80,88`

---

## Claim 9a: "# Keep git's stock templates: these tests expect .git/hooks"

**Location:** `test/cc-isolated-functions.bats:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the file's tests need a `.git/hooks` directory in each new repository (8 fail without one, 0 with an empty one); does not establish which template contents they need beyond the directory (Claim 9b).

Without a hooks dir (the helper's empty template), eight tests fail (Claim 3). With a template holding only an empty `hooks/` directory, the whole file passes. The variant replaces line 23 with

```bash
  mkdir -p "$BATS_TEST_TMPDIR/tpl-eh/hooks"; export GIT_TEMPLATE_DIR="$BATS_TEST_TMPDIR/tpl-eh"
```

A sanity probe in the same script printed `hooks dir exists: yes; entries: 0` for a `git init` with that template. The run's plan line is `1..208`, with `notok=0` and rc=0.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/emptyhooks.sh`; `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/logs/emptyhooks-clean.out` and `.meta` (start 2026-12-09T06:45:40Z, end 06:47:38Z, cwd `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2`, `timeout 1500 bats --print-output-on-failure trees/emptyhooks/test/cc-isolated-functions.bats`, `GIT_CONFIG_GLOBAL` unset, rc=0); `logs/nounset-clean.out` (Claim 3)

---

## Claim 9b: "these tests expect ... its *.sample hooks" (also the commit message's "(.git/hooks and its *.sample hooks)")

**Location:** `test/cc-isolated-functions.bats:21-22`; commit 6310aa15 message, paragraph 1
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the claim that the file's tests depend on the stock `*.sample` files, refuted by a full-file run with none present; does not establish that keeping the stock templates is wrong (it works, Claim 5), nor that no other suite depends on the sample files.

No test in the file needs the sample files. The emptyhooks variant (Claim 9a) creates every repository with an empty `.git/hooks` and no `*.sample` file, and the file still passes at `1..208` with 0 not ok. The one test whose name mentions samples, `exit scan: a *.sample hook is ignored (git never runs one)`, plants its own sample (`test/cc-isolated-functions.bats:1676-1682`):

```bash
@test "exit scan: a *.sample hook is ignored (git never runs one)" {
  scan_repo
  local before; before="$(git_exec_snapshot "$SCAN_WS")"
  plant_hook "$SCAN_WS/.git/hooks" pre-push.sample
  run git_exit_scan "$SCAN_WS" "$before"
  [ "$status" -eq 0 ]
}
```

Without a template it failed because `.git/hooks` was missing at the baseline, not because a stock sample was. The rest of the fix still holds: `unset GIT_TEMPLATE_DIR` works, and the stock templates also give the directory. A reader who acts on the comment, for example by keeping the samples for these tests, or by ruling out an empty-`hooks/` template as unsafe here, is misled about what the tests depend on. Precise version: "these tests expect a .git/hooks directory in every new repository".

**Evidence:** `test/cc-isolated-functions.bats:21-22`, `:1676-1682`; `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/logs/emptyhooks-clean.out` and `.meta` (provenance in Claim 9a)

---

## Claim 10: "# The runner's init.templateDir is already gone with its global config." / `unset GIT_TEMPLATE_DIR` restores git's stock templates under GIT_CONFIG_GLOBAL=/dev/null and GIT_CONFIG_NOSYSTEM=1

**Location:** `test/cc-isolated-functions.bats:22-23`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three places a runner's template dir can come from on git 2.39.5 (global config, a runner-exported `GIT_TEMPLATE_DIR`, and `-c`-style `GIT_CONFIG_PARAMETERS`), each with `pin_hermetic_git` then `unset GIT_TEMPLATE_DIR`, and that the result is git's compiled-in stock templates; does not establish the compiled-in default on the host's git 2.55.0 (a distro git ships `/usr/share/git-core/templates`, but the host's was not read), nor a template dir set in a repository's local config (irrelevant to `git init` of a new path, which reads no local config).

The comment is right about its own mechanism: the template dir in the runner's global config is gone because `pin_hermetic_git` sets

```bash
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1
  export XDG_CONFIG_HOME="$empty" GIT_TEMPLATE_DIR="$empty"
```

(`test/hooks/hermetic-git.bash:104-105`), and `unset $(git rev-parse --local-env-vars)` (`:103`) removes `GIT_CONFIG_PARAMETERS` and `GIT_CONFIG_COUNT` (printed list on 2.39.5: `GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_CONFIG GIT_CONFIG_PARAMETERS GIT_CONFIG_COUNT ...`). Then, quoted from `gitprobe.out` (hostile global config exported before the pin):

```
after pin: GIT_CONFIG_GLOBAL=/dev/null NOSYSTEM=1 TEMPLATE=.../gp/btt/hermetic-git-empty
pin only: hooks dir: ls: cannot access 't2/.git/hooks': No such file or directory
pin+unset: hooks dir: applypatch-msg.sample commit-msg.sample fsmonitor-watchman.sample post-update.sample pre-applypatch.sample pre-commit.sample pre-merge-commit.sample pre-push.sample pre-rebase.sample pre-receive.sample prepare-commit-msg.sample push-to-checkout.sample update.sample
t3 hooks == stock templates
init.templateDir lookup rc=1
== P4: a runner-exported GIT_TEMPLATE_DIR before setup
runner env template, pin+unset: applypatch-msg.sample commit-msg.sample fsmonitor-watchman.sample post-update.sa
== P5: GIT_CONFIG_PARAMETERS carrying init.templateDir
before pin: post-checkout
after pin+unset: applypatch-msg.sample commit-msg.sample fsmonitor-watchman.sample post-update.sa
```

`t3 hooks == stock templates` is a `diff` of the new repo's hooks list against `/usr/share/git-core/templates/hooks`, so `unset GIT_TEMPLATE_DIR` restores exactly the stock set. The comment says only "global config"; a runner-exported `GIT_TEMPLATE_DIR` or a `-c` template is also gone (P4, P5), so the comment understates rather than overstates.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/gitprobe.sh` P3-P5, `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/gitprobe.out` (2026-12-09T06:32:10Z, cwd `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2`, `timeout 60 bash gitprobe.sh`, exit 0; the probe sources `trees/head/test/hooks/hermetic-git.bash`); `test/hooks/hermetic-git.bash:99-106`; `test/cc-isolated-functions.bats:20-23`


---

## Claims Requiring Attention

### Incorrect
- **Claim 9b** (`test/cc-isolated-functions.bats:21-22`, and the commit message's parenthesis): no test needs the stock `*.sample` files; a template with an empty `hooks/` passes all 208. Say the tests need a `.git/hooks` directory.

### Stale
(none)

### Mostly Accurate
- **Claim 8** (`test/cc-isolated-functions.bats:15-16`): "expect git to run them ... changes both" hides that templateDir breaks the scan's `+ hook` expectation, not hook running; name both expectations and which setting breaks which.

### Unverifiable
- **Claim 1b** (commit message, paragraph 1): the host's `init.templateDir` is inferred, not read; run `git config --show-origin --get-all init.templateDir` on the host to confirm.
- **Claim 6** (commit message, paragraph 2): hermeticity-lint was not re-run in this pass; run `scripts/hermeticity-lint --root .` at 6310aa15.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-q439-hermetic/docs/reviews/code-fact-check-report-r2.md, structured per the code-fact-check skill, with `Commit: 6310aa15` as its first line. Overwrite any older file at that path.
- Answered: yes. Every claim the brief named was executed: the two git mechanisms, the 8-test count, all six failing on main, 1..208 with 0 not ok both with and without the hostile config, the two new comments, and the `unset GIT_TEMPLATE_DIR` question. I also split the six failures by setting, which the commit message does not do, and ran one more variant (an empty `hooks/` template) that refuted the comment's "*.sample hooks".
- Out of scope: anything on the host's git 2.55.0, and re-running hermeticity-lint. Execution logs stay in `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r2/logs/`, not `docs/reviews/execution-logs/`, because I may edit only this report.
- Escalate: confirm on the host that the file passes under `scripts/confine-tests.sh` at 6310aa15, and read the host's `init.templateDir` (Claim 1b). The prior override's trigger (shared context, override-log line 345) also asks for a test in `test/scripts/fixture-git-env.bats`; this diff adds none, which is the reviewers' call, not a fact-check finding.
- Decisions I made: I split the commit's first paragraph into Claims 1a and 1b because their verdicts differ (the host's hooksPath was read, its templateDir was not). I verdicted the "*.sample hooks" part of the comment and the commit message (Claim 9b) apart from the `.git/hooks` part (Claim 9a) and the 8-test count (Claim 3), because an extra run with an empty-`hooks/` template refuted that one part only. I ordered the commit-message claims first, then the file's claims by line.
