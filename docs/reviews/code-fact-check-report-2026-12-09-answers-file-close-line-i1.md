# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-09-answers-file-close-line`, branch `feat/answers-file-close-line`)
**Scope:** branch diff `git diff 08a8cd088a87ca52b1fcd43552789f27f51bea31..HEAD` (7 files: `docs/decisions/log.md`, `docs/working/research-2026-12-09-answers-file-close-line.md`, `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md`, two test files) plus the commit message of bccd0142
Commit: bccd0142
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-09
**Total claims checked:** 30
**Summary:** 26 verified, 3 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 11 entries). Closest suspect: "`build-loop.sh --check-answer` claimed ... but the option is `scripts/dev-cycle.sh`'s". This branch does not repeat it: the build-loop header and refusals say "--check-answer ID run on the default branch's commit" and never name `build-loop.sh --check-answer`.

`Legibility-target` (requested by the caller; the SKILL.md read for this run does not define the field) names who acts on the text: **code reader** (comments in scripts), **skill-following agent** (SKILL.md), **owner** (decision log and commit), **reviewer** (research doc).

Execution logs (scratch, outside the repo): `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-answers-file-close-line/review-1/fc/` contains `orch.log` (exit 0, 6/6 ok), `dc.log` (exit 0, 8/8 ok), `orch-image.log` (exit 0, 15/15 ok) and `probe-rec.log` (exit 0), with start timestamps in `t1.ts` (2026-12-10T02:36:40Z) and `t2.ts` (2026-12-10T02:38:21Z).

---

## Claim 1: "the gate lands that close only with `--file-answered Q-NNN`, after rebuilding the line from `check_answer` on main's commit ... an ID in both flags refuses, because `--answered` skips every check"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** This covers the gate's QDIFF_AWK → `file_cleared` path and the refusal when an ID is in both flags. It does not establish that the dev cycle passes the flag (that is what the skill text says to do; see Claim 27).

Without the flag, a close falls to `gone`. With it, `questions_rules` routes `file` lines to `file_cleared`, which calls `check_answer "$1"` (`scripts/build-loop.sh:3031-3041`). In --cycle-diff and --land-cycle, `check_answer` reads `$MAIN_SHA` (`scripts/lib/dev-cycle-read.sh:1424`: `git cat-file blob "$MAIN_SHA:$f"`). The refusal for an ID in both flags is in `cycle_rules`:

```bash
# scripts/build-loop.sh:2909-2914
  # --answered skips every check of its IDs (QDIFF_AWK's ok): a file-read ID there would land unchecked.
  for id in $(printf '%s\n' "${FILE_ANSWERED[@]}" | LC_ALL=C sort -u); do
    for k in "${ANSWERED[@]}"; do
      [[ "$k" != "$id" ]] || { echo "refuse HEAD: $id is in both --answered and --file-answered; ..."; bad=1; break; }
```

Executed: `cd /workspace/.worktrees/wt-2026-12-09-answers-file-close-line && timeout 900 bats -f 'answers-file-close-line|answer label regex' test/scripts/build-loop-orchestrator.bats`, exit 0, 2026-12-10T02:36:40Z. Test 1 asserts `cd_is "$(GONE Q-001)"` without the flag and `ok` with it, then a `landed` --land-cycle. Test 2 asserts the `refuse HEAD` line for `--answered Q-001 --file-answered Q-001`.

**Evidence:** `scripts/build-loop.sh:2909-2914`, `scripts/build-loop.sh:3031-3041`, `scripts/build-loop.sh:3097-3101`, `scripts/lib/dev-cycle-read.sh:1424`, scratch `fc/orch.log`

---

## Claim 2: "`check_answer` gains row 20: a recorded closing line stands only while a line of the cited answers file still reads its option, so the owner's later edit or deletion is a `skip`, not silence"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** This covers a recorded line that is the entry's first answer line, and the cases of a deleted line, a prose line, a [4] line, another option, or the file removed. It does not cover a recorded closing line that sits below an earlier `**Answer:**` line, which row 20 does not see (Claim 22b).

```bash
# scripts/lib/dev-cycle-read.sh:1478-1481
  # A closing line the dev cycle wrote from an answers file (--file-answered) stands only while a line there still reads its option.
  if [[ "$hit" =~ ^(keep|drop|done)$ && "$rec" == "$a: ["[123]"] (from docs/human-author/answers-"*")" && -z "$cl" ]]; then
    echo "skip $a: its entry in $where records \"$rec\", but no line of that answers file ... (deleted, changed, or the file gone)"; return
```

