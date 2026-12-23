# Code Fact-Check Report

**Commit:** fbbb2a3d
**Replication:** k=1 (loop pass, decision 031)

**Repository:** /workspace/.worktrees/wt-2026-12-23-one-clean-pass-ends-loop (branch docs/one-clean-pass-ends-loop)
**Scope:** `git diff main...HEAD` (merge base 39a21299) and the message of fbbb2a3d
**Checked:** 2026-12-23
**Total claims checked:** 23
**Summary:** 15 verified, 6 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

**Provenance for every `executed` claim.** `W` is the worktree above. `S` is `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/fc1`. All runs were on 2026-12-23, 13:29 to 13:32 -08:00 or a few minutes later. `S/old` is `git archive 39a21299` with the branch's copy of the bats file put over it. Output stays in `S`, because this run may write only this report in the worktree.

| Run | Command | Working directory | Exit | Output |
|---|---|---|---|---|
| new | `timeout 300 bats test/skills/review-fix-discipline.bats` | `W` | 0 | `S/new.txt` |
| old | the same | `S/old` | 1 | `S/old.txt` |
| lint | `timeout 300 scripts/hermeticity-lint --root .` | `W` | 0 | `S/lint.txt` |
| probe | `timeout 100 scripts/confine-tests.sh --probe` | `W` | 3 | `S/probe.txt` |
| count | `timeout 300 python3 -I S/count.py` (the script in the 12-22 doc's appendix) | `W` | 0 | `S/count.txt` |
| links | `python3 -I S/links.py` (every relative link on an added Markdown line) | `W` | 0 | `S/links.txt` |

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "The exit was stated in six places before this change"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:10-18`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six listed places at 39a21299 and a search of workflows, guides, patterns, README, AGENTS.md, skills and scripts; does not establish that historical text under `docs/` agrees.
**Legibility-target:** for-author

The six places exist and say what the table says, with two gaps.

First, a seventh passage lets a loop end, and it still stands. In the stuck-loop section, `workflows/review-fix-loop.md:210` reads: "\"Accept and document\" — record the finding as a known limitation in the PR description and exit the loop." Line 213 lets an unattended loop take it: "take \"Apply the deeper fix\", or \"Accept and document\" when the structural fix is out of this unit's scope and the finding is below Must Fix." It does not point to the exit conditions. On pass 2, with one finding accepted and others fixed, it says to exit, while the new exit 2 says "otherwise another pass follows" (`workflows/review-fix-loop.md:66`).

Second, the table's last row says "findings fixed or acknowledged" for both guides. The old `guides/pr-review-doc-inclusion.md` said only "(no Must Fix items, Must Address items resolved)", with no acknowledgement.

No other live text outside `docs/` states the old rule (paraphrased — no quote available because this is an absence of grep hits). Informal wording such as "iterate until clean" (`workflows/pr-prep.md:154`) and "once the review-fix loop is clean" (`scripts/build-loop.sh:2488`) does not define the exit.

One new difference between the pointers: `workflows/pr-prep.md:267` accepts "or on the cap gate's written decision", but `guides/completion-signals.md:76` asks only "Did the loop end on one of its [exit conditions]", so a loop that ended at the cap gate answers "no" there.

**Evidence:** `workflows/review-fix-loop.md:63-70`, `workflows/review-fix-loop.md:204-213`, `workflows/pr-prep.md:255-267`, `guides/completion-signals.md:76`, `scripts/build-loop.sh:2488`

---

## Claim 2: "`skills/code-review/` links to the exit conditions and does not state the old rule"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:20`, `:60`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers SKILL.md and its `references/`; does not establish how a running review reads those texts.
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:451` has "(whose exit rule is [review-fix-loop.md's](../../workflows/review-fix-loop.md#exit-conditions-iterations-13))", and line 731 links the same anchor. Line 457 agrees with the new rule: "provided more than one clean pass is required, which the exit rule does not." No line says a loop may stop once findings are fixed (paraphrased — no quote available because this is an absence of grep hits).

**Evidence:** `skills/code-review/SKILL.md:448-463`, `skills/code-review/SKILL.md:729-731`, `skills/code-review/references/rubric.md:644-647`

---

## Claim 3: "Its `references/rubric.md` calls shipping on a conditional pass \"review-fix-loop's exit 2\", so exit 2 keeps its number"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number and meaning of the reference; does not establish that every conditional pass may ship before pass 3 (the new exit 2 narrows that).
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/references/rubric.md:646`: "(shipping on it is review-fix-loop's exit 2, which says what each open row needs)". The new exit 2 still says "This exit, a `🟡 CONDITIONAL PASS`, needs a filled `Author note` in every open 🟡 row" (`workflows/review-fix-loop.md:66`).

**Evidence:** `skills/code-review/references/rubric.md:646`, `workflows/review-fix-loop.md:66`

---

## Claim 4: "The heading \"Exit conditions (iterations 1–3)\" stays: the skill and two tests link to its anchor"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:24`, `:30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading, the skill's links and the two test files that pin them; does not count the new links this branch adds.
**Legibility-target:** for-orchestrator-synthesis

The heading is at `workflows/review-fix-loop.md:61`. `test/skills/code-review-factcheck-replication.bats:160` greps `workflows/review-fix-loop.md#exit-conditions-iterations-13`, and `test/skills/review-fix-discipline.bats:212` greps `'### Exit conditions (iterations 1–3)'`. The latter case also fails if the skill restates a clean-pass count, which is the "test that keeps it so".

**Evidence:** `workflows/review-fix-loop.md:61`, `test/skills/code-review-factcheck-replication.bats:160`, `test/skills/review-fix-discipline.bats:206-218`

---

## Claim 5: "The cap, the split rules and the fix-drift check do not change"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the text of the cap gate, split and drift sections and which third passes reach the gate; does not establish how often the changed case occurs.
**Legibility-target:** for-author

The split and drift sections are untouched, and between the "Iteration 4" heading and "Fix discipline" only the "Tracking convergence" sentence changed (paraphrased — no quote available because the evidence is an empty diff elsewhere).

One case now reaches the gate that did not before: a third pass run with `--loop-pass` that raises nothing and leaves nothing open. Old exit 1 held for it ("No Must Fix items remain and every Must Address item is resolved or acknowledged"). Now exit 1 needs a pass "run as the confirming pass", exit 2 needs that "Must Address or Consider items persist", and exit 3 needs a pass that "raised Must Fix or Must Address findings". Then: "If none of these conditions holds at the end of iteration 3, you have hit the cap" (`workflows/review-fix-loop.md:65-70`). So a clean third loop pass with no Consider item needs a cap decision, while one with findings that were fixed does not. None of the 50 counted loops ran three loop passes in a row (`run patterns` in `S/count.txt`).

**Evidence:** `workflows/review-fix-loop.md:61-70`, `workflows/review-fix-loop.md:88-116`, `S/count.txt`

---

## Claim 6: "Two clean passes in a row are not required (Q-397 `[1]`, the owner's earlier answer)"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the answer and the new text; does not establish anything about decision 031's wider policy.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/questions-archive.md:11763` reads "Q-397: [1]", and Q-504's entry says "You settled a nearby point in Q-397 [1]: two clean passes in a row are not required." The new exit 1 says "One such pass is enough." (`workflows/review-fix-loop.md:65`).

**Evidence:** `docs/working/questions-archive.md:11761-11777`, `workflows/review-fix-loop.md:65`

---

## Claim 7: "Failure-pattern grep: FP-085, FP-093 (keywords `instruction-drift|review-fix-loop|exit.rule|contradict`)"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:34`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the named keywords return from `docs/failure-patterns.md`; does not judge which hits matter here.
**Legibility-target:** for-author

Both entries are hits, but the keywords return 16 entries, not two, among them FP-073, FP-084, FP-126, FP-138 and FP-197 to FP-206 (counted with `grep -iE`; several match only on a file name). `workflows/research-plan-implement.md:139` defines the value as "a comma-separated list of FP-NNN IDs that the grep returned". The precise version says that two of the 16 hits bear on this work.

**Evidence:** `docs/failure-patterns.md:227`, `docs/failure-patterns.md:235`, `workflows/research-plan-implement.md:139-141`

---

## Claim 8: "FP-093: three instruction texts contradicted one rule" and "FP-085: a rule about one case was read as permission for less in another"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:35-36`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two descriptions and the statement that exit 2's old wording fitted a loop with one Consider item left; the claim that exit 2 "now excludes" such a pass is Claim 10.
**Legibility-target:** for-orchestrator-synthesis

FP-093 is "three-instruction-surfaces-contradict-the-conditional-rule"; its commit 49de1ec says three surfaces "now cross-reference Step 1's conditional diff-delivery rule instead of contradicting it". FP-085 is "k3-uniformity-clause-read-as-license-for-lean-briefs"; its commit 8f49ed6 says the clause "was read as license for lean generic replicate briefs". The old exit 2 read "No Must Fix items remain, but Must Address or Consider items persist", which one leftover Consider item meets.

**Evidence:** `docs/failure-patterns.md:227`, `docs/failure-patterns.md:235`, commits 8f49ed6 and 49de1ec

---

## Claim 9: Exit 1 as described ("asks for a confirming pass that raised no new Must Fix or Must Address finding, with none open")

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match between the description and exit 1's text; does not establish that all third-pass cases are covered (Claim 5).
**Legibility-target:** for-orchestrator-synthesis

`workflows/review-fix-loop.md:65`: "raised no new Must Fix or Must Address finding, and none is open", and "A pass whose findings were fixed after it is followed by another pass, unless it was the third (exit 3)."

**Evidence:** `workflows/review-fix-loop.md:65`

---

## Claim 10: "It now excludes a pass whose findings were fixed" / "exit 2 no longer covers a pass whose findings were fixed"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:36`; commit fbbb2a3d's message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers exit 2's wording before and at the third pass; does not establish which exit a loop would record when two hold.
**Legibility-target:** for-author

The exclusion holds only before the third pass: "Before the third pass, this exit is only for a pass after which no Must Fix or Must Address finding was fixed" (`workflows/review-fix-loop.md:66`). At the third pass, exit 2 still covers a pass whose findings were fixed if a Consider item remains, and exit 3 then holds as well. The research doc states the qualifier correctly at line 41; line 36 and the commit message leave it out.

**Evidence:** `workflows/review-fix-loop.md:66-68`, `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:41`

---

## Claim 11: "Exit 3 is new text for what already happened … Under the old text exit 1 covered it"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:42`; commit fbbb2a3d's Notes
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old exit 1 and what the 50 counted loops did; does not establish that the old pr-prep checklist allowed it (it did not, which is the conflict Q-504 settled).
**Legibility-target:** for-orchestrator-synthesis

The old exit 1 needed only "No Must Fix items remain and every Must Address item is resolved or acknowledged", at the end of any iteration, the third included. The count run prints "at cap 21 … asked 2" for the 50 new loops: 21 ended on a third or later pass that raised red or amber rows, and 2 ended a dispatch asking about the cap. The requirement that the outcome line say no pass read the fixes is new, as the commit says.

**Evidence:** `git show 39a21299:workflows/review-fix-loop.md` (rule 1), `workflows/review-fix-loop.md:68`, `S/count.txt`

---

## Claim 12: "`workflows/pr-prep.md` step 3e and its checklist, and the three guides, point to the exit conditions" (commit: "point there instead of restating it")

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:43`; commit fbbb2a3d's message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five pointers and what text remains beside them; does not judge whether the remaining lines should go.
**Legibility-target:** for-author

All five pointers are there. "Instead of restating it" holds for the three guides and step 3e, but pr-prep's checklist keeps two lines that carry the old rule's content: "- [ ] No Must Fix findings remain open" and "- [ ] All Must Address findings are resolved or acknowledged with a discoverable TODO or a concrete revisit trigger, and listed in the PR description" (`workflows/pr-prep.md:265-266`). They are closure checks that sit beside the pointer and do not say when to stop. The new test's title, "do not restate them", is backed only by a grep for two removed phrases (`test/skills/review-fix-discipline.bats`, the case's last `if`).

**Evidence:** `workflows/pr-prep.md:255`, `workflows/pr-prep.md:262-271`, `guides/completion-signals.md:76`, `guides/pr-prep-quick-ref.md:51-53`, `guides/pr-review-doc-inclusion.md:35`

---

## Claim 13: "In a run with no user, a pass started without the flag does not become a loop pass when its fact-check finds errors; the skill's Fact-Check Gate says what runs next"

**Location:** `workflows/pr-prep.md:246`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill's text on the gate and the short-circuit; does not establish that running loops obey it (four counted loops did not).
**Legibility-target:** for-orchestrator-synthesis

The gate says: "In /away mode or any run with no user to answer … do not ask: take **Continue** … and the full panel runs, which a terminal pass needs" (`skills/code-review/SKILL.md:691`). The short-circuit "Applies **only** when `--loop-pass` was passed" (`:695`), and "**The terminal pass never short-circuits.**" (`:732`). The sentence is the one drafted in the 12-22 doc, "For the dev cycle" item 2.

**Evidence:** `skills/code-review/SKILL.md:678-736`, `docs/working/research-2026-12-22-fix-discipline-passes.md:628`

---

## Claim 14: "Both are one-off review probes of the installer's manifest and the firewall's listing"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:45`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which component the two scripts exercise; the deletion and the "one-off review probes" part are right, and nothing depends on the error.
**Legibility-target:** for-author

The manifest is the launcher's, not the installer's. Both scripts run `cc-isolated.sh`: the first has `bash "$T/cfg/cc-isolated.sh" --bless` and reads `"$T/cfg/manifest.sha256"`; the second sources `cc-isolated.sh` and calls `compute_manifest` and `check_manifest`. That file's header says "launch an isolated Claude Code session in ANY project". The installer, `devcontainer-config/install.sh`, has a different manifest of its own (`} > "$stage/.manifest"`, line 372), so the phrase names another real file. Only the second script touches the firewall listing (`./init-firewall.sh --print-entries`), so "both … and" is loose too.

Precise version: "one-off review probes of the launcher's blessed-config manifest (`cc-isolated.sh --bless`) and, in the second, the firewall's entry listing".

**Evidence:** `git show main:.apir5-probe.sh`, `git show main:.apir5-probe2.sh`, `devcontainer-config/cc-isolated.sh:1-3`, `devcontainer-config/cc-isolated.sh:171`, `devcontainer-config/install.sh:372`

---

## Claim 15: "`git grep apir5-probe` finds them named only under `docs/`"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked files at fbbb2a3d; does not cover untracked files or other branches.
**Legibility-target:** for-orchestrator-synthesis

`git grep -n apir5-probe | cut -d: -f1 | grep -v '^docs/'`, run in `W`, printed nothing (output in `S/apir5.txt`). Every hit is under `docs/reviews/` or `docs/working/`.

**Evidence:** `S/apir5.txt`

---

## Claim 16: "it is the one exit where fixes go unread and the record has to say so"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:49`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the wording of exits 2 and 3 at the third pass; does not establish that a loop has ended this way.
**Legibility-target:** for-author

Exit 2 at the third pass can also leave fixes unread. Its restriction is only "Before the third pass" (`workflows/review-fix-loop.md:66`), so a third pass after which some findings were fixed and a Must Address was left open ends on exit 2, with no pass reading those fixes. Exit 3 does not hold there, since it needs each finding "fixed or, for a Must Address, acknowledged". Exit 2 asks for the remaining findings in the description, but not for a line saying that the fixes went unread; only exit 3 asks for that (`:68`). The same goes for a third pass with everything fixed and a Consider item left, if the loop records exit 2.

**Evidence:** `workflows/review-fix-loop.md:65-68`, `workflows/pr-prep.md:259-260`

---

## Claim 17: "the line as it stood is false for exits 2 and 3, and the brief asks for one source"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old checklist line against exits 2 and 3 and the brief's item 3; does not cover other checklist lines.
**Legibility-target:** for-orchestrator-synthesis

The old line was "Final review loop introduced no new Must Fix or Must Address findings". Exit 3 needs a last pass that raised some, and exit 2 allows one. The brief's item 3: "State the rule once, in `workflows/review-fix-loop.md`, which owns it; other places point to it (constraint S3)."

**Evidence:** `workflows/review-fix-loop.md:66-68`, `docs/working/briefs/2026-12-23-one-clean-pass-ends-loop.md`

---

## Claim 18: "The three new cases in `test/skills/review-fix-discipline.bats` fail on the texts at 39a21299 and pass on the new ones"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all ten cases on both texts; on the old text each new case stops at its first assertion, so the later assertions were not each shown to fail.
**Legibility-target:** for-orchestrator-synthesis

New texts: ten of ten `ok`. Old texts: cases 6, 7 and 8 are `not ok`, with "exit 1 does not ask for a pass that raised nothing new", "pr-prep step 3e does not link to the exit conditions" and "pr-prep step 3d lets a confirming pass turn into a loop pass"; the other seven pass.

**Evidence:** `S/new.txt`, `S/old.txt`

---

## Claim 19: "`scripts/hermeticity-lint --root .` passes"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint at fbbb2a3d; the lint calls itself triage, not proof.
**Legibility-target:** for-orchestrator-synthesis

Exit 0: "hermeticity-lint: 144 test file(s) checked, no unstubbed network spawns."

**Evidence:** `S/lint.txt`

---

## Claim 20: "`scripts/confine-tests.sh --probe` exits 3; its first line is \"confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.\""

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit code and first line in this container; does not establish which runner the author's own test run used.
**Legibility-target:** for-orchestrator-synthesis

Exit 3, and the first line matches word for word.

**Evidence:** `S/probe.txt`

---

## Claim 21: "On the 50 loops counted …, 11 stopped after a pass with findings. Each would now run one more, and more loops will reach the cap"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:61`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and what the new exits say about those 11 loops; does not establish future pass counts.
**Legibility-target:** for-author

The numbers match the source ("two-pass loops whose second pass had a red or amber row: 11"; 50 loops), but two qualifiers are missing.

- The 11 are the loops that stopped **before the cap**, at their second pass. The same run prints "at cap 21": 21 more loops also ended after a pass with findings, at a third or later pass.
- "Each" is one too many by the rubrics. In 9e746c8f, pass 2's three ambers were closed without a fix: A6 and A7 read "Accepted-immutable" and A8 is deferred with a revisit trigger. The new exit 2 allows stopping after such a pass. In the other ten, at least one pass-2 row reads `Fixed`.

Precise version: "11 stopped at their second pass although it had findings. At least ten of them would now run a third."

**Evidence:** `docs/working/research-2026-12-22-fix-discipline-passes.md:208`, `docs/working/research-2026-12-22-fix-discipline-passes.md:325`, `docs/working/research-2026-12-22-fix-discipline-passes.md:360-362`, `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md`, `S/count.txt`

---

## Claim 22: The changed links and anchors

**Location:** `guides/completion-signals.md:76`, `guides/pr-prep-quick-ref.md:51-53`, `guides/pr-review-doc-inclusion.md:35`, `workflows/pr-prep.md:255-267`, `workflows/review-fix-loop.md:65-66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers relative links on added Markdown lines, file and anchor, with GitHub's heading-slug rule re-implemented in the script; does not cover rendering on GitHub or unchanged links.
**Legibility-target:** for-orchestrator-synthesis

The run printed "ok 12 bad 0". The texts named without a link also exist: pr-prep step 3c has the tests and the drift check (`workflows/pr-prep.md:223-233`), and step 3d names the confirming pass (`:243-246`).

**Evidence:** `S/links.txt`, `workflows/pr-prep.md:223-246`

---

## Claim 23: The commit message's other statements (the two texts' conflict, Q-504 `[2]`, the riders, and why the fallback pre-mortem does not apply)

**Location:** commit fbbb2a3d
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the statements not judged in Claims 10, 11 and 12; does not cover the author's confidence rating.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/questions-archive.md` has "Q-504: [2] (from docs/human-author/answers-12-23-26.txt:19)", with option [2] "Rule 1 says what the checklist says". The pre-mortem check fires above 500 changed lines or on a path matching `(^|/)(auth|crypto|migration|migrate)` (`workflows/pr-prep.md:117-119`); the branch changes 299 lines and no path matches. No file under `skills/`, `docs/decisions/` or `global-instructions/` changed (paraphrased — no quote available because these are counts and empty results of `git diff main...HEAD`).

**Evidence:** `workflows/pr-prep.md:109-126`, `docs/working/questions-archive.md:467`, `docs/human-author/answers-12-23-26.txt:19`

---

## Claims Requiring Attention

### Incorrect
- **Claim 14** (`docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:45`): the probes exercise the launcher's manifest (`cc-isolated.sh --bless`), not the installer's; only the second covers the firewall listing. Record wording only.
- **Claim 16** (`docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:49`): exit 3 is not the only exit where fixes go unread; exit 2 at the third pass allows it too and asks for no line saying so.

### Stale
- None.

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:10`): a seventh exit, "Accept and document … exit the loop" (`workflows/review-fix-loop.md:210`, `:213`), is unlisted and can disagree with new exit 2; `guides/completion-signals.md:76` omits the cap-gate ending that pr-prep allows.
- **Claim 5** (`docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:25`): a clean third pass run with `--loop-pass`, with no Consider item, now meets no exit and reaches the cap gate.
- **Claim 7** (`docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:34`): the keywords return 16 entries; the line lists two without saying it is a selection.
- **Claim 10** (`docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:36`, commit message): add "before the third pass".
- **Claim 12** (commit message, `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:43`): pr-prep's checklist keeps two lines with the old rule's content beside the pointer.
- **Claim 21** (`docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:61`): the 11 stopped before the cap; 21 more ended with findings at it; one of the 11 fixed nothing after its second pass.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** "a report saved to docs/reviews/code-fact-check-report-2026-12-23-one-clean-pass-ends-loop.md in the worktree, in the code-fact-check format."
- **Answered:** all nine points of the brief. The new exits, step 3d, the skill's references, the tests, the links and the quoted numbers were each checked against their sources.
- **Out of scope:** whether the owner's choice is right, and any wording fix.
- **Escalate:** Claims 1, 5 and 16 concern the workflow text itself, not only the research doc: a leftover exit in the stuck-loop section, a clean third loop pass that meets no exit, and exit 2 at the third pass leaving fixes unread with no line in the record.
- **Decisions I made:** run output stayed in the scratch directory, since the brief allows only this file in the worktree. The hallucination log was not touched: neither Incorrect verdict is a made-up symbol or API.
