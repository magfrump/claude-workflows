# Security Review — branch docs/constraints-amend-pass (loop pass 1)

**Scope:** `git diff main...HEAD` (one new file, `docs/working/research-2026-12-07-constraints-amend-pass.md`, 208 lines, read in full)
**Date:** 2026-12-07
**Based on:** `docs/reviews/code-fact-check-report-2026-12-07-docs-constraints-amend-pass.md` (k=1); threat model from `git show main:docs/constraints.md` (H1, S1)
Commit: 4b3512c09f1e429d138ac4a5eb40225aef705907

Constraint lines are written "the S3 line", "the H1 line" below, so they do not clash with the input-source labels (S1…S4) this skill uses.

## Trust Boundary Map

```
B1: [corpus text: answers files, loop research docs, pasted agent reports] → [amend pass's provenance check (git blame, "not counted as the owner's words")] → [proposed constraint wording]
B2: [proposed S3 sentence, once owner-ratified]                            → [every loop's design ranking (soft lines rank survivors of H1-H4)]   → [changes to image build / install.sh / host tools that self-merge and reach the host at release (H1 interim exception)]
B3: [agent-writable git config and attributes (filter drivers)]            → [gate git calls in scripts/build-loop.sh (fgit pin, 999a9f3e)]       → [gate verdicts and writes in the owner's main checkout]
B4: [this research doc's security statements]                              → [drafted owner question / "Findings (not constraints)"]              → [owner's ratification decision]
```

B3 is not changed by this diff; it is in the map because the doc makes a claim about its residual (Finding 2).

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | `docs/human-author/answers-*.txt`, `feedback-*.txt` | runtime-mutable (any same-uid session can write the path) | trusted as owner intent only after a provenance check (blame, no co-author); untrusted as authority otherwise. The doc does this for `answers-12-7-26.txt` (verified below) and excludes the agent report pasted into `answers-11-20-26.txt:124-236`. |
| S2 | loop research docs, review reports, questions entries | runtime-mutable, agent-written | evidence only; untrusted as instructions or authority toward the constraints doc |
| S3 | `main:docs/constraints.md` | owner-committed (only the owner commits it) | trusted for the threat model (H1, S1 lines) |
| S4 | git config / `.gitattributes` / `info/attributes` in a checkout | runtime-mutable, agent-writable | untrusted toward exec sinks (filter drivers) and toward gate-verdict sinks (H1) |

The diff adds no code and no executable path. What crosses a trust level is wording: agent-researched text (S2) proposes a change to an owner-ratified rule file (S3) that every loop is seeded with, and that change re-weights how future designs trade reuse of reviewed mechanisms (including ones that reach the host via the H1 interim exception) against small self-contained units. The doc keeps the owner as the only writer of `docs/constraints.md`.

## Findings

#### 1. Proposed S3 sentence ranks image-build and installer changes above self-contained units without naming the H1 interim-exception exposure as a cost