Test t19 passed (`dc.log`, test 2). It checks: Q-1's line deleted gives a skip, Q-2 made prose gives a skip, Q-4 set to [4] gives a skip, the file removed while another file holds `Q-1: [1]` gives a skip, and Q-3's session line `(from the chat)` gives `keep`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1466-1467`, `scripts/lib/dev-cycle-read.sh:1478-1481`, `test/scripts/dev-cycle.bats:1061-1093`, scratch `fc/dc.log`

---

## Claim 3: "Behemoth Arsenal feedback F-005 and F-006 (16 and 10 entries left OPEN) and four entries here (Q-422, Q-424, Q-430, Q-431) open for 13 iterations until hand commit d6cfb215"

**Location:** `docs/decisions/log.md:117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner
**Scope:** This covers agreement with the design research doc and with commit d6cfb215's message. It does not recount the 16, 10 and 13 from the other repo's feedback file or from the cycle records.

The design doc states the same figures: `docs/working/research-2026-12-09-answers-file-marks-answered.md:103` "**4 entries in 1 batch, each open for 13 iterations**" and `:106` "entries (F-005) and 10 (F-006)". Commit d6cfb215's subject is "docs(questions): record answers-12-7-26 for Q-422, Q-424, Q-430, Q-431", and its body says "never wrote the answer lines or set the entries ANSWERED, so they sat OPEN".

**Evidence:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:103-124`, `git log -1 d6cfb215`

---

## Claim 4: "FP-208 ...: the gate's `file_cleared` splits the source off with `answer_word`, as `approval()` does, and compares strings. The new `check_answer` row compares an exact prefix `Q-NNN: [N] (from P:` and a digits-and-`)` tail; it never parses the suffix."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:14-17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** This covers the two new code sites. It does not establish that no other caller parses the suffix.

`file_cleared`: `r="$(answer_word "$raw" "$1")"` … `r="$1: [$n] (from ${raw#"$r from "})"` (`scripts/build-loop.sh:3034-3040`). `approval()` uses the same pair: `r="$(answer_word "$raw" "$1")"` and `from=" (from ${raw#"$r from "})"` (`scripts/build-loop.sh:1985-1987`). The row-20 match is `[[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]; then x="${rec#"$a: [$n] (from $p:"}"; [[ ! "$x" =~ ^[0123456789]+\)$ ]] || cl=1` (`scripts/lib/dev-cycle-read.sh:1467`).

**Evidence:** `scripts/build-loop.sh:1978-1998`, `scripts/build-loop.sh:3026-3041`, `scripts/lib/dev-cycle-read.sh:1406-1408`, `scripts/lib/dev-cycle-read.sh:1466-1467`

---

## Claim 5: "the board already handles a per-entry skip (`board-collect.sh`'s `UNREADABLE` line)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:18-20`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** This covers board-collect's documented record grammar. The collector's per-entry skip path was not traced end to end in this run.

`scripts/lib/board-collect.sh:28-30`: "an entry's check_answer skip is written right after that entry's record, as / UNREADABLE ID (check_answer: ...)".

**Evidence:** `scripts/lib/board-collect.sh:24-31`

---

## Claim 6: "FP-197 and FP-200 (owner's answers file dropped or overwritten): nothing here writes the answers files."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:21`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** This covers the gloss of FP-197. The FP-200 gloss ("overwritten") is accurate, and so is "nothing here writes the answers files".

FP-197 is not about a dropped file. It is the answers-file parser dropping a typed answer line: `docs/failure-patterns.md:339` "symptom:answers-file-parser-passed-over-any-line-whose-last-column-was-slug-shaped-so-a-typed-answer-with-no-colon-was-dropped-with-nothing-printed". FP-200 (`:342`) is the overwritten file. The gloss therefore files FP-197 under "writes", when the risk FP-197 names is a parse. The relevant fact would be that row 20 reuses `answers_index`'s existing `ANS_ROWS` and adds no new answers-file line parser (`scripts/lib/dev-cycle-read.sh:1455-1467`). The impact is low, because the code adds no parser either.

**Evidence:** `docs/failure-patterns.md:339`, `docs/failure-patterns.md:342`, `scripts/lib/dev-cycle-read.sh:1455-1467`

---

## Claim 7: "`ANSWER_AWK` prints the first `ID:` answer line as a fourth line only when called with `-v wantrec=1` (so `board-collect.sh`'s `opened_of`, which reads everything after the second line, is unchanged)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:31-34`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** This covers the opt-in and the three other callers. The "first `ID:` answer line" wording is graded in Claim 22b.

`else if (count) { print (...); print head; print opened; if (wantrec) print rec }` (`scripts/lib/dev-cycle-read.sh:1226`). Only `check_answer` passes `-v wantrec=1` (`:1424`). The other callers pass no `wantrec`: `scripts/lib/board-collect.sh:104` (`opened_of`, which takes `r="${r#*$'\n'*$'\n'}"`), `scripts/questions.sh:1007` (takes the first line only) and `scripts/build-loop.sh:3070` (id `Q-`, a whole-file verdict). The probe printed three lines without `wantrec` and four with it, for the same file.

Executed: `timeout 30 bash probe-rec.txt "$FC"` (cwd: the fc scratch dir), exit 0, 2026-12-10T02:38:12Z.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1226`, `scripts/lib/dev-cycle-read.sh:1424`, `scripts/lib/board-collect.sh:102-108`, `scripts/questions.sh:1007-1008`, `scripts/build-loop.sh:3070`, scratch `fc/probe-rec.log`

---

## Claim 8: "`pathform` allows only `[A-Za-z0-9._/-]`, so `check_answer` never reads such a file and a close citing it refuses"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:50-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** This covers the character set and the refusal of the test's `answers-a) from b.txt`. It does not cover pathform's further part rules (`.`, `..`, `.git*`).

`NAMECHARS='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-'` (`scripts/lib/dev-cycle-read.sh:208`). `set="^[$NAMECHARS]+\$"` (`:210`). Orchestrator test 3 passed and asserts "... `$A` is not an allowed path form".

**Evidence:** `scripts/lib/dev-cycle-read.sh:208-217`, `test/scripts/build-loop-orchestrator.bats:558-565`, scratch `fc/orch.log`

---

## Claim 9: "`rubric-check.sh` closes a row only on keep, drop, done or unrecognized (read at `scripts/lib/rubric-check.sh:333-334`)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:63-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** This covers the row-closing case at the cited lines. It does not establish other rubric-check paths.

```bash
# scripts/lib/rubric-check.sh:333-334
                out="$(check_answer "$x")" || out=""; qdone[$x]=n; out="$(answer_word "$out" "$x")"
                case "$out" in "keep $x"|"drop $x"|"done $x"|"unrecognized $x") qdone[$x]=y ;; esac
