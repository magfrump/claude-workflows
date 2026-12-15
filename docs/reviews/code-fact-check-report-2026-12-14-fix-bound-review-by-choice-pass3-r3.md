Commit: 2ffecdd9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-bound-review-by-choice (branch `fix/bound-review-by-choice`)
**Scope:** full branch, `git diff refs/heads/main...HEAD` (skill prose, bats case, FP-212/FP-213, research doc, review records, commit messages)
**Checked:** 2026-12-15
**Total claims checked:** 28
**Summary:** 25 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Execution logs (all in `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fc33/`): `probe-output.txt` (staged `git mv` probe), `bats-output.txt` (filtered case), `bats-full.txt` (whole orchestrator suite), `migrations-output.txt`. Hallucination log read; the only near pattern is "test tallies in commit/research text" (FP log lines 28, 30), checked under Claim 22: the tally holds.

---

## Claim 1: "The test governs asking before an act (a spend, an edit to what is theirs), while an answer can still stop it, not the merge of work already done: the brief's policy (step 8) and `--merge` (step 7) decide whether that waits for them"

**Location:** `skills/dev-cycle/SKILL.md:134-137`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what decides whether a finished unit's merge waits for the owner (brief `Policy:` set in step 8 from `--settings` + floor + never globs; `--merge`'s refusals in step 7 falling through to a merge entry or `stopped`); does not establish that "their host" in the Rules' list is defined for repo files run on the host (pre-existing term, acknowledged by rubric A7).

