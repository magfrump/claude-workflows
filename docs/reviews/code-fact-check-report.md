# Code Fact-Check Report

**Commit:** 009ad132
**Replication:** k=3
**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-15-permission-premises-retest`, branch `research/permission-premises-retest`)
**Scope:** `git diff main...009ad132 -- docs/working/research-2026-12-15-permission-premises-retest.md guides/bare-host-hook-wiring.md` (review pass 2; `docs/reviews/` is the loop's own output, context only)
**Checked:** 2026-12-15
**Total claims checked:** 19
**Summary:** 6 verified, 9 mostly accurate, 0 stale, 3 incorrect, 1 unverifiable

Merged from `code-fact-check-report-r1.md`, `-r2.md` and `-r3.md` (all `Commit: 009ad132`), most severe verdict wins, annotations by union. Each replicate's own claim numbering is in its report. Verified claims are merged into six clusters here.

---

## Claims Requiring Attention

### Incorrect
- Claim 1: the P0 canary abort can be satisfied by a stale log (`docs/working/research-2026-12-15-permission-premises-retest.md:39`)
- Claim 2: P2's hook is called Q-176's nine-string hook (`:115`)
- Claim 3: "a write outside the working directories still prompts" against a hook allow (`:20`, `:140`)

### Mostly Accurate
- Claims 4–12

### Unverifiable
- Claim 13

---

## Claim 1: "`run-all.sh` starts with a canary (P0) ... If it does not, the run stops before any probe command is issued, so a release that ignored `CLAUDE_CODE_SHELL` could not make the commands under test execute."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers run-all.sh's P0 gate on any pass after the first, when `../out/p0-canary/` already exists; does not affect a first pass in a fresh `out/`.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "the gate never checks `QPP-RAN`" · r1+r2+r3: "run-probe.sh never clears `$OUT` and copies logs with errors silenced, so a stale `shell.log` passes the grep" · r3: "the Watch line prescribes exactly this in-place re-run"

The gate greps only the saved log:

```bash
# doc :762-764 (run-all.sh)
grep -q 'qpp-stub-canary' ../out/p0-canary/shell.log 2>/dev/null \
  || { echo "ABORT: the stub shell was not used; nothing else run" >&2; exit 1; }
