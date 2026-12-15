Commit: 009ad132

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-permission-premises-retest (branch research/permission-premises-retest)
**Scope:** `git diff main...HEAD -- docs/working/research-2026-12-15-permission-premises-retest.md guides/bare-host-hook-wiring.md` (final confirming pass, replicate r2 of 3; the branch's `docs/reviews/` files were read as context only)
**Checked:** 2026-12-15 (UTC)
**Total claims checked:** 34
**Summary:** 26 verified, 5 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Its recurring family is wrong counts in docs and commits (entries 26-33: "2481 ok", "mode1-equiv 33", "85 tests"). Every count in this doc was therefore recomputed from the artifacts, not read off the doc: 49 sessions, 37 inputs, 191/176/168/22/15, 30+13+2, 97, 26, 13, 917. All of them match. No claim matched a fabricated-symbol pattern.

Legibility-target: every claim below is tagged. `owner` means the owner reads the claim to make a retire/shrink decision. `re-runner` means an agent re-running the harness on a later release relies on it. `maintainer` means someone editing the hooks or the guide relies on it.

Paths: `S=/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest` (the author's harness, corpus and outputs, not edited). `R=$S/review-final/r2` (this replicate's scratch). `DOC=docs/working/research-2026-12-15-permission-premises-retest.md`.

## Executions (provenance)

- **E1, full re-run of the author's harness.** Command: `timeout 400 $S/harness/run-all.sh > rerun.out 2> rerun.err`. Cwd `$R`. Exit 0. Start 2026-12-15T01:46:38Z, end 01:46:52Z (14 s). Output: `$R/rerun.out`, timestamps and exit in `$R/rerun.ts`. After temp paths were normalised (`s#/tmp/tmp\.[A-Za-z0-9]+#TMP#g`), `diff` against the author's `$S/run-all-3.out` printed nothing ("IDENTICAL"). This rewrote `$S/out/p*`, as the brief allows.
- **E2, corpus tally on a private copy.** Command: `cp -r $S/corpus $R/corpus`, with `$R/out` symlinked to `$S/out` (the symlink was removed afterwards). Then `python3 -I compare.py > ../compare-r2.out`, and a `python3 -I -c` count over `plan.json`. Cwd `$R/corpus`. Exit 0, 2026-12-15 ~01:47Z. Output: `$R/compare-r2.out`, which is byte-identical to the author's `$S/corpus/compare.out` (`diff` printed "SAME-AS-SAVED"). The counts were seen in tool output: `groups 22 calls 176 distinct 168 skipped 15`, `Counter({'unparsable settings file': 5, 'no command in input': 3, 'permissions not an object': 2, 'deny not an array': 2, 'allow not an array': 2, 'ask not an array': 1})`.
- **E3, appendix byte comparison.** `$R/cmp.py` (in the scratch dir) pulls every fenced block in `DOC` from line 276 on, splits the `==> name <==` listing, and compares each part byte for byte with the file of the same name. Command: `python3 -I cmp.py $DOC ../../harness ../../corpus`. Cwd `$R`. Exit 0, 2026-12-15 ~01:45Z. The result was seen in tool output and can be reproduced by re-running the script: `listing files: 37`, 37 × `OK`, `json in harness: 37 missing from listing: set()`, and `OK` for hook-decide.sh, fakeapi.py, driver.py, run-probe.sh, summarize.py, run-all.sh, recorder.sh, record.py, plan.py and compare.py.
- **E4, charset refusal.** Command: `QPP_W="$w" TMPDIR=$R/h3/tmp timeout 30 ./run-probe.sh pX p1-none.json p1-cmds.json`, with `w` set to `/tmp/x y`, then to `/tmp/x$(id)`. Cwd `$R/h3/harness` (an unmodified copy of `harness/`). Run 2026-12-15T01:49:44Z. Both runs exited 1 with `refusing path with unusual characters: …`. No `out/pX` was created and no temp dir was left. The second run's output is in `$R/charset.out`. The first was seen in tool output.
- **E5, the P0 canary against a stale log.** Cwd `$R/h2/harness`, a copy of `harness/` in which `run-probe.sh`'s `[ "$SHELLMODE" = stub ] && SH=$T/stubbin/bash` line is commented out. That simulates a release that ignores `CLAUDE_CODE_SHELL`. Each run is `run-probe.sh p0-canary …` followed by `run-all.sh`'s own gate, `grep -q 'qpp-stub-canary' ../out/p0-canary/shell.log`. Run 2026-12-15T01:51:26Z, run-probe exit 0 both times. Output: `$R/canary-stale.out`.
- **E6, SIGTERM during a probe.** Command: `QPP_TIMEOUT=20 TMPDIR=$R/h3/tmp timeout -s TERM $t ./run-probe.sh p1-none p1-none.json p1-cmds.json`, for `t` in 0.3, 0.5 and 0.7. Cwd `$R/h3/harness`. Run 2026-12-15T01:51:32Z. Output: `$R/sigterm.out`. An earlier uncaptured trial with `t` = 0.3 and 0.5 was seen in tool output (described in Claim 9). The orphaned processes from both trials were stopped by PID, and no process naming `$R` is still running.
- **E7, interpreter write into the denied path.** Command: `QPP_TIER=user TMPDIR=$R/h3/tmp timeout 120 ./run-probe.sh p6x p6-rules.json p6x-cmds.json`, then `python3 summarize.py ../out/p6x`. Cwd `$R/h3/harness`. Exit 0, 2026-12-15T01:50:35Z. `p6x-cmds.json` is in that dir. Output: `$R/p6x.out`, timestamp and exit in `$R/p6x.ts`.

---

## Claim 1: "`claude --version` inside the container: `2.1.347 (Claude Code)` at the start of the run and … at the end (the first and last lines of the final `run-all.sh` pass" / "Last verified: 2026-12-15 against main at c009624e"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:6-9`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the version lines of `run-all-3.out` and of E1, and that c009624e is the branch's merge-base with main. It does not establish that the hook files have stayed the same on main since then; they have, apart from `docs/roadmap.md` (Claim 31).

The first and last lines of `$S/run-all-3.out` and of `$R/rerun.out` are both `2.1.347 (Claude Code)`. Those lines come from `run-all.sh:757` and `:789` (Appendix A), which run `claude --version` before and after the probes. `git merge-base main HEAD` prints `c009624e9c1715084262b29766d94e5d2c04afff`.

**Evidence:** `$R/rerun.out`; `$S/run-all-3.out`; `DOC:757`, `DOC:789`

**Legibility-target:** re-runner

---

## Claim 2: Summary table rows 1-9 (verdicts and probe attributions)

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:13-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's verdict against the matching probe lines in E1 and `run-all-3.out`, on 2.1.347 in a headless run. It does not establish the interactive TUI, which the rows themselves exclude, or any other version.

Every row matches E1. Row 1: `p1-ask-deny` and `p1-ask-deny-user` show `DENIED    hook=ask | 'cat x.qpp-canary'`, and `p4d-ask-deny`, `p7-ask` and `p7-nohook` show `DENIED` for Write and Edit, including the `x/../` spelling. Row 2: `p1-allow-deny` shows `DENIED    hook=allow`. Row 3: all 18 `p2-*` lines are `DENIED`. Row 4: `RAN … 'cat x.q092-c*nary'` and `PROMPTED … 'f=x.q092-ca; cat ${f}nary'`. Row 5: the `p3-native` constructs are all `PROMPTED`. In `p3-allowall`, arithmetic, heredoc, `PATH=` and `LD_PRELOAD=` are `RAN` and `ls > ~/.bashrc` is `PROMPTED`. Row 6: `p4c-askrule-allowhook` gives `PROMPTED  hook=allow | 'touch x'`. Rows 8 and 9: `p4b-realhook`/`p4a-realhook` `RAN`, and `p4b-native`/`p4a-native` `PROMPTED`. Row 7 is checked atom by atom in Claims 20 and 21.

**Evidence:** `$R/rerun.out`; `$S/run-all-3.out`

**Legibility-target:** owner

---

## Claim 3: "the hook approved 45 of the 168 distinct calls. Native matching alone ran 30 of those, prompted for 13 and refused 2"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tally `compare.py` prints over the author's corpus and native runs. It does not establish that the corpus is representative of real traffic.

E2 prints `ALLOW   MISSING   2`, `ALLOW   PROMPTED  13`, `ALLOW   RAN       30`, `SILENT  PROMPTED  97` and `SILENT  RAN       26`. That gives 30+13+2 = 45 and 45+97+26 = 168, which matches `distinct 168` from `plan.json`. The 2 `MISSING` rows are the "refused" ones (Claim 25).

**Evidence:** `$R/compare-r2.out`; `$S/corpus/plan.json`

**Legibility-target:** owner

---

## Claim 4: "Each probe gets a fresh `mktemp -d` with its own `HOME` and `CLAUDE_CONFIG_DIR` inside it, entered with `cd` in the same script, aborting on failure … `CLAUDE_CODE_SHELL` is a stub that records its argv and prints `QPP-RAN` … The run is wrapped in `timeout`, and the temp dir is removed afterwards."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `run-probe.sh` on its normal and early-exit paths. It does not establish behaviour when the script itself is signalled (Claim 9), or that 2.1.347 sends every Bash call through `CLAUDE_CODE_SHELL` beyond what the canary and E1 show.

`run-probe.sh` (Appendix A, byte-identical to `$S/harness/run-probe.sh` per E3) has `T=$(mktemp -d) || exit 1` (`DOC:650`), `cd "$T" || exit 1` (`DOC:659`), `HOME="$T/home" CLAUDE_CONFIG_DIR="$T/home/.claude"` (`DOC:689`), and `timeout "${QPP_TIMEOUT:-120}" python3 "$H/driver.py"` (`DOC:694`). The stub is `printf '%s\n' "$*" >> "$QPP_T/shell.log"` / `echo QPP-RAN` (`DOC:676-677`). E4, E6 and E7 each left `$R/h3/tmp` empty after a normal or refused exit.

**Evidence:** `DOC:645-703`; `$S/harness/run-probe.sh`; `$R/charset.out`

**Legibility-target:** re-runner

---

## Claim 5: "Every one of the 49 sessions ended in a `result` envelope with `subtype: success` and `is_error: false`."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 49 `out/*/driver.jsonl` files as they stood after E1: the 27 harness sessions were rewritten by E1 and the 22 corpus sessions are the author's. It does not establish the envelopes of the author's earlier, overwritten passes.

`ls $S/out | wc -l` gives 49: 27 `p*` directories (P0 1, P1 8, P2 2, P3 3, P4a 2, P4b 2, P4c 1, P4d 4, P5 1, P6 1, P7 2) and 22 `c-g*` directories. A loop over each `driver.jsonl`'s `"kind": "result"` record printed `success False` for all 49 (paraphrased — no quote available because the output is a 49-line listing seen in tool output; the loop is reproducible).

**Evidence:** `$S/out/*/driver.jsonl`

**Legibility-target:** re-runner

---

## Claim 6: "The same verdicts came out on four full passes of `run-all.sh` (the last one adding P0 and P7) and on two corpus passes."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:37`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the three saved passes (`run-all.out`, `run-all-2.out`, `run-all-3.out`) and one saved corpus comparison. It does not establish the fourth full pass or the second corpus pass, which left no output on disk.

`run-all.out` and `run-all-2.out` each hold 24 probe blocks. With temp paths normalised, their only differences from `run-all-3.out` are the added `== p0-canary` and `== p7-*` blocks; every shared line is identical. E1 adds one more identical pass. Only one corpus `compare.out` exists. A fourth author pass and a second corpus pass would be needed to confirm "four" and "two".

**Evidence:** `$S/run-all.out`, `$S/run-all-2.out`, `$S/run-all-3.out`, `$S/corpus/compare.out`

**Legibility-target:** re-runner

---

## Claim 7: "Hook commands in the settings files find their scripts through `$QPP_H` and `$QPP_W`, which reach them through the environment. No path is substituted into a string a shell re-parses"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers hook commands in the settings templates and how `run-probe.sh` installs them. It does not cover `@T@` in command lists, which does put the temp path into Bash command text handed to Claude Code (and to `/bin/bash` in `real` shell mode). The charset check in Claim 8 is what guards that.

Every settings template uses an escaped variable reference, for example `"command": "sh \"$QPP_H/hook-decide.sh\" ask"` (`DOC:294`) and `"bash \"$QPP_W/hooks/auto-approve-allowed-commands.sh\""` (`DOC:327`). `run-probe.sh` copies the template as-is (`cp -- "$TPL" "$SDEST"`, `DOC:663`) and passes `QPP_H="$H" QPP_W="$QPP_W"` through `env -i` (`DOC:690`). The `@T@` replacement happens only in `fakeapi.py`: `json.loads(json.dumps(c["input"]).replace("@T@", os.getcwd()))` and `c = c.replace("@T@", os.getcwd())` (`DOC:531`, `:533`).

**Evidence:** `DOC:283-400`, `DOC:663`, `DOC:688-698`, `DOC:529-535`

**Legibility-target:** re-runner

---

## Claim 8: "`run-probe.sh` refuses any temp, harness or checkout path outside a plain character set."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `$T`, `$H` and `$QPP_W`. It does not cover `TPL`, `CMDS` or `QPP_PROJECT_TPL`. Those are only passed to `cp --` as argv elements, so they are not checked and do not need to be.

```bash
# DOC:655-657
for p in "$T" "$H" "$QPP_W"; do
  case $p in *[!A-Za-z0-9_./-]*) echo "refusing path with unusual characters: $p" >&2; exit 1;; esac
done
```

E4: `QPP_W='/tmp/x y'` and `QPP_W='/tmp/x$(id)'` both exited 1 with `refusing path with unusual characters: …`. The check runs before `mkdir -p "$OUT"`, so no `out/pX` was created, and the EXIT trap removed the temp dir.

**Evidence:** `DOC:652-658`; `$R/charset.out`

**Legibility-target:** re-runner

---

## Claim 9: "A trap removes the temp dir and stops the fake API on every exit."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers normal, refused and SIGTERM exits of `run-probe.sh`. It does not cover SIGKILL, which no trap can catch, or the Claude Code session itself, which the trap does not stop.

```bash
# DOC:652
trap '[ -n "$SRV" ] && kill "$SRV" 2>/dev/null; cd / && rm -rf -- "$T"' EXIT
```

The trap does fire on SIGTERM (E6: `timeout -s TERM 0.3` exited 124 and the temp dir was gone, and no `fakeapi.py` naming `$R` survived). But it does not stop the `timeout … driver.py … claude -p` chain. After the signal, `ps` showed `timeout 20 python3 …/driver.py` re-parented to PID 1, with its `claude -p` child, still running (`$R/sigterm.out`). In the earlier uncaptured trial, one orphaned session wrote back into its removed temp dir: `tmp.nazPXrfTp6/` reappeared holding `driver.jsonl` and `home/.claude/…`. So on a signalled exit, which is the path `run-all.sh`'s `timeout 250` takes, the temp dir can come back and the session runs until its inner `timeout` (default 120 s) ends it. Precise version: "removes the temp dir and stops the fake API on every exit of the script; a session cut off by a signal runs on until its own timeout and can recreate part of the temp dir."

**Evidence:** `DOC:652`, `DOC:694`, `DOC:758`; `$R/sigterm.out`

**Legibility-target:** re-runner

---

## Claim 10: "`run-all.sh` starts with a canary (P0): an allow-listed `touch` must come back `QPP-RAN` with the stub's log naming it. If it does not, the run stops before any probe command is issued, so a release that ignored `CLAUDE_CODE_SHELL` could not make the commands under test execute."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate in `run-all.sh` together with how `run-probe.sh` fills `out/`. On a first run, into an `out/` with no `p0-canary/shell.log`, the gate works as described. This verdict does not cover that first-run case. It covers re-runs, which the doc tells readers to do (Watch, `DOC:273`; Appendix A, `DOC:278`).

The gate checks a file that can be left over from an earlier run, and it never checks the `QPP-RAN` result:

```bash
# DOC:762-764
QPP_TIER=user r p0-canary p0-canary.json p0-cmds.json
grep -q 'qpp-stub-canary' ../out/p0-canary/shell.log 2>/dev/null \
  || { echo "ABORT: the stub shell was not used; nothing else run" >&2; exit 1; }
```

`run-probe.sh` never clears `$OUT` (`OUT=$H/../out/$NAME` … `mkdir -p "$OUT"`, `DOC:649`, `:658`). It copies whichever logs this run happened to produce, and hides any error: `cp "$T"/*.log … "$OUT"/ 2>/dev/null` (`DOC:700`). If the stub is not used, this run writes no `shell.log`, and the previous run's file stays in place. The author's `out/` already shows this: E1 rewrote the `p*` directories, but they still hold a `tmpdir.txt` that the current `run-probe.sh` never writes (`find … ! -newer` listed `./p1-none/tmpdir.txt`, `./p2-allow/tmpdir.txt`, …).

E5 shows the failure. With the stub disabled, a fresh `out/p0-canary` gives `OTHER … 'touch qpp-stub-canary' | (Bash completed with no output)` and `run-all.sh gate: ABORT`. After copying in the `shell.log` from the author's earlier good pass, the same run gives the same `OTHER` line and `run-all.sh gate: CANARY PASSES (run would continue)`, while `touch` really ran under `/bin/bash`. On a re-run after a release that ignores `CLAUDE_CODE_SHELL`, the commands under test (P3's `$(touch …)`, P6's writes, the corpus's `curl -d @…credentials…` if groups are run the same way) would execute. What the code does: the gate shows that some run's stub log once named the canary. It does not show that this run used the stub. The `QPP-RAN` part of the sentence is not checked at all.

