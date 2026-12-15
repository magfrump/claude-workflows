Commit: 2ffecdd9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-bound-review-by-choice (branch `fix/bound-review-by-choice`)
**Scope:** full branch, `git diff refs/heads/main...HEAD` at 2ffecdd9 (skill text, one bats case, FP-212/213, the research doc, the loop's review records, 13 commit messages)
**Checked:** 2026-12-15
**Total claims checked:** 24
**Summary:** 22 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Replicate fc31. `docs/reviews/hallucination-patterns.md` exists and was consulted; no claim below matches a logged pattern (no symbol, flag or API is claimed that does not exist). Executed evidence is captured under `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fc31/` (abbreviated `FC31/` below). Every probe ran under `timeout` and exited by itself; nothing is left running.

---

## Claim 1: FP-212 "dev-cycle marked eight briefs review by choice for quota ..., a later change to the owner's files or what the change reaches, and of the six merge entries that followed five held no decision and two reached the owner for no other cause"

**Location:** `docs/failure-patterns.md:354`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts (8 briefs, 6 entries, 5 with no decision, 2 for no other cause), the reason classes and the schema (unique number, `cause:`/`fix:` from the file's table); does not establish the eight briefs' reason sentences one by one (read through the dd record's E1, not each brief).

The source table: `docs/working/dd-question-entry-beliefs.md:20` "| Q-470 | ... | Yes, by gate; it also holds a real pick (which model) |", `:21-23` Q-464/466/468 "Only by accident ... which the floor refuses", `:24-25` Q-465/Q-467 "No: the branch holds only its own research doc and reviews". E1 (`:52`): "Six of the eight by-choice briefs cite quota ... Five cite a later change to the owner's files ... Two cite bl[ast radius]". Categories exist: `docs/failure-patterns.md` cause table "| 8 | `overbroad-guard` |", fix table "| 12 | `narrow-the-guard` |". `rg -n 'FP-21[23]'` gives one line each (paraphrased — no quote available because claim covers absence of a duplicate number).

**Evidence:** `docs/failure-patterns.md:354`, `docs/working/dd-question-entry-beliefs.md:14-25,52`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: FP-213 "git mv of a brief merged in step 7 was staged before main was merged into the cycle worktree, so that merge refused while the staged copy still read status open"

**Location:** `docs/failure-patterns.md:355`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the incident's existence and the git mechanism; does not establish the 0546 iteration's exact command order beyond what its record and the idea log say. The date field is the date recorded (schema: "Date the pattern was recorded"), not the 2026-12-02 incident date.

Incident: `docs/working/idea-log.md:424` "Move a brief merged in step 7 only after merging main into WT (signal: the 0546 merge of main refused over a staged `git mv`)"; the 0546 record (`docs/working/cycles/cycle-2026-12-01.md`, block at :601) says in its `7.` line "brief moved to closed/" and in its `9.` line "after merging main at eb75f60e in; the land brief moved to closed/ in a second commit". Mechanism: see Claim 12 (probe case A exit 2). `cause:ordering`, `fix:reorder` are in the file's tables ("| 10 | `ordering` |", "| 8 | `reorder` |").

**Evidence:** `docs/failure-patterns.md:355`, `docs/working/idea-log.md:424`, `docs/working/cycles/cycle-2026-12-01.md:601-620`, `FC31/probe-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: Research doc, evidence: two of six entries (Q-465, Q-467) existed for no cause but the label; the owner answered all six [1] on answers-file lines 9 and 11; "0 of 31" at line 345 of the earlier research doc

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:37,39` (the loop's own record)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the split, the answers-file lines and the quoted 0-of-31; does not re-derive the 31-entry count in the 2026-11-25 doc.

`docs/human-author/answers-12-14-26.txt:9` "Q-463..469: [1]", `:11` "Q-470: [1]". `docs/working/research-2026-11-25-rerun-040-asks-research.md:345` "across the window the owner's read changed the outcome of 0 of 31 merge entries". The split is the dd table quoted in Claim 1.

**Evidence:** `docs/human-author/answers-12-14-26.txt:9,11`, `docs/working/research-2026-11-25-rerun-040-asks-research.md:345`, `docs/working/dd-question-entry-beliefs.md:20-25`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: Research doc, What exists: "The 2026-12-14 records wrote a by-choice brief as "(review by choice)" with no reason."

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:32` (the loop's own record)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the form of the eight by-choice mentions in `cycle-2026-12-14.md`; does not establish anything about other days' records.

"With no reason" holds for all eight, but only three use the bare parenthesis (`cycle-2026-12-14.md:19,98,466` "... (review by choice); queue"); five write it as the last clause of a longer one (e.g. `:197` "(roadmap Now "probe the mod gap", triage A1; review by choice)"). The same doc's watch paragraph says exactly this ("finds 3 of the 8 ... the other five were written as the last clause of a longer parenthesis"), so the two sentences of one record differ. Precise version: "as "(review by choice)" or "...; review by choice)", with no reason". Low impact: the watch, which a cycle acts on, is the accurate one.

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:19,98,197,230,265,299,334,466`, `docs/working/research-2026-12-15-bound-review-by-choice.md:294`
**Legibility-target:** for-author

---

## Claim 5: Research doc: policy rule summary, `nrules` refuses the cycle's own files, `docs/dev-cycle.md`, `docs/constraints.md` on every merge; the never line holds only `workflows/` with the listed accepted costs; `~/.claude/skills` resolves to `/opt/claude-workflows/skills`

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:30-31,59` (the loop's own record)
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the named rules and settings at HEAD; does not establish every refusal `--merge` makes (it has others, e.g. path form and modes).

`scripts/build-loop.sh:1650-1653` "cycle|settings) DENY="one of the dev cycle's own files" ;; user) DENY="the user's constraints doc ..."" (excerpt ends :1653; enclosing nrules() continues to :1658 — read). `docs/dev-cycle.md:11` "Self-merge never: workflows/"; `:47` "(Q-149 [2], 2026-10-17: you chose not to have most merging wait on you)"; `:50-55` name `skills/`, `guides/`, `patterns/`, `scripts/`, `test/`, `hooks/`, `install.sh`. `readlink -f /home/node/.claude/skills` printed `/opt/claude-workflows/skills`.

**Evidence:** `scripts/build-loop.sh:1630-1658`, `docs/dev-cycle.md:7-11,44-56`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: Research doc, Invariants and Verification: fingerprints unchanged and `bash scripts/lib/migrations.sh check` exits 0 (brief `e46e5dd05e85ad95`, record `8e5db9c25b607a70`)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:44,257` (the loop's own record)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's check and fingerprints; does not re-run main's fingerprint (the check compares against the registry).

Command `timeout 120 bash scripts/lib/migrations.sh check`, cwd the worktree, 2026-12-15T07:22:01Z, exit 0; `fingerprint` exit 0 printed `brief e46e5dd05e85ad95`, `record 8e5db9c25b607a70`.

**Evidence:** `FC31/migr-check.txt`, `FC31/migr-fp.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: Research doc, Verification: eight suites, 206 of 206; hermeticity-lint, 140 files, no unstubbed spawns

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:256,258,265` (the loop's own record)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the eight named suites and the lint at HEAD; does not establish a confined run (the doc itself says confine-tests refused) or the full suite.

`timeout 580 scripts/run-tests.sh --jobs 4 <the eight files>`, cwd the worktree, 07:22:25Z, exit 0: 206 `ok`, 0 `not ok`. `timeout 120 scripts/hermeticity-lint --root .` exit 0: "140 test file(s) checked, no unstubbed network spawns."

**Evidence:** `FC31/suites.txt`, `FC31/herm.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: Research doc: `docs/decisions/` holds no "by choice"; the docs sweep prints the new paragraph's lines and one unrelated line at `plan-build-loop-handoff.md:73`

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:53,249-250` (the loop's own record)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two `rg` commands as written; does not search outside the paths they name.

`rg -n -i 'by choice' docs/decisions` exit 1, no output. The sweep printed `docs/working/plan-build-loop-handoff.md:73`, `skills/dev-cycle/SKILL.md:1103`, `:1120` only. Decision-log row 72 exists (`docs/decisions/log.md:95` "| 72 | 2026-10-14 | **The dev cycle is an orchestrator loop ...").

**Evidence:** `docs/decisions/log.md:95`, command output (paraphrased — no quote available because claim covers absence of matches)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: Research doc, watch: `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/` prints nine lines, all of `cycle-2026-12-14.md`; the narrower `\(review by choice` finds 3 of 8

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:294` (the loop's own record)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at HEAD; does not establish the watch's later behaviour. Of the nine lines one is `:576` "None is review by choice", which the doc's counting rule scores zero.

`rg -c` printed only `docs/working/cycles/cycle-2026-12-14.md:9`. The three bare forms are at `:19,98,466` (Claim 4).

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:19,98,197,230,265,299,334,466,576`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: Research doc, design note: "Step 9 commits before it merges main and has no step after that merge that stages a move"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:203` (the loop's own record)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill's documented order; does not establish what an improvising orchestrator does (the 0546 iteration moved the brief anyway).

`skills/dev-cycle/SKILL.md:1344-1346` "2. Commit the index as staged ... Committing first leaves WT clean, so main can be merged in." Main is merged in only on `refuse HEAD` at land steps 3 and 4 (`:1382`, `:1389`), then "go back to 3", which stages nothing. The only other merge into WT is step 0.3's of the session's own earlier commit (`:423-425`).

**Evidence:** `skills/dev-cycle/SKILL.md:1334-1399,420-426`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: Rules clause: "The test governs asking before an act ..., not the merge of work already done: the brief's policy (step 8) and `--merge` (step 7) decide whether that waits for them; a loop's pick is still put to it where a merge entry names it, and a self-merged brief's pick is named under its `merged` line (step 7)."

**Location:** `skills/dev-cycle/SKILL.md:134-139`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each half against steps 7 and 8; does not establish that nothing outside the skill (e.g. the owner editing `Self-merge never:` or the repo's `Build-loop policy:` line) changes the outcome. Those feed the brief's policy (step 8 reads `--settings`) and `--merge`, so the clause omits no separate decider.

Step 8 sets the policy (`:1087-1091` "`Policy: self-merge` only when `--settings` prints `policy self-merge set` and every path ... is off the self-merge floor and the never globs"). Step 7: a self-merge brief goes through `--merge`, whose path refusal "falls through to review: a merge entry" (`:903-906`); a review brief always gets a merge entry (`:918-933`). Pick: "A review brief's merge entry names the pick in [1]'s cell and, if it needs the owner by the Rules' test, offers ... **[4] merge with ALT** ...; a self-merge brief's record and final message name it under its `merged` line (or its fall-through entry, as review)" (`:944-948`). The fall-through case is covered by "where a merge entry names it". The clause also agrees with step 6's use of the test before building (`:825-826`).

**Evidence:** `skills/dev-cycle/SKILL.md:121-146,825-826,897-948,1087-1091`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: Step 6 rider: "A brief step 7 merges this iteration is not moved in it: it reads `done` only on main, WT's copy still reads `Status: open`, and a `git mv` still staged when main is merged into WT makes that merge refuse. The next iteration's check moves it, in a worktree made from that main."

**Location:** `skills/dev-cycle/SKILL.md:786-789`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where the merge lands, WT's base, the next iteration's move and the git refusal with step 9's flags. It does not establish that the hazard arises in the documented order. In step 9's order the move would already be committed when main is merged, and then the merge succeeds and the moved brief reads `Status: done` (probe case B). Step 6 also runs before step 7, so step 6's own check never sees a brief merged in the same iteration as `done`. The rider therefore guards against an improvised move, which is what 0546 did, and is not a rule another step breaks.

- Step 7's self-merge lands on main from a gate checkout (`:899-900` "`git -C MAIN_WT worktree add --detach GT refs/heads/main`"). WT is made from MAIN at step 0.3, before step 7 (`:420-421` "`worktree add -b chore/dev-cycle-DATE-HHMM WT MAIN`"). So WT's copy still reads open.
- `--check-brief` reads main (`skills/dev-cycle/SKILL.md:219-220` "which reads its `Status:` line on the default branch"; `scripts/lib/dev-cycle-read.sh:485` `e="$(main_entry "$a")"`). Step 6's In flight check moves a `done` brief (`:771`, `:782` "`git mv` the brief there"). So the next iteration, whose WT comes from the main that holds the merge, moves it.
- No step moves a merged brief in the same iteration. Step 7 closes a brief only on `drop` (`:1033`, `:1038`), and `rg 'closed/'` finds no move in step 7.
- Probe: `timeout 60 bash probe.sh "$PWD/probe-repo"`, cwd `FC31/`, 2026-12-15T07:21:36Z, script exit 0, git 2.39.5, using step 9's merge (`-c rerere.enabled=false -c commit.gpgSign=false merge --no-edit --no-ff --no-verify -q refs/heads/main`). Case A, rename staged: "error: Your local changes to the following files would be overwritten by merge: docs/working/briefs/closed/b.md", exit=2. Case B, rename committed first: exit=0, `closed/b.md` reads "Status: done".

**Evidence:** `skills/dev-cycle/SKILL.md:420-421,767-791,899-901,1033-1038,1344-1346`, `scripts/lib/dev-cycle-read.sh:474-500`, `FC31/probe.sh`, `FC31/probe-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: Step 8 (a): quota "is spent before the entry is filed, so no answer to the entry can stop it"

**Location:** `skills/dev-cycle/SKILL.md:1108-1109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the run already spent. It does not cover a [3] answer, which re-dispatches the loop and starts a new spend (`:1038` "`done` re-dispatches it"). The sentence's "it" is the spend already made.

A merge entry is filed only when the loop is ready (`:918` "**ready**, review: `--check BRIEF --expect TIP`. On `ok`, one merge entry"), so the loop has already run.

**Evidence:** `skills/dev-cycle/SKILL.md:918-933,1034-1041`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: Step 8 (b): "a spend that needs the owner is asked before the brief is written, by the Rules' "One decision per entry""

**Location:** `skills/dev-cycle/SKILL.md:1109-1110`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Rules' test plus step 8's hold rule; does not establish that a cycle applies it.

Rules `:128-130` "An item needs the owner when acting on it would ... spend their time or quota". The new clause `:134-135` says "The test governs asking before an act (a spend ...)". Step 8 `:1059`, `:1066-1067`: "Take the Now items whose first step needs no open choice ... a call any step produces is filed this iteration".

**Evidence:** `skills/dev-cycle/SKILL.md:121-139,1059-1068`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: Step 8 (c): "a finding that may later lead to a change in what is theirs (the later unit that makes that change has its own policy line, from the rules above)"

**Location:** `skills/dev-cycle/SKILL.md:1110-1112`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the literal claim, that every brief gets a policy line from step 8's rules. It does not establish that such a later unit waits for the owner. Of the Rules' list of what is theirs, instruction files, `docs/constraints.md`, `docs/decisions/` and `docs/dev-cycle.md` are on the floor (`scripts/lib/dev-cycle-read.sh:1012-1017`). "Their host" files (`devcontainer-config/install.sh`, `hooks/`) are not, and can self-merge (`docs/dev-cycle.md:50-55`). The text no longer claims otherwise.

`:1086-1091` "the policy lines `--status` reads: `Policy: self-merge` only when ... else `Policy: review`".

**Evidence:** `skills/dev-cycle/SKILL.md:128-131,1086-1091`, `scripts/lib/dev-cycle-read.sh:1009-1018`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: Step 8 (d): "beyond the floor, the owner's `Self-merge never:` line says which kinds of path wait for them, and a glob to add there, for a file that runs on their host or for any other kind, is its own question"

**Location:** `skills/dev-cycle/SKILL.md:1112-1115`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reader of the line and the line's role; does not establish what the owner would answer. "Wait for them" is true only for a brief with a self-merge policy: under `Build-loop policy: review` every brief waits.

`scripts/build-loop.sh:1708-1711` "for i in "${!NEVER_RES[@]}"; do [[ ! "$3" =~ ${NEVER_RES[$i]} ]] || { DENY="matched by ${NEVER[$i]} in the Self-merge never: line of docs/dev-cycle.md"; ..." (excerpt ends :1711; enclosing srules() continues to :1720 — read). The line is read from main through `--settings` (`docs/dev-cycle.md:13-15`). `docs/dev-cycle.md` is itself on the floor and refused on every merge (Claim 5), and the Rules list it as the owner's (`:130`), so changing it is the owner's call.

**Evidence:** `scripts/build-loop.sh:1219-1236,1700-1720`, `docs/dev-cycle.md:11-18,44-56`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: Step 8 (e): "A path the floor or a never glob refuses is not a choice: that brief is review without the sentence, and the record's `8.` line gives the path or the rule that refuses it, as `(review: REASON)`"

**Location:** `skills/dev-cycle/SKILL.md:1115-1117`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with step 8's policy rule, step 9's template, existing records, and the absence of any parser. Does not establish a form for a brief that is review because the repo's policy is review (rubric C9, declined).

The policy rule puts such a brief on review (`:1088-1091`, Claim 15). The template's `8.` line is unchanged (`:1312`; pinned whole at `test/scripts/build-loop-orchestrator.bats:800,1642`). Existing records already use `(review: ...)`: `rg -c '\(review: ' docs/working/cycles/` hits 2026-10-31, 11-11, 11-20, 12-02 and 12-03. Nothing parses the content of an `8.` line: `rg 'review by choice|8\\?\. briefs|\(review:' scripts test` finds only the pins and the `'8. briefs: none'` fixture at `:1032`.

**Evidence:** `skills/dev-cycle/SKILL.md:1088-1091,1312`, `test/scripts/build-loop-orchestrator.bats:800,1032,1642`, command output (paraphrased — no quote available because claim covers absence of a parser)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: Step 8 (f) and (g): "A merge entry costs the owner a read and holds finished work until they answer"; "**[2] drop** and **[3] changes needed**"

**Location:** `skills/dev-cycle/SKILL.md:1106,1117-1118`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's merge entry; does not establish the owner's reading cost.

`:930-931` "Options **[1] merge**, **[2] drop**, **[3] changes needed** (the answer's note goes back to the loop)". `:1028` "`open`: wait". Only `keep` runs `--merge --approved` (`:1034`).

**Evidence:** `skills/dev-cycle/SKILL.md:918-933,1028-1041`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: Step 8 (h): the `(review by choice: REASON)` form in a parenthesis of its own, inside the `briefs:` text

**Location:** `skills/dev-cycle/SKILL.md:1118-1122`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the template, the riders rule (`:1134-1136` "the record's `8.` line names it and the test it failed beside the brief, inside its `briefs:` text") and the absence of readers (Claim 17). Does not establish where the form sits relative to a rider note (rubric C10, declined).

The template's `briefs: <written this iteration, or none>` has free text, and the prose rule follows the riders rule's pattern.

**Evidence:** `skills/dev-cycle/SKILL.md:1118-1122,1134-1138,1312`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: Whole-skill consistency: no other sentence is contradicted, duplicated with other wording, or left stale by the three passages

**Location:** `skills/dev-cycle/SKILL.md` (Rules :20-157; steps 6-9 :749-1399)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers steps 6, 7, 8 and 9 and the Rules, read in full, and `rg` for `by choice|Policy: review|needs the owner|git mv|closed/|\(review:` over the whole file. Does not establish consistency with other skills or workflows beyond the research doc's sweep (Claim 8).

The hits outside the new passages are `:124`, `:128` (the test itself), `:218-231` (briefs move to `closed/`; a `done` brief holds no slot, which agrees with leaving a merged brief unmoved), `:782-785` (the step 6 move), `:945` (step 7's pick test, which agrees with the new Rules clause), `:1081-1091` and `:1463` (paraphrased — no quote available because claim covers absence of a contradiction across many lines). Step 7 never tells the cycle to move a merged brief. Step 9 merges main only after its commit. The Rules' "Attention is the budget" (`:109-112`) agrees with the self-merge default.

**Evidence:** `skills/dev-cycle/SKILL.md:109-157,212-235,749-1140,1334-1399`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: Bats case "SKILL.md bounds review by choice ..." asserts what its title and comments say, passes, and fails if any of the three passages is removed

**Location:** `test/scripts/build-loop-orchestrator.bats:542-566`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The pass is executed. That each removal fails is read statically and was not mutation-run by this replicate: every `want` is an exact substring match with `|| return 1`, and the bullet extraction stops at the next column-0 `- **`. Does not establish that the cycle obeys the text.

`timeout 300 bats --filter 'bounds review by choice' test/scripts/build-loop-orchestrator.bats`, cwd the worktree, 07:21:39Z, exit 0, "ok 1". `sect` (`:24`) takes a heading to the next `### `, and step 6's section stops at `### 7. Collect`. The step 8 loop runs `want "$a" "$f" || return 1` for each of the eight phrases. The block-order check compares line numbers: by-choice text below "line a loop's merge changes.". The Rules check uses the awk bullet extraction. The step 6 check is one exact sentence pair.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:24,542-566`, `FC31/bats-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: Rubric rows marked `Fixed (14555a93)` / `Fixed (bc05643f)` describe those commits, and the Confirmed Good rows hold at HEAD

**Location:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md` (the loop's own record)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill-text rows of A6-A10 and C8 against `git diff bc05643f~1 bc05643f`, the rest by each commit's stat and message, and each Confirmed Good row's cited lines at HEAD. Does not re-check pass 1's line-level diffs hunk by hunk.

bc05643f's skill diff swaps "(the entry is filed after the spend and authorizes nothing" for "(it is spent before the entry is filed, so no answer to the entry can stop it" (A10). It removes "so that unit comes as a merge entry of its own, and a host-run file is the next case" (A6, A7) and "a path off the floor and off that line self-merges" (A8). It replaces "the brief's `Policy:` line (step 8) and, at the merge, the self-merge floor and the never globs (step 7) decide" with "the brief's policy (step 8) and `--merge` (step 7) decide whether that waits for them" (A9), and "names the path" with "gives the path or the rule that refuses it" (C8). Confirmed Good rows match HEAD: `:788` rider quote, `:930-931` options, `:225-226` slot rule, `dev-cycle-read.sh:1012-1017`, bats `:542,800,1032,1642`, fingerprints (Claim 6), and the git probe (Claim 12).

**Evidence:** `git show bc05643f`, `git show --stat 14555a93`, `skills/dev-cycle/SKILL.md:225-226,788,930-931`, `scripts/lib/dev-cycle-read.sh:1012-1017`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: The five appended override-log rows, including "about 590 tokens (2,372 bytes after the pass 2 fixes)"

**Location:** `docs/reviews/override-log.md:1132-1136` (the loop's own record)
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each row matches its rubric row (C3, C5, C6/C12, C9, C10) and the byte figure. Does not check the token conversion beyond about 4 bytes a token.

`wc -c` on `SKILL.md`: main 116734, HEAD 119106, a difference of 2372. Each row's finding and disposition match the rubric's Consider table (paraphrased — no quote available because the comparison spans five rows in two files, quoted in full in the rubric read above).

**Evidence:** `docs/reviews/override-log.md:1132-1136`, `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md` Consider rows C3, C5, C6, C9, C10, C12
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: Commit messages (13 commits, main..2ffecdd9)

**Location:** `git log refs/heads/main..HEAD`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Verified are 14555a93's and bc05643f's lists of what they changed (Claim 22), 93002660's and 1163216d's row dispositions, the repeated "206 of 206", "migrations check exit 0" and "hermeticity-lint exit 0" (re-run, Claims 6-7), and 83802212's "two lines of the answers file" (Claim 3). The rest is unverifiable here: the "Size: N code lines against main" figures (pr-prep's counting rule was not re-run), the subagent token totals in 2ffecdd9 (task notices are not in the repo), and the fix-drift lite-check exits in 1163216d/93002660 (not re-run). e808eecc's "one sentence" was skipped per brief (rubric C3).

Paraphrased — no quote available because the claim spans thirteen commit bodies; the checked parts are quoted in the claims cited.

**Evidence:** `git log refs/heads/main..HEAD --format='%h %s%n%b'`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-15-bound-review-by-choice.md:32`): says the 2026-12-14 records wrote by-choice briefs as "(review by choice)". Only 3 of 8 did; 5 wrote "...; review by choice)". The same doc's watch paragraph (`:294`) has it right. This is the loop's own record.

### Unverifiable
- **Claim 24** (commit messages): the size counts, the token totals and the fix-drift exits would need pr-prep's size count, the task notices and a re-run of the lite check.

Advisory note (not a finding; Claim 12's scope): the rider's git mechanism is real, but under step 9's documented order (commit, then merge main) a move would already be committed, and the merge then succeeds with the brief reading `done` (probe case B). The rider guards against an improvised move like 0546's, not against another step's text. Rubric A3 already recorded this, and the current wording claims nothing false.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim the diff makes (skill prose, test title and comments, failure-pattern entries, research doc, review records, commit messages) has a verdict backed by the code or text that actually exercises it, and any sentence elsewhere in the skill that the new sentences contradict is reported.
- Answered: yes. No contradiction found; one Mostly accurate claim, in the loop's own research doc.
- Out of scope: e808eecc's "one sentence" (per brief); the rubric's own `Commit:`/Scope lines (per brief); re-deriving the 2026-11-25 doc's 31-entry count.
- Escalate: nothing
- Decisions I made: the remove-each-passage check on the bats case was read statically, not mutation-run (each `want` is an exact substring with `|| return 1`); the research doc's size and token figures were left Unverifiable, not re-counted.
