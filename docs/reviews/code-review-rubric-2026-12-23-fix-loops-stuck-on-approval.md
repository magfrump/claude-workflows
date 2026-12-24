Commit: e5a0d1c2
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `fix/loops-stuck-on-approval`, full branch against main | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 (`--loop-pass`, full branch at 003f19555, 1 fact-check run): 0 red, 10 amber, 12 green. Every amber is about the guard's texts or the documents; no critic found an input that turns a former stop into a pass. The fixes are in e5a0d1c2.

Pass 2 (full branch at e5a0d1c2, no `--loop-pass`, 3 fact-check runs, all four critics): 0 red, 7 new amber (A11 to A17), 5 new green (C13 to C17). Again every amber is about wording. The security and performance reviews had no findings. The fixes are in the commit that updates this file to pass 2.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The subagent's refusal ended with the session's last five fetch targets. A URL or search query can carry web text, and it reached the context of an agent that may have fetched nothing, inside a hook's own message (`hooks/guard-trusted-writes.py`, `soft_gate`). Convergence: security + performance | Security | Medium | security-reviewer 1 (delivery executed); performance-reviewer 1 | for-author | — | ✅ Fixed (e5a0d1c2) | The list is gone from the refusal, and a test pins that. The main thread's ask, which a person reads, keeps it. |
| A2 | "Breaks the same rule" pointed to a rule the refusal never stated, and the script route had no "reads only" limit, unlike the hard refusal's (`SUBAGENT_BASH`). Convergence: security + API consistency | API consistency | Inconsistent | api-consistency-reviewer 1; security-reviewer 2 (Low) | for-author | — | ✅ Fixed (e5a0d1c2) | The text states the rule and limits the script route to scripts that only read. |
| A3 | `taint_state`'s docstring and the header's SOFT paragraph still said the caller asks | Documentation | Stale | Fact-check 23; tech-debt 1 | for-author | — | ✅ Fixed (e5a0d1c2) | — |
| A4 | The per-fetch message said later policy writes "will ask for review" (`hooks/web-taint-mark.py`) | Documentation | Stale | Fact-check 31; tech-debt 1 | for-author | — | ✅ Fixed (e5a0d1c2) | It now says "will ask for review or be refused". |
| A5 | The refusal said the command "writes something", which is false for some reads the pattern misreads, and splitting does not free those | Correctness of text | Mostly Accurate | Fact-check 25 | for-author | — | ✅ Fixed (e5a0d1c2) | "Looks like it writes", and a read refused on its own is sent to the Read tool. |
| A6 | "The Edit or Write tool, which asks the owner" is not true of a bare `CLAUDE.md` that is the live global file: there Edit is denied | Correctness of text | Mostly Accurate | Fact-check 27 | for-author | — | ✅ Fixed (e5a0d1c2) | "Where the owner can be asked". |
| A7 | The refusal's and the research doc's lists of file kinds left out `CLAUDE.local.md` | Correctness of text | Mostly Accurate | Fact-check 24, 3 | for-author | — | ✅ Fixed (e5a0d1c2) | — |
| A8 | `guides/cc-isolated-usage.md` did not say that a subagent's Edit or Write still asks | Documentation | Mostly Accurate | Fact-check 21 | for-author | — | ✅ Fixed (e5a0d1c2) | — |
| A9 | The research doc said the auto-approve hook stays silent on interpreters; an allow-listed `python3` is approved | Documentation | Mostly Accurate | Fact-check 13 | for-author | — | ✅ Fixed (e5a0d1c2) | — |
| A10 | The live script's header gave the order of the two callers the wrong way round | Documentation | Mostly Accurate | Fact-check 32 | for-author | — | ✅ Fixed (e5a0d1c2) | — |
| A11 | The research doc's reason for keeping the Edit and Write ask in a subagent said every such ask is about a real policy file; scratch files and fixtures below a folder with such a name ask too | Documentation | Incorrect (doc only) | Fact-check 9 of pass 2 (one run, executed) | for-author | — | ✅ Fixed | The doc says so now and points to Q-515, the open question about scratch files. |
| A12 | The refusal and the guide row send prose to a file without saying where; below `.claude`, `skills`, `agents` and the like that Write asks, and can wait unseen. Convergence: fact-check + API consistency | Correctness of text | Mostly Accurate; Minor | Fact-check 29 of pass 2; api-consistency-reviewer 1 of pass 2 | for-author | — | ✅ Fixed | Both name the folders to avoid. |
| A13 | The guard header's Bash SOFT tier named only `CLAUDE.md`, and the `TODO(N2)` comment said such a command is asked about | Documentation | Mostly Accurate | Fact-check 23, 24 of pass 2 | for-author | — | ✅ Fixed | — |
| A14 | The refusal's last sentence on an unreadable marker worded a rule ("only the owner can fix it") as a fact | Correctness of text | Mostly Accurate | Fact-check 32 of pass 2 | for-author | — | ✅ Fixed | — |
| A15 | Three loose sentences in the research doc: which `head -c` counts as a write, what the first test shows on the old guard, and which calls the replay covers (its script's header too) | Documentation | Mostly Accurate | Fact-check 8, 10, 12, 35 of pass 2 | for-author | — | ✅ Fixed | — |
| A16 | The guide row's "names a skill" holds only below `.claude/`, and the row left out what to do for a real change | Documentation | Mostly Accurate; Informational | Fact-check 22 of pass 2; api-consistency-reviewer 3 of pass 2 | for-author | — | ✅ Fixed | — |
| A17 | The per-fetch message promised a review for all later policy writes; a shell write to some `.claude/` paths gets no opinion | Documentation | Mostly Accurate | Fact-check 34 of pass 2 | for-author | — | ✅ Fixed | It says "most later writes". |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The research doc pointed to a rubric that did not exist yet (this file) | Fact-check 18 (Incorrect; the loop's own record) | Incorrect | for-author | — | ✅ Fixed (e5a0d1c2) |
| C2 | `guides/sandbox-tool-map.md`, which agents are told to read on a denial, had no row for this refusal | api-consistency-reviewer 2 | Minor | for-author | — | ✅ Fixed (e5a0d1c2) |
| C3 | The guard's and the guide's descriptions of the fetch list speak of an ask only | api-consistency-reviewer 3 | Minor | for-author | — | ✅ Fixed (A1 makes them true) |
| C4 | On an unreadable marker the ask names the remedy and the refusal did not, so the owner might never hear of the fault | api-consistency-reviewer 4 | Minor | for-author | — | ✅ Fixed (the refusal asks for the error to be reported) |
| C5 | The refusal gives `git commit -F` as its example and leaves out `--body-file` | api-consistency-reviewer 5 | Informational | for-author | — | Won't-Fix |
| C6 | The replay script behind the measured counts was not kept, and the next cycle needs it | tech-debt-triage 2; Fact-check 5 (Unverifiable) | Minor | for-author | — | ✅ Fixed (`runs/guard-subagent-deny-2026-12-23/replay.py.txt`) |
| C7 | With `subagent_bash` set, `soft_gate`'s `what` and `review` go unused | tech-debt-triage 3 | Minor | for-author | — | Deferred |
| C8 | The refusal and the hard refusal give some of the same advice in two texts | tech-debt-triage 4 | Minor | for-author | — | Won't-Fix |
| C9 | The live script patches the older harness by string replacement | tech-debt-triage 5 | Minor | for-author | — | Deferred |
| C10 | A second guard test file repeats about 30 lines of setup | tech-debt-triage 6 | Minor | for-author | — | Deferred |
| C11 | `agent_id` is assumed to be set for every subagent and never for the main thread; if that breaks, the answer is an ask or a refusal, never a pass | security-reviewer 3 | Informational | for-orchestrator-synthesis | — | Deferred |
| C12 | The test named "file tools … are unchanged" covered Write only | Fact-check 33 | Verified, with residue | for-author | — | ✅ Fixed (e5a0d1c2) |
| C13 | Three statements in this branch's commit messages are off: "adds FP-214" (now FP-217), "one Write … still asks" (two do), and the first dispatch's "not waiting on an approval" (it was) | Fact-check 41, 42, 43 of pass 2 (the loop's own records) | Stale, Mostly Accurate, Incorrect | for-author | — | Won't-Fix |
| C14 | `replay.py.txt` ignored a flag it did not know and answered a different question | api-consistency-reviewer 2 of pass 2 | Minor | for-author | — | ✅ Fixed |
| C15 | The replay sets `agent_id` itself, so it cannot show that Claude Code still sends it, which the research doc's falsifier rests on | tech-debt-triage 1 of pass 2 | Minor | for-author | — | ✅ Fixed (the doc and the script say how to check that) |
| C16 | The live record did not name its base guard | Fact-check 39 of pass 2 | Unverifiable | for-orchestrator-synthesis | — | ✅ Fixed |
| C17 | Some facts in the research doc's "Measured" section rest on private transcripts, and no reviewer could check them | Fact-check 7, 36 of pass 2 | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `answers-2026-09-20` / 2026-09-21 | A8 and N2: writes the guard's text rules do not see (`python3 script.py`, `ln -s`, `git checkout`, a quoted or globbed name) | 🟡 → Defer | `TODO(A8)` and `TODO(N2)` in the hook | Inherited: unchanged by this branch, and not re-flagged. |
| `fix/questions-feedback-guard-review-fix-loop` / 2026-11-26 | The hook file is far over 400 lines and grew (rubric C37) | 🟢 → Defer | The owner's call under constraint S8 | Inherited: this branch adds about 40 lines to it. |

---

## ✅ Confirmed Good

Pending the final pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `hooks/guard-trusted-writes.py`, `SUBAGENT_BASH` and `soft_gate` | A1, A2, A5, A6, A7, C4, C5 | distinct defects: each names its own phrase and fix |
| 2 | `hooks/guard-trusted-writes.py`, header SOFT paragraph and `taint_state` | A3, C3 | distinct defects: each states its own stale sentence |
| 3 | `guides/cc-isolated-usage.md`, the web-taint paragraph | A8, C3 | distinct defects |
| 4 | `hooks/guard-trusted-writes.py`, `SUBAGENT_BASH` (pass 2) | A12, A14 | distinct defects: one is about a place, one about a claim |
| 5 | `runs/guard-subagent-deny-2026-12-23/replay.py.txt` (pass 2) | A15, C14, C15 | distinct defects: coverage, arguments, and what the counts can show |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
