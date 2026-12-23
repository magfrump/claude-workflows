Commit: 486b3096

# Tech Debt Triage: feat/git-exec-state-accept-rule, third final confirming pass (iteration 4)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (13 files). This pass looks at 66fbc237 (iteration 4: R2, A16 to A19) and 486b3096 (research §8). Line numbers are from 486b3096.
**Role:** advisory contextual critic (tech-debt-triage skill). Delivery mode: self-read.
**Method:** I re-checked the previous pass's report (`docs/reviews/tech-debt-triage-review-2026-12-10-git-exec-state-accept-rule-final2.md`, at 35f2a398) item by item against 66fbc237. I read all of `scripts/lib/git-exec-state.sh` (1-257). I also read `scripts/lib/dev-cycle-read.sh:1150-1225` (the pointer comment, OPTION_AWK, and ANSWER_AWK through its header read), `:1365-1372`, `scripts/dev-cycle.sh:85-100`, research-2026-12-07 §8 (`:167-232`) and 66fbc237's diffs to the skill and the suite. I compared GES_ENTRY_AWK with ANSWER_AWK clause by clause, looking for any copy that accepts more than ANSWER_AWK does. I ran `timeout 900 bats --timing test/scripts/git-exec-state.bats`: 12/12 passed (test 6 6.2 s, test 7 3.6 s). I re-ran the Stage-1 fact-check's F1 probe, copied into my scratch dir (`td/probe-f1.sh`, output `td/probe-f1.out`). No process is still running (checked with `ps`). I wrote nothing in the worktree except this file.
**Not re-filed (considered or recorded):** research-2026-12-09's Review and Size lines (to be updated after this pass, per the brief); `install.sh`'s three-line growth; the override-log rows; A3, A4 and A11, which are acknowledged residuals with revisit triggers; commit messages, which cannot change.

**Previous dispositions checked against 66fbc237:**
- **TD5 (the fenced Status read) is fixed as the last pass recommended.** GES_ENTRY_AWK now emits an `S` record from the first unfenced `**Needs:**` line (`lib:139-142`). `ges_baseline` reads only that record (`:233`), and GES_ADDED_AWK's rewrite is gone. The R2 test is in the suite (`bats:196-202`). My clause-by-clause comparison found the `S` record the same breadth as ANSWER_AWK's `answered`: the same header predicate, the last `**Status:** ` field, trailing blanks trimmed, exact `ANSWERED`.
- **TD3 is fixed except for line wrapping.** The "narrower" pointer is reworded (`dev-cycle-read.sh:1163-1165`). The research §8 pointer now names research-2026-12-09's review record (`:232`).
- **TD4 is improved.** There is now one Status reader. The two forms of the heading predicate remain.

**One item is new, and it is the class the unit's convergence diagnosis describes: TD9 (the Stage-1 fact-check's F1, reproduced here).** `ges_baseline` throws away `check_answer`'s reading. When a two-commit move puts an objection inside the filed copy, an entry whose answer `check_answer` reads as `drop` gets `baseline written:`.

---

## Tech Debt Triage: TD9 — ges_baseline discards check_answer's reading; an objection inside the filed copy is not seen

