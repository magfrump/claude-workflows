Commit: fbc0b3a1

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-answers-file-close-line (claude-workflows, branch feat/answers-file-close-line)
**Scope:** full branch, `git diff 08a8cd088a87ca52b1fcd43552789f27f51bea31..HEAD -- . ':!docs/reviews'` (7 files) plus the three commit messages `08a8cd08..fbc0b3a1`; final confirming pass, replicate 2 of 3
**Checked:** 2026-12-09
**Total claims checked:** 30
**Summary:** 27 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`, 8 entries). The closest logged pattern is "`build-loop.sh --check-answer` claimed … but the option is `scripts/dev-cycle.sh`'s". Every `--check-answer` mention in this diff was checked against it. All of them say what `check_answer` reads, or show `dev-cycle.sh --check-answer` (bats at `test/scripts/build-loop-orchestrator.bats:1234`). None calls `build-loop.sh --check-answer`, so that pattern does not recur.

Every claim carries a `Legibility-target:` line. Its value is the reader the claim's text is written for: `maintainer` (code comments, the contract table), `orchestrator` (SKILL.md instructions the dev cycle follows), `owner` (decision log, commit messages) or `reviewer` (the research doc's build notes and pre-mortem).

Execution provenance. Logs are in `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-answers-file-close-line/review-2/code-fact-check-report-2026-12-09-answers-file-close-line-final-r2/`, called `$S` below. Unless noted, the working directory was `/workspace/.worktrees/wt-2026-12-09-answers-file-close-line`.
- E1, 2026-12-10T02:51:40Z. Ran `timeout 900 bats --filter 'answers-file-close-line|answers file to that file|label regex|contract' test/scripts/build-loop-orchestrator.bats test/scripts/dev-cycle.bats`. Exit 0, 10/10 ok. Output: `$S/bats-new.txt`.
- E2, 2026-12-10T02:52:41Z. Ran `timeout 1500 bats --jobs 8 test/scripts/build-loop-orchestrator.bats test/scripts/dev-cycle.bats test/scripts/questions-counts.bats test/scripts/board.bats test/scripts/build-loop-merge.bats`. Exit 1: 295 of 296 ok. The one failure was `board.bats` test 222, "a symlink in the git directory refuses the write". The diff does not touch that path. Output: `$S/bats-suites.txt`, `$S/bats-suites.ts`.
- E2b, 2026-12-10T02:54:25Z. Reran that one board test alone (`bats -f 'a symlink in the git directory refuses the write' test/scripts/board.bats`). Exit 0, ok, so the E2 failure was flaky under concurrent load from other sessions' bats runs. Output: `$S/bats-board-222-rerun.txt`.
- E3, 2026-12-10T02:52:15Z. Ran a probe, `timeout 300 bats probe.bats` in `$S`, that loads the repo's `test/lib/build-loop-fixtures` and the `fa` fixture copied from the orchestrator suite. Cases P1-P9 are described where they are used. The probe ends in `false` so its output prints. Output: `$S/probe-out.txt`, probe source `$S/probe.bats`.
- E4, 2026-12-10T02:53:43Z. Ran `timeout 300 bats probe2.bats` in `$S`: a real `scripts/questions.sh archive` after a file close, then `--cycle-diff --file-answered Q-001`. Output: `$S/probe2-out.txt`.
- E5, 2026-12-10T02:54:14Z. Ran the base commit's `scripts/` (`git archive 08a8cd08 scripts`) as `timeout 60 bash ../scripts/build-loop.sh --cycle-diff --file-answered Q-001` in a throwaway repo, `$S/oldimg/repo`. Exit 1. Output: `$S/oldimg-out.txt`.
- E6, 2026-12-10T02:54:38Z. Ran the research doc's failure-pattern grep. Exit 0. Output: `$S/fp-grep.txt`.

No process I started is still running: every run above was in the foreground or has finished. The other `bats` processes visible in `ps` at 02:54Z were other replicates' runs (their commands are `bats -j 4 test/scripts/board.bats …` and `bats -f cycle-diff|land-cycle …`, not mine), and I did not touch them.

---

## Claim 1: "The dev cycle records an answer it read from an owner's committed answers file: step 7 closes the entry it acted on (Status ANSWERED plus `Q-NNN: [N] (from PATH:LINE)`), and the gate lands that close only with `--file-answered Q-NNN`, after rebuilding the line from `check_answer` on main's commit … `check_answer` gains row 20 … the owner's later edit or deletion is a `skip`, not silence … an ID in both flags refuses"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the row says the gate, step 7 and row 20 do. It does not establish the row's history figures: the external Behemoth Arsenal F-005/F-006 counts and "open for 13 iterations".
**Legibility-target:** owner

The gate rebuilds the line in `file_cleared`, from `check_answer` run on main's commit:

```bash
# scripts/build-loop.sh:3050-3057
  check_answer "$1" > "$GATE_TMP/cy.fa"; raw="$(< "$GATE_TMP/cy.fa")"
  r="$(answer_word "$raw" "$1")"
  case "$r" in "keep $1") n=1 ;; "drop $1") n=2 ;; "done $1") n=3 ;; *) n="" ;; esac
  ...
  r="$1: [$n] (from ${raw#"$r from "})"
  [[ "$3" == "$r" ]] || { echo "refuse docs/working/$2: ..."; return 1; }
