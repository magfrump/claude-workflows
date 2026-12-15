#!/usr/bin/env bats
# @category fast
# The fix-drift lite check (decision 031, L=fix-drift) also fact-checks prose a
# fix adds or changes, and flags specific claims about material the diff does
# not show as "unverified claim" findings (031's 2026-10-25 amendment, after T4
# fired on D1: a guide sentence about Dockerfile layer order the diff did not
# show). The workflow text in review-fix-loop.md describes that scope, but only
# PROMPT_FIX_DRIFT makes it run, so these tests pin what the script actually
# sends: lite-review.py runs end to end against a temp repo, with a strict
# PATH-stub `claude` that records its stdin. No network, no live claude.

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  export STUB_PROMPT="$BATS_TEST_TMPDIR/prompt.txt"
  mkdir -p "$BATS_TEST_TMPDIR/stub-bin"
  # Strict: accepts only the argv lite-review.py's run_claude() builds (any
  # non-empty system prompt), so a
  # changed or extra flag (--bare above all, which drops subscription auth)
  # fails here instead of passing silently.
  cat > "$BATS_TEST_TMPDIR/stub-bin/claude" <<'STUB'
#!/usr/bin/env bash
args=("$@")
[ "${#args[@]}" -eq 11 ] || { echo "stub claude: unexpected argc ${#args[@]}: $*" >&2; exit 64; }
expect=(-p --model claude-sonnet-5-5 --output-format json)
for i in 0 1 2 3 4; do
  [ "${args[$i]}" = "${expect[$i]}" ] || { echo "stub claude: argv[$i]=${args[$i]}" >&2; exit 64; }
done
[ "${args[5]}" = "--system-prompt" ] && [ -n "${args[6]}" ] || { echo "stub claude: no system prompt" >&2; exit 64; }
[ "${args[7]}" = "--tools" ] && [ "${args[8]}" = "" ] || { echo "stub claude: tools not empty" >&2; exit 64; }
[ "${args[9]:-}" = "--no-session-persistence" ] || { echo "stub claude: argv[9]=${args[9]:-}" >&2; exit 64; }
# --tools "" leaves MCP servers loaded; this one drops them (CLAUDE.md's rule).
[ "${args[10]:-}" = "--strict-mcp-config" ] || { echo "stub claude: argv[10]=${args[10]:-}" >&2; exit 64; }
cat > "$STUB_PROMPT"
# A test that needs another reply writes a whole envelope to $STUB_ENVELOPE.
if [ -n "${STUB_ENVELOPE:-}" ]; then cat -- "$STUB_ENVELOPE"; exit 0; fi
printf '%s\n' '{"type":"result","subtype":"success","is_error":false,"num_turns":1,"result":"FINDINGS: NONE","usage":{"input_tokens":1,"output_tokens":1}}'
STUB
  chmod +x "$BATS_TEST_TMPDIR/stub-bin/claude"
  PATH="$BATS_TEST_TMPDIR/stub-bin:$PATH"

  # A two-commit repo whose fix commit adds a guide sentence about a file the
  # diff does not show (the D1 shape).
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
  REPO="$BATS_TEST_TMPDIR/repo"
  mkdir -p "$REPO"
  git -C "$REPO" init -q
  printf 'base\n' > "$REPO/guide.md"
  git -C "$REPO" add guide.md
  git -C "$REPO" -c user.name=t -c user.email=t@example.invalid commit -q -m base
  printf 'Reuse holds until a toolchain version above the install layer changes.\n' >> "$REPO/guide.md"
  git -C "$REPO" -c user.name=t -c user.email=t@example.invalid commit -q -am fix
}

@test "fix-drift mode sends the prose fact-check and unverified-claim clauses" {
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode fix-drift
  [ "$status" -eq 0 ]
  [[ "$output" == *"FINDINGS: NONE"* ]]
  prompt="$(cat "$STUB_PROMPT")"
  [[ "$prompt" == *"=== FIX COMMIT DIFF (HEAD~1..HEAD) ==="* ]]
  [[ "$prompt" == *"factual errors in any prose this diff adds or changes"* ]]
  [[ "$prompt" == *'domain "unverified claim"'* ]]
  [[ "$prompt" == *"say in the description what to check and where"* ]]
  # The diff itself reaches the model.
  [[ "$prompt" == *"a toolchain version above the install layer"* ]]
}

