Commit: 553328f2

# Security Review: feat/answers-file-range-line (review pass 1)

**Scope:** the whole branch, `git diff main...HEAD` at 553328f2. Code read: scripts/lib/dev-cycle-read.sh from OPTION_AWK (:1167) through the end of check_answer (:1582), including ANSWER_AWK, ANSWERS_FILE_AWK, answers_index, answer_word, ans_names, entry_at and check_answer, plus isanswers (:244) and nul_list (:856).
**Date:** 2026-12-14
**Based on:** shared-p1-s2.md (the pass's fact-check results). The fact-check found no behavioural defect. Every finding below comes from an executed probe in throwaway repos under /tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-answers-file-range-line/p1-sec (probe.sh, p1.sh, p3.sh, p4.sh), run with this branch's scripts/dev-cycle.sh --check-answer.

## Trust Boundary Map

```
B1 (new): [owner's answers file on main, range line "Q-A..B: [N]"] → [ANSWERS_FILE_AWK range branch, plain()/option()] → [ANS_ROWS "LO..HI" row]
B2 (new): [ANS_ROWS range row + queried ID]                         → [ans_names numeric span test, bash 10# arithmetic] → [check_answer: "keep|drop|done Q-NNN from P:L"]
B3 (new): [git first-parent log of docs/human-author/ (%H)]          → [answers_index csha → entry_at K presence test]     → [row 24 gate]
B4 (new): [line that only looks like a range]                       → [near regex → "~" row]                             → [row 25 skip, only when no other answer]
B5:       [check_answer output]                                     → [build-loop.sh approval() / --cycle-diff file_cleared] → [merge authorisation, entry close]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | answers-file text on main (owner-written) | runtime-mutable (owner commits) | Trusted as the owner's intent. Not trusted to be slip-free for the authorisation sink (B5): a typo or a note is in scope under S1. |
| S2 | queried ID (argv to --check-answer, from callers) | request-time | Validated by `^Q-[0123456789]+$` at :1491 before ans_names sees it. Trusted for the arithmetic sink after that check. |
| S3 | awk-printed span numbers (`a += 0`) | derived | Digits only, at most 6, printed as integers under mawk (executed: `999990..999999`). Trusted for the `(( ))` sink. |
| S4 | commit ids from `git log --format='%x01%cs %H'` | derived from main's history | 40 hex characters. Trusted for the `git cat-file` argument. |

The new code turns one owner line into as many as 20 authorisations. The inputs reaching shell sinks (`(( ))`, `git cat-file`, `awk -v`) are well constrained. The risk this pass found is semantic: owner text that qualifies or corrects a range is not seen, so the range's single option reaches B5 for entries the owner excluded or never meant.

## Findings

#### 1. A note written under a range line (`except Q-466`) is ignored, and the range answers the excepted entry

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1266-1273` (the range branch sets `pend = 0`, so the next line is read for nothing), together with `:1275-1276`.
**Boundary:** B1 → B5
**Move:** 2 (implicit sanitization assumption), 11 (bypass enumeration)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence:
```
      a += 0; b += 0; pend = 0; hint[nrows + 1] = ""
```
```
  if (pend && t !~ /^[ \t]*$/) { hint[pend] = option(t); pend = 0 }
```

Row 23 refuses text after the option because "text after its option is where an exception would be written" (:1446-1448). The owner's habit in this repo is to put such notes on the next line: on main, `answers-10-16-26.txt` has `Q-103: [2]` and `Q-152: [2]` each followed by a note line. In this change, a range line's next line is neither a HINT nor a refusal.

- Executed, p1.sh, with the file `Q-463..469: [1]` / `except Q-466, hold that one`: prints `keep Q-466 from docs/human-author/answers-10-12-26.txt:1`.
- Executed, with the next line `Q-466 hold` (no colon): also `keep Q-466`.

Failure mode: the owner writes a range plus an exception for one member on the following line. The member reads `keep`, and on a merge entry build-loop.sh approval() treats that as a merge authorisation the owner withheld. Step 7's "owner note" relay (SKILL :1440) quotes notes only after the entry is closed. Pre-mortem row 7 ("an exception written after the option … Covered") covers only the same line.

**Recommendation:** treat a range line like a bare line for the next non-blank line outside fences. If that line is not itself a `Q-` line, mark the range row `unrecognized`, so row 23 skips. That is a `pend`-like flag on the range row, about 3 awk lines. Add the two shapes above to t21.

#### 2. A correction for one range member that is not a well-formed `Q-NNN:` line is overridden by the range, including a near line that names that member

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1571-1573` (row 25 fires only when `src` is unset); `:1536-1540`.
**Boundary:** B4 → B2 → B5
**Move:** 5 (invert the control: what row 25 does not cover), 11
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence:
```
  if [[ "$hit" == open && -z "$src" && -n "$near" ]]; then
```
```
      [[ "$hit" != open || -n "$near" || ( "$d" < "$opened" && "$c" < "$opened" ) ]] || near="$p:$l"
```

Before this change, a mistyped single correction such as `Q-466.: [2]` left Q-466 `open`, so the cycle waited. Now, when a range also spans Q-466, the range's option applies.

- Executed, p4.sh, with the file `Q-463..469: [1]` plus each of `Q-466.: [2]`, `Q-466 : [2]`, `**Q-466: [2]**`, `Q-466 - [2]`: every case prints `keep Q-466 from …:1`.
- `Q-466.: [2]` is a near line by the branch's own regex. Row 25 suppresses it only because the range gave Q-466 "another answer".

So the one entry a near line plainly names (its first number) is the one the near rule leaves silent. That contradicts H2 for the case where the slip matters most: a correction of a range member.

**Recommendation:** when `src` came from a range row, a near line in the window also yields row 25's skip. Change the condition to `-n "$near" && ( -z "$src" || src is a range )`, tracking a `srcrange` flag next to `fr`. The other three shapes are passed over for single lines today too, so they need no code here. List them as a known limit in the :1446 comment and in step 7 ("a correction inside a range must be a `Q-NNN: [N]` line").

#### 3. One mistyped digit widens a range over older open entries of any route, up to 20 entries, all read with one option number

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1271` (the width bound is the only limit on reach); `:1542-1559`.
**Boundary:** B1 → B2 → B5
**Move:** 8 (one input, many effects), 5
**Confidence:** Medium. The mechanism is executed. How often it happens depends on how many open entries sit just below or above the intended span.
**Legibility-target:** for-author

Evidence:
```
      else rows[++nrows] = a ".." b "\t" NR "\t" (b - a >= 20 ? "wide" : plain(r) ? option(r) : "unrecognized")
```
```
        entry_at "$k" "$a" || { echo "skip $a: $p:$l, a range line, reaches $a, but its entry was not in a questions file when that answers file was last changed (commit ${k:0:7}), so it is not read for $a"; return; }
```

Executed, p1.sh: entries Q-453 to Q-462 were opened 2026-10-05 and still open, and Q-463 to Q-469 were opened 2026-10-12. The file `Q-453..469: [1]` (a 5 typed for a 6) prints `keep` for all 17, Q-453 to Q-462 included.

- The presence rule (row 24) and the Opened: window both pass older entries, so nothing stops a backward or forward overshoot over entries that already exist.
- A single-line typo misanswers one entry. A range typo misanswers up to 19 more.
- The span is not limited by route: `[1]` is "merge" on a merge entry and option 1 of an unrelated table on a judgment entry. The motivating span already mixed a `blocked-` judgment entry (Q-463) with merge entries.
- SKILL step 9's in-session batch rule limits a batch to "merge entries that block listed". The file reader has no such limit.
- The pre-mortem's families 3, 4 and 10 cover later entries, reversed ranges and huge ranges, but not an overshoot onto existing open entries.

**Recommendation:** pick one cheap bound and state it.
- (a) A range answers an entry only if every existing entry in its span has the same `Opened:` date. One `entry_at`-style read per range, and it refuses `Q-453..469` above.
- (b) A range answers only entries whose heading slug starts `merge-`, matching the in-session batch rule. A refused member is a row-23 skip.

Either needs an owner-visible sentence in step 7. If neither is wanted, add the overshoot to the pre-mortem and the :1446 comment as a stated residual, so it is a recorded choice and not an omission.

#### 4. K for an answers file changed in a first-parent merge commit is the merge, whose tree holds entries filed after the owner wrote the range (coverage note)

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1322-1330`
**Boundary:** B3
**Move:** 4 (time of check to time of use)
**Confidence:** Low (read-static, not executed)
**Legibility-target:** for-orchestrator-synthesis

Evidence:
```
    nul_list toks git log --first-parent --diff-merges=first-parent --root --no-renames --diff-filter="$flt" \
        --no-textconv --no-ext-diff --name-only -z --format='%x01%cs %H' "$MAIN_SHA" -- docs/human-author/ \
```

If the owner's answers commit reaches main through a merge, for example a local main that merges an upstream carrying it, `--diff-merges=first-parent` dates the file from the merge. K is then the merge commit, so entries filed on main between the owner's commit and the merge pass row 24.

On main, 165 of the 166 first-parent commits touching docs/human-author/ are direct commits. The one merge, f6dc3f15, added a non-answers document. So this is not a live path today. Worth one clause in the row 24 "known limit" sentence at :1451-1453.

Out of scope (S1): a path under docs/human-author/ containing a tab or newline would shift ANS_ROWS fields or split output lines. That needs a deliberately crafted file name, and the behaviour is unchanged from single lines.

## Untested bypass candidates

- An old archived entry with the same ID string, present at K, satisfying entry_at for a new same-ID entry. Row 9 ("in both files") covers it while both exist; an entry removed outright and refiled was not probed.
- `Q-463..Q469: [1]` (no dash after the second Q) and `* Q-463..469: [1]` (asterisk bullet) produce no row at all, so they are silent. The reverse failure, an answer given and not read, reads as "wait", not as a wrong answer. Not executed.
- A range whose file was deleted and re-added (K = the re-add commit) was traced statically only.

## Endorsement Claims

- **Claim:** No value from an answers file or the queried ID reaches `(( ))` other than decimal digit strings. The queried ID passes `^Q-[0123456789]+$` (:1491) before ans_names, its zeros are stripped and it is compared under `10#`, and the span bounds are mawk-printed integers of at most 6 digits.
  **Location:** `scripts/lib/dev-cycle-read.sh:1468-1474, 1266-1273, 1491`
  **Evidence:** executed
  **Verified:** p3.sh: `Q-000..00008`, `Q-999990..999999` and `Q-999999..1000000` produce rows `0..8`, `999990..999999` and a near row. Q-7, Q-008 and Q-0 read by number; Q-1000000 is a row-25 skip.
  **Not verified:** a caller other than check_answer passing an unvalidated ID to ans_names (none found with `rg ans_names`, which shows only the lib).
- **Claim:** Every refused range shape reaches an open entry as a skip, never as `unrecognized` or an option: order, wide, prose, `[4]`, bare, trailing text, more than 6 digits, three dots and dashes.
  **Location:** `scripts/lib/dev-cycle-read.sh:1548-1559`
  **Evidence:** executed (the branch's t20/t21 assertions, and p3.sh for the 7-digit case)
  **Verified:** the output lines in t21 and p3.sh.
  **Not verified:** the next-line and near-line shapes in Findings 1 and 2, which do not reach a skip.
- **Claim:** entry_at fails closed. A missing, unreadable or ANSWER_AWK-refused questions file at K, or K = "-", yields row 24's skip.
  **Location:** `scripts/lib/dev-cycle-read.sh:1478-1485`
  **Evidence:** read-static, plus the fact-checker's executed caveat for a refused file.
  **Verified:** the `|| continue` / `return 1` paths.
  **Not verified:** a K naming a commit outside the local object store (shallow clone).

## Primitive sweep

Primitive: shell arithmetic and git object reads fed by repo data

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `dev-cycle-read.sh:1473` `(( … 10#$n … ${1%%..*} … ))` | S2, S3 | ID regex :1491; awk digit regex plus 6-digit cap | cleared (executed) |
| `dev-cycle-read.sh:1481` `git cat-file blob "$1:$f"` | S4 | %H hex | cleared |
| `dev-cycle-read.sh:1481` `awk -v id="$2"` | S2 | ID regex | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | A note under a range line is ignored; the excepted member reads the range's option | Medium | B1→B5 | `dev-cycle-read.sh:1269` | High |
| 2 | A near or malformed correction of a range member is masked by the range (row 25 only when `src` is unset) | Medium | B4→B5 | `dev-cycle-read.sh:1571` | High |
| 3 | A one-digit typo widens a range over existing open entries of any route (up to 20) | Medium | B1→B5 | `dev-cycle-read.sh:1271` | Medium |
| 4 | K for a merge-delivered answers file is the merge commit | Informational | B3 | `dev-cycle-read.sh:1322` | Low |

## Overall Assessment

The shell-safety surface is sound: inputs reaching arithmetic, awk and git are validated, executed probes confirm it, and every refused range shape the design names fails closed to a skip. The three Medium findings share one mechanism. A range turns one line into many authorisations, but owner text that qualifies it is not seen:
- a note on the next line (Finding 1);
- a mistyped correction, including a near line naming the member (Finding 2);
- an off-by-one-digit start or end (Finding 3).

Each can turn an honest slip into a `keep` on a merge entry the owner excluded or never meant. All three are fixable in place with small changes: a `pend`-like refusal for a range's next line, row 25 extended to range-answered entries, and a same-day or merge-only bound on the span. Findings 1 and 2 are the most important to fix, because the owner's existing note-under-answer habit makes them likely. No findings beyond these within the code paths read; the endorsement claims above are scoped by their Not-verified hops.

## Goal-Alignment Note
- Success criterion (restated verbatim): A security review, structured per the security-reviewer skill, returned in full as your final message, covering every way the range-line reading in check_answer could record or act on an answer the owner did not give, or hide one they did.
- Answered: yes; three executed over-reading paths and one coverage note, with the untested candidates listed.
- Out of scope: tab or newline in an answers-file path (needs a crafted file name, unchanged from single lines; S1).
- Escalate: Findings 1-3 need author fixes or an explicit owner-visible residual before merge. Finding 3's choice between bounds (same-day span vs merge-only) may need an owner decision. Probe scripts: /tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-answers-file-range-line/p1-sec/p1.sh, p3.sh, p4.sh. No processes left running.