```

An ID in both flags refuses at `scripts/build-loop.sh:2926-2930` (`echo "refuse HEAD: --file-answered $id is also in --answered, ..."`). Row 20 is at `scripts/lib/dev-cycle-read.sh:1480-1483`. Both are pinned by bats that passed in E1: orchestrator tests 1-4 and dev-cycle t19.

**Evidence:** `scripts/build-loop.sh:2921-2930`, `scripts/build-loop.sh:3042-3058`, `scripts/lib/dev-cycle-read.sh:1478-1485`, `$S/bats-new.txt`

---

## Claim 2: "this amends plan D8 (`docs/working/plan-build-loop-handoff.md`) and row 82 … Design: … candidate C (Path A) … hand commit d6cfb215"

**Location:** `docs/decisions/log.md:117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the cited D8, row 82, candidate C/Path A and commit d6cfb215 exist and are what the row says. It does not establish whether "amends" is the right word, which is a judgment.
**Legibility-target:** owner

- `docs/working/plan-build-loop-handoff.md:91` reads "**D8. Answers that unblock autonomous work are read from main's commit.**".
- Row 82, at `docs/decisions/log.md:105`, reads "The dev cycle runs migrations itself and closes a cleared image-lag entry; this amends plan D8 and D13".
- `docs/working/research-2026-12-09-answers-file-marks-answered.md:206` reads "Decision: **Path A, C.**".
- `git show --stat d6cfb215` gives "docs(questions): record answers-12-7-26 for Q-422, Q-424, Q-430, Q-431".

**Evidence:** `docs/working/plan-build-loop-handoff.md:91`, `docs/decisions/log.md:105`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:206`

---

## Claim 3: "Failure-pattern grep: FP-197, FP-200, FP-207, FP-208" (with the command `grep -inE 'answers-file|answers file|cycle-diff|check-answer|check_answer|file-answered|QDIFF' docs/failure-patterns.md`)

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:10-12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the set of FP IDs the stated command matches on the branch. It does not establish whether the "Failure-pattern skip" judgment is right.
**Legibility-target:** reviewer

E6 matched four entries: `docs/failure-patterns.md:339` (`- **FP-197`), `:342` (`- **FP-200`), `:349` (`- **FP-207`) and `:350` (`- **FP-208`). Base 08a8cd08 gives the same set.

**Evidence:** `docs/failure-patterns.md:339-350`, `$S/fp-grep.txt`

---

## Claim 4: "FP-208 … the gate's `file_cleared` splits the source off with `answer_word`, as `approval()` does, and compares strings. The new `check_answer` row compares an exact prefix `Q-NNN: [N] (from P:` and a digits-and-`)` tail; it never parses the suffix."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:15-18`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two code sites named. It does not establish that no other new parser of the ` from ` suffix exists elsewhere in the repo; only the diff's additions were read.
**Legibility-target:** reviewer

```bash
# scripts/build-loop.sh:3051   (file_cleared)
  r="$(answer_word "$raw" "$1")"
# scripts/build-loop.sh:1994   (approval)
  r="$(answer_word "$raw" "$1")"  # an answers file's answer names it after " from ": the same answer
# scripts/lib/dev-cycle-read.sh:1470-1471
    case "$res" in keep) n=1 ;; drop) n=2 ;; done) n=3 ;; *) n="" ;; esac
    if [[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]; then x="${rec#"$a: [$n] (from $p:"}"; [[ ! "$x" =~ ^[0123456789]+\)$ ]] || cl=1; fi
```

**Evidence:** `scripts/build-loop.sh:1988-2007`, `scripts/build-loop.sh:3047-3058`, `scripts/lib/dev-cycle-read.sh:1460-1477`

---

## Claim 5: "FP-207 … the board already handles a per-entry skip (`board-collect.sh`'s `UNREADABLE` line)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:19-21`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that board-collect's documented record format carries a per-entry check_answer skip. It does not establish how the board shows a row-20 skip end to end, because board.sh's rendering was not traced.
**Legibility-target:** reviewer

`scripts/lib/board-collect.sh:28-30` reads "an entry's check_answer skip is written right after that entry's record, as / UNREADABLE ID (check_answer: ...)". The board suite, which covers that path, passed in E2 apart from the unrelated flaky test that passed alone in E2b.

**Evidence:** `scripts/lib/board-collect.sh:25-35`, `$S/bats-suites.txt`

---

## Claim 6: "a rule `fileclosed()` after the `--migrated` branch and the image-lag close: base copy with no answer line, exactly one Status OPEN to ANSWERED, exactly one added line `ID: [N] (from ...)` (N 1-3, ending `)`), nothing else"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:28-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the position and shape test of `fileclosed` among key lines. It does not cover body lines: "nothing else" means no other key line, and body lines stay free, as Claim 15 shows.
**Legibility-target:** reviewer

```awk
# scripts/build-loop.sh:2703-2714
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

The END chain at `scripts/build-loop.sh:2740-2747` runs `if (id in mk) {…} else if (cleared(id)) {…} else if (id in fok) {…}`, so the file-close rule comes after the migration and image-lag rules. Orchestrator test 2, which covers two closing lines, a list marker and a `[4]`, passed in E1.

**Evidence:** `scripts/build-loop.sh:2703-2714`, `scripts/build-loop.sh:2735-2751`, `$S/bats-new.txt`

---

## Claim 7: "`ANSWER_AWK` prints the entry's first answer line, when it is an `ID:` line, as a fourth line only when called with `-v wantrec=1` (so `board-collect.sh`'s `opened_of`, which reads everything after the second line, is unchanged)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:34-36` (also `:47-48`, and the bccd0142 Notes line)
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all four in-repo callers of `$ANSWER_AWK`, and that only `check_answer` passes `wantrec`. It does not cover any caller outside the repo or in the image.
**Legibility-target:** reviewer

