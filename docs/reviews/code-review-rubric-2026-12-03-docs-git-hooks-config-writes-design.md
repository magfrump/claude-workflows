Commit: 47130810
Fact-check runs: 1

# Code Review Rubric

**Scope:** docs/git-hooks-config-writes-design, 6a62a204..47130810 (full branch; one research doc) | **Reviewed:** 2026-12-03 | **Status: 🟡 PASSES WITH NOTES** — 0 red, 8 amber items, all fixed in the following commit; final confirming pass pending

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red items. Both fact-check Incorrects are claims in a design doc, so tier policy T puts them at 🟡.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Doc said the gate's own git calls run no plant. Its `git status` (`scripts/build-loop.sh:1642`, `:2038`) runs a planted clean filter under HARDEN (executed probe); the doc also leaned on this to dismiss D | Security / Fact-check | Medium (fact-check Incorrect, doc) | Fact-check claim 10b + security F1 | for-author | — | Fixed | Doc now states it in the sources table, "What runs a plant", C's misses and D's verdict. A new section records it as a residual, with a narrow gate fix offered to the cycle as a separate unit. |
| A2 | Doc cited "the test that holds HARDEN equal across its copies"; HARDEN has one copy (`scripts/lib/dev-cycle-read.sh:360`) | Fact-check | Incorrect (doc) | Fact-check claim 18 | for-author | — | Fixed | The citation went with the key list it supported (see A4). |
| A3 | The guard's `.claude` blanket rule; the one `install.sh` config read outside `repo_git`; cc-exit-scan's exit 3/4 and worktree note | Fact-check | Mostly accurate | Fact-check claims 3, 12, 13 | for-author | — | Fixed | Sources table rows reworded. |
| A4 | The key list reused from `install.sh` matched 4 of 13 keys that make git run a command (probe); cc-exit-scan rejects key lists for this reason | Security | Medium | Security F2 | for-author | — | Fixed | C now snapshots content (config key=value, hook hashes, include targets). Reusing cc-exit-scan became owner sub-question C1/C2. |
| A5 | No content hashing, so an edit to an existing hook or include target goes unflagged | Security | Medium | Security F3 | for-author | — | Fixed | Content, mode and target are in the spec, with "edited existing hook" and "changed value" tests. |
| A6 | The coverage table claimed `git -C`, submodules and global config, but C read one common dir | Security | Medium | Security F4 | for-author | — | Fixed | The table says next iteration, cycle repo only. `modules/**`, `commondir` and global config are in the snapshot; `git -C` elsewhere and embedded repos are listed as misses. |
| A7 | The baseline was a fingerprint line the cycle copied by hand; one miss resets it silently, and there was no "no baseline" output | Security | Medium | Security F5 | for-author | — | Fixed | The script owns the baseline file and prints "unchecked: no baseline". The flag repeats until an fyi entry is answered. |
| A8 | Whether `Bash(git config:*)` stops `git -C x config` is unverified | Fact-check | Unverifiable | Fact-check claim 17 | for-author | — | Fixed | Candidate A now marks it unverified, citing Q-176 as the evidence. A is rejected on S1 either way. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A `commondir` or `.git` pointer rewrite is out of scope under S1. It is noted only because the doc listed the pointer but not `commondir` | Security F6 | Informational | for-author | — | Fixed (both noted; `commondir` is in the snapshot) |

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
| performance-reviewer | Copy-only diff | `git diff --stat`: one `.md` file, 118 insertions; no code |
| api-consistency-reviewer | No public surface touched | No exported symbol, flag, schema or config key changed |

## 🧩 Composition check

| Cluster | Fragments | Disposition |
|---|---|---|
| doc :46 / :68 / :74 | fact-check 10b, security F1 | distinct defects: both state the same mechanism completely (filter in gate status); merged as A1 |
| doc :66-67 / :101 / :105 | security F2, F3, fact-check 18 | distinct defects: F2 key coverage, F3 content coverage, 18 a citation; each states its own fix |
