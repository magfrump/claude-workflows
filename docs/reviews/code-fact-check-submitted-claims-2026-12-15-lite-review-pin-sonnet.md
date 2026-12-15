Commit: 30cb8387

## Submitted Claims

Execution provenance shared by the executed claims below. Every command ran in the scratch directory `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-lite-review-pin-sonnet/fc-claims-final` (written `$S` below), on `git archive` copies of `main` (`$S/tree-main`) and of 30cb8387 (`$S/tree-head`), plus two copies of 30cb8387 with only `DEFAULT_MODEL` edited: `$S/tree-alt` (`claude-sonnet-5-5-20990101`) and `$S/tree-alt2` (`claude-opus-5-5`). The runs took place between 2026-12-15T06:20Z and 06:23Z (UTC; the test run is stamped 2026-12-15T06:22:08Z and the envelope read 06:22:31Z). Every `claude` was a PATH stub: either `$S/stubbin/claude`, which records each argv element, the cwd and the cwd's entry count, or `$S/teststub/claude`, the exact stub heredoc taken from `test/lite-review-fix-drift-prompt.bats:21-36`. No live `claude` ran, and nothing was written under the checkout. The captured output is under `$S/logs/`.

## Claim 58: "Apart from the `--model` value, the argv `run_claude()` builds is the same at 30cb8387 as on main: `-p`, `--output-format json`, `--system-prompt`, `--tools \"\"`, `--no-session-persistence`, `--strict-mcp-config`, no `--bare`, empty temp cwd."

**Submitted by:** security-reviewer
**Location:** `scripts/lite-review.py:234-252`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argv list and cwd that `run_claude()` passes to `subprocess.run` at main and at 30cb8387, in both modes and with an explicit `--model`, including the bytes of `SYSTEM_PROMPT` and of the stdin prompt. It does not establish what a live `claude` CLI does with that argv (auth, MCP loading, whether `--tools ""` takes effect) or the behaviour of a model other than the stub.
**Legibility-target:** for-orchestrator-synthesis

I read the whole of `run_claude()` (`scripts/lite-review.py:234-257`). The argv is a literal list:

```python
# scripts/lite-review.py:237-251
proc = subprocess.run(
    [
        "claude", "-p",
        "--model", model,
        "--output-format", "json",
        "--system-prompt", SYSTEM_PROMPT,
        "--tools", "",
        "--no-session-persistence",
        # --tools "" leaves MCP servers loaded; with no --mcp-config
        # this loads none, account connectors included.
        "--strict-mcp-config",
    ],
    input=prompt,
    cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery
```
(excerpt ends :251; enclosing run_claude() continues to :257 — read: the `capture_output`/`timeout` kwargs and the JSON decode, which do not touch the argv.)

Executed: the recording stub logged the argv for `--mode fix-drift`, `--mode full`, and `--mode fix-drift --model 'x y --bare'` on both trees (`cd $S && ARGV_LOG=... PATH="$S/stubbin:$PATH" timeout 60 python3 tree-{main,head}/scripts/lite-review.py --repo repo --range HEAD~1..HEAD --mode <m> [--model 'x y --bare']`, all six runs exit 0). `diff logs/argv-main-<m>.txt logs/argv-head-<m>.txt` differs only at line 3 (`[claude-haiku-4-5-20251001]` against `[claude-sonnet-5-5]`) and at the random temp-dir name. With `--model` given, the only difference is the temp-dir name. The head argv as logged is `[-p] [--model] [claude-sonnet-5-5] [--output-format] [json] [--system-prompt] [<SYSTEM_PROMPT>] [--tools] [] [--no-session-persistence] [--strict-mcp-config]`, ten elements after the program name with no `--bare`, and `CWD_ENTRIES=0` (an empty `/tmp/lite-review-*` directory). The stdin prompt was compared too: with the test stub capturing it (`STUB_PROMPT=...`, `--model claude-sonnet-5-5` on both trees), `cmp` of main against head returned identical for both modes.

