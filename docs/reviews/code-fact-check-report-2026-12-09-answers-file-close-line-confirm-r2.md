Commit: fc38bad5

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-answers-file-close-line (branch feat/answers-file-close-line)
**Scope:** `git diff 08a8cd088a87ca52b1fcd43552789f27f51bea31..HEAD -- . ':!docs/reviews'` (9 files) plus the five branch commit messages; final confirming pass, replicate 2 of 3, delivery mode self-read
**Checked:** 2026-12-09
**Total claims checked:** 30
**Summary:** 28 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). Closest logged pattern: "`build-loop.sh --check-answer` claimed ... but the option is `scripts/dev-cycle.sh`'s" (2026-11-26). Every `--check-answer` mention on this branch was checked against it. None says build-loop.sh has the option: the header says "the line built from --check-answer ID run on the default branch's commit", and the refusals say "--check-answer reads ...". No match.

Execution provenance. All captured output is under `S=/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-answers-file-close-line/review-3/code-fact-check-report-2026-12-09-answers-file-close-line-confirm-r2/`. These are scratch files: the brief allows no edits to tracked files, so nothing went under `docs/reviews/execution-logs/`.
- **E1:** `timeout 900 bats --jobs 4 test/scripts/build-loop-orchestrator.bats test/scripts/dev-cycle.bats`. cwd: the worktree. Exit 0. Ran 2026-12-10T03:03:08Z to 03:04:01Z. Plan line `1..182`, all `ok`. Output: `$S/bats-full.txt`. Tests 51–55 are the new gate and skill-text cases. Test 124 is t19. Test 128 is the contract-table case.
- **E2:** QDIFF_AWK, extracted verbatim from `scripts/build-loop.sh:2668-2751` into `$S/qdiff.awk`, run with `LC_ALL=C awk -F '\t' -v ids=.. -v fids=.. -f qdiff.awk X.o X.n X` on hand-built key-line files. Cases: A, a base holding another ID's line; B, an image-lag close; C, a file close on a `--migrated`-marked entry; D, two Status fields. cwd: `$S`. Every exit 0. Ran 2026-12-10T03:06:01Z. Output: `$S/qdiff-probe.txt`.
- **E3:** `timeout 20 bash -c 'source scripts/lib/dev-cycle-read.sh; awk -v id=Q-001 -v wantrec=1 "$FENCE_AWK$ANSWER_AWK" qa.md'` on an entry holding `Q-007: note` and then the closing line. cwd: `$S`. Exit 0. Ran 2026-12-10T03:06:06Z. Output: `$S/answer-awk-probe.txt`.
- **E4:** `timeout 20 bash /opt/claude-workflows/scripts/build-loop.sh --cycle-diff --file-answered Q-1`. cwd: `$S/empty`. Exit 1. Ran 2026-12-10T03:05:25Z. Output: `$S/image-usage.txt`. Also `grep -cF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` printed 0, rc 1.

No process I started is still running: the E1 subshell PID 301287 has exited (`ps -p` empty).

---

## Claim 1: "the gate lands that close only with `--file-answered Q-NNN`, after rebuilding the line from `check_answer` on main's commit ... an ID in both flags refuses, because `--answered` skips every check"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner and later sessions reading the decision log
**Scope:** Covers the gate's acceptance path (QDIFF_AWK `file` line, then `file_cleared`) and the both-flags refusal. Does not establish what a session does at step 7; that is skill text, checked in Claims 24–29.

`file_cleared` rebuilds and compares the line:

```bash
# scripts/build-loop.sh:3053-3058 (excerpt ends :3058; file_cleared continues to :3059 — read)
  check_answer "$1" > "$GATE_TMP/cy.fa"; raw="$(< "$GATE_TMP/cy.fa")"
  r="$(answer_word "$raw" "$1")"
  case "$r" in "keep $1") n=1 ;; "drop $1") n=2 ;; "done $1") n=3 ;; *) n="" ;; esac
  ...
  r="$1: [$n] (from ${raw#"$r from "})"
```

The QDIFF_AWK `ok` branch skips the checks for an ID in both lists:

```awk
# scripts/build-loop.sh:2735
if (id in ok) { if (!(id in fok) && fileclosed(id) == "" && index(fl, " (from docs/human-author/answers-")) print id " " nf[id] " unflagged"; continue }
```

`cycle_rules` refuses the overlap (`scripts/build-loop.sh:2929-2932`: `echo "refuse HEAD: --file-answered $id is also in --answered, ..."; bad=1`). E1 test 52 (line 624 of the bats file) pins this refusal. Test 51 pins acceptance, including `--land-cycle`.

