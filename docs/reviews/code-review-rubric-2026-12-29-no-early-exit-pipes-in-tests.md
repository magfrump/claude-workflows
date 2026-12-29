Commit: 7ff7a8da
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...test/no-early-exit-pipes`, full branch (pass 1, a loop pass) | **Reviewed:** 2026-12-29 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

All four are about wording in `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md`. None changes a verdict there.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The table of bodies that load a script which sets `pipefail` left out `test/cc-host-tool-sources.bats:57` (no pipe, safe) | Accuracy | Mostly accurate | Fact-check claim 10 | for-author | — | Fixed: file added to the row | — |
| A2 | "short answers that `install.sh` waits for" is not true of every `run_pty` call (`test/install-host.bats:501`, `:838`); still safe | Accuracy | Mostly accurate | Fact-check claim 11 | for-author | — | Fixed: "at once or at a prompt" | — |
| A3 | "load only" for `test/skills/` left out three kinds of loaded file; none sets `pipefail` | Accuracy | Mostly accurate | Fact-check claim 14 | for-author | — | Fixed: the list is gone, the property stays | — |
| A4 | The 2026-11-20 doc did not judge the `\| head` readers in `scripts/` and `hooks/`, as the text implied | Accuracy | Mostly accurate | Fact-check claim 24 | for-author | — | Fixed: says so | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | If bash cannot write the temp file of a large here-string, the two checks that expect no match read it as "no match" (`test/cc-isolated-functions.bats`, "in both lists" and "the image COPYs host tool"). Forced only with `ulimit -f 0` and 300 KB; the real texts are about 100 bytes | security 1 | Informational | for-orchestrator-synthesis | — | Acknowledged: no change, as the critic advises. Revisit if either list grows past a pipe's size (64 KB) |

---

## ↩️ Considered Overrides

Scan: pre-filter, 167 of 1205 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| All 12 searches give the old result on short text, with and without a match, and no longer lose a match before long text | ✅ Confirmed | `test/cc-isolated-functions.bats:161` — "grep -q 'devcontainer.json' <<< \"$output\""; the 12 old and 12 new lines from the diff run on four texts (claim 1, executed) | Fact-check | for-orchestrator-synthesis |
| The before/after table in the research doc | ✅ Confirmed | rebuilt from `main`'s file and the branch's; all nine rows match (claim 5, executed) | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched (pass 1) | `git diff --stat`: one `.bats` file and one research doc; no fact-check claim about an interface |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
