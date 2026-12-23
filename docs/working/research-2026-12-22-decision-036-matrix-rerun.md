# Research: does decision 036 still hold? The matrix re-run

**The pick stands: cc-isolated and the workflows stay in one repository.** Nobody has turned up who needs the split. The commit that fired the trigger is evidence against splitting: it made a workflows script load a file from the sandbox side, one more reason why neither half can run its tests alone. One of the record's arguments did get weaker (shared ledgers), and that does not change the result.

- **Goal**: Answer whether decision 036 (`docs/decisions/036-cc-isolated-repo-split.md`, "the record": keep the sandbox under `devcontainer-config/` and the skills, workflows and patterns in one repository) still holds on today's history.
- **Project state**: this branch delivers this doc · standalone, a revisit trigger's response · not blocked (cite: docs/working/briefs/2026-12-22-decision-036-matrix-rerun.md)
- **Task status**: complete

"Today" is main at 782b3b75, 2026-12-22. "The working doc" is `docs/working/dd-cc-isolated-repo-split.md`, where the record's options were scored. "Both sides" means a commit that changes `devcontainer-config/` and also `skills/`, `workflows/` or `patterns/`, the trigger's own definition.

## 1. The counts

**The record's figures reproduce exactly** with the script in the appendix, at the record's commit 74a501b28: 43 commits, 1 confined, `log.md` in 21, `questions.md` in 10. The start date is the record's, 2026-05-20; the first commit under `devcontainer-config/` is from 2026-07-13, so the date cuts nothing off.

Two corrections to how those figures are read:

- **"1 of 43" is not the both-sides count.** It counts commits that touched *only* `devcontainer-config/` (706617825). This unit's brief treats it as the count of commits touching both sides. The trigger names it correctly but ties it to a commit touching both sides, which it does not measure. That other count also happens to be 1 at the record's date (2112dcb1), so the trigger's condition had already been met once, as a bare count, when it was written. The working doc says "zero touched both" and lists that same commit's `skills/code-review/SKILL.md` a page later.
- **The 43 include two merge commits.** Without merges it is 41. The rest of this doc leaves merges out, so nothing is counted twice.

| Commits touching `devcontainer-config/` | To the record, merges in | To the record | Since the record | All to today |
|---|---|---|---|---|
| Commits | 43 | 41 | 167 | 208 |
| Confined to it | 1 | 1 | 6 | 7 |
| Both sides | 1 | 1 | 2 | 3 |
| ...and had to be (section 2) | 0 | 0 | 1 | 1 |
| Touch `docs/decisions/log.md` | 21 | 20 | 9 | 29 |
| Touch `docs/working/questions.md` | 10 | 10 | 9 | 19 |
| Touch either ledger | 27 | 26 (63%) | 16 (10%) | 42 (20%) |
| Would need a commit in each repo after a split (estimate) | 32 | 31 (76%) | 60 (36%) | 91 (44%) |

The last row is an estimate: it depends on two lists in the script. `MOVES` names the tests and guides that would move with the sandbox. `LEDGER` names the shared records, and is wider than the two ledgers above (the roadmap and the override log are in it, for example). A commit counts when it touches a shared record, or anything outside both `MOVES` and `docs/`.

**The ledger argument is weaker than the record says.** "Roughly half of all cc-isolated commits" is now 10% of those made since. The likely reasons, not measured: build loops may not write the questions files, so the dev cycle adds those entries in commits of its own; and review-fix rounds add many small commits, which swells the denominator. Counting landings (steps of main's first-parent line) instead of commits softens the drop: 25 of 40 landings touched a ledger up to the record (63%), 17 of 54 since (31%). The ledgers are not the only shared files, though. Counting them all (the table's last row), a split would double 36% of the commits since the record, or 34 of 54 landings (63%), against 76% and 30 of 40 (75%) before it. The friction is lower, not gone.

## 2. The three commits that touch both sides

