# Research: constraints-builder amend pass on `docs/constraints.md` (2026-12-07)

Input for the owner, not the constraints doc. Nothing here changes `docs/constraints.md`: only the owner ratifies it, by committing it themselves. The copy-ready block below is the whole file as this pass proposes it; the diff against today's file is under "Proposed diff".

- **Brief:** `docs/working/briefs/2026-12-07-constraints-amend-pass.md` (roadmap In flight, "Constraints-builder amend pass", owner Q-350 R8 [2]) · branch `docs/constraints-amend-pass` · base e9e38cce.
- **Mode:** amend (constraints-builder step 1). The baseline is `docs/constraints.md` at e9e38cce, revision 3, committed by the owner in 2620b419 on 2026-10-19 with no agent co-author. It parses: `constraints ok 4-hard 10-soft: docs/constraints.md (draft)` (installed parser, exit 0). Every ID and every line but one is kept.
- **Read, slices first from what the last run never opened.** Revision 3 was built from decision records, log rows 1-73, DD docs, answers files up to 2026-10-16, the questions archive to its line 3459 and three loop research docs (`docs/working/constraints-draft-2026-10-19.md:5-10`). The 2026-11-11 small drift audit (`docs/working/research-2026-11-11-constraint-drift-audit.md`) read six more loop records; the owner answered its four calls keep-as-is (Q-281 to Q-284, [1] each, 2026-11-13). This pass read:
  - primary evidence, inline: the eight research docs behind the drift findings recorded under the roadmap Idea "The next deep audit's sample" (`docs/roadmap.md:178-239` at e9e38cce) since 2026-11-20, and the git exec-state design doc behind Q-424;
  - one read-only reader, the author's own words since 2026-10-19: eleven answers files (`answers-10-22-26.txt` to `answers-12-7-26.txt`), `feedback-10-20-26.txt`, `feedback-10-29-26.txt`, decisions 039 and 040, and log rows 74-93;
  - one read-only reader, loop outcomes since 2026-11-12: the design-choice sections of sixteen research docs (listed under "Sources").
- **Parsed:** see "Parse" below.
- **Citations:** file:line at e9e38cce with a short quote. I spot-checked every citation in "Primary evidence" and the provenance of `answers-12-7-26.txt` (blame: ead0dfff, by the owner, no co-author trailer). The readers' citations were not all spot-checked; those I relied on are marked checked.
- **Cost:** every line rides in every loop prompt. The proposed block adds one sentence (39 words) to the S3 line and nothing else.