**Location:** `scripts/lib/git-exec-state.sh:219` (the case arm), `:180-193` (`ges_filed`: the newest filing), `:150-158` (GES_ADDED_AWK subtracts the filed copy); `docs/working/research-2026-12-07-git-exec-state-c2.md:191`; `scripts/dev-cycle.sh:91`
**Nature:** coupling (two readers of "what did the owner answer" with different breadth: `check_answer` reads the entry's first answer line wherever it sits, while the accept rule reads only lines added since the newest filing, so the second accepts what the first reads as an objection)
**Cost of Deferral:** `+0 — inert` (reaching it needs an answered entry with an objection that is moved between the questions files in two commits, or re-filed with the objection in it, and then a later `seen`)
**Failure Cost:** Low × Med — the git-exec baseline is written over an owner's `[2]`, so a hooks/config change the owner objected to stops being reported as "changed". It cannot be reached in one step: the skill's archive step moves an entry in one commit, which `ges_filed` does not count as a filing (research `:191`). Deleting the baseline re-flags the change.
**Confidence:** high (reproduced end to end; the units read whole)
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:219`: `    "keep $1"|"done $1"|"drop $1"|"unrecognized $1") ;;` lets `drop` and `done` through to the added-lines rule, which never looks at the reading again (`:220-252`; the rows 17-19 arms `:221-222` do the same for a `reads drop` in skip text).
- `scripts/lib/git-exec-state.sh:153-154`: `FNR == NR { c[t]++; next }` / `c[t] > 0 { c[t]--; next }` subtracts every filed line, so an objection that is part of the filed copy is never an added line.
- `scripts/lib/git-exec-state.sh:183`: "So an entry re-filed, or moved in two commits, counts from its newest filing."
- `docs/working/research-2026-12-07-git-exec-state-c2.md:191`: "the cost is that a pre-filled answer in a re-filing adds nothing, which declines (rule 2 asks for an added line)". This is true only until any ok line is added after it.
- Probe (`td/probe-f1.sh`, the fact-check's `fc1/probe2.sh` with my scratch path). Steps: file Q-001 OPEN; set it ANSWERED and add `Q-001: [2]`; remove the entry from `questions.md` in one commit and add it to `questions-archive.md` in the next; append `Q-001: seen`. The output after each step:
  - after the drop answer: `drop Q-001` / `declined: Q-001's answer at docs/working/questions.md:7, ...`
  - after the two-commit move: `drop Q-001` / `declined: no line added to Q-001's entry after it was filed reads seen, [1] or keep, ...`
  - after the `seen`: `drop Q-001` / `baseline written: dd444ca9...`, and `.git/cw-git-exec-state` exists.
- `scripts/dev-cycle.sh:91`: "once Q-NNN is ANSWERED seen, [1] or keep on the" (the documented contract; the probe writes the baseline with `check_answer` reading `drop`).

### Carrying Cost: Medium
This is the same pattern as R1, R2 and TD5: two partial readers of the entry, and the lib's reader decides in the direction that accepts more. Debt that keeps producing defects stays at the skill's Medium floor. It is also the last place the lib accepts more than `check_answer`. The other differences I checked (fenced lines read, the bare heading counted as quoted, hyphenless IDs, continuation lines) all make the lib decline more.

### Fix Cost
- **Scope:** localized (one case arm in `ges_baseline`, plus one test beside `bats:196`)
- **Effort:** under an hour. Make `"drop $1"|"done $1"` decline (for example `ges_decline "$1's answer reads drop"`). For the rows 17-19 arms, decline when either reading in the skip text is `drop` or `done`. Then add the probe's two-commit move as a test. Keep `keep` and `unrecognized` (the in-session `seen`) passing.
- **Risk:** low. It only adds declines. Comparing against the oldest filing instead would reopen the design choice recorded at research `:191`, so the declining arm is the smaller change.
- **Incremental?** yes

### Urgency Triggers
- The first entry moved between the questions files in two commits (a split archive commit, or a conflict resolved across two commits).
- Any 7c entry filed with an options table, where `[2]` would carry a meaning (research residual, `:210`).

### Recommendation

**Recommendation:** Fix opportunistically

By the skill's criteria this is not "Fix now": Medium carrying cost, Low × Med failure cost, and no imminent trigger. But the fix is a single-file change under an hour that only adds declines, and the branch is open in exactly this code. Whether it blocks the merge (it contradicts `dev-cycle.sh:91`'s documented contract) is the code-review rubric's call. If the branch merges without it, it needs a revisit trigger in research §8's residuals.

---

## Tech Debt Triage: TD3 — the accept rule is still stated in several prose places; iteration 4 fixed the pointer and added one inaccuracy

