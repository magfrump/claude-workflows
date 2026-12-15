# Tech-debt triage: research/edit-deny-untested-cases (final pass)

Commit: f19a5334
Date: 2026-12-15
Scope: `git diff main...HEAD` (26 files, +4,152 lines; 20 under review): `docs/working/research-2026-12-15-edit-deny-untested-cases.md`, the 16-file harness under `runs/edit-deny-probe-2026-12-15/harness/` (stored as `.txt`), and three result files under `runs/edit-deny-probe-2026-12-15/results/`. The six `docs/reviews/` files are this loop's records, read for pass 1's dispositions only.
Critic: tech-debt-triage (contextual, advisory). The bar is the one for research run data: nothing here is shipped code or called on a schedule, and nothing in `hooks/`, settings or wiring changes.

How the claims below were checked:
- Pass 1's dispositions: each was re-read against the doc at f19a5334 and, where it rests on harness behaviour, against the harness text (`run-all.sh.txt:9-19`, `run-probe.sh.txt:18-33`).
- The guard column of the E3 table: `results/run-all.txt`, section `== e3-plain-guard`, read in full.
- Existing re-check machinery: `docs/working/watching.md` (Q-476) and `docs/roadmap.md:56`, `:532`; `rg` for `Q-476` and `watching` across the doc, the brief and the review records.

## Do pass 1's dispositions hold?

| Pass-1 item | Rubric row | Disposition | Holds? | Evidence at f19a5334 |
|---|---|---|---|---|
| TD1 second harness copy | C10 | Deferred: "revisit when the next permission-probe unit is briefed" | In substance, yes. But the trigger is recorded only in `docs/reviews/`, which a brief writer does not read. See TD7. | No line in the research doc names a canonical copy or a next unit |
| TD2 fallback relies on an untriggered re-run | A10 | Fixed | Yes, as wording | `:185` "nothing runs it, and it prints verdicts without comparing them"; `:190-191` "with no alarm"; `:197` the precondition. The cheaper half of pass 1's fix (a `watching.md` trigger) is not mentioned; see TD7 |
| TD3 comment fixes bundled into option [1] | C11 | Fixed | Partly. `:199` now says they stand "whatever the owner picks" and belong on the roadmap "as their own item", but the option [1] row still carries them. See TD8 |
| TD4 `QPP_W` default | C12 | Won't-Fix | Yes | `run-all.sh.txt:9` default unchanged; `:61` "set `QPP_W=/workspace` to re-run after the merge"; interactive step 3 exports it |
| TD5 in-place run writes into `runs/` | C8 | Fixed | Yes | `:61` "from a copy of the harness dir made as in steps 1-3"; step 1 makes `$W/harness` and `$W/tmp`, so `run-all.sh.txt:12` (`mkdir -p ../tmp`) and `run-probe.sh.txt:30` (`OUT=$H/../out/$NAME`) land under `$W`, not `runs/` |
| TD6 unmasked scratch path | A6 | Fixed | Yes | `:61` "except in 28 lines of `run-all.txt` … (`summarize.py` truncates before it masks; the stored harness is kept exactly as it ran)" |

No pass-1 item regressed. Two need a follow-up (TD7, TD8). The Stage-1 fact-check finding on the "(would deny)" cells has a maintainability side, which TD9 covers.

## Findings

### TD7: The re-check is not routed to the version watch that already exists (Q-476)

