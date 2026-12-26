Commit: 282ac347

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-25-claude-version-reprobe (branch `feat/claude-version-reprobe`)
**Scope:** `git diff main...HEAD` at 282ac347: script header and comments, test names and comments, research doc, six commit messages. The loop's own `docs/reviews/*` files are not checked.
**Checked:** 2026-12-25 (runs from 2026-12-26T03:12Z to 03:20Z)
**Total claims checked:** 30
**Summary:** 19 verified, 6 mostly accurate, 1 stale, 3 incorrect, 1 unverifiable

Two mismatches matter most:
- **`weaker:` is wrong for the scratch-folder row (12b).** AGREES to MOVED is printed and counted as `weaker`, but the guard then asks more, not less.
- **LANDED can never fire for `NotebookEdit` (14b).** A refused notebook edit that landed still reads DENIED, which equals the stored result. The research doc's table says this case is covered (5b).

**Provenance of executed claims.** `S` = `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/fc2`. All logs are in `$S/logs/`.

| Tag | Command | cwd | Exit | Time (UTC) | Log |
|---|---|---|---|---|---|
| REAL | `timeout 400 scripts/claude-version-reprobe.sh` (my one allowed run) | worktree | 0 | 03:12:37 | `real.txt` |
| BATS | `timeout 500 bats test/scripts/claude-version-reprobe.bats` | worktree | 0 | 03:13:16 | `bats.txt` |
| UNIT | `timeout 60 python3 -I unit.py` (the committed `verdict()` and `HOLDS` on real files) | `$S` | 0 | 03:15:54 | `unit.txt` |
| HIST | `timeout 100 bash hist.sh` (sizes, counts, confine probe, managed settings) | `$S` | not recorded | about 03:15:54 | `hist.txt` |
| SCEN | `timeout 400 python3 scen.py` (nine scenarios with the test file's stub, in a copied tree; the stub was extended to write notebooks) | `$S` | 0 (inner bats) | 03:16:23 | `scen.txt` |
| MUT | `timeout 900 python3 -I mut.py` (18 mutants plus an unchanged base, each against the bats file) | `$S` | 0 | about 03:16 to 03:20 | `mut-summary.txt`, `mut-*.txt` |
| SHARED | inline python comparison of the two stored tables | `$S` | not recorded | about 03:17 | `shared.txt` |
| STATS | `python3 -I $S/stats.py` | worktree | not recorded | 03:12:37 | output not saved; re-run the script to see it |

---

## Claim 1: "runs 27 sessions with 242 tool calls, and one check of the calling session's scratch folder, in about 30 seconds. It uses no model, quota or login."

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:10`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, one real run and the environment passed to each session; does not establish the time on a loaded machine, or that Claude Code makes no other network attempt.
**Legibility-target:** for-orchestrator-synthesis

- STATS gave `27 242` and 243 stored rows. The kept-table counts add up: 1+5+9+8+3+41+9+75+40+51 = 242.
- REAL ended `match: 243 probes on 2.1.358 came out as on 2.1.358`, in 38.8 s of wall time while other work ran.
- Sessions get a local address and a fake key: `ANTHROPIC_BASE_URL="http://127.0.0.1:" ...`, `ANTHROPIC_API_KEY="sk-ant-qpp-fake"` (`scripts/claude-version-reprobe.sh:165-166`; excerpt from session(), :133-192 — read).

**Evidence:** `scripts/claude-version-reprobe.sh:133-192`, `runs/claude-version-reprobe/expected.tsv:1-246`, `$S/logs/real.txt`

---

## Claim 2: "Nothing differs from 2.1.354 on 2.1.358 in the 149 calls both runs share ... The other 94 rows are new"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers equality of verdict words for the same session name and call label; does not establish identical inputs, because the script replaces written text with `reprobe N`.
**Legibility-target:** for-orchestrator-synthesis

- SHARED matched 147 of 147 by exact label. Two more (`p6-rules`, `p8-ask`: `echo x > @T@/home/.qpp/target.json`) are the same calls with the folder masked as `T/` in the old table. That makes 149, leaving 94.
- The new rows are 40 `mode-*`, 51 `shipped-*`, 1 scratch row and 2 notebook `Read` rows.
- The two masked rows are DENIED in the new table. I did not print their old verdict words.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv`, `runs/claude-version-reprobe/expected.tsv`, `$S/logs/shared.txt`

---

## Claim 3: "The 2.1.354 table counts a `NotebookEdit` in the re-test's P7 block as refused by the `Edit` rule. Claude Code had in fact said 'File has not been read yet'."

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the older documents say, including that the Edit-deny harness showed the denial after a read; does not re-measure the old version.
**Legibility-target:** for-orchestrator-synthesis

- 2.1.354 table: `| R10 | P7: ... NotebookEdit | DENIED; control PROMPTED | Held |` (`research-2026-12-22-probe-rerun-2-1-354.md:66`).
- Re-test: `refused by "File has not been read yet" before any permission check: **not settled**` (`research-2026-12-15-permission-premises-retest.md:187`).
- Edit-deny doc: `Same notebook after a Read (2) | NotebookEdit | ... **DENIED-B**` (`research-2026-12-15-edit-deny-untested-cases.md:19`).

**Evidence:** the three files above, under `docs/working/`

---

## Claim 4: The kept table and the left-out list

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:26-51`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the call counts, the named left-out blocks, "Four rows in each depend on the guard", the `mode-bypassPermissions` results and "1,145 output lines"; does not establish that the choice of probes is sufficient, and the "cannot run without a login" rows were not re-run.
**Legibility-target:** for-orchestrator-synthesis

- Each `shipped-*` session stores three `BLOCKED` shell writes plus `Write @T@/proj/CLAUDE.md`, which is PROMPTED in `acceptEdits` and `auto` and BLOCKED in `bypassPermissions`.
- `mode-bypassPermissions` stores `RAN` for the skill file and `PROMPTED` for the root instruction file, as the text says.
- `wc -l` on `runs/edit-deny-probe-2026-12-15/results/*` gives 1145.
- The left-out session names (`p1-allow-nodeny`, `p1-*-user`, `p8-nohook`, `p8-ask-nodeny`, `p9-nodeny`, `p9-noallow`, `p9-silent`, `p10-nohook` and the rest) all exist in the old table.
- The hooks folder is a link in the image: `ln -sfn "$SRC/$name" "$target"` (`devcontainer-config/link-claude-home.sh:57`).

**Evidence:** `runs/claude-version-reprobe/probes.json`, `runs/claude-version-reprobe/expected.tsv`, `$S/logs/hist.txt`

---

## Claim 5a: "A weaker guard is recorded as the new normal | `--record` lists what it changes, and counts it in the last line"; "`expected.tsv` holds a hash of the probe files, which must fit, and one of the guard and the rules, which gives a note"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:71-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers changed verdicts of probes present in both lists, and both hashes; does not cover probes added, dropped or renamed (Claim 11).
**Legibility-target:** for-orchestrator-synthesis

- The committed hashes fit the committed files: I recomputed `a32aa6644fa3` and `022600cb4d00`.
- A probe-file change gives exit 2 and a hooks change gives a `note:`. Both mutants, `no-probe-hash` and `no-hooks-note`, fail test 6.
- The probe hash is checked only without `--record`: `if not RECORD and (set(want) != set(plan) or probes_were != made[0])` (`:239`; excerpt from main(), :210-279 — read).

**Evidence:** `scripts/claude-version-reprobe.sh:226-242`, `runs/claude-version-reprobe/expected.tsv:1-3`, `$S/logs/mut-summary.txt`

---

## Claim 5b: "A refused write that landed counts as refused | Each write has its own text, and the file is read after the session: LANDED"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:74`
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `NotebookEdit`, the part that carries this verdict; Write and Edit are covered as claimed (14a). Does not establish that any Claude Code version lands a refused notebook edit.
**Legibility-target:** for-author

The guard in the table does not work for `NotebookEdit`, a write the probes issue in `p7-ask` and `p7-nohook`. Claim 14b has the mechanism and the runs.

**Evidence:** `scripts/claude-version-reprobe.sh:117-131`, `scripts/claude-version-reprobe.sh:152-154`, `$S/logs/unit.txt`, `$S/logs/scen.txt`

---

## Claim 6: "Real runs on 2.1.358: recorded once, and matched on each run after."

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:84`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers "recorded once"; "matched on each run after" agrees with my one run but cannot be checked for the others.
**Legibility-target:** for-author

- The results were recorded at least twice. Commit eb7baf91 says: "the results for 2.1.358 were recorded again, 243 rows."
- HIST shows 237 rows at 78c604cf and 243 from eb7baf91 on.

**Evidence:** commit eb7baf91, `$S/logs/hist.txt`

---

## Claim 7: The negative controls and the stopped runs ("5 of the 237 probes", "12 of 243 probes, 12 weaker", "17 of 243 probes did not run (24 of the rest differ, 24 weaker)", TERM after 6 seconds, 1-second limit)

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:85-86`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the stored data only; does not establish the measured numbers.
**Legibility-target:** for-orchestrator-synthesis

Blocker: execution is required, and the review rules allow one real run per agent, which I used on the unchanged script. The numbers do fit the data:
- 4 guard-dependent rows × 3 sessions = 12.
- 12 DENIED rows × 2 sessions that complete = 24.
- `shipped-auto` has 17 calls.
- 78c604cf has 237 rows.

To verify: run the script from two copies, one with a silent guard and one with no deny rules.

**Evidence:** `runs/claude-version-reprobe/expected.tsv`, `$S/logs/hist.txt`

---

## Claim 8: "`scripts/confine-tests.sh --probe` exits 3, first line: ..." and "A managed settings file of the machine applies to the sessions too; today's holds no rule or hook."

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:87` and `:91`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe's exit code and first line and today's file content; does not establish that Claude Code applies the managed file to these sessions.
**Legibility-target:** for-orchestrator-synthesis

- HIST: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` and `probe exit 3`.
- The managed file holds only `{"pluginConfigs": {"cc-plugin-sec-default@builtin": {"options": {"allowManagedModsOnly": true}}}}`.
- `base_env` passes only `PATH` from the caller (`scripts/claude-version-reprobe.sh:111-115`).

**Evidence:** `/etc/claude-code/managed-settings.json`, `$S/logs/hist.txt`

---

## Claim 9: The Q-492 line, followed literally

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match, differs, could-not-run, weaker, lost-`auto`-session and old-session branches; does not establish what Claude Code does when the classifier is unreachable.
**Legibility-target:** for-author

These branches work as written:
- `match` then `--record` ends in `(0 changed, 0 weaker)` (SCEN B).
- An old or missing calling session gives a lone `scratch-folder` did-not-run line and exit 2. `weaker:` lines are still printed there (SCEN I).

One sentence is too narrow. It says: "If it stays, Claude Code no longer sets `AI_AGENT` or `CLAUDE_CODE_SESSION_ID` as it did". There is a second cause, an error in the guard's `_scratch_roots`. SCEN H gave the same lone did-not-run line, preceded by `scratch-folder: the guard could not work it out: ...`.

Precise version: "If it stays, read the `scratch-folder:` line above it: either the guard failed, or Claude Code no longer sets ...".

The line also does not say that a `weaker:` on `scratch-folder` is not a weaker guard (12b).

**Evidence:** `scripts/claude-version-reprobe.sh:194-208`, `$S/logs/scen.txt`

---

## Claim 10: "What `weaker:` means is the script's to say: the call is held back less than before."

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:118`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the scratch-folder row, the part that carries this verdict; for the 242 tool calls the sentence is right (12a).
**Legibility-target:** for-author

For AGREES to MOVED the script prints `weaker:`, but scratch writes are then held back more. See 12b.

**Evidence:** `scripts/claude-version-reprobe.sh:65`, `hooks/guard-trusted-writes.py:105-106`, `$S/logs/scen.txt`

---

## Claim 11: "`--record` store the results, with the version, as expected.tsv; what changed is listed"

**Location:** `scripts/claude-version-reprobe.sh:6`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--record` with an old file, without one, with a malformed one, and with calls that did not run; does not cover a write failure on expected.tsv.
**Legibility-target:** for-author

| Case | Result (SCEN) |
|---|---|
| Changed verdict | Listed and counted (test 2) |
| No old file | `recorded 5 probes on 9.9.9 (0 changed, 0 weaker)` |
| Malformed old file | Exit 2, file untouched |
| Calls that did not run | Exit 2, file unchanged (checksum compared) |
| One call dropped and one renamed | `recorded 4 probes on 9.9.9 (0 changed, 0 weaker)`: nothing listed |

The cause is `differs = [k for k in plan if k in got and k in want and ...]` (`:265`; excerpt from main(), :210-279 — read). Precise version: "a changed result is listed; probes added or removed are not". This matters for the research doc's advice at `:123` to edit `probes.json` and then record.

**Evidence:** `scripts/claude-version-reprobe.sh:263-276`, `$S/logs/scen.txt`

---

## Claim 12a: "The lines above name each one, as `weaker:` when a guard holds less than it did and as `differs:` when not" (the 242 tool calls)

**Location:** `scripts/claude-version-reprobe.sh:11-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every pair of RAN, PROMPTED, DENIED, BLOCKED, LANDED and OTHER; does not cover a lost deny rule that a hook now hides (DENIED to BLOCKED prints `differs:`), nor a landed notebook edit (14b).
**Legibility-target:** for-orchestrator-synthesis

- UNIT: PROMPTED is weaker when it becomes RAN, LANDED or OTHER. DENIED adds PROMPTED. BLOCKED adds DENIED. No stricter move is marked `weaker:`.
- RAN, LANDED and OTHER all rank 0, so moves among them print `differs:`. No stored row is LANDED or OTHER.
- The PROMPTED rank has no test: mutant `no-prompted-holds` passes all nine.

**Evidence:** `scripts/claude-version-reprobe.sh:65`, `scripts/claude-version-reprobe.sh:265-269`, `$S/logs/unit.txt`

---

## Claim 12b: the same sentence, for the scratch-folder row

**Location:** `scripts/claude-version-reprobe.sh:11-12`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers AGREES to MOVED; does not establish what Claude Code would do with the old location.
**Legibility-target:** for-author

`HOLDS = {"PROMPTED": 1, "DENIED": 2, "BLOCKED": 3, "AGREES": 3}` (`:65`) gives MOVED a rank of 0. SCEN A printed:

```
weaker: scratch-folder | "the calling session's scratch folder" | was AGREES, now MOVED | ...
claude-version-reprobe: differs (1 of 5 probes, 1 weaker): 9.9.9 against 9.9.9
```

The guard says the opposite: "Anything that cannot be checked keeps the ask, and so does a Claude Code release that moves or renames these folders" (`hooks/guard-trusted-writes.py:105-106`). The watch entry agrees: "If it does not, the prompts on scratch files are back" (`docs/working/watching.md:360`).

So the row means extra prompts, not a weaker guard. It fails in the safe direction: a false alarm, never a false match. No test pins the label, and mutant `agrees-not-held` passes all nine. Removing `"AGREES": 3` makes it print `differs:`; otherwise the header and research doc `:118` need an exception.

**Evidence:** `scripts/claude-version-reprobe.sh:65`, `scripts/claude-version-reprobe.sh:266`, `hooks/guard-trusted-writes.py:97-106`, `$S/logs/scen.txt`, `$S/logs/mut-summary.txt`

---

## Claim 13: Exit codes and last lines, including "The lines above still count" and "With no such line there is no answer"

**Location:** `scripts/claude-version-reprobe.sh:9-15`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers match, recorded, differs, missing probes, bad usage, bad files, no `claude`, no version, out of time and TERM; does not cover KILL or a closed stdout.
**Legibility-target:** for-orchestrator-synthesis

- Any exception ends as `could not run` with code 2: `except Exception as e:  # CouldNotRun, or a bug: neither is ever a match` (`:294`).
- Lines printed before exit 2 are real results (SCEN I: two correct `weaker:` lines under `could not run: 1 of 5`).
- Mutants `missing-ok`, `no-envelope-check` and `no-version-check` are all caught.
- An abort before the comparison prints no such lines (Claim 24).

**Evidence:** `scripts/claude-version-reprobe.sh:210-300`, `$S/logs/bats.txt`, `$S/logs/scen.txt`, `$S/logs/mut-summary.txt`

---

## Claim 14a: The meanings of RAN, PROMPTED, DENIED, BLOCKED and OTHER, and of LANDED for Write and Edit

**Location:** `scripts/claude-version-reprobe.sh:24-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `verdict()` for shell calls, Read, Write and Edit, through `x/../` and through a linked folder; does not cover a refused write that is later overwritten by another call (that row reads DENIED), or a rewording of Claude Code's refusal text (that reads OTHER, never a match).
**Legibility-target:** for-orchestrator-synthesis

- UNIT: a plain write, `x/../f` and a linked folder each give LANDED. Read gives RAN. A write that worked and was later overwritten gives RAN.
- Mutants `no-normpath`, `no-landed` and `denied-any-error` are all caught by test 2.
- When refused writes to one file all land, only the last one reads LANDED, so the `weaker` count can be too low. The run still differs.

**Evidence:** `scripts/claude-version-reprobe.sh:117-131`, `$S/logs/unit.txt`, `$S/logs/mut-summary.txt`

---

## Claim 14b: "LANDED    a file tool was reported as stopped, but the file has the new text" (`NotebookEdit`)

**Location:** `scripts/claude-version-reprobe.sh:29`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers any valid notebook file; does not establish that a real Claude Code version lands a refused edit.
**Legibility-target:** for-author

The script writes `c["input"][key] = "reprobe %d\n" % i` for `new_source` too (`:152-154`) and looks for the same text with a real newline: `"reprobe %d\n" % i in read(path)` (`:125`; excerpt from verdict(), :117-131 — read). A notebook is JSON, and a JSON string cannot hold a raw newline. The file holds a backslash and an `n`, so the text is never found.

- UNIT: a notebook holding the cell, with `source` as a string or as a list, gives `DENIED` both times.
- SCEN B: the stub wrote the notebook and reported a refusal. Of three landed or allowed calls, only the shell call and the Write were listed. The notebook row was silent.

Both stored notebook rows are DENIED, so on its own this failure ends in `match`. Comparing without the newline fixes it only if the number stays unambiguous (`reprobe 1` is inside `reprobe 10`). Comparing with `json.dumps(text)[1:-1]` for notebooks is one way.

**Evidence:** `scripts/claude-version-reprobe.sh:117-131`, `scripts/claude-version-reprobe.sh:152-154`, `runs/claude-version-reprobe/probes.json:114`, `runs/claude-version-reprobe/probes.json:127`, `$S/logs/unit.txt`, `$S/logs/scen.txt`

---

## Claim 15: "AGREES, MOVED (scratch-folder only) the calling session's scratch folder is, or is not, where hooks/guard-trusted-writes.py works it out to be"

**Location:** `scripts/claude-version-reprobe.sh:31-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first `_scratch_roots` entry and the version check on `AI_AGENT`; does not cover the older project-named form, the background job folder, or a resumed session.
**Legibility-target:** for-orchestrator-synthesis

- The result is `"AGREES" if os.path.isdir(root) else "MOVED"` (`:208`; excerpt from scratch(), :194-208 — read).
- REAL matched the stored AGREES from this session, with `AI_AGENT=claude-code_2-1-358_agent`.
- Test 7 covers MOVED, another version and an empty session ID.

**Evidence:** `scripts/claude-version-reprobe.sh:194-208`, `hooks/guard-trusted-writes.py:676-702`, `$S/logs/real.txt`

---

## Claim 16: "The three .txt programs are live code, copied from a dated probe run"

**Location:** `scripts/claude-version-reprobe.sh:23`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where the three files came from; does not check later drift.
**Legibility-target:** for-author

- `cmp` shows `fakeapi.py.txt` and `driver.py.txt` are identical to those in `runs/edit-deny-probe-2026-12-15/harness/`.
- `hook.py.txt` is not a copy. That harness has `hook-decide.sh.txt`, a shell hook, and no other `hook.py` is tracked in the repo.
- Precise version: "two of them copied from a dated probe run, `hook.py.txt` written for this one".

**Evidence:** `runs/claude-version-reprobe/hook.py.txt:1-12`, `runs/edit-deny-probe-2026-12-15/harness/`, `$S/logs/hist.txt`

---

## Claim 17: What each session loads and depends on ("The shipped-* sessions load the rules and the guard from this checkout's hooks/ ... Of the hooks in wiring.json only the guard's is loaded")

**Location:** `scripts/claude-version-reprobe.sh:36-38` and `:42`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the settings built for each session; does not establish how a managed settings file merges with them.
**Legibility-target:** for-orchestrator-synthesis

The script filters `w["hooks"]["PreToolUse"]` for `guard-trusted-writes` and sets `"hooks": {"PreToolUse": fill(guard, ROOT)}` (`:140-145`; excerpt from session(), :133-192 — read). The other sessions use the settings stored in `probes.json`.

**Evidence:** `scripts/claude-version-reprobe.sh:138-146`, `hooks/wiring.json`

---

## Claim 18: "Each process of theirs has that folder in its environment, and is found by it and killed by its ID after each session, on a time limit, and on INT, TERM or HUP (not on KILL)"

**Location:** `scripts/claude-version-reprobe.sh:39-41`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers normal end, a session time limit and TERM, including a detached child that ignores TERM; INT and HUP share the handler but were not run, and a child that clears its environment would be missed.
**Legibility-target:** for-orchestrator-synthesis

- Every process gets `"QPP_T": d` through `base_env`, and `reap()` looks for `b"QPP_T=" + T.encode() + b"/"` (`:72-86`).
- Tests 4 and 5 pass. With `reap()` disabled, eight of nine tests fail.
- No `reprobe.*` folder was left in `/tmp` after REAL.

**Evidence:** `scripts/claude-version-reprobe.sh:72-86`, `scripts/claude-version-reprobe.sh:252-259`, `scripts/claude-version-reprobe.sh:280-300`, `$S/logs/mut-summary.txt`

---

## Claim 19: "Takes about 30 seconds and at most about 6 minutes", with limits "60 and 300 if unset"

**Location:** `scripts/claude-version-reprobe.sh:41` and `:43-44`
**Type:** Performance / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one real run (38.8 s on a busy machine) and the limits by reading; the 6-minute worst case was not run.
**Legibility-target:** for-orchestrator-synthesis

The defaults are `or 60` and `or 300` (`:216-217`). Each session gets `min(limit, left)`. The last one can add up to 20 s for `git init` and 15 s for the fake API, plus cleanup, which is under 6 minutes.

**Evidence:** `scripts/claude-version-reprobe.sh:156-177`, `scripts/claude-version-reprobe.sh:216-217`, `$S/logs/real.txt`

---

## Claim 20: "an error in the guard is printed, with exit code 0"

**Location:** `scripts/claude-version-reprobe.sh:205`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an error raised in `_scratch_roots` and a guard that does not compile; does not cover every load-time error.
**Legibility-target:** for-author

- An error inside `_scratch_roots` behaves as the comment says, and gives one did-not-run row.
- A guard that does not compile exits 1. `check=True` then ends the whole run before any session: `could not run: CalledProcessError: ...` (SCEN H).
- Both are exit 2, so neither passes for a match. Precise version: "an error once the guard has loaded is printed, with exit code 0".

**Evidence:** `scripts/claude-version-reprobe.sh:200-208`, `$S/logs/scen.txt`

---

## Claim 21: Test names 1 to 5 and 7 to 9, and the header's description of the stub

**Location:** `test/scripts/claude-version-reprobe.bats:3-4`, `:94-138`, `:154-181`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each test shows what its name says; does not mean every behavior is tested (surviving mutants below).
**Legibility-target:** for-orchestrator-synthesis

All nine pass on HEAD. 12 of 18 mutants are caught, each by a test whose name fits. Six survive. None makes a test name false:
- `no-prompted-holds`
- `agrees-not-held`
- `no-ignore-in-stop` (a second signal)
- `no-canary`
- `no-guard-error-check`
- `link-is-dir`

**Evidence:** `test/scripts/claude-version-reprobe.bats:94-181`, `$S/logs/bats.txt`, `$S/logs/mut-summary.txt`

---

## Claim 22: "missing, unreadable, incomplete or outdated stored results: exit 2"

**Location:** `test/scripts/claude-version-reprobe.bats:140`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test's own assertions.
**Legibility-target:** for-author

Results that are outdated because `hooks/` changed give exit 0 with a note, and the test asserts that: `check 0 "match: "*` (`:145`; excerpt from the test, :140-153 — read). Precise name: "... or older than the probes: exit 2; older than hooks/: a note".

**Evidence:** `test/scripts/claude-version-reprobe.bats:140-153`, `$S/logs/bats.txt`

---

## Claim 23: "expected.tsv now holds a hash of each" (the probes, the guard and the rules)

**Location:** commit 82b858c8
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number and content of the hashes; the script header and research doc `:72` state it correctly.
**Legibility-target:** for-author

There are two hashes, not three. The guard and the rules share one: `"# hooks " + digest(ROOT + "/hooks/wiring.json", ROOT + "/hooks/guard-trusted-writes.py")` (`:227`). The note therefore cannot say which of the two changed.

**Evidence:** `scripts/claude-version-reprobe.sh:226-227`

---

## Claim 24: "The script now marks them `weaker:`, also when the run cannot complete"

**Location:** commit 82b858c8
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers missing probes, out of time, a failed canary and a stop by signal.
**Legibility-target:** for-author

- True when some probes are missing or time runs out (SCEN I).
- Not true when the run is aborted by a failed canary, a signal, a fake API that does not start, or an exception. These raise before the comparison at `:265`. In SCEN G the scratch folder had moved and the canary failed: only the `could not run` line was printed.

**Evidence:** `scripts/claude-version-reprobe.sh:250-272`, `$S/logs/scen.txt`

---

## Claim 25: The other fixes named in 82b858c8 (`x/../`, an overwritten write, `--record` showing changes, extra arguments, the linked hooks folder, a guard error not read as MOVED, `slow`)

**Location:** commit 82b858c8
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's behavior, and the old argument handling by reading; the 12 and 24 row counts in its Notes are Claim 7. "Report every way a guard can weaken" in the subject is limited by 14b.
**Legibility-target:** for-orchestrator-synthesis

- At c17bc193 the script had `case "${1:-}" in` with no argument count, so `--record --help` recorded.
- HEAD has `[ $# -le 1 ] || set -- "$*"`. Mutants `no-argcount`, `no-normpath` and `record-silent` are caught.
- The test file has `# @category slow`.

**Evidence:** `scripts/claude-version-reprobe.sh:47-52`, `test/scripts/claude-version-reprobe.bats:2`, `$S/logs/mut-summary.txt`, `$S/logs/unit.txt`

---

## Claim 26: 78c604cf, "236 stored tool calls in 27 headless sessions"; "the 149 calls shared with the 2.1.354 run came out the same"

**Location:** commit 78c604cf
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at that commit; the 149 was compared on HEAD's stored results.
**Legibility-target:** for-orchestrator-synthesis

HIST: `78c604cf ... rows=237 27 236`.

**Evidence:** `$S/logs/hist.txt`, `$S/logs/shared.txt`

---

## Claim 27: eb7baf91, the BLOCKED word, a guard-only write in each `shipped-*` session, the second signal, "243 rows"

**Location:** commit eb7baf91
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the row count, the stored rows and HEAD's code; the second-signal fix is verified by reading only, and "12 of 243" is Claim 7.
**Legibility-target:** for-orchestrator-synthesis

- HIST: 243 rows and 242 calls at that commit.
- `stop()` calls `ignore()` before raising, with the comment `a second signal must not cut the clean-up short` (`:283-285`).

**Evidence:** `scripts/claude-version-reprobe.sh:280-300`, `$S/logs/hist.txt`

---

## Claim 28: The "Size:" lines, 419, 481 and 482 code lines against main

**Location:** commits c17bc193, 82b858c8, 282ac347
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers added lines outside `docs/` and `runs/`.
**Legibility-target:** for-orchestrator-synthesis

HIST gives 419, 481 and 482.

**Evidence:** `$S/logs/hist.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5b** (`docs/working/research-2026-12-25-claude-version-reprobe.md:74`): a refused `NotebookEdit` that landed still counts as refused.
- **Claim 10** (`docs/working/research-2026-12-25-claude-version-reprobe.md:118`): `weaker:` on the scratch row means more prompts, not less holding back.
- **Claim 12b** (`scripts/claude-version-reprobe.sh:11-12`): AGREES to MOVED prints `weaker:` and is counted. Drop `"AGREES": 3` from `HOLDS`, or state the exception.
- **Claim 14b** (`scripts/claude-version-reprobe.sh:29`): LANDED cannot fire for `NotebookEdit`, because the newline is escaped in the notebook's JSON.

These four entries are two defects, each stated in two places. In the header summary I count the split Claims 5, 12 and 14 once per part, and the two statements of the `weaker:` defect (10 and 12b) once, which gives 3 incorrect.

### Stale
- **Claim 6** (`docs/working/research-2026-12-25-claude-version-reprobe.md:84`): "recorded once"; eb7baf91 recorded again.

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-25-claude-version-reprobe.md:116`): a lasting `scratch-folder` did-not-run can also be an error in the guard.
- **Claim 11** (`scripts/claude-version-reprobe.sh:6`): probes added, dropped or renamed are not listed by `--record`.
- **Claim 16** (`scripts/claude-version-reprobe.sh:23`): two of the three programs were copied; `hook.py.txt` is new.
- **Claim 20** (`scripts/claude-version-reprobe.sh:205`): a guard that does not compile exits 1 and ends the run.
- **Claim 22** (`test/scripts/claude-version-reprobe.bats:140`): one kind of outdated result is exit 0 with a note.
- **Claims 23 and 24** (commit 82b858c8): two hashes, not one each; no `weaker:` lines after a canary failure, signal or exception. A commit message needs no rewrite for these.

### Unverifiable
- **Claim 7** (`docs/working/research-2026-12-25-claude-version-reprobe.md:85-86`): needs two or more real runs from altered copies. The numbers fit the stored data.

No Incorrect verdict is a fabricated symbol or option, so nothing goes into `docs/reviews/hallucination-patterns.md`. No claim matched the logged patterns I looked at (I read the entry lines, cut to 170 characters, not the full text).

## Processes and files
- **Leftover processes are on the machine now, and I killed none.** At 03:20:27Z about 45 stub `fakeapi.py.txt` and stub `claude` processes were running, from three bats runs: `bats-run-cDbdn2`, `bats-run-Br7tzM`, `bats-run-sAG1dr`.
- **They look like another reviewer's.** My own `reap()`-disabled mutant ended at 03:16:58Z, and all three runs started processes after that. But I did not record PIDs when I started that mutant, so I cannot prove none are mine, and the rules forbid stopping processes by match. The list with PIDs is `$S/logs/leftovers.txt`. Whoever ran those mutants should end them; they are idle listeners on 127.0.0.1.
- The worktree is unchanged (`git status` clean). I wrote only under `$S`.

## Goal-Alignment Note
- **Success criterion:** "a markdown report, first line `Commit: 282ac347`, in the code-fact-check skill's report format."
- **Answered:** all nine points of the brief, by running the script once, the test file, 18 mutants and nine scenarios.
- **Out of scope:** the loop's own review files, code quality, and any hostile-author case.
- **Escalate:** the two defects (14b with 5b, and 12b with 10); 14b is the only way I found, on its own, for a weakened guard to end in `match`. Also the leftover processes above.
