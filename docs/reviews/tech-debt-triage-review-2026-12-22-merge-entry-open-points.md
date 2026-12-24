Commit: 57528709

# Tech-debt triage: feat/merge-entry-open-points (full branch, `git diff main...HEAD`)

**Verdict:** four items, none "Fix now", and nothing here needs to hold the merge. The main debt is one decision the brief forced: the search for unread commits is a command an agent runs by hand from the skill's prose, not a line the gate prints.

Basis: I read the changed skill paragraphs, the new test case, `rubric_lines` in `scripts/lib/rubric-check.sh`, the roadmap items and the git history. I ran no tests. Results marked "fact-check" come from the shared block. Effort figures are sizes of work, not schedules.

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | Unread-commit search lives in skill prose | Medium | +1 hand-run command per merge entry; fix cost flat | | Hours to a day | None imminent | Fix opportunistically |
| 2 | Two definitions of "commits after the review" | Low | +0 (inert) | | Falls out of 1 | None | Defer and monitor |
| 3 | What a bare [3] means is stated in three places | Low | +0 (inert) | | Under an hour | None | Fix opportunistically |
| 4 | One test case holds both the text pins and the command's behaviour test | Low | +1 masked run per rewording of a pinned phrase | | Under an hour | None | Fix opportunistically |

---

## 1. The unread-commit search is a command in prose

- **Severity:** Medium
- **Location:** `skills/dev-cycle/SKILL.md:991-996`
- **Evidence:**
  ```
  - commits no review pass read ([3]), each with its changed lines. Send the output of
    `git -C WT -c log.showSignature=false log --no-color --full-history --sparse --remerge-diff --shortstat -p --format=%h STAMP..TIP --not refs/heads/main -- ':(top)' ':(top,exclude)docs/reviews/' ':(top,exclude)docs/working/'`
    (or `refs/heads/master`) to a file in the orchestrator's directory, then read only
    `grep -aE '^([0-9a-f]+$|diff --git | [0-9]+ files? changed)' FILE`: each hash followed by a
  ```
- **Confidence:** High on the structure; Medium on the rating.
- **Legibility-target:** for-author

**Nature:** structural (logic in instructions, not in a script).
**Cost of Deferral:** `+1 hand-run command per merge entry`; the cost of fixing it later is flat.

### Carrying Cost: Medium
For each entry the agent finds STAMP, checks it is hex and an ancestor of TIP, picks the default branch, substitutes the values, writes a file, filters it and pairs hashes with `diff --git` lines. The test covers the command and filter, but not those manual steps. The command has already had one real defect (R1, the missing `--sparse`). Fact-check also reports that the test does not exercise `-a` or `--full-history`, and that git's octopus-merge warning goes to stdout, where the filter drops it.

### Fix Cost
- **Scope:** cross-cutting: a new advisory line from `rubric_lines`, its tests, and a shorter skill bullet
- **Effort:** hours to a day, plus a review, since both files are gate code
- **Risk:** medium: `rubric_lines` also feeds the digest, so a new line kind needs a reader there
- **Incremental?** yes: add the line first, then cut the prose

### Urgency Triggers
- A second defect in the command or filter
- A served repo where the hand substitution goes wrong
- None imminent

### Recommendation
**Recommendation:** Fix opportunistically

The brief ruled out script changes, so this branch was right not to do it. Do it when `scripts/lib/rubric-check.sh` is next opened (7 commits on main since 2026-11-23). An advisory line that only reports commits fits H4, as today's `rubric` lines do. A one-line roadmap item is enough to record it.

---

## 2. Two definitions of "commits after the review"

- **Severity:** Low
- **Location:** `scripts/lib/rubric-check.sh:353-355` (existing) and `skills/dev-cycle/SKILL.md:995-996` (new)
- **Evidence:**
  ```
      if last="$(gate_git rev-list -1 "$sha" "^$base" -- "$f")" && [[ -n "$last" ]] \
        && x="$(gate_git rev-list --no-commit-header --format=%s "$sha" "^$last" "^$base")" \
        && nfix="$(printf '%s\n' "$x" | LC_ALL=C awk '{ if (tolower($0) ~ /^fix[(:!]/) n++ } END { print n + 0 }')"; then
  ```
  ```
    `diff --git` line is one (under a merge, a file resolved by hand). STAMP is the `Commit:` line
    of the newest rubric a `rubric` line names, hex only and an ancestor of TIP. When the brief's
  ```
- **Confidence:** High that they differ; Low that it will mislead anyone.
- **Legibility-target:** for-author

**Nature:** duplicated concept.
**Cost of Deferral:** `+0 — inert`

### Carrying Cost: Low
The gate's `stale` line counts commits titled `fix` after the rubric file's last change. The new point counts every commit touching a path it reads after the rubric's `Commit:` stamp. One entry can therefore say "none open" under `How it was reviewed` and name unread commits under `Open points`. Both would be correct, and the new definition is the stricter one, but the skill never says why they differ.

