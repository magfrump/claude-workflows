# Tech-debt triage: research/edit-deny-untested-cases

Commit: bcc931ae
Date: 2026-12-15
Scope: `git diff main...HEAD` (20 files, +2,344 lines): one research doc, a 16-file probe harness stored as `.txt` under `runs/edit-deny-probe-2026-12-15/harness/`, and three result files under `runs/edit-deny-probe-2026-12-15/results/`.
Critic: tech-debt-triage (contextual, advisory). The bar is the one for research run data. Nothing here is shipped code or called on a schedule, and nothing in `hooks/`, settings or wiring changes.

Debt claims were checked as follows:
- `fakeapi.py.txt` and `driver.py.txt` are byte-identical to Appendix A's `fakeapi.py` and `driver.py` blocks in `docs/working/research-2026-12-15-permission-premises-retest.md` (code blocks extracted and compared with `cmp`).
- The diff file covers exactly four changed files: `hook-decide.sh`, `run-probe.sh`, `summarize.py` and `run-all.sh`.
- The `.txt` convention has precedent: `runs/fix-drift-replay-2026-12-15/run.sh.txt`.
- `runs/` has no `.gitignore` entry for `out/` or `tmp/`.

The roadmap item asked for this unit to "extend the re-test's Appendix A harness" (`docs/roadmap.md:56`), so the second copy was sanctioned. The debt is in what the next unit does with it.

## Findings

### TD1: The permission-probe harness now exists twice, with no canonical copy

**Severity:** Low
**Location:**
- `runs/edit-deny-probe-2026-12-15/harness/` (all 16 files)
- `docs/working/research-2026-12-15-permission-premises-retest.md:279-996` (Appendix A)

**Evidence:**
> `fakeapi.py` and `driver.py` are unchanged.

(research doc, line 46)

> Put every file below in one directory and run `./run-all.sh` from it

(re-test doc, line 281)

**Confidence:** High. The identity of the two files was checked byte for byte. The divergence of the other four is shown in `harness/diff-vs-retest-appendix-a.diff.txt`.
**Legibility-target:** for-orchestrator-synthesis

**Nature:** structural duplication (constraint S3: one code path per job).
**Cost of Deferral:** `+1 partial harness copy (~1,000 committed lines) per future permission-probe unit`. Two units produced copies on the same day. The owner question's option [2] would need a `Live-verified:` probe, which is a likely third copy.
**Failure Cost:** none material. Neither copy is run by anything.

#### Carrying Cost: Low
Two files (7,686 bytes) are verbatim copies. Four have diverged:
- Appendix A's `run-probe.sh` checks for `hooks/auto-approve-allowed-commands.sh`.
- This copy checks for `hooks/guard-trusted-writes.py`.
- This copy adds `QPP_MODE`, `QPP_CFG` and `QPP_TTY`.

Today nobody edits either copy. The cost appears only when a third unit has to pick which copy to extend, and a fix to `fakeapi.py` or `driver.py` would then need to land twice.

#### Fix Cost
- **Scope:** localized (one `runs/` dir, plus a pointer line in Appendix A)
- **Effort:** hours
- **Risk:** low. The run-all set in either doc might no longer reproduce from the merged harness. Each doc's recorded results are kept, so the evidence survives.
- **Incremental?** yes

#### Urgency Triggers
- The next unit that probes Claude Code permissions with the fake API. Candidates: the owner question's option [2] `Live-verified:` probe, or a re-run after the image's `latest` moves past 2.1.347.

#### Recommendation

**Recommendation:** Defer and monitor

This copy was what the brief asked for, and it is inert as stored run data. Revisit when the next permission-probe unit is briefed. That brief should extend `runs/edit-deny-probe-2026-12-15/harness/` in place, which already holds the superset (`QPP_MODE`, layouts, snapshots), rather than copying a third time. It should also add a one-line pointer from the re-test's Appendix A to it.

---

