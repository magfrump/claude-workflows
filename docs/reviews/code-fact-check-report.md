Commit: 7b23b8c0

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-permission-premises-retest (branch research/permission-premises-retest)
**Scope:** branch diff `git diff main...HEAD` (full branch): `docs/working/research-2026-12-15-permission-premises-retest.md`, `guides/bare-host-hook-wiring.md`; plus the probe harness and outputs the doc cites, at `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/`
**Checked:** 2026-12-15
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 29
**Summary:** 23 verified, 5 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Execution provenance used by the `executed` claims below:

- **E1 (probe re-run).** Command: `timeout 400 /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/harness/run-all.sh > rerun.out 2> rerun.err`. Cwd: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/review-1/fc`. Exit 0. Started 2026-12-15T01:29:51Z, ended 2026-12-15T01:30:06Z. Output: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/review-1/fc/rerun.out` (stderr empty: `rerun.err`; exit and times: `rerun.start`, `rerun.exit`). After normalising the `/tmp/tmp.*` dir names, the output is byte-identical to the author's `run-all.out`. This re-run rewrote the harness's `out/p*` dirs, which the brief allowed.
- **E2 (corpus re-run on a private copy).** `corpus.bats`, `recorder.sh`, `record.py`, `plan.py` and `compare.py` were copied to `.../review-1/fc/corpus-copy/`, with `S=` and `HOOK=` pointed at the copy. The originals were not touched. Command: `timeout 300 bats corpus.bats > bats.out 2>&1; python3 -I plan.py > plan.out; python3 -I compare.py > compare.out`. Cwd: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/review-1/fc/corpus-copy`. bats exit 124 (my 300 s timeout) at 2026-12-15T01:37:06Z, after 36 of 37 tests reported (34 ok; `not ok 9` and `not ok 35`, the same two as the author's run). plan and compare exit 0. Outputs: `.../review-1/fc/corpus-copy/bats.out`, `plan.out`, `compare.out`, `calls.jsonl`. compare.py read the author's native `out/c-gNN` runs through a symlink, `.../review-1/fc/out`.

---

## Claim 1: "`claude --version` inside the container: `2.1.347 (Claude Code)` at the start of the run and `2.1.347 (Claude Code)` at the end"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:9`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the binary that `run-all.sh` invokes in this container, and the author's captured `run-all.out`; does not establish the host's version or the version an interactive TUI session would run.

`run-all.sh` prints the version first and last (`claude --version` at Appendix A, `run-all.sh` lines 4 and the last line). In both the author's `run-all.out` and my E1 re-run, the first and last lines are `2.1.347 (Claude Code)`. Every driver log also records `"version": "2.1.347"` in its `init` record (for example `out/c-g12/driver.jsonl`: `{"kind": "init", "version": "2.1.347", ...}`).

**Evidence:** `.../review-1/fc/rerun.out` (lines 1 and last), `.../2026-12-15-permission-premises-retest/run-all.out`, `out/c-g12/driver.jsonl`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: Summary row 1 and P1: "on 2.1.347 a hook `ask` does not override a deny rule. Deny wins, for Bash at both tiers." No prompt is raised.

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:15`, `:72-106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless `-p` sessions with the SDK prompt path on 2.1.347, for `Bash(*.qpp-canary*)` against a test hook answering `ask` or `allow`, in the project and user tiers; does not establish the interactive TUI path, other rule shapes, or other versions.

The settings quoted in the doc at `:77-78` match `harness/p1-ask-deny.json` exactly (`"deny": ["Bash(*.qpp-canary*)"]`, hook `sh @H@/hook-decide.sh ask`). E1 reproduces all eight P1 lines verbatim, for example:

```
== p1-ask-deny
DENIED    hook=ask | 'cat x.qpp-canary' | Permission to use Bash with command cat x.qpp-canary has been denied.
== p1-ask-nodeny
PROMPTED  hook=ask | 'cat x.qpp-canary' | QPP-PROMPTED
```

The `:102` raw-record claim also holds. `out/p1-ask-deny/hook.log` is `ask	cat x.qpp-canary`, and `grep -c can_use_tool out/p1-ask-deny/driver.jsonl` gives `0`. The result record is `{"kind": "result", "subtype": "success", "is_error": false, "permission_denials": [{"tool_name": "Bash", ...}]}`.