```

A skip leaves `qdone=n`, so `cl` stays `open` (`:336-338`).

**Evidence:** `scripts/lib/rubric-check.sh:325-339`

---

## Claim 10: "an ID in both flags refuses before any entry is judged" / "the refusal runs in `cycle_rules` before `QDIFF_AWK`, whose `ok` skip would otherwise pass the ID unchecked"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:67`, `:74-75`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** This covers the order inside `cycle_rules` and the effect of the `ok` skip. It does not cover the rest of the run after the refusal.

`mig_rules "$base" "$side" || bad=1` runs first (`scripts/build-loop.sh:2908`). The both-flags loop sets `bad=1; break` and does not return (`:2910-2914`), so every later rule, `questions_rules` included, still runs. "Before `QDIFF_AWK`" is exact. "Before any entry is judged" is not: the refusal comes before the questions rules, but entries are judged after it, and the migration rules run before it. The precise version: "the refusal is printed in `cycle_rules` before the questions rules run, and the verdict stays a refusal whatever they find". `if ((id in ok) || o[id] == nw[id]) continue` (`:2724`) confirms the unchecked pass that the refusal prevents.

**Evidence:** `scripts/build-loop.sh:2905-2914`, `scripts/build-loop.sh:2722-2735`

---

## Claim 11: "`--migrated` with `--file-answered` on one ID: `fileclosed` sits in the `else` chain after the `--migrated` branch, so a marked entry is held to `keysig` ... and a close fails as `gone`. Tested with `questions.sh migrate`'s real output."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:71-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** This covers an ID in both `mk` and `fok`. It does not establish the behaviour of other `--migrated` registries.

```awk
# scripts/build-loop.sh:2725-2733
    if (id in mk) {
      if ((id in in3) && keysig(o[id]) != keysig(mv[id])) { print ... " gone"; continue }
      if ((id in in2) && keysig(o[id]) == keysig(nw[id])) continue
      if (!(id in in2) && (id in in3)) continue
    } else if (cleared(id)) { ... }
    else if (id in fok) { ... }
    print id " " ((id in nf) ? nf[id] : of[id]) " gone"
```

