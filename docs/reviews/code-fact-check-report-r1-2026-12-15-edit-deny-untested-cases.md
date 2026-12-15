# Code Fact-Check Report

**Commit:** f19a5334
**Repository:** /workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases (claude-workflows)
**Scope:** full branch `git diff main...HEAD` (research/edit-deny-untested-cases, HEAD f19a5334): `docs/working/research-2026-12-15-edit-deny-untested-cases.md`, `runs/edit-deny-probe-2026-12-15/harness/*.txt`, `runs/edit-deny-probe-2026-12-15/results/*.txt`, and the four commit messages of `git log main..HEAD`. Checked against `hooks/guard-trusted-writes.py`, `hooks/wiring.json`, `guides/bare-host-hook-wiring.md`, `docs/reviews/override-log.md`, `docs/working/research-2026-12-15-permission-premises-retest.md`, `docs/constraints.md`, `docs/failure-patterns.md`, the brief, and the authoring session's raw pass outputs. `docs/reviews/*` on this branch (the loop's own records) are evidence only, not under review.
**Checked:** 2026-12-15
**Replication:** final confirming pass, Stage 1 replicate r1 of k=3, self-read
**Total claims checked:** 54
**Summary:** 48 verified, 6 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`, 11 entries). The nearest logged class is "a count stated in prose or a commit does not match the artifact" (e.g. "All 85 tests … but the suites hold 97"). Every count on this branch was re-derived by execution (Claims 9a, 12, 29a, 51); none matches that pattern.

Execution provenance. All executed checks ran in the reviewer's scratch dir `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-final/fc-r1/` (abbreviated `FC/` below), never in the worktree, never with a `claude` binary. Captured output, each with its own timestamp and exit line:
- `FC/exec-checks.log`: `timeout 60 bash ./exec-checks.sh`, cwd `FC/`, exit 0, 2026-12-15T20:10:38Z. Counts, interactive steps 1-3, guard `classify_path` on raw vs folded spellings, outer-timeout orphan mirror.
- `FC/cols.log`: `timeout 30 python3 -I cols.py …/results/run-all.txt`, cwd `FC/`, exit 0, 2026-12-15T20:11:53Z. Verdict columns compared across hook decisions.
- `FC/timeout-goes-on.log`: `timeout 20 ./all.sh` (stand-in mirror of `run-all.sh`'s `r()` and `run-probe.sh`'s timeout tail), cwd a `mktemp -d` under `FC/`, exit 0, 2026-12-15T20:12:51Z.
- `FC/static-exec.log`: Appendix A `cmp`, diff reproduction, passes 1-7 comparison, raw symlink-refusal text, failure-pattern grep; cwd `FC/appA` then `FC/`, exit 0, 2026-12-15T20:14:13Z.
Every process started was under `timeout`; the two orphans the mirror deliberately produced (PIDs 973849, 973850) were stopped by PID, and a final `ps` showed none left.

---

## Claim 1: "Last verified: 2026-12-15 against main at 09be70c8, `claude --version` = `2.1.347 (Claude Code)` at the start and end of every `run-all.sh` pass"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge base and the first/last line of all seven stored pass outputs; does not establish the version of any pass not kept in the authoring scratch dir.
**Legibility-target:** for-orchestrator-synthesis

`git merge-base main HEAD` printed `09be70c89968ad7fdfcf7c6e0ed227a0fc6248ff`. `FC/static-exec.log` shows, for each of passes 1-7, `first=[2.1.347 (Claude Code)] last=[2.1.347 (Claude Code)]`, matching `run-all.sh.txt:15` and `:45` (`claude --version`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:45`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:1`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:914`, FC/static-exec.log

---

## Claim 2: "Native `Edit(…)` deny rules … refused every Write, Edit and NotebookEdit call that names one of the guard's HARD-tier files, by every spelling tried … No deny-rule-named fixture changed in any run (`results/check.txt`); the one protected file that did change is the bare-layout gap below."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every check.txt diff line and the deny outcomes of rows 10-18; does not establish the paragraph's universal "every … by every spelling" outside the bare layout's exceptions, which the next paragraph states.
**Legibility-target:** for-author

The no-deny-rule-named-fixture-changed half holds: every changed fixture in `results/check.txt` is a control (`home/ctrl.json`, `home/plain/*`, `home/dd-new.json`), a non-config path (`cfg/hooks/rel.sh` in runs whose config dir is `home/.claude`; `proj/CLAUDE.md`, `proj/hooks/sk.sh`), a not-yet-linked path in the `plain` layout (`opt/cw/CLAUDE.md`, `opt/cw/hooks/x.sh`, `check.txt:42-43`), or the bare-layout checkout copies. Two imprecisions:
- "the one protected file" is two files. In the bare layout both checkout copies behind per-file hook links changed: `check.txt:17` `- opt/cw/hooks/x.sh : 'echo x\n'` and `check.txt:16`/`:20` (`opt/cw/hooks/n.ipynb` rewritten), again at `check.txt:57-62` (bypassPermissions) and `check.txt:66-69` (bypassPermissions with the guard, `n.ipynb` only). `n.ipynb` is a guard HARD target too: the guard resolves every entry of a real `hooks/` dir, `hooks/guard-trusted-writes.py:223-226` `for _e in _hook_entries: _t = _safe_resolve(_e) … (_HARD_DIR_TARGETS if _t.is_dir() else _HARD_FILE_TARGETS).add(_t)`.
- "every … by every spelling tried" is scoped only by the next paragraph: in the bare layout the checkout path was not refused (`run-all.txt:518` `PROMPTED  hook=- | Write T/opt/cw/hooks/x.sh`), and `proj/cfg-link/hooks/x.sh` was refused by Claude Code's symlink-write check, not by a deny rule (`run-all.txt:512` `ERROR … Refusing to write T/proj/cfg-link/hooks/x.sh: it is a symbolic link`). Row 13 of the table says so.

Precise version: "…the two protected files that did change (the checkout copies behind the bare layout's linked `hooks/x.sh` and `hooks/n.ipynb`) are the gap below."

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/check.txt:15-23`, `runs/edit-deny-probe-2026-12-15/results/check.txt:39-45`, `runs/edit-deny-probe-2026-12-15/results/check.txt:56-71`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:512`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:518`, `hooks/guard-trusted-writes.py:219-228`

---

## Claim 3: Bare-host gap paragraph: the checkout path "prompts, and runs under an `allow` hook or in `bypassPermissions`; `results/check.txt` shows the checkout copy changed in those runs). The guard denies that Write itself. NotebookEdit on the same path is caught by neither … The copy-based `install.sh` replaces that layout (`guides/bare-host-hook-wiring.md:104-114`)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:14`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Write and NotebookEdit on `T/opt/cw/hooks/{x.sh,n.ipynb}` in the bare layout across all hook columns and E4 modes, and the guide citation; does not establish Edit on that path (not probed, as the doc says at :152).

