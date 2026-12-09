Commit: dc231859

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-q429-fixes (branch fix/q429-host-test-fixes)
**Scope:** branch diff main...HEAD (test/scripts/board.bats, test/scripts/build-loop-check.bats) plus the message of commit dc231859; check under test read in scripts/lib/board-answer.sh
**Checked:** 2026-12-08
**Total claims checked:** 18
**Summary:** 10 verified, 2 mostly accurate, 0 stale, 0 incorrect, 6 unverifiable

Container git is 2.39.5 (no `git refs`, no network). Execution logs are in the reviewer's scratch dir, `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r1/logs/` (abbreviated `LOGS/` below). Statements about git 2.45 to 2.55 that come from memory of git's sources are marked as recollection; none could be checked against source or docs here. The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) has no entry that matches these claims.

---

## Claim 1a: "A git that can migrate refs (2.46+) also refuses a format-0 repository that names the reftable extension"

**Location:** `test/scripts/board.bats:492-493`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the refusal mechanism as seen on git 2.39 for a v1-only extension git knows about; does not establish that git 2.46+ treats `refStorage` as v1-only, or the exact version where that started.
**Legibility-target:** for-orchestrator-synthesis

On git 2.39, a format-0 repository that sets an extension git knows to be v1-only (`objectformat`) is refused with the message and exit code the commit quotes. 2.39 accepts `extensions.refStorage` because it does not know that extension (from `LOGS/git239-ext.txt`):

```
== v0 + extensions.refStorage=reftable, rev-parse
.git
exit=0
== v0 + extensions.objectformat=sha1 (known v1-only ext in 2.39)
fatal: repo version is 0, but v1-only extension found:
	objectformat
exit=128
```

The claim therefore holds if newer git handles `refstorage` as a v1-only extension. My recollection of `setup.c` is that `refstorage` sits in `handle_extension` (v1-only) from git 2.45, when reftable landed. If so, the refusal starts at 2.45, one release before `git refs` exists. That is unverified (paraphrased — no quote available because the git 2.45+ sources are not in the container and there is no network). It needs a run on git 2.45+ or a read of `setup.c` at v2.45.0.

**Evidence:** `test/scripts/board.bats:492-494`, LOGS/git239-ext.txt (command: `git config extensions.objectformat sha1; git rev-parse --git-dir`, and the same with `extensions.refStorage reftable`, cwd `LOGS/../probe/v`, exits 128 and 0, 2026-12-09T02:59:52Z)

---

## Claim 1b: "so there the refs move to a reftable for real; an older git takes the extension in config as it is"

**Location:** `test/scripts/board.bats:493-495`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers which branch runs and what it does on git 2.39 (executed) and how the branch is selected (static); does not establish behavior on gits 2.45 to 2.47, which can be neither "older" in this sense nor able to migrate this fixture.
**Legibility-target:** for-author

The branch is not picked by version. It is picked by whether a dry run succeeds on this fixture:

```bash
# test/scripts/board.bats:495
    if git -C "$a" refs migrate --ref-format=reftable --dry-run > /dev/null 2>&1; then
```

On 2.39 the dry run fails (`git: 'refs' is not a git command`, exit 1, `LOGS/git239-ext.txt`), so the else branch runs and the config is accepted as is. That part is right, and test 27 passes here (`LOGS/board.tap:31`).

The comment's version boundary is imprecise in two ways, both from recollection and not verified (paraphrased — no quote available because git 2.45 to 2.48 sources are not in the container):

- git 2.45 refuses the config-only fixture but has no `git refs`.
- In git 2.46 and 2.47, `repo_migrate_ref_storage_format` refuses any repository that has reflogs ("migrating reflogs is not supported yet"). Reflog migration came in 2.48.

The fixture does have reflogs: a fixture-shaped repo has `.git/logs/refs/heads/main` and `work` (executed, `git init -q -b main rl; … commit; checkout -b work; ls .git/logs/refs/heads/` → `main work`). So on 2.45 to 2.47 the dry run likely fails, the "older git" branch runs, and git refuses the config, so the test fails. The commit message names this case ("A git that can do neither still fails"), but the comment implies that every 2.46+ git takes the migrate path. A more precise wording: "a git whose `refs migrate --dry-run` succeeds here (2.48+ for a repo with reflogs)". This does not matter on the owner's host (2.55).

**Evidence:** `test/scripts/board.bats:492-503`, LOGS/git239-ext.txt, LOGS/board.tap

---

## Claim 2: "The Q-429 run on the owner's host (bwrap, git 2.55.0) showed both." / "The run sat on the floor test for hours."

