Commit: 69b09af0

# Security Review — feat/priority-levels

**Scope:** `git diff main...HEAD` at 69b09af0
**Date:** 2026-12-29
**Based on:** `docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md`; threat model H1 and S1 from main's `docs/constraints.md`

Probes ran the branch's own scripts in throwaway repositories. A deliberately hostile author or loop is out of scope (S1). Every finding below needs only an honest slip.

## Trust Boundary Map

```
B1 (new): [the cycle's index or merge]     → [cycle_rules → levels_kept]              → [the owner's list on main]
B2 (new): [the list on main's commit]      → [main_file + LEVELS_AWK → check_level]   → ["go N" read by the cycle]
B3 (new): [the list on main's commit]      → [dispatch: refuses only `skip` and `no`] → [branch, worktree and loop prompt]
B4 (new): [the owner's words in session]   → [the cycle types --sorted TITLE]         → [levels_kept lifts its rule]
B5:       [a build branch]                 → [--check, the cycle's-own-files rule]    → [main]
B6:       [list text]                      → [scrub]                                  → [terminal, the cycle's context]
```

```
S1: list text, the cycle's side   — runtime-mutable — UNTRUSTED as a go; data only for awk, shell and terminal
S2: list text on main's commit    — runtime-mutable — trusted as the owner's go only as far as B1 held; data only for awk, shell and terminal
S3: --sorted TITLE                — request-time    — typed by the cycle from the owner's message: trusted as to intent, UNTRUSTED as to accuracy (it can slip)
S4: BRIEF argument                — request-time    — UNTRUSTED for paths; anybrief limits its form
S5: LEVELS, the awk programs      — code-constant   — trusted (all sinks)
```

The new asset is the owner's go. It is a line's place in a file the cycle can write, so B1 and B4 decide whether a `go` is really the owner's, and B3 is the last check before a build starts. The diff assumes that a line's title stands for the brief it names, that a title is enough to record what the owner said, and that a brief the list does not name is covered by the older question.

## Findings

#### 1. A brief the owner put in level 3 becomes a `go` when its path is put on a level 1 line

**Severity:** Medium
**Location:** `scripts/build-loop.sh:3064-3069`
**Boundary:** B1
**Move:** 11 (enumerate bypasses), 5 (invert the access control model)
**Confidence:** High (executed end to end)
**Legibility-target:** for-author

The rule under level 1 compares briefs only when the base line already had one, and levels are compared by title, never by brief. The cycle is told to add a path to a level 1 line that has none. If it adds the wrong existing path, and that path leaves its old line in the same change, the duplicate check does not fire either.

Probe: base has `Alpha` under 1 with no brief and `Delta` under 3 with brief y. The change moves the path from `Delta` to `Alpha`, with no `--sorted`. `--cycle-diff` printed `ok`, `--land-cycle` landed it, `--check-level` went from `no 3` to `go 2`, and `--start` started the brief. This breaks the brief's criterion 2, that only the owner can put an item in level 1.

**Evidence:**
```
$1 == "1" && was != "" && ob[$2] != "-" && ob[$2] != $3 { no("names another brief under 1 than the owner" q "s go covers" back); next }
```

**Recommendation:** Index the base list by brief as well. Refuse a brief under 1 on the new side when the base has that brief on a line with another title. Add the probe as a bats case.

#### 2. `--sorted TITLE` does not say which level, so a wrong move lands as the owner's

**Severity:** Medium
**Location:** `scripts/build-loop.sh:924`, `scripts/build-loop.sh:3065-3069`; `skills/dev-cycle/SKILL.md:1614`
**Boundary:** B4
**Move:** 5 (invert the access control model)
**Confidence:** High (executed)
**Legibility-target:** for-author

`--sorted` lifts every level rule for its title, whatever the owner said. If the owner says "Zeta to 3" and the cycle writes it under 1, the check passes, and the item is then a standing go. With many items sorted in one message, which is the point of the feature, a mix-up is an ordinary slip.

The flag also frees more than its header says ("frees only the order" is about level 1). It allows the item's line to be deleted with no brief named, and it allows a new line under 1 whose text no earlier copy held, so the owner's reading of it is unchecked. Probes: `--sorted Zeta` with Zeta written under 1, `--sorted gamma` with gamma deleted, and `--sorted Nu` with a new `Nu` under 1 all printed `ok`.

**Evidence:**
```
$2 in said || $1 == "new" { next }
```
```
END { for (k in ol) if (!(k in here) && !(k in said) && ol[k] != "new" && ob[k] == "-") print ...
```
(second excerpt truncated after `print`)

