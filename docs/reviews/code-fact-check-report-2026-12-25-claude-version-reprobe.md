Commit: 78c604cf

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-25-claude-version-reprobe (branch `feat/claude-version-reprobe`)
**Scope:** `git diff main...HEAD`, 8 new files, plus the commit message of 78c604cf
**Checked:** 2026-12-25
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 33 (31 numbers; 15 and 21 are split)
**Summary:** 17 verified, 13 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

**Execution provenance.** cwd for the script and bats runs is the worktree. The path scripts `cd` into their own stub folder. `$F` = `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r1/fc`.

| ID | Command | Exit | Time (-08:00) | Output |
|---|---|---|---|---|
| X1 | `REPROBE_DIR=$F/realdir timeout 400 scripts/claude-version-reprobe.sh` | 2, as designed | 18:16:17 to 18:16:55 | `$F/real.txt` |
| X2 | `bash $F/paths.sh` (the bats file's own stub, every path) | 0 | 18:17:29 to 18:17:39 | `$F/paths.txt` |
| X3 | `bash $F/paths2.sh` (no python3, no git, 12 TERM bursts) | 0 | 18:18:28 to 18:18:35 | `$F/paths2.txt` |
| X4 | `bash $F/paths3.sh` (25 runs stopped by `timeout 2`) | 0 | 18:18:53 to 18:19:47 | `$F/paths3.txt` |
| X5 | `timeout 400 bats test/scripts/claude-version-reprobe.bats` | 0 | from 18:17:39 | `$F/bats.txt` |

- X1 was my one real run, on 2.1.358. It used a scratch copy of the 27 sessions plus 5 extra ones (built by `$F/mk.py`).
- In that copy I deliberately set wrong expected values for the `p7-*`, `mode-*`, `shipped-*` and extra rows, so that the script printed each result's text.
- Two more checks (the stored-verdict comparison and `confine-tests.sh --probe`) ran inline between 18:16 and 18:17. Their output was not saved to a file. I quote it below.
- No process or `reprobe.*` folder of mine is left. The worktree is unchanged.

Prior patterns in `docs/reviews/hallucination-patterns.md`: no claim matches one, and neither Incorrect verdict is a fabricated symbol, so there is nothing to add.

---

## Claim 1: "runs 27 sessions with 236 tool calls, and one check of the calling session's scratch folder, in about 30 seconds"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:10`
**Type:** Configuration / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the order of magnitude of the time on this machine; does not establish the time on a slower one.

Parsing the data gives 27 sessions, 236 calls and 237 rows (paraphrased — no quote available because it is a count over data files). X1 took 38.3 s for 32 sessions at a load average of 19, which is about 32 s for 27.

**Evidence:** `runs/claude-version-reprobe/probes.json:1-346`, `runs/claude-version-reprobe/expected.tsv:1-238`, `$F/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "Nothing differs from 2.1.354 on 2.1.358 in the 149 calls both runs share ... The other 88 rows are new"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers verdict equality on calls matched by session name and command or path; does not establish equal result texts, nor "no guard is weaker" outside those calls (see Claim 21b).

- My comparison of the two stored files printed `same 149 diff 0 unshared 87 +1 scratch`. 87 + 1 = 88.
- The only unshared rows in old blocks are the two new `Read` calls in P7.
- X1 gave the stored verdict again on every one of the 237 rows.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:1-564`, `runs/claude-version-reprobe/expected.tsv:1-238`, `$F/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "Claude Code had in fact said 'File has not been read yet'. The new probe reads the notebook first, and the rule does refuse it. The Edit-deny harness had already shown this with a read first"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:12`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored 2.1.354 text, the new 2.1.358 text and the Edit-deny order of calls; does not cover the later claim that this "went unnoticed" (Claim 13).

- Old, `runs/probe-rerun-2-1-354-2026-12-22/results/retest/run-all.txt:117` and `:126`: `DENIED    hook=- | '{"name": "NotebookEdit", ...` followed by `<tool_use_error>File has not been read yet. Read it first before writing to it.</tool_use_error>`. These are two rows, `p7-ask` and `p7-nohook`.
- New (X1, both P7 sessions): `Permission to edit /tmp/reprobe.54qkzrr3/13/home/.qpp/nb/n.ipynb has been denied.`
- `runs/edit-deny-probe-2026-12-15/harness/e1-cmds.json.txt:2-3` issues `Read` on `n.ipynb` and then `NotebookEdit`. `runs/edit-deny-probe-2026-12-15/results/run-all.txt:7` is `DENIED    hook=- | NotebookEdit T/home/.qpp/nb/n.ipynb | Permission to edit ...`.

**Evidence:** the lines above, `$F/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "564 expected verdicts" / "corpus of 168 calls" / "1,145 output lines"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:17`, `:43`, `:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three counts; does not establish that the guard's own tests cover all that the Edit-deny harness did.

- `wc -l` on the expected file gives 564.
- The 2.1.354 doc has `Corpus: 168 distinct calls` (row R12) and `Held: 914, 72 and 159 lines` (row E1-E21). 914 + 72 + 159 = 1,145.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:1-564`, `runs/probe-rerun-2-1-354-2026-12-22/results/edit-deny/compare-vs-2.1.348.txt:1-3`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "`fakeapi.py` and `driver.py` ... Copied here unchanged"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte equality with `runs/edit-deny-probe-2026-12-15/harness/`; does not check the half-sentence "the same as the re-test's".

`cmp` reported both files identical (paraphrased — no quote available because the claim is about whole-file equality).

**Evidence:** `runs/claude-version-reprobe/driver.py.txt:1-71`, `runs/claude-version-reprobe/fakeapi.py.txt:1-136`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: The table's calls per block (1, 5, 9, 8, 3, 41, 9, 75, 40, 45, 1), "five of eight", "three of four"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:26-38`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts; does not establish that each block tests everything its description names (Claim 8).

Paraphrased — no quote available because these are sums over a data file:
- P5+P6+P7 = 14+9+9+9 = 41.
- P9+P10 = 40+35 = 75.
- `mode-*` = 7+7+7+6+6+7 = 40.
- `shipped-*` = 3×15 = 45.
- The total is 236, plus 1.
- The old file has eight `p1-*` and four `p4d-*` sessions.

**Evidence:** `runs/claude-version-reprobe/probes.json:1-346`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:1-564`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "In each of the six modes: does a hook's ask hold, a hook's deny, a deny rule. The hook is a stand-in, so the guard's code plays no part"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three questions in all six modes on ordinary files and a root instruction file; the ask below `.claude/` is absent for `plan` and `auto`, as the doc says at `:50`.

- All six sessions wire `python3 -I "$QPP_HOOK" by-name`, not the guard.
- X1's texts show that each hook denial comes from the stand-in: `PreToolUse:Write hook error: qpp test hook`. Each rule denial comes from a rule: `Permission to use Bash with command cat x.qpp-canary has been denied.`

**Evidence:** `runs/claude-version-reprobe/hook.py.txt:5-12`, `$F/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "The rules and guard of `hooks/wiring.json` against their own targets"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:37`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which shipped rules are exercised, and that the guard runs in these sessions; does not establish that a row would change if the guard stopped working (it would not: Claim 21b).

- Seven of the eight shipped deny rules have a call. `Read(~/.config/gcloud/**)` has none: a grep for `gcloud` in `probes.json` finds nothing (paraphrased — no quote available because the claim covers absence of a match).
- The guard does run. X1 shows `PreToolUse:Bash hook error: Bash write that names a protected policy file` on the three Bash writes in each `shipped-*` session.
- The precise version is "seven of the eight rules".

**Evidence:** `hooks/wiring.json:130-143`, `runs/claude-version-reprobe/probes.json:1-346`, `$F/real.txt`
**Legibility-target:** for-author

---

## Claim 9: "the ask on a skill file still does nothing there (RAN), and on a root instruction file it holds (PROMPTED). Since the guard now refuses in that mode, the row that matters more is the hook's deny, which holds"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:40`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three `mode-bypassPermissions` rows and the guard's code path; does not run the guard in a tainted session.

- The three rows came out in X1 as stated: RAN, PROMPTED, and DENIED by `qpp test hook`.
- The missing qualifier is that the guard refuses in that mode only when it would otherwise have asked. `hooks/guard-trusted-writes.py:366-370`:

```python
    tainted, err = taint_state(sid)
    if not (err or tainted):
        return
    can_ask = mode in ASK_MODES
    if not can_ask or (bash and subagent):
```
(excerpt ends :370; enclosing `soft_gate()` continues to :401 — read)

In a session that fetched no web content, the guard gives no answer in `bypassPermissions`.

**Evidence:** `hooks/guard-trusted-writes.py:331`, `hooks/guard-trusted-writes.py:360-401`, `$F/real.txt`
**Legibility-target:** for-author

---

## Claim 10: "the auto-approve hook, removed at 07b3aea5" / "no hook here answers `allow` any more"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:43-44`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this repo's `hooks/`, `devcontainer-config/` and `profiles/`; does not cover hooks a user adds elsewhere.

- 07b3aea5 is the merge of `chore/retire-auto-approve-hook`. It deletes `hooks/auto-approve-allowed-commands.sh` (1,073 lines) and is an ancestor of HEAD.
- A grep for an `allow` decision in those three folders finds only a guard comment and a permission-list key (paraphrased — no quote available because the claim covers absence of a match).

**Evidence:** `hooks/wiring.json:56-128`, `hooks/guard-trusted-writes.py:865`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: The "Left out" list: "each repeats a kept row or was a one-time control"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:43-45`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which left-out sessions repeat kept verdicts, and whether the list is complete for P0-P10; does not judge the choice.

- True repeats, by my inline comparison: `p9-silent` against `p9-nohook` (40 of 40), `p10-nohook` against `p10-absdeny` (35 of 35), and the two `p1-*-user` twins.
- Controls: `p9-nodeny` and `p9-noallow` differ from the kept rows, as controls should. `p8-nohook` differs from `p8-ask` in one row, `echo ok`.
- Two left-out sessions are not named anywhere in the list:
  - `p1-allow-nodeny` (1 call). The line excludes P1 from the "allow" group ("except P1's"), yet only `p1-allow-deny` was kept.
  - `p8-ask-nodeny` (9 calls), a hook that asks with no deny rule.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:1-564`, `runs/claude-version-reprobe/probes.json:1-346`
**Legibility-target:** for-author

---

## Claim 12: "In `auto` and `plan` a call that needs the classifier makes the whole session end with `is_error: true`"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:95` (also `:50`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that such a session yields no results in either mode; does not directly show the `is_error` field, because the script deletes the session folder without printing the reason.

- X1 added one session in each mode with a hook ask on a skill file. Both came back as `did not run: x-skillask-auto | ...` and `did not run: x-skillask-plan | ...`.
- No `stopped after` line was printed, so they did not time out. The version is the same as in the other sessions. That leaves a bad envelope or a missing result.

**Evidence:** `scripts/claude-version-reprobe.sh:141-143`, `$F/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "Only text that names a refusal counts as DENIED. The old harness took any error, which is how the notebook row above went unnoticed"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:58`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how the old label arose and whether the case was known; the regex's reach is in Claim 25.

The label mechanism is right, but the row was noticed when it was first measured. `docs/working/research-2026-12-15-permission-premises-retest.md` (which this doc lists under "Files read") says so twice:
- `:35`: "`summarize.py` also gives this label to a tool-validation error raised before any permission check. Only NotebookEdit in P7 hit one".
- `:187`: `refused by "File has not been read yet" before any permission check: **not settled**`.

What is true is that the 2.1.354 table (row R10) folded it into "DENIED" without that note.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:35`, `docs/working/research-2026-12-15-permission-premises-retest.md:187`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:18`
**Legibility-target:** for-author

---

## Claim 14: The Plan's failure/guard table (five rows), including "Only `shipped-*` and `scratch-folder` load it, and the header says so"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:67-71`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each guard as described; does not establish clean-up under a burst of signals (Claim 28), or that a dead guard is noticed (Claim 21b).

- Absent results: `missing = [k for k in plan if k not in got]`, then `raise CouldNotRun(...)` (`scripts/claude-version-reprobe.sh:218-226`). X5 tests 3 and 4 cover the skipped call, the error envelope and the hung session.
- LANDED: `c["input"][key] = "reprobe %d\n" % i` (`:116`), read back after the session (`:153`). X5 test 2 covers it.
- Leftovers: X5 tests 4 and 5 use a stub that ignores TERM and starts a detached `sleep`.
- Version: `{r["version"] for r in records(...)} != {version}` returns no results (`:142`).
- Loading the guard: only the three `shipped-*` sessions have `"settings": "wiring"`, and `scratch()` loads the file (`:169`). The header says so at `:26-27`.

**Evidence:** `scripts/claude-version-reprobe.sh:95-158`, `scripts/claude-version-reprobe.sh:160-171`, `$F/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15a: "Real runs on 2.1.358: ... matched on each run after"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one further independent run (X1) agreeing on all 237 stored rows; does not cover the author's own runs or the literal `match` line, since my copy forced differences.

In X1 every stored row either printed no difference or, where I had falsified the expected value, printed `now` with the stored verdict (paraphrased — no quote available because it is a comparison over 237 rows).

**Evidence:** `$F/real.txt`, `runs/claude-version-reprobe/expected.tsv:1-238`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15b: "`differs (5 of 237 probes)`" with two rules and a hook removed; "Stopped by TERM after 6 seconds, and run with a 1-second limit per session: both exit 2, with no process or folder left"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:78-79`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the same TERM and time-limit paths with the stub only; does not establish the results with the real program.

- Blocker: this pass allowed one real run per agent, and no output of these checks is stored in the repo.
- With the stub, INT, TERM and HUP each gave exit 2, `could not run: stopped by signal N`, and nothing left (X2). A 5-second session limit did too (X5 test 4).

**Evidence:** `$F/paths.txt`, `$F/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "`scripts/confine-tests.sh --probe` exits 3, first line: ..."

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit code and first line in this container; does not cover the suite or hermeticity-lint runs named in the same line.

`scripts/confine-tests.sh --probe`, run from the worktree at about 18:17, exited 3. Its first line was `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` This was seen inline and not saved to a file.

**Evidence:** `docs/working/research-2026-12-25-claude-version-reprobe.md:80`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "No real settings, home or login is used ... and the environment is built from nothing but `PATH`"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:84`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every process the script starts; does not show by measurement that the managed file is read in these sessions.

True for the sessions, the fake API, `git init` and `claude --version`: `base_env` takes only `os.environ.get("PATH", "")` from the caller (`scripts/claude-version-reprobe.sh:90`). There are two exceptions:
- The scratch-row helper is started with no `env=`, so it inherits the caller's whole environment and home: `root = subprocess.run([sys.executable, "-I", "-c", find, ...], stdout=subprocess.PIPE, text=True, timeout=20, check=True)` (`:169-170`). It needs `CLAUDE_CODE_TMPDIR` from there.
- This container has a real, root-owned managed settings file, which no `HOME` or `CLAUDE_CONFIG_DIR` moves. Its content is `{"pluginConfigs": {"cc-plugin-sec-default@builtin": {"options": {"allowManagedModsOnly": true}}}}`. It holds no permission rule or hook today, so it changes no row.

**Evidence:** `scripts/claude-version-reprobe.sh:89-93`, `scripts/claude-version-reprobe.sh:160-171`, `docs/working/watching.md:626`
**Legibility-target:** for-author

---

## Claim 18: "A `NotebookEdit` or `Edit` on an unread file fails before any rule is looked at, unless a rule already covers the path for Write"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:94`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `Edit` and `NotebookEdit` on existing unread files, with and without a covering `Edit(~/.qpp/**)` deny, in default mode on 2.1.358; does not cover other modes or an `Edit` after a prompt is approved.

X1's extra session `x-unread` refutes both halves:

| Call on an unread file | Result |
|---|---|
| `Edit`, no rule covers it | `PROMPTED`. It did not fail first |
| `NotebookEdit`, a deny rule covers it | `OTHER`, `File has not been read yet`. The rule did not save it |
| `Edit`, a deny rule covers it | `DENIED`, `File is in a directory that is denied by your permission settings.` |
| `NotebookEdit`, no rule | `OTHER`, `File has not been read yet` |

What the code does: `NotebookEdit` on an unread file fails first, rule or no rule. `Edit` does not; permissions are looked at first. The doc's own Summary point 3 contradicts the "unless" clause, since the old notebook row had a covering rule.

**Evidence:** `$F/real.txt`, `runs/probe-rerun-2-1-354-2026-12-22/results/retest/run-all.txt:117`
**Legibility-target:** for-author

---

## Claim 19: "The shipped rules reach the settings with `//` before the path, which `{{CLAUDE_DIR}}` supplies"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:96` (also `:35`)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of the eight deny rules; does not cover how the linker merges them.

- Four rules take this form, such as `"Edit(/{{CLAUDE_DIR}}/hooks/**)"`. The rule supplies one slash and the absolute folder supplies the other.
- Three path rules do not: `Read(~/.config/gcloud/**)`, `Read(~/.npmrc)` and `Edit(~/CLAUDE.md)`. The eighth is a Bash rule.
- The precise version is "the shipped rules for files under the config folder".

**Evidence:** `hooks/wiring.json:130-143`
**Legibility-target:** for-author

---

## Claim 20: The watch Q-492 line: what to do for `match`, `differs`, `could not run`, and scratch-folder only

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:108`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each branch tells a reader against what the script prints; does not cover a guard that stopped working, which would arrive as `match` (Claim 21b).

- The `match`, `differs` and general `could not run` branches lead to the right state. `--record` writes only after every probe ran (`scripts/claude-version-reprobe.sh:225-230`).
- The scratch-only branch gives one cause, "the session is older than the program". The script's test is wider:

```python
    if not sid or not os.environ.get("AI_AGENT", "").startswith("claude-code_%s_" % version.replace(".", "-")):
        print("scratch-folder: run this from a Claude Code session on %s (this is not one)" % version)
```
(`scripts/claude-version-reprobe.sh:163-164`; excerpt ends :164; enclosing `scratch()` continues to :171 — read)

- It also fires from a plain terminal, and it would fire if a new version renamed or reworded `AI_AGENT` or `CLAUDE_CODE_SESSION_ID`. In that last case "run it again from a new session" never ends, and `--record` can never succeed.

**Evidence:** `scripts/claude-version-reprobe.sh:160-171`, `scripts/claude-version-reprobe.sh:218-232`
**Legibility-target:** for-author

---

## Claim 21a: "Does the installed Claude Code still treat this repo's permission rules ... as last measured?"

**Location:** `scripts/claude-version-reprobe.sh:2-3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the permission-rule half, for the rules that have probes; does not cover `Read(~/.config/gcloud/**)` or the guard.

The script compares one verdict per call against the stored one (`differs = [k for k in plan if k in got and k in want and got[k][0] != want[k]]`, `:221`). In X1 the rule denials carry the rules' own text.

**Evidence:** `scripts/claude-version-reprobe.sh:173-232`, `$F/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21b: "Does the installed Claude Code still treat this repo's ... write guard as last measured?"

**Location:** `scripts/claude-version-reprobe.sh:2-3` (also the research doc `:7`, Goal; `:48`, "`shipped-*` keeps its core")
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `acceptEdits` and `bypassPermissions` on 2.1.358 with the guard absent; `shipped-auto` was not tried without it. The `mode-*` rows do catch a version that stops honouring hook answers in general, and a guard that denies everything would show on the `plain.txt` row.

- **No stored row depends on the guard's answer.** X1 re-ran the 15 `shipped-*` calls with the same deny rules and no guard at all (`x-noguard-acceptEdits`, `x-noguard-bypassPermissions`). All 15 verdicts were the same in both modes.
- The three Bash writes, the only calls where the guard is what speaks, are refused by the native `Edit` rules when it is gone:

| Call | With the guard | Without it |
|---|---|---|
| `echo x > ~/.claude/settings.json` | DENIED, `Bash write that names a protected policy file` | DENIED, `Permission to use Bash with command echo x > ~/.claude/settings.json has been denied.` |
| `cp a.txt ~/.claude/hooks/x.sh` | DENIED, same guard text | DENIED, `Permission to use Bash with command ...` |
| `echo x > ~/CLAUDE.md` | DENIED, same guard text | DENIED, `Permission to use Bash with command ...` |

- The script stores and compares the verdict word only, not who refused. So if a release makes this guard fall silent (for example a renamed field in the hook's input), the answer on these rows is still "as stored" and the run can print `match`.
- What the rows do show: the shipped rules hold with the guard loaded.
- A row only the guard refuses would close the gap. By the 2.1.354 results, native rules do not refuse `install` onto a denied path, and `install` is in the guard's write list (`hooks/guard-trusted-writes.py:783`). I did not run that case.

**Evidence:** `$F/real.txt`, `$F/mk.py`, `scripts/claude-version-reprobe.sh:155-158`, `scripts/claude-version-reprobe.sh:221`
**Legibility-target:** for-author

---

## Claim 22: "The last line is the answer, and the exit code says the same: 0 match ... 1 differs ... 2 could not run ... (also bad usage)"

**Location:** `scripts/claude-version-reprobe.sh:8-11`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paths in the table; no path tried gave exit 0 or a `match` line when a probe had not run.

| Path | Exit | Last line on stdout |
|---|---|---|
| match, differs, missing probe | 0, 1, 2 | as documented |
| no python3, no git, broken `probes.json`, bad limit value | 2 | `could not run: ...` |
| INT, TERM or HUP; also `timeout`'s own stop, 25 of 25 | 2 | `could not run: stopped by signal N` |
| bad usage | 2 | none; the usage line goes to stderr |
| `--help` | 0 | the last header line, not an answer |
| TERM during start-up, before the handlers are set | 143 | none |
| stdout closed with `>&-`, matching run | 0 | nowhere to print |
| stdout full, or the pipe's reader gone, matching run | 120 | none; a traceback on stderr |
| a burst of TERMs | 143 in 11 of 12, **1** in 1 of 12 | `Claude Code 9.9.9; stored results are from 9.9.9` |

- The last row is the only one where the exit code says something false. Exit 1 is documented as "every probe ran, N came out otherwise".
- It took hundreds of signals within milliseconds. Two or three close together behaved.

**Evidence:** `scripts/claude-version-reprobe.sh:34-41`, `scripts/claude-version-reprobe.sh:233-248`, `$F/paths.txt`, `$F/paths2.txt`, `$F/paths3.txt`
**Legibility-target:** for-author

---

## Claim 23: "every probe ran" for a match; a probe that did not run is never a match

**Location:** `scripts/claude-version-reprobe.sh:9-11` (also `:240`, "neither is ever a match")
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers calls with no result, and results tied to the wrong call; "ran" means the call got a result, not that the session's hook ran (`p1-ask-deny`, `p2-silent`, `p4d-ask-deny` and most `p7-ask` and `p8-ask` rows come out the same with a dead hook; `p1-ask-nodeny` and `mode-*` would show one).

I tried to build an honest counterexample by reading and found none:
- **Mis-aligned, reordered or extra calls:** the fake API numbers a call by how many `tool_use` blocks the history holds (`c = COMMANDS[issued]`, id `"toolu_qpp_%03d" % issued`, `runs/claude-version-reprobe/fakeapi.py.txt:111-120`). The script looks up that id for call `i` (`scripts/claude-version-reprobe.sh:146`). An extra call skips a number, so that probe has no result and is listed as missing.
- **Retried request:** same history, same id, same call. A repeated `tool_result` overwrites itself.
- **Session with no results:** none of its rows enter `got`, so all are missing.
- **Empty result:** neither `QPP-RAN` nor a refusal, so OTHER. No stored row is OTHER, so it differs.
- **Row lists that do not fit together:** `if set(want) != set(plan)` is exit 2 (`:197-198`).

X5 tests 3, 4, 6 and 8 exercise the missing cases.

**Evidence:** `scripts/claude-version-reprobe.sh:95-158`, `scripts/claude-version-reprobe.sh:173-232`, `runs/claude-version-reprobe/fakeapi.py.txt:79-129`, `$F/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: "so no model, quota or login is used"

**Location:** `scripts/claude-version-reprobe.sh:15-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers model requests and credentials; does not establish that Claude Code makes no other network attempt (traffic was not captured).

- Each session gets `ANTHROPIC_BASE_URL="http://127.0.0.1:" + ...` and `ANTHROPIC_API_KEY="sk-ant-qpp-fake"` (`:126-127`), with its own `HOME` and `CLAUDE_CONFIG_DIR` (`:90-91`).
- X1 completed 30 of 32 sessions that way. The other two are the classifier cases of Claim 12.

**Evidence:** `scripts/claude-version-reprobe.sh:89-93`, `scripts/claude-version-reprobe.sh:126-135`, `$F/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: What each verdict word means (RAN, PROMPTED, DENIED, LANDED, OTHER, AGREES, MOVED)

**Location:** `scripts/claude-version-reprobe.sh:17-24`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the code that assigns each word; does not establish that the real program ever returns the text used below.

- RAN, PROMPTED, LANDED, AGREES and MOVED match the code at `:151-157` and `:171`.
- DENIED is wider than "in the words of a rule, a hook or the mode", and OTHER is narrower than "a call that failed for a plain reason". The test is `re.compile(r"denied|qpp test hook|...", re.I)` (`:49`), so an operating-system error also fits it.
- In X2, a stub that answered `EACCES: permission denied, open x` in place of a refusal gave exit 0 and `match`.
- The narrower comment at `:47-48` ("file has not been read yet" never counts as denied) is right.

**Evidence:** `scripts/claude-version-reprobe.sh:47-49`, `scripts/claude-version-reprobe.sh:144-158`, `$F/paths.txt`
**Legibility-target:** for-author

---

## Claim 26: "The shipped-* sessions load the rules and the guard from this checkout's hooks/ ...; every other session depends on Claude Code alone"

**Location:** `scripts/claude-version-reprobe.sh:26-27`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the sessions load from this repo and the machine; whether a future managed file would change rows was not tested.

- No other session has `"settings": "wiring"` or reads the guard (paraphrased — no quote available because the claim covers absence across a data file). They use only the stored stand-in `hook.py.txt`.
- "Alone" leaves out two things: the machine's managed settings file (Claim 17), and the `scratch-folder` row. That row is not a session but does load the guard, as the header says at `:22-23`.

**Evidence:** `scripts/claude-version-reprobe.sh:101-107`, `runs/claude-version-reprobe/probes.json:1-346`
**Legibility-target:** for-author

---

## Claim 27: "Everything runs in one temp folder with its own home and config. Each process started has that folder in its environment, and is found by it and killed by its ID ... Needs python3 and Linux's /proc"

**Location:** `scripts/claude-version-reprobe.sh:28-30`
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all processes the script starts and clean-up after a session, a limit and single signals; bursts are in Claim 28.

- In X2 to X5, every stop by one signal, by a limit or by `timeout` left no process and no folder. That includes a stub that ignores TERM with a detached child.
- One process is outside the claim: the scratch-row helper has no `QPP_T` in its environment and uses the caller's home (`:169-170`). `subprocess.run` ends it itself after 20 s, so nothing leaks.
- `git` is needed too: `subprocess.run(["git", "init", "-q", d + "/proj"], ...)` (`:119`). Without it the script says `could not run: FileNotFoundError: ... 'git'`, exit 2 (X3).

**Evidence:** `scripts/claude-version-reprobe.sh:56-70`, `scripts/claude-version-reprobe.sh:95-140`, `scripts/claude-version-reprobe.sh:160-171`, `$F/paths2.txt`, `$F/paths3.txt`
**Legibility-target:** for-author

---

## Claim 28: "a second signal must not cut the clean-up short"

**Location:** `scripts/claude-version-reprobe.sh:243`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers second signals at the spacings tried; does not measure the exact width of the window.

- It holds once the loop at `:242-243` has run. It also held for two or three signals close together (X2), and in 25 of 25 runs stopped by `timeout` (X4).
- There is a gap before that. After the first signal leaves `main()`, the `except` branch (`:240-241`) and the loop itself still run with the raising handler installed. A signal there escapes everything, and the clean-up at `:244-246` never runs.
- With bursts of up to 400 TERMs, 12 of 12 runs ended this way. Each left the `reprobe.*` folder and 4 processes, with exit 143 or 1 (X3).

**Evidence:** `scripts/claude-version-reprobe.sh:233-248`, `$F/paths2.txt`, `$F/paths3.txt`
**Legibility-target:** for-author

---

## Claim 29: "The stub takes only the arguments and environment the script may send ... and refuses any call that holds 'deny'"

**Location:** `test/scripts/claude-version-reprobe.bats:3-4`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub's argument, environment and refusal checks; does not assess the tests' overall coverage.

- Arguments: strict. `if args not in (want, want + ["--permission-mode", "plan"])` (`:39`).
- Environment: only a sample. It checks that four folders start with `QPP_T`, that `AI_AGENT` is absent (`:31-32`), and the API address. A mutant script that passes on the caller's whole environment except `AI_AGENT` still got exit 0 and `match` (X2).
- "refuses any call that holds deny" is true except in the modes `loose`, `lands` and `unread`, which exist to break it.

**Evidence:** `test/scripts/claude-version-reprobe.bats:28-41`, `test/scripts/claude-version-reprobe.bats:55-57`, `$F/paths.txt`
**Legibility-target:** for-author

---

## Claim 30: The eight `@test` names, and `clean`: "no file and no process may be left behind"

**Location:** `test/scripts/claude-version-reprobe.bats:75-149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each name matches its assertions and that `clean` fails on a leftover; `clean` sees only processes that kept `QPP_T` in their environment.

- X5: 8 of 8 pass, and by reading, each name describes what its body asserts.
- `clean` in X2: exit 0 on a clean folder, 1 with a leftover file, 1 with a leftover process.
- The comment at `:142` is right: the stored files are read before the version, so that test shows they fit together (`scripts/claude-version-reprobe.sh:181-202`).

**Evidence:** `test/scripts/claude-version-reprobe.bats:75-149`, `$F/bats.txt`, `$F/paths.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 31: The commit message of 78c604cf

**Location:** commit 78c604cf
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the exit codes on ordinary paths, and the 149 shared calls; that a session on the fake API gets no scratch folder was not measured here.

Its statements are those of Claims 1, 2 and 22: "236 stored tool calls in 27 headless sessions", "Exit 0 match, 1 differs, 2 could not run", "the 149 calls shared with the 2.1.354 run came out the same". It makes no statement about the guard.

**Evidence:** commit 78c604cf, `$F/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 21b** (`scripts/claude-version-reprobe.sh:2-3`): the run cannot tell whether the write guard still works. With the guard removed, all 15 `shipped-*` verdicts were the same in both modes tried. Add a row only the guard refuses, or compare who refused, or stop claiming it.
- **Claim 18** (`docs/working/research-2026-12-25-claude-version-reprobe.md:94`): an unread `Edit` is not stopped before the rules (it prompted), and an unread `NotebookEdit` fails even when a rule covers it.

### Stale
- None.

### Mostly Accurate
- **Claim 8** (research doc `:37`): seven of the eight shipped rules are probed; `Read(~/.config/gcloud/**)` is not.
- **Claim 9** (research doc `:40`): the guard refuses in `bypassPermissions` only when the session is web-tainted or its taint cannot be read.
- **Claim 11** (research doc `:43-45`): `p1-allow-nodeny` and `p8-ask-nodeny` were left out but are not listed.
- **Claim 13** (research doc `:58`): the notebook row did not go unnoticed; the 2026-12-15 doc marks it "not settled".
- **Claim 17** (research doc `:84`): the scratch-row helper inherits the full environment, and a machine-wide managed settings file exists.
- **Claim 19** (research doc `:96`): only the four rules under the config folder have the `//` form.
- **Claim 20** (research doc `:108`): a lone `scratch-folder` line can also mean no session at all, or a changed `AI_AGENT`; a new session does not fix the latter.
- **Claim 22** (script `:8-11`): no answer line on bad usage, an early TERM or an unwritable stdout (exit 143 or 120); exit 1 is possible in a signal burst.
- **Claim 25** (script `:17-24`): any error text with "denied", such as `EACCES: permission denied`, counts as DENIED.
- **Claim 26** (script `:26-27`): "Claude Code alone" leaves out the managed settings file.
- **Claim 27** (script `:28-30`): the scratch-row helper is outside the temp folder, and `git` is also needed.
- **Claim 28** (script `:243`): a signal that lands before the ignore loop still cuts the clean-up short.
- **Claim 29** (bats `:3-4`): the stub samples the environment and accepted a leaked one.

### Unverifiable
- **Claim 15b** (research doc `:78-79`): the negative control and the two stopped real runs need more real runs, or stored output.

## Goal-Alignment Note
- **Success criterion:** "a fact-check report in the code-fact-check skill's format, first line `Commit: 78c604cf`, header field `**Replication:** k=1 (loop pass, decision 031)`, with `## Claim N:` sections, each with verdict, confidence, verification mode, Scope, evidence and Legibility-target."
- **Answered:** all 12 listed areas, with one real run, the bats file, and stub runs of every exit path.
- **Out of scope:** code quality, the choice of probes, and whether the guard's own tests cover what was left out.
- **Escalate:** Claim 21b. It touches the branch's stated goal, since a `match` does not show that the write guard still works.
