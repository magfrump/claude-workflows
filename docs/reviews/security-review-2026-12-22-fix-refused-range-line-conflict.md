Commit: 9e19b98e

# Security Review: fix/refused-range-line-conflict (confirming pass)

**Scope:** `git diff main...HEAD` at 9e19b98e, `docs/reviews/` left out
**Date:** 2026-12-22
**Based on:** the Stage 1 code-fact-check summary (three replicates at 9e19b98e) in shared7.md

**Result:** no Critical, High, Medium or Low findings, and one Informational. I found no regression from pass 2's fixes.

## Trust Boundary Map

```
B1: [owner's range line in docs/human-author/answers-*] → [ANSWERS_FILE_AWK, then check_answer rows 23-26] → [keep / skip that approval(), ges_baseline and step 7 act on]
B2: [questions files at historical commit K]            → [entry_at, now three results]                     → ["does this line reach the entry?"]
B3: [git blame of the range line]                       → [line_commit]                                     → [K, or "no date"]
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: answers-file text on main | runtime-mutable, honest | Data only. UNTRUSTED as an approval unless the line is plain; a refused line can only refuse |
| S2: questions files at K | historical; may be malformed, a symlink or missing | UNTRUSTED as proof that an entry was absent, unless the file was read or is known to be missing |
| S3: git's exit status and output (blame, cat-file, ls-tree) | runtime | UNTRUSTED for availability; a failure must refuse |
| S4: entry ID given by the caller | request-time | Checked against `^Q-[0-9]+$` before use |

The owner's text decides whether an approval stands. The branch assumes that any reading it cannot settle has to refuse. In every failure I injected, it did.

## Findings

#### 1. A questions file missing from main at commit K counts as "entry not there", so an owner's `[2]` on a range line stays silent

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1566` (used at 1647 and 1664)
**Boundary:** B2
**Move:** 3 (error path), 11 (bypasses)
**Confidence:** High on the behaviour (executed); Low that it will happen again
**Legibility-target:** the maintainer of `check_answer`'s contract comment

**Evidence:** I committed `Q-1..2: [2]`, and separately `Q-1..2: [2] so`, while `questions.md` was absent from main. I then restored the file with Q-1 recorded as `[1]`. Old and new code both print `keep Q-1` for both lines.

This has happened once for real: main lacked both questions files between 1c9d1af00 and e7715d311, both dated 2026-09-18.

This is not a regression:
- The result is the contract's stated rule: `entry_at`'s header says "or missing from COMMIT".
- Pass 2's security review recorded the same case as by design.
- While the file is missing, every check refuses loudly with "no such entry". The silence starts only once the file is restored.

I rate it Informational rather than applying the Medium floor because the documented property is "in a questions file of K", and that property is not violated. The override log has no row for this case.

**Recommendation:** No code change is needed to land. If the comment is edited anyway, add one clause to row 26's known limits (line 1510 onward): "a questions file deleted at K and restored since counts as not holding the entry". Making this case return 2 would turn every range line older than the first archive file into a refusal, so I do not recommend that.

## Bypass candidates

All were run on old and new code in throwaway repos, except the four git-failure rows, which ran on new code only. The entry was recorded `[1]`.

| Input | New code | Old code |
|---|---|---|
| `[2]` with text under it, CRLF | skip | keep |
| `**[2]** no` (bold) | skip | keep |
| `- Q-1..Q-2: [3], shipped` | skip | keep |
| Ends swapped | skip | keep |
| Over 20 entries | skip | keep |
| Conflict markers and duplicate headings in `questions.md` at K, plain `[2]` | skip | keep |
| Gitlink at the file's path at K, plain `[2]` | skip | keep |
| `questions.md` has an open fence at K, entry held in the archive | skip (entry found) | keep |
| Entry added after K, archive unreadable at K | skip (cannot be told) | keep |
| Retraction edited on main, side branch with a new entry merged after | skip for the old entry, keep for the new one | keep for both |
| Entry closed from a range line, a later file has plain `[2]` | skip (row 17) | same skip |
| Own `[1]` line plus a refused `[2]` range line | skip (row 26 text) | skip (row 17 text) |
| `cat-file` fails at K | skip, says the file cannot be read | not run |
| `ls-tree` fails at K, entry readable | skip (entry found) | not run |
| Both fail at K | skip, says the file cannot be read | not run |
| Blame exits 0 with no output | skip, says there is no date | not run |
| Leading space, or `> ` before the range | keep | keep |
| Questions file missing at K | keep (finding 1) | keep |

The indented line is settled in the override log (2026-12-22, C12). The quoted line is the same kind of case: the reader takes no line with a prefix other than `- `. I do not raise either again.

## Untested bypass candidates

- A corrupt or partly missing object store at K. I simulated it with failing git commands, not with a damaged repository.
- A NUL byte or byte-order mark in a questions file at K.

## Endorsement Claims

