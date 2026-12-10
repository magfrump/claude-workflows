Commit: fc38bad5
# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-09-answers-file-close-line, branch feat/answers-file-close-line)
**Scope:** full branch, `git diff 08a8cd088a87ca52b1fcd43552789f27f51bea31..HEAD -- . ':!docs/reviews'` (9 files), plus the branch's five commit messages (history: recorded only). Confirming pass, replicate 3 of 3, delivery mode self-read.
**Checked:** 2026-12-09
**Total claims checked:** 31
**Summary:** 26 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 8 patterns). No claim below matches a logged pattern; the closest class ("a name asserted without running it", the `build-loop.sh --check-answer` entry) was checked by running every command and test cited (claims 6, 8, 24). No fabricated symbol, flag or API was found, so no log entry is due.

Execution provenance (all runs cwd `/workspace/.worktrees/wt-2026-12-09-answers-file-close-line` unless noted; outputs under `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-answers-file-close-line/review-3/code-fact-check-report-2026-12-09-answers-file-close-line-confirm-r3/`, called `$S` below):
- E1: `timeout 900 bats -f 'answers-file-close-line' test/scripts/build-loop-orchestrator.bats test/scripts/dev-cycle.bats` at 2026-12-10T03:03:01Z, exit 0, `1..6`, all ok. Output: `$S/bats-new.txt`.
- E2: probe `timeout 300 bats -f PROBE test/scripts/probe.bats`, cwd `$S/probe` (a copy of `build-loop-orchestrator.bats` with its fixture load and `BATS_TEST_DIRNAME` pointed at this worktree, plus three PROBE cases that print and fail on purpose so bats shows their output; the copy was removed after the run) at 2026-12-10T03:03:46Z, exit 1 by design. Output: `$S/probe-out.txt`; case source: `$S/probe/test/scripts/probe.bats.txt`.
- E3: `timeout 580 bats --jobs 8 test/scripts/dev-cycle.bats test/scripts/build-loop-orchestrator.bats test/scripts/board.bats test/scripts/build-loop-merge.bats test/scripts/questions-counts.bats` at 2026-12-10T03:05:12Z, exit 0, `1..296`, 296 ok. Output: `$S/bats-suites.txt`.
- E4: `grep -inE 'answers-file|answers file|cycle-diff|check-answer|check_answer|file-answered|QDIFF' docs/failure-patterns.md` at 2026-12-10T03:04Z, exit 0; matches lines 339 (FP-197), 342 (FP-200), 349 (FP-207), 350 (FP-208) only. Re-runnable as is; output was inline (copy of the base file at `$S/fp.md`).
- E5: `grep -c -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` at 2026-12-10T03:04Z: printed `0`, exit 1 (the installed image lacks the flag, as of that time). Re-runnable as is.

No process started here is still running (`ps` checked before this report; every run was foreground under `timeout`).

---

## Claim 1: "the gate lands that close only with `--file-answered Q-NNN`, after rebuilding the line from `check_answer` on main's commit ... an ID in both flags refuses, because `--answered` skips every check"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row's description of the gate (flag required, line rebuilt from `check_answer` on main, both-flags refusal) and `check_answer` row 20's skip; does not establish the row's attributions to owner feedback (claim 3) or its residual-risk judgments, which are design statements.
**Legibility-target:** for-orchestrator-synthesis

The QDIFF_AWK END chain routes a flagged ID to `fileclosed` and prints `file`, and `questions_rules` then calls `file_cleared`, which runs `check_answer` and compares:

```bash
# scripts/build-loop.sh:3053-3060
  check_answer "$1" > "$GATE_TMP/cy.fa"; raw="$(< "$GATE_TMP/cy.fa")"
  r="$(answer_word "$raw" "$1")"
  case "$r" in "keep $1") n=1 ;; "drop $1") n=2 ;; "done $1") n=3 ;; *) n="" ;; esac
  ...
  r="$1: [$n] (from ${raw#"$r from "})"
  [[ "$3" == "$r" ]] || { echo "refuse docs/working/$2: ..."; return 1; }
```

The both-flags refusal is `scripts/build-loop.sh:2931` (`"refuse HEAD: --file-answered $id is also in --answered, which skips every check; ..."`), and QDIFF_AWK's `ok` branch skips every check (`scripts/build-loop.sh:2742`, `if (id in ok) { ...; continue }`). E1 case 1 lands a close with the flag and refuses it without; E2 case D prints only the both-flags refusal.

**Evidence:** `scripts/build-loop.sh:2738-2754`, `scripts/build-loop.sh:2928-2933`, `scripts/build-loop.sh:3050-3061`, `scripts/build-loop.sh:3110-3121`, `$S/bats-new.txt`, `$S/probe-out.txt`

---

## Claim 2: "besides the in-session answers D8 lets it write under `--answered`, the cycle writes no answer line but the two the gate re-checks itself (row 82's image-lag close and this one)"

**Location:** `docs/decisions/log.md:117`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate's no-`--answered` passes for an entry whose answer lines change (only `cleared` and `fileclosed`, plus a `--migrated` move that must keep answer lines); does not establish what a session actually writes, which only the skill text governs.
**Legibility-target:** for-orchestrator-synthesis

In the END chain, an entry whose key lines changed and that is not in `ok` passes only through the `mk` branch (which requires `keysig`, i.e. answer lines and Status kept), `cleared(id)` (the image-lag close) or the `fok` branch's `fileclosed` (`scripts/build-loop.sh:2743-2751`); everything else prints `unflagged` or `gone`. Quoted:

```awk
# scripts/build-loop.sh:2748-2751
    } else if (cleared(id)) { print id " " nf[id] " clear " cc " " cm; continue }
    else if (id in fok) { w = fileclosed(id); if (w == "") print id " " nf[id] " file - " fl; else ...; continue }
    else if (fileclosed(id) == "" && index(fl, " (from docs/human-author/answers-")) { print id " " nf[id] " unflagged"; continue }
    print id " " ((id in nf) ? nf[id] : of[id]) " gone"
```

**Evidence:** `scripts/build-loop.sh:2738-2754`

---

## Claim 3: Row 94's sources: "Behemoth Arsenal feedback F-005 and F-006 (16 and 10 entries left OPEN) and four entries here (Q-422, Q-424, Q-430, Q-431) open for 13 iterations until hand commit d6cfb215 ... candidate C (Path A) ... (Q-358's stated residual)"

**Location:** `docs/decisions/log.md:117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the existence of commit d6cfb215 and its subject naming the four IDs, the four entries in the archive, the design doc's F-005/F-006 counts and its "Path A, C" decision, and Q-358's stated hand-session residual; does not establish the "13 iterations" count (not recounted from cycle records) or the counts in the external feedback file itself.
**Legibility-target:** for-author

`git log -1 d6cfb215` prints `docs(questions): record answers-12-7-26 for Q-422, Q-424, Q-430, Q-431`; each of the four has one `### Q-NNN ` heading in `docs/working/questions-archive.md` and none in `questions.md`. The design doc reads "entries (F-005) and 10 (F-006)" (`docs/working/research-2026-12-09-answers-file-marks-answered.md:106`) and "Decision: **Path A, C.**" (`:206`). Q-358's archived entry states the residual: "a stranger's text that reaches a hand session ... could try to get that session to commit an `answers-*` file, which the gate would then read as your answer, approving a merge" (`docs/working/questions-archive.md`, Q-358's "What an attacker would want here" line).

**Evidence:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:106`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:206`, `docs/working/questions-archive.md` (Q-358 entry)

---

## Claim 4: "Status: done"

**Location:** `docs/working/briefs/2026-12-09-answers-file-close-line.md:3`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the brief asks for exactly this change ("In the change that merges this work, change this brief's status line from open to done"); does not establish that every acceptance criterion is met (the rest of this report bears on that).
**Legibility-target:** for-orchestrator-synthesis

The base brief's last criterion reads "In the change that merges this work, change this brief's status line from open to done." (`git show 08a8cd08:docs/working/briefs/2026-12-09-answers-file-close-line.md`, acceptance criteria list); the branch changes `Status: open` to `Status: done` and nothing else in the file (diff hunk `@@ -1,6 +1,6 @@`).

**Evidence:** `docs/working/briefs/2026-12-09-answers-file-close-line.md:3`

---

## Claim 5: "a second exception: an entry step 7 acted on from an owner's answers file closes with Status ANSWERED and one line `Q-NNN: [N] (from PATH:LINE)`, landed with `--file-answered Q-NNN`, which `--cycle-diff` accepts only when that line equals the one `check_answer` gives on main's commit"

**Location:** `docs/working/plan-build-loop-handoff.md:97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--cycle-diff`'s acceptance rule; does not establish the rule's other refusals (an answer line already on the base, a shape change), which the note does not list, nor `--land-cycle`, which applies the same rule (E1 case 1) though the note names only `--cycle-diff`.
**Legibility-target:** for-author

The rule is `file_cleared`'s byte comparison quoted in claim 1 (`scripts/build-loop.sh:3059-3060`); `check_answer` reads `MAIN_SHA` (`scripts/lib/dev-cycle-read.sh:1426`, `git cat-file blob "$MAIN_SHA:$f"`). E1 case 2 refuses another option, another line and another path with the "is not ... which --check-answer's ... gives" message.

**Evidence:** `scripts/build-loop.sh:3050-3061`, `scripts/lib/dev-cycle-read.sh:1426`, `$S/bats-new.txt`

---

## Claim 6: "Failure-pattern grep: FP-197, FP-200, FP-207, FP-208" with the command and the four glosses

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:9-24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the quoted command returns exactly those four IDs and that each gloss matches the entry's symptom slug; does not establish the docs' FP entries' own accuracy.
**Legibility-target:** for-author

E4 returns only lines 339, 342, 349, 350. The slugs read: FP-197 `answers-file-parser-passed-over-any-line-...-so-a-typed-answer-with-no-colon-was-dropped`, FP-200 `...turned-the-owners-answers-file-into-a-page`, FP-207 `one-entrys-answer-check-skip-...-ended-the-boards-listing-of-the-whole-project`, FP-208 `board-answer-classified-the-answers-file-from-suffix-with-its-own-glob-beside-the-libs-answer_word` (`docs/failure-patterns.md:339,342,349,350`). The FP-208 gloss's mechanism holds: `file_cleared` splits with `answer_word` (`scripts/build-loop.sh:3054`), and row 20 compares a prefix and a digits-`)` tail (`scripts/lib/dev-cycle-read.sh:1470`). The FP-207 gloss's `UNREADABLE` line exists (`scripts/lib/board-collect.sh:30`, `#                              UNREADABLE ID (check_answer: ...)`).

