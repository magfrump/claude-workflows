# Code Fact-Check Report

**Commit:** dd2a8ba3
**Replication:** k=3
**Repository:** claude-workflows (branch docs/one-clean-pass-ends-loop)
**Scope:** `git diff main...HEAD` at dd2a8ba3 (merge base 39a21299), the four commit messages, and the texts that state or use the exit rule
**Checked:** 2026-12-23
**Total claims checked:** 28
**Summary:** 24 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Three runs of one brief, merged claim by claim: the most severe verdict wins. Runs grouped the claims differently, so a dash in a "Replicate verdicts" line can mean that a run checked the point inside another claim. The last four claims were submitted by pass 2's security review; pass 3's are in `code-fact-check-submitted-claims-2026-12-23-one-clean-pass-ends-loop.md`. Paths under `S/` or a scratch directory are the runs' own logs, which are not kept in the repo.

---

## Claim 1: "`fbbb2a3d` / `05659553`: pr-prep and three guides point there; the quick reference, completion signals and doc-inclusion guide name the exit conditions or the cap gate"

**Location:** `guides/completion-signals.md:76`, `guides/pr-prep-quick-ref.md:51-53`, `guides/pr-review-doc-inclusion.md:35`, `guides/README.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each changed guide points to the rule, and that all 15 relative links on changed `workflows/` and `guides/` lines resolve to a file and heading; does not establish that unchanged guide text elsewhere is current.

"or on the cap gate's written decision (`escalate`: only once the owner has answered)" (`guides/completion-signals.md:76`) agrees with "the branch merges only after the answer" (`workflows/review-fix-loop.md:107`). A script compared every link on an added line with the target's headings and printed "15 links 0 bad".

Execution: `timeout 30 python3 -I anchors.py | sort | uniq -c`, cwd `S`, exit 0, 2026-12-23T22:17Z (approximate).

**Evidence:** `guides/completion-signals.md:76`, `guides/pr-prep-quick-ref.md:51-53`, `guides/pr-review-doc-inclusion.md:35`, `S/anchors.py`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that each guide points to the rule, names the cap decision and has resolving links; does not establish that the quick reference's older steps 3a to 3d match pr-prep in detail." · r3: "Covers the exit statements of `guides/README.md`, `completion-signals.md:76`, `pr-prep-quick-ref.md:51-53` and `pr-review-doc-inclusion.md:35` against the workflow; does not establish that the rest of the quick reference matches pr-prep (its steps c and d predate this branch)."

---

## Claim 2: "Only a confirming pass can end the loop, and the last pass is always run as one. A pass after which a Must Fix or Must Address finding was fixed is followed by another pass, unless it was the last."

**Location:** `workflows/review-fix-loop.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the cap gate, the counter paragraphs, the send-back exemption, "Accept and document", and pr-prep 3b, 3c, 3d and 3e; does not establish that any script enforces it.

- pr-prep 3d says the same: "which the loop's last allowed pass always is" (`workflows/pr-prep.md:245`).
- The gate opens on "When iteration 3 ends without an exit condition met" (`workflows/review-fix-loop.md:93`). A loop that meets exit 3 has met one, so the gate's ban on further fixes does not reach it.
- The send-back pass "is not a counted iteration" (`workflows/review-fix-loop.md:32`) and follows a loop that has already ended.
- "Accept and document" now defers: "the [exit conditions] then decide whether the loop ends" (`workflows/review-fix-loop.md:213`).

**Evidence:** `workflows/review-fix-loop.md:26-47`, `:61-73`, `:91-119`, `:207-222`, `workflows/pr-prep.md:235-268`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers consistency with pr-prep 3d, the counter paragraphs, the gate, "Accept and document" and the send-back exemption; does not establish that a loop ended on exit 2 or 3 qualifies for that exemption." · r3: "Covers the paragraph against the exits, the counter paragraphs, the send-back exemption, the cap gate and "Accept and document"; does not establish what happens to code a split removes after the ending pass (a split is not a fix, so neither the follow-up rule nor the unread line names it)."

---

## Claim 3: "The pass raised no new Must Fix or Must Address finding (one that a fix introduced, or that came back, counts as new), and none is open (the status words say what closes a row)."

