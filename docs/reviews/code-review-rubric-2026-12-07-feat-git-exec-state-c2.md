Commit: 88bd68ab
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Cap decision (iteration 3 of 3 ended without convergence): escalate.** The summary is in the research doc's sections "Iterations (3 completed)" to "Recommended action". The fixes for pass 3 are committed but no pass has reviewed them.

**Scope:** `feat/git-exec-state-c2`. Pass 1 covered the full branch `e9e38cce..a0585514` (`--loop-pass`). Pass 2 was a final confirming pass over the full branch at c0c5e0af: three fact-check runs, security, plus API, architecture and performance in one combined agent. Pass 2 was not clean, and its rows are A8 to A12, fixed in c311217d and 88bd68ab. Pass 3 was a final confirming pass over the full branch at 88bd68ab, with the same agents. It was not clean either; its rows are A13 to A16 and C18, and their fixes have not been reviewed. It reached the cap. | **Reviewed:** 2026-12-07 | **Status: 🟡 PASS WITH NOTES** — 0 red items; every amber is fixed or carries a revisit trigger, and A4 also carries an owner question.

Pass 2 reports: `code-fact-check-report-2026-12-07-git-exec-state-c2-final-r1.md` to `-r3.md`, `security-review-2026-12-07-git-exec-state-c2-final1.md`, `combined-review-2026-12-07-git-exec-state-c2-final1.md`. Pass 1 reports: `docs/reviews/code-fact-check-report-2026-12-07-git-exec-state-c2-p1.md`, `security-review-2026-12-07-git-exec-state-c2-p1.md`, `performance-review-2026-12-07-git-exec-state-c2-p1.md`, `api-consistency-review-2026-12-07-git-exec-state-c2-p1.md`, `architecture-review-2026-12-07-git-exec-state-c2-p1.md` (all in `docs/reviews/`).

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A `set -u` death in the sourced scan (a renamed private local) killed `ges_run`'s subshell: section 7c printed only its heading, and baseline mode printed nothing and exited 1. This broke H2 and the "one line, exit 0" contract. `scripts/lib/git-exec-state.sh` `ges_run` | Error handling | Medium | Fact-check (claim 10b, Incorrect) + security 2 + API 1 + architecture 1 | for-author | — | Fixed | `ges_run` now turns any non-zero exit into a NOT checked line, or `refuse baseline: the state was NOT checked: ...` in baseline mode, and exits 0. Tested with a renamed `_snap_bytes`. |
| A2 | A remote URL's userinfo reached section 7c in plain text as an F-record path when an `insteadOf` rule with a relative base rewrote it. The same text could reach a NOT checked reason. `GES_PERL`, `ges_snapshot` | Security (secrets) | Medium | Fact-check (claim 7, Incorrect) + security 3a | for-author | — | Fixed | Path parts holding an `@` are hashed, and the reason line replaces them with `(hidden)`. The secrets test covers the relative-base case. |
| A3 | The standard-worktree filter dropped every hook under a loop worktree's path. That hid hooks main's config runs from there: an absolute hooksPath, a bare remote, a separate git dir. `GES_PERL` | Security (filter) | Medium | Fact-check (claim 9) + security 4 | for-author | — | Fixed | Only hooks under `<worktree>/<relative core.hooksPath value>` are dropped. Two new change cases (an absolute hooksPath into `.worktrees/in`, a bare remote in it) pass. |
| A4 | Any answer approved the baseline, `[2]`/`drop` included. `ges_baseline` | Security (approval) | Medium | security 1; security final 2 (an ANSWERED entry with no answer line is accepted too) | for-author | — | Fixed (part) | `drop` now refuses. Owner question: research doc §4 (options [1] keep, [2] `seen` only, [3] judgment entry; tentative [1]). Prose stays accepted, because a `you: fyi` entry is answered `seen`, which the option rule reads as unrecognized. This is listed in the research doc's residuals. Revisit trigger: an owner answer in prose that declines a 7c entry, or a change to the fyi answer grammar. |
| A5 | The two scan files are now both host tools (decision-log row 71) and image gate code, and no decision row or scan header records it. `install.sh` staging, `GATE_CODE` | Architecture | Coupling | architecture 2 | for-author | — | 🟡 Open | Deferred, so host tools stay untouched on this branch. The research doc's "For the dev cycle" asks for a decision-log row on landing and a scan header note (a host-tool edit). Revisit trigger: the first change to `devcontainer-config/cc-exit-scan.sh` after this merges. |
| A6 | `GES_PERL` copies scan knowledge: the record format, `scan_std_worktrees`' layout rule, `/workspace` and (since c0c5e0af) the hooksPath resolution. A format change could let a link target pass unhashed. | Architecture | Coupling | architecture 3 | for-author | — | Fixed (part) | `/workspace` is now passed in as `GIT_EXIT_SCAN_CONTAINER_WS`. An unknown record type dies (fail closed), and the secrets and change tests run against the real scan, so a format change fails tests before a merge. Revisit trigger: any change to `_snap_file`'s attrs format, `scan_std_worktrees`, `_snap_path`, `_snap_hooks`, `_snap_entry_hooks`, `_snap_remote` or `_snap_config` (combined final2 architecture 1). |
| A8 | An `@` part survived in a C record's config path and in gitdir/commondir targets, so userinfo reached the baseline once a repo existed at the path the URL made | Security (secrets) | Medium | Fact-check final r1, r2, r3 (Incorrect) | for-author | — | Fixed | Fixed in c311217d: GES_PERL hashes an `@` part in any field. The secrets test puts a bare repo at that path. |
| A9 | A relative global `core.hooksPath` shadowed main's absolute one into a loop worktree, which hid its hooks; an embedded repo's relative value did the same | Security (filter) | Medium | Fact-check final r1; security final 1 | for-author | — | Fixed | Fixed in c311217d: `@rel` uses main's own config values when it has any. Tested. The symlink route (`hooks -> .worktrees/in/hooks`) needs a planted link, which constraints S1 puts out of scope. |
| A10 | A local-path remote made every new loop worktree read as a change | API (noise) | Medium | Fact-check final r3 | for-author | — | Fixed | Fixed in c311217d: per-worktree resolutions of a local-path remote are dropped. Tested in test 3. |
| A11 | c0c5e0af's drop matched any depth under `<worktree>/<rel>`, so a repo nested in a worktree's hooks dir had invisible hooks (a regression) | Security (filter) | Medium | combined final, API 1 + architecture 1 | for-author | — | Fixed | Fixed: the drop is exact-depth, the dir and its entries only, as `_snap_hooks` lists. The in/sub change case fails on c311217d and passes now. A6's trigger now names `_snap_path`, `_snap_hooks` and `_snap_entry_hooks`. |
| A12 | A `drop` refusal shares the `refuse baseline:` prefix with tool faults, so the skill would re-run the mode and re-file the work item each cycle | API | Inconsistent | combined final, API 2 | for-author | — | 🟡 Open | Tied to A4's owner question (research doc §4): the answer decides the outcome word and the skill clause. Revisit trigger: that answer, or a second `refuse baseline: ... answered drop` line in a cycle record. |
| A13 | Entry order and count in a config file are not compared, so `git config --add` can make an already-recorded, overridden value effective with no change shown | Security | Medium | security final2 1 | for-author | — | 🟡 Open | Residual in the research doc. The scan emits sorted unique records, so a fix needs a host-tool edit (an order digest), grouped with A5. Revisit trigger: that edit, or a single-valued exec key appearing twice in any recorded config. |
| A14 | The `@` rule in records stopped at a space, so the part of a userinfo before a space leaked (a regression from c311217d); 88bd68ab's "same rule" claim was false | Security (secrets) | Medium | combined final2 API 1; fact-check final2 r1, r3 (Incorrect) | for-author | — | Fixed (unreviewed) | The rule is now the whole `/`-segment, which matches the reasons. The secrets test's password has a space. The test fails on 88bd68ab. |
| A15 | A hooksPath that main reads through an include fell back to pooling every config, which brought A9 back; an embedded repo's relative value did the same when main had none | Security (filter) | Medium | combined final2 API 2; security final2 2 | for-author | — | Fixed (unreviewed) | Hooks are dropped by relative value only when no config sets an absolute hooksPath (fail closed). The in/h case uses an include, and it fails on 88bd68ab. |
| A16 | A token outside userinfo (a path segment or query string) in a URL made local reached 7c in plain text | Security (secrets) | Medium | security final2 3 | for-author | — | Fixed (part, unreviewed) | The path of a missing remote is hashed whole (tested with `https://g/SECRET4/r`). A repo that exists at such a path is a residual in the research doc. |
| A7 | Value hashes are 64 unsalted bits, so a low-entropy password in a remote URL could be guessed offline from a committed entry. | Security (secrets) | Medium | security 3b | for-author | — | 🟡 Open | Residual in the research doc. Tokens are high-entropy. Revisit trigger: a repo the dev cycle runs in has a remote URL with a password rather than a token, or a 7c entry is posted outside the owner's repos. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The lib header said the Dockerfile adds the scan; `install.sh` stages it | Fact-check 18, API 3 | Low | for-author | — | Fixed |
| C2 | Commit a7bc088a's message describes the Dockerfile COPY that a0585514 replaced. It cannot be edited without a rebase, which the build loop forbids. | Fact-check 27 (Stale) | Low | for-author | — | Won't-Fix (immutable; a0585514's message records the switch) |
| C3 | `ges_global` declares the locals its reached code reads, not all of `git_exec_snapshot`'s | Fact-check 10a | Low | for-author | — | Fixed (comment now says so; a miss dies, then A1's NOT checked) |
| C4 | The timings could not be verified (the reviewers measured 6 to 9 s warm) | Fact-check 12, performance 1 | Low | for-author | — | Fixed (doc gives the range) |
| C5 | The scan walks the whole checkout with no time limit; `external/` is 85% of the walk | performance 1 | Medium (cold path) | for-author | — | Deferred (residual in the research doc; revisit if the digest exceeds 60 s or a hang is seen) |
| C6 | A death leaked the scan's temp dirs | performance 2, fact-check 16 | Low | for-author | — | Fixed (`TMPDIR` set to `ges_run`'s dir) |
| C7 | The test file runs the whole digest per case (33 s) | performance 3 | Info | for-author | — | 🟢 Open |
| C8 | Baseline mode's no-temp-dir line was outside its documented prefixes | API 2 | Low | for-author | — | Fixed |
| C9 | The missing-lib message omitted "a symlink" | API 4 | Low | for-author | — | Fixed |
| C10 | `dev-cycle.bats`' section list lacked 7c | API 6 | Low | for-author | — | Fixed |
| C11 | A removed `branch.*` entry counts as data | security 5 | Info | for-author | — | Deferred (residual in the research doc) |
| C12 | The installer should name the staged host tools once, checked against GATE_CODE | architecture 4 | Minor | for-author | — | Deferred (revisit when a third scan helper is staged) |
| C14 | GES_WHY's `@` filter split on spaces, unlike GES_PERL | security final 3, API final 4 | Info | for-author | — | Fixed; reopened by pass 3 (A14) and fixed again |
| C15 | A writable staged scan is not detected by the digest | Fact-check final r3 | Low | for-author | — | Won't-Fix (the doc now says so; the host `stat` step is the check) |
| C16 | Stale or imprecise text: the default-branch comment, the header's drop rule, the first-run line, research §3 and the timings | Fact-check final r2 | Low | for-author | — | Fixed |
| C17 | Test 3 covers only the `./x/` spelling | API final 3 | Minor | for-author | — | 🟢 Open (the in/sub case uses the plain spelling) |
| C18 | A remote named by path in `branch.*.remote`/`pushRemote`/`remote.pushDefault` read as a change in each new worktree | fact-check final2 r3 | Low | for-author | — | Fixed (unreviewed) |
| C19 | Comments and doc wording: the drop rule's spelling limits, "not drop", W fields, plan size, the FP list, the test title | fact-check final2 r1, r2 | Low | for-author | — | Fixed |
| C20 | `@rr` and `@rel` compare raw values with `%q` paths; quoted spellings over-report | combined final2 API 3 | Minor | for-author | — | 🟢 Open (over-reports, never hides) |
| C13 | The first write-mode flag and the first `.git` state file set new conventions | API 7 | Info | for-author | — | 🟢 Open |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `integrate/q076` / 2026-09-27 | A bare-layout repo in a working-tree dir not named `.git` is not walked by the exit scan | 🟢 Consider → Defer (documented limit) | Per-repo cost; the scan is a tripwire | Inherited: section 7c uses the same walk; a bare local remote is still reached through its remote record (tested). |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The reads run nothing (H1) | ✅ Confirmed | `test/scripts/git-exec-state.bats` "the reads run nothing": a planted hook, fsmonitor and filter leave no marker; unhardened `git status` makes it | Fact-check 11, security | for-orchestrator-synthesis |
| The scan is sourced by physical path, never from beside a link | ✅ Confirmed | `scripts/lib/git-exec-state.sh` `GES_SCAN` `cd -P`; the bats decoy test; the security probe | Fact-check 6, security | for-orchestrator-synthesis |
| install.sh staging lands in the boundary manifest's claude-home and leaves the bare-host install untouched | ✅ Confirmed | `devcontainer-config/install.sh` `install_devcontainer`; the `cc-isolated-functions.bats` staging tests | Fact-check 2-5 | for-orchestrator-synthesis |
| GATE_CODE and its pinned copies changed in lockstep (9 to 11 checks) | ✅ Confirmed | `build-loop-orchestrator.bats` pins | Fact-check 25, API | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied. Architecture ran because the diff adds a module and an edge from `scripts/` into `devcontainer-config/`. Test-strategy did not run, because tests changed with the source.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/lib/git-exec-state.sh` `ges_run` / `ges_global` | fact-check 10b, 16, 20; security 2; API 1, 2; architecture 1; performance 2 | composed → A1 (one fix covers the silence, the exit code and the temp leak) |
| 2 | `GES_PERL` | fact-check 7, 9; security 3a, 4; architecture 3 | split → A2, A3, A6 (separate mechanisms) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see "Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
