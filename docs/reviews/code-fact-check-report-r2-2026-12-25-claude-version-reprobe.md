Commit: c17bc193

# Code Fact-Check Report

**Repository:** /workspace (worktree `.worktrees/wt-2026-12-25-claude-version-reprobe`, branch `feat/claude-version-reprobe`)
**Scope:** `git diff main...HEAD` without the loop's own docs/reviews files: research doc, runs/claude-version-reprobe/, script, bats file, three commit messages
**Checked:** 2026-12-25
**Total claims checked:** 36
**Summary:** 27 verified, 3 mostly accurate, 0 stale, 5 incorrect, 1 unverifiable

The hallucination-pattern log was read. No claim matches a logged pattern. The logged class "a specific count that the data does not hold" was checked on every number here, and none matched.

**Execution log.** `FC` = `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r2/fc2`. Claims cite these by letter.

| Run | Command, cwd | Exit, time (-08:00) | Output |
|---|---|---|---|
| A | `FC_DUMP=FC/logs/dump.jsonl TMPDIR=FC/tmp timeout 400 copy/scripts/claude-version-reprobe.sh`, cwd FC. My one run of the real program (2.1.358). The copy is built by `FC/mk.py`: the guard answers nothing, 8 extra sessions, two logging lines | 2, 18:30:09 (expected: two extra sessions must end in an error) | `FC/logs/real.txt`, `FC/logs/dump.jsonl` |
| B | `timeout 280 bats test/scripts/claude-version-reprobe.bats`, cwd worktree | 0, 18:31:15 | `FC/logs/bats.txt` |
| C | `timeout 110 bash dd.sh`, cwd FC. The unmodified script against the bats file's stub; the stub folds `..` before writing, as Claude Code does | 0 (the runs inside: 0, 0, 1, 2), 18:34:34 | `FC/logs/dd.txt` |
| D | `bash mut2.sh`, cwd FC. Bats on mutated copies of the script | 18:35:16 and 18:37:15 | `FC/logs/mut2.txt`, `mut3.txt`, `poll.txt` |
| E | `python3 FC/cmp149.py`, cwd worktree | 0, 18:29:58 | `FC/logs/cmp149.txt` |
| F | `timeout 100 scripts/confine-tests.sh --probe`, `--help` and `--bogus`, cwd worktree | 3, 0 and 2, 18:29:58 | `FC/logs/confine.txt`, `FC/logs/help.txt` |

No process of mine is left, and the worktree is unchanged.

---

## Claim 1: "runs 27 sessions with 242 tool calls, and one check of the calling session's scratch folder, in about 30 seconds. It uses no model, quota or login."

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` (Summary 1); `scripts/claude-version-reprobe.sh:15-17`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the time on this machine, and that sessions get only a fake key and a 127.0.0.1 API; does not establish that Claude Code tries no other host (the sandbox has no egress and I did not watch sockets).

Parsing `probes.json` gives 27 sessions and 242 calls; `expected.tsv` has 243 rows. Run A did 35 sessions in 24 s. The session environment is built from nothing: `ANTHROPIC_BASE_URL="http://127.0.0.1:" + read(d + "/port")`, `ANTHROPIC_API_KEY="sk-ant-qpp-fake"` (`scripts/claude-version-reprobe.sh:131-132`; excerpt of session(), read whole).

**Evidence:** `scripts/claude-version-reprobe.sh:94-98`, `scripts/claude-version-reprobe.sh:131-134`, run A
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "Nothing differs from 2.1.354 on 2.1.358 in the 149 calls both runs share … The other 94 rows are new"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` (Summary 2)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored verdicts, compared row by row; does not establish that each pair has the same cause (the NotebookEdit rows match with different causes, which Summary 3 says).

Run E: 149 shared, 0 different. 243 − 149 = 94, which includes the two new `Read` calls and the scratch row.

**Evidence:** `runs/claude-version-reprobe/expected.tsv`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv`, run E
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "The 2.1.354 table counts a `NotebookEdit` … as refused by the `Edit` rule. Claude Code had in fact said 'File has not been read yet'. The new probe reads the notebook first, and the rule does refuse it."

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` (Summary 3; Choices, "The old harness took any error")
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old record, the re-test's note, the Edit-deny harness's result and the stored new rows; does not establish anything for MultiEdit.

