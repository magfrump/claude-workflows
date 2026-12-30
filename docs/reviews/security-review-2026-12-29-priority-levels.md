Commit: b83da449

# Security Review — feat/priority-levels, pass 2 (the fix batch)

**Scope:** `git diff 69b09af0..b83da449`, with the functions it touches read whole
**Date:** 2026-12-29
**Based on:** `docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md` (pass 2); pass 1 of this review; threat model H1 and S1 from main's `docs/constraints.md`

Probes ran the branch's own scripts in throwaway repositories (mawk 1.3.4). A deliberately hostile author or loop is out of scope (S1). Every finding below needs only an honest slip.

## Trust Boundary Map

```
B1: [the cycle's index or merge]    → [cycle_rules → levels_kept]                       → [the owner's list on main]
B2: [the list on main's commit]     → [main_file + LEVELS_AWK → check_level]            → [go / no / unlisted / skip]
B3 (moved): [list + brief on main]  → [dispatch: skip, no, or unlisted without a =go]   → [branch, worktree and loop prompt]
B4 (moved): [the owner's words]     → [the cycle types --sorted LEVEL:TITLE]            → [levels_kept lifts its level rule]
```

```
S1: list text, the cycle's side   — runtime-mutable — UNTRUSTED as a go; data only for awk, shell and terminal
S2: list text on main's commit    — runtime-mutable — trusted as the owner's intent, UNTRUSTED as to form (typed by hand)
S3: --sorted LEVEL:TITLE          — request-time    — trusted as to intent, UNTRUSTED as to accuracy (it can slip)
S4: the brief's Applied: line     — runtime-mutable — written by the cycle; UNTRUSTED as proof of the newest answer
S5: BRIEF argument                — request-time    — UNTRUSTED for paths; anybrief limits its form
S6: LEVELS, the awk programs      — code-constant   — trusted (all sinks)
```

The range moves B3: `unlisted` now refuses unless the brief's `Applied:` line holds a go. That makes S4 a new input to the start decision. It also narrows B4 to one level per title. The assumptions left are that a line which names a brief is recognised as naming it, and that a path added to a level 1 line belongs to that item.

## Pass 1's findings, re-checked

| Pass 1 | State at b83da449 |
|---|---|
| 1. A level 3 brief's path moved onto a level 1 line | Closed for one landing (refused in the bats case). Open across two landings, and for a brief on no line: finding 2 |
| 2. `--sorted` names no level | Closed. `--sorted 3:Zeta` does not excuse Zeta under 1, and a deletion is never excused |
| 3. `--start` passes `unlisted` | Closed for a brief with no go on `Applied:`. Open for one that has an old go: finding 1 |
| 4. Empty title | Closed: malformed |
| 5. Struck or commented-out line | Closed for `~~` and `<!--`; other marks: finding 5 |

## Findings

#### 1. A brief with an old go still starts when the owner's hold on the list does not spell its path

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1165`, `scripts/build-loop.sh:2285`
**Boundary:** B2, B3
**Move:** 11 (enumerate bypasses), 5 (default allow)
**Confidence:** High (executed)
**Legibility-target:** for-author

The reader calls a line malformed only when what is left of it holds `brief:` or `docs/working/briefs/`. Other ways to name a brief read as plain text, so the brief is `unlisted`, and an old `Q-NNN=go` then starts it. These lines under `## 3, later` all gave `unlisted`, and `--start` printed `ok`:

- `- **Delta**: d. See 2026-10-01-y`
- `- **Delta**: d. Brief 2026-10-01-y.md`
- `- **Delta**: d. briefs/2026-10-01-y.md`
- `- **Delta**: d. **Brief**: 2026-10-01-y`
- `- 2026-10-01-y: not now`

No second slip is needed. A brief from before the list gets no line from the cycle, so an owner who wants to hold it types the line by hand. The skill's go check does not catch it either: the brief has a go entry, that entry reads `keep`, and `unlisted` counts against a brief only when it has no go entry. The skill promises that "a no in either place is a no". This is also the first point the fact-check escalated, and the lib's comment ("in any other form or place") is false for these forms.