@test "full mode does not carry the fix-drift clauses" {
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode full
  [ "$status" -eq 0 ]
  prompt="$(cat "$STUB_PROMPT")"
  [[ "$prompt" == *"=== DIFF (HEAD~1..HEAD) ==="* ]]
  [[ "$prompt" != *"unverified claim"* ]]
}

@test "the stub refuses --bare, so a drifted call cannot pass these tests" {
  # Eleven argv, so the argc check passes and the --bare in place of
  # --no-session-persistence is what gets refused.
  run claude -p --model claude-sonnet-5-5 --output-format json --system-prompt x --tools "" --bare --strict-mcp-config
  [ "$status" -eq 64 ]
  [[ "$output" == *"stub claude: argv[9]=--bare"* ]]
}

@test "the stub refuses a call without --strict-mcp-config in its place" {
  # Eleven argv again, so the missing flag (here swapped for another) is what
  # gets refused; the end-to-end cases above pass only because the script sends it.
  run claude -p --model claude-sonnet-5-5 --output-format json --system-prompt x --tools "" --no-session-persistence --mcp-config
  [ "$status" -eq 64 ]
  [[ "$output" == *"stub claude: argv[10]=--mcp-config"* ]]
  run claude -p --model claude-sonnet-5-5 --output-format json --system-prompt x --tools "" --no-session-persistence
  [ "$status" -eq 64 ]
  [[ "$output" == *"unexpected argc 10"* ]]
}

# Write an envelope whose result is $1 to $STUB_ENVELOPE (json.dumps does the quoting).
stub_reply() {
  export STUB_ENVELOPE="$BATS_TEST_TMPDIR/envelope.json"
  python3 -c 'import json, sys
print(json.dumps({"type": "result", "subtype": "success", "is_error": False, "num_turns": 1,
                  "result": sys.argv[1], "usage": {"input_tokens": 1, "output_tokens": 1}}))' "$1" > "$STUB_ENVELOPE"
}

@test "a row the parser drops is counted and printed, not dropped in silence (exit stays 0)" {
  # Two locations in the path field (here joined by `;`): one of the two
  # commonest dropped shapes in the 2026-12-15 fix-drift replay, with row labels.
  stub_reply 'FINDINGS:
1. guide.md:2 | Low | unverified claim | Layer order | Nothing in the diff shows the layer order.
2. guide.md:2; docs/other.md:9 | Medium | docs | Two places | Both say the old thing.'
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD \
    --mode fix-drift --out "$BATS_TEST_TMPDIR/out"
  [ "$status" -eq 0 ]
  [[ "$output" == *"lite-review [fix-drift]: 1 finding(s):"* ]]
  [[ "$output" == *$'\nlite-review [fix-drift]: 1 numbered row(s) not parsed\n'* ]]
  [[ "$output" == *"2. guide.md:2; docs/other.md:9 | Medium | docs | Two places"* ]]
  [[ "$output" != *"FINDINGS: NONE"* ]]
  run python3 -c 'import json, sys; r = json.load(open(sys.argv[1]))
print(r["n_findings"], r["n_unparsed_rows"], r["unparsed_rows"][0][:14])' "$BATS_TEST_TMPDIR/out/findings.json"
  [ "$output" = "1 1 2. guide.md:2;" ]
}

@test "a reply whose every row is dropped never prints FINDINGS: NONE" {
  # Haiku 5.5's replay run 9 shape: a note after the line number on every row.
  stub_reply 'FINDINGS:
1. guide.md:30 (row A13) | Low | Docs | Wrong line | A13 cites the wrong line.
2. guide.md:87 (row C11) | Medium | Docs | Stale citations | C11 still lists the old lines.'
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode fix-drift
  [ "$status" -eq 0 ]
  [[ "$output" != *"FINDINGS: NONE"* ]]
  [[ "$output" == *"lite-review [fix-drift]: 0 finding(s):"* ]]
  [[ "$output" == *$'\nlite-review [fix-drift]: 2 numbered row(s) not parsed\n'* ]]
  [[ "$output" == *"1. guide.md:30 (row A13)"* ]]
}

