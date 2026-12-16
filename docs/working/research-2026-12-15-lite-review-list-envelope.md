# Research: lite-review.py reads a list-shaped JSON envelope

Date: 2026-12-15 · Brief: `docs/working/briefs/2026-12-15-lite-review-list-envelope.md` · Branch: `fix/lite-review-list-envelope`

## Reproduction

Reproduction: `bats -f 'list envelope is read' test/lite-review-fix-drift-prompt.bats`

On the unfixed script (branch tip 1be1ed7c) that case fails (`[ "$status" -eq 0 ]`), and the same stub run by hand prints the owner's traceback:

```
  File ".../scripts/lite-review.py", line 289, in main
    if env.get("is_error") or env.get("subtype") != "success":
AttributeError: 'list' object has no attribute 'get'
```

Same line and error as the owner's Q-472 host run (`docs/human-author/answers-12-15-26.txt:1-16`, the Q-472 entry; the traceback is at lines 10-15).

## Modelled shape and its evidence

No live `claude` call was made: every case goes through the strict PATH stub in `test/lite-review-fix-drift-prompt.bats` (it refuses any argv but the one `run_claude()` builds, with any non-empty system prompt) and its `$STUB_ENVELOPE` hook.

Modelled list: the run's messages in order — a `{"type": "system", "subtype": "init", ..., "mcp_servers": [...]}` element, an `{"type": "assistant", "message": {...}}` element, and last the `{"type": "result", "subtype": ..., "is_error": ..., "result": ..., "usage": ..., "num_turns": ...}` element, whose fields match the object envelope (`docs/reviews/lite-review-build-loop-u2b2-final-fixes/raw-envelope.json`).

Evidence, and how strong it is:
- The owner's traceback shows only that the top level was a list; no recorded list envelope exists in the repo (searched for top-level `[` JSON and `"type": "result"` files: all object-shaped).
- The installed CLI's help text (grepped from the bundled binary, no call made) still documents `"json" (single result)`.
- The element types (`system` init, `assistant`, `result`) are the stream-json message types the repo already reads (`test/skills/generate-reports.bash` uses `--output-format stream-json --verbose`; Q-472's own paste greps `"mcp_servers"` from the init line). Claude Code has printed `--output-format json --verbose` as an array of those messages in past versions; a `verbose: true` user setting on the host would explain a list with no `--verbose` flag. That is recalled, not verified here — unverified.
- The fix does not depend on element order or on the non-result elements: it takes the one element whose `type` is `result`, so any list of messages with exactly one result reads, and anything else fails closed.

## Design notes (no choice here had 3+ viable options)

- Where to normalize: a `result_of()` helper called in `main()` right after `run_claude()`, rather than inside `run_claude()`, so `raw-envelope.json` keeps the whole decoded envelope (list and all, re-serialized, not byte for byte) while the verdict and fields come from the result element. Only two options (helper in caller vs in `run_claude`); the caller one keeps the raw record.
- Mismatches (a list with 0 or 2+ result elements, a JSON scalar) exit non-zero with "call verdict unread" and what was seen (element types, or the type and value), per constraint H2 (gates fail closed and loudly). A dict reads as before, `type` not required, so an object envelope is unchanged.
- Review pass 1 (rubric `docs/reviews/code-review-rubric-2026-12-15-lite-review-list-envelope.md`): two notes accepted, not changed. A list's init element may carry host metadata (cwd, tool and MCP server names) into a raw-envelope.json that gets committed; nothing in the modelled fields is a credential, and the full record is kept on purpose. Revisit trigger: the first captured host list envelope shows a credential-like or private field in a non-result element; then write only the result element plus each other element's `type`. And the one in-repo reader of raw-envelope.json (`runs/fix-drift-unverified-score-2026-12-15/extract-replay-rows.py`, a finished one-off) would fail on a list; it is left as is, and the `--out` help and docstring now say the file can be a list.
- Tests go in `test/lite-review-fix-drift-prompt.bats`, not a new `test/lite-review-envelope.bats`: that file already holds the strict stub and its `$STUB_ENVELOPE` hook, and a second copy of the stub would be a second source of the argv rule (constraint S3, one source per rule).

## Gotchas

Failure-pattern grep: FP-090, FP-203
- FP-090: a repo without `main` crashed each arm with a git traceback; fixed fail-closed. Same shape: an unmodelled input reached code that assumed its type.
- FP-203: a hook built its message from a raw JSON value, a non-string raised TypeError, and exit 1 blocked nothing. Here the crash exited 1 too, with a traceback and no "FINDINGS" line, so nothing read as a clean check (loud, not open); the new path exits 1 with a message naming what it saw instead.

Failure-pattern skip: the cause (an unchecked JSON type reaching `.get`, fixed by failing closed) is already recorded by FP-203 and FP-090, and docs/failure-patterns.md is on the self-merge floor.

## Tests run

- `bats test/lite-review-fix-drift-prompt.bats test/lite-review-grammar.bats`: 31 of 31 pass (5 new cases: list success, list error result, list with 0 and with 2 results, a JSON scalar, object envelope unchanged).
- `scripts/hermeticity-lint --root .`: passes (140 test files, no unstubbed network spawns).
- `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So this relies on the runner plus the lint.

## For the dev cycle

Corrected Q-472 paste. The owner's comparison call failed on the paste's own quoting: with `$f` empty, the prompt after it was read as the value of `--tools`. This one sends the prompt on stdin, so nothing follows `--tools ""` but the flag under test, and passes that flag through `"$@"` so an empty run adds no argument. Runnable as-is; it prints each call's MCP server list and removes its temp dir (dry-run here against a stub `claude` only: the flagged call got 7 argv and the other 6, each with the prompt on stdin):

```
( d="$(mktemp -d)" && cd "$d" || exit 1; for label in with without; do if [ "$label" = with ]; then set -- --strict-mcp-config; else set --; fi; printf '%s the flag: ' "$label"; printf '%s\n' 'Reply with the single word ok.' | claude -p --output-format stream-json --verbose --tools "" "$@" | grep -m1 -o '"mcp_servers":\[[^]]*\]'; echo; done; cd / && rmdir -- "$d" )
```

Expected: "with the flag" prints `"mcp_servers":[]`; "without the flag" prints the account's connectors, if any (an empty list there too means the flag's effect cannot be told apart on that account).

Also for the cycle (rubric row C10, outside this brief's paths): constraint H2 (`docs/constraints.md`: a gate fails closed and loudly, but "a cost-saving pre-step instead falls through to the full step") says a failed lite check should fall through to the full review. `workflows/review-fix-loop.md` (its fix-drift check, around lines 125-170) does not say what a loop does when `lite-review.py` exits non-zero, which this branch's new "call verdict unread" exit now adds a second reason for. A one-line workflow note may be worth a roadmap item; nothing here is broken by its absence.
