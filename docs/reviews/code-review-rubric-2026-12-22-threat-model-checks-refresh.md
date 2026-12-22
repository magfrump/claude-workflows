Commit: 25985b34
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `main...HEAD` (research/threat-model-checks-refresh) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — three passes (the cap), no red; every amber row fixed but A35, acknowledged: the last fixes had no full review pass

Pass 1 (09132088, a loop pass) ran one fact-check (28 claims, 22 Verified), the security critic and the API-consistency critic. "Doc" is `docs/working/research-2026-12-22-threat-model-checks-refresh.md`; line numbers are those at the pass that found the row. The agents returned their reports as messages; this rubric holds their findings.

Pass 2 (2e3b14f8, full scope, without `--loop-pass`) ran three fact-checks (28 to 31 claims each; none Incorrect or Stale), then the same two critics: security 3 Medium, 3 Low, 1 Informational; API consistency 4 Minor, 4 Informational. Rows A14 to A25 and C7 to C13 are from it. While its fixes were made, a wider search found A25, which no reviewer had: a cycle record that reached main during the pass, which the doc's own command missed.

Pass 3 (25985b34, full scope, without `--loop-pass`) ran three fact-checks (34 to 40 claims each; one or two Incorrect, document only) and the two critics: security 5 Medium, 2 Low, 1 Informational; API consistency 3 Minor, 3 Informational. Rows A26 to A35 and C14 to C17 are from it. The critics' routed endorsement claims were already verified by the same pass's fact-checks, so no extra check ran. One claim stays unverified: that a push by URL is never in the reflog count, since testing it needs a push.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Doc:3 leaves the November doc's §5 script line and closing note in force; both repeat the wrong "bound changed" claim. It also does not say that R2's trigger changes | Accuracy + consistency | Incorrect (doc only) / Inconsistent | Fact-check 1, API 2 | for-author | — | 🟡 Fixed | Both named as replaced; a new script line given |
| A2 | Doc:183 says the guard refuses `2>&1`; it does not | Accuracy | Incorrect (doc only) | Fact-check 25a | for-author | — | 🟡 Fixed | Example dropped |
| A3 | Doc:28 "the one real change" overlooks in-place edits to the deny rules and the guard | Accuracy | Mostly accurate | Fact-check 4b | for-author | — | 🟡 Fixed | Reworded, with two commits |
| A4 | Doc:28 the listed searches do not give the two sandbox commits, and one returns two | Accuracy | Mostly accurate | Fact-check 5 | for-author | — | 🟡 Fixed | Command added; "take the older" |
| A5 | Doc:82 "never for a Bash write" is too strong | Accuracy | Mostly accurate | Fact-check 12b | for-author | — | 🟡 Fixed | Reworded |
| A6 | Doc:160 plan line 109 also names F21 | Accuracy | Mostly accurate | Fact-check 23 | for-author | — | 🟡 Fixed | Added |
| A7 | Doc:91 prints a token held in a `url.<address>.insteadOf` key name | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | Masked with `sed`; tried on a planted fake |
| A8 | Doc:86-98 reads good when the token is in the remote URL | Security | Medium | Security 2 | for-author | — | 🟡 Fixed | A count that prints no URL; tried on a planted fake. SSH agent and askpass variables added |
| A9 | Doc:100-107 drops the November doc's warning that a push by URL leaves no trace | Security | Medium | Security 3 | for-author | — | 🟡 Fixed | Limits line restored and widened |
| A10 | Doc:86-98 "the container holds nothing" is shown for one session, though `GH_TOKEN` is a launch option | Security | Medium | Security 4 | for-author | — | 🟡 Fixed | Bound limited to the session; a question for the owner added |
| A11 | Doc:39 shows neither the hook's matcher nor whether its script exists | Security | Medium | Security 5 | for-author | — | 🟡 Fixed | Matcher printed, `ls -l` added |
| A12 | Doc:127 contradicts the R8 row's trigger, which stays in force | Consistency | Inconsistent | API 1 | for-author | — | 🟡 Fixed | C8 now says how the two relate |
| A13 | Doc:60 cites Q-483 as the approval; the open entry is Q-487 | Consistency | Inconsistent | API 3 | for-author | — | 🟡 Fixed | Q-487 named, and what the warning does |
| A14 | Doc:3 does not name the November doc's §6 clause that calls the auto-approve hook R2's bound | Accuracy | Mostly accurate | Fact-check M1 (3/3) | for-author | — | 🟡 Fixed | Named as replaced |
| A15 | Doc:30 "the only mechanism added or removed" is too strong | Accuracy | Mostly accurate | Fact-check M2 (3/3) | for-author | — | 🟡 Fixed | Limited to the bound; the other changes named |
| A16 | Doc:46 gives one of row 88's two revisit conditions | Accuracy | Mostly accurate | Fact-check M3 (2/3) | for-author | — | 🟡 Fixed | Both given |
| A17 | Doc:87 leaves out the config audit hook and the wider trigger of the guard hook | Accuracy | Mostly accurate | Fact-check M4 (1/3) | for-author | — | 🟡 Fixed | Both added |
| A18 | Doc:116 a deleted branch's trace stays until a prune; a branch pushed by URL shows after a fetch | Accuracy | Mostly accurate | Fact-check M5 (2/3) | for-author | — | 🟡 Fixed | Limits line rewritten |
| A19 | Doc:117 a fetch line in the reflog does not prove that nothing was pushed from here | Accuracy | Mostly accurate | Fact-check M6 (1/3) | for-author | — | 🟡 Fixed | Reworded |
| A20 | Doc:117 other commits of this container also lack the session trailer | Accuracy | Mostly accurate | Fact-check M7 (1/3) | for-author | — | 🟡 Fixed | Author name and time zone used instead |
| A21 | Doc:201 the guard hook's trigger is wider than a policy file's name | Accuracy | Mostly accurate | Fact-check M8 (1/3) | for-author | — | 🟡 Fixed | Reworded |
| A22 | C2.1 reads good with every hook switched off, and shows only the state since the last container start | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | A line for `disableAllHooks`, `allow` and `defaultMode`; all 8 rules named as the target; limit added |
| A23 | C3's push count reaches back only as far as the reflog, about four weeks today | Security | Medium | Security 2 | for-author | — | 🟡 Fixed | Command for the oldest entry, and the limit |
| A24 | R2's replacement text shows agent-editable settings as a bound equal to the container | Security | Medium | Security 3 | for-author | — | 🟡 Fixed | Qualified in the R2 section, the F21 line, the R2 row and the script line |
| A25 | C8's command misses the 2026-12-21 finding, whose `4b.` line is worded differently; "none since the last walkthrough" is no longer true | Accuracy | Incorrect (doc only) | Orchestrator | for-author | — | 🟡 Fixed | Wider pattern; table row and counts added |
| A26 | The guard hook refuses C2.5's block when it is run whole, though the doc says each block runs by itself | Accuracy | Incorrect (doc only) | Fact-check N1 (3/3) | for-author | — | 🟡 Fixed | Block split; every block fed to the installed hook, none refused, and a control was |
| A27 | C8's second command misses checks written "Drift check:", so its "not checked" rule can be wrong | Accuracy | Incorrect (doc only) | Fact-check N2 (r1; Mostly accurate in r2, r3) | for-author | — | 🟡 Fixed | New command; it lists all eight checks of the table. The rule now asks for a read by hand |
| A28 | R8's trigger change is not under "For the dev cycle", and the pointer text leaves it out | Consistency | Mostly accurate / Minor | Fact-check N3 (2/3), API 2 | for-author | — | 🟡 Fixed | R8 row added there; pointer names it |
| A29 | C2.1 shows the state now, not since the last start; the invariant on printed contents is too wide; one clause on the guard hook | Accuracy | Mostly accurate | Fact-check N4, N5, N6 (1/3 each) | for-author | — | 🟡 Fixed | Each reworded |
| A30 | C2.5's plugin check misses `ttrpg-prep`, a synced plugin that sessions load | Security | Medium | Security F1 | for-author | — | 🟡 Fixed | Command and result added; the owner is asked about it |
| A31 | C2.1 calls permissions good without the project settings (20 `allow` rules) or `autoMode` | Security | Medium | Security F2 | for-author | — | 🟡 Fixed | All three files read, counts recorded |
| A32 | C2.3's filter is silent on most git keys that run a command | Security | Medium | Security F3 | for-author | — | 🟡 Fixed | Whole name list printed, masked, and recorded |
| A33 | "The container is the real limit" leaves out what the container keeps open | Security | Medium | Security F4 | for-author | — | 🟡 Fixed | Added to the R2 section, the F21 line, the R2 row and the script line |
| A34 | C2.5 leaves out MCP servers, replaced links and shell startup files | Security | Medium | Security F5 | for-author | — | 🟡 Fixed | Three commands added, each run |
| A35 | The fixes for A26 to A34 and C14 to C16 came after the third and last pass, so no full review pass has read them | Process | Unreviewed | Orchestrator | for-author | — | 🟡 Acknowledged | Prose and read-only commands. Checked by script: every command block was run as printed and fed to the guard hook. Revisit trigger: the first walkthrough on or after 2027-02-20 (watch Q-351), which runs every command here |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "No output" checks do not say that an error means "not checked" | Security 6 | Low | for-author | — | 🟢 Fixed |
| C2 | Untracked files git does not ignore are outside C2.4; per-worktree config is outside C2.3 | Security 7 | Informational | for-author | — | 🟢 Fixed for the first; the second needs a planted setting, out of scope under constraint S1 (`docs/constraints.md`: gates guard against honest slips, not a hostile author) |
| C3 | "Outside the sandbox" label brings back the word the doc corrects | API 4 | Minor | for-author | — | 🟢 Fixed |
| C4 | C8's start date breaks the "last walkthrough" rule | API 5 | Minor | for-author | — | 🟢 Fixed |
| C5 | S-numbers, steps 4 and 4b, Q-103 and Q-457 not glossed | API 6 | Minor | for-author | — | 🟢 Fixed |
| C6 | Two wordings of R2's bound, one unmarked | API 7 | Informational | for-author | — | 🟢 Fixed |
| C7 | C2.3 misses settings kept for one worktree; its output has no mask; `git ls-files` would run a planted `core.fsmonitor` | Security 4, 7 | Low | for-author | — | 🟢 Fixed |
| C8 | R2's trigger is wider than what C2 looks at (agents, commands, rules, plugins) | Security 5 | Low | for-author | — | 🟢 Fixed |
| C9 | C8's "checks still run" has no command | Security 6 | Low | for-author | — | 🟢 Fixed |
| C10 | The November doc's entry template still sends the owner to the replaced checks | API 1 | Minor | for-author | — | 🟢 Fixed |
| C11 | R8's trigger conflicts with the new C8 | API 2 | Minor | for-author | — | 🟢 Fixed |
| C12 | C3 points to the C3 it replaces for the host checks; Files read misses cited files | API 3, 4 | Minor | for-author | — | 🟢 Fixed |
| C13 | "The hooks" is wider than the two that refuse; script timing; literal date; layout | API 5 to 8 | Informational | for-author | — | 🟢 Timing noted; the brief asked for "the hooks"; the last two need no change |
| C14 | R2's trigger is narrower than the new C2 | Security F6, API 1 | Low / Minor | for-author | — | 🟢 Fixed |
| C15 | `git status` has no result or "good"; less common credential variables | Security F7, F8 | Low / Informational | for-author | — | 🟢 Fixed; the config keys of F8 are covered by C2.3's full list |
| C16 | No pointer in the November doc; its template's `Time:` line | API 3, 4 | Minor / Informational | for-author | — | 🟢 Asked for under "For the dev cycle"; editing that doc is out of scope |
| C17 | No `[observed]` tag; C3's parts are not numbered | API 5, 6 | Informational | for-author | — | 🟢 No change: both optional |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Fact-check claim | Evidence |
|---|---|---|
| The R2 history: six commits, their dates and order; the bound did not change after 2026-10-17 | fact-check r1, r2, r3 (executed) | `docs/decisions/log.md:76` "in cc-isolated the sandbox was never there" |
| 8 checks with a finding, 11 findings, 9 merges; no finding missed, by three separate searches | fact-check r1, r2, r3 (executed) | `docs/working/cycles/cycle-2026-12-21.md:133` "Drift check on it: two findings" |
| The F21 replacement changed only the "outside git" sentence of line 148 (the last fix changed that same sentence again) | fact-check r1, r2, r3 (executed), API critic | `docs/working/plan-build-loop-handoff.md:148` "Brief or plan text injection, with no human read of briefs (D10)" |
| The masks hide a planted fake token; the remote-URL count includes `pushurl` | fact-check r1, r2, r3 (executed), security critic | `git config` run on a scratch repo; a token with a raw `@` or `/`, or in a URL's path, is not covered |
| `GH_TOKEN` is a launch option | fact-check r1, r2, r3 (static) | `devcontainer-config/devcontainer.json:131` `"GH_TOKEN": "${localEnv:GH_TOKEN}"` |
| Both hook scripts of C2.1 are root-owned and read-only, reached through `~/.claude/hooks` | fact-check r1, r2, r3 (executed), security critic | `ls -l`: `-r-xr-xr-x 1 root root` |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Prose only: one research document, no logic, query or dependency change | `git diff --stat` shows only `docs/working/research-2026-12-22-threat-model-checks-refresh.md` |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | doc:3, 165 | Fact-check 1, API 2 | same finding from two sources (A1) |
| 2 | doc:86-98 | Security 1, 2, 4; fact-check 13 | distinct defects: each names its own mechanism and fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
