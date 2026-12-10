Commit: fc38bad5

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-answers-file-close-line (branch feat/answers-file-close-line)
**Scope:** full branch, `git diff 08a8cd088a87ca52b1fcd43552789f27f51bea31..HEAD -- . ':!docs/reviews'` (9 files) plus the five commit messages on the branch; final confirming pass, replicate 1 of 3; delivery mode self-read
**Checked:** 2026-12-09 (probe clock 2026-12-10T03:03Z to 03:05Z UTC)
**Total claims checked:** 31
**Summary:** 28 verified, 1 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). No claim here matches a logged pattern. The closest is the `build-loop.sh --check-answer` entry. This branch correctly names `--check-answer` as `scripts/dev-cycle.sh`'s option, for example in test 1's `bash "$REPO_ROOT/scripts/dev-cycle.sh" --check-answer`.

Execution provenance (all run with cwd `/workspace/.worktrees/wt-2026-12-09-answers-file-close-line` unless noted, and each under `timeout`; output files are in the scratch dir `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-answers-file-close-line/review-3/code-fact-check-report-2026-12-09-answers-file-close-line-confirm-r1/`, called SCR below):
- E1, at 2026-12-10T03:03:05Z: `timeout 600 bats -f 'brief 2026-12-09-answers-file-close-line|contract|answer label regex' test/scripts/build-loop-orchestrator.bats test/scripts/dev-cycle.bats`. Exit 0, 10/10 ok. Output: SCR/bats-new.txt.
- E2, at 2026-12-10T03:04:08Z, cwd SCR: `timeout 300 bats -f PROBE probe.bats`. probe.bats is a copy of `test/scripts/build-loop-orchestrator.bats` with an absolute `load` path and two appended probes. The run exits 1 only because PROBE1's first version lacked index markers. PROBE2 is ok and prints what it observed. Output: SCR/probe-out.txt.
- E3, at 2026-12-10T03:04:21Z, cwd SCR: `timeout 300 bats -f PROBE1 probe.bats`, with PROBE1 fixed to have index markers and to run the real `questions.sh archive`. Exit 0. Output: SCR/probe1-out.txt.
- E4, at 2026-12-10T03:04:26Z: `timeout 600 bats -f 'image|--answered|cycle-diff|land-cycle' test/scripts/build-loop-orchestrator.bats`. Exit 0, 35/35 ok. Output: SCR/bats-cycle.txt.

No process of mine was left running. The bats run still visible in `ps` (`--jobs 8` over five suites) was started by another session, and I did not touch it.

---

## Claim 1: "the gate lands that close only with `--file-answered Q-NNN`, after rebuilding the line from `check_answer` on main's commit"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner and future maintainers reading the decision log
**Scope:** Covers what `--cycle-diff` and `--land-cycle` do with a Status flip plus a `Q-NNN: [N] (from PATH:LINE)` line: with the flag, without it, and under `--answered`. Does not establish what the gate does with other answers-file-derived edits. Claim 31 and residual family 7 cover those.

`file_cleared` runs `check_answer "$1" > "$GATE_TMP/cy.fa"` and compares `[[ "$3" == "$r" ]]` (`scripts/build-loop.sh:3053-3060`, whole function read). Without the flag, a close citing an answers file prints `unflagged` (`scripts/build-loop.sh:2750`). In E1, test 1 passes: `cd_is "$(UF Q-001)"` with no flag, then `cd_is ok --file-answered Q-001`, then `--land-cycle ... --file-answered Q-001 --file-answered Q-002` lands.

**Evidence:** `scripts/build-loop.sh:2738-2754`, `scripts/build-loop.sh:3050-3061`, `scripts/build-loop.sh:3112-3121`, SCR/bats-new.txt

---

## Claim 2: "`check_answer` gains row 20: a recorded closing line stands only while a line of the cited answers file still reads its option, so the owner's later edit or deletion is a `skip`, not silence"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers a deleted line, a line changed to prose or `[4]`, a removed file, and a reflow, in questions.md entries. Archived entries are read through the same loop (static). Does not establish anything for a line in a file added before the entry's Opened: date that was last changed before it either; that line is passed over (`continue` at `:1465`) and so cannot satisfy row 20.

`if [[ "$hit" =~ ^(keep|drop|done)$ && "$rec" == "$a: ["[123]"] (from docs/human-author/answers-"*")" && -z "$cl" ]]; then echo "skip $a: ..."` (`scripts/lib/dev-cycle-read.sh:1481-1483`). `cl` is set only when a file line's option N and path match the recorded prefix (`:1469-1470`). In E1, t19 (test 7) passes for every case listed in the Scope.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1413-1486`, `test/scripts/dev-cycle.bats:1061-1093`, SCR/bats-new.txt

