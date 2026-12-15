Commit: 30cb8387

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-lite-review-pin-sonnet (claude-workflows, branch `feat/lite-review-pin-sonnet`)
**Scope:** full branch `git diff main...HEAD` (merge base 5913dbe1, HEAD 30cb8387), apart from the four `docs/reviews/*-2026-12-15-lite-review-pin-sonnet-p1.md` pass-1 reports (read as evidence only). Files: `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md`, `docs/working/research-2026-12-15-lite-review-pin-sonnet.md`, `scripts/lite-review.py`, `test/lite-review-fix-drift-prompt.bats`, `workflows/review-fix-loop.md`, and the messages of the eight branch commits.
**Checked:** 2026-12-15 (UTC)
**Total claims checked:** 55
**Summary:** 50 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) read first. The relevant pattern family is miscounted test totals in commit messages (entries at lines 28, 30 and 33). Every test count on this branch was re-run (claims 13, 28, 47b, 48, 50, 51), and none matches that pattern.

Execution logs are in `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-lite-review-pin-sonnet/fc-final-r1/` (called `$S` below). They are `stats.out` (per-run envelope and findings figures), `fit.out` (cost and token fits, from `fit.py`), `help.out`, `bats.out`, `bats-ac72da8b.out`, `bats-e48e454c.out`, `nine.out`, `lint.out`, `confine.out` and `rg.out`. All ran between 2026-12-15T06:05Z and 06:12Z. No live `claude`, network or `--range` run of the script was made.

---

## Claim 1: "fact-check k=1, then the security, performance and api-consistency critics; no short-circuit, since no fact-check Incorrect was behavioral; Stage 2.5 does not run on a loop pass" / "(63 KB ...)" / "The shared `code-fact-check-report.md` is left as on main"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:6-12`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pass-1 composition, the size of the pass-1 shared file, the skill's Stage 2.5 loop-pass skip and the unchanged shared report. It does not establish what the pass-1 agents did beyond what their committed reports record.
**Legibility-target:** for-orchestrator-synthesis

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

On main, `workflows/review-fix-loop.md:151` reads "(Haiku by" and `:153` reads "discovery — ~10–15k tokens/call)." A grep for haiku, sonnet, model and token in `workflows/pr-prep.md` finds only unrelated hits ("Infrastructure/model changes", "data model"). That summary is paraphrased because the claim is about the absence of a match.

**Evidence:** `git show main:workflows/review-fix-loop.md:151-153`, `workflows/pr-prep.md:98,285`

---

## Claim 18a: "Taken from the replay's research doc, line 18 ... `> | claude-sonnet-5-5 | 7 / 25 (28%) | 4 / 3 | $1.95 | 52,547 | 6.0 min |`"; "`findings.json` line 3 is `"model": "claude-sonnet-5-5",`, and that run's `raw-envelope.json` has `claude-sonnet-5-5` as the only key of `modelUsage`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:19-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted line and the run-1 files. It does not establish anything the id resolves to outside the replay.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/research-2026-12-15-fix-drift-replay.md:18` is "| `claude-sonnet-5-5` | 7 / 25 (28%) | 4 / 3 | $1.95 | 52,547 | 6.0 min |". In `$S/stats.out`, run 1's `modelUsage` keys are "['claude-sonnet-5-5']". The envelope also has `"canonicalModel": "claude-sonnet-5-5"`.

**Evidence:** `docs/working/research-2026-12-15-fix-drift-replay.md:18`, `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/findings.json:3`, `$S/stats.out`

---

## Claim 18b: "The bundled `claude-api` skill's model table (cached 2026-11-03) lists the same id for Claude Sonnet 5.5 and says its ids are complete without a date suffix."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:23`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a search for the table on disk only. It does not establish the table's content.
**Legibility-target:** for-orchestrator-synthesis

`rg -l -i 'sonnet-5-5|Sonnet 5\.5'` over `~/.claude/skills` and `~/.claude/plugins` finds no claude-api model table. Paraphrased: no quote is available because the claim is about the absence of a match. Checking it would need the bundled skill's reference files. The id itself stands on claim 18a.

**Evidence:** search of `/home/node/.claude/skills`, `/home/node/.claude/plugins` (no hit)

---

## Claim 19: "whose ten Sonnet 5.5 calls read 21,043 to 54,655 input tokens (the Haiku 4.5 calls 15,691 to 41,947 on the same ranges)"; "range 1: 37,277 against 48,976 input tokens for the same prompt"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:32-33`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers prompt tokens (input + cache creation + cache read) from the 20 envelopes. It does not establish a tokenizer explanation of the difference.
**Legibility-target:** for-orchestrator-synthesis

`$S/stats.out` gives "== claude-sonnet-5-5 ... in min 21043 max 54655" and "== claude-haiku-4-5-20251001 ... in min 15691 max 41947". Run 1 is "(1, 37277, ..." for Haiku 4.5 and "(1, 48976, ..." for Sonnet 5.5. Both are on range `13562ca9..06cdbbec`, through the same script and mode (`run.sh.txt:15`).

