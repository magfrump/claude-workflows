Commit: a6df247a

# Security Review — fix/refused-range-line-conflict

**Scope:** `git diff main...HEAD` at a6df247a, plus the whole of `ANSWERS_FILE_AWK`, `OPTION_AWK`, `ANSWER_AWK`, `line_commit`, `answers_index`, `ans_names`, `entry_at`, `check_answer`, `approval()` and `ges_baseline`
**Date:** 2026-12-22
**Based on:** the code fact-check (k=1) summarised in shared2.md. Its open items are not re-filed.

No HALT pattern matched.

## Trust Boundary Map

```
B1: [owner's answers-* line on main]           → [ANSWERS_FILE_AWK: RESULT + HINT]      → [ANS_ROWS]
B2: [ANS_ROWS row vs recorded answer]          → [check_answer rows 17-20, 26 (changed)] → [keep / skip word]
B3: [git history: blame, questions file at K]  → [line_commit, entry_at (new use)]       → [does the line reach the entry?]
B4: [keep / skip word]                         → [approval(), ges_baseline, rubric gate] → [merge to main, baseline write]
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: answers-file text on main | runtime-mutable | UNTRUSTED for shell and awk code. It is authoritative for refusing. It answers an open entry only when whole and plain. |
| S2: recorded answer in the questions files on main | runtime-mutable | Authoritative for approval, unless S1 contradicts it. |
| S3: questions file at commit K, and git blame | history | Trusted for content. A read failure must not count as "absent" at a refusal sink. |
| S4: the reader's own patterns | code-constant | trusted |

The diff moves one decision from "prose, ignored" to "conflict, refuse". That decision now depends on S3. An undatable line fails closed. A questions file that cannot be read at K fails open (Finding 1).

## Findings

#### 1. Row 26 treats an unreadable questions file at K as "the entry was not there", so the retraction is dropped and the entry reads `keep`

**Severity:** Medium (the floor rule applies: a concrete fail-open mechanism; its rarity is in Confidence)
**Location:** `scripts/lib/dev-cycle-read.sh:1646`, with `:1553-1561`
**Boundary:** B3 → B2 → B4
**Move:** 3 (error path)
**Confidence:** High that it happens (executed). Low that it occurs often.
**Legibility-target:** for-author

**Evidence:**
```
          if [[ -z "$k" ]] || entry_at "$k" "$a"; then
```
```
    r="$(git cat-file blob "$1:$f" 2>/dev/null | env LC_ALL=C awk -v id="$2" "$FENCE_AWK$ANSWER_AWK")" || continue
    case "$r" in open$'\n'*|keep$'\n'*|drop$'\n'*|done$'\n'*|unrecognized$'\n'*) return 0 ;; esac
```

`entry_at` returns 1 for four different things: the entry is absent, the read failed, the file is refused for a fence, or the heading is duplicated. In the last case the entry is there twice.

I ran two cases, each with `Q-1` recorded `[1]`:
- **Unclosed fence:** the owner's `Q-1..2: [2]` plus a note lands in a commit where `questions.md` has an unclosed fence.
- **Duplicate heading:** `Q-1..2: [2], hold both` lands in a commit where `Q-1`'s heading appears twice.

While the questions file is broken, the reader skips loudly. Once someone repairs only the questions file, the output is `keep Q-1`. The conflict disappears for good, because K stays the broken commit. `approval()` accepts exactly that word.

The code comment and the research doc's "Seen, not changed" both disclose this. But the disclosure describes a shared helper. For the plain-range use on an open entry (row 24), "holds no entry" ends in a loud skip. Row 26 is the first use on a refused line, and there the same answer ends in silence. The line above it already takes the opposite view for a missing date: "a line with no date is not known to miss the entry, so it refuses (H2)".

A plain `Q-1..2: [2]` against an answered entry has the same hole at line 1637. That was there before this diff.

**Recommendation:** Give `entry_at` a third result, "could not tell", for a failed read of a file that exists at K and for `odd`, `unbalanced`, `quoted` and `dup`. Row 26 should then refuse unless the entry is known to be absent. Add the unclosed-fence case to t23. Line 1637 can take the same change here, or go to the roadmap. If it is not fixed now, the owner should see it as an accepted H2 residual, not only a code comment.

#### 2. A mistyped range still takes back an answer in silence when the entry is answered (already on main)

**Severity:** Medium (floor rule)
**Location:** `scripts/lib/dev-cycle-read.sh:1611-1615`; contract text at `:1406-1407`
**Boundary:** B1 → B2 → B4
**Move:** 11 (bypass enumeration)
**Confidence:** High (executed). It is unchanged by this diff, and new range shapes are out of the brief's scope.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
      [[ "$hit" != open || -n "$near" || ( "$d" < "$opened" && "$c" < "$opened" ) ]] || near="$p:$l"
      continue
```

