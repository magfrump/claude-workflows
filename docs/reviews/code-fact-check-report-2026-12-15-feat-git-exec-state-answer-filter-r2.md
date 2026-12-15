Commit: fe2dd03c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter (claude-workflows)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at fe2dd03c (17 files), plus the branch's commit messages (`git log refs/heads/main..HEAD --no-merges`) and the merge commit fe2dd03c. Replicate r2 of 3.
**Checked:** 2026-12-15
**Total claims checked:** 25
**Summary:** 21 verified, 2 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

The hallucination pattern log (`docs/reviews/hallucination-patterns.md`) was read. No claim below matches a logged pattern: every symbol the claims name (`answer_word`, `check_answer`, `ANSWER_HEADING`, `ges_baseline`, `ges_refuse`, `_snap_once`, `GATE_CODE`, `record-7c-hash-line`) exists where the claim puts it.

Execution provenance. All runs were made on 2026-12-15 (UTC), with TMPDIR set to the scratch directory `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/fc2` (written `FC2` below). Each run's raw output is in a file under FC2:
- E1: `TMPDIR=FC2 timeout 900 bats test/scripts/git-exec-state.bats`, run in the worktree at 22:15:41Z. Exit 0, 13 of 13 ok. Output: `FC2/bats-ges.log`.
- E2: `TMPDIR=FC2 timeout 600 bats -f "contract table names only|reads a range line|refuses a range line it cannot take" test/scripts/dev-cycle.bats`, run in the worktree at 22:15:42Z. Exit 0, 3 of 3 ok. Output: `FC2/bats-dc.log`.
- E3: `timeout 300 bash FC2/range-probe.txt FC2 <worktree>/scripts/dev-cycle.sh`, run in FC2 at 22:16:08Z. Exit 0. The probe builds a fresh repo in its own temp dir, files a 7c entry, then runs `--check-answer` and `--git-exec-baseline` on six range-line histories. Output: `FC2/range-probe.log`. Script: `FC2/range-probe.txt`.
- E4: `TMPDIR=FC2/count timeout 900 bats -f 'accept rule is a filter' count.bats`, run in `FC2/count` at 22:17:49Z. Exit 0. `count.bats` is a copy of `git-exec-state.bats` with `DC` fixed to the worktree and counters for written, declined, refused and other. Output: `FC2/count.log`.
- E5: `timeout 300 scripts/hermeticity-lint --root .`, run in the worktree at 22:17:07Z. Exit 0. Output: `FC2/herm.log`.
- E6: `bash scripts/lib/migrations.sh check .` (exit 0) and `fingerprint .` (prints `record 81cc4749eb504322`), run in the worktree at about 22:17Z. The output was not captured to a file: both lines are quoted in Claim 21.

No process started for this report is still running: E1 to E6 all exited.

---

## Claim 1: "Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher never sets it)"

**Location:** `devcontainer-config/cc-exit-scan.sh:180-182`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every call of `git_exec_snapshot` outside `docs/` and outside nested worktrees. It does not establish anything about callers outside this repo.
**Legibility-target:** for-orchestrator-synthesis

Only one non-test call passes `tags`: `scripts/lib/git-exec-state.sh:64` `git_exec_snapshot "$ws" "$ws" tags config "$HOME/.gitconfig" ...`. The launcher's calls pass two arguments: `devcontainer-config/cc-isolated.sh:954` `git_before="$(git_exec_snapshot "$ws" "$lws" ...` and `devcontainer-config/cc-exit-scan.sh:1350` `after="$(git_exec_snapshot "$ws" "$lws" ...`. In tests, `tags` appears only in `test/scripts/git-exec-state.bats:223` (paraphrased — no quote available because the claim covers the absence of other callers, shown by an `rg 'git_exec_snapshot '` sweep).

**Evidence:** `scripts/lib/git-exec-state.sh:64`, `devcontainer-config/cc-isolated.sh:954`, `devcontainer-config/cc-exit-scan.sh:1350`, `test/scripts/git-exec-state.bats:223`

---

## Claim 2: "One order changed in both modes: the embedded-repo pass reads a .git's target ... before it records the .git ... the return is the same."

**Location:** `devcontainer-config/cc-exit-scan.sh:192-195`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reordering in the embedded-repo loop of `git_exec_snapshot`. It does not establish which fault message is printed in every double-failure case; that was not executed.
**Legibility-target:** for-orchestrator-synthesis

