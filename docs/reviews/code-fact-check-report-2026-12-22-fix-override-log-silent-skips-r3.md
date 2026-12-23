Commit: d1551d1f

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-override-log-silent-skips
**Commit:** d1551d1f
**Scope:** branch diff `main...HEAD` (fix/override-log-silent-skips), pass 3, replicate r3
**Checked:** 2026-12-22
**Total claims checked:** 19
**Summary:** 17 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

**Executed runs.** This pass may write only this file in the worktree, so scripts and raw outputs are in the scratch directory `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/p3r3` (`$S` below). Each script was started from `$S`; each exited 0 (the exit codes of the commands inside are in its output). Claims cite a run by its letter.

| Run | Command | Time (-08:00) | Raw output |
|---|---|---|---|
| L | `bash logs.sh > logs.out` (runs in the worktree) | 2026-12-22T17:00:35 | `$S/logs.out` |
| T | `bash tests.sh > tests.out` (runs `scripts/run-tests.sh test/scripts/override-log-prefilter.bats` in the clone `$S/clone`) | 2026-12-22T17:00:41 | `$S/tests.out`, `$S/t-<suite>-<script>.log` |
| D | `bash demo.sh` (runs in the scratch repo `$S/demo`) | 2026-12-22T17:02:08 | `$S/demo.out` |
| M | `bash misc.sh > misc.out` (worktree and scratch repos) | 2026-12-22T17:02:59 | `$S/misc.out` |
| N | `bash misc2.sh > misc2.out` (worktree and scratch repos) | 2026-12-22T17:03:35 | `$S/misc2.out` |
| P | `python3 perf.py > perf.out` | 2026-12-22T17:03:36 | `$S/perf.out` |
| A | `python3 attack2.py > attack.out` | 2026-12-22T17:03:36 | `$S/attack.out` |

A sentence that reports a run's result without a code quote is paraphrased — no quote available because the evidence is that run's output file, not source.

---

## Claim 1: "`devcontainer-config/cc-exit-scan.sh` and `devcontainer-config/cc-gitdir.sh` are both host tools (row 71) and the merge gate's own code, so a change to either needs a merge-gate entry the owner answers, a release, and a host test"

**Location:** `docs/decisions/log.md:118`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every clause of row 95 against the code; does not establish that the live-verify hook sees a commit made from another checkout (its own header lists those gaps).
**Legibility-target:** for-author

- Host tools: `host_tool_files()` prints `echo "cc-exit-scan.sh"` and `echo "cc-gitdir.sh"` (`devcontainer-config/cc-isolated.sh:217-218`).
- Gate code: the list ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$` (`scripts/lib/dev-cycle-read.sh:1064`), and `floor` refuses on it: `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate` (`scripts/lib/dev-cycle-read.sh:1096`; excerpt, enclosing `floor()` read whole). Run M: the pattern matches these two and not `cc-push.sh`, `cc-verify.sh` or `cc-first-open.sh`. The list at 6977b1a4's first parent lacks them.
- Trailer: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|...` (`hooks/live-verify-gate.sh:124`). Run N: a code change to either file exits 2 without the trailer and 0 with `Host-tool-tested: no - later`; a comment-only change exits 0.
- Section 7c: `for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"; do` then `source "$GES_SCAN"` (`scripts/lib/git-exec-state.sh:16-20`), and the scan sources the helper (`devcontainer-config/cc-exit-scan.sh:12`).
- Same install: both are in `PAYLOAD=(...)` (`devcontainer-config/install.sh:121`) and are extracted into `claude-home/devcontainer-config` (`devcontainer-config/install.sh:512`).
- Q-487's answer line is `Q-487: [1]` (`docs/working/questions-archive.md:16313`).

**Evidence:** `docs/decisions/log.md:94`, `devcontainer-config/cc-isolated.sh:216-222`, `scripts/lib/dev-cycle-read.sh:1055-1112`, `hooks/live-verify-gate.sh:113-265`, `$S/misc.out`, `$S/misc2.out`

---

## Claim 2: "**FP-214** 2026-12-15 symptom:guard-hook-stat-of-the-taint-marker-raised-permissionerror-..."

**Location:** `docs/failure-patterns.md:356`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers identity with the draft, a free and unique number, and vocabulary; does not re-verify the guard-hook defect the entry describes.
**Legibility-target:** for-author

Run N: the entry equals the draft at `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:51` character for character. Run M: no FP number repeats, and main holds neither FP-214 nor FP-215. `cause:fail-open fix:fail-closed` is an existing pair, as in FP-070.

