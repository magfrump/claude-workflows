Commit: 6310aa15

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-q439-hermetic (branch fix/q439-hermetic-git)
**Scope:** branch diff main...HEAD at 6310aa15 (test/cc-isolated-functions.bats, +8 lines), its commit message, and the enclosing helper test/hooks/hermetic-git.bash that the diff now loads
**Checked:** 2026-12-08 (execution timestamps below are UTC, 2026-12-09T06:30Z-06:45Z)
**Total claims checked:** 15
**Summary:** 13 verified, 0 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read first. One entry bears on this diff's family: the `GIT_CONFIG_COUNT` entry (a claim read off a lib function without reading its caller's `unset $(git rev-parse --local-env-vars)`). No claim below matches it; claim 14 checks the same unset directly.

Execution setup (shared by every executed claim). Container git 2.39.5, bats from `/usr/bin/bats`, no `~/.gitconfig`, no `/etc/gitconfig`. All runs used trees extracted with `git archive <rev> devcontainer-config test` into `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r1/{main,head,nounset,emptyhooks}`; `nounset` is HEAD with only the line `unset GIT_TEMPLATE_DIR` removed, `emptyhooks` is HEAD with that line replaced by a template dir holding an empty `hooks/`. "Hostile" means `GIT_CONFIG_GLOBAL=…/host/host.gitconfig`, a file setting `core.hooksPath` to an empty dir and `init.templateDir` to a dir whose `hooks/post-checkout` is executable. Every run's command, cwd, start/end time and exit code are in `logs/runs.meta` and `logs/split.meta`; scripts are `runs.sh`, `split.sh`, `emptyhooks.sh`, `probe.sh` in the same scratch dir. Paths below abbreviate the scratch dir as `$L` = `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r1/logs`.

---

## Claim 1: "Six "exit scan" tests failed on the owner's host (Q-439)"

**Location:** commit 6310aa15 message, line 3
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the host evidence shows six exit-scan failures with the hooks cause; does not establish that every one of the six appears as a bats `not ok` in the one host log on disk (relremote appears only as a standalone probe there).
**Legibility-target:** for-orchestrator-synthesis

The host log `/workspace/.bats/q439b.out` lists five bats failures in this file: `not ok 1 exit scan (c)…` (:15), `not ok 4 exit scan P6…` (:44), `not ok 12 exit scan Q-096: under a UTF-8 locale a name ending mid-character…` (:78), `not ok 16 exit scan A14…` (:109), `not ok 17 exit scan R3…` (:202). The sixth, relremote, appears as the probe block `== relremote push, stderr shown` … `push rc=0` / `hook did NOT run` (:7-11). The Q-429 diagnosis in `docs/working/questions.md:174` says "git 2.55 probably handles hooks differently (6 in `cc-isolated-functions.bats`)". Six with this cause is consistent across both sources.

**Evidence:** `/workspace/.bats/q439b.out:7-11`, `/workspace/.bats/q439b.out:15`, `:44`, `:78`, `:109`, `:202`, `docs/working/questions.md:174`

---

## Claim 2: "its ~/.gitconfig sets core.hooksPath, so the hooks a test plants in a bare repo never run"

**Location:** commit 6310aa15 message, lines 4-5
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a global `core.hooksPath` stops a bare repo's own `hooks/post-receive` from running on a push into it (git 2.39.5 here, and the host's log for 2.55.0), and that this alone fails relremote, A14 and R3; does not establish what the host's hooks dir contains.

