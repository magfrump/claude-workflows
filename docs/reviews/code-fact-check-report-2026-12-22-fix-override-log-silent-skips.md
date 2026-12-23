# Code Fact-Check Report

**Commit:** d1551d1f
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-22-override-log-silent-skips
**Scope:** branch diff `main...d1551d1f` (fix/override-log-silent-skips) and its commit messages; merged from r1, r2 and r3, most severe verdict wins. Run labels in a claim are those of the replicate it is quoted from (its report has the run table).
**Checked:** 2026-12-22
**Total claims checked:** 22
**Summary:** 19 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

---

## Claim 1: Decision log row 95 (both files are host tools and gate code; a change needs a merge-gate entry, a release and a host test; the other three host tools are not gate code)

**Location:** `docs/decisions/log.md:118`
**Type:** Architectural / Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers list membership, the floor's refusal, the gate hook's answer when the commit is in the hook's own worktree, the two install paths, merge 6977b1a4 and Q-487 [1]; does not establish that the hook sees every such commit (its header says commits made in another checkout are not checked), nor that a comment-only change needs a host test (the row's second sentence exempts it).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers list membership, the regex and the floor's branch on it; does not establish what `--approved` does with the same paths." · r2: "Covers the source paths and what install.sh stages; does not establish a real install, or a session that runs a checkout's own `scripts/dev-cycle.sh`, which would source that checkout's copy." · r2: "Covers the merge and its first parent; does not establish which commit inside the branch added the pattern." · r2: "Covers a `git commit` in the hook's own worktree; does not establish commits made from another checkout, which the hook's header says it does not check (build loops commit that way)." · r3: "Covers every clause of row 95 against the code; does not establish that the live-verify hook sees a commit made from another checkout (its own header lists those gaps)."
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/cc-isolated.sh:217-218` has `echo "cc-exit-scan.sh"` and `echo "cc-gitdir.sh"` in `host_tool_files()`. `scripts/lib/dev-cycle-read.sh:1064` ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`; at 6977b1a4's first parent the pattern lacks that branch. Executed (E4): both match `GATE_CODE`, `cc-push.sh`, `cc-verify.sh` and `cc-first-open.sh` do not, and `floor` returns 0 for both with "the gate's own code, which lands only through a merge-gate- review entry". The hook refuses a code change with no trailer (exit 2: E4 for cc-exit-scan.sh, E5 for cc-gitdir.sh), and passes one with `Host-tool-tested: no` and a comment-only change. (E4 shows 141 for one refusal; that is my `head -1` closing the pipe, which is why E5 repeats it.)

`scripts/lib/git-exec-state.sh:16` loops over `"$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"` to check them and `:20` sources the scan, which sources the helper (`devcontainer-config/cc-exit-scan.sh:12`). `devcontainer-config/install.sh:121` lists both in `PAYLOAD` (the host copy), and `:512` extracts both into `claude-home/devcontainer-config` (the image copy). The archive holds `Q-487: [1]` (`docs/working/questions-archive.md:16313`).

**Evidence:** `devcontainer-config/cc-isolated.sh:216-222`, `scripts/lib/dev-cycle-read.sh:1054-1112`, `hooks/live-verify-gate.sh:124`, `hooks/live-verify-gate.sh:192-250`, `scripts/lib/git-exec-state.sh:13-21`, `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:512`, `$S/e2e.log`, `$S/hook.log`



---

## Claim 2: FP-214 is the entry the guard-taint unit drafted

**Location:** `docs/failure-patterns.md:356`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte identity with the draft, a free number on main and no duplicate FP number; does not re-verify the guard defect it describes.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the text match, unique numbers, vocabulary and FP-215's symptom; does not re-run the guard's failure behind FP-214." · r3: "Covers identity with the draft, a free and unique number, and vocabulary; does not re-verify the guard-hook defect the entry describes."
**Legibility-target:** for-orchestrator-synthesis

`cmp` of the entry against the draft at `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:51` printed `identical` (E4). Main holds no FP-214 or FP-215, and no FP number appears twice at HEAD (E4). `fail-open` and `fail-closed` are listed categories (`docs/failure-patterns.md:88` for the fix; `:60` for the cause).

