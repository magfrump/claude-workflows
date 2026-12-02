# Security Review — fix/auto-send-back-skips-cap-gate

**Scope:** branch diff `git diff main...HEAD` (3 files: `workflows/review-fix-loop.md`, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`)
**Date:** 2026-12-01
**Commit:** 91cea010
**Based on:** `docs/reviews/code-fact-check-report.md` (k=1, loop pass 1); threat model H1/S1 from main's `docs/constraints.md`, as pasted in the brief

Probe provenance: every probe ran under `timeout 60` in fresh `mktemp -d` dirs under `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/sec1/` (`probe.*/run.sh` and `out.txt`, `probeH.*/run.sh` and `out.txt`), git 2.39.5, with `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`. The function under test is the paragraph's command verbatim with `REVIEWED=$1`. Nothing was written in the worktree except this file.

## Trust Boundary Map

```
B1 (new): [branch tip HEAD, written by the loop after the cap] → [merge-tree diff check, run by the loop itself] → [pass skips the cap decision and every review, goes to the gate]
B2 (new): [rubric's `Loop closed at` sha, written by the same loop] → [loop transcribes it as REVIEWED into the command] → [baseline treated as "reviewed"]
B3:       [refs/heads/main, moved by other sessions] → [git merge-tree --write-tree] → [expected tree outside docs/]
B4:       [merged tree of the new tip] → [scripts/build-loop.sh --check (gate_git, nrules/srules path floor, fp_gaps), from the gate's copy] → [main] (unchanged by this diff)
```

Input sources:

```
S1: refs/heads/main                        — runtime-mutable (other sessions merge) — trusted content (reviewed on main);
                                                untrusted for freshness (concurrency)
S2: REVIEWED (newest rubric's Loop closed  — runtime-mutable, written by the loop    — UNTRUSTED as proof that a review covered it;
    at sha, hand-substituted for the            under check                              tolerable as an exec token (hex sha) given S1
    placeholder `REVIEWED`)                                                              constraint
S3: HEAD tree of the branch                — runtime-mutable, loop-written           — UNTRUSTED (the subject of the check)
S4: checkout git config, .git/info/        — runtime-mutable, agent-writable          — UNTRUSTED as a source of check logic (H1);
    attributes, .gitattributes                                                         planted values out of scope (S1)
S5: the command text in                    — deploy-time (payload copy)              — trusted
    workflows/review-fix-loop.md
```

The diff adds a new relaxation at B1: a pass that would otherwise meet the cap decision skips both the decision and any critic read when a tree comparison exits 0. The comparison itself fails closed on every conflict shape probed. Its weak input is S2. The baseline sha is hand-transcribed by the same loop whose work is being bounded, and no script reads it or recomputes the check. B4 is unchanged and still runs on the new tip, which bounds what unreviewed `docs/` content can land.

## Findings

#### 1. The exemption's baseline (REVIEWED) is hand-transcribed and never recomputed, so a wrong-sha slip merges unreviewed code past the cap

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md:32`
**Boundary:** B2, B1
**Move:** 11 (enumerate bypasses), 5 (invert the access model)
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:** "`REVIEWED`, the newest rubric's `Loop closed at` sha) merged with the default branch, which is when `git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)" HEAD -- ':(top)' ':(top,exclude)docs/'` exits 0: the loop runs its tests, puts that command and its exit in the commit body, and finishes."

The check is exact with respect to the sha it is given, but nothing ties that sha to a review. `REVIEWED` is a placeholder the loop fills in by hand, and the result is self-reported in a commit body that no gate reads (`rg -n -i "cap decision|cap-exceeded|Iteration [0-9] of" scripts hooks` returns nothing, and `rg -n "Loop closed at" scripts hooks` returns nothing). Two honest slips turn into an unreviewed merge, each confirmed by execution. (a) **Probe case C:** the loop substitutes the tip, or any sha at or after it, for REVIEWED. With the real R the check gives `exit=1`. With `HEAD` after an unreviewed edit to `src/a` it gives `exit=0`, because merge-tree(main, HEAD) is HEAD's own tree once main is merged in. (b) **Probe case D:** the baseline names a post-review fix commit, for example a rubric line written with the sha after a fix rather than the reviewed HEAD. The check gives `exit=0` and the unreviewed fix rides along. Without this paragraph, both slips would have stopped at the cap decision. With it they reach the gate (B4), which judges paths and failure-pattern gaps, not whether a review covered the code. Slip (b) partly predates this change: a wrong `Loop closed at` already narrows the next review's range. Slip (a) and the skip of the cap decision are new. Per S1 this is an honest-slip mechanism, not a hostile one, so it stays in scope. Severity is held at Medium by the floor rule. Confidence is Medium because both slips need a mis-transcription that the paragraph's wording makes unlikely but does not prevent.

**Recommendation:** Per S4 (mechanical steps in tested scripts), compute the exemption in a script rather than in prose. The best home is the gate's own copy, `build-loop.sh --status/--check`, using `gate_git` (which also settles H1 cleanly; see Finding 3). It would read REVIEWED from the `Loop closed at` line of the newest rubric in the tip's tree, require `git merge-base --is-ancestor REVIEWED HEAD` and REVIEWED ≠ HEAD, and print one `unchanged-since-review` line. Short of a script, require the commit body to carry the literal REVIEWED sha, the main sha merged and the merge-tree tree id, so an audit can recompute the claim later even after refs/heads/main moves.

#### 2. Post-cap `docs/` content, including docs-side conflict resolutions and new files under `docs/`, lands with no critic read

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:32` (the `':(top,exclude)docs/'` pathspec)
**Boundary:** B1, B4
**Move:** 11
**Confidence:** High (on the mechanism); exposure judged from read-static gate code
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** "when the new tip matches, outside `docs/`, the last reviewed tip"

The exemption compares nothing under `docs/`, so anything the post-cap pass writes there goes unread by critics. Executed results: an executable `docs/run.sh` added after review gives `exit=0` (case G), a `docs/link -> ../src/a` symlink gives `exit=0` (case I), and a docs-only branch checked against another branch's already-merged rubric sha gives `exit=0` (case H2). The fact-check's probe 2 shows a docs-only conflict resolution also passes. This is rated Informational, below the floor rule, because no reachable security property breaks. Nothing in the repo runs files under `docs/`: `health-check.sh:500-516` only lints `*.sh` and `*.bats` there. The gate's self-merge floor still runs on every merged path. It refuses non-file modes (`build-loop.sh:1414`: "a self-merge lands only modes 100644 and 100755"), the constraints doc (`:1426`: "the user's constraints doc, which every loop prompt carries"), the cycle's own files (the questions files and roadmap), decisions, human-author, instruction-imported `.md`, and "a working doc or review that is not the brief's own" (`:448`). An owner-approved merge has the owner's read. What remains is prose in the brief's own research doc and in non-floored `docs/*.md`. That carries no execution path, and the research doc's Residual-risk section already accepts it in spirit. Note one interaction: the floor list above is read-static. I did not run `--check` against a post-cap `docs/` edit.

**Recommendation:** No change needed for security. Optionally, name in the paragraph or the research doc's Residual risk that post-cap `docs/` edits get no critic read and are bounded only by the gate's path floor, so a later widening of the floor's exemptions is weighed against this.

#### 3. The check runs `git merge-tree` in the loop's own checkout, so agent-writable merge config or attributes can shape its result (out of scope (constraints S1))

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:32`
**Boundary:** B3, S4
**Move:** 1 (trust boundaries)
**Confidence:** Low (merge-driver honouring by `--write-tree` not probed)
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** "`git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)" HEAD`"

The gate computes its own merge with `gate_git` "in the gate repository, so no repo config or checkout .gitmodules hides a moved gitlink" (`build-loop.sh:1692-1693`). The exemption instead runs plain `git` in the loop's checkout. There, `merge.*` settings, `.git/info/attributes` and merge drivers could turn a code conflict into a "clean" tree that matches a hand-resolved HEAD. Reaching this needs planted git config or attributes, which is out of scope under S1. The H1 reading is that the command text comes from the payload copy and only its inputs come from the checkout, and the cap itself is already loop-side discipline with no script behind it. So this does not breach H1 as a new gate, but it is one more reason to move the check into the gate (Finding 1's recommendation).

**Recommendation:** None beyond Finding 1. If the check moves into `build-loop.sh`, run it through `gate_git`.

## Tested bypass candidates (move #11)

| # | Candidate | Result | Disposition |
|---|---|---|---|
| A | modify/delete conflict (main deletes `src/a`, R modifies it), resolved by delete | `exit=128` | fails closed |
| B | binary conflict, resolved by taking main's side | `exit=128` | fails closed |
| C | REVIEWED = HEAD after an unreviewed code edit | real R `exit=1`; HEAD `exit=0` | Finding 1 |
| D | REVIEWED = a post-review fix commit | `exit=0` | Finding 1 |
| E | refs/heads/main moved by another session after the loop's merge | `exit=1` | fails closed (availability cost only: an unneeded cap decision) |
| F | mode-only change outside `docs/` (`chmod +x src/a`) | `exit=1` | detected |
| G | new executable script under `docs/` | `exit=0` | Finding 2 |
| H1 | another branch's (already merged) rubric sha as REVIEWED, branch has code | `exit=1` | fails closed |
| H2 | same, docs-only branch | `exit=0` | Finding 2 (no code to review) |
| I | symlink under `docs/` pointing into `src/` | `exit=0` | Finding 2 (self-merge floor refuses mode 120000, read-static) |
| — | content conflict, unknown or empty REVIEWED | `exit=128` (fact-check Claim 2) | fails closed |

## Untested bypass candidates

- **git older than 2.38** (`--write-tree` unknown): expected to be a usage error with empty output, so `git diff` exits 128 and fails closed. Not run, because no older git is available.
- **Shallow clone or missing objects** for REVIEWED or main: expected to fail closed via an empty substitution. Not run.
- **rename/rename, rename/delete and directory-rename conflicts:** expected to print conflict lines, so exit 128. Not run.
- **A `.gitattributes` merge driver (for example `merge=union`) on code paths**, in either a reviewed root `.gitattributes` or `.git/info/attributes`: could make merge-tree resolve a code conflict "cleanly". The planted variant is out of scope (S1). The reviewed-attributes variant was not probed.
- **Pathspec case** (`Docs/` on a case-insensitive filesystem): the pathspec is case-sensitive, so `Docs/` is compared, which errs in the strict direction. Not run.

Because these remain, the check does not appear in Endorsement Claims.

## Endorsement Claims

- **Claim:** The gate's path pass in `check_line` runs `nrules` on every path the tip's merge changes, and for a self-merge brief runs `srules`, independent of whether the loop took the exemption.
  **Location:** `scripts/build-loop.sh:1686-1739`
  **Evidence:** read-static
  **Verified:** read `check_line` from the `merge_result` call through the `rubric_lines` call. The per-path loop calls `nrules ... "${sm:+strict}"` and, when no deny is set and `sm` is set, `srules`.
  **Not verified:** that the dev cycle's merge of a post-exemption tip always goes through `--check` (`skills/dev-cycle/SKILL.md` step 7 and step 9 not re-read for this path), and the floor's result on a real post-cap `docs/` edit (no `--check` run).

## Primitive sweep

Primitive: shell exec of a prose command with hand-substituted text (`$(...)` command substitution)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `workflows/review-fix-loop.md:32` (the `REVIEWED` placeholder inside a shell line the loop types) | S2 rubric sha, S1 refs/heads/main | `$(...)` quoted; no validation that REVIEWED is a hex sha | cleared: S2 is the loop's own rubric line, and shell metacharacters there need a hostile author (out of scope, S1). Finding 1 recommends a script, which would also make REVIEWED a `"$1"` argv element per the repo's Code rule |
| `test/skills/review-fix-discipline.bats:77` | S5 constant text | `grep -qF` on a constant | cleared: fixed string, no exec of repo data |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Hand-transcribed REVIEWED, never recomputed: a wrong-sha slip merges unreviewed code past the cap | Medium | B2, B1 | `workflows/review-fix-loop.md:32` | Medium |
| 2 | Post-cap `docs/` content lands with no critic read (bounded by the gate floor) | Informational | B1, B4 | `workflows/review-fix-loop.md:32` | High |
| 3 | merge-tree runs under checkout config and attributes, out of scope (constraints S1) | Informational | B3 | `workflows/review-fix-loop.md:32` | Low |

## Overall Assessment

The exemption fails closed on every conflict shape probed: content, modify/delete, binary, unknown sha, empty sha and a moved main. It also detects mode-only code changes, so a conflict resolution in reviewed code cannot pass it. The security cost of that strictness is only availability. As fact-check Claim 10a found, a conflict send-back in reviewed code still meets the cap decision, which is a coverage gap against the brief's goal, not a security defect. The one in-scope weakness is Finding 1. The check is only as good as the sha the loop types for `REVIEWED`, and nothing outside the loop recomputes it. So the honest slips "used the tip" and "used a post-fix sha" turn into an unreviewed merge that the cap decision would have caught before this change. This is fixable in place, without an architectural change. The most important step is to move the computation into a tested script, ideally the gate run through `gate_git`, that reads REVIEWED from the rubric itself and checks it is a strict ancestor of HEAD. Failing that, record the literal shas in the commit body. No HALT pattern matched. No findings beyond the above within the code paths read. The one endorsement claim is read-static and pending execution verification.

## Goal-Alignment Note

- **Success criterion (restated verbatim):** a markdown report saved to docs/reviews/security-review-2026-12-01-auto-send-back.md in the worktree, structured per the security-reviewer skill.
- **Answered:** yes. Every focus item was checked by execution: conflict resolution, binary and modify/delete conflicts, a wrong REVIEWED sha, executable content under `docs/`, a stale refs/heads/main, and whether the exemption fails closed. Results are in the bypass table.
- **Out of scope:** hostile-author bypasses (planted config, attributes, a forged rubric line), per S1. They are reported once as Finding 3. Also out of scope: the coverage gap for conflict send-backs, already escalated by the fact-check (Claim 10a/3a), and the precision of the commit message and research-doc wording.
- **Escalate:** Finding 1 to the orchestrator for a 🟡 decision: either move the check into a script or gate, or accept it as a named residual in the research doc with the literal-sha audit line added.
- **Decisions I made:** I rated Finding 2 Informational rather than Medium, because no tooling executes `docs/` files and the gate's self-merge floor refuses the `docs/` paths that feed loops and gates. That floor reading is read-static.
