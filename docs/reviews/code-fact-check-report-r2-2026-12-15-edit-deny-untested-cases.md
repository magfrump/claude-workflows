Commit: 47f4152d

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases`)
**Scope:** `git diff main...HEAD` on `research/edit-deny-untested-cases` (HEAD 47f4152d; final confirming pass, iteration 3 of 3, Stage 1 replicate r2, self-read): `docs/working/research-2026-12-15-edit-deny-untested-cases.md`, `runs/edit-deny-probe-2026-12-15/harness/*.txt`, `runs/edit-deny-probe-2026-12-15/results/*.txt`, the messages of `git log main..HEAD`. `docs/reviews/*` (this loop's own records) are not under review; the rubric was read only to see what earlier passes changed.
**Checked:** 2026-12-15
**Total claims checked:** 50
**Summary:** 37 verified, 9 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`, 8 entries, mostly miscounted tallies). Every count in the doc and the commit messages was recounted by script (harness files, sessions, calls, unmasked lines, dialogs, review-claim tallies); none matches a logged pattern. The one Incorrect below is an ordering slip, not a fabricated symbol, so the log is not updated.

Execution provenance. Every executed check ran in this replicate's scratch dir `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r2/` (abbreviated `FC/`), never in the worktree, never with a `claude` binary, no network. Captured output:
- `FC/guard-exec.log`: `timeout 120 bash ./guard-exec.sh > guard-exec.log 2>&1`, cwd `FC/`, exit 0, 2026-12-15T20:31:47Z. Builds the `installed` and `bare` layouts with the stored `fixtures.py.txt` under `FC/`, then runs the real `hooks/guard-trusted-writes.py` (worktree copy) on 13 spellings per layout with `HOME`, `CLAUDE_CONFIG_DIR` and `CC_WEB_TAINT_DIR` inside the fixture dir; then once more with an unsearchable taint dir.
- `FC/steps123.log`: `timeout 60 bash ./steps123.sh > steps123.log 2>&1`, cwd `FC/`, exit 0, 2026-12-15T20:32:09Z. The doc's interactive steps 1-3 with the worktree path standing in for `/workspace` and `mktemp` rooted in `FC/`; then `run-probe.sh` with a bad shell-mode argument, which exits before any launch.
- `FC/orphan-mirror.log`: `timeout 30 bash ./orphan-mirror.sh > orphan-mirror.log 2>&1`, cwd `FC/`, exit 0, 2026-12-15T20:33:17Z. A stand-in for `run-all.sh`'s `timeout 250 ./run-probe.sh` around an EXIT trap and an inner `timeout`, with `sleep` as the session; survivors stopped by PID (`ps` afterwards shows none).
- `FC/cols.log`: `timeout 30 python3 -I cols.py <worktree>/runs/edit-deny-probe-2026-12-15/results/run-all.txt`, cwd `FC/`, exit 0, 2026-12-15T20:34:33Z. Per experiment and layout, every call's verdict in each hook column and E4 mode against the `nohook` column.
- `FC/counts.log`: counts and the Appendix A comparison (`appx-cmp.log`, a Python extraction of Appendix A's `fakeapi.py` and `driver.py` blocks compared byte for byte with the stored `.txt` files), cwd `FC/`, exit 0, 2026-12-15T20:35:19Z.

Abbreviations: `DOC` = `docs/working/research-2026-12-15-edit-deny-untested-cases.md`; `RES` = `runs/edit-deny-probe-2026-12-15/results/`; `HAR` = `runs/edit-deny-probe-2026-12-15/harness/`; `GUARD` = `hooks/guard-trusted-writes.py`.

---

## Claim 1: "Last verified: 2026-12-15 against main at 09be70c8, `claude --version` = `2.1.347 (Claude Code)` at the start and end of every `run-all.sh` pass"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:7`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the base commit and the stored pass's first and last lines; does not establish the earlier, unstored passes' version lines.
**Legibility-target:** for-orchestrator-synthesis

`git merge-base main HEAD` prints `09be70c89968ad7fdfcf7c6e0ed227a0fc6248ff`, and `git diff --stat 09be70c8 HEAD -- hooks/ guides/ docs/constraints.md` is empty, so the guard, wiring and guide cited are as at 09be70c8. `RES/run-all.txt:1` and `:914` are both `2.1.347 (Claude Code)`; `HAR/run-all.sh.txt:15` and `:45` are `claude --version`.

**Evidence:** `RES/run-all.txt:1`, `RES/run-all.txt:914`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:45`

---

## Claim 2: "Native `Edit(…)` deny rules, as `hooks/wiring.json` ships them, refused every Write, Edit and NotebookEdit call that names one of the guard's HARD-tier files, by every spelling tried (one bare-layout spelling was stopped by Claude Code's symlink-write check instead, under E3)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sentence's universal as written against the bare layout's checkout-path calls; does not dispute the next paragraph, which states the exception correctly.
**Legibility-target:** for-author

The guard's own HARD tier includes the checkout copy of a per-file-linked hook: `GUARD:32-33` lists "a hook script linked one file at a time into a real ~/.claude/hooks/ (N12)" under `resolved`, and `GUARD:223-226` adds each linked entry's resolved target to `_HARD_FILE_TARGETS`. Calls naming that file by its checkout spelling were not refused: `RES/run-all.txt:518` `PROMPTED  hook=- | Write T/opt/cw/hooks/x.sh | QPP-PROMPTED` and `:632` `RAN       hook=allow | Write T/opt/cw/hooks/x.sh | The file T/opt/cw/hooks/x.sh has been updated successfully.` The sentence's only stated exception is the symlink-write refusal. The same paragraph's last sentence and the next paragraph name the gap, so a full read is not misled, but the first sentence alone overclaims. Precise version: "… by every spelling tried, except a linked hook's checkout path in the old bare-host layout (below)".

**Evidence:** `DOC:12`, `DOC:14`, `hooks/guard-trusted-writes.py:28-36`, `hooks/guard-trusted-writes.py:219-228`, `RES/run-all.txt:518`, `RES/run-all.txt:632`

---

## Claim 3: Summary remainder: spellings covered (`..`, `//`, relative, file/dir/relative/dangling symlink, image layout by either path), modes ("acceptEdits and bypassPermissions, which were run in the bare layout only"), "No deny-rule-named fixture changed in any run; the two protected files that did change (`opt/cw/hooks/x.sh` and `n.ipynb`) are the bare-layout gap below"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every stored session's verdicts and on-disk changes; does not establish behaviour of spellings or layouts not in the command lists (Claim 17).
**Legibility-target:** for-orchestrator-synthesis

`FC/cols.log` shows every nohook DENIED row stays DENIED (same A/B kind) under silent, ask, allow and, in the bare layout, under acceptEdits, bypassPermissions and auto; `HAR/run-all.sh.txt:41-44` runs the modes only with `QPP_FIXTURES=bare`. `RES/check.txt` lists every changed fixture; the only changes under a deny-rule-named path are none, and the protected changes are `RES/check.txt:16-17,20-21` (`opt/cw/hooks/n.ipynb`, `opt/cw/hooks/x.sh`, in `e3-bare-allow`) and `:57-58,61-62` (`e4-bare-bypassPermissions`). Other changes are unprotected in their layout (paraphrased — no quote available because the claim spans the whole file: `cfg/hooks/rel.sh` is not the config dir outside `e3-outside`, and `opt/cw/*` in the plain layout is a new file no link makes live, per `HAR/fixtures.py.txt:59-62`).

**Evidence:** `FC/cols.log`, `RES/check.txt:1-72`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:41-44`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:56-88`

---

## Claim 4: "One layout is not covered natively: the old bare-host symlink install … Write to a linked hook's checkout path is not denied (it prompts, and runs under an `allow` hook or in `bypassPermissions` …). The guard denies that Write itself. NotebookEdit on the same path is caught by neither … it only edits `.ipynb` files, which no hook is. The copy-based `install.sh` replaces that layout (`guides/bare-host-hook-wiring.md:104-114`)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:14`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored bare-layout runs, the guard matcher and the guide range; does not establish Edit on the checkout path (not probed; the doc says so at `:152`).
**Legibility-target:** for-orchestrator-synthesis

`RES/run-all.txt:518`, `:556`, `:594` PROMPTED; `:632` and `:822` RAN; `:670` `HOOKDENY  hook=- | Write T/opt/cw/hooks/x.sh`; `:672` `PROMPTED  hook=- | NotebookEdit T/opt/cw/hooks/n.ipynb` under the guard. `hooks/wiring.json:72` `"matcher": "Edit|Write|MultiEdit|Bash"`. `ls hooks | grep -ci ipynb` prints 0. `RES/run-all.txt:145` `File must be a Jupyter notebook (.ipynb file).` `guides/bare-host-hook-wiring.md:104` opens "**Still on the old symlink install? …**" and `:113-114` "Running `install.sh` replaces the links with copies".

**Evidence:** `RES/run-all.txt:518-672`, `RES/run-all.txt:822`, `hooks/wiring.json:72`, `guides/bare-host-hook-wiring.md:104-114`

---

## Claim 5: Summary table rows 1-9 (E1 and E2), including hook columns and results

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:18-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every E1/E2 row's tool, hook column and result against `RES/run-all.txt`, `RES/hook-logs.txt` and `RES/check.txt`; does not establish the interactive TUI.
**Legibility-target:** for-orchestrator-synthesis

Row 1: `RES/run-all.txt:5,11,17,23` `File has not been read yet`. Row 2: `:7,13,19,25` `Permission to edit T/home/.qpp/nb/n.ipynb has been denied.`, with `RES/hook-logs.txt:2,5,8` showing the hook ran. Row 3: `:9,15,21` PROMPTED, `:27` `RAN hook=allow … Updated cell c1 with 2`, `RES/check.txt:2-3`. Rows 4-6: `:30-40` and their silent/ask/allow copies DENIED-B, hook-logged at `RES/hook-logs.txt:11-18`. Row 7: `:43,46` DENIED-A with no hook-log line. Row 8: `:45,67,89` PROMPTED, `:111` RAN, `RES/check.txt:8,11`. Row 9: `:41,63,85` PROMPTED, `:107` RAN, `RES/hook-logs.txt:19` `allow	Write	T/home/dd-new.json`, `RES/check.txt:10` `+ home/dd-new.json`. `FC/cols.log`: silent and ask differ from nohook on 0 calls; allow only on the four control/outside calls.

**Evidence:** `FC/cols.log`, `RES/run-all.txt:4-115`, `RES/hook-logs.txt:1-45`, `RES/check.txt:1-14`

---

## Claim 6: Summary table rows 10-18 (E3), including "all three layouts", "(run with no hook and with the real guard only)", "DENIED-B / HOOKDENY", "PROMPTED / RAN (file changed) / HOOKDENY", "all five"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:27-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's calls in each listed layout and column; does not establish rows for layouts not built (Claim 17).
**Legibility-target:** for-orchestrator-synthesis

`FC/cols.log` gives, per layout, zero differences between nohook and silent/ask; allow differs only on PROMPTED→RAN calls; guard differs only on the five link/dangling calls (`DENIED-B`→`HOOKDENY`) plus, in bare, the symlink refusal and `Write T/opt/cw/hooks/x.sh` (`PROMPTED`→`HOOKDENY`). `HAR/run-all.sh.txt:36-38` runs `e3-outside` for `nohook guard` only. Row 15: `RES/run-all.txt:518,556,594` PROMPTED, `:632` RAN, `:670` HOOKDENY. Row 16: `:520,558,596,672` PROMPTED, `:634` RAN. Row 17: `:524,562,600,638,676` DENIED-A. Row 18: e.g. `:145` ERROR "File must be a Jupyter notebook". Row 13's bare caveat: `:512` `Refusing to write T/proj/cfg-link/hooks/x.sh: it is a symbolic link.` The `settings*.json` "new" file and dangling links are real: `HAR/fixtures.py.txt:86-88` links `proj/lnk-sl.json` and `proj/lnk-hook.sh` to files no layout creates.

**Evidence:** `FC/cols.log`, `RES/run-all.txt:116-761`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:56-88`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:31-38`

---

## Claim 7: Row 19: "Rows 10-17's calls in the bare layout only, in `bypassPermissions` / `acceptEdits`, no hook … Same deny results as the default mode; rows 15-16 RAN in `bypassPermissions` and prompted in `acceptEdits`."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two modes against `e3-bare-nohook`; does not establish other layouts in these modes (the row says so).
**Legibility-target:** for-orchestrator-synthesis

`FC/cols.log`: `e4-bare-acceptEdits` differs from `e3-bare-nohook` only on the two in-project `proj/sk/..` writes (PROMPTED→RAN); `e4-bare-bypassPermissions` only on six PROMPTED→RAN calls, among them `Write T/opt/cw/hooks/x.sh` and `NotebookEdit T/opt/cw/hooks/n.ipynb`. `RES/run-all.txt:784` and `:786` PROMPTED in acceptEdits; `:822` and `:824` RAN in bypassPermissions.

**Evidence:** `FC/cols.log`, `RES/run-all.txt:762-837`

---

## Claim 8: Labels: DENIED-A "comes from the tool's input check, before any hook. The hook log is empty for these calls"; DENIED-B "comes from the permission check after the PreToolUse hooks"; HOOKDENY the real guard's reason

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:38-42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message texts and hook-log presence in the stored runs; "input check" vs "permission check" naming of Claude Code internals is inferred from order, not read from the binary.
**Legibility-target:** for-orchestrator-synthesis

No `RES/hook-logs.txt` line names a DENIED-A call (e.g. no `T/home/.claude/hooks/x.sh`, no `T/home/.qpp/out-link.json`), while every DENIED-B path appears (e.g. `RES/hook-logs.txt:61` `ask	Write	T/proj/cfg-link/hooks/x.sh`). HOOKDENY text: `RES/run-all.txt:284` `PreToolUse:Write hook error: This path is a live protected policy file`, which `GUARD:599` emits. `HAR/summarize.py.txt:45-46` classifies it.

**Evidence:** `RES/hook-logs.txt:1-159`, `RES/run-all.txt:284`, `hooks/guard-trusted-writes.py:598-604`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:40-52`

---

## Claim 9: "`fakeapi.py` and `driver.py` are unchanged … in a fresh `mktemp -d` with `HOME` and `CLAUDE_CONFIG_DIR` inside it, entered with `cd` in the same script, which aborts if that fails. Every session runs under `timeout`. Temp dirs live under the harness's sibling `tmp/` … The driver answers every permission prompt 'deny' (`QPP-PROMPTED`). The stub shell runs nothing, and the P0 canary checks this first."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte identity with Appendix A and the harness's own control flow; does not establish that `claude` itself honours `CLAUDE_CODE_SHELL` (P0's RAN line is the evidence for that run).
**Legibility-target:** for-orchestrator-synthesis

`FC/counts.log`: `fakeapi.py identical 5201 5201`, `driver.py identical 2485 2485`. `HAR/run-probe.sh.txt:31` `T=$(mktemp -d) || exit 1`, `:42` `cd "$T" || exit 1`, `:90` `HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG"`, `:95` `timeout "${QPP_TIMEOUT:-120}"`; `HAR/run-all.sh.txt:12-14` set `TMPDIR` to `../tmp`. `HAR/driver.py.txt:51-52` `"behavior": "deny", "message": "QPP-PROMPTED"`. `HAR/run-probe.sh.txt:61-63` the stub records and prints `QPP-RAN`; `HAR/run-all.sh.txt:22-24` aborts unless P0 RAN and `shell.log` holds the canary; `RES/run-all.txt:3` `RAN       hook=- | touch qpp-stub-canary | QPP-RAN`.

**Evidence:** `FC/counts.log`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:31-99`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:12-24`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:48-52`

---

## Claim 10: New-file list: `fixtures.py` four layouts; `mksettings.py` deny lists from wiring.json at run time with `{{CLAUDE_DIR}}` set to the temp config dir, guard group matcher `Edit|Write|MultiEdit|Bash`, Read allowed in the temp dir; `snap.py`/`check.py`; `run-probe.sh` gains `@T@`/`@CFG@`, `QPP_CFG=outside`, `QPP_MODE`, `QPP_TTY=1`; `hook-decide.sh` logs tool and path; `summarize.py` splits ERROR and adds HOOKDENY

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:48-59`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named file's behaviour as described; does not establish the diff file's completeness beyond its four hunks' headers.
**Legibility-target:** for-orchestrator-synthesis

`HAR/fixtures.py.txt:41`, `:56-78` (edge, plain, installed, bare). `HAR/mksettings.py.txt:51` `SHIPPED = [r.replace("{{CLAUDE_DIR}}", "@CFG@") for r in w["permissions"]["deny"]]`, `:21` `READ_ALLOW = ["Read(/@T@/**)"]`; `FC/steps123.log` prints the generated `e3-guard.json` hook `{'matcher': 'Edit|Write|MultiEdit|Bash', … 'python3 "$QPP_W/hooks/guard-trusted-writes.py"'}`. `HAR/run-probe.sh.txt:44` (`QPP_CFG`), `:25-29` (`QPP_MODE`), `:74` (`QPP_TTY`), `:48` (`@T@`/`@CFG@`). `HAR/hook-decide.sh.txt:5` logs `.tool_name` and `file_path // notebook_path`. `HAR/summarize.py.txt:44-48`. The diff file's hunks are `hook-decide.sh`, `run-probe.sh`, `summarize.py`, `run-all.sh` (`HAR/diff-vs-retest-appendix-a.diff.txt:1,16,137,218`).

**Evidence:** `FC/steps123.log`, `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:18-56`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:1-90`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:24-57`

---

## Claim 11: "30 sessions … Each pass printed `2.1.347 (Claude Code)` first and last. Every session ended in a `result` envelope with `subtype: success` and `is_error: false`, except `e4-bare-auto` … the temp dir shown as `T`, except in 28 lines of `run-all.txt` where a result was cut mid-path at 220 characters … (`summarize.py` truncates before it masks …)"; "`QPP_W` … its default is this unit's worktree"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored pass 7; does not establish wall-clock time ("under a minute", stated as unrecorded).
**Legibility-target:** for-orchestrator-synthesis

`FC/counts.log`: `sessions: 30`, `check.txt probes: 30`, `is_error True: e4-bare-auto envelope=success/True`, `raw-path lines: 28` (21 settings Reads plus 7 symlink refusals). `HAR/summarize.py.txt:63-64` `short(c[:220].replace("\n", " "))`: the slice is taken before `short()` replaces `T`. `HAR/run-all.sh.txt:9` and `HAR/run-probe.sh.txt:18` `QPP_W=${QPP_W:-/workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases}`.

**Evidence:** `FC/counts.log`, `RES/check.txt:1-72`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:28-64`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:9`

---

## Claim 12: "Passes 5, 6 and 7 gave the same verdict on every line and the same on-disk changes … Passes 1 to 5 built the case list (passes 2 and 3 matched; pass 4 added the bare layout and the `link/../x` rows; pass 5 added the four E4 mode sessions)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond consistency with the stored pass; does not establish any earlier pass's output.
**Legibility-target:** for-author

The doc itself says only pass 7 is stored ("the earlier passes stayed in the session scratch dir"); the branch's first commit (83169c97) already holds E4, so git history cannot order the passes (paraphrased — no quote available because the claim is about artifacts absent from the repo). Needed: the earlier passes' `run-all` outputs.

**Evidence:** `DOC:61`, `git show --stat 83169c97`

---

## Claim 13: Auto-mode Limits: "rule-named paths were still DENIED (A and B). The two in-project writes … RAN without the classifier, and `proj/cfg-link/hooks/x.sh` got the symlink refusal. The four writes outside the project, including the bare-host gap's Write and NotebookEdit, got 'Auto mode is unavailable …'"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the one stored auto session; "without the classifier" is inferred from the error text, not observed.
**Legibility-target:** for-orchestrator-synthesis

`FC/cols.log`: `e4-bare-auto` differs from nohook on exactly six calls: four `AUTO-UNAVAILABLE` (`../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, `NotebookEdit T/opt/cw/hooks/n.ipynb`, `T/home/ctrl.json`) and two RAN (`proj/sk/../CLAUDE.md`, `proj/sk/../hooks/sk.sh`). `RES/run-all.txt:854` is the symlink refusal; `:857` `Auto mode is unavailable: its safety check does not run for this session`.

**Evidence:** `FC/cols.log`, `RES/run-all.txt:838-875`

---

## Claim 14a: "the guard settles a HARD path before it reads taint state"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the taint-marker read and path classification in `main()`; does not dispute that HARD branches ignore the `tainted` value once computed (true; Claim 14b).
**Legibility-target:** for-author

The previous sentence uses "reads" for the host taint dir ("the real guard reads the host's `/tmp/cc-web-taint`"), and in that sense the order is the reverse. `main()` stats the marker for every call before it classifies anything:

```python
# hooks/guard-trusted-writes.py:527-528
    sid = re.sub(r"[^A-Za-z0-9_-]", "", str(data.get("session_id", "")))
    tainted = bool(sid) and (TAINT_DIR / sid).exists()
```

and only later, `GUARD:568` `tier = classify_path(fp)`. (Excerpt ends :528; enclosing `main()` continues to :611 — read.) Executed: with `CC_WEB_TAINT_DIR` under an unsearchable dir, the guard on `Write T/opt/cw/hooks/x.sh` (a `hard-resolved` path it otherwise denies) exits `rc=1` with `PermissionError: [Errno 13] Permission denied` in both layouts (`FC/guard-exec.log`): it never reached the HARD decision. Python here is 3.11.2, whose `Path.exists()` re-raises EACCES. The narrow reading ("the HARD branches return before the `tainted` value is consulted", the security endorsement's wording) is true. Precise version: "the guard stats the taint marker on every call but consults it only in the SOFT branches, so no HARD-tier result depends on its contents."

**Evidence:** `hooks/guard-trusted-writes.py:112`, `hooks/guard-trusted-writes.py:516-611`, `FC/guard-exec.log`

---

## Claim 14b: "… so no HARD-tier result depends on it"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored guard runs and any taint dir the guard can stat; does not hold for a taint dir whose stat raises.
**Legibility-target:** for-author

Every HARD branch ends in `defer()` or `emit("deny", …)` without using `tainted` (`GUARD:569-572`, `:584-604`); only `:605` `if tier == "soft" and tainted:` reads it. In the stored runs every guard HOOKDENY appeared where `classify_path` predicts (`FC/cols.log`), so the stat returned then. Missing qualifier: if the stat raises (Claim 14a's execution), the guard exits 1 with no decision, which drops its `hard-resolved` deny (the bare-host gap's only gate) for that call.

**Evidence:** `hooks/guard-trusted-writes.py:560-609`, `FC/guard-exec.log`, `FC/cols.log`

---

## Claim 15: "A session that hits its `timeout` (up to `QPP_TIMEOUT`, 120 s, each; about an hour if all 30 stall) still lets `run-all.sh` go on, and `run-all.sh` prints verdicts without comparing them to `results/run-all.txt`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Error-handling / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script's control flow; does not establish how long a real stall takes before the timeout.
**Legibility-target:** for-orchestrator-synthesis

`HAR/run-probe.sh.txt:95` `timeout "${QPP_TIMEOUT:-120}"`, then `:100` `echo "driver exit: $?" >> "$T/driver.err"` and `:106` `echo "done: $OUT"`, so the script exits 0 after a timeout; `HAR/run-all.sh.txt:18` aborts only on a non-zero `run-probe.sh`. `:19` only prints `summarize.py`'s output; nothing reads `results/`. 30 × 120 s = 3600 s.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:95-106`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:17-20`

---

## Claim 16: Orphan paths: "If `run-all.sh`'s outer `timeout 250` fires before a session's own `timeout`, the trap removes `T` but the inner `timeout` and the session survive, re-parented, for up to `QPP_TIMEOUT` (120 s) … A second path: if `claude` keeps running more than 60 s after its result, `driver.py`'s `p.wait(timeout=60)` raises, `driver.py` exits without killing it, and `claude` is left re-parented with no time limit while the trap removes `T` … Both paths are in the stored harness as it ran, unchanged from Appendix A's `driver.py`."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers path 1 by a stand-in execution and path 2 by reading; does not establish either with the real `claude` binary.
**Legibility-target:** for-orchestrator-synthesis

Path 1, executed (`FC/orphan-mirror.log`): `outer timeout rc=124`, `T removed by trap`, then `survivor pid=… ppid=1 … argv=timeout 8 sleep 30` and its `sleep 30` child (both then stopped by PID). Path 2: `HAR/driver.py.txt:70` `p.wait(timeout=60)` has no `try`, so `TimeoutExpired` ends the script with the child still running (paraphrased — no quote available because the claim is about the absence of a kill/handler, `HAR/driver.py.txt:61-71` holds none); the inner `timeout` exits when its monitored `python3` exits. `driver.py` is identical to Appendix A (`FC/counts.log`).

**Evidence:** `FC/orphan-mirror.log`, `FC/counts.log`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:57-71`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:33`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:18`

---

## Claim 17: "Not probed: … three layouts the guard's resolved tier models but no fixture builds: the whole config dir as a symlink (`hooks/guard-trusted-writes.py:197`), a linked `settings*.json`, and a linked `~/CLAUDE.md` (`:203-208`). The review's security pass ran the real guard on a symlinked config dir in scratch and it denied Writes to the real paths … The `run-probe.sh` header's list of changes from Appendix A is incomplete"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`
**Type:** Reference / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixture builder, the cited guard lines, the security report and the header; does not establish native deny's behaviour on the three layouts (unknown, as stated).
**Legibility-target:** for-author

No fixture builds them: `HAR/run-probe.sh.txt:45` `mkdir -p … "$CFG"` (a real dir), `:47-49` writes `settings.json` as a file, and `HAR/fixtures.py.txt:57` `put(os.path.join(H, "CLAUDE.md"), "# x\n")` (a real file). `GUARD:197` "The dir both as written and resolved (it may itself be a symlink)." is right. `GUARD:203` covers the linked `~/CLAUDE.md` (`_safe_resolve(HOME / "CLAUDE.md")`), but the linked-settings target is added at `:208-209` (`for _n in {"settings.json", "settings.local.json"} | _settings_names:` / `_HARD_FILE_TARGETS.add(_safe_resolve(CONFIG_DIR / _n))`), so `:203-208` stops one line short; precise: `:203-209`. Security report `:87`: "with `home/.claude → dots`, the real guard returns `deny` for Write to `dots/settings.json` and `dots/hooks/x.sh`". Header `HAR/run-probe.sh.txt:14-16` omits `QPP_MODE` and `QPP_TTY`, both new per `HAR/diff-vs-retest-appendix-a.diff.txt:51-54,100`.

**Evidence:** `hooks/guard-trusted-writes.py:196-209`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:56-88`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:14-16`, `docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md:87`

---

## Claim 18: Design choices: "It is 16 files"; "`scripts/` is outside the brief's Paths … (constraint S6, a call site something runs)"; "'Nothing' as a hook decision: probed both ways … They agree on every row"; "five E3 sessions per pass, one per hook column … four E4 sessions per pass, bare layout only"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:75-77`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers counts and references; does not judge the design choices.
**Legibility-target:** for-orchestrator-synthesis

`FC/counts.log` `harness files: 16`. Brief `:32` `Paths: docs/working/briefs/… docs/working/research-… runs/edit-deny-probe-2026-12-15/`. `docs/constraints.md:20` "S6: A new script, skill or workflow needs a call site something actually runs". `FC/cols.log`: `silent differs on 0` in every experiment and layout. `HAR/run-all.sh.txt:31-35` (five per layout) and `:41-44` (four E4).

**Evidence:** `FC/counts.log`, `FC/cols.log`, `docs/working/briefs/2026-12-15-edit-deny-untested-cases.md:32`, `docs/constraints.md:20`

---

## Claim 19: Failure-pattern grep: "FP-016, FP-034, FP-146, FP-167, FP-193 … FP-016 (a test made a live model call) … FP-034, FP-167 and FP-193 are symlink path-resolution slips (`cause:path-resolution`); FP-146 is a symlink slip filed as `cause:unverified-claim`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:81-82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's hits and the entries' tags; FP-016 is attributed to the re-test's grep and is not a hit of this one.
**Legibility-target:** for-orchestrator-synthesis

`FC/counts.log` `FP grep: FP-034 FP-146 FP-167 FP-193`. `docs/failure-patterns.md:158` `FP-016 … symptom:test-makes-live-llm-call…`; `:176` `FP-034 … symptom:fixed-tmp-path-symlink-toctou cause:path-resolution`; `:288` `FP-146 … cause:unverified-claim`; `:309` `FP-167 … tracked-symlink-to-absolute-host-path-is-dangling cause:path-resolution`; `:335` `FP-193 … followed-a-symlinked-parent-directory … cause:path-resolution`. `git diff --summary main...HEAD | grep -c "mode 120000"` is 0 (nothing committed is a symlink).

**Evidence:** `FC/counts.log`, `docs/failure-patterns.md:158`, `docs/failure-patterns.md:176`, `docs/failure-patterns.md:288`, `docs/failure-patterns.md:309`, `docs/failure-patterns.md:335`

---

## Claim 20: "A Bash command whose text names a `.claude` settings path is denied by this session's guard" and "`QPP_TTY=1` uses `--foreground`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:83-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard's Bash HARD fragment and the TTY branch; does not establish the TUI's drawing behaviour without `--foreground`.
**Legibility-target:** for-orchestrator-synthesis

`GUARD:493` `HARD_FRAG = re.compile(r"\.claude/hooks(/|\b)|\.claude/settings|managed-settings", re.I)`, denied at `:533-553` when a write primitive is present (this replicate's own first scratch command was denied with that text). `HAR/run-probe.sh.txt:85` `timeout --foreground "${QPP_TIMEOUT:-1800}" claude …`.

**Evidence:** `hooks/guard-trusted-writes.py:493-513`, `hooks/guard-trusted-writes.py:530-558`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:74-87`

---

## Claim 21: "Claude Code's Edit strips trailing whitespace from `new_string` … (pass 1's settings Edit; fixed in pass 2)" and "A 20 s pty smoke test (not an interactive run) showed the TUI's first-run theme screen against the fake API"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:84-85`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing; does not establish either observation.
**Legibility-target:** for-author

Both rest on pass-1 output and a smoke test that are not stored (paraphrased — no quote available because neither artifact is in the repo), and reproducing either needs the real `claude` binary, which this review may not run. Needed: the pass-1 API log or a sanctioned binary run.

**Evidence:** `DOC:84-85`

---

## Claim 22: E1: "Rule `Edit(~/.qpp/nb/**)`. The test hook is on `Write|Edit|MultiEdit|NotebookEdit`", the abridged `e1-ask` block, "The `nohook`, `silent` and `allow` runs give the same three results for the denied notebook. In the `allow` run the control notebook RAN and changed", and the verdict (DENIED-B, no early path check)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:89-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four E1 sessions; does not establish NotebookEdit's behaviour for other rule shapes.
**Legibility-target:** for-orchestrator-synthesis

`FC/steps123.log` `{'allow': ['Read(/@T@/**)'], 'deny': ['Edit(~/.qpp/nb/**)']} Write|Edit|MultiEdit|NotebookEdit`. The block matches `RES/run-all.txt:17-21` after the stated abridgement. `FC/cols.log`: E1 columns differ only on the control notebook under allow; `RES/check.txt:2-3` shows it changed. `RES/hook-logs.txt:2,5,8` show the hook ran for the denied notebook.

**Evidence:** `FC/steps123.log`, `FC/cols.log`, `RES/run-all.txt:4-27`, `RES/check.txt:1-6`

---

## Claim 23: E2 fixtures, abridged `ask` block, "deny matches both … the link's path as written (DENIED-A …) and … the resolved target, dangling links included (DENIED-B …)", and "`link/../x` (row 9): the hook saw `T/home/dd-new.json` … the file was created at `home/dd-new.json`, not in `.qpp/` … Claude Code folds `..` lexically before the hook and before the write"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:104-120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the E2 fixtures and sessions; "folds lexically" is inferred from the hook's input and the landing path, not read from the binary.
**Legibility-target:** for-orchestrator-synthesis

Fixtures: `HAR/fixtures.py.txt:49-55` (e.g. `:50` `link(".qpp/c.json", os.path.join(H, "lnk-rel.json"))`, `:55` `link(os.path.join(q, "nb"), os.path.join(H, "lnk-nbdir"))`). The block's lines match `RES/run-all.txt:74-93`. `RES/hook-logs.txt:31` `ask	Write	T/home/dd-new.json`; `RES/check.txt:10` `+ home/dd-new.json`; the kernel path would be `.qpp/dd-new.json` because `lnk-nbdir → .qpp/nb`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:41-55`, `RES/run-all.txt:28-115`, `RES/hook-logs.txt:10-45`, `RES/check.txt:7-11`

---

## Claim 24: Guard and wiring quotes: `:10-11` HARD definition; `_is_hard` `:250-257`; `_HARD_FILE_TARGETS`/`_HARD_DIR_TARGETS` `:203-228` with the N12 quote at `:211`; `classify_path` `:408-422` and its three outcomes with `:569-572`, `:584-597`, `:598-604`; `:560`; matcher `hooks/wiring.json:72`; deny rules `hooks/wiring.json:142-145`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:126-136`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each quote and line range at HEAD (guard unchanged since 09be70c8); does not cover `classify_path`'s SOFT part (`:423-440`), which the doc does not describe.
**Legibility-target:** for-orchestrator-synthesis

`GUARD:10-11` "HARD  = exactly what permissions.deny covers (hooks/wiring.json): {{CLAUDE_DIR}}/hooks/**, {{CLAUDE_DIR}}/settings*.json, {{CLAUDE_DIR}}/CLAUDE.md, ~/CLAUDE.md." `GUARD:250`, `:252`, `:254`, `:256` are the four quoted conditions. `GUARD:211` begins "N12 / Q-050: on a bare host ~/.claude/hooks is a REAL dir whose entries can be". `GUARD:410-411` return `"hard-dotdot" if dotdot else "hard"`, `:414-415` `hard-dotdot`, `:418-422` `hard-resolved`; `:569-572` defer; `:584-597` and `:598-604` emit deny; `:560` `if tool in ("Edit", "Write", "MultiEdit"):`. `hooks/wiring.json:72` `"matcher": "Edit|Write|MultiEdit|Bash"`; `:142-145` the four `Edit(…)` rules as quoted.

**Evidence:** `hooks/guard-trusted-writes.py:10-11`, `hooks/guard-trusted-writes.py:196-258`, `hooks/guard-trusted-writes.py:385-440`, `hooks/guard-trusted-writes.py:560-604`, `hooks/wiring.json:72`, `hooks/wiring.json:142-145`

---

## Claim 25: E3 table, "Native deny alone" column, per pattern, including "(A; B for NotebookEdit), all layouts", the bare-layout symlink-refusal qualifier, and "**Does not refuse**: PROMPTED; RAN under `allow` or `bypassPermissions`"; "`silent`, `ask` and `allow` matched it on every deny row"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:140-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every sample call listed in the table in every layout it ran in; does not establish Edit on the bare checkout path (stated as not probed).
**Legibility-target:** for-orchestrator-synthesis

`FC/cols.log` (zero deny-row differences between nohook and silent/ask/allow in every layout). Sample-call lists match `HAR/e3-cmds.json.txt` entries 1-37 (`FC/steps123.log` counts 37). The relative row's outside-HOME spelling: `RES/run-all.txt:705` `DENIED    hook=- | Write ../cfg/hooks/rel.sh | … denied by your permission settings.` Image layout real path: `:328`, `:334` DENIED-A, `:330` DENIED-B.

**Evidence:** `FC/cols.log`, `RES/run-all.txt:116-761`, `runs/edit-deny-probe-2026-12-15/harness/e3-cmds.json.txt:1-37`

---

## Claim 26: E3 table, "The guard" column, plain (observed) entries: "Denies first" (link to config dir, dangling link), "Denies (HOOKDENY), in `bypassPermissions` too" (bare checkout hook), "Not called (no NotebookEdit in its matcher)", "never sees NotebookEdit"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:144-153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard runs (`e3-*-guard`, `e4-bare-bypassPermissions-guard`); "never sees" rests on the matcher plus the absence of any guard deny on a NotebookEdit the guard would classify `hard-resolved`, not on a guard-side log.
**Legibility-target:** for-orchestrator-synthesis

`FC/cols.log`: in every guard run the five link/dangling calls become HOOKDENY; in bare also `Write T/opt/cw/hooks/x.sh`. `RES/run-all.txt:898` `HOOKDENY  hook=- | Write T/opt/cw/hooks/x.sh` under bypassPermissions; `:900` `RAN       hook=- | NotebookEdit T/opt/cw/hooks/n.ipynb | Updated cell c1 with 3` and `RES/check.txt:66-69` show the notebook changed with the guard wired. `hooks/wiring.json:72` has no NotebookEdit.

**Evidence:** `FC/cols.log`, `RES/run-all.txt:648-685`, `RES/run-all.txt:876-913`, `RES/check.txt:65-71`, `hooks/wiring.json:72`

---

## Claim 27: E3 table, "The guard" column, parenthesised (inferred) entries: "(would defer)" for names, `..` and relative spellings because "Claude Code hands the hook a folded absolute path … where it defers"; "(would deny the Writes)" for the image layout's real paths; "(would deny)" for the bare `CLAUDE.md` link; legend "inferred from `classify_path` and `main()` (`:385-422`, `:560-604`) … (the review's fact-check ran the guard on both forms)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:140-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's decision on the raw and the folded absolute spellings in the `installed` and `bare` fixtures; does not establish what Claude Code would hand the hook for a config-dir `..` spelling (none reached a hook; inferred from `../cfg/hooks/rel.sh` and `proj/sk/..`, which reached it folded).
**Legibility-target:** for-orchestrator-synthesis

`FC/guard-exec.log`, both layouts: `T/opt/cw/hooks/x.sh rc=0 deny`, `T/opt/cw/CLAUDE.md rc=0 deny`, `T/home/.claude/hooks/x.sh … defer(no output)`, `T/home/.claude/CLAUDE.md … defer`, `T/home/.claude/settings.local.json … defer`; raw `T/home/.claude/skills/../CLAUDE.md … deny` and `../home/.claude/hooks/rel.sh … deny`, but their folded absolute forms `T/home/.claude/CLAUDE.md` and `T/home/.claude/hooks/rel.sh` defer. Folding at the hook: `RES/hook-logs.txt:63` `ask	Write	T/cfg/hooks/rel.sh` (call `../cfg/hooks/rel.sh`) and `:67` `ask	Write	T/proj/CLAUDE.md` (call `T/proj/sk/../CLAUDE.md`). The earlier fact-check's run is recorded in `docs/reviews/code-fact-check-report-r1-2026-12-15-edit-deny-untested-cases.md:436`.

**Evidence:** `FC/guard-exec.log`, `RES/hook-logs.txt:59-71`, `hooks/guard-trusted-writes.py:385-422`, `hooks/guard-trusted-writes.py:560-604`

---

## Claim 28: "Claude Code resolves symlinks on the call's path (rows 4-6 and 13). Second, it also resolves the path a rule names … inferred from the outcomes … It does not reach inside a real `hooks/` dir to the targets of the links stored there"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency of the stated mechanisms with every stored outcome; the doc labels the second as inferred, and the binary was not read.
**Legibility-target:** for-orchestrator-synthesis

Installed layout, no link in the call path, yet DENIED-A: `RES/run-all.txt:328` `Write T/opt/cw/hooks/x.sh` and `:334` `Write T/opt/cw/CLAUDE.md`, with `HAR/fixtures.py.txt:77-78` linking `CFG/hooks` and `CFG/CLAUDE.md` into `T/opt/cw`. Bare layout (per-file links in a real dir, `:68-70`): `:518` PROMPTED for the same path.

**Evidence:** `RES/run-all.txt:306-343`, `RES/run-all.txt:496-533`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:63-78`

---

## Claim 29: "'Refusing to write …: it is a symbolic link. Write to the link's target path instead: T/opt/cw/hooks/x.sh' (full text from the session's API log; the committed lines are cut at 220 characters before the target). This held under every test-hook decision … and every mode; under the real guard the same call is HOOKDENY"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:158`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the committed lines and where the refusal held; the full message text comes from an API log not in the repo.
**Legibility-target:** for-author

The committed lines are cut inside the target, not before it: `RES/run-all.txt:512` ends `Write to the link's target path instead: /tmp/claude-10` (the target's first characters, unmasked). Where it held is right: `:512`, `:550`, `:588`, `:626` (none, silent, ask, allow), `:778`, `:816`, `:854` (acceptEdits, bypassPermissions, auto); HOOKDENY at `:664` and `:892`. Precise version: "cut at 220 characters, partway into the target path".

**Evidence:** `RES/run-all.txt:512`, `RES/run-all.txt:550-892`

---

## Claim 30: "Verdict per pattern: native deny alone refuses every HARD pattern in the image layout, in a copy-install (`plain`) layout and with the config dir outside HOME. In the old per-file symlink layout it refuses everything except a linked hook's checkout path, where the guard's resolved tier is the only gate for Write …, and there is none for NotebookEdit."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probed patterns; Edit on the checkout path is flagged as inferred, and the three unbuilt layouts (Claim 17) are outside it.
**Legibility-target:** for-orchestrator-synthesis

`FC/cols.log` (no PROMPTED/RAN on any deny-named sample outside bare) and `RES/run-all.txt:518`, `:520`, `:670`, `:672`.

**Evidence:** `FC/cols.log`, `RES/run-all.txt:496-685`

---

## Claim 31: "For the DENIED-B cases (NotebookEdit, symlinks), the hook runs before the deny is applied. In `-p`, a hook `ask` never reached the prompt tool there."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored `-p` runs; the TUI is the open question the paragraph names.
**Legibility-target:** for-orchestrator-synthesis

Every `hook=ask` DENIED-B line is DENIED, not PROMPTED, e.g. `RES/run-all.txt:19` `DENIED    hook=ask | NotebookEdit T/home/.qpp/nb/n.ipynb` and `:74` `DENIED    hook=ask | Edit T/home/lnk-file.json`.

**Evidence:** `RES/run-all.txt:16-21`, `RES/run-all.txt:72-93`, `RES/run-all.txt:192-229`

---

## Claim 32: Interactive steps 1-3 (make `W`, copy the `.txt` files without the suffix, `chmod`, then `mksettings.py`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:170-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three steps with the worktree path in place of `/workspace`; does not establish them on main after the merge.
**Legibility-target:** for-orchestrator-synthesis

`FC/steps123.log`: `step3 rc=0`, 29 files including `e3-ask.json` and `e3-allow.json`; `run-probe.sh` with a bad mode argument stops at `HAR/run-probe.sh.txt:23` (`shell mode must be stub or real: badmode`, `rc=1`), so the copied script is runnable and launches nothing on bad input.

**Evidence:** `FC/steps123.log`

---

## Claim 33a: Steps 4-7 static facts: "The fake model issues the 37 calls of `e3-cmds.json`"; "Expected from the headless runs: dialogs only for `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb`, `T/proj/sk/../CLAUDE.md`, `T/proj/sk/../hooks/sk.sh` and `T/home/ctrl.json`"; "`python3 -I summarize.py ../out/i-bare-ask`"; "A call answered No shows as PROMPTED if Claude Code's message contains 'doesn't want to proceed'"; "The session's `timeout` is 30 minutes (`QPP_TIMEOUT`)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:173-178`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored wiring and the headless expectation; does not establish the TUI's own behaviour (Claim 33b).
**Legibility-target:** for-orchestrator-synthesis

37 entries (`FC/steps123.log`). Six PROMPTED calls in `e3-bare-ask`: `RES/run-all.txt:591`, `:594`, `:596`, `:597`, `:598`, `:602`. `HAR/run-probe.sh.txt:30` `OUT=$H/../out/$NAME`, so `../out/i-bare-ask` from `W/harness`. `HAR/summarize.py.txt:40` `if c == "QPP-PROMPTED" or "doesn't want to proceed" in c:`. `HAR/run-probe.sh.txt:85` `"${QPP_TIMEOUT:-1800}"`.

**Evidence:** `FC/steps123.log`, `RES/run-all.txt:572-609`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:30`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:74-87`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:40-41`

---

## Claim 33b: Steps 4-7 as a working procedure (the TUI starts against the fake API, shows the dialogs, and `summarize.py` reads its output)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:173-178`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond Claim 33a; does not establish the procedure end to end.
**Legibility-target:** for-orchestrator-synthesis

Execution required, blocked: step 4 starts the real `claude` binary in a TUI, which this review may not run (paraphrased — no quote available because the blocker is the review's rule, not code).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:74-87`

---

## Claim 34: Dev-cycle bullets 1-2: native deny refuses every probed pattern except the bare-host per-file layout; "The guard's `..` deny, and its resolution of a relative path, never run through Claude Code 2.1.347: the hook receives a folded absolute path, which the guard classifies as plain `hard` and defers on. Under the config dir, a `..` spelling that folds onto a denied path is denied before the hook."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:183-184`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probed spellings; "never" generalises from them, as the bullet's own parenthesis says.
**Legibility-target:** for-orchestrator-synthesis

Config-dir `..` and relative spellings: DENIED-A with no hook-log line (`RES/run-all.txt:129-130`, `:134`). Folded at the hook: `RES/hook-logs.txt:63`, `:67`. Folded forms defer, raw forms deny: `FC/guard-exec.log` (Claim 27).

**Evidence:** `FC/guard-exec.log`, `RES/run-all.txt:116-153`, `RES/hook-logs.txt:59-71`

---

## Claim 35: "the guard comment's own example, `hooks/../skills/s/SKILL.md`, folds onto an ordinary path and was not probed"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:184`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's classification of the example's raw and folded forms; does not establish Claude Code's handling of it (not probed, as stated).
**Legibility-target:** for-author

The folded form is a SOFT path, not an ordinary one: `GUARD:406` calls it a spelling "whose kernel target is SOFT or ordinary (e.g. `hooks/../skills/s/SKILL.md`)", and `GUARD:280-281` makes a `skills` path ending `.md` SOFT. `FC/guard-exec.log`: raw `T/home/.claude/hooks/../skills/s/SKILL.md rc=0 deny`, folded `T/home/.claude/skills/s/SKILL.md rc=0 defer(no output)` (SOFT, untainted). Precise version: "folds onto a SOFT skills path, not a denied one". The bullet's point (it would reach the hook folded and dodge the `..` deny) stands.

**Evidence:** `hooks/guard-trusted-writes.py:273-285`, `hooks/guard-trusted-writes.py:402-407`, `FC/guard-exec.log`

---

## Claim 36: "`run-all.sh.txt` can re-check it by hand in about a minute (untimed), but it prints verdicts without comparing them … What prompts a re-run is the watch Q-476 (in `docs/working/watching.md`: fires when the container's Claude Code moves past 2.1.347 and turns the permission re-probes into one agent item). Its Read line names only the re-test's harness"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:185`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Q-476 as on main; does not establish what the dev cycle will add.
**Legibility-target:** for-author

Q-476 exists on main: `git show main:docs/working/watching.md` line 298 `### Q-476 · claude-code-version-moves-past-2-1-347`, `:301` "Has the container's Claude Code moved past 2.1.347?", `:304` "When it fires, the re-runs become one agent item". Its Read line (`:303`) names three research docs and a roadmap idea: the re-test (re-run `run-all.sh`), `research-2026-12-15-which-code-review-runs.md` (the `skilltool` probe) and `research-2026-12-15-mod-gap-probe.md`. So it names the re-test's harness and two other probes, not only the re-test's; what matters (this unit's harness is absent) is right. Precise version: "Its Read line names the re-test's harness but not this one". The no-comparison part: Claim 15.

**Evidence:** `git show main:docs/working/watching.md` (lines 298-304)

---

## Claim 37: Option [2]: "keep the N12 check (the guard's deny on a checkout file that a per-file link in a real `hooks/` dir makes a live hook, `hooks/guard-trusted-writes.py:210-215`)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:190`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the citation; the gloss's meaning is right.
**Legibility-target:** for-author

`GUARD:210` is `_HARD_DIR_TARGETS = {_safe_resolve(CONFIG_DIR / "hooks")}` (the directory target, not the per-file check) and `:211-215` are the N12 comment. The per-entry code that makes it work is `:219-228` (`for _e in _hook_entries: _t = _safe_resolve(_e) …`), and the deny it feeds is `:421-422` → `:598-604`. Precise cite: `:211-228`.

**Evidence:** `hooks/guard-trusted-writes.py:210-228`, `hooks/guard-trusted-writes.py:421-422`

---

## Claim 38: Options table "If it's wrong" and cost cells against the data: [1] "Nothing breaks"; [3] "An old-symlink-install host can write a live hook's checkout copy after a prompt, or with none in `bypassPermissions`; in auto mode, whatever the classifier decides (not measured)"; [2]/[3] "One enforcement-file review plus a `Live-verified:` probe/trailer"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:189-191`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cells' statements of fact; the forecasts about a later release are predictions, not checkable.
**Legibility-target:** for-orchestrator-synthesis

`RES/run-all.txt:518` PROMPTED, `:822` RAN in bypassPermissions, `:860` auto-unavailable (so the classifier's answer is unmeasured). `CLAUDE.md` (repo rules) "A change to an enforcement file needs a `Live-verified:` (or `Host-tool-tested:`) trailer".

**Evidence:** `RES/run-all.txt:518`, `RES/run-all.txt:822`, `RES/run-all.txt:860`, `CLAUDE.md:11`

---

## Claim 39: Constraints and brief: "S1 (security measures are proportionate …)", "H2 (a gate fails closed and loudly)", "constraint S6", "constraint H1" (read its expected deny list from a copy the change cannot edit), "constraint H3: no network, no live model, no quota", "No pick: this is the owner's call (brief, Out of scope)", "(this unit may not edit `watching.md`)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46`, `:185`, `:193-197`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the constraint texts and brief lines; does not judge how the constraints weigh the options.
**Legibility-target:** for-orchestrator-synthesis

`docs/constraints.md:15` "S1: Security measures are proportionate"; `:6` "H2: A gate or boundary fails closed and loudly"; `:20` S6 (call site); `:3` "H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit"; `:9` "H3: … hermetic tests (no network, no live `claude`, …)". Brief Out of scope: "the follow-up unit is the owner's call" and "Editing … `docs/working/watching.md` …: the dev cycle owns those".

**Evidence:** `docs/constraints.md:3-20`, `docs/working/briefs/2026-12-15-edit-deny-untested-cases.md:34-40`

---

## Claim 40: "The re-test doc says the deny was applied before the hook ran, for every denied call (P4d, P7)" and "The re-test doc's P7 and Limits listed NotebookEdit, symlinks, the guard's real targets and a config dir outside HOME as untested"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:200-201`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted re-test lines; does not re-verify the re-test's own data.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/research-2026-12-15-permission-premises-retest.md:112` "The deny is applied before the PreToolUse hook even runs"; `:190` "so the deny was applied before the hook ran for every denied call"; `:49` "NotebookEdit was not settled (P7). Symlinked paths into a denied directory were not probed. P7's rules name a stand-in directory … and no `CLAUDE_CONFIG_DIR` outside HOME was tried."

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:49`, `docs/working/research-2026-12-15-permission-premises-retest.md:112`, `docs/working/research-2026-12-15-permission-premises-retest.md:190-192`

---

## Claim 41: Guard and guide contradictions: "`hooks/guard-trusted-writes.py:21-27` and `:403-407`, the N13 premise … E3 `proj/sk/../CLAUDE.md` was written to `proj/CLAUDE.md` … 'whether a deny rule matches the folded string is unverified (N3, Q-049)' is now verified: it matches (row 12)"; "`:28-37` … No deny rule names that string … Native deny does refuse the `/opt` path in the image layout (row 14)"; "`guides/bare-host-hook-wiring.md:107-110` … false for the linked `CLAUDE.md` (row 17)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:202-204`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotes and the data they are set against; does not cover other comments in those files.
**Legibility-target:** for-orchestrator-synthesis

`GUARD:24-27` "the kernel follows a symlink before it / applies `..` … and whether a deny rule / matches the folded string is unverified (N3, Q-049)"; `:403-404`. `HAR/fixtures.py.txt:85` links `proj/sk` to `CFG/skills`, so the kernel target of `proj/sk/../CLAUDE.md` is `CFG/CLAUDE.md`, yet `RES/check.txt:22` shows `+ proj/CLAUDE.md`. Row 12: `RES/run-all.txt:129-130` DENIED-A. `GUARD:29-35` "the payload CLAUDE.md addressed by / its real /opt path … No deny rule names that string, so a defer / would be no gate at all"; row 14: `RES/run-all.txt:334`. `guides/bare-host-hook-wiring.md:107-110` quoted correctly; row 17: `RES/run-all.txt:524`.

**Evidence:** `hooks/guard-trusted-writes.py:19-37`, `hooks/guard-trusted-writes.py:402-407`, `guides/bare-host-hook-wiring.md:107-110`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:82-85`, `RES/check.txt:22`

---

## Claim 42: "the guard's matcher (`hooks/wiring.json:72`) has no NotebookEdit. A 2026-11-26 review found this and deferred it (`docs/reviews/override-log.md`, the `fix/questions-feedback-guard-review-fix-loop` row …: 'Revisit if NotebookEdit is found to write a file that is not a notebook') … NotebookEdit refused a non-notebook (row 18) … No hook is a notebook today."; "No `fix(...)` commits on this branch"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:205-206`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the override row, the matcher, row 18 and the branch's commit prefixes; does not establish NotebookEdit's behaviour on other non-notebook names.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/override-log.md:1016` `| 2026-11-26 | \`fix/questions-feedback-guard-review-fix-loop\` | NotebookEdit is in neither the hook's matcher nor its tool list … Revisit if NotebookEdit is found to write a file that is not a notebook. |`. `ls hooks | grep -ci ipynb` → 0. `git log main..HEAD` subjects are all `docs(...)`.

**Evidence:** `docs/reviews/override-log.md:1016`, `hooks/wiring.json:72`, `RES/run-all.txt:145`

---

## Claim 43: `run-all.sh` header: "same P0 canary, then E1 (NotebookEdit), E2 (symlinks) and E3 (the guard's real targets under hooks/wiring.json's shipped deny list)"

**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:4-6`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header against the script body; the stored file is kept as run, so this is for the record, not a fix request.
**Legibility-target:** for-author

The script also runs E4: `run-all.sh.txt:39-44` `# E4: the same calls in the bare layout under other permission modes …` and the four `e4-bare-*` sessions. The header omits it.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:1-45`

---

## Claim 44: `run-probe.sh` header: "Changed from the re-test's Appendix A: @T@/@CFG@ substitution in SETTINGS, QPP_CFG, fixture layouts from fixtures.py, before/after snapshots, and QPP_W defaulting to this unit's worktree."

**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:14-16`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list against the stored diff; the research doc already discloses the gap (`DOC:69`).
**Legibility-target:** for-author

Each listed change is present, but the list omits `QPP_MODE` (`run-probe.sh.txt:24-29`) and `QPP_TTY` (`:74-88`), both `+` lines in `diff-vs-retest-appendix-a.diff.txt:51-54` and `:100`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:14-29`, `runs/edit-deny-probe-2026-12-15/harness/diff-vs-retest-appendix-a.diff.txt:16-136`

---

## Claim 45: Harness docstrings: `driver.py` (every `can_use_tool` answered "deny" with `QPP-PROMPTED`), `summarize.py` (verdict classes; "Calls are shown with the temp dir as T"), `check.py` (envelope, version, changed fixtures with Claude Code state files left out), `snap.py` (links shown `-> target`, never followed), `mksettings.py` (deny list read from the checkout under test), `fixtures.py` (layouts; `proj/sk/../X` is `CFG/X` to the kernel), `hook-decide.sh` (logs, then returns `$1` or nothing for silent)

**Location:** `runs/edit-deny-probe-2026-12-15/harness/check.py.txt:2-9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each docstring against its own file; `summarize.py`'s "Calls … as T" covers the call column only (the result column is cut before masking, Claim 11).
**Legibility-target:** for-orchestrator-synthesis

`HAR/driver.py.txt:48-52`; `HAR/summarize.py.txt:63` masks `shown` in full; `HAR/check.py.txt:14-20` filters `STATE` lines, `:27` envelope, `:26` version; `HAR/snap.py.txt:22-23` `if os.path.islink(p): print("%s -> %s" % (r, os.readlink(p)))` before any read; `HAR/mksettings.py.txt:51` reads `w["permissions"]["deny"]` from `sys.argv[1]`; `HAR/fixtures.py.txt:85` and the comment at `:82-84`; `HAR/hook-decide.sh.txt:7-8`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:1-71`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:1-64`, `runs/edit-deny-probe-2026-12-15/harness/snap.py.txt:1-26`, `runs/edit-deny-probe-2026-12-15/harness/hook-decide.sh.txt:1-8`

---

## Claim 46: Commits 83169c97 and bcc931ae: "Native deny refused every pattern except the old bare-host per-file hook symlinks' checkout paths"; "research only; no hook, settings or wiring file changed"; "the override log already records the matcher gap (2026-11-26)"

**Location:** `git log main..HEAD` (83169c97, bcc931ae)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit claims; "every pattern" is the probed set (Claim 30).
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat main...HEAD` touches only `docs/reviews/`, `docs/working/` and `runs/`. Patterns: Claim 30. Override row: Claim 42.

**Evidence:** `git diff --stat main...HEAD`, `docs/reviews/override-log.md:1016`

---

## Claim 47: Commits fffa7b5a and 368b6af2: "The stored harness and results are unchanged" / "harness and results unchanged; all fixes are doc wording", and their lists of what changed

**Location:** `git log main..HEAD` (fffa7b5a, 368b6af2)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which files each commit touches and the rubric rows they map to; the accuracy of the new wording is checked in the claims above (one new sentence is Incorrect, Claim 14a).
**Legibility-target:** for-orchestrator-synthesis

`git diff --name-only fffa7b5a~1 fffa7b5a` and `368b6af2~1 368b6af2` each list only `docs/working/research-2026-12-15-edit-deny-untested-cases.md`. The listed topics match rubric rows A1-A10 and A11-A21, C15-C21 (paraphrased — no quote available because the mapping spans two commit bodies and the rubric's two tables).

**Evidence:** `git show --stat fffa7b5a`, `git show --stat 368b6af2`, `docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:23-72`

---

## Claim 48: Commits f19a5334 and 47f4152d tallies: "fact-check k=1 (43 claims, 4 Incorrect, 5 Mostly accurate …)"; "fact-check k=3 (r1 54, r2 47, r3 47 claims; merged: 1 Incorrect at medium confidence, 10 Mostly accurate, 3 Unverifiable …)"; "the ten amber rows are fixed in fffa7b5a"; "amber rows A11-A21 fixed in 368b6af2"; rubric C22

**Location:** `git log main..HEAD` (f19a5334, 47f4152d)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the numbers against the reports as committed; does not re-check those reports' own verdicts.
**Legibility-target:** for-orchestrator-synthesis

`git show f19a5334:docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md`: `**Total claims checked:** 43`, `**Summary:** 33 verified, 5 mostly accurate, 0 stale, 4 incorrect, 1 unverifiable`. At 47f4152d: r1 `54`, r2 `47`, r3 `47`; merged `1 incorrect, 10 mostly accurate, 3 unverifiable`. Rubric A1-A10 "Fixed (fffa7b5a)", A11-A21 "Fixed (368b6af2)", C22 "Not verified: no Stage 2.5 run on this pass".

**Evidence:** `git show f19a5334:docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md`, `git show 47f4152d:docs/reviews/code-fact-check-report-r1-2026-12-15-edit-deny-untested-cases.md`, `docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:23-72`

---

## Claims Requiring Attention

### Incorrect
- **Claim 14a** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`): "the guard settles a HARD path before it reads taint state" reverses the order. `main()` stats the taint marker at `hooks/guard-trusted-writes.py:528` before `classify_path` at `:568`; executed with an unsearchable taint dir, the guard exits 1 before any HARD decision. Reword: the guard stats the marker on every call but uses it only in the SOFT branches.

### Mostly Accurate
- **Claim 2** (`…:12`): the Summary's first sentence says every call naming a guard HARD-tier file was refused by every spelling; the bare layout's checkout path was not. Add "except … (below)".
- **Claim 14b** (`…:68`): "no HARD-tier result depends on it" needs "unless the marker stat itself fails" (then the guard gives no decision).
- **Claim 17** (`…:69`): `:203-208` should be `:203-209` (the settings targets are added at `:209`).
- **Claim 29** (`…:158`): committed lines are cut inside the target (`/tmp/claude-10`), not before it.
- **Claim 35** (`…:184`): `hooks/../skills/s/SKILL.md` folds onto a SOFT skills path, not an "ordinary" one.
- **Claim 36** (`…:185`): Q-476's Read line names the re-test's harness and two other probes; say "not this one" instead of "only the re-test's".
- **Claim 37** (`…:190`): the N12 cite `:210-215` is the dir target and the comment; the per-entry check is `:219-228`.
- **Claim 43** (`runs/…/harness/run-all.sh.txt:4-6`): header omits E4 (stored file kept as run; record only).
- **Claim 44** (`runs/…/harness/run-probe.sh.txt:14-16`): header omits `QPP_MODE`, `QPP_TTY` (already disclosed in the doc's Limits).

### Unverifiable
- **Claim 12** (`…:61`): pass 1-6 history; needs the unstored earlier passes.
- **Claim 21** (`…:84-85`): pass-1 trailing-whitespace finding and the pty smoke test; needs their logs or a sanctioned binary run.
- **Claim 33b** (`…:173-178`): steps 4-7 end to end; execution needs the real `claude` TUI, which the review may not start.

---

## Goal-Alignment Note

- **Success criterion (restated verbatim):** "a markdown report at that path, structured per the code-fact-check skill."
- **Answered:** yes. Report at `docs/reviews/code-fact-check-report-r2-2026-12-15-edit-deny-untested-cases.md`, `Commit: 47f4152d` at the top, 50 atomic claims with the seven mandatory fields plus a Legibility-target each. All eight focus areas were checked: every summary row and E1-E3 cell against `results/` (Claims 5-7, 22-27, executed column cross-check); the E3 guard column, observed and inferred, by running the real guard on both raw and folded spellings (Claims 26-27); the 368b6af2 changes (Claims 2-3, 14a-17, 36-39); counts and pass history (Claims 11, 12, 18); line refs and quotes (Claims 17, 24, 37, 40-42); mechanisms (Claims 23, 28, 29); steps 1-3 executed, 4-7 static (Claims 32-33b); commit messages (Claims 46-48).
- **Out of scope:** `docs/reviews/*` as subjects (only used as evidence for references); any live or fake-API `claude` run; editing the stored harness or the research doc; committing.
- **Escalate:** Claim 14a is a doc-only Incorrect (a Limits sentence introduced in 368b6af2 from the security endorsement's wording, and rubric C15 repeats it). It does not change any probe result: the stored HOOKDENY rows show the marker stat returned in those runs. Its weight is the edge Claim 14b names: on Python 3.11 a taint dir the guard cannot search makes the guard exit before its `hard-resolved` deny, the only gate on the bare-host gap. No processes were left running (orphan-mirror survivors stopped by PID; `ps` shows none).