### TD2: The owner option's fallback relies on a re-run that nothing triggers

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:184` and `:189`
**Evidence:**
> - The image's `latest` can change any of this, and `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt` re-checks it in under a minute.

> | [2] Keep only the bare-host per-file check | ... | A later release that stops folding `..` or resolving links leaves those spellings to native deny alone, until `run-all.sh` catches it |

**Confidence:** High that no call site exists: nothing in `hooks/`, `scripts/` or the dev-cycle skill names the harness, and its `.txt` suffix keeps it from running in place. Medium on how much this changes the owner's choice.
**Legibility-target:** for-author

**Nature:** an unowned verification step (constraint S6: a script needs a call site something runs).
**Cost of Deferral:** `+0 per week (inert)` until the owner picks [2] or [3]. After that, each `latest` bump is one unchecked Claude Code release.
**Failure Cost:** `Low × Med`. If [2] is chosen and a later release stops resolving symlinks on the call path, the guard's dropped resolved tier leaves a symlinked HARD path covered only by native deny, which no longer matches it. Nothing would notice, because nobody re-runs `run-all.sh`.

#### Carrying Cost: Medium
The text will be copied into an owner-facing `you: judgment` entry. Its "If it's wrong" column describes a safety net ("until `run-all.sh` catches it") that is a manual step with no trigger, so the column understates what the owner would carry under [2]. That misleads a decision, which puts it above Low even though no code is involved.

#### Fix Cost
- **Scope:** localized (two lines of the research doc, or the Q entry when it is filed)
- **Effort:** hours, at most
- **Risk:** low
- **Incremental?** yes

#### Urgency Triggers
- The dev cycle filing the owner question from this section. That is the cheapest moment to fix the wording.

#### Recommendation

**Recommendation:** Fix opportunistically

When the dev cycle files the question, do one of two things:
- Word [2]'s "If it's wrong" column as "until someone re-runs `run-all.sh` by hand".
- Pair the option with a `docs/working/watching.md` trigger: a `claude --version` change in the image re-runs the harness.

The second keeps the safety net S6-compliant. The research doc can stay as a record, either way.

---

### TD3: Five known-wrong premises in an enforcement file and a guide are routed only to option [1]

**Severity:** Medium
**Location:**
- `docs/working/research-2026-12-15-edit-deny-untested-cases.md:188` (option [1])
- `docs/working/research-2026-12-15-edit-deny-untested-cases.md:196-202` (the corrections list)
- Targets of the corrections: `hooks/guard-trusted-writes.py:21-37`, `hooks/guard-trusted-writes.py:403-407` and `guides/bare-host-hook-wiring.md:107-110`

**Evidence:**
> **What the probes contradict or refine.** Each is a comment or guide fix for the follow-up unit; none is a file this unit may edit.

> | [1] Keep the tier; fix its comments | Correct the N13 and resolved-tier premises; no behaviour change | One enforcement-file review | ...

**Confidence:** Medium. The doc does name a "follow-up unit", but no roadmap item or brief exists for it on this branch, and the comment fixes appear only as part of option [1].
**Legibility-target:** for-orchestrator-synthesis

**Nature:** documentation debt in an enforcement file (stale premises in comments).
**Cost of Deferral:** `+0 per week (inert)`. The risk is that the fixes are lost, not that the cost grows: if the owner picks [2] or [3], or leaves the question open, the list has no home.
**Failure Cost:** none material. The comments are wrong, but the code paths are not.

#### Carrying Cost: Medium
The guard's N13 comment says the kernel follows a symlink before `..`. Its `/opt`-path comment says no deny rule names the payload's real path. Both contradict measured behaviour on 2.1.347. These comments are the premises the next guard editor and its reviewers reason from.

The corrections are needed under every option, not just [1]: under [2] or [3], the surviving code still carries these comments, or is rewritten around them. Bundling them into [1] makes a needed doc fix look like one possible answer to a judgment call.

#### Fix Cost
- **Scope:** localized (comments in one hook, one guide paragraph)
- **Effort:** hours, plus one enforcement-file review. The `Live-verified:` trailer is required for an enforcement-file change, even a comment-only one.
- **Risk:** low. Comment-only.
- **Incremental?** yes

#### Urgency Triggers
- Any next edit to `hooks/guard-trusted-writes.py`, which would build on the stale premises.
- The owner answering the question with [2] or [3].

#### Recommendation

**Recommendation:** Fix opportunistically

When the dev cycle files the owner question, also file the comment and guide corrections (`:196-202`) as their own roadmap item, independent of the answer. The answer only changes which comments survive. Option [1] then reads as "keep the tier" alone, which is one judgment per entry.

---

### TD4: `QPP_W` defaults to this unit's worktree, which stops existing at merge

**Severity:** Low
**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:9` and `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:18`
**Evidence:**
> QPP_W=${QPP_W:-/workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases}

