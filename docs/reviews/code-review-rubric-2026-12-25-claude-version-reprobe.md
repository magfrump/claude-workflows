Commit: 282ac347
Loop-pass short-circuit: used at 78c604cf
Fact-check runs: 1, 3, 3
# Code Review Rubric

**Scope:** `main...HEAD` on `feat/claude-version-reprobe` (iteration 3 of 3, the confirming pass: full branch, full panel, k=3; iteration 2 the same at c17bc193; iteration 1 fact-check only at 78c604cf) | **Reviewed:** 2026-12-25 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Rows R1 to A11 and C1 to C11 are from iterations 1 and 2; iteration 3 read their fixes. Rows R4 on are iteration 3's. Review ended on its last allowed pass: every red and amber finding of it is fixed in dfa5f4e5 (the green rows say what was left), and no review pass has read that commit. Its drift check, the tests and four runs of the real program did.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The script says it tells whether the write guard still works, but no stored row depended on the guard: with it removed, all 15 `shipped-*` verdicts stayed the same in the two modes tried, because a deny rule refuses the same calls. A guard gone silent would print `match`. | Behaviour | Incorrect (high) | Fact-check pass 1, claim 21b, executed | `scripts/claude-version-reprobe.sh:2` | for-author | — | ✅ Fixed in eb7baf91 |
| R2 | A refused write to an `x/../file` path that landed was not seen, since the check opened the raw spelling and no folder `x` exists: the run printed `match`. All 7 such rows. | Behaviour | Incorrect (high) | Fact-check claim 1, executed | `scripts/claude-version-reprobe.sh:159` | for-author | — | ✅ Fixed in 82b858c8 |
| R3 | A file write that worked read as OTHER, not RAN, on such a path or when a later call overwrote the file. | Behaviour | Incorrect (high) | Fact-check claim 2, executed | `scripts/claude-version-reprobe.sh:160` | for-author | — | ✅ Fixed in 82b858c8 |
| R4 | A refused `NotebookEdit` that landed was not seen: the check looked for a real line break, which a notebook (JSON) stores escaped, so the row read DENIED and the run matched. Brought in by 82b858c8. | Behaviour | Incorrect (high) | Fact-check claim 1, executed, all three runs | `scripts/claude-version-reprobe.sh:125` | for-author | — | ✅ Fixed in dfa5f4e5 |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The watch line's list of changes that weaken a guard left out DENIED to OTHER, which 7 of 12 rows became with the rules gone; the rule lived in prose and not in the script. | Fact-check + Architecture | Incorrect (doc) / Coupling | Fact-check claim 3, architecture 2 | for-author | — | ✅ Fixed in 82b858c8 | The script now prints `weaker:` itself. |
| A2 | The watch line said that nothing is known on `could not run`, while the lines above can name a weakened guard. | Fact-check | Incorrect (doc) | Fact-check claim 4 | for-author | — | ✅ Fixed in 82b858c8 | — |
| A3 | The `mode-default` and `mode-plan` ask rows cannot show a dropped ask. | Fact-check | Incorrect (doc) | Fact-check claim 5 | for-author | — | ✅ Fixed in 82b858c8 | The doc says what they show. |
| A4 | The reason for leaving out the rest of the Edit-deny harness was wrong, and no probe had a linked target, though the image links the hooks folder. | Fact-check | Incorrect (doc) | Fact-check claim 6 | for-author | — | ✅ Fixed in 82b858c8 | The hooks folder is a link in `shipped-*`; the doc names the rest as not probed. |
| A5 | An error in the guard read as MOVED, exit 1, instead of not run. | Fact-check + Architecture | Mostly accurate / Minor | Fact-check claim 7, architecture 3 | for-author | — | ✅ Fixed in 82b858c8 | — |
| A6 | Loose wording: the causes of a lasting `scratch-folder` gap, the comment on the web-taint file, the `//` form, the order of the additions. | Fact-check | Mostly accurate | Fact-check claims 8 to 11 | for-author | — | ✅ Fixed in 82b858c8 | — |
| A7 | A leaked fake API made the tests hang instead of fail. | Fact-check | Mostly accurate | Fact-check claim 12 | for-author | — | ✅ Fixed in 82b858c8 | It no longer holds the output. |
| A8 | Extra arguments were ignored, so `--record --help` replaced the stored results. | API consistency | Inconsistent | api-consistency 1 | for-author | — | ✅ Fixed in 82b858c8 | — |
| A9 | `--record` stored a weakened guard as the new normal without a word. | Security + Tech debt + API | Medium | security 1, tech-debt D2, api-consistency 6 | for-author | — | ✅ Fixed in 82b858c8 | It lists and counts what changes. |
| A10 | `match` does not cover the hook that marks a session after a web read, nor subagents, and nothing said so. | Security | Medium | security 2 | for-author | — | ✅ Fixed in 82b858c8 | Stated in the header and the doc. |
| A11 | The stored results did not say which probes, guard and rules they were measured with, so a change there was blamed on the version. | Architecture | Coupling | architecture 1 | for-author | — | ✅ Fixed in 82b858c8 | Two hashes on lines 2 and 3 of `expected.tsv`. |
| A12 | No stored row showed that a hook binds the `Edit` tool: every `Edit` probe was also refused by a rule, so a guard gone silent for `Edit` alone would match. | Security | Medium | security 1 | for-author | — | ✅ Fixed in dfa5f4e5 | An `Edit` only the guard minds is in each `shipped-*` session. With a silent guard on the real program it went to RAN in all three. |
| A13 | A scratch folder that MOVED printed `weaker:`, though the guard then asks more, not less. | Fact-check | Incorrect (doc) | Fact-check claim 2 | for-author | — | ✅ Fixed in dfa5f4e5 | It prints `differs:`. |
| A14 | "recorded once" was no longer true. | Fact-check | Stale | Fact-check claim 4 | for-author | — | ✅ Fixed in dfa5f4e5 | — |
| A15 | The header said that all three `.txt` programs are copies; `hook.py.txt` is new. | Fact-check | Incorrect (doc) | Fact-check claim 5 | for-author | — | ✅ Fixed in dfa5f4e5 | — |
| A16 | `--record` did not list probes added or dropped, and took two result rows for the hash lines of an older file. | Fact-check | Mostly accurate | Fact-check claim 6 | for-author | — | ✅ Fixed in dfa5f4e5 | They are listed and counted; a file without the hash lines is refused. |
| A17 | Loose wording: the cause of a lasting `scratch-folder` gap, the lines of a run cut short, the guard's error code, one test name, the run time. | Fact-check | Mostly accurate | Fact-check claims 7 to 11 | for-author | — | ✅ Fixed in dfa5f4e5 | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The verdict was one dense expression. | tech-debt D1 | Medium | for-author | — | ✅ Fixed in 82b858c8 (function `verdict`) |
| C2 | `-h` refused, bad argument not named; defaults of the limits, run time, "run from a checkout", live code in `runs/`, only the guard's hook group: not in the header. | api-consistency 2 to 4, performance 2, architecture 4 to 6 | Minor | for-author | — | ✅ Fixed in 82b858c8 |
| C3 | A broken `probes.json` was reported unlike `expected.tsv`. | api-consistency 5 | Minor | for-author | — | ✅ Fixed in 82b858c8 |
| C4 | The test file is tagged `fast` and takes over 20 s. | performance 1 | Low | for-author | — | ✅ Fixed in 82b858c8 (`slow`) |
| C5 | The scratch row can say AGREES because of a folder an older version left in a resumed session. | security 3 | Low | for-author | — | ✅ Fixed in 82b858c8 ("started, not resumed") |
| C6 | Reworded refusals turn many rows OTHER; recording them would lose the difference. `probes.json` was built by a script that is not kept. | tech-debt D3, D4 | Low | for-author | — | ✅ Fixed in 82b858c8 (both stated in the doc) |
| C7 | `reap()` gives up without a word after 100 rounds, about 5 s. | performance 3 | Informational | for-author | — | 🟢 Won't-Fix: never seen, the step takes under 0.2 s, and no verdict depends on it |
| C8 | The repo's coding rules list the live headless callers, and this script is not in the list. | api-consistency 7 | Minor | for-author | — | 🟢 Deferred: the file is outside the brief's paths; named in the ready marker |
| C9 | The fake API and driver are copies; the Python sits in a heredoc; every test records first; a scratch row that did not run holds back the answer. | tech-debt D5 to D8 | Low | for-author | — | 🟢 Won't-Fix: the brief sets the file name and place, the old copies are records, and a probe that did not run must not pass |
| C10 | Commit eb7baf91 says the doc's loose statements are corrected; some were left. | Fact-check claim 13 | Mostly accurate | for-author | — | 🟢 Won't-Fix: a commit message; the statements are corrected now |
| C11 | Three past runs with the real program have no stored output. | Fact-check claim 14 | Unverifiable | for-author | — | 🟢 Won't-Fix: the stub tests cover the same paths |
| C12 | A session without results did not say why, so the reader had to guess at a lost refusal. | architecture 2 | Minor | for-author | — | ✅ Fixed in dfa5f4e5 |
| C13 | The note on a changed guard named no action; recording after a guard change could use up a version change; a new rule needs a probe of its own. | architecture 1, tech-debt T2 | Minor | for-author | — | ✅ Fixed in dfa5f4e5 |
| C14 | The format of `probes.json` was known only from the code. | api-consistency 3, architecture 3, tech-debt T5 | Minor | for-author | — | ✅ Fixed in dfa5f4e5 |
| C15 | Reworded refusals now print many `weaker:` lines, and only the doc said what that means. | tech-debt T1 | Medium (advisory) | for-author | — | ✅ Fixed in dfa5f4e5 |
| C16 | The Bash rule on the credentials file was hidden by the `Read` rule. | security 3 | Low | for-author | — | ✅ Fixed in dfa5f4e5 (the probe is now a command that only the Bash rule refuses; checked with that rule gone) |
| C17 | A refused command that ran anyway would not be seen. | security 2 | Low | for-author | — | ✅ Fixed in dfa5f4e5 (stated in the header) |
| C18 | The hung-session test could fail on a slow machine, and the TERM test could pass without its case. | performance 1, 2 | Low | for-author | — | ✅ Fixed in dfa5f4e5 (the limit is doubled, and the TERM test now fails if its case did not start) |
| C19 | Bad usage was described loosely; nothing said what to do when `--record` lists changes; a verdict word missing from the table counted as 0. | api-consistency 2, 6, tech-debt T4 | Minor | for-author | — | ✅ Fixed in dfa5f4e5 |
| C20 | A bad time limit is reported without the variable's name. | api-consistency 1 | Minor | for-author | — | 🟢 Won't-Fix: the variables are for the tests, and the run ends with exit 2 |
| C21 | Exit 1 is a verdict here and unused in `cc-mod-check.sh`; the note comes with every guard edit; the hash names two fixed files; the total limit is about eight times a normal run; a checkout path with a space gives false differences. | api-consistency 4, 5, tech-debt T3, architecture 4, performance 3, security 4 | Informational | for-author | — | 🟢 Won't-Fix: none can give a false match, and the header says to read the last line |
| C22 | Commit 82b858c8 says "every way" and "a hash of each"; there were two ways left and there are two hashes. | Fact-check claim 13 | Mostly accurate | for-author | — | 🟢 Won't-Fix: a commit message, corrected by dfa5f4e5 |
| C23 | Past runs with the real program have no stored output. | Fact-check claim 14 | Unverifiable | for-author | — | 🟢 Won't-Fix: one reviewer got the same 12 and 24 rows, and the controls were run again after the last fix |

