Commit: 30cb8387

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-lite-review-pin-sonnet (branch `feat/lite-review-pin-sonnet`)
**Scope:** `git diff main...HEAD` at 30cb8387 (merge base 5913dbe1), except the four `docs/reviews/*-2026-12-15-lite-review-pin-sonnet-p1.md` pass-1 reports (context only); plus the commit messages of `git log main..HEAD`
**Checked:** 2026-12-15
**Total claims checked:** 44
**Summary:** 40 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) exists and was consulted. No claim below matches a logged pattern, and no Incorrect verdict was found, so the log needs no entry. The checkout is read-only for this pass, so nothing was written to it in any case.

Executed-evidence files. All are in `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-lite-review-pin-sonnet/fc-final-r3/`. The working directory is `/workspace/.worktrees/wt-2026-12-15-lite-review-pin-sonnet` unless a row says otherwise.
- E1 `stats.py` → `stats.out`: per-run input tokens, uncached input, cache reads, cost, `modelUsage` keys, `findings.json` model, `is_error`/`subtype` for all 30 replay envelopes. Run 2026-12-15T06:04:59Z, exit 0.
- E2 `fit.py`: least-squares fit of the Sonnet 5.5 envelope costs on cache-write and output tokens, plus the `git diff <range>` size for each range. Run 2026-12-15 ~06:05Z, exit 0. The output was quoted inline: fit $4.000/Mtok cache write, $10.000/Mtok output, residuals 0; input share 0.674–0.787; range 8 diff 95,046 bytes (`wc -c`).
- E3 `python3 scripts/lite-review.py --help` → `help.out`, `help.ts`. Run 2026-12-15T06:06:17Z, exit 0.
- E4 `scripts/run-tests.sh test/lite-review-fix-drift-prompt.bats` → `tests.out`, `tests.ts`. Run 2026-12-15T06:06:17Z, exit 0, 10/10 ok.
- E5 `scripts/run-tests.sh` on the nine suites the research doc names → `suites.out`, `suites.ts`. Run 2026-12-15T06:08:23Z, exit 0, 132 `ok`, 0 `not ok`. The first try hit another session's checkout lock and was retried.
- E6 `scripts/hermeticity-lint --root .` → `lint.out`, `lint.ts`. Run 2026-12-15T06:07:10Z, exit 0. `scripts/confine-tests.sh --probe` → `confine.out`, exit 3.
- E7 red/green: `git archive <c>` into `tree-<c>/` in the scratch dir, then `scripts/run-tests.sh test/lite-review-fix-drift-prompt.bats` from that tree → `red-ac72da8b.out`/`.ts` (2026-12-15T06:09:23Z, exit 1, 3 ok, 7 not ok: cases 1, 2, 5–9) and `red-e48e454c.out`/`.ts` (2026-12-15T06:09:25Z, exit 0, 10 ok).

---

## Claim 1: "Delivery mode: ... written once to a scratch file (63 KB: the rules for agents, the PR's intent, the prior finding, the diff at 203369eb, the commit messages and the enclosing files)"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file's size; does not establish that every agent read the whole file.
**Legibility-target:** for-orchestrator-synthesis

The pass-1 shared file is `review/shared-p1.md`, 63,306 bytes (`ls -la`: `-rw-r--r-- 1 node node 63306 Dec 14 21:45 shared-p1.md`).

**Evidence:** `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-lite-review-pin-sonnet/review/shared-p1.md`

---

## Claim 2: Scope line: "fact-check k=1 ... Stage 2.5 does not run on a loop pass"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the code-review skill says about k and Stage 2.5 on a `--loop-pass`; does not establish how pass 1 was actually dispatched.
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:20`: "(k=1 on `--loop-pass` passes, decision 031; ...)". At Stage 2.5's skip conditions (`skills/code-review/SKILL.md:1038`): "On a `--loop-pass`, skip it too".

**Evidence:** `skills/code-review/SKILL.md:20`, `skills/code-review/SKILL.md:1037-1038`

---

## Claim 3: A1: "`workflows/review-fix-loop.md:156-157` said 'A call in that replay read 21k–55k input tokens': that is the range of the ten Sonnet 5.5 calls; the Haiku 4.5 calls read 15,691 to 41,947", Status "Fixed (dad18359)", note "The sentence now reads 'A Sonnet 5.5 call in that replay' and 'about 20 cents on average'"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:33`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two token ranges and what dad18359 changed in the sentence; does not establish whether the fix also needed to name a Haiku range (it does not name one).
**Legibility-target:** for-orchestrator-synthesis

E1 gives Haiku 4.5 inputs from 15,691 to 41,947 and Sonnet 5.5 inputs from 21,043 to 54,655. In `git diff 203369eb dad18359 -- workflows`, `-and 2 for Haiku 5.5. A call in that replay read 21k–55k input tokens and cost about 20` becomes `+default until 2026-12-15) and 2 for Haiku 5.5. A Sonnet 5.5 call in that replay read` / `+21k–55k input tokens and cost about 20 cents on average at list price, 1.4 times Haiku 4.5`.

**Evidence:** `workflows/review-fix-loop.md:156-157`, E1 `stats.out`

---

## Claim 4: A2: Rollback named "the devcontainer linker"; "`devcontainer-config/link-claude-home.sh` only re-points symlinks at the copy in the image"; Status "Fixed (dad18359)", note "re-run `install.sh` and, for the devcontainer target, rebuild the image"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:34`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the linker's role and dad18359's new Rollback text; does not establish that the cc-isolated launcher rebuilds on its own after a re-bless (the line tells the reader to rebuild, which is safe either way).
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/link-claude-home.sh:14-17`: "The payload is baked into the image at /opt/claude-workflows ... and symlinked into the volume here, at every container start." `:50`: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)`. dad18359 changes the Rollback line to "then re-run `install.sh` (for the devcontainer target, then rebuild the image: the linker only re-points symlinks at the copy in the image)" (research doc :68).

