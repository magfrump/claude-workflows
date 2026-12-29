Commit: 428b7668

# API Consistency Review — feat/loop-spend-count

**Scope:** `git diff main...HEAD`: the command line and output of `scripts/loop-spend.py`, and the record-line contract in `skills/dev-cycle/SKILL.md` steps 7 and 8
**Date:** 2026-12-28
**Based on:** `docs/reviews/code-fact-check-report-2026-12-28-_feat..loop-spend-count.md`

### Baseline Conventions

Surveyed: `scripts/canon-instance.py`, `override-log-prefilter.py`, `harness-feedback.py`, `lite-review.py`, and the other script calls in the dev-cycle skill.

- Script names are kebab-case and are called from skills by the full path `/opt/claude-workflows/scripts/NAME`.
- The docstring is the manual and names the exit codes. 0 is success and 2 is a usage error, printed on stderr. Exit 1 is a named refusal where a script has one (`canon-instance.py`, `harness-feedback.py`).
- Refusals go to stderr with a `NAME: ` prefix (`canon-instance.py:259-262`, `harness-feedback.py:681-684`, `override-log-prefilter.py:223`).
- `--help` prints the docstring.
- Record lines have fixed shapes, with capitals for values to fill in. A value that is not known reads `?`.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `loop-spend.py` | script | `canon-instance.py`, `lite-review.py`, `harness-feedback.py` | `scripts/*.py` | Consistent |
| `AGENT_ID` | argument | `FILE`, `STORED`, `NAME` | `scripts/harness-feedback.py:9-23` | Consistent: capitals, positional |
| `TASKID` | skill placeholder | `LOCKTIME`, `ENDTIME`, `TIP12` | `skills/dev-cycle/SKILL.md:1631` | Consistent; the script's usage line says it is the same ID |
| `W`, `R`, `AGENTS` | record values | `TOOLS`, `MINUTES`, `SIZE` | `skills/dev-cycle/SKILL.md:888` | Consistent: each defined where used |
| `? REASON` | output line | `canon-instance: refused: REASON` | `scripts/canon-instance.py:259-262` | Deliberate difference, see What Looks Good |
| `weighted`, `raw` | output terms | "Weighted tokens", "Raw tokens" | `docs/working/research-2026-11-11-cycle-token-cost.md:20-26` | Consistent terms; see finding 4 for the scale |

### Findings

#### 1. A total with no `+` does not always mean a full count

**Severity:** Inconsistent
**Location:** `scripts/loop-spend.py:17`
**Move:** Trace the consumer contract (3); nullability (8)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
A `+` after each total means "at least": the line then ends with what is missing,
```

The output has three states: a plain total (complete), `N+` (at least) and `?` (not known). Step 7 copies the `+`, and `Spent today` is built from it, so both rely on a plain total being complete. The fact-check (Claims 9 and 12) found four real loops whose plain total leaves out a logged compaction call, 1.4% to 2.0% low, and planted shapes that also print a plain low total. The amounts are small, but the reader cannot tell a complete figure from a short one.

**Recommendation:** Give those cases a `+` or `?`, or count the compaction calls from the log the fact-check names. If a gap is left, say in the docstring what a plain total can still miss.

#### 2. Step 7's fallback does not cover every way the script can fail

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:890`
**Move:** Verify error consistency (4)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
(one it lacks reads `?`); SIZE from its go question, step 8. When the script is missing or prints `?`, W and R
```
```
    except (Unknown, OSError, UnicodeDecodeError) as exc:
```

The fallback starts when the script "is missing or prints `?`". Exit 2 prints a usage line on stderr and no `?`. An unexpected exception also prints no `?`: a planted `.meta.json` with `"spawnDepth":1` and a list as `parentAgentId` ended in a `TypeError` traceback at line 126, exit 1 (run for this review; no real log is known to look like this). The docstring promises exit 1 with one `? REASON` line for any unknown shape. In both cases the orchestrator has no rule for what to write.

**Recommendation:** Key the fallback on the exit code: "missing, or exits other than 0". Also check the type of `parentAgentId` at every depth.

#### 3. "Reads `?`" does not say which value, so a missing tool count can discard a good total

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:893`, `skills/dev-cycle/SKILL.md:1300`
**Move:** Nullability (8)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
the sum of W over the `7.` lines in this record, `N+` when one has a `+`, `N+?` when one reads `?`. Weighted counts each kind of
```
```
three finished loops of that size (step 7's `spent:` lines, leaving out one that reads `?`), or that none is logged yet, never a
```

W, TOOLS and MINUTES can each read `?`, and they now come from different sources. A line such as `STEM spent: 4.64M weighted (22.76M raw), 12 agents, ? tools, 40 min, small` has a good W. Read literally, step 8 leaves it out of the size examples and step 7 marks the day's total `N+?`. The daily rule had this ambiguity before the branch; the step 8 rule is new.

**Recommendation:** Write "whose W reads `?`" in both places. Step 8 could also say that a `+` is kept when it quotes a figure, as step 7 does.

#### 4. "Weighted" names a slightly different scale from the research doc

**Severity:** Informational
**Location:** `scripts/loop-spend.py:21-22`
**Move:** Check naming against the grain (2)
**Confidence:** High
**Legibility-target:** for-author

Precedent: cache writes weighted at 1.25 used in `docs/working/research-2026-11-11-cycle-token-cost.md:22-23`

**Evidence:**
```
input (WEIGHTS), the scale of docs/working/research-2026-11-11-cycle-token-cost.md
but with one-hour cache writes at 2. It compares loops on one model; it is no bill.
```

The research doc weights all cache writes at 1.25. The docstring states the difference, and it changed nothing in the four real loops run here: all had 0 one-hour writes. New figures from such loops can be compared with that doc's.

**Recommendation:** No change needed.

### What Looks Good

- Exit codes 0, 1 and 2, usage on stderr, and `--help` printing the docstring all match the sibling scripts. `route: code-fact-check`
- `? REASON` goes to stdout, where siblings send refusals to stderr. This suits its consumer: the skill copies the reason into the record, and `?` is already the record's sign for a value not known.
- The first output line maps directly onto the record line (`W weighted (R raw), AGENTS agents`), so the orchestrator copies and does not compute.
- The change of unit in `spent:` and `Spent today` breaks no saved data. No line of the old shape was found in `docs/working/cycles/` or `docs/working/*.md`, so step 8 will not mix the two scales. `route: code-fact-check`
- The fallback labels the notification's figure "last context N tokens" and keeps it out of totals, so the two measures cannot be confused.
- The pinned strings in `test/scripts/build-loop-orchestrator.bats` were updated with the skill text.

The record template's `7.` line does not name the spend figures. That is an earlier Won't-Fix, with no new evidence, so it is not raised.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A total with no `+` does not always mean a full count | Inconsistent | `scripts/loop-spend.py:17` | High |
| 2 | Step 7's fallback misses exit 2 and a crash | Minor | `skills/dev-cycle/SKILL.md:890` | High |
| 3 | "Reads `?`" does not say which value | Minor | `skills/dev-cycle/SKILL.md:893`, `:1300` | Medium |
| 4 | "Weighted" differs slightly from the research doc's scale | Informational | `scripts/loop-spend.py:21-22` | High |

### Overall Assessment

The change fits the repo's conventions for script names, arguments, exit codes and record lines, and it breaks no existing consumer. The main issue is the meaning of a plain total: the contract says it is complete, and the fact-check shows cases where it is not. Findings 2 and 3 are small wording gaps in the skill, plus one type check in the script. All can be fixed in place.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to the output path below, structured per the api-consistency-reviewer skill.
- Answered: yes, report saved at the given path
- Out of scope: whether the compaction figures themselves are right (taken from the fact-check, not re-run)
- Escalate: finding 1 shares its cause with the fact-check's escalation; treat them as one item