**Evidence:** `harness/p1-ask-deny.json`, `harness/run-all.sh`, `.../review-1/fc/rerun.out`, `out/p1-ask-deny/hook.log`, `out/p1-ask-deny/driver.jsonl`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "Every one of the 46 sessions ended in a `result` envelope with `subtype: success` and `is_error: false`. The same verdicts came out on two full passes of `run-all.sh` and on two corpus passes."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:37`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 24 probe sessions (re-run in E1) and the 22 corpus sessions present in `out/`, plus a third probe pass (E1) and a third corpus tally (E2) that match; does not establish the author's earlier two passes, whose outputs were overwritten.

`ls -d out/* | wc -l` gives `46` (24 `p*`, 22 `c-g*`). A loop over every `driver.jsonl` checking for `"subtype": "success", "is_error": false` in the result record printed no failures, both before and after E1. E1's output is identical to `run-all.out`, and E2's `compare.out` is identical to the author's `corpus/compare.out` (`COMPARE-IDENTICAL`). The author's two earlier passes can't be seen separately (paraphrased — no quote available because each run overwrites `out/<name>/`, so only the latest pass survives).

**Evidence:** `out/*/driver.jsonl`, `.../review-1/fc/rerun.out`, `.../review-1/fc/corpus-copy/compare.out`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "in `-p` mode Claude Code ignores project-tier `permissions.allow` in a workspace without an accepted trust dialog … Project-tier deny rules and project hooks still apply."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:41`, `:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers project allow rules being ignored (P4b) and project deny rules and hooks being applied (all P1 project-tier probes) in an untrusted `-p` workspace; does not reproduce the exact "Ignoring 2 … entries" wording quoted at `:41`, which came from a build-time run whose output is no longer present.

After E1, `out/p4b-native/driver.err` reads: `Ignoring 1 permissions.allow entry from .claude/settings.json: this workspace has not been trusted. Run Claude Code interactively here once and accept the trust dialog, ...`. Its probe prompted: `PROMPTED  hook=- | 'touch made-by-project-rule'`. In `p1-deny-only` and `p1-ask-deny` (project tier by default, because `run-probe.sh` sets `SDEST=proj/.claude/settings.json` unless `QPP_TIER=user`), the deny and the hook applied, so they are not ignored.

**Evidence:** `out/p4b-native/driver.err`, `.../review-1/fc/rerun.out`, `harness/run-probe.sh:13-14` (Appendix A lines 503-504)

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: Q-082 is "the 2026-09-28 host test of hook `allow` against deny" and Q-176 is "the 2026-10-16 host check of the deny matcher's spellings", both run in an interactive host session; "Q-176 recorded no version"; spellings 2, 3, 7, 9 ran.

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:17`, `:45`, `:112-114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the dates, the interactive `claude` launch, the recorded results and the missing version in the two archive entries; does not establish anything about the host's Claude Code version on those dates.

From `docs/working/questions-archive.md`. Q-082: `**2026-09-28, second run (answers-9-28-26-2.txt):** \`cat x.q082-canary\` was **denied**`, set up with an always-`allow` hook and launched with a bare `claude`. Q-176: `**Answered (docs/human-author/answers-10-16-26.txt): spellings 2, 3, 7 and 9 run; every control is denied.**` and `No version lines or \`seen.log\` were pasted back.` Its paste also ends in `claude --version && claude`, an interactive session.

**Evidence:** `docs/working/questions-archive.md:1986-2010`, `docs/working/questions-archive.md:4238-4278`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "`run-all.sh` re-runs the whole set in about two minutes" (also ":232: a two-minute, quota-free run")

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:46`, `:232`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one wall-clock run in this container (E1); does not establish run time on the host or under load.

E1 started at `2026-12-15T01:29:51Z` and ended at `2026-12-15T01:30:06Z` (`rerun.start`, `rerun.exit`), about 15 seconds for all 24 sessions. The "quota-free, no network" part holds: every session points `ANTHROPIC_BASE_URL` at `http://127.0.0.1:$PORT` (`run-probe.sh`, Appendix A line 529). Precise version: "in well under a minute here (about 15 s); allow up to a few minutes". The overestimate is harmless.

**Evidence:** `.../review-1/fc/rerun.start`, `.../review-1/fc/rerun.exit`, `docs/working/research-2026-12-15-permission-premises-retest.md:529`

**Legibility-target:** for-author

---

## Claim 7: "No sandbox. Claude Code's Bash sandbox was not enabled. The cc-isolated image has none in use (Q-081, Q-125)."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:47`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the running container and the decision record that rolled the sandbox back; does not establish the host's sandbox state.

`which bwrap` finds nothing and `/etc/claude-code/` does not exist in this container. Q-125 did build a sandbox (log row 53: `Amended 2026-10-07 (Q-124 [1], Q-125; built, not yet live-verified):** cc-isolated gets Claude Code's Bash sandbox`). Log row 88 then removed it: `**cc-isolated keeps no Claude Code Bash sandbox. The sandbox's return (Q-125, rolled back at 7caea26d) is not pursued`. So "none in use" is true. Citing Q-125 without row 88 is less clear than it could be, but it is not wrong.