**Evidence:** `scripts/lite-review.py:234-257`; `$S/logs/argv-main-fix-drift.txt`, `$S/logs/argv-head-fix-drift.txt`, `$S/logs/argv-main-full.txt`, `$S/logs/argv-head-full.txt`, `$S/logs/argv-main-override.txt`, `$S/logs/argv-head-override.txt`, `$S/logs/prompt-main-fix-drift.txt`, `$S/logs/prompt-head-fix-drift.txt`, `$S/logs/prompt-main-full.txt`, `$S/logs/prompt-head-full.txt`

---

## Claim 59: "The diff adds no subprocess call, no file write, no network call, no dependency manifest or lockfile, and no change to `FINDING_RE`, the prompts, or the envelope check."

**Submitted by:** security-reviewer
**Location:** `scripts/lite-review.py` (whole file); `git diff --stat main...HEAD`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every added or removed line of `git diff main...HEAD` (nine files) and the runtime equality of the prompts and the envelope-check output between main and 30cb8387. It does not establish anything about the existing, unchanged `subprocess`, `open()` and network paths, which the claim does not cover. The one network call (`claude -p`) is unchanged apart from the model it asks for.
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat main...HEAD` lists nine files: five `docs/reviews/*` files, the research doc, `scripts/lite-review.py` (18 lines), `test/lite-review-fix-drift-prompt.bats` (8) and `workflows/review-fix-loop.md` (11). None is a manifest. A grep of the changed names for `package(-lock).json|yarn.lock|pnpm-lock|requirements*.txt|pyproject|Pipfile|poetry.lock|Cargo|go.mod/sum|Gemfile|.npmrc|bunfig` returned no match (exit 1).

The script's changed lines, in full (from `git diff main...HEAD -- scripts/lite-review.py`): docstring prose at `:22`, `:47-53` and `:63-65`, then

```python
# scripts/lite-review.py:100
DEFAULT_MODEL = "claude-sonnet-5-5"
# scripts/lite-review.py:267-268
ap.add_argument("--model", default=DEFAULT_MODEL,
                help="model id for the call (default: %(default)s)")
```

A grep of the added and removed lines under `scripts/` and `test/` for `subprocess|open\(|urlopen|requests|socket|curl|wget|write|FINDING_RE|PROMPT|SYSTEM_PROMPT|is_error|subtype|import` returned no match (exit 1). The bats diff is four lines, each changing only the model literal (normalised to `ID`, every `-` line pairs with an identical `+` line). Executed: the stdin prompts are byte-identical between the trees in both modes (Claim 58). The envelope-check paths produce identical output and exit code on both trees: an `is_error: true` envelope gives exit 1, `lite-review: call failed: is_error=True subtype=error_during_execution result=boom`, and non-JSON output gives exit 1. In both cases `diff` of main against head is empty.

**Evidence:** `scripts/lite-review.py:22`, `:47-53`, `:63-65`, `:100`, `:267-268`, `:289-291`; `$S/logs/diff-code.txt`, `$S/logs/diff-grep.txt`, `$S/logs/err-main.txt`, `$S/logs/err-head.txt`, `$S/logs/nojson-main.txt`, `$S/logs/nojson-head.txt`

---

## Claim 60: "The test stub still pins the model id: the end-to-end cases fail when the script sends any other id."

**Submitted by:** security-reviewer
**Location:** `test/lite-review-fix-drift-prompt.bats:24-27`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven end-to-end cases (1, 2, 5-9) failing when `DEFAULT_MODEL` is any string other than `claude-sonnet-5-5`, through the stub's exact-equality check, tested with two different ids. It does not establish that the direct stub cases (3, 4) or the closeout grep (10) detect a drift (they pass whatever the default is), and it does not establish that `claude-sonnet-5-5` is a valid live id.
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/lite-review-fix-drift-prompt.bats:24-27
expect=(-p --model claude-sonnet-5-5 --output-format json)
for i in 0 1 2 3 4; do
  [ "${args[$i]}" = "${expect[$i]}" ] || { echo "stub claude: argv[$i]=${args[$i]}" >&2; exit 64; }
done
```

The check is exact string equality, so any other id exits 64. Executed: `cd $S/<tree> && timeout 300 scripts/run-tests.sh test/lite-review-fix-drift-prompt.bats` ran at 2026-12-15T06:22:08Z. On `tree-head` it exits 0, 10 of 10 ok. On `tree-alt` (`claude-sonnet-5-5-20990101`) it exits 1, and on `tree-alt2` (`claude-opus-5-5`) it exits 1. In both of those runs, cases 1, 2 and 5-9 are `not ok` at their `[ "$status" -eq 0 ]` line, and cases 3, 4 and 10 are ok. bats did not print the stub's stderr, so the cause was confirmed by running each tree's script against the extracted test stub. `tree-alt` gives `stub claude: argv[2]=claude-sonnet-5-5-20990101` and exit 1, `tree-alt2` gives `stub claude: argv[2]=claude-opus-5-5` and exit 1, and `tree-head` gives exit 0, `FINDINGS: NONE`.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:21-36`, `:54-175`; `$S/logs/tests-tree-head.txt`, `$S/logs/tests-tree-alt.txt`, `$S/logs/tests-tree-alt2.txt`, `$S/logs/teststub-tree-head.txt`, `$S/logs/teststub-tree-alt.txt`, `$S/logs/teststub-tree-alt2.txt`

---

## Claim 61a: "The default `--timeout` of 600 s (unchanged) leaves about 10x headroom over the slowest measured Sonnet 5.5 call."

**Submitted by:** performance-reviewer
**Location:** `scripts/lite-review.py:273`
**Type:** Configuration / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 600 s default being unchanged by the diff and the ratio to the slowest of the ten Sonnet 5.5 replay envelopes (`duration_ms`). It does not establish the headroom on calls outside those ten ranges, on other hosts or at other load. It also does not cover the default model's predecessor: the Haiku 4.5 replay calls ran up to 200.5 s, about 3x headroom.
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/lite-review.py:273
ap.add_argument("--timeout", type=int, default=600, help="seconds per call")
```

This line is not among the diff's changed lines (Claim 59). The value reaches `subprocess.run(..., timeout=timeout_s)` at `:251`. Executed: `python3 -I -` read `duration_ms` from `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run{1..10}/raw-envelope.json` (exit 0). The ten calls took 18.5 to 56.4 s, and the slowest is run8 at 56,447 ms. 600 / 56.447 = 10.6.

**Evidence:** `scripts/lite-review.py:251`, `:273`; `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run8/raw-envelope.json`; `$S/logs/envelopes.txt`

---

## Claim 61b: "Even at the 192 KB cap the call should stay well under it, since wall time tracks output tokens and not input size."

**Submitted by:** performance-reviewer
**Location:** `scripts/lite-review.py:270-273`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the mechanism on the ten measured Sonnet 5.5 calls (21k-55k input tokens), where output tokens explain wall time and input adds little. It does not establish the behaviour at the 192 KB cap, which no call measured. A diff that size is roughly 2-4x the largest measured input, and it may draw more output tokens, which this mechanism says is what drives time.
**Legibility-target:** for-orchestrator-synthesis

Executed: the same envelope read, then `python3 -I -` with `statistics.linear_regression` (exit 0). Wall time against output tokens fits as `dur_s = 0.15 + 0.00680*out` with R² 0.992. Against input tokens alone, R² is 0.654. The residual of the output fit correlates 0.18 with input tokens. So on the measured range the claimed mechanism holds: about 6.8 s per 1k output tokens, and reaching 600 s would take about 88k output tokens against a measured maximum of 8,016. The conclusion about the 192 KB cap is an extrapolation. The critic says no capped-size call was measured, and none appears in the replay (paraphrased — no quote available because the statement covers an absence: the ten Sonnet envelopes' largest input is 54,655 tokens, run8). Output length at the cap, and any prefill cost at that size, would need a live call. Live calls are ruled out on this branch, so that part stays Unverifiable. It is not refuted, and the measured slope makes the conclusion plausible.

**Evidence:** `scripts/lite-review.py:270-273`; `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run{1..10}/raw-envelope.json`; `$S/logs/envelopes.txt`, `$S/logs/regression.txt`

---

## Claim 62: "The change stays inside the existing contract: no flag added, renamed or removed, no record field changed, no exit-code or output-line change. `--model` still overrides the default and still reaches `claude` as its own argv element."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/lite-review.py:238-248`; argparse block `:260-274`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the flag set and usage line, the `findings.json` key set and non-model values, the stdout lines and exit codes of a parsed run in both modes, the two failure paths, and `--model` override and argv placement, all compared main against 30cb8387 with a stub. It does not establish that the `--help` text is unchanged: it changed on purpose, with the new docstring notes and the new `--model` help line. It also does not establish that the `model` value in the record is unchanged when `--model` is omitted (it becomes `claude-sonnet-5-5`), or how a live model's replies change.
**Legibility-target:** for-orchestrator-synthesis

The only argparse change is the added `help=` keyword:

```python
# scripts/lite-review.py:267-268
ap.add_argument("--model", default=DEFAULT_MODEL,
                help="model id for the call (default: %(default)s)")
```

Executed: `timeout 30 python3 tree-{main,head}/scripts/lite-review.py --help` (both exit 0). `diff` shows only docstring prose and `--model MODEL` gaining `model id for the call (default: claude-sonnet-5-5)`. The usage line (`[-h] [--repo REPO] --range REV_RANGE [--mode {full,fix-drift}] [--model MODEL] [--out OUT] [--max-diff-kb MAX_DIFF_KB] [--timeout TIMEOUT]`) is identical. The stub run with a two-row reply (one parsable, one not) gave identical stdout on both trees in both modes: `diff logs/stdout-main-<m>.txt logs/stdout-head-<m>.txt` was empty, with exit 0 each. `findings.json` had the same keys (`findings, mode, model, n_findings, n_unparsed_rows, num_turns, parse_ok, range, tokens, unparsed_rows`) and the same values with `model` popped (diff exit 0). `model` reads `claude-haiku-4-5-20251001` on main and `claude-sonnet-5-5` at head. The failure paths match (Claim 59). With `--model 'x y --bare'`, both trees logged the value as one argv element right after `--model` (`[x y --bare]`), not split and not read as a flag.

**Evidence:** `scripts/lite-review.py:238-240`, `:260-274`, `:299-315`; `$S/logs/help-main.txt`, `$S/logs/help-head.txt`, `$S/logs/stdout-main-fix-drift.txt`, `$S/logs/stdout-head-fix-drift.txt`, `$S/logs/stdout-main-full.txt`, `$S/logs/stdout-head-full.txt`, `$S/logs/out-main-fix-drift/findings.json`, `$S/logs/out-head-fix-drift/findings.json`, `$S/logs/argv-head-override.txt`

---

## Claim 63: "The test pin still binds the default: the stub checks the id at argv position 2, and the end-to-end cases pass no `--model`. A default that drifts from the stub's literal therefore fails the suite."

**Submitted by:** api-consistency-reviewer
**Location:** `test/lite-review-fix-drift-prompt.bats:23-32`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub comparing zero-based `args[2]` with the literal, the absence of `--model` from every script invocation in the file, and the suite failing (exit 1, seven cases) under two drifted defaults. It does not establish detection by any other suite, and it does not establish that the literal itself is right, which is a matter for the replay's run files and not this test.
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/lite-review-fix-drift-prompt.bats:24-26
expect=(-p --model claude-sonnet-5-5 --output-format json)
for i in 0 1 2 3 4; do
  [ "${args[$i]}" = "${expect[$i]}" ] || { echo "stub claude: argv[$i]=${args[$i]}" >&2; exit 64; }
```
(excerpt ends :26; the enclosing stub heredoc continues to :36 — read: system-prompt, tools, persistence and MCP checks, then the reply.)

`expect[2]` is the id, so "position 2" is the zero-based index, the third argument, and the stub's message names it as `argv[2]`. A `grep` of the file's 8 `run python3 "$REPO_ROOT/scripts/lite-review.py"` lines (in seven cases) for `--model` found 0. Executed: the drifted trees fail the suite with exit 1, and the stub reports `argv[2]=<drifted id>` (Claim 60).

**Evidence:** `test/lite-review-fix-drift-prompt.bats:24-26`, `:55`, `:68`, `:108-109`, `:125`, `:138`, `:144`, `:159`, `:171`; `$S/logs/tests-tree-alt.txt`, `$S/logs/tests-tree-alt2.txt`, `$S/logs/teststub-tree-alt.txt`, `$S/logs/teststub-tree-alt2.txt`

---

## Claim 64: "`--help` takes the id from the constant through `%(default)s`, so the help text and the default cannot diverge, and the header prose does not repeat the id."

**Submitted by:** api-consistency-reviewer
**Location:** `scripts/lite-review.py:100`, `:267-268`
**Type:** Behavioral / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--help` line following `DEFAULT_MODEL` (shown under three values) and the absence of the id string from the docstring, which is the header and the `--help` description. It does not establish that the header's model *name* prose stays true. `:48-49` says it "moved to Sonnet 5.5", and `workflows/review-fix-loop.md:153` says "Its default model is Sonnet 5.5". Both would go stale with no test failure if the constant changed again.
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/lite-review.py:100
DEFAULT_MODEL = "claude-sonnet-5-5"
# scripts/lite-review.py:267-268
ap.add_argument("--model", default=DEFAULT_MODEL,
                help="model id for the call (default: %(default)s)")
```

Executed: `timeout 30 python3 <tree>/scripts/lite-review.py --help | grep -- '--model MODEL'` printed `(default: claude-sonnet-5-5)` on `tree-head`, `(default: claude-sonnet-5-5-20990101)` (wrapped across two lines) on `tree-alt`, and `(default: claude-opus-5-5)` on `tree-alt2`. `grep -n 'claude-sonnet-5-5\|haiku-4-5'` on the head `--help` output matched only line 100, the `--model` option line, so the docstring holds neither the new id nor the old one. The header names the model in words only (`:47-49`: "Model: DEFAULT_MODEL (--help shows it) ... it moved to / Sonnet 5.5 on the recall the fix-drift replay measured"), which is the residue named in the Scope line.

**Evidence:** `scripts/lite-review.py:47-53`, `:100`, `:267-268`; `$S/logs/help-head.txt`; the `--help` runs on `$S/tree-alt` and `$S/tree-alt2` (command output shown above, from the same probe as `$S/logs/tests-tree-alt*.txt`)

## Goal-Alignment Note
- Success criterion (restated verbatim): A report holding only a `## Submitted Claims` section in the code-fact-check skill's format, returned as your final message, with a verdict, verification mode and Scope line for each of the seven submitted claims.
- Answered: yes. Seven claims, numbered 58-64; claim 61 is split into 61a and 61b.
- Out of scope: harvesting fresh claims from the diff (Stage 1 covered it); the code-fact-check skill's "Claims Requiring Attention" section and the hallucination-log update (none was asked for, and there is no Incorrect verdict); live `claude` calls (forbidden), which leave 61b's cap behaviour Unverifiable.
- Escalate: nothing blocking. For synthesis: 61b is the one non-Verified verdict (the 192 KB-cap timeout behaviour is extrapolated, not measured). Claim 64's residue is the header and workflow model-name prose ("Sonnet 5.5"), which no test ties to the constant.
- Decisions I made: I split submitted claim 4 into 61a (Verified) and 61b (Unverifiable) because the parts' verdicts diverge. I read claim 5's "no output-line change" as the run's output lines, not `--help` text, and named the changed help text in its Scope. The tests ran on `git archive` copies, not in the checkout, because `run-tests.sh` writes `.bats/` at the repo root.
