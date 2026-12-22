Commit: 9b05f309

# Tech-debt critic (advisory), final confirming pass: research/probe-rerun-2-1-354 at 9b05f309

DOC = `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`.

There are four items and none blocks the merge. No measured result is disputed. Items 1 to 3 are one- or two-sentence doc edits, worth making in the wording round already planned. I checked them by reading the doc, the scripts, the roadmap, Q-474, Q-475 and Q-492, plus `fix/auto-approve-narrowing` and the diffstat of `fix/guard-taint-check-fail-closed`. I ran no probe.

## Tech Debt Triage 1: the Q-474 advice leaves the cycle a choice, and one part cannot be followed with the paste as it stands

**Location:** DOC:183, DOC:186 (also DOC:20 and DOC:179)
**Evidence (verbatim):**
- DOC:183: "**Q-474: replace the paste's managed file, or drop the question.**"
- DOC:186: "A corrected paste should run the top-level form as a separate phase, and should run a current Claude Code"
- DOC:186: "A build-time check in the image work could show the same without an owner paste."
- DOC:20: "Its replacement is under "For the dev cycle"."
- `docs/working/questions.md:130`: `docker run --rm -i --network none -u root --entrypoint bash "$IMG" -s <<'EOF'`
- `docs/roadmap.md:42`: "held on Q-474 (the host check of the managed settings file) and on the In flight probe re-run."

**Nature:** documentation, an unresolved handoff
**Cost of Deferral:** `+1 owner terminal run at risk per corrected paste issued without a version step`
**Legibility-target:** for-author

### Carrying Cost: Medium
- **Version:** the paste starts a throwaway container from the image, with no network, so it runs the image's Claude Code (2.1.316 on the one recorded host run). Swapping only the `printf` line, which is all DOC:184 supplies, repeats the version problem that put the paste on hold. The doc says "a current Claude Code" but not that `--network none` prevents an update.
- **Choice:** the doc offers three routes (replace, drop, build-time check) and recommends none.
- **Roadmap hold:** DOC:179 says the four roadmap items "stand as filed". One of them is held on Q-474, and the doc does not say whether F3 is enough to lift that hold for the design pass.

### Fix Cost
- **Scope:** localized, two or three sentences in DOC:183-186
- **Effort:** minutes
- **Risk:** low. The recommendation is a judgment, so label it as one.
- **Incremental?** yes

Suggested content:
1. State one recommendation. The doc's own evidence favours the build-time check: only "the file form behaves like the flag form" is left to show.
2. Say the design pass can start on F3 now, with the file form as its open check.
3. If a paste is still wanted, say that changing the `printf` line is not enough, because the image's version is old and `--network none` prevents an update.
4. At DOC:20, change "Its replacement" to "The replacement line".

### Urgency Triggers
- The next dev-cycle iteration, which has to update Q-474 once this merges.

### Recommendation
**Recommendation:** Fix now

The fix is trivial, and the cost of leaving it falls on the owner's time.

## Tech Debt Triage 2: the table's "candidate to beat" uses the plugin id the doc advises against shipping

**Location:** DOC:187, against DOC:117 and DOC:184-185
**Evidence (verbatim):**
- DOC:187: "F3 is the candidate to beat."
- DOC:117: `{"pluginConfigs": {"cc-plugin-sec-default@builtin": {"options": {"allowManagedModsOnly": true}}}}`
- DOC:184: `{"pluginConfigs": {"sec-default@builtin": {"options": {"allowManagedModsOnly": true}}}}`
- DOC:185: "so an older release may silently ignore the long one"

**Nature:** documentation, two spellings of one recommendation
**Cost of Deferral:** `+0 — inert` until the design pass reads it
**Failure Cost:** `Low × High`. A managed file with an id the image's version does not read would fail silently and leave the mod gap open. DOC:185's planted-mod check would catch it, if it is carried over.
**Legibility-target:** for-author

### Carrying Cost: Low
The mod-gap bullet is the one the design pass will open, and it points at the F3 row, which has the long id. The short-id advice and the required check sit under Q-474, which that reader may skip. Pass 1's A6 fixed the Q-474 bullet only.

There is also an evidence gap. The strongest results were measured with the long id only: the denied Read refused (2c), and F4, F7 and F8 not switching it off. `tools/modgap-deny-managed.sh.txt` ("run pluginopt") and `tools/modgap-managed-flag.sh.txt:110-119` show this. The short id has the load-path result only, yet DOC:185 says "The short id worked here as the long one did."

### Fix Cost
- **Scope:** localized, one clause in DOC:187 and one in DOC:185
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

Suggested content:
- DOC:187: "F3, written with the short id and checked as the Q-474 bullet says, is the candidate to beat."
- DOC:185: "The short id stopped all four load paths too; the denied-Read check and F4, F7 and F8 used the long id only."

### Urgency Triggers
- The start of the mod-gap design pass.

### Recommendation
**Recommendation:** Fix now

It takes two clauses, and the reader who needs them works on an enforcement file.

## Tech Debt Triage 3: the re-run steps omit the checkout pin, and the pin's reason is given for one harness only