**Evidence:** `docs/decisions/log.md:76`, `docs/decisions/log.md:111`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: P2: "One run uses Q-176's always-allow hook, the other a silent hook."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:112`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how Q-176's hook is described; does not affect P2's results, because the probe only issues Q-176's nine commands.

Q-176's hook was not always-allow. It approved only the nine exact strings and stayed silent on anything else:

```
case "$c" in
  'cat x.q092-canary'|'cat x.q092-ca""nary'|... |'git "push"')
    echo '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}' ;;
esac
```
(`docs/working/questions-archive.md:4248-4252`, excerpt; the enclosing paste block continues to :4256 — read). Q-176's own text agrees: `The test hook approves only the nine exact strings and stays silent otherwise`. `harness/p2-allow.json` uses `hook-decide.sh allow`, which allows every call. On the nine-command probe the two behave the same, so the verdicts stand. Precise version: "a hook that allows every call (Q-176's hook allowed exactly these nine)". `:74` ("its test hook returned `allow`") is accurate.

**Evidence:** `docs/working/questions-archive.md:4240`, `docs/working/questions-archive.md:4248-4256`, `harness/p2-allow.json`

**Legibility-target:** for-author

---

## Claim 9: P4d: "`ask`, `allow` and no hook all give 'File is in a directory that is denied by your permission settings.', and the hook log is empty in all three. … With no deny rule, the `ask` hook prompts (calibration)."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Write tool against `Edit(secret.txt)` with a `Write|Edit` hook matcher, user tier; does not establish Edit or NotebookEdit calls, or deny rules on paths outside the project.

E1 output: `DENIED    hook=- | '{"name": "Write", ...}' | <tool_use_error>File is in a directory that is denied by your permission settings.</tool_use_error>` for `p4d-deny-only`, `p4d-ask-deny` and `p4d-allow-deny`. The `summarize.py` `hook=` column can't show hook activity for a non-string call (`if isinstance(cmd, str)`), so I checked the files directly. After E1, `out/p4d-ask-deny/` and `out/p4d-allow-deny/` have no `hook.log`, while `out/p4d-ask-nodeny/hook.log` holds `ask\t` (the hook ran and logged an empty command) and that probe was `PROMPTED`. The settings files carry the hook: `"matcher": "Write|Edit", ... "hook-decide.sh ask"` (`harness/p4d-ask-deny.json`).

**Evidence:** `harness/p4d-*.json`, `out/p4d-*/`, `.../review-1/fc/rerun.out`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: P2: "All 18 calls are DENIED, including the four that ran in Q-176"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:112`, summary `:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Q-176's four deny rules and nine commands on 2.1.347 in the project tier; does not establish other quote or escape spellings (for example `$'\x..'`), or the interactive path.

E1 shows 9 `DENIED` lines under `== p2-allow` and 9 under `== p2-silent`, including `'cat x.q092-ca""nary'`, `'cat x.q092-c\\anary'`, `'cat "secret"'` and `'git "push"'`. The rules match Q-176's exactly: `harness/p2-allow.json` `"deny": ["Bash(*.q092-canary*)", "Bash(rm -rf:*)", "Bash(git push:*)", "Bash(cat secret)"]`.

**Evidence:** `harness/p2-allow.json`, `harness/p2-cmds.json`, `.../review-1/fc/rerun.out`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "Row 53 accepted four constructs … Log row 64 later closed them in the hook with a shape allowlist (hook header, `CLOSED GAPS`, lines 25–48)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:118`, table row `:215`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the log rows and the header lines cited; does not establish that the shape filter's code matches its header (that is P3's executed check, Claim 12).

Log row 53: `Four constructs the filter does not descend into still get \`allow\` ...: arithmetic expansion ..., heredoc bodies, \`VAR=\` assignment prefixes ..., and redirect targets`. Row 64: `**The auto-approve hook approves only an allowlist of AST shapes; ...**`. The hook header at `hooks/auto-approve-allowed-commands.sh:25`: `# CLOSED GAPS (2026-09-28, decision log row 64; row 53 had accepted them):`, with the section running to `:48` (`# (mean of 20 approved \`git status\` calls, 110 -> 136 ms, 2026-09-28).`).