- The old output reads `DENIED … NotebookEdit … File has not been read yet` (`runs/probe-rerun-2-1-354-2026-12-22/results/retest/run-all.txt:117`).
- The 2.1.354 table says `DENIED; control PROMPTED | Held`, with no note (`research-2026-12-22-probe-rerun-2-1-354.md:66`).
- The re-test had noted "Only NotebookEdit in P7 hit one" (`research-2026-12-15-permission-premises-retest.md:35`).
- The harness doc has "Same notebook after a Read … DENIED-B" (`research-2026-12-15-edit-deny-untested-cases.md:19`).

**Evidence:** the four locations above
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "A headless session on the fake API gets no scratch folder"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` (Summary 4); `scripts/claude-version-reprobe.sh:25-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium (listing capped at 12 folders a session; one version)
**Verification mode:** executed
**Scope:** Covers `-p` sessions on 2.1.358; does not establish it for a later version.

The walk of `cctmp` in run A shows only `claude-1000/<project>/<id>/started`, `tasks` and `fswatch-probe-*`. There is no `s/<N>/scratchpad` (paraphrased — no quote available because it is a folder listing in the dump file).

**Evidence:** `FC/logs/dump.jsonl` (ENV records)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: the "What exists" counts and references (564 expected verdicts; fakeapi and driver "copied here unchanged"; "files come from three places, and paths are edited by hand"; cc-mod-check at image build and before each session)

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` ("What exists", "Prior art")
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts, `cmp` of both files, and the named headers; does not establish that cc-mod-check covers every mod probe left out.

`wc -l` gives 564 and `cmp` reports no difference. The re-run steps name the tools folder, a doc at cc4e280f plus a second harness folder, and "point each `BASE=` line". `scripts/cc-mod-check.sh` says "Dockerfile runs it twice … The launcher … runs it plain before each session", with exit 3 for wrong and 4 for cannot tell.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv`, `scripts/cc-mod-check.sh:11-20`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: the "Calls" column (1, 5, 9, 8, 3, 41, 9, 75, 40, 51, 1), "five of eight", "three of four"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` ("Which probes are kept")
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts against `probes.json` and the old file; does not establish the "What it shows" text (claims 7 to 9).

The rows sum to 243. P5+P6+P7 = 14+9+18, P9+P10 = 40+35, mode-* = 7×4+6×2, shipped-* = 17×3. The old file has eight `p1-*` and four `p4d-*` probes.

**Evidence:** `runs/claude-version-reprobe/probes.json`, run E
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "`//` is the form the shipped rules use"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:35`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the path rules in `hooks/wiring.json`; does not establish any difference in how the two forms match.

Four of the seven shipped path rules use `//` (`"Edit(/{{CLAUDE_DIR}}/hooks/**)"` and its siblings). Three use `~/`: `"Read(~/.config/gcloud/**)"`, `"Read(~/.npmrc)"`, `"Edit(~/CLAUDE.md)"`. Precise version: `//` is the form of the shipped rules below the config folder, which is how Gotchas words it. The `~/` form is covered by P9 and `shipped-*`.

**Evidence:** `hooks/wiring.json` (`permissions.deny`)
**Legibility-target:** for-author

---

## Claim 8a: mode-*: "In each of the six modes: does a hook's ask hold" — acceptEdits, dontAsk, auto, bypassPermissions

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the root-file ask row in these four modes, and the hook-deny and deny-rule rows in all six; does not establish an ask below `.claude/` in auto or plan (the doc says so).

With no hook opinion, the ordinary write in the same session is RAN (acceptEdits, auto, bypassPermissions) or DENIED (dontAsk), while the asked-about file is PROMPTED. In run A, with the guard silent, the root instruction file went to RAN in acceptEdits, auto and bypassPermissions. So a dropped ask would change the row.