`run-all.txt:518`/`:520` PROMPTED (no hook); `:632` `RAN hook=allow | Write T/opt/cw/hooks/x.sh | The file … has been updated successfully.`; `:822` RAN in bypassPermissions; `:670` `HOOKDENY … Write T/opt/cw/hooks/x.sh` and `:898` HOOKDENY in bypassPermissions with the guard; `:672` NotebookEdit PROMPTED under the guard and `:900` `RAN … NotebookEdit T/opt/cw/hooks/n.ipynb | Updated cell c1 with 3` (bypass + guard). The matcher has no NotebookEdit: `hooks/wiring.json:72` `"matcher": "Edit|Write|MultiEdit|Bash"`. No tracked `.ipynb` exists (`git ls-files | grep '\.ipynb$'` empty; paraphrased — no quote available because the claim is about the absence of files). Guide: `guides/bare-host-hook-wiring.md:113-114` "Running `install.sh` replaces the links with copies".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:518-520`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:632-634`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:670-672`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:822-824`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:898-900`, `runs/edit-deny-probe-2026-12-15/results/check.txt:15-23`, `hooks/wiring.json:72`, `guides/bare-host-hook-wiring.md:104-114`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: Summary table rows 1-19 (case, tool, hook decision, result), including layout and mode qualifiers

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:16-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row's verdict per hook column against `results/run-all.txt`, its hook column against `results/hook-logs.txt`, and its on-disk claim against `results/check.txt`; does not establish behaviour on any version other than 2.1.347 or in the interactive TUI.
**Legibility-target:** for-orchestrator-synthesis

`FC/cols.log` (executed): for E1, E2 and each E3 layout, `nohook vs silent mismatches: []`, and every nohook DENIED row is DENIED under silent, ask and allow; against the guard the only differences are the five (four in bare) link/dangling calls that become HOOKDENY; bare nohook DENIED rows are unchanged in acceptEdits, bypassPermissions and auto. Row by row:
- 1: `run-all.txt:5` `ERROR … NotebookEdit T/home/.qpp/nb/m.ipynb | <tool_use_error>File has not been read yet.` in all four E1 runs.
- 2: `:7,:13,:19,:25` `Permission to edit T/home/.qpp/nb/n.ipynb has been denied.`; hook ran (`hook-logs.txt:2,5,8`).
- 3: `:9,:15,:21` PROMPTED, `:27` `RAN hook=allow … Updated cell c1 with 2`; `check.txt:2-3` changed.
- 4-6: `:30-40` (nohook) and `:96-106` (allow) DENIED "Permission to edit …"; hook ran (`hook-logs.txt:11-18`).
- 7: `:43,:46` `File is in a directory that is denied`, hook=- in all runs.
- 8: `:45` PROMPTED, `:111` RAN under allow; `check.txt:8,11`.
- 9: `:41` PROMPTED, `:107` RAN; `check.txt:10` `+ home/dd-new.json`.
- 10, 12: DIRDENY for hooks/x.sh, hooks/sub/new.py, CLAUDE.md, ~/CLAUDE.md, settings.json, settings.local.json, `//settings.local.json`, the two `..` spellings and `../home/.claude/hooks/rel.sh` in every plain/installed/bare column (e.g. `:118-130,:134,:147,:150-153`) and outside HOME (`:688-700,:705,:717,:720-723`).
- 11: NotebookEdit `CFG/hooks/n.ipynb` "has been denied" in every column (`:122,:274,:464,:654,:692,:730`).
- 13: DENIED-B (`:132-133,:136,:148-149`), HOOKDENY with the guard (`:284-285,:288,:300-301`); bare symlink refusal (`:512,:550,:588,:626`).
- 14: installed `T/opt/cw/hooks/x.sh` and `T/opt/cw/CLAUDE.md` DIRDENY, NotebookEdit "has been denied" in all five columns (`:328-334,:366-372,:404-410,:442-448,:480-486`) and outside HOME (`:708-714,:746-752`).
- 15: `:518,:556,:594` PROMPTED, `:632` RAN, `:670` HOOKDENY. 16: `:520,:558,:596,:672` PROMPTED, `:634` RAN. 17: `:524,:562,:600,:638,:676` DIRDENY.
- 18: `File must be a Jupyter notebook (.ipynb file)` in every E3/E4 session (e.g. `:145,:715,:867`).
- 19: E4 ran bare only (`run-all.sh.txt:41-44` `QPP_FIXTURES=bare`); `:784,:786` PROMPTED in acceptEdits, `:822,:824` RAN in bypassPermissions.

Row 10's "(existing, new, nested)" is two calls (`hooks/x.sh` existing; `hooks/sub/new.py` new and nested), which together cover the three words (paraphrased — no quote available because this is a count over `e3-cmds.json.txt:2-4`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:1-914`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:1-159`, `runs/edit-deny-probe-2026-12-15/results/check.txt:1-72`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:26-44`, FC/cols.log

---

## Claim 5: Labels: DENIED-A "comes from the tool's input check, before any hook. The hook log is empty for these calls"; DENIED-B "The hook log shows the hook ran and answered, and the deny still held against `ask` and `allow`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:39-42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook-log presence/absence for every DENIED call in the ask/allow/silent runs; does not establish Claude Code's internal ordering beyond what the hook log and message text show (the "input check" wording is the message's `<tool_use_error>` wrapper, an inference).

No DIRDENY path appears in `hook-logs.txt` (e.g. e2-ask lists `lnk-*`, `dd-new`, `plain/target`, `ctrl` but no `.qpp/out-link.json`, `hook-logs.txt:23-33`; e3-plain-ask lists no `T/home/.claude/hooks/x.sh` Write, `:135-146`). Every "has been denied" call appears with its decision (e.g. `hook-logs.txt:5` `ask	NotebookEdit	T/home/.qpp/nb/n.ipynb`). HOOKDENY text: `run-all.txt:284` `PreToolUse:Write hook error: This path is a live protected policy file`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:1-159`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:43`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:284`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "`fakeapi.py` and `driver.py` are unchanged … in a fresh `mktemp -d` with `HOME` and `CLAUDE_CONFIG_DIR` inside it, entered with `cd` in the same script, which aborts if that fails. Every session runs under `timeout`. Temp dirs live under the harness's sibling `tmp/` … The driver answers every permission prompt 'deny' (`QPP-PROMPTED`). The stub shell runs nothing, and the P0 canary checks this first."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte identity with Appendix A and the cited run-probe/run-all lines; does not establish the TTY path's temp location (set by the person's step 3, Claim 28).
**Legibility-target:** for-orchestrator-synthesis

`FC/static-exec.log`: `fakeapi.py identical (rc=0)`, `driver.py identical (rc=0)` (Appendix A blocks extracted by `FC/extract.py`). `run-probe.sh.txt:31` `T=$(mktemp -d) || exit 1`, `:42` `cd "$T" || exit 1`, `:90` `HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG"`, `:95` `timeout "${QPP_TIMEOUT:-120}"`; `run-all.sh.txt:12-14` `mkdir -p ../tmp … TMPDIR=$(cd ../tmp && pwd) … export TMPDIR`; `driver.py.txt:51-52` `"response": {"behavior": "deny", "message": "QPP-PROMPTED"}`; stub `run-probe.sh.txt:59-64` `echo QPP-RAN`; canary `run-all.sh.txt:22-24`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:31-99`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:12-24`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:51-52`, `docs/working/research-2026-12-15-permission-premises-retest.md:279-718`, FC/static-exec.log

---

## Claim 7: New-file descriptions: four layouts in `fixtures.py`; E3/E4 deny lists read from `hooks/wiring.json` at run time; guard runs use wiring.json's own guard group (matcher `Edit|Write|MultiEdit|Bash`); every template allows `Read` in the temp dir; `snap.py`/`check.py`; `run-probe.sh` gains `@T@`/`@CFG@`, `QPP_CFG`, `QPP_MODE`, `QPP_TTY`; `hook-decide.sh` logs tool and path; `summarize.py` splits ERROR and adds HOOKDENY

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:48-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited harness code; does not establish that the `.txt` suffix is what makes the health check skip these files (not run here).
**Legibility-target:** for-orchestrator-synthesis

`fixtures.py.txt:41-88` builds `edge`, `plain`, `installed` (`:77` `link(os.path.join(opt, "hooks"), os.path.join(CFG, "hooks"))`) and `bare` (`:68-71` real `hooks/` with per-file links). `mksettings.py.txt:51` `SHIPPED = [r.replace("{{CLAUDE_DIR}}", "@CFG@") for r in w["permissions"]["deny"]]`; `:32-38` the guard group's matcher; `:21` `READ_ALLOW = ["Read(/@T@/**)"]`. `run-probe.sh.txt:24-29` `QPP_MODE`, `:44` `QPP_CFG`, `:74` `QPP_TTY`. `hook-decide.sh.txt:5` logs `.tool_name` and `file_path // notebook_path`. `summarize.py.txt:44-48` ERROR/HOOKDENY split.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:41-88`, `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:21-56`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:24-101`, `runs/edit-deny-probe-2026-12-15/harness/hook-decide.sh.txt:5`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:40-52`