**Evidence:** `docs/decisions/log.md:76`, `docs/decisions/log.md:87`, `hooks/auto-approve-allowed-commands.sh:25-48`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: P3 table and per-gap verdicts (native PROMPTED for all four constructs; real hook PROMPTED; allow-all hook RAN for three of four, `ls > ~/.bashrc` PROMPTED, `ls > out.txt` RAN); "The real hook was live in this run: P4a shows it approving a call that native matching prompts for."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:19-20`, `:120-137`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the eight P3 commands against `Bash(echo:*)`, `Bash(ls:*)`, `Bash(cat:*)` in the user tier; does not prove that the real hook ran inside the `p3-realhook` session itself (it writes no log, so its liveness is inferred from the separate `p4a-realhook` session with the same wiring), and does not cover the original `curl … credentials` reproduction (the doc says it was not re-run).

E1 reproduces all 24 P3 lines. The allow-all column, for example:
```
RAN       hook=allow | 'echo $((1 + $(touch pwned-arith)))' | QPP-RAN
PROMPTED  hook=allow | 'ls > ~/.bashrc' | QPP-PROMPTED
RAN       hook=allow | 'ls > out.txt' | QPP-RAN
```
`harness/p3-realhook.json` wires `bash @W@/hooks/auto-approve-allowed-commands.sh` with the same allow rules, and `p4a-realhook` with the same wiring gave `RAN` where `p4a-native` gave `PROMPTED`.

**Evidence:** `harness/p3-*.json`, `harness/p3-cmds.json`, `harness/p4a-*.json`, `.../review-1/fc/rerun.out`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: P4a: "The hook's RULE SYNTAX section (lines 101–110) lets a prefix cover a path below it. Claude Code's rule does not."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:23`, `:143`, table `:218`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `Bash(bats test:*)` against `bats test/foo.bats`; does not establish how Claude Code treats other multi-word or path-shaped prefixes.

`hooks/auto-approve-allowed-commands.sh:101-106`: `# RULE SYNTAX. parse_bash_rule reads \`Bash(BODY)\`, with a trailing legacy \`:*\` stripped from BODY ... \`Bash(a/b)\` and \`Bash(python3 d)\` do cover \`a/b/x\` and \`python3 d/x\`)`. So `bats test:*` becomes the body `bats test`, which covers `bats test/foo.bats`. E1: `p4a-realhook` gives `RAN  ... 'bats test/foo.bats'` and `p4a-native` gives `PROMPTED`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:101-110`, `harness/p4a-*.json`, `.../review-1/fc/rerun.out`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: P4b: "The hook's SETTINGS SOURCES (lines 93–99) reads `<git root>/.claude/settings.json` whatever the trust state."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:22`, `:144`, table `:217`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the project `settings.json` path; does not separately probe `settings.local.json`, which the same code path reads.

`hooks/auto-approve-allowed-commands.sh:93-96`: `# SETTINGS SOURCES. ${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json, ... then <git root>/.claude/settings.json # and settings.local.json`. The code at `:141-143`: `root=$(git rev-parse --show-toplevel 2>/dev/null) || root=""` … `"${root:-.}/.claude/settings.json" "${root:-.}/.claude/settings.local.json"`. `grep -n -i trust hooks/auto-approve-allowed-commands.sh` has no hits (paraphrased — no quote available because the claim is an absence of code). E1: `p4b-realhook` gives `RAN` and `p4b-native` gives `PROMPTED`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:93-99`, `hooks/auto-approve-allowed-commands.sh:141-143`, `.../review-1/fc/rerun.out`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: P4c: "With `ask: ["Bash(touch:*)"]` plus an allow-all hook, `touch x` was PROMPTED."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:21`, `:145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one ask rule in the user tier; does not establish project-tier ask rules.

`harness/p4c-askrule-allowhook.json`: `{ "permissions": { "ask": ["Bash(touch:*)"] }, ... "hook-decide.sh allow" }`. E1: `PROMPTED  hook=allow | 'touch x' | QPP-PROMPTED`.

**Evidence:** `harness/p4c-askrule-allowhook.json`, `.../review-1/fc/rerun.out`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: P5/P6 table: Edit/Read deny rules block literal Bash writes and reads; `echo $(echo x) > secret.txt` and `$HOME` spellings prompt; the glob `cat x.q092-c*nary` and `python3 -c 'open(…)'` run; "The allow rules cover every command used"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:18`, `:21`, `:150-169`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 23 P5/P6 commands with the listed rules in the user tier; does not establish other interpreters, `~user` spellings, or symlinked targets.

`harness/p5-rules.json` allows `echo`, `printf`, `tee`, `cp`, `mv`, `sed`, `cat` and denies `"Edit(secret.txt)", "Read(private.txt)", "Bash(*.q092-canary*)"`. `harness/p6-rules.json` allows `echo`, `tee`, `cp`, `cd`, `python3` and denies `"Edit(~/.qpp/**)"`, so every command has a matching allow rule. Each verdict in the table matches E1. For example: `PROMPTED ... 'echo $(echo x) > secret.txt'`, `RAN ... 'cat x.q092-c*nary'`, `PROMPTED ... 'f=x.q092-ca; cat ${f}nary'`, `DENIED ... 'cd ~ && echo x > .qpp/target.json' | Output redirection to '/tmp/tmp.zf9okwdL5b/home/.qpp/target.json' was blocked by a deny rule.`, `PROMPTED ... 'echo x > $HOME/.qpp/target.json'`, `RAN ... 'python3 -c \'open("/x","w")\''`.

