Commit: 1163216d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-bound-review-by-choice (branch `fix/bound-review-by-choice`)
**Scope:** branch diff `git diff refs/heads/main...HEAD` (skill prose, the bats pin, FP-212/213, the research doc, the review records, the commit messages)
**Checked:** 2026-12-15
**Total claims checked:** 24
**Summary:** 17 verified, 5 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Execution provenance (all runs in this report): cwd `/workspace/.worktrees/wt-2026-12-15-bound-review-by-choice` unless noted. Captured output is under `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fcF2/`:
- `timeout 300 bats --filter 'bounds review by choice' test/scripts/build-loop-orchestrator.bats`, exit 0, 2026-12-15T06:23:03Z → `bats-out.txt`
- `timeout 120 bash scripts/lib/migrations.sh check`, exit 0 → `migr-out.txt`; `bash scripts/lib/migrations.sh fingerprint`, exit 0 → `fp-head.txt`
- `timeout 120 scripts/hermeticity-lint --root .`, exit 0 → `lint.txt`
- `timeout 560 scripts/run-tests.sh --jobs 4` on the eight suites the research doc names, exit 0, 2026-12-15T06:24:28Z → `suites.txt` (206 `ok`, 0 `not ok`)
- git probe in `fcF2/probe/r` (scratch repo, git 2.39.5), 2026-12-15T06:22:59Z → `probe-out.txt`

No `docs/reviews/hallucination-patterns.md` entry was relevant; no fabricated symbol was found, so nothing is proposed for it (and nothing was written to the repo).

---

## Claim 1: "quota the loop will spend (the entry is filed after the spend and authorizes nothing …)"

**Location:** `skills/dev-cycle/SKILL.md:1108-1109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers when step 7 files a review brief's merge entry (on a `ready` tip, after the loop's work) and what [1]/[2]/[3] do; does not establish that a [3] answer spends nothing (it re-dispatches the loop, a new spend), which the clause does not claim.

Step 7 files the merge entry only for a tip read as ready: "**ready**, review: `--check BRIEF --expect TIP`. On `ok`, one merge entry" (`skills/dev-cycle/SKILL.md:918-919`). Its options decide landing, not the spent run: "Options **[1] merge**, **[2] drop**, **[3] changes needed** (the answer's note goes back to the loop)" (`:930-931`), and `done` "re-dispatches it" (`:1038`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `skills/dev-cycle/SKILL.md:918-933`, `skills/dev-cycle/SKILL.md:1034-1043`

---

## Claim 2: "a spend that needs the owner is asked before the brief is written, by the Rules' "One decision per entry""

**Location:** `skills/dev-cycle/SKILL.md:1109-1110`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the Rules bullet names "spend their time or quota" as needing the owner and now says the test governs asking before an act; does not establish that any step mechanically files that entry before step 8 (step 8 only takes items "whose first step needs no open choice").

The bullet: "An item needs the owner when acting on it would change what is theirs (…), spend their time or quota, … The test governs asking before an act (a spend, an edit to what is theirs), while an answer can still stop it" (`skills/dev-cycle/SKILL.md:128-136`). Step 8 takes only "Now items whose first step needs no open choice (no open `you: judgment` names them)" (`:1059-1060`), and step 6 sends an Idea whose building "needs an owner call (the Rules' "One decision per entry" says when)" to "its own entry" (`:825-826`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `skills/dev-cycle/SKILL.md:121-146`, `skills/dev-cycle/SKILL.md:820-831`, `skills/dev-cycle/SKILL.md:1059-1065`

---

## Claim 3a: "the self-merge floor refuses an instruction file, `docs/constraints.md`, `docs/decisions/` and `docs/dev-cycle.md`"

**Location:** `skills/dev-cycle/SKILL.md:1111-1112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the lib's `floor`/`truthrule` return for those four kinds, and that they are exactly the Rules' list of "what is theirs" minus "their host"; does not establish that `floor` is the rule that actually fires in `--merge` for the two settings files (see Claim 3b: the N rules refuse them first).

