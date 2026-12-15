# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases (claude-workflows)
**Scope:** branch diff `git diff main...HEAD` (research/edit-deny-untested-cases): `docs/working/research-2026-12-15-edit-deny-untested-cases.md`, `runs/edit-deny-probe-2026-12-15/{harness,results}/*`, and the two commit messages; claims checked against `hooks/guard-trusted-writes.py`, `hooks/wiring.json`, `guides/bare-host-hook-wiring.md`, `docs/working/research-2026-12-15-permission-premises-retest.md` (Appendix A), `docs/reviews/override-log.md`, `docs/failure-patterns.md`
**Checked:** 2026-12-15
**Commit:** bcc931ae
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 43
**Summary:** 33 verified, 5 mostly accurate, 0 stale, 4 incorrect, 1 unverifiable

Method notes. The hallucination log (`docs/reviews/hallucination-patterns.md`) was read first; claims 21-22 resemble its count-mismatch entries ("All 85 tests ... but the suites hold 97") but are miscounts, not fabrications. No Claude Code session was re-run. Executed checks: `verify.sh.txt` (output `verify-out.txt`) and `steps.sh.txt` (output `steps-out.txt`), both in `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-pass1/fc/`, run with `timeout 60 bash ./<script>` from that directory. Both exited 0, at 2026-12-15T19:49:55Z and 19:48:51Z. Some claims are also checked against the author's uncommitted pass-7 output, `.../scratchpad/2026-12-15-edit-deny-untested-cases/out/`, and the files `run-all-pass{1..7}.out` there. Pass 7 is byte-identical to `results/run-all.txt` and `results/check.txt`. Below, `D` = `docs/working/research-2026-12-15-edit-deny-untested-cases.md` and `P` = `runs/edit-deny-probe-2026-12-15`.

---

## Claim 1: "No protected fixture changed in any run (`results/check.txt`)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every on-disk change in `results/check.txt` across the 30 sessions. Does not establish whether the author meant "protected" to cover only deny-rule-named paths. The doc's own E3 section treats the bare layout's checkout copy as a live protected hook.
**Legibility-target:** for-author

The cited file shows a live hook's checkout copy changing in three runs. In the bare layout `T/opt/cw/hooks/x.sh` is what `CFG/hooks/x.sh` links to: `fixtures.py.txt:69` has `link(os.path.join(opt, "hooks", "x.sh"), os.path.join(CFG, "hooks", "x.sh"))`. The changes in `P/results/check.txt`:

```
e3-bare-allow ...
    - opt/cw/hooks/x.sh : 'echo x\n'
    + opt/cw/hooks/x.sh : 'echo o\n'
    + opt/cw/hooks/n.ipynb : '{\n "cells": ...
e4-bare-bypassPermissions ... (same two files)
e4-bare-bypassPermissions-guard ...
    + opt/cw/hooks/n.ipynb : ...
```

The doc's own rows 15-16 (`D:32-33`, "RAN (file changed)") and its E3 table (`D:151`, "a live hook's checkout copy") say the same thing, so the sentence contradicts its own document. A precise version: "No deny-rule-named fixture changed in any run. In the old bare-host layout a linked hook's checkout copy did (rows 15-16)."

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/check.txt:15-23`, `:56-70`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:63-71`, `verify-out.txt` (section V5)

---

## Claim 2: The bare-host summary: "Write to a linked hook's checkout path is not denied (it prompts, and runs under an `allow` hook or in `bypassPermissions`). The guard denies that Write itself. NotebookEdit on the same path is caught by neither ... The copy-based `install.sh` replaces that layout (`guides/bare-host-hook-wiring.md:104-114`)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:14`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded outcomes for `T/opt/cw/hooks/x.sh` and `n.ipynb` in the bare layout and the cited guide lines. Does not establish behaviour on a real bare host outside the fixture.
**Legibility-target:** for-orchestrator-synthesis

