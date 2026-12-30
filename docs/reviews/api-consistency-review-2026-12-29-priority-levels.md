Commit: 1587a2d6

# API Consistency Review: feat/priority-levels, pass 3 (final)

**Scope:** `git diff main...HEAD` at 1587a2d6: `--check-level`, `--sorted LEVEL:TITLE`, the refusal texts, the line format of `docs/working/priorities.md`, and `skills/dev-cycle/SKILL.md` as the reader of the printed words
**Date:** 2026-12-29
**Based on:** the merged fact-check summary of pass 3 (k=3) in the shared context; its "known already" points are not raised again

Results marked "probed" come from a throwaway repo running this branch's scripts.

## Baseline Conventions

- **`dev-cycle.sh --check-*` modes.** One line per argument, `WORD ARG [FIELDS]` or `skip ARG: WHY`; exit 0 for any answer.
- **`--cycle-diff` / `--land-cycle` options.** Repeatable, one value each, an unused one ignored. Before this branch every value was a token of safe characters: `Q-NNN`, a migration ID or a commit id.
- **Values the skill passes to a check.** Only letters, digits and `. _ - / * ?`, in single quotes; any other value is skipped (`skills/dev-cycle/SKILL.md`, the paragraph on the check modes).
- **Refusals.** `refuse PATH: WHY`, exit 2, the remedy after a semicolon.
- **The `10.` line.** `held: STEM (no)`, `held: STEM`, `awaiting go: STEM`, `answer not read: STEM (WHY)`.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--check-level` | mode | `--check-brief`, `--check-branch`, `--check-answer` | `scripts/dev-cycle.sh:7-16` | Consistent |
| `go BRIEF N`, `no BRIEF LEVEL`, `unlisted BRIEF`, `none BRIEF`, `skip BRIEF: WHY` | output line | `ok <path> open <commit>`, `absent <name>`, `keep Q-NNN from PATH:LINE` | `scripts/dev-cycle.sh:24-102` | Consistent shape: word, argument, fields |
| `all` and its `LEVEL N BRIEF LINE` rows | argument, output | none; no sibling lists a whole file | none — searched the `--check-*` paragraphs of `scripts/dev-cycle.sh` | New; stated in the lib's comment, and its first line keeps `ok ARG FIELDS` |
| `--sorted LEVEL:TITLE` | option | `--answered Q-NNN`, `--file-answered Q-NNN`, `--migrated ID` | `scripts/build-loop.sh:926-938` | Consistent name; first free-text value of the family (findings 1 and 2) |
| `1`, `2`, `3`, `dropped`, `new` | level words | `keep`, `drop`, `done` | `scripts/lib/dev-cycle-read.sh` | Same words in `--check-level`, `--sorted` and every refusal |
| `held: STEM (level LEVEL)`, `(level 1)` | record text | `held: STEM (no)` | `skills/dev-cycle/SKILL.md`, step 10 | Consistent; pass 2's finding 7 is fixed |
| `taken back: STEM` | record text | `awaiting go: STEM` | `skills/dev-cycle/SKILL.md`, step 10 | Consistent form |

No naming finding.

## Findings

#### 1. The skill gives no safe way to pass a title to `--sorted`, and its own rule for values forbids every title

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1618`, against `:256-258`
**Move:** 3, consumer contract
**Confidence:** High (probed)
**Legibility-target:** for-author

**Evidence:**
```
[:257]  any check only if it uses letters, digits, `.`, `_`, `-`, `/`, `*` and `?` and nothing else,
        in single quotes; a value that fails this is skipped without running anything.
[:1618] so too `--sorted LEVEL:TITLE` for each item the owner placed in session on the priority list, LEVEL (1, 2, 3 or dropped) the one they said, [...]
```
```
$ --sorted "1:Skip the rerun for `other` commits"
p.bash: line 11: other: command not found
refuse docs/working/priorities.md: "skip the rerun for `other` commits" moved from new to 1; [...]
```

The other options take IDs. A title is free text copied from the roadmap, and it has spaces and often a colon, so the general rule reads as "skip it". A cycle that passes it anyway must quote it, and neither plain form always works. Of the 109 titles in the proposed first list, 23 hold a backtick, 33 hold an apostrophe and 5 hold both. In double quotes the shell runs the backticked part as a command, as the probe shows. In single quotes an apostrophe ends the string. The land is then refused, so the list itself stays safe, but a piece of repo text has been run as a command.

**Recommendation:** Add to step 9: "the title is outside the check modes' character rule: read each value from a quoted heredoc (`IFS= read -r S <<'EOF'`) and pass `--sorted "$S"`, never the title typed inside double quotes". The script needs no change.