The branch's diff of that loop removes `_snap_dotgit "$f" || { rc=1; break; }` from before `g="$(_snap_dotgit_target "$f")"` and adds it after the tag computation: `_snap_tag=-; _snap_q="${g%/*}"` ... `_snap_dotgit "$f" || { rc=1; break; }` (`devcontainer-config/cc-exit-scan.sh:1054-1063`). Both modes run this one loop. Either failure sets `rc=1` and breaks the loop, so the return value is the same.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1054-1068`

---

## Claim 3: "Section 7c keeps these lines, filtered, in each repo's baseline file and compares them as text: ... a new record type as NOT checked (GES_PERL in scripts/lib/git-exec-state.sh)."

**Location:** `devcontainer-config/cc-exit-scan.sh:197-200`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers an unknown first field and a wrong field count. It does not establish that a new F kind with the old field count is NOT checked: that kind passes and shows as "changed", which the same sentence covers under "a change to a record's text".
**Legibility-target:** for-orchestrator-synthesis

The check that rejects a new record type is `die "an unknown record\n" unless ($f[0] eq "F" && @f == 5) || ($f[0] eq "C" && ...) || ($f[0] eq "W" && @f == 4);` (`scripts/lib/git-exec-state.sh:37`). Its caller turns the death into a refusal: `perl -e "$GES_PERL" ... || { GES_WHY="the records could not be filtered"; return 1; }` (`:67-68`). `ges_section` then prints `echo "$GES_NC $GES_WHY"` (`:87`), where `GES_NC='**Git exec state was NOT checked** —'`.

**Evidence:** `scripts/lib/git-exec-state.sh:10`, `:37`, `:67-68`, `:87`

---

## Claim 4a: "A later roadmap item has `check_answer` read a range line (`Q-A..B: [N]`) in an answers file. ... After the close, the entry prints `keep ID` only if `check_answer`'s row 20 ... accepts a range line as that backing, which is that change's own job."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paragraph's tense and its open conditional about row 20. It does not establish the touch-point account, which is Claim 4b.
**Legibility-target:** for-author

The range-line reader is no longer "a later roadmap item". It landed on main as `feat/answers-file-range-line`, and fe2dd03c merged it into this branch. Range rows are part of `check_answer` now: `if [[ "$id" == *..* ]]; then # A range line (rows 23, 24)` (`scripts/lib/dev-cycle-read.sh:1598-1599`), and contract rows 23 to 25 sit at `:1429-1431`.

The conditional has also been settled, and it went the way the paragraph needs. Row 20's backing match keys on path and option and does not care whether the line is a single line or a range: `if [[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]; then ... cl=1` (`:1621`). E3 ran it. A 7c entry closed with `Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)`, where line 1 is `Q-1..3: [1]`, gave `check-answer: keep Q-001` and then `baseline written: 9589d4a2...`. When that range line was then changed to prose, row 20 refused: `skip Q-001: its entry ... records "Q-001: [1] (from ...:1)", but no line of that answers file ... reads that option ... (docs/human-author/answers-12-9-26.txt:1, a range line, answers with something other than one plain option ...)`. The same holds for line 277's revisit-trigger parenthetical, "(the range-line reader below)", which still treats the reader as future work. The trigger itself has not fired: the range reader added no printed shape for an answered entry other than skips (see Claim 4b).

The precise version would say that the range-line reader is on main: row 20 accepts a range line as backing (rows 20 and 23 to 25), and the rule's behaviour with it was run.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:277`, `:309`; `scripts/lib/dev-cycle-read.sh:1426`, `:1429-1431`, `:1598-1621`; `FC2/range-probe.log`

---

## Claim 4b: "The rule touches the reader lib at three points only: `check_answer`'s printed line, compared whole with `keep ID`; `ANSWER_HEADING`; and `answer_word` ... (a new suffix form it leaves unchanged refuses as a line in no known shape). A range line changes which open entries print `keep ID from PATH:LINE`; the rule refuses those until the cycle closes the entry ... If it adds a new printed shape for an answered entry, `ges_baseline`'s last case arm refuses it"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ges_baseline`'s uses of the reader lib and the rule's outputs for range-line histories (an open entry answered by a range, a close, a later edit, a refused range, a near line). It does not establish the uses by `ges_section` and `ges_recorded`: `ges_recorded` also calls the reader lib's `rawfile`, which the header names (`git-exec-state.sh:9`) but which is not part of "the rule".
**Legibility-target:** for-orchestrator-synthesis