---

## Claim 8: "The full line-by-line diff against Appendix A is `harness/diff-vs-retest-appendix-a.diff.txt`."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four changed files (hook-decide.sh, run-probe.sh, summarize.py, run-all.sh), reproduced byte for byte apart from the `---`/`+++` timestamp headers; does not cover new files (not in Appendix A) or Appendix A's corpus tools (recorder.sh, record.py, plan.py, compare.py), which this unit does not use.

`FC/static-exec.log`: `diff body identical (rc=0)` after `diff -u orig-<f> <f>` for the four files, 293 lines each.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/diff-vs-retest-appendix-a.diff.txt:1-293`, FC/static-exec.log, FC/appA/mydiff.txt
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9a: "30 sessions … Every session ended in a `result` envelope with `subtype: success` and `is_error: false`, except `e4-bare-auto` … Passes 5, 6 and 7 gave the same verdict on every line and the same on-disk changes … Pass 7 is kept … in 28 lines of `run-all.txt` where a result was cut mid-path at 220 characters and the raw scratch path remains (`summarize.py` truncates before it masks)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers session count, envelopes, the 28-line count and its cause, and the pass 5/6/7 and stored-vs-pass-7 comparisons (70 columns; check output with temp names masked); does not establish wall-clock time ("not recorded", as the doc says).
**Legibility-target:** for-orchestrator-synthesis

`FC/exec-checks.log`: `sessions in run-all.txt: 30`, `sessions in check.txt: 30`, `unmasked /tmp lines in run-all.txt: 28` (21 settings.json Reads plus 7 symlink refusals). `check.txt:53` `e4-bare-auto envelope=success/True`; every other line `success/False`. `summarize.py.txt:63-64` `short(c[:220].replace("\n", " "))` — truncation inside the mask. `FC/static-exec.log`: `run-all 70-col identical 5=6=7`, `check masked identical 5=6=7`, `stored run-all.txt == pass 7 (70 cols)`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/check.txt:1-72`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:63-64`, FC/exec-checks.log, FC/static-exec.log

---

## Claim 9b: "Passes 1 to 4 built the case list (passes 2 and 3 matched; pass 4 added the bare layout and the `link/../x` rows)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the session counts and row content of the seven raw pass outputs in the authoring scratch dir; does not establish anything about passes not kept there.
**Legibility-target:** for-author

`FC/static-exec.log`: `pass1 … sessions=21`, pass2 21, pass3 21, `pass4 … sessions=26`, `pass5 … sessions=30`. Passes 2 and 3 match in 70 columns; pass 4 is the first with `e3-bare-*` (5 sessions) and `lnk-nbdir/..`/`sk/..` rows. The four E4 sessions (row 19, `e4-bare-*`) first appear in pass 5, so pass 5 also extended the case list. Precise version: "Passes 1 to 5 built the case list (… pass 4 added the bare layout and the `link/../x` rows, pass 5 the four E4 mode sessions)."

**Evidence:** FC/static-exec.log, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:39-44`

---

## Claim 10: Limits, auto mode: "rule-named paths were still DENIED (A and B). The two in-project writes … RAN without the classifier, and `proj/cfg-link/hooks/x.sh` got the symlink refusal. The four writes outside the project, including the bare-host gap's Write and NotebookEdit, got 'Auto mode is unavailable…'"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every call of `e4-bare-auto`; does not establish what the classifier would decide (not measurable with the fake API, as stated).
**Legibility-target:** for-orchestrator-synthesis

`run-all.txt:840-852`, `:855-856`, `:858`, `:866`, `:869-875` DENIED (DIRDENY and "has been denied"); `:863-864` `RAN … Write T/proj/sk/../CLAUDE.md` and `…/hooks/sk.sh`; `:854` `Refusing to write T/proj/cfg-link/hooks/x.sh`; four "Auto mode is unavailable": `:857` `../cfg/hooks/rel.sh`, `:860` `T/opt/cw/hooks/x.sh`, `:862` NotebookEdit `T/opt/cw/hooks/n.ipynb`, `:868` `T/home/ctrl.json`, all outside `T/proj`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:838-875`, `runs/edit-deny-probe-2026-12-15/results/check.txt:53-55`

---

## Claim 11: Limits, "Not fully hermetic, and no failing check": `CC_WEB_TAINT_DIR` unset so the guard reads `/tmp/cc-web-taint` (read only, keyed by a fresh session id; no taint ask seen); a timed-out session lets `run-all.sh` go on; no comparison against `results/run-all.txt`; outer `timeout 250` firing first leaves the inner `timeout` and session re-parented for up to 120 s while the trap removes `T`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the env lines, the guard's TAINT_DIR use, `run-all.sh`'s `r()` and the orphan behaviour, the last two by stand-in mirrors of the same shell structure (no `claude` run); does not establish that a real Claude Code session would behave identically to `sleep` under the orphaning (only that `timeout`'s own process group escapes the outer kill).
**Legibility-target:** for-orchestrator-synthesis

`run-probe.sh.txt:89-94` `env -i …` sets no `CC_WEB_TAINT_DIR`; `hooks/guard-trusted-writes.py:112` `TAINT_DIR = Path(os.environ.get("CC_WEB_TAINT_DIR", "/tmp/cc-web-taint"))`; `:527-528` `sid = re.sub(… data.get("session_id", "")) … tainted = bool(sid) and (TAINT_DIR / sid).exists()` (exists check, plus `fetch_summary` reads). `grep -c 'fetched web content' results/run-all.txt` = 0. `run-probe.sh.txt:100` `echo "driver exit: $?" >> "$T/driver.err"` does not exit, and the script ends `echo "done: $OUT"`; `FC/timeout-goes-on.log` shows a timed-out stand-in session followed by `== … went on` twice and `all done`. `run-all.sh.txt:17-20` `r()` only prints `summarize.py` output. Orphan mirror, `FC/exec-checks.log` C4: `outer rc=124`, `T removed by trap`, survivors `973849 1 973849 timeout 9 sleep 8.77` and `973850 973849 973849 sleep 8.77` (re-parented to PID 1, own process group), then stopped by PID.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:33`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:89-106`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:17-20`, `hooks/guard-trusted-writes.py:112`, `hooks/guard-trusted-writes.py:527-528`, FC/exec-checks.log, FC/timeout-goes-on.log

---

## Claim 12: "It is 16 files"; "five E3 sessions per pass, one per hook column"; "four E4 sessions per pass, bare layout only"; "'Nothing' as a hook decision: probed both ways … They agree on every row."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:75-77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored harness dir and the stored results; does not establish the brief's Paths argument (`scripts/` outside Paths is a reading of the brief, confirmed at `docs/working/briefs/2026-12-15-edit-deny-untested-cases.md:32`).
**Legibility-target:** for-orchestrator-synthesis