(identical at both locations)

> [ -f "$QPP_W/hooks/guard-trusted-writes.py" ] || { echo "QPP_W has no hooks/: $QPP_W" >&2; exit 1; }

(`run-probe.sh.txt:20`)

> python3 -I mksettings.py "$QPP_W/hooks/wiring.json" . || { echo "ABORT: mksettings.py failed" >&2; exit 1; }

(`run-all.sh.txt:16`)

**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Nature:** configuration (a hard-coded, short-lived default). The pattern is inherited from Appendix A (`QPP_W=${QPP_W:-/workspace/.worktrees/wt-2026-12-15-permission-premises-retest}`, re-test doc line 649).
**Cost of Deferral:** `+0 — inert`. The default goes stale once, at merge, and stays stale.

#### Carrying Cost: Low
After the worktree is removed, a re-run that forgets to set `QPP_W` fails closed:
- `run-all.sh` aborts at `mksettings.py`.
- `run-probe.sh` called alone aborts at its `hooks/` check.

Either way the message names the path. The research doc tells re-runners to set `QPP_W=/workspace` (line 61 and interactive step 3), so the stale default costs one failed start at most. It never produces a silent wrong probe.

#### Fix Cost
- **Scope:** localized (two lines)
- **Effort:** minutes
- **Risk:** low. The stored harness would then differ from the one that produced pass 7, the run the recorded results come from. Fixing the default trades that provenance for convenience.
- **Incremental?** yes

#### Urgency Triggers
- None identified. The fail-closed check makes this self-announcing.

#### Recommendation

**Recommendation:** Carry intentionally

The default fails loudly, and the doc names the override. Keeping the harness byte-for-byte what ran is worth more for a record than a default that saves one env var. If TD1's next unit adopts this harness, it should change the default to `/workspace` there.

---

### TD5: The `.txt` storage hides the harness from lint and invites an in-place run that writes into `runs/`

**Severity:** Low
**Location:**
- `docs/working/research-2026-12-15-edit-deny-untested-cases.md:48` and `:61`
- `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:12`
- `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:30`

