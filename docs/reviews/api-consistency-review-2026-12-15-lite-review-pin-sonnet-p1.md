Commit: 203369eb

# API Consistency Review — feat/lite-review-pin-sonnet

**Scope:** `git diff main...HEAD` (merge base 5913dbe1 to 203369eb): `scripts/lite-review.py`, `test/lite-review-fix-drift-prompt.bats`, `workflows/review-fix-loop.md`, `docs/working/research-2026-12-15-lite-review-pin-sonnet.md`
**Date:** 2026-12-15
**Based on:** Stage 1 fact-check, `docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md` (summary `fc-summary-p1.md`: 41 claims, 2 Incorrect, both doc-only)

## Baseline Conventions

Consumer-facing surfaces of `scripts/lite-review.py` and the conventions they follow, read at 203369eb:

- **CLI flags.** argparse, long `--kebab-case` flags, every one optional except `--range`. Defaults sit in the `add_argument` call. `--mode` (default `full`), `--max-diff-kb` (192) and `--timeout` (600) do not print their defaults in `--help`. Before this branch `--model` had no help text at all. The sibling `scripts/cross-model-review.py:398-414` follows the same style: help strings are prose, and a default is shown in prose only where the author chose to write it (`--max-usd (default 5.00)` in its docstring, :76). No script under `scripts/` used `%(default)s` before this branch.
- **Model ids.** The sibling pins a model as a flag default with an undated id: `cross-model-review.py:402` `--judge default="anthropic/claude-sonnet-5"` (OpenRouter namespace). The old `DEFAULT_MODEL` was a dated snapshot id (`claude-haiku-4-5-20251001`). There is no repo rule requiring dated ids.
- **Callers.** Two call sites in the repo, both `--mode fix-drift` and neither with `--model` (`workflows/pr-prep.md:230`, `workflows/review-fix-loop.md:128`, kept that way by the closeout-A10 test, `test/lite-review-fix-drift-prompt.bats:177-194`). So every wired call takes `DEFAULT_MODEL`. Installed copies under `~/.claude/scripts/` and `~/.claude/workflows/` change only when the install is re-run.
- **Output contract.** stdout lines `lite-review [MODE]: ...`, exit codes 0/2/non-zero via `sys.exit(str)`, and with `--out` a `findings.json` record (`mode, model, range, parse_ok, n_findings, findings, n_unparsed_rows, unparsed_rows, tokens, num_turns`) plus `raw-envelope.json`. The diff leaves all of this unchanged. Only the *value* of `record["model"]` on a default run changes.
- **Docs of the call.** The script's docstring is its `--help` description (`RawDescriptionHelpFormatter`). The workflow's "Mechanics" sentence is the user-facing description of the call (model, flags, cost). `pr-prep.md` defers to it and names no model.

## Name-Pattern Audit

The diff adds no new public name: no flag, field, constant, exit code or output line. `DEFAULT_MODEL` and `--model` already existed. The rows below audit the changed public values and strings, since those are what consumers see.

| New / changed item | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `DEFAULT_MODEL = "claude-sonnet-5-5"` (value) | flag default (model id) | `claude-haiku-4-5-20251001` (old value); `--judge` default `anthropic/claude-sonnet-5` | `scripts/lite-review.py:100` (main), `scripts/cross-model-review.py:402` | Consistent. An undated id as a pinned default has precedent in the sibling. The move from a dated snapshot is deliberate and stated in the header (:48). See F3 for the record-side consequence. |
| `--model` help `"model id for the call (default: %(default)s)"` | CLI help string | `--timeout` "seconds per call", `--repo` "path to the git repo (read-only use)", `--judge` "pinned judge model for stage-2 matching" | `scripts/lite-review.py:263-273`, `scripts/cross-model-review.py:398-414` | Consistent in wording (lower-case noun phrase, no trailing period). `%(default)s` is the first in `scripts/`; see F2. |
| `"model"` field in findings.json | record field (unchanged name, changed default value) | `mode`, `range` (both echo argv) | `scripts/lite-review.py:299-315` | Consistent. Still echoes the requested argv value like its neighbours. |
| Stub expectation `--model claude-sonnet-5-5` | test contract | the old literal, same position | `test/lite-review-fix-drift-prompt.bats:24,78,86,89` | Consistent. Same exact-argv shape, eleven args, all four literals moved. |

## Findings