**Evidence:** `scripts/build-loop.sh:2735`, `scripts/build-loop.sh:2929-2932`, `scripts/build-loop.sh:3050-3059`, `$S/bats-full.txt`

---

## Claim 2: "Behemoth Arsenal feedback F-005 and F-006 (16 and 10 entries left OPEN) and four entries here (Q-422, Q-424, Q-430, Q-431) open for 13 iterations until hand commit d6cfb215"

**Location:** `docs/decisions/log.md:117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner reading the decision log
**Scope:** Covers that commit d6cfb215 exists and closes those four IDs, and that the counts match the cited design research. Does not re-derive 16, 10 or 13 from the feedback file or the iteration log.

`git show d6cfb215` has the subject "docs(questions): record answers-12-7-26 for Q-422, Q-424, Q-430, Q-431". Its body says the cycle "never wrote the answer lines or set the entries ANSWERED". The design research has the counts: `docs/working/research-2026-12-09-answers-file-marks-answered.md:99` reads "**4** (Q-422, Q-424, Q-430, Q-431) | 13 later iterations", and line 106 reads "entries (F-005) and 10 (F-006)".

**Evidence:** commit d6cfb215, `docs/working/research-2026-12-09-answers-file-marks-answered.md:99-106`

---

## Claim 3: "`check_answer` gains row 20: a recorded closing line stands only while a line of the cited answers file still reads its option, so the owner's later edit or deletion is a `skip`, not silence"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner reading the decision log
**Scope:** Covers deletion, a change to prose, a change to [4], file removal and a reflow, as t19 exercises them. Does not establish behaviour for a closing line hidden by an earlier `**Answer` label line: row 20 then never fires, as its own text says.

```bash
# scripts/lib/dev-cycle-read.sh:1491-1493
if [[ "$hit" =~ ^(keep|drop|done)$ && "$rec" == "$a: ["[123]"] (from docs/human-author/answers-"*")" && -z "$cl" ]]; then
  echo "skip $a: its entry in $where records \"$rec\", but no line of that answers file ..."; return
```

E1 test 124 (t19) passes for each of these cases.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1480-1493`, `test/scripts/dev-cycle.bats:1061-1093`, `$S/bats-full.txt`

---

## Claim 4: brief "Status: done"

**Location:** `docs/working/briefs/2026-12-09-answers-file-close-line.md:3`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** dev cycle (brief status reader)
**Scope:** Covers that the brief asks for this change. Does not establish that every acceptance criterion is met beyond the claims in this report.

At 08a8cd08 the brief says "In the change that merges this work, change this brief's status line from open to done." HEAD reads `Status: done`.

**Evidence:** `docs/working/briefs/2026-12-09-answers-file-close-line.md:3`; `git show 08a8cd08:docs/working/briefs/2026-12-09-answers-file-close-line.md`

---

## Claim 5: D8 amendment, "landed with `--file-answered Q-NNN`, which `--cycle-diff` accepts only when that line equals the one `check_answer` gives on main's commit"

**Location:** `docs/working/plan-build-loop-handoff.md:97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner and plan readers
**Scope:** Covers `--cycle-diff`, and `--land-cycle` through the same `cycle_rules`. Does not establish the image release timing.

This is the same mechanism as Claim 1. `land_cycle` calls `cycle_rules "$MAIN_SHA" merge` (`scripts/build-loop.sh:3156`), so `check_answer`'s `MAIN_SHA` is the base there too.

**Evidence:** `scripts/build-loop.sh:3050-3059`, `scripts/build-loop.sh:3156`, `$S/bats-full.txt` (test 51)

---

## Claim 6: "FP-208 ... the gate's `file_cleared` splits the source off with `answer_word`, as `approval()` does, and compares strings. The new `check_answer` row compares an exact prefix ... it never parses the suffix."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:15-18`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewers and later build loops
**Scope:** Covers `file_cleared` and row 20's match. Does not establish that every other suffix consumer in the repository uses `answer_word`.

`r="$(answer_word "$raw" "$1")"` appears at `scripts/build-loop.sh:3054` and `scripts/build-loop.sh:1994` (`approval`). Row 20 does a prefix test plus a digits regex:

```bash
# scripts/lib/dev-cycle-read.sh:1482
if [[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]; then x="${rec#"$a: [$n] (from $p:"}"; [[ ! "$x" =~ ^[0123456789]+\)$ ]] || cl=1; fi
```

The FP IDs exist at `docs/failure-patterns.md:339,342,349,350`, and their symptoms match the doc's summaries.