**Evidence:** `$S/stats.out`, `runs/fix-drift-replay-2026-12-15/run.sh.txt:15`

---

## Claim 20: "Sonnet 5.5 $1.95 over ten calls, $0.12 to $0.30 a call, mean $0.195; Haiku 4.5 $1.35, mean $0.135. So about 20 cents a fix batch against 14, 1.4 times, about 6 cents more. Constraint S7 ... does not gate an increase. Constraint S2 (no new mandatory agent dispatch per pass) is not touched"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:37`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers envelope `total_cost_usd` (`costBasis: list`) and the constraint texts. It does not establish subscription-quota cost.
**Legibility-target:** for-orchestrator-synthesis

`$S/stats.out` gives "sum cost 1.951214 mean 0.1951214 min 0.122778 max 0.29877600000000004" for Sonnet and "sum cost 1.35263 mean 0.135263" for Haiku 4.5. `$S/fit.out` gives "ratio sonnet/haiku4.5 mean cost 1.4425...", and the difference is 0.060. `docs/constraints.md:21` reads "S7: ... a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check." `:16` reads "S2: ... add no new mandatory agent dispatch per pass".

**Evidence:** `$S/stats.out`, `$S/fit.out`, `docs/constraints.md:16,21`

---

## Claim 21: Invariants: "The headless call's flags do not change ... The stub stays exact-argv ... `FINDING_RE`, the prompts, the exit codes and the output format are untouched ... `--model` still overrides the default."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:41-44`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch diff of `scripts/lite-review.py`, which touches only header prose, the constant and the `--model` help. It does not establish the live CLI's behaviour with these flags.
**Legibility-target:** for-orchestrator-synthesis

The script's diff hunks are the header (`@@ -19,7`, `@@ -44,6`, `@@ -53,7`), `-DEFAULT_MODEL = "claude-haiku-4-5-20251001"` / `+DEFAULT_MODEL = "claude-sonnet-5-5"`, and the `--model` `help=` addition. `run_claude()` (`:234-257`), `FINDING_RE` (`:141-146`), the prompts and `main()`'s exit paths are unchanged, and `args.model` still reaches argv at `:240` (`"--model", model,`).

**Evidence:** `git diff main...HEAD -- scripts/lite-review.py`, `scripts/lite-review.py:234-257,260-341`

---

## Claim 22: "The sibling unit `fix/lite-review-unparsed-rows` (757c3a42) changed the same three files for the parser fix and the `--strict-mcp-config` flag"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the three files are in that merge. It does not establish that it changed only those (it also changed docs and `test/lite-review-grammar.bats`).
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat 757c3a42^1 757c3a42` lists "scripts/lite-review.py | 82", "test/lite-review-fix-drift-prompt.bats | 107" and "workflows/review-fix-loop.md | 8".

**Evidence:** `git diff --stat 757c3a42^1 757c3a42`

---

## Claim 23: "FP-211 (the script dropped unparsable rows ...; fixed at 757c3a42) ... Sonnet 5.5 also wrote rows the parser drops (2 of its 44 in the replay)"; "`hooks/live-verify-gate.sh`: its `enforcement` and `host_tools` patterns both start `^devcontainer-config/`. None of this branch's files match"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:53-55`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers FP-211's entry, the dropped-row count and the two gate patterns against the branch's file list. It does not establish how the gate behaves at commit time.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:353` reads "**FP-211** 2026-12-14 symptom:lite-review-dropped-numbered-finding-rows...". The replay doc (`:105`) reads "Sonnet 5.5 42 (parsed rows; the replies hold 13, 41 and 44)", and `:99` reads "Sonnet 5.5 2 (run 10)". `hooks/live-verify-gate.sh:116` is `enforcement='^devcontainer-config/(...'` and `:124` is `host_tools='^devcontainer-config/(...'`. None of the branch's nine changed paths is under `devcontainer-config/`.

**Evidence:** `docs/failure-patterns.md:353`, `docs/working/research-2026-12-15-fix-drift-replay.md:99,105`, `hooks/live-verify-gate.sh:116,124`

---

## Claim 24: "Nothing records which model answered a loop's call: `findings.json` keeps the id that was asked for, the envelope's `modelUsage` showed that same undated id in the replay, and the loop's call passes no `--out`, so it writes neither file."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script's write path and the two wired callers. It does not establish whether the CLI logs the served model anywhere else.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lite-review.py:301` is `"model": args.model,`. Both files are written only inside `if args.out:` (`:317-322`). The stdout lines (`:328-340`) print the mode and findings and no model. All ten Sonnet envelopes' `modelUsage` keys are `claude-sonnet-5-5` (`$S/stats.out`). The callers are `workflows/review-fix-loop.md:128` and `workflows/pr-prep.md:230`, and neither passes `--out`.

**Evidence:** `scripts/lite-review.py:299-340`, `$S/stats.out`, `workflows/review-fix-loop.md:128`, `workflows/pr-prep.md:230`