**Evidence:** `docs/failure-patterns.md:356`, `$S/misc.out`, `$S/misc2.out`

---

## Claim 3: "**FP-215** ... python-splitlines-cut-a-log-row-at-an-in-row-U+2028-form-feed-or-lone-carriage-return-and-a-skip-meant-for-the-table-separator-line-matched-anywhere-so-the-rest-went-unread-with-exit-0"

**Location:** `docs/failure-patterns.md:357`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old script below the table header; does not establish that every cut row lost its tail (only a tail starting `|---` was skipped).
**Legibility-target:** for-author

Run T, cd7435d0's script: for each of the three separators the row printed as ``L23 nopath | 2026-02-01 | `m` | a claim`` with its tail gone, at exit 0. `cause:delimiter-handling` is an existing category (FP-080, FP-101).

**Evidence:** `docs/failure-patterns.md:357`, `$S/t-a30c6f42-cd7435d0.log`

---

## Claim 4: the five override-log rows dated 2026-12-22 (rubric C2 to C6)

**Location:** `docs/reviews/override-log.md:1179-1183`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each row says the script does and the claim or finding it cites; does not judge the Won't-Fix decisions.
**Legibility-target:** for-author

- C2 and C6: the undated-line refusal, `if not ROW_RE.match(line):` (`scripts/override-log-prefilter.py:152`), stands in the branch reached only after the header, and any one refusal ends the run.
- C3 (run T): the old script on a row hidden above the header printed `override-log.md:8 is a row above the table header`, so it refused.
- C4 (run M): `PR/ref` gives `log.md:3 may hold a row above the table header`; `| --- |` gives `log.md:4 is not the |---| line under the table header`.
- C5: rows placed above `## Entries` were skipped at exit 0 in the first sweep (paraphrased — no quote available because `attack2.py` filters them out of `$S/attack.out`; `python3 attack.py` in `$S` prints them).
- The cited claim and finding numbers exist in the pass 1 and pass 2 reports.

**Evidence:** `docs/reviews/override-log.md:1179-1183`, `$S/misc.out`, `$S/t-d1551d1f-cd7435d0.log`

---

## Claim 5: "A line the script cannot read as a row exits 2 (its header has the list) ... Lines without a `|` above the table header ... are skipped. Gap closed 2026-12-22 ..."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whole lines and the old gap as described; does not cover an undated row joined to the end of a dated one, which is read as one dated row (Claim 11b).
**Legibility-target:** for-author

Above the header only `elif "|" in line:` raises (`scripts/override-log-prefilter.py:149`; excerpt, enclosing `read_rows()` continues to :160, read), so other lines pass. The old code at cd7435d0 had `lines = fh.read().splitlines()` and `elif line.strip() and not line.startswith("|---"):`, as the doc says. Run A found no other accepted unreadable line below the heading.

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `$S/attack.out`

---

## Claim 6: "an empty diff, an unreadable log or an undated line in the table exits 2, never "0 rows" (a line starting `|---` after the header was an exception until 2026-12-22: the closed gap above)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whole lines of the table; does not cover undated text joined to a dated row on one line (Claim 11b).
**Legibility-target:** for-author

Run T: bats cases 5, 6 and 11 pin these refusals and pass at HEAD. Case 11 on cd7435d0's script gave exit 0 and `8 of 12 rows`, which is the former exception.

**Evidence:** `test/scripts/override-log-prefilter.bats:138-161`, `$S/tests.out`

---

## Claim 7: "What exists", "Invariants", "Prior art" and "Gotchas" (old text mode and the `splitlines()` set; the only caller; 492,567 bytes, 1,099 rows, no `\r` or other separator, one `|---` line after `## Entries`)

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:8-28`
**Type:** Behavioral / Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log at cd7435d0 and both scripts; does not describe the log at the branch tip, which is 494,880 bytes and 1,104 rows because this branch appends five.
**Legibility-target:** for-author

- Run L: `bytes 492567 CR 0`, every other separator 0, `rows 1099`; `|---` lines at 27 and 79, with `## Entries` at 69 and the header at 78.
- Run M: outside `docs/`, only `skills/code-review/SKILL.md` and the bats suite name the script. Main's `docs/failure-patterns.md` has no `splitlines`.
- `diff_facts` splits with `for line in diff_text.split("\n"):` (`scripts/override-log-prefilter.py:87`).
- The gap the Gotchas name is real (run M): a rule line holding `\f| 2026-01-01 ...` had its row read by the old script (`L5 nopath`) and is refused now.