**Evidence:** `docs/failure-patterns.md:356`, `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:51`, `$S/e2e.log`



---

## Claim 3: FP-215's symptom, cause and fix

**Location:** `docs/failure-patterns.md:357`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old script's cut at U+2028, form feed and lone CR, the skip below the header, exit 0, and the vocabulary; "anywhere" holds below the table header only (see Claim 6a).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the text match, unique numbers, vocabulary and FP-215's symptom; does not re-run the guard's failure behind FP-214." · r3: "Covers the old script below the table header; does not establish that every cut row lost its tail (only a tail starting `|---` was skipped)."
**Legibility-target:** for-orchestrator-synthesis

E1 (suite a30c6f42, script cd7435d0) shows each of the three rows printed only up to `a claim`, tagged `nopath`, with the tail absent. `delimiter-handling` is a listed cause: `docs/failure-patterns.md:76` reads `| 4 | `delimiter-handling` | a delimiter collided, was discarded downstream, or carried two meanings |`.

**Evidence:** `docs/failure-patterns.md:76`, `docs/failure-patterns.md:357`, `$S/suites.log`



---

## Claim 4: The five override-log rows dated 2026-12-22

**Location:** `docs/reviews/override-log.md:1179-1183`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each row says the script and the two commit messages do, and that the cited claim numbers exist; does not judge the Won't-Fix decisions.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the facts each row states about the code; does not judge the overrides." · r3: "Covers what each row says the script does and the claim or finding it cites; does not judge the Won't-Fix decisions."
**Legibility-target:** for-orchestrator-synthesis

- C2 (`:1179`): prose without `|` above the header is skipped, so the refusal holds below the header only; an in-row separator lost text in the old script only when the tail started `|---` (read_rows at cd7435d0 skipped only `line.startswith("|---")`).
- C3 (`:1180`): OLD answers `override-log.md:8 is a row above the table header`, so it saw the row and refused (E1, case 12).
- C4 (`:1181`): a `PR/ref` column gives `log.md:3 may hold a row above the table header`, exit 2 (E4); a `| --- |` line gives `is not the |---| line` (E3).
- C5 (`:1182`): a dated row added on a line above the heading is unseen with exit 0 (E3, places 1 and 2).
- C6 (`:1183`): every malformed line tried makes `read_rows` raise (the joined shape of Claim 14 excepted), and Step 3.5's `Scan: full read (<the stderr line...>)` carries the line number.

Claim 26a is in the pass-1 report at 78a24e95 (`:509`), and claims 19 and 14b are in the merged pass-2 report (`:465`, `:335`).

**Evidence:** `docs/reviews/override-log.md:1179-1183`, `scripts/override-log-prefilter.py:130-160`, `$S/suites.log`, `$S/fuzz.log`, `$S/e2e.log`



---

## Claim 5: The edited lines of the 2026-12-14 design doc (what exits 2, what is skipped, and the gap closed 2026-12-22)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `:65` and `:97` for a line that is not a row at all, the skipped prose above the header, and the old gap's description; does not establish that a line holding a dated row plus an undated one exits 2 (Claim 14, which the doc delegates to with "its header has the list").
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers a whole line that is not a dated row, the skipped lines above the header and the closed gap's description; does not establish "rather than dropping rows silently" for an undated or misdated row joined onto a dated line (Claim 14)." · r3: "Covers whole lines and the old gap as described; does not cover an undated row joined to the end of a dated one, which is read as one dated row (Claim 11b)." · r3: "Covers whole lines of the table; does not cover undated text joined to a dated row on one line (Claim 11b)."
**Legibility-target:** for-orchestrator-synthesis