Failure-pattern grep: no matches found
- Grep run: `rg -n -i 'constraints\.md|soft (line|constraint)|prun|tiebreak|amend' docs/failure-patterns.md`, then `rg -n -i 'constraint|reuse|second copy|second implementation' docs/failure-patterns.md` (only the file's own "reuse a category" guidance matched).

## Copy-ready block

This doc holds the design-level constraints that steer the choices a build loop makes on its own: hard lines prune candidates, soft lines rank the survivors. Coding rules (argv and heredocs, headless `claude`, live verification, test stubs, probes) are in `CLAUDE.md`, and most of them are enforced by code.

H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit (the root-owned image payload or the host); what an agent session writes, including git config, hooks and attributes in a checkout it can write, is input to those checks, not a source of their logic. Known interim exception (Q-149 [2]): the health check runs the change's own `scripts/` and `test/`, and a self-merged `install.sh` reaches the host at the next release.
success: `rg -n -- '"command": ' hooks/wiring.json | rg -v -F -- '{{CLAUDE_DIR}}/hooks/'` prints nothing, and a new gate or reviewer path is added to GATE_CODE in `scripts/lib/dev-cycle-read.sh`.

H2: A gate or boundary fails closed and loudly: a missing dependency, unparseable or unmodelled input, absent verdict or degraded primitive refuses and names what went unenforced; nothing ships present-but-inert, and degradation only ever narrows access. A cost-saving pre-step instead falls through to the full step, and a refusal at launch names a way forward that keeps the sandbox.
success: each new failure path has a bats case asserting a refusal (or a fall-through to the full step) and a message naming the gap; `rg -n -- '^[^#]*command -v [^|]*\|\| *exit 0' hooks scripts` prints only the three existing lines in `hooks/live-verify-gate.sh` and `hooks/claude-config-audit.sh`.

H3: Every behavioural change is verifiable inside the sandbox with hermetic tests (no network, no live `claude`, no Docker, no host); a host check can add to that, never replace it, and never needs a branch image or devcontainer install or blocks normal use of the harness.
success: `bats` passes in the sandbox with new cases for the change, and `scripts/hermeticity-lint --root .` passes (both author to run).

H4: An LLM judgment is a detector, never an enforcement primitive: a blocking gate keys on something re-checkable from the artifact (an exit code, a verbatim quote with file:line), and a new judgment-based check ships advisory until a recorded falsifier passes.
success: `rg -n -e '^[^#]*claude -p' -e '^[^#]*claude_headless_flags' -- scripts/build-loop.sh scripts/dev-cycle.sh scripts/lib/dev-cycle-read.sh hooks/` prints nothing; a new judgment check is capped at amber.

S1: Security measures are proportionate: weigh a restriction's friction (egress profile work, denied tools, extra host steps) against the risk it removes given what is already permitted, and do not add a restriction whose bypass is already allowed; a relaxation that states its residual risk is a valid design. Gates defend against honest slips by a same-uid loop, not a deliberately hostile one, and no restriction may stop all self-merges.
S2: Cost scales by passes, tasks and rounds: add no new mandatory agent dispatch per pass and no more than about 30 lines to always-loaded context (no `@` imports in instruction files) unless the design states the measured delta and why it pays.
S3: Reuse the existing reviewed mechanism (launcher, installer, gate, helper) before adding a second; one trust regime and one code path per job, and one source of truth per rule or grammar, never restated. Where reuse and the S8 line pull apart, reuse ranks higher: changing a reviewed mechanism, even when that touches the image build or needs a live check, beats a new second copy that is smaller or easier to revert.
S4: Put mechanical steps in tested scripts rather than prose; prose that must guide behaviour arrives at the moment it is needed.
S5: Establish the motive before comparing options; the status quo and deciding against a feature are valid outcomes, and value in real use outside this repo outranks loop-internal metrics.
S6: A new script, skill or workflow needs a call site something actually runs (reachable, not frequently used) and a claimed benefit with an observable that could come out negative; a step that cannot run is re-implemented or removed, never left listed as optional.
S7: Measure before budgeting a saving; a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check.
S8: Keep units small and dependency-free: under the ~400-line cap (log row 62), no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`), python3 stdlib and bash, no new image package without a decision that names it, and a change one `git revert` undoes.
S10: Spend the user's attention last: at most one host paste per verification, no new recurring host chore or trust decision, nothing left behind to clean up, no merge or loop that waits on the user's manual action when a fail-closed alternative exists, and no safety that depends on the user remembering a flag.
S11: Portable where it costs little: AGENTS.md-readable instructions over Claude-Code-only hooks, pure-text mechanisms over kernel or platform primitives.

## Proposed diff

Against `docs/constraints.md` at e9e38cce. One changed line; the block above is the file with it applied. It is the tentative pick [1] of the one owner question below; each other option is a different one-line change (or none), drafted in that question's table.

```diff
-S3: Reuse the existing reviewed mechanism (launcher, installer, gate, helper) before adding a second; one trust regime and one code path per job, and one source of truth per rule or grammar, never restated.
+S3: Reuse the existing reviewed mechanism (launcher, installer, gate, helper) before adding a second; one trust regime and one code path per job, and one source of truth per rule or grammar, never restated. Where reuse and the S8 line pull apart, reuse ranks higher: changing a reviewed mechanism, even when that touches the image build or needs a live check, beats a new second copy that is smaller or easier to revert.
```

Evidence, one line per changed line:

- The `+` line: the owner's note on Q-424 [2], `docs/human-author/answers-12-7-26.txt:3-4` ("Q-424: [2]" / "I may want to adjust the constraint to prioritize re-using code more often"; owner-written, blame ead0dfff, no co-author), after the git exec-state design picked C1, a new library, over C2, reuse of `devcontainer-config/cc-exit-scan.sh`, on the S8 line as tiebreaker (`docs/working/research-2026-12-03-git-hooks-config-writes-design.md:188`, "Tiebreaker: S8, a small dependency-free unit that one `git revert` undoes and that leaves the image build and the host tools alone"); C1 then reached the review cap with three reds, all in its walk of submodule and worktree git dirs, which the reused scan already covers (Q-424's entry, `docs/working/questions.md:78-114`, option [2]: "reuse `cc-exit-scan.sh`, which already walks submodules and worktrees").

## Parse

The installed parser on this whole doc (`timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/working/research-2026-12-07-constraints-amend-pass.md`):

`constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)`, exit 0. The ID-like line starts (`rg -n '^[-*> ]*[*_]*[HS][0-9]'`) are the block's fourteen lines and one `-S3:` line inside the diff fence, which the reader skips.

## Primary evidence: the drift findings since 2026-11-20

Each finding was recorded by the dev cycle's drift check (step 4 of `skills/dev-cycle/SKILL.md`: "a soft constraint that pruned an option, and a constraint not in the file that decided the pick") under the roadmap Idea "The next deep audit's sample". For each I asked the 2026-11-11 audit's question: would the pruned option have won without the soft line? Verdicts use that audit's words, **label only** (the option lost on ranking, or on a hard or brief line too), **unwritten rule decided** and **false alarm**, plus one of this pass's own, **changed the pick** (the audit's nearest term was "acted as hard").

| Merge | Record | What was flagged | Verdict |
|---|---|---|---|
| f6d555d8 | `docs/working/research-2026-11-20-health-checkout-prep.md:38` | option B pruned on "nothing writes outside the health checkout", a rule in no constraint line | unwritten rule decided; its source is the brief (`docs/working/briefs/closed/2026-11-20-health-checkout-prep.md`), one decision |
| 58efb632 | `docs/working/research-2026-11-20-report-findings-f8-f12.md:30-31` | option [3] "puts skill behaviour in the harness (S3)"; the pick turned on Q-332 keeping regeneration on the host | label only for the S3 line; the Q-332 rule is superseded (Q-332 was answered "drop" once the regeneration ran in the sandbox, `docs/working/questions-archive.md`, entry Q-332) |
| 7df8055c | `docs/working/research-2026-11-23-board-split.md:24` | option D fails "the no-behaviour-change goal (a rewrite, not a split), S8's one-revert unit" | false alarm: the brief's goal pruned it |
| 42e61464 | `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:122` | [6] pruned on the S1 line alone ("would ask for a trailer on all of them or stop them"); [8] on the S3 and S8 lines | label only: [6] would ask for a trailer on, or stop, every loop commit, which no pick could accept; [8] is "a second mechanism that still has to find the directory" |
| 044545c3 | `docs/working/research-2026-11-25-guides-paste-check-test.md:167` | [10] "fails its C1 and C3, and repo S10" | false alarm: two brief hard lines pruned it |
| 8a9f9a84 | `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:346, 344, 100` | design choice 3: [10] "pruned: S8", [8] partly S2; design choice 1: [13] on a brief line and S10 | label only: in choice 3, [7] is ✓ in every column (`:343`), so [10] could not have won; [13] also fails brief line C5 |
| f0726391 | `docs/working/research-2026-11-26-live-verify-trailer-scan.md:61` | (9) "pruned: 26 lines nobody acts on (S10)" | label only: (9) prints the pick's zero lines plus a second class of 26 lines nobody acts on (`:51`, `:55-64`) |
| e4977f85 | `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:44, 54` | option 4 pruned on the S10 line in two design choices, option 5 on the S2 line in the first (`:44`) | label only: in the first, option 4 waits "when a fail-closed alternative exists" and option 5 "the loop cannot answer it anyway" (`:44`); in "What [4] does", option 4 leaves the owner's choice "never acted on" (`:52`). The roadmap record (`docs/roadmap.md:238`) puts both under one choice |
| (Q-424) | `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:177-188` | not a drift-check flag: the S8 line tiebroke C1 over C2 against the S3 line | **changed the pick**, and the owner then overruled it (Q-424 [2]) |

What they add up to:

- Of the eight flagged records, none had its outcome changed by a soft line: five are label only, two false alarms, and one (f6d555d8) was decided by a rule outside the file, from its own brief, on one decision: decision-local. The 2026-11-11 audit's six records had the same shape (one unwritten rule, the rest wording or false alarms, no changed pick), with different counts.
- The one soft line that changed an outcome is the S8 line, as a Path C tiebreaker, against the S3 line, and the owner reversed it. The S8 line is the usual tiebreaker in Path C picks: it also broke ties in `docs/working/research-2026-11-12-sandbox-return-research.md:76` ("tiebreaker: S8, one helper versus a multi-unit rewrite") and `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:109` ("the tiebreaker is S8 and S5"), neither against reuse.
- The repeated "pruned on a soft line" flags come from how loops write their records, which the divergent-design workflow allows: its step 3 says "Discard anything with ⚠ on a hard constraint or mostly ✗ across the board" (`workflows/divergent-design.md:172`), so an option mostly ✗ on soft lines is discarded and recorded as pruned by them. That is a workflow and drift-check matter, not a wording fault in `docs/constraints.md`; see "For the dev cycle".
- The clauses loops treat as prohibitions are the same ones as before: the S10 owner-wait clause (e4977f85, as in 546788f2 on 2026-11-11), the S1 "no restriction may stop all self-merges" clause (42e61464) and the S2 dispatch clause (e4977f85, 8a9f9a84). None changed an outcome. The owner kept the S10 and S8 clauses as they are on 2026-11-13 (Q-282 [1], Q-283 [1]), and nothing since gives a reason to ask again.

## Design choice: how the S3 and S8 lines rank (divergent design)

**Motive (S5).** The owner's Q-424 note asks for it, and the one recorded case cost a build loop three review passes on a second implementation of a walk (submodules, worktrees) that the reused mechanism already covers. The status quo (option 4) stays a valid answer: the owner wrote "I may want", not "change it".

**Constraints.** The repo's H1-H4 lines all pass for any wording (a text change to one line). Ranking: S2 (every word rides in every loop prompt), S3 (state the order once, in one line), S5 (motive), S10 (a reuse that touches the image build costs one host paste for its live check, within "at most one host paste per verification"). The brief's own: the owner ratifies; no S1 wording for other authors (Q-422 [3], `docs/human-author/answers-12-7-26.txt:1`).

**Candidates.**

1. Add to the S3 line that reuse ranks above the S8 line where they pull apart, naming the costs that decided C1 (an image-build change, a live check, a harder revert) as not enough to prefer a new copy.
2. Add to the S3 line only "it outranks the S8 line where the two pull apart".
3. Drop the clause "and a change one `git revert` undoes" from the S8 line, the clause C1's tiebreak quoted, and state no order.
4. No change (status quo).
5. State an order for every soft line (list them in priority order, say so in the preamble).

**Prune and rank.** Candidate 5 is out: it sets ten rankings the evidence speaks to one of, and every loop prompt would carry orders nobody decided (S5). Candidate 3 removes a clause that also ranked other picks correctly (the board split's option D, `docs/working/research-2026-11-23-board-split.md:24`) and leaves the next S3-against-S8 tie to "small and dependency-free", which still favours a new copy. Candidates 1, 2 and 4 survive. 1 against 2: 2 is shorter (S2), but a loop reading only "outranks" can still argue that touching the image build is a cost outside the S8 line, which is the argument C1 made (`:188`, "leaves the image build and the host tools alone"); 1 names it. 4 keeps the prompt as it is and leaves the next tie to the same tiebreaker.

**Decision: no clear winner between 1 and 4 (divergent design's Path C), tentative pick 1.** The axis is how much the owner wants to bind a preference given once, on one case. Tiebreaker: the owner's own words point at a change ("prioritize re-using code more often"), and 1 is the only wording that would have flipped C1. Only the owner ratifies, so the pick is a proposal; the question is below.

**Other choices (one-line notes, fewer than three options each):**

- Where the order is written: in the S3 line, the line that wins, so it is stated once (S3); the S8 line is not touched.
- Whether to file a separate `constraints-ratify` entry (constraints-builder step 8): no; each option of the S3 question quotes its exact text, so answering it is the ratification, and a second entry would ask the same thing twice.

## Other candidates (sorted)

From the two readers and the primary evidence. Only the S3 change is in the block.

**Left out**

| Candidate | Why left out | Sources |
|---|---|---|
| "nothing writes outside the checkout under check" | one decision, from its own brief; decision-local | `docs/working/research-2026-11-20-health-checkout-prep.md:38` |
| Q-332's "keep the full fact-check regeneration on the host" | superseded: Q-332 answered "drop" once the regeneration ran in the sandbox | entry Q-332, `docs/working/questions-archive.md` |
| teammate and stranger wording in the S1 line | the owner chose [3], never in this repo | `docs/human-author/answers-12-7-26.txt:1` (Q-422) |
| "remove every restriction without a specific, in-scope threat" | a cleanup rule applied when auditing existing gates, not before choosing a design; the S1 line already ranks new restrictions by it | log rows 79-83, `docs/decisions/log.md:102-106` (owner 2026-11-01, transcribed) |
| promote the prohibition-shaped clauses of the S1, S2 and S10 lines to hard lines | no outcome changed; the owner kept the S10 clause (Q-283 [1], 2026-11-13) and the S1 and S2 clauses were never put to the owner; re-asking spends attention for no new evidence | table above |
| a priority order for all soft lines | candidate 5 above | |
| the review tier is not cut for small units | the S7 line plus `workflows/review-fix-loop.md` already hold it; practice, enforced by the gate's rubric line | log row 90, `docs/decisions/log.md:113` (Q-384 [1]) |
| convention changes ship with migrations | practice, enforced by `scripts/lib/migrations.sh` | `docs/human-author/feedback-10-29-26.txt:3`; log row 78 |
| the questions doc is the owner's single entry point | code-enforced: `scripts/questions.sh check` refuses other routes | decision 040 |
| boundary fixes never widen the reachable set | decision-local to the egress resolver | decision 039 |
| act now when cheap and measure in parallel | narrows the S7 line once; one decision | `docs/human-author/answers-11-11-26.txt:16`; log row 89 |

**Findings (not constraints)**

- The H2 line has an owner-granted exception it does not state: `scripts/confine-tests.sh` runs under `unshare` after a warning when `bwrap` is missing (Q-272 [1] "to start"; log row 87, `docs/decisions/log.md:110`, "It is not written into `docs/constraints.md`"). The H1 line records its own interim exception (Q-149 [2]); the H2 line does not. Its return question, Q-278, was rewritten on 2026-11-18 as an fyi (Q-300, answered `seen`) and a watch, Q-301 (`docs/working/watching.md:85`), which brings the run-or-refuse question back once an answer could change what the script does. No wording is proposed here: writing the exception in would settle what that watch is meant to ask.
- The S2 line's "about 30 lines to always-loaded context" is applied by loops to skill text, which loads only when the dev cycle runs. Two records say so themselves (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:77`, "S2's 30-line budget is for always-loaded context, and the skill loads only when the dev cycle runs"; `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:728`). The misreading only ever pushes toward shorter skill text, so no change is proposed.
- The owner accepted a recurring item against the S10 line's "no new recurring host chore": the quarterly threat-model walkthrough (Q-340 [1], `docs/human-author/answers-11-20-26-2.txt:1`). A walkthrough is not a host chore, so the line holds as written.
- `docs/human-author/answers-11-20-26.txt:124-236` is an agent's audit report pasted into an author path (reader A's provenance note); it was not counted as the owner's words.
- No corpus text asked this pass to act or claimed authority.

