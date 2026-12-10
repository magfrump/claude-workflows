Commit: d7a87e99
Loop-pass short-circuit: used at 9d40f980
Fact-check runs: 1, 1, 3
# Code Review Rubric

**Scope:** feat/first-open-check, full branch `git diff refs/heads/main...HEAD -- . ':!docs/reviews'`. Pass 3 is the final confirming pass (no `--loop-pass`, k=3 fact-check) at d7a87e99; pass 2 at 6f46d46a (`--loop-pass`); pass 1 at 9d40f980 short-circuited at fact-check. | **Reviewed:** 2026-12-06 | **Status: 🟡 DOES NOT PASS as reviewed** — 0 red; pass 3 opened 9 amber (A12-A20). All are fixed in the pass-3 fix commit after d7a87e99 except A20 (acknowledged with a revisit trigger); the loop's 3-iteration cap is reached, so the pass-3 fixes are not re-reviewed and no `Loop closed at` line is written. Cap decision (dispatch 4, 2026-12-07): **escalate**. The pass-3 fixes landed in e1db5b7c with the named suites passing (421 tests), but the size re-check after them counts 972 changed code lines against main, past the ~800 limit, and this loop cannot split the branch (it may only add commits), so the owner chooses: a waiver with or without one more review pass, or a split. The question is in the handoff marker.

---

## 🔴 Must Fix