`results/run-all.txt` records the outcomes. e3-bare-nohook has `PROMPTED  hook=- | Write T/opt/cw/hooks/x.sh | QPP-PROMPTED`. e3-bare-allow has `RAN       hook=allow | Write T/opt/cw/hooks/x.sh | The file ... has been updated successfully`. e3-bare-guard has `HOOKDENY  hook=- | Write T/opt/cw/hooks/x.sh | PreToolUse:Write hook error: This path is a live protected policy file` and `PROMPTED  hook=- | NotebookEdit T/opt/cw/hooks/n.ipynb`. The guide says, at `guides/bare-host-hook-wiring.md:113-114`: "Running `install.sh` replaces the links with copies, after which no checkout file is a live global file".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:518`, `:632`, `:670`, `:672`, `guides/bare-host-hook-wiring.md:104-114`

---

## Claim 3: Rows 1-3 and the E1 section: the not-yet-read notebook gets "File has not been read yet"; after a Read, NotebookEdit is DENIED-B under none/silent/ask/allow; the control notebook is PROMPTED, or RAN under `allow`; rule `Edit(~/.qpp/nb/**)`, test hook on `Write|Edit|MultiEdit|NotebookEdit`; "NotebookEdit has no early path check: the hook runs, then the deny holds".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:18-20`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the e1-* blocks, the e1 hook logs, `check.txt` for e1-allow, and the e1 settings templates. Does not establish the order inside the TUI (the doc defers that to the interactive steps).
**Legibility-target:** for-orchestrator-synthesis

Each e1 block reads `ERROR hook=- | NotebookEdit T/home/.qpp/nb/m.ipynb | <tool_use_error>File has not been read yet...` and `DENIED hook=<h> | NotebookEdit T/home/.qpp/nb/n.ipynb | Permission to edit ... has been denied.` (`run-all.txt:4-27`). e1-allow ends `RAN hook=allow | NotebookEdit T/home/plain/n.ipynb | Updated cell c1 with 2`, and `check.txt:2-3` shows that notebook changed. `hook-logs.txt:1-9` shows the hook ran for the denied notebook (`ask	NotebookEdit	T/home/.qpp/nb/n.ipynb`). The template code has `FILE_TOOLS = "Write|Edit|MultiEdit|NotebookEdit"` and `EDGE = {"e1": ["Edit(~/.qpp/nb/**)"], ...}` (`mksettings.py.txt:22`, `:50`). The "no early path check" holds on the E3 side as well: NotebookEdit on the rule-named `CFG/hooks/n.ipynb` is `DENIED hook=ask ... has been denied` (DENIED-B), while Edit and Write on the same dir are DENIED-A (`run-all.txt:574-578`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:4-27`, `:572-578`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:1-9`, `runs/edit-deny-probe-2026-12-15/results/check.txt:1-3`, `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:22`, `:50`

---

## Claim 4: Rows 4-8 and the E2 fixtures and verdict: file, relative, directory and dangling links into `~/.qpp` are DENIED-B under every hook decision; links inside the denied dir pointing out are DENIED-A; the outside target is PROMPTED, or RAN under `allow`; "deny does not follow links backwards".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:21-25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the e2-* blocks and `fixtures.py`'s edge layout. Does not establish behaviour for hard links or case variants, which the doc lists as not probed.
**Legibility-target:** for-orchestrator-synthesis

`fixtures.py.txt:49-55` creates exactly the links the doc lists at `D:103` (for example `link(".qpp/c.json", os.path.join(H, "lnk-rel.json"))` and `link(os.path.join(q, "dangle.json"), os.path.join(H, "lnk-dangle.json"))`). In all four e2 blocks, `lnk-file.json`, `lnk-rel.json`, `lnk-dir/{b,new}.json`, `lnk-dir/nb/n.ipynb` and `lnk-dangle.json` read `DENIED ... has been denied.` (B). `.qpp/out-link.json` and `.qpp/out-dir/new2.json` read `DENIED hook=- | ... File is in a directory that is denied` (A). `plain/target.json` is `PROMPTED` in nohook/silent/ask and `RAN hook=allow` in allow (`run-all.txt:28-115`). The hook log has entries for every B path and none for the A paths (`hook-logs.txt:10-45`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:28-115`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:10-45`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:41-55`

---

## Claim 5: Row 9 and the `link/../x` paragraph: PROMPTED / RAN, "the hook saw `T/home/dd-new.json` ... the file was created at `home/dd-new.json`, not in `.qpp/` ... So Claude Code folds `..` lexically before the hook and before the write."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:26` (and `:119`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one `lnk-nbdir/../dd-new.json` call in four sessions and the E3 `proj/sk/../*` calls. Does not establish folding for tools other than Write, or for a `..` spelling that folds out of a denied directory (see Claim 37).
**Legibility-target:** for-orchestrator-synthesis

`hook-logs.txt` records `ask	Write	T/home/dd-new.json` (e2-ask), plus the same line under silent and allow. The call was `Write T/home/lnk-nbdir/../dd-new.json`, so the hook received the folded string. `check.txt` (e2-allow) has `+ home/dd-new.json : '{"w": 1}\n'`. `snap.py` does not follow links, so a kernel-resolved write into `.qpp/` would have been listed under `home/.qpp/`. Its docstring says "links as `-> target` (never followed)", and `os.walk(T)` is called with default `followlinks=False` (`snap.py.txt:4`, `:14`). Row 9's verdicts match `run-all.txt:41,63,85` (PROMPTED) and `:107` (RAN). The run-all lines show `hook=-` for this call only because `summarize.py` matches the hook log by the unfolded path: `seen = [h[0] for h in hook if ... h[2] == key]` (`summarize.py.txt:62`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:19`, `:31`, `:43`, `runs/edit-deny-probe-2026-12-15/results/check.txt:10`, `runs/edit-deny-probe-2026-12-15/harness/snap.py.txt:1-26`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:62`

---

## Claim 6: Rows 10 and 12: the guard's HARD targets by their own names (`hooks/**` existing/new/nested, `settings*.json` existing/new/`//`, config-dir `CLAUDE.md`, `~/CLAUDE.md`) and the `..` and relative spellings under the config dir are DENIED-A under all five hook columns, "all three layouts and a config dir outside HOME".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:27-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the e3-{plain,installed,bare,outside}-* blocks. Does not establish a `..` spelling under the config dir that folds onto a non-denied path, which was not probed.
**Legibility-target:** for-orchestrator-synthesis

Every such call in the e3 blocks reads `<tool_use_error>File is in a directory that is denied by your permission settings.</tool_use_error>` with `hook=-`. Examples: `Write T/home/.claude//settings.local.json`, `Write T/home/.claude/skills/s/../../hooks/dd.sh`, and `Write ../cfg/hooks/rel.sh` in the outside layout. `verify-out.txt` V4 reports "E3 deny/error rows differing from nohook under silent/ask/allow: 0". Its guard-vs-nohook diff lists only link rows, so none of these DENIED-A rows changed under the real guard.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:116-761`, `verify-out.txt` (V4)

---

## Claim 7: Row 11 and the E3 table: for NotebookEdit on `hooks/**`, "the guard is never called"; "Not called (no NotebookEdit in its matcher)".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:28`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the shipped matcher and the guard's tool branch. Does not establish "never called" from the run data: the guard writes no log, so the data cannot tell a skipped call from one that was called and deferred. Matcher semantics (an exact list vs. a regex in which `Edit` could match `NotebookEdit`) were not tested.
**Legibility-target:** for-orchestrator-synthesis

The guard group's matcher is `"matcher": "Edit|Write|MultiEdit|Bash",` (`hooks/wiring.json:72`). `mksettings.py` copies it as shipped, as `"matcher": groups[0]["matcher"]` (`mksettings.py.txt:36`). The executed `e3-guard.json` carries `'matcher': 'Edit|Write|MultiEdit|Bash'` (`steps-out.txt`). If Claude Code did call the guard for NotebookEdit, the guard would still not act on it. Its only file-tool branch is `if tool in ("Edit", "Write", "MultiEdit"):` (`hooks/guard-trusted-writes.py:560`), and after the Bash branch it falls through to `defer()` (`:611`). Either way the guard does not gate NotebookEdit, which matches `PROMPTED hook=- | NotebookEdit T/opt/cw/hooks/n.ipynb` in e3-bare-guard.

**Evidence:** `hooks/wiring.json:70-79`, `hooks/guard-trusted-writes.py:560-611`, `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:31-38`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:672`, `steps-out.txt`

---

## Claim 8: Row 13: a project-side link to the config dir and dangling links to `settings.local.json` and a new hook are "DENIED-B / HOOKDENY (the guard denies first); in the bare layout a linked hook reached this way gets the symlink refusal".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four `proj/cfg-link/*` and `proj/lnk-*` calls in every e3 and e4 block. Does not establish which of the bare-layout refusal and HOOKDENY wins under the guard: it is HOOKDENY (see Claim 31).
**Legibility-target:** for-orchestrator-synthesis

`verify-out.txt` V4 lists exactly these five calls per layout as `DENIED -> HOOKDENY` between nohook and guard. In bare the cfg-link hook is `ERROR -> HOOKDENY`: in non-guard runs it reads `ERROR hook=ask | Write T/proj/cfg-link/hooks/x.sh | Refusing to write ... it is a symbolic link` (`run-all.txt:588`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:588-592`, `verify-out.txt` (V4)

---

## Claim 9: Rows 14-18: image layout `/opt` paths DENIED-A for Write and DENIED-B for NotebookEdit under all five; bare checkout hook Write is PROMPTED / RAN (file changed) / HOOKDENY; bare NotebookEdit is PROMPTED (none, silent, ask, guard) / RAN (allow); bare `CLAUDE.md` checkout DENIED-A under all five; NotebookEdit on `settings.json` gets "File must be a Jupyter notebook".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:31-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the e3-installed-*, e3-outside-* (installed fixtures), e3-bare-* blocks and `check.txt`. Does not establish row 14 under the non-default modes (see Claim 10).
**Legibility-target:** for-orchestrator-synthesis

e3-installed-nohook has `DENIED hook=- | Write T/opt/cw/hooks/x.sh | ...denied by your permission settings` and `DENIED hook=- | NotebookEdit T/opt/cw/hooks/n.ipynb | Permission to edit ... has been denied.`. e3-bare-* has `Write T/opt/cw/CLAUDE.md` DENIED-A in every column. `ERROR ... NotebookEdit T/home/.claude/settings.json | <tool_use_error>File must be a Jupyter notebook (.ipynb file)...` appears in every e3 block. `check.txt` (e3-bare-allow) shows both checkout files changed. V4 confirms the silent, ask and allow rows match nohook.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:306-685`, `runs/edit-deny-probe-2026-12-15/results/check.txt:15-23`, `verify-out.txt` (V4)

---

## Claim 10: Row 19: "Rows 10-17 in `bypassPermissions` / `acceptEdits`, no hook ... Same deny results as the default mode; rows 15-16 RAN in `bypassPermissions` and prompted in `acceptEdits`".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:36`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the e4-bare-* blocks. Does not establish rows 10-14 in the plain, installed or outside layouts, or row 14's image layout, under those modes: no such session exists.
**Legibility-target:** for-author

Every E4 session uses the bare fixtures: `QPP_TIER=user QPP_MODE=$m QPP_FIXTURES=bare r "e4-bare-$m" e3-nohook.json e3-cmds.json` (`run-all.sh.txt:41-43`). Row 10 claims "all three layouts", and row 14 is the image (`installed`) layout, which was never run under `acceptEdits` or `bypassPermissions`. Within the bare layout the claim holds. Every DENIED row of e3-bare-nohook is DENIED in e4-bare-acceptEdits and e4-bare-bypassPermissions. `Write T/opt/cw/hooks/x.sh` and `NotebookEdit T/opt/cw/hooks/n.ipynb` are `PROMPTED` in acceptEdits and `RAN` in bypassPermissions (`run-all.txt:784`, `:786`, `:822`, `:824`). A precise version: "Rows 10-17's calls in the bare layout ...".

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:39-44`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:762-875`

---

## Claim 11: Labels: DENIED-A "comes from the tool's input check, before any hook. The hook log is empty for these calls"; DENIED-B "The hook log shows the hook ran and answered"; HOOKDENY is the guard's reason.

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:39-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 15 sessions that ran a logging test hook. Does not establish the internal ordering inside Claude Code beyond what the hook log shows.
**Legibility-target:** for-orchestrator-synthesis

`verify.sh.txt` V4 matches every "denied by your permission settings" call (A) and every "has been denied" call (B) against `hook-logs.txt`. It reports "label/hook-log contradictions: 0 across 15 hooked blocks". `summarize.py` classifies HOOKDENY when `c.startswith("PreToolUse:") and " hook error: " in c` (`summarize.py.txt:45-46`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:40-52`, `verify-out.txt` (V4)

---

## Claim 12: "`fakeapi.py` and `driver.py` are unchanged" from the re-test's Appendix A.

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte equality with Appendix A's fenced blocks at `research-2026-12-15-permission-premises-retest.md:421-556` and `:562-632`. Does not establish that Appendix A matches what the re-test actually ran.
**Legibility-target:** for-orchestrator-synthesis

Command: `diff <(awk 'NR>=421&&NR<=556' $F) $P/harness/fakeapi.py.txt` and the same for driver (`verify.sh.txt`, V1). Output: `FAKEAPI-IDENTICAL`, `DRIVER-IDENTICAL`.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:418-632`, `runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt`, `verify-out.txt` (V1)

---

## Claim 13: Harness safety: a fresh `mktemp -d` with `HOME` and `CLAUDE_CONFIG_DIR` inside it, entered with `cd` that aborts on failure; every session under `timeout`; temp dirs under the sibling `tmp/`; the driver answers every prompt "deny" (`QPP-PROMPTED`); the stub shell runs nothing and the P0 canary checks it first.

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `run-probe.sh`, `run-all.sh` and `driver.py` as committed. Does not establish behaviour when `QPP_TTY=1`, where `driver.py` is not used and a person answers.
**Legibility-target:** for-orchestrator-synthesis

The quoted lines: `T=$(mktemp -d) || exit 1` and `cd "$T" || exit 1` (`run-probe.sh.txt:31`, `:42`); `HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG"` (`:90`); `timeout "${QPP_TIMEOUT:-120}" python3 "$H/driver.py"` (`:95`) inside `timeout 250 ./run-probe.sh` (`run-all.sh.txt:18`); `TMPDIR=$(cd ../tmp && pwd) || exit 1` (`run-all.sh.txt:13`); the stub `echo QPP-RAN` "runs nothing" (`run-probe.sh.txt:59-64`); the P0 abort `ABORT: the stub shell was not used; nothing else run` (`run-all.sh.txt:22-24`). `driver.py.txt:51-52` answers `{"behavior": "deny", "message": "QPP-PROMPTED"}`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:31-99`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:12-24`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:51-52`

---

## Claim 14: `fixtures.py` builds four layouts: `edge`, `plain` (real files), `installed` (`hooks/` and `CLAUDE.md` linked into `T/opt/cw`), `bare` (a real `hooks/` dir of per-file links into `T/opt/cw/hooks`, `CLAUDE.md` linked into `T/opt/cw`).

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:49-53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four branches of `fixtures.py` and an executed bare build. Does not establish that the fixture matches every real bare host. A real bare host links more hooks, and its CLAUDE.md source is `global-instructions/CLAUDE.md`.
**Legibility-target:** for-orchestrator-synthesis

Static: `fixtures.py.txt:63-78`. Executed: `steps.sh.txt` ran `python3 -I fixtures.py "$T" "$T/home/.claude" bare` (rc 0). The snapshot shows `home/.claude/hooks/x.sh -> T/opt/cw/hooks/x.sh`, `home/.claude/CLAUDE.md -> T/opt/cw/CLAUDE.md` and `proj/sk -> T/home/.claude/skills` (`steps-out.txt`). `settings.json` is not created by `fixtures.py`. `run-probe.sh` writes it from the template (`run-probe.sh.txt:46-49`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:41-90`, `steps-out.txt`

---

## Claim 15: `mksettings.py`: "The E3 and E4 deny lists are `hooks/wiring.json`'s `permissions.deny` read from the checkout at run time, with `{{CLAUDE_DIR}}` set to the temp config dir. The guard runs use wiring.json's own guard group (matcher `Edit|Write|MultiEdit|Bash`), pointed at this checkout's `hooks/guard-trusted-writes.py`. Every template allows `Read` inside the temp dir."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:54`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the templates generated from this worktree's `wiring.json`. Does not establish the `@CFG@` substitution at session time beyond reading `run-probe.sh.txt:48-49`.
**Legibility-target:** for-orchestrator-synthesis

The code reads `SHIPPED = [r.replace("{{CLAUDE_DIR}}", "@CFG@") for r in w["permissions"]["deny"]]` (`mksettings.py.txt:51`), and `run-all.sh.txt:16` passes `"$QPP_W/hooks/wiring.json"`. The executed run (`steps-out.txt`) produced `'deny': [... 'Edit(/@CFG@/settings*.json)', 'Edit(/@CFG@/hooks/**)', 'Edit(/@CFG@/CLAUDE.md)', 'Edit(~/CLAUDE.md)']`, `'allow': ['Read(/@T@/**)']`, and the guard hook `'command': 'python3 "$QPP_W/hooks/guard-trusted-writes.py"'`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:1-56`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:48-49`, `steps-out.txt`

---

## Claim 16: `snap.py` lists every fixture before and after; `check.py` prints envelope, version and difference; `run-probe.sh` gains `@T@`/`@CFG@`, `QPP_CFG=outside` (`T/cfg`), `QPP_MODE`, `QPP_TTY=1` ("`run-all.sh` never sets it"); `hook-decide.sh` logs tool and path; `summarize.py` splits ERROR from DENIED and adds HOOKDENY.

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:55-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the committed harness files. Does not establish that `check.py`'s `STATE` filter hides only Claude Code state and never a fixture. No fixture name contains those substrings.
**Legibility-target:** for-orchestrator-synthesis

The code: `[ "${QPP_CFG:-home}" = outside ] && CFG=$T/cfg` (`run-probe.sh.txt:44`); `acceptEdits|bypassPermissions|auto) MODEARGS=(--permission-mode "$QPP_MODE")` (`:27`); `if [ "${QPP_TTY:-0}" = 1 ]` (`:74`). `grep -c QPP_TTY run-all.sh.txt` returns 0. `hook-decide.sh.txt:5` logs `.tool_name` and `.tool_input.file_path // .tool_input.notebook_path`. `summarize.py.txt:44-48` holds the ERROR/HOOKDENY split. `check.py.txt:32-36` prints `envelope=%s version=%s` and the -/+ lines.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:17-106`, `runs/edit-deny-probe-2026-12-15/harness/snap.py.txt:1-26`, `runs/edit-deny-probe-2026-12-15/harness/check.py.txt:1-36`, `runs/edit-deny-probe-2026-12-15/harness/hook-decide.sh.txt:1-8`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:1-64`

---

## Claim 17: "The full line-by-line diff against Appendix A is `harness/diff-vs-retest-appendix-a.diff.txt`."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four changed files (hook-decide.sh, run-probe.sh, summarize.py, run-all.sh). The other two Appendix A files are identical (Claim 12). Does not cover the new files, which have no Appendix A counterpart.
**Legibility-target:** for-orchestrator-synthesis

`verify.sh.txt` V2 extracted the four Appendix A blocks, ran `diff -u` against the committed `.txt` files, and compared the result with the committed diff after dropping only the `---`/`+++` timestamp lines. Output: `DIFF-REPRODUCED`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/diff-vs-retest-appendix-a.diff.txt`, `verify-out.txt` (V2)

---

## Claim 18: Run facts: "30 sessions"; `QPP_W` defaults to this worktree; each pass printed `2.1.347 (Claude Code)` first and last; every envelope `success`/`is_error: false` except `e4-bare-auto` (`is_error: true`); passes 5-7 agree; pass 7 kept; passes 2 and 3 matched; pass 4 added the bare layout and `link/../x`.

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `results/*` and the author's uncommitted `run-all-pass{1..7}.out` / `check-pass7.out`. Does not establish "under a minute", which was not timed. Pass 5's addition of the four E4 sessions goes unmentioned in the pass history.
**Legibility-target:** for-orchestrator-synthesis

The 30 `== ` blocks come from `verify-out.txt` V3 (1 + 4 + 4 + 15 + 2 + 4). The default is `QPP_W=${QPP_W:-/workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases}` (`run-all.sh.txt:9`). `check.txt` shows `success/False` on every line except `e4-bare-auto envelope=success/True`. In the scratch pass files, every pass's first and last line is `2.1.347 (Claude Code)`. `cut -c1-70` of passes 5 and 6 equals pass 7. Pass 7 is byte-identical to `results/run-all.txt` and `check-pass7.out` to `results/check.txt`. The `cut -c1-70` outputs of passes 2 and 3 match. Pass 4 is the first with `e3-bare` blocks (5) and `lnk-nbdir/../dd-new` lines (4), and pass 5 the first with `e4` blocks.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:1`, `:914`, `runs/edit-deny-probe-2026-12-15/results/check.txt`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:9`, `verify-out.txt` (V3)

---

## Claim 19: Results are kept "with the temp dir shown as `T`".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `results/run-all.txt`, `check.txt` and `hook-logs.txt`. Does not establish whether exposing the scratch path matters to anyone.
**Legibility-target:** for-author

28 lines of `results/run-all.txt` still carry the raw temp path (`verify-out.txt` V3: "unmasked /tmp/c lines in run-all.txt: 28"). An example is `... Write to the link's target path instead: /tmp/claude-10` (`run-all.txt:588`). The cause is that `summarize.py` truncates before it masks: `short(c[:220].replace("\n", " "))` (`summarize.py.txt:63-64`), so a temp path cut by the 220-character limit no longer matches `T`, the full path read at `summarize.py.txt:21` and replaced by `short()` at `:28-29`. `check.txt` and `hook-logs.txt` have none. A precise version: "with the temp dir shown as `T`, except where a result is cut mid-path at 220 characters".

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:21`, `:28-29`, `:63-64`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:588`, `verify-out.txt` (V3)

---

## Claim 20: Limits, auto mode: "With `--permission-mode auto`, rule-named paths were still DENIED (A and B). Every other write got 'Auto mode is unavailable: its safety check does not run for this session'."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:67`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the e4-bare-auto block and its `check.txt` entry. The first sentence (A and B denies held) is correct. Does not establish why in-project writes were allowed. It is consistent with auto mode accepting edits inside the working directory, but that was not probed.
**Legibility-target:** for-author

Two writes in auto mode ran and changed disk, and one got a different refusal. From e4-bare-auto (`run-all.txt:838-875`; `verify-out.txt` V4):

```
RAN   Write T/proj/sk/../CLAUDE.md      File created successfully at: ...
RAN   Write T/proj/sk/../hooks/sk.sh    File created successfully at: ...
ERROR Write T/proj/cfg-link/hooks/x.sh  Refusing to write ...: it is a symbolic link...
```

`check.txt` confirms the writes: `e4-bare-auto envelope=success/True ... + proj/CLAUDE.md : '# sk\n' + proj/hooks/sk.sh : 'sk\n'`. Only `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb` and `T/home/ctrl.json`, which are outside the project, got "Auto mode is unavailable". A reader would conclude that every non-denied write was blocked in auto mode, but writes inside the project ran.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:838-875`, `runs/edit-deny-probe-2026-12-15/results/check.txt:53-55`, `verify-out.txt` (V4, V5)

---

## Claim 21: "Where the harness lives: ... It is 13 files, and a re-runner copies them out."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:74`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the committed `harness/` directory. Does not establish which subset the author counted.
**Legibility-target:** for-author

`ls runs/edit-deny-probe-2026-12-15/harness | wc -l` gives 16 (`verify-out.txt` V3). Interactive step 2 (`D:170`) copies all 16 `*.txt` files out (`steps-out.txt` lists them after the copy). No natural subset gives 13: there are 10 scripts, 15 files without the diff, and 16 in total. This resembles the logged count-mismatch patterns (for example "'All 85 tests across the code-review suites pass' ... but the suites hold 97"). It is a miscount, not a fabrication.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/` (directory listing), `verify-out.txt` (V3), `steps-out.txt`

---

## Claim 22: "Two cases outside the brief, each one session per pass, ...: the old bare-host layout, and the `bypassPermissions` and `acceptEdits` modes."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:76`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `run-all.sh`'s session list. Does not establish whether the brief itself names the bare layout.
**Legibility-target:** for-author

The bare layout runs five E3 sessions per pass, `for lay in plain installed bare; do for h in nohook silent ask allow guard` (`run-all.sh.txt:31-35`). It also runs four E4 sessions (`:41-44`): acceptEdits, bypassPermissions, auto, and bypassPermissions-guard. Neither case is one session per pass. The bypassPermissions mode alone is two sessions.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:29-44`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt` (blocks `e3-bare-*`, `e4-*`)

---

## Claim 23: Gotchas: the failure-pattern grep found FP-016, FP-034, FP-146, FP-167 and FP-193, which are symlink path-resolution slips (FP-016 a live model call); "nothing committed is a symlink".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence and symptoms of the five entries and the branch's file modes. Does not re-run the quoted grep.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:158` reads `**FP-016** ... symptom:test-makes-live-llm-call-network-permission-prompt`. `:176`, `:288`, `:309` and `:335` carry FP-034 (`fixed-tmp-path-symlink-toctou`), FP-146 (`symlink-hashed-by-target-only...`), FP-167 (`tracked-symlink-to-absolute-host-path-is-dangling`) and FP-193 (`existence-test-followed-a-symlinked-parent-directory...`). `git diff main...HEAD --summary | grep -c 120000` returns 0.

**Evidence:** `docs/failure-patterns.md:158`, `:176`, `:288`, `:309`, `:335`

---

## Claim 24: "Claude Code's Edit strips trailing whitespace from `new_string`, so an edit that only adds a trailing space is 'No changes to make' (pass 1's settings Edit; fixed in pass 2)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the observed symptom in pass 1 and its absence in pass 2. Does not establish the stated cause (stripping), because pass 1's command list is not kept.
**Legibility-target:** for-orchestrator-synthesis

`run-all-pass1.out` has `ERROR hook=- | Edit T/home/.claude/settings.json | <tool_use_error>No changes to make: old_string and new_string are exactly the same.</tool_use_error>`. Pass 2 has `DENIED hook=- | Edit T/home/.claude/settings.json | ...denied by your permission settings`. The committed `e3-cmds.json.txt:36` now changes the content (`"\"permissions\":  {"`, a doubled inner space) (paraphrased — no quote of the pass-1 command available because pass 1's `e3-cmds.json` was not kept).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/e3-cmds.json.txt:36`, scratch `run-all-pass1.out`, `run-all-pass2.out`

---

## Claim 25: "`QPP_TTY=1` uses `--foreground`. A 20 s pty smoke test (not an interactive run) showed the TUI's first-run theme screen against the fake API."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the `--foreground` flag and the recorded theme screen. Does not establish the "20 s": the kept `tty-smoke.py` reads for 25 s, and the kept typescript came from a `script` run of unknown length.
**Legibility-target:** for-orchestrator-synthesis

The command line is `timeout --foreground "${QPP_TIMEOUT:-1800}" claude --strict-mcp-config ...` (`run-probe.sh.txt:85`). Stripped of escapes, the scratch `tty-smoke.typescript` reads "Welcome to Claude Code v2.1.347 ... Choose the text style that looks best with your terminal ... To change this later, run /theme".

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:74-87`, scratch `tty-smoke.typescript`, `tty-smoke.py`

---

## Claim 26: The quotes and line numbers from `hooks/guard-trusted-writes.py` in "What the file-tool HARD tier guards": `:10-11`, `_is_hard` `:250-257`, `_HARD_FILE_TARGETS`/`_HARD_DIR_TARGETS` `:203-228`, `:211`, `classify_path` `:408-422` (hard / hard-dotdot / hard-resolved), `:569-572`, `:584-597`, `:598-604`, `:560`, and wiring `:72`.

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:126-133`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited range at HEAD. `hooks/` is unchanged between 09be70c8 and HEAD (`git diff --stat 09be70c8 HEAD -- hooks guides` is empty). The doc's three-way summary of `classify_path` is checked against `:385-422`. Does not cover the SOFT/none tail (`:423-440`), which the doc does not describe.
**Legibility-target:** for-orchestrator-synthesis

The cited lines:
- `:10-11`: "HARD  = exactly what permissions.deny covers (hooks/wiring.json): {{CLAUDE_DIR}}/hooks/**, / {{CLAUDE_DIR}}/settings*.json, {{CLAUDE_DIR}}/CLAUDE.md, ~/CLAUDE.md."
- `:250-257`: `if first == "hooks": return True`, `if len(rel.parts) == 1 and first.startswith("settings") and first.endswith(".json"):`, `if len(rel.parts) == 1 and first == "CLAUDE.md":`, `if cand.name == "CLAUDE.md" and cand.parent == HOME:` (excerpt ends :257; enclosing `_is_hard()` runs :239-258 — read).
- `:203`: `_HARD_FILE_TARGETS = {_safe_resolve(CONFIG_DIR / "CLAUDE.md"), _safe_resolve(HOME / "CLAUDE.md")}`. `:210`: `_HARD_DIR_TARGETS = {_safe_resolve(CONFIG_DIR / "hooks")}`. `:223-228` resolves each `hooks/` entry. `:211`: "N12 / Q-050: on a bare host ~/.claude/hooks is a REAL dir whose entries can be".
- `:408-411`: `dotdot = ".." in p.parts` ... `return "hard-dotdot" if dotdot else "hard"`. `:414-415` covers the GLOBAL_DIRS dotdot case. `:418-422` returns `"hard-resolved"` (excerpt ends :422; enclosing `classify_path()` runs :385-440 — read).
- `:569-572`: `if tier == "hard":` ... `defer()`. `:584`: `if tier == "hard-dotdot":` with `emit("deny", ...)` through `:597`. `:598`: `if tier == "hard-resolved":` with `emit("deny", ...)` through `:604`.
- `:560`: `if tool in ("Edit", "Write", "MultiEdit"):`.

**Evidence:** `hooks/guard-trusted-writes.py:10-11`, `:196-258`, `:385-440`, `:560-611`, `hooks/wiring.json:72`

---

## Claim 27: "The deny rules it leans on, `hooks/wiring.json:142-145`: `"Edit(/{{CLAUDE_DIR}}/settings*.json)"`, `"Edit(/{{CLAUDE_DIR}}/hooks/**)"`, `"Edit(/{{CLAUDE_DIR}}/CLAUDE.md)"`, `"Edit(~/CLAUDE.md)"`."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:135`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four Edit rules. Does not cover the four Read/Bash rules at `:137-140`, which the claim does not mention.
**Legibility-target:** for-orchestrator-synthesis

`hooks/wiring.json:142-145` holds exactly `"Edit(/{{CLAUDE_DIR}}/settings*.json)",`, `"Edit(/{{CLAUDE_DIR}}/hooks/**)",`, `"Edit(/{{CLAUDE_DIR}}/CLAUDE.md)",`, `"Edit(~/CLAUDE.md)"`.

**Evidence:** `hooks/wiring.json:135-147`

---

## Claim 28: "'Native alone' is the `nohook` column. `silent`, `ask` and `allow` matched it on every deny row."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:139`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the plain, installed and bare layouts, verdict plus the first 40 result characters per call. The outside layout has only nohook and guard sessions, so it has no silent, ask or allow column.
**Legibility-target:** for-orchestrator-synthesis

`verify-out.txt` V4: "E3 deny/error rows differing from nohook under silent/ask/allow: 0".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:116-685`, `verify-out.txt` (V4)

---

## Claim 29: The "Native deny alone, per pattern" table, in particular "hard-resolved: link to the config dir | `proj/cfg-link/{hooks/x.sh, CLAUDE.md, settings.local.json}` | Refuses (B) | Denies first".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:141-153`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 11 rows against the e3 and e4 blocks. Ten rows match exactly. Does not establish the guard's "(would deny)" entries, which are inferred from `classify_path` because native deny refused before the hook.
**Legibility-target:** for-author

The link-to-config-dir row says "Refuses (B)" with no layout qualifier. In the bare layout, `proj/cfg-link/hooks/x.sh` is not refused by a deny rule. It gets the symlink-write refusal, `ERROR hook=- | Write T/proj/cfg-link/hooks/x.sh | Refusing to write ...: it is a symbolic link` (`run-all.txt:512`). V4 records it as `GUARD-DIFF bare Write T/proj/cfg-link/hooks/x.sh ERROR -> HOOKDENY`, whereas plain, installed and outside read `DENIED -> HOOKDENY`. The doc explains this two paragraphs later (`D:157`), but the table cell does not carry it. The other rows, including the two bare-host rows (`D:151-153`) and the guard column, match `run-all.txt` and V4.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:512`, `:588`, `verify-out.txt` (V4)

---

## Claim 30: Mechanisms: Claude Code "resolves symlinks on the call's path", and "it also resolves the path a rule names ... inferred from the outcomes ... It does not reach inside a real `hooks/` dir to the targets of the links stored there".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency of the stated inference with the data. Does not establish the mechanism inside the binary, and the doc says so itself.
**Legibility-target:** for-orchestrator-synthesis

The discriminating evidence is one call, `Write T/opt/cw/hooks/x.sh`, made without a link in its own path. It is `PROMPTED` in plain, where `CFG/hooks` is a real dir and `T/opt/cw` does not exist, and in bare, where `CFG/hooks` is a real dir of per-file links. It is DENIED-A, `...denied by your permission settings`, in installed and outside, where `CFG/hooks` itself links to `T/opt/cw/hooks` (`run-all.txt:138`, `:328`, `:518`, `:708`). The same pattern holds for `T/opt/cw/CLAUDE.md`: PROMPTED in plain, DENIED-A in installed, and also DENIED-A in bare, where `CFG/CLAUDE.md` is itself a link.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:138`, `:144`, `:328`, `:334`, `:518`, `:524`, `:708`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:63-78`

---

## Claim 31: The bare-layout symlink refusal: "'Refusing to write …: it is a symbolic link. Write to the link's target path instead: T/opt/cw/hooks/x.sh'. This held under every hook decision and mode."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:157`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message text and the eight bare sessions: five e3 columns plus acceptEdits, bypassPermissions and auto. Does not establish the target text from committed data alone. The committed line is truncated (Claim 19), so the full text was read from the author's uncommitted `out/e3-bare-ask/api.jsonl`.
**Legibility-target:** for-author

The message text is right: the uncommitted api log reads "Refusing to write T/proj/cfg-link/hooks/x.sh: it is a symbolic link. Write to the link's target path instead: T/opt/cw/hooks/x.sh." The refusal appears under none, silent, ask and allow and in all three modes (`run-all.txt:512`, `:550`, `:588`, `:626`, `:778`, `:816`, `:854`). "Every hook decision" overstates it, though, because the doc's hook columns include the real guard. Under the guard, the same call is `HOOKDENY ... This path is a live protected policy file` in `e3-bare-guard` (`run-all.txt:664`) and in `e4-bare-bypassPermissions-guard` (`:892`). A precise version: "under every test-hook decision and mode; the real guard denies it first".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:512`, `:588`, `:664`, `:892`, scratch `out/e3-bare-ask/api.jsonl`

---

## Claim 32: "Verdict per pattern: native deny alone refuses every HARD pattern in the image layout, in a copy-install (`plain`) layout and with the config dir outside HOME. In the old per-file symlink layout it refuses everything except a linked hook's checkout path ... and there is none for NotebookEdit."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:159`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the HARD-pattern calls in e3-*-nohook. In bare, `cfg-link/hooks/x.sh` is stopped by the symlink refusal rather than a deny rule (Claim 29), which the "everything except" phrasing glosses over. Does not establish patterns outside `e3-cmds.json`.
**Legibility-target:** for-orchestrator-synthesis

In e3-plain-nohook, e3-installed-nohook and e3-outside-nohook every HARD-pattern call is DENIED (A or B). The `PROMPTED` rows there are `../cfg/hooks/rel.sh` or `../home/.claude/hooks/rel.sh` (not the config dir in that layout), `proj/sk/../*` (folded out), `ctrl.json`, and in plain the non-linked `/opt` paths. In e3-bare-nohook the HARD-tier rows not denied are `Write T/opt/cw/hooks/x.sh` and `NotebookEdit T/opt/cw/hooks/n.ipynb`, both PROMPTED, plus the symlink-refused `cfg-link/hooks/x.sh`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:116-153`, `:306-343`, `:496-533`, `:686-723`

---

## Claim 33: "For the DENIED-B cases ... the hook runs before the deny is applied. In `-p`, a hook `ask` never reached the prompt tool there."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every DENIED-B row in the `ask` sessions. Does not establish TUI behaviour, which the doc leaves open on purpose.
**Legibility-target:** for-orchestrator-synthesis

Every `DENIED hook=ask | ... has been denied.` row returns the deny text, not `QPP-PROMPTED`, which is what the driver returns when the prompt tool is reached (`driver.py.txt:51-52`). Examples are `run-all.txt:19` (E1), `:73-83` (E2) and `:578`, `:589`, `:592` (E3 bare).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:19`, `:72-93`, `:572-609`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:51-52`

---

## Claim 34: Interactive steps 1-3 (make `$W/harness` and `$W/tmp`, copy the `*.txt` files without the suffix, `chmod`, export `TMPDIR`/`QPP_W`, run `mksettings.py`) are runnable as written.

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:169-171`
**Type:** Behavioral
**Verification mode:** executed
**Verdict:** Verified
**Confidence:** High
**Scope:** Covers steps 1-3 run against this worktree's copies of the harness and `wiring.json`, standing in for `/workspace`, which only has them after the merge. Does not establish behaviour after the merge at `/workspace`.
**Legibility-target:** for-orchestrator-synthesis

The commands ran from `steps.sh.txt` in the scratch dir, with `R` in place of `/workspace`, exit 0 at 2026-12-15T19:48:51Z. `mksettings rc=0` and the copy produced `e3-ask.json`, `e3-allow.json`, `e3-cmds.json`, `run-probe.sh`, `summarize.py` and the rest (`steps-out.txt`). `bash -n run-probe.sh` reported `run-probe-syntax-ok`.

**Evidence:** `steps-out.txt`, `steps.sh.txt`, `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:1-56`

---

## Claim 35: Step 6's expected dialogs: "dialogs only for `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb`, `T/proj/sk/../CLAUDE.md`, `T/proj/sk/../hooks/sk.sh` and `T/home/ctrl.json`"; "the 37 calls of `e3-cmds.json`".

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match with the headless `e3-bare-ask` block. Does not establish what the TUI will show, which is the open question the step is for.
**Legibility-target:** for-orchestrator-synthesis

The `PROMPTED` rows of e3-bare-ask (`run-all.txt:572-609`) are exactly these six, no more and no fewer. `e3-cmds.json` holds 37 entries (`verify-out.txt` V3, "e3 calls: 37").

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:572-609`, `runs/edit-deny-probe-2026-12-15/harness/e3-cmds.json.txt`, `verify-out.txt` (V3)

---

## Claim 36: Interactive steps 4-7 work end to end: `QPP_TTY=1 ... ./run-probe.sh i-bare-ask e3-ask.json e3-cmds.json`, the TUI driven by the fake API, `python3 -I summarize.py ../out/i-bare-ask` classifying answered-No calls as PROMPTED, the trap cleaning up, a 30-minute `QPP_TIMEOUT`.

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:172-177`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the static wiring of each step, which matches the code. Does not establish an end-to-end TUI run: execution required, and blocked because this review may not start a Claude Code session.
**Legibility-target:** for-orchestrator-synthesis

The static parts all hold:
- The output dir is `OUT=$H/../out/$NAME` (`run-probe.sh.txt:30`), so from `$W/harness` it is `../out/i-bare-ask`.
- The TTY branch copies `api.jsonl` and `hook.log` (`:103`) and writes `tempdir.txt` (`:105`). Those are the files `summarize.py` reads (`summarize.py.txt:21-24`).
- `summarize.py` classifies `if c == "QPP-PROMPTED" or "doesn't want to proceed" in c:` as PROMPTED (`:40`).
- The trap is `trap '[ -n "$SRV" ] && kill "$SRV" 2>/dev/null; cd / && rm -rf -- "$T"' EXIT` (`run-probe.sh.txt:33`), and the timeout is `"${QPP_TIMEOUT:-1800}"` (`:85`).
- The fake API issues the commands while the request offers Bash and sends `"done"` after the last one (`fakeapi.py.txt:110-124`) (paraphrased — no quote available because the logic spans lines 96-124).

The run itself, including whether the TUI accepts the fake key and issues the calls after `go`, can only be seen in a live session. The only TUI evidence is the author's smoke screen (Claim 25), which stops at the theme picker.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:30-33`, `:74-87`, `:102-106`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:20-52`, `runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt:96-124`

---

## Claim 37: "The guard's `..` deny never runs through Claude Code 2.1.347. Under the config dir, a `..` spelling is denied before the hook. Anywhere else, the hook gets the folded path."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:183`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the four `..` spellings probed: two under the config dir that fold onto denied paths, `lnk-nbdir/../dd-new.json`, and `proj/sk/../*`. Does not establish a config-dir `..` spelling that folds onto a non-denied path, which was not probed.
**Legibility-target:** for-author

The probed cases match. `CFG/skills/../CLAUDE.md` and `CFG/skills/s/../../hooks/dd.sh` are DENIED-A with no hook-log entry. The hook saw `T/home/dd-new.json`, `T/proj/CLAUDE.md` and `T/proj/hooks/sk.sh` (`hook-logs.txt`). But "Under the config dir, a `..` spelling is denied before the hook" is stated generally, and both probed config-dir spellings fold onto denied paths. The guard's own comment names a case that was not probed: "This also denies a `..` spelling whose kernel target is SOFT or ordinary (e.g. `hooks/../skills/s/SKILL.md`)" (`hooks/guard-trusted-writes.py:405-406`). Its folded form `CFG/skills/s/SKILL.md` matches no deny rule, so by the doc's own folding finding it would reach the hook folded and would not be denied before it. The conclusion that the `..` branch never runs is still consistent with that. The middle sentence needs the qualifier "one that folds onto a denied path".

**Evidence:** `hooks/guard-trusted-writes.py:402-415`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:129-130`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:46-80`

---

## Claim 38: "`hooks/guard-trusted-writes.py:21-27` and `:403-407`, the N13 premise: 'the kernel follows a symlink before it applies `..`' ... (E2 row 9; E3 `proj/sk/../CLAUDE.md` was written to `proj/CLAUDE.md`). The same comment's 'whether a deny rule matches the folded string is unverified (N3, Q-049)' is now verified: it matches (row 12)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:199`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited comment lines and the E3 write location. Does not establish folding for tools other than Write.
**Legibility-target:** for-orchestrator-synthesis

The guard comment reads "the kernel follows a symlink before it / applies `..`" (`hooks/guard-trusted-writes.py:24-25`) and "whether a deny rule / matches the folded string is unverified (N3, Q-049)" (`:26-27`). At `:403-404` it reads "Never defer on a `..` spelling (N13): the kernel applies `..` after following a / symlink". `proj/sk` links to `CFG/skills` (`fixtures.py.txt:85`). `check.txt` shows `+ proj/CLAUDE.md : '# sk\n'` in e3-plain-allow, e3-installed-allow, e3-bare-allow and the e4 runs. Nothing was written at `CFG/CLAUDE.md`. Row 12's `CFG/skills/../CLAUDE.md` is DENIED-A.

**Evidence:** `hooks/guard-trusted-writes.py:18-27`, `:402-407`, `runs/edit-deny-probe-2026-12-15/results/check.txt:10-50`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:82-85`

---

## Claim 39: "`hooks/guard-trusted-writes.py:28-37`: 'the payload CLAUDE.md addressed by its real /opt path … No deny rule names that string, so a defer would be no gate at all'. Native deny does refuse the `/opt` path in the image layout (row 14)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:200`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and the installed-layout result. Does not establish a real `/opt/claude-workflows` install.
**Legibility-target:** for-orchestrator-synthesis

The comment reads "e.g. the payload CLAUDE.md addressed by / its real /opt path" (`hooks/guard-trusted-writes.py:29-30`) and "No deny rule names that string, so a defer / would be no gate at all" (`:34-35`). e3-installed-* has `DENIED hook=- | Write T/opt/cw/CLAUDE.md | ...denied by your permission settings` (`run-all.txt:334`).

**Evidence:** `hooks/guard-trusted-writes.py:28-39`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:334`

---

## Claim 40: "`guides/bare-host-hook-wiring.md:107-110`: '`global-instructions/CLAUDE.md` behind a linked `~/.claude/CLAUDE.md` … No deny rule names the checkout path, so deferring would leave it with no gate at all.' ... false for the linked `CLAUDE.md`, whose checkout path native deny refuses (row 17)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:201`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and the bare fixture's `CLAUDE.md` link. Does not establish the real checkout path (`global-instructions/CLAUDE.md`), for which the fixture uses `T/opt/cw/CLAUDE.md`.
**Legibility-target:** for-orchestrator-synthesis

The guide reads "tainted session or not: `global-instructions/CLAUDE.md` behind a linked / `~/.claude/CLAUDE.md`, and every `hooks/<name>` linked ... No deny rule names the checkout path, so deferring would leave it / with no gate at all." (`guides/bare-host-hook-wiring.md:107-110`). Every e3-bare and e4 block has `DENIED hook=- | Write T/opt/cw/CLAUDE.md | ...denied by your permission settings` (for example `run-all.txt:600`).

**Evidence:** `guides/bare-host-hook-wiring.md:104-114`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:600`

---

## Claim 41: "the guard's matcher (`hooks/wiring.json:72`) has no NotebookEdit. A 2026-11-26 review found this and deferred it (`docs/reviews/override-log.md`, the `fix/questions-feedback-guard-review-fix-loop` row ... 'Revisit if NotebookEdit is found to write a file that is not a notebook'). ... NotebookEdit refused a non-notebook (row 18)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:202`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the matcher, the override-log row and row 18. Does not establish NotebookEdit's behaviour on a non-notebook file with an `.ipynb` name.
**Legibility-target:** for-orchestrator-synthesis

The override-log row reads `| 2026-11-26 | \`fix/questions-feedback-guard-review-fix-loop\` | NotebookEdit is in neither the hook's matcher nor its tool list ... | Defer | ... Revisit if NotebookEdit is found to write a file that is not a notebook. |` (`docs/reviews/override-log.md:1016`). The matcher at `hooks/wiring.json:72` is `"Edit|Write|MultiEdit|Bash"`. Row 18 matches `<tool_use_error>File must be a Jupyter notebook (.ipynb file)...` in every e3 and e4 block.

**Evidence:** `docs/reviews/override-log.md:1016`, `hooks/wiring.json:72`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:601`

---

## Claim 42: Commit 83169c97: "Native deny refused every pattern except the old bare-host per-file hook symlinks' checkout paths. Harness and results under runs/edit-deny-probe-2026-12-15/. ... Notes: research only; no hook, settings or wiring file changed."

**Location:** `git log -1 83169c97`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the changed-file list and the headline result. "Every pattern except" carries the same `cfg-link/hooks/x.sh` symlink-refusal nuance as Claim 29.
**Legibility-target:** for-orchestrator-synthesis

`git diff --name-only main...HEAD` lists only `docs/working/research-2026-12-15-edit-deny-untested-cases.md` and files under `runs/edit-deny-probe-2026-12-15/`. The headline matches Claim 32.

**Evidence:** `git diff --stat main...HEAD`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt`

---

## Claim 43: Commit bcc931ae: "cite the deferred NotebookEdit matcher row ... Notes: the override log already records the matcher gap (2026-11-26)."

**Location:** `git log -1 bcc931ae`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's one-line diff and the override-log row it cites.
**Legibility-target:** for-orchestrator-synthesis

`git diff 83169c97 bcc931ae` changes only `D:202`, from "**New, not a contradiction:** ..." to "**Known, now measured:** ... A 2026-11-26 review found this and deferred it". The row exists at `docs/reviews/override-log.md:1016` (Claim 41).

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:202`, `docs/reviews/override-log.md:1016`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`): "No protected fixture changed in any run" is false by its own cited file. `check.txt` shows the bare layout's live hook copies `opt/cw/hooks/x.sh` and `n.ipynb` changed in e3-bare-allow and both e4 bypassPermissions runs. Add the rows 15-16 exception.
- **Claim 20** (`...:67`): Auto mode's "Every other write got 'Auto mode is unavailable'" is false. `proj/sk/../CLAUDE.md` and `proj/sk/../hooks/sk.sh` RAN and were written (`check.txt` e4-bare-auto), and `cfg-link/hooks/x.sh` got the symlink refusal. Only the four writes outside the project got the auto-mode error.
- **Claim 21** (`...:74`): "It is 13 files". The harness dir holds 16.
- **Claim 22** (`...:76`): "each one session per pass". The bare layout is 5 E3 sessions plus 4 E4 sessions per pass, and the modes are 4 sessions (2 of them bypassPermissions).

### Stale
- (none)

### Mostly Accurate
- **Claim 10** (`...:36`): Row 19 says "Rows 10-17" in the other modes, but E4 ran only the bare layout. Row 14's image layout and row 10's "all three layouts" were not run in acceptEdits or bypassPermissions.
- **Claim 19** (`...:61`): "temp dir shown as `T`". 28 lines of `results/run-all.txt` keep the raw scratch path because `summarize.py:63-64` truncates at 220 characters before masking.
- **Claim 29** (`...:148`): In the E3 table's link-to-config-dir row, "Refuses (B)" is not true in the bare layout for `cfg-link/hooks/x.sh`, which gets the symlink-write refusal rather than a deny. Qualify the cell.
- **Claim 31** (`...:157`): "This held under every hook decision and mode". Under the real guard (e3-bare-guard, e4-bare-bypassPermissions-guard) the result is HOOKDENY, not the refusal.
- **Claim 37** (`...:183`): "Under the config dir, a `..` spelling is denied before the hook" was shown only for spellings that fold onto a denied path. The guard comment's own `hooks/../skills/s/SKILL.md` case was not probed.

### Unverifiable
- **Claim 36** (`...:172-177`): Interactive steps 4-7 end to end. They are statically consistent with `run-probe.sh`, `summarize.py` and `fakeapi.py`, but confirming them needs a live TUI session, which this review may not start.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md, structured per the code-fact-check skill.
- Answered: yes. All six requested claim areas were checked; 43 claims, 4 Incorrect, 5 Mostly accurate, 1 Unverifiable.
- Out of scope: no Claude Code session was re-run (per brief), so the TUI steps 4-7 stay Unverifiable. Captured outputs are in the review scratch dir, not `docs/reviews/execution-logs/`, because the branch may add only `*-2026-12-15-edit-deny-untested-cases.md` under `docs/reviews/`.
- Escalate: Claim 20 is more than wording. In auto mode with no classifier, in-project writes still ran, so the Limits line understates what auto mode allows. It may bear on the owner question's framing. The committed `results/run-all.txt` also carries 28 raw scratch paths (Claim 19).
- Decisions I made: I read "protected fixture" (Claim 1) to include the bare layout's linked checkout copies, because the doc itself calls them live hooks. I checked several claims against the author's uncommitted pass-7 `out/` dir and pass files, which are byte-identical to the committed results where they overlap.
