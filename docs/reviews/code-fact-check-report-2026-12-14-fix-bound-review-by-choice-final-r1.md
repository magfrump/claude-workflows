Commit: 1163216d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-bound-review-by-choice (branch `fix/bound-review-by-choice`)
**Scope:** full branch, `git diff refs/heads/main...HEAD` (aa3a1940..1163216d), with claims traced into `scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh`, `scripts/lib/migrations.sh`, `docs/dev-cycle.md`, `docs/working/dd-question-entry-beliefs.md`, `docs/working/idea-log.md`, `docs/working/cycles/`, `docs/human-author/answers-12-14-26.txt`
**Checked:** 2026-12-15 (UTC)
**Total claims checked:** 35 (sections 1a, 1b and 2-34)
**Summary:** 29 verified, 6 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first: no claim here matches a logged pattern, and this run found no fabrication, so it adds nothing to the log. (Not written anyway: the shared context forbids repo writes.)

Execution logs (all under `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fcF1/`): `probe-git-mv.txt`, `bats-run.txt`, `mutation-run.txt`, `migrations-run.txt`, `suites-run.txt`, `hermeticity-run.txt`, `confine-probe.txt`. The worktree's `git status --short` was empty after every run. Every process I started has exited. A `timeout 580 bats …` process tree (PID 2565774) seen running at 06:26Z is not mine: my suite run was `timeout 580 scripts/run-tests.sh …`, which had already printed exit 0. It is probably another replicate's, so I left it alone.

---

## Claim 1a: FP-212 and FP-213 entries follow the file's schema, with unique numbers and allowed categories

**Location:** `docs/failure-patterns.md:354-355`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entry form, uniqueness of the two numbers on the branch and on main, and that the four category tokens exist in the file's vocabulary tables. It does not establish that the categories are the best fit (see 1b).
**Legibility-target:** for-orchestrator-synthesis

The schema is `- **FP-NNN** YYYY-MM-DD symptom:<keywords> cause:<category> fix:<category> ref:<diagnosis-doc-or-commit>` (`docs/failure-patterns.md` "Schema" section). Both entries match it, hyphen-joined. `rg -c '^\- \*\*FP-212\*\*'` and the same for FP-213 each return 1, and main's copy holds neither. The categories are in the tables: `| 10 | \`ordering\` | a step ran before the state it depends on…` (`:65`), `| 8 | \`overbroad-guard\` | the check was correct but rejected legitimate input as well` (`:68`), `| 12 | \`narrow-the-guard\` |` (`:93`), `| 8 | \`reorder\` | move the step to where its precondition holds` (`:96`).

**Evidence:** `docs/failure-patterns.md:17-28`, `docs/failure-patterns.md:65`, `docs/failure-patterns.md:68`, `docs/failure-patterns.md:93`, `docs/failure-patterns.md:96`, `docs/failure-patterns.md:354-355`

---

## Claim 1b: FP-212 symptom "dev-cycle marked eight briefs review by choice for quota their loops would spend or a later change to the owner's files, and of the six merge entries that followed five held no decision and two reached the owner for no other cause"

**Location:** `docs/failure-patterns.md:354`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts against the eight briefs' own reason sentences and the dd record's table. It does not decide the category-fit question (rubric C5, declined with an override-log row).
**Legibility-target:** for-author

The six / five / two counts hold. The dd record's table lists the six by-choice merge entries: `| Q-470 | … | Yes, by gate; it also holds a real pick (which model) |`, then Q-464, Q-466 and Q-468 `Only by … accident`, then `| Q-465 | … | No: the branch holds only its own research doc and reviews |` and `| Q-467 | … | No: the same |` (`docs/working/dd-question-entry-beliefs.md:20-25`). The "for quota … or a later change" clause is too broad. Two of the eight briefs cite neither: `review by choice: it changes the \`code-review\` skill, which every loop and pr-prep pass runs` (`docs/working/briefs/2026-12-14-override-log-prefilter.md:36`) and `review by choice: it changes the flags of a headless \`claude -p\` call, which the repo's \`CLAUDE.md\` treats as an access boundary` (`docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md:29`). The research doc gets this split right (six quota, five later change, two reach; `:22`). A precise symptom would say "six or seven of the eight for quota or a later change to the owner's files". The category fit was raised and declined in pass 1 (C5); the api-consistency report calls the pair "defensible" (`docs/reviews/api-consistency-review-2026-12-14-fix-bound-review-by-choice-p1.md:161`).

**Evidence:** `docs/failure-patterns.md:354`, `docs/working/dd-question-entry-beliefs.md:20-27`, `docs/working/dd-question-entry-beliefs.md:52`, `docs/working/briefs/2026-12-14-override-log-prefilter.md:36`, `docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md:29`

---

## Claim 2: FP-213 symptom "git mv of a brief merged in step 7 was staged before main was merged into the cycle worktree, so that merge refused and the moved copy still read status open"

**Location:** `docs/failure-patterns.md:355`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the mechanism (executed) and that the 0546 iteration's signal and land match it. It does not establish, from a committed artifact, that the moved copy read `open` at the moment of refusal: no commit holds that state.
**Legibility-target:** for-orchestrator-synthesis

The idea log records the signal: `- Move a brief merged in step 7 only after merging main into WT (signal: the 0546 merge of main refused over a staged \`git mv\`)` (`docs/working/idea-log.md:424`). Commit ca1e8129's message reads "Moved after merging main, which set its status to done (eb75f60e)", and its moved file reads `Status: done`. The 0546 record's `7.` line says "brief moved to closed/". The mechanism was executed: in a scratch repo, a staged rename with the brief changed on main, merged with step 9's flags, gives `error: Your local changes to the following files would be overwritten by merge: docs/working/briefs/closed/b.md … exit=2`. Before that merge, the staged copy is WT's pre-merge content (`Status: open`). `cause:ordering fix:reorder` fits the table's definitions (Claim 1a).

**Evidence:** `docs/working/idea-log.md:424`, `docs/working/cycles/cycle-2026-12-01.md` (iteration 2026-12-02-0546, `7.` and `9.` lines), commit ca1e8129; probe: `git -c rerere.enabled=false -c commit.gpgSign=false merge --no-edit --no-ff --no-verify -q refs/heads/main`, cwd `…/fcF1/probe/../wt`, exit 2, 2026-12-15T06:22:42Z, output `…/fcF1/probe-git-mv.txt`

