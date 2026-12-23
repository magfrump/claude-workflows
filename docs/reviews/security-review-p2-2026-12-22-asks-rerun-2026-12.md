# Security Review: research/asks-rerun-2026-12

**Commit:** bbf646dc

**Scope:** `git diff main...HEAD -- docs/working/`, one file: `docs/working/research-2026-12-22-asks-rerun-2026-12.md`
**Date:** 2026-12-22
**Based on:** the fact-check summary in the brief (three runs). Its known items are not re-reported.
**User goal:** a trustworthy research doc that can land on main.

Disclosure: one repo-wide search for a quoted phrase printed one line each from this branch's fact-check report and its pass-1 security review, which I was told not to read. I opened neither file, and no finding rests on those lines.

**Bottom line:** no human gate is weakened and nothing private is newly disclosed. One Medium finding is worth fixing before landing: the drafted Q-482 path check prints `free` for every path when it is run in zsh, this harness's default shell, or from the wrong directory. Three Low findings follow.

## Trust Boundary Map

```
B1: [owner's words, questions files, digests] → [drafted Q-381 replacement, conditions 1-4] → [roadmap item, or decision 040's trigger read as answered]
B2: [brief text and cycle records' `8.` lines] → [drafted Q-482 test: floor + never globs]   → [watch fires, stays open, or closes clean]
B3: [finished branch]                          → [build-loop.sh gate: floor, never line, approval] → [main]   (unchanged by this diff)
B4: [private or session material]              → [this doc]                                    → [tracked repo]
```

```
S1: brief path, STEM and status letter — request-time    — agent-typed; trusted for a detection result, not used by the real gate
S2: scripts/lib/dev-cycle-read.sh      — runtime-mutable — sourced from the checkout; acceptable for an advisory watch, not a merge decision
S3: owner sentence (condition 1)       — request-time    — trusted as the owner's word only when quoted with file and line
S4: digest first line, git log output  — runtime-mutable — data for counting only
```

The diff is prose that an agent will follow. The real gate (B3) does not read it, so a misread here costs a wrong watch result, not a wrong merge.

## Findings