#### 2. A title copied with its `**` never matches, and the refusal does not say so

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh` (`LEVELKEY_AWK`, `LEVELS_AWK`); `scripts/build-loop.sh` (`LEVELS_DIFF_AWK`)
**Move:** 7, asymmetry
**Confidence:** High (probed)
**Legibility-target:** for-author

**Evidence:**
```
if (match(t, /^\*\*[^*]+\*\*/)) t = substr(t, 3, RLENGTH - 4); else if (i = index(t, ": ")) t = substr(t, 1, i - 1)
```
```
$ --sorted '1:**Skip the rerun for `other` commits**'
refuse docs/working/priorities.md: "skip the rerun for `other` commits" moved from new to 1; the owner alone puts an item there (--sorted LEVEL:TITLE for one they named in session)
```

The reader strips the bold marks from the file's title but not from `--sorted`'s. The file, the skill's line form (`- **TITLE**: WHAT`) and `--check-level all` all show the title with its marks, so this is the form most likely to be copied. An unmatched `--sorted` is ignored silently, so the refusal tells the caller to pass what they just passed. It fails safe, and the refusal does print the title that would match.

**Recommendation:** Strip a surrounding `**` in `levelkey`, or say "TITLE without its `**`" in step 9 and in the header.

#### 3. The end of the iteration still follows the questions, not the list

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1791-1796` and the **Final message** paragraph (`:1778`)
**Move:** 3, consumer contract
**Confidence:** Medium (read, not run)
**Legibility-target:** for-author

**Evidence:**
```
left to retry (a refusal above that is tried again next iteration), or a merge entry's
answer or an `approve-STEM` entry's [2] this iteration landed through `--answered` (step 7 acts on it next), one wakeup in
1200-1800 s runs the next iteration. Otherwise every thread waits on the user: end the
```
```
[final message] saying when no other brief awaits its go and no Now or Next item is ready, with a priority list (step 8) level 1 in order, [...]
```

Step 7 makes `no BRIEF dropped` the same as a `drop`, which closes the brief. When the owner drops a listed item in session, step 9 lands it with `--sorted dropped:TITLE`, and step 7 closes its brief in the next iteration. The wait rule schedules that next iteration for `--answered` only, so with nothing running the loop ends, and the brief stays open until the owner restarts it. Beside it, the final message still reports whether a "Now or Next item is ready", although step 8 takes items from level 1 instead.

**Recommendation:** Add "or a `--sorted dropped:TITLE` whose line names an open brief" to the wait rule, and "(with a priority list: no level 1 item)" after "no Now or Next item is ready".

#### 4. Two hand-typed items with the same word before a colon stop the whole list

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh` (`LEVELS_AWK`); how-to text in `docs/working/research-2026-12-29-priority-levels.md` ("To add an item")
**Move:** 3, consumer contract
**Confidence:** High (probed)
**Legibility-target:** for-author

**Evidence:**
```
$ printf '%s\n' '- Fix: one' '- Fix: two' >> docs/working/priorities.md   (then committed)
skip all: docs/working/priorities.md: line 13 lists "Fix" again (line 12), so nothing in it is a go
```

The how-to invites the owner to type "- a few words" and does not say that the text before the first `: ` is the title. Two lines such as `- Fix: one` and `- Fix: two` then share a title, and nothing starts until the owner commits a change. The rule is right and the message names both lines, so the only gap is the how-to.

**Recommendation:** Add to the how-to: "the words before the first colon are the title, and no two titles may be the same".

## What Looks Good

- **Pass 2's eight findings are fixed in the text I re-read**: a level 2 or 3 brief asks nothing, `taken back` excludes the cycle's own move to New, a hand-written brief gets a line, both usage errors name the levels, the surprise text goes before `Brief:`, the lib's comment states the `closed/` rule, and the health check's fix brief has one place in the final message.
- **Every printed word has a stated result** in step 7, step 8 and step 10, and `--start` agrees with them for `go`, `no`, `unlisted` and `skip`.
- **Normal session moves pass** (probed): a move into level 1 with its new brief's path added at once, a reorder naming either of the two lines, a drop, and a brief closed and its line removed in one change.
- **Refusals keep one form**: the title, what is wrong, then the remedy, with the same level words that `--sorted` takes.
- **No existing caller breaks**: a repo with no list gets `none`, and `--start` then behaves as before.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | No safe route for a title to `--sorted`; the skill's value rule forbids it | Inconsistent | `skills/dev-cycle/SKILL.md:1618`, `:256-258` | High |
| 2 | A title with its `**` never matches `--sorted` | Minor | `scripts/lib/dev-cycle-read.sh`, `LEVELKEY_AWK` | High |
| 3 | The wait rule and the final message do not know the list | Minor | `skills/dev-cycle/SKILL.md:1791-1796`, `:1778` | Medium |
| 4 | Same word before a colon makes two titles equal | Informational | `scripts/lib/dev-cycle-read.sh`, `LEVELS_AWK`; the how-to text | High |

## Overall Assessment

The new surface matches its family in output shape, option form, refusal form and level words, and nothing here breaks an existing caller. The one finding worth fixing before landing is the first: `--sorted` is the first option in the family that takes free text, and the skill does not say how to pass it. One sentence in step 9 fixes it, and can cover finding 2 as well. Findings 3 and 4 are wording.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/api-consistency-review-2026-12-29-priority-levels.md (overwriting the last pass's), structured per the api-consistency-reviewer skill."
- **Answered:** all five named surfaces, and the escalated point on `all`'s output (its comment now matches what it prints). The `taken back: STEM` step is on the known list and is not raised again.
- **Out of scope:** design, performance, security beyond the quoting in finding 1, the wording of the 109 proposed lines, the declined rubric rows (C5 to C10, C15), and a full test run.
- **Escalate:** finding 1 to the security reviewer, if the orchestrator wants a second severity: repo text can reach a shell through a double-quoted title.