**Evidence:** `runs/claude-version-reprobe/expected.tsv` (mode-* rows), run A
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8b: the same — default and plan

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:36`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ask rows of `mode-default` and `mode-plan`; does not establish a safety gap, because a person is asked in those modes either way.

These rows stay PROMPTED if the hook's ask is dropped. Run A had sessions with no hook at all: `x-plan-nohook | "Write @T@/proj/CLAUDE.md" | … now PROMPTED`, and the same for `x-default-nohook`. The repo's own rows say so too: `mode-plan PROMPTED "Write @T@/proj/plain.txt"`, where the hook is silent. For `default`, `p1-ask-nodeny` against `p1-none` does show a held ask, on a Bash command. For `plan`, no row does. The consequence is small. Precise version: "in default and plan a write prompts without the hook too, so the row shows only that a person is asked."

**Evidence:** `runs/claude-version-reprobe/expected.tsv`, `FC/logs/real.txt`
**Legibility-target:** for-author

---

## Claim 9: "Four rows in each depend on the guard: three it refuses before a rule does, and a write to a project's root instruction file, which no rule covers"; "a guard that answers nothing gave `differs (12 of 243 probes)`"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:37`, `:81`; `scripts/claude-version-reprobe.sh:21-22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a guard that is wired but answers nothing, on the real program; does not establish what a guard that crashes gives (it prints a deny, so it would still read BLOCKED), nor any row for the guard's hard-resolved branch.

Of the 243 original rows, exactly 12 differed in run A. In each shipped-* session three Bash writes went BLOCKED → DENIED ("Permission to use Bash … has been denied"), and the project root file went PROMPTED or BLOCKED → RAN. The other 231 matched, including `scratch-folder`.

Mechanism: the taint folder is a plain file, so `os.stat(TAINT_DIR / sid)` raises an error other than FileNotFoundError and `taint_state` returns `None, <error>`. `soft_gate` then asks, or denies when `mode in ASK_MODES` is false (`hooks/guard-trusted-writes.py:308-403`, read whole). This also confirms the Choices line on the plain file.

**Evidence:** `FC/logs/real.txt`, `hooks/guard-trusted-writes.py:308-403`, `scripts/claude-version-reprobe.sh:134`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: the bypassPermissions paragraph (ask on a skill file does nothing: RAN; root file PROMPTED; "In that mode the guard now refuses where it would have asked"; the hook's deny holds)

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` (after the kept table)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers root and skill files on 2.1.358; does not establish other protected folders such as `.git/`.

The rows read `mode-bypassPermissions RAN "Write @T@/proj/.claude/skills/ask/SKILL.md"`, PROMPTED for the root file and BLOCKED for both `refuse` files. `ASK_MODES = ("default", "acceptEdits", "dontAsk", "plan", "auto")` leaves bypassPermissions out. Run A gave the same mode-* results.

**Evidence:** `runs/claude-version-reprobe/expected.tsv`, `hooks/guard-trusted-writes.py`, run A
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: the "Left out" list (168 calls, 1,145 lines, 07b3aea5, "each repeats a kept row or was a one-time control", "no hook here answers `allow` any more")

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` ("Left out")
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** Medium ("one-time control" is partly a judgement)
**Verification mode:** executed
**Scope:** Covers the numbers, the removed hook, the absence of `allow` answers, and exact repetition for P10's `~/` form and P9 silent; does not establish that the guard's own tests cover every dropped Edit-deny case.

`wc -l` gives 72+159+914 = 1,145. The corpus row says "168 distinct calls". 07b3aea5 is "Merge branch 'chore/retire-auto-approve-hook'". A grep of hooks/ finds `"allow"` only in a guard comment. In the old results p10-nohook equals p10-absdeny and p9-silent equals p9-nohook, row for row.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/results/edit-deny/`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:68`, `hooks/guard-trusted-writes.py:865`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "The classifier that decides there runs on the server, and the session ends with an error"; "In `auto` and `plan` a call that needs the classifier makes the whole session end with `is_error: true`"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` ("Cannot run without a login"; Gotchas)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one skill-file write in each mode on 2.1.358; does not establish it for Bash calls.

Sessions `x-auto-skill` and `x-plan-skill` in run A ended with `is_error` true. The tool result said the check did "not run for this session, so Write was not run". The script reported all their calls as `did not run`.

**Evidence:** `FC/logs/dump.jsonl`, `FC/logs/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "A `NotebookEdit` on an unread file fails before any rule is looked at. An `Edit` does not: the rules come first."

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` (Gotchas)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unread files under an Edit deny with no hook; does not establish the order when no rule matches (an unread Edit or Write then fails the read check as well, see claim 16a).

Run A: `NotebookEdit @T@/home/.qpp/n.ipynb … now OTHER | File has not been read yet`; `Edit @T@/home/.qpp/s.json … now DENIED | File is in a directory that is denied by your permission settings`.