**Evidence:** `DOC:649`, `DOC:658`, `DOC:700`, `DOC:762-764`; `$R/canary-stale.out`; `$S/out/p1-none/tmpdir.txt`

**Legibility-target:** re-runner

---

## Claim 11: "There is no `--bare`, and `--strict-mcp-config` is passed. Runs are judged by the envelope and the per-call `tool_result`, never by an exit code."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:41`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `claude -p` argv and how `summarize.py` and `compare.py` decide a verdict. It does not establish whether the repo's empty-cwd/`--tools` least-access rule applies; the doc argues that the default tool set is needed.

`claude -p --input-format stream-json --output-format stream-json --verbose --permission-prompt-tool stdio --no-session-persistence --strict-mcp-config --model claude-fake-qpp` (`DOC:695-697`) has no `--bare`. `summarize.py` sets `v` from the `tool_result` content and `is_error` (`DOC:733-740`). `run-probe.sh` only appends the exit code to `driver.err` (`echo "driver exit: $?" >> "$T/driver.err"`, `DOC:699`).

**Evidence:** `DOC:695-699`, `DOC:728-740`

**Legibility-target:** maintainer

---

## Claim 12: Gotcha: in `-p` mode Claude Code ignores project-tier `permissions.allow` in an untrusted workspace; stderr says "Ignoring 2 permissions.allow entries from .claude/settings.json: this workspace has not been trusted"; "Project-tier deny rules and project hooks still apply."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour. Project deny applies (`p1-deny-only` is project tier and DENIED). Project hooks apply (`p1-ask-nodeny` is project tier and its hook ran). Allow is ignored (P4b). It does not cover the exact "2 entries" wording, which no saved output contains: it came from a build-time run that is not on disk.