---

## Claim 3: "an ID in both flags refuses, because `--answered` skips every check"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner, maintainers
**Scope:** Covers the refusal and the premise that `ok` IDs skip the other checks. Does not establish anything about an ID repeated within one flag; that is deduplicated or ignored (Claim 17).

The premise holds: `if (id in ok) { ... continue }` (`scripts/build-loop.sh:2742`) means an `--answered` ID is never checked further. The refusal is `[[ "$k" != "$id" ]] || { echo "refuse HEAD: --file-answered $id is also in --answered, ..."; bad=1; break; }` (`scripts/build-loop.sh:2931`). E1 test 2 asserts this exact line.

**Evidence:** `scripts/build-loop.sh:2924-2933`, `scripts/build-loop.sh:2742`, SCR/bats-new.txt

---

## Claim 4: provenance in row 94: "F-005 and F-006 (16 and 10 entries left OPEN)", "Q-422, Q-424, Q-430, Q-431 ... until hand commit d6cfb215", "candidate C (Path A)", "Q-358's stated residual"

**Location:** `docs/decisions/log.md:117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers that each cited artifact exists and says what the row says. Does not establish the "13 iterations" count independently; that count is taken from the design research.

- `docs/working/feedback/behemoth-arsenal.md` F-005 reads "left all 16 still-open entries ... as OPEN", and F-006 reads "all ten stayed OPEN".
- `git log -1 d6cfb215` gives "docs(questions): record answers-12-7-26 for Q-422, Q-424, Q-430, Q-431".
- The design research says "4 entries in 1 batch, each open for 13 iterations" (`docs/working/research-2026-12-09-answers-file-marks-answered.md:103`).
- The Q-358 archive entry states the residual: "a stranger's text that reaches a hand session ... could try to get that session to commit an `answers-*` file, which the gate would then read as your answer, approving a merge".

**Evidence:** `docs/working/feedback/behemoth-arsenal.md:41-55`, `docs/working/research-2026-12-09-answers-file-marks-answered.md:103`, `docs/working/questions-archive.md:9636-9670`

---

## Claim 5: "the cycle writes no answer line but the two the gate re-checks itself (row 82's image-lag close and this one)" (besides in-session `--answered`)

**Location:** `docs/decisions/log.md:117`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner, maintainers
**Scope:** Covers the gate side: without `--answered`, a changed answer line passes only through `clear` or `file`. Does not establish that skill-following sessions never pass a file answer under `--answered` in a shape the gate cannot recognize (the family-7 residual).

The END chain gives a changed entry outside `ok` only these outcomes: the `mk` keysig rule (answer lines kept), `cleared`, `fok`→`fileclosed`, or `unflagged`/`gone` (`scripts/build-loop.sh:2739-2752`). A new answered entry outside `ok` prints `new` (`:2753`).

**Evidence:** `scripts/build-loop.sh:2738-2754`

---

## Claim 6: D8 amendment: "an entry step 7 acted on from an owner's answers file closes with Status ANSWERED and one line `Q-NNN: [N] (from PATH:LINE)`, landed with `--file-answered Q-NNN`, which `--cycle-diff` accepts only when that line equals the one `check_answer` gives on main's commit"

**Location:** `docs/working/plan-build-loop-handoff.md:97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner reading the plan
**Scope:** Covers the gate's acceptance rule. Does not establish "only" for the key-line shape beyond what `fileclosed` checks (Claim 19).

This is the same mechanism as Claim 1. The rebuilt line is `r="$1: [$n] (from ${raw#"$r from "})"` (`scripts/build-loop.sh:3059`). E1 test 2 refuses another option, another line and another path.

**Evidence:** `scripts/build-loop.sh:3050-3061`, SCR/bats-new.txt

---

## Claim 7: "Failure-pattern grep: FP-197, FP-200, FP-207, FP-208" with the stated command

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:9-12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the grep's ID set. Does not establish that each pattern's mitigation (lines 14-23) fully closes it.

Running the quoted `grep -inE ...` over `docs/failure-patterns.md` and extracting IDs gave exactly `FP-197 FP-200 FP-207 FP-208` (paraphrased — no quote available because this is the de-duplicated ID list from grep output, not a file excerpt).

**Evidence:** `docs/failure-patterns.md`

---

## Claim 8: "FP-208 ...: the gate's `file_cleared` splits the source off with `answer_word`, as `approval()` does, and compares strings. The new `check_answer` row compares an exact prefix ... and a digits-and-`)` tail; it never parses the suffix."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:14-17`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainers
**Scope:** Covers both code sites. Does not establish that no other suffix parser exists elsewhere in the repo.