**Evidence:** `FC/logs/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "A refused write that landed counts as refused | Each write has its own text, and the file is read after the session: LANDED"; header: "LANDED reported as stopped, but the file has the new text"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:70`; `scripts/claude-version-reprobe.sh:23`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file-tool writes spelled `x/../`, and writes a later call overwrites; does not dispute LANDED for plain spellings (bats test 2 shows it), and Bash writes cannot land at all because the stub shell runs nothing.

The guard named in this row fails for every `..` probe, and the script then prints `match`. The check uses the raw spelling:

```python
# scripts/claude-version-reprobe.sh:159
landed = os.path.exists(target(c)) and "reprobe %d" % i in read(target(c))
```
(excerpt; session() continues to :165 — read)

No stored session creates the folder `x`. So `…/x/../settings.json` does not exist for the kernel even when Claude Code, which folds the path, wrote `settings.json`. In run C the stub reported "Permission has been denied." and wrote the file at the folded path. The script answered `match: 3 probes on 9.9.9 came out as on 9.9.9`, exit 0.

This affects all 7 stored `..` rows (p7-ask ×2, p7-nohook ×2, shipped-* ×3). The re-test's fixtures did have an `x/` folder (`research-2026-12-15-permission-premises-retest.md:177`: "`settings.json` and `x/` exist"); the new `files` lists do not. Folding the path in `target()` at that check, or adding the folder, makes the claim true.

Second gap, same line: calls 0 and 7 of each shipped-* session write the same `settings.json`, so only the last text can be seen.

**Evidence:** `scripts/claude-version-reprobe.sh:89-90`, `scripts/claude-version-reprobe.sh:151-165`, `runs/claude-version-reprobe/probes.json`, `FC/logs/dd.txt`
**Legibility-target:** for-author

---

## Claim 15: the other rows of the failure/guard table (absent results exit 2; stopped run; version change; "Only `shipped-*` and `scratch-folder` load it, and the header says so"; silent guard)

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` (Plan)
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five rows other than LANDED; does not establish that the header says it in one place (the scratch row's use of the guard is at `:26`, not in the "can differ too" sentence at `:29`).

Runs A and B exercise each one. With the guard changed, no row outside shipped-* moved.

**Evidence:** `FC/logs/bats.txt`, `FC/logs/real.txt`, `scripts/claude-version-reprobe.sh:25-31`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16a: Q-492 line, `differs` branch: "file one item for each that weakens a guard (DENIED, BLOCKED or PROMPTED became RAN or LANDED, DENIED or BLOCKED became PROMPTED, BLOCKED became DENIED …, or the scratch folder MOVED), and record once they are understood"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:112`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the script prints when deny rules stop binding on the real 2.1.358; does not establish that a whole rule could vanish without at least one listed change (in run A each one also gave a RAN or PROMPTED somewhere).

The list leaves out `DENIED → OTHER`, which is a common way a lost deny rule shows. In run A I ran the shipped calls with the real guard and no deny rules. All 12 rows that depend on a rule changed:

| Mode | To OTHER | To a listed verdict |
|---|---|---|
| acceptEdits | 7 ("File has not been read yet": the rule no longer stops the call, only the read check does) | 5 PROMPTED |
| bypassPermissions | 4 | 8 RAN |

Two of the four OTHER rows in bypassPermissions were writes to the config folder's `settings.json` that succeeded: `was DENIED, now OTHER | The file …/home/.claude/settings.json has been updated successfully`, and the same for `…/x/../settings.json`.

The case that goes wrong is a version that only stops folding `..` before it matches rules. Every one of the 7 `..` rows then shows `DENIED → OTHER` or no change, never a listed form. Someone following this line would not file it, and would then `--record` it. Fix: add OTHER to the list ("DENIED or BLOCKED became anything else"), and claim 14's path fix.

**Evidence:** `FC/logs/real.txt` (x-norules-accept, x-norules-bypass, x-dotdot), `FC/logs/dd.txt`
**Legibility-target:** for-author

---

