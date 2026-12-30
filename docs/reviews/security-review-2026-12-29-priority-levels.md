Commit: 1587a2d6

# Security Review — feat/priority-levels, pass 3 (final, full branch)

**Scope:** `git diff main...1587a2d6`, with `levels_kept`, `cycle_rules`, `side_blob`, `dispatch`, `main_file`, `LEVELS_AWK` and `check_level` read whole
**Date:** 2026-12-29
**Based on:** `docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md` (k=3, at 1587a2d6); passes 1 and 2 of this review; threat model H1 and S1 from main's `docs/constraints.md`

Probes ran the branch's own scripts in throwaway repositories. A deliberately hostile author or loop is out of scope (S1). Every finding below needs only an honest slip. The points the brief lists as known, `closed/` among them, are not raised again.

## Trust Boundary Map

```
B1 (new): [the cycle's index or merge]   → [cycle_rules → levels_kept]                      → [the owner's list on main]
B2 (new): [the list on main's commit]    → [main_file + LEVELS_AWK → check_level]           → [go / no / unlisted / none / skip]
B3 (moved): [list + brief on main]       → [dispatch: skip, no, or unlisted without a go]   → [branch, worktree, loop prompt]
B4 (new): [the owner's words in session] → [the cycle types --sorted LEVEL:TITLE]           → [levels_kept lifts its level rule]
```

```
S1: list text, the cycle's side  — runtime-mutable — UNTRUSTED as a go; data only for awk, shell and terminal
S2: list text on main's commit   — runtime-mutable — trusted as the owner's intent; UNTRUSTED as to form (typed by hand)
S3: --sorted LEVEL:TITLE         — request-time    — trusted as to intent; UNTRUSTED as to accuracy
S4: the brief's Applied: line    — runtime-mutable — written by the cycle; UNTRUSTED as proof of the newest answer
S5: BRIEF argument               — request-time    — UNTRUSTED for paths; anybrief limits its form
S6: LEVELS, the awk programs     — code-constant   — trusted (all sinks)
```

The branch makes a line's place in a file the go to start a build. Everything rests on tying a line to its brief: when that tie is lost, the brief reads `unlisted`, and an old go on its `Applied:` line then counts again. Findings 1 and 2 are two ways to lose the tie.

## Pass 2's findings, re-checked

| Pass 2 | State at 1587a2d6 |
|---|---|
| 1. A hold that does not spell the path | Closed for the five forms reported: a dated name in another form is malformed. A mistyped path in the right form is finding 2 |
| 2. A held brief's path reaches a level 1 line | Closed for a brief in `briefs/`: an existing brief is refused there, and the line of an open brief cannot be deleted from a sorted level. The part about losing the path on the way to New is still open: finding 1 |
| 3. `Applied:` takes a superseded or fenced go | Superseded: closed. Fenced: open, finding 3 |
| 4. How-to text led to a malformed list | Closed |
| 5. Other take-back marks | Closed in the how-to text |
| 6. `--sorted` lands text the owner did not see | Closed for a new line: the skill has the final message quote it. A related case is finding 4 |

## Findings

#### 1. The cycle can drop a held brief's path as it sends the line to New, and the old go then starts it

**Severity:** Medium
**Location:** `scripts/build-loop.sh:3076`, `scripts/build-loop.sh:3082`
**Boundary:** B1, B3
**Move:** 11 (enumerate bypasses), 5 (invert the access control model)
**Confidence:** Medium (the mechanism is executed; it needs an open brief with a recorded go from before the list)
**Legibility-target:** for-author

The rule that a brief stays on its line does not apply when the line lands under New, and a line already under New may be deleted even while its brief is open. In the first probe the owner held a brief under `## 3, later`; its `Applied:` line read `Q-7=go`. `--start` refused it. The cycle then moved the line to New and left out the path: `--cycle-diff` printed `ok`, `--land-cycle` landed it, `--check-level` printed `unlisted` and `--start` printed `ok`. In the second probe the line stood under New with its path, the cycle deleted it, and the brief started the same way.

One slip in one landing is enough for the first form. The cycle rewrites a line's text as it sends it back ("saying what changed before its ` Brief:` part"), so losing the end of the line is a plausible slip. The skill's go check does not catch it: the brief has a go entry that reads `keep`, and `unlisted` counts against a brief only when it has no go entry.

Reach is narrow. On main today the only open brief is this build's own. A brief with no go on `Applied:` is still refused (executed). The window opens again in each repo that adopts a list while briefs with a go are open.

**Evidence:**
```
$1 != "new" && was != "" && ob[$2] != "-" && ob[$2] != $3 { no("no longer names its brief, " ob[$2] back); next }
```
```
END { for (k in ol) if (!(k in here) && ol[k] != "new") print "\"" k "\" is gone from " ol[k] ", and names no " (ob[k] == "-" ? "brief" back : "closed brief" back "\topen\t" ob[k]) }'
```

