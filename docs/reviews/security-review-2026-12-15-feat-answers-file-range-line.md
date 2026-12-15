Commit: c2a2d07c

# Security Review: feat/answers-file-range-line (confirming pass)

**Scope:** whole branch `git diff main...HEAD` at c2a2d07c. Read in full: `scripts/lib/dev-cycle-read.sh` from `OPTION_AWK` (:1167) to the end of `check_answer` (:1594), plus `FENCE_AWK` (:288-319) and `main_file` (:602-617).
**Date:** 2026-12-15
**Based on:** the Stage 1 fact-check summary (k=3) in shared-p2-s2.md, and pass-1 findings A1 to A9 (advisory)

## Trust Boundary Map

```
B1: [owner's answers file on main (docs/human-author/answers-*)] → [FENCE_AWK + ANSWERS_FILE_AWK: range / near / noted rows] → [ANS_ROWS]
B2: [ANS_ROWS + the entry's questions-file reading]               → [check_answer row loop: ans_names, window, rows 23-25, 17] → [printed "keep|drop|done ID from P:L" = authority to close or merge]
B3: [git history (log %H as K, questions files at K)]             → [answers_index csha / entry_at]                               → [row 24 presence decision]
```

```
S1: answers-file text on main   — runtime-mutable (owner-written) — trusted as the owner's intent (S1 threat model), UNTRUSTED as to shape: honest typos are in scope for the parse→authority sink
S2: questions.md / archive      — runtime-mutable (cycle-written)  — trusted for headings and dates within the honest-slip model
S3: git log %H / %cs, blobs at K — deploy-time per commit          — trusted, except "-" (no commit) must fail closed
S4: queried ID argv             — request-time                    — validated ^Q-[0-9]+$ before any use
```

The diff turns one line of owner text into authority over up to 20 entries. The trust assumption that matters: the absence of a recognised exception or correction means there is none. Only the line directly under a range and a few typo shapes are modelled.

## Findings

#### 1. An exception or correction anywhere but directly under its own range is hidden, and the range's option is acted on for that entry

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1260`, `:1267`, `:1275`, `:1279`; check_answer `:1572`, `:1583`
**Boundary:** B1 → B2
**Move:** 11 (bypasses of the new `noted` guard and of row 25), 2
**Confidence:** Medium (whether an owner writes notes in these places is a likelihood question; the mechanism is executed)
**Evidence (verbatim):**
```
function note() { if (rp) sub(/[^\t]+$/, "noted", rows[rp]); rp = 0 }
    pend = (r ~ /^[ \t]*$/) ? nrows : 0; rp = 0; next
      rp = (rows[nrows] ~ /\t(keep|drop|done)$/) ? nrows : 0; next
  if (t !~ /^[ \t]*$/) note()