`ges_baseline` touches the reader lib at three points:
- `check_answer "$1" > "$2/answer"` (`scripts/lib/git-exec-state.sh:133`)
- `[[ "$ANSWER_HEADING" =~ ...` (`:137`)
- `w="$(answer_word "$out" "$1")"` (`:145`)

An unknown shape falls to `"$out") ges_refuse "--check-answer printed a line in no known shape for $1"` (`:147`).

E3, an open entry answered by the range `Q-1..3: [1]`:
- `check-answer: keep Q-001 from docs/human-author/answers-12-9-26.txt:1`
- `baseline: refuse baseline: Q-001 is not marked ANSWERED ... an answers file answers it (keep from docs/human-author/answers-12-9-26.txt:1), and this mode reads only a closed entry`
- no baseline file

A refused range (`Q-1..3: yes`) and a near line (`Q-1...3: [1]`) on an open entry both came back as skips in check_answer's own words, and the rule refused them through the `skip` arm. Every output the range reader adds is a `skip` (rows 17, 20, 23, 24, 25). None is a new non-skip line for an answered entry (paraphrased — no quote available because the property is the absence of any non-skip `echo` in the range branches of `dev-cycle-read.sh:1598-1633`, read in full).

**Evidence:** `scripts/lib/git-exec-state.sh:130-158`; `scripts/lib/dev-cycle-read.sh:1538-1643`; `FC2/range-probe.log`

---

## Claim 5: "The review's fix round adds two refusing cases ..., 116 in all: 64 write, 39 decline and 13 refuse (the final pass's fact-check)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the corpus test at fe2dd03c. It does not establish the earlier "at 6c96f1b8, 64 of its 114 cases" figure, which was not re-run at that commit.
**Legibility-target:** for-orchestrator-synthesis

E4 printed `NT=116 NW=64 CW=64 CD=39 CR=13 CO=0` (`FC2/count.log`).

**Evidence:** `test/scripts/git-exec-state.bats:147-218`; `FC2/count.log`

---

## Claim 6: "`check_answer` is unchanged: what it reads as keep, drop or done, and its printed lines (brief, out of scope; `dev-cycle.bats` t1 to t19 pin it)."

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:25`
**Type:** Reference / Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch's diff of `scripts/lib/dev-cycle-read.sh` against main and the test legend. It does not establish anything about check_answer's behaviour beyond "unchanged by this branch".
**Legibility-target:** for-author

The branch changes no code line of `check_answer`. Its diff against main in `dev-cycle-read.sh` is comments, the `GATE_CODE` value and the legend: `+#   t20  git-exec-state.bats  the accept rule is a filter on --check-answer`. The test range is out of date since the merge. The legend now runs to t22, and main's `t21 dev-cycle.bats --check-answer reads a range line ...` and `t22 ... refuses a range line it cannot take` (`scripts/lib/dev-cycle-read.sh:1460-1461`) also pin check_answer's printed lines. This branch's t20 is in another file (git-exec-state.bats).

The precise version: "dev-cycle.bats t1 to t19, t21 and t22 pin it".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1440-1461`

---

## Claim 7: "--git-exec-baseline  write section 7c's baseline ... when --check-answer's reading of Q-NNN is "keep Q-NNN" and the entry's heading is "Q-NNN · git-exec-state-" and the current hash's first 16 digits ... One line, exit 0: "baseline written: HASH", "changed again: ...", "declined: ..." ... or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:98-101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four outcome words, exit 0 on each, and exit 1 for a bad argument. It does not establish "one line" when the subshell dies after `ges_baseline` has already printed; then `ges_run` adds a second line (`:162`). That path was not exercised.
**Legibility-target:** for-orchestrator-synthesis

The mode's dispatch is `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`scripts/dev-cycle.sh:247`), and `ges_run` ends `[[ "$rc" -eq 0 ]] || echo "$w ..."`, which returns 0 (`scripts/lib/git-exec-state.sh:162`). Argument check: `[[ $# -eq 2 && "${2:-}" =~ ^Q-[0123456789]+$ ]] || { echo "$1 needs one Q-NNN" >&2; exit 1; }` (`scripts/dev-cycle.sh:155`). E1's baseline-mode test asserts each word with `bmode`'s `[ "$status" -eq 0 ]`, and asserts exit 1 for `'Q-001 x'` (`test/scripts/git-exec-state.bats:230-259`). All 13 tests passed.

**Evidence:** `scripts/dev-cycle.sh:98-101`, `:154-155`, `:244-248`; `scripts/lib/git-exec-state.sh:159-162`; `FC2/bats-ges.log`

