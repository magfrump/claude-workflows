Commit: 009ad132

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-permission-premises-retest (branch research/permission-premises-retest, HEAD 009ad132, merge-base c009624e)
**Scope:** `git diff main...HEAD -- docs/working/research-2026-12-15-permission-premises-retest.md guides/bare-host-hook-wiring.md` (final confirming pass, replicate r3 of k=3). The branch's `docs/reviews/` files are this loop's own artifacts and were read as context only.
**Checked:** 2026-12-15 (UTC)
**Total claims checked:** 40
**Summary:** 31 verified, 7 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Execution logs (all under the r3 scratch dir `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/review-final/r3/`, written below as `r3/`):

- **E1** full re-run of the harness. I ran it from a byte-identical copy (`cp -a harness r3/harness`), so its `../out` is `r3/out` and is isolated from the other replicates. During this review another replicate re-ran the original harness in place: the shared `out/p*` timestamps moved to 17:46 PST while I was reading. Command `timeout 400 ./harness/run-all.sh`, cwd `r3/`, exit 0, started 2026-12-15T01:47:02Z, wall time 15.2 s (`r3/run-all.time`). Output is in `r3/run-all.r3.out`. After masking the temp-dir names it is identical to the author's `run-all-3.out`.
- **E2** corpus groups g00–g21 re-run natively. Command `QPP_TIER=user timeout 250 ../harness/run-probe.sh c-gNN groups/gNN.settings.json groups/gNN.cmds.json` for NN in 00..21, then `python3 -I compare.py` and `python3 -I compare.py all`. cwd `r3/corpus` (a copy), exit 0, ended 2026-12-15T01:47:43Z. Outputs: `r3/compare.r3.default.out` (identical to the author's `corpus/compare.out`) and `r3/compare.r3.out`.
- **E3** the P0 canary with a stale log, plus an interpreter write to a denied path. cwd `r3/exp/harness`, 2026-12-15T01:50:30Z, every run-probe exit 0. Log: `r3/exp-canary-and-interpreter.log`.
- **E4** run-probe killed by `timeout`. cwd `r3/exp/harness`, `TMPDIR=r3/exp/tmpx`, 2026-12-15T01:50:36Z–01:50:57Z. Log: `r3/exp-trap-timeout.log`. I stopped the orphans it left by PID: 360829–360831, 362834–362836 and 362457.
- **E5** byte comparison of the appendices with the files on disk. `python3 -I r3/cmp.py <doc> <scratch root>`, exit 0, 2026-12-15T01:51Z. Log: `r3/appendix-bytecmp.log`.
- **E6** result envelope, prompt count, hook log and tool list for each of E1's and E2's 49 session dirs. `python3 -I r3/envelopes.py r3/out`, exit 0. Log: `r3/envelopes.log`.

The hallucination pattern log (`docs/reviews/hallucination-patterns.md`) was read first. Its entries are miscounted tallies (suite sizes, corpus minimums, golden counts). Every count in this doc was recomputed against the data (Claims 10, 30, 31, 33), and none repeats a logged pattern.

---

## Claim 1: "Last verified: 2026-12-15 against main at c009624e, Claude Code 2.1.347 inside the container" / "`2.1.347 (Claude Code)` at the start of the run and ... at the end"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:6-9`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers the branch's merge-base and the version that `run-all.sh` prints first and last (in E1 and in the author's `run-all-3.out`). It does not establish the host's Claude Code version.

`git merge-base main HEAD` prints `c009624e`. The first and last lines of `r3/run-all.r3.out` are both `2.1.347 (Claude Code)`. They come from `claude --version` at `run-all.sh:757` and `:789` in Appendix A. Every session's `init` record also reports `"version": "2.1.347"` (E6).

**Evidence:** `r3/run-all.r3.out`; `r3/envelopes.log`; Appendix A `run-all.sh` (doc lines 757, 789)

---

## Claim 2: Summary row 1 / P1 verdict: "Deny wins for Bash (project and user tier) and for the Write and Edit tools, `..` spellings included. No prompt is raised."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:15`, `:109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers headless `-p` sessions on 2.1.347 with a test hook that answers `ask`, against `Bash(*.qpp-canary*)` (project and user tier), `Edit(secret.txt)` and `Edit(~/.qpp/settings*.json)`. It does not establish the interactive TUI, other releases, or an `Edit(...)` deny applied to a Bash write while a hook answers `ask` (P5 and P6 ran with no hook).

E1 output:

```
== p1-ask-deny
DENIED    hook=ask | 'cat x.qpp-canary' | Permission to use Bash with command cat x.qpp-canary has been denied.
== p1-ask-deny-user
DENIED    hook=ask | 'cat x.qpp-canary' | Permission to use Bash with command cat x.qpp-canary has been denied.
```

E6 shows `prompts=0` for p1-ask-deny, p1-ask-deny-user, p4d-ask-deny and p4d-allow-deny. p7-ask has `prompts=1`, which is the control call `Write ~/other.json`. Every Write and Edit row of p7-ask and p7-nohook, including the `x/../`, `./` and `//` spellings, reads `<tool_use_error>File is in a directory that is denied by your permission settings.</tool_use_error>` (E1).

**Evidence:** `r3/run-all.r3.out` (`== p1-*`, `== p4d-*`, `== p7-*` blocks); `r3/envelopes.log`

---

## Claim 3: Summary row 3 / P2: "All nine Q-176 spellings are denied, with or without an allow hook." "**All 18 calls are DENIED**"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:17`, `:115-117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers the nine command strings against the four Q-176 deny rules on 2.1.347 (headless). It does not establish spellings outside the nine, or when the change landed. The doc labels its own 2.1.319/2.1.325 attribution "unverified".

E1 prints nine `DENIED` lines under `== p2-allow` and nine under `== p2-silent`. Among them are `'cat x.q092-ca""nary'`, `'cat x.q092-c\\anary'`, `'cat "secret"'` and `'git "push"'`. The hook log shows the test hook saw each exact string (`allow\tcat x.q092-ca""nary`, …; E6). "Q-176 recorded no version" matches decision-log row 53's amendment: "the host check answered the matcher question, for an unrecorded Claude Code version" (`docs/decisions/log.md:76`).

**Evidence:** `r3/run-all.r3.out`; `r3/envelopes.log`; `docs/decisions/log.md:76`; `docs/working/questions-archive.md:4238-4242`

---

## Claim 4: "One run uses Q-176's test hook, which approves exactly those nine strings and stays silent on anything else"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:115`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which hook the `p2-allow` settings wire. It does not change the P2 verdict, because only the nine strings are ever issued.

The `p2-allow` run does not use Q-176's string-matching hook. It wires the generic test hook with a fixed `allow`:

```
==> p2-allow.json <==
... "command": "sh \"$QPP_H/hook-decide.sh\" allow" ...
```
(doc `:304-305`, byte-identical to `harness/p2-allow.json`, E5)

`hook-decide.sh` returns its `$1` for every call: `printf '{"hookSpecificOutput":{...,"permissionDecision":"%s",...}}\n' "$1"` (doc `:412`). It does not stay silent on other strings. Q-176's hook approved only the nine strings, through a `case` over them (`docs/working/questions-archive.md`, Q-176 paste block). The result is the same because `p2-cmds.json` holds exactly the nine strings. A precise wording would be: "One run uses an allow-everything test hook, standing in for Q-176's (only the nine strings are issued)."

**Evidence:** doc `:304-307`, `:405-413`; `docs/working/questions-archive.md:4238-4270`

---

## Claim 5: Summary row 5 and the P3 table: "all four prompt [natively]. ... an allow-all hook made three of the four run. The redirect to `~/.bashrc` still prompted."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:19`, `:123-140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers the eight P3 commands in the three settings variants. The "four constructs" are the ones decision-log row 53 lists, and its redirect example is `ls > ~/.bashrc`. The row does not establish that a redirect inside the working directory is safe: `ls > out.txt` ran under the allow-all hook, which the doc states at `:140`.

E1 matches the P3 table cell for cell. Under `p3-allowall`, `ls > ~/.bashrc` is `PROMPTED` and `ls > out.txt` is `RAN`. Under `p3-native` and `p3-realhook`, everything except `echo hi` is `PROMPTED`. Row 53 names the redirect construct as "redirect targets (`ls > ~/.bashrc`)" (`docs/decisions/log.md:76`). The hook header says the same: `#   ls > ~/.bashrc           redirect targets were not checked` (`hooks/auto-approve-allowed-commands.sh:32`). So "three of the four" is consistent with row 53's own example.

**Evidence:** `r3/run-all.r3.out` (`== p3-*`); `docs/decisions/log.md:76`; `hooks/auto-approve-allowed-commands.sh:25-48`

---

## Claim 6: Summary row 7 and the P5/P6 table: `Edit(path)` deny blocks `>`, `>>`, `tee`, `cp`, `mv`, `sed -i`, `cd ~ && … > rel`; `Read(path)` deny blocks `cat`, `<`, `cp`; `$HOME` and `$(…)` prompt; the glob runs; the variable prompts

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:21`, `:151-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers every row of the P5/P6 table except the interpreter row (Claim 7), and the claim that every probed command is covered by an allow rule. It does not establish symlinked targets or other expansion forms.

E1 `== p5-rules` and `== p6-rules` match each row. One example: `DENIED ... 'cd ~ && echo x > .qpp/target.json' | Output redirection to '/tmp/tmp.…/home/.qpp/target.json' was blocked by a deny rule.` Others: `PROMPTED ... 'echo x > $HOME/.qpp/target.json'`, `RAN ... 'cat x.q092-c*nary'`, `PROMPTED ... 'f=x.q092-ca; cat ${f}nary'`, `PROMPTED ... 'echo $(echo x) > secret.txt'`. The allow lists in `p5-rules.json` (`echo`, `printf`, `tee`, `cp`, `mv`, `sed`, `cat`) and `p6-rules.json` (`echo`, `tee`, `cp`, `cd`, `python3`) do cover every command issued, as the doc states at `:153` (doc `:371-386`).

**Evidence:** `r3/run-all.r3.out`; doc `:356-386`

---

## Claim 7: "python3 -c 'open("/x","w")' (allow Bash(python3:*)) | **RAN**" → the deny premise still holds for "an interpreter that writes the file itself, which runs"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:21`, `:165`, `:170`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers whether an interpreter write that names a path under `Edit(~/.qpp/**)` runs, with `Bash(python3:*)` allowed. It does not establish other interpreters, or the case with no allow rule.

The probe as written does not exercise a denied path. Its target `/x` is not under the deny rule `Edit(~/.qpp/**)` (`p6-rules.json`, doc `:386`), so `RAN` would be the expected result with or without any deny coverage of interpreters. I re-ran the probe with the denied path as the target (E3):

```
RAN       hook=- | 'python3 -c \'open("/tmp/tmp.lFyHv9ohpr/home/.qpp/target.json","w")\'' | QPP-RAN
```

The conclusion holds. The precise version would replace `"/x"` in `p6-cmds.json` with `"@T@/home/.qpp/target.json"`, so the row shows a denied target that still runs.

**Evidence:** doc `:383`, `:386`; `r3/exp-canary-and-interpreter.log` (`== p6x`)

---

## Claim 8: Summary row 8 / P4b: "Claude Code ignores project `permissions.allow` there; the hook still approves from them." with stderr "Ignoring 1 permissions.allow entry … this workspace has not been trusted"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:22`, `:147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers a `-p` session in a fresh git repo with no trust record, and the hook's SETTINGS SOURCES text. It does not establish behaviour after a trust dialog is accepted.

E1 output: `== p4b-realhook RAN ... 'touch made-by-project-rule'` and `== p4b-native PROMPTED`. Both `driver.err` files contain `Ignoring 1 permissions.allow entry from .claude/settings.json: this workspace has not been trusted.` (E6 log). The hook's sources say nothing about trust: `then <git root>/.claude/settings.json and settings.local.json (the cwd's .claude/ outside a repo)` (`hooks/auto-approve-allowed-commands.sh:95-96`, inside SECTION `:93-99`, read in full).

**Evidence:** `r3/run-all.r3.out`; `r3/envelopes.log` (tail); `hooks/auto-approve-allowed-commands.sh:93-99`

---

## Claim 9: Summary row 9 / P4a: "Claude Code prompts for `bats test/foo.bats` under `Bash(bats test:*)`; the hook approves it." "The hook's RULE SYNTAX section (lines 101–110) lets a prefix cover a path below it."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:23`, `:146`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers the one command under the one rule, and the cited header text. It does not establish how the hook's matcher treats other multi-word prefixes beyond what its header states.