**Location:** commit dc231859 message:3, :8-9
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing beyond plausibility; does not establish what the host run printed or how long it ran.
**Legibility-target:** for-orchestrator-synthesis

These are observations from a host run that the container cannot see (paraphrased — no quote available because the claim is about an external run's logs, which are not in this repo or scratch). Claim 5's executed reproduction (rm waits on a held-open tty) makes the "hours" stall mechanism consistent. Verifying it needs the Q-429 host run log.

**Evidence:** commit dc231859 message:3-9

---

## Claim 3a: "Neither is a confinement effect." (the rm prompt)

**Location:** commit dc231859 message:3-4
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rm prompt: it reproduces with no bwrap, only a tty; does not establish anything about bwrap's own tty handling on the host.
**Legibility-target:** for-orchestrator-synthesis

The old floor test fails under `script` in this container, which has no bwrap, with the same prompt (Claim 7, `LOGS/old-floor-under-script.txt`). The cause is the terminal, not confinement.

**Evidence:** LOGS/old-floor-under-script.txt, LOGS/rm-tty.txt

---

## Claim 3b: "Neither is a confinement effect." (the reftable refusal)

**Location:** commit dc231859 message:3-4
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the reasoning that the failure depends on git version; does not establish the host's actual failure output.
**Legibility-target:** for-orchestrator-synthesis

The refusal comes from git's repository-format check (Claim 1a mechanism), which does not depend on confinement (paraphrased — no quote available because the host run's output is not available and git 2.55 cannot run here). Verifying it needs the host's board.bats output for test 27.

**Evidence:** LOGS/git239-ext.txt

---

## Claim 4: "Git makes them read-only"

**Location:** commit dc231859 message:6-7
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers loose object files written by `git add` on git 2.39; does not establish modes on other platforms or under an unusual umask/core.sharedRepository.
**Legibility-target:** for-orchestrator-synthesis

Command `git init -q r; echo x > f; git add f; ls -l .git/objects/58/7be6…` (cwd `LOGS/../probe`, 2026-12-09T02:59Z, exit 0) printed:

```
-r--r--r-- 1 node node 17 Dec  8 18:59 .git/objects/58/7be6b4c3f93f93c489c0111bba5596147a26cb
```

**Evidence:** probe output above (run interactively; copies of the object were used in LOGS/rm-tty.txt)

---

## Claim 5: "with a terminal on stdin `rm` asks "remove write-protected regular file?" and waits"

**Location:** commit dc231859 message:7-8
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU rm in this container, with and without a pty; does not establish the host's rm build (likely also GNU coreutils).
**Legibility-target:** for-orchestrator-synthesis

From `LOGS/rm-tty.txt` (started 2026-12-09T02:59:26Z, cwd `LOGS/../probe/r`):

```
== plain rm, no tty (stdin /dev/null)
exit=0 exists=no
== plain rm under script (pty), stdin EOF
rm: remove write-protected regular file '…/probe/c2'? exit=0 exists=yes
== plain rm under script, stdin held open (sleep pipe)
rm: remove write-protected regular file '…/probe/c3'?
Session terminated, killing shell... ...killed.
exit= exists=yes
== rm -f under script
exit=0 exists=no
```

Without a tty, rm deletes the file silently. With a tty and stdin held open, it waits until `timeout 5` kills it. With a tty and EOF on stdin, it treats the EOF as "no" and keeps the file. `rm -f` deletes the file in every case.

**Evidence:** LOGS/rm-tty.txt (commands: `rm FILE < /dev/null`; `script -qec "rm FILE" /dev/null < /dev/null`; `(sleep 8) | timeout 5 script -qec "rm FILE" /dev/null`; `script -qec "rm -f FILE" /dev/null`)

---

## Claim 6: "It is now `rm -f` at all four sites."

**Location:** commit dc231859 message:9
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `rm` of a `.git/objects` path in build-loop-check.bats and a grep of `test/`; does not establish that other read-only files (outside object stores) elsewhere are removed safely.
**Legibility-target:** for-orchestrator-synthesis

main's tree has exactly four plain-`rm` object sites, at `test/scripts/build-loop-check.bats:319, :324, :636, :841` (grep of `git archive main`). HEAD has all four as `rm -f` (for example `:319` `rm -f ".git/objects/${o:0:2}/${o:2}"`). A grep of `test/` for `rm` without `-f` near `objects` finds only `test/cc-push.bats:254` `rm "$T/co/.git/objects/info/http-alternates"`. That is a file the test wrote, not a git object, so git does not make it read-only (paraphrased — no quote available because this is an inference from the grep result, not from a file mode check). The `mv` sites (`build-loop-check.bats:192,194,834,837`) do not prompt: a read-only source does not trigger mv's prompt, and their destinations do not exist (paraphrased — no quote available because this is GNU mv semantics, not repo code).