Orchestrator test 4 runs `bash "$QS" migrate` and asserts `GONE Q-004`. It passed.

**Evidence:** `scripts/build-loop.sh:2722-2735`, `test/scripts/build-loop-orchestrator.bats:567-572`, scratch `fc/orch.log`

---

## Claim 12: "`fileclosed` returns `held` when the base copy holds any answer-labelled line. Tested (Q-008)."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:68-69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** This covers answer lines that QKEYS_AWK records, meaning any `Q-NNN:` line or an `**Answer` label outside fences. A fenced line is not one.

In `flip`, `if (substr(x, 1, 1) == "a") fa = 1` (`scripts/build-loop.sh:2678`), and `fileclosed` starts `e = flip(id); if (fa) return "held"` (`:2691-2692`). Orchestrator test 2's last assertion (Q-008) passed.

**Evidence:** `scripts/build-loop.sh:2672-2701`, `scripts/build-loop.sh:2633`, `test/scripts/build-loop-orchestrator.bats:554-555`

---

## Claim 13: "Tests: four gate cases and a skill-text case in `test/scripts/build-loop-orchestrator.bats`, t19 in `test/scripts/dev-cycle.bats`."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:37-38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** This covers the count and placement. Test sufficiency is not assessed.

The diff adds five `@test` blocks to the orchestrator file (four `--cycle-diff`/`--land-cycle` cases and one "SKILL.md step 7 ..." case) and one in dev-cycle.bats titled "--check-answer holds a closing line from an answers file to that file". All passed (`orch.log` tests 1-5, `dc.log` test 2).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:513-585`, `test/scripts/dev-cycle.bats:1061-1093`, scratch `fc/orch.log`, `fc/dc.log`

---

## Claim 14: "An unused or repeated `--file-answered` ID is ignored, as `--answered`'s is"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** This covers repeats (the awk `fok` set and `sort -u`) and an ID whose entry is unchanged. It does not cover an ID naming a new entry, which still meets the `new` rule.

The `BEGIN` block in QDIFF_AWK builds the set `fok[x[i]] = 1` (`scripts/build-loop.sh:2716`). An unchanged entry hits `o[id] == nw[id]` → `continue` (`:2724`). Test 1 passes `--file-answered Q-001` twice and passes `Q-007`, which is unused, and gets `ok`.

**Evidence:** `scripts/build-loop.sh:2716`, `scripts/build-loop.sh:2724`, `test/scripts/build-loop-orchestrator.bats:515-518`

---

## Claim 15: "The closing line may sit anywhere in the entry (the rule compares key lines, as the image-lag close does)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:46-47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** This covers any position among the entry's key lines outside a fence. A fenced closing line is not a key line, so `met` stays 0 and the close refuses.

`fileclosed` removes the matching line wherever it falls and compares the rest in order: `{ met++; fl = substr(x, 2); continue }` … `r = r "\n" x` … `return (met == 1 && r == e) ? "" : "shape"` (`scripts/build-loop.sh:2694-2700`).

**Evidence:** `scripts/build-loop.sh:2690-2701`, `scripts/build-loop.sh:2631`

---

## Claim 16a: "with --file-answered ID ... an ID also in --answered refuses, "refuse HEAD"): an open entry whose BASE copy holds no answer line may change exactly by its Status OPEN to ANSWERED and one line "ID: [N] (from PATH:LINE)" added, N 1, 2 or 3, which must equal, byte for byte, the line built from --check-answer ID run on the default branch's commit"

**Location:** `scripts/build-loop.sh:243-252`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** This covers key lines (heading, **Needs:**, answer lines). Body lines are free for every entry, as the header already says ("Other entry lines are free", `:229-230`). It does not establish byte-exactness of a trailing CR: QKEYS_AWK and ANSWER_AWK both strip `\r$` before the comparison, so a CRLF closing line compares equal.

`flip` counts and flips `**Status:** OPEN` fields (`:2682`). `fileclosed` requires `fc == 1` and an entry present on the side (`:2693`), plus exactly one line matching `index(x, "a" id ": [") == 1 && substr(x, q + 5, 1) ~ /^[123]$/ && substr(x, q + 6, 8) == "] (from " && x ~ /\)$/` (`:2697`). `file_cleared` compares `[[ "$3" == "$r" ]]` (`:3040`). The line reaches it through `read -r i f k c m` (`:3098`). Leading and trailing blanks are impossible there, because the line must start with the ID and end with `)`. Trailing CR stripping: `{ sub(/\r$/, "") }` (`:2626`). Tests 1-3 passed, covering the option, line number, path, padding, list-marker and trailing-space cases.

**Evidence:** `scripts/build-loop.sh:2626-2636`, `scripts/build-loop.sh:2672-2701`, `scripts/build-loop.sh:3031-3041`, `scripts/build-loop.sh:3097-3101`, scratch `fc/orch.log`

---

## Claim 16b: "each other case refuses naming its gap"

**Location:** `scripts/build-loop.sh:253`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** code reader
**Scope:** This covers the four refusal messages. It does not establish that each shape failure is told apart from the others.

Three refusals name a specific gap: `held` (`:3100`), check_answer not reading keep/drop/done from a file (`:3037`), and a line mismatch that prints both lines (`:3040`). Every other shape failure shares one message: an extra key-line change, the Status flip without the line, the line without the flip, two closing lines, a list marker, a trailing blank, a [4], an entry already ANSWERED, or the entry deleted. That message is `"... but its entry changes other than by its one Status OPEN to ANSWERED and one added line \"$i: [N] (from PATH:LINE)\" (N 1, 2 or 3)"` (`:3101`). It names the required shape, not which part failed. The precise version: "each other case refuses; a shape failure names the shape required".

**Evidence:** `scripts/build-loop.sh:3036-3041`, `scripts/build-loop.sh:3097-3104`, `test/scripts/build-loop-orchestrator.bats:545-553`

---

## Claim 17: "A third passes only for an ID in fids (--file-answered), after the two above, so an ID also --migrated is held to keysig and fails closed"

**Location:** `scripts/build-loop.sh:2642-2643`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** This covers the `if (id in mk) … else if (cleared) … else if (id in fok)` order. An ID that is both an image-lag close and `--file-answered` gets `cleared` first, which the comment does not need to state.

See the quote in Claim 11 (`scripts/build-loop.sh:2725-2733`): an ID in `mk` never reaches the `fok` branch, and it falls to `gone` unless `keysig` is unchanged. A close always changes `keysig`. Orchestrator test 4 passed.

**Evidence:** `scripts/build-loop.sh:2722-2735`, scratch `fc/orch.log`

---

## Claim 18: "Printed "ID F file - LINE": questions_rules then rebuilds LINE from check_answer ... A flagged entry that fails the shape prints "ID F filebad held" ... or "ID F filebad shape"."

**Location:** `scripts/build-loop.sh:2646-2650`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** code reader
**Scope:** This covers the output format and its parse. It does not cover the `fl` global's value when `met != 1`, which is never printed in that case.

`else if (id in fok) { w = fileclosed(id); if (w == "") print id " " nf[id] " file - " fl; else print id " " (...) " filebad " w; continue }` (`:2734`). It is parsed by `while read -r i f k c m` and `file_cleared "$i" "$f" "$m"` (`:3098-3100`). `m` takes the rest of the line, inner spaces included.

**Evidence:** `scripts/build-loop.sh:2734`, `scripts/build-loop.sh:3097-3101`

---

## Claim 19: "flip(id): key lines of id on the base, each Status OPEN made ANSWERED; sets fc ..., fa ... and fslug" (the `cleared()` refactor onto `flip()`)

**Location:** `scripts/build-loop.sh:2672-2689`, `:2702-2715`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** This covers whether image-lag closes behave as before (fc count, slug parse, the `in2` guard first). It does not establish anything new about image-lag.

The old `cleared` computed `e`, `c` and `slug` in the loop that `flip` now holds, unchanged apart from the names (`c`→`fc`, `slug`→`fslug`) and the added `fa`, which `cleared` never reads. `cleared` keeps `if (!(id in in2)) return 0` first, then `e = flip(id); slug = fslug; if (fc != 1 || !(slug == "image-lag" || ...)) return 0` (`:2703-2705`). Executed: `timeout 900 bats -f 'image' test/scripts/build-loop-orchestrator.bats`, exit 0, 2026-12-10T02:38:21Z, 15/15 ok, including tests 14-15 (the image-lag close and its refusals).

**Evidence:** `scripts/build-loop.sh:2672-2715`, scratch `fc/orch-image.log`

---

## Claim 20: "--answered skips every check of its IDs (QDIFF_AWK's ok): a file-read ID there would land unchecked."

**Location:** `scripts/build-loop.sh:2909`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** code reader
**Scope:** This covers QDIFF_AWK's `ok` skip. Other cycle rules that `--answered` might affect were not traced.

`if ((id in ok) || o[id] == nw[id]) continue` (`:2724`) and `for (id in nw) if (!(id in o) && !(id in ok) && an[id]) ...` (`:2737`).

**Evidence:** `scripts/build-loop.sh:2716`, `scripts/build-loop.sh:2724`, `scripts/build-loop.sh:2737`

---

## Claim 21: "file_cleared ID F LINE: ... "OPTION ID from SRC" (OPTION keep, drop or done) builds "ID: [N] (from SRC)", N the option's number, compared byte for byte. answer_word splits SRC off, as approval() does, so the suffix has one parser (FP-208)."

**Location:** `scripts/build-loop.sh:3026-3030`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** This covers file_cleared and approval(). It does not establish that every other suffix consumer uses answer_word: rubric-check does (`scripts/lib/rubric-check.sh:333`), and board-answer was not re-read.

`case "$r" in "keep $1") n=1 ;; "drop $1") n=2 ;; "done $1") n=3 ;; *) n="" ;; esac`. `if [[ -z "$n" || "$raw" == "$r" ]]` refuses a non-file answer. `r="$1: [$n] (from ${raw#"$r from "})"` (`:3035-3039`). `approval()` uses the identical `answer_word` / `${raw#"$r from "}` pair (`:1985-1987`). `answer_word` strips `${1%% from *}` only after `keep|drop|done|unrecognized ID from ` (`scripts/lib/dev-cycle-read.sh:1407`). Test 2's [4] case (`unrecognized Q-009 from ...`) and its side-only `open Q-007` case passed.

**Evidence:** `scripts/build-loop.sh:1978-1998`, `scripts/build-loop.sh:3031-3041`, `scripts/lib/dev-cycle-read.sh:1406-1408`, scratch `fc/orch.log`

---

## Claim 22a: "rows 16-18 are checked line by line ...; rows 19 and 20 after the last line" plus the renumbered rows 21 and 22 and legend t19

**Location:** `scripts/lib/dev-cycle-read.sh:1340-1342`, `:1362-1364`, `:1387`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** This covers the evaluation order and the table-to-test mapping. The row 20 condition text is graded in 22b.

Row 19's check (`:1477`) and row 20's (`:1479-1481`) both come after the `for row in "${ANS_ROWS[@]}"` loop closes (`:1476`), in that order. Rows 21 and 22 are the final `echo` (`:1483`). The contract-table test ("check_answer's contract table names only tests that exist ...") passed (`dc.log` test 6), which shows that t19's prefix starts exactly one `@test` title.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1455-1484`, scratch `fc/dc.log`

---

## Claim 22b: "20 | H keep, drop or done, its first ID: line REC starting "ID: [N] (from docs/human-author/answers-" ..." (also research doc: "prints the first `ID:` answer line")

**Location:** `scripts/lib/dev-cycle-read.sh:1362`, `:1434`; `docs/working/research-2026-12-09-answers-file-close-line.md:31`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** This covers which line becomes REC. It does not cover how often the case arises: the gate's `held` rule keeps a dev-cycle close as the first answer line when it lands, so the gap opens only through a later edit that adds an `**Answer:**` line above the closing line.

REC is the entry's first answer line, and only when that line is an `ID:` line. It is not the first `ID:` line. In ANSWER_AWK the `!done` block sets `rec` only on the `ID:` branch, and an `**Answer...**` label line sets `done = 1` first:

```awk
# scripts/lib/dev-cycle-read.sh:1217-1219 (excerpt ends :1219; the !done block continues to :1222 — read)
!done {
  line = $0; sub(/^- /, "", line)
  if (index(line, id ":") == 1) { result = option(substr(line, length(id) + 2)); rec = line; done = 1; next }
```

The probe (`probe-rec.log`, q1.md) used an entry with `**Answer:** [2]` above `Q-1: [1] (from docs/human-author/answers-a.txt:1)`. It printed an empty fourth line, so row 20 cannot fire for that entry. Precise version: "its first answer line REC, when that is an ID: line starting ...".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1217-1226`, scratch `fc/probe-rec.log`

---

## Claim 23: "Row 20 keeps the owner's later edit ... loud: without it, a line deleted or changed to prose or [4] would read silently as the recorded answer (row 22). It keys on the cited path and the ID, never the line number, so a reflow of the file stands."

**Location:** `scripts/lib/dev-cycle-read.sh:1399-1402`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** This covers a deletion, prose, [4] and a reflow (moved lines, the option respelled). It also keys on the option (N), which the sentence leaves out but row 20's text states.

Without row 20, a deleted line leaves `src` empty, and prose or a [4] gives `fr=unrecognized`. Row 19 exempts `unrecognized` (`:1477`), so both reach `echo "$hit $a"` (row 22). The match ignores `$l`: `"$a: [$n] (from $p:"*` with any digits tail (`:1467`). t19's reflow step (lines moved, `Q-1: keep` for [1]) returns keep, drop, keep and done, and it passed.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1466-1467`, `scripts/lib/dev-cycle-read.sh:1477-1484`, `test/scripts/dev-cycle.bats:1072-1078`, scratch `fc/dc.log`

---

## Claim 24: "Four lines (result, heading, Opened, the first "ID:" answer line: wantrec); $(...) drops trailing empty ones, read leaves them empty."

**Location:** `scripts/lib/dev-cycle-read.sh:1434-1435`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** This covers an empty Opened with a non-empty fourth line, and trailing empty lines. "First ID: answer line" carries 22b's qualifier.

`{ IFS= read -r hit; IFS= read -r head; IFS= read -r opened; IFS= read -r rec; } <<<"$r" || :` (`:1435`). Probe q2.md, which has no Opened:, gave `opened=""` and `rec="Q-1: [1] (from docs/human-author/answers-a.txt:1)"`. A two-line input with the variables pre-set gave `opened=""` and `rec=""`, because bash clears the variables at EOF. Each questions file's iteration re-reads all four (`:1435`), and a second hit refuses first (`:1433`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1422-1437`, scratch `fc/probe-rec.log`

---

## Claim 25: "Row 20's match: the recorded closing line cites this line's path and option (an exact prefix, then digits and ")")."

**Location:** `scripts/lib/dev-cycle-read.sh:1466`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** code reader
**Scope:** This covers file lines that were not passed over. A line in a file added and last changed before Opened: is skipped first (`:1462`), as row 20's "(not passed over)" says.

`if [[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]; then x="${rec#"$a: [$n] (from $p:"}"; [[ ! "$x" =~ ^[0123456789]+\)$ ]] || cl=1; fi` (`:1467`). The quoted parts are literal in the `==` pattern, and `$n` comes from the file line's reading.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1458-1467`

---

## Claim 26: "When OPTION is `keep`, `drop` or `done` ..., close the entry in WT: its `Status` OPEN to ANSWERED and, under its `**Needs:**` line, `Q-NNN: [N] (from PATH:LINE)` ..., nothing else; step 9 lands it with `--file-answered`, which rebuilds that line from main and refuses any other. An `unrecognized` answer (prose or a [4]) and a `skip` stay open."

**Location:** `skills/dev-cycle/SKILL.md:1005-1009`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** skill-following agent
**Scope:** This covers whether the gate accepts exactly what the skill writes. The gate is looser than the skill in two ways: it accepts the line anywhere among the key lines, and it accepts body-line edits. "Nothing else" is therefore the skill's stricter rule, not something the gate enforces.

The line under **Needs:** is the first answer line, because the base holds none (`held`). That makes it what `check_answer` reads and what REC holds. The gate refuses `unrecognized ... from` and `skip` (`scripts/build-loop.sh:3036-3037`). The skill-text test (orchestrator test 5) pins these sentences, and it passed.

**Evidence:** `scripts/build-loop.sh:2690-2701`, `scripts/build-loop.sh:3031-3041`, `test/scripts/build-loop-orchestrator.bats:574-585`, scratch `fc/orch.log`

---

## Claim 27: "first `questions.sh archive` through d6 from WT when step 7 closed a file answer" / "`--file-answered Q-NNN` for each entry step 7 closed from an answers file (never `--answered`, which skips the re-check; both refuses)" / "with the same `--answered`, `--file-answered` and `--migrated`" / "but for ... a `--file-answered` close whose line equals the one main's `--check-answer` gives"

**Location:** `skills/dev-cycle/SKILL.md:1306`, `:1316-1317`, `:1332-1333`, `:1353`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** skill-following agent
**Scope:** This covers the gate behaviour these sentences describe against the branch's `build-loop.sh`. It does not establish that the d6 image copy (D6, which runs the image's scripts) already accepts `--file-answered`. An image older than this branch would print the usage line (exit 1).

