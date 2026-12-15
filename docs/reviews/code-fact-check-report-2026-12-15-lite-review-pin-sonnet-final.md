Commit: 30cb8387

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-lite-review-pin-sonnet (claude-workflows, branch `feat/lite-review-pin-sonnet`)
**Scope:** `git diff main...HEAD` at 30cb8387 (merge base 5913dbe1), without the four `docs/reviews/*-2026-12-15-lite-review-pin-sonnet-p1.md` pass-1 reports (context only), plus the commit messages of `git log main..HEAD`. Final confirming pass of the review loop.
**Checked:** 2026-12-15
**Total claims checked:** 57
**Summary:** 49 verified, 7 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable
**Commit:** 30cb8387
**Replication:** k=3

This is the merge of three replicate reports made on identical prompts: `code-fact-check-report-r1-2026-12-15-lite-review-pin-sonnet-final.md`, `-r2-` and `-r3-` (same directory). The merge is mechanical: claims are clustered by file and overlapping lines (commit messages by commit), the most severe verdict any replicate gave wins, and each claim carries the evidence and reasoning of the replicate that gave the winning verdict (the lowest-numbered one on a tie). Clusters follow replicate 1's claims, the finest split of the three (55 claims; its claim 27 is split in two here because the other replicates verdicted its two halves apart). A replicate whose claim covers several of these rows is marked `(compound)`. Each replicate's evidence files (`E1`, `$FC/...`) are in its own scratch directory, named in its report. One hand correction to the mechanical result: replicates 2 and 3 verdicted the ac72da8b message as one claim, Mostly accurate, and both say in their text that the "seven cases fail" half is verified, so that half (claim 50) reads Verified and the "three direct cases" half (claim 49) Mostly accurate.

---

## Claim 1: "fact-check k=1, then the security, performance and api-consistency critics; no short-circuit, since no fact-check Incorrect was behavioral; Stage 2.5 does not run on a loop pass" / "(63 KB ...)" / "The shared `code-fact-check-report.md` is left as on main"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:6-12`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pass-1 composition, the size of the pass-1 shared file, the skill's Stage 2.5 loop-pass skip and the unchanged shared report. It does not establish what the pass-1 agents did beyond what their committed reports record.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 1] · r2=Verified (compound) [r2 claim 1] · r3=Verified [r3 claim 1]
**Replicate annotations:** r2 (claim 1): "Does not establish that the new wording is itself correct; claims 13-26 and 34 check that." · r3 (claim 1): "does not establish that every agent read the whole file." · r3 (claim 2): "does not establish how pass 1 was actually dispatched."

(Evidence and reasoning carried from r1 claim 1.)

`skills/code-review/SKILL.md:1038-1040` reads: "On a `--loop-pass`, skip it too: routed claims stay *pending execution verification*". The pass-1 fact-check report header (`docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md:9-10`) reads "**Total claims checked:** 41" and "2 incorrect". Both of those are doc-only, according to rubric rows A2 and A3. `ls -la` of the pass-1 scratch dir shows `shared-p1.md` at 63306 bytes. `git diff --name-only main...HEAD` does not list `docs/reviews/code-fact-check-report.md` (paraphrased: no quote is available because this is an absence in a file list).

**Evidence:** `skills/code-review/SKILL.md:1036-1040`, `docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md:9-10`

---

## Claim 2: A1: "that is the range of the ten Sonnet 5.5 calls; the Haiku 4.5 calls read 15,691 to 41,947" — Status "Fixed (dad18359)", author note "The sentence now reads 'A Sonnet 5.5 call in that replay' and 'about 20 cents on average'"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two token ranges (recomputed as input + cache-creation + cache-read tokens) and that dad18359 makes the stated wording change. It does not establish the cited pass-1 line numbers at 203369eb beyond the diff hunk.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 2] · r2=Verified (compound) [r2 claim 1] · r3=Verified [r3 claim 3]
**Replicate annotations:** r2 (claim 1): "Does not establish that the new wording is itself correct; claims 13-26 and 34 check that." · r2 (claim 2): "Does not establish that any other way of counting gives the same range." · r3 (claim 3): "does not establish whether the fix also needed to name a Haiku range (it does not name one)."

(Evidence and reasoning carried from r1 claim 2.)

`$S/fit.out` reports "claude-haiku-4-5-20251001 ... prompt tokens 15691 - 41947" and "claude-sonnet-5-5 ... prompt tokens 21043 - 54655". The diff `git diff 203369eb dad18359 -- workflows` changes "-and 2 for Haiku 5.5. A call in that replay read 21k–55k input tokens and cost about 20" to "+default until 2026-12-15) and 2 for Haiku 5.5. A Sonnet 5.5 call in that replay read" and "+21k–55k input tokens and cost about 20 cents on average at list price".
Command: `python3 -I fit.py <checkout>`, cwd `$S`, exit 0, 2026-12-15T06:11:14Z.

**Evidence:** `$S/fit.out`, `$S/stats.out`, `workflows/review-fix-loop.md:155-157`

---

## Claim 3: A2: "`devcontainer-config/link-claude-home.sh` only re-points symlinks at the copy in the image" — "Fixed (dad18359)", "The line now says to re-run `install.sh` and, for the devcontainer target, rebuild the image."

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:34`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the linker does and the dad18359 rewrite of the Rollback line. It does not establish the install procedure end to end (blessing, container restart).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 3] · r2=Verified (compound) [r2 claim 1] · r3=Verified [r3 claim 4]
**Replicate annotations:** r2 (claim 1): "Does not establish that the new wording is itself correct; claims 13-26 and 34 check that." · r3 (claim 4): "does not establish that the cc-isolated launcher rebuilds on its own after a re-bless (the line tells the reader to rebuild, which is safe either way)."

(Evidence and reasoning carried from r1 claim 3.)

`devcontainer-config/link-claude-home.sh:57` is `ln -sfn "$SRC/$name" "$target"`, with `SRC="${CC_WORKFLOWS_DIR:-/opt/claude-workflows}"` (`:35`). `devcontainer-config/Dockerfile:508` is `COPY claude-home/ /opt/claude-workflows/`. The research doc's line 68 now reads "then re-run `install.sh` (for the devcontainer target, then rebuild the image: the linker only re-points symlinks at the copy in the image)".

**Evidence:** `devcontainer-config/link-claude-home.sh:35,50-63`, `devcontainer-config/Dockerfile:499-508`, `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:68`

---

## Claim 4: A3: "ten did (the other twenty ran the two Haiku ids)" — "Fixed (dad18359)"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:35`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the per-model split of the 30 replay calls and the dad18359 edit. It does not establish anything about calls outside `runs/fix-drift-replay-2026-12-15/`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 4] · r2=Verified (compound) [r2 claim 1] · r3=Verified (compound) [r3 claim 5]
**Replicate annotations:** r2 (claim 1): "Does not establish that the new wording is itself correct; claims 13-26 and 34 check that."

(Evidence and reasoning carried from r1 claim 4.)

In `$S/stats.out`, each of the three model directories has ten runs, and every run's `findings.json` `model` and `modelUsage` key equal its directory name (for example "(1, 48976, ... ['claude-sonnet-5-5'], 'claude-sonnet-5-5', False, 'success', ...)"). The `runs/fix-drift-replay-2026-12-15/run.sh.txt:15` invocation is `--model "$M"`. In dad18359, "-... the replay's thirty calls went through" becomes "+... the replay's ten Sonnet 5.5 calls went through".

**Evidence:** `$S/stats.out`, `runs/fix-drift-replay-2026-12-15/run.sh.txt:15`, `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:102`

---

## Claim 5: C1, C3, C4, C6 Status "Fixed (dad18359)"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:43,45,46,48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that dad18359 makes each edit the row describes. It does not establish that the edited sentences are true; claims 16, 25, 27 and 45 check that.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 5] · r2=Verified (compound) [r2 claim 1] · r3=Verified (compound) [r3 claim 5]
**Replicate annotations:** r2 (claim 1): "Does not establish that the new wording is itself correct; claims 13-26 and 34 check that."

(Evidence and reasoning carried from r1 claim 5.)

The dad18359 diff has these edits:
- C1: "+... three more calls, in two test cases, run the stub directly with the id."
- C3: "+... `install.sh` copies it there; its devcontainer target stages it for the image instead".
- C4: "+... the code-review skill's critic model selection section (its table and the "Never run a critic on `haiku`" rule under it".
- C6: "+fix diff alone was enough to show (3 of the 7 only in part)".

**Evidence:** `git diff 203369eb dad18359`; `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:13,57,94`; `workflows/review-fix-loop.md:155`

---

## Claim 6: C2 Won't-Fix: "dad18359's message and the research doc carry the correct wording"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both corrections exist. It does not establish whether a rebase is permitted.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 6] · r2=— · r3=Verified [r3 claim 6]
**Replicate annotations:** r3 (claim 6): "does not establish that a reader of ac72da8b's message will find it."

(Evidence and reasoning carried from r1 claim 6.)

The dad18359 message has "The test file has three direct stub calls in two test cases, not three cases." The research doc (line 13) has "three more calls, in two test cases".

**Evidence:** commit dad18359 message; `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:13`

---

