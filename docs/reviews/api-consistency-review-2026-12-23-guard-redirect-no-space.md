Commit: bea6b97b

# API Consistency Review — fix/guard-redirect-no-space

**Scope:** `git diff main...HEAD` (6 commits), self-read. Surface: the guard's Bash decisions, `SUBAGENT_BASH`, the header, the guides and README that restate the rule, the FP entries, and test and `runs/` conventions.
**Date:** 2026-12-23
**Based on:** this pass's fact-check result (summary in `shared5.md`). I ran no probes; everything below comes from reading.

**Result:** 0 Breaking, 0 Inconsistent, 2 Minor, 2 Informational. All four are wording or labels. None is about what the guard stops, and none has to hold the branch.

### Baseline Conventions

- **Decisions:** hard means deny. Soft in a marked session means ask, or deny for a subagent's Bash command. Anything else gives no output. Both guard suites assert this as `STATUS DECISION`.
- **Refusal text:** it says what was seen, why, that nothing ran, and the way round. It names files literally, not by category.
- **Known gaps:** they sit in `TODO(N2)` (names) and `TODO(A8)` (write forms). The header points to both.
- **Guides:** they restate the outcome (asked or refused) and leave the character list to the header.
- **FP entries:** `- **FP-NNN** date symptom: cause: fix: ref:`, with hyphenated tokens, consecutive IDs and the newest last.
- **`runs/`:** `<topic>-<date>/`, scripts stored as `.py.txt` or `.sh.txt`. The two sibling guard runs keep output under `results/`. The closest sibling's results name the guard blob they were measured on.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `runs/guard-redirect-no-space-2026-12-23/` | run folder | `guard-subagent-deny-2026-12-23`, `guard-taint-check-2026-12-15` | `runs/guard-*` | Consistent |
| `run-live.sh.txt`, `replay.py.txt`, `results/live.txt`, `results/replay.txt` | run files | the same four names in the sibling run | `runs/guard-subagent-deny-2026-12-23/` | Names consistent; the content label is finding 1 |
| `enumerate.py.txt`, `measure.py.txt`, `spell.sh.txt` | probe scripts | `timing.sh.txt`, `trust-probe.sh.txt` | `runs/auto-approve-narrowing-2026-12-22/` | Consistent |
| `unspaced_writes()` / `UNSPACED` | test helper | `harmless_shapes()` / `HARMLESS`, `real_writes()` / `REAL` | `test/hooks/guard-subagent-deny.bats` | Consistent |
| three `@test` titles | test names | "a write the text rules catch never passes: …" | same file | Two consistent; the third uses "closed character" (finding 4) |
| `FP-220` to `FP-225` | log IDs | `FP-217` to `FP-219` | `docs/failure-patterns.md` | Consistent: consecutive, five fields, every `ref:` file exists |
| FP `cause:` / `fix:` values | vocabulary | the file's own lists | `docs/failure-patterns.md` | All are listed terms (first uses already settled) |

### Findings

#### 1. The stored replay counts do not say which guards they compare

**Severity:** Minor
**Location:** `runs/guard-redirect-no-space-2026-12-23/results/replay.txt:1-5`
**Move:** #7 asymmetry
**Confidence:** High that the label is missing; Medium that it matters
**Legibility-target:** for-author

**Evidence:** the file opens with `distinct commands: 58943`. The sibling's opens with `Counts from replay.py.txt over the subagents of session 2d0ab6ea (guard blob 471738a2).`

`replay.py.txt` takes the old and new guards as arguments and prints neither, so the stored file cannot be tied to a guard version by itself. `results/live.txt` in the same folder does name both blobs. The research doc says only "the final guard". This matters here because the branch has three guard blobs (f3e1a88d, 37b1d1ee, 3c8170c5), and the recorded-command total changes between runs.

**Recommendation:** Add one caption line in the sibling's form, naming the old and new blobs that were actually used. This is a `runs/` edit, so it needs no hook change or live run.

#### 2. The sandbox guide keeps the term that was just replaced in the refusal

**Severity:** Minor
**Location:** `guides/sandbox-tool-map.md:44`, against `SUBAGENT_BASH` in `hooks/guard-trusted-writes.py`
**Move:** #2 naming, #3 documentation drift
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: literal file names (`CLAUDE.md, CLAUDE.local.md, AGENTS.md or *.mdc`) used in `hooks/guard-trusted-writes.py` (`SUBAGENT_BASH`)

**Evidence:** guide: `(under `$TMPDIR` or the scratchpad, not named like an instruction file, and not below a folder named`. Refusal: `not named CLAUDE.md, CLAUDE.local.md, AGENTS.md or *.mdc and not below a folder named .claude,`

