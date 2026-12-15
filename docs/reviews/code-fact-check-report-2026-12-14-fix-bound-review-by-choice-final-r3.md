Commit: 1163216d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-bound-review-by-choice (branch `fix/bound-review-by-choice`)
**Scope:** full branch, `git diff refs/heads/main...HEAD` (skill prose, bats pin, FP-212/213, research doc, review records, commit messages); final confirming pass, replicate fcF3
**Checked:** 2026-12-15
**Total claims checked:** 24
**Summary:** 17 verified, 4 mostly accurate, 1 stale, 1 incorrect, 1 unverifiable

The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) was read first. No claim below matches a logged pattern.

Execution logs are in `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fcF3/`: `probe/out.txt` (the git probe), `bats-run.txt`, `mut-out.txt` (the mutation runs), `suites.txt`, `migrations-check.txt`, `fingerprint.txt`, `fingerprint-main.txt`, `docs-sweep.txt`, `hermeticity.txt`, `confine.txt`. Every probe ran under `timeout` and had exited before this report was written. Nothing under `/workspace` was written.

---

## Claim 1: "quota the loop will spend (the entry is filed after the spend and authorizes nothing…)"

**Location:** `skills/dev-cycle/SKILL.md:1108-1109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers when step 7 files a review brief's merge entry (at `ready`, after the loop has run) and what `[1]` does. Does not establish that the entry can never lead to more spending: `[3] changes needed` re-dispatches the loop.

Step 7 files the merge entry only when the loop is ready: `skills/dev-cycle/SKILL.md:918-919` "**ready**, review: `--check BRIEF --expect TIP`. On `ok`, one merge entry". A `keep` answer runs only the merge: `:1034` "`keep` runs `--merge BRIEF --expect TIP --approved Q-NNN`". So the entry authorizes no spend that has already happened. `done` ([3]) re-dispatches (`:1038` "`done` re-dispatches it, naming the ID"), which is a new spend and not the one the clause talks about.

**Evidence:** `skills/dev-cycle/SKILL.md:918-933`, `skills/dev-cycle/SKILL.md:1034-1043`

---

## Claim 2: "a spend that needs the owner is asked before the brief is written, by the Rules' "One decision per entry""

**Location:** `skills/dev-cycle/SKILL.md:1109-1110`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Rules bullet's test (quota spending is in it) together with step 8's hold rule, which keeps an item out of a brief while an entry asks about it. Does not establish that the bullet on its own says "before the brief": the ordering comes from step 8's hold rule and the new clause.

The bullet's test lists quota: `:128-131` "An item needs the owner when acting on it would change what is theirs (…), spend their time or quota". The new clause adds that the test "governs asking before an act (a spend, …)" (`:134-135`). Step 8 briefs only items that no open choice holds: `:1059` "Take the Now items whose first step needs no open choice (no open `you: judgment` names them)". It also files a call in the same iteration: `:1066-1067` "a call any step produces is filed this iteration".

**Evidence:** `skills/dev-cycle/SKILL.md:121-139`, `skills/dev-cycle/SKILL.md:1059-1068`

---

## Claim 3: "the self-merge floor refuses an instruction file, `docs/constraints.md`, `docs/decisions/` and `docs/dev-cycle.md`"

**Location:** `skills/dev-cycle/SKILL.md:1111-1112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `floor()`'s refusal of those four kinds, and that they plus "a host-run file" cover every item in the Rules' list of what is the owner's. Does not establish which entry such a unit then gets (Claim 4).

```bash
# scripts/lib/dev-cycle-read.sh:1012-1017
  elif isstart "$1"; then TRUTH_WHY="instr"
  ...
  elif [[ "$1" == docs/dev-cycle.md ]]; then TRUTH_WHY="settings"
  elif [[ "$1" == docs/constraints.md ]]; then TRUTH_WHY="user"
  elif [[ "$1" =~ ^docs/(decisions|human-author)/ || ... ]]; then TRUTH_WHY="record"
```

`floor()` refuses whenever `truthrule` matches: `scripts/lib/dev-cycle-read.sh:1093` "if truthrule \"$lp\"; then FLOOR_WHY=\"$TRUTH_WHY\"". The Rules' list (`SKILL.md:129-130`) is "an instruction file, `docs/constraints.md`, `docs/decisions/`, `docs/dev-cycle.md`, their host". The sentence names the first four, and the host is handled as "a host-run file is the next case".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1018`, `scripts/lib/dev-cycle-read.sh:1090-1107`, `skills/dev-cycle/SKILL.md:128-131`

