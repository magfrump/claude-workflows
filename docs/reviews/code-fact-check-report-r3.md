Commit: 6310aa15

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-q439-hermetic (branch fix/q439-hermetic-git)
**Scope:** `git diff main...HEAD` at HEAD 6310aa15 (test/cc-isolated-functions.bats, +8 lines) and the commit message of 6310aa15; enclosing helper test/hooks/hermetic-git.bash read for context
**Checked:** 2026-12-08 (probes ran 2026-12-09T06:30Z–06:44Z UTC)
**Total claims checked:** 17
**Summary:** 13 verified, 1 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

Probe environment: container git 2.39.5, bats 1.8.2. The owner's host runs git 2.55.0; nothing here ran on the host. All probes ran in `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/` (scripts `setup.sh`, `mech.sh`, `run.sh`, `emptyhooks.sh`, `split.sh` there; outputs under `runs/` and `mech.out`). Hostile config used: a `GIT_CONFIG_GLOBAL` file setting `core.hooksPath` to an empty dir and `init.templateDir` to a dir holding only `hooks/post-checkout`, the same shape as the author's `q439h/host.gitconfig`. The tree copies were made with `git archive` of `test devcontainer-config scripts` at 6310aa15 and at main (b58e38e0).

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The closest logged class is "test tally in a commit message taken from a combined count". The tallies here (six, 8, 1..208) were each re-run separately and hold, so none matches.

---

## Claim 1: "The exit-scan tests plant hooks and expect git to run them; a runner's global core.hooksPath or init.templateDir with hooks in it changes both (Q-439)."

**Location:** `test/cc-isolated-functions.bats:15-16`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which of the six failing tests each setting breaks, on git 2.39.5; does not establish the behaviour on the host's git 2.55.0 or for exit-scan tests outside the six.

Both settings do break exit-scan tests, and they do it in the two ways the comment names. The opening clause reads as true of the exit-scan tests in general, though. Most of them plant hooks and assert the hooks are *not* run, for example `@test "exit scan (c): a submodule git dir's config, hooks and attributes are named, and not run"` (`test/cc-isolated-functions.bats:2009`). Only three of the six failures expect a planted hook to run: relremote, A14 and R3, which assert `[ -e "$TEST_TMPDIR/ran/hook-post-receive" ]` (`test/cc-isolated-functions.bats:2774`, `:3239`) and `for r in up pd leg; do [ -e "$TEST_TMPDIR/ran/hook-post-receive-$r" ]; done` (`:3205`). The other three fail because the template's own `post-checkout` makes a planted one show as a change, not as new. Each test asserts `[[ "$output" == *"+ hook $m/hooks/post-checkout "* ]]` (`:2015`), and the planted names include `post-checkout` (`:2473`).

On main, a split run gave a clean three-and-three result. Only `core.hooksPath` set: relremote, A14 and R3 are `not ok`; (c), P6 and Q-096 are `ok`. Only `init.templateDir` set: the reverse. A more precise version: "Some exit-scan tests expect git to run a hook they plant, and others expect a planted hook to be new. A global core.hooksPath breaks the first kind, and an init.templateDir with hooks in it breaks the second."

Command: `timeout 1300 bash split.sh > runs/split.out 2>&1`. cwd: `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r3` (the script cds into `main/`). Exit 0. Started 2026-12-09T06:43:50Z.

**Evidence:** `test/cc-isolated-functions.bats:15-16`, `test/cc-isolated-functions.bats:2009-2026`, `test/cc-isolated-functions.bats:2465-2479`, `test/cc-isolated-functions.bats:2774`, `test/cc-isolated-functions.bats:3205`, `test/cc-isolated-functions.bats:3239`, /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/split.out

---

## Claim 2a: "these tests expect .git/hooks"