With `Q-1` recorded `[1]`, each of these lines printed `keep Q-1`: `Q-1...2: [2]`, `Q-1–2: [2]` (en dash), `Q-1-2: [2]` and `Q-1..2 : [2]`. The reader already recognises all four as "looks like a range". It reports them only for open entries (row 25). The owner's slip is one character away from the case this branch fixes, and the result is the same: an approved merge can land after a typed retraction.

Row 26's "Known limits" do not mention it, nor does the research doc's "Seen, not changed".

**Recommendation:** Do not block this branch on it. Add one sentence to row 26's known limits and file a roadmap item. A cheap later rule is to skip an answered entry when a near line's two numbers parse, span the entry, and lead with another option.

#### 3. A leading option equal to the recorded one hides an exception, and a move to `[4]` is not a conflict

**Severity:** Informational (stated design: brief criterion 3 and row 26's known limits; the same rule holds for single lines)
**Location:** `scripts/lib/dev-cycle-read.sh:1641`
**Boundary:** B2
**Move:** 5 (enumerate what the check does not cover)
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
        if [[ "$hit" =~ ^(keep|drop|done)$ && "$t" =~ ^(keep|drop|done)$ && "$t" != "$hit" ]]; then
```

With `Q-1` recorded `[1]`, these all print `keep Q-1`:
- `Q-1..2: [1], except Q-1: [2]`
- `Q-1..2: [4]`
- `Q-1..2: (2) hold`
- `Q-1..2: option 2, hold`
- `Q-1..2:` followed by a no-break space and `[2]`
- the same refused line with a leading space

The first two are the ones an owner would plausibly write. For an open entry, the `except` form refuses because "an exception would be written there". For an answered entry the same exception is silent.

**Recommendation:** No change needed here. If the owner wants this closed, `[4]` is the better candidate: it is an unambiguous option other than the recorded one. That change belongs in the option rule, for single lines too.

#### 4. An entry that reaches main after the retraction line stays `keep`, with no notice

**Severity:** Informational (deliberate: "about another question", as in row 24)
**Location:** `scripts/lib/dev-cycle-read.sh:1646-1650`
**Boundary:** B3
**Move:** 4 (check and use at different times)
**Confidence:** High on behaviour (executed). Low that an owner meets it.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
        res=unrecognized; t=""; rw=" (a range line that $why)"
```

I put `Q-1..5: [2]` plus a note on main, then landed `Q-4` already ANSWERED `[1]` and `Q-5` open. `Q-5` printed a loud skip and `Q-4` printed `keep Q-4`. This needs an entry filed and answered in an unlanded worktree while the owner writes a range over it on main. Guarding against ID collisions is a fair reason for the choice.

**Recommendation:** None required.

## Wrongly blocking everything

I found no new way for one line to block every entry.

- **Widest case run:** `Q-1..999999: [2] x` turned the three answered `[1]` entries I queried into skips. Each skip named the file, the line and the reason.
- **Bounds:** a skip needs a recorded option that differs, an entry on main at K, and a file inside the entry's date window. Editing or removing the line clears it.
- **Failing blame:** this refuses only entries whose recorded option differs from the line's.
- **Prose starting with an option word:** `2 of these need a look` and `Done reading these, thanks` did not trigger false skips.
- **S1:** nothing here stops all self-merges. The rubric gate asks only about the question IDs its rows cite.

## Untested bypass candidates

- A transient `git cat-file` failure at K, with the file present. By reading, it takes Finding 1's `|| continue` path. I did not simulate it.
- A range line whose K predates a move of the questions file to its current path. `entry_at` looks only at today's two paths. Not run.
- A shallow clone, where blame may stop at the boundary commit. Not run. The merge gate refuses shallow clones by its own rule (decision-log row 79), but `--check-answer` alone was not checked.

## Endorsement Claims

The row 26 guard has untested bypass candidates, so it is not endorsed as a whole. These are narrower properties.

- **Claim:** A refused range line inside a merged side branch, with another option, prints a skip for an answered entry that was on main.
  **Location:** `scripts/lib/dev-cycle-read.sh:1641-1649`
  **Evidence:** executed
  **Verified:** a `--no-ff` merge that brought in `Q-1..2: [2]` plus a note gave the row 26 skip for `Q-1`.
  **Not verified:** an octopus merge, or a merge that resolved a conflict on that line.
  **route: code-fact-check**
- **Claim:** The new branch prints a `skip` or falls through to the previous prose handling. It adds no path that prints an option.
  **Location:** `scripts/lib/dev-cycle-read.sh:1640-1652`
  **Evidence:** read-static
  **Verified:** I read the whole of `check_answer`. The fall-through sets `res=unrecognized` and clears `t`, so row 18 does not see a range's HINT.
  **Not verified:** the board callers' handling of the new text (`board-collect.sh`, `board-answer.sh`).
  **route: code-fact-check**
- **Claim:** `approval()` and `ges_baseline` each send a `skip ID: ...` line to a refusal.
  **Location:** `scripts/build-loop.sh` (`approval()`), `scripts/lib/git-exec-state.sh` (`ges_baseline`)
  **Evidence:** read-static
  **Verified:** both `case` statements have a `"skip $1: "*` arm that refuses.
  **Not verified:** I did not run the suites. t24 and the git-exec-state corpus cover these arms.

## Primitive sweep

Primitive: git and awk subprocesses fed by row data

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `dev-cycle-read.sh:1645` `line_commit "$p" "$l"` (new) | S1 path; line number from awk's NR | separate argv elements, `--` before the path, path form checked in `main_file` | cleared |
| `dev-cycle-read.sh:1646` `entry_at "$k" "$a"` (new) | S3 | K matches a 40- or 64-digit hex pattern; ID matches `^Q-[0-9]+$` | no injection; Finding 1 for its error result |
| `dev-cycle-read.sh:1637` `entry_at "$k" "$a"` (unchanged) | S3 | same | the same error result, noted in Finding 1 |
| `dev-cycle-read.sh:1370` `line_commit` (unchanged) | S1 | same as 1645 | cleared; a failure becomes `undated` |

There is no `eval`, `sh -c` or interpolated awk source in the diff.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Unreadable questions file at K reads as "no entry", so row 26 is silent | Medium | B3 | `scripts/lib/dev-cycle-read.sh:1646`, `:1553` | High (mechanism), Low (frequency) |
| 2 | Mistyped range is silent for an answered entry (already on main) | Medium | B1, B2 | `scripts/lib/dev-cycle-read.sh:1611` | High |
| 3 | Same leading option with an exception, or `[4]`, stands | Informational | B2 | `scripts/lib/dev-cycle-read.sh:1641` | High |
| 4 | Entry landed after the line stays `keep` | Informational | B3 | `scripts/lib/dev-cycle-read.sh:1646` | High (behaviour), Low (frequency) |

## Overall Assessment

The change moves the gate in the right direction: the reported slip now refuses, and it names both options. Both Medium findings can be fixed in place, and neither points to an architectural problem. The most important one is Finding 1. The new code refuses when it cannot date the line, but stays silent when it cannot read the questions file at that date. That is an H2 gap inside the lines this diff adds. Finding 2 was there before and belongs on the roadmap, with a sentence in the known limits now. Apart from these findings, there are no others within the code paths read; endorsement claims are pending execution verification.

The probes ran in throwaway repositories under the `sec` scratch directory. The script is `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict/sec/probe.sh`. No probe process is still running, and the checkout is unmodified.

## Goal-Alignment Note

- **Success criterion:** a critique structured per the security-reviewer skill, returned whole in your final message, with a line `Commit: a6df247a` at the top.
- **Answered:** yes. Owner lines that take back an answer and still read `keep` are in Findings 1 to 4. New ways to block everything were checked and none was found.
- **Out of scope:** hostile authors (S1), new range shapes and an entry's own prose line (the brief), the fact-check items already being fixed, performance, and running the full test suites.
- **Escalate:** whether Finding 1 is fixed on this branch or recorded as an accepted H2 residual. I recommend fixing it here. File Finding 2 on the roadmap.
