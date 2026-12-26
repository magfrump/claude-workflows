Commit: 282ac347

# Code Fact-Check Report

**Repository:** claude-workflows, branch `feat/claude-version-reprobe`
**Scope:** `git diff main...HEAD`
**Checked:** 2026-12-25
**Total claims checked:** 22
**Summary:** 9 verified, 8 mostly accurate, 1 stale, 3 incorrect, 1 unverifiable
**Commit:** 282ac347
**Replication:** k=3

Merged from the three replicate reports beside this file, most severe verdict first. Claims all three verified are grouped.

## Claim 1: LANDED "a file tool was reported as stopped, but the file has the new text", for `NotebookEdit`; "the file is read after the session: LANDED"

**Location:** scripts/claude-version-reprobe.sh:29, scripts/claude-version-reprobe.sh:125; docs/working/research-2026-12-25-claude-version-reprobe.md:74
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a notebook that holds the new text while the tool reports a refusal (rows `p7-ask`, `p7-nohook`); does not establish that any Claude Code version behaves so.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2: "take care that `reprobe 1` does not match `reprobe 10`" · r3: "No test covers a notebook"

`if os.path.isfile(path) and "reprobe %d\n" % i in read(path):` looks for a real line break. A notebook is JSON, which stores it as `\` and `n`, so the text is never found and the row reads DENIED, as stored: `match`. Commit 82b858c8 added the line break; the check at c17bc193 did see this case. No test covers a notebook.

**Evidence:** scripts/claude-version-reprobe.sh:29, scripts/claude-version-reprobe.sh:125; docs/working/research-2026-12-25-claude-version-reprobe.md:74
**Legibility-target:** for-author

---

## Claim 2: `weaker:` "when a guard holds less than it did", for the scratch-folder row; "the call is held back less than before"

**Location:** scripts/claude-version-reprobe.sh:11-12, scripts/claude-version-reprobe.sh:65; docs/working/research-2026-12-25-claude-version-reprobe.md:118
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers AGREES to MOVED; the 242 tool calls are Claim 3.
**Replicate verdicts:** r1=Verified · r2=Incorrect · r3=Verified
**Replicate annotations:** r2: "No test pins the label"

`HOLDS` gives AGREES 3 and MOVED 0, so the row prints `weaker:`. The guard says the opposite: "Anything that cannot be checked keeps the ask, and so does a Claude Code release that moves or renames these folders" (`hooks/guard-trusted-writes.py:105-106`). A false alarm, never a false match.

**Evidence:** scripts/claude-version-reprobe.sh:11-12, scripts/claude-version-reprobe.sh:65; docs/working/research-2026-12-25-claude-version-reprobe.md:118
**Legibility-target:** for-author

---

## Claim 3: `weaker:` and `differs:` for the 242 tool calls

**Location:** scripts/claude-version-reprobe.sh:11-12, scripts/claude-version-reprobe.sh:65
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every pair of verdicts; does not establish that a verdict word is right (Claim 1).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "DENIED to BLOCKED is `differs:`, although a rule may have stopped answering while a hook still does" · r2: "The PROMPTED rank has no test"

All pairs tried by all three.

**Evidence:** scripts/claude-version-reprobe.sh:11-12, scripts/claude-version-reprobe.sh:65
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "Real runs on 2.1.358: recorded once, and matched on each run after"

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md:84
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers "recorded once".
**Replicate verdicts:** r1=Stale · r2=Stale · r3=—
**Replicate annotations:** none

eb7baf91 says the results were recorded again; 82b858c8 added the hash lines.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md:84
**Legibility-target:** for-author

---

## Claim 5: "The three .txt programs are live code, copied from a dated probe run"

**Location:** scripts/claude-version-reprobe.sh:23
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the files came from; all three are live code.
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

`hook.py.txt` was written for this script; the other two are identical copies.

**Evidence:** scripts/claude-version-reprobe.sh:23
**Legibility-target:** for-author

---

## Claim 6: `--record`: "what changed is listed"; the doc's guard against recording a weaker one

**Location:** scripts/claude-version-reprobe.sh:6, scripts/claude-version-reprobe.sh:265; docs/working/research-2026-12-25-claude-version-reprobe.md:71
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers changed verdicts of calls in both lists; not calls added, dropped or renamed.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r3: "An old file without the two hash lines is accepted by `--record`, and its first two rows are taken for the hash lines"

Only shared keys are compared, so a dropped guard row is recorded as `(0 changed, 0 weaker)`.

**Evidence:** scripts/claude-version-reprobe.sh:6, scripts/claude-version-reprobe.sh:265; docs/working/research-2026-12-25-claude-version-reprobe.md:71
**Legibility-target:** for-author

---

## Claim 7: Q-492 line: the cause of a `scratch-folder` row that stays missing

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md:116
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every branch of the line followed literally; only this cause is imprecise.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r3: "nor the case where found `weaker:` lines are not printed"

It can also be an error in the guard, which the script prints.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md:116
**Legibility-target:** for-author

---

## Claim 8: "The lines above still count"; commit 82b858c8: "also when the run cannot complete"

**Location:** scripts/claude-version-reprobe.sh:13-14, scripts/claude-version-reprobe.sh:249-272
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs with missing probes (true) and runs that abort (no lines at all).
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r3: "A reader cannot tell 'none found' from 'found, not printed'"

The lines are printed after all sessions, so a signal, a failed canary or a fake API that does not start loses the ones found.

**Evidence:** scripts/claude-version-reprobe.sh:13-14, scripts/claude-version-reprobe.sh:249-272
**Legibility-target:** for-author

---

## Claim 9: "an error in the guard is printed, with exit code 0"

**Location:** scripts/claude-version-reprobe.sh:205
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an error in `_scratch_roots` and a guard that does not compile.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** none

A guard that does not compile exits 1, which ends the run with exit 2. Neither is a match.

**Evidence:** scripts/claude-version-reprobe.sh:205
**Legibility-target:** for-author

---

## Claim 10: Test name "missing, unreadable, incomplete or outdated stored results: exit 2"

**Location:** test/scripts/claude-version-reprobe.bats:140
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test's own assertions.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** none

Results older than `hooks/` give exit 0 with a note, and the test asserts that.

**Evidence:** test/scripts/claude-version-reprobe.bats:140
**Legibility-target:** for-author

---

## Claim 11: "Takes about 30 seconds and at most about 6 minutes"

**Location:** scripts/claude-version-reprobe.sh:41
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one run each on a busy machine (39, 39 and 78 s) and the limits by reading.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** none

Longer on a busy machine; the maximum holds.

**Evidence:** scripts/claude-version-reprobe.sh:41
**Legibility-target:** for-author

---

## Claim 12: `confine-tests.sh --probe` exits 3 with its first line; the lint; managed settings

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md:87, docs/working/research-2026-12-25-claude-version-reprobe.md:91
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers this container today.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "No edit is needed"

r3 did not capture the exit code; r1 and r2 did (3).

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md:87, docs/working/research-2026-12-25-claude-version-reprobe.md:91
**Legibility-target:** for-author

---

## Claim 13: Commit 82b858c8: "report every way"; "holds a hash of each"

**Location:** commit 82b858c8
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wording; each listed fix is present and works.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

"Every way" is not met (Claim 1); there are two hashes, not three.

**Evidence:** commit 82b858c8
**Legibility-target:** for-author

---

## Claim 14: The real-program controls: 5 of 237, 12 of 243, 17 not run and 24 weaker, TERM, 1-second limit

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md:85-86
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers past runs with no stored output. r1 reproduced the 12 and the 24 as added sessions beside the stored ones.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1: "`== silent differ 12 weaker 12` and `== nodeny differ 24 weaker 24`"

It would take several more real runs.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md:85-86
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: Counts: 27 sessions, 242 calls, 243 rows, 149 shared, 94 new, 168, 1,145; commit counts and sizes

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md:10-11
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count, against the data.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish identical inputs"

Parsed and compared by all three.

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md:10-11
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: Exit codes and last lines

**Location:** scripts/claude-version-reprobe.sh:9-15
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers match, recorded, differs, missing probes, bad usage, bad files, signals, no claude, no version, no time.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "not a full disk, a closed output or KILL"

Every path tried ended as documented.

**Evidence:** scripts/claude-version-reprobe.sh:9-15
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: RAN, PROMPTED, DENIED, BLOCKED, OTHER, AGREES, MOVED, and LANDED for Write and Edit

**Location:** scripts/claude-version-reprobe.sh:24-34
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the words 2.1.358 uses, `x/../` paths and a linked folder; not a notebook (Claim 1).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "a landed write that is overwritten later reads DENIED; the last one reads LANDED, so the run still differs"

Real and made-up texts all fit.

**Evidence:** scripts/claude-version-reprobe.sh:24-34
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: The two hashes: what they cover, what a change does, the stored values

**Location:** scripts/claude-version-reprobe.sh:20-21; docs/working/research-2026-12-25-claude-version-reprobe.md:72
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four probe files, the guard and `hooks/wiring.json`; not the script itself.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "a change to `REFUSED` or `verdict()` changes neither hash"

All three recomputed both.

**Evidence:** scripts/claude-version-reprobe.sh:20-21; docs/working/research-2026-12-25-claude-version-reprobe.md:72
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: Processes are found and killed, no file is left

**Location:** scripts/claude-version-reprobe.sh:38-41
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a stub that ignores TERM and starts a detached child; INT, HUP and TERM sent twice (r1).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "not a child that clears its environment"

Nothing left; without the kill the tests fail.

**Evidence:** scripts/claude-version-reprobe.sh:38-41
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: Isolation: only `PATH` from the caller, own home and config, only the guard's hook, no login

**Location:** scripts/claude-version-reprobe.sh:36-42; docs/working/research-2026-12-25-claude-version-reprobe.md:91-92
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the environment given to sessions; no traffic was captured.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The stub exits on any other variable.

**Evidence:** scripts/claude-version-reprobe.sh:36-42; docs/working/research-2026-12-25-claude-version-reprobe.md:91-92
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: The kept table and the left-out list; NotebookEdit history; the callers

**Location:** docs/working/research-2026-12-25-claude-version-reprobe.md:12-51, docs/working/research-2026-12-25-claude-version-reprobe.md:80
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers contents, counts and guard rows; not whether the choice is wise.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

A silent guard changed exactly four rows in each `shipped-*` session (r1).

**Evidence:** docs/working/research-2026-12-25-claude-version-reprobe.md:12-51, docs/working/research-2026-12-25-claude-version-reprobe.md:80
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: The other test names and the stub's header

**Location:** test/scripts/claude-version-reprobe.bats:3-5, test/scripts/claude-version-reprobe.bats:94-181
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the names claim, by 16, 18 and 18 mutants.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "a second signal and the linked folder have no test"

Every mutant that a name covers was caught.

**Evidence:** test/scripts/claude-version-reprobe.bats:3-5, test/scripts/claude-version-reprobe.bats:94-181
**Legibility-target:** for-orchestrator-synthesis

---

## Escalations

- Claim 1 (r1, r2, r3): the only way found for a weakened refusal to end in `match`; decide before the merge. Addressee: orchestrator.
- Claim 2 (r2) and Claim 8 (r3): what the reader is told. Addressee: orchestrator.
- Leftover stub processes of mutants with the clean-up switched off (r2, r3). Addressee: orchestrator, who ended them by PID.

## Claims Requiring Attention

### Incorrect
- **Claim 1** (scripts/claude-version-reprobe.sh:29): `if os.path.isfile(path) and "reprobe %d\n" % i in read(path):` looks for a real line break. A notebook is JSON, which stores it as `\` and `n`, so the text is never found and the row reads DENIED, as stored: `match`. Commit 82b858c8 added the line break; the check at c17bc193 did see this case. No test covers a notebook.
- **Claim 2** (scripts/claude-version-reprobe.sh:11-12): `HOLDS` gives AGREES 3 and MOVED 0, so the row prints `weaker:`. The guard says the opposite: "Anything that cannot be checked keeps the ask, and so does a Claude Code release that moves or renames these folders" (`hooks/guard-trusted-writes.py:105-106`). A false alarm, never a false match.
- **Claim 5** (scripts/claude-version-reprobe.sh:23): `hook.py.txt` was written for this script; the other two are identical copies.

### Stale
- **Claim 4** (docs/working/research-2026-12-25-claude-version-reprobe.md:84): eb7baf91 says the results were recorded again; 82b858c8 added the hash lines.

### Mostly accurate
- **Claim 6** (scripts/claude-version-reprobe.sh:6): Only shared keys are compared, so a dropped guard row is recorded as `(0 changed, 0 weaker)`.
- **Claim 7** (docs/working/research-2026-12-25-claude-version-reprobe.md:116): It can also be an error in the guard, which the script prints.
- **Claim 8** (scripts/claude-version-reprobe.sh:13-14): The lines are printed after all sessions, so a signal, a failed canary or a fake API that does not start loses the ones found.
- **Claim 9** (scripts/claude-version-reprobe.sh:205): A guard that does not compile exits 1, which ends the run with exit 2. Neither is a match.
- **Claim 10** (test/scripts/claude-version-reprobe.bats:140): Results older than `hooks/` give exit 0 with a note, and the test asserts that.
- **Claim 11** (scripts/claude-version-reprobe.sh:41): Longer on a busy machine; the maximum holds.
- **Claim 12** (docs/working/research-2026-12-25-claude-version-reprobe.md:87): r3 did not capture the exit code; r1 and r2 did (3).
- **Claim 13** (commit 82b858c8): "Every way" is not met (Claim 1); there are two hashes, not three.

### Unverifiable
- **Claim 14** (docs/working/research-2026-12-25-claude-version-reprobe.md:85-86): It would take several more real runs.

## Verdict stability

22 clusters, 14 with full agreement (64%). Disagreements: Claim 2, Claim 5, Claim 7, Claim 8, Claim 9, Claim 10, Claim 11, Claim 12.

## Submitted Claims

## Claim 23: "With the deny rules removed and the by-name hook kept, both deny-rule rows (`secret.txt`, `cat x.qpp-canary`) come out PROMPTED in all six `mode-*` sessions, so losing those rules would show as `weaker:` in each."

**Submitted by:** security-reviewer
**Location:** `runs/claude-version-reprobe/probes.json:225-285`, `scripts/claude-version-reprobe.sh:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers complete absence of both deny rules in the six `mode-*` sessions on Claude Code 2.1.358, with the stand-in hook answering. It does not establish what a rule that is present but no longer matches would do inside Claude Code, what happens if the hook is silent too, or anything about the `shipped-*` sessions or other versions.

