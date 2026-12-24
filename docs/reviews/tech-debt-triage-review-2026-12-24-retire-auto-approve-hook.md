Commit: 71f3b57f

# Tech Debt Triage: what removing the auto-approve hook leaves behind

Scope: `git diff main...HEAD` on `chore/retire-auto-approve-hook`. The removal is a net reduction in debt: 1,073 lines of hook, 759 of tests and one image layer go. No orphaned code, helper, fixture or package was found. What is left is prose and records. One item is worth fixing in this branch (D1). None of them is a behaviour defect.

## Checked and clean

- **Dead references in live code.** A case-insensitive search for `auto-approve` and `shfmt` outside records finds three places: the generic comment at `hooks/guard-trusted-writes.py:719` ("any auto-approve hook's"), which is still true; the guide's removal notice; and the new wiring test, which needs the name.
- **Orphaned helpers or fixtures.** The deleted test file loaded no shared helper and no fixture file. The hook sourced no library. `hooks/lib/` holds `usage-common.sh` and `wiring-merge.jq`, and neither was the hook's.
- **Orphaned image packages.** `jq` and `wget` have other users in the Dockerfile and scripts, and `perl` has other users in the scripts. `shfmt` had none.
- **Coverage only the deleted file gave to code that stays: none.** Its only code under test was `HOOK=.../hooks/auto-approve-allowed-commands.sh`. The two wiring behaviours that used the hook as an example (stale group replaced, foreign group kept) are still covered in `test/link-claude-home-wiring.bats`; 18 of 18 cases pass at this commit.

---

## D1. Tech Debt Triage: decision 023 amendment C vouches for text that is false

**Location:** `docs/decisions/023-wire-hooks-from-the-image.md:43-44`, `:99-101`, `:178-180`
**Nature:** documentation; the two old passages predate the branch, the sentence vouching for them is new
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-author

**Evidence:**

> already-merged `settings.json`. Bump and prune in the same pass.

(line 101, end of the "Editing `wiring.json` strands the old entry" bullet), against the new amendment:

> is history; the rest stands.

### Carrying Cost: Medium
The branch corrects the same false claim in `hooks/wiring.json` and depends on it being false, then says in 023 that everything not about the hook "stands". A reader who follows the record will hand-prune entries the merge already removes. The fact-check found the same thing (Claim 3).

### Fix Cost
- **Scope:** localized, one sentence
- **Effort:** minutes
- **Risk:** low — prose only
- **Incremental?** yes

### Urgency Triggers
- This merge: it is the change that adds "the rest stands".

### Recommendation

**Recommendation:** Fix now

Trivial, so fix in place. For example, replace "the rest stands" with: "Also out of date since FP-161: hook groups are matched by where their commands live, not by deep equality, so editing `wiring.json` no longer strands an old hook entry."

---

## D2. Tech Debt Triage: retired log row 53 still prints as a live revisit trigger

**Location:** `docs/decisions/log.md:76` (row 53), read by `scripts/dev-cycle.sh:391-396`
**Nature:** process; a retired record that an automated reader still treats as open
**Cost of Deferral:** `+1 dead verdict per full dev-cycle iteration`
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** row 97 says:

> This retires row 53 (its coverage gaps as an accepted risk) and row 64 (its allowlist of command shapes), and ends row 23's wiring of it; the rows stay as history.

The digest prints any row that mentions revisiting, with no notion of a retired row:

> `if (tolower($0) ~ /revisit/) print "R\037" label "\037" d "\037" $0`

Row 53 still contains:

> Revisit if the hook is ever relied on as a security control or the sandbox is removed.

### Carrying Cost: Medium
Every full cycle must decide this trigger again. The cycle records already hold 144 `log row 53:` verdict lines. The printed clause is about 6,000 bytes, over the digest's 4,096-byte cut, so it costs reading each time. Its condition ("the sandbox is removed") is already true, so a fresh reader could call it fired and file work on a hook that no longer exists. Rows 23 and 64 do not mention revisiting and do not print.

### Fix Cost
- **Scope:** localized, one row
- **Effort:** minutes
- **Risk:** low — the row's history stays
- **Incremental?** yes

### Urgency Triggers
- The first full dev cycle after the merge.

### Recommendation

**Recommendation:** Fix opportunistically