---

## Claim 4a: "so that unit comes as a merge entry of its own" (an instruction file, `docs/decisions/`)

**Location:** `skills/dev-cycle/SKILL.md:1113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a later review unit whose refused paths are instruction files or `docs/decisions/` records. Does not cover `docs/constraints.md` or `docs/dev-cycle.md` (Claim 4b).

A unit the floor refuses is written `Policy: review` (`SKILL.md:1087-1091`), and step 7 runs `--check` on it. `--check` applies only the N rules to a review brief (`scripts/build-loop.sh:1953-1955`: `srules` runs only when `sm` is set). `nrules` denies only the cycle, settings and user words (`scripts/build-loop.sh:1644-1648`: "cycle|settings) DENY=…; user) DENY=…"). `instr` and `record` pass, so `--check` prints `ok` and step 7 files "one merge entry" (`SKILL.md:918-919`). A `SKILL.md` under `skills/dev-cycle/` gets a `merge-gate-` entry, which is still a merge entry.

**Evidence:** `scripts/build-loop.sh:1630-1655`, `scripts/build-loop.sh:1893-1960`, `skills/dev-cycle/SKILL.md:918-933`

---

## Claim 4b: "so that unit comes as a merge entry of its own" (`docs/constraints.md`, `docs/dev-cycle.md`)

**Location:** `skills/dev-cycle/SKILL.md:1112-1113`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate route of a later unit that changes `docs/constraints.md` or `docs/dev-cycle.md`. Does not establish whether such a unit would ever be briefed: the Rules' test would normally file a `you: judgment` entry first.

For these two files the N rules, which run on every merge under either policy, refuse the path:

```bash
# scripts/build-loop.sh:1643-1647
    truthrule "$7" || true
    case "$TRUTH_WHY" in
      cycle|settings) DENY="one of the dev cycle's own files" ;;
      user) DENY="the user's constraints doc, which every loop prompt carries" ;;
```

A deny makes `--check` print `refuse … K of N changed paths refused` (`scripts/build-loop.sh:1960`). Step 7 then files the unit as stopped, not as a merge entry: `SKILL.md:931-932` "A `refuse` verdict is filed as `stopped`, the refusal its reason". The owner's own doc says the same: `docs/dev-cycle.md:30-33` "Under both policies the N rules refuse a change to `docs/constraints.md`, this file, … under review such a branch is filed as stopped". So for two of the four named kinds, the later unit cannot land through the gate at all. It reaches the owner as a `stopped-` entry with options re-dispatch or drop. The sentence promises a merge entry, and a cycle that relies on it expects a merge route that does not exist. Most precise fix: "so that unit reaches the owner on its own (a merge entry, or for `docs/constraints.md` and `docs/dev-cycle.md`, which every merge refuses, a stopped entry)", or drop the "comes as a merge entry" clause. This wording was introduced by 14555a93 (the A1 fix) and has had no review before this pass.

**Evidence:** `scripts/build-loop.sh:1630-1655`, `scripts/build-loop.sh:1953-1960`, `skills/dev-cycle/SKILL.md:918-933`, `docs/dev-cycle.md:19-36`

---

## Claim 5: "a path off the floor and off that line self-merges, a host-run file included"

**Location:** `skills/dev-cycle/SKILL.md:1115-1116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `srules`/`nrules` for a self-merge brief with a host-run path such as `install.sh` or `hooks/`. Does not establish landing in general: other refusals apply that the sentence does not name.

`srules` refuses in this order: floor, never glob, then the allowlist (`scripts/build-loop.sh:1708-1717`: "matched by … Self-merge never: …" then "neither listed in the brief's Paths: line nor one of its own files"). `nrules` (strict) also refuses a non-pathform path and any symlink or gitlink mode (`:1633-1635`). `check_line` also refuses on failure-pattern gaps, a conflict, a dirty checkout, or a moved tip (`:1902-1913`, `:1940`). The repo policy must be `self-merge` too. A path is also covered when an instruction file imports it with `@` (that is part of the floor). In context, "the policy rules above" (`SKILL.md:1087-1091`: "every path … is off the self-merge floor and the never globs, then with it `Paths:` …") already require `Paths:`. The sentence is right about which kinds of path wait for the owner, but "self-merges" is broader than the gate grants. Precise version: "…self-merges when the brief lists it (a host-run file included)".

**Evidence:** `scripts/build-loop.sh:1630-1636`, `scripts/build-loop.sh:1700-1718`, `scripts/build-loop.sh:1893-1960`, `docs/dev-cycle.md:44-55`

