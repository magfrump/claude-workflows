Commit: b0fe91f4
Fact-check runs: 1, 1, 3
# Code Review Rubric

**Scope:** docs/foreign-repo-first-open-check, 16566d88..b0fe91f4 (pass 3, the final confirming pass: no `--loop-pass`, full branch) | **Reviewed:** 2026-12-04 | **Status: 🟡 NEEDS ATTENTION AT THE REVIEWED COMMIT; all rows resolved in the commit after the pass** — no red; two Medium, one Incorrect (in this rubric), five wordings; single-sample critic review; absence of findings is not an attestation

Delivery mode: self-read (one prose file). Fact-check k=3 (final confirming pass, decision log 63), merged most-severe-wins. The fact-check and critic reports were returned in-session, not committed (this brief's Paths: none lands only its research doc and this rubric).

Loop history. Pass 1 (at d7eaf13d, `--loop-pass`) found one red (R1: the check covered only the tree checked out at launch) and thirteen amber or green rows (A1-A10, C1-C3). Pass 2 (at 1175b42e, `--loop-pass`, range d7eaf13d..1175b42e) found one Incorrect, four Medium and seven wordings (P2-A1 to P2-A7, P2-C1). Pass 3 confirms every pass-1 and pass-2 fix on read. This was the third iteration under the loop's cap of three (`workflows/review-fix-loop.md`, "Hard cap"); its findings are resolved in the commit after it, which no further pass re-reviewed. No `Loop closed at` line: the confirming pass was not clean.

---

## 🔴 Must Fix

None at b0fe91f4.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| P3-A1 | A project `env` entry (`PATH`, `BASH_ENV`, `NODE_OPTIONS`, `LD_PRELOAD`, `PYTHONPATH`, `GIT_CONFIG_*`) can redirect what an acknowledged command, and the harness's own hooks, run without changing the digest (doc :93, :97) | Security | Medium | security-reviewer F1 | for-author | — | Fixed after pass 3 (off-allowlist `env` entries cannot be acknowledged; acknowledgeable commands are an allowlist) | — |
| P3-A2 | Newline escaping covered settings values only; paths and other printed values reach the screen through `scan_vis`, which keeps newlines (doc :92) | Security | Medium | security-reviewer F2 | for-author | — | Fixed after pass 3 (every printed foreign string escaped; a newline-in-file-name test) | — |
| P3-A3 | This rubric's pass-2 version cited a nonexistent P2-A9 and said "fifteen" pass-1 amber or green rows (there were thirteen) | Docs | Incorrect | fact-check (2 of 3 runs) | for-orchestrator-synthesis | — | Fixed after pass 3 (this version) | — |
| P3-A4 | Five wordings: the auditor accepts only `.md`, `.txt` and extensionless files under skills/commands/agents/memories and also has a plain-language red-flag detector (:63); the new file becomes a host tool only once added to `live-verify-gate.sh:124` (:100); §7's pass-2 "All were fixed" omitted the Won't-Fix and the unverifiable moved to the probe (:117); the `mcp.md` `-p` quote is under "Project scope" (:35); nothing configures the container's git keys, while host tools pass them per command (:43) | Docs | Mostly accurate | fact-check (merged) | for-author | — | Fixed after pass 3 | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| P3-C1 | The headless mark's form was left to the build; a file the container can write would be forgeable (within the stated user-level persistence residual) | security-reviewer F3 | Informational | for-author | — | Fixed after pass 3 (the mark is launcher-set environment only) |
| P3-C2 | Fetching launchers beyond the listed ones (`bunx`, `pnpm dlx`, `deno run https://…`); the harness's code-review run loads a skill from an `--add-dir` directory the flag may drop | security-reviewer (untested candidates) | Informational | for-author | — | Fixed after pass 3 (allowlist wording; the `--add-dir` case added to the probe) |
| P2-C1 | The doc's S8 summary vs the unit growing `cc-isolated.sh` and `install.sh` by a few lines | fact-check pass 2 C31 | Low | for-author | — | Won't-Fix (the doc says so and asks the brief to cap it) |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The four direct `claude -p` calls named in the doc are exactly those under `scripts/` that bypass `claude_headless_flags()` | ✅ Confirmed (read) | rg sweep; `self-improvement.sh:875,933,1923`, `si-morning-summary.sh:870` | fact-check (3 of 3), security-reviewer pass 3 | for-author |
| The trust-prompt wording, what `permissions.md` says `--setting-sources user` drops, `allowManagedHooksOnly` being managed-only, and `cli-reference.md`'s inheritance wording | ✅ Confirmed (docs fetched 2026-12-04) | permissions.md, cli-reference.md, settings-reference.md | fact-check (3 of 3) | for-author |
| A default clone carries only sample hooks and a minimal `.git/config`; a tracked `*.md -diff` hides a change from plain `git diff` | ✅ Confirmed (pass 1, not re-run) | executed probe, git 2.39.5 | fact-check pass 1 | for-orchestrator-synthesis |
| `scripts/lite-review.py` runs `claude -p` in an empty temp directory, so it loads no project | ✅ Confirmed (read) | `lite-review.py:168-178` | security-reviewer passes 2 and 3 | for-author |

---

## ⚠️ Unverified Findings

Security F1-F3 rest on read-static evidence and the docs as fetched. Product behaviour (what `--setting-sources user` drops, subagent inheritance, whether hook subprocesses inherit settings `env`) is deferred to the unit's host probe. Unverifiable in every pass: the raw fact-check counts in §7 (reports not committed), and `.lfsconfig` being read by git-lfs (the doc marks it unverified).

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only with no logic changes | `git diff --stat 16566d88..HEAD` shows only `docs/` markdown |
| api-consistency-reviewer | No public API surface touched | no exported symbol, schema, flag or config key changed |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | research doc :90, :93 | security F1, F3 | distinct defects: F1 is the digest's binding, F3 the mark's form |
| 2 | research doc :117 | fact-check (merged) | one defect, three runs |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
