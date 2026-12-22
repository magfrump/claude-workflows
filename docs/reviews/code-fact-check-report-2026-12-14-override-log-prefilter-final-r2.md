Commit: 3a725bde
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-14-override-log-prefilter (branch feat/override-log-prefilter)
**Scope:** full branch, `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...3a725bde`. That covers the script, its bats file, SKILL.md Step 3.5, references/rubric.md, the golden rubric fixture, the research doc, the branch rubric `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md`, and the messages of all six commits. The other review reports under docs/reviews are records and were not checked.
**Replication:** k=3 replicate (final pass)
**Checked:** 2026-12-14 (probes ran 2026-12-15T00:38Z to 00:45Z UTC)
**Total claims checked:** 53
**Summary:** 40 verified, 5 mostly accurate, 1 stale, 3 incorrect, 4 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`): I compared every claim against its 8 entries. The miscounts below (Claims 21b and 45a) look like the logged "count claimed in a commit or doc does not match" family (for example, "mode1-equiv 33 claimed in commit 37c5ea9"). They are miscounts, not fabricated symbols, so they do not qualify for the log.

Execution provenance: every executed claim below ran with cwd `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter` unless it says otherwise. Captured output is under `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-override-log-prefilter/fcf2/logs/`, called `LOGS/` below. Old script versions were extracted with `git show <sha>:scripts/override-log-prefilter.py` to `…/fcf2/pf-<sha-prefix>.py`. The scratch probes ran in throwaway repos under `…/fcf2/` (`cfgrepo`, `clone`, `hh`, `t-<sha>`). No probe is still running.

---

## Claim 1: "new bats case \"binary files and both sides of a rename count as changed paths\" fails on 7f10210e and passes after"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:17`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's bats file run against the scripts of 7f10210e, 437f11fe and 5789b3ff. Does not establish that the case would fail against every possible earlier parse.
**Legibility-target:** for-orchestrator-synthesis

Command: `cd …/fcf2/t-<v> && timeout 300 bats test/scripts/override-log-prefilter.bats`. Each `t-<v>` holds HEAD's bats file and `test/lib/hermetic-env.bash`, plus that version's script. Ran about 2026-12-15T00:40Z. Results: on 7f10210e, `not ok 4 binary files and both sides of a rename count as changed paths` (exit 1), failing at `test/scripts/override-log-prefilter.bats:124`. On 437f11fe and 5789b3ff, `ok 4`.

**Evidence:** `test/scripts/override-log-prefilter.bats:117-125`, `LOGS/bats-on-7f10.txt`, `LOGS/bats-on-437.txt`, `LOGS/bats-on-5789.txt`

---

## Claim 2: "Fixed in 5789b3ff: content diff passes `--src-prefix=a/ --dst-prefix=b/ --no-textconv`; the golden test runs under `diff.noprefix=true` (fails on 437f11fe)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:18`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the flags at HEAD and the golden case failing on 437f11fe and passing on 5789b3ff and HEAD. Does not establish that every diff config is neutralized (see Claim 30).
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:197-198
        diff = git(["diff", "--no-color", "--no-ext-diff", "--no-textconv", "-M",
                    "--src-prefix=a/", "--dst-prefix=b/", args.rng, "--"], top)
```
The golden case runs under `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=diff.noprefix GIT_CONFIG_VALUE_0=true` (`test/scripts/override-log-prefilter.bats:73-74`). Against 437f11fe it fails with "rows differ", and the output is missing `L14 ident` (`LOGS/bats-on-437.txt`). It passes on 5789b3ff and at HEAD (`LOGS/bats-head.txt`, run 2026-12-15T00:38:48Z, exit 0, 6/6 ok).

**Evidence:** `scripts/override-log-prefilter.py:196-198`, `test/scripts/override-log-prefilter.bats:72-74`, `LOGS/bats-on-437.txt`, `LOGS/bats-head.txt`

---

## Claim 3: Status cells for A6, A7, A8, A9 and A12 ("Fixed", "5789b3ff refuses it (exit 2) with a bats case", "calls `~/.claude/scripts/override-log-prefilter.py` (the root-owned image copy)", "a range without `..` is now refused with a bats case", "SKILL.md `<rule>` vs `<rules>`")

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:31-34`, `:37`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each fix being present and tested at HEAD. Does not establish that the installed copy exists today: it does not, and that is the documented fallback.
**Legibility-target:** for-orchestrator-synthesis

- A6: `raise PrefilterError(f"{log_path}:{i + 1} is a row above the table header")` (`scripts/override-log-prefilter.py:140`). The case `refuses "d.md:2 is a row above the table header"` (`test/scripts/override-log-prefilter.bats:157-158`) passes at HEAD and fails on 437f11fe (`LOGS/bats-on-437.txt`, `not ok 6`).
- A7: SKILL.md:173 says ``python3 ~/.claude/scripts/override-log-prefilter.py --range <scope>``. `ls -ld ~/.claude/scripts` shows `-> /opt/claude-workflows/scripts`, and `ls -ld /opt/claude-workflows/scripts` shows `dr-xr-xr-x root root`.
- A8: SKILL.md:173 says "its first output line is not its `# override-log-prefilter:` summary (do not pipe it or drop its stderr…".
- A9: `test/skills/code-review/rubric-current-format.md:48` reads `Scan: pre-filter, 41 of 1052 rows`. `bats test/skills/code-review-format.bats test/skills/code-review-format-contract.bats test/skills/code-review-assurance-contract.bats` exited 0 with 60 ok (2026-12-15T00:42:11Z, `LOGS/bats-code-review.txt`).
- A12: `if args.rng.startswith("-") or ".." not in args.rng:` (`scripts/override-log-prefilter.py:187`), with the case `refuses "is not A..B or A...B" --range HEAD~1` (`test/scripts/override-log-prefilter.bats:143`). SKILL.md:173 uses `L<line> <rules>`.

**Evidence:** `scripts/override-log-prefilter.py:139-140`, `:187`, `skills/code-review/SKILL.md:173`, `test/skills/code-review/rubric-current-format.md:48`, `LOGS/bats-head.txt`, `LOGS/bats-code-review.txt`

---

## Claim 4a: "One `[\w-]+` token set per row, the same match; a `scripts/` directory move now finishes in seconds"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:35`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one real move (`git mv scripts tools` on a clone of 3a725bde: 76 changed paths, the real 1,052-row log). Does not establish timings on other machines or for other large diffs.
**Legibility-target:** for-orchestrator-synthesis

Command, in `…/fcf2/clone` on branch `mv` (3a725bde plus one commit that moves `scripts/` to `tools/`): `timeout 600 python3 …/pf-<v>.py --range HEAD~1...HEAD --log <worktree>/docs/reviews/override-log.md`. Ran 2026-12-15T00:39:52Z. HEAD's script took 0.2 s, exit 0, 304 of 1052 rows. 5789b3ff's script took 43.3 s, exit 0, 654 of 1052 rows. 5789b3ff's content diff gave 864 identifiers. For "the same match", see Claim 33.

**Evidence:** `scripts/override-log-prefilter.py:162`, `LOGS/move.txt`, `LOGS/move-head.txt`, `LOGS/move-5789.txt`

