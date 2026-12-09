Commit: dc231859

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-q429-fixes (branch fix/q429-host-test-fixes)
**Scope:** branch diff main...HEAD (test/scripts/board.bats, test/scripts/build-loop-check.bats) and commit dc231859's message; scripts/lib/board-answer.sh read as the check under test
**Checked:** 2026-12-08
**Total claims checked:** 18
**Summary:** 10 verified, 3 mostly accurate, 0 stale, 0 incorrect, 5 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`) read first. The relevant prior pattern is the test-tally class ("All 85 tests", "mode1-equiv 33", "fast suite 2481"): the gate figures (Claim 16) were re-run and compared against each suite's `1..N` plan line, not a grep over a shared file.

Execution environment: container git 2.39.5, bats 1.8.2, util-linux `script`. All captured output is under `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r3/` (this run may write no file in the repo but this report). Version facts about git 2.45–2.55 come from git's published `git-refs` docs as returned by a web search (git-scm.com/docs/git-refs/2.46.0, /2.47.0, /2.49.0, /2.54.0) and from recall of git's `setup.c`; there is no network egress here to fetch them, so they are flagged as such where used.

---

## Claim 1: "A git that can migrate refs (2.46+) also refuses a format-0 repository that names the reftable extension"

**Location:** `test/scripts/board.bats:492-493`
**Type:** Behavioral / Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the refusal mechanism (a v1-only extension in a version-0 repository is fatal to any git that knows the extension) and that every git with `git refs migrate` knows `refStorage`; does not establish on which git versions `refs migrate` actually succeeds on this fixture, which the "(2.46+)" gloss implies.

The refusal mechanism is real and its message is present in git 2.39 already, for the v1-only extension 2.39 knows (`objectFormat`), while 2.39 ignores `refStorage` as unknown:

```
## v0 repo + extensions.refStorage (unknown to 2.39)
rev-parse exit 0
## v0 repo + extensions.objectFormat (v1-only, known to 2.39)
fatal: repo version is 0, but v1-only extension found:
	objectformat
rev-parse exit 128
```
(`q429fc-r3/p1/probe1.txt`)

Git learnt `extensions.refStorage` in 2.45 (paraphrased — no quote available because this is recall of git's release history, not checkable without network), so every git from 2.45 on refuses the old fixture, including all gits that have `refs migrate` (2.46+). That part holds.

The parenthetical equates "can migrate refs" with 2.46+. For this fixture it does not: `offmain` builds a non-bare repo with commits on `main` and a `work` branch, which carries reflogs:

```
## reflogs
r1/.git/logs/HEAD
r1/.git/logs/refs/heads/main
r1/.git/logs/refs/heads/work
```
(`q429fc-r3/p2/probe2.txt`, a repo built the way `test/scripts/board.bats:41-52,291` builds it)

and the git-refs docs for 2.46.0 and 2.47.0 list "It is not possible to migrate repositories that have reflogs" as a known limitation; the 2.49.0 docs migrate reflogs by default (`--reflog`/`--no-reflog`). (paraphrased — no quote available because the docs were read through a web search, not fetched; unverified here.) So on 2.46–2.47 the `--dry-run` probe at `:495` fails on this repo and the test takes the else branch, where git refuses the repository (Claim 3).

Precise version: "A git that knows the reftable extension (2.45+) refuses a format-0 repository that names it; where `refs migrate` can move this repo (2.48 or so, once it migrates reflogs) the refs move for real."

**Evidence:** `test/scripts/board.bats:41-52`, `test/scripts/board.bats:291`, `test/scripts/board.bats:492-503`, `q429fc-r3/p1/probe1.txt` (cmd: `git init -q -b main r0` … `git -C r0 config extensions.objectFormat sha1; git -C r0 rev-parse main`, cwd `q429fc-r3/p1`, exit 128 as shown, 2026-12-09T02:59:38Z), `q429fc-r3/p2/probe2.txt`, https://git-scm.com/docs/git-refs/2.46.0, https://git-scm.com/docs/git-refs/2.47.0, https://git-scm.com/docs/git-refs/2.49.0

---

## Claim 2: "so there the refs move to a reftable for real"

**Location:** `test/scripts/board.bats:493-494`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the code calls a real migration (not a config edit) under a dry-run guard and migrates back; does not establish that the migration succeeds on git 2.55 for this fixture, nor the repository's state after the migration back.

The code does what the comment says it attempts:

```bash
# test/scripts/board.bats:495-498
if git -C "$a" refs migrate --ref-format=reftable --dry-run > /dev/null 2>&1; then
    git -C "$a" refs migrate --ref-format=reftable
    ans alpha Q-001 x; refused alpha "the repository keeps its refs in a reftable"
    git -C "$a" refs migrate --ref-format=files