```awk
# scripts/lib/dev-cycle-read.sh:1207 and :1226
  if (index(line, id ":") == 1) { result = option(substr(line, length(id) + 2)); rec = line; done = 1; next }
  else if (count) { print (!answered ? "open" : done ? result : "unrecognized"); print head; print opened; if (wantrec) print rec }
```

`grep -rn 'ANSWER_AWK"' scripts` lists four callers:
- `scripts/questions.sh:1007`, without `wantrec`
- `scripts/build-loop.sh:3086`, without `wantrec`
- `scripts/lib/board-collect.sh:104`, without `wantrec`
- `scripts/lib/dev-cycle-read.sh:1426`, with `-v wantrec=1`

`opened_of` strips the first two lines and regex-matches the rest as a whole date (`scripts/lib/board-collect.sh:105-107`: `r="${r#*$'\n'*$'\n'}"` then `[[ "$r" =~ ^[0-9]{4}-…$ ]]`), so an always-printed fourth line would have broken it. The board suite passed (E2, E2b).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1184-1227`, `scripts/lib/board-collect.sh:102-108`, `scripts/questions.sh:1007`, `scripts/build-loop.sh:3086`

---

## Claim 8: "Tests: four gate cases and a skill-text case in `test/scripts/build-loop-orchestrator.bats`, t19 in `test/scripts/dev-cycle.bats`."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:41-42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and location of the new @test cases. It does not judge their sufficiency.
**Legibility-target:** reviewer

The diff adds five `@test` blocks to the orchestrator suite (`test/scripts/build-loop-orchestrator.bats:1222-1295`): four `--cycle-diff`/`--land-cycle` cases and one "SKILL.md step 7 closes…" case. It adds one to the dev-cycle suite (`test/scripts/dev-cycle.bats:1061`), whose title starts with t19's legend prefix. E1 ran all six (ok 1-5, ok 7).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1222-1295`, `test/scripts/dev-cycle.bats:1061-1093`, `$S/bats-new.txt`

---

## Claim 9: "`pathform` allows only `[A-Za-z0-9._/-]`, so `check_answer` never reads such a file and a close citing it refuses"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:54-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the allowed character set and the refusal for a name holding `)` and ` from `. It does not cover other path-form rules, such as `.git*` parts.
**Legibility-target:** reviewer

```bash
# scripts/lib/dev-cycle-read.sh:208-212
NAMECHARS='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-'
pathform() {  # $1 path, $2 "glob" to allow * and ?
  local p="$1" rest c set="^[$NAMECHARS]+\$"
  ...
  [[ "$p" =~ $set && "$p" != /* && "$p" != -* ]] || return 1
```

Orchestrator test 3 ("a name holding ")" or " from " is never read, so its close refuses") passed in E1.

**Evidence:** `scripts/lib/dev-cycle-read.sh:208-220`, `test/scripts/build-loop-orchestrator.bats:1269-1276`, `$S/bats-new.txt`

---

## Claim 10: "3. The cycle writing the file it closes from: `--cycle-diff` refuses `docs/human-author/` (truth path), and `file_cleared` reads main, not the side. Tested: a side-only answers file gives both refusals."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:63-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the side-only answers file case through `--cycle-diff`. It does not cover a `--land-cycle` merge in which main gains the file between the two calls, which the doc treats under family 9 timing.
**Legibility-target:** reviewer

The test at `test/scripts/build-loop-orchestrator.bats:1248-1250` expects both `refuse docs/working/questions.md: Q-007 is in --file-answered, but --check-answer reads \"open Q-007\" on the default branch…` and `refuse docs/human-author/answers-side.txt: `. It passed in E1. `check_answer` reads `git cat-file blob "$MAIN_SHA:$f"` (`scripts/lib/dev-cycle-read.sh:1426`).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1247-1250`, `scripts/lib/dev-cycle-read.sh:1426`, `$S/bats-new.txt`

---

## Claim 11: "5. … row 20 makes a deleted line, a prose line, a `[4]` line or a removed file a `skip`; a different option was already row 19's. A reflow stands. Tested (t19). A skip leaves a rubric row closed by that Q-ID open: `rubric-check.sh` closes a row only on keep, drop, done or unrecognized (read at `scripts/lib/rubric-check.sh:333-334`)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:66-69`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five edit cases t19 pins, and the rubric-check closing rule. It does not establish how other `check_answer` consumers (approval-reask-scan, board) treat the new skip, beyond each treating any skip as not answered.
**Legibility-target:** reviewer

```bash
# scripts/lib/rubric-check.sh:332-333
                out="$(check_answer "$x")" || out=""; qdone[$x]=n; out="$(answer_word "$out" "$x")"
                case "$out" in "keep $x"|"drop $x"|"done $x"|"unrecognized $x") qdone[$x]=y ;; esac
```

The cited `:333-334` holds the `case` line and its closing `fi`. Line `:332` holds the call. The citation is close enough to find the rule. t19 (`test/scripts/dev-cycle.bats:1061-1093`) covers:
- reflow kept
- a deleted line, a prose line and a `[4]` skipping under row 20
- another option skipping under row 19
- a removed file skipping

It passed in E1.

**Evidence:** `scripts/lib/rubric-check.sh:320-338`, `test/scripts/dev-cycle.bats:1061-1093`, `$S/bats-new.txt`