An undated row on its own line, a later `|---` line, prose after the rows, a second heading and a second table all refuse (E3, E4). `scripts/override-log-prefilter.py:149` refuses above the header only on `elif "|" in line:`, so the `<!-- ... -->` comment is skipped. The old loss of `|---` lines and `|---` tails with exit 0 is reproduced in E1.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:65`, `docs/working/research-2026-12-14-override-log-prefilter.md:97`, `scripts/override-log-prefilter.py:140-157`, `$S/fuzz.log`, `$S/suites.log`



---

## Claim 6a: The old read_rows "skipped every line starting `|---`, wherever it stood"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:8`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old script's treatment of a `|---` line above and below the table header; does not affect the fix or any other sentence of the doc.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the log figures, the old reader's behaviour, the only-caller statement, the gotchas and each option's stated effect; does not establish that the Gotchas' list of gaps is complete (Claim 14 is one it does not name)." · r3: "Covers the log at cd7435d0 and both scripts; does not describe the log at the branch tip, which is 494,880 bytes and 1,104 rows because this branch appends five."
**Legibility-target:** for-author

True below the table header only. Above it the old script refused: at cd7435d0 the branch `elif line.lstrip().startswith("|"):  # any table line, dated or not` raises. Executed (E4), a `|---|` line between `## Entries` and the header gives `log.md:2 is a row above the table header`, exit 2. The precise wording is "every later line starting `|---`", as the 2026-12-14 doc says ("any line after the header").

**Evidence:** `docs/working/research-2026-12-22-override-log-silent-skips.md:8`, `$S/e2e.log`



---

## Claim 6b: The rest of that bullet (text mode turned a lone `\r` into a newline; `splitlines()` also splits at `\f`, `\v`, `\x1c`-`\x1e`, U+0085, U+2028, U+2029)

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox's Python and the script at cd7435d0; does not establish other Python versions.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the log figures, the old reader's behaviour, the only-caller statement, the gotchas and each option's stated effect; does not establish that the Gotchas' list of gaps is complete (Claim 14 is one it does not name)." · r3: "Covers the log at cd7435d0 and both scripts; does not describe the log at the branch tip, which is 494,880 bytes and 1,104 rows because this branch appends five."
**Legibility-target:** for-orchestrator-synthesis

Enumerating every code point gives `0xa 0xb 0xc 0xd 0x1c 0x1d 0x1e 0x85 0x2028 0x2029` (E3), which is the doc's set plus `\n` and `\r`. The removed lines were `with open(log_path, encoding="utf-8") as fh:` and `lines = fh.read().splitlines()` (cd7435d0, read_rows).

**Evidence:** `docs/working/research-2026-12-22-override-log-silent-skips.md:8`, `$S/fuzz.log`



---

## Claim 7: One caller (Step 3.5), `diff_facts` splits on `\n` only, and the real log's figures (492,567 bytes, 1,099 rows, no separators, one `|---` line after `## Entries`)

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:9-11`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log at cd7435d0 and callers outside `docs/` and `runs/`; at HEAD the log has grown to 494,880 bytes and 1,104 rows by this branch's own five rows, which the dated figure does not claim to cover.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the log figures, the old reader's behaviour, the only-caller statement, the gotchas and each option's stated effect; does not establish that the Gotchas' list of gaps is complete (Claim 14 is one it does not name)." · r3: "Covers the log at cd7435d0 and both scripts; does not describe the log at the branch tip, which is 494,880 bytes and 1,104 rows because this branch appends five."
**Legibility-target:** for-orchestrator-synthesis

E2 gives 492567 bytes, 1099 dated rows, 0 CR, no other separator, and `|---` lines at 27 and 79 with the heading at 69. The only files naming the script outside `docs/` and `runs/` are the script, its suite and `skills/code-review/SKILL.md` (paraphrased — no quote available because the claim covers absence of other grep hits). `scripts/override-log-prefilter.py:87` is `for line in diff_text.split("\n"):  # not splitlines(): \f or \r inside a line`.

**Evidence:** `scripts/override-log-prefilter.py:81-109`, `skills/code-review/SKILL.md:175`, `$S/ranges.log`



---

