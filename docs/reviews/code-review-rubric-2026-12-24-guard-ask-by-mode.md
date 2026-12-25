Commit: 381daa7d
Loop closed at c5cdbe52
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** docs/guard-ask-by-mode, `main...HEAD` (one research doc) | **Reviewed:** 2026-12-24 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

"The doc" is `docs/working/research-2026-12-24-guard-ask-by-mode.md`. FC and SEC are the fact-check and security review of pass 1 (at bda68c9f; those files are in 1734661f). F2 and S2 are the same for pass 2 (at 69da681d; those files are in 381daa7d; F2 is the three `-r<N>-` files). F3 and S3 are the same for pass 3, the last (at 381daa7d), and are the files beside this one. The fixes to pass 3's findings came after it; they were tried or checked by the author and by the drift check, not by a further pass (the loop's cap is three).

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `auto` keeps the hook's ask behind the classifier (debug line, prompt fields, session-rule run); the doc missed this and read a classifier refusal as "the hook had no say" | Security | Medium | SEC 1 | for-author | — | Fixed | Reproduced first-hand; section 2 and the section 3 conclusion rewritten |
| A2 | Outcome table filed "both files written" as "Nothing learned"; two rows overlapped | Security | Medium | SEC 2, FC 20 | for-author | — | Fixed | `read.py` prints one verdict, in a fixed order |
| A3 | An unknown or missing mode kept an ask that may do nothing (H2) | Security | Medium | SEC 3 | for-author | — | Fixed | The list now names the modes that may ask; tried as a second variant |
| A4 | Refusal text left out the Bash route; the subagent text sends the model to a Write that is refused too | Security | Medium | SEC 4 | for-author | — | Fixed | Section 6, criteria 4 and 5 |
| A5 | "The ask holds in `auto`" would rest on one headless Write | Security | Medium | SEC 5 | for-author | — | Fixed | Said in the `HELD` row and criterion 6 |
| A6 | Summary: Bash did not land on settings or get an ask on memories; the ask holds in `.claude/worktrees/` | Fact-check | Incorrect | FC 1 | for-author | — | Fixed | Probed in three modes; path rule leaves `worktrees/` out |
| A7 | Summary: "everywhere else the ask held" is wrong for `.git/`, `.vscode/`, `.husky/` | Fact-check | Incorrect | FC 2 | for-author | — | Fixed | — |
| A8 | The command "writes nowhere else" and makes "one call" | Fact-check | Incorrect | FC 19, SEC 7 | for-author | — | Fixed | `--no-session-persistence`, folder removed, text corrected |
| A9 | "Takes away no prompt that works today" | Fact-check | Incorrect | FC 23 | for-author | — | Fixed | One case left, stated in the option row and criterion 2 |
| A10 | `hooks/` outside the floor means self-merge, not owner review | Fact-check | Incorrect | FC 31 | for-author | — | Fixed | — |
| A11 | Mostly accurate claims: 3, 4, 5, 10, 12, 13, 15, 22, 25b, 28, 29, and wording of 7 and 25a | Fact-check | Mostly accurate | FC | for-author | — | Fixed | Each qualifier added |
| A12 | The `.claude/worktrees/` exemption leaves lost asks: a checkout's `.git`, `.husky/`, `.vscode/`, `.mcp.json` | Security | Medium | S2 1 | for-author | — | Fixed | Reproduced; the pick changed to option 3, which has no path test |
| A13 | `LOST BELOW .claude/` took `auto` off the list but left `plan`, which uses the same classifier | Security | Medium | S2 2 | for-author | — | Fixed | Both named in the outcome table |
| A14 | A shell write through a link is asked and lost, listed as "no answer" | Security | Medium | S2 3 | for-author | — | Fixed | Closed by option 3; tried (`link-agents:Bash` denied) |
| A15 | The 31 recorded approvals are weak evidence for `auto` | Fact-check | Mostly accurate | F2 r3 claim 3 | for-author | — | Fixed | Recounted first-hand; the conclusion no longer rests on them |
| A16 | A switch into `bypassPermissions` can be measured: the hook gets the new mode | Fact-check | Mostly accurate | F2 r1, r2, r3 | for-author | — | Fixed | Moved from the open families to "What exists" |
| A17 | The subagent text does not "end in" the quoted sentence | Fact-check | Incorrect | F2 r1 claim 21 | for-author | — | Fixed | Criterion 5 |
| A18 | Smaller corrections: reason in `dontAsk`, debug line in six modes, tested versions named, session folder in the temp folder, malformed input, a quotation that was none | Fact-check | Mostly accurate | F2 r1, r2, r3 | for-author | — | Fixed | — |
| A19 | Agent launches, "none on the classifier's word alone" and the fetch count were unverifiable for one or two runs | Fact-check | Unverifiable | F2 r1, r2, r3 | for-author | — | Fixed | Each is verified by another run of the same pass (launches: r2 claim 8; fetches and totals: r1 claim 12) |
| A20 | The owner's command could see the ask lost and print `NOTHING LEARNED`; `LOST EVERYWHERE` printed for the root file alone | Security + Fact-check | Medium | S3 1, F3 M7 | for-author | — | Fixed | Loss is tested first and named by file; tried on ten made-up records and in four modes |
| A21 | The refusal text sent the owner to "another mode", three of which may show no prompt | Security | Medium | S3 2 | for-author | — | Fixed | Criterion 4 names `default` and `acceptEdits`; criterion 7 tests it |
| A22 | A `LOST` result had no interim and no header wording | Security | Medium | S3 3 | for-author | — | Fixed | `auto` and `plan` come off the list in the next change; criterion 6 has the third state |
| A23 | `.mcp.json` in a real linked worktree gets no answer, so its ask is not lost | Fact-check | Incorrect | F3 M1, M6 | for-author | — | Fixed | Summary, section 2, option 2 and the families left |
| A24 | The approved shell commands were offered as nearer evidence for `auto` | Fact-check | Incorrect | F3 M2, M3 | for-author | — | Fixed | The conclusion now rests on the debug line and the `default` run |
| A25 | Mostly accurate: M4, M5, M8 to M12 | Fact-check | Mostly accurate | F3 | for-author | — | Fixed | — |
| A26 | Unverifiable: what a logged-in run leaves, and that `HELD` follows only an approval | Fact-check | Unverifiable | F3 M13, M14 | for-author | — | Acknowledged | The doc says `HELD` was not produced by a run. Revisit when the owner's command prints `HELD` |
| A27 | "each round of the review found another file" | Fact-check | Unverifiable | F3 M15 | for-author | — | Fixed | Now "two rounds", which SEC, FC and S2 show |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Outcome table did not check the printed mode | SEC 6 | Low | for-author | — | Fixed |
| C2 | `permission_mode` follows a mode change | SEC 8 | Informational | for-author | — | Fixed |
| C3 | The refusal text sent the owner to an unmarked session | S2 4 | Low | for-author | — | Fixed |
| C5 | Families left omitted tools outside the hook's matcher | S3 4 | Informational | for-author | — | Fixed |
| C6 | `plan` uses the classifier only where auto mode is available | S3 5 | Informational | for-author | — | Fixed |
| C4 | Nothing kept the `auto` question open after the build | S2 5 | Low | for-author | — | Fixed |