---

## Claim 12: "7. The `--answered` short-cut: an ID in both flags refuses (printed before the questions rules run; the verdict stays a refusal whatever they find), and a close citing `docs/human-author/answers-` under `--answered` alone refuses naming `--file-answered`, as does the close with no flag. Tested."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:71-73`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the both-flags refusal, and the `--answered`-alone refusal for a close of exactly the file-close shape. It does not hold for a close citing `docs/human-author/answers-` under `--answered` alone that departs from that shape: a list-marked line, an entry whose base already holds an answer line, or one with another key-line change. Those still land unchecked.
**Legibility-target:** reviewer

The `--answered` refusal fires only when `fileclosed` returns `""` (the exact shape):

```awk
# scripts/build-loop.sh:2739
    if (id in ok) { if (!(id in fok) && fileclosed(id) == "" && index(fl, " (from docs/human-author/answers-")) print id " " nf[id] " unflagged"; continue }
```

Probe E3 showed this:
- P2 closed Q-001 with `- Q-001: [1] (from docs/human-author/answers-12-09-26.txt:2)` (list marker) under `--answered Q-001`: `status=0`, `ok`.
- P3 closed Q-008, whose base already holds `Q-008: [1]`, with `Q-008: [1] (from docs/human-author/answers-12-09-26.txt:5)` under `--answered Q-008`: `status=0`, `ok`.
- P6 gave only `refuse HEAD: --file-answered Q-001 is also in --answered…` with status 2 (both flags).

The mechanism is right for the shape step 7 writes, and `--answered` is an honour-system flag by design (row 94). Precise wording would be: "a close of the file-close shape citing `docs/human-author/answers-` under `--answered` alone refuses".

**Evidence:** `scripts/build-loop.sh:2735-2749`, `scripts/build-loop.sh:2925-2930`, `$S/probe-out.txt` (P2, P3, P6)

---

## Claim 13: "8. A stale earlier answer line in the entry: `fileclosed` returns `held` when the base copy holds any answer-labelled line. Tested (Q-008)."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:74-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--file-answered` path. Under `--answered` or with no flag, a `held` entry takes the old paths (pass unchecked, or `gone`), which this claim does not speak to.
**Legibility-target:** reviewer

`flip` sets `fa = 1` on any base key line of kind `a` (`scripts/build-loop.sh:2693`: `if (substr(x, 1, 1) == "a") fa = 1`). `fileclosed` returns `"held"` first (`:2705`). QKEYS_AWK tags as `a` any `Q-digits:` line and any `**Answer…` label (`:2635`). The Q-008 assertion at `test/scripts/build-loop-orchestrator.bats:1266` passed in E1.

**Evidence:** `scripts/build-loop.sh:2635`, `scripts/build-loop.sh:2688-2706`, `$S/bats-new.txt`

---

## Claim 14: "9. … `--migrated` with `--file-answered` on one ID: `fileclosed` sits in the `else` chain after the `--migrated` branch, so a marked entry is held to `keysig` … and a close fails as `gone`. Tested with `questions.sh migrate`'s real output. … `--answered` with `--file-answered`: the refusal is printed in `cycle_rules` before the questions rules"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:76-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both orders named. It does not establish the inherited timing argument (the "fast-forward property"), which was not re-traced.
**Legibility-target:** reviewer

An `mk` entry whose `keysig` changed matches none of the three `if`s in its block and falls through to `print … " gone"` (`scripts/build-loop.sh:2740-2748`). The both-flags loop sits at `:2926-2930`, before `questions_rules` is called at `:2993`. The migration test (`test/scripts/build-loop-orchestrator.bats:1278-1283`, `cd_is "$(GONE Q-004)" --migrated "$MIG" --file-answered Q-004`) passed in E1.

**Evidence:** `scripts/build-loop.sh:2740-2748`, `scripts/build-loop.sh:2921-2993`, `$S/bats-new.txt`

---

## Claim 15: build-loop.sh header on `--file-answered` ("an ID also in --answered refuses, "refuse HEAD: --file-answered"; a repeat or an unused one is ignored … among its key lines (heading, **Needs:**, answer lines; other lines stay free) … byte for byte (a trailing CR dropped, as every reader drops it) … Each other case refuses: an answer line already on BASE, a line other than check_answer's and an answer it does not read from a file each name that gap; any other shape names the shape required. That close without the flag, or under --answered with its line citing docs/human-author/answers-, refuses naming --file-answered.")

**Location:** `scripts/build-loop.sh:243-261`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every atom listed, for closes of the file-close shape ("That close"). It does not establish that every `--answered` close citing an answers file refuses; non-shape variants pass unchecked, as Claim 12 shows.
**Legibility-target:** maintainer

- Both flags: `scripts/build-loop.sh:2928` prints `refuse HEAD: --file-answered $id is also in --answered…`.
- Repeat or unused ID: `fok` is a set (`:2730`), and an unchanged entry `continue`s (`:2737`). Test 1 passes with `--file-answered Q-002 --file-answered Q-001 --file-answered Q-001` and with an unused `Q-007`. An ID naming a new entry is not "used": P9 got `Q-010 is a new entry filed answered`.
- Free body lines: P5 changed body line `Which?` beside the close and got `ok`.
- Trailing CR: QKEYS_AWK runs `{ sub(/\r$/, "") }` (`:2628`), and ANSWER_AWK does the same (`scripts/lib/dev-cycle-read.sh:1190`). P1 appended `\r` to the closing line and got `ok`. P7 showed the comparison is byte for byte otherwise: a doubled space refused.
- Refusal wording: the gap-naming lines are at `:3113-3115`, and `file_cleared` has its own (`:3054`, `:3057`). Each is asserted verbatim in test 2.