| Commit | Did it have to? |
|---|---|
| 2112dcb1 (2026-07-29) | **No.** It bakes the workflows into the image. The skill edit, which model reviewers run on, is a separate change that rode in the same commit. |
| a51fee8b (2026-12-14) | **Yes, as a landing.** The dev-cycle digest's git check (`scripts/lib/git-exec-state.sh`) loads the sandbox's `cc-exit-scan.sh`. So `install.sh` has to put that file in the image, the list of gate code has to name it, and `skills/dev-cycle/SKILL.md` quotes that list. Tests hold the three together. Strictly, two commits in order (sandbox side first) would also have passed. |
| 7de62b97 (2026-12-15) | **No.** A round of review fixes. Its only change under `devcontainer-config/` is comments in `cc-exit-scan.sh`; the skill edits change how the owner's answer is read, what a filed entry quotes and the record template. |

So the trigger fired correctly on one commit and not two, if "has to" is asked of the landing. Asked of a single commit, none had to. "Had to" below means the landing. Merge 6977b1a4 brought in both and is not counted again.

Two other landings show both sides in their combined diff, f8245afa (2026-09-21) and f265d7f2 (2026-10-15). No commit inside either touches both sides. f265d7f2 is a batch merge of unrelated units. f8245afa is one unit, whose only changes under `devcontainer-config/` are comments. Neither had to touch both.

## 3. Is the coupling growing?

**The counts cannot say.** There is one forced commit in the whole history.

| Month | Commits | Both sides | Had to | Either ledger | Two repos (estimate) |
|---|---|---|---|---|---|
| 2026-07 | 11 | 1 | 0 | 7 | 8 |
| 2026-08 | 6 | 0 | 0 | 1 | 2 |
| 2026-09 | 114 | 0 | 0 | 29 | 50 |
| 2026-10 | 49 | 0 | 0 | 5 | 17 |
| 2026-11 | 9 | 0 | 0 | 0 | 5 |
| 2026-12 (to the 22nd) | 19 | 2 | 1 | 0 | 9 |

December's two are one unit of work. Four of the six months have fewer than 20 commits, so their shares mean little.

**The link runs both ways, and did before a51fee8b.** The record calls the coupling "one-directional and narrow": the sandbox ships the workflows. At least these run the other way:

- `hooks/live-verify-gate.sh`, which refuses a commit of a listed sandbox file without a line saying how it was checked live, holds its own list of those files. It did at the record's date. Six commits since the record change it together with `devcontainer-config/`.
- `scripts/lib/runtime-log.sh` reads the sandbox's logs, and a test pins the format strings in `cc-sni-proxy.py` and `init-firewall.sh` (since 4cb6e0e1 and 17b960b7, both 2026-12-02).
- `scripts/lib/git-exec-state.sh` sources `devcontainer-config/cc-exit-scan.sh`. New in a51fee8b, and the first load by a script rather than a test.

None of the three shows by itself in the "both sides" counts, because the trigger leaves out `hooks/` and `scripts/`; a51fee8b shows only through the skill it also had to edit. So those counts understate the coupling, which again argues for one repository.

## 4. The record's other triggers

| Trigger | Fired? | Evidence today |
|---|---|---|
| A second operator or machine needs cc-isolated without the workflows | No | One author address over all of `git log --format=%ae`. No request for it in the roadmap, the questions files or `docs/human-author/`. The repo cannot show how many machines are in use. The expected multi-author repos (`docs/working/watching.md`, Q-351, the next threat-model walkthrough) are about other people's commits, not a sandbox without the workflows. |
| A second consumer of the payload | Fired earlier, already answered | `install.sh` also installs the payload on the bare host. Q-107 (the archived question on this trigger, answered 2026-10-15) found the harm mostly covered, because both targets share one `assemble()`, and filed the rest as a low-priority roadmap Idea. No third consumer since. |
| `log.md` or `questions.md` split per subsystem | No | One `log.md`. The questions file has an archive and a watching file beside it, split by status and by who acts, not by subsystem. |
| A per-subsystem test selector exists and cc-isolated's suites still cannot run alone | No | `scripts/run-tests.sh` takes file names since c2322a212 (2026-09-28), so its suites can be run alone inside this repo. The record's third finding was right. |
| The workflows side gets its own release cadence | No | No git tags. A release is one run of `install.sh`, which ships both sides together. |

