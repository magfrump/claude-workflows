Commit: d1551d1f

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-override-log-silent-skips (branch fix/override-log-silent-skips)
**Commit:** d1551d1f
**Scope:** changed comments, docs, records and commit messages of `main...HEAD` (pass 3, replicate r1)
**Checked:** 2026-12-22
**Total claims checked:** 22
**Summary:** 20 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Execution provenance, cited below by ID. `$S` is `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/p3r1`; `OLD` is the script at cd7435d0, `NEW` at d1551d1f. Raw output was kept in scratch because this pass may write only this report.

| ID | Command | Working directory | Exit | Time (-08:00) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 300 bats test/scripts/override-log-prefilter.bats` for six suite/script commit pairs | `$S/clone` | 0 for HEAD/HEAD and a30c6f42/a30c6f42; 1 for the four pairs with an older script | 2026-12-22T17:01:00 | `$S/suites.log` |
| E2 | `bash ranges.sh $S` (OLD and NEW on five merged ranges, `cmp`, log counts) | script run from `$S/r`; its commands run in the worktree | each script run 0 | 2026-12-22T17:02:20 | `$S/ranges.log` |
| E3 | `timeout 200 python3 fuzz.py $S` (18 joiners at 11 places, before and after each line; date forms; odd logs; regex cost) | `$S/f` | 0 | 2026-12-22T17:02:23 | `$S/fuzz.log` |
| E4 | `timeout 200 bash e2e.sh $S` (end-to-end script runs, gate hook, floor, FP-214 compare, confinement probe) | script run from `$S/e`; it uses scratch repos there and the worktree | per case, in the log | 2026-12-22T17:03:37 | `$S/e2e.log` |
| E5 | `bash hooks/live-verify-gate.sh` on a staged code change to cc-gitdir.sh | `$S/e/hk` | 2 | 2026-12-22T17:03:51 | `$S/hook.log` |

No claim matches an entry of `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: Decision log row 95 (both files are host tools and gate code; a change needs a merge-gate entry, a release and a host test; the other three host tools are not gate code)

**Location:** `docs/decisions/log.md:118`
**Type:** Architectural / Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers list membership, the floor's refusal, the gate hook's answer when the commit is in the hook's own worktree, the two install paths, merge 6977b1a4 and Q-487 [1]; does not establish that the hook sees every such commit (its header says commits made in another checkout are not checked), nor that a comment-only change needs a host test (the row's second sentence exempts it).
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
**Legibility-target:** for-orchestrator-synthesis

Both roadmap items exist (`docs/roadmap.md:53-54`). The A1 row's trigger reads "revisit when that unit is dispatched" (`docs/reviews/override-log.md:1161`). The installed directory `/opt/claude-workflows/scripts` holds no `override-log-prefilter.py`, and running it exits 2 (E4), which Step 3.5 turns into a full read. Q-495 is open and names the release with the 2026-12-21 merges (`docs/working/questions.md:41`). The log holds no in-line separator and no stray `|---` line below the header (E2), and NEW finds no two-row line in it.

**Evidence:** `docs/roadmap.md:53-54`, `docs/reviews/override-log.md:1161`, `docs/working/questions.md:38-53`, `$S/e2e.log`, `$S/ranges.log`

---

## Claim 14: The header's exit-2 list ("any later non-blank line that is not one dated row") and "An unread table row below `## Entries` is never 'no rows'"

**Location:** `scripts/override-log-prefilter.py:25-30`
**Type:** Invariant / Error-handling
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers all ten `splitlines()` separators plus eight other joiners, placed before and after every line of a log, with a `YYYY-MM-DD` second row: below the heading each one refuses or stands as its own row; does not hold for a second row on the same line whose first cell is not a `YYYY-MM-DD` date.
**Legibility-target:** for-author