**Evidence:** `scripts/build-loop.sh:243-261`, `:2628`, `:2730-2749`, `:2925-2930`, `:3047-3058`, `:3110-3117`, `$S/probe-out.txt` (P1, P5, P7, P9), `$S/bats-new.txt`

---

## Claim 16: "when the answer came from an owner's answers file and the entry is still open, MERGE_WHY ends " (from PATH:LINE)" (a closed one reads as its recorded line)."

**Location:** `scripts/build-loop.sh:1985-1987`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers when `from` is set. "reads as its recorded line" means `check_answer` returns the entry's own reading (`H ID`, no suffix). It does not mean MERGE_WHY quotes the recorded line text, which it does not.
**Legibility-target:** maintainer

`check_answer` adds ` from SRC` only for an open entry:

```bash
# scripts/lib/dev-cycle-read.sh:1485
  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi
# scripts/build-loop.sh:1996
  [[ "$raw" == "$r" ]] || from=" (from ${raw#"$r from "})"
```

**Evidence:** `scripts/build-loop.sh:1988-2007`, `scripts/lib/dev-cycle-read.sh:1478-1486`

---

## Claim 17: "A third passes only for an ID in fids (--file-answered), after the two above, so an ID also --migrated is held to keysig and fails closed"

**Location:** `scripts/build-loop.sh:2652-2653`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the `mk`, `cleared` and `fok` arms and the `--migrated` plus `--file-answered` outcome. It does not cover an ID in both `ok` and `mk` (the pre-existing `ok` skip), nor the both-flags case, which `cycle_rules` refuses.
**Legibility-target:** maintainer

```awk
# scripts/build-loop.sh:2740-2748
    if (id in mk) {
      if ((id in in3) && keysig(o[id]) != keysig(mv[id])) { print ... " gone"; continue }
      if ((id in in2) && keysig(o[id]) == keysig(nw[id])) continue
      if (!(id in in2) && (id in in3)) continue
    } else if (cleared(id)) { ... }
    else if (id in fok) { ... }
    else if (fileclosed(id) == "") { ... " unflagged"; continue }
    print id " " ((id in nf) ? nf[id] : of[id]) " gone"
```

Test 4 (`GONE Q-004`) passed in E1.

**Evidence:** `scripts/build-loop.sh:2735-2751`, `test/scripts/build-loop-orchestrator.bats:1278-1283`

---

## Claim 18: "The same shape on an ID in neither list, or in ok (--answered) with a line citing docs/human-author/answers-, prints "ID F unflagged": the refusal names --file-answered, never --answered, which would land it unchecked." (with the inline comment "--answered skips every check, so a close citing an answers file is refused there: only --file-answered re-checks it.")

**Location:** `scripts/build-loop.sh:2660-2663`, `scripts/build-loop.sh:2738`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two print sites of `unflagged`. "Neither list" means neither `ok` nor `fids`. An ID in `mk` with this shape prints `gone`, not `unflagged`. The inline comment's "a close citing an answers file" holds only for the exact shape (Claim 12's residue).
**Legibility-target:** maintainer

The print sites are `scripts/build-loop.sh:2739`, with `index(fl, " (from docs/human-author/answers-")` as shown in Claim 12, and `:2747`, `else if (fileclosed(id) == "") { print id " " nf[id] " unflagged"; continue }`. The no-flag arm does not test the path, so any `(from …)` close of the shape prints `unflagged` (P4, `(from the chat)` with no flag). The comment says exactly this. Test 2's `cd_is "$(UF Q-001)" --file-answered Q-002` and `--answered Q-001` passed in E1.

**Evidence:** `scripts/build-loop.sh:2735-2749`, `$S/probe-out.txt` (P4), `$S/bats-new.txt`

---

## Claim 19: refusal text "$i is closed as from an answers file (Status ANSWERED and one line "$i: [N] (from PATH:LINE)"), which lands only with --file-answered $i, never --answered"

**Location:** `scripts/build-loop.sh:3115`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal for both `unflagged` sources. It is accurate whenever the line cites an answers file. For a no-flag close whose parenthetical cites anything else, such as `(from the chat)`, the message is wrong on both counts: the close is not from an answers file, and `--answered` does land it. This does not establish that the skill ever writes such a line; its session form is `Q-NNN: [N]` (`skills/dev-cycle/SKILL.md:1330`).
**Legibility-target:** orchestrator

P4 (E3) staged `Q-001: [1] (from the chat)` with no flag and got `refuse docs/working/questions.md: Q-001 is closed as from an answers file (… ), which lands only with --file-answered Q-001, never --answered`. The suite's own case lands the same line under `--answered`: `close Q-001 "Q-001: [1] (from the chat)"; cd_is ok --answered Q-001` at `test/scripts/build-loop-orchestrator.bats:1255`. Before this branch, that no-flag close got the `gone … not in --answered` refusal, which pointed at the right flag. The exposure is narrow, because the cycle writes session answers as bare `Q-NNN: [N]`. The precise text would condition "never --answered" on the line citing `docs/human-author/answers-`, or the no-flag `unflagged` arm would check `fl` as the `ok` arm does.

**Evidence:** `scripts/build-loop.sh:2747`, `scripts/build-loop.sh:3115`, `test/scripts/build-loop-orchestrator.bats:1254-1255`, `$S/probe-out.txt` (P4)