---

## Claim 8: "devcontainer-config/cc-exit-scan.sh and cc-gitdir.sh because the digest's section 7c sources them (lib/git-exec-state.sh)."

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1064`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `GATE_CODE` value and the tie test across `ges_load`, install.sh and `GATE_CODE`. It does not establish that the image release copies the files; that is a host check.
**Legibility-target:** for-orchestrator-synthesis

The regex: `GATE_CODE='...|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`). The lib checks both files and sources the scan: `for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"; do` ... `source "$GES_SCAN"` (`scripts/lib/git-exec-state.sh:16-20`). The scan sources cc-gitdir.sh, as the tie test reads it. E1's "the scan and each file it sources are loaded by ges_load, staged by install.sh and GATE_CODE" passed.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1059-1064`; `scripts/lib/git-exec-state.sh:14-21`; `test/scripts/git-exec-state.bats:268-286`; `FC2/bats-ges.log`

---

## Claim 9: "a caller that reads it (build-loop.sh --approved, lib/git-exec-state.sh's ges_baseline) calls check_answer in its own shell, its output to a file."

**Location:** `scripts/lib/dev-cycle-read.sh:1381-1382`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two named callers. It does not establish that they are the only readers of `ANSWER_HEADING`. `build-loop.sh`'s `file_cleared` (`:3056`) also calls check_answer this way but does not read the heading.
**Legibility-target:** for-orchestrator-synthesis

The two callers:
- `check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"` (`scripts/build-loop.sh:1995`)
- `check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"` (`scripts/lib/git-exec-state.sh:133`)

Both then read `ANSWER_HEADING` (`build-loop.sh:2007`, `git-exec-state.sh:137`).

**Evidence:** `scripts/build-loop.sh:1990-2009`; `scripts/lib/git-exec-state.sh:130-141`

---

## Claim 10: Contract table test columns after the merge: "21 | H open, SRC set | R1 ID from SRC | t5 t7 t20", "22 | ... | H ID | t1 t2 t3 t4 t7 t20", rows 23 to 25 with t21/t22, and "each prefix starts exactly one @test title, which the contract-table case in dev-cycle.bats checks"

**Location:** `scripts/lib/dev-cycle-read.sh:1427-1431`, `:1438-1461`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the label-to-legend-to-title mapping the bats case checks. It does not establish that each labelled test exercises its row's exact condition, which the bats case does not check. For t20 that was checked by reading: its "open entry a file answers" cases hit row 21 and its ANSWERED cases hit row 22.
**Legibility-target:** for-orchestrator-synthesis

E2's case "check_answer's contract table names only tests that exist ..." passed. It requires `[ "$n" = 1 ]` for `grep -cF -- "@test \"$p"` per legend line (`test/scripts/dev-cycle.bats:1338-1340`). The t20 legend prefix `the accept rule is a filter on --check-answer` starts exactly one title in git-exec-state.bats (`:147`). The merge kept main's rows: the branch's diff against main changes only rows 21 and 22's last column, and rows 23 to 25 are byte-identical to main's (paraphrased — no quote available because the claim is about the absence of other changed lines in `git diff refs/heads/main...HEAD -- scripts/lib/dev-cycle-read.sh`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1427-1461`; `test/scripts/dev-cycle.bats:1330-1347`; `FC2/bats-dc.log`

---

## Claim 11: "A bare "keep ID", "drop ID" or "done ID" is an entry marked ANSWERED (row 22), and a line ends " from PATH:LINE" only when the entry is open (row 21; an open entry no file answers prints "open ID"). lib/git-exec-state.sh's ges_baseline relies on both to refuse an open entry"

**Location:** `scripts/lib/dev-cycle-read.sh:1434-1437`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every non-skip `echo` in `check_answer`, single-line and range-line answers alike. It does not establish that "open ID" is the only output for an open entry with no file line: rows 24 and 25 print skips for such an entry, and the parenthetical's "prints open ID" is meant for the case where no answers-file line names the entry at all.
**Legibility-target:** for-orchestrator-synthesis

The final print is `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi` (`scripts/lib/dev-cycle-read.sh:1642`). The other non-skip print is the no-Opened branch, `ANSWER_HEADING="$head"; echo "$hit $a"; return`, reached only with `"$hit" == open` (`:1569-1574`). `hit` is keep, drop or done only when ANSWER_AWK sees Status ANSWERED: `print (!answered ? "open" : done ? result : "unrecognized")` (`:1227`).