**Evidence:** `docs/failure-patterns.md:339`, `docs/failure-patterns.md:342`, `docs/failure-patterns.md:349`, `docs/failure-patterns.md:350`, `scripts/lib/board-collect.sh:30`

---

## Claim 7: "What was built" and "Design choices" (flip factored out of cleared; fileclosed after the --migrated branch and the image-lag close; wantrec opt-in so `opened_of` is unchanged; unused or repeated ID ignored; the line may sit anywhere; the `)`/` from ` name case unreachable because `pathform` allows only `[A-Za-z0-9._/-]`)

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:26-56`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed build item against the code and the bats cases; does not establish the doc's statement that none of the design choices had 3+ viable options.
**Legibility-target:** for-author

`flip` is called by both `cleared` and `fileclosed` (`scripts/build-loop.sh:2707`, `:2720`). `opened_of` takes everything after the second line and requires a bare date: `r="${r#*$'\n'*$'\n'}"; [[ "$r" =~ ^[0123456789]{4}-...$ ]]` (`scripts/lib/board-collect.sh:105-107`), and it calls ANSWER_AWK without `-v wantrec=1` (`:104`). `NAMECHARS='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-'` (`scripts/lib/dev-cycle-read.sh:208`). A closing line at the entry's end lands (E2 case A: `status 0: ok`). Repeated and unused IDs: E1 case 1 (`--file-answered Q-001 --file-answered Q-001`, `--file-answered Q-007`). The pathform refusal: E1 case 3.

**Evidence:** `scripts/build-loop.sh:2691-2732`, `scripts/lib/board-collect.sh:102-108`, `scripts/lib/dev-cycle-read.sh:208-216`, `$S/bats-new.txt`, `$S/probe-out.txt`

---

## Claim 8: Pre-mortem families 3-9 and their "Tested" claims, including "`rubric-check.sh` closes a row only on keep, drop, done or unrecognized (read at `scripts/lib/rubric-check.sh:333-334`)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:62-87`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each "Tested" claim against a real bats case (family 3: side-only answers file, two refusals; 5: t19; 7: unflagged under `--answered` and both flags; 8: Q-008 held; 9: `questions.sh migrate` output gives `gone`) and the cited rubric-check lines; does not establish family 1's residual (a design judgment) or family 9's timing paragraph beyond the two lines quoted.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/rubric-check.sh:333-334` read `out="$(check_answer "$x")" || out=""; qdone[$x]=n; out="$(answer_word "$out" "$x")"` and `case "$out" in "keep $x"|"drop $x"|"done $x"|"unrecognized $x") qdone[$x]=y ;; esac`. The cases are in the branch's tests (`test/scripts/build-loop-orchestrator.bats:619-621` side file, `:623-624` both flags and `--answered` alone, `:637` Q-008, `:649-654` migrate; `test/scripts/dev-cycle.bats:680-712` t19), all passing in E1. Family 9's timing: `[[ "$LAND_MAIN" == "$MAIN_SHA" ]] || { echo "refuse HEAD: the default branch is at $MAIN_SHA, not --main's $LAND_MAIN; ..."` (`scripts/build-loop.sh:3136`). Family 8's "any answer-labelled line" is exact: the held test fires even on another ID's line (E2 PROBE1; see claim 17).

**Evidence:** `scripts/lib/rubric-check.sh:333-334`, `scripts/build-loop.sh:3136`, `test/scripts/build-loop-orchestrator.bats:610-654`, `test/scripts/dev-cycle.bats:680-712`, `$S/bats-new.txt`

---

## Claim 9: "See the review rubric and the final gate output in the commit log."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:92`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five commit bodies on the branch at fc38bad5; does not establish whether the merge commit that lands the branch will carry a gate output.
**Legibility-target:** for-author

None of the five bodies (`git log --format=%b 08a8cd08..fc38bad5`) holds test or gate output: they carry a prose summary, `Confidence:` and `Notes:` lines and trailers, for example fbc0b3a1's `Notes: scripts/dev-cycle.sh usage summary left as is (outside the brief).` and fc38bad5's `Notes: Status line only.` A reader following the pointer finds no gate output. Fix: name where the output is (a file, or the land commit), or quote the `1..N` line.

**Evidence:** commit bodies of bccd0142, 16b9326b, fbc0b3a1, 980000fc, fc38bad5

---

## Claim 10: Header on `--file-answered`: "an open entry whose BASE copy holds no answer line may change, among its key lines ..., only by its Status OPEN to ANSWERED and one line "ID: [N] (from PATH:LINE)" added, N 1, 2 or 3, which must equal, byte for byte (a trailing CR dropped, as every reader drops it), the line built from --check-answer ID ... a repeat or an unused one is ignored"

**Location:** `scripts/build-loop.sh:243-266`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the accepted shape, the option mapping, CR handling in both readers and the repeat/unused rule; does not establish the refusal wording (claims 11, 17).
**Legibility-target:** for-orchestrator-synthesis

`fileclosed` requires the base to have no `a` line (`if (fa) return "held"`), exactly one flipped Status (`if (fc != 1 || !(id in in2)) return "shape"`), and exactly one added line matching `index(x, "a" id ": [") == 1 && substr(x, q + 5, 1) ~ /^[123]$/ && substr(x, q + 6, 8) == "] (from " && x ~ /\)$/`, with the rest equal to the flipped base (`return (met == 1 && r == e) ? "" : "shape"`) (`scripts/build-loop.sh:2706-2717`). Both readers drop a CR: QKEYS_AWK `{ sub(/\r$/, "") }` (`scripts/build-loop.sh:2629`), ANSWER_AWK `{ sub(/\r$/, "") }` (`scripts/lib/dev-cycle-read.sh:1190`). Only heading, Needs and answer lines are key lines (`scripts/build-loop.sh:2631-2636`), so body lines are free. E1 cases 1-3 pin the shape.

**Evidence:** `scripts/build-loop.sh:2627-2637`, `scripts/build-loop.sh:2706-2717`, `scripts/lib/dev-cycle-read.sh:1190`, `$S/bats-new.txt`

---

## Claim 11: "That close with its line citing docs/human-author/answers-, without the flag (on an entry no --migrated pattern marks) or under --answered alone, refuses naming --file-answered."

**Location:** `scripts/build-loop.sh:258-262`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both unflagged branches and the `--migrated` precedence; does not establish that other `--answered` changes are refused (they are not, as the header and research doc say).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/build-loop.sh:2742
    if (id in ok) { if (!(id in fok) && fileclosed(id) == "" && index(fl, " (from docs/human-author/answers-")) print id " " nf[id] " unflagged"; continue }
```

The no-flag branch (`:2750`) sits after `if (id in mk) {...}`, whose else chain it belongs to, so a marked entry never reaches it. `fl` is a global, but `fileclosed` returns `""` only when `met == 1`, i.e. after setting `fl` for this ID (`:2713`), so no stale value is read. E2 case B: a no-flag close citing `docs/human-author/answers-foo` refuses as `unflagged`; E1 case 2: `(from the chat)` with no flag refuses as `gone`. The message (`scripts/build-loop.sh:3118`) names `--file-answered $i, never --answered`.

**Evidence:** `scripts/build-loop.sh:2738-2754`, `scripts/build-loop.sh:3118`, `$S/probe-out.txt`, `$S/bats-new.txt`

---

## Claim 12: "when the answer came from an owner's answers file and the entry is still open, MERGE_WHY ends " (from PATH:LINE)" (a closed one reads as its recorded line)"

**Location:** `scripts/build-loop.sh:1986-1988`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `approval()`'s from-suffix; does not establish MERGE_WHY when row 20 skips a closed entry (the skip text is used, `"skip $1: "*` branch).
**Legibility-target:** for-author

`[[ "$raw" == "$r" ]] || from=" (from ${raw#"$r from "})"` (`scripts/build-loop.sh:1997`); `check_answer` prints the `from` form only for an open entry: `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi` (`scripts/lib/dev-cycle-read.sh:1485`), and for a closed entry `hit` is the entry's own recorded reading.

**Evidence:** `scripts/build-loop.sh:1989-2008`, `scripts/lib/dev-cycle-read.sh:1484-1485`

---

## Claim 13: QDIFF_AWK comment: "A third passes only for an ID in fids (--file-answered), after the two above, so an ID also --migrated is held to keysig and fails closed ... Printed "ID F file - LINE" ... "ID F filebad held" ... or "ID F filebad shape" ... prints "ID F unflagged" ... Any other shape under --answered lands on the session's word"

**Location:** `scripts/build-loop.sh:2653-2666`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed forms and the order; does not establish what is printed for an ID in both lists (nothing here: `!(id in fok)` suppresses `unflagged`, and the refusal comes from `cycle_rules`, claim 15), which the comment leaves implicit.
**Legibility-target:** for-orchestrator-synthesis

The print forms are at `scripts/build-loop.sh:2742`, `:2749`, `:2750` (quoted in claims 2 and 11); `questions_rules` reads them as `while read -r i f k c m` and calls `file_cleared "$i" "$f" "$m"` for `file` (`:3112-3114`). E1 case 4 shows a `--migrated` + `--file-answered` close refused as `gone`; E1 case 2 shows `(from the chat)` landing under `--answered`.

**Evidence:** `scripts/build-loop.sh:2738-2754`, `scripts/build-loop.sh:3110-3121`, `$S/bats-new.txt`

---

## Claim 14: "flip(id): key lines of id on the base, each Status OPEN made ANSWERED; sets fc ..., fa ... and fslug" (and the image-lag close is unchanged by the refactor)

**Location:** `scripts/build-loop.sh:2688-2690`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `flip`'s outputs and that `cleared` computes the same expected copy and slug test as before (the removed lines in the diff); does not establish anything about QDIFF_AWK's `fld` global, shared as before with `answered` and `keysig`.
**Legibility-target:** for-orchestrator-synthesis

`cleared` now reads `e = flip(id); slug = fslug` then `if (fc != 1 || !(slug == "image-lag" || ...)) return 0` (`scripts/build-loop.sh:2720-2721`); the removed body computed `e`, `c` and `slug` by the same loop (diff hunk at old `:2653-2665`). `fa` is set only by `if (substr(x, 1, 1) == "a") fa = 1` (`:2696`) and not read by `cleared`. The image-lag cases pass in E3 (296 ok).

**Evidence:** `scripts/build-loop.sh:2691-2732`, `$S/bats-suites.txt`

---

## Claim 15: "--answered skips every check of its IDs (QDIFF_AWK's ok): a file-read ID there would land unchecked." (the both-flags check)

**Location:** `scripts/build-loop.sh:2928-2933`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the check's refusal and that it runs after `mig_rules` and before `questions_rules`; does not establish ordering against the path rules in between (they still run, and `bad=1` keeps the verdict a refusal).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/build-loop.sh:2929-2932
  for id in $(printf '%s\n' "${FILE_ANSWERED[@]}" | LC_ALL=C sort -u); do
    for k in "${ANSWERED[@]}"; do
      [[ "$k" != "$id" ]] || { echo "refuse HEAD: --file-answered $id is also in --answered, ..."; bad=1; break; }
```

`questions_rules` is called at `:2996`. E2 case D: the both-flags call prints only that line, exit 2.

**Evidence:** `scripts/build-loop.sh:2924-2996`, `$S/probe-out.txt`

---

## Claim 16: "file_cleared ID F LINE: ... "OPTION ID from SRC" (OPTION keep, drop or done) builds "ID: [N] (from SRC)", N the option's number, compared byte for byte. answer_word splits SRC off, as approval() does, so the suffix has one parser (FP-208)."

**Location:** `scripts/build-loop.sh:3045-3049`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the build and comparison and the refusals for a non-file or non-option reading; does not establish behavior when `check_answer` itself fails (its output is read from the file whatever its status, as `approval()` does).
**Legibility-target:** for-author

Quoted in claim 1 (`scripts/build-loop.sh:3053-3060`); `answer_word` is `case "$1" in "keep $2 from "*|...) printf '%s\n' "${1%% from *}"` (`scripts/lib/dev-cycle-read.sh:1409`). E1 case 2: an `unrecognized ... from` reading and an `open` reading both refuse with "not keep, drop or done from an answers file".

**Evidence:** `scripts/build-loop.sh:3050-3061`, `scripts/lib/dev-cycle-read.sh:1408-1410`, `$S/bats-new.txt`

---

## Claim 17: Refusal "$i is in --file-answered, but its entry on the default branch already holds an answer line, which --check-answer would read before a closing line"

**Location:** `scripts/build-loop.sh:3116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when `held` fires and whether `check_answer` reads the base's line; does not establish how often an open entry holds another ID's `Q-NNN:` line at column 0 (the questions grammar discourages it).
**Legibility-target:** for-author

`held` fires on any key line of kind `a` on the base (`if (fa) return "held"`, `scripts/build-loop.sh:2708`), and QKEYS_AWK marks as `a` a `Q-` line of any ID: `if (t ~ /^Q-[0123456789]+:/ || ...) print id "\t" f "\ta\t" $0` (`:2636`). ANSWER_AWK reads only this ID's line: `if (index(line, id ":") == 1)` (`scripts/lib/dev-cycle-read.sh:1208`). So when the base line names another ID, `check_answer` does not read it. E2 PROBE1 adds the body line `Q-007: see that one` to open Q-001 on main: `--check-answer Q-001` prints `keep Q-001 from docs/human-author/answers-12-09-26.txt:2`, and the correct close is refused with this message. The refusal is right for this ID's own line or a `**Answer**` label (the tested Q-008 case). Precise version: "already holds an answer line (any `Q-NNN:` or `**Answer**` line)", with "which --check-answer would read" limited to this ID's line or a label.

**Evidence:** `scripts/build-loop.sh:2636`, `scripts/build-loop.sh:2706-2709`, `scripts/build-loop.sh:3116`, `scripts/lib/dev-cycle-read.sh:1206-1210`, `$S/probe-out.txt`

---

## Claim 18: "no legitimate existing use of --answered or of a no-flag change is newly refused or misdirected; image-lag closes unchanged" (focus claim 2)

**Location:** `scripts/build-loop.sh:2740-2751`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old `(id in ok) || o[id] == nw[id]` skip, now split, and the old no-flag `gone` path; the only new refusal under `--answered` is the exact step-7 shape (one Status flip, one line `ID: [1-3] (from ...)` ending `)` citing `docs/human-author/answers-`, base with no answer line), and with no flag the same shape changes the message from `gone` to `unflagged`; does not establish whether any session ever wrote such a line under `--answered` before this branch (none of the 296 suite cases does).
**Legibility-target:** for-orchestrator-synthesis

The base code was `if ((id in ok) || o[id] == nw[id]) continue` (diff, removed line); the new code is quoted in claim 11. The new-entry loop is unchanged (`for (id in nw) if (!(id in o) && !(id in ok) && an[id])`, `:2753`). E1 case 2: `Q-001: [1] (from the chat)` lands under `--answered` and refuses as `gone` without it. E3: every existing case in the five suites that read these paths passes (296 ok).

**Evidence:** `scripts/build-loop.sh:2738-2754`, `$S/bats-new.txt`, `$S/bats-suites.txt`

---

## Claim 19: "`ANSWER_AWK` prints the entry's first answer line, when it is an `ID:` line, as a fourth line only when called with `-v wantrec=1`" (other callers unaffected)

**Location:** `scripts/lib/dev-cycle-read.sh:1226`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every ANSWER_AWK caller found by `rg -n ANSWER_AWK scripts`; does not establish callers outside `scripts/`.
**Legibility-target:** for-orchestrator-synthesis

`if (index(line, id ":") == 1) { ...; rec = line; done = 1; next }` (`:1208`) sets `rec` only for an `ID:` line (a `**Answer**` line sets `done` without `rec`), and `END` prints it only `if (wantrec)` (`:1226`). The only `wantrec=1` call is `check_answer`'s (`:1426`). The others pass no `wantrec`: `scripts/build-loop.sh:3089` (`awk -v id=Q- "$FENCE_AWK$ANSWER_AWK"`), `scripts/lib/board-collect.sh:104` and `scripts/questions.sh:1007`. E3 includes board.bats and questions-counts.bats, all passing.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1206-1227`, `scripts/lib/dev-cycle-read.sh:1426`, `scripts/build-loop.sh:3089`, `scripts/lib/board-collect.sh:104`, `scripts/questions.sh:1007`, `$S/bats-suites.txt`