**Evidence:** `scripts/build-loop.sh:1994`, `scripts/build-loop.sh:3054`, `scripts/lib/dev-cycle-read.sh:1482`, `docs/failure-patterns.md:339-350`

---

## Claim 7: "FP-207 ... the board already handles a per-entry skip (`board-collect.sh`'s `UNREADABLE` line)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:19-21`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** reviewers
**Scope:** Covers that the line form exists in board-collect's output grammar. Does not trace the board's handling of a row-20 skip end to end.

`scripts/lib/board-collect.sh:30` documents `UNREADABLE ID (check_answer: ...)` as an output line.

**Evidence:** `scripts/lib/board-collect.sh:30`

---

## Claim 8: "What was built": `fileclosed` after the `--migrated` branch and the image-lag close; base copy with no answer line, exactly one Status OPEN to ANSWERED, exactly one added line `ID: [N] (from ...)` (N 1-3, ending `)`), nothing else; byte-for-byte compare; an ID in both flags refuses

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:28-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewers
**Scope:** Covers the END-chain order and `fileclosed`'s conditions. "Nothing else" means nothing else among key lines; body lines stay free, as the header says.

```awk
# scripts/build-loop.sh:2711-2722 (fileclosed, whole function)
function fileclosed(id,   n, i, ln, x, e, r, met, q) {
  e = flip(id)
  if (fa) return "held"
  if (fc != 1 || !(id in in2)) return "shape"
  ...
    if (index(x, "a" id ": [") == 1 && substr(x, q + 5, 1) ~ /^[123]$/ && substr(x, q + 6, 8) == "] (from " && x ~ /\)$/) { met++; fl = substr(x, 2); continue }
  ...
  return (met == 1 && r == e) ? "" : "shape"
}
```

The offsets are correct: `x` is "a"+ID+": [N] (from ", so N sits at q+5 and "] (from " at q+6, which is 8 chars. The END chain at `scripts/build-loop.sh:2736-2744` is mk → `cleared` → `fok` → unflagged → gone. In E2, case D (two Status fields under `--file-answered`) gives `filebad shape`.

**Evidence:** `scripts/build-loop.sh:2711-2744`, `$S/qdiff-probe.txt`, `$S/bats-full.txt` (tests 51–53)

---

## Claim 9: "`ANSWER_AWK` prints the entry's first answer line, when it is an `ID:` line, as a fourth line only when called with `-v wantrec=1` (so `board-collect.sh`'s `opened_of`, which reads everything after the second line, is unchanged)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:35-38`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewers and lib maintainers
**Scope:** Covers all four in-repo callers of `FENCE_AWK$ANSWER_AWK`. Does not cover out-of-repo consumers.

`scripts/lib/dev-cycle-read.sh:1226` reads `... print opened; if (wantrec) print rec }`. `rec` is set only on the own-ID line (`:1208`), so a label-first entry leaves it empty. `wantrec` is passed only at `scripts/lib/dev-cycle-read.sh:1426`. The other callers pass no `wantrec`: `scripts/build-loop.sh:3089`, `scripts/questions.sh:1007` and `scripts/lib/board-collect.sh:104`. `opened_of` reads `r="${r#*$'\n'*$'\n'}"` (`scripts/lib/board-collect.sh:106`), which is unaffected with three lines. FENCE_AWK uses no `rec` or `wantrec` name (grep of `:288-330`: 0 hits).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1208,1226,1426`, `scripts/lib/board-collect.sh:102-108`, `scripts/questions.sh:1007`, `scripts/build-loop.sh:3089`

---

## Claim 10: "Tests: four gate cases and a skill-text case in `test/scripts/build-loop-orchestrator.bats`, t19 in `test/scripts/dev-cycle.bats`"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:41-42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewers
**Scope:** Covers the count and that the cases pass. Does not judge their sufficiency.

The diff adds five `@test`s to build-loop-orchestrator.bats: four `--cycle-diff`/`--land-cycle` cases plus one "SKILL.md step 7 ..." case. It adds one to dev-cycle.bats. E1 shows all six `ok` (tests 51–55 and 124).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1207-1296`, `test/scripts/dev-cycle.bats:1061-1093`, `$S/bats-full.txt`

---

## Claim 11: "`pathform` allows only `[A-Za-z0-9._/-]`, so `check_answer` never reads such a file and a close citing it refuses"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:54-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewers
**Scope:** Covers names holding `)` or spaces. Does not establish the full path rule (it also refuses `.git*` parts, leading `-` or `/`).