**Recommendation:** Drop `$1 != "new" &&` at line 3076, and at line 3082 use `(ol[k] != "new" || ob[k] != "-")`. In a scratch copy with both edits, both probes were refused and all 7 cases of `priority-levels.bats` passed. The words "move it to New, not sorted, instead" need changing for these cases. The header's "Outside New a brief is never changed or taken off" changes too.

#### 2. A mistyped path in the right form reads as another brief, so the owner's hold is lost silently

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1164`, `scripts/lib/dev-cycle-read.sh:1203`
**Boundary:** B2, B3
**Move:** 2 (implicit sanitization assumption), 11 (enumerate bypasses)
**Confidence:** Medium (the mechanism is executed; it has the same narrow reach as finding 1)
**Legibility-target:** for-author

The reader checks a path's form, not that the brief exists. With `- **Delta**: d. Brief: docs/working/briefs/2026-10-10-y.md` under 3, where the brief is `2026-10-01-y.md`, `--check-level` printed `unlisted` for the real brief and `--start` started it on its old go. Nothing named the bad path. The cycle gives a brief from before the list no line, so an owner who wants to hold one types this path by hand. The lib's comment names the exact harm: "a brief misread as unlisted would lose the owner's no".

**Evidence:**
```
  if (match($0, / Brief: *`?docs\/working\/briefs\/(closed\/)?[0-9a-z-]+\.md`?\.?$/)) {
```
```
  [[ "$a" == all ]] || echo "${r:-unlisted $a}"
```

**Recommendation:** Where `check_level` would print `unlisted`, print `skip` instead when some line names a brief that is in neither `docs/working/briefs/` nor its `closed/` folder on the default branch, and name that path. The cycle writes a brief and adds its path in one landing, so its own work does not trip this.

#### 3. A fenced `Applied:` example still counts as a go after a real hold

**Severity:** Low
**Location:** `scripts/build-loop.sh:2288`
**Boundary:** B3
**Move:** 2 (implicit sanitization assumption)
**Confidence:** High (executed)
**Legibility-target:** for-author

Pass 2 reported this with the superseded go; only the superseded half was fixed. A brief with `Applied: Q-7=go, Q-8=hold`, then a code fence holding `Applied: Q-7=go`, was started. The program restarts at each `Applied:` line and does not skip fences, unlike the `Status:` read. It stays Low because the owner's no is not lost by this alone: the skill's go check reads the entry's own answer, where a hold is not a `keep`.

**Evidence:**
```
awk '/^Applied:/ { w = ""; n = split($0, a, ","); for (i = 1; i <= n; i++) if (a[i] ~ / Q-[0-9]+=(go|hold|drop)[ \t\r]*$/) w = a[i] } END { exit w !~ /=go/ }'
```

**Recommendation:** Run it as `awk "$FENCE_AWK"'fence($0) { next } /^Applied:/ ...'`, with the CR stripped first (`fence` refuses a CR), and refuse when `odd` or `infence` is set at the end.

#### 4. A line under 2, 3 or Dropped can be reworded, or given another brief, before the owner moves it up by title

**Severity:** Informational
**Location:** `scripts/build-loop.sh:3075`, `scripts/build-loop.sh:3077`
**Boundary:** B1, B4
**Move:** 5 (invert the access control model)
**Confidence:** High (executed)
**Legibility-target:** for-author

The text rule and the existing-brief rule hold only under 1. `- gamma: typed by hand` under 2 became `- gamma: rewrite everything. Brief: ...y.md`, naming a brief that already existed, and landed with no refusal. A later `--sorted 1:gamma` passed, because the text now matched main's. The final message gives only a count of the lines outside 1 and New, so an owner who says "move gamma to 1" from memory may approve text they have not read. It is Informational because the go is still the owner's, on text that main holds. The header states that only level 1 text is kept.

**Evidence:**
```
$1 == "1" && was != "" && ox[$2] != $4 { no("changed its text under 1, which the owner read as a go" back); next }
```

**Recommendation:** Have the final message quote whole every line `--sorted` lands under 1, not only one new to the list. That costs no refusal.

## Untested bypass candidates

- `--prompt --steal` on a locked worktree whose brief left level 1. Not run; by reading, the level check comes before the lock is looked at.
- A brief rewritten to reach further while its line stays under 1. No code judges it; the skill's "What the go covers" does.
- `--merge` of a build whose line left level 1. Deferred (rubric C5).
- A hold that names a pre-list brief by title only (`- Delta: not now`). No path to check; the brief reads `unlisted`.
- The awk programs under gawk or another awk. Not run.

## Endorsement Claims

- **Claim:** `--start` and `--prompt` refuse a brief whose well-formed line, with its right path, stands under 3.
  **Location:** `scripts/build-loop.sh:2285-2286`
  **Evidence:** executed
  **Verified:** both modes printed "holds it under 3, not under 1"; the `--start` case had `Applied: Q-7=go`.
  **Not verified:** `--prompt --steal` on a locked worktree.
  **route: code-fact-check**
- **Claim:** `--start` refuses an `unlisted` brief that has no `Applied:` line.
  **Location:** `scripts/build-loop.sh:2288`
  **Evidence:** executed
  **Verified:** after its line lost the path, such a brief got the "holds no go" refusal.
  **Not verified:** the same through `--prompt`.
  **route: code-fact-check**
- **Claim:** When the owner puts an item under 3 on main while the cycle's branch has it under 1 with `--sorted 1:TITLE`, `--land-cycle` refuses.
  **Location:** `scripts/build-loop.sh:3092-3093`
  **Evidence:** executed
  **Verified:** the merge held both lines, and the refusal read `its merge copy: line 11 lists "Zeta" again (line 4)`.
  **Not verified:** the cycle's next step, merging main into its branch by hand and landing again.
  **route: code-fact-check**
- **Claim:** `--sorted 1:TITLE` does not excuse a changed text on a line that already stood under 1.
  **Location:** `scripts/build-loop.sh:3075`
  **Evidence:** executed
  **Verified:** a reworded `Alpha` with `--sorted 1:Alpha` was refused.
  **Not verified:** the same through `--land-cycle`, which calls the same function.
  **route: code-fact-check**
- **Claim:** A priority list that is a symbolic link on main reads as `skip`, and `--cycle-diff` refuses one in the index.
  **Location:** `scripts/lib/dev-cycle-read.sh:1192-1193`, `scripts/build-loop.sh:3086-3087`
  **Evidence:** executed
  **Verified:** "is not a regular file on the default branch", and "a side is not a regular file (mode 100644)".
  **Not verified:** `--start` on that same main.
  **route: code-fact-check**

The rules that tie a line to its brief are left out of this list because of findings 1 and 2.

## Primitive sweep

Primitive: file text or an argument reaching awk, a shell or a file write

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/build-loop.sh:2288` (`git cat-file` into awk) | S4, S5 | text on stdin, constant program; the path passed `status_fields` | cleared for injection; finding 3 for the reading |
| `scripts/build-loop.sh:3090` (awk on each side) | S1, S2 | text in a file; the program is S6 | cleared |
| `scripts/build-loop.sh:3097` (`printf` to `$t.ls`) | S3 | `%s` format; the parse of `--sorted` | cleared: a value holding a newline adds a second item, but only its caller can write one |
| `scripts/build-loop.sh:3098` (awk compare, sort) | S1, S2, S3 | tab-separated files; tabs in list text become blanks | cleared for injection; findings 1 and 4 for the rules |
| `scripts/build-loop.sh:3100-3101` (`cat-file -e`, `side_blob`) | S1, S2 | the name matched `[0-9a-z-]+\.md`, under a fixed folder | cleared: no traversal |
| `scripts/lib/dev-cycle-read.sh:1192` (`main_file`, awk) | S2 | text on stdin; the program is S6 | cleared for injection; finding 2 for the reading |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A held brief's path is dropped on the way to New, or its New line deleted, and its old go starts it | Medium | B1, B3 | `scripts/build-loop.sh:3076`, `:3082` | Medium |
| 2 | A mistyped but well-formed path loses the owner's hold silently | Medium | B2, B3 | `scripts/lib/dev-cycle-read.sh:1164`, `:1203` | Medium |
| 3 | A fenced `Applied:` example counts as a go after a hold | Low | B3 | `scripts/build-loop.sh:2288` | High |
| 4 | Text under 2, 3 or Dropped can change before the owner moves it up by title | Informational | B1, B4 | `scripts/build-loop.sh:3075`, `:3077` | High |

## Overall Assessment

For a brief that never had a go question, no probe turned a slip into a false start: losing its line leaves it refused. The two Medium findings concern briefs that already had a go when the list arrived, where `unlisted` falls back to that old go. That group is very small in this repo today, and both can be fixed in place. Finding 1 matters most, because one slip by the cycle causes it, no later check catches it, and the fix is two conditions already tried against the branch's tests. No breach of H1 was found: the new rules are in the gate's own script and lib, the list and briefs are only input, and the diff does not change `docs/constraints.md`. No new refusal stops all self-merges (S1). This is not a clean verdict: findings 1 and 2 are open, and the endorsement claims are pending execution verification by code-fact-check.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/security-review-2026-12-29-priority-levels.md (overwriting the last pass's), structured per the security-reviewer skill."
- **Answered:** whether an honest slip can yield a false go: yes, by findings 1 and 2, only for a brief with an old go. Whether pass 2's fixes hold: the table above. Whether the gates keep to H1 and S1: no breach found.
- **Out of scope:** a deliberately hostile loop, branch or commit (constraints S1); the merge half of a go taken back (rubric C5); the known points in the brief, the `closed/` folder among them.
- **Escalate:** none to the owner. To the orchestrator: rubric rows A10, A11 and C11 are marked fixed, and findings 1 to 3 are the parts of them still open.