**Location:** `workflows/review-fix-loop.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers exit 1 against every status word, the "new vs. regression" paragraph and the override-log filter; does not establish that a reader will see, without following the link, that a filtered finding is outside the tiers.

By the status table (`skills/code-review/references/rubric.md:226-235`), only `Unresolved` and `Open` mean open, and "Any other first word reads as open" (`:222-223`). `Fixed`, `Acknowledged`, `Won't-Fix`, `Deferred`, `Waived`, `Split`, `Carried` and `Accepted-immutable` close a row. If such a row came from an earlier pass, a clean pass meets exit 1. `Carried` leaves a live row in the newer rubric, which is then the one judged.

The parenthesis overrides, for exit 1 only, the later definition of a regression as "introduced by a fix from a prior iteration" (`workflows/review-fix-loop.md:117`). A finding that comes back and matches a `Won't-Fix` or `Accepted-immutable` log row "does **not** enter the Must Fix / Must Address / Consider triage" (`:243`), so it is not a finding of either tier and does not block exit 1. That agrees with "does **not** block exit from the loop" (`:249`).

**Evidence:** `workflows/review-fix-loop.md:67`, `:117`, `:230-249`, `skills/code-review/references/rubric.md:199-240`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that exit 1 states its own meaning of "new"; does not establish that a reader of only `:117`, which keeps "regression" apart from "new", applies it." · r3: "Covers exit 1 against every status word and the qualifying-author-note section; does not establish that a waived Must Fix from an earlier pass is documented (see Claim 5)."

---

## Claim 4: "a finding ships unfixed: this pass raised it and its row was closed without a fix, or it is a Must Address still open"

**Location:** `workflows/review-fix-loop.md:68`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which exits hold for each combination of new, earlier, closed and open findings on a confirming pass; does not establish which exit past loops recorded.

For Must Fix and Must Address findings the exit is right, and it is the only one that holds. But "a finding" has no tier, while the sentences around it say "Must Fix or Must Address finding". A Consider finding that this pass raised and closed as `Won't-Fix` or `Deferred` fits the words. The status table allows both words in "all" tiers (`skills/code-review/references/rubric.md:231`), and `Acknowledged` for 🟢 (`:230`). Two states then meet two exits:

| End state of a confirming pass | Exits that hold |
|---|---|
| No new red or amber, none open; one new Consider row closed `Won't-Fix` | 1 and 2 |
| Last pass, every red and amber fixed, none open; one new Consider row closed `Won't-Fix` | 3 and 2 |

"Consider items never hold the loop; document any that remain as exit 2 documents its findings" (`workflows/review-fix-loop.md:71`) shows the intent. The loop ends either way, so only the record differs: "Tracking convergence" asks "which exit condition ended the loop" (`:119`), and pr-prep's Tracking has a different line for each (`workflows/pr-prep.md:259-261`). At 290fac81 exit 2 read "a Must Address finding stands", which had no such overlap; dd2a8ba3 widened it.

Precise version: "but a Must Fix or Must Address finding ships unfixed: this pass raised it and its row was closed without a fix, or it is a Must Address still open". The new test pins "a finding ships unfixed: this pass raised it…" (`test/skills/review-fix-discipline.bats`, the case "a loop ends after one clean confirming pass…"), so the pin changes with it.

**Evidence:** `workflows/review-fix-loop.md:63-73`, `:119`, `skills/code-review/references/rubric.md:226-235`, `workflows/pr-prep.md:257-262`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers every status word at every tier against the three exits; does not establish that a loop would pick the wrong outcome in practice, since both readings end the loop and lead to Phase 2." · r3: "Covers which end states meet exit 2 as worded, for all three tiers and every status word; does not establish that a reader would take the literal reading over the one line 71 implies."

---

## Claim 5: "Last pass's findings fixed. … each of them is now fixed, and none from an earlier pass is open. The loop ends without a further pass or a cap decision"