```

Whether it succeeds needs git with `refs migrate`; 2.39 has none (`git: 'refs' is not a git command`, `q429fc-r3/p1/probe1.txt`). Blocker: execution required on the host's git 2.55. Two host-only facts bear on it: (a) the dry run writes the migrated refs into a separate directory it reports on stdout (2.54 docs, read via web search, unverified), so a scratch directory is left under `.git` and its name is discarded by `> /dev/null`; nothing later in the test names it. (b) After `--ref-format=files`, the test runs `mkdir "$a/.git/reftable"` (`:504`) without `-p`; if the migration back left a `reftable/` directory the `mkdir` fails and the test fails loudly, not silently (paraphrased — no quote available because what `refs migrate` removes on the way back is git-internal behaviour not readable here).

**Evidence:** `test/scripts/board.bats:495-506`, `q429fc-r3/p1/probe1.txt`

---

## Claim 3: "an older git takes the extension in config as it is"

**Location:** `test/scripts/board.bats:494`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers git before 2.45 (executed on 2.39.5); does not hold for git 2.45–2.47, which also reach the else branch on this fixture and refuse the repository.

On 2.39.5 the else branch runs and git accepts the extension in config (`rev-parse exit 0`, Claim 1's probe), and the test passes (`ok 27 repository shapes the checks do not model refuse: … a reftable, config hooks`, `q429fc-r3/gate-board.txt:28`).

The else branch is taken by every git whose dry run fails, not only by gits older than the extension: 2.45 (knows `refStorage`, has no `refs migrate`) and, per Claim 1, 2.46–2.47 (refuse to migrate a repo with reflogs). On those the `git -C "$a" config extensions.refStorage reftable` at `:500` succeeds and then git refuses the repository, so the next `ans` fails. "Older" is accurate only as "older than 2.45".

**Evidence:** `test/scripts/board.bats:499-503`, `q429fc-r3/p1/probe1.txt`, `q429fc-r3/gate-board.txt:28`

---

## Claim 4: The else branch (old git) still exercises board-answer.sh's reftable refusal

**Location:** `test/scripts/board.bats:499-503`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git 2.39.5: the refusal is reached through the config arm of the check and asserted by its own `refused` call; does not establish the same on git 2.45–2.47 (where the branch fails, Claim 3) or the directory arm (asserted separately at `:504-505`, unchanged).

The check under test refuses on either arm:

```bash
# scripts/lib/board-answer.sh:258-260
  x="$(git config --get extensions.refStorage || true)"
  [[ -z "$x" || "$x" == files ]] && [[ ! -e "$(git rev-parse --path-format=absolute --git-common-dir)/reftable" ]] \
    || nope "the repository keeps its refs in a reftable, which the board does not write"
