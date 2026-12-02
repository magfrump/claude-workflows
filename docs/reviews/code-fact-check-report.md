# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-auto-send-back-skips-cap-gate`)
**Scope:** branch diff `git diff main...HEAD` (fix/auto-send-back-skips-cap-gate): `workflows/review-fix-loop.md`, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`, plus commit 91cea010's message
**Commit:** 91cea010
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-01
**Total claims checked:** 21
**Summary:** 15 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable (sub-claims 3a/3b and 10a/10b counted separately: 21 verdicts)

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read; no logged pattern matches any claim here (no claimed git flag, symbol or API turned out not to exist).

Execution provenance: every probe ran under `timeout` in fresh `mktemp -d` dirs under `/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-auto-send-back-skips-cap-gate/fc1/` (abbreviated `FC1/` below), git 2.39.5, 2026-12-02T06:00–06:05Z. Nothing was written in the worktree except this file. Captured outputs (each next to the `run.sh` that produced it):
- `FC1/probe.FNkg/out.txt` (probe 1: cases 0–7)
- `FC1/probe2.AtAT/out.txt` (probe 2: conflict send-back after resolving; docs-only conflict)
- `FC1/bats-run.txt` (full suite file), `FC1/bats.waHp/out.txt` (mutation runs)
- `FC1/confine-probe.txt`

---

## Claim 1: "the new tip matches, outside `docs/`, the last reviewed tip ... merged with the default branch, which is when `git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)" HEAD -- ':(top)' ':(top,exclude)docs/'` exits 0"

**Location:** `workflows/review-fix-loop.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the equivalence "exit 0 ⇔ HEAD's tree equals merge-tree(local `refs/heads/main`, REVIEWED) at every path outside `docs/`", from the repo root or a subdirectory; does not establish that this condition is ever reachable for the dev cycle's two send-back reasons (see Claims 3a/3b) or anything about a remote-tracking main.

Probe 1 (`cd FC1/probe.FNkg && timeout 60 bash run.sh`, exit 0, 2026-12-02T06:00Z) built a repo with `src/`, `docs/`, a branch tip `R`, and a main that moved `src/b`. The function under test is the paragraph's command verbatim with `REVIEWED=$1`:

```
cmd() { git diff --quiet "$(git merge-tree --write-tree refs/heads/main "$1")" HEAD -- ':(top)' ':(top,exclude)docs/'; echo "exit=$?"; }
```

Results (quoted from `out.txt`): case 1 "clean merge + docs edit" `exit=0`; case 2 "code edit after merge" `exit=1`; case 3 "main changes in docs only, gap fix no merge" `exit=0`; case 7 "run from subdirectory src" `exit=0` (`:(top)` anchors the pathspec at the root). The command compares trees, so "byte-identical apart from what the merge brought in" holds exactly for paths outside `docs/`.

**Evidence:** `workflows/review-fix-loop.md:32`; `FC1/probe.FNkg/run.sh`; `FC1/probe.FNkg/out.txt`

---

## Claim 2: "Any other exit, a merge-tree conflict's included, ... means the cap decision comes first" (a conflict gives a non-zero exit)

**Location:** `workflows/review-fix-loop.md:32`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a content conflict, an unknown REVIEWED sha and an empty REVIEWED, all of which exit 128; does not establish behavior for other merge-tree failure kinds (e.g., missing objects in a shallow clone), which were not probed.

Probe 1 case 4: on conflict `git merge-tree --write-tree` printed 7 lines (tree id, three `src/a` stage lines, a blank line, "Auto-merging src/a", "CONFLICT (content): Merge conflict in src/a") with `mt exit=1`, and the quoted `$(...)` made git diff fail: `fatal: bad revision '0d24317...` followed by `exit=128`. So yes, on git 2.39.5 a conflicting `--write-tree` prints more than one line (tree id, conflicted-file info, then messages, since `--no-messages` is not passed). Case 5 (`deadbeef`) and case 6 (empty) both gave `fatal: bad revision ''` and `exit=128`: a merge-tree that fails outright leaves an empty argument, which also fails closed.

**Evidence:** `workflows/review-fix-loop.md:32`; `FC1/probe.FNkg/out.txt` (cases 4–6)

---

## Claim 3a: "A pass after merging the default branch in ... is not a counted iteration when [the check exits 0]" — as applied to the dev cycle's conflict send-back

**Location:** `workflows/review-fix-loop.md:32`
**Type:** Behavioral / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the conditional rule itself, which is literally true and fails closed; does not establish that a conflict send-back can ever use it, and the evidence shows it almost never can.