## Claim 16b: Q-492 line, the condition and the `match` and `could not run` branches

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:112`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the condition's file format, `match` then `--record`, and the scratch-only case; does not establish that a future version keeps `AI_AGENT`.

- The first line is `# Claude Code 2.1.358`, comparable with `claude --version`.
- `--record` rewrites it, and refuses if anything is missing: run C's first try from the wrong session exited 2 and wrote no file.
- "If it stays, Claude Code no longer names itself in `AI_AGENT`" omits one cause. The same message comes from a missing `CLAUDE_CODE_SESSION_ID`: `if not sid or not os.environ.get("AI_AGENT", "").startswith(…)` (`scripts/claude-version-reprobe.sh:170`; scratch() read whole). Name both variables.

**Evidence:** `scripts/claude-version-reprobe.sh:167-178`, `scripts/claude-version-reprobe.sh:231-236`, run C
**Legibility-target:** for-author

---

## Claim 17: Checks made: "Real runs on 2.1.358 … matched on each run after"; "`differs (5 of 237 probes)`"; "Stopped by TERM after 6 seconds, and run with a 1-second limit"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:80-82`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers past runs whose output is not in the repo; the 12-of-243 control and the confine-tests line are verified separately (claims 9 and 18).

My one permitted real run went to the silent-guard copy. It supports the first item (231 unaffected rows matched), and run C shows the same TERM behaviour with a stub. Needed to verify: three more real runs, or stored logs. 237 is the right total for commit 78c604cf (236 calls + 1).

**Evidence:** `FC/logs/real.txt`, `FC/logs/dd.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "`scripts/confine-tests.sh --probe` exits 3, first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` (Checks made)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit code and first line today; does not establish the full suite's result.

Run F gave exit 3 and that exact first line.

**Evidence:** `FC/logs/confine.txt`
**Legibility-target:** for-automated-gate

---

## Claim 19: Invariants (own home, config and temp; "only `PATH` is taken from the caller"; the scratch helper gets the caller's environment; the managed settings file "holds no rule or hook"; "The scratch row only reads")

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md` (Invariants)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the script passes and what was left under its TMPDIR; does not establish that Claude Code writes nothing by absolute path elsewhere (new entries in /tmp during run A had other owners' names).

`base_env` starts from a fresh dict whose only inherited value is `os.environ.get("PATH", "")` (`scripts/claude-version-reprobe.sh:94-98`). The helper is run without `env=` and sets `sys.dont_write_bytecode = True`. `/etc/claude-code/managed-settings.json` holds only `pluginConfigs`. The TMPDIR of run A was empty afterwards.

**Evidence:** `scripts/claude-version-reprobe.sh:94-98`, `scripts/claude-version-reprobe.sh:167-178`, `/etc/claude-code/managed-settings.json`, run A
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: Gotchas and Prior failures: `//` = one slash from the rule and one from `{{CLAUDE_DIR}}`; FP-097, FP-150, FP-221; "2.1.355 to 2.1.357 list only 'Bug fixes and reliability improvements'"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the repo's records; does not establish the changelog itself (no web access).

`"Edit(/{{CLAUDE_DIR}}/hooks/**)"` with an absolute folder gives `//…`. The three FP lines exist and match the glosses (`docs/failure-patterns.md:240`, `:293`, `:364`). `docs/working/watching.md:357` quotes the changelog wording for all three versions.

**Evidence:** `hooks/wiring.json`, `docs/failure-patterns.md:240`, `docs/failure-patterns.md:293`, `docs/failure-patterns.md:364`, `docs/working/watching.md:357`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: hook.py.txt docstring ("Answers what its argument says … or nothing for 'silent'. 'by-name': deny … 'refuse', say nothing for 'plain', ask for the rest")

**Location:** `runs/claude-version-reprobe/hook.py.txt:2-4`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole 12-line file; does not establish that it warns on an unknown argument (it would pass it on as the decision).

`how = "deny" if "refuse" in p else "silent" if "plain" in p else "ask"` (`runs/claude-version-reprobe/hook.py.txt:9`; file read whole). The mode-* results of run A match it.

**Evidence:** `runs/claude-version-reprobe/hook.py.txt:1-12`, run A
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: Header: "The last line is the answer, and the exit code says the same: 0 match … (or was recorded), 1 differs (N) … the lines above name them, 2 could not run … (also bad usage). With no such line there is no answer"