**Evidence:**
```
  if (tolower($0) ~ /(^|[^a-z])brief:|docs\/working\/briefs\//) bad("names a brief other than as \"Brief: docs/working/briefs/YYYY-MM-DD-NAME.md\" at its end")
```

**Recommendation:** Also call a line malformed when it still holds a brief's file name: `20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]-[a-z0-9]`, written out because this mawk has no `{n}`. No line of the first list in the research doc matches a dated name of that shape. A line that names the item by title only (`- Delta: not now`) cannot be caught this way. For that case, have the list's how-to text say that a brief already approved by question is held by answering its question, or by a line with its path.

#### 2. A held brief's path can still reach a level 1 line, in two landings or when no line names it

**Severity:** Medium
**Location:** `scripts/build-loop.sh:3072`, `scripts/build-loop.sh:3077`
**Boundary:** B1
**Move:** 11 (enumerate bypasses), 4 (check and use at different times)
**Confidence:** Medium (the mechanism is executed; the two-landing form needs two mistakes by the cycle)
**Legibility-target:** for-author

The new rule compares a brief only with the lines the base has now. Two routes pass it, both with `ok` from `--cycle-diff` and no `--sorted`:

- **Two landings.** The first takes out the level 3 line of a brief that is still open, or sends it to New without its path. The skill allows a removal only for a done or dropped brief, but the script does not check. The second adds that path to a level 1 line that has none. `--land-cycle` landed the second half, `--check-level` printed `go BRIEF 2`, and `--start` started the brief.
- **One landing, a brief on no line.** A brief from before the list whose `Applied:` reads `Q-7=hold` was refused by `--start`. After its path was added to `Alpha`, it read `go` and started. `dispatch` reads `Applied:` only for `unlisted`, so the hold no longer counts in code.

In both, the owner approved Alpha and got another brief. This is the second point the fact-check escalated.

**Evidence:**
```
$1 == "1" && ($3 in on) && on[$3] != $2 { no("takes the brief of \"" on[$3] "\", which the owner did not put under 1 with it" back); next }
```
```
END { for (k in ol) if (!(k in here) && ol[k] != "new" && ob[k] == "-") print "\"" k "\" is gone from " ol[k] ", and names no brief" back }
```

**Recommendation:** One rule closes both: a path newly added to a line that already stood under 1 must name a brief file the base does not have. The cycle writes such a brief and adds its path in the same step. A brief that already exists goes under New with its own line, for the owner to sort.

#### 3. The new `Applied:` read takes a go from any matching line, fenced or superseded

**Severity:** Low
**Location:** `scripts/build-loop.sh:2285`
**Boundary:** B3
**Move:** 2 (implicit sanitization assumption)
**Confidence:** High (executed)
**Legibility-target:** for-author

The awk program sets `ok` on any line that starts with `Applied:`, and nothing unsets it. Three briefs that hold a hold were started: `Applied: Q-7=go, Q-8=hold`; an example `Applied: Q-7=go` in a code fence above a real `Applied: Q-8=hold`; and two plain `Applied:` lines, the second a hold. Briefs in this repo do discuss this syntax, although none has two such lines at column 0 today.

It is Low because the violation needs a second failure. The skill lets the line carry only one of `go`, `hold` and `drop`, and its go check reads the answer itself, where a hold is not a `keep`. The failure side is safe: an unreadable brief, a missing line and an odd separator (`;` or `.`) all refuse.

**Evidence:**
```
  elif [[ "$lv" == unlisted\ * ]] && ! git cat-file blob "$MAIN_SHA:$a" | awk '/^Applied:.* Q-[0-9]+=go(,|[ \t\r]*$)/ { ok = 1 } END { exit !ok }'; then x="the owner's priority list ($LEVELS) does not hold it, and its Applied: line holds no go"
```

**Recommendation:** Skip fenced lines with `FENCE_AWK`, as the `Status:` read does, and refuse when any unfenced `Applied:` line also holds `=hold` or `=drop`.

#### 4. The how-to text tells the owner to write a form that stops the whole list, and the cycle cannot repair it