## Claim 7: C7: "the drift check runs `scripts/lite-review.py` from the branch's own checkout (`workflows/review-fix-loop.md:129-130`) ... constraint H1's exception list names the health check only"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:49`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the workflow citation and what H1's exception text names. It does not establish whether H1 should name the drift check.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate [r1 claim 7] · r2=Mostly accurate (compound) [r2 claim 4] · r3=Verified (compound) [r3 claim 8]
**Replicate annotations:** r2 (claim 4): "does not name the fix-drift check holds." · r2 (claim 10): "Does not establish that these line numbers will stay right as the files change." · r3 (claim 8): "does not establish that the pins stay stable after later edits."

(Evidence and reasoning carried from r1 claim 7.)

The citation holds: `workflows/review-fix-loop.md:129-130` reads "in claude-workflows itself the script is `scripts/lite-review.py`". H1's exception, at `docs/constraints.md:3`, reads: "Known interim exception (Q-149 [2]): the health check runs the change's own `scripts/` and `test/`, and a self-merged `install.sh` reaches the host at the next release." The exception therefore names two things, the health check and `install.sh` reaching the host, so "names the health check only" leaves out the second. The conclusion that H1 does not name the drift check holds. A precise version would be "H1's exception names the health check (and the install.sh-to-host path), not this check."

**Evidence:** `docs/constraints.md:3`, `workflows/review-fix-loop.md:129-130`

---

## Claim 8: C8: "`DEFAULT_MODEL` (`scripts/lite-review.py:100`) is now an undated id ... `findings.json` keeps the requested id and the loop's call passes no `--out`"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:50`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the constant's line, what the `model` field of `findings.json` records, and the two wired callers' argv. It does not establish whether Anthropic can change what an undated id serves.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 8] · r2=Verified (compound) [r2 claim 5] · r3=—
**Replicate annotations:** r2 (claim 5): "Does not establish whether the envelope's `modelUsage."

(Evidence and reasoning carried from r1 claim 8.)

`scripts/lite-review.py:100` is `DEFAULT_MODEL = "claude-sonnet-5-5"`, and `:301` is `"model": args.model,` (the requested id). Files are written only under `if args.out:` (`:317-322`). The wired calls, `workflows/review-fix-loop.md:128` and `workflows/pr-prep.md:230`, are `~/.claude/scripts/lite-review.py --repo . --range <last-review-commit>..HEAD --mode fix-drift`, with no `--out`.

**Evidence:** `scripts/lite-review.py:100,299-322`, `workflows/review-fix-loop.md:128`, `workflows/pr-prep.md:230`

---

## Claim 9: C9: "`cacheReadInputTokens` 0 in all thirty replay envelopes; under Sonnet 5.5 input is 67 to 79% of a call's cost, so about a third of each call pays for an unread cache entry. The CLI did this under Haiku 4.5 too"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:51`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 30 committed envelopes and a two-term least-squares fit (cache-write tokens, output tokens) of their `total_cost_usd`. It does not establish whether the headless CLI can skip the cache write.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 9] · r2=Verified (compound) [r2 claim 6] · r3=Verified [r3 claim 9]
**Replicate annotations:** r2 (claim 6): "Does not establish whether the headless CLI can skip the cache write." · r3 (claim 9): "does not establish whether the headless CLI can skip the cache write (the row says this is unknown)."

(Evidence and reasoning carried from r1 claim 9.)

Every one of the 30 `modelUsage` entries shows `'cacheReadInputTokens': 0` and `cacheCreationEphemeral1hInputTokens` equal to `cacheCreationInputTokens`. This includes the Haiku 4.5 runs, for example "'cacheReadInputTokens': 0, 'cacheCreationInputTokens': 37268, ... 'cacheCreationEphemeral1hInputTokens': 37268". `$S/fit.out` gives "claude-sonnet-5-5 fit $/Mtok cache-write 4.0001 output 10.0001 input share 0.674 - 0.787". Half of a 67–79% input share is 34–39%, which is about a third.

**Evidence:** `runs/fix-drift-replay-2026-12-15/*/run*/raw-envelope.json`, `$S/fit.out`

---

## Claim 10: C10 / C11: "the largest measured call cost $0.30 for a 95 KB diff, and the reviewer's estimate at the 192 KB cap is about 47 cents"; "the reviewer's fit suggests about 15k fixed tokens per Sonnet 5.5 call"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:52-53`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the measured maximum, the diff size, the cap and the intercept, and reproduces the reviewer's method. It does not establish the 47 cents as a ceiling: a straight line of cost on diff bytes, which is a different fit, gives about 53 cents at 196,608 bytes.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 10] · r2=Verified (compound) [r2 claim 8] · r3=Verified [r3 claim 10]
**Replicate annotations:** r2 (claim 8): "Does not establish 47 cents as the only reasonable extrapolation: a straight line fitted directly to cost against diff bytes gives about 53 cents at the cap." · r2 (claim 9): "Does not measure the overhead directly; no empty-diff call exists." · r3 (claim 10): "does not make the extrapolation a measurement."

(Evidence and reasoning carried from r1 claim 10.)

Run 8 (`43492dba..2857de7b`) has the largest cost, "0.29877600000000004" (`$S/stats.out`). `git diff 43492dba..2857de7b | wc -c` is 95046 bytes. `scripts/lite-review.py:270` is `ap.add_argument("--max-diff-kb", type=int, default=192,`. `$S/fit.out` gives a Sonnet intercept of "(14847.52..., 0.42629...)" tokens. At the cap that is 14,848 + 0.4263 × 196,608 ≈ 98.7k tokens; at $4/Mtok that is about $0.39, plus up to about $0.08 output, about $0.47. That reproduces the reviewer's figure, which the rubric labels as an estimate.

**Evidence:** `$S/stats.out`, `$S/fit.out`, `scripts/lite-review.py:270-282`, `docs/reviews/performance-review-2026-12-15-lite-review-pin-sonnet-p1.md:77`

---

## Claim 11: C12–C15 locations: "stated in the script header, lines 51-53"; "`scripts/lite-review.py:266-273`"; "`docs/decisions/log.md:61`" row 37 "Haiku default"; "`scripts/lite-review.py:276` passes `--range`'s value to `git diff` with no `--end-of-options`, so a value starting with `-` reaches git as an option"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:54-57`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each citation. For C15 it covers only the `--range=<value>` spelling: argparse rejects `--range -x` with "expected one argument", so the space-separated spelling never reaches git.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 11] · r2=Verified (compound) [r2 claim 10] · r3=Verified (compound) [r3 claim 8]
**Replicate annotations:** r2 (claim 10): "Does not establish that these line numbers will stay right as the files change." · r3 (claim 8): "does not establish that the pins stay stable after later edits."

(Evidence and reasoning carried from r1 claim 11.)

The four citations check out:
- Header lines 51-53 read "The replay ran fix-drift only: `full` takes the same default with no measurement behind it."
- `docs/decisions/log.md:61` contains "(Haiku default, custom `--system-prompt`".
- `scripts/lite-review.py:276` is `diff = sh(["git", "diff", args.rev_range], cwd=args.repo)`.
- An argparse probe with the same `add_argument("--range", dest="rev_range", required=True)` printed `--output=x` for `["--range=--output=x"]` and "error: argument --range: expected one argument" for `["--range","--output=x"]`. Command: `python3 -I -c ...` in `$S`, at 2026-12-15T06:10Z; the output is quoted here.

**Evidence:** `scripts/lite-review.py:51-53,264-276`, `docs/decisions/log.md:61`

---

## Claim 12: Considered Overrides row: "Prior finding: `scripts/lite-review.py:68` `DEFAULT_MODEL` pins a dated Haiku id where the sibling script uses an alias; `--model` passed unvalidated" and the quoted Reason

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:65`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the paraphrase of the override row and its quoted Reason. It does not establish that the departure decision is right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate [r1 claim 12] · r2=Mostly accurate [r2 claim 11] · r3=Mostly accurate [r3 claim 11]
**Replicate annotations:** r2 (claim 11): "Does not judge whether departing from that row was right; that is the owner's call." · r3 (claim 11): "does not judge the departure itself."

(Evidence and reasoning carried from r1 claim 12.)

The Reason quote matches `docs/reviews/override-log.md:932`, which reads: "A convention split, not a break: the alias resolves (executed in that review), the dated pin keeps the loop's fix-drift results reproducible, `--model` reaches argv as its own element, and a bad id fails loud through the envelope check (`is_error`)." The elisions are marked.

The "Prior finding" cell misnames where the alias comes from. The log row says the dated pin stands "while decision log row 48 suggests the bare alias `claude-sonnet-5`", and the original finding (`docs/reviews/code-review-rubric-2026-09-12-main-questions-closeout.md:32`) has "while the docs recommend the bare alias". It was the docs, not "the sibling script". The sibling, `scripts/cross-model-review.py:402`, has `default="anthropic/claude-sonnet-5"`, an OpenRouter judge id. The row's treatment does not depend on this. A precise version would be "where the docs (decision-log row 48) suggest an alias".

**Evidence:** `docs/reviews/override-log.md:932`, `docs/reviews/code-review-rubric-2026-09-12-main-questions-closeout.md:32`, `scripts/cross-model-review.py:402`

---

## Claim 13: Confirmed Good rows: "`runs/.../claude-sonnet-5-5/run1/findings.json:3` — `"model": "claude-sonnet-5-5",`"; "`rg -n 'claude-haiku-4-5' test scripts` → 0 matches"; "`scripts/lite-review.py:268` — `help="model id for the call (default: %(default)s)")`"; "7 of 10 cases fail at ac72da8b, 10 of 10 pass at e48e454c"; "132 of 132 on the nine suites"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:73-76`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each evidence cell as re-run at HEAD and on archive copies of ac72da8b and e48e454c. It does not establish the suites' coverage beyond the cases that ran.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 13] · r2=Verified [r2 claim 12] · r3=Verified [r3 claim 12]
**Replicate annotations:** r2 (claim 12): "Does not re-run the suite at e48e454c itself." · r3 (claim 12): "does not establish a live `claude` call."