The brief puts earlier log rows out of scope, so this belongs to the cycle that lands the merge, not to this branch. Cheapest fix: insert "Revisit: closed 2026-12-24, the hook is removed (row 97)." before the row's first "Revisit". The reader prints from the first match, so the closure is then the first thing the cycle sees. A "retired row" rule in `scripts/dev-cycle.sh` would remove the output altogether, but one row does not justify it.

---

## D3. Tech Debt Triage: open watch and roadmap items still rest on the hook

**Location:** `docs/working/watching.md:83` (Q-098, the global allow list), `:351` (in Q-492, the Claude Code version watch); `docs/roadmap.md:115`, `:351-355`
**Nature:** process; stale instructions in live queues
**Cost of Deferral:** `+1 wasted re-run step when Q-492 next files a re-run`
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `watching.md:351`:

> when this fires, also re-run `trust-matrix.sh.txt` and `live-check.sh.txt` under `runs/auto-approve-narrowing-2026-12-22/`: the auto-approve hook now copies how Claude Code decides that a folder is trusted (54f4eb4c).

`roadmap.md:115`: "One harness under `scripts/` is still to build, after the auto-approve narrowing lands, which changes about 50 of the expected rows."

`roadmap.md:353-354`: "\"Never asks\" holds for the auto-approve hook only."

### Carrying Cost: Low
A loop acting on the Q-492 line would re-check a trust rule nobody copies any more. The branch's "For the dev cycle" section names Q-098 only.

### Fix Cost
- **Scope:** localized, two files
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- Q-492 filing a re-run. The research doc's own corpus run used 2.1.358, so the version has moved again.

### Recommendation

**Recommendation:** Fix opportunistically

The brief forbids this branch to edit those files. Add the Q-492 line and the two roadmap ideas to the research doc's "For the dev cycle" list, beside Q-098, so that the cycle clears all of them at the merge.

---

## D4. Tech Debt Triage: the permission re-probe harness needs the deleted hook and test file

**Location:** `runs/probe-rerun-2-1-354-2026-12-22/tools/rerun-retest.sh.txt:24`, `harness/p9-realhook.json.txt:23`, `expected/retest-verdicts.tsv`; steps in `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`, "Re-running next time"
**Nature:** test tooling
**Cost of Deferral:** `+0 — inert` until the next re-run
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `rerun-retest.sh.txt:24`:

> `sed 's|^HOOK=.*|HOOK="'"$W"'/corpus/recorder.sh"|' -- "$QPP_W/test/auto-approve-allowed-commands.bats" > corpus.bats || exit 1`

### Carrying Cost: Low
Given a checkout from after this merge, the script stops at that line. Pinned to 48f27327, as the steps say, it works. Of the 564 stored expected verdicts, 129 are "real hook" rows that no longer describe anything shipped. Step 5 there ("After a hook change lands, run once more on the new hooks") does not fit a removal. The deleted test file was also the source of the command corpus. It is now reachable only through git history, which the new research doc's Gotchas section does say.

### Fix Cost
- **Scope:** localized: extract the corpus to a data file and drop the `*-realhook` variants
- **Effort:** hours
- **Risk:** low — records and probe tooling only
- **Incremental?** yes

### Urgency Triggers
- Building the roadmap idea "Make a version re-probe a script, not a loop".
- Q-492 filing a re-run.

### Recommendation

**Recommendation:** Defer and monitor

Re-evaluate when that roadmap idea is picked up. The script should start from a stored corpus file, not the deleted test file, and from the 435 verdicts that do not involve the hook.

---

## D5. Tech Debt Triage: the #39344 premise in the guard, the wiring and the tests

**Location:** `hooks/wiring.json:38-42`; `hooks/guard-trusted-writes.py:16-17`, `:561`, `:757`; `test/link-claude-home-wiring.bats:281-282`; `test/hooks/guard-trusted-writes.bats:16`, `:1385`
**Nature:** documentation; pre-existing, not caused by this branch
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `hooks/wiring.json:39-40`:

> "HARD tier for the file tools rather than returning 'ask', because a hook 'ask' would",
> "silently override permissions.deny (Claude Code issue #39344). The deny rules below",

### Carrying Cost: Low
The re-tests found that a hook `ask` no longer overrides a deny rule, in headless runs. The design built on the old premise (defer, and let the deny rule block) is still safe, so only the stated reason is out of date. The guide already words it correctly ("reported that").

