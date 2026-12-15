Commit: 203369eb

# Code Fact-Check Report

**Repository:** claude-workflows (/workspace/.worktrees/wt-2026-12-15-lite-review-pin-sonnet, branch feat/lite-review-pin-sonnet)
**Scope:** branch diff `git diff main...HEAD` (merge base 5913dbe1, HEAD 203369eb): docs/working/research-2026-12-15-lite-review-pin-sonnet.md, scripts/lite-review.py, test/lite-review-fix-drift-prompt.bats, workflows/review-fix-loop.md, and the five branch commit messages
**Checked:** 2026-12-15
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 41
**Summary:** 33 verified, 5 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

Execution provenance (shared by every `executed` claim below). Scratch dir S = /tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-lite-review-pin-sonnet/fc-p1. Old commits were exported with `git archive <sha> | tar -xf -` into S/t-<sha> (nothing was checked out in the worktree).
- E1 `python3 scripts/lite-review.py --help`, cwd = the worktree, exit 0, 2026-12-15T05:47:06Z, output S/help.txt
- E2 `scripts/run-tests.sh test/lite-review-fix-drift-prompt.bats`, cwd S/t-ac72da8b, exit 1, 2026-12-15T05:47:44Z, output S/run-ac72da8b.txt
- E3 same command, cwd S/t-e48e454c, exit 0, 2026-12-15T05:47:46Z, output S/run-e48e454c.txt
- E4 `scripts/run-tests.sh` on the nine suites the research doc names, cwd S/t-8928aff7, exit 0, 2026-12-15T05:48:38Z, output S/run-8928aff7.txt (132 `ok`, 0 `not ok`)
- E5 `scripts/hermeticity-lint --root .`, cwd S/t-8928aff7, exit 0, 2026-12-15T05:49:09Z, output S/hlint.txt
- E6 `scripts/confine-tests.sh --probe`, cwd S/t-8928aff7, exit 3, 2026-12-15T05:49:09Z, output S/confine.txt
- E7 `python3 -I S/sum.py <worktree>/runs/fix-drift-replay-2026-12-15` (reads every run's raw-envelope.json and findings.json: input = input_tokens + cache_creation + cache_read, total_cost_usd, modelUsage keys, is_error, subtype, findings.json model and n_findings), cwd S, exit 0, 2026-12-15T05:51:03Z, output S/sum.txt
- E8 `python3 -I S/rows.py <worktree>/runs/fix-drift-replay-2026-12-15 <worktree>/scripts/lite-review.py` (re-parses each envelope's `result` with the HEAD script's `_parse` and `unparsed_rows`), cwd S, exit 0, 2026-12-15T05:51:03Z, output S/rows.txt
- E9 `rg -n 'claude-haiku-4-5' test scripts` and `rg -n -i 'haiku' workflows skills guides scripts/lite-review.py`, cwd the worktree, 2026-12-15T05:51Z, outputs S/rg-a.txt (rc=1, no lines) and S/rg-b.txt

Time-varying inputs: none (no network, no live claude; the run files are committed data).

---

## Claim 1: "decision-log row 92 already answered that on 2026-12-02: the misses are in what the check detects, and the prompt stays"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:4`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 92's date, its "misses are in what the check detects" finding and its no-widening outcome; does not establish anything about the row's revisit condition (Claim 24).
**Legibility-target:** for-orchestrator-synthesis

Row 92 reads `| 92 | 2026-12-02 | **... the fix-drift check stays as it is, prose only.** ... The misses are in what the check detects, not in what it is asked, so widening it would not have caught them.` (`docs/decisions/log.md`, row 92).

**Evidence:** `docs/decisions/log.md` (row 92, around :115)

---

## Claim 2: "this branch delivers the model move the owner picked in Q-470 (the replay's merge question) · follows the replay (6f152a30) and the parser fix (757c3a42)"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what Q-470 [1] meant and what the two SHAs are; does not establish the owner's intent beyond the archived entry's text.
**Legibility-target:** for-orchestrator-synthesis

`docs/human-author/answers-12-14-26.txt:11` is `Q-470: [1]`. The archived entry (`docs/working/questions-archive.md:14729`, `### Q-470 · merge-2026-12-15-fix-drift-replay-...`) defines option [1] as "The research doc lands, and the loop's pick stands: a follow-up unit pins the check to Sonnet 5.5". `git log -1` gives `757c3a42 Merge branch 'fix/lite-review-unparsed-rows'` and `6f152a30 Merge branch 'research/fix-drift-replay'`.

**Evidence:** `docs/human-author/answers-12-14-26.txt:11`, `docs/working/questions-archive.md:14729-14760`

---

## Claim 3: "one constant, `DEFAULT_MODEL`, is the `--model` default for both modes ...; `run_claude()` passes it as `--model <id>` ... The header ... named no default model and no cost. Its backend note 'Measured overhead ~7.5k tokens vs ~33k default' dates from the script's first commit (ad33ce201, 2026-08-20, decision-log row 37), when the default was Haiku 4.5."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:12`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the argparse default, the call path in both modes, the main-branch header's content and the overhead note's origin; does not establish whether `--model` is validated (it is not; any string passes through).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lite-review.py:267` `ap.add_argument("--model", default=DEFAULT_MODEL,` and `:287` `env = run_claude(prompt, args.model, args.timeout)` — the call is after the mode only chose the template (`:284`), so both modes reach it; `run_claude` puts it at `"--model", model,` (`:240`). `git show main:scripts/lite-review.py` header has no model id and no cost (a grep for haiku/sonnet/model/cost/token in lines 1-100 hits only "Sonnet pass" at :22 and the token-overhead note at :56). `git show ad33ce201:scripts/lite-review.py` has `:21 ... Measured overhead ~7.5k tokens vs ~33k default.` and `:36 DEFAULT_MODEL = "claude-haiku-4-5-20251001"`; commit date 2026-08-20; row 37 is dated 2026-08-20 and describes this script.

**Evidence:** `scripts/lite-review.py:240`, `scripts/lite-review.py:267-287`, `git show ad33ce201:scripts/lite-review.py:21,36`, `docs/decisions/log.md` row 37

---

## Claim 4: "a PATH-stub `claude` that accepts exactly eleven arguments and compares the first five ...; three more cases call the stub directly with the id. Four literals in all. The end-to-end cases run the script with no `--model`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:13`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stub's argc/first-five checks, the literal count and the end-to-end cases' argv; does not establish anything about other suites.
**Legibility-target:** for-author

Eleven args and first five: `test/lite-review-fix-drift-prompt.bats:23-27` (`[ "${#args[@]}" -eq 11 ]`, `expect=(-p --model claude-sonnet-5-5 --output-format json)`, `for i in 0 1 2 3 4`). Four literals: `grep -c claude-haiku-4-5-20251001` on main's copy prints 4, and the branch copy has 4 `claude-sonnet-5-5`. The direct calls are `:78`, `:86` and `:89`, which are three **calls** in two **cases** (`@test "the stub refuses --bare..."` at :75 and `@test "the stub refuses a call without --strict-mcp-config..."` at :83), not "three more cases". Precise version: "three more calls, in two cases, invoke the stub directly". The end-to-end cases (:55, :68, :108, :125, :138, :144, :159, :171) pass no `--model`.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:23-27`, `:75-92`

---

## Claim 5: "the Mechanics sentence said 'Haiku by default' and '~10–15k tokens/call'. `workflows/pr-prep.md` points to that section and names no model."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's sentence and pr-prep's fix-drift paragraph; does not establish other files' wording.
**Legibility-target:** for-orchestrator-synthesis

Main: `Mechanics: the script is a headless \`claude -p\` call on the subscription (Haiku by` / `default, ... — ~10–15k tokens/call).` (`git show main:workflows/review-fix-loop.md:151-153`). pr-prep: "What the check reports, why it is this narrow, and how the call is made are in [review-fix-loop.md § Fix-commit drift check](...)" (`workflows/pr-prep.md:233`); no model named there.

**Evidence:** `git show main:workflows/review-fix-loop.md:151-153`, `workflows/pr-prep.md:226-233`

---

## Claim 6: "Taken from the replay's research doc, line 18 ...: > | `claude-sonnet-5-5` | 7 / 25 (28%) | 4 / 3 | $1.95 | 52,547 | 6.0 min |"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:19-21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line number and its exact text; does not establish the row's figures (Claims 10, 36).
**Legibility-target:** for-orchestrator-synthesis

`docs/working/research-2026-12-15-fix-drift-replay.md:18` is `| \`claude-sonnet-5-5\` | 7 / 25 (28%) | 4 / 3 | $1.95 | 52,547 | 6.0 min |`, identical.

**Evidence:** `docs/working/research-2026-12-15-fix-drift-replay.md:18`

---

## Claim 7a: "`runs/.../claude-sonnet-5-5/run1/findings.json` line 3 is `"model": "claude-sonnet-5-5",`, and that run's `raw-envelope.json` has `claude-sonnet-5-5` as the only key of `modelUsage`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers run1's two files (and, by E7, all ten Sonnet runs: each modelUsage holds only `claude-sonnet-5-5`); does not establish what model served the call beyond what the envelope reports.
**Legibility-target:** for-orchestrator-synthesis

`runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/findings.json:3` is `  "model": "claude-sonnet-5-5",`. E7 prints `claude-sonnet-5-5 1 48976 0.2538 ['claude-sonnet-5-5'] False success ...` (the list is the envelope's modelUsage keys).

**Evidence:** `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/findings.json:3`, S/sum.txt (E7)

---

## Claim 7b: "The bundled `claude-api` skill's model table (cached 2026-11-03) lists the same id for Claude Sonnet 5.5 and says its ids are complete without a date suffix."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:23`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing about the skill's text; the id's acceptance by the backend is separately shown by the replay envelopes (Claim 7a).
**Legibility-target:** for-orchestrator-synthesis

The `claude-api` skill is bundled with the CLI and is not on disk under `~/.claude/skills` or the plugin cache (paraphrased — no quote available because the claim covers absence of a readable file: an rg for `claude-sonnet-5-5` under those trees hits only an unrelated plugin's tests). Loading the skill's table would verify it.

**Evidence:** `~/.claude/skills/` listing, rg over `~/.claude/plugins`

---

## Claim 8: "the replay, whose ten Sonnet 5.5 calls read 21,043 to 54,655 input tokens (the Haiku 4.5 calls 15,691 to 41,947 on the same ranges)"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:32`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers min/max of input_tokens + cache_creation_input_tokens (cache_read is 0 everywhere) over the committed envelopes; does not establish that "input tokens" means the envelope's bare `input_tokens` field (that is 2-9 per call; the figure is almost all cache-creation tokens, as the replay doc's footnote defines).
**Legibility-target:** for-orchestrator-synthesis

E7: `SUM claude-sonnet-5-5 ... inmin 21043 inmax 54655`, `SUM claude-haiku-4-5-20251001 ... inmin 15691 inmax 41947`; ranges per run match (run3 is the min, run8 the max for both). Haiku 4.5 run1 envelope: `'input_tokens': 9, 'cache_creation_input_tokens': 37268` (`runs/.../claude-haiku-4-5-20251001/run1/raw-envelope.json`).

**Evidence:** S/sum.txt (E7), `docs/working/research-2026-12-15-fix-drift-replay.md:92-123`

---

## Claim 9: "the replay shows the two models count tokens differently (range 1: 37,277 against 48,976 input tokens for the same prompt)"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:33`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the two numbers and that both runs used the same range, script and mode; does not establish that the harness adds byte-identical context per model (the difference is consistent with a tokenizer difference, and Haiku 5.5's 48,997 on the same range sits beside Sonnet's).
**Legibility-target:** for-orchestrator-synthesis

E7: `claude-haiku-4-5-20251001 1 37277` and `claude-sonnet-5-5 1 48976`; both findings.json carry `"range": "13562ca9..06cdbbec"` and mode fix-drift; driver `runs/fix-drift-replay-2026-12-15/run.sh.txt:13` runs `lite-review.py ... --range "$r" --mode fix-drift --model "$M"`.

**Evidence:** S/sum.txt (E7), `runs/fix-drift-replay-2026-12-15/run.sh.txt:13`

---

## Claim 10: "Sonnet 5.5 $1.95 over ten calls, $0.12 to $0.30 a call, mean $0.195; Haiku 4.5 $1.35, mean $0.135. So about 20 cents a fix batch against 14, 1.4 times, about 6 cents more. Constraint S7 ... does not gate an increase. Constraint S2 ... is not touched"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:37`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every figure against the envelopes' total_cost_usd and the constraint texts; does not establish subscription-quota cost (these are list prices) or cost on fix batches unlike the ten replayed.
**Legibility-target:** for-orchestrator-synthesis

E7: Sonnet `cost 1.9512 mean 0.1951 min 0.1228 max 0.2988`; Haiku 4.5 `cost 1.3526 mean 0.1353`; ratio 1.9512/1.3526 = 1.443; difference of means 0.0598. `docs/constraints.md:21` "S7: ... a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check." `:16` "S2: ... add no new mandatory agent dispatch per pass"; the call count per fix batch is unchanged (one `run_claude` per run, `scripts/lite-review.py:287`).

**Evidence:** S/sum.txt (E7), `docs/constraints.md:16,21`

---

## Claim 11: "FP-211 (the script dropped unparsable rows and printed `FINDINGS: NONE` over them; fixed at 757c3a42) ... Sonnet 5.5 also wrote rows the parser drops (2 of its 44 in the replay); those are now printed, not lost."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:53`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers FP-211's text, the merge SHA and the 2/44 count under the HEAD parser; does not establish that the printed rows are findings (the script itself says the count can hold non-findings).
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:353` `- **FP-211** 2026-12-14 symptom:lite-review-dropped-numbered-finding-rows-...-printed-FINDINGS-NONE-...`. `757c3a42` is `Merge branch 'fix/lite-review-unparsed-rows'`. E8, re-parsing the ten Sonnet replies with HEAD's `_parse`/`unparsed_rows`: `claude-sonnet-5-5 kept 42 dropped 2 total 44 [(10, 1, 2)]`.

**Evidence:** `docs/failure-patterns.md:353`, S/rows.txt (E8), `scripts/lite-review.py:295-296,336-340`

---

## Claim 12: "`hooks/live-verify-gate.sh`: its `enforcement` and `host_tools` patterns both start `^devcontainer-config/`. None of this branch's files match"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:55`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two patterns and the branch's file list; does not establish whether any other hook gates these paths.
**Legibility-target:** for-orchestrator-synthesis

`hooks/live-verify-gate.sh:116` `enforcement='^devcontainer-config/(Dockerfile|...|egress/)'`; `:124` `host_tools='^devcontainer-config/(cc-exit-scan\.sh|...)'`. The branch touches only `docs/working/...`, `scripts/lite-review.py`, `test/...`, `workflows/...`.

**Evidence:** `hooks/live-verify-gate.sh:116,124`

---

## Claim 13: "The installed copy (`~/.claude/scripts/lite-review.py`, copied by both install routes) changes only at the next install"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:57`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers how the two install targets put the script in place; does not establish the state of any running container.
**Legibility-target:** for-author

`install.sh` copies into `~/.claude` (`README.md:124`: "Installed copies of the repo's global files | Written only by `install.sh`"). The devcontainer route stages a copy into the image payload (`devcontainer-config/install.sh` `CLAUDE_HOME_SRC=(... scripts)`) and the linker then **symlinks** `~/.claude/scripts` to that baked copy: "symlinked into the volume here ... Symlinks rather than copies" (`devcontainer-config/link-claude-home.sh:15-18`). So the volume entry is a link to a copy, and "changes only at the next install" holds only if "install" includes the image rebuild. Precise version: "copied by install.sh (into ~/.claude, or into the image the devcontainer linker links)".

**Evidence:** `README.md:12-25,124`, `devcontainer-config/install.sh:125-148`, `devcontainer-config/link-claude-home.sh:14-18,35-60`

---

## Claim 14: "Rollback: ... then re-run the install (`install.sh` or the devcontainer linker) so `~/.claude/scripts/lite-review.py` and `~/.claude/workflows/review-fix-loop.md` follow."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:68`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what re-running `link-claude-home.sh` alone does; does not establish what `install.sh` plus a rebuild does (that route works).
**Legibility-target:** for-author

Comment/doc only (no code behaves wrong). The linker installs nothing new: it reads `SRC="${CC_WORKFLOWS_DIR:-/opt/claude-workflows}"` (`devcontainer-config/link-claude-home.sh:35`) and refreshes symlinks to it (`ln -sfn "$SRC/$name" "$target"`, `:54`); `/opt/claude-workflows` is "baked into the image" and "Getting a change from the claude-workflows repo into a running session therefore requires a human on the host: edit the repo, run install.sh, read the diff, bless, rebuild" (`:15-23`). Re-running the linker after a revert leaves the installed script unchanged. Precise version: "re-run `install.sh` (for the devcontainer target, then rebuild the image)".

**Evidence:** `devcontainer-config/link-claude-home.sh:14-23,35,54`, `README.md:12-22`

---

## Claim 15: "`--model` gains help text, so `--help` prints the default from the constant; ... the `full`-mode sentence says 'a pass on another model' where it said 'a Sonnet pass'."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--help` output at HEAD and the sentence change; does not establish anything about `--help` for other flags.
**Legibility-target:** for-orchestrator-synthesis

E1 output line: `  --model MODEL         model id for the call (default: claude-sonnet-5-5)`, from `help="model id for the call (default: %(default)s)"` (`scripts/lite-review.py:268`). Sentence: main `:22` "Sonnet pass is \"just a flag\" on it", HEAD `:22` "pass on another model is \"just a flag\" on it".

**Evidence:** `scripts/lite-review.py:22,267-268`, S/help.txt (E1)

---

## Claim 16: "the stub's expected id and the three direct stub cases (four literals). `rg -n 'claude-haiku-4-5' test scripts` prints nothing."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:93`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rg result over test/ and scripts/ and the literal count; the "three direct stub cases" wording carries Claim 4's imprecision (three calls, two cases), not re-counted here.
**Legibility-target:** for-orchestrator-synthesis

E9: S/rg-a.txt holds only `rc=1` (no match).

**Evidence:** S/rg-a.txt (E9)

---

## Claim 17: "`rg -n -i 'haiku' workflows skills guides scripts/lite-review.py` now matches only that sentence, the two header notes above, and the code-review skill's critic-tier table ... `workflows/pr-prep.md` and `guides/cc-isolated-usage.md` name no model or cost"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:94`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every rg hit at HEAD and the two named files; does not establish other directories (docs/, README).
**Legibility-target:** for-author

E9 hits: `scripts/lite-review.py:48`, `:64`; `workflows/review-fix-loop.md:155-157`; `skills/code-review/SKILL.md:971` (the table's "Measured on haiku 4.5..." label), `:976` (table row `| haiku | 0/6 | ...`) and `:986` `- **Never run a critic on \`haiku\`.**`, which is a rule bullet below the table, in the same "Critic model selection" section, not the table. Precise version: "the code-review skill's critic model selection section (its table and the rule under it)". `guides/cc-isolated-usage.md:234` mentions the script only for its empty temp cwd; `workflows/pr-prep.md:226-233` names no model or cost.

**Evidence:** S/rg-b.txt (E9), `skills/code-review/SKILL.md:966-990`

---

## Claim 18: "after the test commit (ac72da8b) seven of the ten cases ... failed (the script sent the old id and the stub exited 64); after the script commit (e48e454c) all ten pass."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pass/fail pattern at both commits; the "stub exited 64" cause is read from the stub (`argv[2]` mismatch → `exit 64`) and the failing assertions (`[ "$status" -eq 0 ]`), not from captured stub stderr (bats `run` swallows it).
**Legibility-target:** for-orchestrator-synthesis

E2: `not ok` for cases 1, 2, 5, 6, 7, 8, 9 (each `[ "$status" -eq 0 ]' failed`), `ok` for 3, 4, 10 — seven of ten. E3: `ok 1` … `ok 10`.

**Evidence:** S/run-ac72da8b.txt (E2), S/run-e48e454c.txt (E3), `test/lite-review-fix-drift-prompt.bats:24-27`

---

## Claim 19: "`scripts/run-tests.sh` on [nine suites]: 132 of 132 pass at 8928aff7."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an unconfined run of the nine named suites on an export of 8928aff7; does not establish a confined run (see Claim 21).
**Legibility-target:** for-orchestrator-synthesis

E4: exit 0; 132 lines start `ok`, 0 start `not ok`; last line `ok 132 the import check names a root CLAUDE.md copy with an import, and a missing file`.

**Evidence:** S/run-8928aff7.txt (E4)

---

## Claim 20: "`scripts/hermeticity-lint --root .`: 140 files, no unstubbed network spawns."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint at 8928aff7 (HEAD differs only in the research doc); does not establish hermeticity (the lint says it is triage).
**Legibility-target:** for-orchestrator-synthesis

E5: `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`, exit 0.

**Evidence:** S/hlint.txt (E5)

---

## Claim 21: "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox's probe result now; does not establish the author's sandbox at their run time.
**Legibility-target:** for-orchestrator-synthesis

E6: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** S/confine.txt (E6)

---

## Claim 22: "the replay's thirty calls went through this same script with `--model claude-sonnet-5-5` (all `is_error: false`, `subtype: success`), before `--strict-mcp-config` was added."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:102`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of Sonnet 5.5 calls and their envelope status; does not establish behaviour with `--strict-mcp-config` (no call was made with it).
**Legibility-target:** for-author

Comment/doc only. The replay made thirty calls, ten per model; only ten passed `--model claude-sonnet-5-5`. E7 lists ten `claude-sonnet-5-5` runs, ten `claude-haiku-5-5` and ten `claude-haiku-4-5-20251001`, all `False success`. The driver loops one model per invocation: `runs/fix-drift-replay-2026-12-15/run.sh.txt:2` "usage: run.sh MODEL". The "before `--strict-mcp-config`" part is right: `git show 757c3a42^1:scripts/lite-review.py | grep -c strict-mcp-config` prints 0 and the replay merged first. Precise version: "the replay's ten Sonnet 5.5 calls (of thirty, all ...)". Resembles the logged miscount patterns in `docs/reviews/hallucination-patterns.md` (e.g. "All 85 tests ... but the suites hold 97"); it is a miscount, not a fabrication, so no log entry.

**Evidence:** S/sum.txt (E7), `runs/fix-drift-replay-2026-12-15/run.sh.txt:2,13`, `docs/working/research-2026-12-15-fix-drift-replay.md:6`

---

## Claim 23: Proposed row-92 addendum: "the condition did not fire as written (it asks for a widened prompt reporting at least 5 of the 25); on one run per model Haiku 4.5 reported 0 of the 25, Haiku 5.5 2 and Sonnet 5.5 7"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 92's revisit text and the replay's totals; does not re-score the hand-scored recall.
**Legibility-target:** for-orchestrator-synthesis

Row 92: "Revisit if a replay of the ten ranges shows a widened prompt reporting at least 5 of the 25 diff-enough rows." Replay totals row: `| **Found** | | | **0 / 25** | **2 / 25** (1 + 1 partial) | **7 / 25** (4 + 3 partial) |` (`docs/working/research-2026-12-15-fix-drift-replay.md:86`).

**Evidence:** `docs/decisions/log.md` row 92, `docs/working/research-2026-12-15-fix-drift-replay.md:86`

---

## Claim 24: "Decision-log row 37 says 'Haiku default' ...; that row's flag list lacks `--strict-mcp-config`"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:107`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 37's text; does not establish whether an addendum exists elsewhere.
**Legibility-target:** for-orchestrator-synthesis

Row 37: "headless `claude -p` (Haiku default, custom `--system-prompt`, `--tools \"\"`, empty non-repo cwd ...; NOT `--bare` ...)" — no `--strict-mcp-config`.

**Evidence:** `docs/decisions/log.md:61` (row 37)

---

## Claim 25: "The 7 of 25 is one run per model; the replay doc lists a second replicate (about $2.10) ... If a later replicate lands under row 92's bar of 5"

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:111`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited figures; does not establish the replicate's future result.
**Legibility-target:** for-orchestrator-synthesis

Replay doc :83 "A second replicate of the Sonnet 5.5 and Haiku 5.5 runs (about $2.10)"; :23 "row 92's bar is 5".

**Evidence:** `docs/working/research-2026-12-15-fix-drift-replay.md:23,83`

---

## Claim 26: "The line 'Agent: pin the fix-drift check to Sonnet 5.5' (`docs/roadmap.md`) is done by this branch."

**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:112`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the roadmap line's existence and subject; "done" holds at merge, not before.
**Legibility-target:** for-orchestrator-synthesis

`docs/roadmap.md:57` `- **Agent: pin the fix-drift check to Sonnet 5.5** (owner, Q-470 [1], ...`.

**Evidence:** `docs/roadmap.md:57`

---

## Claim 27: "`full` is the default for a manual run only: nothing in the loop runs it, so a claim that ... a pass on another model is 'just a flag' on it, describes a mode no step calls."

**Location:** `scripts/lite-review.py:20-22`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `--model` is a flag and that no wired caller runs `full`; does not establish callers outside the directories the A10 test greps.
**Legibility-target:** for-orchestrator-synthesis

The sentence stays true after the default change: another model is still one flag (`scripts/lite-review.py:267`), and the only callers outside the script pass `--mode fix-drift` (`workflows/pr-prep.md:230`, `workflows/review-fix-loop.md:128`; the A10 test `test/lite-review-fix-drift-prompt.bats:177-194` passes in E3/E4). The replay driver also used fix-drift (`run.sh.txt:13`).

**Evidence:** `scripts/lite-review.py:18-25,267`, `workflows/pr-prep.md:230`, `workflows/review-fix-loop.md:128`

---

## Claim 28: "Model: DEFAULT_MODEL (--help shows it) is the default for both modes."

**Location:** `scripts/lite-review.py:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--help` output and the default reaching `run_claude` in both modes; does not establish anything when `--model` is passed (then the flag wins).
**Legibility-target:** for-orchestrator-synthesis

E1: `--model MODEL         model id for the call (default: claude-sonnet-5-5)`. Both modes: `template = PROMPT_FIX_DRIFT if args.mode == "fix-drift" else PROMPT_FULL` (`:284`) then `run_claude(prompt, args.model, args.timeout)` (`:287`); executed proof: case 2 ("full mode ...", no `--model`) passes against a stub that demands `claude-sonnet-5-5` (E3), and fails at ac72da8b (E2).

**Evidence:** `scripts/lite-review.py:267-268,284-287`, S/help.txt (E1), S/run-e48e454c.txt (E3)

---

## Claim 29: "Until 2026-12-15 it was Haiku 4.5 (a dated snapshot id)"

**Location:** `scripts/lite-review.py:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that every earlier value was `claude-haiku-4-5-20251001` and that it carries a date suffix; "2026-12-15" is the change commit's UTC date (e48e454c, 2026-12-14 21:42 -0800); the statement is true of main only once this branch merges.
**Legibility-target:** for-orchestrator-synthesis

`git log -G'DEFAULT_MODEL = ' -- scripts/lite-review.py` lists only e48e454c and ad33ce20; ad33ce20's value is `DEFAULT_MODEL = "claude-haiku-4-5-20251001"` (suffix `20251001`).

**Evidence:** `git show ad33ce201:scripts/lite-review.py:36`, `scripts/lite-review.py:100`

---

## Claim 30: "it moved to Sonnet 5.5 on the recall the fix-drift replay measured (docs/working/research-2026-12-15-fix-drift-replay.md; the figures are in workflows/review-fix-loop.md, 'Fix-commit drift check')"

**Location:** `scripts/lite-review.py:48-51`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both referenced files exist and hold the figures; the section's full heading is "Fix-commit drift check (lite)", which the quoted prefix finds.
**Legibility-target:** for-orchestrator-synthesis

`workflows/review-fix-loop.md:125` `## Fix-commit drift check (lite)`; `:153-157` hold the 7/0/2, token and cost figures.

**Evidence:** `workflows/review-fix-loop.md:125,151-158`

---

## Claim 31: "The replay ran fix-drift only: `full` takes the same default with no measurement behind it."

**Location:** `scripts/lite-review.py:51-53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the replay's thirty run files; "no measurement" of full on Sonnet 5.5 is checked only against the replay and a repo grep, not against unrecorded runs.
**Legibility-target:** for-orchestrator-synthesis

`grep -h '"mode"' runs/fix-drift-replay-2026-12-15/*/run*/findings.json | sort | uniq -c` prints `30   "mode": "fix-drift",`; the driver passes `--mode fix-drift` (`run.sh.txt:13`).

**Evidence:** `runs/fix-drift-replay-2026-12-15/run.sh.txt:13`, `runs/fix-drift-replay-2026-12-15/*/run*/findings.json`

---

## Claim 32: "Measured overhead ~7.5k tokens vs ~33k default (2026-08, when the default model was Haiku 4.5; not re-measured since, and models count tokens differently)."

**Location:** `scripts/lite-review.py:63-65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the figure's origin (ad33ce201, 2026-08-20, Haiku 4.5 default) and that no later repo text re-states a new measurement; "not re-measured" rests on a repo grep (absence of evidence), and "count tokens differently" on the range-1 numbers (Claim 9).
**Legibility-target:** for-orchestrator-synthesis

ad33ce201 commit body: "(Haiku default, ... ~7.5k-token overhead vs ~33k default)"; its file `:21` has the sentence and `:36` the Haiku id. `rg "7\.5k|33k"` outside archive/ hits only this line, row 37, and a prior review report quoting it.

**Evidence:** `git show ad33ce201:scripts/lite-review.py:21,36`, `docs/decisions/log.md:61`

---

## Claim 33: No comment in test/lite-review-fix-drift-prompt.bats is made stale by the changed literals

**Location:** `test/lite-review-fix-drift-prompt.bats:16-19`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every comment in the file (:3-10, :16-19, :31, :34, :41-42, :63, :76-77, :84-85, :94, :103-104, :121, :134-135, :151-154, :178-184); does not establish comments in other suites.
**Legibility-target:** for-orchestrator-synthesis

The stub comment says "accepts only the argv lite-review.py's run_claude() builds (any non-empty system prompt)" (`:16-17`), still true with the new id; no comment names a model id or "Haiku" as the default. `:121` "Haiku 5.5's replay run 9 shape" describes the replay, unchanged (E8 shows run 9 Haiku 5.5 with 0 kept, 4 dropped).

**Evidence:** `test/lite-review-fix-drift-prompt.bats:1-194`, S/rows.txt (E8)

---

## Claim 34: "Mechanics: the script is a headless `claude -p` call on the subscription (custom system prompt, no tools, no MCP servers (`--strict-mcp-config`), no CLAUDE.md discovery)."

**Location:** `workflows/review-fix-loop.md:151-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the flags `run_claude` builds; "on the subscription" means no `--bare`/API-key path, not checked live.
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/lite-review.py:238-250
"claude", "-p",
"--model", model,
"--output-format", "json",
"--system-prompt", SYSTEM_PROMPT,
"--tools", "",
"--no-session-persistence",
...
"--strict-mcp-config",
],
input=prompt,
cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery
```
(excerpt ends :250; enclosing run_claude() continues to :257 — read)

**Evidence:** `scripts/lite-review.py:234-257`

---

## Claim 35: "a replay of the check on ten past fix ranges, one run per model, had it report 7 of the 25 faults that a later full pass found and the fix diff alone was enough to show, against 0 for Haiku 4.5 (the default until 2026-12-15) and 2 for Haiku 5.5."

**Location:** `workflows/review-fix-loop.md:153-156`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the ten ranges, one run each per model (E7: ten run dirs per model, distinct ranges), the 25-row key's definition and the 7/0/2 totals as the replay doc scored them; does not re-score the hand-judged matches, and 3 of Sonnet's 7 (and 1 of Haiku 5.5's 2) are partials that name only part of the row's faults, which "report 7 of the 25 faults" does not say.
**Legibility-target:** for-orchestrator-synthesis

Replay doc :86 totals `**0 / 25** | **2 / 25** (1 + 1 partial) | **7 / 25** (4 + 3 partial)`; :49 "A partial counts in recall". Key definition: row 92 "that pass found 52 rows in the fixes' lines. A check given only the fix diff had enough to report 25 of them". E7 confirms ten runs per model, each over the range the replay table lists.

**Evidence:** `docs/working/research-2026-12-15-fix-drift-replay.md:14-18,44-49,86`, `docs/decisions/log.md` row 92, S/sum.txt (E7)

---

## Claim 36: "A call in that replay read 21k–55k input tokens and cost about 20 cents at list price, 1.4 times Haiku 4.5"

**Location:** `workflows/review-fix-loop.md:156-157`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Sonnet 5.5 calls' token range, mean cost and cost ratio; does not establish costs on other fix batches.
**Legibility-target:** for-author

The figures are the Sonnet 5.5 calls' (E7: inmin 21043, inmax 54655, mean $0.1951, ratio 1.443). But "A call in that replay" covers all thirty calls, and the Haiku 4.5 calls read 15,691–41,947 (E7), so not every call in the replay read 21k–55k. The sentence's context makes Sonnet the likely referent, so the conclusion stands. Precise version: "A Sonnet 5.5 call in that replay read 21k–55k input tokens ...". (The "input tokens" are almost all cache-creation tokens; see Claim 8's scope.)

**Evidence:** S/sum.txt (E7), `docs/working/research-2026-12-15-fix-drift-replay.md:92-123`

---

## Claim 37: Commit ac72da8b: "The strict claude stub and its three direct cases now expect --model claude-sonnet-5-5. Seven end-to-end cases fail until the script's default moves (next commit): the script still sends the old id and the stub exits 64."

**Location:** commit ac72da8b message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the failure count at ac72da8b and the stub's case structure; the stub's exit code is read from the stub source, not captured stderr.
**Legibility-target:** for-author

Seven fail at ac72da8b (E2: cases 1, 2, 5-9). "Three direct cases" are three calls in two `@test` cases (`test/lite-review-fix-drift-prompt.bats:75-92`), as in Claim 4.

**Evidence:** S/run-ac72da8b.txt (E2), `test/lite-review-fix-drift-prompt.bats:75-92`

---

## Claim 38: Commit e48e454c: "--help now shows the default ... (argparse prints the constant, so no prose restates the id)"; "the ten cases ... pass again (seven were red after the previous commit)"; "The constant is the default for both modes, so full's default moves too; the replay measured fix-drift only."

**Location:** commit e48e454c message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--help`, the test results, and that the id string `claude-sonnet-5-5` appears in the script only at the constant; the header still names the model in prose ("Sonnet 5.5"), which is not the id.
**Legibility-target:** for-orchestrator-synthesis

E1 shows the default from `%(default)s`; `grep -n claude-sonnet-5-5 scripts/lite-review.py` hits only `:100` (paraphrased — no quote available because the claim covers absence of further matches). E2/E3 give 7 red then 10 green. Both-modes: Claim 28.

**Evidence:** S/help.txt (E1), S/run-e48e454c.txt (E3), `scripts/lite-review.py:100,268`

---

## Claim 39: Commit 8928aff7: "the old token estimate was low for real fix batches on either model (the replay's Haiku 4.5 calls read 15.7k-41.9k input tokens)"

**Location:** commit 8928aff7 message
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Haiku 4.5 range against "~10–15k"; "real fix batches" means the ten replayed ranges.
**Legibility-target:** for-orchestrator-synthesis

E7: Haiku 4.5 `inmin 15691 inmax 41947`; every call above 15k.

**Evidence:** S/sum.txt (E7)

---

## Claim 40: Commit 203369eb: "verification (132 of 132 on the affected suites, hermeticity lint clean, confine-tests probe exit 3)"

**Location:** commit 203369eb message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claims 19-21.
**Legibility-target:** for-orchestrator-synthesis

E4 132 ok / 0 not ok; E5 exit 0; E6 exit 3.

**Evidence:** S/run-8928aff7.txt (E4), S/hlint.txt (E5), S/confine.txt (E6)

---

## Claims Requiring Attention

### Incorrect
- **Claim 14** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:68`): comment/doc only. Rollback says re-running "the devcontainer linker" makes the installed script follow; the linker only re-points symlinks at the baked `/opt/claude-workflows`, so only `install.sh` (plus an image rebuild for the devcontainer target) does.
- **Claim 22** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:102`): comment/doc only. "the replay's thirty calls went through this same script with `--model claude-sonnet-5-5`": ten of the thirty used that id (ten per model); say "the replay's ten Sonnet 5.5 calls".

### Stale
- none

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:13`): "three more cases" are three direct stub calls in two `@test` cases.
- **Claim 13** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:57`): the devcontainer route symlinks `~/.claude/scripts` to a copy baked into the image; "copied by both install routes" holds only via the image.
- **Claim 17** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:94`): one rg hit (`skills/code-review/SKILL.md:986`) is the "Never run a critic on haiku" rule below the critic-tier table, not the table.
- **Claim 36** (`workflows/review-fix-loop.md:156`): "A call in that replay read 21k–55k" is the Sonnet 5.5 calls' range; Haiku 4.5's calls read 15.7k–41.9k. Say "A Sonnet 5.5 call".
- **Claim 37** (commit ac72da8b): "three direct cases" — three calls, two cases (commit message; cannot be edited without a rewrite, informational).

### Unverifiable
- **Claim 7b** (`docs/working/research-2026-12-15-lite-review-pin-sonnet.md:23`): the bundled `claude-api` skill's model table is not on disk here; loading that skill would verify it. The id itself is shown to work by the replay envelopes (Claim 7a).

Count: Verified = 1, 2, 3, 5, 6, 7a, 8-12, 15, 16, 18-21, 23-35, 38-40 (33); Mostly accurate = 4, 13, 17, 36, 37 (5); Incorrect = 14, 22 (2); Unverifiable = 7b (1). Total 41.

No hallucination-pattern entry is owed: both Incorrect verdicts are a miscount and a wrong mechanism, not fabricated symbols (and the checkout is read-only for this pass).

## Goal-Alignment Note
- Success criterion (restated verbatim): A complete code fact-check report in the code-fact-check skill's report format, returned as your final message, with a verdict for every checkable claim the diff adds or changes.
- Answered: yes
- Out of scope: re-scoring the replay's hand-judged recall matches (taken from the replay doc; run files confirm counts, ranges, costs and tokens); live `claude` behaviour of the new id with `--strict-mcp-config` (no live calls allowed).
- Escalate: Claims 14 and 22 (two doc-only errors in the research doc) and the Claim 36 wording in workflows/review-fix-loop.md (the shipped workflow text) for the author.
- Decisions I made: ran the old-commit tests on `git archive` exports in the scratch dir (not in the worktree, which `run-tests.sh` would write `.bats/` into); treated the "7 of 25" with 3 partials as Verified per the replay's stated "partial counts in recall" rule, with the residue named in Scope; counted the rollback's "devcontainer linker" as Incorrect, not Mostly accurate, because the stated mechanism does not reinstall anything.
