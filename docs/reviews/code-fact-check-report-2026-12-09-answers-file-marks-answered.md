# Code Fact-Check Report

**Repository:** claude-workflows (worktree `.worktrees/wt-2026-12-09-answers-file-marks-answered`, branch `docs/answers-file-marks-answered`)
**Scope:** changed lines of `docs/working/research-2026-12-09-answers-file-marks-answered.md` in bd7871e6..34afdab6 (review-pass-1 fixes), checked against the scripts at f359c453 (`scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md`, unchanged at HEAD: `git diff --stat f359c453 HEAD` empty for all three) and git history
**Commit:** 34afdab6
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-09
**Total claims checked:** 13
**Summary:** 10 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log read (`docs/reviews/hallucination-patterns.md`, 33 lines). No claim below matches a logged pattern; the nearest (a command name asserted without running it) is covered by Claim 5, which was executed. Every claim below is tagged Legibility-target: owner and the next build loop (the research doc's reader and the brief's builder).

---

## Claim 1: "`skills/dev-cycle/SKILL.md`, step 7 (it starts at line 837; its answers part is 988-1031) and step 9, land steps 3-4 (1310-1354)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three cited ranges' start and end lines in SKILL.md at f359c453/HEAD; does not establish that no other part of step 7 or 9 bears on answers.
**Legibility-target:** owner, build loop

`skills/dev-cycle/SKILL.md:837` is `### 7. Collect`; `:988` opens `Then answers, only through \`--check-answer\``; `:1028-1031` is the `Applied:` paragraph ending `... (an approved merge's: its \`Q-NNN=redispatch\`).`, and `:1033` starts the next topic (host step). `:1310` is `3. Read M, the default branch's commit`, and `:1346-1354` is land step 4, ending `... a stop, which the final message explains.`; `:1356` starts "Merging main into WT". The quoted "for each answer the user gave this session ... never one from repo text" sits at `:1311-1312`, as the doc's line 54 says.

**Evidence:** `skills/dev-cycle/SKILL.md:837`, `skills/dev-cycle/SKILL.md:988-1033`, `skills/dev-cycle/SKILL.md:1310-1356`

---

## Claim 2: "`answer_word` (1400-1402) and `check_answer` itself (1405 on)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the function bodies' line numbers; the doc-comment for `answer_word` sits at 1397-1399, outside the cited range, which is the function itself.

```sh
# scripts/lib/dev-cycle-read.sh:1400-1402
answer_word() {
  case "$1" in "keep $2 from "*|"drop $2 from "*|"done $2 from "*|"unrecognized $2 from "*) printf '%s\n' "${1%% from *}" ;; *) printf '%s\n' "$1" ;; esac
}
```

`scripts/lib/dev-cycle-read.sh:1405` is `check_answer() {`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1397-1405`

---

## Claim 3: "`QKEYS_AWK`/`QDIFF_AWK` with the image-lag `cleared()` exception (2605-2694), `image_cleared` (2964-2978)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:31-32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the start and end lines of the two awk programs and of `image_cleared` (comment plus body); does not re-verify the unchanged neighbouring ranges (220-237, 305-320, 3028-3036), which are sub-ranges of their headers/blocks.

`scripts/build-loop.sh:2605` is `QKEYS_AWK='`, `:2632` is `QDIFF_AWK='`, `:2652` is `function cleared(id, ...`, and `:2694` closes QDIFF_AWK's END with `}'`. `:2964` opens `# image_cleared ID F C M: step 0.1's close of ID is what its line says`, `:2967` is `image_cleared() {`, and `:2978` is its closing `}` (`:2979` starts `questions_rules`' comment).

**Evidence:** `scripts/build-loop.sh:2605-2694`, `scripts/build-loop.sh:2964-2979`

---

## Claim 4: "Committed answers files since 2026-11-20: 7df4654d (11-20, before the read route merged at 3422221b that night, so read as `other`), cde633de (11-23), ead0dfff (12-7), ceb272da (12-09), and c89d233a (12-07, six older files committed late ...)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:88-91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit list, dates, 7df4654d's order against 3422221b, its `other` reading by `--main-log` and c89d233a's six answers files; does not re-check "no step-7 line reads an answer from them".

Command (cwd the worktree, 2026-12-09T18:01:07-08:00, exit 0): `git log --format='%h %ad %ai %s' --date=short --since='2026-11-20 00:00' f359c453 -- 'docs/human-author/answers-*'` lists exactly ceb272da, ead0dfff, c89d233a, cde633de, 7df4654d (14:42:39 -0800). 3422221b (`Merge branch 'feat/answers-file-route' (build-loop approved merge)`) is dated 2026-11-20 23:49:47 -0800 and 7df4654d is its ancestor (`git merge-base --is-ancestor` true). The cycle record says `--main-log` read it as `other`: "`--main-log 4cab5ae4`: 4 lines: `other` 7df4654d "answers"" (`docs/working/cycles/cycle-2026-11-20.md:661`). `git show --stat c89d233a` lists six `docs/human-author/answers-*` files plus `feedback-10-20-26.txt` (seven files), so "six older files" is right under the doc's `answers-*` filter.

**Evidence:** `/tmp/claude-1000/s/505321427797/scratchpad/cfc.L8YR/since.txt` (captured output; scratchpad, since the brief allowed writing only this report), `docs/working/cycles/cycle-2026-11-20.md:661`

---

## Claim 5: "Note `--since` needs the `00:00`: without it git starts at the current time of day and misses 7df4654d."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:91-92`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's date-only `--since` taking the current time of day, observed at 18:01 PST; does not establish a miss when the command is run before 14:42 local time, when the bare date would still include 7df4654d.