---

## Claim 3: Rubric rows marked `Fixed (14555a93)` (A1-A5, C1, C2, C4, C7) describe what that commit did

**Location:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md` (Must Address and Consider tables)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each Fixed row against HEAD's text, which 14555a93 last changed for these passages (1163216d touches only the rubric and override log). It does not re-judge whether each fix fully closes the original finding beyond the row's own description. This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

Each row checked against HEAD's text:
- **A1:** HEAD names the floor's files: `the self-merge floor refuses an instruction file, \`docs/constraints.md\`, \`docs/decisions/\` and \`docs/dev-cycle.md\`` and `a host-run file included` (`skills/dev-cycle/SKILL.md:1111-1116`).
- **A2:** the clause now has "and the never globs (step 7)" and "a loop's pick is still put to it where a merge entry names it" (`:136-139`).
- **A3:** "is not moved in it … The next iteration's check moves it" (`:786-789`).
- **A4:** "in a parenthesis of its own" (`:1121`). The research watch now reads "every `8.` line that holds the words" (research `:277`).
- **A5:** FP-212 now says "five held no decision and two reached the owner for no other cause".
- **C1:** research `:109` now says "which no step does today".
- **C2:** research `:233` names `plan-build-loop-handoff.md:73`.
- **C4:** `(review: REASON)` is at `:1118`.
- **C7:** research `:15` lists `patterns/`.

`git diff 83802212 HEAD --stat` shows the SKILL, research, FP and test changes.

**Evidence:** `skills/dev-cycle/SKILL.md:134-139`, `skills/dev-cycle/SKILL.md:786-789`, `skills/dev-cycle/SKILL.md:1102-1123`, `docs/working/research-2026-12-15-bound-review-by-choice.md:15`, `docs/working/research-2026-12-15-bound-review-by-choice.md:109`, `docs/working/research-2026-12-15-bound-review-by-choice.md:233`, `docs/working/research-2026-12-15-bound-review-by-choice.md:277`, `docs/failure-patterns.md:354`

---

## Claim 4: The rubric's Confirmed Good rows hold

**Location:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md:77-82`
**Type:** Reference / Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six rows' substance at HEAD (re-run where executable). The rubric is stamped `Commit: 83802212`, so its line refs and quote are that commit's. This is the loop's own record.
**Legibility-target:** for-author

All six behaviours still hold at HEAD:
- The staged-mv probe was re-run (Claim 2).
- Fingerprints are unchanged (Claim 8).
- No parser reads the `8.` line (Claim 14).
- The test passes, and each passage now has a mutation-run failure (Claim 30).
- The option labels are unchanged (Claim 27).
- The slot rule holds: `unless it is under \`closed/\` or \`--check-brief\` prints \`done\` or \`dropped\` for it` (`skills/dev-cycle/SKILL.md:225-226`).

Read at HEAD, though, the citations have drifted. The first row quotes "a \`git mv\` staged when that merge runs makes it refuse" at `SKILL.md:786`, which is 83802212's superseded wording. HEAD's text is "a \`git mv\` still staged when main is merged into WT makes that merge refuse" (`:788`). Other refs have moved too: `:928-929` is now `:930-931`, `:222-224` is now `:225-226`, and test `:799,1031,1641` is now `:800,1032,1642`. The fourth row's "(the removal cases reasoned from the assertions, not mutation-run)" is now backed by a mutation run (Claim 30). Precise version: the Confirmed Good rows are true of HEAD in substance; their quote and line numbers are 83802212's.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md:1`, `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md:77-82`, `skills/dev-cycle/SKILL.md:788`, `skills/dev-cycle/SKILL.md:930-931`; `git show 83802212:skills/dev-cycle/SKILL.md` lines 784-787

---

## Claim 5: The three override-log rows this branch appends (C3, C5, C6 declined)

**Location:** `docs/reviews/override-log.md` (last three rows)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's cited source and reason against the pass-1 reports and the rubric. It does not judge whether declining was right. This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

The three rows check out against their sources:
- **C5:** the api-consistency report says `overbroad-guard`/`narrow-the-guard` "is defensible if…" (`docs/reviews/api-consistency-review-2026-12-14-fix-bound-review-by-choice-p1.md:161`).
- **C6:** the performance report says "**Recommendation:** No change." (`docs/reviews/performance-review-2026-12-14-fix-bound-review-by-choice-p1.md:36`).
- **C3:** 14555a93's message says "Commit e808eecc's message says step 6 gained one sentence; it gained two, and this commit replaces both".

The rows use the same seven-column form as the preceding rows.

**Evidence:** `docs/reviews/override-log.md` (appended rows), `docs/reviews/api-consistency-review-2026-12-14-fix-bound-review-by-choice-p1.md:161`, `docs/reviews/performance-review-2026-12-14-fix-bound-review-by-choice-p1.md:36`, commit 14555a93

---

## Claim 6: Research "What exists" (the by-choice sentence's origin 5be5d979 on 2026-12-01; the test's uses in steps 6 and 7; the policy rule; the never line holds only `workflows/` with the listed costs; the `8.` template; step 6's move)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:10-17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against main's and HEAD's skill text and `docs/dev-cycle.md`. It does not cover the first bullet's "[observed]" claim that the sentence "gives no criteria", which is a description of main's text (true there). This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

Each bullet matches its source:
- `git show 5be5d979` reads "5be5d979 2026-12-01 feat(dev-cycle): one decision per owner entry".
- `docs/dev-cycle.md:11` reads `Self-merge never: workflows/`. Its never paragraph names `skills/`, `guides/`, `patterns/`, `scripts/`, `test/`, `hooks/` and `install.sh` (`docs/dev-cycle.md:44-55`).
- Step 7 offers [4] "if it needs the owner by the Rules' test" (`skills/dev-cycle/SKILL.md:945`).
- Step 6 sends an Idea to its own entry "unless building it needs an owner call (the Rules' "One decision per entry" says when)" (`:826`).
- The template line is `8. briefs: <written this iteration, or none>; queue <k>/<slots> (…)` (`:1313`).

**Evidence:** `docs/dev-cycle.md:11`, `docs/dev-cycle.md:44-55`, `skills/dev-cycle/SKILL.md:826`, `skills/dev-cycle/SKILL.md:945`, `skills/dev-cycle/SKILL.md:1087-1091`, `skills/dev-cycle/SKILL.md:1313`

---

## Claim 7: Research "The evidence behind the motive" (two-of-six split with Q-IDs; answers on lines 9 and 11; the eight reasons split six/five/two; "0 of 31")

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:21-24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and line citations. "Five such entries in 2026-11-20 to 11-25" is checked against that doc's "floor allows" rows; its sub-split ("one on a mistaken belief, one on habit, one had none") was read only for the two named reasons. This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

Each count checks out:
- **Answers:** `nl` of the answers file gives `9	Q-463..469: [1]` and `11	Q-470: [1]`.
- **The two-of-six split:** the dd table has Q-470 "by gate", Q-464, Q-466 and Q-468 by the floor "accident", and Q-465 and Q-467 "No" (`docs/working/dd-question-entry-beliefs.md:20-25`).
- **The eight reasons:** the reason sentences, read from each brief, give six citing quota, five citing a later owner-file or owner-decision change, and two citing reach (Claim 1b's quotes).
- **0 of 31:** "across the window the owner's read changed the outcome of 0 of 31 merge entries" is at `docs/working/research-2026-11-25-rerun-040-asks-research.md:345`, as cited.
- **The earlier window:** the five "floor allows" rows are Q-343, Q-352, Q-356, Q-369 and Q-370, two of them with "host code" and "an enforcement file" (`:168-175`).

**Evidence:** `docs/human-author/answers-12-14-26.txt:9`, `docs/human-author/answers-12-14-26.txt:11`, `docs/working/dd-question-entry-beliefs.md:20-25`, `docs/working/research-2026-11-25-rerun-040-asks-research.md:168-175`, `docs/working/research-2026-11-25-rerun-040-asks-research.md:345`

---

## Claim 8: Research "Invariants": both fingerprinted passages stay byte-identical, and `bash scripts/lib/migrations.sh check` passes

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:28`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief and record fingerprints at HEAD against main and the check's exit status. It does not cover other conventions' semantics. This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