**Evidence:** `docs/working/research-2026-12-22-override-log-silent-skips.md:8-28`, `$S/logs.out`, `$S/misc.out`

---

## Claim 8: the CR LF options table and the one-line notes

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:36-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour each row and note states; does not rate the choice of option A.
**Legibility-target:** for-author

- Option A (run T): bats case 14 passes on the old and the new script. Option C: `if "## Entries" not in lines:` (`scripts/override-log-prefilter.py:137`) would not match `## Entries\r`.
- Missing rule line (run D): the old script printed the row standing there unlabelled, in the separator's place.
- Two dated rows joined by a missing newline (run D): the old script gave `0 of 1 rows` at exit 0; the new one `log.md:5 may hold two rows; read the log in full`, exit 2.

**Evidence:** `docs/working/research-2026-12-22-override-log-silent-skips.md:36-48`, `$S/demo.out`, `$S/tests.out`

---

## Claim 9: "Cases 7 to 11 failed and the rest passed", its table, and "To repeat ... at a30c6f42 ... At the branch tip more cases fail with it"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:52-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suites at a30c6f42 and at the tip run against cd7435d0's script; does not establish the order in which the author first wrote the cases.
**Legibility-target:** for-author

Run T, a30c6f42's suite on cd7435d0's script: 7 to 11 `not ok`, 1 to 6 and 12 `ok`. The details match: tag `nopath`, `L25` for the file's line 24, and `8 of 12 rows` with the stray line absent. The tip's suite fails 6, 12 and 13 as well.

**Evidence:** `$S/tests.out`, `$S/t-a30c6f42-cd7435d0.log`, `$S/t-d1551d1f-cd7435d0.log`

---

## Claim 10: the five merged ranges, the two records, the confinement probe and "For the dev cycle"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:66-91`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tip script against cd7435d0's on the cd7435d0 log, and the probe in this sandbox; does not establish what the next release will contain.
**Legibility-target:** for-author