**From the loop outcomes (reader B, sixteen research docs since 2026-11-12)**

How often each line did what, counted in documents out of sixteen (the reader's tally, not re-counted): decided a pick / used alone to prune / traded away.

| Line | Decided | Pruned alone | Traded away |
|---|---|---|---|
| the H2 line | 6 | 6 | 0 |
| the H4 line | 1 | 5 | 0 |
| the S3 line | 7 | 3 | 2 |
| the S5 line | 6 | 1 | 0 |
| the S8 line | 5 | 0 | 2 |
| the S10 line | 5 | 3 | 2 |
| the S2 line | 3 | 2 | 1 |
| the S1, S4, S6, S7 lines | 1 to 3 each | 1 to 3 each | 0 to 2 each |
| the H3 and S11 lines | 0 | 0 | 0 |

- The S3 and S8 lines pulled apart three times: reuse won twice (`docs/working/research-2026-11-19-area-b-ask-habituation.md`, choice B2, growing `scripts/questions.sh` over a second parser; `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md`, no separate library) and the S8 line won once, the git exec-state C1 pick the owner reversed. So option [1] of the question below writes down what loops already do in most cases.
- The H3 and S11 lines decided nothing and pruned nothing alone in sixteen docs; the H3 line was cited as agreement ten times. Both pass every design built here, which is the "fewer is better" signal (constraints-builder, "Why the doc matters"), but neither has been shown to cost anything, so no removal is proposed.
- Left out, each with the reason:
  - "a loop's own report about itself is never a gate input" (5 decisions, e.g. `docs/working/research-2026-11-25-fact-check-policy-practice.md:181`): already the H4 line's "keys on something re-checkable from the artifact"; that record notes the H4 line does not name self-reports (`:345`), but every prune it caused was correct, so no wording change.
  - "an approval binds one exact tip": gate code and tests enforce it (`test/scripts/build-loop-merge.bats`); code-enforced.
  - "only the owner changes answer sources, review-policy numbers, the floor, this doc": authority boundary; the floor enforces it.
  - "every review pass is a `/code-review` run": the owner's review policy (log row 90), enforced by the gate's rubric line; practice.
  - "no work waits on an owner answer, and every question names an interim": already the S10 line's owner-wait clause plus the global instructions' questions-doc grammar.
  - "a new check never changes what existing artifacts mean" (4 decisions, e.g. `docs/working/research-2026-11-26-code-review-every-pass.md:193`): a bats case on a pre-change fixture enforces it on any built design, so it is practice under the owner's narrower bar; agent-sourced only.
  - "one meaning per status or exit code", "detect by state or allowlist, not command text", "untrusted text cannot forge a listing line": agent-sourced, two to four decisions each, all testable on the built design; practice.
  - "a mechanism for an unseen failure ships behind a countable revisit trigger" (6 deferrals): already the S5 and S6 lines' motive and observable clauses.
- Findings from this slice:
  - The S8 line's "no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`)" reads to loops as either a closed list or examples: five docs argue whether `scripts/build-loop.sh`, `scripts/questions.sh`, `hooks/guard-trusted-writes.py` or `scripts/lib/dev-cycle-read.sh` may grow (e.g. `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:170`, "not one of the files S8 freezes, but it grows"). The owner kept this clause as it is on 2026-11-13 (Q-282 [1]); the reading most loops took, the two named files only, is the interim, and no question is drafted because it decided no pick.
  - The gate's git calls ran a repository's filter drivers, an H1 gap the git exec-state design recorded (`docs/working/research-2026-12-03-git-hooks-config-writes-design.md:199-207`); the merge of `fix/gate-pin-filter-drivers` (999a9f3e) pinned filter drivers for the gate's read calls, and its research doc (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md`, "Residuals") states seven residuals that are left, among them filters in the three write calls and relocated submodule work trees. That is gate work under the H1 line as written, so nothing remains for this doc.

## For the dev cycle

### Owner question (one decision, for the cycle to file as its own `you: judgment` entry)

How should constraint S3 (reuse the existing reviewed mechanism) and constraint S8 (keep units small; one `git revert` undoes the change) rank when they pull apart?

Both are soft lines in `docs/constraints.md`, so they rank options rather than rule them out. In the git exec-state design (Q-424), S8 broke the tie for a new small library over reusing `devcontainer-config/cc-exit-scan.sh`; the library then hit the review cap on submodule and worktree paths the reused scan already walks, and you chose reuse, noting "I may want to adjust the constraint to prioritize re-using code more often." Ratifying means you commit `docs/constraints.md` yourself; no agent writes it.

Option [1] appends this sentence to the S3 line (39 words):

> Where reuse and the S8 line pull apart, reuse ranks higher: changing a reviewed mechanism, even when that touches the image build or needs a live check, beats a new second copy that is smaller or easier to revert.

The security cost it discounts: an image-build change goes through `install.sh` or the Dockerfile, and a self-merged `install.sh` reaches your host at the next release (the known interim exception in hard constraint H1). Such a change carries a `Live-verified:` trailer (`Host-tool-tested:` for a host tool such as `cc-exit-scan.sh`), but the hook checks only that the trailer is there, so "no" passes, and it does not see a commit made in another worktree, as build loops make theirs; its live check can still be owed when it merges.

- **Read:** `docs/working/research-2026-12-07-constraints-amend-pass.md`, sections "Design choice" and "Proposed diff".

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Reuse ranks higher, costs named** (tentative pick) | Append the sentence above to the S3 line | One commit; 39 words in every loop prompt | A reuse that grows a big file or changes the image build wins where a new small unit was safer |
| **[2] Reuse ranks higher, short** | Append "It outranks the S8 line where the two pull apart." to the S3 line | One commit; 10 words per prompt | A loop can still call an image-build change a cost outside S8 and pick the new copy |
| **[3] Drop S8's one-revert clause** | Remove ", and a change one `git revert` undoes" from the S8 line; state no order | One commit | The next tie still goes to the smaller new unit |
| **[4] No change** | `docs/constraints.md` stays as it is | None | Loops keep tiebreaking on S8 against reuse, and you overrule them case by case |

- **Interim:** [4]: `docs/constraints.md` is unchanged until you commit it. The reuse build of the git exec-state flag (brief `docs/working/briefs/2026-12-07-git-exec-state-c2.md`) already follows your Q-424 answer, so nothing waits on this.
- **If the answer differs:** nothing is redone; you commit the text your option names, or nothing.

### Not an owner question

- A roadmap Idea for the cycle: make the divergent-design workflow's step 3 (`workflows/divergent-design.md:172`, "or mostly ✗ across the board") record an option lost on soft lines as "ranked below", not "pruned", and let the drift check count a soft-line prune only when the pruned option would otherwise have won (the 2026-11-11 audit's note, `docs/working/research-2026-11-11-constraint-drift-audit.md`, "What the six add up to"). Signal: eight flagged records since 2026-11-20, none with a changed outcome. Gate code and a workflow file, so a review unit.
- The H2 line's unstated `unshare` exception goes with watch Q-301 (the test-confinement script's run-or-refuse question, waiting until an answer could change what the script does), not with this pass.

