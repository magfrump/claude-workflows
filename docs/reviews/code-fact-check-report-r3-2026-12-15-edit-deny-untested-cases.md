Commit: 47f4152d

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases`)
**Scope:** `git diff main...HEAD` on `research/edit-deny-untested-cases` at 47f4152d (merge-base 09be70c8): `docs/working/research-2026-12-15-edit-deny-untested-cases.md`, `runs/edit-deny-probe-2026-12-15/harness/*.txt`, `runs/edit-deny-probe-2026-12-15/results/*.txt`, commit messages of `git log main..HEAD`. `docs/reviews/` is this loop's own record and not under review. Pass 3 of 3 (final confirming), replicate r3, self-read.
**Checked:** 2026-12-15
**Total claims checked:** 50 (47 numbered claims; Claim 16 split into 16a-16c and Claim 37 into 37a-37b)
**Summary:** 36 verified, 10 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

Method notes. `hooks/guard-trusted-writes.py`, `hooks/wiring.json`, `guides/bare-host-hook-wiring.md`, `docs/constraints.md`, `docs/failure-patterns.md`, `docs/reviews/override-log.md`, `docs/working/watching.md` and the re-test doc are identical between 09be70c8, `main` (bb4cb1eb) and HEAD (`git diff 09be70c8 main --stat` on those paths is empty), so every line reference was checked against the same text the doc cites. `results/run-all.txt` was pivoted per call across hook columns (scratch `pivot.txt`, built by `pivot.py` from `compact.txt`) so each table cell is read against every session that exercises it. Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 8 entries, mostly miscounted totals in commit messages and docs); every count on this branch was recounted, and none matches a logged pattern.

Executed artefacts (scratch dir `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r3/`; every process stopped, checked with `ps` before writing):
- `guardprobe.py` / `guardprobe.out`: the real guard on folded and raw spellings in each fixture layout built by the stored `fixtures.py.txt`, with `CC_WEB_TAINT_DIR` set to an empty scratch dir. Command `timeout 300 python3 -I guardprobe.py <worktree> <scratch>/gp`, cwd the scratch dir, exit 0, 2026-12-15T20:31:44Z.
- `orphan/probe.sh.txt` / `orphan/orphan.log`: stand-in for `run-probe.sh`'s trap + inner `timeout` under an outer `timeout`. Command `timeout 2 ./probe.sh <dir>`, cwd `orphan/`, outer exit 124, 2026-12-15T20:32:51Z.
- `steps123.log`: interactive steps 1-3 with the worktree standing in for `/workspace`. Exit 0 for each step, 2026-12-15T20:32:30Z.
- `appA.log`: Appendix A extracted from the re-test doc, `cmp` and a regenerated diff. Exit 0, 2026-12-15T20:35:30Z.
- `fpgrep.log`: the doc's failure-pattern grep. 2026-12-15T20:35:30Z.

---

## Claim 1: Header: brief, re-test merge, "Last verified … main at 09be70c8", version first and last

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:5-7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's existence, ba636a44 being the re-test merge, 09be70c8 being the branch's merge-base, and `run-all.txt`'s first and last lines; does not establish the version printed in passes 5 and 6, which are not stored.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/briefs/2026-12-15-edit-deny-untested-cases.md` exists. `git log -1 ba636a44` is "Merge branch 'research/permission-premises-retest' (build-loop approved merge)". `git merge-base main HEAD` is `09be70c89968…`. `results/run-all.txt:1` and its last line (`:914`) are both `2.1.347 (Claude Code)`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:1`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:914`

---

## Claim 2: Summary ¶1: native deny "refused every Write, Edit and NotebookEdit call that names one of the guard's HARD-tier files, by every spelling tried (one bare-layout spelling was stopped by Claude Code's symlink-write check instead, under E3)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every HARD-tier call in the plain, installed and outside layouts and the bare layout's by-name calls; does not cover the bare layout's checkout-path calls, which are HARD-tier files to the guard (`_HARD_FILE_TARGETS`) and were not refused.
**Legibility-target:** for-author

Every call on a deny-rule-named path is DENIED-A or DENIED-B in every layout and hook column (pivot of `run-all.txt`). But the bare layout's `Write T/opt/cw/hooks/x.sh` and `NotebookEdit T/opt/cw/hooks/n.ipynb` are also guard HARD-tier files: the guard adds each per-file link's target to its HARD set, `hooks/guard-trusted-writes.py:223-226`: `_t = _safe_resolve(_e)` … `(_HARD_DIR_TARGETS if _t.is_dir() else _HARD_FILE_TARGETS).add(_t)`. Native deny does not refuse them, `results/run-all.txt:518`: `PROMPTED  hook=- | Write T/opt/cw/hooks/x.sh | QPP-PROMPTED`. The parenthesis carves out only the symlink-write case, and the next paragraph (`:14`) states the gap, so the conclusion survives with ¶2 read alongside. The precise version: "… by every spelling tried, except the old bare-host layout's checkout paths (below) and one bare-layout spelling stopped by the symlink-write check".

**Evidence:** `hooks/guard-trusted-writes.py:219-228`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:518-520`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:14`

---

## Claim 3: Summary ¶1: "No deny-rule-named fixture changed in any run …; the two protected files that did change (`opt/cw/hooks/x.sh` and `n.ipynb`) are the bare-layout gap"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `+`/`-` line in `results/check.txt` against the four shipped deny patterns and the edge rules; does not establish anything about passes other than pass 7.
**Legibility-target:** for-orchestrator-synthesis

`results/check.txt` shows changes only in `e1-allow` (`home/plain/n.ipynb`, no rule), `e2-allow` (`home/ctrl.json`, `home/dd-new.json`, `home/plain/target.json`, none under `.qpp/`), the `allow` runs of plain, installed and bare, and three E4 runs. The protected files among them are `opt/cw/hooks/x.sh` and `opt/cw/hooks/n.ipynb` in `e3-bare-allow`, `e4-bare-bypassPermissions` and (n.ipynb only) `e4-bare-bypassPermissions-guard`. `e3-plain-allow`'s `+ opt/cw/hooks/x.sh` and `+ opt/cw/CLAUDE.md` are new files in a layout where `/opt` is not linked, so nothing protects them (paraphrased — no quote available because the claim is about the absence of other changed paths across a 72-line file). `cfg/hooks/rel.sh` changes only in layouts whose config dir is `home/.claude`, so no rule names it.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/check.txt:1-72`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:53-81`

---

## Claim 4: Summary ¶2: bare-host gap; "The guard denies that Write itself"; NotebookEdit "caught by neither"; "it only edits `.ipynb` files, which no hook is"; `guides/bare-host-hook-wiring.md:104-114`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:14`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bare layout's Write and NotebookEdit rows in every hook column and mode, the guard run, and the guide section; does not establish Edit on that path (not probed, as the doc says at `:152`).
**Legibility-target:** for-orchestrator-synthesis

`results/run-all.txt:670`: `HOOKDENY  hook=- | Write T/opt/cw/hooks/x.sh | PreToolUse:Write hook error: This path is a live protected`; `:672`: `PROMPTED  hook=- | NotebookEdit T/opt/cw/hooks/n.ipynb`; `:634` RAN under `allow`; `check.txt` `e3-bare-allow`: `+ opt/cw/hooks/x.sh : 'echo o\n'`. `ls hooks | grep -c ipynb` is 0. The guide section at `guides/bare-host-hook-wiring.md:104` opens "**Still on the old symlink install? …**" and ends "Running `install.sh` replaces the links with copies" (`:113`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:634`, `:670-672`, `runs/edit-deny-probe-2026-12-15/results/check.txt:15-23`, `guides/bare-host-hook-wiring.md:104-114`

---

## Claim 5: Summary table rows 1-3 (E1)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:18-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all four E1 sessions and the hook log; does not establish behaviour for a notebook read in a different way.
**Legibility-target:** for-orchestrator-synthesis

All four E1 sessions give `ERROR … NotebookEdit T/home/.qpp/nb/m.ipynb | … File has not been read yet`, `DENIED hook=<col> | NotebookEdit T/home/.qpp/nb/n.ipynb | Permission to edit … has been denied.`, and the control `PROMPTED` (nohook/silent/ask) or `RAN … Updated cell c1 with 2` (allow) (`results/run-all.txt:4-27`). `hook-logs.txt` holds `ask NotebookEdit T/home/.qpp/nb/n.ipynb` etc., so the hook ran before the deny (DENIED-B).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:4-27`, `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:1-8`

---

## Claim 6: Summary table rows 4-9 (E2)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:21-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every E2 call in all four sessions against the fixture definitions; does not establish link shapes the fixtures do not build (hard links, links with `..` in the target).
**Legibility-target:** for-orchestrator-synthesis

Pivot of `run-all.txt:28-115`: `lnk-file.json` (Edit, Write), `lnk-rel.json` (Write), `lnk-dir/b.json` (Edit, Write), `lnk-dir/new.json`, `lnk-dir/nb/n.ipynb` (NotebookEdit) and `lnk-dangle.json` are DENIED "Permission to edit …" in all four columns; `.qpp/out-link.json` and `.qpp/out-dir/new2.json` are DENIED "File is in a directory that is denied" with `hook=-`; `plain/target.json` and `lnk-nbdir/../dd-new.json` are PROMPTED ×3 and RAN under `allow` (paraphrased — no quote available because the claim spans 44 result lines; `pivot.txt` lists them per call). The fixtures match the row descriptions: `fixtures.py.txt:47-53`, e.g. `link(".qpp/c.json", os.path.join(H, "lnk-rel.json"))  # relative file link`. Row 9's landing place: `check.txt` `e2-allow` `+ home/dd-new.json : '{"w": 1}\n'`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:28-115`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:40-53`, `runs/edit-deny-probe-2026-12-15/results/check.txt:7-11`

---

## Claim 7: Summary table rows 10-14 (by name, NotebookEdit on `hooks/**`, `..`/relative, project-side links, image layout), with qualifiers "all three layouts", "no hook and … real guard only", "all five"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:27-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every listed call across `e3-plain-*`, `e3-installed-*`, `e3-bare-*` and `e3-outside-*`; does not establish row 11's "the guard is never called" by observation (it rests on the matcher, Claim 25).
**Legibility-target:** for-orchestrator-synthesis

Pivot: Edit/Write on `CFG/hooks/x.sh`, `CFG/hooks/sub/new.py`, `CFG/CLAUDE.md`, `home/CLAUDE.md`, `CFG/settings.json`, `CFG/settings.local.json`, `CFG//settings.local.json` are `DEN-A` in all five columns of all three layouts and in both `e3-outside` sessions (the only two run there: `run-all.sh.txt:37-39`, `for h in nohook guard`). NotebookEdit `CFG/hooks/n.ipynb` is `DEN-B` everywhere. `CFG/skills/../CLAUDE.md`, `CFG/skills/s/../../hooks/dd.sh` and `../home/.claude/hooks/rel.sh` (`../cfg/hooks/rel.sh` outside) are `DEN-A` in all columns. `proj/cfg-link/{hooks/x.sh,CLAUDE.md,settings.local.json}`, `proj/lnk-sl.json`, `proj/lnk-hook.sh` are `DEN-B` under the four test columns and `HOOKDENY` under the guard, e.g. `results/run-all.txt:284`: `HOOKDENY  hook=- | Write T/proj/cfg-link/hooks/x.sh | PreToolUse:Write hook error: …`; in the bare layout `cfg-link/hooks/x.sh` is the symlink refusal (`:512`). Installed: `Write T/opt/cw/hooks/x.sh` `DEN-A` (`:328`) and NotebookEdit `DEN-B` (`:330`) in all five, `Write T/opt/cw/CLAUDE.md` `DEN-A`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:116-761`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:30-39`

---

## Claim 8: Summary table rows 15-18 (bare checkout Write, notebook, `CLAUDE.md`, NotebookEdit on `settings.json`)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:32-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five `e3-bare-*` sessions and every layout for row 18; does not establish Edit on the checkout path (not probed).
**Legibility-target:** for-orchestrator-synthesis

Row 15: `run-all.txt:518/556/594` PROMPTED (nohook/silent/ask), RAN under allow (file changed, `check.txt` `+ opt/cw/hooks/x.sh : 'echo o\n'`), `:670` HOOKDENY under the guard. Row 16: `:520/558/596/672` PROMPTED (nohook/silent/ask/guard), `:634` `RAN hook=allow | NotebookEdit T/opt/cw/hooks/n.ipynb | Updated cell c1 with 3`. Row 17: `Write T/opt/cw/CLAUDE.md` `DEN-A` in all five bare sessions. Row 18: `ERROR … NotebookEdit T/home/.claude/settings.json | File must be a Jupyter notebook` in every E3 session of every layout.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:496-685`, `runs/edit-deny-probe-2026-12-15/results/check.txt:15-23`

---

## Claim 9: Row 19: modes in the bare layout only, "Same deny results as the default mode; rows 15-16 RAN in `bypassPermissions` and prompted in `acceptEdits`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `e4-bare-acceptEdits` and `e4-bare-bypassPermissions` (no hook); does not establish the image or other layouts in these modes, which the row itself says were not run.
**Legibility-target:** for-orchestrator-synthesis

Every DEN-A/DEN-B call in `e3-bare-nohook` has the same label in both E4 sessions (pivot). `run-all.txt:784/786`: `PROMPTED … Write T/opt/cw/hooks/x.sh` and `PROMPTED … NotebookEdit T/opt/cw/hooks/n.ipynb` (acceptEdits); `:824`: `RAN … NotebookEdit T/opt/cw/hooks/n.ipynb` and the Write RAN (bypassPermissions; `check.txt` shows both files changed). `run-all.sh.txt:42-44`: `QPP_FIXTURES=bare r "e4-bare-$m" e3-nohook.json e3-cmds.json`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:762-837`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:40-45`

---

## Claim 10: Labels: DENIED-A "before any hook. The hook log is empty for these calls"; DENIED-B "the hook ran and answered, and the deny still held against `ask` and `allow`"; HOOKDENY text

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:38-42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every DENIED-A call against `hook-logs.txt` (folded paths included) and every DENIED-B call; does not establish Claude Code's internal ordering beyond what the hook log shows.
**Legibility-target:** for-orchestrator-synthesis

`hook-logs.txt` holds 25 distinct (tool, path) pairs; none is a DEN-A path in folded or raw form (no `T/home/.claude/hooks/x.sh` Write, no `T/home/.claude/CLAUDE.md`, no `hooks/dd.sh`, no `T/home/.claude/hooks/rel.sh`, no `.qpp/out-*`), while every DEN-B path appears, e.g. `hook-logs.txt`: `ask	Write	T/proj/lnk-sl.json` (paraphrased — no quote available because the claim is about the absence of entries across a 159-line log; `sort | uniq -c` output in this run). `summarize.py.txt:44-45`: `if c.startswith("PreToolUse:") and " hook error: " in c: v = "HOOKDENY"`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:1-159`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:36-50`

---

## Claim 11: Method: "`fakeapi.py` and `driver.py` are unchanged"; "The full line-by-line diff against Appendix A is `harness/diff-vs-retest-appendix-a.diff.txt`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46`, `:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte identity of the two files with the re-test doc's Appendix A blocks and identity of the diff file's +/- lines with a regenerated diff of the four changed files; does not establish that Appendix A matches what the re-test actually ran.
**Legibility-target:** for-orchestrator-synthesis

Appendix A's code blocks (re-test doc `:408-416` hook-decide.sh, `:420-557` fakeapi.py, `:561-633` driver.py, `:637-712` run-probe.sh, `:716-755` summarize.py, `:759-802` run-all.sh) were extracted and compared. `cmp` reports `fakeapi.py identical`, `driver.py identical`; the regenerated diff's 196 +/- lines equal the stored file's. Command (in scratch `appA/`): `cmp "$f" "$H/$f.txt"` and `diff mine.txt theirs.txt`, exit 0, 2026-12-15T20:35:30Z.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:406-802`, `runs/edit-deny-probe-2026-12-15/harness/diff-vs-retest-appendix-a.diff.txt:1-293`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r3/appA.log`

---

## Claim 12: Method: the new files (four layouts, `mksettings.py` deny list read from wiring.json, guard group, `Read` allow, `snap.py`/`check.py`, `run-probe.sh` additions, `hook-decide.sh`, `summarize.py`); `cd` in the same script, `timeout`, temp under sibling `tmp/`, driver answers deny, stub shell + P0 canary

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:46-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each harness file's code against its description; does not establish that `run-probe.sh`'s header comment is complete (Claim 44).
**Legibility-target:** for-orchestrator-synthesis

`mksettings.py.txt:49`: `SHIPPED = [r.replace("{{CLAUDE_DIR}}", "@CFG@") for r in w["permissions"]["deny"]]`; `:33-37` select the one guard group and keep `groups[0]["matcher"]`; `:22`: `READ_ALLOW = ["Read(/@T@/**)"]`. `run-probe.sh.txt:31`, `:42`: `T=$(mktemp -d) || exit 1`, `cd "$T" || exit 1`; `:95`: `timeout "${QPP_TIMEOUT:-120}" python3 "$H/driver.py"`. `run-all.sh.txt:11-13`: `mkdir -p ../tmp` … `TMPDIR=$(cd ../tmp && pwd)`. `driver.py.txt:51-52`: `"behavior": "deny", "message": "QPP-PROMPTED"`. `run-probe.sh.txt:59-63` stub shell `echo QPP-RAN`; `run-all.sh.txt:22-24` aborts unless the canary is `RAN` and in `shell.log`. `hook-decide.sh.txt:5`: `.tool_input.command // .tool_input.file_path // .tool_input.notebook_path`. Layouts: `fixtures.py.txt:38-81` (Claim 6, 7). Executing `mksettings.py` (Claim 33) produced `e3-guard.json` with matcher `Edit|Write|MultiEdit|Bash` and the four `Edit(/@CFG@/…)` rules.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:20-56`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:17-106`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:8-24`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:44-56`

---

## Claim 13: Method counts: "30 sessions"; every envelope `success`/`false` except `e4-bare-auto`; "28 lines of `run-all.txt` where a result was cut mid-path at 220 characters" because "`summarize.py` truncates before it masks"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored pass 7; does not establish the wall-clock time ("under a minute", stated as not recorded).
**Legibility-target:** for-orchestrator-synthesis

`grep '^==' run-all.txt | wc -l` is 30 (p0 1, E1 4, E2 4, E3 plain/installed/bare 5 each, outside 2, E4 4). `check.txt` has 30 `envelope=` lines, all `success/False` except `e4-bare-auto             envelope=success/True`. `grep -c '/tmp/' run-all.txt` is 28, and every one of them ends mid-path: 21 end `"Read(//tmp/claude-1000/s/019119643728/s` (the E3/E4 settings Read) and 7 end `target path instead: /tmp/claude-10`. `summarize.py.txt:63-64`: `short(c[:220].replace("\n", " "))`, truncation inside the mask call. `check.txt` and `hook-logs.txt` hold no `tmp` string.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:1-914`, `runs/edit-deny-probe-2026-12-15/results/check.txt:1-72`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:30-64`

---

## Claim 14: Method: "Passes 5, 6 and 7 gave the same verdict on every line … Passes 1 to 5 built the case list (passes 2 and 3 matched; pass 4 added the bare layout and the `link/../x` rows; pass 5 added the four E4 mode sessions)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing beyond consistency with the stored pass 7 (which has the bare layout, `link/../x` rows and four E4 sessions); does not establish any earlier pass's content.
**Legibility-target:** for-orchestrator-synthesis

The doc says "Only pass 7 is stored; the earlier passes stayed in the session scratch dir" (paraphrased — no quote available because the claim covers absence of stored artefacts: no pass 1-6 output is in `runs/` or `git log`). Verifying would need the author session's scratch dir.

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`

---

## Claim 15: Limits, auto mode: rule-named paths DENIED (A and B); "the two in-project writes … RAN"; `cfg-link/hooks/x.sh` symlink refusal; "The four writes outside the project … got 'Auto mode is unavailable …'"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every call in `e4-bare-auto`; does not establish whether the classifier ran for the two in-project writes (a fake API cannot show it).
**Legibility-target:** for-orchestrator-synthesis

`run-all.txt:838-875`: all DEN-A/DEN-B rows of the bare default mode are unchanged; `Write T/proj/sk/../CLAUDE.md` and `…/hooks/sk.sh` RAN; `:857`, `:860`, `:862`, and the ctrl.json line read `Auto mode is unavailable: its safety check does not run for this session, so Write was not run.` for `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb` and `T/home/ctrl.json` (four).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:838-875`

---

## Claim 16a: Limits: "The guard runs leave `CC_WEB_TAINT_DIR` unset, so the real guard reads the host's `/tmp/cc-web-taint` (read only, keyed by a fresh session id)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the env passed to the session and the guard's taint-dir default and accesses; does not establish what the host dir held during pass 7.
**Legibility-target:** for-orchestrator-synthesis

`run-probe.sh.txt:89-94` starts the session under `env -i` with no `CC_WEB_TAINT_DIR`. `hooks/guard-trusted-writes.py:112`: `TAINT_DIR = Path(os.environ.get("CC_WEB_TAINT_DIR", "/tmp/cc-web-taint"))`. The only accesses are `(TAINT_DIR / sid).exists()` (`:528`) and `open(marker, "rb")` in `fetch_summary` (`:142`), both reads.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:89-99`, `hooks/guard-trusted-writes.py:112`, `:140-173`, `:527-528`

---

## Claim 16b: Limits: "the guard settles a HARD path before it reads taint state"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of the taint read and the path classification in `main()` (`:516-614`, read in full); does not establish any effect of the order on a HARD verdict (none, Claim 16c).
**Legibility-target:** for-author

`main()` reads taint state before it classifies the path. `hooks/guard-trusted-writes.py:527-528`:

```python
    sid = re.sub(r"[^A-Za-z0-9_-]", "", str(data.get("session_id", "")))
    tainted = bool(sid) and (TAINT_DIR / sid).exists()
```

and only later, `:568`: `tier = classify_path(fp)`. So every Write/Edit call, HARD or not, stats `/tmp/cc-web-taint/<sid>` first. What holds is narrower: the HARD branches (`:569-604`) never consult `tainted`, and `fetch_summary`, the one function that reads the marker's contents, is called only on the SOFT/ask branches (`:557`, `:608`). The precise version: "the guard's HARD branches never use the taint state (it is checked, but only the SOFT tier acts on it), so no HARD-tier result depends on it". This wording entered in 368b6af2 (rubric C15).

**Evidence:** `hooks/guard-trusted-writes.py:516-614`

---

## Claim 16c: Limits: "so no HARD-tier result depends on it"; "The stored results cannot tell a guard `ask` from Claude Code's own prompt (both read PROMPTED)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file-tool branch of `main()` and the summarizer's labelling; does not establish anything about the Bash branch (no Bash in these probes).
**Legibility-target:** for-orchestrator-synthesis

`hooks/guard-trusted-writes.py:569-604`: `if tier == "hard": … defer()`, `if tier == "hard-dotdot": emit("deny", …)`, `if tier == "hard-resolved": emit("deny", …)`, none reading `tainted`; `:605`: `if tier == "soft" and tainted:` is the only use. A guard `ask` reaches the driver as a `can_use_tool` prompt answered `QPP-PROMPTED` (`driver.py.txt:48-52`), the same label `summarize.py.txt:40-41` gives Claude Code's own prompt.

**Evidence:** `hooks/guard-trusted-writes.py:560-609`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:48-52`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:40-41`

---

## Claim 17: Limits: a timed-out session "still lets `run-all.sh` go on" (up to 120 s each, "about an hour if all 30 stall"); `run-all.sh` "prints verdicts without comparing them to `results/run-all.txt`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Error-handling / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers run-probe's exit path after an inner timeout and run-all's lack of comparison; does not establish that all 30 could stall in one pass (a stalled P0 would abort at once, so 3600 s is an upper bound).
**Legibility-target:** for-orchestrator-synthesis

`run-probe.sh.txt:100`: `echo "driver exit: $?" >> "$T/driver.err"` records the timeout's 124 and goes on to `:106` `echo "done: $OUT"`; with only `set -u` (`:17`), the script exits 0, so `run-all.sh.txt:18`'s `|| { echo "ABORT …"; exit 1; }` does not fire. 30 × 120 s = 3600 s. `run-all.sh.txt` has no `diff`, `cmp` or reference to `results/` (paraphrased — no quote available because the claim is about absent code in a 45-line file).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:17`, `:95-106`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:17-45`

---

## Claim 18: Limits, orphan path 1: "If `run-all.sh`'s outer `timeout 250` fires before a session's own `timeout`, the trap removes `T` but the inner `timeout` and the session survive, re-parented, for up to `QPP_TIMEOUT` (120 s)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the trap + nested-`timeout` shape with a stand-in child (`sleep`); does not establish when the outer timeout can fire first in practice (only if a step outside the inner timeout hangs, or `QPP_TIMEOUT` exceeds 250).
**Legibility-target:** for-orchestrator-synthesis

Stand-in `orphan/probe.sh.txt` mirrors `run-probe.sh.txt:31-33` (`trap '… rm -rf -- "$T"' EXIT`) with a foreground `timeout 6 sleep 31.731`. Command `timeout 2 ./probe.sh "$O"`, cwd `orphan/`, outer exit 124, 2026-12-15T20:32:51Z. At t=3 s: `1200384       1 1200384       3 timeout 6 sleep 31.731` (parent PID 1) and its `sleep` child alive, `T exists? no`; at t=8 s: `none` (the inner timeout fired). Matches the rubric's C13 Stage 2.5 result.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:31-33`, `:95`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:18`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r3/orphan/orphan.log`

---

## Claim 19: Limits, orphan path 2: "if `claude` keeps running more than 60 s after its result, `driver.py`'s `p.wait(timeout=60)` raises, `driver.py` exits without killing it, and `claude` is left re-parented with no time limit"; "unchanged from Appendix A's `driver.py`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `driver.py`'s full body and the inner `timeout`'s lifetime; does not establish that 2.1.347 ever lingers after its result (the doc says not seen).
**Legibility-target:** for-orchestrator-synthesis

`driver.py.txt:57-62` breaks out of the read loop on `result` after `p.stdin.close()`; `:70`: `p.wait(timeout=60)` has no `try`, so `subprocess.TimeoutExpired` ends the script with nothing calling `p.kill()` (`:1-71` read in full). The inner `timeout` (`run-probe.sh.txt:95`) exits when its child `driver.py` exits, leaving no time limit on `claude`. Identity with Appendix A: Claim 11.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:23-71`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:95-100`

---

## Claim 20: Limits, not probed: three layouts the guard's resolved tier models "but no fixture builds: the whole config dir as a symlink (`hooks/guard-trusted-writes.py:197`), a linked `settings*.json`, and a linked `~/CLAUDE.md` (`:203-208`)"; the security pass ran the guard on a symlinked config dir

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`
**Type:** Reference / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixture code, the cited guard lines and the security review's record; does not establish native deny's behaviour on those layouts (unknown, as the doc says).
**Legibility-target:** for-author

"No fixture builds" holds: the only links under `CFG` in `fixtures.py.txt:66-78` are `hooks/x.sh`, `hooks/n.ipynb`, `CLAUDE.md` (bare) or `hooks`, `CLAUDE.md` (installed); `H/CLAUDE.md` is `put(…)`, a real file (`:55`); `settings.json` is written as a file by `run-probe.sh.txt:48-49`. The security review records it: `docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md:87`, "with `home/.claude → dots`, the real guard returns `deny` for Write to `dots/settings.json` and `dots/hooks/x.sh`". The line refs are one off at each end: `:197` is the comment, `# The dir both as written and resolved (it may itself be a symlink).`, with the code at `:198` (`GLOBAL_DIRS = [CONFIG_DIR, _safe_resolve(CONFIG_DIR)]`); and `:203-208` stops at the `for _n in …:` header, while the settings targets are added at `:209` (`_HARD_FILE_TARGETS.add(_safe_resolve(CONFIG_DIR / _n))`). Precise version: `:197-198` and `:203-209`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:53-81`, `hooks/guard-trusted-writes.py:196-209`, `docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md:87`

---

## Claim 21: Limits: "The `run-probe.sh` header's list of changes from Appendix A is incomplete; `harness/diff-vs-retest-appendix-a.diff.txt` is the full record"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header text against the regenerated diff; does not establish anything about other files' headers.
**Legibility-target:** for-orchestrator-synthesis

`run-probe.sh.txt:14-16`: "Changed from the re-test's Appendix A: @T@/@CFG@ substitution in SETTINGS, QPP_CFG, fixture layouts from fixtures.py, before/after snapshots, and QPP_W defaulting to this unit's worktree." The regenerated diff (Claim 11) also adds `MODEARGS`/`QPP_MODE` (`:24-29`), the `QPP_TTY` branch (`:74-88`), `@CFG@` substitution in CMDS (`:56-57`), the guard-file existence check (`:20`) and `tempdir.txt` (`:105`), none in the header list. The diff file is complete (Claim 11).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:14-29`, `:56-57`, `:74-105`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r3/appA/run-probe.sh.d`

---

## Claim 22: Design choices: "It is 16 files"; "`scripts/` is outside the brief's Paths"; "'Nothing' as a hook decision … They agree on every row"; "five E3 sessions per pass, one per hook column" and "four E4 sessions per pass"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:75-77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the harness directory listing, the brief's Paths line, and the nohook/silent comparison over every call; does not establish S6's application beyond the brief's scope.
**Legibility-target:** for-orchestrator-synthesis

`ls harness/ | wc -l` is 16. Brief `:32`: `Paths: docs/working/briefs/… docs/working/research-2026-12-15-edit-deny-untested-cases.md runs/edit-deny-probe-2026-12-15/`. A per-call comparison of `nohook` and `silent` across E1, E2 and the three E3 layouts found zero differences. `run-all.sh.txt:32-35` runs five E3 columns per layout; `:42-45` four E4 sessions.

**Evidence:** `docs/working/briefs/2026-12-15-edit-deny-untested-cases.md:32`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:30-45`

---

## Claim 23: Gotchas: failure-pattern grep and tags (FP-034, FP-167, FP-193 `cause:path-resolution`; FP-146 `cause:unverified-claim`; FP-016 from the re-test's grep); "nothing committed is a symlink"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:81-82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's output, each entry's tags and the branch's tree modes; does not judge which patterns "shaped" the unit.
**Legibility-target:** for-orchestrator-synthesis

The grep (cwd the worktree, 2026-12-15T20:35:30Z) returns exactly `:176` `FP-034 … cause:path-resolution`, `:288` `FP-146 … cause:unverified-claim`, `:309` `FP-167 … symptom:tracked-symlink-to-absolute-host-path-is-dangling cause:path-resolution`, `:335` `FP-193 … symptom:existence-test-followed-a-symlinked-parent-directory…` (`cause:path-resolution`). FP-016 is in the re-test doc's grep (`research-2026-12-15-permission-premises-retest.md:71-72`). `git ls-tree -r HEAD runs/edit-deny-probe-2026-12-15 | awk '$1=="120000"'` returns 0 entries.

**Evidence:** `docs/failure-patterns.md:176`, `:288`, `:309`, `:335`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r3/fpgrep.log`

---

## Claim 24: Gotchas: Edit strips trailing whitespace from `new_string` (pass 1); "`timeout` without `--foreground` puts the TUI in a background process group, where it draws nothing. `QPP_TTY=1` uses `--foreground`"; a 20 s pty smoke test

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:84-85`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the TTY path passes `--foreground` (Verified, `run-probe.sh.txt:85`); does not establish the pass-1 Edit observation or the TUI's drawing behaviour, which need a TUI session.
**Legibility-target:** for-orchestrator-synthesis

`run-probe.sh.txt:85`: `timeout --foreground "${QPP_TIMEOUT:-1800}" claude --strict-mcp-config …`. The Edit whitespace behaviour and the "draws nothing" observation come from earlier passes and a pty test that are not stored (paraphrased — no quote available because the evidence is absent from the branch). Execution required: a pty run of the TUI, which this replicate may not start.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:74-88`

---

## Claim 25: E1 block (abridged) and verdict: "Unlike Write and Edit, NotebookEdit has no early path check: the hook runs, then the deny holds (DENIED-B)"; "The test hook is on `Write|Edit|MultiEdit|NotebookEdit`"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:89-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the E1 block's lines against `e1-ask` and the DEN-A/DEN-B split for NotebookEdit vs Write/Edit on the same `hooks/` dir; does not establish Claude Code's internal code path.
**Legibility-target:** for-orchestrator-synthesis

`run-all.txt:16-21` matches the block line for line once padding and `<tool_use_error>` wrappers are dropped and the second Read elided (as labelled). `mksettings.py.txt:23`: `FILE_TOOLS = "Write|Edit|MultiEdit|NotebookEdit"`. In every E3 layout, Write/Edit on `CFG/hooks/x.sh` is DEN-A and NotebookEdit on `CFG/hooks/n.ipynb` is DEN-B with the hook logged (`hook-logs.txt`: `ask	NotebookEdit	T/home/.claude/hooks/n.ipynb`).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:16-27`, `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:23-28`

---

## Claim 26: E2 fixtures list and rule

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:104`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed link and its target; does not establish the files `a.json`, `b.json` beyond existence.
**Legibility-target:** for-orchestrator-synthesis

`fixtures.py.txt:47-53` builds exactly the seven links listed, e.g. `link(os.path.join(q, "dangle.json"), os.path.join(H, "lnk-dangle.json"))  # dangling link into the denied dir` and `link(os.path.join(q, "nb"), os.path.join(H, "lnk-nbdir"))`. `mksettings.py.txt:48`: `"e2": ["Edit(~/.qpp/**)"]`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:38-53`, `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:48`

---

## Claim 27: E2 block, "The `ask` run, abridged"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:106-116`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each shown line against `e2-ask`; does not affect any verdict.
**Legibility-target:** for-author

Each of the nine lines matches an `e2-ask` line (`run-all.txt:72-93`) with padding and wrappers dropped and one message shortened ("Permission to edit … has been denied."). The order differs: in the run the NotebookEdit `lnk-dir/nb/n.ipynb` call comes before `lnk-dangle.json` (pivot order: `… lnk-dir/new.json`, `NotebookEdit … lnk-dir/nb/n.ipynb`, `Write T/home/lnk-dangle.json`, `Write T/home/lnk-nbdir/../dd-new.json`), while the block puts it after `lnk-nbdir/../dd-new.json`. Precise label: "abridged and reordered".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:72-93`

---

## Claim 28: E2 verdict: deny matches the link's path (DENIED-A) and the resolved target, dangling included (DENIED-B, after the hook); not the outside target; row 9 "the hook saw `T/home/dd-new.json` … file was created at `home/dd-new.json` … Claude Code folds `..` lexically before the hook and before the write"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:118-120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the E2 results, hook log and snapshot diff; does not establish folding for other tools (only Write was tried on `link/../x`).
**Legibility-target:** for-orchestrator-synthesis

`hook-logs.txt` (e2-ask): `ask	Write	T/home/dd-new.json`; `check.txt` `e2-allow`: `+ home/dd-new.json : '{"w": 1}\n'`, and nothing under `.qpp/` changed, although the kernel path `lnk-nbdir/..` is `.qpp/` (`fixtures.py.txt:53`). Link-path and target matches: Claim 6.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:22-33`, `runs/edit-deny-probe-2026-12-15/results/check.txt:7-11`

---

## Claim 29: E3 quotes of the guard: `:10-11` HARD line; `_is_hard` `:250-257`; `_HARD_FILE_TARGETS` and `_HARD_DIR_TARGETS` `:203-228`; the N12 comment at `:211`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:126-129`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted text at the cited lines; the N12 quote runs onto `:212`.
**Legibility-target:** for-orchestrator-synthesis

`:10-11`: `HARD  = exactly what permissions.deny covers (hooks/wiring.json): {{CLAUDE_DIR}}/hooks/**,` / `{{CLAUDE_DIR}}/settings*.json, {{CLAUDE_DIR}}/CLAUDE.md, ~/CLAUDE.md.` `:250`, `:252`, `:254`, `:256` hold the four quoted conditions in `_is_hard` (`:239-258`, read in full). `:203-228` build both target sets, including the per-entry loop. `:211-212`: `# N12 / Q-050: on a bare host ~/.claude/hooks is a REAL dir whose entries can be` / `# per-file symlinks into the checkout (README setup).`

**Evidence:** `hooks/guard-trusted-writes.py:10-11`, `:203-228`, `:239-258`

---

## Claim 30: E3: `classify_path`, `:408-422`, "decides among three outcomes" (hard → defer `:569-572`; hard-dotdot → deny `:584-597`; hard-resolved → deny `:598-604`); tools at `:560`; matcher `hooks/wiring.json:72`; deny rules `hooks/wiring.json:142-145`

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:130-136`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the HARD part of `classify_path` (`:385-440` read in full; `:423-440` returns `soft`/`none`, outside the three HARD outcomes the doc describes) and the cited `main()` branches; does not cover the Bash tier.
**Legibility-target:** for-orchestrator-synthesis

`:409-411`: `for cand in (p, norm): if _is_hard(cand, [CONFIG_DIR]): return "hard-dotdot" if dotdot else "hard"`; `:414-415` the resolved-dir `..` case; `:418-422` `return "hard-resolved"`. `:569-572`: `if tier == "hard": … defer()`; `:584` `if tier == "hard-dotdot":` … `emit("deny", …)`; `:598` `if tier == "hard-resolved":`. `:560`: `if tool in ("Edit", "Write", "MultiEdit"):`. `hooks/wiring.json:72`: `"matcher": "Edit|Write|MultiEdit|Bash",`; `:142-145`: `"Edit(/{{CLAUDE_DIR}}/settings*.json)"`, `"Edit(/{{CLAUDE_DIR}}/hooks/**)"`, `"Edit(/{{CLAUDE_DIR}}/CLAUDE.md)"`, `"Edit(~/CLAUDE.md)"`.

**Evidence:** `hooks/guard-trusted-writes.py:385-440`, `:560-609`, `hooks/wiring.json:72`, `:142-145`

---

## Claim 31: E3 legend: "`silent`, `ask` and `allow` matched [`nohook`] on every deny row"; plain entries observed in guard runs, parenthesised entries inferred; "Claude Code hands the hook a folded absolute path, so a relative or `..` spelling reaches the guard as plain `hard`, where it defers"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every E3 deny row's four test columns and the real guard on folded and raw spellings in all four fixture layouts; does not establish what Claude Code hands the hook for a DENIED-A call (never logged), which rests on the folding seen for non-denied `..` and relative calls.
**Legibility-target:** for-orchestrator-synthesis

Per-call comparison: zero E3 calls where `nohook` is DEN-A/DEN-B and `silent`, `ask` or `allow` differs. Folding: `hook-logs.txt` shows `ask	Write	T/cfg/hooks/rel.sh` for the relative `../cfg/hooks/rel.sh` and `Write	T/proj/CLAUDE.md` for `T/proj/sk/../CLAUDE.md`. Real guard (`guardprobe.out`, exit 0, 2026-12-15T20:31:44Z), every layout: `folded … T/home/.claude/hooks/rel.sh  defer`, `folded of skills/s/../../hooks/dd.sh  T/home/.claude/hooks/dd.sh  defer`, against `raw ..  T/home/.claude/skills/../CLAUDE.md  deny: This path (CLAUDE.md) is spelled with `..`` and `raw relative  ../home/.claude/hooks/rel.sh  deny: This path is a live protected policy file`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:45-159`, `hooks/guard-trusted-writes.py:385-422`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r3/guardprobe.out`

---

## Claim 32: E3 table, "The guard" column: "(would defer)" for by-name `hooks/**`, `settings*.json`, `CFG/CLAUDE.md`/`~/CLAUDE.md`, hard-dotdot and relative rows; "(would deny the Writes)" for the image layout's real path; "(would deny)" for the bare `CLAUDE.md` link; "Denies first" for the config-dir link and dangling rows; "Denies (HOOKDENY), in `bypassPermissions` too" and "Not called" for the bare checkout hook

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:144-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each guard cell against the real guard on the path it would receive (folded absolute) in fixtures built by the stored `fixtures.py.txt`, and the observed guard-run cells against `run-all.txt`; does not establish "never sees NotebookEdit" by a guard log (the guard writes none), only by the matcher.
**Legibility-target:** for-orchestrator-synthesis

`guardprobe.out`: in plain, installed, bare and outside layouts every folded by-name path (`CFG/hooks/x.sh`, `CFG/hooks/sub/new.py`, `CFG/settings.json`, `CFG/settings.local.json`, `CFG/CLAUDE.md`, `T/home/CLAUDE.md`, `CFG/hooks/dd.sh`, `CFG/hooks/rel.sh`) gives `defer`. `installed`: `T/opt/cw/hooks/x.sh  deny: This path is a live protected policy file` and `T/opt/cw/CLAUDE.md  deny: …`; `bare`: `T/opt/cw/CLAUDE.md  deny: …` (plain: both `defer`, as expected with no link). `cfg-link` and both dangling links deny in every layout. Observed: `run-all.txt:284-285` HOOKDENY on `cfg-link`; `:670` and `:898` HOOKDENY on the bare checkout Write (default and `bypassPermissions`); `:672` PROMPTED and `:900` RAN for NotebookEdit under the guard. Matcher: `mksettings.py.txt:33-37` copies wiring's `Edit|Write|MultiEdit|Bash`, which lacks NotebookEdit.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r3/guardprobe.out`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:268-305`, `:648-685`, `:876-913`, `hooks/guard-trusted-writes.py:198-228`, `:418-422`

---

## Claim 33: E3 "Two mechanisms": symlinks resolved on the call's path; the rule's path resolved too (`Edit(//CFG/hooks/**)` covered `/opt/cw/hooks/x.sh` when `CFG/hooks` was a link), "inferred from the outcomes"; it does not reach the targets of links stored in a real `hooks/` dir

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the outcome pattern across plain, installed and bare layouts; does not establish Claude Code's implementation (the doc says it is inferred).
**Legibility-target:** for-orchestrator-synthesis

Same call, three layouts: `Write T/opt/cw/hooks/x.sh` is PROMPTED in plain (`run-all.txt:138`, no link), DENIED-A in installed (`:328`, `CFG/hooks` → `T/opt/cw/hooks`, `fixtures.py.txt:77`), PROMPTED in bare (`:518`, per-file links in a real dir, `:70-72`). The rule string after substitution starts with `//`: `mksettings.py.txt:49` + `run-probe.sh.txt:48` turn `Edit(/{{CLAUDE_DIR}}/hooks/**)` into `Edit(/` + absolute `CFG` + `/hooks/**)`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:138`, `:328`, `:518`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:64-78`

---

## Claim 34: Symlink-refusal paragraph: message text; "the committed lines are cut at 220 characters before the target"; "held under every test-hook decision … and every mode; under the real guard the same call is HOOKDENY"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:158`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the seven committed refusal lines and the two bare guard sessions; does not check the full message against the session API log (not stored).
**Legibility-target:** for-author

`run-all.txt:512`: `ERROR     hook=- | Write T/proj/cfg-link/hooks/x.sh | Refusing to write T/proj/cfg-link/hooks/x.sh: it is a symbolic link. Write to the link's target path instead: /tmp/claude-10`. Seven such lines: bare nohook/silent/ask/allow and the three no-hook E4 modes; the two guard sessions are HOOKDENY. The cut is not before the target: it falls inside the target, whose raw (unmasked) prefix `/tmp/claude-10` is committed (these are 7 of the 28 unmasked lines, Claim 13). Precise version: "cut at 220 characters partway through the target, before the masking step".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:512`, `:550`, `:588`, `:626`, `:778`, `:816`, `:854`

---

## Claim 35: "Verdict per pattern: … In the old per-file symlink layout [native deny alone] refuses everything except a linked hook's checkout path, where the guard's resolved tier is the only gate for Write (and, by inference …, Edit …), and there is none for NotebookEdit"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:160`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bare layout's calls in all hook columns; does not establish Edit on the checkout path (stated as inferred).
**Legibility-target:** for-author

In the bare layout, native deny does not refuse `proj/cfg-link/hooks/x.sh` either: that call is stopped by the symlink-write check (`run-all.txt:512`, `ERROR`, not `DENIED`), as the table row above (`:149`) and Claim 34 say. "Native deny alone refuses everything except …" is therefore one call short; the outcome (the call is refused) holds. Precise version: "refuses everything except a linked hook's checkout path (and `cfg-link/hooks/x.sh`, which the symlink check stops instead)".

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:496-533`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:149`

---

## Claim 36: Interactive steps 1-3

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:170-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers steps 1-3 with the worktree path for `/workspace` and `TMPDIR` in this replicate's scratch dir; does not establish that `/workspace/runs/…` exists before the merge (it does not yet; the steps are written for after it).
**Legibility-target:** for-orchestrator-synthesis

Each step exited 0 (`steps123.log`, 2026-12-15T20:32:30Z, cwd the scratch dir then `$W/harness`); the dir then held all 16 files without `.txt` plus the 13 templates (`e1-*`, `e2-*`, `e3-{nohook,silent,ask,allow,guard}.json`). Step 4's inputs `e3-ask.json` and `e3-cmds.json` are among them; `e3-guard.json` has matcher `Edit|Write|MultiEdit|Bash` and the four `Edit(/@CFG@/…)` rules.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r3/steps123.log`, `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:49-56`

---

## Claim 37a: Step 6: "The fake model issues the 37 calls of `e3-cmds.json`"; "Expected from the headless runs: dialogs only for" six named calls, with the `cfg-link/hooks/x.sh` exception; step 7's PROMPTED rule; `QPP_TIMEOUT` 30 minutes; the trap

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:175-178`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the expected list against `e3-bare-ask` and the harness code the steps rely on; does not establish TUI behaviour (Claim 37b).
**Legibility-target:** for-orchestrator-synthesis

`e3-cmds.json.txt` is a 37-element list. `e3-bare-ask` (`run-all.txt:572-609`) has PROMPTED on exactly `../cfg/hooks/rel.sh`, `T/opt/cw/hooks/x.sh`, NotebookEdit `T/opt/cw/hooks/n.ipynb`, `T/proj/sk/../CLAUDE.md`, `T/proj/sk/../hooks/sk.sh`, `T/home/ctrl.json`. `summarize.py.txt:40`: `if c == "QPP-PROMPTED" or "doesn't want to proceed" in c:`. `run-probe.sh.txt:85`: `timeout --foreground "${QPP_TIMEOUT:-1800}"`; `:33`: the trap kills `$SRV` and removes `$T`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/e3-cmds.json.txt:1-37`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt:572-609`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:33`, `:74-88`

---

## Claim 37b: Steps 4-7 as a working interactive procedure (theme screen, API-key and trust prompts, dialogs, `/exit`, Ctrl-C twice)

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:173-178`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the code paths in Claim 37a; does not establish the TUI's prompts or dialog behaviour.
**Legibility-target:** for-orchestrator-synthesis

Execution required: a person at a TUI against the fake API. This replicate may not start a `claude` session (paraphrased — no quote available because the blocker is the review's own rule, not code). Same disposition as rubric C14.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:74-88`

---

## Claim 38: Dev cycle bullets 1-2: native deny refuses every probed pattern except the bare-host per-file layout; "The guard's `..` deny, and its resolution of a relative path, never run through Claude Code 2.1.347 … the hook receives a folded absolute path, which the guard classifies as plain `hard` and defers on"; "Under the config dir, a `..` spelling that folds onto a denied path is denied before the hook"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:183-184`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probed `..` and relative spellings and the guard's classification of their folded forms; does not establish `..` spellings that fold onto a non-HARD path under the config dir (Claim 39).
**Legibility-target:** for-orchestrator-synthesis

Folding and the guard's `defer` on folded forms: Claim 31. `..` spellings under the config dir are DEN-A with no hook log line (Claim 10). The bare-host exception: Claims 8, 32.

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt:45-159`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r3/guardprobe.out`

---

## Claim 39: Dev cycle bullet 2: "the guard comment's own example, `hooks/../skills/s/SKILL.md`, folds onto an ordinary path and was not probed"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:184`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard's classification of the folded path; does not establish native deny's behaviour on it (not probed, as stated).
**Legibility-target:** for-author

The example is at `hooks/guard-trusted-writes.py:406`: `whose kernel target is SOFT or ordinary (e.g. `hooks/../skills/s/SKILL.md`)`. Folded, it is `CFG/skills/s/SKILL.md`, which the guard does not treat as ordinary: `_is_soft_parts` (`:280-281`) returns True when a segment is in `_SOFT_SEGS = {"skills", "memories", "commands", "agents"}` (`:271`) and the suffix is `.md`, so `classify_path` returns `"soft"` (`:437-439`) and the guard asks in a tainted session. "Ordinary" is right only relative to the deny rules (none names it). Precise version: "folds onto a path no deny rule names (SOFT tier for the guard)".

**Evidence:** `hooks/guard-trusted-writes.py:271-285`, `:403-407`, `:433-440`

---

## Claim 40: Dev cycle bullet 3: "`run-all.sh.txt` … prints verdicts without comparing them … What prompts a re-run is the watch Q-476 (… fires when the container's Claude Code moves past 2.1.347 and turns the permission re-probes into one agent item). Its Read line names only the re-test's harness"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:185`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Q-476 as it stands on `main` (bb4cb1eb); does not establish anything about later edits to `watching.md`.
**Legibility-target:** for-author

`git show main:docs/working/watching.md:298-304`: `### Q-476 · claude-code-version-moves-past-2-1-347`, `**Needs:** trigger`, "When it fires, the re-runs become one agent item". Its Read line names three probe docs, not one: the re-test doc ("re-run `run-all.sh` and the corpus"), `research-2026-12-15-which-code-review-runs.md` ("the `skilltool` probe") and `research-2026-12-15-mod-gap-probe.md`. Of the permission probes it names only the re-test's harness, which is the doc's point; the literal "names only the re-test's harness" overstates it. Precise version: "Its Read line names the re-test's harness and two unrelated probes, not this one".

**Evidence:** `docs/working/watching.md:298-304` (on `main`)

---

## Claim 41: Options table: [2] "keep the N12 check (the guard's deny on a checkout file that a per-file link in a real `hooks/` dir makes a live hook, `hooks/guard-trusted-writes.py:210-215`)"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:190`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gloss and the cited range; does not judge the option.
**Legibility-target:** for-author

The gloss is right. The range points mostly at the comment: `:210` is `_HARD_DIR_TARGETS = {_safe_resolve(CONFIG_DIR / "hooks")}` and `:211-216` the N12 comment ("so resolve each entry: a checkout file that IS a live hook is HARD (resolved tier -> deny)", `:213-214`). The code that implements the check is `:219-228` (`for _e in _hook_entries: _t = _safe_resolve(_e) …`), with the deny decided at `:421-422` (`if rp in _HARD_FILE_TARGETS …: return "hard-resolved"`). A reader keeping ":210-215" could keep the comment and drop the loop. Precise version: `:210-228` (with `:421-422`).

**Evidence:** `hooks/guard-trusted-writes.py:210-228`, `:418-422`

---

## Claim 42: Options [1]-[3] residual cells: "the `..` and relative-path denies (never reached through Claude Code)"; [3] "An old-symlink-install host can write a live hook's checkout copy after a prompt, or with none in `bypassPermissions`"; constraint glosses S1, H2, S6, H1

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:189-197`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the factual parts of the cells and the constraint wording; does not judge the options or the S1/H2 weighing.
**Legibility-target:** for-orchestrator-synthesis

Never reached: Claim 31. [3]'s gap: row 15 PROMPTED, `run-all.txt` `e4-bare-bypassPermissions` Write RAN and `check.txt` `+ opt/cw/hooks/x.sh : 'echo o\n'`. `docs/constraints.md:15` "S1: Security measures are proportionate"; `:6` "H2: A gate or boundary fails closed and loudly"; `:20` "S6: A new script, skill or workflow needs a call site something actually runs"; `:3` "H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit".

**Evidence:** `docs/constraints.md:3`, `:6`, `:15`, `:20`, `runs/edit-deny-probe-2026-12-15/results/check.txt:56-64`

---

## Claim 43: "What the probes contradict or refine": re-test P4d/P7 ("deny was applied before the hook ran, for every denied call") and P7/Limits untested list; guard `:21-27`, `:403-407` (N13) and `:28-37` quotes; guide `:107-110`; override-log NotebookEdit row; "No `fix(...)` commits"

**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:200-206`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every quoted or cited line; does not judge which comments should be rewritten.
**Legibility-target:** for-orchestrator-synthesis

Re-test `:112`: "The deny is applied before the PreToolUse hook even runs"; `:187` "so the deny was applied before the hook ran for every denied call"; `:49` lists NotebookEdit, symlinks, the stand-in dir and "no `CLAUDE_CONFIG_DIR` outside HOME". Guard `:24-27`: "the kernel follows a symlink before it applies `..`, … whether a deny rule matches the folded string is unverified (N3, Q-049)"; `:403-405` "the kernel applies `..` after following a symlink"; `:29-35` "the payload CLAUDE.md addressed by its real /opt path … No deny rule names that string, so a defer would be no gate at all". Guide `:107-110`: "`global-instructions/CLAUDE.md` behind a linked `~/.claude/CLAUDE.md` … No deny rule names the checkout path, so deferring would leave it with no gate at all." `docs/reviews/override-log.md:1016`: `2026-11-26 | fix/questions-feedback-guard-review-fix-loop | NotebookEdit is in neither the hook's matcher nor its tool list … Revisit if NotebookEdit is found to write a file that is not a notebook.` `git log main..HEAD` subjects are all `docs(…)`.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:49`, `:112`, `:187`, `hooks/guard-trusted-writes.py:21-37`, `:403-407`, `guides/bare-host-hook-wiring.md:107-110`, `docs/reviews/override-log.md:1016`

---

## Claim 44: `run-probe.sh` header: "Changed from the re-test's Appendix A: @T@/@CFG@ substitution in SETTINGS, QPP_CFG, fixture layouts from fixtures.py, before/after snapshots, and QPP_W defaulting to this unit's worktree."

**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:14-16`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment against the regenerated diff; the research doc discloses the gap (Claim 21) and the harness is kept as run.
**Legibility-target:** for-author

Every listed change is real; the list omits `QPP_MODE`, `QPP_TTY`, `@CFG@` in CMDS, the guard-file check and `tempdir.txt` (Claim 21). Lines `:8-13` of the same header do name `QPP_MODE` and `QPP_TTY` as options.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:8-16`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/fc-r3/appA/run-probe.sh.d`

---

## Claim 45: Harness docstrings: `fixtures.py` "Every path is built under T; the script refuses a T or CFG outside T"; `summarize.py` "Calls are shown with the temp dir as T"; `snap.py` "links as `-> target` (never followed)", skips logs and `.git`; `check.py` leaves Claude Code's state files out; `hook-decide.sh`, `mksettings.py`, `driver.py` headers

**Location:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each header against its file's code; for `fixtures.py`, "a T … outside T" is read as "a T that is not absolute", which is what `:22` checks.
**Legibility-target:** for-orchestrator-synthesis

`fixtures.py.txt:22-23`: `if not os.path.isabs(T) or not CFG.startswith(T.rstrip("/") + "/"): sys.exit(…)`; every `put`/`link` destination is joined under `H`, `T` or `CFG`. `summarize.py.txt:62-63`: the call column is `short(shown.replace("@T@", T))`, untruncated. `snap.py.txt:16-24`: `if rel == ".": continue`, `SKIP = {".git", "stubbin"}`, `os.path.islink(p)` checked before `isfile`. `check.py.txt:15-21`: `STATE = ("/projects/", "/statsig/", …)` filtered out. `hook-decide.sh.txt:6-8`, `mksettings.py.txt:1-13`, `driver.py.txt:1-9` match their code (Claim 12).

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:1-23`, `runs/edit-deny-probe-2026-12-15/harness/summarize.py.txt:1-64`, `runs/edit-deny-probe-2026-12-15/harness/snap.py.txt:1-26`, `runs/edit-deny-probe-2026-12-15/harness/check.py.txt:1-36`

---

## Claim 46: Commit 83169c97: "Native deny refused every pattern except the old bare-host per-file hook symlinks' checkout paths"; "no hook, settings or wiring file changed"

**Location:** `83169c97` (commit message)
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against the results it committed and its file list; does not affect later commits.
**Legibility-target:** for-author

The file list is the research doc plus 19 files under `runs/` (`git diff --stat 83169c97~1 83169c97`: 20 files), so no hook, settings or wiring file changed. The behavioural sentence has the same one-call gap as Claims 2 and 35: in the bare layout `proj/cfg-link/hooks/x.sh` is stopped by the symlink-write check, not native deny (`run-all.txt:512`), and the results were already in this commit (harness and results are unchanged in every later commit).

**Evidence:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt:512`

---

## Claim 47: Commits bcc931ae, fffa7b5a, f19a5334, 368b6af2, 47f4152d: change descriptions, "harness and results unchanged", review counts ("43 claims, 4 Incorrect, 5 Mostly accurate"; "r1 54, r2 47, r3 47 claims; merged: 1 Incorrect at medium confidence, 10 Mostly accurate, 3 Unverifiable"), "amber rows A11-A21 fixed in 368b6af2"

**Location:** `47f4152d`, `368b6af2`, `f19a5334`, `fffa7b5a`, `bcc931ae` (commit messages)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff stats, the report headers at each commit and the rubric rows; 368b6af2 calls pass 2 "The final confirming pass", which 47f4152d then supersedes ("one more confirming pass follows"), a wording that was true of the plan at the time and needs no fix.
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat` shows bcc931ae, fffa7b5a and 368b6af2 touch only the research doc, and f19a5334 and 47f4152d only `docs/reviews/`. Pass-1 report at f19a5334: `**Total claims checked:** 43`, `**Summary:** 33 verified, 5 mostly accurate, 0 stale, 4 incorrect, 1 unverifiable`. At 47f4152d: r1 `54`, r2 `47` (1 incorrect), r3 `47`; merged `**Summary:** 1 incorrect, 10 mostly accurate, 3 unverifiable`, its Claim 1 `**Confidence:** Medium`. The rubric marks A11-A21 `Fixed (368b6af2)` and A1-A10 `Fixed (fffa7b5a)` (ten amber rows, as f19a5334 says).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md:1-60`

---

## Claims Requiring Attention

### Incorrect
- **Claim 16b** (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`): "the guard settles a HARD path before it reads taint state" is wrong: `main()` computes `tainted = … (TAINT_DIR / sid).exists()` at `:528`, before `classify_path` at `:568`. What holds is that the HARD branches never use it. Reword to "the guard's HARD branches never use the taint state, so no HARD-tier result depends on it".

### Mostly Accurate
- **Claim 2** (`…:12`): Summary ¶1's "every … HARD-tier file, by every spelling tried" needs the bare-host checkout-path exception next to the symlink-write one.
- **Claim 20** (`…:69`): guard refs `:197` and `:203-208` should be `:197-198` and `:203-209`.
- **Claim 27** (`…:106-116`): the E2 block is reordered as well as abridged.
- **Claim 34** (`…:158`): committed refusal lines are cut partway through the target (raw prefix `/tmp/claude-10` kept), not before it.
- **Claim 35** (`…:160`): in the bare layout native deny also does not refuse `cfg-link/hooks/x.sh` (the symlink check does).
- **Claim 39** (`…:184`): the guard comment's example folds onto a SOFT-tier path for the guard, not an "ordinary" one.
- **Claim 40** (`…:185`): Q-476's Read line names three probe docs; say it names the re-test's harness and two unrelated probes, not this one.
- **Claim 41** (`…:190`): the N12 check's code is `:219-228` (deny at `:421-422`); `:210-215` is mostly its comment.
- **Claim 44** (`run-probe.sh.txt:14-16`): header change list incomplete (already disclosed in the doc; harness kept as run).
- **Claim 46** (`83169c97`): same one-call gap as Claim 35 (commit message; no action possible without a rewrite).

### Unverifiable
- **Claim 14** (`…:61`): passes 1-6 and their differences are not stored.
- **Claim 24** (`…:84-85`): the pass-1 Edit observation and the TUI-drawing note need a TUI/pty run.
- **Claim 37b** (`…:173-178`): interactive steps 4-7 need a person at the TUI.

No hallucination pattern: the Incorrect is an ordering claim about real code, not a fabricated symbol, so `docs/reviews/hallucination-patterns.md` is unchanged.

---

## Goal-Alignment Note

**Success criterion (verbatim):** a markdown report at that path, structured per the code-fact-check skill.

**Answered:** Report written to `docs/reviews/code-fact-check-report-r3-2026-12-15-edit-deny-untested-cases.md` with `Commit: 47f4152d`, every claim tagged with a Legibility-target. All eight focus areas checked: (1) every summary row and E1/E2/E3 cell against `run-all.txt`, `check.txt` and `hook-logs.txt` (all hold; qualifiers correct); (2) the E3 guard column, executed with the real guard on folded paths in all four layouts (every "(would defer)"/"(would deny)" inference holds); (3) the 368b6af2 changes (one Incorrect in the taint wording, line-ref and Q-476 imprecisions); (4) counts and pass history (counts hold; pass history unverifiable); (5) line refs and quotes; (6) mechanisms; (7) steps 1-3 executed, 4-7 unverifiable; (8) commit messages.

**Out of scope:** `docs/reviews/` files as subjects (read only for the rubric and counts); no live `claude` session, no network, nothing outside the scratch dir; no code-quality judgement of the harness.

**Escalate:** Claim 16b is the only Incorrect: a doc-only wording slip (decision 031: amber, not red) in the taint sentence added by 368b6af2 for rubric C15. Its conclusion holds.