**Location:** DOC:190 and DOC:195 (this extends row C3, whose fix is right but incomplete)
**Evidence (verbatim):**
- DOC:190: "To test a version change alone, pass a checkout at 48f27327 as CHECKOUT."
- DOC:195: "`rerun-retest.sh`, then `diff-verdicts.sh`; `rerun-editdeny.sh`, then `compare-editdeny.sh SCRATCH OLD_RESULTS`"
- `tools/rerun-editdeny.sh.txt:5`: "# usage: rerun-editdeny.sh CHECKOUT RESULTS_DIR"
- `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:20`: `[ -f "$QPP_W/hooks/guard-trusted-writes.py" ] || { echo "QPP_W has no hooks/: $QPP_W" >&2; exit 1; }`

**Nature:** test-baseline coupling, documented away from the point of use
**Cost of Deferral:** `+1 baseline mismatch per hook change that lands`. Two are pending: `fix/auto-approve-narrowing`, and `fix/guard-taint-check-fail-closed` (Q-490), which changes about 177 lines of the guard.
**Legibility-target:** for-author

### Carrying Cost: Medium
- **Missing from the steps:** someone following the numbered list on a later `main` gets about 50 differing re-test rows. They could read those as Claude Code changes unless they also read the bullet two above.
- **Guard dependence not stated:** the Edit-deny harness takes its hooks from CHECKOUT, and `modgap-guard.py` runs whichever guard it is given. The Q-490 branch may therefore move their stored outputs as well. The doc names only the re-test and the auto-approve hook. I did not measure which Edit-deny rows would move.
- **No refresh step:** the doc never says when to regenerate the expected file. A pinned run keeps passing against a hook this repo no longer ships.

### Fix Cost
- **Scope:** localized, about two sentences in step 3
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

Suggested content: "Pass a checkout at 48f27327 as CHECKOUT to both `rerun-*` scripts, and its guard to `modgap-guard.py`, so that only Claude Code differs from the stored results. After a hook change lands, run once on the new hooks at the same Claude Code version, review the differences, and store the new `verdicts.py` output as the expected file."

### Urgency Triggers
- Either hook branch merging. The narrowing is self-merge and already committed on its branch.
- Watch Q-492 firing (the container's Claude Code moving past 2.1.354).

### Recommendation
**Recommendation:** Fix now

Two merges that would invalidate the baseline are close, and the fix is one step's wording.

## Tech Debt Triage 4: the newly found over-approval has two possible homes and no recommendation

**Location:** DOC:181
**Evidence (verbatim):** "Suggest an Idea, or an addition to Q-475 (the owner question on whether the hook stays), since it is a cost of keeping the hook."
**Nature:** documentation, routing
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-author

### Carrying Cost: Low
The finding still holds against the parallel branch. That branch withholds approval only for a non-literal argument, and only when an `Edit` deny exists, so `cp a.txt ~/other.json` is still approved. The two homes do different jobs: an Idea is agent work, while Q-475 is the owner's keep-or-retire decision. Q-475 currently says "The hook approves two things Claude Code would not", so the owner would decide on an incomplete list.

### Fix Cost
- **Scope:** localized, one sentence
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

Suggested content: recommend adding it to Q-475 as a fact, and filing an Idea only if the hook is kept.

### Urgency Triggers
- The owner answering Q-475.

### Recommendation
**Recommendation:** Fix opportunistically

The dev cycle can route it correctly from the current text. A stated preference saves it a decision.

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | Q-474 advice: three routes, version step not workable as written, roadmap hold not addressed | Medium | +1 owner run at risk per corrected paste | | Minutes | Next cycle | Fix now |
| 2 | F3 row has the long id; the shipping advice is the short id | Low | +0 (inert) | Low × High: silently ignored managed file | Minutes | Mod-gap design pass | Fix now |
| 3 | Checkout pin missing from the steps; guard dependence and baseline refresh not stated | Medium | +1 mismatch per hook change landed | | Minutes | Two pending merges | Fix now |
| 4 | New over-approval: Idea or Q-475, no preference | Low | +0 (inert) | | Minutes | Q-475 answered | Fix opportunistically |

### Recommended Order
Make all four in one edit of "For the dev cycle", in the order 1, 3, 2, 4. None needs a new probe run or a script change.

## Goal-Alignment Note

- **Success criterion:** "a report in the tech-debt-triage skill's format with at most five items, returned as the final message."
- **Answered:** yes, with four items. Each has location, verbatim evidence, cost to carry, cost to fix, a recommendation and a Legibility-target. Rows C4 to C8 are not re-filed. Item 3 extends C3 because its fix is incomplete. Nothing on the fact-check's already-being-fixed list is re-filed; item 2 uses its long-id and short-id caveat.
- **Out of scope:** consolidating the per-run tool copies and adding expected files for the mod-gap and `cr-*` outputs (C6 and C7, deferred to the roadmap Idea "Make a version re-probe a script, not a loop"); editing `docs/roadmap.md`, `questions.md` or `watching.md`, which the dev cycle owns.
- **Escalate:** nothing blocks the merge. If item 1 is not fixed before landing, the dev cycle should not issue a corrected Q-474 paste that changes only the `printf` line.
