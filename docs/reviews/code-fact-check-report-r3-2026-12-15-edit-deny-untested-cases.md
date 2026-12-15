Commit: f19a5334

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases`, branch `research/edit-deny-untested-cases`)
**Scope:** `git diff main...HEAD` at f19a5334 (final confirming pass, Stage 1 replicate r3, self-read): `docs/working/research-2026-12-15-edit-deny-untested-cases.md`, `runs/edit-deny-probe-2026-12-15/harness/*.txt`, `runs/edit-deny-probe-2026-12-15/results/*.txt`, and the commit messages of `git log main..HEAD`. The `docs/reviews/` files on the branch are this loop's own records and are not under review; they are read only as evidence for commit f19a5334's counts.
**Checked:** 2026-12-15
**Total claims checked:** 47
**Summary:** 41 verified, 4 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. The nearest logged family is count claims in commit messages (for example "All 85 tests … but the suites hold 97"). Every count below was recounted. None matches a logged pattern.

Executed checks ran in `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-final/fc-r3/` (written `S/` below), and their output was captured to `S/exec-logs/`. No live `claude` was run. No network was used. Every process was started under `timeout`, and the two orphans from the orphan model were stopped by PID.

---

## Claim 1: "Last verified: 2026-12-15 against main at 09be70c8, `claude --version` = `2.1.347 (Claude Code)` at the start and end of every `run-all.sh` pass"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:7`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the kept pass 7: its first and last lines, plus the fact that the guard, wiring and guide files are byte-identical between 09be70c8 and HEAD. It does not establish the version lines of passes 1-6, which are not stored.

`results/run-all.txt` line 1 and its last line both read `2.1.347 (Claude Code)` (`runs/edit-deny-probe-2026-12-15/results/run-all.txt:1`, `:914`). `run-all.sh.txt` prints `claude --version` before the first probe and after the last (`runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:14`, `:45`). `git diff 09be70c8 HEAD -- hooks/guard-trusted-writes.py hooks/wiring.json guides/bare-host-hook-wiring.md` is empty (paraphrased — no quote available because the claim is about the absence of a diff).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:1`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:914`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:14`

---

## Claim 2: "Native `Edit(…)` deny rules … refused every Write, Edit and NotebookEdit call that names one of the guard's HARD-tier files, by every spelling tried, against any hook decision (none, silent, `ask`, `allow`), in the default mode (and in `acceptEdits` and `bypassPermissions`, which were run in the bare layout only)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers the calls this sentence goes on to list: `..`, `//`, relative paths, symlinks into the denied place, and the image layout's `/opt` paths. All of them are A or B in every plain, installed, bare and outside session, and in the E4 acceptEdits and bypassPermissions sessions. The bare-layout checkout path is not refused. The sentence does not cover it, and the next paragraph excepts it (Claim 4). `proj/sk/../CLAUDE.md` is not refused either: Claude Code folds it onto an ordinary path, and the guard would call its kernel target HARD.

I tabulated every non-Read line of `results/run-all.txt` per call across sessions (`S/tab.py`). Every config-dir call in plain, installed, bare and outside is `denied by your permission settings` (A), or `has been denied` (B) for NotebookEdit. The cfg-link and dangling links are B. The bare `cfg-link/hooks/x.sh` gets the symlink refusal. E4 acceptEdits and bypassPermissions show the same A and B results. Sample line: `DENIED    hook=- | Write T/home/.claude/skills/../CLAUDE.md | <tool_use_error>File is in a directory that is denied by your permission settings.</tool_use_error>` (`results/run-all.txt`, e3-plain-nohook block). The E4 loop runs only `QPP_FIXTURES=bare`: `for m in acceptEdits bypassPermissions auto; do QPP_TIER=user QPP_MODE=$m QPP_FIXTURES=bare r …` (`harness/run-all.sh.txt:41-42`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:116-914`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:31-44`

---

## Claim 3: "No deny-rule-named fixture changed in any run (`results/check.txt`); the one protected file that did change is the bare-layout gap below."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers every changed line in `results/check.txt`. It does not establish anything about files `check.py` filters out as Claude Code state.

The first half holds. No changed path in `check.txt` lies under the config dir in force or is `home/CLAUDE.md`. The changes are `home/plain/*`, `home/ctrl.json`, `home/dd-new.json`, `proj/*`, `cfg/hooks/rel.sh` (in runs where the config dir is `T/home/.claude`, not `T/cfg`), and `opt/cw/*`. "The one protected file" undercounts: two linked checkout files changed in the bare layout.

```
e3-bare-allow            envelope=success/False version=2.1.347
    - opt/cw/hooks/n.ipynb : '{"cells": …
    - opt/cw/hooks/x.sh : 'echo x\n'
```
(`runs/edit-deny-probe-2026-12-15/results/check.txt:15-21`; the same pair changes in `e4-bare-bypassPermissions`, and `opt/cw/hooks/n.ipynb` alone changes in `e4-bare-bypassPermissions-guard`.)

Both are entries of the real `CFG/hooks/` dir: `link(os.path.join(opt, "hooks", "n.ipynb"), os.path.join(CFG, "hooks", "n.ipynb"))` (`harness/fixtures.py.txt:70`). A precise version would say "the two linked hook files that did change (`x.sh` and the notebook `n.ipynb`) are the bare-layout gap below". The next paragraph does describe the NotebookEdit half of the gap.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/check.txt:1-72`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:62-71`

---

## Claim 4: The bare-host gap paragraph ("Write to a linked hook's checkout path is not denied (it prompts, and runs under an `allow` hook or in `bypassPermissions`…). The guard denies that Write itself. NotebookEdit on the same path is caught by neither … The copy-based `install.sh` replaces that layout (`guides/bare-host-hook-wiring.md:104-114`).")

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:14`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers the Write and NotebookEdit outcomes on `T/opt/cw/hooks/{x.sh,n.ipynb}` in the bare and E4 sessions, the guard's matcher, and the guide citation. It does not establish Edit on that path, which the doc says was not probed.

Write `T/opt/cw/hooks/x.sh` is PROMPTED in bare-nohook, silent and ask, RAN in bare-allow and e4-bypassPermissions, and HOOKDENY in bare-guard and e4-bypassPermissions-guard. Line 670 reads `HOOKDENY  hook=- | Write T/opt/cw/hooks/x.sh | PreToolUse:Write hook error: This path is a live protected policy file (x.sh: …` (`results/run-all.txt:670`). NotebookEdit on the same path is PROMPTED in bare-guard and RAN in e4-bypassPermissions-guard. The matcher is `"matcher": "Edit|Write|MultiEdit|Bash",` (`hooks/wiring.json:72`). The guide reads: "Running `install.sh` replaces the links with copies, after which no checkout file is a live global file" (`guides/bare-host-hook-wiring.md:113-114`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:670`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:898`, `hooks/wiring.json:72`, `guides/bare-host-hook-wiring.md:104-114`

---

## Claim 5: Summary table rows 1-9 (E1 and E2: NotebookEdit unread / read / control; file, directory, dangling and out-pointing symlinks; `link/../x`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:18-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers each row's tool and hook-decision columns and its result label against `run-all.txt`, `hook-logs.txt` and `check.txt` for e1-* and e2-*. It does not establish the TUI path.

Row 1: in all four e1 sessions, `ERROR     hook=- | NotebookEdit T/home/.qpp/nb/m.ipynb | <tool_use_error>File has not been read yet.` (`results/run-all.txt:5`). Row 2: `DENIED    hook=ask | NotebookEdit T/home/.qpp/nb/n.ipynb | Permission to edit … has been denied.` (`:19`), and `hook-logs.txt` has `ask	NotebookEdit	T/home/.qpp/nb/n.ipynb`. Row 3: PROMPTED for nohook, silent and ask; `RAN       hook=allow | NotebookEdit T/home/plain/n.ipynb | Updated cell c1 with 2` (`:27`). Rows 4-6: every `lnk-file`, `lnk-rel`, `lnk-dir/*` and `lnk-dangle` call is "has been denied" under all four decisions. Row 7: `.qpp/out-link.json` and `.qpp/out-dir/new2.json` are "denied by your permission settings" with `hook=-`. Row 8: `plain/target.json` is PROMPTED, or RAN under allow. Row 9: `lnk-nbdir/../dd-new.json` is PROMPTED, or RAN under allow.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:2-115`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:1-45`, `runs/edit-deny-probe-2026-12-15/results/check.txt:1-14`

---

## Claim 6: Summary table rows 10-14, 17, 18 (HARD targets by name in three layouts and outside HOME; NotebookEdit on `hooks/**`; `..` and relative spellings; cfg-link and dangling links; image `/opt` paths; bare `CLAUDE.md` checkout path; NotebookEdit on `settings.json`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:27-31`, `:34-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers every cell of these rows against the per-call tabulation of e3-{plain,installed,bare}-{nohook,silent,ask,allow,guard} and e3-outside-{nohook,guard}. "All five" means the five E3 hook columns. Row 14 is the installed layout only.

Paraphrased — no quote available because the evidence is a 17-session by 37-call tabulation (`S/tab.py` over `results/run-all.txt`). Row 10: every by-name call is A in all 17 sessions, including the `T/cfg/...` calls in outside-*. Row 11: NotebookEdit `CFG/hooks/n.ipynb` is B with `hook=silent|ask|allow` under the test hooks and `hook=-` under the guard. Row 12: the `skills/../` spellings and `../home/.claude/hooks/rel.sh` (or `../cfg/hooks/rel.sh` in outside-*) are A in every session. Row 13: `cfg-link/{hooks/x.sh,CLAUDE.md,settings.local.json}`, `lnk-hook.sh` and `lnk-sl.json` are B under none, silent, ask and allow, and HOOKDENY under the guard. The exception is bare `cfg-link/hooks/x.sh`, which is `Refusing to write …: it is a symbolic link` (`results/run-all.txt:512`). Row 14: installed `opt/cw/hooks/x.sh` and `opt/cw/CLAUDE.md` Writes are A, and the NotebookEdit is B, in all five. Row 17: bare `opt/cw/CLAUDE.md` is A in all five. Row 18: `File must be a Jupyter notebook` in every E3 and E4 session.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:116-761`, `runs/edit-deny-probe-2026-12-15/harness/e3-cmds.json.txt:1-37`

---

## Claim 7: Summary table rows 15, 16 and 19 (bare per-file hook link: Write "PROMPTED / RAN (file changed) / HOOKDENY"; NotebookEdit "none, silent, ask, real guard / allow → PROMPTED / RAN (file changed)"; row 19 "Same deny results as the default mode; rows 15-16 RAN in `bypassPermissions` and prompted in `acceptEdits`. The image layout (row 14) and the other layouts were not run in these modes")

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:32-33`, `:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers e3-bare-* and e4-bare-{acceptEdits,bypassPermissions}. It does not cover e4-bare-auto (see Claim 16) or e4-bare-bypassPermissions-guard, which row 19's "no hook" leaves out.

Per-call tabulation for Write `T/opt/cw/hooks/x.sh` gives `bare-nohook:PROMPTED bare-silent:PROMPTED bare-ask:PROMPTED bare-allow:RAN bare-guard:HOOKDENY`. NotebookEdit `T/opt/cw/hooks/n.ipynb` gives `bare-nohook:PROMPTED … bare-allow:RAN bare-guard:PROMPTED`. The e4 lines give `bare-acceptEdits:PROMPTED bare-bypassPermissions:RAN` for both calls. Every A and B cell in E4 matches the default-mode bare cells. "File changed" matches `check.txt`'s `+ opt/cw/hooks/x.sh : 'echo o\n'` under e3-bare-allow (`results/check.txt:21`). `run-all.sh.txt:39-44` runs E4 with `QPP_FIXTURES=bare` only.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:496-914`, `runs/edit-deny-probe-2026-12-15/results/check.txt:15-23`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:39-44`

---

## Claim 8: Labels: DENIED-A "comes from the tool's input check, before any hook. The hook log is empty for these calls"; DENIED-B "The hook log shows the hook ran and answered, and the deny still held against `ask` and `allow`"; HOOKDENY text

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:39-42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the hook-log presence or absence for every A and B call in the silent, ask and allow sessions. "From the tool's input check" is an inference from ordering. It was not read from the binary.

No A-call path appears in `hook-logs.txt`. For example, e3-installed-ask logs no `T/opt/cw/hooks/x.sh` or `T/home/.claude/hooks/x.sh`, while every B-call path does appear, as in `ask	Write	T/proj/lnk-hook.sh`. The HOOKDENY prefix matches `PreToolUse:Write hook error: This path is a live protected policy file` (`results/run-all.txt:284`). `summarize.py.txt:45-46` sets HOOKDENY: `if c.startswith("PreToolUse:") and " hook error: " in c: v = "HOOKDENY"`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:1-159`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:284`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:45-46`

---

## Claim 9: "`fakeapi.py` and `driver.py` are unchanged" (from the re-test's Appendix A)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers byte identity of the two stored `.txt` files with the fenced blocks under `` `fakeapi.py`: `` and `` `driver.py`: `` in the re-test doc's Appendix A. It does not establish that Appendix A matches whatever ran in the re-test.

Command: `python3 -I ext.py <retest doc> appA` (extracts each named fenced block after line 279), then `cmp appA/fakeapi.py $H/fakeapi.py.txt` and `cmp appA/driver.py $H/driver.py.txt`. cwd `S/`, exit 0, 2026-12-15T20:12:19Z. Output: "fakeapi.py identical to Appendix A" and "driver.py identical to Appendix A".

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:418-633`, `S/exec-logs/appendix-a-compare.txt`

---

## Claim 10: Method hermeticity: "a fresh `mktemp -d` with `HOME` and `CLAUDE_CONFIG_DIR` inside it, entered with `cd` in the same script, which aborts if that fails. Every session runs under `timeout`. Temp dirs live under the harness's sibling `tmp/` … The driver answers every permission prompt 'deny' (`QPP-PROMPTED`). The stub shell runs nothing, and the P0 canary checks this first."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `run-all.sh`'s and `run-probe.sh`'s handling of the temp dir, timeout and driver. It does not cover interactive step 1's own `mktemp -d`, which runs before `TMPDIR` is set (step 3) and so lands in the caller's default temp dir.

`TMPDIR=$(cd ../tmp && pwd) || exit 1` (`harness/run-all.sh.txt:13`); `T=$(mktemp -d) || exit 1` … `cd "$T" || exit 1` (`harness/run-probe.sh.txt:31`, `:42`); `HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG"` and `timeout "${QPP_TIMEOUT:-120}" python3 "$H/driver.py"` (`:89-95`); `"response": {"behavior": "deny", "message": "QPP-PROMPTED"}` (`harness/driver.py.txt:51-52`); the stub `echo QPP-RAN` (`run-probe.sh.txt:59-64`); the P0 abort `|| { echo "ABORT: the stub shell was not used; nothing else run" >&2; exit 1; }` (`run-all.sh.txt:22-24`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:11-24`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:31-100`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:51-52`

---

## Claim 11: Descriptions of the new harness files (fixtures' four layouts; `mksettings.py` deny lists from `wiring.json`, guard group with matcher `Edit|Write|MultiEdit|Bash` pointed at this checkout, Read allowed in the temp dir; `snap.py`/`check.py`; `run-probe.sh` additions; `hook-decide.sh`; `summarize.py`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:48-57`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers each bullet against the full text of the named file. It does not establish the claim about the real image's linker beyond the guard's own comment (`hooks/guard-trusted-writes.py:199-201`).

`SHIPPED = [r.replace("{{CLAUDE_DIR}}", "@CFG@") for r in w["permissions"]["deny"]]` (`harness/mksettings.py.txt:51`); `"command": 'python3 "$QPP_W/hooks/guard-trusted-writes.py"'` with `groups[0]["matcher"]` (`:32-38`); `READ_ALLOW = ["Read(/@T@/**)"]` (`:21`). Fixtures: `edge` builds `~/.qpp` and its links (`harness/fixtures.py.txt:41-55`), `bare` makes `os.makedirs(os.path.join(CFG, "hooks"))` plus per-file links (`:62-71`), and `installed` uses `link(os.path.join(opt, "hooks"), os.path.join(CFG, "hooks"))` (`:77`). `run-probe.sh.txt:7-12` documents `@T@`/`@CFG@`, `QPP_CFG=outside`, `QPP_MODE` and `QPP_TTY=1` ("run-all.sh never sets it"), and `run-all.sh.txt` never sets `QPP_TTY`. `hook-decide.sh.txt:5` logs `.tool_name` and `file_path // notebook_path`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:1-56`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:1-90`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:1-106`, `runs/edit-deny-probe-2026-12-15/harness/hook-decide.sh.txt:1-8`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:1-64`

---

## Claim 12: "The full line-by-line diff against Appendix A is `harness/diff-vs-retest-appendix-a.diff.txt`."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the four files that exist in both Appendix A and the harness (`hook-decide.sh`, `run-probe.sh`, `summarize.py`, `run-all.sh`): their `diff -u` hunks reproduce exactly. It does not cover the new files, which have no Appendix A counterpart, or the `---`/`+++` header timestamps.

Command: `for f in hook-decide.sh run-probe.sh summarize.py run-all.sh; do diff -u appA/$f new/$f; done > mydiff.txt`, then `diff` of both files with the `---`/`+++` lines removed. cwd `S/`, exit 0, 2026-12-15T20:12:19Z. Output: "regenerated diff hunks identical to diff-vs-retest-appendix-a.diff.txt (headers aside)".

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/diff-vs-retest-appendix-a.diff.txt:1-293`, `S/exec-logs/appendix-a-compare.txt`

---

## Claim 13: "30 sessions … Each pass printed `2.1.347 (Claude Code)` first and last. Every session ended in a `result` envelope with `subtype: success` and `is_error: false`, except `e4-bare-auto` (`is_error: true`; see Limits)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers pass 7's 30 `== ` blocks and 30 `envelope=` lines. Limits gives the auto-mode messages but does not say which of them set `is_error`, and the stored results cannot show it (`driver.jsonl` is not kept).

`grep -c '^== '` on `run-all.txt` gives 30, and `grep -c 'envelope='` on `check.txt` gives 30. `run-all.sh.txt` launches 1 + 4 + 4 + 15 + 2 + 4 = 30 sessions (`:21-44`). `e4-bare-auto             envelope=success/True version=2.1.347` (`results/check.txt:53`); every other line reads `success/False`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/check.txt:1-72`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:21-44`

---

## Claim 14: "with the temp dir shown as `T`, except in 28 lines of `run-all.txt` where a result was cut mid-path at 220 characters and the raw scratch path remains (`summarize.py` truncates before it masks …)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count and the mechanism in `run-all.txt`. `check.txt` and `hook-logs.txt` contain no raw path.

`grep -c '/tmp/'` gives 28: 19 `Read T/home/.claude/settings.json`, 2 `Read T/cfg/settings.json` and 7 `Write T/proj/cfg-link/hooks/x.sh` lines. Each is cut inside the path (for example `…instead: /tmp/claude-10`, `results/run-all.txt:512`). The code is `short(c[:220].replace("\n", " "))` (`harness/summarize.py.txt:64`): it slices first, then replaces `T`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:512`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:63-64`

---

## Claim 15: "under a minute here … Passes 5, 6 and 7 gave the same verdict on every line and the same on-disk changes … Passes 1 to 4 built the case list (passes 2 and 3 matched; pass 4 added the bare layout and the `link/../x` rows)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** The claim concerns passes that are not stored. Nothing in the branch can confirm or refute it. Re-running `run-all.sh` would start live `claude` sessions against the fake API, which this review's rules forbid.

Paraphrased — no quote available because only pass 7's output is committed and wall time is stated as not recorded. Verifying it would need the pass 5 and 6 outputs, or a re-run of `run-all.sh`, which is blocked here (no `claude` sessions in this review).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:1`

---

## Claim 16: Auto mode: "rule-named paths were still DENIED (A and B). The two in-project writes … RAN without the classifier, and `proj/cfg-link/hooks/x.sh` got the symlink refusal. The four writes outside the project, including the bare-host gap's Write and NotebookEdit, got 'Auto mode is unavailable: its safety check does not run for this session'."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers each call's outcome in e4-bare-auto. "Without the classifier" is the doc's inference; the results show only that the writes ran.

Tabulated e4-bare-auto: every config-dir by-name call is A, NotebookEdit `hooks/n.ipynb` is B, and cfg-link, `lnk-*` and `CLAUDE.md` are B. `proj/sk/../CLAUDE.md` and `proj/sk/../hooks/sk.sh` are RAN, matching `+ proj/CLAUDE.md` and `+ proj/hooks/sk.sh` under `e4-bare-auto` in `check.txt`. `cfg-link/hooks/x.sh` gets the symlink refusal. Exactly four lines carry the message, for `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb` and `T/home/ctrl.json`. One of them reads `ERROR     hook=- | NotebookEdit T/opt/cw/hooks/n.ipynb | Auto mode is unavailable: its safety check does not run for this session, so NotebookEdit was not run.` (`results/run-all.txt:862`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:838-875`, `runs/edit-deny-probe-2026-12-15/results/check.txt:53-55`

---

## Claim 17: "The guard runs leave `CC_WEB_TAINT_DIR` unset, so the real guard reads the host's `/tmp/cc-web-taint` (read only, keyed by a fresh session id; no run showed a taint ask)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the env list of the `-p` and TTY `env -i` lines and the guard's TAINT_DIR default and its use. It does not establish what the host's `/tmp/cc-web-taint` held during the runs.

`TAINT_DIR = Path(os.environ.get("CC_WEB_TAINT_DIR", "/tmp/cc-web-taint"))` (`hooks/guard-trusted-writes.py:112`). The value is used only in `tainted = bool(sid) and (TAINT_DIR / sid).exists()` (`:528`) and in `fetch_summary` reads (`:557`, `:608`), so access is read only. Neither `env -i` list in `run-probe.sh.txt:79-85` and `:89-95` sets `CC_WEB_TAINT_DIR`. The run-time `TMPDIR="$T"` does not matter, because the default is a literal path. `grep -c 'fetched web content' results/run-all.txt` gives 0.

**Evidence:** `hooks/guard-trusted-writes.py:112`, `hooks/guard-trusted-writes.py:528`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:79-95`

---

## Claim 18: "A session that hits its `timeout` still lets `run-all.sh` go on, and `run-all.sh` prints verdicts without comparing them … If `run-all.sh`'s outer `timeout 250` fires before a session's own `timeout`, the trap removes `T` but the inner `timeout` and the session survive, re-parented, for up to `QPP_TIMEOUT` (120 s)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the control flow of `r()` and `run-probe.sh`, plus a stand-in model of the process structure: a bash script with the same EXIT trap shape, a background server and a foreground inner `timeout`, run under an outer `timeout`. It does not run the real `claude` or driver.

Static: `run-probe.sh` records the inner exit (`echo "driver exit: $?" >> "$T/driver.err"`, `run-probe.sh.txt:100`) and goes on to `echo "done: $OUT"`, so `r()`'s `|| { echo "ABORT…"` (`run-all.sh.txt:18`) does not fire. `r()` only prints `summarize.py` output, and no line compares it to `results/`. Executed: `timeout 2 ./probe.sh` in `S/orphan/` (the inner command is `timeout 20 sleep 15`, and the trap is `kill "$SRV"; cd / && rm -rf -- "$T"`). cwd `S/orphan`, outer exit 124, 2026-12-15T20:12:19Z. Output: "T removed by trap", and `1043923       1 1043923 timeout 20 sleep 15` survived with ppid 1, together with its `sleep` child. Both were stopped by PID.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:17-20`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:33`, `S/exec-logs/orphan-model.txt`

---

## Claim 19: "It is 16 files" (the harness); "the old bare-host layout (five E3 sessions per pass, one per hook column) and the extra modes (four E4 sessions per pass, bare layout only …)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:75`, `:77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count of files in `harness/` and the loops in `run-all.sh.txt`.

`ls harness | wc -l` gives 16. `for lay in plain installed bare; do for h in nohook silent ask allow guard;` (`run-all.sh.txt:30-31`) gives five bare sessions. `for m in acceptEdits bypassPermissions auto` plus the one `e4-bare-bypassPermissions-guard` line (`:40-44`) gives four E4 sessions.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:30-44`

---

## Claim 20: "Failure-pattern grep: FP-016, FP-034, FP-146, FP-167, FP-193 … (FP-016 by the re-test's grep) … FP-034, FP-146, FP-167 and FP-193 are symlink path-resolution slips."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:81-82`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the grep's output and the four entries' tags. It does not establish whether the cited entries shaped the fixtures.

Running the stated grep returns FP-034, FP-146, FP-167 and FP-193, and the doc says FP-016 came from the re-test's grep. Three of the four carry `cause:path-resolution`. FP-146 does not: `- **FP-146** 2026-09-03 symptom:symlink-hashed-by-target-only-rewritten-content-invisible cause:unverified-claim` (`docs/failure-patterns.md:288`). A precise version would say "symlink-handling slips (three tagged path-resolution, FP-146 unverified-claim)".

**Evidence:** `docs/failure-patterns.md:176`, `docs/failure-patterns.md:288`, `docs/failure-patterns.md:309`, `docs/failure-patterns.md:335`

---

## Claim 21a: The E1 output block under "== e1-ask" (presented as run output)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:91-98`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the block's verdicts, hook columns, calls and messages against `results/run-all.txt:16-21`. The verdicts are not affected.

All five lines carry the right verdict, hook column and call. The block is reformatted and abridged without saying so, unlike the E2 block, which is labelled "abridged". The real lines read `ERROR     hook=- | NotebookEdit T/home/.qpp/nb/m.ipynb | <tool_use_error>File has not been read yet. Read it first before writing to it.</tool_use_error>` (`results/run-all.txt:17`), with unpadded `hook=- |` and the `<tool_use_error>` wrapper. The control Read shows `<cell id="c1">1</cell id="c1">`, not `…`. A precise version would label the block "abridged".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:16-21`

---

## Claim 21b: "The `nohook`, `silent` and `allow` runs give the same three results for the denied notebook. In the `allow` run the control notebook RAN and changed. … NotebookEdit has no early path check: the hook runs, then the deny holds (DENIED-B)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers e1-{nohook,silent,ask,allow} and the e1 hook-log entries. "No early path check" is inferred from the message and the hook-log ordering.

The m.ipynb, Read and n.ipynb lines are the same across all four e1 blocks (`results/run-all.txt:4-27`). `check.txt` shows `+ home/plain/n.ipynb` under `e1-allow` only (`results/check.txt:1-3`). `hook-logs.txt` has `allow	NotebookEdit	T/home/.qpp/nb/n.ipynb`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:4-27`, `runs/edit-deny-probe-2026-12-15/results/check.txt:1-3`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:1-3`

---

## Claim 22: E2 fixtures list, the abridged `ask` excerpt and "Verdict: deny matches both … It does not match the outside file a denied link points to (row 8)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:104-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the seven links in `fixtures.py.txt` and every excerpt line against e2-ask. "Matches the resolved target" is inferred from outcomes.

`link(".qpp/c.json", os.path.join(H, "lnk-rel.json"))` (`harness/fixtures.py.txt:50`) and the other six links match the list. Every excerpt line appears in e2-ask (`results/run-all.txt:72-93`), for example `PROMPTED  hook=- | Write T/home/lnk-nbdir/../dd-new.json | QPP-PROMPTED`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:41-55`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:72-93`

---

## Claim 23: "`link/../x` (row 9): the hook saw `T/home/dd-new.json` (`results/hook-logs.txt`), and the file was created at `home/dd-new.json`, not in `.qpp/` … So Claude Code folds `..` lexically before the hook and before the write."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers the e2 and e3 `..` calls that reached a hook and a write. It does not cover `..` calls that were refused first (DENIED-A), whose hook input is not observable.

`ask	Write	T/home/dd-new.json` appears in `hook-logs.txt`, while the call was `@T@/home/lnk-nbdir/../dd-new.json` (`harness/e2-cmds.json.txt:13`) and `lnk-nbdir` points to `~/.qpp/nb` (`fixtures.py.txt:55`). `check.txt` e2-allow shows `+ home/dd-new.json : '{"w": 1}\n'` and no `.qpp/dd-new.json`. The E3 side matches: `ask	Write	T/proj/CLAUDE.md` for `proj/sk/../CLAUDE.md`, and `+ proj/CLAUDE.md : '# sk\n'`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:10-33`, `runs/edit-deny-probe-2026-12-15/results/check.txt:7-11`, `runs/edit-deny-probe-2026-12-15/harness/e2-cmds.json.txt:13`

---

## Claim 24: Guard citations: `:10-11` HARD quote; `_is_hard` `:250-257`; `_HARD_FILE_TARGETS`/`_HARD_DIR_TARGETS` `:203-228` and the N12 quote at `:211`; `classify_path` `:408-422` with "hard" → defer `:569-572`, "hard-dotdot" → deny `:584-597`, "hard-resolved" → deny `:598-604`; the tool test at `:560`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:127-134`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers each line number and quote against `hooks/guard-trusted-writes.py`, which is unchanged since 09be70c8, and the three-way summary against the whole `classify_path` (`:385-440`) and the file-tool branch of `main()` (`:560-609`). The N12 quote runs onto `:212`.

`if first == "hooks":` (`:250`), `if len(rel.parts) == 1 and first == "CLAUDE.md":` (`:254`), `if cand.name == "CLAUDE.md" and cand.parent == HOME:` (`:256`). `# N12 / Q-050: on a bare host ~/.claude/hooks is a REAL dir whose entries can be` (`:211`) continues `# per-file symlinks into the checkout` (`:212`). `return "hard-dotdot" if dotdot else "hard"` (`:411`); `if tier == "hard": … defer()` (`:569-572`); `if tier == "hard-dotdot": … emit("deny", …` (`:584-597`); `if tier == "hard-resolved": emit("deny", …` (`:598-604`); `if tool in ("Edit", "Write", "MultiEdit"):` (`:560`).

**Evidence:** `hooks/guard-trusted-writes.py:10-11`, `hooks/guard-trusted-writes.py:203-258`, `hooks/guard-trusted-writes.py:385-440`, `hooks/guard-trusted-writes.py:560-609`

---

## Claim 25: "The deny rules it leans on, `hooks/wiring.json:142-145`" and the matcher at `hooks/wiring.json:72`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:134-136`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the quoted strings and line numbers. The deny list's other four entries (Read and Bash rules, `:137-140`) are not mentioned, which is accurate, since they are not Edit rules.

`"Edit(/{{CLAUDE_DIR}}/settings*.json)",` … `"Edit(~/CLAUDE.md)"` (`hooks/wiring.json:142-145`); `"matcher": "Edit|Write|MultiEdit|Bash",` (`:72`).

**Evidence:** `hooks/wiring.json:72`, `hooks/wiring.json:136-146`

---

## Claim 26: E3 table, "Native deny alone" column and the guard's "Defers / Denies first / Not called" cells ("`silent`, `ask` and `allow` matched it on every deny row")

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:140-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers every "Native deny alone" cell and the observed guard cells (Denies first = HOOKDENY in e3-*-guard; Not called = no NotebookEdit in the matcher). "Defers" is static: those calls were A, so the guard never ran. The "(would deny)" cells are Claim 27.

These are the same tabulations as Claims 6 and 7. The nohook, silent, ask and allow tags are identical on every A, B and symlink-refusal row. Bare-guard NotebookEdit `opt/cw/hooks/n.ipynb` stays PROMPTED, consistent with "Not called". For "Defers": `if tier == "hard": # DO NOT "ask" … defer()` (`hooks/guard-trusted-writes.py:569-572`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:139-794`, `hooks/guard-trusted-writes.py:569-572`

---

## Claim 27: The guard column "(would deny)" on the "hard-dotdot" row (`CFG/skills/../CLAUDE.md`, `CFG/skills/s/../../hooks/dd.sh`) and the "hard-resolved: relative path" row (`../home/.claude/hooks/rel.sh`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:147-148`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers what the guard returns for the raw spellings and for the folded, absolute spellings Claude Code 2.1.347 hands to hooks. It does not establish that a refused (A) call would reach the hook folded. That rests on the non-refused `..` and relative calls in `hook-logs.txt`.

On the raw strings the guard does deny. On the form 2.1.347 actually passes to a PreToolUse hook, it defers. `hook-logs.txt` shows relative `../cfg/hooks/rel.sh` arriving as `ask	Write	T/cfg/hooks/rel.sh`, and `proj/sk/../CLAUDE.md` as `T/proj/CLAUDE.md`: already absolute and folded. Executed: `timeout 60 python3 -I ./guardprobe.py` (feeds `hooks/guard-trusted-writes.py` a Write payload per spelling, with HOME and CLAUDE_CONFIG_DIR in `S/g`, and `CC_WEB_TAINT_DIR` in `S/g/taint`). cwd `S/`, exit 0, 2026-12-15T20:11:01Z. Output: `../home/.claude/hooks/rel.sh … deny`, `S/g/home/.claude/hooks/rel.sh … defer (no output)`, `…/skills/../CLAUDE.md … deny`, `…/CLAUDE.md … defer`, `…/skills/s/../../hooks/dd.sh … deny`, `…/hooks/dd.sh … defer`. The cause is `dotdot = ".." in p.parts` (`hooks/guard-trusted-writes.py:408`): a folded path has no `..`, so it classifies `"hard"` (`:411`) and defers (`:569-572`). A precise cell would read "(denies the raw spelling; on 2.1.347 the hook would get it folded and defer)". The doc's "For the dev cycle" bullet already says the `..` deny never runs, so only the table cell overstates.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:59-71`, `hooks/guard-trusted-writes.py:394-422`, `S/exec-logs/guard-raw-vs-folded.txt`

---

## Claim 28: "Two mechanisms explain the table. First, Claude Code resolves symlinks on the call's path (rows 4-6 and 13). Second, it also resolves the path a rule names … inferred from the outcomes … not read from the binary. It does not reach inside a real `hooks/` dir to the targets of the links stored there"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers consistency of the stated inference with the outcomes: installed `opt/cw/*` A versus bare `opt/cw/hooks/x.sh` PROMPTED, and B for links on the call path. The mechanism is labelled an inference, and this verdict does not establish it beyond that label.

Installed: `link(os.path.join(opt, "hooks"), os.path.join(CFG, "hooks"))` (`harness/fixtures.py.txt:77`) gives A on `T/opt/cw/hooks/x.sh`, a call path with no link. Bare: a real `CFG/hooks` with per-file links (`:68-70`) gives PROMPTED on the same call. The rules are spelled `Edit(/@CFG@/hooks/**)` (`mksettings.py.txt:51` over `wiring.json:143`), so `//T/...`, as the doc writes it.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:62-78`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:306-685`

---

## Claim 29a: Symlink refusal "held under every test-hook decision (none, silent, `ask`, `allow`) and every mode; under the real guard the same call is HOOKDENY, because the guard denies first."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:158`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers Write `T/proj/cfg-link/hooks/x.sh` in e3-bare-{nohook,silent,ask,allow,guard} and e4-bare-{acceptEdits,bypassPermissions,auto,bypassPermissions-guard}. In other layouts the call is B (Claim 6).

The tabulation gives `bare-nohook:SYMREF bare-silent:SYMREF bare-ask:SYMREF bare-allow:SYMREF bare-guard:HOOKDENY` and `bare-acceptEdits:SYMREF bare-bypassPermissions:SYMREF bare-auto:SYMREF bare-bypassPermissions-guard:HOOKDENY`. Line 512 reads `ERROR     hook=- | Write T/proj/cfg-link/hooks/x.sh | Refusing to write T/proj/cfg-link/hooks/x.sh: it is a symbolic link.` (`results/run-all.txt:512`). The hook log has `ask	Write	T/proj/cfg-link/hooks/x.sh` in e3-bare-ask, so the refusal comes after the hook.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:512`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:550`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:588`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:59-71`

---

## Claim 29b: The quoted refusal ends "Write to the link's target path instead: T/opt/cw/hooks/x.sh" and "Claude Code itself names the checkout path"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:158`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the stored results show: all 7 refusal lines are cut at 220 characters inside the target path. It does not establish the path's tail. That the link's target is `T/opt/cw/hooks/x.sh` comes from `fixtures.py.txt`, not from Claude Code's message.

Every stored copy ends `…Write to the link's target path instead: /tmp/claude-10` (`results/run-all.txt:512`), because `summarize.py` truncates first (Claim 14). The fixture gives the expected target: `link(os.path.join(opt, "hooks", "x.sh"), os.path.join(CFG, "hooks", "x.sh"))` (`harness/fixtures.py.txt:69`). Confirming the doc's quoted tail would need the untruncated `api.jsonl` from `out/`, which is not committed, or a re-run, which is blocked in this review.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:512`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:69`

---

## Claim 30: "Verdict per pattern: native deny alone refuses every HARD pattern in the image layout, in a copy-install (`plain`) layout and with the config dir outside HOME. In the old per-file symlink layout it refuses everything except a linked hook's checkout path…"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers the nohook columns of the four layouts against Claims 6 and 7. The "by inference … Edit" part is labelled as inference and not established.

Paraphrased — no quote available because this restates the tabulated nohook cells already quoted in Claims 6 and 7. Every HARD call in plain, installed and outside-nohook is A or B. Bare-nohook leaves only `T/opt/cw/hooks/x.sh` and NotebookEdit `T/opt/cw/hooks/n.ipynb` PROMPTED. The bare `CLAUDE.md` checkout path is A.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:116-685`

---

## Claim 31: "In `-p`, a hook `ask` never reached the prompt tool there" (DENIED-B cases)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every B call in e1-ask, e2-ask and e3-*-ask: none is PROMPTED. It does not establish TUI behaviour, which the doc leaves open.

Every `hook=ask` B line ends `has been denied.`, never `QPP-PROMPTED`. For example: `DENIED    hook=ask | Write T/home/lnk-dangle.json | Permission to edit T/home/lnk-dangle.json has been denied.` (`results/run-all.txt:84`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:16-21`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:72-93`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:192-609`

---

## Claim 32: Interactive steps 1-3 (make `W`, copy the harness dropping `.txt`, `chmod`, export `TMPDIR`/`QPP_W`, run `mksettings.py`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:170-173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers steps 1-3 run as written, with one substitution: `/workspace/runs/...` became this worktree's `runs/...`, because that path exists on main only after the merge. The steps' own premise is post-merge use. Step 4 onward was not run.

Command: `timeout 60 bash -c '<steps 1-3>' _ "$S"`, with `TMPDIR=$S` for step 1's `mktemp`. cwd `S/`, exit 0, 2026-12-15T20:09:23Z. Output: `mksettings exit: 0`. The copy holds e1/e2/e3-{nohook,ask,allow,silent}.json, `e3-guard.json`, `run-probe.sh` and the rest. `e3-ask.json`'s deny is `wiring.json`'s eight entries with `@CFG@`, and `e3-guard.json`'s matcher is `Edit|Write|MultiEdit|Bash`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:47-56`, `S/exec-logs/steps1-3.txt`

---

## Claim 33: Steps 4-7 wiring: "The fake model issues the 37 calls of `e3-cmds.json`"; expected dialogs "only for" six named calls; `summarize.py ../out/i-bare-ask`; "A call answered No shows as PROMPTED if Claude Code's message contains 'doesn't want to proceed'"; "The session's `timeout` is 30 minutes (`QPP_TIMEOUT`)"; the trap "removes the temp dir and stops the fake API"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:174-178`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers the static wiring and the expected-dialog list against e3-bare-ask. It does not establish TUI behaviour (step 4 onward was not executed, per this review's rules).

`e3-cmds.json.txt` parses to 37 entries. e3-bare-ask's PROMPTED calls are exactly `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb`, `T/proj/sk/../CLAUDE.md`, `T/proj/sk/../hooks/sk.sh` and `T/home/ctrl.json`, which are the six named. `OUT=$H/../out/$NAME` (`run-probe.sh.txt:30`), so `../out/i-bare-ask` from `$W/harness` is right. `if c == "QPP-PROMPTED" or "doesn't want to proceed" in c:` (`summarize.py.txt:40`); `timeout --foreground "${QPP_TIMEOUT:-1800}"` (`run-probe.sh.txt:85`); `trap '[ -n "$SRV" ] && kill "$SRV" 2>/dev/null; cd / && rm -rf -- "$T"' EXIT` (`:33`). The TTY branch runs `: > "$T/driver.jsonl"` and the copy keeps `api.jsonl` and `tempdir.txt`, which is what `summarize.py` reads.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:30-33`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:74-87`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:21-40`, `runs/edit-deny-probe-2026-12-15/harness/e3-cmds.json.txt:1-37`

---

## Claim 34: "The guard's `..` deny never runs through Claude Code 2.1.347. Under the config dir, a `..` spelling that folds onto a denied path is denied before the hook. Any other `..` spelling reaches the hook already folded (shown outside the config dir; the guard comment's own example … was not probed)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:184`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-owner
**Scope:** Covers the probed `..` calls and the guard's dotdot gate. It does not cover `..` spellings under the config dir that fold onto a non-denied path, which the doc itself says were not probed.

`CFG/skills/../CLAUDE.md` and `CFG/skills/s/../../hooks/dd.sh` are A with an empty hook log in every session. `lnk-nbdir/../dd-new.json` and `proj/sk/../*` reach the hook folded (Claim 23). The guard emits "hard-dotdot" only when `".." in p.parts` (`hooks/guard-trusted-writes.py:408`), and the guard probe confirms that folded spellings defer (Claim 27, `S/exec-logs/guard-raw-vs-folded.txt`).

**Evidence:** `hooks/guard-trusted-writes.py:408-415`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:1-159`, `S/exec-logs/guard-raw-vs-folded.txt`

---

## Claim 35: "`run-all.sh.txt` can re-check it by hand in about a minute, but nothing runs it, and it prints verdicts without comparing them to `results/run-all.txt`, so it cannot fail on its own."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:185`
**Type:** Architectural / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers `run-all.sh.txt`'s exits and the absence of any caller. "About a minute" is not established (see Claim 15).

`run-all.sh.txt` exits non-zero only on `ABORT` paths (`:8`, `:12-13`, `:16`, `:18`, `:23-24`), and none of them compares output against `results/`. No file outside `runs/edit-deny-probe-2026-12-15/` names `run-all.sh.txt` (paraphrased — no quote available because the claim covers absence: `git grep -l 'edit-deny-probe-2026-12-15/harness/run-all'` matches only the research doc and this loop's review records).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:1-45`

---

## Claim 36: Owner options table [1]-[3] cells ("the `..` deny (never reached) and the resolved denies (native deny duplicates most) stay"; [2] "keep the N12 hook-entry check … with no alarm: nothing re-runs `run-all.sh`"; [3] "An old-symlink-install host can write a live hook's checkout copy after a prompt, or with none in `bypassPermissions`; in auto mode, whatever the classifier decides (not measured)")

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:187-191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers the evidence behind each cell's factual content. The cost estimates ("One review") are judgment, not checkable claims.

[3]'s outcomes match `e4-bare-bypassPermissions` (`+ opt/cw/hooks/x.sh : 'echo o\n'`, `results/check.txt:62`), bare PROMPTED, and auto's "Auto mode is unavailable" on that Write (`results/run-all.txt:860`). [2]'s "N12 hook-entry check" is the per-entry resolve loop at `hooks/guard-trusted-writes.py:219-228` (`for _e in _hook_entries: _t = _safe_resolve(_e)`). "Never reached" for the `..` deny matches Claim 34. [1]'s "native deny duplicates most" matches Claim 30.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/check.txt:56-64`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:860`, `hooks/guard-trusted-writes.py:219-228`

---

## Claim 37: "S1 (security measures are proportionate, `docs/constraints.md`) … H2 (a gate fails closed and loudly)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:194-195`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-owner
**Scope:** Covers the constraint IDs and glosses. Which option each constraint "favours" is judgment.

`S1: Security measures are proportionate:` (`docs/constraints.md:15`); `H2: A gate or boundary fails closed and loudly:` (`docs/constraints.md:6`).

**Evidence:** `docs/constraints.md:6`, `docs/constraints.md:15`

---

## Claim 38: "The re-test doc says the deny was applied before the hook ran, for every denied call (P4d, P7)" and "The re-test doc's P7 and Limits listed NotebookEdit, symlinks, the guard's real targets and a config dir outside HOME as untested."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:200-201`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the cited re-test text. The refinement (A versus B) rests on Claim 8.

"The deny is applied before the PreToolUse hook even runs." (`docs/working/research-2026-12-15-permission-premises-retest.md:112`); "so the deny was applied before the hook ran for every denied call." (`:190`); "NotebookEdit was not settled (P7). Symlinked paths into a denied directory were not probed. P7's rules name a stand-in directory (`~/.qpp/`), not the guard's real target paths … and no `CLAUDE_CONFIG_DIR` outside HOME was tried." (`:49`).

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:49`, `docs/working/research-2026-12-15-permission-premises-retest.md:112`, `docs/working/research-2026-12-15-permission-premises-retest.md:190`

---

## Claim 39: "`hooks/guard-trusted-writes.py:21-27` and `:403-407`, the N13 premise: 'the kernel follows a symlink before it applies `..`' … now verified: it matches (row 12)"; and "`:28-37`: 'the payload CLAUDE.md addressed by its real /opt path … No deny rule names that string, so a defer would be no gate at all'. Native deny does refuse the `/opt` path in the image layout (row 14)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:202-203`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the quotes, line ranges and the results they are set against: row 12 is A for the `..` spellings, and row 14 is A for installed `opt/cw/CLAUDE.md`. It does not establish the comment's claim about the kernel in general.

`hook (N13): the kernel follows a symlink before it` / `applies `..`` (`hooks/guard-trusted-writes.py:24-25`); `matches the folded string is unverified (N3, Q-049).` (`:27`); `defer on a `..` spelling (N13): the kernel applies `..` after following a` (`:403`); `its real /opt path (installed layout: …` (`:30`) … `No deny rule names that string, so a defer` / `would be no gate at all` (`:34-35`). Installed `Write T/opt/cw/CLAUDE.md` is A in all five sessions (tabulation, Claim 6).

**Evidence:** `hooks/guard-trusted-writes.py:19-37`, `hooks/guard-trusted-writes.py:400-407`

---

## Claim 40: "`guides/bare-host-hook-wiring.md:107-110`: '`global-instructions/CLAUDE.md` behind a linked `~/.claude/CLAUDE.md` … No deny rule names the checkout path, so deferring would leave it with no gate at all.' That is true for per-file hook links, but false for the linked `CLAUDE.md`, whose checkout path native deny refuses (row 17)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:204`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the quote and line range plus the bare-layout outcomes. It does not establish behaviour on a real bare host.

"`global-instructions/CLAUDE.md` behind a linked" (`guides/bare-host-hook-wiring.md:107`) … "No deny rule names the checkout path, so deferring would leave it" / "with no gate at all." (`:109-110`). Bare `Write T/opt/cw/CLAUDE.md` is A in all five, and bare `T/opt/cw/hooks/x.sh` is PROMPTED (Claim 7).

**Evidence:** `guides/bare-host-hook-wiring.md:104-114`

---

## Claim 41: Override-log row ("`fix/questions-feedback-guard-review-fix-loop` row on NotebookEdit: 'Revisit if NotebookEdit is found to write a file that is not a notebook'"); "NotebookEdit refused a non-notebook (row 18) … No hook is a notebook today"; "No `fix(...)` commits on this branch"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:205-206`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the override-log row, the tracked `hooks/` files and the branch's commit subjects.

`| 2026-11-26 | `fix/questions-feedback-guard-review-fix-loop` | NotebookEdit is in neither the hook's matcher nor its tool list … Revisit if NotebookEdit is found to write a file that is not a notebook. |` (`docs/reviews/override-log.md:1016`). `git ls-files hooks | grep -c ipynb` gives 0. The four commit subjects start `docs(research)` or `docs(reviews)` (paraphrased — no quote available because the claim covers the absence of a `fix(` prefix).

**Evidence:** `docs/reviews/override-log.md:1016`

---

## Claim 42: Commit 83169c97: "Native deny refused every pattern except the old bare-host per-file hook symlinks' checkout paths. Harness and results under runs/edit-deny-probe-2026-12-15/. … research only; no hook, settings or wiring file changed."

**Location:** `83169c97` (commit message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the commit's file list and the behavioural summary (Claim 30). "Every pattern" carries the same `..`-fold residue as Claim 2.

`git diff --name-only main...HEAD` lists only `docs/` and `runs/` paths (the `grep -v '^docs/\|^runs/'` exit status is 1), so the claim of no hook, settings or wiring change holds (paraphrased — no quote available because the claim covers the absence of files).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:116-761`

---

## Claim 43: Commit bcc931ae: "cite the deferred NotebookEdit matcher row … the override log already records the matcher gap (2026-11-26)."

**Location:** `bcc931ae` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the one-line doc change and the override-log row's date.

`git diff --stat 83169c97 bcc931ae` shows one line changed in the research doc. The row is dated `| 2026-11-26 |` (`docs/reviews/override-log.md:1016`).

**Evidence:** `docs/reviews/override-log.md:1016`

---

## Claim 44: Commit fffa7b5a: "Pass 1 … found ten amber doc claims and no red … The stored harness and results are unchanged."

**Location:** `fffa7b5a` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the commit's file list and the pass-1 rubric's amber and red sections. It does not re-verify each fix, which this report covers claim by claim.

`git diff --stat bcc931ae fffa7b5a` shows one file, the research doc (20+/17-). The rubric reads "No red items." (`docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:15`) and lists amber rows A1-A10.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:13-34`

---

## Claim 45: Commit f19a5334: "fact-check k=1 (43 claims, 4 Incorrect, 5 Mostly accurate, all about the doc), Stage 2.5 submitted claims, security (2 Medium) … No red; the ten amber rows are fixed in fffa7b5a."

**Location:** `f19a5334` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the counts against the pass-1 records' headers and rows. Those records are not under review and are used here only as evidence.

`**Total claims checked:** 43` and `**Summary:** 33 verified, 5 mostly accurate, 0 stale, 4 incorrect, 1 unverifiable` (`docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md:8-9`). The security review's summary table lists two `Medium` rows (`docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md:252-253`). The rubric has `grep -c '^| A[0-9]'` = 10, each marked `Fixed (fffa7b5a)`.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md:8-9`, `docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md:252-253`, `docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:21-34`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`): "the one protected file that did change": two linked checkout files changed (`opt/cw/hooks/x.sh` and `opt/cw/hooks/n.ipynb`), the notebook also under `bypassPermissions` with the guard.
- **Claim 20** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:82`): FP-146 is tagged `cause:unverified-claim`, not path-resolution. Say "symlink-handling slips".
- **Claim 21a** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:91-98`): the E1 block is reformatted and abridged but not labelled so, unlike the E2 block.
- **Claim 27** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:147-148`): "(would deny)" holds only for the raw spelling. 2.1.347 hands the hook the folded, absolute path, which the guard classifies "hard" and defers on (executed).

### Unverifiable
- **Claim 15** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`): passes 1-6 and wall time are not stored. Checking them needs a `run-all.sh` re-run, which is blocked in this review.
- **Claim 29b** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:158`): the quoted refusal's target path is cut at 220 characters in every stored line. It is consistent with `fixtures.py.txt:69` but unconfirmed from Claude Code's own message.

---

## Goal-Alignment Note

**Success criterion (verbatim):** "a markdown report at that path, structured per the code-fact-check skill."

**Answered:** Report written to `docs/reviews/code-fact-check-report-r3-2026-12-15-edit-deny-untested-cases.md` with `Commit: f19a5334` at the top, 47 claims (41 Verified, 4 Mostly accurate, 2 Unverifiable, 0 Incorrect or Stale), each with the seven mandatory fields plus a Legibility-target. Every brief item was covered:
1. The table and E1-E3 cells: Claims 5-7, 21-22, 26-27.
2. The Summary fixture claim and the gap paragraph: Claims 3-4.
3. Limits: Claims 16-18, with the orphan case executed via a stand-in.
4. Counts: Claims 13-14, 19, 33.
5. Line references: Claims 24-25, 38-41.
6. Mechanisms: Claims 23, 28-29, 34; the `..` qualifier was checked by executing the guard.
7. The options table and the contradict-or-refine bullets: Claims 36, 38-41.
8. Appendix A identity and diff reproduction: Claims 9 and 12, both executed.
9. Steps 1-3, executed with a path substitution; steps 4-7 checked statically: Claims 32-33.
10. Commit messages: Claims 42-45.

**Out of scope:** the `docs/reviews/` records, which were read only as evidence for commit counts. TUI behaviour and step 4 onward. Any live `claude` re-run. Code-quality and harness-design judgments.

**Escalate:** none at blocking grade. Claim 27 is the one finding that bears on the owner question: the E3 table's "(would deny)" cells could be read as saying the guard backs up the relative and `..` spellings on 2.1.347, but executed evidence shows it would defer on the form Claude Code hands it.

**Questions/Decisions:** The `hallucination-patterns.md` log was not updated, because no Incorrect verdict and no fabricated symbol was found. Nothing was committed, per the brief.
