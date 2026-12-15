#!/usr/bin/env bats
# @category fast
# Contract tests for the FINDINGS grammar, which scripts/lite-review.py owns.
#
# The grammar used to live in scripts/cross-model-review.py, with lite-review
# documenting its copy as a copy. cross-model-review is the OpenRouter benchmark
# harness and is out of scope for this repo (decision log 48), so the live path
# now owns the definition and these tests are what keeps it honest — the two
# regexes were byte-identical when ownership moved, and nothing but this file
# holds the shape in place once the harness leaves.
#
# Keyless and offline throughout: parse_findings() is pure, so no `claude` call.

setup_file() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  export REPO_ROOT
}

# Parse $1 with lite-review's parse_findings and print `<parse_ok>\n<json rows>`.
# The module filename has a hyphen, so it loads by path rather than by import.
parse() {
  python3 - "$REPO_ROOT/scripts/lite-review.py" "$1" <<'PY'
import importlib.util, json, sys
spec = importlib.util.spec_from_file_location("lite_review", sys.argv[1])
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
rows, ok = mod.parse_findings(sys.argv[2])
print(ok)
print(json.dumps(rows))
PY
}

@test "FINDINGS: NONE parses as a clean review, not as a parse failure" {
  run parse 'FINDINGS: NONE'
  [ "$status" -eq 0 ]
  [ "${lines[0]}" = "True" ]
  [ "${lines[1]}" = "[]" ]
}

@test "a well-formed row keeps every field, and the line range is separate from the path" {
  run parse 'FINDINGS:
1. scripts/foo.py:12-14 | High | security | Unvalidated path | The path is joined without a prefix check.'
  [ "$status" -eq 0 ]
  [ "${lines[0]}" = "True" ]
  [[ "${lines[1]}" == *'"path": "scripts/foo.py"'* ]]
  [[ "${lines[1]}" == *'"lines": "12-14"'* ]]
  [[ "${lines[1]}" == *'"severity": "High"'* ]]
  [[ "${lines[1]}" == *'"domain": "security"'* ]]
  [[ "${lines[1]}" == *'"title": "Unvalidated path"'* ]]
  [[ "${lines[1]}" == *'"description": "The path is joined without a prefix check."'* ]]
}

@test "severity is matched case-insensitively and normalized to capitalized" {
  run parse 'FINDINGS:
1. a.py:1 | critical | perf | T | D
2. b.py:2 | INFORMATIONAL | perf | T | D'
  [ "$status" -eq 0 ]
  [[ "${lines[1]}" == *'"severity": "Critical"'* ]]
  [[ "${lines[1]}" == *'"severity": "Informational"'* ]]
}

@test "a row without a line range parses with an empty lines field" {
  run parse 'FINDINGS:
1. README.md | Low | docs | Stale claim | The README describes the old flag.'
  [ "$status" -eq 0 ]
  [[ "${lines[1]}" == *'"path": "README.md"'* ]]
  [[ "${lines[1]}" == *'"lines": ""'* ]]
}

@test "prose before the FINDINGS header is ignored, not parsed as rows" {
  run parse 'Here is my review of the diff.
1. This numbered line is preamble, not a finding | High | x | y | z
FINDINGS:
1. a.py:3 | Medium | correctness | Off by one | The loop overruns by one.'
  [ "$status" -eq 0 ]
  [[ "${lines[1]}" == *'"title": "Off by one"'* ]]
  [[ "${lines[1]}" != *'preamble'* ]]
}

@test "output with no FINDINGS block at all reports a parse failure" {
  # The distinction that matters operationally: an empty finding list is only
  # trustworthy when the model actually emitted the block.
  run parse 'I was unable to review this diff.'
  [ "$status" -eq 0 ]
  [ "${lines[0]}" = "False" ]
  [ "${lines[1]}" = "[]" ]
}

@test "a FINDINGS block with only malformed rows yields no rows but still parses" {
  run parse 'FINDINGS:
- a.py | High | something'
  [ "$status" -eq 0 ]
  # parse_ok stays true because the block was emitted, but no rows survive —
  # callers must not read "no rows" as "clean" without checking the raw text.
  [ "${lines[0]}" = "True" ]
  [ "${lines[1]}" = "[]" ]
}

# --- Negative pins (added 2026-09-12 after the review) ---------------------
# The seven tests above pin the accept spec against *narrowing*: mutate
# FINDING_RE to accept less and one of them goes red. They said nothing about
# *widening*, and mutation testing during the review found four widenings that
# kept all seven green — each with a real downstream consumer (a severity value
# outside the five has no row in the rubric's mapping and is dropped at
# synthesis; a row that loses its description carries no finding).
# These assert the shapes the grammar must keep REJECTING.

@test "a severity outside the five-value enum is not accepted" {
  run parse 'FINDINGS:
1. a.py:1 | Blocker | security | T | D'
  [ "$status" -eq 0 ]
  [ "${lines[1]}" = "[]" ]
}