(Evidence and reasoning carried from r1 claim 13.)

Each cell was re-run:
- `findings.json` line 3 is `"model": "claude-sonnet-5-5",`.
- `$S/rg.out` shows `rg -n claude-haiku-4-5 test scripts` with "exit 1" and no matches.
- `$S/help.out` has "--model MODEL         model id for the call (default: claude-sonnet-5-5)".
- `$S/bats-ac72da8b.out` gives "ok 3 notok 7" and `$S/bats-e48e454c.out` gives "ok 10 notok 0". Command: `scripts/run-tests.sh test/lite-review-fix-drift-prompt.bats`, in a `git archive <commit>` extract under `$S/tree-<commit>`. The exits were 1 and 0, at 06:06:35Z and 06:06:38Z.
- `$S/nine.out` gives "ok 132 notok 0", exit 0, at 06:08:19Z, cwd the checkout.

**Evidence:** `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/findings.json:3`, `scripts/lite-review.py:267-268`, `$S/rg.out`, `$S/help.out`, `$S/bats-ac72da8b.out`, `$S/bats-e48e454c.out`, `$S/nine.out`

---

## Claim 14: "the model move the owner picked in Q-470 (the replay's merge question) · follows the replay (6f152a30) and the parser fix (757c3a42)"; "Brief: ... (dispatched at 5913dbe1)"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:5,9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Q-470 answer, the commit order and the brief's existence. It does not establish the dispatch time beyond the merge base.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 14] · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

(Evidence and reasoning carried from r1 claim 14.)

`docs/working/questions-archive.md:14729-14731` reads "### Q-470 · merge-2026-12-15-fix-drift-replay-..." and "Q-470: [1]". Option [1] is "the loop's pick stands: a follow-up unit pins the check to Sonnet 5.5". `git merge-base --is-ancestor 6f152a30 757c3a42` succeeded. The brief file exists, and the branch's merge base is 5913dbe1.

**Evidence:** `docs/working/questions-archive.md:14729-14745`, `docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md`

---

## Claim 15: "one constant, `DEFAULT_MODEL`, is the `--model` default for **both** modes ... The header (which is also the `--help` text) named no default model and no cost. Its backend note 'Measured overhead ~7.5k tokens vs ~33k default' dates from the script's first commit (ad33ce201, 2026-08-20, decision-log row 37), when the default was Haiku 4.5."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:12`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's header and the first commit. It does not establish any later re-measurement, and none is recorded.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 15] · r2=Verified [r2 claim 13] · r3=Verified [r3 claim 13]
**Replicate annotations:** r2 (claim 13): "Does not establish that the 7." · r3 (claim 13): "does not establish anything about the header text beyond the model and cost."

(Evidence and reasoning carried from r1 claim 15.)

`scripts/lite-review.py:261` is `ap = argparse.ArgumentParser(description=__doc__,`, and `:267` is `ap.add_argument("--model", default=DEFAULT_MODEL,`, which applies whatever `--mode` is. On main, grepping the header for model, cost and token finds no default model and no per-call cost. `git show ad33ce201:scripts/lite-review.py` has line 21 "Measured overhead ~7.5k tokens vs ~33k default." and line 36 `DEFAULT_MODEL = "claude-haiku-4-5-20251001"`, dated 2026-08-20. Log row 37 is dated 2026-08-20.

**Evidence:** `scripts/lite-review.py:261-268`, `git show ad33ce201:scripts/lite-review.py:21,36`, `docs/decisions/log.md:61`

---

## Claim 16: "a PATH-stub `claude` that accepts exactly eleven arguments and compares the first five ...; three more calls, in two test cases, run the stub directly with the id. Four literals in all. The end-to-end cases run the script with no `--model`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stub and the cases at HEAD. It does not establish the stub's strictness for argv positions beyond 10, which the argc check rules out.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 16] · r2=Verified (compound) [r2 claim 14] · r3=Verified [r3 claim 14]
**Replicate annotations:** r2 (claim 14): "Does not establish that every end-to-end case leaves out `--model`." · r3 (claim 14): "does not establish anything about the stub's handling of positions 5–10 beyond what is quoted."

(Evidence and reasoning carried from r1 claim 16.)

`test/lite-review-fix-drift-prompt.bats:23` is `[ "${#args[@]}" -eq 11 ]`, `:24` is `expect=(-p --model claude-sonnet-5-5 --output-format json)` and `:25` is `for i in 0 1 2 3 4; do`. The direct calls are at `:78` (test "the stub refuses --bare") and at `:86` and `:89` (test "the stub refuses a call without --strict-mcp-config"). That is four `claude-sonnet-5-5` literals. None of the `python3 "$REPO_ROOT/scripts/lite-review.py"` lines (`:55,68,108,125,138,144,159,171`) passes `--model`.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:20-37,75-92,54-175`

---

## Claim 17: "the Mechanics sentence said 'Haiku by default' and '~10–15k tokens/call'. `workflows/pr-prep.md` points to that section and names no model."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's sentence and pr-prep's model mentions. It does not establish other repos' copies.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 17] · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

(Evidence and reasoning carried from r1 claim 17.)

On main, `workflows/review-fix-loop.md:151` reads "(Haiku by" and `:153` reads "discovery — ~10–15k tokens/call)." A grep for haiku, sonnet, model and token in `workflows/pr-prep.md` finds only unrelated hits ("Infrastructure/model changes", "data model"). That summary is paraphrased because the claim is about the absence of a match.

**Evidence:** `git show main:workflows/review-fix-loop.md:151-153`, `workflows/pr-prep.md:98,285`

---

## Claim 18: "Taken from the replay's research doc, line 18 ... `> | claude-sonnet-5-5 | 7 / 25 (28%) | 4 / 3 | $1.95 | 52,547 | 6.0 min |`"; "`findings.json` line 3 is `"model": "claude-sonnet-5-5",`, and that run's `raw-envelope.json` has `claude-sonnet-5-5` as the only key of `modelUsage`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:19-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted line and the run-1 files. It does not establish anything the id resolves to outside the replay.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 18a] · r2=Verified (compound) [r2 claim 3] · r3=Verified [r3 claim 15]
**Replicate annotations:** r2 (claim 3): "Does not establish that Anthropic will never publish a dated Sonnet 5." · r2 (claim 15): "Does not re-score the replay's recall by hand." · r3 (claim 15): "does not establish that the undated id will always serve the same model."

(Evidence and reasoning carried from r1 claim 18a.)

`docs/working/research-2026-12-15-fix-drift-replay.md:18` is "| `claude-sonnet-5-5` | 7 / 25 (28%) | 4 / 3 | $1.95 | 52,547 | 6.0 min |". In `$S/stats.out`, run 1's `modelUsage` keys are "['claude-sonnet-5-5']". The envelope also has `"canonicalModel": "claude-sonnet-5-5"`.

**Evidence:** `docs/working/research-2026-12-15-fix-drift-replay.md:18`, `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/findings.json:3`, `$S/stats.out`

---

## Claim 19: "The bundled `claude-api` skill's model table (cached 2026-11-03) lists the same id for Claude Sonnet 5.5 and says its ids are complete without a date suffix."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:23`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a search for the table on disk only. It does not establish the table's content.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable [r1 claim 18b] · r2=Verified (compound) [r2 claim 3] · r3=Verified [r3 claim 15]
**Replicate annotations:** r2 (claim 3): "Does not establish that Anthropic will never publish a dated Sonnet 5." · r2 (claim 15): "Does not re-score the replay's recall by hand." · r3 (claim 15): "does not establish that the undated id will always serve the same model."

(Evidence and reasoning carried from r1 claim 18b.)

`rg -l -i 'sonnet-5-5|Sonnet 5\.5'` over `~/.claude/skills` and `~/.claude/plugins` finds no claude-api model table. Paraphrased: no quote is available because the claim is about the absence of a match. Checking it would need the bundled skill's reference files. The id itself stands on claim 18a.

**Evidence:** search of `/home/node/.claude/skills`, `/home/node/.claude/plugins` (no hit)

---

## Claim 20: "whose ten Sonnet 5.5 calls read 21,043 to 54,655 input tokens (the Haiku 4.5 calls 15,691 to 41,947 on the same ranges)"; "range 1: 37,277 against 48,976 input tokens for the same prompt"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:32-33`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers prompt tokens (input + cache creation + cache read) from the 20 envelopes. It does not establish a tokenizer explanation of the difference.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 19] · r2=Verified [r2 claim 16] · r3=Verified [r3 claim 16]
**Replicate annotations:** r3 (claim 16): "does not establish that the prompt bytes were identical, though both runs used the same driver and range."

(Evidence and reasoning carried from r1 claim 19.)

`$S/stats.out` gives "== claude-sonnet-5-5 ... in min 21043 max 54655" and "== claude-haiku-4-5-20251001 ... in min 15691 max 41947". Run 1 is "(1, 37277, ..." for Haiku 4.5 and "(1, 48976, ..." for Sonnet 5.5. Both are on range `13562ca9..06cdbbec`, through the same script and mode (`run.sh.txt:15`).