The rule as written is correct. But the gate's conflict refusal is computed from the same merge-tree of the tip into main:

```
rc=0; out="$(gate_git merge-tree --write-tree --no-messages "$MAIN_SHA" "$1")" || rc=$?
```
(`scripts/build-loop.sh:1373`, in `merge_result()`), and `1) echo "refuse $a: $br conflicts with the default branch"` (`scripts/build-loop.sh:1689`). A ready tip is normally REVIEWED (or REVIEWED plus docs commits), so `merge-tree refs/heads/main REVIEWED` reproduces the refusal's conflict, and the paragraph's command exits 128 however the loop resolves it. Probe 2 (`cd FC1/probe2.AtAT && timeout 60 bash run.sh`, exit 0, 2026-12-02T06:01Z): the loop merges main and resolves the code conflict keeping the branch side → `exit=128`. The only conflict send-back that qualifies is one whose conflict lies entirely in post-review commits under `docs/` (probe 2 second case: `mt(tip) exit=1`, then after merge and resolution `exit=0`). What the precise version should make clear: a conflict in reviewed code always leads to the cap decision, so in away mode the owner question the brief set out to remove still gets filed for most conflict send-backs. Fail-closed, so not a safety defect; it is a coverage gap against the brief's goal (`docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md` at 47cabb98, Goal: "only to merge the default branch in (a conflict)").

**Evidence:** `workflows/review-fix-loop.md:32`; `scripts/build-loop.sh:1366-1377`; `scripts/build-loop.sh:1686-1690`; `FC1/probe2.AtAT/run.sh`; `FC1/probe2.AtAT/out.txt`

---

## Claim 3b: "... or after fixing a failure-pattern gap the gate named, is not a counted iteration when [the check exits 0]" — gap fixed without merging main

**Location:** `workflows/review-fix-loop.md:32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a gap-fix pass with and without a merge of main; does not establish how often main moves code between a branch's review and its gate check.

The command compares HEAD with REVIEWED *merged with main*, so a gap-fix pass that edits only `docs/` but does not merge main passes only when main changed nothing outside `docs/` since the merge base. Probe 1 case 0 ("gap fix, no merge, main moved code (docs edit only)") gave `exit=1`; case 3 (main moved only `docs/`) gave `exit=0`; case 1 (with merge) gave `exit=0`. The paragraph doesn't say the gap-fix pass must also merge main for the exemption to apply. It fails closed (the loop gets the cap decision), but the precise version would say: merge the default branch in first, whatever the send-back reason.

**Evidence:** `workflows/review-fix-loop.md:32`; `FC1/probe.FNkg/out.txt` (cases 0, 1, 3)

---

## Claim 4: "`REVIEWED`, the newest rubric's `Loop closed at` sha" is the last reviewed tip

**Location:** `workflows/review-fix-loop.md:32` (also `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:15`, `:31`)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what sha the line records and when it is written; does not establish that the line survives later passes: a later loop pass removes it, so its absence afterwards goes to the cap decision (fail closed, as the paragraph says).

`skills/code-review/SKILL.md:126-129`: "Only the final confirming pass ... when it is clean, it adds `Loop closed at <reviewed HEAD sha>` under the rubric's `Commit:` line." `references/rubric.md:24-26`: "When the final confirming pass is clean it adds `Loop closed at <sha>` under the `Commit:` line; a later loop pass that finds it starts a new loop with full-branch scope and removes both marker lines (same dated file) or leaves them out (new file)". The sha is the HEAD the clean final pass reviewed, i.e. the last reviewed tip. The removal on a later pass (SKILL.md:121-125, read) means a send-back after any further review pass finds no line → the cap decision.

**Evidence:** `skills/code-review/SKILL.md:112-131`; `skills/code-review/references/rubric.md:18-28`

---

## Claim 5: "Pin: a new case in `test/skills/review-fix-discipline.bats`" that "fails if the sentence is removed" (brief criterion 3; commit "Pinned in review-fix-discipline.bats")

**Location:** `test/skills/review-fix-discipline.bats:71-80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers removing the paragraph, its bold lead sentence, or its closing clause, and changing the command's text; does not establish that text appended after the command (inside the pinned paragraph) is caught: `grep -qF` is a substring match, so an edit that appends to the command still passes.