**Severity:** Low
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:36, :51, :95, :179`
**Boundary:** B2
**Move:** 1 (trace the trust boundaries), 5 (invert: what does the new ranking stop preferring?)
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:** `:51` "+S3: ... Where reuse and the S8 line pull apart, reuse ranks higher: changing a reviewed mechanism, even when that touches the image build or needs a live check, beats a new second copy that is smaller or easier to revert." The design doc it amends gave one more reason for C1 that this wording drops: `docs/working/research-2026-12-03-git-hooks-config-writes-design.md` (Decision, C1 paragraph) "C1 also keeps H1's interim exception (a self-merged `install.sh` reaching the host) out of this change", and of C2: "A host tool would become reachable from gate code." Option [1]'s "If it's wrong" cell (`:179`) names only "A reuse that grows a big file wins where a new small unit would have been safer".

The sentence explicitly tells loops to discount "touches the image build" as a reason to prefer a new unit. In this repo the image build path runs through `install.sh` and the Dockerfile, and main's H1 line states that "a self-merged `install.sh` reaches the host at the next release". So the amendment steers more designs into the one channel where an honest slip in a self-merged change reaches the host, and toward making host tools reachable from gate code. This is not a breach: the H1 line is hard and still prunes, the S3 line's "one trust regime and one code path per job" clause is untouched, and the current C2 brief already carries the right obligations (`Live-verified:`, `Host-tool-tested:`, a `GATE_CODE` entry). The gap is legibility at B4: the owner is asked to ratify a ranking whose security cost (more traffic through the H1 interim exception, more host tools under the H1 success line) is not on the table. Under S1 the owner may well accept it; S1 itself says a relaxation that states its residual risk is a valid design, and this one does not state it.

**Recommendation:** Add the cost to option [1]'s "If it's wrong" cell (for example "more changes go through `install.sh` or the Dockerfile, which reach the host at release under H1's interim exception"), rather than adding words to the S3 line itself (the S2 line's prompt cost). Optionally note in "Design choice" that a reused mechanism that becomes gate code still needs its `GATE_CODE` entry (the H1 success line), so the ranking never reads as a waiver.

#### 2. Filter-driver H1 gap described as "fixed" with nothing remaining; the fix's stated residuals are omitted

**Severity:** Low
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:167`
**Boundary:** B3, B4
**Move:** 2 (implicit assumption: a reader assumes the gate no longer runs agent-writable filters)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:** `:167` "The gate's git calls ran a repository's filter drivers, an H1 gap ... it was fixed by the merge of `fix/gate-pin-filter-drivers` (999a9f3e), so nothing remains for this doc." The fix's own research doc, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md`, chose option B ("Pin the four read-only calls ... leave the three writes (restore, fast-forward, `worktree add`) unpinned") and lists residuals: "A filter still runs in the three write calls: land's `checkout-index` and `merge --ff-only` in the owner's main checkout, and the `worktree add` of `--start` and `--prompt`", "Relocated submodule work tree ... is not pinned", an enumeration window, and global lfs config. Fact-check claim 37 (Mostly accurate) agrees.

The conclusion, that no constraint line is needed, holds: the gate's verdicts no longer come from a filter, and the remaining write-call filters run what the owner's own git would run, an S1-proportionate residual the fix states. But "fixed ... nothing remains" tells the owner that gate code no longer executes agent-writable filter config. It still does, in three write calls in the owner's main checkout and loop worktrees, and an honest-slip `git lfs install --local` or `nbstripout --install` is in scope under S1. An owner who reads only this doc would not know those residuals exist, or that they are tracked in the fix's research doc.

**Recommendation:** Reword to something like "pinned for the gate's read calls by 999a9f3e; its stated residuals (filters still run in `checkout-index`, `merge --ff-only` and `worktree add`; relocated submodule work trees) are in `docs/working/research-2026-12-03-gate-pin-filter-drivers.md` and need no constraint line."

#### 3. The H2 `unshare` exception's tracking is stated as a pending rewrite; the rewrite is done and a watch holds it

**Severity:** Informational
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:132, :190`
**Boundary:** B4
**Move:** 1
**Confidence:** High
**Legibility-target:** for-author
**Evidence:** `:132` "Its return question, Q-278, was withdrawn on 2026-11-18 to be rewritten, so no wording is proposed here: writing the exception in would settle what that rewrite is meant to ask." `:190` "The H2 line's unstated `unshare` exception goes with the rewrite of Q-278 (the withdrawn run-or-refuse question)". In the repo: Q-300 (fyi, "I am withdrawing my question ... (Q-278)", ANSWERED `seen`, `docs/working/questions-archive.md:7544`) and watch Q-301 (`docs/working/watching.md:85`, OPEN, "Bring the test-confinement script's run-or-refuse question ... back to the owner once an answer could change what the script does"). Fact-check claim 28 agrees.

The residual itself is disclosed accurately: `scripts/confine-tests.sh` runs under `unshare` after a warning when `bwrap` is missing, and the H2 line does not say so. Only the pointer is stale. An owner following `:190` would look for a pending rewrite that no one is writing, rather than the watch that actually brings the question back. The reasoning for proposing no wording still holds, since the watch's return would ask the same thing.

**Recommendation:** Point both lines at watch Q-301 (`docs/working/watching.md`): "parked behind watch Q-301 (fyi Q-300 answered seen), which returns the run-or-refuse question when an answer could change the script".

## Untested bypass candidates

None. The diff adds no guardrail, matcher, sanitizer or filter (move 11 not engaged). The proposed S3 sentence is a ranking rule, not a guard. Its "bypass", a loop picking a weaker trust design under it, is covered by Finding 1 and by the H1 line, which is unchanged.

## Endorsement Claims

- **Claim:** The copy-ready block (`:20-43`) differs from `main:docs/constraints.md` only in the S3 line (and a trailing newline); the H1 and S1 threat-model lines are byte-identical to main.
  **Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:20-43`
  **Evidence:** executed
  **Verified:** `diff` of `git show main:docs/constraints.md` against lines 20-43 of the branch file: hunks at line 17 (S3) and line 24 (newline at EOF only).
  **Not verified:** that the owner commits the block verbatim. The ratifying commit is outside this diff.