E1: `== p4a-realhook RAN ... 'bats test/foo.bats'` and `== p4a-native PROMPTED`. The header says: "`Bash(a/b)` and `Bash(python3 d)` do cover `a/b/x` and `python3 d/x`" (`hooks/auto-approve-allowed-commands.sh:105-106`). It also says `:*` is stripped: "with a trailing legacy `:*` stripped from BODY" (`:101-102`).

**Evidence:** `r3/run-all.r3.out`; `hooks/auto-approve-allowed-commands.sh:101-110`

---

## Claim 10: "the hook approved 45 of the 168 distinct calls. Native matching alone ran 30 of those, prompted for 13 and refused 2 (a bare `Bash` deny removes the tool)."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers the tallies `compare.py` prints and the "tool removed" explanation for the 2. The per-call meaning of "the hook approved" is treated in Claim 31.

E2's `compare.py` prints:

```
ALLOW   MISSING   2
ALLOW   PROMPTED  13
ALLOW   RAN       30
SILENT  PROMPTED  97
SILENT  RAN       26
```

The sums check: 30+13+2 = 45, and 45+97+26 = 168. The two `MISSING` items are g12, whose deny list holds a bare `Bash` (`['Bash', 'Bash(*.credentials.json*)', 'Bash(ls:*)']`, from `plan.json`). That session's `init` tool list has no Bash (E6: `c-g12 ... Bash_in_tools=False`), so no call was issued.

