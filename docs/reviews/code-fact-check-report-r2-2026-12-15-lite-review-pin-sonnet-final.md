Commit: 30cb8387

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-lite-review-pin-sonnet (claude-workflows, branch `feat/lite-review-pin-sonnet`)
**Scope:** `git diff main...HEAD` at 30cb8387 (merge base 5913dbe1), excluding the four `docs/reviews/*-2026-12-15-lite-review-pin-sonnet-p1.md` pass-1 reports (context only); plus the commit messages of all eight branch commits. Final confirming pass, run r2.
**Checked:** 2026-12-15
**Total claims checked:** 36
**Summary:** 31 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Provenance for executed claims. Every file below is in the scratch directory `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-lite-review-pin-sonnet/fc-final-r2/` (called `$FC` here):
- E1 `$FC/run-figures.txt`: `python3 -I compute.py <runs dir>` and `python3 -I fit.py <runs dir>`, cwd `$FC`, exit 0 for both, 2026-12-15T06:09:05Z (also the first line of the file). They read all 30 `findings.json` and `raw-envelope.json` files under `runs/fix-drift-replay-2026-12-15/`.
- E2 `$FC/diffsizes.txt`: `git diff <range> | python3 -c 'print(len(stdin.read()))'` for the ten ranges, cwd the worktree, exit 0, about 2026-12-15T06:05Z.
- E3 `$FC/help.txt`: `python3 scripts/lite-review.py --help`, cwd the worktree, exit 0, 2026-12-15T06:06:18Z. No model call.
- E4 `$FC/tests-head.txt` (timestamp and exit code in `$FC/tests-head.ts`): `scripts/run-tests.sh` on the nine suites the research doc names, cwd the worktree at 30cb8387, exit 0, 2026-12-15T06:06:26Z. 132 `ok`, 0 `not ok`.
- E5 `$FC/tests-ac72.txt` (`$FC/tests-ac72.ts`): `scripts/run-tests.sh test/lite-review-fix-drift-prompt.bats`, cwd a `git archive ac72da8b` copy extracted under `$FC/at-ac72` (removed afterwards), exit 1, 2026-12-15T06:07:22Z. 7 `not ok` (cases 1, 2, 5, 6, 7, 8, 9).
- E6 `$FC/hlint.txt`: `scripts/hermeticity-lint --root .`, cwd the worktree, exit 0. `$FC/confine-probe.txt`: `scripts/confine-tests.sh --probe`, cwd the worktree, exit 3. Both about 2026-12-15T06:08Z.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read. No claim matches a logged pattern.

---

## Claim 1: "Pass 1 of the loop. Its three amber rows are fixed in dad18359." + Status cells "Fixed (dad18359)" on A1, A2, A3, C1, C3, C4, C6

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:8`, `:33-35`, `:43`, `:45-46`, `:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether dad18359's diff makes each change its row's Status or Author note names. Does not establish that the new wording is itself correct; claims 13-26 and 34 check that.
**Legibility-target:** for-orchestrator-synthesis

`git diff 203369eb dad18359` shows each fix:
- A1 and C6: `workflows/review-fix-loop.md` changes from "A call in that replay read 21k–55k input tokens and cost about 20 cents at list price" to "A Sonnet 5.5 call in that replay read 21k–55k input tokens and cost about 20 cents on average at list price". It also adds "(3 of the 7 only in part)".
- A2: the Rollback line changes from "re-run the install (`install.sh` or the devcontainer linker)" to "re-run `install.sh` (for the devcontainer target, then rebuild the image: the linker only re-points symlinks at the copy in the image)".
- A3: "the replay's thirty calls went through this same script with `--model claude-sonnet-5-5`" changes to "the replay's ten Sonnet 5.5 calls".
- C1: "three more cases call the stub directly" changes to "three more calls, in two test cases, run the stub directly".
- C3: "copied by both install routes" is removed. The new sentence is "`install.sh` copies it there; its devcontainer target stages it for the image instead...".
- C4: "the code-review skill's critic-tier table" changes to "the code-review skill's critic model selection section (its table and the "Never run a critic on `haiku`" rule under it ...)".

**Evidence:** `git diff 203369eb dad18359 -- docs/working/research-2026-12-15-lite-review-pin-sonnet.md workflows/review-fix-loop.md`

---

## Claim 2: A1: "the Haiku 4.5 calls read 15,691 to 41,947", and the 21k–55k range is "the range of the ten Sonnet 5.5 calls"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers input tokens counted as `input_tokens + cache_creation_input_tokens + cache_read_input_tokens` from each envelope's `usage`. Does not establish that any other way of counting gives the same range.
**Legibility-target:** for-orchestrator-synthesis

E1 output: `claude-haiku-4-5-20251001 in min/max 15691 41947` and `claude-sonnet-5-5 in min/max 21043 54655`. The second rounds to 21k–55k.

**Evidence:** `$FC/run-figures.txt`; `runs/fix-drift-replay-2026-12-15/*/run*/raw-envelope.json`

---

## Claim 3: C5 Status: the bundled `claude-api` skill's table is "cached 2026-11-03, row "Claude Sonnet 5.5, `claude-sonnet-5-5`""; the research doc says the table "says its ids are complete without a date suffix"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:47`; `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bundled skill that ships with CLI 2.1.347, which this session loaded. Does not establish that Anthropic will never publish a dated Sonnet 5.5 id.
**Legibility-target:** for-orchestrator-synthesis