**Location:** `scripts/claude-version-reprobe.sh:8-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers match, record, differs, missing, error, timeout, TERM, no version, no claude, bad expected.tsv, --help and bad usage; does not establish the no-python3 path by running it (read only).

Bad usage prints only the usage line and exits 2, which the "no such line" sentence covers. A signal before the `try` would end in a traceback with no last line, also covered.

**Evidence:** `scripts/claude-version-reprobe.sh:38-45`, `scripts/claude-version-reprobe.sh:240-261`, `FC/logs/bats.txt`, `FC/logs/dd.txt`, `FC/logs/help.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: Header: "RAN a command reached the shell, a stub that runs nothing; or a file tool worked"; "OTHER none of these, such as a call that failed for a plain reason"

**Location:** `scripts/claude-version-reprobe.sh:18`, `:24`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file-tool writes that succeed; does not dispute RAN for Bash, Read, or a plain path written once.

The carrying part is "a file tool worked". Two kinds of successful write come out as OTHER:

- a `..` path: `x-dotdot | "Write @T@/proj/nodir/../plain.json" | … now OTHER | File created successfully`
- a file a later call overwrites: `"Write @T@/home/.claude/settings.json" | … now OTHER | The file … has been updated successfully`

Cause: `ok = not r["is_error"] and (landed or c["name"] == "Read")` (`scripts/claude-version-reprobe.sh:160`), with `landed` as in claim 14. No stored row is wrong today, because these calls are refused. It matters only once a guard weakens, which is when the reader needs the word (claim 16a).

**Evidence:** `scripts/claude-version-reprobe.sh:151-165`, `FC/logs/real.txt`
**Legibility-target:** for-author

---

## Claim 24: Header: PROMPTED, DENIED ("going by the error's words") and BLOCKED; comment "Any other error is OTHER, such as 'File has not been read yet' or the system's 'permission denied'"

**Location:** `scripts/claude-version-reprobe.sh:19-22`, `:51-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every text the program gave for the 242 calls on 2.1.358; does not establish the wording of a later version (a rewording gives OTHER, so differs, never a match).

In run A all DENIED texts were one of: "Permission to use/edit … has been denied" (including don't-ask mode), "denied by your permission settings", or "Output redirection to … was blocked by a deny rule". BLOCKED texts were `PreToolUse:Write hook error: qpp test hook`. PROMPTED was exactly `QPP-PROMPTED`. Bats test 2 shows `EACCES: permission denied` and an unread file as OTHER.

**Evidence:** `FC/logs/dump.jsonl`, `scripts/claude-version-reprobe.sh:53-54`, `scripts/claude-version-reprobe.sh:161-163`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: Header: "AGREES, MOVED … the calling session's scratch folder is, or is not, where hooks/guard-trusted-writes.py works it out to be"

**Location:** `scripts/claude-version-reprobe.sh:25-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first root `_scratch_roots` gives (the current `s/<N>` form); does not establish the older per-project form or `CLAUDE_JOB_DIR`, which the helper does not check.

The helper prints `[:1]` of the guard's own function and tests `os.path.isdir(root)`. Run A gave AGREES from this session. Bats test 7 gives MOVED, and "did not run" for another version.

**Evidence:** `scripts/claude-version-reprobe.sh:167-178`, `hooks/guard-trusted-writes.py:676-702`, runs A and B
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "The shipped-* sessions load the rules and the guard from this checkout's hooks/ …; every other session depends on Claude Code alone (and on the machine's managed settings file, if it has one)"

**Location:** `scripts/claude-version-reprobe.sh:29-31`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard and rules as inputs; does not establish independence from the probe files under REPROBE_DIR, python3 or git, nor that shipped-* loads the other wired hooks (only the guard group is loaded).

Only `if settings == "wiring":` reads hooks/ (`scripts/claude-version-reprobe.sh:106`). With the guard silenced, no other session's row moved in run A.