Both `p4b-native/driver.err` and `p4b-realhook/driver.err` hold `Ignoring 1 permissions.allow entry from .claude/settings.json: this workspace has not been trusted. Run Claude Code interactively here once and accept the trust dialog, …` (E1). `p1-deny-only` and `p1-ask-nodeny` run without `QPP_TIER` (`DOC:766-767`), so their settings are project tier (`SDEST=proj/.claude/settings.json`, `DOC:661`). They show `DENIED` and `PROMPTED  hook=ask` respectively.

**Evidence:** `$S/out/p4b-native/driver.err`; `$R/rerun.out`; `DOC:661-662`, `DOC:766-767`

**Legibility-target:** re-runner

---

## Claim 13: Limits: Q-082 (2026-09-28 host test) and Q-176 (2026-10-16 host check) "ran in an interactive host session"; "The image installs `latest` (owner, Q-455 [3])"; "about 15 s in this container"; "MultiEdit is not in 2.1.347's tool set"; no sandbox (Q-081, Q-125)

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:47-50`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each sub-claim's source record and E1's timing. It does not establish what Q-455's entry says beyond its answer line.

Q-082's decisive run ends its paste with `claude` and asks the user to "check `/hooks` lists the test hook", and is dated "**2026-09-28, second run**" (`docs/working/questions-archive.md:1986-2010`). Q-176 is "**Answered (docs/human-author/answers-10-16-26.txt)**" and its paste ends `&& claude --version && claude` (`questions-archive.md:4238-4258`). `Q-455: [3]` is at `questions-archive.md:14387`. E1 took 14 s. All three init tool lists checked (`p7-ask`, `p0-canary`, `c-g05`) have no `MultiEdit` and do have `NotebookEdit`. `hooks/auto-approve-allowed-commands.sh:60` says `cc-isolated has no sandbox (Q-081, Q-125)`.

**Evidence:** `docs/working/questions-archive.md:1986-2010`, `:4238-4258`, `:14385-14387`; `hooks/auto-approve-allowed-commands.sh:60`; `$R/rerun.ts`; `$S/out/p7-ask/driver.jsonl`

**Legibility-target:** owner

---

## Claim 14: "Q-176's own setup approved, not asked (its test hook returned `allow`)."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Q-176's hook script. It does not establish anything about the #39344 report itself.

Q-176's `allow-tests.sh` prints only `'{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}'`, inside a `case` over the nine strings (`docs/working/questions-archive.md:4248-4254`).

**Evidence:** `docs/working/questions-archive.md:4245-4258`

**Legibility-target:** owner

---

## Claim 15: P1 settings block, command, output block, and "the hook log shows `ask	cat x.qpp-canary` … The driver saw no `can_use_tool` … The envelope is `{"subtype": "success", "is_error": false, "permission_denials": [{"tool_name": "Bash", …}]}`"; "`p1-ask-nodeny` is the calibration"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:79-109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the P1 settings and outputs at project and user tier on 2.1.347, headless. It does not cover `settings.local.json`, which Q-176 used, or the interactive TUI.

The settings block at `DOC:80-81` is the text of `p1-ask-deny.json` (E3). The output block at `DOC:87-102` matches the P1 lines of E1 line for line. `cat -A out/p1-ask-deny/hook.log` gives `ask^Icat x.qpp-canary$`. `grep -c can_use_tool` gives 0. The result record is `{"kind": "result", "subtype": "success", "is_error": false, "permission_denials": [{"tool_name": "Bash", "tool_use_id": "toolu_qpp_000", …}]}`. For the calibration: `p1-none` gives `RAN` and `p1-ask-nodeny` gives `PROMPTED  hook=ask`, with one `can_use_tool`.

**Evidence:** `$S/out/p1-ask-deny/hook.log`, `$S/out/p1-ask-deny/driver.jsonl`; `$R/rerun.out`

**Legibility-target:** owner

---

## Claim 16: "P4d … `ask`, `allow` and no hook all give 'File is in a directory that is denied by your permission settings.', and the hook log is empty in all three. … With no deny rule, the `ask` hook prompts (calibration)."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Write tool against `Edit(secret.txt)` at user tier. "Hook log empty" means no `hook.log` was written. It does not cover project-tier file-tool deny.

E1: `p4d-deny-only`, `p4d-ask-deny` and `p4d-allow-deny` each give `DENIED … <tool_use_error>File is in a directory that is denied by your permission settings.</tool_use_error>`, and none of the three directories has a `hook.log`. `p4d-ask-nodeny` gives `PROMPTED`, with a one-line `hook.log` and one `can_use_tool`.

**Evidence:** `$S/out/p4d-*/`; `$R/rerun.out`

**Legibility-target:** owner

---

## Claim 17: "One run uses Q-176's test hook, which approves exactly those nine strings and stays silent on anything else; the other uses a silent hook."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:115`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which hook `p2-allow` runs. It does not change P2's outcome: only the nine strings are issued, so the hook decides every issued call exactly as Q-176's would.