The `claude-api` skill, loaded in this run from `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/claude-api/SKILL.md`, has the heading "Current Models (cached: 2026-11-03)". It has the row `| Claude Sonnet 5.5 | `claude-sonnet-5-5` | 1M | $2.00 | $10.00 |` and the rule "Use only the exact model ID strings from the table - they are complete as-is; never append date suffixes". The pass-1 fact-check could not find this table on disk. It is on disk under the bundled-skills directory, so the pass-1 Unverifiable (C5) now resolves to Verified.

**Evidence:** `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/claude-api/SKILL.md` (section "Current Models")

---

## Claim 4: C7: "constraint H1's exception list names the health check only"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:49` (the same claim is at `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:125`: H1 "lists one interim exception, the health check, and not this one")
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of H1 in `docs/constraints.md`. The conclusion that H1 does not name the fix-drift check holds. Does not establish how the owner counts H1's exceptions.
**Legibility-target:** for-author

`docs/constraints.md:3`: "Known interim exception (Q-149 [2]): the health check runs the change's own `scripts/` and `test/`, and a self-merged `install.sh` reaches the host at the next release." The exception names a second case besides the health check: a self-merged `install.sh` reaches the host. The point the rubric relies on is right: H1 does not name the fix-drift check. "The health check only" and "one interim exception" leave out the `install.sh` clause. More precise wording: "H1's interim exception covers the health check and a self-merged `install.sh`, not this check."

**Evidence:** `docs/constraints.md:3`

---

## Claim 5: C8: "nothing records which model answered: `findings.json` keeps the requested id and the loop's call passes no `--out`" (also research doc Gotchas, `:56`)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:50`; `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two wired callers and `main()`'s record. Does not establish whether the envelope's `modelUsage.canonicalModel` would show a change in what an undated id serves. Nothing in the loop writes that field to disk.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/lite-review.py:301` writes `"model": args.model,` (the requested id).
- Files are written only under `if args.out:` (`:317-322`).
- `workflows/review-fix-loop.md:128` gives the call as `` `~/.claude/scripts/lite-review.py --repo . --range <last-review-commit>..HEAD --mode fix-drift` ``. `workflows/pr-prep.md:230` gives the same call. Neither passes `--out`.
- The stdout lines (`:328-340`) do not print the model.
- E1: in all 30 envelopes `modelUsage` holds exactly one key, the requested id. The Sonnet envelope has `'canonicalModel': 'claude-sonnet-5-5'`. This matches the research doc's "showed that same undated id in the replay".

**Evidence:** `scripts/lite-review.py:298-322`, `workflows/review-fix-loop.md:128`, `workflows/pr-prep.md:230`, `$FC/run-figures.txt`

---

## Claim 6: C9 and research doc: nearly every prompt token "(all but about ten)" is billed as a one-hour cache write (`cacheCreationEphemeral1hInputTokens`); `cacheReadInputTokens` "0 in all thirty envelopes"; Sonnet input is "67 to 79%" of a call's cost; "about a third" pays for an unread cache entry

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:51`; `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:122`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 30 committed replay envelopes. "About a third" assumes the 1h write costs twice the base input price (claim 7). Does not establish whether the headless CLI can skip the cache write.
**Legibility-target:** for-orchestrator-synthesis

E1 output:
- `cacheRead all: [0, 0, ... 0] 30`.
- In `modelUsage`, `inputTokens` (the part not cached) is 9 on every Haiku 4.5 call and 2 on every Haiku 5.5 and Sonnet 5.5 call. The rest is `cacheCreationEphemeral1hInputTokens` (for example `(48974, 0, 2, 48974)` on Sonnet run 1). "All but about ten" is therefore an upper bound: 9 for Haiku 4.5, 2 for Sonnet 5.5.
- Fit for Sonnet 5.5: `input share min 0.67 max 0.79`.
- Half of a 2x-priced input share is 33–40% of a call, which matches "about a third".

**Evidence:** `$FC/run-figures.txt`

---

## Claim 7: "The reviewer's fit puts Sonnet 5.5's input at $4 per million tokens, twice its list input price"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:122`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fitted rate and the list price in the bundled table (cached 2026-11-03). Does not establish the CLI's internal pricing rule beyond what the envelopes show.
**Legibility-target:** for-orchestrator-synthesis

- E1 least-squares fit on the ten Sonnet envelopes: `cc1h $/M 4.000 out $/M 10.000`. For Haiku 4.5 the same fit gives `2.000` and `5.000`.
- The bundled `claude-api` table lists Sonnet 5.5 at "$2.00" input and "$10.00" output, so $4 is twice the list input price. It lists Haiku 4.5 at "$1.00 | $5.00", so the same 2x pattern holds there too.
- The pass-1 performance report called the 2x rule its own inference, "not checked against a price list". The list price now confirms it.

**Evidence:** `$FC/run-figures.txt`; bundled `claude-api/SKILL.md` "Current Models"

---

## Claim 8: C10 and research doc: "The largest measured call cost $0.30 for a 95 KB diff. The script accepts diffs up to 192 KB, and the reviewer's straight-line estimate for one that size is about 47 cents [an estimate, not measured]"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:52`; `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:123`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the measured maximum, the diff's size, the cap and what the performance reviewer reported. Does not establish 47 cents as the only reasonable extrapolation: a straight line fitted directly to cost against diff bytes gives about 53 cents at the cap.
**Legibility-target:** for-orchestrator-synthesis