```
(Excerpt from ANSWERS_FILE_AWK, which continues to `:1286`; read in full. check_answer was read whole, `:1499-1594`.)

`note()` only marks the most recent range, and only until the next answer line or range resets `rp`. Row 25 sees only the near-line shapes. Executed in a throwaway repo with Q-463 to Q-471 open, each opened 2026-10-12, and one answers file committed the same day:
- `Q-463..469: [1]` / `Q-470..471: [1]` / `except Q-466, hold that one` gives `keep Q-466 from …:1`. The note sits directly under a range, but under the second one, so only Q-470 is refused. This is not among the stated limits.
- `Q-463..469: [1]` / `Q-470: [1]` / `except Q-466, hold that one` gives `keep Q-466 from …:1`.
- `except Q-466, hold that one` / `Q-463..469: [1]` gives `keep Q-466 from …:2` (stated limit: "a note above the range").
- Malformed corrections after an intervening answer line all give `keep Q-466 from …:1`: `* Q-466: [2]`, `Q-466 : [2]`, `  - Q-466: [2]`, `Q-466 [2]`, `**Q-466: [2]**`.

Pre-mortem row 15 calls the correction shapes read "as nothing, for single lines too". The consequences differ:
- Alone, `* Q-466: [2]` prints `open Q-466` (executed), so the cycle waits.
- Under a range, the same line lets `keep Q-466 from …` stand. On a merge entry that is approval of a merge through `approval()`, against an owner who wrote [2].

This is the residue of A1 and A2. The fixes are sound for the shapes they model: under its range, NBSP, zero-width space, an HTML comment, a `- ` sub-bullet, a CRLF line and a fence line each refused the range (executed).

**Recommendation:** add a mention rule. A file line outside fences that is not that ID's own `Q-NNN:` line and names an ID inside a range's span (`Q-0*N`, word-bounded, anywhere on the line) refuses that range for that ID only, through row 23 with the reason "ID is named on P:L". It is one awk pass per file. It covers notes above, below and between ranges and every malformed correction. Other IDs in the span are unaffected. At minimum, correct pre-mortem row 15's "for single lines too" and add the two-ranges case to the stated limits.
**Legibility-target:** for-author

#### 2. Range-shaped lines the detector misses are dropped silently (the reverse failure)

**Severity:** Low. The detector is new code, and missing these shapes is a gap in an H2 "fail loudly" guard. But every miss fails toward `open` (wait) and grants no authority, which is the pre-branch status quo. That is why it is not rated at the Medium floor.
**Location:** `scripts/lib/dev-cycle-read.sh:1264`, `:1278`
**Boundary:** B1
**Move:** 11
**Confidence:** High (executed)
**Evidence (verbatim):**
```
  t = $0; sub(/^- /, "", t)
  if (t ~ /^Q-[0123456789]+[ \t]*(\.+|-+|\342\200\223|\342\200\224)[ \t]*((Q-)?[0123456789]|:)/) { rows[++nrows] = "~\t" NR "\tnear"; hint[nrows] = ""; pend = 0; rp = 0; next }
```
`Q-463..Q469: [1]`, `* Q-463..469: [1]` and `1. Q-463..469: [1]` each give `open Q-463` with no skip. `Q-463..Q469` is a range-specific typo of the form this branch teaches. Single lines share the bullet-prefix gap (`* Q-466: [2]` gives `open`).
**Recommendation:** in the near regex, accept `Q` with or without the hyphen after the dots (`(Q-?)?[0-9]`). Strip an optional `* `, `+ ` or `N. ` prefix before the near test only, never before the range or answer match.
**Legibility-target:** for-author

## Coverage notes (one line each)

- **`noted` wrong-row checks** (executed): a range as the file's last line reads normally. A bare `Q-470:` line then a range then text refuses the range and leaves Q-470 `unrecognized`. A note between two ranges marks only the second (finding 1).
- **Note on the range's own line before the ID** (`except Q-466: Q-463..469: [1]`, reasoned): not a range line and not near, so it reads as nothing and the cycle waits. Fails toward wait.
- **Row 25 `own` (set at `:1572`)** (read, then executed with a prose own line): set only by a single-line row for the exact ID string, after the window `continue` at `:1556`.
  - A line in a passed-over file does not set it, so row 25 fires (conservative).
  - A prose own line sets it, and the range then meets row 17 (`…:1 reads keep but …:3 reads unrecognized`). A mistyped correction in a near shape cannot be read past.
  - A correction with a leading zero (`Q-0466: [2]`) is a row for ID string `Q-0466`. It matches neither `own` nor near for Q-466, so it is hidden under a range (the same class as finding 1; reasoned).
- **Row 25's collateral:** only `skip` (wait). `board.sh answer` refuses those entries, but session answers and own lines still work. Nothing worse than wait was found.
- **Row 17 `rw`/`fw`:** `rw` is reset on every row at `:1546` and `fw` is taken only with `src` at `:1576`, so the reason printed always belongs to the line it follows. No stale reason (reasoned).
- **entry_at and an ID collision:** a stale archived Q-NNN satisfies entry_at only if it existed at K but is gone from both files at main (row 9 refuses both-files cases at `:1521`). The heading is not compared, so a renumbered collision could pass. Contrived, Informational. Optional fix: compare entry_at's heading line with `head`.
- **A file deleted and re-added:** the `d` filter lists the re-add, so K is the re-add commit and the presence rule is measured from it (reasoned). Fine.
- **K = "-":** the `git cat-file blob "-:…"` fails, entry_at returns 1, and row 24 skips. Fails closed (reasoned).
- **Row 24 remedy (fact-check claim 11):** a text-only fix is acceptable on security grounds, since the path already fails closed. Two notes on the wording:
  - The new text should not offer "any change to that answers file" as the remedy: that is the stated known-limit path, by which an unrelated edit makes the range reach the entry. Name instead narrowing the range to exclude ID, or the entry's own line in that same file. The own line clears the skip only with the same option; a different option meets row 17.
  - A code fix is equally safe: skip the range row (`continue`) for an ID it does not reach, so an own line elsewhere answers.
- **A3 recorded reasoning (design choice 3):** it holds under S1. A single line's wrong digit already acts, width 20 bounds it, and the final message names each applied answer. Its safety rests on the owner reading that message.
- **Shell safety:** cleared. Details are in the primitive sweep.

## Untested bypass candidates

- An exception written in a different answers file from the range (for example a later `answers-12-15-26.txt` saying "not Q-466"). Reasoned to be hidden the same way as finding 1; the mention rule would need to work across files to cover it.

## Endorsement Claims

- **Claim:** a range row's span reaching `(( ))` holds only digits of at most 6 characters, and the queried ID is zero-stripped and length-capped before `10#` arithmetic.
  **Location:** `scripts/lib/dev-cycle-read.sh:1269-1275`, `:1479-1485`
  **Evidence:** read-static
  **Verified:** the awk regex `^Q-[0-9]+\.\.(Q-)?[0-9]+:`, the length test at `:1271`, the `a += 0; b += 0` conversion, and ans_names' `${#n} <= 6` guard.
  **Not verified:** awk number formatting for every 6-digit value under mawk (no test prints, for example, 999999).
  **route: code-fact-check**