## Claim 8: Invariants and gotchas (every refusal exits 2 with empty stdout; the log is never written; the failure-pattern grep; the new gap a bare `\n` split would open; the trailing `\r`)

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:15-28`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal shapes in the suite and in E3 and E4, and the grep run at cd7435d0; does not cover a crash (exit 1), which the script header handles separately.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the log figures, the old reader's behaviour, the only-caller statement, the gotchas and each option's stated effect; does not establish that the Gotchas' list of gaps is complete (Claim 14 is one it does not name)." · r3: "Covers the log at cd7435d0 and both scripts; does not describe the log at the branch tip, which is 494,880 bytes and 1,104 rows because this branch appends five."
**Legibility-target:** for-orchestrator-synthesis

The suite's `refuses` helper asserts `[ "$status" -eq 2 ]` and `[ -z "$output" ]` (`test/scripts/override-log-prefilter.bats:131-137`) and passes at HEAD (E1). The golden case compares the log's `git hash-object` before and after. The grep at cd7435d0 returns only FP-059 (thousands separators), so no entry named `splitlines`. OLD on a rule line holding `\f| 2026-02-02 ...` printed that row (`L5 branch`, E4), so the row was read before; the a30c6f42 script missed the ones above the header with exit 0 (E1, case 12).

**Evidence:** `test/scripts/override-log-prefilter.bats:131-137`, `scripts/override-log-prefilter.py:132-134`, `$S/suites.log`, `$S/e2e.log`



---

## Claim 9: The CR LF options table and the two one-line notes

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:34-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour stated for option A, for option C's mechanism, for the missing rule line and for two dated rows on one line; does not cover the ranking (rationale), nor a second row whose first cell is not a `YYYY-MM-DD` date (Claim 14).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the log figures, the old reader's behaviour, the only-caller statement, the gotchas and each option's stated effect; does not establish that the Gotchas' list of gaps is complete (Claim 14 is one it does not name)." · r3: "Covers the behaviour each row and note states; does not rate the choice of option A."
**Legibility-target:** for-orchestrator-synthesis

A CR LF log gives the same rows and line numbers (E1, last case; E3 `[9, 10]`). For option C, `if "## Entries" not in lines:` (`scripts/override-log-prefilter.py:137`) tests whole lines, so `## Entries\r` fails with the heading message; E3's `\r\r\n` log shows exactly that. With no rule line OLD printed the first row as the separator, unlabelled, and then again with its label (E4). Two dated rows with no newline between them: OLD exits 0 with `0 of 1 rows`, NEW refuses (E4).

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `$S/e2e.log`, `$S/fuzz.log`, `$S/suites.log`



---

## Claim 10: How the old code was shown to fail (cases 7 to 11, the results table, the repeat recipe)

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:52-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcomes at the named commits, reproduced with `bats` directly; does not establish the order in which the author wrote the cases.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers both tables, the "To repeat" recipe and "At the branch tip more cases fail"; does not establish output identity on ranges not listed." · r3: "Covers the suites at a30c6f42 and at the tip run against cd7435d0's script; does not establish the order in which the author first wrote the cases."
**Legibility-target:** for-orchestrator-synthesis

With a30c6f42's suite (12 cases) and the cd7435d0 script, cases 7 to 11 fail and the other seven pass (E1). The details match: rows cut and tagged `nopath`; `L25` for the file's line 24; `8 of 12 rows` with exit 0 and the hidden line absent. The CR LF case passes. With HEAD's suite, cases 6 to 13 fail, which is the doc's "more cases fail": one reworded message (6) and the added refusals (12, 13).

**Evidence:** `test/scripts/override-log-prefilter.bats:167-235`, `$S/suites.log`



---

## Claim 11: Output on the real log is identical for five merged ranges, with the row counts given

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:66-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the HEAD script against cd7435d0's on the log at cd7435d0 for these five ranges; does not establish identity on every range (the reader returns the same header and rows for this log, so none is expected to differ).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers both tables, the "To repeat" recipe and "At the branch tip more cases fail"; does not establish output identity on ranges not listed." · r3: "Covers the tip script against cd7435d0's on the cd7435d0 log, and the probe in this sandbox; does not establish what the next release will contain."
**Legibility-target:** for-orchestrator-synthesis

