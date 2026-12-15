Commit: 30cb8387

# API Consistency Review: feat/lite-review-pin-sonnet (final confirming pass)

**Scope:** `git diff main...HEAD` in `/workspace/.worktrees/wt-2026-12-15-lite-review-pin-sonnet` (merge base 5913dbe1, HEAD 30cb8387). The four `docs/reviews/*-p1.md` reports are context only and were not reviewed. Consumer-facing surfaces: `scripts/lite-review.py` (CLI flags and defaults, `--help`, the `findings.json` record), `test/lite-review-fix-drift-prompt.bats` (the argv contract pin), and `workflows/review-fix-loop.md` § Fix-commit drift check (lite).
**Date:** 2026-12-15
**Based on:** the Stage 1 fact-check summary for this pass (`fc-summary-final.md`: 57 claim clusters, 0 Incorrect, 0 Stale; every claim on the shipped surfaces Verified by all three replicates) and the pass-1 rubric `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md` (rows C8, C12, C13, C14).

## Baseline Conventions

- **CLI shape (argparse, `scripts/*.py`).** Kebab-case long flags. Optional flags have a `default=` and a lower-case `help=` fragment. The sibling `scripts/cross-model-review.py:396-418` names its pinned model in `default=` (`--judge`, `anthropic/claude-sonnet-5`) and prints no default in help. No `*.py` in the repo outside this diff uses `%(default)s` or `ArgumentDefaultsHelpFormatter`. I searched every `*.py` in the checkout except `archive/`.
- **Model selection for headless `claude` callers.** `lite-review.py` is the only script with a hard-coded model default. Before this branch it was a dated snapshot id (`claude-haiku-4-5-20251001`, `git show main:scripts/lite-review.py`). `test/skills/generate-reports.bash:206-209` passes `--model` only when `CLAUDE_MODEL` is set. Decision-log row 48 (`docs/decisions/log.md:71`) treats a model change on this script as "a flag, not new code".
- **Header and `--help` coupling.** `ArgumentParser(description=__doc__, formatter_class=RawDescriptionHelpFormatter)`, so the module docstring is the `--help` text. Header notes cite repo-relative paths (decision numbers, `test/...bats`, `docs/working/...`) and name internals (`FINDING_RE`, `PROMPT_FULL`).
- **Output record (`findings.json`).** Written only with `--out`. Fields: `mode`, `model` (the requested id, `args.model`), `range`, `parse_ok`, `n_findings`, `findings`, `n_unparsed_rows`, `unparsed_rows`, `tokens{}`, `num_turns`. Readers in the repo: `test/lite-review-fix-drift-prompt.bats` and archived run data. No wired loop caller passes `--out`.
- **Exit-code and envelope contract.** Exit 0 on a clean or partial parse, 2 on a parse failure, `sys.exit(msg)` on a failed envelope (`is_error` or `subtype`). The diff leaves all of these unchanged.
- **Wired callers.** `workflows/pr-prep.md:230` and `workflows/review-fix-loop.md:128` both run `~/.claude/scripts/lite-review.py --repo . --range <last-review-commit>..HEAD --mode fix-drift` with no `--model`, so both take `DEFAULT_MODEL`. `rg -n "lite-review\.py[^\n]*--model"` outside `runs/` and `archive/` finds no caller that passes `--model`.

## Name-Pattern Audit

The diff adds no public name: no flag, field, function, constant name, exit code or output line. It changes one constant's value and adds one help string. The audit covers the changed surfaces.