On copies of the relevant files in `FC1/bats.waHp/{para,s1,cmd,s3}/` (never the worktree), `timeout 60 bats -f "auto send-back" <copy>/test/skills/review-fix-discipline.bats` (cwd `FC1/bats.waHp`, 2026-12-02T06:03Z):
- `para` (whole paragraph deleted): `not ok 1`, failing at line 75 (the lead-sentence grep)
- `s1` (bold lead sentence deleted): `not ok 1`, line 75
- `s3` ("means the cap decision comes first." reworded): `not ok 1`, line 79
- `cmd` (`refs/heads/main` → `main`): `not ok 1`, line 77, message "does not name the merge-tree diff command"
- A first `cmd` mutation that only appended ` -- x` after the pathspec passed (`ok 1`), which is the substring residue named in Scope.

**Evidence:** `test/skills/review-fix-discipline.bats:71-80`; `FC1/bats.waHp/out.txt`

---

## Claim 6: "Failure-pattern grep: `rg -n "counter|cap gate|cap-gate|send-back|carr" docs/failure-patterns.md` — ... the hits (`guard-misses-subject`, `delimiter-handling`, FP-139) are unrelated."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the hit list of that exact grep at HEAD; does not establish that no differently worded entry is relevant.

Running the grep (cwd worktree, 2026-12-02T06:02Z, exit 0) returned exactly three lines: `61:| 17 | \`guard-misses-subject\` |...`, `76:| 4 | \`delimiter-handling\` |...`, `281:- **FP-139** ... symptom:base-egress-carried-telemetry-hosts...`. None is about a review counter or send-back (paraphrased — no quote available because the "unrelated" judgment rests on reading the three one-line entries, quoted in part above).

**Evidence:** `docs/failure-patterns.md:61`, `docs/failure-patterns.md:76`, `docs/failure-patterns.md:281`

---

## Claim 7: "the counter rule says 'a pass after merging the default branch continues the branch's count', and a branch past its three iterations 'writes the cap decision before any further pass'"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two quoted phrases; does not establish anything about the gate subsection beyond them.

`workflows/review-fix-loop.md:30`: "A re-dispatched loop, a new session or a pass after merging the default branch continues the branch's count ... A loop whose branch has used its three iterations ... writes the [cap decision](#iteration-4-cap-exceeded-decision-gate) before any further pass." Both quotes are verbatim fragments.

**Evidence:** `workflows/review-fix-loop.md:30`

---

## Claim 8: "`workflows/pr-prep.md` step 3e links to § Hard cap and does not restate the counter rule"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers step 3e and a grep of pr-prep.md for "counter"; does not establish that no other pr-prep step paraphrases the carry rule in other words.

`workflows/pr-prep.md:277`: "**e. Exit or repeat (hard cap: 3 iterations).** ... are owned by [review-fix-loop.md § Hard cap](review-fix-loop.md#hard-cap-3-iterations). Do not begin a fourth iteration without that gate's written decision." `rg -n counter workflows/pr-prep.md` returns no match (paraphrased — no quote available because the claim covers absence of text).

**Evidence:** `workflows/pr-prep.md:277`

---

## Claim 9: "`skills/dev-cycle/SKILL.md` step 7 'Auto send-back': a ready branch refused for a conflict with the default branch, or for failure-pattern gaps the loop can fix, goes back to its loop."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two send-back reasons; does not establish the paragraph's other conditions (once per tip, DISPATCHED under 3), which the summary omits without misstating them.

`skills/dev-cycle/SKILL.md:807-810`: "**Auto send-back** (no owner entry). A ready branch refused below for a conflict with the default branch (`conflicts with the default branch`), or for failure-pattern gaps ... every one of which the loop can fix, goes straight back to its loop, once per tip and only while `--status` reads its DISPATCHED under 3".

**Evidence:** `skills/dev-cycle/SKILL.md:807-829`

---

## Claim 10a: "Both remedies change no reviewed code: one merges main in"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:13`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the conflict send-back remedy; does not establish anything about merges of main done for other reasons, which can change no reviewed code (probe 1 case 1).

The send-back's reason is a conflict between the tip and main (`scripts/build-loop.sh:1689`, quoted in Claim 3a). Merging main in then needs a conflict resolution, and when the conflict is in reviewed code (the usual case) the resolution writes code that neither reviewed side had. The paragraph's own check reflects this: merge-tree of REVIEWED with main conflicts again and the command exits 128 (probe 2 first case, `exit=128`). So this remedy normally does change reviewed code, and the exemption the research designs for it does not fire. The research doc's design section records the 128 only as fail-closed behavior (`:22`, `:27`), not as the result for this send-back reason. A reader acting on the claim would expect conflict send-backs at the cap to skip the owner question; they won't.

