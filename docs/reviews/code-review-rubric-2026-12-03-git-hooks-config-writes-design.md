Commit: 23358c80
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** docs/git-hooks-config-writes-design, 6a62a204..23358c80 (full branch; research doc and this rubric) | **Reviewed:** 2026-12-03 (pass 1 at 47130810, pass 2 at 3d2fbca4, pass 3 at 23358c80, the loop's third and last iteration) | **Status: 🟡 PASSES WITH NOTES** — 0 red; pass 1's 8, pass 2's 7 and pass 3's 6 amber items fixed in the following commits. Pass 3 was not clean, so no `Loop closed at` line: the loop exits by its first exit condition (every Must Address resolved) at the cap, and pass 3's fixes have had no review pass of their own

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red items. Both fact-check Incorrects are claims in a design doc, so tier policy T puts them at 🟡.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Doc said the gate's own git calls run no plant. Its `git status` (`scripts/build-loop.sh:1642`, `:2038`) runs a planted clean filter under HARDEN (executed probe); the doc's C misses and sources row rested on it | Security / Fact-check | Medium (fact-check Incorrect, doc) | Fact-check claim 10b + security F1 | for-author | — | Fixed | Doc now states it in the sources table, "What runs a plant", C's misses and D's verdict. A new section records it as a residual, with a narrow gate fix offered to the cycle as a separate unit. |
| A2 | Doc cited "the test that holds HARDEN equal across its copies"; HARDEN has one copy (`scripts/lib/dev-cycle-read.sh:360`) | Fact-check | Incorrect (doc) | Fact-check claim 18 | for-author | — | Fixed | The citation went with the key list it supported (see A4). |
| A3 | The guard's `.claude` blanket rule; the one `install.sh` config read outside `repo_git`; cc-exit-scan's exit 3/4 and worktree note | Fact-check | Mostly accurate | Fact-check claims 3, 12, 13 | for-author | — | Fixed | Sources table rows reworded. |
| A4 | The key list reused from `install.sh` matched 4 of 13 keys that make git run a command (probe); cc-exit-scan rejects key lists for this reason | Security | Medium | Security F2 | for-author | — | Fixed | C now snapshots content (config key=value, hook hashes, include targets). Reusing cc-exit-scan became owner sub-question C1/C2. |
| A5 | No content hashing, so an edit to an existing hook or include target goes unflagged | Security | Medium | Security F3 | for-author | — | Fixed | Content, mode and target are in the spec, with "edited existing hook" and "changed value" tests. |
| A6 | The coverage table claimed `git -C`, submodules and global config, but C read one common dir | Security | Medium | Security F4 | for-author | — | Fixed | The table says next iteration, cycle repo only. `modules/**`, `commondir` and global config are in the snapshot; `git -C` elsewhere and embedded repos are listed as misses. |
| A7 | The baseline was a fingerprint line the cycle copied by hand; one miss resets it silently, and there was no "no baseline" output | Security | Medium | Security F5 | for-author | — | Fixed | The script owns the baseline file and prints "unchecked: no baseline". The flag repeats until an fyi entry is answered. |
| A8 | Whether `Bash(git config:*)` stops `git -C x config` is unverified | Fact-check | Unverifiable | Fact-check claim 17 | for-author | — | Fixed | Candidate A now marks it unverified, citing Q-176 as the evidence. A is rejected on S1 either way. |
| A9 | A `core.attributesFile` that unsets `filter` was offered as a gate fix; it does not stop a repository filter (probe, git 2.39.5) | Fact-check | Incorrect (doc) | Pass 2 fact-check r3 claim 34a | for-author | — | Fixed | Option removed; the residual section says why. |
| A10 | "`Bash(git config:*)` blocks the `git config --get` calls skills and scripts make": the reads are inside scripts, which a Bash rule never sees | Fact-check | Incorrect (doc) | Pass 2 fact-check r3 claim 25 | for-author | — | Fixed | Candidate A reworded. |
| A11 | Wording: FP-151, nested `.git` below a verified worktree root, `install.sh:231`, the launcher's exit after the worktree note, the G4 quote, four key families, lfs, two SHAs, the source of the pre-mortem wording, pass 1's count, cc-exit-scan in `PAYLOAD` but not the image, A1's wording | Fact-check | Mostly accurate | Pass 2 fact-check r1-r3 | for-author | — | Fixed | Each corrected in place. |
| A12 | The filter residual named two of the five gate call sites (`build-loop.sh:1642`, `:2038`, `:2063`, `:2073`, `:2261`) and left the H1 fix optional | Security | Medium | Pass 2 security 1 | for-author | — | Fixed | All five sites and the clean, smudge and process keys listed. Recommended to the cycle as an H1 roadmap unit. |
| A13 | The baseline mode adopted the current state when the owner answered, absorbing a plant made in between; a lost baseline re-baselined | Security | Medium | Pass 2 security 2 | for-author | — | Fixed | The baseline mode takes the acknowledged hash and refuses on a mismatch. The record keeps the hash, so a lost baseline reads as a change. |
| A14 | The global config, read through git, is empty under the digest's `GIT_CONFIG_GLOBAL=/dev/null` | Security | Medium | Pass 2 security 3 | for-author | — | Fixed | Read by path (the home and XDG global files), with a test under the hardened environment. |
| A15 | Config values (tokens in remote URLs, `http.extraHeader`) would land in committed entries | Security | Medium | Pass 2 security 4 | for-author | — | Fixed | Records hold hashes only, and the baseline is untracked in the common git dir. |
| A16 | The failure-pattern grep was said to match "40-odd" entries; it prints 61 (59 guard entries) | Fact-check | Incorrect (doc) | Pass 3 fact-check r3 claim 6 (r1 claim 1, r2) | for-author | — | Fixed | Count corrected to 61. |
| A17 | Rubric skipped-critics row gave pass 1's diff size (one file, 118 insertions) | Fact-check | Stale | Pass 3 fact-check r3 claim 5 (r2) | for-author | — | Fixed | Row updated to the current diff. |
| A18 | Wording: C2's enforcement files, decision-log row 53 vs 88, `git_harden` vs `HARDEN`, the `:971-973` comment's three calls, pass 1's pin test, FP-033's nature, pass 2's list short by two | Fact-check | Mostly accurate | Pass 3 fact-check r1-r3 | for-author | — | Fixed | Each corrected to the fact-check's wording. |
| A19 | Key names can carry a token (`url.<token URL>.insteadOf`), and the spec printed key names | Security | Medium | Pass 3 security 1 (probed) | for-author | — | Fixed | URL-bearing subsections are hashed; test added to the spec. |
| A20 | Baseline mode trusted whatever hash the cycle passed, not the answered entry's | Security | Medium | Pass 3 security 2 | for-author | — | Fixed | The mode takes the entry ID, requires `Status: ANSWERED` and reads the hash from the entry; tests added. |
| A21 | The recommended filter pin makes `git status` and `checkout-index` exit 128 on `required=true` filters such as lfs | Security | Low (raised to 🟡: it would refuse every lfs repo, the FP-113 shape) | Pass 3 security 3 (probed) | for-author | — | Fixed | `required=false` added to the pin; raw-content reading noted. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A `commondir` or `.git` pointer rewrite is out of scope under S1. It is noted only because the doc listed the pointer but not `commondir` | Security F6 | Informational | for-author | — | Fixed (both noted; `commondir` is in the snapshot) |
| C2 | IDE branch keys churn, so "no cost while nothing changes" was misleading, and the first-run fyi always fired | Pass 2 security 5 | Low | for-author | — | Fixed (a data-only allowlist goes to a digest line; the first run lists only non-default records) |
| C3 | C1 covers less than cc-exit-scan from day one, but the owner question called it future drift | Pass 2 security 6 | Low | for-orchestrator-synthesis | — | Fixed (stated in C, C1 and option [1]) |
| C4 | Allowlisted keys still changed the acknowledged hash, so an IDE checkout before the answer made "seen" fail | Pass 3 security 4 | Low | for-author | — | Fixed (the hash covers only records outside the allowlist; test added) |
| C5 | A loop that edits the baseline or forges a hash is hostile, out of scope under S1. Untested candidates for the unit's tests: `includeIf` targets, global include targets, the global attributes file, submodule filter names | Pass 3 security 5 | Informational | for-orchestrator-synthesis | — | Noted (listed in the doc's Review section for the unit) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `answers-2026-09-20` / 2026-09-21 | N2: guard Bash writes ungated for obfuscated spellings | 🟡 → Defer | TODO(N2) in the hook | Cited by the doc as B's known misses; not re-flagged. |
| `answers-2026-09-20` / 2026-09-21 | A8: WRITE_PRIMITIVE misses `python3 script.py`, `git config --global` and others | 🟡 → Defer | TODO(A8) in the hook | Cited by the doc as B's known misses; not re-flagged. |
| `answers-2026-09-20` / 2026-09-21 | N3: deny-rule spelling may match nothing (Q-049) | 🟡 → Defer | Host check Q-049 | Cited as A's unverified pattern risk. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A file-tool write to `/workspace/.git/hooks/x` or `/workspace/.git/config` gets no opinion from the guard today | ✅ Confirmed | Executed: classify_path printed "none" for both, and the whole hook deferred with a taint marker present (fact-check claim 2, executed) | code-fact-check | for-orchestrator-synthesis |
| The digest runs from the image copy through `d6.sh` | ✅ Confirmed | `skills/dev-cycle/SKILL.md:58-63` — "`( cd WT && bash /opt/claude-workflows/scripts/d6.sh SCRIPT ARG... )`" (fact-check claim 16, static, scope covers the routing rule) | code-fact-check | for-orchestrator-synthesis |

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Copy-only diff | `git diff --stat` at 23358c80: two `.md` files (the research doc and this rubric), 372 insertions; no code |
| api-consistency-reviewer | No public surface touched | No exported symbol, flag, schema or config key changed |

## 🧩 Composition check

| Cluster | Fragments | Disposition |
|---|---|---|
| doc :46 / :68 / :74 | fact-check 10b, security F1 | distinct defects: both state the same mechanism completely (filter in gate status); merged as A1 |
| doc :66-67 / :101 / :105 | security F2, F3, fact-check 18 | distinct defects: F2 key coverage, F3 content coverage, 18 a citation; each states its own fix |
