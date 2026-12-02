# Research: a script that counts re-asks of approved branches in any repo

Brief: `docs/working/briefs/2026-12-02-approval-reask-scan.md` (at 4ede9fb3). Policy: self-merge. Branch: `feat/approval-reask-scan`. Paths: `scripts/approval-reask-scan.sh`, `test/scripts/approval-reask-scan.bats`, `guides/approval-reask-scan.md`, this doc, the brief's Status line.

Workflow: research-plan-implement (no plan gate), then pr-prep's Step 0 (failure-pattern advisory) and its review-fix loop.

Failure-pattern grep: `identity-by-value` (FP-161: the scan compares deltas by content, as D6 does on purpose, so it reports what a carry keyed on content would do, nothing more), `repo-local` and `textconv` (FP-188: a hardened git call still honoured repo-local config; every diff and merge-tree here runs in a private git dir with no config but the object format with `--no-textconv --no-ext-diff`), `read-only`, `merge-tree`, `alternate` (no entry).

Failure-pattern skip: the fix commits are review findings on new, unmerged code (a comment, the file mode, two lib caches lost in a subshell, message wording), none a bug that shipped or a reusable diagnosis.

## 1. What exists (criterion 1)

Read at 4ede9fb3.

- **The design pass** (`docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md`). Section 2 lists the five re-asks, found by searching the archive for "approved … earlier tip": Q-354 (after Q-344), Q-361 (Q-349), Q-375 (Q-373), Q-390 (Q-385), Q-394 (Q-389). Section 3 defines D6: the `-U0 --no-renames --binary` diff from each tip's merge base with M, `index` lines dropped and each whole hunk header reduced to `@@`, compared byte for byte, the loop's research doc exempt when it only gains lines. Sections 4 to 6 add the carry's refusals used here: T1 an ancestor of T2, one merge base each, no conflicted path the self-merge floor refuses, no appended `Failure-pattern grep:`/`skip:` line.
- **Merge entries** (`skills/dev-cycle/SKILL.md` step 7): headings `merge-STEM-SHA12` and `merge-gate-STEM-SHA12`, the full tip on a `TIP:` line. Older entries (Q-241) carry an 8-hex prefix and no `TIP:` line; the scan falls back to the heading's prefix.
- **Parsers today**: `scripts/lib/dev-cycle-read.sh` has `check_answer` (the gate's answer rule: the entry's own line through `ANSWER_AWK`/`OPTION_AWK`, plus the owner's answers files under `docs/human-author/`, read from the default branch's commit), `FENCE_AWK` (refuses CR, NUL, BOM, odd fences), `main_entry`, `git_harden`, `resolve_main` and `floor`. `scripts/questions.sh` reads the same grammar for `check`/`index`; nothing in either parses a merge entry's stem, SHA or `TIP:` line or pairs entries (`questions.sh`'s ask counter only classes `merge-*` slugs), so the scan has one small awk of its own (`ENTRY_AWK`, run after `FENCE_AWK`) for heading, `Opened:` and `TIP:`; the answer is the lib's.
- **The gate's merge** (`scripts/build-loop.sh` `gate_repo`, `gate_merge`, `UNION_LOGS=(docs/reviews/override-log.md)`): merge-tree in a config-less git dir from an empty directory, union-merging only `UNION_LOGS`.
- **`docs/constraints.md`**: H2 (fail closed, name the gap), H3 (hermetic tests), S3 (reuse), S8 (size, bash), applied below.

## 2. Design choices

No choice here had three or more viable options that differed on a constraint; each is Path A or a one-line note.

- **Answer rule**: the lib's `check_answer`, not a second parser (S3). An answer it cannot read prints `cannot-tell` rather than being skipped (H2).
- **Floor**: the lib's `floor`, called per conflicted path with the stem and status `M` (the gate passes each path's diff-tree letter, which differs only for a review file the brief itself adds); the alternatives (its path rules without the import walk, or a list in the script) would drift from the gate (S3). Its limit: it judges today's default branch, not the one at the re-ask, and its import walk reads the checkout; a failed walk prints `cannot-tell`.
- **Union list**: read from the `UNION_LOGS=(...)` line of `build-loop.sh` beside the script, so unit A of the design pass (adding `docs/failure-patterns.md`) moves Q-361 from `union-able` to `union-log` with no edit here; no such line exits 1.
- **Which M** (the design doc does not say which main its probe used): the default branch's commit last merged into T2, the second parent of the newest merge on T2's first-parent line after T1. With the first merge instead, Q-354 (two merges of main) would compare main's later changes as the branch's and read `code-changed`. M must be on today's default branch, else `cannot-tell`.
- **Pairs**: consecutive entries of one stem in Q-number order; `merge-` and `merge-gate-` headings share a stem (Q-344/Q-354 are both `merge-gate-`). An entry answered `[3]` breaks the chain (Q-380 then Q-383, Q-400 then Q-404 are not re-asks).
- **Read-only**: every diff and merge-tree runs in a temp git dir with no config but the object format, no attributes, an empty work directory, and `objects/info/alternates` pointing at the repo's store, so merge-tree's new trees and blobs land in the temp dir; an object the repo already has is freshened in place (git updates the loose file's or pack's mtime, no content), the one trace a scan leaves. Lib reads run under `git_harden` (no hooks, user or system config, transport; `GIT_OPTIONAL_LOCKS=0`), with `GIT_PAGER=cat`. A bats case compares a listing, mtimes and checksums of `.git` before and after; its fixture re-creates no existing object, so it does not see the freshening (pass-3 fact-check, by probe).
- **A `merge-` heading that does not parse** prints `Q-NNN - - - cannot-tell: heading not read as merge-STEM-SHA` and ends every chain whose stem it could belong to, so an unread `[2]` never lets the next entry pair with an older approval (security review, finding 1).
- **`code-changed` with a reason**: the class word is the brief's; a short reason follows a colon (delta differs, research doc lost lines, changed mode, gained a `Failure-pattern` line), as `cannot-tell` carries one. The count keys on the word before the colon.
- **The guide** (criterion 5): not written. `test/guide-index-sync.bats` (in the health check) fails for any `guides/*.md` not linked from `guides/README.md`, and that file is not on the brief's Paths: line, so adding the guide fails criterion 7 and adding the link fails the gate. The usage, the classes and how to run it from another checkout are in the script's header (`--help` prints it). Tentative pick, question in section 5.