**Evidence:**
> (stored with a `.txt` suffix so the health check's shellcheck and bats sweeps skip them; drop the suffix to run)

> Command: `./run-all.sh` from the harness dir

> mkdir -p ../tmp || exit 1

> OUT=$H/../out/$NAME

**Confidence:** High on the mechanics. Low on anyone actually running it in place: interactive steps 1-2 (`:169-170`) show the correct copy-out.
**Legibility-target:** for-author

**Nature:** convention and tooling.
- The `.txt` suffix follows precedent (`runs/fix-drift-replay-2026-12-15/run.sh.txt`).
- Its cost: shellcheck, `hermeticity-lint` and `confine-tests.sh` never see a harness that drives the real `claude` binary.
- In-place risk: someone who strips the suffix in place and runs `./run-all.sh` "from the harness dir" writes `runs/edit-deny-probe-2026-12-15/out/` and `tmp/`. Neither is gitignored, so a later `git add runs/` would sweep up 30 sessions of settings copies, `api.jsonl` and driver logs.

**Cost of Deferral:** `+0 — inert`

#### Carrying Cost: Low
Nothing runs the harness, so missing lint costs nothing today. The in-place run is a one-time foot-gun that the doc's own interactive steps already avoid.

#### Fix Cost
- **Scope:** localized. One phrase in the doc ("copy out as in interactive steps 1-2, then run `./run-all.sh` there"). A gitignore line for `runs/*/out/` and `runs/*/tmp/` is optional.
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

#### Urgency Triggers
- TD1's trigger. If the harness becomes the canonical copy that later units run, it earns real lint, and the `.txt` convention stops fitting.

#### Recommendation

**Recommendation:** Carry intentionally

The convention is established and proportionate for run data. The doc wording at `:61` is the only cheap improvement. Fold it into the fix round if it is touching that paragraph anyway (fact-check Claims 21 and 22 already sit on the neighbouring lines).

---

### TD6: The committed results hold an unmasked session scratch path

**Severity:** Low
**Location:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt`. Line 151 is the first of 28 matching lines (`rg -c`). Total results size is 120,599 bytes, of which `run-all.txt` is 111,336.
**Evidence:**
> RAN       hook=- | Read T/home/.claude/settings.json | 1	{ 2	 "permissions": { 3	  "allow": [ 4	   "Read(/T/**)" 5	  ], 6	  "deny": [ 7	   "Read(//tmp/claude-1000/s/019119643728/s

(line 151, truncated at the 220-character cut)

**Confidence:** High. This is the same root cause as fact-check Claim 19: `summarize.py` truncates before it masks, so a temp path cut mid-string escapes the mask.
**Legibility-target:** for-author

**Nature:** data hygiene in recorded output.
**Cost of Deferral:** `+0 — inert`. The size is a one-time addition.

#### Carrying Cost: Low
The path is a session-specific scratchpad (`019119643728`), not a secret. It does make a later re-run's output differ from the committed record on those 28 lines, beyond the temp names the doc already masks. That is why passes 5-7 were compared on only the first 70 columns. The 111 KB is the evidence the doc cites, and repo growth is one-time.

#### Fix Cost
- **Scope:** localized (`summarize.py`: mask, then truncate; optionally re-mask the stored file)
- **Effort:** minutes
- **Risk:** low. Rewriting recorded output after the fact should be noted in the doc.
- **Incremental?** yes

#### Urgency Triggers
- None identified. The fact-check's Claim 19 fix covers the doc side.

#### Recommendation

**Recommendation:** Carry intentionally

The stored results are the record of pass 7 and should stay as they ran. Swap mask and truncate in `summarize.py` only if TD1's next unit adopts this harness.

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| TD2 | The owner option's fallback relies on an untriggered `run-all.sh` re-run (S6) | Medium | +0 until [2]/[3] is chosen, then +1 unchecked release per `latest` bump | Low × Med: a link-resolution regression would go unnoticed | Hours | At Q filing | Fix opportunistically |
| TD3 | Guard and guide comment corrections bundled into option [1] only | Medium | +0 (inert); the risk is that the list is lost | | Hours + review | At Q filing | Fix opportunistically |
| TD1 | Second copy of the fake-API harness (S3) | Low | +1 partial copy (~1,000 lines) per permission-probe unit | | Hours | Next probe unit | Defer and monitor |
| TD4 | `QPP_W` default points at this worktree | Low | +0 (inert, fails closed) | | Minutes | None | Carry intentionally |
| TD5 | `.txt` storage: no lint; an in-place run writes untracked `out/` and `tmp/` into `runs/` | Low | +0 (inert) | | Minutes | Next probe unit | Carry intentionally |
| TD6 | Unmasked scratch path in 28 result lines | Low | +0 (inert) | | Minutes | None | Carry intentionally |

### Recommended Order
1. TD2 and TD3 together, at the dev cycle's filing of the owner question. Neither needs a branch change: both are about how the question and its follow-up are filed. They can be fixed in the research doc if the fix round is already editing `:181-202`.
2. TD1, with TD5 and TD6 folded in, when the next permission-probe unit is briefed. Make this harness the one copy, fix the mask order, and point Appendix A at it.
3. TD4 never on its own. It goes with TD1 if that happens.

None of these blocks self-merge. Nothing in this branch is reachable code, and all six items are inert or fail closed.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-15-edit-deny-untested-cases.md, structured per the tech-debt-triage skill.
- Answered: yes. Six items triaged with carry/fix/urgency per the skill, plus a summary and an order.
- Out of scope: the factual errors already filed by the fact-check (Claims 1, 20, 21, 22, 19). They are cited only where they overlap with debt (TD5, TD6). Harness security, which belongs to the security critic.
- Escalate: TD2 and TD3 go to the dev cycle's owner-question filing step, not to the author's fix round.
- Decisions I made: rated TD2 and TD3 Medium because they shape an owner-facing `you: judgment` entry, not code. Recommended keeping the stored harness and results byte-for-byte as run (TD4, TD6) over cosmetic fixes, for provenance.
