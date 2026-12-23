Commit: c5fc0674

# Code Fact-Check Report

**Commit:** c5fc0674
**Replication:** k=1 (loop pass, decision 031)
**Repository:** /workspace/.worktrees/wt-2026-12-22-override-log-silent-skips (branch fix/override-log-silent-skips)
**Scope:** branch diff `main...HEAD` (6 files) and the messages of a30c6f42, 9669ba52, c5fc0674
**Checked:** 2026-12-22
**Total claims checked:** 33
**Summary:** 27 verified, 4 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Sub-claims (10a, 10b, ...) count one each. No claim matches an entry of `docs/reviews/hallucination-patterns.md`.

**Runs cited by letter.** Scratch directory S = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/fc1`. The logs stay there because this pass writes only this file; the decisive lines are quoted below. `old.py` is `git show cd7435d0:scripts/override-log-prefilter.py`, `new.py` the branch's copy.

| Run | Command | cwd | Exit | Time (2026-12-22, -08:00) | Output |
|---|---|---|---|---|---|
| P | `python3 probe.py` (`read_rows` of old and new over about 80 odd logs, and the real log) | S | 0 | 16:35:10 | S/probe.log |
| F | `bash full.sh S W` (whole script on odd logs, the commit gate, the floor, the guard, a 400-log fuzz against `sed -n`) | S | per case, quoted below | 16:37:02 | S/full.log |
| R | `python3 {o2,n2}.py --range M^1...M^2 --branch B --log real2.md`, then `cmp`, for five merges | worktree | 0 each | 16:35:10 | S/ranges.log |
| N | `scripts/run-tests.sh test/scripts/override-log-prefilter.bats` in a clone at c5fc0674 | S/clone | 0 | 16:35:16 | S/bats-new.log |
| O | the same, with cd7435d0's script copied in | S/clone | 1 | 16:35:21 | S/bats-old.log |

---

## Claim 1: "`host_tool_files()` ... lists both, and `hooks/live-verify-gate.sh` asks a commit that changes more than comments in one for a `Host-tool-tested:` trailer, which names the host run or records `no` with what will run it"

**Location:** `docs/decisions/log.md:118`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list, the trailer and the comment-only escape for a commit made in the hook's own worktree; does not establish that every commit is seen (the hook's header says another worktree's commit "is not checked") or that the trailer's text is judged.
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/cc-isolated.sh:217-218` has `echo "cc-exit-scan.sh"` and `echo "cc-gitdir.sh"`. Run F, on a staged `cc-gitdir.sh`: comment-only change, exit 0; code change, exit 2 with "BLOCKED: this commit changes a host tool but says nothing about testing it on a host."; with `Host-tool-tested: no — later`, exit 0; with only `Live-verified:`, exit 2.

**Evidence:** `devcontainer-config/cc-isolated.sh:216-222`, `hooks/live-verify-gate.sh:124`, S/full.log

---

## Claim 2: "`GATE_CODE` ... matches both, so the self-merge floor refuses them ... They joined `GATE_CODE` with that section (merged 6977b1a4)"

**Location:** `docs/decisions/log.md:118`
**Type:** Configuration / Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern before and after 6977b1a4 and `floor()`'s answer for both paths; does not establish that a merge made by hand, outside the gate, is stopped.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1064` ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`. At `6977b1a4^1` the pattern ends `|^skills/dev-cycle/'`, and `scripts/lib/git-exec-state.sh` does not exist there. Run F: `cc-exit-scan GATE_CODE=match floor refuses: gate`, and the same for `cc-gitdir`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `scripts/lib/dev-cycle-read.sh:1096`, S/full.log

---

## Claim 3: "section 7c (`scripts/lib/git-exec-state.sh`) sources both files from the image, so a change reaches the cycle only when a release installs it, and reaches the host launcher by the same install"

**Location:** `docs/decisions/log.md:118`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium (read from the installer and image build, which were not run)
**Verification mode:** static
**Scope:** Covers the load path when the digest runs from the image's `scripts/`; does not establish what a run from a checkout's own `scripts/` loads (that checkout's files), or that today's image has section 7c (it does not: it was built from 554c19a7).
**Legibility-target:** for-orchestrator-synthesis

`ges_load` runs `source "$GES_SCAN"` (`scripts/lib/git-exec-state.sh:20`), with `GES_SCAN` two directories above the library, and the scan sources the second file: `source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"` (`devcontainer-config/cc-exit-scan.sh:12`). The installer stages both into the image payload with the `extract_commit` line at `devcontainer-config/install.sh:512`, and `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:508`) bakes it. The same installer's `PAYLOAD=(... cc-exit-scan.sh cc-gitdir.sh ...)` (`devcontainer-config/install.sh:121`) puts both in the launcher's directory, where the launcher runs `source "$CC_ISOLATED_DIR/cc-exit-scan.sh"` (`devcontainer-config/cc-isolated.sh:755`).