**Recommendation:** Take the level with the title, for example `--sorted 1:TITLE`, and lift the rule only when the new side holds the title there. Do not let the flag excuse a deleted line; `dropped` is a level. Name a new line under 1 in the output so its text is shown to the owner.

#### 3. `--start` lets an `unlisted` brief through, and a small typo makes a held brief `unlisted`

**Severity:** Medium
**Location:** `scripts/build-loop.sh:2277-2278`; `scripts/lib/dev-cycle-read.sh:1159-1162`
**Boundary:** B3, B2
**Move:** 5 (default allow), 2 (implicit sanitization assumption)
**Confidence:** High (executed)
**Legibility-target:** for-author

`dispatch` refuses `skip` and `no`; `unlisted` passes with nothing printed. The reader reports a badly written brief only when the text ` Brief: ` is left on the line. Forms such as `brief: PATH`, `(Brief: PATH)` and `**Brief:** PATH` are therefore read as plain text. A brief the owner put under 3 or Dropped with such a form reads `unlisted`, and `--start` created its branch and printed the loop prompt in all three probes.

The same happens when the cycle removes a level 3 line whose brief is still open. `--cycle-diff` accepts that, although the skill allows it only for a done or dropped brief. The skill's prose still says no run starts on `unlisted` without an `approve-` entry, so this takes a second slip. But the research doc says of this refusal that "the script makes it certain", and here it does not.

**Evidence:**
```
  elif lv="$(check_level "$a")"; [[ "$lv" == skip\ * ]]; then x="${lv#*: }"
  elif [[ "$lv" == no\ * ]]; then lv="${lv#no }"; x="the owner's priority list ($LEVELS) holds it under ${lv%% *}, not under 1"
```
```
  if ($0 ~ / Brief: /) bad("names a brief other than as \"Brief: docs/working/briefs/YYYY-MM-DD-NAME.md\" at its end")
```

**Recommendation:** Make a line malformed when, once its brief is taken off, it still holds `docs/working/briefs/` or `brief:` in any case. In `dispatch`, refuse `unlisted` unless the brief's `Applied:` line on main holds a `Q-NNN=go`, which keeps the briefs from before the list working.

#### 4. An item with an empty title passes the sort check with no `--sorted`

**Severity:** Low
**Location:** `scripts/build-loop.sh:3084`; `scripts/lib/dev-cycle-read.sh:1163-1165`
**Boundary:** B1
**Move:** 11 (enumerate bypasses)
**Confidence:** High (executed)
**Legibility-target:** for-author

With no `--sorted`, `printf '%s\n' "${SORTED[@]}"` still writes one empty line, so the empty title counts as named by the owner. The lines `- : do a thing` and `- **.**: do a thing` have that title, and both were accepted as new items under 1. It is rated Low because it yields no false `go`: with an empty title `read` shifts the fields, so `--check-level BRIEF` answers `unlisted`. The cycle could still take the item from `--check-level all` as work to brief.

**Evidence:**
```
  printf '%s\n' "${SORTED[@]}" > "$t.ls"
```

**Recommendation:** Call an item with an empty title malformed in `LEVELS_AWK`, and write no line when `SORTED` is empty.

#### 5. A level 1 line the owner struck through or commented out still reads as `go`

**Severity:** Low
**Location:** `scripts/lib/dev-cycle-read.sh:1163-1165`
**Boundary:** B2
**Move:** 2 (implicit sanitization assumption)
**Confidence:** Medium (the reading is executed; how often an owner would write this is a guess)
**Legibility-target:** for-author

`- ~~**Delta**: d.~~ Brief: PATH` and `- <!-- **Delta**: d. --> Brief: PATH` under 1 both print `go 1`. A person editing Markdown may use either to take an item back. It is rated Low because the line does stand in level 1 and the documented way to take it back is to move it.

**Evidence:**
```
  t = $0; sub(/^- +/, "", t)
```

**Recommendation:** Call an item malformed when its text opens with `~~` or `<!--`. Every other odd form already stops the list this way.

## Untested bypass candidates

- A brief file rewritten to reach further while its line stays in level 1. No script checks this; the skill's "What the go covers" does. Not tested because there is no code to test.
- The same moves through `--prompt` instead of `--start`. Not run: both go through `dispatch`, and the level test does not depend on the mode.
- The list read by gawk or another awk. Not installed; probes ran on mawk.

## Endorsement Claims