## 5. Motive

**No one is known to benefit from a split today.**

- **A user who wants only the sandbox:** none on record (section 4), and the owner priced this as low priority in the record.
- **A user who wants only the workflows:** served without a split, by the README's symlink setup and the bare-host install.
- **Reviewers:** `/code-review` reads a branch's diff against main (`git diff main...HEAD`), so a smaller repository does not narrow what they read. The record's second finding holds.
- **Clone size:** `devcontainer-config/` is about 0.45 MB of 121 MB of tracked files (0.4%). Moving it out saves the workflows clone nothing.

By S5 in `docs/constraints.md` (establish the motive before comparing options; the status quo is a valid outcome) this alone decides it. The scores below check that nothing contradicts it.

## 6. The options, re-scored

The five options that reached the working doc's scorecard, with its criteria. H1 to H5 are that doc's hard constraints, not the ones in `docs/constraints.md`: payload source known, one trusted config, the live-verify gate still gates, each side's tests run from its own tree, no silent drift.

| Option | Effort | Risk | Hard constraints met | Changed? |
|---|---|---|---|---|
| **[0] do nothing** | 0 | low | 5/5 | No |
| [12] move payload assembly to the workflows side, split only on a trigger | ~half a day | low | 5/5 | Score no. The payload now includes two sandbox-owned files, so the seam would carry files both ways. |
| [7] regroup in place, one repo | **over 2 hours** (was ~2 hours) | low | 5/5 | Effort: 35 files outside `docs/`, `archive/`, `runs/` and the directory itself name `devcontainer-config`, up from 13. |
| [4] split, payload as a pinned artifact | ~2 days, plus the H4 fix | med | **3/5** (was 4/5) | H4 now fails |
| [2] split, payload read by path | ~1 day, plus the H4 fix | med | **2/5** (was 3/5) | H4 now fails |

**Why H4 fails for a split.** Its test is that each side's suites pass from a clone of that side alone. In scratch copies of the tree:

| Suite | Whole repo | One side removed |
|---|---|---|
| `test/scripts/git-exec-state.bats` (workflows side), without `devcontainer-config/` | 13 of 13 pass | 11 of 13 fail |
| `test/link-claude-home-wiring.bats` (sandbox side), without the workflows side's directories | 17 of 17 pass | all 17 fail |
| The same suite at the record's commit, likewise | not run | all 13 fail |

The last row means the working doc's ✓ on H4 was already wrong for the splits when it was given. The first row is new since a51fee8b. To repair H4, a split would need every file one side's suites take from the other, kept as second copies or fetched. This doc does not list them all: the scan is only one of them, and the wiring suite alone needs several files from `hooks/` and `scripts/`. Either would also have to meet `docs/constraints.md`: gate code runs from a copy the change under review cannot edit (H1 there), and each rule has one source (S3).

The same H4 failure applies to the splits the record had already pruned ([3], [8], [9], [10], [14]); [10] was already marked as failing it. For [1], [5], [6], [11], [13] and [15] nothing counted here changes a score. The ledger figures move no score either. They bear on S1 (less review and clone surface), which the working doc first gave the splits and then took back: a split cannot meet it, because review follows the branch, and the shared ledgers made it worse. The first reason still holds. The second is weaker now.

**Result: the pick stands, more firmly than before.** Do nothing still has no hard-constraint gap and no cost, and both splits have one gap more than the record gave them. What would change the answer is a person who needs one half without the other.

## Research notes