---

## Claim 4b: "past Python's 512-pattern cache, 520 idents took 45 s and an 8,000-ident diff timed out"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:35`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 512 cache size and one comparable timing. Does not establish the specific 520-ident and 8,000-ident cases, which are not named anywhere in the repo.
**Legibility-target:** for-orchestrator-synthesis

`python3 -c "import re; print(re._MAXCACHE)"` printed `512`. My one comparable case (864 identifiers) took 43.3 s on the old code (Claim 4a), which fits the order of magnitude. The 520-ident and 8,000-ident inputs are not recorded, so I could not rerun them. Verifying this needs the inputs the performance review used.

**Evidence:** `LOGS/move.txt`, `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md`

---

## Claim 5: C3 "`--help` exit 0 and an unexpected error's exit 1 were undocumented … Fixed (documented)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:47`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script header at 437f11fe, 5789b3ff and HEAD. Does not establish whether the text was dropped on purpose.
**Legibility-target:** for-author

The fix was in 437f11fe's header, line 31: `"no rows" (FP-070, FP-120). --help exits 0; an unexpected error exits 1.` (from `git show 437f11fe:scripts/override-log-prefilter.py | grep -n help`). 5789b3ff rewrote that paragraph, and at HEAD the header ends at `Unread input is never "no rows" (FP-070, FP-120).` (`scripts/override-log-prefilter.py:28`). Neither `--help` nor exit 1 appears in the header any more. The code still returns 0 on `--help` (`if exc.code == 0:  # --help` / `return 0`, `scripts/override-log-prefilter.py:182-183`). An uncaught exception still exits 1, because Python sets that status (paraphrased — no quote available because the claim is about the absence of a handler: `main` catches only `SystemExit` and `PrefilterError`). The cell should say the documentation was removed again in 5789b3ff, or the sentence should be restored.

**Evidence:** `scripts/override-log-prefilter.py:25-29`, `:179-185`, `git show 437f11fe:scripts/override-log-prefilter.py` line 31

---

## Claim 6: C7 "the content diff uses `-M`; changed paths keep `--no-renames`", C10 "`--help` printed one line with the placeholder `RNG`: Fixed", C11 "Fixed: `--no-textconv`"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:51`, `:54`, `:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the flags and their effect in my probes. Does not establish C11's wider aim, that diff config no longer changes what the script reads (Claim 30 refutes that).
**Legibility-target:** for-orchestrator-synthesis

The `-M` and `--no-renames` lines are at `scripts/override-log-prefilter.py:194` and `:197`. Under `--help` the script prints 35 lines, starting `usage: pf-head.py [-h] --range RANGE [--log LOG] [--branch BRANCH]`, and exits 0 (`LOGS/help.txt`). Textconv: in `…/fcf2/cfgrepo`, `.gitattributes` holds `*.sh diff=x`, and with `diff.x.textconv="sh -c 'echo hidden' --"` a plain `git diff main...HEAD` drops from 3 hunks to 1. The script's output under that config is byte-identical to the baseline (md5 a248dae2) (`LOGS/cfgprobe.txt`, 2026-12-15T00:41:01Z, `timeout 300 bash …/fcf2/cfgprobe.sh …/fcf2`, exit 0).

**Evidence:** `scripts/override-log-prefilter.py:174-176`, `:193-198`, `LOGS/help.txt`, `LOGS/cfgprobe.txt`

---

## Claim 7: "Scan: pre-filter, 326 of 1052 rows" and the overrides cited at log lines 101 and 876

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:61-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count, and the two cited rows being among the rows printed. Does not establish that those two are the only rows that apply.
**Legibility-target:** for-orchestrator-synthesis

`timeout 300 python3 …/pf-7f10.py --range ec0556357c5f899e3a90b0b3120805c1e119889f...7f10210e --branch feat/override-log-prefilter --log docs/reviews/override-log.md` printed `# override-log-prefilter: 326 of 1052 rows (log 469397 bytes, rows below 162531 bytes)`, exit 0. HEAD's script gives the same output. The printed rows include `L101 path,mention | 2026-09-28 | \`review/q087\`` and `L876 path,mention | 2026-10-15 | \`fix/q160-iteration-cap\``.

**Evidence:** `docs/reviews/override-log.md:101`, `:876`, `LOGS/m-self7f10-7f10.txt`, `LOGS/m-self7f10-head.txt`

---

## Claim 8: "No contextual critic matched (tests changed with the source; under 10 files and 500 lines; …)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:72`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the line count at the pass-2 head 437f11fe under three counting methods. Does not establish which count the orchestrator meant.
**Legibility-target:** for-author

SKILL.md's trigger row reads "Large diff: >10 files changed OR >500 added/removed lines (check via `git diff --stat`)" (`skills/code-review/SKILL.md:224`). At 437f11fe the counts are:
- `git diff --shortstat ec05…...437f11fe`: 7 files, 1640+/3-.
- The same without `docs/reviews`: 5 files, 523+/3- (526 lines).
- pr-prep step 1a's count, which leaves out `docs/`: 396.

So the claim holds only under step 1a's count, not under the `git diff --stat` check the trigger names. The line should say which count it used.

**Evidence:** `skills/code-review/SKILL.md:224`, `workflows/pr-prep.md:91`

---

## Claim 9: "Default branch at ec055635; the log is 469,397 bytes, 1,052 rows, read whole at `skills/code-review/SKILL.md:173`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:3`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log as it stands at base and at HEAD (the branch does not change it), and base SKILL.md line 173. Does not establish later growth of the log.
**Legibility-target:** for-orchestrator-synthesis

`wc -c docs/reviews/override-log.md` gives `469397`. `read_rows` counts `rows 1052` (`LOGS/counts.txt`). Base SKILL.md line 173 reads "Read `docs/reviews/override-log.md` in full **before** rendering any findings." Line 73 and the Important Reminders bullet at :1330 ("must be read on every run") also check out (research doc :18).

**Evidence:** `docs/reviews/override-log.md`, `LOGS/counts.txt`, `git show ec055635:skills/code-review/SKILL.md` lines 73, 173, 1330

---

## Claim 10: roadmap "line 54 … eight token-saving Ideas filed 2026-12-09 (lines 142-149; the roadmap's intro line says seven)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line numbers and the count. Does not establish the overlap analysis that follows.
**Legibility-target:** for-orchestrator-synthesis

`docs/roadmap.md:54` reads `- **Agent: pre-filter the override log instead of reading it whole** (filed 2026-12-14, triage A6)`. Lines 142-149 are eight bullets, each tagged "(owner, 2026-12-09, token brainstorm)". Line 140 begins "Seven token-saving Ideas, filed 2026-12-09".

**Evidence:** `docs/roadmap.md:54`, `:140-149`

---

## Claim 11: "1,052 dated rows … not strictly reverse-chronological (2026-11-26 rows at the top, 2026-12-09 at the bottom). 16 rows have more than six cells … (11 escaped, 5 bare) … Three rows hold no path-like token at all; 405 more name no path outside their PR ref"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's log, using the script's own `PATH_RE` and `read_rows`. Does not establish counts for other versions of the log.
**Legibility-target:** for-orchestrator-synthesis

