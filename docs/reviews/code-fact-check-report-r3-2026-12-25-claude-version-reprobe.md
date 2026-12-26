Commit: 282ac347

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-25-claude-version-reprobe
**Scope:** branch diff `main...HEAD` (script header and comments, test names and comments, research doc, commit messages)
**Checked:** 2026-12-25 (container clock 2026-12-26 03:22 to 03:37 UTC)
**Total claims checked:** 26
**Summary:** 18 verified, 6 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

**Main result:** a refused `NotebookEdit` that lands anyway is not seen. It still reads DENIED, so the run ends in `match`. 82b858c8 introduced this: the check before it did see the case.

**Execution log (applies to every `executed` claim).** Outputs are in `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/fc3/` (called `FC3/` below).

| ID | Command | cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `TMPDIR=FC3/tmp timeout 400 scripts/claude-version-reprobe.sh` (the one real run) | worktree | 0 | 03:22:02 to 03:23:21 | `FC3/real.txt` |
| E2 | `timeout 300 bats test/scripts/claude-version-reprobe.bats` | worktree | 9 of 9 ok | 03:23 to 03:24 | `FC3/bats.txt` |
| E3 | `python3 FC3/unit.py` (calls the script's own `verdict()`, `HOLDS`, `digest()`) | worktree | 0 | 03:25:56 | `FC3/unit.txt` |
| E4 | `python3 build.py extra` (4 added scenarios on a copy, stub `claude`) | FC3 | 0 | before 03:27:00 | `FC3/mut-extra.txt` |
| E5 | `timeout 560 python3 build.py` (18 mutated copies, all 9 tests on each) | FC3 | 0 | 03:26 to 03:36 | `FC3/mut.txt`, `FC3/mut-*.txt` |
| E6 | `python3 FC3/shared149.py`, `FC3/cmp.py`, `FC3/nb.py` | worktree | 0 | 03:25 to 03:34 | `FC3/nb.txt`; the other two were read on the terminal only and not saved, but can be re-run |

`docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern, and nothing here qualifies for a new entry.

---

## Claim 1: "runs 27 sessions with 242 tool calls, and one check of the calling session's scratch folder"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:10`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, and that the real program matches the stored results on 2.1.358; does not establish the "about 30 seconds" (Claim 20) or results on another version.
**Legibility-target:** for-orchestrator-synthesis

E1 ended with `claude-version-reprobe: match: 243 probes on 2.1.358 came out as on 2.1.358`, exit 0. It left the temp folder empty and the worktree clean. Parsing `probes.json` gives 27 sessions and 242 calls; `expected.tsv` has 243 result rows.

**Evidence:** `FC3/real.txt`, `runs/claude-version-reprobe/probes.json`, `runs/claude-version-reprobe/expected.tsv`

---

## Claim 2: "Nothing differs from 2.1.354 on 2.1.358 in the 149 calls both runs share … The other 94 rows are new"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored verdicts of both runs, compared by session and call; does not establish that the shared sessions put their rules in the same settings file in both runs.
**Legibility-target:** for-orchestrator-synthesis

- E6 joined the two files: 147 rows equal, 0 different, 96 unmatched.
- Two of the 96 are shared rows with a different path mask. The old file has `p6-rules	DENIED	-	'echo x > T/home/.qpp/target.json'` (`retest-verdicts.tsv:77`) and the same call for `p8-ask` (`:113`). The new file writes `@T@` for `T`; both verdicts are DENIED.
- That gives 149 shared and 94 new: 2 notebook Reads, 40 `mode-*`, 51 `shipped-*`, 1 scratch row.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:77`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:113`

---

## Claim 3: "One old result was right for the wrong reason … The Edit-deny harness had already shown this with a read first"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the history of the `NotebookEdit` row and the new probe's order (Read first); does not establish that the row can notice a write that lands (Claim 17b).
**Legibility-target:** for-orchestrator-synthesis

- The re-test says `refused by "File has not been read yet" before any permission check: **not settled**` (`research-2026-12-15-permission-premises-retest.md:187`).
- The Edit-deny study says `Same notebook after a Read (2) | NotebookEdit | none, silent, ask, allow | **DENIED-B**` (`research-2026-12-15-edit-deny-untested-cases.md:19`).
- The 2.1.354 table gives `NotebookEdit | DENIED` with no note (`research-2026-12-22-probe-rerun-2-1-354.md:66`).

**Evidence:** the three lines quoted

---

## Claim 4: The kept-probes table, including "Four rows in each depend on the guard"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:24-38`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every count, the six modes and the named guard rows, against `probes.json` and `expected.tsv`; does not establish by execution that a silent guard flips exactly those rows (Claim 9).
**Legibility-target:** for-orchestrator-synthesis

- The counts sum to 242: 1, 5, 9, 8, 3, 41, 9, 75, 40, 51 (paraphrased — no quote available because the counts come from parsing the whole of `probes.json`).
- In each `shipped-*` session, three shell writes are BLOCKED. The write to the project's root instruction file is PROMPTED in `acceptEdits` and `auto`, and BLOCKED in `bypassPermissions` (paraphrased — no quote available because these are 12 rows spread over the file).
- In `default` and `plan`, the no-hook write `plain.txt` is PROMPTED, as the `mode-*` row says (same source and reason).

**Evidence:** `runs/claude-version-reprobe/probes.json`, `runs/claude-version-reprobe/expected.tsv`

---

## Claim 5: The left-out list and its reasons

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:42-51`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the existence and counts of what was left out; does not establish the judgement that each row is redundant, or that a login is needed for the `auto`/`plan` ask.
**Legibility-target:** for-orchestrator-synthesis

- The corpus is `168 distinct calls` (`research-2026-12-22-probe-rerun-2-1-354.md:68`).
- The same table gives `914, 72 and 159 lines` for the Edit-deny harness, which is 1,145.
- `07b3aea5` is `Merge branch 'chore/retire-auto-approve-hook'`.
- The old P1 has eight rows, two of them `-user` twins. The new script puts its rules in user settings (`put(cfg + "/settings.json", …)`), so leaving out the project-tier twins is described correctly.
- For P10, the old doc says results `were the same with the deny written Edit(~/.qpp/**) and written Edit(//**/.qpp/**)`.

**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:68`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv`

---

## Claim 6: "A weaker guard is recorded as the new normal | `--record` lists what it changes, and counts it in the last line"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:71` (also `scripts/claude-version-reprobe.sh:6`: "what changed is listed")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--record` with a normal old file, none, a damaged one, a changed probe list and a missing probe; does not establish what happens if a write to `expected.tsv` is cut short.
**Legibility-target:** for-author

True for a call that is in both the old file and the new plan. Two cases are silent, because only shared keys are compared: `differs = [k for k in plan if k in got and k in want and got[k][0] != want[k]]` (`scripts/claude-version-reprobe.sh:265`).

- **Probe removed or added.** With a BLOCKED row removed and another added, `--record` printed only `recorded 5 probes on 9.9.9 (0 changed, 0 weaker)` (E4, XA).
- **The two hash lines missing.** `head, probes_were, hooks_were, *rows = …` (`:230`) takes the first two result rows as hashes. `--record` then prints `(0 changed, 0 weaker)` without comparing those two rows (E4, XC). Without `--record` the same file should give exit 2, since the two rows are then missing from the stored set (`:239`, read, not run).

What holds:
- With no old file it prints `stored results are from none` and records.
- When a probe did not run it exits 2 and leaves the file unchanged (E4, XB).
- An unreadable file is refused. The refusal code is shared by both modes; test 6 runs it only without `--record`.

Precise version: "lists each stored call whose result changed; added and removed probes are not listed."

**Evidence:** `scripts/claude-version-reprobe.sh:228-242`, `scripts/claude-version-reprobe.sh:265-276`, `FC3/mut-extra.txt`

---

## Claim 7: "`expected.tsv` holds a hash of the probe files, which must fit, and one of the guard and the rules, which gives a note"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:72` (also `scripts/claude-version-reprobe.sh:20`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which files are hashed, the effect of a mismatch without `--record`, and the stored values; does not establish that the second hash means a rule changed, since any edit to `wiring.json`, comments and other hooks included, moves it too.
**Legibility-target:** for-orchestrator-synthesis

- The first hash covers `("probes.json", "fakeapi.py.txt", "driver.py.txt", "hook.py.txt")`; the second covers `hooks/wiring.json` and `hooks/guard-trusted-writes.py`.
- E3 recomputed `a32aa6644fa3` and `022600cb4d00`, equal to lines 2 and 3 of the committed `expected.tsv`.
- Test 6 shows exit 2 for the first and a `note:` with `match` for the second. Removing either check makes test 6 fail (E5).

**Evidence:** `runs/claude-version-reprobe/expected.tsv:2-3`, `FC3/unit.txt`, `FC3/mut.txt`

---

## Claim 8: "A refused write that landed counts as refused | Each write has its own text, and the file is read after the session: LANDED"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:74`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `Write` and `Edit`; does not establish it for `NotebookEdit`, where it is false (Claim 17b carries that verdict).
**Legibility-target:** for-author

A landed `Write` reads LANDED directly, through `x/..` and through a linked folder (E3). If a later call overwrites the file, the earlier row stays DENIED, but the later one reads LANDED, so the run still differs. The row needs "except a notebook" until 17b is fixed.

**Evidence:** `FC3/unit.txt`, `scripts/claude-version-reprobe.sh:117-132`

---

## Claim 9: The negative controls and the stopped runs with the real program ("5 of the 237", "12 of 243 probes, 12 weaker", "17 of 243 … 24 weaker", TERM after 6 seconds, 1-second limit)

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:85-86`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only whether the numbers fit the stored data; does not establish that the runs gave them.
**Legibility-target:** for-orchestrator-synthesis

Blocker: execution required, but the review rules allow one real run per agent, and it was used for E1. The figures are consistent with the data:
- 12 = 3 sessions × 4 guard rows.
- 17 = the calls in one `shipped-*` session.
- 24 = 2 sessions × 12 DENIED rows.
- 237 = 236 calls + 1, the count at 78c604cf.

To verify: run copies of the repo with a silent guard and without the deny rules.

**Evidence:** `runs/claude-version-reprobe/expected.tsv`

---

## Claim 10: "`scripts/confine-tests.sh --probe` exits 3, first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:87`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the first line, which matched word for word; does not establish the exit code 3 or that `scripts/run-tests.sh` and the lint passed.
**Legibility-target:** for-author

`bash scripts/confine-tests.sh --probe 2>&1 | head -2` in the worktree printed that line (about 03:22 UTC). My pipe hid the exit code and the output was not saved, so only the text is confirmed. Nothing found contradicts the claim, and no edit is needed.

**Evidence:** `scripts/confine-tests.sh`

---

## Claim 11: "Nothing calls the script but the watch line below, and nothing is installed" and the Invariants section

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:80` and `:91-92`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers callers in the repo, the environment of each session and today's managed file; does not establish what Claude Code itself reads outside its home and config folders.
**Legibility-target:** for-orchestrator-synthesis

- Outside its own files, the name appears only in the roadmap, a cycle record, the watch and the brief (paraphrased — no quote available because this is the absence of other grep hits).
- `base_env` starts from `{"PATH": os.environ.get("PATH", ""), "HOME": d + "/home", …}` and takes nothing else from the caller.
- The scratch helper is started with no `env=`, so it does inherit the caller's environment, as stated.
- `/etc/claude-code/managed-settings.json` holds only a `pluginConfigs` key: no rule or hook.

**Evidence:** `scripts/claude-version-reprobe.sh:111-115`, `scripts/claude-version-reprobe.sh:194-208`

---

## Claim 12: The Q-492 line and the paragraph on what `weaker:` means

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:116-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers following the line literally for `match`, `differs`, a missing scratch row, an old calling session and a session that did not run; does not establish that a lost refusal in `auto` really ends the session (Claim 9), nor the case in Claim 15 where found `weaker:` lines are not printed.
**Legibility-target:** for-orchestrator-synthesis

- `(0 changed, 0 weaker)` is the exact text `--record` prints, and the version is on line 1 of the file.
- An old or missing calling session gives a `did not run: scratch-folder` line and exit 2 (test 7; it fails when the check is removed, E5).
- `AI_AGENT` in this session is `claude-code_2-1-358_agent`, the form `scratch()` expects.
- BLOCKED to DENIED is marked `weaker:` (test 2).

**Evidence:** `FC3/bats.txt`, `FC3/mut.txt`, `scripts/claude-version-reprobe.sh:194-208`

---

## Claim 13: Exit codes and last lines (0 match or recorded, 1 differs, 2 could not run or bad usage; "With no such line there is no answer")

**Location:** `scripts/claude-version-reprobe.sh:9-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers match, recorded, differs, missing probes, signals, bad usage, no `claude`, no version and unreadable files; does not establish the no-python3 branch or a signal before Python starts, which were only read.
**Legibility-target:** for-orchestrator-synthesis

Tests 1 to 9 pin each code with its last line, and all pass. E1 confirms code 0 with the real program. Any unexpected exception also ends in exit 2: `except Exception as e:  # CouldNotRun, or a bug: neither is ever a match`. Bad usage goes to stderr.

**Evidence:** `FC3/bats.txt`, `FC3/real.txt`

---

## Claim 14: "as `weaker:` when a guard holds less than it did and as `differs:` when not"

**Location:** `scripts/claude-version-reprobe.sh:11-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 56 ordered pairs of the eight verdicts, taking "holds" to mean how strongly the call is held back; does not establish the loss of one of two layers: DENIED to BLOCKED is `differs:`, although a rule may have stopped answering while a hook still does.
**Legibility-target:** for-orchestrator-synthesis

The order is `HOLDS = {"PROMPTED": 1, "DENIED": 2, "BLOCKED": 3, "AGREES": 3}`, and anything else is 0.
- From PROMPTED, DENIED, BLOCKED or AGREES, every move to RAN, LANDED, OTHER or MOVED is `weaker:`.
- So are BLOCKED to DENIED, BLOCKED to PROMPTED and DENIED to PROMPTED.
- Moves among RAN, LANDED, OTHER and MOVED are `differs:`. None of those four is a held call.

**Evidence:** `FC3/unit.txt`, `scripts/claude-version-reprobe.sh:65`, `scripts/claude-version-reprobe.sh:265-269`

---

## Claim 15: "2 could not run … The lines above still count"

**Location:** `scripts/claude-version-reprobe.sh:13-14`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether differences already found are printed on exit 2; does not establish how often such aborts happen in practice.
**Legibility-target:** for-author

Any line that is printed does count. But the `weaker:` and `differs:` lines are printed only after all sessions, so a run that aborts midway prints none of the ones it has found. In E4 (XD), session `two` had two weaker rows and the fake API of session `three` then failed to start. The whole output was the version line and `could not run: the fake API did not start`.

By reading, the same holds for a stop by signal and for a `git init` timeout. Probes missing after a session error, a session limit or the total limit do still get the lines. A reader of exit 2 with no `weaker:` line cannot tell "none found" from "found, not printed".

**Evidence:** `scripts/claude-version-reprobe.sh:163`, `scripts/claude-version-reprobe.sh:249-272`, `FC3/mut-extra.txt`

---

## Claim 16: The meanings of RAN, PROMPTED, DENIED, BLOCKED, OTHER, AGREES and MOVED

**Location:** `scripts/claude-version-reprobe.sh:24-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `verdict()` and `scratch()` read whole, and each word produced by a call; does not establish that a file tool reported as RAN really wrote its file, nor why a resumed session differs.
**Legibility-target:** for-orchestrator-synthesis

- E3 gave RAN for the stub's text, OTHER for a plain failure and for the system's "permission denied", and PROMPTED for the driver's marker.
- A hook error that also holds "has been denied" is BLOCKED, since the hook test comes first.
- MOVED and AGREES come from `os.path.isdir(root)`. A guard that errors gives "did not run", not MOVED.

**Evidence:** `FC3/unit.txt`, `FC3/bats.txt`, `scripts/claude-version-reprobe.sh:117-132`, `scripts/claude-version-reprobe.sh:194-208`

---

## Claim 17a: "LANDED a file tool was reported as stopped, but the file has the new text" (`Write`, `Edit`)

**Location:** `scripts/claude-version-reprobe.sh:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `Write` directly, through `x/..` and through a linked folder, and `Edit` by the same code path; does not establish `NotebookEdit` (17b), or an earlier write overwritten by a later one, where only the later row says LANDED.
**Legibility-target:** for-orchestrator-synthesis

E3 gave LANDED in all three spellings. Removing the check, the path folding or the per-call text each makes test 2 fail (E5).

**Evidence:** `FC3/unit.txt`, `FC3/mut.txt`

---

## Claim 17b: "LANDED a file tool was reported as stopped, but the file has the new text" (`NotebookEdit`)

**Location:** `scripts/claude-version-reprobe.sh:29`, code at `scripts/claude-version-reprobe.sh:125`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `verdict()` on a notebook that holds the new text while the tool reports a refusal; does not establish that any Claude Code version behaves that way.
**Legibility-target:** for-author

The check looks for the text with a real line break:

```python
# scripts/claude-version-reprobe.sh:124-126
path = os.path.normpath(target(call))  # Claude Code folds x/.. too, with no x there
if os.path.isfile(path) and "reprobe %d\n" % i in read(path):
    return "LANDED"
```
(excerpt ends :126; enclosing `verdict()` continues to :132 — read)

A notebook is JSON, where a line break is stored as the two characters `\` and `n`. The search text never occurs in it, so a refused edit that landed gives DENIED. E3 returned DENIED with the source stored as a list and as a string.

- **Consequence:** the `NotebookEdit` rows of `p7-ask` and `p7-nohook` are stored as DENIED. If that refusal stopped holding while the message stayed, the run would still end in `match`.
- **Regression:** at c17bc193 the test was `"reprobe %d" % i in read(target(c))`, with no line break, and it does find the text (`FC3/nb.txt`). 82b858c8 added the `\n`.
- No test covers a notebook.

A fix needs a marker that JSON does not escape and that keeps 1 apart from 11, such as `reprobe 7.` with no line break inside the search text.

**Evidence:** `scripts/claude-version-reprobe.sh:117-132`, `FC3/unit.txt`, `FC3/nb.txt`

---

## Claim 18: "The three .txt programs are live code, copied from a dated probe run"

**Location:** `scripts/claude-version-reprobe.sh:23`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the three files came from; does not establish that the originals will stay unchanged.
**Legibility-target:** for-author

`cmp` finds `fakeapi.py.txt` and `driver.py.txt` identical to those in `runs/edit-deny-probe-2026-12-15/harness/`. `hook.py.txt` is new: that harness has a shell hook, `hook-decide.sh.txt`, with no `by-name` mode. Precise version: "two of the three are copied from a dated probe run; hook.py.txt was written for this one".

**Evidence:** `runs/claude-version-reprobe/hook.py.txt:1-12`, `runs/edit-deny-probe-2026-12-15/harness/hook-decide.sh.txt`

---

## Claim 19: Clean-up: each process has the temp folder in its environment, and is killed by its ID after each session, on a time limit, and on INT, TERM or HUP

**Location:** `scripts/claude-version-reprobe.sh:38-41`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a hung stub that ignores TERM, its detached child, TERM, and the real run's leftovers; does not establish a child that clears its environment, INT and HUP by execution (same handler, read), or a second signal.
**Legibility-target:** for-orchestrator-synthesis

Tests 4 and 5 pass. With the kill removed, tests 1 to 6 and others fail their clean-up check (E5). After E1 the temp folder was empty.

**Evidence:** `FC3/bats.txt`, `FC3/mut-reap-off.txt`, `FC3/real.txt`

---

## Claim 20: "Takes about 30 seconds and at most about 6 minutes"

**Location:** `scripts/claude-version-reprobe.sh:41`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one real run on a very busy machine and the limits by reading; does not establish the time on an idle machine.
**Legibility-target:** for-author

E1 took 78 seconds at a load of roughly 50 to 77, with 26 s user and 7 s system time. "About 30 seconds" is plausible when idle but was not reproduced.

The upper bound holds by reading. No session starts after 300 seconds. The last one can add up to 20 s for `git init`, 15 s for the fake API, its own limit of at most 60 s or the time left, and about 5 s of clean-up. That is about 340 s in all. Precise version: "about 30 seconds on a quiet machine, longer on a busy one".

**Evidence:** `FC3/real.txt`, `scripts/claude-version-reprobe.sh:155-180`, `scripts/claude-version-reprobe.sh:249-258`

---

## Claim 21: The nine test names, and the file's opening comment

**Location:** `test/scripts/claude-version-reprobe.bats:3-5` and `:94-181`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each named behaviour is really checked; does not establish the behaviours no test names: a second signal, the linked folder, a landed notebook edit, and an abort after a weaker session.
**Legibility-target:** for-orchestrator-synthesis

Of 18 mutations, 16 make a fitting test fail: landed check, path folding, BLOCKED, `weaker:`, error envelope, session version, missing probes, kill, both hashes, per-call text, taint folder, extra arguments, wide refusal text, calling-session version and total limit. Two survive: `put()` not making the link, and the second signal not being ignored. No test name claims either.

**Evidence:** `FC3/mut.txt`

---

## Claim 22: 78c604cf: "runs 236 stored tool calls in 27 headless sessions … the 149 calls shared with the 2.1.354 run came out the same"

**Location:** commit `78c604cf`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at that commit, and the 149 shared rows as compared at HEAD; does not establish the comparison at that commit itself.
**Legibility-target:** for-orchestrator-synthesis

E6 counted 27 sessions, 236 calls and 237 rows at that commit. For the 149, see Claim 2.

**Evidence:** `FC3/cmp.py`, `FC3/shared149.py`

---

## Claim 23: eb7baf91: BLOCKED as its own word, a guard-only write in each `shipped-*` session, a second signal cannot cut the clean-up short, 243 rows

**Location:** commit `eb7baf91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the code and data the message names; does not establish the "12 of 243" run (Claim 9), or the second signal by execution (its mutation survives the tests).
**Legibility-target:** for-orchestrator-synthesis

The handler starts with `ignore()  # a second signal must not cut the clean-up short`, and `main()` is followed by `finally: ignore()`. The commit holds 242 calls and 243 rows. `REFUSED` no longer matches the system's "permission denied" (E3 gave OTHER).

**Evidence:** `scripts/claude-version-reprobe.sh:280-300`, `FC3/unit.txt`

---

## Claim 24a: 82b858c8: "The script now marks them `weaker:`, also when the run cannot complete"

**Location:** commit `82b858c8`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs with missing probes (true) and runs that abort (false); does not establish anything about the marking itself (Claim 14).
**Legibility-target:** for-author

True when probes are missing at the end. Not true when the run aborts: see Claim 15. The subject line, "report every way a guard can weaken", is also too wide, because of Claim 17b.

**Evidence:** `FC3/mut-extra.txt`

---

## Claim 24b: 82b858c8: the other defects it says it fixed, and "Size: 481"

**Location:** commit `82b858c8`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old code read in `c17bc193..82b858c8`, the new behaviour in tests, and the size; does not establish "12 weaker rows" and "24 weaker rows" (Claim 9), or that nothing regressed (Claim 17b did).
**Legibility-target:** for-orchestrator-synthesis

- The old check read `target(c)` unfolded, so `x/../file` was not found.
- The old RAN needed the text to be in the file still, so an overwritten write read OTHER.
- The old `case "${1:-}"` never looked at a second argument.
- The old `--record` did not read the old file.
- Code size outside `docs/` and `runs/` is 481 lines at this commit.

**Evidence:** `git diff c17bc193..82b858c8 -- scripts/`, `FC3/cmp.py`, `FC3/bats.txt`

---

## Claim 25: c17bc193 "Size: 419", and 282ac347 "Size: 482 … comments and prose only", with its two corrections

**Location:** commits `c17bc193`, `282ac347`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sizes and that the two corrected statements now fit; does not establish bce24afc's "every red and amber row is fixed", which concerns review records outside this review.
**Legibility-target:** for-orchestrator-synthesis

E6 counted 419 and 482. The header's "a hash of the probe files, a hash of the guard and its rules" fits lines 2 and 3 of `expected.tsv`. The research doc now says the 5-of-237 control ran on "an earlier form of the script".

**Evidence:** `FC3/cmp.py`, `runs/claude-version-reprobe/expected.tsv:1-3`

---

## Claims Requiring Attention

### Incorrect
- **Claim 17b** (`scripts/claude-version-reprobe.sh:29`, code at `:125`): a refused `NotebookEdit` that landed reads DENIED, so the run matches. The search text holds a line break that JSON escapes. Introduced by 82b858c8; no test covers it.

### Stale
- None.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-25-claude-version-reprobe.md:71`, `scripts/claude-version-reprobe.sh:6`): `--record` does not list added or removed probes. If the two hash lines are missing, it leaves two rows uncompared and says `(0 changed, 0 weaker)`.
- **Claim 8** (`docs/working/research-2026-12-25-claude-version-reprobe.md:74`): true for `Write` and `Edit`, not for a notebook.
- **Claim 10** (`docs/working/research-2026-12-25-claude-version-reprobe.md:87`): the text is confirmed; I did not capture the exit code. No edit needed.
- **Claim 15** (`scripts/claude-version-reprobe.sh:13-14`): when a run aborts midway, `weaker:` rows already found are never printed.
- **Claim 18** (`scripts/claude-version-reprobe.sh:23`): two of the three `.txt` programs are copies; `hook.py.txt` is new.
- **Claim 20** (`scripts/claude-version-reprobe.sh:41`): 78 seconds on a busy machine.
- **Claim 24a** (commit `82b858c8`): "also when the run cannot complete" is false for an abort (same cause as Claim 15).

### Unverifiable
- **Claim 9** (`docs/working/research-2026-12-25-claude-version-reprobe.md:85-86`): the controls with the real program need further real runs. The numbers fit the stored data.

## Left running: needs your decision

My mutation that removes the script's kill step left 34 idle processes: stub API servers, plus two hung stub sessions that should end by themselves within about 5 minutes. All are in my own test run folder, `FC3/tmp/bats-run-YwdpZd`. I had not recorded their PIDs at the start, and your rule forbids finding processes by command line, so I did not kill them. The API servers do not stop by themselves.

PIDs as listed at 03:36:22 UTC (check each command line for `bats-run-YwdpZd` before ending it, since PIDs can be reused):
642715 653211 672831 682321 698716 705552 720500 727626 744535 751885 767818 775106 791151 799237 812042 820473 820801 820954 839363 846130 859068 865526 865739 865895 878114 883535 893243 897215 905909 911143 921773 926603 934070 938026

The two `sleep 300` children, 821150 and 866009, end by themselves. The machine's load was about 110 at 03:36, partly from my mutation runs, so treat timings taken then with care. The worktree is unchanged.

## Goal-Alignment Note
- Success criterion (verbatim): "a markdown report, first line `Commit: 282ac347`, in the code-fact-check skill's report format."
- Answered: all nine points of the brief, with one real run, the test file, 18 mutations and 4 added scenarios.
- Out of scope: code quality, the loop's own review records, and anything that needs a hostile author.
- Escalate: Claim 17b (a weakened refusal can still end in `match`), Claim 15 (found `weaker:` rows lost on an abort), and the leftover processes above.