- **Relevant files**: the record; the working doc; `devcontainer-config/install.sh` (`CLAUDE_HOME_SRC`, `assemble`, and the lines staging `cc-exit-scan.sh` and `cc-gitdir.sh`); `scripts/lib/git-exec-state.sh`; `GATE_CODE` in `scripts/lib/dev-cycle-read.sh`; `test/scripts/git-exec-state.bats` ("the scan and each file it sources are loaded by ges_load, staged by install.sh and GATE_CODE").
- **Design choice**: the only one is the matrix itself, above. One option dominates, so there is no question for the owner.
- **Gotchas**: `git log -- PATH` lists a merge only when its result differs from every parent, which is why the record's 43 hold 2 merges and not all of them.
- Failure-pattern grep: FP-077, FP-078, FP-088, FP-099, FP-108, FP-110, FP-114, FP-153, FP-158, FP-176 (see Prior failures)

### Prior failures

The grep was `payload|denominator|counts-written|repo-split` over `docs/failure-patterns.md`. Most hits are measurements fixed by correcting the denominator (FP-077, FP-078, FP-088, FP-099, FP-108, FP-110, FP-114). Two bear directly: FP-153 (counts written from memory, so every figure here comes from a command) and FP-176 (a trigger that fires again on unchanged facts, which the draft below avoids). FP-158 is the installer's missing-source case, already fixed.

## For the dev cycle