`cmd_archive` moves only ANSWERED entries, appending each whole to the archive before removing it from the live file (`scripts/questions.sh:591-611`). The gate treats a move between the questions files as no change, because F is excluded from the comparison (`scripts/build-loop.sh:2620-2623`). Test 1 shows an archive move after the close returning `ok` (it simulates the move with sed rather than running `questions.sh archive`), and --land-cycle with both IDs returning `landed`. Both flags on one ID refuse (Claim 1). `--land-cycle` parses `--file-answered` (`scripts/build-loop.sh:904`).

**Evidence:** `scripts/questions.sh:591-611`, `scripts/build-loop.sh:901-908`, `scripts/build-loop.sh:2909-2914`, `test/scripts/build-loop-orchestrator.bats:513-528`, scratch `fc/orch.log`

---

## Claim 28: Commit bccd0142 body: "Step 7 closes an entry it acted on from OPTION Q-NNN from PATH:LINE; the gate rebuilds the closing line from check_answer on main and compares it byte for byte. check_answer row 20 keeps a later edit of the cited file line loud. Decision-log row 94 amends D8 and row 82." / "Notes: ANSWER_AWK prints the recorded line only with wantrec, leaving board-collect untouched."

**Location:** `git log -1 bccd0142` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** This covers the summary's agreement with the code checked in Claims 1, 2, 7, 16a and 21, and with row 94's text. "Byte for byte" carries Claim 16a's trailing-CR residue.