@test "a row with nothing after the final pipe is not accepted" {
  # Note the line ends AT the pipe: `.+` requires at least one character, so
  # widening it to `.*` is what this pin catches. A row with a trailing space
  # does match (the space satisfies `.+` and strips to an empty description) —
  # that is a separate gap, recorded as a 🟢 in the 2026-09-12 rubric.
  run parse 'FINDINGS:
1. a.py:1 | High | security | Some title |'
  [ "$status" -eq 0 ]
  [ "${lines[1]}" = "[]" ]
}

@test "a bullet-prefixed row is not accepted in place of a numbered one" {
  run parse 'FINDINGS:
- a.py:1 | High | security | T | D'
  [ "$status" -eq 0 ]
  [ "${lines[1]}" = "[]" ]
}

@test "a comma-separated line list survives in the lines field" {
  # Positive pin guarding the line-range character class: narrowing
  # [\d\-, ]+ to [\d\-]+ keeps every other test green while silently
  # dropping rows like this one.
  run parse 'FINDINGS:
1. a.py:12,15,20 | Medium | correctness | T | D'
  [ "$status" -eq 0 ]
  [[ "${lines[1]}" == *'"lines": "12,15,20"'* ]]
}

# --- Time bound (added 2026-09-17, Q-022 / finding A6) ---------------------
# FINDING_RE's `\s*` and `[^|:]+?` overlapped on spaces, so a numbered line
# followed by a long whitespace run backtracked exponentially: 0.32 s at 1 kB,
# 2.3 s at 2 kB, ~7.3x per doubling, i.e. a hang rather than a slow parse at
# the size a chatty model reaches. parse_findings skips any line without a
# pipe, which is what keeps that input away from the regex. Q-022 chose the
# skip over rejecting the block, so the pin here is a TIME bound — the output
# shape for prose inside the block is unchanged and still pinned by the
# "only malformed rows" test above.
#
# The skip never covered the same run followed by pipes, which reached the
# regex and still took ~10 s at 3 kB (review B2, 2026-09-18). FINDING_RE now
# forbids a leading space in the path, removing the overlap; the second time
# test below pins that input, and the empty-path test pins that the fix left
# the accept spec unchanged (decision log 54).

parse_timed() {
  timeout 20 python3 - "$REPO_ROOT/scripts/lite-review.py" "$1" <<'PY'
import importlib.util, json, sys
spec = importlib.util.spec_from_file_location("lite_review", sys.argv[1])
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
rows, ok = mod.parse_findings(sys.argv[2])
print(ok)
print(json.dumps(rows))
PY
}

@test "a numbered line with a long whitespace run parses promptly, not exponentially" {
  local ws
  ws="$(printf '%8000s' '')"
  run parse_timed "FINDINGS:
1. $ws"
  [ "$status" -eq 0 ]          # 124 would be the timeout, i.e. the hang
  [ "${lines[0]}" = "True" ]
  [ "${lines[1]}" = "[]" ]
}

@test "a numbered line with a long whitespace run then pipes parses promptly" {
  # Pipe-bearing, so parse_findings' skip does not apply and the regex sees it.
  # Before B2: ~10 s at 3 kB and roughly cubic, so 8 kB blows the 20 s bound.
  local ws
  ws="$(printf '%8000s' '')"
  run parse_timed "FINDINGS:
1.$ws| x | y
2. a$ws| High | d |"
  [ "$status" -eq 0 ]          # 124 would be the timeout, i.e. the hang
  [ "${lines[0]}" = "True" ]
  [ "${lines[1]}" = "[]" ]
}

@test "a row with a whitespace-only path still parses with an empty path" {
  # Not a shape worth wanting, but the pre-B2 regex accepted it (the lazy path
  # could take the spaces). Pinned so the ReDoS fix is provably not a grammar
  # change; dropping it is a deliberate accept-spec change with a log note.
  run parse 'FINDINGS:
1.  | High | security | T | D'
  [ "$status" -eq 0 ]
  [[ "${lines[1]}" == *'"path": ""'* ]]
  [[ "${lines[1]}" == *'"title": "T"'* ]]
}

@test "skipping pipe-less lines does not change which rows survive" {
  run parse 'FINDINGS:
This is a sentence of prose with no delimiter at all.
1. a.py:1 | High | security | T | D
2. b.py — no pipes here either
3. c.py:2 | Low | docs | T2 | D2'
  [ "$status" -eq 0 ]
  [[ "${lines[1]}" == *'"title": "T"'* ]]
  [[ "${lines[1]}" == *'"title": "T2"'* ]]
  [[ "${lines[1]}" != *'prose'* ]]
}

@test "NUMBERED_RE is FINDING_RE's own prefix, so every parsed row is counted as numbered" {
  # unparsed_rows counts the numbered lines parse_findings did not keep, so
  # NUMBERED_RE must match every line FINDING_RE accepts. This is a textual
  # check: a change that rewrites the literal prefix (say `\d+[.)]` for `1)`)
  # fails it, but an appended quantifier (`\d+\.?`) or a top-level alternation
  # would pass it, so such a change needs its own look at NUMBERED_RE.
  run python3 - "$REPO_ROOT/scripts/lite-review.py" <<'PY'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("lite_review", sys.argv[1])
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
print(mod.FINDING_RE.pattern.startswith(mod.NUMBERED_RE.pattern))
PY
  [ "$status" -eq 0 ]
  [ "$output" = "True" ]
}