---

## Claim 25: "`install.sh` copies it there; its devcontainer target stages it for the image instead, and the container's `~/.claude/scripts` is a symlink to the copy in the image, so there the change also needs an image rebuild." (and "For the dev cycle": "(`install.sh`; for the devcontainer target, plus an image rebuild)")

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:57,118`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two install targets and the linker. It does not establish the bless step or container-restart timing.
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/install.sh:146` is `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`. The usage text (`:34-38`) lists "1. devcontainer config -> $CLAUDE_DEVC_CONFIG_DIR" and "2. host Claude Code files -> ... ~/.claude". Target 1 stages the payload via `assemble "$stage/claude-home"` (`:509`). `devcontainer-config/Dockerfile:508` is `COPY claude-home/ /opt/claude-workflows/`, and `link-claude-home.sh:50,57` links `scripts` with `ln -sfn "$SRC/$name" "$target"`. `README.md:124` says the `~/.claude` entries are "Written only by `install.sh` after a reviewed y".

**Evidence:** `devcontainer-config/install.sh:34-38,136-146,481-510`, `devcontainer-config/Dockerfile:499-508`, `devcontainer-config/link-claude-home.sh:15-24,35-63`, `README.md:12-22,124`

---

## Claim 26: "Rollback: `git revert -m 1` of this branch's merge commit restores the old default, tests and sentence together; then re-run `install.sh` (for the devcontainer target, then rebuild the image: the linker only re-points symlinks at the copy in the image)"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:68`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the install route and the linker's role. It does not establish revert conflicts against later commits.
**Legibility-target:** for-orchestrator-synthesis

The evidence is the same as for claim 25. The linker's own header (`link-claude-home.sh:21-23`) reads "Getting a change from the claude-workflows repo into a running session therefore requires a human on the host: edit the repo, run install.sh, read the diff, bless, rebuild."

**Evidence:** `devcontainer-config/link-claude-home.sh:15-24`

---

## Claim 27: "`rg -n 'claude-haiku-4-5' test scripts` prints nothing"; "`rg -n -i 'haiku' workflows skills guides scripts/lite-review.py` now matches only that sentence, the two header notes above, and the code-review skill's critic model selection section (its table and the 'Never run a critic on `haiku`' rule under it ...). `workflows/pr-prep.md` and `guides/cc-isolated-usage.md` name no model or cost"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:93-94`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both greps at HEAD. "Name no model" holds for model ids and per-call cost: both files use "model" only in other senses ("security model", "data model").
**Legibility-target:** for-orchestrator-synthesis

`$S/rg.out` shows hits at `scripts/lite-review.py:48,64`, `skills/code-review/SKILL.md:971,976,986` and `workflows/review-fix-loop.md:155-157`, and "exit 1" for the `claude-haiku-4-5` grep. SKILL.md:971 is the "Measured on haiku 4.5, ..." label line of the same section. Command: `rg ...`, cwd the checkout, 2026-12-15T06:11:18Z.

**Evidence:** `$S/rg.out`

---

## Claim 28: Verification: "after the test commit (ac72da8b) seven of the ten cases ... failed ...; after the script commit (e48e454c) all ten pass"; "132 of 132 pass at 8928aff7, and again at dad18359"; "`scripts/hermeticity-lint --root .`: 140 files, no unstubbed network spawns"; "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"; "the replay's ten Sonnet 5.5 calls went through this same script with `--model claude-sonnet-5-5` (all `is_error: false`, `subtype: success`), before `--strict-mcp-config` was added"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:98-102`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reruns at ac72da8b, e48e454c and HEAD (HEAD's code and test files are identical to dad18359's). It does not establish the 132 at 8928aff7 directly, which was not re-run there; `workflows/review-fix-loop.md` changed between 8928aff7 and dad18359.
**Legibility-target:** for-orchestrator-synthesis

The reruns give these results:
- ac72da8b: "ok 3 notok 7". The failures are cases 1, 2 and 5–9, for example "not ok 1 ... `[ "$status" -eq 0 ]' failed".
- e48e454c: "ok 10 notok 0".
- HEAD, nine suites: "ok 132 notok 0".
- `$S/lint.out` reads "hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.", exit 0.
- `$S/confine.out` has the quoted first line, "confine exit 3".

The `git log -S'strict-mcp-config' -- scripts/lite-review.py` first hit is ac28c9f9 (2026-12-14 19:29), and `git show 6f152a30:scripts/lite-review.py | grep -c strict-mcp` is 0. `runs/.../run.sh.txt:15` runs `"$REPO/scripts/lite-review.py" ... --model "$M"`. All ten Sonnet envelopes have "False, 'success'" (`$S/stats.out`).

**Evidence:** `$S/bats-ac72da8b.out`, `$S/bats-e48e454c.out`, `$S/nine.out`, `$S/lint.out`, `$S/confine.out`, `$S/stats.out`, `runs/fix-drift-replay-2026-12-15/run.sh.txt:15`

---