Every listed refusal happens (E3, E4). One shape is missing from the guarantee. A second row is recognised only by its date cell: `if len(DATED_RE.findall(line)) > 1:` (`scripts/override-log-prefilter.py:155`), with `DATED_RE = re.compile(r"\|\s*\d{4}-\d\d-\d\d\s*(?=\|)")` (`:46`). So a dated row followed on the same line by an undated or oddly dated row passes as one row and is judged by the first row's PR ref:

```
| 2026-01-01 | `other` | `else/a.sh` || 2026-1-1 | `feat/x` | `else/v.sh` |
```

On branch `feat/x` this prints `0 of 1 rows` and `# no row reaches this diff by any rule`, exit 0 (E4). The same second row on its own line refuses. Forms that pass when joined: `2026-1-1`, `2026/02/02`, `02-02-2026`, `undated`, a bold or backticked date, `2026-02-02 (am.)`, `2026-02-02T10:00` (E3). With a missing newline the old script did the same. With an in-line separator (`\f`) the old script refused, so for that joiner this branch turns a refusal into exit 0.

Why not Incorrect: the line is not wholly unread. The path, mention, ident and commit rules scan all of it, and a second row naming the changed file does print the line (E4). Only `branch` and `nopath` miss, and it takes two slips on one line (a malformed date and a lost newline). All 1,104 rows of today's log are properly dated. A reader who takes "never" literally would call this Incorrect; it is the residue of rubric row A4, narrowed to malformed dates.

Precise version: the list's last item is "any later non-blank line that does not start as a dated row, or holds a second `YYYY-MM-DD` cell". A row above the heading is outside the claim's words and settled (rubric C5). In E3, `\r\r\n` after a row placed before the heading is that same case.

**Evidence:** `scripts/override-log-prefilter.py:25-30`, `scripts/override-log-prefilter.py:45-46`, `scripts/override-log-prefilter.py:151-157`, `scripts/override-log-prefilter.py:176`, `$S/e2e.log`, `$S/fuzz.log`

---

## Claim 15: "Only LF or CR LF ends a line of the log, so L<line> is the number `sed -n` counts"

**Location:** `scripts/override-log-prefilter.py:30-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows holding `\r`, `\f`, U+2028 and U+0085, `\r\r\n`, CR LF, blank lines and no final newline; the printed text of a CR LF row lacks its `\r`, so the line number matches `sed` while the bytes differ by that `\r`.
**Legibility-target:** for-orchestrator-synthesis

`scripts/override-log-prefilter.py:134` is `lines = fh.read().replace("\r\n", "\n").split("\n")`, and `:157` appends `(i + 1, line)`. In E3 each row of a log holding `\r\r\f`, U+2028 and U+0085 equals `sed -n <L>p` (`sed match True [9, 10, 12]`). The suite's line-number case passes at HEAD (E1).

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `$S/fuzz.log`, `$S/suites.log`

---

## Claim 16: The comments on DATED_RE, HEADER_RE, RULE_RE and in read_rows, and the three new error messages

**Location:** `scripts/override-log-prefilter.py:46-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "nothing else on either" for any text with a digit, backtick, slash or in-line separator, and each message's line number; HEADER_RE still accepts further cells made only of letters and spaces, which are printed with the header, so nothing goes unread there.
**Legibility-target:** for-orchestrator-synthesis

`HEADER_RE = re.compile(r"\| Date \|[A-Za-z |]*")` and `RULE_RE = re.compile(r"\|---[-|: ]*")` are used with `fullmatch` (`:143`, `:146`). Any of the 18 joiners followed by a dated row on either line refuses (E3, places 7 and 8). The messages are hedged where the test is broad ("may hold a row above the table header", "may hold two rows"), and each names the right line, including one past the end when the header is the last line. A single row with a bare date in a later cell also refuses under "may hold two rows"; that costs a full read and loses nothing.

**Evidence:** `scripts/override-log-prefilter.py:46-49`, `scripts/override-log-prefilter.py:132-156`, `$S/fuzz.log`

---

## Claim 17: The overview's new clause ("or in full when the script fails or the scope is not a git range")