**Location:** `workflows/review-fix-loop.md:69-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers red and amber end states of passes 1, 2 and 3 against exits 1 to 3 and the gate; does not cover Consider rows (claim 4) or a send-back after exit 3, whose rubric has no `Loop closed at` line and so gets a cap decision.

Enumeration, red and amber rows only (paraphrased — no quote available because it combines the rules of lines 63 to 73):

| Pass | State after triage and fixes | Outcome |
|---|---|---|
| 1 or 2, with `--loop-pass` | any | another pass |
| 1 or 2, confirming | any red or amber fixed | another pass |
| 1 or 2, confirming | none new, none open | exit 1 |
| 1 or 2, confirming | none fixed, no red open, a new one closed unfixed or an amber open | exit 2 |
| 1 or 2, confirming | a red open | another pass |
| last | none new, none open | exit 1 |
| last | new ones all fixed, none open | exit 3 |
| last | no red open, a new one closed unfixed or any amber open | exit 2 |
| last | a red open | cap gate |

Each row has one outcome. For a waived or split red raised by the pass, that is exit 2.

**Evidence:** `workflows/review-fix-loop.md:61-73`, `:91-111`
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3: "Covers exit 3 for red and amber rows, and that the cap's outcome for such a loop is the same as on main; does not cover the overlap with exit 2 over Consider items (Claim 8)."

---

## Claim 6: "Every other text agrees with the exit rule" (outside `docs/`)

**Location:** `workflows/parallel-worktrees.md:56`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers a `git grep` for exit, clean, converge and "until clean" wording over workflows, guides, patterns, README, AGENTS.md, GEMINI.md, skills, scripts, hooks and the global instructions; does not establish agreement of wording those patterns miss.

No text outside `docs/` states the old rule. Four still describe the end of a loop as "clean", which exits 2 and 3 are not:

- `workflows/parallel-worktrees.md:56`: "review-fix loop, iteration cap and all — and merges as soon as it is clean". It is unchanged by this branch, in a directory the branch edits, and not listed in the research doc. It is the same wording that rubric row A16 fixed in `guides/README.md`. Precise version: "merges as soon as its loop has ended".
- `scripts/build-loop.sh:2488`: "once the review-fix loop is clean". Already tracked as rubric A4.
- `skills/code-review/references/chat-synthesis.md:159`, next-action rule 5. Already tracked as rubric C6.
- `global-instructions/CLAUDE.md:29` ("re-review until clean") and `:58` ("merges as soon as it is clean"). Out of scope by the brief.

`skills/code-review/SKILL.md:457` ("provided more than one clean pass is required, which the exit rule does not") agrees with "One such pass is enough".

**Evidence:** `workflows/parallel-worktrees.md:56-59`, `scripts/build-loop.sh:2488`, `skills/code-review/references/chat-synthesis.md:159`, `global-instructions/CLAUDE.md:29`, `:58`
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers statements of when a loop may stop; does not establish that every shorthand is gone: four places still call a finished loop "clean"." · r3: "Covers a grep of all tracked files outside docs/, archive/ and runs/ for exit wording; does not establish that loose uses of "clean" fit exits 2 and 3: `workflows/parallel-worktrees.md:56` ("merges as soon as it is clean") and `scripts/build-loop.sh:2488` keep it, and only the second is recorded for follow-up."

---

## Claim 7: "a fix made without that edit is marked by the next pass in step 3d.2, by ID"

**Location:** `workflows/pr-prep.md:181`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with step 3d.2 and with the limit for the pass that ends the loop; does not establish that loops do it.

Step 3d.2 says "Mark each, by ID, in its rubric Status cell" (`workflows/pr-prep.md:238`). Where no next pass exists, `workflows/review-fix-loop.md:63` requires that "each fixed row says so in the rubric" before the loop ends.

**Evidence:** `workflows/pr-prep.md:181`, `:238`, `workflows/review-fix-loop.md:63`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement with the exit section; does not establish that anything checks the rubric's rows after the ending pass." · r3: "Covers 3b against 3d.2 and the exit conditions; does not establish that a loop does the marking."

---

## Claim 8: "a loop that a later session continues takes the range the skill's Step 1 gives"

**Location:** `workflows/pr-prep.md:235`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Step 1's loop-pass default range; does not cover a continued loop's confirming pass, which keeps the full branch.

Step 1: "On a `--loop-pass` run with none of the flags above, review only what changed since this loop's last review", with the scope `<sha>..HEAD` when the stamp is an ancestor of HEAD and differs from it (`skills/code-review/SKILL.md:112-125`).

**Evidence:** `skills/code-review/SKILL.md:112-135`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the three phrases against the skill's Step 1, Fact-Check Gate and first-red short-circuit; does not establish what a run with a user present does (there the gate asks)." · r3: "Covers the three phrases against SKILL.md Step 1, the Fact-Check Gate and the first-red short-circuit; does not establish that agents follow them."

---

## Claim 9: "In a run with no user, a pass started without the flag does not become a loop pass when its fact-check finds errors; the skill's Fact-Check Gate says what runs next."

**Location:** `workflows/pr-prep.md:246`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the gate's no-user branch and the short-circuit's trigger; does not cover a run with a user, who may choose "Fix first" or "Skip critics".

"In /away mode or any run with no user to answer … do not ask: take **Continue**" and "the full panel runs, which a terminal pass needs" (`skills/code-review/SKILL.md:691`). The short-circuit "Applies **only** when `--loop-pass` was passed" (`:695`), and "The terminal pass never short-circuits" (`:732`).

**Evidence:** `skills/code-review/SKILL.md:678-736`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the three phrases against the skill's Step 1, Fact-Check Gate and first-red short-circuit; does not establish what a run with a user present does (there the gate asks)." · r3: "Covers the three phrases against SKILL.md Step 1, the Fact-Check Gate and the first-red short-circuit; does not establish that agents follow them."

---

## Claim 10: "Tracking" gives one outcome line for each way a loop ends, and the checklist follows it

**Location:** `workflows/pr-prep.md:257-271`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the match between exits 1 to 3, the cap gate and the four Tracking lines; does not cover the Consider overlap of claim 4, where two lines could apply.

"Converged cleanly" is exit 1, "Last pass's findings fixed" is exit 3, and "Known issues or the cap gate" is exit 2 or the gate. The fourth line is for fixes no pass read, which `workflows/review-fix-loop.md:63` requires. The checklist's "with the TODO, revisit trigger or reference its rubric status word calls for" matches the table's last column (`skills/code-review/references/rubric.md:226-235`); an `Open` amber calls for "nothing" there, and exit 2 asks for its Author note.

**Evidence:** `workflows/pr-prep.md:257-271`, `workflows/review-fix-loop.md:63-69`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that each exit and the cap gate have an outcome form and a checklist line; does not establish that a Must Fix waived in an earlier pass is listed anywhere but its rubric and override-log rows (exit 1's line and the checklist name only Must Address), nor that the known-issues form gives the iteration count "Tracking convergence" asks for." · r3: "Covers agreement with the exit conditions, the cap gate and "Tracking convergence"; does not establish that a Must Fix waived on an earlier pass is listed anywhere when a later pass is clean (the checklist line names Must Address only, and exit 1 asks for no list)."

---

## Claim 11: "The three new cases … fail on the texts at 39a21299 and pass on the new ones."

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three new cases on main (d1d2ec8f) and on the branch, and that each new assertion can fail; does not establish that the restatement check catches a rewording outside its six fixed phrases.

On a `git archive main` copy with the new test file, cases 6, 7 and 8 fail and the other seven pass (exit 1). On the branch all ten pass (exit 0). Since 39a21299, main has changed none of the texts these cases read (`git diff --stat 39a21299 main -- workflows guides test skills` lists only `guides/subtraction-checklist.md` and two `test/scripts` files). Fifteen single edits on a scratch copy, at least one for each assertion, each failed with the matching message.

Execution: `timeout 100 bats test/skills/review-fix-discipline.bats`, cwd `W` (exit 0) and `S/old` (exit 1), 2026-12-23T22:15:39Z; `timeout 500 python3 -I ../mut.py`, cwd `S/new`, exit 0, 2026-12-23T22:18:07Z.

**Evidence:** `test/skills/review-fix-discipline.bats:86-135`, `S/new.log`, `S/old.log`, `S/mut.txt`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that the three cases pass at HEAD, fail on the old texts, and that each assertion can fail; does not establish that a restatement in other words would be caught (the last check is a list of fixed phrases)." · r3: "Covers old-fails and new-passes for cases 6, 7 and 8, and that each assertion can fail; does not establish that a pin holds exit 3's own condition (changing "each of them is now fixed, and none from an earlier pass is open" fails nothing), or that a restatement in new words is caught (the check matches six known phrases)."

---

## Claim 12: "`scripts/hermeticity-lint --root .` passes. `scripts/confine-tests.sh --probe` exits 3; its first line is …"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:57-58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both commands in this container; does not establish that the author's test runs went through `scripts/run-tests.sh`.

The lint exited 0 ("144 test file(s) checked, no unstubbed network spawns"). The probe exited 3 and began "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."

Execution: `timeout 100 scripts/hermeticity-lint --root .` (exit 0) and `timeout 60 scripts/confine-tests.sh --probe` (exit 3), cwd `W`, 2026-12-23T22:16Z (approximate).

**Evidence:** `S/lint.log`, `S/confine.log`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the old-text failures, the lint and the confinement probe; does not establish which runner the author's own past runs used." · r3: "Covers the lint and the probe in this sandbox; does not establish which runner the author used."

---

## Claim 13: "What exists": the places that stated the exit on main, and what each said

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:10-21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed place against main; does not establish that the list is complete (it says "main places"; claim 6 names one more).

On main: "No Must Fix items remain and every Must Address item is resolved or acknowledged" (rule 1), the same in step 3e, "Final review loop introduced no new Must Fix or Must Address findings" beside two lines that restate rule 1, "not converging after 3–4 loops" in the quick reference, "either resolved or explicitly acknowledged" in completion signals, "Must Address items resolved" in the doc-inclusion guide, and "and exit the loop" under "Accept and document" (`git show main:<file>`). The rubric line quoted is there: "shipping on it is review-fix-loop's exit 2" (`skills/code-review/references/rubric.md:646`).

**Evidence:** `main:workflows/review-fix-loop.md:65`, `:208`, `main:workflows/pr-prep.md:154`, `:255`, `:265-267`, `main:guides/pr-prep-quick-ref.md:51-54`, `main:guides/completion-signals.md:76-77`, `main:guides/pr-review-doc-inclusion.md:35`, `main:guides/README.md:15`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers each table row against main's text and the three invariants; does not establish that the list is complete, which it does not claim ("The main places")." · r3: "Covers each table row against main, the exit 2 number, the anchor's users and the unchanged cap, gate, split and drift-check texts; does not establish that the table is complete, which "the main places" does not claim."

---

## Claim 14: Invariants: "the skill and two tests link to its anchor"; the cap, gate, split rules and drift check do not change; two clean passes are not required

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:25-27`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the diff of `workflows/review-fix-loop.md` and the files naming the anchor; does not establish the owner's wording beyond the archive entry `Q-397: [1]`.

