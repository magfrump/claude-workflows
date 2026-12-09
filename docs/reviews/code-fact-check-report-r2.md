Commit: dc231859

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-q429-fixes (branch fix/q429-host-test-fixes)
**Scope:** branch diff main...HEAD (test/scripts/board.bats, test/scripts/build-loop-check.bats) plus commit message dc231859; the check under test, scripts/lib/board-answer.sh, read for the refusal claims
**Checked:** 2026-12-08
**Total claims checked:** 15
**Summary:** 8 verified, 2 mostly accurate, 0 stale, 0 incorrect, 5 unverifiable

Container git is 2.39.5; the host has 2.55.0. Every claim about git 2.45+ behaviour (refStorage, `git refs migrate`) is reasoned from git's documentation and history as I know it, not from source on disk (there is no git source here and no network), and is marked Unverifiable. Execution logs are in the scratch dir `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/` (I was told to edit no file but this report, so they are not copied under `docs/reviews/execution-logs/`).

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The one relevant entry, "read off the lib function without reading its caller" (2026-11-25), is why Claims 13 and 15 read `answer()` from its top to the reftable check, not just the check.

---

## Claim 1: "Git makes them read-only, so with a terminal on stdin `rm` asks "remove write-protected regular file?" and waits."

**Location:** commit dc231859 message, first bullet
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU coreutils 9.1 `rm` on a git 2.39 loose object (mode 0444): with a tty on stdin it prompts, without one it deletes silently, and `-f` deletes without a prompt. It does not establish the host's coreutils version or that the host's bats run had a tty on stdin. The "waits" part is inferred from `rm` reading the tty: my probe fed the tty EOF, so `rm` read a "no" and returned instead of blocking.
**Legibility-target:** for-orchestrator-synthesis

Probe `rmprobe.sh`, cwd `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2`, 2026-12-09T02:58:42Z, exit 0. The object git wrote:

```
-r--r--r-- 1 node node 34 Dec  8 18:58 .git/objects/59/cc49465bb18ac2c0a8c725d6a1f5cead255f7c
```

Plain `rm` under `script -qec` (a pty) printed:

```
rm: remove write-protected regular file '.git/objects/59/cc49465bb18ac2c0a8c725d6a1f5cead255f7c'?
```

and the file was still there afterwards. `rm -f` under the same pty removed it with no output. Plain `rm` with stdin not a tty removed it silently (exit 0, no output).

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/rmprobe.sh`, `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/rmprobe.out`, `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/rm-plain-tty.txt`

---

## Claim 2: "The run sat on the floor test for hours."

**Location:** commit dc231859 message, first bullet
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the hang mechanism exists and that the floor test is the first of the four sites (`test/scripts/build-loop-check.bats:298-319`). It does not establish the host run's duration or which test it stopped on; that needs the host's run log.
**Legibility-target:** for-orchestrator-synthesis

The first fixed site is in the test named "floor fails closed when main's walk fails…": `build-loop-check.bats:319` `rm -f ".git/objects/${o:0:2}/${o:2}"`. Whether the host run sat there for hours is a fact about the host's run (paraphrased — no quote available because the evidence is the host's log, which is not in this container).

**Evidence:** `test/scripts/build-loop-check.bats:298-319`

---

## Claim 3: "It is now `rm -f` at all four sites."

**Location:** commit dc231859 message, first bullet
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every plain `rm` of a `.git/objects/` path in build-loop-check.bats on main (exactly four) and every `rm` of an object path under `test/` at HEAD. It does not cover `mv` of objects (`:834`, `:837`, which move rather than delete and never prompt) or `rm` of other files in fixture repos.
**Legibility-target:** for-orchestrator-synthesis

`git show main:test/scripts/build-loop-check.bats | rg -n 'rm "\.git/objects'` finds exactly four sites: 319, 324, 636 and 841. At HEAD each one reads `rm -f ".git/objects/${o:0:2}/${o:2}"` (`build-loop-check.bats:319`, `:324`, `:636`, `:841`). Across `test/`, the only other object deletions already use `-f`: `test/scripts/dev-cycle.bats:1764` and `test/scripts/dev-cycle-landings.bats:130` (`rm -f ".git/objects/${t:0:2}/${t:2}"`). `test/cc-push.bats:254` removes `objects/info/http-alternates`, which the test wrote itself and which is not a read-only object.

**Evidence:** `test/scripts/build-loop-check.bats:319`, `:324`, `:636`, `:841`; `test/scripts/dev-cycle.bats:1764`; `test/scripts/dev-cycle-landings.bats:130`; `test/cc-push.bats:254`

---

## Claim 4: "Reproduced under `script` (a tty): the old test shows that prompt for the same object (59cc4946...) and fails, and the new one passes."

**Location:** commit dc231859 message, first bullet
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's and HEAD's versions of the floor test run under `script` with stdin a pty fed EOF, on git 2.39 and coreutils 9.1. It does not establish the same output on the host, though the blob id depends only on the file's content.
**Legibility-target:** for-orchestrator-synthesis

59cc4946 is the blob of the test's CLAUDE.md, `printf 'Rules: @docs/a.md\n' > CLAUDE.md` (`build-loop-check.bats:299`), which the test does not rewrite before `:318`. `printf 'Rules: @docs/a.md\n' | git hash-object --stdin` gives `59cc49465bb18ac2c0a8c725d6a1f5cead255f7c`.

Probe `oldtest.sh`: `git archive main` and `git archive HEAD` were unpacked into the scratch dir, and in each copy I ran `script -qec 'bats --tap -f "floor fails closed when main" test/scripts/build-loop-check.bats' /dev/null < /dev/null`. Cwd was `…/q429fc-r2/old` and `…/q429fc-r2/new`, at 2026-12-09T03:07:15Z and 03:07:18Z. Old: exit 1, `not ok 1`, with
`# rm: remove write-protected regular file '.git/objects/59/cc49465bb18ac2c0a8c725d6a1f5cead255f7c'? want: scripts/other.sh: …`. New: exit 0, `ok 1`.

