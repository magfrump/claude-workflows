Commit: 91bab84c

# API Consistency Review — feat/dev-cycle-skill-read-back (confirming pass)

**Scope:** `main...91bab84c`, whole branch: the text of `skills/dev-cycle/SKILL.md` as a contract, two tests in `test/scripts/build-loop-orchestrator.bats`, one research doc
**Date:** 2026-12-23
**Based on:** the merged fact-check summary (k=3) in shared3.md. Its five known issues are not filed again.

**Result:** nothing Breaking or Inconsistent. One Minor finding and two Informational. None blocks the merge.

### Baseline Conventions

- **Steps** are named "step N" or "step 0.3", with headings `### N. Title`. "Step 9's land" is already used in the Rules (SKILL.md:93).
- **Stops** are written "is a stop", with "(the Rules)" as the pointer, as in line 1053: "A `refuse state` line from `--merge` or `--check` is a stop (the Rules)". The Rules (from line 90) say what a stop does.
- **Final message**: "the final message says / names / lists …", in lower case.
- **Installed code** is named by absolute path under `/opt/claude-workflows/`, never a working-tree copy (the Rules, "Scripts run through d6").
- **The loop command** is `/loop /dev-cycle` in the description (line 4) and in the closing words to the owner (line 1604).
- **Wait paragraph**: a chain of cases, where each "Otherwise" negates the case just before it.
- **Tests**: the title is "SKILL.md …(brief YYYY-MM-DD-slug)". They use `K=`, `q=$'\x60'`, a local `want()` and `sect`, and they flatten text with `tr '\n' ' ' | tr -s ' '`.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**Is this text whole?**` | bold lead-in | `**The check's result.**`, `**Final message**`, `**Open points.**` | `skills/dev-cycle/SKILL.md` | Same form (bold lead-in on its own paragraph). It is a question where these are labels; the difference is harmless, and the test anchors on it |
| "that is a stop (the Rules)" | stop wording | "is a stop (the Rules)", "are a stop" | `skills/dev-cycle/SKILL.md:1053`, `:304` | Consistent |
| "step 9's land", "step 10's wait for the health check" | step references | "before step 9's land", "step 10's lands" | `skills/dev-cycle/SKILL.md:93-94` | Consistent |
| `/opt/claude-workflows/skills/dev-cycle/SKILL.md` | path | `/opt/claude-workflows/scripts/d6.sh`, `/opt/claude-workflows/.manifest` | `skills/dev-cycle/SKILL.md:74`, `:309` | Consistent. The path exists here, and `~/.claude/skills/dev-cycle` resolves to its directory |
| `/loop /dev-cycle` as wakeup prompt | command | `/loop /dev-cycle` | `skills/dev-cycle/SKILL.md:4`, `:1604` | Consistent |
| two test titles | tests | "SKILL.md step 10 dispatches, lands, waits … (brief 2026-12-23-dispatch-before-health-ends)" | `test/scripts/build-loop-orchestrator.bats:893` | Consistent |
| `want`, `K`, `q`, `r`, `w`, `n` | test locals | `want`, `K`, `q`, `s`, `a` | `test/scripts/build-loop-orchestrator.bats:1606-1609`, `:1761-1767` | Consistent. `want()` is the same body as its neighbours' |

### Findings

#### 1. The wakeup sentence separates "Otherwise" from the case it negates

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1597-1603`
**Move:** 3 (consumer contract)
**Confidence:** High on the text, Low that a session would act wrongly
**Legibility-target:** for-author

**Evidence:**
```
With none running but a dispatch
left to retry (a refusal above that is tried again next iteration), or a merge entry's
answer this iteration landed through `--answered` (step 7 acts on it next), one wakeup in
1200-1800 s runs the next iteration. Every wakeup's prompt is
`/loop /dev-cycle`, never bare `/dev-cycle`, which adds this whole skill to the conversation
again each time. Otherwise every thread waits on the user: end the
`/loop` (ScheduleWakeup `stop: true`, no further wakeup) and close the final message with
```

On main, "Otherwise" directly followed the "With none running but …" case. Now it follows a general rule about prompts, so read literally it negates that rule. This is the branch that ends the loop, so its condition should be plain. The sentence also covers the 1800 s fallback wakeup, which is named several lines earlier.

**Recommendation:** Move the sentence to just after "with a 1800 s fallback wakeup." (line 1594), the first mention of a wakeup. The three cases then stay adjacent. By reading, both new tests still pass, because the sentence stays in the paragraph and the last sentence is unchanged.

#### 2. The new tests flatten text without squeezing spaces, unlike their neighbours

**Severity:** Informational
**Location:** `test/scripts/build-loop-orchestrator.bats:1836`, `:1855`
**Move:** 1 (baseline conventions)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- New, line 1836: `… { print "END"; exit } on' | tr '\n' ' ')"`
- New, line 1855: `w="$(awk '/^Wait \(/ { on = 1 } on' "$REPO_ROOT/skills/dev-cycle/SKILL.md" | tr '\n' ' ')"; q=$'\x60'`
- Neighbour, line 1767: `o="$(awk '/^\*\*Open points\.\*\*/ { on = 1; print; next } on && /^\*\*/ { exit } on' "$K" | tr '\n' ' ' | tr -s ' ')"`
- Helper `sect`, line 24, ends the same way: `| tr '\n' ' ' | tr -s ' '; }`