E2: 547, 391, 109, 184 and 91 of 1099 for 6977b1a4, 20ad388c, 209ecfdb, 411fa72c and 54f4eb4c. All ten runs exit 0 with empty stderr, and `cmp` reports each pair identical. The merges carry the branch names in the table. NEW also exits 0 on the log at HEAD (360 of 1104 rows).

**Evidence:** `docs/working/research-2026-12-22-override-log-silent-skips.md:66-76`, `$S/ranges.log`



---

## Claim 12: "The two records" and "Verification"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:80-85`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the checks listed for row 95, FP-214 and FP-215, and the confinement probe in this container; does not establish that the full test suite passes.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the image, release, probe and trigger statements as of 2026-12-22; does not establish when Q-495's release is built." · r3: "Covers the tip script against cd7435d0's on the cd7435d0 log, and the probe in this sandbox; does not establish what the next release will contain."
**Legibility-target:** for-orchestrator-synthesis

The row 95 and FP-214 checks are Claims 1 and 2. "Made twice in one script (R6, then A1)" matches `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:22` ("The diff was split with `str.splitlines()` in text mode") and its A1 row at `:30`. The probe exits 3, and its first line is the one quoted (E4).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:22`, `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:30`, `scripts/confine-tests.sh`, `$S/e2e.log`



---

## Claim 13: "For the dev cycle" (roadmap items, A1's revisit trigger, today's image has no copy, Q-495, today's log triggers no gap)

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:89-91`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container's installed scripts and the records as of 2026-12-22; does not establish when the release is built.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the image, release, probe and trigger statements as of 2026-12-22; does not establish when Q-495's release is built." · r3: "Covers the tip script against cd7435d0's on the cd7435d0 log, and the probe in this sandbox; does not establish what the next release will contain."
**Legibility-target:** for-orchestrator-synthesis

Both roadmap items exist (`docs/roadmap.md:53-54`). The A1 row's trigger reads "revisit when that unit is dispatched" (`docs/reviews/override-log.md:1161`). The installed directory `/opt/claude-workflows/scripts` holds no `override-log-prefilter.py`, and running it exits 2 (E4), which Step 3.5 turns into a full read. Q-495 is open and names the release with the 2026-12-21 merges (`docs/working/questions.md:41`). The log holds no in-line separator and no stray `|---` line below the header (E2), and NEW finds no two-row line in it.

**Evidence:** `docs/roadmap.md:53-54`, `docs/reviews/override-log.md:1161`, `docs/working/questions.md:38-53`, `$S/e2e.log`, `$S/ranges.log`



---

## Claim 14: script header: exit 2 on "any later non-blank line that is not one dated row"; "An unread table row below `## Entries` is never \"no rows\""

**Location:** `scripts/override-log-prefilter.py:28-30`
**Type:** Invariant / Error-handling
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a line holding a dated row plus a second row whose date cell is not `YYYY-MM-DD`; does not refute the claim for a second row with a well-formed date, or for any row alone on its line, both of which refuse in every case tried.
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r1: "Covers all ten `splitlines()` separators plus eight other joiners, placed before and after every line of a log, with a `YYYY-MM-DD` second row: below the heading each one refuses or stands as its own row; does not hold for a second row on the same line whose first cell is not a `YYYY-MM-DD` date." · r3: "Covers every refusal in the list; the last item does not hold for a line that starts with a dated row and also carries a second row whose date cell is missing or not `YYYY-MM-DD`." · r3: "Covers every `splitlines()` separator at every place below the heading; does not hold for one shape, a second row with a missing or non-ISO date joined to the end of a dated row."
**Legibility-target:** for-author

The two-row test counts well-formed date cells only:

```python
# scripts/override-log-prefilter.py:152-157
            if not ROW_RE.match(line):  # a row it cannot date, it might drop wrongly
                raise PrefilterError(
                    f"{log_path}:{i + 1} is not a dated table row; read the log in full")
            if len(DATED_RE.findall(line)) > 1:  # judged as one row, it would hide the second
                raise PrefilterError(f"{log_path}:{i + 1} may hold two rows; read the log in full")
            rows.append((i + 1, line))
```
(excerpt ends :157; enclosing read_rows() continues to :160 — read)