**Location:** `test/cc-isolated-functions.bats:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 8 tests that fail when `pin_hermetic_git`'s empty template dir is kept; does not establish that no other suite loading the helper needs `.git/hooks`.

With `unset GIT_TEMPLATE_DIR` removed, a clean run of the whole file gives `1..208` with 8 `not ok`. Most of them fail because `.git/hooks` is missing, for example `chmod: cannot access '/tmp/tmp.EgxMTPcnxi/proj/.git/hooks': No such file or directory` (test 145) and `truncate: cannot open '.../proj/.git/hooks/pre-push' for writing: No such file or directory` (test 188). A template dir holding an empty `hooks/` directory (no samples) makes all 8 pass. Claim 2b gives that run's details.

Command: `bash run.sh nounset clean`, i.e. `timeout 1200 bats test/cc-isolated-functions.bats` with `GIT_CONFIG_GLOBAL` unset. cwd: `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/nounset`. Exit 1, as expected for 8 failures. Ran 2026-12-09T06:32:12Z–06:37:50Z.

**Evidence:** `test/cc-isolated-functions.bats:21-23`, `test/hooks/hermetic-git.bash:35-42`, /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/nounset-clean.out, /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/nounset-clean.out.meta

---

## Claim 2b: "these tests expect ... its *.sample hooks"

**Location:** `test/cc-isolated-functions.bats:21-22`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the 8 tests that the empty template dir breaks, on git 2.39.5; does not establish whether some other test in the file would notice the samples' absence. The 200 tests that pass under the empty template dir show that none of them does.

No test in the file depends on git's stock `*.sample` hooks. The only `.sample` reference is a test that plants its own sample: `plant_hook "$SCAN_WS/.git/hooks" pre-push.sample` (`test/cc-isolated-functions.bats:1679`). That test (116) fails under the empty template only because `plant_hook` creates the missing hooks dir (`mkdir -p "$1"`, `test/cc-isolated-functions.bats:1637`). I set `GIT_TEMPLATE_DIR` to a template holding an empty `hooks/` directory and no `*.sample` files, then ran the 8 tests that the empty template breaks. The result was `1..8` with all 8 `ok`. What these tests need is the `.git/hooks` directory, not its samples. The fix (stock templates) is still correct. A reader who takes the comment at its word, though, would keep the samples to satisfy a need that does not exist. Precise version: "these tests expect a .git/hooks directory to exist at launch."

Command: `timeout 1000 bash emptyhooks.sh > runs/emptyhooks.out 2>&1`. The script runs `bats -f '<the 8 names>' test/cc-isolated-functions.bats` on a copy whose `:23` reads `export GIT_TEMPLATE_DIR=<tpl-emptyhooks>`. cwd: `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/emptyhooks`. Exit 0. Ran 2026-12-09T06:43:26Z–06:43:32Z.

**Evidence:** `test/cc-isolated-functions.bats:21-22`, `test/cc-isolated-functions.bats:1636-1640`, `test/cc-isolated-functions.bats:1676-1682`, /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/emptyhooks.out

---

## Claim 3: "The runner's init.templateDir is already gone with its global config."

**Location:** `test/cc-isolated-functions.bats:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers an `init.templateDir` set in the runner's global config, and in its system config (cut off by `GIT_CONFIG_NOSYSTEM=1`), plus a runner-exported `GIT_TEMPLATE_DIR`; does not establish anything about `-c init.templateDir` on individual git command lines inside tests.

`pin_hermetic_git` runs `unset $(git rev-parse --local-env-vars)` and `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1` (`test/hooks/hermetic-git.bash:39-40`). The `--local-env-vars` list covers `GIT_CONFIG_PARAMETERS`, according to the helper's comment at `:79-80`. The probe started with the runner's `GIT_CONFIG_GLOBAL` pointing at the hostile config and `GIT_TEMPLATE_DIR` pointing at the hostile template, then sourced the HEAD helper and called `pin_hermetic_git` and `unset GIT_TEMPLATE_DIR`. It printed `init.templateDir now: [] core.hooksPath now: []`, and the new repository's hooks were the 13 stock samples, with no `post-checkout` among them.

Command: `timeout 60 bash mech.sh > mech.out 2>&1` (section P3). cwd: `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r3`. Exit 0. Ran 2026-12-09T06:30:05Z.

**Evidence:** `test/cc-isolated-functions.bats:20-23`, `test/hooks/hermetic-git.bash:35-42`, /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/mech.out

---

## Claim 4: `unset GIT_TEMPLATE_DIR` restores git's stock templates under `GIT_CONFIG_GLOBAL=/dev/null` and `GIT_CONFIG_NOSYSTEM=1`. This is the effect stated at `:21` ("Keep git's stock templates").

**Location:** `test/cc-isolated-functions.bats:21-23`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git 2.39.5 in this container, whose compiled-in template dir is `/usr/share/git-core/templates`; does not establish the host's git 2.55.0 build or a git built with a different or missing default template path.