#### F1. The workflow's cost sentence gives the Sonnet 5.5 token range without saying it is Sonnet's

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:156-157`
**Move:** 3 (consumer contract: documentation of the call)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
```
and 2 for Haiku 5.5. A call in that replay read 21k–55k input tokens and cost about 20
cents at list price, 1.4 times Haiku 4.5
```

This sentence is the only place a user of the installed workflow learns what one fix-drift call costs, and it replaces the old "~10–15k tokens/call" figure. "A call in that replay" covers all three models' thirty calls, but 21k–55k is the range of the ten Sonnet 5.5 calls only. The Haiku 4.5 calls read 15.7k–41.9k (fact-check Claim 36, Mostly accurate). The cost clause right after it is Sonnet-specific, so a reader can mistake the token range for a per-replay figure that holds whatever model they pass with `--model`.

**Recommendation:** Write "A Sonnet 5.5 call in that replay read 21k–55k input tokens …". That is a one-word fix that also matches how the cost clause already reads.

#### F2. `--model` is the only flag whose `--help` prints its default

**Severity:** Informational
**Location:** `scripts/lite-review.py:266-273`
**Move:** 7 (asymmetry within one parser) / 1 (baseline)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
```
    ap.add_argument("--mode", choices=["full", "fix-drift"], default="full")
    ap.add_argument("--model", default=DEFAULT_MODEL,
                    help="model id for the call (default: %(default)s)")