```

`run-probe.sh` does `mkdir -p "$OUT"` and `cp "$T"/*.jsonl "$T"/*.log … "$OUT"/ 2>/dev/null` (doc :658, :700), and never removes an old `shell.log`. All three replicates seeded a stale log and ran P0 with a real shell. The gate passed, and r3's `touch` really ran.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:658`, `:700`, `:762-764`; `review-final/r1/p0-stale.out`, `review-final/r2/canary-stale.out`, `review-final/r3/exp-canary-and-interpreter.log` (scratchpad)
**Legibility-target:** for-author

---

## Claim 2: "One run uses Q-176's test hook, which approves exactly those nine strings and stays silent on anything else"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:115`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which hook `p2-allow.json` wires; does not change the P2 verdict, since only the nine strings are issued.
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "the run-all.sh comment at :770 carries the same mislabel"

`p2-allow.json` wires `"command": "sh \"$QPP_H/hook-decide.sh\" allow"` (doc :305), and `hook-decide.sh` returns `$1` for every call. Q-176's hook approved only its nine strings via `case "$c" in …` (`docs/working/questions-archive.md:4251-4255`).

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:305`, `:411-412`, `:770`; `docs/working/questions-archive.md:4251-4255`
**Legibility-target:** for-author

---

## Claim 3: "Outside the working directories it holds even against a hook `allow`: `~/.bashrc` still prompted" / summary row 6 "a write outside the working directories still prompts (P3)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:140`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers redirects to `~/.bashrc`, `~/plain-outside.txt`, `/var/tmp/qpp-outside.txt` and `out.txt` under `p3-allowall.json`; does not establish why `~/.bashrc` prompts.
**Replicate verdicts:** r1=Incorrect · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "a protected-path list including `/.bashrc` is the likely cause (Q-091), not tested"

```
PROMPTED  hook=allow | 'ls > ~/.bashrc' | QPP-PROMPTED
RAN       hook=allow | 'ls > ~/plain-outside.txt' | QPP-RAN
RAN       hook=allow | 'ls > /var/tmp/qpp-outside.txt' | QPP-RAN
```

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:20`, `:140`; `review-final/r1/p3x.out` (scratchpad)
**Legibility-target:** for-author

---

## Claim 4: "No path is substituted into a string a shell re-parses"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers hook commands (true) and `@T@` in probe command text; does not establish behaviour with a real shell.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "`fakeapi.py` substitutes the temp dir into Bash command text (`c.replace("@T@", os.getcwd())`); the charset check is the guard"

True for hook commands. Probe commands such as `echo x > @T@/home/.qpp/target.json` (doc :378) get the temp dir substituted after the charset check.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:378`, `:531-533`, `:653-657`
**Legibility-target:** for-author

---

## Claim 5: "A trap removes the temp dir and stops the fake API on every exit."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers normal completion, `exit 1` aborts and a run killed by `timeout`; does not establish SIGKILL.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "the `timeout → driver.py → claude -p` chain survives as an orphan until its own 120 s timeout and can recreate part of the temp dir" · r3: "timeout-killed runs left temp dirs behind"

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:652`, `:758`; `review-final/r2/sigterm.out`, `review-final/r3/exp-trap-timeout.log` (scratchpad)
**Legibility-target:** for-author

---

## Claim 6: "`python3 -c 'open("/x","w")'` (allow `Bash(python3:*)`) RAN" as evidence that an interpreter write escapes Edit deny

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:165`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the interpreter row of P6; the conclusion holds.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2+r3: "`/x` is outside `Edit(~/.qpp/**)`; a python3 write into `~/.qpp/target.json` also RAN"

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:21`, `:165`, `:170`; `review-final/r2/p6x.out` (scratchpad)
**Legibility-target:** for-author

---

## Claim 7: P7 "the target files exist (`QPP_FIXTURES=1`)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:176`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which fixtures `run-probe.sh` creates; does not change any P7 verdict.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "only `settings.json`, `x/` and `secret.txt` are created; `settings.local.json` and `nb/n.ipynb` do not exist"

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:176`, `:665-669`
**Legibility-target:** for-author

---

## Claim 8: "two where an allow rule matches but the hook declines or fails closed"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:217`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the categorisation of the 26 SILENT/RAN rows; the count of 26 is right.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "g00 (bare `Bash` allow) and g13 (`Bash(ls *)`) also match `ls -la` natively: four, not two"

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:217`; `corpus/plan.json` (scratchpad)
**Legibility-target:** for-author

---

## Claim 9: three observable states, with DENIED meaning "refused before any prompt"; summarize.py "any other error (denied before running)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:31-35`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers summarize.py's labels; P7's table reads the NotebookEdit row correctly.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r1+r3: "a tool-validation error (NotebookEdit 'File has not been read yet') is labelled DENIED"

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:31-35`, `:712-714`, `:737-738`
**Legibility-target:** for-author

---

## Claim 10: plan.py "Dedupe commands within a group; keep every test name for the report."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:903`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded test names; does not affect any count.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=—
**Replicate annotations:** r1: "all 191 calls record test `?`: `BATS_TEST_DESCRIPTION` does not reach the hook"

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:903`; `corpus/calls.jsonl` (scratchpad)
**Legibility-target:** for-author

---

## Claim 11: corpus table read as the hook's decision for each of the 168 distinct calls

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:201-207`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers how compare.py assigns one decision per (group, command); no count changes.
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate
**Replicate annotations:** r3: "g07 and g16 `ls -la` saw both ALLOW and SILENT under the same rules; counted by the first call"

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:964-976`; `corpus/plan.json` (scratchpad)
**Legibility-target:** for-author

---

## Claim 12: gotcha quote "Ignoring 2 permissions.allow entries from .claude/settings.json: this workspace has not been trusted"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:43`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the quoted stderr text; the behaviour reproduces.
**Replicate verdicts:** r1=Verified · r2=Unverifiable · r3=Verified
**Replicate annotations:** r2: "no saved output holds the 'Ignoring 2' wording; P4b's saved stderr says 'Ignoring 1 … entry'"

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:43`, `:147`; `out/p4b-native/driver.err` (scratchpad)
**Legibility-target:** for-author

---

## Claim 13: "four full passes of `run-all.sh` ... and two corpus passes"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:37`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the saved run records; each replicate's own extra pass agreed.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1+r2+r3: "only three run-all outputs and one corpus compare.out are saved" (paraphrased — no quote available because the claim concerns files that are absent)

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:37`; scratchpad `run-all.out`, `run-all-2.out`, `run-all-3.out`, `corpus/compare.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: every `file:line` citation in the doc and the guide

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:229-239`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hooks, wiring.json, three bats files, roadmap 348-352, log rows 53/64 and Q-082/Q-176/Q-177 at 009ad132; does not establish that they stay current after follow-up edits.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "the roadmap item's own scenario (an Edit deny on a Bash write with a hook ask) was not probed; P1 covers a Bash(...) deny"

**Evidence:** `hooks/guard-trusted-writes.py:16-18`, `hooks/auto-approve-allowed-commands.sh:54-55`, `hooks/wiring.json:38-50`, `docs/roadmap.md:348-352`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: probe verdicts P0–P7 and the summary table

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:13-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless runs on 2.1.347 in this container; does not establish the interactive TUI.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "a hook that logs the tool name confirmed the single p7-ask hook-log line is the control call"

All three re-ran `run-all.sh`, in 14–15 s, and got output identical to `run-all-3.out` with temp-dir names masked.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:13-23`; `review-final/r1/run-all-rerun.out`, `review-final/r2/rerun.out`, `review-final/r3/run-all.r3.out` (scratchpad)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: corpus counts (191 calls, 22 groups, 15 skipped, 35/37 tests, 30+13+2=45, 45+97+26=168) and 49 sessions with success envelopes

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:195-207`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved and re-run corpus outputs; does not establish the corpus's coverage of real use.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:195-207`; `review-final/r3/compare.r3.default.out`, `review-final/r3/envelopes.log` (scratchpad)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: Appendices A and B and the 37-file input listing match the harness files byte for byte

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:276-980`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the files at review time; does not establish that later harness edits are mirrored.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:276-980`; `review-final/r1/cmp.py`, `review-final/r3/appendix-bytecmp.log` (scratchpad)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: env-passed `QPP_H`/`QPP_W`, path charset refusal, `--strict-mcp-config`, no `--bare`

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers run-probe.sh as quoted; does not establish behaviour under managed settings in `/etc/claude-code/`.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "a path with a space and one with `$(id)` were both refused with exit 1"

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:653-657`, `:684-693`; `review-final/r2/charset.out` (scratchpad)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: guide paragraph: the guard defers, the deny rules stay required, and in a headless run on 2.1.347 a deny rule held against a hook "ask" for Bash, Write and Edit

**Location:** `guides/bare-host-hook-wiring.md:90-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers P1, P4d and P7 results and the guard's defer branch; does not establish the interactive TUI or NotebookEdit.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `guides/bare-host-hook-wiring.md:90-98`, `hooks/guard-trusted-writes.py:568-572`
**Legibility-target:** for-orchestrator-synthesis

---

## Escalations

- `docs/working/research-2026-12-15-permission-premises-retest.md:261-270` · r3 · addressee: orchestrator. The roadmap item's own scenario was not probed: an `Edit(...)` deny on a Bash write with a hook `ask`.

## Verdict stability

- Total clusters: 19.
- Clusters where every replicate that reported agreed: 13.
- Clusters where verdicts disagreed: 6.
  - Claim 2: r1=Incorrect, r2=Mostly, r3=Mostly.
  - Claim 4: r1=Mostly, r2=Verified, r3=Verified.
  - Claim 5: r1=Verified, r2=Mostly, r3=Mostly.
  - Claim 6: r1=Verified, r2=Mostly, r3=Mostly.
  - Claim 12: r1=Verified, r2=Unverifiable, r3=Verified.
  - Claim 3: single-replicate detection.
- Agreement rate: 13/19 (68%).
