Commit: cb15b987
Loop closed at cb15b987
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `main...test/no-early-exit-pipes`, full branch (pass 2, the confirming pass; pass 1 was at 7ff7a8da) | **Reviewed:** 2026-12-29 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

All four come from pass 1 and are about wording in `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md`. None changes a verdict there.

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
| C1 | If bash cannot write the temp file of a large here-string, the two checks that expect no match read it as "no match" (`test/cc-isolated-functions.bats`, "in both lists" and "the image COPYs host tool"). Forced only with `ulimit -f 0` and 300 KB; the real texts are about 100 bytes | security 1 | Informational | for-orchestrator-synthesis | — | Acknowledged: no change, as the critic advises. Revisit if either list grows past a pipe's size (64 KB). Pass 2 raised it again, with the same advice |
| C2 | The research doc's tables leave out `test/scripts/dev-cycle-runtime-log.bats:180`, whose body loads `scripts/lib/runtime-log.sh` (`pipefail` inside a function with `local -`, no pipe, safe), and list the `cc-push.bats` `head \| tr` pipe under shells that have `pipefail`, which that test's shell does not. No verdict changes; the finding is only about the loop's own record | Fact-check pass 2, claim 7 | Mostly accurate | for-author | — | Fixed after the pass; no pass read the fix |
| C3 | The "image COPYs host tool" check misses `ADD`, a host tool that is not the first source, and a `COPY` that is indented, in lower case or followed by a tab. The same on `main`; today's Dockerfile has none of these | security 2; submitted claim 26b | Informational | for-orchestrator-synthesis | — | Acknowledged: not from this branch, and outside the brief. Revisit when the Dockerfile gains an `ADD` or a multi-source `COPY` |

---

## ↩️ Considered Overrides

Scan: pre-filter, 159 of 1205 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| All 12 searches find what the old ones found, on 24 short texts and on a match before long text. The old form could also return 141 on a match in short text, rarely (up to 2 in 3,000); the new form never did | ✅ Confirmed | `test/cc-isolated-functions.bats:161` — "grep -q 'devcontainer.json' <<< \"$output\""; the 12 old and 12 new lines from the diff run side by side (claims 1 and 25, executed) | Fact-check | for-orchestrator-synthesis |
| The before/after table in the research doc | ✅ Confirmed | rebuilt from `main`'s file and the branch's; all nine rows match (executed in all three pass-2 runs) | Fact-check | for-orchestrator-synthesis |
| The "in both lists" check still fails when it should | ✅ Confirmed | `test/cc-isolated-functions.bats:1075`; each of the five host tools planted in `enforcement_files` failed the test (claim 26a, executed) | Security; fact-check | for-orchestrator-synthesis |
| `test/cc-isolated-functions.bats` passes | ✅ Confirmed | one full run at cb15b987, 224 of 224 (claim 27, executed) | Security; fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched (both passes) | `git diff --stat`: one `.bats` file, one research doc and the review files; no fact-check claim about an interface |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