Step 8 sets the policy: "`Policy: self-merge` only when `--settings` prints `policy self-merge set` and every path the work needs is off the self-merge floor and the never globs" (`SKILL.md:1088-1089`). Step 7: "A refusal of the paths ... falls through to review: a merge entry ... (a deny from a rule every merge applies refuses again under `--approved`, and is then filed as `stopped`)" (`SKILL.md:904-906`). `--merge`'s every-merge rules: `cycle|settings) DENY="one of the dev cycle's own files"` / `user) DENY="the user's constraints doc..."` (`scripts/build-loop.sh:1645-1647`). Repo-level policy is folded into the brief's line at writing time, so nothing else outside these two decides whether the merge waits (paraphrased — no quote available because the claim covers absence: no other step of the skill gates a ready unit's merge, per a read of step 7 `:845-1055` in full).

**Evidence:** `skills/dev-cycle/SKILL.md:134-137`, `:897-933`, `:1086-1091`; `scripts/build-loop.sh:1611-1657`

---

## Claim 2: "a loop's pick is still put to it where a merge entry names it, and a self-merged brief's pick is named under its `merged` line (step 7)"

**Location:** `skills/dev-cycle/SKILL.md:137-139`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's two routes for a Path C pick; does not establish what happens to a pick on a self-merge that falls through to review beyond step 7's parenthesis "(or its fall-through entry, as review)".

`SKILL.md:944-948`: "A review brief's merge entry names the pick in [1]'s cell and, if it needs the owner by the Rules' test, offers ... **[4] merge with ALT** ...; a self-merge brief's record and final message name it under its `merged` line (or its fall-through entry, as review)."

**Evidence:** `skills/dev-cycle/SKILL.md:938-949`

---

## Claim 3: "a `git mv` still staged when main is merged into WT makes that merge refuse"

**Location:** `skills/dev-cycle/SKILL.md:788-789`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's behaviour with step 9's exact merge flags on a staged rename whose source main modified; does not establish that any documented step stages a move before such a merge (none does: Claim 25).

Command (cwd `.../fc33/probe`, 2026-12-15T07:21:12Z): scratch repo, brief `Status: open` on main; worktree WT from main; main commits `Status: done`; in WT `git mv docs/working/briefs/x.md docs/working/briefs/closed/x.md`, then `git -c rerere.enabled=false -c commit.gpgSign=false merge --no-edit --no-ff --no-verify -q refs/heads/main` (step 9's flags, `SKILL.md:1397-1398`). Output: "error: Your local changes to the following files would be overwritten by merge: docs/working/briefs/closed/x.md ... Merge with strategy ort failed." exit=2. Case B (rename committed first): exit=0, `closed/x.md` reads `Status: done`.

**Evidence:** `skills/dev-cycle/SKILL.md:1397-1399`; `.../fc33/probe-output.txt`

---

## Claim 4: "it reads `done` only on main, WT's copy still reads `Status: open` ... The next iteration's check moves it, in a worktree made from that main."

**Location:** `skills/dev-cycle/SKILL.md:786-789`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where step 7 merges land, how WT is made, and that next iteration's step 6 moves a `done` brief; does not establish behaviour if a cycle re-runs `--check-brief` after step 7 within one iteration (step 6 runs before step 7, so in documented order it never sees a same-iteration `done`).

WT: "`git -C MAIN_WT worktree add -b chore/dev-cycle-DATE-HHMM WT MAIN`" (`SKILL.md:420-421`), MAIN being the iteration's starting commit. Step 7 merges from GT, "`git -C MAIN_WT worktree add --detach GT refs/heads/main`" (`:899-900`), i.e. onto main, not WT. `--check-brief` "reads its `Status:` line on the default branch" (`:219-220`). Next iteration step 6: "`--check-brief` prints `done` ... → Done ... `git mv` the brief there" (`:771-782`). A merged unmoved brief holds no slot: "unless it is under `closed/` or `--check-brief` prints `done`" (`:225-226`).

**Evidence:** `skills/dev-cycle/SKILL.md:218-226`, `:420-422`, `:767-791`, `:897-903`

---

## Claim 5: "a real choice of theirs ... the sentence naming the choice and which of **[2] drop** and **[3] changes needed** it could end in"

**Location:** `skills/dev-cycle/SKILL.md:1103-1107`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers option numbers and labels; does not establish that a cycle can tell a "real choice" apart (a judgment no script reads).

`SKILL.md:930-931`: "Options **[1] merge**, **[2] drop**, **[3] changes needed** (the answer's note goes back to the loop), and [4] for a loop's pick".

**Evidence:** `skills/dev-cycle/SKILL.md:918-933`

---

## Claim 6: "quota the loop will spend (it is spent before the entry is filed, so no answer to the entry can stop it; ...)"

**Location:** `skills/dev-cycle/SKILL.md:1108-1109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the run already made when the entry is filed; does not establish anything about the further spend a [3] answer causes ("`done` re-dispatches it", `:1038`), which the sentence does not claim.

Step 7 files the merge entry only for a `ready` branch: "**ready**, review: `--check BRIEF --expect TIP`. On `ok`, one merge entry" (`SKILL.md:918-919`).

**Evidence:** `skills/dev-cycle/SKILL.md:918-933`, `:1034-1041`

---

## Claim 7: "a spend that needs the owner is asked before the brief is written, by the Rules' "One decision per entry""

**Location:** `skills/dev-cycle/SKILL.md:1109-1110`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the Rules bullet names spend as an owner item and the new clause places the test before the act, and that step 8 holds items an open entry names; does not establish which spends the Rules' exemption ("no answer or decision of theirs settles it") clears (see Claim 23).

Rules: "An item needs the owner when acting on it would ... spend their time or quota" (`SKILL.md:128-130`) and "The test governs asking before an act (a spend, ...)" (`:134-135`). Step 8 takes "Now items whose first step needs no open choice (no open `you: judgment` names them)" and "a call any step produces is filed this iteration" (`:1059`, `:1066-1067`).

**Evidence:** `skills/dev-cycle/SKILL.md:121-139`, `:1059-1068`

---

## Claim 8: "a finding that may later lead to a change in what is theirs (the later unit that makes that change has its own policy line, from the rules above)"

**Location:** `skills/dev-cycle/SKILL.md:1110-1112`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that every brief gets a policy line by step 8's rules; does not establish that the policy line alone decides that later unit (for `docs/constraints.md`/`docs/dev-cycle.md` the every-merge rules end it as `stopped`, which the clause no longer claims otherwise).

"the policy lines `--status` reads: `Policy: self-merge` only when ...; else `Policy: review`" (`SKILL.md:1087-1091`).

**Evidence:** `skills/dev-cycle/SKILL.md:1086-1091`; `scripts/build-loop.sh:1644-1648`

---

## Claim 9: "beyond the floor, the owner's `Self-merge never:` line says which kinds of path wait for them, and a glob to add there, for a file that runs on their host or for any other kind, is its own question"

**Location:** `skills/dev-cycle/SKILL.md:1112-1115`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the never line's role and reader; does not establish how "their host" in the Rules (`:130`) maps onto repo files run on the host, and does not mention the `Paths:` allowlist (not a "kind of path").

`docs/dev-cycle.md:44-47`: "**Never line.** Globs that self-merge never lands ... Here it holds only `workflows/` (Q-149 [2] ...)"; the gate: `DENY="matched by ${NEVER[$i]} in the Self-merge never: line of docs/dev-cycle.md"` (`scripts/build-loop.sh:1710`). `docs/dev-cycle.md` names install.sh as running on the host: "a self-merged `install.sh` runs on your host at the next release" (paraphrased line range `:52-56`, quoted in part). Medium because "their host" (Rules) remains undefined for such files (acknowledged in rubric A7's disposition).

**Evidence:** `docs/dev-cycle.md:13`, `:44-60`; `scripts/build-loop.sh:1219-1229`, `:1700-1712`; `skills/dev-cycle/SKILL.md:128-131`

---

## Claim 10: "A path the floor or a never glob refuses is not a choice: that brief is review without the sentence, and the record's `8.` line gives the path or the rule that refuses it, as `(review: REASON)`"

**Location:** `skills/dev-cycle/SKILL.md:1115-1117`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with step 8's policy rule, step 9's template and existing records, and absence of any parser; does not establish a form for a brief that is review because the repo policy is review (declined C9).

Template: "`8. briefs: <written this iteration, or none>; queue <k>/<slots> (...)`" (`SKILL.md:1312`), free text. Records already write it: "`(review: `skills/dev-cycle/` is gate code; rider ...)`" (`docs/working/cycles/cycle-2026-12-14.md:576`). No parser: `rg` over scripts/hooks/test finds only template pins and `'8. briefs: none'` fixtures (`test/scripts/build-loop-orchestrator.bats:800,1032,1642`).

**Evidence:** `skills/dev-cycle/SKILL.md:1086-1091`, `:1312`; `docs/working/cycles/cycle-2026-12-14.md:19,98,576`

---

## Claim 11: "A merge entry costs the owner a read and holds finished work until they answer"

**Location:** `skills/dev-cycle/SKILL.md:1117-1118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's handling of an open merge entry; does not establish anything about session answers (which also land only via step 9).

"`open`: wait; the final message lists it with its brief" (`SKILL.md:1028`); merge only on "`keep` runs `--merge BRIEF --expect TIP --approved Q-NNN`" (`:1034`).

**Evidence:** `skills/dev-cycle/SKILL.md:1028-1043`

---

## Claim 12: "The record's `8.` line gives each by-choice brief's reason ... in a parenthesis of its own directly after the brief's path, `(review by choice: REASON)`, never the bare words or a clause of a longer parenthesis"

**Location:** `skills/dev-cycle/SKILL.md:1118-1122`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the template, the riders rule and readers; does not establish ordering between this parenthesis and a rider note (declined C10: two parentheses satisfy both).

Riders rule: "the record's `8.` line names it and the test it failed beside the brief, inside its `briefs:` text" (`SKILL.md:1134-1136`) — compatible with a separate parenthesis. No script reads the line (Claim 10).

**Evidence:** `skills/dev-cycle/SKILL.md:1124-1138`, `:1312`

---

## Claim 13: bats case "SKILL.md bounds review by choice ..." asserts what its title and comments say

**Location:** `test/scripts/build-loop-orchestrator.bats:542-567`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case's pass and that each of the three passages is pinned verbatim (so its removal fails `want`); does not establish model behaviour.

`sect()` prints a `###` section joined on spaces (`bats:24`); `want() { [[ "$1" == *"$2"* ]] || { echo "missing: $2"; return 1; }; }` (`:545`); step 8 strings (`:548-556`), Rules bullet via awk (`:562-563`), step 6 rider (`:565`). Run 2026-12-15T07:21:12Z, cwd worktree: `timeout 300 bats --filter 'bounds review by choice' ...` → `ok 1`, exit 0; whole file 2026-12-15T07:22:31Z → `1..69`, 69 ok, exit 0. Removal-fails is static: each passage is a full-text substring of a `want` (paraphrased — no quote available because it is an inference from the substring match, not an executed mutation in this replicate).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:24,542-567`; `.../fc33/bats-output.txt`, `.../fc33/bats-full.txt`

---

## Claim 14: FP-212 "dev-cycle marked eight briefs review by choice for quota ..., a later change to the owners files or what the change reaches, and of the six merge entries that followed, five held no decision and two reached the owner for no other cause"

**Location:** `docs/failure-patterns.md:354`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers schema, unique number, categories, and the counts against the dd record; does not re-judge the cause-category fit (declined C5).

dd record: "Six of the eight by-choice briefs cite quota ... Five cite a later change ... Two cite blast radius" (`docs/working/dd-question-entry-beliefs.md:52`); table rows Q-464..468, Q-470 (`:20-25`); Q-470 "also holds a real pick" (`:20`); Q-465/Q-467 "No" (`:24-25`). `rg -c 'FP-212\b'` = 1. Categories in table: `overbroad-guard` (`failure-patterns.md:68`), `narrow-the-guard` (`:93`).

**Evidence:** `docs/working/dd-question-entry-beliefs.md:14-27,52`; `docs/failure-patterns.md:19,68,93,354`

---

## Claim 15: FP-213 "git mv of a brief merged in step 7 was staged before main was merged into the cycle worktree so that merge refused while the staged copy still read status open"

**Location:** `docs/failure-patterns.md:355`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers schema, categories (`ordering` `:65`, `reorder` `:96`), uniqueness and the idea-log signal; does not establish the refusal from the 0546 record itself, which says only "after merging main at eb75f60e in; the land brief moved to closed/ in a second commit" (`docs/working/cycles/cycle-2026-12-01.md:618`).

`docs/working/idea-log.md:424`: "Move a brief merged in step 7 only after merging main into WT (signal: the 0546 merge of main refused over a staged `git mv`)". The mechanism reproduces (Claim 3).

**Evidence:** `docs/working/idea-log.md:421-424`; `docs/working/cycles/cycle-2026-12-01.md:601-631`; `docs/failure-patterns.md:65,96,355`

---

## Claim 16: "the nine such lines of `cycle-2026-12-14.md` were written before the bound and give no reason ... The narrower `\(review by choice` finds 3 of the 8 briefs ...; the other five were written as the last clause of a longer parenthesis."

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:294` (the loop's own record)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rg command's output on the record; does not establish the watch's later behaviour.

`rg -n '^8\. briefs: .*review by choice' docs/working/cycles/` → 9 lines, all in `cycle-2026-12-14.md` (19, 98, 197, 230, 265, 299, 334, 466, 576); `\(review by choice` → 3 (lines 19, 98, 466); five as "(...; review by choice)". But line 576 holds no by-choice brief: "None is review by choice", and its three briefs carry reasons as `(review: ...)`. Precise: eight of the nine lines mark a by-choice brief without a reason; the ninth matches only on "None is review by choice" (which the doc's own rule counts zero).

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:19,98,197,230,265,299,334,466,576`

---

## Claim 17: "The 2026-12-14 records wrote a by-choice brief as "(review by choice)" with no reason."

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:32` (the loop's own record)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the eight by-choice briefs' record form; does not affect the skill text.

Three are bare "(review by choice)" (e.g. `cycle-2026-12-14.md:19`); five are "(roadmap Now ..., triage A1; review by choice)" (`:197`). "No reason" holds for all eight; the quoted form holds for three. The doc states the split correctly at `:294`.

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:19,98,197-334,466`

---

## Claim 18: "`bash scripts/lib/migrations.sh check`: exit 0; `fingerprint` prints the same five values ... (brief `e46e5dd05e85ad95`, record `8e5db9c25b607a70`)"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:44,257` (the loop's own record)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's check and fingerprints; does not establish main's values (not re-run on main here).

2026-12-15T07:21:43Z, cwd worktree: `check` exit=0; `fingerprint`: "brief e46e5dd05e85ad95", "record 8e5db9c25b607a70" (five lines). Bats ordering assertion (`bats:557-558`) also passed.

**Evidence:** `.../fc33/migrations-output.txt`

---

## Claim 19: research "evidence" facts: answers-file lines 9 and 11; two of six (Q-465, Q-467); "0 of 31" at line 345; the eight reasons' six/five/two split; by-choice sentence added 2026-12-01 in 5be5d979

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:28,37-39` (the loop's own record)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited line; does not re-read every brief's reason sentence (taken from the dd record's E1).

`answers-12-14-26.txt:9` "Q-463..469: [1]", `:11` "Q-470: [1]"; `research-2026-11-25-rerun-040-asks-research.md:345` "...changed the outcome of 0 of 31 merge entries"; `git log -S'review by choice:'` → 5be5d979 2026-12-01, which adds "`review by choice:`." (its diff line 147).

**Evidence:** `docs/human-author/answers-12-14-26.txt:9,11`; `docs/working/research-2026-11-25-rerun-040-asks-research.md:345`; `docs/working/dd-question-entry-beliefs.md:24-25,52`

---

## Claim 20: "`--merge` refuses some paths on every merge ... (`nrules`: the cycle's own files, `docs/dev-cycle.md`, `docs/constraints.md`), and step 7 files such a branch as `stopped`"; never line "holds only `workflows/`" and its listed accepted costs

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:30-31` (the loop's own record)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nrules' cycle/settings/user words and the never paragraph; does not list nrules' other denials (path form, symlinks) which the doc does not claim exhaustively.

`scripts/build-loop.sh:1645-1647` (quoted in Claim 1); `docs/dev-cycle.md:11` "Self-merge never: workflows/"; costs at `:47-56` name `skills/`, `guides/`, `patterns/`, `scripts/`, `test/`, `hooks/`, `install.sh`.

**Evidence:** `scripts/build-loop.sh:1630-1657`; `docs/dev-cycle.md:11,44-60`; `skills/dev-cycle/SKILL.md:904-906`

---

## Claim 21: "`rg -n -i 'by choice' docs/decisions` prints nothing"; docs sweep finds the new paragraph's lines and `docs/working/plan-build-loop-handoff.md:73`

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:53,249-250` (the loop's own record)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two rg commands at HEAD; does not establish decision-log row 72's full wording beyond its D5 mention (row read in part).

`rg -n -i 'by choice' docs/decisions` → exit 1, no output. Sweep → `plan-build-loop-handoff.md:73`, `SKILL.md:1103`, `SKILL.md:1120` (run 2026-12-15, cwd worktree; output captured inline in this session, exit 0).

**Evidence:** `docs/working/plan-build-loop-handoff.md:73`; `skills/dev-cycle/SKILL.md:1103,1120`

---

## Claim 22: "206 of 206 pass" over the eight named suites; hermeticity-lint passes

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:256,258,264-265` (the loop's own record)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the count (`bats --count` over the eight files = 206, exit 0), the orchestrator suite passing (69/69), and lint exit 0; does not establish the other seven suites pass (not re-run in this replicate; another replicate was running them).

`timeout 60 bats --count <eight files>` → 206; `timeout 120 scripts/hermeticity-lint --root .` exit 0. Matches no hallucination-log tally pattern.

**Evidence:** `.../fc33/bats-full.txt`

---

## Claim 23: "The Rules' test already exempts what an answer or decision settles (the slots line is one)"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:148` (also `:295`) (the loop's own record)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the Rules' list of where a settling answer may sit; does not establish whether the slots value traces to a questions answer.

The Rules name the settling sources: "one on the default branch, in a questions file's answer line, an answers file (`docs/human-author/answers-*`) or a `docs/decisions/` record naming the owner's call" (`SKILL.md:132-133`). `docs/dev-cycle.md`'s `Build-loop slots:` line is none of these, so it is a settling decision only if traced to one; the doc presents it as plainly covered.

**Evidence:** `skills/dev-cycle/SKILL.md:128-134`; `docs/dev-cycle.md:9`

---

## Claim 24: "Step 9 commits before it merges main and has no step after that merge that stages a move"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:203` (the loop's own record)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill text; does not establish past practice (the 0546 iteration moved a brief in "a second commit" after merging main, `cycle-2026-12-01.md:618`).

`SKILL.md:1344-1346`: "Commit the index as staged ... Committing first leaves WT clean, so main can be merged in."; merge-in only on `refuse HEAD` (`:1382`, `:1389`).

**Evidence:** `skills/dev-cycle/SKILL.md:1334-1399`

---

## Claim 25: "Step 7 says nothing about moving a brief it merges"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:33` (the loop's own record)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers merges; step 7's drop answers do close (move) a brief "as step 6's check does" (`:1033`, `:1038`), which is not a merge and touches no file main changed.

`rg 'closed/'` in the skill finds only `:218-231`, `:770-789`, `:1081-1082`, `:1463` (paraphrased — no quote available because the claim covers absence of a move instruction in step 7).

**Evidence:** `skills/dev-cycle/SKILL.md:845-1055`

---

## Claim 26: rubric rows marked Fixed (14555a93)/(bc05643f) describe those commits; Confirmed Good rows hold at HEAD

**Location:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md` (the loop's own record)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers A6-A12, C8, C11-C14 against HEAD text and bc05643f's numstat, and the Confirmed Good rows' line refs; does not re-verify pass-1 rows A1-A5 against 14555a93's own text (they were rewritten again by bc05643f).

HEAD text matches each disposition: later-change clause "has its own policy line" (A6); no host-run/self-merge statement (A7, A8); Rules clause "the brief's policy (step 8) and `--merge` (step 7)" (A9); "spent before the entry is filed" (A10); FP-212 "or what the change reaches" (A11); FP-213 "the staged copy" (A12); "the path or the rule" (C8). Confirmed Good refs still hold at HEAD: `SKILL.md:788`, `:930-931`, `:225-226`, bats `:542`; migrations values match Claim 18.

**Evidence:** `skills/dev-cycle/SKILL.md:134-139,786-789,1102-1122`; `docs/failure-patterns.md:354-355`

---

## Claim 27: the five override-log rows (C3, C5, C6/C12, C9, C10), incl. "about 590 tokens (2,372 bytes after the pass 2 fixes)"

**Location:** `docs/reviews/override-log.md` (last five rows) (the loop's own record)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size figure and that each row matches its rubric row; does not judge the Won't-Fix calls.

`wc -c` of `SKILL.md`: main 116734, HEAD 119106 → 2,372 bytes (~593 tokens at 4 bytes/token).

**Evidence:** `docs/reviews/override-log.md` (tail); `skills/dev-cycle/SKILL.md`

---

## Claim 28: commit-message factual claims (aa3a1940 … 2ffecdd9)

**Location:** `git log refs/heads/main..HEAD` (commit messages)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each message's description of its own diff (numstat read per commit) and 93002660's two looked-up facts; excludes e808eecc's "one sentence" (known C3).

e.g. bc05643f "Override log: the size figure, and two declined rows" → `override-log.md` 3+/1-; 93002660 "scripts/build-loop.sh denies the cycle's own files, docs/dev-cycle.md and docs/constraints.md on every merge, in the case on TRUTH_WHY" → `build-loop.sh:1645-1647`; `devcontainer-config/install.sh` exists; 1163216d "docs/dev-cycle.md:51 names patterns/" → line 51 "`patterns/` from their own checkout"; 061dd9be "Both passages sit outside the blocks ... fingerprinted" → Claim 18 and bats `:557-558`.

**Evidence:** `git show --numstat` per commit; `docs/dev-cycle.md:51`; `scripts/build-loop.sh:1645-1647`

---

## Contradiction sweep (brief item 4)

Steps 6, 7, 8, 9 and the Rules read in full; searched `by choice`, `Policy: review`, `needs the owner`, `git mv`, `closed/`, `(review:`. No sentence contradicts, duplicates in other words, or is left stale by the three passages. Notes, not contradictions: (a) step 6 runs before step 7, so the rider rules out a move only a re-run check could make; past records (`cycle-2026-12-01.md:618`, `cycle-2026-12-02.md:396`) show cycles did move same-iteration merged briefs after merging main, which the rider now ends: a behaviour change, stated. (b) The Rules' "their host" (`:130`) vs step 8's host-file glob question remains undefined (pre-existing, rubric A7).

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 16** (`docs/working/research-2026-12-15-bound-review-by-choice.md:294`): eight of the nine matched lines mark a reasonless by-choice brief; the ninth (`cycle-2026-12-14.md:576`) matches only "None is review by choice". Say "eight of the nine".
- **Claim 17** (`docs/working/research-2026-12-15-bound-review-by-choice.md:32`): three were bare "(review by choice)", five were a clause of a longer parenthesis.
- **Claim 23** (`docs/working/research-2026-12-15-bound-review-by-choice.md:148,295`): the Rules list where a settling answer may sit, and `docs/dev-cycle.md` is not among them; the slots line counts only if traced to one.

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim the diff makes (skill prose, test title and comments, failure-pattern entries, research doc, review records, commit messages) has a verdict backed by the code or text that actually exercises it, and any sentence elsewhere in the skill that the new sentences contradict is reported.
- Answered: yes (all three Mostly-accurate items are in the loop's own research record; the skill text, test and FP entries verified)
- Out of scope: re-running the other seven suites (count verified, one suite run; another replicate was running them); review-record files other than the rubric and override-log rows.
- Escalate: nothing
- Decisions I made: treated research-doc plan estimates and design rationale as not checkable; did not run a mutation probe for the bats case (static substring reasoning instead).