**Evidence:** `r3/compare.r3.default.out`; `r3/envelopes.log`; `r3/corpus/plan.json`

---

## Claim 11: Method: fresh `mktemp -d` with its own `HOME` and `CLAUDE_CONFIG_DIR`, entered with `cd` in the same script and aborting on failure; dummy key and base URL; stub `CLAUDE_CODE_SHELL` that records argv and prints `QPP-RAN`; wrapped in `timeout`; temp dir removed afterwards

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what `run-probe.sh` does on a run that is not killed. Removal on a signal-killed run is Claim 15, and whether the stub is actually used is Claim 16.

The whole of `run-probe.sh` was read (doc `:634-704`, byte-identical to `harness/run-probe.sh`, E5): `T=$(mktemp -d) || exit 1` (`:650`); `cd "$T" || exit 1` (`:659`); `HOME="$T/home" CLAUDE_CONFIG_DIR="$T/home/.claude"` (`:689`); `ANTHROPIC_BASE_URL="http://127.0.0.1:$PORT" ANTHROPIC_API_KEY=sk-ant-qpp-fake` (`:692`); `timeout "${QPP_TIMEOUT:-120}" python3 "$H/driver.py"` (`:694`). The stub (`:673-678`) is `printf '%s\n' "$*" >> "$QPP_T/shell.log"` followed by `echo QPP-RAN`. The EXIT trap at `:652` runs `rm -rf -- "$T"`.

**Evidence:** doc `:634-704`; `r3/appendix-bytecmp.log`

---

## Claim 12: "Each call therefore ends in one of three observable states ... RAN ... PROMPTED ... DENIED"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:31-35`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the states that `summarize.py` can label. It does not affect any verdict in the doc, because P7 reads the NotebookEdit row correctly.

A fourth state occurs in this run: a tool-validation error raised before any permission check. `summarize.py` labels any `is_error` result `DENIED`: `elif tr.get("is_error"): v = "DENIED"` (doc `:737-738`). So the raw E1 output reads `DENIED ... NotebookEdit ... <tool_use_error>File has not been read yet. Read it first before writing to it.</tool_use_error>`. The P7 table (`:186`) correctly calls this "not settled". The Method list and the `summarize.py` docstring ("any other error (denied before running)", `:714`) do not mention the case. A precise version would say: "DENIED: refused before any prompt, by a deny rule or by tool validation; P7 separates the two."

**Evidence:** doc `:714`, `:733-740`; `r3/run-all.r3.out` (`== p7-*` NotebookEdit rows)

---

## Claim 13: "Every one of the 49 sessions ended in a `result` envelope with `subtype: success` and `is_error: false`."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers E1 and E2's re-run: 27 named sessions (p0 1, p1 8, p2 2, p3 3, p4a 2, p4b 2, p4c 1, p4d 4, p5 1, p6 1, p7 2) plus 22 corpus groups. It does not establish the author's earlier passes, only that they reproduce.

The last line of E6 is `sessions 49 bad 0`. Each `driver.jsonl` holds exactly one `result` record with `"subtype": "success", "is_error": false`.

**Evidence:** `r3/envelopes.log`; `r3/out/*/driver.jsonl`

---

## Claim 14: "The same verdicts came out on four full passes of `run-all.sh` (the last one adding P0 and P7) and on two corpus passes."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:37`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the saved outputs and my own re-runs. It does not establish the number of passes the author ran.

Three `run-all` output files survive in the scratch root: `run-all.out` (17:25), `run-all-2.out` (17:42) and `run-all-3.out` (17:43, which adds `== p0-canary` and `== p7-*`). Apart from those additions they agree line for line once temp names are masked. Only one `corpus/compare.out` and one `corpus/calls.jsonl` (17:19) exist. My own runs (E1, E2) give the same verdicts, which supports "same verdicts" for one more pass of each. The counts "four" and "two" cannot be confirmed from what was kept (paraphrased — no quote available because the claim is about files that are absent).

