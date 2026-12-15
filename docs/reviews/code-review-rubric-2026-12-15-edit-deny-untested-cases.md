Commit: f19a5334
Fact-check runs: 1, 3
# Code Review Rubric

**Scope:** `git diff main...HEAD` on `research/edit-deny-untested-cases` (full branch; pass 1 `--loop-pass` at bcc931ae, pass 2 confirming run at f19a5334 without `--loop-pass`, k=3; delivery mode self-read) | **Reviewed:** 2026-12-15 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) awaiting resolution or justification (pass-1 rows fixed in fffa7b5a, pass-2 rows in 368b6af2; pass 2 was not clean, so a further confirming pass follows)

Critic reports are overwritten each pass; pass 1's are in commit f19a5334. Reports: `docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md` (pass 1: Stage 1, k=1; pass 2: merged from `code-fact-check-report-r{1,2,3}-2026-12-15-edit-deny-untested-cases.md`, k=3), `docs/reviews/code-fact-check-submitted-2026-12-15-edit-deny-untested-cases.md` (Stage 2.5), `docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md`, `docs/reviews/performance-review-2026-12-15-edit-deny-untested-cases.md`, `docs/reviews/tech-debt-triage-review-2026-12-15-edit-deny-untested-cases.md`.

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
| A11 | E3 guard column said "(would deny)" for the `..` and relative-path rows; the hook gets the folded absolute path, which the guard classifies plain `hard` and defers on | Accuracy / Security | Incorrect (medium); security Low | Fact-check pass 2 claim 1 (r2; r1, r3 Mostly accurate) + security pass 2 #3 | for-author | — | Fixed (368b6af2) | Cells read "(would defer …)"; a legend marks observed vs inferred cells; the dev-cycle bullet says the relative-path resolution is unreachable too |
| A12 | Options [2]/[3] said a later release leaves the spellings "to native deny alone"; in that scenario no deny matches at all | Security | Medium | Security pass 2 #1 | for-author | — | Fixed (368b6af2) | Cells say "no deny at all" and what happens then |
| A13 | Three layouts the guard's resolved tier models (symlinked config dir, linked `settings*.json`, linked `~/CLAUDE.md`) were never probed, so "[2] … without opening a known gap" rests on layouts that leave them out | Security | Medium | Security pass 2 #2 | for-author | — | Fixed (368b6af2) | Listed in Limits; [2]'s cost says its `Live-verified:` probe should cover them; the "no pick" line is qualified |
| A14 | Summary: two protected files changed, not one; one bare-layout spelling was stopped by the symlink-write check, not a deny | Accuracy | Mostly accurate | Fact-check pass 2 claims 2, 3 + security pass 2 #5 | for-author | — | Fixed (368b6af2) | Summary names both files and the exception |
| A15 | Row 10 claimed all five hook columns for the config dir outside HOME; only no-hook and guard ran there | Accuracy | Mostly accurate | Fact-check pass 2 claim 4 | for-author | — | Fixed (368b6af2) | Row qualified |
| A16 | E1 block reformatted but not labelled abridged | Accuracy | Mostly accurate | Fact-check pass 2 claim 5 | for-author | — | Fixed (368b6af2) | Labelled |
| A17 | Quoted symlink-refusal target is cut at 220 characters in committed results | Accuracy | Mostly accurate | Fact-check pass 2 claim 6 | for-author | — | Fixed (368b6af2) | Doc says the full text is from the session's API log |
| A18 | "Passes 1 to 4 built the case list": pass 5 added the E4 sessions | Accuracy | Mostly accurate | Fact-check pass 2 claim 7 | for-author | — | Fixed (368b6af2) | Now passes 1 to 5; says only pass 7 is stored |
| A19 | FP-146 is tagged `cause:unverified-claim`, not path-resolution | Accuracy | Mostly accurate | Fact-check pass 2 claim 8 | for-author | — | Fixed (368b6af2) | Tag stated |
| A20 | Step 6's "a dialog on any other call" has an exception (`cfg-link/hooks/x.sh`, symlink refusal) | Accuracy | Mostly accurate | Fact-check pass 2 claim 9 | for-author | — | Fixed (368b6af2) | Exception named |
| A21 | `run-probe.sh` header's list of changes from Appendix A is incomplete | Accuracy | Mostly accurate | Fact-check pass 2 claim 10 | for-author | — | Fixed (368b6af2) | Limits points to the diff file as the full record; the stored harness stays as it ran |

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
| C10 | Second copy of the re-test harness (constraint S3, one source of truth) | tech-debt TD1 | Low | for-author | — | Deferred: revisit when Q-476 (the version watch) fires or the next permission-probe unit is briefed; it should extend this `runs/` copy in place |
| C11 | Guard and guide comment corrections were tied to option [1] only | tech-debt TD3 | Medium (contextual, advisory) | for-author | — | Fixed (fffa7b5a): the contradictions section says they stand whatever the pick, as their own roadmap item |
| C12 | `QPP_W` defaults to this unit's worktree, which goes away at merge | tech-debt TD4 | Low | for-author | — | Won't-Fix: a re-run stops with a message naming the path, and the doc says to set `QPP_W=/workspace` |
| C13 | If `run-all.sh`'s outer `timeout 250` fires first, the inner `timeout` and the session survive as orphans for up to 120 s after `T` is removed | Stage 2.5 escalation (S3, case C) | Low | for-author | — | Fixed (fffa7b5a): stated in Limits |
| C14 | Interactive steps 4-7 not verified end to end (needs a TUI run) | Fact-check (Unverifiable) | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: the brief asks only for the steps; steps 1-3 were executed by the fact-check |
| C15 | No-taint-ask statement cannot be checked from stored results (a guard `ask` and a Claude Code prompt both read PROMPTED) | Fact-check pass 2 claim 11 (Unverifiable) | Unverifiable | for-author | — | Fixed (368b6af2): reworded; the guard settles HARD paths before reading taint state (security pass 2) |
| C16 | Second orphan path: `driver.py`'s `p.wait(timeout=60)` raises without killing `claude`, which is left with no time limit | performance pass 2 #1 | Low | for-author | — | Fixed (368b6af2): stated in Limits; code is Appendix A's, unchanged |
| C17 | C5's cost not stated (up to 120 s per session; "about a minute" untimed) | performance pass 2 #2 | Informational | for-author | — | Fixed (368b6af2) |
| C18 | The suggested asserting check would inherit the timeout and orphan paths; it needs a call site (S6) and, as a gate, a deny list the change cannot edit (H1) | performance pass 2 #3 + security pass 2 #4 | Informational | for-author | — | Fixed (368b6af2): precondition line names both |
| C19 | Version watch Q-476 not mentioned; its Read line names only the re-test harness | tech-debt pass 2 TD7 | Medium (contextual, advisory) | for-orchestrator-synthesis | — | Fixed (368b6af2): "For the dev cycle" asks the cycle to add this harness to Q-476; also gives C10 its trigger |
| C20 | Option [1] still carried the comment fixes that line 199 moved to their own item; N12 unglossed | tech-debt pass 2 TD8 | Low | for-author | — | Fixed (368b6af2) |
| C21 | E3 guard column mixed observed and inferred outcomes with no legend | tech-debt pass 2 TD9 | Low | for-author | — | Fixed (368b6af2) |
| C22 | Endorsement submitted by performance pass 2: `timeout` kills the whole process group on expiry | performance pass 2 (submitted claim) | — | for-orchestrator-synthesis | — | Not verified: no Stage 2.5 run on this pass; not listed as Confirmed Good |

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
| 4 | research doc E3 guard column `:142-154` | pass 2 fact-check claim 1, security #3, TD9 | composed → A11, C21 |
| 5 | research doc options table `:188-200` | security pass 2 #1, #2, #4, TD7, TD8, perf #3 | composed → A12, A13, C18, C19, C20 |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