No red findings this pass.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Front-matter matcher misses valid YAML spellings of `hooks`/`mcpServers` (escaped key, `? hooks`, alias as key); such a skill is digested, never shown, and acknowledgeable, so its hook runs a string that never passed the command allowlist (`cc-first-open.sh:189-198`) | Security | Medium | security-reviewer #1 + fact-check claims 7, 34 | for-author | — | Fixed (pass-2 fix) | — |
| A2 | Relative hook/helper/statusLine paths are digested against the settings root, but run against the session's current directory, so after a `cd` an undigested file can run (`cc-first-open.sh:56-68`) | Security | Medium | security-reviewer #2 | for-author | — | Fixed (pass-2 fix) | — |
| A3 | Post-walk reads have no time bound: `.mcp.json -> /dev/zero` hangs the launch and `--trust-config` with no reason printed; `FO_TIMEOUT` bounds only the two walks (`cc-first-open.sh:113`, `:235-256`) | Security / Performance | Medium | security-reviewer #3 + performance-reviewer #1 | for-author | — | Fixed (pass-2 fix) | — |
| A4 | `--trust-config` prints "Acknowledged" when the record write failed: `fo_trust` runs as the left side of an or-list, so errexit is off in its body (`cc-first-open.sh:365-370`, `cc-isolated.sh:887`) | Architecture | Coupling | architecture-review #1 | for-author | — | Fixed (pass-2 fix) | — |
| A5 | `cc-isolated --list` prints a shell error and a `*` row when `projects/` holds only `.first-open` records (`cc-isolated.sh:549-560`) | API / Architecture | Inconsistent | api-consistency F1 + architecture-review #2 | for-author | — | Fixed (pass-2 fix) | — |
| A6 | `FO_CLAUDE` defaults to narrowed only inside `fo_launch`; a future path to the exec that skips it would start with settings on (`cc-first-open.sh:321-323`, `cc-isolated.sh:1018`) | Architecture | Coupling | architecture-review #3 | for-author | — | Fixed (pass-2 fix) | — |
| A7 | Header comment says anything unmodelled keeps settings off and is named; `@` imports and missed front-matter spellings do not (`cc-first-open.sh:17-18`); the "no project configuration" sentence and on line ignore `.claude/rules/` and `.claude/CLAUDE.md` (`:15-17`, `:328`) | Documentation | Incorrect (medium) | fact-check claims 5b, 4, 9; security-reviewer #4 | for-author | — | Fixed (pass-2 fix) | — |
| A8 | Guide says both headless calls run in an empty temp dir; `generate-reports.bash` copies its fixture in and relies on `--restricted --safe-mode` (`guides/cc-isolated-usage.md:233-235`, research `:113`) | Documentation | Incorrect (high) | fact-check claim 25b; tech-debt F4 | for-author | — | Fixed (pass-2 fix) | — |
| A9 | Research doc stale after dispatch 3, including the owner's one host check (`printenv CC_PROJECT_SETTINGS` prints `on`) and a deleted test in the suite list (research `:8`, `:35`, `:54`, `:67-69`, `:76-77`, `:88-89`, `:113`) | Documentation | Stale | fact-check claims 13, 14, 17, 18, 22, 24b; tech-debt F3 | for-author | — | Fixed (pass-2 fix) | — |
| A10 | Doc and name drift: guide step-3 order (claim 26), test names (claims 33, 34), "exactly the three tools" comment (claim 36), host-tool prose lists and the guide's Relevant paths line, the host-tool refusal text (api F5) | Documentation | Minor / Stale | fact-check claims 26, 33, 34, 36; api-consistency F5 | for-author | — | Fixed (pass-2 fix) | — |
| A11 | One concept has four names (`--trust-config`, "acknowledge", "Project settings", `.first-open`) | API | Inconsistent | api-consistency F2 | for-author | — | 🟡 Acknowledged | Revisit trigger: rename before the first acknowledgement outside this repo if the owner finds the four names confusing at the host check (research doc §7). |
| A12 | `--list` checks only cc-exit-scan.sh and cc-gitdir.sh, so a changed cc-first-open.sh reads as matching the bless while every launch refuses (`cc-isolated.sh:521-531`) | API / Architecture | Coupling | fact-check claim 1 (k=3, all Incorrect); api F1; architecture #1; tech-debt D1; security #3 | for-author | — | Fixed (pass-3 fix, not re-reviewed) | — |
| A13 | Guide error row names cc-push.sh and cc-verify.sh as launch-refusal causes (`guides/cc-isolated-usage.md:1169`) | Documentation | Incorrect | fact-check claim 1; api F2 | for-author | — | Fixed (pass-3 fix, not re-reviewed) | — |
| A14 | FO_TIMEOUT is checked only between matched files: one `.mcp.json` fans out into thousands of records (about 17 min at the 1 MiB cap) and the named-script hashing after the loop has no deadline and runs after a failure (`cc-first-open.sh:164-179`, `:279`) | Performance / Security | Medium | performance #1, #2; security #1; fact-check claim 2; tech-debt D2 | for-author | — | Fixed (pass-3 fix, not re-reviewed): `fo_due` checks the deadline per record and per named script and stops once FO_ERR is set | — |
| A15 | No single read is size-capped: a 6 GiB skill file stalls launch and `--trust-config` (`cc-first-open.sh:190`, `:263-272`) | Security / Performance | Medium | security #1; performance #3 | for-author | — | Fixed (pass-3 fix, not re-reviewed): FO_MAX_READ (64 MiB) checked before any read | — |
| A16 | The walk prunes every `.git`, so `.claude/skills/.git/SKILL.md` is neither digested nor checked (`cc-first-open.sh:224`) | Security | Medium (Low confidence) | security #2 | for-author | — | Fixed (pass-3 fix, not re-reviewed): `.git` pruned only outside `.claude/` | — |
| A17 | The anchoring reason ("a relative path follows the session's current directory") is printed for absolute paths, URLs and `node -e` (`cc-first-open.sh:113`) | API / Documentation | Minor | fact-check claim 4; api F3; tech-debt D3 | for-author | — | Fixed (pass-3 fix, not re-reviewed): relative words keep it, the rest get the allowlist reason | — |
| A18 | Unreachable "(a linked directory the walk does not enter)" branch (`cc-first-open.sh:260`) | Documentation | Stale | fact-check claim 5; api F4; tech-debt D3 | for-author | — | Fixed (pass-3 fix, not re-reviewed) | — |
| A19 | Doc residue: header "defines functions only" and the FO_TIMEOUT comment; guide "on without asking" says instruction files are listed on a screen and never gated; research doc counts, digest coverage and the pass-1 bullet; test name `:176` and comment `cc-isolated-functions.bats:1589` | Documentation | Stale / Incorrect | fact-check claims 3, 6, 10, 11; architecture #2; tech-debt D4 | for-author | — | Fixed (pass-3 fix, not re-reviewed) | — |
| A20 | Allowlists model Claude Code 2.1.336 while the image installs `latest`, with no re-check trigger (carried C9, raised to Medium) | Tech debt | Medium | tech-debt D5 | for-author | — | 🟡 Acknowledged | Revisit trigger: the dev cycle files a watch that fires when the installed Claude Code version differs from 2.1.336 (this branch may not write `docs/working/watching.md`; named in the handoff marker). |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `FO_*` env knobs break the `CC_` prefix convention | api-consistency F3 | Minor | for-author | — | 🟢 Open |
| C2 | Digest validated late in `fo_trust`; exit 2 without usage text | api-consistency F4 | Minor | for-author | — | 🟢 Open |
| C3 | `.first-open` records not covered by the bless; `projects/` comments do not say so | api-consistency F7 | Informational | for-author | — | 🟢 Open |
| C4 | 2-4 jq processes per settings file; fold the validity check and argv split | performance-reviewer #2 | Low | for-author | — | 🟢 Open |
| C5 | Walk's ten `-path` tests; a single `*/.claude/*` halves walk time | performance-reviewer #3 | Low | for-author | — | 🟢 Open |
| C6 | Depth walk re-walks the checkout; hook scripts hashed once per naming hook | performance-reviewer #4, #5 | Informational | for-author | — | 🟢 Open |
| C7 | Permission-widening keys (`permissions`, `allowed-tools`, `permissionMode`) shown only in the full print | security-reviewer #5 | Informational | for-author | — | 🟢 Open |
| C8 | `${VAR}` refused in MCP command/args but not `url`/`headers` | security-reviewer #6 | Informational | for-author | — | 🟢 Open |
| C9 | Allowlists modelled on Claude Code 2.1.336 while the image installs `latest`; nothing records the version | tech-debt F1 | Medium (advisory) | for-author | — | 🟢 Open |
| C11 | Front-matter matcher is a line regex: CR-only endings, a `--- !!map` opener and a quoted flow key with its colon on the next line are not scanned; whether Claude Code reads these is unverified | fact-check claim 8; security untested list; tech-debt D6 | Low | for-author | — | 🟢 Open |
| C12 | `fo_rec`'s return-code contract must be guarded by every caller; `--trust-config` passes launch-only preconditions; `.first-open` records invisible in `--list`; `/workspace/` hard-coded; FO_* knobs from the environment | architecture #2-#5, #7 | Informational | for-author | — | 🟢 Open |
| C10 | `find` predicates and `case` arms are two lists to keep in sync; jq in bash strings; 371/400 lines; host-tool list in eight places; chmod-000 test cleanup | tech-debt F5-F8, architecture #4-#7, #9 | Low | for-author | — | 🟢 Open |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