## Claim 29: Review section: "one fact-check run, then the security, performance and api-consistency critics. No red row. Three amber rows ..., fixed in dad18359. Fifteen green rows"; "One departure from the code-review skill's text: the shared context block ... was written once to a scratch file that every agent read first, where the skill has it pasted into each prompt."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:106-110`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts against the rubric and the skill's delivery rule. It does not establish the agents' actual inputs.
**Legibility-target:** for-orchestrator-synthesis

The rubric has "None in pass 1." under Must Fix, rows A1–A3 and rows C1–C15 (15 rows). `skills/code-review/SKILL.md:270-271` reads "Build the shared block **once** and include it **verbatim** in every agent prompt".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:25,33-57`, `skills/code-review/SKILL.md:266-275`

---

## Claim 30: Proposed addendum to row 92 ("the condition did not fire as written (it asks for a widened prompt reporting at least 5 of the 25); ... Haiku 4.5 reported 0 of the 25, Haiku 5.5 2 and Sonnet 5.5 7"); "Decision-log row 37 says 'Haiku default' ... The sibling unit already noted that row's flag list lacks `--strict-mcp-config`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:114-115`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row texts and the counts. It does not establish whether the owner accepts the addendum.
**Legibility-target:** for-orchestrator-synthesis

`docs/decisions/log.md:115` reads "Revisit if a replay of the ten ranges shows a widened prompt reporting at least 5 of the 25 diff-enough rows." The replay doc's `:86` gives "**0 / 25** | **2 / 25** ... | **7 / 25**". The sibling research doc's `:67` reads "**Decision log row 37** lists the call's flags and now lacks `--strict-mcp-config`".

**Evidence:** `docs/decisions/log.md:61,115`, `docs/working/research-2026-12-15-fix-drift-replay.md:86`, `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:67`

---

## Claim 31: "the host run the sibling unit filed (one `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift` on the subscription, envelope `subtype: success`)"; "the replay doc lists a second replicate (about $2.10) and the brief puts it out of scope"; "Roadmap. The line 'Agent: pin the fix-drift check to Sonnet 5.5'"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:117,119,120`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three references. It does not establish that the host run has happened (it has not, per the doc).
**Legibility-target:** for-orchestrator-synthesis

The three references check out:
- Sibling doc `:65`: "**Live check owed (not a gate):** one host run of `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift` ... (envelope `subtype: success`)".
- Replay doc `:162`: "A second replicate of the Sonnet 5.5 and Haiku 5.5 runs (about $2.10)".
- Brief `:33`: "A second replicate of the replay, or any other live model run." (out of scope).
- `docs/roadmap.md:57`: "**Agent: pin the fix-drift check to Sonnet 5.5**".

**Evidence:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:65`, `docs/working/research-2026-12-15-fix-drift-replay.md:162`, `docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md:33`, `docs/roadmap.md:57`

---

## Claim 32: "Nearly every prompt token of a call (all but about ten) is billed as a one-hour cache write (`cacheCreationEphemeral1hInputTokens`) and none is ever read back (`cacheReadInputTokens` 0 in all thirty envelopes) ... The reviewer's fit puts Sonnet 5.5's input at $4 per million tokens, twice its list input price, so about a third of a Sonnet call pays for a cache entry nobody reads."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:122`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the envelope fields, the fitted $4/Mtok and the one-third share. "Twice its list input price" is checked only indirectly: the same fit gives Haiku 4.5 $2.00/Mtok against its $1/Mtok list input price (a 2x one-hour write premium under `costBasis: list`). No Sonnet 5.5 price list was read, and the pass-1 reviewer called the 2x an inference.
**Legibility-target:** for-orchestrator-synthesis

The uncached `inputTokens` are 9 (Haiku 4.5) or 2 (others) in every envelope, against 15k–55k cache-creation tokens, all of them `cacheCreationEphemeral1hInputTokens`, with "'cacheReadInputTokens': 0" in all 30. `$S/fit.out` gives "claude-sonnet-5-5 fit $/Mtok cache-write 4.0001 output 10.0001 input share 0.674 - 0.787" and "claude-haiku-4-5-20251001 fit $/Mtok cache-write 2.0 output 5.0005".

**Evidence:** `runs/fix-drift-replay-2026-12-15/*/run*/raw-envelope.json` (`modelUsage`), `$S/fit.out`, `docs/reviews/performance-review-2026-12-15-lite-review-pin-sonnet-p1.md:53`

---

## Claim 33: "The largest measured call cost $0.30 for a 95 KB diff. The script accepts diffs up to 192 KB, and the reviewer's straight-line estimate for one that size is about 47 cents [an estimate, not measured]."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:123`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as claim 10. The 47 cents is the reviewer's token-on-bytes line, and a cost-on-bytes line gives about 53 cents, so the figure is method-dependent, as its label says.
**Legibility-target:** for-orchestrator-synthesis