**Evidence:** `$S/stats.out`, `runs/fix-drift-replay-2026-12-15/run.sh.txt:15`

---

## Claim 21: "Sonnet 5.5 $1.95 over ten calls, $0.12 to $0.30 a call, mean $0.195; Haiku 4.5 $1.35, mean $0.135. So about 20 cents a fix batch against 14, 1.4 times, about 6 cents more. Constraint S7 ... does not gate an increase. Constraint S2 (no new mandatory agent dispatch per pass) is not touched"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:37`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers envelope `total_cost_usd` (`costBasis: list`) and the constraint texts. It does not establish subscription-quota cost.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 20] · r2=Verified [r2 claim 17] · r3=Verified [r3 claim 17]
**Replicate annotations:** r2 (claim 17): "Does not establish what a call costs on the subscription quota, or for diffs unlike these ten." · r2 (claim 18): "Does not decide policy questions beyond that text." · r3 (claim 17): "does not establish subscription-quota cost."

(Evidence and reasoning carried from r1 claim 20.)

`$S/stats.out` gives "sum cost 1.951214 mean 0.1951214 min 0.122778 max 0.29877600000000004" for Sonnet and "sum cost 1.35263 mean 0.135263" for Haiku 4.5. `$S/fit.out` gives "ratio sonnet/haiku4.5 mean cost 1.4425...", and the difference is 0.060. `docs/constraints.md:21` reads "S7: ... a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check." `:16` reads "S2: ... add no new mandatory agent dispatch per pass".

**Evidence:** `$S/stats.out`, `$S/fit.out`, `docs/constraints.md:16,21`

---

## Claim 22: Invariants: "The headless call's flags do not change ... The stub stays exact-argv ... `FINDING_RE`, the prompts, the exit codes and the output format are untouched ... `--model` still overrides the default."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:41-44`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch diff of `scripts/lite-review.py`, which touches only header prose, the constant and the `--model` help. It does not establish the live CLI's behaviour with these flags.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 21] · r2=— · r3=Verified [r3 claim 18]
**Replicate annotations:** r3 (claim 18): "does not establish the CLI's behaviour for those flags (no live call)."

(Evidence and reasoning carried from r1 claim 21.)

The script's diff hunks are the header (`@@ -19,7`, `@@ -44,6`, `@@ -53,7`), `-DEFAULT_MODEL = "claude-haiku-4-5-20251001"` / `+DEFAULT_MODEL = "claude-sonnet-5-5"`, and the `--model` `help=` addition. `run_claude()` (`:234-257`), `FINDING_RE` (`:141-146`), the prompts and `main()`'s exit paths are unchanged, and `args.model` still reaches argv at `:240` (`"--model", model,`).

**Evidence:** `git diff main...HEAD -- scripts/lite-review.py`, `scripts/lite-review.py:234-257,260-341`

---

## Claim 23: "The sibling unit `fix/lite-review-unparsed-rows` (757c3a42) changed the same three files for the parser fix and the `--strict-mcp-config` flag"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the three files are in that merge. It does not establish that it changed only those (it also changed docs and `test/lite-review-grammar.bats`).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 22] · r2=— · r3=Verified (compound) [r3 claim 19]
**Replicate annotations:** none

(Evidence and reasoning carried from r1 claim 22.)

`git diff --stat 757c3a42^1 757c3a42` lists "scripts/lite-review.py | 82", "test/lite-review-fix-drift-prompt.bats | 107" and "workflows/review-fix-loop.md | 8".

**Evidence:** `git diff --stat 757c3a42^1 757c3a42`

---

## Claim 24: "FP-211 (the script dropped unparsable rows ...; fixed at 757c3a42) ... Sonnet 5.5 also wrote rows the parser drops (2 of its 44 in the replay)"; "`hooks/live-verify-gate.sh`: its `enforcement` and `host_tools` patterns both start `^devcontainer-config/`. None of this branch's files match"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:53-55`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers FP-211's entry, the dropped-row count and the two gate patterns against the branch's file list. It does not establish how the gate behaves at commit time.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 23] · r2=Verified [r2 claim 19] · r3=Verified (compound) [r3 claim 19]
**Replicate annotations:** r2 (claim 19): "Does not re-parse the 30 replies, which the committed pre-fix `findings." · r3 (claim 20): "does not establish the hook's other refusal paths."

(Evidence and reasoning carried from r1 claim 23.)

`docs/failure-patterns.md:353` reads "**FP-211** 2026-12-14 symptom:lite-review-dropped-numbered-finding-rows...". The replay doc (`:105`) reads "Sonnet 5.5 42 (parsed rows; the replies hold 13, 41 and 44)", and `:99` reads "Sonnet 5.5 2 (run 10)". `hooks/live-verify-gate.sh:116` is `enforcement='^devcontainer-config/(...'` and `:124` is `host_tools='^devcontainer-config/(...'`. None of the branch's nine changed paths is under `devcontainer-config/`.

**Evidence:** `docs/failure-patterns.md:353`, `docs/working/research-2026-12-15-fix-drift-replay.md:99,105`, `hooks/live-verify-gate.sh:116,124`

---

## Claim 25: "Nothing records which model answered a loop's call: `findings.json` keeps the id that was asked for, the envelope's `modelUsage` showed that same undated id in the replay, and the loop's call passes no `--out`, so it writes neither file."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script's write path and the two wired callers. It does not establish whether the CLI logs the served model anywhere else.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 24] · r2=Verified (compound) [r2 claim 5] · r3=Verified [r3 claim 21]
**Replicate annotations:** r2 (claim 5): "Does not establish whether the envelope's `modelUsage." · r3 (claim 21): "does not establish whether the CLI's envelope would ever show a different model under an undated id."

(Evidence and reasoning carried from r1 claim 24.)

`scripts/lite-review.py:301` is `"model": args.model,`. Both files are written only inside `if args.out:` (`:317-322`). The stdout lines (`:328-340`) print the mode and findings and no model. All ten Sonnet envelopes' `modelUsage` keys are `claude-sonnet-5-5` (`$S/stats.out`). The callers are `workflows/review-fix-loop.md:128` and `workflows/pr-prep.md:230`, and neither passes `--out`.

**Evidence:** `scripts/lite-review.py:299-340`, `$S/stats.out`, `workflows/review-fix-loop.md:128`, `workflows/pr-prep.md:230`

---

## Claim 26: "`install.sh` copies it there; its devcontainer target stages it for the image instead, and the container's `~/.claude/scripts` is a symlink to the copy in the image, so there the change also needs an image rebuild." (and "For the dev cycle": "(`install.sh`; for the devcontainer target, plus an image rebuild)")

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:57,118`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two install targets and the linker. It does not establish the bless step or container-restart timing.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 25] · r2=Verified [r2 claim 20] · r3=Verified [r3 claim 22]
**Replicate annotations:** r2 (claim 20): "Does not run the install, which is host-only." · r2 (claim 21): "Does not establish that `git revert -m 1` merges cleanly later."

(Evidence and reasoning carried from r1 claim 25.)

`devcontainer-config/install.sh:146` is `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`. The usage text (`:34-38`) lists "1. devcontainer config -> $CLAUDE_DEVC_CONFIG_DIR" and "2. host Claude Code files -> ... ~/.claude". Target 1 stages the payload via `assemble "$stage/claude-home"` (`:509`). `devcontainer-config/Dockerfile:508` is `COPY claude-home/ /opt/claude-workflows/`, and `link-claude-home.sh:50,57` links `scripts` with `ln -sfn "$SRC/$name" "$target"`. `README.md:124` says the `~/.claude` entries are "Written only by `install.sh` after a reviewed y".

**Evidence:** `devcontainer-config/install.sh:34-38,136-146,481-510`, `devcontainer-config/Dockerfile:499-508`, `devcontainer-config/link-claude-home.sh:15-24,35-63`, `README.md:12-22,124`

---

## Claim 27: "Rollback: `git revert -m 1` of this branch's merge commit restores the old default, tests and sentence together; then re-run `install.sh` (for the devcontainer target, then rebuild the image: the linker only re-points symlinks at the copy in the image)"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:68`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the install route and the linker's role. It does not establish revert conflicts against later commits.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 26] · r2=Verified (compound) [r2 claim 21] · r3=Verified [r3 claim 23]
**Replicate annotations:** r2 (claim 21): "Does not establish that `git revert -m 1` merges cleanly later." · r3 (claim 23): "does not execute a revert or an install."

(Evidence and reasoning carried from r1 claim 26.)

The evidence is the same as for claim 25. The linker's own header (`link-claude-home.sh:21-23`) reads "Getting a change from the claude-workflows repo into a running session therefore requires a human on the host: edit the repo, run install.sh, read the diff, bless, rebuild."

**Evidence:** `devcontainer-config/link-claude-home.sh:15-24`

---

## Claim 28: "`rg -n 'claude-haiku-4-5' test scripts` prints nothing"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:93-94`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both greps at HEAD. "Name no model" holds for model ids and per-call cost: both files use "model" only in other senses ("security model", "data model").
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) [r1 claim 27a] · r2=Verified (compound) [r2 claim 14] · r3=Verified [r3 claim 24]
**Replicate annotations:** r2 (claim 14): "Does not establish that every end-to-end case leaves out `--model`." · r2 (claim 22): "Does not cover `runs/` or `docs/`, which name the old id on purpose." · r3 (claim 24): "does not cover other directories."