@test "rows under a FINDINGS: NONE line or a bold header are counted, not read as clean" {
  # parse_findings returns no rows as soon as the text holds "FINDINGS: NONE",
  # and opens no block on `**FINDINGS:**`; either way the rows are not lost.
  stub_reply 'FINDINGS: NONE
1. guide.md:2 | Low | docs | T | D'
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode fix-drift
  [ "$status" -eq 0 ]
  [[ "$output" != *"FINDINGS: NONE"* ]]
  [[ "$output" == *"lite-review [fix-drift]: 1 numbered row(s) not parsed"* ]]
  stub_reply '**FINDINGS:**
1. guide.md:2 | Low | docs | T | D'
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode fix-drift
  [ "$status" -eq 0 ]
  [[ "$output" != *"FINDINGS: NONE"* ]]
  [[ "$output" == *"lite-review [fix-drift]: 1 numbered row(s) not parsed"* ]]
}

@test "a valid row under a bold header above the parsed block is counted, not lost" {
  # parse_findings reads only the block a plain `FINDINGS:` line opens, so row 1
  # here is not kept although FINDING_RE accepts it; the count is by line kept,
  # not by whether the regex matches (R1 in
  # docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md).
  stub_reply '**FINDINGS:**
1. guide.md:2 | Low | docs | Above | D
FINDINGS:
2. guide.md:3 | Low | docs | Below | D'
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode fix-drift
  [ "$status" -eq 0 ]
  [[ "$output" == *"lite-review [fix-drift]: 1 finding(s):"* ]]
  [[ "$output" == *"| Below"* ]]
  [[ "$output" == *$'\nlite-review [fix-drift]: 1 numbered row(s) not parsed\n  1. guide.md:2 | Low | docs | Above | D'* ]]
}

@test "a clean reply with a numbered preamble above the block still prints FINDINGS: NONE" {
  stub_reply 'I checked two things:
1. the guide sentence
2. the comment
FINDINGS: NONE'
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode fix-drift
  [ "$status" -eq 0 ]
  [[ "$output" == *"FINDINGS: NONE"* ]]
  [[ "$output" != *"not parsed"* ]]
}

@test "closeout A10: every lite-review.py call the loop runs passes --mode fix-drift" {
  # lite-review.py's header says only fix-drift has a wired caller and `full`
  # is for manual runs. A new call under one of the directories listed below
  # (the ones that hold workflows, skills, guides and scripts that run) that
  # runs another mode (or none, which is full) fails here, so the header and
  # the callers cannot drift apart silently. The two known callers must exist.
  # A heuristic: a call through a variable, with flags on a continuation line,
  # or in a directory not listed is not matched.
  local calls bad
  calls="$(cd "$REPO_ROOT" && grep -rnE 'lite-review\.py +--' \
    workflows skills guides global-instructions scripts hooks devcontainer-config \
    | grep -v '^scripts/lite-review\.py:')" || true
  [[ "$calls" == *"workflows/pr-prep.md:"* ]]
  [[ "$calls" == *"workflows/review-fix-loop.md:"* ]]
  # `--mode=fix-drift` is the same call to argparse.
  bad="$(printf '%s\n' "$calls" | grep -vE -- '--mode[ =]fix-drift')" || true
  [ -z "$bad" ] || { echo "lite-review call without --mode fix-drift: $bad"; return 1; }
}

# The list-shaped envelope (Q-472's host run, 2026-12-15): `--output-format json`
# printed a JSON list on the owner's Claude Code, and lite-review.py raised
# AttributeError on `env.get`. Modelled shape (see
# docs/working/research-2026-12-15-lite-review-list-envelope.md): the run's
# messages in order, a system init element first and the result element last.
# Each argument is one more element after the init and assistant ones, as JSON.
stub_list_reply() {
  export STUB_ENVELOPE="$BATS_TEST_TMPDIR/envelope.json"
  python3 -c 'import json, sys
els = [{"type": "system", "subtype": "init", "session_id": "s", "tools": [], "mcp_servers": [],
        "model": "claude-sonnet-5-5"},
       {"type": "assistant", "session_id": "s",
        "message": {"role": "assistant", "content": [{"type": "text", "text": "FINDINGS: NONE"}]}}]
els += [json.loads(a) for a in sys.argv[1:]]
print(json.dumps(els))' "$@" > "$STUB_ENVELOPE"
}
RESULT_OK='{"type": "result", "subtype": "success", "is_error": false, "num_turns": 1, "result": "FINDINGS:\n1. guide.md:2 | Low | docs | From the list | Read from the result element.", "usage": {"input_tokens": 3, "output_tokens": 5}}'