---

## ↩️ Considered Overrides

Scan: pre-filter, 105 of 1175 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| In `bypassPermissions` the skill write lands although the guard asks | ✅ Confirmed | re-run by both agents and the author: `proj-skill:Write LANDED hook=ask` | FC 16, SEC | for-orchestrator-synthesis |
| A deny rule beats a hook's ask on 2.1.358 | ✅ Confirmed | "denied by your permission settings" with an always-ask hook, five modes | FC 6 | for-orchestrator-synthesis |
| The proposed variant refuses every write the guard asks about in `bypassPermissions` | ✅ Confirmed | re-run by two fact-check runs: `STOPPED hook=deny` where the guard gave `LANDED hook=ask` | F3 r2 22, r3 19 | for-orchestrator-synthesis |
| A subagent's call carries its parent's mode | ✅ Confirmed | re-run by the author for four parent modes | S3 | for-orchestrator-synthesis |
| Counts of sessions and recorded asks | ✅ Confirmed | recount: 57 of 58 `auto`; 31 + 6 + 37 = 74 | FC 11, 18 | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Docs only, no logic, query or dependency | `git diff --stat main...HEAD` shows one file under `docs/working/` |
| api-consistency-reviewer | No public surface changed | the same |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | the doc, section 3 command and table | A1, A2, A5, A8, C1 | composed: together they made the owner's answer point the wrong way; rewritten as one |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
