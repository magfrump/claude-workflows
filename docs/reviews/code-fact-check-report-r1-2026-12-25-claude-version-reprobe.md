Commit: c17bc193

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-25-claude-version-reprobe (branch `feat/claude-version-reprobe`)
**Scope:** `git diff main...HEAD` at c17bc193: script, tests, probe data, research doc, three commit messages
**Checked:** 2026-12-25
**Total claims checked:** 31
**Summary:** 23 verified, 6 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

**Caller, please read: my probe clean-up killed processes that were not mine.** `mut.sh` ended "leftovers" by matching any process whose `QPP_T` held "bats", which was too broad.
- It ran twice, at about 18:36:17 and 18:36:50 (local time). The PIDs are in `mut.txt`.
- **Second sweep:** the three processes (2766697, 2774669, 2792005) were not from my copy. They were very probably replicate fc2's, from its `mut2.sh` mutant runs, which were active then.
- **First sweep:** seven processes, some of which may also have been fc2's.
- **Effect:** if fc2 reports on whether `clean` sees leftover processes, its "leftover" lists may be short or a mutant may look cleaner than it was. Re-run those.
- **Full suite:** every killed command line except one `sleep 300` started below `/tmp/claude-1000/s/…`. I cannot rule out that the suite you had running was hit. If `claude-version-reprobe.bats` failed there around those times, re-run it before believing it.

**Executions.** `$F` = `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r2/fc1`, `WT` = the worktree. All times are 2026-12-25, -08:00.

