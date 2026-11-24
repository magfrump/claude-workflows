# Research: Gate 1a's "Who commits" paragraph names the literal-pathspecs guard

Brief: docs/working/briefs/2026-11-23-validation-gates-literal-pathspecs.md (dispatched at 0d90357e)

Failure-pattern grep: `rg -n -i 'pathspec|LITERAL' docs/failure-patterns.md` found no entry on literal pathspecs (only FP-051 and FP-082, unrelated literal-string checks)
Failure-pattern skip: docs-only change with no fix(...) commits; the guard's cause was already weighed in docs/working/research-2026-11-20-si-commit-literal-pathspecs.md

## The code line the sentence describes

`scripts/lib/si-commit.sh:99`:

    if ! err=$(cd -- "$wt" && GIT_LITERAL_PATHSPECS=0 "${g[@]}" add -A -- . ":(exclude)$SI_COMMIT_MSG_FILE" 2>&1); then

with the comment above it (lines 97-98): "The exclude is pathspec magic, so literal pathspecs are off for this call only." The header (lines 39-42) adds that the guard is the lib's, "a prefix on that one call, never exported".

## What git does without the guard (seen)

Probe in a scratch repo (git 2.39.5), files `a` and `.si-commit-msg`:

    GIT_LITERAL_PATHSPECS=1 git add -A -- . ':(exclude).si-commit-msg'
    fatal: pathspec ':(exclude).si-commit-msg' did not match any files
    rc=128

Nothing was staged. So the guide says git "reads it as a file name, finds no such file and refuses the add", which is what was observed.

## The change

One sentence added after the hooks/fsmonitor sentence of Gate 1a's "Who commits" paragraph in `guides/validation-gates.md`. Word check against the code: "its one `git add`" (the lib has one add; the other git calls take no pathspec, per the 2026-11-20 research), "only ... on that call, never exported" (a command prefix inside `$(...)`), "the add's `:(exclude)` of the message file" (`":(exclude)$SI_COMMIT_MSG_FILE"`).

Design choices: none with 3+ options. Placement (next to the other hardening, before the deletion sentence) follows the paragraph's existing order.

## Other claims in the paragraph (criterion 3)

Checked each against `scripts/lib/si-commit.sh`; all still hold (stage all but the message file, `commit -F`, task-description fallback for missing or blank file, admin dir from `worktrees/*/gitdir`, `.git` must point at it, `--git-dir`/`--work-tree`, hooks and fsmonitor off, file deleted after the commit). One omission, not a false claim: the lib also drops `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY` and `GIT_ALTERNATE_OBJECT_DIRECTORIES` from the env (line 88); the paragraph does not mention it. Left for the cycle.

## Tests

- No suite in `test/` names `validation-gates`. Suites that read `guides/` generically: `test/guide-index-sync.bats`, `test/cross-reference-integrity.bats`, `test/sandbox-tool-map-drift.bats`: all pass.
- `scripts/hermeticity-lint --root .`: passes.
- `scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.", so the confined run is replaced by `scripts/run-tests.sh` plus the lint.
- `scripts/run-tests.sh --jobs 4` at b9f737b8: exit 0, 2766 of 2766 ok, no `not ok`.

## Review

- Round 1 (fresh reviewer on 9d960306): nothing at medium or above; it re-ran the probe and confirmed that the guarded call (`=0` prefix on `env -u ... git`, with `=1` exported) stages `a` and leaves the message file untracked. Fixed (nits): "its one `git add`" read ambiguously, so it now says "the helper's one `git add`", and the long sentence is split in two. Declined (low): under `=1`, a file literally named `:(exclude).si-commit-msg` would match and be staged. That case is only reachable without the guard, and "finds no such file" is the normal case.
- Round 2: the wording-only fix re-checked against the lib and the three guide suites (pass). Clean.
