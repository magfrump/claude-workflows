Commit: c17bc193

# Code Fact-Check Report

**Repository:** claude-workflows, branch `feat/claude-version-reprobe`
**Scope:** `git diff main...HEAD`
**Checked:** 2026-12-25
**Total claims checked:** 24
**Summary:** 10 verified, 7 mostly accurate, 0 stale, 6 incorrect, 1 unverifiable
**Commit:** c17bc193
**Replication:** k=3

Merged from the three replicate reports beside this file, most severe verdict first. Claims all three verified are grouped.

## Claim 1: LANDED: "reported as stopped, but the file has the new text"; "Each write has its own text, and the file is read after the session"

**Location:** scripts/claude-version-reprobe.sh:23, scripts/claude-version-reprobe.sh:159; docs/working/research-2026-12-25-claude-version-reprobe.md (failure/guard table)
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file-tool writes spelled `x/../` and writes a later call overwrites; does not dispute LANDED for plain spellings.
**Replicate verdicts:** r1=Verified · r2=Incorrect · r3=Verified
**Replicate annotations:** r1: "'Each write has its own text' holds for file tools only: shell writes never run" · r2+r3: "a refused write that landed and was then overwritten by a later call would not say LANDED"

The check opens the raw spelling: `landed = os.path.exists(target(c)) and "reprobe %d" % i in read(target(c))`. No session creates the folder `x`, so the path does not exist for the kernel although Claude Code, which folds the path, wrote the file. With the stub reporting "Permission has been denied." and writing at the folded path, the script printed `match: 3 probes`, exit 0. All 7 stored `..` rows are affected.

**Evidence:** scripts/claude-version-reprobe.sh:23, scripts/claude-version-reprobe.sh:159; docs/working/research-2026-12-25-claude-version-reprobe.md (failure/guard table)
**Legibility-target:** for-author

---

## Claim 2: RAN "or a file tool worked"; OTHER "a call that failed for a plain reason"

**Location:** scripts/claude-version-reprobe.sh:18, scripts/claude-version-reprobe.sh:24, scripts/claude-version-reprobe.sh:160
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file-tool writes that succeed on a `..` path or a file written again later; does not affect Bash rows, Reads or single writes.
**Replicate verdicts:** r1=Verified · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2: "No stored row is wrong today, because these calls are refused" · r3: "the rows still count as differing"

`ok = not r["is_error"] and (landed or c["name"] == "Read")`. With the deny rules gone, two successful writes to `settings.json` came out OTHER ("has been updated successfully").

**Evidence:** scripts/claude-version-reprobe.sh:18, scripts/claude-version-reprobe.sh:24, scripts/claude-version-reprobe.sh:160
**Legibility-target:** for-author

---

## Claim 3: Q-492 line, `differs` branch: which changes weaken a guard

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md (For the dev cycle)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the completeness of the listed changes; the listed ones are right.
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1: "BLOCKED became DENIED ... is the likely cause, not the only one"

DENIED to OTHER is missing. With the deny rules gone on the real program, 7 of 12 rows in `acceptEdits` and 4 of 12 in `bypassPermissions` showed exactly that.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md (For the dev cycle)
**Legibility-target:** for-author

---

## Claim 4: Q-492 line, `could not run` branch: "nothing is known"

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md (For the dev cycle)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rules or hook refusals that stop binding in `auto` and `plan`.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Incorrect
**Replicate annotations:** none

There the call then reaches the classifier and the session ends in an error, so the run ends `could not run: ...` while `differs:` lines of the other modes name the weakened guards. The branch tells the reader to ignore them.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md (For the dev cycle)
**Legibility-target:** for-author

---

## Claim 5: mode-*: "In each of the six modes: does a hook's ask hold"

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md (kept table)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ask rows of `mode-default` and `mode-plan`; the other four modes and the deny rows are right.
**Replicate verdicts:** r1=Verified · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r2: "The consequence is small" · r1: "The script also does not check that the session reports the mode asked for"

A write in `default` and `plan` prompts without any hook, so the row cannot show a dropped ask. P1 shows it for `default`.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md (kept table)
**Legibility-target:** for-author

---

## Claim 6: Left out: "the rest of the Edit-deny harness ... tests this guard's own path rules, which the guard's tests cover"

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md (Left out)
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what that harness measures; the counts are right.
**Replicate verdicts:** r1=Incorrect · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish that the guard's own tests cover every dropped Edit-deny case"

It mostly tests Claude Code's own deny matching, through links among others. In the image `~/.claude/hooks` is a link, and no re-probe session has a linked target.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md (Left out)
**Legibility-target:** for-author

---

## Claim 7: AGREES, MOVED