**Evidence:** `test/scripts/build-loop-check.bats:299`, `:318-321`; `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/oldtest.sh`, `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/floor-old.txt`, `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/floor-new.txt`

---

## Claim 5: "git 2.55 refuses such a repository outright ("repo version is 0, but v1-only extension found"), so the test's own `git rev-parse` exited 128."

**Location:** commit dc231859 message, second bullet
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the mechanism on git 2.39: the quoted message exists, a v1-only extension that git knows makes a format-0 repo fatal with exit 128, and `refStorage` is ignored there because 2.39 does not know it. It does not establish that 2.55 counts `refStorage` as v1-only. That needs a host run (`git -c … rev-parse` in a format-0 repo with `extensions.refStorage=reftable`) or git's `setup.c`.
**Legibility-target:** for-orchestrator-synthesis

Probe `extprobe.sh`, cwd `…/q429fc-r2`, 2026-12-09T03:06:05Z, exit 0. Results:
- format 0 with `extensions.refStorage reftable`: `rev-parse exit=0`
- format 0 with `extensions.objectFormat sha1`: `fatal: repo version is 0, but v1-only extension found:` / `objectformat`, then `exit=128`

The git 2.39 binary has the message string but no `refstorage` string (`grep -a -c -i refstorage` gives 0). As I know git's history (paraphrased — no quote available because there is no git source or network here), `extensions.refStorage` came in 2.45 with the reftable backend and was registered as a v1-only extension, so 2.45 and later take the fatal path that `objectFormat` takes above. The quoted text matches the 2.39 message's prefix.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/extprobe.sh`, `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/extprobe.out`

---

## Claim 6: "Where `git refs migrate` works (git 2.46+), the test now moves the refs to a reftable for real and back."

**Location:** commit dc231859 message, second bullet; `test/scripts/board.bats:495-498`
**Type:** Behavioral / Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The code does gate on a `--dry-run` probe, then migrate to reftable, then back to files, and this half is Verified by reading `board.bats:495-498`. Unverifiable: that `git refs migrate` with `--dry-run` first shipped in 2.46, and that it works on *this* fixture for every version from 2.46 up.
**Legibility-target:** for-orchestrator-synthesis

The code:

```bash
# test/scripts/board.bats:495-498
if git -C "$a" refs migrate --ref-format=reftable --dry-run > /dev/null 2>&1; then
    git -C "$a" refs migrate --ref-format=reftable
    ans alpha Q-001 x; refused alpha "the repository keeps its refs in a reftable"
    git -C "$a" refs migrate --ref-format=files