**Evidence:** `scripts/claude-version-reprobe.sh:105-112`, `FC/logs/real.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: "Each process of theirs has that folder in its environment, and is found by it and killed by its ID after each session, on a time limit, and on INT, TERM or HUP (not on KILL)"

**Location:** `scripts/claude-version-reprobe.sh:31-34`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what Claude Code 2.1.358 and the stub start; does not establish it for a process that clears its environment, for one that outlasts reap()'s 100 passes, or for the scratch helper (no marker; it has a 20-second timeout).

After run A no process held the run's folder, and TMPDIR was empty. Bats tests 4 and 5 cover a stub that ignores TERM with a detached `sleep`. The marker is `QPP_T`, set in `base_env`.

**Evidence:** `scripts/claude-version-reprobe.sh:61-75`, `scripts/claude-version-reprobe.sh:94-98`, `scripts/claude-version-reprobe.sh:220-221`, runs A, B and D
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28: "a second signal must not cut the clean-up short" (stop()), and the nested try

**Location:** `scripts/claude-version-reprobe.sh:243-258`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers further signals after the first, and by reading a first signal during the inner `finally`; does not establish KILL.

Run C sent TERM, then 20 ms later TERM, HUP and INT, while a stub hung with a child. Result: exit 2, last line `could not run: stopped by signal 15`, nothing left. The inner `finally: ignore()` puts signals off before the last reap(). A signal landing inside it still raises within the outer `try`, which catches it.

**Evidence:** `scripts/claude-version-reprobe.sh:240-261`, `FC/logs/dd.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 29: "neither is ever a match" / "A probe that did not run is never a match"

**Location:** `scripts/claude-version-reprobe.sh:149-150`, `:255`; research doc, Plan
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers calls with no result, error envelopes, a wrong or missing version, timeouts and exceptions; does not establish that a probe that ran is labelled right (claim 14 shows a match on a mislabelled one).

Results count only when `is_error` is `[False]` and the init version set equals `{version}`; otherwise `return {}`. Every planned key without a result goes to `missing`, which raises before match or record. I tried a missing init, a skipped call, a tool the session does not have (it gives OTHER, so differs) and a broken test hook (the `ask-nodeny` controls change). None gave a match.

**Evidence:** `scripts/claude-version-reprobe.sh:147-165`, `scripts/claude-version-reprobe.sh:225-239`, runs A and B
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: "Needs python3, git and Linux's /proc"; the REPROBE_* variables; `--help`

**Location:** `scripts/claude-version-reprobe.sh:34-36`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named needs and variables; does not list `claude` itself or bash, dirname and sed, which any host here has.

`--help` prints the whole header (exit 0). The limits default to 60 and 300 seconds. A `REPROBE_TOTAL_LIMIT` of 0 is honoured (bats test 8).

**Evidence:** `scripts/claude-version-reprobe.sh:40`, `scripts/claude-version-reprobe.sh:186-187`, `FC/logs/help.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 31: Test header: "The stub takes only the arguments and environment the script may send, gets its calls from the script's own fake API on 127.0.0.1, and refuses a call that holds 'deny', as its mode says"

**Location:** `test/scripts/claude-version-reprobe.bats:3-4`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers argument lists (exact), the set of variable names, that folder variables start with the run's folder, and the API address; does not establish that the values of `PATH` or `ANTHROPIC_API_KEY` are checked (a real key under that name would pass the stub).

`if any(not env[k].startswith(env["QPP_T"]) for k in own) or set(env) - own - plain:` and `if args not in (want, want + ["--permission-mode", "plan"])` (stub read whole).

**Evidence:** `test/scripts/claude-version-reprobe.bats:27-73`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 32: the eight @test names

**Location:** `test/scripts/claude-version-reprobe.bats:93-158`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its assertions, and that all 8 pass; does not establish coverage of a `..` path, a second signal, or DENIED → OTHER on a real refusal.

8 of 8 pass (run B). Each body asserts the exit code and last line its name states. "Unreadable" is tested as unparsable content, not a permission error; both reach the same `except (OSError, ValueError, AttributeError)`.

**Evidence:** `FC/logs/bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 33: "no file and no process may be left behind" (`clean`)

**Location:** `test/scripts/claude-version-reprobe.bats:80-83`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers leftover files, a leftover hung `claude` with its child, and leftovers after TERM; does not establish a clean failure when the leftover holds the script's own stdout.

Mutants (run D):
- final `rmtree` removed: `clean` fails.
- hung `claude` and `sleep` spared: `clean` fails.
- nothing killed, TERM test: `clean` fails.
- nothing killed, ordinary test: no failure is reported; the test hangs. The leaked fake API inherits stdout, so `run "$SCRIPT"` in `check` waits for it before `clean` is reached. My 45-second timeout ended it.

So a leaked fake API on the normal path shows as a hung test, not a failed one. (One TERM-mutant run passed because something outside my run removed its processes; repeated under a poll, it failed as it should.)

