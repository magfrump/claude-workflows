# Code Fact-Check Report

**Commit:** e6e7c5fe

**Repository:** /workspace/.worktrees/wt-2026-12-25-loop-wrong-brief-stop (HEAD e6e7c5fe)
**Scope:** three submitted claims only, no harvesting; cited lines re-mapped from 8e7c2f85 to HEAD
**Checked:** 2026-12-25
**Total claims checked:** 3
**Summary:** 3 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Submitted Claims

## Claim 27: "The wrong-brief stop bullet and its four outcomes contain no `--merge` step, and the bullet says to 'merge nothing on its branch'."

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:961-992`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of the wrong-brief `stopped` bullet and its four outcomes, plus how step 7 acts on answers to the `stopped-`/`capped-` entry it files; does not establish that any gate code enforces this (it is an instruction to the orchestrator), nor anything about the separate `ready` bullets, which do merge.

The bullet opens (`skills/dev-cycle/SKILL.md:961-963`):

```
- **stopped**, its REASON starting `brief looks wrong:`: the loop says that the brief's motive
  or goal rests on something false. That is usually this cycle's own mistake, so settle it here,
  and merge nothing on its branch. Read the claim (`--marker BRIEF`; a skip changes nothing
```
(excerpt ends :963; enclosing bullet continues to :992 — read)

A count over lines 961-992 gives 0 occurrences of `--merge` and 0 of `--approved` (paraphrased — no quote available because the claim covers absence of text). Besides "merge nothing", "merge" occurs there twice, neither of them a step: "a merge entry's [1] accepted the claim instead" (`:972`) and "never turn `Policy: review` into `self-merge`" (`:988-989`).

The four outcomes end as follows:
- **Does not hold:** "Add `auto@TIP12=redispatch`" (`:973`).
- **Owner decision in doubt:** "file the `stopped` entry below" (`:978`), or at DISPATCHED 4 the `capped-` entry (`:981-982`).
- **Work left, DISPATCHED under 4:** "rewrite the brief in place" (`:984`).
- **Holds otherwise:** "drop the brief" (`:990`).

The entry's answers do not merge either: "A stopped entry: `keep` re-dispatches (a `capped-` one's changes nothing); `drop` closes the brief" (`:1162-1163`).

**Evidence:** `skills/dev-cycle/SKILL.md:961-992`, `skills/dev-cycle/SKILL.md:1162-1164`

---

## Claim 28: "For a self-merge brief, a criterion claim that fails the check, or that cannot be checked, is routed to a send-back, or to a merge entry at DISPATCHED 4."

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:1005-1016`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill's written route for a `ready` self-merge brief whose marker body (or, on a marker skip, research doc) names a criterion as resting on something false; does not establish that code detects such a claim or blocks a `--merge` run without the check, that a loop always names its unmet criterion, or that nothing merges when the claim holds (it does merge, unless the criterion carries out an owner decision).

The failing branch is explicit (`skills/dev-cycle/SKILL.md:1009-1012`):

```
  and a bare [3] does not ask for. On a self-merge brief, a claim that holds merges, the criterion
  named under the `merged` line. A claim that fails is not merged: add
  `auto@TIP12=redispatch`, and step 10 sends it back. At DISPATCHED 4, or when the claim holds
  but the criterion carries out an owner decision, file a merge entry as for review instead, its
```
(excerpt ends :1012; enclosing bullet continues to :1016 — read)

The "cannot be checked" half is reached by cross-reference; this bullet does not state it. The bullet says "Check the claim, before any merge, as a wrong brief's (above)" (`:1006-1007`). That check defines failure as "**It does not hold**, which includes evidence missing from the research doc, evidence you cannot check (say what, and why)" (`:970-971`). An uncheckable claim is therefore a failing one and takes the same route.

Two neighbouring rules agree:
- An unreadable marker does not bypass the check: "A skip is recorded, and the merge goes ahead, but for a criterion called wrong (next)" (`:1004`). The bullet then reads the research doc: "its body (on a skip, its research doc)" (`:1005`).
- A path refusal at the DISPATCHED 4 `--check` keeps the route: "a refusal of the paths is still that merge entry" (`:1013-1014`).

**Evidence:** `skills/dev-cycle/SKILL.md:970-974`, `skills/dev-cycle/SKILL.md:993-1016`

---

## Claim 29: "The outcomes are read in order, with the owner-decision case ahead of the rewrite and the drop, and a test in test/scripts/build-loop-orchestrator.bats pins that order."

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:969-992`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "first that fits" wording, the order of the four outcomes in the text, and that the named test passes at HEAD and fails when the owner case is moved after the rewrite or after the drop; does not establish that an orchestrator will correctly recognise an owner decision or follow the order at run time (the test matches text).

The rule is "which of these followed, the first that fits:" (`skills/dev-cycle/SKILL.md:969`). The outcomes then appear as "**It does not hold**" (`:970`), "**It holds and puts an owner decision in doubt**" (`:975`), "**It holds, work is left and DISPATCHED is under 4**" (`:984`) and "**It holds otherwise**" (`:990`).

The test asserts the order (`test/scripts/build-loop-orchestrator.bats:1878`):

```bash
[[ "$a" == *"**It does not hold**"*"**It holds and puts an owner decision in doubt**"*"**It holds, work is left"*"**It holds otherwise**"* ]] || { echo "the outcomes are out of order"; return 1; }
```
(excerpt ends :1878; enclosing `@test` starts at :1860 and continues to its closing brace — read)

It also requires the string "which of these followed, the first that fits:" (`:1865`).

Execution provenance:
- **Run at HEAD.** Command: `timeout 500 bats -f "step 7 checks a loop's claim that its brief is wrong" test/scripts/build-loop-orchestrator.bats`. Working directory: the worktree. Started 2026-12-25T22:53:37Z, exit 0, `ok 1`.
- **Order mutation.** Command: `timeout 580 python3 -W ignore mutate.py`. Working directory: the scratch `sub/` directory. It ran the same test, with `timeout 200`, in a scratch copy of HEAD that has since been removed. The script exited 0; per-case results:

| Case | Time (UTC, 2026-12-25) | Test exit | Output |
|---|---|---|---|
| Unmodified control | 22:54:02 | 0 | `ok 1` |
| Owner case after the rewrite | 22:54:04 | 1 | "the outcomes are out of order" |
| Owner case after the drop | 22:54:06 | 1 | "the outcomes are out of order" |

**Evidence:** `skills/dev-cycle/SKILL.md:968-992`, `test/scripts/build-loop-orchestrator.bats:1860-1878`, `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop/sub/order-test.txt`, `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop/sub/mutate.txt`, `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop/sub/mutate.py`

---

## Claims Requiring Attention

None.

**Legibility-target** (all three claims): the code-review orchestrator, mapping each verdict back to security-reviewer's "What Looks Good" list. The skill file does not define this field, so this is my reading of the brief.

## Goal-Alignment Note

- **Success criterion:** met. Each of the three submitted claims has a verdict, and no other claims were harvested.
- **Out of scope:** nothing in the worktree was changed, and no report file was written there. The execution logs are only in the scratch directory; copy them if the review record must keep them.
- **HEAD drift:** the commit after 8e7c2f85 (e6e7c5fe) reworded parts of both cited bullets. The verdicts are for the text at e6e7c5fe.
- **Limit for the consumer:** Claims 27 and 28 clear the skill's written instructions only. No gate code enforces them, which matches the PR's stated "No gate code changes".
- **Open:** nothing.