(Evidence and reasoning carried from r1 claim 27a.)

`$S/rg.out` shows hits at `scripts/lite-review.py:48,64`, `skills/code-review/SKILL.md:971,976,986` and `workflows/review-fix-loop.md:155-157`, and "exit 1" for the `claude-haiku-4-5` grep. SKILL.md:971 is the "Measured on haiku 4.5, ..." label line of the same section. Command: `rg ...`, cwd the checkout, 2026-12-15T06:11:18Z.

**Evidence:** `$S/rg.out`

---

## Claim 29: "`rg -n -i 'haiku' workflows skills guides scripts/lite-review.py` now matches only that sentence, the two header notes above, and the code-review skill's critic model selection section (its table and the "Never run a critic on `haiku`" rule under it ...)"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:93-94`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rg output at 30cb8387. All hits fall in the places the doc names. Does not establish anything about directories outside the four the command lists.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) [r1 claim 27b] · r2=Mostly accurate [r2 claim 23] · r3=Mostly accurate [r3 claim 25]
**Replicate annotations:** none

(Evidence and reasoning carried from r2 claim 23.)

The rg run (cwd worktree, exit 0) matched seven lines:
- `scripts/lite-review.py:48` and `:64`
- `workflows/review-fix-loop.md:155-157`
- `skills/code-review/SKILL.md:971` ("Measured on haiku 4.5, sonnet 5, opus 5 and fable 5 on 2026-07-29"), `:976` (the table row) and `:986` (the rule)

`:971` is the measurement label above the table. It sits inside the "Critic model selection" section, but the parenthetical "(its table and the ... rule under it)" does not mention it. More precise: "(the measurement label, its table and the ... rule under it)". Nothing outside the named places matches.

**Evidence:** `skills/code-review/SKILL.md:966-990`

---

## Claim 30: Verification: "after the test commit (ac72da8b) seven of the ten cases ... failed ...; after the script commit (e48e454c) all ten pass"; "132 of 132 pass at 8928aff7, and again at dad18359"; "`scripts/hermeticity-lint --root .`: 140 files, no unstubbed network spawns"; "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"; "the replay's ten Sonnet 5.5 calls went through this same script with `--model claude-sonnet-5-5` (all `is_error: false`, `subtype: success`), before `--strict-mcp-config` was added"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:98-102`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reruns at ac72da8b, e48e454c and HEAD (HEAD's code and test files are identical to dad18359's). It does not establish the 132 at 8928aff7 directly, which was not re-run there; `workflows/review-fix-loop.md` changed between 8928aff7 and dad18359.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 28] · r2=Verified [r2 claim 24] · r3=Verified [r3 claim 27]
**Replicate annotations:** r2 (claim 24): "Does not cover the exact stderr text of each failing case." · r2 (claim 25): "Does not re-run at 8928aff7 itself." · r2 (claim 26): "Does not establish behaviour with `--strict-mcp-config`, as the doc itself says."

(Evidence and reasoning carried from r1 claim 28.)

The reruns give these results:
- ac72da8b: "ok 3 notok 7". The failures are cases 1, 2 and 5–9, for example "not ok 1 ... `[ "$status" -eq 0 ]' failed".
- e48e454c: "ok 10 notok 0".
- HEAD, nine suites: "ok 132 notok 0".
- `$S/lint.out` reads "hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.", exit 0.
- `$S/confine.out` has the quoted first line, "confine exit 3".

The `git log -S'strict-mcp-config' -- scripts/lite-review.py` first hit is ac28c9f9 (2026-12-14 19:29), and `git show 6f152a30:scripts/lite-review.py | grep -c strict-mcp` is 0. `runs/.../run.sh.txt:15` runs `"$REPO/scripts/lite-review.py" ... --model "$M"`. All ten Sonnet envelopes have "False, 'success'" (`$S/stats.out`).

**Evidence:** `$S/bats-ac72da8b.out`, `$S/bats-e48e454c.out`, `$S/nine.out`, `$S/lint.out`, `$S/confine.out`, `$S/stats.out`, `runs/fix-drift-replay-2026-12-15/run.sh.txt:15`

---

## Claim 31: Review section: "one fact-check run, then the security, performance and api-consistency critics. No red row. Three amber rows ..., fixed in dad18359. Fifteen green rows"; "One departure from the code-review skill's text: the shared context block ... was written once to a scratch file that every agent read first, where the skill has it pasted into each prompt."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:106-110`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's rows against the "For the dev cycle" bullets. Does not judge whether C2 and C5 needed a bullet.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified [r1 claim 29] · r2=Mostly accurate [r2 claim 27] · r3=Verified [r3 claim 29]
**Replicate annotations:** r1 (claim 29): "does not establish the agents' actual inputs." · r3 (claim 29): "does not establish how pass 1 was run beyond its record."

(Evidence and reasoning carried from r2 claim 27.)

- The rubric has no 🔴 row, A1–A3 and C1–C15.
- These green rows have a dev-cycle bullet: C7 (H1), C8 (model not recorded), C9, C10, C11 (cost notes), C12 (`full` mode), C13 (`--help`), C14 (row 37) and C15 (`--range`).
- Two rows the branch does not act on have no bullet: C2 (Won't-Fix, the ac72da8b message) and C5 (Acknowledged, the model table).
- More precise: "those deferred or kept for the cycle are under ...". This is low stakes because C2's record is the rubric row itself.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:43-57`; `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:112-128`

---

## Claim 32: Proposed addendum to row 92 ("the condition did not fire as written (it asks for a widened prompt reporting at least 5 of the 25); ... Haiku 4.5 reported 0 of the 25, Haiku 5.5 2 and Sonnet 5.5 7"); "Decision-log row 37 says 'Haiku default' ... The sibling unit already noted that row's flag list lacks `--strict-mcp-config`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:114-115`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row texts and the counts. It does not establish whether the owner accepts the addendum.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 30] · r2=Verified (compound) [r2 claim 28] · r3=Verified [r3 claim 30]
**Replicate annotations:** r2 (claim 28): "Does not establish which separator the fix should use." · r3 (claim 30): "does not judge whether the addendum should be adopted." · r3 (claim 31): "does not establish that the host run has happened (it has not, per the line)."

(Evidence and reasoning carried from r1 claim 30.)

`docs/decisions/log.md:115` reads "Revisit if a replay of the ten ranges shows a widened prompt reporting at least 5 of the 25 diff-enough rows." The replay doc's `:86` gives "**0 / 25** | **2 / 25** ... | **7 / 25**". The sibling research doc's `:67` reads "**Decision log row 37** lists the call's flags and now lacks `--strict-mcp-config`".

**Evidence:** `docs/decisions/log.md:61,115`, `docs/working/research-2026-12-15-fix-drift-replay.md:86`, `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:67`

---

## Claim 33: "the host run the sibling unit filed (one `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift` on the subscription, envelope `subtype: success`)"; "the replay doc lists a second replicate (about $2.10) and the brief puts it out of scope"; "Roadmap. The line 'Agent: pin the fix-drift check to Sonnet 5.5'"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:117,119,120`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three references. It does not establish that the host run has happened (it has not, per the doc).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 31] · r2=— · r3=Verified (compound) [r3 claim 31]
**Replicate annotations:** r3 (claim 31): "does not establish that the host run has happened (it has not, per the line)."

(Evidence and reasoning carried from r1 claim 31.)

The three references check out:
- Sibling doc `:65`: "**Live check owed (not a gate):** one host run of `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift` ... (envelope `subtype: success`)".
- Replay doc `:162`: "A second replicate of the Sonnet 5.5 and Haiku 5.5 runs (about $2.10)".
- Brief `:33`: "A second replicate of the replay, or any other live model run." (out of scope).
- `docs/roadmap.md:57`: "**Agent: pin the fix-drift check to Sonnet 5.5**".

**Evidence:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:65`, `docs/working/research-2026-12-15-fix-drift-replay.md:162`, `docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md:33`, `docs/roadmap.md:57`

---

## Claim 34: "Nearly every prompt token of a call (all but about ten) is billed as a one-hour cache write (`cacheCreationEphemeral1hInputTokens`) and none is ever read back (`cacheReadInputTokens` 0 in all thirty envelopes) ... The reviewer's fit puts Sonnet 5.5's input at $4 per million tokens, twice its list input price, so about a third of a Sonnet call pays for a cache entry nobody reads."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:122`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the envelope fields, the fitted $4/Mtok and the one-third share. "Twice its list input price" is checked only indirectly: the same fit gives Haiku 4.5 $2.00/Mtok against its $1/Mtok list input price (a 2x one-hour write premium under `costBasis: list`). No Sonnet 5.5 price list was read, and the pass-1 reviewer called the 2x an inference.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 32] · r2=Verified (compound) [r2 claim 6] · r3=Verified [r3 claim 33]
**Replicate annotations:** r2 (claim 6): "Does not establish whether the headless CLI can skip the cache write." · r2 (claim 7): "Does not establish the CLI's internal pricing rule beyond what the envelopes show." · r3 (claim 33): "does not establish whether the cache write can be skipped."

(Evidence and reasoning carried from r1 claim 32.)

The uncached `inputTokens` are 9 (Haiku 4.5) or 2 (others) in every envelope, against 15k–55k cache-creation tokens, all of them `cacheCreationEphemeral1hInputTokens`, with "'cacheReadInputTokens': 0" in all 30. `$S/fit.out` gives "claude-sonnet-5-5 fit $/Mtok cache-write 4.0001 output 10.0001 input share 0.674 - 0.787" and "claude-haiku-4-5-20251001 fit $/Mtok cache-write 2.0 output 5.0005".