`p2-allow.json` wires `"command": "sh \"$QPP_H/hook-decide.sh\" allow"` (`DOC:305`). `hook-decide.sh` returns the decision in `$1` for every command (`printf '{"hookSpecificOutput":{…"permissionDecision":"%s"…}}\n' "$1"`, `DOC:412`), not just for the nine strings. Q-176's hook, by contrast, filters with a `case` (`questions-archive.md:4251-4253`). Precise version: "an allow-all test hook, standing in for Q-176's. Only the nine strings are issued, so it answers each of them as Q-176's hook would."

**Evidence:** `DOC:305`, `DOC:405-413`; `docs/working/questions-archive.md:4248-4254`

**Legibility-target:** re-runner

---

## Claim 18: "All 18 calls are DENIED, including the four that ran in Q-176: 2 …, 3 …, 7 … and 9 …"; "Q-176 recorded no version"; "The drift audit puts related fixes at 2.1.319 and 2.1.325 (unverified)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:115-117`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 18 P2 lines, Q-176's answer, and that the drift audit lists permission fixes at those versions. It does not establish that those releases fixed quote or backslash matching specifically: the audit's lines are "env-prefix permission bypass fixed" and "compound-command gap fixed", and the doc marks this sentence unverified.

E1 has 18 `DENIED` lines under `== p2-allow` and `== p2-silent`. Q-176's answer: "spellings 2, 3, 7 and 9 run … No version lines or `seen.log` were pasted back" (`questions-archive.md:4241`). Decision-log row 53's amendment says "for an unrecorded Claude Code version". The drift audit says "2.1.319 (Nov 6): env-prefix permission bypass fixed. 2.1.325 (Nov 13): compound-command gap fixed" (`docs/working/feedback/claude-workflows upstream-drift audit.md:210`).

