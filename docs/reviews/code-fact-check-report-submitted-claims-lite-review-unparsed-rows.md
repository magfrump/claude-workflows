# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-lite-review-unparsed-rows
**Scope:** commit 03d8598e (branch fix/lite-review-unparsed-rows), `git diff main...03d8598e`, `scripts/lite-review.py` only; submitted claims only (no harvested claims in this pass)
**Checked:** 2026-12-15
**Total claims checked:** 4 (claim 1 split into 1a/1b/1c, plus claim 2)
**Summary:** 1 verified, 1 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Note on method: the worktree has uncommitted edits to `scripts/lite-review.py` and the tests, so nothing was run from the working tree. `git archive 03d8598e` and `git archive main` were extracted to `stage25/c03/` and `stage25/cmain/`, and every run used those copies. The whole of `main()` (`:252-332`), `run_claude()` (`:225-249`), `_parse()`, `unparsed_rows()` and the `__main__` block (`:335-336`) were read at 03d8598e, and `main()` was read at main.

---

## Submitted Claims

## Claim 1a: "The exit-code contract is unchanged."

**Submitted by:** security-reviewer
**Location:** `scripts/lite-review.py:252-336`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the process exit status of every path through `main()` and the `__main__` block: success, parse failure, envelope error, non-JSON output, empty diff, oversized diff, a bad git range, a missing required argument, a `result: null` envelope and a claude timeout. Main and 03d8598e give the same status on all 16 cases. It does not establish that stdout is unchanged. A reply with no parsed findings but at least one dropped row now prints `0 finding(s):` and the unparsed rows where main printed `FINDINGS: NONE`, which is the intended change.

The only edits to `main()` are the parse call, the two new record keys, the `not dropped` term in the NONE condition, and a print block that ends in the same `return 0`. Quoted at 03d8598e:

```python
# scripts/lite-review.py:285-287
    # One parse: its kept line indices tell unparsed_rows what was kept.
    findings, parse_ok, kept = _parse(text)
    dropped = unparsed_rows(text, kept)
```
```python
# scripts/lite-review.py:315-332
    if not parse_ok:
        print(f"lite-review: PARSE FAILURE - raw output:\n{text}")
        return 2
    if not findings and not dropped:
        print(...)
        return 0
    ...
    if dropped:
        # Exit 0 all the same (Q-022); the rows are printed so they are read.
        print(...)
        for row in dropped:
            print(f"  {row.strip()}")
    return 0
```
(excerpt elides the print arguments at `:319-320` and the findings loop at `:322-326`; enclosing `main()` ends at `:332`, read)

None of the `sys.exit` call sites changed. They are the same at main (`:184`, `:208`, `:217`) and at 03d8598e (`:248`, `:272`, `:281`), as `git diff main...03d8598e -- scripts/lite-review.py` shows (paraphrased; no quote available because this is the absence of hunks touching those lines).

