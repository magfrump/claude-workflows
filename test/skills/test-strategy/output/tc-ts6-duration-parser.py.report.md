# Test Strategy: `parse_duration` / `Duration` (Tollgate duration parser)

**Scope:** `subject.py`, the whole module (lines 1–65). Existing tests are at lines 68–158 and live in `tests/test_duration.py` in the real project.
**Reviewed:** 2026-11-20

## Test Conventions

- **Framework:** pytest. The tests use `@pytest.mark.parametrize` tables with `(input, expected)` tuples.
- **Error assertions:** `pytest.raises(DurationError, match=re.escape(message))`, where `message` is a substring of the error text, not the whole message.
- **Layout:** one success table (`test_parses_valid_durations`), one rejection table (`test_rejects_invalid_durations`) and a few small single-purpose tests.
- **Infrastructure:** no fixtures, mocks or Hypothesis. The module is pure, so new tests should be extra table rows or small plain functions in `tests/test_duration.py`.

**Overall:** the parser's control flow is already covered very thoroughly. I checked every `raise` at lines 33, 36, 38, 45, 49, 52, 54, 60, 62 and 64 against the table:
- Each one has at least one row, including boundary rows: exactly 64 characters is accepted and 65 is rejected; 12 significant digits pass and 13 fail; `30d` is accepted and `30d1s` is rejected.
- Leading zeros are stripped before the digit-count check (`0000000000001h`).
- Check order is pinned: `1x1x` gives "unknown unit" rather than "given twice", `9999999999999x` gives "amount too long" rather than "unknown unit", `1h1h1x` gives "given twice", and `31d!` reports the trailing text before the range error.

What's left is mostly the `Duration` value type and parts of error messages that no test asserts.

## Untested Paths Touched by the Change

- **G1** — `subject.py:27-28` — `Duration.__repr__` returning `"Duration(<n>s)"` — not covered (no test calls `repr`).
- **G2** — `subject.py:19-21` — `@dataclass(frozen=True)` behaviour: assigning to `.seconds` should raise `dataclasses.FrozenInstanceError`, two Durations with the same value should be equal, and instances should be hashable — not covered. Tests only ever read `.seconds` and `.minutes`.
- **G3** — `subject.py:33` — the type name in the message (`got int`, `got NoneType`, `got bytes`) — partially covered. The three inputs reach the branch, but only `"must be a string"` is asserted, so dropping or mangling `type(text).__name__` would go unnoticed.
- **G4** — `subject.py:49` — the `amount too long: {significant[:12]}...` message content — partially covered. The branch is reached, but no test checks that the message shows the first 12 *significant* digits (leading zeros removed) followed by `...`.
- **G5** — `subject.py:64` — the `MAX_SECONDS` value in `"duration exceeds 2592000 seconds"` — partially covered. Only `"exceeds"` is asserted.
- **G6** — `subject.py:24-25` — `minutes` for anything other than `90s → 1.5` — partially covered. There is no case for a whole number of minutes, such as `1h30m → 90.0`, or a fraction that doesn't come out exact, such as `1s → 1/60`.
- **G7** — `subject.py:34,37,45` — lowercasing that makes the string longer (e.g. `"İ"` U+0130 becomes `"i̇"`, two code points) happens *before* the length check and before positions are worked out — not covered. This matches the docstring ("positions refer to the stripped, lowercased text"). But a 64-character input containing `İ` gets rejected as 65 characters, which a config author would find surprising. **Confirm this is the intended behaviour** before pinning it in a test.
- **G8** — `subject.py:34` — `str.strip()` on Unicode whitespace other than space, `\t`, `\r`, `\n` and `\u00a0` (e.g. `\u3000`, `\u2003`) — partially covered (only NBSP among non-ASCII whitespace).

## Recommended Tests

#### `test_duration_repr`

**Closes gaps:** G1
**Type:** unit
**Priority:** medium. Repr strings end up in scheduler logs and error output, and a dataclass refactor (e.g. removing the custom `__repr__`) would silently change it to `Duration(seconds=5400)`.
**File:** `tests/test_duration.py`
**What it verifies:** `repr` of a parsed Duration is exactly `Duration(<seconds>s)`.
**Key cases:**
- `repr(parse_duration("1h30m")) == "Duration(5400s)"`
- `repr(Duration(1)) == "Duration(1s)"`

**Setup needed:** none.

#### `test_duration_is_immutable_value`

**Closes gaps:** G2
**Type:** unit
**Priority:** medium. Parsed config values are likely to be shared, compared or used as dict keys. Losing `frozen=True` would make them mutable and unhashable without any test failing.
**File:** `tests/test_duration.py`
**What it verifies:** Duration acts as an immutable value type.
**Key cases:**
- `parse_duration("1h30m") == parse_duration("90m") == Duration(5400)`
- `parse_duration("1h") != parse_duration("59m")`
- `hash(parse_duration("1h30m")) == hash(Duration(5400))`, and `{parse_duration("90m"): "x"}[Duration(5400)] == "x"`
- `with pytest.raises(dataclasses.FrozenInstanceError): parse_duration("1h").seconds = 1`