```bash
# scripts/lib/dev-cycle-read.sh:1009-1018
truthrule() {
  TRUTH_WHY=""
  if [[ "$1" == *[ABCDEFGHIJKLMNOPQRSTUVWXYZ]* ]]; then TRUTH_WHY="case"
  elif isstart "$1"; then TRUTH_WHY="instr"
  elif [[ "/$1" == */.* ]]; then TRUTH_WHY="dot"
  elif writable "$1"; then TRUTH_WHY="cycle"
  elif [[ "$1" == docs/dev-cycle.md ]]; then TRUTH_WHY="settings"
  elif [[ "$1" == docs/constraints.md ]]; then TRUTH_WHY="user"
  elif [[ "$1" =~ ^docs/(decisions|human-author)/ || "$1" == docs/failure-patterns.md || "$1" == docs/thoughts/failure-patterns.md ]]; then TRUTH_WHY="record"
  else return 1; fi
}
```
`floor` begins `if truthrule "$lp"; then FLOOR_WHY="$TRUTH_WHY"` (`:1094`, enclosing `floor()` read to `:1108`). The Rules' list is "an instruction file, `docs/constraints.md`, `docs/decisions/`, `docs/dev-cycle.md`, their host" (`skills/dev-cycle/SKILL.md:129-130`); the sentence covers all five, the host via "a host-run file is the next case".

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1018`, `scripts/lib/dev-cycle-read.sh:1090-1108`, `skills/dev-cycle/SKILL.md:128-131`

---

## Claim 3b: "so that unit comes as a merge entry of its own"

**Location:** `skills/dev-cycle/SKILL.md:1113`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate's route for a later unit changing each of the four named kinds; true for an instruction file and `docs/decisions/`, false for `docs/constraints.md` and `docs/dev-cycle.md`; does not establish what an owner would do with such a unit by hand.

The N rules, which run "under either policy" and under `--approved`, deny `docs/dev-cycle.md` and `docs/constraints.md`:

```bash
# scripts/build-loop.sh:1645-1649
    truthrule "$7" || true
    case "$TRUTH_WHY" in
      cycle|settings) DENY="one of the dev cycle's own files" ;;
      user) DENY="the user's constraints doc, which every loop prompt carries" ;;
      *) [[ ! "$7" =~ ^docs/working/(briefs|cycles)(/|$) ]] || DENY="one of the dev cycle's own files" ;;
```
(excerpt ends :1649; enclosing `nrules()` continues to :1654 — read). A deny makes the verdict a refuse: `elif [[ "$nd" -eq 0 ]]; then verdict_ok; else echo "refuse $a: $nd of ${#ps[@]} changed paths refused …"` (`scripts/build-loop.sh:1958`), and step 7 says "A `refuse` verdict is filed as `stopped`" (`skills/dev-cycle/SKILL.md:931-932`). The owner's own settings doc says the same: "Under both policies the N rules refuse a change to `docs/constraints.md`, this file … under review such a branch is filed as stopped; under self-merge it first comes to you as a merge entry, whose `[1] merge` the gate then refuses, so it ends as stopped" (`docs/dev-cycle.md`, the Policy bullet). So a later unit changing either settings file comes as a `stopped` entry (it can never land through the gate), not a merge entry. An instruction file or `docs/decisions/` passes the non-strict N rules (`nrules` comment, `scripts/build-loop.sh:1616-1620`) and does reach a merge entry. The paragraph's practical conclusion (the later change is not a reason for by-choice, because it reaches the owner anyway) holds; the stated route does not for two of the four kinds.

**Legibility-target:** for-author
**Evidence:** `scripts/build-loop.sh:1612-1654`, `scripts/build-loop.sh:1950-1958`, `scripts/build-loop.sh:479-494`, `skills/dev-cycle/SKILL.md:918-933`, `docs/dev-cycle.md:20-34`

---

## Claim 4: "the owner's `Self-merge never:` line says which kinds wait for them: a path off the floor and off that line self-merges, a host-run file included, and a glob to add there is its own question"

**Location:** `skills/dev-cycle/SKILL.md:1114-1116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `srules`' order (floor, never globs, then the `Paths:` allowlist) and the host-run case; does not establish sufficiency: a path also needs the brief's `Paths:` line, the strict N rules (path form, regular-file modes, not a cycle file) and the branch's other checks (conflicts, failure-pattern gaps).