`conv_source brief` prints from `/^For each, write \`docs\/working\/briefs\//` to `/line a loop.s merge changes\./` (`scripts/lib/migrations.sh:104-106`). The new paragraph begins at `skills/dev-cycle/SKILL.md:1102`, after that block's end at `:1100`. `migrations.sh check` exits 0. `fingerprint` prints `brief e46e5dd05e85ad95` and `record 8e5db9c25b607a70` both at HEAD and from a `git archive refs/heads/main` extract, the same values the research doc gives (`:242`).

**Evidence:** `scripts/lib/migrations.sh:95-106`; `bash scripts/lib/migrations.sh check` and `fingerprint`, cwd the worktree, exit 0 / 0, 2026-12-15T06:24:27Z, output `…/fcF1/migrations-run.txt`

---

## Claim 9: Research "Prior art": `docs/decisions/` holds no "by choice" text; decision-log row 72 (D5) names the floor and the per-project never line

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rg result and that row 72 mentions a `Self-merge never:` line. It does not cover a full reading of row 72's D5 text. This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

`rg -n -i 'by choice' docs/decisions | wc -l` gives `0`. Row 72 of `docs/decisions/log.md` is the build-loop handoff row and contains "…`Self-merge never:` line." The 2026-12-14 record's last `8.` line has "(review: \`skills/dev-cycle/\` is gate code; …)" and "None is review by choice." (`docs/working/cycles/cycle-2026-12-14.md:576`).

**Evidence:** `docs/decisions/log.md:95`, `docs/working/cycles/cycle-2026-12-14.md:576`

---

## Claim 10: Research "Gotchas": the cycle reads the installed copy (`~/.claude/skills` resolves to `/opt/claude-workflows/skills`); a staged `git mv` blocks the merge (exit 2), while a committed one follows the rename to `Status: done`

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:43-45`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the symlink and the git behaviour on this host's git with step 9's flags. It does not establish which release will carry the change. This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

`readlink -f /home/node/.claude/skills` gives `/opt/claude-workflows/skills`, and that copy's `SKILL.md` differs from the branch's. Probe: case A (staged) gives `exit=2` with "Your local changes … would be overwritten by merge". Case B (committed, then merged) gives `exit=0`, and `closed/b.md` reads `Status: done`.

**Evidence:** probe command in Claim 2, cwd `…/fcF1/wt` (scratch), exits 2 and 0, 2026-12-15T06:22:42Z, output `…/fcF1/probe-git-mv.txt`

---

## Claim 11: Research "Other design choices": "Step 9 commits before it merges main and has no step after that merge that stages a move"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:187`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 9's land sequence and step 10's land. It does not cover a cycle departing from the documented order, which is how 0546 met the refusal. This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

Step 9's land: "2. Commit the index as staged … Committing first leaves WT clean, so main can be merged in." (`skills/dev-cycle/SKILL.md:1345-1347`). Main is merged only on a refusal at 3 or 4: "\`refuse HEAD\` … means merge main in (below) and go back to 3" (`:1382-1383`) and "\`refuse HEAD\` naming a moved default branch: merge main in, then 3 again" (`:1389-1390`). The merge form is at `:1398-1400`. Step 10's land stages only "the briefs' \`Dispatched:\` lines, step 10's entries and the record's \`9.\` and \`10.\` lines" (`:1450-1451`), not a move. The only `git mv` in the skill is step 6's (`rg -n 'git mv'` hits `:782`, `:784`, `:788`).

**Evidence:** `skills/dev-cycle/SKILL.md:782-789`, `skills/dev-cycle/SKILL.md:1345-1347`, `skills/dev-cycle/SKILL.md:1382-1390`, `skills/dev-cycle/SKILL.md:1398-1400`, `skills/dev-cycle/SKILL.md:1450-1451`

---

## Claim 12: Research "Docs": the sweep `rg -n 'by choice' skills workflows guides docs/working/plan-build-loop-handoff.md` finds the new paragraph's lines plus one unrelated line at `plan-build-loop-handoff.md:73`

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command's output at HEAD (three lines: `plan-build-loop-handoff.md:73`, `SKILL.md:1103`, `SKILL.md:1122`). It does not cover files outside those roots. This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

The output was `docs/working/plan-build-loop-handoff.md:73:    3. the gate's own code (…`, `skills/dev-cycle/SKILL.md:1103:…`, `skills/dev-cycle/SKILL.md:1122:…`.

**Evidence:** `docs/working/plan-build-loop-handoff.md:73`, `skills/dev-cycle/SKILL.md:1103`, `skills/dev-cycle/SKILL.md:1122`