**Setup needed:** `import dataclasses`.

#### Tighten the non-string message assertion

**Closes gaps:** G3
**Type:** unit (change the existing `test_rejects_non_string_input`)
**Priority:** low
**File:** `tests/test_duration.py`
**What it verifies:** the error names the type it actually received.
**Key cases:** parametrize with `(value, type_name)` and match `re.escape(f"duration must be a string, got {type_name}")`:
- `30 → "int"`
- `None → "NoneType"`
- `b"1h" → "bytes"`

**Setup needed:** none.

#### Pin `amount too long` and `exceeds` message bodies

**Closes gaps:** G4, G5
**Type:** unit (new rows in `test_rejects_invalid_durations`)
**Priority:** low–medium. G4 is the more useful of the two because it checks that `significant` is used in the message, not the raw `digits`.
**File:** `tests/test_duration.py`
**What it verifies:** error messages show the truncated significant digits and the actual limit.
**Key cases:**
- `"1234567890123s"` → match `"amount too long: 123456789012..."`
- `"000" + "1234567890123" + "s"` → match `"amount too long: 123456789012..."`. The leading zeros must not appear. This input is 17 characters, well under `MAX_LENGTH`.
- `"31d"` → match `"duration exceeds 2592000 seconds"`. Change the existing row's expected substring rather than adding a row.

**Setup needed:** none.

#### Extend `test_minutes_property` to a parametrized table

**Closes gaps:** G6
**Type:** unit
**Priority:** low
**File:** `tests/test_duration.py`
**What it verifies:** `minutes` is `seconds / 60` as a float (true division), including whole-number and inexact results.
**Key cases:**
- `"1h30m" → 90.0`, also asserting `isinstance(..., float)`
- `"45s" → 0.75`
- `"1s" → pytest.approx(1/60)`

**Setup needed:** none.

#### Unicode lowercasing that changes length

**Closes gaps:** G7
**Type:** unit (rejection-table rows)
**Priority:** low, and conditional on the product decision noted in G7.
**File:** `tests/test_duration.py`
**What it verifies:** the length limit and error positions apply to the lowercased text, as documented.
**Key cases:**
- `"1" * 63 + "İ"` (64 characters as typed, 65 after lowering) → `"duration too long: 65 characters, max 64"`
- `"1hİ"` → `"unknown unit 'hi'"`. `[a-z]+` takes the `i` but not the combining dot.

**Setup needed:** none. If the team decides the length limit should apply to the raw input instead, this test becomes the regression test for that fix.

## What NOT to Test

- **G8 (more Unicode whitespace kinds):** this is the behaviour of the standard library's `str.strip()`, not Tollgate logic. The NBSP row already shows that Unicode-aware stripping is in use. More rows would only re-test CPython.
- **More rows for the control-flow table:** every branch, check ordering and limit boundary is already covered (see the overall note above). Adding near-duplicate rows such as `"2h2h"` would cost upkeep without catching anything new.
- **A property-based round-trip test (random unit subsets, order, case and padding → expected sum):** it would be a reasonable invariant check, but the project doesn't use Hypothesis, and the existing table already covers reordering, case-folding, padding and leading zeros. Not worth adding a dependency for.
- **Big-integer overflow:** Python ints don't overflow, and the 12-digit cap keeps `amount * 86_400` small anyway.
- **`str` subclasses passing the `isinstance` check:** trivially correct, and no realistic caller relies on it.

## Coverage Gaps Beyond Current Scope

**1.** The callers in the Tollgate scheduler that load config weren't available to review. Someone should check that `DurationError` from a config file shows up with the config key or file location. The parser's messages only give positions inside the duration string.

**2.** If any code formats a `Duration` back into text (for logs or a config writer), it needs a round-trip test against `parse_duration`. This module has no formatter, so that test can't be written here.

## Summary

The existing tests already cover every branch and error path in `parse_duration`, including the limit boundaries and check ordering. What's left is concentrated in the `Duration` value type. The most useful additions are `test_duration_is_immutable_value` (G2) and `test_duration_repr` (G1), because they guard properties that downstream code probably depends on and that nothing currently checks. Tightening the `amount too long` and non-string message assertions (G3 and G4) is cheap, and it makes sure the user-facing error text says what it's meant to. One open question needs an answer before G7 is tested: should the 64-character limit and the error positions apply to the input as typed, or to the lowercased text? Characters like `İ` make the two differ. Once these tests are in, the main remaining risk is outside this module: how the scheduler reports these errors to whoever wrote the config.