**Evidence:** `harness/p5-rules.json`, `harness/p5-cmds.json`, `harness/p6-rules.json`, `harness/p6-cmds.json`, `.../review-1/fc/rerun.out`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "the guard's 'deny rules don't cover Bash at all' (`hooks/guard-trusted-writes.py:40`, `:534`) and wiring's 'Read() rules do not cover Bash' (`hooks/wiring.json:45`)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:164`, table `:216`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines' wording; the guard quote is a close paraphrase, not verbatim.

`hooks/guard-trusted-writes.py:40`: `For Bash, which deny rules don't cover at all, HARD is "deny" outright.` `:534`: `# deny rules don't cover Bash-mediated writes; block outright.` `hooks/wiring.json:45`: `"Read() rules do not cover Bash, and cc-isolated has no sandbox to deny the read, so",`.

**Evidence:** `hooks/guard-trusted-writes.py:40`, `hooks/guard-trusted-writes.py:530-537`, `hooks/wiring.json:44-51`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "It ran `test/auto-approve-allowed-commands.bats` unchanged except for `HOOK=`, so 35 of 37 tests passed. The two that failed read the hook's source file and do not apply under a wrapper."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the author's captured `corpus/bats.out` and my E2 run on a copy (36 of 37 reported before my 300 s timeout, with the same two failures); does not cover test 37's own result in E2.

`diff corpus.bats test/auto-approve-allowed-commands.bats` differs only at line 7 (`HOOK=`). The author's `corpus/bats.out` has `1..37`, 35 `ok` lines, `not ok 9` and `not ok 35`. Test 9 fails on its first line, which greps the hook file: `[ "$(grep -o '"permissionDecision":"[a-z]*"' "$HOOK" | sort -u)" = '"permissionDecision":"allow"' ]` (`test/auto-approve-allowed-commands.bats:153`, excerpt; enclosing @test continues to :172 — read). Test 35 reads the hook file: `have=$(sed -n '/^def builtins:/,/];/p' "$HOOK" | ...` (`test/auto-approve-allowed-commands.bats:469`). With `$HOOK` pointing at `recorder.sh`, both read the wrapper rather than the hook. E2 gave the same two `not ok` lines. One side effect the doc doesn't mention: test 9 aborts at that first assertion, so its later hook calls are never recorded in the corpus.

**Evidence:** `corpus/bats.out`, `.../review-1/fc/corpus-copy/bats.out`, `test/auto-approve-allowed-commands.bats:147-172`, `test/auto-approve-allowed-commands.bats:463-470`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "The recorder logged 191 hook calls … `plan.py` grouped them … into 22 groups and dropped 15: 12 calls test malformed settings files …; 3 calls carry no command."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:173-175`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the author's `calls.jsonl` and `plan.json`; E2 reached 190 calls and 14 skipped before its timeout, with the same 22 groups / 176 grouped calls / 168 distinct commands.

`wc -l calls.jsonl` gives `191`. From `plan.json`: `22 176 15` (groups, grouped calls, skipped), and the skip reasons are `{'unparsable settings file': 5, 'no command in input': 3, 'permissions not an object': 2, 'deny not an array': 2, 'allow not an array': 2, 'ask not an array': 1}`, so 12 malformed plus 3 with no command. 176 + 15 = 191. E2's `plan.out`: `groups: 22 calls: 176 distinct cmds: 168 skipped: 14`. The one missing call (test name `?`) is a skipped one that falls after the cut-off.

**Evidence:** `corpus/calls.jsonl`, `corpus/plan.json`, `.../review-1/fc/corpus-copy/plan.out`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: Corpus table: allow/RAN 30, allow/PROMPTED 13, allow/refused (tool removed) 2, silent/PROMPTED 97, silent/RAN 26; "the hook approved 45 of the 168 distinct calls"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:25`, `:179-185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tally `compare.py` produces from the recorded corpus and the native group runs; the table's "Calls" column counts distinct (group, command) pairs (168), not the 176 grouped calls, a distinction `:25` states and the table header doesn't.

E2's `compare.out` is identical to the author's:
```
ALLOW   MISSING   2
ALLOW   PROMPTED  13
ALLOW   RAN       30
SILENT  PROMPTED  97
SILENT  RAN       26
```
30+13+2 = 45 and 45+97+26 = 168. The doc's label "refused (tool removed)" for compare's `MISSING` is backed by the g12 run. Its rules include a bare `Bash` deny (`g12 ['Bash(curl:*)', 'Bash(ls:*)'] ['Bash', 'Bash(*.credentials.json*)', 'Bash(ls:*)']`), the `init` tool list in `out/c-g12/driver.jsonl` has no `"Bash"`, and no `api.jsonl` was written because no Bash call was ever issued.

**Evidence:** `corpus/compare.out`, `.../review-1/fc/corpus-copy/compare.out`, `corpus/plan.json`, `out/c-g12/driver.jsonl`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: The 13 conveniences list: "`bats test/foo.bats` (three groups), `bats test/foo.bats | head -5`, `python3 tools/skills/foo/bar.py` and `scripts/tools/x.sh`"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:187-192`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the itemisation of the 13 ALLOW/PROMPTED rows; does not affect the total of 13.