```

On 2.39 the probe fails (`refs migrate --dry-run on 2.39: exit=1`, extprobe.out), so the migrate branch is not taken here.

From git's release history, paraphrased (no quote available because there is no git source or network here): `git refs migrate`, with `--ref-format` and `--dry-run`, first shipped in 2.46. I recall, at lower confidence, that 2.46 and 2.47 refused to migrate a repository that has reflogs, and that reflog migration came in 2.48. The `alpha` fixture is a non-bare repo that has been committed to and branched (`board.bats:41-52`, `:291`), so it has reflogs. If that recollection holds, 2.46 and 2.47 fail the dry-run and take the else branch, where Claim 5's mechanism makes them fail the test. So "works (git 2.46+)" would be true only from 2.48 for this fixture. That does not change the host's result (2.55).

**Evidence:** `test/scripts/board.bats:41-52`, `:291`, `:495-498`; `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/extprobe.out`

---

## Claim 7: "An older git keeps the config-only fixture."

**Location:** commit dc231859 message, second bullet; `test/scripts/board.bats:499-503`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers git 2.39, where the else branch runs and the test passes. It does not establish git 2.45, which (per Claim 5's reasoning) knows `refStorage` but cannot migrate refs, so the config-only fixture breaks the repository there. The same may hold for 2.46-2.47 (Claim 6).
**Legibility-target:** for-author

The else branch (`board.bats:500-502`) sets `extensions.refStorage reftable` and unsets it afterwards. On 2.39 the whole of board.bats passes (Claim 9). A precise wording would be "a git too old to know the reftable extension (before 2.45)". As written, "older" also covers 2.45, which the commit's next sentence ("A git that can do neither still fails the test") does account for.

**Evidence:** `test/scripts/board.bats:499-503`; `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/board-bats.txt`

---

## Claim 8: "A git that can do neither still fails the test; nothing skips."

**Location:** commit dc231859 message, second bullet
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the changed block: there is no `skip` and no version test, and the else branch's `ans`/`refused` has to pass. It does not establish what exit or message such a git produces (that is host-only).
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/scripts/board.bats:499-503
else
    git -C "$a" config extensions.refStorage reftable
    ans alpha Q-001 x; refused alpha "the repository keeps its refs in a reftable"
    git -C "$a" config --unset extensions.refStorage
fi
```

`refused` requires `status 1` and the NOT WRITTEN text, and runs `git rev-parse main` (`board.bats:300-303`). On a git that refuses the repository, both of those fail. Neither branch contains `skip`.

**Evidence:** `test/scripts/board.bats:300-303`, `:487-515`

---

## Claim 9: "Here (git 2.39.5): build-loop-check.bats 1..100 and board.bats 1..74 with 0 not ok, and hermeticity-lint passes."

**Location:** commit dc231859 message, final paragraph
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD dc231859 in this container (git 2.39.5, no tty on stdin, `TMPDIR` in scratch). It does not establish the host run or the full suite.
**Legibility-target:** for-orchestrator-synthesis

The runs were in cwd `/workspace/.worktrees/wt-q429-fixes`:
- `TMPDIR=…/q429fc-r2/tmp timeout 500 bats --tap test/scripts/board.bats < /dev/null`, 2026-12-09T02:58:56Z: exit 0, `1..74`, 74 `ok`, 0 `not ok`.
- The same for `test/scripts/build-loop-check.bats`, 2026-12-09T03:02:18Z: exit 0, `1..100`, 100 `ok`, 0 `not ok`.
- `timeout 120 scripts/hermeticity-lint --root .`, 2026-12-09T03:05:08Z: exit 0, `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/board-bats.txt`, `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/blc-bats.txt`, `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/hlint.txt`

---

## Claim 10: "The refs-migrate path does not run here, so the host's next run of board.bats checks it."

**Location:** commit dc231859 message, final paragraph
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first half: git 2.39's `refs migrate --dry-run` fails, so the if-branch is not taken. Whether the host's next run takes the branch depends on 2.55 (Claim 6).
**Legibility-target:** for-orchestrator-synthesis