**Evidence:** `runs/fix-drift-replay-2026-12-15/*/run*/raw-envelope.json` (`modelUsage`), `$S/fit.out`, `docs/reviews/performance-review-2026-12-15-lite-review-pin-sonnet-p1.md:53`

---

## Claim 35: "The largest measured call cost $0.30 for a 95 KB diff. The script accepts diffs up to 192 KB, and the reviewer's straight-line estimate for one that size is about 47 cents [an estimate, not measured]."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:123`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as claim 10. The 47 cents is the reviewer's token-on-bytes line, and a cost-on-bytes line gives about 53 cents, so the figure is method-dependent, as its label says.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 33] · r2=Verified (compound) [r2 claim 8] · r3=Verified [r3 claim 34]
**Replicate annotations:** r2 (claim 8): "Does not establish 47 cents as the only reasonable extrapolation: a straight line fitted directly to cost against diff bytes gives about 53 cents at the cap."

(Evidence and reasoning carried from r1 claim 33.)

Run 8 costs $0.2988, and its diff is 95046 bytes (`$S/fit.out` "diff bytes [... 95046 ...]"). The cap is `default=192` (`scripts/lite-review.py:270`), with `len(diff) > args.max_diff_kb * 1024` at `:280`.

**Evidence:** `$S/stats.out`, `$S/fit.out`, `scripts/lite-review.py:270-282`

---

## Claim 36: "The header's '~7.5k tokens' overhead figure is from 2026-08 on Haiku 4.5 and is labelled so. The reviewer's fit over the ten ranges suggests about 15k fixed tokens per Sonnet 5.5 call (low confidence: the figure includes the prompt template)."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:124`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the label and the regression intercept. It does not establish the true harness overhead, which needs an empty-range host run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 34] · r2=Verified (compound) [r2 claim 9] · r3=Verified [r3 claim 34]
**Replicate annotations:** r2 (claim 9): "Does not measure the overhead directly; no empty-diff call exists."

(Evidence and reasoning carried from r1 claim 34.)

`scripts/lite-review.py:63-65` reads "Measured overhead ~7.5k tokens vs ~33k default (2026-08, when the default model was Haiku 4.5; not re-measured since, and models count tokens differently)." `$S/fit.out` gives a Sonnet "intercept/slope (14847.52..., 0.4263...)".

**Evidence:** `scripts/lite-review.py:63-65`, `$S/fit.out`

---

## Claim 37: "Constraint H1 (`docs/constraints.md`: code that reviews a change runs from a copy the change cannot edit) lists one interim exception, the health check, and not this one."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:125`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers H1's text. It does not establish whether the exception list should change.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate [r1 claim 35] · r2=Mostly accurate (compound) [r2 claim 4] · r3=Verified [r3 claim 35]
**Replicate annotations:** r2 (claim 4): "does not name the fix-drift check holds."

(Evidence and reasoning carried from r1 claim 35.)

`docs/constraints.md:3` reads "Known interim exception (Q-149 [2]): the health check runs the change's own `scripts/` and `test/`, and a self-merged `install.sh` reaches the host at the next release." That one labelled exception covers two cases. "One interim exception, the health check" omits the `install.sh` clause. The conclusion that the drift check is not listed holds. A precise version would be "lists one interim exception (the health check, and install.sh reaching the host), and not this one". The workflow quote in the same bullet, "in claude-workflows itself the script is `scripts/lite-review.py`", matches `workflows/review-fix-loop.md:129-130`.

**Evidence:** `docs/constraints.md:3`, `workflows/review-fix-loop.md:129-130`

---

## Claim 38: "A row in `docs/reviews/override-log.md` (2026-11-20, `fix/six-still-true-rows`) kept the dated Haiku id because 'the dated pin keeps the loop's fix-drift results reproducible'; this branch leaves that behind, because the replay and the model table give no dated id for Sonnet 5.5."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the quoted row and the replay's ids. The model-table half is unverifiable on disk (see claim 18b).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 36] · r2=Verified (compound) [r2 claim 28] · r3=Verified [r3 claim 36]
**Replicate annotations:** r2 (claim 28): "Does not establish which separator the fix should use." · r3 (claim 36): "does not establish that no dated Sonnet 5."

(Evidence and reasoning carried from r1 claim 36.)

`docs/reviews/override-log.md:932` reads "| 2026-11-20 | `fix/six-still-true-rows` | ... | Won't-Fix | ... the dated pin keeps the loop's fix-drift results reproducible, ...". All ten Sonnet `modelUsage` keys and `canonicalModel` are the undated `claude-sonnet-5-5`.

**Evidence:** `docs/reviews/override-log.md:932`, `$S/stats.out`

---

## Claim 39: "`--help` prints a default for `--model` only: `--mode`, `--max-diff-kb` and `--timeout` still print none."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--help` output at HEAD. It does not establish behaviour beyond the help text.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 37] · r2=Verified (compound) [r2 claim 28] · r3=—
**Replicate annotations:** r2 (claim 28): "Does not establish which separator the fix should use."

(Evidence and reasoning carried from r1 claim 37.)

`$S/help.out` has "--model MODEL         model id for the call (default: claude-sonnet-5-5)", "--mode {full,fix-drift}" with no default, "abort if the diff exceeds this (a diff this large ... not a lite pass)" and "--timeout TIMEOUT     seconds per call". Command: `python3 scripts/lite-review.py --help`, cwd the checkout, exit 0, 2026-12-15T06:05:46Z.

**Evidence:** `$S/help.out`, `scripts/lite-review.py:263-273`

---

## Claim 40: "`scripts/lite-review.py` runs `git diff <value>`, so a value starting with `-` would be read by git as an option. The value comes from the loop or the operator."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:128`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the argv shape and the repo rule's wording; git was not run with a dash-leading value.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified [r1 claim 38] · r2=Verified (compound) [r2 claim 28] · r3=Mostly accurate [r3 claim 37]
**Replicate annotations:** r1 (claim 38): "does not establish what any particular git option would do." · r2 (claim 28): "Does not establish which separator the fix should use."

(Evidence and reasoning carried from r3 claim 37.)

The mechanism holds: `scripts/lite-review.py:276`, `sh(["git", "diff", args.rev_range], cwd=args.repo)`, with no separator. The rule is narrower than the doc says. `/workspace/CLAUDE.md` (Code): "put `--` or `./` before path arguments". A revision range is not a path, and `--` before it would make git read it as a pathspec. The separator this case needs is `--end-of-options`, which the bullet's own title names. Precise version: "the repo's rule puts a separator before operator-shaped path arguments; for a revision the equivalent is `--end-of-options`".

**Evidence:** `scripts/lite-review.py:276`, `CLAUDE.md` (repo rules, "Code", first bullet)

---

## Claim 41: "`full` is the default for a manual run only: nothing in the loop runs it, so a claim that ... a pass on another model is 'just a flag' on it, describes a mode no step calls."

**Location:** `scripts/lite-review.py:18-22`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wired callers in the directories the closeout test scans. Calls through variables or outside those directories are not covered (the test says so).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 39] · r2=Verified [r2 claim 31] · r3=Verified (compound) [r3 claim 38]
**Replicate annotations:** r2 (claim 31): "Does not cover calls through a variable or split across lines, as the test's own comment says."

(Evidence and reasoning carried from r1 claim 39.)

`:266` is `ap.add_argument("--mode", choices=["full", "fix-drift"], default="full")`. Both wired calls pass `--mode fix-drift` (`workflows/review-fix-loop.md:128`, `workflows/pr-prep.md:230`). Test 10, "closeout A10: every lite-review.py call the loop runs passes --mode fix-drift", passed ("ok 10" in `$S/bats.out`).

**Evidence:** `scripts/lite-review.py:266`, `$S/bats.out`, `test/lite-review-fix-drift-prompt.bats:177-194`

---

## Claim 42: "Model: DEFAULT_MODEL (--help shows it) is the default for both modes. Until 2026-12-15 it was Haiku 4.5 (a dated snapshot id); it moved to Sonnet 5.5 on the recall the fix-drift replay measured (...; the figures are in workflows/review-fix-loop.md, 'Fix-commit drift check'). The replay ran fix-drift only: `full` takes the same default with no measurement behind it."

**Location:** `scripts/lite-review.py:47-53`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the constant, `--help`, the old id's form and the replay's mode. "Until 2026-12-15" is the loop's date label: main still holds the Haiku id until this branch merges, and the branch commits are dated 2026-12-14 -0800 (2026-12-15 UTC).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 40] · r2=Verified [r2 claim 29] · r3=Verified (compound) [r3 claim 38]
**Replicate annotations:** r2 (claim 29): "Does not establish that `full` was never run on Sonnet 5."

(Evidence and reasoning carried from r1 claim 40.)

`$S/help.out` shows "(default: claude-sonnet-5-5)". On main, the constant is `DEFAULT_MODEL = "claude-haiku-4-5-20251001"`, which is dated. `run.sh.txt:15` passes `--mode fix-drift`. The workflow section "## Fix-commit drift check (lite)" holds the figures (`workflows/review-fix-loop.md:125,153-158`).

**Evidence:** `$S/help.out`, `scripts/lite-review.py:100,267`, `runs/fix-drift-replay-2026-12-15/run.sh.txt:15`, `workflows/review-fix-loop.md:125-158`