`timeout 60 python3 -I …/fcf2/counts.py <script> <log>` printed `no path token 3`, `pr-ref-only 405 bytes 157830`, `>6 cells (raw split) 16`, ` with escaped 11`, ` bare-only 5` (exit 0, about 2026-12-15T00:40Z). `grep -n '^| 20'` shows `80:| 2026-11-26` first and `1131:| 2026-12-09` last.

**Evidence:** `LOGS/counts.txt`, `docs/reviews/override-log.md:80`, `:1131`

---

## Claim 12: Invariants: the log is never written (bats case "golden: each rule keeps its row and drops the rest; the log is unchanged"); `test/skills/code-review-assurance-contract.bats:235` still passes; `test/skills/code-review-format.bats` still checks rows or the sentinel

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:25-27`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named tests passing at HEAD and the script having no write call. Does not establish anything about the model's own appends during a run.
**Legibility-target:** for-orchestrator-synthesis

The golden case checks `[ "$(git hash-object docs/reviews/override-log.md)" = "$before" ]` (`test/scripts/override-log-prefilter.bats:76`). The script opens the log only with `open(log_path, encoding="utf-8")`, which is read mode (`scripts/override-log-prefilter.py:127`). Line 235 sits in the case "Accepted-immutable is a valid override verdict and is marked machine-written" (`test/skills/code-review-assurance-contract.bats:230-237`). All three code-review suites passed, 60 ok, exit 0 (`LOGS/bats-code-review.txt`).

**Evidence:** `test/scripts/override-log-prefilter.bats:69-96`, `scripts/override-log-prefilter.py:125-130`, `LOGS/bats-head.txt`, `LOGS/bats-code-review.txt`

---

## Claim 13: Recall-check figures: "16 of the 30 citations … are rows from September or October", "8 of 30 citations were reached only by the other rules", "29 of 30 cited rows", "median 33.5%, mean 31.2%, range 11.3% to 51.9%", "31 citations, 30 counted", "Eight of them only by `mention`, `ident` or `subsystem`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43-46`, `:78`, `:82-84`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the parts I could check: the 11.3% minimum matches the 7cbad4ec measurement (Claim 15), the c62c12bc case's 49.1% sits inside the range, and the one miss (Claim 17). Does not establish the per-citation tallies, the median or the mean.
**Legibility-target:** for-orchestrator-synthesis

The doc itself says "Scratch inputs (cases list, outputs) were in the session scratchpad" (research doc :88). The 14-rubric case list and the keyword matching per citation are not committed, so I cannot reproduce the tallies. Re-running the c62c12bc merge with the log as that branch left it gave 221,816 of 451,811 bytes (49.1%, `LOGS/m-c62-branchlog.txt`). Verifying the rest needs the committed case list (rubric C6 already tracks this).

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:88`, `LOGS/measure.txt`, `LOGS/m-c62-branchlog.txt`

---

## Claim 14: "`ident`: … git's default rule: the nearest line above the hunk that starts with a letter, `_` or `$` … this repo sets no diff driver … Plain lowercase words are dropped: `land`, `check` and `names` … each matched 36 to 116 rows"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:56`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's default funcname rule, this repo's `.gitattributes`, and the whole-word row counts. Does not establish behavior under a configured `xfuncname` (Claim 30).
**Legibility-target:** for-orchestrator-synthesis

In `…/fcf2/hh`, with lines starting `_priv_fn() {` and `$dollar_x() {` above two hunks, `git diff` gave `@@ -4,7 +4,7 @@ _priv_fn() {` and `@@ -12,5 +12,5 @@ $dollar_x() {`. `.gitattributes` holds only `* text=auto eol=lf` and `docs/working/** linguist-generated`, so no diff driver. Token-set counts over the dated rows: `land 36`, `check 89`, `names 116`. `distinctive()` drops all three (`bool(re.search(r"[_\-0-9]|.[A-Z]", name))`, `scripts/override-log-prefilter.py:112`).

**Evidence:** `.gitattributes`, `scripts/override-log-prefilter.py:107-112`

---

## Claim 15: Measurement table: 184 / 96,032 / 20.5% (29eb7c4b, 19 paths); 108 / 52,866 / 11.3% (7cbad4ec, 17 paths); 262 / 133,965 / 28.5% (7c60c192, 66 paths); this branch at 7f10210e 326 / 162,531 / 34.6% (5 paths)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:73-76`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact numbers with today's log, using the stated command form, at HEAD and at three earlier script versions. Does not establish representativeness.
**Legibility-target:** for-orchestrator-synthesis

Command: `timeout 300 bash …/fcf2/measure.sh …/fcf2`, which runs `python3 <script> --range "<m>^1...<m>^2" --branch <branch> --log docs/reviews/override-log.md` (2026-12-15T00:39:01Z, every run exit 0). Results:
- 29eb7c4b: `184 of 1052 rows (log 469397 bytes, rows below 96032 bytes) … 19 changed paths`.
- 7cbad4ec: `108 … 52866 … 17 changed paths`.
- 7c60c192: `262 … 133965 … 66 changed paths`.

The output hash is identical at HEAD, 5789b3ff, 437f11fe, 7f10210e and b94b69ca. Shares: 20.46%, 11.26%, 28.54%. The 7f10210e self row is in Claim 7: 5 changed paths, and 162531/469397 = 34.6%.

**Evidence:** `LOGS/measure.txt`, `LOGS/m-*-head.txt`

---

## Claim 16: "At about 117k tokens for the whole log, a run reads about 39k at the median, saving about 78k tokens per pass … (the c62c12bc diff, 11 paths including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`: 259 rows tagged `path`)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic at about 4 bytes per token and the 259 count with the log as that branch left it. Does not establish the 4 bytes-per-token ratio for this text.
**Legibility-target:** for-orchestrator-synthesis

469,397 / 4 ≈ 117k; 33.5% of that ≈ 39.3k; the difference ≈ 78k. `git diff --name-only c62c12bc^1...c62c12bc^2` lists 11 paths, including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`. With `git show c62c12bc^2:docs/reviews/override-log.md` as the log, 259 printed rows carry the `path` tag (`LOGS/m-c62-branchlog.txt`). With today's log the count is 260 (`LOGS/m-c62.txt`).

**Evidence:** `LOGS/m-c62-branchlog.txt`, `LOGS/m-c62.txt`

---

## Claim 17: "1 not printed: `feat/run-tests-jobs` 2026-09-30 (install.sh's `/proc` scan), which the 2026-12-08 test-run-resume rubric listed and marked 'Not applicable'"; "C15 … has no row in the log under that label"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:85-86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of the row and the rubric's treatment of it. Does not establish that the script fails to print it on that merge, because I did not rerun that case.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/override-log.md:199` reads `| 2026-09-30 | \`feat/run-tests-jobs\` | install.sh's /proc scan …`, and `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96` reads `| \`feat/run-tests-jobs\` / 2026-09-30 | install.sh \`/proc\` scan under \`--jobs\` | … | Not applicable. |`. Two log rows contain "C15" (lines 86 and 272), and neither is from first-open-wiring. That wiring rubric's C15 is an advisory item (`docs/reviews/code-review-rubric-2026-12-09-*first-open-wiring*:84`).