With the pins in place and `GIT_TEMPLATE_DIR` still set to the helper's empty dir, `git init` makes no `.git/hooks` at all (`pinned (empty tpl): hooks dir exists? no`). After `unset GIT_TEMPLATE_DIR`, the new repository's `.git/hooks` holds 13 `*.sample` files, and `diff` against `/usr/share/git-core/templates/hooks` printed `matches /usr/share/git-core/templates/hooks`. With no config source left that could name a template dir, git falls back to its compiled-in default.

Command: `timeout 60 bash mech.sh > mech.out 2>&1` (section P3). cwd: `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r3`. Exit 0. Ran 2026-12-09T06:30:05Z.

**Evidence:** `test/cc-isolated-functions.bats:23`, `test/hooks/hermetic-git.bash:41`, /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/mech.out

---

## Claim 5: "Six 'exit scan' tests failed on the owner's host (Q-439)"

**Location:** commit 6310aa15 message, paragraph 1
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the host outputs saved in `/workspace/.bats/`; does not establish whether a full host run has other exit-scan failures, because the host ran filtered subsets only.

The six come from two host files, quoted here. `/workspace/.bats/q439b.out` (18 filtered tests) holds five: `not ok 1 exit scan (c)…`, `not ok 4 exit scan P6…`, `not ok 12 exit scan Q-096: under a UTF-8 locale a name ending mid-character…`, `not ok 16 exit scan A14…` and `not ok 17 exit scan R3…`. `/workspace/.bats/q439-exitscan.out` holds the sixth: `not ok 1 exit scan relremote: an embedded repo's relative local remote resolves in that repo`. These are the same six tests that fail on main under the hostile config here (Claim 13).

**Evidence:** /workspace/.bats/q439b.out, /workspace/.bats/q439-exitscan.out, `docs/working/questions.md:180-205`

---

## Claim 6: "its ~/.gitconfig sets core.hooksPath" … "Notes: … the probe printed only hooksPath."

**Location:** commit 6310aa15 message, paragraph 1 and Notes
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the host probe printed; does not establish the rest of the host's global or system config.

`/workspace/.bats/q439b.out` under `== git config that could block a push into a bare repo` prints one line: `file:/home/magfrump/.gitconfig	/home/magfrump/.config/git/hooks`. That is the only key the probe reports, which matches the Note.

**Evidence:** /workspace/.bats/q439b.out (lines 4-5)

---

## Claim 7: "so the hooks a test plants in a bare repo never run"

**Location:** commit 6310aa15 message, paragraph 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a push into a bare repo whose own `hooks/post-receive` is planted, on git 2.39.5, plus the host's relremote probe on git 2.55.0; does not establish anything about hook types other than the receive-side ones these tests use.