- E1/E2: the costliest Sonnet call is run 8 (`43492dba..2857de7b`) at $0.2988, and its diff is 94,583 bytes. That is 95 KB in decimal units. In the script's own unit (`len(diff) > args.max_diff_kb * 1024`, `scripts/lite-review.py:280`) it is 92 KB.
- The cap: `ap.add_argument("--max-diff-kb", type=int, default=192,` (`scripts/lite-review.py:270`).
- The 47 cents is the reviewer's figure. The pass-1 performance report says "about 99k prompt tokens: about $0.39 of input ... plus up to about $0.08 of output, about $0.47 per call".
- My own direct cost-on-bytes fit (E2 sizes and the Table costs, cwd `$FC`) gives $0.53 at 196,608 bytes. The 47 cents depends on the method used and is labelled an estimate, so I treat it as verified only as an attribution.

**Evidence:** `$FC/diffsizes.txt`, `$FC/run-figures.txt`, `scripts/lite-review.py:270-282`, `docs/reviews/performance-review-2026-12-15-lite-review-pin-sonnet-p1.md:77`

---

## Claim 9: C11 and research doc: "The reviewer's fit over the ten ranges suggests about 15k fixed tokens per Sonnet 5.5 call (low confidence: the figure includes the prompt template)"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:53`; `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:124`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the regression intercept of prompt tokens on diff bytes. Does not measure the overhead directly; no empty-diff call exists.
**Legibility-target:** for-orchestrator-synthesis

Regressing Sonnet input tokens on the E2 diff sizes gives `tok intercept 14821.9` (cwd `$FC`, exit 0). This matches "about 15k" and the reviewer's "about 14.8k fixed". The intercept contains `PROMPT_FIX_DRIFT` and the system prompt as well as the CLI's own overhead, as the caveat says.

**Evidence:** `$FC/diffsizes.txt`; `docs/reviews/performance-review-2026-12-15-lite-review-pin-sonnet-p1.md:77`

---

## Claim 10: Rubric line references: C7 `workflows/review-fix-loop.md:129-130`; C12 "script header, lines 51-53"; C13 `scripts/lite-review.py:266-273`; C14 `docs/decisions/log.md:61` "still says "Haiku default""; C15 `scripts/lite-review.py:276` "passes `--range`'s value to `git diff` with no `--end-of-options`"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:49`, `:54-57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each cited line holds the cited text at 30cb8387. Does not establish that these line numbers will stay right as the files change.
**Legibility-target:** for-orchestrator-synthesis

- `workflows/review-fix-loop.md:129-130`: "in claude-workflows itself the script is `scripts/lite-review.py`".
- `scripts/lite-review.py:51-53`: "The replay ran fix-drift only: `full` takes the same default with no measurement behind it."
- `scripts/lite-review.py:266-273`: the `--mode` through `--timeout` `add_argument` calls.
- `docs/decisions/log.md:61` (row 37): "(Haiku default, custom `--system-prompt`, ...".
- `scripts/lite-review.py:276`: `diff = sh(["git", "diff", args.rev_range], cwd=args.repo)`.

**Evidence:** files and lines above

---

## Claim 11: Considered Overrides row: prior finding "`scripts/lite-review.py:68` `DEFAULT_MODEL` pins a dated Haiku id where the sibling script uses an alias; `--model` passed unvalidated", Original → Override "🟡 Must-Address (Minor) → Won't-Fix", quoted reason

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:65`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the override-log row at `docs/reviews/override-log.md:932`. Does not judge whether departing from that row was right; that is the owner's call.
**Legibility-target:** for-author

The log row reads:

> `scripts/lite-review.py:68` (`DEFAULT_MODEL`) pins the dated `claude-haiku-4-5-20251001` while decision log row 48 suggests the bare alias `claude-sonnet-5`, and `--model` is passed to `claude` unvalidated ... | 🟡 Must-Address (Minor) | Won't-Fix | A convention split, not a break: the alias resolves (executed in that review), the dated pin keeps the loop's fix-drift results reproducible, `--model` reaches argv as its own element, and a bad id fails loud through the envelope check (`is_error`).

What matches: the tier change, the date, the branch, and the quoted reason (shortened with "..." where it is cut).

What does not match: the rubric says "where the sibling script uses an alias". The log says decision-log row 48 *suggests* the alias. Row 48 (`docs/decisions/log.md:71`) reads "a Sonnet 5 pass is `--model claude-sonnet-5`". The sibling `scripts/cross-model-review.py:402` has an OpenRouter judge id, `default="anthropic/claude-sonnet-5"`, and no `claude` CLI alias. Precise wording: "where decision-log row 48 suggests the bare alias `claude-sonnet-5`".

**Evidence:** `docs/reviews/override-log.md:932`, `docs/decisions/log.md:71`, `scripts/cross-model-review.py:402`

---

## Claim 12: Confirmed Good rows: the id at `runs/.../claude-sonnet-5-5/run1/findings.json:3`; `rg -n 'claude-haiku-4-5' test scripts` → 0 matches; `--help` prints `(default: claude-sonnet-5-5)` from `scripts/lite-review.py:268`; "7 of 10 cases fail at ac72da8b, 10 of 10 pass at e48e454c"; "132 of 132 on the nine suites"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:73-76`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's evidence, re-run at 30cb8387 (and at ac72da8b for the red half). Does not re-run the suite at e48e454c itself. The code and the test file are identical between e48e454c and HEAD (later commits touch only `.md` files; see claim 25).
**Legibility-target:** for-orchestrator-synthesis