---

## Claim 13: Research "Verification": eight suites 206 of 206; hermeticity lint 140 files; `confine-tests.sh --probe` exit 3; size 53 then 60 changed code lines

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:240-248`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the runs at HEAD and the numstat counts at dd4d0251 and HEAD. It does not cover the doc's claim that the new case failed on main's text first; that matches the plan and the M1 mutation, but was not re-run on main. This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

Results:
- **Suites:** `scripts/run-tests.sh --jobs 4` on the eight named files gave 206 `ok`, 0 `not ok`, exit 0.
- **Lint:** `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`, exit 0.
- **Confine probe:** `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, exit 3.
- **Size:** numstat main...dd4d0251 gives 25+3 (SKILL) and 25 (bats), which is 53. Main...HEAD gives 31+3 and 26, which is 60.

**Evidence:** `…/fcF1/suites-run.txt` (cwd worktree, exit 0, 06:25Z–06:26:36Z), `…/fcF1/hermeticity-run.txt` (exit 0, 06:26:39Z), `…/fcF1/confine-probe.txt` (exit 3, 06:27:02Z)

---

## Claim 14: Research "For the dev cycle": the watch's `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/` lists every by-choice `8.` line; the narrower `\(review by choice` finds 3 of the 8 briefs on 2026-12-14; no script reads the reason

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:277`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commands' output on `cycle-2026-12-14.md` and the absence of any parser of `8.` content in `scripts/`, `hooks/` and `test/`. It does not cover future record shapes. This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

The wide pattern hits lines 19, 98, 197, 230, 265, 299, 334, 466 and 576. That is eight briefs, plus line 576's "None is review by choice", which the watch counts as zero. The narrow pattern hits 19, 98 and 466: 3 of 8, as stated. `rg 'review by choice|8\\?\. briefs|by.choice' scripts hooks test` hits only the bats pins and `test/scripts/build-loop-orchestrator.bats:800,1032,1642`. Those are template or fixture reads, and none parses a reason.

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:19`, `:98`, `:197`, `:230`, `:265`, `:299`, `:334`, `:466`, `:576`; `test/scripts/build-loop-orchestrator.bats:800`, `:1032`, `:1642`

---