1. **Close the trigger's response.** Decision 036 was re-run and stands. The roadmap item "re-run decision 036's matrix" is done; no owner question comes from it.
2. **Draft words for the trigger**, to put to the owner or leave (`docs/decisions/` is the owner's). As written it fires on any new commit of this kind, and the honest answer each time is "that argues for one repo". Replace the entry that begins "if any commit has to touch both" with:

   > `if a third landing since 782b3b75 has to touch both devcontainer-config/ and skills|workflows|patterns|scripts for a non-doc reason → the two sides share an interface nobody has written down; consider [11]'s seam. This is not a reason to split: cross-side commits count against a split (re-run of 2026-12-22, docs/working/research-2026-12-22-decision-036-matrix-rerun.md).`

   Three is a judgment, not a measurement: with this wording, two landings since the record would have counted. `scripts/` is new in the list, because the digest's use of the scan lives there; the record's wording saw a51fee8b only because a skill quotes the gate-code list. `hooks/` stays out: the live-verify gate lists sandbox files by name, so a new one often needs an edit there, and the trigger would fire on routine work. A change split across two landings is not seen, so silence is weak evidence. This lists the candidate landings (it works from any directory); read each to see whether it had to:

   ```bash
   git log --first-parent --format=%h 782b3b75..main | while read -r h; do
     f="$(git diff --name-only --no-renames --no-relative "$h^1" "$h")"
     if grep -q '^devcontainer-config/' <<<"$f" && grep -qE '^(skills|workflows|patterns|scripts)/' <<<"$f"; then echo "$h"; fi
   done
   ```

   It prints nothing for main at 782b3b75, so today's facts do not fire it (an error message is not a clear result). Over `74a501b28..782b3b75` it prints five. Two had to touch both: 6977b1a4, and 7ef4ebf6, where the config audit script had to skip the installer's new backup directory. The other three did not: the two in section 2, and e96912de, whose sandbox changes are comments.
3. **Until the owner takes the draft**, record the trigger as "fired, answered by this doc" for a51fee8b and 7de62b97, and do not re-run the matrix for them.
4. **Statements in the record that whoever next edits it should correct**:
   - The coupling is not "one-directional", and was not when that was written (section 3).
   - "Roughly half of all cc-isolated commits" touching the shared ledgers is now 10% of commits since, or 31% of landings (section 1).
   - `install.sh` no longer copies the working tree with `cp -r`. It installs the committed files, with `git archive`.

## Appendix: the recount script

Run from the repository root with `python3`. It prints every count in sections 1 and 3, except the "had to" rows, which come from reading the commits, and the live-verify gate's six commits, whose command is below it.

```python
import re, subprocess, sys
from collections import Counter
REC, NOW = "74a501b28", "782b3b75"          # the record's commit; main when this unit started
CC, QS, LOG = "devcontainer-config/", "docs/working/questions.md", "docs/decisions/log.md"
SIDE = ("skills/", "workflows/", "patterns/")
MOVES = re.compile(r"^(devcontainer-config/|\.devcontainer/|test/(init-firewall-rules|cc-[a-z-]+|install-host"
    r"|link-claude-home-wiring|seccomp-cc-sandbox|devcontainer-session-functions)\.bats$|test/test_cc_sni_proxy\.py$"
    r"|scripts/devcontainer-session\.sh$|guides/(cc-isolated-usage|devcontainer-setup|bare-host-hook-wiring)\.md$)")
LEDGER = re.compile(r"^docs/(decisions/log|working/(questions[^/]*|watching|roadmap[^/]*|idea-log)|roadmap|constraints"
    r"|failure-patterns|dev-cycle|reviews/(override-log|code-fact-check-report))\.md$")
def git(*a): return subprocess.run(["git", *a], capture_output=True, text=True, check=True).stdout
def stays(x): return bool(LEDGER.search(x)) or not (MOVES.search(x) or x.startswith("docs/"))
def row(label, rng, *opt):
    c = Counter()
    for h in git("log", "--since=2026-05-20", "--format=%H", *opt, *rng, "--", CC).split():
        f = [x for x in git("show", "--format=", "--name-only", h).splitlines() if x]
        c["n"] += 1; c["confined"] += all(x.startswith(CC) for x in f)
        c["log"] += LOG in f; c["questions"] += QS in f; c["log or q"] += LOG in f or QS in f
        c["two repos"] += any(map(stays, f))
        if any(x.startswith(SIDE) for x in f): c["both sides"] += 1; print("   both sides:", h[:8], label)
    print(label, {k: c[k] for k in ("n", "confined", "both sides", "log", "questions", "log or q", "two repos")})
row("record, merges in", [REC]); row("record, no merges", [REC], "--no-merges")
row("today, merges in", [NOW]); row("today, no merges", [NOW], "--no-merges")
row("since record, no merges", [REC + ".." + NOW], "--no-merges")
for m in range(7, 13):                        # by committer month
    n = f"2026-{m+1:02d}-01T00:00:00" if m < 12 else "2027-01-01T00:00:00"
    row(f"2026-{m:02d}", [NOW], "--no-merges", f"--since=2026-{m:02d}-01T00:00:00", f"--until={n}")
old = set(git("rev-list", REC).split())      # landings: what each first-parent step of main brought in
c = Counter()
for l in git("log", "--first-parent", "--since=2026-05-20", "--format=%H %P", NOW).splitlines():
    h, p = l.split()[:2]; f = git("diff", "--name-only", "--no-renames", p, h).splitlines()
    if not any(x.startswith(CC) for x in f): continue
    w = "to the record" if h in old else "since"
    c[w, "n"] += 1; c[w, "log or q"] += LOG in f or QS in f; c[w, "two repos"] += any(map(stays, f))
    if any(x.startswith(SIDE) for x in f): c[w, "both sides"] += 1; print("   both sides:", h[:8], "landing")
print("landings", dict(c))
```

The other figures:

```bash
git log --format=%ae | sort | uniq -c                     # authors
git tag | wc -l                                           # releases by tag
for h in $(git log --no-merges --format=%h 74a501b28..782b3b75 -- hooks/live-verify-gate.sh); do
  git show --format= --name-only "$h" | grep -q '^devcontainer-config/' && echo "$h"   # the gate's six commits
done
git ls-tree -r -l 782b3b75 | awk '{t+=$4} $5 ~ /^devcontainer-config\// {d+=$4} END {print t, d}'
for r in 74a501b28 782b3b75; do                           # files naming the directory
  git grep -l devcontainer-config "$r" -- ':!docs' ':!archive' ':!runs' ':!devcontainer-config' | wc -l
done
```

For the H4 table: `git archive COMMIT | tar x -C DIR` into an empty directory, delete one side under it by full path (`DIR/devcontainer-config`; or `DIR/skills` and the same for `workflows`, `patterns`, `hooks`, `scripts` and `global-instructions`), and run `bats SUITE` there.