```

In the else branch `.git/reftable` does not yet exist (it is made at `:504`, after `fi`), so the refusal asserted at `:501` can only come from the config arm (`x=reftable`). The test asserts that message and an unchanged `main` through `refused` (`test/scripts/board.bats:300-302`), and it passes on 2.39.5.

**Evidence:** `scripts/lib/board-answer.sh:258-260`, `test/scripts/board.bats:300-302`, `test/scripts/board.bats:499-505`, `q429fc-r3/gate-board.txt:28` (cmd below at Claim 16)

---

## Claim 5: The migrate branch still exercises board-answer.sh's reftable refusal

**Location:** `test/scripts/board.bats:495-498`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a static trace of the checks `answer` runs before the reftable check, against a repo whose refs are in a reftable; does not establish that git 2.55 completes the migration, or that no earlier check refuses first with a different message on a real reftable repo.

After a real migration the repository has `extensions.refStorage=reftable` in config and a `reftable/` directory (paraphrased — no quote available because this is git's documented migration result, not repo code), so both arms of `scripts/lib/board-answer.sh:258-260` (quoted in Claim 4) refuse. The checks before it in `answer` go through git commands, not the ref files: `resolve_main` uses `git show-ref --verify --hash "refs/heads/$c"` (`scripts/lib/dev-cycle-read.sh:585`), `read_main` uses `git cat-file blob` (`scripts/lib/board-collect.sh:78`), and `wt_scan` uses `git worktree list --porcelain -z` and `git --git-dir="$d" symbolic-ref -q HEAD` (`scripts/lib/board-answer.sh:81,97`) plus a `-f "$d/HEAD"` test (`:93-95`); a reftable repository keeps a `HEAD` file for older gits (paraphrased — no quote available because this is recall of the reftable layout, not checkable here). `gitdir_link`, which lists `refs/heads/$MAIN` paths, runs after the reftable check (`:262`). So the trace reaches `:258-260` and the `refused` assertion at `:497` would match. Blocker: execution required on git ≥ 2.48 (Claim 1).

**Evidence:** `scripts/lib/board-answer.sh:212-262`, `scripts/lib/board-answer.sh:78-119`, `scripts/lib/dev-cycle-read.sh:575-588`, `scripts/lib/board-collect.sh:73-88`

---

## Claim 6: "Git makes them read-only"

**Location:** commit `dc231859` message, paragraph 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the loose object deleted at `test/scripts/build-loop-check.bats:319` under git 2.39.5; does not establish modes under other `core.sharedRepository` settings (the fixture sets none).

The old test's `rm` names the loose object as write-protected:

```
rm: remove write-protected regular file '.git/objects/59/cc49465bb18ac2c0a8c725d6a1f5cead255f7c'?
```
(`q429fc-r3/p2/tty-run.txt`)

**Evidence:** `q429fc-r3/p2/tty-run.txt` (cmd at Claim 9)

---

## Claim 7: "with a terminal on stdin `rm` asks "remove write-protected regular file?" and waits"

**Location:** commit `dc231859` message, paragraph 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers GNU rm without `-f` on a mode-444 file, stdin a pty vs not; "waits" is shown as a read of stdin (the pty here got EOF and answered no), not as an hours-long block on a live terminal.

```
## rm on read-only file, stdin a tty (script), no -f
rm: remove write-protected regular file 'ro.txt'? rm exit 0
-r--r--r-- 1 node node 2 Dec  8 18:59 ro.txt
## same, stdin not a tty
rm exit 0
ls: cannot access 'ro.txt': No such file or directory
```
(`q429fc-r3/p1/probe1.txt`; cmd `timeout 10 script -qec 'rm ro.txt; echo "rm exit $?"' /dev/null < /dev/null`, cwd `q429fc-r3/p1`, script exit 0, 2026-12-09T02:59:38Z.) With a tty, rm prompts and reads an answer (here EOF, so the file stays); without one it deletes silently.

**Evidence:** `q429fc-r3/p1/probe1.txt`

---

## Claim 8: "The run sat on the floor test for hours."

**Location:** commit `dc231859` message, paragraph 1
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers nothing beyond consistency: the floor test is the first of the four sites (`:319`); does not establish the host run's timing.

Needs the host run's log. Consistent with Claims 7 and 9: the floor test (`test/scripts/build-loop-check.bats:298`) holds the first object deletion (paraphrased — no quote available because this is about the host run's history, not code).

**Evidence:** `test/scripts/build-loop-check.bats:298-334`

---

## Claim 9: "Reproduced under `script` (a tty): the old test shows that prompt for the same object (59cc4946...) and fails, and the new one passes."

**Location:** commit `dc231859` message, paragraph 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the floor test at main and at dc231859 under a pty on git 2.39.5; does not establish that the other three sites' tests hang on the host (same mechanism, not separately run under a pty).

The object is `main:CLAUDE.md` after `printf 'Rules: @docs/a.md\n' > CLAUDE.md` (`test/scripts/build-loop-check.bats:299,318`), a deterministic blob: `59cc49465bb18ac2c0a8c725d6a1f5cead255f7c` (`q429fc-r3/p1/probe1.txt`). Under `script`, the main tree's test prints that prompt and fails; the HEAD tree's passes:

```
## old ...
 ✗ floor fails closed when main's walk fails, ...
   rm: remove write-protected regular file '.git/objects/59/cc49465bb18ac2c0a8c725d6a1f5cead255f7c'? want: scripts/other.sh: ...
1 test, 1 failure
exit 1
## new ...
 ✓ floor fails closed when main's walk fails, ...