## Claim 15: Research constraint C3's success line ("`git diff --name-only refs/heads/main...HEAD` lists only `skills/dev-cycle/SKILL.md`, the bats file, `docs/failure-patterns.md`, the brief and this unit's own working docs and reviews"), marked ✓ for candidate 4

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:73`, `:90`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch's path list at HEAD. It does not judge whether `override-log.md` belongs in scope (it is a shared review record the review loop appends to). This is the loop's own record.
**Legibility-target:** for-author

`git diff --stat refs/heads/main...HEAD` lists `docs/reviews/override-log.md` (3 additions). That file is a shared log, not this unit's own review. The brief (`docs/working/briefs/2026-12-15-bound-review-by-choice.md`) is not in the diff yet; it still reads `Status: open` (`:1`), because the plan leaves the status flip for "the final change" (`:201`). Precise version: the list is the four named files, this unit's working doc and reviews, and three rows appended to `docs/reviews/override-log.md`; the brief's status line is still to change.

**Evidence:** `git diff --stat refs/heads/main...HEAD`; `docs/working/briefs/2026-12-15-bound-review-by-choice.md:1`; `docs/working/research-2026-12-15-bound-review-by-choice.md:201`

---

## Claim 16: Rules clause, first half: "The test governs asking before an act (a spend, an edit to what is theirs), while an answer can still stop it, not the merge of work already done, which the brief's `Policy:` line (step 8) and, at the merge, the self-merge floor and the never globs (step 7) decide"

**Location:** `skills/dev-cycle/SKILL.md:134-137`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what `--merge` applies and what step 7 does with each policy. It does not establish how a cycle reads the clause for an edit to a host-run file, which the Rules count as "theirs" (see Claim 33).
**Legibility-target:** for-author

`--merge` does apply the never globs. `srules` runs, first match winning: `floor "$2" "$1" "$4" "$3"`, then `for i in "${!NEVER_RES[@]}" … DENY="matched by ${NEVER[$i]} in the Self-merge never: line of docs/dev-cycle.md"`, then the Paths: allowlist, ending `DENY="neither listed in the brief's Paths: line nor one of its own files"` (`scripts/build-loop.sh:1705-1718`, the whole function read). So the clause leaves out a third path rule, the brief's `Paths:` allowlist. Other merge refusals sit outside the S rules: the N rules, conflicts and failure-pattern gaps (`scripts/build-loop.sh:478-519`; `skills/dev-cycle/SKILL.md:903-910`). And for a review brief it is the owner's merge-entry answer that decides; the `Policy:` line only routes the brief there (`:918-933`, `:1034`). Step 7's own prose never names "never globs" (`rg` hits for "never glob" are `:137`, `:1089`, `:1117`, `:1413` only); they act inside `--merge`'s `deny` lines. None of this undercuts the clause's point, that the owner test does not decide the merge. Precise version: "… which the brief's `Policy:` line (step 8) and, at the merge, `--merge`'s rules (the floor, the never globs, the `Paths:` line) or, for a review brief, the owner's answer to its merge entry decide".

**Evidence:** `scripts/build-loop.sh:478-519`, `scripts/build-loop.sh:1696-1718`, `skills/dev-cycle/SKILL.md:897-933`, `skills/dev-cycle/SKILL.md:1034`

---

## Claim 17: Rules clause, second half: "a loop's pick is still put to it where a merge entry names it, and a self-merged brief's pick is named under its `merged` line (step 7)"

**Location:** `skills/dev-cycle/SKILL.md:137-139`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's "ready, either policy, first" bullet (read whole, `:938-949`) and the Rules' earlier "a loop's pick goes on the `7.` line". It does not cover how often picks arise.
**Legibility-target:** for-orchestrator-synthesis

Step 7: "A review brief's merge entry names the pick in [1]'s cell and, if it needs the owner by the Rules' test, offers the loop's strongest other option written out as **[4] merge with ALT** …; a self-merge brief's record and final message name it under its \`merged\` line (or its fall-through entry, as review)" (`skills/dev-cycle/SKILL.md:944-948`). The fall-through case is a merge entry, so "where a merge entry names it" covers it. There is no conflict with `:128`'s "a loop's pick goes on the \`7.\` line (step 7)".

**Evidence:** `skills/dev-cycle/SKILL.md:128`, `skills/dev-cycle/SKILL.md:938-949`

---

## Claim 18: Step 6 rider: "A brief step 7 merges this iteration is not moved in it: it reads `done` only on main, WT's copy still reads `Status: open`"

**Location:** `skills/dev-cycle/SKILL.md:786-788`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the state from step 7's merge until step 9 merges main into WT. After that merge, WT's copy also reads `done`, so "still reads `Status: open`" holds only up to that point.
**Legibility-target:** for-orchestrator-synthesis

Step 7's self-merge runs from GT, "\`git -C MAIN_WT worktree add --detach GT refs/heads/main\`", and "a merge moves main past any earlier one" (`skills/dev-cycle/SKILL.md:897-903`). The approved merge is `--merge … --approved` (`:1034`); neither touches WT. The loop's change sets the brief's status: "in the change that merges this work, change this brief's status line from open to done" (`:1085-1086`). `--check-brief` "reads its \`Status:\` line on the default branch" (`:220`). WT was made from MAIN at step 0.3 (`:420-421`), before the merge.

**Evidence:** `skills/dev-cycle/SKILL.md:220`, `skills/dev-cycle/SKILL.md:420-422`, `skills/dev-cycle/SKILL.md:897-903`, `skills/dev-cycle/SKILL.md:1034`, `skills/dev-cycle/SKILL.md:1085-1086`

---

## Claim 19: Step 6 rider: "a `git mv` still staged when main is merged into WT makes that merge refuse"

**Location:** `skills/dev-cycle/SKILL.md:788-789`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the conditional, executed with step 9's exact merge flags. It does not claim the documented order produces that state. Under step 9's commit-then-merge order (Claim 11), a move staged earlier would be committed at 9.2, and the 9.3/9.4 merge then succeeds with the moved copy reading `done` (probe case B). The refusal needs a merge before the commit, as in 0546. The rule is a safe deferral, not one the documented order forces.
**Legibility-target:** for-orchestrator-synthesis

Probe output: `error: Your local changes to the following files would be overwritten by merge: docs/working/briefs/closed/b.md … Merge with strategy ort failed. exit=2`, with the rename still staged (`R  docs/working/briefs/b.md -> docs/working/briefs/closed/b.md`).

**Evidence:** `skills/dev-cycle/SKILL.md:1398-1400`; probe as in Claim 2, output `…/fcF1/probe-git-mv.txt`

---

## Claim 20: Step 6 rider: "The next iteration's check moves it, in a worktree made from that main"

**Location:** `skills/dev-cycle/SKILL.md:789`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the next iteration's WT is cut from main's tip at its start, and that In flight's check moves a `done` brief. It does not cover a next iteration that stops before step 6.
**Legibility-target:** for-orchestrator-synthesis

Step 0.3 reads: "\`git -C MAIN_WT worktree add -b chore/dev-cycle-DATE-HHMM WT MAIN\`" (`skills/dev-cycle/SKILL.md:420-421`). In flight reads: "Every cycle checks each: \`--check-brief\` prints \`done\` … → Done … Either way, create \`docs/working/briefs/closed/\` if it is missing, \`git mv\` the brief there" (`:770-782`), where "either way" spans the done and dropped branches. Meanwhile the brief holds no slot: "unless … \`--check-brief\` prints \`done\`" (`:225-226`).

**Evidence:** `skills/dev-cycle/SKILL.md:225-226`, `skills/dev-cycle/SKILL.md:420-421`, `skills/dev-cycle/SKILL.md:768-791`

---

## Claim 21: No other step tells the cycle to move a merged brief in the same iteration

**Location:** `skills/dev-cycle/SKILL.md` (whole file)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `git mv` and `closed/` mention in the skill. It does not cover moves of dropped briefs, which step 7 may close in the same iteration; main does not change those, so the merge conflict cannot arise.
**Legibility-target:** for-orchestrator-synthesis

`rg -n 'git mv|closed/'` hits `:218-231` (path reading and slots), `:770` and `:782-789` (step 6), `:1081-1082` (name collision) and `:1464` (final message). Step 7 only says "\`drop\` closes the brief" (`:1038`) and "\`drop\` closes the brief as step 6's check does" (`:1033`), both for drops.

**Evidence:** `skills/dev-cycle/SKILL.md:218-231`, `skills/dev-cycle/SKILL.md:782-789`, `skills/dev-cycle/SKILL.md:1033`, `skills/dev-cycle/SKILL.md:1038`, `skills/dev-cycle/SKILL.md:1464` (paraphrased: no quote available because the claim covers absence of code; these are all the grep hits)

---

## Claim 22: Step 8 (1a): "quota the loop will spend (the entry is filed after the spend and authorizes nothing …)"

**Location:** `skills/dev-cycle/SKILL.md:1108-1109`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers when step 7 files a merge entry and what each answer does. It does not cover the owner's intent.
**Legibility-target:** for-author

"Filed after the spend" holds: the entry is filed only at "**ready**, review: \`--check BRIEF --expect TIP\`. On \`ok\`, one merge entry" (`skills/dev-cycle/SKILL.md:918`), once the loop has run. "Authorizes nothing" is true of the run already spent, but not of every answer. The answers include "\`done\` re-dispatches it, naming the ID" ([3] changes needed), and "on an entry offering [4] it re-dispatches as \`done\`" (`:1038-1040`). Each re-dispatch is a further loop run on the owner's quota. Precise version: "the entry is filed after the spend and authorizes none of it; only a [3] or [4] answer starts another run".

**Evidence:** `skills/dev-cycle/SKILL.md:918-933`, `skills/dev-cycle/SKILL.md:1034-1043`

---

## Claim 23: Step 8 (1b): "a spend that needs the owner is asked before the brief is written, by the Rules' "One decision per entry""

**Location:** `skills/dev-cycle/SKILL.md:1109-1110`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the Rules bullet gives the test (spend of "time or quota") and, with this branch's clause, applies it "before an act". The timing "before the brief is written" comes from step 8's hold rule and step 6's Ideas rule, not from the Rules bullet's own words.
**Legibility-target:** for-orchestrator-synthesis

The Rules say "An item needs the owner when acting on it would … spend their time or quota … and no answer or decision of theirs settles it" (`skills/dev-cycle/SKILL.md:128-134`), and "The test governs asking before an act (a spend, …)" (`:134-135`). Step 8 briefs only items with "no open \`you: judgment\`", and "a call any step produces is filed this iteration" (`:1059-1067`). The `Build-loop slots:` setting is an answer that settles routine loop spend. That reading comes from the research doc, and the Rules' "no answer or decision of theirs settles it" (`:131-132`) supports it.

**Evidence:** `skills/dev-cycle/SKILL.md:121-146`, `skills/dev-cycle/SKILL.md:820-831`, `skills/dev-cycle/SKILL.md:1059-1067`

---

## Claim 24: Step 8 (1c): "the self-merge floor refuses an instruction file, `docs/constraints.md`, `docs/decisions/` and `docs/dev-cycle.md`, so that unit comes as a merge entry of its own, and a host-run file is the next case"

**Location:** `skills/dev-cycle/SKILL.md:1110-1113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `floor`/`truthrule`/`isstart` for the four kinds, the Rules' list of "what is theirs" (the four plus "their host", which "a host-run file is the next case" covers), and both routes to a merge entry. It does not establish that "host-run file" and the Rules' "their host" denote the same set.
**Legibility-target:** for-orchestrator-synthesis

