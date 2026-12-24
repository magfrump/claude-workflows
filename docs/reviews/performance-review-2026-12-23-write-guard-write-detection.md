# Performance Review — docs/write-guard-write-detection

Commit: 39a3d46a

**Scope:** `git diff main...HEAD`: `docs/working/research-2026-12-23-write-guard-write-detection.md` ("the document"): the code block and the paragraph after it (`:178-198`), the timing claims, acceptance criteria 2 and 3
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-write-guard-write-detection.md` (its known slips are not repeated here)

## Data Flow and Hot Paths

The guard is a PreToolUse hook: one Python process for each Bash, Edit or Write call. For Bash, `bash_targets` runs the write search over the whole command, and the other patterns run only if it matches. The path is hot (every shell call), but the inputs are small: the longest recorded line has 3,381 characters.

I took the block out of the document as text and ran it unchanged. I also made 18 altered versions of it, each with one plausible builder's slip. Every version ran against criterion 3's 17 example commands, criterion 2's five lines (at 24 KiB, to keep the slow ones short) and all 57,467 distinct recorded commands. Criterion 2 also ran at 120 KiB through the whole hook on the old and the new guard. The machine was loaded (load average 31 to 40).

## Findings

No findings.

What the checks showed, for the three questions asked:

**Is the block linear and right as written?** Yes, on everything tried. On 25 repeated texts (among them `sed;`, `python \` with a line break, `sed -a`, `>= ` and a mix of the three words), going from 32 to 128 KiB raised the time from 2-12 ms to 10-42 ms. Four single long tokens or runs of spaces of about 128 KiB took 8 to 16 ms, and `python` with `3.` repeated and a `/` took 17 ms. It passes all 17 examples.

**Do criteria 2 and 3 catch the natural mistakes?** Every tried slip that lost a kind of write the guard stops today was caught, and so was every slow one:

| Slip | Caught by |
|---|---|
| `.search()` for `.match()` | criterion 2 (four lines slow) |
| Go on from the end of the word, not the line | criterion 2 (four lines slow) |
| `\|`, `;`, `&` as the stop for all three words | criterion 2 (`python;`) |
| Lookahead after the version digits | criterion 2 (`3.` repeated) |
| `sed` once per whole line | criterion 3 (the `;` and `\|` cases) |
| One combined pass | criterion 3 (`python3 a.py && sed -i x`) |
| Cut into lines, or a flag that cannot follow a line break | criterion 3 (both next-line cases) |
| Only the first look | criteria 2 and 3 |
| Interpreter refused when reached by a path | criterion 3 |
| `>` not followed by any `=` | criterion 3 (`echo x >=CLAUDE.md`) |
| `>=` freed only before a space | criterion 3 (the `awk` case) |
| `install -m` freed with `install-sh` | criterion 3 |
| `-e` only, `-c` dropped | criterion 3 |

Four slips pass both criteria, and none matters. Three free the same or slightly fewer stops than the block (98, 96 and 95 against 98), so they err toward stopping. The fourth drops the "and a word character" condition for `cp`, `mv`, `install` and `rsync`. It frees one more recorded stop (99), which does not fire and has no protected target. Criterion 1's wording and criterion 4's count of what is freed cover these.

**Is a cost missing that would change the decision?** None found. Over all distinct recorded commands the block took 3.05 s in total against 3.32 s for today's pattern (median 28 against 25 microseconds, slowest 16 against 18 ms). Compiling its patterns takes 0.8 ms per hook process against 0.3 ms. Half a millisecond per shell call is not worth an action.

## Endorsements

- The block gives the tested copy's answers and grows linearly. `[fact-check: shared brief summary, "the code block (equality and linear growth)" — Verified]`
- The examples in criterion 3 give the stated answers on both guards. `[fact-check: shared brief summary, "every acceptance example on both guards" — Verified]`
- Criterion 2's five lines at 120 KiB each end in a refusal in about 0.1 s on the new guard, and each passes the 5-second limit on the old one (own run of the whole hook, one run each). `[unverified — submitted as claim]`
- The three reasons in the paragraph after the block hold when tried: a combined pass and a whole-line skip for `sed` lose refusals made today, stopping at `;` for all words is slow on `python;`, and the lookahead after the digits is slow on `python3.3.3.../`. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| | No findings | | | |

## Overall Assessment

The performance case is sound and the block can be pasted as it stands. It removes the quadratic case, costs the same as today's pattern on real commands, and the reasons given for its shape are true. The two findings of the pass on aee9f856 are fixed: the three added hard cases catch the versions that skip too far, and the `python;` line catches the slow one. The limits are that I tried the slips I could think of, not all of them, and that timings come from one loaded machine. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion:** A markdown report with `Commit: 39a3d46a` at the top, saved to /workspace/.worktrees/wt-2026-12-23-write-guard-write-detection/docs/reviews/performance-review-2026-12-23-write-guard-write-detection.md (it replaces the earlier pass's report there), structured per the performance-reviewer skill.
- **Answered:** The block is linear and right as written on everything tried. Criteria 2 and 3 catch every tried slip that is slow or loses a kind of write stopped today. No missing cost changes the decision.
- **Out of scope:** The counts and design decisions; the known fact-check slips; what Claude Code does when a hook runs out of time, which the document says was not checked.
- **Escalate:** Nothing needs the owner.