Range lines feed the same `src`/`fr` variables (`:1622`), so for an open entry they print the same ` from` suffix. E3 confirmed it: an open entry printed `keep Q-001 from docs/human-author/answers-12-9-26.txt:1`, and once closed it printed `keep Q-001`. Both of t20's "an open entry a file answers" cases passed in E1.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1185-1228`, `:1538-1643`; `FC2/range-probe.log`; `FC2/bats-ges.log`

---

## Claim 12: "answer_word LINE ID: check_answer's line LINE for ID with an answers file's " from PATH:LINE" suffix dropped ...; any other line is printed as it is."

**Location:** `scripts/lib/dev-cycle-read.sh:1507-1512`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four words check_answer can put before ` from` (keep, drop, done, unrecognized). It does not establish behaviour for a PATH that itself contains " from ". `%% from *` cuts at the first occurrence, so the word is still right but the rest of the line is lost. Answers-file paths are `docs/human-author/answers-NAME`, so NAME could contain " from " in principle.
**Legibility-target:** for-orchestrator-synthesis

`case "$1" in "keep $2 from "*|"drop $2 from "*|"done $2 from "*|"unrecognized $2 from "*) printf '%s\n' "${1%% from *}" ;; *) printf '%s\n' "$1" ;; esac` (`:1511`). These four words are the full range of `fr` for an open entry. Range rows reach `fr` only as keep, drop or done (`:1601`, `:1608-1613`), and a single line's `res` comes from `option()`, which returns keep, drop, done or unrecognized (`:1169-1182`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1169-1182`, `:1507-1512`, `:1598-1622`

---

## Claim 13: "for every entry text and history, if ges_baseline writes the baseline, then check_answer on the same commit printed "keep ID" for that entry (git-exec-state.bats runs both over one corpus). It is the pattern of build-loop.sh's approval() without its answers-file acceptance: ... "keep ID from PATH:LINE" ... refuses until the cycle closes the entry; a bare "keep ID" is an entry marked ANSWERED"

**Location:** `scripts/lib/git-exec-state.sh:113-118`
**Type:** Invariant / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the code path to the write and the corpus. It does not establish the "for every entry text" universal beyond the code reading: the 116-case corpus holds no range-line case. E3 covered six range histories separately.
**Legibility-target:** for-orchestrator-synthesis

The only path to the write passes `[[ "$out" == "keep $1" ]] || { ges_decline ...; return; }` (`:140`), and every other case arm returns before line 152. `approval()` accepts the suffixed form through `r="$(answer_word "$raw" "$1")"` and then `case "$r" in "keep $1") ;;` (`scripts/build-loop.sh:1996-2000`). `ges_baseline` matches the raw line whole (`git-exec-state.sh:135`), so it does not accept that form. E1's corpus test and E4 passed: 64 writes, each with `--check-answer` = `keep Q-001`, checked by `both()` (`test/scripts/git-exec-state.bats:53-57`). E3's open-entry range case refused, and its closed case wrote.

**Evidence:** `scripts/lib/git-exec-state.sh:113-158`; `scripts/build-loop.sh:1990-2009`; `FC2/bats-ges.log`; `FC2/count.log`; `FC2/range-probe.log`

---

## Claim 14: "answer_word (the reader lib) is the one classifier of an answers file's " from PATH:LINE" suffix"

**Location:** `scripts/lib/git-exec-state.sh:144`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers classification, meaning which word a suffixed line carries, in `ges_baseline`, `approval()` and `file_cleared()`. It does not establish that no other code touches the suffix's text. `ges_baseline` rewrites it for display (`${out/ "$1" / }`, `:148-149`) and `build-loop.sh` splits off PATH:LINE (`${raw#"$r from "}`, `:1998`, `:3062`), but neither decides the word.
**Legibility-target:** for-orchestrator-synthesis

In this lib: `w="$(answer_word "$out" "$1")"` (`:145`). The arms that follow compare `w` to whole lines (`"$out"`, `"keep $1"|"drop $1"|"done $1"`, `*`; `:146-150`), and no glob on ` from` appears in the file (paraphrased — no quote available because this is an absence shown by reading `git-exec-state.sh` in full). `build-loop.sh` uses `answer_word` at both its readers (`:1996`, `:3057`).

**Evidence:** `scripts/lib/git-exec-state.sh:130-158`; `scripts/build-loop.sh:1996-1998`, `:3053-3064`

---

