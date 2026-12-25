Commit: 1f45a2ba

# Tech Debt Triage: `feat/guard-refuse-by-mode` (contextual, advisory; pass 1)

**Verdict:** no debt here blocks the merge. One small tidy is worth doing in this pass (TD1). The shared test helper (TD5) should be its own change. Everything else can be carried. The diff also removes some debt: the wrong #39344 premise is gone from the guard, its tests and the guide, and the new Bash refusal shares one text instead of adding a second copy.

I took the Stage 1 verdicts as given. Where an item rests on one, I cite the claim and do not re-file it.

## The three deferred rows

| Row in `docs/reviews/override-log.md` | Trigger | Met? | What I would do |
|---|---|---|---|
| 1218: `soft_gate`'s flag leaves `what`/`review` unused | "a second caller needs the refusal, such as a subagent's Edit or Write; then pass the refusal's text in place of the flag" | **Yes.** The file-tool call at `:939` can now be refused. | Do **not** apply the row's prescribed fix: it no longer fits (TD1). Reorder the branches instead, and log the row as met. |
| 1219: the subagent and hard Bash refusals repeat advice | "a third Bash refusal text" | **In effect, yes.** There are three Bash refusals for a reader (hard, subagent, mode off the list), but still two templates in the code. | The diff already did the useful part by sharing `BASH_DENY`. Leave the hard text separate (TD2). |
| 1221: test setup repeated between guard test files | "a third guard test file" | **Yes, and already met on main** by `guard-scratch-pass.bats`. This diff adds a **fourth** file. | Extract a helper in a separate change, not here (TD5). |

Log a fresh row for each of the three with the new trigger given below. Otherwise the old triggers stay met with no answer recorded.

---

## TD1: `soft_gate` computes a cause that is false for one of its three branches

**Location:** `hooks/guard-trusted-writes.py:357-388`
**Nature:** structural, control flow
**Cost of Deferral:** `+0 — inert` until someone edits the subagent text
**Legibility-target:** for-author

**Evidence:**
```python
cause = (f"In permission mode {_clean(mode, 40)}" if mode else
         "With no permission mode named in this call"
         ) + ", a question to the owner is not known to work"
if not bash:
    ...
elif not can_ask:
    ...
else:
    text = BASH_DENY.format(
        why=why, write_too="ask",
        cause="The main thread would be asked; you are a subagent, ...
```
(`:370-386`; the function continues to `:397`, read)

### Carrying Cost: Low
- For a subagent in a listed mode, `cause` holds a false sentence ("In permission mode default, a question … is not known to work"). The last branch ignores it, so the output is right today.
- The next person to use `cause` there would publish the false sentence.
- The branch order also hides that `not bash` implies `not can_ask`.
- The two flags allow a fourth combination, `subagent=True` without `bash`, which is silently ignored. The file-tool call does not pass it, so nothing is wrong today.

### Fix Cost
- **Scope:** localized, one function
- **Effort:** minutes. It replaces 17 lines with 18.
- **Risk:** low. I tried the reorder on a scratch copy: 72 payloads through both versions (6 mode values, 3 mark states, Write and Bash, main thread and subagent), 0 differences.
- **Incremental?** yes