**Evidence:** `devcontainer-config/link-claude-home.sh:14-23`, `devcontainer-config/link-claude-home.sh:50`, `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:68`

---

## Claim 5: A3, C1, C3, C4, C6 Status "Fixed (dad18359)" (thirty→ten calls; "three more cases"→calls in two cases; install-route wording; rg-hit wording; "3 of the 7 only in part")

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:35`, `:43`, `:45`, `:46`, `:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether dad18359 makes each named edit; whether the new C4 wording is complete is a separate question (Claim 25).
**Legibility-target:** for-orchestrator-synthesis

`git diff 203369eb dad18359` shows each edit. A3: `-... the replay's thirty calls went through` → `+... the replay's ten Sonnet 5.5 calls went through`. C1: `+... three more calls, in two test cases, run the stub directly with the id`. C3: `-(..., copied by both install routes)` → `+... install.sh copies it there; its devcontainer target stages it for the image instead`. C4: `-the code-review skill's critic-tier table` → `+the code-review skill's critic model selection section (its table and the "Never run a critic on haiku" rule under it ...)`. C6: `+fix diff alone was enough to show (3 of the 7 only in part)`. The replay doc agrees that 3 of Sonnet's 7 are partial: `docs/working/research-2026-12-15-fix-drift-replay.md:18` "| 7 / 25 (28%) | 4 / 3 |".

**Evidence:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:13`, `:57`, `:94`, `:102`, `workflows/review-fix-loop.md:155`, `docs/working/research-2026-12-15-fix-drift-replay.md:18`

---

## Claim 6: C2 Won't-Fix: "dad18359's message and the research doc carry the correct wording"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the presence of the corrected wording; does not establish that a reader of ac72da8b's message will find it.
**Legibility-target:** for-orchestrator-synthesis

dad18359's message: "The test file has three direct stub calls in two test cases, not three cases." Research doc :13: "three more calls, in two test cases".

**Evidence:** commit dad18359 message, `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:13`

---

## Claim 7: C5 Acknowledged: the bundled `claude-api` skill's table, "cached 2026-11-03, row 'Claude Sonnet 5.5, `claude-sonnet-5-5`'"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the table as this session loaded it (bundled skill version 2.1.347); does not establish its on-disk path in the user's install.
**Legibility-target:** for-orchestrator-synthesis

Loading the `claude-api` skill gave the heading "## Current Models (cached: 2026-11-03)", the row "| Claude Sonnet 5.5 | `claude-sonnet-5-5` | 1M | $2.00 | $10.00 |", and the rule "Use only the exact model ID strings from the table - they are complete as-is; never append date suffixes".

**Evidence:** bundled skill `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/claude-api` (SKILL.md, "Current Models")

---

## Claim 8: C7, C12, C13, C14, C15 line pins (`workflows/review-fix-loop.md:129-130`; header "lines 51-53"; `scripts/lite-review.py:266-273`; `docs/decisions/log.md:61`; `scripts/lite-review.py:276`)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:49`, `:54`, `:55`, `:56`, `:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each pin's text at 30cb8387; does not establish that the pins stay stable after later edits.
**Legibility-target:** for-orchestrator-synthesis

`workflows/review-fix-loop.md:129-130`: "in claude-workflows itself the script is `scripts/lite-review.py`". `scripts/lite-review.py:51-53`: "The replay ran / fix-drift only: `full` takes the same default with no measurement behind / it." `scripts/lite-review.py:266`: `ap.add_argument("--mode", choices=["full", "fix-drift"], default="full")`. `:273`: `ap.add_argument("--timeout", type=int, default=600, help="seconds per call")`. Line 268 is the only `%(default)s`. `docs/decisions/log.md:61` is row 37: "(Haiku default, custom `--system-prompt`, ...". `scripts/lite-review.py:276`: `diff = sh(["git", "diff", args.rev_range], cwd=args.repo)`.

**Evidence:** `workflows/review-fix-loop.md:129-130`, `scripts/lite-review.py:51-53`, `scripts/lite-review.py:266-276`, `docs/decisions/log.md:61`

---

## Claim 9: C9 and the research doc's cost note: every prompt token is billed as a 1h cache write, "`cacheReadInputTokens` 0 in all thirty replay envelopes"; "under Sonnet 5.5 input is 67 to 79% of a call's cost, so about a third of each call pays for an unread cache entry"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:51`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 30 committed envelopes and the fitted rates; does not establish whether the headless CLI can skip the cache write (the row says this is unknown).
**Legibility-target:** for-orchestrator-synthesis