1 test, 0 failures
exit 0
```

**Evidence:** `q429fc-r3/p2/tty-run.txt` (cmd per tree: `timeout 120 script -qec "bats -f 'floor fails closed when main' test/scripts/build-loop-check.bats" /dev/null < /dev/null`; cwd `q429fc-r3/p2/old` = `git archive main`, then `q429fc-r3/p2/new` = `git archive HEAD`; exits 1 and 0; 2026-12-09T02:59:50Z / 02:59:53Z)

---

## Claim 10: "It is now `rm -f` at all four sites."

**Location:** commit `dc231859` message, paragraph 1
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every plain `rm` of a `.git/objects` path in `test/scripts/build-loop-check.bats`; does not cover other test files (out of the diff) or object moves by `mv`, which do not prompt.

`git show main:test/scripts/build-loop-check.bats | grep -n 'rm "\.git/objects'` gives exactly four lines (319, 324, 636, 841); at HEAD the same lines read `rm -f ".git/objects/${o:0:2}/${o:2}"` and no plain `rm` of an object path remains (the other object-path lines, `:192,194,834,837`, use `mv`; paraphrased — no quote available because this is the result of greps over the whole file).

**Evidence:** `test/scripts/build-loop-check.bats:319`, `:324`, `:636`, `:841`

---

## Claim 11: "board.bats set extensions.refStorage=reftable in a format-0 repository."

**Location:** commit `dc231859` message, paragraph 2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers main's version of the test and its fixture; does not cover a host whose global or system config sets `init.defaultRefFormat` or `init.defaultObjectFormat` (setup pins `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` before `ident` replaces the global file with a `[user]`-only one).

Main's test ran `git -C "$a" config extensions.refStorage reftable` on a repo made by `git init -q -b "${2:-main}" "$r"` (`test/scripts/board.bats:43` and main's `:492`), which writes `repositoryformatversion = 0` by default (paraphrased — no quote available because this is git init's default, shown by 2.39 accepting the unknown extension in Claim 1's probe).

**Evidence:** `test/scripts/board.bats:14,41-52,291-296`, `git show main:test/scripts/board.bats` lines 486-493

---

## Claim 12: "git 2.55 refuses such a repository outright ("repo version is 0, but v1-only extension found"), so the test's own `git rev-parse` exited 128."

**Location:** commit `dc231859` message, paragraph 2
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the message text and exit code for a v1-only extension in a version-0 repo on git 2.39.5; does not establish 2.55's behaviour (host-only), and the refusal is not specific to 2.55 (it starts at 2.45).

Git 2.39 prints exactly this message and exits 128 for a v1-only extension it knows (Claim 1's probe). The `git rev-parse` is the one in `ans` (`BEFORE="$(git -C "$BATS_TEST_TMPDIR/$1" rev-parse main)"`, `test/scripts/board.bats:298`). Blocker: needs git ≥ 2.45; the host run is the evidence.

**Evidence:** `test/scripts/board.bats:298`, `q429fc-r3/p1/probe1.txt`

---

## Claim 13: "Where `git refs migrate` works (git 2.46+), the test now moves the refs to a reftable for real and back."

**Location:** commit `dc231859` message, paragraph 2
**Type:** Behavioral / Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the code path (Claim 2's quote) and that `refs migrate` first shipped in 2.46; does not establish that it "works" on this fixture from 2.46 (reflog limitation through 2.47, Claim 1) or that the round trip succeeds on 2.55.

The conditional "where it works" matches the dry-run guard; the "(git 2.46+)" gloss carries the same imprecision as Claim 1: on 2.46–2.47 `refs migrate` refuses repos with reflogs, and this fixture has them. Tighten to "(git 2.48+ for this fixture)" or drop the version.

**Evidence:** `test/scripts/board.bats:495-498`, `q429fc-r3/p2/probe2.txt`, https://git-scm.com/docs/git-refs/2.46.0

---

## Claim 14: "An older git keeps the config-only fixture."

**Location:** commit `dc231859` message, paragraph 2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git 2.39.5 (no `refs` subcommand, so the else branch runs); does not establish that the fixture passes on 2.45–2.47, which also keep it and fail (stated by the next sentence, Claim 15).

`git refs migrate --ref-format=reftable --dry-run` on 2.39 prints `git: 'refs' is not a git command` and exits 1 (`q429fc-r3/p1/probe1.txt`), so `:499-503` runs; `ok 27` in the gate.

**Evidence:** `test/scripts/board.bats:499-503`, `q429fc-r3/p1/probe1.txt`, `q429fc-r3/gate-board.txt:28`

---

## Claim 15: "A git that can do neither still fails the test; nothing skips."

**Location:** commit `dc231859` message, paragraph 2
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the absence of any `skip` in the changed block and the failure route on a git that refuses the extension but cannot migrate; does not establish which assertion fails first on such a git (not runnable here).

The block has no `skip` (`test/scripts/board.bats:492-506`). In the else branch on such a git, `ans` (`:298`) runs `git rev-parse main` in a repo git refuses; `refused` then requires `NOT WRITTEN to alpha: the repository keeps its refs in a reftable` (`:301`), which the board cannot print once `git rev-parse --git-dir` fails at `scripts/lib/board-answer.sh:226` ("not a git repository here"), so the test fails either at the assignment or at `refused` (paraphrased — no quote available because the exact failing line depends on bats' errexit handling inside `ans`, not run here).

**Evidence:** `test/scripts/board.bats:298-302`, `test/scripts/board.bats:492-506`, `scripts/lib/board-answer.sh:226`

---

## Claim 16: "Here (git 2.39.5): build-loop-check.bats 1..100 and board.bats 1..74 with 0 not ok, and hermeticity-lint passes."

**Location:** commit `dc231859` message, paragraph 3
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both suites and the lint at dc231859 on git 2.39.5 in this container; does not establish the host result.

Plan lines and counts: `1..100`, 100 `ok`, 0 `not ok`, exit 0 (`gate-blc.txt`); `1..74`, 74 `ok`, 0 `not ok`, exit 0 (`gate-board.txt`); `bats --count` over both = 174. Lint: `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.`, exit 0 (`gate-lint.txt`).

**Evidence:** `q429fc-r3/count.txt`, `q429fc-r3/gate-blc.txt`, `q429fc-r3/gate-board.txt`, `q429fc-r3/gate-lint.txt` (cmds: `bats --jobs 4 test/scripts/build-loop-check.bats`, `bats --jobs 4 test/scripts/board.bats`, `scripts/hermeticity-lint --root .`, each under `timeout`; cwd `/workspace/.worktrees/wt-q429-fixes`; exits 0/0/0; started 2026-12-09T02:59Z, lint finished 2026-12-09T03:02:14Z)

---

## Claim 17a: "Neither is a confinement effect" (the rm hang)

**Location:** commit `dc231859` message, paragraph 0
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rm prompt, reproduced with no bwrap; does not establish why the host run had a terminal on stdin.

Claim 9's reproduction ran without any confinement wrapper (`script` + `bats` only).

**Evidence:** `q429fc-r3/p2/tty-run.txt`

---

## Claim 17b: "Neither is a confinement effect" (the reftable refusal)

**Location:** commit `dc231859` message, paragraph 0
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the version mechanism (Claim 1's probe) as a sufficient cause; does not establish the host's behaviour without bwrap.

The refusal follows from git's version-0 extension rule alone (Claim 1), which needs no confinement; confirming it needs git ≥ 2.45 run unconfined on the host.

**Evidence:** `q429fc-r3/p1/probe1.txt`

---

## Claim 18: "The refs-migrate path does not run here, so the host's next run of board.bats checks it."

**Location:** commit `dc231859` message, paragraph 3
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that 2.39.5 has no `refs` subcommand; does not establish that the host's git takes the migrate branch rather than the else branch (it should on 2.55, Claim 1).

`git: 'refs' is not a git command` (`q429fc-r3/p1/probe1.txt`).

**Evidence:** `q429fc-r3/p1/probe1.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 1** (`test/scripts/board.bats:492-493`): "(2.46+)" overstates; for this fixture (reflogs) `refs migrate` works from about 2.48; the refusal itself starts at 2.45.
- **Claim 3** (`test/scripts/board.bats:494`): "an older git" holds only before 2.45; 2.45–2.47 take the else branch and fail.
- **Claim 13** (commit message): same "(git 2.46+)" gloss as Claim 1.