Same captured run (cwd the worktree, 2026-12-09T18:01:07-08:00, exit 0): `git log --format='%h %ad' --date=short --since=2026-11-20 f359c453 -- 'docs/human-author/answers-*'` lists ceb272da, ead0dfff, c89d233a, cde633de and omits 7df4654d. The mechanism holds. The miss happens only when the command runs after 14:42:39 local time, because that is 7df4654d's timestamp. A precise version: "without it git uses the current time of day on 11-20, so run after 14:42 it misses 7df4654d". The fix (`00:00`) is correct either way.

**Evidence:** `/tmp/claude-1000/s/505321427797/scratchpad/cfc.L8YR/since.txt`

---

## Claim 6: "So a file line that later reads a different keep, drop or done shows at the next read, loudly. A file line changed to prose or `[4]` (read `unrecognized`), or deleted, is silent: row 21 keeps the recorded answer."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:66-71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows 19 and 21 for a single same-line file answer; does not cover the row-18 bare-line case or entries with several file lines for the ID, which the sentence's "silent" overstates.

```
# scripts/lib/dev-cycle-read.sh:1360-1363
# 18 | H keep, drop or done, a file line with R unrecognized and HINT an option other than H | skip ID: ... a bare ID: line, has HINT on its next line | t7
# 19 | H answered, R1 keep, drop or done and not H | skip ID: its entry in W reads H but SRC reads R1 | t5 t7
# 20 | H open, SRC set | R1 ID from SRC | t5 t7
# 21 | otherwise: H with every file line agreeing, or R1 unrecognized against a recorded H | H ID | t1 t2 t3 t4 t7
```

`[4]` reads `unrecognized`: `option()` maps only `[1]`-`[3]` and a leading `1|2|3|keep|drop|done` (`scripts/lib/dev-cycle-read.sh:1170-1173`). A deleted line leaves no file line, so row 21's "every file line agreeing" holds vacuously. One exception: a file line changed to a bare `Q-NNN:` with another option on its next line is loud (row 18), not silent. Changing the line to same-line prose stays silent. "Prose" here should read "same-line prose (a bare `Q-NNN:` line whose next line names another option is a row-18 skip)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1331-1363`, `scripts/lib/dev-cycle-read.sh:1167-1181`, `scripts/lib/dev-cycle-read.sh:1236-1250`

---

## Claim 7: "builds the expected line from `check_answer ID`'s output, the way `approval()` does (`answer_word` for the option, the text after ` from ` for the source)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:230-232`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how `approval()` splits `check_answer`'s output; does not establish that `approval()` itself compares a whole built line exactly (it compares the option word and the heading; the exact-line compare is the proposal's own).

```sh
# scripts/build-loop.sh:1972-1975
check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"
r="$(answer_word "$raw" "$1")"  # an answers file's answer names it after " from ": the same answer
# Its PATH:LINE, for every refusal of such an answer (...)
[[ "$raw" == "$r" ]] || from=" (from ${raw#"$r from "})"
```
(excerpt ends :1975; enclosing `approval()` continues to :1986 — read: a `case` on `$r` and the heading check)