The anchor is named by `skills/code-review/SKILL.md`, `test/skills/review-fix-discipline.bats` and `test/skills/code-review-factcheck-replication.bats`. The diff of the workflow touches the exit section, "Tracking convergence", "Accept and document" and one clause of "Relationship to the hard cap"; it changes no line of the cap, gate, split or drift-check sections (paraphrased — no quote available because the claim is about absent changes).

**Evidence:** `skills/code-review/SKILL.md:451`, `:731`, `test/skills/code-review-factcheck-replication.bats:160`, `docs/working/questions-archive.md:11763`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers each table row against main's text and the three invariants; does not establish that the list is complete, which it does not claim ("The main places")." · r3: "Covers each table row against main, the exit 2 number, the anchor's users and the unchanged cap, gate, split and drift-check texts; does not establish that the table is complete, which "the main places" does not claim."

---

## Claim 15: "FP-085, FP-093 (the two that bear on this work, of 16 entries …; most of the rest only cite a file with `review-fix-loop` in its name)"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:35-37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count, the two entries and the reason for the rest; does not judge whether another entry also bears on the work.

The pattern matches 16 `FP-` entries (17 lines with the cause table's row). Ten of the other 14 match only through a `…-review-fix-loop.md` reference. FP-093 reads "three-instruction-surfaces-contradict-the-conditional-rule", FP-085 "k3-uniformity-clause-read-as-license-for-lean-briefs". Main's exit 2 did cover "Must Address or Consider items persist", as the FP-085 bullet says.

Execution: `grep -E '^- \*\*FP-' docs/failure-patterns.md | grep -cE 'instruction-drift|review-fix-loop|exit.rule|contradict'`, cwd `W`, exit 0, printed 16, 2026-12-23T22:14Z (approximate; output in this run's transcript only, not saved to a file).

**Evidence:** `docs/failure-patterns.md:227`, `:235`, `main:workflows/review-fix-loop.md:66`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the count and the description; does not establish that no other entry bears on the work." · r3: "Covers the count, the reason each entry matched and the reading of FP-085 and FP-093; does not establish that none of the other 14 bears on the work."

---

## Claim 16: "What changed", items 1 to 5, and the three choices

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:41-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the summaries against the workflow text and the count of 50 loops; does not cover the Consider overlap (claim 4), and "false for exits 2 and 3" does not hold for a pass that ends on exit 2 only because an earlier amber is still open.

- The rider sentence is word for word the one drafted in `docs/working/research-2026-12-22-fix-discipline-passes.md`, "For the dev cycle" item 2.
- The override-log row reads "Revisit trigger: the next edit of step 3d" (`docs/reviews/override-log.md:1064`).
- "The last pass of all 50 loops … made three fact-check runs": every run pattern in the source ends in 3 ("'1, 3, 3': 22, '1, 3': 13, '1, 1, 3': 11" and four single ones, 50 in all; `docs/working/research-2026-12-22-fix-discipline-passes.md:316`).

**Evidence:** `workflows/review-fix-loop.md:63-69`, `workflows/pr-prep.md:235-268`, `docs/working/research-2026-12-22-fix-discipline-passes.md:316`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers each item against the diff, both probes' text on main and the pass counts; does not establish that exit 2 is free of overlap for Consider rows (claim 7)." · r3: "Covers the summary against the diff; its exit 2 sentence is true of the text but does not mention the overlap in Claim 8."

---

## Claim 17: "Both are one-off review probes of the launcher's manifest (`cc-isolated.sh --bless`); the second also reads the firewall's listing. `git grep apir5-probe` finds them named only under `docs/`."

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:46`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both scripts' text on main and every tracked file at HEAD; does not cover untracked files or other branches.

The first says "Temporary review harness (api-consistency r5). Not committed." and runs `bash "$T/cfg/cc-isolated.sh" --bless`. The second runs the same command and also `bash ./init-firewall.sh --print-entries`. Both came in with 98734bae.

Execution: `git grep -n apir5 -- ':!docs'`, cwd `W`, exit 1 (no match), 2026-12-23T22:17Z (approximate; no output to save).

**Evidence:** `main:.apir5-probe.sh:1-86`, `main:.apir5-probe2.sh:1-69`
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3: "Covers what the two scripts run and who names them; the probes themselves were not run."

---

## Claim 18: "For the dev cycle" items 1 and 2: the two quotations

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:62-63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quotations and the worked example; does not judge the suggested replacements.

Rule 5 reads "**merge** — 0 🔴 items AND ≤2 🟡 items open without a qualifying author note." (`skills/code-review/references/chat-synthesis.md:159`), and its example "0 🔴, 1 🟡 → rule 5" gives "merge" (`:176`). The prompt line reads `"handoff: ready", once the review-fix loop is clean` (`scripts/build-loop.sh:2488`).

**Evidence:** `skills/code-review/references/chat-synthesis.md:159`, `:176`, `scripts/build-loop.sh:2488`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2: "Covers the counts and both quotations; does not establish the forecast that more loops will reach the cap."

---

## Claim 19: "11 stopped after a second pass with findings. Ten of them fixed at least one and would now run a third pass"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 11 rubrics at their merges; does not establish "more loops will reach the cap", which is a forecast.

The source prints "two-pass loops whose second pass had a red or amber row: 11" (`docs/working/research-2026-12-22-fix-discipline-passes.md:325`). In the rubrics of those 11 merges, ten have a second-pass row marked `Fixed`. The exception is 9e746c8f, whose second-pass rows A6 to A8 read `Accepted-immutable`, `Accepted-immutable` and `Acknowledged`.

Execution: `timeout 60 python3 -I ten.py > ten.txt`, cwd `S`, exit 0, 2026-12-23T22:17Z (approximate).

**Evidence:** `docs/working/research-2026-12-22-fix-discipline-passes.md:325`, `S/ten.txt`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the counts and both quotations; does not establish the forecast that more loops will reach the cap." · r3: "Covers the counts and quotations; does not establish the forecast that more loops will reach the cap, or that the ten could not have acknowledged instead."

---

## Claim 20: "Fixing an amber before the last pass costs another pass; acknowledging it does not."

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a confirming pass before the last; does not cover a `--loop-pass` pass, which another pass always follows.

A fixed amber meets "is followed by another pass, unless it was the last" (`workflows/review-fix-loop.md:63`). An acknowledged one meets exit 2: "this pass raised it and its row was closed without a fix" (`:68`).

**Evidence:** `workflows/review-fix-loop.md:63-68`
**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 21: Rubric rows marked Fixed hold in the current text

**Location:** `docs/reviews/code-review-rubric-2026-12-23-one-clean-pass-ends-loop.md` (row A2)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers rows A1 to A3, A5 to A17, C1 to C5 and C8 to C11 against HEAD; does not re-judge their tiers.

Subject: the loop's own record. All hold except the second half of A2: "exits overlap when a Consider item is left", "Fixed in 05659553". It was fixed there, but dd2a8ba3 brought part of it back: a Consider row the pass raised and closed without a fix again meets exit 2 beside exit 1 or 3 (claim 4). A Consider row left open no longer does. The first half of A2 (fixes no pass read) is fixed.

Checked for the rest (paraphrased — no quote available because the check spans 24 rows): A11 by the status-words link in exit 1, A12 by "or that came back, counts as new", A13 by the removed "This exit, a `🟡 CONDITIONAL PASS`", A14 by the restatement check reading both files, A15 to A17 by the edited lines, C8 by the `escalate` clause in both places, C10 by the "fixes made after the pass that ends the loop" sentence.

**Evidence:** `workflows/review-fix-loop.md:63-71`, `workflows/pr-prep.md:181`, `:257-268`, `test/skills/review-fix-discipline.bats:113-126`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers row A2's second half against the text at HEAD; does not dispute its first half or any other `Fixed` row of A1 to A17 and C1 to C11, each of which holds in the current text." · r3: "Covers whether each "Fixed" row holds in the text at dd2a8ba3; the other fixed rows (A1, A3, A5 to A17, C1 to C5, C8 to C11) do."

---

## Claim 22: Commit messages

**Location:** dd2a8ba3, 290fac81, 05659553, fbbb2a3d
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the factual statements in the four messages, apart from the three points already recorded as rubric C12; does not cover statements about agents' runs beyond what the committed reports show.

Subject: the loop's own records. "Size: 251 code lines against main" matches the numstat of `main...290fac81` outside `docs/` (86 + 69 + 3 + 5 + 2 + 47 + 20 + 19 = 251); at HEAD it is 258. "No red, seven ambers" matches rows A11 to A17. "The three single-run fact-check reports are not committed" is right: none is in the tree. dd2a8ba3's "exit 2 takes any finding its pass closed without a fix" is an accurate account of the text, and is the cause of claim 4.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-one-clean-pass-ends-loop.md`, `docs/reviews/code-fact-check-report-2026-12-23-one-clean-pass-ends-loop.md`

---

## Submitted Claims
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what each message says its diff and the pass 2 records hold; does not establish that the wider exit 2 is free of overlap (claim 7). The overstatements in fbbb2a3d and 05659553 are already rubric row C12 and are not repeated here." · r3: "Covers these statements; the overstatements in fbbb2a3d and 05659553 are already recorded as rubric row C12 and were not counted again."

---

## Claim 23: "Tracking convergence", "Accept and document" and "without an exit condition met"

**Location:** `workflows/review-fix-loop.md:119`, `:213`, `:222`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the exit section and the gate; does not establish how "Accept and document" is recorded for a Must Fix in /active mode.
**Legibility-target:** for-orchestrator-synthesis

"then decide whether the loop ends" (`workflows/review-fix-loop.md:213`) replaces main's "and exit the loop". The gate's own text is unchanged by the diff: "When iteration 3 ends without an exit condition met, the loop is paused at the cap" (`:93`).

**Evidence:** `workflows/review-fix-loop.md:93`, `:119`, `:213`, `:222`
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 24: "Changed links and anchors resolve"

**Location:** `workflows/review-fix-loop.md:63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 15 links on added lines of the two workflows and four guides, file and anchor; does not cover links under docs/ or on unchanged lines.
**Legibility-target:** for-orchestrator-synthesis

A script that turns each heading into its anchor found a target for all 15 (paraphrased — no quote available because the result is a count from a script that covers every added line). Command: `python3 -I /tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/f3/links.py`, cwd /workspace/.worktrees/wt-2026-12-23-one-clean-pass-ends-loop, exit 0, 2026-12-23T22:18Z.

**Evidence:** `workflows/review-fix-loop.md:61`, `workflows/pr-prep.md:255`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/f3/links.txt`
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none

---

## Claim 25: "No exit from 1 to 3 accepts a loop that fixed a Must Fix or Must Address finding after a pass that was not its last allowed one."

**Submitted by:** security-reviewer (S1)
**Location:** `workflows/review-fix-loop.md:63-69`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text of the limits and the three exits; does not cover a Consider finding fixed after such a pass, which may go unread but must be named in the outcome line, or enforcement by any script.

The exits apply "Within those limits" (`:65`), and one limit is "A pass after which a Must Fix or Must Address finding was fixed is followed by another pass, unless it was the last" (`:63`).

**Evidence:** `workflows/review-fix-loop.md:63-69`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the text's rule for a fix made after a given pass and before the loop ends; does not establish enforcement (no script checks it) or cover Consider fixes, which may follow any ending pass." · r3: "Covers the text of the limits and exits; does not establish enforcement, and Consider fixes are outside the claim."

---

## Claim 26: "None of exits 1 to 3 closes a red without a fix, a split-off tracked item or the owner's `Q-NNN`."

**Submitted by:** security-reviewer (S2)
**Location:** `workflows/review-fix-loop.md:67-69`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the status words that close a red and exits 1 to 3; does not establish that a script checks them.

The conclusion holds for the finding itself, but the list leaves out one word: "A 🔴 closed by anything but `Fixed`, `Split` or `Carried` needs the owner's `Q-NNN`" (`skills/code-review/references/rubric.md:237`). `Carried` closes only the old rubric's row, and the finding then needs its own row or closing word in the newer rubric (`:260`), so no red escapes through it. Precise version: add "or a `Carried` row whose finding continues in the newer rubric". This is wording in the submitted claim, not a fault in the branch's text.

**Evidence:** `skills/code-review/references/rubric.md:226-240`, `:242-260`, `workflows/review-fix-loop.md:67-69`
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every status word open to a red; does not establish enforcement, and `Carried` also closes a red's old row without any of the three, though its new row stays subject to the exits." · r3: "Covers the exits and the status words for a red finding; a fourth word, `Carried`, closes a red row in an old rubric, but the red stays in the newer one, which the loop then reads. Does not establish that a script checks any of this."

---

## Claim 27: "A last pass run with `--loop-pass` satisfies none of the three exits."

**Submitted by:** security-reviewer (S3)
**Location:** `workflows/review-fix-loop.md:63`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text only; such a loop would reach the cap gate, and nothing here detects the mistake by script.

"Only a confirming pass … can end the loop" (`:63`), and a confirming pass is the one run "**without**" the flag (`workflows/pr-prep.md:245-246`).

**Evidence:** `workflows/review-fix-loop.md:63-73`, `workflows/pr-prep.md:243-247`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the text's rule; does not establish that a script would notice such a pass." · r3: "Covers the text; does not establish what a loop does next in that case, which no sentence states."

---

## Claim 28: "No tracked file outside docs/ names either deleted probe script."

**Submitted by:** security-reviewer (S4)
**Location:** `.apir5-probe.sh`, `.apir5-probe2.sh` (deleted)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers tracked files at dd2a8ba3 for the string `apir5`; does not cover a glob that would match the files without naming them.

Execution: `git grep -n apir5 -- ':!docs'`, cwd `W`, exit 1 (no match), 2026-12-23T22:17Z (approximate; no output to save).

**Evidence:** paraphrased — no quote available because the claim covers absence (no matching grep results)
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers tracked files at HEAD; does not cover untracked files or other branches." · r3: "Covers tracked files at dd2a8ba3 by name; does not cover untracked files or other branches."

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 4**: "a finding ships unfixed: this pass raised it and its row was closed without a fix, or it is a Must Address still open"
- **Claim 6**: "Every other text agrees with the exit rule" (outside `docs/`)
- **Claim 21**: Rubric rows marked Fixed hold in the current text
- **Claim 26**: "None of exits 1 to 3 closes a red without a fix, a split-off tracked item or the owner's `Q-NNN`."

### Unverifiable
None.

## Escalations

- `workflows/review-fix-loop.md:68` (r3; addressee: orchestrator): exit 2's missing tier is a re-fire of rubric row A2. Rubric row A18.
- `workflows/pr-prep.md:267` (r3; addressee: security-reviewer): a Must Fix waived on an earlier pass is not named at the merge. Raised by both critics; rubric row C13.
- `workflows/parallel-worktrees.md:56` (r2, r3; addressees: orchestrator, api-consistency-reviewer): "as soon as it is clean". Rubric row A19.

## Verdict stability

- Clusters: 28. Clusters where the runs that raised the claim disagreed: 2.
- Claim 6: r1=Mostly accurate · r2=Verified · r3=Verified
- Claim 26: r1=Mostly accurate · r2=Verified · r3=Verified
- Agreement rate: 26/28. The runs drew claim borders differently, so this counts agreement on what each run raised, not on coverage.