Both paragraphs start at column 0, so the tests pass today. If either were later indented or made a list item, a pinned phrase that crosses a line break would fail with the wording unchanged. That would be a false red, never a false green.

**Recommendation:** Add `| tr -s ' '` to both if the file is edited again. It is not worth a separate round.

#### 3. After a failed read-back, the rules for waiting are in the text that is missing

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:30-31`, with `:1591-1604`
**Move:** 4 (error consistency)
**Confidence:** Low
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Lines 30-31: "If the file cannot be read, or a gap stays, that is a / stop (the Rules), and the final message says that the skill's text was cut."
- Lines 1600-1601: "Every wakeup's prompt is / `/loop /dev-cycle`, never bare `/dev-cycle`"

The stop matches the skill's other stops, and the Rules that define it survive the cut. What the session does next (wake again, or end the loop) is only in the Wait paragraph, which a cut copy lacks. A session whose read-back keeps failing therefore has no visible rule on whether to schedule another wakeup. This needs the root-owned image file to be unreadable or repeatedly short, so it is rare. The final message still tells the owner.

**Recommendation:** No change needed for this branch.

### What Looks Good

- **Stop contract:** the rule points to the Rules instead of restating them, in the form line 1053 already uses.
- **Timing:** the start-of-iteration check does not conflict with step 0.1, which puts `--state` "before any other git command". A Read is not a git command.
- **Waits:** "every wakeup" agrees with step 9 ("never by a wakeup (step 10's wakeup starts the next iteration)") and with step 10's in-iteration wait.
- **Parsers:** the text that scripts and tests read is untouched. That covers the step headings used by `sect`, the templates `scripts/lib/migrations.sh` reads, and the `GATE_CODE` paths line. No heading was added, so no section range moves.
- **Other documents:** I searched README, AGENTS.md, guides, workflows, global instructions, scripts, hooks, tests, `docs/dev-cycle.md`, the roadmap and the decision log. None gives bare `/dev-cycle` as a wakeup prompt. The one near match, `docs/roadmap.md:139`, is an idea for a headless `claude -p` run.
- **Tests:** I ran the two new tests with `bats -f`, and both pass. I did not run the rest of the suite.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Wakeup sentence separates "Otherwise" from its case | Minor | `skills/dev-cycle/SKILL.md:1597-1603` | High (text), Low (effect) |
| 2 | New tests omit the neighbours' `tr -s ' '` | Informational | `test/scripts/build-loop-orchestrator.bats:1836`, `:1855` | High |
| 3 | Waiting rules are absent after a failed read-back | Informational | `skills/dev-cycle/SKILL.md:30-31` | Low |

### Overall Assessment

The change is consistent with the skill's conventions for steps, stops, the final message, installed paths and the loop command. It breaks no script or test that reads the skill. Finding 1 can be fixed by moving one sentence, and could go in with the five fact-check fixes already planned. Findings 2 and 3 need no action to land.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report structured per the api-consistency-reviewer skill, returned as your final message.
- Answered: yes — the rule, the wakeup sentence, the consumers that parse the skill, and both tests were checked against their neighbours
- Out of scope: the five known fact-check issues (to be fixed after this pass); whether a model follows the rule
- Escalate: nothing
- Decisions I made: rated finding 1 Minor, not Inconsistent, because the "every thread waits on the user" clause still states the condition