### Fix Cost
- **Scope:** localized if done with item 1
- **Effort:** hours, as part of item 1
- **Risk:** low: changing `stale` itself would alter existing lines, so add beside it
- **Incremental?** yes

### Urgency Triggers
- The owner asks why the two lines of an entry disagree

### Recommendation
**Recommendation:** Defer and monitor

Re-evaluate when item 1 is taken up, or at the first entry whose two lines confuse the owner. It does not justify its own unit.

---

## 3. What a bare [3] means is spread over three places

- **Severity:** Low
- **Location:** `skills/dev-cycle/SKILL.md:940-941`, `:1015-1016`, `:1507-1508`
- **Evidence:**
  ```
  needed** (the answer's note goes back to the loop), and [4] for a loop's pick (below). A `refuse` verdict is filed as
  ```
  ```
  The [3] row says what a bare [3] asks for: every point marked [3], if it says nothing else; with
  no such point, that [3] needs a note. When the brief has used its last dispatch, the line says
  ```
  ```
    that row's option; a bare [3] asks for what its row says; no line keeps the pick)"; for an auto
  ```
- **Confidence:** High
- **Legibility-target:** for-author

**Nature:** scattered rule.
**Cost of Deferral:** `+0 — inert`

### Carrying Cost: Low
Line 941, where the options are defined, still describes only an answer with a note. The new rule that a bare [3] is complete sits 75 lines below, with no pointer. The three passages do not contradict each other, but someone editing [3] at its definition could miss the other two.

### Fix Cost
- **Scope:** localized: a few words at line 941, such as "(the answer's note, or with none what the [3] row says, goes back to the loop)"
- **Effort:** under an hour
- **Risk:** low: check for a pin on the old words first
- **Incremental?** yes

### Urgency Triggers
- None identified

### Recommendation
**Recommendation:** Fix opportunistically

Fold it into the next edit of step 7. It is not worth another commit after the confirming pass.

---

## 4. One test case mixes text pins with the command's behaviour test

- **Severity:** Low
- **Location:** `test/scripts/build-loop-orchestrator.bats:1760-1821`; the lines quoted are 1787 and 1800
- **Evidence:**
  ```
          "it changes no verdict and removes no option." || return 1
  ```
  ```
      # The command, as the skill writes it, over a branch whose reviewed commit is followed by a records-only commit, a
  ```
- **Confidence:** High
- **Legibility-target:** for-author

**Nature:** testing structure. This is not the declined point about pinning exact wording: the pins can stay as they are.
**Cost of Deferral:** `+1 masked run per rewording of a pinned phrase`

### Carrying Cost: Low
The 62-line case pins the prose, runs three specimen entries through `--check-answer`, then runs the git command on a scratch history. Any failed pin returns before the command runs, so a rewording hides whether the command still works. The skill file changes often (74 commits on main since 2026-11-23), though few touch this paragraph.

### Fix Cost
- **Scope:** localized: split at line 1800 into a second `@test`, redefining `K` and `q`
- **Effort:** under an hour
- **Risk:** low: no assertion changes
- **Incremental?** yes

### Urgency Triggers
- The next change to the command or filter, when a separate result is most useful

### Recommendation
**Recommendation:** Fix opportunistically

Split it when the command is next edited. If item 1 is done first, this half of the case moves to the script's tests and the item disappears.

---

### Recommended Order
Item 1 first, when `rubric-check.sh` is next opened: it brings item 2 with it and removes most of item 4. Item 3 goes with any step 7 edit. All four can follow the merge.

## Coverage notes

- **Severity:** Informational
- **Location:** `docs/roadmap.md:48`
- **Evidence (excerpt from the middle of that line):** `When it merges, file a watch with the doc's falsifier.`
- **Confidence:** High
- **Legibility-target:** for-orchestrator-synthesis

The unfiled watch in the research doc is not untracked debt: the roadmap line above already carries it. The branch also pays down two debts, the wrong F21 row and the missing pointer in the November walkthrough doc. The research doc's wrong or stale sentences are in the fact-check summary, so I did not count them again.

## Goal-Alignment Note

- **Success criterion:** a short tech-debt triage of what this diff adds or carries, structured per the tech-debt-triage skill, returned as your final message.
- **Answered:** yes. Four items, each with carrying cost, deferral rate, fix cost, triggers and one of the skill's four recommendations, plus a ranking.
- **Out of scope:** correctness of the command and of the documents' claims (fact-check covers both); the skill's size and exact-wording pins (declined earlier).
- **Escalate:** nothing.
- **Decisions I made:** left Failure Cost blank on all four, because the line is advisory and changes no verdict. Rated item 1 Medium because the skill puts debt that has already caused a defect at Medium or above.