Run 8 costs $0.2988, and its diff is 95046 bytes (`$S/fit.out` "diff bytes [... 95046 ...]"). The cap is `default=192` (`scripts/lite-review.py:270`), with `len(diff) > args.max_diff_kb * 1024` at `:280`.

**Evidence:** `$S/stats.out`, `$S/fit.out`, `scripts/lite-review.py:270-282`

---

## Claim 34: "The header's '~7.5k tokens' overhead figure is from 2026-08 on Haiku 4.5 and is labelled so. The reviewer's fit over the ten ranges suggests about 15k fixed tokens per Sonnet 5.5 call (low confidence: the figure includes the prompt template)."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:124`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the label and the regression intercept. It does not establish the true harness overhead, which needs an empty-range host run.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lite-review.py:63-65` reads "Measured overhead ~7.5k tokens vs ~33k default (2026-08, when the default model was Haiku 4.5; not re-measured since, and models count tokens differently)." `$S/fit.out` gives a Sonnet "intercept/slope (14847.52..., 0.4263...)".

**Evidence:** `scripts/lite-review.py:63-65`, `$S/fit.out`

---

## Claim 35: "Constraint H1 (`docs/constraints.md`: code that reviews a change runs from a copy the change cannot edit) lists one interim exception, the health check, and not this one."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:125`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers H1's text. It does not establish whether the exception list should change.
**Legibility-target:** for-author

`docs/constraints.md:3` reads "Known interim exception (Q-149 [2]): the health check runs the change's own `scripts/` and `test/`, and a self-merged `install.sh` reaches the host at the next release." That one labelled exception covers two cases. "One interim exception, the health check" omits the `install.sh` clause. The conclusion that the drift check is not listed holds. A precise version would be "lists one interim exception (the health check, and install.sh reaching the host), and not this one". The workflow quote in the same bullet, "in claude-workflows itself the script is `scripts/lite-review.py`", matches `workflows/review-fix-loop.md:129-130`.

**Evidence:** `docs/constraints.md:3`, `workflows/review-fix-loop.md:129-130`

---

## Claim 36: "A row in `docs/reviews/override-log.md` (2026-11-20, `fix/six-still-true-rows`) kept the dated Haiku id because 'the dated pin keeps the loop's fix-drift results reproducible'; this branch leaves that behind, because the replay and the model table give no dated id for Sonnet 5.5."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the quoted row and the replay's ids. The model-table half is unverifiable on disk (see claim 18b).
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/override-log.md:932` reads "| 2026-11-20 | `fix/six-still-true-rows` | ... | Won't-Fix | ... the dated pin keeps the loop's fix-drift results reproducible, ...". All ten Sonnet `modelUsage` keys and `canonicalModel` are the undated `claude-sonnet-5-5`.

**Evidence:** `docs/reviews/override-log.md:932`, `$S/stats.out`

---

## Claim 37: "`--help` prints a default for `--model` only: `--mode`, `--max-diff-kb` and `--timeout` still print none."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--help` output at HEAD. It does not establish behaviour beyond the help text.
**Legibility-target:** for-orchestrator-synthesis

`$S/help.out` has "--model MODEL         model id for the call (default: claude-sonnet-5-5)", "--mode {full,fix-drift}" with no default, "abort if the diff exceeds this (a diff this large ... not a lite pass)" and "--timeout TIMEOUT     seconds per call". Command: `python3 scripts/lite-review.py --help`, cwd the checkout, exit 0, 2026-12-15T06:05:46Z.

**Evidence:** `$S/help.out`, `scripts/lite-review.py:263-273`

---

## Claim 38: "`scripts/lite-review.py` runs `git diff <value>`, so a value starting with `-` would be read by git as an option. The value comes from the loop or the operator."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers values given as `--range=<value>`. `--range -x` is rejected by argparse before git runs (see claim 11). It does not establish what any particular git option would do.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lite-review.py:276` is `diff = sh(["git", "diff", args.rev_range], cwd=args.repo)`, with no `--end-of-options` or `--`. The argparse probe in claim 11 shows `--range=--output=x` parsed to `--output=x`.

**Evidence:** `scripts/lite-review.py:149-151,276`

---

## Claim 39: "`full` is the default for a manual run only: nothing in the loop runs it, so a claim that ... a pass on another model is 'just a flag' on it, describes a mode no step calls."

**Location:** `scripts/lite-review.py:18-22`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wired callers in the directories the closeout test scans. Calls through variables or outside those directories are not covered (the test says so).
**Legibility-target:** for-orchestrator-synthesis

`:266` is `ap.add_argument("--mode", choices=["full", "fix-drift"], default="full")`. Both wired calls pass `--mode fix-drift` (`workflows/review-fix-loop.md:128`, `workflows/pr-prep.md:230`). Test 10, "closeout A10: every lite-review.py call the loop runs passes --mode fix-drift", passed ("ok 10" in `$S/bats.out`).

**Evidence:** `scripts/lite-review.py:266`, `$S/bats.out`, `test/lite-review-fix-drift-prompt.bats:177-194`

---

