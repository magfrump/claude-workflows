# Performance Review — docs/write-guard-write-detection

Commit: aee9f856

**Scope:** `git diff main...HEAD`: `docs/working/research-2026-12-23-write-guard-write-detection.md` ("the document"): its timing claims, the search shape in its code block, and acceptance criterion 2
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-write-guard-write-detection.md` (its known errors are not repeated here)

## Data Flow and Hot Paths

The guard is a PreToolUse hook: one Python process for each Bash, Edit or Write call. For Bash, `bash_targets` runs `WRITE_PRIMITIVE` over the whole command, and the other patterns run only if it matches. The path is hot (every shell call), but the inputs are small: the longest recorded line has 3,381 characters.

I wrote eight versions of the search from the code block: the intended one and seven plausible misreadings. Each was run against criterion 2's four timed lines, criterion 3's 14 example commands, seven other long lines and all 57,467 distinct recorded commands. Six of the eight, the reference among them, were also run through the guard's two suites (138 tests). I also ran criterion 2 end to end on both guards. Machine: 16 cores, load 26 to 35.

## Findings

#### Two natural misreadings of the search lose a real hard refusal, and every acceptance check still passes

**Legibility-target:** for-author
**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:182-183` (code block comment), `:224-227` (criteria 2 to 4)
**Evidence:** "# then, for each word: find it, .match() its flag pattern from its end, and if that / # fails go on after the next line break (for sed, also after the next | ; or &)" and "The search looks once per line, as above."
**Move:** Check the asymptotic behavior, not just the constant (the skip that makes the search linear is also what can lose an answer)
**Classification:** Correctness of a macro (quadratic) fix / hot path (hook on every shell call)
**Confidence:** High
**Baseline:** 0 failures in the guard's 138 suite tests for each of the two wrong versions (own run, 2026-12-23)

The speed comes from skipping ahead after a failed look. Skip too far and a write is missed. Two readings do that:

- **`sed` once per whole line.** Summary item 5 and criterion 2 both say "once per line"; only the comment and line 90 mention the parts. This version gives no opinion on `sed -n p a; sed -i x ~/.claude/settings.json`, nor on the same with `|`. Today both are refused.
- **All the words in one combined search.** "For each word: find it" can be read as one pattern that finds any of the words. A failed `python3` then skips the rest of its line, so `python3 a.py && sed -i x ~/.claude/settings.json` passes. Today it is refused.

Both versions pass criterion 2's four timed lines, all 14 examples in criterion 3 and the existing suites. The replay in criterion 4 does not help: the first changes no recorded answer, and the second frees one more call, with no protected target. This breaks the document's own C1, and nothing would report it.

**Recommendation:** Do both:
1. Add three cases to criterion 3's "Still refused by the hard rules" list, on `~/.claude/settings.json`: `sed -n p a; sed -i x`, `sed -n p a | sed -i x`, and `python3 a.py && sed -i x`. The first two fail on the first misreading and the third on the second.
2. Say in the comment that `dd`, the interpreters and `sed` are three separate passes over the whole command, or put the short loop from `patch_copy2.py` in the block.

#### One slow misreading passes the four timed lines

**Legibility-target:** for-author
**Severity:** Low
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:224`
**Evidence:** "Timed cases: one line of 120 KiB of repeated `sed`, `python` and `dd`, and `python` with `3.` repeated and a `/`."
**Move:** Check the asymptotic behavior, not just the constant
**Classification:** Macro (quadratic) / hot path; lowered from High because no recorded line is near this length
**Confidence:** High
**Baseline:** 15.2 s CPU on 120 KiB of repeated `python;` for the version that skips to the next `|`, `;` or `&` for every word (own probe, 2026-12-23)

A builder may use `sed`'s stopping characters for all three words. The answers stay right, but each `python;` or `dd;` reads to the end of the line again, so the search is quadratic once more. The four timed lines contain no `;`, so this version finishes each in under 0.03 s. The intended search takes about 0.01 s on the same `python;` line.

**Recommendation:** Add one timed line of repeated `python;` with the same second line. It is one more case in the same test.

## Endorsements

- The intended search gives today's answers, apart from the three misreadings, and grows linearly. `[fact-check: shared brief summary, "the search shape (equality and linear growth)" — Verified]`
- Each of criterion 2's four cases fails on the old guard and passes on the new one. `[fact-check: shared brief summary, "every acceptance example on both guards" — Verified]`
- The 5-second limit has room on both sides on this machine. Over 20 runs of the whole process per case, the new guard's worst wall time was 0.22 s. The old guard took 34.7 s (`sed`), 13.9 s (`python`), 30.4 s (`dd`) and 90.3 s (`3.` repeated), one run each. The tightest is `python`: a machine nearly three times as fast would let the old guard pass that one case, which matters only for the one-time proof on old code. `[unverified — submitted as claim]`
- The second line, `sed -i x` on a protected file, proves the text arrived, and no word in it is answered by the fast first pattern, so the line search itself is tested. `[unverified — submitted as claim]`
- Other natural slips are caught by the checks as written: `.search()` in place of `.match()` times out on three timed lines; cutting the text into lines fails both next-line cases in criterion 3; using `find("\n")` without handling "no line break" loops forever, and the existing suite hangs on it (stopped at 400 s, 133 of 138 done). `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Two misreadings lose a hard refusal and pass every check | Medium | document `:182-183`, `:224-227` | High |
| 2 | One slow misreading passes the four timed lines | Low | document `:224` | High |

## Overall Assessment

The performance case is sound and nothing about cost would change the decision. The slow case is real but far from any recorded command, the intended search removes it, and criterion 2 is now a fair test: it fails on the old guard in all four cases and holds on a loaded machine. The earlier pass's four findings are fixed. What remains is in the criteria, not the design. The code block is enough for a careful builder, but a hurried one can write a version that is fast, green and misses a refusal made today. Three short cases close that, and one more timed line closes the slow variant. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion:** A markdown report with `Commit: aee9f856` at the top, saved to /workspace/.worktrees/wt-2026-12-23-write-guard-write-detection/docs/reviews/performance-review-2026-12-23-write-guard-write-detection.md (it replaces the earlier pass's report there), structured per the performance-reviewer skill.
- **Answered:** Whether the code block is enough for a builder (mostly; two readings lose an answer and one is slow, and the criteria catch none of the three). Whether the timed criterion is sound under load and fails on the old guard for each case (yes, all four). Whether a missing cost would change the decision (no).
- **Out of scope:** The counts and the design decisions; the known fact-check errors; what Claude Code does when a hook runs out of time, which the document says was not checked.
- **Escalate:** Nothing needs the owner.