`NAMECHARS='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-'` (`scripts/lib/dev-cycle-read.sh:208`). E1 test 53 shows the skip "`... is not an allowed path form`" and the resulting refusal.

**Evidence:** `scripts/lib/dev-cycle-read.sh:208-217`, `$S/bats-full.txt` (test 53)

---

## Claim 12: "`rubric-check.sh` closes a row only on keep, drop, done or unrecognized (read at `scripts/lib/rubric-check.sh:333-334`)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:68-69`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewers
**Scope:** Covers the cited lines. Does not establish the rubric's other row states.

```bash
# scripts/lib/rubric-check.sh:333-334
out="$(check_answer "$x")" || out=""; qdone[$x]=n; out="$(answer_word "$out" "$x")"
case "$out" in "keep $x"|"drop $x"|"done $x"|"unrecognized $x") qdone[$x]=y ;; esac
```

**Evidence:** `scripts/lib/rubric-check.sh:325-340`

---

## Claim 13: family 7: the both-flags refusal is "printed before the questions rules run; the verdict stays a refusal whatever they find", and the residual: "a list-marked closing line, the close plus another key-line edit ... lands on the session's word"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:71-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewers and owner (residual)
**Scope:** Covers print order, `bad`, and the two residual shapes named. Does not enumerate every other shape under `--answered`.

In `cycle_rules`, the both-flags loop at `:2929-2932` runs before `questions_rules` at `:2996`, and `questions_rules`' failure only sets `bad=1` (`|| { qrc=$?; bad=1; }`). A `- Q-001: ...` key line is stored as `a- Q-001: ...`. It fails `index(x, "a" id ": [") == 1` (`:2716`), so `fileclosed` gives `shape`, and the `ok` branch then `continue`s (`:2735`).

**Evidence:** `scripts/build-loop.sh:2929-2932,2996,2716,2735`, `$S/bats-full.txt` (test 52)

---