## Sources

- Primary: the eight drift-finding records and the git exec-state design doc, cited in the table above; `docs/roadmap.md:178-239`; `docs/human-author/answers-12-7-26.txt:1-4`; entries Q-422 and Q-424 (`docs/working/questions.md`), Q-281 to Q-284 and Q-332, Q-278 (`docs/working/questions-archive.md`).
- Reader A (the author's words since 2026-10-19): `docs/human-author/answers-10-22-26.txt`, `answers-10-28-26.txt`, `answers-11-3-2026.txt`, `answers-11-7-26.txt`, `answers-11-11-26.txt`, `answers-11-19-26.txt`, `answers-11-20-26.txt`, `answers-11-20-26-2.txt`, `answers-11-23-26.txt`, `answers-11-24-26.txt`, `answers-12-7-26.txt`, `feedback-10-20-26.txt`, `feedback-10-29-26.txt`; `docs/decisions/039-pin-resolver-to-phase-a.md`, `docs/decisions/040-questions-doc-owner-only.md`; `docs/decisions/log.md` rows 74-93.
- Reader B (loop outcomes since 2026-11-12), design-choice sections of: `docs/working/research-2026-11-19-generated-file-conflicts.md`, `research-2026-11-19-area-a-merge-friction.md`, `research-2026-11-19-area-b-ask-habituation.md`, `research-2026-11-20-board-feedback-research.md`, `research-2026-11-20-harness-feedback-triage.md`, `research-2026-11-25-board-answer-paste-on-early-stop.md`, `research-2026-11-25-rerun-040-asks-research.md`, `research-2026-11-25-fact-check-policy-practice.md`, `research-2026-11-26-code-review-every-pass.md`, `research-2026-11-26-board-review-fix-loop.md`, `research-2026-12-01-review-loop-cap-research.md`, `research-2026-12-02-031-fix-drift-widen-or-accept.md`, `research-2026-12-02-approval-carries-to-unchanged-tip.md`, `research-2026-12-03-retire-self-improvement-research.md`, `research-2026-12-03-git-hooks-config-writes-design.md`, `research-2026-12-03-foreign-repo-first-open-check.md`.
- Skill and workflow text: `skills/constraints-builder/SKILL.md`, its `references/`, `skills/dev-cycle/SKILL.md:685-691` (the drift check), `workflows/divergent-design.md:158-178`.

## Notes for the skill (constraints-builder)

- In amend mode the drift findings were mostly the record's wording again (seven of eight here, the eighth an unwritten rule; on 2026-11-11, five of six, the sixth also an unwritten rule). The question "would the pruned option have won without this line?" sorted all eight in minutes; the skill could make it the first test of an amend run.
- The one finding that changed an outcome was not a drift-check flag at all: a Path C tiebreak the owner overruled. Owner answers that reverse a tentative pick are the strongest amend evidence and the drift check does not see them; the skill's "Re-running" list could name them.
- The brief's output (a research doc, the questions in a "For the dev cycle" section) differs from step 6's working-doc path and step 8's questions entry; a loop cannot write the questions files. The skill could say that in a loop the entry is drafted for the cycle instead.

## Files read

Last verified: 2026-12-07
The files under "Sources", plus `docs/constraints.md`, `docs/working/constraints-draft-2026-10-19.md`, `docs/working/research-2026-11-11-constraint-drift-audit.md`, `docs/working/briefs/2026-12-07-git-exec-state-c2.md` and `docs/failure-patterns.md`.