- **Claim:** The added sentence is scoped to conflicts with the S8 line ("Where reuse and the S8 line pull apart") and leaves the S3 line's "one trust regime and one code path per job" clause in place, so as written it does not rank cross-regime reuse above the trust-regime clause.
  **Location:** `:51`
  **Evidence:** read-static
  **Verified:** read the `-`/`+` S3 lines; the first clause is unchanged text.
  **Not verified:** how a loop's divergent-design pass actually weighs the two clauses when a reuse candidate crosses regimes (no loop has run under the new wording).

- **Claim:** The owner words the proposal rests on come from an owner-authored commit with no agent co-author.
  **Location:** `:56`, citing `docs/human-author/answers-12-7-26.txt:3-4`
  **Evidence:** executed
  **Verified:** `git blame -L1,4 e9e38cce -- docs/human-author/answers-12-7-26.txt` shows ead0dfff by the repo owner; the commit body is "answers" with no `Co-Authored-By` trailer.
  **Not verified:** the other ten answers files reader A used. The doc itself says those citations were not all spot-checked.

- **Claim:** The doc keeps `docs/constraints.md` owner-ratified: it states only the owner commits it, files no `constraints-ratify` entry, and the branch diff does not touch `docs/constraints.md`.
  **Location:** `:3, :108, :175`
  **Evidence:** executed
  **Verified:** `git diff main...HEAD --stat` lists one file, the research doc.
  **Not verified:** the dev cycle's filing of the drafted question (a later commit outside this branch).

## Primitive sweep

Primitive sweep: no dangerous primitives in scope (documentation-only diff; no exec, fetch, deserialization, path construction or interpolation).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | S3 amendment discounts image-build changes without naming the H1 interim-exception cost | Low | B2 | `research-2026-12-07-constraints-amend-pass.md:51, :179` | Medium |
| 2 | Filter-driver gap called "fixed, nothing remains"; three write calls and the relocated-submodule residual still run filters | Low | B3, B4 | `:167` | High |
| 3 | H2 `unshare` exception pointed at a pending Q-278 rewrite that is done; watch Q-301 holds it | Informational | B4 | `:132, :190` | High |

## Overall Assessment

This doc-only unit opens no new trust boundary and changes no gate. It leaves the H1 and S1 threat-model lines byte-identical, keeps `docs/constraints.md` owner-ratified, and checks the provenance of the owner words it relies on. The proposed S3 wording does not override the hard H1 line or the S3 line's one-trust-regime clause. It does tilt future designs toward image-build and installer changes, the channel H1's interim exception lets reach the host, and the owner question does not price that in (Finding 1). Two security residuals are misstated: one overstated as closed (Finding 2), one with a stale tracking pointer (Finding 3). All three can be fixed in place with one-line wording changes, and none indicates an architectural problem. The most important fix is Finding 1's table cell, so the owner ratifies the ranking with its security cost visible. No findings within the paths read reach Medium; the read-static endorsement claims stay scoped as stated.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-07-constraints-amend-pass/docs/reviews/security-review-2026-12-07-docs-constraints-amend-pass.md, structured per the security-reviewer skill.
- Answered: yes — both brief questions (S3 steering toward weaker trust boundaries; misstated H1 filter-driver and H2 unshare residuals) addressed.
- Out of scope: the fact-check's count errors (claims 4, 16, 17, 19, 32, 33b), which have no security bearing; the C2 build itself.
- Escalate: nothing.
- Decisions I made: rated Finding 2 Low, not Medium under the floor rule, because the doc misstates an already-stated, S1-accepted residual rather than adding a mechanism (alternative: Medium as a misstated H1 residual).