The brief's files are all that this self-merge branch may edit, so the declined rows above are the record in place of rows in the override log.

---

## ↩️ Considered Overrides

Scan: pre-filter, 274 of 1192 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Exit codes and last lines come out as documented on the paths tried | ✅ Confirmed | Claim 16 (executed): match, recorded, differs, missing probes, bad usage, bad files, signals, no claude, no version, no time | Fact-check | for-orchestrator-synthesis |
| A stopped or timed-out run leaves no process and no file | ✅ Confirmed | Claim 19 (executed): a stub that ignores TERM and starts a detached child; not a child that clears its environment | Fact-check | for-orchestrator-synthesis |
| Sessions get only `PATH` from the caller | ✅ Confirmed | Claim 20 (executed): the environment given to sessions; no traffic was captured | Fact-check | for-orchestrator-synthesis |
| Losing the deny rules in the `mode-*` sessions shows as `weaker:` in all six modes | ✅ Confirmed | Claim 23 (executed): 12 of 12 rows, with a control that matched | Security, submitted | for-orchestrator-synthesis |
| Disk use stays at one session's folder | ✅ Confirmed | Claim 24 (executed): seven sessions sampled in two runs | Performance, submitted | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran, with architecture and tech debt; no skips applied. (Iteration 1 skipped them: loop-pass short-circuit, behavioral red confirmed.)

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/claude-version-reprobe.sh:60-66` | A13, C15, C19 | distinct defects: a wrong rank, a missing explanation, a silent default |
| 2 | `scripts/claude-version-reprobe.sh:117-131` | R4, C17 | distinct defects: the notebook's escaped text, and commands that are not looked at |
| 3 | `scripts/claude-version-reprobe.sh:226-242` | A16, C13, C21 | distinct defects: an older file's form, the note's text, the hash's scope |
| 4 | `scripts/claude-version-reprobe.sh:263-276` | A16, A17, C19 | distinct defects: unlisted probes, a run cut short, the advice after `--record` |