Pass 3 (terminal) routed three security endorsement claims (the anchoring rule, the device/FIFO skip, the narrowed-by-default `FO_CLAUDE`). Stage 2.5 was not run on them: the same three behaviours are pinned by executed tests that fail on 6f46d46a (`test/cc-first-open.bats`: the relative-script, device-link and narrowed-on-source tests), and the k=3 fact-check verified them by execution. Listed here as test-backed, not as Stage 2.5 verdicts.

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
| 1 | `cc-first-open.sh:189-198` | FC-7, FC-34, sec-1, debt-F2 | distinct defects: each fragment states the same mechanism and fix completely (A1) |
| 2 | `cc-first-open.sh:111-113`, `:213-263` | sec-3, perf-1 | distinct defects: both state the missing bound; merged as A3 |
| 3 | `cc-first-open.sh:282`, `cc-isolated.sh:549-560` | arch-2, api-F1 | distinct defects: same mechanism stated by both; merged as A5 |
| 4 | `cc-isolated.sh:521-531` | FC-1, api-F1, arch-1, debt-D1, sec-3 | distinct defects: one mechanism stated completely by each; merged as A12 |
| 5 | `cc-first-open.sh:26`, `:245`, `:279` | FC-2, perf-1, perf-2, sec-1, debt-D2 | two defects (time bound A14, size bound A15) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