## Claim 40: "Model: DEFAULT_MODEL (--help shows it) is the default for both modes. Until 2026-12-15 it was Haiku 4.5 (a dated snapshot id); it moved to Sonnet 5.5 on the recall the fix-drift replay measured (...; the figures are in workflows/review-fix-loop.md, 'Fix-commit drift check'). The replay ran fix-drift only: `full` takes the same default with no measurement behind it."

**Location:** `scripts/lite-review.py:47-53`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the constant, `--help`, the old id's form and the replay's mode. "Until 2026-12-15" is the loop's date label: main still holds the Haiku id until this branch merges, and the branch commits are dated 2026-12-14 -0800 (2026-12-15 UTC).
**Legibility-target:** for-orchestrator-synthesis

`$S/help.out` shows "(default: claude-sonnet-5-5)". On main, the constant is `DEFAULT_MODEL = "claude-haiku-4-5-20251001"`, which is dated. `run.sh.txt:15` passes `--mode fix-drift`. The workflow section "## Fix-commit drift check (lite)" holds the figures (`workflows/review-fix-loop.md:125,153-158`).

**Evidence:** `$S/help.out`, `scripts/lite-review.py:100,267`, `runs/fix-drift-replay-2026-12-15/run.sh.txt:15`, `workflows/review-fix-loop.md:125-158`

---

## Claim 41: "Measured overhead ~7.5k tokens vs ~33k default (2026-08, when the default model was Haiku 4.5; not re-measured since, and models count tokens differently)."

**Location:** `scripts/lite-review.py:63-65`
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the date and model attribution and that the models count tokens differently. It does not establish the 7.5k figure itself, which comes from a 2026-08 measurement not in this diff.
**Legibility-target:** for-orchestrator-synthesis

The figure first appears at ad33ce201 (2026-08-20), with `DEFAULT_MODEL = "claude-haiku-4-5-20251001"` (`git show ad33ce201:scripts/lite-review.py:21,36`). `git log -S'7.5k'` shows only that commit, so the figure was not re-measured. Range 1 reads 37,277 prompt tokens on Haiku 4.5 against 48,976 on Sonnet 5.5 for the same script, range and mode (`$S/stats.out`).

**Evidence:** `git show ad33ce201:scripts/lite-review.py`, `$S/stats.out`

---

## Claim 42: `DEFAULT_MODEL = "claude-sonnet-5-5"` with `help="model id for the call (default: %(default)s)"` — the default for both modes, printed by `--help`

**Location:** `scripts/lite-review.py:100,267-268`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers argparse's default and the help text. It does not establish what the live CLI resolves the id to.
**Legibility-target:** for-orchestrator-synthesis

`:267-268` is `ap.add_argument("--model", default=DEFAULT_MODEL,` / `help="model id for the call (default: %(default)s)")`. `args.model` reaches `run_claude(prompt, args.model, args.timeout)` (`:287`) for either template (`:284`). The `--help` output is as in claim 37.

**Evidence:** `scripts/lite-review.py:100,267-268,284-287`, `$S/help.out`

---

## Claim 43: The stub is as strict as before; only the id literals changed

**Location:** `test/lite-review-fix-drift-prompt.bats:24,78,86,89`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff of the test file and a run at HEAD. It does not establish strictness for the system-prompt content, which is checked only as non-empty before and after.
**Legibility-target:** for-orchestrator-synthesis

`git diff main...HEAD -- test/lite-review-fix-drift-prompt.bats` has four `-`/`+` pairs. Each pair replaces `claude-haiku-4-5-20251001` with `claude-sonnet-5-5` and changes nothing else (`expect=(-p --model claude-sonnet-5-5 --output-format json)` and the three `run claude -p --model claude-sonnet-5-5 ...` lines). The argc check and the per-position checks (`:23-32`) are unchanged. `scripts/run-tests.sh test/lite-review-fix-drift-prompt.bats` gives "1..10" and ok 1–10, exit 0, at 2026-12-15T06:05:46Z, cwd the checkout.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:20-37`, `$S/bats.out`

---

## Claim 44: "Mechanics: the script is a headless `claude -p` call on the subscription (custom system prompt, no tools, no MCP servers (`--strict-mcp-config`), no CLAUDE.md discovery)."

**Location:** `workflows/review-fix-loop.md:151-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the argv and cwd `run_claude` builds. It does not establish the live CLI's honouring of each flag.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lite-review.py:239-250` contains `"claude", "-p",`, `"--system-prompt", SYSTEM_PROMPT,`, `"--tools", "",`, `"--strict-mcp-config",` and `cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery`.

**Evidence:** `scripts/lite-review.py:234-257`

---

## Claim 45: "Its default model is Sonnet 5.5, because a replay of the check on ten past fix ranges, one run per model, had it report 7 of the 25 faults that a later full pass found and the fix diff alone was enough to show (3 of the 7 only in part), against 0 for Haiku 4.5 (the default until 2026-12-15) and 2 for Haiku 5.5."