## Claim 15: "ges_baseline ID DIR: one line, exit 0. "baseline written: HASH"; "declined: ID's answer ... reads WORD to --check-answer ..." (... WORD is check_answer's drop, done or unrecognized ...); "changed again: ..." ...; "refuse baseline: ..." (an entry still open, an answers file's reading of one included; a skip, in check_answer's words; a line in no known shape; a heading that is not 7c's; a fault)."

**Location:** `scripts/lib/git-exec-state.sh:126-129`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed outcome against the code and the tests. It does not establish the "no known shape" arm by execution: no test feeds it, and it was checked by reading only.
**Legibility-target:** for-orchestrator-synthesis

The decline: `ges_decline "$1's answer on the default branch reads ${out% "$1"} to --check-answer, not keep ..."` (`:141`). The heading is checked first: `[[ "$ANSWER_HEADING" =~ ^"$1 · $GES_SLUG"([0123456789abcdef]{16})$ ]] || { ges_refuse "$1 is not a git exec state entry..."` (`:137-138`). The "changed again" line: `echo "changed again: the state now hashes to $h, not the $w in $1's heading"` (`:154`). E1's corpus asserts the decline wording with `${ca% Q-001}` (`test/scripts/git-exec-state.bats:58`). The baseline-mode test asserts the heading refusals, the skip refusal (`refuse baseline: no such entry`) and "changed again" (`:238-249`).

**Evidence:** `scripts/lib/git-exec-state.sh:124-158`; `test/scripts/git-exec-state.bats:49-60`, `:230-259`; `FC2/bats-ges.log`

---

## Claim 16: "The baseline mode is a filter on the answer reader: it writes only when `--check-answer` prints `keep Q-NNN` for the entry ... and its heading names the current hash. That is `--approved`'s check without its answers-file acceptance" and "`keep Q-NNN from PATH:LINE`" is named once

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the one-sentence rule and the single mention of the suffixed shape. It does not establish the cycle's adherence to the routing prose, which is not code.
**Legibility-target:** for-orchestrator-synthesis

`grep -n 'keep Q-NNN from' skills/dev-cycle/SKILL.md` returns line 452 only. That line names the shape in one place: "`--check-answer` prints the same `keep Q-NNN from PATH:LINE` whatever follows the option". The rule matches `ges_baseline`'s write path (Claim 13). E1's tie test ("the skill's 7c lines name each word the cycle routes on ...") passed.

**Evidence:** `skills/dev-cycle/SKILL.md:451-453`; `scripts/lib/git-exec-state.sh:135-158`; `FC2/bats-ges.log`

---

## Claim 17: "For an open entry an answers file answers, `--check-answer` prints the same `keep Q-NNN from PATH:LINE` whatever follows the option, so read the line at PATH:LINE itself."

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers single `Q-NNN:` lines and range lines in an answers file. It does not establish how the cycle reads PATH:LINE. The instruction that follows ("read the line ... itself") stays correct either way.
**Legibility-target:** for-author

The claim holds for a single `Q-NNN:` line. `option()` reads only the leading token: `if (substr(s, 1, 3) == "[1]") return "keep"` (`scripts/lib/dev-cycle-read.sh:1171`).

It does not hold for a range line, which the merge made a possible answer to an open entry. A range takes an option only when the whole text is plain: `plain(r) ? option(r) : "unrecognized"`, where `plain()` is `r ~ /^(\[[123]\]|[123]|keep|drop|done)$/` (`:1261`, `:1276`). It also becomes `noted` when text follows on the next line (`:1262`). For an open entry either result is a skip: `elif [[ "$hit" == open ]]; then echo "skip $a: $p:$l, a range line, $why, so it is not read for $a"; return` (`:1612-1613`). So `Q-1..3: [1], but revert it` prints a skip, not `keep Q-NNN from PATH:LINE`. This is the stricter direction, and the skill's next sentence still routes the skip correctly ("A `refuse baseline:` line that names an answers file line ... goes in the record").

The precise version: "whatever follows the option on a single `Q-NNN:` line (a range line with anything after its option is a skip)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1168-1182`, `:1260-1288`, `:1598-1617`

---

## Claim 18: "The reader decides by the answer's leading option and reads none of the text after an option it takes (`[1] but hold it` reads `keep`; `keep it` reads `unrecognized`)"