---

## Claim 20: "flip(id): key lines of id on the base, each Status OPEN made ANSWERED; sets fc (how many were flipped), fa (1 when the base holds an answer line) and fslug (the heading text after " · ")." and the cleared() refactor keeping image-lag behaviour

**Location:** `scripts/build-loop.sh:2685-2702`, `scripts/build-loop.sh:2715-2729`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers flip's outputs and that `cleared` computes the same expected key-line string, flip count and slug as the base's inline loop. It does not cover the global-variable interplay beyond the END loop, where `fc`, `fa`, `fslug` and `fl` are reset on each call before use.
**Legibility-target:** maintainer

```awk
# scripts/build-loop.sh:2715-2718
function cleared(id,   n, i, j, ln, x, e, slug, r, met, p, q) {
  if (!(id in in2)) return 0
  e = flip(id); slug = fslug
  if (fc != 1 || !(slug == "image-lag" || ...)) return 0
```

The base's loop (diff `-` lines in the patch at `scripts/build-loop.sh` hunk `@@ -2649`) built `e`, `c` and `slug` with the same statements. The only change is the `fa` line, which `cleared` does not read. The image-lag tests ("--cycle-diff takes step 0.1's close of an open image-lag…", "…refuses an image-lag close other than step 0.1's…") passed in E2 (ok 49, ok 50).

**Evidence:** `scripts/build-loop.sh:2685-2729`, `$S/bats-suites.txt` lines 50-51

---

## Claim 21: "--answered skips every check of its IDs (QDIFF_AWK's ok): a file-read ID there would land unchecked."

**Location:** `scripts/build-loop.sh:2925`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers QDIFF_AWK's handling of an `ok` ID. It does not cover other rules (the roadmap and record rules) that also read `ANSWERED`.
**Legibility-target:** maintainer

The `ok` arm `continue`s after its single `unflagged` test (`scripts/build-loop.sh:2739`), and the `new` loop skips `ok` IDs (`:2750`: `if (!(id in o) && !(id in ok) && an[id])`).

**Evidence:** `scripts/build-loop.sh:2735-2751`

---

## Claim 22: "file_cleared ID F LINE: a --file-answered close's LINE is the one check_answer ID gives on the default branch's commit: "OPTION ID from SRC" (OPTION keep, drop or done) builds "ID: [N] (from SRC)", N the option's number, compared byte for byte. answer_word splits SRC off, as approval() does, so the suffix has one parser (FP-208)."

**Location:** `scripts/build-loop.sh:3042-3046`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the build and compare, and that LINE arrives intact: it is `read -r`'s last field, so internal spacing is kept and the trailing `)` is required. It does not establish `check_answer`'s own correctness beyond rows 20-22.
**Legibility-target:** maintainer

LINE reaches `file_cleared` as `$m`, the last field of `while read -r i f k c m` (`scripts/build-loop.sh:3111-3113`). The awk prints `print id " " nf[id] " file - " fl` (`:2746`). P7's doubled space survived to the compare and refused. Test 1 (keep and drop) and tests 2-3 (mismatches) passed in E1.

**Evidence:** `scripts/build-loop.sh:2746`, `scripts/build-loop.sh:3047-3058`, `scripts/build-loop.sh:3110-3113`, `$S/probe-out.txt` (P7), `$S/bats-new.txt`

---

## Claim 23: "Four lines (result, heading, Opened, the first "ID:" answer line: wantrec); $(...) drops trailing empty ones, read leaves them empty."

**Location:** `scripts/lib/dev-cycle-read.sh:1436-1437`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parse of 3- and 4-line results, including empty Opened and empty rec. It does not cover any non-entry result (`dup`, `odd`…), which is handled before the parse.
**Legibility-target:** maintainer

```bash
# scripts/lib/dev-cycle-read.sh:1437
    { IFS= read -r hit; IFS= read -r head; IFS= read -r opened; IFS= read -r rec; } <<<"$r" || :
```

A here-string supplies a final newline. A missing trailing line makes `read` fail and leaves its variable empty, and `|| :` absorbs the failure. Every `--check-answer` test in dev-cycle.bats passed in E2: open entries with no rec line, entries with no Opened, and t19 with rec.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1426-1439`, `$S/bats-suites.txt`

---

## Claim 24: Contract row 20 — "H keep, drop or done, its first answer line an ID: line REC (an **Answer...** label line above it hides it) starting "ID: [N] (from docs/human-author/answers-" (N 1-3) and ending ")", and no file line P:L (not passed over) with R option N and REC "ID: [N] (from P:" then digits and ")" | skip ID: its entry in W records "REC", but no line of that answers file … reads that option for ID now (deleted, changed, or the file gone) | t19"

**Location:** `scripts/lib/dev-cycle-read.sh:1359`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each condition in the row against the code. It does not cover an entry with no Opened date: no window then applies, and every file line is compared, which is consistent with "not passed over".
**Legibility-target:** maintainer

- **Label hides:** ANSWER_AWK sets `done = 1` on an `**Answer…` label line without setting `rec` (`:1209-1218`), so a later `ID:` line is not REC.
- **Prefix and tail:** the condition is `"$rec" == "$a: ["[123]"] (from docs/human-author/answers-"*")"` (`:1481`).
- **Per-line match, after the passed-over `continue`:** see `:1462-1471`, quoted in Claim 4.
- **Message:** `:1482` reads `echo "skip $a: its entry in $where records \"$rec\", but no line of that answers file on the default branch reads that option for $a now (deleted, changed, or the file gone)"`.

t19 passed in E1.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1199-1227`, `scripts/lib/dev-cycle-read.sh:1460-1485`, `$S/bats-new.txt`

