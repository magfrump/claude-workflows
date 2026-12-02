# Security Review — feat/review-fix-discipline (loop pass 2)

**Scope:** `git diff 684c34b7..HEAD` (commits b3f0b794, pass-1 review artifacts, and eff35199, pass-1 fixes); rest of `main..HEAD` read as context
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report-review-fix-discipline-pass2.md` (Stage 1, pass 2, k=1); pass-1 report `docs/reviews/security-review-2026-12-01-review-fix-discipline.md`
Commit: eff35199

## Trust Boundary Map

The change is still prose about review policy plus one bats file. No gate script changes. The boundaries are where agent-written records become input to a tiering or merge decision, and where repo prose becomes input to the bats pin.

```
B1: [critic / fact-check finding about loop records, now incl. commit messages] → [rubric.md record-finding 🟢 rule (moved: wider subject list, new carve-out item)] → [tier → exit condition 1/2 → merge]
B2: [loop pass history (draw counts)]          → [SKILL.md Stage 1 k=1 rationale (moved: new proviso sentence)] → [owner's reading of residual risk / decision-031 amendment]
B3: [agent-written machine-read lines: rubric Commit:/markers/Fact-check runs:, commit trailers Live-verified:/Host-tool-tested:, research doc Failure-pattern grep:/skip:] → [Step 1 range, mechanic 6, hooks/live-verify-gate.sh, build-loop.sh --check] → [next pass's scope, commit acceptance, merge gate]
B4: [orchestrator-written override-log row]    → [override-log reference: `[auto: code-review]` marker distinguishes machine rows] → [owner's view of which overrides a human made; Step 3.5 re-raise suppression]
B5: [workflow/skill markdown in repo]          → [bats grep in test/skills/review-fix-discipline.bats (regex widened)] → [test pass/fail]
```

Input-source classification:

```
S1: critic/fact-check finding text          — request-time (per pass) — UNTRUSTED as a tiering verdict (LLM judgment, detector only, H4)
S2: loop rubric docs/reviews/code-review-rubric-*.md — runtime-mutable (agent-written) — UNTRUSTED toward scope/merge sinks; input, never gate logic (H1)
S3: branch research doc docs/working/research-*.md   — runtime-mutable (agent-written) — UNTRUSTED toward build-loop --check's FP-line parse
S4: commit messages on the branch            — runtime-mutable until merged, immutable after — UNTRUSTED toward live-verify-gate trailer check and `git log --grep` debt queries
S5: docs/reviews/override-log.md rows        — runtime-mutable (agent- or human-written) — UNTRUSTED as provenance unless the `[auto: code-review]` marker is honest
S6: workflow/skill markdown                  — branch-mutable — trusted as instructions only after merge; input to the bats pin
S7: bats regex constants                     — code-constant — trusted
```

Agent-written text (S1-S5) flows into tiering, scope and merge decisions. eff35199 widens the record list the 🟢 rule applies to (commit messages added) and adds one machine-read item to the carve-out. It also adds a proviso sentence to the k=1 rationale and appends one override-log row by hand. No executable boundary is added or moved.

## Pass-1 findings: closure check

| Pass-1 finding | Fix in eff35199 | Closed? |
|---|---|---|
| 1. 2-clean removal; "k=3 replaces the second draw" covers the fact-check only | SKILL.md: `provided more than one clean pass is required; the exit rule does not require that, so the final pass's k=3 below supplies the replicated fact-check draw.` Research doc: `Decision-log row 63's k=3 final pass now supplies a replicated draw for the fact-check only; the critics, security included, get one draw over code no fix touched.` | SKILL.md sentence: yes, correct and scoped to the fact-check. Research doc: the fact-check half is closed, but the critic half now misstates the count (see Finding 3). That wording came from my pass-1 recommendation, which was imprecise. |
| 2. Record-tier test ignores lines a pass or gate reads; "its rubric" ambiguous | rubric.md carve-out adds `line a pass reads (the \`Commit:\` stamp, a marker line, \`Fact-check runs:\`)`; subject list now `its rubric file, research doc, override-log rows or commit messages` | Partly. The rubric-side lines are covered. The gate-read lines are not named: "pass or gate" became "pass", and the same commit adds commit messages, whose trailers a gate reads (see Finding 1). "its rubric file" removes most of the ambiguity about `references/rubric.md`. |
| 3. "0R+0A" second exit statement (Informational) | SKILL.md mechanics 4 and 5 now link the exit conditions; the bats pin bans `0R+0A` in SKILL.md | Yes for SKILL.md. rubric.md keeps it as attributed history (`decision 031's 0R+0A merge standard`), which the commit's `Notes:` states. Not a second exit rule in force. |

## Findings

#### 1. The record-tier carve-out names lines "a pass reads" but not lines a gate reads, in the same commit that adds commit messages (whose trailers a gate reads) to the 🟢 subject list

**Severity:** Low
**Location:** `skills/code-review/references/rubric.md`, the "Findings about the loop's own records are 🟢." paragraph (lines 434-441)
**Boundary:** B1, B3
**Move:** 11 (enumerate bypasses for a guardrail), 2 (implicit sanitization assumption)
**Confidence:** Medium
**Legibility-target:** for-author (orchestrator applying the tier rule)

Evidence (verbatim):
- rubric.md, after eff35199: `A finding whose only subject is the review-fix loop's own records (its rubric file, research doc, override-log rows or commit messages) is tiered 🟢 Consider, whatever its mapped tier, unless it misstates a verdict or a fact a reader acts on. To tell them apart, ask what a reader would do differently: a wrong tier, Status cell, count, line a pass reads (the \`Commit:\` stamp, a marker line, \`Fact-check runs:\`) or claim about what the code or a fix does keeps its mapped tier; a stale line number, typo or loose wording that changes no such action is 🟢`
- rubric C1 (the pass-1 row this fix closes): `records also hold lines a pass or gate reads`
- pass-1 recommendation: `Add to the carve-out "or a line a pass or gate reads (the \`Commit:\` stamp, marker lines, \`Fact-check runs:\`, \`Failure-pattern skip:\`)"`
- `hooks/live-verify-gate.sh:16`: `# message must carry a \`Live-verified:\` trailer.` and line 20: `` `git log --grep 'Live-verified: no'` ``
- `scripts/build-loop.sh:1640`: `! fp_has "Failure-pattern skip:" "$GATE_TMP/fpdoc"`

Before this branch, a finding about a commit message kept its mapped tier, unless it was a fact-check Incorrect, which went to an Accepted-immutable row. eff35199 puts commit messages under the 🟢 rule. Commit messages on enforcement-file commits carry `Live-verified:` / `Host-tool-tested:` trailers. `hooks/live-verify-gate.sh` reads those trailers at commit time, and the owner's debt query (`git log --grep 'Live-verified: no'`) reads them later. The research doc's `Failure-pattern grep:` and `Failure-pattern skip:` lines are read by `build-loop.sh --check`. The carve-out's only machine-read examples are rubric lines, and its verb is "a pass reads", so an orchestrator matching against the list can miss these. Here is the honest-slip path. A commit's `Live-verified:` trailer cites the probe hash from an earlier commit, or says verified when no probe ran. The security critic flags it. The orchestrator reads the finding as being about commit-message wording and tiers it 🟢. The loop exits on condition 1, and the unverified enforcement change does not show up in the `Live-verified: no` debt list. The damage is bounded, which is why this is Low and not Medium. Two independent slips are needed, the finding still appears as a 🟢 row, and the general clause ("misstates a verdict or a fact a reader acts on") covers the case if the orchestrator applies it. The gate itself is unchanged and checks only that the trailer is present, so the branch weakens a detector (H4), not an enforcement primitive. The same narrowing applies to `Failure-pattern skip:`. A wrong reason there lets `--check` pass on a line whose justification is false. That is lower stakes, because that gate keys on the line being present, not on the reason being true.

**Recommendation:** Change the carve-out item to "line a pass or gate reads (the `Commit:` stamp, a marker line, `Fact-check runs:`, a commit's `Live-verified:` or `Host-tool-tested:` trailer, the research doc's `Failure-pattern` lines)". Or state the class instead of a list: "any line a script or a later pass parses". One clause. No new gate.

#### 2. The new override-log row has no `[auto: code-review]` marker, so an agent-made Accepted-immutable reads as a human override

**Severity:** Low
**Location:** `docs/reviews/override-log.md`, last row (2026-12-01, `feat/review-fix-discipline`)
**Boundary:** B4
**Move:** 5 (invert the access control model: what tells a human-authority row from a machine row?)
**Confidence:** High
**Legibility-target:** owner (reads the log as the record of human decisions)

Evidence (verbatim):
- row: `| 2026-12-01 | \`feat/review-fix-discipline\` | Commit 684c34b7's message says ... | Fact-check Mostly accurate | Accepted-immutable | The commit is below this loop's later commits and a build loop may not rewrite its branch, ...`
- `skills/code-review/references/override-log.md`: `the only row kind a run may write without a human decision. Such rows are distinguishable from human overrides: the \`Reason\` cell starts with \`[auto: code-review]\``
- same file, `Original verdict` schema: `For an \`Accepted-immutable\` row only: \`Fact-check Incorrect\``

The marker is the only thing that separates rows a run wrote without a human from rows that record an owner's decision. This row was written by the loop (eff35199, `A7 (a commit message) is Accepted-immutable, override-log row added`), but nothing marks it as machine-written. An owner or tool that filters on `[auto: code-review]` to audit what agents decided on their own will miss it. Anyone else will read it as a human override. Step 3.5 also treats Accepted-immutable rows like settled Won't-Fix rows, so the claim will not be raised again. That part is harmless here, because the claim is minor and the message cannot be edited. This is an honest slip (it confirms the fact-check's Incorrect) and the stakes are low. I list it because provenance of authority is the property at issue: under H4 an agent's call must not pass as the owner's. The off-schema `Fact-check Mostly accurate` value is a second slip in the same row. Under the branch's own rule, a Mostly-accurate claim in a commit message is now 🟢 and needs no override row at all.

**Recommendation:** Prefix the Reason cell with `[auto: code-review]`. Set Original verdict to `Fact-check Incorrect` per the schema, or drop the row and let rubric A7 close as a 🟢 under the record rule. If you keep the row, name in its Reason that the claim was Mostly accurate, as rows 81 and later already do.

#### 3. The research doc's corrected residual-risk sentence miscounts the critics' draws (one, where SKILL.md says two)

**Severity:** Informational
**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md`, "For the dev cycle", second bullet
**Boundary:** B2
**Move:** 5
**Confidence:** High
**Legibility-target:** owner (decision-031 amendment)

Evidence (verbatim):
- research doc: `the critics, security included, get one draw over code no fix touched.`
- SKILL.md Stage 1 (unchanged context): `by default code no fix touched is drawn only on the loop's first and final passes (Step 1's full-scope fallbacks add draws)`

This sentence follows my pass-1 recommendation, and the recommendation was wrong. A loop's first pass is full-scope and the confirming pass (pr-prep 3d) is full-branch, so critics see untouched code twice. Code a fix touched is seen by that fix's delta pass and again by the final pass. The accurate residual is narrower. k=3 replicates only the fact-check stage, so no critic, security included, is ever replicated within a pass, and the second critic draw comes from the final pass, not from a second clean pass. The doc errs in the conservative direction (it overstates the risk), so no defect slips through. But the owner will copy this sentence into the decision-031 amendment, so it should be right. The SKILL.md k=1 sentence states the fact-check residual correctly. It holds only because pr-prep always runs the confirming pass without `--loop-pass`, and pr-prep line 181 says it does.

**Recommendation:** Reword to: "the critics, security included, are never replicated within a pass; each line gets two critic draws before merge (first or fixing pass, and the final pass)." This is optional for this branch and can ride with the owner's 031 amendment.

## Untested bypass candidates

None. Candidates for the two guardrails in scope were traced or run.

- Record-tier rule (rubric.md, B1):
  (a) a mis-stamped `Commit:` sha: covered now by "line a pass reads".
  (b) a false `Live-verified:` trailer in a commit message: traced, not named by the list (Finding 1).
  (c) a wrong `Failure-pattern skip:` reason in the research doc: traced, not named by the list (Finding 1).
  (d) a finding about `skills/code-review/references/rubric.md` read as "its rubric file": mostly resolved by the word "file" and the "loop's own records" frame. I did not count it as a finding.
  (e) a false claim in a record about what a fix does: covered by "claim about what the code or a fix does".
- Bats negative guard `(2|two)[- ](consecutive[- ])?clean|0R\+0A` with `-i` (B5), run against sample strings:
  - Matches: `0R+0A`, `0r+0a`, `0R+0A,` and `two clean passes`.
  - Misses: `0R + 0A` (the fact-check's case), `0R/0A`, `zero red and zero amber`, and a `0R+` / `0A` split across a line break. `flat` turns the newline into a space, which gives `0R+ 0A`.

  This is a recall limit of a doc pin, not a security control, so it is not a finding. If the author wants it: `0R ?\+ ?0A`.

## Endorsement Claims

- **Claim:** The widened bats regex is a constant applied to `"$s"` with `grep -qiE`, and no repo text is re-parsed by a shell.
  **Location:** `test/skills/review-fix-discipline.bats`, the "code-review SKILL.md points to the workflow's exit rule" case
  **Evidence:** read-static
  **Verified:** read the changed case and the `flat` helper (`tr -d '\r' < "$1" | tr '\n' ' ' | tr -s ' '`).
  **Not verified:** the `fail` helper's output path, when the failure message quotes matched repo text through `$(...)` inside a double-quoted string. That is command substitution output, not re-parsed, but I did not run it in a failing case.
- **Claim:** The touched suites pass at eff35199.
  **Location:** `test/skills/review-fix-discipline.bats`, `test/skills/code-review-factcheck-replication.bats`
  **Evidence:** executed
  **Verified:** `timeout 120 bats` on both files, 23 cases, all ok.
  **Not verified:** the full suite under `scripts/confine-tests.sh`.
- **Claim:** The per-branch counter rewrite names only one zero-start path (another branch, a split's included). It adds reconciliation against the branch's review artifacts, closed rubrics included, and no path by which an honest re-dispatch on the same branch resets the count.
  **Location:** `workflows/review-fix-loop.md`, § Hard cap, the per-branch and counter-carry paragraphs
  **Evidence:** read-static
  **Verified:** read both paragraphs after eff35199.
  **Not verified:** the per-iteration header text the carry paragraph links. The fact-check reports that it says to reconcile only when unsure and does not mention closed rubrics, so how a fresh session actually recovers the count is one hop away.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The only executable change is a constant regex in a bats grep.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Record-tier carve-out names pass-read lines only, while commit messages (with gate-read trailers) join the 🟢 subject list | Low | B1, B3 | `skills/code-review/references/rubric.md` record paragraph | Medium |
| 2 | Override-log row lacks `[auto: code-review]`, so an agent's Accepted-immutable reads as a human override; Original verdict off-schema | Low | B4 | `docs/reviews/override-log.md` last row | High |
| 3 | Research doc says critics get one draw on untouched code; SKILL.md says two (conservative misstatement) | Informational | B2 | research doc "For the dev cycle" | High |

## Overall Assessment

The pass-1 fixes close pass-1 findings 3 and most of 1 and 2, and they add no new executable path. The k=1 proviso sentence in SKILL.md is accurate and correctly scoped to the fact-check. The remaining gap is Finding 1. The fix narrowed "pass or gate" to "pass" in the same commit that brought commit messages under the 🟢 rule, and commit messages carry trailers a gate reads. So an honest mis-tiering could demote a finding that a `Live-verified:` trailer is false. The general clause and the visible 🟢 row limit this, and nothing in enforcement changes, so it stays Low. Finding 2 is a provenance slip in a record the owner reads as the list of human decisions. Both fixes are one clause or one cell. No findings within the code paths read rise to Medium. The endorsement claims are pending execution verification, except the executed test run.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/security-review-2026-12-01-review-fix-discipline-pass2.md in the worktree, structured per the security-reviewer skill."
- **Answered:**
  - Saved at that path.
  - Pass-1 finding 2 is partly closed. The record wording opens no path for demoting a code or behaviour defect, but it leaves gate-read lines unnamed while adding commit messages (Finding 1, Low).
  - The k=1 rationale sentence states the fact-check residual correctly. The research doc's critic-draw count is off in the conservative direction (Finding 3).
  - The bats regex change is safe and passes, with spaced-spelling recall gaps listed under bypass candidates.
  - The fact-check's override-log row Incorrect is confirmed as a provenance issue (Finding 2).
- **Out of scope:** hostile-author paths (constraints S1). The non-security fact-check items are left to the fact-check and api-consistency critics: rubric A7's "may not rewrite its branch" wording, the research doc's "three lines" count, "so it is still fixed" against exit condition 2, "this loop's counter" in the split and size paragraphs, and the missing `Size:` line.
- **Escalate:** none to the owner from this pass beyond the existing decision-031 amendment. Finding 3 gives the amendment a corrected sentence.