**Location:** `skills/code-review/SKILL.md:73-74`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with Step 3.5, and that a refusal and a missing copy both exit non-zero; does not establish that an orchestrator follows it.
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
**Legibility-target:** for-orchestrator-synthesis

E1: all 14 cases pass at HEAD. Cases 7 to 11 fail at cd7435d0. Case 12 fails at a30c6f42 with `exit 0, want 2`. Case 13 fails at 78a24e95 the same way. At cd7435d0 case 13 stops at its first joiner (`\f`), where the old script read both rows; the missing-newline shape was run separately and exits 0 with `0 of 1 rows` (E4). The comment "Only the branch rule reaches the second row, and it reads the first row's PR ref" (`:220`) holds: OLD tags the split second row `branch` alone.

**Evidence:** `test/scripts/override-log-prefilter.bats:165-235`, `$S/suites.log`, `$S/e2e.log`

---

## Claim 19: The commit messages of 9669ba52, c5fc0674, 78a24e95, 10a7c481, 2e3d53d9 and d1551d1f, and the size lines

**Location:** commits 9669ba52, c5fc0674, 78a24e95, 10a7c481, 2e3d53d9, d1551d1f
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated contents, row counts and sizes; the two already-settled messages (a30c6f42, f1d02740) were not re-judged beyond f1d02740's size line.
**Legibility-target:** for-orchestrator-synthesis

Lines added plus removed outside `docs/` against main are 99 at f1d02740 and 113 at 10a7c481, matching both `Size:` lines (paraphrased — no quote available because the figures are sums over `git diff --numstat`). 2e3d53d9 adds 4 lines to the override log, and its rubric lists no new red and A4 to A6 as fixed. a30c6f42's suite has 12 `@test` lines (E2). The line d1551d1f replaced read "a line after it that is neither blank, a dated row nor a `|---` line, exits 2", which did still allow a later `|---` line.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-fix-override-log-silent-skips.md:12-33`, `docs/working/research-2026-12-14-override-log-prefilter.md:65`, `$S/ranges.log`

---

## Submitted Claims

## Claim 20: "in-line separators on or above the table header make the script exit 2"

**Submitted by:** security-reviewer
**Location:** `scripts/override-log-prefilter.py:142-150`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a dated row behind any `splitlines()` separator on any line from `## Entries` through the `|---|` line; does not cover lines above the heading (skipped, rubric C5), nor a separator followed by text with no `|`, which is prose and is skipped.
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
**Legibility-target:** for-orchestrator-synthesis

Each pattern is a literal prefix and one character class with `*`, so a failed `fullmatch` backs off once over the run. Times at n, 2n, 4n (E3): HEADER_RE 0.0027, 0.0050, 0.0097 s; RULE_RE 0.0033, 0.0068, 0.0173 s. DATED_RE's slowest shape (repeated near-miss dates) took 0.0193, 0.0360, 0.0699 s, also linear, and `findall` over every line of the HEAD log took about 0.001 s.

**Evidence:** `scripts/override-log-prefilter.py:46-49`, `$S/fuzz.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 6a** (`docs/working/research-2026-12-22-override-log-silent-skips.md:8`): "wherever it stood" is true only below the table header; above it the old script refused. Say "every later line starting `|---`".
- **Claim 14** (`scripts/override-log-prefilter.py:25-30`): a dated row joined on one line to an undated or oddly dated row exits 0 and is judged by the first row's PR ref only. Either narrow the header's words ("or holds a second `YYYY-MM-DD` cell") or refuse that shape too.

### Unverifiable
None.

## Goal-Alignment Note

- Success criterion: "a report in the code-fact-check skill's report format saved to the output path your prompt names."
- Answered: yes
- Out of scope: the review-loop records under `docs/reviews/` other than the five override rows; the two commit messages already settled; whether the full suite passes
- Escalate: Claim 14, for the orchestrator to tier (the residue of rubric row A4; with an in-line separator the old script refused what this branch accepts)