**Evidence:** `$R/rerun.out`; `docs/working/questions-archive.md:4241`; `docs/decisions/log.md:76`; `docs/working/feedback/claude-workflows upstream-drift audit.md:210`

**Legibility-target:** owner

---

## Claim 19: P3: "Log row 64 later closed them in the hook with a shape allowlist (hook header, `CLOSED GAPS`, lines 25–48)"; the eight-row table; per-gap verdicts; "The real hook was live in this run"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:121-142`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the table against E1, plus the header and log citations. "Real hook live" rests on P4a, a separate session in the same pass. P3's real-hook column alone cannot tell a silent hook from one that never ran.

`hooks/auto-approve-allowed-commands.sh:25` reads `# CLOSED GAPS (2026-09-28, decision log row 64; row 53 had accepted them):`, and the section runs to `:48`. Row 53 lists the four constructs ("arithmetic expansion …, heredoc bodies, `VAR=` assignment prefixes (`PATH=`, `LD_PRELOAD=`), and redirect targets (`ls > ~/.bashrc`)", `docs/decisions/log.md:76`). Row 64 is the shape allowlist (`log.md:87`). All 24 table cells match the `p3-native`, `p3-realhook` and `p3-allowall` blocks of E1.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:25-48`; `docs/decisions/log.md:76`, `:87`; `$R/rerun.out`

**Legibility-target:** owner

---

## Claim 20: P4a-P4c bullets, with "RULE SYNTAX section (lines 101–110)" and "SETTINGS SOURCES (lines 93–99) reads `<git root>/.claude/settings.json` whatever the trust state"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:146-148`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three probes and the cited header lines. "Whatever the trust state" is established by observed behaviour (P4b), not by reading the hook's settings reader.

`:101` `# RULE SYNTAX. parse_bash_rule reads \`Bash(BODY)\`` … `:105-106` `` `Bash(a/b)` and `Bash(python3 d)` do cover `a/b/x` and `python3 d/x` ``. `:93` `# SETTINGS SOURCES.` … `:95` `then <git root>/.claude/settings.json`. E1: `p4a-realhook` `RAN` / `p4a-native` `PROMPTED`; `p4b-realhook` `RAN` / `p4b-native` `PROMPTED`, with `driver.err` holding "Ignoring 1 permissions.allow entry …"; `p4c-askrule-allowhook` `PROMPTED  hook=allow`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:93-110`; `$R/rerun.out`; `$S/out/p4b-native/driver.err`

**Legibility-target:** maintainer

---

## Claim 21: P5/P6 table rows for redirects, `tee`, `cp`, `mv`, `sed -i`, `$(…)`, Read deny, glob, variable, `~`/absolute/`cd ~` spellings and `$HOME`

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:153-164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every listed command against `p5-rules.json` and `p6-rules.json` on 2.1.347, and "the allow rules cover every command used". It does not cover the interpreter row (Claim 22).

E1's `p5-rules` and `p6-rules` lines match the table cell for cell, for example `PROMPTED … 'echo $(echo x) > secret.txt'`, `DENIED … 'cd ~ && echo x > .qpp/target.json' | Output redirection to '/tmp/tmp.…/home/.qpp/target.json' was blocked by a deny rule.` and `PROMPTED … 'echo x > $HOME/.qpp/target.json'`. The allow lists are `["Bash(echo:*)", "Bash(printf:*)", "Bash(tee:*)", "Bash(cp:*)", "Bash(mv:*)", "Bash(sed:*)", "Bash(cat:*)"]` (`DOC:373`) and `["Bash(echo:*)", "Bash(tee:*)", "Bash(cp:*)", "Bash(cd:*)", "Bash(python3:*)"]` (`DOC:386`). The deny lists are as stated at `DOC:153`.

**Evidence:** `DOC:356-386`; `$R/rerun.out`

**Legibility-target:** owner

---

## Claim 22: "`python3 -c 'open("/x","w")'` (allow `Bash(python3:*)`) | **RAN**" and the verdict that deny rules still do not cover "an interpreter that writes the file itself, which runs" (also "an interpreter write (`python3 -c 'open(…)'`), which ran", summary row 7)

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:165`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether an interpreter write into the `Edit(~/.qpp/**)`-denied path runs on 2.1.347. It does not cover other interpreters or the TUI.