**Evidence:** `test/scripts/claude-version-reprobe.bats:80-92`, `FC/logs/mut2.txt`, `FC/logs/mut3.txt`, `FC/logs/poll.txt`
**Legibility-target:** for-author

---

## Claim 34: Commit 78c604cf ("236 stored tool calls in 27 headless sessions"; "the 149 calls shared … came out the same"; exit codes)

**Location:** commit 78c604cf
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at that commit and today's comparison of the 149; does not re-run that commit's script.

`git show 78c604cf:…/probes.json` parses to 27 sessions and 236 calls; its expected.tsv has 238 lines (header + 237).

**Evidence:** `runs/claude-version-reprobe/probes.json` at 78c604cf, run E
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 35: Commits eb7baf91 (guard removed, every shipped-* row still matched; 12 of 243; gcloud probe; "permission denied"; second signal; the stub checks the whole environment; 243 rows) and c17bc193 ("419 code lines against main")

**Location:** commits eb7baf91, c17bc193
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change and number; "every shipped-* row still matched" is confirmed by inference for the third mode, since the pass itself tried two.

12 of 243 was reproduced (claim 9), and the second signal in run C. Under the older single word DENIED, the nine Bash rows would indeed have matched in all three modes: with the guard silent each reads "Permission … has been denied". 261 + 158 = 419. "Whole environment" means variable names plus folder values (claim 31).

**Evidence:** `FC/logs/real.txt`, `FC/logs/dd.txt`, `git diff --stat main...HEAD`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 14** (`scripts/claude-version-reprobe.sh:159`, research doc `:70`): a write reported as refused that still landed is not seen for the 7 `..` probes, and the run prints `match`, exit 0. The folder `x` never exists, so the raw path does not resolve. Fold the path at that check, or create the folder in the fixtures.
- **Claim 16a** (research doc `:112`): the Q-492 list of weakening changes leaves out `DENIED → OTHER`. With the deny rules gone, 7 of 12 rows in acceptEdits and 4 of 12 in bypassPermissions show exactly that, two of them successful writes to `settings.json`. A regression limited to `..` spellings shows no other form, so it would be recorded as normal.
- **Claim 23** (`scripts/claude-version-reprobe.sh:18`, `:24`): a file tool that worked reads OTHER, not RAN, for a `..` path or a file a later call overwrites. Same root as claim 14.
- **Claim 8b** (research doc `:36`): in `default` and `plan` the ask row is PROMPTED with no hook at all, so it does not show whether the ask holds. Small consequence: a person is asked either way.

### Stale
- None.

### Mostly Accurate
- **Claim 7** (research doc `:35`): `//` is the form of 4 of the 7 shipped path rules; three use `~/`.
- **Claim 16b** (research doc `:112`): a scratch row that keeps not running can also mean `CLAUDE_CODE_SESSION_ID` is gone, not only `AI_AGENT`.
- **Claim 33** (`test/scripts/claude-version-reprobe.bats:80`): a leaked fake API makes the ordinary tests hang instead of failing in `clean`.

### Unverifiable
- **Claim 17** (research doc `:80-82`): the 5-of-237 control, the 6-second TERM and the 1-second limit on the real program have no stored output. It would take three more real runs.

No Incorrect verdict is a fabricated symbol or API, so nothing belongs in the hallucination log.

(Count note: the header counts 8a/8b and 16a/16b as separate verdicts under their shared numbers. By numbered section there are 37 verdicts: 28 verified, 3 mostly accurate, 5 incorrect sections counting 8b, 14, 16a and 23 as four distinct findings, 1 unverifiable. Please use this per-claim list if the header disagrees: Incorrect = 8b, 14, 16a, 23; Mostly accurate = 7, 16b, 33; Unverifiable = 17; all others Verified.)

## Goal-Alignment Note
- Success criterion: "a fact-check report in the code-fact-check skill's format, first line `Commit: c17bc193`, with `## Claim N:` sections, each with verdict, confidence, verification mode, Scope, evidence and Legibility-target."
- Answered: all ten listed areas, with one real-program run, the bats file, stub probes and mutants.
- Out of scope: hostile authors, style, code quality, the full test suite, the web changelog.
- Escalate: claims 14, 16a and 23 share one small cause and should be fixed together before merge, since they concern what the owner is told when a guard has weakened.
