# Security Review — fix/auto-send-back-skips-cap-gate, loop pass 2

**Scope:** `git diff 91cea010..2e41610f` (partial: pass 1's review artifacts 8e19e840 and the fix 2e41610f; 91cea010 is context only). Files: `workflows/review-fix-loop.md` (§ Hard cap, send-back paragraph and bash block), `test/skills/review-fix-discipline.bats` (two cases), `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`.
**Date:** 2026-12-01
**Commit:** 2e41610f
**Based on:** `docs/reviews/code-fact-check-report.md` (k=1, loop pass 2) and its escalations (claims 2b, 8b, 26); pass 1's `docs/reviews/security-review-2026-12-01-auto-send-back.md` (advisory); threat model H1/S1 from main's `docs/constraints.md`, as pasted in the brief.

Probe provenance: all probes ran under `timeout 120` in fresh `mktemp -d` dirs under `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/sec2/` (`probeB.q1Ql/run.sh` + `out.txt`: the block extracted from the worktree's workflow file with the bats case's own awk; `probeG.Y8dU/run.sh` + `out.txt`: the bats case run against a victim repo), git 2.39.5, `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`. Nothing was written in the worktree except this file; the worktree's HEAD read 2e41610f after the probes.

## Trust Boundary Map

```
B1 (moved): [branch tip HEAD after a send-back pass, loop-written] → [send-back bash block, run by the loop in its own checkout] → [pass skips the cap decision and every critic read; tip goes to the merge gate]
B2 (moved): [rubric `Loop closed at` line, written by code-review's final pass, removed by a later pass] → [`sed` extraction + `git merge-base --is-ancestor`] → [REVIEWED, treated as "reviewed"]
B3:         [refs/heads/main, moved by other sessions] → [`git merge-base HEAD refs/heads/main` + `git merge-tree --name-only`] → [expected tree and conflicted-path list]
B4 (new):   [caller's environment (GIT_DIR, GIT_INDEX_FILE, global git config) when the suite runs] → [bats run case's fixture git commands] → [whatever repository those variables name]
```

Input sources:

```
S1: refs/heads/main                       — runtime-mutable (other sessions) — trusted content; untrusted for freshness
S2: RUBRIC's `Loop closed at` text         — runtime-mutable, loop-written    — UNTRUSTED as proof of review (same loop it bounds);
                                                                                tolerable as a git rev argument (honest-slip shapes only, S1)
S3: HEAD of the loop's checkout            — runtime-mutable, loop-written    — UNTRUSTED (subject of the check); note: HEAD, not the
                                                                                index/work tree or a pending merge commit
S4: RUBRIC env var (path)                  — request-time (loop sets it)      — untrusted for correctness; fails closed when unset/missing
S5: the block text in workflows/review-fix-loop.md — deploy-time (payload copy) — trusted (logic)
S6: caller env vars GIT_DIR/GIT_INDEX_FILE, global/system git config — runtime-mutable, inherited — UNTRUSTED for the test's git sinks
```

The fix replaces a hand-typed sha with a sha read from the rubric plus an ancestor check, and replaces the conflict-blind merge with a conflicted-path filter. Every malformed-line shape probed fails closed, and a REVIEWED that is the real reviewed sha catches any later code commit. Two honest slips still pass: a `Loop closed at` value that is a ref name or a later sha (the fact-check escalation), and running the block before the pass's commit exists. Separately, the new bats run case does git writes without the repo's inherited-`GIT_DIR` guard.

## Findings

#### 1. The block checks HEAD, not the commit that will carry `Cap-exempt:`: run before a conflicted merge is committed (or with uncommitted code edits) it exits 0 for a hand-resolved code conflict

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md:32-41`
**Boundary:** B1, S3
**Move:** 4 (time-of-check to time-of-use), 11 (bypass enumeration)
**Confidence:** High on the mechanism (executed); Medium on likelihood
**Legibility-target:** for-author
**Evidence:** "the pass that merges the default branch in or fixes the gap is not a counted iteration if this block, run with `bash` and `RUBRIC` set to the loop's rubric ..., exits 0" and "The loop then runs its tests, writes `Cap-exempt: <REVIEWED sha>, exit 0` in the commit body, and proceeds to Phase 2 of pr-prep."

Every git call in the block reads `HEAD`; none looks at the index, the work tree or `MERGE_HEAD`. The paragraph orders the steps check → tests → "writes ... in the commit body", which reads naturally as "decide, then commit", and a conflict send-back is exactly the case where the loop must stop mid-merge to resolve before any commit exists. Executed (`probeB`): main and the branch both edit `a.txt`; the loop runs `git merge main`, hand-resolves `a.txt` (adds an unreviewed line), stages it, and runs the block before `git commit` — **exit 0**, because HEAD is still the pre-merge tip (reviewed tip plus docs). After `git commit` the same block exits 1. Likewise a dirty work-tree code edit after a docs gap fix gives exit 0. The commit then lands with `Cap-exempt: …, exit 0`, and nothing downstream recomputes it (pass 1 found no gate reads `Loop closed at` or the cap; the brief keeps "no gate change"). The tests-then-commit order also leaves the "tests failed, loop fixes code, commits with Cap-exempt" path open. Result: an unreviewed code resolution past the cap with no critic read and no owner decision — the exact case the A1 fix meant to keep under the cap decision.

**Recommendation:** Make the block refuse a pending state, and say when it runs. One line ahead of the first: `git rev-parse -q --verify MERGE_HEAD >/dev/null && exit 1; [ -z "$(git status --porcelain --untracked-files=all -- ':(top)' ':(top,exclude)docs/')" ] || exit 1`, and reword to "after the pass's commits are made, run this block on the committed tip; if tests then need any change outside `docs/`, commit it and run the block again (a non-zero exit means the cap decision)". Put `Cap-exempt:` on a commit made after the check (an empty `--allow-empty` commit, or the dispatch record) rather than "the commit body" of the commit under test. Add both cases (mid-merge, dirty tree) to the run case.

#### 2. A `Loop closed at` value that is a ref name, or a sha later than the reviewed one, passes after an unreviewed code edit; the research doc calls this a pre-existing slip, which it is not

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md:35`; `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:34`; rubric row A3 (`docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:23`)
**Boundary:** B2
**Move:** 11, 2 (implicit sanitization assumption)
**Confidence:** High on the mechanism (executed); Low on likelihood
**Legibility-target:** for-author
**Evidence:** block: "REVIEWED=$(sed -n 's/^Loop closed at //p' "$RUBRIC"); git merge-base --is-ancestor "$REVIEWED" HEAD || exit 1"; research doc: "A wrong sha written into the rubric itself is not caught; that slip already narrows the next review's range, so it predates this change."

The ancestor check accepts any revision that resolves to an ancestor of HEAD, HEAD itself included, so the value is never tied to the reviewed commit. Executed (`probeB`, HEAD carries an unreviewed code commit after the reviewed sha X): `Loop closed at HEAD`, `… feat` (branch name), `… HEAD~0`, `… @` and `… <current HEAD sha>` all **exit 0**; the true `… X` exits 1. Every other slip shape fails closed: empty or missing line, unset or missing `RUBRIC`, backticked sha, `<sha> (pass 3)`, trailing CR, lowercase `loop closed at`, a double space, and two `Loop closed at` lines (multi-line REVIEWED) all exit 1.

How likely the slip is, given code-review Step 1 (`skills/code-review/SKILL.md:121-128`): only the clean final confirming pass writes `Loop closed at <reviewed HEAD sha>`, the same pass rewrites `Commit:` to that HEAD, a new-date file copies the line, and any later loop pass removes it (which here fails closed). A clean final pass makes no fix commits, so a post-fix sha needs the line to be written or refreshed after a later code commit, which no instruction asks for; a literal ref (`HEAD`) needs an agent to type the placeholder's word instead of a sha. Both are uncommon, which is why confidence is Low; the floor rule keeps a named, honest-slip-reachable mechanism at Medium. The research doc's mitigation is false, as fact-check claims 2b and 8b found: the line forces full-branch scope whatever its sha (`SKILL.md:121-123`), so it narrows nothing, and before this block no tool read the sha, so the exposure is new with this change.

**Recommendation:** Two cheap checks close both shapes, proportionate under S1 (they defend honest slips only): require the value to be a hex sha (`[[ $REVIEWED =~ ^[0-9a-f]{7,40}$ ]] || exit 1`) and require it to resolve to the same commit as the rubric's `Commit:` line, which the same final pass writes (`[ "$(git rev-parse "$REVIEWED^{commit}")" = "$(git rev-parse "$(sed -n '1s/^Commit: //p' "$RUBRIC")^{commit}")" ] || exit 1`). Add `HEAD` and a post-review sha to the run case's failing outcomes. Reword the research doc's A3 bullet and rubric row A3 to name the remaining residual (both lines wrong in the same way) as new, not pre-existing.

#### 3. The bats run case writes to whatever repository an inherited `GIT_DIR` names, and still passes

**Severity:** Medium
**Location:** `test/skills/review-fix-discipline.bats:96-145`
**Boundary:** B4, S6
**Move:** 1 (trust boundaries), 3 (error path: the test passes while damaging)
**Confidence:** High (executed)
**Legibility-target:** for-author
**Evidence:** "git init -q -b main "$repo"
  cd "$repo" || return 1
  git config user.email t@t; git config user.name t" … "git checkout -q main; git reset -q --hard HEAD~1; git rm -q k.txt; git commit -qm rmk; git checkout -q feat"

The case builds its fixture with plain `git` and relies on repo discovery from `cd "$repo"`. Neither `setup()` nor the case unsets `git rev-parse --local-env-vars` or pins global config, the pattern this repo uses in `test/hooks/hermetic-git.bash:39`, `test/lib/build-loop-fixtures.bash:15` and six `test/scripts/` suites, and pins in `test/scripts/fixture-git-env.bats` (U2a1). Executed (`probeG`): with `GIT_DIR`/`GIT_INDEX_FILE` pointed at a one-commit victim repo, the case reports `ok 1`, and the victim ends with 10 commits, a new `feat` branch, `HEAD` switched to `refs/heads/feat`, `main` advanced to the fixture's `rmk` commit, and `user.email=t@t`/`user.name=t` added to its local config. The victim had an empty index; in a real repo, `git commit -qam feat` with the work tree at `$repo` stages the deletion of every tracked file missing there, and `git reset --hard` moves the real branch. An inherited `GIT_DIR` is an honest-slip environment the repo already names ("a run from a git hook, say"), not a hostile one. Without inherited variables the case stays in `BATS_TEST_TMPDIR` (control run: worktree HEAD unchanged). Global config (signing, `core.hooksPath`) also reaches the fixture's commits; that costs availability, not integrity.

**Recommendation:** At the top of the case (or in `setup()`), add `unset $(git rev-parse --local-env-vars)` and `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, as `test/scripts/dev-cycle.bats:13` does, and add one `fixture-git-env.bats` case that runs this test with `GIT_DIR` set at a victim, so the guard is pinned (fact-check claim 26 makes the same point).

#### 4. The exemption is administered by the loop it exempts; nothing recomputes it

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:32-41`; `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:36`
**Boundary:** B1
**Move:** 5 (invert the access model)
**Confidence:** High (read-static; pass 1's `rg` of `scripts hooks` for `Loop closed at` and the cap returned nothing, and this range adds no script)
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** "Moving the block into the gate (`scripts/build-loop.sh`, security finding 1's first remedy) is out of this brief's scope ("no gate change is needed"). Instead the bats case runs the workflow's own block in a scratch repo (S4, H3), so the prose is tested where it stands."

The run case proves the block's logic, not that a loop ran it at the right moment on the right inputs. Findings 1 and 2 are both cases where the logic is right and its inputs are not, and both would be closed by running the block from the merge gate's copy on the tip it gates, reading the rubric from that tip. That was pass 1's recommendation and the brief declined it. This is a scoped, stated choice, so it is not a defect, but the residual risk section should say that the `Cap-exempt:` line is self-reported and unchecked.

**Recommendation:** None required in this branch. Add one Residual-risk bullet naming the self-reported `Cap-exempt:` line; consider a follow-up brief for a `build-loop.sh --check` recomputation.

## Untested bypass candidates

- **rename/rename, rename/delete and directory-rename conflicts** in `--name-only` output: expected to list the paths (code paths → exit 1). Not run.
- **Paths with unusual bytes** (core.quotePath quoting a `docs/` path as `"docs/…"`): expected to fall outside `^docs/` and exit 1 (strict direction). Not run.
- **A shallow clone or missing REVIEWED objects**: `--is-ancestor` errors → exit 1. Not run.
- **A reviewed root `.gitattributes` merge driver on code paths** turning a code conflict clean in merge-tree: not probed (pass 1 listed it too). The planted variant is out of scope (S1).

Because Findings 1 and 2 and these candidates remain, the block does not appear in Endorsement Claims.

## Endorsement Claims

- **Claim:** With the true reviewed sha in the rubric, a code commit after review, a hand-resolved code conflict once committed, a kept modify/delete conflict, a missing `Loop closed at` line and a non-ancestor sha each make the block exit non-zero.
  **Location:** `workflows/review-fix-loop.md:34-39`; `test/skills/review-fix-discipline.bats:96-145`
  **Evidence:** executed
  **Verified:** `probeB` (code commit → 1; committed code-conflict resolution → 1; missing/unset `RUBRIC` → 1; malformed line shapes listed in Finding 2 → 1) and `probeG`'s control run of the bats case (`ok 1`), which asserts the other outcomes.
  **Not verified:** the same block on git older than 2.39.5, and the outcomes on the uncommitted states in Finding 1 (which exit 0).
  **route: code-fact-check**
- **Claim:** In a run with no inherited `GIT_*` variables, the bats run case left the worktree's HEAD unchanged.
  **Location:** `test/skills/review-fix-discipline.bats:101-103`
  **Evidence:** executed
  **Verified:** `probeG` control run, then `git -C <worktree> rev-parse HEAD` read `2e41610f…`.
  **Not verified:** runs with `GIT_DIR` set (Finding 3) or with a global `core.hooksPath`.

## Primitive sweep

Primitive: process exec of git with loop-supplied revisions / exec of extracted shell text

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `workflows/review-fix-loop.md:35` `git merge-base --is-ancestor "$REVIEWED" HEAD` | S2, S3 | quoted argv; ancestor check | Finding 2 (ref names and later shas accepted) |
| `workflows/review-fix-loop.md:36` `git merge-tree … "$(git merge-base HEAD refs/heads/main)" "$REVIEWED"` | S1, S2, S3 | runs only after the ancestor check | cleared for injection (REVIEWED already resolved as a rev); Finding 1 for HEAD-only input |
| `workflows/review-fix-loop.md:37` conflicted-path filter | merge-tree output | `grep -qv -e '^docs/' -e '^$'` | cleared — non-docs path exits 1; quoted paths err strict |
| `workflows/review-fix-loop.md:38` `git diff --quiet "<tree>" HEAD -- …` | merge-tree output, S3 | empty tree OID → git error → non-zero | cleared — fails closed; Finding 1 (compares HEAD only) |
| `test/skills/review-fix-discipline.bats:113` `bash "$blk"` | S5 (awk-extracted from the workflow) | non-empty check `[ -s "$blk" ]` | cleared — trusted payload text, scratch cwd |
| `test/skills/review-fix-discipline.bats:102-142` fixture `git` writes | S6 | none | Finding 3 |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Block checks HEAD, not the commit carrying `Cap-exempt:`; mid-merge or dirty-tree run exits 0 for an unreviewed code resolution | Medium | B1 | `workflows/review-fix-loop.md:32-41` | High (mechanism) / Medium (likelihood) |
| 2 | `Loop closed at HEAD`/branch/`@`/later sha passes; research doc's "predates this change" is false | Medium | B2 | `workflows/review-fix-loop.md:35`; research doc:34 | High (mechanism) / Low (likelihood) |
| 3 | Bats run case writes into an inherited `GIT_DIR` repo and still passes | Medium | B4 | `test/skills/review-fix-discipline.bats:96-145` | High |
| 4 | Exemption is self-administered; `Cap-exempt:` is unchecked | Informational | B1 | `workflows/review-fix-loop.md:32-41` | High |

## Overall Assessment

The fix closes pass 1's Finding 1 for the shape it named (a hand-typed sha) and fails closed on every malformed-line and missing-input shape probed. The block's logic is right on committed states. It still fails open for two honest slips, both fixable in place with one or two lines each: running it before the pass's commit exists (Finding 1, the more likely slip, because the paragraph's own order invites it on a conflict send-back), and a `Loop closed at` value that is a ref name or a later sha (Finding 2, unlikely given how code-review writes the line, but cheap to close by requiring a hex sha equal to the `Commit:` line). The research doc's claim that Finding 2's slip predates this change is false and should be reworded. The new bats case needs the repo's standard `unset $(git rev-parse --local-env-vars)` guard (Finding 3): it was shown to commit to, re-branch and reconfigure a repository named by an inherited `GIT_DIR` while still passing. The single most important change is Finding 1's: refuse `MERGE_HEAD` and a dirty non-docs tree, and run the block on the committed tip.

## Goal-Alignment Note

- **Success criterion (restated verbatim):** a markdown report saved to docs/reviews/security-review-2026-12-01-auto-send-back-pass2.md in the worktree, structured per the security-reviewer skill.
- **Answered:** yes. (a) Does the block fail closed for every honest slip? No: two slip families pass (Findings 1 and 2); every other shape probed fails closed (Finding 2's list, the Endorsement Claim). (b) How likely is the escalated slip, given code-review Step 1? Low: only the clean final pass writes the line, it writes the reviewed HEAD it also stamps on `Commit:`, and a later pass removes it (fail closed); a ref name or later sha needs a deviation no instruction invites. Finding 1's timing slip is likelier. (c) Can the bats run case touch the worktree's git state? Not with a clean environment (control run). With an inherited `GIT_DIR` it writes to that repository and passes (Finding 3, executed against a victim).
- **Out of scope:** hostile-author shapes (a forged rubric line, planted merge drivers or config), per S1; pass 1's report and other agents' reports; the wording claims (fact-check 3, 17, 20, 23, 24) that carry no security consequence.
- **Escalate:** Findings 1 and 2 to the orchestrator for 🟡 rows (each a one- or two-line block change plus run-case outcomes). Finding 3 overlaps the fact-check's claim 26 escalation; merge them into one row.
- **Decisions I made:** I rated Finding 2 Medium despite Low likelihood, per the floor rule (a named mechanism reachable by an honest slip). I treated an inherited `GIT_DIR` as an honest-slip environment because the repo's own `fixture-git-env.bats` and `hermetic-git.bash` treat it as one. I did not repeat pass 1's Finding 2 (post-cap `docs/` content) or Finding 3 (checkout config), because the research doc now names both as residuals.