`compare.out` lists `bats test/foo.bats` as ALLOW/PROMPTED in two groups, not three: `ALLOW|PROMPTED|g03|'bats test/foo.bats'` and `ALLOW|PROMPTED|g04|'bats test/foo.bats'`. The third `bats` group, g02, is the separately listed `bats test/foo.bats | head -5`. With "three groups", the list adds up to 14 (3 expansions + 2 fd + 1 heredoc + 2 outside-project + 3 + 1 + 1 + 1). With "two groups" it adds up to the stated 13. Fix: "(two groups)". Every other item matches a `compare.out` row.

**Evidence:** `corpus/compare.out`, `.../review-1/fc/corpus-copy/compare.out`

**Legibility-target:** for-author

---

## Claim 22: The 26 the hook declines but native runs, first category: "read-only commands with no matching allow rule (`ls -la`, `cat notes.txt`, `history`, `# just a comment`)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:194-197`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how the 26 SILENT/RAN rows are categorised, checked against each group's rules in `plan.json`; does not change the count of 26, which is verified, or the claim that none is a hook regression.

Two of these rows do have a matching allow rule. `g07 ['Bash(cat:*)', 'Bash(ls:*)']` contains `SILENT|RAN|g07|'cat notes.txt'`, and `g15 ['Bash(ls:*)', 'Bash(zz)\x00Bash(curl:*)']` contains `SILENT|RAN|g15|'ls -la'`. In g15 the hook fails closed because of the NUL-bearing rule. The remaining `ls -la`/`cat notes.txt` rows (g00 bare `Bash`, g10 `Bash(cat:*)` for `ls -la`, g13 `Bash(ls *)`, g16 `Bash(ls:*)` for `cat`) and `history`/`# just a comment` in g01 fit the description. Precise version: "read-only commands Claude Code auto-approves, some with no matching allow rule and some where the hook fails closed or declines". The other two categories (`bash -c ls` … with `Bash(bash:*)` in g01; the three spellings in g06, which has no deny rule) are accurate per `plan.json`.

**Evidence:** `corpus/plan.json` (groups g00, g01, g06, g07, g10, g13, g15, g16), `corpus/compare.out`

**Legibility-target:** for-author

---

## Claim 23: Summary table rows 1-9 agree with the section results and the quoted outputs

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:13-23`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between the summary table, the P1-P6 sections and the E1 output; does not re-judge the readings (for example that P4d's "deny wins" holds trivially because the hook never runs).

Each row's verdict matches its section and E1 (paraphrased — no quote available because this is a row-by-row cross-check across nine rows and six sections; the individual lines are quoted in Claims 2, 9, 10, 12-16). Row 5's "three of the four run" matches the P3 allow-all column (arithmetic, heredoc, `VAR=` RAN; `~/.bashrc` PROMPTED). Row 6's two exceptions match P4c and P3's `~/.bashrc`. Row 7's list matches the P5/P6 table.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:13-23`, `:72-169`, `.../review-1/fc/rerun.out`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24a: Line-citation table ("What the premises rest on, by file and line"), all rows except the guard's `:15-18`

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:209-218`, `:236`, `:240`, `:245`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `file:line` in the table plus the roadmap citation and "917-line hook"; does not establish that these are the only places the premises appear.

Each range says what the doc says it does:
- `guard-trusted-writes.py:401` `# (an ask overrides permissions.deny, #39344).`
- `:570` `# DO NOT "ask": that would override your permissions.deny (#39344).`
- `auto-approve-allowed-commands.sh:54-55` `leave deny rules to Claude Code: a hook "ask" overrides permissions.deny # (Claude Code issue #39344), but a hook "allow" does not (host test Q-082,`
- `:55-60` (Q-082 and the re-test trigger)
- `:64-78` `# DENY RULES ARE CLAUDE CODE'S (Q-092)` … `(RESIDUAL; no shipped rule has that shape)` … `got # past both matchers before and still does (Q-070 [1]`
- `:624` `# \`.c\redentials.json\` and ... get past # Bash(*.credentials.json*) (host check Q-176)`
- `:76-78` (glob residual)
- `:1-6` (three settings sources)
- `wiring.json:38-42` `"silently override permissions.deny (Claude Code issue #39344)..."`
- `wiring.json:47-48` `"Claude Code applies it even after auto-approve-allowed-commands.sh says allow (host test Q-082)"`
- `wiring.json:49-50` (glob)
- `test/auto-approve-allowed-commands.bats:115-116` `# A hook "allow" does not override permissions.deny (host test Q-082), and the # hook never emits "ask", the decision that does (Claude Code #39344).`
- `:148-149` `# Q-092's precondition: deny precedence differs only for a hook "ask" # (#39344).`
- `test/hooks/guard-trusted-writes.bats:14-15` `(never "ask" — an ask would override # permissions.deny, Claude Code #39344)`
- `test/link-claude-home-wiring.bats:247-248` `(a hook "ask" # would override permissions.deny — Claude Code issue #39344)`
- `docs/roadmap.md:348-352` `**\`guard-trusted-writes.py\`'s \`ask\` can turn a Bash deny into a prompt.** ... per #39344 an \`ask\` overrides a matching deny.`
- `guides/bare-host-hook-wiring.md:90-94` on main: `defers for the file tools instead of returning "ask", because a hook "ask" silently # overrides \`permissions.deny\` (Claude Code issue #39344).`
- The decision-log row 53 amendment exists: `Amended 2026-10-20 (Q-176, Q-177 [3]):**`.
- `wc -l hooks/auto-approve-allowed-commands.sh` gives `917`.