`DATED_RE` needs `\d{4}-\d\d-\d\d` between pipes (`:46`). A second row dated `2026-1-1`, `2026/02/02`, `**2026-02-02**` or `2026-02-02 (b)`, or with an empty or undated first cell, is not counted, so the line is judged as one row by the first row's PR ref. E5: first row's PR ref `other`, second row dated `2026-2-1` with PR ref `feat/x`, run with `--branch feat/x`, joined by `\f`:

```
# override-log-prefilter: 0 of 1 rows (log 199 bytes, rows below 74 bytes); range main...HEAD, ...
# no row reaches this diff by any rule
  rc=0
```

The same row with a well-formed date on its own line prints as `L6 branch`. A missing newline or a space as the joiner gives the same silent result (E4). For an in-line separator joiner this is a change from the old script, which refused: `l.md:6 is not a dated table row; read the log in full`, rc=2. For a missing newline the old script lost it too.

Reach: it takes two slips in one place (a join and a malformed first cell), and only a second row reached solely by `branch` or `nopath` is lost, since the other rules match text anywhere on the line. Today's log does not trigger it in any run made here, and 0 of its lines hold two date cells. Confidence is Medium for how much that narrow reach should weigh; the behaviour itself is reproduced.

No other shape tried lost a row below the heading unseen. The grid of 12 joiners (every `str.splitlines()` separator but `\n` and `\r\n`, plus `\r\r\n`, nothing and a space) at 6 lines, before and after, 144 logs, had one exit-0 loss, a row above the `## Entries` heading (settled row C5). A second heading, a second table, a row with leading blanks and prose after the rows all refuse; no final newline and whitespace-only lines read correctly.

**Evidence:** `scripts/override-log-prefilter.py:41`, `scripts/override-log-prefilter.py:46`, `scripts/override-log-prefilter.py:130-160`, `$S/more.txt`, `$S/probe/head.txt`, `$S/probe/cd7435d0.txt`



---

## Claim 15: "Only LF or CR LF ends a line of the log, so L<line> is the number `sed -n` counts"