---

## Claim 25: "rows 16-18 are checked line by line …; rows 19 and 20 after the last line", rows renumbered 21-22, legend "t19 dev-cycle.bats --check-answer holds a closing line from an answers file to that file"

**Location:** `scripts/lib/dev-cycle-read.sh:1340-1341`, `:1360-1361`, `:1387`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row order and the legend's resolution to exactly one @test. It does not establish that every other row's test list is still complete, beyond what the contract-table test checks.
**Legibility-target:** maintainer

The row-19 check (`:1479`) and the row-20 check (`:1481`) both follow the `for row` loop. Row 21 (`echo "$fr $a from $src"`) and row 22 come after them (`:1485`). The contract-table test, "check_answer's contract table names only tests that exist: each row's labels have a legend line, each legend prefix starts exactly one @test title", passed in E1 (ok 8).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1338-1388`, `scripts/lib/dev-cycle-read.sh:1478-1485`, `$S/bats-new.txt`

---

## Claim 26: "Row 20 keeps the owner's later edit … loud: without it, a line deleted or changed to prose or [4] would read silently as the recorded answer (row 22). It keys on the cited path and the ID, never the line number, so a reflow of the file stands. So an answers file a closed entry cites stays on main: deleting it turns that entry's reading into this skip for good (archived entries included)."

**Location:** `scripts/lib/dev-cycle-read.sh:1399-1404`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reflow, the deletion, and the "without it" counterfactual: row 22 prints `H ID` when every file line agrees, and a prose `R1` against a recorded H is excluded from row 19. "For good" holds while the file stays deleted; re-adding it would restore the match. This does not cover the archive case by test, only by reading: `check_answer` reads both files.
**Legibility-target:** maintainer

The per-line match uses `$p` and the option, never `$l`: `"$rec" == "$a: [$n] (from $p:"*` with the tail `^[0123456789]+\)$` (`:1471`). t19 covers the reflow (lines moved, `Q-1: keep` now line 6, and the entry still reads `keep Q-1`) and the file removed with another answers file present (skip). `check_answer` loops over `docs/working/questions.md docs/working/questions-archive.md` (`:1418`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1418`, `:1470-1483`, `test/scripts/dev-cycle.bats:1069-1092`, `$S/bats-new.txt`

---

## Claim 27: SKILL.md step 7 — "When OPTION is `keep`, `drop` or `done` and the ID goes on an `Applied:` line below, close the entry in WT: … `Q-NNN: [N] (from PATH:LINE)` … step 9 lands it with `--file-answered`, which rebuilds that line from main and refuses any other. … so does every file answer while `grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` exits non-zero (an image older than this rule, whose usage line would stop step 9)." (and commit 16b9326b: "an image older than this rule prints a usage line and stops step 9")

**Location:** `skills/dev-cycle/SKILL.md:1005-1011`; commit `16b9326b`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the following: the close text matches the line `file_cleared` builds; the image path is the one d6 runs (`skills/dev-cycle/SKILL.md:61`); an older build-loop.sh prints a usage line on `--file-answered`; the grep tells the two apart. It does not establish that the image's `dev-cycle.sh` (row 20) ships in the same release as its `build-loop.sh`.
**Legibility-target:** orchestrator

E5 ran base 08a8cd08's `build-loop.sh --cycle-diff --file-answered Q-001`. It printed `--cycle-diff takes only --answered Q-NNN and --migrated ID, one ID each (usage: …)` and exited 1. `grep -c -- --file-answered` counts 0 in the base copy and 19 at HEAD. d6 runs the image copy: `( cd WT && bash /opt/claude-workflows/scripts/d6.sh SCRIPT ARG... )` (`skills/dev-cycle/SKILL.md:61`). The built line is `r="$1: [$n] (from ${raw#"$r from "})"` (`scripts/build-loop.sh:3056`), which equals `Q-NNN: [N] (from PATH:LINE)` with PATH:LINE as `--check-answer` prints it.

**Evidence:** `skills/dev-cycle/SKILL.md:58-63`, `skills/dev-cycle/SKILL.md:1005-1011`, `scripts/build-loop.sh:3047-3058`, `$S/oldimg-out.txt`

---

## Claim 28: SKILL.md step 7 new skip clause — "and so does an entry closed from a file (below) whose cited file no longer has a line for it reading that option (so an answers file a closed entry cites is never deleted)"

**Location:** `skills/dev-cycle/SKILL.md:1013-1015`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the clause's behaviour, which matches row 20 (Claims 24, 26). It does not cover the "(below)" pointer: the close is described above this sentence, at `:1005-1009`, and nothing below in step 7 describes it.
**Legibility-target:** orchestrator

The behaviour matches `scripts/lib/dev-cycle-read.sh:1480-1483`, quoted in Claim 24. The pointer "(below)" sits in the sentence that follows the close instruction ("When OPTION is `keep`… close the entry in WT", `skills/dev-cycle/SKILL.md:1005-1006`), so the precise pointer is "(above)". Step 9 below does archive and land the entry (`:1310`, `:1320`); that may be what was meant.

**Evidence:** `skills/dev-cycle/SKILL.md:1003-1018`, `scripts/lib/dev-cycle-read.sh:1480-1483`

---