**Endorsement claims resting on something I did not execute:** claims 4 and 5 below.

1. - **Claim:** In each case I ran where the reach of a plain or refused range line with another option could not be told, `check_answer` printed `skip`.
   **Location:** `scripts/lib/dev-cycle-read.sh:1561-1671`
   **Evidence:** executed
   **Verified:** duplicate headings, gitlink, unreadable archive, failed `cat-file`, `cat-file` and `ls-tree` both failing, and empty blame output. Test t23 also passed; it covers an open fence, a symlinked file and a symlinked directory.
   **Not verified:** a damaged object store.
   **route: code-fact-check**
2. - **Claim:** `--merge --approved` refuses an entry answered `[1]` when a later refused range line starts with `[2]`, and merges when that line starts with `[1]`.
   **Location:** `scripts/build-loop.sh:1990-2009`
   **Evidence:** executed
   **Verified:** test t24 passed at 9e19b98e, and I read `approval()` whole.
   **Not verified:** the same path with row 26's "cannot be read" wording. It has the same `skip ID: ` prefix.
   **route: code-fact-check**
3. - **Claim:** `--git-exec-baseline` writes no baseline for the corpus case of a refused range line with another option beside a recorded `[1]`.
   **Location:** `scripts/lib/git-exec-state.sh:130-158`
   **Evidence:** executed
   **Verified:** the corpus test passed at 9e19b98e.
   **Not verified:** the unreadable-file wording through this caller.
   **route: code-fact-check**
4. - **Claim:** Pass 2's fix leaves no fixture where the base prints a skip and this branch prints an answer.
   **Location:** `scripts/lib/dev-cycle-read.sh:1643-1672`
   **Evidence:** read-static for my part. The two of my fixtures where the base skips also skip here.
   **Verified:** I read the walk whole. With result 2, a line with the same option goes to `continue`, as it did on the base. The refused branch either returns a skip or sets the values the base set.
   **Not verified:** the 2,000+ random comparisons, which are the fact-check replicates' result and not mine.
   **route: code-fact-check**
5. - **Claim:** Setting `MAIN_SHA` inside `$(...)` in `entry_at` leaves the caller's value unchanged.
   **Location:** `scripts/lib/dev-cycle-read.sh:1566`
   **Evidence:** read-static
   **Verified:** the assignment is inside a command substitution, and `main_entry` writes only locals.
   **Not verified:** the value after the call; the fact-check replicates report running this.
   **route: code-fact-check**

## Primitive sweep

Primitive: git subprocess taking a revision, path or line

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `dev-cycle-read.sh:1564` `git cat-file blob "$1:$f"` | S3 (K) | K matches 40 or 64 hex digits (`line_commit`); path is constant | cleared |
| `dev-cycle-read.sh:1566` `main_entry` at K, `git ls-tree` | S3 (K) | same K; constant path; `--` before paths | cleared; missing file is finding 1 |
| `dev-cycle-read.sh:1663` `line_commit`, `git blame` | S1 (path), awk's line number | path passed `isanswers` and `main_file`; `--` before the path | cleared |
| `dev-cycle-read.sh:1370` `line_commit` in `answers_index` (unchanged) | S1 | same | cleared |

The ID reaches awk through `-v id=` only after the `^Q-[0-9]+$` check. The diff adds no `eval`, `sh -c` or other re-parsed string.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Questions file missing at K counts as "not there" | Informational | B2 | `scripts/lib/dev-cycle-read.sh:1566` | High (behaviour), Low (likelihood) |

## Overall Assessment

The change narrows what counts as an approval. The two Medium findings of pass 2 are closed: an unknown reach no longer backs a recorded answer (t23 covers the cited close), and a symlinked file or parent directory now gives "cannot be told". Git failures refuse and name what could not be read. Finding 1 is documented behaviour that main shares, and it does not block landing. There are no blocking findings within the code paths read and run. Claims 4 and 5 rest on the fact-check's execution, not mine.

The fact-check's three wording corrections (the stale override-log row on `git ls-tree` cost, the row 17 clause in the known limits, and the skill's "the owner clears it by" sentence) have no fail-open effect: in each case the reader still refuses.

## Goal-Alignment Note

- **Success criterion restated:** a security review in the skill's format, returned whole, with `Commit: 9e19b98e` as its first line and every finding carrying severity, file:line, evidence and a fix.
- **Answered:** the full branch, with the focus on silent approvals, failing closed, and regressions from pass 2's fixes. I compared old and new code over 17 fixtures, injected four git failures on new code, and ran the three tests t20, t23 and t24. All three passed.
- **Out of scope:** hostile authors (S1), new range shapes, the settled override-log rows, and performance.
- **Escalate:** nothing. Finding 1's one-clause comment is optional.

Probes ran under `timeout`, none is left running, and the checkout is unmodified. The fixtures remain under `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict/c3/`.