`refs migrate --dry-run on 2.39: exit=1` (extprobe.sh, 2026-12-09T03:06:05Z).

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/extprobe.out`; `test/scripts/board.bats:495`

---

## Claim 11: "A git that can migrate refs (2.46+) also refuses a format-0 repository that names the reftable extension"

**Location:** `test/scripts/board.bats:492-493`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Consistent with Claim 5's reasoning (2.45 and later refuse, and 2.46 and later is a subset of that). It does not establish behaviour on any git above 2.39 here. The refusal comes from knowing the extension, not from being able to migrate.
**Legibility-target:** for-orchestrator-synthesis

The comment reads `# A git that can migrate refs (2.46+) also refuses a format-0 repository` / `# that names the reftable extension, so there the refs move to a reftable` (`board.bats:492-493`). The refusal is the v1-only-extension check, which applies from the version that registers `refStorage` (2.45 by my reading), one version before `refs migrate` (paraphrased — no quote available because no git source or network is available).

**Evidence:** `test/scripts/board.bats:492-494`; `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/extprobe.out`

---

## Claim 12: "so there the refs move to a reftable for real; an older git takes the extension in config as it is."

**Location:** `test/scripts/board.bats:493-494`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the code paths (migrate, then the else branch with a config write) and 2.39 accepting the config, which I ran. It does not establish 2.45, an "older git" than 2.46 that by Claim 5's reasoning does not take the extension, or 2.46-2.47 (Claim 6).
**Legibility-target:** for-author

The code matches (`board.bats:496` `refs migrate --ref-format=reftable`, `:500` `config extensions.refStorage reftable`). 2.39 takes the config as it is (`refStorage=reftable in v0, rev-parse exit=0`). The gap is the same as Claim 7: a precise wording would be "a git that does not know the extension (before 2.45)". The test still fails, rather than skipping, on a version in between.

**Evidence:** `test/scripts/board.bats:493-503`; `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/extprobe.out`

---

## Claim 13: (review question) The else branch (old git) still exercises board-answer.sh's reftable refusal

**Location:** `test/scripts/board.bats:499-503`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the config clause of the check, in isolation: at that point no `reftable` directory exists, so only `extensions.refStorage` can trigger the refusal, and the test passed on 2.39. It does not cover the directory clause, which `board.bats:504-505` exercises separately, as before.
**Legibility-target:** for-orchestrator-synthesis

The check:

```bash
# scripts/lib/board-answer.sh:258-260
  x="$(git config --get extensions.refStorage || true)"
  [[ -z "$x" || "$x" == files ]] && [[ ! -e "$(git rev-parse --path-format=absolute --git-common-dir)/reftable" ]] \
    || nope "the repository keeps its refs in a reftable, which the board does not write"
```

I read `answer()` from its top (`board-answer.sh:212`) down to this check. The steps before it (identity, registry, `resolve_main`, `read_main`, the entry checks, `wt_scan`, the slash check) pass for this fixture, as the passing refusal assertion shows. The test's `refused` matches the exact reason, `"the repository keeps its refs in a reftable"`, so no earlier refusal could satisfy it. board.bats passed 74/74 (Claim 9). The else branch is the same fixture as on main, so its coverage is unchanged on old git.

**Evidence:** `scripts/lib/board-answer.sh:212-260`; `test/scripts/board.bats:300-303`, `:499-505`; `/home/node/.claude/jobs/34c110b8/tmp/q429fc-r2/board-bats.txt`

---

## Claim 14: (review question) After the migrate branch, the fixture is back to a state the rest of the test expects

**Location:** `test/scripts/board.bats:498`, `:504-506`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only the expectations the following lines place on the fixture. It does not establish what `git refs migrate --ref-format=files` leaves behind on 2.55 (config value, format version, leftover directories). That needs a host run.
**Legibility-target:** for-orchestrator-synthesis

After line 498, `:504` `mkdir "$a/.git/reftable"` needs no `reftable` directory left over, or `mkdir` fails the test. `:505` then needs the config clause to pass, which means `extensions.refStorage` unset or `files` (`board-answer.sh:259`). My understanding, paraphrased (no quote available because no git source or network is available): migrating back removes the reftable store and sets `extensions.refStorage=files` with format version 1, and both are compatible with those lines. I am also unsure, at low confidence, whether `--dry-run` leaves a `ref_migration.*` directory in `.git` for inspection. If it does, that directory stays in `alpha`'s git dir for the rest of the test. Nothing later in the test reads it (`gitdir_link` checks named entries only, `board-answer.sh:63`), but it is an unmodelled change to the fixture.