**Evidence:** `scripts/build-loop.sh:1959-1986`

---

## Claim 8: "`ANSWER_AWK` run on the merged questions files must read the same option for the ID. An entry on main that already holds an answer-labelled line would otherwise be read by that earlier line, not by the closing one."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:233-235` (also family 8, `:290`, and brief criterion 1, `:323`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ANSWER_AWK reading only the first `Q-NNN:` or `**Answer...` line of the entry, and the proposed closing line being readable as option N; does not establish how the unwritten check will feed it the merged files.

```awk
# scripts/lib/dev-cycle-read.sh:1206-1208
!done {
  line = $0; sub(/^- /, "", line)
  if (index(line, id ":") == 1) { result = option(substr(line, length(id) + 2)); done = 1; next }
```
(excerpt ends :1208; the `!done` block continues to :1220 — read: an `**Answer` label also sets `done = 1`, and END prints `result` only when `answered`, :1226)

A proposed `Q-NNN: [N] (from PATH:LINE)` reads as option N because `option()` tests only `substr(s, 1, 3) == "[1]"` etc. (`:1170-1172`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1167-1227`

---

## Claim 9: "A recorded `Q-NNN: [N] (from PATH:LINE)` whose cited line on main no longer reads option N (deleted, or changed to prose or `[4]`) is a `skip` naming both. This keeps the owner's edit of their own file loud after the close (bypass family 5)." / family 5: "Without the new row, only a different keep, drop or done is loud (a row-19 `skip`). A change to prose or `[4]`, or a deleted line, would read silently as the recorded answer (row 21)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:237-240`, `:278-282`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the present-day rows 19/21 that family 5 describes; does not verify the proposed row (unwritten code), and has the same row-18 exception as Claim 6.

Same evidence as Claim 6 (`scripts/lib/dev-cycle-read.sh:1360-1363`, quoted there). "Only a different keep, drop or done is loud" leaves out row 18: a bare `Q-NNN:` line whose next line names another option is already a skip today. The proposed row's description matches the gap left by rows 19/21 for every other case.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1360-1363`

---

## Claim 10: "`QDIFF_AWK` skips every check for an `--answered` ID (`if ((id in ok) || ...) continue`). A file-acted ID passed there by slip would bypass the re-check without a word."

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:285-287`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers QDIFF_AWK's per-entry checks (gone, clear and new); does not cover `questions_rules`' whole-file checks (e.g. main's questions files changed since BASE), which still apply to every ID.

```awk
# scripts/build-loop.sh:2677, 2683-2684, 2693
BEGIN { n = split(ids, x, " "); for (i = 1; i <= n; i++) ok[x[i]] = 1 }
  for (id in o) {
    if ((id in ok) || o[id] == nw[id]) continue
  for (id in nw) if (!(id in o) && !(id in ok) && an[id]) print id " " nf[id] " new"
```

`ids` is `${ANSWERED[*]}` (`scripts/build-loop.sh:3027`), and `ANSWERED` takes any `^Q-[0-9]+$` with no source (`:893`).

**Evidence:** `scripts/build-loop.sh:2632-2694`, `scripts/build-loop.sh:3027-3037`, `scripts/build-loop.sh:893`

---

## Claim 11: "`--cycle-diff` alone reading the current main while its base is the merge-base (`--land-cycle` pins both to M, so it is the authority)"

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:292-294`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the base each mode passes to `cycle_rules` and the `LAND_MAIN == MAIN_SHA` check; does not cover the "untraced" `--migrated`/`--file-answered` order, which the doc itself leaves open.

```sh
# scripts/build-loop.sh:2775, 2795
if ! base="$(git merge-base --all HEAD "$MAIN_SHA" 2>/dev/null)" || [[ -z "$base" ]]; then ...
cycle_rules "$base" index
# scripts/build-loop.sh:3049, 3069
[[ "$LAND_MAIN" == "$MAIN_SHA" ]] || { echo "refuse HEAD: the default branch is at $MAIN_SHA, not --main's $LAND_MAIN; ..."; return 1; }
cycle_rules "$MAIN_SHA" merge || return 1
```

**Evidence:** `scripts/build-loop.sh:2773-2795`, `scripts/build-loop.sh:3044-3075`

---

## Claim 12: "--answered ... (~8 lines)" parse claim: "`--answered` is a bare list of IDs (build-loop.sh 893)" and the scope of the parser change

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:225-226` (with unchanged `:58`)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the parser today accepts only `--main` (land-cycle), `--answered` and `--migrated`, so a new flag needs this loop and its two usage strings; does not judge the ~8-line estimate.

```sh
# scripts/build-loop.sh:893-896
elif [[ "$1" == --answered && $# -ge 2 && "$2" =~ ^Q-[0123456789]+$ ]]; then ANSWERED+=("$2")
elif [[ "$1" == --migrated && ... ]]; then MIGRATED+=("$2")
elif [[ "$MODE" == cycle-diff ]]; then usage "--cycle-diff takes only --answered Q-NNN and --migrated ID, one ID each"
else usage "--land-cycle takes --main SHA (...), once, and --answered Q-NNN and --migrated ID, one ID each"; fi
```

**Evidence:** `scripts/build-loop.sh:889-899`

---

## Claim 13: Internal consistency: size ~250 in scorecard, card and Recommendation; ten test cases; brief criteria matching the Recommendation; no leftover ~190 or six-case wording

**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:174`, `:184`, `:223-257`, `:320-337`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement among the doc's own numbers and lists; does not judge whether the estimates are realistic.

The scorecard row reads `◐ ~250 lines` (`:174`) and the card `~250 lines (gate ~100, skill ~8, bats ~140)` (`:184`). The Recommendation's gate parts add to 98 (build-loop.sh 8 + 25 + 30 + 15, plus the `dev-cycle-read.sh` row ~20), close to "gate ~100". The tests list one accepted case, eight refusals and one `check_answer`-row case (`:245-255`), which matches "about ten cases". Brief criteria (1)-(5) (`:320-332`) carry the exact-string compare, the ANSWER_AWK post-condition, the both-flags refusal, the new row, "never `--answered`" and family 1's residual. Its Paths add `scripts/lib/dev-cycle-read.sh` and `test/scripts/dev-cycle.bats`, matching the Recommendation, and its pre-mortem names nine families, matching `:262-294`. An `rg` for `190|six (cases|bats)|about six|~60|~120` finds only D2's unrelated `~60 lines` (paraphrased — no quote available because the claim is an absence: the grep matched nothing else).

**Evidence:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:174`, `:184`, `:223-294`, `:312-337`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:91-92`): the bare `--since=2026-11-20` misses 7df4654d only when the command runs after 14:42 local time. Tighten to "run after 14:42, it misses 7df4654d".
- **Claim 6** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:66-71`): "changed to prose ... is silent" leaves out row 18. A bare `Q-NNN:` line whose next line names another option is already a skip. Say "same-line prose".
- **Claim 9** (`docs/working/research-2026-12-09-answers-file-marks-answered.md:278-282`): family 5's "only a different keep, drop or done is loud" has the same row-18 omission. The proposed row's gap is otherwise described correctly.

### Unverifiable
(none)

## Goal-Alignment Note

- **Success criterion restated verbatim:** "a fact-check report saved to /workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered/docs/reviews/code-fact-check-report-2026-12-09-answers-file-marks-answered.md (overwrite the pass-1 report there), per the code-fact-check skill, header including `**Commit:** 34afdab6` and `**Replication:** k=1 (loop pass, decision 031)`; also return the report's Claims Requiring Attention section and Goal-Alignment Note in your final message."
- **Answered:** All five focus claims were checked. (1) Every corrected line range is right at f359c453/HEAD (Claims 1-3). (2) The QDIFF_AWK `--answered` skip and `approval()`'s `answer_word`/" from " split are right (Claims 7, 10). (3) ANSWER_AWK reads the first answer-labelled line, and `--land-cycle` pins to M (Claims 8, 11). (4) The row-19/21 wording is right except for the row-18 bare-line case (Claims 6, 9). (5) The doc is internally consistent at ~250 lines and ten cases, and no ~190 or six-case text is left (Claim 13). The commit-list fix, including 7df4654d, holds when executed (Claim 4).
- **Out of scope:** the previous pass's review artifacts under `docs/reviews/`; unchanged lines of the research doc (the batch table, the iteration counts, the D8 and row-82 descriptions); whether the design is right; the unwritten code's behaviour (family 9's orders).
- **Escalate:** nothing. Three wording tightenings, none blocking. Captured execution output is in the scratchpad, not `docs/reviews/execution-logs/`, because the brief allowed writing only this report. No hallucination-log entry was added (no Incorrect verdicts).
