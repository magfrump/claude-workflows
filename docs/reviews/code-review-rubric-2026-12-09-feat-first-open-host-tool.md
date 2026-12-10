Commit: 3b73e745
Loop-pass short-circuit: used at ce4da075
Fact-check runs: 1, 3, 1, 3, 3, 3
# Code Review Rubric

**Scope:** feat/first-open-host-tool, full branch `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (pass 1, `--loop-pass`, at 90b2e60d; the docs/reviews files the branch copies from feat/first-open-check were context only). Pass 1 covers the earlier branch's never-re-read A12-A19 fixes. Pass 2 was run as the final confirming pass (no `--loop-pass`, fact-check k=3, all five critics, full branch at d5079cdb); it found two reds, so it does not close the loop. | **Reviewed:** 2026-12-09 | **Status: 🔴 DOES NOT PASS as reviewed** — pass 1: R1; pass 2: R2, R3; all fixed in fix commits; pass 3 (`--loop-pass`, d5079cdb..ce4da075, k=1) found four Incorrect claims in the new text, one behavioural (the non-ASCII refusal reached worktree files), and short-circuited; fixed in the pass-3 fix; pass 4 (no `--loop-pass`, k=3, all five critics, full branch at bee9faa8) found no red but four ambers that needed a change (A13-A16), fixed in the pass-4 fix; pass 5 (no `--loop-pass`, k=3, all five critics, full branch at 1fd5b8e8) found no red but ambers that needed a change (A17, A18), fixed in the pass-5 fix; pass 6 (no `--loop-pass`, full branch at 3b73e745) ran Stage 1 only (fact-check k=3): no red, ambers A19 and A20 open. Cap decision: escalate. The branch had used its three review-fix iterations at pass 4 (`workflows/review-fix-loop.md`, "Hard cap"), passes 5 and 6 ran with no written decision, and this was noticed after pass 6's fact-check was dispatched; no critic was dispatched after that, and no fix follows until the owner answers.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The walk matched configuration names case-sensitively: a checkout holding only `.MCP.json` (or `.claude/Settings.json`, `.Claude/skills/...`) read as "no configuration" and settings went on, while a case-insensitive filesystem (macOS, a Windows directory under WSL) would load it unread | Security | High (Medium confidence) | security-reviewer #1 | `devcontainer-config/cc-first-open.sh:233-239`, `:316` | for-author | — | Fixed (pass-1 fix): the walk matches those names in any case; a variant is unacknowledgeable and counts as configuration, and the fall-through arm now counts too |
| R2 | Spellings that fold to a configuration name only under Unicode case folding (`.mcp.jſon`, `.claude/ſkills/`, `.claude/ſettings.json`: U+017F) are not walked, so the launch said "on (no settings file...)" with a stdio MCP server or hook in the checkout | Security | High (Low confidence: no folding filesystem here) | security-reviewer final #1 | `devcontainer-config/cc-first-open.sh:229-235` | for-author | — | Fixed (pass-2 fix): the walk takes `.mcp.j*on` and any non-ASCII path under `.claude/`; the generic arm refuses a non-ASCII path (narrowed by the pass-3 fix to the segment after a `.claude/`, then by the pass-4 fix tested on the lowercase path and joined by a `.mcp.j…on` refusal: A14) |
| R3 | R1 was incomplete: a case variant of a directory below an exact `.claude/` (`.claude/Workflows/x.js`, `.claude/Skills/...`) or a `.MCP.json` below a `.claude/` was counted, digested and acknowledgeable; a `Workflows` script was not listed as one | Security / Fact-check | Incorrect (behavioural); Medium; Coupling; Inconsistent | fact-check claims 26 (r1, r3), 10 (r2); security-reviewer final #2; architecture final #1; api-consistency final F1; tech-debt final D1 | `devcontainer-config/cc-first-open.sh:265-271` | for-author | 2026-12-07 C10 (two lists): re-raised with new evidence | Fixed (pass-2 fix): the generic arm refuses a path whose lowercase form holds a gated segment its own spelling lacks; links and nested worktrees under `.claude/` stay acknowledgeable (the owner's checkout scans as before: 34 counted, none refused). Pass 3 found the non-ASCII part refused files inside a worktree under `.claude/` (fact-check p3 claims 8b, 12); narrowed in the pass-3 fix to the segment right after a `.claude/`. The residual is a class (only the leftmost lowercase match is tested). A worktree holding a `.devcontainer` directory is refused, an older behaviour (C15). |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A reviewed interpreter's first argument needed no slash: `.mcp.json` `node inspect tools/x.js` digested a root file `inspect` while node's debugger loaded the undigested `tools/x.js` (`cc-first-open.sh:83`) | Security | Medium (Low confidence) | security-reviewer #2 | for-author | — | Fixed (pass-1 fix): the interpreter's argument must be a path with a slash | — |
| A2 | Per-match loops over an instruction file's `@` imports, `.gitattributes` and `.gitmodules` had no deadline and no cap: one 16 MiB AGENTS.md took 106 s and 425 MB with FO_TIMEOUT=2, silently (`cc-first-open.sh:275-282`) | Performance | High | performance-reviewer #1 | for-author | — | Fixed (pass-1 fix): at most FO_SHOW matches per file, each cut to 500 bytes | — |
| A3 | Research doc says `cc-isolated.sh` is +16 / -5 at facc8648; it is +19 / -8 (`research-2026-12-04-first-open-check-build.md:65`, `:167`) | Documentation | Stale | fact-check claim 15 | for-author | — | Fixed (pass-1 fix) | — |
| A4 | Tool comments overstate or understate: what turns settings off (links, non-regular files), FO_MAX_READ "any other file", FO_TIMEOUT covering the screen, which `$CLAUDE_PROJECT_DIR` spellings are modelled (`cc-first-open.sh:16-18`, `:27-29`, `:93`; research `:133`) | Documentation | Mostly Accurate | fact-check claims 3, 5, 6, 7, 16; api-consistency F1 (comment half); performance #3 | for-author | — | Fixed (pass-1 fix) | — |
| A5 | Present-tense caller comments (`fo_launch` "called by the launch action", `FO_CLAUDE` "read by cc-isolated.sh", `fo_trust` "the launcher calls this") are true only once wired, and §9's list for the second unit never reverted the "NOT YET WIRED" header (`cc-first-open.sh:344`, `:347`, `:392`; research §9) | Documentation / Architecture | Mostly Accurate; Minor | fact-check claim 13; architecture #1 | for-author | — | 🟡 Acknowledged; §9 bullet added (pass-1 fix) | Revisit trigger: the second unit's wiring; §9 now lists replacing the header and re-checking these comments. Override-log row 2026-12-09. |
| A6 | The "anchor it at $CLAUDE_PROJECT_DIR" reason was printed for `npx some-tool`, `uvx tool`, `echo hi`, where anchoring cannot help (`cc-first-open.sh:115-118`) | API / Documentation | Mostly Accurate; Minor | fact-check claim 17; api-consistency F4 | for-author | — | Fixed (pass-1 fix): only a relative path, or an interpreter's unanchored script, gets it | — |
| A8 | A1's slash rule refuses `.mcp.json` `node server.js` with a false reason ("not an in-checkout file"), and decision 3 of the 12-04 research doc still says relative MCP paths stay acknowledgeable | API / Architecture | Inconsistent; Informational | api-consistency final F2; architecture final #3; fact-check claims 13 (r2), 18 (r1), 19 (r3) | for-author | — | Fixed (pass-2 fix): the reason names the slash rule (both allowlist reasons); decision 3 corrected | — |
| A9 | Every link below any `.claude/` is a configuration record: a `.claude/worktrees/<name>/` with installed `node_modules` makes the check slow (1000 links, 14 s), past FO_MAX_FILES permanently off, or unacknowledgeable (pnpm directory links) | Performance | Medium | performance-reviewer final #1 | for-orchestrator-synthesis | — | 🟡 Deferred | Revisit trigger: the second unit's wiring, or the first report of such a worktree; fails closed meanwhile, and the owner's checkout has no such links. Override-log row 2026-12-09. |
| A10 | Doc and comment corrections: "six ambers" (seven); §9 "`--trust-config` cases" (none exist); the 12-04 brief path moved to `closed/`; the pre-mortem paragraph ignores another branch's file; the header's settings-off list; `"${CLAUDE_PROJECT_DIR}"` quoted and braced together; the printed "on" line omits links | Documentation | Incorrect (doc-only); Stale; Mostly Accurate; Minor | fact-check final claims 3, 8, 15, 18, 23, 25 (r1-r3); api-consistency final F3; tech-debt final D4, D6 | for-author | — | Fixed (pass-2 fix; the header list and the quoted-and-braced comment completed in the pass-3 fix) | — |
| A11 | R1's fall-through `FO_NCONF` increment had no test: a mutant without it passed 25/25 | Testing | Mostly Accurate | fact-check claims 27 (r3), 28/31 (r1); tech-debt final D3 | for-author | — | Fixed (pass-2 fix): a lone `.MCP.json` case; the mutant now fails | — |
| A12 | Commit 90b2e60d says the 24 cases are "otherwise unchanged", omitting the device-link case's `bash -c` | Documentation | Mostly Accurate | fact-check claim 29 (r3) | for-author | — | 🟡 Accepted-immutable | The commit is below this loop's fixes and the branch may only add commits; the research doc was corrected under A7. Override-log row 2026-12-09. |
| A13 | The header said settings are on only when no file under `.claude/` but its rules and CLAUDE.md exists; the walk takes only settings files, skills, agents, commands, workflows, links and non-ASCII names there (`.claude/hooks/x.sh` alone leaves settings on). The 12-09 doc's pass-3 paragraph and commit bee9faa8 repeat it | Documentation | Incorrect (comment/doc) | fact-check pass 4 r1 claims 3b, 29, 32; r2 4a, 24; r3 2a; security pass 4 #2; tech-debt pass 4 D2 | for-author | — | Fixed (pass-4 fix): the enumerated list; the doc says so below its pass-3 paragraph; bee9faa8's message is history | — |
| A14 | Pass 3's narrowing reopened part of R2: `.claude/w/.Claude/ſettings.json` and `.claude/w/.mcp.jſon` were counted and digested but not refused, modelled or shown | Security / Architecture | Medium; Coupling | security pass 4 #1; architecture pass 4 #1 | for-author | — | Fixed (pass-4 fix): the non-ASCII test reads the lowercase path, and a `.mcp.j…on` reaching the generic arm is refused; two fixtures, both acknowledgeable at bee9faa8 | — |
| A15 | Every non-ASCII-named file inside a worktree under `.claude/` is walked and counted (1000 files, 6.7 s; over 5000, permanently off; each edit churns the digest) | Performance / Architecture | Medium; Minor | performance pass 4 #1; architecture pass 4 #2 | for-orchestrator-synthesis | — | 🟡 Deferred | Revisit trigger: the second unit's wiring, with A9 and C15 (one missing idea of a nested checkout); listed in §9 of the 12-04 doc. Fails closed. Override-log row 2026-12-09. |
| A16 | The anchoring advice went to an already-anchored interpreter script (`node inspect "$CLAUDE_PROJECT_DIR"/x.js`, `bash +x ...`), where following it cannot help | API / Documentation | Minor; Mostly Accurate | api-consistency pass 4 F3; fact-check pass 4 r2 claim 9, r3 claim 10 | for-author | — | Fixed (pass-4 fix) for the anchored shape; `node inspect x.js` unanchored still gets it (override-log row 2026-12-09) | — |
| A17 | The pass-4 pin `local LC_ALL=C` is not exported: the walk's `find` (case folding, `[! -~]`), `grep`, `awk` and `jq` follow the host's locale unless the caller exported `LC_ALL`; the comment, C19, the doc and commit 1fd5b8e8 said otherwise. A dotless-i locale might miss `.claude/SKILLS/` (inferred); a UTF-8 walk is about twice as slow | Fact-check / Security / Performance / Architecture | Incorrect (comment/doc); Medium; Medium; Coupling | fact-check pass 5 r2 claims 11b, 19, 26, 29, r3 claims 12b, 24; security pass 5 #1; performance pass 5 #1; architecture pass 5 #1; api-consistency pass 5 F1; tech-debt pass 5 F1 | for-author | — | Fixed (pass-5 fix): `local -x LC_ALL=C`; the doc records it; 1fd5b8e8's message is history | — |
| A18 | The header's settings-on list disagreed with the arms again (`.claude/AGENTS.md`, `.claude/CLAUDE.local.md` counted but not listed; `.claude/rules/café.md` not counted), and "instruction files ... listed, not gated" was false for those names under `.claude/` | Documentation / API | Mostly Accurate; Minor | fact-check pass 5 r1 claims 4, 5, r2 claim 3, r3 claim 4; api-consistency pass 5 F2; architecture pass 5 #2; tech-debt pass 5 F2 | for-author | — | Fixed (pass-5 fix): the header names the walk and arms as the list; the instruction clause names the exception. Counting `.claude/AGENTS.md` without listing it stays (fails closed): override-log row 2026-12-09 | — |
| A19 | The pass-5 header clause "instruction files (unless linked, or under .claude outside its rules) ... are listed, not gated" also covers `.claude/CLAUDE.md`, which shares the rules arm (`:264`) and is listed but not counted; `.claude/AGENTS.md` is counted. A18's "names the exception" and the 12-09 doc's pass-5 bullet repeat it. Also "settings are on when fo_scan counts nothing" omits "and the check completes" | Documentation | Incorrect (comment-only, r2; Mostly accurate r1, r3) | fact-check pass 6 r2 claim on `:19`; r1 claims on `:14-17`, `:19`; r3 claims 6a, 30 | for-author | — | 🟡 Open (cap decision: escalate) | Comment-only; the code keeps settings off in each case the clause misdescribes except `.claude/CLAUDE.md`, which is listed as an instruction file. Fix wording: "other than its rules and its CLAUDE.md". Revisit trigger: the owner's answer to the escalation, or the second unit, which replaces this header (A5). |
| A20 | The header says `@` imports that may leave the checkout are listed; only root-style CLAUDE.md, CLAUDE.local.md and AGENTS.md are searched, so `@~/x.md` in `.claude/CLAUDE.md` or `@/etc/x.md` in `.claude/rules/r.md` is not listed (12-04 doc §2 `:59` says the same) | Documentation / Security (listing, not gating) | Mostly accurate (single-replicate detection, r3 claim 6b) | fact-check pass 6 r3 claim 6b | for-author | — | 🟡 Open (cap decision: escalate) | Instruction imports are advisory (listed, never gated), so settings state is unaffected. Fix: narrow the comment, or search the rules arm too. Revisit trigger: the owner's answer to the escalation, or the second unit. |
| A21 | Commit 3b73e745's Notes say "find here is bfs"; in bash and bats `find` is GNU findutils 4.9.0, so the suite already ran the GNU walk (understates coverage) | Documentation | Incorrect (immutable commit message) | fact-check pass 6 r1 | for-author | — | 🟡 Accepted-immutable | The branch only adds commits; this rubric row is the record. |
| A7 | "The 24 cases are otherwise as at facc8648" omits the device-link case's `bash -c`; "all 24 failed with `fo_launch: command not found`" was 23 (research `:161`; 12-09 doc `:13`, `:19`) | Documentation | Mostly Accurate | fact-check claims 19, 23 | for-author | — | Fixed (pass-1 fix) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | An overrun in the last file, record or named script was never reported: the check passed as complete | performance-reviewer #2 | Low | for-author | — | Fixed (pass-1 fix): a final `fo_due` |
| C2 | `fo_screen`'s full print runs after the deadline (about 40% of scan time at 200 settings files) | performance-reviewer #3; fact-check claim 6 | Informational | for-author | — | Fixed (pass-1 fix): the FO_TIMEOUT comment says so; no code change |
| C3 | A settings file is hashed (up to 64 MiB) before the 1 MiB check rejects it | performance-reviewer #4 | Informational | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C4 | `FO_MAX_BYTES` / `FO_MAX_READ` names do not follow `cc-exit-scan.sh`'s `<PREFIX>_MAX_<SCOPE>_BYTES` | api-consistency F1 | Minor | for-author | — | Won't-Fix for the rename (override-log 2026-12-09); comment fixed under A4 |
| C5 | Nothing marks which `fo_*` functions the launcher may call | api-consistency F2 | Minor | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C6 | The check reports through globals and always returns 0, unlike the sibling checks' return codes | api-consistency F3 | Informational | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C7 | Until the second unit lands, the commit gate's patterns do not match the tool | architecture #2 | Informational | for-orchestrator-synthesis | — | Won't-Fix (override-log 2026-12-09) |
| C8 | The screen does not name every digested file (skills without a shell line; entries past FO_SHOW) | security-reviewer #3 | Informational | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C9 | The tool is inert on main until the second unit (D1); `--setting-sources user` appears five times (D4) | tech-debt-triage D1, D4 | Low | for-orchestrator-synthesis | — | Won't-Fix (override-log 2026-12-09) |
| C10 | No line headroom under the ~400-line cap; the unit sits at the ~800-line review limit | tech-debt-triage D2 | Medium (advisory) | for-orchestrator-synthesis | — | Won't-Fix (override-log 2026-12-09): the fixes were fitted (tool 397 lines since the pass-2 fix, unit 800) |
| C12 | `fo_screen WS PID` comment; the function takes WS only | api-consistency final F4 | Minor | for-author | — | Fixed (pass-2 fix) |
| C13 | Instruction names are matched in exact case while configuration names are matched in any case; `.claude/Rules/r.md` is not listed | api-consistency final F5; tech-debt final D2 | Informational; Low | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C14 | One long `@` token in a 63 MiB instruction file keeps grep busy past FO_TIMEOUT | performance-reviewer final #2 | Low | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C15 | Advisory names (`AGENTS.md`, `.gitattributes`, `.devcontainer`) inside a worktree under `.claude/` are counted as configuration by the earlier generic arm, and a `.devcontainer` directory there is refused as not a regular file | architecture final #2 | Minor | for-orchestrator-synthesis | — | Won't-Fix (override-log 2026-12-09) |
| C16 | A marketplace sourced from a directory inside the checkout is listed as "fetched from outside" | security-reviewer final #3 | Informational | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C17 | Two refusal texts for one condition (`.MCP.json` at the fall-through arm read "another case of a configuration name?") | api-consistency pass 4 F1 | Minor | for-author | — | Fixed (pass-4 fix): one lead, "another case or spelling of a configuration name"; the generic arm adds the non-ASCII clause, so two texts remain (pass 5 corrected "one text") |
| C18 | Refusal rows laid out three ways (jq shape refusals put the file after the reason, `hooks.Stop` vs `hook Stop`) | api-consistency pass 4 F2 | Minor | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C19 | §9 omitted the deferred items (tech-debt D1); the walk's byte ranges and `${p,,}` followed the host's locale (D5, and the security critic's Turkish-locale candidate) | tech-debt pass 4 D1, D5 | Medium (advisory); Low | for-orchestrator-synthesis | — | Fixed (pass-4 fix): §9 bullet; `fo_scan` pinned `LC_ALL=C`, but not exported until the pass-5 fix (A17) |
| C20 | One refusal message for three rules; packed lines; the extglob's super-linear cost on pathological paths | tech-debt pass 4 D3, D4; performance pass 4 #2 | Low; Informational | for-orchestrator-synthesis | — | Won't-Fix (override-log 2026-12-09); revisit with the second unit's freed lines |
| C21 | The printed "on" line names fewer kinds than the header; `python3 run.py "$CLAUDE_PROJECT_DIR"/x` gets the allowlist reason; `fo_cmd`'s own idea of an interpreter's script position; test 12 is load-sensitive | api-consistency pass 5 F3, F5; architecture pass 5 #3; performance pass 5 #2; fact-check pass 5 r2 | Informational; Low | for-author | — | Won't-Fix (override-log 2026-12-09) |
| C22 | No test pins the export of the locale (plain `local` passes all 25 cases); fo_rec's comment names three fields, the record has four (`:184`); FO_ENV_OK padding makes an empty key count as listed (fails safe); a dangling link at an advisory name is not counted; A17's "halves"/"about twice" is 1.6-1.7x measured | fact-check pass 6 r1, r2, r3 | Low; Mostly accurate | for-author | — | Open (cap decision: escalate) |
| C11 | Test scaffolding the second unit must remove fails nothing if missed | tech-debt-triage D5 | Low | for-orchestrator-synthesis | — | Deferred: §9's last bullets list it; the handoff marker asks the cycle to copy them into the unit-2 brief (override-log 2026-12-09) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/first-open-check` / 2026-12-07 | A11: four names for one concept | 🟡 → Acknowledged | Renaming touches launcher, record and guide at once | Inherited — not re-flagged. |
| `feat/first-open-check` / 2026-12-07 | A20 / C9: allowlists model Claude Code 2.1.336 | 🟡 → Acknowledged | Version watch is the dev cycle's | Inherited — not re-flagged. |
| `feat/first-open-check` / 2026-12-07 | C1-C8, C10-C12 (FO_ prefix, digest order, records not blessed, jq processes, walk tests, re-walk, permission keys, `${VAR}` in url, front-matter line regex, contract notes, two lists) | 🟢 → Won't-Fix | As recorded | Inherited — not re-flagged; performance #4 and api-consistency F1 cite new evidence (rows C3, C4 here). |