**Evidence:** `docs/reviews/override-log.md:199`, `:86`, `:272`, `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96`

---

## Claim 18a: "over the last 40 merges the output median is 25.6% of the log"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the median, reproduced to 0.1 points. Does not establish the cited maximum: I got 46.0% against the performance review's 44.3%.
**Legibility-target:** for-orchestrator-synthesis

Command: `timeout 590 bash …/fcf2/forty.sh …/fcf2` (2026-12-15T00:42:50Z, exit 0). It takes the last 40 first-parent merges from ec055635, with the branch from each merge subject and today's log. Median of bytes printed / log bytes: 25.7% with HEAD's script and 26.0% with 5789b3ff's.

**Evidence:** `LOGS/forty.txt`, `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:17`

---

## Claim 18b: "Excluding those sources would bring the median to about 7%"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the figure matches its cited source (6.7%). Does not establish the counterfactual itself.
**Legibility-target:** for-orchestrator-synthesis

The performance review says "cuts the median from 25.6% to 6.7%" (`docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:101`). Checking it needs the counterfactual filter, which is not committed.

**Evidence:** `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:101`

---

## Claim 19: "The installed skill reaches the script at `~/.claude/scripts/` (a link to the root-owned `/opt/claude-workflows/scripts`) … until then the missing file exits non-zero and Step 3.5 reads the log in full"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:95`
**Type:** Configuration / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container's link, its ownership and python3's exit on a missing file. Does not establish the layout on other hosts.
**Legibility-target:** for-orchestrator-synthesis

`ls -ld ~/.claude/scripts` shows `/home/node/.claude/scripts -> /opt/claude-workflows/scripts`, and `/opt/claude-workflows/scripts` is `dr-xr-xr-x root root`. `timeout 10 python3 ~/.claude/scripts/override-log-prefilter.py --range main...HEAD` printed `python3: can't open file …: [Errno 2] No such file or directory` and exited 2 (about 2026-12-15T00:41Z, output shown inline in the session).

**Evidence:** `skills/code-review/SKILL.md:173`

---

## Claim 20: "`git diff A...B` and `git rev-list A...B` differ: rev-list needs `--right-only`" and "The default `git diff` hunk header names a function only when the hunk starts below its definition line; a definition inside the context lines is seen only if that line changed"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:98-99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the code paths that implement both points and the golden fixture. Does not establish rev-list semantics on diverged histories beyond git's documented symmetric difference.
**Legibility-target:** for-orchestrator-synthesis

`side = ["--right-only"] if "..." in args.rng else []` (`scripts/override-log-prefilter.py:200`). The golden case expects `1 commits` on `main...HEAD` (`test/scripts/override-log-prefilter.bats:79`), and it passes. Identifiers come only from the hunk-header text or from `+`/`-` lines (`m = HUNK_RE.match(line)` … `elif line[:1] in ("+", "-")`, `scripts/override-log-prefilter.py:92-100`), so context lines are never read.

**Evidence:** `scripts/override-log-prefilter.py:76-104`, `:199-201`, `LOGS/bats-head.txt`

---

## Claim 21a: Open question: "405 of today's 1,052 rows", "[2] about 158 KB (40k tokens) more per run", "[3] about 50 KB more per run", "the saving falls from about two thirds to about a third"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103-109`
**Type:** Configuration / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 405 rows and 157,830 bytes. The 50 KB is the doc's estimate (405 × ~120 bytes ≈ 48.6 KB), consistent but not measured. Does not establish the token ratio.
**Legibility-target:** for-orchestrator-synthesis

`pr-ref-only 405 bytes 157830` (`LOGS/counts.txt`). 157,830 / 4 ≈ 39.5k tokens. 33.5% + 157,830/469,397 (33.6%) ≈ 67% read, so the saving is about a third.

**Evidence:** `LOGS/counts.txt`

---

## Claim 21b: "143 mention a fact-check and 88 a commit message"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers several obvious matching rules over the 405 rows. Does not establish the rule the author used, which the doc does not state.
**Legibility-target:** for-orchestrator-synthesis

Over the 405 rows (`timeout 60 python3 -I …/fcf2/counts2.py`):
- `fact-check`: 140; `(?i)fact[- ]check`: 145.
- `(?i)commit message`: 48; `(?i)commit.{0,40}message`: 67; `(?i)message`: 80; `(?i)\bcommit\b`: 117.

No rule I tried gives 143 or 88. The 143 is close to my counts. The 88 sits between the "commit message" phrase (48) and any "commit" (117). Verifying it needs the counting rule stated.

**Evidence:** `LOGS/counts2.txt`

---

## Claim 22: "Each row printed is verbatim after `L<line> <rules> `"

**Location:** `scripts/override-log-prefilter.py:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output format. Does not establish anything about the header lines.
**Legibility-target:** for-orchestrator-synthesis

`out = [f"L{n} {','.join(tags)} {row}" for n, row, tags in tagged if tags]` (`scripts/override-log-prefilter.py:213`). The golden expectation pins exact lines such as `L11 path | 2026-01-01 | …` (`test/scripts/override-log-prefilter.bats:84`), and it passes.

**Evidence:** `scripts/override-log-prefilter.py:211-221`, `LOGS/bats-head.txt`

---

## Claim 23: `path` "names a changed file (a rename as both names), a trailing part of its path or a directory holding it" and `subsystem` "names a file in a changed file's directory …, other than directly in docs/working/, its briefs/ or docs/reviews/"

**Location:** `scripts/override-log-prefilter.py:11-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both rules as coded and their golden cases. Does not establish that `subsystem` needs a token with a slash: `"/" in t.rstrip("/")`, so a bare file name never matches `subsystem`. That is consistent with "names a file in a directory" but not spelled out.
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:119-122
def names_any(tokens, paths):
    """A token is one of paths, a trailing part of one, or a directory of one."""
    return any(p == b or p.endswith("/" + b) or p.startswith(b + "/")
               for b in (t.rstrip("/") for t in tokens) if b for p in paths)
```
`elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs for t in tokens):` (`:158`) and `dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}` (`:206`). The golden case keeps L11/L12 as `path` and L13 as `subsystem`, and drops L20 (`docs/working/other.md`). The rename case keeps the old name `scripts/other.sh` as `path` (bats :124).

**Evidence:** `scripts/override-log-prefilter.py:39`, `:151-170`, `:193-206`, `test/scripts/override-log-prefilter.bats:84-86`, `:117-125`

---

## Claim 24: `mention` "names a path a changed line names, outside docs/reviews/"

**Location:** `scripts/override-log-prefilter.py:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `+`/`-` lines in files outside `docs/reviews/`. Does not establish anything about paths named only in hunk headers, which are not harvested.
**Legibility-target:** for-orchestrator-synthesis

`elif line[:1] in ("+", "-"):` / `if not review_record:` / `mentions |= clean_paths(PATH_RE.findall(text))` (`scripts/override-log-prefilter.py:95-98`), with `review_record = name[2:].startswith(REVIEW_DIR)` (`:90`). In the golden case, `hooks/guard.py` from the research doc keeps L15 as `mention`. `far/away.sh`, named in `docs/reviews/rubric.md`, drops L21.