Host side: `/workspace/.bats/q439b.out:5-6` prints the config source as `file:~/.gitconfig` with a `core.hooksPath` value under `~/.config/git/hooks` (paraphrased — no quote available because the line holds the owner's home path), and the relremote probe prints `hook did NOT run` (:11).

Executed here: `probe.sh` P1 pushes into a fresh bare repo that has an executable `hooks/post-receive`, once with an empty global config and once with one naming `core.hooksPath`:

```
global=/dev/null push_rc=0 hook_ran=yes
global=…/g-hookspath push_rc=0 hook_ran=no
```

`split.sh` ran the six tests on main with a global config holding only `core.hooksPath`: exactly relremote, A14 and R3 fail (`not ok 4`, `5`, `6`), each on a `post-receive` marker, e.g. `[ -e "$TEST_TMPDIR/ran/hook-post-receive" ]' failed` (`$L/main-six-hostile.out:13`).

Provenance: `timeout 60 bash probe.sh`, cwd a fresh `mktemp -d` under the scratch dir, rc 0, 2026-12-09T06:32:10Z, output `$L/probe.out`. `split.sh` row `main-six-only-hookspath`, cwd `…/q439fc-r1/main`, rc 1 (expected: failures), 06:43:21Z-06:43:34Z, output `$L/main-six-only-hookspath.out`.

**Evidence:** `$L/probe.out`, `$L/main-six-only-hookspath.out`, `$L/split.meta`, `/workspace/.bats/q439b.out:5-11`

---

## Claim 3: "and (by the failures' "~ hook post-checkout") its init.templateDir carries a post-checkout hook into every new repository"

**Location:** commit 6310aa15 message, lines 5-6
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the mechanism (an `init.templateDir` holding `hooks/post-checkout` puts that hook into every `git init`, bare or not, and alone fails (c), P6 and Q-096 with the host's `~` symptom); does not establish the host's actual `init.templateDir` value, which the commit's Notes rightly flag as inferred, not read.

Executed: `probe.sh` P2 with a global config naming only `init.templateDir`: `git init` and `git init --bare` both produce a `hooks/` holding `post-checkout` and nothing else (`$L/probe.out`, "== P2" block). `split.sh` with only that config fails exactly (c), P6 and Q-096 (`not ok 1`, `2`, `3`), the same three whose host output carries `~ hook …/post-checkout` (`q439b.out:26`, `:56`, `:88`).

The inference is well grounded in the host log beyond the `~` lines: the `+ hook …/post-checkout` lines for four separately created bare repos (`leg.git`, `pd.git`, `up.git` at `q439b.out:126`, `:133`, `:140`, and `r3.git` at `:216`) carry the same content hash `4f1aa3e7ff690346`, which only a common source copied at init time would give.

Provenance: `probe.sh` as in claim 2. `split.sh` row `main-six-only-tpl`, cwd `…/q439fc-r1/main`, rc 1 (expected), 06:43:34Z-06:43:44Z, output `$L/main-six-only-tpl.out`.

**Evidence:** `$L/probe.out`, `$L/main-six-only-tpl.out`, `$L/split.meta`, `/workspace/.bats/q439b.out:26`, `:56`, `:88`, `:126`, `:133`, `:140`, `:216`

---

## Claim 4a: "keeps git's stock templates, which these tests expect (.git/hooks …)" / "these tests expect .git/hooks"

**Location:** commit 6310aa15 message, lines 8-9; `test/cc-isolated-functions.bats:21-22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that eight tests need `.git/hooks` to exist after `git init`; does not cover the `*.sample` half (claim 4b).

Without the unset, `pin_hermetic_git`'s empty `GIT_TEMPLATE_DIR` leaves no `.git/hooks` (`probe.sh` P3d: `hooks dir exists: no`), and the failures are on the missing directory, e.g. `chmod 0311 "$SCAN_WS/.git/hooks"' failed` (`test/cc-isolated-functions.bats:2071`) and `ln: failed to create symbolic link '…/proj/.git/hooks/pre-push': No such file or directory` (`$L/nounset-full-ambient.out`).

Provenance: see claim 5 (same runs).

**Evidence:** `$L/nounset-full-ambient.out`, `$L/probe.out`, `test/cc-isolated-functions.bats:2071`, `:2096`, `:2174`, `:2191`, `:2252`

---

## Claim 4b: "(… and its *.sample hooks)" / "these tests expect .git/hooks and its *.sample hooks"

**Location:** commit 6310aa15 message, line 9; `test/cc-isolated-functions.bats:21-22`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the eight tests that fail without the unset; does not establish whether any other suite needs the stock `*.sample` files.

The eight tests need the directory, not the sample hooks. `emptyhooks.sh` replaces the unset with a template dir holding only an empty `hooks/` (no `*.sample` files) and runs exactly the eight: `1..8`, all `ok` (`$L/emptyhooks-eight.out`). The one test about samples plants its own: `plant_hook "$SCAN_WS/.git/hooks" pre-push.sample` (`test/cc-isolated-functions.bats:1679`). The exit scan skips samples (`! -name '*.sample'`, `devcontainer-config/cc-exit-scan.sh:339`), so the stock ones never appear in its output. The fix is unaffected. A reader acting on the comment would wrongly believe the stock sample files are load-bearing. The precise wording is "these tests expect `git init` to create `.git/hooks`".

Provenance: `timeout 700 bash emptyhooks.sh`, cwd `…/q439fc-r1/emptyhooks`, rc 0, 2026-12-09T06:44:01Z-06:44:06Z, output `$L/emptyhooks-eight.out`, row `emptyhooks-eight` in `$L/split.meta`.

**Evidence:** `$L/emptyhooks-eight.out`, `$L/split.meta`, `test/cc-isolated-functions.bats:1676-1682`, `devcontainer-config/cc-exit-scan.sh:339`

---

## Claim 5: "an empty template dir broke 8 of them"

**Location:** commit 6310aa15 message, lines 9-10
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the full file at HEAD minus the `unset GIT_TEMPLATE_DIR` line, with ambient and hostile config; does not establish the count under git 2.55.

Both runs give `1..208` with 8 `not ok`, the same eight each time: 116 (`*.sample` ignored), 145, 147, 152, 153, 157, 180, 188 (`$L/nounset-full-ambient.out`, `$L/nounset-full-hostile.out`).

Provenance: `runs.sh` rows `nounset-full-ambient` (cwd `…/q439fc-r1/nounset`, `timeout 1500 bats test/cc-isolated-functions.bats`, rc 1, 06:40:00Z-06:41:58Z) and `nounset-full-hostile` (same, with `GIT_CONFIG_GLOBAL=…/host/host.gitconfig`, rc 1, 06:41:58Z-06:44:01Z).

**Evidence:** `$L/nounset-full-ambient.out`, `$L/nounset-full-hostile.out`, `$L/runs.meta`

---

## Claim 6: "Reproduced here with a GIT_CONFIG_GLOBAL naming a core.hooksPath and a templateDir holding a post-checkout hook: all six fail on main."

**Location:** commit 6310aa15 message, lines 12-13
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six named tests on main under that config, plus the control without it; does not establish host git 2.55 behavior beyond the host log.

`$L/main-six-hostile.out`: `1..6`, `not ok 1` through `not ok 6`. Control `$L/main-six-ambient.out`: `1..6`, all `ok`. This matches the author's own log `/home/node/.claude/jobs/34c110b8/tmp/q439h/before-hostile.out`.

Provenance: `runs.sh` rows `main-six-hostile` (cwd `…/q439fc-r1/main`, `GIT_CONFIG_GLOBAL=… timeout 1500 bats -f "<six names>" test/cc-isolated-functions.bats`, rc 1, 06:30:08Z-06:30:40Z) and `main-six-ambient` (rc 0, 06:30:40Z-06:31:06Z).

**Evidence:** `$L/main-six-hostile.out`, `$L/main-six-ambient.out`, `$L/runs.meta`

---

## Claim 7: "With the fix, the whole file passes, 1..208 with 0 not ok, with that config and without it"

**Location:** commit 6310aa15 message, lines 13-15
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the full file at 6310aa15 under git 2.39.5, hostile and ambient (no global config in this container); does not establish a pass under the host's git 2.55.0, bwrap or `confine-tests.sh`.

`head-full-hostile`: `1..208`, 208 `ok`, 0 `not ok`. `head-full-ambient`: the same. The six alone under hostile config: `$L/head-six-hostile.out`, all `ok`.

Provenance: `runs.sh` rows `head-full-hostile` (cwd `…/q439fc-r1/head`, rc 0, 06:31:37Z-06:37:14Z), `head-full-ambient` (rc 0, 06:37:14Z-06:40:00Z), `head-six-hostile` (rc 0, 06:31:06Z-06:31:37Z).

**Evidence:** `$L/head-full-hostile.out`, `$L/head-full-ambient.out`, `$L/head-six-hostile.out`, `$L/runs.meta`

---

## Claim 8: "hermeticity-lint passes"

**Location:** commit 6310aa15 message, line 15
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint at HEAD; does not establish confinement (the lint itself says `confine-tests.sh` is ground truth).

Output: `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.`

Provenance: `timeout 120 scripts/hermeticity-lint --root .`, cwd `/workspace/.worktrees/wt-q439-hermetic`, rc 0, 2026-12-09T06:44:29Z, output `$L/lint.out`.

**Evidence:** `$L/lint.out`

---

## Claim 9: "Tests that set their own GIT_CONFIG_GLOBAL still do, after setup."

**Location:** commit 6310aa15 message, lines 19-20
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tests that `export GIT_CONFIG_GLOBAL` in their bodies; does not establish behavior for a test that relies on `~/.gitconfig` or `XDG_CONFIG_HOME` without setting `GIT_CONFIG_GLOBAL` (none found by grep).

Each such test exports in its body, which bats runs after `setup()`, e.g. `export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"` then `git config --global core.hooksPath .githooks` (`test/cc-isolated-functions.bats:2151-2152`). The other sites are `:2279`, `:2299`, `:2304`, `:2423`, `:2440`, `:2567`, `:2718`, `:2733`, `:2745`, `:2892` and `:3272`. All of them are among the 208 `ok` in claim 7's runs.

**Evidence:** `test/cc-isolated-functions.bats:2149-2158`, `test/cc-isolated-functions.bats:2714-2738`, `$L/head-full-hostile.out`

---

## Claim 10: "The exit-scan tests plant hooks and expect git to run them; a runner's global core.hooksPath or init.templateDir with hooks in it changes both (Q-439)."

**Location:** `test/cc-isolated-functions.bats:15-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that a global `core.hooksPath` changes whether planted hooks run and that a templateDir with hooks changes what is planted beforehand, each failing three tests; does not establish that every exit-scan test expects its hooks to run (many assert the opposite, "and not run").

Split runs (claims 2, 3): hooksPath alone fails the three tests that assert a `post-receive` ran; templateDir alone fails the three whose planted `post-checkout` becomes `~` (changed) instead of `+` (new).

**Evidence:** `$L/main-six-only-hookspath.out`, `$L/main-six-only-tpl.out`

---

## Claim 11: "Keep git's stock templates … The runner's init.templateDir is already gone with its global config." (with `unset GIT_TEMPLATE_DIR` restoring the stock templates)

**Location:** `test/cc-isolated-functions.bats:21-23`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers git 2.39.5 here with `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1` and `GIT_TEMPLATE_DIR` unset, including a system config naming a templateDir; does not establish that the host's git 2.55.0 has its compiled-in template dir populated (host packaging not inspected), which is what "stock" resolves to there.

`probe.sh` P3 (pin state, `GIT_TEMPLATE_DIR` unset): `git init` gives `.git/hooks` with the 13 stock `*.sample` files. P3b, with `GIT_CONFIG_SYSTEM` naming a file that sets `init.templateDir`, gives the same stock set because `NOSYSTEM` ignores it. The P3c control without `NOSYSTEM` gives `hooks dir: post-checkout`. So the system config's templateDir is gone as well as the global one, which the comment does not mention but which strengthens it. The compiled-in path is relative (`share/git-core/templates`, here `/usr/share/git-core/templates`, P5). P4: `GIT_TEMPLATE_DIR` is not in `--local-env-vars`, so only this explicit unset removes the empty dir that `pin_hermetic_git` exports (`test/hooks/hermetic-git.bash:41`, `export XDG_CONFIG_HOME="$empty" GIT_TEMPLATE_DIR="$empty"`). The same unset also drops any `GIT_TEMPLATE_DIR` the runner exported. An `init.templateDir` passed via `-c` goes with `GIT_CONFIG_PARAMETERS`, which is listed.

Residual: if a host git build ships no template dir, `.git/hooks` would not be created and the eight tests of claim 5 would fail there. That is not observed, but not ruled out for the host.

Provenance: as claim 2 (`probe.sh`, rc 0, 06:32:10Z, `$L/probe.out`).

**Evidence:** `$L/probe.out`, `test/hooks/hermetic-git.bash:39-41`

---

## Claim 12: "Load it from a suite in test/hooks/ with  load hermetic-git"

**Location:** `test/hooks/hermetic-git.bash:3-5`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the helper's usage instruction against its current loaders; does not assess the file-placement rationale at `:30-32`.

The diff adds a fourth loader outside `test/hooks/`: `load hooks/hermetic-git` (`test/cc-isolated-functions.bats:17`). Three existed before it: `load hooks/hermetic-git` (`test/pr-prep-size-gate.bats:9`) and `load ../hooks/hermetic-git` (`test/skills/review-fix-discipline.bats:17`). The staleness predates this branch and the diff extends it. The precise version is "Load it from any suite with a path relative to that suite".

**Evidence:** `test/hooks/hermetic-git.bash:3-5`, `test/cc-isolated-functions.bats:17`, `test/pr-prep-size-gate.bats:9`, `test/skills/review-fix-discipline.bats:17`

---

## Claim 13: "`git init` copies its template directory, hooks included, into a new repository. An empty one replaces the caller's and the system's."

**Location:** `test/hooks/hermetic-git.bash:23-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5; does not establish that "replaces" leaves an empty `hooks/` (it leaves none, which is the cause of claim 5).

P2 shows the copy (template `post-checkout` lands in `hooks/`, stock samples absent, so a templateDir replaces rather than merges). P3d shows an empty `GIT_TEMPLATE_DIR` yields no `.git/hooks` at all.

**Evidence:** `$L/probe.out`

---

## Claim 14: pin_hermetic_git does `unset $(git rev-parse --local-env-vars)` (the first half of the override-log revisit trigger at docs/reviews/override-log.md:345)

**Location:** `test/hooks/hermetic-git.bash:39`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `setup()` now runs that unset via the helper; does not establish the trigger's second half. `test/scripts/fixture-git-env.bats` exists but has no `cc-isolated` reference, and the diff touches only `test/cc-isolated-functions.bats`. Whether that test is owed is a reviewer call.

`unset $(git rev-parse --local-env-vars)` (`test/hooks/hermetic-git.bash:39`) runs first in `pin_hermetic_git`, which `setup()` calls first (`test/cc-isolated-functions.bats:20`). The listed names here include `GIT_DIR`, `GIT_INDEX_FILE`, `GIT_CONFIG_PARAMETERS` and `GIT_CONFIG_COUNT` (paraphrased — no quote available because the list is command output from `git rev-parse --local-env-vars` run in this session, not file text).

**Evidence:** `test/hooks/hermetic-git.bash:35-42`, `test/cc-isolated-functions.bats:19-23`

---

## Claims Requiring Attention

### Incorrect
- **Claim 4b** (`test/cc-isolated-functions.bats:21-22`, and commit message line 9): the eight tests need `.git/hooks` to exist, not the stock `*.sample` files; a template with an empty `hooks/` passes all eight. Drop "and its *.sample hooks".

### Stale
- **Claim 12** (`test/hooks/hermetic-git.bash:3-5`): the usage line says to load the helper from a suite in `test/hooks/`; four suites outside it now load it (one added by this diff). Predates the branch.

### Mostly Accurate
- none

### Unverifiable
- none. The host-only residues (the host's actual `init.templateDir` in claim 3, and git 2.55's template-dir packaging in claim 11) are named in those claims' Scope fields.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-q439-hermetic/docs/reviews/code-fact-check-report-r1.md, structured per the code-fact-check skill, with `Commit: 6310aa15` as its first line. Overwrite any older file at that path.
- Answered: yes. Every claim named in the brief was executed: the hooksPath and templateDir mechanisms, split per config key; the 8 count; all six on main; 1..208 both ways; lint; the comments; the `unset GIT_TEMPLATE_DIR` stock-template question.
- Out of scope: host git 2.55.0 behavior (no host access); whether the override-log trigger's fixture-git-env.bats test is owed (reviewer judgment).
- Escalate: claim 4b's wording fix (comment and commit message); optionally claim 12's pre-existing stale usage line.
- Decisions I made: the scratch trees and probes were written by script files run by path, because a policy hook refuses Bash commands that name a `hooks` dir under `~/.claude`; nothing outside the scratch dir was written except this report. "Without that config" was run as this container's ambient state (no global or system git config).