**Severity:** Medium (contextual, advisory)
**Location:**
- `docs/working/research-2026-12-15-edit-deny-untested-cases.md:185`, `:190-191` and `:197`
- `docs/working/watching.md:298-304` (Q-476, not on this branch's diff)

**Evidence:**
> - The image's `latest` can change any of this. `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt` can re-check it by hand in about a minute, but nothing runs it, and it prints verdicts without comparing them to `results/run-all.txt`, so it cannot fail on its own.

(research doc `:185`)

> Has the container's Claude Code moved past 2.1.347? Three probes merged on 2026-12-14 hold for that version only, and each is re-run before anything more is built on it.

> - **Read:** `docs/working/research-2026-12-15-permission-premises-retest.md` ("For the dev cycle": re-run `run-all.sh` and the corpus, …)

> - **Interim:** … When it fires, the re-runs become one agent item: the permission probes cost no quota

(`watching.md:301`, `:303`, `:304`)

**Confidence:** High that the doc never names Q-476 or `watching.md` (`rg` finds neither; the brief, `:39`, bars this unit from editing `watching.md`, so the follow-up has to be stated in the doc for the dev cycle to act on). Medium on how much it changes the owner's choice: Q-476 gives a trigger, but a person still has to diff the output.
**Legibility-target:** for-orchestrator-synthesis

**Nature:** an unrouted follow-up. The repo already has the trigger this harness lacks, and the doc does not point at it.
**Cost of Deferral:** `+1 version bump re-checked with the superseded harness only`. When the container leaves 2.1.347, Q-476 fires and its agent item re-runs the re-test's Appendix A harness, not this one. That harness covers neither NotebookEdit, symlinks, the bare layout nor the guard's real targets, which are the evidence for options [2] and [3].
**Failure Cost:** `Low × Med`. The owner picks [2] or [3], a later release stops resolving links on the call path, Q-476 fires, the agent re-runs only the old harness, and it passes. The bare-host-style gap then widens with no reader noticing.

#### Carrying Cost: Medium
The "no alarm" wording in `:190-191` is accurate, but it leaves out the cheap partial fix: one bullet that asks the dev cycle to add this harness to Q-476's Read line. The `:197` precondition jumps to the expensive fix, a failing check with expected verdicts per row. An owner reading the filed entry would weigh [2] and [3] against a gap larger than the repo actually has. This is also where C10's deferred trigger belongs: Q-476's agent item is exactly the "next permission-probe unit".

#### Fix Cost
- **Scope:** localized. One bullet in the doc's "For the dev cycle" section now, or one line in Q-476 when the dev cycle files the owner question.
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

#### Urgency Triggers
- The dev cycle filing the owner question from `:180-197`.
- Q-476 firing: the container reports a Claude Code version other than 2.1.347. After that, the omission has already cost one re-check.

#### Recommendation

**Recommendation:** Fix opportunistically

Add one bullet under "For the dev cycle": "Add `runs/edit-deny-probe-2026-12-15/harness/` to watch Q-476's Read line, so its re-run item covers these cases. That item should extend this copy in place and point the re-test's Appendix A at it (the second-copy debt, rubric C10)." This also makes C10's revisit trigger visible where a brief writer will look. Options [2] and [3] can then say "a person re-runs it when Q-476 fires" instead of "no alarm". The `:197` failing-check precondition stays as the stronger fix.

---

### TD8: Option [1] still carries the comment fixes that `:199` moves out

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:189` and `:199`
**Evidence:**
> | [1] Keep the tier; fix its comments | Correct the N13 and resolved-tier premises; no behaviour change | One enforcement-file review | …

(`:189`)

> They stand whatever the owner picks (under [2] or [3] the comments are rewritten anyway), so they belong on the roadmap as their own item, not inside option [1].

(`:199`)

**Confidence:** High
**Legibility-target:** for-author

**Nature:** documentation inconsistency in owner-facing text, left over from pass 1's TD3 fix.
**Cost of Deferral:** `+0 — inert`. It costs once, when the entry is filed.

#### Carrying Cost: Low
The two lines disagree. If the comment fixes are their own roadmap item, [1] means "change nothing" and costs the owner nothing. Its "One enforcement-file review" cost belongs to the roadmap item. A filer who copies the table as it stands re-bundles the fixes into [1], which pass 1 resolved against, and states [1]'s cost wrongly. Two labels in the row also need a gloss for an owner entry. "N13" is explained only later, at `:202`, and "N12" is explained at `:129`, far from the table.

#### Fix Cost
- **Scope:** one table row
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

#### Urgency Triggers
- The dev cycle filing the owner question.

#### Recommendation

**Recommendation:** Fix opportunistically

Change row [1] to "Keep the tier as is | no behaviour change; the comment fixes go ahead as their own item | None | …". Gloss N13 ("the comment's premise that the kernel follows a link before `..`") and N12 ("the per-hook-link check for bare hosts") in the row, or above the table when the entry is filed.

---

### TD9: The E3 table's guard column mixes outcomes it measured with outcomes it reasoned out

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:142-154` (the column "The guard")
**Evidence:**
> | `hooks/**` by its name | … | Refuses (A; B for NotebookEdit), all layouts | Defers; never sees NotebookEdit |

> | hard-dotdot | `CFG/skills/../CLAUDE.md`, `CFG/skills/s/../../hooks/dd.sh` | Refuses (A), before the hook, so the guard's own `..` deny never ran | (would deny) |

> | hard-resolved: link to the config dir | … | … | Denies first |

(`:144`, `:147`, `:149`)

> DENIED    hook=- | Write T/home/.claude/hooks/x.sh | <tool_use_error>File is in a directory that is denied by your permi

(`results/run-all.txt`, section `== e3-plain-guard`. Every DENIED-A row in the real-guard runs looks like this one: the guard was never called.)

**Confidence:** High on the mix. "Defers" on the `hooks/**`, `settings*.json` and `CLAUDE.md` rows was never observed, because those calls are DENIED-A and no hook ran. "Denies first" and HOOKDENY rows were observed. Only parentheses mark "(would deny)" as reasoned, and the unparenthesized "Defers" is reasoned too. The Stage-1 fact-check of this pass also found the "(would deny)" cells wrong: Claude Code hands the hook a folded absolute path, which the guard classifies `hard` and defers on (`hooks/guard-trusted-writes.py:569-572`).
**Legibility-target:** for-author

**Nature:** evidence hygiene in a durable record. The owner question cites this table as its whole evidence (`:182`: "Evidence: the E3 table above").
**Cost of Deferral:** `+0 — inert`. The table does not change. But every reader who uses it to decide what [2] removes pays again.
**Failure Cost:** none material. No code depends on the cells.

#### Carrying Cost: Low
A reader cannot tell which guard cells were seen and which were inferred. The wrong inferences make [2]'s scope look smaller than it is. On 2.1.347 the relative-path resolved deny is as unreachable as the `..` deny, and [2]'s text at `:190` names only the `..` one as dead. The fact-check finding fixes the cells. The debt here is the missing legend, which would stop the next edit to this table from repeating the mix.

#### Fix Cost
- **Scope:** the guard column (about seven cells) plus one legend line under the table
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

#### Urgency Triggers
- The fix round for the fact-check's "(would deny)" finding, which edits the same cells.

#### Recommendation

**Recommendation:** Fix opportunistically

While fixing the fact-check's cells, mark each guard cell as either "observed" (HOOKDENY, Denies first) or "not called; on the folded path it would …". Add one legend line: "Guard cells in italics/brackets are read from `classify_path` on the path the hook would receive, not observed".

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| TD7 | Re-check not routed to the existing version watch Q-476; the C10 trigger lives only in `docs/reviews/` | Medium | +1 version bump re-checked with the superseded harness only | Low × Med: Q-476's re-run passes on the old harness while a link-resolution regression goes unseen | Minutes | At Q filing; Q-476 firing | Fix opportunistically |
| TD8 | Option [1] row still bundles the comment fixes that `:199` moves out; N12/N13 unglossed in the table | Low | +0 (inert) | | Minutes | At Q filing | Fix opportunistically |
| TD9 | E3 guard column mixes observed and inferred outcomes, with no legend | Low | +0 (inert) | | Minutes | The "(would deny)" fix round | Fix opportunistically |
| TD1 (pass 1) | Second harness copy | Low | +1 partial copy per probe unit | | Hours | Q-476 firing (via TD7) | Defer and monitor (holds) |
| TD2-TD6 (pass 1) | As pass 1 | — | — | | — | — | Dispositions hold (TD3 partly, see TD8) |

### Recommended Order
1. TD9 together with the fact-check's "(would deny)" fix, if a fix round runs, because both edit the same cells.
2. TD7 and TD8 together, as one bullet and one table row, in the doc now or at the dev cycle's filing of the owner question. TD7 subsumes the trigger for TD1, TD5 and TD6, which wait on Q-476's re-run item.
3. Nothing else. TD4 stays carried.

None of these blocks self-merge. Nothing in the branch is reachable code, and every item is inert or concerns how the owner question is filed.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-15-edit-deny-untested-cases.md (overwrite the pass-1 file), structured per the tech-debt-triage skill.
- Answered: yes. The report checks all six of pass 1's dispositions against the doc and the harness. Five hold, and TD3 holds partly. It adds three new items (TD7-TD9) with Severity, Location, verbatim Evidence, Confidence and Legibility-target, plus a summary table and an order.
- Out of scope: the correctness of the "(would deny)" cells and the other Stage-1 wording findings. Those belong to the fact-check, and TD9 cites only their maintainability side. Harness security belongs to the security critic. The brief path at `:5` will go stale when the brief moves to `briefs/closed/`, but that is a repo-wide convention (the re-test doc has the same line), not this branch's debt.
- Escalate: TD7 to the dev cycle's owner-question filing step: add this harness to watch Q-476, which this unit may not edit.
- Decisions I made: rated TD7 Medium. It changes the residual-risk story the owner reads for [2] and [3], and it is where C10's trigger becomes visible. Kept TD8 and TD9 Low, because each is a one-row or one-legend doc fix.
