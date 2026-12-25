Commit: 331b7dc9
Loop closed at 331b7dc9
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** fix/loops-follow-installed-workflows, 8e7cbff8..331b7dc9 (the whole branch) | **Reviewed:** 2026-12-24 | **Status: ✅ PASSES REVIEW** — pass 3 raised no red and no amber, and none is open (exit condition 1, clean, in 3 of 3 passes)
Fix-commit drift check: not done for 5f6bf457..9bc367ce, the script refused the range as too large (1450 KB, nearly all regenerated eval output); pass 2 read the whole branch

- **Pass 1** (`--loop-pass`, 5f6bf457): one fact-check run, security, API consistency, tech-debt triage. Rows A1-A3 and C1-C13.
- **Pass 2** (full branch, 9bc367ce): three fact-check runs, security, API consistency. Rows A4 and C14-C18. It fixed an amber, so it did not end the loop. Its drift check (9bc367ce..331b7dc9) found three Low items, all in the saved word-for-word reports of an earlier state, left as they are.
- **Pass 3** (full branch, 331b7dc9, confirming): three fact-check runs, security, API consistency, tech-debt triage. No red, no amber; rows C19-C21. No separate check of the security review's positive claims was needed: the fact-check runs had executed the same tests, and the one claim they did not cover, that the installed files are root-owned, the loop saw itself (`ls -l`).

Every review agent was given its installed skill file under `/home/node/.claude/skills/`, and the severity and closing rules used here are the installed `rubric.md`'s. Agents returned their reports as text, which the loop saved (pass 1's condensed, later ones word for word). They read the review material from one shared file instead of having it inlined.