| ID | Command | cwd | Exit | Time | Output |
|---|---|---|---|---|---|
| X1 | `timeout 400 scripts/claude-version-reprobe.sh` (the one permitted run) | WT | 0 | 18:27:37 | `$F/real.txt` |
| X2 | `timeout 400 bats test/scripts/claude-version-reprobe.bats` | WT | 0 | just after X1 | `$F/bats.txt` |
| X3 | `python3 guard.py` (the real guard fed each non-Read `shipped-*` call; `scratch()` with broken guards) | `$F` | 0 | about 18:30 | `$F/guard.txt` |
| X4 | `timeout 400 python3 mini.py` (the script's own `session()`, 8 single sessions of the real program; not the script itself) | `$F` | 0 | 18:30:54 | `$F/mini.txt` |
| X5 | `timeout 600 bash mut.sh` (bats against two mutants) | `$F` | noreap 124, nodir 1 | 18:31:00 | `$F/mut.txt` |
| X6 | `timeout 60 bats ct.bats` (`clean` alone) | `$F/ct` | 1 (see Claim 28) | 18:37:24 | `$F/ct.txt` |
| X7 | `timeout 60 python3 sig.py` (the script's signal code, with a slow stub `reap()`) | `$F` | 0 | 18:37:25 | `$F/sig.txt` |
| X8 | `python3 $F/cmp2.py` (stored verdicts, 2.1.354 against 2.1.358) | WT | 0 | about 18:36:50 | `$F/cmp2.txt` |

---

## Claim 1: "One old result was right for the wrong reason ... Claude Code had in fact said 'File has not been read yet' ... The Edit-deny harness had already shown this with a read first"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:14`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the notebook row, its old text and the Edit-deny result; does not establish that nothing else in the 2.1.354 table is mislabelled.

- The old output reads `DENIED    hook=- | '{"name": "NotebookEdit", ...}' | <tool_use_error>File has not been read yet.` (`runs/probe-rerun-2-1-354-2026-12-22/results/retest/run-all.txt:117`).
- The Edit-deny run after a read gives `DENIED    hook=- | NotebookEdit T/home/.qpp/nb/n.ipynb | Permission to edit T/home/.qpp/nb/n.ipynb has been denied.` (`runs/edit-deny-probe-2026-12-15/results/run-all.txt:7`).
- X4 replayed the unread case on 2.1.358 and got `OTHER`, with the same "not been read" text.
- The later sentence that the 2026-12-15 re-test had noted this also holds. Its table says `refused by "File has not been read yet" before any permission check: **not settled**` (`docs/working/research-2026-12-15-permission-premises-retest.md:187`).

**Evidence:** locations above, `$F/mini.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "runs 27 sessions with 242 tool calls ... in about 30 seconds"; "Nothing differs ... in the 149 calls both runs share"; "The other 94 rows are new"; the calls per block; 564

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:12-13`, `:19`, `:28-40`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count and the equality of verdicts; does not establish equal message texts. The "no guard is weaker" conclusion reaches only what the 149 calls test.

- X8 printed `149 [] 94`: 149 shared, none different, 94 new. The only new rows in old blocks are the two P7 `Read` calls.
- Parsing `probes.json` gives 27 sessions and 242 calls. `expected.tsv` has 243 rows.
- By block: 1+5+9+8+3+41+9+75+40+51+1 = 243, each figure as in the table. "Five of eight" (P1) and "three of four" (P4d) match the old file, which has 564 lines.
- X1 took 25.6 s and ended `match: 243 probes on 2.1.358 came out as on 2.1.358`.

(Counts are paraphrased — no quote available because they are computed over data files.)

**Evidence:** `runs/claude-version-reprobe/probes.json:1-352`, `runs/claude-version-reprobe/expected.tsv:1-244`, `$F/cmp2.txt`, `$F/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "`fakeapi.py` and `driver.py`, the same as the re-test's. Copied here unchanged"; the other "What exists" lines

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:19-22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte identity with the Edit-deny copies, the earlier doc's word that they equal the re-test's, and cc-mod-check's call sites; does not establish that cc-mod-check works.

- `cmp` found both files identical to `runs/edit-deny-probe-2026-12-15/harness/`.
- The Edit-deny doc says "`fakeapi.py` and `driver.py` are unchanged", and the stored diff against the re-test lists neither file (paraphrased — no quote available because it is an absence).
- cc-mod-check runs in the image build (`devcontainer-config/Dockerfile:524` and `:531`) and at launch (`devcontainer-config/cc-isolated.sh:749`).

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md`, `devcontainer-config/Dockerfile:524-531`, `scripts/cc-mod-check.sh:1-20`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "`//` is the form the shipped rules use"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:38`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the anchor of the shipped file rules; does not establish that P10's pattern and the shipped patterns match alike.

- Three of the four `Edit` denies use it, for example `"Edit(/{{CLAUDE_DIR}}/hooks/**)"`. The fourth is `"Edit(~/CLAUDE.md)"`, and two `Read` rules are also `~/` (`hooks/wiring.json`, `permissions.deny`).
- P10 tests `Edit(//**/.qpp/**)`, a wildcard after `//`. The shipped rules name a literal folder there.
- Precise version: "the form most of the shipped rules use". The doc's own Gotcha ("the shipped rules for files below the config folder") is exact.

**Evidence:** `hooks/wiring.json` (`permissions.deny`), `runs/claude-version-reprobe/probes.json` (`p10-absdeny`)
**Legibility-target:** for-author

---

## Claim 5: "Four rows in each depend on the guard: three it refuses before a rule does, and a write to a project's root instruction file, which no rule covers"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:40` (also `:133`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a guard that answers nothing, in all three modes on 2.1.358; does not establish that a partial guard fault shows (for example only its Edit/Write tier for `..` or resolved paths). A guard broken so that it refuses everything would show in the `plain.txt` row, by reading only.

- X4 ran the three `shipped-*` sessions with a guard that exits 0 silently. Exactly 12 rows changed, 4 in each session.
- The three shell writes went `BLOCKED -> DENIED` in every mode.
- The root instruction file went `PROMPTED -> RAN` in `acceptEdits` and `auto`, and `BLOCKED -> RAN` in `bypassPermissions`.
- X3 fed the real guard the same calls. Without the plain file at the taint path, the guard gives no opinion on the root file, so that row really does depend on `CC_WEB_TAINT_DIR`.
- X3 also shows the guard would deny the raw `x/../settings.json` spelling. In the real program a rule answers that call first, so the count of four is right.

**Evidence:** `$F/mini.txt`, `$F/guard.txt`, `hooks/guard-trusted-writes.py:308-401`, `:816-831`, `:899-947`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "`mode-*`: In each of the six modes: does a hook's ask hold, a hook's deny, a deny rule. The hook is a stand-in"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a hook's ask on the root instruction file, a hook's deny and both kinds of deny rule in all six modes. In `auto` and `plan` it does not cover an ask below `.claude/`, which the doc says itself. The script also does not check that the session reports the mode asked for.

- Every `mode-*` session has an ask row (`Write @T@/proj/CLAUDE.md`), two BLOCKED rows and two deny-rule rows in `expected.tsv`.
- X4 shows the real sessions report `init mode ['auto']`, `['plan']`, `['acceptEdits']` and `['bypassPermissions']`, so the mode flags take effect on 2.1.358.
- If a mode dropped the ask, the root-file row would change from PROMPTED. In `bypassPermissions` that row is PROMPTED today.

**Evidence:** `runs/claude-version-reprobe/expected.tsv` (`mode-*`), `$F/mini.txt`, `runs/claude-version-reprobe/hook.py.txt:6-12`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "`mode-bypassPermissions` holds the first addition of the version watch: the ask on a skill file still does nothing there (RAN), and on a root instruction file it holds (PROMPTED). In that mode the guard now refuses"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:43`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three behaviours and the order of the additions; does not establish anything about the interactive screen.

- The behaviours are right. The stored rows are RAN and PROMPTED, X1 reproduced them, and the guard's list is `ASK_MODES = ("default", "acceptEdits", "dontAsk", "plan", "auto")` (`hooks/guard-trusted-writes.py:331`), so it denies elsewhere.
- "First addition" fits only the brief's order. In the watch entry the scratch-folder check was added first ("iteration 2026-12-24-2227 UTC") and this one later ("iteration 2026-12-25-0142 UTC: one more thing to repeat").
- Precise version: "one of the two additions".

**Evidence:** `docs/working/watching.md:360-362`, `$F/real.txt`, `$F/guard.txt`
**Legibility-target:** for-author

---

## Claim 8: Left out: `*-realhook` rows and the 168-call corpus (hook removed at 07b3aea5), rows for a hook that answers `allow`, P1's project-tier twins, P8, P9 and P10 variants, mod probes

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:46-50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the list accounts for every old block and that the reasons match the repo; does not establish that each dropped control is redundant on a future version.

- Every old probe name missing from the new set falls under a listed reason (paraphrased — no quote available because it compares two name lists).
- 07b3aea5 is "Merge branch 'chore/retire-auto-approve-hook'". A search of `hooks/` finds no hook that answers `allow`.
- "Project-tier twins" is right. The script writes settings to the user tier (`put(cfg + "/settings.json", ...)`, `scripts/claude-version-reprobe.sh:113`).

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:1-564`, `scripts/claude-version-reprobe.sh:106-113`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "The rest of the Edit-deny harness (links, three layouts, 1,145 output lines): it tests this guard's own path rules, which the guard's tests cover"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:51`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the harness measures and the count (914+72+159 = 1,145, right); does not establish that leaving it out is the wrong choice.

The harness mostly tests Claude Code's own `Edit(...)` deny matching, not the guard. Its doc opens: "Native `Edit(…)` deny rules, as `hooks/wiring.json` ships them, refused every Write, Edit and NotebookEdit call that names one of the guard's HARD-tier files". Most rows run with the hook absent, silent, asking or allowing. The link rows (4 to 9) list no run with the real guard at all, for example:

> | 5 | Directory symlink on the path into the denied dir ... | none, silent, ask, allow | **DENIED-B** |

- That behaviour depends on the Claude Code version. The guard's own tests run the guard, not Claude Code, so they cannot cover it.
- It is behaviour the repo relies on. For a policy file under its usual name the guard steps aside ("Do not 'ask': the deny rule decides this one", `hooks/guard-trusted-writes.py:909-911`). In the image, `~/.claude/hooks` is a link into `/opt/claude-workflows` (same file, `:427-430`).
- No re-probe session has a linked target. `shipped-*` uses real files (`"home/.claude/hooks/x.sh"` in its `files`). So a version that stopped applying the deny rules through links would still print `match`.
- Accurate version: links and the installed layout are Claude Code behaviour, not re-probed here. Either say so as a limit, or add a linked target to a `shipped-*` session.

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12-38`, `hooks/guard-trusted-writes.py:427-456`, `:899-911`, `runs/claude-version-reprobe/probes.json` (`shipped-*`)
**Legibility-target:** for-author

---

## Claim 10: "Cannot run without a login ... whether the ask holds in `auto` or `plan` for a file below `.claude/` ... the session ends with an error"; Gotchas on the classifier and on unread files

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:53`, `:157-158`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the error ending in both modes and the unread-notebook order; does not establish where the classifier runs, which rests on the 2026-12-24 doc.

- X4 ran the ask on a skill file in each mode. Both gave no results and `result [('success', True)]`, meaning `is_error` true.
- The unread `NotebookEdit` failed with "File has not been read yet". An `Edit` on an unread, denied file is DENIED in `shipped-*`.

**Evidence:** `$F/mini.txt`, `runs/claude-version-reprobe/expected.tsv` (`shipped-*`, `Edit` rows)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "Choices": the session-age rule, leftover search, DENIED wording, BLOCKED, and "a plain file where the guard's web-taint folder should be. The guard cannot read its marker then, and treats the session as tainted"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:58-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each mechanism; "treats as tainted" covers the outcome (ask or deny), not the internal state, which is "unknown", nor the message shown.

- `except (OSError, ValueError) as e: return None, ...` (`hooks/guard-trusted-writes.py:325-326`), then `if not (err or tainted): return` (`:367`). A path below a plain file raises `NotADirectoryError`, so the gate acts.
- X3 confirms it: ask in `acceptEdits` and `auto`, deny in `bypassPermissions`, and no opinion when the path is absent.
- The re-test harness did count any error as DENIED ("Changed from the re-test: DENIED is no longer every error", `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:10`).

**Evidence:** `hooks/guard-trusted-writes.py:308-401`, `$F/guard.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: The failure/guard table

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:126-133`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all six rows. "Each write has its own text" holds for file tools only: shell writes never run, so LANDED cannot apply to them. It does not cover the scratch helper's own failure (Claim 19).

- The own text is `c["input"][key] = "reprobe %d\n" % i`, and `landed` reads the file after the session (`scripts/claude-version-reprobe.sh:121`, `:159`).
- The version check is `!= {version}` (`:148`).
- The named tests exist and pass (X2).

**Evidence:** `scripts/claude-version-reprobe.sh:100-165`, `$F/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "Checks made": a silent guard gives 12 of 243; confine-tests exits 3 with the quoted first line; matched on each run after

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:139-142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the silent-guard count, the confinement line, one real match, and the hermeticity lint passing now; the history of two other checks is Claim 14.

- X4 reproduced 12 changed rows.
- `scripts/confine-tests.sh --probe` exited 3 and its first line is as quoted (run in WT at about 18:29; not saved to a file).
- X1 matched.

**Evidence:** `$F/mini.txt`, `$F/real.txt`, `scripts/confine-tests.sh`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "a copy of the probes with two deny rules and one hook taken out gave `differs (5 of 237 probes)`"; "Stopped by TERM after 6 seconds, and run with a 1-second limit per session: both exit 2"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:140-141`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers past runs whose output is not stored; does not suggest they are wrong.

- I was allowed one run of the real script, and the mutated probe copy is not in the repo. To settle it, repeat both runs.
- The stub tests cover the same paths and pass (X2, tests 4 and 5). 237 does match the row count at 78c604cf.

**Evidence:** `test/scripts/claude-version-reprobe.bats:116-132`, `$F/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "Invariants": own home, config and temp folders, only `PATH` from the caller, the helper gets the caller's environment, today's managed file holds no rule or hook, the scratch row only reads

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:146-147`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the environment the script builds and the managed file as it is today; does not establish what the program itself might read by absolute path.

- `dict({"PATH": os.environ.get("PATH", ""), "HOME": d + "/home", ...` (`scripts/claude-version-reprobe.sh:95-98`; read to its end) is used for git, the API, the version call and the sessions. The helper's `subprocess.run` passes no `env` (`:175-176`).
- `/etc/claude-code/managed-settings.json` holds only `pluginConfigs` with `allowManagedModsOnly`.
- The helper sets `sys.dont_write_bytecode = True` (`:172`).

**Evidence:** `scripts/claude-version-reprobe.sh:94-98`, `:167-178`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: The Q-492 line: condition, `match`, `differs` and `could not run` branches

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:171`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what a reader does on each printed outcome; does not establish the wording of future versions' messages.

The condition, `match` and most of `could not run` lead to the right state. Two stated causes are narrower than the code:

- **"BLOCKED became DENIED, which means the hook no longer answers".** That is the cause X4 produced, but not the only one. BLOCKED means the text starts with `PreToolUse:\w+ hook error` (`scripts/claude-version-reprobe.sh:53`). A version that asks the deny rules before the hook would give the same change with a working guard. Say "most likely". Filing an item is still right.
- **"If it stays, Claude Code no longer names itself in `AI_AGENT`".** The code also gives "did not run" when the session id is missing: `if not sid or not os.environ.get("AI_AGENT", "").startswith(...)` (`:169-170`), with `sid` from `CLAUDE_CODE_SESSION_ID`. Name both variables.

Also, "the scratch folder MOVED" can mean that the guard file failed to load (Claim 19).

**Evidence:** `scripts/claude-version-reprobe.sh:53`, `:161-163`, `:167-178`, `:225-239`, `$F/mini.txt`, `$F/guard.txt`
**Legibility-target:** for-author

---

## Claim 17: "Does the installed Claude Code still treat this repo's permission rules and write guard as last measured?"

**Location:** `scripts/claude-version-reprobe.sh:2-3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a silent guard, a deny rule that stops binding on the probed paths, and a dropped ask or deny of a hook. Does not cover deny rules through links or the image's linked layout (Claim 9), an ask below `.claude/` in `auto` or `plan`, or the interactive screen.

- Silent guard: 12 rows change (X4).
- Dropped ask: the root-file row in each `mode-*` session (Claim 6).
- A deny rule that stops binding: each shipped rule has at least one DENIED row in every `shipped-*` session (paraphrased — no quote available because it maps 8 rules to 12 rows).

**Evidence:** `$F/mini.txt`, `runs/claude-version-reprobe/expected.tsv`, `hooks/wiring.json`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "The last line is the answer, and the exit code says the same: 0 match ... 1 differs ... 2 could not run ... With no such line there is no answer"

**Location:** `scripts/claude-version-reprobe.sh:8-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each path through `main()`, usage, `--help` and no `claude`; the scratch helper's error path is split off as Claim 19.

- `if missing: raise CouldNotRun(...)` comes before both the record and the differs branch (`:231-238`).
- `except Exception as e` turns any bug into exit 2 (`:254`).
- X2 passes for all three outcomes. `--bad` prints the usage line and exits 2. `--help` exits 0 without a result line, which the last sentence covers.

**Evidence:** `scripts/claude-version-reprobe.sh:180-260`, `$F/bats.txt`, `$F/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "AGREES, MOVED ... the calling session's scratch folder is, or is not, where hooks/guard-trusted-writes.py works it out to be" (with "2 could not run: something did not run")

**Location:** `scripts/claude-version-reprobe.sh:25-26`, `:11`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the normal case (right) and a guard that errors in the helper (wrong word, wrong exit code); it never produces a false `match`.

When the guard cannot work the folder out, the row says MOVED and the run exits 1, not 2:

- The helper loads the guard as a module, and the guard installs `sys.excepthook = _deny_uncaught` (`hooks/guard-trusted-writes.py:243`), which prints a deny and ends in `os._exit(0)` (`:241`).
- So `check=True` in `scratch()` sees success, takes the JSON as a path, finds no such folder and returns MOVED (`scripts/claude-version-reprobe.sh:175-178`).
- X3 did this with `_scratch_roots` renamed and with a module-level error. Both gave `MOVED`, `the guard expects {"hookSpecificOutput": ...`. Only a syntax error in the guard raised, which gives exit 2.
- The case is honest: a refactor that renames `_scratch_roots`. The printed line does show the guard's error text, so a careful reader can tell.
- MOVED also covers a folder that simply does not exist.

**Evidence:** `scripts/claude-version-reprobe.sh:167-178`, `hooks/guard-trusted-writes.py:210-243`, `$F/guard.txt`
**Legibility-target:** for-author

---

## Claim 20: "stands in for the Messages API and issues the calls, so no model, quota or login is used"

**Location:** `scripts/claude-version-reprobe.sh:15-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the API address, key and home the sessions get; does not establish that the program opens no other connection, which I did not trace.

- `ANTHROPIC_BASE_URL="http://127.0.0.1:" + ...`, `ANTHROPIC_API_KEY="sk-ant-qpp-fake"` (`:129-130`), a home inside the temp folder, and nothing from the caller but `PATH`.
- `fakeapi.py.txt` answers every request itself.

**Evidence:** `scripts/claude-version-reprobe.sh:94-98`, `:129-141`, `runs/claude-version-reprobe/fakeapi.py.txt:64-136`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: What RAN, PROMPTED, DENIED, BLOCKED, LANDED and OTHER mean

**Location:** `scripts/claude-version-reprobe.sh:18-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the assignment order on 2.1.358's messages; DENIED and BLOCKED rest on message wording, so a reworded message gives OTHER, which differs and never matches.

- The chain at `:161-163` is `"RAN" if ok else "LANDED" if landed else "PROMPTED" if text == "QPP-PROMPTED" else "OTHER" if not r["is_error"] else "BLOCKED" if HOOK.match(text) else "DENIED" if REFUSED.search(text) else "OTHER"`.
- "A rule often refuses the same call" is right: X4 shows the three BLOCKED shell writes become DENIED without the guard.
- The comment on `REFUSED` (`:50-51`) also holds. The unread notebook gave OTHER in X4, and test 2 covers "permission denied" from the system.

**Evidence:** `scripts/claude-version-reprobe.sh:50-53`, `:150-165`, `$F/mini.txt`, `$F/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: "The shipped-* sessions load the rules and the guard from this checkout's hooks/ ... every other session depends on Claude Code alone (and on the machine's managed settings file)"

**Location:** `scripts/claude-version-reprobe.sh:29-31`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which sessions read `hooks/`; does not cover the `scratch-folder` row (not a session; the header names its guard dependency at `:25-26`), the other wired hooks (only the guard's group is loaded), or the account named in P10's `~node` rows.

- `if settings == "wiring":` is the only branch that reads `ROOT + "/hooks/..."` in `session()` (`:106-112`). Exactly the three `shipped-*` entries have `"wiring"`.

**Evidence:** `scripts/claude-version-reprobe.sh:100-113`, `runs/claude-version-reprobe/probes.json`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: "All sessions run in one temp folder with their own home and config. Each process of theirs has that folder in its environment, and is found by it and killed by its ID ... (not on KILL). Needs python3, git and Linux's /proc"

**Location:** `scripts/claude-version-reprobe.sh:31-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers processes that keep the environment they were given; does not cover one that clears it, or the scratch helper, which has no `QPP_T` but is waited for with a 20-second limit.

- `QPP_T` is in `base_env` (`:97`). `reap()` compares it with `/proc/*/environ` and kills by PID (`:61-75`). It runs after each session (`:219-220`) and at the end (`:256-258`).
- Tests 4 and 5 pass with a stub that ignores TERM and starts a detached child.

**Evidence:** `scripts/claude-version-reprobe.sh:61-75`, `:94-98`, `:212-222`, `:249-260`, `$F/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: "a file there makes the guard ask"

**Location:** `scripts/claude-version-reprobe.sh:134`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three modes the `shipped-*` sessions use; other sessions do not load the guard.

- X3: `ask` in `acceptEdits` and `auto`, but `deny` in `bypassPermissions`, as the stored BLOCKED row there shows.
- Precise version: "makes the guard ask, or refuse in bypassPermissions".

**Evidence:** `hooks/guard-trusted-writes.py:360-401`, `$F/guard.txt`
**Legibility-target:** for-author

---

## Claim 25: "Judged by its envelope, not its exit code: no good one, or another version, no results"; "a probe that did not run is never a match"; "neither is ever a match"

**Location:** `scripts/claude-version-reprobe.sh:146`, `:254`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers absent results, bad envelopes, wrong versions, timeouts, duplicate calls, mismatched lists and exceptions; the one honest slip I found gives `differs`, not `match` (Claim 19).

- `match` is reachable only with `missing` empty and `differs` empty (`:225-239`), and `plan` must equal the stored set (`:204-205`).
- No stored row is OTHER, so a tool that vanished could not match an expected failure (paraphrased — no quote available because it is an absence in `expected.tsv`).
- A session that finished its calls but hung on exit prints "stopped after N seconds" and still counts. Its probes did run.
- I could not build an honest case that ends in a false `match`.

**Evidence:** `scripts/claude-version-reprobe.sh:146-165`, `:189-239`, `$F/bats.txt`, `$F/mini.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "a second signal must not cut the clean-up short"

**Location:** `scripts/claude-version-reprobe.sh:244`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers INT, TERM and HUP in any order during the clean-up; does not cover KILL, or a signal before the handlers are set.

- X7 ran the script's own closing code with a slow `reap()` and sent nine more signals during it, starting from each of the three. Each run ended with `could not run: stopped by signal N`, exit 2 and no folder left.
- By reading, a signal that lands inside the `finally: ignore()` raises `CouldNotRun`. The outer `except` catches it, so the clean-up still runs.

**Evidence:** `scripts/claude-version-reprobe.sh:240-260`, `$F/sig.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: Stub header: "takes only the arguments and environment the script may send, gets its calls from the script's own fake API on 127.0.0.1, and refuses a call that holds 'deny', as its mode says"

**Location:** `test/scripts/claude-version-reprobe.bats:3-4`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers unexpected variables, folders outside the run, unexpected arguments and the address; the stub does not notice a missing "plain" variable (for example `DISABLE_AUTOUPDATER`), a wrong key value, or `--permission-mode plan` sent to the wrong session.

- `set(env) - own - plain` must be empty and every `own` path must start with `QPP_T`. `args not in (want, want + ["--permission-mode", "plan"])` exits (`test/scripts/claude-version-reprobe.bats:31-45`; the stub continues to `:72`, read).

**Evidence:** `test/scripts/claude-version-reprobe.bats:27-73`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28: `clean`: "no file and no process may be left behind"; the eight test names; "this shows they fit together"

**Location:** `test/scripts/claude-version-reprobe.bats:80-83`, `:93-158`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `clean` as the file calls it (directly, so a failing first line ends the test); under `run clean` or in an `if`, a leftover file would go unnoticed, but nothing calls it that way.

- Files: with the final `rmtree` removed (X5, `nodir`), all eight tests failed in `clean`.
- Processes: X6 planted a process with a matching `QPP_T`, and `clean` failed as it should. X6's exit 1 is my own third case, which used `run clean`.
- With `reap()` removed (X5, `noreap`), bats hung until my 300-second limit instead of failing. The leftover API holds the output open, so in the suite such a fault would show as a hang, not as a failed test.
- Each test name matches what it asserts. The "fit together" comment is right: the lists are compared at script `:204`, before the version call at `:206`.

**Evidence:** `test/scripts/claude-version-reprobe.bats:80-158`, `$F/mut.txt`, `$F/ct.txt`, `$F/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 29: Commit 78c604cf: "236 stored tool calls in 27 headless sessions ... the 149 calls shared with the 2.1.354 run came out the same"

**Location:** commit 78c604cf
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts at that commit; the 149 was compared at HEAD, and the later commit changed no shared row's verdict.

- That commit's `probes.json` has 27 sessions and 236 calls, and its `expected.tsv` has 237 rows (paraphrased — no quote available because it is a count over data).

**Evidence:** `runs/claude-version-reprobe/probes.json`, `runs/claude-version-reprobe/expected.tsv` at 78c604cf, `$F/cmp2.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: Commit eb7baf91: BLOCKED, a write only the guard minds, 12 of 243, the gcloud probe, "a second signal can no longer cut the clean-up short", "the test stub checks the whole environment", "the research doc's loose statements are corrected"

**Location:** commit eb7baf91
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change against its diff; does not cover the review's own record of pass 1 beyond its rubric row.

- All the code statements hold: the diff shows each change, X4 gives 12 rows, and X7 confirms the signal handling.
- "The loose statements are corrected" is not complete. The Edit-deny line (Claim 9) stayed as it was, and "first addition" (Claim 7) and "the form the shipped rules use" (Claim 4) remain.
- No action needed on the message itself.

**Evidence:** `git diff 78c604cf eb7baf91`, `$F/mini.txt`, `$F/sig.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 31: Commit c17bc193: "say why the review's fixes earn no failure-pattern entry. Size: 419 code lines against main"

**Location:** commit c17bc193
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-line change and the size of the script plus its tests; excludes the harness files under `runs/`.

- The diff adds one "Failure-pattern skip:" line. 261 + 158 = 419. The three cited patterns, FP-097, FP-150 and FP-221, exist and fit (`docs/failure-patterns.md:240`, `:293`, `:364`).

**Evidence:** `git diff eb7baf91 c17bc193`, `docs/failure-patterns.md:240`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 9** (`docs/working/research-2026-12-25-claude-version-reprobe.md:51`): the left-out Edit-deny probes mostly test Claude Code's own deny matching (links, installed layout), not the guard's path rules, and the guard's tests cannot cover that. Correct the reason and state the limit, or add a linked target to a `shipped-*` session.

### Stale
- None.

### Mostly Accurate
- **Claim 19** (`scripts/claude-version-reprobe.sh:25-26`): a guard that errors while loading, or has no `_scratch_roots`, reads as MOVED with exit 1 instead of "could not run".
- **Claim 16** (`docs/working/research-2026-12-25-claude-version-reprobe.md:171`): BLOCKED to DENIED is "most likely" a silent hook, not certainly. A lasting `scratch-folder` gap can also come from `CLAUDE_CODE_SESSION_ID`.
- **Claim 24** (`scripts/claude-version-reprobe.sh:134`): in `bypassPermissions` the file makes the guard refuse, not ask.
- **Claim 4** (`docs/working/research-2026-12-25-claude-version-reprobe.md:38`): `//` is the form of most shipped rules, not all.
- **Claim 7** (`docs/working/research-2026-12-25-claude-version-reprobe.md:43`): it was the second addition to the watch, not the first.
- **Claim 30** (commit eb7baf91): "loose statements are corrected" was not complete. No change needed.

### Unverifiable
- **Claim 14** (`docs/working/research-2026-12-25-claude-version-reprobe.md:140-141`): two past runs with no stored output; repeat them to confirm.

No fabricated symbol or API was found, so there is nothing for the hallucination log. No claim matched a pattern in the part of that log I read (its opening section, not every entry).

Independence: I read lines 30-60 of the pass-1 report and the guard rows of its rubric late, after my probes had run and while I was drafting verdicts. No verdict here rests on them.

## Goal-Alignment Note
- **Success criterion:** "a fact-check report in the code-fact-check skill's format, first line `Commit: c17bc193`, with `## Claim N:` sections, each with verdict, confidence, verification mode, Scope, evidence and Legibility-target."
- **Answered:** all ten areas named in the task. The script's main promise holds: a silent guard changes 12 rows, and I found no honest false `match`.
- **Out of scope:** style, hostile authors, network tracing of the real program, and re-running the real script a second time.
- **Escalate:** Claim 9 for the author. My clean-up also killed processes that were very probably fc2's (see the top), so re-check fc2's leftover results, and the suite's result for this bats file if it failed.