Row 94 reads "this amends plan D8 (`docs/working/plan-build-loop-handoff.md`) and row 82" (`docs/decisions/log.md:117`). The other summary points are quoted under the claims cited above (paraphrased — no quote available because the commit summary restates findings already quoted with file:line in Claims 1, 2, 7 and 21).

**Evidence:** `docs/decisions/log.md:117`, `scripts/build-loop.sh:3031-3041`, `scripts/lib/dev-cycle-read.sh:1226`, `scripts/lib/dev-cycle-read.sh:1478-1481`

---

## Claims Requiring Attention

### Incorrect
- **Claim 6** (`docs/working/research-2026-12-09-answers-file-close-line.md:21`): FP-197 is the answers-file parser dropping a typed answer line, not "answers file dropped". Re-gloss it, and note that row 20 adds no new answers-file parser. Low impact.

### Mostly Accurate
- **Claim 10** (`docs/working/research-2026-12-09-answers-file-close-line.md:67`): the both-flags refusal runs after `mig_rules` and does not stop later rules. Say "before the questions rules" rather than "before any entry is judged".
- **Claim 16b** (`scripts/build-loop.sh:253`): every shape failure shares one message that names the required shape, not the specific gap.
- **Claim 22b** (`scripts/lib/dev-cycle-read.sh:1362`, `:1434`; research `:31`): REC is the entry's first answer line when that line is an `ID:` line, not "its first ID: line". A closing line below a later-added `**Answer:**` line is invisible to row 20.

## Goal-Alignment Note

The branch's goal is to let the dev cycle close an entry it acted on from a committed answers file, with the gate re-deriving the closing line from main, and to keep a later owner edit of that file loud. The code does this. The gate accepts only a single key-line change, rebuilt from `check_answer` on main's commit, and it fails closed for `--migrated`, for an ID in both flags, for a base entry that already holds an answer line, and for every shape mismatch. Row 20 turns a deleted, prose or [4] file line, or a removed file, into a skip. Every new and adjacent test passed (6 + 8 + 15).

Three points for the review rubric, none blocking the stated goal:
1. Row 20 does not see a closing line once an `**Answer:**` line sits above it (Claim 22b). An owner who writes that edit gets no skip from row 20. The answer is read from the new label line instead, so this is not a silent fallback to the recorded option.
2. "Byte for byte" ignores a trailing CR (Claim 16a). This is harmless, because both readers strip it.
3. The skill routes `--file-answered` through d6, which runs the image's scripts. Until the image carries this `build-loop.sh`, that call exits 1 with a usage line. Step 0.1's image-lag process covers this, but nothing in the new text names it (Claim 27 scope).

No hallucination-pattern entry is warranted: the one Incorrect is a mis-gloss of an existing failure pattern, not a fabricated symbol.
