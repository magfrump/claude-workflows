# Security Review: research/asks-rerun-2026-12 (research doc, one file)

**Commit:** 4547453a

**Scope:** `git diff main...HEAD -- docs/working/`, i.e. `docs/working/research-2026-12-22-asks-rerun-2026-12.md`
**Date:** 2026-12-22
**Commit:** branch tip as checked out; main at 2468c24c
**Based on:** the fact-check summary in the brief (its four known items are not repeated here)

No HALT pattern matched.

## Trust Boundary Map

```
B1: [merge entry slug STEM-TIP]        → [appendix B block, read by the cycle] → [dated line in the second watch]
B2: [`build-loop.sh --settings` output] → [second watch's "forced" test]        → [slip counted or hidden]
B3: [dated lines over ten records]     → [second watch's "Closes unmet" rule]  → [Idea [16] stays parked]
B4: [owner's words, digests, questions] → [first watch's conditions 1-4]        → [roadmap research item]
B5: [finished branch]                  → [gate: approval / floor / never line] → [main]   (described, not changed)
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: STEM and TIP from an entry's heading | runtime | trusted for reporting; quoted as `"$1"`/`"$2"` wherever it reaches git |
| S2: branch paths from `git diff` | runtime | trusted for reporting; printed and compared, not evaluated |
| S3: `--settings` stdout | runtime | trusted when present; its absence is not evidence of anything |
| S4: owner text used as PIECE in `git log -S'…'` | runtime | trusted (single owner); the no-apostrophe rule keeps it one argument |

Nothing here changes a gate. B5 is only described. The watches can lead to a roadmap move or a research item, never a merge. The real risk is the second watch hiding what it exists to find (B1 to B3).

## Findings

#### 1. An incidental failure-pattern entry makes a needless review brief read as `forced`

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:441`
**Boundary:** B1
**Move:** 11 (enumerate bypasses), 3 (failure state)
**Confidence:** High on the mechanism, Medium on how often it will decide a verdict

**Evidence:**
> The entry is `forced` if a line says `refused:` with a word other than `review`, `walk` or `case`

- `docs/failure-patterns.md` gives `refused: record`, so any branch that adds an entry there reads as `forced`.
- The gate's rule pushes loops towards such an entry. A branch with `fix(...)` commits needs either a new FP-NNN entry or a `Failure-pattern skip: REASON` line in its research doc (`fp_gaps`, `scripts/build-loop.sh:1840-1893`).
- The loop prompt adds: "On a self-merge brief an entry ($FP_LIB is on the floor) sends the branch to the owner's review." So a self-merge loop can avoid the entry with the skip line, while a review loop has no reason to. That is the same argument the watch uses to discount `refused: review` lines.
- I ran appendix B on the window's merge entries. Four branches carry this line: Q-445, Q-452, Q-471, Q-477. A grep of those four briefs found no request for a failure-pattern entry.
- In all four, another path also forced the entry, so the doc's table is unaffected.
- The next Q-490 whose loop records one failure pattern would be logged `forced`, and the slip would go unseen.

**Suggested fix:** Extend the exemption: "`refused: record docs/failure-patterns.md` does not count unless the brief's own criteria ask for that entry, because a self-merge loop would have written the `Failure-pattern skip:` line." More generally, count a refused path only if the brief's criteria need it. That also covers incidental `refused: working` paths.
**Legibility-target:** the dev-cycle agent at step 3, deciding `forced` or not.

#### 2. A failed `--settings` call makes every entry `forced`

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:441`
**Boundary:** B2
**Move:** 3 (error path)
**Confidence:** High on the mechanism, Low on likelihood

**Evidence:**
> or if `scripts/build-loop.sh --settings` does not print `policy self-merge set`

- The test is on absence, so a command that errors satisfies it. Run outside a repository, the script printed only `Not inside a git repository` and exited 1. Read literally, that makes the entry `forced`.
- The script also prints `policy review unset: WHY` when the settings file is malformed or cannot be read. That also reads as `forced`.
- The block's own failures go to `cannot tell`, but this input's failures do not. The first watch handles this correctly (line 418: "If a command fails, no line is added").

**Suggested fix:** "`forced` if `--settings` prints `policy review set`; if it fails or prints `policy review unset`, the entry is `cannot tell`."
**Legibility-target:** the dev-cycle agent running the check.

#### 3. The second watch can close clean having seen nothing

**Severity:** Low
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:445`
**Boundary:** B3
**Move:** 3 (error path)
**Confidence:** High

**Evidence:**
> when ten cycle record files … are dated after the Opened date and none has fired it.

- Ten records with no merge entry, or with every entry `cannot tell`, close the watch as unmet.
- `cannot tell` is a normal result. Q-468 and Q-483 both printed `check failed` in my run, as the doc says they do.
- The closing line gives the counts, so the gap is visible. But line 285 treats a clean close as support for keeping [0], and line 297 parks [16] unless this watch fires within its ten records.

**Suggested fix:** Add: "If no entry was read as `forced`, `by choice` or `nothing forced`, or any is still `cannot tell`, the closing line says `not shown` rather than unmet." Or require a minimum number of readable entries before it closes.
**Legibility-target:** whoever later reads the closed watch as evidence that the bound works.