**Location:** `scripts/override-log-prefilter.py:30-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows holding `\r`, `\f`, U+2028 and U+0085, `\r\r\n`, CR LF, blank lines and no final newline; the printed text of a CR LF row lacks its `\r`, so the line number matches `sed` while the bytes differ by that `\r`.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers bad arguments or range, a failed git, an empty diff, an unreadable log, no heading, no header, a `|` between them, no |---| line, and line numbers; does not cover the last list item (Claim 14)." · r3: "Covers all `splitlines()` separators, `\r\r\n`, `\n\r` and a missing final newline; does not establish numbering under a `sed` other than this image's."
**Legibility-target:** for-orchestrator-synthesis

`scripts/override-log-prefilter.py:134` is `lines = fh.read().replace("\r\n", "\n").split("\n")`, and `:157` appends `(i + 1, line)`. In E3 each row of a log holding `\r\r\f`, U+2028 and U+0085 equals `sed -n <L>p` (`sed match True [9, 10, 12]`). The suite's line-number case passes at HEAD (E1).

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `$S/fuzz.log`, `$S/suites.log`



---

## Claim 16: "The table header and the line under it, with nothing else on either."

**Location:** `scripts/override-log-prefilter.py:47`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `HEADER_RE` and `RULE_RE` admit; does not affect a dated row, or any text with a digit, a backtick or an in-line separator, on the header line, all of which refuse.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers "nothing else on either" for any text with a digit, backtick, slash or in-line separator, and each message's line number; HEADER_RE still accepts further cells made only of letters and spaces, which are printed with the header, so nothing goes unread there." · r3: "Covers what the regexes accept and that each message names the right line; does not establish that extra letters-only text on the header line refuses (it is accepted, and printed as part of the header), nor that a message names the true cause (rubric C4, settled)."
**Legibility-target:** for-author

`HEADER_RE = re.compile(r"\| Date \|[A-Za-z |]*")` (`:48`) admits any further cells made of letters and spaces, so a header line ending `| Reason || undated | other | hidden | x | y | r |` is accepted with rc=0 (E5). The text is printed as part of the header, so it is not hidden, only not counted. The research doc has the precise form: "the header line may hold only letters, spaces and `|`". `RULE_RE` admits only `|`, `-`, `:` and spaces after its `|---`.

**Evidence:** `scripts/override-log-prefilter.py:47-49`, `$S/more.txt`



---

## Claim 17: The overview's new clause ("or in full when the script fails or the scope is not a git range")

**Location:** `skills/code-review/SKILL.md:73-74`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with Step 3.5, and that a refusal and a missing copy both exit non-zero; does not establish that an orchestrator follows it.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement with Step 3.5; does not establish that an agent follows it." · r3: "Covers agreement with Step 3.5; does not spell out Step 3.5's third case (a first output line that is not the summary), which "fails" has to stand for."
**Legibility-target:** for-orchestrator-synthesis

Step 3.5 says to read in full "when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary" (`skills/code-review/SKILL.md:175`, the step's opening paragraph below that heading). "Fails" covers the last two. A missing copy exits 2 (E4).

**Evidence:** `skills/code-review/SKILL.md:73-74`, `skills/code-review/SKILL.md:175`, `$S/e2e.log`



---

## Claim 18: The bats comments, and that each new case fails on the older script and passes at HEAD

**Location:** `test/scripts/override-log-prefilter.bats:165-235`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each new case at the commits the brief names; the CR LF case passes on every version, as the records say, so it pins kept behaviour rather than a fix.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the eight new cases and the one reworded message; does not establish coverage of a second row without a well-formed date (Claim 14)." · r3: "Covers all eight new cases; does not show a silent skip for case 12 on cd7435d0, whose script also refused (the case fails there on line number and wording), and case 14 passes on the old script by design."
**Legibility-target:** for-orchestrator-synthesis

E1: all 14 cases pass at HEAD. Cases 7 to 11 fail at cd7435d0. Case 12 fails at a30c6f42 with `exit 0, want 2`. Case 13 fails at 78a24e95 the same way. At cd7435d0 case 13 stops at its first joiner (`\f`), where the old script read both rows; the missing-newline shape was run separately and exits 0 with `0 of 1 rows` (E4). The comment "Only the branch rule reaches the second row, and it reads the first row's PR ref" (`:220`) holds: OLD tags the split second row `branch` alone.

**Evidence:** `test/scripts/override-log-prefilter.bats:165-235`, `$S/suites.log`, `$S/e2e.log`



---

## Claim 19: The commit messages of 9669ba52, c5fc0674, 78a24e95, 10a7c481, 2e3d53d9 and d1551d1f, and the size lines

**Location:** commits 9669ba52, c5fc0674, 78a24e95, 10a7c481, 2e3d53d9, d1551d1f (about `scripts/override-log-prefilter.py:148`)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated contents, row counts and sizes; the two already-settled messages (a30c6f42, f1d02740) were not re-judged beyond f1d02740's size line.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers these two sentences and the note on a missing |---| line; does not re-judge the message's two sentences already settled by override-log row C2." · r2: "Covers the sizes, "any | between ## Entries and the header now refuses" and "a second date cell on a line now refuses"; does not establish 10a7c481's broader subject line, "refuse a log line that holds two rows", for a second row without a well-formed date cell (Claim 14), nor f1d02740's sentence settled by row C3." · r2: "Covers what each message says was added or changed; does not re-judge the pass 1 and 2 reports those commits carry." · r3: "Covers their checkable statements; does not re-raise a30c6f42 and f1d02740 (settled rows), and 10a7c481's subject, "refuse a log line that holds two rows", is Verified only as its body narrows it: "A second date cell on a line now refuses"."
**Legibility-target:** for-orchestrator-synthesis

Lines added plus removed outside `docs/` against main are 99 at f1d02740 and 113 at 10a7c481, matching both `Size:` lines (paraphrased — no quote available because the figures are sums over `git diff --numstat`). 2e3d53d9 adds 4 lines to the override log, and its rubric lists no new red and A4 to A6 as fixed. a30c6f42's suite has 12 `@test` lines (E2). The line d1551d1f replaced read "a line after it that is neither blank, a dated row nor a `|---` line, exits 2", which did still allow a later `|---` line.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-fix-override-log-silent-skips.md:12-33`, `docs/working/research-2026-12-14-override-log-prefilter.md:65`, `$S/ranges.log`