- **Claim:** `--check-level` answers from the default branch's commit, not from an uncommitted working copy.
  **Location:** `scripts/lib/dev-cycle-read.sh:1181-1197`
  **Evidence:** executed
  **Verified:** `test/scripts/priority-levels.bats` test 1 passed (a working-tree-only list prints `none`); `main_file` reads `git cat-file blob "$MAIN_SHA:$f"`.
  **Not verified:** a repository whose `origin/HEAD` names a branch other than `main`.
  **route: code-fact-check**
- **Claim:** A CRLF list keeps its levels, and a list with an indented heading gives no go.
  **Location:** `scripts/lib/dev-cycle-read.sh:1144-1175`
  **Evidence:** executed
  **Verified:** with CRLF line ends the level 3 brief printed `no 3` and `--start` refused it; with ` ## 3, later` both modes refused, naming the line.
  **Not verified:** a list whose line ends are mixed within one file.
  **route: code-fact-check**
- **Claim:** `--cycle-diff` refuses a list with a byte-order mark, a list turned into a symlink, and a list renamed to another letter case.
  **Location:** `scripts/build-loop.sh:3070-3088`
  **Evidence:** executed
  **Verified:** each probe exited 2 with a `refuse` line.
  **Not verified:** the same three shapes through `--land-cycle`.
  **route: code-fact-check**
- **Claim:** `$(id)`, backticks and an escape byte in a list line were printed as text, with the escape byte removed.
  **Location:** `scripts/lib/dev-cycle-read.sh:1181-1197`
  **Evidence:** executed
  **Verified:** `--check-level all` on such a line, viewed through `cat -v`.
  **Not verified:** the same line quoted in a `--cycle-diff` refusal, which passes through the same `scrub_reexec` call at `scripts/build-loop.sh:854`.
  **route: code-fact-check**

The level rules in `levels_kept` and the dispatch refusal are left out of this list because of findings 1 to 4.

## Primitive sweep

Primitive: file text or an argument reaching awk, a shell or a file write

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/dev-cycle-read.sh:1185` (`main_file`, awk) | S2 | text on stdin; the program is S5 | cleared: text is awk input, not program |
| `scripts/build-loop.sh:3077` (awk on each side) | S1, S2 | text in a file; the program is S5 | cleared: same |
| `scripts/build-loop.sh:3084` (`printf` to `$t.ls`) | S3 | `%s` format, not `awk -v` | cleared for injection; finding 4 for the empty line |
| `scripts/build-loop.sh:3085` (awk compare, sort) | S1, S2, S3 | tab-separated files; tabs in text become blanks | cleared for injection; findings 1 and 2 for the rules |
| `scripts/lib/dev-cycle-read.sh:1189-1196` (`echo`) | S2, S4 | each line starts with a fixed word; `scrub` | cleared: no option or control byte reaches the output |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A level 3 brief becomes `go` on a level 1 line | Medium | B1 | `scripts/build-loop.sh:3064` | High |
| 2 | `--sorted` names no level | Medium | B4 | `scripts/build-loop.sh:924`, `:3065` | High |
| 3 | `--start` passes `unlisted`; a typo hides a held brief | Medium | B3, B2 | `scripts/build-loop.sh:2277`, `scripts/lib/dev-cycle-read.sh:1162` | High |
| 4 | An empty title passes with no `--sorted` | Low | B1 | `scripts/build-loop.sh:3084` | High |
| 5 | A struck-through or commented-out line is a `go` | Low | B2 | `scripts/lib/dev-cycle-read.sh:1163` | Medium |

## Overall Assessment

The base is sound: the list is read from main's commit, most malformed lists stop everything, and no file text reached a shell or awk program in the paths read. The faults are gaps in what the checks compare, and each can be fixed in place with a few lines and a bats case. The first one matters most, because it turns the owner's "later" into a go with every check passing. No breach of H1 was found: the new logic is in the gate's own lib and script, and the list is input to it. This is not a clean verdict: findings 1 to 3 are open, and the endorsement claims are pending execution verification by code-fact-check.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/security-review-2026-12-29-priority-levels.md, structured per the security-reviewer skill."
- **Answered:** all five named questions. False go by a slip: findings 1, 2 and 5. Odd lists failing open: findings 3, 4 and 5; CRLF, an indented heading, a byte-order mark and a tab in a title held in probes, and fences, repeated items and renamed headings in the bats file. Text reaching awk, a shell or a terminal: no finding. Default branch or working tree: the default branch. `--sorted`: finding 2.
- **Out of scope:** a deliberately hostile loop, branch or commit (constraints S1); another session committing to main by hand; the merge half of the later no, which the research doc leaves to the skill's text.
- **Escalate:** none to the owner. For api-consistency-reviewer: finding 2 changes the form of `--sorted`.
