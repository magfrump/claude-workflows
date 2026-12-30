Commit: febb5ae9 (reviewed together with the complete draft at the end of `fcsum2b.md`)

# API Consistency Review: fix/memory-review-hidden-text, confirming pass 2

**Scope:** `git diff main...HEAD` plus the draft. Surface: the launcher's memory lines, environment variables, the store's layout, the guide section "The memory review" and its Troubleshooting row.
**Date:** 2026-12-29
**Based on:** `fcsum2b.md` (fact-check foundation) and pass 1's rubric in `shared2.md`
**Result:** 0 Breaking, 0 Inconsistent, 4 Minor, 2 Informational. All six fixes are guide wording. The launcher needs no change and stays at 1,187 lines.

### Baseline Conventions

- **Launcher lines.** Memory events start with `memory: `, and refusals to launch start with `ERROR: `. A refused tree gets a reason line, then `memory: changes discarded; the old tree is kept at …`.
- **Guide.** It quotes a searchable part of each line, says what happened, then what to do. The Troubleshooting table leads from the line on screen to the section.
- **Environment.** `CC_*` variables override defaults. `CC_MEMORY_ROOT` is documented; `CC_MEMORY_ANSWER` is not.
- **Exit statuses.** 1 is an error or a refused launch. This branch and the draft leave them unchanged.

### Name-Pattern Audit

There are no new flags, exit codes, environment variables or prompt answers.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `memory: the tree is over $limit bytes or $most files and folders, too big to review, or its size could not be read.` | message | `memory: the tree holds a symlink…`, `memory: this change is too long to show in full…` | `devcontainer-config/cc-isolated.sh:905,915` | Consistent. The guide, test and research doc in the draft quote the same words |
| `git/index.<pid>` | store file | `git/index` (main), `discarded/<time>.<pid>` | `devcontainer-config/cc-isolated.sh:889` | Consistent: same process-number suffix. The owner never handles it |
| `git/info/attributes` | store file | git's own layout | none — searched `devcontainer-config/` | git fixes the name |
| `### The memory review` | heading | `### The exit scan is a tripwire…` | `guides/cc-isolated-usage.md` | Consistent; the links at `:94` and `:1271` match the heading |

### Findings

#### 1. "review did not finish" does not name the new 30-second cause, or what to do next

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md`, bullet *"review did not finish"* (lines 157-161 at febb5ae9; the draft leaves it unchanged)
**Move:** 4, error consistency
**Confidence:** High
**Legibility-target:** for-author

The draft gives every git step 30 seconds, but the guide mentions that only for *"could not stage the tree"* and *"commit failed"*. A slow diff, `read-tree` or `checkout-index` ends in *"review did not finish"* instead. The draft's research doc says so: "any other step that is ended counts as a review that did not finish".

I ran the draft with a stand-in `mgit` that returned 124:
- **At the `--stat` step:** the review printed its heading, then returned 1.
- **At `checkout-index`:** it printed `memory: the discard did not finish; anything it moved is in …`. The next review then showed the kept note as deleted (`a.md | 1 -`). Answering `d` brought it back; `k` would have made the deletion the kept state.

The guide offers only the "empty memory" commands, although a second launch is often enough. It also does not warn about that deletion.

**Recommendation:** Replace the bullet with:

```
- *"review did not finish"*: a step failed or needed over 30 seconds. Before a
  session, Claude is not started: launch again first. If the line comes back, the
  message gives the commands that start again with an empty memory. After a
  session the exit scan still runs, and the next launch reviews what is then in the
  folder. If *"the discard did not finish"* stands above it, what was already moved
  is at the path that line prints, and the next review can show kept notes as
  deleted: answer `d` to get them back.
```

#### 2. The way out of an oversized kept state says "files", but folders now count

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md`, bullet *"the tree is over 500000 bytes or 5000 files and folders"*, last sentence (lines 149-151 at febb5ae9)
**Move:** 3, consumer contract
**Confidence:** High
**Legibility-target:** for-author

The draft changes the quoted line but keeps "delete files in `tree/` until it is under the limit". Folders now count, empty ones included. An owner with many small folders who deletes only the files leaves the folders counted, and the line comes back. With the draft, 2,600 folders holding one empty file each were refused.

**Recommendation:** Replace "delete files in `tree/` until it is under the limit, launch, and answer `k`." with:

"delete files and folders in `tree/` until it is under the limit, launch, and answer `k`."

#### 3. The draft no longer says plainly that a keep can end in a discard

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md`, bullet *"could not stage the tree"* or *"commit failed"* (draft text)
**Move:** 4, error consistency
**Confidence:** High
**Legibility-target:** for-author

The draft ends: "They are discarded in the same way; the second line can come after you answered `k`." This has two problems:
- "The second line" can be read as the second line on screen, which is `memory: changes discarded; …`.
- "Can come" is too weak. `commit failed` is printed only in the `k|K|keep)` branch (`cc-isolated.sh:926-931`), and *"could not stage"* always comes before the question.

**Recommendation:** Replace the bullet with:

```
- *"could not stage the tree"* or *"commit failed"*: git could not read or save the
  notes, warned about them, or needed over 30 seconds (an unreadable file, a path too
  long, an odd `.gitattributes`, a full disk). They are discarded in the same way.
  *"commit failed"* comes after you answered `k`: the notes were not kept.
```

#### 4. The store's own launch refusal is not in the Troubleshooting row

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md:1271`; messages at `devcontainer-config/cc-isolated.sh:873` and `:1056`
**Move:** 3, documentation coverage
**Confidence:** High
**Legibility-target:** for-author