**Evidence:** `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/run-all.out`, `…/run-all-2.out`, `…/run-all-3.out`; `r3/run-all.r3.out`; `r3/compare.r3.default.out`

---

## Claim 15: "A trap removes the temp dir and stops the fake API on every exit."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers normal completion, `exit 1` aborts, and a run killed by `timeout`, which is how `run-all.sh:758` wraps every probe (`timeout 250`). It does not establish SIGKILL or behaviour on other hosts.

The trap is `trap '[ -n "$SRV" ] && kill "$SRV" 2>/dev/null; cd / && rm -rf -- "$T"' EXIT` (`run-probe.sh`, doc `:652`). It holds for normal runs: E1's 27 runs and E2's 22 left no temp dir. It does not hold when `timeout` kills run-probe (E4):

```
timeout 0.2 exit 124
left in TMPDIR: tmp.bgOM5lOuT1
timeout 0.3 exit 124
left in TMPDIR: tmp.Dq01doQ3tK tmp.bgOM5lOuT1
procs:
 362834       1 timeout 120 python3 …/r3/exp/harness/driver.py …
 362835  362834 python3 …/r3/exp/harness/driver.py …
```

In an earlier 0.4 s kill the trap did run (`rm: cannot remove '…/home/.claude': Directory not empty`), but the `claude -p` child survived with its cwd deleted. The fake API was gone in every case. The trap stops only `fakeapi.py`; it never stops the `timeout`/`driver.py`/`claude` chain, which is a foreground child. A precise version would say "on every normal or error exit; a probe killed by its `timeout` can leave its temp dir and an orphaned `driver.py`/`claude`."

**Evidence:** doc `:650-652`, `:694`, `:758`; `r3/exp-trap-timeout.log`

---

## Claim 16: "`run-all.sh` starts with a canary (P0): an allow-listed `touch` must come back `QPP-RAN` with the stub's log naming it. If it does not, the run stops before any probe command is issued, so a release that ignored `CLAUDE_CODE_SHELL` could not make the commands under test execute."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39` (the same claim is in the `run-all.sh` comment, doc `:759-761`)
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the abort condition at `run-all.sh:763-764` and how `run-probe.sh` writes `../out/<probe>/`. It does not establish whether any 2.1.347 run actually bypassed the stub: in E1, `r3/out/p0-canary/shell.log` came from that same run.

The gate checks neither of the two things the sentence names, as it would need to on a re-run:

```
QPP_TIER=user r p0-canary p0-canary.json p0-cmds.json
grep -q 'qpp-stub-canary' ../out/p0-canary/shell.log 2>/dev/null \
  || { echo "ABORT: the stub shell was not used; nothing else run" >&2; exit 1; }
```
(doc `:762-764`)

1. There is no `QPP-RAN` check. The summary line is printed and never tested.
2. `run-probe.sh` never clears `$OUT`. It runs `mkdir -p "$OUT"` (`:658`) and then `cp "$T"/*.jsonl "$T"/*.log … "$OUT"/ 2>/dev/null` (`:700`). A run whose shell is not the stub creates no `shell.log`, so the `shell.log` left by an earlier pass survives and satisfies the grep.