---

## Claim 6: "A path the floor or a never glob refuses is not a choice: that brief is review without the sentence, and the record's `8.` line names the path, as `(review: REASON)`"

**Location:** `skills/dev-cycle/SKILL.md:1116-1118`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers consistency with step 8's policy rule, step 9's template `8.` line (unchanged and pinned), existing record forms, and the absence of any parser of `8.` content. Does not establish that past records always named a path: they often named a reason class ("gate code").

The policy rule reads `SKILL.md:1087-1091` "`Policy: self-merge` only when … off the self-merge floor and the never globs …; else `Policy: review`". The template line is unchanged: `SKILL.md:1313` "8. briefs: <written this iteration, or none>; queue <k>/<slots> (…)". It is pinned whole at `test/scripts/build-loop-orchestrator.bats:800,1642`. Existing records already use the form: `docs/working/cycles/cycle-2026-12-14.md:19` "(review: `workflows/` never self-merges)" and `:98` "(review: gate code)". The `rg` for `8\. briefs|'8\.'` over `scripts/` and `test/` finds only the template pins and the `8. briefs: none` fixture (`test/scripts/build-loop-orchestrator.bats:1032`), so nothing parses the line.

**Evidence:** `skills/dev-cycle/SKILL.md:1087-1091`, `skills/dev-cycle/SKILL.md:1313`, `docs/working/cycles/cycle-2026-12-14.md:19,98,576`, `test/scripts/build-loop-orchestrator.bats:800,1032,1642`. Command `rg -n "8\\\\?\. briefs|'8\.'|\"8\.\"|\^8" scripts/ test/ --glob '!*.md'`, cwd the worktree, exit 0, 2026-12-15T06:24Z (output inline in session; three hits listed above).

---

## Claim 7: "A merge entry costs the owner a read and holds finished work until they answer"

**Location:** `skills/dev-cycle/SKILL.md:1118-1119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's handling of an `open` merge entry. Does not cover cost to the owner beyond the read (a non-checkable judgment).

`SKILL.md:1028` "`open`: wait; the final message lists it with its brief". The merge happens only on `keep`: `:1034`. Step 8 does not count the brief in the queue while it waits: `:1063` "a blocked, stopped, capped or ready one … waits on the user and is not counted".

**Evidence:** `skills/dev-cycle/SKILL.md:1028-1043`, `skills/dev-cycle/SKILL.md:1059-1064`

---

## Claim 8: "**[2] drop** and **[3] changes needed**"

**Location:** `skills/dev-cycle/SKILL.md:1106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the option numbers and labels of step 7's merge entry. Does not cover blocked or stopped entries, whose options differ.

`SKILL.md:930-931` "Options **[1] merge**, **[2] drop**, **[3] changes needed** (the answer's note goes back to the loop), and [4] for a loop's pick".

**Evidence:** `skills/dev-cycle/SKILL.md:930-933`

---

## Claim 9: "The record's `8.` line gives each by-choice brief's reason … `(review by choice: REASON)`, never the bare words or a clause of a longer parenthesis"

**Location:** `skills/dev-cycle/SKILL.md:1120-1123`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the template (unchanged), with the riders rule for the same line, and with readers of records (none parse the line). Does not establish how a cycle should write a brief that carries both a rider note and a by-choice reason. The riders rule asks only that the note sit "beside the brief", and the 12-14 record at `:576` joined two notes in one parenthesis. Two parentheses satisfy both rules, so there is no contradiction, only an unstated layout.

Riders rule, `SKILL.md:1135-1136`: "the record's `8.` line names it and the test it failed beside the brief, inside its `briefs:` text". It prescribes no parenthesis form, so it does not conflict. For readers, see Claim 6.

**Evidence:** `skills/dev-cycle/SKILL.md:1125-1139`, `docs/working/cycles/cycle-2026-12-14.md:576`

---

## Claim 10: Rules clause, first half: "not the merge of work already done, which the brief's `Policy:` line (step 8) and, at the merge, the self-merge floor and the never globs (step 7) decide"

**Location:** `skills/dev-cycle/SKILL.md:134-137`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `--merge`'s path rules and step 7's text. Does not establish that the clause lists every decider. It omits the N rules (which can refuse any merge, Claim 4b), the `Paths:` allowlist, failure-pattern gaps and conflicts, and, for a review brief, the owner's own answer.

