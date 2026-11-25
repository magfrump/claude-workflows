Commit: 6291ddf8

# Code Review Rubric

**Scope:** test/live-verify-gate-outside-repo, 33237cf9...6291ddf8 (`test/hooks/live-verify-gate.bats`: nine new cases and their helpers; one research doc; the hook is not changed) | **Reviewed:** 2026-11-25 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) open after the fixes in f2505603; the confirming pass has not run yet

Iteration 1 of 3 (a loop pass). Full scope at 6291ddf8. One code-fact-check run (opus, k=1): 44 claims, 34 Verified, 1 Incorrect (medium confidence, a line of the research doc), 7 Mostly accurate, 2 Unverifiable; it re-ran the suite, a mutant hook, the temp-root-inside-a-repository run, the history counts and the probe table. No behavioural red, so no short-circuit. Then the security and performance critics (opus), in parallel: security 2 Medium, 5 Low, 1 Informational; performance 1 Low, 2 Informational. Reports came back as the agents' final messages and are summarised in the rows below; the agents wrote no files in the repository. Fixes: f2505603. Tokens: fact-check 178k, security 116k, performance 106k, about 400k.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | none | | | | | | | |

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc's "Plan (as carried out)" listed the brief's status line as done; the branch had not changed it (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:227` at 6291ddf8) | Docs | Incorrect (medium confidence) | Fact-check claim 32 | for-author | — | ✅ Fixed in f2505603 | The step now says the status line changes in the branch's last change. |
| A2 | The proposed watch command under-reported: exact pathspecs miss prefix siblings the hook's unanchored patterns gate, either trailer satisfied either set, the trailer's name anywhere in the body counted, and a fixed `--since` date re-printed the same commits every run (research doc `:156-159` at 6291ddf8) | Docs, detector | Medium | Security 1; fact-check claim 23 (Mostly accurate); performance 1 (Low) | for-orchestrator-synthesis | — | ✅ Fixed in f2505603 | Rewritten: reads the hook's two patterns, asks each set for its own trailer at a line start, takes a cursor; the doc says what it still misses. Run as written over d5fa26c1..33237cf9: prints nothing. |
| A3 | The bypass table's "covered by a landing check: yes" left out commits made straight on main, called the option [2] where section 6 calls it [4], and had no family for the hook not running at all (research doc `:169-186`) | Docs | Mostly accurate / Low | Fact-check claim 25; security 7 | for-author | — | ✅ Fixed in f2505603 | Column now reads "build-loop branches", both numbers are named, family P added. |
| A4 | "The same guard as test/hooks/log-usage.bats": there the variable prefixes the left side of a pipe and never reaches the hook (research doc `:208`; suite `:511`) | Docs, test comment | Mostly accurate | Fact-check claims 28, 38b | for-author | — | ✅ Fixed in f2505603 | The suite's comment no longer cites log-usage.bats; the doc says the variable is the same and bound correctly here, and lists the log-usage.bats defect for the dev cycle. |
| A5 | "Measured, dropped" was quoted as the 2026-11-19 research doc's words; it is the roadmap's phrase (research doc `:209`) | Docs | Mostly accurate | Fact-check claim 29 | for-author | — | ✅ Fixed in f2505603 | Attributed to the roadmap. |
| A6 | The suite header said the section's cases "say so in their names"; the four controls did not, and their names read as a contract although they pass only because the hook sees no gated file (suite `:24-27`, `:569-590`) | Test naming | Mostly accurate / Low | Fact-check claim 34; security 5 | for-author | — | ✅ Fixed in f2505603 | Control names carry "(today only because the hook sees no gated file)"; the header says which cases say what. |
| A7 | "Each gap case first runs the same command with the hook inside REPO, where it must block": the wrong-index case's in-repository run must pass (suite `:490-491`) | Test comment | Mostly accurate | Fact-check claim 37 | for-author | — | ✅ Fixed in f2505603 | Comment now says "do what the header promises (block … ; pass …)". |
| A8 | A bypass family was missing from the table: the trailer's name anywhere in the command satisfies the hook (`hooks/live-verify-gate.sh:176`; `git commit -m "docs: explain the Live-verified: rule"` exits 0 with a gated file staged) | Docs, gate design input | Medium | Security 2 (executed; re-run by the author) | for-orchestrator-synthesis | — | ✅ Fixed in f2505603 | Family O added, with a probe row in section 5. The hook is not changed (out of the brief's scope). |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A temp root with a blank in its path broke the fixture: some cases passed for a wrong reason and the wrong-index case told the reader "the gap is closing" | Security 3 (executed) | Low | for-author | — | Fixed in f2505603: the fixture fails all nine cases with a message naming the reason (checked with such a temp root). The recognition control the critic also suggested for the wrong-index case was not added: with the guard, the four unseen cases' in-repository controls cover the same two command forms. |
| C2 | No case pins the `-F FILE` half: a fix that follows the directory but reads the message file from the hook's directory would stay green; the gap helper's message promised the file's name, which a fail-closed refusal would not have | Security 4 (traced) | Low | for-orchestrator-synthesis | — | Fixed in f2505603 for the message. Acknowledged for the cases: today no `-F` case can tell the two apart (the hook sees nothing from outside); the doc's fix brief asks for them. Revisit trigger: any change that makes the hook follow `-C` or `cd`. |
| C3 | The owner question said the launcher's receipt "still refuses it at run time"; the launcher probes an unverified config and refuses only one that fails (`devcontainer-config/cc-isolated.sh`, the `is_verified_live` note) | Security 6 | Low | for-orchestrator-synthesis | — | Fixed in f2505603 (section 4, section 6's tiebreaker and the option table). |
| C4 | The candidate list had no loud-but-not-blocking option, and the pruning of the `cwd`-field candidate rested on an unverified fact | Security 8; fact-check claim 18 (Unverifiable) | Informational | for-orchestrator-synthesis | — | Fixed in f2505603: candidate [11] listed with why it is set aside; the `cwd` field's content is marked assumed. |
| C5 | The four no-repository cases built a second repository they never used (about 0.2 s per run) | Performance 2 | Informational | for-author | — | Fixed in f2505603: `norepo_dir` and `other_repo`. |
| C6 | Fixture commits read the caller's global git config (predates the branch; the branch doubles the calls in the new cases) | Performance 3 | Informational | for-author | — | Won't-Fix here. Reason (the override log cannot be edited on a self-merge branch): predates the branch and is outside the brief's goal; listed in the doc's "Seen, not acted on" for the dev cycle. |
| C7 | The live dry run in the real harness (research doc section 3) could not be re-run by a reviewer | Fact-check claim 12b (Unverifiable) | Low | for-orchestrator-synthesis | — | Acknowledged: the doc marks the conclusion as inferred and says why there is no positive control; the fact-check found that caveat accurate. |
| C8 | `test/hooks/log-usage.bats:162,183`: the ceiling never reaches the hook under test (outside this branch) | Fact-check escalation | Low | for-orchestrator-synthesis | — | Won't-Fix here. Reason: another suite's defect, outside the brief's goal; listed in the doc's "Seen, not acted on" for the dev cycle. |
| C9 | Wall time of the file grew from about 13 s to about 18 s under load (nine cases, 0.2 to 0.6 s each); the `fast` tag already did not fit one older case | Performance (question 3) | Informational | for-orchestrator-synthesis | — | Acknowledged: proportionate to what the cases check; the tag question is listed for the dev cycle. |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

None claimed. The critics routed six endorsement claims (argv-safe helpers, payloads built with `jq --arg`, the controls catching an over-blocking fix, no temp files left, no name collisions under parallel runs, no timing assertions); on a loop pass they stay pending execution verification.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched | `git diff --stat 33237cf9...6291ddf8` lists one bats file and one doc under `docs/working/`; no fact-check claim in its domain |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | research doc `:156-159` (the watch command) | fact-check 23, security 1, performance 1 | distinct defects: each fragment names its own mechanism and fix (pathspecs, either-trailer, no cursor); fixed together as A2 |
| 2 | research doc `:169-186` (the bypass table) | fact-check 25, security 7, security 2 | distinct defects: a column's scope, a missing family and another missing family |
| 3 | suite `:565-595` (the controls) | fact-check 34, security 5, security 4 | distinct defects: 34 and 5 are the same naming point (A6); 4 is the unpinned `-F` half (C2) |

---

## Fix-drift check

`scripts/lite-review.py --repo . --range 6291ddf8..HEAD --mode fix-drift` at f2505603: 3 findings, all Low `unverified claim` (the doc cites `cc-isolated.sh`'s "BLESSED IS NOT VERIFIED" header and `is_verified_live` note, hook line 176, and `log-usage.bats` lines 162 and 183, none of which the diff shows). Each was checked against the file and holds.

One claim no commit can edit: f2505603's message says "Size: 205 code lines against main". The count at f2505603 is 189 (pr-prep step 1a's command). `[auto: code-review]`-style record, Accepted-immutable: the message cannot be changed without rewriting the branch.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