**Evidence:** `test/scripts/build-loop-check.bats:319`, `:324`, `:636`, `:841`, `test/cc-push.bats:254`

---

## Claim 7: "Reproduced under `script` (a tty): the old test shows that prompt for the same object (59cc4946...) and fails, and the new one passes."

**Location:** commit dc231859 message:9-11
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the floor test (first rm site) on main's tree and at HEAD under a pty with EOF stdin; does not establish that the other three sites were reproduced under a tty.
**Legibility-target:** for-orchestrator-synthesis

`printf 'Rules: @docs/a.md\n' | git hash-object --stdin` → `59cc49465bb18ac2c0a8c725d6a1f5cead255f7c`, the CLAUDE.md blob the floor test writes at `test/scripts/build-loop-check.bats:299` and deletes at `:318-319`.

On main's tree (`git archive main`, f975ba97, cwd `LOGS/../oldtree`, 2026-12-09T02:59:59Z), `script -qec "bats -f 'floor fails closed when main' test/scripts/build-loop-check.bats" /dev/null < /dev/null` exited 1 with:

```
rm: remove write-protected regular file '.git/objects/59/cc49465bb18ac2c0a8c725d6a1f5cead255f7c'? want: scripts/other.sh: the default branch's instruction files could not be walked …
1 test, 1 failure
```

At HEAD (cwd the worktree, 2026-12-09T03:00:07Z) the same command exited 0: `1 test, 0 failures`.

**Evidence:** LOGS/old-floor-under-script.txt, LOGS/new-floor-under-script.txt, `test/scripts/build-loop-check.bats:299-321`

---

## Claim 8: "git 2.55 refuses such a repository outright ("repo version is 0, but v1-only extension found"), so the test's own `git rev-parse` exited 128."

**Location:** commit dc231859 message:12-14
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the message text and exit code of git's format check for a known v1-only extension (on 2.39); does not establish git 2.55's behavior for `refStorage`.
**Legibility-target:** for-orchestrator-synthesis

The quoted message is git's own wording. On 2.39 it is produced for `objectformat` with exit 128, and the git binary carries both singular and plural forms (`strings` → `repo version is 0, but v1-only extension found:`; `LOGS/git239-ext.txt`). The test's own `git rev-parse` is `ans`'s `BEFORE="$(git -C "$BATS_TEST_TMPDIR/$1" rev-parse main)"` (`test/scripts/board.bats:298`). It needs git 2.55 to confirm (blocker: container git is 2.39.5, no network).

**Evidence:** LOGS/git239-ext.txt, `test/scripts/board.bats:298`

---

## Claim 9: "Where `git refs migrate` works (git 2.46+)" (with `--dry-run`)

**Location:** commit dc231859 message:15
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers only that 2.39 lacks the command; does not establish the version that added `refs migrate` / `--dry-run`, or what it refuses.
**Legibility-target:** for-orchestrator-synthesis

