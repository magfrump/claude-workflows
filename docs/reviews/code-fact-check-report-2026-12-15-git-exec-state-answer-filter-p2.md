# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter`)
**Scope:** partial, `c74f03ff..HEAD` (the fix round after pass 1): `git diff c74f03ff..HEAD -- . ':!docs/reviews'` (8 files), the seven 2026-12-15 rows of `docs/reviews/override-log.md`, the Status and Author-note cells of rubric rows A1 to A12, C1, C2, C6, and the commit messages of b1c37eac, 7397ff0e, 2b75de53. Code outside the scope was read where a claim depends on it.
**Checked:** 2026-12-15
**Commit:** 2b75de53
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 66
**Summary:** 51 verified, 12 mostly accurate, 2 stale, 0 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) read first. None of the claims below matches a logged pattern; the count claims ("116 in all", "683 code lines", "64 / 39 / 11") were counted against the log's two denominator patterns and hold.

## Execution provenance

Every executed run below is captured under the review's scratch directory, `FC=/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p2/fc` (the review rules allow no file in the worktree but this report, so the logs are not under `docs/reviews/execution-logs/`). No process started for this report is still running.

| ID | Command | cwd | Exit | Time (UTC) | Captured output |
|---|---|---|---|---|---|
| E1 | `timeout 600 bats test/scripts/git-exec-state.bats` | the worktree | 0 (12/12 ok) | 2026-12-15T07:24:38Z to 07:26:45Z | `$FC/bats-full.log` |
| E2 | `CORPUS_LOG=$FC/corpus.tsv timeout 600 bats -f 'the accept rule is a filter' test/scripts/log-corpus.bats` (a `git archive HEAD` copy whose `both()` also appends LABEL, WANT, outcome, `--check-answer` line per case) | `$FC/copy` | 0 | 07:26:39Z to 07:27:35Z | `$FC/corpus-run.log`, `$FC/corpus.tsv` |
| E3 | `timeout 120 bats -f 'the scan and each file it sources' m{1..5}/test/scripts/git-exec-state.bats` on five mutant copies | `$FC/mut` | m1 0; m2 to m5 1 | 07:27:03Z | `$FC/tie-mutants.log` |
| E4 | `timeout 900 bash $FC/probe-answers.sh` (fresh temp repo; `--check-answer` and `--git-exec-baseline` per entry text) | its own `mktemp -d` under `$FC` | 0 | 07:27:28Z | `$FC/probe-answers.log` |
| E5 | `timeout 60 bash $FC/probe-arm.sh` (both libs sourced, `check_answer` stubbed to print a given text, `ges_baseline Q-001`) | its own `mktemp -d` | 0 | 07:28:00Z | `$FC/probe-arm.log` |
| E6 | `TMPDIR=$FC/digest-tmp timeout 300 bash scripts/dev-cycle.sh` (the real checkout) | the worktree | 0 | 07:28:29Z to 07:28:40Z | `$FC/digest-run.log`, `$FC/digest-full.out` |
| E7 | `awk 'BEGIN{print "x" > "/dev/full"}'`; a ges_split-shaped program with `cm` linked to `/dev/full`; `git config --show-origin --get-all x.y` | own `mktemp -d` | 2; 134; 0 | 07:29:45Z | `$FC/probe-mawk.log` |
| E8 | `questions.sh init`, then `index` and `check` on a `you: judgment` 7c entry, prose options and table options | own `mktemp -d` | check 0 both | 07:30:17Z | `$FC/probe-qcheck.log` |

---

## Claim 1: Rubric A1, "Fixed b1c37eac, 7397ff0e: 7c entries are filed as `you: judgment` with `[1] accept` and `[2] not accepted` ... one skill sentence has the cycle leave open, and quote, any answer that says more than its option. `:211` is marked as replaced, and section 9 says which narrowing holds. A leading `[1]` with text after it still reads keep"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:60`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each change the note names being present at HEAD and the residual it names; does not establish that the cycle obeys the skill sentence (prose, not code), which is the only thing between a file `Q-001: [1], but revert it` and the baseline.

`skills/dev-cycle/SKILL.md:446`: "file one `you: judgment` entry ... with two options: `[1] accept` (this state becomes the baseline) and `[2] not accepted`". `:447`: "an answer that says more than its option (`[1], but revert the hook first`), in session or in an answers file, is not recorded or closed, and the mode is not run on it. Quote it in the final message and leave the entry open". Section 8's intro now says "Its last residual also describes skill text that is gone ...: section 9's route design says what the skill does now" (`docs/working/research-2026-12-07-git-exec-state-c2.md:169`). The residual is real: E4 shows `ANSWERED entry: Q-001: [1] no, revert it` → `keep Q-001` → `baseline written:`, and an open entry with the file line `Q-001: [1], but revert it` reads `keep Q-001 from docs/human-author/answers-12-9-26.txt:1`.

**Evidence:** `skills/dev-cycle/SKILL.md:446-447`, `docs/working/research-2026-12-07-git-exec-state-c2.md:169,303-305`, `$FC/probe-answers.log`

---

## Claim 2: Rubric A2, "`declined:` on any reading but `drop` now says: revert nothing, quote the answer, ask again. The decline line no longer says 'revert or explain'"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:61`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill's routing text and `ges_decline`'s text; does not establish the gloss of "any other reading" (Claim 58).

`scripts/lib/git-exec-state.sh:123`: `ges_decline() { echo "declined: $1, so the state is not accepted"; }`. Skill `:447`: "`declined:` with any other reading (an entry closed on `seen` or prose): revert nothing, quote the answer in the final message, and file a new entry under the same heading that asks again."

**Evidence:** `scripts/lib/git-exec-state.sh:123`, `skills/dev-cycle/SKILL.md:447`

---

## Claim 3: Rubric A3, "`ges_baseline` branches on `answer_word`'s word: an option says the cycle closes the entry first, a line that picks no option says the entry stays open, each with the file and line; two corpus cases; the skill puts the second in the final message"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:62`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch, its two wordings with PATH:LINE, the two corpus cases and the skill's routing; does not establish that the "closes the entry first" wording is true for every option input (Claim 49).

```bash
# scripts/lib/git-exec-state.sh:138-143
      w="$(answer_word "$out" "$1")"; b="$1 is not marked ANSWERED in the questions files on the default branch"
      case "$w" in
        "$out") ges_refuse "--check-answer printed a line in no known shape for $1" ;;
        "keep $1"|"drop $1"|"done $1") ges_refuse "$b: an answers file answers it (${out/ "$1" / }), and the cycle closes the entry first" ;;
        *) ges_refuse "$b, and its answers file line (${out/ "$1" / }) picks no option, ...
      esac; return ;;
```

E4: a file `seen` prints "(unrecognized from docs/human-author/answers-12-9-26.txt:1) picks no option"; a file `[2]` prints "(drop from ...:1), and the cycle closes the entry first". Corpus cases at `test/scripts/git-exec-state.bats:206-209`; skill `:447` "A `refuse baseline:` line that says an answers file line picks no option goes in the final message".

**Evidence:** `scripts/lib/git-exec-state.sh:127-154`, `test/scripts/git-exec-state.bats:204-211`, `$FC/probe-answers.log`

---