```bash
# scripts/build-loop.sh:1706-1716
srules() {
  local i e
  DENY=""
  if [[ -z "$5" ]] && floor "$2" "$1" "$4" "$3"; then DENY="$(floor_why "$FLOOR_WHY")"; return 0; fi
  for i in "${!NEVER_RES[@]}"; do
    [[ ! "$3" =~ ${NEVER_RES[$i]} ]] || { DENY="matched by ${NEVER[$i]} in the Self-merge never: line of docs/dev-cycle.md"; return 0; }
  done
  [[ "$2" != "$3" ]] || ! ownfile "$2" "$1" "$4" || return 0
  [[ -z "$PATHS_WHY" ]] || { DENY="the brief's Paths: line $PATHS_WHY, so only its own files land"; return 0; }
```
(excerpt ends :1716; enclosing `srules()` continues to :1720 — read: a path not in `Paths:` is denied). Read in step 8's context, whose policy rule already requires the `Paths:` line (`skills/dev-cycle/SKILL.md:1087-1091`), "off the floor and off that line" is the decisive pair. The host-run case matches `docs/dev-cycle.md`'s never-line bullet ("a self-merged `install.sh` runs on your host at the next release"). Tighter: "a path off the floor and off that line, listed on the brief's `Paths:` line, self-merges".

**Legibility-target:** for-author
**Evidence:** `scripts/build-loop.sh:1630-1654`, `scripts/build-loop.sh:1696-1720`, `skills/dev-cycle/SKILL.md:1087-1091`, `docs/dev-cycle.md:44-58`

---

## Claim 5: "A path the floor or a never glob refuses is not a choice: that brief is review without the sentence, and the record's `8.` line names the path, as `(review: REASON)`"

**Location:** `skills/dev-cycle/SKILL.md:1116-1118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers consistency with step 8's policy rule, the template's `8.` line, existing records and the absence of any parser of `8.` lines; does not establish that records will name a path rather than a category (the last 2026-12-14 record writes "(review: gate code; …)" for one brief).

Policy rule: "`Policy: self-merge` only when … every path the work needs is off the self-merge floor and the never globs … else `Policy: review`" (`skills/dev-cycle/SKILL.md:1087-1091`). Template: "8. briefs: <written this iteration, or none>; queue <k>/<slots> (…)" (`:1313`), free text. The record already writes "(review: `workflows/` never self-merges)" (`docs/working/cycles/cycle-2026-12-14.md:19`). `rg` over `scripts/ hooks/ test/` for `8\. briefs` and `by.choice` finds only the template pin and fixtures `'8. briefs: none'` (`test/scripts/build-loop-orchestrator.bats:800,1032`) and this branch's pins (paraphrased — no quote available because the claim is an absence of a parser across many files). The 8-suite run passed (206/206).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `skills/dev-cycle/SKILL.md:1087-1091`, `skills/dev-cycle/SKILL.md:1313`, `docs/working/cycles/cycle-2026-12-14.md:19`, `test/scripts/build-loop-orchestrator.bats:800`, fcF2/suites.txt

---

## Claim 6: "A merge entry costs the owner a read and holds finished work until they answer"

**Location:** `skills/dev-cycle/SKILL.md:1118-1119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's handling of an open merge entry; does not establish the read's cost in time.

