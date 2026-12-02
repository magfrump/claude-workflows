# Research: the live-verify hook and its guides say which commits it sees

- **Goal**: The header of `hooks/live-verify-gate.sh` and the two guides that describe it say which commits the hook checks and which it does not. No behaviour change.
- **Project state**: comments and guide prose only · step (a) of the roadmap's Next 2 under the owner's answer to Q-379 ([1], "leave it, say so, watch") · not blocked (cite: docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md)
- **Task status**: complete

Words used here. The **hook** is `hooks/live-verify-gate.sh`, the PreToolUse hook that refuses a `git commit` changing a gated file (an enforcement file or host tool under `devcontainer-config/`) unless the message carries `Live-verified:` or `Host-tool-tested:`. **Q-379** is the owner question that asked what to do about the commits it does not see; **Q-387** is the dev cycle's watch that runs `scripts/live-verify-trailer-scan.sh` each cycle.

## What I read (at a54d6b0e)

- `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md`, all of it. Its section 2 and the tests pin: with the hook outside DIR, `git -C DIR commit` and `cd DIR && git commit` are not seen (exit 0 from a non-repository, the other repository's index judged from a second repository); `git -C SUBDIR commit` and `cd SUBDIR && git commit` inside the hook's repository are seen. Its section 5 probed, with the hook in the right directory, more unseen forms: `git add F && git commit`, `git -c K=V commit`, and others.
- `hooks/live-verify-gate.sh`: the header (lines 1 to 51) said what it enforces and where it reads `-F` files, but not which commits it never sees.
- `test/hooks/live-verify-gate.bats`, the last section (`KNOWN GAP` cases, the four controls, the case "not a gap: a commit made from a subdirectory…"). Other suites naming the hook (`test/scripts/live-verify-trailer-scan.bats`, `test/hooks/hermetic-git.bats`, `test/link-claude-home-wiring.bats`) do not pin the forms.
- `guides/devcontainer-setup.md` ("Repo half — the trailer" and the paragraph after it, which already said "a commit made from another directory, for one") and `guides/cc-isolated-usage.md` (the "repo-side half of the same gate" paragraph, which said nothing about it).
- Watch Q-387 in `docs/working/watching.md`; `docs/constraints.md`.

## Design choices (none has 3+ viable options)

- Where the header text goes: a new `WHICH COMMITS IT SEES` paragraph right after "Message sources checked" (the brief's lines 40 to 51), not a row in the Behavior list, which lists exit codes by input and has no room for "which index".
- What it lists: the tested forms, named as tested, and the two section-5 forms that matter most (stage-and-commit in one call, `git -c K=V commit`, the orchestrator's spelling), named as probed, not tested, with a pointer to the research doc for the rest (S3: no full restatement).
- The guides: one or two sentences each, naming the one gap that covers loop commits and pointing at the header by its paragraph name rather than restating its lists (S3, as the brief asks). Both add "write the trailer yourself", which is the practical consequence.
- No `CLAUDE.md` change (brief criterion 4; see For the dev cycle).

## Gotchas

- Failure-pattern grep: no matches found (`grep -inE 'live-verify|trailer|hook.*(cwd|directory)|git -C' docs/failure-patterns.md`).
- The scan suite pins a digest of the hook's code lines, so any non-comment edit to the hook turns it red.

## Verification

- Comment-only check: `git diff -U0 -- hooks/ | rg '^[+-]' | rg -v '^(\+\+\+|---) ' | rg -v '^[+-]#'` prints nothing: every added line in the hook starts with `#`. By the hook's own rule (the Q-009 narrowing) such a change needs no trailer; no other gated file changed (the guides are not gated).
- `bats test/hooks/live-verify-gate.bats test/scripts/live-verify-trailer-scan.bats test/hooks/hermetic-git.bats test/link-claude-home-wiring.bats`: 89 ok, 0 failures (the scan suite's digest case passes, so the code is unchanged).
- `scripts/hermeticity-lint --root .`: exit 0.
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So I rely on `scripts/run-tests.sh` plus the lint, as the brief says.
- `scripts/health-check.sh` and `scripts/run-tests.sh`: results in the review rubric's pass notes below.

## For the dev cycle

- The header and both guides now say which commits the hook sees; the watch Q-387 is named in the header as the after-the-fact check.
- **`CLAUDE.md` reads wrong after this, mildly.** Its sentence "`hooks/live-verify-gate.sh` refuses the commit otherwise" is true only for commits the hook sees, and build-loop commits are not among them. Suggested wording, for the owner: "`hooks/live-verify-gate.sh` refuses such a commit when it sees it; it does not see one made from another directory (its header says which), so write the trailer either way (log rows 45, 61, 71)."
- **Seen, not acted on:** `guides/cc-isolated-usage.md`'s sentence on host-only tools names three (`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`); the hook gates four, with `cc-verify.sh` (added 2026-10-20). Outside this brief's goal; a one-word fix for a later brief.