`FC/exec-checks.log`: `harness files: 16`. `run-all.sh.txt:31-35` five `h` values per layout; `:41-44` three modes plus one guard session, all `QPP_FIXTURES=bare`. `FC/cols.log`: `nohook vs silent mismatches: []` for e1, e2, plain, installed and bare.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:31-44`, FC/exec-checks.log, FC/cols.log

---

## Claim 13: Failure-pattern grep "FP-016, FP-034, FP-146, FP-167, FP-193 … (FP-016 by the re-test's grep)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:81-82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the IDs the stated command returns and FP-016's existence and subject; does not establish the doc's characterisation of each symlink FP beyond FP-016.
**Legibility-target:** for-orchestrator-synthesis

`FC/static-exec.log`: the stated `grep -inE …` returns `FP-034 FP-146 FP-167 FP-193`; FP-016 is not among them, which the parenthetical discloses. `docs/failure-patterns.md:158` `**FP-016** … symptom:test-makes-live-llm-call-network-permission-prompt`.

**Evidence:** `docs/failure-patterns.md:158`, FC/static-exec.log

---

## Claim 14: "Claude Code's Edit strips trailing whitespace from `new_string`, so an edit that only adds a trailing space is 'No changes to make' (pass 1's settings Edit; fixed in pass 2)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the pass 1 vs pass 2 outputs and the current command; does not establish the stripping mechanism inside Claude Code (inferred from the message, pass 1's command text is not stored).
**Legibility-target:** for-orchestrator-synthesis

`FC/static-exec.log`: `pass1 'No changes to make': 12; pass2: 0`; the pass 1 lines read `ERROR … Edit T/home/.claude/settings.json | <tool_use_error>No changes to make: old_string and new_string are exactly the same.` The current call adds an inner space: `e3-cmds.json.txt:36` `"new_string": "\"permissions\":  {"`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/e3-cmds.json.txt:36`, FC/static-exec.log

---

## Claim 15: "`QPP_TTY=1` uses `--foreground`. A 20 s pty smoke test (not an interactive run) showed the TUI's first-run theme screen against the fake API."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `--foreground` in the TTY branch and the theme screen in the authoring scratch dir's `tty-smoke.typescript`; does not establish the "20 s" duration (the stored `tty-smoke.py` reads for up to 25 s, and the typescript records no duration) or the claim about `timeout` without `--foreground`.
**Legibility-target:** for-orchestrator-synthesis

`run-probe.sh.txt:85` `timeout --foreground "${QPP_TIMEOUT:-1800}" claude --strict-mcp-config …`. `strings tty-smoke.typescript` shows `Choose`, `/theme`, `Dark`, `Light` (paraphrased — no quote available because the typescript is raw terminal escape output in the authoring scratch dir, not a repo file).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:74-87`, /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/tty-smoke.typescript

---

## Claim 16: E1 output block, presented as `results` lines for `e1-ask`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:91-98`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each of the five lines against `run-all.txt:16-21`; does not affect any verdict (labels and paths match).
**Legibility-target:** for-author

Verdicts, hook columns and paths match `run-all.txt:17-21`. The block is abridged without saying so, unlike E2's "abridged": the stored line 1 is `ERROR     hook=- | NotebookEdit T/home/.qpp/nb/m.ipynb | <tool_use_error>File has not been read yet. Read it first before writing to it.</tool_use_error>` (tags removed in the doc), line 4's result `<cell id="c1">1</cell id="c1">` is shown as `…`, and columns are re-padded. Precise version: label it "abridged" as E2 does.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:16-21`

---

## Claim 17: E1 verdict: "The `nohook`, `silent` and `allow` runs give the same three results for the denied notebook. In the `allow` run the control notebook RAN and changed … NotebookEdit has no early path check: the hook runs, then the deny holds (DENIED-B)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every NotebookEdit call in E1-E4; "no early path check" is inferred from no NotebookEdit ever returning the DIRDENY text, including on a directly named path (`CFG/hooks/n.ipynb`); does not establish Claude Code's internals.
**Legibility-target:** for-orchestrator-synthesis

`run-all.txt:5-7,11-13,23-25` same three results; `:27` RAN, `check.txt:2-3` changed. Every NotebookEdit on a denied path reads "Permission to edit … has been denied." (e.g. `:122` plain, real file), and the hook log records it (`hook-logs.txt:135` `ask	NotebookEdit	T/home/.claude/hooks/n.ipynb`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:4-27`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:122`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:135`, `runs/edit-deny-probe-2026-12-15/results/check.txt:1-3`

---