**Severity:** Low
**Location:** `docs/working/research-2026-12-29-priority-levels.md:119`, `scripts/lib/dev-cycle-read.sh:1165`, `scripts/build-loop.sh:3088`
**Boundary:** B2, B1
**Move:** 3 (error path)
**Confidence:** High (executed)
**Legibility-target:** for-author

The text the cycle will copy into the list says of Dropped: "Add the reason at the end of the line if you like." On a line that has a brief, a reason after the path makes the list malformed, so no brief starts. An item titled `Fix brief: shorter` now does the same, because the fix made `brief:` malformed anywhere on a line. While main's copy is malformed, `--cycle-diff` refuses every change to the list, a repair included, with `its base copy: ...`.

No landing is blocked for good. An iteration that leaves the list alone still landed in the probe, the refusal names the line, and one commit by the owner clears it. It fails closed, so no go is false.

**Evidence:**
```
- **Dropped** is a no. Add the reason at the end of the line if you like.
```
```
      bad$'\t'*) echo "refuse $LEVELS: its $s copy: ${w#*$'\t'}"; return 1 ;;
```

**Recommendation:** Change the how-to text to "add the reason before `Brief:`", and say there that only the owner's commit repairs a malformed list.

#### 5. Other marks a person may use to take an item back under level 1 still read `go`

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1169`
**Boundary:** B2
**Move:** 11 (enumerate bypasses)
**Confidence:** Medium (the reading is executed; how often an owner would write this is a guess)
**Legibility-target:** for-author

`- [ ] **Beta**`, `- NOT YET **Beta**` and `- <del>Beta</del>` under 1 all print `go`. The list's own text says that a go is taken back by moving the line, and these lines do stand in level 1, so this is not a fault in the gate. Matching more marks would never be complete.

**Evidence:**
```
  if (k == "" || t ~ /^(~~|<!--)/) bad("has no title, or is struck or commented out: move it to another heading instead")