---

## ✅ Confirmed Good

Not collected on a `--loop-pass`. Pass 2 found reds, so its endorsements were not verified (Stage 2.5 runs on the pass that closes the loop).

---

## ⚠️ Unverified Findings

All findings' evidence resolved. R1's last step (that Claude Code opens a case variant on a case-insensitive filesystem) is inferred, not run; the fix fails closed either way.

---

## ⏭️ Skipped Core Critics

Pass 6: no critic was dispatched (security, performance, api-consistency, architecture, tech-debt-triage): the cap decision (escalate) was recorded after Stage 1, and the review-fix loop allows no further re-review until the owner answers. Passes 1-5: all core critics ran; no skips applied. Contextual: architecture-review (new module) and tech-debt-triage (>500 lines) ran; test-strategy, dependency-upgrade and ui-visual-review were not triggered.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `cc-first-open.sh:115-118` | FC-17, api-F4 | distinct defects: both state the same mechanism and fix completely (A6) |
| 2 | `cc-first-open.sh:28-29`, `:339` | FC-6, perf-3 | distinct defects: same mechanism stated by both (A4, C2) |
| 3 | `cc-first-open.sh:252-295` | perf-1, perf-2, FC-5 | distinct defects: unbounded per-match work (A2) and the unreported final overrun (C1) |
| 4 | `cc-first-open.sh:344-392`, research §9 | FC-13, arch-1 | distinct defects: stale tense (A5) and a missing to-do line (A5), one row |
| 5 (pass 2) | `cc-first-open.sh:265-271` | FC-26, sec-2, arch-1, api-F1, debt-D1 | one defect (R3); every source named the same mechanism, and the critics' shared caution (links, nested worktrees) set the fix's shape |
| 7 (pass 4) | `cc-first-open.sh:266-268` | sec-1, arch-1 | one defect (A14) |
| 8 (pass 4) | `cc-first-open.sh:14-16` | FC r1-3, sec-2, debt-D2 | one defect (A13) |
| 9 (pass 5) | `cc-first-open.sh:226` | FC r2, r3, sec-1, perf-1, arch-1, api-F1, debt-F1 | one defect (A17) |
| 6 (pass 2) | `cc-first-open.sh:229-235` | sec-1, perf-1 | distinct defects: names the walk misses (R2) and links it takes too broadly (A9) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