---

## Claim 43: "Measured overhead ~7.5k tokens vs ~33k default (2026-08, when the default model was Haiku 4.5; not re-measured since, and models count tokens differently)."

**Location:** `scripts/lite-review.py:63-65`
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the date and model attribution and that the models count tokens differently. It does not establish the 7.5k figure itself, which comes from a 2026-08 measurement not in this diff.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 41] · r2=Verified [r2 claim 30] · r3=Verified (compound) [r3 claim 38]
**Replicate annotations:** r2 (claim 30): "Does not establish that the 7."

(Evidence and reasoning carried from r1 claim 41.)

The figure first appears at ad33ce201 (2026-08-20), with `DEFAULT_MODEL = "claude-haiku-4-5-20251001"` (`git show ad33ce201:scripts/lite-review.py:21,36`). `git log -S'7.5k'` shows only that commit, so the figure was not re-measured. Range 1 reads 37,277 prompt tokens on Haiku 4.5 against 48,976 on Sonnet 5.5 for the same script, range and mode (`$S/stats.out`).

**Evidence:** `git show ad33ce201:scripts/lite-review.py`, `$S/stats.out`

---

## Claim 44: `DEFAULT_MODEL = "claude-sonnet-5-5"` with `help="model id for the call (default: %(default)s)"` — the default for both modes, printed by `--help`

**Location:** `scripts/lite-review.py:100,267-268`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers argparse's default and the help text. It does not establish what the live CLI resolves the id to.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 42] · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

(Evidence and reasoning carried from r1 claim 42.)

`:267-268` is `ap.add_argument("--model", default=DEFAULT_MODEL,` / `help="model id for the call (default: %(default)s)")`. `args.model` reaches `run_claude(prompt, args.model, args.timeout)` (`:287`) for either template (`:284`). The `--help` output is as in claim 37.

**Evidence:** `scripts/lite-review.py:100,267-268,284-287`, `$S/help.out`

---

## Claim 45: The stub is as strict as before; only the id literals changed

**Location:** `test/lite-review-fix-drift-prompt.bats:24,78,86,89`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff of the test file and a run at HEAD. It does not establish strictness for the system-prompt content, which is checked only as non-empty before and after.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 43] · r2=Verified (compound) [r2 claim 32] · r3=Verified (compound) [r3 claim 39]
**Replicate annotations:** r2 (claim 32): "Does not establish that the stub is as strict as the real `claude` CLI on flags it never sends."

(Evidence and reasoning carried from r1 claim 43.)

`git diff main...HEAD -- test/lite-review-fix-drift-prompt.bats` has four `-`/`+` pairs. Each pair replaces `claude-haiku-4-5-20251001` with `claude-sonnet-5-5` and changes nothing else (`expect=(-p --model claude-sonnet-5-5 --output-format json)` and the three `run claude -p --model claude-sonnet-5-5 ...` lines). The argc check and the per-position checks (`:23-32`) are unchanged. `scripts/run-tests.sh test/lite-review-fix-drift-prompt.bats` gives "1..10" and ok 1–10, exit 0, at 2026-12-15T06:05:46Z, cwd the checkout.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:20-37`, `$S/bats.out`

---

## Claim 46: "Mechanics: the script is a headless `claude -p` call on the subscription (custom system prompt, no tools, no MCP servers (`--strict-mcp-config`), no CLAUDE.md discovery)."

**Location:** `workflows/review-fix-loop.md:151-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the argv and cwd `run_claude` builds. It does not establish the live CLI's honouring of each flag.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 44] · r2=Verified [r2 claim 33] · r3=Verified [r3 claim 40]
**Replicate annotations:** r2 (claim 33): "Does not re-score recall by hand."

(Evidence and reasoning carried from r1 claim 44.)

`scripts/lite-review.py:239-250` contains `"claude", "-p",`, `"--system-prompt", SYSTEM_PROMPT,`, `"--tools", "",`, `"--strict-mcp-config",` and `cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery`.

**Evidence:** `scripts/lite-review.py:234-257`

---

## Claim 47: "Its default model is Sonnet 5.5, because a replay of the check on ten past fix ranges, one run per model, had it report 7 of the 25 faults that a later full pass found and the fix diff alone was enough to show (3 of the 7 only in part), against 0 for Haiku 4.5 (the default until 2026-12-15) and 2 for Haiku 5.5."

**Location:** `workflows/review-fix-loop.md:153-156`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the replay doc's scored counts and design. It does not establish the hand scoring itself. The counts are of parsed rows: the replay doc gives Sonnet 8 when a parser-dropped row is counted, and Haiku 5.5's 2 includes 1 partial.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 45] · r2=Verified [r2 claim 33] · r3=Verified [r3 claim 40]
**Replicate annotations:** r2 (claim 33): "Does not re-score recall by hand."

(Evidence and reasoning carried from r1 claim 45.)

The replay doc's `:86` is "| **Found** | | | **0 / 25** | **2 / 25** (1 + 1 partial) | **7 / 25** (4 + 3 partial) |". Its `:23` reads "This is one replicate per model per range". `:27` reads that the key's 25 rows are those where "the diff alone was enough to report them" from later passes' rubrics. `run.sh.txt:10` lists ten ranges. The Haiku 4.5 date label is as in claim 40.

**Evidence:** `docs/working/research-2026-12-15-fix-drift-replay.md:14-27,86`, `runs/fix-drift-replay-2026-12-15/run.sh.txt:10`

---

## Claim 48: "A Sonnet 5.5 call in that replay read 21k–55k input tokens and cost about 20 cents on average at list price, 1.4 times Haiku 4.5"

**Location:** `workflows/review-fix-loop.md:156-158`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten Sonnet and ten Haiku 4.5 envelopes, recomputed. It does not establish cost on diffs larger than the replay's (max 95 KB; see claim 33) or under a subscription.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 46] · r2=Verified [r2 claim 33] · r3=Verified [r3 claim 40]
**Replicate annotations:** r2 (claim 33): "Does not re-score recall by hand."

(Evidence and reasoning carried from r1 claim 46.)

`$S/fit.out` gives "claude-sonnet-5-5 ... mean cost 0.1951214 prompt tokens 21043 - 54655" and "ratio sonnet/haiku4.5 mean cost 1.4425334348639318". The envelopes have `"costBasis": "list"` (run 1 `modelUsage`).

**Evidence:** `$S/fit.out`, `$S/stats.out`, `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/raw-envelope.json`

---

## Claim 49: Commit ac72da8b: "The strict claude stub and its three direct cases now expect --model claude-sonnet-5-5."

**Location:** commit ac72da8b message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count wording. It does not establish anything about behaviour.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate [r1 claim 47a] · r2=Mostly accurate [r2 claim 36] · r3=Mostly accurate [r3 claim 41]
**Replicate annotations:** none

(Evidence and reasoning carried from r1 claim 47a.)

There are three direct stub calls, in two test cases (`test/lite-review-fix-drift-prompt.bats:75-92`; claim 16). This was already recorded as rubric C2 (Won't-Fix; corrected in the dad18359 message), so nothing new is owed.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:75-92`

---

## Claim 50: Commit ac72da8b: "Seven end-to-end cases fail until the script's default moves (next commit): the script still sends the old id and the stub exits 64."

**Location:** commit ac72da8b message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suite at ac72da8b. It does not establish the stub's exit code per case beyond the failed status assertions.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 47b] · r2=Verified [r2 claim 36] · r3=Verified [r3 claim 41]
**Replicate annotations:** none

(Evidence and reasoning carried from r1 claim 47b.)

`$S/bats-ac72da8b.out` gives "ok 3 notok 7". The seven are cases 1, 2, 5, 6, 7, 8 and 9, the end-to-end ones, each failing at `[ "$status" -eq 0 ]`. At ac72da8b, the script's `DEFAULT_MODEL` was still the Haiku id, and the stub's position-2 check (`exit 64`) refuses it.

**Evidence:** `$S/bats-ac72da8b.out`, `test/lite-review-fix-drift-prompt.bats:24-27`

---

## Claim 51: Commit e48e454c: "DEFAULT_MODEL moves from claude-haiku-4-5-20251001 to claude-sonnet-5-5 ... --help now shows the default ... Tests: the ten cases of test/lite-review-fix-drift-prompt.bats pass again (seven were red after the previous commit)."

**Location:** commit e48e454c message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the constant, `--help` and the suite at e48e454c. It does not establish anything about live calls ("No live claude call was made" is stated).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 48] · r2=Verified (compound) [r2 claim 35] · r3=Verified (compound) [r3 claim 42]
**Replicate annotations:** none

(Evidence and reasoning carried from r1 claim 48.)

`$S/bats-e48e454c.out` gives "ok 10 notok 0". The `--help` line is as in claim 37.

**Evidence:** `$S/bats-e48e454c.out`, `$S/help.out`

---

## Claim 52: Commit 8928aff7: "the old token estimate was low for real fix batches on either model (the replay's Haiku 4.5 calls read 15.7k-41.9k input tokens)"

**Location:** commit 8928aff7 message
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the replay's ranges against "~10–15k". It does not establish typical fix-batch sizes outside the ten ranges.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 49] · r2=Verified (compound) [r2 claim 34] · r3=Verified (compound) [r3 claim 42]
**Replicate annotations:** r2 (claim 34): "Does not re-run tests at dad18359 itself (see claim 25 for why HEAD stands in)."