**Location:** `skills/dev-cycle/SKILL.md:447`; `docs/working/research-2026-12-07-git-exec-state-c2.md:211`; `scripts/lib/git-exec-state.sh:183`, `:211`
**Nature:** documentation (parallel specs of one rule)
**Cost of Deferral:** `+1 stale statement per rule change` (every iteration so far has produced at least one; iteration 4's is F2)
**Failure Cost:** (blank: the inaccurate statement fails safe)
**Confidence:** high
**Legibility-target:** for-author

Evidence:
- `skills/dev-cycle/SKILL.md:447`: "any other file answer (`Q-NNN: 1`, `keep, fine`, or a `seen`, which reads `unrecognized`) would decline, so it stays open". The fact-check (F2, all three replicates) found that a file `Q-001: seen`, `Q-001: Keep` or `Q-001:keep` passes `reads_ok` (`lib:117-119`: case-insensitive, blank-trimmed), so it would not decline. The `seen` stays open only because step 7 never closes an unrecognized answer.
- `docs/working/research-2026-12-07-git-exec-state-c2.md:211`: "reads exactly `Q-NNN: [1]` or `Q-NNN: keep` (what this rule accepts)". The rule accepts more than that (any case, blanks).
- `scripts/lib/git-exec-state.sh:211` (about 190 characters) and `:183` (a sentence appended past the wrap) are still not wrapped; 22 of the file's 257 lines exceed 150 characters.
- Fixed since the last pass: `dev-cycle-read.sh:1163-1165` now reads "copies the heading rule, entry end, the / \"quoted\" refusal and the header line's Status field (ges_baseline reads only / that one)", which is accurate. Research `:232` points at the review record.

### Carrying Cost: Low
The skill line an agent acts on gives the right action (close only `[1]`/`keep`, name the rest). Only its stated reason is wrong, and wrong in the safe direction.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes (reword the reason in `SKILL.md:447` to "is not closed by step 7"; drop "exactly" at research `:211`; wrap `lib:183` and `:211`)
- **Risk:** low (SKILL.md is a skill file, so it needs a self-eval pass if the loop requires one)
- **Incremental?** yes

### Urgency Triggers
- The next rule change.

### Recommendation

**Recommendation:** Fix opportunistically

Make these changes in the dispositions commit this loop writes anyway, or together with TD9.

---

## Tech Debt Triage: TD4 — dense one-line awk; the heading predicate is still written in two forms

**Location:** `scripts/lib/git-exec-state.sh:116-167` (GES_OK_AWK, GES_ENTRY_AWK, GES_ADDED_AWK, GES_FILE_AWK)
**Nature:** cognitive load in the security-relevant path
**Cost of Deferral:** `+0 — inert` if the rule stays settled; each change pays the reading cost again
**Failure Cost:** Low × Med — an edit made on a misreading could reopen a default-allow path; the section only reports, and deleting the baseline re-flags
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:134`: `infence && (/^### Q-[0123456789]+ / || ((h = substr($0, 5)) == id && substr($0, 1, 4) == "### ")) { quoted = 1 }`
- `scripts/lib/git-exec-state.sh:136`: `!f && substr($0, 1, 4) == "### " { h = substr($0, 5); inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1); ...` (ANSWER_AWK has this once, as `heading()`, at `dev-cycle-read.sh:1188-1193`).
- Improved: the Status is now read once (`:139-142`, the `S` record). The shell ERE at the old `:225` and GES_ADDED_AWK's rewrite are gone.

### Carrying Cost: Medium
The Status reader that TD5 asked for has been merged into one, which is the main gain. The heading predicate still has two forms and the lines are still long. Each review round has found a defect in this unit (TD9 this round), which keeps it at Medium.

### Fix Cost
- **Scope:** localized (one file, about 50 lines)
- **Effort:** hours (a `heading()` function used by `:134` and `:136`, one rule per line)
- **Risk:** low (tests 6, 7 and 9 exercise every branch)
- **Incremental?** yes

### Urgency Triggers
- The next change to the accept rule.
- A second author maintaining the dev cycle (2027Q1).

### Recommendation

**Recommendation:** Fix opportunistically

Do it at the next change to the accept rule, not on this branch.

---

## Tech Debt Triage: TD2 — the entry reader's "copies" of ANSWER_AWK are adaptations

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1165`, `:1371-1372`; `scripts/lib/git-exec-state.sh:124-145`, `:219-222`
**Nature:** structural (two readers of one grammar, cross-referenced both ways)
**Cost of Deferral:** `+1 unmirrored edit per change to the entry heading, Status or conflict-row grammar`
**Failure Cost:** (blank: the remaining direction that accepts more is TD9's)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/dev-cycle-read.sh:1371-1372`: "# lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a / # reworded row refuses there; git-exec-state.bats holds rows 17 and 19)." The pointer covers the wording but not that the reading inside it is ignored (TD9).

### Carrying Cost: Low
The pointers are now accurate for what they say.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- Any change to the heading, Needs-line or conflict-row grammar.

### Recommendation

**Recommendation:** Carry intentionally

If TD9 is fixed, the pointer at `:1371` can add "and declines a drop or done reading".

---

## Tech Debt Triage: TD1 — the suite pins line numbers, awk program text and check_answer's wording

**Location:** `test/scripts/git-exec-state.bats:132`, `:147-153`, `:200-202`, the awk-text stub
**Nature:** testing (brittle assertions)
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** (blank)
**Confidence:** high
**Legibility-target:** for-author

Evidence:
- `test/scripts/git-exec-state.bats` (66fbc237): `[[ "$output" == "declined: "*"questions.md:4, "* ]] || { echo "$output"; return 1; }  # text beside the Status field` is a new line-number pin.
- `test/scripts/git-exec-state.bats` (66fbc237): `run bash "$DC" --check-answer Q-001; [[ "$output" == "skip Q-001: docs/human-author/answers-"*" reads "* ]]` pins row 17's wording, which is deliberate (`dev-cycle-read.sh:1372`).

### Carrying Cost: Low
Every pin fails loudly. The new R2 test builds its own entry shape (fenced and later Needs lines) rather than relying on `entry()`, which closes the gap the last pass noted.

### Fix Cost
- **Scope:** localized
- **Effort:** under an hour
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next change to `entry()`'s template.

### Recommendation

**Recommendation:** Carry intentionally

Same as the previous pass.

---

## Tech Debt Triage: TD6 — the filing commit is found by a history walk; the newest filing wins

**Location:** `scripts/lib/git-exec-state.sh:180-193`
**Nature:** algorithmic (heuristic over history)
**Cost of Deferral:** `+~0.8 ms per commit to the questions files` (the earlier pass's measurement)
**Failure Cost:** (blank here; its one path that accepts more is TD9, filed separately)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:182-183`: "Merges are not listed: an entry that only a merge's own conflict resolution added is not found, / # so this refuses, or counts from an older filing of the ID. ... So an entry re-filed, or moved in two commits, counts from its newest filing."

### Carrying Cost: Low
The code is unchanged and documented. TD9 is the one consequence of "newest filing" that is not fail-closed.

### Fix Cost
- **Scope:** localized
- **Effort:** hours
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The first refusal from an entry filed through a merge resolution.
- The questions history growing past about 5,000 commits.

### Recommendation

**Recommendation:** Carry intentionally

TD9's declining arm removes the need to change the anchor.

---

## Tech Debt Triage: TD7 — GES_PERL keeps its own worktree-layout test beside the scan's

**Location:** `scripts/lib/git-exec-state.sh:24-57`; `devcontainer-config/cc-exit-scan.sh` (`scan_std_worktrees`)
**Nature:** structural; untouched by 66fbc237
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** (blank)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:27`: "# The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared."

### Carrying Cost: Medium
Unchanged.

### Fix Cost
- **Scope:** cross-cutting (an enforcement file; needs `Live-verified:` and a pre-mortem)
- **Effort:** days
- **Risk:** medium
- **Incremental?** no

### Urgency Triggers
- A git release that adds a file to linked worktrees' private dirs.

### Recommendation

**Recommendation:** Carry intentionally

Same as the previous pass.

---

## Tech Debt Triage: TD8 — tag mode is threaded through cc-exit-scan.sh's globals

**Location:** `devcontainer-config/cc-exit-scan.sh` (`git_exec_snapshot` and its `_snap_*` helpers); untouched by 66fbc237
**Nature:** structural
**Cost of Deferral:** `+1 parallel tag array per new record source the scan learns`
**Failure Cost:** (blank)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `test/scripts/git-exec-state.bats` test 8: "tag mode only adds fields: untagged, its records are the launcher's" passes at 486b3096 (1.6 s).

### Carrying Cost: Low
A test comparing the two modes guards it.

### Fix Cost
- **Scope:** localized to an enforcement file
- **Effort:** days
- **Risk:** medium
- **Incremental?** yes

### Urgency Triggers
- A third caller or mode of `git_exec_snapshot`.

### Recommendation

**Recommendation:** Defer and monitor

Same as the previous pass.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| TD9 | ges_baseline lets check_answer's `drop`/`done` through (lib:219); a two-commit move hides a `[2]` in the filed copy, then `seen` writes the baseline (reproduced) | Medium | +0 (inert) | Low × Med — baseline over an objection; report-only, re-flags on delete | Under an hour | Two-commit move | Fix opportunistically |
| TD3 | SKILL.md:447's reason ("would decline") false for a file `seen`/`Keep`; research :211 "exactly"; lib :183, :211 not wrapped | Low | +1 stale statement per rule change |  | Minutes | Next rule change | Fix opportunistically |
| TD4 | Dense one-line awk; heading predicate in two forms (lib:134, :136); Status now one reader | Medium | +0 if settled | Low × Med — misread edit reopens default-allow | Hours | Next rule change | Fix opportunistically |
| TD2 | Copies of ANSWER_AWK are adaptations; row-17-19 pointer silent on the discarded reading | Low | +1 unmirrored edit per grammar change |  | Minutes | Grammar change | Carry intentionally |
| TD1 | Suite pins line numbers, awk text, row-17 wording | Low | +0 (inert) |  | Under an hour | Template change | Carry intentionally |
| TD6 | Filing commit via `git log -G`, newest filing wins (lib:180-193) | Low | +~0.8 ms per questions commit |  | Hours | Merge-filed entry | Carry intentionally |
| TD7 | GES_PERL's own worktree-layout test (lib:24-57) | Medium | +0 (inert) |  | Days | Git layout change | Carry intentionally |
| TD8 | Tag mode threaded through cc-exit-scan.sh | Low | +1 tag array per record source |  | Days | Third mode | Defer and monitor |

Resolved since the previous pass: **TD5** (the fenced/later Needs Status read), fixed by the `S` record and the R2 test.

### Recommended Order
1. TD9, if any fix round or merge-time change runs: decline on a `drop`/`done` reading (the plain arm and the rows 17-19 arms), plus the two-commit-move test. This removes the last place where the lib accepts more than `check_answer`, which is the class the convergence diagnosis names. If it is not fixed, add it to research §8's residuals with a revisit trigger.
2. TD3's wording, in the dispositions commit.
3. TD4's `heading()` and reflow at the next accept-rule change.
4. Carry TD1, TD2, TD6 and TD7; re-evaluate TD8 at the scan's next mode.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a markdown report saved to /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule/docs/reviews/tech-debt-triage-review-2026-12-14-git-exec-state-accept-rule-final3.md (first line `Commit: 486b3096`), structured per the tech-debt-triage skill."
- Answered: the previous pass's items re-checked against 66fbc237, with one new item (TD9). Every item is in the skill's single-item structure with Location, verbatim Evidence, Confidence and Legibility-target, followed by the summary table and order. TD5 is confirmed fixed, and the `S` record matches ANSWER_AWK's Status reading clause by clause. TD3's pointer is fixed. The suite passes 12/12. As the brief asked, I looked for a remaining copy whose breadth accepts more than check_answer/ANSWER_AWK: there is one, TD9 (the fact-check's F1, reproduced). It is not a grammar copy but the discarded reading in `ges_baseline`'s case arm.
- Out of scope: docs/reviews/* records; research-2026-12-09's Review and Size lines (to be updated after this pass); the override-log rows; A3, A4 and A11; commit messages; whether TD9 blocks the merge (the code-review rubric's call).
- Escalate: TD9 goes to the orchestrator, for the rubric: should `ges_baseline` decline when `check_answer` reads `drop` or `done`? This is the same question as the fact-check's F1 escalation. It is a minutes-to-an-hour fix that only adds declines, and the alternative (oldest filing) reopens research §8's design choice.