### Fix Cost
- **Scope:** comments in four files
- **Effort:** under an hour
- **Risk:** low — but two of the files are enforcement files, and one is being changed on `feat/guard-pass-scratch-files`
- **Incremental?** yes

### Urgency Triggers
- None imminent. A change to the guard's ask/defer behaviour would make the reason matter.

### Recommendation

**Recommendation:** Fix opportunistically

Do it in one pass after the guard branch lands, so the files agree. The research doc already hands this to the dev cycle, but names only the guard and the wiring. It should also name the two test files.

---

## D6. Tech Debt Triage: the bring-back condition in row 97 is not a trigger the digest reads

**Location:** `docs/decisions/log.md:120`
**Nature:** process
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-author

**Evidence:**

> Bring the hook back (`git revert`, then a release) if someone works outside Claude Code's `auto` mode in a project that allows `cd` and `git`, and is asked about one-liners such as `cd DIR && git log` often enough to mind.

### Carrying Cost: Low
The digest finds log triggers by the word "revisit", which this row does not use, so no cycle will check the condition. The condition is something a person notices, not something a cycle can measure.

### Fix Cost
- **Scope:** one word in one row
- **Effort:** minutes
- **Risk:** low — but it adds one more trigger to decide each cycle
- **Incremental?** yes

### Urgency Triggers
- None identified.

### Recommendation

**Recommendation:** Carry intentionally

A printed trigger would add the per-cycle cost D2 describes and could almost never be decided from the repository. Write "Revisit:" there only if the owner wants the cycle to ask.

---

## D7. Tech Debt Triage: branch `feat/wiring-allowlist-b` loses its reason

**Location:** local branch `feat/wiring-allowlist-b` (4b6da9f99)
**Nature:** abandoned work
**Cost of Deferral:** `+0 — inert`
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `watching.md`, Q-098: "Of the list's 778 rules, 8 give nearly all the gain, and only with the auto-approve hook. If Q-475 (whether to remove that hook) is answered [1], this watch closes."

### Carrying Cost: Low
The branch is kept alive only by watch Q-098. When that closes, nothing points to it.

### Fix Cost
- **Scope:** one unmerged branch
- **Effort:** minutes
- **Risk:** low — deleting an unmerged branch needs the owner's approval
- **Incremental?** no

### Urgency Triggers
- None identified.

### Recommendation

**Recommendation:** Defer and monitor

Decide it when Q-098 closes. The closing note should say whether the branch is kept or offered for deletion.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| D1 | Decision 023 amendment C vouches for false text | Medium | +0 (inert) |  | Minutes | This merge | Fix now |
| D2 | Retired log row 53 still prints as a trigger | Medium | +1 dead verdict per full cycle |  | Minutes | Next full cycle | Fix opportunistically |
| D3 | Q-492 and two roadmap ideas rest on the hook | Low | +1 wasted step at the next re-run |  | Minutes | Next re-run | Fix opportunistically |
| D4 | Re-probe harness needs the deleted files | Low | +0 (inert) |  | Hours | Next re-probe | Defer and monitor |
| D5 | #39344 premise in four files | Low | +0 (inert) |  | Under an hour | None | Fix opportunistically |
| D6 | Row 97's bring-back condition is not read | Low | +0 (inert) |  | Minutes | None | Carry intentionally |
| D7 | `feat/wiring-allowlist-b` loses its reason | Low | +0 (inert) |  | Minutes | None | Defer and monitor |

### Recommended Order

1. In this branch: D1, and extend the research doc's "For the dev cycle" list with D2, D3 and the test files of D5.
2. In the dev-cycle iteration that lands the merge: D2 and D3 together, with the Q-098 close (and D7's note).
3. After `feat/guard-pass-scratch-files` lands: D5.
4. With the re-probe script: D4.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-24-retire-auto-approve-hook.md, structured per the tech-debt-triage skill.
- **Answered:** dead references, orphaned helpers and fixtures (none), and lost coverage of code that stays (none); seven debt items triaged, one to fix in this branch.
- **Out of scope:** security, performance and API consistency; the image was not built and no live Claude Code run was made.
- **Escalate:** D2 and D3 touch files the brief forbids this branch to edit, so the dev cycle must do them at the merge.
