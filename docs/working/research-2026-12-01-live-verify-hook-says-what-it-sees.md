# Research: the live-verify hook and its guides say which commits it sees

- **Goal**: The header of `hooks/live-verify-gate.sh` and the two guides that describe it say which commits the hook checks and which it does not. No behaviour change.
- **Project state**: comments and guide prose only · step (a) of the roadmap's Next 2 under the owner's answer to Q-379 ([1], "leave it, say so, watch") · not blocked (cite: docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md)
- **Task status**: complete (review loop at its cap, conditional pass with five wording ambers acknowledged)

Words used here. The **hook** is `hooks/live-verify-gate.sh`, the PreToolUse hook that refuses a `git commit` changing a gated file (an enforcement file or host tool under `devcontainer-config/`) unless the message carries `Live-verified:` or `Host-tool-tested:`. **Q-379** is the owner question that asked what to do about the commits it does not see; **Q-387** is the dev cycle's watch that runs `scripts/live-verify-trailer-scan.sh` each cycle.

## What I read (at a54d6b0e)

- `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md`, all of it. Its section 2 and the tests pin: with the hook outside DIR, `git -C DIR commit` and `cd DIR && git commit` are not seen (exit 0 from a non-repository, the other repository's index judged from a second repository); `git -C SUBDIR commit` and `cd SUBDIR && git commit` inside the hook's repository are seen. Its section 5 probed, with the hook in the right directory, more unseen forms: `git add F && git commit`, `git -c K=V commit`, and others.
- `hooks/live-verify-gate.sh`: the header (lines 1 to 51) said what it enforces and where it reads `-F` files, but not which commits it never sees.
- `test/hooks/live-verify-gate.bats`, the last section (`KNOWN GAP` cases, the four controls, the case "not a gap: a commit made from a subdirectory…"). Other suites naming the hook (`test/scripts/live-verify-trailer-scan.bats`, `test/hooks/hermetic-git.bats`, `test/link-claude-home-wiring.bats`) do not pin the forms.
- `guides/devcontainer-setup.md` ("Repo half — the trailer" and the paragraph after it, which already said "a commit made from another directory, for one") and `guides/cc-isolated-usage.md` (the "repo-side half of the same gate" paragraph, which said nothing about it).
- Watch Q-387 in `docs/working/watching.md`; `docs/constraints.md`.

## Design choices (none has 3+ viable options)

- Where the header text goes: a new `WHICH COMMITS IT SEES` paragraph right after "Message sources checked" (the brief's lines 40 to 51), not a row in the Behavior list, which lists exit codes by input and has no room for "which index".
- What it lists: the tested forms, named as tested, stated in terms of the worktree (the hook reads one index, so a linked worktree nested below the hook's directory, the build-loop layout, is not seen); then, as probed and not tested, an open-ended "among others" list of the commonest misses from the right worktree (stage-and-commit in one call, paths named on the commit, a trailer's name anywhere in the command, `git -c K=V commit`), with a pointer to the research doc's section 5 for the rest (S3: no full restatement). Review pass 1 found the first version's "Seen" list read as categorical.
- The guides: a sentence or two each, naming the one gap that covers loop commits, saying that some commits from the right place are missed too, and linking the hook's header rather than restating its lists (S3, as the brief asks). Both state the rule with no condition: the hook is a backstop, write the trailer on every commit that changes a gated file.
- No `CLAUDE.md` change (brief criterion 4; see For the dev cycle).

## Gotchas

- Failure-pattern grep: no matches found (`grep -inE 'live-verify|trailer|hook.*(cwd|directory)|git -C' docs/failure-patterns.md`).
- The scan suite pins a digest of the hook's code lines, so an edit to the hook turns it red unless it touches only comment lines, blank lines or the two pattern values (`enforcement=` and `host_tools=`), which the digest ignores.

## Verification

- Comment-only check: `git diff -U0 a54d6b0e -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'` prints nothing: every added or removed line in the hook starts with `#`. No changed file is one the hook gates (its two patterns cover only `devcontainer-config/` paths; the hook itself and the guides are not gated), so no trailer is needed. The comment-only check shows the edit cannot move `test/scripts/live-verify-trailer-scan.bats`'s digest of the hook (taken over its non-comment, non-blank lines, with the two pattern values blanked).
- `bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats test/hooks/hermetic-git.bats test/link-claude-home-wiring.bats`: 89 ok, 0 failures (the scan suite's digest case passes, so the code is unchanged).
- `scripts/hermeticity-lint --root .`: exit 0.
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So I rely on `scripts/run-tests.sh` plus the lint, as the brief says.
- `scripts/health-check.sh` and `scripts/run-tests.sh`: see "Final test gate" below.

## Final test gate

Run at d5070e26 (after review pass 2; later commits change only this doc and review records), each to a file, with no probe running:

- `scripts/run-tests.sh --jobs 4`: exit 0, 3074 ok, 0 not ok (two report-dependent suites not run, as the runner reports when no generated reports exist).
- `bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats`: exit 0 (the scan suite's "the hook's code is the code the scan was written against" passes).
- `scripts/hermeticity-lint --root .`: exit 0.
- `scripts/health-check.sh`: exit 0, "All checks passed.". During the full test run, `test/scripts/health-check.bats` waited several minutes on the shared lock `/workspace/.git/health-check.lock` while another checkout's health check held it, then passed.

## For the dev cycle

- The header and both guides now say which commits the hook sees; the watch Q-387 is named in the header as the after-the-fact check.
- **`CLAUDE.md` reads wrong after this, mildly.** Its sentence "`hooks/live-verify-gate.sh` refuses the commit otherwise" is true only for commits the hook sees, and build-loop commits are not among them. Suggested wording, for the owner: "`hooks/live-verify-gate.sh` refuses such a commit when it sees it; it does not see one made from another directory (its header says which), so write the trailer either way (log rows 45, 61, 71)."
- **Fixed in passing:** `guides/cc-isolated-usage.md`'s sentence on host-only tools named three; the hook gates four, with `cc-verify.sh` (added 2026-10-20). It sits in the paragraph this change edits and now tells readers to write the trailer themselves, so the review asked for the one-word fix here.
- **Pre-existing comment fixed:** the hook's comment above its commit pattern said it accepts `-c` options; `git -c KEY=VALUE commit` is not matched. Comment line only.
- **Follow-up wording, left open by the review loop's cap** (three review iterations used; the final confirming pass found no Incorrect or Stale claim, five Mostly accurate ones; rubric `docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md`, rows A7 to A11). For the next brief that edits the hook's header, comment lines only:
  - "the full list is section 5" → "section 5 and the bypass-family table" (more misses are only in the table: `GIT_INDEX_FILE=`, `git rm F && git commit`, `git commit -i/-o PATH`, merges and cherry-picks);
  - "the KNOWN GAP cases … pin the first two" → "pin the no-repository and other-repository cases; the other-worktree case is probed, not tested";
  - the pattern comment's example `-cKEY=VALUE` (matched, but git rejects the spelling) → `-p`;
  - "reads the index" (header and both guides) could add "plus, with `-a`, that worktree's unstaged tracked changes";
  - this doc's Gotchas line "any non-comment edit to the hook turns it red" is loose: the digest also ignores blank lines and the two pattern values.
