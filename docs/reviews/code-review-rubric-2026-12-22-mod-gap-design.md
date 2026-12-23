Commit: 78a05213
Loop-pass short-circuit: used at 20ce8c04
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** research/mod-gap-design, full branch | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 (20ce8c04) stopped after the fact-check on one behavioural red. Pass 2 (f5788ccc) ran three fact-check replicates and four critics: security, performance, API consistency and tech debt. Its findings were fixed in 4182747b. Pass 3 (78a05213), the full confirming pass, ran the same seven agents. Its findings were fixed in 82d130b7. That was the third and last iteration, so **82d130b7 itself has not been reviewed by a further pass**; its check cases and the refused-code probe were run by the loop. Fact-check numbers in rows R1 to C9 are those of the pass that found them; pass 3's report is the one on disk.

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The check sketch reports "refused both planted mods" (exit 0) when the session stalls or dies after its liveness hook and before the mods load; its header promises exit 3 | Correctness | Incorrect (high) | Fact-check claim 21b, executed | `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:8,30-34` | for-author | — | ✅ Fixed in 32b16c8d: "refused" also needs the session's result object; four stall and crash cases added |
| R2 | The check still reads a missing marker as "refused": if the mods load but their write call fails, launch mode exits 0 | Correctness, security | Incorrect (high) | Fact-check 19 (3 of 3), Security 1, Tech debt 1; executed | `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:37-42` | for-author | — | ✅ Fixed in 4182747b: "refused" needs Claude Code's own "left out" log line for every mod; renamed-call and renamed-line cases added |
| R3 | The check reads only the last verdict line per mod, so "admitted" then "left out", with no marker, exits 0 | Correctness, security | Incorrect (high) | Pass 3 fact-check 23 (3 of 3 saw it, one as Incorrect), Security 2; executed with a stub | `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:69` | for-author | — | ✅ Fixed in 82d130b7: every line counts; both orders added as cases |

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The 564 verdicts ran under the both-ids file, not the long-id file the doc picks | Accuracy | Mostly accurate | Fact-check 3 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A2 | The launcher's second probe runs only when the first fails | Accuracy | Mostly accurate | Fact-check 8 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A3 | "About 1.3 seconds" rested on one run | Accuracy | Mostly accurate | Fact-check 18 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A4 | The list of files the Q-487 branch changes was partial | Accuracy | Mostly accurate | Fact-check 25 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A5 | "Hooks run in every phase with the option" left out the `--safe-mode` phase | Accuracy | Mostly accurate | Fact-check 26 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A6 | The re-run steps did not say where the tracer binary goes or that the order matters | Accuracy | Mostly accurate | Fact-check 28 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A7 | The tracer's header claims every path call; it redirects open, stat, access and readlink calls | Accuracy | Mostly accurate | Fact-check 29 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A8 | A label in `mod-check-cases.sh` named a "hangs up" case that did not run | Accuracy | Mostly accurate | Fact-check 30 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A9 | The design did not answer the last probe doc's warning that older releases may ignore the long id | Design | Unrouted-Escalation | Fact-check 4 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A10 | The doc says the root-owned question is unobserved, but the owner has run the Q-474 host paste (the host check of the managed file) | Accuracy | Incorrect (medium) | Fact-check 34 | for-author | — | ✅ Fixed in 4182747b | — |
| A11 | "Would have shipped inert" ignores the check planned with the short-id file | Accuracy | Mostly accurate | Fact-check 3 | for-author | — | ✅ Fixed in 4182747b | — |
| A12 | Hooks called the user's were in a `--settings` file; the user's and project's own settings files were not probed | Accuracy | Mostly accurate | Fact-check 7, 11, 14 | for-author | — | ✅ Fixed in 4182747b | — |
| A13 | The `--managed-settings` flag is itself a managed source, and the `env` block was tried with an empty directory only | Accuracy | Mostly accurate | Fact-check 8 | for-author | — | ✅ Fixed in 4182747b | — |
| A14 | Only one of three quoted timings is stored | Accuracy | Mostly accurate | Fact-check 13 | for-author | — | ✅ Fixed in 4182747b | — |
| A15 | "No matches found" should be "no relevant matches" | Accuracy | Mostly accurate | Fact-check 15 | for-author | — | ✅ Fixed in 4182747b | — |
| A16 | The mods load tens of milliseconds after the hook, not a second | Accuracy | Mostly accurate | Fact-check 21 | for-author | — | ✅ Fixed in 4182747b | — |
| A17 | A stalled check costs over a minute per probe, up to 6.5 minutes in all, with nothing on screen | Performance | Medium | Performance 2, Fact-check 27 | for-author | — | ✅ Fixed in 4182747b | — |
| A18 | The launch check also uses the real path | Accuracy | Mostly accurate | Fact-check 32 | for-author | — | ✅ Fixed in 4182747b | — |
| A19 | No re-run steps for the deny results or the 564 verdicts; script headers copied from another script | Accuracy | Mostly accurate | Fact-check 35-37 | for-author | — | ✅ Fixed in 4182747b | — |
| A20 | The plan does not say whether the new check belongs in `GATE_CODE`, as constraint H1 (a gate runs from a copy no session can edit) may ask | Security | Medium | Security 2, API 5, Tech debt 5, Fact-check escalation | for-author | — | ✅ Fixed in 4182747b | — |
| A21 | A mod refusal inside `probe_boundary` re-runs the firewall script, which cannot help and can interrupt another session | Performance | Medium | Performance 1 | for-author | — | ✅ Fixed in 4182747b | — |
| A22 | A mistyped flag silently runs the other mode and can exit 0 | API | Inconsistent | API 1 | for-author | — | ✅ Fixed in 4182747b | — |
| A23 | Exit 1 means "a mod loaded" but the launcher will also see 1 for ordinary errors | API | Inconsistent | API 2 | for-author | — | ✅ Fixed in 4182747b | — |
| A24 | Unit 2 leaves out the pass line, the guides' lists of seven checks and the stub's permissive default arm | API | Inconsistent | API 3, Tech debt 3 | for-author | — | ✅ Fixed in 4182747b | — |
| A25 | The recovery steps skip `install.sh`, treat two different failures as one, name no known-good version and never end | Correctness | Incorrect (high) | Pass 3 fact-check 21, Tech debt D1 | for-author | — | ✅ Fixed in 82d130b7 | — |
| A26 | Candidate 3 is ticked on a constraint whose stated test it fails; two "measured" labels are partly read or inferred | Accuracy | Incorrect (high) | Pass 3 fact-check 10, 12, 14-16 | for-author | — | ✅ Fixed in 82d130b7 | — |
| A27 | `confine-tests.sh` is named as a launch gate and is a test runner | Accuracy | Incorrect (high) | Pass 3 fact-check 19 | for-author | — | ✅ Fixed in 82d130b7 | — |
| A28 | The re-run order is not needed | Accuracy | Incorrect (high), low impact | Pass 3 fact-check 36 | for-author | — | ✅ Fixed in 82d130b7 | — |
| A29 | Whether a refused mod's code runs was called untested; its `register()` does run | Accuracy | Mostly accurate | Pass 3 fact-check 11, Security escalation | for-author | — | ✅ Fixed in 82d130b7 | — |
| A30 | The check covers a logged-out session with flags off, and the watch item would close on that alone | Security | Medium | Security 1 | for-author | — | ✅ Fixed in 82d130b7 | — |
| A31 | Moving the receipt needs two call sites, breaks one existing test, and makes several descriptions stale | API | Inconsistent | API F2, Tech debt D2, Pass 3 fact-check 25 | for-author | — | ✅ Fixed in 82d130b7 | — |
| A32 | Exit 1 meant "a mod loaded" and 3 "cannot tell", the reverse of the launcher's own codes | API | Inconsistent | API F1 | for-author | — | ✅ Fixed in 82d130b7 | — |
| A33 | Smaller wording: timings mix traced runs, launches print no success line, a missing script's meaning, the malformed-file exception, the header of `managed-file-2.sh`, the size of the log-line fix | Accuracy | Mostly accurate | Pass 3 fact-check 13, 17, 32, 37-39, 41 | for-author | — | ✅ Fixed in 82d130b7 | — |

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The first draft and the LD_PRELOAD attempt are not stored, so those two history notes cannot be checked | Fact-check 31 | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix: history notes, no result rests on them |
| C2 | The check planted mods on two of five load paths | Security 3 | Low | for-author | — | ✅ Fixed in 4182747b: four paths |
| C3 | Feature flags were off in every probe | Security 4 | Low | for-author | — | ✅ Fixed in 4182747b: listed as not tried |
| C4 | The refusal named two remedies without saying where they go; the install line's cache-buster was a one-off | API 4, Tech debt 2 | Minor | for-author | — | ✅ Fixed in 4182747b |
| C5 | The earlier probe doc still advises the short id | Tech debt 4 | Advisory | for-author | — | Deferred to the dev cycle's record step, named in the doc: the floor refuses edits to another unit's doc |
| C6 | The mod-probe harness is copied from run to run | Tech debt 6 | Advisory | for-author | — | Deferred: tied to the roadmap idea of a scripted version re-probe |
| C7 | The control rests on a vendor plugin id | Tech debt 7 | Advisory | for-author | — | Acknowledged: the check is behavioural for this reason |
| C8 | The launch-time estimate is unmeasured through `devcontainer exec`; both build steps re-run per project | Performance 4, 5 | Informational | for-orchestrator-synthesis | — | Acknowledged: the script prints its elapsed time |
| C9 | Whether a failed step stops the build, and the layer cache, need a real image build | Fact-check 24 | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: standard Docker behaviour |
| C10 | The message said "LOADED" when the probe mods were only invalid | Security 3 | Low | for-author | — | ✅ Fixed in 82d130b7: needs a marker |
| C11 | Ctrl-C did not stop a stalled check | Performance 1 | Low | for-author | — | ✅ Fixed in 82d130b7: `timeout --foreground` |
| C12 | Unit 2 hid the time each check takes | Performance 2 | Low | for-author | — | ✅ Fixed in 82d130b7: the script's line is passed on |
| C13 | A refresh also re-runs the Lean layer | Performance 3 | Informational | for-author | — | ✅ Fixed in 82d130b7: stated |
| C14 | `LOADED` as an undeclared contract; no control-character filter; no closing line; usage line, place of use and an unread JSON flag | API F3-F6 | Minor | for-author | — | ✅ Fixed in 82d130b7 |
| C15 | The count of checks is written by hand in three places; edited script copies were not checked for change | Tech debt D3, D5 | Advisory | for-author | — | ✅ Fixed in 82d130b7 |
| C16 | The check script is outside both edit gates | Tech debt D4 | Advisory | for-orchestrator-synthesis | — | Deferred: named in the doc for the dev cycle, after the Q-487 branch (the git exec-state check) merges |
| C17 | `claude` and the helpers resolve through a node-writable `PATH` | Security 4 | Informational | for-orchestrator-synthesis | — | Won't-Fix: out of scope under constraint S1 (honest slips, not a hostile loop) |

## ↩️ Considered Overrides

No prior overrides matched this diff.

## ✅ Confirmed Good

Each was verified by the confirming pass, by execution where noted.

- The long-id file keeps mods out; the short id and the top-level key do not (all three replicates, executed).
- The results table and the list of attempts to undo the file (one replicate re-ran all of it).
- The self-merge floor refuses none of the planned paths (two replicates ran the rules).
- The threat table matches the ten families of the earlier doc; the constraint and failure-pattern references hold.

## ⚠️ Unverified Findings

All findings' evidence resolved.

## ⏭️ Skipped Core Critics

None in passes 2 and 3. Pass 1 skipped security, performance and API consistency (short-circuit on its behavioural red).

## 🧩 Composition check

R2 joined three sources and A20 four; each was fixed once, as one finding. In pass 3, R3, A25 and A31 each joined findings from two or three sources.