**Location:** `workflows/review-fix-loop.md:153-156`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the replay doc's scored counts and design. It does not establish the hand scoring itself. The counts are of parsed rows: the replay doc gives Sonnet 8 when a parser-dropped row is counted, and Haiku 5.5's 2 includes 1 partial.
**Legibility-target:** for-orchestrator-synthesis

The replay doc's `:86` is "| **Found** | | | **0 / 25** | **2 / 25** (1 + 1 partial) | **7 / 25** (4 + 3 partial) |". Its `:23` reads "This is one replicate per model per range". `:27` reads that the key's 25 rows are those where "the diff alone was enough to report them" from later passes' rubrics. `run.sh.txt:10` lists ten ranges. The Haiku 4.5 date label is as in claim 40.

**Evidence:** `docs/working/research-2026-12-15-fix-drift-replay.md:14-27,86`, `runs/fix-drift-replay-2026-12-15/run.sh.txt:10`

---

## Claim 46: "A Sonnet 5.5 call in that replay read 21k–55k input tokens and cost about 20 cents on average at list price, 1.4 times Haiku 4.5"

**Location:** `workflows/review-fix-loop.md:156-158`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten Sonnet and ten Haiku 4.5 envelopes, recomputed. It does not establish cost on diffs larger than the replay's (max 95 KB; see claim 33) or under a subscription.
**Legibility-target:** for-orchestrator-synthesis

`$S/fit.out` gives "claude-sonnet-5-5 ... mean cost 0.1951214 prompt tokens 21043 - 54655" and "ratio sonnet/haiku4.5 mean cost 1.4425334348639318". The envelopes have `"costBasis": "list"` (run 1 `modelUsage`).

**Evidence:** `$S/fit.out`, `$S/stats.out`, `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/raw-envelope.json`

---

## Claim 47a: Commit ac72da8b: "The strict claude stub and its three direct cases now expect --model claude-sonnet-5-5."

**Location:** commit ac72da8b message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count wording. It does not establish anything about behaviour.
**Legibility-target:** for-author