---

## Claim 20: "Four lines (result, heading, Opened, the first "ID:" answer line: wantrec); $(...) drops trailing empty ones, read leaves them empty."

**Location:** `scripts/lib/dev-cycle-read.sh:1436-1437`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parse in the current shell (a brace group, not a subshell) and the empty-field cases; does not establish handling of a line break inside a field (ANSWER_AWK prints one record per line).
**Legibility-target:** for-author

`{ IFS= read -r hit; IFS= read -r head; IFS= read -r opened; IFS= read -r rec; } <<<"$r" || :` (`:1437`). An empty Opened with a non-empty REC keeps its interior empty line (only trailing newlines are stripped by `$(...)`), and a `read` at end of input leaves its variable empty, the `|| :` absorbing the status. t19 (E1 case 6) exercises a REC with an Opened date; the remaining dev-cycle.bats cases (E3) exercise the three-line results.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1426-1438`, `$S/bats-suites.txt`

---

## Claim 21: Contract row 20 ("H keep, drop or done, its first answer line an ID: line REC ... starting "ID: [N] (from docs/human-author/answers-" (N 1-3) and ending ")", and no file line P:L (not passed over) with R option N and REC "ID: [N] (from P:" then digits and ")" | skip ...| t19"), rows 21-22 renumbered, "rows 19 and 20 after the last line", legend t19

**Location:** `scripts/lib/dev-cycle-read.sh:1341-1342`, `scripts/lib/dev-cycle-read.sh:1362-1364`, `scripts/lib/dev-cycle-read.sh:1387`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row's condition and output against the code, its place after row 19, and the t19 legend (the contract-table case in dev-cycle.bats passes in E3); does not establish anything about rows 1-19's text, which this branch does not change.
**Legibility-target:** for-orchestrator-synthesis

The match runs in the file-line loop after the passed-over `continue` (`[[ "$c" < "$opened" ]] && continue`, `:1465`): `if [[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]; then x="${rec#"$a: [$n] (from $p:"}"; [[ ! "$x" =~ ^[0123456789]+\)$ ]] || cl=1; fi` (`:1470`). The skip follows row 19's check (`:1479`): `if [[ "$hit" =~ ^(keep|drop|done)$ && "$rec" == "$a: ["[123]"] (from docs/human-author/answers-"*")" && -z "$cl" ]]; then echo "skip $a: its entry in $where records \"$rec\", but no line of that answers file ..."` (`:1481-1482`). The t19 title starts with the legend's prefix (`test/scripts/dev-cycle.bats:680`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1459-1486`, `test/scripts/dev-cycle.bats:680-712`, `$S/bats-new.txt`, `$S/bats-suites.txt`

---

## Claim 22: "Row 20 keeps the owner's later edit ... loud ... It keys on the cited path and the ID, never the line number, so a reflow of the file stands. ... deleting it turns that entry's reading into this skip for good (archived entries included)."

**Location:** `scripts/lib/dev-cycle-read.sh:1399-1404`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers deletion, prose, `[4]`, reflow and a removed file (with another answers file reading the same option); does not establish row 20 on an archived entry by test (by code, `check_answer` reads the archive with the same parse, `:1418`).
**Legibility-target:** for-author

The match compares `$p` and the option, and takes any digits for the line (`[[ ! "$x" =~ ^[0123456789]+\)$ ]] || cl=1`, `:1470`). t19 (E1 case 6) covers reflow (`keep Q-1` after lines move), deletion, prose, `[4]` and the file gone with `answers-other.txt` reading `[1]` (still skip).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1418`, `scripts/lib/dev-cycle-read.sh:1468-1483`, `test/scripts/dev-cycle.bats:680-712`, `$S/bats-new.txt`

---

## Claim 23: "When OPTION is `keep`, `drop` or `done` and the ID goes on an `Applied:` line below, close the entry in WT ... step 9 lands it with `--file-answered`, which rebuilds that line from main and refuses any other."

**Location:** `skills/dev-cycle/SKILL.md:1005-1010`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the close text (one Status flip, one line under Needs, N the option's number) against the gate, and which closes the gate takes; does not establish how a session handles the refusal (step 9 item 3's "fix the iteration's own change" remedy applies).
**Legibility-target:** for-author

The line shape and rebuild match `file_cleared` (claim 1). But step 7's condition does not exclude an open entry that already holds an answer line, and the gate refuses that close even when the line is the one main gives: `if (fa) return "held"` (`scripts/build-loop.sh:2708`). `check_answer` still prints `OPTION Q-NNN from PATH:LINE` for such an entry while it is OPEN (`if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"`, `scripts/lib/dev-cycle-read.sh:1485`), so step 7 would close it. The fixture's Q-008 is such an entry (`'### Q-008 · w' "$N OPEN" '' 'Q-008: [1]'`, `test/scripts/build-loop-orchestrator.bats:584`), and so is an entry holding another ID's line (E2 PROBE1). Precise version: "...refuses any other line, and any close of an entry that already holds an answer line (leave such an entry open)".

**Evidence:** `scripts/build-loop.sh:2706-2709`, `scripts/lib/dev-cycle-read.sh:1484-1485`, `test/scripts/build-loop-orchestrator.bats:584`, `test/scripts/build-loop-orchestrator.bats:637`, `$S/probe-out.txt`

---

## Claim 24: "... and so does every file answer while `grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` exits non-zero (an image older than this rule, whose usage line would stop step 9)"

**Location:** `skills/dev-cycle/SKILL.md:1010-1012`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the image copy at the time of the check lacks the flag (so the gate holds every close for now) and that an older `build-loop.sh` stops on the flag with a usage line; does not establish d6.sh's argument passing.
**Legibility-target:** for-author

E5: `grep -c -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` printed `0`, exit 1. The base parser's fallback is `else usage "--land-cycle takes --main SHA ... and --answered Q-NNN and --migrated ID, one ID each"` (diff, removed line at old `scripts/build-loop.sh:896`), and `usage` ends `exit 1`. Skill step 0's d6 rule names a usage line on stderr (exit 1) (`skills/dev-cycle/SKILL.md:68`).

**Evidence:** `skills/dev-cycle/SKILL.md:58-70`, `scripts/build-loop.sh:888`, `/opt/claude-workflows/scripts/build-loop.sh`

---

## Claim 25: "... prints a `skip` naming both or the file, and so does an entry closed from a file (above) whose cited file no longer has a line for it reading that option (so an answers file a closed entry cites is never deleted)"

**Location:** `skills/dev-cycle/SKILL.md:1014-1016`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skip and the "(above)" referent (the close is described at `:1005-1009`, above this clause); does not establish that nothing else deletes an answers file (the skill gives an instruction, and `--cycle-diff` refuses `docs/human-author/` as a truth path).
**Legibility-target:** for-author

Row 20's skip is quoted in claim 21 (`scripts/lib/dev-cycle-read.sh:1481-1482`); t19's removed-file case prints it (E1 case 6).

**Evidence:** `skills/dev-cycle/SKILL.md:1005-1016`, `scripts/lib/dev-cycle-read.sh:1481-1482`, `$S/bats-new.txt`

---

## Claim 26: Step 9 item 1: "(and first `questions.sh archive` through d6 from WT when step 7 closed a file answer)"

**Location:** `skills/dev-cycle/SKILL.md:1310-1311`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `questions.sh archive` moves ANSWERED entries (closing line included) and that the gate reads the move as no change; does not establish the order of `archive`, `index` and `check` inside `questions.sh`.
**Legibility-target:** for-author

`scripts/questions.sh:34` documents `archive    move ANSWERED entries to the archive, reindex`, and `archive_with_entry` takes only `[[ "$status" == "ANSWERED" ]] || continue` (`:596`). The gate compares an entry's key lines without the file (`F`): "so an archive move is no change" (`scripts/build-loop.sh:2641-2642`). E1 case 1 lands a close plus archive move with `--cycle-diff` and `--land-cycle`.

**Evidence:** `scripts/questions.sh:34`, `scripts/questions.sh:573-600`, `scripts/build-loop.sh:2638-2642`, `$S/bats-new.txt`

---

## Claim 27: Step 9 item 3: "`--file-answered Q-NNN` for each entry step 7 closed from an answers file (never `--answered`, which skips the re-check; both refuses, `refuse HEAD: --file-answered`, which like `refuse HEAD: --migrated` is fixed in the call, never by merging main)"

**Location:** `skills/dev-cycle/SKILL.md:1320-1322`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the refusal text and its routing in the same step; does not establish how a session reconciles the two routing sentences in practice.
**Legibility-target:** for-author

The refusal text matches `scripts/build-loop.sh:2931`. The comparison is loose on two counts. First, the same step's routing sentence says a `--migrated` refusal is a stop, not fixed in the call: "`refuse HEAD` or the questions-moved refusal means merge main in (below) and go back to 3, but a `refuse HEAD: --migrated` line never does (merging main changes no registry): like `refuse index`, ... it is a stop." (`skills/dev-cycle/SKILL.md:1353-1357`). Second, that routing sentence does not list `refuse HEAD: --file-answered`, so read alone it sends the new refusal to "merge main in". What they share is "never by merging main". Precise version: "...which, unlike other `refuse HEAD` lines, is fixed in the call (drop the ID from `--answered`), never by merging main". The same wording in commit fbc0b3a1 is claim 30.

**Evidence:** `skills/dev-cycle/SKILL.md:1320-1322`, `skills/dev-cycle/SKILL.md:1353-1357`, `scripts/build-loop.sh:2931`

---

## Claim 28: "`--cycle-diff` refuses ... without `--answered` (but for a `--migrated` remedy's own moves, step 0.1's image-lag close and a `--file-answered` close whose line equals the one main's `--check-answer` gives)"

**Location:** `skills/dev-cycle/SKILL.md:1335-1338`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three exceptions against the END chain; does not establish the base-held condition, which the sentence leaves to the header ("among the rules its header lists").
**Legibility-target:** for-author

The three passes are the `mk` branch, `cleared` and the `fok` branch with `file_cleared` (claim 2, `scripts/build-loop.sh:2743-2751`, `:3114`). E1 cases 1-4.

**Evidence:** `scripts/build-loop.sh:2738-2754`, `scripts/build-loop.sh:3112-3114`, `$S/bats-new.txt`

---

## Claim 29: Step 9 item 4: "`--land-cycle --main M`, with the same `--answered`, `--file-answered` and `--migrated`."

**Location:** `skills/dev-cycle/SKILL.md:1358`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--land-cycle` taking the flag and judging the merge by the same rule; does not establish the land's fast-forward behavior (unchanged here).
**Legibility-target:** for-author

The parser takes `--file-answered` for both modes: `elif [[ "$1" == --file-answered && $# -ge 2 && "$2" =~ ^Q-[0123456789]+$ ]]; then FILE_ANSWERED+=("$2")` (`scripts/build-loop.sh:914`), and `questions_rules` passes `-v fids="${FILE_ANSWERED[*]}"` (`:3110`). E1 case 1: `bl --land-cycle --main "$M" --file-answered Q-001 --file-answered Q-002` prints `landed chore/dev-cycle-2026-10-12 ...`, and without the flags refuses with `unflagged` for both archived entries.

**Evidence:** `scripts/build-loop.sh:908-918`, `scripts/build-loop.sh:3110`, `test/scripts/build-loop-orchestrator.bats:600-604`, `$S/bats-new.txt`

---

## Claim 30: Commit fbc0b3a1: "The both-flags refusal starts "refuse HEAD: --file-answered" (routed like --migrated)."

**Location:** commit fbc0b3a1 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the refusal prefix and the routing comparison; does not establish anything for a later commit (history: can only be recorded).
**Legibility-target:** for-orchestrator-synthesis

The prefix holds (`scripts/build-loop.sh:2931`). "Routed like --migrated" has the gap in claim 27: the skill makes `refuse HEAD: --migrated` a stop (`skills/dev-cycle/SKILL.md:1353-1357`) and calls the new refusal "fixed in the call". Recorded only.

**Evidence:** `scripts/build-loop.sh:2931`, `skills/dev-cycle/SKILL.md:1353-1357`

---

## Claim 31: Commit bodies bccd0142, 16b9326b and 980000fc (the gate "rebuilds the closing line from check_answer on main and compares it byte for byte"; "ANSWER_AWK prints the recorded line only with wantrec, leaving board-collect untouched"; "an image older than this rule prints a usage line and stops step 9"; "it now needs the docs/human-author/answers- citation, else the old gone refusal names --answered")

**Location:** commits bccd0142, 16b9326b, 980000fc (message bodies)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behavioral statements in the three bodies against HEAD's code; does not establish the bodies' statements about what earlier review passes found.
**Legibility-target:** for-orchestrator-synthesis

The rebuild is claim 1; `wantrec` is claim 19; the usage line is claim 24; the citation condition is `index(fl, " (from docs/human-author/answers-")` (`scripts/build-loop.sh:2750`) and E1 case 2's `(from the chat)` → `gone`.

**Evidence:** `scripts/build-loop.sh:2750`, `scripts/lib/dev-cycle-read.sh:1226`, `$S/bats-new.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 9** (`docs/working/research-2026-12-09-answers-file-close-line.md:92`): "the final gate output in the commit log". No commit body on the branch holds gate output. Name the actual location, or quote the suites' `1..N` lines.

### Stale
(none)

### Mostly Accurate
- **Claim 17** (`scripts/build-loop.sh:3116`): the `held` refusal says `--check-answer` "would read" the base's answer line, but `held` also fires on another ID's `Q-NNN:` line, which `check_answer` ignores. Probe E2 PROBE1 shows a correct close refused this way.
- **Claim 23** (`skills/dev-cycle/SKILL.md:1005-1010`): step 7 closes any open file-answered entry, but the gate refuses the close when the entry already holds an answer line (`held`, for example the fixture's Q-008). Say that such an entry stays open.
- **Claim 27** (`skills/dev-cycle/SKILL.md:1320-1322`): "like `refuse HEAD: --migrated` is fixed in the call" contradicts the same step's routing, which makes a `--migrated` refusal a stop. That routing sentence (`:1353-1357`) also does not exempt `refuse HEAD: --file-answered` from "merge main in".
- **Claim 30** (commit fbc0b3a1): "routed like --migrated" has the same gap as claim 27. It is history, so it can only be recorded.

### Unverifiable
(none; claim 3's "13 iterations" is named in its Scope as not recounted)

---

## Goal-Alignment Note

The branch does what its brief asks. An entry the dev cycle acted on from a committed answers file can now be closed and archived in the same land. The gate accepts that close only with `--file-answered`, and only after rebuilding the closing line from `check_answer` on main and comparing it byte for byte. The tests cover each of the brief's refusal cases: an existing answer line, both flags, an unflagged close or one under `--answered` alone, a wrong line, option or path, a migrated entry and a side-only file. Row 20 makes a later edit to the cited answers-file line produce a skip. I ran the full branch suites plus board, merge and questions-counts: 296 cases, all passing. Existing `--answered` and no-flag behavior is unchanged except for the exact answers-file close shape, and the image-lag close is untouched (claims 14 and 18).

The findings above are about text, not gate logic. The one behavior gap is the interaction in claims 17 and 23. Step 7 can close an open entry that already holds an answer line, and the gate then refuses it as `held`. The refusal is safe (fail-closed, and step 9's remedy is to undo the close), but the skill does not predict it, and its wording blames a line `check_answer` may not read.

Claim 27 is the routing ambiguity most likely to send a session the wrong way. Read alone, the generic `refuse HEAD` sentence in step 9 item 3 sends the new both-flags refusal to "merge main in". The parenthetical earlier in the step says the opposite. Until a release puts `--file-answered` into the image (E5: not present as of 2026-12-10T03:04Z), the skill's grep gate keeps every file answer open, so none of this runs in production yet.