## Claim 4: Rubric A4, "The lib comment, the skill line and both research docs now say approval()'s pattern without its answers-file acceptance"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five places the row named; does not establish other wording such as research-2026-12-15 `:54` "a `ges_baseline` built as `approval()` is" (a plan step, unchanged, read as approximate).

`scripts/lib/git-exec-state.sh:116`: "the pattern of build-loop.sh's approval() without its answers-file acceptance"; skill `:447` "`--approved`'s check without its answers-file acceptance"; research-2026-12-07 `:241` "without its answers-file acceptance"; research-2026-12-15 `:17` and `:31` likewise (quoted in Claims 30 and 31).

**Evidence:** `scripts/lib/git-exec-state.sh:116-118`, `skills/dev-cycle/SKILL.md:447`, `docs/working/research-2026-12-07-git-exec-state-c2.md:241`, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:17,31`

---

## Claim 5: Rubric A5, "`check_answer`'s contract states that a line ends ` from PATH:LINE` exactly when the entry is open and that `ges_baseline` relies on it; three corpus cases (a file `seen`, `[2]`, `[1]` on an open entry) hold the refusal and its wording"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the note's description of what was added; whether the added contract sentence is exact is Claim 41 (Mostly accurate); the row's "pin row 21 to that case" was done by naming the case in prose, not by a test-legend entry on row 21 (row 21 still lists `t5 t7`).

`scripts/lib/dev-cycle-read.sh:1368-1371` holds the sentence and "lib/git-exec-state.sh's ges_baseline relies on that"; the three cases are `test/scripts/git-exec-state.bats:206-211` and pass (E1, E2).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1364,1368-1371`, `test/scripts/git-exec-state.bats:206-211`, `$FC/bats-full.log`

---

## Claim 6: Rubric A6, "A test ties the three lists: each file the scan sources must be checked by `ges_load`, staged by `install.sh` and matched by GATE_CODE"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:65`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sourced file (`cc-gitdir.sh`) in all three lists and the scan in two of them; does not establish that dropping the scan itself from `ges_load`'s checked list fails the test (it does not: Claim 61).

E3: dropping `cc-gitdir.sh` from `ges_load` (m2), from `install.sh` (m3), `cc-exit-scan.sh` from `install.sh` (m4), or `gitdir` from GATE_CODE (m5) each fails the test with the named message ("ges_load does not check cc-gitdir.sh", "install.sh does not stage ...", "GATE_CODE does not match cc-gitdir.sh").

**Evidence:** `test/scripts/git-exec-state.bats:255-265`, `$FC/tie-mutants.log`

---

## Claim 7: Rubric A7, "the formats GES_PERL parses are held by the loop-worktrees test and a new link-target assertion in the first-run test"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the commondir/hooks-missing layout (test 3 asserts `w2`, `w3` absent) and the `link -> T KIND` form (test 1); does not establish a hold on the `file MODE HASH` form for config/include records (line 54), which no assertion names directly.

`test/scripts/git-exec-state.bats:65`: `[[ "$output" == *"hooks/pre-push  link -> #"*" file "* && "$output" != *"hook.sh"* ...`; `:127`: `[[ "$output" != *w2* && "$output" != *w3* ...`. A change to the commondir record form would stop `GES_PERL:42` matching and leave `w2` in the output.

**Evidence:** `test/scripts/git-exec-state.bats:64-65,117-128`, `scripts/lib/git-exec-state.sh:39-45,53-54`

---

## Claim 8: Rubric A8, "The digest prints `Section 7c took N s.` after the section, with a comment giving the per-repository cost"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:67`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line on the normal path; does not establish it on the path where the lib itself is unavailable (not printed there: Claim 40).

E6 on the real checkout: the section ends `Entry heading: Q-NNN · git-exec-state-c51499c51ba08f0e` then `Section 7c took 9 s.`; the digest ran about 11 s wall.

**Evidence:** `scripts/dev-cycle.sh:811-814`, `$FC/digest-full.out`, `$FC/digest-run.log`

---

## Claim 9: Rubric A9, "The table now says the arm names the ID and that the line has no known shape"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:68`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the table text against the printed refusal; does not establish anything beyond that row.

Research-2026-12-15 `:88`: "The `*)` arm refuses, naming the ID and saying the line has no known shape (H2)". E5: stubbed shapes (`Keep Q-001`, empty, `skip Q-001 x`, `open Q-001 from ...`) print "refuse baseline: --check-answer printed a line in no known shape for Q-001".

**Evidence:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:88`, `scripts/lib/git-exec-state.sh:140`, `$FC/probe-arm.log`

---

## Claim 10: Rubric A10, "`:227` names the skip rows; the count sentence gives 44 with its three sources and the two added cases; the `changed again` case is placed in the baseline-mode test"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the three edits were made and that the counts reproduce; the word "objection" applied to all 44 is Claim 27.

See Claims 18, 26 and 34; E2 reproduces 64 writes among 116 cases.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:227,313`, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:87`, `$FC/corpus.tsv`

---

## Claim 11: Rubric A11, "Fixed b1c37eac: 'an answer that leads with [1], 1 or keep accepts; seen or prose picks no option'"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:70`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the decline line now carries the quoted text and no longer claims a complete list; does not establish that the new text is exact (it is not for `1` and `keep`: Claim 47).

`scripts/lib/git-exec-state.sh:134` holds the quoted text verbatim.

**Evidence:** `scripts/lib/git-exec-state.sh:134`

---

## Claim 12: Rubric A12, "Retitled: 'writes only under a heading that pins the current hash (another heading refuses, another hash is changed again) and writes only its own file; ...'"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:71`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the title text; the title's accuracy is Claim 60.

`test/scripts/git-exec-state.bats:227` carries that title.

**Evidence:** `test/scripts/git-exec-state.bats:227`

---

## Claim 13: Rubric C1, "Fixed 7397ff0e" (four awk programs, seven functions, `check_answer` line, tests named, superseded line)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each item C1 named; does not establish other stale lines in the unit doc outside C1's list (Claim 17).

Research-2026-12-15 `:14` now "four awk programs ... and seven functions"; `:15` "`check_answer` (in `scripts/lib/dev-cycle-read.sh`)" with no line number; `:23`, `:27` name tests; research-2026-12-09 `:3` "Superseded (2026-12-15)".

**Evidence:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:14-15,23,27`, `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:3`

---

## Claim 14: Rubric C2, "Fixed b1c37eac" (OPEN no longer stops before the file-answer paragraph)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the OPEN instruction; does not establish the step-7 cross-reference (Claim 56).

`skills/dev-cycle/SKILL.md:446`: "OPEN: run `--check-answer Q-NNN`, act on a `from PATH:LINE` reading as below, and otherwise wait for its answer."

**Evidence:** `skills/dev-cycle/SKILL.md:446`

---

## Claim 15: Rubric C6, "Fixed b1c37eac: the skill has the entry body say how to read a flagged key on the host"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:87`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill text and that the command runs as written; does not establish that the owner can name KEY when the key's subsection is itself hashed in the listing (`+ url.#... ` keys, `GES_PERL:50`), nor cover flagged hook files, which are not keys.

Skill `:446`: "Its body says that values are shown hashed and that `git config --show-origin --get-all KEY`, run on the host in the main checkout, shows a flagged key's value." E7: `git config --show-origin --get-all x.y` printed `file:.git/config	v1`, exit 0.

**Evidence:** `skills/dev-cycle/SKILL.md:446`, `scripts/lib/git-exec-state.sh:50`, `$FC/probe-mawk.log`