**Evidence:** `scripts/lib/git-exec-state.sh:13-21`, `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:512`, `devcontainer-config/Dockerfile:508`, `devcontainer-config/cc-isolated.sh:753-757`

---

## Claim 4: "The other three host tools (`cc-push.sh`, `cc-verify.sh`, `cc-first-open.sh`) are not gate code. | Log 71; Q-487 [1]"

**Location:** `docs/decisions/log.md:118`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `GATE_CODE` pattern and the two references; does not establish that nothing else in the self-merge rules stops those three.
**Legibility-target:** for-orchestrator-synthesis

The pattern's only `devcontainer-config` branch is `cc-(exit-scan|gitdir)\.sh$` (`scripts/lib/dev-cycle-read.sh:1064`), and `host_tool_files()` lists exactly five names (`devcontainer-config/cc-isolated.sh:217-221`). Row 71 begins "Host-only tools are their own trust category" (`docs/decisions/log.md:94`). `docs/working/questions-archive.md:16313` reads `Q-487: [1]`, the approval of b6bbb898, which is 6977b1a4's second parent.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `docs/decisions/log.md:94`, `docs/working/questions-archive.md:16311-16315`

---

## Claim 5: "a change to either needs a merge-gate entry the owner answers, a release, and a host test"

**Location:** `docs/decisions/log.md:118`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three costs as the row's own next sentences qualify them; does not establish that a host test is enforced (the trailer may record `no`, and a comment-only change needs none), while the merge-gate entry applies to comment-only changes too.
**Legibility-target:** for-orchestrator-synthesis

The comment above the pattern says "a change to them lands only through a merge-gate- review entry, never a self-merge" (`scripts/lib/dev-cycle-read.sh:1054-1055`), and `scripts/build-loop.sh:1992` sets `s="merge-gate-"` when the merge changes gate code. The release is what makes a change take effect (Claim 3); the trailer is Claim 1.

**Evidence:** `scripts/build-loop.sh:1985-1992`, `scripts/lib/dev-cycle-read.sh:1054-1064`

---

## Claim 6: FP-214 "guard-hook-stat-of-the-taint-marker-raised-permissionerror-before-any-tier-was-decided-so-it-exited-1-and-a-hard-tier-write-ran-under-bypasspermissions"

**Location:** `docs/failure-patterns.md:356`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the entry's identity with the draft, its number, and the raise with exit 1 on the pre-fix hook; does not re-run the live `bypassPermissions` write, which rests on the committed run record.
**Legibility-target:** for-orchestrator-synthesis

The line equals the draft at `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:51` byte for byte. No FP number repeats in the file, and main's last entry is FP-213. Run F, hook at `209ecfdb^1` with an unreadable taint directory: `PermissionError: [Errno 13] Permission denied`, exit 1; the fixed hook exits 0. The committed record's `live-base-bypassPermissions` block has `RAN       hook=- | Write T/opt/cw/hooks/x.sh`.

**Evidence:** `docs/failure-patterns.md:356`, `runs/guard-taint-check-2026-12-15/results/live.txt:14-26`, S/full.log

---

## Claim 7: FP-215 "python-splitlines-cut-a-log-row-at-an-in-row-U+2028-form-feed-or-lone-carriage-return-and-a-skip-meant-for-the-table-separator-line-matched-anywhere-so-the-rest-went-unread-with-exit-0 cause:delimiter-handling fix:fail-closed"

**Location:** `docs/failure-patterns.md:357`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two causes acting together, the vocabulary and the number; does not establish that the split alone lost text (a tail not starting `|---` was refused or read as its own row), and the lone `\r` was turned into a newline by text mode before `splitlines()` saw it.
**Legibility-target:** for-orchestrator-synthesis