---

## Claim 20: "in-line separators on or above the table header make the script exit 2"

**Submitted by:** security-reviewer
**Location:** `scripts/override-log-prefilter.py:142-150`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a dated row behind any `splitlines()` separator on any line from `## Entries` through the `|---|` line; does not cover lines above the heading (skipped, rubric C5), nor a separator followed by text with no `|`, which is prose and is skipped.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers a table row joined by an in-line separator to the header line or to a line between `## Entries` and it, for all nine non-newline separators; does not establish a refusal for a separator in pipe-free text there, or for text above the heading, both of which are skipped (row C5)." · r3: "Covers a dated row behind each of `\r`, `\v`, `\f`, `\x1c`, `\x1d`, `\x1e`, U+0085, U+2028 and U+2029 on the heading, a comment line, a blank line, the header line and the `|---|` line; does not hold for a separator followed by text without `|` above the table (skipped), or for anything above `## Entries` (not read; rubric C5)."
**Legibility-target:** for-orchestrator-synthesis

E3 places 3 to 8 all refuse for `\v`, `\f`, `\x1c`, `\x1d`, `\x1e`, U+0085, U+2028, U+2029 and `\r`, with the row before or after the line's own text. The suite's case 12 runs `\f`, `\r` and U+2028 through the script and checks exit 2 (E1).

**Evidence:** `scripts/override-log-prefilter.py:142-150`, `$S/fuzz.log`, `$S/suites.log`



---

## Claim 21: "HEADER_RE and RULE_RE fail in linear time on a near-miss line"

**Submitted by:** performance-reviewer
**Location:** `scripts/override-log-prefilter.py:48-49`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers near-miss inputs of 200,000, 400,000 and 800,000 repeats for both patterns, and five shapes for DATED_RE; does not prove a bound for DATED_RE on every input.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers near-miss lines up to 1,000,000 characters, and `DATED_RE` on pipe runs, date runs and blank runs; does not cover the older patterns (`PATH_RE`, `NAME_RES`)." · r3: "Covers near-miss lines of 100,000 to 800,000 characters, and `DATED_RE` on five hostile shapes; does not cover `PATH_RE` or the other regexes, which this branch does not change."
**Legibility-target:** for-orchestrator-synthesis

Each pattern is a literal prefix and one character class with `*`, so a failed `fullmatch` backs off once over the run. Times at n, 2n, 4n (E3): HEADER_RE 0.0027, 0.0050, 0.0097 s; RULE_RE 0.0033, 0.0068, 0.0173 s. DATED_RE's slowest shape (repeated near-miss dates) took 0.0193, 0.0360, 0.0699 s, also linear, and `findall` over every line of the HEAD log took about 0.001 s.

**Evidence:** `scripts/override-log-prefilter.py:46-49`, `$S/fuzz.log`



---

## Claims Requiring Attention

### Incorrect
- **Claim 14** (`scripts/override-log-prefilter.py:28-30`): script header: exit 2 on "any later non-blank line that is not one dated row"; "An unread table row below `## Entries` is never \"no rows\""

### Stale
- None.

### Mostly Accurate
- **Claim 6a** (`docs/working/research-2026-12-22-override-log-silent-skips.md:8`): The old read_rows "skipped every line starting `|---`, wherever it stood"
- **Claim 16** (`scripts/override-log-prefilter.py:47`): "The table header and the line under it, with nothing else on either."

### Unverifiable
- None.

## Escalations

None raised by any replicate.

## Verdict stability

22 clusters; 19 where every reporting replicate agreed, 3 where they did not (agreement 86%):

- Claim 6a: r1=Mostly accurate · r2=Verified · r3=Verified
- Claim 14: r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate
- Claim 16: r1=Verified · r2=Mostly accurate · r3=Verified