Suggested shape: test `if can_ask:` first (the subagent's text). In the `else`, compute `cause`, then choose by `if bash:`. The exact code is in `reorder.py` (path at the end).

### Urgency Triggers
- A third reason to refuse, or a subagent's Edit or Write being refused in a listed mode.

### Recommendation
**Recommendation:** Fix opportunistically

- Take it in this pass if the function is opened for another finding. It does not justify a pass of its own.
- Row 1218's fix (the caller passes the text) would now be worse. The text depends on the mode and on the mark's state, which `soft_gate` works out itself, so both callers would have to repeat that.
- `review` is still unused on every refusal and `what` on the Bash ones. Carry that.
- **New trigger for the row:** "a third reason to refuse, or a third caller".

---

## TD2: The slotted Bash text, and the overlap with the hard refusal

**Location:** `hooks/guard-trusted-writes.py:333-355`, `:869-882`
**Nature:** duplication, readability of templated prose
**Cost of Deferral:** `+1 text to re-read per new refusal reason`
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```python
"{cause}, so the command is refused and nothing ran. Don't retry it as it is. In this "
...
"again, and outside the scratchpad the Write can {write_too} too. If the command does "
"change a policy file, {change}")
```
(`:346`, `:354-355`)

### Carrying Cost: Low
- Four slots (`why`, `cause`, `write_too`, `change`) mean nobody can read a finished message in the source.
- Two full copies would be worse. About ten lines of advice are common to both, and advice that drifts apart is harder to notice than a slot.
- `{write_too}`, a one-verb slot, is about the limit of what stays readable.
- The hard refusal still repeats the "use the Read tool" and "`git commit -F <file>`" advice. It serves a different case, as row 1219 says.
- A stray brace in the template would raise an error, but the guard's `_deny_uncaught` hook turns that into a refusal, so it fails closed.
- Lines `:347` (113 characters) and `:876` (158) were left unwrapped. Rewrap them only if they are edited anyway.

### Fix Cost
- **Scope:** localized
- **Effort:** hours, mostly checking the wording for each reader
- **Risk:** medium. The five listed modes must stay byte-identical, and these texts took several review passes to get right.
- **Incremental?** yes

### Urgency Triggers
- A fifth slot, or a third way to fill `BASH_DENY`. Then write the texts out in full, or build them from named paragraphs.

### Recommendation
**Recommendation:** Carry intentionally

The diff chose the cheaper of the two forms. **New trigger for row 1219:** "a fifth slot, or a third way to fill `BASH_DENY`".

---

## TD3: Claude Code renames, adds or drops a mode, and the list must be changed by hand

**Location:** `hooks/guard-trusted-writes.py:330`
**Nature:** dependency on another program's names
**Cost of Deferral:** `+1 hand edit per mode rename or new asking mode in Claude Code`
**Failure Cost:** left blank. A rename leads to refusals, not to unasked writes. The opposite case, a listed mode that starts to drop the question, is the pre-mortem's family 13 and predates this branch.
**Legibility-target:** for-author

**Evidence:**
```python
# (header, "Modes"). It names the modes that ask, not the ones that lose the ask, so a
# new or renamed mode is refused (H2).
ASK_MODES = ("default", "acceptEdits", "dontAsk", "plan", "auto")
```
(`:328-330`)

What a rename needs:

| Renamed mode | Must change | Why |
|---|---|---|
| any of the five | `ASK_MODES` (`:330`) | Otherwise every soft write in a marked session is refused. |
| `default` or `acceptEdits` | also `NO_ASK_END` (`:336`) | Otherwise the refusal sends the owner to a mode that no longer exists. |
| `default` or `acceptEdits` | also `guides/sandbox-tool-map.md:45` | It names the same way forward. |
| `default` | also the example payload, `guides/bare-host-hook-wiring.md:175` | Otherwise the hand check reports a false "deny". |
| any of the five | the texts in TD4 and the lists in `guard-ask-modes.bats` | Documentation and tests follow. |

### Carrying Cost: Low
- The list fails in the safe direction, and the refusal names the mode it received, so one message is enough to diagnose it.
- **No test will notice a rename.** The tests feed the old names, so they stay green. The only signal is the refusal itself.
- `auto` matters most: Q-538 says it is "the mode every session here with a mode on record runs in". If it were renamed, every marked session would be refused its instruction-file edits until a release.
- The pre-mortem's story 1 says "the fix was one word in `ASK_MODES`". Its example is `default`, and for that mode the fix is at least two edits in the guard.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes for a pointer. Automatic detection would need a live run of Claude Code, which is not worth it.
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- A Claude Code release note that names permission modes.
- A refusal saying "a question to the owner is not known to work" in a session that runs in a listed mode.
- Q-538 coming back "lost".

### Recommendation
**Recommendation:** Carry intentionally

Do not build detection. One comment line at `ASK_MODES` would be enough: "`NO_ASK_END` names two of these; change both". Skip it if the comment block is not being edited.

---

## TD4: The mode rule is told in several places

**Location:** `hooks/guard-trusted-writes.py:159-177`; `guides/bare-host-hook-wiring.md:180-181`, `:206-210`; `guides/cc-isolated-usage.md:207-209`; `guides/sandbox-tool-map.md:45`; `README.md:160`; `test/hooks/guard-ask-modes.bats:20-23`
**Nature:** documentation duplication
**Cost of Deferral:** `+1 set of texts to re-read per change to the list`
**Legibility-target:** for-author

**Evidence:**
> "The guard asks only in the permission modes `default`, `acceptEdits`, `dontAsk`, `plan` and `auto`." (`guides/bare-host-hook-wiring.md:206-207`)

> "In `bypassPermissions` mode, or one the guard does not know, both are refused instead of asked" (`guides/cc-isolated-usage.md:207-209`)

### Carrying Cost: Low
- Only three places hold the full list of five: the constant with its header, one guide, and the test arrays.
- The other three texts name only `bypassPermissions` "or one the guard does not know". That wording survives a rename. It goes stale if `auto` is taken off the list, because `auto` would then be a mode the guard knows and refuses.
- The test's own copy of the list is right to keep. A test that read `ASK_MODES` would prove nothing.
- One edit is already foreseeable. If Q-538 shows the question is lost in `auto`, someone will follow the research doc's steps at `:91`, and those are incomplete (Stage 1, Claim 13b).

### Fix Cost
- **Scope:** three documentation lines and one test line
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The answer to Q-538, which is open now.

### Recommendation
**Recommendation:** Fix opportunistically

- When Claim 13b is fixed, change `auto` to `default` at `guard-ask-modes.bats:191`. Then dropping `auto` needs only the two arrays edited in that file.
- Add the three missing texts to the research doc's step list.
- Do not merge the guides' texts. Each serves a different reader.

---

## TD5: Four guard test files, each with its own copy of the same harness

**Location:** `test/hooks/guard-ask-modes.bats:13-71`; `test/hooks/guard-subagent-deny.bats:11-55`; `test/hooks/guard-scratch-pass.bats:10-67`; `test/hooks/guard-trusted-writes.bats:32-100`
**Nature:** test duplication
**Cost of Deferral:** `+1 copy of about 30 lines per new guard test file, and +9 payload edits per new input field the guard needs`
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** the same line in two files:
```bash
reason() { jq -r '.hookSpecificOutput.permissionDecisionReason' "$TEST_TMPDIR/out"; }
```
(`guard-ask-modes.bats:63`, `guard-subagent-deny.bats:48`)

`decide()` and `expect()` appear in three files, with different argument orders: `expect WANT MODE SESSION TOOL TARGET [AGENT]` (`guard-ask-modes.bats:65`), `expect WANT CMD SESSION [AGENT]` (`guard-subagent-deny.bats:50`) and `expect WANT PATH` (`guard-scratch-pass.bats:62`).

### Carrying Cost: Medium
- The cost has now shown up. Adding one input field took 9 payload edits across the four older files, all by hand.
- The same helper name taking different arguments is a small trap when copying a case between files.
- **Overlap in what is tested is small and mostly deliberate.** The unreadable-mark, hard-rule and own-scratch cases reappear in the new file, but there they run across modes. The one near-repeat is the end of the new Bash case (`:190-193`), which re-checks the subagent text that `guard-subagent-deny.bats:192` covers. Keep it, since it is the contrast to the lines above it.

### Fix Cost
- **Scope:** a new helper beside `test/hooks/hermetic-git.bash`, then four or five files
- **Effort:** hours
- **Risk:** low to medium. A shared helper with a wrong default could weaken many cases at once, so check that the new file's eight cases still fail on the old guard afterwards.
- **Incremental?** yes. The new file's `decide MODE SESSION TOOL TARGET [AGENT]` is the most general form and can be moved out as it is. Start with the three small files and leave the 1,523-line one alone.

### Urgency Triggers
- The next guard test file, or the next hook input field the guard reads. The guard is busy: 12 commits to it on 2026-12-23 and 2026-12-24.

### Recommendation
**Recommendation:** Fix opportunistically

- Not in this branch. Stage 1 measured 390 lines against a cap of 400 (Claim 32), and moving test helpers would hide a change to an enforcement hook.
- Row 1221's trigger was already met once, by the scratch-pass file, and I found no later log entry for it. Give it a roadmap line rather than a third deferral.

---

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|---|
| TD1 | `soft_gate` branch order and stale `cause` | Low | +0 (inert) | Minutes | None | Fix opportunistically (this pass, if the function is opened) |
| TD2 | Slotted `BASH_DENY`, overlap with the hard text | Low | +1 text per new reason | Hours | None | Carry intentionally |
| TD3 | Hand-kept mode list | Low | +1 edit per rename | Minutes | None | Carry intentionally |
| TD4 | Mode rule told in several texts | Low | +1 set of texts per list change | Minutes | Q-538 | Fix opportunistically (with Claim 13b) |
| TD5 | Test harness copied in four files | Medium | +1 copy per file, +9 edits per field | Hours | Next guard test file | Fix opportunistically (separate change) |

Failure cost is left out of the table because no item has a material one.

### Recommended Order
1. In this branch: TD4's one-word test change and the research doc's step list, together with the Claim 13b fix. Add TD1 if the guard is edited anyway.
2. In the override log: three new rows with the new triggers.
3. Later, on its own: TD5, before a fifth guard test file.

## Goal-Alignment Note

**Success criterion:** a review structured per the tech-debt-triage skill, returned in full.

**Answered:** the slotted text and the flags (TD1, TD2), the mode list and a rename (TD3), the texts that repeat it (TD4), test overlap (TD5), and rows 1218, 1219 and 1221, each with whether its trigger is met and what to do.

**Out of scope:**
- The design itself, Q-538's answer, and the correctness of the guard's answers.
- The Stage 1 findings, which I cite but do not re-file.
- I ran no bats suites. My only probe was the 72-payload comparison for TD1.
- I changed nothing in the worktree and left no process running.

**Escalate:** nothing blocks the merge. The orchestrator has one choice to make: whether TD5 becomes a roadmap item now (my recommendation) or is deferred again.

Scratch: `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-refuse-by-mode/debt-p1/reorder.py` (TD1's reorder and its comparison)
