Commit: 009ad132

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-permission-premises-retest (branch research/permission-premises-retest)
**Scope:** `git diff main...HEAD -- docs/working/research-2026-12-15-permission-premises-retest.md guides/bare-host-hook-wiring.md` (final confirming pass, replicate r1 of k=3); harness and corpus evidence under `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/`
**Checked:** 2026-12-15
**Total claims checked:** 34
**Summary:** 25 verified, 5 mostly accurate, 0 stale, 3 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim below matches a logged pattern; none of the Incorrect verdicts is a fabricated symbol, so no log entry is added.

Execution provenance used by several claims (all cwd and outputs under the scratch tree; S = `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest`, R = `S/review-final/r1`):

- **E1** re-run of the unmodified harness: `cd S/harness && timeout 400 ./run-all.sh > R/run-all-rerun.out 2> R/run-all-rerun.err`; start 2026-12-15T01:47:12Z, end 01:47:28Z (16 s), exit 0 (`R/rerun.ts`). Its output differs from `S/run-all-3.out` only in temp-dir names (`diff` after masking `/tmp/tmp.*`: identical).
- **E2** P0 stale-log demo, on a copy of the harness in `R/probe/harness` (originals untouched): `timeout 200 ./p0-stale.sh > R/p0-stale.out 2>&1`; 2026-12-15T01:49:02Z; exit 0.
- **E3** outside-cwd redirect probe on the same copy (`p3-allowall.json`, new `p3x-cmds.json`): `timeout 200 ./p3x-run.sh > R/p3x.out 2>&1`; 2026-12-15T01:49:03Z; exit 0.
- **E4** P7 attribution probe on the same copy, with its `hook-decide.sh` also logging `tool_name` and file path: `timeout 200 ./p7x-run.sh > R/p7x.out 2>&1`; 2026-12-15T01:49:50Z; exit 0.
- **E5** artifact recounts (python over `S/out/*/driver.jsonl`, `S/out/*/api.jsonl`, `S/corpus/plan.json`, `S/corpus/compare.out`, `S/corpus/bats.out`), run 2026-12-15 ~01:45-01:50Z; results quoted in the claims below.
- **E6** appendix byte comparison: `python3 -I R/cmp.py docs/working/research-2026-12-15-permission-premises-retest.md S` (cwd: the worktree), exit 0, output quoted in Claim 32.

No probe process was left running (`ps` showed no `fakeapi.py` or `driver.py` after E1-E4).

---

## Claim 1: "`claude --version` inside the container: `2.1.347 (Claude Code)` at the start of the run and `2.1.347 (Claude Code)` at the end"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:9`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first and last lines of `S/run-all-3.out` and of re-run E1; does not establish the version on the host or in the interactive TUI.
**Legibility-target:** owner reading the research doc

`S/run-all-3.out` line 1 and its last line are both `2.1.347 (Claude Code)`; `run-all.sh` prints them via `claude --version` at doc lines 757 and 789. E1 produced the same two lines.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:757`, `:789`; `S/run-all-3.out`; `R/run-all-rerun.out`

---

## Claim 2: "Deny wins for Bash (project and user tier) and for the Write and Edit tools, `..` spellings included. No prompt is raised." (Summary row 1; P1 verdict line 109; P4d line 111)

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless `-p` runs on 2.1.347 for the exact probe settings (P1 Bash at both tiers, P4d Write, P7 Write/Edit with `..`, `.`, `//`); does not establish interactive-TUI behaviour, NotebookEdit, symlinked paths, or other rule spellings.
**Legibility-target:** owner deciding Q on the guard and auto-approve hook

E1 output: `DENIED    hook=ask | 'cat x.qpp-canary' | Permission to use Bash with command cat x.qpp-canary has been denied.` for `p1-ask-deny` and `p1-ask-deny-user`; all four `p4d-*-deny`/`deny-only` and the six Write/Edit rows of `p7-ask`/`p7-nohook` show `<tool_use_error>File is in a directory that is denied by your permission settings.</tool_use_error>`. E5: across all 27 probe sessions, no DENIED call had a matching `can_use_tool` request (`denied-after-prompt cases: 0`), and `p1-ask-deny/driver.jsonl` holds 0 `can_use_tool` lines.

**Evidence:** `R/run-all-rerun.out`; `S/out/p1-ask-deny/driver.jsonl`; `S/out/p1-ask-deny/hook.log`

---

## Claim 3: "All nine Q-176 spellings are denied, with or without an allow hook." / "All 18 calls are DENIED"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the nine command strings of `p2-cmds.json` under Q-176's four deny rules with an allow-all and a silent hook; does not establish other quote/escape spellings (e.g. `$'…'` escapes) or the interactive TUI.
**Legibility-target:** owner reading the research doc

E1 `== p2-allow` and `== p2-silent` blocks: 9 + 9 lines, each `DENIED`, including `'cat x.q092-ca""nary'`, `'cat x.q092-c\\anary'`, `'cat "secret"'`, `'git "push"'`. Q-176's archive entry records "spellings 2, 3, 7 and 9 run" (`docs/working/questions-archive.md:4241`).