After pass 1, the loop's own tests found that the router change made the five stored divergent-design eval reports stale. They were generated again.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | With no installed file, the prompt sent a loop to the code-review skill's "No installed copy" rule, which can end at the branch's own copy and is written for skills (`scripts/build-loop.sh`, `loop_prompt`) | Security | Medium | security-reviewer 1; Fact-check 23 (Mostly Accurate); api-consistency-reviewer 2 | for-author | — | Fixed | The prompt names the default branch's commit instead, never the worktree's copy |
| A2 | `rubric.md` places every line that goes under Scope, but not the new `Workflow file:` line | API consistency | Inconsistent | api-consistency-reviewer 1 | for-author | — | Fixed | One sentence in `rubric.md`, pinned; the prompt gives the same order |
| A3 | The new path test claims to refuse every other path "whatever stands in front of it"; joined and `..` paths pass (`test/scripts/build-loop-dispatch.bats`) | Accuracy | Mostly Accurate | Fact-check 27 and 17; security-reviewer 4 | for-author | — | Fixed | The comment and the research doc say what it catches and what it does not |
| A4 | The research doc's check for the dev cycle says a `Workflow file:` line explains a fallback the script lists; the script never lists one, and misses `rg` reads ("For the dev cycle") | Accuracy | Mostly Accurate | Fact-check pass 2, claim 3 (3 of 3 replicates) | for-author | — | Fixed | It now says what the script sees and how to find fallbacks |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Commit 5f6bf457 says 71 code lines; the count is 73 | Fact-check 3 | Mostly Accurate | for-author | — | Fixed: the next commit's `Size:` line is counted by pr-prep's command |
| C2 | The research doc's list of what `rubric-check.sh` reads is short | Fact-check 13b | Mostly Accurate | for-author | — | Fixed: it now states the parse result |
| C3 | The words "the build loop for" are on the prompt's second line, not its first | Fact-check 15a | Mostly Accurate | for-author | — | Fixed |
| C4 | "No copy found" has no outcome | security-reviewer 2 (Low); api-consistency-reviewer 2 | Low | for-author | — | Fixed: the loop stops |
| C5 | A loop reads its first workflow before it has a rubric, so the line could be lost | api-consistency-reviewer 3 | Minor | for-author | — | Fixed: the line goes in the research doc too |
| C6 | It is unclear which line covers a file a workflow links | api-consistency-reviewer 4 | Minor | for-author | — | Fixed: linked files come from the same commit, under the workflow's line |
| C7 | A loop's subagents are not told the rule, so a router can still offer them the branch's file | security-reviewer 3 (Low); api-consistency-reviewer 5; self-eval | Low | for-author | — | Fixed: the prompt has the loop tell each one |
| C8 | FP-226's symptom never says "workflow", and its date is the draft's | api-consistency-reviewer 6 | Informational | for-author | — | Won't-Fix: the brief orders the drafted entry |
| C9 | Three hand-off lines were over 100 characters | api-consistency-reviewer 7 | Informational | for-author | — | Fixed |
| C10 | The loop prompt grows with each fix (2.6 times its size of 2026-10-12) | tech-debt-triage TD1 | Medium | for-orchestrator-synthesis | — | Deferred |
| C11 | The missing-copy rule is stated for skill files and again for workflow files | tech-debt-triage TD2 | Medium | for-author | — | Deferred |
| C12 | The prompt tests pin whole sentences and repeat their setup | tech-debt-triage TD3 | Low | for-author | — | Won't-Fix: the brief asks for pins |
| C13 | One hand-off sentence stands in nine routers | tech-debt-triage TD4 | Low | for-orchestrator-synthesis | — | Won't-Fix: a test holds the nine equal |
| C14 | Commit 5f6bf457 says 71 code lines, not 73 (C1 again) | Fact-check pass 2, claim 1 (Incorrect) | Incorrect | for-author | — | Fixed: corrected in 9bc367ce's message; about this loop's own record |
| C15 | The research doc quotes the routers' old wording in the present tense | Fact-check pass 2, claim 2 | Stale | for-author | — | Fixed |
| C16 | "The commit it was dispatched from" is ambiguous on a re-dispatch (research doc; commit 9bc367ce) | Fact-check pass 2, claim 4 | Mostly Accurate | for-author | — | Fixed in the doc; the prompt prints the hash |
| C17 | The override row says the router test holds the nine sentences equal; it holds their key phrases | Fact-check pass 2, claim 5 | Mostly Accurate | for-author | — | Fixed |
| C18 | For a missing code-review skill, the prompt's next line but one (already on main) can still end at the branch's copy, while the new line rules that out for workflow files | api-consistency-reviewer pass 2, 1; security-reviewer pass 2, Escalate | Minor | for-author | — | Deferred: the research doc asks the dev cycle to file it |
| C19 | Two commit messages are loose: 71 for 73 lines (C1 again), and "the commit it was dispatched from" (C16 again) | Fact-check pass 3, claims 1 and 2 | Incorrect / Mostly Accurate | for-author | — | Fixed: corrected in 9bc367ce's message and in the research doc; about this loop's own record |
| C20 | The prompt's list of stop conditions leaves out three stops the prompt states elsewhere, one of them new | tech-debt-triage pass 3, TD-B; fact-check caveat | Low | for-author | — | Deferred |
| C21 | The transcript-counting script is copied between research docs | tech-debt-triage pass 3, TD-A | Low | for-orchestrator-synthesis | — | Won't-Fix: each copy runs once |

---

## ↩️ Considered Overrides

Scan: pre-filter, 395 of 1180 rows (pass 2); the later commit adds only docs

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/agents-md-no-imports` / 2026-09-29 | Bare workflow names in `AGENTS.md` could resolve to the installed copy | Informational → Won't-Fix | "the router skills (log row 66) name both paths explicitly" | Still true: the routers name both, one of them with an exception |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The two changed tests and the new one fail on main's prompt and routers and pass on the branch's | ✅ Confirmed | `scripts/build-loop.sh:2480` — "Follow the installed copy of every workflow"; FC claim 2 (executed) | Fact-check | for-orchestrator-synthesis |
| A `Workflow file:` line under Scope changes nothing the rubric reader prints | ✅ Confirmed | FC claim 13a (executed): the same rubric parsed with and without the line | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | No content in its domain | The diff is prompt and skill prose, one log entry and test assertions; no fact-check claim touches cost |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/build-loop.sh:2480` | FC 23, security 1-3, api 1-5 | distinct defects: each states its own mechanism and fix; the shared ones are already merged in A1, C4 and C7 |
| 2 | `scripts/build-loop.sh:2480-2482` | api pass 2 1, FC pass 2 escalation | distinct defects: one finding, reported twice (C18) |
| 3 | `test/scripts/build-loop-dispatch.bats:149` | FC 27, security 4 | distinct defects: one finding, reported twice (A3) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