The row covers `memory:` lines and `ERROR: the memory review did not finish`. It does not cover `ERROR: could not prepare the auto-memory store for …`, which also stops the launch, and no guide mentions it.

The line is on main already, but this branch makes it reachable for an existing store. `memory_prepare` now writes `git/info/attributes` at every launch and returns 1 if it cannot. I made `git/info` unwritable in a store that had worked, and `memory_prepare` returned 1. A full disk would do the same.

**Recommendation:** Replace the row with:

```
| A line that starts with `memory:`, or `ERROR: the memory review did not finish` | See [The memory review](#the-memory-review). |
| `ERROR: could not prepare the auto-memory store` | The launcher could not write to the project's memory folder on the host (a full disk, wrong permissions, or `git/` or `tree/` is a symlink); the line above it says which. Fix that and launch again. [The memory review](#the-memory-review) says where the folder is. |
```

#### 5. `CC_MEMORY_ANSWER` answers the question but is documented nowhere

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:916`; `guides/cc-isolated-usage.md`, answers table
**Move:** 3, consumer contract
**Confidence:** High
**Legibility-target:** for-author

The variable is on main already. When set, it is used before the terminal check, so "nothing, because there is no terminal" is not the whole rule for a script. If it is left exported as `k`, it also keeps every change without asking. I found no mention in `guides/`, `docs/decisions/`, `README.md` or the launcher's help header. If it is meant only for tests, leaving it out is a fair choice.

**Recommendation:** Optional. Add below the table: "A script can answer with `CC_MEMORY_ANSWER=k` or `=d`. Do not leave it exported: `k` keeps every change unasked."

#### 6. The refusal of `.GIT` in any letter case is not in the guide

**Severity:** Informational
**Location:** `guides/cc-isolated-usage.md`, bullet *"the tree holds a symlink, special file, .git or unlistable folder"*
**Move:** 3, documentation drift
**Confidence:** High
**Legibility-target:** for-author

The draft changes `-name .git` to `-iname .git`, so a note folder called `.GIT` or `.Git` is now refused on every host. The message prints the path in brackets, so the owner can see the cause. The launcher line needs no change.

**Recommendation:** Optional. Replace "the review cannot show what is behind these, so the notes are discarded in the same way." with "the review cannot show what is behind these (`.git` counts in any letter case; the line names the path), so the notes are discarded in the same way."

### What Looks Good

- **Matching words.** "files and folders" is the same in the launcher, guide, test and research doc of the draft. The guide quotes `500000` as printed, so a search finds it.
- **Existing stores keep working.** A store without `git/info` and with the old `git/index` was prepared without error by the draft, and its next review and keep worked. The old index file is ignored and removed once it is an hour old.
- **Existing scripts keep working.** `CC_MEMORY_ROOT`, `XDG_STATE_HOME`, `CC_MEMORY_DIR`, `CC_MEMORY_ANSWER`, the accepted answers and the exit statuses are unchanged. Two rare exceptions follow from the tighter rules: a kept state over the limit, or one holding a `.GIT` entry, is refused at each launch until trimmed. The guide covers the first.
- **A host without `timeout`** fails loudly. The review printed `env: ‘timeout’: No such file or directory` and returned 1, which stops a launch with the existing `ERROR:` line. `timeout` comes with the GNU coreutils the launcher already relies on (`mv -t`).
- **Pass 1's API findings** 1 to 5, 7 and 8 are fixed at febb5ae9. Finding 6 (`guides/devcontainer-setup.md`) is acknowledged as outside the brief's paths; I do not raise it again.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "did not finish" lacks the 30-second cause and the next step | Minor | guide, *"review did not finish"* | High |
| 2 | "delete files" should be "files and folders" | Minor | guide, *"the tree is over…"* | High |
| 3 | "the second line can come after…" is unclear and too weak | Minor | guide, *"could not stage…"* (draft) | High |
| 4 | `could not prepare the auto-memory store` has no row | Minor | `guides/cc-isolated-usage.md:1271` | High |
| 5 | `CC_MEMORY_ANSWER` is undocumented | Informational | `cc-isolated.sh:916`, guide table | High |
| 6 | `.git` in any letter case is not mentioned | Informational | guide, *"the tree holds…"* | High |

### Overall Assessment

The launcher's lines agree with each other and with their neighbours, and nothing an existing store or script relies on breaks, apart from the two rare refusals above. The remaining mismatches are in the guide, mostly where the draft's two new rules (30 seconds a step, folders counted) reached one bullet but not the next. Findings 1 to 4 are worth taking with the draft; 5 and 6 are optional. None of them lets unreviewed memory be kept.

### Goal-Alignment Note

- **Success criterion:** a report in the skill's format; each finding with a severity, a location, the mismatch and exact replacement wording; a plain statement where a severity has nothing.
- **Answered:** nothing at Breaking or Inconsistent, four Minor, two Informational, each with wording to paste. I checked the messages, variables, store layout, guide section and Troubleshooting row against the code, and ran the draft's functions on a scratch store.
- **Out of scope:** whether 30 seconds, 500,000 bytes and 5,000 entries are the right limits, and what else git does with session-written input. The real launch was not run, because it needs docker.
- **Escalate:** nothing.
- **Decisions I made:** I included finding 4 although its message is older, because this branch adds a new way for an existing store to reach it. I rated finding 5 Informational because the variable is on main and may be for tests only. The worktree is unchanged; my scratch files are only in the `api2` folder, and no process is left running.

