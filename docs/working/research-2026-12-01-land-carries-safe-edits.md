# Research: the land carries what it can prove safe, and d6 refuses the cycle's writers in the main checkout

Date: 2026-12-01
Brief: `docs/working/briefs/2026-12-01-land-carries-safe-edits.md` (read at e01e519c)
Branch: feat/land-carries-safe-edits
Upstream: `docs/working/research-2026-12-01-main-checkout-leftover-recovery.md` (its divergent design took Path A: options [C] restore what is provably reproducible, [E2] land past edits the merge leaves alone, and [B] refuse earlier in `d6.sh`). That decision is loaded here as given; this doc records only the implementation choices under it.

- Failure-pattern grep: one related entry, FP-109 (git checkout restores from the index, so commits survive a reset); keywords searched in `docs/failure-patterns.md`: main checkout, main worktree, dirty, tracked change, restore, fall-through, fell through, fast-forward. FP-109 bears on the restore: it uses `git checkout-index`, which writes the index's bytes, and is reached only when the index equals HEAD at that path, so the index's bytes are HEAD's.
- Failure-pattern skip: the fix(...) commits correct review findings in this branch's own new code before it lands (a hash checked too early, a guard that ignores GIT_* variables, an archive-file restore that lost entries, doc wording); no landed defect, so no library entry.

## What the code did (at e01e519c)