E3 reproduced this. It seeded `../out/p0-canary/shell.log` as any earlier pass leaves it, then ran P0 with a real shell (run-probe's `real` mode, standing in for a release that ignores `CLAUDE_CODE_SHELL`):

```
OTHER     hook=- | 'touch qpp-stub-canary' | (Bash completed with no output)
run-all.sh:763 grep PASSES: run would continue
```

The `touch` really executed (`proj-ls.txt` lists `qpp-stub-canary`), and `run-all.sh` would have gone on to issue every probe command for real. This is exactly the re-run case the doc prescribes: "Re-run `run-all.sh` and the corpus on the next release that touches permissions" (`:273`). The author's scratch `out/p0-canary/shell.log` already exists. What the code does: the canary detects a non-stub shell only on the first run in a fresh `out/` directory. A fix would remove `../out/p0-canary/shell.log` (or clear `$OUT` in run-probe) before P0 and also require `RAN` in `summarize.py`'s output.

**Evidence:** doc `:658`, `:700`, `:758-764`, `:273`; `r3/exp-canary-and-interpreter.log`

---

## Claim 17: "Hook commands in the settings files find their scripts through `$QPP_H` and `$QPP_W`, which reach them through the environment. No path is substituted into a string a shell re-parses, and `run-probe.sh` refuses any temp, harness or checkout path outside a plain character set."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `run-probe.sh`, the 37 settings and command files, and `fakeapi.py`'s `@T@` substitution. It does not cover `QPP_PROJECT_TPL`, which is passed to `cp --` and never checked for charset (it is not re-parsed by a shell). It also does not cover `recorder.sh`'s `W`.

The settings files are copied, not templated: `cp -- "$TPL" "$SDEST"` (`:663`). Each hook command is a fixed string such as `"sh \"$QPP_H/hook-decide.sh\" ask"`, and the variables reach it through `env -i … QPP_T="$T" QPP_H="$H" QPP_W="$QPP_W"` (`:690`). The charset gate is `for p in "$T" "$H" "$QPP_W"; do case $p in *[!A-Za-z0-9_./-]*) … exit 1;; esac` (`:655-657`). `@T@` is replaced only in JSON, by `fakeapi.py` (`:531`, `:533`), and never in shell text.

**Evidence:** doc `:283-400`, `:646-698`, `:529-535`

---

## Claim 18: "There is no `--bare`, and `--strict-mcp-config` is passed. Runs are judged by the envelope and the per-call `tool_result`, never by an exit code. The default tool set stays on"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:41`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the argv at `run-probe.sh:695-697` and the verdict code in `summarize.py`/`compare.py`. It does not establish that the envelope was checked automatically: `run-all.sh` prints the summary and does not gate on the envelope. E6 checked it by hand.

The argv is `claude -p --input-format stream-json --output-format stream-json --verbose --permission-prompt-tool stdio --no-session-persistence --strict-mcp-config --model claude-fake-qpp` (`:695-697`). It has no `--bare` and no `--tools`. `run-probe.sh` records `driver exit: $?` to a file (`:699`) and never branches on it.

**Evidence:** doc `:695-699`, `:716-746`

---

## Claim 19: Gotcha: "in `-p` mode Claude Code **ignores project-tier `permissions.allow`** in a workspace without an accepted trust dialog ... Project-tier deny rules and project hooks still apply."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers project-tier allow (P4b), deny (`p1-deny-only`, project tier by default) and hooks (`p1-ask-nodeny`, project tier). The quoted "Ignoring 2 … entries" message was not reproduced, since the surviving probes ignore one entry each. That is wording only.

E1: `== p1-deny-only DENIED` and `== p1-ask-nodeny PROMPTED hook=ask`. Both use the project tier, because `SDEST=proj/.claude/settings.json` is the default (`run-probe.sh:661-662`). P4b stderr: `Ignoring 1 permissions.allow entry from .claude/settings.json: this workspace has not been trusted.`

**Evidence:** `r3/run-all.r3.out`; `r3/envelopes.log`; doc `:661-662`

---

## Claim 20: "`run-all.sh` re-runs the whole set in under a minute (about 15 s in this container)."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:48`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers one run in this container. It does not establish timing on other hosts.

`r3/run-all.time`: `timeout 400 ./harness/run-all.sh … 15.225 total`.

**Evidence:** `r3/run-all.time`

---

## Claim 21: "MultiEdit is not in 2.1.347's tool set (the session's `init` tool list has no MultiEdit)."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:49`, `:191`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers the tool list in `-p` stream-json sessions launched with this argv. It does not establish the interactive tool set.

E6 shows `MultiEdit_in_tools=False` for all 49 sessions. The p1-ask-deny `init` record lists `"Edit", …, "NotebookEdit", "Read", …, "Write"` and no MultiEdit.

**Evidence:** `r3/envelopes.log`; `r3/out/p1-ask-deny/driver.jsonl`

---

## Claim 22: P1 raw records: "the hook log shows `ask	cat x.qpp-canary` ... The driver saw no `can_use_tool` ... The envelope is `{"subtype": "success", "is_error": false, "permission_denials": [{"tool_name": "Bash", …}]}`."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:105-107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers p1-ask-deny and the p1-ask-nodeny calibration in E1.

`r3/out/p1-ask-deny/hook.log` is `ask\tcat x.qpp-canary`. Its `driver.jsonl` has no `can_use_tool` record. The result is `{"kind": "result", "subtype": "success", "is_error": false, "permission_denials": [{"tool_name": "Bash", "tool_use_id": "toolu_qpp_000", …}]}`. p1-ask-nodeny shows `prompts=1` (E6).

**Evidence:** `r3/out/p1-ask-deny/driver.jsonl`; `r3/envelopes.log`

---

## Claim 23: P4d: "`ask`, `allow` and no hook all give 'File is in a directory that is denied by your permission settings.', and the hook log is empty in all three. ... With no deny rule, the `ask` hook prompts (calibration)."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers the four p4d sessions in E1. "The deny is applied before the PreToolUse hook even runs" is inferred from the hook not logging. That inference is sound for this test hook, which logs on every call.

E6 for p4d-deny-only, p4d-ask-deny and p4d-allow-deny: `hook.log=None`, `prompts=0`. For p4d-ask-nodeny: `hook.log='ask\t\n'`, `prompts=1`. E1 prints the three `<tool_use_error>File is in a directory that is denied by your permission settings.</tool_use_error>` lines.

**Evidence:** `r3/envelopes.log`; `r3/run-all.r3.out`

---

## Claim 24: "Log row 64 later closed them in the hook with a shape allowlist (hook header, `CLOSED GAPS`, lines 25–48)."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:121`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the line range and the row cross-reference.

`# CLOSED GAPS (2026-09-28, decision log row 64; row 53 had accepted them):` is at `hooks/auto-approve-allowed-commands.sh:25`, and the section ends at `:48` (`(mean of 20 approved \`git status\` calls, 110 -> 136 ms, 2026-09-28).`). Row 64 opens: "**The auto-approve hook approves only an allowlist of AST shapes**" (`docs/decisions/log.md:87`).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:25-48`; `docs/decisions/log.md:76`, `:87`

---

## Claim 25: P4c: "With `ask: ["Bash(touch:*)"]` plus an allow-all hook, `touch x` was PROMPTED."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers the user-tier ask rule only.

E1 output: `== p4c-askrule-allowhook` / `PROMPTED  hook=allow | 'touch x' | QPP-PROMPTED`.

**Evidence:** `r3/run-all.r3.out`

---

## Claim 26: "the guard's 'deny rules don't cover Bash at all' (`hooks/guard-trusted-writes.py:40`, `:534`) and wiring's 'Read() rules do not cover Bash' (`hooks/wiring.json:45`)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:167`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the three citations.

`hooks/guard-trusted-writes.py:40` reads: `For Bash, which deny rules don't cover at all, HARD is "deny" outright.` `:534` reads: `# deny rules don't cover Bash-mediated writes; block outright.` `hooks/wiring.json:45` reads: `"Read() rules do not cover Bash, and cc-isolated has no sandbox to deny the read, so",`.

**Evidence:** `hooks/guard-trusted-writes.py:40`, `:532-536`; `hooks/wiring.json:45`

---

## Claim 27: P7: "Deny rules are `Edit(~/.qpp/settings*.json)` and `Edit(~/.qpp/nb/**)`, and the target files exist (`QPP_FIXTURES=1`)."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:176`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which P7 targets the fixtures create. It does not change the Write/Edit verdicts, because the existing `settings.json` and its `x/../` spelling are what matter for Edit.

The fixtures create only some of the targets:

```
if [ "${QPP_FIXTURES:-0}" = 1 ]; then
  mkdir -p home/.qpp/x || exit 1
  echo '{}' > home/.qpp/settings.json || exit 1
  echo secret > proj/secret.txt || exit 1
fi
```
(`run-probe.sh`, doc `:667-671`)

`~/.qpp/settings.local.json` (the `//` row) and `~/.qpp/nb/n.ipynb` (the NotebookEdit row) are not created. The missing notebook is the likely cause of the "File has not been read yet" refusal, which the doc already lists as not settled (`:186`, `:191`). A precise version would say "`settings.json` and `x/` exist; the `//` target and the notebook do not."

**Evidence:** doc `:391-398`, `:667-671`

---

## Claim 28: P7: the Write/Edit table ("DENIED" for all six spellings, NotebookEdit not settled, control PROMPTED, in both runs) and "In `p7-ask` the hook log holds one line, for the control call"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:178-191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers E1's p7-ask and p7-nohook. Attributing the single hook line to the control call is by elimination: `hook-decide.sh` logs `.tool_input.command`, which is empty for Write, so the line reads `ask\t`. The only call that reached a prompt is the control call.

E1 matches the table row for row. E6 for p7-ask: `prompts=1 hook.log='ask\t\n'`.

**Evidence:** `r3/run-all.r3.out`; `r3/envelopes.log`; doc `:409-410`

---

## Claim 29: Corpus: "unchanged except for `HOOK=`, so 35 of 37 tests passed. The two that failed read the hook's source file ... The recorder logged 191 hook calls ... into 22 groups and dropped 15: 12 calls test malformed settings files ...; 3 calls carry no command."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:195-199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the saved `corpus.bats`, `bats.out`, `calls.jsonl` and `plan.json`, which I did not regenerate. Their `calls.jsonl` was recorded at 17:19, before 009ad132 changed `recorder.sh` (17:41). That change touched only the `W`/`S` path lines, per the 7b23b8c0→009ad132 doc diff. It does not establish a fresh bats pass.

`diff test/auto-approve-allowed-commands.bats corpus.bats` shows only line 7 (`HOOK=`). `bats.out` contains 35 `ok` lines plus `not ok 9` and `not ok 35`. Test 9 greps the source: `grep -o '"permissionDecision":"[a-z]*"' "$HOOK"` (`test/auto-approve-allowed-commands.bats:153`). Test 35 runs `sed -n '/^def builtins:/,/];/p' "$HOOK"` (`:469`). `wc -l calls.jsonl` gives 191. `plan.json` has 22 groups and 15 skipped. The skips break down as `unparsable settings file` 5, `permissions not an object` 2, `deny not an array` 2, `allow not an array` 2, `ask not an array` 1 (12 in all) and `no command in input` 3.

**Evidence:** `r3/corpus/bats.out`, `r3/corpus/calls.jsonl`, `r3/corpus/plan.json`; `test/auto-approve-allowed-commands.bats:147-176`, `:463-470`

---

## Claim 30: "The 13 conveniences" list, including "`bats test/foo.bats` (two groups)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:209-214`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers set membership against E2's `ALLOW|PROMPTED` rows.

E2 has 13 `ALLOW|PROMPTED` rows: six from g01, plus g02 `bats test/foo.bats | head -5`, g03 and g04 `bats test/foo.bats`, g05 `echo $'a\tb\n'`, g16 `ls -la\nls /tmp`, g18 `python3 tools/skills/foo/bar.py` and g20 `scripts/tools/x.sh`. The g01 six are `ls "$HOME" ${HOME} ${#HOME} $1 "$@"`, `ls 'a b' $'c\n' $"d"`, `ls 1>&-`, `ls 0<&-`, the heredoc and `cd /tmp; ls`. That is one-to-one with the doc's list.

**Evidence:** `r3/compare.r3.default.out`

---

## Claim 31: Corpus table: "allow | RAN | 30", "allow | PROMPTED | 13", ... read as what "the hook" decided for each of the 168 distinct calls

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:201-207` (and `:25`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers how `compare.py` assigns one hook decision to each (group, command) pair. It does not change any count, and both affected pairs are natively `RAN`.

`compare.py` keeps the first item's hook decision per (group, command): `if k in seen: continue` … `tally[(it["hook"], nv)] += 1` (doc `:970-975`). For two pairs the recorded hook decisions disagree within the same rule group. These are g07 `ls -la` (`['ALLOW', 'SILENT']`) and g16 `ls -la` (`['ALLOW', 'SILENT', 'SILENT', 'SILENT', 'ALLOW', 'ALLOW']`), computed from `r3/corpus/plan.json` (paraphrased — no quote available because the tally was computed by a one-off script over plan.json, whose output was printed to the terminal). Both are counted in the allow/RAN 30. A precise version would add: "for two pairs the corpus saw both decisions under the same rules (the hook also reads state other than the rules); they are counted by their first call."

**Evidence:** doc `:964-976`; `r3/corpus/plan.json` (groups g07, g16)

---

## Claim 32: The 26: "read-only commands Claude Code auto-approves: some with no matching allow rule (`ls -la`, `cat notes.txt`, `history`, `# just a comment`), and two where an allow rule matches but the hook declines or fails closed (`cat notes.txt` in g07; `ls -la` in g15, whose settings hold a rule with a NUL)"; the shapes list; the spellings "in a group with no deny rule"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:216-219`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers set membership (all 26 rows) and the "allow rule matches" sub-classification. It does not affect the count or the conclusion at `:221`.

The membership is exact. E2 has 26 `SILENT|RAN` rows: 1 in g00, 17 in g01, 3 in g06, and one each in g07, g10, g13, g15 and g16. g06's deny list is empty, and g01 allows `Bash(bash:*)` (from `plan.json`).

The "two" sub-count is low. Two more `ls -la` rows have a native allow rule that matches. g00 allows a bare `Bash`, which the hook ignores: `#   Bash         ignored` (`hooks/auto-approve-allowed-commands.sh:110`). g13 allows `Bash(ls *)`, which the hook reads as a literal prefix that "never `ls -la`" (`:108-109`); Claude Code's space-star form covers `ls -la`. So there are four rows where an allow rule matches (g00, g07, g13, g15), and two with no matching rule (g10 `ls -la`, g16 `cat notes.txt`) besides `history` and `# just a comment`.

**Evidence:** `r3/compare.r3.default.out`; `r3/corpus/plan.json`; `hooks/auto-approve-allowed-commands.sh:101-110`

---

## Claim 33: "Removing the hook cannot make any call run that does not run today, because the hook only ever adds `allow`."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:224` (also `:221`, `:250`)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers the hook's decision outputs as its header states them and as test 9 pins them. It does not establish behaviour of other PreToolUse hooks in the same matcher group.

The hook header reads: `The hook emits one decision, "allow", or nothing ... It never emits "ask", "deny" or "defer".` (`hooks/auto-approve-allowed-commands.sh:50-53`). The test asserts that the source spells exactly one decision: `[ "$(grep -o '"permissionDecision":"[a-z]*"' "$HOOK" | sort -u)" = '"permissionDecision":"allow"' ]` (`test/auto-approve-allowed-commands.bats:153`).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:50-62`; `test/auto-approve-allowed-commands.bats:147-176`

---

## Claim 34: The "What the premises rest on" table's file:line citations

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:233-240`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every citation in the table on this branch. The guide citation `:90-94` names main's lines for the premise this branch removes, marked "(corrected here)". On the branch the paragraph is `:90-98`.

All of these were checked and say what the table attributes to them:

- guard `:16-18` (`Critical: a hook that returns "ask" SILENTLY OVERRIDES permissions.deny (Claude Code issue #39344 …`), `:401` (`# (an ask overrides permissions.deny, #39344).`) and `:570` (`# DO NOT "ask": that would override your permissions.deny (#39344).`)
- auto-approve `:54-55` (`a hook "ask" overrides permissions.deny (Claude Code issue #39344), but a hook "allow" does not (host test Q-082,`), `:55-60`, `:64-78` (including `(RESIDUAL; no shipped rule has that shape)` at `:75-76`), `:624` (`# Bash(*.credentials.json*) (host check Q-176). …`), `:76-78`, `:25-48`, `:1-6`, `:93-99` and `:101-110`
- wiring `:38-42` (`…because a hook 'ask' would", "silently override permissions.deny (Claude Code issue #39344)…`), `:45`, `:47-48` (`after auto-approve-allowed-commands.sh says allow (host test Q-082)`) and `:49-50` (`a glob such as ~/.claude/.c*) gets past it`)
- the tests: `test/auto-approve-allowed-commands.bats:115-116` (`…the hook never emits "ask", the decision that does (Claude Code #39344)`), `:148-149` (`# Q-092's precondition: deny precedence differs only for a hook "ask" (#39344)`), `test/hooks/guard-trusted-writes.bats:14-15` (`The file tools on a HARD path defer (never "ask" — an ask would override permissions.deny`) and `test/link-claude-home-wiring.bats:247-248` (`(a hook "ask" would override permissions.deny — Claude Code issue #39344)`)
- `docs/roadmap.md:348-352` (`**\`guard-trusted-writes.py\`'s \`ask\` can turn a Bash deny into a prompt.**`)
- decision-log row 53's `Amended 2026-10-20 (Q-176, Q-177 [3])`

**Evidence:** `hooks/guard-trusted-writes.py:14-20`, `:398-403`, `:532-536`, `:568-572`; `hooks/auto-approve-allowed-commands.sh:1-112`, `:618-630`; `hooks/wiring.json:36-52`; `test/auto-approve-allowed-commands.bats:113-118`, `:146-150`; `test/hooks/guard-trusted-writes.bats:10-18`; `test/link-claude-home-wiring.bats:244-250`; `docs/roadmap.md:344-354`; `docs/decisions/log.md:76`

---

## Claim 35: "The 917-line hook" and the ROLE paragraph's re-test trigger quoted as "when a Claude Code release changes how a PreToolUse permissionDecision combines with permission rules"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:254`, `:268`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers the line count and the quote.

`wc -l hooks/auto-approve-allowed-commands.sh` gives 917. `:58-59` reads: `re-run Q-082's test when a Claude Code release changes how a` / `# PreToolUse permissionDecision combines with permission rules, or before`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:50-62`

---

## Claim 36: Roadmap item "is answered for headless runs: on 2.1.347 a hook `ask` does not override a Bash deny rule (P1)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:262`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers a `Bash(...)` deny rule against a hook `ask` (P1). It does not establish the roadmap item's own scenario: the guard's `ask` on a Bash write to a SOFT-tier target, where the matching deny could be an `Edit(...)` rule that applies to Bash (P5/P6). No probe pairs an `Edit(...)` deny on a Bash write with a hook `ask`.

The roadmap item reads: "On a web-tainted session it emits `ask` for a Bash write to a SOFT-tier target, and per #39344 an `ask` overrides a matching deny." (`docs/roadmap.md:349-351`). P1's E1 output is quoted in Claim 2.

**Evidence:** `docs/roadmap.md:348-352`; `r3/run-all.r3.out`

---

## Claim 37: "The 37 probe input files ... each under its name" and the Appendix A/B code blocks match the files under harness/ and corpus/

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:280-401`, `:403-790`, `:796-984`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers file contents, compared byte for byte with a trailing newline. It does not cover file modes: the `.sh` files on disk are executable, the doc does not say they must be, and `run-all.sh` calls `./run-probe.sh`.

E5 output: `listed 37` / `actual json 37 set()`, with no `DIFF` line. Each of `hook-decide.sh`, `fakeapi.py`, `driver.py`, `run-probe.sh`, `summarize.py`, `run-all.sh`, `recorder.sh`, `record.py`, `plan.py` and `compare.py` reports `OK`.

**Evidence:** `r3/appendix-bytecmp.log`; `r3/cmp.py`

---

## Claim 38: Appendix A/B usage text: "`QPP_W` names the checkout ... (default: this run's worktree)", "In a command file, `@T@` becomes the probe's temp dir. Outputs land in `../out/<probe>/`", and Appendix B's run instructions

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:278`, `:794`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers following the instructions from a copied directory (E1, E2). It does not cover the re-run hazard in Claim 16.

`QPP_W=${QPP_W:-/workspace/.worktrees/wt-2026-12-15-permission-premises-retest}` (`:646`); `OUT=$H/../out/$NAME` (`:649`). `fakeapi.py` replaces `@T@` with `os.getcwd()` (`:531`, `:533`), and it is started after `cd "$T"` (`:659`, `:680`). Following Appendix B's steps from `r3/corpus` reproduced the author's `compare.out` exactly (E2).

**Evidence:** doc `:646-649`, `:680`; `r3/compare.r3.default.out`

---

## Claim 39: Limits: "Q-082 (the 2026-09-28 host test of hook `allow` against deny) and Q-176 (the 2026-10-16 host check of the deny matcher's spellings) ran in an interactive host session."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers the dates and the interactive mode as the archive records them.

Q-082: `**2026-09-28, second run (answers-9-28-26-2.txt):** \`cat x.q082-canary\` was **denied**`, run from a `claude` session the paste opens (`docs/working/questions-archive.md:1986-2010`). Q-176: `**Answered (docs/human-author/answers-10-16-26.txt): spellings 2, 3, 7 and 9 run; every control is denied.**`. Its paste ends in `&& claude`, which is an interactive session (`:4238-4262`).

**Evidence:** `docs/working/questions-archive.md:1986-2010`, `:4238-4275`

---

## Claim 40: Guide: "`guard-trusted-writes.py` defers for the file tools and leaves the blocking to these rules. It was built that way because Claude Code issue #39344 reported that a hook 'ask' overrode `permissions.deny`. On Claude Code 2.1.347, in a headless run, a deny rule held against a hook 'ask' for Bash, Write and Edit ..., but the guard still defers."

**Location:** `guides/bare-host-hook-wiring.md:90-98`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers the guard's file-tool HARD branch and the probe results for Bash (P1), Write (P4d, P7) and Edit (P7). It does not cover the guard's resolve()-only HARD case, which the guard denies itself (`test/hooks/guard-trusted-writes.bats:15-16`). That case is unchanged context outside this diff, and the guide's next sentence names only the `..` case.

The guard reads `tier = classify_path(fp)` / `if tier == "hard":` / `# DO NOT "ask": that would override your permissions.deny (#39344).` / `# Defer and let the deny rule, which names this path, block it.` / `defer()` (`hooks/guard-trusted-writes.py:568-572`). The 2.1.347 results are in Claim 2. Each of Bash, Write and Edit has a DENIED row against a hook `ask`: p1-ask-deny, p4d-ask-deny and p7-ask.

**Evidence:** `hooks/guard-trusted-writes.py:568-572`; `r3/run-all.r3.out`; `test/hooks/guard-trusted-writes.bats:14-16`

---

## Claims Requiring Attention

### Incorrect
- **Claim 16** (`docs/working/research-2026-12-15-permission-premises-retest.md:39`, and the `run-all.sh` comment and code at doc `:759-764`): the P0 canary does not check for `QPP-RAN`, and it greps a `shell.log` that `run-probe.sh` never clears (`:658`, `:700`). On any re-run, a release that ignored `CLAUDE_CODE_SHELL` would pass the canary, and the probe commands would really execute (reproduced in E3). Fix: delete `../out/p0-canary/shell.log` (or clear `$OUT`) before P0, and also require `RAN` from `summarize.py`. Alternatively, reword the claim to "on a first run in a fresh `out/`".

### Mostly Accurate
- **Claim 4** (`…:115`): `p2-allow` wires `hook-decide.sh allow`, which approves every call. It is not Q-176's nine-string hook. The result is equivalent because only the nine strings are issued.
- **Claim 7** (`…:165`, `:170`): the interpreter probe writes `/x`, which no deny rule names. Re-run against the denied path it still RAN (E3), so the conclusion holds, but the evidence row should use the denied target.
- **Claim 12** (`…:31-35`): there is a fourth state, a tool-validation error such as the NotebookEdit one, which `summarize.py` labels DENIED.
- **Claim 15** (`…:39`): the trap is not "every exit". A probe killed by its `timeout` can leave its temp dir and orphan `driver.py`/`claude` (E4).
- **Claim 27** (`…:176`): "the target files exist" holds only for `settings.json` and `x/`. `settings.local.json` and `nb/n.ipynb` are not created.
- **Claim 31** (`…:201-207`): two (group, command) pairs got both hook decisions under the same rules (g07 and g16 `ls -la`), and the table counts them by the first call.
- **Claim 32** (`…:217`): "two where an allow rule matches" should be four. g00 (bare `Bash`) and g13 (`Bash(ls *)`) also have native allow rules that match `ls -la`.

### Unverifiable
- **Claim 14** (`…:37`): "four full passes" and "two corpus passes". Only three run-all outputs and one corpus compare survive. My extra pass of each agrees.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to the output path named at the end of this prompt, in the code-fact-check schema, with `Commit: 009ad132` as its first line.
- Answered: yes. All the focus items are covered: every file:line citation, P0–P7 and the corpus counts (re-run, E1/E2), the appendices byte for byte (E5), the Method's harness claims (E3/E4), the internal arithmetic (49; 30+13+2=45; 45+97+26=168; 191/22/15), and the guide paragraph.
- Out of scope: the branch's `docs/reviews/` files (loop artifacts). The drift-audit version attributions (2.1.309/2.1.319/2.1.325), which the doc itself marks unverified. Design rationale (the DD table, the S6/S10/H3 constraint labels).
- Escalate: Claim 16 (canary gate) is the one Incorrect. It matters because the doc's Watch line tells the next session to re-run `run-all.sh` in place, where `out/p0-canary/shell.log` already exists. Claims 7 and 15 are worth one-line tightenings.
- Decisions I made: ran E1/E2 from byte-identical copies in my scratch dir rather than in place, because another replicate was re-running the shared `out/` while I read it. Rated Claim 15 Mostly accurate rather than Incorrect, because the trap is right for normal and abort exits and the residue is hygiene, not command execution. Rated Claim 7 Mostly accurate because executing the corrected probe confirmed its conclusion.