## 3. Reproduction on this repo (criterion 3)

`scripts/approval-reask-scan.sh --since 2026-11-20` at 4ede9fb3:

```
Q-344 Q-354 47210f4b… 8a4df684… floor-path
Q-349 Q-361 0df118cd… 82c11016… union-able
Q-373 Q-375 fcc19d63… 2798b011… code-changed: the change against main differs
Q-385 Q-390 e062a15b… 2a70f7b0… code-changed: the change against main differs
Q-389 Q-394 d396a36f… b63d515e… union-log
counts: code-changed=2 union-log=1 union-able=1 floor-path=1 would-carry=0 cannot-tell=0
```

The same five, in the classes the brief's motive gives them, none differing. With no `--since`, three older re-asks appear, all `code-changed`: Q-231/Q-233, Q-244/Q-248, Q-243/Q-249 (2026-10-29 to 2026-11-01). About 1 to 3 s here now, by load (5 s before the fix); before review the answer check rebuilt the lib's answers-file index for every pair (81% of a run), now built once (perf finding 1). Tips are abridged above; the script prints full ids.

## 4. Verification

- `test/scripts/approval-reask-scan.bats`, written before the script was run against it: each class (would-carry, code-changed for a code commit and for an appended `Failure-pattern` line, union-log, union-able, floor-path for an instruction file and for gate code), an answer `[3]` (no line), a merge heading with no SHA (named, ending its stem's chain), a missing tip and a `TIP:` line that does not extend the heading's SHA (`cannot-tell`, naming the id looked up), an unreal `Opened:` date under `--since` (`cannot-tell`), no merge entries (zero counts, exit 0), a missing and a fence-refused questions file (non-zero naming it; the script exits 1), `--since`, the read-only check, bad usage.
- `scripts/confine-tests.sh --probe` exits 3, first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the suite runs through `scripts/run-tests.sh` plus the hermeticity lint. The suite spawns no network binary.
- `shellcheck` clean; `scripts/hermeticity-lint --root .` passes; the health check's result is in section 6.
- Size: script and tests 391 changed lines outside `docs/` at the first review, under the ~400 cap (log row 62); about 480 after the review's fixes (three passes), within the review-fix loop's ~800 re-check.

## 5. Question for the owner (tentative pick)

The brief asks for a guide at `guides/approval-reask-scan.md`, but a guide there must also be linked from `guides/README.md` (a test in the health check enforces it), and that file is not on this brief's Paths: line, so this branch could land neither. Pick: the script's own header carries the usage, the classes and how to run it from another checkout (`approval-reask-scan.sh --help`); no guide file. Tiebreaker: criterion 7 (health check passes) and the gate's Paths: rule are checks, criterion 5's file is prose already present in the header.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] header only** (pick) | `--help` is the guide | nothing | you look in the script, not guides/ |
| **[2] follow-up guide** | a small brief adds the guide and its README link | one more self-merge unit | none |

## 6. For the dev cycle

- Ready for self-merge: new files only, each on the brief's Paths: line or its own review (`docs/reviews/code-review-rubric-2026-12-02-approval-reask-scan.md`, which the gate's own-file rule admits), none on the self-merge floor.
- Health check: `scripts/health-check.sh` printed "All checks passed." (exit 0) at 3a663e0c and at 7ae1d1fc, the last code change; the run at the final change is in the marker commit.
- Review: four passes of `/code-review`, the last full-branch at k=3 clean (rubric `docs/reviews/code-review-rubric-2026-12-02-approval-reask-scan.md`, loop closed at 3fe73814). Accepted residues there: C9, C12, C13, C19, C20 and the mtime freshening.
- Watch Q-413 can run `scripts/approval-reask-scan.sh --since DATE` here instead of the hand count; after unit A (the failure-pattern list joining `UNION_LOGS`) a Q-361-shaped pair reads `union-log`.
- One owner question (section 5), with [1] as the interim.
