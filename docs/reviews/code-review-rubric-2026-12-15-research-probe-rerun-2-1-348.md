Commit: e55f1399
Fact-check runs: 1, 3
# Code Review Rubric

**Scope:** research/probe-rerun-2-1-348, `main...HEAD`: pass 1 at f076bc36 (full branch, `--loop-pass`, k=1); final confirming pass at e55f1399 (full branch, k=3, full panel), its findings fixed in 00ada194 | **Reviewed:** 2026-12-15 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

---

## 🔴 Must Fix

No red findings.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | doc:127 said nothing in the shipped wiring opens the `$HOME` escape, because the real hook prompted; it prompted only because it refuses `>` redirects, and it answers `allow` for `cp`/`tee` to `$HOME/…` when those are allowed (`hooks/auto-approve-allowed-commands.sh`) | Security | Medium | security-reviewer, confirmed by execution (`runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.txt`) | for-author | — | ✅ Fixed | 472e287d: residual re-routed to the auto-approve roadmap item as a third over-approval |
| A2 | doc:100 says only the which-code-review doc and two fact-check reports cite `REVIEW.md`; seven reports, two feedback audits and an archived bats test do | Docs | Incorrect (doc-only) | Fact-check claim 21a | for-author | — | ✅ Fixed | 472e287d |
| A3 | doc:33 says HOME/CLAUDE_CONFIG_DIR were in the temp dir and every `claude` call was under `timeout`; `modgap-load.sh.txt:39` inherits CLAUDE_CONFIG_DIR and `run-all.sh.txt:6,47` run bare | Docs | Mostly accurate | Fact-check claim 5 (+ security Info, tech-debt D7) | for-author | — | ✅ Fixed | 472e287d |
| A4 | doc:33/:129 "each one hard-codes BASE=" fits the six probe scripts, not the five helpers | Docs | Mostly accurate | Fact-check claim 6 (+ tech-debt D3) | for-author | — | ✅ Fixed | 472e287d |
| A5 | R15 "No hook: as R14" omits that the `echo ok` control RAN with no hook | Docs | Mostly accurate | Fact-check claim 16b | for-author | — | ✅ Fixed | 472e287d |
| A6 | M7 cites "s5", never defined in the doc | Docs | Mostly accurate | Fact-check claim 19b | for-author | — | ✅ Fixed | 472e287d |
| A7 | doc:33 says three `claude --version` reads are looser; five are (the Edit-deny harness's `run-all.sh.txt:15,45` too) | Docs | Incorrect (doc-only) | Fact-check final, r2 (r1, r3 Mostly accurate) | for-author | — | ✅ Fixed | 00ada194 |
| A8 | doc:14/:127 "refuses every `>` redirect": `/dev/null` and fd duplications pass; it is every redirect to a file | Docs | Mostly accurate | Fact-check final, all three | for-author | — | ✅ Fixed | 00ada194 |
| A9 | doc:127 tee `$HOME` approval also needs `Bash(echo:*)` when fed from `echo x |` | Docs | Mostly accurate | Fact-check final, r2 (executed) | for-author | — | ✅ Fixed | 00ada194 |
| A10 | doc:121: 21 of the 22 partial paths hold only the uid, not the scratchpad id | Docs | Mostly accurate | Fact-check final, r1+r2 | for-author | — | ✅ Fixed | 00ada194 |
| A11 | doc:129: eight `harness/*.txt` files, not seven | Docs | Mostly accurate | Fact-check final, all three | for-author | — | ✅ Fixed | 00ada194 |
| A12 | doc:129: `cr-fake` ignores HARNESS_DIR and reads `fakeapi-log.py` from CRFAKE_DIR (`tools/cr-fake.sh.txt:10,30`) | Docs | Mostly accurate | Fact-check final, all three (+ tech-debt T1) | for-author | — | ✅ Fixed | 00ada194 |
| A13 | doc:100: the `REVIEW.md` citer list misses this branch's own review files | Docs | Mostly accurate | Fact-check final, r1+r3 | for-author | — | ✅ Fixed | 00ada194 |
| A14 | doc:127 says the guard keeps the shipped `Edit` denies closed; it gives no answer for `ln -sf x $HOME/.claude/settings.json` (its TODO A8, `hooks/guard-trusted-writes.py:458-463`) while the hook allows it under `Bash(ln:*)` | Security | Medium | security-reviewer final, confirmed by execution (`runs/probe-rerun-2-1-348-2026-12-15/review/guard-tier-probe.txt`, `hook-writers-probe.txt`) | for-author | — | ✅ Fixed | 00ada194: doc names the gap and routes it with the residual |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `modgap-load.sh`'s `cc()` omits `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1` and seeds a GitHub marketplace source; a re-run with egress may make network calls, against doc:33's "sends no request" | security-reviewer | Low | for-author | — | Fixed (472e287d, doc caveat; script kept as it ran) |
| C2 | doc:121 says one partial scratch path survives; 22 lines do (21 in edit-deny `run-all.txt`); no secrets, only the fake key | security-reviewer | Informational | for-author | — | Fixed (472e287d) |
| C3 | `BASE` is pasted unescaped into generated TypeScript mods (`modgap-deny-fake.sh.txt:26-35`, `modgap-load.sh.txt:34`); a `'` in the path breaks the mod | security-reviewer | Informational | for-author | — | Won't-Fix (scripts stored as they ran; robustness only) |
| C4 | ~120 KB of edit-deny results duplicate the 2.1.347 copies (0 full-width differences) | performance-reviewer | Low | for-author | — | Won't-Fix (the brief asks for raw outputs; doc cites `run-all.txt` lines) |
| C5 | Outer `timeout 600/900` does not reach the nested `timeout` child; a cut run orphans a session and leaves no trace in `results/` | performance-reviewer | Low | for-author | — | Fixed (472e287d, re-run note) |
| C6 | Corpus loop has no overall cap (~1.9 h worst case); `fakeapi-log.py` re-logs earlier user messages (O(n²), n≤3) | performance-reviewer | Informational | for-orchestrator-synthesis | — | Won't-Fix (one-off probes) |
| C7 | D1: the re-test's three-step re-run recipe and script arguments were unrecorded; `cr-fake.sh.txt:10` sets an unused `H` | tech-debt-triage | Medium | for-author | — | Fixed (472e287d, recipe in doc) |
| C8 | D2: Q-476 is answered and nothing triggers the next re-run | tech-debt-triage | Medium | for-author | — | Fixed (472e287d, successor-watch note for the cycle) |
| C9 | D4: `normalize.py` masks only 2.1.347/2.1.348, so a 2.1.349 compare reports false differences | tech-debt-triage | Low | for-author | — | Fixed (472e287d, doc note) |
| C10 | D5: stored `results/retest/run-all.txt` can serve as a diff baseline | tech-debt-triage | Low | for-author | — | Fixed (472e287d) |
| C11 | D6: three copies of the fake API and `run-all.sh` | tech-debt-triage | Low | for-author | — | Won't-Fix (carry intentionally) |
| C12 | Six claims Unverifiable: wrapper version lines, init events, R5 stderr, R11 tool list, g12 init, two W2/W4 atoms rest on uncommitted output | Fact-check claims 3b, 4, 9, 11, 13b, 20b | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |
| C13 | Commit f076bc36 says "Main added a line"; main added two items and moved one, net +1 below line 45 | Fact-check claim 27 | Mostly accurate | for-author | — | Won't-Fix (loop's own commit message, wording only) |
| C14 | Residual named only cp/tee; hook also allows `mv`, `sed -i`, `install`, `ln -sf`, `${HOME}`, `tee … < /dev/null` | security-reviewer final | Low | for-author | — | Fixed (00ada194) |
| C15 | "Third over-approval" assumes the hook, not native matching, turns the prompt into a run; never probed with a `Bash(cp:*)` allow and no hook | security-reviewer final | Low | for-author | — | Fixed (00ada194: caveat plus a next-run row) |
| C16 | Roadmap line cites drifted on main 09819fc2 | security-reviewer final, tech-debt T3 | Informational | for-author | — | Fixed (00ada194) |
| C17 | Commit 208ec5fb "5 Mostly accurate, all about the doc": one was about a commit message | Fact-check final, r2 | Mostly accurate | for-author | — | Won't-Fix (loop's own commit message, wording only) |
| C18 | T2: the successor watch was worded as optional; nothing triggers the next re-run | tech-debt-triage final | Medium | for-author | — | Fixed (00ada194: an explicit ask, repeated in the handoff marker) |
| C19 | T4: no script diffs the re-test baseline, and `normalize.py` masks stored and fresh paths differently | tech-debt-triage final | Low | for-author | — | Fixed (00ada194, doc note) |
| C20 | Final performance pass: no change to scripts or results since pass 1; C4-C6 unchanged | performance-reviewer final | Low | for-orchestrator-synthesis | — | Won't-Fix (as C4-C6) |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Edit-deny output held line for line | ✅ Confirmed | `tools/compare-editdeny.sh` re-run → 914/72/159 lines, 0 real differences, 54 cut-only (FC claim, executed) | Fact-check | for-orchestrator-synthesis |
| `extract.py` rebuilds Appendix A byte for byte | ✅ Confirmed | re-run on the doc at cc4e280f → fakeapi.py and driver.py identical to the Edit-deny copies (FC claim, executed) | Fact-check | for-orchestrator-synthesis |
| 54 sessions all `subtype: success`, `is_error: false` | ✅ Confirmed | `results/retest/envelopes.txt`, counted by script (FC claim, executed) | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public API surface touched | Diff is a research doc plus `.txt` probe scripts and outputs under `runs/`; no exported symbol, schema, flag or config key |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `tools/modgap-load.sh.txt:39`, `harness/run-all.sh.txt:6,47` | A3, security Info 3, D7 | distinct defects: every fragment states the same complete mechanism; no further root |
| 3 | research doc :14, :127 (final pass) | A8, A9, A14, C14, C15 | distinct defects: separate facts about the hook, the guard and the unprobed native step |
| 2 | research doc :14, :63, :127 | A1, A5 | distinct defects: the hook's `cp`/`tee` allow and the no-hook control row are separate facts |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