- `findings.json:3` is `"model": "claude-sonnet-5-5",` (E1: `findings model {'claude-sonnet-5-5'}`).
- `rg -n 'claude-haiku-4-5' test scripts` printed nothing (exit 1).
- E3 prints `--model MODEL         model id for the call (default: claude-sonnet-5-5)`, from `help="model id for the call (default: %(default)s)")` at `scripts/lite-review.py:268`.
- E5: 7 `not ok`. E4: 132 `ok`, 0 `not ok`.

**Evidence:** `$FC/help.txt`, `$FC/tests-head.txt`, `$FC/tests-ac72.txt`, `$FC/run-figures.txt`

---

## Claim 13: "The header (which is also the `--help` text) named no default model and no cost. Its backend note ... dates from the script's first commit (ad33ce201, 2026-08-20, decision-log row 37), when the default was Haiku 4.5."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the first commit's hash, its date and row 37. Does not establish that the 7.5k figure was measured on that same day.
**Legibility-target:** for-orchestrator-synthesis

- `git log --diff-filter=A -- scripts/lite-review.py` gives `ad33ce201 2026-08-20 feat(review): subscription-backed lite review path`.
- Row 37 (`docs/decisions/log.md:61`) is dated `2026-08-20` and says "Haiku default".
- `main()` passes `description=__doc__` (`scripts/lite-review.py:261`), so the header is the `--help` text.

**Evidence:** `docs/decisions/log.md:61`, `scripts/lite-review.py:261`

---

## Claim 14: "a PATH-stub `claude` that accepts exactly eleven arguments and compares the first five with `-p --model <id> --output-format json`; three more calls, in two test cases, run the stub directly with the id. Four literals in all. The end-to-end cases run the script with no `--model` ... that is the pin."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:13`; also `:93` (Changes)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `test/lite-review-fix-drift-prompt.bats` at HEAD and at ac72da8b. Does not establish that every end-to-end case leaves out `--model`. I checked the seven that failed in E5.
**Legibility-target:** for-orchestrator-synthesis

- `test/lite-review-fix-drift-prompt.bats:23`: `[ "${#args[@]}" -eq 11 ] || ...`.
- `:24-27`: `expect=(-p --model claude-sonnet-5-5 --output-format json)` and `for i in 0 1 2 3 4`.
- The direct calls are at `:78` (in the `--bare` case) and at `:86` and `:89` (both in the `--strict-mcp-config` case). That is three calls in two cases.
- `git diff --word-diff=porcelain` shows exactly four `-claude-haiku-4-5-20251001` / `+claude-sonnet-5-5` pairs.
- E5: the seven script-driven cases go red when the script's id and the stub's id differ.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:20-37`, `:75-92`; `$FC/tests-ac72.txt`

---

## Claim 15: "Taken from the replay's research doc, line 18 ...: `| `claude-sonnet-5-5` | 7 / 25 (28%) | 4 / 3 | $1.95 | 52,547 | 6.0 min |`"; run1 `findings.json` line 3; "`raw-envelope.json` has `claude-sonnet-5-5` as the only key of `modelUsage`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:19-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted line and the run1 files. Does not re-score the replay's recall by hand.
**Legibility-target:** for-orchestrator-synthesis

`sed -n 18p docs/working/research-2026-12-15-fix-drift-replay.md` prints the quoted row exactly. E1: `modelUsage ['claude-sonnet-5-5'] True` (in all ten Sonnet runs the only key is the requested id).

**Evidence:** `docs/working/research-2026-12-15-fix-drift-replay.md:18`; `$FC/run-figures.txt`

---

## Claim 16: "the replay ..., whose ten Sonnet 5.5 calls read 21,043 to 54,655 input tokens (the Haiku 4.5 calls 15,691 to 41,947 on the same ranges)"; "range 1: 37,277 against 48,976 input tokens for the same prompt"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:32-33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the envelope token counts. "Same prompt" assumes that the same range and the same script give the same bytes; the driver runs both models on one checkout.
**Legibility-target:** for-orchestrator-synthesis

- E1: Sonnet `21043 54655`, Haiku 4.5 `15691 41947`.
- Run 1: Haiku 4.5 `(37268 cache, 9 input)` = 37,277. Sonnet `(48974, 2)` = 48,976.
- `run.sh.txt:13` runs each model over the same `--range "$r" --mode fix-drift`.

**Evidence:** `$FC/run-figures.txt`, `runs/fix-drift-replay-2026-12-15/run.sh.txt:13`

---

## Claim 17: Cost: "Sonnet 5.5 $1.95 over ten calls, $0.12 to $0.30 a call, mean $0.195; Haiku 4.5 $1.35, mean $0.135. So about 20 cents a fix batch against 14, 1.4 times, about 6 cents more."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:37`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the replay's list-price envelope costs (`costBasis: 'list'`). Does not establish what a call costs on the subscription quota, or for diffs unlike these ten.
**Legibility-target:** for-orchestrator-synthesis

E1:
- Sonnet: `cost sum 1.9512 mean 0.1951 min 0.1228 max 0.2988`.
- Haiku 4.5: `cost sum 1.3526 mean 0.1353`.
- Ratio 1.9512 / 1.3526 = 1.4426. Difference 0.06.

**Evidence:** `$FC/run-figures.txt`

---