`truthrule` (`scripts/lib/dev-cycle-read.sh:1009-1019`, read whole) reads `elif isstart "$1"; then TRUTH_WHY="instr"` … `elif [[ "$1" == docs/dev-cycle.md ]]; then TRUTH_WHY="settings"` … `elif [[ "$1" == docs/constraints.md ]]; then TRUTH_WHY="user"` … `elif [[ "$1" =~ ^docs/(decisions|human-author)/ …` and returns `"record"`. `floor` calls `truthrule` first and maps `settings` to `cycle` (`:1090-1093`). `isstart` matches `INSTRUCTION_FILE='^(claude|agents?|gemini)(\.[…]+)?\.md$|^skill\.md$'` and prompt dirs (`:681-689`). `GATE_CODE` (`:1063`) is not among the four, and the sentence doesn't claim it. The Rules' list is "(an instruction file, \`docs/constraints.md\`, \`docs/decisions/\`, \`docs/dev-cycle.md\`, their host)" (`skills/dev-cycle/SKILL.md:129-130`). Every refused kind ends in a merge entry: through step 8's policy rule ("\`Policy: self-merge\` only when … every path … is off the self-merge floor", else review, `:1088-1091`, then the merge entry at `:918`), or through step 7's fall-through, "A refusal of the paths … falls through to review: a merge entry as below" (`:903-905`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:681-689`, `scripts/lib/dev-cycle-read.sh:1009-1019`, `scripts/lib/dev-cycle-read.sh:1063`, `scripts/lib/dev-cycle-read.sh:1090-1108`, `skills/dev-cycle/SKILL.md:129-130`, `skills/dev-cycle/SKILL.md:903-905`, `skills/dev-cycle/SKILL.md:918`, `skills/dev-cycle/SKILL.md:1088-1091`

---

## Claim 25: Step 8 (1d): "the owner's `Self-merge never:` line says which kinds wait for them: a path off the floor and off that line self-merges, a host-run file included"

**Location:** `skills/dev-cycle/SKILL.md:1114-1116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `--merge`'s S rules (`srules`, read whole), the N rules' header and `docs/dev-cycle.md`'s own statement. It does not cover conflicts, failure-pattern gaps or environment refusals, which are not about the kind of path.
**Legibility-target:** for-author

The floor and never checks are real (Claim 16's `srules` quote), and `docs/dev-cycle.md:11` is `Self-merge never: workflows/`. But passing them is not enough for a path to self-merge. It must also be listed: `DENY="neither listed in the brief's Paths: line nor one of its own files"` (`scripts/build-loop.sh:1718`). It must also pass the N rules and keep a regular mode: "a mode other than 100644 or 100755 on either side (a symlink or gitlink)" (`scripts/build-loop.sh:480-483`). The owner's own doc puts it as "Everything else a brief lists in its \`Paths:\` line and the floor allows can self-merge" (`docs/dev-cycle.md:48-49`). Step 8's policy rule does require the `Paths:` line (`skills/dev-cycle/SKILL.md:1088-1090`), so the practical conclusion holds. Precise version: "a path off the floor and off that line, listed on the brief's `Paths:` line, self-merges".

**Evidence:** `scripts/build-loop.sh:478-519`, `scripts/build-loop.sh:1705-1718`, `docs/dev-cycle.md:11`, `docs/dev-cycle.md:44-55`, `skills/dev-cycle/SKILL.md:1088-1091`

---

## Claim 26: Step 8 (1e): "A path the floor or a never glob refuses is not a choice: that brief is review without the sentence, and the record's `8.` line names the path, as `(review: REASON)`"

**Location:** `skills/dev-cycle/SKILL.md:1116-1118`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with step 8's policy rule (which makes such a brief review), the fingerprinted template (unchanged, generic `<written this iteration, or none>`), existing records' form, and the absence of any record parser. It does not cover the riders rule's text, which shares the `briefs:` text (Claim 28).
**Legibility-target:** for-orchestrator-synthesis

The policy rule reads "else \`Policy: review\`" (`skills/dev-cycle/SKILL.md:1091`). The by-choice sentence applies only to "A review brief the policy rules above would let self-merge" (`:1102`), so a refused brief is outside it. Existing records already write the form: "(review: \`workflows/\` never self-merges)" (`docs/working/cycles/cycle-2026-12-14.md:19`) and "(review: it changes \`workflows/review-fix-loop.md\`, and \`workflows/\` never self-merges)" (`:576`). No script parses `8.` content (Claim 14).

**Evidence:** `skills/dev-cycle/SKILL.md:1088-1091`, `skills/dev-cycle/SKILL.md:1313`, `docs/working/cycles/cycle-2026-12-14.md:19`, `docs/working/cycles/cycle-2026-12-14.md:576`

---

## Claim 27: Step 8 (1f, 1g): "A merge entry costs the owner a read and holds finished work until they answer"; "**[2] drop** and **[3] changes needed**"

**Location:** `skills/dev-cycle/SKILL.md:1106`, `:1118-1119`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's review route and option labels. It does not cover auto send-back, which needs no owner answer but applies only to refusals, not to a ready review unit.
**Legibility-target:** for-orchestrator-synthesis

Step 7 defines "Options **[1] merge**, **[2] drop**, **[3] changes needed** (the answer's note goes back to the loop), and [4] for a loop's pick" (`skills/dev-cycle/SKILL.md:930-931`). Merging waits on "A merge entry: \`keep\` runs \`--merge BRIEF --expect TIP --approved Q-NNN\`" (`:1034`). An `open` answer means "\`open\`: wait" (`:1028`).

**Evidence:** `skills/dev-cycle/SKILL.md:918-933`, `skills/dev-cycle/SKILL.md:1028-1043`

---

## Claim 28: Step 8 (1h): the by-choice reason goes "inside its `briefs:` text, in a parenthesis of its own directly after the brief's path, `(review by choice: REASON)`, never the bare words or a clause of a longer parenthesis"

**Location:** `skills/dev-cycle/SKILL.md:1120-1123`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers consistency with the template (prose only; template pinned unchanged), the riders rule and every reader of records (none parses it). It does not cover a brief that also has a failed rider; both notes sit beside the path, and the riders rule fixes no position, so the two do not conflict.
**Legibility-target:** for-orchestrator-synthesis

The riders rule reads "the record's \`8.\` line names it and the test it failed beside the brief, inside its \`briefs:\` text" (`skills/dev-cycle/SKILL.md:1135-1137`). That is the same placement idiom, with no fixed position. The template is pinned whole by `grep -qxF '8. briefs: <written this iteration, or none>; …'` (`test/scripts/build-loop-orchestrator.bats:800`, `:1642`), and the suite passes (Claim 13).

**Evidence:** `skills/dev-cycle/SKILL.md:1135-1139`, `skills/dev-cycle/SKILL.md:1313`, `test/scripts/build-loop-orchestrator.bats:800`, `test/scripts/build-loop-orchestrator.bats:1642`, `…/fcF1/suites-run.txt`

---

## Claim 29: The new by-choice paragraph sits outside the fingerprinted brief block (commit 061dd9be: "Both passages sit outside the blocks the brief and record conventions are fingerprinted from"; test comment "The paragraph sits below the block the brief convention is fingerprinted from, which ends at this line")

**Location:** `test/scripts/build-loop-orchestrator.bats:557-559`; commit 061dd9be
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief block's end line versus the paragraph's first `review by choice:` line, and both fingerprints. The test checks order only (first `review by choice:` line after the brief block's end), not exclusion from the record block. That holds anyway, since the record block is in step 9.
**Legibility-target:** for-orchestrator-synthesis

The test computes `e="$(grep -n "line a loop's merge changes\." "$K" …)"`, then `c="$(grep -n 'review by choice:' "$K" | head -1 …)"`, then `[ "$c" -gt "$e" ]`. At HEAD, e is 1100 and c is 1103. The fingerprints are unchanged (Claim 8).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:557-559`, `skills/dev-cycle/SKILL.md:1100-1103`, `…/fcF1/migrations-run.txt`

---

## Claim 30: The new bats test asserts what its title and comments say, and each of the three passages has an assertion that fails if it is removed

**Location:** `test/scripts/build-loop-orchestrator.bats:542-566`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helpers (`sect` at `:24` reads a `### ` section to the next `### `, newline-joined and space-squeezed; `want` is a substring check defined in the test), a run at HEAD, and four mutation runs on a `git archive HEAD` extract. It does not cover rewordings that keep every pinned substring.
**Legibility-target:** for-orchestrator-synthesis

`sect() { awk -v h="$1" '$0 == h { on = 1; next } on && /^### / { exit } on' … | tr '\n' ' ' | tr -s ' '; }` (`:24`). The Rules extract is an awk range from `^- \*\*One decision per entry\*\*` to the next bullet or heading (`:562`). Runs:
- **Baseline:** `ok 1`.
- **M1 (step 8 paragraph removed):** `not ok`, "missing: says why in one sentence holding \`review by choice:\`. Its reason is …".
- **M2 (Rules clause removed):** `not ok`, "missing: is applied, one line quoting it … The test governs …".
- **M3 (step 6 rider removed):** `not ok`, "missing: A brief step 7 merges this iteration is not moved in it …".
- **M4b (only the `(review: REASON)` clause reworded):** `not ok`, "missing: A path the floor or a never glob refuses is not a choice …".

The first M4 attempt did not apply: the source wraps "and the\nrecord's". `cmp` confirmed the extract was restored after each run.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:24`, `test/scripts/build-loop-orchestrator.bats:542-566`; `timeout 300 bats --filter 'bounds review by choice' test/scripts/build-loop-orchestrator.bats`, cwd worktree, exit 0, 2026-12-15T06:24:00Z, `…/fcF1/bats-run.txt`; mutations, cwd `…/fcF1/mut`, exits 0/1/1/1/1, 06:24:09Z, `…/fcF1/mutation-run.txt`

---

## Claim 31: Commit messages: 2e2c3ff5, 061dd9be, e808eecc, dd4d0251, 83802212

**Location:** `git log refs/heads/main..HEAD`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each factual "what this commit does" claim. It excludes e808eecc's "one sentence" (known miscount, rubric C3, not re-spent). e808eecc's description of the rider ("waits for the merge of main into WT, or for the next iteration's check") is true of that commit's wording, which 14555a93 replaced.
**Legibility-target:** for-orchestrator-synthesis

Each message matches its commit:
- **2e2c3ff5:** "One case … It fails until the skill text lands". The stat is test-only, +25 lines, and M1-M3 show the pins fail without the text.
- **061dd9be:** "Both passages sit outside the blocks …" holds (Claim 29).
- **e808eecc:** "four changed lines outside tests". The stat is `skills/dev-cycle/SKILL.md | 5 ++++-` (4 added, 1 removed, so four changed lines), plus FP-212 and FP-213. "FP-212 (… fixed in the commit before this one)" holds: its parent's subject is 061dd9be.
- **dd4d0251:** "Size: 53 code lines against main" (Claim 13).
- **83802212:** "answered on two lines of the answers file", which are lines 9 and 11 (Claim 7).

**Evidence:** `git show --stat` of each commit; `docs/human-author/answers-12-14-26.txt:9-11`

---

## Claim 32: Commit messages 14555a93 and 1163216d (fix list, 206 of 206, 60 lines; rubric rows and the fix-drift lite checks)

**Location:** `git log refs/heads/main..HEAD`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change against HEAD's text, the suite count (re-run at HEAD; 1163216d changes only docs/reviews) and the four lite-check lookups. It does not cover the lite check's own run.
**Legibility-target:** for-orchestrator-synthesis

14555a93's A1-A5, C1, C2, C4 and C7 items match Claim 3. The 206/206 and 60-line counts match Claim 13. 1163216d's lookups all hold:
- `docs/dev-cycle.md:51` is "\`patterns/\` from their own checkout".
- The dd table gives the two-of-six split (Claim 7).
- `plan-build-loop-handoff.md:73` holds the unrelated hit (Claim 12).
- `truthrule` refuses the four kinds (Claim 24).

Its stat is the rubric (16/13) and `override-log.md` (+3).

**Evidence:** `docs/dev-cycle.md:51`, `scripts/lib/dev-cycle-read.sh:1009-1019`, `…/fcF1/suites-run.txt`

---

## Claim 33: Criterion 4: no other step of the skill contradicts the three new passages

**Location:** `skills/dev-cycle/SKILL.md` (Rules, steps 6-9; searches for `by choice`, `Policy: review`, `needs the owner`, `git mv`, `closed/`, `(review:`)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the Rules, steps 6, 7, 8 and 9, and step 10's policy-unset text, all read in full, plus the six searches. "No contradiction" does not mean no imprecision (Claims 16, 22, 25). One tension remains (below).
**Legibility-target:** for-orchestrator-synthesis

What I checked:
- **Searches:** `needs the owner` hits only `:124`, `:128` and `:945`, all consistent with the clause (Claim 17). `by choice` and `(review:` appear only in the new paragraph. `git mv` and `closed/` are covered by Claim 21.
- **Step 10's text:** "review files one merge entry per finished loop, which waits on the user" (`:1417-1418`) agrees with 1f.
- **Duplicated sentences:** none.

One tension remains. It is a reading hazard, not a contradiction. The Rules list "their host" as theirs and now say the test governs "an edit to what is theirs" before the act (`:129-135`). Step 8 says a host-run file off the floor and the never line self-merges (`:1115-1116`). A cycle could read a unit editing `install.sh` or `hooks/` as needing a pre-build `you: judgment` entry. The text doesn't say whether "their host" covers repo files that run on the host. This predates the branch for the Rules' list, and the research doc names it as a residual (`docs/working/research-2026-12-15-bound-review-by-choice.md:281`).

**Evidence:** `skills/dev-cycle/SKILL.md:121-146`, `skills/dev-cycle/SKILL.md:749-843`, `skills/dev-cycle/SKILL.md:845-1055`, `skills/dev-cycle/SKILL.md:1057-1139`, `skills/dev-cycle/SKILL.md:1141-1400`, `skills/dev-cycle/SKILL.md:1404-1419`

---

## Claim 34: Research "Invariants": the existing pins (step 8's `review by choice:` sentence, the Rules' test sentences, step 6's `git mv` sentence, the record template's `8.` line) "all stay as they are"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:29`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole `build-loop-orchestrator.bats` suite passing at HEAD. It does not establish byte-identity of every pinned sentence beyond what the pins assert. This is the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

`test/scripts/build-loop-orchestrator.bats:537` still pins "says why in one sentence holding \`review by choice:\`", and the eight-suite run passed 206/206.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:537`, `test/scripts/build-loop-orchestrator.bats:800`, `test/scripts/build-loop-orchestrator.bats:1642`, `…/fcF1/suites-run.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 1b** (`docs/failure-patterns.md:354`): FP-212 says the eight briefs were marked "for quota … or a later change to the owner's files". Two of the eight (override-log pre-filter, lite-review) cite neither, only reach. The six/five/two counts are right.
- **Claim 4** (`docs/reviews/code-review-rubric-…-fix-bound-review-by-choice.md:77-82`): the Confirmed Good rows still hold, but read at HEAD their quote (`SKILL.md:786`, the superseded rider wording) and line refs are 83802212's. HEAD's lines are :788, :930-931, :225-226 and test :800/:1032/:1642.
- **Claim 15** (`docs/working/research-…:73`, `:90`): C3's success line is marked ✓, but the diff also appends three rows to the shared `docs/reviews/override-log.md`, and the brief's status flip is not on the branch yet.
- **Claim 16** (`skills/dev-cycle/SKILL.md:134-137`): the merge is also decided by the brief's `Paths:` allowlist (`scripts/build-loop.sh:1712-1718`) and, for a review brief, by the owner's merge-entry answer; step 7's prose never names "never globs", which act only inside `--merge`.
- **Claim 22** (`skills/dev-cycle/SKILL.md:1108-1109`): "authorizes nothing" holds for the run already spent, but a [3] answer, or an unrecognized answer on a [4] entry, re-dispatches the loop, which is a new spend (`:1038-1040`).
- **Claim 25** (`skills/dev-cycle/SKILL.md:1114-1116`): "a path off the floor and off that line self-merges" omits that the path must also be on the brief's `Paths:` line. `docs/dev-cycle.md:48-49` says so itself.

### Unverifiable
(none)

### Observations (not verdicts)
- Claim 19's residue: under step 9's documented commit-then-merge order, a move staged in step 6 or 7 would be committed before main is merged, and the merge would then succeed (probe case B). So the rider is a safe deferral, not something the documented order forces. Its stated mechanism is true as a conditional.
- Claim 33's reading hazard: the Rules count "their host" as theirs, and the new clause says edits to what is theirs are asked before the act, while step 8 says host-run files off the floor self-merge. The text doesn't say whether "their host" includes repo files that run on the host.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim the diff makes (skill prose, test title and comments, failure-pattern entries, research doc, review records, commit messages) has a verdict backed by the code or text that actually exercises it, and any sentence elsewhere in the skill that the new sentences contradict is reported.
- Answered: yes; no contradiction found, and six imprecisions were verdicted Mostly accurate.
- Out of scope: the research doc's divergent-design matrices and stress tests (judgments, not checkable claims); e808eecc's "one sentence" (rubric C3, as the brief directs); a full re-read of decision-log row 72's D5 text.
- Escalate: nothing blocking. The author may want to tighten Claims 16, 22 and 25 (one clause each) and FP-212's "for quota … or a later change".
- Decisions I made: I ran the eight suites in the worktree (tests write only to temp dirs; `git status` stayed clean) instead of in an extract, and ran the mutations on a `git archive HEAD` extract in my scratch directory. I did not append to `docs/reviews/hallucination-patterns.md` (no Incorrect fabrication, and repo writes are barred).