```

**Recommendation:** No code change. The how-to text can add "a note on the line does not hold it".

#### 6. `--sorted 1:TITLE` lands a new line whose text the owner never saw

**Severity:** Informational
**Location:** `scripts/build-loop.sh:3073-3074`
**Boundary:** B4
**Move:** 5 (invert the access control model)
**Confidence:** High (executed)
**Legibility-target:** for-author

When the title is not on the base, the text rule has nothing to compare. A new `- **Nu**: rewrite everything. Size: large.` under 1 passed with `--sorted 1:Nu` and no output but `ok`. The owner did name the item and its level, so the go is theirs. Only the description and size are the cycle's. This is what is left of pass 1's finding 2.

**Evidence:**
```
($1, $2) in said || $1 == "new" { next }
was == "" { no("is new under " $1 own); next }
```

**Recommendation:** Have the final message quote in full any line that `--sorted` lands under 1 with no earlier copy. A refusal is not worth its friction.

## Untested bypass candidates

- A brief file rewritten to reach further while its line stays in level 1. There is no code to test; the skill's "What the go covers" handles it.
- `--merge` of a build whose line left level 1. Left to the skill's go check by design (rubric C5).
- The new patterns under gawk or another awk. Not installed.
- A `--sorted` value that holds a newline. Not run; by reading, each further line needs its own `LEVEL:` to match anything.

## Endorsement Claims

- **Claim:** `--start` refuses an `unlisted` brief whose `Applied:` line is absent or holds only `hold` or `redispatch` items, and `--prompt` refuses one that holds only `redispatch`.
  **Location:** `scripts/build-loop.sh:2285`
  **Evidence:** executed
  **Verified:** each form exited with the "holds no go" refusal in a throwaway repository.
  **Not verified:** `--prompt` on a brief with no `Applied:` line at all.
  **route: code-fact-check**
- **Claim:** `--prompt` refuses a brief the list holds under 3 even when its `Applied:` line holds a go.
  **Location:** `scripts/build-loop.sh:2283`
  **Evidence:** executed
  **Verified:** `Applied: Q-7=go` with a well-formed line under 3 printed "holds it under 3, not under 1".
  **Not verified:** the same with `--steal` on a locked worktree.
  **route: code-fact-check**
- **Claim:** The first list in the research doc is well formed under the widened reader.
  **Location:** `docs/working/research-2026-12-29-priority-levels.md:111-243`
  **Evidence:** executed
  **Verified:** `--cycle-diff` printed `ok` on it as a new file, and `--check-level all` printed `ok all 109`.
  **Not verified:** the list after the cycle updates it from the roadmap.
  **route: code-fact-check**
- **Claim:** `--sorted` with an empty value, no level, level `4` or `new`, an empty title, or a blank after the colon is a usage error.
  **Location:** `scripts/build-loop.sh:929`
  **Evidence:** executed
  **Verified:** the first five by `test/scripts/priority-levels.bats` test 5 (all 7 tests pass); the blank by a probe.
  **Not verified:** the same values through `--land-cycle`, which shares the parse loop.
  **route: code-fact-check**

The reader's brief patterns and the brief-moving rule are left out of this list because of findings 1 and 2.

## Primitive sweep

Primitive: file text or an argument reaching awk, a shell or a file write

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/build-loop.sh:2285` (`git cat-file` into awk) | S4, S5 | text on stdin, constant program; the path passed `status_fields` first | cleared for injection; finding 3 for the reading |
| `scripts/build-loop.sh:3085` (awk on each side) | S1, S2 | text in a file; the program is S6 | cleared |
| `scripts/build-loop.sh:3092` (`printf` to `$t.ls`) | S3 | `%s` format, not `awk -v`; the parse at line 929 | cleared; with no `--sorted` its one blank line matches no level |
| `scripts/build-loop.sh:3093` (awk compare, sort) | S1, S2, S3 | tab-separated files; tabs in text become blanks | cleared for injection; findings 2 and 6 for the rules |
| `scripts/lib/dev-cycle-read.sh:1190` (`main_file`, awk) | S2 | text on stdin; the program is S6 | cleared for injection; finding 1 for the reading |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A brief with an old go starts despite a hold that does not spell its path | Medium | B2, B3 | `scripts/lib/dev-cycle-read.sh:1165`, `scripts/build-loop.sh:2285` | High |
| 2 | A held brief's path reaches level 1 in two landings, or when unlisted | Medium | B1 | `scripts/build-loop.sh:3072`, `:3077` | Medium |
| 3 | The `Applied:` read takes a fenced or superseded go | Low | B3 | `scripts/build-loop.sh:2285` | High |
| 4 | The how-to text leads to a malformed list the cycle cannot repair | Low | B2, B1 | `docs/working/research-2026-12-29-priority-levels.md:119` | High |
| 5 | Other take-back marks under 1 read `go` | Informational | B2 | `scripts/lib/dev-cycle-read.sh:1169` | Medium |
| 6 | `--sorted` lands a new line with text the owner never saw | Informational | B4 | `scripts/build-loop.sh:3073` | High |

## Overall Assessment

The fix batch closes pass 1's findings in the forms they were reported, and the new start check fails closed when it cannot read its input. What is left is narrower. Two routes still turn an owner's no into a start: a hold typed in a form the reader does not recognise, for a brief that has an old go (finding 1), and a held brief's path put on an approved line (finding 2). Finding 1 matters most, because the owner alone can cause it and no later check catches it. Both can be fixed in place with one pattern and one rule, each with a bats case. No breach of H1 was found: the changed logic is in the gate's own script and lib, and the list and brief are input to it. No new refusal blocks a landing for good. This is not a clean verdict: findings 1 and 2 are open, and the endorsement claims are pending execution verification by code-fact-check.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/security-review-2026-12-29-priority-levels.md (overwriting pass 1's), structured per the security-reviewer skill."
- **Answered:** a false go or a lost no by a slip: findings 1 and 2. The awk read of `Applied:`: finding 3. `LEVEL:TITLE`: the level gap is closed; finding 6 is what remains. Refusals that block a landing for good: none; finding 4 is the nearest. The fact-check's two escalated points: both confirmed by running them, as findings 1 and 2.
- **Out of scope:** a deliberately hostile loop, branch or commit (constraints S1); the merge half of the later no (rubric C5); the counting of `taken back: STEM`.
- **Escalate:** none to the owner. For the fact-check's claims 1 and 11: finding 1's fix would still leave title-only lines unrecognised, so the lib's comment and rubric row R1 need their wording narrowed either way.