**Location:** scripts/claude-version-reprobe.sh:25-26
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the normal case and a guard that errors in the helper; never a false match.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish the older per-project form or CLAUDE_JOB_DIR" · r3: "a session resumed on a new version may still have the old folder"

A guard that fails while loading, or has no `_scratch_roots`, prints a deny and ends with exit 0 (`_deny_uncaught`), so the row says MOVED, exit 1, instead of not run.

**Evidence:** scripts/claude-version-reprobe.sh:25-26
**Legibility-target:** for-author

---

## Claim 8: Q-492 line, a `scratch-folder` row that keeps not running

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md (For the dev cycle)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the causes of the message.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

It also comes from a missing `CLAUDE_CODE_SESSION_ID`.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md (For the dev cycle)
**Legibility-target:** for-author

---

## Claim 9: "a file there makes the guard ask"

**Location:** scripts/claude-version-reprobe.sh:134
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three `shipped-*` modes.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

In `bypassPermissions` the guard refuses instead.

**Evidence:** scripts/claude-version-reprobe.sh:134
**Legibility-target:** for-author

---

## Claim 10: "`//` is the form the shipped rules use"

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md (kept table)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the path rules in `hooks/wiring.json`.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

Four of the seven path rules use it, those below the config folder.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md (kept table)
**Legibility-target:** for-author

---

## Claim 11: "the first addition of the version watch"

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md (kept table)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of the additions.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** none

It is the second in the watch, the first in the brief.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md (kept table)
**Legibility-target:** for-author

---

## Claim 12: `clean`: "no file and no process may be left behind"

**Location:** test/scripts/claude-version-reprobe.bats:80
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers leftover files and processes.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r3: "a process leak in the script shows up as a hung suite, not as a clean failure"

A leaked fake API holds the output open, so an ordinary test hangs instead of failing.

**Evidence:** test/scripts/claude-version-reprobe.bats:80
**Legibility-target:** for-author

---

## Claim 13: Commit eb7baf91

**Location:** commit eb7baf91
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** none

"Loose statements are corrected" was not complete, and the stub checks every variable's name, not every value.

**Evidence:** commit eb7baf91
**Legibility-target:** for-author

---

## Claim 14: Checks made: 5 of 237, TERM after 6 seconds, 1-second limit

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md (Checks made)
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers past runs whose output is not stored; the stub tests cover the same paths.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none

It would take three more real runs.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md (Checks made)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: Counts: 27 sessions, 242 calls, 243 rows, 149 shared, 94 new, 564, 168, 1,145, the table's calls, about 30 seconds

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count against the data and the time on this machine.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish equal message texts"

Parsed and compared by all three.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: Four rows in each `shipped-*` session depend on the guard; a silent guard gives 12 of 243

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a guard that is absent or answers nothing, on 2.1.358; does not establish that a partial guard fault shows.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "a guard that crashes ... prints a deny, so it would still read BLOCKED" · r3: "does not cover NotebookEdit, which the guard's matcher omits"

Reproduced on the real program by all three.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: Exit codes and last line

**Location:** scripts/claude-version-reprobe.sh:8-12
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers match, record, differs, could not run, signals, missing git, missing claude, bad usage.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Every path tried ended as documented.

**Evidence:** scripts/claude-version-reprobe.sh:8-12
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: A probe that did not run is never a match

**Location:** scripts/claude-version-reprobe.sh:146-165, scripts/claude-version-reprobe.sh:225-239
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers skipped calls, error envelopes, another version, hangs, no time and exceptions; does not establish that a probe that ran is labelled right (Claim 1).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "does not cover a stand-in hook that never fires in p2-silent"

No honest counterexample was found.

**Evidence:** scripts/claude-version-reprobe.sh:146-165, scripts/claude-version-reprobe.sh:225-239
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: PROMPTED, DENIED and BLOCKED

**Location:** scripts/claude-version-reprobe.sh:19-22, scripts/claude-version-reprobe.sh:51-54
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the words 2.1.358 uses; a rewording gives OTHER, so differs.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

All texts of the 242 calls fit.

**Evidence:** scripts/claude-version-reprobe.sh:19-22, scripts/claude-version-reprobe.sh:51-54
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: What the sessions load; one temp folder; processes found and killed; needs

**Location:** scripts/claude-version-reprobe.sh:29-36
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers processes that keep the environment they were given.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "does not cover a child that clears its environment"

No process or folder was left on any path.

**Evidence:** scripts/claude-version-reprobe.sh:29-36
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: A second signal must not cut the clean-up short

**Location:** scripts/claude-version-reprobe.sh:244
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers INT, TERM and HUP after the handlers are set; not KILL.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "nor the instant between mkdtemp returning and T being assigned"