## Claim 14: family 8: "`fileclosed` returns `held` when the base copy holds any answer-labelled line. Tested (Q-008)."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:77-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewers
**Scope:** Covers that any QKEYS `a` line on the base (an `**Answer` label or any ID's `Q-NNN:` line) sets `fa`. Does not establish that `check_answer` would read each such line: see Claim 21.

`if (substr(x, 1, 1) == "a") fa = 1` (`scripts/build-loop.sh:2703`), and `if (fa) return "held"` (`:2713`). In E2, case A (only another ID's `Q-007:` line on the base) gives `filebad held`. Test 52's Q-008 case passes.

**Evidence:** `scripts/build-loop.sh:2703,2713`, `scripts/build-loop.sh:2636` (QKEYS `a` rule), `$S/qdiff-probe.txt`

---

## Claim 15: family 9: "`fileclosed` sits in the `else` chain after the `--migrated` branch, so a marked entry is held to `keysig` ... and a close fails as `gone`. Tested with `questions.sh migrate`'s real output." Also: "`--land-cycle` refuses unless `--main` equals `MAIN_SHA`; `check_answer` reads `MAIN_SHA`, so every rule reads one commit"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:79-88`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewers
**Scope:** Covers the order, and an mk entry under `--file-answered` and under no flag. Does not cover an mk entry under `--answered`. There the `ok` branch, which comes first, emits `unflagged` for an answers-cited close (E2 case C). The header's parenthetical scopes the mk precedence to the no-flag case only, so this is consistent.

The END chain runs `if (id in mk) {...} else if (cleared(id)) ... else if (id in fok) ...` (`scripts/build-loop.sh:2736-2743`). In E2 case C, `fids=Q-003` with an mk mark gives `gone`. Test 54 passes and uses `bash "$QS" migrate`. That test does distinguish the order: if the fok branch came first, a moved entry would print `filebad shape`. The timing checks hold at `scripts/build-loop.sh:2852` (the questions ls-tree compare of base against `MAIN_SHA`) and `:3136` (`[[ "$LAND_MAIN" == "$MAIN_SHA" ]] || ... refuse HEAD`).

**Evidence:** `scripts/build-loop.sh:2736-2743,2852,3136,3156`, `$S/qdiff-probe.txt`, `$S/bats-full.txt` (test 54)

---

## Claim 16: `--cycle-diff` header paragraph on `--file-answered`: repeatable; an ID also in `--answered` refuses ("refuse HEAD: --file-answered"); a repeat or an unused one is ignored; only Status OPEN→ANSWERED plus one line `ID: [N] (from PATH:LINE)`; byte for byte (trailing CR dropped) against the line built from `--check-answer` on the default branch's commit; each other case names its gap or the shape; "That close with its line citing docs/human-author/answers-, without the flag (on an entry no --migrated pattern marks) or under --answered alone, refuses naming --file-answered."

**Location:** `scripts/build-loop.sh:243-262`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev-cycle sessions and gate maintainers (header is the mode's contract)
**Scope:** Covers every sub-clause against QDIFF_AWK, `file_cleared`, `questions_rules`' messages (`:3111-3119`) and `cycle_rules`' overlap check. "Ignored" for an unused ID means an entry not changed. A new entry filed answered under that ID still refuses as `new` (`:2746`).

The CR drop is `{ sub(/\r$/, "") }` in QKEYS_AWK (`:2629`). A repeat is deduplicated (`sort -u`, `:2929`). The unused-ID and repeat cases pass in test 51 (`--file-answered Q-007`, Q-001 twice). The no-flag case gives `unflagged` (`:2743`). Under `--answered` alone it also gives `unflagged` (`:2735`; test 52 line 623; E2 case C). The gap messages are at `:3116-3118` and `:3052-3058`.

**Evidence:** `scripts/build-loop.sh:243-262,2629,2735-2746,2929-2932,3050-3059,3111-3119`, `$S/bats-full.txt`, `$S/qdiff-probe.txt`

---

## Claim 17: `approval()` comment: "when the answer came from an owner's answers file and the entry is still open, MERGE_WHY ends ' (from PATH:LINE)' (a closed one reads as its recorded line)"

**Location:** `scripts/build-loop.sh:1986-1988`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** gate maintainers
**Scope:** Covers the suffix's dependence on `check_answer`'s output form. Does not cover a row-20 skip on a closed entry, which surfaces as a `skip` MERGE_WHY.

`[[ "$raw" == "$r" ]] || from=" (from ${raw#"$r from "})"` (`:1996`). `check_answer` prints `... from SRC` only when `hit == open` (`scripts/lib/dev-cycle-read.sh:1495`), and otherwise `"$hit $a"`.

**Evidence:** `scripts/build-loop.sh:1989-2008`, `scripts/lib/dev-cycle-read.sh:1495`

---

## Claim 18: QDIFF_AWK comment block: "A third passes only for an ID in fids, after the two above, so an ID also --migrated is held to keysig and fails closed"; `fileclosed` conditions; prints "ID F file - LINE", "filebad held", "filebad shape"; "The same shape with its line citing docs/human-author/answers-, on an ID in neither list (and no --migrated mark, whose rule comes first) or in ok (--answered), prints 'ID F unflagged' ... Any other shape under --answered lands on the session's word"

**Location:** `scripts/build-loop.sh:2653-2666`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** gate maintainers
**Scope:** Covers each printed form and the precedence. Does not establish the reading `read -r i f k c m` makes of LINE. That reading was checked separately: `m` takes the remainder with internal spaces kept, and LINE starts with `Q-` and ends with `)`, so trimming cannot alter it.

In E2: case A gives `filebad held`, case D `filebad shape`, case C (ok+mk) `unflagged`, case C (none+mk) `gone`, and case C (fok+mk) `gone`. The print statements at `:2742-2743` match the documented forms. The `--answered` "session's word" case passes in test 52 line 626 (`(from the chat)` under `--answered`, `cd_is ok`).

**Evidence:** `scripts/build-loop.sh:2733-2747`, `scripts/build-loop.sh:3111-3112`, `$S/qdiff-probe.txt`

---

## Claim 19: image-lag closes unchanged: `cleared()` now built on `flip()` ("flip(id): key lines of id on the base, each Status OPEN made ANSWERED; sets fc, fa and fslug")

**Location:** `scripts/build-loop.sh:2697-2699`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** gate maintainers
**Scope:** Covers no flag, `--answered` and `--file-answered` on an image-lag close. Does not re-run `image_cleared`'s commit checks.

`cleared` keeps its old test on `fc`/`fslug` and compares `r == e` (`:2723-2734`). The old version computed the same `c`/`slug`/`e` inline (diff lines 253-274). In E2 case B: no flag gives `clear C M`, `--answered` prints nothing (skipped, as before), and `--file-answered` gives `clear` (cleared comes first). The image-lag close line `Q-NNN: met — ...` fails `fileclosed`'s `[N] (from ` test, so it can never be `unflagged`.

**Evidence:** `scripts/build-loop.sh:2700-2734`, `$S/qdiff-probe.txt`

---

## Claim 20: `cycle_rules` comment: "--answered skips every check of its IDs (QDIFF_AWK's ok): a file-read ID there would land unchecked."

**Location:** `scripts/build-loop.sh:2928`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** gate maintainers
**Scope:** Covers the both-flags case: the `ok` branch `continue`s with no output when the ID is also in `fok`. Does not cover an ID under `--answered` alone, which the `unflagged` rule catches for the exact shape.

`if (id in ok) { if (!(id in fok) && ...) print ...; continue }` (`:2735`).

**Evidence:** `scripts/build-loop.sh:2735`, `$S/bats-full.txt` (test 52 line 624)

---

## Claim 21: refusal text: "`$i is in --file-answered, but its entry on the default branch already holds an answer line, which --check-answer would read before a closing line`"

**Location:** `scripts/build-loop.sh:3116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev-cycle session reading the refusal
**Scope:** Covers the `held` trigger (any QKEYS `a` line on BASE) against `check_answer`'s reading. Does not affect the refusal itself, which matches the brief's "any answer-labelled line".

The trigger is wider than the stated reason. `held` fires for any QKEYS answer line on BASE, another ID's `Q-NNN:` line included (`scripts/build-loop.sh:2636,2703`). But `check_answer` reads only its own ID's line or an `**Answer` label: `if (index(line, id ":") == 1) ...` (`scripts/lib/dev-cycle-read.sh:1208`). In E3, an entry holding `Q-007: note` and then `Q-001: [2] (from ...)` reads `drop` with REC set to the closing line. So "which --check-answer would read before a closing line" is false for that case.

A second, smaller imprecision: the base is BASE, not "the default branch". In `--cycle-diff` the two hold equal questions files (paraphrased — no quote available because the guarantee is the ls-tree compare at `:2852`, quoted in Claim 15), and in `--land-cycle` the base is `MAIN_SHA` itself.

A precise version: "... already holds an answer line (any ID's `Q-NNN:` line or an **Answer label), and a closing line would not be the entry's only one."

**Evidence:** `scripts/build-loop.sh:2636,2703,2713,3116`, `scripts/lib/dev-cycle-read.sh:1206-1222`, `$S/answer-awk-probe.txt`, `$S/qdiff-probe.txt`

---

## Claim 22: contract: "rows 19 and 20 after the last line"; row 20's text; rows renumbered to 21 and 22; legend "t19 dev-cycle.bats --check-answer holds a closing line from an answers file to that file"

**Location:** `scripts/lib/dev-cycle-read.sh:1341-1387`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** lib maintainers and test authors
**Scope:** Covers row 20's conditions against the code, including "(not passed over)": the passed-over `continue` at `:1477` precedes the match at `:1482`. It also covers "(an **Answer... label line above it hides it)": `rec` is set only on the own-ID branch at `:1208`. Rows 16–18's early returns, which pre-empt row 20, are not re-derived.

Row 20's skip is after the loop (`:1491`), after row 19's check (`:1489`). N always agrees with H, because H is `option()` of REC itself. E1 test 128 ("check_answer's contract table names only tests that exist") passes with the new legend line.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1208,1341-1387,1470-1495`, `$S/bats-full.txt` (tests 124, 128)

---

## Claim 23: "Why" note: "It keys on the cited path and the ID, never the line number, so a reflow of the file stands. So an answers file a closed entry cites stays on main: deleting it turns that entry's reading into this skip for good (archived entries included)."

**Location:** `scripts/lib/dev-cycle-read.sh:1399-1404`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** lib maintainers and owner
**Scope:** Covers that any line number satisfies the match (`^[0123456789]+\)$`), that reflow stands (t19), and that the archive is read (`check_answer` loops over both questions files, `:1420`). "For good" holds while the file stays deleted. Re-adding a matching file would clear the skip, since it is read again.

The match is `x="${rec#"$a: [$n] (from $p:"}"; [[ ! "$x" =~ ^[0123456789]+\)$ ]] || cl=1` (`:1482`). In t19 the reflow case passes, and the file-gone case with another answers file reading the same option still skips.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1420,1482`, `test/scripts/dev-cycle.bats:1072-1092`, `$S/bats-full.txt`

---

## Claim 24: "Four lines (result, heading, Opened, the first 'ID:' answer line: wantrec); $(...) drops trailing empty ones, read leaves them empty."

**Location:** `scripts/lib/dev-cycle-read.sh:1436`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** lib maintainers
**Scope:** Covers 3- and 4-line outputs, including an empty Opened between non-empty lines. Does not cover a heading containing a newline, which cannot happen since awk is line-based.

`{ IFS= read -r hit; IFS= read -r head; IFS= read -r opened; IFS= read -r rec; } <<<"$r" || :` (`:1437`). A failed `read` at EOF leaves its variable empty, and `|| :` absorbs the status. E3 shows the 4-line form. The t1–t19 suites pass in E1.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1426-1438`, `$S/answer-awk-probe.txt`, `$S/bats-full.txt`

---

## Claim 25: SKILL step 7: close "its `Status` OPEN to ANSWERED and, under its `**Needs:**` line, `Q-NNN: [N] (from PATH:LINE)` ... nothing else; step 9 lands it with `--file-answered`, which rebuilds that line from main and refuses any other"

**Location:** `skills/dev-cycle/SKILL.md:1005-1009`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev-cycle session (operating instruction)
**Scope:** Covers agreement between the instruction and the gate. Placement "under its Needs line" is one accepted position among any, since the rule compares key lines in order. Does not establish session compliance.

As in Claims 1 and 16. Test 55 pins this text. Tests 51 and 52 pin the gate side.

**Evidence:** `scripts/build-loop.sh:2711-2722,3050-3059`, `$S/bats-full.txt` (tests 51, 52, 55)

---

## Claim 26: SKILL step 7 image gate: "so does every file answer while `grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` exits non-zero (an image older than this rule, whose usage line would stop step 9)"; same claim in commit 16b9326b's body

**Location:** `skills/dev-cycle/SKILL.md:1010-1011`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev-cycle session
**Scope:** Covers today's image: it lacks the flag, and the grep exits non-zero. Its parser prints a usage line and exits 1, which the skill's D6 block (`SKILL.md:68`) treats as "nothing ran", a stop. Does not establish behaviour of a future image.

E4: the image prints `--cycle-diff takes only --answered Q-NNN and --migrated ID, one ID each (usage: ...` and exits 1, and `grep -cF` gives 0 with rc 1. `d6.sh` runs the image copy: `D6_OPT=/opt/claude-workflows` (`scripts/d6.sh:38`). The branch's own usage line contains `--file-answered` (`scripts/build-loop.sh:891`), so the grep passes once the release carries it.

**Evidence:** `scripts/d6.sh:38`, `scripts/build-loop.sh:891,911-915`, `$S/image-usage.txt`

---

## Claim 27: SKILL step 7: "...prints a `skip` naming both or the file, and so does an entry closed from a file (above) whose cited file no longer has a line for it reading that option"

**Location:** `skills/dev-cycle/SKILL.md:1013-1015`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev-cycle session
**Scope:** Covers the match to row 20. "(above)" correctly refers back to the close the same paragraph defines.

Same as Claims 3 and 22.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1491-1493`, `$S/bats-full.txt` (test 124)

---

## Claim 28: SKILL step 9 item 3: "`--file-answered Q-NNN` for each entry step 7 closed from an answers file (never `--answered`, which skips the re-check; both refuses, `refuse HEAD: --file-answered`, which like `refuse HEAD: --migrated` is fixed in the call, never by merging main)"

**Location:** `skills/dev-cycle/SKILL.md:1320-1322`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** dev-cycle session routing a refusal
**Scope:** Covers the gate facts (the refusal's prefix; merging main cannot clear it) and agreement with the same item's remedy sentence. Does not establish how a session actually routes it.

The gate facts hold: the line is `refuse HEAD: --file-answered $id is also in --answered ...` (`scripts/build-loop.sh:2931`), and it depends only on the flags.

The comparison does not fit the remedy sentence of the same item, though. That sentence reads: "`refuse HEAD` or the questions-moved refusal means merge main in (below) and go back to 3, but a `refuse HEAD: --migrated` line never does ... it is a stop" (`skills/dev-cycle/SKILL.md:1353-1357`). So the skill routes `refuse HEAD: --migrated` to a stop, not to being "fixed in the call". The remedy sentence also does not name `refuse HEAD: --file-answered` among its exceptions, so a session reading only that sentence would take the generic `refuse HEAD` route: merge main and rerun, which cannot clear it. The parenthetical is the only place that routes it.

A precise version: "both refuses (`refuse HEAD: --file-answered`): re-run 3 with the ID in `--file-answered` only, never by merging main". Alternatively, add it beside `--migrated` in the remedy sentence.

**Evidence:** `skills/dev-cycle/SKILL.md:1320-1322,1353-1357`, `scripts/build-loop.sh:2929-2932`

---

## Claim 29: SKILL step 9 items 1, 3, 4: "first `questions.sh archive` through d6 from WT when step 7 closed a file answer"; `--cycle-diff` refuses without `--answered` "(but for ... and a `--file-answered` close whose line equals the one main's `--check-answer` gives)"; "`--land-cycle --main M`, with the same `--answered`, `--file-answered` and `--migrated`"

**Location:** `skills/dev-cycle/SKILL.md:1310,1337-1338,1358`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev-cycle session
**Scope:** Covers that `questions.sh archive` moves ANSWERED entries, that an archive move after the close passes the gate, and that `--land-cycle` accepts and applies the flag. Does not cover the archive's other behaviour.

`cmd_archive` reads `[[ "$status" == "ANSWERED" ]] || continue` (`scripts/questions.sh:595-596`). Test 51 moves the closed entries to the archive and passes `--cycle-diff` and `--land-cycle` with `--file-answered`. Without the flag, `--land-cycle` refuses with `unflagged` naming `questions-archive.md`. The flag is parsed in both modes (`scripts/build-loop.sh:914`).

**Evidence:** `scripts/questions.sh:591-603`, `scripts/build-loop.sh:911-916,3156`, `$S/bats-full.txt` (test 51)

---

## Claim 30: commit messages bccd0142, 16b9326b, fbc0b3a1, 980000fc, fc38bad5: "the gate rebuilds the closing line from check_answer on main and compares it byte for byte"; "ANSWER_AWK prints the recorded line only with wantrec, leaving board-collect untouched"; "A close citing an answers file with no flag, or under --answered alone, now refuses naming --file-answered"; "The both-flags refusal starts 'refuse HEAD: --file-answered'"; (980000fc) "it now needs the docs/human-author/answers- citation, else the old gone refusal names --answered"; (fc38bad5) "Status line only"

**Location:** commits bccd0142, 16b9326b, fbc0b3a1, 980000fc, fc38bad5
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** history readers (recorded, not fixable)
**Scope:** Covers each behavioural sentence at HEAD. 16b9326b's image claim is Claim 26. Does not re-verify each commit's tree in isolation, or claims about earlier review passes ("found by the pass-1 fact-check scope note (claim 27)").

`(from the chat)` with no flag gives `GONE` (test 52 line 626). The `unflagged` rule needs `index(fl, " (from docs/human-author/answers-")` (`scripts/build-loop.sh:2735,2743`). fc38bad5 touches only the brief's line 3 (diff lines 14-18).

**Evidence:** `scripts/build-loop.sh:2735,2743,2931`, `scripts/lib/dev-cycle-read.sh:1226`, `$S/bats-full.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 21** (`scripts/build-loop.sh:3116`): the `held` refusal's reason, "which --check-answer would read before a closing line", is false when the base line is another ID's `Q-NNN:` line. `held` fires for any QKEYS answer line, while `check_answer` reads only its own ID's line or an `**Answer` label (E3). The fix is to state the rule ("any answer line") without that reason. "On the default branch" means BASE, which equals main by the questions-moved check.
- **Claim 28** (`skills/dev-cycle/SKILL.md:1320-1322`): "like `refuse HEAD: --migrated` is fixed in the call" does not match the same item's remedy sentence (`:1353-1357`), which makes `refuse HEAD: --migrated` a stop. That sentence also leaves `refuse HEAD: --file-answered` out of its exceptions to "`refuse HEAD` means merge main in". Name the remedy directly (re-run 3 without the ID in `--answered`) and list it beside `--migrated` in the remedy sentence.

### Unverifiable
(none)

No Incorrect verdicts, so no hallucination-pattern entry was added.

## Goal-Alignment Note

The PR's goal: a file-read answer gets closed, and the close is re-checked against main's `check_answer` before it lands. Neither unflagged nor `--answered` can carry it. Other `--answered` and no-flag changes are left as they were.

The code does what its docs say on every point checked:
- QDIFF_AWK's END order (ok → mk → cleared → fok → unflagged → gone) matches the header and the comment block. E2 tested each branch.
- Image-lag closes are unchanged under all three flag states.
- No legitimate existing use is newly refused. A no-flag answers-cited close was already refused (as `gone`) and is now refused as `unflagged`. Under `--answered`, only the exact step-7 shape citing `docs/human-author/answers-` newly refuses. A session line such as `(from the chat)` still lands (test 52).
- `ANSWER_AWK`'s fourth line is opt-in, and the other three callers are unaffected.
- Row 20 and its renumbering, legend and "Why:" note match the code, and E1 runs all 182 tests in both suites green.

Both Mostly-accurate findings are about the text that routes a refusal, not about the gate's decisions. The gate fails closed in both cases: `held` refuses more than its reason says, and the both-flags line always refuses. The SKILL inconsistency (Claim 28) could send a session to merge main and re-run before it stops, but cannot land anything wrongly.