Run P, old script, for each of the nine separators: the row is cut to `| 2026-01-01 | `a` | c` and the `|--- HIDDEN |` tail appears nowhere. `delimiter-handling` and `fail-closed` are both in the file's category tables, and FP-215 occurs once.

**Evidence:** `docs/failure-patterns.md:357`, S/probe.log

---

## Claim 8: "The old one read the file in text mode (which turns a lone `\r` into a newline), split it with `str.splitlines()` (which also splits at `\f`, `\v`, `\x1c`-`\x1e`, U+0085, U+2028 and U+2029), and skipped every line starting `|---`, wherever it stood"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the separator list and the old reader below the table header; does not cover `|---` lines between `## Entries` and the header, which the old reader refused.
**Legibility-target:** for-orchestrator-synthesis

Run P tested every code point: `splitlines set: ['0xa', '0xb', '0xc', '0xd', '0x1c', '0x1d', '0x1e', '0x85', '0x2028', '0x2029']`, which is the stated list plus LF and CR. The old code had `lines = fh.read().splitlines()` and `elif line.strip() and not line.startswith("|---"):` (the removed lines of the diff, `cd7435d0:scripts/override-log-prefilter.py:126` and `:139`).

**Evidence:** `scripts/override-log-prefilter.py:126-154`, S/probe.log

---

## Claim 9: "Its only caller is Step 3.5 ..., which reads the log in full when the script exits non-zero", the overview "named the script without that fallback", and `diff_facts` "already splits the diff on `\n` only (rubric row R6 ...)"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:9-10`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers callers in this repo outside `docs/`; does not cover other repositories that install the skill.
**Legibility-target:** for-orchestrator-synthesis

Outside `docs/`, the script's name occurs only in itself, its bats file and `skills/code-review/SKILL.md:175`, which says to read the log in full "when the script exits non-zero". At cd7435d0 the overview read "(through its pre-filter script) and surface every". `scripts/override-log-prefilter.py:83` is `for line in diff_text.split("\n"):  # not splitlines(): \f or \r inside a line`.

**Evidence:** `skills/code-review/SKILL.md:175`, `scripts/override-log-prefilter.py:83`

---

## Claim 10a: "The real log: 492,567 bytes, 1,099 rows, no `\r` and none of the other separators"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:11`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log at cd7435d0; does not cover rows appended later, including by this review.
**Legibility-target:** for-orchestrator-synthesis

Run P: `real 492567 1099 True seps {'ff': 0, 'vt': 0, '1c': 0, '1d': 0, '1e': 0, '85': 0, '2028': 0, '2029': 0, 'cr': 0}`.

**Evidence:** `docs/reviews/override-log.md:78`, S/probe.log

---

## Claim 10b: "one `|---` line, directly under the header"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:11`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines of the real log starting `|---`; does not affect the script, which starts at `## Entries`.
**Legibility-target:** for-author

The file has two such lines, at 27 and 79: `rule lines [27, 79] hdr [78]` (run P). Line 27 is `|---|---|`, under the `| Field | Meaning |` table of the capture-format section, above `## Entries`. Precise version: "one `|---` line after `## Entries`, directly under the table header".

**Evidence:** `docs/reviews/override-log.md:27`, `docs/reviews/override-log.md:79`, S/probe.log

---

## Claim 11: "Every refusal exits 2 with nothing on stdout and a stderr line starting `override-log-prefilter: ` (the suite's `refuses` helper)"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:16`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every refusal the suite and run F reached; does not establish it for crashes (exit 1), and the helper checks that stderr contains the prefix, not that a line starts with it.
**Legibility-target:** for-orchestrator-synthesis

All refusals reach `print(f"override-log-prefilter: {exc}", file=sys.stderr)` then `return 2`, before anything is written to stdout (`scripts/override-log-prefilter.py:215-216`); bad arguments print `override-log-prefilter: bad arguments; read the log in full` and also return 2 (`:190-191`). Run N passes the suite's refusal cases 5, 6 and 11.

**Evidence:** `scripts/override-log-prefilter.py:190-216`, `test/scripts/override-log-prefilter.bats:131-137`, S/bats-new.log

---

## Claim 12: "FP-070 (a gate failed open on a missing sentinel) and FP-120 (an empty observation judged ok) are the general shape. No entry named `splitlines`"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted grep's pattern against cd7435d0's file; its one hit there is FP-059 (thousands separators, unrelated), which the doc does not mention.
**Legibility-target:** for-orchestrator-synthesis