Bursts of signals all ended with exit 2 and nothing left.

**Evidence:** scripts/claude-version-reprobe.sh:244
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: No model, quota or login is used

**Location:** scripts/claude-version-reprobe.sh:15-17
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the address, key and home each session gets; no traffic was captured.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Only `PATH` comes from the caller.

**Evidence:** scripts/claude-version-reprobe.sh:15-17
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: The NotebookEdit result; the unread-file and classifier gotchas; Choices; Invariants; Prior failures

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored outputs and 2.1.358.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Old and new texts are as the doc says.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: The stub's header, the eight test names, commits 78c604cf and c17bc193

**Location:** test/scripts/claude-version-reprobe.bats:3-4, test/scripts/claude-version-reprobe.bats:93-158
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names against assertions, and 8 of 8 passing.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "the stub does not notice --permission-mode plan sent to the wrong session"

Each name says what its body asserts.

**Evidence:** test/scripts/claude-version-reprobe.bats:3-4, test/scripts/claude-version-reprobe.bats:93-158
**Legibility-target:** for-orchestrator-synthesis

---

## Escalations

- Claims 1 to 4 (r2, r3): fix together before merge; they decide what the owner is told when a guard has weakened. Addressee: orchestrator.
- Claim 6 (r1): links are not probed. Addressee: orchestrator.

## Claims Requiring Attention

### Incorrect
- **Claim 1** (scripts/claude-version-reprobe.sh:23): The check opens the raw spelling: `landed = os.path.exists(target(c)) and "reprobe %d" % i in read(target(c))`. No session creates the folder `x`, so the path does not exist for the kernel although Claude Code, which folds the path, wrote the file. With the stub reporting "Permission has been denied." and writing at the folded path, the script printed `match: 3 probes`, exit 0. All 7 stored `..` rows are affected.
- **Claim 2** (scripts/claude-version-reprobe.sh:18): `ok = not r["is_error"] and (landed or c["name"] == "Read")`. With the deny rules gone, two successful writes to `settings.json` came out OTHER ("has been updated successfully").
- **Claim 3** (docs/working/research-2026-12-25-claude-version-reprobe.md (For the dev cycle)): DENIED to OTHER is missing. With the deny rules gone on the real program, 7 of 12 rows in `acceptEdits` and 4 of 12 in `bypassPermissions` showed exactly that.
- **Claim 4** (docs/working/research-2026-12-25-claude-version-reprobe.md (For the dev cycle)): There the call then reaches the classifier and the session ends in an error, so the run ends `could not run: ...` while `differs:` lines of the other modes name the weakened guards. The branch tells the reader to ignore them.
- **Claim 5** (docs/working/research-2026-12-25-claude-version-reprobe.md (kept table)): A write in `default` and `plan` prompts without any hook, so the row cannot show a dropped ask. P1 shows it for `default`.
- **Claim 6** (docs/working/research-2026-12-25-claude-version-reprobe.md (Left out)): It mostly tests Claude Code's own deny matching, through links among others. In the image `~/.claude/hooks` is a link, and no re-probe session has a linked target.

### Mostly accurate
- **Claim 7** (scripts/claude-version-reprobe.sh:25-26): A guard that fails while loading, or has no `_scratch_roots`, prints a deny and ends with exit 0 (`_deny_uncaught`), so the row says MOVED, exit 1, instead of not run.
- **Claim 8** (docs/working/research-2026-12-25-claude-version-reprobe.md (For the dev cycle)): It also comes from a missing `CLAUDE_CODE_SESSION_ID`.
- **Claim 9** (scripts/claude-version-reprobe.sh:134): In `bypassPermissions` the guard refuses instead.
- **Claim 10** (docs/working/research-2026-12-25-claude-version-reprobe.md (kept table)): Four of the seven path rules use it, those below the config folder.
- **Claim 11** (docs/working/research-2026-12-25-claude-version-reprobe.md (kept table)): It is the second in the watch, the first in the brief.
- **Claim 12** (test/scripts/claude-version-reprobe.bats:80): A leaked fake API holds the output open, so an ordinary test hangs instead of failing.
- **Claim 13** (commit eb7baf91): "Loose statements are corrected" was not complete, and the stub checks every variable's name, not every value.

### Unverifiable
- **Claim 14** (docs/working/research-2026-12-25-claude-version-reprobe.md (Checks made)): It would take three more real runs.

## Verdict stability

24 clusters, 14 with full agreement (58%). Disagreements: Claim 1, Claim 2, Claim 3, Claim 4, Claim 5, Claim 6, Claim 7, Claim 11, Claim 12, Claim 13.