**Evidence:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:13`, `:22`, `:27`; `scripts/build-loop.sh:1373`, `:1689`; `FC1/probe2.AtAT/out.txt`

---

## Claim 10b: "... the other edits `docs/` (research doc lines, `docs/failure-patterns.md`)"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:13`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the four loop-fixable gap kinds the gate emits; does not establish that the branch never cites the renumbered FP number outside `docs/`, or that the check passes without also merging main (Claim 3b).

The loop-fixable gaps are defined in `skills/dev-cycle/SKILL.md:813-817`: "a missing `Failure-pattern grep:` line, fix(...) commits with no new entry and no `Failure-pattern skip:` line, a research doc not (as a regular file) in the tip, or a duplicate FP number the merge caused ("renumber the branch's entry")". The gate reads them from `local doc="docs/working/research-$3.md"` and `FP_LIB=docs/failure-patterns.md` (`scripts/build-loop.sh:1614`, `:1608`), so each remedy sits under `docs/`. Two qualifiers: (1) a renumber edits code too if the branch cites its FP number in a script or test (FP-NNN citations exist in `scripts/`, e.g. `scripts/build-loop.sh`, `scripts/dev-cycle.sh` per `rg -l "FP-[0-9]+" --glob '!docs/**'`); that edit makes the check exit 1 (fail closed). (2) The duplicate-FP gap arises only "in the merge" (`scripts/build-loop.sh:1651`), so its fix implies merging main in. Otherwise, as Claim 3b shows, a docs-only fix without a merge fails the check whenever main moved code.

**Evidence:** `skills/dev-cycle/SKILL.md:813-817`; `scripts/build-loop.sh:1597-1651`

---

## Claim 11: "`docs/working/research-2026-12-01-review-fix-discipline.md` 'For the dev cycle', last bullet: the counter carry reaches auto send-backs and can make an away-mode loop file an owner question."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the bullet's content; does not establish whether that bullet's claim is itself correct.

`docs/working/research-2026-12-01-review-fix-discipline.md:56`: "**The counter carry reaches auto send-backs.** A branch that used three iterations and is sent back after a merge of main now meets the cap gate before its next pass, and in an away-mode loop that gate can file an owner question". It is the section's last bullet (`:51-56` read).

**Evidence:** `docs/working/research-2026-12-01-review-fix-discipline.md:51-56`

---

## Claim 12: "`docs/constraints.md`: H2 (fail closed), S3 (one source per rule), S4 (mechanical steps as a command), S8 (small)."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:16`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the four labels' glosses; does not assess whether the design satisfies them.

H2, S3 and S8 match: `docs/constraints.md:6` "H2: A gate or boundary fails closed and loudly"; `:17` S3 "... and one source of truth per rule or grammar, never restated"; `:22` "S8: Keep units small". S4 says something stronger than the gloss: `:18` "S4: Put mechanical steps in tested scripts rather than prose". A command written in workflow prose is not a tested script, so the precise gloss would be "S4 (mechanical steps in tested scripts)", and the merge-tree command only partly meets it.

**Evidence:** `docs/constraints.md:6`, `:17`, `:18`, `:22`

---

## Claim 13: "a conflict makes merge-tree print more than a tree id, so the quoted `$(...)` is not a revision and `git diff` exits 128: fails closed (H2). Needs git 2.38+; the sandbox has 2.39.5."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:22`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the conflict output shape, the exit code and the local git version; the 2.38 minimum rests on git's release history (`--write-tree` mode added in 2.38), not on a run under an older git.

Probe 1 case 4 output: 7 lines, then `fatal: bad revision '0d24317...` and `exit=128` (quoted in Claim 2). `git --version` → `git version 2.39.5`.

**Evidence:** `FC1/probe.FNkg/out.txt` (case 4)

---

## Claim 14: "Probed in a scratch repo (git 2.39.5): clean merge plus a `docs/` edit exits 0; a code edit exits 1; a reviewed tip that conflicts with main exits 128."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three stated results, all reproduced independently; does not cover the failure-pattern-gap-without-merge case (exit 1 when main moved code, Claim 3b), which the research doc's probe list omits.

Probe 1: case 1 `exit=0`, case 2 `exit=1`, case 4 `exit=128` (quoted from `out.txt`).

**Evidence:** `FC1/probe.FNkg/out.txt`

---

## Claim 15: "The pathspec copies pr-prep step 1a's `':(top)' ':(top,exclude)docs/'`, so 'code' means the same thing as the size gate."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pathspec text; does not establish identical semantics for the different diff forms (`BASE...HEAD` numstat vs tree-to-HEAD).

`workflows/pr-prep.md:91`: `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' | awk ...` — the same two pathspec elements as `workflows/review-fix-loop.md:32`.

**Evidence:** `workflows/pr-prep.md:90-91`; `workflows/review-fix-loop.md:32`

---

## Claim 16: "Pin: a new case in `test/skills/review-fix-discipline.bats`, which already pins the counter rule."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:34`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the existence of the earlier counter test; does not re-verify that test's strength.

`test/skills/review-fix-discipline.bats:68-69` (end of the pre-existing test, named in the run output as "the cap's counter carries across dispatches and past-cap loops decide first"): `|| fail "review-fix-loop.md does not make a past-cap loop write the cap decision first"`.

**Evidence:** `test/skills/review-fix-discipline.bats:60-70`; `FC1/bats-run.txt`

---

## Claim 17: "`bats test/skills/review-fix-discipline.bats`: 6/6 pass."

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this one bats file at 91cea010; does not establish the full suite, hermeticity lint or health check.

Command `timeout 120 bats test/skills/review-fix-discipline.bats`, cwd worktree, 2026-12-02T06:02:52Z, exit 0; output `1..6`, `ok 1` … `ok 6`, with `ok 5 an auto send-back with an unchanged code diff skips the cap decision`.

**Evidence:** `FC1/bats-run.txt`

---

## Claim 18: "`scripts/confine-tests.sh --probe`: exit 3, first line 'confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.'"

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the probe in this sandbox at 2026-12-02T06:03:31Z; does not establish the "suite ran via bats plus the hermeticity lint" half, which was not re-run.

`timeout 60 scripts/confine-tests.sh --probe`, cwd worktree, exit 3; first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `FC1/confine-probe.txt`

---

## Claim 19: Commit message: "A pass after merging main in, or after fixing a gate-named failure-pattern gap, is not a counted iteration when a merge-tree diff outside docs/ against the last reviewed tip exits 0."

**Location:** commit `91cea010` message body (line 1 of body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the commit body's summary of the rule; does not re-verify the rule (Claims 1–3).

The diff is against the merge-tree of the last reviewed tip *with main*, not against the last reviewed tip: `git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)" HEAD` (`workflows/review-fix-loop.md:32`). "a merge-tree diff ... against the last reviewed tip" gets the mechanism roughly right but is imprecise. The other body lines check out: "Pinned in review-fix-discipline.bats" (Claim 5), "Notes: merge-tree compare chosen over patch compare/range-diff (research doc)" (`docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:22-27`).

**Evidence:** `git show -s 91cea010`; `workflows/review-fix-loop.md:32`

---

## Claims Requiring Attention

### Incorrect
- **Claim 10a** (`docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:13`): "merging main in changes no reviewed code" is false for the conflict send-back. The gate's conflict refusal is merge-tree(main, tip), so the exemption's command exits 128 for that case and the cap decision (with its possible owner question) still comes first. The design doesn't meet the brief's goal for conflicts in reviewed code; either say so (and narrow the goal), or pick a check that compares the resolved tree, which the brief's fail-closed requirement would then need to cover.

### Mostly Accurate
- **Claim 3a** (`workflows/review-fix-loop.md:32`): the rule is correct and fails closed, but a conflict send-back in reviewed code can never pass it; the text implies it can.
- **Claim 3b** (`workflows/review-fix-loop.md:32`): a gap-fix pass passes only if it also merges main (or main moved no code); say "after merging the default branch in" for both cases.
- **Claim 10b** (research doc `:13`): gap remedies sit under `docs/`, except a renumber whose FP number is also cited outside `docs/` (fails closed).
- **Claim 12** (research doc `:16`): S4 is "mechanical steps in tested scripts", not "as a command".
- **Claim 19** (commit 91cea010 body): the diff is against REVIEWED merged with main, not against REVIEWED.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to docs/reviews/code-fact-check-report.md in the worktree, structured per the code-fact-check skill, header including `**Commit:** 91cea010` and `**Replication:** k=1 (loop pass, decision 031)`.
- Answered: yes. All five claim groups checked, with the command, conflict output, bats mutation and test claims run.
- Out of scope: code-quality critique of the design; re-running the full suite, hermeticity lint and health check (another session's health-check bats run was live in this worktree).
- Escalate: Claim 10a / 3a. The exemption is unreachable for conflict send-backs in reviewed code, which is half of the brief's stated goal. The orchestrator should decide whether that's a 🔴/🟡 design finding or an accepted residual named in the research doc.
- Decisions I made: treated the workflow paragraph's conditional as literally correct (Mostly accurate, coverage gap) and put the Incorrect on the research doc's "change no reviewed code" sentence, which carries the false premise.