(Evidence and reasoning carried from r1 claim 49.)

`$S/fit.out` gives "claude-haiku-4-5-20251001 ... prompt tokens 15691 - 41947". The minimum is already above the old upper bound of 15k.

**Evidence:** `$S/fit.out`

---

## Claim 53: Commit 203369eb: "verification (132 of 132 on the affected suites, hermeticity lint clean, confine-tests probe exit 3)"

**Location:** commit 203369eb message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a rerun at HEAD, whose code and test files are unchanged since 8928aff7 apart from `workflows/review-fix-loop.md` wording. It does not establish a run at 203369eb itself.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 50] · r2=— · r3=Verified (compound) [r3 claim 42]
**Replicate annotations:** none

(Evidence and reasoning carried from r1 claim 50.)

`$S/nine.out` gives "ok 132 notok 0", `$S/lint.out` gives "140 test file(s) checked, no unstubbed network spawns." and `$S/confine.out` gives "confine exit 3".

**Evidence:** `$S/nine.out`, `$S/lint.out`, `$S/confine.out`

---

## Claim 54: Commit dad18359: "the Haiku 4.5 calls read 15.7k to 41.9k ... says the 20 cents is an average (the calls cost 12 to 30 cents) ... Tests: the nine affected suites, 132 of 132 ... wording only; no code line changes."

**Location:** commit dad18359 message
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ranges, the Sonnet per-call cost range, the suite count and the touched files. "The calls" in "12 to 30 cents" means the Sonnet 5.5 calls; the Haiku 4.5 calls cost 8.9–18 cents.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 51] · r2=Verified (compound) [r2 claim 34] · r3=Verified [r3 claim 43]
**Replicate annotations:** r2 (claim 34): "Does not re-run tests at dad18359 itself (see claim 25 for why HEAD stands in)."

(Evidence and reasoning carried from r1 claim 51.)

`$S/stats.out` gives a Sonnet "min 0.122778 max 0.29877600000000004". `git diff --stat 203369eb dad18359` touches only `docs/working/research-...pin-sonnet.md` and `workflows/review-fix-loop.md`. `$S/nine.out` gives 132 of 132. The other bullets are checked in claims 3–6.

**Evidence:** `$S/stats.out`, `$S/nine.out`, `git diff --stat 203369eb dad18359`

---

## Claim 55: Commit ad59d900: "one fact-check run (41 claims) ... Three amber rows, all wording, all fixed in dad18359; fifteen green rows ... Size: 37 code lines against main ... The research doc gains one more dev-cycle note (--range and --end-of-options, older than this branch)."

**Location:** commit ad59d900 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the size by pr-prep's own command. It does not establish the pass-1 claim verdicts.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 52] · r2=Verified (compound) [r2 claim 35] · r3=Verified (compound) [r3 claim 44]
**Replicate annotations:** none

(Evidence and reasoning carried from r1 claim 52.)

The pass-1 report reads "**Total claims checked:** 41". The rubric has A1–A3 and C1–C15. The size command, with the pathspecs from `workflows/pr-prep.md`, printed "37" (`$S/rg.out`; numstat 14+4, 4+4, 8+3). `git show ad59d900 -- docs/working` adds "+- **`--range` reaches `git diff` with no `--end-of-options`**".

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md:9`, `$S/rg.out`, `workflows/pr-prep.md:86-92`

---

## Claim 56: Commit 30cb8387: "A Review section: what pass 1 ran and found, that the fix-commit drift check was not run (a live claude call, which the brief forbids), and that the shared review context went to the agents as one file. ... research doc only."

**Location:** commit 30cb8387 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's file list and the section's content. It does not establish the brief's wording beyond its out-of-scope line.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified [r1 claim 53] · r2=Verified (compound) [r2 claim 35] · r3=Verified (compound) [r3 claim 44]
**Replicate annotations:** none

(Evidence and reasoning carried from r1 claim 53.)

`git show --stat 30cb8387` lists only `docs/working/research-2026-12-15-lite-review-pin-sonnet.md | 12`. The doc's `## Review` (`:104-110`) has the three bullets described. The brief's `:33` puts "any other live model run" out of scope.

**Evidence:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:104-110`, `docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md:33`

---

## Claim 57: C5 Acknowledged: the bundled `claude-api` skill's table, "cached 2026-11-03, row 'Claude Sonnet 5.5, `claude-sonnet-5-5`'"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bundled skill that ships with CLI 2.1.347, which this session loaded. Does not establish that Anthropic will never publish a dated Sonnet 5.5 id.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified (compound) [r2 claim 3] · r3=Verified [r3 claim 7]
**Replicate annotations:** r3 (claim 7): "does not establish its on-disk path in the user's install."

(Evidence and reasoning carried from r2 claim 3.)

The `claude-api` skill, loaded in this run from `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/claude-api/SKILL.md`, has the heading "Current Models (cached: 2026-11-03)". It has the row `| Claude Sonnet 5.5 | `claude-sonnet-5-5` | 1M | $2.00 | $10.00 |` and the rule "Use only the exact model ID strings from the table - they are complete as-is; never append date suffixes". The pass-1 fact-check could not find this table on disk. It is on disk under the bundled-skills directory, so the pass-1 Unverifiable (C5) now resolves to Verified.

**Evidence:** `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/claude-api/SKILL.md` (section "Current Models")

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 7** (`docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:49`): C7: "the drift check runs `scripts/lite-review.py` from the branch's own checkout (`workflows/review-fix-loop.md:129-130`) ... constraint H1's exception list names the health check only"
- **Claim 12** (`docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:65`): Considered Overrides row: "Prior finding: `scripts/lite-review.py:68` `DEFAULT_MODEL` pins a dated Haiku id where the sibling script uses an alias; `--model` passed unvalidated" and the quoted Reason
- **Claim 29** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:93-94`): "`rg -n -i 'haiku' workflows skills guides scripts/lite-review.py` now matches only that sentence, the two header notes above, and the code-review skill's critic model selection section (its table and
- **Claim 31** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:106-110`): Review section: "one fact-check run, then the security, performance and api-consistency critics. No red row. Three amber rows ..., fixed in dad18359. Fifteen green rows"; "One departure from the code-
- **Claim 37** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:125`): "Constraint H1 (`docs/constraints.md`: code that reviews a change runs from a copy the change cannot edit) lists one interim exception, the health check, and not this one."
- **Claim 40** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:128`): "`scripts/lite-review.py` runs `git diff <value>`, so a value starting with `-` would be read by git as an option. The value comes from the loop or the operator."
- **Claim 49** (commit ac72da8b message): Commit ac72da8b: "The strict claude stub and its three direct cases now expect --model claude-sonnet-5-5."

### Unverifiable
- **Claim 19** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:23`): "The bundled `claude-api` skill's model table (cached 2026-11-03) lists the same id for Claude Sonnet 5.5 and says its ids are complete without a date suffix." Replicates 2 and 3 found the table on disk under the bundled-skills directory and verdicted it Verified; replicate 1 searched only the installed skills and plugins. Most-severe-wins keeps Unverifiable.

## Escalations

No replicate escalated anything to a critic (all three Goal-Alignment Notes say "nothing"). Notes addressed to the orchestrator:

- `workflows/review-fix-loop.md:170-171` (r1, Out of scope; addressee: orchestrator): the unchanged line "The script is installed at `~/.claude/scripts/` by both install routes (README and the devcontainer linker)" carries the wording pass 1 corrected in the research doc (rubric A2 and C3). Not in this diff.
- `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:123` (r2, note): the 47-cent estimate at the diff cap depends on the method; a straight line of cost on diff bytes gives about 53 cents. Both are estimates and neither is in shipped text. The "95 KB" diff is 94,583 characters as the script counts them (95,046 bytes by `wc -c`, r3), against a cap of 192 x 1024.
- `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:47` (r2, note): pass 1's Unverifiable on the model table resolves; the table is on disk in the bundled `claude-api` skill and confirms the id, the no-date-suffix rule and the $2 / $10 list price.

## Verdict stability

- Clusters: 57
- All reporting replicates agreed: 51
- Verdicts disagreed: 6
- Agreement rate: 51/57 = 89%

Disagreeing clusters:

- Claim 7: r1=Mostly accurate [r1 claim 7] · r2=Mostly accurate (compound) [r2 claim 4] · r3=Verified (compound) [r3 claim 8]
- Claim 19: r1=Unverifiable [r1 claim 18b] · r2=Verified (compound) [r2 claim 3] · r3=Verified [r3 claim 15]
- Claim 29: r1=Verified (compound) [r1 claim 27b] · r2=Mostly accurate [r2 claim 23] · r3=Mostly accurate [r3 claim 25]
- Claim 31: r1=Verified [r1 claim 29] · r2=Mostly accurate [r2 claim 27] · r3=Verified [r3 claim 29]
- Claim 37: r1=Mostly accurate [r1 claim 35] · r2=Mostly accurate (compound) [r2 claim 4] · r3=Verified [r3 claim 35]
- Claim 40: r1=Verified [r1 claim 38] · r2=Verified (compound) [r2 claim 28] · r3=Mostly accurate [r3 claim 37]

---

Appended from the Stage 2.5 pass (one run; `code-fact-check-submitted-claims-2026-12-15-lite-review-pin-sonnet.md`): the critics' routed endorsement claims, numbered on from claim 57. Its own "Claims Requiring Attention" list, if any, is kept under it.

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