## Claim 18: "Constraint S7 (... a cost cut in the review pipeline needs a measured recall check) does not gate an increase. Constraint S2 (no new mandatory agent dispatch per pass) is not touched"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of S7 and S2. Does not decide policy questions beyond that text.
**Legibility-target:** for-orchestrator-synthesis

- `docs/constraints.md:21`: "S7: Measure before budgeting a saving; a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check."
- `:16`: "S2: ... add no new mandatory agent dispatch per pass".
- `main()` still makes one `run_claude` call (`scripts/lite-review.py:287`).

**Evidence:** `docs/constraints.md:16`, `:21`; `scripts/lite-review.py:287`

---

## Claim 19: FP-211 note: "fixed at 757c3a42 ... Sonnet 5.5 also wrote rows the parser drops (2 of its 44 in the replay)"; `hooks/live-verify-gate.sh`'s `enforcement` and `host_tools` patterns "both start `^devcontainer-config/`. None of this branch's files match"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:53-55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP entry, the replay doc's dropped-row counts and the gate's patterns. Does not re-parse the 30 replies, which the committed pre-fix `findings.json` files do not keep.
**Legibility-target:** for-orchestrator-synthesis

- `docs/failure-patterns.md:353` has `**FP-211** ... ref:docs/working/research-2026-12-15-lite-review-unparsed-rows.md`. 757c3a42 is the merge of `fix/lite-review-unparsed-rows`.
- The replay doc gives "Sonnet 5.5 2 (run 10)" dropped and says the replies hold "13, 41 and 44" rows.
- `hooks/live-verify-gate.sh:116`: `enforcement='^devcontainer-config/(...'`. `:124`: `host_tools='^devcontainer-config/(...'`. `git diff --name-only main...HEAD` lists no `devcontainer-config/` path.

**Evidence:** `docs/failure-patterns.md:353`; `docs/working/research-2026-12-15-fix-drift-replay.md` ("Rows the parser drops", "Findings outside the key"); `hooks/live-verify-gate.sh:116`, `:124`

---

## Claim 20: Gotchas: "`install.sh` copies it there; its devcontainer target stages it for the image instead, and the container's `~/.claude/scripts` is a symlink to the copy in the image, so there the change also needs an image rebuild"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:57`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `devcontainer-config/install.sh`, `devcontainer-config/link-claude-home.sh` and the README Setup text. Does not run the install, which is host-only.
**Legibility-target:** for-orchestrator-synthesis

- README:15-18: "`install.sh` offers two targets ... The second copies `global-instructions/CLAUDE.md`, `skills`, `workflows`, `guides`, `patterns`, `hooks` and `scripts` into `~/.claude`".
- `install.sh:125-146` stages `CLAUDE_HOME_SRC=(... hooks scripts)` "into the build context, because the Dockerfile's context is the config dir".
- `link-claude-home.sh:15-17`: "The payload is baked into the image at /opt/claude-workflows ... and symlinked into the volume here". `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`:50`).
- `:21-23`: "edit the repo, run install.sh, read the diff, bless, rebuild".

**Evidence:** `README.md:15-18`, `devcontainer-config/install.sh:125-146`, `devcontainer-config/link-claude-home.sh:15-23`, `:50-63`

---

## Claim 21: Rollback: "re-run `install.sh` (for the devcontainer target, then rebuild the image: the linker only re-points symlinks at the copy in the image) so `~/.claude/scripts/lite-review.py` and `~/.claude/workflows/review-fix-loop.md` follow"; "For the dev cycle" install-copies note says the same

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:68`, `:118`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two install routes as claim 20 reads them. Does not establish that `git revert -m 1` merges cleanly later.
**Legibility-target:** for-orchestrator-synthesis

The linker refreshes symlinks only: `ln -sfn "$SRC/$name" "$target"  # refresh (image may have moved)` at `link-claude-home.sh:55`. It copies no content. Both `scripts` and `workflows` are in `install.sh`'s staged set and in the bare-host set (`CLAUDE_HOME_SRC`, `install.sh:146`). The pass-1 A2 defect is gone.

**Evidence:** `devcontainer-config/link-claude-home.sh:50-63`, `devcontainer-config/install.sh:146`

---

## Claim 22: "`rg -n 'claude-haiku-4-5' test scripts` prints nothing"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:93`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `test/` and `scripts/`. Does not cover `runs/` or `docs/`, which name the old id on purpose.
**Legibility-target:** for-orchestrator-synthesis

(paraphrased — no quote available because the claim is about absence of matches) The command, run from the worktree at about 2026-12-15T06:03Z, printed no lines and exited 1, rg's no-match code. I did not save its output to a file because it is empty.

**Evidence:** command `rg -n 'claude-haiku-4-5' test scripts` (cwd worktree, exit 1, empty output)

---

## Claim 23: "`rg -n -i 'haiku' workflows skills guides scripts/lite-review.py` now matches only that sentence, the two header notes above, and the code-review skill's critic model selection section (its table and the "Never run a critic on `haiku`" rule under it ...)"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:94`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rg output at 30cb8387. All hits fall in the places the doc names. Does not establish anything about directories outside the four the command lists.
**Legibility-target:** for-author

The rg run (cwd worktree, exit 0) matched seven lines:
- `scripts/lite-review.py:48` and `:64`
- `workflows/review-fix-loop.md:155-157`
- `skills/code-review/SKILL.md:971` ("Measured on haiku 4.5, sonnet 5, opus 5 and fable 5 on 2026-07-29"), `:976` (the table row) and `:986` (the rule)