- `land` in `scripts/build-loop.sh` (shared by `--merge` and `--land-cycle`) ran `git status --porcelain=v1 -z --untracked-files=no` in the worktree W that has main checked out and refused on any output at all. `CHANGED` (path to A/M/D/T, from the merge's diff against main) is set by both callers before `land` runs.
- `d6.sh` ran any of its three scripts from wherever the caller stood.
- Scratch probe (git 2.39.5): `merge --ff-only` carries both unstaged and staged edits at paths it does not change, and refuses an unstaged edit at a path it changes even when the bytes already match (a staged one holding the landed bytes fast-forwards). `checkout-index -f -- PATH` writes the index's bytes back.

## Invariants kept

- Nothing is written before every edit is judged: `edits` runs before the merge commit is written; the restores run after the state gate's second pass, just before the move.
- Only bytes git can give back are overwritten: the landed blob (compared raw, `hash-object --no-filters`, in the gate's config-free repository), or what the sibling `questions.sh archive` writes from MAIN_SHA's three questions files, run on copies in GATE_TMP with all three `QUESTIONS_*` overrides set (never the checkout's defaults) and no stdin. Before any restore, each file is hashed again with `-w` (its bytes stay in the object store: on the landed-blob rule they are the merge tree's own blob; on the archive rule, a blob no ref reaches, until gc prunes it, findable with `git fsck --lost-found`), and a mismatch with the first hash refuses before any file in W is written (review passes 1 and 2, security findings 1 and 3).
- At a path the merge changes, staged (index differs from HEAD); anywhere, unmerged; a rename or copy whose source the merge changes (WHY names its destination); a symlink, a file below a symlinked or missing directory, or a deleted file at a changed path: refused, each path named.
- No entry is lost: `questions-archive.md` is restored by the archive rule only if `questions.md`, the file `questions.sh archive` moves entries out of (it only re-indexes `watching.md`), is restored or holds HEAD's bytes in W, judged by bytes, not by status (an index flag such as assume-unchanged hides the edit from status, and a rename lists it under its destination); otherwise the land refuses with its own message naming it, since the restored archive file would drop the entries the carried live file no longer holds (final reviews 1-3, security finding 1 each).
- The fast-forward is still the backstop: if git finds anything left to overwrite, it refuses as before.

## Design choices

One choice had three options: how to stop an archive-rule restore of `questions-archive.md` from losing entries when the edited `questions.md` is carried (final review, security finding 1).

| Option | Lines | Refuses the brief's main case (merge changes `questions.md`, archive file carried)? | Restores when the merge changes both files? |
|---|---|---|---|
| [1] All or nothing: any archive-rule restore needs every edited questions file restored | ~4 | yes (a stop the brief removes) | yes |
| [2] Only an archive-rule restore of `questions-archive.md` needs `questions.md` (the file entries move out of) restored or at HEAD's bytes | ~5 | no (entries sit in both files; nothing lost) | yes |
| [3] Drop `questions-archive.md` from the archive rule | 1 | no | no (refuses) |

Chose [2]: the loss comes only from restoring the file the entries move into; [1] re-adds the stop the brief removes and [3] refuses a cycle that archived on its own branch. The other choices had fewer than 3 viable options:

- Where the `restored PATH` lines print: right after the verdict line (`merged`/`refuse` for `--merge`; `landed`/`refuse HEAD` for `--land-cycle`), so the path and rubric lines keep their order; printed after a refusal too when a restore already happened (a later path's refused restore, a failed fast-forward or the check after it).
- How to restore: `checkout-index -f` from the index (equal to HEAD by the precondition) over `checkout HEAD --`, which also writes the index; both are one line, and the index write is not needed.
- A file deleted in W at a path the merge deletes (a killed fast-forward can leave one) is refused, not restored: the brief names bytes equal to a blob, and accepting absence adds a branch with its own tests for a case no record shows. A rarer residual than the brief's two.
- The file mode is not compared: an edit whose bytes match but whose executable bit differs is restored, losing only the bit. Stated as a residual.
- `d6.sh` refuses questions.sh and dev-cycle.sh, first among its new checks (after the image and `harden` checks), when any of the five variables build-loop.sh's `stray_vars` names is set, even empty, naming it (a stray one points git at another checkout: review pass 1, security finding 2; the same list and test as `stray_vars`: pass 2, API findings 1 and 2), then reads the git dir and the common dir with two hardened `rev-parse` calls and compares them with `-ef`, before the default-branch check, so a caller outside any repository gets its own refusal; a bare repository's git dir is the common dir, so it refuses there too (narrowing, as H2 allows).

## Constraint check

H1: both run from the image copy under `d6.sh`; the archive reproduction runs the image's `questions.sh`, the sibling of the running `build-loop.sh`. H2: the new failure paths have bats cases asserting their messages (unmatched edit, staged edit, unmerged path, bytes changed after the check, an archive-file restore that would lose entries, including through a rename or an assume-unchanged flag, main worktree, unreadable git dir, a GIT_* variable set); the reworded "git status failed or warned" refusal has none (the old combined message was asserted only through its tracked-change half, which no longer refuses), and these refusals share the tracked-edits message without a case of their own: a rename or copy whose source the merge changes, a symlink at a changed path, a file below a symlinked or missing directory, a deleted file at a changed path, and the AA and DD unmerged codes (only a `*U*` record is tested); the lose check's "questions.md is restored" arm was exercised only by a review probe (review passes 7 and 8: removing each check left the suites passing). H3: all hermetic bats in scratch repositories. S3: reuses `land`, `gate_git` and the image's own `questions.sh`. S8: see the line counts at the end of this doc (from `git diff --numstat`). One revert undoes it.

## Residuals

- A write to a restored file between its second hash and its `checkout-index` (a few git calls, one per restored file) would be lost; one before the second hash refuses.
- When the archive rule restores `questions.md` and the merge leaves `questions-archive.md` alone, the archive file is carried with the moved entries, so they sit in both files until the owner cleans up (`questions.sh check` reports duplicates; nothing is lost).
- If the owner stages a restored file between the status read and its `checkout-index`, the staged bytes are written instead of HEAD's and the fast-forward then refuses on them unless they are the landed bytes; nothing is lost, but the `restored` line overstates (final review, security finding 2).
- If `checkout-index` restores `questions-archive.md` and then fails on `questions.md` (a filesystem error), the land refuses with the moved entries in neither working file; the owner's bytes are in the `-w` blob and the `restored` line names the file (final review 2, security finding 2).
- An executable-bit change on a restored file is lost (bytes are kept in git).
- Reaches the cycle at the next image release.

## For the dev cycle

The skill needs one sentence in step 9's land (left out here on purpose: the one-decision-entries branch changes `skills/dev-cycle/SKILL.md`), to add with the pending skill-wording item:

> The land carries tracked edits in MAIN_WT at paths it does not change, and restores an unstaged edit at a path it changes when its bytes are the landed file's or `questions.sh archive`'s output from HEAD; quote each `restored PATH` line it prints in the final message. It still refuses, naming each path, for any other edit at a path it changes, an unmerged path anywhere, a rename whose source the merge changes, or an archive-file restore that would lose entries, which stays a stop.

When the cycle writes that sentence it also decides whether this refusal, which now names its paths, joins the `main-checkout-files` terminal entry the skill files for untracked files (review pass 1, API finding 5), and corrects step 9's clause that the land "refuses while it has tracked edits".

Lines changed (`git diff --numstat` from e01e519c, review fixes included): `scripts/build-loop.sh` +96/-12 (net +84, the gate's growth), `scripts/d6.sh` +15/-1, tests +80/-6.