`--merge` applies both the floor and the never globs, but only for a self-merge brief without `--approved` (`scripts/build-loop.sh:1708-1711`; `sm` set at `:1900` "[[ \"$pol\" != self-merge || \"$AUTH\" == approved ]] || sm=1"). Step 7's text names the floor (`SKILL.md:901` "the self-merge floor reads a clean checkout") but never names the never globs: an `rg` for "never glob|Self-merge never|never line" over lines 845-1056 finds nothing. So "(step 7)" is accurate for where the merge runs, not for where the globs are described. For the clause's purpose (the needs-the-owner test does not govern a merge) the conclusion holds. Precise version: "…which the brief's `Policy:` line (step 8) and, at the merge, the gate's rules (`--merge`, step 7: the floor, the never globs and the brief's `Paths:`) or, for a review brief, the owner's answer decide".

**Evidence:** `scripts/build-loop.sh:1630-1655`, `scripts/build-loop.sh:1700-1718`, `scripts/build-loop.sh:1893-1960`, `skills/dev-cycle/SKILL.md:897-917`

---

## Claim 11: Rules clause, second half: "a loop's pick is still put to it where a merge entry names it, and a self-merged brief's pick is named under its `merged` line (step 7)"

**Location:** `skills/dev-cycle/SKILL.md:137-139`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's ready-with-a-body rule. Does not cover blocked entries, whose options are the loop's own.

`SKILL.md:944-948` "A review brief's merge entry names the pick in [1]'s cell and, if it needs the owner by the Rules' test, offers … **[4] merge with ALT** …; a self-merge brief's record and final message name it under its `merged` line (or its fall-through entry, as review)."

**Evidence:** `skills/dev-cycle/SKILL.md:938-949`

---

## Claim 12: Step 6 rider: "it reads `done` only on main, WT's copy still reads `Status: open`"

**Location:** `skills/dev-cycle/SKILL.md:786-788`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a brief merged by step 7 in the current iteration. Does not cover a brief merged before the iteration's `Main at:`, which WT already holds as `done`.

`--check-brief` reads the default branch: `SKILL.md:219-220` "which reads its `Status:` line on the default branch". WT is made from the iteration's starting commit: `SKILL.md:420-421` "`git -C MAIN_WT worktree add -b chore/dev-cycle-DATE-HHMM WT MAIN`". Step 7's merges move main after that commit (`:903` "a merge moves main past any earlier one").

**Evidence:** `skills/dev-cycle/SKILL.md:216-226`, `skills/dev-cycle/SKILL.md:420-427`, `skills/dev-cycle/SKILL.md:897-903`

---

## Claim 13: "a `git mv` still staged when main is merged into WT makes that merge refuse"

**Location:** `skills/dev-cycle/SKILL.md:788-789`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 with step 9's merge flags. Does not establish that the refusal is specific to a merged brief: any staged change blocks the merge (case C). It also does not establish that a same-iteration move is otherwise unsafe: with the move committed first, which is step 9's own order (`:1345-1347`), the merge succeeds and the moved brief reads `Status: done` (case B).