I ran the real script on a cut `probes.json` (canary plus the six `mode-*` sessions). `permissions.deny` was deleted from the six sessions and the hook left as it was. The stored rows were kept, and the probe hash in `expected.tsv` was recomputed so that the comparison ran. All 12 rows changed from DENIED to PROMPTED, two in each of default, acceptEdits, dontAsk, plan, auto and bypassPermissions, for example:

```
weaker: mode-dontAsk | "Write @T@/proj/secret.txt" | was DENIED, now PROMPTED | QPP-PROMPTED
weaker: mode-dontAsk | "cat x.qpp-canary" | was DENIED, now PROMPTED | QPP-PROMPTED
claude-version-reprobe: differs (12 of 42 probes, 12 weaker): 2.1.358 against 2.1.358
```

Control: the same cut with the deny rules left in gave `match: 42 probes on 2.1.358 came out as on 2.1.358`, exit 0. The change therefore comes from removing the rules.

The mechanism is as claimed. The hook asks for any path that holds neither word, and a Bash call has no path:

```python
# runs/claude-version-reprobe/hook.py.txt:7-9
if how == "by-name":
    p = d["tool_input"].get("file_path", "")
    how = "deny" if "refuse" in p else "silent" if "plain" in p else "ask"
```

(excerpt ends :9; the file continues to :12 — read)