```

Observed `--help` output at 203369eb: `--model MODEL         model id for the call (default: claude-sonnet-5-5)`, while `--mode {full,fix-drift}`, `--max-diff-kb` and `--timeout` print no default. Printing the default from the constant is the right call here: it lets the header say "(--help shows it)" without restating the id, so the two cannot drift. It does create an uneven help screen, though. The default that matters most to a manual user, `--mode full`, which the header calls "the default for a manual run only", is the one still not shown. This is not a naming finding, so no precedent line applies. For the record, no script under `scripts/` used `%(default)s` before this branch.

**Recommendation:** Optional. Add `help="... (default: %(default)s)"` to `--mode` (and optionally `--max-diff-kb` and `--timeout`) so the help screen is uniform, or leave it as is. Nothing here is out of step with the sibling script.

#### F3. findings.json `model` records the requested id, which is no longer a snapshot pin

**Severity:** Informational
**Location:** `scripts/lite-review.py:100`, `scripts/lite-review.py:299-302`
**Move:** 3 (consumer contract of the record) / 8 (what the field means)
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
```
DEFAULT_MODEL = "claude-sonnet-5-5"
```
```
    record = {
        "mode": args.mode,
        "model": args.model,
        "range": args.rev_range,
```

Before this branch a default run's `findings.json` carried `claude-haiku-4-5-20251001`, a dated snapshot, so the record alone named the model that answered. With the undated id, the record says what was *asked for*. The research doc (Gotchas) relies on the envelope's `modelUsage` to say what answered, and `raw-envelope.json` is written alongside `findings.json` under `--out`, so the information is not lost. The two files now carry different meanings for "model", though, and nothing in the header or the `--out` help says which to read. No in-repo consumer reads `record["model"]` today (only the replay's run directories hold such records), so the impact is on future comparisons across runs, such as a second replicate the research doc mentions.

**Recommendation:** Optional. Note in the header's Model bullet that `findings.json`'s `model` is the requested id and `raw-envelope.json`'s `modelUsage` names the one that answered. Or add a `served_models` field (the `modelUsage` keys) to the record. The second option is an additive field, so it is backward-compatible.

#### F4. Decision-log row 37 still says "Haiku default" for this script

**Severity:** Informational
**Location:** `docs/decisions/log.md:61`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
| 37 | 2026-08-20 | **The lite review path's loop consumer runs on the Claude subscription, not OpenRouter.** New `scripts/lite-review.py`: headless `claude -p` (Haiku default, custom `--system-prompt`, `--tools ""`, empty non-repo cwd → no CLAUDE.md discovery, ~7.5k-token harness overhead vs ~33k default; NOT `--bare`, which disables OAuth).
```

The row is dated history and owner-owned, and the branch's research doc already routes an addendum to the dev cycle ("For the dev cycle", second bullet, together with the missing `--strict-mcp-config`). I list it here only so synthesis knows the drift is known and deliberately left for the owner, not missed. The workflow and the header, which are the live descriptions of the call, are both updated.

**Recommendation:** None for this branch. The dev cycle carries the row-37 and row-92 addenda the research doc proposes.

#### F5. The default change reaches `full` mode and other repos' installed copies, and the research doc's rollback route is wrong

**Severity:** Informational
**Location:** `scripts/lite-review.py:47-53`; `docs/working/research-2026-12-15-lite-review-pin-sonnet.md` (Rollback line, Gotchas)
**Move:** 3 (subtle breaking change: changed default of an optional parameter) / 6 (versioning)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
- Model: DEFAULT_MODEL (--help shows it) is the default for both modes.
```
```
  fix-drift only: `full` takes the same default with no measurement behind
  it.
```
```
Rollback: `git revert -m 1` of this branch's merge commit restores the old default, tests and sentence together; then re-run the install (`install.sh` or the devcontainer linker) so `~/.claude/scripts/lite-review.py` and `~/.claude/workflows/review-fix-loop.md` follow.
```

Under move 3, changing an optional parameter's default is a subtle breaking change. Here argv, output format, exit codes and the record's shape are unchanged. What changes for any caller that omits `--model` is the model, the recall and the cost (about 1.4 times). That covers both wired callers, any manual `full` run, and every other repo once it re-installs. The header states this for `full` (:51-53), and the workflow states it for fix-drift, so the change is documented where consumers read. The script has no version, so nothing to bump. One caveat for synthesis is already owned by the fact-check: the rollback line's "or the devcontainer linker" is Incorrect (Claim 14). The linker only re-points symlinks at the baked `/opt/claude-workflows`, so a devcontainer consumer needs an image rebuild. That affects how a consumer would revert this default, so I note it here without re-verifying.

**Recommendation:** None beyond the fact-check's Claim 14 and Claim 22 corrections to the research doc.

## What Looks Good

- The help output and the header agree. Running `python3 scripts/lite-review.py --help` at 203369eb printed `(default: claude-sonnet-5-5)`, which matches `DEFAULT_MODEL` at :100, so the header's "(--help shows it)" claim holds. This was observed directly, not taken from the author.
- No flag, field, exit code or output line was renamed, added or removed, and the findings.json record keeps its shape (diff read in full; `scripts/lite-review.py:299-315`).
- The test contract stayed exact-argv: all four literals moved together, and the stub still checks eleven positions (`test/lite-review-fix-drift-prompt.bats:22-32`). The claim that the full suite passes, 132 of 132, comes from the research doc and was not re-run by this reviewer `[unverified — submitted as claim]`.
- The workflow sentence keeps the flag list it documents in step with `run_claude()` (`--strict-mcp-config` and no `--bare`), and marks its cross-repo citation "in claude-workflows", matching `pr-prep.md:329`'s convention for pointers into this repo.
- The `full`-mode sentence (:22) no longer names a specific model as "just a flag", so it will not go stale at the next model move.
- That `claude-sonnet-5-5` is a complete id with no date suffix rests on the replay envelopes and a skill table not present on disk (fact-check Claim 7b, Unverifiable) `[unverified — submitted as claim]`.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Workflow token range is Sonnet-only but unlabelled | Minor | `workflows/review-fix-loop.md:156-157` | High |
| F2 | Only `--model` prints its default in `--help` | Informational | `scripts/lite-review.py:266-273` | High |
| F3 | findings.json `model` is the requested id, not the served snapshot | Informational | `scripts/lite-review.py:100,299-302` | Medium |
| F4 | Decision-log row 37 still says "Haiku default" (routed to dev cycle) | Informational | `docs/decisions/log.md:61` | High |
| F5 | Default change reaches `full` and installed copies; rollback route per fact-check Claim 14 | Informational | `scripts/lite-review.py:47-53`; research doc Rollback | High |

## Overall Assessment

The change is consistent with the script's and the sibling script's API conventions. No consumer-facing name, argv shape, output line, exit code or record field changes. The one contract change is the value of an optional default, which the header and the workflow both document. The only item worth fixing before merge is F1, a one-word clarification in the shipped workflow text so the per-call token figure is not read as model-independent. F2 and F3 are optional polish, and F4 and F5 are coverage notes for synthesis, already owned by the dev cycle or the fact-check. Consumer impact is cost and recall on default runs only, and it reaches other repos at their next install.

## Goal-Alignment Note
- Success criterion (restated verbatim): A complete API consistency review in the api-consistency-reviewer skill's report format, returned as your final message, covering every consumer-facing surface the diff changes (the script's CLI flags and defaults, its `--help` text, its findings.json record, and the workflow text that documents the call).
- Answered: yes
- Out of scope: the correctness of the replay's 7/0/2 scoring and the research doc's prose errors (Claims 14, 22: fact-check's lane); live behaviour of the new id with `--strict-mcp-config` (no live call allowed); test suite not re-run (no API surface depends on it).
- Escalate: F1 to the author as the one fix; fact-check Claims 14 and 22 in the research doc; the decision-log row 37/92 addenda to the dev cycle (F4).
- Decisions I made: treated the changed default value and the help string as the "names" for the audit, since the diff adds no new public name; did not apply the naming-precedent line to F2/F3 because neither is a naming finding; ranked F1 Minor rather than Inconsistent because it is ambiguous wording, not a wrong contract.
