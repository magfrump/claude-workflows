Commit: 2a260b36

# API Consistency Review: fix/memory-review-hidden-text

**Scope:** `git diff main...HEAD`. Surface: the launcher's memory lines, exit statuses, accepted answers, the store's layout, and the guide section "The memory review".
**Date:** 2026-12-29
**Based on:** the fact-check at the end of `shared1c.md` (43 claims). Claims 30 and 35 are judged below.
**Result:** 0 Breaking, 0 Inconsistent, 6 Minor, 2 Informational. Every fix is in a guide. No launcher change is needed, so it stays at 1,187 lines.

### Baseline Conventions

- **Launcher lines.** Memory events start with `memory: `, and launch refusals start with `ERROR: `. An unvouchable tree gets a reason line, then `memory: changes discarded; the old tree is kept at …`. That reason line goes to stdout (`cc-isolated.sh:905`); failed steps go to stderr (`:892`, `:908`, `:930`).
- **Exit statuses.** 0 success, 1 error or refused launch, 2 usage, 3 scan finding, 4 scan incomplete.
- **Answers.** The sibling tools ask `[y/N]`. `cc-push.sh:574-577` and `install.sh:447-450` take `[yY]|[yY][eE][sS]`, and `cc-verify.sh:300` takes `^[yY]$`. Only the memory review asks `[k]eep / [d]iscard`. In all four, an unrecognised answer is the safe one.
- **Guide.** On-screen messages are looked up in the `## Troubleshooting` table (`guides/cc-isolated-usage.md:1260`), with the literal text in backticks. Host paths are given with their XDG or env override (`:389-391`).

### Name-Pattern Audit

There are no new flags, exit codes, environment variables or prompt answers.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `memory: the tree is over $limit bytes, too big to review, or its size could not be read.` | message | `memory: the tree holds a symlink…`, `memory: this change is too long to show in full…`, `%s is too large to read (%s bytes, over %s)…` | `devcontainer-config/cc-isolated.sh:905,915`, `cc-exit-scan.sh:268` | Consistent: same prefix, "the tree" as subject, stdout, same follow-up line |
| `### The memory review` (`#the-memory-review`) | guide heading | `### The exit scan is a tripwire (Q-069 [3], Q-076)`, `## Project settings: the first-open check` | `guides/cc-isolated-usage.md:277,494` | Consistent; the link at `:94` resolves |
| `git/info/attributes` | store file | git's own layout | none (git fixes the name; searched `devcontainer-config/`) | Not a free choice; host-only and rightly not in the guide |

### Findings

#### 1. The quoted "did not finish" message matches only one of its two forms (Claim 35)

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md:152-155`
**Move:** 4, error consistency
**Confidence:** High
**Legibility-target:** for-author

Claim 35 is confirmed. The guide quotes `*"the memory review did not finish"*` and then explains both cases. The launcher prints:
- Before a session, `cc-isolated.sh:1166`: `ERROR: the memory review did not finish; not starting Claude Code.`
- After a session, `:1172`: `memory: the review did not finish; the next launch reviews what is then in the folder.`

An owner who searches the guide for the second line finds nothing, although the bullet covers it. Both launcher lines follow their own prefix convention, so the guide is what should change.

**Recommendation:** Quote the part both share: `*"review did not finish"*: before a session, …`. Leave the launcher as it is.

#### 2. The answers table leaves out `K` and does not warn about `y` (Claim 30)

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md:129-130`
**Move:** 3, consumer contract
**Confidence:** High
**Legibility-target:** for-author

Claim 30 is confirmed. The table says `` | `k` or `keep` | `` and `| anything else, Enter included | discard`, while the code has `k|K|keep)` (`cc-isolated.sh:926`). So the table wrongly says `K` discards. I ran nine answers:
- Kept: `k`, `K`, `keep`.
- Discarded: `Keep`, `KEEP`, `y`, `yes`, and `k` with a space before or after it.

`y` is the one likely to catch the owner, because it means "go ahead" in all three sibling tools. The harm is small, since the discarded copy is moved aside.

**Recommendation:** Write the rows as `` `k`, `K` or `keep` `` and `` anything else, `y` and Enter included ``. Do not widen the accepted answers in this branch: the brief holds small-change behaviour fixed.

#### 3. The guide explains only half of the new message

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md:144-149`; message at `cc-isolated.sh:906`
**Move:** 4, error consistency
**Confidence:** High
**Legibility-target:** for-author

The line ends `too big to review, or its size could not be read.` The guide says only `the notes together are too big to review`. If `find` or `awk` failed, the owner is told to trim a small folder. If the cause persists, that advice never helps.

**Recommendation:** Add after the first sentence: "The same line appears when the size could not be read (`find` or `awk` failed on the host); if the notes are small, that is the cause, and trimming will not help."

#### 4. Other discard and failure lines have no entry

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md:138-155`
**Move:** 3, documentation coverage
**Confidence:** High
**Legibility-target:** for-author

The list is headed `**When the review is cut or refused:**`, but these lines are missing:
- `memory: could not stage the tree; discarding it.` (`cc-isolated.sh:908`). One file with mode 000 triggers it; I ran this.
- `memory: commit failed; discarding instead.` (`:930`). The owner answered `k` and still lost the notes from `tree/`.
- `memory: the discard did not finish; anything it moved is in …` (`:892`). It comes just before "did not finish".

The first two discard without honouring a keep, so the owner is likely to look them up.

**Recommendation:** Add one bullet: `*"could not stage the tree"* or *"commit failed"*: git could not read or save the notes (an unreadable file, a full disk), so they are discarded in the same way, even if you answered k. *"the discard did not finish"*: what it had moved is at the path it prints.`