**Location:** `skills/dev-cycle/SKILL.md:452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the questions-file reading and single answers-file lines (OPTION_AWK). It does not cover range lines, where text after the option refuses (Claim 17).
**Legibility-target:** for-orchestrator-synthesis

`[1] but hold it`: `if (substr(s, 1, 3) == "[1]") return "keep"` (`scripts/lib/dev-cycle-read.sh:1171`). `keep it`: the word matches, then `r = " it"` and `t = "it"` fail `(r == "" || r ~ /^[.,;:!)*]/ || (t != r && (t == "" || substr(t, 1, 1) == "-" ...)))`, giving `return "unrecognized"` (`:1175-1178`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1168-1182`

---

## Claim 19: "the installer runs only after all eleven checks counted (the `cd`, the tip, PATHS' eight and the installer)"

**Location:** `skills/dev-cycle/SKILL.md:306`, `:326-332`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count in the paste and the PATHS line. It does not establish a test of the prose count: override-log row C32 records that no test checks it (Won't-Fix, trigger not fired).
**Legibility-target:** for-orchestrator-synthesis

PATHS lists eight paths: `scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`:306`). The paste checks `case "$n" in 11) ./devcontainer-config/install.sh;;`, and 1 (cd) + 1 (tip) + 8 + 1 (installer) = 11.

**Evidence:** `skills/dev-cycle/SKILL.md:306`, `:326`

---

## Claim 20: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1304-1305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the skill's own date rules (`date +%F` local for the file, UTC for DATE-HHMM). It does not establish what the orchestrator actually runs, which is prose, not script.
**Legibility-target:** for-orchestrator-synthesis

The record is "`docs/working/cycles/cycle-YYYY-MM-DD.md`, dated as the digest dates (`date +%F`, local time; the branch name's DATE-HHMM is UTC)" (`:1298-1299`), and the worktree name is "`WTB/wt-dev-cycle-DATE-HHMM` (UTC time; ...)" (`:422`). West of UTC the local date lags, so a day's file holds branches dated the next UTC day. East of UTC it holds branches dated the previous UTC day. Both cases are what the sentence says.

**Evidence:** `skills/dev-cycle/SKILL.md:422`, `:1298-1305`

---

## Claim 21: "mig record-7c-hash-line record 81cc4749eb504322 - - 'none: the record template only shows the Git exec state hash line that step 0.4 already has the cycle copy below Main at, once the digest has section 7c; ...'"

**Location:** `scripts/lib/migrations.sh:168`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FP against the current record template and the step reference. It does not establish that every older record is valid, which is a statement about the convention, not code.
**Legibility-target:** for-orchestrator-synthesis

E6: `migrations.sh check .` exited 0, and `fingerprint .` printed `record 81cc4749eb504322`. "Step 0.4" is "### 0. Start and digest" item "4. **The digest**" (`skills/dev-cycle/SKILL.md:282`, `:445`), whose text has the cycle "Copy section 7c's `Git exec state hash:` line ... into the record below `Main at:`" (`:453`).

**Evidence:** `scripts/lib/migrations.sh:168`; `skills/dev-cycle/SKILL.md:282`, `:445-453`, `:1313`

---

## Claim 22: Commit 6c96f1b8: "dev-cycle-read.sh loses the two comments that described the removed copy; check_answer itself is unchanged."

**Location:** commit `6c96f1b8` (`scripts/lib/dev-cycle-read.sh`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that commit's diff of `dev-cycle-read.sh`. It does not establish anything about later commits, though none on the branch changes a code line of check_answer (Claim 6).
**Legibility-target:** for-orchestrator-synthesis

`git show 6c96f1b8 -- scripts/lib/dev-cycle-read.sh` filtered to non-comment `+`/`-` lines prints only the `---`/`+++` file headers. The removed comments include `-# lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, ...`.

**Evidence:** commit `6c96f1b8`, `scripts/lib/dev-cycle-read.sh` hunks at `:1160` and `:1368`

---

## Claim 23: Commit 7de62b97: "ges_baseline checks the 7c heading before the answer's word, so an ID naming another entry refuses instead of printing declined: (C21)" and "Host-tool-tested: no — the cc-exit-scan.sh change is comments only"

**Location:** commit `7de62b97`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order in `ges_baseline` and that commit's diff of `cc-exit-scan.sh`. It does not establish the commit's other bullet items one by one; the ones covered here are Claims 15, 16 and 21.
**Legibility-target:** for-orchestrator-synthesis