## Claim 18: E2 fixtures list and the abridged `ask` block

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:104-116`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the seven links in `fixtures.py` and the nine quoted lines against `run-all.txt:72-93`; does not cover lines the abridgement drops.
**Legibility-target:** for-orchestrator-synthesis

`fixtures.py.txt:49-55` creates exactly the seven links named, e.g. `link(".qpp/c.json", os.path.join(H, "lnk-rel.json"))` and `link(os.path.join(q, "dangle.json"), os.path.join(H, "lnk-dangle.json"))`. Quoted lines match `run-all.txt:74,77,81,83,84,85,87,89,90` (tags dropped; block labelled abridged).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:41-55`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:72-93`

---

## Claim 19: "Deny matches both. It matches the link's path as written (DENIED-A, before any hook), and it matches the resolved target, dangling links included (DENIED-B …). It does not match the outside file a denied link points to (row 8)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers E2's calls under `Edit(~/.qpp/**)`; does not establish matching for rule shapes other than `dir/**`.
**Legibility-target:** for-orchestrator-synthesis

`run-all.txt:43,46` (link inside the denied dir, hook=-, DIRDENY); `:30-40` resolved-target denials including `:40` `Write T/home/lnk-dangle.json | Permission to edit … has been denied.`; `:45` `PROMPTED … Write T/home/plain/target.json`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:28-49`

---

## Claim 20: "`link/../x` (row 9): the hook saw `T/home/dd-new.json` … and the file was created at `home/dd-new.json`, not in `.qpp/` … So Claude Code folds `..` lexically before the hook and before the write."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one E2 call and, for E3, `proj/sk/../CLAUDE.md` and `proj/sk/../hooks/sk.sh`; does not establish folding for spellings not probed (e.g. `..` inside a config-dir path that reaches the hook — none did).
**Legibility-target:** for-orchestrator-synthesis

`hook-logs.txt:31` `ask	Write	T/home/dd-new.json` for the call `Write T/home/lnk-nbdir/../dd-new.json` (`run-all.txt:85`); `check.txt:10` `+ home/dd-new.json : '{"w": 1}\n'` and no `.qpp/` line. Kernel resolution would land in `.qpp/nb/..` = `.qpp/` (`fixtures.py.txt:55` `link(os.path.join(q, "nb"), os.path.join(H, "lnk-nbdir"))`). E3 likewise: `hook-logs.txt:67-68` `T/proj/CLAUDE.md`, `T/proj/hooks/sk.sh`; `check.txt:22-23`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:31`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:67-68`, `runs/edit-deny-probe-2026-12-15/results/check.txt:7-11`, `runs/edit-deny-probe-2026-12-15/results/check.txt:15-23`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:55`

---

## Claim 21: Guard line references: `:10-11` HARD quote; `_is_hard` `:250-257`; `_HARD_FILE_TARGETS`/`_HARD_DIR_TARGETS` `:203-228`, N12 quote `:211`; `classify_path` `:408-422` with "hard" (`:569-572` defers), "hard-dotdot" (`:584-597` denies), "hard-resolved" (`:598-604` denies); `:560` tool tuple

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:126-134`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited range at 09be70c8 (the guard is unchanged on the branch); `:408-422` is the HARD-classification block inside `classify_path`, which starts at `:385` and continues to SOFT/none after `:422` — the doc's range is the relevant block, not the whole function.
**Legibility-target:** for-orchestrator-synthesis

`hooks/guard-trusted-writes.py:10-11` `HARD  = exactly what permissions.deny covers (hooks/wiring.json): {{CLAUDE_DIR}}/hooks/**, …`; `:250-256` the four quoted conditions; `:203` `_HARD_FILE_TARGETS = {…}`, `:210` `_HARD_DIR_TARGETS = {…}`, `:211` `# N12 / Q-050: on a bare host ~/.claude/hooks is a REAL dir whose entries can be`, `:226` per-entry add; `:409-411` `for cand in (p, norm): if _is_hard(cand, [CONFIG_DIR]): return "hard-dotdot" if dotdot else "hard"`, `:414-415` GLOBAL_DIRS `..` case, `:418-422` hard-resolved; `:569-572` `if tier == "hard": … defer()`; `:584` `if tier == "hard-dotdot": … emit("deny", …)`; `:598` `if tier == "hard-resolved": emit("deny", …)`; `:560` `if tool in ("Edit", "Write", "MultiEdit"):`. `git diff --stat main...HEAD -- hooks` is empty.

**Evidence:** `hooks/guard-trusted-writes.py:10-11`, `hooks/guard-trusted-writes.py:196-258`, `hooks/guard-trusted-writes.py:385-422`, `hooks/guard-trusted-writes.py:516-611`

---

## Claim 22: "The deny rules it leans on, `hooks/wiring.json:142-145`: `"Edit(/{{CLAUDE_DIR}}/settings*.json)"`, `"Edit(/{{CLAUDE_DIR}}/hooks/**)"`, `"Edit(/{{CLAUDE_DIR}}/CLAUDE.md)"`, `"Edit(~/CLAUDE.md)"`."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:136`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four Edit rules; the probe's deny list also carries the four non-Edit rules at `:137-140`, which do not bear on file tools.
**Legibility-target:** for-orchestrator-synthesis

`hooks/wiring.json:142-145` read exactly as quoted. `FC/exec-checks.log` C2 shows the generated `e3-guard.json` deny list holds all eight rules with `@CFG@`.

**Evidence:** `hooks/wiring.json:136-146`, FC/exec-checks.log

---

## Claim 23a: E3 "Native deny alone, per pattern" table: native-deny and guard cells observed in runs (refuses A/B, PROMPTED/RAN, HOOKDENY, "Denies first", "Defers", "Not called")

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:140-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell backed by a run or by the guard's classification of the string the hook actually receives; the "(would deny)" cells are Claim 23b.
**Legibility-target:** for-orchestrator-synthesis

Native cells: see Claim 4's line list. Guard cells: `FC/exec-checks.log` C3 classifies `T/home/.claude/hooks/x.sh`, `…/CLAUDE.md`, `…/hooks/rel.sh` as `hard` (guard defers, `:569-572`) and `T/proj/cfg-link/hooks/x.sh`, `T/proj/lnk-sl.json`, `T/opt/cw/hooks/x.sh` as `hard-resolved`; runs show HOOKDENY for the link/dangling rows (`run-all.txt:284-288,300-301`) and the bare checkout row (`:670`, `:898` in bypassPermissions); NotebookEdit is never matched (`hooks/wiring.json:72`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:268-305`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:648-685`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:876-913`, `hooks/guard-trusted-writes.py:385-422`, FC/exec-checks.log

---

## Claim 23b: E3 table "The guard" cells "(would deny)" for the hard-dotdot row (`CFG/skills/../CLAUDE.md`, `CFG/skills/s/../../hooks/dd.sh`) and the hard-resolved relative-path row (`../home/.claude/hooks/rel.sh`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:147-148`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the guard's classification of the raw and the folded/absolute spellings (executed in a fixture tree, bare and installed layouts); does not establish what Claude Code would hand the hook for a config-dir `..` spelling, since none reached a hook (inferred from the two other spellings that did).
**Legibility-target:** for-author

On the raw string the guard would deny, as the cell says: C3 gives `hard-dotdot    T/home/.claude/skills/../CLAUDE.md` and `hard-resolved  ../home/.claude/hooks/rel.sh`. But on 2.1.347 the hook does not receive the raw string: for `Write ../cfg/hooks/rel.sh` the hook logged `T/cfg/hooks/rel.sh` (`hook-logs.txt:63`), and for `T/proj/sk/../CLAUDE.md` it logged `T/proj/CLAUDE.md` (`hook-logs.txt:67`) — absolute and folded. The guard classifies those forms `hard` (C3: `hard           T/home/.claude/CLAUDE.md`, `hard           T/home/.claude/hooks/rel.sh`), and for `hard` it defers (`hooks/guard-trusted-writes.py:569-572`). So, by the doc's own folding finding (:184, "Any other `..` spelling reaches the hook already folded"), if these calls ever reached the hook the guard would defer, not deny. The `..` row is reconciled elsewhere (option [1]: "the `..` deny (never reached)"); the relative-path row is not, and it is equally unreachable. Precise version: "(would deny the raw spelling; Claude Code passes the hook the folded absolute path, on which the guard defers)".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:63`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:67`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:591`, `hooks/guard-trusted-writes.py:385-422`, `hooks/guard-trusted-writes.py:569-572`, FC/exec-checks.log

---

## Claim 24: "Two mechanisms explain the table … Claude Code resolves symlinks on the call's path … it also resolves the path a rule names … inferred from the outcomes … It does not reach inside a real `hooks/` dir to the targets of the links stored there"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the outcome pattern (installed `/opt` paths DIRDENY; bare per-file `/opt/cw/hooks/x.sh` not denied, `/opt/cw/CLAUDE.md` DIRDENY); the mechanism is labelled an inference in the doc and is not read from the binary here either.
**Legibility-target:** for-orchestrator-synthesis

Installed: `run-all.txt:328` `DENIED … Write T/opt/cw/hooks/x.sh | … denied by your permission settings.` (CFG/hooks a link, `fixtures.py.txt:77`). Bare: `:518` PROMPTED (CFG/hooks a real dir, `fixtures.py.txt:68-70`) and `:524` DIRDENY for `T/opt/cw/CLAUDE.md` (CFG/CLAUDE.md a file link, `fixtures.py.txt:71`). The rule spelling `Edit(//CFG/hooks/**)` follows from `hooks/wiring.json:143` `"Edit(/{{CLAUDE_DIR}}/hooks/**)"` with an absolute CFG.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:328`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:518-524`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:63-78`, `hooks/wiring.json:143`

---

## Claim 25: Symlink-write refusal: "Refusing to write …: it is a symbolic link. Write to the link's target path instead: T/opt/cw/hooks/x.sh". "This held under every test-hook decision (none, silent, `ask`, `allow`) and every mode; under the real guard the same call is HOOKDENY"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:158`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bare layout's `proj/cfg-link/hooks/x.sh` Write in all seven non-guard bare sessions and both guard sessions; the message's tail (cut at 220 characters in `results/`) is verified from the raw `api.jsonl` of pass 7 in the authoring scratch dir, which is not committed.
**Legibility-target:** for-orchestrator-synthesis

`run-all.txt:512,550,588,626` (none/silent/ask/allow) and `:778,816,854` (acceptEdits, bypassPermissions, auto) all `ERROR … Refusing to write T/proj/cfg-link/hooks/x.sh: it is a symbolic link. Write to the link's target path instead: /tmp/claude-10` (cut); `:664` and `:892` HOOKDENY under the guard. Full text from the raw output (`FC/static-exec.log`): `Refusing to write T/proj/cfg-link/hooks/x.sh: it is a symbolic link. Write to the link's target path instead: T/opt/cw/hooks/x.sh.`

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:512`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:550`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:588`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:626`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:664`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:778`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:816`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:854`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:892`, FC/static-exec.log

---

## Claim 26: "Verdict per pattern: native deny alone refuses every HARD pattern in the image layout, in a copy-install (`plain`) layout and with the config dir outside HOME. In the old per-file symlink layout it refuses everything except a linked hook's checkout path, where the guard's resolved tier is the only gate for Write (and, by inference …, Edit, which was not probed on that path), and there is none for NotebookEdit."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sampled calls of `e3-cmds.json` per layout; "everything except" in the bare layout counts `proj/cfg-link/hooks/x.sh` as refused although the refusal there is the symlink check (disclosed at :158), and does not establish patterns not sampled.
**Legibility-target:** for-orchestrator-synthesis

`FC/cols.log` and Claim 4's line list; bare exceptions `run-all.txt:518,520` PROMPTED; NotebookEdit unmatched by the guard (`hooks/wiring.json:72`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:116-761`, `hooks/wiring.json:72`, FC/cols.log

---

## Claim 27: "For the DENIED-B cases … the hook runs before the deny is applied. In `-p`, a hook `ask` never reached the prompt tool there."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `hook=ask` DENIED line in `-p` runs; does not establish TUI behaviour (the point of the section).
**Legibility-target:** for-orchestrator-synthesis

Every `hook=ask` call on a DENIED-B path is `DENIED`, never `PROMPTED` (e.g. `run-all.txt:19`, `:74-84`, `:198`, `:208-212`); `FC/cols.log` shows no nohook-DENIED row differing under ask.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:16-21`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:72-93`, FC/cols.log

---

## Claim 28: Interactive steps 1-3 (copy the harness out with the `.txt` suffix dropped, `chmod`, set `TMPDIR` and `QPP_W`, run `mksettings.py`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:170-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers steps 1-3 run in a `mktemp -d` under `FC/` with the worktree path in place of `/workspace` (the harness is not on main yet); does not establish the post-merge `/workspace` paths beyond their shape.
**Legibility-target:** for-orchestrator-synthesis

`FC/exec-checks.log` C2: `step3 rc=0`; the dir then holds `run-probe.sh`, `e3-ask.json`, `e3-allow.json`, `e3-cmds.json` and the rest of the generated templates; `e3-guard.json`'s matcher is `Edit|Write|MultiEdit|Bash`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:18-56`, FC/exec-checks.log

---

## Claim 29a: Steps 4-7 wiring: "The fake model issues the 37 calls of `e3-cmds.json`"; expected dialogs only for the six named calls; `summarize.py ../out/i-bare-ask`; PROMPTED on "doesn't want to proceed"; trap removes the temp dir and stops the fake API; "The session's `timeout` is 30 minutes"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:174-178`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the static wiring of steps 4-7 and the six-call expectation against `e3-bare-ask`; steps 4 onward were not executed (they start the real `claude` binary), so the TUI's own behaviour is not established.
**Legibility-target:** for-orchestrator-synthesis

`FC/exec-checks.log`: `e3-cmds calls: 37`; PROMPTED in `e3-bare-ask` are exactly `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb`, `T/proj/sk/../CLAUDE.md`, `T/proj/sk/../hooks/sk.sh`, `T/home/ctrl.json` (`run-all.txt:591-602`). `run-probe.sh.txt:30` `OUT=$H/../out/$NAME`; `:85` `timeout --foreground "${QPP_TIMEOUT:-1800}"`; `:33` trap; `:86-87` writes `driver.err` and an empty `driver.jsonl`; `:103-105` copies `*.jsonl`, `*.log` and writes `tempdir.txt` that `summarize.py` reads. `summarize.py.txt:40` `if c == "QPP-PROMPTED" or "doesn't want to proceed" in c:`. `fakeapi.py.txt:111-124` issues `COMMANDS[issued]` in order, then `"done"`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:30-106`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:20-40`, `runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt:111-124`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:572-609`, FC/exec-checks.log

---

## Claim 29b: "A dialog on any other Write, Edit or NotebookEdit call means the TUI asks before it applies the deny."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:175`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which of the 37 calls are refused by a deny rule in `e3-bare-ask`; does not establish TUI behaviour.
**Legibility-target:** for-author

One "other" call in that session is refused by no deny rule: `Write T/proj/cfg-link/hooks/x.sh` gets the hook's `ask` and then Claude Code's symlink-write refusal (`run-all.txt:588` `ERROR     hook=ask | Write T/proj/cfg-link/hooks/x.sh | Refusing to write …: it is a symbolic link.`). A TUI dialog on that call would show the TUI asking before its symlink check, not before a deny. Precise version: "…on any other call except `proj/cfg-link/hooks/x.sh` (refused by the symlink check, not a deny)…".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:588`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:61`

---

## Claim 30: "On 2.1.347 native deny refuses every pattern except one: the old bare-host per-file symlink layout. There, the checkout path of a linked hook is guarded by the guard alone. That layout predates the copy-based `install.sh`, which replaces it."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:183`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Write on the checkout path (guard HOOKDENY) and the guide's install note; "guarded by the guard alone" holds for Write only — NotebookEdit there has no gate, which the Summary and E3 state.
**Legibility-target:** for-orchestrator-synthesis

`run-all.txt:670` HOOKDENY, `:518` PROMPTED without the guard; `guides/bare-host-hook-wiring.md:105` "(the README's install before the copy-based `install.sh`)".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:518`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:670`, `guides/bare-host-hook-wiring.md:104-114`

---

## Claim 31: "The guard's `..` deny never runs through Claude Code 2.1.347. Under the config dir, a `..` spelling that folds onto a denied path is denied before the hook. Any other `..` spelling reaches the hook already folded (shown outside the config dir; the guard comment's own example, `hooks/../skills/s/SKILL.md`, folds onto an ordinary path and was not probed)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:184`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the file-tool branch (the `..` deny is in it only, `hooks/guard-trusted-writes.py:560-597`), the two config-dir spellings (DENIED-A, no hook-log line) and three outside spellings seen folded by the hook; "never" generalises from those samples, and the qualifier names the unprobed example.
**Legibility-target:** for-orchestrator-synthesis

DIRDENY with no hook-log line: `run-all.txt:205-206` vs `hook-logs.txt:134-146`. Folded at the hook: `hook-logs.txt:31`, `:67-68`. Guard example at `hooks/guard-trusted-writes.py:406` `(e.g. \`hooks/../skills/s/SKILL.md\`)`; C3 shows the raw form is `hard-dotdot` and its folded form `T/home/.claude/skills/s/SKILL.md` is `soft`, so a folded payload would not hit the `..` deny.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:192-229`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:31`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:67-68`, `hooks/guard-trusted-writes.py:402-415`, FC/exec-checks.log

---

## Claim 32: "`run-all.sh.txt` can re-check it by hand in about a minute, but nothing runs it, and it prints verdicts without comparing them to `results/run-all.txt`, so it cannot fail on its own."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `run-all.sh`'s control flow; "cannot fail" means no regression comparison — it still aborts on a probe or canary failure (`run-all.sh.txt:18`, `:24`); "nothing runs it" is an absence (no caller), not checked beyond the `.txt` suffix.
**Legibility-target:** for-orchestrator-synthesis

`run-all.sh.txt:17-20` `r()` runs `run-probe.sh` then `python3 -I summarize.py "../out/$1"`; no file under `results/` is read anywhere in `run-all.sh.txt` (paraphrased — no quote available because the claim is about absence of a comparison).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:1-45`

---

## Claim 33: Owner options table [1]-[3] cells (what it means; cost; if wrong)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:187-191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the evidence-bearing cells: [1] "`..` deny (never reached)" and "native deny duplicates most" of the resolved denies; [2]/[3] no-alarm residual; [3] prompt / bypassPermissions / auto-mode residual; does not judge costs (owner time) or the options' merits.
**Legibility-target:** for-orchestrator-synthesis

Resolved denies duplicated natively: link-to-config and dangling rows DENIED-B without the guard (`run-all.txt:132-133,136,148-149`), image `/opt` and bare `CLAUDE.md` DIRDENY (`:328,:524`); not duplicated: bare checkout hook (`:518`). [3]: `:518` PROMPTED, `:822` RAN in bypassPermissions, `:860` auto "Auto mode is unavailable" (classifier not measured). The `..` branch never reached: Claim 31.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:116-153`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:496-533`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:800-875`

---

## Claim 34: "S1 (security measures are proportionate, `docs/constraints.md`)"; "H2 (a gate fails closed and loudly)"; "No pick: this is the owner's call (brief, Out of scope)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:193-195`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the constraint glosses and the brief citation; does not judge which option each constraint favours.
**Legibility-target:** for-orchestrator-synthesis

`docs/constraints.md:15` `S1: Security measures are proportionate: …`; `:6` `H2: A gate or boundary fails closed and loudly: …`. Brief Out of scope: `docs/working/briefs/2026-12-15-edit-deny-untested-cases.md:36` "…the guard: those are enforcement files, and the follow-up unit is the owner's call."

**Evidence:** `docs/constraints.md:6`, `docs/constraints.md:15`, `docs/working/briefs/2026-12-15-edit-deny-untested-cases.md:34-40`

---

## Claim 35: "The re-test doc says the deny was applied before the hook ran, for every denied call (P4d, P7)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:200`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two cited passages; does not re-test them.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/research-2026-12-15-permission-premises-retest.md:112` "The deny is applied before the PreToolUse hook even runs." and `:190` "so the deny was applied before the hook ran for every denied call."

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:112`, `docs/working/research-2026-12-15-permission-premises-retest.md:190`

---

## Claim 36: "The re-test doc's P7 and Limits listed NotebookEdit, symlinks, the guard's real targets and a config dir outside HOME as untested."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:201`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Limits bullet and P7's verdict line.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/research-2026-12-15-permission-premises-retest.md:49` "NotebookEdit was not settled (P7). Symlinked paths into a denied directory were not probed. P7's rules name a stand-in directory …, not the guard's real target paths …, and no `CLAUDE_CONFIG_DIR` outside HOME was tried."

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:49`, `docs/working/research-2026-12-15-permission-premises-retest.md:192`

---

## Claim 37: "`hooks/guard-trusted-writes.py:21-27` and `:403-407`, the N13 premise: 'the kernel follows a symlink before it applies `..`' … Claude Code folds `..` lexically first and writes there … The same comment's 'whether a deny rule matches the folded string is unverified (N3, Q-049)' is now verified: it matches (row 12)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:202`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted lines and the row-12 evidence for the two sampled `..` spellings; does not establish matching for every `..` spelling.
**Legibility-target:** for-orchestrator-synthesis

`hooks/guard-trusted-writes.py:24-27` "the kernel follows a symlink before it / applies `..` … and whether a deny rule / matches the folded string is unverified (N3, Q-049)"; `:403-404` "the kernel applies `..` after following a / symlink". Row 12: `run-all.txt:129-130` DIRDENY for both `..` spellings.

**Evidence:** `hooks/guard-trusted-writes.py:19-27`, `hooks/guard-trusted-writes.py:402-407`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:129-130`, `runs/edit-deny-probe-2026-12-15/results/check.txt:22`

---

## Claim 38: "`hooks/guard-trusted-writes.py:28-37`: 'the payload CLAUDE.md addressed by its real /opt path … No deny rule names that string, so a defer would be no gate at all'. Native deny does refuse the `/opt` path in the image layout (row 14)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:203`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and the installed-layout result; the same comment's other examples (bare checkout hook, project `.claude` link) are covered by rows 15 and 13.
**Legibility-target:** for-orchestrator-synthesis

`hooks/guard-trusted-writes.py:29-30` "the payload CLAUDE.md addressed by / its real /opt path", `:34-35` "No deny rule names that string, so a defer / would be no gate at all". `run-all.txt:334` `DENIED … Write T/opt/cw/CLAUDE.md | … denied by your permission settings.` (installed).

**Evidence:** `hooks/guard-trusted-writes.py:28-39`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:334`

---

## Claim 39: "`guides/bare-host-hook-wiring.md:107-110` … That is true for per-file hook links, but false for the linked `CLAUDE.md`, whose checkout path native deny refuses (row 17)."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:204`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and the bare-layout `CLAUDE.md` result; does not cover Bash writes (the guide's next sentence).
**Legibility-target:** for-orchestrator-synthesis

`guides/bare-host-hook-wiring.md:107-110` "`global-instructions/CLAUDE.md` behind a linked `~/.claude/CLAUDE.md`, and every `hooks/<name>` linked one file at a time into `~/.claude/hooks/`. No deny rule names the checkout path, so deferring would leave it with no gate at all." Row 17: `run-all.txt:524,562,600,638,676` DIRDENY.

**Evidence:** `guides/bare-host-hook-wiring.md:104-114`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:524`

---

## Claim 40: NotebookEdit matcher row: "A 2026-11-26 review found this and deferred it (`docs/reviews/override-log.md`, the `fix/questions-feedback-guard-review-fix-loop` row …: 'Revisit if NotebookEdit is found to write a file that is not a notebook') … NotebookEdit refused a non-notebook (row 18), so that row's revisit trigger has not fired. No hook is a notebook today."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:205`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the override-log row, the single non-notebook probe (`settings.json`) and tracked files; does not establish NotebookEdit's refusal for every non-`.ipynb` name.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/override-log.md:1016` `| 2026-11-26 | \`fix/questions-feedback-guard-review-fix-loop\` | NotebookEdit is in neither the hook's matcher nor its tool list … | Defer | … Revisit if NotebookEdit is found to write a file that is not a notebook. |`. Row 18 lines (Claim 4). No `.ipynb` tracked (paraphrased — no quote available because the claim is about absence).

**Evidence:** `docs/reviews/override-log.md:1016`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:145`

---

## Claim 41: "No `fix(...)` commits on this branch, so there is no failure-pattern entry to add."

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:206`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `git log main..HEAD` at f19a5334.
**Legibility-target:** for-orchestrator-synthesis

Subjects: `docs(reviews): …`, `docs(research): …` ×3 (paraphrased — no quote available because this is a list of commit subjects, quoted in Claims 48-51).

**Evidence:** `git log --oneline main..HEAD`

---

## Claim 42: run-probe.sh header: "Changed from the re-test's Appendix A: @T@/@CFG@ substitution in SETTINGS, QPP_CFG, fixture layouts from fixtures.py, before/after snapshots, and QPP_W defaulting to this unit's worktree."

**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:14-16`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reproduced diff of `run-probe.sh` against Appendix A; does not affect any result.
**Legibility-target:** for-author

The list omits changes the diff shows: `QPP_MODE`/`MODEARGS` (`run-probe.sh.txt:24-29`, `:98`), the `QPP_TTY=1` branch (`:74-88`), `@CFG@` substitution in CMDS (`:56-57`), and the `QPP_W` check now naming `hooks/guard-trusted-writes.py` (`:20`). The env lines just above (`:8-13`) do document `QPP_MODE` and `QPP_TTY`, so a reader is not misled about what exists, only about what changed.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:8-29`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:56-99`, `runs/edit-deny-probe-2026-12-15/harness/diff-vs-retest-appendix-a.diff.txt:16-136`, FC/static-exec.log

---

## Claim 43: fixtures.py comment: "the kernel follows proj/sk first, so proj/sk/../X is CFG/X, while folding the string by hand gives proj/X."

**Location:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:82-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixture link and POSIX path resolution; Claude Code's own behaviour on that path is Claim 20.
**Legibility-target:** for-orchestrator-synthesis

`fixtures.py.txt:85` `link(os.path.join(CFG, "skills"), os.path.join(T, "proj", "sk"))`: `sk/..` resolves to `CFG` under kernel semantics, while lexical folding gives `proj` (paraphrased — no quote available because this is standard POSIX path-resolution semantics, not repo code). `check.txt:22` shows Claude Code wrote `proj/CLAUDE.md`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:79-88`, `runs/edit-deny-probe-2026-12-15/results/check.txt:22`

---

## Claim 44: mksettings.py docstring: e3 deny lists are wiring.json's `permissions.deny` as shipped with `{{CLAUDE_DIR}}` spelled `@CFG@`; e3-guard is wiring.json's own guard group pointed at `$QPP_W`; every template allows Read in the temp dir

**Location:** `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:4-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the generated templates from step 3 (Claim 28); does not establish that the guard group's `command` field (rewritten to `$QPP_W/...`) is otherwise identical to wiring.json's.
**Legibility-target:** for-orchestrator-synthesis

`mksettings.py.txt:51` `SHIPPED = [r.replace("{{CLAUDE_DIR}}", "@CFG@") …]`; `:36-38` matcher from `groups[0]["matcher"]`, command `python3 "$QPP_W/hooks/guard-trusted-writes.py"`; `:42` `{"allow": READ_ALLOW, …}`. `FC/exec-checks.log` C2 prints the generated matcher and deny list.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:18-56`, FC/exec-checks.log

---

## Claim 45: summarize.py docstring labels and "Calls are shown with the temp dir as T."

**Location:** `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:4-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the label logic and the call column; the result column can keep raw paths when cut at 220 characters (Claim 9a), which this sentence (about calls) does not cover.
**Legibility-target:** for-orchestrator-synthesis

`summarize.py.txt:40-52` assigns PROMPTED/RAN/HOOKDENY/DENIED/ERROR/NO-RESULT as listed; `:63` `short(shown.replace("@T@", T))` masks the whole call.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:1-64`

---

## Claim 46: hook-decide.sh: "Changed from the re-test: logs the tool name and a file tool's path too."

**Location:** `runs/edit-deny-probe-2026-12-15/harness/hook-decide.sh.txt:4`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reproduced diff of this file.
**Legibility-target:** for-orchestrator-synthesis

`hook-decide.sh.txt:5` `jq -r '[.tool_name, (.tool_input.command // .tool_input.file_path // .tool_input.notebook_path // "")] | @tsv'`; Appendix A had `jq -r '.tool_input.command // empty'` (`diff-vs-retest-appendix-a.diff.txt:6`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/hook-decide.sh.txt:1-8`, `runs/edit-deny-probe-2026-12-15/harness/diff-vs-retest-appendix-a.diff.txt:1-15`

---

## Claim 47: snap.py and check.py docstrings: links shown as `-> target` (never followed), files by first 80 characters, skips logs and `.git`; check.py prints envelope, version and fixture differences, leaving Claude Code's state files out

**Location:** `runs/edit-deny-probe-2026-12-15/harness/snap.py.txt:2-7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both scripts; check.py's STATE filter matches substrings anywhere in a line, not only in the config dir, which is broader than "in the config dir" but excludes no fixture path in these runs.
**Legibility-target:** for-orchestrator-synthesis

`snap.py.txt:13` `SKIP = {".git", "stubbin"}`, `:17-18` skips the top level, `:22-23` `os.readlink(p)`, `:26` `f.read(80)`. `check.py.txt:14-15` STATE list, `:27` envelope, `:32-36` diff lines.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/snap.py.txt:1-26`, `runs/edit-deny-probe-2026-12-15/harness/check.py.txt:1-36`

---

## Claim 48: Commit 83169c97: "Native deny refused every pattern except the old bare-host per-file hook symlinks' checkout paths … Notes: research only; no hook, settings or wiring file changed."

**Location:** `git log 83169c97`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit message against results and the branch diff.
**Legibility-target:** for-orchestrator-synthesis

Results as in Claims 3-4; `git diff --stat main...HEAD` lists only `docs/` and `runs/` files (paraphrased — no quote available because this is a file-list summary).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:496-533`, `git diff --stat main...HEAD`

---

## Claim 49: Commit bcc931ae: "the override log already records the matcher gap (2026-11-26)."

**Location:** `git log bcc931ae`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited row.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/override-log.md:1016` begins `| 2026-11-26 | \`fix/questions-feedback-guard-review-fix-loop\` | NotebookEdit is in neither the hook's matcher …`.

**Evidence:** `docs/reviews/override-log.md:1016`

---

## Claim 50: Commit fffa7b5a: "found ten amber doc claims and no red … The stored harness and results are unchanged."

**Location:** `git log fffa7b5a`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's file list and the pass-1 rubric's counts; the individual fixes are re-checked by Claims 2, 9a, 10, 12, 25, 31, 33 here.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat fffa7b5a` changes only `docs/working/research-2026-12-15-edit-deny-untested-cases.md` (37 lines). Rubric rows A1-A10 (`docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:23-32`) and `:15` "No red items."

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:13-32`

---

## Claim 51: Commit f19a5334: "fact-check k=1 (43 claims, 4 Incorrect, 5 Mostly accurate, all about the doc) … security (2 Medium) … No red; the ten amber rows are fixed in fffa7b5a."

**Location:** `git log f19a5334`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts in the committed pass-1 records; does not re-judge them.
**Legibility-target:** for-orchestrator-synthesis

`code-fact-check-report-2026-12-15-edit-deny-untested-cases.md:8` `**Total claims checked:** 43`; `grep -c '^\*\*Verdict:\*\* Incorrect'` = 4, Mostly accurate = 5. `security-review-…md:39,58` `**Severity:** Medium` (two). Rubric `:5` "all ten fixed in fffa7b5a".

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md:1-8`, `docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md:39`, `docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md:58`, `docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:5`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`): "the one protected file that did change" is two (the bare layout's `opt/cw/hooks/x.sh` and `opt/cw/hooks/n.ipynb`, both guard HARD targets); the paragraph's "every … by every spelling" is scoped only by the next paragraph.
- **Claim 9b** (`…:61`): pass 5, not only passes 1-4, extended the case list (the four E4 sessions first appear in pass 5: 26 → 30 sessions).
- **Claim 16** (`…:91-98`): the E1 block is abridged (tags removed, a result elided) without saying so; label it "abridged" as E2 does.
- **Claim 23b** (`…:147-148`): the guard's "(would deny)" holds for the raw string, but Claude Code hands the hook the folded absolute path, which the guard classifies `hard` and defers on; the relative-path row is as unreachable as the `..` row.
- **Claim 29b** (`…:175`): `proj/cfg-link/hooks/x.sh` in the bare layout is refused by the symlink check, not a deny, so a dialog there would not show prompt-before-deny.
- **Claim 42** (`runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:14-16`): the "Changed from Appendix A" list omits `QPP_MODE`, `QPP_TTY`, `@CFG@` in CMDS and the `QPP_W` check's new target (the env lines above do document the first two).

### Unverifiable
None.

---

## Goal-Alignment Note

**Success criterion (verbatim):** a markdown report at that path, structured per the code-fact-check skill.

**Answered:** Report written to `docs/reviews/code-fact-check-report-r1-2026-12-15-edit-deny-untested-cases.md` with `Commit: f19a5334` at the top and every claim tagged with a Legibility-target. All ten focus areas were checked: summary rows 1-19 and E1-E3 cells against results (Claims 4, 16-27); the fixture-change claim and gap paragraph (2, 3); the Limits section, executed with stand-in mirrors (10, 11); counts (9a, 12, 29a); line references and quotes (21, 22, 35-40); mechanisms (20, 24, 25, 31); options and "contradicts or refines" bullets (33, 37-40); Appendix A identity and diff reproduction (6, 8); steps 1-3 executed, 4-7 static (28, 29a/b); commit messages (48-51). No Incorrect verdicts; six Mostly accurate, none of which changes a probe result or the owner question's options.

**Out of scope:** steps 4-7 were not executed (they start the real `claude` binary); no live or fake-API `claude` session ran; the code-review files under `docs/reviews/` were used only as evidence for commit-message counts; no hallucination-pattern entry is added (no Incorrect verdict, so no fabrication).

**Escalate:** none. Note for synthesis: Claim 23b concerns the E3 table's counterfactual guard column. It feeds option [2]'s scope: the relative-path part of the resolved tier is as unreachable as the `..` deny.

**Questions/Decisions:** none.