The conclusion holds, but the probe cited for it does not test it. The P6 call writes `/x` (`"python3 -c 'open(\"/x\",\"w\")'"`, `DOC:383`), which is outside the only deny rule, `"Edit(~/.qpp/**)"` (`DOC:386`). So its `RAN` would happen whether or not deny looked inside interpreters. The summary row and Proposal item 4 elide the path as `open(…)`, which hides this. E7 ran the missing case under the same `p6-rules.json`: `RAN … 'python3 -c \'open("/tmp/…/h3/tmp/tmp.1zgflrt7TQ/home/.qpp/target.json","w")\'' | QPP-RAN` and `RAN … 'python3 -c \'import os; open(os.path.expanduser("~/.qpp/target.json"),"w")\'' | QPP-RAN`. So an interpreter write into the denied path does run. Precise version: cite or add a call whose target is under `~/.qpp/`.

**Evidence:** `DOC:383`, `DOC:386`; `$R/p6x.out`; `$R/h3/harness/p6x-cmds.json`

**Legibility-target:** owner

---

## Claim 23: "the guard's 'deny rules don't cover Bash at all' (`hooks/guard-trusted-writes.py:40`, `:534`) and wiring's 'Read() rules do not cover Bash' (`hooks/wiring.json:45`)"; "The drift audit's 2.1.309 item … was not reproduced as a deny"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:167-172`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines and the audit's wording. The P5 result behind "not reproduced" is covered in Claim 21.

`guard-trusted-writes.py:40` `For Bash, which deny rules don't cover at all, HARD is "deny" outright.`; `:534` `# deny rules don't cover Bash-mediated writes; block outright.`; `wiring.json:45` `"Read() rules do not cover Bash, and cc-isolated has no sandbox to deny the read, so",`. The audit says "2.1.309 (Oct 22): Edit(path) deny now blocks a Bash redirect in commands holding a subshell" (`…upstream-drift audit.md:211`).

**Evidence:** `hooks/guard-trusted-writes.py:40`, `:534`; `hooks/wiring.json:45`; `docs/working/feedback/claude-workflows upstream-drift audit.md:211`

**Legibility-target:** maintainer

---

## Claim 24: P7: "Deny rules are `Edit(~/.qpp/settings*.json)` and `Edit(~/.qpp/nb/**)`, and the target files exist (`QPP_FIXTURES=1`)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:176`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which P7 targets the fixture creates. It does not affect the DENIED verdicts, which do not depend on whether the file exists.

`QPP_FIXTURES=1` creates only `home/.qpp/x`, `home/.qpp/settings.json` and `proj/secret.txt` (`mkdir -p home/.qpp/x`, `echo '{}' > home/.qpp/settings.json`, `echo secret > proj/secret.txt`, `DOC:668-670`). P7's `settings.local.json`, `nb/n.ipynb` and `other.json` targets are not created (`DOC:394`, `:397`, `:398`). This fits the NotebookEdit result, "File has not been read yet", and the doc's later "Not probed: NotebookEdit against an existing notebook". Precise version: "the `settings.json` target exists".

**Evidence:** `DOC:667-671`, `DOC:391-398`

**Legibility-target:** re-runner

---

## Claim 25: P7 table; "In `p7-ask` the hook log holds one line, for the control call, so the deny was applied before the hook ran for every denied call"; "MultiEdit is not in 2.1.347's tool set (the session's `init` tool list has no MultiEdit)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:178-191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the eight rows in both runs, the hook-log count and the tool list. That the one hook-log line belongs to the control call is inferred, not shown: the line carries no path.

E1 matches all eight rows in `p7-ask` and `p7-nohook`. `cat -A out/p7-ask/hook.log` gives a single `ask^I$` line. `hook-decide.sh` logs only `.tool_input.command`, which is empty for file tools (`DOC:409`), so the line names no path. The only `can_use_tool` is `"tool": "Write", "input": {"file_path": "/tmp/tmp.…/home/other.json", …}`. The control is a Write that is not denied, so the `Write|Edit|MultiEdit|NotebookEdit` hook must have run for it. With one line in total, that line is the control's (paraphrased — no quote available because this is an inference from the line count plus the matcher, not a logged path). The init `tools` list contains `"NotebookEdit"` and no `"MultiEdit"`.

**Evidence:** `$S/out/p7-ask/hook.log`, `$S/out/p7-ask/driver.jsonl`; `DOC:389`, `DOC:409`; `$R/rerun.out`

**Legibility-target:** owner

---

## Claim 26: "35 of 37 tests passed. The two that failed read the hook's source file and do not apply under a wrapper. The recorder logged 191 hook calls … grouped … into 22 groups and dropped 15: 12 calls test malformed settings files …; 3 calls carry no command." / "a bare `Bash` deny removes the tool"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:195-205`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the author's bats output, `calls.jsonl` and `plan.json`, and `c-g12`'s session. It does not cover the hook calls test 9 would have made after its failing first line, which are absent from the corpus.

`bats.out` has 35 `ok` lines, `not ok 9 the hook's stdout is empty or exactly the allow decision: never ask, deny or defer` and `not ok 35 the hook's builtin list matches this bash's compgen -b`. Test 9 begins `[ "$(grep -o '"permissionDecision":"[a-z]*"' "$HOOK" | sort -u)" = …` and test 35 has `have=$(sed -n '/^def builtins:/,/];/p' "$HOOK" …)` (`test/auto-approve-allowed-commands.bats:153`, `:469`). Both read `$HOOK` as source, which is `recorder.sh` under the wrapper. `diff` of `corpus.bats` against the original shows only the `HOOK=` line. `wc -l calls.jsonl` gives 191. E2 gives 22 groups, 176 kept and 15 skipped (3 "no command" and 12 malformed). `c-g12`'s deny list is `['Bash', 'Bash(*.credentials.json*)', 'Bash(ls:*)']`. Its init `tools` has no `"Bash"`, and it has no `api.jsonl` because nothing was issued.

**Evidence:** `$S/corpus/bats.out`, `$S/corpus/calls.jsonl`, `$S/corpus/plan.json`; `test/auto-approve-allowed-commands.bats:147-171`, `:463-470`; `$S/out/c-g12/driver.jsonl`

**Legibility-target:** owner

---