The last pass replaced "named like an instruction file" in the refusal because it was undefined and left out `*.mdc` (rubric C8). The guide row gives the same instruction in the old words. An agent that reads the guide first cannot tell that a scratch `.mdc` file counts. The cost is at most one extra ask. This is the remaining half of C8, not a new class of problem.

**Recommendation:** Use the refusal's list in that row. It is a guide-only edit.

#### 3. The new `TODO(N2)` line does not fit the block's own introduction

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:606-617`
**Move:** #3 documentation drift
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** introduction: `TODO(N2): command TEXT that writes a global policy file but carries no` / `indicator token the co-occurrence rules below look for, so it is not denied`. New line: `a bare instruction-file name the text does not hold whole, in any folder:`

The block is defined as writes to a *global* file that lack a home or config *indicator*. The new line covers any folder, and what is missing there is the *name*. A maintainer who closes N2 by the direction written below it (`write primitive + CFG_INDICATOR -> HARD`) would not close this line. The header's pointer to N2 does now resolve.

**Recommendation:** At the hook's next edit, add a clause to the introduction, such as "or, in the line on bare names, a policy file in any folder". It is not worth an enforcement-file commit and another live run by itself.

#### 4. A test title uses "closed character", which the test file does not define

**Severity:** Informational (Minor, lowered one tier: no precedent)
**Location:** `test/hooks/guard-subagent-deny.bats:161`
**Move:** #2 naming
**Confidence:** Medium
**Legibility-target:** for-author

No existing precedent in `test/hooks/guard-subagent-deny.bats` and `test/hooks/guard-trusted-writes.bats` for "closed" meaning a character the pattern now accepts

**Evidence:** `@test "a command that only names a file right after a closed character, and writes elsewhere, is stopped too" {`

"Closed" is the research doc's table word for "this gap is now closed". In a failing bats line it can be read as a closing bracket, and one of the two cases is `${D}CLAUDE.md`, which invites that reading.

**Recommendation:** If the file is edited again, use "right after one of the added characters", which is the research doc's own phrase.

### What Looks Good

- **Backward compatible for callers.** The hook's input, output shape, exit codes and decision words are unchanged. The only behaviour change is no opinion to soft, and only in marked sessions. Clean-session cases are pinned for both callers.
- **Same treatment as the spaced form.** `>CLAUDE.md` gets the same ask, and the same refusal text, as `> CLAUDE.md`. No new message or tier was added.
- **The three statements of the rule agree.** I compared the `SOFT_FRAG` pattern, the comment above it and the header's list, and they name the same characters. Operators the header does not spell out (`&>`, `<>`, `>&|`, `>>&!`) follow from the comment's `>[|&!]*` and are pinned in tests.
- **The README and `cc-isolated-usage.md` need no edit.** They state outcomes, not spellings, and those outcomes still hold. The bare-host guide's two new examples are both in `TODO(A8)`, where it sends the reader.
- **All three hook commits carry a `Live-verified:` trailer**, each naming its guard blob. The last one matches the blob in `results/live.txt`.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Stored replay counts do not name the guards compared | Minor | `runs/guard-redirect-no-space-2026-12-23/results/replay.txt:1` | High / Medium |
| 2 | Sandbox guide keeps the undefined term the refusal dropped | Minor | `guides/sandbox-tool-map.md:44` | Medium |
| 3 | New `TODO(N2)` line does not fit the block's introduction | Informational | `hooks/guard-trusted-writes.py:606-617` | Medium |
| 4 | "closed character" in a test title | Informational | `test/hooks/guard-subagent-deny.bats:161` | Medium |

### Overall Assessment

The change is consistent with the guard's existing contract and the repo's conventions. An agent sees the existing answers applied to more spellings, and a maintainer sees matching statements in the pattern, comment and header. Findings 1 and 2 are one-line edits outside the hook and can go in the same docs commit as the fact-check fixes. Findings 3 and 4 can wait for the next edit of those files.

I marked no claim `route: code-fact-check`, since none would carry a row of its own.

## Goal-Alignment Note

- **Success criterion:** a report structured per the api-consistency-reviewer skill, returned as the final message and not saved to a file, within 20 minutes.
- **Answered:** the guard's decisions, refusal text, header, the three guides, the README, FP grammar, and test and `runs/` naming, each checked against existing conventions and against each other.
- **Out of scope:** the items `shared5.md` lists as settled or already due to be fixed; exploitability and speed (other critics). I did not re-run the tests, the replay or the live check.
- **Escalate:** nothing.