---

## Claim 16: Override-log rows 1132 to 1134 and 1137 (A7, C3, C5, C10): their `path:line` citations and factual statements

**Location:** `docs/reviews/override-log.md:1132-1134,1137`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the citations at HEAD (`git-exec-state.sh:25-28,39-45`, `dev-cycle.sh:15,146-147`, `git-exec-state.sh:33,51,57`, `:112`), "the usage line now marks it as the one mode that writes", "the baseline mode is the lib's only writer" (outside its temp directory), and "0.13 s over 40 records beside a 7 s scan" against the pass-1 performance review; does not re-measure the 0.13 s.

`scripts/dev-cycle.sh:15`: "`--git-exec-baseline Q-NNN   (the one mode that writes: section 7c's baseline)`"; the lib's only non-temp write is `mv -f -- "$t" "$b"` in `ges_baseline` (`scripts/lib/git-exec-state.sh:151-152`); performance review p1 `:72`: "0.131 s for 40 cycle records".

**Evidence:** `docs/reviews/override-log.md:1132-1134,1137`, `scripts/lib/git-exec-state.sh:25-28,33,39-45,51,57,112,151-152`, `scripts/dev-cycle.sh:15,146-147`, `docs/reviews/performance-review-2026-12-15-git-exec-state-answer-filter-p1.md:72`

---

## Claim 17a: Override-log row C8, "mawk exits 2 on a failed write or close, so a full TMPDIR in `ges_split` prints NOT checked"

**Location:** `docs/reviews/override-log.md:1135`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a write to a full device (`/dev/full`) by the installed awk (mawk 1.3.4) and the caller's mapping of a non-zero `ges_split` to NOT checked; does not establish behaviour on a host whose awk is not mawk, nor a real filesystem filling mid-run.

E7: `awk: close failed on file /dev/full (No space left on device)`, exit 2; the ges_split-shaped program with an output linked to `/dev/full` exited 134 (mawk then crashed on a double free), also non-zero. Callers: `ges_split "$s" "$b" "$D" || { echo "$GES_NC the records could not be compared with the baseline"; return 0; }` (`scripts/lib/git-exec-state.sh:100`), and `:92` likewise.

**Evidence:** `scripts/lib/git-exec-state.sh:72-78,92,100`, `$FC/probe-mawk.log`

## Claim 17b: Override-log row C8, "The third candidate was checked"

**Location:** `docs/reviews/override-log.md:1135`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the candidate's label; doc-only.

The row's finding cell lists two candidates (made-local path token, git error text), then calls the checked one "the third"; rubric C8 (`code-review-rubric-...:89`) and commit 2b75de53 call it "the first candidate". Precise: "the first candidate (a short write by awk in `ges_split`) was checked". Doc-only.

**Evidence:** `docs/reviews/override-log.md:1135`, `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:89`

---

## Claim 18: Override-log row C9, "The differential test takes 47 to 52 s of its file's about 90 s, ... `test/scripts/git-exec-state.bats:2,146`"

**Location:** `docs/reviews/override-log.md:1136`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the citations (`:2` `# @category fast`, `:146` the differential test) and the numbers against pass 1's measurement; my own timings ran under contention (E1's file took 127 s, E2's single test 56 s, both alongside other runs), so they do not re-measure the figures.

Performance review p1 `:55`: "total ≈ 90 s; test 6 = 52.5 s".

**Evidence:** `test/scripts/git-exec-state.bats:2,146`, `docs/reviews/performance-review-2026-12-15-git-exec-state-answer-filter-p1.md:55`, `$FC/bats-full.log`, `$FC/corpus-run.log`

---

## Claim 19a: Override-log row C11, "`scripts/lib/git-exec-state.sh:151`"

**Location:** `docs/reviews/override-log.md:1138`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line citation; doc-only.

At c74f03ff line 151 was `ges_run`'s `d="$(mktemp -d)" ...`; b1c37eac added five lines above it, and at HEAD `:151` is `ges_baseline`'s `b="$(ges_base)" && [[ ! -d "$b" ]] && t="$(mktemp -- "$b.XXXXXX")"`. `ges_run` is now `:156-158`. The other rows of this round were updated to HEAD's numbers; this one was not. Doc-only.

**Evidence:** `scripts/lib/git-exec-state.sh:151,156-158`, `git show c74f03ff:scripts/lib/git-exec-state.sh` line 151

## Claim 19b: Override-log row C11, "the directory is made inside the function and removed on every return, and normal runs were checked to leave nothing"