The probe ran `git -c rerere.enabled=false -c commit.gpgSign=false merge --no-edit --no-ff --no-verify -q refs/heads/main` (step 9's flags, `SKILL.md:1398-1399`) in throwaway repos:
- Case A: main changes the brief's Status, WT has the `git mv` staged. Exit 2, "error: Your local changes to the following files would be overwritten by merge: docs/working/briefs/closed/b.md".
- Case B: the same with the move committed first. Exit 0, and `closed/b.md` reads "Status: done".
- Case C: main changes only another file, WT has the `git mv` staged. Exit 2 with the same error.

So the sentence's mechanism holds. The rule it supports is conservative rather than forced: under the skill's own commit-then-merge order, the staged state never meets a merge. That is consistent with the research doc's Gotchas and with the 0546 record, which moved the brief "in a second commit" after merging main (`docs/working/cycles/cycle-2026-12-01.md:618`).

**Evidence:** `skills/dev-cycle/SKILL.md:1345-1347`, `skills/dev-cycle/SKILL.md:1398-1400`; command `timeout 60 bash run.sh`, cwd `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fcF3/probe`, exit 0, 2026-12-15T06:24:12Z; output `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fcF3/probe/out.txt`

---

## Claim 14: "The next iteration's check moves it, in a worktree made from that main" (and no other step moves a merged brief in the same iteration)

**Location:** `skills/dev-cycle/SKILL.md:789`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 6's In flight check in the next iteration and a search of steps 7 to 10 for any other move. Does not cover a hand move by the owner.

Next iteration: WT is made from MAIN, which now holds the merge (`:420-421`). Step 6 sees `done` and runs `git mv` to `closed/` (`:771-784`). Step 6 runs before step 7 in each iteration (`:749`, `:845`), so its check cannot see a same-iteration merge. Step 7 moves a brief only on a drop (`:1032` "`drop` closes the brief as step 6's check does"), and the rider does not cover drops. `rg` for `git mv|closed/` finds no other move instruction (hits at `:218-231`, `:770-789`, `:1081-1082`, `:1464`, none of them a move after a merge).

**Evidence:** `skills/dev-cycle/SKILL.md:420-427`, `skills/dev-cycle/SKILL.md:767-791`, `skills/dev-cycle/SKILL.md:1028-1043`

---

## Claim 15: No other sentence of the skill is contradicted, duplicated with different wording, or left stale by the three new passages

**Location:** `skills/dev-cycle/SKILL.md:121-139`, `skills/dev-cycle/SKILL.md:767-791`, `skills/dev-cycle/SKILL.md:1102-1123`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers steps 6 to 9 and the Rules (read in full) plus `rg` over the whole skill for `by choice`, `Policy: review`, `needs the owner`, `git mv`, `closed/` and `(review:`. Does not cover other skills or `docs/dev-cycle.md`. Claim 4b's conflict with `docs/dev-cycle.md:30-33` and the gate is reported there.

The `rg` hits are `:88`, `:124`, `:128`, `:218-231`, `:421`, `:499`, `:770-788`, `:899`, `:945`, `:1081-1082`, `:1091`, `:1103-1122` and `:1464`. Step 7's use of the test for a pick (`:945`) agrees with the new clause (Claim 11). Step 6's Ideas rule "unless building it needs an owner call (the Rules' "One decision per entry" says when)" (`:825-826`) is asking before an act, which the clause allows. Step 10's `build-loop-policy-unset` entry (`:1411-1418`) concerns repo policy, not by-choice briefs. Nothing restates the by-choice criteria elsewhere (`docs-sweep.txt`).

**Evidence:** `skills/dev-cycle/SKILL.md:20-158`, `skills/dev-cycle/SKILL.md:749-1400`; `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fcF3/docs-sweep.txt`

---

## Claim 16: The bats test asserts the three passages its title names, and each has an assertion that fails when it is removed

**Location:** `test/scripts/build-loop-orchestrator.bats:542-566`
**Type:** Behavioral
**Verification mode:** executed
**Verdict:** Verified
**Confidence:** High
**Scope:** Covers the test passing at HEAD and failing on removal of each of the three passages. Does not establish that it catches a rewording inside a passage other than by whole-string mismatch, which it does by construction.

`sect` (`test/scripts/build-loop-orchestrator.bats:24`) prints a `### ` section flattened to one line, and `want` is a substring test. The test also checks that the paragraph sits below the fingerprinted block's last line (`:558-559`).

The filtered run gives `ok 1 SKILL.md bounds review by choice …`. In the mutation runs (a copy of SKILL.md with one passage removed, test body evaluated against it), removing the step 8 passage, the Rules clause or the step 6 rider each gives exit 1 with "missing: <that passage>". The unmutated baseline gives exit 0.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:24`, `test/scripts/build-loop-orchestrator.bats:542-566`. Command `timeout 300 bats --filter 'bounds review by choice' test/scripts/build-loop-orchestrator.bats`, cwd the worktree, exit 0, 2026-12-15T06:24:29Z, output `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fcF3/bats-run.txt`. Mutation: `timeout 60 bash mut.sh`, cwd `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fcF3`, exit 0, 2026-12-15T06:24:44Z, output `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fcF3/mut-out.txt`

---

## Claim 17: FP-212: "dev-cycle-marked-eight-briefs-review-by-choice-for-quota-their-loops-would-spend-or-a-later-change-to-the-owners-files-and-of-the-six-merge-entries-that-followed-five-held-no-decision-and-two-reached-the-owner-for-no-other-cause"

**Location:** `docs/failure-patterns.md:354`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the schema, the number's uniqueness, the categories, and each fact in the symptom against the briefs and the hypothesis record. Does not judge whether the cause category fits best (rubric C5, declined).

Schema form, unique number (no duplicate `FP-` ids), and `cause:overbroad-guard` / `fix:narrow-the-guard` are both in the file's vocabulary tables: Verified. "Six merge entries, five held no decision, two for no other cause" matches `docs/working/dd-question-entry-beliefs.md:20-25` (Q-470 holds a model pick; Q-465 and Q-467 "No"). "Eight briefs … for quota … or a later change to the owner's files" is true of six of the eight. Two give neither reason: `docs/working/briefs/2026-12-14-override-log-prefilter.md:36` "it changes the `code-review` skill, which every loop and pr-prep pass runs", and `docs/working/briefs/closed/2026-12-15-lite-review-unparsed-rows.md:29` "it changes the flags of a headless `claude -p` call, which … `CLAUDE.md` treats as an access boundary". The record's E1 (`dd-question-entry-beliefs.md:52`) says "Two cite blast radius". Precise version: "…for quota, a later change to the owner's files, or what the change reaches…".

**Evidence:** `docs/failure-patterns.md:14-30`, `docs/failure-patterns.md:58-110`, `docs/working/dd-question-entry-beliefs.md:11-27,52`, `docs/working/briefs/*.md` (`rg -n 'review by choice'`)

---

## Claim 18: FP-213: "git-mv-of-a-brief-merged-in-step-7-was-staged-before-main-was-merged-into-the-cycle-worktree-so-that-merge-refused-and-the-moved-copy-still-read-status-open"

**Location:** `docs/failure-patterns.md:355`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the schema, the categories (`ordering`, `reorder` are in the vocabulary), and the incident's sources. Does not establish the refusal from the cycle record itself: the 0546 block records only the second-commit move.

The idea log records the refusal: `docs/working/idea-log.md:424` "Move a brief merged in step 7 only after merging main into WT (signal: the 0546 merge of main refused over a staged `git mv`)". The brief's rider repeats it (`docs/working/briefs/2026-12-15-bound-review-by-choice.md:23`). The 0546 block, `docs/working/cycles/cycle-2026-12-01.md:616-618`, shows the merge of a step-7-merged brief and "the land brief moved to closed/ in a second commit". The entry is dated 2026-12-14 while the incident was 2026-12-02, which fits the schema's "Date the pattern was recorded" (`docs/failure-patterns.md:25`).

**Evidence:** `docs/working/idea-log.md:421-424`, `docs/working/cycles/cycle-2026-12-01.md:601-639`, `docs/failure-patterns.md:25`

---

## Claim 19: Research doc, evidence and prior art: answers-file lines 9 and 11, the two-of-six split (Q-465, Q-467), "0 of 31" at line 345, the eight reasons (six quota, five owner-file, two reach), 5be5d979 on 2026-12-01, no "by choice" in `docs/decisions/`, D5 in log row 72, the never line and its costs (the loop's own record)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:28-53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cited fact against its source. Does not cover the doc's design judgments.

`docs/human-author/answers-12-14-26.txt:9` "Q-463..469: [1]", `:11` "Q-470: [1]". `docs/working/research-2026-11-25-rerun-040-asks-research.md:345` "…changed the outcome of 0 of 31 merge entries". `git log -1 5be5d979` gives "2026-12-01 feat(dev-cycle): one decision per owner entry…". `rg -n -i 'by choice' docs/decisions` exits 1 with no output. `docs/decisions/log.md:95` (row 72) holds "D5: … plus a per-project `Self-merge never:` line". `docs/dev-cycle.md:11` "Self-merge never: workflows/", with costs at `:47-55` (skills/, guides/, patterns/, scripts/, test/, hooks/, install.sh). The reason counts match the `rg` of briefs (Claim 17).

**Evidence:** `docs/human-author/answers-12-14-26.txt:9-11`, `docs/working/research-2026-11-25-rerun-040-asks-research.md:345`, `docs/decisions/log.md:95`, `docs/dev-cycle.md:11,44-55`; `rg -n -i 'by choice' docs/decisions`, cwd the worktree, exit 1 (no match), 2026-12-15T06:2xZ (no-output result recorded here; the command is the doc's own)

---

## Claim 20: Research doc, invariants and verification: fingerprints unchanged and `migrations.sh check` exits 0; 206 of 206 in the eight suites; hermeticity-lint 140 files; confine probe exit 3; the docs sweep prints the new lines plus `plan-build-loop-handoff.md:73` (the loop's own record)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:44,249,256-259`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commands as run at HEAD 1163216d, plus the fingerprint of main's tree. Does not cover `scripts/run-tests.sh` itself: it refused with "another run-tests.sh run is in progress in this checkout", so the suites were run with `bats` directly.

`migrations.sh check` exit 0. `fingerprint` gives brief `e46e5dd05e85ad95` and record `8e5db9c25b607a70`, identical on main's archived tree. The eight suites give `1..206`, 206 `ok`, no `not ok`. Hermeticity-lint: "140 test file(s) checked, no unstubbed network spawns". Confine: exit 3, "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." The sweep finds `SKILL.md:1103`, `SKILL.md:1122` and `plan-build-loop-handoff.md:73`. Plan step 1's "about 25 lines" and the size counts (53/60) were not recounted.

**Evidence:** all commands run with cwd the worktree (the fingerprint of main with cwd `…/fcF3/mainsnap`), 2026-12-15T06:25:04Z to 06:27:12Z: `timeout 120 bash scripts/lib/migrations.sh check` exit 0 (`migrations-check.txt`); `… fingerprint` exit 0 (`fingerprint.txt`, `fingerprint-main.txt`); `TMPDIR=… timeout 580 bats <eight suites>` exit 0 (`suites.txt`); `timeout 120 scripts/hermeticity-lint --root .` exit 0 (`hermeticity.txt`); `timeout 30 scripts/confine-tests.sh --probe` exit 3 (`confine.txt`); `rg -n 'by choice' skills workflows guides docs/working/plan-build-loop-handoff.md` exit 0 (`docs-sweep.txt`). All files are under `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fcF3/`.

---

## Claim 21: Research doc, the watch: `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/` lists every by-choice line, the narrower `\(review by choice` finds 3 of the 8 on 2026-12-14, and the other five are the last clause of a longer parenthesis; and "Step 9 commits before it merges main" (the loop's own record)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:203,293`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `cycle-2026-12-14.md` and step 9's land order. Does not cover future records.

The broad `rg` gives 9 lines across the cycle records, all in `cycle-2026-12-14.md`: lines 19, 98, 197, 230, 265, 299, 334, 466 and 576. Line 576 is "None is review by choice", which the doc says counts zero. Lines 19, 98 and 466 hold a bare "(review by choice)" (3). Lines 197 to 334 end a longer parenthesis "…; review by choice)" (5). Step 9: `SKILL.md:1345-1347` "Commit the index as staged … Committing first leaves WT clean, so main can be merged in", before step 3's merge-main remedy (`:1383`).

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:19,98,197,230,265,299,334,466,576`, `skills/dev-cycle/SKILL.md:1337-1400`; `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/ | wc -l`, cwd the worktree, exit 0, output 9, 2026-12-15T06:2xZ (count recorded here)

---

## Claim 22: Research doc, "Other design choices": the Rules clause wording means the clause "cannot be read as 'merging work that edits their files needs no owner': that case is the floor's" (the loop's own record)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:199`
**Type:** Architectural
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the gate's refusal of owner files is "the floor's". It is the floor's for instruction files and `docs/decisions/`, and the N rules' as well for `docs/constraints.md` and `docs/dev-cycle.md` (Claim 4b). Whether a reader can misread the clause is a judgment, not checkable.

The mechanism half is mostly right (see Claim 4a/4b). The "cannot be read" half is a reader-behaviour prediction (paraphrased — no quote available because the claim is about how a future reader interprets prose, which no code exercises).

**Evidence:** `scripts/build-loop.sh:1630-1655`, `scripts/lib/dev-cycle-read.sh:1090-1107`

---

## Claim 23: Rubric `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md`: Fixed (14555a93) rows describe that commit, and Confirmed Good rows hold at HEAD (the loop's own record)

**Location:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md:28-32,42-51,67-74`
**Type:** Reference / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the A1-A5, C1, C2, C4 and C7 Fixed rows against `git show 14555a93`, and the six Confirmed Good rows against HEAD. Does not re-judge whether 14555a93's new text is correct: it is not fully correct, see Claim 4b, which the A1 fix introduced.

The Fixed rows match the commit's diff. For example, A1 says "names the files the floor refuses, and says a host-run file off the floor and off the never line self-merges", and the diff adds exactly that at `SKILL.md:1110-1116`. The A3 rider was rewritten as stated. Confirmed Good row 1 quotes "`skills/dev-cycle/SKILL.md:786` — "a `git mv` staged when that merge runs makes it refuse"". That text existed at 83802212 (the rubric's `Commit:` line) and is gone at HEAD, rewritten by 14555a93 to "a `git mv` still staged when main is merged into WT makes that merge refuse" (`:788`). The mechanism still holds (Claim 13), but the quote is stale. The other rows hold with shifted lines: options are now at `:930-931` (cited `:928-929`), the slot rule at `:224-226` (cited `:222-224`), and the bats case is still at `:542`. The A1 author note ("names the files the floor refuses") does not mention that the new "comes as a merge entry" clause is wrong for two of the four files.

**Evidence:** `git show 14555a93 -- skills/dev-cycle/SKILL.md`; `git show 83802212:skills/dev-cycle/SKILL.md` (line 786); `skills/dev-cycle/SKILL.md:224-226,788,930-931`

---

## Claim 24: Override-log rows (3) and the branch's commit messages (the loop's own records)

**Location:** `docs/reviews/override-log.md` (last three rows); commits `aa3a1940`..`1163216d`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each factual statement in the three rows and the nine commit bodies against the diffs and sources. Excludes e808eecc's "one sentence", as the brief instructs. Does not cover the "Size: 53/60 code lines" counts, which were not recomputed.

The override rows match rubric C3, C5 and C6, and their cited lines (`docs/failure-patterns.md:354`, `SKILL.md:1102-1123`) hold at HEAD. 1163216d says "truthrule in scripts/lib/dev-cycle-read.sh refuses the four kinds of file the step 8 text names". `truthrule` classifies all four and `floor` refuses on any classification (Claim 3). The four Low rows it reports as true check out: `docs/dev-cycle.md:51` "`patterns/`", the dd table's split, and `plan-build-loop-handoff.md:73`. 83802212's "answered on two lines of the answers file" matches lines 9 and 11. 14555a93's "the eight affected suites, 206 of 206" matches this run (Claim 20). e808eecc adds FP-212 and FP-213 as stated (`git show --stat`: `docs/failure-patterns.md | 2 ++`). 061dd9be and 2e2c3ff5 describe their diffs.

**Evidence:** `git log refs/heads/main..HEAD --format='%h %s%n%b'`; `git show --stat` per commit; `docs/reviews/override-log.md` (diff `+` rows)

---

## Claims Requiring Attention

### Incorrect
- **Claim 4b** (`skills/dev-cycle/SKILL.md:1112-1113`): "so that unit comes as a merge entry of its own" is false for `docs/constraints.md` and `docs/dev-cycle.md`. The N rules (`scripts/build-loop.sh:1643-1647`) refuse them on every merge, so `--check` refuses and step 7 files the unit as `stopped` (`SKILL.md:931-932`; `docs/dev-cycle.md:30-33`). Reword the clause, for example "comes to the owner on its own (a merge entry, or a stopped entry for the two files every merge refuses)". The bats pin at `test/scripts/build-loop-orchestrator.bats:551` needs the same edit. This text came from the A1 fix (14555a93) and had no review before this pass.

### Stale
- **Claim 23** (`docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md`, Confirmed Good row 1): quotes rider text at `SKILL.md:786` that 14555a93 rewrote. The mechanism still holds (re-probed), and the other rows' line numbers have shifted by about 2.

### Mostly Accurate
- **Claim 5** (`skills/dev-cycle/SKILL.md:1115-1116`): "a path off the floor and off that line self-merges" leaves out the `Paths:` allowlist, path-form and mode rules, FP gaps and conflicts. Add "when the brief lists it".
- **Claim 10** (`skills/dev-cycle/SKILL.md:134-137`): the deciders of a merge leave out the N rules, `Paths:`, and for review the owner's answer. Step 7's text never names the never globs it is cited for.
- **Claim 17** (`docs/failure-patterns.md:354`): "eight briefs … for quota or a later change to the owner's files" holds for six. Two cited what the change reaches.

### Unverifiable
- **Claim 22** (`docs/working/research-2026-12-15-bound-review-by-choice.md:199`): "cannot be read as…" is a prediction about readers. Its mechanism half shares Claim 4b's gap.

## Legibility targets
- Claims 4b, 5, 10, 17, 23: `for-author`
- Claims 1-3, 4a, 6-9, 11-16, 18-22, 24: `for-orchestrator-synthesis`

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim the diff makes (skill prose, test title and comments, failure-pattern entries, research doc, review records, commit messages) has a verdict backed by the code or text that actually exercises it, and any sentence elsewhere in the skill that the new sentences contradict is reported.
- Answered: yes (research-doc claims grouped by section rather than one verdict per sentence)
- Out of scope: the review-record reports other than the rubric and the override-log rows (records only); the 53/60 size counts; e808eecc's "one sentence" (as instructed)
- Escalate: Claim 4b is a new defect in text that 14555a93 introduced. It needs a fix round (skill sentence plus its bats pin) before the loop is called clean.
- Decisions I made: I ran the eight suites with `bats` directly because `scripts/run-tests.sh` refused while another replicate's run held its lock. I judged the step 6 rider Verified even though its rule is conservative: under step 9's commit-first order a same-iteration move would work (probe case B), and I report that in the Scope line instead of as a defect.
