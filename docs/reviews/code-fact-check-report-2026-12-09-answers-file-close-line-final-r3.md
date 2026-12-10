Commit: fbc0b3a1

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-answers-file-close-line (branch feat/answers-file-close-line)
**Scope:** full branch, `git diff 08a8cd088a87ca52b1fcd43552789f27f51bea31..HEAD -- . ':!docs/reviews'` (7 files) plus `git log 08a8cd08..HEAD`; final confirming pass, replicate 3 of 3
**Checked:** 2026-12-09 (executions 2026-12-10T02:52Z-02:56Z UTC)
**Total claims checked:** 32
**Summary:** 26 verified, 6 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Execution logs (scratch, not committed; LOGS below means
`/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-answers-file-close-line/review-2/code-fact-check-report-2026-12-09-answers-file-close-line-final-r3`):

- E1: `timeout 900 bats -f 'answers-file-close-line' test/scripts/build-loop-orchestrator.bats test/scripts/dev-cycle.bats`, cwd the worktree, exit 0, 2026-12-10T02:52:22Z, 6/6 ok. Output: LOGS/bats-new.txt
- E2: `timeout 580 bats -j 4 test/scripts/build-loop-orchestrator.bats test/scripts/dev-cycle.bats`, cwd the worktree, exit 0, 2026-12-10T02:52:35Z, 182/182 ok. Output: LOGS/bats-full.txt
- E3: `timeout 500 bats -j 4 test/scripts/board.bats test/scripts/questions-counts.bats`, cwd the worktree, exit 0, 2026-12-10T02:53:49Z, 90/90 ok. Output: LOGS/bats-board.txt
- E4: probes P1-P4 (a copy of build-loop-orchestrator.bats with four appended `PROBE` tests, run against the worktree's scripts by symlink), `timeout 300 bats -f PROBE test/scripts/probe.bats`, cwd LOGS/root, exit 0, 2026-12-10T02:54:49Z. Output: LOGS/probe.txt
- E5: probe P5 (same harness), `timeout 200 bats -f PROBE5 test/scripts/probe.bats`, cwd LOGS/root, exit 0, 2026-12-10T02:55:57Z. Output: LOGS/probe5.txt
- E6: `grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh; echo $?`, exit 1 (the image copy lacks the flag), 2026-12-10T02:55:44Z, output quoted inline in Claim 27 (one line, `exit 1`).

Probe results (E4/E5): P1 `--answered Q-001` alone with the close line written `- Q-001: [1] (from docs/human-author/answers-12-09-26.txt:2)` → `status=0 output=ok`. P2 `--answered Q-001` alone with the exact close plus a Needs route change → `status=0 output=ok`. P3 no flag, close line `Q-001: [1] (from the chat)` → refused with the `unflagged` message ("is closed as from an answers file ... never --answered"). P4 `--file-answered Q-001` with that chat line → refused by `file_cleared` (line mismatch). P5 two flagged closes, the second carrying the wrong option → the second is refused (the `while read` loop's stdin is not consumed by `check_answer`).

`Legibility-target` (requested by the caller; the code-fact-check SKILL.md does not define the field, so the convention of this branch's i1 report is reused) names who acts on the text: **code reader** (script comments and messages), **skill-following agent** (SKILL.md), **owner** (decision log, commit messages), **reviewer** (research doc).

Hallucination log (`docs/reviews/hallucination-patterns.md`, 11 entries) compared: the nearest pattern is "`build-loop.sh --check-answer` claimed ... but the option is `scripts/dev-cycle.sh`'s". No claim in scope matches it: the build-loop.sh header and refusals say "--check-answer ID run on the default branch's commit" and the gate calls the lib's `check_answer` function; none attributes the option to build-loop.sh. No other pattern matched.

---

## Claim 1: "step 7 closes the entry it acted on (Status ANSWERED plus `Q-NNN: [N] (from PATH:LINE)`), and the gate lands that close only with `--file-answered Q-NNN`, after rebuilding the line from `check_answer` on main's commit"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the gate's accept path (`fileclosed` shape then `file_cleared` rebuild) and the refusal of the same close with no flag, on `--cycle-diff` and `--land-cycle`; does not establish that a running dev cycle performs step 7 (the image copy currently lacks the flag, Claim 27).

`file_cleared` runs `check_answer "$1" > "$GATE_TMP/cy.fa"` and compares `[[ "$3" == "$r" ]]` with `r="$1: [$n] (from ${raw#"$r from "})"` (`scripts/build-loop.sh:3050-3057`). E1 test 1 lands `--land-cycle --main "$M" --file-answered Q-001 --file-answered Q-002` and refuses the same merge without the flags with the `unflagged` line (`test/scripts/build-loop-orchestrator.bats:571-574`).

**Evidence:** `scripts/build-loop.sh:3047-3058`, `scripts/build-loop.sh:2746`, `test/scripts/build-loop-orchestrator.bats:563-578`, LOGS/bats-new.txt

---

## Claim 2: "D8's 'an answer is read from main's commit' now also covers writing it: the cycle writes no answer line but the two the gate re-checks itself (row 82's image-lag close and this one)"

**Location:** `docs/decisions/log.md:117`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate-checked answer lines the cycle writes on its own authority; does not cover the in-session answers the cycle also writes under `--answered`, which the sentence's literal reading excludes.

D8 itself already lets the orchestrator commit an answer the user gives in session: "you tell the orchestrator in its session, and it commits that answer" (`docs/working/plan-build-loop-handoff.md:93`), and step 9 passes "`--answered Q-NNN` for each answer the user gave this session that this iteration wrote" (`skills/dev-cycle/SKILL.md:1320`). So the cycle writes a third kind of answer line, unchecked by the gate. Precise version: "the cycle writes no answer line on its own authority but the two the gate re-checks itself (besides the in-session answers D8 already allows under `--answered`)".

**Evidence:** `docs/working/plan-build-loop-handoff.md:91-96`, `skills/dev-cycle/SKILL.md:1318-1322`, `scripts/build-loop.sh:2739`

---

## Claim 3: "an ID in both flags refuses, because `--answered` skips every check" and "`check_answer` gains row 20: a recorded closing line stands only while a line of the cited answers file still reads its option, so the owner's later edit or deletion is a `skip`"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the both-flags refusal and row 20's skip on a deleted line, prose line, `[4]` line and removed file; does not establish behaviour for a closing line hand-written with a list marker (row 20 still applies, since ANSWER_AWK strips `- `; pinned for Q-2 in t19).

`[[ "$k" != "$id" ]] || { echo "refuse HEAD: --file-answered $id is also in --answered, which skips every check; ..."` (`scripts/build-loop.sh:2928`); `if (id in ok) { ...; continue }` skips every other rule (`scripts/build-loop.sh:2739`). Row 20's skip: `scripts/lib/dev-cycle-read.sh:1480-1482`. E1/E2 pass the both-flags case (`build-loop-orchestrator.bats:594`) and t19 (`dev-cycle.bats:650-682`).

**Evidence:** `scripts/build-loop.sh:2925-2930`, `scripts/build-loop.sh:2739`, `scripts/lib/dev-cycle-read.sh:1479-1482`, LOGS/bats-new.txt

---

## Claim 4: "Failure-pattern grep: FP-197, FP-200, FP-207, FP-208" with the command `grep -inE 'answers-file|answers file|cycle-diff|check-answer|check_answer|file-answered|QDIFF' docs/failure-patterns.md`

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:10-13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the grep's hit set on this branch's `docs/failure-patterns.md`; does not establish that no relevant pattern is missed by the grep's terms.

Running the command (cwd the worktree, exit 0, 2026-12-10T02:55Z) printed exactly four lines, `339:- **FP-197**`, `342:- **FP-200**`, `349:- **FP-207**`, `350:- **FP-208**` (output short enough to quote whole here; the four line prefixes are its full content).

**Evidence:** `docs/failure-patterns.md:339`, `docs/failure-patterns.md:342`, `docs/failure-patterns.md:349`, `docs/failure-patterns.md:350`

---

## Claim 5: FP-208, FP-207, FP-197/FP-200 notes: "`file_cleared` splits the source off with `answer_word`, as `approval()` does"; row 20 "never parses the suffix"; "the board already handles a per-entry skip (`board-collect.sh`'s `UNREADABLE` line)"; "row 20 reuses `answers_index`'s rows and adds no answers-file parser"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:30-39`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parser reuse and the board's per-entry skip line; does not establish how often the board meets a row-20 skip ("rarely" is a forecast).

`r="$(answer_word "$raw" "$1")"` in `file_cleared` (`scripts/build-loop.sh:3051`) and `approval()` (`scripts/build-loop.sh:1994`). Row 20's match is a prefix test, `[[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]` then `^[0123456789]+\)$` (`scripts/lib/dev-cycle-read.sh:1470`), over `ANS_ROWS` from `answers_index` (`:1466`). Board: "an entry's check_answer skip is written right after that entry's record, as UNREADABLE ID (check_answer: ...)" (`scripts/lib/board-collect.sh:28-30`).

**Evidence:** `scripts/build-loop.sh:3051`, `scripts/build-loop.sh:1994`, `scripts/lib/dev-cycle-read.sh:1466-1470`, `scripts/lib/board-collect.sh:26-30`

---

## Claim 6: "`ANSWER_AWK` prints the entry's first answer line, when it is an `ID:` line, as a fourth line only when called with `-v wantrec=1` (so `board-collect.sh`'s `opened_of`, which reads everything after the second line, is unchanged)"; design choice "always printing it, would have broken `board-collect.sh`'s `opened_of`"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:50-53`, `:62-63`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers every in-repo `ANSWER_AWK` caller under `scripts/` (build-loop.sh:3086, board-collect.sh:104, questions.sh:1007, check_answer); does not cover copies outside this repo.

`if (wantrec) print rec` (`scripts/lib/dev-cycle-read.sh:1226`); only `check_answer` passes `-v wantrec=1` (`:1426`). `opened_of` does `r="${r#*$'\n'*$'\n'}"` then `[[ "$r" =~ ^[0123456789]{4}-...$ ]]` (`scripts/lib/board-collect.sh:106-107`), so a fourth line would fail its date match. `questions.sh` keeps only the first line (`r="${r%%$'\n'*}"`, `scripts/questions.sh:1008`); build-loop.sh's whole-file call uses `id=Q-` (`scripts/build-loop.sh:3086`). E3 (board, questions-counts) passes 90/90.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1223-1227`, `scripts/lib/board-collect.sh:102-108`, `scripts/questions.sh:1007-1008`, `scripts/build-loop.sh:3086`, LOGS/bats-board.txt

---

## Claim 7: "`pathform` allows only `[A-Za-z0-9._/-]`, so `check_answer` never reads such a file and a close citing it refuses. The test pins that refusal instead, and a line padded past its PATH:LINE."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:69-71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers names holding `)` or spaces; does not establish behaviour for other characters inside the allowed set (e.g. a name holding `:`, which pathform refuses too).

`NAMECHARS='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-'` (`scripts/lib/dev-cycle-read.sh:208`), `set="^[$NAMECHARS]+\$"` (`:210`). E1 test 3 expects "...$A is not an allowed path form" and the padded-line refusal (`build-loop-orchestrator.bats:610-617`), ok.

**Evidence:** `scripts/lib/dev-cycle-read.sh:208-213`, `test/scripts/build-loop-orchestrator.bats:610-617`, LOGS/bats-new.txt

---

## Claim 8: pre-mortem family 7: "a close citing `docs/human-author/answers-` under `--answered` alone refuses naming `--file-answered`, as does the close with no flag. Tested."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:86-88`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the exact close shape (one Status flip, one unindented `ID: [N] (from ...)` line, nothing else); does not hold for a close of any other shape citing an answers file under `--answered` alone, which still lands unchecked.

The refusal under `--answered` requires `fileclosed(id) == ""` (`scripts/build-loop.sh:2739`), i.e. the exact shape. Probe P1 (`- Q-001: [1] (from docs/human-author/answers-12-09-26.txt:2)` under `--answered Q-001`) and P2 (exact close plus a Needs change) both printed `status=0 output=ok`. Since the family is a bypass family, the precise version is "a close of the step-7 shape citing ... refuses; a variant of it under `--answered` still passes, as any `--answered` change does". The test cited covers only the exact shape (`build-loop-orchestrator.bats:593`).

**Evidence:** `scripts/build-loop.sh:2703-2714`, `scripts/build-loop.sh:2739`, `test/scripts/build-loop-orchestrator.bats:592-596`, LOGS/probe.txt

---

## Claim 9: "Tested" claims for families 3, 5, 8, 9 (side-only answers file gives both refusals; t19; Q-008; `questions.sh migrate`'s real output; both-flags) and "four gate cases and a skill-text case in `build-loop-orchestrator.bats`, t19 in `dev-cycle.bats`"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:55-57`, `:77-96`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers that each named case exists and passes; does not establish the cases cover every variant of each family (see Claim 8).

Side-only file: `build-loop-orchestrator.bats:589-591` asserts both the `open Q-007` refusal and `refuse docs/human-author/answers-side.txt: `. Q-008: `:607`. Migrate: `bash "$QS" migrate` then `cd_is "$(GONE Q-004)" --migrated "$MIG" --file-answered Q-004` (`:620-623`). Both-flags: `:594`. t19: `dev-cycle.bats:650`. E1 lists 5 orchestrator tests (4 gate, 1 SKILL text) plus t19, all ok.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:563-637`, `test/scripts/dev-cycle.bats:650-682`, LOGS/bats-new.txt

---

## Claim 10: "`rubric-check.sh` closes a row only on keep, drop, done or unrecognized (read at `scripts/lib/rubric-check.sh:333-334`)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:83-84`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines' classification; does not establish rubric behaviour for other callers.

`out="$(check_answer "$x")" || out=""; qdone[$x]=n; out="$(answer_word "$out" "$x")"` and `case "$out" in "keep $x"|"drop $x"|"done $x"|"unrecognized $x") qdone[$x]=y ;; esac` (`scripts/lib/rubric-check.sh:333-334`); a skip leaves `qdone` `n`, so `cl` stays `open` (`:325`, `:336`).

**Evidence:** `scripts/lib/rubric-check.sh:325-337`

---

## Claim 11: "`--land-cycle` refuses unless `--main` equals `MAIN_SHA`; `check_answer` reads `MAIN_SHA`, so every rule reads one commit"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:97-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers land_cycle's compare and check_answer's blob reads; does not establish the race window between that compare and the land (stated as inherited).

`[[ "$LAND_MAIN" == "$MAIN_SHA" ]] || { echo "refuse HEAD: the default branch is at $MAIN_SHA, not --main's $LAND_MAIN; ..."` (`scripts/build-loop.sh:3133`); `git cat-file blob "$MAIN_SHA:$f"` (`scripts/lib/dev-cycle-read.sh:1426`).

**Evidence:** `scripts/build-loop.sh:3133`, `scripts/lib/dev-cycle-read.sh:1426`

---

## Claim 12: build-loop.sh header: "--file-answered ID (repeatable; ... an ID also in --answered refuses, "refuse HEAD: --file-answered"; a repeat or an unused one is ignored): an open entry whose BASE copy holds no answer line may change, among its key lines (heading, **Needs:**, answer lines; other lines stay free), only by its Status OPEN to ANSWERED and one line "ID: [N] (from PATH:LINE)" added, N 1, 2 or 3, which must equal ... the line built from --check-answer ID ... Each other case refuses: an answer line already on BASE, a line other than check_answer's and an answer it does not read from a file each name that gap; any other shape names the shape required."

**Location:** `scripts/build-loop.sh:243-261`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers flag parsing, repeat/unused handling, the key-line shape, the four refusal messages and the accept path; the unflagged clause is Claim 13 and the CR clause Claim 14.

Parsing: `elif [[ "$1" == --file-answered && $# -ge 2 && "$2" =~ ^Q-[0123456789]+$ ]]; then FILE_ANSWERED+=("$2")` (`:913`). Key lines are what QKEYS_AWK emits: `h` heading, `n` `**Needs:**`, `a` answer lines (`:2630-2635`). Shape: `if (fa) return "held"; if (fc != 1 || !(id in in2)) return "shape"` and one `a` line matching `ID: [` + `[123]` + `] (from ` ending `)` with the rest equal to the flipped base (`:2703-2714`). Messages: held (`:3113`), shape (`:3114`), line mismatch and not-from-a-file (`:3054`, `:3057`). Unused: an unchanged entry hits `if (o[id] == nw[id]) continue` (`:2737`). E1 tests 1-3 exercise repeat (`--file-answered Q-001` twice), unused (Q-007), each message; P5 shows a second flagged ID is still checked.

**Evidence:** `scripts/build-loop.sh:910-918`, `scripts/build-loop.sh:2626-2636`, `scripts/build-loop.sh:2703-2751`, `scripts/build-loop.sh:3047-3058`, `scripts/build-loop.sh:3107-3118`, LOGS/bats-new.txt, LOGS/probe5.txt

---

## Claim 13: "That close without the flag, or under --answered with its line citing docs/human-author/answers-, refuses naming --file-answered."

**Location:** `scripts/build-loop.sh:260-261`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the step-7 close shape on an ID not matched by a `--migrated` ERE; does not hold for a `--migrated` ID (refused, but as `gone`) and does not reach variant shapes under `--answered` (they land, Claim 8).

The no-flag branch is reached only after `if (id in mk) {...} else if (cleared(id))`: `else if (fileclosed(id) == "") { print id " " nf[id] " unflagged"; continue }` (`scripts/build-loop.sh:2740-2747`). An ID a `--migrated` ERE marked, without `--file-answered`, takes the mk branch, fails `keysig(o[id]) == keysig(nw[id])` (the close changes Status and adds an `a` line, both in `keysig`, `:2673-2683`) and falls to `print ... " gone"` (`:2748`), a refusal that does not name `--file-answered`. Precise version: "...refuses (naming --file-answered unless a --migrated ERE marks the entry, when it refuses as gone)". The safety property (it refuses) holds in every case.

**Evidence:** `scripts/build-loop.sh:2673-2683`, `scripts/build-loop.sh:2735-2751`, LOGS/probe.txt

---

## Claim 14: "byte for byte (a trailing CR dropped, as every reader drops it)"

**Location:** `scripts/build-loop.sh:253-255`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate's reader of the closing line (QKEYS_AWK) and check_answer's entry reader (ANSWER_AWK); does not establish that a CRLF questions file passes the whole-file checks at all (FENCE_AWK's stray-CR rule, t15, may refuse it first).

`{ sub(/\r$/, "") }` in QKEYS_AWK (`scripts/build-loop.sh:2628`) and in ANSWER_AWK (`scripts/lib/dev-cycle-read.sh:1190`); the compared string is `fl = substr(x, 2)` of that stripped line (`scripts/build-loop.sh:2710`), passed whole as the last `read` field (`:3109`, `:3111`).

**Evidence:** `scripts/build-loop.sh:2628`, `scripts/build-loop.sh:2710`, `scripts/build-loop.sh:3109-3111`, `scripts/lib/dev-cycle-read.sh:1190`

---

## Claim 15: approval(): "when the answer came from an owner's answers file and the entry is still open, MERGE_WHY ends " (from PATH:LINE)" (a closed one reads as its recorded line)"

**Location:** `scripts/build-loop.sh:1985-1987`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the suffix's presence by entry state; does not establish the wording of each MERGE_WHY branch beyond the suffix.

`from` is set only when `"$raw" != "$r"` (`scripts/build-loop.sh:1996`), i.e. when check_answer printed a ` from ` suffix, which it does only `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi` (`scripts/lib/dev-cycle-read.sh:1484`); a closed entry prints `$hit $a`, the recorded reading.

**Evidence:** `scripts/build-loop.sh:1988-2007`, `scripts/lib/dev-cycle-read.sh:1484`

---

## Claim 16: QDIFF_AWK comment: "A third passes only for an ID in fids (--file-answered), after the two above, so an ID also --migrated is held to keysig and fails closed"

**Location:** `scripts/build-loop.sh:2652-2653`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the mk-before-fok order and the fail-closed result for a migrated ID; does not mention that the `ok` (`--answered`) branch precedes all three (an ID in ok and fids is refused instead by cycle_rules, Claim 20).

`if (id in mk) { ... if ((id in in2) && keysig(o[id]) == keysig(nw[id])) continue ... } else if (cleared(id)) {...} else if (id in fok) {...}` then `print ... " gone"` (`scripts/build-loop.sh:2740-2748`). E1 test 4 (`cd_is "$(GONE Q-004)" --migrated "$MIG" --file-answered Q-004`) ok.

**Evidence:** `scripts/build-loop.sh:2736-2749`, `test/scripts/build-loop-orchestrator.bats:619-624`, LOGS/bats-new.txt

---

## Claim 17: QDIFF_AWK comment: "The same shape on an ID in neither list, or in ok (--answered) with a line citing docs/human-author/answers-, prints "ID F unflagged": the refusal names --file-answered, never --answered, which would land it unchecked."

**Location:** `scripts/build-loop.sh:2660-2663`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the two print sites of `unflagged`; does not cover a `--migrated` ID (prints `gone`), an image-lag ID that `cleared` takes first, or the no-flag case's source test.

`if (id in ok) { if (!(id in fok) && fileclosed(id) == "" && index(fl, " (from docs/human-author/answers-")) print ...` (`:2739`) and `else if (fileclosed(id) == "") { print id " " nf[id] " unflagged"; continue }` (`:2747`). Two qualifiers the comment omits: "in neither list" also needs the ID not to be mk-marked (Claim 13), and "in ok" needs it not also in fok. And "the same shape" in the no-flag case means any `ID: [N] (from ...)` source, not only an answers file: probe P3 (`Q-001: [1] (from the chat)`, no flag) printed the `unflagged` refusal.

**Evidence:** `scripts/build-loop.sh:2735-2751`, LOGS/probe.txt

---

## Claim 18: flip(): "key lines of id on the base, each Status OPEN made ANSWERED; sets fc (how many were flipped), fa (1 when the base holds an answer line) and fslug (the heading text after " · ")"

**Location:** `scripts/build-loop.sh:2685-2687`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers flip's outputs; "answer line" means any `a` key line (any ID or `**Answer...**` label, per QKEYS_AWK), not only this ID's.

`n = split(o[id], ln, "\n"); e = ""; fc = 0; fa = 0; fslug = ""`, `if (substr(x, 1, 1) == "a") fa = 1`, `if (trim(fld[j]) == "**Status:** OPEN") { fc++; sub(/OPEN/, "ANSWERED", fld[j]) }`, `return e` (`scripts/build-loop.sh:2688-2702`).

**Evidence:** `scripts/build-loop.sh:2688-2702`, `scripts/build-loop.sh:2635`

---

## Claim 19: `cleared()` refactor onto `flip()` leaves the image-lag close unchanged

**Location:** `scripts/build-loop.sh:2715-2729`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers cleared's result and its `cc`/`cm` outputs; does not cover globals flip now also sets (`fa`), which cleared does not read.

The removed loop at 08a8cd08 (`git show 08a8cd08:scripts/build-loop.sh`, `function cleared` at its :2652) computed `e`, `c` and `slug` by the same statements now in flip, with `c`→`fc`, `slug`→`fslug`; the new body is `e = flip(id); slug = fslug` then the unchanged test `if (fc != 1 || !(slug == "image-lag" || ...)) return 0` and the unchanged met loop (`scripts/build-loop.sh:2716-2728`). E2 tests 49 and 50 (step 0.1's image-lag close accepted; other closes refused) ok.

**Evidence:** `scripts/build-loop.sh:2715-2729`, LOGS/bats-full.txt

---

## Claim 20: END comment: "--answered skips every check, so a close citing an answers file is refused there: only --file-answered re-checks it" and cycle_rules: "--answered skips every check of its IDs (QDIFF_AWK's ok): a file-read ID there would land unchecked"

**Location:** `scripts/build-loop.sh:2738`, `scripts/build-loop.sh:2925`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the exact close shape and the both-flags refusal; variant shapes under `--answered` still pass (Claim 8).

`for id in $(printf '%s\n' "${FILE_ANSWERED[@]}" | LC_ALL=C sort -u); do for k in "${ANSWERED[@]}"; do [[ "$k" != "$id" ]] || { echo "refuse HEAD: --file-answered $id is also in --answered, ..."; bad=1; break; }` runs before `questions_rules` (`scripts/build-loop.sh:2926-2930`, `:2993`). E1 test 2 lines 593-594 ok.

**Evidence:** `scripts/build-loop.sh:2921-2993`, `scripts/build-loop.sh:2739`, LOGS/bats-new.txt

---

## Claim 21: file_cleared: "a --file-answered close's LINE is the one check_answer ID gives on the default branch's commit ... compared byte for byte. answer_word splits SRC off, as approval() does, so the suffix has one parser (FP-208)"; "In this shell, to a file, as approval() calls it."

**Location:** `scripts/build-loop.sh:3042-3049`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the rebuild, comparison, and in-shell call; does not establish anything about check_answer's own rows beyond what tests reach.

`check_answer "$1" > "$GATE_TMP/cy.fa"; raw="$(< "$GATE_TMP/cy.fa")"`; `case "$r" in "keep $1") n=1 ;; "drop $1") n=2 ;; "done $1") n=3 ;;`; `r="$1: [$n] (from ${raw#"$r from "})"`; `[[ "$3" == "$r" ]]` (`scripts/build-loop.sh:3050-3057`). It runs inside `while read -r i f k c m; do ... done < <(LC_ALL=C sort "$t.w")` (`:3109-3118`), in the current shell; P5 shows the second record still read after a first `file_cleared`.

**Evidence:** `scripts/build-loop.sh:3047-3058`, `scripts/build-loop.sh:3109-3118`, LOGS/bats-new.txt, LOGS/probe5.txt

---

## Claim 22: the `unflagged` refusal: "$i is closed as from an answers file (Status ANSWERED and one line "$i: [N] (from PATH:LINE)"), which lands only with --file-answered $i, never --answered"

**Location:** `scripts/build-loop.sh:3115`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Accurate for a close citing `docs/human-author/answers-`; for a no-flag close citing any other source the message misnames it.

With no flag, `unflagged` fires for any `ID: [N] (from ...)` line (Claim 17). Probe P3 (`Q-001: [1] (from the chat)`, no flag) got this message, yet the same close lands under `--answered Q-001` (`cd_is ok --answered Q-001`, `build-loop-orchestrator.bats:596`), and `--file-answered` refuses it (P4). For that input both "closed as from an answers file" and "never --answered" are wrong; it refuses either way, so nothing lands unchecked. Precise version: the no-flag branch could require the `docs/human-author/answers-` citation that the ok branch requires, or the message could hedge.

**Evidence:** `scripts/build-loop.sh:2747`, `scripts/build-loop.sh:3115`, `test/scripts/build-loop-orchestrator.bats:595-596`, LOGS/probe.txt

---

## Claim 23: ANSWER_AWK's `rec`/`wantrec`: the fourth line is "the first "ID:" answer line" and other callers are unaffected

**Location:** `scripts/lib/dev-cycle-read.sh:1208`, `scripts/lib/dev-cycle-read.sh:1226`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers `rec`'s value (set only when the first answer line is an `ID:` line, with a leading `- ` removed) and in-repo callers; does not cover a label line, which leaves `rec` empty (intended, row 20).

`line = $0; sub(/^- /, "", line)`; `if (index(line, id ":") == 1) { result = option(...); rec = line; done = 1; next }`; a label line sets `done = 1` without `rec` (`scripts/lib/dev-cycle-read.sh:1207-1220`). Callers: Claim 6. E2 and E3 all ok.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1205-1227`, LOGS/bats-full.txt, LOGS/bats-board.txt

---

## Claim 24: contract table: "rows 16-18 are checked line by line ...; rows 19 and 20 after the last line"; rows 21-22 renumbered; legend "t19 dev-cycle.bats --check-answer holds a closing line from an answers file to that file"

**Location:** `scripts/lib/dev-cycle-read.sh:1339-1342`, `:1362-1364`, `:1387`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers ordering of the two post-loop checks, the renumbered rows' content and the t19 prefix; does not re-verify rows 1-18.

Row 19's check `if [[ -n "$src" && "$hit" != open && "$hit" != "$fr" && ... ]]` precedes row 20's at `:1480`, both after the `for row in "${ANS_ROWS[@]}"` loop ends at `:1477`; row 21 is `echo "$fr $a from $src"` and row 22 `echo "$hit $a"` (`:1484`). The t19 prefix starts exactly one @test title (`test/scripts/dev-cycle.bats:650`); the contract-table test in dev-cycle.bats passes in E2.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1477-1485`, `test/scripts/dev-cycle.bats:650`, LOGS/bats-full.txt

---

## Claim 25: row 20: "H keep, drop or done, its first answer line an ID: line REC (an **Answer...** label line above it hides it) starting "ID: [N] (from docs/human-author/answers-" (N 1-3) and ending ")", and no file line P:L (not passed over) with R option N and REC "ID: [N] (from P:" then digits and ")" | skip ID: its entry in W records "REC", but no line of that answers file ... reads that option for ID now (deleted, changed, or the file gone)"

**Location:** `scripts/lib/dev-cycle-read.sh:1362`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers every condition in the row against code and t19; does not establish behaviour when a passed-over file holds the only matching line (then the skip fires, as "not passed over" says).

Conditions: `[[ "$hit" =~ ^(keep|drop|done)$ && "$rec" == "$a: ["[123]"] (from docs/human-author/answers-"*")" && -z "$cl" ]]` (`:1480`); `cl=1` only from a line reached after the passed-over `continue` (`:1463-1470`) whose `res` maps to the `[N]` in REC. Label line hides it: Claim 23. t19 (E1, E2) covers a match at another line, deleted, prose, `[4]`, removed file, a session answer untouched.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1460-1482`, `test/scripts/dev-cycle.bats:650-682`, LOGS/bats-new.txt

---

## Claim 26: "Why" note: "It keys on the cited path and the ID, never the line number, so a reflow of the file stands. So an answers file a closed entry cites stays on main: deleting it turns that entry's reading into this skip for good (archived entries included)."

**Location:** `scripts/lib/dev-cycle-read.sh:1399-1404`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers path+ID keying and the deleted-file skip in both questions files; "for good" holds while the file stays absent (re-adding it would end the skip).

The line number is matched only as `^[0123456789]+\)$` (`:1470`). check_answer reads both `docs/working/questions.md docs/working/questions-archive.md` (`:1418`). t19's reflow and file-gone steps (`dev-cycle.bats:661-681`) pass.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1418`, `scripts/lib/dev-cycle-read.sh:1470`, `test/scripts/dev-cycle.bats:661-681`, LOGS/bats-new.txt

---

## Claim 27: check_answer parse comment: "Four lines (result, heading, Opened, the first "ID:" answer line: wantrec); $(...) drops trailing empty ones, read leaves them empty."

**Location:** `scripts/lib/dev-cycle-read.sh:1440-1441`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** code reader
**Scope:** Covers the four `read`s; does not establish behaviour under a caller's `set -e` beyond the `|| :` guard.

`{ IFS= read -r hit; IFS= read -r head; IFS= read -r opened; IFS= read -r rec; } <<<"$r" || :` (`:1441`); a missing trailing line makes its `read` hit EOF and leave the variable empty. The old parse took everything after line 2 as `opened`; with three lines it was the same value. E2 dev-cycle.bats (t1-t19) all ok.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1440-1442`, LOGS/bats-full.txt

---

## Claim 28: SKILL.md step 7: "When OPTION is `keep`, `drop` or `done` and the ID goes on an `Applied:` line below, close the entry in WT: ... `Q-NNN: [N] (from PATH:LINE)` ... nothing else; step 9 lands it with `--file-answered`, which rebuilds that line from main and refuses any other. An `unrecognized` answer (prose or a [4]) and a `skip` stay open, and so does every file answer while `grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` exits non-zero (an image older than this rule, whose usage line would stop step 9)."

**Location:** `skills/dev-cycle/SKILL.md:1005-1011`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** skill-following agent
**Scope:** Covers the gate's acceptance of that close, its refusal of others (unrecognized included), and the image gate's command; does not establish when the image will be rebuilt.

The gate behaviour is Claims 12 and 21 (Q-009's `[4]` refused, `build-loop-orchestrator.bats:587`). The old image's parser at 08a8cd08 has no `--file-answered` (`git show 08a8cd08:scripts/build-loop.sh | grep -c -- --file-answered` → `0`) and ends in `else usage ...`, which exits 1. E6 printed `exit 1`: the image at `/opt/claude-workflows` (the d6 path, `skills/dev-cycle/SKILL.md:61`) lacks the flag today, so under this rule no file answer is closed until it is rebuilt.

**Evidence:** `skills/dev-cycle/SKILL.md:1005-1011`, `skills/dev-cycle/SKILL.md:58-61`, `scripts/build-loop.sh:910-918`, LOGS/bats-new.txt

---

## Claim 29: SKILL.md step 7: "and so does an entry closed from a file (below) whose cited file no longer has a line for it reading that option (so an answers file a closed entry cites is never deleted)"

**Location:** `skills/dev-cycle/SKILL.md:1013-1015`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skip's trigger against row 20; does not otherwise change the step.

The behaviour matches row 20 (Claim 25). The pointer "(below)" points the wrong way: the close it refers to is described above it in the same paragraph (`SKILL.md:1005-1009`), and no later text in step 7 describes an entry closed from a file (paraphrased — no quote available because the claim is about the absence of such text; checked by `grep -n 'closed from a file' skills/dev-cycle/SKILL.md`, whose only hit is `:1014` itself). Precise version: "(above)".

**Evidence:** `skills/dev-cycle/SKILL.md:1005-1015`, `scripts/lib/dev-cycle-read.sh:1480-1482`

---

## Claim 30: SKILL.md step 9 items 1, 3, 4: archive "through d6 from WT when step 7 closed a file answer"; "`--file-answered Q-NNN` for each entry step 7 closed from an answers file (never `--answered`, which skips the re-check; both refuses, `refuse HEAD: --file-answered`, which like `refuse HEAD: --migrated` is fixed in the call, never by merging main)"; "but for ... a `--file-answered` close whose line equals the one main's `--check-answer` gives"; "`--land-cycle --main M`, with the same `--answered`, `--file-answered` and `--migrated`"

**Location:** `skills/dev-cycle/SKILL.md:1309-1310`, `:1320-1322`, `:1337-1338`, `:1358`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** skill-following agent
**Scope:** Covers each item against the gate and tests; does not cover the final-message instruction (`:1432`), an instruction with no code behind it beyond the SKILL-text test.

`questions.sh archive` moves ANSWERED entries (`scripts/questions.sh:34`), and the gate accepts that move after a file close (E1 test 1, `build-loop-orchestrator.bats:567-568`). The both-flags line starts `refuse HEAD: --file-answered` (`scripts/build-loop.sh:2928`) and does not depend on main. `--land-cycle` takes `--file-answered` (`:913`) and judges by cycle_rules. The SKILL-text test (E1 test 5) pins these strings.

**Evidence:** `skills/dev-cycle/SKILL.md:1307-1360`, `scripts/questions.sh:34`, `scripts/build-loop.sh:913`, `scripts/build-loop.sh:2928`, `test/scripts/build-loop-orchestrator.bats:626-637`, LOGS/bats-new.txt

---

## Claim 31: decision-log row 94's sources: "Behemoth Arsenal feedback F-005 and F-006 (16 and 10 entries left OPEN) and four entries here (Q-422, Q-424, Q-430, Q-431) open for 13 iterations until hand commit d6cfb215"

**Location:** `docs/decisions/log.md:117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the design research doc and that d6cfb215 is a commit; does not re-derive the counts from the feedback file or iteration records.

The research doc's table reads "**4** (Q-422, Q-424, Q-430, Q-431) | 13 later iterations ... | hand commit d6cfb215" (`docs/working/research-2026-12-09-answers-file-marks-answered.md:99`) and "entries (F-005) and 10 (F-006)" (`:106`); `git cat-file -t d6cfb215` → `commit`.

**Evidence:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:99`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:106`

---

## Claim 32: commit messages bccd0142, 16b9326b, fbc0b3a1 ("the gate rebuilds the closing line from check_answer on main and compares it byte for byte"; "ANSWER_AWK prints the recorded line only with wantrec, leaving board-collect untouched"; "an image older than this rule prints a usage line and stops step 9"; "A close citing an answers file with no flag, or under --answered alone, now refuses naming --file-answered"; "The both-flags refusal starts "refuse HEAD: --file-answered"")

**Location:** `git log 08a8cd08..HEAD` (bccd0142, 16b9326b, fbc0b3a1)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers each behavioural sentence against the code at fbc0b3a1; "now refuses naming --file-answered" holds for the exact close shape on a non-migrated ID (Claims 8, 13).

Each sentence matches a claim verified above: rebuild and compare (Claim 21), wantrec (Claims 6, 23), old image usage exit (Claim 28), unflagged and `--answered` refusals (Claims 13, 20), both-flags prefix (`scripts/build-loop.sh:2928`). No commit carries a `Live-verified:` trailer, and none needs one: the enforcement set is `^devcontainer-config/(...)` (`hooks/live-verify-gate.sh:116`), which no branch path matches.

**Evidence:** `scripts/build-loop.sh:2928`, `scripts/build-loop.sh:3047-3058`, `scripts/lib/dev-cycle-read.sh:1226`, `hooks/live-verify-gate.sh:116`, LOGS/bats-full.txt

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 2** (`docs/decisions/log.md:117`): "the cycle writes no answer line but the two the gate re-checks itself" omits the in-session answers D8 already lets the cycle write under `--answered`; add that qualifier.
- **Claim 8** (`docs/working/research-2026-12-09-answers-file-close-line.md:86-88`): family 7 is closed only for the exact step-7 shape; a list-marked line or an extra key-line change under `--answered` alone still lands unchecked (probes P1, P2). State the residual.
- **Claim 13** (`scripts/build-loop.sh:260-261`): an ID a `--migrated` ERE marks refuses as `gone`, not naming `--file-answered`.
- **Claim 17** (`scripts/build-loop.sh:2660-2663`): "in neither list" also needs no mk mark; with no flag, "the same shape" matches any `(from ...)` source, not only an answers file.
- **Claim 22** (`scripts/build-loop.sh:3115`): with no flag, a session-shaped `Q-NNN: [N] (from the chat)` close gets "closed as from an answers file ... never --answered", though `--answered` lands it (probe P3). It still refuses, so nothing lands unchecked; the message misdirects.
- **Claim 29** (`skills/dev-cycle/SKILL.md:1014`): "(below)" should be "(above)".

### Unverifiable
(none)

---

## Goal-Alignment Note

The branch's goal: a close the dev cycle writes from an owner's committed answers file lands only through `--file-answered`, which rebuilds the line from `check_answer` on main, and a later edit or deletion of the cited line becomes a `skip` (row 20). The code does this. The accept path, every named refusal, the archive move, `--land-cycle`, the migrated-ID fail-closed order, the both-flags refusal and row 20's skips all pass in E1/E2 (182/182). The callers of the opt-in fourth `ANSWER_AWK` line are unaffected (E3, 90/90). A second flagged ID is still checked after the first (P5).

Two gaps between what the docs say and what the code does matter for the goal:
1. **The `--answered` short-cut is closed only for the exact shape (Claims 8, 20).** Pre-mortem family 7 reads as fully closed, but a small variant citing an answers file still lands unchecked under `--answered` (P1, P2). This matches `--answered`'s stated honour-system role (row 94), so the gap is in how the residual is stated, not a new hole.
2. **The `unflagged` message misnames a session-shaped close made with no flag (Claim 22).** Nothing lands because of this.

Operationally, the image copy of build-loop.sh lacks `--file-answered` today (E6, exit 1). Under the new step-7 rule, no file answer is closed until the image is rebuilt. That is the intended guard, and it means the feature does nothing in live cycles until then.
