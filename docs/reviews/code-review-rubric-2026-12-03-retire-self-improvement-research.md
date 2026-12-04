Commit: 4e407460
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** branch docs/retire-self-improvement-research, full branch (pass 1: main...54d23ce7; pass 2: main...a0b8aabc; pass 3: main...4e407460) | **Reviewed:** 2026-12-03 | **Status: 🟡 PASSES WITH NOTES** — 0 red items; 13 amber items, all fixed (021c7ca8, f2dc188b, c0111308)

The file is named with the brief's stem (code-review-rubric-STEM.md), not the branch slug: on a self-merge brief the gate lands only a review named NAME-STEM.md. Pass 1 is a `--loop-pass` (k=1 fact-check, plus the security critic). Pass 2 was run as the confirming pass (k=3 fact-check, full branch); its fact-check found new amber errors, so it became a fix pass and its critic panel was not dispatched; pass 3, the final confirming pass (k=3 fact-check, security critic, full branch), found four more amber items, fixed in c0111308. Iteration 3 of 3: the loop exits on clean convergence (every amber fixed, no red), and the last fixes were not re-reviewed because the cap allows no fourth pass. Delivery mode: self-read (the diff is one added research doc, read whole by each agent). The other review reports stay in the loop's scratch directory.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None. Every fact-check Incorrect is about the doc's prose, which maps to amber under tier policy T.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The newest archived round report is named by its archive prefix (2026-08-06); its own timestamp is 2026-06-23 | Docs | Incorrect | Fact-check claim 1a | for-author | — | ✅ Fixed | 021c7ca8 dates the dormancy by the reports' timestamps |
| A2 | "The only self-mergeable script that starts headless `claude -p`" misses `scripts/lite-review.py:170` | Docs / Security | Incorrect | Fact-check claim 4; security-reviewer finding 4 | for-author | — | ✅ Fixed | 021c7ca8 narrows it to sessions with tools and write access |
| A3 | The removal list misses six live references (`patterns/requesting-user-input.md:93`, `scripts/health-check.sh:482-483`, `devcontainer-config/Dockerfile:3`, two "Relevant paths" lines, `docs/working/research-build-loop-handoff.md:44`) | Docs | Incorrect | Fact-check claim 15 | for-author | — | ✅ Fixed | 021c7ca8 lists each (edit or leave alone, with reasons) and tells the removal brief to re-run the sweep |
| A4 | "Repoint or replace" the hermeticity-lint real-tree anchors (`test/hermeticity-lint.bats:868-914`) lets a removal drop them, blinding the lint | Security | Medium | security-reviewer finding 1 | for-author | — | ✅ Fixed | 021c7ca8 requires a positive `spawns:` anchor and a stub-recognized anchor to survive |
| A5 | The proposed rule treats `--add-dir` as a read grant; under acceptEdits an added root is likely writable, and the rule omits the `--tools ""` least-privilege pattern | Security | Medium | security-reviewer finding 2 | for-author | — | ✅ Fixed | 021c7ca8 rewords the rule conservatively and marks the write reading unverified |
| A6 | Build-loop branches merge in dev-cycle step 7 (collect, `--merge`), not step 9 | Docs | Incorrect | Fact-check pass 2 (r1, r3) | for-author | — | ✅ Fixed | f2dc188b |
| A7 | `test/skills/generate-reports.bash` is a second surviving headless `claude -p` caller; "the one other headless caller" and the proposed rule's "(today only `scripts/lite-review.py`)" were false, and the rule lacked the read-only case | Docs | Incorrect | Fact-check pass 2 (r1, r2, r3) | for-author | — | ✅ Fixed | f2dc188b names both callers and adds the read-only rung |
| A8 | A comment-only edit to `devcontainer-config/Dockerfile` needs no `Live-verified:` trailer (`hooks/live-verify-gate.sh:130-197`) | Docs | Incorrect | Fact-check pass 2 (r1, r2) | for-author | — | ✅ Fixed | f2dc188b restates the leave-alone reason |
| A9 | The two docs with loop paths in "Relevant paths" are already stale, so the freshness reason did not hold | Docs | Incorrect | Fact-check pass 2 (r1) | for-author | — | ✅ Fixed | f2dc188b |
| A10 | The proposed rule's envelope clause names `test/skills/generate-reports.bash`, which asks for no JSON in default mode and judges by exit code (`:291`); only `scripts/lite-review.py:216` checks `is_error` and `subtype` | Docs | Incorrect | Fact-check pass 3 (r1, r2, r3) | for-author | — | ✅ Fixed | c0111308 limits the clause to calls that ask for JSON output |
| A11 | `guides/subtraction-checklist.md` does not run `flag-removal-candidates.sh`; the script cites the checklist | Docs | Incorrect | Fact-check pass 3 (r2) | for-author | — | ✅ Fixed | c0111308 |
| A12 | No surviving script gives the lint an indirect positive anchor (the 4d39475 shape); repointing could only yield a direct one | Security | Medium | security-reviewer pass 3, finding 1 | for-author | — | ✅ Fixed | c0111308 requires the removal unit to supply an indirect anchor |
| A13 | The rule's access ladder omitted `--allowedTools` grants; generate-reports grants web tools (network egress) that way | Security | Low | security-reviewer pass 3, finding 2 | for-author | — | ✅ Fixed | c0111308 adds the grants clause |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The use cases are idle since June 2026, not August | Fact-check claim 1b (Mostly accurate) | Low | for-author | — | Fixed |
| C2 | The retire request is a "Plus:" item of the Q-350 answer, not R4's answer | Fact-check claim 2 (Mostly accurate) | Low | for-author | — | Fixed |
| C3 | Row 57's trust case is Q-075, not Q-146 | Fact-check claim 5 (Mostly accurate) | Low | for-author | — | Fixed |
| C4 | Only three of four anchors name loop files | Fact-check claim 14 (Mostly accurate) | Low | for-author | — | Fixed |
| C5 | The `workflows/` merge-entry rule is the `Self-merge never:` line, not `floor()`; `floor()` reports `skills/dev-cycle/SKILL.md` as an instruction file | Fact-check claim 16 (Mostly accurate) | Low | for-author | — | Fixed |
| C6 | Row K's "No cost found" skipped that the build loop writes its own rubric and the gate reads it in advisory mode | security-reviewer finding 3 (Informational) | Low | for-author | — | Fixed |
| C7 | The planned log row should supersede only row 24's single-helper clause, which the reworded rule still cites | security-reviewer finding 4 (Informational) | Low | for-author | — | Fixed |
| C8 | Step 6 ends at line 2026, the round finalised at 2038 | Fact-check (nit in claim set 1) | Low | for-author | — | Fixed |
| C9 | Seventeen rows, not eighteen, are fully covered (O, Q, S carry gaps) | Fact-check pass 2 (r2, r3) | Low | for-author | — | Fixed |
| C10 | Check 10 spans lines 721-799; 800 is check 11's banner | Fact-check pass 2 (r2, r3) | Low | for-author | — | Fixed |
| C11 | History references in no list (`guides/test-hermeticity.md:30`, thoughts doc body lines, spike line 11, `skills/code-review/SKILL.md:510`, `link-claude-home.sh:26`, canon ledger, `docs/dev-cycle.md:82`) | Fact-check pass 2 (r1, r2, r3) | Low | for-author | — | Fixed |
| C12 | lite-review judges by `is_error` and `subtype`, not `num_turns`; anchors start at 868 | Fact-check pass 2 (r1, r2) | Low | for-author | — | Fixed |
| C13 | generate-reports checks `is_error` only in transcript mode; an eval-harness gap, not a control the removal touches | security-reviewer pass 3, finding 3 (Informational) | Low | for-author | — | Fixed (noted in section 4) |
| C14 | More history references: thoughts doc 172/184, spike 27/55, decision records 017/022/028/033, `test/hermeticity-lint.bats:466`, `docs/working/idea-log.md:318`; sweep should use `git grep` | Fact-check pass 3 (r1, r2, r3) | Low | for-author | — | Fixed |
| C15 | Section 6 said all three pass-2 runs agreed on the step 7 error; only r1 and r3 found it | Fact-check pass 3 (r1, r2, r3) | Low | for-author | — | Fixed |
| C16 | Row T: the flag lore also sits in log row 24 and the thoughts doc; generate-reports offers "no write tool", not strictly read-only; rows J and K carry small losses | Fact-check pass 3 (r1, r2) | Low | for-author | — | Fixed |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Section 1's function and line references for items A-T | ✅ Confirmed | Fact-check verified each against `scripts/self-improvement.sh` and `scripts/lib/si-*.sh` at 6a62a204 (e.g. `MAX_ROUNDS=3` at 512, guard at 450) | code-fact-check (static) | for-orchestrator-synthesis |
| Size arithmetic: 10,627 counted deleted lines; pr-prep 1a counts deletions in full and leaves out `docs/` | ✅ Confirmed | `workflows/pr-prep.md:86,96` | code-fact-check (static) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only, no logic | `git diff --stat main...HEAD` shows one added `docs/working/*.md` |
| api-consistency-reviewer | No public surface touched | the diff adds a research doc only; the proposed rule wording is not an API |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | research doc, motive paragraph (lines 25-35) | A2, security finding 4 | distinct defects: both state the same error and its fix completely |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