| New / changed surface | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `DEFAULT_MODEL = "claude-sonnet-5-5"` (value only; the name is unchanged) | constant / CLI default | old value `claude-haiku-4-5-20251001`; `--judge` default `anthropic/claude-sonnet-5`; row 48's `claude-sonnet-5` | `git show main:scripts/lite-review.py:249`, `scripts/cross-model-review.py:402`, `docs/decisions/log.md:71` | Consistent. Full Anthropic id form, no alias, as before. The dated-snapshot form is dropped (pass-1 C8, deferred). |
| `--model` `help="model id for the call (default: %(default)s)"` | CLI help string | `--range` "git diff range, e.g. ...", `--out` "directory for ... (optional)", `--timeout` "seconds per call" | `scripts/lite-review.py:263-273`, `scripts/cross-model-review.py:396-418` | Consistent with the lower-case noun-phrase style. It is the only help line that prints its default, which is pass-1 C13 (Won't-Fix); not re-raised. |
| Header "Model:" backend note | `--help` prose | the other "Backend notes" bullets (`NOT --bare`, `--strict-mcp-config`, envelope) | `scripts/lite-review.py:46-69` | Consistent. It uses the same bullet form and explains why, as its siblings do. |
| Stub expected argv `-p --model claude-sonnet-5-5 --output-format json` | test contract | the same five positions on main | `test/lite-review-fix-drift-prompt.bats:24` | Consistent. Only the id literal changed. Argc stays 11 and every position is still checked. |

## Findings

#### F1: The default change reaches every caller that omits `--model`, including installed copies in other repos

**Severity:** Informational
**Location:** `scripts/lite-review.py:100`, `scripts/lite-review.py:267-268`
**Move:** 3 (consumer contract: changing the default value of an optional parameter)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
 100  DEFAULT_MODEL = "claude-sonnet-5-5"
 267      ap.add_argument("--model", default=DEFAULT_MODEL,
 268                      help="model id for the call (default: %(default)s)")
```

Under move 3 this is a subtle contract change. Both wired callers (`workflows/pr-prep.md:230`, `workflows/review-fix-loop.md:128`) and any manual `--mode full` run omit `--model`, so all of them now get Sonnet 5.5. That means about 1.4 times the cost per call at list price, and a reply shape the parser does not always accept (2 of Sonnet 5.5's 44 replay rows were dropped; since 757c3a42 they are printed, not lost). The change is intended and disclosed in three places: the header (`:47-53`), the workflow sentence (`review-fix-loop.md:153-158`) and the research doc. The script ships together with the workflow that describes it, so one install updates both at once. The argv shape, the exit codes and the record fields are unchanged. The default for `full` changed too, with no measurement behind it. This repeats pass-1 C12 (Acknowledged) and C8, adds nothing new, and does not move the tier.

**Recommendation:** No change on this branch. The orchestrator can count this as a third independent pass reaching C12 and C8, with no new evidence.

#### F2: `findings.json`'s `model` field still records the requested id, which is now undated

**Severity:** Informational
**Location:** `scripts/lite-review.py:299-302`
**Move:** 8 (field contract: what a field means when its value can change underneath it)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
 299      record = {
 300          "mode": args.mode,
 301          "model": args.model,
 302          "range": args.rev_range,
```

The field's meaning has not changed: it was always the id that was asked for. What changed is that the value no longer pins a snapshot, so two records that both say `"model": "claude-sonnet-5-5"` could have been answered by different underlying models. The fact-check (scope note on `:298-322`) leaves open whether the envelope's `modelUsage` would show a change, and nothing in the loop writes the envelope to disk. This is pass-1 C8, deferred with a revisit trigger ("if a dated Sonnet 5.5 id appears"). It is not re-raised here.

**Recommendation:** None on this branch. If C8 is picked up later, an additive optional field (for example the envelope's served model, absent when the envelope lacks it) would keep the record backward-compatible.

#### F3: The unchanged install-route sentence in the same section uses wording pass 1 corrected in the research doc

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:170-171`
**Move:** 3 (documentation drift)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
 170  (note that with the check's result, where the loop records it). The script is installed
 171  at `~/.claude/scripts/` by both install routes (README and the devcontainer linker).
```

This sentence is older than the branch and the diff does not touch it. It sits in the section the diff edits, 12 lines below the changed Mechanics sentence. The fact-check flagged it to the orchestrator. `README.md:12-25` gives `install.sh` as the route, with two targets. `devcontainer-config/link-claude-home.sh:40-50` only symlinks `~/.claude/scripts` to the image's staged copy, which `devcontainer-config/install.sh:130-145` assembles. "Installed ... by the devcontainer linker" is therefore loose rather than wrong: the script does resolve at `~/.claude/scripts/` on both routes. Pass 1 tightened the same wording in the research doc (C3, A2). A reader of this file learns only where the script lives, which is true, so no consumer is misled into a wrong action.

**Recommendation:** Optional, and not owed by this branch: a later wording pass could say "by `install.sh` (README); in the devcontainer, `~/.claude/scripts` links to the copy in the image".

## Convergence and coverage notes

- **Pass-1 C13** (`--help` prints a default for `--model` only): re-checked by executing `--help` at 30cb8387. The output was `--model MODEL         model id for the call (default: claude-sonnet-5-5)`, and `--mode`, `--max-diff-kb` and `--timeout` still print no default. The Won't-Fix reason (the header points at `--help` so it does not repeat the id) still holds, since the header's line 47 reads `- Model: DEFAULT_MODEL (--help shows it) is the default for both modes.` Not re-raised.
- **Pass-1 C14** (decision-log row 37 still says "Haiku default", `docs/decisions/log.md:61`): still true at HEAD and still deferred to the owner. A reader reaching the script from the decision log gets the old default. The script's `--help` and the workflow are current.
- **Pass-1 A1 and C6** (the workflow's token range and partial matches): the fixed sentence now reads "A Sonnet 5.5 call in that replay read 21k–55k input tokens and cost about 20 cents on average at list price" and "(3 of the 7 only in part)". The fact-check verified both by execution, so this review does not re-verify them.
- The header's cross-reference `workflows/review-fix-loop.md, "Fix-commit drift check"` omits the heading's " (lite)" suffix (`review-fix-loop.md:125`). `workflows/pr-prep.md:233` uses the same short form ("review-fix-loop.md § Fix-commit drift check"), so this follows precedent and is not a finding.

## What Looks Good

- The change stays inside the existing contract: no flag added, renamed or removed, no record field changed, no exit-code or output-line change. `--model` still overrides the default and still reaches `claude` as its own argv element (`run_claude()`, `:238-248`). [unverified — submitted as claim; the stub's exact-argv check at `test/lite-review-fix-drift-prompt.bats:23-32` and the fact-check's executed 10-of-10 run are the evidence]
- The test pin still binds the default: the stub checks the id at argv position 2, and the end-to-end cases pass no `--model`. A default that drifts from the stub's literal therefore fails the suite. [unverified — submitted as claim; per the fact-check, 7 of 10 cases fail at ac72da8b and 10 of 10 pass at HEAD]
- `--help` takes the id from the constant through `%(default)s`, so the help text and the default cannot diverge, and the header prose does not repeat the id. [unverified — submitted as claim; executed here: `--help` printed `(default: claude-sonnet-5-5)`]
- The workflow text, which other repos read through the installed copy, cites the replay doc as "`docs/working/research-2026-12-15-fix-drift-replay.md` in claude-workflows". That follows the section's existing "in claude-workflows itself" convention (`:129-130`), so a reader in another repo is not sent to a path that does not exist there.

## Summary Table

| # | Finding | Severity | Location | Confidence | Legibility-target |
|---|---------|----------|----------|------------|-------------------|
| F1 | Default change reaches every caller without `--model`, including installed copies (disclosed; converges with C8 and C12) | Informational | `scripts/lite-review.py:100,267-268` | High | for-orchestrator-synthesis |
| F2 | `findings.json` `model` records the requested, now undated id (converges with C8) | Informational | `scripts/lite-review.py:299-302` | High | for-orchestrator-synthesis |
| F3 | Unchanged install-route sentence next to the edited one keeps the wording pass 1 tightened in the research doc | Informational | `workflows/review-fix-loop.md:170-171` | Medium | for-orchestrator-synthesis |

## Overall Assessment

The change is consistent with the script's established API. It changes one constant's value, which is the move decision-log row 48 describes as "a flag, not new code". It adds one help string in the file's existing style and documents the new default where consumers read it: `--help`, the script header and the workflow's Mechanics sentence. No consumer-facing name, field, flag, exit code or output line changes. The one contract-level effect, a new default for every caller that omits `--model` (including `full` mode and other repos at their next install), is intended, disclosed and already on the rubric as C8 and C12. There are no Breaking, Inconsistent or Minor findings. The three Informational notes are convergence and coverage notes for the orchestrator, and none asks this branch for a change.

## Goal-Alignment Note
- Success criterion (restated verbatim): A complete API consistency review in the api-consistency-reviewer skill's report format, returned as your final message, covering every consumer-facing surface the diff changes (the script's CLI flags and defaults, its `--help` text, its findings.json record, and the workflow text that documents the call).
- Answered: yes
- Out of scope: the four pass-1 report files (context only, per the brief). The rubric and the research doc are records, not consumer surfaces, so their claims were left to the fact-check.
- Escalate: nothing new. F3's sentence is the fact-check's own escalation, here only rated (loose, not wrong).
- Decisions I made: I treated the default change (F1) as Informational rather than Minor because it is the PR's stated intent and is disclosed on every surface a consumer reads. I did not re-raise pass-1 C8, C12 and C13, and recorded them as convergence instead. I ran `--help` once (argparse exits before any `claude` call); I ran no tests and made no live call.