FP-070 reads `symptom:gate-failed-open-missing-sentinel-recorded-skip` and FP-120 `symptom:empty-observation-judged-ok-dead-proxy-passes-preflight`. The grep returned one line, FP-059: `symptom:ast-evaluator-rejects-thousands-separators`.

**Evidence:** `docs/failure-patterns.md:201`

---

## Claim 13: "Splitting on `\n` alone would have opened a new gap: a header separator line that also holds `\f| 2026-…` was split into two lines before and its row read, but would now be one line starting `|---` and be skipped"; and "`"…\r\n"` cannot be told from a row ending in a lone `\r`"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:27-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line under the header; does not establish that this is the only gap the newline-only split opens: the same shape above the header is still open (Claim 21b).
**Legibility-target:** for-orchestrator-synthesis

Run P, `rule-line ff`: the old script reads the hidden row at L5; a copy of the old script changed only to split on `\n` holds the row's text only inside the header pair, not as a row; the branch refuses with `p.md:4 is not the |---| line under the table header`.

**Evidence:** `scripts/override-log-prefilter.py:138-144`, S/probe.log

---

## Claim 14: the CR LF options table (A to D) and "A dominates: it meets H2 at the least cost and keeps the old behaviour"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:36-43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each option's stated behaviour on CR LF, mixed and lone `\r` logs; does not cover the "H2 ✓" cells beyond line ends, and B's `core.autocrlf` effect was reasoned, not run.
**Legibility-target:** for-orchestrator-synthesis

