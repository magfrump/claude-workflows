Commit: c0ea35f5

# API Consistency Review: fix/memory-review-hidden-text, pass 3

**Scope:** `main...HEAD`, limited to what the owner meets: printed lines, environment variables, store layout, the guide section and its two Troubleshooting rows
**Date:** 2026-12-29
**Based on:** `fcsum3.md` (its verdicts are used as they stand; quoted messages were not re-verified)

**Result:** nothing Breaking, nothing Inconsistent, 1 Minor, 1 Informational. Both are guide wording. Neither needs a launcher change or blocks landing.

## Baseline Conventions

- **Fatal launcher lines** start with `ERROR: ` and go to stderr. Examples are `cc-isolated.sh:364`, `:873` and `:1056`.
- **Memory review lines** start with `memory: ` in lower case. A refusal says what was found, and `memory_discard` then prints where the copy went (`:893`, `:905`, `:930`). On main, the shape refusal already goes to stdout and the "could not" lines to stderr.
- **Environment variables** are `CC_` plus the area: `CC_MEMORY_ROOT`, `CC_MEMORY_DIR`, `CC_MEMORY_ANSWER`.
- **Exit status** is 1 for a refused launch, 3 or 4 from the scan, otherwise Claude's own.
- **Guide Troubleshooting rows** quote the start of the message in backticks. They then give the cause and the fix, with a link when a section holds the detail.

## Name-Pattern Audit

The diff adds no flag, environment variable or function. It adds one message, two host-side file names and one guide anchor.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `memory: the tree is over … bytes or … files and folders, too big to review, or its size could not be read.` | message | `memory: the tree holds a symlink, …`, `memory: could not stage the tree; …` | `devcontainer-config/cc-isolated.sh:905,908` | Consistent: same prefix, subject and stream as the shape refusal |
| `git/index.<pid>` | store file | `git/index`, `discarded/<time>.<pid>` | `devcontainer-config/cc-isolated.sh:888` | Consistent: the same process-number suffix |
| `git/info/attributes` | store file | git's own fixed name | n/a: git defines it | Consistent |
| `#the-memory-review` | guide anchor | `#pushing-cc-push`, `#project-settings-the-first-open-check` | `guides/cc-isolated-usage.md` | Consistent: all three links resolve |

## Findings

### Breaking

None.

### Inconsistent

None.

### Minor

#### 1. The "could not prepare" row sends the owner to a line that this failure never prints

**Severity:** Minor
**Location:** `guides/cc-isolated-usage.md:1275`, with `:134-135`
**Move:** 3 (consumer contract, documentation drift)
**Confidence:** High
**Legibility-target:** for-author

The row ends: "[The memory review](#the-memory-review) says where the folder is." That section gives a path containing `<project-id>` and says "the id is on the launch's `Project:` line".

`memory_prepare` fails and returns at `cc-isolated.sh:1056`. The `Project:` line is printed later, at `:1117`, so the owner with this error does not have the id from this launch. `cc-isolated --list` prints ids only for registered projects, so it does not always help.

The line above the error usually holds the full path already. I ran three failures: a read-only project folder, a symlinked `git/`, and an unwritable `git/info`. Each named the path, for example `mkdir: cannot create directory ‘…/p2/tree’: Permission denied`.

**Recommendation:** in the row at `:1275`, replace

> The line above it says which. Fix that and launch again; [The memory review](#the-memory-review) says where the folder is.

with

> The line above it says which, and usually names the path. Fix that and launch again. This launch stops before its `Project:` line; if you need the folder's id, `printf %s "$(git rev-parse --show-toplevel)" \| sha256sum \| cut -c1-12` in the repo prints it, and [The memory review](#the-memory-review) says where the folder is.

A shorter form that also removes the mismatch:

> The line above it says which, and usually names the path. Fix that and launch again.

I recommend the shorter one. The command form assumes that the git toplevel is the path the launcher hashes, and I did not test it for a workspace reached through a symlink.

### Informational

#### 2. Ctrl-C is a cause of "could not stage the tree" that the guide does not list

**Severity:** Informational
**Location:** `guides/cc-isolated-usage.md:154-157`
**Move:** 4 (error consistency)
**Confidence:** Medium. The behaviour comes from the fact-check replicates (g1 claim 34, g2 claim 31, executed); I did not run it again.
**Legibility-target:** for-author

During the review after a session, Ctrl-C while `git add` is slow prints "could not stage the tree; discarding it." and discards the notes. The guide attributes that line only to git's own trouble. At the review before a session, Ctrl-C ends the launcher and leaves the notes for the next launch. An owner who interrupts a slow exit review would look for a bad file that does not exist. Nothing is lost, because the copy is in `discarded/`.

**Recommendation:** optional. Replace

> file, a path too long, an odd `.gitattributes`, a full disk). They are discarded in

with

> file, a path too long, an odd `.gitattributes`, a full disk), or you pressed Ctrl-C while it read them after a session. They are discarded in

## What Looks Good

- **An existing store keeps working, in both directions.** I made a store with main's launcher, kept a change with the new one, then reviewed it again with main's. Each step showed only the new change, and keep and discard behaved normally. The per-process index and the attributes file did not disturb the old launcher, which matches the plan's rollback claim.
- **Existing scripts keep working.** `CC_MEMORY_ROOT`, `XDG_STATE_HOME`, `CC_MEMORY_ANSWER` and `CC_MEMORY_DIR` keep their names and meanings. The question, its default, the "kept" and "discarded" lines and the exit statuses are unchanged.
- **The new behaviour difference is deliberate and documented.** An exported `CC_MEMORY_ANSWER=k` cannot keep a tree over the limit. It is discarded, as a tree with a symlink already was, and the guide says "without a question".
- **No new kind of host tool.** `timeout` is new to the launcher file, but `cc-first-open.sh:253`, which the launcher sources, already needs it.
- **The guide agrees with itself.** Step 7, the section and the Troubleshooting rows give the same order and the same names. The row for `memory:` covers every line with that prefix. "review did not finish" matches both the `ERROR:` form before a session and the `memory:` form after one.
- **The answers table matches the code.** `k`, `K` and `keep` keep, everything else discards, and the two no-terminal cases are right.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | The "could not prepare" row relies on a `Project:` line this failure never reaches | Minor | `guides/cc-isolated-usage.md:1275` | High |
| 2 | Ctrl-C is not listed as a cause of "could not stage the tree" | Informational | `guides/cc-isolated-usage.md:154` | Medium |

## Overall Assessment

The change is consistent with the launcher's conventions and with the rest of the guide. Existing stores and scripts keep working. Finding 1 is a one-sentence fix in the guide and finding 2 is optional; neither calls for another review pass.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format, where each finding has a severity, a location, the mismatch and exact replacement wording, and empty severities are stated plainly.
- **Answered:** messages, names, variables, store layout, the guide section and both Troubleshooting rows were checked against each other and the launcher. Compatibility with an existing store was run in both directions.
- **Out of scope:** the acknowledged items were not raised again (`guides/devcontainer-setup.md`, no guide entry for `CC_MEMORY_ANSWER`, empty folder names, writes after the answer). The comment at `devcontainer-config/devcontainer.json:76-77` also still lists "memory" among what the project volume holds. It is outside this diff and fits the same follow-up as `devcontainer-setup.md`.
- **Escalate:** nothing.
- **Decisions I made:** I rated finding 1 Minor because the line above the error named the path in all three failures I ran. I did not file the stdout/stderr split between refusals, since it is the same on main. A probe of a host without `timeout` failed in its own setup, so I draw no conclusion from it. Scratch files are only in my `api3` folder; the worktree is unchanged.