**Evidence:** `test/scripts/board.bats:495-506`; `scripts/lib/board-answer.sh:63`, `:258-260`

---

## Claim 15: (review question) The migrate branch still exercises board-answer.sh's reftable refusal

**Location:** `test/scripts/board.bats:495-498`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** By static reading, a real reftable repo meets both clauses of `board-answer.sh:259`, so the refusal at `:260` would fire if `answer()` gets that far. It does not establish that the earlier steps of `answer()` (`wt_scan` reading the git dir's `HEAD`, `read_main`, and so on) behave the same on a reftable repo under 2.55, or that the step even runs. Execution is required and is blocked here because git 2.39 cannot migrate.
**Legibility-target:** for-orchestrator-synthesis

After a real migration, `extensions.refStorage` is `reftable` and `<common-dir>/reftable` exists, so `[[ -z "$x" || "$x" == files ]]` is false and `nope` runs (`board-answer.sh:258-260`, quoted in Claim 13). Before that, `wt_scan` requires the common dir's `HEAD` to be a readable regular file and runs `git --git-dir="$d" symbolic-ref -q HEAD` (`board-answer.sh:96-101`). As I understand reftable repositories, they keep a stub `HEAD` file and `symbolic-ref` goes through the ref backend, so this should pass (paraphrased — no quote available because there is no reftable-capable git here). Because the test asserts the exact reason, an earlier refusal would fail it loudly rather than pass it falsely.

One coverage difference: on a migrating git, this step presents both clauses at once, so the config clause is no longer exercised on its own there. On such a git a config-only state cannot exist anyway, because the repository refuses to open (Claim 5). The directory-only clause is still covered by `:504-505`.

**Evidence:** `scripts/lib/board-answer.sh:78-113`, `:258-260`; `test/scripts/board.bats:495-505`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 7** (commit dc231859 message, second bullet): "An older git keeps the config-only fixture" holds below 2.45 only. 2.45 knows the extension but cannot migrate, so it fails the test (as the next sentence allows). Tighten to "a git that does not know the extension".
- **Claim 12** (`test/scripts/board.bats:493-494`): "an older git takes the extension in config as it is" has the same gap. The version line that matters is 2.45 (when the extension became known), not 2.46.

### Unverifiable
- **Claim 2** (commit message): the host run's hours on the floor test needs the host log.
- **Claim 5** (commit message): that 2.55 refuses a format-0 repo with `refStorage` (exit 128) needs a host run. The mechanism is shown on 2.39 with `objectFormat`.
- **Claim 6** (`test/scripts/board.bats:495-498`): needs git ≥2.46 to show that `refs migrate --dry-run` exists and works on a fixture with reflogs. If 2.46-2.47 refuse reflogs, as I recall, this fixture takes the else branch there and fails.
- **Claim 11** (`test/scripts/board.bats:492-493`): the refusal on a migrating git needs a host run.
- **Claim 14** (`test/scripts/board.bats:498`, `:504`): the state after migrating back (no leftover `reftable/`, `refStorage` unset or `files`, any `ref_migration.*` directory left by the dry-run) needs a host run.
- **Claim 15** (`test/scripts/board.bats:495-498`): that `answer()` reaches the reftable refusal on a real reftable repo needs the host's board.bats run on git 2.55.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-q429-fixes/docs/reviews/code-fact-check-report-r2.md, structured per the code-fact-check skill, with `Commit: dc231859` as its first line.
- Answered: yes. All named claims were checked, and the rm, 59cc4946, gate and else-branch claims were executed. Claims about git 2.45 and later are Unverifiable here.
- Out of scope: running the migrate path, because container git 2.39 cannot. Execution logs stay in the scratch dir rather than docs/reviews/execution-logs/, because I was told to edit no file but this report.
- Escalate: on the host run of board.bats (git 2.55), confirm that the "repository shapes" test passes through the migrate branch, and look for a `.git/ref_migration.*` directory left by `--dry-run`. Before trusting "2.46+", ask whether git 2.46-2.47 refusing to migrate a repo with reflogs matters.
- Decisions I made: I counted the review questions (else branch, migrate branch, state after migrating back) as Claims 13-15 alongside the harvested claims. I split the board.bats comment into Claims 11 and 12 because their verdicts differ.