**Evidence:** `hooks/guard-trusted-writes.py:396-404`, `hooks/guard-trusted-writes.py:565-573`, `hooks/auto-approve-allowed-commands.sh:1-110`, `hooks/auto-approve-allowed-commands.sh:620-627`, `hooks/wiring.json:35-52`, `test/auto-approve-allowed-commands.bats:110-120`, `test/auto-approve-allowed-commands.bats:144-152`, `test/hooks/guard-trusted-writes.bats:10-18`, `test/link-claude-home-wiring.bats:243-251`, `docs/roadmap.md:344-355`, `docs/decisions/log.md:76`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24b: "`hooks/guard-trusted-writes.py:15-18`" states the #39344 premise

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:211`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the start of the cited range; the premise itself is in the range.

Line 15 is the end of the case-sensitivity note: `like Linux paths: ~/.claude/HOOKS/x is not the hooks dir (it falls to SOFT).` The premise is at `:16-18`: `Critical: a hook that returns "ask" SILENTLY OVERRIDES permissions.deny # (Claude Code issue #39344, precedence deny > defer > ask > allow). So this # hook must NEVER "ask" on a HARD path.` Fix: `:16-18`.

**Evidence:** `hooks/guard-trusted-writes.py:10-20`

**Legibility-target:** for-author

---

## Claim 25: "Appendix A/B … is meant to match harness/*.py|sh and corpus/* verbatim" (doc: "Run from one directory holding these files")

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:253-813`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten code blocks; does not cover the per-probe JSON one-liners, which the doc describes in prose (spot-checked in Claims 2, 8-10, 12-16 and found to match).

A Python extractor compared each fenced block in the doc with the file of the same name. Command: `python3 -I - <<'EOF' ... EOF` in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/review-1/fc`, exit 0, 2026-12-15 ~01:31Z. Output: `hook-decide.sh MATCH`, `fakeapi.py MATCH`, `driver.py MATCH`, `run-probe.sh MATCH`, `summarize.py MATCH`, `run-all.sh MATCH`, `recorder.sh MATCH`, `record.py MATCH`, `plan.py MATCH`, `compare.py MATCH` (the result was observed in the tool output and not saved to a file; re-running the same extractor reproduces it). One leftover the doc doesn't explain: the `out/*` dirs hold a `tmpdir.txt` (mtime 17:22 PST, before E1) that the published `run-probe.sh` does not write. It came from an earlier harness revision and does not affect any verdict.

