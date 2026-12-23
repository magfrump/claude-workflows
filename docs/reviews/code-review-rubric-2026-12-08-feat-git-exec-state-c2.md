Commit: 0db1227d
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `feat/git-exec-state-c2`, dispatch 2 (after the owner's answers Q-433 [1], redesign, and Q-434 [2], seen-only accept). Dispatch 1's loop ended at its cap with `escalate`; its rubric is `code-review-rubric-2026-12-07-feat-git-exec-state-c2.md`. The owner's answer starts a new loop here. Pass 1 (`--loop-pass`, k=1) reviewed `88bd68ab..09aa2e88`: dispatch 1's unreviewed fix batch (438d1444) and the redesign (09aa2e88). Pass 2, the final confirming pass (no `--loop-pass`, k=3), reviewed the full branch `main...014fab74`; not clean (ambers A9-A11), fixed in 721552cc. Pass 3, final confirming again (k=3), reviewed `main...0db1227d`: no red; ambers A12-A14 open. That ends iteration 3 of the bound Q-433 [1] granted, so the cap decision below is recorded and no fix follows it. Delivery mode: a shared context file and the saved diff, read whole by every agent. | **Reviewed:** 2026-12-08 | **Status: 🟡 at the cap: escalate (below)**

Reports (all in `docs/reviews/`): `code-fact-check-report-2026-12-08-git-exec-state-c2-d2p1.md`, `security-review-2026-12-08-git-exec-state-c2-d2p1.md`, `performance-review-2026-12-08-git-exec-state-c2-d2p1.md`, `api-consistency-review-2026-12-08-git-exec-state-c2-d2p1.md`, `architecture-review-2026-12-08-git-exec-state-c2-d2p1.md`. Pass 2: `code-fact-check-report-2026-12-08-git-exec-state-c2-final-r{1,2,3}.md`, `security-review-...-final.md`, `performance-review-...-final.md`, `api-consistency-review-...-final.md`, `architecture-review-...-final.md`. Pass 3: the same names with `final3` (`-final3-r{1,2,3}` for the fact-checks).

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The seen-only accept rule read only the entry's answer line. A prose objection in the owner's answers file never conflicted, because `OPTION_AWK` reads `seen` and prose alike as unrecognized. `scripts/lib/git-exec-state.sh` `ges_baseline` | Security (approval) | Medium | security 1 (probed) | for-author | — | ✅ Fixed | 7468d58b: `ges_seen_files` reads every answers-file line `check_answer` compares with the seen-aware option. Accepts only when all read keep. The test uses the probe's two lines and fails without the check. |
| A2 | `ges_global` re-declared about 35 of the scan's private locals, four of them new, and a missed array fails silently. `scripts/lib/git-exec-state.sh` `ges_global` | Architecture | Coupling | architecture 1 | for-author | — | ✅ Fixed | 7468d58b: extra files after `tags` (`_snap_extra` in the scan). The lib no longer names a `_snap_` local. |
| A3 | `GES_SEEN_AWK` rewrites `ANSWER_AWK`'s text and depends on one literal `function option(`. A miss was a parse error with a misleading reason. | Architecture | Coupling | architecture 2 | for-author | — | ✅ Fixed | 7468d58b: built from `OPTION_AWK`, with a load-time shape guard (refuses "the answer reader could not be built"). `dev-cycle-read.sh`'s comment names the consumer. |
| A4 | A `declined:` (or `refuse baseline:`) line re-filed a work item every cycle. The "new entry" did not say it carries the hash line. `skills/dev-cycle/SKILL.md` 7c lines | API | Inconsistent | api 1 | for-author | — | ✅ Fixed | 7468d58b: "one agent work item unless one names that entry", and the explanation is a new `you: fyi` entry carrying the hash line. |
| A5 | The scan header's list of shared locals missed the five new ones and still called `_snap_seen` "walked dirs". | Docs | Stale | fact-check 1; api 2 | for-author | — | ✅ Fixed | 7468d58b |
| A6 | Research doc stale: "Remaining Must Address" still listed A4/A12/A13 as open; "a `drop` answer refuses"; counts (399, near 420, about 60). | Docs | Stale | fact-check 10, 13, 19; api 4 | for-author | — | ✅ Fixed | 7468d58b |
| A7 | Value hashes are 64 unsalted bits (carried from dispatch 1's A7). | Security (secrets) | Medium | dispatch 1 security 3b | for-author | — | 🟡 Acknowledged | Residual in the research doc. Revisit trigger: a repo the dev cycle runs in has a remote URL with a password rather than a token, or a 7c entry is posted outside the owner's repos. |
| A9 | The answers-file check windowed by the raw Opened: text, while `check_answer` blanks a date `realday` rejects. With an unreal date (`2026-13-45`) or one with trailing text, an objection in an answers file was skipped and the baseline written. `scripts/lib/git-exec-state.sh` `ges_baseline` | Security (approval) | Medium | fact-check r1 13/27, r2 15/37/38, r3 13/29 (all three, executed); security 1; api 2; architecture 1 | for-author | — | ✅ Fixed | 721552cc: `realday "$o" \|\| o=""` before `ges_seen_files`. The test case fails without it. Architecture's fuller fix (check_answer exports its window) is noted for a later change. |
| A10 | Hooks in an embedded repo under a relative `core.hooksPath` (or `core.attributesFile`) in the container's global config are not recorded. Hardened git reads no global file per embedded repo, and the extra files resolve relative values against the main checkout only. | Security (detection) | Medium | security 2 (executed) | for-author | — | 🟡 Acknowledged | Residual in the research doc. Setting a relative global hooksPath is itself a recorded change (a C record in the main context), so the owner sees the precondition first. Revisit trigger: any accepted baseline whose global config holds a relative `core.hooksPath` or `core.attributesFile`, or a 7c entry listing a change to one. |
| A11 | The skill tells the agent to quote the hash line, but the baseline mode skips fenced lines. A fenced hash line refuses after the owner answers `seen`. `skills/dev-cycle/SKILL.md` 7c | API | Inconsistent | api 1 (executed) | for-author | — | ✅ Fixed | 721552cc: the hash line goes on its own line outside any fence. |
| A12 | The objection check still writes a baseline over an objection in three shapes: (a) a real but wrong Opened: date (e.g. future) windows out an answers-file objection; (b) a second answer line in the entry is never read (ANSWER_AWK takes the first); (c) an answers-file line outside the `Q-NNN:` grammar (`**Q-001:** no`) is no row. Each needs the entry to read `seen` while the owner objected elsewhere. `scripts/lib/git-exec-state.sh:127-156` | Security (approval) | Medium (confidence Low) | security pass 3, finding 1 (executed) | for-author | — | Carried: code-review-rubric-2026-12-09-feat-git-exec-state-c2.md, carried-forward table (fixed in 1681d9e4; the class continues as A15, A16) | Proposed fix (not made, cap): read objections from every answers-file row with no Opened: window (an objection can only decline), and decline on any later entry answer line that does not read keep. |
| A13 | Wrong comments: `git-exec-state.sh:27` calls `scan_std_worktrees`' layout test "looser" (it is stricter, except on path bytes); the lib header's list of reader-lib names omits `realday` and `ANS_ROWS`. | Docs | Incorrect / Stale | fact-check pass 3 r1, r2 (Incorrect), r1, r3 (Stale); api 2, 3; architecture 2, 4 | for-author | — | Carried: code-review-rubric-2026-12-09-feat-git-exec-state-c2.md, carried-forward table (layout comment fixed in 1681d9e4; the name list continues as A17) | One-line comment fixes, not made (cap). |
| A14 | The outcome words do not follow the documented split. An answers-file option conflicting with the entry (`[2]`, and even entry `seen` with file `[1]`) prints `refuse baseline:`, not `declined:`; a read fault inside `ges_seen_files` prints `declined:`, so the skill tells the agent to revert. The lib comment (`:136-139`), research doc section 6, `dev-cycle.sh:91-92` and commit 7468d58b say otherwise. No path writes a baseline. | API | Inconsistent | api pass 3, 1; fact-check pass 3 r1-r3 (Mostly accurate); architecture 3 | for-author | — | Carried: code-review-rubric-2026-12-09-feat-git-exec-state-c2.md, carried-forward table (fixed in 1681d9e4; one edge continues as C24) | Proposed fix (not made, cap): `ges_seen_files` returns 2 on a fault and the caller refuses; map option conflicts to `declined:` or document them. |
| A8 | No decision-log row records the scan's two roles: host tool and image gate code (carried from dispatch 1's A5; the header half is done). | Architecture | Coupling | dispatch 1 architecture 2 | for-author | — | 🟡 Acknowledged | `docs/decisions/` belongs to the cycle. The research doc's "For the dev cycle" asks for the row on landing. Revisit trigger: this branch's merge entry. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A resource only worktree contexts reach is walked once per context (N+1), and is charged N+1 times against the 1 GiB hash cap. That fails closed. | performance 1, 2 | Low | for-author | — | Deferred (residual and header note; revisit if the digest exceeds 60 s or a NOT checked names the hash cap) |
| C2 | A bare repo at a relative remote path inside a loop worktree is dropped with it. The residuals did not name it. | security 2 | Info (S1) | for-author | — | Fixed (residual named, 7468d58b) |
| C3 | The unnormalised `W/../x` prefix, and records only worktree contexts reach, appear and go with loop worktrees: churn, not hiding. | security 3; fact-check 11, 22 | Info | for-author | — | Deferred (residual; revisit at the first such churn in a cycle record) |
| C4 | The worktree context is ambient state, and it was not reset after the embedded pass. | architecture 3 | Minor | for-author | — | Fixed (reset, and the header states the queue rule; 7468d58b) |
| C5 | Two "standard layout" rules (`GES_PERL`, `scan_std_worktrees`) differ, and nothing pins them together. | architecture 4 | Minor | for-author | — | Deferred (residual; revisit at the next change to either) |
| C6 | The `entry-order` record was never explained to the owner. | api 3 | Minor | for-author | — | Fixed (legend line, 7468d58b) |
| C7 | The accept rule also takes a bare `1`, and any third argument turned tag mode on. | api 5, 6 | Info | for-author | — | Fixed (comment says so; only `tags` turns tag mode on) |
| C8 | Commit 438d1444's message: A15's hooksPath rule and the A13 residual no longer describe HEAD. | fact-check 30b, 30e | Low | for-author | — | Won't-Fix (immutable history; 09aa2e88 records the replacement) |
| C9 | The research doc's "tested" covered a link plant only by probe. | fact-check 16 | Low | for-author | — | Fixed (bats case, 7468d58b) |
| C11 | `git_exec_snapshot` ignored an unknown third argument but still read the extras. | api 3 | Minor | for-author | — | Fixed (refused, tested; 721552cc) |
| C12 | `install.sh`'s new staging `mkdir ... \|\| exit 1` prints no ERROR line. | api 4 | Minor | for-author | — | Deferred (an install.sh change needs a Live-verified trailer; revisit at the next install.sh change) |
| C13 | Doc wording: "every queue carries its context" (the rule queue does not), the Plan's `ges_global`, "about 430", pre-mortem 6's `--file`, the layout rule's "holds nothing but". | fact-check r1-r3; api 6 | Low | for-author | — | Fixed (721552cc) |
| C14 | The scan file set is listed by hand in three places (`install.sh`, `ges_load`, `GATE_CODE`). A new helper fails closed as NOT checked. | architecture 4 | Minor | for-author | — | Deferred (revisit when the scan gains a sourced file) |
| C15 | Embedded `.git` target read before hashing: an over-cap `.git` file's error text changed ("too large to read"). Both fail closed. | fact-check r2; security endorsement 1 | Info | for-author | — | Acknowledged (records are identical; only the error text differs) |
| C16 | `ges_recorded` reads records oldest-first, each iteration (82 ms for 36 records); baseline mode reads each questions file three times. | performance 3, 4 | Info | for-author | — | Deferred (revisit if the digest's own time exceeds 1 s) |
| C17 | Out of scope under S1: a `.git` naming an outside worktree is dropped; values compared with line breaks folded to `?`. | security 3, 4 | Info (S1) | for-author | — | Acknowledged (named in the residuals as S1 cases) |
| C18 | The N+1 re-walk occurs on /workspace: `external/meta-formalism-copilot` has 10 linked worktrees whose `.git` files `find` lists before the repo's own, so its common dir is walked 11 times (about 0.7 s, 20% per iteration). Output unchanged. The research doc's "neither trigger exists on this checkout" and C1's note are wrong. | performance pass 3, 1 (measured) | Low | for-author | — | Open (proposed: walk non-`worktrees/` `.git` entries first in the embedded loop; correct the Cost line) |
| C19 | `_snap_url` / `_snap_walk_hits` comments say "once"; in tag mode it is once per context. The scan's top header still names only cc-isolated.sh and says "not the boundary manifest". | fact-check pass 3 r3; api 4 | Low | for-author | — | Deferred (revisit at the next scan change, which needs a host test) |
| C20 | The restated answers-file window and line parse can drift from `check_answer`/`ANSWERS_FILE_AWK` in the unsafe direction. | architecture pass 3, 1 | Minor | for-author | — | Deferred (revisit at the next change to `check_answer`'s window or `ANSWERS_FILE_AWK`) |
| C21 | Out of scope (S1): a crafted `branch "a.vscode-merge-base b"` subsection is left out of entry-order (its own record still shows). | security pass 3, 2 | Info (S1) | for-author | — | Acknowledged (S1) |
| C10 | An answers-file `seen` with no answer line in the entry declines. | architecture 2 | Info | for-author | — | Fixed (named as a residual: the cycle records answers in the entry) |

---

## Cap decision: escalate

Iteration 3 of the bound granted by Q-433 [1] (the owner's choice to redesign after dispatch 1's escalation) ended without an exit condition: ambers A12-A14 are open with no qualifying note. Split does not apply: all three are in the accept rule, which the rest cannot merge without. Decision: **escalate**.

## Iterations (3 completed in dispatch 2)

1. Pass 1 (`--loop-pass`, k=1, 09aa2e88): 0 red, 6 amber. Fixed in 7468d58b: answers-file objections, global config passed to the scan, the reader guard, the skill's work-item rule, stale docs.
2. Pass 2 (final confirming, k=3, 014fab74): 0 red, 3 amber. Fixed in 721552cc: Opened: date rule, hash line outside fences, misspelt mode refused.
3. Pass 3 (final confirming, k=3, 0db1227d): 0 red, 3 amber (A12-A14), not fixed (cap).

## Remaining Must Fix

None.

## Remaining Must Address

A12 (three objection shapes the accept rule misses), A13 (two wrong comments), A14 (outcome words). A7, A8 and A10 are acknowledged with revisit triggers.

## Convergence diagnosis

The scan's redesign converged (no finding on tag mode or hashing since pass 1); every amber since is in the accept rule's answers-file check, which reads objections with a grammar built for approvals.

## Recommended action

One more iteration: read objections from every answers-file row without the date window and from every entry answer line, separate fault from objection, fix the two comments; then a final confirming pass. Or ship with issues: every open amber needs the entry to read `seen` while the owner objected elsewhere, and none hides a record from the digest.

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `integrate/q076` / 2026-09-27 | The exit scan does not walk a bare-layout repo in a working-tree dir not named `.git` | 🟢 Consider → Defer (documented limit) | Per-repo cost; the scan is a tripwire | Inherited: section 7c uses the same walk. Not re-flagged. |
| `integrate/q076` / 2026-09-27 | Scan cost grows with embedded repos | 🟢 Consider → Defer | Fail-closed by design | Inherited: C1 is the tag-mode extension of it. |

---

## ✅ Confirmed Good

Pass 2's routed endorsements were verified by the three fact-check runs' own execution, not a separate Stage 2.5 dispatch:
- Launcher mode (no third argument) emits byte-identical records to main's scan: executed by security (65 lines) and fact-check r1, r2, r3 on separate fixtures.
- `install.sh` stages the two scan files from the staged commit into `claude-home/devcontainer-config/`, covered by `tree_hash`, and root-owned 0555: read by fact-check r1, r3 and security; the built image's modes are the research doc's host step.
- Values, key parts, W paths, link targets, `@` segments and missing remote paths are hashed: test 4 and fact-check r1-r3, residuals as stated.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

None skipped. Architecture ran because the scan's internal API gained a mode and a record format. Test-strategy did not run, because tests changed with the source.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/lib/git-exec-state.sh` `ges_baseline` / `GES_SEEN_AWK` | security 1; architecture 2; api 5 | distinct defects: one is a missed channel, one is text coupling, one is doc scope |
| 2 | `GES_PERL` drop line | security 2, 3; fact-check 22 | distinct defects: one is a residual list, one is path normalisation |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or carry a qualifying author note.