`:971` is the measurement label above the table. It sits inside the "Critic model selection" section, but the parenthetical "(its table and the ... rule under it)" does not mention it. More precise: "(the measurement label, its table and the ... rule under it)". Nothing outside the named places matches.

**Evidence:** `skills/code-review/SKILL.md:966-990`

---

## Claim 24: Verification: "after the test commit (ac72da8b) seven of the ten cases ... failed (the script sent the old id and the stub exited 64); after the script commit (e48e454c) all ten pass"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the red run at ac72da8b and the green run at HEAD (same code and test as e48e454c). Does not cover the exact stderr text of each failing case.
**Legibility-target:** for-orchestrator-synthesis

- E5: `not ok` for cases 1, 2, 5, 6, 7, 8 and 9 (7 of 10). Cases 3 and 4 call the stub directly.
- A first attempt that extracted only `scripts` and `test` also failed case 10. That failure came from my archive, which had no `workflows/` for the caller grep. The full-tree archive gives exactly 7.
- E4: the ten cases pass at HEAD.

**Evidence:** `$FC/tests-ac72.txt`, `$FC/tests-head.txt`

---

## Claim 25: "`scripts/run-tests.sh` on [nine suites]: 132 of 132 pass at 8928aff7, and again at dad18359 after review pass 1's wording fixes"; "`scripts/hermeticity-lint --root .`: 140 files, no unstubbed network spawns"; "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:99-101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs at 30cb8387. That tree differs from dad18359 only in `docs/reviews/` files and the research doc (`git diff --stat dad18359 HEAD`). Does not re-run at 8928aff7 itself.
**Legibility-target:** for-orchestrator-synthesis

- E4: 132 `ok`, 0 `not ok`, exit 0.
- E6: `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`, exit 0.
- The probe exited 3 with the quoted first line.

**Evidence:** `$FC/tests-head.txt`, `$FC/hlint.txt`, `$FC/confine-probe.txt`

---

## Claim 26: "the replay's ten Sonnet 5.5 calls went through this same script with `--model claude-sonnet-5-5` (all `is_error: false`, `subtype: success`), before `--strict-mcp-config` was added"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten Sonnet envelopes and the driver. Does not establish behaviour with `--strict-mcp-config`, as the doc itself says.
**Legibility-target:** for-orchestrator-synthesis

- Counting envelopes with `(is_error, subtype) == (False, 'success')` (python3, cwd worktree, exit 0) gives `claude-sonnet-5-5 10`.
- `run.sh.txt:13`: `python3 "$REPO/scripts/lite-review.py" --repo "$REPO" --range "$r" --mode fix-drift --model "$M" --out "$d"`.
- The replay doc says the script did not pass `--strict-mcp-config` at the time.

**Evidence:** `runs/fix-drift-replay-2026-12-15/run.sh.txt:13`; `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run*/raw-envelope.json`

---

## Claim 27: Review section: "No red row. Three amber rows ..., fixed in dad18359. Fifteen green rows; the ones this branch does not act on are under "For the dev cycle"."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:108`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's rows against the "For the dev cycle" bullets. Does not judge whether C2 and C5 needed a bullet.
**Legibility-target:** for-author

