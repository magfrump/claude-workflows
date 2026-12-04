Commit: d59141d3
Fact-check runs: 1, 3
# Code Review Rubric

**Scope:** fix/gate-pin-filter-drivers, pass 1 d76eb925..80cadb08 (loop pass, full branch); pass 2 d76eb925..d59141d3 (confirming pass, full branch, k=3, not clean) | **Reviewed:** 2026-12-03 | **Status: 🟡 CONDITIONAL PASS** — 4 amber item(s) awaiting resolution or justification (A4 reopened, A5 and A6 fixed in the pass-2 fix commit; A7 ships open with an author note; pass 3 confirms)

---

## 🔴 Must Fix

No red findings this pass.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `GIT_CONFIG` in the caller's environment makes fgit's `git config` read one other file, so no driver is found and the call runs every filter unpinned, with no refusal (`scripts/build-loop.sh:1039-1040,1056`) | Security | Medium | security-reviewer F1 | for-author | — | Fixed | The read runs as `env -u GIT_CONFIG git ... config`; bats case "--check pins a planted filter driver with GIT_CONFIG set" fails without the fix, passes with it. |
| A2 | Comment and research doc said the unpinned writes give "the content the owner's own git would"; false for lfs in global config, which git_harden never reads (`scripts/build-loop.sh:976-978`) | Docs | Incorrect (fact-check) | Fact-check claim 9b, security F3, api-consistency 4 | for-author | — | Fixed | Comment and research doc scoped to repository-local config; the global-config pointer behaviour (pre-existing) is a named residual for the cycle. The same overstatement in commit 80cadb08's body cannot be edited (only commits may be added); the fix commit's body corrects it. |
| A3 | Research doc said the reproduction fails 5 of 7 at main; it fails 6 of 7 (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11`) | Docs | Incorrect (fact-check) | Fact-check claim 1 | for-author | — | Fixed | Count corrected. |
| A4 | The usage header (`--check` and kept lines) and checkout_gate's comment did not name the new refusal causes and still said filters "are allowed" (`scripts/build-loop.sh:403-408,697-704,1672-1676`) | API | Minor | api-consistency 1; reopened by pass 2 api-consistency 1-2 and fact-check claim 5 | for-author | — | Fixed | Pass 1 fixed --check and kept; pass 2 found the --merge W list (:602-616) still silent, the submodule-listing refusal unnamed and the racily-clean case missing. All three added in the pass-2 fix commit. |
| A5 | fgit read filter names from the repository an absolute `GIT_DIR` (or `GIT_INDEX_FILE`/`GIT_WORK_TREE`) names, while a submodule's status drops it and runs its own filter unpinned; `--merge`, `--land-cycle`, `--start`, `--prompt` did not refuse these (`scripts/build-loop.sh` fgit) | Security | Medium | security-reviewer (final pass) F1 | for-author | — | Fixed | fgit refuses with FGIT_WHY when `stray_vars` prints any variable; bats case "--merge into W refuses with GIT_DIR set" fails without the line (merged), passes with it. |
| A6 | Commit 270999db's Notes say wt_base's whole-index scan is a residual "named in the research doc"; it was not | Docs | Incorrect (fact-check, k=3 unanimous) | Fact-check claim 1 (pass 2) | for-author | — | Fixed | The commit cannot be edited; the research doc now names the residual, so the note is true. |
| A7 | Commit 80cadb08's "(git-lfs) content their own git would" holds only for repository-local filter config | Docs | Incorrect (fact-check r3; r1, r2 Mostly accurate) | Fact-check claim 2 (pass 2) | for-author | — | 🟡 Open | Ships open: the commit is unmerged, so not Accepted-immutable, but the dispatch forbids rewriting the branch. 270999db's body, landing with it, corrects the claim, and the comment and research doc are scoped. Revisit trigger: if the branch is ever rebased or squashed before landing, rewrite 80cadb08's body then. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | fgit walks every index entry in bash to find gitlinks (~0.69 s per 100k files) | performance F1 | Low | for-author | — | Fixed (grep -z '^160000 ' first; exit 2+ refuses) |
| C2 | `--free-worktrees` repeats the scan per worktree under the dispatch lock | performance F2 | Low | for-author | — | Fixed by C1 |
| C3 | wt_base's status is limited to `.worktrees`, but fgit scans the whole index and every submodule | performance F3 | Low | for-author | — | Deferred: cost now ~ls-files time (0.02 s per 100k files); revisit if --start is measured slow |
| C4 | Two extra git processes per populated submodule; queue copies itself on pop | performance F4 | Informational | for-author | — | Won't-Fix (no realistic size where it matters) |
| C5 | Enumeration-to-call window: a driver written or a submodule populated in between is not pinned | security F2 | Low | for-orchestrator-synthesis | — | Deferred: named in fgit's comment and the research residuals; revisit if a loop is seen writing filter config during a gate run |
| C6 | A lying clean filter can still decide the ff's up-to-date check for an edit made after the pinned status | security F4 | Informational, out of scope (constraints S1) | for-orchestrator-synthesis | — | Won't-Fix (hostile author, S1) |
| C7 | Failing or hanging smudge can stop the ff part way through W (pre-existing) | security F3 | Informational | for-author | — | Deferred: named in research residuals |
| C8 | New refusal texts name the place by path ("in .", W's absolute path), not by role as siblings do | api-consistency 2 | Minor | for-author | — | Won't-Fix: the path is exact and the refusal's own prefix names the role |
| C9 | FGIT_NOTE missed the racily-clean case, and is appended to any status refusal once a driver is pinned | api-consistency 3, fact-check claim 16 | Minor | for-author | — | Fixed (wording names "just written" and an index-writing status); the broad append stays, its wording says "can" |
| C10 | FGIT_NOTE's "; " fragment shape is undocumented | api-consistency 5 | Informational | for-author | — | Fixed (fgit's comment states it) |
| C11 | fgit's DIR is repeated in each call's -C; 125 differs from gate_git's 3 | api-consistency 6 | Informational | for-author | — | Won't-Fix (DIR can differ from -C, as free_one's remove shows) |
| C12 | In wt_base FGIT_WHY/FGIT_NOTE are lost in `$(...)` | api-consistency 7 | Informational | for-author | — | Won't-Fix (fails closed with the function's generic refusal; documented in research) |
| C14 | "writes what the owner's own git would" also needs the selecting attribute to come from the repository (core.attributesFile is pinned to /dev/null); research doc :30 and :50 lacked the qualifier | Fact-check claim 3 (pass 2) | Mostly accurate | for-author | — | Fixed |
| C15 | Site table and state_gate comment named only --start / --merge; --prompt reaches wt_base and worktree add, --land-cycle reaches land | Fact-check claim 4 (pass 2) | Mostly accurate | for-author | — | Fixed |
| C16 | free_one printed a gate-side fgit failure inside "git refused (...)", nested parentheses | api-consistency (final) 3 | Minor | for-author | — | Fixed (FGIT_WHY prints on its own) |
| C17 | Research doc's "the refusal now ends with the way forward" false for wt_base | Fact-check claim 6, api-consistency (final) 4, security (final) Info | Mostly accurate | for-author | — | Fixed (doc names the exception; code stays per C12) |
| C18 | Performance final pass: F3 (wt_base whole-index scan, ~30 ms now) and F4 (processes per submodule) carried as Informational | performance-reviewer (final) | Informational | for-orchestrator-synthesis | — | Deferred (see C3, C4) |
| C13 | "the ff rewrites every path the restore wrote" misses a questions file the merge deletes; "git lfs install" should be `--local`; lfs_filter omits `process` | Fact-check claims 10, 11, 18 | Mostly accurate | for-author | — | Fixed |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `refactor/free-merged-loop-worktrees` / 2026-11-06 | `git worktree remove` trusts assume-unchanged and skip-worktree bits (`scripts/build-loop.sh` free_one) | 🟢 → Won't-Fix | flags are the owner's setup | Inherited, not re-flagged; fgit does not change it. |
| `feat/build-loop-u3b1` / 2026-10-12 | `--state`'s ok does not make the orchestrator's own plain git calls safe (a loop-planted fsmonitor in ~/.gitconfig) | 🟢 → accepted | outside the gate's own calls | Inherited; the same boundary applies to filters in the orchestrator's own git. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Empty clean/smudge/process plus required=false stops a configured lfs-shaped filter and does not refuse | ✅ Confirmed | `scripts/build-loop.sh:1050-1056`; executed probe P1a/P1b (status rc 0, no marker; without required=false rc 128) | Fact-check claim 12 (executed) | for-orchestrator-synthesis |
| Every fgit call site fails closed on a failed read | ✅ Confirmed (checkout_gate executed; land, wt_base, free_one read) | `rg -n 'fgit ' scripts/build-loop.sh` → 4 call sites, each `|| {...WHY...}` or `|| rc=128` | Fact-check claim 15, security endorsement | for-orchestrator-synthesis |

## Pass 2 notes

Pass 2 (k=3, verdict agreement 6/10 clusters): no behavioral Incorrect; every replicate executed the bats reproduction and git probes. Performance found the grep -z fix correct (0.029 s per 100k entries). Security confirmed pass-1 F1 fixed and cleared GIT_CONFIG_SYSTEM/GLOBAL, HOME/XDG_CONFIG_HOME, GIT_CONFIG_PARAMETERS and a relative GIT_DIR by execution. Single-sample review; absence of findings is not an attestation.

## ⏭️ Skipped Core Critics

None skipped.

## 🧩 Composition check

| Cluster | Span | Fragments | Disposition |
|---|---|---|---|
| `scripts/build-loop.sh` 975-981 | comment | fact-check 9b, security F3, api 4 | distinct defects: one comment, all three state the same mechanism and fix |
| `scripts/build-loop.sh` 1037-1056 | fgit | security F1, F2, performance F1, F4 | distinct defects: config-source blinding, timing window and loop cost are separate mechanisms |