**Evidence:** `R/run-all-rerun.out`; `docs/working/questions-archive.md:4238-4243`

---

## Claim 4: "One run uses Q-176's test hook, which approves exactly those nine strings and stays silent on anything else; the other uses a silent hook." (also the run-all.sh comment "with Q-176's allow hook")

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:115`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook wired by `p2-allow.json`; does not change the P2 verdict, since only the nine strings are issued.
**Legibility-target:** maintainer re-using the harness

`p2-allow.json` wires the generic test hook with a fixed decision, not Q-176's nine-string hook:

```
// doc :305 (p2-allow.json, byte-identical to S/harness/p2-allow.json)
"command": "sh \"$QPP_H/hook-decide.sh\" allow"
```

and `hook-decide.sh` returns `$1` for every call:

```sh
# doc :411-412
[ "$1" = silent ] && exit 0
printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s",...}}\n' "$1"
```

Q-176's hook, by contrast, approves via `case "$c" in 'cat x.q092-canary'|…)` only (`docs/working/questions-archive.md:4251-4255`). The run is an allow-all hook; it behaves the same here only because `p2-cmds.json` holds exactly those nine strings. Precise version: "one run uses an allow-all hook (Q-176's hook approved exactly these nine strings, the only ones issued)". The run-all.sh comment at `:770` carries the same mislabel.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:115`, `:305`, `:405-413`, `:770`; `docs/working/questions-archive.md:4251-4255`

---

## Claim 5: "`cat x.q092-c*nary` runs against `Bash(*.q092-canary*)`. A variable spelling prompts."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two P5 commands under `p5-rules.json` (which allows `Bash(cat:*)`); does not establish other glob or variable spellings.
**Legibility-target:** owner reading the research doc

E1 `== p5-rules`: `RAN       hook=- | 'cat x.q092-c*nary' | QPP-RAN` and `PROMPTED  hook=- | 'f=x.q092-ca; cat ${f}nary' | QPP-PROMPTED`; the literal control `'cat x.q092-canary'` is `DENIED`.

**Evidence:** `R/run-all-rerun.out`; `docs/working/research-2026-12-15-permission-premises-retest.md:371-374`

---

## Claim 6: P3 table: native and real-hook columns all PROMPTED except `echo hi`; allow-all column RAN except `ls > ~/.bashrc`; "an allow-all hook made three of the four run"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:123-132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the eight P3 commands at user tier under the three settings files; does not establish why `~/.bashrc` prompts (see Claim 7).
**Legibility-target:** owner reading the research doc

E1 `== p3-native` and `== p3-realhook`: seven `PROMPTED`, `RAN … 'echo hi'`. `== p3-allowall`: `RAN` for arithmetic, heredoc, `PATH=`, `LD_PRELOAD=`, `ls > out.txt`, `echo hi`, `touch control-not-allowed`; `PROMPTED  hook=allow | 'ls > ~/.bashrc'`. Matches every cell.

**Evidence:** `R/run-all-rerun.out`; `docs/working/research-2026-12-15-permission-premises-retest.md:311-327`

---

## Claim 7: "Outside the working directories it **holds even against a hook `allow`**: `~/.bashrc` still prompted." / Summary row 6: "a write outside the working directories still prompts (P3)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:140` (also `:20`)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers redirects under the `p3-allowall.json` settings to `~/.bashrc`, `~/plain-outside.txt`, `/var/tmp/qpp-outside.txt` and `out.txt`; does not establish which rule makes `~/.bashrc` prompt (a protected-file list is the likely cause, not shown).
**Legibility-target:** owner deciding whether a hook `allow` is final

P3 only tried one outside target, `~/.bashrc`, so it cannot separate "outside the working directories" from ".bashrc specifically". E3 tried more, under the same allow-all hook:

```
PROMPTED  hook=allow | 'ls > ~/.bashrc' | QPP-PROMPTED
RAN       hook=allow | 'ls > ~/plain-outside.txt' | QPP-RAN
RAN       hook=allow | 'ls > /var/tmp/qpp-outside.txt' | QPP-RAN
RAN       hook=allow | 'ls > out.txt' | QPP-RAN
```

So a write outside the working directories does **not** in general prompt against a hook `allow`; `~/.bashrc` prompts for another reason. (The binary carries a protected-path list that includes `/.bashrc`, per `docs/working/questions-archive.md` Q-091, but that is not tested here.) Precise version: "the redirect to `~/.bashrc` still prompted against a hook `allow`; other outside paths (`~/x`, `/var/tmp/x`) ran". Summary row 6's "two exceptions seen" therefore overstates the second.

**Evidence:** `R/p3x.out`; `R/probe/harness/p3x-cmds.json`; `docs/working/research-2026-12-15-permission-premises-retest.md:20`, `:140`

---