- The rubric has no 🔴 row, A1–A3 and C1–C15.
- These green rows have a dev-cycle bullet: C7 (H1), C8 (model not recorded), C9, C10, C11 (cost notes), C12 (`full` mode), C13 (`--help`), C14 (row 37) and C15 (`--range`).
- Two rows the branch does not act on have no bullet: C2 (Won't-Fix, the ac72da8b message) and C5 (Acknowledged, the model table).
- More precise: "those deferred or kept for the cycle are under ...". This is low stakes because C2's record is the rubric row itself.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:43-57`; `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:112-128`

---

## Claim 28: "Decision-log row 37 says "Haiku default""; override-log quote "the dated pin keeps the loop's fix-drift results reproducible" (2026-11-20, `fix/six-still-true-rows`); "`--help` prints a default for `--model` only ...: `--mode`, `--max-diff-kb` and `--timeout` still print none"; "`--range` reaches `git diff` with no `--end-of-options` ... a value starting with `-` would be read by git as an option"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:115`, `:126-128`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log rows, the `--help` output and the argv `main()` builds. The `--range` behaviour is read from `sh()`'s argv and was not run with a hostile value. Does not establish which separator the fix should use.
**Legibility-target:** for-orchestrator-synthesis

- `docs/decisions/log.md:61` contains "(Haiku default,".
- `docs/reviews/override-log.md:932` contains the quoted phrase verbatim.
- In E3, `--mode {full,fix-drift}`, `--max-diff-kb MAX_DIFF_KB` and `--timeout TIMEOUT     seconds per call` show no default. Only `--model` does.
- `scripts/lite-review.py:276`: `sh(["git", "diff", args.rev_range], cwd=args.repo)`. Nothing comes between `diff` and the value.

**Evidence:** `$FC/help.txt`; `docs/decisions/log.md:61`; `docs/reviews/override-log.md:932`; `scripts/lite-review.py:276`

---

## Claim 29: Header Model note: "DEFAULT_MODEL (--help shows it) is the default for both modes. Until 2026-12-15 it was Haiku 4.5 (a dated snapshot id); it moved to Sonnet 5.5 on the recall the fix-drift replay measured (...; the figures are in workflows/review-fix-loop.md, "Fix-commit drift check"). The replay ran fix-drift only: `full` takes the same default with no measurement behind it."

**Location:** `scripts/lite-review.py:47-53`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argparse default for both modes, the `--help` output and the replay's mode. Does not establish that `full` was never run on Sonnet 5.5 anywhere outside this repo.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/lite-review.py:266-268`: `ap.add_argument("--mode", choices=["full", "fix-drift"], default="full")` and `ap.add_argument("--model", default=DEFAULT_MODEL, help="model id for the call (default: %(default)s)")`.
- `--model` does not depend on `--mode`. Both modes reach `run_claude(prompt, args.model, args.timeout)` at `:287`.
- E3 prints `(default: claude-sonnet-5-5)`.
- `run.sh.txt:13` passes `--mode fix-drift` only.
- The figures sit in `workflows/review-fix-loop.md:153-158`, under "## Fix-commit drift check (lite)" (`:125`).

**Evidence:** `scripts/lite-review.py:100`, `:260-287`; `$FC/help.txt`; `runs/fix-drift-replay-2026-12-15/run.sh.txt:13`

---

## Claim 30: "Measured overhead ~7.5k tokens vs ~33k default (2026-08, when the default model was Haiku 4.5; not re-measured since, and models count tokens differently)."

**Location:** `scripts/lite-review.py:63-65`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the date, the model at that date and that models tokenize differently. Does not establish that the 7.5k figure is still accurate. The replay's intercept suggests about 15k on Sonnet 5.5 (claim 9), and the qualifier already warns about that.
**Legibility-target:** for-orchestrator-synthesis

- Row 37 (2026-08-20) gives "~7.5k-token harness overhead vs ~33k default" alongside "Haiku default".
- E1 shows run 1's same input counted as 37,277 tokens on Haiku 4.5 and 48,976 on Sonnet 5.5.
- `git log -S '7.5k' -- scripts/lite-review.py` finds no re-measurement; the figure dates from ad33ce201.

**Evidence:** `docs/decisions/log.md:61`; `$FC/run-figures.txt`; `git log -S '7.5k' -- scripts/lite-review.py` (cwd worktree, exit 0, one commit: ad33ce201)

---

## Claim 31: "Only fix-drift has a wired caller ... a claim that the production review runs this mode, or that a pass on another model is "just a flag" on it, describes a mode no step calls."

**Location:** `scripts/lite-review.py:18-22`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the one-line calls under the seven directories the bats case greps. Does not cover calls through a variable or split across lines, as the test's own comment says.
**Legibility-target:** for-orchestrator-synthesis

The two callers pass `--mode fix-drift`: `workflows/review-fix-loop.md:128` and `workflows/pr-prep.md:230`. The case "closeout A10: every lite-review.py call the loop runs passes --mode fix-drift" (`test/lite-review-fix-drift-prompt.bats:177-194`) passes in E4. The edit changed only "Sonnet pass" to "pass on another model", which is accurate now that Sonnet is the default.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:177-194`; `$FC/tests-head.txt`

---

## Claim 32: The stub is as strict as before; only the id literals changed

**Location:** `test/lite-review-fix-drift-prompt.bats:24`, `:78`, `:86`, `:89`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test file's diff against main and the suite run. Does not establish that the stub is as strict as the real `claude` CLI on flags it never sends.
**Legibility-target:** for-orchestrator-synthesis

`git diff main...HEAD --word-diff=porcelain -- test/lite-review-fix-drift-prompt.bats` shows only four `-claude-haiku-4-5-20251001` / `+claude-sonnet-5-5` pairs. The argc check (`:23`), the per-position checks (`:25-32`) and the envelope logic are unchanged. E4 passes, and E5 shows the stub still refuses the old id with exit 64.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:20-37`; `$FC/tests-head.txt`; `$FC/tests-ac72.txt`

---

## Claim 33: Mechanics: "Its default model is Sonnet 5.5, because a replay of the check on ten past fix ranges, one run per model, had it report 7 of the 25 faults that a later full pass found and the fix diff alone was enough to show (3 of the 7 only in part), against 0 for Haiku 4.5 (the default until 2026-12-15) and 2 for Haiku 5.5. A Sonnet 5.5 call in that replay read 21k–55k input tokens and cost about 20 cents on average at list price, 1.4 times Haiku 4.5"

**Location:** `workflows/review-fix-loop.md:151-158`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the default, the replay's design and recall counts (from the replay doc's scoring) and the token and cost figures (recomputed from the run files). Does not re-score recall by hand. "1.4 times" compares means at list price, not subscription quota.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/lite-review.py:100`: `DEFAULT_MODEL = "claude-sonnet-5-5"`.
- The replay doc gives "ten ranges x 3 models", one replicate, and the totals row "**0 / 25** | **2 / 25** (1 + 1 partial) | **7 / 25** (4 + 3 partial)".
- E1: Sonnet input `21043`–`54655`, mean cost `0.1951`, ratio to Haiku 4.5 1.4426. `costBasis: 'list'` appears in `modelUsage`.
- The pass-1 qualifiers are now present: "(3 of the 7 only in part)", "A Sonnet 5.5 call" and "on average".

**Evidence:** `docs/working/research-2026-12-15-fix-drift-replay.md` (Short answer, Results per row totals row); `runs/fix-drift-replay-2026-12-15/index.txt` files; `$FC/run-figures.txt`

---

## Claim 34: dad18359 message: "the Haiku 4.5 calls read 15.7k to 41.9k"; "the 20 cents is an average (the calls cost 12 to 30 cents)"; "Tests: the nine affected suites, 132 of 132"; "wording only; no code line changes"; and 8928aff7 message: "the replay's Haiku 4.5 calls read 15.7k-41.9k input tokens"

**Location:** commit dad18359 message; commit 8928aff7 message
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures and dad18359's file list. Does not re-run tests at dad18359 itself (see claim 25 for why HEAD stands in).
**Legibility-target:** for-orchestrator-synthesis

- E1: Haiku 4.5 `15691 41947`; Sonnet cost `min 0.1228 max 0.2988`.
- `git show dad18359 --stat` lists only `docs/working/research-2026-12-15-lite-review-pin-sonnet.md` and `workflows/review-fix-loop.md`.
- E4: 132 of 132.

**Evidence:** `git show dad18359 --stat`; `$FC/run-figures.txt`; `$FC/tests-head.txt`

---

## Claim 35: ad59d900 message: "one fact-check run (41 claims)"; "Three amber rows, all wording, all fixed in dad18359; fifteen green rows"; "Size: 37 code lines against main"; and e48e454c message: "the ten cases ... pass again (seven were red after the previous commit)"; 30cb8387 message (Review section contents)

**Location:** commit ad59d900 message; commit e48e454c message; commit 30cb8387 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts. "37 code lines" counts added and deleted lines over `scripts/`, `test/` and `workflows/` (14+4, 4+4, 8+3). It holds only if the shipped workflow text counts as code; on `.py` and `.bats` alone the figure is 26.
**Legibility-target:** for-orchestrator-synthesis

- `docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md:9`: `**Total claims checked:** 41`.
- The rubric has A1–A3 and C1–C15.
- `git diff --numstat main...HEAD`: `14 4 scripts/lite-review.py`, `4 4 test/lite-review-fix-drift-prompt.bats`, `8 3 workflows/review-fix-loop.md`, which sums to 37.
- E5 gives seven red, and E4 gives the ten green.
- The research doc's `## Review` section (`:104-110`) holds what the 30cb8387 message lists: the pass-1 results, the drift check not run, and the shared file.