## Claim 29: SKILL.md step 9 items 1, 3, 4 and the final-message clause — "first `questions.sh archive` through d6 from WT when step 7 closed a file answer"; "`--file-answered Q-NNN` for each entry step 7 closed from an answers file (never `--answered`, which skips the re-check; both refuses, `refuse HEAD: --file-answered`, which like `refuse HEAD: --migrated` is fixed in the call, never by merging main)"; "(but for … a `--file-answered` close whose line equals the one main's `--check-answer` gives)"; "`--land-cycle --main M`, with the same `--answered`, `--file-answered` and `--migrated`"; final message "each entry step 7 closed from an answers file whose file line has text after the option, or lines under it … (an owner note), with PATH:LINE and the note quoted"

**Location:** `skills/dev-cycle/SKILL.md:1310`, `:1320-1322`, `:1337-1338`, `:1358`, `:1432`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the following against the gate: archive-then-gate passes with the real `questions.sh archive`; the both-flags refusal text and its `refuse HEAD:` routing; `--land-cycle` with the same flags. The final-message clause is checked only for presence (the skill-text test); no code computes the owner note.
**Legibility-target:** orchestrator

- **Archive:** E4 ran a real `questions.sh archive` after a file close (`→ archived Q-001`). The entry moved whole into the archive with its closing line, and `--cycle-diff --file-answered Q-001` printed `ok` (status 0). The archive run's own exit 1 was the fixture's missing index marker, not a gate effect.
- **Both flags:** the message prefix `refuse HEAD: --file-answered` is at `scripts/build-loop.sh:2928`. `refuse HEAD: --migrated` lines exist at `:2884-2891`.
- **Land:** test 1's `bl --land-cycle --main "$M" --file-answered Q-001 --file-answered Q-002` lands (E1).
- **Skill text:** test 5 pins every quoted skill fragment (E1).

**Evidence:** `scripts/build-loop.sh:2884-2891`, `scripts/build-loop.sh:2926-2930`, `test/scripts/build-loop-orchestrator.bats:1222-1237`, `:1285-1295`, `$S/probe2-out.txt`, `$S/bats-new.txt`

---

## Claim 30: Commit messages bccd0142 and fbc0b3a1 — "the gate rebuilds the closing line from check_answer on main and compares it byte for byte. check_answer row 20 keeps a later edit of the cited file line loud. Decision-log row 94 amends D8 and row 82." / "A close citing an answers file with no flag, or under --answered alone, now refuses naming --file-answered (api-consistency 1). The both-flags refusal starts "refuse HEAD: --file-answered" (routed like --migrated)."

**Location:** commit `bccd0142`, commit `fbc0b3a1`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each sentence. The bccd0142 sentences are verified (Claims 1, 2, 22, 24). The fbc0b3a1 sentence "a close citing an answers file … under --answered alone, now refuses" holds only for the exact file-close shape (Claim 12). This does not cover the commits' `Confidence:` judgments.
**Legibility-target:** owner

`git log 08a8cd08..HEAD` shows the quoted bodies. The `--answered`-alone refusal requires `fileclosed(id) == ""` (`scripts/build-loop.sh:2739`), and E3 P2/P3 landed answers-file-citing closes under `--answered` alone. The no-flag half is accurate for any close of the shape. The "routed like --migrated" half matches `refuse HEAD:` (`:2928`).

**Evidence:** `scripts/build-loop.sh:2739`, `scripts/build-loop.sh:2928`, `$S/probe-out.txt` (P2, P3)

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-09-answers-file-close-line.md:71-73`), with the same residue in **Claim 30** (commit fbc0b3a1): "a close citing `docs/human-author/answers-` under `--answered` alone refuses" holds only for the exact file-close shape. A list-marked line, or an entry whose base already holds an answer line, still lands unchecked under `--answered` (probe P2, P3). Reword as "a close of the file-close shape …".
- **Claim 19** (`scripts/build-loop.sh:3115`): the `unflagged` refusal says "closed as from an answers file … never --answered" also for a no-flag close whose parenthetical is not an answers file (`(from the chat)`), which `--answered` lands (test `:1255`). The skill never writes that form, so the exposure is narrow. Either the no-flag arm should test `fl` for `docs/human-author/answers-` as the `ok` arm does, or the message should be conditioned.
- **Claim 28** (`skills/dev-cycle/SKILL.md:1014`): "an entry closed from a file (below)" points below, but the close is described above, at `:1005-1009`.

### Unverifiable
(none)

---

## Goal-Alignment Note

The branch's goal is for a close from an owner's answers file to land only through `--file-answered`, rebuilt from `check_answer` on main, and to stay loud if the cited file line later changes.

The code does this for the shape step 7 writes. Executed tests and probes confirmed the following:
- byte-exact compare, with a trailing CR tolerated
- archive-then-land with the real `questions.sh archive`
- the `--migrated` order fails closed
- the both-flags refusal
- row 20's reflow, delete, prose, `[4]` and file-gone cases
- unchanged image-lag closes and board/questions callers

The residue is all at the `--answered` edge. `--answered` stays an honour flag that skips every check, and the new guard against misusing it catches only the exact file-close shape. The docs and commit message state the guard more broadly than it reaches (Claims 12, 30), and the no-flag refusal can name the wrong flag for a non-file `(from …)` line (Claim 19). Neither lets a step-7-shaped close land unchecked, and neither changes what `--file-answered` admits. One unrelated board test (test 222) failed once under concurrent load and passed alone. No hallucination pattern was confirmed, so nothing is appended to the log.