The heading check comes first: `[[ "$ANSWER_HEADING" =~ ...` at `scripts/lib/git-exec-state.sh:137` runs before `[[ "$out" == "keep $1" ]] || { ges_decline` at `:140`. E1's test does `entry OPEN "$h" merge-x-0123456789ab; ans 'Q-001: [2]'` and expects `"refuse baseline: Q-001 is not a git exec state entry"*` (`test/scripts/git-exec-state.bats:242-243`); it passed. `git show 7de62b97 -- devcontainer-config/cc-exit-scan.sh`, filtered to non-comment changed lines, is empty.

**Evidence:** `scripts/lib/git-exec-state.sh:135-141`; `test/scripts/git-exec-state.bats:242-243`; `FC2/bats-ges.log`

---

## Claim 24: Merge fe2dd03c: "Merge branch 'refs/heads/main' into feat/git-exec-state-answer-filter / Conflicts: docs/reviews/override-log.md, scripts/lib/dev-cycle-read.sh"

**Location:** commit `fe2dd03c` (parents `235efefa`, `efb41ba8`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the resolution of `dev-cycle-read.sh`: it keeps main's range-line rows and legend and adds only this branch's lines. It does not cover `override-log.md`'s resolution, which is out of this report's scope (`docs/reviews`). Main has since moved to `0c810528`, which touches only cycle records, questions files and the brief.
**Legibility-target:** for-orchestrator-synthesis

`git diff efb41ba8 HEAD --stat -- scripts/lib/dev-cycle-read.sh` shows 14 insertions and 8 deletions, all of them the branch's own changes (GATE_CODE, the caller comment, rows 21 and 22's t20, the reliance comment, the t20 legend line). Main's rows 23 to 25 and its t21/t22 legend lines are intact (`:1429-1431`, `:1460-1461`). E2 ran main's two range tests and the contract-table case, and all three passed.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1421-1461`; `FC2/bats-dc.log`

---

## Claim 25: "Size: 728 code lines against the default branch (pr-prep step 1a's count) after the round-3 fixes"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:128` (also commit `7de62b97`)
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the statement's existence. It does not establish the count, because pr-prep step 1a's counting method was not run.
**Legibility-target:** for-orchestrator-synthesis

This needs pr-prep step 1a's exact count command run at 7de62b97 and at fe2dd03c. The merge may have changed the count against the new default branch (paraphrased — no quote available because the count's definition lives in `workflows/pr-prep.md`, which this pass did not execute).

**Evidence:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:128`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 4a** (`docs/working/research-2026-12-07-git-exec-state-c2.md:309`, also `:277`'s "the range-line reader below"): the range-line reader is on main now (merged at fe2dd03c). Row 20 does accept a range line as a close's backing (E3: a range-line close wrote the baseline, and an edit of that line refused). Rewrite the paragraph in the present tense with the result.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:25`): "t1 to t19 pin it". Since the merge, t21 and t22 pin check_answer too.
- **Claim 17** (`skills/dev-cycle/SKILL.md:452`): "prints the same `keep Q-NNN from PATH:LINE` whatever follows the option" holds for a single `Q-NNN:` line only. A range line with text after its option, or on the next line, is a skip (rows 23 to 25). Add that qualifier.

### Unverifiable
- **Claim 25** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:128`): to verify the 728-code-line size, run pr-prep step 1a's count.

---

## Goal-Alignment Note

**Success criterion (restated verbatim):** a code-fact-check report saved at the output path below, per the code-fact-check skill, with a Commit: fe2dd03c line at the top.

**Answered:** Yes. The report is at `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r2.md` in the worktree, with `Commit: fe2dd03c` on line 1. It covers the six areas the shared context flagged:
1. The reliance comment holds with range lines (Claim 11).
2. The filter property and answer_word as the one classifier hold (Claims 13, 14).
3. Section 9 is stale in tense, but its account holds (Claims 4a, 4b).
4. The contract columns and the one-title rule hold (Claim 10).
5. The skill's 7c lines hold, with one qualifier (Claims 16 to 21).
6. The commit-message claims hold (Claims 22 to 25).

**Out of scope:** code quality and design (sibling critics); `docs/reviews/` (excluded by the scope); the merge resolution of `override-log.md`; whether the image release stages the scan (a host check).

**Escalate:** none. No finding is blocking. Claim 4a is documentation staleness that the merge made true, and no override-log row covers it (rows 1144-1158 were read). Claim 17 errs in the safe direction: the reader is stricter than the skill says.

**Questions / Decisions:** The t20 corpus has no range-line case. E3 shows the filter property holds for six range histories, but the test does not pin them. Whether to add any is a test-scope choice for the author, not a fact-check finding.
