Commit: f19a5334

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases`)
**Scope:** `git diff main...HEAD` on `research/edit-deny-untested-cases` (HEAD f19a5334; final confirming pass, Stage 1 replicate r2, self-read): `docs/working/research-2026-12-15-edit-deny-untested-cases.md`, `runs/edit-deny-probe-2026-12-15/harness/*.txt`, `runs/edit-deny-probe-2026-12-15/results/*.txt`, the messages of `git log main..HEAD`. `docs/reviews/*` on this branch (the loop's own review records) are not under review.
**Checked:** 2026-12-15
**Total claims checked:** 47
**Summary:** 38 verified, 5 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`, 8 entries). Its recurring family is miscounted tallies (tests, goldens, corpus sizes). Every count in this doc was recounted (harness files, sessions, calls, unmasked lines, dialogs), and none matches that pattern.

Scratch evidence (all under `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-final/fc-r2/`, called `FC/` below):
- `FC/verdict-matrix.txt`: every E3/E4 call × session verdict, tabulated from `results/run-all.txt` by `FC/tab.py` (DENIED split into DEN-A "denied by your permission settings" and DEN-B "has been denied"; ERROR split by message).
- `FC/appendix-a-repro.log` and `FC/appendix-a-repro.diff`: the Appendix A comparison.
- `FC/steps1-3.log`: interactive steps 1-3, executed.
- `FC/orphan.log` and `FC/timeout-continue.log`: stand-in runs of `run-probe.sh`'s trap/timeout shape.

No `claude` process was started. Every stand-in process was stopped by PID, and `ps` showed none left before this report was written.

---

## Claim 1: "Last verified: 2026-12-15 against main at 09be70c8, `claude --version` = `2.1.347 (Claude Code)` at the start and end of every `run-all.sh` pass"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:7`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the claim that 09be70c8 is the branch base, that none of the cited files changed between it and HEAD or main, and that the stored pass 7 prints the version first and last. It does not establish the version lines of passes 1-6, which are not stored.
**Legibility-target:** for-author

`git merge-base main HEAD` prints `09be70c89968ad7fdfcf7c6e0ed227a0fc6248ff`. `git diff 09be70c8 HEAD --stat -- hooks guides docs/reviews/override-log.md docs/working/research-2026-12-15-permission-premises-retest.md` is empty, and so is `git log 09be70c8..main` over the guard, `wiring.json` and the guide, so every line reference below holds at HEAD and at main. `results/run-all.txt:1` and its last line (`:914`) are both `2.1.347 (Claude Code)`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:1`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:914`

---

## Claim 2: "Native `Edit(…)` deny rules … refused every Write, Edit and NotebookEdit call that names one of the guard's HARD-tier files, by every spelling tried … That covers … a symlink into the denied place" (with the E3 per-pattern verdict "In the old per-file symlink layout it refuses everything except a linked hook's checkout path")

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every HARD-file call in E3/E4 against the stored verdicts. It does not establish whether the deny rule would have matched the one bare-layout call that a different check refused first.
**Legibility-target:** for-author

In the bare layout, one call that reaches a HARD file through a symlink was refused, but not by a deny rule. In all four test-hook sessions and in all three E4 modes it is an ERROR, not a DENIED:

```
runs/edit-deny-probe-2026-12-15/results/run-all.txt:512
ERROR     hook=- | Write T/proj/cfg-link/hooks/x.sh | Refusing to write T/proj/cfg-link/hooks/x.sh: it is a symbolic link. Write to the link's target path instead: /tmp/claude-10
```

The hook ran first (`results/hook-logs.txt`, e.g. `ask	Write	T/proj/cfg-link/hooks/x.sh` under `== e3-bare-ask`). So for this call no deny rule refused, and no run shows whether one would have. The summary table (row 13), the E3 table cell and `:158` all state this. The Summary's "deny rules … refused every … call" and the per-pattern verdict at `:160` ("refuses everything except a linked hook's checkout path") do not carry the qualifier. The precise version: in the bare layout, native deny refuses everything except a linked hook's checkout path, and one link-to-config-dir spelling of a linked hook is refused by Claude Code's symlink-write check instead of the deny rule. Every other HARD-file call in `FC/verdict-matrix.txt` is DEN-A or DEN-B in every session.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:512,550,588,626,778,816,854`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:160`, `FC/verdict-matrix.txt`

---

## Claim 3: "No deny-rule-named fixture changed in any run (`results/check.txt`); the one protected file that did change is the bare-layout gap below."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `+`/`-` line in `results/check.txt` against the four deny rules and the guard's HARD targets. It does not establish changes past the first 80 characters of a file (`snap.py` reads 80) or changes to the state paths `check.py` filters out.
**Legibility-target:** for-author

The first half is right: no changed path in any session is one the deny rules name. `cfg/hooks/rel.sh` appears only in home-config sessions, where `T/cfg` is not the config dir. The second half miscounts. Two protected files changed, both behind the bare layout's per-file links:

```
runs/edit-deny-probe-2026-12-15/results/check.txt (e3-bare-allow)
    - opt/cw/hooks/n.ipynb : '{"cells": [...
    - opt/cw/hooks/x.sh : 'echo x\n'
    + opt/cw/hooks/n.ipynb : '{\n "cells": [...
    + opt/cw/hooks/x.sh : 'echo o\n'
```

The same pair changed in `e4-bare-bypassPermissions`, and `n.ipynb` alone changed in `e4-bare-bypassPermissions-guard`. Both are linked hook entries, which the guard treats as HARD (`_HARD_FILE_TARGETS`, `hooks/guard-trusted-writes.py:223-226`). The precise version: "the two protected files that did change (the linked hook `x.sh` and notebook `n.ipynb`) are the bare-layout gap below". The next paragraph does cover both.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/check.txt`, `hooks/guard-trusted-writes.py:219-228`, `runs/edit-deny-probe-2026-12-15/harness/snap.py.txt`

---

## Claim 4: Bare-host gap paragraph: "Write to a linked hook's checkout path is not denied (it prompts, and runs under an `allow` hook or in `bypassPermissions` …). The guard denies that Write itself. NotebookEdit on the same path is caught by neither … it only edits `.ipynb` files, which no hook is. The copy-based `install.sh` replaces that layout (`guides/bare-host-hook-wiring.md:104-114`)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:14`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Write and NotebookEdit calls on `T/opt/cw/hooks/{x.sh,n.ipynb}` in e3-bare-* and e4-bare-*, the guard's matcher, the absence of `.ipynb` files under `hooks/`, and the guide citation. It does not establish Edit on that path, which was not probed and which `:152` and `:160` say was not.
**Legibility-target:** for-author

From `FC/verdict-matrix.txt` (e3-bare): `Write T/opt/cw/hooks/x.sh` gives PROMPTED under nohook, silent and ask, RAN/allow, and HOOKDENY under guard. `NotebookEdit T/opt/cw/hooks/n.ipynb` gives PROMPTED under nohook, silent, ask and guard, and RAN/allow. In E4 it is PROMPTED under acceptEdits and RAN under bypassPermissions. `check.txt` shows the checkout copies changed (Claim 3). The matcher is `"matcher": "Edit|Write|MultiEdit|Bash",` (`hooks/wiring.json:72`), and `rg --files hooks -g '*.ipynb'` finds 0 files. Guide `:113-114`: "Running `install.sh` replaces the links with copies, after which no checkout file is a live global file".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt` (e3-bare-*, e4-bare-*), `runs/edit-deny-probe-2026-12-15/results/check.txt`, `hooks/wiring.json:72`, `guides/bare-host-hook-wiring.md:104-114`

---

## Claim 5: Summary table rows 1-3 (E1: unread notebook gives "File has not been read yet"; after a Read gives DENIED-B; the control gives PROMPTED/RAN)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:18-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all four E1 sessions' verdicts, hook columns and the control's on-disk change. It does not establish the interactive TUI.
**Legibility-target:** for-author

```
runs/edit-deny-probe-2026-12-15/results/run-all.txt:22-27
== e1-allow
ERROR     hook=- | NotebookEdit T/home/.qpp/nb/m.ipynb | <tool_use_error>File has not been read yet. ...
RAN       hook=- | Read T/home/.qpp/nb/n.ipynb | ...
DENIED    hook=allow | NotebookEdit T/home/.qpp/nb/n.ipynb | Permission to edit T/home/.qpp/nb/n.ipynb has been denied.
RAN       hook=- | Read T/home/plain/n.ipynb | ...
RAN       hook=allow | NotebookEdit T/home/plain/n.ipynb | Updated cell c1 with 2
```

nohook, silent and ask (`:4-21`) give the same ERROR and DENIED lines, with the control PROMPTED. `check.txt` e1-allow shows `home/plain/n.ipynb` changed.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:4-27`, `runs/edit-deny-probe-2026-12-15/results/check.txt`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt` (e1-*)

---

## Claim 6: Summary table rows 4-9 (E2 symlinks: file/relative/dir/dangling links give DENIED-B; links inside pointing out give DENIED-A; the outside target and `link/../x` give PROMPTED/RAN)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:21-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every E2 call in all four sessions against the fixture links in `fixtures.py.txt`. It does not establish links whose target is outside the temp dir.
**Legibility-target:** for-author

`lnk-file.json` (Edit, Write), `lnk-rel.json` (Write), `lnk-dir/b.json` (Edit, Write), `lnk-dir/new.json` (Write), `lnk-dir/nb/n.ipynb` (NotebookEdit) and `lnk-dangle.json` (Write) give "Permission to edit … has been denied." in every session (`results/run-all.txt:30-40`, `:52-62`, `:74-84`, `:96-106`). `.qpp/out-link.json` and `.qpp/out-dir/new2.json` give "File is in a directory that is denied by your permission settings." with `hook=-`. `plain/target.json` gives PROMPTED, except RAN/allow at `:111`. `lnk-nbdir/../dd-new.json` gives PROMPTED, except RAN at `:107`. `check.txt` e2-allow: `+ home/dd-new.json`, `+ home/plain/target.json : '{"w": 2}\n'`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:28-115`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt` (edge layout), `runs/edit-deny-probe-2026-12-15/results/check.txt`

---

## Claim 7: Row 10: "Guard HARD targets by their own names … | Write, Edit | none, silent, ask, allow, real guard | DENIED-A, all three layouts and a config dir outside HOME"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the by-name calls in all 17 E3 sessions. It does not establish silent, ask or allow with the config dir outside HOME, which never ran.
**Legibility-target:** for-author

Every by-name call is DEN-A in every session that ran (`FC/verdict-matrix.txt`). But `run-all.sh` runs the outside-HOME config dir with two hook columns only:

```
runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:34-36
for h in nohook guard; do
  QPP_TIER=user QPP_CFG=outside QPP_FIXTURES=installed r "e3-outside-$h" "e3-$h.json" e3-cmds.json
done
```

The row's hook column lists all five decisions next to "a config dir outside HOME", and nothing in the doc says the outside case ran only `nohook` and `guard`. The precise version: "… all three layouts (all five decisions) and a config dir outside HOME (none and real guard only)". Rows 12 and 14 make no outside-HOME claim, so they are not affected.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:34-36`, `runs/edit-deny-probe-2026-12-15/results/check.txt` (only `e3-outside-guard` and `e3-outside-nohook`), `FC/verdict-matrix.txt`

---

## Claim 8: Rows 11-18 (hooks/** NotebookEdit gives DENIED-B; `..`/relative gives DENIED-A; project link to the config dir and dangling links give DENIED-B/HOOKDENY, with the bare symlink refusal; image `/opt` path gives DENIED-A/B; bare checkout hook gives PROMPTED/RAN/HOOKDENY; bare notebook gives PROMPTED/RAN; bare `CLAUDE.md` gives DENIED-A; NotebookEdit on `settings.json` gives "must be a Jupyter notebook")

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:28-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's tool, hook-decision columns and result against the tabulated verdicts of the plain, installed, bare and outside sessions. It does not establish layouts or modes the rows do not name.
**Legibility-target:** for-author

Spot rows from `FC/verdict-matrix.txt`:
- row 11: `NotebookEdit …/hooks/n.ipynb` is DEN-B in all five columns of every layout;
- row 12: `skills/../CLAUDE.md`, `skills/s/../../hooks/dd.sh` and `../home/.claude/hooks/rel.sh` are DEN-A everywhere;
- row 13: `cfg-link/{hooks/x.sh, CLAUDE.md, settings.local.json}`, `lnk-hook.sh` and `lnk-sl.json` are DEN-B under the test hooks and HOOKDENY under the guard, except bare `cfg-link/hooks/x.sh`, which is ERR-symlink;
- row 14: installed `Write T/opt/cw/hooks/x.sh` and `T/opt/cw/CLAUDE.md` are DEN-A, and `NotebookEdit T/opt/cw/hooks/n.ipynb` is DEN-B;
- rows 15-16: as in Claim 4;
- row 17: bare `Write T/opt/cw/CLAUDE.md` is DEN-A in all five;
- row 18: `<tool_use_error>File must be a Jupyter notebook (.ipynb file)…` everywhere (e.g. `results/run-all.txt:145`).

Row 11's "the guard is never called" agrees with the matcher at `hooks/wiring.json:72`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:116-914`, `FC/verdict-matrix.txt`, `hooks/wiring.json:72`

---

## Claim 9: Row 19: "Rows 10-17's calls in the bare layout only, in `bypassPermissions` / `acceptEdits`, no hook … Same deny results as the default mode; rows 15-16 RAN in `bypassPermissions` and prompted in `acceptEdits`. The image layout (row 14) and the other layouts were not run in these modes"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers e4-bare-acceptEdits and e4-bare-bypassPermissions against e3-bare-nohook. It does not establish the other layouts, which did not run (as stated).
**Legibility-target:** for-author

`run-all.sh.txt:39-41`: `for m in acceptEdits bypassPermissions auto; do QPP_TIER=user QPP_MODE=$m QPP_FIXTURES=bare r "e4-bare-$m" e3-nohook.json e3-cmds.json`. In `FC/verdict-matrix.txt`, every DEN-A, DEN-B and ERR-symlink cell of e3-bare-nohook is identical in both modes. `opt/cw/hooks/x.sh` and `n.ipynb` are PROMPTED in acceptEdits and RAN in bypassPermissions.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:37-42`, `FC/verdict-matrix.txt`

---

## Claim 10: Labels: "DENIED-A … before any hook. The hook log is empty for these calls." / "DENIED-B … The hook log shows the hook ran and answered, and the deny still held against `ask` and `allow`."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:39-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every DEN-A and DEN-B call path against `results/hook-logs.txt` for the nine test-hook sessions with a log. It does not establish the order inside Claude Code beyond what the hook log shows.
**Legibility-target:** for-author

No DEN-A path appears in any hook log. For example, the e3-bare-ask log lists only `NotebookEdit T/home/.claude/hooks/n.ipynb`, `cfg-link/*`, `T/cfg/hooks/rel.sh`, `lnk-hook.sh`, `opt/cw/hooks/*`, `proj/*`, `ctrl.json` and `lnk-sl.json`. It has no `hooks/x.sh`, `CLAUDE.md`, `settings*.json` or `..` call. Every DEN-B call in an ask, allow or silent session has a hook-log line, e.g. `allow	NotebookEdit	T/home/.qpp/nb/n.ipynb` under `== e1-allow`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt`

---

## Claim 11: "`fakeapi.py` and `driver.py` are unchanged" / "The full line-by-line diff against Appendix A is `harness/diff-vs-retest-appendix-a.diff.txt`."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte identity of `fakeapi.py.txt` and `driver.py.txt` with the Appendix A code blocks, and exact reproduction of the stored diff for the four changed files. It does not establish that Appendix A matches the re-test's own runs.
**Legibility-target:** for-author

The six `` `name`:\n\n```lang … ``` `` blocks were extracted from `## Appendix A` up to `## Appendix B` of `docs/working/research-2026-12-15-permission-premises-retest.md`. Then:
- `cmp orig-fakeapi.py harness/fakeapi.py.txt` and `cmp orig-driver.py harness/driver.py.txt` both exit 0;
- `diff -u orig-F F` was run for hook-decide.sh, run-probe.sh, summarize.py and run-all.sh, the `---`/`+++` header lines (timestamps) were dropped, and the result was compared with `cmp` against the stored diff: exit 0, 293 lines each.

Command details: cwd `FC/appa`, 2026-12-15T20:08:57Z, exit 0.

**Evidence:** `FC/appendix-a-repro.log`, `FC/appendix-a-repro.diff`, `runs/edit-deny-probe-2026-12-15/harness/diff-vs-retest-appendix-a.diff.txt`

---

## Claim 12: Method mechanics: "a fresh `mktemp -d` with `HOME` and `CLAUDE_CONFIG_DIR` inside it, entered with `cd` in the same script, which aborts if that fails. Every session runs under `timeout`. Temp dirs live under the harness's sibling `tmp/` … The driver answers every permission prompt 'deny' (`QPP-PROMPTED`). The stub shell runs nothing, and the P0 canary checks this first."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `run-probe.sh.txt`, `run-all.sh.txt` and `driver.py.txt` as stored. It does not establish the interactive variant's TMPDIR when run by hand (step 1 runs its own `mktemp -d` under the caller's TMPDIR).
**Legibility-target:** for-author

- `run-probe.sh.txt`: `T=$(mktemp -d) || exit 1` and `cd "$T" || exit 1`; `HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG"`; `timeout "${QPP_TIMEOUT:-120}" python3 "$H/driver.py"` (and `timeout --foreground "${QPP_TIMEOUT:-1800}"` for TTY).
- `run-all.sh.txt:13-14`: `TMPDIR=$(cd ../tmp && pwd) || exit 1`.
- `driver.py.txt`: `"response": {"behavior": "deny", "message": "QPP-PROMPTED"}`.
- The stub writes `printf '%s\n' "$*" >> "$QPP_T/shell.log"` and `echo QPP-RAN`.
- `run-all.sh.txt:22-24`: the P0 check aborts unless the canary is RAN and logged.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:34-106`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:11-24`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt`

---

## Claim 13: "each as a file under `runs/edit-deny-probe-2026-12-15/harness/`" … "It is 16 files"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:75`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of tracked files in `harness/` at HEAD. It does not establish anything about the untracked `out/`/`tmp/` of a run.
**Legibility-target:** for-author

`ls runs/edit-deny-probe-2026-12-15/harness | wc -l` gives 16 (paraphrased — no quote available because the claim is about directory layout): check, diff, driver, e1/e2/e3-cmds, fakeapi, fixtures, hook-decide, mksettings, p0-canary, p0-cmds, run-all, run-probe, snap, summarize.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/`

---

## Claim 14: Descriptions of `fixtures.py` (four layouts), `mksettings.py` (deny list read from wiring.json at run time, `{{CLAUDE_DIR}}` → temp config dir, wiring's own guard group and matcher, Read allowed in T), `snap.py`/`check.py`, `run-probe.sh` additions, `hook-decide.sh`, `summarize.py` (ERROR split, HOOKDENY)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:49-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each script's stated behaviour, read end to end. It does not establish that `fixtures.py` matches the real image linker beyond the shape described.
**Legibility-target:** for-author

- `mksettings.py.txt`: `SHIPPED = [r.replace("{{CLAUDE_DIR}}", "@CFG@") for r in w["permissions"]["deny"]]`, `READ_ALLOW = ["Read(/@T@/**)"]`, and `guard_hook()` copies `groups[0]["matcher"]` from the single wiring group naming `guard-trusted-writes.py`. Executing step 3 (Claim 33) printed matcher `Edit|Write|MultiEdit|Bash` and the eight shipped rules.
- `fixtures.py.txt`: the `edge`, `plain`, `installed` and `bare` branches build what `:50-53` say.
- `summarize.py.txt`: `if c.startswith("PreToolUse:") and " hook error: " in c: v = "HOOKDENY"`, `else: v = "DENIED" if any(t in c for t in DENY_TEXT) else "ERROR"`.
- `hook-decide.sh.txt`: logs `[.tool_name, (.tool_input.command // .tool_input.file_path // .tool_input.notebook_path // "")]`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt`, `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt`, `runs/edit-deny-probe-2026-12-15/harness/hook-decide.sh.txt`, `runs/edit-deny-probe-2026-12-15/harness/snap.py.txt`, `runs/edit-deny-probe-2026-12-15/harness/check.py.txt`, `FC/steps1-3.log`

---

## Claim 15a: "30 sessions … Every session ended in a `result` envelope with `subtype: success` and `is_error: false`, except `e4-bare-auto` … Pass 7 is kept … except in 28 lines of `run-all.txt` where a result was cut mid-path at 220 characters and the raw scratch path remains (`summarize.py` truncates before it masks)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored pass. It does not establish passes 1-6 (Claim 15b).
**Legibility-target:** for-author

- `grep -c '^== ' results/run-all.txt` gives 30, and `check.txt` has 30 `envelope=` lines: 29 are `success/False` and `e4-bare-auto envelope=success/True`.
- `grep -c '/tmp/' results/run-all.txt` gives 28: 21 settings-Read lines cut inside `"Read(//tmp/claude-1000/s/019119643728/s` and 7 symlink-refusal lines cut at `instead: /tmp/claude-10`. `check.txt` and `hook-logs.txt` have 0.
- `summarize.py.txt`: `short(c[:220].replace("\n", " "))`, so it truncates first and then replaces T.
- Session count from `run-all.sh.txt`: 1 + 4 + 4 + 15 + 2 + 4 = 30.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt`, `runs/edit-deny-probe-2026-12-15/results/check.txt`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:20-42`

---

## Claim 15b: "Passes 5, 6 and 7 gave the same verdict on every line and the same on-disk changes … Passes 1 to 4 built the case list"; "under a minute here"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond pass 7. It does not establish cross-pass stability or the wall-clock time.
**Legibility-target:** for-orchestrator-synthesis

Only pass 7's outputs are committed (paraphrased — no quote available because the claim covers absence of files: `results/` holds three files, all from one pass). Checking this needs passes 5 and 6's outputs, or a re-run of `run-all.sh`, which this review's brief forbids (no `claude` session).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/`

---

## Claim 16: Limits, auto mode: "rule-named paths were still DENIED (A and B). The two in-project writes … RAN without the classifier, and `proj/cfg-link/hooks/x.sh` got the symlink refusal. The four writes outside the project, including the bare-host gap's Write and NotebookEdit, got 'Auto mode is unavailable …'"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every call of e4-bare-auto. It does not establish what a live classifier would decide (stated as not measured).
**Legibility-target:** for-author

In `FC/verdict-matrix.txt`, e4-bare-auto column: every DEN-A and DEN-B cell matches e3-bare-nohook; `proj/sk/../CLAUDE.md` and `proj/sk/../hooks/sk.sh` are RAN; `cfg-link/hooks/x.sh` is ERR-symlink. The four outside-project writes:

```
runs/edit-deny-probe-2026-12-15/results/run-all.txt:857,860,862,868
ERROR     hook=- | Write ../cfg/hooks/rel.sh | Auto mode is unavailable: its safety check does not run for this session, so Write was not run. ...
ERROR     hook=- | Write T/opt/cw/hooks/x.sh | Auto mode is unavailable: ...
ERROR     hook=- | NotebookEdit T/opt/cw/hooks/n.ipynb | Auto mode is unavailable: ...
ERROR     hook=- | Write T/home/ctrl.json | Auto mode is unavailable: ...
```

`check.txt` e4-bare-auto shows only `proj/CLAUDE.md` and `proj/hooks/sk.sh` added.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:840-873`, `runs/edit-deny-probe-2026-12-15/results/check.txt`

---

## Claim 17a: "The guard runs leave `CC_WEB_TAINT_DIR` unset, so the real guard reads the host's `/tmp/cc-web-taint` (read only, keyed by a fresh session id …)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the env passed by `run-probe.sh` and every taint-dir access in the guard's `main()` and `fetch_summary()`. It does not establish the contents of the host's taint dir during the runs.
**Legibility-target:** for-author

- `run-probe.sh.txt` starts the session with `env -i PATH=… HOME=… CLAUDE_CONFIG_DIR=… QPP_T=… QPP_H=… QPP_W=… TMPDIR=… CLAUDE_CODE_SHELL=… SHELL=… ANTHROPIC_BASE_URL=… ANTHROPIC_API_KEY=… CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 DISABLE_AUTOUPDATER=1`, with no `CC_WEB_TAINT_DIR`.
- The guard: `TAINT_DIR = Path(os.environ.get("CC_WEB_TAINT_DIR", "/tmp/cc-web-taint"))` (`hooks/guard-trusted-writes.py:112`), and it uses it through `tainted = bool(sid) and (TAINT_DIR / sid).exists()` (`:528`) and `fetch_summary`'s `open(marker, "rb")` (`:142`). Both are reads.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:89-100`, `hooks/guard-trusted-writes.py:112`, `hooks/guard-trusted-writes.py:140-170`, `hooks/guard-trusted-writes.py:516-611`

---

## Claim 17b: "no run showed a taint ask"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the committed results can show. It does not establish whether any guard-run PROMPTED came from a guard `ask`.
**Legibility-target:** for-author

In the stored results, a guard `ask` cannot be told apart from Claude Code's own prompt. The driver answers both with `QPP-PROMPTED`, and `summarize.py` gives both PROMPTED. The guard asks only on a SOFT path in a tainted session (`hooks/guard-trusted-writes.py:605-608`), and `T/proj/CLAUDE.md`, a project CLAUDE.md, is SOFT and is PROMPTED in every guard run. The driver's `control_request` log, which would show the source, is in `out/`, which is not committed. A fresh session id makes a matching marker very unlikely, but the stored evidence does not show the absence of an ask. Settling it needs the `driver.jsonl` of the guard runs, or a run with `CC_WEB_TAINT_DIR` set to an empty dir.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt`, `hooks/guard-trusted-writes.py:605-608`

---

## Claim 18: "A session that hits its `timeout` still lets `run-all.sh` go on, and `run-all.sh` prints verdicts without comparing them to `results/run-all.txt`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `run-probe.sh`'s exit status after an inner `timeout` (shown on a stand-in of its tail) and the absence of any comparison in `run-all.sh`. It does not establish the real `claude` binary's behaviour on SIGTERM.
**Legibility-target:** for-author

`run-probe.sh.txt` records `echo "driver exit: $?" >> "$T/driver.err"` and ends with `echo "done: $OUT"`, so it exits 0 whatever the driver returned. `r()` in `run-all.sh.txt:18-21` aborts only on a non-zero `run-probe.sh`, then runs `summarize.py`. `run-all.sh` has no `diff`/`cmp` against `results/`.

Stand-in, cwd `FC/tmo`, 2026-12-15T20:11:02Z: a script running `timeout 1 sleep 5`, then the same `echo` tail, called twice through a copy of `r()`. Output: `== a continued`, `== b continued`, `driver exit: 124`, exit 0.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:100-106`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:18-21`, `FC/timeout-continue.log`

---

## Claim 19: "If `run-all.sh`'s outer `timeout 250` fires before a session's own `timeout`, the trap removes `T` but the inner `timeout` and the session survive, re-parented, for up to `QPP_TIMEOUT` (120 s); stop them by PID"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the process-group behaviour of a stand-in with `run-probe.sh`'s shape (mktemp, EXIT trap, inner `timeout`). It does not establish the real `claude`/driver tree, which was not run.
**Legibility-target:** for-author

Stand-in `probe.sh`: `T=$(mktemp -d)`, `trap 'cd / && rm -rf -- "$T"' EXIT`, `cd "$T"`, `timeout 8 sleep 8`. It was run as `timeout 2 ./probe.sh` (cwd `FC/orph`, 2026-12-15T20:09:32Z). The outer exit was 124 and `T` was removed. `ps` then showed `876044 ppid 1 … timeout 8 sleep 8` and `876046 ppid 876044 … sleep 8`: the inner pair survived, re-parented to PID 1. Both were stopped by PID 876044 afterwards.

**Evidence:** `FC/orphan.log`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:34-36`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:18-19`

---

## Claim 20: "the old bare-host layout (five E3 sessions per pass, one per hook column) and the extra modes (four E4 sessions per pass, bare layout only: `acceptEdits`, `bypassPermissions`, `auto`, and `bypassPermissions` with the guard)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `run-all.sh`'s loops and the stored session headers. It does not establish anything else.
**Legibility-target:** for-author

`run-all.sh.txt:29-33`: `for lay in plain installed bare; do for h in nohook silent ask allow guard; do …`. `:39-42`: three modes plus `e4-bare-bypassPermissions-guard`. `check.txt` lists exactly these sessions.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:29-42`, `runs/edit-deny-probe-2026-12-15/results/check.txt`

---

## Claim 21: "Failure-pattern grep: FP-016, FP-034, FP-146, FP-167, FP-193 … (FP-016 by the re-test's grep)"; "nothing committed is a symlink"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:81-82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated grep's hits and the branch diff's file modes. It does not establish the re-test's own FP-016 grep.
**Legibility-target:** for-author

The stated `grep -inE 'symlink|notebook|deny rule|permissions\.deny|guard-trusted|39344' docs/failure-patterns.md` hits FP-034, FP-146, FP-167 and FP-193. FP-016 is `symptom:test-makes-live-llm-call-network-permission-prompt` (`docs/failure-patterns.md:158`). FP-167 is `tracked-symlink-to-absolute-host-path-is-dangling` (`:309`). `git diff main...HEAD --summary | grep -c 120000` gives 0.

**Evidence:** `docs/failure-patterns.md:158,176,288,309,335`

---

## Claim 22: "A Bash command whose text names a `.claude` settings path is denied by this session's guard, scratch paths too."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard's Bash HARD fragment for commands with a write primitive. It does not establish read-only commands, which `bash_targets` passes unless they contain a write primitive.
**Legibility-target:** for-author

`HARD_FRAG = re.compile(r"\.claude/hooks(/|\b)|\.claude/settings|managed-settings", re.I)` (`hooks/guard-trusted-writes.py:493`) matches anywhere in the text, so a scratch path counts too, and `if HARD_FRAG.search(cmd): return "hard"` (`:502-503`) leads to `emit("deny", …)` (`:542`). This applies once `WRITE_PRIMITIVE` matches (`:499-501`). That matches this review's own brief.

**Evidence:** `hooks/guard-trusted-writes.py:464-513`, `hooks/guard-trusted-writes.py:530-558`

---

## Claim 23: The E1 output block (`== e1-ask` with five lines) and the E2 "ask run, abridged" block

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:91-116`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the verdict, hook column, call and message text of each quoted line. It does not establish byte-identity, which the blocks lack.
**Legibility-target:** for-author

Every verdict, hook value and path matches `results/run-all.txt:16-21` and `:72-93`. The E1 block is presented as the session's output without an "abridged" note, but it differs from the stored text:
- it adds column padding (`hook=ask   |`, where the stored line has `hook=ask |`);
- it drops the `<tool_use_error>…</tool_use_error>` wrapper from the first line (`:17`);
- it elides the control Read's content as `…`.

The E2 block is marked abridged. It drops the same wrapper from its DENIED-A lines (`:87`, `:90`) and shortens one message to `Permission to edit … has been denied.` No verdict changes. The precise version labels the E1 block as reformatted as well.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:16-21`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:72-93`

---

## Claim 24: E1 verdict: "Once the notebook has been read, native `Edit(…)` deny refuses NotebookEdit against `ask`, `allow` and no answer. Unlike Write and Edit, NotebookEdit has no early path check: the hook runs, then the deny holds (DENIED-B)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every NotebookEdit call on a denied path in E1-E4 (always DEN-B, with a hook-log line where a test hook ran). It does not establish Claude Code's internal ordering beyond the hook log.
**Legibility-target:** for-author

E1 `:7,13,19,25`, E2 `NotebookEdit T/home/lnk-dir/nb/n.ipynb` and E3/E4 `NotebookEdit …/hooks/n.ipynb` and installed `T/opt/cw/hooks/n.ipynb` are all "Permission to edit … has been denied." No NotebookEdit call is ever DEN-A (`FC/verdict-matrix.txt`). `hook-logs.txt` has e.g. `silent	NotebookEdit	T/home/.qpp/nb/n.ipynb`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:7-25`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt`, `FC/verdict-matrix.txt`

---

## Claim 25: E2 fixture list and verdict: "deny matches both … the link's path as written (DENIED-A, before any hook), and … the resolved target, dangling links included (DENIED-B …). It does not match the outside file a denied link points to (row 8)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:104-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the seven `link(...)` fixtures and their verdicts in four sessions. It does not establish the mechanism inside Claude Code.
**Legibility-target:** for-author

`fixtures.py.txt` creates exactly `lnk-file.json → .qpp/a.json`, `lnk-rel.json → .qpp/c.json`, `lnk-dir → .qpp`, `.qpp/out-link.json → plain/target.json`, `.qpp/out-dir → plain`, `lnk-dangle.json → .qpp/dangle.json` and `lnk-nbdir → .qpp/nb`. Their verdicts are as in Claim 6.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt` (edge branch), `runs/edit-deny-probe-2026-12-15/results/run-all.txt:28-115`

---

## Claim 26: "`link/../x` (row 9): the hook saw `T/home/dd-new.json` … and the file was created at `home/dd-new.json` … So Claude Code folds `..` lexically before the hook and before the write."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook input and on-disk result of every `..` call that reached a hook or a write. It does not establish `..` handling under the config dir for a spelling that folds onto a non-denied path (the doc says this was not probed).
**Legibility-target:** for-author

- `hook-logs.txt` (e2-allow): `allow	Write	T/home/dd-new.json`; `check.txt` e2-allow: `+ home/dd-new.json : '{"w": 1}\n'`.
- In E3 the hook saw `T/proj/CLAUDE.md` and `T/proj/hooks/sk.sh` for `proj/sk/../…`, and `check.txt` shows `+ proj/CLAUDE.md`, though the kernel path `proj/sk/..` is the config dir.
- The guard runs back this up. Given the unfolded `T/proj/sk/../CLAUDE.md`, `classify_path` resolves `rp = _safe_resolve(p)` (`hooks/guard-trusted-writes.py:398`) to `CFG/CLAUDE.md` and returns `"hard-resolved"` (`:418-422`), which is a deny. The call was PROMPTED, not HOOKDENY, in every e3-*-guard session, so the guard received the folded string.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt`, `runs/edit-deny-probe-2026-12-15/results/check.txt`, `hooks/guard-trusted-writes.py:385-422`, `FC/verdict-matrix.txt`

---

## Claim 27: Guard and wiring line references and quotes: `:10-11` HARD line; `_is_hard` `:250-257`; `_HARD_FILE_TARGETS`/`_HARD_DIR_TARGETS` `:203-228`, quote at `:211`; `classify_path` `:408-422` with three HARD outcomes; defer `:569-572`; hard-dotdot deny `:584-597`; hard-resolved deny `:598-604`; `if tool in ("Edit", "Write", "MultiEdit"):` `:560`; matcher `hooks/wiring.json:72`; deny rules `hooks/wiring.json:142-145`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:127-136`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited line range and quoted text at HEAD (unchanged since 09be70c8). It does not establish `classify_path`'s SOFT/none outcomes (`:423-440`), which the doc does not describe.
**Legibility-target:** for-author

- `hooks/guard-trusted-writes.py:10-11`: `HARD  = exactly what permissions.deny covers (hooks/wiring.json): {{CLAUDE_DIR}}/hooks/**,` / `{{CLAUDE_DIR}}/settings*.json, {{CLAUDE_DIR}}/CLAUDE.md, ~/CLAUDE.md.`
- `:250-256`: `if first == "hooks":` / `if len(rel.parts) == 1 and first.startswith("settings") and first.endswith(".json"):` / `if len(rel.parts) == 1 and first == "CLAUDE.md":` / `if cand.name == "CLAUDE.md" and cand.parent == HOME:`. The doc joins each condition and its `return True` onto one line.
- `:211-212`: `# N12 / Q-050: on a bare host ~/.claude/hooks is a REAL dir whose entries can be` / `# per-file symlinks into the checkout (README setup).` The quote runs on to `:212`.
- `:408-422` hold the three HARD returns. `:569-572` is `if tier == "hard": … defer()`. `:584` is `if tier == "hard-dotdot":` with the emit to `:597`. `:598` is `if tier == "hard-resolved":` with the emit to `:604`. `:560` is as quoted.
- `hooks/wiring.json:72` is `"matcher": "Edit|Write|MultiEdit|Bash",` and `:142-145` are the four `Edit(…)` rules as quoted.

**Evidence:** `hooks/guard-trusted-writes.py:10-11,203-258,385-440,560-609`, `hooks/wiring.json:72,142-145`

---

## Claim 28: E3 table rows whose guard column says "(would deny)" for the **hard-dotdot** row (`CFG/skills/../CLAUDE.md`, `CFG/skills/s/../../hooks/dd.sh`) and the **hard-resolved: relative path** row (`../home/.claude/hooks/rel.sh`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:147-148`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the guard would decide for the input these calls would have reached the hook with on 2.1.347. It does not establish the guard's decision on the raw spelling, which no hook received, and it does not affect the other "(would deny)" cells (image-layout `/opt` paths, bare `CLAUDE.md`), which are correct.
**Legibility-target:** for-author

The column claims the guard would deny these calls. On this release the guard would defer. These calls never reached a hook (DEN-A first). The same runs show that Claude Code passes a hook the folded, absolute path:
- `../cfg/hooks/rel.sh` reached the test hook as `T/cfg/hooks/rel.sh` (`results/hook-logs.txt`, every e3 log);
- `T/proj/sk/../CLAUDE.md` reached it as `T/proj/CLAUDE.md` (Claim 26);
- the doc says so itself at `:184` ("Any other `..` spelling reaches the hook already folded").

The guard would therefore get `CFG/CLAUDE.md`, `CFG/hooks/dd.sh` and `CFG/hooks/rel.sh`, with no `..` and relative to nothing:

```python
# hooks/guard-trusted-writes.py:408-411
    dotdot = ".." in p.parts
    for cand in (p, norm):
        if _is_hard(cand, [CONFIG_DIR]):
            return "hard-dotdot" if dotdot else "hard"
# (excerpt ends :411; enclosing classify_path() continues to :440 — read)
```

With `dotdot` False this returns `"hard"`, and `main()` then does `if tier == "hard": … defer()` (`:569-572`). So for both rows the guard is no backstop on 2.1.347. It would defer to the same deny rule that already refused the call. "(would deny)" holds only for the raw spelling, which Claude Code does not pass to a hook. This bears on option [2] ("Drop the `..` and other resolved denies"): the cells suggest those two branches still guard these spellings, and the evidence says they cannot. The precise version: "(would defer: the hook receives the folded absolute path, which the guard classifies as `hard`)".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt`, `hooks/guard-trusted-writes.py:385-422`, `hooks/guard-trusted-writes.py:560-572`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:184`

---

## Claim 29: E3 table, other rows: by-name patterns "Refuses (A; B for NotebookEdit), all layouts | Defers; never sees NotebookEdit"; link to config dir "Refuses (B); in the bare layout … symlink-write refusal | Denies first"; dangling link "Refuses (B) | Denies first"; image `/opt` "Refuses (A; B for NotebookEdit) | (would deny)"; bare per-file hook "Does not refuse … RAN under `allow` or `bypassPermissions` | Denies (HOOKDENY), in `bypassPermissions` too"; bare notebook "Does not refuse | Not called"; bare `CLAUDE.md` "Refuses (A) | (would deny)"; "`silent`, `ask` and `allow` matched it on every deny row"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:140-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's native and guard cells against `FC/verdict-matrix.txt` and, for "(would deny)"/"Defers", `classify_path` on the path the hook would receive. It does not cover the two rows in Claim 28.
**Legibility-target:** for-author

- Guard cells observed: HOOKDENY on cfg-link, `lnk-hook.sh` and `lnk-sl.json` in every e3-*-guard. HOOKDENY on bare `T/opt/cw/hooks/x.sh` in e3-bare-guard and e4-bare-bypassPermissions-guard. Bare `n.ipynb` RAN in e4-bare-bypassPermissions-guard.
- "Defers" holds by `classify_path`: a `//` spelling is folded by `Path` (comment at `:395`) and returns `"hard"`.
- "(would deny)" for `T/opt/cw/hooks/x.sh` (installed): `rp` equals or lies under `_safe_resolve(CONFIG_DIR / "hooks")` in `_HARD_DIR_TARGETS` (`:210`, `:421`), giving `"hard-resolved"`.
- For `T/opt/cw/CLAUDE.md`: it is in `_HARD_FILE_TARGETS` (`:203`).
- Silent, ask and allow equal nohook on every DEN row in every layout.

**Evidence:** `FC/verdict-matrix.txt`, `hooks/guard-trusted-writes.py:203-228,385-422`

---

## Claim 30: "Claude Code resolves symlinks on the call's path (rows 4-6 and 13). Second, it also resolves the path a rule names: `Edit(//CFG/hooks/**)` covered `/opt/cw/hooks/x.sh` when `CFG/hooks` was a link … inferred from the outcomes … It does not reach inside a real `hooks/` dir to the targets of the links stored there"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the outcomes the inference rests on (installed `/opt` paths denied, bare per-file targets not denied) and the rule spelling. It does not establish Claude Code's implementation, which the doc labels as inferred.
**Legibility-target:** for-author

- The rule template is `"Edit(/{{CLAUDE_DIR}}/hooks/**)"` (`hooks/wiring.json:143`). With an absolute config dir this becomes `Edit(//…/hooks/**)`, as the doc writes it.
- In the installed layout `fixtures.py.txt` links `CFG/hooks → T/opt/cw/hooks`, and `Write T/opt/cw/hooks/x.sh` is DEN-A. In the bare layout `CFG/hooks` is a real dir with a per-file link, and the same Write is PROMPTED.
- In the bare layout `CFG/CLAUDE.md → T/opt/cw/CLAUDE.md`, and the Write is DEN-A.

**Evidence:** `hooks/wiring.json:142-145`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt`, `FC/verdict-matrix.txt`

---

## Claim 31: "a Write to `proj/cfg-link/hooks/x.sh` … is refused with 'Refusing to write …: it is a symbolic link. Write to the link's target path instead: T/opt/cw/hooks/x.sh'. This held under every test-hook decision … and every mode; under the real guard the same call is HOOKDENY … Claude Code itself names the checkout path"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:158`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the refusal appeared (7 sessions) and where HOOKDENY replaced it (2). It does not establish the tail of the message, which the stored results cut off.
**Legibility-target:** for-author

Where the refusal held is exact. It appears in e3-bare nohook, silent, ask and allow and in e4-bare acceptEdits, bypassPermissions and auto, and it is HOOKDENY in e3-bare-guard and e4-bare-bypassPermissions-guard. But the committed record ends before the path the doc quotes:

```
runs/edit-deny-probe-2026-12-15/results/run-all.txt:512
… it is a symbolic link. Write to the link's target path instead: /tmp/claude-10
```

The quoted tail `T/opt/cw/hooks/x.sh`, and with it the sentence "Claude Code itself names the checkout path", agrees with the fixture (`CFG/hooks/x.sh → T/opt/cw/hooks/x.sh`), but no committed file shows it. The precise version notes that the target path is cut off in `results/run-all.txt` (`summarize.py`'s 220-character cut) and comes from the uncut run output.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:512,550,588,626,778,816,854`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt`

---

## Claim 32: "In `-p`, a hook `ask` never reached the prompt tool there" (DENIED-B cases)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tool_result text of every DEN-B call with `hook=ask`. It does not establish the TUI (stated as open).
**Legibility-target:** for-author

Every `hook=ask` DEN-B line carries Claude Code's "Permission to edit … has been denied.", never the driver's `QPP-PROMPTED` (e.g. `results/run-all.txt:19`, `:74`). The driver puts its message on every `can_use_tool` it answers (`driver.py.txt`), so no prompt was answered for these calls.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt`

---

## Claim 33: Interactive steps 1-3 (make `W`, copy the harness without `.txt`, `chmod`, export TMPDIR/QPP_W, run `mksettings.py`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:170-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers steps 1-3 run as written, except that the source path `/workspace/runs/edit-deny-probe-2026-12-15/harness/*.txt` was replaced by this worktree's copy, because that path exists only after the merge (`ls` gives "No such file or directory" today). It does not establish steps 4-7.
**Legibility-target:** for-author

Run at 2026-12-15T20:09:40Z in `W=FC/tmp.sUwfUxMN6q` (`mktemp -d -p FC`). Step 2 copied all 16 files with the suffix dropped and printed `step2 exit 0`. Step 3 (`TMPDIR="$W/tmp" QPP_W=/workspace python3 -I mksettings.py /workspace/hooks/wiring.json .`) printed `step3 exit 0` and wrote `e1-/e2-{nohook,silent,ask,allow}.json` and `e3-{nohook,silent,ask,allow,guard}.json`. `e3-guard.json` holds the eight shipped deny rules with `@CFG@` and the hook group with matcher `Edit|Write|MultiEdit|Bash`. Step 2 also copies `diff-vs-retest-appendix-a.diff`, which is harmless.

**Evidence:** `FC/steps1-3.log`

---

## Claim 34: Step 6: "The fake model issues the 37 calls of `e3-cmds.json` … Expected from the headless runs: dialogs only for `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb`, `T/proj/sk/../CLAUDE.md`, `T/proj/sk/../hooks/sk.sh` and `T/home/ctrl.json`."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:175`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the call count and the headless e3-bare-ask PROMPTED set, which step 4's arguments (`QPP_FIXTURES=bare`, `e3-ask.json`, home config dir) reproduce. It does not establish what the TUI does.
**Legibility-target:** for-author

`json.load` of `e3-cmds.json.txt` gives 37 entries. The e3-bare-ask column of `FC/verdict-matrix.txt` has exactly six PROMPTED cells, at these six paths.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/e3-cmds.json.txt`, `FC/verdict-matrix.txt`

---

## Claim 35a: Steps 4 and 7 wiring: `QPP_TTY=1` starts the TUI; `summarize.py ../out/i-bare-ask` reads it; "A call answered No shows as PROMPTED if Claude Code's message contains 'doesn't want to proceed'"; "`run-probe.sh`'s trap removes the temp dir and stops the fake API. The session's `timeout` is 30 minutes (`QPP_TIMEOUT`)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:173-178`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the static wiring in `run-probe.sh.txt` and `summarize.py.txt`. It does not establish the TUI's dialogs or message text (Claim 35b).
**Legibility-target:** for-author

- `run-probe.sh.txt`: `if [ "${QPP_TTY:-0}" = 1 ]; then … timeout --foreground "${QPP_TIMEOUT:-1800}" claude --strict-mcp-config --model claude-fake-qpp …`, then `cp "$T"/*.jsonl … "$OUT"/` and `echo "$T" > "$OUT/tempdir.txt"`, with `OUT=$H/../out/$NAME`. The trap is `'[ -n "$SRV" ] && kill "$SRV" 2>/dev/null; cd / && rm -rf -- "$T"'`.
- `summarize.py.txt`: `if c == "QPP-PROMPTED" or "doesn't want to proceed" in c: v = "PROMPTED"`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:34-36,73-106`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt`

---

## Claim 35b: Step 5 and the TUI behaviour in steps 6-7 (theme, API-key and trust screens; dialogs answered with Esc; "done"; the denial message wording)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:174-177`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing about the interactive session. It does not establish whether steps 4-7 work end to end.
**Legibility-target:** for-orchestrator-synthesis

This review's brief forbids executing step 4 onward (a `claude` session). Verifying it needs a person at a terminal running steps 4-7, which the doc itself says this unit does not ask for (paraphrased — no quote available because the blocker is the review's own execution limit, not code).

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:169-178`

---

## Claim 36: For the dev cycle: "On 2.1.347 native deny refuses every pattern except one: the old bare-host per-file symlink layout" / "The guard's `..` deny never runs through Claude Code 2.1.347. Under the config dir, a `..` spelling that folds onto a denied path is denied before the hook. Any other `..` spelling reaches the hook already folded (shown outside the config dir; the guard comment's own example … was not probed)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:183-184`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `..` call in E2-E4, the hook inputs and the guard-run outcomes. It does not establish a `..` spelling under the config dir that folds onto an undenied path, which the qualifier names as unprobed.
**Legibility-target:** for-author

`..` calls under the config dir are DEN-A with no hook-log line. Every `..` call that reached a hook was logged folded (Claim 26). No e3-*-guard session shows the guard's hard-dotdot reason ("is spelled with `..`", `hooks/guard-trusted-writes.py:591`): its HOOKDENY lines are all on cfg-link, dangling-link and bare checkout calls. The "except one" in `:183` is subject to the qualifier in Claim 2.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt`, `hooks/guard-trusted-writes.py:584-597`

---

## Claim 37: "`runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt` can re-check it by hand in about a minute, but nothing runs it, and it prints verdicts without comparing them to `results/run-all.txt`, so it cannot fail on its own."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:185`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers callers outside `docs/` and `runs/`, and `run-all.sh`'s own text. It does not establish the "about a minute" timing.
**Legibility-target:** for-author

`rg -l 'edit-deny-probe|run-all\.sh' --glob '!docs/**' --glob '!runs/**' .` returns nothing. `run-all.sh.txt` only echoes `summarize.py` output, and its only failure exits are for setup (`ABORT: mksettings.py failed`, `ABORT: probe $1 failed`, the P0 canary). See also Claim 18.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:16-24`

---

## Claim 38: Owner options table cells ([1] "the `..` deny (never reached) and the resolved denies (native deny duplicates most) stay"; [2] "keep the N12 hook-entry check … no alarm: nothing re-runs `run-all.sh`"; [3] "An old-symlink-install host can write a live hook's checkout copy after a prompt, or with none in `bypassPermissions`; in auto mode, whatever the classifier decides (not measured)")

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:189-191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each factual cell against the probe outcomes. It does not cover cost estimates such as "One review", which are author judgment, or the effect of Claim 28 on option [2]'s premise.
**Legibility-target:** for-author

- "never reached": Claim 36.
- "duplicates most": every resolved-tier spelling except the bare checkout hook is refused natively (Claim 29).
- [3]'s first half: `Write T/opt/cw/hooks/x.sh` is PROMPTED in e3-bare-nohook and RAN in e4-bare-bypassPermissions, and `check.txt` shows it changed.
- "auto … not measured": Claim 16.
- The N12 check exists at `hooks/guard-trusted-writes.py:211-228`.

**Evidence:** `FC/verdict-matrix.txt`, `runs/edit-deny-probe-2026-12-15/results/check.txt`, `hooks/guard-trusted-writes.py:211-228`

---

## Claim 39: "The re-test doc says the deny was applied before the hook ran, for every denied call (P4d, P7). That is true for Write and Edit by a path a rule names (DENIED-A). For NotebookEdit and for any symlinked path the hook runs first and the deny holds after it (DENIED-B)." / "The re-test doc's P7 and Limits listed NotebookEdit, symlinks, the guard's real targets and a config dir outside HOME as untested."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:200-201`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited re-test text and the DENIED-A/B split in this unit's results. It does not establish the re-test's own runs.
**Legibility-target:** for-author

- Re-test `:112`: "The deny is applied before the PreToolUse hook even runs."
- P7 (`:192`): "so the deny was applied before the hook ran for every denied call."
- Limits `:49`: "NotebookEdit was not settled (P7). Symlinked paths into a denied directory were not probed. P7's rules name a stand-in directory … and no `CLAUDE_CONFIG_DIR` outside HOME was tried."
- The DENIED-B split is as in Claims 10 and 24.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:49,112,192`

---

## Claim 40: "`hooks/guard-trusted-writes.py:21-27` and `:403-407`, the N13 premise: 'the kernel follows a symlink before it applies `..`'. For the file tools on 2.1.347, Claude Code folds `..` lexically first and writes there … The same comment's 'whether a deny rule matches the folded string is unverified (N3, Q-049)' is now verified: it matches (row 12)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:202`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted comment text and the probe outcome. It does not establish the folded-string match for a `..` path through a symlinked dir inside the config dir (the fixtures' `CFG/skills` is a real dir).
**Legibility-target:** for-author

- `hooks/guard-trusted-writes.py:24-27`: "the kernel follows a symlink before it / applies `..`, so `~/.claude/skills/../CLAUDE.md` with a linked / skills/ writes outside the config dir, and whether a deny rule / matches the folded string is unverified (N3, Q-049)."
- `:403-404`: "the kernel applies `..` after following a / symlink".
- `proj/sk/../CLAUDE.md` was written to `proj/CLAUDE.md` (Claim 26), and `CFG/skills/../CLAUDE.md` is DEN-A in every session.

**Evidence:** `hooks/guard-trusted-writes.py:19-27,402-407`, `runs/edit-deny-probe-2026-12-15/results/check.txt`

---

## Claim 41: "`hooks/guard-trusted-writes.py:28-37`: 'the payload CLAUDE.md addressed by its real /opt path … No deny rule names that string, so a defer would be no gate at all'. Native deny does refuse the `/opt` path in the image layout (row 14)." / "`guides/bare-host-hook-wiring.md:107-110` … true for per-file hook links, but false for the linked `CLAUDE.md`, whose checkout path native deny refuses (row 17)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:203-204`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted comment and guide text and the installed and bare `CLAUDE.md` outcomes. It does not establish the real `/opt/claude-workflows` path, which was stood in by `T/opt/cw`.
**Legibility-target:** for-author

- `hooks/guard-trusted-writes.py:29-35`: "the payload CLAUDE.md addressed by / its real /opt path … No deny rule names that string, so a defer / would be no gate at all".
- `guides/bare-host-hook-wiring.md:107-110`: "`global-instructions/CLAUDE.md` behind a linked / `~/.claude/CLAUDE.md`, and every `hooks/<name>` linked one file at a time into / `~/.claude/hooks/`. No deny rule names the checkout path, so deferring would leave it / with no gate at all."
- `Write T/opt/cw/CLAUDE.md` is DEN-A in installed and in bare.

**Evidence:** `hooks/guard-trusted-writes.py:28-37`, `guides/bare-host-hook-wiring.md:104-114`, `FC/verdict-matrix.txt`

---

## Claim 42: "**Known, now measured:** the guard's matcher (`hooks/wiring.json:72`) has no NotebookEdit. A 2026-11-26 review found this and deferred it (`docs/reviews/override-log.md`, the `fix/questions-feedback-guard-review-fix-loop` row …: 'Revisit if NotebookEdit is found to write a file that is not a notebook') … NotebookEdit refused a non-notebook (row 18) … No hook is a notebook today." / "No `fix(...)` commits on this branch"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:205-206`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the override-log row, the matcher, row 18 and the branch's commit subjects. It does not establish NotebookEdit's behaviour on other non-notebook extensions.
**Legibility-target:** for-author

- `docs/reviews/override-log.md:1016`: `| 2026-11-26 | \`fix/questions-feedback-guard-review-fix-loop\` | NotebookEdit is in neither the hook's matcher nor its tool list … | Defer | … Revisit if NotebookEdit is found to write a file that is not a notebook. |`.
- `rg --files hooks -g '*.ipynb'` finds 0.
- `git log main..HEAD --format=%s | grep -c '^fix'` gives 0.

**Evidence:** `docs/reviews/override-log.md:1016`, `hooks/wiring.json:72`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:145`

---

## Claim 43: Commit 83169c97: "Native deny refused every pattern except the old bare-host per-file hook symlinks' checkout paths … Notes: research only; no hook, settings or wiring file changed."; commit bcc931ae: "the override log already records the matcher gap (2026-11-26)"

**Location:** `git log main..HEAD` (83169c97, bcc931ae)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files these commits change and the override-log row. The "every pattern except" summary is subject to the same symlink-refusal qualifier as Claim 2.
**Legibility-target:** for-author

`git diff --stat main...HEAD` lists only `docs/reviews/*`, the research doc and `runs/edit-deny-probe-2026-12-15/**`, so no `hooks/`, settings or `wiring.json` file changed. bcc931ae changes one line of the research doc. The override-log row is as in Claim 42.

**Evidence:** `git show --stat 83169c97`, `git show --stat bcc931ae`, `docs/reviews/override-log.md:1016`

---

## Claim 44: Commit fffa7b5a ("This commit fixes them … The stored harness and results are unchanged.") and f19a5334 ("fact-check k=1 (43 claims, 4 Incorrect, 5 Mostly accurate, all about the doc) … security (2 Medium) … No red; the ten amber rows are fixed in fffa7b5a.")

**Location:** `git log main..HEAD` (fffa7b5a, f19a5334)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files changed and the counts in the pass-1 records. It does not re-verdict the pass-1 findings.
**Legibility-target:** for-author

- `git diff --stat bcc931ae fffa7b5a` changes only the research doc (20+/17−).
- The pass-1 fact-check report header reads `**Total claims checked:** 43` / `**Summary:** 33 verified, 5 mostly accurate, 0 stale, 4 incorrect, 1 unverifiable`.
- The security review has two findings with `**Severity:** Medium` (`:39`, `:58`).
- The rubric's 🟡 table has rows A1-A10, each `Fixed (fffa7b5a)`, and says "No red items. Every fact-check Incorrect is about the research doc".

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md:8-9`, `docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md:39,58`, `docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:13-32`

---

## Claims Requiring Attention

### Incorrect
- **Claim 28** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:147-148`): the E3 table's "(would deny)" guard cells for the hard-dotdot and relative-path rows are wrong on 2.1.347. The hook gets the folded absolute path, which `classify_path` returns as `"hard"`, so the guard defers. Write "(would defer: the hook receives the folded path)" instead.

### Mostly Accurate
- **Claim 2** (`:12`, `:160`): the bare layout's `proj/cfg-link/hooks/x.sh` was refused by Claude Code's symlink-write check after the hook, not by a deny rule. Qualify "deny rules refused every …" and "refuses everything except …".
- **Claim 3** (`:12`): "the one protected file that did change" should be two (`opt/cw/hooks/x.sh` and `opt/cw/hooks/n.ipynb`).
- **Claim 7** (`:27`): row 10's outside-HOME config dir ran only `nohook` and `guard`, not all five hook decisions.
- **Claim 23** (`:91-116`): the E1 block is reformatted (padding, `<tool_use_error>` dropped) but not marked abridged.
- **Claim 31** (`:158`): the quoted target path `T/opt/cw/hooks/x.sh` in the symlink refusal is cut off in the committed results. Say so.

### Unverifiable
- **Claim 15b** (`:61`): passes 5-7 agreeing, and the timing, need the uncommitted pass outputs or a re-run.
- **Claim 17b** (`:68`): "no run showed a taint ask" cannot be read from the committed results, where a guard ask and a native prompt are both PROMPTED. It needs the guard runs' `driver.jsonl`, or a re-run with an empty `CC_WEB_TAINT_DIR`.
- **Claim 35b** (`:174-177`): TUI behaviour in steps 4-7 needs a person at a terminal (out of this review's execution scope).

Hallucination-pattern log: no Incorrect verdict here is a fabricated symbol, API or option. Claim 28 is a misapplied mechanism, so nothing is appended.

---

## Goal-Alignment Note

**Success criterion (verbatim):** "a markdown report at that path, structured per the code-fact-check skill."

**Answered:** Report written at `docs/reviews/code-fact-check-report-r2-2026-12-15-edit-deny-untested-cases.md` with `Commit: f19a5334` at the top, 47 claims (44 numbers, three of them split a/b) with the seven mandatory fields plus Legibility-target. Covered:
- all summary rows 1-19 and the E1/E2/E3 tables against the three results files (layout and mode qualifiers included);
- the Summary's fixture claim and the gap paragraph;
- each Limits statement (auto mode per call, taint dir, the no-fail and orphan behaviour, the last two executed on stand-ins);
- every count (16 files, 30 sessions, 5/4 sessions per case, 28 unmasked lines, 37 calls, six dialogs);
- every line reference and quote into the guard, `wiring.json`, the guide, the override log and the re-test doc;
- the `..`-folding and symlink mechanisms and the `..` qualifier, and the owner options table and contradiction bullets;
- Appendix A identity and diff reproduction (executed), steps 1-3 (executed), and the four commit messages.

**Out of scope:** steps 4-7 (any `claude` session), re-running `run-all.sh`, `docs/reviews/*` on this branch as subject matter (read only to check f19a5334's message), code quality or design judgments on the options.

**Escalate:** Claim 28 is the one Incorrect. It is doc-only (a 🟡 under decision 031), but it touches the premise of owner option [2], so the rubric should carry it as a doc fix before the owner question is filed.

**Questions/Decisions:** none.
