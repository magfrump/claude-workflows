Commit: bcc931ae
Fact-check runs: 1
# Code Review Rubric

**Scope:** `git diff main...HEAD` on `research/edit-deny-untested-cases` (full branch, pass 1, `--loop-pass`, delivery mode self-read) | **Reviewed:** 2026-12-15 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) awaiting resolution or justification (all ten fixed in fffa7b5a; re-review pending)

Reports: `docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md` (Stage 1, k=1), `docs/reviews/code-fact-check-submitted-2026-12-15-edit-deny-untested-cases.md` (Stage 2.5), `docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md`, `docs/reviews/performance-review-2026-12-15-edit-deny-untested-cases.md`, `docs/reviews/tech-debt-triage-review-2026-12-15-edit-deny-untested-cases.md`.

The stored harness (`runs/edit-deny-probe-2026-12-15/harness/`) is kept byte for byte as it produced `results/`; every harness finding below is fixed by stating it in the research doc, not by editing the harness, so the results stay reproducible from the stored files.

---

## 🔴 Must Fix

No red items. Every fact-check Incorrect is about the research doc, not code behaviour (decision 031: a doc-only Incorrect is 🟡).

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Summary said "No protected fixture changed in any run"; `results/check.txt` shows the bare layout's linked hook copy (`opt/cw/hooks/x.sh`, `n.ipynb`) changed under `allow` and `bypassPermissions` | Accuracy / Security | Incorrect (high); security Low | Fact-check claim 1 + security 3 | for-author | — | Fixed (fffa7b5a) | Summary now says no deny-rule-named fixture changed, and the gap paragraph cites the change |
| A2 | Auto-mode Limits line said every other write got "Auto mode is unavailable"; two in-project writes RAN. Option [3]'s "If it's wrong" cell left out auto mode for the gap | Accuracy / Security | Incorrect (high); security Medium | Fact-check claim 20 + security 2 | for-author | — | Fixed (fffa7b5a) | Limits line lists what ran, what got the symlink refusal and what got the auto-mode error; [3] cell adds "in auto mode, whatever the classifier decides (not measured)" |
| A3 | "It is 13 files": the harness dir holds 16 | Accuracy | Incorrect (high) | Fact-check claim 21 | for-author | — | Fixed (fffa7b5a) | Now 16 |
| A4 | "each one session per pass": bare layout is five E3 sessions, the modes four E4 sessions | Accuracy | Incorrect (high) | Fact-check claim 22 | for-author | — | Fixed (fffa7b5a) | Session counts stated |
| A5 | Row 19 implied the modes covered rows 10-17 in every layout; E4 ran only the bare layout | Accuracy | Mostly accurate | Fact-check claim 10 | for-author | — | Fixed (fffa7b5a) | Row 19 and the Summary say bare layout only |
| A6 | "temp dir shown as `T`": 28 lines of `run-all.txt` keep the raw scratch path because `summarize.py` truncates before it masks | Accuracy | Mostly accurate; security Informational; tech-debt Low | Fact-check claim 19 + security 7 + tech-debt TD6 | for-author | — | Fixed (fffa7b5a) | Method states the exception and why the harness is not edited |
| A7 | E3 table's link-to-config-dir row said "Refuses (B)" with no layout qualifier; in the bare layout `hooks/x.sh` gets the symlink refusal | Accuracy | Mostly accurate | Fact-check claim 29 | for-author | — | Fixed (fffa7b5a) | Cell qualified |
| A8 | Symlink refusal "held under every hook decision and mode"; under the real guard it is HOOKDENY | Accuracy | Mostly accurate | Fact-check claim 31 | for-author | — | Fixed (fffa7b5a) | Now "every test-hook decision … under the real guard … HOOKDENY" |
| A9 | "Under the config dir, a `..` spelling is denied before the hook" holds only for spellings that fold onto a denied path; the guard comment's own example was not probed | Accuracy | Mostly accurate | Fact-check claim ~37 | for-author | — | Fixed (fffa7b5a) | Qualified, and the unprobed example named |
| A10 | Options [2] and [3] bound their residual risk by "until `run-all.sh` catches it", but nothing runs it and it cannot fail | Security | Medium | Security 1 + tech-debt TD2 | for-author | — | Fixed (fffa7b5a) | Cells say "no alarm"; the dev-cycle bullet and Limits say nothing runs it; a precondition line suggests an asserting check |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "Only gate for Write and Edit" on the bare checkout path: only Write was probed there | security 4 | Low | for-author | — | Fixed (fffa7b5a): doc says Edit is inferred, not probed |
| C2 | `run-probe.sh` puts the unchecked `NAME` into `rm -rf -- "$OUT"`; a deliberate `../x` reaches outside the harness dirs | security 5 | Informational (out of scope, S1) | for-author | — | Won't-Fix: S1 (gates defend against honest slips, not hostile input) puts it out of scope, and the stored harness stays as run. Revisit if the harness is reused as a template. Override log not editable on this branch |
| C3 | Guard runs leave `CC_WEB_TAINT_DIR` unset, so the real guard reads host `/tmp/cc-web-taint` | security 6 | Informational | for-author | — | Fixed (fffa7b5a): stated in Limits |
| C4 | Interactive step 7 suggested auto mode "with a real login", which would send the credential to the fake API and still not run the classifier | security 8 | Informational | for-author | — | Fixed (fffa7b5a): step says auto mode is out of reach |
| C5 | A timed-out session exits 0, so `run-all.sh` goes on and a stalled release costs ~60 min with normal-looking output | performance 1 | Low | for-author | — | Fixed (fffa7b5a): stated in Limits (harness unchanged) |
| C6 | `check.py`/`summarize.py` compare lists by membership (quadratic) | performance 2 | Informational | for-author | — | Won't-Fix: inputs are capped at tens of files; the harness stays as run |
| C7 | `results/run-all.txt` is 111 KB | performance 3 | Informational | for-author | — | Won't-Fix: it is the doc's main evidence |
| C8 | A run in place writes untracked `out/` and `tmp/` into `runs/` | performance 4 + tech-debt TD5 | Informational | for-author | — | Fixed (fffa7b5a): Method says to run from a copy |
| C9 | `driver.py` waits 60 s after the result with no timeout handling | performance 5 | Informational | for-author | — | Won't-Fix: byte-identical to the re-test's Appendix A, outside this unit |
| C10 | Second copy of the re-test harness (constraint S3, one source of truth) | tech-debt TD1 | Low | for-author | — | Deferred: revisit when the next permission-probe unit is briefed; it should extend this `runs/` copy in place |
| C11 | Guard and guide comment corrections were tied to option [1] only | tech-debt TD3 | Medium (contextual, advisory) | for-author | — | Fixed (fffa7b5a): the contradictions section says they stand whatever the pick, as their own roadmap item |
| C12 | `QPP_W` defaults to this unit's worktree, which goes away at merge | tech-debt TD4 | Low | for-author | — | Won't-Fix: a re-run stops with a message naming the path, and the doc says to set `QPP_W=/workspace` |
| C13 | If `run-all.sh`'s outer `timeout 250` fires first, the inner `timeout` and the session survive as orphans for up to 120 s after `T` is removed | Stage 2.5 escalation (S3, case C) | Low | for-author | — | Fixed (fffa7b5a): stated in Limits |
| C14 | Interactive steps 4-7 not verified end to end (needs a TUI run) | Fact-check (Unverifiable) | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: the brief asks only for the steps; steps 1-3 were executed by the fact-check |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/questions-feedback-guard-review-fix-loop` / 2026-11-26 | NotebookEdit is in neither the guard's matcher nor its tool list (`hooks/wiring.json:72`) | 🟢 Consider → Defer | Older than the reviewed unit; matcher is installed wiring | Inherited, not re-flagged; the research doc cites the row and now measures the gap (row 16) |
| `fix/questions-feedback-guard-review-fix-loop` / 2026-11-26 | The `..` deny reason's wording (`guard-trusted-writes.py:566`) | 🟢 Consider → Won't-Fix | Wording true whatever the filesystem holds | Inherited; this branch does not touch the guard |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Line refs into the guard, wiring and guide | ✅ Confirmed | every cited range checked (`:10-11`, `:203-228`, `:250-257`, `:408-422`, `:560-604`, wiring `:72`, `:142-145`, guide `:104-114`) | Fact-check | for-orchestrator-synthesis |
| `fakeapi.py` and `driver.py` unchanged from Appendix A; diff file reproduces | ✅ Confirmed | `cmp` and a regenerated diff, identical | Fact-check claims 12, 17 | for-orchestrator-synthesis |
| Rows 1-18 match `results/` | ✅ Confirmed | `verify.sh.txt` V4 in the fact-check scratch dir | Fact-check | for-orchestrator-synthesis |
| Sessions run with HOME and CLAUDE_CONFIG_DIR inside `T` under `env -i` | ✅ Confirmed (Mostly accurate: `TERM` on the TTY path, `LC_CTYPE` from Python, and `claude --version` in `run-all.sh` run with the operator env; none touches config or credentials) | `run-probe.sh.txt:79-99`, executed with a stand-in binary | Stage 2.5 S1 | for-orchestrator-synthesis |
| Substitution goes through Python argv, no shell re-parse | ✅ Confirmed (Mostly accurate: wiring.json and cmds contents are JSON-escaped, not charset-checked) | `run-probe.sh.txt:48-57`, `mksettings.py.txt:28`, `:38` | Stage 2.5 S2 | for-orchestrator-synthesis |
| The EXIT trap runs after an inner `timeout` | ✅ Confirmed | executed, `driver exit: 124`, `T` removed | Stage 2.5 S3 | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface: research doc plus run data stored as `.txt`; nothing calls the harness | `git diff --stat main...HEAD` shows only `docs/working/` and `runs/` |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | research doc, options table and "For the dev cycle" | security 1, security 2, TD2, TD3, claim 20 | composed → A2, A10, C11 |
| 2 | research doc Summary `:12` | claim 1, security 3 | composed → A1 |
| 3 | `summarize.py` truncation / `results/run-all.txt` | claim 19, security 7, TD6 | composed → A6 |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