Run P: a CR LF log and a mixed log give the same rows and line numbers in old and new (A, and D's "a mixed log loses no text under A"). With the `replace` removed (C), both refuse with `no '## Entries' heading`. A log with a lone `\r` in a row is read whole by the branch, so refusing any `\r` (B) would contradict the brief's criterion 3.

**Evidence:** `scripts/override-log-prefilter.py:130`, S/probe.log

---

## Claim 15: "The old script printed whatever line stood there as the separator, unlabelled"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a header followed by something other than the `|---|` line; the old script also read that line as a row, so a matching row printed twice, once labelled.
**Legibility-target:** for-orchestrator-synthesis

Run F, `no rule line`, old: the line `| 2026-02-02 | `h` | HIDDEN tool.sh |` stands in the separator's place, then `L3 path | 2026-02-02 | `h` | HIDDEN tool.sh |`. New: exit 2.

**Evidence:** `scripts/override-log-prefilter.py:138-144`, S/full.log

---

## Claim 16: "Cases 7 to 11 failed and the rest passed", with the table of old results

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:52-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the final suite against cd7435d0's script in a clone; does not establish the order in which the author wrote the tests.
**Legibility-target:** for-orchestrator-synthesis

Run O: `not ok` for 7, 8, 9, 10 and 11, `ok` for 1 to 6 and 12. Cases 7 to 9 show the last row as `L23\ nopath` with its text ending `a\ claim`; case 10 reports `L25 is not that row`, for the file's line 24; case 11 reports `exit 0, want 2: # override-log-prefilter: 8 of 12 rows`, and stops at its first refusal. Run N: 12 of 12 pass.

**Evidence:** `test/scripts/override-log-prefilter.bats:167-212`, S/bats-old.log, S/bats-new.log

---

## Claim 17: "identical on all five, every exit 0, stderr empty", with the merges table, and "The real log does not make the new script refuse"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:66-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these five ranges on the log at cd7435d0; does not cover later logs.
**Legibility-target:** for-orchestrator-synthesis

Run R: 547, 391, 109, 184 and 91 of 1099 rows, as tabled. `cmp` found no difference on any, all ten exits were 0, and every stderr file was 0 bytes. Each merge commit's subject names the tabled branch.

**Evidence:** S/ranges.log

---

## Claim 18: the "two records" paragraph: the three checks behind row 95, "the row says so", and "the same `splitlines()` mistake was made twice in one script (R6, then A1)"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:80-81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the statements as summaries of Claims 1 to 3 and 6; "sources both" holds through the scan, which sources the second file.
**Legibility-target:** for-orchestrator-synthesis

Rubric row R6 records "The diff was split with `str.splitlines()` in text mode" (`docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:22`), and row A1 that `read_rows` "splits the log with `splitlines()`" (`:30`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:22-30`

---

## Claim 19: "`scripts/confine-tests.sh --probe` exits 3; first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container; does not cover a host or CI runner.
**Legibility-target:** for-orchestrator-synthesis

`scripts/confine-tests.sh --probe`, run in the worktree at about 16:35 on 2026-12-22: exit 3, with that first line exactly. The output was read in the session and not saved to a file.

**Evidence:** `scripts/confine-tests.sh`

---

## Claim 20a: "Until then the old copy runs"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:91`
**Type:** Behavioral / Staleness
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the image this session runs in, built from 554c19a7, which the dev-cycle record of 2026-12-22 also names as current; does not cover an image built after today.
**Legibility-target:** for-author

No copy of the script is installed, so no old copy runs. `~/.claude/scripts` links to `/opt/claude-workflows/scripts`, which has no `override-log-prefilter.py`, and `/opt/claude-workflows/.manifest` reads `commit=554c19a732bc1df40ca39f3ce338fd16f35bccb3`. The script first merged at 20ad388c, which is not an ancestor of 554c19a7, and `git show 554c19a7:scripts/override-log-prefilter.py` fails. The installed `code-review` skill does not mention a pre-filter, so reviews read the whole log until the next release. That release (open entry Q-495) carries the old copy or this fix, depending on which is on main when it is built. Precise version: "No copy is installed yet: the image predates 20ad388c, so reviews read the log in full until the next release."

**Evidence:** `/opt/claude-workflows/.manifest`, `/opt/claude-workflows/skills/code-review/SKILL.md` (no match for `prefilter|pre-filter`), `docs/working/cycles/cycle-2026-12-22.md:112`

---

## Claim 20b: "the fix takes effect at the next release ... today's log triggers neither gap"; and "The 2026-12-15 override-log row for A1 (`Defer`) has met its revisit trigger"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:89-91`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the log at cd7435d0 and the trigger's wording; assumes this branch merges before that release is built.
**Legibility-target:** for-orchestrator-synthesis

Step 3.5 runs `python3 ~/.claude/scripts/override-log-prefilter.py`, the installed copy (`skills/code-review/SKILL.md:175`). The log holds no separator and no stray `|---` line after the header (Claims 10a, 10b). The override-log row says "revisit when that unit is dispatched" (`docs/reviews/override-log.md:1161`), and this branch is that unit.

**Evidence:** `skills/code-review/SKILL.md:175`, `docs/reviews/override-log.md:1161`

---

## Claim 21a: "Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, a table line above the header, no |---| line right under it, any later non-blank line that is not a dated row)"

**Location:** `scripts/override-log-prefilter.py:25-28`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list against every `raise PrefilterError` and the argument handler; each listed case does refuse, except as below.
**Legibility-target:** for-author

Two points are loose. (1) "a table line above the header" holds only between `## Entries` and the header: `for i in range(lines.index("## Entries") + 1, len(lines)):` (`scripts/override-log-prefilter.py:136`) starts there. The real log's capture-format table, whose `|---|---|` is line 27, is above the header and does not refuse, and run F's `table above ## Entries` exits 0. (2) Two refusals are not named: `no '## Entries' heading in ...` (`:134`) and `no entries table header ('| Date |') in ...` (`:153`), unless "an unreadable log" is meant to cover them. Also, "|---| line" means one starting `|---`: `|:---|` and `| --- |` refuse. Precise version: "no `## Entries` heading or table header, a table line between them".

**Evidence:** `scripts/override-log-prefilter.py:133-154`, S/full.log, S/probe.log

---

## Claim 21b: "Unread input is never "no rows""

**Location:** `scripts/override-log-prefilter.py:29`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the region between `## Entries` and the table header; below the header the invariant held for every shape probed (nine separators, stray `|---` lines, `\r\r\n`, no final newline, blank-looking lines, a 400-log fuzz).
**Legibility-target:** for-author

A dated row that follows an in-line separator on a non-table line above the header goes unread at exit 0. The old script refused this input, so the newline-only split opened it. With `<!-- c -->\f| 2026-02-02 | `h` | HIDDEN tool.sh |` above the header and `tool.sh` changed (run F):

```
[old]  ...override-log.md:3 is a row above the table header        exit 2
[new]  # override-log-prefilter: 0 of 1 rows (log 140 bytes, ...)
       # no row reaches this diff by any rule                      exit 0
```

A lone `\r` does the same in run F, and all nine separators do in run P. The cause is that above the header only a line that starts with a pipe refuses, and any other line passes in silence:

```python
# scripts/override-log-prefilter.py:145-146
            elif line.lstrip().startswith("|"):  # any table line, dated or not
                raise PrefilterError(f"{log_path}:{i + 1} is a row above the table header")
```

(excerpt ends :146; enclosing `read_rows()` continues to :154 — read)

This is the same shape the branch closed for the line under the header (Claim 13). The real log does not trigger it (no separators). It is narrow: it needs a separator on a comment or prose line above the header. A weaker neighbour: a row behind a separator on the header line itself is printed inside the header but not counted, beside `# no row reaches this diff by any rule`; the old script printed it as a row.

**Evidence:** `scripts/override-log-prefilter.py:135-146`, S/full.log, S/probe.log

---

## Claim 21c: "Only LF or CR LF ends a line of the log, so L<line> is the number `sed -n` counts"

**Location:** `scripts/override-log-prefilter.py:29-30`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number; for a CR LF log the printed row lacks the `\r` that `sed` shows, and `\r\r\n` keeps one `\r`.
**Legibility-target:** for-orchestrator-synthesis

Run F's fuzz made 400 logs with random in-row separators, NUL, `|---` text, separator-only lines and LF, CR LF or mixed ends, and compared each returned row with `sed -n Np`: `ok 400 refused 0 bad [] 0`.

**Evidence:** `scripts/override-log-prefilter.py:129-130`, S/full.log

---

## Claim 22: "the line under the header, nothing else on it"

**Location:** `scripts/override-log-prefilter.py:45`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `RULE_RE` as used with `fullmatch`; the pattern alone is not anchored, and it does not check the column count.
**Legibility-target:** for-orchestrator-synthesis

`if not RULE_RE.fullmatch(header[1]):` (`scripts/override-log-prefilter.py:142`) is the only use. In run P each of the nine separators plus a row on that line refuses.

**Evidence:** `scripts/override-log-prefilter.py:45`, `scripts/override-log-prefilter.py:142`, S/probe.log

---

## Claim 23: "newline="" keeps a lone \r; not splitlines(), as in diff_facts()"

**Location:** `scripts/override-log-prefilter.py:128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the read and the split; says nothing of the CR LF `replace` in the same expression.
**Legibility-target:** for-orchestrator-synthesis

Run P, `row-tail cr`, new: the row comes back as `'| 2026-01-01 | `a` | c\r|--- HIDDEN |'`. `diff_facts` uses `diff_text.split("\n")` (`scripts/override-log-prefilter.py:83`).

**Evidence:** `scripts/override-log-prefilter.py:83`, `scripts/override-log-prefilter.py:128-130`, S/probe.log

---

## Claim 24: "(through its pre-filter script, or in full when the script refuses)"

**Location:** `skills/code-review/SKILL.md:73-74`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the clause against Step 3.5's list of full-read cases; the case it names is right, and it does what the brief's criterion 5 asked for.
**Legibility-target:** for-author

Step 3.5 names more cases: read the log in full "when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary" (`skills/code-review/SKILL.md:175`), and it adds that "a missing installed copy fails the same way". A crash, a missing copy and a non-range scope are not refusals by the script. Precise version: "or in full where Step 3.5 says so", close to the reminder's "or the whole file where Step 3.5 says to read it in full" (`skills/code-review/SKILL.md:1383`).

**Evidence:** `skills/code-review/SKILL.md:73-74`, `skills/code-review/SKILL.md:175`, `skills/code-review/SKILL.md:1381-1383`

---

## Claim 25: the new bats comment ("A separator other than a newline does not end a row: the row prints whole, its tail included ...") and the six new test names

**Location:** `test/scripts/override-log-prefilter.bats:165-212`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each case asserts, passing on the branch, with five of six failing on the old script; no case covers a separator above the header (Claim 21b).
**Legibility-target:** for-orchestrator-synthesis

Run N: `ok 7` to `ok 12`. Run O: 7 to 11 fail at the assertion each name describes (Claim 16), and 12 passes on both.

**Evidence:** `test/scripts/override-log-prefilter.bats:165-212`, S/bats-new.log, S/bats-old.log

---

## Claim 26a: a30c6f42, "any other non-blank line that is not a dated row refuses", and "a row holding U+2028, a form feed or a lone carriage return lost its end, both with exit 0"

**Location:** commit a30c6f42
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message's unqualified wording; the behaviour it describes is right below the table header.
**Legibility-target:** for-author

(1) The refusal applies only below the header. Above it, only `elif line.lstrip().startswith("|"):` refuses (`scripts/override-log-prefilter.py:145`), so a non-table line passes in silence (Claim 21b), as does everything above `## Entries`. (2) A row lost its end at exit 0 only when the tail started `|---`. With the tail ` more tool.sh |` the old script exits 2, "is not a dated table row", and a tail that is itself a dated row was read as a second row (run F). Precise version: "any other non-blank line below the header", and "lost an end that starts `|---`".

**Evidence:** `scripts/override-log-prefilter.py:145-151`, S/full.log

---

## Claim 26b: a30c6f42, the rest: "A CR LF log still reads as an LF one", "Five of the six new bats cases fail on the old script", "Output is unchanged on five merged ranges", "a header with no |---| line under it now refuses too; the old script printed the first row in its place"

**Location:** commit a30c6f42
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four statements; the old script printed that first row in the separator's place and, when it matched, again as a labelled row.
**Legibility-target:** for-orchestrator-synthesis

See Claims 14, 16, 17 and 15, in that order, for the quoted output.

**Evidence:** S/probe.log, S/bats-old.log, S/ranges.log, S/full.log

---

## Claim 27: 9669ba52, "name the pre-filter fallback in the overview (rubric A2)"

**Location:** commit 9669ba52
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the commit did and the rubric row; the clause's completeness is Claim 24.
**Legibility-target:** for-orchestrator-synthesis

Rubric row A2 says the overview "omits Step 3.5's full-read fallback" (`docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:31`), and `skills/code-review/SKILL.md:74` now reads "or in full when the script refuses) and surface every".

**Evidence:** `skills/code-review/SKILL.md:73-74`, `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:31`

---

## Claim 28: c5fc0674's message: row 95's content, FP-214 "is the entry the guard-taint unit drafted", FP-215 "is this unit's own fix", and the `no` note

**Location:** commit c5fc0674
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message as a summary of the three records; the records' own claims are Claims 1 to 7.
**Legibility-target:** for-orchestrator-synthesis

Row 95 says the trailer "names the host run or records `no` with what will run it" (`docs/decisions/log.md:118`), where the brief's criterion 6 says "a gate merge entry, a release and a host test". FP-214 equals the draft (Claim 6).

**Evidence:** `docs/decisions/log.md:118`, `docs/failure-patterns.md:356-357`, `docs/working/briefs/2026-12-22-override-log-silent-skips.md`

---

## Claims Requiring Attention

### Incorrect
- **Claim 20a** (`docs/working/research-2026-12-22-override-log-silent-skips.md:91`): no copy of the script is installed (the image is 554c19a7, before 20ad388c), so "the old copy runs" is false; reviews read the log in full until the next release.
- **Claim 21b** (`scripts/override-log-prefilter.py:29`): a row behind an in-line separator on a non-table line above the header is unread at exit 0 with "no row reaches this diff"; the old script refused it. Close the gap, or narrow the sentence to lines below the header.

### Stale
- None.

### Mostly Accurate
- **Claim 10b** (`docs/working/research-2026-12-22-override-log-silent-skips.md:11`): the log has two `|---` lines (27 and 79); one is after `## Entries`.
- **Claim 21a** (`scripts/override-log-prefilter.py:25-28`): "above the header" means between `## Entries` and the header; the missing-heading and missing-header refusals are not named.
- **Claim 24** (`skills/code-review/SKILL.md:73-74`): Step 3.5 also reads in full for a non-range scope, a crash, a missing copy or a wrong first line.
- **Claim 26a** (commit a30c6f42): "any other non-blank line" is true only below the header, and a row lost its end only when the tail started `|---`.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report saved to docs/reviews/code-fact-check-report-2026-12-22-fix-override-log-silent-skips.md (in the worktree), in the skill's report format, with `**Commit:** c5fc0674` and `**Replication:** k=1 (loop pass, decision 031)` among its header fields.
- **Answered:** yes
- **Out of scope:** the live `bypassPermissions` run behind FP-214, and the installer and image build, were read, not run.
- **Escalate:** Claim 21b, because it is an H2 gap this branch opened, not only wording.