@test "a list envelope is read by its result element" {
  stub_list_reply "$RESULT_OK"
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD \
    --mode fix-drift --out "$BATS_TEST_TMPDIR/out"
  [ "$status" -eq 0 ]
  [[ "$output" != *"AttributeError"* ]]
  [[ "$output" == *"lite-review [fix-drift]: 1 finding(s):"* ]]
  [[ "$output" == *"| From the list"* ]]
  run python3 -c 'import json, sys; r = json.load(open(sys.argv[1]))
print(r["tokens"]["output"], r["num_turns"])' "$BATS_TEST_TMPDIR/out/findings.json"
  [ "$output" = "5 1" ]
  # The raw envelope keeps the whole decoded list, not just its result element.
  run python3 -c 'import json, sys; r = json.load(open(sys.argv[1]))
print(type(r).__name__, len(r))' "$BATS_TEST_TMPDIR/out/raw-envelope.json"
  [ "$output" = "list 3" ]
}

@test "a list envelope with an error result fails, naming the result element's verdict" {
  stub_list_reply '{"type": "result", "subtype": "error_max_turns", "is_error": true, "result": "ran out"}'
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode fix-drift
  [ "$status" -eq 1 ]
  [[ "$output" == *"lite-review: call failed: is_error=True subtype=error_max_turns result=ran out"* ]]
  [[ "$output" != *"FINDINGS"* ]]
}

@test "a list envelope with no result element, or two, fails closed naming what it saw" {
  stub_list_reply
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode fix-drift
  [ "$status" -eq 1 ]
  [[ "$output" == *"lite-review: call verdict unread: list envelope holds 0 result element(s), not 1; element types: ['system', 'assistant']"* ]]
  [[ "$output" != *"FINDINGS"* ]]
  stub_list_reply "$RESULT_OK" '{"type": "result", "subtype": "error_during_execution", "is_error": true}'
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode fix-drift
  [ "$status" -eq 1 ]
  [[ "$output" == *"list envelope holds 2 result element(s), not 1; element types: ['system', 'assistant', 'result', 'result']"* ]]
  [[ "$output" != *"finding(s)"* ]]
}

@test "an envelope that is neither an object nor a list fails closed naming its type" {
  export STUB_ENVELOPE="$BATS_TEST_TMPDIR/envelope.json"
  printf '%s\n' '"FINDINGS: NONE"' > "$STUB_ENVELOPE"
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode fix-drift
  [ "$status" -eq 1 ]
  [[ "$output" == *"lite-review: call verdict unread: envelope is a str, not an object or a list: FINDINGS: NONE"* ]]
  [[ "$output" != *"lite-review [fix-drift]"* ]]
}

@test "an object envelope still reads as before, and an object error still fails" {
  stub_reply 'FINDINGS:
1. guide.md:2 | Low | docs | From the object | Read as before.'
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD \
    --mode fix-drift --out "$BATS_TEST_TMPDIR/out"
  [ "$status" -eq 0 ]
  [[ "$output" == *"| From the object"* ]]
  run python3 -c 'import json, sys; r = json.load(open(sys.argv[1]))
print(type(r).__name__, r["subtype"])' "$BATS_TEST_TMPDIR/out/raw-envelope.json"
  [ "$output" = "dict success" ]
  export STUB_ENVELOPE="$BATS_TEST_TMPDIR/envelope.json"
  printf '%s\n' '{"type": "result", "subtype": "success", "is_error": true, "result": "x"}' > "$STUB_ENVELOPE"
  run python3 "$REPO_ROOT/scripts/lite-review.py" --repo "$REPO" --range HEAD~1..HEAD --mode fix-drift
  [ "$status" -eq 1 ]
  [[ "$output" == *"call failed: is_error=True subtype=success"* ]]
}