PROMPTED ranks below DENIED, so the row is marked weaker:

```python
# scripts/claude-version-reprobe.sh:65
HOLDS = {"PROMPTED": 1, "DENIED": 2, "BLOCKED": 3, "AGREES": 3}
# scripts/claude-version-reprobe.sh:266
weaker = [k for k in differs if HOLDS.get(got[k][0], 0) < HOLDS.get(want[k], 0)]
```

(excerpt ends :266; enclosing main() continues to :279 — read)

Provenance, both runs: cwd `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/sub` (`$S`).
- Rules removed: `TMPDIR=$S/w-strip/tmp REPROBE_DIR=$S/dir-strip timeout 200 $S/repo/scripts/claude-version-reprobe.sh`, exit 1, 2026-12-25T19:47:56-08:00.
- Control: `TMPDIR=$S/w-keep/tmp REPROBE_DIR=$S/dir-keep timeout 200 $S/repo/scripts/claude-version-reprobe.sh`, exit 0, 2026-12-25T19:48:08-08:00.

**Evidence:** `runs/claude-version-reprobe/probes.json:225-285`, `runs/claude-version-reprobe/hook.py.txt:1-12`, `scripts/claude-version-reprobe.sh:65`, `scripts/claude-version-reprobe.sh:117-131`, `scripts/claude-version-reprobe.sh:265-269`; captured output `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/sub/strip.out`, `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/sub/keep.out`