#### 1. The drafted `floor` command prints `free` when the library did not load

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md`, "For the dev cycle" item 2, line "How each path is checked"
**Boundary:** B2
**Move:** #3, check the error path
**Confidence:** High on the behaviour (executed). Medium on how often it will happen.

**Evidence:**
> `source scripts/lib/dev-cycle-read.sh; ROOT_REAL="$PWD"; resolve_main; if floor PATH STEM M; then echo "refused: $FLOOR_WHY"; else echo free; fi`

> `refused: walk` or `refused: case` means the check failed, not that the path is refused.

The steps are joined with `;`, and `floor` runs as an `if` condition. If the library is not loaded, `floor` is "command not found", which takes the `else` branch. I ran two cases:

| How it was run | Path | Result |
|---|---|---|
| zsh, checkout root | `scripts/questions.sh` (gate code) | `parse error near '|'`, `command not found: floor`, then **`free`** |
| bash, from `scripts/` | `hooks/foo.sh` | `No such file or directory`, `command not found: floor`, then **`free`**, exit 0 |
| bash, checkout root (as written) | `scripts/questions.sh` | `refused: gate` (correct) |

- The text does say "in `bash`", but the Bash tool's shell here is zsh, so pasting the line inline is an easy honest slip.
- The text names only `walk` and `case` as failed checks, so it does not tell the reader to distrust this `free`.
- The effect is a false firing. A correctly forced review brief is judged a slip, the Idea moves to Now, and the watch is spent. It does not let anything merge.

**Suggested fix:** make the shell explicit and stop on a failed load. I tested this form from zsh. It gave `free` for `hooks/foo.sh`, `refused: gate` for `scripts/questions.sh`, `refused: cycle` for `docs/dev-cycle.md`, and `check failed` from the wrong directory:

```
bash -c 'source scripts/lib/dev-cycle-read.sh && ROOT_REAL="$(pwd -P)" && resolve_main || { echo "check failed"; exit 1; }; if floor "$1" "$2" "$3"; then echo "refused: $FLOOR_WHY"; else echo free; fi' _ PATH STEM M
```

Then say that `check failed`, no output, or any error on stderr counts as a failed check, like `walk` and `case`. This form also passes the path as its own argument, as the repo's CLAUDE.md asks.

**Legibility-target:** the dev-cycle agent running step 3 on Q-482.

#### 2. A brief that says `review by choice:` but whose record line does not is seen by neither test

**Severity:** Low
**Location:** same file, item 2, line "Also counted"
**Boundary:** B2
**Move:** #5, invert the check (list what it does not cover)
**Confidence:** High on the gap. Low on likelihood: I found no past case.

**Evidence:**
> For one with `Policy: review` and no `review by choice:`, list the paths …

The existing test finds briefs by searching the records' `8.` lines for "review by choice". The new test skips any brief whose own text holds `review by choice:`. A brief with that sentence and a bad reason, recorded as `(review: …)`, escapes both. The watch could then close as clean, which is the failure this amendment exists to prevent.

**Suggested fix:** add: "For one that does hold `review by choice:`, judge its reason by the **Fires on** line, whatever the `8.` line says."

**Legibility-target:** the same agent, and whoever trusts the watch's closing count.

#### 3. "Every brief that an `8.` line in the window names" also takes in older briefs

**Severity:** Low
**Location:** same file, item 2, line "Also counted"
**Boundary:** B2
**Move:** #2, implicit assumption about the input
**Confidence:** Medium

**Evidence:**
> Open every brief that an `8.` line in the window names.

`8.` lines also list briefs that only hold slots. `docs/working/cycles/cycle-2026-12-15.md:863` reads "briefs: none; queue full (open briefs holding slots: … guard-taint-check-fail-closed, firewall-residual-gradle-front-end …)". Those two are the briefs of Q-490 and Q-491. A similar line inside the window would bring in a brief written before it, and could fire the watch on an old slip. The "Before the window" line shields only the two known ones.

**Suggested fix:** "Open every brief that an `8.` line in the window records as **written** in that iteration; a brief named only as holding a slot, waiting or not briefed does not count."

**Legibility-target:** the same agent.

#### 4. The test leaves out one thing that forces review: self-merge being off

**Severity:** Low
**Location:** same file, item 2, line "Reading it"
**Boundary:** B2
**Move:** #5
**Confidence:** High on the rule. Low on likelihood: `--settings` prints `policy self-merge set` today.

**Evidence:**
> every path free and matched by no glob: the brief fires this watch

Step 8 of `skills/dev-cycle/SKILL.md` allows `Policy: self-merge` "only when `--settings` prints `policy self-merge set`" and every path is off the floor and the never globs. `docs/dev-cycle.md` says a malformed never line turns self-merge off. If the owner turns it off, or a line breaks, every brief is correctly review, and this watch would fire on the first one with free paths.

**Suggested fix:** add: "A brief written while `scripts/build-loop.sh --settings` did not print `policy self-merge set` is forced, and does not count."

**Legibility-target:** the same agent.

## Endorsement Claims

- **Claim:** the drafted `floor` command, run in bash at the checkout root, separates refused paths from free ones.
  **Location:** "For the dev cycle", item 2
  **Evidence:** executed
  **Verified:** `scripts/questions.sh` gave `gate`; `skills/dev-cycle/SKILL.md` and `CLAUDE.md` gave `instr`; `docs/roadmap.md` gave `cycle`; `.gitignore` gave `dot`; `hooks/` and `devcontainer-config/` samples gave `free`. `workflows/pr-prep.md` gave `free`, so the instruction to match the never globs by eye is needed.
  **Not verified:** a run where the import walk fails and prints `refused: walk`.
- **Claim:** the doc's reading of `walk` and `case` as "could not tell" matches the code.
  **Location:** item 2 and appendix B
  **Evidence:** read-static
  **Verified:** `floor` and `truthwalk` in `scripts/lib/dev-cycle-read.sh` set those words on a failed walk or a failed lower-casing, and return "refused".
  **Not verified:** the body of `main_imports`, one call below.
- **Claim:** the replacement watch's N and M map to rows that `questions.sh counts` prints.
  **Location:** item 1, condition 3
  **Evidence:** executed
  **Verified:** runs for three windows gave N/M of 13/26, 16/27 and 3/14, as the doc states.
  **Not verified:** the other four windows.
- **Claim:** the replacement watch keeps Q-381's handling of a failed command (no line added, the record says why, retried).
  **Location:** item 1, "When it is read"
  **Evidence:** read-static
  **Verified:** compared with the closed Q-381 entry in `docs/working/watching.md`. Its hold on decision 040's trigger is also the same as before, and the doc covers the gap before filing: a later step 2 that finds no watch reads the trigger literally.
  **Not verified:** how step 2 of the skill words that record.
- **Claim:** the owner's quoted words on quota were already tracked in the repo.
  **Location:** section 3.4, "Why the gap"
  **Evidence:** executed
  **Verified:** "double usage with a free reset" is in `questions-archive.md`, `watching.md` and `cycle-2026-12-22.md`. A pattern search of the diff for home paths, email-like strings and tokens found nothing real.
  **Not verified:** the text of commit 6d147331, which the doc quotes; I did not open it.

### Primitive sweep

```
Primitive: shell `source` / command text an agent will run
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| Item 2, `source …; floor PATH STEM M` | S1, S2 | none on load failure | Finding 1 |
| Appendix B, `source` in bash, then `floor` | S1, S2 | says bash and the root; one-off | cleared: historical method, not a standing instruction |
| Appendix A, Python `subprocess.run([...])` | S4 | argv list, `check=True` | cleared: no shell, stops on error |
| Item 1, `git log -S'SENTENCE'` | S3 | none | already known (apostrophe), not re-reported |
| Item 1, other `git log`, `git show`, `counts` | S4 | "if a command fails, no line is added" | cleared |
```

## Untested bypass candidates

- A symlink or submodule path in a brief: `floor`'s header leaves these to its caller's file-mode rule, so the drafted check would print `free`. Not run; unlikely in a brief's path list.
- A path that is refused only because it sits below an imported `.md` name (`below`). Not run.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Path check prints `free` when the library did not load | Medium | B2 | item 2, "How each path is checked" | High |
| 2 | Brief labelled by choice, record not: seen by neither test | Low | B2 | item 2, "Also counted" | High (gap) |
| 3 | Older briefs named in `8.` lines are counted | Low | B2 | item 2, "Also counted" | Medium |
| 4 | Self-merge being off is not treated as forcing review | Low | B2 | item 2, "Reading it" | High (rule) |

## Overall Assessment

The merge gate is untouched, and the drafted texts loosen no approval. All four findings are in the Q-482 lines and can be fixed in place with wording. Finding 1 matters most, because its wrong answer looks like a normal result. The Q-381 replacement is sound on the points I checked. No other findings within the code paths read; the read-static claims above are still pending execution verification.

## Goal-Alignment Note

- **Success criterion restated:** a critique in the skill's format, returned whole, that helps this doc land on main as trustworthy.
- **Answered:** whether the watch texts weaken a human gate (no); fail open (the Q-482 check misreports on a load failure, Finding 1, and can miss a slip, Finding 2); use unsafe or misread commands (Finding 1); disclose anything private (nothing found); misstate what a gate enforces (the `floor` description matches the code; the forced-review test omits one condition, Finding 4).
- **Out of scope:** the known items in the brief; anything needing a hostile branch or loop (constraints S1); wording taste.
- **Escalate:** nothing to the owner.

I edited and committed nothing in the checkout. Scratch files are `f.sh` and `fix.sh` in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/sec2/`. No process of mine is still running.