"`open`: wait; the final message lists it with its brief" (`skills/dev-cycle/SKILL.md:1028`); a merge only on "`keep` runs `--merge BRIEF --expect TIP --approved Q-NNN`" (`:1034`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `skills/dev-cycle/SKILL.md:1028-1043`

---

## Claim 7: "**[2] drop** and **[3] changes needed**"

**Location:** `skills/dev-cycle/SKILL.md:1106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the option numbers and labels of step 7's merge entry; does not establish the [4] option, which the paragraph does not name.

"Options **[1] merge**, **[2] drop**, **[3] changes needed**" (`skills/dev-cycle/SKILL.md:930-931`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `skills/dev-cycle/SKILL.md:930-931`

---

## Claim 8: "The record's `8.` line gives each by-choice brief's reason … in a parenthesis of its own directly after the brief's path, `(review by choice: REASON)`, never the bare words or a clause of a longer parenthesis, so the reasons can be counted from the records alone."

**Location:** `skills/dev-cycle/SKILL.md:1120-1123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers compatibility with the fingerprinted template (unchanged), the riders rule for the same line and the absence of any record parser; does not establish how a brief that is both by-choice and has a passed-over rider should be written (the riders rule puts the rider "beside the brief", which a separate parenthesis satisfies).

Riders rule: "the record's `8.` line names it and the test it failed beside the brief, inside its `briefs:` text" (`skills/dev-cycle/SKILL.md:1135-1137`), compatible. The `record` fingerprint is unchanged: `record 8e5db9c25b607a70` (fcF2/fp-head.txt) equals the value the research doc gives for main. No script parses `8.` content (Claim 5).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `skills/dev-cycle/SKILL.md:1120-1139`, `skills/dev-cycle/SKILL.md:1313`, fcF2/fp-head.txt

---

## Claim 9: Rules clause: "not the merge of work already done, which the brief's `Policy:` line (step 8) and, at the merge, the self-merge floor and the never globs (step 7) decide"

**Location:** `skills/dev-cycle/SKILL.md:136-137`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `--merge` applies the floor and the never globs (`srules`) and that `Policy:` routes the brief; does not establish completeness: the `Paths:` allowlist, the N rules (which refuse the settings files under any policy) and, for a review brief, the owner's [1] also decide the merge.

`srules` applies floor then never globs (Claim 4 quote, `scripts/build-loop.sh:1709-1711`), and `check_line` runs it only for a self-merge (`[[ -n "$DENY" || -z "$sm" || "$p" == "$a" ]] || srules …`, `:1955`). Step 7's text itself does not name the never globs; it names "A refusal of the paths ('K of N changed paths refused', `deny` lines following)" (`skills/dev-cycle/SKILL.md:904-905`), so "(step 7)" points at the merge step, not at a sentence naming the globs. Omitting the N rules matters little to the clause's purpose (they are not the owner's test either).

**Legibility-target:** for-author
**Evidence:** `scripts/build-loop.sh:1696-1720`, `scripts/build-loop.sh:1950-1958`, `skills/dev-cycle/SKILL.md:897-917`

---

## Claim 10: "a loop's pick is still put to it where a merge entry names it, and a self-merged brief's pick is named under its `merged` line (step 7)"

**Location:** `skills/dev-cycle/SKILL.md:137-139`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's ready-marker paragraph; does not establish the fall-through case beyond its own words ("or its fall-through entry, as review"), which agrees.

"A review brief's merge entry names the pick in [1]'s cell and, if it needs the owner by the Rules' test, offers … **[4] merge with ALT** …; a self-merge brief's record and final message name it under its `merged` line (or its fall-through entry, as review)" (`skills/dev-cycle/SKILL.md:944-948`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `skills/dev-cycle/SKILL.md:938-949`

---

## Claim 11: Step 6 rider: "A brief step 7 merges this iteration is not moved in it: it reads `done` only on main, WT's copy still reads `Status: open`, and a `git mv` still staged when main is merged into WT makes that merge refuse. The next iteration's check moves it, in a worktree made from that main."

**Location:** `skills/dev-cycle/SKILL.md:786-789`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where step 7's merge lands, how WT is made, the next iteration's move, that no other step moves a merged brief, and the git refusal for a staged move; does not establish that a same-iteration move is impossible: a move committed before step 9's merge of main merges cleanly and the moved copy reads `done` (probe, second half), so the rule is a choice of the safe place, not the only working one.

Step 7 merges onto main from a gate checkout ("`git -C MAIN_WT worktree add --detach GT refs/heads/main`", `skills/dev-cycle/SKILL.md:899-900`). WT is made from MAIN at step 0.3 ("worktree add -b chore/dev-cycle-DATE-HHMM WT MAIN", `:421`). The next step 6 moves a brief `--check-brief` reads `done` (`:771-786`). The only other move is a drop (`:779-781`, `:1032-1033`). Probe (`fcF2/probe-out.txt`), with step 9's merge flags:

```
--- staged mv, merge:
error: Your local changes to the following files would be overwritten by merge:
  docs/working/briefs/closed/b.md
exit=2
--- commit then merge:
exit=0
Status: done
```
Note: the 2026-12-01 record shows a cycle did move a step-7-merged brief in the same iteration "in a second commit" after merging main (`docs/working/cycles/cycle-2026-12-01.md:618`), which the rider now rules out; no skill sentence instructs that.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `skills/dev-cycle/SKILL.md:416-428`, `skills/dev-cycle/SKILL.md:767-791`, `skills/dev-cycle/SKILL.md:897-903`, `skills/dev-cycle/SKILL.md:1345-1347`, fcF2/probe-out.txt

---

## Claim 12: The whole skill: no other sentence contradicts, duplicates with different wording or is made stale by the three new passages

**Location:** `skills/dev-cycle/SKILL.md` (whole; searched `by choice`, `Policy: review`, `needs the owner`, `git mv`, `closed/`, `(review:`)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers steps 6-9, the Rules and every hit of the six search terms; does not establish agreement with `docs/dev-cycle.md` on the settings files' route (Claim 3b) or with steps not read in full (0-5, 10).

Hits: `by choice` only at `:1103,1122`; `needs the owner` at `:124,128,945` (all consistent with the new clause); `git mv`/`closed/` at `:218-231,770-789,1081-1082,1464` (the slot rule "unless it is under `closed/` or `--check-brief` prints `done`", `:226`, keeps an unmoved merged brief out of the queue); `Policy: review` at `:1091`. Step 7's "drop closes the brief as step 6's check does" (`:1032-1033`) is a drop, not a merge, so the rider does not contradict it (paraphrased — no quote available because the claim is an absence of conflicting text across the file).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `skills/dev-cycle/SKILL.md:121-146`, `skills/dev-cycle/SKILL.md:212-234`, `skills/dev-cycle/SKILL.md:749-843`, `skills/dev-cycle/SKILL.md:845-1123`

---

## Claim 13: The bats case asserts each passage, fails if any is removed, and passes

**Location:** `test/scripts/build-loop-orchestrator.bats:542-566`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the run's result and that each passage has a whole-sentence `want` (step 8 loop, Rules `want "$r"`, step 6 `want "$(sect '### 6. Roadmap')"`) plus the block-position check; removal failures are reasoned from the assertions, not mutation-run.

`sect` is `awk -v h="$1" '$0 == h { on = 1; next } on && /^### / { exit } on' … | tr '\n' ' ' | tr -s ' '` (`test/scripts/build-loop-orchestrator.bats:24`), so wrapped lines and indentation collapse and each full sentence must be present; `want` is a substring match that prints `missing:` (`:544`). Run: `ok 1 SKILL.md bounds review by choice …` (fcF2/bats-out.txt).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/build-loop-orchestrator.bats:24`, `test/scripts/build-loop-orchestrator.bats:542-566`, fcF2/bats-out.txt

---

## Claim 14: FP-212 and FP-213 follow the schema, are unique, and use allowed categories

**Location:** `docs/failure-patterns.md:354-355`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the schema line, number uniqueness on the branch and absence on main, and the four categories' presence in the vocabulary tables; does not establish the fit of `overbroad-guard` (a judgement, rubric C5).

Schema: "- **FP-NNN** YYYY-MM-DD symptom:<keywords> cause:<category> fix:<category> ref:<…>" (`docs/failure-patterns.md:20`). Vocabulary rows: "`ordering`" (`:65`), "`overbroad-guard`" (`:68`), "`narrow-the-guard`" (`:93`), "`reorder`" (`:96`). `rg -o '\*\*FP-[0-9]+\*\*' | sort | uniq -d` prints nothing; main's copy has no FP-212/213 (paraphrased — no quote available because the claim is an absence of grep hits).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/failure-patterns.md:20`, `docs/failure-patterns.md:60-100`, `docs/failure-patterns.md:354-355`

---

## Claim 15: FP-212 symptom: "eight briefs review-by-choice for quota … or a later change to the owners files, and of the six merge entries that followed five held no decision and two reached the owner for no other cause"

**Location:** `docs/failure-patterns.md:354`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts against the hypothesis record and the briefs; does not establish the two "reach" reasons (override-log, lite-review), which the symptom omits but does not deny.

The dd record's table marks Q-464, Q-466, Q-468 "Only by accident", Q-465 and Q-467 "No", and Q-470 "it also holds a real pick" (`docs/working/dd-question-entry-beliefs.md:20-25`), plus Q-463 and Q-471 carrying the label (`:27`): eight briefs, six entries, five with no decision, two for no other cause.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/working/dd-question-entry-beliefs.md:11-27`, `docs/working/briefs/*.md` (`rg 'review by choice:'`)

---

## Claim 16: FP-213 symptom: "git mv of a brief merged in step 7 was staged before main was merged into the cycle worktree, so that merge refused and the moved copy still read status open"

**Location:** `docs/failure-patterns.md:355`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the signal in the idea log and brief; does not establish the event from the cycle record, which says the brief was moved "in a second commit" after merging main and does not record the refusal.

Idea log: "(signal: the 0546 merge of main refused over a staged `git mv`)" (`docs/working/idea-log.md:424`). The brief: "made that merge refuse and would have landed the brief as `Status: open`" (`docs/working/briefs/2026-12-15-bound-review-by-choice.md:23`). The 0546 record: "after merging main at eb75f60e in; the land brief moved to closed/ in a second commit" (`docs/working/cycles/cycle-2026-12-01.md:618`). "Still read status open" is true of the staged copy at the refused merge, but the landed copy was moved after the merge, so it is "would have", as the brief says.

**Legibility-target:** for-author
**Evidence:** `docs/working/idea-log.md:421-424`, `docs/working/cycles/cycle-2026-12-01.md:601-620`

---

## Claim 17: Research doc (the loop's own record), "The evidence behind the motive": two of six (Q-465, Q-467); answers file lines 9 and 11; "0 of 31" at line 345; eight reasons split six quota / five later change / two reach

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:21-24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited count and line; does not establish the classification of the fix-drift brief's "feeds a model move that constraint S7 leaves to the owner" as a later change (counted so to reach five).

Answers file: line 9 "Q-463..469: [1]", line 11 "Q-470: [1]" (`docs/human-author/answers-12-14-26.txt:9,11`). "across the window the owner's read changed the outcome of 0 of 31 merge entries" (`docs/working/research-2026-11-25-rerun-040-asks-research.md:345`). Reasons: six cite quota (remembered, permission, baseline, mod-gap, which-code-review, fix-drift), two reach (override-log "which every loop and pr-prep pass runs", lite-review "an access boundary") (paraphrased — no quote available because the eight sentences are in eight brief files listed under Evidence).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/human-author/answers-12-14-26.txt:9-11`, `docs/working/research-2026-11-25-rerun-040-asks-research.md:345`, `docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md:28`, `docs/working/briefs/closed/2026-12-15-fix-drift-replay.md:29`, `docs/working/briefs/closed/2026-12-15-lite-review-unparsed-rows.md:29`

---

## Claim 18: Research doc (loop's record), Invariants and Verification: fingerprint block bounds; `migrations.sh check` exit 0; fingerprints `brief e46e5dd05e85ad95`, `record 8e5db9c25b607a70`; existing pins; 206 of 206; 140 test files

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:29-31,240-249`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the values at HEAD; does not establish the "before" values on main (not re-run there) or that the new case failed on main's text first.

`conv_source brief`: `/^For each, write \`docs\/working\/briefs\// { s = 2 } … /line a loop.s merge changes\./ { e = 1; exit }` (`scripts/lib/migrations.sh:105`). Runs: check exit 0; fingerprint prints `brief e46e5dd05e85ad95`, `record 8e5db9c25b607a70`; suites 206 ok / 0 not ok; lint "140 test file(s) checked, no unstubbed network spawns." Pins at `test/scripts/build-loop-orchestrator.bats:516,537,1641`.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/lib/migrations.sh:77-110`, fcF2/migr-out.txt, fcF2/fp-head.txt, fcF2/suites.txt, fcF2/lint.txt

---

## Claim 19: Research doc (loop's record), Docs / Prior art: `rg -n -i 'by choice' docs/decisions` prints nothing; the sweep finds the new lines and one unrelated line at `plan-build-loop-handoff.md:73`; decision-log row 72 (D5)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:38,234-235`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two `rg` outputs at HEAD and that row 72 exists as the dev-cycle orchestrator decision; does not establish that row 72's text names "a per-project `Self-merge never:` line" (row read only in its opening).

`rg -n -i 'by choice' docs/decisions` printed nothing; the sweep printed `docs/working/plan-build-loop-handoff.md:73`, `skills/dev-cycle/SKILL.md:1103`, `:1122`. Row: "| 72 | 2026-10-14 | **The dev cycle is an orchestrator loop …" (`docs/decisions/log.md:95`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/decisions/log.md:95`, `docs/working/plan-build-loop-handoff.md:73`

---

## Claim 20: Research doc (loop's record), "For the dev cycle": the watch's `rg -n '^8\. briefs: .*review by choice'` lists the by-choice lines; the narrower `\(review by choice` finds 3 of 8; five as the last clause of a longer parenthesis

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:278`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts on the branch's `docs/working/cycles/cycle-2026-12-14.md`; does not establish the same on main's newer copy of that file.

The command matches 9 lines on that file: 8 by-choice briefs plus line 576, "None is review by choice.", which the doc's own reading rule counts as zero. `\(review by choice` occurs 3 times (lines 19, 98 and 466 hold the bare `(review by choice)`); lines 197-334 end a longer parenthesis "…; review by choice)" (`docs/working/cycles/cycle-2026-12-14.md:197`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:19,98,197,230,265,299,334,466,576`

---

## Claim 21: Research doc (loop's record), "What exists": "Step 7 says nothing about moving a brief it merges"; never-line costs; the by-choice sentence added 2026-12-01 (5be5d979)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:28-33`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the step 7 text and `docs/dev-cycle.md`'s never bullet; does not establish commit 5be5d979's content (not opened).

Step 7 moves only on a drop (`skills/dev-cycle/SKILL.md:1032-1033`), and the never bullet lists `skills/`, `guides/`, `patterns/`, `scripts/`, `test/`, `hooks/`, `install.sh` (`docs/dev-cycle.md:47-55`). But the "What exists" bullet on policy says `Policy: self-merge` needs paths "off the self-merge floor and the never globs, with a `Paths:` line" and says nothing of the N rules (compatible with Claim 3b's gap, not wrong as written). "WT's copy still reads `Status: open`" is unaffected.

**Legibility-target:** for-author
**Evidence:** `skills/dev-cycle/SKILL.md:1032-1033`, `docs/dev-cycle.md:44-58`

---

## Claim 22: Research doc (loop's record): "Step 9 commits before it merges main and has no step after that merge that stages a move"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:201`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 9's land steps 1-4 and the merge paragraph; does not establish that cycles keep to it (the 0546 record shows a second commit after a merge of main).

"Committing first leaves WT clean, so main can be merged in." (`skills/dev-cycle/SKILL.md:1347`); after a merge the remedy is "go back to 3", which stages nothing (`:1382-1383`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `skills/dev-cycle/SKILL.md:1335-1400`

---

## Claim 23: Review records (the loop's own): rubric rows `Fixed (14555a93)` describe that commit; Confirmed Good rows hold at HEAD; three override-log rows

**Location:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md`, `docs/reviews/override-log.md:1132-1134`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers A1-A5, C1, C2, C4, C7 against the HEAD text and the three appended rows; the Confirmed Good rows' line numbers are for 83802212 (the rubric's `Commit:` line), not HEAD.

The fixes are present (Claims 3a, 9, 10, 11, 15, 20). Confirmed Good row 1 quotes "a `git mv` staged when that merge runs makes it refuse" (`SKILL.md:786`), text that no longer exists; HEAD has "a `git mv` still staged when main is merged into WT makes that merge refuse" (`skills/dev-cycle/SKILL.md:788-789`), same substance. Row 5's `:928-929` is now `:930-931`; row 6's `:222-224` is now `:224-226`. A1's fix note "names the files the floor refuses" is true, but the rubric does not catch Claim 3b. Override rows: C3, C5, C6, each Won't-Fix with a reason, and C6 with a revisit trigger (`docs/reviews/override-log.md:1132-1134`).

**Legibility-target:** for-author
**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md` (A1-A5, C1-C7, Confirmed Good), `docs/reviews/override-log.md:1132-1134`

---

## Claim 24: Commit messages on the branch (e.g. 14555a93 "Tests: the eight affected suites, 206 of 206; migrations check exit 0. Size: 60 code lines"; 1163216d "truthrule … refuses the four kinds of file the step 8 text names"; 061dd9be "Both passages sit outside the blocks the brief and record conventions are fingerprinted from")

**Location:** `git log refs/heads/main..HEAD`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the test, fingerprint and truthrule claims (re-run or read: true at HEAD); does not establish the "60 code lines" size (pr-prep's own counting rule not re-run) or e808eecc's one-sentence miscount (known, C3, not re-checked).

206/206 and migrations exit 0 reproduce at HEAD (fcF2/suites.txt, fcF2/migr-out.txt); the fingerprint block is untouched (`record`, `brief` values unchanged, Claim 18); `truthrule` refuses the four kinds (Claim 3a). The size figure depends on pr-prep step 1a's counting rule, which this pass did not run, so the compound stays Unverifiable on that atom alone.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** fcF2/suites.txt, fcF2/migr-out.txt, fcF2/fp-head.txt, `scripts/lib/dev-cycle-read.sh:1009-1018`

---

## Claims Requiring Attention

### Incorrect
- **Claim 3b** (`skills/dev-cycle/SKILL.md:1113`): "so that unit comes as a merge entry of its own" does not hold for `docs/constraints.md` and `docs/dev-cycle.md`. The N rules deny both under either policy and under `--approved` (`scripts/build-loop.sh:1645-1649`), so such a unit is filed as `stopped` and can never land through the gate (`docs/dev-cycle.md` says the same). It holds for an instruction file and `docs/decisions/`. Fix: say the unit "reaches the owner as an entry of its own (a merge entry; for `docs/constraints.md` and `docs/dev-cycle.md`, which the gate never lands, a stopped one)", or similar. The bats pin at `test/scripts/build-loop-orchestrator.bats:551` quotes the sentence and moves with it.

### Stale
- none

### Mostly Accurate
- **Claim 4** (`skills/dev-cycle/SKILL.md:1114-1116`): "off the floor and off that line self-merges" leaves out the `Paths:` listing that `srules` also requires (implied by step 8's policy rule).
- **Claim 9** (`skills/dev-cycle/SKILL.md:136-137`): the clause's list of what decides a merge omits the `Paths:` allowlist and the N rules, and step 7 never names the never globs itself.
- **Claim 16** (`docs/failure-patterns.md:355`): "the moved copy still read status open" is the brief's "would have landed … open"; the 0546 record shows the brief moved after main was merged, in a second commit.
- **Claim 21** (research doc `:28-33`): accurate, but its policy summary shares Claim 3b's omission of the N rules.
- **Claim 23** (rubric): the Confirmed Good rows cite 83802212 line numbers and one quotes replaced text. A1's fix is real but did not catch Claim 3b.

### Unverifiable
- **Claim 24** (commit 14555a93): the "60 code lines" size needs pr-prep step 1a's counting rule run at 14555a93.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim the diff makes (skill prose, test title and comments, failure-pattern entries, research doc, review records, commit messages) has a verdict backed by the code or text that actually exercises it, and any sentence elsewhere in the skill that the new sentences contradict is reported.
- Answered: yes, with the commit-message size figure left Unverifiable
- Out of scope: the research doc's design reasoning (candidate pruning, stress tests: opinion, not checkable); e808eecc's "one sentence" (brief says skip); main's newer copy of `cycle-2026-12-14.md`.
- Escalate: Claim 3b (one Incorrect clause in step 8; text-only fix plus its bats pin). Processes still running under this uid that show in `ps` (a `git-exec-state.bats` run and a second 8-suite `bats` run under `timeout 580`) were started by other sessions, not by this replicate, and were left alone. All of this replicate's runs had exited before the report.
- Decisions I made: I treated "a host-run file is the next case" as covering the Rules' "their host", so the list is complete. I read Claim 4 in step 8's context, which already requires the `Paths:` line, and rated it Mostly accurate rather than Incorrect.