#### 5. The Troubleshooting table does not lead to the new section

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md:1260-1281`
**Move:** 1, baseline conventions
**Confidence:** Medium
**Legibility-target:** for-author

The guide's place for "I have this message on screen" is the Troubleshooting table, for example `` | `PROBE FAIL (mods)` | … See [When the mod check fails](…) ``. That row shows the pattern of a short entry linking to a full section. No memory message has a row.

**Recommendation:** Add one row: `` | A line starting `memory:`, or `ERROR: the memory review did not finish` | See [The memory review](#the-memory-review). | ``

#### 6. The setup guide still says memory lives in the project's volume (Claim 38)

**Severity:** Minor
**Location:** `guides/devcontainer-setup.md:62-63` (outside the diff)
**Move:** 3, documentation drift
**Confidence:** High
**Legibility-target:** for-author

It says `Credentials` / `and memory persist in that project's own named volume`. This branch removed the same claim from the usage guide (`:267`), so the two guides now disagree. An owner following the setup guide would look for notes, or try to clear them, in the wrong place.

**Recommendation:** Change it to "Credentials persist in that project's own named volume" and add "saved memory is on the host, see [The memory review](cc-isolated-usage.md#the-memory-review)".

#### 7. The store path is given without its override

**Severity:** Informational
**Location:** `guides/cc-isolated-usage.md:133`
**Move:** 2, naming against the grain
**Confidence:** High
**Legibility-target:** for-author

Precedent: default path stated with its XDG variable and override, used in `guides/cc-isolated-usage.md:389-391`

The guide says `` Everything is in `~/.local/state/claude-devcontainer/memory/<project-id>/` ``. The code uses `${CC_MEMORY_ROOT:-${XDG_STATE_HOME:-$HOME/.local/state}/claude-devcontainer/memory}` (`cc-isolated.sh:849`). The cc-push section states both for its clone folder. It also does not say where to find `<project-id>`: `--list` shows registered projects only, but every launch prints `Project: … (id …`. The impact is low because the discard line prints the full path.

**Recommendation:** Add "(under `$XDG_STATE_HOME` if you set it, or `CC_MEMORY_ROOT`); the id is on the launch's `Project:` line".

#### 8. The keep row uses different words from the rest of the section

**Severity:** Informational
**Location:** `guides/cc-isolated-usage.md:129`
**Move:** 7, asymmetry
**Confidence:** Medium
**Legibility-target:** for-author

Keep is described as `what was staged for the review is committed to a git store on the host`. Discard goes back to `the last kept state`, a term the keep row never introduces. "Staged" is git vocabulary the owner does not need here.

**Recommendation:** "what the review covered becomes the last kept state (a commit in a git store on the host)". "Covered" stays true when the display was cut.

### What Looks Good

- The new refusal reuses the existing pattern: a reason line, then the discard line with the path.
- Exit statuses are unchanged. An oversized tree returns 0 from the review in both modes, so the launch or the exit scan goes on. An unfinished review before a session exits 1, which the guide's "a refused launch included" covers.
- The guide's way out of an oversized kept state works as written. I ran it: the line repeats on each review, deleting a file and answering `k` keeps, and the next review prints nothing.
- The guide quotes `1000000` without separators, as printed, so a search finds it.
- The layout described (`tree/`, `git/`, `discarded/<time>.<number>/`) matches the code.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "did not finish" quote matches one form of two (Claim 35) | Minor | `guides/cc-isolated-usage.md:152` | High |
| 2 | `K` left out, `y` not warned about (Claim 30) | Minor | `guides/cc-isolated-usage.md:129-130` | High |
| 3 | "or its size could not be read" not explained | Minor | `guides/cc-isolated-usage.md:144` | High |
| 4 | Three discard and failure lines have no entry | Minor | `guides/cc-isolated-usage.md:138-155` | High |
| 5 | No Troubleshooting row | Minor | `guides/cc-isolated-usage.md:1260` | Medium |
| 6 | Setup guide contradicts the usage guide (Claim 38) | Minor | `guides/devcontainer-setup.md:62-63` | High |
| 7 | Store path without its override | Informational | `guides/cc-isolated-usage.md:133` | High |
| 8 | Keep row wording | Informational | `guides/cc-isolated-usage.md:129` | Medium |

### Overall Assessment

The launcher side is consistent with its neighbours and breaks nothing the owner relies on. The gaps are in the guide as a lookup aid: one quote misses a printed form, one message is half explained, and three messages are absent. All can be fixed in place with small text edits. None of them leads to unreviewed memory being kept.

### Goal-Alignment Note

- **Success criterion:** a report in the skill's format in which each finding has a severity, a location, verbatim evidence and a concrete fix, with no launcher fix that adds lines.
- **Answered:** the new message and guide section were checked against the launcher's other messages, the rest of the guide, and `cc-push`, `cc-verify`, `install.sh` and `cc-exit-scan`. Claims 30 and 35 are both confirmed, both Minor, both fixed in the guide.
- **Out of scope:** whether the limit is right (Claim 11, performance) and the shared-index window (Claim 2, security). The full launcher was not run, because it needs docker; I sourced its functions and ran the review on a scratch store.
- **Escalate:** nothing.
- **Decisions I made:** I included Finding 6 although its file is outside the diff, because this branch corrected the same sentence in the sibling guide. I did not propose accepting `y` or `Keep`, because that would change behaviour the brief holds fixed. The worktree is unchanged; scratch files are only in my `api` folder.