**Evidence:** `scripts/override-log-prefilter.py:76-104`, `test/scripts/override-log-prefilter.bats:33-34`, `:88`

---

## Claim 25: `ident` "names a function defined on a changed line, a name in a hunk header (git's nearest line above that starts with a letter, not always the enclosing function) or a snake_case word on a changed code line"

**Location:** `scripts/override-log-prefilter.py:16-19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which names are harvested and the git funcname rule. Does not establish the rule's recall.
**Legibility-target:** for-author

The mechanism is right, but the header leaves out three qualifiers:
1. Git's default funcname line can start with a letter, `_` or `$`, not only a letter (Claim 14 probe: `@@ … @@ _priv_fn() {`, `@@ … @@ $dollar_x() {`). The research doc :56 says this correctly.
2. Every harvested name, including defined functions and hunk-header names, passes through `distinctive()`, which drops names shorter than 4 characters, `COMMON_IDENTS`, and plain lowercase words. `def check(` on a changed line therefore does not count: `if distinctive(n))` (`scripts/override-log-prefilter.py:102-103`), and the golden case drops L22 for `check()`.
3. Hunk headers in prose files (`PROSE_EXT`) are skipped like their lines: `if not prose:` (`:101`).

A precise version would say "a distinctive name (needs `_`, `-`, a digit or an inner capital) defined on a changed code line or in a code file's hunk header (git's nearest line above starting with a letter, `_` or `$`)…".

**Evidence:** `scripts/override-log-prefilter.py:47-57`, `:92-112`, `test/scripts/override-log-prefilter.bats:30-32`, `:64`

---

## Claim 26: `branch` "has the branch under review as its PR ref" and `commit` "names a commit in the range"

**Location:** `scripts/override-log-prefilter.py:20-21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cell-2 equality and SHA-prefix matching. Does not establish the branch rule on a detached HEAD: `branch --show-current` is empty there, so the rule is off unless `--branch` is given.
**Legibility-target:** for-orchestrator-synthesis

`if branch and len(cells) > 2 and cells[2].strip().strip("`") == branch:` and `if any(c.startswith(sha) for sha in SHA_RE.findall(row) for c in commits):` (`scripts/override-log-prefilter.py:164-167`). The golden case keeps L16 `branch` and L17 `commit`. The `--branch other` case drops L16 and keeps L17 (bats :101-104).

**Evidence:** `scripts/override-log-prefilter.py:151-170`, `:191-201`, `LOGS/bats-head.txt`

---

## Claim 27: `nopath` "holds no path-like token. A row whose only path is its PR ref (405 of 1052 on 2026-12-14) is reached by the other rules or not at all"

**Location:** `scripts/override-log-prefilter.py:22-24`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule's condition and the count. Does not establish the recall cost of the gap.
**Legibility-target:** for-orchestrator-synthesis

`if not tokens: tags.append("nopath")` (`scripts/override-log-prefilter.py:168-169`). The count is 405 (Claim 11). The golden case's L18 (no path) is kept as `nopath`.

**Evidence:** `scripts/override-log-prefilter.py:154`, `:168-169`, `LOGS/counts.txt`

---

## Claim 28: "Exit 0: a `#` summary line, the table header, the rows."

**Location:** `scripts/override-log-prefilter.py:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output shape for exit 0. Does not affect SKILL.md's first-line check, which still holds.
**Legibility-target:** for-author

When no row is printed, a second `#` line comes between the summary and the header: `if not out: print("# no row reaches this diff by any rule")` (`scripts/override-log-prefilter.py:219-220`). Seen in `LOGS/cfgprobe2.txt`. `--help` also exits 0 and prints the usage instead (`LOGS/help.txt`). The precise version: "a `#` summary line, a second `#` line if no row matched, the table header, the rows; `--help` also exits 0".

**Evidence:** `scripts/override-log-prefilter.py:211-222`, `LOGS/cfgprobe2.txt`, `LOGS/help.txt`

---

## Claim 29: "Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, a row above the table header, an undated table line): a stderr line names the gap"

**Location:** `scripts/override-log-prefilter.py:25-27`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed case, plus no `## Entries` heading, no table header, non-UTF-8, and running outside a git repo (all exit 2 with a named stderr line and empty stdout). Does not establish that these are the only unread-input cases (Claim 30).
**Legibility-target:** for-orchestrator-synthesis

The bats `refuses` helper asserts exit 2, empty stdout, and a stderr line containing `override-log-prefilter: … <gap>` (`test/scripts/override-log-prefilter.bats:129-135`). It covers `HEAD..HEAD`, `nosuchref...HEAD`, `--range=--output=x`, `HEAD~1`, no args, a missing log, no heading, no table header, `\xff`, a row above the header, and an undated row (`:137-161`), all ok at HEAD. Outside a repo, `GIT_CEILING_DIRECTORIES=… python3 …/pf-head.py --range main...HEAD` in `…/fcf2/nogit` printed `override-log-prefilter: git rev-parse --show-toplevel exited 128: fatal: not a git repository …` and exited 2.

**Evidence:** `scripts/override-log-prefilter.py:125-148`, `:173-210`, `test/scripts/override-log-prefilter.bats:127-161`, `LOGS/bats-head.txt`

---

## Claim 30: "Unread input is never \"no rows\" (FP-070, FP-120)."

**Location:** `scripts/override-log-prefilter.py:28`
**Type:** Invariant / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the content diff under checkout config and attributes in a throwaway repo. Diff config that does not break the guarantee: `diff.noprefix`, `diff.mnemonicPrefix`, `diff.srcPrefix/dstPrefix`, textconv, `diff.external`, `diff.renames=false`, `core.quotepath` on and off, `color.ui`/`color.diff=always`, `diff.relative`, `diff.context=0`, and all of these combined. Config that breaks it: `diff.<driver>.binary=true`, and a `-diff` attribute in `.git/info/attributes`. Does not establish behavior under a `-diff`/`binary` attribute committed in the reviewed branch's own `.gitattributes`, which takes the same path but is branch content.
**Legibility-target:** for-author

Probe: `timeout 200 bash …/fcf2/cfgprobe2.sh …/fcf2` (2026-12-15T00:43:35Z, exit 0). The repo is `…/fcf2/cfgrepo`, where `.gitattributes` holds `*.sh diff=x` and the changes define `do_thing`, `my_helper` and `other_fn`. The log's only rows are three ident-only rows and one unrelated row. Baseline: `3 of 4 rows`, all `ident` (`LOGS/cfgprobe.txt`).

- `GIT_CONFIG_KEY_0=diff.x.binary GIT_CONFIG_VALUE_0=true` gives `# override-log-prefilter: 0 of 4 rows … 3 changed paths …`, then `# no row reaches this diff by any rule`, `rc=0`.
- `.git/info/attributes` holding `*.sh -diff` (repo-local, not committed) gives the same: `0 of 4 rows`, `# no row reaches this diff by any rule`, `rc=0`.
- `diff.x.xfuncname='^ZZZNEVER$'` gives `2 of 4 rows`. The `do_thing` row, reached only through the hunk header, is dropped with rc=0.

In the first two cases the content diff says "Binary files … differ" for text files, so `ident` and `mention` read nothing, and the script reports "no row reaches this diff" with exit 0 for content it never read. That is the class 5789b3ff fixed for `diff.noprefix` and textconv. `--no-textconv` does not cover the `binary` setting or the `-diff` attribute, and the flags passed do not include `--text` (`scripts/override-log-prefilter.py:197-198`, quoted in Claim 2). Separately, git output is decoded with `errors="replace"` (`scripts/override-log-prefilter.py:66-67`). A non-UTF-8 diff is read lossily rather than refused (paraphrased — no quote available because this follows from the decode flag and was not probed).

**Evidence:** `scripts/override-log-prefilter.py:64-73`, `:76-104`, `:196-198`, `LOGS/cfgprobe.txt`, `LOGS/cfgprobe2.txt`, `…/fcf2/cfgprobe.sh`, `…/fcf2/cfgprobe2.sh`

---

## Claim 31: diff_facts docstring: "Paths the changed lines name, and identifiers (from code files only: names defined, and snake_case words). Changed paths come from --name-only, which also lists binary, mode-only and quoted names."

**Location:** `scripts/override-log-prefilter.py:77-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `diff_facts` returns and the `--name-only -z` source. Does not cover mode-only changes, which I did not probe.
**Legibility-target:** for-orchestrator-synthesis

`names = git(["diff", "--name-only", "-z", "--no-renames", args.rng, "--"], top)` (`scripts/override-log-prefilter.py:194`). In the binary case, `blob.bin` is counted in "3 changed paths" (bats :124). The non-ASCII name `scripts/nön.sh` is listed unquoted under `-z`, and its `other_fn` row is printed under `core.quotepath` on and off (`LOGS/cfgprobe.txt`).

**Evidence:** `scripts/override-log-prefilter.py:76-104`, `:193-195`, `LOGS/cfgprobe.txt`

---

## Claim 32: distinctive docstring: "a name needs _, -, a digit or an inner capital"

**Location:** `scripts/override-log-prefilter.py:108-110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the regex. Does not establish the additional length and `COMMON_IDENTS` filters, which the code also applies.
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:111-112
    return (len(name) >= 4 and name not in COMMON_IDENTS
            and bool(re.search(r"[_\-0-9]|.[A-Z]", name)))
```

**Evidence:** `scripts/override-log-prefilter.py:107-112`

---

## Claim 33: "`idents & set(re.findall(r\"[\w-]+\", row))`  # whole-word match, one pass per row", equal to the earlier `(?<![\w-])name(?![\w-])` regex

**Location:** `scripts/override-log-prefilter.py:162`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers equivalence for identifiers made only of `[\w-]` characters, which is everything `NAME_RES` can produce (each capture group is `[\w-]`/`\w`/`[A-Za-z0-9_]` only). Does not establish equivalence for arbitrary strings.
**Legibility-target:** for-orchestrator-synthesis

The old code was `if any(re.search(r"(?<![\w-])" + re.escape(n) + r"(?![\w-])", row) for n in idents):` (`git diff 5789b3ff 3a725bde`). If an identifier is made only of `[\w-]`, a match bounded on both sides by non-`[\w-]` characters is exactly a maximal `[\w-]+` run, and the reverse also holds. A 200,000-case random check found `mismatches 0` (`timeout 120 python3 -I …/fcf2/fuzz.py`, 2026-12-15T00:44:48Z, exit 0). The three measured merges give identical output hashes before and after (Claim 15).

**Evidence:** `scripts/override-log-prefilter.py:48-53`, `:162`, `LOGS/fuzz.txt`, `LOGS/measure.txt`

---

## Claim 34: "--no-renames: a renamed file is its old and its new path." / "Fixed prefixes, no textconv (diff config is input); -M: a move is no edit."

**Location:** `scripts/override-log-prefilter.py:193`, `:196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the prefix, textconv and rename behavior these flags give. Does not establish that the comment's "diff config is input" is fully neutralized (Claim 30).
**Legibility-target:** for-orchestrator-synthesis

The rename case gives `3 changed paths` (old name, new name, binary) (bats :124). The prefix and textconv probes match the baseline (Claim 6). The pure `scripts/` move adds no changed lines under `-M`: 304 rows in 0.2 s against 654 rows under `--no-renames` (Claim 4a).

**Evidence:** `scripts/override-log-prefilter.py:193-198`, `LOGS/move.txt`, `LOGS/cfgprobe.txt`

---

## Claim 35: "A...B lists both sides' commits unless asked for the right side only."

**Location:** `scripts/override-log-prefilter.py:199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the flag choice and the golden commit count. Does not establish a probe on a diverged base.
**Legibility-target:** for-orchestrator-synthesis

`side = ["--right-only"] if "..." in args.rng else []` (`scripts/override-log-prefilter.py:200`). The golden case expects `1 commits` and passes. The measured merges report 7, 6 and 21 commits (`LOGS/measure.txt`).

**Evidence:** `scripts/override-log-prefilter.py:199-201`, `LOGS/measure.txt`

---

## Claim 36: "Scan `docs/reviews/override-log.md` during Step 3.5 … (through its pre-filter script)" and "Step 3.5 reads `docs/reviews/override-log.md` before any findings are rendered (the rows its pre-filter prints, or the whole file when the pre-filter cannot run)"

**Location:** `skills/code-review/SKILL.md:73`, `:1330-1332`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with Step 3.5. Does not establish the model's compliance at run time.
**Legibility-target:** for-orchestrator-synthesis

Both lines match Step 3.5:173 ("get the candidates from the installed copy … Read `docs/reviews/override-log.md` in full instead when …").

**Evidence:** `skills/code-review/SKILL.md:73`, `:173`, `:1330-1332`

---

## Claim 37a: Step 3.5: "(about 470 KB)", installed copy `python3 ~/.claude/scripts/override-log-prefilter.py --range <scope>`, Step 1's scope "(`main...HEAD` by default, `<sha>..HEAD` on a loop pass, or the `--range` value)", "It never writes the log", fallback "when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary … a missing installed copy fails the same way", `Scan:` line forms

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed fact against the script, Step 1 and the installed path. Does not establish the fallback's coverage of exit-0 unread-input cases (Claim 30).
**Legibility-target:** for-orchestrator-synthesis

- The log is 469,397 bytes.
- Step 1 lists `--files`, `--pr`, `--range`, `--staged` (`skills/code-review/SKILL.md:104-107`) and the loop-pass `<sha>..HEAD` (`:119`).
- The summary prefix is `# override-log-prefilter: ` (`scripts/override-log-prefilter.py:215`).
- Every failure goes to stderr with exit 2 (Claim 29).
- A missing installed copy exits 2 (Claim 19).
- `Scan: pre-filter, <N> of <M> rows` matches the summary's `{len(out)} of {len(rows)} rows`.

**Evidence:** `skills/code-review/SKILL.md:100-125`, `:173`, `scripts/override-log-prefilter.py:208-222`

---

## Claim 37b: Step 3.5: "It prints a `#` summary line, the table header, and each row its mechanical rules tie to the diff (a changed file or its directory, a path or a name on a changed line or hunk header, this branch, one of its commits, or no path-like text at all)"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the summary's fidelity to the code. Does not affect the fallback logic.
**Legibility-target:** for-author

The summary is right in mechanism but leaves out three qualifiers that change which rows appear:
- "A name on a changed line or hunk header" counts only in code files, and only distinctive names. `check()` does not count (Claim 25).
- "A path … on a changed line" excludes lines under `docs/reviews/` (Claim 24).
- "Its directory" excludes files directly in the record directories (Claim 23).

The output also gets a second `#` line when nothing matched (Claim 28). The paragraph does point to the script header for the exact rules, which keeps this at Mostly accurate.

**Evidence:** `skills/code-review/SKILL.md:173`, `scripts/override-log-prefilter.py:10-24`, `:76-112`, `:219-220`

---

## Claim 38: rubric template "Scan: pre-filter, 41 of 1052 rows" and "The `Scan:` line stays either way; when the pre-filter could not run, it reads `Scan: full read (<its stderr line, or the scope>)` (SKILL.md Step 3.5)", matched by the golden fixture

**Location:** `skills/code-review/references/rubric.md:120`, `:131-132`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement among the template, SKILL.md and the fixture, and the passing format contract. Does not establish that 41 is a real run (it is an example).
**Legibility-target:** for-orchestrator-synthesis

`test/skills/code-review/rubric-current-format.md:48` reads `Scan: pre-filter, 41 of 1052 rows`. SKILL.md:173 gives the same two forms. `code-review-format-contract.bats` (which names this fixture at :18) passed (`LOGS/bats-code-review.txt`).

**Evidence:** `skills/code-review/references/rubric.md:118-133`, `test/skills/code-review/rubric-current-format.md:46-49`, `LOGS/bats-code-review.txt`

---

## Claim 39: bats header "the golden case pins each rule's kept and dropped rows, the refusals exit 2 and the gap. Nothing networked runs."

**Location:** `test/scripts/override-log-prefilter.bats:4-5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the reading "the refusals exit 2 and name the gap" (matching the `refuses` comment at :127-128) and the absence of networked tools. Does not establish a pin on the PR-ref-only gap: no fixture row has its PR ref as its only path-like token.
**Legibility-target:** for-orchestrator-synthesis

The file runs only `git`, `python3`, `printf`, `cp`, `sed`, `wc` and `cat` (paraphrased — no quote available because this is a whole-file absence claim checked by reading all 161 lines). The golden case lists one kept row per rule (L11-L18) and drops L19-L22.

**Evidence:** `test/scripts/override-log-prefilter.bats:1-161`

---

## Claim 40: setup comment "do_thing's body changes below its own line, so only the hunk header names it; check() is new, a plain word the ident rule must not use."

**Location:** `test/scripts/override-log-prefilter.bats:30-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture and its expected tags. Does not establish other hunk layouts.
**Legibility-target:** for-orchestrator-synthesis

The edit changes `echo one` to `echo two` at line 7, so the hunk starts at line 4 under `do_thing() {` and the header names it. The golden case expects `L14 ident` for `do_thing` and no L22 (`the check word`). It passes at HEAD.

**Evidence:** `test/scripts/override-log-prefilter.bats:25`, `:32`, `:87`, `LOGS/bats-head.txt`

---

## Claim 41: "One row per rule, then rows each rule must drop; SHA7 becomes the branch commit." and "diff.noprefix in the checkout's config must not change what is read."

**Location:** `test/scripts/override-log-prefilter.bats:40`, `:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture layout and the noprefix guard (fails on 437f11fe, Claim 2). Does not establish other config keys (Claim 30).
**Legibility-target:** for-orchestrator-synthesis

`sed -i "s/SHA7/$SHA7/" "$1"` with `SHA7=$(git -C "$R" rev-parse --short=7 HEAD)` (`test/scripts/override-log-prefilter.bats:36`, `:66`). Rows L11-L18 map one to each rule, and L19-L22 are the drops.

**Evidence:** `test/scripts/override-log-prefilter.bats:36-67`, `:72-74`, `LOGS/bats-on-437.txt`

---

## Claim 42: test names at :98, :107, :117, :137, :147 and the `refuses` comment "Each refusal exits 2 with nothing on stdout and a stderr line naming the gap"

**Location:** `test/scripts/override-log-prefilter.bats:98`, `:107`, `:117`, `:127-128`, `:137`, `:147`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its assertions. Does not establish completeness of the refusal set.
**Legibility-target:** for-orchestrator-synthesis

Each body checks what its name says:
- :98 uses `--branch other`, `--log` a copy, and `main..HEAD`.
- :107 expects `1 of 12` and `L18 nopath`.
- :117 checks `git mv` plus `blob.bin` give `3 changed paths` and `L13 path`.
- :137 covers `HEAD..HEAD`, `nosuchref`, `--range=--output=x`, `HEAD~1` and no args.
- :147 covers a missing log, no heading, no table, a misplaced row, an undated row and `\xff`.

`refuses` asserts `[ "$status" -eq 2 ]`, `[ -z "$output" ]` and the stderr pattern. All 6 tests pass (`LOGS/bats-head.txt`).

**Evidence:** `test/scripts/override-log-prefilter.bats:98-161`, `LOGS/bats-head.txt`

---

## Claim 43: commit b94b69ca message "prints the override-log rows that name a changed file, its directory, a path the changed lines name, an edited function, the branch or its commits, or no file"

**Location:** `git log -1 b94b69ca` (message body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "an edited function" and "or no file" atoms against the script at HEAD and at b94b69ca's design. Does not establish anything new: the rubric's A5 row already records it as Accepted-immutable.
**Legibility-target:** for-author

"Or no file" is wrong because `nopath` keeps only rows with no path-like token (`if not tokens:`, `scripts/override-log-prefilter.py:168`), and the 405 rows whose only path is the PR ref are not printed. "An edited function" is wrong because hunk headers name the nearest funcname line, and plain-word names are filtered out (Claim 25). This repeats the pass-1 finding, which is recorded at `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:30`. No action is open beyond that record.

**Evidence:** `scripts/override-log-prefilter.py:162-169`, `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:30`

---

## Claim 44: commit 7f10210e "Same selection on the measured diffs (184 of 1052 rows on 29eb7c4b) … step 1a count 399"

**Location:** `git log -1 7f10210e` (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three measured merges, b94b69ca against 7f10210e, and step 1a's count at 7f10210e. Does not establish identical selection on other diffs.
**Legibility-target:** for-orchestrator-synthesis

b94b69ca's script and 7f10210e's give identical output hashes on all three merges (29eb7c4b: `184 of 1052`, md5 309553de) (`LOGS/measure.txt`). Step 1a's command (`workflows/pr-prep.md:91`) against ec055635...7f10210e prints `399`.

**Evidence:** `workflows/pr-prep.md:91`, `LOGS/measure.txt`, `LOGS/m-29eb7c4b-b94.txt`

---

## Claim 45a: commit 437f11fe "a row whose only path is its PR ref (408 of 1052) is reached by branch, commit or ident or not at all"

**Location:** `git log -1 437f11fe` (message body)
**Type:** Behavioral / Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the list of rules. Does not establish anything fixable, since the message is immutable. Rubric A12 records both corrections.
**Legibility-target:** for-author

The count is 405, not 408 (`LOGS/counts.txt`). `mention` also reaches such rows (`if names_any(tokens, mentions):` runs on every row, `scripts/override-log-prefilter.py:160`), and the script header and research doc now list it.

**Evidence:** `scripts/override-log-prefilter.py:160-163`, `LOGS/counts.txt`, `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:37`

---

## Claim 45b: commit 437f11fe "with a bats case that fails on the old code" and "same selection on the three measured merges"

**Location:** `git log -1 437f11fe` (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rename/binary case and the three merges. Does not establish other diffs.
**Legibility-target:** for-orchestrator-synthesis

Case 4 fails on 7f10210e and passes on 437f11fe (Claim 1). The three merges give identical hashes (Claim 15).

**Evidence:** `LOGS/bats-on-7f10.txt`, `LOGS/bats-on-437.txt`, `LOGS/measure.txt`

---

## Claim 46a: commit 5789b3ff "so diff.noprefix or a textconv in the checkout's config no longer empties the ident rule while the script exits 0"; "A dated row above the table header is refused (exit 2) …; a range without \"..\" … is refused too. Both have bats cases."; "SKILL.md calls the installed copy (~/.claude/scripts, the root-owned image copy) …"; "--help prints the whole header"

**Location:** `git log -1 5789b3ff` (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two named configs, the two refusals, the path and `--help`. Does not establish other configs (Claim 30).
**Legibility-target:** for-orchestrator-synthesis

See Claims 2, 3, 6 and 19. On 5789b3ff, `LOGS/bats-on-5789.txt` shows 6/6 ok. `--help` prints the docstring (35 lines).

**Evidence:** `LOGS/bats-on-5789.txt`, `LOGS/cfgprobe.txt`, `LOGS/help.txt`

---

## Claim 46b: commit 5789b3ff "Research doc and header counts corrected (405 PR-ref-only rows, 259 path rows, hunk-header rule as git applies it)"

**Location:** `git log -1 5789b3ff` (message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three corrections at HEAD. Does not establish other doc counts.
**Legibility-target:** for-author

405 and 259 are correct (Claims 11, 16). The research doc's hunk-header text gives git's rule exactly ("starts with a letter, `_` or `$`", research doc :56). The script header still says "starts with a letter" (`scripts/override-log-prefilter.py:17-18`), so "header … hunk-header rule as git applies it" holds only for the research doc.

**Evidence:** `scripts/override-log-prefilter.py:16-19`, `docs/working/research-2026-12-14-override-log-prefilter.md:56`

---

## Claim 47: commit 3a725bde "past Python's 512-pattern cache a large diff took 45 s to minutes. A [\w-]+ token set per row is the same whole-word match. The content diff uses -M so a moved file's lines are not changed lines (changed paths still list both names). The three measured merges give the same rows and bytes as before."

**Location:** `git log -1 3a725bde` (message body)
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cache size, one large-diff timing (43.3 s), equivalence, the `-M` effect, and identical output on the three merges at 5789b3ff and 3a725bde. Does not establish "minutes" for a specific input.
**Legibility-target:** for-orchestrator-synthesis

See Claims 4a, 33 and 34. `LOGS/measure.txt` shows identical summary lines and hashes for `head` and `5789` on all three merges. The `-M` change does alter output on moves (654 rows down to 304 on the `scripts/` move), and the message limits its "same rows" claim to the three merges.

**Evidence:** `LOGS/measure.txt`, `LOGS/move.txt`, `LOGS/fuzz.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 30** (`scripts/override-log-prefilter.py:28`): the guarantee "Unread input is never 'no rows'" fails when checkout config or repo-local attributes hide file content. Under `diff.<driver>.binary=true` or `.git/info/attributes` `*.sh -diff`, text files diff as binary, `ident` and `mention` read nothing, and the script exits 0 with "0 of 4 rows … no row reaches this diff by any rule". A configured `xfuncname` silently drops hunk-header idents. The content diff does not pass `--text`.
- **Claim 43** (commit b94b69ca): "an edited function … or no file" misdescribes `ident` and `nopath`. It is already recorded as Accepted-immutable (rubric A5), so nothing new to do.
- **Claim 45a** (commit 437f11fe): "408 of 1052 … reached by branch, commit or ident" should be 405, and `mention` also reaches those rows. The message is immutable and rubric A12 records the correction.

### Stale
- **Claim 5** (rubric C3, `:47`): "Fixed (documented)". The `--help`/exit-1 sentence added in 437f11fe was removed by 5789b3ff, so the header documents neither now.

### Mostly Accurate
- **Claim 8** (rubric `:72`): "under 10 files and 500 lines" holds only under step 1a's count (396). By the `git diff --stat` check the trigger names, it is 526 lines without review reports and 1,643 with them.
- **Claim 25** (`scripts/override-log-prefilter.py:16-19`): the funcname rule should say a letter, `_` or `$`. The header should also say names must be distinctive and come from code files only, hunk headers included.
- **Claim 28** (`scripts/override-log-prefilter.py:25`): the exit-0 output adds a second `#` line when nothing matched, and `--help` also exits 0.
- **Claim 37b** (`skills/code-review/SKILL.md:173`): the rule summary leaves out the code-file and distinctive-name limits, the `docs/reviews/` and record-directory exclusions, and the empty-result `#` line.
- **Claim 46b** (commit 5789b3ff): "hunk-header rule as git applies it" is true for the research doc but not for the script header.

### Unverifiable
- **Claim 4b** (rubric A10): the "520 idents took 45 s, 8,000 timed out" inputs are not recorded. One comparable case took 43.3 s for 864 idents.
- **Claim 13** (research doc :43-46, :78, :82-84): the recall-check tallies, median and mean need the uncommitted case list.
- **Claim 18b** (research doc :94): the "about 7%" counterfactual needs the performance review's uncommitted filter variant.
- **Claim 21b** (research doc :103): "143 fact-check, 88 commit message" needs the counting rule. Obvious rules give 140-145 and 48-117.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at the OUTPUT path below, first line `Commit: 3a725bde`, with header line `**Replication:** k=3 replicate (final pass)`, every claim verdicted per the skill.
- Answered: yes. All seven focus areas were checked by running the script, the bats suites, three old script versions, 40 merges and git-config probes.
- Out of scope: the review reports under docs/reviews other than the branch rubric (records), and the hallucination-pattern log update (the brief allows writing only this report; nothing qualified anyway).
- Escalate: Claim 30. The H2 fail-closed guarantee still has an exit-0 "no rows" path through `diff.<driver>.binary` and `-diff` attributes in checkout config, the same family as the R3 fix. Also Claim 5, where the rubric's C3 "Fixed" status went stale in 5789b3ff.
- Decisions I made: I treated the `-diff` attribute in `.git/info/attributes` as checkout config (in scope for H2) and the same attribute committed on the branch as branch content (noted in Scope, not verdicted). I read "the refusals exit 2 and the gap" in the bats header as "refusals name the gap".