On 2.39, `git refs migrate --ref-format=reftable --dry-run` prints `git: 'refs' is not a git command` and exits 1 (`LOGS/git239-ext.txt`). From recollection, unverified: `git refs migrate`, including `--dry-run`, first shipped in 2.46.0, but it refused repositories with reflogs until 2.48 (paraphrased — no quote available because git's release notes and sources past 2.39 are not in the container). "Works" therefore means 2.48+ for this fixture (see Claim 1b). It needs git's `Documentation/RelNotes/2.46.0.txt` and `2.48.0.txt`.

**Evidence:** LOGS/git239-ext.txt

---

## Claim 10: "the test now moves the refs to a reftable for real and back" (and the refusal it then checks is the reftable one)

**Location:** commit dc231859 message:15-16; `test/scripts/board.bats:495-498`, `:504-506`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a static trace of board-answer.sh's checks against a reftable-backed repo; does not establish the git 2.55 on-disk results that the trace relies on, and does not exercise the `extensions.refStorage` conjunct on its own.
**Legibility-target:** for-author

The check under test refuses if either conjunct is true:

```bash
# scripts/lib/board-answer.sh:258-260
  x="$(git config --get extensions.refStorage || true)"
  [[ -z "$x" || "$x" == files ]] && [[ ! -e "$(git rev-parse --path-format=absolute --git-common-dir)/reftable" ]] \
    || nope "the repository keeps its refs in a reftable, which the board does not write"
```

After a real migration both are true. As far as I can trace, the checks that run earlier in `answer()` (`board-answer.sh:213-255`: `rev-parse --git-dir`, `resolve_main`'s `show-ref --verify`, `read_main`'s `cat-file`, `wt_scan`'s `worktree list`/`symbolic-ref` and `-f "$d/HEAD"`) all go through git or regular files that a reftable repo still has, so they should not refuse first. That trace rests on git 2.55's on-disk layout and is not confirmed (paraphrased — no quote available because git 2.55's layout cannot be produced or read here).

Three host-dependent points, all from recollection of git's `refs.c`/`setup.c`, unverified:

- **Migrate back.** The migration back to files must remove `.git/reftable` and unset `extensions.refStorage`. Otherwise `mkdir "$a/.git/reftable"` at `board.bats:504` fails, or the next `refused` passes for the wrong reason. My recollection is that `initialize_repository_version(..., reinit=1)` unsets the extension and the old backend's `remove_on_disk` removes the directory.
- **Conjunct coverage.** On the migrate branch, both conjuncts are true at once. Deleting the `extensions.refStorage` test from `board-answer.sh:258-259` would still pass on 2.48+, because the directory conjunct refuses alone. Only the else branch (older git) covers the config conjunct by itself.
- **Dry-run side effect.** A successful `--dry-run` writes its result under `.git/ref_migration.XXXXXX` and leaves it there. It is not at `.git/reftable`, so it should not affect the check or the later steps.

It needs the host's board.bats run on git 2.55, which the commit already names.

**Evidence:** `scripts/lib/board-answer.sh:213-260`, `scripts/lib/board-answer.sh:78-111`, `scripts/lib/dev-cycle-read.sh:575-596`, `scripts/lib/board-collect.sh:73-85`, `test/scripts/board.bats:495-506`

---

## Claim 11: "An older git keeps the config-only fixture." (and still exercises board-answer.sh's reftable refusal)

**Location:** commit dc231859 message:16-17; `test/scripts/board.bats:499-503`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39: the else branch runs, refuses through the config conjunct, and then the `mkdir` step refuses through the directory conjunct; does not establish 2.45 to 2.47 (Claim 1b).
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/scripts/board.bats:499-506
    else
        git -C "$a" config extensions.refStorage reftable
        ans alpha Q-001 x; refused alpha "the repository keeps its refs in a reftable"
        git -C "$a" config --unset extensions.refStorage
    fi
    mkdir "$a/.git/reftable"
    ans alpha Q-001 x; refused alpha "the repository keeps its refs in a reftable"
    rm -r "$a/.git/reftable"
```

At the first `refused`, only `extensions.refStorage` is set, so the refusal comes from the config conjunct (`board-answer.sh:258-260`). At the second, only the directory exists. `refused` (`board.bats:300-302`) checks the message and that main did not move. The full board.bats run here reports `ok 27 repository shapes the checks do not model refuse: … a reftable, config hooks` (`LOGS/board.tap:31`).

**Evidence:** `test/scripts/board.bats:487-506`, `scripts/lib/board-answer.sh:258-260`, LOGS/board.tap

---

## Claim 12: "A git that can do neither still fails the test; nothing skips."

**Location:** commit dc231859 message:17
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the test's control flow (no `skip`; a 128 from `ans`'s rev-parse fails the test); does not establish which git versions are in that set.
**Legibility-target:** for-orchestrator-synthesis

`grep -n skip test/scripts/board.bats` finds only test names and output text, with no `skip` command (paraphrased — no quote available because the claim is about absence). On such a git, the else branch sets the config and then `ans` runs `BEFORE="$(git -C … rev-parse main)"` (`board.bats:298`). That fails with 128 (Claim 8 mechanism), and bats' errexit fails the test. If execution continued, `refused` would also fail, because main's sha differs from the empty `BEFORE`.

**Evidence:** `test/scripts/board.bats:298-302`, `:499-503`

---

## Claim 13a: "build-loop-check.bats 1..100 … with 0 not ok"

**Location:** commit dc231859 message:19-20
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one full run at HEAD on git 2.39 with no tty; does not establish a run under a tty or on the host.
**Legibility-target:** for-orchestrator-synthesis

Command: `TMPDIR=LOGS/../bt timeout 1500 bats test/scripts/build-loop-check.bats`, cwd the worktree at dc231859, started 2026-12-09T02:59:45Z, finished 03:04:07Z, exit 0. Result: `1..100`, 100 ok, 0 not ok.

**Evidence:** LOGS/build-loop-check.tap, LOGS/gates-meta.txt

---

## Claim 13b: "board.bats 1..74 with 0 not ok"

**Location:** commit dc231859 message:19-20
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one full run plus reruns of the failing test at HEAD and on main; does not establish what makes test 24 fail intermittently.
**Legibility-target:** for-author

The same parallel run (cwd the worktree, 2026-12-09T02:59:45Z) exited 1: `1..74`, 73 ok, and one failure:

```
not ok 24 a symlink in the git directory refuses the write, and nothing lands through it
#   `ls -lR "$BATS_TEST_TMPDIR/out" | cmp -s - "$BATS_TEST_TMPDIR/out.before" || { echo "$k: a write landed outside"; false; }' failed
# fanout: a write landed outside
```

Test 24 is outside the diff, and the diff's test 27 passed. Rerun alone, test 24 passed 3 of 3 times at HEAD and once on main's tree (`LOGS/board-t24-rerun.txt`, 2026-12-09T03:04:18Z, all exit 0). The "0 not ok" figure is reproducible but not guaranteed: test 24 fails intermittently here, most likely under load. It ran alongside build-loop-check.bats and hermeticity-lint. The cause is not diagnosed.

**Evidence:** LOGS/board.tap, LOGS/board-t24-rerun.txt, `test/scripts/board.bats:440-449`

---

## Claim 13c: "hermeticity-lint passes"

**Location:** commit dc231859 message:20
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `scripts/hermeticity-lint --root .` at HEAD; does not establish confinement ground truth (`scripts/confine-tests.sh`), which the lint itself says it is not.
**Legibility-target:** for-orchestrator-synthesis

Command `timeout 300 scripts/hermeticity-lint --root .`, cwd the worktree, 2026-12-09T02:59:45Z, exit 0: `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.`

**Evidence:** LOGS/hermeticity-lint.txt

---

## Claim 14: "The refs-migrate path does not run here, so the host's next run of board.bats checks it."

**Location:** commit dc231859 message:20-21
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that git 2.39 takes the else branch; does not establish that the host run will in fact cover the migrate branch (true only if the host's git dry-run succeeds, Claim 9).
**Legibility-target:** for-orchestrator-synthesis

`git refs migrate … --dry-run` exits 1 on 2.39 (`git: 'refs' is not a git command`, `LOGS/git239-ext.txt`), so the `if` at `test/scripts/board.bats:495` is false here.

**Evidence:** LOGS/git239-ext.txt, `test/scripts/board.bats:495`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 1b** (`test/scripts/board.bats:492-494`): the branch is picked by a dry-run on this fixture, not by version. Gits 2.45 to 2.47 (recollection: no `git refs` in 2.45; reflogs not migratable until 2.48) take the "older git" branch and fail. Reword as "a git whose `refs migrate --dry-run` succeeds here".
- **Claim 13b** (commit message:19-20): board.bats "0 not ok" did not hold on one full run here. Test 24 (symlink fan-out, not in the diff) failed once and then passed 4 of 4 reruns. It is intermittent and the cause is undiagnosed.

### Unverifiable
- **Claim 1a** (`test/scripts/board.bats:492-493`): needs git 2.45+ to confirm that `refStorage` is v1-only. The refusal likely starts at 2.45, not 2.46.
- **Claim 2** (message:3, :8-9): needs the Q-429 host run log.
- **Claim 3b** (message:3-4): needs the host's board.bats output.
- **Claim 8** (message:12-14): needs git 2.55. The message text and the 128 match git's format check on 2.39.
- **Claim 9** (message:15): needs git's 2.46/2.48 release notes. For a repo with reflogs, migrate likely works from 2.48.
- **Claim 10** (message:15-16): needs a host run. Even there, the migrate branch cannot catch a regression that drops the `extensions.refStorage` conjunct, because the directory conjunct refuses on its own.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-q429-fixes/docs/reviews/code-fact-check-report-r1.md, structured per the code-fact-check skill, with `Commit: dc231859` as its first line.
- Answered: yes. All requested claims are verdicted, and the rm/tty, 59cc4946, four-site, gate and old-git paths were executed. The git 2.45 to 2.55 claims are Unverifiable (no newer git, no network).
- Out of scope: diagnosing the intermittent board.bats test 24 failure (not in the diff); editing any file but this report (so no hallucination-log update, and none was needed).
- Escalate: (1) the test 24 flake, as a possible gate-figure caveat or roadmap item; (2) the host run should confirm the migrate path, and whether `.git/reftable` is gone after migrating back; (3) consider whether the 2.45 to 2.47 failure window matters.
- Decisions I made: treated the commit message lines as claim locations (`message:N`); gave the version-range recollections in prose rather than as verdicts, keeping those claims Unverifiable.
