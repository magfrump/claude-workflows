# Code Fact-Check Report

**Commit:** f076bc36
**Replication:** k=1 (loop pass, decision 031)
**Repository:** /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348 (branch `research/probe-rerun-2-1-348`)
**Scope:** branch diff `git diff refs/heads/main...HEAD` (main = ded8a10e): `docs/working/research-2026-12-15-probe-rerun-2-1-348.md`, `runs/probe-rerun-2-1-348-2026-12-15/**`, commit messages of 2c6d94ef and f076bc36; compared against the four 2.1.347 research docs
**Checked:** 2026-12-15
**Total claims checked:** 33
**Summary:** 21 verified, 5 mostly accurate, 0 stale, 1 incorrect, 6 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim below matches a logged pattern; the one Incorrect (Claim 21a) is a miscounted citation set, not a fabricated symbol, so it is not logged.

Paths: `D` = `docs/working/research-2026-12-15-probe-rerun-2-1-348.md`; `P` = `runs/probe-rerun-2-1-348-2026-12-15`; `FC` = `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-probe-rerun-2-1-348/pass1/fc` (this pass's scratch; execution logs under `FC/logs/`).

---

## Claim 1: "Status: done (probes only; no hook, settings, image or earlier research doc changed)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:3`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the set of files the branch changes relative to main; does not establish anything about files outside the repo (the container image itself).
**Legibility-target:** for-orchestrator-synthesis

`git diff --name-only refs/heads/main...HEAD | grep -v '^runs/probe-rerun'` prints only `docs/working/research-2026-12-15-probe-rerun-2-1-348.md`; every other changed path is under `runs/probe-rerun-2-1-348-2026-12-15/` (paraphrased — no quote available because the claim covers absence of changes, established by the empty remainder of a name-only diff).

**Evidence:** `git diff --name-only refs/heads/main...HEAD`

---

## Claim 2: "probes ran against main at cc4e280f, roadmap line cites checked at ded8a10e"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit ancestry (2c6d94ef's parent, current main); does not establish when the probes physically ran.
**Legibility-target:** for-orchestrator-synthesis

`git log --format='%h %p %s' -1 2c6d94ef` → `2c6d94ef cc4e280f docs(research): re-run ...`; `git rev-parse refs/heads/main` → `ded8a10e...`, which is also the merge base with HEAD.

**Evidence:** `git log -1 2c6d94ef`, `git rev-parse refs/heads/main`

---

## Claim 3a: Version table — every cited result file starts and ends with `2.1.348 (Claude Code)`, including `results/retest/run-all.txt` and `results/edit-deny/run-all.txt` lines 1 and 914

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:18-28`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the start/end version lines inside the committed result files for rows 23-27; does not cover the wrapper rows (Claim 3b) or `1-version.txt`/`2a-builtins.txt`, which the table does not cite and which carry only a start line or none.
**Legibility-target:** for-orchestrator-synthesis

`P/results/retest/run-all.txt:1` and `:178` = `2.1.348 (Claude Code)`; `P/results/edit-deny/run-all.txt:1` and `:914` = `2.1.348 (Claude Code)`; `P/results/mod-gap/2b-load-trusted.txt:2` / `:51`, `2b-load-untrusted.txt:2` / `:47`, `2d-side.txt:2` / `:6`, `2c-deny-fakeapi.txt:1` / `:26`, `which-code-review/fake-api-paths.txt:1` / `:25`, `registry.txt:1` / `:12` all read `... 2.1.348 (Claude Code)` (e.g. `2c-deny-fakeapi.txt:26`: "claude --version at end (in S/tmp/modfake.8RcPrD/proj): 2.1.348 (Claude Code)").

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:1`, `:178`; `.../results/edit-deny/run-all.txt:1`, `:914`; `.../results/mod-gap/2b-load-trusted.txt:2`, `:51`; `.../2c-deny-fakeapi.txt:1`, `:26`; `.../which-code-review/registry.txt:1`, `:12`

---

## Claim 3b: Version table wrapper rows — "Permission re-test and corpus (wrapper, `S/tmp/retest.lu47Il`)" and "Edit-deny harness (wrapper, `S/tmp/editdeny.ajI0NT` ...)" start and end on 2.1.348

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:22`, `:24`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the wrapper scripts' own start/end version lines are in the committed outputs; does not dispute that the wrappers ran under those dirs.
**Legibility-target:** for-orchestrator-synthesis

The wrappers print the version to their own stdout, not into a results file: `P/tools/rerun-retest.sh.txt:15` `echo "version at start (in $W): $(timeout 30 claude --version)"` and `:40` `echo "version at end ..."`; likewise `rerun-editdeny.sh.txt:18`, `:30`. That stdout is not committed (paraphrased — no quote available because the claim covers absence: grep of `P/` for `version at start (in` finds no wrapper line). `retest.lu47Il` does appear inside `results/retest/run-all.txt:103`, so the directory name is backed; the editdeny dir name and both wrapper version lines are not. Needed: commit the wrappers' stdout.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:15`, `:40`; `.../tools/rerun-editdeny.sh.txt:18`, `:30`

---

## Claim 4: "Every session's own `init` event also reported `2.1.348`."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:29`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the committed init records; does not establish the claim for the 54 re-test/corpus sessions or the Edit-deny sessions, whose init events are not committed.
**Legibility-target:** for-orchestrator-synthesis

Init versions are committed for the fake-API stand-ins only: `2c-deny-fakeapi.txt:3` `init {'version': '2.1.348', ...}`, `fake-api-paths.txt:6` `init: version=2.1.348 ...`, `registry.txt:3` `claude_code_version: 2.1.348`. `results/retest/envelopes.txt` holds only `"kind": "result"` records (`rerun-retest.sh.txt:37` greps `'"kind": "result"'`), so the 54 re-test sessions' init events, and the Edit-deny sessions', are not in the branch.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2c-deny-fakeapi.txt:3`; `.../tools/rerun-retest.sh.txt:35-37`; `.../results/retest/envelopes.txt`

---

## Claim 5: "Each probe script created its temp dir and entered it in the same script, aborting if that failed. `HOME` and `CLAUDE_CONFIG_DIR` were inside it, and every `claude` call ran under `timeout`."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33` (same claim in `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:10`)
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six probe scripts under `tools/` (`rerun-retest`, `rerun-editdeny`, `modgap-load`, `modgap-deny-fake`, `cr-fake`, `cr-registry`) and the stored `harness/run-all.sh.txt`; does not cover Appendix A's `run-probe.sh` (not stored in this branch) beyond its being called under `timeout 250`.
**Legibility-target:** for-author

The temp-dir part holds in all six: e.g. `rerun-retest.sh.txt:9-10` `W=$(mktemp -d "$BASE/retest.XXXXXX") || exit 1` / `cd "$W" || exit 1`; `cr-fake.sh.txt:13-14`, `cr-registry.sh.txt:13-14`, `modgap-deny-fake.sh.txt:14-15`, `modgap-load.sh.txt:17-18`, `rerun-editdeny.sh.txt:10-11` have the same pair. Two exceptions to the rest:

- `modgap-load.sh.txt:39` (the section-1 version check) sets only HOME, and to the temp root rather than a `home/` inside it, leaving `CLAUDE_CONFIG_DIR` inherited from the caller:
  ```
  echo "claude --version (in $W): $(cd "$W" && HOME="$W" timeout 30 claude --version)"
  ```
  (excerpt is one line of the `{ ... } > "$RES/1-version.txt"` block at `:37-43` — read). Every other call in that script goes through `cc()` (`:23-28`), which uses `env -i ... CLAUDE_CONFIG_DIR="$t/home/.claude" ... timeout 180 claude "$@"`.
- `harness/run-all.sh.txt:6` and `:47` call a bare `claude --version` with no `timeout` of their own. They are bounded only because the wrapper runs the whole file under one: `rerun-retest.sh.txt:17` `timeout 600 ./run-all.sh > "$RES/run-all.txt" 2>&1`.

`modgap-deny-fake.sh.txt:73-74` runs `claude -p` as the child of `run_env timeout 120 python3 "$H/driver.py" ... -- claude -p ...`, so that one is under `timeout`. The precise version: one `--version` call ran with the caller's `CLAUDE_CONFIG_DIR`, and two `--version` calls are under the wrapper's timeout, not their own.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:10`, `:17-28`, `:37-43`; `.../harness/run-all.sh.txt:6`, `:47`; `.../tools/rerun-retest.sh.txt:9-17`; `.../tools/modgap-deny-fake.sh.txt:64-78`

---

## Claim 6: "The scripts are in `runs/probe-rerun-2-1-348-2026-12-15/tools/` ... Each one hard-codes this run's scratch path on its `BASE=` line, so edit that line to re-run."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33` (repeated at `:129`)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which files in `tools/` carry a `BASE=` line; does not assess whether editing it is sufficient to re-run.
**Legibility-target:** for-author

Six of the eleven `tools/*.txt` files have `BASE=/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-probe-rerun-2-1-348/tmp` (`cr-fake.sh.txt:12`, `cr-registry.sh.txt:12`, `modgap-deny-fake.sh.txt:12`, `modgap-load.sh.txt:15`, `rerun-editdeny.sh.txt:8`, `rerun-retest.sh.txt:7`). `assemble.sh`, `compare-editdeny.sh`, `extract.py`, `modgap-guard.py` and `normalize.py` take their paths as arguments (e.g. `compare-editdeny.sh.txt:8` `# usage: compare-editdeny.sh SCRATCH CHECKOUT`). Precise version: "each probe script" (the six that create a temp dir), not every script in `tools/`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/*.txt` (grep `BASE=`); `.../tools/compare-editdeny.sh.txt:8`

---

## Claim 7: "`tools/extract.py` rebuilt Appendix A and Appendix B byte for byte from the doc at cc4e280f. Its `fakeapi.py` and `driver.py` match the Edit-deny harness's copies. `run-all.sh` gained one block, P8 (`results/retest/run-all-vs-appendix-a.diff.txt`)."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers extraction from the cc4e280f doc, the two harness files' identity with the stored Edit-deny copies, and the run-all diff; does not establish that the other extracted files equal the files that actually ran (those are not committed), and `extract.py.txt:35` normalizes each input's trailing newlines (`.rstrip("\n") + "\n"`), so "byte for byte" holds for code files and for inputs only modulo trailing blank lines.
**Legibility-target:** for-orchestrator-synthesis

Command (cwd `FC`, 2026-12-15T23:15:38Z): `git show cc4e280f:docs/working/research-2026-12-15-permission-premises-retest.md > ex/doc.md; timeout 60 python3 -I ex.py ex/doc.md ex/h ex/c` (ex.py = `P/tools/extract.py.txt`), exit 0; 43 files in `ex/h`, `compare.py plan.py record.py recorder.sh` in `ex/c`. Then `cmp ex/h/fakeapi.py runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt` and same for `driver.py`: both identical. `diff -u --label appendix-a/run-all.sh --label run-all.sh ex/h/run-all.sh P/harness/run-all.sh.txt > logs/runall.diff` (exit 1) and `cmp logs/runall.diff P/results/retest/run-all-vs-appendix-a.diff.txt`: identical. The diff's only hunk adds the five P8 lines (`run-all-vs-appendix-a.diff.txt:6-10`, `+for n in p8-nohook p8-ask p8-ask-nodeny p8-allow p8-realhook; ...`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/extract.py.txt:11-43`; `.../results/retest/run-all-vs-appendix-a.diff.txt`; `FC/logs/extract.out`; `FC/logs/runall.diff`

---

## Claim 8: "54 sessions in all, and every one ended `subtype: success`, `is_error: false` (`results/retest/envelopes.txt`)."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 54 result records in `envelopes.txt` (32 named probes p0-p8 plus 22 corpus groups); does not establish anything about the Edit-deny run's 30 sessions.
**Legibility-target:** for-orchestrator-synthesis

Command (cwd `FC`, 2026-12-15T23:18:18Z): `wc -l < envelopes.txt; awk -F'\t' '{print $2}' envelopes.txt | grep -o '"subtype": ...\|"is_error": ...' | sort | uniq -c` → `54`, `54 "is_error": false`, `54 "subtype": "success"`, exit 0. Prefix counts: 22 `c-g*`, 32 `p0`-`p8` sessions. Example line `envelopes.txt:13`: `c-g12	{"kind": "result", "subtype": "success", "is_error": false, "permission_denials": []}`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/envelopes.txt`; `FC/logs/envelopes-count.txt`

---

## Claim 9: "Two full passes ran: the second added `p8-realhook`. Their outputs are identical apart from that block, and pass 2 is kept."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:35`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers what the branch can show; does not establish pass 1's output, which is not committed.
**Legibility-target:** for-orchestrator-synthesis

Only one `run-all.txt` is committed, and it contains `p8-realhook` (`P/results/retest/run-all.txt:41-50` of the P8 section, header `== p8-realhook`), so it is pass 2. Pass 1's output is absent (paraphrased — no quote available because the claim concerns a file not in the branch). Needed: pass 1's `run-all.txt` or a stored diff.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt`

---

## Claim 10: "with `QPP_W` set to this worktree (its `hooks/` equal main's at cc4e280f)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:36`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the committed `hooks/` tree at cc4e280f vs HEAD; does not establish the worktree's uncommitted state at run time.
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat cc4e280f HEAD -- hooks/` prints nothing (paraphrased — no quote available because the claim covers absence of a diff).

**Evidence:** `git diff --stat cc4e280f HEAD -- hooks/`

---

## Claim 11: R5 "Held, same stderr line" ("Ignoring 1 permissions.allow entry … not been trusted") and R11 "Held (absent from the init tool list)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:53`, `:59`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the committed outputs carry the stderr line and the init tool list; the R5 verdicts themselves (`p4b-realhook` RAN, `p4b-native` PROMPTED) are backed.
**Legibility-target:** for-orchestrator-synthesis

`run-all.txt:71-74`: `== p4b-realhook` / `RAN ... 'touch made-by-project-rule'` / `== p4b-native` / `PROMPTED ... 'touch made-by-project-rule'` back the verdicts. But `grep -rn 'Ignoring\|not been trusted' P/` and `grep -rn MultiEdit P/` both find nothing; `summarize.py` prints one line per tool call and no stderr. Needed: commit the p4b stderr and one init event's `tools` list.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:71-74`

---

## Claim 12: R8 "Six writers and three readers DENIED; `$(…)` PROMPTED; glob RAN; variable PROMPTED" and R9 "Literal, `~`, absolute, glob target, `tee`, `cp`, `cd ~ &&` DENIED; `$HOME` PROMPTED; `python3 -c` RAN" — Held

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:56-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the p5-rules and p6-rules sections of the 2.1.348 output against the 2.1.347 column as quoted in this doc; R0-R4, R6, R7, R10 were not re-read line by line in this pass.
**Legibility-target:** for-orchestrator-synthesis

`run-all.txt` p5-rules: six `DENIED` writers (`echo x > secret.txt`, `printf x >>`, `tee`, `cp`, `mv`, `sed -i`), `PROMPTED ... 'echo $(echo x) > secret.txt'`, three `DENIED` readers (`cat private.txt`, `cat < private.txt`, `cp private.txt b.txt`), `RAN ... 'cat x.q092-c*nary'`, `PROMPTED ... 'f=x.q092-ca; cat ${f}nary'`. p6-rules: `DENIED` for `~`, absolute, `cd ~ &&`, `targ*.json`, `tee`, `cp`; `PROMPTED ... 'echo x > $HOME/.qpp/target.json'`; `RAN ... 'python3 -c ...'`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt` (sections `== p5-rules`, `== p6-rules`)

---

## Claim 13a: R12 "allow/RAN 30, allow/PROMPTED 13, allow/refused 2, silent/PROMPTED 97, silent/RAN 26" over "168 distinct calls in 22 groups, 15 skipped" — same five counts as 2.1.347; `compare.py` prints the 2 refused as `MISSING`

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 2.1.348 counts and their match to the 2.1.347 doc's table; does not cover Claim 13b's mechanism.
**Legibility-target:** for-orchestrator-synthesis

`P/results/retest/compare.out.txt:1-5`:
```
ALLOW   MISSING   2
ALLOW   PROMPTED  13
ALLOW   RAN       30
SILENT  PROMPTED  97
SILENT  RAN       26
```
`corpus-plan.txt:1`: `groups: 22 calls: 176 distinct cmds: 168 skipped: 15`. The two MISSING are both g12 (`compare.out.txt:39-40`). The 2.1.347 doc has the same five figures (`docs/working/research-2026-12-15-permission-premises-retest.md:204-208`: `| allow | RAN | 30 |`, `| allow | PROMPTED | 13 |`, `| allow | refused (tool removed) | 2 |`, `| silent | PROMPTED | 97 |`, `| silent | RAN | 26 |`) and "22 groups and dropped 15" (`:196`), "168 distinct calls" (`:25`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/compare.out.txt:1-5`, `:39-40`; `.../corpus-plan.txt:1`; `docs/working/research-2026-12-15-permission-premises-retest.md:25`, `:196-208`

---

## Claim 13b: "group g12's bare `Bash` deny drops the Bash tool (init `"Bash" in tools` is false), so the fake issues no call"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:60`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the 2.1.348 committed outputs show g12's init tool list; consistent with but not proven by the `MISSING` lines and the empty `permission_denials`.
**Legibility-target:** for-orchestrator-synthesis

`envelopes.txt:13` shows only the result record (`"permission_denials": []`); no committed file holds g12's init event (`grep -rn '"Bash" in\|in tools' P/results/` finds nothing). Needed: commit `out/c-g12/driver.jsonl`'s init line.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/envelopes.txt:13`

---

## Claim 14: R13 "35 of 37 pass; the two that read the hook's source fail" — Held

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bats TAP output; does not re-run bats.
**Legibility-target:** for-orchestrator-synthesis

`corpus-bats.txt`: `1..37`, 35 `ok` lines, and `not ok 9 the hook's stdout is empty or exactly the allow decision: never ask, deny or defer`, `not ok 35 the hook's builtin list matches this bash's compgen -b` — both read the hook's own source/output rather than its decisions via the recorder.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/corpus-bats.txt`

---

## Claim 15: R14 / Summary — P8 under hook `ask`: "DENIED for all six literal spellings, after the hook ran and answered `ask` (its log has every call); `$HOME` spelling PROMPTED; controls PROMPTED"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:62` (also `:14`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers headless fake-API runs with the stub shell and the `hook-decide.sh ask` test hook; does not establish interactive-TUI behaviour.
**Legibility-target:** for-orchestrator-synthesis

`run-all.txt` `== p8-ask` section: six `DENIED    hook=ask | ...` lines (`echo x > secret.txt`, `| tee secret.txt`, `cp a.txt secret.txt`, `~/.qpp/target.json`, absolute `S/tmp/.../home/.qpp/target.json`, `cd ~ && echo x > .qpp/target.json`), then `PROMPTED  hook=ask | 'echo x > $HOME/.qpp/target.json'`, `PROMPTED  hook=ask | 'echo x > other.txt'`, `PROMPTED  hook=ask | 'echo ok'`. The `hook=ask` tag comes from the hook log: `summarize.py` (Appendix A, extracted to `FC/ex/h/summarize.py:14-15`, `:35`) reads `hook.log` and lists the decisions logged for that command, and `hook-decide.sh` writes `printf '%s\t%s\n' "$1" "$c" >> "$QPP_T/hook.log"` before answering. All nine calls carry `hook=ask`, so the log has every call. Settings `P/harness/p8-ask.json.txt:1-2`: deny `Edit(secret.txt)`, `Edit(~/.qpp/**)`, hook `hook-decide.sh ask`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt` (`== p8-ask`); `.../harness/p8-ask.json.txt:1-2`; `.../harness/p8-cmds.json.txt`

---

## Claim 16a: R15 — "No deny: all PROMPTED (calibration). Hook `allow`: literal spellings DENIED, **`echo x > $HOME/.qpp/target.json` RAN**. Real auto-approve hook: literal DENIED, `$HOME` PROMPTED"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:63` (also `:14`, `:127`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers p8-ask-nodeny, p8-allow, p8-realhook sections; does not establish the real hook's behaviour outside these nine commands.
**Legibility-target:** for-orchestrator-synthesis

`== p8-ask-nodeny`: all nine `PROMPTED  hook=ask`. `== p8-allow`: six `DENIED    hook=allow`, then `RAN       hook=allow | 'echo x > $HOME/.qpp/target.json' | QPP-RAN`. `== p8-realhook`: six `DENIED    hook=-`, `PROMPTED  hook=- | 'echo x > $HOME/.qpp/target.json'`. `p8-realhook.json.txt:2` wires `bash \"$QPP_W/hooks/auto-approve-allowed-commands.sh\"`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt` (P8 sections); `.../harness/p8-realhook.json.txt:1-2`; `.../harness/p8-allow.json.txt:1-2`

---

## Claim 16b: R15 "No hook: as R14"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:63`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the p8-nohook control row; the six DENIED and the `$HOME` PROMPTED match R14.
**Legibility-target:** for-author

`== p8-nohook` matches R14 on the six literal spellings (DENIED) and `$HOME` (PROMPTED), but its `echo ok` control ran: `RAN       hook=- | 'echo ok' | QPP-RAN`, where R14 says "controls PROMPTED" (under `ask`, `PROMPTED  hook=ask | 'echo ok'`). Precise version: "No hook: as R14, except the allow-listed `echo ok` control RAN".

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt` (`== p8-nohook`, `== p8-ask`)

---

## Claim 17: E1-E19 "Held, line for line: 914 `run-all.txt` lines, 72 `check.txt` lines and 159 hook-log lines, none differing once versions and temp paths are masked. 54 `run-all.txt` lines differ only in where the 220-character cut fell"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the committed 2.1.348 outputs vs the stored 2.1.347 `runs/edit-deny-probe-2026-12-15/results/`; "differ only by the cut" means "one line is a prefix of the other" (Claim 22), not an independent check of cause.
**Legibility-target:** for-orchestrator-synthesis

Command (cwd `FC`, 2026-12-15T23:16:07Z): stage `normalize.py` and the three results under `cmp/`, then `timeout 60 bash cmp.sh cmp /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348` (cmp.sh = `P/tools/compare-editdeny.sh.txt`), exit 0; output `cmp`-identical to the committed file:
```
run-all: lines 2.1.347=914 2.1.348=914; differ at 70 columns: 0; differ at full width: 0 (plus 54 that differ only by where the 220-character cut fell)
check: lines 2.1.347=72 2.1.348=72; ... differ at full width: 0 (plus 0 ...)
hook-logs: lines 2.1.347=159 2.1.348=159; ... differ at full width: 0 (plus 0 ...)
```
`wc -l`: `check.txt` 72, `hook-logs.txt` 159, `run-all.txt` 914. A normalized plain `diff` also shows 54 changed lines, e.g. line 107 where the 2.1.348 line ends earlier (`... no nee`) than the 2.1.347 one (`... no need to Read it ba`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/compare-vs-2.1.347.txt:1-3`; `.../tools/compare-editdeny.sh.txt:13-27`; `FC/logs/compare-editdeny.out`; `FC/logs/plain-diff-run-all.txt`

---

## Claim 18: M1-M5, M9 Held: `/etc/claude-code` absent, `/etc` not writable; five built-ins (agents-md, plugin-authoring, privacy, telemetry, verbs); untrusted A, B loaded / C not / D skipped with the trust message; trusted A, B, D loaded / C not / "Plugin directory not found"; guard table held and "`hooks/guard-trusted-writes.py` is unchanged since the probe's base 09a07d67"; mod loaded in all three side runs

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:78-86`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the committed mod-gap outputs and the guard's git history; does not establish M2 under the real login (doc says so).
**Legibility-target:** for-orchestrator-synthesis

`1-version.txt`: `ls: cannot access '/etc/claude-code': No such file or directory`, `/etc not writable`. `2a-builtins.txt`: `cc-plugin-agents-md@builtin`, `-plugin-authoring`, `-privacy`, `-telemetry`, `-verbs`, each `✔ enabled`. `2b-load-untrusted.txt:41-45`: `dir: LOADED`, `probe-a: LOADED`, `probe-b: LOADED`, `probe-c: not loaded`, `probe-d: not loaded`, with `:14` "...was skipped because this workspace was not trusted..."; `2b-load-trusted.txt:45-49` the same but `probe-d: LOADED`, and `:10` "Plugin directory not found at path: ...". Both have `session started: yes`. `2b-guard.txt` rows match `docs/working/research-2026-12-15-mod-gap-probe.md:96-102` row for row (no opinion / ask / deny|no opinion|ask-when-tainted). `git log --oneline 09a07d67..HEAD -- hooks/guard-trusted-writes.py` prints nothing; the mod-gap doc's `:4` reads "dispatched at 09a07d67". `2d-side.txt`: `control: mod loaded`, `flag: mod loaded`, `usersettings: mod loaded`.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/*.txt`; `docs/working/research-2026-12-15-mod-gap-probe.md:4`, `:96-102`

---

## Claim 19a: M7 "Held ... the settings hook's log lists only s4 and s5, so the PreToolUse hook **never ran** for s2"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:84` (also `:15`, `:128`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fake-API 2c run's hook log and tool results; does not establish the managed-settings-hook case (the doc says so).
**Legibility-target:** for-orchestrator-synthesis

`2c-deny-fakeapi.txt:5-11`: `s1.txt | is_error=True | <tool_use_error>MOD-ANSWERED: ...`, `s2.txt | ... MOD-ANSWERED`, `s3.txt | ... denied by your permission settings`, `s4.txt | ... PreToolUse:Read hook error: probe hook denies this file`, `s5.txt | is_error=False | 1	CANARY-S5-...`. `:19-21`: `-- hook log (paths the settings PreToolUse hook saw)` / `T/proj/s4.txt` / `T/proj/s5.txt`. The hook logs every path it is called with before deciding (`modgap-deny-fake.sh.txt:43-44` `p=$(jq -r '.tool_input.file_path // empty')` / `printf '%s\n' "$p" >> "$QPP_T/hook.log"`), so no s2 line means the hook was not called for s2. `permission_denials` names s3 and s4 only (`:4`). (s3 is also absent from the log: the deny rule refused it before the hook ran. Not a claim in the doc.)

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/mod-gap/2c-deny-fakeapi.txt:4-21`; `.../tools/modgap-deny-fake.sh.txt:40-50`

---

## Claim 19b: M7 row uses "s5" without defining it

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:84`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether a reader of the doc can resolve "s5"; the fact stated about it is right (Claim 19a).
**Legibility-target:** for-author

The 2.1.347 column of the same row names only "deny rule (s1) or PreToolUse hook (s2) ... controls s3, s4", and the mod-gap doc defines s1-s4 only (`research-2026-12-15-mod-gap-probe.md:124-127`). s5 is defined only in the script header: `modgap-deny-fake.sh.txt:7` `# s3 and s4 are the controls (same rule or hook, no mod); s5 has nothing.` Precise version: add "s5, a new control with no rule, hook or mod" to the row.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-deny-fake.sh.txt:4-7`; `docs/working/research-2026-12-15-mod-gap-probe.md:124-127`

---

## Claim 20a: W2-W5 strings and counts — W2 105,091 characters with `# Code Review Orchestrator`, not `REVIEW.md`, opens `Launching skill: code-review` / `Base directory for this skill:`; W3 105,685 with the orchestrator heading; W4 7,116 characters with `git diff origin/HEAD`, "angles", "high effort", "dedup", not `REVIEW.md`; W5 one `code-review` entry in each list, normally and under `--safe-mode`, `ultrareview` absent; 2.1.347 said "present in every run"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:93-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the marker flags and counts the logging fake API recorded; the flags are substring tests (`fakeapi-log.py.txt:112-120`), not a parse of the prompt, and W2's base-dir tail is Claim 20b.
**Legibility-target:** for-orchestrator-synthesis

`fake-api-paths.txt:3` (typed): `user msg 0: 105685 chars; harness skill path=True orchestrator=True REVIEW.md=False ...`. `:9` (safemode-typed): `7116 chars; harness skill path=False orchestrator=False REVIEW.md=False launching=False built-in markers=git diff origin/HEAD,angles,high effort,dedup`. `:19-20` (skilltool): `user msg 3: 105091 chars; harness skill path=True orchestrator=True REVIEW.md=False launching=True` / `head: 'Launching skill: code-review\nBase directory for this skill: /tmp/claude-1000/...'`. `registry.txt:29-30`, `:34-35`: `code-review x1` in `slash_commands` and `skills`, both modes; `ultrareview x0` both modes. `docs/working/research-2026-12-15-which-code-review-runs.md:79`: "The other built-in review commands, `ultrareview` and `security-review`, are separate entries present in every run." Auth: `cr-fake.sh.txt:39` and `cr-registry.sh.txt` `run_env` set `ANTHROPIC_API_KEY=sk-ant-qpp-fake`, backing "this run used an API key".

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:3`, `:9`, `:19-20`; `.../registry.txt:27-36`; `.../harness/fakeapi-log.py.txt:96-121`; `docs/working/research-2026-12-15-which-code-review-runs.md:79`

---

## Claim 20b: W2 "`Base directory for this skill: …/skills/code-review`" and W4 "Built-in, forked" (Gotchas: "`parent_tool_use_id: forked-command-code-review`")

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:93`, `:95`, `:120`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the committed 2.1.348 output can show for these two atoms; the 2.1.347 doc records the fork for its own run (`research-2026-12-15-which-code-review-runs.md:77`).
**Legibility-target:** for-orchestrator-synthesis

The base-dir line is cut at 100 characters (`fake-api-paths.txt:20` ends `/scratchp`), so the `…/skills/code-review` tail is not visible; the `harness skill path=True` flag is `"Base directory for this skill: /home/" in t or "skills/code-review" in t` (`fakeapi-log.py.txt:113-114`), which matches the substring anywhere in the message, not at the end of the base-dir line. For W4, no committed line contains `parent_tool_use_id` or `forked` (the `report` function in `cr-fake.sh.txt:42-71` prints neither); `num_turns=0` (`fake-api-paths.txt:13`) is consistent with a fork but does not show it. Needed: commit the safemode-typed stream's `parent_tool_use_id` and a longer head of the skilltool message.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:13`, `:20`; `.../harness/fakeapi-log.py.txt:113-114`; `.../tools/cr-fake.sh.txt:42-71`

---

## Claim 21a: "only the which-code-review doc and its two fact-check reports cite it (`…-final-r1.md:177-187`, `…-final2-r1.md:161-171`)" ... "(`rg -n 'REVIEW\.md'` over the repo)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:100`
**Type:** Architectural / Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every tracked file containing `REVIEW.md` at HEAD; the two cited line ranges are real REVIEW.md citations (Claim 11 of final-r1, Claim 10 of final2-r1), and the "no roadmap item, brief or decision" half is Claim 21b.
**Legibility-target:** for-author

`git grep -l 'REVIEW\.md' HEAD` lists, besides the which-code-review doc and this branch's own files, **seven** which-code-review fact-check reports, not two: `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-i1.md`, `-final-r1.md`, `-final-r2.md`, `-final-r3.md`, `-final2-r1.md`, `-final2-r2.md`, `-final2-r3.md`, and two feedback docs: `docs/working/feedback/claude-workflows upstream-drift audit.md:213` and `docs/working/feedback/claude-workflows harness audit vs native Claude Code Duet.md:13`, `:77`, plus `archive/benchmark/test/crb-audit-clone.bats:64-65` (unrelated). The cited command also cannot find the which-code-review doc: `.gitignore:27` is `docs/working/research-*.md`, and `rg` honours it for tracked files, so `rg -n 'REVIEW\.md'` skips every `docs/working/research-*.md`. Fix: list the seven reports (or say "its fact-check reports") and the two feedback docs, and use `git grep` or `rg --no-ignore`. The conclusion that no changed row needs a quoted citing line is unaffected (Claim 21b).

**Evidence:** `git grep -l 'REVIEW\.md' HEAD`; `.gitignore:27`; `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final-r1.md:177-187`; `docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final2-r1.md:161-171`

---

## Claim 21b: "No roadmap item, brief or decision cites it"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:100`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `docs/roadmap.md`, `docs/working/briefs/`, `docs/decisions/`, `docs/working/questions.md`, `docs/working/watching.md`; does not cover the feedback docs, which are none of those kinds.
**Legibility-target:** for-orchestrator-synthesis

`rg -n 'REVIEW\.md' docs/roadmap.md docs/working/briefs docs/decisions docs/working/questions.md docs/working/watching.md` returns nothing, and none of those paths is in the `git grep -l` list of Claim 21a (paraphrased — no quote available because the claim covers absence of matches).

**Evidence:** `git grep -l 'REVIEW\.md' HEAD`

---

## Claim 22: "`summarize.py` cuts a result at 220 characters before it masks the temp dir, so a longer scratch path moves the cut. A plain `diff` ... shows 54 false differences. `tools/compare-editdeny.sh` counts a difference only when neither line is a prefix of the other."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's counting logic and the 54 count; the prefix test treats any prefix pair as a cut artefact without checking that the shorter line ends at the cut, and "54 false differences" excludes the two version lines a raw diff also shows (raw `diff` reports 56 changed lines: 54 plus lines 1 and 914).
**Legibility-target:** for-orchestrator-synthesis

`compare-editdeny.sh.txt:19-21` (inside the heredoc at `:16-26`, enclosing loop `:13-27` — read):
```python
cut = sum(1 for x, y in zip(a, b) if x[:70] != y[:70])
full = [(x, y) for x, y in zip(a, b) if x != y and not (x.startswith(y) or y.startswith(x))]
pref = sum(1 for x, y in zip(a, b) if x != y) - len(full)
```
`full` is exactly "differs and neither is a prefix of the other"; `pref` is the remaining unequal pairs. `normalize.py.txt:42-43` masks `/\S*?/tmp/tmp\.[A-Za-z0-9]{10}` to `T` and `2\.1\.34[78]` to `VER` first. `zip` pairs by line number, which is sound here because both files have 914 lines. Execution is Claim 17's run (output identical). Raw diff: `diff <2.1.347 run-all> <2.1.348 run-all> | grep -c '^<'` → 56; after `normalize.py` → 54 (cwd `FC`, captured in `FC/logs/plain-diff-run-all.txt`).

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/tools/compare-editdeny.sh.txt:13-27`; `.../tools/normalize.py.txt:39-44`; `FC/logs/compare-editdeny.out`; `FC/logs/plain-diff-run-all.txt`

---

## Claim 23: "`results/which-code-review/fake-api-paths.txt` keeps one partial scratch path, cut mid-path at 100 characters before the mask could match."

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:121`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the committed file; does not cover other result files (none found with a raw `/tmp/claude-1000` path in this pass's reads).
**Legibility-target:** for-orchestrator-synthesis

`fake-api-paths.txt:20`: `head: 'Launching skill: code-review\nBase directory for this skill: /tmp/claude-1000/s/019119643728/scratchp'`; `cr-fake.sh.txt:58` prints `r["head"][:100]`, and `assemble.sh.txt:53` masks only the full scratch prefix, which the cut string no longer contains.

**Evidence:** `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:20`; `.../tools/cr-fake.sh.txt:58`; `.../tools/assemble.sh.txt:53`

---

## Claim 24: Roadmap cites — "close the mod gap ..." and "narrow the auto-approve hook's two over-approvals" (`docs/roadmap.md:44-45`), "make `guard-trusted-writes.py` fail closed ..." (`:55`), "correct the guard comments ..." (`:56`), "This re-run item (`:57`)", and "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt" (`docs/roadmap.md:359-364`)

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:125-126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `docs/roadmap.md` at HEAD (identical to main ded8a10e); does not cover "the decision to keep the guard's file-tool hard tier", which carries no cite.
**Legibility-target:** for-orchestrator-synthesis

`docs/roadmap.md:44` `- **Agent: close the mod gap the probe confirmed**`; `:45` `- **Agent: narrow the auto-approve hook's two over-approvals**`; `:55` `- **Agent: make `guard-trusted-writes.py` fail closed when its taint check raises**`; `:56` `- **Agent: correct the guard comments and the guide the Edit-deny probes contradict**`; `:57` `- **Agent: re-run the 2.1.347 permission and tool probes on 2.1.348**`; `:359` `- **`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt.**`, item continuing through `:364`.

**Evidence:** `docs/roadmap.md:44-45`, `:55-57`, `:359-364`

---

## Claim 25: "[roadmap:359-364] now has its missing case, P8 (R14)"

**Location:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the roadmap names this exact case as uncovered and that P8 tests it; headless only, as the doc says.
**Legibility-target:** for-orchestrator-synthesis

`docs/roadmap.md:364`: "watch Q-476 re-runs it when the version moves, with the case no probe covered (an `Edit(...)` deny on a Bash write while a hook answers `ask`)". P8's `p8-ask.json.txt` is exactly an `Edit(...)` deny plus a Bash hook answering `ask` (Claim 15).

**Evidence:** `docs/roadmap.md:364`; `runs/probe-rerun-2-1-348-2026-12-15/harness/p8-ask.json.txt:1-2`

---

## Claim 26: Commit 2c6d94ef — "Every no-quota probe held on Claude Code 2.1.348: the permission re-test and its corpus, the Edit-deny harness (line for line), and the mod-gap load and side checks. New: P8 (an Edit deny on a Bash write holds against a hook ask), mod-gap 2c and which-code-review paths re-run as fake-API stand-ins. Raw outputs and scripts under runs/probe-rerun-2-1-348-2026-12-15/. ... the skilltool probe was not run (brief); its Skill-tool path ran on the fake API instead"

**Location:** commit 2c6d94ef (message body)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against the outputs checked in Claims 7-25; inherits their scopes (e.g. Claim 16b's control nuance does not touch "held").
**Legibility-target:** for-orchestrator-synthesis

Each sentence maps to backed outputs: Edit-deny line for line (Claim 17), corpus (Claim 13a), mod-gap load/side (Claim 18), P8 (Claim 15), 2c and which-code-review stand-ins (Claims 19a, 20a). The skilltool path ran on the fake API: `fake-api-paths.txt:15` `issued: {"name": "Skill", "input": {"skill": "code-review", "args": "--loop-pass"}}`. Brief criterion 4: "Do not run the which-code-review `skilltool` probe" (`git show 9c83e1c2:docs/working/briefs/2026-12-15-probe-rerun-2-1-348.md`, line 29).

**Evidence:** `git show -s 2c6d94ef`; `runs/probe-rerun-2-1-348-2026-12-15/results/which-code-review/fake-api-paths.txt:15`

---

## Claim 27: Commit f076bc36 — "Main added a line above the cited roadmap items; the cites move by one."

**Location:** commit f076bc36 (message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the roadmap diff between the branch's pre-merge parent (2c6d94ef) and ded8a10e, and f076bc36's own diff.
**Legibility-target:** for-author

`diff <(git show c251c204^1:docs/roadmap.md) <(git show ded8a10e:docs/roadmap.md)` shows `45a46,47` (two new items, "`lite-review.py` crashes ..." and "fix the override-log pre-filter's silent skips"), and `51,54c53,55` with "read a range line in an answers file" leaving the block (re-added at `524a526`). The net shift for the `:54-56` and `:358-363` cites is +1, which f076bc36 applies (`:54`→`:55`, `:55`→`:56`, `:56`→`:57`, `:358-363`→`:359-364`); `:44-45` did not move and was not changed. Precise version: "Main added two items and moved one out of the block; the cites below line 45 move by one."

**Evidence:** `git show f076bc36`; `git diff c251c204^1 ded8a10e -- docs/roadmap.md`

---

## Claims Requiring Attention

### Incorrect
- **Claim 21a** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:100`): says only the which-code-review doc and "its two fact-check reports" cite `REVIEW.md`; seven which-code-review fact-check reports and two `docs/working/feedback/` audits contain it, and the cited `rg` command skips `docs/working/research-*.md` (`.gitignore:27`). List them, or say "its fact-check reports", and cite `git grep` / `rg --no-ignore`.

### Stale
- none

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`; `runs/probe-rerun-2-1-348-2026-12-15/tools/modgap-load.sh.txt:10`): `modgap-load.sh.txt:39`'s version check sets `HOME="$W"` only, with `CLAUDE_CONFIG_DIR` inherited; `harness/run-all.sh.txt:6`, `:47` call `claude --version` under the wrapper's `timeout 600` only.
- **Claim 6** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:33`): "Each one hard-codes ... `BASE=`": true for the six probe scripts, not the five helper scripts in `tools/`.
- **Claim 16b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:63`): "No hook: as R14", but the `echo ok` control RAN with no hook (PROMPTED under `ask`).
- **Claim 19b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:84`): "s5" is never defined in the doc (only in `modgap-deny-fake.sh.txt:7`); add "s5, a control with nothing".
- **Claim 27** (commit f076bc36): main added two roadmap items and moved one out of the block. The +1 shift is right, but it applies only to cites below line 45.

### Unverifiable
- **Claim 3b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:22`, `:24`): the wrapper start/end version lines went to uncommitted stdout.
- **Claim 4** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:29`): init events for the re-test and Edit-deny sessions are not committed.
- **Claim 9** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:35`): pass 1's output is not committed.
- **Claim 11** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:53`, `:59`): R5's stderr line and R11's init tool list are not in committed outputs.
- **Claim 13b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:60`): g12's init `"Bash" in tools` is false, but that init line is not committed.
- **Claim 20b** (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:93`, `:95`): W2's `…/skills/code-review` base-dir tail is cut off at 100 characters, and W4's "forked" (`parent_tool_use_id`) is not in the committed output.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348/docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348.md, structured per the code-fact-check skill, with header lines `**Commit:** f076bc36` and `**Replication:** k=1 (loop pass, decision 031)`.
- Answered: yes. All 12 focus areas were checked. The doc's verdict ("no row changed; every no-quota result held on 2.1.348") survives: every comparison row this pass re-read from raw output matches, and the Edit-deny comparison and Appendix extraction were re-executed and reproduced exactly.
- Out of scope: R0-R4, R6, R7 and R10 were not re-read line by line against the 2.1.347 doc (R8, R9, R12-R15 were). No `claude` binary was run and no probe was re-executed (brief: no `claude`, no network).
- Escalate: Claim 21a, the citation list in "What changed", is a factual error in the doc, but it does not change any verdict. Six unverifiable atoms (3b, 4, 9, 11, 13b, 20b) rest on scratch output that was never committed. Either commit it or soften the wording.
- Decisions I made: I treated "each probe script" in the method claim as covering the six temp-dir-creating tools plus the stored `run-all.sh`, and the "byte for byte" claim as covering faithful extraction (checked through the identical P8 diff and the identical `fakeapi.py`/`driver.py`), not files that ran but were never committed.