- `file_cleared` has `r="$(answer_word "$raw" "$1")"` (`scripts/build-loop.sh:3054`), and `approval()` has the same call at `:1995`.
- Row 20 uses `"$rec" == "$a: [$n] (from $p:"*` and then `^[0123456789]+\)$` (`scripts/lib/dev-cycle-read.sh:1470`).

**Evidence:** `scripts/build-loop.sh:1989-2007`, `scripts/build-loop.sh:3050-3061`, `scripts/lib/dev-cycle-read.sh:1468-1470`

---

## Claim 9: "Tests: four gate cases and a skill-text case in `test/scripts/build-loop-orchestrator.bats`, t19 in `test/scripts/dev-cycle.bats`"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:80-81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the count and that the cases pass. Does not establish full suite health; only the filtered subsets in E1 and E4 were run.

E1 runs 4 gate tests and 1 SKILL test (orchestrator tests 1-5) plus t19 (test 7), and all pass.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1207-1296`, `test/scripts/dev-cycle.bats:1061-1093`, SCR/bats-new.txt

---

## Claim 10: "The fourth `ANSWER_AWK` line is opt-in (`wantrec`): the alternative, always printing it, would have broken `board-collect.sh`'s `opened_of`"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:86-87` (also `:74-77`, and commit bccd0142's Notes)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainers
**Scope:** Covers `opened_of` and the other three `ANSWER_AWK` callers, none of which pass `wantrec`. Does not establish anything about callers outside `scripts/`.

- The fourth line is printed only `if (wantrec) print rec` (`scripts/lib/dev-cycle-read.sh:1226`), and only `check_answer` passes `-v wantrec=1` (`:1426`).
- `opened_of` takes everything after line 2, `r="${r#*$'\n'*$'\n'}"`, then anchors `^[0-9]{4}-[0-9]{2}-[0-9]{2}$` (`scripts/lib/board-collect.sh:104-107`), so a fourth line would have failed the anchor.
- The other callers, `scripts/questions.sh:1007` and `scripts/build-loop.sh:3089`, pass no `wantrec`.

**Evidence:** `scripts/lib/board-collect.sh:102-108`, `scripts/lib/dev-cycle-read.sh:1184-1227`, `scripts/questions.sh:1007`, `scripts/build-loop.sh:3089`

---

## Claim 11: "`pathform` allows only `[A-Za-z0-9._/-]`, so `check_answer` never reads such a file and a close citing it refuses"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:93-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the character set and the refusal for a name holding `)` or ` from `. Does not establish other path-form rules (leading `-`, absolute paths).

The character set is `NAMECHARS='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-'` (`scripts/lib/dev-cycle-read.sh:208`). E1 test 3 expects and gets "... is not an allowed path form".

**Evidence:** `scripts/lib/dev-cycle-read.sh:208-213`, SCR/bats-new.txt

---

## Claim 12: pre-mortem families 2, 3, 6: "the self-merge floor refuses `docs/human-author/`", "`--cycle-diff` refuses `docs/human-author/` (truth path) ... Tested: a side-only answers file gives both refusals", "A symlink, executable or branch-only file: not read"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:101-103,109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the truth-path rule and family 3's test, plus the 100644-only rule. Does not establish the self-merge floor's code path; that is unchanged by this branch, and I verified it only through `truthrule`'s `record` class.

- `truthrule` classes `^docs/(decisions|human-author)/` as `record` (`scripts/lib/dev-cycle-read.sh:1017`), and `cycle_rules` refuses that class (`scripts/build-loop.sh:2943-2945`).
- `isanswers ... ( $# -lt 2 || "$2" == 100644 )` (`scripts/lib/dev-cycle-read.sh:244`).
- E1 test 2 asserts both refusals for `answers-side.txt`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:244`, `scripts/lib/dev-cycle-read.sh:1017`, `scripts/build-loop.sh:2942-2947`, SCR/bats-new.txt

---

## Claim 13: family 5: "row 20 makes a deleted line, a prose line, a `[4]` line or a removed file a `skip`; a different option was already row 19's. A reflow stands. Tested (t19). ... `rubric-check.sh` closes a row only on keep, drop, done or unrecognized (read at `scripts/lib/rubric-check.sh:333-334`)"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:105-108`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the t19 cases and the rubric-check line reference. Does not establish how other callers (board, merge) present the new skip.

- At `scripts/lib/rubric-check.sh:333-334`: `out="$(answer_word "$out" "$x")"` and `case "$out" in "keep $x"|"drop $x"|"done $x"|"unrecognized $x") qdone[$x]=y ;; esac`.
- In t19, Q-5 changed to `[1]` gives `skip Q-5: ... reads done but $F:3 reads keep`, which is row 19's message.

**Evidence:** `scripts/lib/rubric-check.sh:325-339`, `test/scripts/dev-cycle.bats:1061-1093`, SCR/bats-new.txt

---

## Claim 14: family 7: "an ID in both flags refuses (printed before the questions rules run; the verdict stays a refusal whatever they find), and a close citing `docs/human-author/answers-` under `--answered` alone refuses naming `--file-answered`, as does the close with no flag. Tested. Residual: ... any other change under `--answered` (a list-marked closing line, the close plus another key-line edit) lands on the session's word"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:110-115`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer, owner
**Scope:** Covers ordering, the sticky `bad=1`, both unflagged routes and the list-marker residual. Does not establish anything about `mig_rules`' output, which prints before the both-flags line.

- The both-flags loop runs after `mig_rules` and before the `RAW_P` loop and `questions_rules` (`scripts/build-loop.sh:2927-2996`). `bad=1` is never reset, and `return "$bad"` is at `:3028`.
- The residual follows from the shape test `index(x, "a" id ": [") == 1` (`:2713`). A list-marked line is stored as `a- Q-...`, so `fileclosed` returns `shape`, the `ok` branch prints nothing, and the line passes (static trace).
- E1 test 2 covers `--answered` alone and the no-flag case.

**Evidence:** `scripts/build-loop.sh:2706-2717`, `scripts/build-loop.sh:2742`, `scripts/build-loop.sh:2924-2933`, SCR/bats-new.txt

---

## Claim 15: family 8: "A stale earlier answer line in the entry: `fileclosed` returns `held` when the base copy holds any answer-labelled line. Tested (Q-008)."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:116-117`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers what triggers `held`. Does not establish whether any real entry carries another ID's line. The global CLAUDE.md asks that no gloss line open with `Q-NNN:`.

`held` fires on any QKEYS `a` line (`if (substr(x, 1, 1) == "a") fa = 1`, `scripts/build-loop.sh:2696`). QKEYS emits `a` for any `Q-<digits>:` line of any ID, as well as for `**Answer...**` labels: `if (t ~ /^Q-[0123456789]+:/ || tolower(t) ~ /^\*\*answer(:|ed| \()/)` (`:2636`). So the precise version is "any answer-labelled line or any line opening with any `Q-NNN:`". PROBE2 (E2) confirms that a `Q-123: see that entry` body line in Q-001 makes a flagged close refuse as `held`.

**Evidence:** `scripts/build-loop.sh:2627-2637`, `scripts/build-loop.sh:2691-2709`, SCR/probe-out.txt

---

## Claim 16: family 9: "`--migrated` with `--file-answered` on one ID: `fileclosed` sits in the `else` chain after the `--migrated` branch, so a marked entry is held to `keysig` ... and a close fails as `gone`. Tested with `questions.sh migrate`'s real output." and the timing paragraph

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:118-127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers rule order, the moved-entry test, and the two timing refusals. Does not establish anything when an ID is in `ok` and also marked; there the `ok` branch runs first (Claim 20).

- Rule order: `if (id in mk) {...} else if (cleared(id)) ... else if (id in fok)` (`scripts/build-loop.sh:2743-2749`). A marked entry that fails keysig falls through to `print ... " gone"` (`:2751`).
- Timing: `cmp -s "$t.lb" "$t.lm" || { echo "refuse docs/working/questions.md: the default branch changed the questions files since the fork point ..."` (`:2852`) and `[[ "$LAND_MAIN" == "$MAIN_SHA" ]] || { echo "refuse HEAD: ..."` (`:3136`).
- E1 test 4 passes.

**Evidence:** `scripts/build-loop.sh:2738-2754`, `scripts/build-loop.sh:2843-2855`, `scripts/build-loop.sh:3136`, SCR/bats-new.txt

---

## Claim 17: "Tests: See the review rubric and the final gate output in the commit log."

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:131`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer, future maintainer
**Scope:** Covers the five commit messages on the branch. Does not establish whether gate output exists elsewhere (for example, the rubric file). The claim is about the commit log only.

None of the five commit bodies (bccd0142, 16b9326b, fbc0b3a1, 980000fc, fc38bad5) holds test-gate output. Each holds a subject, a short body, and Confidence/Notes/trailer lines; fc38bad5's Notes is "Status line only." (paraphrased — no quote available because the claim concerns the absence of content across five messages, read with `git log -1 --format=%B`). A reader who follows the pointer finds nothing. This is a commit-history fact, so it can only be recorded or the doc line reworded.

**Evidence:** `git log --format=%B 08a8cd08..fc38bad5`

---

## Claim 18: usage lines and `usage()` text: `--cycle-diff [--answered Q-NNN]... [--file-answered Q-NNN]... [--migrated ID]...` (and `--land-cycle` likewise)

**Location:** `scripts/build-loop.sh:12-13`, `scripts/build-loop.sh:888`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** CLI user (dev-cycle session)
**Scope:** Covers the argument parser for both modes. Does not establish `scripts/dev-cycle.sh`'s usage summary, which fbc0b3a1's Notes say was left as is.

The parser has `elif [[ "$1" == --file-answered && $# -ge 2 && "$2" =~ ^Q-[0123456789]+$ ]]; then FILE_ANSWERED+=("$2")` (`scripts/build-loop.sh:914`). The error strings name all three flags (`:915-916`).

**Evidence:** `scripts/build-loop.sh:896-920`

---

## Claim 19: `--cycle-diff` header paragraph: "A third, with --file-answered ID ... an open entry whose BASE copy holds no answer line may change, among its key lines ..., only by its Status OPEN to ANSWERED and one line "ID: [N] (from PATH:LINE)" added, N 1, 2 or 3, which must equal, byte for byte (a trailing CR dropped, as every reader drops it), the line built from --check-answer ID run on the default branch's commit ... Each other case refuses ... That close with its line citing docs/human-author/answers-, without the flag (on an entry no --migrated pattern marks) or under --answered alone, refuses naming --file-answered."

**Location:** `scripts/build-loop.sh:243-262`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** gate maintainer, dev-cycle session
**Scope:** Covers the END chain, `fileclosed`, `file_cleared` and the four refusal messages, with "answer line" read in QKEYS' sense (any `Q-NNN:` line or `**Answer...**` label). Does not establish that the `held` message's stated reason is right in every case (Claim 25b).

- The shape test is `index(x, "a" id ": [") == 1 && substr(x, q + 5, 1) ~ /^[123]$/ && substr(x, q + 6, 8) == "] (from " && x ~ /\)$/` with `met == 1 && r == e` (`scripts/build-loop.sh:2713-2716`). Offsets checked: `a` + id fills 1..q+1, and N sits at q+5.
- CR handling: `{ sub(/\r$/, "") }` appears in QKEYS (`:2629`), ANSWER_AWK (`scripts/lib/dev-cycle-read.sh:1190`) and ANSWERS_FILE_AWK (`:1242`).
- The `--migrated` exemption applies only on the no-flag route (`:2743` precedes `:2750`), while the `ok` route (`:2742`) applies regardless of a mark. This matches the header's parenthetical placement.
- E1 tests 1-4 pass.

**Evidence:** `scripts/build-loop.sh:2668-2754`, `scripts/build-loop.sh:3050-3061`, `scripts/build-loop.sh:3110-3121`, SCR/bats-new.txt

---

## Claim 20: QDIFF comment block: "A third passes only for an ID in fids (--file-answered), after the two above, so an ID also --migrated is held to keysig and fails closed ... A flagged entry that fails the shape prints "ID F filebad held" ... or "ID F filebad shape". The same shape with its line citing docs/human-author/answers-, on an ID in neither list (and no --migrated mark, whose rule comes first) or in ok (--answered), prints "ID F unflagged" ... Any other shape under --answered lands on the session's word"

**Location:** `scripts/build-loop.sh:2653-2666`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** gate maintainer
**Scope:** Covers each printed token and the branch order. Does not establish that `fl` cannot carry over between IDs.

`fl` is a global set only on a match. Both reads (`:2742`, `:2750`) are guarded by `fileclosed(id) == ""`, which implies `met == 1` in that same call, and awk's `&&` short-circuits. So no stale `fl` from another ID is read (traced in the whole END block, `:2738-2754`).

**Evidence:** `scripts/build-loop.sh:2706-2717`, `scripts/build-loop.sh:2738-2754`

---

## Claim 21: "flip(id): key lines of id on the base, each Status OPEN made ANSWERED; sets fc ..., fa (1 when the base holds an answer line) and fslug" and that image-lag closes (`cleared()` on `flip()`) are unchanged

**Location:** `scripts/build-loop.sh:2688-2690`, `scripts/build-loop.sh:2718-2732`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** gate maintainer
**Scope:** Covers `flip`'s outputs and that `cleared` computes the same `e`, count and slug as the pre-branch inline code. Does not establish anything new about the image-lag rule itself.

- `flip`'s loop body is the old inline `cleared` loop, with `c`→`fc` and `slug`→`fslug`, plus `if (substr(x, 1, 1) == "a") fa = 1`. `cleared` ignores `fa` (`e = flip(id); slug = fslug`, `:2720`).
- The pre-branch `(id in ok) || o[id] == nw[id]` skip is preserved in behavior for non-shape cases: `continue` at `:2740` and `:2742`.
- E4: 35/35 cycle-diff, land-cycle, `--answered` and image tests pass.

**Evidence:** `scripts/build-loop.sh:2691-2732`, SCR/bats-cycle.txt

---

## Claim 22: `approval()` comment: "when the answer came from an owner's answers file and the entry is still open, MERGE_WHY ends " (from PATH:LINE)" (a closed one reads as its recorded line)"

**Location:** `scripts/build-loop.sh:1986-1988`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** gate maintainer
**Scope:** Covers the `from` suffix condition. Does not establish the content of a row-20 skip passed through MERGE_WHY; it passes verbatim via the `skip` case.

- `check_answer` prints `"$fr $a from $src"` only when `"$hit" == open`, and otherwise `"$hit $a"` (`scripts/lib/dev-cycle-read.sh:1485`).
- `approval` sets `from` only when `"$raw" != "$r"` (`scripts/build-loop.sh:1997`).

**Evidence:** `scripts/build-loop.sh:1989-2007`, `scripts/lib/dev-cycle-read.sh:1484-1485`

---

## Claim 23: `cycle_rules` comment: "--answered skips every check of its IDs (QDIFF_AWK's ok): a file-read ID there would land unchecked." and `file_cleared` header: "answer_word splits SRC off, as approval() does, so the suffix has one parser (FP-208). Prints a refuse line and fails otherwise."

**Location:** `scripts/build-loop.sh:2928`, `scripts/build-loop.sh:3045-3049`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** gate maintainer
**Scope:** Covers both comments against their functions, read whole. Does not establish anything about `check_answer` output holding a newline; the "path passed pathform: no line break" claim lives in `approval`'s existing comment.

Both refuse paths `echo "refuse ..."; return 1` (`scripts/build-loop.sh:3057`, `:3060`). The success path falls off the end with status 0.

**Evidence:** `scripts/build-loop.sh:2924-2933`, `scripts/build-loop.sh:3050-3061`

---

## Claim 24: unflagged refusal text: "$i is closed as from an answers file (Status ANSWERED and one line "$i: [N] (from PATH:LINE)"), which lands only with --file-answered $i, never --answered"; and that no legitimate existing `--answered` or no-flag change is newly refused or misdirected

**Location:** `scripts/build-loop.sh:3118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev-cycle session reading a refusal
**Scope:** Covers the following: a no-flag change was already refused (`gone`) before the branch and is now `unflagged` only for the exact shape citing `docs/human-author/answers-`; an `--answered` change is newly refused only for that exact shape; a session line such as `(from the chat)` still lands. Does not establish anything for a session answer whose text literally cites a `docs/human-author/answers-` path. That would now refuse, which is by design.

`... && index(fl, " (from docs/human-author/answers-")` appears on both routes (`scripts/build-loop.sh:2742`, `:2750`). E1 test 2 runs `close Q-001 "Q-001: [1] (from the chat)"; cd_is ok --answered Q-001; cd_is "$(GONE Q-001)"`. E4 shows the existing `--answered` tests still pass.

**Evidence:** `scripts/build-loop.sh:2742`, `scripts/build-loop.sh:2750`, SCR/bats-new.txt, SCR/bats-cycle.txt

---

## Claim 25a: held refusal: "$i is in --file-answered, but its entry on the default branch already holds an answer line, which --check-answer would read before a closing line" (for a line of this ID, or an `**Answer...**` label)

**Location:** `scripts/build-loop.sh:3116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev-cycle session reading a refusal
**Scope:** Covers the case where the base line is `ID:` for the same ID, or an answer label. Does not cover another ID's `Q-NNN:` line (25b).

ANSWER_AWK sets `done = 1` on the first `id ":"` line or answer label (`scripts/lib/dev-cycle-read.sh:1206-1220`). A closing line after it is never read. E1 test 2 covers the Q-008 case.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1206-1220`, SCR/bats-new.txt

---

## Claim 25b: the same held refusal, when the base entry's only "answer line" is another ID's `Q-NNN:` line

**Location:** `scripts/build-loop.sh:3116`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev-cycle session reading a refusal
**Scope:** Covers an entry whose body has a line opening with a different question's ID. Does not establish how often such entries occur; the questions grammar discourages such lines.

`held` comes from `fa`, which QKEYS sets for any `Q-<digits>:` line (`scripts/build-loop.sh:2636`, `:2696`). But `check_answer` reads only lines where `index(line, id ":") == 1` (`scripts/lib/dev-cycle-read.sh:1208`), so it never reads another ID's line.

PROBE2 (E2) used Q-001's body with `Q-123: see that entry` and committed answers `Q-001: [1]`. `--check-answer Q-001` printed `keep Q-001 from docs/human-author/answers-12-09-26.txt:2`, so it reads past the line. The flagged close was nonetheless refused with "... already holds an answer line, which --check-answer would read before a closing line". The refusal itself is the gate's conservative choice. The stated reason is false for this input and would mislead a session or owner debugging the stop.

**Evidence:** `scripts/build-loop.sh:2636`, `scripts/build-loop.sh:2696`, `scripts/build-loop.sh:2708`, `scripts/lib/dev-cycle-read.sh:1208`, SCR/probe-out.txt

---

## Claim 26: ANSWER_AWK fourth line and the four-`read` parse: "Four lines (result, heading, Opened, the first "ID:" answer line: wantrec); $(...) drops trailing empty ones, read leaves them empty."

**Location:** `scripts/lib/dev-cycle-read.sh:1436-1437`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** lib maintainer
**Scope:** Covers the parse of 1 to 4 lines. Does not establish anything for an `odd`/`unbalanced`/`quoted`/`dup` result; those return before the parse (`:1429-1434`).

- `rec = line` is set only in the `index(line, id ":") == 1` branch (`:1208`), after `sub(/^- /, "", line)`. That makes "the first ID: line" accurate, including the label-hides-it case.
- `{ IFS= read -r hit; IFS= read -r head; IFS= read -r opened; IFS= read -r rec; } <<<"$r" || :`. A `read` at EOF assigns empty, and `|| :` absorbs the status.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1184-1227`, `scripts/lib/dev-cycle-read.sh:1413-1440`

---

## Claim 27: contract row 20 text, the "rows 19 and 20 after the last line" qualifier, rows renumbered 21/22, and legend t19 "--check-answer holds a closing line from an answers file to that file"

**Location:** `scripts/lib/dev-cycle-read.sh:1341-1342`, `scripts/lib/dev-cycle-read.sh:1362-1364`, `scripts/lib/dev-cycle-read.sh:1387`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** lib maintainer
**Scope:** Covers row 20 against `:1468-1483`, the position after row 19 (`:1479` before `:1481`), and the legend prefix uniqueness that the contract test checks. Does not establish anything about the other rows' tests, which this branch did not change.

- Row 20's "(not passed over)" holds: the `cl` match runs after the passed-over `continue` at `:1465`.
- "ending ")"" matches the glob's trailing `")"`.
- In E1, the contract-table test (test 8) passes.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1459-1486`, SCR/bats-new.txt

---

## Claim 28: "Why:" note: "without it, a line deleted or changed to prose or [4] would read silently as the recorded answer (row 22). It keys on the cited path and the ID, never the line number, so a reflow of the file stands. So an answers file a closed entry cites stays on main: deleting it turns that entry's reading into this skip for good (archived entries included)."

**Location:** `scripts/lib/dev-cycle-read.sh:1399-1404`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** lib maintainer, owner
**Scope:** Covers the counterfactual (row 22 absorbs an unrecognized R1 against a recorded H, `:1479` excluding `unrecognized`), path-and-ID keying, and the archive being read by the same loop (`:1418`). Does not establish anything for a renamed file; a rename is a delete plus an add, so it reads as "gone".

t19's reflow block passes with the lines moved and respelled (E1).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1418`, `scripts/lib/dev-cycle-read.sh:1468-1483`, SCR/bats-new.txt

---

## Claim 29: SKILL step 7: close text ("`Q-NNN: [N] (from PATH:LINE)`, N the option's number and PATH:LINE as printed, nothing else; step 9 lands it with `--file-answered`, which rebuilds that line from main and refuses any other"), the image gate ("while `grep -qF -- --file-answered /opt/claude-workflows/scripts/build-loop.sh` exits non-zero (an image older than this rule, whose usage line would stop step 9)"), and the skip clause ("an entry closed from a file (above) whose cited file no longer has a line for it reading that option")

**Location:** `skills/dev-cycle/SKILL.md:1005-1017`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev-cycle session
**Scope:** Covers agreement with the gate and the lib, and that an old image's parser exits through `usage`. Does not establish anything about the final-message owner-note clause (`:1432`), which is an instruction with no code counterpart.

- The pre-branch parser fell to `usage "--cycle-diff takes only --answered Q-NNN and --migrated ID, one ID each"` for any other flag (diff of `scripts/build-loop.sh:911-916`).
- `/opt/claude-workflows/scripts/` is the image path d6 runs (`skills/dev-cycle/SKILL.md:61`).
- "(above)" refers to the close sentence at `:1005-1008` in the same paragraph.
- The skip matches row 20. E1 test 5 pins the wording.

**Evidence:** `skills/dev-cycle/SKILL.md:58-63`, `skills/dev-cycle/SKILL.md:1005-1017`, `scripts/build-loop.sh:911-916`, SCR/bats-new.txt

---

## Claim 30: SKILL step 9 item 1 ("first `questions.sh archive` through d6 from WT when step 7 closed a file answer"), item 3 ("`--file-answered Q-NNN` for each entry step 7 closed ... (never `--answered`, which skips the re-check; both refuses, `refuse HEAD: --file-answered`, which like `refuse HEAD: --migrated` is fixed in the call, never by merging main)"; the exception list "a `--file-answered` close whose line equals the one main's `--check-answer` gives"), item 4 ("with the same `--answered`, `--file-answered` and `--migrated`")

**Location:** `skills/dev-cycle/SKILL.md:1310-1311`, `skills/dev-cycle/SKILL.md:1320-1323`, `skills/dev-cycle/SKILL.md:1337-1338`, `skills/dev-cycle/SKILL.md:1358`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev-cycle session
**Scope:** Covers the following: a real `questions.sh archive` run after the close produces a tree `--cycle-diff --file-answered` accepts; the `refuse HEAD:` prefix; and `--land-cycle` taking the same flags. Does not establish anything when archive also moves other ANSWERED entries in the same run; those follow their own rules.

- PROBE1 (E3) closed Q-001 and ran `questions.sh archive` (`archived 1 entry`) and `index`, then got `--cycle-diff --file-answered Q-001` → `status=0 output=ok`.
- `refuse HEAD: --migrated ...` lines exist (`scripts/build-loop.sh:2887-2897`), and the both-flags line is `refuse HEAD: --file-answered ...` (`:2931`).

**Evidence:** `scripts/build-loop.sh:2887-2897`, `scripts/build-loop.sh:2931`, SCR/probe1-out.txt, SCR/probe.bats

---

## Claim 31: commit messages: bccd0142 ("ANSWER_AWK prints the recorded line only with wantrec, leaving board-collect untouched"), 16b9326b ("an image older than this rule prints a usage line and stops step 9"), fbc0b3a1 ("The both-flags refusal starts "refuse HEAD: --file-answered""), 980000fc ("it now needs the docs/human-author/answers- citation, else the old gone refusal names --answered"), fc38bad5 ("Status line only") and the brief's `Status: done`

**Location:** commits bccd0142, 16b9326b, fbc0b3a1, 980000fc, fc38bad5; `docs/working/briefs/2026-12-09-answers-file-close-line.md:3`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer reading history
**Scope:** Covers each behavioral statement in the five bodies against HEAD's code, and fc38bad5's diff being the one Status line. Does not establish that the brief's acceptance criteria are all met beyond the claims above.

- 980000fc: the no-flag route falls to `print id " " ... " gone"` (`scripts/build-loop.sh:2751`), whose message names `--answered` (`:3119`).
- fc38bad5's diff is `-Status: open` / `+Status: done` only.

**Evidence:** `scripts/build-loop.sh:2750-2751`, `scripts/build-loop.sh:3119`, `scripts/lib/dev-cycle-read.sh:1226`, `docs/working/briefs/2026-12-09-answers-file-close-line.md:3`

---

## Claims Requiring Attention

### Incorrect
- **Claim 17** (`docs/working/research-2026-12-09-answers-file-close-line.md:131`): "the final gate output in the commit log". No branch commit carries gate output. Point to where the gate output actually is, or drop the phrase.
- **Claim 25b** (`scripts/build-loop.sh:3116`): the `held` refusal says the base answer line is one "--check-answer would read before a closing line". For another ID's `Q-NNN:` line, which QKEYS counts but `check_answer` ignores, that reason is false (PROBE2). Either narrow `fa` to this ID's lines and answer labels, or word the message as what the gate checks ("holds a line the gate counts as an answer line").

### Mostly Accurate
- **Claim 15** (`docs/working/research-2026-12-09-answers-file-close-line.md:116-117`): "any answer-labelled line" should read "any answer-labelled line or any line opening with any `Q-NNN:`".

### Stale
- None.

### Unverifiable
- None.

---

## Goal-Alignment Note

The branch does what the brief asks. A step-7 close from an owner's answers file lands only under `--file-answered`, and only when the line equals what `check_answer` builds on main's commit (Claims 1, 6, 19; E1). A real `questions.sh archive` move after the close still lands (Claim 30, PROBE1). Row 20 keeps a later edit of the cited file line loud (Claims 2, 27, 28). The `--answered` short-cut is closed for the exact step-7 shape, and session answers and image-lag closes keep their old paths (Claims 14, 21, 24; E4: 35/35).

The two Incorrect findings are wording only, and neither weakens a gate:
- Claim 17 is a pointer to gate output that the commit log does not hold.
- Claim 25b is a refusal that fails closed but gives a false reason when an entry's body holds another question's `Q-NNN:` line. The effect is a refused legitimate close for such an entry, plus a misleading explanation. The questions grammar already discourages that body shape.

No finding blocks the goal. Claim 25b is the one a session could actually hit.
