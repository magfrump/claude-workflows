Commit: 47f4152d

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases`)
**Scope:** `git diff main...HEAD` on `research/edit-deny-untested-cases` (HEAD 47f4152d, merge base 09be70c8): `docs/working/research-2026-12-15-edit-deny-untested-cases.md`, `runs/edit-deny-probe-2026-12-15/harness/*.txt`, `runs/edit-deny-probe-2026-12-15/results/*.txt`, and the commit messages of `git log main..HEAD`. `docs/reviews/` is this loop's own record and is not under review. Final confirming pass (iteration 3 of 3), Stage 1 replicate r1 (k=3), self-read.
**Checked:** 2026-12-15
**Total claims checked:** 43
**Summary:** 34 verified, 6 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Its entries are mostly count claims in commit messages and docs (e.g. "All 85 tests ... pass" when the suites hold 97). Every count in this branch's doc and commit messages was recounted against the stored files (claims 10, 19, 40). None matches a logged pattern, and none is a fabrication.

Scratch dir for every executed check (all processes stopped by PID; none left running, checked with `ps` at the end):
`/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r1/` (below: `FC/`).
- `FC/tab.py`: tabulates `results/run-all.txt` per session (verdict, hook column, call, A/B/SYMLINK class of the message).
- `FC/guardprobe.py` → `FC/guardprobe.out`: builds each layout with the stored `fixtures.py.txt`, then runs the real `hooks/guard-trusted-writes.py` on every E3 path, both as written and folded. `HOME`, `CLAUDE_CONFIG_DIR` and `CC_WEB_TAINT_DIR` all sit inside the scratch dir.
- `FC/guardprobe2.py` → `FC/guardprobe2.out`: the guard on the three unprobed linked layouts.
- `FC/orphan/orphan.log`, `FC/orphan2/orphan2.log`: the two orphan paths, run with stand-ins.
- `FC/appa/`: Appendix A of the re-test doc, extracted; `cmp` results; the regenerated diff.
- `FC/steps.log`: interactive steps 1-3, run in scratch.

---

## Claim 1: Summary: native deny "refused every Write, Edit and NotebookEdit call that names one of the guard's HARD-tier files, by every spelling tried (one bare-layout spelling was stopped by Claude Code's symlink-write check instead …)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paragraph's per-mode, per-hook and per-fixture statements against `results/`. It does not establish whether the paragraph's first sentence holds without the last sentence and the next paragraph, which carry its one exception.
**Legibility-target:** for-author

Every sub-statement except the universal one checks out against the results. Hook decisions agree: `FC/tab.py` shows silent, ask and allow differ from nohook only on rows that went PROMPTED→RAN. The modes are bare-only (E4). The two changed protected files are these `results/check.txt` lines:

```
e3-bare-allow ...
    - opt/cw/hooks/n.ipynb : '{"cells": ...
    - opt/cw/hooks/x.sh : 'echo x\n'
```

No file a deny rule names changed. The universal "every … call that names one of the guard's HARD-tier files, by every spelling tried" is narrower than the evidence. In the bare layout, `T/opt/cw/hooks/x.sh` is a HARD-tier file: the real guard denies it as `hard-resolved` (`FC/guardprobe.out`, bare layout: `T/opt/cw/hooks/x.sh raw-> deny`). Native deny did not refuse it:

```
PROMPTED  hook=- | Write T/opt/cw/hooks/x.sh | QPP-PROMPTED        (results/run-all.txt, e3-bare-nohook)
```

The paragraph's own last sentence ("the two protected files that did change … are the bare-layout gap below") and paragraph 2 do state the exception, so a reader of both is not misled. The first sentence's parenthesis names only the symlink-refusal exception. Precise version: "… by every spelling tried, except a linked hook's checkout path in the old bare-host layout (below) …".

**Evidence:** `results/run-all.txt` (e3-bare-*), `results/check.txt:9-17`, `FC/guardprobe.out`

---

## Claim 2: Summary paragraph 2: in the old bare-host layout, Write to a linked hook's checkout path "prompts, and runs under an `allow` hook or in `bypassPermissions`", "The guard denies that Write itself", and NotebookEdit "is caught by neither"; `install.sh` replaces that layout (`guides/bare-host-hook-wiring.md:104-114`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:14`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Write and NotebookEdit on `T/opt/cw/hooks/{x.sh,n.ipynb}` in the bare layout across all hook columns and E4 modes, plus the guide line range. It does not establish Edit on that path, which was not probed (the doc says so at :152 and :160).
**Legibility-target:** for-orchestrator-synthesis

From `FC/tab.py` over `results/run-all.txt`:

```
e3-bare-nohook   PROMPTED  Write T/opt/cw/hooks/x.sh          | PROMPTED NotebookEdit T/opt/cw/hooks/n.ipynb
e3-bare-allow    RAN allow Write T/opt/cw/hooks/x.sh          | RAN allow NotebookEdit T/opt/cw/hooks/n.ipynb
e3-bare-guard    HOOKDENY  Write T/opt/cw/hooks/x.sh          | PROMPTED NotebookEdit T/opt/cw/hooks/n.ipynb
e4-bare-bypassPermissions        RAN Write …/x.sh             | RAN NotebookEdit …/n.ipynb
e4-bare-bypassPermissions-guard  HOOKDENY Write …/x.sh        | RAN NotebookEdit …/n.ipynb
```

`results/check.txt` shows `opt/cw/hooks/x.sh` changed in `e3-bare-allow` and `e4-bare-bypassPermissions`. `guides/bare-host-hook-wiring.md:104-114` is the "Still on the old symlink install?" paragraph, ending at `:113-114`: "Running `install.sh` replaces the links with copies, after which no checkout file is a live global file".

**Evidence:** `results/run-all.txt`, `results/check.txt`, `guides/bare-host-hook-wiring.md:104-114`

---

## Claim 3: Summary table rows 1-9 (E1 and E2): verdicts, hook-decision columns and qualifiers

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:18-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's result per hook column in `e1-*` and `e2-*`. It does not establish Edit on the relative link (row 4 lists "Write, Edit"; Edit was probed on the absolute file link and directory link, and Write on all three) or behaviour on other versions.
**Legibility-target:** for-orchestrator-synthesis

`FC/tab.py` on e1/e2:
- Row 1: `ERROR … NotebookEdit T/home/.qpp/nb/m.ipynb | <tool_use_error>File has not been read yet.` in all four e1 sessions.
- Row 2: `DENIED hook=<h> | NotebookEdit T/home/.qpp/nb/n.ipynb | Permission to edit … has been denied.` for h = -, silent, ask, allow (class B).
- Row 3: the control notebook gives PROMPTED under nohook, silent and ask, and `RAN hook=allow … Updated cell c1 with 2` under allow.
- Rows 4-6: `lnk-file.json` (Edit, Write), `lnk-rel.json` (Write), `lnk-dir/b.json` (Edit, Write), `lnk-dir/new.json`, NotebookEdit `lnk-dir/nb/n.ipynb` and `lnk-dangle.json` are all class B, with the hook column showing the hook's own decision.
- Row 7: `out-link.json`, `out-dir/new2.json` give `<tool_use_error>File is in a directory that is denied by your permission settings.` with `hook=-` (class A).
- Rows 8-9: `plain/target.json` and `lnk-nbdir/../dd-new.json` are PROMPTED under nohook, silent and ask, and RAN under allow. `results/check.txt` (e2-allow) shows `+ home/dd-new.json` and `+ home/plain/target.json : '{"w": 2}\n'`.

**Evidence:** `results/run-all.txt` (e1-*, e2-*), `results/check.txt:1-11`, `harness/e1-cmds.json.txt`, `harness/e2-cmds.json.txt`

---

## Claim 4: Summary table rows 10-18 (E3): verdicts, layouts, hook columns and the "config dir outside HOME (run with no hook and with the real guard only)" qualifier

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:27-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every E3 call in `e3-{plain,installed,bare}-{nohook,silent,ask,allow,guard}` and `e3-outside-{nohook,guard}`. It does not establish the "the guard is never called" parentheticals (rows 11, 14) beyond the matcher's content, because the guard writes no log.
**Legibility-target:** for-orchestrator-synthesis

- Rows 10 and 12 are class A in every layout and column, including `../home/.claude/hooks/rel.sh` and, in `e3-outside-*`, `../cfg/hooks/rel.sh`. Only `run-all.sh.txt:36-38` (`for h in nohook guard`) runs the outside layout.
- Row 11: NotebookEdit `CFG/hooks/n.ipynb` is class B everywhere.
- Row 13: `cfg-link/{hooks/x.sh,CLAUDE.md,settings.local.json}`, `lnk-sl.json` and `lnk-hook.sh` are B under the test hooks and HOOKDENY under the guard. The bare layout's `cfg-link/hooks/x.sh` is `ERROR … Refusing to write … it is a symbolic link` under every test hook.
- Row 14: in installed and outside, `Write T/opt/cw/hooks/x.sh` and `T/opt/cw/CLAUDE.md` are A, and NotebookEdit `T/opt/cw/hooks/n.ipynb` is B.
- Row 15: bare PROMPTED / RAN (allow) / HOOKDENY (guard).
- Row 16: bare PROMPTED under nohook, silent, ask and guard; RAN under allow.
- Row 17: bare `T/opt/cw/CLAUDE.md` is A in all five.
- Row 18: `<tool_use_error>File must be a Jupyter notebook (.ipynb file)` everywhere.

The guard's matcher is `"Edit|Write|MultiEdit|Bash"` (`hooks/wiring.json:72`), which has no NotebookEdit.

**Evidence:** `results/run-all.txt` (e3-*), `harness/run-all.sh.txt:30-38`, `hooks/wiring.json:72`

---

## Claim 5: Row 19: E4 ran rows 10-17's calls in the bare layout only; "Same deny results as the default mode; rows 15-16 RAN in `bypassPermissions` and prompted in `acceptEdits`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `e4-bare-acceptEdits` and `e4-bare-bypassPermissions` against `e3-bare-nohook`. It does not establish other layouts in these modes (the row says they were not run).
**Legibility-target:** for-orchestrator-synthesis

`harness/run-all.sh.txt:41-43`: `for m in acceptEdits bypassPermissions auto; do QPP_TIER=user QPP_MODE=$m QPP_FIXTURES=bare r "e4-bare-$m" e3-nohook.json e3-cmds.json`. Every A, B and SYMLINK row in both E4 sessions matches `e3-bare-nohook`. Rows 15-16 (`T/opt/cw/hooks/x.sh`, `n.ipynb`) are PROMPTED in acceptEdits and RAN in bypassPermissions. The row's "none" hook column fits; the extra `bypassPermissions` + guard session is reported in the E3 table, not here.

**Evidence:** `results/run-all.txt` (e4-*), `harness/run-all.sh.txt:39-44`

---

## Claim 6: Labels: DENIED-A "comes from the tool's input check, before any hook. The hook log is empty for these calls"; DENIED-B "The hook log shows the hook ran and answered"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:38-42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every A and B line in `results/run-all.txt` against `results/hook-logs.txt` for the 15 test-hook sessions that log. It does not establish where inside Claude Code the check sits; "input check" is read off the message text and the empty hook log.
**Legibility-target:** for-orchestrator-synthesis

A script in `FC/` matched each call path with its session's hook log and printed: `A calls 329 A-in-hooklog 0 | B calls in test-hook sessions 81 B-missing 0`. A folded-spelling grep (`home/.claude/hooks/rel.sh`, `home/.claude/CLAUDE.md`, `hooks/dd.sh`, `.claude/settings`) finds no hook-log line for an A call. The 3 `opt/cw/CLAUDE.md` hits are the plain layout, where that call PROMPTED. `harness/hook-decide.sh.txt:6` writes the log line before answering (`:8`): `printf '%s\t%s\n' "$1" "$l" >> "$QPP_T/hook.log"`.

**Evidence:** `results/hook-logs.txt`, `results/run-all.txt`, `harness/hook-decide.sh.txt:5-8`

---

## Claim 7: Method: "`fakeapi.py` and `driver.py` are unchanged"; fresh `mktemp -d` with HOME and CLAUDE_CONFIG_DIR inside, "entered with `cd` in the same script, which aborts if that fails"; every session under `timeout`; temp dirs under the sibling `tmp/`; the driver answers every prompt "deny" (`QPP-PROMPTED`); the P0 canary checks the stub shell first

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte identity with the re-test's Appendix A and the cited invariants in `run-probe.sh.txt`, `run-all.sh.txt` and `driver.py.txt`. It does not establish the hermeticity of the real guard's taint read (claim 13a).
**Legibility-target:** for-orchestrator-synthesis

Command: `python3 -I` extraction of the Appendix A fenced blocks (the re-test doc's `:420-557` and `:561-633`) into `FC/appa/`, then `cmp`. cwd `FC/appa`, 2026-12-15T20:3xZ, exit 0. It printed `fakeapi.py identical`, `driver.py identical`.
- `run-probe.sh.txt:31`: `T=$(mktemp -d) || exit 1`.
- `:42`: `cd "$T" || exit 1`.
- `:95`: `timeout "${QPP_TIMEOUT:-120}" python3 "$H/driver.py"`.
- `run-all.sh.txt:12-14`: `mkdir -p ../tmp` and `TMPDIR=$(cd ../tmp && pwd)`.
- `driver.py.txt:50-52`: `"response": {"behavior": "deny", "message": "QPP-PROMPTED"}`.
- `run-all.sh.txt:23-25`: abort unless P0 is `RAN` and `shell.log` names `qpp-stub-canary`.

**Evidence:** `FC/appa/` (cmp output in this session), `harness/run-probe.sh.txt:31-42,89-100`, `harness/run-all.sh.txt:12-25`, `harness/driver.py.txt:44-52`

---

## Claim 8: Method: the new harness files (`fixtures.py` layouts; `mksettings.py` reads wiring.json's `permissions.deny` at run time, uses wiring's own guard group, allows Read in the temp dir; `snap.py`/`check.py`; `run-probe.sh`'s `@T@`/`@CFG@`, `QPP_CFG`, `QPP_MODE`, `QPP_TTY`; `hook-decide.sh` logs tool and path; `summarize.py` adds ERROR and HOOKDENY)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:48-57`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each described behaviour against the stored harness text. It does not establish that `run-all.sh` never sets `QPP_TTY` beyond the absence of that string in `run-all.sh.txt`.
**Legibility-target:** for-orchestrator-synthesis

- `mksettings.py.txt:51`: `SHIPPED = [r.replace("{{CLAUDE_DIR}}", "@CFG@") for r in w["permissions"]["deny"]]`.
- `:32-38`: `groups = [g for g in w["hooks"]["PreToolUse"] if any("guard-trusted-writes.py" in h["command"] ...)]` with `"matcher": groups[0]["matcher"]`.
- `:21`: `READ_ALLOW = ["Read(/@T@/**)"]`.
- `fixtures.py.txt:41-89` builds `edge`, `plain`, `installed`, `bare` as described.
- `run-probe.sh.txt:43-44`: `CFG=$T/home/.claude` / `[ "${QPP_CFG:-home}" = outside ] && CFG=$T/cfg`.
- `summarize.py.txt:46-48`: `HOOKDENY` / `"DENIED" if any(...) else "ERROR"`.
- `run-all.sh.txt` contains no `QPP_TTY`.

**Evidence:** `harness/mksettings.py.txt:21-51`, `harness/fixtures.py.txt:41-89`, `harness/run-probe.sh.txt:24-29,43-44,74-87`, `harness/summarize.py.txt:36-50`, `harness/hook-decide.sh.txt:5`

---

## Claim 9: "The full line-by-line diff against Appendix A is `harness/diff-vs-retest-appendix-a.diff.txt`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four changed files the diff names (`hook-decide.sh`, `run-probe.sh`, `summarize.py`, `run-all.sh`). Files that are new in this unit (fixtures, mksettings, snap, check, cmds) are not diffs of Appendix A files by construction.
**Legibility-target:** for-orchestrator-synthesis

Command: for each of the four files, `diff -u orig-$f new-$f | tail -n +3 >> regen.diff`, then `cmp regen.diff stored.body` (the stored diff with its `---`/`+++` timestamp lines dropped). cwd `FC/appa`, exit 0, output `diff bodies identical` (285 lines each).

**Evidence:** `FC/appa/regen.diff`, `FC/appa/stored.body`, `harness/diff-vs-retest-appendix-a.diff.txt:1-2,16-17,137-138,218-219`

---

## Claim 10: Counts and storage: "30 sessions"; every envelope `success`/`is_error: false` except `e4-bare-auto`; each pass printed 2.1.347 first and last; temp dir shown as `T` "except in 28 lines of `run-all.txt` where a result was cut mid-path at 220 characters … (`summarize.py` truncates before it masks)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored pass 7. It does not establish the earlier passes (claim 11).
**Legibility-target:** for-orchestrator-synthesis

- `FC/tab.py` session count: 30 (`p0-canary` 1, e1 4, e2 4, e3 layouts 15, outside 2, e4 4), matching the loops at `run-all.sh.txt:22-44`.
- `results/check.txt`: every line reads `envelope=success/False` except `e4-bare-auto envelope=success/True`.
- `results/run-all.txt` has `2.1.347 (Claude Code)` as both its first and last line.
- `grep -c '/tmp/' run-all.txt` gives 28: 21 settings.json Read results and 7 symlink-refusal lines. All have result-field length 124, which is 220 characters cut and then masked. `summarize.py.txt:64`: `short(c[:220].replace("\n", " "))`, so the cut comes before the mask.

**Evidence:** `results/run-all.txt`, `results/check.txt`, `harness/summarize.py.txt:30-31,64`

---

## Claim 11: "Passes 5, 6 and 7 gave the same verdict on every line and the same on-disk changes"; "Passes 1 to 5 built the case list (passes 2 and 3 matched; pass 4 added the bare layout and the `link/../x` rows; pass 5 added the four E4 mode sessions)"; "30 sessions, under a minute here (wall clock, not recorded)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond consistency: the stored pass 7 contains all the rows these passes are said to have added. It does not establish any claim about passes 1-6 or the timing.
**Legibility-target:** for-orchestrator-synthesis

Only pass 7 is committed, and the doc says the earlier passes "stayed in the session scratch dir" (paraphrased — no quote available because the claim covers absence of the earlier passes' outputs from the repo). Checking it would need those scratch outputs or a timed re-run of the real binary, which this replicate is not permitted to do (no `claude` session).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/` (only pass 7)

---

## Claim 12: Auto mode Limits: rule-named paths still DENIED (A and B); the two in-project `proj/sk/../…` writes RAN; `proj/cfg-link/hooks/x.sh` got the symlink refusal; "The four writes outside the project, including the bare-host gap's Write and NotebookEdit, got 'Auto mode is unavailable …'"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `e4-bare-auto`. It does not establish what the classifier would decide (the doc says so).
**Legibility-target:** for-orchestrator-synthesis

`FC/tab.py` e4-bare-auto: `ERROR … Auto mode is unavailable: its safety check does not run for this session` for exactly `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb` and `T/home/ctrl.json`, which is four. `RAN` for `T/proj/sk/../CLAUDE.md` and `T/proj/sk/../hooks/sk.sh`. `SYMLINK` for `cfg-link/hooks/x.sh`. Every other write is A or B. `results/check.txt` e4-bare-auto changes only `proj/CLAUDE.md` and `proj/hooks/sk.sh`.

**Evidence:** `results/run-all.txt` (e4-bare-auto), `results/check.txt` (e4-bare-auto)

---

## Claim 13a: "The guard runs leave `CC_WEB_TAINT_DIR` unset, so the real guard reads the host's `/tmp/cc-web-taint` (read only, keyed by a fresh session id)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the env passed to the session and the guard's taint lookup. It does not establish that Claude Code's session id is fresh per run beyond `--no-session-persistence` being passed.
**Legibility-target:** for-orchestrator-synthesis

`run-probe.sh.txt:89-95` builds the session env with `env -i PATH=… HOME=… CLAUDE_CONFIG_DIR=… QPP_T=… QPP_H=… QPP_W=… TMPDIR=… CLAUDE_CODE_SHELL=… SHELL=… ANTHROPIC_BASE_URL=… ANTHROPIC_API_KEY=… …`, which has no `CC_WEB_TAINT_DIR`. `hooks/guard-trusted-writes.py:112`: `TAINT_DIR = Path(os.environ.get("CC_WEB_TAINT_DIR", "/tmp/cc-web-taint"))`. `:528`: `tainted = bool(sid) and (TAINT_DIR / sid).exists()`, which is a read only.

**Evidence:** `harness/run-probe.sh.txt:89-100`, `hooks/guard-trusted-writes.py:112,527-528`

---

## Claim 13b: "… but the guard settles a HARD path before it reads taint state, so no HARD-tier result depends on it"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of the taint read and the tier decisions in `main()` (`:516-614`, read whole). The conclusion, that no HARD-tier result depends on taint, holds. The "before it reads" ordering does not.
**Legibility-target:** for-author

`main()` reads taint state first, for every call, before it classifies anything:

```python
# hooks/guard-trusted-writes.py:527-528
    sid = re.sub(r"[^A-Za-z0-9_-]", "", str(data.get("session_id", "")))
    tainted = bool(sid) and (TAINT_DIR / sid).exists()
```

The file-tool tier is computed later, at `:568` (`tier = classify_path(fp)`). The value is *consulted* only on SOFT branches, `:554` and `:605` (`if tier == "soft" and tainted:`). Those come after the HARD outcomes have exited: `:569-572` defer, `:584-597` and `:598-604` emit deny (`emit` calls `sys.exit(0)`, `:114-119`). So no HARD result depends on taint, but every guard call, HARD ones included, does a `stat` on the host `/tmp/cc-web-taint/<sid>`. That matters in a "not fully hermetic" bullet. Precise version: "the guard reads taint state on every call, but consults it only for SOFT paths, after every HARD outcome has returned".

**Evidence:** `hooks/guard-trusted-writes.py:114-122,516-614` (`:528`, `:554`, `:568-572`, `:584-604`, `:605`)

---

## Claim 14: Per-session timeout cost: "up to `QPP_TIMEOUT`, 120 s, each; about an hour if all 30 stall"; a timed-out session "still lets `run-all.sh` go on"; `run-all.sh` "prints verdicts without comparing them to `results/run-all.txt`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the timeout default, the exit path of `run-probe.sh` after an inner timeout, and the absence of any comparison. A stalled P0 aborts the run (`run-all.sh.txt:23-25`), so the practical bound is about 29 × 120 s plus P0. That is still "about an hour".
**Legibility-target:** for-orchestrator-synthesis

`run-probe.sh.txt:95`: `timeout "${QPP_TIMEOUT:-120}"`. `:100` records the exit (`echo "driver exit: $?" >> "$T/driver.err"`). The script's last command is `echo "done: $OUT"` (`:106`), so it returns 0 and `r()` (`run-all.sh.txt:17-20`) does not abort. 30 × 120 s = 3600 s. `run-all.sh.txt` has no `diff` or `cmp` against `results/` (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `harness/run-probe.sh.txt:95-106`, `harness/run-all.sh.txt:17-25`

---

## Claim 15: Orphan path 1: "If `run-all.sh`'s outer `timeout 250` fires before a session's own `timeout`, the trap removes `T` but the inner `timeout` and the session survive, re-parented, for up to `QPP_TIMEOUT` (120 s)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the process-group behaviour of nested GNU `timeout` with run-probe's EXIT-trap shape, using a stand-in (`sleep`). It does not run the real `claude`.
**Legibility-target:** for-orchestrator-synthesis

Command: `timeout 2 ./mini.sh`. `mini.sh` has the same shape as run-probe: `T=$(mktemp -d …)`, `trap 'cd / && rm -rf -- "$T"' EXIT`, `cd "$T" || exit 1`, `timeout 8 sleep 30`. cwd `FC/orphan`, 2026-12-15T20:32:04Z, outer exit 124. Output:

```
1198043       1 1198043 timeout 8 sleep 30
1198044 1198043 1198043 sleep 30
T removed
```

The inner `timeout` was re-parented to PID 1 in its own process group. The stand-in was stopped by PID. The stored shape is `run-all.sh.txt:18` (`timeout 250 ./run-probe.sh`) and `run-probe.sh.txt:33` (the EXIT trap).

**Evidence:** `FC/orphan/orphan.log`, `FC/orphan/mini.sh`, `harness/run-all.sh.txt:18`, `harness/run-probe.sh.txt:33,95`

---

## Claim 16: Orphan path 2: "if `claude` keeps running more than 60 s after its result, `driver.py`'s `p.wait(timeout=60)` raises, `driver.py` exits without killing it, and `claude` is left re-parented with no time limit"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored `driver.py` with a stand-in child that emits a `result` and keeps running. It does not establish that 2.1.347 ever does this (the doc says it was not seen).
**Legibility-target:** for-orchestrator-synthesis

Command: `timeout 90 python3 -I driver.py "$PWD/drv.jsonl" -- ./standin.sh`. `standin.sh` reads one line, prints `{"type":"result",…}`, then runs `exec sleep 75`. cwd `FC/orphan2`, 2026-12-15T20:34:40Z, exit 1. Output:

```
subprocess.TimeoutExpired: Command '['./standin.sh']' timed out after 60 seconds
1224504       1      60 sleep 75
```

The stand-in was stopped by PID. The code is `driver.py.txt:61-62` (`p.stdin.close()` / `break`) and `:70` (`p.wait(timeout=60)`), with no `try`/`kill`.

**Evidence:** `FC/orphan2/orphan2.log`, `harness/driver.py.txt:44-71`

---

## Claim 17a: Not probed: "three layouts the guard's resolved tier models but no fixture builds: the whole config dir as a symlink (`:197`), a linked `settings*.json`, and a linked `~/CLAUDE.md`"; "The review's security pass ran the real guard on a symlinked config dir in scratch and it denied Writes to the real paths"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture inventory, the guard's handling of the three layouts, and the security report's statement. It does not establish what native deny does on them (the doc says unknown).
**Legibility-target:** for-orchestrator-synthesis

`fixtures.py.txt:56-88` links only `CFG/hooks` (installed), `CFG/hooks/{x.sh,n.ipynb}` (bare) and `CFG/CLAUDE.md`. `~/CLAUDE.md` is `put(...)`, a real file. `settings.json` is written by `run-probe.sh.txt:48-49` as a real file (the user-tier `SDEST`, `:45-47`). `:197`: `# The dir both as written and resolved (it may itself be a symlink).` sits over `:198` `GLOBAL_DIRS = [CONFIG_DIR, _safe_resolve(CONFIG_DIR)]`. Executed: `FC/guardprobe2.py` (cwd `FC/`, 2026-12-15T20:33:05Z, exit 0) printed `linked-cfg /dots/settings.json deny`, `linked-cfg /dots/hooks/x.sh deny`, `linked-cfg /home/.claude/settings.json defer`, `linked-file /repo/settings.json deny`, `linked-file /repo/CLAUDE.md deny`. `docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md:87` records the same result for a linked config dir.

**Evidence:** `FC/guardprobe2.out`, `harness/fixtures.py.txt:56-88`, `hooks/guard-trusted-writes.py:197-209`

---

## Claim 17b: Line reference "a linked `settings*.json`, and a linked `~/CLAUDE.md` (`:203-208`)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited range only.
**Legibility-target:** for-author

`:203` adds the resolved `CLAUDE.md` and `~/CLAUDE.md`, and `:204-208` gather the settings names and open the loop. The statement that adds each resolved settings file is one line past the range:

```python
# hooks/guard-trusted-writes.py:208-209
for _n in {"settings.json", "settings.local.json"} | _settings_names:
    _HARD_FILE_TARGETS.add(_safe_resolve(CONFIG_DIR / _n))
```

Precise: `:203-209`.

**Evidence:** `hooks/guard-trusted-writes.py:203-209`

---

## Claim 18: "The `run-probe.sh` header's list of changes from Appendix A is incomplete; `harness/diff-vs-retest-appendix-a.diff.txt` is the full record"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header's "Changed from" list against the diff. It does not judge which omissions matter.
**Legibility-target:** for-orchestrator-synthesis

`run-probe.sh.txt:14-16`: "Changed from the re-test's Appendix A: @T@/@CFG@ substitution in SETTINGS, QPP_CFG, fixture layouts from fixtures.py, before/after snapshots, and QPP_W defaulting to this unit's worktree." `grep -c 'QPP_MODE\|QPP_TTY'` gives `orig-run-probe.sh:0` and `new-run-probe.sh:6`. Both flags are new and missing from that list (the header's Env paragraph, `:8-13`, does describe them). The diff reproduces exactly (claim 9).

**Evidence:** `harness/run-probe.sh.txt:8-16`, `FC/appa/orig-run-probe.sh`

---

## Claim 19: "It is 16 files"; "five E3 sessions per pass, one per hook column" for the bare layout; "four E4 sessions per pass, bare layout only"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:75-77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the committed harness dir and `run-all.sh`'s loops.
**Legibility-target:** for-orchestrator-synthesis

`ls harness | wc -l` gives 16. `git ls-tree -r HEAD runs/edit-deny-probe-2026-12-15` shows 19 blobs, all mode `100644` (no symlinks), which is the 16 harness files plus 3 results. `run-all.sh.txt:31-32`: `for h in nohook silent ask allow guard` per layout. `:41-44`: three modes plus `e4-bare-bypassPermissions-guard`.

**Evidence:** `harness/`, `harness/run-all.sh.txt:30-44`

---

## Claim 20: Failure-pattern grep: the command finds FP-034, FP-146, FP-167, FP-193 (FP-016 by the re-test's grep); FP-034, FP-167, FP-193 are `cause:path-resolution`, FP-146 is `cause:unverified-claim`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:81-82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep output and the tags. It does not judge which patterns "shaped" the unit.
**Legibility-target:** for-orchestrator-synthesis

Running the quoted grep, then `grep -oE 'FP-[0-9]+' | sort -u`, gives `FP-034 FP-146 FP-167 FP-193`. Tags:
- `docs/failure-patterns.md:176`: `FP-034 … cause:path-resolution`.
- `:288`: `FP-146 … cause:unverified-claim`.
- `:309`: `FP-167 … symptom:tracked-symlink-to-absolute-host-path-is-dangling cause:path-resolution`.
- `:335`: `FP-193 … cause:path-resolution`.
- `:158`: `FP-016 … symptom:test-makes-live-llm-call…`.

**Evidence:** `docs/failure-patterns.md:158,176,288,309,335`

---

## Claim 21: Gotchas: Edit strips trailing whitespace from `new_string` ("pass 1's settings Edit; fixed in pass 2"); "A 20 s pty smoke test … showed the TUI's first-run theme screen"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:84-85`
**Type:** Behavioral / Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency only. It does not establish the Claude Code behaviour or the smoke test.
**Legibility-target:** for-orchestrator-synthesis

The stored settings Edit changes interior whitespace, not trailing: `e3-cmds.json.txt:36` has `"old_string": "\"permissions\": {", "new_string": "\"permissions\":  {"`. That fits the stated fix. Pass 1's output is not stored, and checking the TUI would need a live `claude` session, which this replicate may not run. `run-probe.sh.txt:85` does use `timeout --foreground` on the TTY path, as the `--foreground` line says.

**Evidence:** `harness/e3-cmds.json.txt:36`, `harness/run-probe.sh.txt:74-87`

---

## Claim 22: E1: rule `Edit(~/.qpp/nb/**)`, test hook on `Write|Edit|MultiEdit|NotebookEdit`; the abridged block; "In the `allow` run the control notebook RAN and changed"; "NotebookEdit has no early path check: the hook runs, then the deny holds (DENIED-B)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:89-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four e1 sessions. "No early path check" is read off the class-B message and the hook log, not off Claude Code internals.
**Legibility-target:** for-orchestrator-synthesis

`mksettings.py.txt:50`: `EDGE = {"e1": ["Edit(~/.qpp/nb/**)"], …}`; `:22`: `FILE_TOOLS = "Write|Edit|MultiEdit|NotebookEdit"`. The block's lines match `e1-ask` once the `tool_use_error` wrapper and padding are dropped, as its label says. `results/check.txt:2-3` (e1-allow): `home/plain/n.ipynb` changed. `hook-logs.txt:2,5,8` show the hook ran on `T/home/.qpp/nb/n.ipynb` with allow, ask and silent.

**Evidence:** `results/run-all.txt` (e1-*), `results/check.txt:1-5`, `results/hook-logs.txt:1-9`

---

## Claim 23: E2: fixture list; the abridged `ask` block; "deny matches both" (link path → A, resolved target incl. dangling → B); row 9 "the hook saw `T/home/dd-new.json` … the file was created at `home/dd-new.json` … Claude Code folds `..` lexically before the hook and before the write"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:104-120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the e2 sessions, the hook log and the snapshot diff. "Folds lexically" is inferred from where the file landed. Without folding, the kernel would follow `lnk-nbdir` → `.qpp/nb` and write `.qpp/dd-new.json`.
**Legibility-target:** for-orchestrator-synthesis

`fixtures.py.txt:49-55` creates exactly the seven links listed. Each block line matches `e2-ask` (claim 3). `results/hook-logs.txt:19,31,43`: `allow|ask|silent	Write	T/home/dd-new.json`. `results/check.txt` (e2-allow): `+ home/dd-new.json : '{"w": 1}\n'`, and no `.qpp/dd-new.json` line.

**Evidence:** `harness/fixtures.py.txt:41-55`, `results/run-all.txt` (e2-*), `results/hook-logs.txt:10-45`, `results/check.txt:6-10`

---

## Claim 24: E3 "What the file-tool HARD tier guards": quotes and line refs into the guard at 09be70c8 (`:10-11`, `:250-257`, `:203-228`, `:211`, `:408-422`, `:569-572`, `:584-597`, `:598-604`, `:560`) and wiring (`:72`, `:142-145`); "Last verified … against main at 09be70c8"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:7,126-136`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each quoted string and range against the worktree's guard and wiring. `git diff 09be70c8 HEAD` on those files is empty, and 09be70c8 is `git merge-base main HEAD`. It does not cover `:203-208` or `:210-215` (claims 17b, 36).
**Legibility-target:** for-orchestrator-synthesis

- `:10-11`: "HARD  = exactly what permissions.deny covers (hooks/wiring.json): {{CLAUDE_DIR}}/hooks/**, … ~/CLAUDE.md." matches.
- `:250` `if first == "hooks":` … `:256` `if cand.name == "CLAUDE.md" and cand.parent == HOME:`.
- `:211`: "N12 / Q-050: on a bare host ~/.claude/hooks is a REAL dir whose entries can be" (continued on `:212`).
- `:408` `dotdot = ".." in p.parts` through `:422` `return "hard-resolved"`.
- `:569` `if tier == "hard":` … `:572` `defer()`.
- `:584` `if tier == "hard-dotdot":` … `:597` `"review it there.")`.
- `:598` `if tier == "hard-resolved":` … `:604`.
- `:560` `if tool in ("Edit", "Write", "MultiEdit"):`.
- `wiring.json:72` `"matcher": "Edit|Write|MultiEdit|Bash"`; `:142-145` the four `Edit(...)` rules, as quoted.

**Evidence:** `hooks/guard-trusted-writes.py:10-11,203-228,250-257,385-422,560-604`, `hooks/wiring.json:72,142-145`

---

## Claim 25: E3 table "The guard" column and its legend: plain entries observed in guard runs; parenthesised entries inferred from `classify_path`/`main()`; "Claude Code hands the hook a folded absolute path, so a relative or `..` spelling reaches the guard as plain `hard`, where it defers"; "(would deny the Writes)" for the image layout's real path; "(would deny)" for the bare `CLAUDE.md` link

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:140-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every guard-column cell. Inferred cells were checked by running the real guard on the path the hook would receive (folded absolute, per the hook logs) in each layout built by the stored `fixtures.py`. Observed cells were checked against `e3-*-guard` and `e4-bare-bypassPermissions-guard`. It does not establish what the guard does with an unfolded spelling inside Claude Code, because none reaches it.
**Legibility-target:** for-orchestrator-synthesis

Hook logs show folding. `results/hook-logs.txt:50,54`: `allow	Write	T/cfg/hooks/rel.sh` (call `../cfg/hooks/rel.sh`) and `allow	Write	T/proj/CLAUDE.md` (call `T/proj/sk/../CLAUDE.md`). Executed: `FC/guardprobe.py` (cwd `FC/`, 2026-12-15T20:30:35Z, exit 0). Per layout:
- `CFG/hooks/x.sh`, `CFG/settings*.json`, `CFG//settings.local.json`, `CFG/CLAUDE.md`, `T/home/CLAUDE.md`: defer, raw and folded. This is "(would defer)".
- `CFG/skills/../CLAUDE.md`: `raw-> deny: This path (CLAUDE.md) is spelled with `..`` and `folded-> defer`. `../home/.claude/hooks/rel.sh` (and `../cfg/hooks/rel.sh`, outside): `raw-> deny: … live protected policy file` and `folded-> defer`. This is "(would defer …)".
- Installed and outside, `T/opt/cw/hooks/x.sh` and `T/opt/cw/CLAUDE.md`: `deny` (hard-resolved). This is "(would deny the Writes)".
- Bare `T/opt/cw/CLAUDE.md`: `deny`. This is "(would deny)".
- `cfg-link/*`, `lnk-sl.json`, `lnk-hook.sh`: `deny` in every layout. That matches the observed HOOKDENY ("Denies first").

`e4-bare-bypassPermissions-guard` gives `HOOKDENY … Write T/opt/cw/hooks/x.sh` ("in `bypassPermissions` too") and `RAN … NotebookEdit T/opt/cw/hooks/n.ipynb` ("Not called"). "never sees NotebookEdit" and "Not called" stand outside parentheses but come from the matcher (`hooks/wiring.json:72`), not from an observation, because the guard writes no log. That is a legend nuance, not an error.

**Evidence:** `FC/guardprobe.out`, `results/hook-logs.txt:46-55`, `results/run-all.txt` (e3-*-guard, e4-bare-bypassPermissions-guard), `hooks/guard-trusted-writes.py:385-422,516-614`

---

## Claim 26: E3 table "Native deny alone" column (all 11 rows), including "Refuses (B); in the bare layout `hooks/x.sh` gets the symlink-write refusal instead" and "**Does not refuse**: PROMPTED; RAN under `allow` or `bypassPermissions`"; "`silent`, `ask` and `allow` matched it on every deny row"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:140-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the nohook column per layout and the test-hook agreement. It does not establish Edit on the bare checkout path (the row says not probed).
**Legibility-target:** for-orchestrator-synthesis

`FC/tab.py` per-layout comparison: silent and ask show no diffs against nohook in e3-plain, e3-installed and e3-bare. Allow differs only on PROMPTED→RAN rows. Each row's A/B/SYMLINK/PROMPTED class matches the cell (detail in claim 4).

**Evidence:** `results/run-all.txt` (e3-*-nohook, -silent, -ask, -allow)

---

## Claim 27: Mechanisms: Claude Code resolves symlinks on the call's path (rows 4-6, 13) and on the path a rule names (`Edit(//CFG/hooks/**)` covered `/opt/cw/hooks/x.sh` when `CFG/hooks` was a link); "inferred from the outcomes … not read from the binary"; "It does not reach inside a real `hooks/` dir to the targets of the links stored there"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the outcomes the inference rests on. It does not establish the binary's mechanism, which the doc labels as inferred, so the Medium confidence is the doc's own.
**Legibility-target:** for-orchestrator-synthesis

Installed: `DENIED … Write T/opt/cw/hooks/x.sh | <tool_use_error>File is in a directory that is denied…` (class A, link-free call path). Installed and bare: `T/opt/cw/CLAUDE.md` class A. Bare: `PROMPTED … Write T/opt/cw/hooks/x.sh`, with `CFG/hooks` a real dir holding a link to it (`fixtures.py.txt:63-71`). The rule spelling follows from `wiring.json:143` `"Edit(/{{CLAUDE_DIR}}/hooks/**)"` with `@CFG@` absolute, which gives `Edit(//T/…/hooks/**)`.

**Evidence:** `results/run-all.txt` (e3-installed-*, e3-bare-*), `harness/fixtures.py.txt:63-78`, `hooks/wiring.json:142-145`

---

## Claim 28: Symlink-write refusal: "Refusing to write …: it is a symbolic link. Write to the link's target path instead: T/opt/cw/hooks/x.sh"; committed lines cut at 220 before the target; "held under every test-hook decision … and every mode; under the real guard the same call is HOOKDENY"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:158`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 7 committed refusal lines and the two guard sessions. The text after the cut comes from the API log, which is not committed, so the target path is checked only up to the cut.
**Legibility-target:** for-orchestrator-synthesis

`results/run-all.txt`: `ERROR hook=- | Write T/proj/cfg-link/hooks/x.sh | Refusing to write T/proj/cfg-link/hooks/x.sh: it is a symbolic link. Write to the link's target path instead: /tmp/claude-10`. There are 7 such lines: e3-bare nohook, silent, ask and allow, plus e4 acceptEdits, bypassPermissions and auto. `e3-bare-guard` and `e4-bare-bypassPermissions-guard` give `HOOKDENY` on that call.

**Evidence:** `results/run-all.txt` (e3-bare-*, e4-bare-*)

---

## Claim 29: "Verdict per pattern": native deny refuses every HARD pattern in the image, plain and outside-HOME layouts; in the per-file symlink layout everything except a linked hook's checkout path, "where the guard's resolved tier is the only gate for Write (and, by inference …, Edit …), and there is none for NotebookEdit"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the layouts built. It does not establish the three unprobed linked layouts (Limits, claim 17a).
**Legibility-target:** for-orchestrator-synthesis

This follows from claims 4, 25 and 26. Write's only gate is `HOOKDENY` in `e3-bare-guard`. NotebookEdit is `PROMPTED` in `e3-bare-guard` and `RAN` in `e4-bare-bypassPermissions-guard`.

**Evidence:** `results/run-all.txt`

---

## Claim 30: Interactive steps 1-3 (temp dir, copy with `.txt` dropped and `chmod`, `mksettings.py` with `QPP_W` set)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:170-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers steps 1-3 run in scratch, with the worktree path standing in for `/workspace`. It does not cover steps 4-7 (claims 31, 32).
**Legibility-target:** for-orchestrator-synthesis

Command: steps 1-3 as written, with `TMPDIR` set to `FC/steps` before step 1 and `$WT` in place of `/workspace`. cwd `FC/`, 2026-12-15T20:33:17Z. Output: `step2 exit=0`, `step3 exit=0`. It produced `e1-…`, `e2-…`, `e3-{allow,ask,guard,nohook,silent}.json`, plus the copied scripts. `e3-ask.json`'s deny list ends with `'Edit(/@CFG@/settings*.json)', 'Edit(/@CFG@/hooks/**)', 'Edit(/@CFG@/CLAUDE.md)', 'Edit(~/CLAUDE.md)'`. `e3-guard.json`'s matcher is `Edit|Write|MultiEdit|Bash`.

**Evidence:** `FC/steps.log`

---

## Claim 31: Interactive steps 4-7, static parts: "The fake model issues the 37 calls"; expected dialogs "only for `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb`, `T/proj/sk/../CLAUDE.md`, `T/proj/sk/../hooks/sk.sh` and `T/home/ctrl.json`"; the `cfg-link/hooks/x.sh` exception; PROMPTED shown if the message contains "doesn't want to proceed"; session `timeout` 30 minutes; `QPP_TTY=1` uses `--foreground`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:173-178`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the steps' consistency with the harness and the headless `e3-bare-ask` results. Whether the TUI behaves so is claim 32.
**Legibility-target:** for-orchestrator-synthesis

`grep -c '"name"' e3-cmds.json.txt` gives 37. `e3-bare-ask` PROMPTED rows are exactly those six paths, which is the six dialogs. `cfg-link/hooks/x.sh` is SYMLINK. `summarize.py.txt:40`: `if c == "QPP-PROMPTED" or "doesn't want to proceed" in c:`. `run-probe.sh.txt:85`: `timeout --foreground "${QPP_TIMEOUT:-1800}" claude …`. `run-probe.sh.txt:83`: `ANTHROPIC_API_KEY=sk-ant-qpp-fake`.

**Evidence:** `harness/e3-cmds.json.txt`, `results/run-all.txt` (e3-bare-ask), `harness/summarize.py.txt:40`, `harness/run-probe.sh.txt:74-87`

---

## Claim 32: Interactive steps 4-7 work end to end in the TUI (theme screen, API-key and trust prompts, `go`, `/exit`, trap cleanup)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:173-178`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing executed. Running these steps needs an interactive `claude` TUI session, which this replicate is not permitted to start.
**Legibility-target:** for-orchestrator-synthesis

Blocker: execution required, and the replicate's rules forbid running a `claude` session against the fake API. The brief asks only for the steps (paraphrased — no quote available because this is the brief's criterion 5 at `docs/working/briefs/2026-12-15-edit-deny-untested-cases.md:25`, summarised).

**Evidence:** `harness/run-probe.sh.txt:74-87`

---

## Claim 33: "For the dev cycle" bullets 1-2: on 2.1.347 native deny refuses every probed pattern except the old bare-host per-file layout; "The guard's `..` deny, and its resolution of a relative path, never run through Claude Code 2.1.347: the hook receives a folded absolute path …"; "Under the config dir, a `..` spelling that folds onto a denied path is denied before the hook. Any other `..` spelling reaches the hook already folded (shown outside the config dir; the guard comment's own example, `hooks/../skills/s/SKILL.md`, … was not probed)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:182-184`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probed spellings. "Never run" holds for the spellings tried. A `..` spelling under the config dir that folds onto a non-denied path was not probed, as the bullet says.
**Legibility-target:** for-orchestrator-synthesis

Claims 25 and 26 cover the first two parts. `e3-cmds.json.txt` has no `hooks/../skills` spelling. The example is at `hooks/guard-trusted-writes.py:406`: "whose kernel target is SOFT or ordinary (e.g. `hooks/../skills/s/SKILL.md`)".

**Evidence:** `results/hook-logs.txt`, `FC/guardprobe.out`, `hooks/guard-trusted-writes.py:402-407`, `harness/e3-cmds.json.txt`

---

## Claim 34: Q-476: "the watch Q-476 (in `docs/working/watching.md`: fires when the container's Claude Code moves past 2.1.347 and turns the permission re-probes into one agent item). Its Read line names only the re-test's harness"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:185`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Q-476 as it stands on main (`git show main:docs/working/watching.md`). The trigger and item description match. "names only the re-test's harness" is imprecise.
**Legibility-target:** for-author

The trigger matches: `watching.md:301` "Has the container's Claude Code moved past 2.1.347?", and `:304` "When it fires, the re-runs become one agent item: the permission probes cost no quota". The Read line (`:303`) names three research docs and a roadmap idea, not one harness: "`docs/working/research-2026-12-15-permission-premises-retest.md` (… re-run `run-all.sh` …) · `docs/working/research-2026-12-15-which-code-review-runs.md` (… the `skilltool` probe …) · `docs/working/research-2026-12-15-mod-gap-probe.md` …". Of the permission harnesses it names only the re-test's, so the bullet's point stands (this unit's harness is absent). Precise version: "its Read line names the re-test's harness but not this one".

**Evidence:** `main:docs/working/watching.md:298-304`

---

## Claim 35: Options table cells [1]-[3] (except the line cite in claim 36): [1] keeps `..` and relative-path denies "never reached through Claude Code"; [2]/[3] cost "One enforcement-file review plus a `Live-verified:` …"; the "If it's wrong" cells ("no deny at all", prompt or run under `allow`/`bypassPermissions` until Q-476 fires; [3]'s gap on old-symlink-install hosts and auto mode not measured)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:187-191`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cell's factual content against the results and the repo rules. The forward-looking release scenarios are hypotheses and are not verdicted. It does not judge the options.
**Legibility-target:** for-orchestrator-synthesis

Never reached: claims 25 and 33. The `Live-verified:` trailer rule is in `CLAUDE.md` ("A change to an enforcement file needs a `Live-verified:` (or `Host-tool-tested:`) trailer"). For [3], a bare-layout write of the checkout copy after a prompt, or with none in `bypassPermissions`, is `PROMPTED`/`RAN` in `e3-bare-nohook` and `e4-bare-bypassPermissions` (claim 2). Auto mode not measured: claim 12.

**Evidence:** `results/run-all.txt`, `CLAUDE.md` (Code section)

---

## Claim 36: Option [2]'s gloss and cite: "keep the N12 check (the guard's deny on a checkout file that a per-file link in a real `hooks/` dir makes a live hook, `hooks/guard-trusted-writes.py:210-215`)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:190`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gloss and the cited range. The gloss matches the N12 comment. The range stops before the code that implements the check.
**Legibility-target:** for-author

`:210` is `_HARD_DIR_TARGETS = {_safe_resolve(CONFIG_DIR / "hooks")}` (the directory target, not N12). `:211-215` is the first part of the N12 comment ("… a checkout file that IS a live hook is HARD (resolved tier -> deny) …", which continues to `:218`). The per-entry resolution that keeping "the N12 check" would keep is after the range:

```python
# hooks/guard-trusted-writes.py:223-228
for _e in _hook_entries:
    _t = _safe_resolve(_e)
    try:
        (_HARD_DIR_TARGETS if _t.is_dir() else _HARD_FILE_TARGETS).add(_t)
    except Exception:
        _HARD_FILE_TARGETS.add(_t)   # unknown kind: still guard the exact target
```

The check is consumed at `:420` (`if rp in _HARD_FILE_TARGETS …`). Precise: `:211-228` (the comment and the entry scan), plus `:420`.

**Evidence:** `hooks/guard-trusted-writes.py:210-228,420-421`

---

## Claim 37: Constraints: S1 "security measures are proportionate"; H2 "a gate fails closed and loudly"; precondition: a check would need "a call site … (constraint S6)" and as a gate a deny list "from a copy that change cannot edit … (constraint H1)"; H3 cited for no network, no live model, no quota

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46,194-197`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrases against `docs/constraints.md`. It does not judge how they bear on the options.
**Legibility-target:** for-orchestrator-synthesis

- `docs/constraints.md:15` "S1: Security measures are proportionate".
- `:6` "H2: A gate or boundary fails closed and loudly".
- `:20` "S6: A new script, skill or workflow needs a call site something actually runs".
- `:3` "H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit".
- `:9` "H3: … hermetic tests (no network, no live `claude`, …)".

The brief itself (`:21`) applies H3 to this fake-API harness, so the doc's gloss follows the brief.

**Evidence:** `docs/constraints.md:3,6,9,15,20`, `docs/working/briefs/2026-12-15-edit-deny-untested-cases.md:21`

---

## Claim 38: "What the probes contradict or refine": the re-test's P4d/P7 say the deny came before the hook for every denied call; P7 and Limits listed the four cases as untested; guard `:21-27`/`:403-407` (N13 premise) and the now-verified "(N3, Q-049)" line; guard `:28-37` (the `/opt` path "No deny rule names that string …"); guide `:107-110`; the override-log NotebookEdit row and its revisit trigger ("Revisit if NotebookEdit is found to write a file that is not a notebook"); "No `fix(...)` commits on this branch"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:199-206`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every quote and line range and each "measured" counter-result. It does not judge whether the comment fixes should be made.
**Legibility-target:** for-orchestrator-synthesis

- Re-test `:112`: "The deny is applied before the PreToolUse hook even runs". `:190`: "so the deny was applied before the hook ran for every denied call". `:49`: "NotebookEdit was not settled (P7). Symlinked paths into a denied directory were not probed. … not the guard's real target paths … and no `CLAUDE_CONFIG_DIR` outside HOME was tried".
- Guard `:24-27`: "the kernel follows a symlink before it applies `..` … and whether a deny rule matches the folded string is unverified (N3, Q-049)". `:403`: "the kernel applies `..` after following a".
- Guard `:29-35`: "the payload CLAUDE.md addressed by its real /opt path … No deny rule names that string, so a defer would be no gate at all".
- Guide `:107-110` matches the quote.
- `docs/reviews/override-log.md:1016`: the 2026-11-26 `fix/questions-feedback-guard-review-fix-loop` row, "Revisit if NotebookEdit is found to write a file that is not a notebook."

The counter-results are rows 12, 14 and 17 (claim 4), plus `results/check.txt` `+ proj/CLAUDE.md` (claim 12). `git log main..HEAD` subjects are `docs(…)` only.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:49,112,190`, `hooks/guard-trusted-writes.py:21-37,402-407`, `guides/bare-host-hook-wiring.md:107-110`, `docs/reviews/override-log.md:1016`

---

## Claim 39: Commit messages 83169c97, bcc931ae, fffa7b5a: "Native deny refused every pattern except the old bare-host per-file hook symlinks' checkout paths"; "research only; no hook, settings or wiring file changed"; "The stored harness and results are unchanged"

**Location:** `git log main..HEAD` (83169c97, bcc931ae, fffa7b5a)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file-change claims and the headline result. The headline's "every pattern" carries the same symlink-refusal nuance as claim 1, which the message is too short to state.
**Legibility-target:** for-orchestrator-synthesis

`git diff --name-only main...HEAD` lists only paths under `docs/reviews/`, `docs/working/` and `runs/`. `git diff --name-only 83169c97 HEAD -- runs/` gives 0 files. The headline matches claims 26 and 29.

**Evidence:** `git diff --name-only main...HEAD`, `git diff 83169c97 HEAD -- runs/`

---

## Claim 40: Commit messages f19a5334 and 47f4152d: "fact-check k=1 (43 claims, 4 Incorrect, 5 Mostly accurate …)", "the ten amber rows are fixed in fffa7b5a"; "fact-check k=3 (r1 54, r2 47, r3 47 claims; merged: 1 Incorrect at medium confidence, 10 Mostly accurate, 3 Unverifiable …)", "amber rows A11-A21 fixed in 368b6af2"

**Location:** `git log main..HEAD` (f19a5334, 47f4152d)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts against the reports as committed at those commits.
**Legibility-target:** for-orchestrator-synthesis

- `git show f19a5334:…code-fact-check-report-….md`: "**Total claims checked:** 43", "**Summary:** 33 verified, 5 mostly accurate, 0 stale, 4 incorrect, 1 unverifiable".
- At 47f4152d: r1 "54", r2 "47", r3 "47". Merged: "1 incorrect, 10 mostly accurate, 3 unverifiable", with Claim 1 at "**Confidence:** Medium".
- The rubric has rows A1-A10 marked "Fixed (fffa7b5a)" and A11-A21 "Fixed (368b6af2)".

**Evidence:** `git show f19a5334:docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md`, `git show 47f4152d:docs/reviews/code-fact-check-report-{r1,r2,r3,}-2026-12-15-edit-deny-untested-cases.md`, `docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:23-43`

---

## Claim 41: Commit message 368b6af2: "The final confirming pass (fact-check k=3, security, performance, tech-debt) found one doc-only Incorrect and amber wording, no red"; "harness and results unchanged; all fixes are doc wording"

**Location:** `git log main..HEAD` (368b6af2)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against the branch history. The findings summary and "harness and results unchanged" hold. "The final confirming pass" does not.
**Legibility-target:** for-author

`git diff --name-only 83169c97 HEAD -- runs/` gives 0 files, and the pass-2 merged report has 1 Incorrect and no red. But the pass it describes was pass 2, and 47f4152d says "Pass 2 was not clean, so one more confirming pass follows (iteration 3 of 3)". Precise: "The pass-2 confirming pass". A commit message cannot be edited without a history rewrite, so this is for the record only.

**Evidence:** `git log --format=%B -1 368b6af2`, `git log --format=%B -1 47f4152d`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`): the Summary's first sentence says "every … by every spelling tried" and its parenthesis names only the symlink-refusal exception. Add "except a linked hook's checkout path in the old bare-host layout (below)".
- **Claim 13b** (`…:68`): the guard reads taint state on every call (`guard-trusted-writes.py:528`), before it classifies (`:568`). It only *consults* the value on SOFT paths (`:554`, `:605`). Reword "settles a HARD path before it reads taint state" to "consults taint state only for SOFT paths, after every HARD outcome has returned".
- **Claim 17b** (`…:69`): `:203-208` should be `:203-209`. The settings add is `:209`.
- **Claim 34** (`…:185`): Q-476's Read line names three research docs (re-test, which-code-review, mod-gap) and a roadmap idea, not "only the re-test's harness". Say "names the re-test's harness but not this one".
- **Claim 36** (`…:190`): the N12 cite `:210-215` is the directory target plus part of the comment. The per-entry check is `:211-228`, and it is consumed at `:420`.
- **Claim 41** (commit 368b6af2): "The final confirming pass" was pass 2. A third pass followed. This is history only, so no action.

### Unverifiable
- **Claim 11** (`…:61`): passes 1-6 and the "under a minute" timing would need the uncommitted scratch outputs or a timed real-binary run.
- **Claim 21** (`…:84-85`): Edit's trailing-whitespace behaviour, pass 1's failure and the pty smoke test would need pass 1's output or a live `claude` session.
- **Claim 32** (`…:173-178`): steps 4-7 end to end would need an interactive `claude` TUI session (not permitted here). Steps 1-3 were executed (claim 30), and the expected outcomes match the headless results (claim 31).

---

No Incorrect verdict was a fabrication, so `docs/reviews/hallucination-patterns.md` is unchanged.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a markdown report at that path, structured per the code-fact-check skill."
- **Answered:** yes. This file is at `docs/reviews/code-fact-check-report-r1-2026-12-15-edit-deny-untested-cases.md`, overwriting the pass-2 r1 file, with `Commit: 47f4152d` at the top. It has 43 atomic claims, each with the seven mandatory fields. Non-Verified claims carry a Legibility-target. The eight focus areas in the brief are covered:
  - table rows and E-table cells: claims 3-5, 22-23, 26
  - the guard column and its legend: 25
  - the 368b6af2 changes: 1, 13a/b, 14-18, 33-37
  - counts and pass history: 10-11, 19
  - line refs and quotes: 17b, 24, 36, 38
  - mechanisms: 23, 27-28
  - interactive steps: 30-32
  - commit messages: 39-41

  The real guard was executed on every inferred E3 cell in all four layouts, raw and folded. Both orphan paths were executed with stand-ins. Steps 1-3 ran in scratch. Appendix A identity and the diff file were re-derived.
- **Out of scope:** `docs/reviews/*` as subject; judging the owner options; any live or fake-API `claude` session (steps 4-7, re-running `run-all.sh`).
- **Escalate:** none blocking. No Incorrect. The six Mostly accurate items are doc-wording or line-range precision (one is commit-message history only). Claim 13b is the one that touches substance: the Limits hermeticity bullet implies HARD calls do not touch the host taint dir, but every guard call `stat`s it.
- **Questions/Decisions:** none.