The probe pushed into a bare repo that had its own `post-receive`. It printed `cfg=/dev/null: post-receive RAN` and, with the hostile global config, `post-receive did NOT run`. On the host, `q439b.out` prints `push rc=0` / `hook did NOT run`. With only `core.hooksPath` set (Claim 1's split run), the three tests that assert a planted `post-receive` ran are exactly the ones that fail.

Command: `timeout 60 bash mech.sh > mech.out 2>&1` (section P1). cwd: `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r3`. Exit 0. Ran 2026-12-09T06:30:05Z.

**Evidence:** /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/mech.out, /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/split.out, /workspace/.bats/q439b.out (lines 6-10)

---

## Claim 8a: "init.templateDir carries a post-checkout hook into every new repository" (the mechanism)

**Location:** commit 6310aa15 message, paragraph 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `git init` / `git init --bare` with a global `init.templateDir` whose `hooks/` holds `post-checkout`, on git 2.39.5; does not establish anything about clones made with `--template` or other git versions.

With the hostile global config, `git init -q --bare t1` gave `hostile: post-checkout`: the template hook, and none of the stock samples. A clean init gave `13 entries, post-checkout? 0`. With only `init.templateDir` set, (c), P6 and Q-096 fail on main (Claim 1).

Command: `timeout 60 bash mech.sh > mech.out 2>&1` (section P2). cwd: `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r3`. Exit 0. Ran 2026-12-09T06:30:05Z.

**Evidence:** /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/mech.out, /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/split.out

---

## Claim 8b: "(by the failures' '~ hook post-checkout') its init.templateDir" (that the owner's host has such a template dir)

**Location:** commit 6310aa15 message, paragraph 1 and Notes ("the host's templateDir is inferred from the failure output, not read")
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether the host output is consistent with a template dir that holds `post-checkout`; does not establish where it is set: global `init.templateDir`, system config, or an exported `GIT_TEMPLATE_DIR`.

The host output fits the inference closely. `q439b.out` shows `~ hook /tmp/tmp.sk4ZJYg96C/proj/.git/modules/sub/hooks/post-checkout`, a changed hook and not a new one, in a repo the test had just made with `git init -q --bare`. Three freshly made bare repos in the A14 output each list `+ hook …/hooks/post-checkout  file 755 4f1aa3e7ff690346`, with the same hash and no `*.sample` entries. The commit itself labels this an inference. Confirming it needs `git config --show-origin --get-all init.templateDir` and `echo "$GIT_TEMPLATE_DIR"` run on the host. The fix pins all three sources, so the answer does not change the fix.

**Evidence:** /workspace/.bats/q439b.out (lines 15-30, the A14 block around line 109)

---

## Claim 9: "setup() now calls pin_hermetic_git (test/hooks/hermetic-git.bash), the repo's existing helper"

**Location:** commit 6310aa15 message, paragraph 1; `test/cc-isolated-functions.bats:17-20`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the helper existing on main and being called first in setup(); does not establish whether the helper's own header comment ("Load it from a suite in test/hooks/") should now mention callers outside test/hooks/. Callers outside test/hooks/ already existed on main.

The diff adds `load hooks/hermetic-git` and `setup() {` / `  pin_hermetic_git` (`test/cc-isolated-functions.bats:17-20`). On main, the helper was last changed in `974fb263 test(hermetic-git), docs(working): address the full review pass`, and `git grep pin_hermetic_git main -- test` finds six callers, among them `test/pr-prep-size-gate.bats` and `test/skills/review-fix-discipline.bats`.

**Evidence:** `test/cc-isolated-functions.bats:17-23`, `test/hooks/hermetic-git.bash:35-42`

---

## Claim 10: "keeps git's stock templates, which these tests expect (.git/hooks and its *.sample hooks)"

**Location:** commit 6310aa15 message, paragraph 1
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The same finding as Claim 2b, repeated in the commit message; covers the samples half only (the `.git/hooks` half is Verified in Claim 2a).

The template with an empty `hooks/` and no samples passes all 8 tests (`1..8`, all `ok`; Claim 2b gives the provenance). The tests need `.git/hooks`, not the `*.sample` files.

**Evidence:** /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/emptyhooks.out, `test/cc-isolated-functions.bats:1676-1682`

---

## Claim 11: "an empty template dir broke 8 of them"

**Location:** commit 6310aa15 message, paragraph 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a clean (no global config) container run of the whole file at HEAD with the `unset GIT_TEMPLATE_DIR` line removed; does not establish the count under the hostile config or on git 2.55.0.

`runs/nounset-clean.out`: `1..208`, 200 `ok`, 8 `not ok`. The failing tests are 116 (`*.sample hook is ignored`), 145, 147, 152, 153, 157, 180 and 188. The count is taken from that run's own plan line and `^not ok` lines, not from a combined gate file.

Command: `bash run.sh nounset clean`, i.e. `timeout 1200 bats test/cc-isolated-functions.bats`. cwd: `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/nounset`. Exit 1. Ran 2026-12-09T06:32:12Z–06:37:50Z.

**Evidence:** /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/nounset-clean.out

---

## Claim 12: "Reproduced here with a GIT_CONFIG_GLOBAL naming a core.hooksPath and a templateDir holding a post-checkout hook: all six fail on main."

**Location:** commit 6310aa15 message, paragraph 2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the whole file at main (b58e38e0) under the hostile config in this container; does not establish that the host fails for exactly the same reasons. The failing assertions do match the host's, line for line (`:2015`, `:2315`, `:2470`, `:3239`).

`runs/main-hostile.out`: `1..208`, 202 `ok`, 6 `not ok`. The six are (c), P6, Q-096 mid-character, relremote, A14 and R3, the same six as on the host (Claim 5). No other test fails.

Command: `bash run.sh main hostile`, i.e. `GIT_CONFIG_GLOBAL=<hostile> timeout 1200 bats test/cc-isolated-functions.bats`. cwd: `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/main`. Exit 1. Ran 2026-12-09T06:32:12Z–06:38:00Z.

**Evidence:** /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/main-hostile.out, /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/main-hostile.out.meta

---

## Claim 13: "With the fix, the whole file passes, 1..208 with 0 not ok, with that config and without it"

**Location:** commit 6310aa15 message, paragraph 2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers container runs at 6310aa15 with and without the hostile global config; does not establish a host run on git 2.55.0, or one under `scripts/confine-tests.sh`.

`runs/head-hostile.out`: `1..208`, 208 `ok`, 0 `not ok`. `runs/head-clean.out`: `1..208`, 208 `ok`, 0 `not ok`.

Commands: `bash run.sh head hostile` and `bash run.sh head clean`, each running `timeout 1200 bats test/cc-isolated-functions.bats`. cwd: `/home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/head`. Exit 0 for both. Ran 2026-12-09T06:32:12Z–06:37:55Z.

**Evidence:** /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/head-hostile.out, /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/head-clean.out, their `.meta` files

---

## Claim 14: "hermeticity-lint passes"

**Location:** commit 6310aa15 message, paragraph 2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `scripts/hermeticity-lint --root .` at the worktree, HEAD 6310aa15; does not establish confinement under `scripts/confine-tests.sh`, which the lint itself names as the ground truth.

Output: `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.` and `lint rc=0`.

Command: `timeout 300 scripts/hermeticity-lint --root .` (inside `split.sh`). cwd: `/workspace/.worktrees/wt-q439-hermetic`. Exit 0. Ran 2026-12-09T06:44:08Z.

**Evidence:** /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/split.out

---

## Claim 15: "Tests that set their own GIT_CONFIG_GLOBAL still do, after setup."

**Location:** commit 6310aa15 message, Notes
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every `export GIT_CONFIG_GLOBAL=` in the file; does not establish that those tests still see the runner's `XDG_CONFIG_HOME` or system config, which the pins now remove from them as well.

Each such export sits inside a test body, so it runs after setup's `GIT_CONFIG_GLOBAL=/dev/null`. Examples: `export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"` then `git config --global core.hooksPath .githooks` (`test/cc-isolated-functions.bats:2151-2152`), and similar at `:2279`, `:2299`, `:2304`, `:2423`, `:2440`, `:2567`, `:2718`, `:2733`, `:2745`, `:2892` and `:3272`. Their `git config --global` writes would fail against `/dev/null` if the override did not take. They pass in both HEAD runs (Claim 13).

**Evidence:** `test/cc-isolated-functions.bats:2151-2152`, `test/cc-isolated-functions.bats:3272-3273`, /home/node/.claude/jobs/34c110b8/tmp/q439fc-r3/runs/head-clean.out

---

## Claims Requiring Attention

### Incorrect
- **Claim 2b** (`test/cc-isolated-functions.bats:21-22`): the tests need `.git/hooks` to exist, not its `*.sample` hooks. A template with an empty `hooks/` passes all 8. Suggested wording: "these tests expect a .git/hooks directory at launch".
- **Claim 10** (commit 6310aa15 message): the same "(.git/hooks and its *.sample hooks)" claim. Low impact, because the fix is right, but the stated reason is wrong.

### Mostly Accurate
- **Claim 1** (`test/cc-isolated-functions.bats:15-16`): only 3 of the 6 broken tests expect git to run a planted hook (hooksPath breaks those). The other 3 expect a planted hook to be new, and the template's `post-checkout` breaks that. Most exit-scan tests assert hooks are *not* run.

### Unverifiable
- **Claim 8b** (commit message): the host's template-dir source is inferred, and the commit says so. Confirming it needs `git config --show-origin --get-all init.templateDir; echo "$GIT_TEMPLATE_DIR"` run on the host. The fix pins every source, so the answer does not change it.

Hallucination-pattern log: no fabricated symbol, API or flag found; nothing to add. Per the brief, no file other than this report was edited.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-q439-hermetic/docs/reviews/code-fact-check-report-r3.md, structured per the code-fact-check skill, with `Commit: 6310aa15` as its first line. Overwrite any older file at that path.
- Answered: yes. Every claim in the brief was executed. The figures (six, 8, 1..208 both ways) and the lint hold. The "*.sample hooks" reason is refuted, and the hooksPath/templateDir account is confirmed, split three and three.
- Out of scope: host runs on git 2.55.0 (no host access); whether the override-log trigger owes a test in fixture-git-env.bats (that is a review judgment, not a fact-check).
- Escalate: reword `:21-22` and the commit message to drop "*.sample hooks"; optionally tighten `:15-16`.
- Decisions I made: overwrote the older r3 report, whose Commit line did not match HEAD; counted Claim 10 separately from Claim 2b because the commit message is its own location.