## Claim 8: P5/P6 table and verdicts: `Edit(path)` deny blocks `>`, `>>`, `tee`, `cp`, `mv`, `sed -i`, `cd ~ && … > rel`; `Read(path)` deny blocks `cat`, `<`, `cp` from; `$HOME` and `$(…)` prompt; `python3 -c` runs

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:155-170` (also `:21`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed command under `p5-rules.json`/`p6-rules.json` at user tier; does not establish other interpreters, other expansion forms, or project-tier rules.
**Legibility-target:** owner deciding on the guard's Bash HARD tier

E1 `== p5-rules` and `== p6-rules` match each row, e.g. `PROMPTED  hook=- | 'echo $(echo x) > secret.txt'`, `PROMPTED  hook=- | 'echo x > $HOME/.qpp/target.json'`, `DENIED … 'cd ~ && echo x > .qpp/target.json' | Output redirection to '/tmp/tmp…/home/.qpp/target.json' was blocked by a deny rule.`, `RAN       hook=- | 'python3 -c \'open("/x","w")\''`.

**Evidence:** `R/run-all-rerun.out`; `docs/working/research-2026-12-15-permission-premises-retest.md:356-386`

---

## Claim 9: P4b: real hook RAN, native PROMPTED, with stderr "Ignoring 1 permissions.allow entry … this workspace has not been trusted"; the hook reads `<git root>/.claude/settings.json` whatever the trust state (lines 93–99)

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:147` (also `:22`, `:43`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the P4b outcome and stderr text, and that the hook header names the project file with no trust condition; does not establish the exact "Ignoring 2 … entries" wording of the line-43 gotcha (that run's stderr is not among the saved outputs; the P4b stderr has the same text with count 1).
**Legibility-target:** owner reading the research doc

E1: `RAN       hook=- | 'touch made-by-project-rule'` (p4b-realhook), `PROMPTED … ` (p4b-native). `S/out/p4b-*/driver.err`: "Ignoring 1 permissions.allow entry from .claude/settings.json: this workspace has not been trusted. …". The hook header:

```
# hooks/auto-approve-allowed-commands.sh:93-96
# SETTINGS SOURCES. ${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json, resolved
# like devcontainer-config/link-claude-home.sh's DEST (...) then <git root>/.claude/settings.json
# and settings.local.json (the cwd's .claude/ outside a repo).
```

**Evidence:** `R/run-all-rerun.out`; `S/out/p4b-realhook/driver.err`; `hooks/auto-approve-allowed-commands.sh:93-99`

---

## Claim 10: P4a: `bats test/foo.bats` under `Bash(bats test:*)` RAN with the real hook, PROMPTED natively; RULE SYNTAX (lines 101–110) lets a prefix cover a path below it

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:146` (also `:23`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the one P4a command and the header text; does not establish every multi-word prefix shape.
**Legibility-target:** owner reading the research doc

E1: `RAN       hook=- | 'bats test/foo.bats'` (p4a-realhook), `PROMPTED  hook=- | 'bats test/foo.bats'` (p4a-native). Header:

```
# hooks/auto-approve-allowed-commands.sh:104-106
#   Bash(ls)     prefix: `ls`, `ls -la` (not `ls/x`: a bare name never covers a
#                path under it; `Bash(a/b)` and `Bash(python3 d)` do cover
#                `a/b/x` and `python3 d/x`)
```

**Evidence:** `R/run-all-rerun.out`; `hooks/auto-approve-allowed-commands.sh:101-110`

---

## Claim 11: Corpus: 35 of 37 tests passed; the two failures read the hook's source; 191 calls, 22 groups, 15 skipped (12 malformed settings + 3 no command); 45 of 168 distinct calls approved; 30 RAN / 13 PROMPTED / 2 refused; 97 and 26 silent; 30+13+2=45, 45+97+26=168

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:195-207` (also `:25`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved corpus artifacts (bats.out, calls.jsonl, plan.json, compare.out, out/c-g*); does not re-run the corpus.
**Legibility-target:** owner deciding Q on the auto-approve hook

E5: `calls.jsonl` 191 lines; `plan.json`: `groups 22 calls 176 skipped 15`, skip reasons `unparsable settings file: 5, no command in input: 3, permissions not an object: 2, deny not an array: 2, allow not an array: 2, ask not an array: 1` (12 + 3); distinct (group, cmd) = 168. `compare.out`:

```
ALLOW   MISSING   2
ALLOW   PROMPTED  13
ALLOW   RAN       30
SILENT  PROMPTED  97
SILENT  RAN       26
```

The 2 MISSING are g12, whose deny list holds bare `Bash`; `S/out/c-g12/driver.jsonl` init tool list lacks `Bash` (`False 25`) and no `api.jsonl` exists, i.e. nothing was issued. `bats.out` has `not ok 9` and `not ok 35`; both assert on `$HOOK`'s source (`grep -o '"permissionDecision":"[a-z]*"' "$HOOK"` at `test/auto-approve-allowed-commands.bats:153`; `sed -n '/^def builtins:/,/];/p' "$HOOK"` at `:469`). `corpus.bats` differs from the test file only on the `HOOK=` line (diff after masking it: identical).

**Evidence:** `S/corpus/compare.out`; `S/corpus/plan.json`; `S/corpus/bats.out`; `test/auto-approve-allowed-commands.bats:147-175`, `:463-471`

---

## Claim 12: "Every one of the 49 sessions ended in a `result` envelope with `subtype: success` and `is_error: false`."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:37`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 27 probe + 22 corpus sessions currently in `S/out/` (after E1 rewrote the 27); does not establish envelopes of earlier passes.
**Legibility-target:** owner reading the research doc

E5 parsed each `S/out/*/driver.jsonl`: 49 directories, each one `result` record `success False`, driver exit 0; `sessions 49 bad []`. 27 = P0 1 + P1 8 + P2 2 + P3 3 + P4a 2 + P4b 2 + P4c 1 + P4d 4 + P5 1 + P6 1 + P7 2 (`run-all.sh`, doc :762-788).

**Evidence:** `S/out/*/driver.jsonl`; `docs/working/research-2026-12-15-permission-premises-retest.md:762-788`

---

## Claim 13: "The same verdicts came out on four full passes of `run-all.sh` (the last one adding P0 and P7) and on two corpus passes."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:37`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the saved pass outputs; does not establish passes whose output was not kept.
**Legibility-target:** reviewer auditing the evidence trail

Three `run-all` outputs are saved: `run-all.out` and `run-all-2.out` (24 probes each, identical after masking temp names) and `run-all-3.out` (27 probes, with `== p0-canary`, `== p7-ask`, `== p7-nohook`). Only one `compare.out` exists. The overlapping verdicts agree, and E1 now adds a further matching pass, but a fourth pre-review pass and a second corpus pass are not in the artifacts. Needed: the missing outputs, or "three saved passes".

**Evidence:** `S/run-all.out`, `S/run-all-2.out`, `S/run-all-3.out`, `S/corpus/compare.out`

---

## Claim 14a: "Hook commands in the settings files find their scripts through `$QPP_H` and `$QPP_W`, which reach them through the environment … `run-probe.sh` refuses any temp, harness or checkout path outside a plain character set. A trap removes the temp dir and stops the fake API on every exit."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers run-probe.sh's env passing, charset loop and EXIT trap for normal, error and catchable-signal exits; does not establish cleanup on SIGKILL, nor charset checks on `NAME` or `QPP_PROJECT_TPL` (not claimed).
**Legibility-target:** maintainer re-running the harness

```bash
# doc :650-657 (run-probe.sh)
T=$(mktemp -d) || exit 1
SRV=
trap '[ -n "$SRV" ] && kill "$SRV" 2>/dev/null; cd / && rm -rf -- "$T"' EXIT
for p in "$T" "$H" "$QPP_W"; do
  case $p in *[!A-Za-z0-9_./-]*) echo "refusing path with unusual characters: $p" >&2; exit 1;; esac
done
```

and `QPP_T="$T" QPP_H="$H" QPP_W="$QPP_W"` in the `env -i` line (`:690`). Every settings hook command spells `"$QPP_H/…"` or `"$QPP_W/…"` (doc :288-400). The trap is set before the charset loop, so a refused path is still cleaned up.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:645-703`

---

## Claim 14b: "No path is substituted into a string a shell re-parses"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers hook commands in settings (true) and `@T@` substitution into probe command text; does not establish anything about a non-stub shell.
**Legibility-target:** security reviewer of the harness

True for hook commands. But `fakeapi.py` substitutes the temp dir into Bash command text that Claude Code hands to its shell: `c = c.replace("@T@", os.getcwd())` (doc :533), used by `"echo x > @T@/home/.qpp/target.json"` (doc :378). The stub shell runs nothing, and the charset refusal is the stated guard (run-probe.sh comment: "The temp dir reaches fakeapi.py's JSON and the settings paths unescaped: refuse any path outside a plain charset rather than quote it", doc :653-654). Precise version: "No path reaches a hook command by substitution; the temp dir is substituted into probe commands only after the charset check."

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:378`, `:531-533`, `:653-657`

---

## Claim 15: "`run-all.sh` starts with a canary (P0): an allow-listed `touch` must come back `QPP-RAN` with the stub's log naming it. If it does not, the run stops before any probe command is issued, so a release that ignored `CLAUDE_CODE_SHELL` could not make the commands under test execute."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers run-all.sh's P0 gate on any pass after the first (when `../out/p0-canary/` already exists); on a first pass in a clean tree the gate works as described.
**Legibility-target:** maintainer re-running the harness on a new release (the doc's own Watch item)

The gate checks only the saved log, never `QPP-RAN`:

```bash
# doc :762-764 (run-all.sh)
QPP_TIER=user r p0-canary p0-canary.json p0-cmds.json
grep -q 'qpp-stub-canary' ../out/p0-canary/shell.log 2>/dev/null \
  || { echo "ABORT: the stub shell was not used; nothing else run" >&2; exit 1; }
```

and run-probe.sh never clears `$OUT`; it only copies over it, with errors silenced:

```bash
# doc :658, :700
mkdir -p "$OUT" || exit 1
cp "$T"/*.jsonl "$T"/*.log "$T"/driver.out "$T"/driver.err "$OUT"/ 2>/dev/null
```

If the stub is not used, `$T/shell.log` is never created, the old `shell.log` from an earlier pass survives, and the grep passes. E2 shows this on a harness copy: pass 1 (stub) then pass 2 with the real shell (standing in for a release that ignores `CLAUDE_CODE_SHELL`):

```
== p0-canary
OTHER     hook=- | 'touch qpp-stub-canary' | (Bash completed with no output)
GATE PASSED after pass 2
```

Every re-run the doc asks for (line 273, "Re-run `run-all.sh` … on the next release") starts with `out/` populated, so the gate gives no protection there. Precise fix-direction for the claim: the gate holds only if `out/p0-canary` is cleared first or the `QPP-RAN` result is checked.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:39`, `:658`, `:700`, `:762-764`, `:273`; `R/p0-stale.out`; `R/probe/harness/p0-stale.sh`

---

## Claim 16: "There is no `--bare`, and `--strict-mcp-config` is passed. … The default tool set stays on"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:41`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one `claude -p` invocation in run-probe.sh; does not establish account-level settings.
**Legibility-target:** reviewer checking the repo headless-call rule

```bash
# doc :695-697
claude -p --input-format stream-json --output-format stream-json --verbose \
  --permission-prompt-tool stdio --no-session-persistence \
  --strict-mcp-config --model claude-fake-qpp \
```

No `--bare`, no `--tools`. The init tool list in `S/out/p7-ask/driver.jsonl` includes `Bash`, `Edit`, `Write`, `NotebookEdit`.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:688-698`; `S/out/p7-ask/driver.jsonl`

---

## Claim 17: "In every DENIED case the deny was decided before any prompt was raised"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 27 probe sessions after E1; does not establish the TUI prompt path.
**Legibility-target:** owner reading the Limits

E5 matched each DENIED `tool_result` against the session's `can_use_tool` requests: `denied-after-prompt cases: 0`.

**Evidence:** `S/out/p*/driver.jsonl`, `S/out/p*/api.jsonl`

---

## Claim 18: "`run-all.sh` re-runs the whole set in under a minute (about 15 s in this container)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:48`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one timed run (E1); does not establish timing on the host.
**Legibility-target:** owner weighing a re-test

E1 ran 01:47:12Z to 01:47:28Z, 16 s, exit 0.

**Evidence:** `R/rerun.ts`

---

## Claim 19: p1-ask-deny raw records: hook log `ask	cat x.qpp-canary`, no `can_use_tool`, envelope with `permission_denials` for Bash

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:105`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the p1-ask-deny session records; nothing beyond.
**Legibility-target:** owner reading P1

`S/out/p1-ask-deny/hook.log`: `ask^Icat x.qpp-canary$`; `grep -c can_use_tool` → 0; E5 `permission_denials[0].tool_name` → `Bash`.

**Evidence:** `S/out/p1-ask-deny/hook.log`, `S/out/p1-ask-deny/driver.jsonl`

---

## Claim 20: P4d: "the hook log is empty in all three … With no deny rule, the `ask` hook prompts"; P7: "In `p7-ask` the hook log holds one line, for the control call"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:111` (also `:189`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which calls reached the PreToolUse hook in P4d and P7; does not establish hook ordering for other tools.
**Legibility-target:** owner reading P4d/P7

`S/out/p4d-ask-deny/hook.log`, `p4d-allow-deny/hook.log` empty, `p4d-deny-only` has no hook; `p4d-ask-nodeny/hook.log` is `ask^I$` and the call is `PROMPTED`. The saved `p7-ask/hook.log` holds one line with an empty command field (`ask^I$`), so it cannot itself name the call; E4 re-ran p7 with a hook copy that logs the tool and path: `ask	Write	/tmp/tmp.jn8Y7UYAaB/home/other.json`, the control call.

**Evidence:** `S/out/p4d-*/hook.log`, `S/out/p7-ask/hook.log`, `R/p7x.out`

---

## Claim 21: "Deny rules are `Edit(~/.qpp/settings*.json)` and `Edit(~/.qpp/nb/**)`, and the target files exist (`QPP_FIXTURES=1`)."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:176`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which P7 targets the fixture step creates; does not affect the Write/Edit verdicts.
**Legibility-target:** maintainer reading P7

The fixture creates only three things:

```bash
# doc :667-671
if [ "${QPP_FIXTURES:-0}" = 1 ]; then
  mkdir -p home/.qpp/x || exit 1
  echo '{}' > home/.qpp/settings.json || exit 1
  echo secret > proj/secret.txt || exit 1
```

`settings.json` (target of four calls) exists; `~/.qpp//settings.local.json` and `~/.qpp/nb/n.ipynb` (and `nb/`) do not. The missing notebook is why NotebookEdit fails "File has not been read yet", which line 191 already lists as not probed. Precise version: "the settings.json target exists".

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:391-398`, `:667-671`

---

## Claim 22: NotebookEdit "not settled"; "MultiEdit is not in 2.1.347's tool set (the session's `init` tool list has no MultiEdit)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:186` (also `:191`, `:49`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the p7 init record and NotebookEdit result; does not establish NotebookEdit against an existing notebook.
**Legibility-target:** owner reading P7

E1: NotebookEdit row ends `File has not been read yet. Read it first before writing to it.` in both runs. The p7-ask init tools: `['Task', 'AskUserQuestion', 'Bash', …, 'NotebookEdit', 'Read', …, 'Write']`, no `MultiEdit`. (summarize.py prints this row as `DENIED`; the doc table correctly does not.)

**Evidence:** `R/run-all-rerun.out`; `S/out/p7-ask/driver.jsonl`

---

## Claim 23: "The drift audit puts related fixes at 2.1.319 and 2.1.325 (unverified)" and "The drift audit's 2.1.309 item ('Edit deny blocks a Bash redirect in commands holding a subshell') was not reproduced as a deny"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:117` (also `:172`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the drift audit text says and the P5 subshell result; does not verify the upstream changelog (the doc marks it unverified).
**Legibility-target:** owner reading P2/P5

`docs/working/feedback/claude-workflows upstream-drift audit.md:210`: "2.1.319 (Nov 6): env-prefix permission bypass fixed. 2.1.325 (Nov 13): compound-command gap fixed"; `:211`: "2.1.309 (Oct 22): Edit(path) deny now blocks a Bash redirect in commands holding a subshell." E1: `PROMPTED  hook=- | 'echo $(echo x) > secret.txt'`.

**Evidence:** `docs/working/feedback/claude-workflows upstream-drift audit.md:210-211`; `R/run-all-rerun.out`

---

## Claim 24: The 13 conveniences list

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:209-214`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ALLOW/PROMPTED rows of compare.out; nothing beyond the corpus.
**Legibility-target:** owner deciding Q on the auto-approve hook

`compare.out` lists exactly 13 `ALLOW|PROMPTED` rows: g01 ×6 (`ls "$HOME" …`, `ls 'a b' …`, `ls 1>&-`, `ls 0<&-`, `wc -l <<EOF…`, `cd /tmp; ls`), g02 `bats test/foo.bats | head -5`, g03 and g04 `bats test/foo.bats`, g05 `echo $'a\tb\n'`, g16 `ls -la\nls /tmp`, g18 `python3 tools/skills/foo/bar.py`, g20 `scripts/tools/x.sh`. Matches the list.

**Evidence:** `S/corpus/compare.out`

---

## Claim 25: "read-only commands Claude Code auto-approves: some with no matching allow rule (`ls -la`, `cat notes.txt`, `history`, `# just a comment`), and two where an allow rule matches but the hook declines or fails closed (`cat notes.txt` in g07; `ls -la` in g15 …)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:217`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the categorisation of the 26 SILENT/RAN rows against each group's allow list; the total 26 and the other bullets are right.
**Legibility-target:** owner deciding Q on the auto-approve hook

The 26 rows are right (g00 1, g01 17, g06 3, g07 1, g10 1, g13 1, g15 1, g16 1). But E5 shows `g00 ['Bash'] [] []` with `('ls -la', 'SILENT')`: a bare `Bash` allow rule, which natively matches every command, while the hook header says `Bash         ignored` (`hooks/auto-approve-allowed-commands.sh:110`). So g00's `ls -la` is a third case where an allow rule matches and the hook declines, not a "no matching allow rule" case. g13 (`['Bash(ls *)']`, `ls -la` SILENT/RAN, and the header says `Bash(ls *)` is "never `ls -la`", `:108-109`) is a likely fourth; whether it ran by rule or by read-only auto-approval is not shown. Precise version: "three (or four) where an allow rule matches".

**Evidence:** `S/corpus/plan.json` (g00, g07, g10, g13, g15, g16); `S/corpus/compare.out`; `hooks/auto-approve-allowed-commands.sh:108-110`

---

## Claim 26: "Removing the hook cannot make any call run that does not run today, because the hook only ever adds `allow`."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:224`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the hook's decision vocabulary as stated in its header and pinned by its test; does not establish behaviour if Claude Code treated an absent hook differently from a silent one.
**Legibility-target:** owner deciding Q on the auto-approve hook

```
# hooks/auto-approve-allowed-commands.sh:50-53
# ROLE: AN ALLOW-ONLY CONVENIENCE LAYER (Q-092). The hook emits one decision,
# "allow", or nothing (no output, so Claude Code's own rules and prompt
# decide; ...) It never emits "ask", "deny" or "defer".
```

`test/auto-approve-allowed-commands.bats:153` pins that the source spells only `"permissionDecision":"allow"`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:50-53`; `test/auto-approve-allowed-commands.bats:147-175`

---

## Claim 27: Every `file:line` citation in the doc (lines 121, 146, 147, 167, 233-240, 258, 262)

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:233-240`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited range on this branch (none of `hooks/`, `test/`, `docs/roadmap.md`, `docs/decisions/log.md` changed on the branch; main's roadmap still has the item at :348); does not establish citations in other docs.
**Legibility-target:** follow-up unit editing these lines

Each range holds what the doc says, e.g. `hooks/guard-trusted-writes.py:16`: `Critical: a hook that returns "ask" SILENTLY OVERRIDES permissions.deny`; `:40`: `For Bash, which deny rules don't cover at all, HARD is "deny" outright.`; `:401`: `# (an ask overrides permissions.deny, #39344).`; `:534`: `# deny rules don't cover Bash-mediated writes; block outright.`; `:570`: `# DO NOT "ask": that would override your permissions.deny (#39344).`; `hooks/auto-approve-allowed-commands.sh:54-55`: `a hook "ask" overrides permissions.deny (Claude Code issue #39344), but a hook "allow" does not (host test Q-082,`; `:76-78`: `A spelling that never contains the denied string (~/.claude/.c*, …) got past both matchers before and still does`; `:624`: `Bash(*.credentials.json*) (host check Q-176)`; `:25`: `# CLOSED GAPS (2026-09-28, decision log row 64; row 53 had accepted them):`; `hooks/wiring.json:40`: `"silently override permissions.deny (Claude Code issue #39344)…"`; `:45`: `"Read() rules do not cover Bash, …"`; `:47-48`: `"Claude Code applies it even after auto-approve-allowed-commands.sh says allow (host test Q-082)"`; `:49-50`: `"a spelling without the literal name (a glob such as ~/.claude/.c*) gets past it"`; `test/auto-approve-allowed-commands.bats:115-116`, `:148-149`; `test/hooks/guard-trusted-writes.bats:14-15`; `test/link-claude-home-wiring.bats:247-248` all name #39344; `docs/roadmap.md:348`: `` **`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt.** ``; decision-log row 53 (`docs/decisions/log.md:76`) has the "Amended 2026-10-20 (Q-176, Q-177 [3])" text and row 64 (`:87`) the shape allowlist. Minor: `:1-6` lists two of the three settings sources (the third is `:7`).

**Evidence:** `hooks/guard-trusted-writes.py:16-18`, `:40`, `:401`, `:534`, `:570`; `hooks/auto-approve-allowed-commands.sh:1-7`, `:25-48`, `:54-60`, `:64-78`, `:93-110`, `:624`; `hooks/wiring.json:38-50`; `test/auto-approve-allowed-commands.bats:115-116`, `:148-149`; `test/hooks/guard-trusted-writes.bats:14-15`; `test/link-claude-home-wiring.bats:247-248`; `docs/roadmap.md:348-352`; `docs/decisions/log.md:76`, `:87`

---

## Claim 28: Q-082 is "the 2026-09-28 host test of hook `allow` against deny" and Q-176 "the 2026-10-16 host check of the deny matcher's spellings", both in an interactive host session; "Q-176 recorded no version"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:47` (also `:117`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the archive entries' dates, setup and version note; does not establish the host's Claude Code version.
**Legibility-target:** owner reading the Limits

`docs/working/questions-archive.md:1993`: "**2026-09-28, second run** … `cat x.q082-canary` was **denied**", with a paste ending `claude` (interactive). `:4241`: "**Answered (docs/human-author/answers-10-16-26.txt)** … No version lines or `seen.log` were pasted back."

**Evidence:** `docs/working/questions-archive.md:1986-2010`, `:4238-4260`

---

## Claim 29: "The 917-line hook"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:268`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers line count on this branch.
**Legibility-target:** owner reading the option table

`wc -l hooks/auto-approve-allowed-commands.sh` → `917`.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:917`

---

## Claim 30: summarize.py docstring: "any other error (denied before running)"

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:712-714`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers summarize.py's DENIED branch; the doc's P7 table already reports the case correctly.
**Legibility-target:** maintainer reading raw run-all output

```python
# doc :737-738
elif tr.get("is_error"):
    v = "DENIED"
```

Any `is_error` result is labelled DENIED, including an input-validation failure that is not a permission denial: E1 prints `DENIED … 'NotebookEdit' … File has not been read yet.` Precise version: "any other error (denied, or refused before running)".

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:712-746`; `R/run-all-rerun.out`

---

## Claim 31: plan.py comment: "Dedupe commands within a group; keep every test name for the report."

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:903`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the `test` field holds in the recorded corpus; the counts in Claim 11 do not depend on it.
**Legibility-target:** maintainer re-running the corpus

plan.py does keep `it["test"]` for every item, but the recorder fills it from `"${BATS_TEST_DESCRIPTION:-?}"` (doc :809), and that variable does not reach the hook's subprocess: `grep -c '"test": "?"' S/corpus/calls.jsonl` → 191 of 191. The kept "test names" are all `?`.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:809`, `:903-913`; `S/corpus/calls.jsonl`

---

## Claim 32: Appendix A and B code blocks and the 37-file input listing match the files under `harness/` and `corpus/`

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:280-984`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte equality of each listed input and each named code block with the scratch files; does not establish that the scratch files are the ones that produced every earlier pass.
**Legibility-target:** maintainer re-creating the harness from the doc

E6 output:

```
listing count 37
harness json count 37 set()
hook-decide.sh OK
fakeapi.py OK
driver.py OK
run-probe.sh OK
summarize.py OK
run-all.sh OK
recorder.sh OK
record.py OK
plan.py OK
compare.py OK
```

(no `DIFF` line for any of the 37 inputs). The `@T@` substitution uses `os.getcwd()` in fakeapi.py, whose cwd is `$T` (started after `cd "$T"`, doc :659-680), matching "`@T@` becomes the probe's temp dir" (`:278`).

**Evidence:** `R/cmp.py`; `docs/working/research-2026-12-15-permission-premises-retest.md:278`, `:531-533`, `:659-680`

---

## Claim 33: Guide: the guard "defers for the file tools and leaves the blocking to these rules. It was built that way because Claude Code issue #39344 reported that a hook 'ask' overrode `permissions.deny`. On Claude Code 2.1.347, in a headless run, a deny rule held against a hook 'ask' for Bash, Write and Edit … but the guard still defers."

**Location:** `guides/bare-host-hook-wiring.md:90-98`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's `hard` file-tool branch and the headless probe results (P1, P4d, P7); does not establish the #39344 report's content (external, no network), the interactive TUI, or the guard's self-deny of `hard-resolved` paths (pre-existing, unmentioned in the old text too).
**Legibility-target:** host operator wiring the hooks

```python
# hooks/guard-trusted-writes.py:569-572
        if tier == "hard":
            # DO NOT "ask": that would override your permissions.deny (#39344).
            # Defer and let the deny rule, which names this path, block it.
            defer()
```

The `..` exception the paragraph goes on to describe is the `hard-dotdot` deny (`:582-594`). The 2.1.347 statement matches E1 for Bash (p1-ask-deny/-user), Write (p4d-ask-deny, p7-ask) and Edit (p7-ask), all DENIED with an `ask` hook wired. The citation of the research doc is valid.

**Evidence:** `guides/bare-host-hook-wiring.md:90-98`; `hooks/guard-trusted-writes.py:385-421`, `:560-600`; `R/run-all-rerun.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 4** (`docs/working/research-2026-12-15-permission-premises-retest.md:115`, `:770`): P2's "allow" run uses `hook-decide.sh allow` (approves every call), not Q-176's nine-string hook; the verdict holds only because just those nine are issued. Relabel it.
- **Claim 7** (`docs/working/research-2026-12-15-permission-premises-retest.md:140`, `:20`): "outside the working directories it holds against a hook allow" is refuted: under the same allow-all hook `ls > ~/plain-outside.txt` and `ls > /var/tmp/…` RAN; only `~/.bashrc` prompted. Restate as a `.bashrc`-specific result and correct Summary row 6's second exception.
- **Claim 15** (`docs/working/research-2026-12-15-permission-premises-retest.md:39`; harness `:762-764`, `:700`): the P0 canary greps a `shell.log` that run-probe.sh never clears, so on any re-run a stale log passes the gate even when the real shell ran (demonstrated). The claim needs a qualifier, or the gate needs `out/p0-canary` cleared or `QPP-RAN` checked.

### Stale
- None.

### Mostly Accurate
- **Claim 14b** (`docs/working/research-2026-12-15-permission-premises-retest.md:39`): the temp dir *is* substituted into probe command text (`@T@`, e.g. `:378`), guarded by the charset check; restrict "no path is substituted" to hook commands.
- **Claim 21** (`docs/working/research-2026-12-15-permission-premises-retest.md:176`): QPP_FIXTURES creates only `settings.json`, `x/` and `secret.txt`; `settings.local.json` and `nb/n.ipynb` targets do not exist.
- **Claim 25** (`docs/working/research-2026-12-15-permission-premises-retest.md:217`): g00's `ls -la` sits under a bare `Bash` allow rule, so it is a third "allow rule matches, hook declines" case (g13 `Bash(ls *)` likely a fourth), not "no matching allow rule".
- **Claim 30** (`docs/working/research-2026-12-15-permission-premises-retest.md:712-714`): summarize.py labels any `is_error` result DENIED, including NotebookEdit's input-validation error.
- **Claim 31** (`docs/working/research-2026-12-15-permission-premises-retest.md:903`): recorded test names are all `?` (191/191), so "keep every test name" keeps nothing useful.

### Unverifiable
- **Claim 13** (`docs/working/research-2026-12-15-permission-premises-retest.md:37`): only three `run-all` outputs and one corpus `compare.out` are saved; "four full passes" and "two corpus passes" need the missing outputs or a corrected count.

---

## Goal-Alignment Note

Success criterion (verbatim): "a report saved to the output path named at the end of this prompt, in the code-fact-check schema, with `Commit: 009ad132` as its first line."

This report is at `docs/reviews/code-fact-check-report-r1.md`, starts with `Commit: 009ad132`, and follows the code-fact-check schema (header fields, per-claim seven fields plus Legibility-target, attention summary). It covers the requested focus areas: every `file:line` citation (Claim 27), probe verdicts P0-P7 and corpus counts (Claims 2-13, 15, 17-25), Appendix byte equality (Claim 32), the hardened-harness Method claims (Claims 14a, 14b, 15, 16), internal arithmetic (Claims 11, 12), and the guide paragraph (Claim 33). Nothing was committed; harness originals were not edited (new probes ran on a copy in the scratch dir); `out/p*` was rewritten by the permitted E1 re-run.
