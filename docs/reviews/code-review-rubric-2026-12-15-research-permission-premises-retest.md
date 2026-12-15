Commit: 009ad132
Loop closed at 009ad132
Fact-check runs: 1, 3
# Code Review Rubric

**Scope:** `research/permission-premises-retest`, full branch against main (`git diff main...009ad132`), final confirming pass (pass 2, no `--loop-pass`, k=3) | **Reviewed:** 2026-12-15 | **Status: 🟢 PASSES** — 0 red; 5 amber, all fixed in the commit after 009ad132 (clean convergence, review-fix loop exit condition 1)

Pass 1 (loop pass, k=1, at 7b23b8c0) found 0 red and 2 amber, both fixed in 009ad132; see Pass history. The diff touches no hook, settings or enforcement file, so under tier policy T every fact-check Incorrect here is doc-class (🟡), not 🔴.

---

## 🔴 Must Fix

No red items. The three fact-check Incorrects concern doc prose or the harness in the doc's appendix (tier T: doc-class → 🟡). No critic finding mapped to red.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A re-run can print stale results. `run-probe.sh` never clears `out/<probe>/`, and `r()` drops its exit status. The P0 canary greps an old `shell.log` and never checks `QPP-RAN`, so on a re-run a real-shell P0 passed the gate (`docs/working/research-2026-12-15-permission-premises-retest.md:39`, `:658`, `:700`, `:762-764` at 009ad132) | Security / correctness | Medium; fact-check Incorrect, k=3 agreement | code-fact-check r1+r2+r3; security-reviewer F1; tech-debt 1 | for-author | — | Fixed | `run-probe.sh` now runs `rm -rf -- "$OUT" && mkdir -p -- "$OUT"`, `r()` aborts on a probe failure, and P0 requires a `RAN ` line plus the stub log. Checked by seeding a stale log and running P0 with a real shell: "ABORT: the stub shell was not used". `run-all.sh` re-run: verdicts unchanged. |
| A2 | Summary row 6 and P3 said a write outside the working directories still prompts against a hook `allow`. Only `~/.bashrc` was probed; in the review's probe, `~/plain-outside.txt` and `/var/tmp/…` ran (`:20`, `:140`) | Security | Medium; fact-check Incorrect (single replicate, executed) | code-fact-check r1; security-reviewer F3 | for-author | — | Fixed | Both places now say the redirect to `~/.bashrc` prompts, that this is specific to the file, and cite the review's probe. |
| A3 | The stub shell was opt-in: any fourth argument other than `stub` ran real bash, and the corpus group runs have no canary | Security | Medium | security-reviewer F2 | for-author | — | Fixed | `run-probe.sh` accepts only `stub` or `real` (tested: `Stub` gives exit 1 and no output dir). Appendix B says to run `run-all.sh` first and go on only if P0 passes. Method scopes "no command executes" to stub mode. |
| A4 | The `QPP_W` default names this branch's worktree, which is removed at merge; a missing checkout makes the real-hook probes silently run with no hook | Correctness | Medium (advisory) | tech-debt-triage 2 | for-author | — | Fixed | `run-probe.sh` exits if `$QPP_W/hooks/auto-approve-allowed-commands.sh` is missing (tested with `/nonexistent`: exit 1). `recorder.sh` already fails loudly (exit 127 fails the bats tests). |
| A5 | P2's hook was called "Q-176's test hook"; it is the allow-all `hook-decide.sh` (`:115`, run-all comment `:770`) | Docs | Low; fact-check Incorrect (r1), Mostly accurate (r2, r3) | code-fact-check | for-author | — | Fixed | Doc and `run-all.sh` comment now say "allow-all hook". |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "A trap ... on every exit": a run killed by the outer `timeout` can leave the temp dir and an orphaned session for up to 120 s | fact-check (Mostly accurate, r2, r3) | Low | for-author | — | Fixed: Method states the exception |
| C2 | The interpreter probe wrote `/x`, outside the deny rule | fact-check (Mostly accurate, r2, r3) | Low | for-author | — | Fixed: P6 now writes `~/.qpp/target.json`; still RAN |
| C3 | P7's "the target files exist": only `settings.json` and `x/` do | fact-check (Mostly accurate, k=3) | Low | for-author | — | Fixed |
| C4 | The 26 SILENT/RAN rows: allow-rule matches also in g00 and probably g13 | fact-check (Mostly accurate, k=3) | Low | for-author | — | Fixed |
| C5 | DENIED also labels tool-validation errors (NotebookEdit) | fact-check (Mostly accurate, r1, r3) | Low | for-author | — | Fixed: Method says so |
| C6 | `compare.py` counts g07/g16 `ls -la` by the first of mixed hook decisions | fact-check (Mostly accurate, r3) | Low | for-author | — | Fixed: noted under the corpus table |
| C7 | plan.py comment "keep every test name": all are `?` | fact-check (Mostly accurate, r1) | Low | for-author | — | Fixed: the comment says why |
| C8 | "No path is substituted into a string a shell re-parses" ignores `@T@` in probe command text | fact-check (Mostly accurate, r1); Stage 2.5 claim 2b (Incorrect) | Low | for-author | — | Fixed: Method and the `run-probe.sh` comment name `@T@` and the charset check |
| C9 | "four full passes", "two corpus passes" unverifiable | fact-check (Unverifiable, k=3) | Low | for-author | — | Fixed: the doc now cites the kept outputs |
| C10 | The gotcha quoted "Ignoring 2 …"; no saved output holds it | fact-check (r2 Unverifiable) | Low | for-author | — | Fixed: now quotes P4b's saved stderr |
| C11 | P7 used a stand-in directory, not the guard's real target paths | security-reviewer F4 | Low | for-author | — | Fixed: Limits and the second owner question name it |
| C12 | "literal Bash writes" generalises from six writers | security-reviewer F5 | Low | for-author | — | Fixed: Limits names the six and some unprobed ones |
| C13 | Guide citation was `:90-94`; the paragraph is `:90-98` | tech-debt-triage | Low | for-author | — | Fixed |
| C14 | Harness portability: `env -i PATH` and the one-block input listing | tech-debt-triage 4 | Low | for-author | — | Deferred: revisit when the harness is promoted to `scripts/` or at the next re-run (the doc's Watch item) |
| C15 | The roadmap item's own scenario was not probed: an `Edit(...)` deny on a Bash write while a hook answers `ask` | fact-check escalation (r3) | Low | for-orchestrator-synthesis | — | Deferred: the roadmap item becomes a watch that re-runs the harness; add this case at that re-run |
| C16 | The stale #39344 premise in about 8 enforcement, test and roadmap files (carried from pass 1) | tech-debt-triage | Medium (advisory, pre-existing) | for-author | — | Deferred: proposal item 1 (enforcement files are out of this brief's scope) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `integrate/q077-q078-q080` / 2026-09-27 (override-log row at line 147) | The hook re-implements part of Claude Code's permission engine; justified only if a hook `allow` overrides deny (#39344 shows it for `ask`) | See log | Prior call on the hook's deny reader | Context only. This diff changes no hook; the doc's P1 and P2 data bear on that call and are routed to the owner, not acted on. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The guide paragraph is safe for a bare-host reader: scoped to headless runs and the version, deny rules still required, guard still defers | ✅ Confirmed | `guides/bare-host-hook-wiring.md:90-98`; `hooks/guard-trusted-writes.py:569-572` (HARD tier match → `defer()`) | security-reviewer; Stage 2.5 claim 1 (Verified) | for-orchestrator-synthesis |
| The auto-approve hook only ever emits `allow`; its one `exit 2` is unreachable as wired | ✅ Confirmed | `hooks/auto-approve-allowed-commands.sh:374`, `:480`; `hooks/wiring.json:85`; executed on a byte-identical copy | security-reviewer; Stage 2.5 claim 3 (Verified, executed) | for-orchestrator-synthesis |
| P4b is routed as agent work that only narrows access | ✅ Confirmed | research doc "For the dev cycle" (009ad132 `:263`): "Both fixes only narrow access" | security-reviewer; Stage 2.5 claim 4 (Verified) | for-orchestrator-synthesis |
| Probe verdicts P0–P7 and the corpus counts reproduce | ✅ Confirmed | three independent re-runs matched `run-all-3.out` with temp names masked; corpus 30/13/2/97/26 reproduced (r3) | code-fact-check k=3 | for-orchestrator-synthesis |

Stage 2.5 claim 2b ("never puts a path into a string a shell re-parses") was Incorrect and is not a Confirmed-Good row; see C8.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## Skipped critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Copy-only diff: no logic, query, loop or dependency change ships | `git diff --stat main...HEAD`: the research doc, the guide paragraph and this loop's review artifacts; the appendix code is not installed or run by anything |
| api-consistency-reviewer | No public surface touched | No exported symbol, schema, CLI flag or config key changed |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | Appendix A `run-probe.sh` / `run-all.sh` (stale `out/`, canary) | fact-check Incorrect (k=3); security F1; tech-debt 1 | one defect, three reports: merged into A1 |
| 2 | Summary row 6 / P3 | fact-check r1 Incorrect; security F3 | one defect: merged into A2 |
| 3 | `run-probe.sh` inputs (`SHELLMODE`, `QPP_W`) | security F2; tech-debt 2 | distinct defects: A3 and A4 |

---

## Pass history

- Pass 1 (7b23b8c0, `--loop-pass`, k=1): 0 red; 2 amber (P4b routing; guard-shrink evidence), both fixed in 009ad132 with the P7 probe; 13 Consider rows, 11 fixed, one Won't-Fix (citations located by section name), one Deferred (carried as C16).
- Pass 2 (009ad132, final, k=3, full panel): this rubric. Fact-check verdict stability 13/19 (68%).

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