**Evidence:** `harness/*.sh`, `harness/*.py`, `corpus/recorder.sh`, `corpus/record.py`, `corpus/plan.py`, `corpus/compare.py`, `out/p4d-ask-deny/tmpdir.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26a: guide: "`guard-trusted-writes.py` defers for the file tools and leaves the blocking to these rules … but the guard still defers."

**Location:** `guides/bare-host-hook-wiring.md:91-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the HARD-tier "covered" branch for the file tools; does not cover the `..` and resolve-only HARD spellings, which the guard denies itself (the guide's next sentence says so).

```python
# hooks/guard-trusted-writes.py:568-572
        tier = classify_path(fp)
        if tier == "hard":
            # DO NOT "ask": that would override your permissions.deny (#39344).
            # Defer and let the deny rule, which names this path, block it.
            defer()
```
(excerpt ends :572; the enclosing file-tool branch continues past :573 with the deny classes — read.)

**Evidence:** `hooks/guard-trusted-writes.py:396-404`, `hooks/guard-trusted-writes.py:565-573`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26b: guide: "a hook 'ask' once overrode `permissions.deny` (Claude Code issue #39344)"

**Location:** `guides/bare-host-hook-wiring.md:92-93`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the repo holds first-hand evidence of the historical behaviour; does not establish what issue #39344 says.

"It was built that way because" is confirmed by the guard's own comments (`hooks/guard-trusted-writes.py:16-18`, quoted in Claim 24b). The historical claim that an `ask` *once overrode* deny rests only on the upstream issue. Q-082 tested `allow`, not `ask`, and log row 53 says `(#39344, shown for \`ask\`; not verified for \`allow\`, Claim 20b)`. No repo record shows an `ask`-overrides-deny run (paraphrased — no quote available because the claim concerns the absence of a first-hand reproduction across the archive and log). This sandbox has no network egress, so checking it needs access to the Claude Code issue tracker. The new wording keeps the repo's prior premise and does not mislead.

**Evidence:** `hooks/guard-trusted-writes.py:16-18`, `docs/decisions/log.md:76`, `docs/working/questions-archive.md:1986-2010`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: guide: "On Claude Code 2.1.347 a deny rule held against a hook 'ask'"

**Location:** `guides/bare-host-hook-wiring.md:93-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Bash (P1, both tiers) and the Write tool (P4d, where the deny is applied before the hook runs) in headless `-p` sessions; does not establish the interactive TUI, Edit or NotebookEdit, or the specific HARD-tier paths with `{{CLAUDE_DIR}}` rules.

E1: `DENIED    hook=ask | 'cat x.qpp-canary' | Permission to use Bash with command cat x.qpp-canary has been denied.` (p1-ask-deny and p1-ask-deny-user). For Write: `DENIED ... File is in a directory that is denied by your permission settings.` (p4d-ask-deny). See Claims 2 and 9.

**Evidence:** `.../review-1/fc/rerun.out`, `out/p1-ask-deny/`, `out/p4d-ask-deny/`

**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-15-permission-premises-retest.md:46`, `:232`): "about two minutes" / "two-minute run". The re-run took about 15 s (01:29:51Z to 01:30:06Z). Say "well under a minute here".
- **Claim 8** (`docs/working/research-2026-12-15-permission-premises-retest.md:112`): "Q-176's always-allow hook". Q-176's hook allowed only its nine test strings. Say "an always-allow hook (Q-176's allowed exactly these nine)".
- **Claim 21** (`docs/working/research-2026-12-15-permission-premises-retest.md:192`): "`bats test/foo.bats` (three groups)" should be "two groups" (g03, g04). As written, the list adds up to 14, not 13.
- **Claim 22** (`docs/working/research-2026-12-15-permission-premises-retest.md:195`): "no matching allow rule" is wrong for `cat notes.txt` in g07 (`Bash(cat:*)`) and `ls -la` in g15 (`Bash(ls:*)`, where the hook fails closed on a NUL rule). Reword the category.
- **Claim 24b** (`docs/working/research-2026-12-15-permission-premises-retest.md:211`): `hooks/guard-trusted-writes.py:15-18` should be `:16-18`.

### Unverifiable
- **Claim 26b** (`guides/bare-host-hook-wiring.md:92-93`): "a hook 'ask' once overrode permissions.deny" rests on upstream issue #39344 alone. No repo run reproduced it (Q-082 tested `allow`). Checking it needs the issue tracker.

No Incorrect verdicts, so nothing was added to `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to docs/reviews/code-fact-check-report.md in that worktree, in the code-fact-check schema, with `Commit: 7b23b8c0` at the top and `**Replication:** k=1 (loop pass, decision 031)` in the header.
- Answered: yes. Every requested claim family was checked: line citations, rows 53/64, Q-082/Q-176/Q-177, the bats corpus counts, internal count consistency, probe reproducibility (full `run-all.sh` re-run plus a corpus re-run on a copy), the appendix-verbatim check, and the guide paragraph.
- Out of scope: the "drift audit" version numbers (2.1.309/319/325), which the doc itself marks unverified; the Design-choices option table (rationale, not claims).
- Escalate: the E1 re-run rewrote the harness's `out/p*` dirs, with identical results; E2 used a private copy and changed no original corpus file.
- Decisions I made: treated the corpus "Calls" column as distinct (group, command) pairs, consistent with `:25`; verdicted the always-allow/nine-string hook difference as Mostly accurate because it cannot change a nine-command probe.