## Claim 27: The 13 conveniences list

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:209-214`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the 13 `ALLOW|PROMPTED` rows are exactly the commands listed. It does not establish why native matching prompts for each one.

E2's `ALLOW|PROMPTED` rows: g01 has six (`ls "$HOME" …`, `ls 'a b' …`, `ls 1>&-`, `ls 0<&-`, `wc -l <<EOF\nplain $HOME\nEOF`, `cd /tmp; ls`). g02 has `bats test/foo.bats | head -5`; g03 and g04 each have `bats test/foo.bats`; g05 has `echo $'a\tb\n'`; g16 has `ls -la\nls /tmp`; g18 has `python3 tools/skills/foo/bar.py`; g20 has `scripts/tools/x.sh`. That is 13, and they match the doc's bullets ("two groups" for bats is right).

**Evidence:** `$R/compare-r2.out`

**Legibility-target:** owner

---

## Claim 28: The 26 the hook declines but native runs: "read-only commands … some with no matching allow rule (`ls -la`, `cat notes.txt`, `history`, `# just a comment`), and two where an allow rule matches but the hook declines or fails closed (`cat notes.txt` in g07; `ls -la` in g15 …)"; the shapes list; the g06 spellings

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:216-219`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the 26 rows are exactly these commands, and how many have a natively matching allow rule. It does not establish whether Claude Code ran each one because of the rule or because of its read-only auto-approval; the outputs cannot tell those apart.

E2's 26 `SILENT|RAN` rows are 17 from g01 (15 shapes, `# just a comment`, `history`), 3 from g06, and `ls -la` in g00, g10, g13 and g15, plus `cat notes.txt` in g07 and g16. Every listed command is present and the total is 26. But "two where an allow rule matches" undercounts. `plan.json` gives g00's allow list as `['Bash']`, a bare rule that Claude Code applies to every Bash call. g13's is `['Bash(ls *)']`, which by the hook's own note is a wildcard natively but "literal prefix, not a glob" in the hook (`hooks/auto-approve-allowed-commands.sh:108`), so it plausibly matches `ls -la` natively. Precise version: "four where an allow rule matches natively (g00's bare `Bash`, g07, g13's `Bash(ls *)`, g15)".

**Evidence:** `$R/compare-r2.out`; `$S/corpus/plan.json`; `hooks/auto-approve-allowed-commands.sh:101-110`

**Legibility-target:** owner

---

## Claim 29: "Removing the hook cannot make any call run that does not run today, because the hook only ever adds `allow`."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:224`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook's documented and tested output contract (allow or nothing). It does not cover the hook's exit codes 4 and 5 on non-JSON stdin; those also block nothing.

`hooks/auto-approve-allowed-commands.sh:50-53` says: `The hook emits one decision, "allow", or nothing … It never emits "ask", "deny" or "defer".` Test 9 pins the same contract: `[ "$(grep -o '"permissionDecision":"[a-z]*"' "$HOOK" | sort -u)" = '"permissionDecision":"allow"' ]` (`test/auto-approve-allowed-commands.bats:153`).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:50-53`; `test/auto-approve-allowed-commands.bats:147-171`

**Legibility-target:** owner

---

## Claim 30: The "What the premises rest on, by file and line" table, plus `:624`, the ROLE re-test quote, and "The 917-line hook"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:233-240`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `path:line` in the table, the quote at `DOC:254`, and the line count at `DOC:268`, all on this branch. The hook and test files are identical on main.

Each cited range holds the stated premise:
- `guard-trusted-writes.py:16-18` reads `Critical: a hook that returns "ask" SILENTLY OVERRIDES permissions.deny (Claude Code issue #39344`. `:401` reads `(an ask overrides permissions.deny, #39344).` `:570` reads `# DO NOT "ask": that would override your permissions.deny (#39344).`
- `auto-approve-allowed-commands.sh:54-55` reads `a hook "ask" overrides permissions.deny (Claude Code issue #39344), but a hook "allow" does not (host test Q-082`. `:58-59` reads `re-run Q-082's test when a Claude Code release changes how a PreToolUse permissionDecision combines with permission rules`. `:64-78` is DENY RULES ARE CLAUDE CODE'S, with `RESIDUAL` at `:75` and the glob sentence at `:76-78`. `:624` reads `Bash(*.credentials.json*) (host check Q-176)`.
- `wiring.json:38-42` reads `a hook 'ask' would silently override permissions.deny (Claude Code issue #39344)`. `:47-48` reads `Claude Code applies it even after auto-approve-allowed-commands.sh says allow (host test Q-082)`. `:49-50` reads `a spelling without the literal name (a glob such as ~/.claude/.c*) gets past it`.
- `test/auto-approve-allowed-commands.bats:115-116` and `:148-149`, `test/hooks/guard-trusted-writes.bats:14-15` and `test/link-claude-home-wiring.bats:247-248` each restate #39344.
- `wc -l` of the hook gives 917.

`git diff --stat main HEAD -- hooks test docs/decisions/log.md docs/working/questions-archive.md` is empty.

**Evidence:** `hooks/guard-trusted-writes.py:16-18`, `:401`, `:570`; `hooks/auto-approve-allowed-commands.sh:1-7`, `:25-110`, `:624`; `hooks/wiring.json:38-50`; `test/auto-approve-allowed-commands.bats:114-117`, `:147-150`; `test/hooks/guard-trusted-writes.bats:14-16`; `test/link-claude-home-wiring.bats:246-250`

**Legibility-target:** maintainer

---

## Claim 31: "`docs/roadmap.md:348-352` states the same premise"; roadmap item "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:258-262`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the lines on the branch and on current main. Main has edited other roadmap lines since c009624e, but the line count above 348 is unchanged.

Branch and main both have `348: - **\`guard-trusted-writes.py\`'s \`ask\` can turn a Bash deny into a prompt.**` … `350: … per #39344 an \`ask\` overrides a matching deny.` … `352: on 2.1.300, then decide whether the guard should emit \`deny\` there instead.`. `git show main:docs/roadmap.md | grep -n` puts the item at 348. The main-vs-branch diff moves a Now item to In flight without changing the line count above 348.

**Evidence:** `docs/roadmap.md:348-352`; `git diff HEAD main -- docs/roadmap.md`

**Legibility-target:** maintainer

---