**Evidence:** `git diff --numstat main...HEAD`; `$FC/tests-ac72.txt`; `$FC/tests-head.txt`

---

## Claim 36: ac72da8b message: "The strict claude stub and its three direct cases now expect --model claude-sonnet-5-5. Seven end-to-end cases fail until the script's default moves"

**Location:** commit ac72da8b message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test-file shape and the red count. Already recorded as rubric C2 (Won't-Fix, since the message cannot change without a rebase).
**Legibility-target:** for-author

"Seven end-to-end cases fail" is verified by E5. "Three direct cases" is loose: three direct stub calls sit in two test cases (`test/lite-review-fix-drift-prompt.bats:75-81` and `:83-92`). dad18359's message and the research doc carry the correct wording.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:75-92`; `$FC/tests-ac72.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 4** (`docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:49`, same in `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:125`): H1's interim exception names the health check *and* a self-merged `install.sh`. "Names the health check only" / "one interim exception" leaves out the second. The conclusion that H1 does not name the drift check still holds.
- **Claim 11** (`docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md:65`): the prior finding said decision-log row 48 *suggests* the bare alias `claude-sonnet-5`, not "the sibling script uses an alias". The sibling's judge default is an OpenRouter id.
- **Claim 23** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:94`): the `haiku` rg also hits `skills/code-review/SKILL.md:971`, the measurement label above the table. It is inside the named section, but the parenthetical does not list it.
- **Claim 27** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:108`): C2 and C5 are not acted on and have no "For the dev cycle" bullet. Say "those deferred or kept for the cycle".
- **Claim 36** (commit ac72da8b): "three direct cases" should read "three direct calls in two cases". This is already C2 (Won't-Fix, recorded).

### Unverifiable
(none)

Notes for the orchestrator (not verdicts):
- Pass-1 C5 (the model table was Unverifiable) now resolves. The table is on disk at `/tmp/claude-1000/bundled-skills/2.1.347/.../claude-api/SKILL.md` and confirms the id, the no-date-suffix rule and the $2 / $10 Sonnet 5.5 list price (claims 3 and 7).
- The 47-cent cap estimate depends on the method (claim 8): a direct cost-on-bytes fit gives about 53 cents. Both stay out of shipped text and are labelled estimates.

## Goal-Alignment Note
- Success criterion (restated verbatim): A complete fact-check report in the code-fact-check skill's report format, returned as your final message, with a verdict on every checkable claim the diff adds or changes in code comments, script header text, workflow text, the research doc, the review rubric and the branch's commit messages.
- Answered: yes
- Out of scope: the four `*-p1.md` pass-1 reports (context only per the shared file). I read the performance and fact-check reports only to check the rubric's and research doc's attributions to them. Unchanged lines of `workflows/review-fix-loop.md`, for example `:171` "(README and the devcontainer linker)", were not verdicted. Plan-step line estimates ("About 4 lines", "About 15 lines") were not verdicted.
- Escalate: nothing blocking. Five Mostly-accurate wording items, all in the loop's own record or the rubric. None is in shipped text or code.
- Decisions I made: I ran the red half of the pin on a `git archive ac72da8b` copy in scratch, not a checkout, because the worktree is read-only. My first archive (scripts and test only) showed a spurious case-10 failure and I discarded it. I treated HEAD's test runs as standing in for dad18359 and e48e454c, since the code and tests are byte-identical there. I merged agreeing sub-claims (for example the rubric's line references) into single claims rather than atomizing them.