## Primitive sweep

Primitive: subprocess arguments and shell arithmetic in the changed lines

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `dev-cycle-read.sh:1492` `git cat-file blob "$1:$f"` | S3 (K from `%H`, or "-") | argv element; f is a constant | cleared: fails closed when K is "-" |
| `dev-cycle-read.sh:1492` `awk -v id="$2"` | S4 | ID matched `^Q-[0-9]+$` at `:1502` | cleared |
| `dev-cycle-read.sh:1484` `(( … 10#$n … ${1%%..*} ))` | S1 (span), S4 | awk digit regex, 6-digit cap | cleared (Endorsement claim) |
| `dev-cycle-read.sh:1327` `git log --format='%x01%cs %H'` | code constant | — | cleared |
| `dev-cycle-read.sh:1569-1570`, `:1577`, `:1584` `echo` | S1 path/line, S3 | `p` passed isanswers; `l` is an awk NR | cleared: no shell re-parse |

## Overall Assessment

The fixes for A1, A2 and A5 do what they say for the shapes they model, and no stale-reason or shell-safety problem was found. Two gaps remain. In one (finding 1) the owner's text can still be overridden: an exception or a malformed correction that is not directly under its own range lets the range's option act. That includes a note under the second of two consecutive ranges, which is not among the stated limits. The single most important change is a per-ID mention rule that refuses the range for any span ID named elsewhere in the file. The other gap (finding 2) is a few shapes the near-line detector misses; those fail toward wait. Both are fixable in place within ANSWERS_FILE_AWK. No findings beyond these within the code paths read; the endorsement claim is pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a security review, structured per the security-reviewer skill, returned in full as your final message, that covers every item of the brief's "Security critic" section with a finding or a one-line coverage note, each finding with verbatim evidence and whether it was executed or reasoned."
- **Answered:**
  - The `noted` rule's note and exception shapes and its wrong-row cases: finding 1 and coverage notes, executed.
  - Row 25 and `own`: coverage notes.
  - Row 17's `rw`/`fw`: coverage note.
  - The items pass 1 did not probe: the archive collision, delete and re-add, `Q-463..Q469` and `* Q-463..469` (finding 2, executed).
  - Shell safety: primitive sweep.
  - Claim 11's remedy and A3's reasoning: coverage notes.
- **Out of scope:** hostile-author forgeries of answers files (S1). Performance and API wording.
- **Escalate:** none (no HALT pattern). Finding 1 should be decided before merge: fix it, or state it as an acknowledged limit with its consequence corrected (it is not the same as for single lines).

Probes ran in throwaway repos under /tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-answers-file-range-line/p2-sec. All ran in the foreground under `timeout`, and no process is left running. Nothing was written to the worktree.