### Unverifiable
- **Claim 2** (`test/scripts/board.bats:493-494`): needs a host run on git ≥ 2.48; watch the `mkdir .git/reftable` at `:504` after the migration back.
- **Claim 5** (`test/scripts/board.bats:495-498`): migrate branch reaching the reftable refusal; static trace says yes, needs the host run.
- **Claim 8** (commit message): host run timing; needs the host log.
- **Claim 12** (commit message): 2.55's refusal; the message and exit code are confirmed on 2.39 for `objectFormat`.
- **Claim 17b** (commit message): needs an unconfined host run.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-q429-fixes/docs/reviews/code-fact-check-report-r3.md, structured per the code-fact-check skill, with `Commit: dc231859` as its first line.
- Answered: yes — all named claims checked; rm, gate and else-branch claims executed; migrate-path claims Unverifiable (git 2.39).
- Out of scope: running the migrate branch (needs git ≥ 2.46/2.48); execution logs kept in the scratch dir, not docs/reviews/execution-logs/, because only this report may be written.
- Escalate: the host run should confirm the migrate branch passes on 2.55; the "(2.46+)" glosses (Claims 1, 3, 13) are for the author to tighten; git 2.45–2.47 fail this test by design of the else branch.
- Decisions I made: overwrote the tracked stale r3 report (its first line was `Commit: 824f2d66`); treated the git 2.45/2.48 version facts as web/recall-sourced and kept the verdicts on them at Mostly accurate rather than Incorrect.