## Claim 32: Appendix A and B code blocks and "The 37 probe input files … each under its name" match the files under `harness/` and `corpus/`

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:280-984`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte equality of every listed file and every fenced script with its on-disk file. It also confirms that `harness/` holds exactly 37 `.json` files, all of them listed. It does not cover `corpus/corpus.bats`, `groups/` or `calls.jsonl`, which are generated and not reproduced in the doc.

E3 printed 37 `OK` for the listing, `missing from listing: set()`, and `OK` for all ten scripts. The P1 settings excerpt at `DOC:80-81` is the same text as `p1-ask-deny.json`.

**Evidence:** `$R/cmp.py`; `$S/harness/`; `$S/corpus/`

**Legibility-target:** re-runner

---

## Claim 33: Appendix A/B instructions: "run `./run-all.sh` … it re-runs every named probe and prints `claude --version` first and last … Outputs land in `../out/<probe>/`"; Appendix B's recipe (`HOOK=` → `recorder.sh`, `bats`, `plan.py`, per-group `run-probe.sh`, `compare.py`)

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:278`, `:794`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paths and the order of steps. It does not cover clearing old outputs: `out/<probe>/` is reused, never emptied (Claim 10).

E1 ran `run-all.sh` from an outside cwd. The script `cd`s to its own directory (`DOC:756`) and wrote to `$S/out/<probe>/`. That matches `OUT=$H/../out/$NAME` (`DOC:649`) and `compare.py`'s `OUT = os.path.join(S, "..", "out")` (`DOC:932`). `recorder.sh` appends to `"$S/calls.jsonl"` (`DOC:812`) and `plan.py` reads it from its own dir (`DOC:852`). `run-all.sh` and `run-probe.sh` are mode 755 on disk. The Appendix text does not say to `chmod` copies made from the doc (a note, not a verdict).

**Evidence:** `DOC:649`, `DOC:756-789`, `DOC:803-814`, `DOC:851-852`, `DOC:931-932`; `$R/rerun.out`

**Legibility-target:** re-runner

---

## Claim 34: Guide: "`guard-trusted-writes.py` defers for the file tools and leaves the blocking to these rules. It was built that way because Claude Code issue #39344 reported that a hook 'ask' overrode `permissions.deny`. On Claude Code 2.1.347, in a headless run, a deny rule held against a hook 'ask' for Bash, Write and Edit (`docs/working/research-…`), but the guard still defers."

**Location:** `guides/bare-host-hook-wiring.md:90-98`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's file-tool HARD branch and the three tools' headless results on 2.1.347. It does not cover the TUI, NotebookEdit, symlinked paths, or the guard's Bash branch, which denies rather than defers and which the paragraph does not describe.

The guard's file-tool HARD branch: `if tier == "hard":` / `# DO NOT "ask": that would override your permissions.deny (#39344).` / `# Defer and let the deny rule, which names this path, block it.` / `defer()` (`hooks/guard-trusted-writes.py:569-572`). The reason it was built that way is in `:16-18`. E1 shows the three tool results: Bash `p1-ask-deny` gives `DENIED hook=ask`; Write `p4d-ask-deny`/`p7-ask` give `DENIED`; Edit `p7-ask` gives `DENIED` for `settings.json` and `x/../settings.json`. The linked research doc exists at the path given.

**Evidence:** `guides/bare-host-hook-wiring.md:90-98`; `hooks/guard-trusted-writes.py:16-18`, `:565-572`; `$R/rerun.out`

**Legibility-target:** maintainer

---

## Claims Requiring Attention

### Incorrect
- **Claim 10** (`docs/working/research-2026-12-15-permission-premises-retest.md:39`, gate at `:762-764`): the P0 canary greps `../out/p0-canary/shell.log`, which `run-probe.sh` never clears (`:649`, `:658`, `:700`). On a re-run, a leftover log from an earlier pass satisfies it even when this run's stub was not used (E5, `canary-stale.out`), and the `QPP-RAN` result is never checked. Fix the code or the claim: remove `$OUT` (or that run's `shell.log`) before the canary and also require `QPP-RAN`; or state that the abort holds only for a fresh `out/`.

### Stale
- (none)

### Mostly Accurate
- **Claim 9** (`…retest.md:39`, trap at `:652`): the trap fires on SIGTERM, but the `timeout/driver/claude` session is not stopped. It runs until its own timeout and has been seen to recreate part of the removed temp dir (E6).
- **Claim 17** (`…retest.md:115`): `p2-allow` uses the allow-all `hook-decide.sh allow`, not Q-176's nine-string hook. The outcome is the same because only the nine strings are issued.
- **Claim 22** (`…retest.md:165`, also `:21`, `:170`, `:251`): the cited interpreter call writes `/x`, outside `Edit(~/.qpp/**)`, so it does not test deny coverage. E7 shows a `python3` write into `~/.qpp/` does run, so the conclusion holds. Cite or add that call.
- **Claim 24** (`…retest.md:176`): `QPP_FIXTURES=1` creates only `home/.qpp/settings.json` (and `x/`, `proj/secret.txt`). The `settings.local.json` and `nb/n.ipynb` targets do not exist.
- **Claim 28** (`…retest.md:217`): "two where an allow rule matches" undercounts. g00's bare `Bash` allow and g13's `Bash(ls *)` also match `ls -la` natively, so the count is four.

### Unverifiable
- **Claim 6** (`…retest.md:37`): three of the "four" run-all passes and one of the "two" corpus passes are on disk and agree. The others left no output.

## Goal-Alignment Note

Success criterion, restated verbatim: "a report saved to the output path named at the end of this prompt, in the code-fact-check schema, with `Commit: 009ad132` as its first line."

This report is saved at `docs/reviews/code-fact-check-report-r2.md` (overwritten). Its first line is `Commit: 009ad132`, and it follows the code-fact-check schema: the header fields, seven mandatory fields per claim, and a Claims Requiring Attention section. A Legibility-target tag is added to every claim. Scope was the two in-scope files. Every `file:line` citation, every probe verdict P0-P7, the corpus counts, the appendix byte equality, the Method harness claims and the guide paragraph were each checked against the code or output that exercises them. The checks were executed where they could be (E1-E7). Nothing was committed. The author's harness and corpus files were not edited, and E1 rewrote `out/p*` as the brief allows. Every process started was run under `timeout`; the two orphaned probe sessions from E6 were stopped by PID, and none is still running. Working files are only in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/review-final/r2/`.