In E1, `cache_read_input_tokens` is 0 and `modelUsage.*.cacheReadInputTokens` is 0 in all 30 envelopes. In `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/raw-envelope.json` the 1h write equals the whole cache creation: `"cacheCreationEphemeral1hInputTokens": 48974` with `"cacheCreationInputTokens": 48974`. In E2 the input share is 0.674–0.787 at a fitted $4/Mtok input. The list price is $2 (Claim 7's table), so half of the input cost is premium, 34–39% of a call: "about a third".

**Evidence:** `runs/fix-drift-replay-2026-12-15/*/run*/raw-envelope.json`, E1, E2

---

## Claim 10: C10 "the largest measured call cost $0.30 for a 95 KB diff, and the reviewer's estimate at the 192 KB cap is about 47 cents"; C11 "about 15k fixed tokens per Sonnet 5.5 call"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:52-53`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the measured figure and reproduces the reviewer's extrapolation; does not make the extrapolation a measurement. "95 KB" is decimal kB of `git diff` bytes. The script's cap counts characters/1024, so in the script's own units that diff is 92 KB.
**Legibility-target:** for-orchestrator-synthesis

E1: the most expensive Sonnet run is run 8, $0.298776. E2: its range `43492dba..2857de7b` diffs to 95,046 bytes. A refit of prompt tokens on diff bytes gives 0.426 tokens/byte with an intercept of 14,848 tokens ("about 15k"). That is 98,660 tokens at the 196,608-byte cap, which comes to $0.39 at $4/Mtok, plus about $0.08 of output: about $0.47.

**Evidence:** `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run8/raw-envelope.json`, `scripts/lite-review.py:270-282`, E1, E2

---

## Claim 11: Considered Overrides, "Prior finding" cell: "`scripts/lite-review.py:68` `DEFAULT_MODEL` pins a dated Haiku id where the sibling script uses an alias; `--model` passed unvalidated"; quoted Reason "A convention split, not a break: the alias resolves..., the dated pin keeps the loop's fix-drift results reproducible, `--model` reaches argv as its own element, and a bad id fails loud through the envelope check"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:65`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row's paraphrase and quote against `docs/reviews/override-log.md:932`; does not judge the departure itself.
**Legibility-target:** for-author

The quoted Reason matches the log, with one elision ("`is_error`" is dropped from its end). The "Prior finding" paraphrase moves where the alias comes from. The log row says: "pins the dated `claude-haiku-4-5-20251001` while decision log row 48 suggests the bare alias `claude-sonnet-5`" (`docs/reviews/override-log.md:932`). Its source, A11, says the same: "while the docs recommend the bare alias `claude-sonnet-5`" (`docs/reviews/code-review-rubric-2026-09-12-main-questions-closeout.md:32`). Neither names a sibling script. The sibling `scripts/cross-model-review.py:402` does carry an alias, but it is an OpenRouter judge id (`default="anthropic/claude-sonnet-5"`), not a `--model` default. Precise version: "where decision-log row 48 suggests the bare alias `claude-sonnet-5`".

**Evidence:** `docs/reviews/override-log.md:932`, `docs/reviews/code-review-rubric-2026-09-12-main-questions-closeout.md:32`, `scripts/cross-model-review.py:402`

---

## Claim 12: Confirmed Good rows: `findings.json:3` `"model": "claude-sonnet-5-5",`; `rg -n 'claude-haiku-4-5' test scripts` → 0 matches; `scripts/lite-review.py:268` help prints `(default: claude-sonnet-5-5)`; 7 of 10 fail at ac72da8b and 10 of 10 pass at e48e454c; 132 of 132 on the nine suites

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:73-76`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's evidence re-run at 30cb8387 (E3–E7); does not establish a live `claude` call.
**Legibility-target:** for-orchestrator-synthesis

`sed -n 3p runs/.../claude-sonnet-5-5/run1/findings.json` prints `  "model": "claude-sonnet-5-5",`. `rg -n 'claude-haiku-4-5' test scripts` exits 1 with no output. E3 `help.out:100`: `--model MODEL         model id for the call (default: claude-sonnet-5-5)`. E7 gives 3 ok / 7 not ok at ac72da8b and 10 ok at e48e454c. E5 gives 132 ok, exit 0.

**Evidence:** `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/findings.json:3`, `scripts/lite-review.py:267-268`, E3, E5, E7

---

## Claim 13: "one constant, `DEFAULT_MODEL`, is the `--model` default for both modes ... The header (which is also the `--help` text) named no default model and no cost. Its backend note ... dates from the script's first commit (ad33ce201, 2026-08-20, decision-log row 37), when the default was Haiku 4.5."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:12`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the constant's use, the main-side header, and the history; does not establish anything about the header text beyond the model and cost.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lite-review.py:267` `ap.add_argument("--model", default=DEFAULT_MODEL,`. `--mode` does not select the model (`:284-287`). `ArgumentParser(description=__doc__` is at `:261`. On main, the header names only "a Sonnet pass" (`git show main:scripts/lite-review.py`, line 22), not a default or a cost. `git log --diff-filter=A` gives `ad33ce201 2026-08-20`. At that commit: `DEFAULT_MODEL = "claude-haiku-4-5-20251001"` and "Measured overhead ~7.5k tokens vs ~33k default." `git log -S'7.5k'` shows only that commit.

**Evidence:** `scripts/lite-review.py:100`, `scripts/lite-review.py:261-287`, `docs/decisions/log.md:61`

---

## Claim 14: "a PATH-stub `claude` that accepts exactly eleven arguments and compares the first five ...; three more calls, in two test cases, run the stub directly with the id. Four literals in all. The end-to-end cases run the script with no `--model`, so they pass only when `DEFAULT_MODEL` equals the stub's id"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub's checks and the pin, executed (E7); does not establish anything about the stub's handling of positions 5–10 beyond what is quoted.
**Legibility-target:** for-orchestrator-synthesis

`test/lite-review-fix-drift-prompt.bats:23-27`: `[ "${#args[@]}" -eq 11 ] ...` / `expect=(-p --model claude-sonnet-5-5 --output-format json)` / `for i in 0 1 2 3 4; do`. There are direct calls at `:78`, `:86` and `:89` in two `@test` blocks (`:75`, `:83`), plus the literal at `:24`: four in all. No end-to-end `run python3 ... lite-review.py` line passes `--model`, and E7 fails 7 cases when the script's default differs.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:12-92`, E7

---

## Claim 15: Quoted replay line 18 and "the run files agree: ... `findings.json` line 3 is `"model": "claude-sonnet-5-5",`, and that run's `raw-envelope.json` has `claude-sonnet-5-5` as the only key of `modelUsage`. The bundled `claude-api` skill's model table (cached 2026-11-03) lists the same id ... and says its ids are complete without a date suffix."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:21-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers run 1 and the table this session loaded; does not establish that the undated id will always serve the same model.
**Legibility-target:** for-orchestrator-synthesis

`sed -n 18p docs/working/research-2026-12-15-fix-drift-replay.md` prints the quoted row exactly. E1 shows run 1's `modelUsage` keys as `['claude-sonnet-5-5']` (in fact for all ten Sonnet runs). For the table, see Claim 7.

**Evidence:** `docs/working/research-2026-12-15-fix-drift-replay.md:18`, `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/raw-envelope.json`, E1

---

## Claim 16: "whose ten Sonnet 5.5 calls read 21,043 to 54,655 input tokens (the Haiku 4.5 calls 15,691 to 41,947 on the same ranges)"; "range 1: 37,277 against 48,976 input tokens for the same prompt"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:32-33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the input-token figures (uncached + cache creation + cache read) from the envelopes; does not establish that the prompt bytes were identical, though both runs used the same driver and range.
**Legibility-target:** for-orchestrator-synthesis

E1 gives Sonnet 5.5 a minimum of 21,043 (run 3) and a maximum of 54,655 (run 8), and Haiku 4.5 15,691 (run 3) to 41,947 (run 8). Range 1 is 37,277 (Haiku 4.5) against 48,976 (Sonnet 5.5). `runs/fix-drift-replay-2026-12-15/run.sh.txt` runs the same ten ranges for each model.

**Evidence:** `runs/fix-drift-replay-2026-12-15/run.sh.txt`, E1

---

## Claim 17: Cost: "Sonnet 5.5 $1.95 over ten calls, $0.12 to $0.30 a call, mean $0.195; Haiku 4.5 $1.35, mean $0.135. So about 20 cents a fix batch against 14, 1.4 times, about 6 cents more. Constraint S7 ... does not gate an increase. Constraint S2 ... is not touched"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:37`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list-price arithmetic and the constraint texts; does not establish subscription-quota cost.
**Legibility-target:** for-orchestrator-synthesis

E1: Sonnet sum 1.951214, mean 0.1951, min 0.1228, max 0.2988. Haiku 4.5 sum 1.35263, mean 0.1353. Ratio 1.4425. `docs/constraints.md:21`: "S7: ... a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check." `:16`: "S2: ... add no new mandatory agent dispatch per pass". The diff adds no call.

**Evidence:** `docs/constraints.md:16`, `docs/constraints.md:21`, E1

---

## Claim 18: Invariants: the headless call's flags do not change; the stub stays exact-argv; `--model` still overrides the default

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:41-44`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `run_claude()`'s argv and envelope check as unchanged by this diff; does not establish the CLI's behaviour for those flags (no live call).
**Legibility-target:** for-orchestrator-synthesis

The only code hunks in `git diff main...HEAD -- scripts/lite-review.py` are the docstring, `:100` and `:267-268`. `run_claude()` (`:234-257`) and the envelope check (`:289`, `if env.get("is_error") or env.get("subtype") != "success":`) are untouched. The test diff changes only the four id literals. E4 passes.

**Evidence:** `scripts/lite-review.py:234-291`, `test/lite-review-fix-drift-prompt.bats:20-37`, E4

---

## Claim 19: "The sibling unit `fix/lite-review-unparsed-rows` (757c3a42) changed the same three files"; FP-211 "fixed at 757c3a42"; "Sonnet 5.5 also wrote rows the parser drops (2 of its 44 in the replay)"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:48`, `:53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the history and counts; "the same three files" holds as a subset (757c3a42 also changed `test/lite-review-grammar.bats` and docs).
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat 757c3a42^1 757c3a42 -- scripts test workflows` lists `scripts/lite-review.py`, `test/lite-review-fix-drift-prompt.bats`, `test/lite-review-grammar.bats`, `workflows/review-fix-loop.md`. The replay doc at line 99 says: "Sonnet 5.5 2 (run 10)" dropped, and the replies hold "13, 41 and 44" at line 105.

**Evidence:** `docs/failure-patterns.md:353`, `docs/working/research-2026-12-15-fix-drift-replay.md:99`, `docs/working/research-2026-12-15-fix-drift-replay.md:105`

---

## Claim 20: "`hooks/live-verify-gate.sh`: its `enforcement` and `host_tools` patterns both start `^devcontainer-config/`. None of this branch's files match"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:55`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two patterns and the branch's file list; does not establish the hook's other refusal paths.
**Legibility-target:** for-orchestrator-synthesis

`hooks/live-verify-gate.sh:116`: `enforcement='^devcontainer-config/(Dockerfile|...`. `:124`: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|...`. `git diff --stat main...HEAD` touches only `docs/`, `scripts/`, `test/` and `workflows/`.

**Evidence:** `hooks/live-verify-gate.sh:116`, `hooks/live-verify-gate.sh:124`

---

## Claim 21: Gotchas: "Nothing records which model answered a loop's call: `findings.json` keeps the id that was asked for, the envelope's `modelUsage` showed that same undated id in the replay, and the loop's call passes no `--out`, so it writes neither file."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:56`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script's record and the two wired callers; does not establish whether the CLI's envelope would ever show a different model under an undated id.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lite-review.py:301`: `"model": args.model,`. `:317`: `if args.out:` guards both writes (`:319`, `:321`). The callers are `workflows/review-fix-loop.md:128` and `workflows/pr-prep.md:230`: `~/.claude/scripts/lite-review.py --repo . --range <last-review-commit>..HEAD --mode fix-drift` (no `--out`). E1 shows `modelUsage` keys and `canonicalModel` as `claude-sonnet-5-5` in all ten Sonnet envelopes.

**Evidence:** `scripts/lite-review.py:298-322`, `workflows/review-fix-loop.md:128`, `workflows/pr-prep.md:230`, E1

---

## Claim 22: Gotchas: "`install.sh` copies it there; its devcontainer target stages it for the image instead, and the container's `~/.claude/scripts` is a symlink to the copy in the image, so there the change also needs an image rebuild."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:57`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two install targets and the linker; "`install.sh`" is `devcontainer-config/install.sh` (README `:12` runs it as `./devcontainer-config/install.sh`; the repo has no root `install.sh`).
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/install.sh:7-9`: "2. the global Claude Code files in ~/.claude for bare-host sessions ...: CLAUDE.md, skills, workflows, guides, patterns, hooks, scripts". `:146`: `CLAUDE_HOME_SRC=(... workflows guides patterns hooks scripts)`. `:121` PAYLOAD includes `claude-home`. The Dockerfile does `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:508`), and the linker symlinks `scripts` from there (`link-claude-home.sh:35`, `:50`).

**Evidence:** `devcontainer-config/install.sh:1-12`, `devcontainer-config/install.sh:121-146`, `devcontainer-config/Dockerfile:508`, `devcontainer-config/link-claude-home.sh:35-50`, `README.md:12`

---

## Claim 23: Rollback: "`git revert -m 1` ... restores the old default, tests and sentence together; then re-run `install.sh` (for the devcontainer target, then rebuild the image ...) so `~/.claude/scripts/lite-review.py` and `~/.claude/workflows/review-fix-loop.md` follow."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:68`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the install routes the line names (as in Claim 22); does not execute a revert or an install.
**Legibility-target:** for-orchestrator-synthesis

Both `scripts` and `workflows` are in `CLAUDE_HOME_SRC` (`devcontainer-config/install.sh:146`) and in the linker's `ENTRIES` (`link-claude-home.sh:50`). The linker's own header says a change needs "run install.sh, read the diff, bless, rebuild" (`link-claude-home.sh:22-23`).

**Evidence:** `devcontainer-config/install.sh:146`, `devcontainer-config/link-claude-home.sh:20-23`

---

## Claim 24: Changes: "`--model` gains help text, so `--help` prints the default from the constant"; "`rg -n 'claude-haiku-4-5' test scripts` prints nothing"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:92-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--help` output and the grep at 30cb8387; does not cover other directories.
**Legibility-target:** for-orchestrator-synthesis

E3 prints `model id for the call (default: claude-sonnet-5-5)`, from `help="model id for the call (default: %(default)s)"` (`scripts/lite-review.py:268`). The grep exits 1 with no output.

**Evidence:** `scripts/lite-review.py:267-268`, E3

---

## Claim 25: "`rg -n -i 'haiku' workflows skills guides scripts/lite-review.py` now matches only that sentence, the two header notes above, and the code-review skill's critic model selection section (its table and the 'Never run a critic on `haiku`' rule under it ...)"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:94`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's hits at 30cb8387; the "only" holds at section level, not at the parenthesis's enumeration.
**Legibility-target:** for-author

The grep returns six hits. Three are `workflows/review-fix-loop.md:155-157` and two are `scripts/lite-review.py:48`, `:64`. The code-review skill gives three: the table row `skills/code-review/SKILL.md:976` (`| haiku | 0/6 | ...`), the rule `:986` (`- **Never run a critic on `haiku`.**`), and `:971`: "Measured on haiku 4.5, sonnet 5, opus 5 and fable 5 on 2026-07-29; a newer". That last hit is the section's measurement note above the table (added by 501b37f7, "label model-tier measurements with models and dates"), and the parenthesis does not list it. The match is still inside the named section and is about critics, so the conclusion stands. Precise version: "(its measured-on note, its table and the rule under it)".

**Evidence:** `skills/code-review/SKILL.md:966-986`, `workflows/review-fix-loop.md:155-157`, `scripts/lite-review.py:48`, `scripts/lite-review.py:64`

---

## Claim 26: "`workflows/pr-prep.md` and `guides/cc-isolated-usage.md` name no model or cost and did not change."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:94`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the files' text about the drift check (pr-prep `:226-236`, cc-isolated-usage `:234`) and the diff stat; "no model" was read as "no model id or tier for this check" (pr-prep has unrelated uses of the word "model", e.g. "data model").
**Legibility-target:** for-orchestrator-synthesis

`rg -n -i 'haiku|sonnet|token|cents'` on `workflows/pr-prep.md:226-236` returns nothing. `guides/cc-isolated-usage.md:234` mentions `scripts/lite-review.py` only as a harness that keeps project settings out. Neither file is in `git diff --stat main...HEAD`.

**Evidence:** `workflows/pr-prep.md:226-236`, `guides/cc-isolated-usage.md:234`

---

## Claim 27: Verification: red then green ("seven of the ten cases ... failed" at ac72da8b, "all ten pass" at e48e454c); "132 of 132 pass at 8928aff7, and again at dad18359"; "`scripts/hermeticity-lint --root .`: 140 files, no unstubbed network spawns"; "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:98-101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The red/green runs were re-run at the named commits (E7). The nine suites, lint and probe were re-run at 30cb8387 (E5, E6), not at 8928aff7/dad18359. Between dad18359 and 30cb8387 only `docs/` files changed (`git show --stat ad59d900 30cb8387`).
**Legibility-target:** for-orchestrator-synthesis

E7: at ac72da8b, cases 1, 2 and 5–9 are `not ok` (3 ok). At e48e454c, 10 ok. E5: 132 ok, exit 0. E6: `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`; the probe exits 3 with `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** E5, E6, E7

---

## Claim 28: "the replay's ten Sonnet 5.5 calls went through this same script with `--model claude-sonnet-5-5` (all `is_error: false`, `subtype: success`), before `--strict-mcp-config` was added."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the driver, the envelopes and the commit order; "this same script" means the replay worktree's copy, i.e. this script before the 757c3a42 changes.
**Legibility-target:** for-orchestrator-synthesis

`run.sh.txt` runs `python3 "$REPO/scripts/lite-review.py" ... --mode fix-drift --model "$M"`. E1 shows `False 'success'` for all ten Sonnet runs. `git merge-base --is-ancestor 6f152a30 757c3a42` succeeds, and `git show 6f152a30:scripts/lite-review.py | rg -c strict-mcp-config` gives 0.

**Evidence:** `runs/fix-drift-replay-2026-12-15/run.sh.txt`, E1

---

## Claim 29: Review section: "Pass 1 (`/code-review --loop-pass`, full branch at 203369eb): one fact-check run ... Three amber rows ... fixed in dad18359. Fifteen green rows"; the drift check not run; the shared block written once to a scratch file

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:108-110`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts against the rubric; does not establish how pass 1 was run beyond its record.
**Legibility-target:** for-orchestrator-synthesis

The rubric has rows A1–A3 under "🟡 Must Address" and C1–C15 under "🟢 Consider" (`code-review-rubric-...:33-35`, `:43-57`). `Fact-check runs: 1` is at `:2`. The "Not run" line is at `:14`. The Delivery mode is at `:12`.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:2`, `:12-14`, `:33-57`

---

## Claim 30: Proposed addendum to row 92: "(it asks for a widened prompt reporting at least 5 of the 25); on one run per model Haiku 4.5 reported 0 of the 25, Haiku 5.5 2 and Sonnet 5.5 7 ... (Q-470 [1])"; "merged 6f152a30"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row-92 text, the replay counts and Q-470's answer; does not judge whether the addendum should be adopted.
**Legibility-target:** for-orchestrator-synthesis

`docs/decisions/log.md:115`: "Revisit if a replay of the ten ranges shows a widened prompt reporting at least 5 of the 25 diff-enough rows." Replay doc table: 0 / 25, 2 / 25, 7 / 25. `docs/human-author/answers-12-14-26.txt:11`: `Q-470: [1]`. `git log -1 6f152a30`: "Merge branch 'research/fix-drift-replay'".

**Evidence:** `docs/decisions/log.md:115`, `docs/working/research-2026-12-15-fix-drift-replay.md:16-18`, `docs/human-author/answers-12-14-26.txt:11`

---

## Claim 31: "Decision-log row 37 says 'Haiku default' ...; the sibling unit already noted that row's flag list lacks `--strict-mcp-config`"; "Live check still owed: the host run the sibling unit filed (one `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift` on the subscription, envelope `subtype: success`)"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:115`, `:117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sibling doc's notes; does not establish that the host run has happened (it has not, per the line).
**Legibility-target:** for-orchestrator-synthesis

`docs/working/research-2026-12-15-lite-review-unparsed-rows.md:67`: "**Decision log row 37** lists the call's flags and now lacks `--strict-mcp-config`". `:65`: "**Live check owed (not a gate):** one host run of `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift` on the subscription, ... (envelope `subtype: success`)".

**Evidence:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:65-67`, `docs/decisions/log.md:61`

---

## Claim 32: "the replay doc lists a second replicate (about $2.10) and the brief puts it out of scope ... row 92's bar of 5"; Roadmap line "Agent: pin the fix-drift check to Sonnet 5.5"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:119-120`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited texts; the $2.10 is for Haiku 5.5 and Sonnet 5.5 together (Sonnet alone "about $2", replay doc line 112).
**Legibility-target:** for-orchestrator-synthesis

The replay doc says: "A second replicate of the Sonnet 5.5 and Haiku 5.5 runs (about $2.10)". The brief's "## Out of scope" lists "A second replicate of the replay, or any other live model run." (`docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md:33`). `docs/roadmap.md:57`: "- **Agent: pin the fix-drift check to Sonnet 5.5**".

**Evidence:** `docs/working/research-2026-12-15-fix-drift-replay.md:162`, `docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md:31-33`, `docs/roadmap.md:57`

---

## Claim 33: Cost note: "Nearly every prompt token of a call (all but about ten) is billed as a one-hour cache write (`cacheCreationEphemeral1hInputTokens`) and none is ever read back (`cacheReadInputTokens` 0 in all thirty envelopes) ... The reviewer's fit puts Sonnet 5.5's input at $4 per million tokens, twice its list input price, so about a third of a Sonnet call pays for a cache entry nobody reads."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:122`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 30 envelopes, the fit and the list price; "about ten" is an upper bound (uncached input was 2 tokens per Sonnet 5.5 and Haiku 5.5 call, 9 per Haiku 4.5 call); does not establish whether the cache write can be skipped.
**Legibility-target:** for-orchestrator-synthesis

E1 shows `input_tokens` of 2 (Sonnet 5.5, Haiku 5.5) and 9 (Haiku 4.5), and cache reads of 0 in all 30. E2 fits $4.000/Mtok, residuals 0. The `claude-api` table gives "Claude Sonnet 5.5 | `claude-sonnet-5-5` | 1M | $2.00 | $10.00", so $4 is twice list. A third: see Claim 9.

**Evidence:** `runs/fix-drift-replay-2026-12-15/*/run*/raw-envelope.json`, E1, E2

---

## Claim 34: "The largest measured call cost $0.30 for a 95 KB diff. The script accepts diffs up to 192 KB, and the reviewer's straight-line estimate ... is about 47 cents"; "the reviewer's fit ... suggests about 15k fixed tokens per Sonnet 5.5 call"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:123-124`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 10. `--max-diff-kb` defaults to 192 (`scripts/lite-review.py:270`) and counts `len(diff)` characters per 1024 (`:280`).
**Legibility-target:** for-orchestrator-synthesis

See Claim 10. `scripts/lite-review.py:280`: `if len(diff) > args.max_diff_kb * 1024:`.

**Evidence:** `scripts/lite-review.py:270-282`, E1, E2

---

## Claim 35: "Constraint H1 (`docs/constraints.md`: code that reviews a change runs from a copy the change cannot edit) lists one interim exception, the health check, and not this one."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:125`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers H1's text. The one exception sentence also names a second clause (a self-merged `install.sh` reaching the host at the next release). Neither clause covers the drift check, so the conclusion holds.
**Legibility-target:** for-orchestrator-synthesis

`docs/constraints.md:3`: "H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit ... Known interim exception (Q-149 [2]): the health check runs the change's own `scripts/` and `test/`, and a self-merged `install.sh` reaches the host at the next release."

**Evidence:** `docs/constraints.md:3`

---

## Claim 36: Override-log quote: "A row in `docs/reviews/override-log.md` (2026-11-20, `fix/six-still-true-rows`) kept the dated Haiku id because 'the dated pin keeps the loop's fix-drift results reproducible'"; "the replay and the model table give no dated id for Sonnet 5.5"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and the absence of a dated id in the two named sources; does not establish that no dated Sonnet 5.5 snapshot exists anywhere.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/override-log.md:932`: "... the dated pin keeps the loop's fix-drift results reproducible, ...". The replay used only `claude-sonnet-5-5` (E1). The table says its ids are "complete as-is; never append date suffixes".

**Evidence:** `docs/reviews/override-log.md:932`, E1

---

## Claim 37: "`--range` reaches `git diff` with no `--end-of-options` ...: `scripts/lite-review.py` runs `git diff <value>`, so a value starting with `-` would be read by git as an option. ... The repo's rule for operator-shaped text is to put a separator before it"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:128`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the argv shape and the repo rule's wording; git was not run with a dash-leading value.
**Legibility-target:** for-author

The mechanism holds: `scripts/lite-review.py:276`, `sh(["git", "diff", args.rev_range], cwd=args.repo)`, with no separator. The rule is narrower than the doc says. `/workspace/CLAUDE.md` (Code): "put `--` or `./` before path arguments". A revision range is not a path, and `--` before it would make git read it as a pathspec. The separator this case needs is `--end-of-options`, which the bullet's own title names. Precise version: "the repo's rule puts a separator before operator-shaped path arguments; for a revision the equivalent is `--end-of-options`".

**Evidence:** `scripts/lite-review.py:276`, `CLAUDE.md` (repo rules, "Code", first bullet)

---

## Claim 38: Header "Model" note: "DEFAULT_MODEL (--help shows it) is the default for both modes. Until 2026-12-15 it was Haiku 4.5 (a dated snapshot id); it moved to Sonnet 5.5 on the recall the fix-drift replay measured (...; the figures are in workflows/review-fix-loop.md, 'Fix-commit drift check'). The replay ran fix-drift only: `full` takes the same default with no measurement behind it."; overhead: "(2026-08, when the default model was Haiku 4.5; not re-measured since, and models count tokens differently)"; full-mode sentence "a pass on another model is 'just a flag' on it"

**Location:** `scripts/lite-review.py:20-22`, `scripts/lite-review.py:47-53`, `scripts/lite-review.py:63-65`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the default, `--help`, the history, the replay's mode and the in-repo record. "Not re-measured since" is checked only against repo history (`git log -S'7.5k'` shows the figure only in ad33ce201), not against measurements outside the repo.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lite-review.py:100`: `DEFAULT_MODEL = "claude-sonnet-5-5"`, used by `--model` regardless of `--mode` (`:266-267`). E3 prints the default. Main's value was `claude-haiku-4-5-20251001`. The replay driver passes `--mode fix-drift` (`run.sh.txt`). Range 1 shows the token-count difference (Claim 16). `workflows/review-fix-loop.md:125` is "## Fix-commit drift check (lite)", and its figures are at `:153-158`.

**Evidence:** `scripts/lite-review.py:47-65`, `scripts/lite-review.py:100`, `scripts/lite-review.py:266-268`, `workflows/review-fix-loop.md:125-158`, E3

---

## Claim 39: Test diff: the stub is as strict as before, and only the id literals changed (the brief's ask); the file passes

**Location:** `test/lite-review-fix-drift-prompt.bats:24`, `:78`, `:86`, `:89`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff and a run at 30cb8387 (E4); the stub's strictness is exactly what it was on main (argc 11, positions 0–10 checked).
**Legibility-target:** for-orchestrator-synthesis

`git diff main...HEAD -- test/` has four `-`/`+` pairs, each changing only `claude-haiku-4-5-20251001` to `claude-sonnet-5-5`. The argc check (`:23`), the loop over positions 0–4 (`:25-27`) and the checks at `:28-32` are untouched. E4: 10/10 ok, exit 0.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:20-37`, E4

---

## Claim 40: Workflow Mechanics: "Its default model is Sonnet 5.5, because a replay of the check on ten past fix ranges, one run per model, had it report 7 of the 25 faults that a later full pass found and the fix diff alone was enough to show (3 of the 7 only in part), against 0 for Haiku 4.5 (the default until 2026-12-15) and 2 for Haiku 5.5. A Sonnet 5.5 call in that replay read 21k–55k input tokens and cost about 20 cents on average at list price, 1.4 times Haiku 4.5"

**Location:** `workflows/review-fix-loop.md:151-158`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every figure against the run files and the replay doc. Not covered: that the 7 holds beyond one sample (the sentence says "one run per model"), and Haiku 5.5's own partial (1 strict / 1 partial).
**Legibility-target:** for-orchestrator-synthesis

The ten ranges, one run per model, are in `runs/fix-drift-replay-2026-12-15/run.sh.txt` and the three `index.txt` files (10 lines each). The replay doc's table (`docs/working/research-2026-12-15-fix-drift-replay.md:16-18`) gives "| 0 / 25 (0%) | 0 / 0 |", "| 2 / 25 (8%) | 1 / 1 |", "| 7 / 25 (28%) | 4 / 3 |". The 25 are rows "the diff alone was enough to report" from a later full pass (replay doc, "What exists"). E1 gives Sonnet inputs 21,043–54,655, mean cost $0.1951, ratio 1.4425 against Haiku 4.5. Every envelope has `"costBasis": "list"`. The default before this branch was `claude-haiku-4-5-20251001` (main). The script's "Until 2026-12-15" uses the same date.

**Evidence:** `runs/fix-drift-replay-2026-12-15/run.sh.txt`, `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/index.txt`, `docs/working/research-2026-12-15-fix-drift-replay.md:16-18`, E1

---

## Commit-message claims

Commit messages are not files with line numbers, so each Location below is the commit. They are numbered on from the claims above.

## Claim 41: ac72da8b "The strict claude stub and its three direct cases now expect --model claude-sonnet-5-5. Seven end-to-end cases fail until the script's default moves"

**Location:** commit ac72da8b message
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of failing cases (E7) and the direct-call wording; the message cannot change without a rebase (rubric C2 records this).
**Legibility-target:** for-author

E7 has seven failures at ac72da8b, all `run python3 ... lite-review.py` cases, so "Seven end-to-end cases" is right. The direct calls are three calls in two `@test` blocks (`test/lite-review-fix-drift-prompt.bats:75-92`), not three cases. dad18359's message records that correction.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:75-92`, E7

---

## Claim 42: e48e454c "the ten cases of test/lite-review-fix-drift-prompt.bats pass again (seven were red after the previous commit)"; 8928aff7 "the replay's Haiku 4.5 calls read 15.7k-41.9k input tokens"; 203369eb "132 of 132 ..., hermeticity lint clean, confine-tests probe exit 3"

**Location:** commits e48e454c, 8928aff7, 203369eb messages
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claims 16 and 27 (suites re-run at 30cb8387, not at 203369eb; the code and tests are unchanged in between).
**Legibility-target:** for-orchestrator-synthesis

E7 gives 10 ok at e48e454c. E1 gives Haiku 4.5 15,691–41,947. E5/E6 give 132 ok, lint clean, probe exit 3.

**Evidence:** E1, E5, E6, E7

---

## Claim 43: dad18359 "the Haiku 4.5 calls read 15.7k to 41.9k ... says the 20 cents is an average (the calls cost 12 to 30 cents), and says 3 of the 7 reported faults were reported only in part"; "Tests: the nine affected suites, 132 of 132"; "wording only; no code line changes"

**Location:** commit dad18359 message
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures and dad18359's file list; "12 to 30 cents" is the Sonnet 5.5 calls (the sentence is about the Sonnet sentence; Haiku 4.5 calls cost 9 to 18 cents).
**Legibility-target:** for-orchestrator-synthesis

E1 gives Sonnet costs of $0.1228–$0.2988. `git show --stat dad18359` lists only `docs/working/research-...md` and `workflows/review-fix-loop.md`. The replay table gives "4 / 3". E5: 132 ok.

**Evidence:** E1, E5, `docs/working/research-2026-12-15-fix-drift-replay.md:18`

---

## Claim 44: ad59d900 "one fact-check run (41 claims) ... No red row. Three amber rows, all wording, all fixed in dad18359; fifteen green rows"; "Size: 37 code lines against main"; "The research doc gains one more dev-cycle note (--range and --end-of-options, older than this branch)"; 30cb8387 "A Review section: what pass 1 ran and found, that the fix-commit drift check was not run ..., and that the shared review context went to the agents as one file"

**Location:** commits ad59d900, 30cb8387 messages
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** "Code lines" is read as pr-prep's size-gate count, which leaves out `docs/` (`workflows/pr-prep.md:86`). Not checked: what else pr-prep's exact pathspec would leave out.
**Legibility-target:** for-orchestrator-synthesis

The pass-1 report header reads `**Total claims checked:** 41` (`docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md:9`). The rubric has 0 red rows, A1–A3 and C1–C15. `git diff --numstat main...HEAD -- scripts test workflows` gives `14 4`, `4 4`, `8 3`, which sums to 37. `git show ad59d900 -- docs/working/...` adds only the `--range` bullet. `git show 30cb8387` adds the "## Review" section (research doc :106-110).

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md:9`, `workflows/pr-prep.md:86`, `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:106-110`, `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:128`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 11** (`docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:65`): the Considered Overrides "Prior finding" cell says the alias came from "the sibling script". The override row (`override-log.md:932`) and its source A11 cite decision-log row 48 / the docs (`claude-sonnet-5`). Change it to "where decision-log row 48 suggests the bare alias". A doc wording issue only; no code behaves wrong.
- **Claim 25** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:94`): the rg-hit list leaves out `skills/code-review/SKILL.md:971` ("Measured on haiku 4.5, ..."), the section's measured-on note. Add it to the parenthesis.
- **Claim 37** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:128`): the repo rule is "`--` or `./` before path arguments". For a revision range the needed separator is `--end-of-options`, not the rule's `--`. Say so, or quote the rule's actual scope.
- **Claim 41** (commit ac72da8b): "three direct cases" should read three direct calls in two cases. Already recorded as rubric C2, Won't-Fix (no rebase).

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): A complete fact-check report in the code-fact-check skill's report format, returned as your final message, with a verdict on every checkable claim the diff adds or changes in code comments, script header text, workflow text, the research doc, the review rubric and the branch's commit messages.
- Answered: yes
- Out of scope: the four `*-p1.md` pass-1 reports (context only, per the brief). Plan-step size forecasts ("About 4/15/5 lines") are estimates, not claims. No live `claude` call and no write to the checkout, so `docs/reviews/hallucination-patterns.md` was not touched (no Incorrect verdict in any case).
- Escalate: nothing. All four non-Verified items are wording in the loop's own records (Mostly accurate, for-author). The shipped surfaces (`workflows/review-fix-loop.md`, the script header, `--help`, the test) all check out against the run files.
- Decisions I made: I read "input tokens" as uncached + cache-creation + cache-read tokens from each envelope's `usage`, which reproduces every figure on the branch. I ran the nine suites at 30cb8387 rather than at 8928aff7/dad18359, because only `docs/` changed since. I built the red/green check from `git archive` trees in the scratch dir, so the checkout stays untouched.