- Run L: 547, 391, 109, 184 and 91 of 1099 rows; all five byte-identical, every exit 0, stderr 0 bytes. `main...HEAD` on the tip's log is identical too.
- `scripts/confine-tests.sh --probe` printed the quoted first line and exited 3 (paraphrased — no quote available because that run's output was read in the session and not saved to `$S`).
- The A1 override row says `revisit when that unit is dispatched` (`docs/reviews/override-log.md:1161`), so its trigger is met. Both roadmap items exist (`docs/roadmap.md:53-54`).
- No copy of the script is installed in this image, as the doc says; 20ad388c, which brought the script, merged on 2026-12-21.

**Evidence:** `$S/logs.out`, `docs/reviews/override-log.md:1161`, `docs/roadmap.md:53-54`

---

## Claim 11a: "Exit 2 (... any later non-blank line that is not one dated row)"

**Location:** `scripts/override-log-prefilter.py:25-29`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every refusal in the list; the last item does not hold for a line that starts with a dated row and also carries a second row whose date cell is missing or not `YYYY-MM-DD`.
**Legibility-target:** for-author

Every other listed condition exits 2. The last is checked by `if len(DATED_RE.findall(line)) > 1:` (`scripts/override-log-prefilter.py:155`; excerpt, enclosing `read_rows()` continues to :160, read), which counts only `|`-bounded `YYYY-MM-DD` cells. This line is not one dated row, yet it is accepted (run D):

```
| 2026-01-01 | `a` | `else/a.sh` | x | y | r1 || 2026-1-1 | `feat/x` | `else/h.sh` | x | y | r9 |
```

Precise version: "any later non-blank line that does not start with a dated row, or that holds a second `YYYY-MM-DD` date cell".

**Evidence:** `scripts/override-log-prefilter.py:46`, `scripts/override-log-prefilter.py:151-157`, `$S/demo.out`

---

## Claim 11b: "An unread table row below `## Entries` is never "no rows""

**Location:** `scripts/override-log-prefilter.py:29-30`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers every `splitlines()` separator at every place below the heading; does not hold for one shape, a second row with a missing or non-ISO date joined to the end of a dated row.
**Legibility-target:** for-author

With branch `feat/x` under review, the line in Claim 11a gave this at exit 0 (run D), though its second row's PR ref is that branch:

```
# override-log-prefilter: 0 of 1 rows (log 170 bytes, rows below 60 bytes); ...
# no row reaches this diff by any rule
```

An `undated` second row gave the same. `row_tags` takes the PR ref from the first row only: `if branch and len(cells) > 2 and cells[2].strip().strip("`") == branch:` (`scripts/override-log-prefilter.py:176`; excerpt, enclosing `row_tags()` continues to :182, read). The path, ident, mention and commit rules still search the whole line, so only a second row reached by `branch` or `nopath` alone is lost. The same row on its own line is refused.

It takes two slips at once: a lost newline or in-line separator, and a malformed date. The log at cd7435d0 holds no such line: five of its rows have more than seven unescaped `|`, and each is one row with a `|` in its text (`python3 $S/odd.py`). In run A (19 joiners, 8 date forms, every line, both sides, with and without a final newline) this was the only gap below the heading; an ISO-dated second row always refused.

On the rating: the mechanism is right and the exception is narrow, hence Mostly accurate at medium confidence. Read strictly, "never" is false, and pass 2 rated the ISO-dated form of this same gap (rubric A4) Incorrect. Precise version: add "unless it is joined to a dated row and has no `YYYY-MM-DD` date cell of its own".

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `scripts/override-log-prefilter.py:163-182`, `$S/attack.out`, `$S/demo.out`

---

## Claim 12: "Only LF or CR LF ends a line of the log, so L<line> is the number `sed -n` counts"

**Location:** `scripts/override-log-prefilter.py:30-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all `splitlines()` separators, `\r\r\n`, `\n\r` and a missing final newline; does not establish numbering under a `sed` other than this image's.
**Legibility-target:** for-author

The split is `lines = fh.read().replace("\r\n", "\n").split("\n")` on a file opened with `newline=""` (`scripts/override-log-prefilter.py:133-134`). Run A asserted for every returned row that its number indexes the same text in the file split on LF bytes; no assertion failed. Bats case 10 checks one row with `sed` itself and passes (run T).

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `$S/attack.out`, `$S/tests.out`

---

## Claim 13: the comments on `DATED_RE`, `HEADER_RE`, `RULE_RE`, the split and the refusal branches, and the error messages

**Location:** `scripts/override-log-prefilter.py:46-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the regexes accept and that each message names the right line; does not establish that extra letters-only text on the header line refuses (it is accepted, and printed as part of the header), nor that a message names the true cause (rubric C4, settled).
**Legibility-target:** for-author

`HEADER_RE = re.compile(r"\| Date \|[A-Za-z |]*")` and `RULE_RE = re.compile(r"\|---[-|: ]*")` (`scripts/override-log-prefilter.py:48-49`) are used with `fullmatch`, so a date, a backtick or a separator on either line fails them. `DATED_RE` ends in the lookahead `(?=\|)` (`scripts/override-log-prefilter.py:46`), so adjacent date cells both count.

**Evidence:** `scripts/override-log-prefilter.py:46-49`, `scripts/override-log-prefilter.py:130-160`, `$S/misc2.out`

---

## Claim 14: "(through its pre-filter script, or in full when the script fails or the scope is not a git range)"

**Location:** `skills/code-review/SKILL.md:73-74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 3.5; does not spell out Step 3.5's third case (a first output line that is not the summary), which "fails" has to stand for.
**Legibility-target:** for-author

Step 3.5 reads the log in full "when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary" (`skills/code-review/SKILL.md:175`).

**Evidence:** `skills/code-review/SKILL.md:73-74`, `skills/code-review/SKILL.md:173-175`

---

## Claim 15: the bats comments, and that each new case fails on the script it targets and passes at HEAD

**Location:** `test/scripts/override-log-prefilter.bats:165-235`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all eight new cases; does not show a silent skip for case 12 on cd7435d0, whose script also refused (the case fails there on line number and wording), and case 14 passes on the old script by design.
**Legibility-target:** for-author

Run T, the tip's suite: at HEAD 14 of 14 `ok`; on cd7435d0's script 6 to 13 fail; on a30c6f42's 6, 12 and 13; on 78a24e95's only 13, with `exit 0, want 2 ... 8 of 12 rows` and row 19 absent. That bears out the comment `# Only the branch rule reaches the second row, and it reads the first row's PR ref.` (`test/scripts/override-log-prefilter.bats:220`).

On cd7435d0 case 13 stops at its first joiner, the form feed, which that script read as two rows. Its missing-newline form was therefore run alone (run D): `0 of 1 rows`, exit 0, as the research doc says.

**Evidence:** `test/scripts/override-log-prefilter.bats:165-235`, `$S/tests.out`, `$S/demo.out`

---

## Claim 16: the commit messages of 9669ba52, c5fc0674, 78a24e95, 10a7c481, 2e3d53d9 and d1551d1f

**Location:** `git log main..HEAD`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers their checkable statements; does not re-raise a30c6f42 and f1d02740 (settled rows), and 10a7c481's subject, "refuse a log line that holds two rows", is Verified only as its body narrows it: "A second date cell on a line now refuses".
**Legibility-target:** for-author

Run M: 10a7c481's "113 code lines" is the numstat sum outside `docs/`, 25+11+2+1+73+1. d1551d1f removed "nor a `|---` line" from the 2026-12-14 doc, and a30c6f42's suite is the 12-case one. 2e3d53d9 adds four override rows and 78a24e95 one (paraphrased — no quote available because those counts were read in the session from `git show`, not saved to `$S`).

**Evidence:** `$S/misc.out`, `$S/tests.out`

---

## Submitted Claims

## Claim 17: "in-line separators on or above the table header make the script exit 2"

**Submitted by:** security-reviewer
**Location:** `scripts/override-log-prefilter.py:143-150`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a dated row behind each of `\r`, `\v`, `\f`, `\x1c`, `\x1d`, `\x1e`, U+0085, U+2028 and U+2029 on the heading, a comment line, a blank line, the header line and the `|---|` line; does not hold for a separator followed by text without `|` above the table (skipped), or for anything above `## Entries` (not read; rubric C5).
**Legibility-target:** for-orchestrator-synthesis

Run N: 45 logs through `main()`, all exit 2 with empty stdout. The refusing branch above the header is `elif "|" in line:` (`scripts/override-log-prefilter.py:149`; excerpt, enclosing `read_rows()` continues to :160, read).

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `$S/misc2.out`

---

## Claim 18: "HEADER_RE and RULE_RE fail in linear time on a near-miss line"

**Submitted by:** performance-reviewer
**Location:** `scripts/override-log-prefilter.py:48-49`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers near-miss lines of 100,000 to 800,000 characters, and `DATED_RE` on five hostile shapes; does not cover `PATH_RE` or the other regexes, which this branch does not change.
**Legibility-target:** for-orchestrator-synthesis

Run P, at 100k, 200k, 400k and 800k characters:

| Regex and input | ms |
|---|---|
| `HEADER_RE` near miss | 1.11, 1.8, 4.0, 7.34 |
| `RULE_RE` near miss | 0.76, 1.74, 3.05, 7.05 |
| `DATED_RE`, all pipes | 3.03, 6.02, 12.0, 24.6 |
| `DATED_RE`, one blank run | 1.71, 3.38, 6.85, 12.81 |

Each of `HEADER_RE` and `RULE_RE` has one unnested repeat (`scripts/override-log-prefilter.py:48-49`, quoted in Claim 13). An earlier run of the same script took about 1.4 ms for `DATED_RE` over the whole real log and about 5.4 ms for `read_rows`.

**Evidence:** `scripts/override-log-prefilter.py:46-49`, `$S/perf.out`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 11a** (`scripts/override-log-prefilter.py:25-29`): the exit-2 list says any line that is not one dated row refuses; a dated row with an undated or non-ISO-dated row joined to it is accepted.
  - Severity: Low · Confidence: High · Legibility-target: for-author
  - Evidence: `scripts/override-log-prefilter.py:155`: `if len(DATED_RE.findall(line)) > 1:  # judged as one row, it would hide the second`
- **Claim 11b** (`scripts/override-log-prefilter.py:29-30`): "never "no rows"" fails for that same line, which printed `# no row reaches this diff by any rule` at exit 0. Narrow the sentence, or refuse the line.
  - Severity: Low · Confidence: Medium · Legibility-target: for-author
  - Evidence: `scripts/override-log-prefilter.py:176`: ``if branch and len(cells) > 2 and cells[2].strip().strip("`") == branch:``

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check skill's report format saved to the output path your prompt names.
- **Answered:** yes
- **Out of scope:** the messages of a30c6f42 and f1d02740 (settled rows); the loop's own reports and rubric under `docs/reviews/`.
- **Escalate:** Claims 11a and 11b are one residue of rubric A4. The orchestrator decides whether a malformed date joined to a dated row is worth another change or a settled row.