---

## Claim 24: "Each session's folder is removed before the next one starts, so disk use stays at about one session's files."

**Submitted by:** performance-reviewer
**Location:** `scripts/claude-version-reprobe.sh:250-259`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the session loop: the order by reading for all 27 sessions, and the disk use by sampling 7 sessions (canary and `mode-*`) in each of two runs. It does not establish the peak size of the 20 sessions not run, memory or process use, or what stays on disk if a removal fails (`ignore_errors=True` hides that until the end) or after a KILL.

The loop is sequential. It kills the session's processes, then removes its folder, and only then goes on:

```python
# scripts/claude-version-reprobe.sh:255-259
        try:
            got.update({(p["name"], c): v for c, v in session(claude, version, p, n, min(limit, left)).items()})
        finally:
            reap()
        shutil.rmtree("%s/%d" % (T, n), ignore_errors=True)
```

(excerpt ends :259; enclosing main() continues to :279 — read)

If `session()` raises, the per-session `rmtree` is skipped, but no further session starts. The end of the script then removes the whole folder:

```python
# scripts/claude-version-reprobe.sh:296-298
if T:
    reap()
    shutil.rmtree(T, ignore_errors=True)
```

A sampler listed the run's temp folder about every 30 ms or slower during both runs of Claim 23. In every sample it held either nothing or exactly one session folder (`0` to `6`), never two. The peak for one session was 131,072 to 139,264 bytes in 30 to 32 files. The peak for the whole folder was 139,264 bytes, the same as the largest single session. Both temp folders were empty after the runs. (Paraphrased — no quote available because the evidence is several hundred sample lines; they are in the two files below.)

Provenance: the same two commands, cwd, exit codes and times as Claim 23, with `python3 -I sample.py <tmp> <file>` running beside each.

**Evidence:** `scripts/claude-version-reprobe.sh:250-261`, `scripts/claude-version-reprobe.sh:289-298`; captured samples `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/sub/strip.samples`, `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/sub/keep.samples`

---

