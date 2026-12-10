Commit: fbc0b3a1

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-09-answers-file-close-line`, branch `feat/answers-file-close-line`)
**Scope:** full branch, `git diff 08a8cd088a87ca52b1fcd43552789f27f51bea31..HEAD -- . ':!docs/reviews'` (7 files: `docs/decisions/log.md`, `docs/working/research-2026-12-09-answers-file-close-line.md`, `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md`, two bats files), the plan text row 94 says it amends (`docs/working/plan-build-loop-handoff.md` D8), and commit messages `git log 08a8cd08..HEAD` (bccd0142, 16b9326b, fbc0b3a1). Final confirming pass, replicate 1 of 3.
**Checked:** 2026-12-09
**Total claims checked:** 35
**Summary:** 30 verified, 3 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 8 patterns). Closest suspects: "`build-loop.sh --check-answer` claimed ... but the option is `scripts/dev-cycle.sh`'s" (the branch's text says "--check-answer ID run on the default branch's commit" and its test runs `scripts/dev-cycle.sh --check-answer`, so it does not repeat it), and the test-count patterns (the research doc's "four gate cases and a skill-text case" was counted: Claim 8).

`Legibility-target` (requested by the caller; the SKILL.md read for this run does not define the field, so this report follows the i1 report's convention) names who acts on the text: **code reader** (comments in scripts), **skill-following agent** (SKILL.md), **owner** (decision log, plan, commits), **reviewer** (research doc).

Execution provenance (all runs: cwd `/workspace/.worktrees/wt-2026-12-09-answers-file-close-line`, outputs under `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-answers-file-close-line/review-2/code-fact-check-report-2026-12-09-answers-file-close-line-final-r1/`):
- E1 `timeout 900 bats -f '2026-12-09-answers-file-close-line|contract' test/scripts/build-loop-orchestrator.bats test/scripts/dev-cycle.bats`, exit 0, 2026-12-10T02:52:36Z, 9/9 ok, output `bats-new.txt`.
- E2 `timeout 900 bats -f 'image-lag|image-off|--answered|board' test/scripts/build-loop-orchestrator.bats test/scripts/board.bats`, exit 0, 2026-12-10T02:53:30Z, 11/11 ok, output `bats-regress.txt`.
- E3 `timeout 1200 bats -f 'cycle-diff|land-cycle' test/scripts/build-loop-orchestrator.bats`, exit 0, 2026-12-10T02:54:01Z, 22/22 ok (includes the two pre-existing image-lag close tests at `:1172` and `:1188`), output `bats-cyclediff.txt`.
- E4 `grep -c -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` printed `0` (as of 2026-12-10T02:5xZ; the image is time-varying), output inline in this report.
No process was left running (checked with `pgrep -u $(id -u) -fa bats` after E3: only the checking shell matched).

---

## Claim 1: "the gate lands that close only with `--file-answered Q-NNN`, after rebuilding the line from `check_answer` on main's commit"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the `--cycle-diff`/`--land-cycle` path for an entry closed in the exact shape (Status flip plus one `ID: [N] (from ...)` line) with and without the flag; does not establish behaviour for an ID also marked by `--migrated` without the flag (Claim 15).

`QDIFF_AWK` prints `file - LINE` only for an `fok` ID (`scripts/build-loop.sh:2746`: `else if (id in fok) { w = fileclosed(id); if (w == "") print id " " nf[id] " file - " fl; ...`), and `questions_rules` then calls `file_cleared` (`scripts/build-loop.sh:3111`), which runs `check_answer "$1" > "$GATE_TMP/cy.fa"` and compares `[[ "$3" == "$r" ]]` (`scripts/build-loop.sh:3050`, `:3057`). `check_answer` reads `git cat-file blob "$MAIN_SHA:$f"` (`scripts/lib/dev-cycle-read.sh:1426`). E1 test 1 lands the close with the flag and refuses it without (`cd_is "$(UF Q-001)"`).

**Evidence:** `scripts/build-loop.sh:2735-2751`, `scripts/build-loop.sh:3047-3058`, `scripts/build-loop.sh:3107-3118`, `scripts/lib/dev-cycle-read.sh:1426`, `test/scripts/build-loop-orchestrator.bats:1207-1225`, `bats-new.txt`

---

## Claim 2: "the cycle writes no answer line but the two the gate re-checks itself (row 82's image-lag close and this one)"

**Location:** `docs/decisions/log.md:117`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the answer lines the cycle writes on its own reading (image-lag `met` line, file close); does not cover in-session answers, which the cycle also writes and lands under `--answered`.

The skill still has the cycle write answers the user gave in session: step 9 item 3 passes "`--answered Q-NNN` for each answer the user gave this session that this iteration wrote" (`skills/dev-cycle/SKILL.md:1322`), and D8 itself says "you tell the orchestrator in its session, and it commits that answer" (`docs/working/plan-build-loop-handoff.md:93`). Read as "no answer line it did not receive from the user", the sentence is right; read literally, it omits that third kind. Precise version: "the cycle writes no answer line the user did not give in session but the two the gate re-checks itself".

**Evidence:** `docs/decisions/log.md:117`, `docs/working/plan-build-loop-handoff.md:91-95`, `skills/dev-cycle/SKILL.md:1320-1324`

---

## Claim 3: "`check_answer` gains row 20: a recorded closing line stands only while a line of the cited answers file still reads its option, so the owner's later edit or deletion is a `skip`" and "an ID in both flags refuses, because `--answered` skips every check"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers row 20's skip on a deleted, prose or [4] line and a removed file, and the both-flags refusal; does not establish the residual-risk prose (forged file, visibility), which is design rationale.

`if [[ "$hit" =~ ^(keep|drop|done)$ && "$rec" == "$a: ["[123]"] (from docs/human-author/answers-"*")" && -z "$cl" ]]; then echo "skip $a: ..."` (`scripts/lib/dev-cycle-read.sh:1481-1482`). Both flags: `[[ "$k" != "$id" ]] || { echo "refuse HEAD: --file-answered $id is also in --answered, which skips every check; ..."; bad=1; break; }` (`scripts/build-loop.sh:2928`). E1 tests 2 and 6 pass both.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1468-1483`, `scripts/build-loop.sh:2925-2930`, `test/scripts/dev-cycle.bats:1061-1093`, `bats-new.txt`

---

## Claim 4: "Behemoth Arsenal feedback F-005 and F-006 (16 and 10 entries left OPEN) and four entries here (Q-422, Q-424, Q-430, Q-431) open for 13 iterations until hand commit d6cfb215 ... Design: ... candidate C (Path A)"

**Location:** `docs/decisions/log.md:117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers that the commit and design doc exist and that the design doc states these counts; does not independently recount the 16/10 entries (in another repository) or the 13 iterations.

`git log -1 d6cfb215` prints "docs(questions): record answers-12-7-26 for Q-422, Q-424, Q-430, Q-431". The design doc states "**4 entries in 1 batch, each open for 13 iterations**" (`docs/working/research-2026-12-09-answers-file-marks-answered.md:103`) and the F-005/F-006 counts at `:106`; its merge is 3967c19f ("Merge branch 'docs/answers-file-marks-answered' (build-loop self-merge)").

**Evidence:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:25`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:103-106`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:292`

---

## Claim 5: "every other answer line still needs `--answered` (decision log row 82)"

**Location:** `docs/working/plan-build-loop-handoff.md:96`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the D8 amendment note in the plan, which row 94 says it amends; does not establish whether the plan is meant to carry each amendment (row 82's was written there, row 94's was not).

Row 94 says "this amends plan D8 (`docs/working/plan-build-loop-handoff.md`)", but the branch does not touch that file, and its D8 note still reads "`--cycle-diff` accepts exactly that change on exactly those slugs ...; every other answer line still needs `--answered` (decision log row 82)" (`docs/working/plan-build-loop-handoff.md:96`). Since this branch, a `--file-answered` close line lands without `--answered` and is refused under it (`scripts/build-loop.sh:2739`, `:2746`). A reader of D8 alone would believe `--answered` is the only route.

**Evidence:** `docs/working/plan-build-loop-handoff.md:91-96`, `docs/decisions/log.md:117`, `scripts/build-loop.sh:2739-2747`

---

## Claim 6: "Failure-pattern grep: FP-197, FP-200, FP-207, FP-208" with "Command: `grep -inE 'answers-file|answers file|cycle-diff|check-answer|check_answer|file-answered|QDIFF' docs/failure-patterns.md`"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:10-13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers that the command yields exactly those four IDs at this commit; does not judge the skip line's rationale.

Running the stated grep and extracting `FP-[0-9]*` printed `FP-197 FP-200 FP-207 FP-208` (command run in this session, cwd as above, exit 0; output inline because it is one line). The entries exist at `docs/failure-patterns.md:339`, `:342`, `:349`, `:350`.

**Evidence:** `docs/failure-patterns.md:339`, `docs/failure-patterns.md:342`, `docs/failure-patterns.md:349-350`

---

## Claim 7: FP notes: "`file_cleared` splits the source off with `answer_word`, as `approval()` does, and compares strings"; "the board already handles a per-entry skip (`board-collect.sh`'s `UNREADABLE` line)"; "row 20 reuses `answers_index`'s rows and adds no answers-file parser"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:30-39`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the three structural statements; does not establish how often the board meets a row-20 skip ("rarely" is a judgment).

`r="$(answer_word "$raw" "$1")"` in `file_cleared` (`scripts/build-loop.sh:3051`) mirrors `approval()`'s `r="$(answer_word "$raw" "$1")"` (`scripts/build-loop.sh:1994`). `scripts/lib/board-collect.sh:30` documents `UNREADABLE ID (check_answer: ...)`. Row 20's match iterates `for row in "${ANS_ROWS[@]}"` and only compares `"$rec" == "$a: [$n] (from $p:"*` (`scripts/lib/dev-cycle-read.sh:1459-1470`); no new awk program reads answers files.

**Evidence:** `scripts/build-loop.sh:1993-1996`, `scripts/build-loop.sh:3047-3058`, `scripts/lib/board-collect.sh:30`, `scripts/lib/dev-cycle-read.sh:1459-1477`

---

## Claim 8: "`ANSWER_AWK` prints ... a fourth line only when called with `-v wantrec=1` (so `board-collect.sh`'s `opened_of` ... is unchanged)" and "Tests: four gate cases and a skill-text case in `test/scripts/build-loop-orchestrator.bats`, t19 in `test/scripts/dev-cycle.bats`"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:50-57`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers every in-repo caller of `ANSWER_AWK` found by grep and the test count; does not cover callers outside `scripts/`, `hooks/`, `skills/`.

`print opened; if (wantrec) print rec` (`scripts/lib/dev-cycle-read.sh:1226`). Grep for `ANSWER_AWK` invocations: `scripts/lib/board-collect.sh:104` (`awk -v id="$1" "$FENCE_AWK$ANSWER_AWK"`), `scripts/questions.sh:1007`, `scripts/build-loop.sh:3086` pass no `wantrec`; only `check_answer` does (`scripts/lib/dev-cycle-read.sh:1426`). The orchestrator file gains four gate `@test`s and one SKILL.md `@test` (diff lines 563-637), dev-cycle.bats one (t19); E1 ran all six, ok.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1221-1227`, `scripts/lib/board-collect.sh:98-104`, `scripts/questions.sh:1007`, `scripts/build-loop.sh:3086`, `bats-new.txt`

---

## Claim 9: "Step 7 closes only an ID it puts on an `Applied:` line" and "`pathform` allows only `[A-Za-z0-9._/-]`, so `check_answer` never reads such a file and a close citing it refuses"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:66-71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the skill wording and pathform's character set; does not establish that a session follows the skill.

`When OPTION is \`keep\`, \`drop\` or \`done\` and the ID goes on an \`Applied:\` line below, close the entry in WT` (`skills/dev-cycle/SKILL.md:1005-1006`). `NAMECHARS='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-'` and `set="^[$NAMECHARS]+\$"` (`scripts/lib/dev-cycle-read.sh:208-210`). E1 test 3 pins the refusal for `answers-a) from b.txt`.

**Evidence:** `skills/dev-cycle/SKILL.md:1005-1009`, `scripts/lib/dev-cycle-read.sh:208-217`, `test/scripts/build-loop-orchestrator.bats:1253-1260`, `bats-new.txt`

---

## Claim 10: Pre-mortem families 3 and 5: "`--cycle-diff` refuses `docs/human-author/` (truth path), and `file_cleared` reads main ... Tested: a side-only answers file gives both refusals"; "`rubric-check.sh` closes a row only on keep, drop, done or unrecognized (read at `scripts/lib/rubric-check.sh:333-334`)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:78-84`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the two cited mechanisms and the line citation; does not establish family 2's self-merge floor (not re-read here beyond `truthrule`'s `record` class).

`elif [[ "$1" =~ ^docs/(decisions|human-author)/ ... ]]; then TRUTH_WHY="record"` (`scripts/lib/dev-cycle-read.sh:1017`) feeds `cycle_rules`' `refuse $p: $w; an in-cycle fix never edits it` (`scripts/build-loop.sh:2940-2942`); E1 test 2 asserts both `refuse docs/human-author/answers-side.txt: ` and the `open Q-007` refusal. `rubric-check.sh:333-334`: `out="$(answer_word "$out" "$x")"` then `case "$out" in "keep $x"|"drop $x"|"done $x"|"unrecognized $x") qdone[$x]=y ;; esac`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1017`, `scripts/build-loop.sh:2939-2943`, `scripts/lib/rubric-check.sh:325-338`, `test/scripts/build-loop-orchestrator.bats:1238-1240`, `bats-new.txt`

---

## Claim 11: Families 7-9: "an ID in both flags refuses (printed before the questions rules run ...)"; "`fileclosed` sits in the `else` chain after the `--migrated` branch, so a marked entry is held to `keysig` ... and a close fails as `gone`. Tested with `questions.sh migrate`'s real output"; "`fileclosed` returns `held` when the base copy holds any answer-labelled line"; "`--cycle-diff` refuses a questions change when main's questions files moved since the base, and `--land-cycle` refuses unless `--main` equals `MAIN_SHA`"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:86-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the rule order, the held branch and the two timing refusals as coded; does not establish the inherited fast-forward property (cited to another doc).

Both-flags loop at `scripts/build-loop.sh:2926-2930` runs before `questions_rules "$base" "$side" "${qi[@]}"` (`:2993`). Chain: `if (id in mk) { ... } else if (cleared(id)) ... else if (id in fok) ...` and a fall-through `print ... " gone"` (`:2740-2748`). `if (fa) return "held"` where `flip` sets `fa = 1` on any `a` key line (`:2693`, `:2705`). Timing: `cmp -s "$t.lb" "$t.lm" || { echo "refuse docs/working/questions.md: the default branch changed the questions files since the fork point $base; ..."` (`:2849`) and `[[ "$LAND_MAIN" == "$MAIN_SHA" ]] || { echo "refuse HEAD: the default branch is at $MAIN_SHA, not --main's $LAND_MAIN; ..."` (`:3133`). E1 test 4 runs `bash "$QS" migrate` and expects `$(GONE Q-004)`.

**Evidence:** `scripts/build-loop.sh:2688-2714`, `scripts/build-loop.sh:2735-2751`, `scripts/build-loop.sh:2849`, `scripts/build-loop.sh:2921-2993`, `scripts/build-loop.sh:3133`, `test/scripts/build-loop-orchestrator.bats:1262-1267`, `bats-new.txt`

---

## Claim 12: "--file-answered ID (repeatable; ... an ID also in --answered refuses, "refuse HEAD: --file-answered"; a repeat or an unused one is ignored)"

**Location:** `scripts/build-loop.sh:243-249`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers argument parsing, the both-flags refusal and repeated/unused IDs on an unchanged or archived entry; does not cover an unused ID naming a new entry (it falls to the existing `new` rule, unaffected).

Parsing appends: `elif [[ "$1" == --file-answered && $# -ge 2 && "$2" =~ ^Q-[0123456789]+$ ]]; then FILE_ANSWERED+=("$2")` (`:913`). `fok[x[i]] = 1` dedups (`:2730`); an `fok` ID whose entry is unchanged hits `if (o[id] == nw[id]) continue` (`:2737`). E1 test 1 passes `--file-answered Q-001` twice and an unused `Q-007` and gets `ok`.

**Evidence:** `scripts/build-loop.sh:910-918`, `scripts/build-loop.sh:2730-2737`, `scripts/build-loop.sh:2926-2930`, `test/scripts/build-loop-orchestrator.bats:1207-1212`, `bats-new.txt`

---

## Claim 13: "among its key lines (heading, **Needs:**, answer lines; other lines stay free), only by its Status OPEN to ANSWERED and one line "ID: [N] (from PATH:LINE)" added, N 1, 2 or 3, which must equal, byte for byte (a trailing CR dropped, as every reader drops it), the line built from --check-answer"

**Location:** `scripts/build-loop.sh:249-256`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the key-line set, the shape test, the literal comparison and trailing-CR stripping in both readers; does not establish handling of a CR elsewhere on the line (FENCE_AWK refuses such a file before any comparison).

QKEYS_AWK emits only `h`, `n`, `a` (and `m`) lines and strips CR first: `{ sub(/\r$/, "") }` (`:2628`, `:2630-2635`); ANSWER_AWK does the same (`scripts/lib/dev-cycle-read.sh:1190`), and `fence()` refuses any remaining `\r` (`scripts/lib/dev-cycle-read.sh:306`). Shape: `index(x, "a" id ": [") == 1 && substr(x, q + 5, 1) ~ /^[123]$/ && substr(x, q + 6, 8) == "] (from " && x ~ /\)$/` and `return (met == 1 && r == e) ? "" : "shape"` (`:2710-2713`). Comparison is a quoted `[[ "$3" == "$r" ]]` (`:3057`), a literal match. The value reaches it through `while read -r i f k c m` (`:3109`), which keeps interior whitespace of the last field; leading/trailing blanks cannot occur because the line starts with the ID and must end with `)`.

**Evidence:** `scripts/build-loop.sh:2626-2636`, `scripts/build-loop.sh:2703-2714`, `scripts/build-loop.sh:3047-3058`, `scripts/build-loop.sh:3109-3111`, `scripts/lib/dev-cycle-read.sh:306`, `scripts/lib/dev-cycle-read.sh:1190`, `bats-new.txt`

---

## Claim 14: "Each other case refuses: an answer line already on BASE, a line other than check_answer's and an answer it does not read from a file each name that gap; any other shape names the shape required"

**Location:** `scripts/build-loop.sh:256-259`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the four refusal texts and which outcome prints each; does not cover refusals from other rules that may print alongside (truth path, fence).

`filebad held` → "already holds an answer line" (`:3113`); `filebad` shape → "changes other than by its one Status OPEN to ANSWERED and one added line ..." (`:3114`); `file_cleared` → "--check-answer reads \"$raw\" ..., not keep, drop or done from an answers file" (`:3054`) or "closing line \"$3\" is not \"$r\"" (`:3057`). E1 test 2 asserts each text.

**Evidence:** `scripts/build-loop.sh:3047-3058`, `scripts/build-loop.sh:3109-3117`, `test/scripts/build-loop-orchestrator.bats:1227-1251`, `bats-new.txt`

---

## Claim 15: "That close without the flag, or under --answered with its line citing docs/human-author/answers-, refuses naming --file-answered."

**Location:** `scripts/build-loop.sh:259-261`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** code reader
**Scope:** Covers IDs in neither list and IDs in `--answered` only; the residue is an unflagged ID whose entry a `--migrated` ERE marked, which refuses as `gone` instead.

`if (id in ok) { if (!(id in fok) && fileclosed(id) == "" && index(fl, " (from docs/human-author/answers-")) print id " " nf[id] " unflagged"; continue }` (`:2739`) and `else if (fileclosed(id) == "") { print id " " nf[id] " unflagged"; continue }` (`:2747`) are right for those two cases. But the `unflagged` branch sits after `if (id in mk) { ... }` in the same `if/else` chain (`:2740-2747`; excerpt ends `:2747`; enclosing END block continues to `:2751` — read): a marked ID whose close changes `keysig` leaves the mk block without `continue` and reaches `print ... " gone"` (`:2748`), the "heading, Needs or answer lines changed ... not in --answered" text, which names `--answered`. The refusal still holds (fails closed); only the named remedy differs. The same qualifier applies to the fbc0b3a1 subject (Claim 34). Precise version: "... refuses naming --file-answered (an entry a --migrated ERE marks refuses as gone)".

**Evidence:** `scripts/build-loop.sh:2735-2751`, `scripts/build-loop.sh:3115-3116`

---

## Claim 16: "when the answer came from an owner's answers file and the entry is still open, MERGE_WHY ends " (from PATH:LINE)" (a closed one reads as its recorded line)"

**Location:** `scripts/build-loop.sh:1985-1987`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** code reader
**Scope:** Covers the suffix on every refusal path of `approval()`; does not cover a closed entry whose row-20 skip makes MERGE_WHY a skip text (also no suffix).

`[[ "$raw" == "$r" ]] || from=" (from ${raw#"$r from "})"` (`:1996`); `check_answer` prints `from SRC` only when `[[ -n "$src" && "$hit" == open ]]`, else `"$hit $a"` (`scripts/lib/dev-cycle-read.sh:1485`), so a closed entry yields no suffix and its result is the recorded line's option. `$from` ends every refusal message (`:2001-2006`).

**Evidence:** `scripts/build-loop.sh:1988-2007`, `scripts/lib/dev-cycle-read.sh:1484-1485`

---

## Claim 17: QDIFF_AWK header: "A third passes only for an ID in fids (--file-answered), after the two above, so an ID also --migrated is held to keysig and fails closed ... Printed "ID F file - LINE" ... "ID F filebad held" ... or "ID F filebad shape". The same shape on an ID in neither list, or in ok (--answered) with a line citing docs/human-author/answers-, prints "ID F unflagged""

**Location:** `scripts/build-loop.sh:2652-2663`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the print forms and rule order; "neither list" is read as "in neither ok nor fids and not marked by --migrated", the latter being covered by "after the two above" (Claim 15 records the header's unqualified wording).

Print forms match `:2746-2747` (`" file - " fl`, `" filebad " w`, `" unflagged"`). An `fok` ID in `mk` never reaches `fileclosed` (chain at `:2740-2746`), and E1 test 4 refuses it as `gone`. `body lines are not key lines, so stay free` matches QKEYS_AWK's key-line-only output (`:2630-2635`).

**Evidence:** `scripts/build-loop.sh:2652-2663`, `scripts/build-loop.sh:2735-2751`, `bats-new.txt`

---

## Claim 18: "flip(id): key lines of id on the base, each Status OPEN made ANSWERED; sets fc (how many were flipped), fa (1 when the base holds an answer line) and fslug" and the `cleared()` refactor onto `flip()` keeps image-lag behaviour

**Location:** `scripts/build-loop.sh:2685-2729`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers equivalence of the old inline loop and `flip()` for `cleared()` (same `e`, count and slug), plus the existing image-lag tests; does not establish anything about globals `cc`/`cm` beyond their unchanged assignment.

Old body (diff `:223-244`): the same loop with local `c` and `slug`, then `if (c != 1 || !(slug == "image-lag" || ...)) return 0`. New: `e = flip(id); slug = fslug` then `if (fc != 1 || !(slug == "image-lag" || ...)) return 0` (`:2717-2718`); `flip` builds `e` with identical statements (`:2689-2701`), and `fa` is not read by `cleared`. The `in2` guard stays first (`:2716`). E3 ran the two image-lag close tests (`build-loop-orchestrator.bats:1172`, `:1188`) with 20 other `--cycle-diff`/`--land-cycle` tests: 22/22 ok.

**Evidence:** `scripts/build-loop.sh:2688-2729`, `test/scripts/build-loop-orchestrator.bats:1172-1205`, `bats-cyclediff.txt`

---

## Claim 19: "--answered skips every check, so a close citing an answers file is refused there: only --file-answered re-checks it." and "--answered skips every check of its IDs (QDIFF_AWK's ok): a file-read ID there would land unchecked."

**Location:** `scripts/build-loop.sh:2738`, `scripts/build-loop.sh:2925`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the `ok` branch for an ID in both lists (no check at all, so the refusal in `cycle_rules` is what stops it) and in `ok` alone (only the unflagged shape check); does not establish that a session answer under `--answered` with a line merely resembling the shape passes in every form (one form tested).

For `id in ok && id in fok` the branch does nothing but `continue` (`:2739`), so the HEAD refusal at `:2928` is the only stop; for `ok` alone, a session line `Q-001: [1] (from the chat)` passes (E1 test 2: `cd_is ok --answered Q-001`) because `index(fl, " (from docs/human-author/answers-")` is 0. No pre-branch skill text wrote an answers-file citation under `--answered`, so no prior legitimate use is newly refused (paraphrased — no quote available because the claim covers absence: the base SKILL.md had no close-from-file instruction, per the diff's `-` lines at `skills/dev-cycle/SKILL.md:1005`).

**Evidence:** `scripts/build-loop.sh:2735-2739`, `scripts/build-loop.sh:2925-2930`, `test/scripts/build-loop-orchestrator.bats:1241-1245`, `bats-new.txt`

---

## Claim 20: "file_cleared ID F LINE: ... "OPTION ID from SRC" (OPTION keep, drop or done) builds "ID: [N] (from SRC)", N the option's number, compared byte for byte. answer_word splits SRC off, as approval() does, so the suffix has one parser (FP-208). Prints a refuse line and fails otherwise."

**Location:** `scripts/build-loop.sh:3042-3046`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the whole function `:3047-3058`; does not establish `check_answer`'s own SRC selection (the first file line not passed over).

```bash
# scripts/build-loop.sh:3052-3057
case "$r" in "keep $1") n=1 ;; "drop $1") n=2 ;; "done $1") n=3 ;; *) n="" ;; esac
if [[ -z "$n" || "$raw" == "$r" ]]; then
  echo "refuse docs/working/$2: ..."; return 1
fi
r="$1: [$n] (from ${raw#"$r from "})"
[[ "$3" == "$r" ]] || { echo "refuse docs/working/$2: ..."; return 1; }
```

`raw == r` (no `from`) refuses, so an entry's own answer never passes.

**Evidence:** `scripts/build-loop.sh:3047-3058`, `scripts/lib/dev-cycle-read.sh:1408-1410`, `bats-new.txt`

---

## Claim 21: "ANSWER_AWK prints the entry's first answer line, when it is an ID: line, as a fourth line only when called with -v wantrec=1"; other callers unaffected

**Location:** `scripts/lib/dev-cycle-read.sh:1208`, `scripts/lib/dev-cycle-read.sh:1226`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** code reader
**Scope:** Covers `rec`'s assignment and print and the three other call sites; does not cover out-of-repo callers.

`if (index(line, id ":") == 1) { result = option(...); rec = line; done = 1; next }` inside `!done` (`:1206-1208`), where `line` has `- ` stripped; a label line also sets `done = 1` (`:1219`) without `rec`, so `rec` is set only when the first answer line is an `ID:` line. `if (wantrec) print rec` (`:1226`). Call sites without `wantrec`: `scripts/lib/board-collect.sh:104`, `scripts/questions.sh:1007`, `scripts/build-loop.sh:3086`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1184-1227`, `scripts/lib/board-collect.sh:104`, `scripts/questions.sh:1007`, `scripts/build-loop.sh:3086`

---

## Claim 22: "rows 16-18 are checked line by line ...; rows 19 and 20 after the last line"

**Location:** `scripts/lib/dev-cycle-read.sh:1341-1342`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** code reader
**Scope:** Covers the position and order of rows 19 and 20; does not re-verify rows 1-18.

Row 19 `if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized ]]` (`:1479`) then row 20 (`:1481-1483`), both after the `for row in "${ANS_ROWS[@]}"` loop closes at `:1477`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1459-1485`

---

## Claim 23: Row 20: "H keep, drop or done, its first answer line an ID: line REC (an **Answer...** label line above it hides it) starting "ID: [N] (from docs/human-author/answers-" (N 1-3) and ending ")", and no file line P:L (not passed over) with R option N and REC "ID: [N] (from P:" then digits and ")" | skip ID: its entry in W records "REC", but no line of that answers file ..."

**Location:** `scripts/lib/dev-cycle-read.sh:1362`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers each condition against `:1468-1483` and t19; does not establish that the 16/17 "passed over" logic for answered entries without an Opened: date (no window: every line compared) is what the owner expects.

Label hiding: Claim 21. Prefix/suffix: `"$rec" == "$a: ["[123]"] (from docs/human-author/answers-"*")"` (`:1481`). Match: `[[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]; then x="${rec#...}"; [[ ! "$x" =~ ^[0123456789]+\)$ ]] || cl=1` (`:1470`), after the passed-over `continue` at `:1465`, with `n` from `res` (`:1469`). Skip text matches `:1482`. E1 test 6 (t19) passes.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1459-1483`, `test/scripts/dev-cycle.bats:1061-1093`, `bats-new.txt`

---

## Claim 24: Renumbered rows "21 | H open, SRC set | R1 ID from SRC" and "22 | otherwise ..."; legend "t19 dev-cycle.bats --check-answer holds a closing line from an answers file to that file"

**Location:** `scripts/lib/dev-cycle-read.sh:1363-1364`, `scripts/lib/dev-cycle-read.sh:1387`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the contract-table test's checks (labels have legend lines, each prefix starts one `@test`); does not check that no other text still cites "row 20"/"row 21" by old number.

E1 test 7 ("check_answer's contract table names only tests that exist") ok; the t19 prefix matches the new `@test` title at `test/scripts/dev-cycle.bats:1061`. Rows 21/22 text matches `:1485`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1343-1387`, `test/scripts/dev-cycle.bats:1061`, `bats-new.txt`

---

## Claim 25: "Row 20 ... keys on the cited path and the ID, never the line number, so a reflow of the file stands. So an answers file a closed entry cites stays on main: deleting it turns that entry's reading into this skip for good (archived entries included)."

**Location:** `scripts/lib/dev-cycle-read.sh:1399-1404`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers reflow and file removal for entries in questions.md; "archived entries included" rests on `check_answer` reading the archive the same way (`:1418`), not on a dedicated test.

`x` must be any digits then `)` (`:1470`), so the line number is not compared. t19 reflows the file and keeps `keep Q-1 ... done Q-5`, then removes the file and gets the row-20 skip for Q-1 even with another answers file reading `[1]`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1418-1439`, `scripts/lib/dev-cycle-read.sh:1468-1483`, `test/scripts/dev-cycle.bats:1072-1092`, `bats-new.txt`

---

## Claim 26: "Four lines (result, heading, Opened, the first "ID:" answer line: wantrec); $(...) drops trailing empty ones, read leaves them empty."

**Location:** `scripts/lib/dev-cycle-read.sh:1436`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the parse at `:1437`; does not establish behaviour of a heading or Opened field containing a newline (impossible: awk prints per line).

`{ IFS= read -r hit; IFS= read -r head; IFS= read -r opened; IFS= read -r rec; } <<<"$r" || :` (`:1437`): a `read` at end of input empties its variable and fails, and `|| :` absorbs the group's status. t19's open/closed entries with and without `rec` read correctly (E1 test 6).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1426-1439`, `bats-new.txt`

---

## Claim 27: Step 7: "When OPTION is keep, drop or done and the ID goes on an Applied: line below, close the entry in WT: its Status OPEN to ANSWERED and, under its **Needs:** line, Q-NNN: [N] (from PATH:LINE), N the option's number and PATH:LINE as printed, nothing else; step 9 lands it with --file-answered, which rebuilds that line from main and refuses any other."

**Location:** `skills/dev-cycle/SKILL.md:1005-1009`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** skill-following agent
**Scope:** Covers that the gate accepts exactly this text and placement; does not establish placement requirements (the gate accepts the line anywhere among key lines).

The text equals `file_cleared`'s build `"$1: [$n] (from ${raw#"$r from "})"` (`scripts/build-loop.sh:3056`) from `check_answer`'s `"$fr $a from $src"` (`scripts/lib/dev-cycle-read.sh:1485`). E1 test 1 closes with the test helper `close`, which inserts the line under `**Needs:**`, and lands it.

**Evidence:** `skills/dev-cycle/SKILL.md:1005-1009`, `scripts/build-loop.sh:3056`, `scripts/lib/dev-cycle-read.sh:1485`, `bats-new.txt`

---

## Claim 28: "and so does every file answer while `grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` exits non-zero (an image older than this rule, whose usage line would stop step 9)"

**Location:** `skills/dev-cycle/SKILL.md:1009-1011`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** skill-following agent
**Scope:** Covers the grep's meaning against this branch's script (the string occurs in its usage and header) and the old script's exit on an unknown flag; does not establish that d6.sh always runs `/opt/claude-workflows/scripts/build-loop.sh` on every host.

The base script's loop ends `else usage "--land-cycle takes ..."` / `usage "--cycle-diff takes only --answered Q-NNN and --migrated ID, one ID each"` and `usage()` does `exit 1` (diff `:163`, `:183-184`). The branch's file holds `--file-answered` (`scripts/build-loop.sh:115-116`, `:164`). E4: the image copy at `/opt/claude-workflows/scripts/build-loop.sh` exists and holds 0 occurrences today, so the gate keeps the cycle from closing now (true as of 2026-12-10T02:5xZ). d6.sh runs `/opt/claude-workflows/scripts/d6.sh SCRIPT` per `skills/dev-cycle/SKILL.md:58-61`.

**Evidence:** `skills/dev-cycle/SKILL.md:58-64`, `skills/dev-cycle/SKILL.md:1009-1011`, `scripts/build-loop.sh:887`, `scripts/build-loop.sh:910-918`

---

## Claim 29a: "and so does an entry closed from a file ... whose cited file no longer has a line for it reading that option (so an answers file a closed entry cites is never deleted)"

**Location:** `skills/dev-cycle/SKILL.md:1013-1015`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** skill-following agent
**Scope:** Covers the skip's trigger; does not cover the "(below)" pointer (Claim 29b).

Row 20 (`scripts/lib/dev-cycle-read.sh:1481-1483`), tested by t19 (E1 test 6).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1481-1483`, `bats-new.txt`

---

## Claim 29b: "an entry closed from a file (below)"

**Location:** `skills/dev-cycle/SKILL.md:1014`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** skill-following agent
**Scope:** Covers the cross-reference direction only; low impact (a reader finds the close four lines up).

The close is described above this sentence, in the same paragraph ("close the entry in WT: its `Status` OPEN to ANSWERED ...", `skills/dev-cycle/SKILL.md:1006-1008`); nothing below in step 7 (`:1016-1047`) or step 8 describes it, and step 9 only archives and lands it. The pointer should read "(above)".

**Evidence:** `skills/dev-cycle/SKILL.md:1005-1015`, `skills/dev-cycle/SKILL.md:1016-1048`

---

## Claim 30: Step 9 item 1: "(and first `questions.sh archive` through d6 from WT when step 7 closed a file answer)"

**Location:** `skills/dev-cycle/SKILL.md:1309-1310`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** skill-following agent
**Scope:** Covers that `archive` moves ANSWERED entries and that the gate accepts an archive move after the close; the gate test simulates the move with `sed`, not with `questions.sh archive`'s real output.

`questions.sh archive    move ANSWERED entries to the archive, reindex` (`scripts/questions.sh:34`), and `check` warns while an ANSWERED entry stays in questions.md (`scripts/questions.sh:456-457`). The gate compares key lines without the file name (`scripts/build-loop.sh:2639-2641`: "without F, so an archive move is no change"), and E1 test 1 passes after a whole-entry move.

**Evidence:** `scripts/questions.sh:34`, `scripts/questions.sh:456-457`, `scripts/build-loop.sh:2637-2641`, `test/scripts/build-loop-orchestrator.bats:1210-1212`, `bats-new.txt`

---

## Claim 31: Step 9 item 3: "`--file-answered Q-NNN` for each entry step 7 closed from an answers file (never `--answered`, which skips the re-check; both refuses, `refuse HEAD: --file-answered`, which like `refuse HEAD: --migrated` is fixed in the call, never by merging main)" and "`--answered` (but for ... a `--file-answered` close whose line equals the one main's `--check-answer` gives)"

**Location:** `skills/dev-cycle/SKILL.md:1320-1322`, `skills/dev-cycle/SKILL.md:1337-1338`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** skill-following agent
**Scope:** Covers the refusal text and that it depends only on the argument lists; does not cover the step's routing table for other `refuse HEAD` lines.

The refusal depends only on `FILE_ANSWERED` and `ANSWERED` (`scripts/build-loop.sh:2926-2930`), so merging main cannot change it. Text starts `refuse HEAD: --file-answered` (`:2928`). E1 test 2 asserts it.

**Evidence:** `scripts/build-loop.sh:2926-2930`, `skills/dev-cycle/SKILL.md:1320-1338`, `bats-new.txt`

---

## Claim 32: Step 9 item 4: "`--land-cycle --main M`, with the same `--answered`, `--file-answered` and `--migrated`"

**Location:** `skills/dev-cycle/SKILL.md:1358`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** skill-following agent
**Scope:** Covers that `--land-cycle` accepts and applies `--file-answered`; does not re-verify the land's fast-forward.

The parse loop is shared by both modes (`scripts/build-loop.sh:910-918`) and the land judges by the same rules; E1 test 1 refuses `--land-cycle` without the flag (two `UF` lines for the archive) and lands with it.

**Evidence:** `scripts/build-loop.sh:910-918`, `test/scripts/build-loop-orchestrator.bats:1213-1218`, `bats-new.txt`

---

## Claim 33: Commit bccd0142 and 16b9326b bodies: "the gate rebuilds the closing line from check_answer on main and compares it byte for byte. check_answer row 20 keeps a later edit of the cited file line loud"; "ANSWER_AWK prints the recorded line only with wantrec, leaving board-collect untouched"; "an image older than this rule prints a usage line and stops step 9"

**Location:** `git log 08a8cd08..HEAD` (bccd0142, 16b9326b)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers each behavioural sentence (see Claims 1, 21, 23, 28); does not cover "Decision-log row 94 amends D8", whose plan text was not updated (Claim 5).

As cited in Claims 1, 21, 23 and 28.

**Evidence:** `scripts/build-loop.sh:3047-3058`, `scripts/lib/dev-cycle-read.sh:1226`, `scripts/lib/dev-cycle-read.sh:1481-1483`, `scripts/build-loop.sh:887`, `bats-new.txt`

---

## Claim 34: Commit fbc0b3a1: "A close citing an answers file with no flag, or under --answered alone, now refuses naming --file-answered ... The both-flags refusal starts "refuse HEAD: --file-answered" (routed like --migrated)."

**Location:** `git log 08a8cd08..HEAD` (fbc0b3a1)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers both sentences; the residue is the same as Claim 15 (an unflagged close of a `--migrated`-marked entry refuses as `gone`).

`unflagged` prints at `scripts/build-loop.sh:2739` and `:2747`, but not for an `mk` ID (`:2740-2748`). The HEAD refusal text is right (`:2928`).

**Evidence:** `scripts/build-loop.sh:2735-2751`, `scripts/build-loop.sh:2928`

---

## Claims Requiring Attention

### Incorrect
- **Claim 29b** (`skills/dev-cycle/SKILL.md:1014`): "an entry closed from a file (below)" points down, but the close is described above in the same paragraph; change to "(above)".

### Stale
- **Claim 5** (`docs/working/plan-build-loop-handoff.md:96`): D8's amendment note still says "every other answer line still needs `--answered` (decision log row 82)"; row 94 says it amends D8, but the plan carries no note for `--file-answered`.

### Mostly Accurate
- **Claim 2** (`docs/decisions/log.md:117`): "the cycle writes no answer line but the two the gate re-checks itself" omits in-session answers the cycle writes under `--answered`; add "that the user did not give in session".
- **Claim 15** (`scripts/build-loop.sh:259-261`): an unflagged close of an entry a `--migrated` ERE marked refuses as `gone` (naming `--answered`), not `unflagged`; add the exception or move the `unflagged` check ahead of the mk branch for that case.
- **Claim 34** (commit fbc0b3a1): same residue as Claim 15.

### Unverifiable
- None.

## Goal-Alignment Note

The branch's goal: when the dev cycle acts on an answer from a committed answers file, it closes the entry, and the gate lands that close only with `--file-answered`, after rebuilding the line from `check_answer` on main's commit. A later owner edit or deletion of the cited line turns into a `skip` (row 20). The code does this. The gate accepts exactly one key-line change, the line equal to the one rebuilt on main. It fails closed in every other case: an ID in both flags, a `--migrated` entry, a base entry that already holds an answer line, a wrong option or path, an answer `check_answer` does not read from a file, and every other shape. A session answer under `--answered` still passes unless its line cites `docs/human-author/answers-`. The `cleared()` refactor keeps the image-lag behaviour (22/22 `--cycle-diff`/`--land-cycle` tests). The six new tests, the contract-table tests and the adjacent board tests pass (E1-E3).

The text needs three fixes, none affecting what the code does. The D8 plan note is now stale, and row 94 says it amends D8 (Claim 5). The skill's "(below)" pointer is wrong (Claim 29b). The header and the commit say every unflagged close names `--file-answered`, but a `--migrated`-marked entry still refuses as `gone` (Claims 15, 34). The skill's own image gate also matters: today the image's `build-loop.sh` lacks `--file-answered` (E4), so the cycle will not close any entry until the image is rebuilt from this code. That is the intended fail-safe, but nothing happens until the rebuild.