There are three direct stub calls, in two test cases (`test/lite-review-fix-drift-prompt.bats:75-92`; claim 16). This was already recorded as rubric C2 (Won't-Fix; corrected in the dad18359 message), so nothing new is owed.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:75-92`

---

## Claim 47b: Commit ac72da8b: "Seven end-to-end cases fail until the script's default moves (next commit): the script still sends the old id and the stub exits 64."

**Location:** commit ac72da8b message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suite at ac72da8b. It does not establish the stub's exit code per case beyond the failed status assertions.
**Legibility-target:** for-orchestrator-synthesis

`$S/bats-ac72da8b.out` gives "ok 3 notok 7". The seven are cases 1, 2, 5, 6, 7, 8 and 9, the end-to-end ones, each failing at `[ "$status" -eq 0 ]`. At ac72da8b, the script's `DEFAULT_MODEL` was still the Haiku id, and the stub's position-2 check (`exit 64`) refuses it.

**Evidence:** `$S/bats-ac72da8b.out`, `test/lite-review-fix-drift-prompt.bats:24-27`

---

## Claim 48: Commit e48e454c: "DEFAULT_MODEL moves from claude-haiku-4-5-20251001 to claude-sonnet-5-5 ... --help now shows the default ... Tests: the ten cases of test/lite-review-fix-drift-prompt.bats pass again (seven were red after the previous commit)."

**Location:** commit e48e454c message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the constant, `--help` and the suite at e48e454c. It does not establish anything about live calls ("No live claude call was made" is stated).
**Legibility-target:** for-orchestrator-synthesis

`$S/bats-e48e454c.out` gives "ok 10 notok 0". The `--help` line is as in claim 37.

**Evidence:** `$S/bats-e48e454c.out`, `$S/help.out`

---

## Claim 49: Commit 8928aff7: "the old token estimate was low for real fix batches on either model (the replay's Haiku 4.5 calls read 15.7k-41.9k input tokens)"

**Location:** commit 8928aff7 message
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the replay's ranges against "~10–15k". It does not establish typical fix-batch sizes outside the ten ranges.
**Legibility-target:** for-orchestrator-synthesis

`$S/fit.out` gives "claude-haiku-4-5-20251001 ... prompt tokens 15691 - 41947". The minimum is already above the old upper bound of 15k.

**Evidence:** `$S/fit.out`

---

## Claim 50: Commit 203369eb: "verification (132 of 132 on the affected suites, hermeticity lint clean, confine-tests probe exit 3)"

**Location:** commit 203369eb message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a rerun at HEAD, whose code and test files are unchanged since 8928aff7 apart from `workflows/review-fix-loop.md` wording. It does not establish a run at 203369eb itself.
**Legibility-target:** for-orchestrator-synthesis

`$S/nine.out` gives "ok 132 notok 0", `$S/lint.out` gives "140 test file(s) checked, no unstubbed network spawns." and `$S/confine.out` gives "confine exit 3".

**Evidence:** `$S/nine.out`, `$S/lint.out`, `$S/confine.out`

---

## Claim 51: Commit dad18359: "the Haiku 4.5 calls read 15.7k to 41.9k ... says the 20 cents is an average (the calls cost 12 to 30 cents) ... Tests: the nine affected suites, 132 of 132 ... wording only; no code line changes."

**Location:** commit dad18359 message
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ranges, the Sonnet per-call cost range, the suite count and the touched files. "The calls" in "12 to 30 cents" means the Sonnet 5.5 calls; the Haiku 4.5 calls cost 8.9–18 cents.
**Legibility-target:** for-orchestrator-synthesis

`$S/stats.out` gives a Sonnet "min 0.122778 max 0.29877600000000004". `git diff --stat 203369eb dad18359` touches only `docs/working/research-...pin-sonnet.md` and `workflows/review-fix-loop.md`. `$S/nine.out` gives 132 of 132. The other bullets are checked in claims 3–6.

**Evidence:** `$S/stats.out`, `$S/nine.out`, `git diff --stat 203369eb dad18359`

---

## Claim 52: Commit ad59d900: "one fact-check run (41 claims) ... Three amber rows, all wording, all fixed in dad18359; fifteen green rows ... Size: 37 code lines against main ... The research doc gains one more dev-cycle note (--range and --end-of-options, older than this branch)."

**Location:** commit ad59d900 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the size by pr-prep's own command. It does not establish the pass-1 claim verdicts.
**Legibility-target:** for-orchestrator-synthesis

The pass-1 report reads "**Total claims checked:** 41". The rubric has A1–A3 and C1–C15. The size command, with the pathspecs from `workflows/pr-prep.md`, printed "37" (`$S/rg.out`; numstat 14+4, 4+4, 8+3). `git show ad59d900 -- docs/working` adds "+- **`--range` reaches `git diff` with no `--end-of-options`**".

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md:9`, `$S/rg.out`, `workflows/pr-prep.md:86-92`

---

## Claim 53: Commit 30cb8387: "A Review section: what pass 1 ran and found, that the fix-commit drift check was not run (a live claude call, which the brief forbids), and that the shared review context went to the agents as one file. ... research doc only."

**Location:** commit 30cb8387 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's file list and the section's content. It does not establish the brief's wording beyond its out-of-scope line.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 30cb8387` lists only `docs/working/research-2026-12-15-lite-review-pin-sonnet.md | 12`. The doc's `## Review` (`:104-110`) has the three bullets described. The brief's `:33` puts "any other live model run" out of scope.

**Evidence:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:104-110`, `docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md:33`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 7** (`docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:49`), doc only: C7 says H1's exception list "names the health check only". H1's one exception (Q-149 [2]) also names `install.sh` reaching the host. The conclusion (it does not name the drift check) holds.
- **Claim 12** (`docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:65`), doc only: the "Prior finding" cell says the alias came from "the sibling script". The override-log row (`override-log.md:932`) and the original finding say decision-log row 48 / the docs suggested the alias. Replace with "where the docs (decision-log row 48) suggest an alias".
- **Claim 35** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:125`), doc only: this is the same H1 wording as claim 7. "One interim exception, the health check" omits that exception's `install.sh` clause.
- **Claim 47a** (commit ac72da8b), message only: "three direct cases" should be three direct calls in two cases. It is already recorded as rubric C2 (Won't-Fix, corrected in dad18359), so nothing new is owed.

### Unverifiable
- **Claim 18b** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:23`): checking it needs the bundled `claude-api` skill's model table, which is not on disk. The same residue is recorded as rubric C5. The id itself is verified from the run files (claim 18a).

## Goal-Alignment Note
- Success criterion (restated verbatim): A complete fact-check report in the code-fact-check skill's report format, returned as your final message, with a verdict on every checkable claim the diff adds or changes in code comments, script header text, workflow text, the research doc, the review rubric and the branch's commit messages.
- Answered: yes
- Out of scope: the four pass-1 report files (frozen context, used only as evidence). Also out of scope: `workflows/review-fix-loop.md:170-171`, "by both install routes (README and the devcontainer linker)". That line is unchanged by this diff, but it carries the wording pass 1 corrected in the research doc (rubric A2/C3), so it may deserve a look later. Plan-step size estimates ("About 4 lines") and design rationale were not verdicted, since they are not checkable claims.
- Escalate: nothing (no Incorrect verdict; the three Mostly-accurate doc rows are wording, for-author)
- Decisions I made: I treated "Until 2026-12-15" and "the default until 2026-12-15" as the loop's date label (commits are 2026-12-14 -0800, which is 2026-12-15 UTC; the branch is not yet merged), not as an error. I verdicted "twice its list input price" Verified at Medium, by calibrating against Haiku 4.5's fitted $2/Mtok, with no Sonnet 5.5 price list read. I verified "132 of 132 at 8928aff7 / dad18359" by a rerun at HEAD (identical code and test files) and archive copies of ac72da8b and e48e454c, not by checking out each commit.