**Location:** `docs/reviews/override-log.md:1138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers normal returns of `ges_run`; does not cover an interrupt, which the row itself names as the leak.

```bash
# scripts/lib/git-exec-state.sh:156-158 (whole function)
ges_run() { local d rc=0 w="$GES_NC"; [[ "$1" != ges_baseline ]] || w="refuse baseline: the state was NOT checked:"
  d="$(mktemp -d)" || { echo "$w no temp dir"; return 0; }; ( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"
  [[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"; }
```

E6 ran the full digest with `TMPDIR=$FC/digest-tmp`; `ls -A` of that directory afterwards was empty.

**Evidence:** `scripts/lib/git-exec-state.sh:156-158`, `$FC/digest-run.log`

---

## Claim 20: "The first digest after it prints 'no baseline' with a hash line: file the `you: fyi` entry and, once answered, run the baseline mode with its ID"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:133`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this handoff line in the unit doc's "For the dev cycle" section (outside the diff's hunks, made stale by this round's route change); doc-only.

The skill now says "file one `you: judgment` entry under that heading" (`skills/dev-cycle/SKILL.md:446`), and research-2026-12-15 `:114` says the route changed; this unit-level handoff, which research-2026-12-15 `:113` calls "Unchanged from the unit doc's 'For the dev cycle'", still tells the cycle to file a `you: fyi` entry. Precise: "file the `you: judgment` 7c entry (`[1] accept`, `[2] not accepted`)". No other live instruction in `skills/`, `docs/*.md` or the tests still files a 7c entry as `you: fyi` (grep; the corpus's `you: fyi` lines at `test/scripts/git-exec-state.bats:168,180` are deliberate rewrites). Doc-only.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:133`, `skills/dev-cycle/SKILL.md:446`, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:113-114`

---

## Claim 21: "Its last residual also describes skill text that is gone (the cycle closing a 7c file answer only on an exact `Q-NNN: [1]` or `Q-NNN: keep` line, and an entry answered `seen`)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:169`
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `:211` describes that text and that the skill's 7c lines no longer hold it; does not establish other section-8 lines.

`:211`: "The skill's 7c line has the cycle close a file answer only when its line reads exactly `Q-NNN: [1]` or `Q-NNN: keep`"; the skill's 7c lines (`:446-447`) hold no exact-line rule (paraphrased — no quote available because the claim is about absence of text; grep for "exactly" in those lines finds none).

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:211`, `skills/dev-cycle/SKILL.md:446-447`

---

## Claim 22: Rule 1, "the entry is marked ANSWERED and reads keep (its first answer line leads with `[1]`, `1` or `keep` by the cycle's option rule), and no skip row of `check_answer`'s table applies (...)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:227`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the condition under which `check_answer` prints bare `keep ID` (the option rule is named, so "leads with" is qualified); does not re-verify each of rows 1 to 20 individually.

`check_answer` prints `"$hit $a"` only after every skip test (`scripts/lib/dev-cycle-read.sh:1421-1490`); E4 shows a recorded `[1]` with a file `[2]` → `skip Q-001: its entry ... reads keep but ... reads drop` → refusal.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1418-1491`, `$FC/probe-answers.log`

---

## Claim 23: Candidate 1, "`build-loop.sh`'s `approval()` pattern ..., without its answers-file acceptance (`approval()` drops a ` from PATH:LINE` suffix first, which is candidate 11)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:241`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `approval()`'s suffix handling and candidate 11's text; nothing else of the design list.

```bash
# scripts/build-loop.sh:1995-2000 (excerpt ends :2000; enclosing approval() continues to :2009 — read)
  check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"
  r="$(answer_word "$raw" "$1")"  # an answers file's answer names it after " from ": the same answer
  [[ "$raw" == "$r" ]] || from=" (from ${raw#"$r from "})"
  case "$r" in
    "keep $1") ;;
```

Candidate 11 (`:251`): "As 1, and also accepting an open entry that an answers file answers (`keep ID from PATH:LINE`), as `approval()` does."

**Evidence:** `scripts/build-loop.sh:1990-2009`, `docs/working/research-2026-12-07-git-exec-state-c2.md:251`

---

## Claim 24: Outcome words, "An open entry that an answers file answers refuses in two wordings: an option (`keep`, `drop`, `done`) says the cycle closes the entry first, and a line that picks no option (`seen`, prose) says the entry stays open"; also "`declined:` means the entry is answered and the answer is not keep"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:288`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which input prints which wording; the truth of "the cycle closes the entry first" for an option with text after it is Claim 49.

E4: file `[1]`, `[2]`, `[3]`, `done`, `[1], but revert it` → "... and the cycle closes the entry first"; file `seen`, `looks fine`, `1 yes` → "picks no option, so the cycle leaves the entry open". Every `declined:` in E4 and E2 is on an ANSWERED entry (`ges_decline` is reached only from bare `drop|done|unrecognized ID`, `scripts/lib/git-exec-state.sh:133-134`).

**Evidence:** `scripts/lib/git-exec-state.sh:131-143`, `$FC/probe-answers.log`

---

## Claim 25: Route design, "a `you: fyi` entry's documented answer is `seen` (`scripts/questions.sh`: 'Answer `seen`')"; "`[2]` reads `drop`, and a later file `[2]` against a recorded `[1]` is a conflict refusal (rows 17 to 19)"; "`Q-434`'s option [3], 'a judgment entry', was passed over on 2026-12-07 for its cost ('a decision per change')"; "a recorded `[1]` followed by a prose retraction in an answers file (row 22: prose cannot change a recorded option)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:292-305`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each quoted statement; does not judge the design decision.

`scripts/questions.sh:186`: "'A quick read to acknowledge, not decide. Answer `seen`; ...'". OPTION_AWK: `if (substr(s, 1, 3) == "[2]") return "drop"` (`scripts/lib/dev-cycle-read.sh:1172`); E4's recorded `[1]` plus file `[2]` is the row-19 skip. Q-434 (`docs/working/questions-archive.md:13302-13316`): answered `Q-434: [2]`, Opened 2026-12-07, option row "**[3] A judgment entry** | Accept or investigate, as a full decision | A decision per change". Row 22's prose-cannot-change: `if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]` (`dev-cycle-read.sh:1484`); E2 case "a file line --check-answer may not read: Q-001: seen" on an entry answered `[1]` → `keep Q-001`, written. Q-459 [3] (`questions-archive.md:14531`) is "pause for redesign ... as a filter on `--check-answer`". S4, S10, H2, H4, S1, S3 all exist in `docs/constraints.md`.

**Evidence:** `scripts/questions.sh:186`, `scripts/lib/dev-cycle-read.sh:1168-1182,1484`, `docs/working/questions-archive.md:13302-13316,14529-14531`, `$FC/probe-answers.log`, `$FC/corpus.tsv`

---

## Claim 26: Residual, "at 6c96f1b8, 64 of its 114 cases write a baseline, 39 decline and 11 refuse ... The review's fix round adds two refusing cases (...), 116 in all"; "44 of the 64 ... (41 from the loop over objection shapes, R3's prose objection before `Q-001: [1]`, and the two cases with the text on the answer's own line)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`
**Type:** Configuration (counts)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at HEAD (the shapes loop and the rest of the corpus are unchanged since 6c96f1b8 but for the two added refusing cases); the description of all 44 as "objection text" is Claim 27.

E2 logged 116 cases: 64 `baseline written`, 39 `declined`, 13 `refuse baseline` (11 + 2). Of the 64 writes, 41 come from the shapes loop (22 `[1], then: SHAPE` and 19 `SHAPE, then [1]`), one is "R3: No, revert this., a two-commit move, Q-001: [1]", two are `Q-001: [1], but revert it` and `Q-001: keep, but revert it`: 41 + 1 + 2 = 44.

**Evidence:** `test/scripts/git-exec-state.bats:146-215`, `$FC/corpus.tsv`, `$FC/corpus-run.log`

## Claim 27: "44 of the 64 carry objection text beside an accept word"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:313`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the content of the 44 writing cases; doc-only.

Five of the 41 shapes-loop writes carry no objection: `[1], then: seenx`, `seenx, then [1]`, `[1], then: - **Answer:** seen`, `[1], then: Q-002: seen`, `Q-002: seen, then [1]` (E2). The test calls its array "Objection shapes" (`test/scripts/git-exec-state.bats:148`), but these are acknowledgements or another ID. Precise: "44 carry other text beside an accept word, 39 of them an objection". Doc-only.

**Evidence:** `test/scripts/git-exec-state.bats:148-157`, `$FC/corpus.tsv`

---

## Claim 28: "`[1]` accepts whatever the entry's option 1 says: the skill's 7c line fixes it as accept, and the rule does not read the table"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:315`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rule's reading (no table read) and the skill text; does not establish that every filed entry follows the skill (S1).

`ges_baseline` reads only `check_answer`'s line and `ANSWER_HEADING` (`scripts/lib/git-exec-state.sh:130-150`); skill `:446` "`[1] accept`".

**Evidence:** `scripts/lib/git-exec-state.sh:127-154`, `skills/dev-cycle/SKILL.md:446`

---

## Claim 29: "Superseded (2026-12-15): the added-lines rule this doc records never reached the default branch. The owner's Q-459 [3] replaced it with a filter on the answer reader"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's history and Q-459's answer.

`git log refs/heads/main -S GES_ADDED_AWK` prints nothing; `git merge-base --is-ancestor 6df3f0f4 refs/heads/main` fails; `git ls-tree refs/heads/main scripts/lib/git-exec-state.sh` prints nothing (commands run in the worktree, output read inline). Q-459 answered `[3]` (Claim 25).

**Evidence:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:3`, `docs/working/questions-archive.md:14529-14531`

---

## Claim 30: "(257 lines at the carry-over commit a51fee8b) ... Lines 109 to 253 are the added-lines rule: four awk programs ... and seven functions (`ges_entry`, `ges_at`, `ges_filed`, `ges_files`, `ges_refuse`, `ges_decline`, `ges_baseline`)"; and `check_answer`'s output list (`:15`); and `approval()` "`keep ID` required once `answer_word` has dropped an answers file's ` from PATH:LINE` suffix" (`:17`)

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:14-17`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at a51fee8b, the output shapes `check_answer` can print, and `approval()`'s suffix handling.

`git show a51fee8b:scripts/lib/git-exec-state.sh` is 257 lines; in lines 109 to 253 it defines `GES_OK_AWK` (116), `GES_ENTRY_AWK` (132), `GES_ADDED_AWK` (150), `GES_FILE_AWK` (162) and the seven functions at 170 to 215. `check_answer`'s last line: `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi` (`dev-cycle-read.sh:1490`). `approval()`: Claim 23.

**Evidence:** `$FC/ges-a51.sh` (the a51fee8b copy), `scripts/lib/dev-cycle-read.sh:1418-1491`, `scripts/build-loop.sh:1990-2009`

---

## Claim 31: "the last three tests of `test/scripts/git-exec-state.bats`: the scan beside a link, the reads run nothing, a comparison that fails"; "written only by `ges_baseline` (the baseline-mode test's 'writes only its own file')"; "The new rule is that pattern ..., and without its answers-file acceptance"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:23,27,31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the test order and names; nothing about what those tests prove beyond their titles.

The file's last three `@test` lines are `:266` "a scan beside a link to scripts/ ...", `:289` "the reads run nothing ...", `:302` "a comparison that fails is NOT checked ..."; `:253` `[ "$(snapshot)" == "$before" ]  # it writes only its own file`.

**Evidence:** `test/scripts/git-exec-state.bats:227-310`

---

## Claim 32: Failure-mode table, "`changed again` unless the heading names the current hash's first 16 digits; a case of the baseline-mode test" and "The `*)` arm refuses, naming the ID and saying the line has no known shape"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:87-88`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two rows; does not establish the `*)` arm's other two wordings (Claims 49, 50).

`test/scripts/git-exec-state.bats:241-245` asserts `changed again: ... not the ${h:0:16} in Q-001's heading`; E5 for the no-shape wording.

**Evidence:** `test/scripts/git-exec-state.bats:241-245`, `$FC/probe-arm.log`

---

## Claim 33: "the owner accepts with `Q-NNN: [1]` or `Q-NNN: keep` (`Q-NNN: [2]` declines)"; "The 7c entry is now a `you: judgment` entry ... the owner passed over 'a judgment entry' in Q-434 when an fyi answered `seen` was the alternative"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:112,114`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an ANSWERED entry; an open entry answered `[2]` in a file refuses until closed, then declines.

E2 case `Q-001: [2]` → declined; Q-434's options: Claim 25.

**Evidence:** `test/scripts/git-exec-state.bats:159-161`, `$FC/corpus.tsv`, `docs/working/questions-archive.md:13302-13316`

---

## Claim 34: Scan cost, "7 to 9 s warm and 19.75 s on a cold cache on this checkout (77 `.git` entries at 70 to 90 ms each; sections 1 to 7b take 1.4 s), and each worktree or cloned repo adds about 0.1 s. The override-log row of 2026-09-27 (...'revisit if a real checkout exceeds ~10 s per snapshot') is at its trigger. The section now prints its elapsed seconds."

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:115`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the numbers against pass 1's performance review, the 2026-09-27 row's text, and the printed time on the normal path; "at its trigger" holds through the cold run (19.75 s), not the warm ones (7.2 to 9.0 s); the elapsed line is not printed when the lib is missing or unparseable (`scripts/dev-cycle.sh:811`).

Performance review p1 `:35`: "`ges_run ges_section 0` alone 9.0 / 7.6 / 7.2 s on three warm runs; the first, cold-cache `ges_snapshot` took 19.75 s"; `:37`: "about 70–90 ms per `.git` entry", "adds about 0.1 s per digest"; `:14`: "77 `.git` entries". Override-log `:152`: "Revisit if a real checkout exceeds ~10 s per snapshot." E6: `Section 7c took 9 s.`

**Evidence:** `docs/reviews/performance-review-2026-12-15-git-exec-state-answer-filter-p1.md:14,35,37`, `docs/reviews/override-log.md:152`, `$FC/digest-full.out`

---

## Claim 35: "Two revisit triggers recorded in `docs/reviews/override-log.md` by this loop: the config values in a 7c entry are unsalted 16-digit hashes (...C5), and the differential test's run time (row C9)"

**Location:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:116`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of override-log rows this loop recorded with a revisit trigger; doc-only.

Five of the seven 2026-12-15 rows carry a "Revisit trigger:": A7 (`:1132`), C5 (`:1134`), C8 (`:1135`), C9 (`:1136`), C10 (`:1137`). The two named are real, but "Two" undercounts. Precise: "five, among them ...". Doc-only.

**Evidence:** `docs/reviews/override-log.md:1132-1138`

---

## Claim 36: "`--git-exec-baseline Q-NNN   (the one mode that writes: section 7c's baseline)`"

**Location:** `scripts/dev-cycle.sh:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers writes outside temp files across the modes' code paths in `dev-cycle.sh` and the lib; does not trace every helper of `dev-cycle-read.sh` for writes.

Header `:110`: "Read-only but for --git-exec-baseline: writes nothing to the repo (one temp file and temp directories ...)". The only `mktemp` in the script body is `qs_err` (`:467`, removed by trap); the lib's one non-temp write is in `ges_baseline` (`scripts/lib/git-exec-state.sh:151-152`).

**Evidence:** `scripts/dev-cycle.sh:110,234-239,467`, `scripts/lib/git-exec-state.sh:151-152`

---

## Claim 37: "The scan walks the whole checkout, about 0.1 s per repository or worktree in it: most of a digest's time, so it is shown."

**Location:** `scripts/dev-cycle.sh:813`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers this checkout on this host (9 s of about 11 s wall); the per-repository cost is pass 1's measurement, not re-measured here.

E6: digest 07:28:29Z to 07:28:40Z, `Section 7c took 9 s.`; per-repository figure: Claim 34.

**Evidence:** `scripts/dev-cycle.sh:811-814`, `$FC/digest-run.log`, `$FC/digest-full.out`

---

## Claim 38: What `Section 7c took N s.` measures: `ges_t=$SECONDS` set before `ges_recorded`, printed after `ges_run ges_section`

**Location:** `scripts/dev-cycle.sh:812-814`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the normal path and the paths where `ges_section` prints its own NOT checked (inside the `else`); the time is in whole seconds (`SECONDS`); it is not printed when `ges_ok` fails (lib missing, a link or unparseable).

```bash
# scripts/dev-cycle.sh:811-814
if ! ges_ok; then echo "**Git exec state was NOT checked** — lib/git-exec-state.sh is missing beside this script, a symlink, or does not parse"
else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true
  # The scan walks ...
  echo "Section 7c took $((SECONDS - ges_t)) s."; fi
```

So it includes `ges_recorded`, `ges_load` and the filter as well as the scan.

**Evidence:** `scripts/dev-cycle.sh:807-814`

---

## Claim 39: "A line ends ' from PATH:LINE' exactly when the entry is open (row 21); a bare 'keep ID', 'drop ID' or 'done ID' is an entry marked ANSWERED (row 22)."

**Location:** `scripts/lib/dev-cycle-read.sh:1368-1369`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every print site of `check_answer` (`:1421-1490`); contract comment, the code agrees with the direction `ges_baseline` relies on.

The suffix appears only at `:1490`, under `"$hit" == open` (suffix ⇒ open holds), and a bare `keep|drop|done` comes from `"$hit $a"` with `hit` from ANSWER_AWK, which prints `open` unless the header says ANSWERED (`:1227`), so the second sentence holds. The reverse of "exactly when" does not: an open entry with no file line prints `open ID` (`:1454`, `:1490`; E4 "OPEN entry, no answers file" → `open Q-001`), and an open entry can print a skip. Precise: "A line ends ' from PATH:LINE' only when the entry is open (row 21)". Doc-only (no code depends on the reverse direction).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1222-1228,1449-1455,1490`, `$FC/probe-answers.log`

---

## Claim 40: "(git-exec-state.bats, 'an open entry a file answers'): change them together"

**Location:** `scripts/lib/dev-cycle-read.sh:1370-1371`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the named case exists; it is a `both` case label inside the differential test, not an `@test` title.

`test/scripts/git-exec-state.bats:210`: `entry OPEN "$h"; afile 12-9-26 'Q-001: [1]'; both "an open entry a file answers" r` (two siblings at `:206`, `:208` extend the label).

**Evidence:** `test/scripts/git-exec-state.bats:206-211`

---

## Claim 41: "ges_tail HASH ENTRY: the section's closing lines (dev-cycle.sh prints its elapsed time after them)"

**Location:** `scripts/lib/git-exec-state.sh:81`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order on paths that call `ges_tail`; NOT checked paths return before `ges_tail` and the elapsed line follows their NOT checked line instead.

E6: `Git exec state hash: ...`, `Entry heading: ...`, then `Section 7c took 9 s.`.

**Evidence:** `scripts/lib/git-exec-state.sh:83,96,109`, `scripts/dev-cycle.sh:812-814`, `$FC/digest-full.out`

---

## Claim 42: "the pattern of build-loop.sh's approval() without its answers-file acceptance: ... 'keep ID from PATH:LINE' (an open entry an answers file answers, which approval() takes) refuses until the cycle closes the entry"

**Location:** `scripts/lib/git-exec-state.sh:116-118`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison of the raw line and `approval()`'s `answer_word` step; does not establish the closing step (Claim 56).

`ges_baseline` matches `"keep $1")` on the raw line (`:132`); `approval()` matches it after `answer_word` (`scripts/build-loop.sh:1996-2000`). E4: open entry with file `[1]` → refusal.

**Evidence:** `scripts/lib/git-exec-state.sh:130-143`, `scripts/build-loop.sh:1990-2009`, `$FC/probe-answers.log`

---

## Claim 43: "a bare 'keep ID' is an entry marked ANSWERED (check_answer's contract says so)"

**Location:** `scripts/lib/git-exec-state.sh:118`
**Type:** Invariant / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the contract sentence and the code path; see Claim 39.

`dev-cycle-read.sh:1368-1369`: "a bare 'keep ID', 'drop ID' or 'done ID' is an entry marked ANSWERED (row 22)", true per `:1227` and `:1490`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1227,1368-1369,1490`

---

## Claim 44: "This lib reads no line of the questions files or the answers files"

**Location:** `scripts/lib/git-exec-state.sh:120`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the lib's own code; `ges_recorded` reads cycle records (`docs/working/cycles/`), which are neither; the scan reads git config and hooks.

grep of the lib for `questions`, `human-author`, `answers` finds only comments and message text (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `scripts/lib/git-exec-state.sh:112,116-142`

---

## Claim 45: "so an answer is what check_answer reads: its leading option, whatever text follows it"

**Location:** `scripts/lib/git-exec-state.sh:120-121`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the option rule for `[N]`, digits and words; comment-only.

True for `[1]` with anything after it (E4: `Q-001: [1]no` and `Q-001: [1] no, revert it` → keep). For `1` and `keep` the text after matters: the word must be followed by the end, punctuation or a blank and a dash (`dev-cycle-read.sh:1176-1178`); E4: `Q-001: 1 yes` and `Q-001: keep it` → `unrecognized` → declined, while `Q-001: 1, yes` → keep. Precise: "its leading option (for `1` and `keep`, followed by the end, punctuation or a dash), whatever text follows it". Comment-only.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1168-1182`, `$FC/probe-answers.log`

---

## Claim 46: "and 'seen' or prose is unrecognized, which declines"

**Location:** `scripts/lib/git-exec-state.sh:121`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an entry marked ANSWERED; for an open entry a file answers `seen`, the result is a refusal, not a decline.

E4: ANSWERED `Q-001: seen` → `declined:`; open entry, file `seen` → `refuse baseline:`.

**Evidence:** `scripts/lib/git-exec-state.sh:133-134,142`, `$FC/probe-answers.log`

---

## Claim 47: Decline text, "(an answer that leads with [1], 1 or keep accepts; seen or prose picks no option)"

**Location:** `scripts/lib/git-exec-state.sh:134`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runtime text the cycle relays to the owner; message-only (the decision is `check_answer`'s, unaffected).

`Keep` and `KEEP` accept (E4, both `baseline written:`; OPTION_AWK lowercases, `:1170`). "Leads with 1" and "leads with keep" do not: `Q-001: 1 yes` and `Q-001: keep it` lead with them and read `unrecognized`, printing this same line that says they accept. Precise: "an answer that is [1] (any text after), or 1 or keep followed by the end, punctuation or a dash, accepts". Message-only, fails safe.

**Evidence:** `scripts/lib/git-exec-state.sh:133-134`, `scripts/lib/dev-cycle-read.sh:1168-1182`, `$FC/probe-answers.log`

---

## Claim 48: "answer_word (the reader lib) is the one classifier of an answers file's ' from PATH:LINE' suffix"; and what reaches the `*)` arm

**Location:** `scripts/lib/git-exec-state.sh:137`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the classification (the `${out/ "$1" / }` substitution only formats the message); every `*)` input that is not `open ID`, a `skip ID: ` line or one of the four bare words; `--git-exec-baseline` takes only `^Q-[0123456789]+$` (`scripts/dev-cycle.sh:147`), so ID-shaped oddities cannot reach it from the CLI.

`answer_word` (`dev-cycle-read.sh:1413-1415`) strips only `keep|drop|done|unrecognized ID from *`. So a non-option reading in the inner `*)` is always `unrecognized ID from ...`, an answers-file line; `open ID` and skips are handled by the outer arms first (`:135-136`). E5: `open Q-001 from ...`, `Keep Q-001`, empty, `skip Q-001 x`, `keep Q-0010` → "no known shape".

**Evidence:** `scripts/lib/git-exec-state.sh:131-143`, `scripts/lib/dev-cycle-read.sh:1410-1415`, `scripts/dev-cycle.sh:146-147`, `$FC/probe-arm.log`

---

## Claim 49: "an answers file answers it (...), and the cycle closes the entry first"

**Location:** `scripts/lib/git-exec-state.sh:141`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the inputs that print it (file `[1]`, `[2]`, `[3]`, `done`, `[1], but revert it`: E4) against the skill's close rule; message-only, the refusal itself is right.

For an option alone the skill closes the entry (`SKILL.md:447`). For a file line with text after the option, e.g. `Q-001: [1], but revert it` (E4: "an answers file answers it (keep from ...:1), and the cycle closes the entry first"), the same skill line says it "is not recorded or closed", so the message promises a close that will not happen. The lib cannot see the text. Precise: "... and the cycle closes the entry first if the line is the option alone". The same holds when the image guard keeps file answers open (`SKILL.md:1014-1015`). Message-only.

**Evidence:** `scripts/lib/git-exec-state.sh:141`, `skills/dev-cycle/SKILL.md:447,1014-1015`, `$FC/probe-answers.log`

---

## Claim 50a: "its answers file line (...) picks no option, so the cycle leaves the entry open"

**Location:** `scripts/lib/git-exec-state.sh:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which inputs print it (only `unrecognized ID from PATH:LINE`, Claim 48) and the skill's step 7 ("An `unrecognized` answer ... stay[s] open", `SKILL.md:1012-1013`).

E4: file `seen`, `looks fine`, `1 yes`.

**Evidence:** `scripts/lib/git-exec-state.sh:142`, `skills/dev-cycle/SKILL.md:1012-1013`, `$FC/probe-answers.log`

## Claim 50b: "a line that leads with [1], 1 or keep accepts"

**Location:** `scripts/lib/git-exec-state.sh:142`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Message-only.

E4: the file line `Q-001: 1 yes` leads with `1` and prints "... (unrecognized from ...:1) picks no option, ...: a line that leads with [1], 1 or keep accepts", contradicting itself on that input. A file `[1]` also does not accept directly: it refuses until the cycle closes the entry (Claim 49). Same fix as Claim 47. Message-only.

**Evidence:** `scripts/lib/git-exec-state.sh:142`, `$FC/probe-answers.log`

---

## Claim 51: Multi-line `--check-answer` output in the `*)` arm

**Location:** `scripts/lib/git-exec-state.sh:137-143`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that multi-line output is refused ("no known shape") except when the first line is `OPTION ID from ...`; then the refusal is two lines, which breaks the mode's "one line" contract but still refuses; real `check_answer` cannot print that (its paths pass `pathform`, no line break, per `scripts/build-loop.sh:1997`).

E5: `$'keep Q-001\nsecond line'` and `$'open Q-001\nx'` → "no known shape" (one line); `$'keep Q-001 from ...:1\nsecond line'` → a two-line "an answers file answers it (keep from ...:1 / second line)" refusal (`answer_word`'s `*` glob spans the newline).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1413-1415`, `$FC/probe-arm.log`

---

## Claim 52: "on 'changed' or 'no baseline' it prints an `Entry heading:` line, `Q-NNN · git-exec-state-` and the hash's first 16 digits"

**Location:** `skills/dev-cycle/SKILL.md:446`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers first run, a missing baseline after a recorded hash, and a change; a data-only-key change alone prints no heading.

`ges_tail "$h" 1` on both no-baseline paths (`git-exec-state.sh:96`), `e=1` on a change (`:104`). E6 shows the first-run heading; E1 tests 1 and 8 pass on the others.

**Evidence:** `scripts/lib/git-exec-state.sh:83,89-109`, `$FC/digest-full.out`, `$FC/bats-full.log`

---

## Claim 53: "run `dev-cycle.sh --git-exec-baseline Q-NNN` ... (one answer line, exit 0)"

**Location:** `skills/dev-cycle/SKILL.md:446`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every real input tried (21 cases in E4); bad usage or no default branch exit 1 (`scripts/dev-cycle.sh:112-114`), and Claim 51's stubbed shape prints two lines.

E4: every run printed one line and `[exit 0]`.

**Evidence:** `scripts/dev-cycle.sh:237-239`, `$FC/probe-answers.log`

---

## Claim 54: "file one `you: judgment` entry under that heading ..., with two options: `[1] accept` ... and `[2] not accepted`"

**Location:** `skills/dev-cycle/SKILL.md:446`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that such an entry, with the 7c heading, passes `scripts/questions.sh check`, with prose options and with a table; does not establish the global entry grammar's options table, which `check` does not enforce and the skill line does not name (`~/.claude/CLAUDE.md`: "The options table is the format, not a suggestion").

E8: `✓ questions: structure valid, indexes current`, exit 0, for both forms; the heading passes `^### Q-[0-9]{3} · [a-z0-9-]+$` (`scripts/questions.sh:428`).

**Evidence:** `scripts/questions.sh:381-470`, `$FC/probe-qcheck.log`

---

## Claim 55: "(marked ANSWERED, its answer leading with `[1]`, `1` or `keep`)"; "The reader takes an answer's leading option and none of the text after it"; "(a `[1]` or `keep` there accepts)"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill's three restatements of the option rule; doc-only (step 7 states the rule exactly at `:994-995`).

Same evidence as Claim 45: `1 yes`, `keep it` read `unrecognized`. Also "`[1]` or `keep` there accepts" of an answers file holds only once the cycle closes the entry (the mode refuses an open entry). Precise: point to step 7's option rule ("1 or `keep` followed by the end, `.,;:!)*` or a blank and a dash"). Doc-only.

**Evidence:** `skills/dev-cycle/SKILL.md:447,994-995`, `scripts/lib/dev-cycle-read.sh:1168-1182`, `$FC/probe-answers.log`

---

## Claim 56: "close it as step 7 closes a file answer (under the same image guard) and land it with `--file-answered`"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the cross-reference and the flag's existence; does not trace `--cycle-diff`'s `file_cleared` for an entry tied to no brief; doc-only (wording mostly carried from f9b1bac7).

The image guard exists (`:1014`: "while `grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` exits non-zero") and `--file-answered` exists in `scripts/build-loop.sh` (`--cycle-diff`, `--land-cycle`: `:12-13`, `:915`), not in `dev-cycle.sh`. But step 7's close is conditioned on the brief bookkeeping: "When OPTION is `keep`, `drop` or `done` and the ID goes on an `Applied:` line below, close the entry" (`:1008-1009`), and a 7c entry belongs to no brief and has no `Applied:` line. Precise: "close it with step 7's mechanics (Status ANSWERED and `Q-NNN: [N] (from PATH:LINE)`), though it goes on no `Applied:` line". Doc-only.

**Evidence:** `skills/dev-cycle/SKILL.md:1003-1015`, `scripts/build-loop.sh:12-13,915,2934,3048-3060`

---

## Claim 57: "`--approved`'s check without its answers-file acceptance"; "the baseline mode refuses an open entry, so it runs at the next iteration"; "`declined:` with `drop` (the owner's [2])"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison (Claim 42), an open entry's refusal (E4), and `[2]` → `drop` → declined (E2); the "next iteration" timing is procedure, not code.

**Evidence:** `scripts/lib/git-exec-state.sh:131-135`, `$FC/probe-answers.log`, `$FC/corpus.tsv`

---

## Claim 58: "`declined:` with any other reading (an entry closed on `seen` or prose)"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the readings a `declined:` can carry; doc-only.

`declined:` carries `drop`, `done` or `unrecognized` (`git-exec-state.sh:133`). E4: `Q-001: [3]` and `Q-001: done` → "reads done to --check-answer". The gloss names only `seen` and prose; an entry answered `[3]`/`done` (an option the two-option entry does not offer) also lands here, and an ANSWERED entry with no answer line reads `unrecognized` (E2 "marked ANSWERED with no answer line"). The route (revert nothing, ask again) fits all of them. Precise: "(`done`, or an entry closed on `seen`, prose or no answer line)". Doc-only.

**Evidence:** `scripts/lib/git-exec-state.sh:133-134`, `$FC/probe-answers.log`, `$FC/corpus.tsv`

---

## Claim 59: "The scan's attribute text GES_PERL parses: a link's target is hashed (the loop-worktrees test holds the layout formats)."

**Location:** `test/scripts/git-exec-state.bats:64-65`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the assertion and the reference (Claim 7); does not cover the config `file MODE HASH` form.

The assertion requires `hooks/pre-push  link -> #` followed by ` file ` and no `hook.sh`; test 1 passes (E1).

**Evidence:** `test/scripts/git-exec-state.bats:19,64-65`, `$FC/bats-full.log`

---

## Claim 60: Test title "the baseline mode writes only under a heading that pins the current hash (another heading refuses, another hash is changed again) and writes only its own file; a missing baseline after a recorded hash is a change"

**Location:** `test/scripts/git-exec-state.bats:227`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each clause against the assertions; "writes only under" is shown by the six non-7c headings and the changed-again case, not exhaustively.

`:230` missing baseline → `changed: the baseline ... missing`; `:235-238` six headings → `refuse baseline: ... not a git exec state entry`; `:244` `changed again:`; `:251-253` a write and an unchanged snapshot of `.git` and `$HOME`. Passes (E1).

**Evidence:** `test/scripts/git-exec-state.bats:227-254`, `$FC/bats-full.log`

---

## Claim 61: Test title and comment "the scan and each file it sources are loaded by ges_load, staged by install.sh and GATE_CODE"; "three lists that move together"

**Location:** `test/scripts/git-exec-state.bats:255-264`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test detects; test-only.

E3: the test fails when `cc-gitdir.sh` leaves `ges_load`, either file leaves `install.sh`, or `gitdir` leaves GATE_CODE (m2 to m5). It passes (m1) when `ges_load`'s checked list drops the scan itself (`for f in "${GES_SCAN%/*}/cc-gitdir.sh"`): the window `grep -B1 -A3 '^ges_load()'` includes line 13, `GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh"`, which supplies `/cc-exit-scan.sh` whatever the loop holds. The scan is still sourced (`:20`), so the title is true; the not-a-link and parse check for the scan is unguarded. Also, `sed -n 's/^source .*\/\([a-z-]*\.sh\)"$/\1/p'` finds only `source "...name.sh"` lines, so a second sourced file written another way (`.`, a trailing comment) would not be enumerated. Test-only.

**Evidence:** `test/scripts/git-exec-state.bats:255-265`, `scripts/lib/git-exec-state.sh:13-21`, `devcontainer-config/cc-exit-scan.sh:12`, `$FC/tie-mutants.log`

---

## Claim 62a: Commit messages b1c37eac, 7397ff0e, 2b75de53: their statements, including "Size: 683 code lines against main"

**Location:** commits b1c37eac, 7397ff0e, 2b75de53 (`git log -3 --format=%B`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet against the diff (rows named, the changes listed, "six candidates", "four awk programs and seven functions", "tests named", "a superseded line", the 2b75de53 row tally and "C8's first candidate was checked by a probe"); the last of these agrees with the rubric, not with the override row's "third" (Claim 17b).

`git diff --numstat refs/heads/main...b1c37eac -- . ':!docs'` (cwd the worktree, run 07:29Z, output read inline): 620 added + 63 deleted = 683 over 11 files. Section 9's table has six rows a to f (`research-2026-12-07:295-300`). 2b75de53's tally matches the rubric's Status cells (`:60-96`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:60-96`, `docs/working/research-2026-12-07-git-exec-state-c2.md:295-300`

## Claim 62b: b1c37eac Notes, "the handoff marker says how to go back"

**Location:** commit b1c37eac
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the marker's existence at HEAD; the research doc (`research-2026-12-15:114`, "Going back is one word and one sentence of the skill") does say how.

No handoff marker exists on the branch at 2b75de53 (paraphrased — no quote available because the claim covers absence: the branch has no marker commit). It is written at the loop's end; check it then.

**Evidence:** `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:114`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 19a** (`docs/reviews/override-log.md:1138`): C11 row cites `git-exec-state.sh:151`, which is now `ges_baseline`'s mktemp; `ges_run` is `:156-158`. Doc-only.
- **Claim 20** (`docs/working/research-2026-12-07-git-exec-state-c2.md:133`): the unit's "For the dev cycle" still says "file the `you: fyi` entry". Doc-only.

### Mostly Accurate
- **Claim 17b** (`docs/reviews/override-log.md:1135`): "the third candidate" is the rubric's and commit's "first". Doc-only.
- **Claim 27** (`docs/working/research-2026-12-07-git-exec-state-c2.md:313`): 5 of the 44 "objection" cases carry `seen`/`Q-002` text, not an objection. Doc-only.
- **Claim 35** (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:116`): "Two revisit triggers"; this loop's rows carry five. Doc-only.
- **Claim 39** (`scripts/lib/dev-cycle-read.sh:1368`): "exactly when" holds one way only (open entries also print `open ID`); "only when" is precise. Comment-only.
- **Claim 45** (`scripts/lib/git-exec-state.sh:120-121`): "its leading option, whatever text follows it" misses that `1`/`keep` need end, punctuation or a dash after them. Comment-only.
- **Claim 47** (`scripts/lib/git-exec-state.sh:134`): decline text "leads with [1], 1 or keep accepts" is false for `1 yes`, `keep it`. Message-only, fails safe.
- **Claim 49** (`scripts/lib/git-exec-state.sh:141`): "the cycle closes the entry first" is printed for `[1], but revert it`, which the skill says is not closed. Message-only.
- **Claim 50b** (`scripts/lib/git-exec-state.sh:142`): "a line that leads with [1], 1 or keep accepts" printed for the file line `Q-001: 1 yes`. Message-only.
- **Claim 55** (`skills/dev-cycle/SKILL.md:447`): three restatements of the option rule with the same imprecision. Doc-only.
- **Claim 56** (`skills/dev-cycle/SKILL.md:447`): step 7's close is conditioned on an `Applied:` line a 7c entry never has. Doc-only.
- **Claim 58** (`skills/dev-cycle/SKILL.md:447`): the `declined:` gloss omits `done` and an entry with no answer line. Doc-only.
- **Claim 61** (`test/scripts/git-exec-state.bats:255-264`): the tie test passes when `ges_load` stops checking the scan itself (the GES_SCAN definition line satisfies the grep). Test-only.

### Unverifiable
- **Claim 62b** (commit b1c37eac): "the handoff marker says how to go back": no marker exists yet; check at the loop's end.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/code-fact-check-report.md, structured per the code-fact-check skill, with a verdict on every checkable claim the fix round added or changed.
- Answered: yes
- Out of scope: claims in the unchanged parts of the branch, except where this round's change makes them stale (Claim 20); pass-1 reports (context only).
- Escalate: nothing blocking. Twelve doc, message or test wordings to tighten (no behavioural mismatch found). The two worth acting on: Claims 47/50b/55, where the runtime text and the skill misstate the option rule for `1`/`keep`; and Claim 61, where the tie test does not guard the scan's own entry in `ges_load`.
- Questions I would have asked: none.
- Decisions I made: execution logs are kept in the scratch directory, not `docs/reviews/execution-logs/`, because the review rules allow no other file in the worktree. The header puts `**Commit:**` below the skill's required first heading. The hallucination-pattern log is not appended: there are no Incorrect verdicts.