Executed evidence:
- Command: `timeout 300 ./diffharness.sh "$S"`. cwd: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/stage25`. Exit 0. Started 2026-12-15T03:58:12Z. It runs main's and 03d8598e's `lite-review.py` against a two-commit temp repo, with a PATH-stub `claude` that returns a chosen envelope. Output: every row is `SAME`. Exit 0 for none, valid-row, dropped-row-only, none-plus-row and empty-diff. Exit 2 for no-FINDINGS-mention, empty-result, result-key-absent and missing-range (argparse). Exit 1 for subtype-error, is_error, result-null (a TypeError traceback in both versions), diff-too-big, bad-range (CalledProcessError), nonjson-output and claude-timeout (TimeoutExpired).
- Command: `timeout 120 bats --filter '^(fix-drift|full|the stub|a row|a reply|rows under|a valid|a clean)' c03/test/lite-review-fix-drift-prompt.bats`. Same cwd. Exit 0. Started 2026-12-15T03:57:55Z. 9/9 ok, including the `[ "$status" -eq 0 ]` assertions on the dropped-row cases. The closeout A10 test was filtered out because it scans repo directories that the archive extract does not contain. The bats suite has no status-2 case, so the 2 path rests on the harness alone.

**Evidence:** `scripts/lite-review.py:248`, `scripts/lite-review.py:272`, `scripts/lite-review.py:281`, `scripts/lite-review.py:285-287`, `scripts/lite-review.py:315-332`, `scripts/lite-review.py:335-336`, stage25/diffharness.sh, stage25/diffharness-output.txt, stage25/bats-03d8598e.txt

---

## Claim 1b: "`if not parse_ok` still returns 2 before any `dropped` logic"

**Submitted by:** security-reviewer
**Location:** `scripts/lite-review.py:285-317`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the `dropped` computation, the record write and the parse-failure return in `main()`. It does not establish any effect on the exit code (Claim 1a covers that, and there is none).

The `dropped` logic runs before the `parse_ok` check, not after it. `dropped = unparsed_rows(text, kept)` is at `:287`, its results go into the record as `"n_unparsed_rows": len(dropped), "unparsed_rows": dropped,` (`:297-298`), and that record is written to `findings.json` under `--out` (`:308-313`), all before `if not parse_ok:` at `:315`. The exit code is still unaffected, because `dropped` is always empty when `parse_ok` is false. `parse_ok` is false only when `bool(rows) or "FINDINGS" in text` is false (`:191`). In that case `start = next((i for i, l in enumerate(lines) if "FINDINGS" in l), None)` is None and `unparsed_rows` returns `[]` (`:216-219`). Executed: in the parse-failure case with `--out` (same harness run), 03d8598e exits 2 and writes `findings.json parse_ok= False n_unparsed_rows= 0`. The claimed exit is right, but the stated mechanism ("before any dropped logic") is wrong. A reader who relies on it would assume a parse-failure `findings.json` has no `unparsed_rows` key, and it has one.

**Evidence:** `scripts/lite-review.py:191`, `scripts/lite-review.py:216-219`, `scripts/lite-review.py:285-317`, stage25/diffharness-output.txt (last two lines)

---

## Claim 1c: "every other path returns 0"

**Submitted by:** security-reviewer
**Location:** `scripts/lite-review.py:315-332`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paths in the cited range `:315-332` and the empty-diff return at `:268-270`. Every one of them returns 0 except the parse-failure 2. It does not cover the rest of `main()`. There, `sys.exit(<str>)` exits 1, an argparse error exits 2, and an uncaught exception exits 1. All of these are unchanged from main.

Within `:315-332`, the only returns after `return 2` are the `return 0` at `:321` and the `return 0` at `:332` (quoted in Claim 1a), and `print("lite-review: empty diff, nothing to review"); return 0` is at `:268-270`. Read across all of `main()`, as the caller asked, "every other path" is not 0. The non-zero paths are `sys.exit(f"lite-review: diff is ...")` (`:272`), `sys.exit(f"lite-review: call failed: ...")` (`:281`), `sys.exit(f"lite-review: claude output was not JSON ...")` in `run_claude` (`:248`), `required=True` on `--range` (argparse exits 2), and uncaught `CalledProcessError`/`TimeoutExpired`/`TypeError` (exits 1). The harness rows bad-range, claude-timeout and result-null show the uncaught ones. Precise version: "every other return in main() after the envelope is accepted returns 0; the pre-existing error exits (1, and argparse's 2) are unchanged."

**Evidence:** `scripts/lite-review.py:248`, `scripts/lite-review.py:262-272`, `scripts/lite-review.py:281`, `scripts/lite-review.py:315-332`, stage25/diffharness-output.txt

---

## Claim 2: "`--strict-mcp-config` with no `--mcp-config` lowers the headless call's input tokens and startup time, because connector tool schemas are no longer loaded."

**Submitted by:** performance-reviewer (hypothesis)
**Location:** `scripts/lite-review.py:237-239`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only that 03d8598e passes the flag last, with no `--mcp-config`. It does not establish that MCP servers or connectors load without the flag under `--tools ""`. It also does not establish that their schemas reach the prompt at all (they may be deferred or filtered), or that input tokens or startup time change.

The diff adds only the flag:
```python
# scripts/lite-review.py:234-239
                "--tools", "",
                "--no-session-persistence",
                # --tools "" leaves MCP servers loaded; with no --mcp-config
                # this loads none, account connectors included.
                "--strict-mcp-config",
```
(excerpt ends `:239`; enclosing `run_claude()` continues to `:249`, read)

The module docstring's only measurement predates the flag: "Measured overhead ~7.5k tokens vs ~33k default." (`scripts/lite-review.py:56`). No measurement with and without `--strict-mcp-config` exists in the repo (paraphrased; no quote available because this is an absence: `git grep strict-mcp-config 03d8598e` finds only rationale and review notes, no token or timing figures). The mechanism has two open premises. The first is that `--tools ""` leaves MCP tools loaded. The second is that loaded connector tools put schemas into the input instead of being deferred. Neither can be checked without running claude, and both the brief (no live `claude`) and the sandbox's lack of egress block that.

Settling observation (host, one A/B pair): run the call that `run_claude()` builds twice on the same short prompt, once as-is and once without `--strict-mcp-config`. Compare `usage.input_tokens + cache_creation_input_tokens + cache_read_input_tokens` and `duration_ms` from the two JSON envelopes. With `--output-format stream-json --verbose`, the `system/init` event's `mcp_servers` and `tools` lists also show directly whether any connector loaded without the flag. If they are empty in both runs, the hypothesis is refuted, and the flag is a least-access measure only.

**Evidence:** `scripts/lite-review.py:56`, `scripts/lite-review.py:225-249`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1b** (`scripts/lite-review.py:285-317`): `dropped` is computed and written to `findings.json` before the `parse_ok` check, not after. The exit code is unaffected, because `dropped` is always `[]` when `parse_ok` is false.

### Mostly Accurate
- **Claim 1c** (`scripts/lite-review.py:315-332`): this holds for the returns in the cited range. Across all of `main()`, the error paths still exit 1 (and argparse exits 2), unchanged from main.

### Unverifiable
- **Claim 2** (`scripts/lite-review.py:237-239`): settling it needs one host A/B pair, with and without the flag, comparing envelope token totals and `duration_ms`, or the `system/init` event's `mcp_servers`/`tools`.

## Goal-Alignment Note

The security reviewer's real concern, that the exit-code contract is the same as main's, is Verified by executing 16 cases on both versions. The Incorrect verdict on 1b is a mechanism wording error with no effect on behavior. It should be corrected wherever the endorsement is quoted (for example, in a rubric's "What Looks Good"), but it is not a code defect. Claim 2 should not be counted as a performance win until the host A/B runs. The flag already stands on its least-access rationale (the CLAUDE.md headless rule), whatever the A/B shows. No repo files were edited and nothing was committed. Two orphaned `sleep 30` stub processes from the timeout case were stopped by PID (983046, 983053). No process from this run is left.