#### 4. `free` is slightly weaker than "the gate would have landed it"

**Severity:** Informational
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:390`
**Boundary:** B1, B5
**Move:** 5 (what does it not cover)
**Confidence:** High

**Evidence:**
> `free` means the gate's `floor` function does not refuse the path

- The sentence is accurate. But the gate also refuses changed symlinks and gitlinks on a self-merge. That is the caller's mode rule, not part of `floor` (`docs/dev-cycle.md` lists both under the floor).
- The block uses `--name-status`, so it cannot show file modes. A branch held back only by a symlink would read `nothing forced`. That error is a false alarm, not a hidden slip.

**Suggested fix (optional):** add "it does not see symlinks or gitlinks, which the gate also refuses".
**Legibility-target:** the agent about to act on a first `nothing forced`.

## Untested bypass candidates

- A path containing a tab, quote or newline, which git still quotes with `core.quotePath=false`. Not run; no such path appeared in the window.
- An import-walk failure on main giving `refused: walk` for otherwise free paths. The watch text sends this to `cannot tell`; I did not provoke it.
- An entry read long after filing, when the floor or never line has since changed. The block and `--settings` both use main at reading time. Not run.

Tested: wrong directory and unknown TIP each print `check failed` and exit 1. A wrong STEM makes the branch's own research doc `refused: working`, which reads as `forced`. Taking STEM from the slug as instructed avoids that.

## Endorsement Claims

- **Claim:** Appendix B's block reproduces section 3.5's path classes for the window's merge entries.
  **Location:** `…asks-rerun-2026-12.md:379-387`
  **Evidence:** executed
  **Verified:** extracted verbatim and run on every `merge-` entry from Q-441 to Q-491. The nine "no path rule" entries showed only `free` and `refused: review` lines, except Q-468, which printed `check failed` as documented.
  **Not verified:** entries filed after 2026-12-15.
  **route: code-fact-check**
- **Claim:** The block contains no command that writes to the repository, and it passes STEM and TIP as quoted arguments.
  **Location:** `…:379-387`
  **Evidence:** read-static
  **Verified:** the block's own lines, `floor` and `resolve_main`. `git status` was clean after the runs.
  **Not verified:** the full bodies of the import-walk helpers that `floor` calls.
- **Claim:** "An approval names one exact commit, and the gate merges a review brief only on it" matches the code.
  **Location:** `…:50`
  **Evidence:** read-static
  **Verified:** `approval` requires the heading to equal `merge-` or `merge-gate-` plus the stem and the tip's first 12 digits. The `merge` mode refuses a review brief without `--approved`.
  **Not verified:** the body of `land`, one call later.
- **Claim:** The first watch files research only, and its failed-command path adds no line and retries.
  **Location:** `…:418-427`
  **Evidence:** read-static
  **Verified:** the drafted text, compared with closed watch Q-381 and open watch Q-446.
  **Not verified:** its commands run against a future digest.

**Disclosure:** I saw no credentials or tokens in the doc. The owner's words it quotes are attributed to entries already tracked in this repo. Condition 1 lets a later agent quote an untracked file from `docs/human-author/` into a tracked one. Q-381 already allowed that, so it is not new here.

## Primitive sweep

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:380` `source scripts/lib/dev-cycle-read.sh` | the cycle's checkout | relative path; fails to `check failed` | cleared: advisory, gates nothing |
| `:381-384` `git rev-list`, `merge-base`, `rev-parse`, `diff` | S1 | quoted; empty output reads as `cannot tell` | cleared |
| `:409` `git log -S'PIECE'` | S4 | no-apostrophe rule | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Incidental failure-pattern entry reads as `forced` | Medium | B1 | `:441` | High / Medium |
| 2 | Failed `--settings` reads as `forced` | Medium | B2 | `:441` | High / Low |
| 3 | Watch can close clean on no evidence | Low | B3 | `:445` | High |
| 4 | `free` does not cover symlinks and gitlinks | Informational | B1, B5 | `:390` | High |

## Overall Assessment

No human gate is weakened, and I found no misstatement of what a gate enforces. The first watch and the appendix B block are sound within the paths read and run. The problems are in the second watch's drafted text: findings 1 to 3 each let it miss a slip or close quietly, and that is the job it was added for. All are wording fixes in lines 441 and 445. Fix finding 1 first, because ordinary loop behaviour triggers it. There are no other findings within the code paths read; endorsement claims are pending execution verification where marked.

## Goal-Alignment Note

- **Success criterion restated:** a critique in the skill's format, returned whole, for a research doc that can land on main.
- **Answered:** whether the watches weaken a gate or fail open (no gate weakened; the second watch fails open in three ways), whether the commands are unsafe or misread (block safe as run; `--settings` misread on failure), disclosure (nothing new), and gate statements (no misstatement found).
- **Out of scope:** hostile branches or loops (constraints S1), the four known fact-check items, the counts themselves, and the other review records, which I did not read.
- **Escalate:** nothing for the owner.

No repo files were changed and none of my processes are still running. Scratch files are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/sec3/`; the full block output is `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/sec3/out2.txt`.
