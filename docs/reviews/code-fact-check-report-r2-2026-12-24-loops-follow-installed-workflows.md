Commit: 9bc367ce

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loops-follow-installed-workflows (branch `fix/loops-follow-installed-workflows`)
**Scope:** `git diff main...HEAD` (merge base 8e7cbff8), without the generated eval prose. Earlier-pass reports and rubrics were not opened, as the shared rules say.
**Checked:** 2026-12-24 (container clock 2026-12-25 04:22–04:26 UTC)
**Total claims checked:** 23
**Summary:** 18 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

**Execution log.** `S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loops-follow-installed-workflows/fc2-r2`. `S/A` is a clone at 9bc367ce. `S/B` is the same clone with `scripts/` and `skills/` taken from main a9a6ebb9, so it has the new tests over the old text.

| ID | Command (cwd) | Exit | UTC | Output |
|---|---|---|---|---|
| E1 | `bats -f "exit conditions\|the prompt has a loop follow" test/scripts/build-loop-dispatch.bats`; `bats -f . test/skills/workflow-routers.bats`; `bats -f "Workflow file line" test/skills/review-fix-discipline.bats` (in A, then B) | A: 0, 0, 0; B: 1, 1, 1 | 04:22:48–04:23:05 | `S/{A,B}-*.bats.txt` |
| E2 | `bats -f 'allows the ready marker' test/scripts/build-loop-dispatch.bats` (A, B) | A 0; B 1 | 04:25:52 | `S/{A,B}-ready.txt` |
| E3 | Probe bats file using the suite's own fixtures; prints the `--start` and `--prompt` output (A) | test passed | 04:24:30 | `S/prompt--start.txt`, `S/prompt--prompt.txt`, `S/meta--*.txt` |
| E4 | `bash S/p.sh`: the path test's two regexes over 11 sample lines | completed | 04:24:26 | `S/p.out` |
| E5 | `bash S/r.sh S`: `rubric_parse` on the format example with and without the new line (A) | parser rc 0, 0 | 04:24:26 | `S/r.out`, `S/p1.txt`, `S/p2.txt` |
| E6 | `python3 count.py`: the research doc's script, extracted (S) | 0 | 04:23:06–04:23:48 | `S/count.out` |
| E7 | `python3 k.py`: that script's regexes over sample commands (S) | completed | 04:24:26 | `S/k.out` |
| E8 | `bash S/x.sh S`: stamps, and `git show`/`cat-file` of main's workflows from the real worktree | completed | 04:24:24 | `S/x.out` |
| E9 | `bash S/y.sh S`: prompt sizes and workflow link targets at main (A) | completed | 04:25:04 | `S/y.out` |

---

## Claim 1: "FP-226 … ref:docs/working/research-2026-12-23-review-briefs-installed-skills.md"

**Location:** `docs/failure-patterns.md:369`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the schema form, the next free number (last was FP-225, none on main) and word-for-word match with the draft; does not establish that the category choice is the best one.
**Legibility-target:** for-orchestrator-synthesis

The entry equals the "Draft entry" with `FP-NNN` replaced by `FP-226`. Its date, 2026-12-23, is the draft's. The schema at `docs/failure-patterns.md` calls that field "Date the pattern was recorded", and the branch's own override row 1255 discloses the difference.

**Evidence:** `docs/failure-patterns.md:368-369`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md:95-97`

---

## Claim 2: Override rows: "2.6 times its size of 2026-10-12"; "The two now differ on purpose"; pins and repeated setup; FP-226's symptom and date

**Location:** `docs/reviews/override-log.md:1255-1258`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the factual statements in the first four rows; does not establish the rows' rubric IDs (Claim 4) or whether each disposition is right.
**Legibility-target:** for-orchestrator-synthesis

- **Size:** the prompt text between the heredoc markers is 3022 bytes at 1904d0218 (2026-10-12), 7807 at 5f6bf457 and 7943 at HEAD. The ratios are 2.58 and 2.63.
- **Row 1257:** the code-review skill's fallback ends "and, in claude-workflows only, the checkout's" (`skills/code-review/SKILL.md:52`). The prompt says "never fall back to your worktree's copy" (`scripts/build-loop.sh:2480`).

**Evidence:** `S/y.out` (E9), `skills/code-review/SKILL.md:50-57`, `scripts/build-loop.sh:2480`

---

## Claim 3: "One hand-off sentence stands in nine router skills … `test/skills/workflow-routers.bats` holds the nine equal"

**Location:** `docs/reviews/override-log.md:1259`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the router body test asserts; does not establish that a drift in the unpinned words would matter.
**Legibility-target:** for-author

The test holds four fragments equal, not the whole sentence:
- the "Read and follow" lead
- the installed path
- the literal prefix `Never follow a same-named file`
- the new "or, except in a build loop, this repo's own file when working inside claude-workflows." clause (`test/skills/workflow-routers.bats:122`)

The rest can differ, and already does. `skills/divergent-design/SKILL.md:39-45` puts a description after "end to end —" and starts a new sentence, "Read the installed copy at …". The other eight say "end to end: the installed copy at".

Precise version: "holds the sentence's key phrases equal in all nine".

**Evidence:** `test/skills/workflow-routers.bats:104-130`, `skills/divergent-design/SKILL.md:39-45`, `skills/pr-prep/SKILL.md:19-22`

---

## Claim 4: The five rows' source references ("api-consistency 6 of pass 1; rubric C8", "TD1 … C10", and so on)

**Location:** `docs/reviews/override-log.md:1255-1259`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that review files for this branch exist by name; does not establish that the finding and row IDs match.
**Legibility-target:** for-orchestrator-synthesis

The shared rules forbid reading the earlier pass's rubric and reports. To verify, compare C8 and C10–C13 with the committed rubric.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-24-loops-follow-installed-workflows.md` (existence only)

---

## Claim 5: "How often it happened": the 104/19, 98/11, 74/8, 40/3 table

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:15-26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's output as of 2026-12-25 04:23 UTC over this container's transcripts, a time-varying input; does not establish that a read copy was followed (the doc says so) or that reads the script's patterns miss are few.
**Legibility-target:** for-orchestrator-synthesis

Running the script gave exactly the eight printed numbers. All 146 transcripts it counted open with a build-loop prompt. It also printed two rows the table leaves out: `branch-strategy.md` 1 checkout, `parallel-worktrees.md` 2 checkout.

**Evidence:** `S/count.out` (E6)

---

## Claim 6: "What exists": relative ready line, nine routers' old offer, no `review-fix-loop` router, links lead to installed files

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:10-13`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four bullets against main's text and the installed layout; does not establish that agents resolve relative links correctly.
**Legibility-target:** for-orchestrator-synthesis

- There are ten workflows, and one opts out: `router: "none — runs only inside pr-prep step 3…"` (`workflows/review-fix-loop.md:3`).
- `~/.claude/{workflows,skills,guides,patterns}` are sibling links into `/opt/claude-workflows`, so `../skills/…` stays installed (paraphrased — no quote available because the claim is about directory layout).

**Evidence:** `workflows/review-fix-loop.md:3`, `skills/code-review/SKILL.md:50-57`

---

## Claim 7: "Invariants": line order, router stub rules, "a rubric with and without it parses the same"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:28-32`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `rubric_parse` on the repo's format example with the new line under Scope; does not establish the same for every older rubric layout.
**Legibility-target:** for-orchestrator-synthesis

The parser's output was identical with and without the line. The order rule is the test's `grep -A 1 -F "pr-prep's failure-pattern advisory…"` (`test/scripts/build-loop-dispatch.bats:94`). The stub cap is `MAX_BODY_LINES=45`.

**Evidence:** `S/r.out` (E5), `test/scripts/build-loop-dispatch.bats:93-94`, `test/skills/workflow-routers.bats:25`

---

## Claim 8: "the default branch's copy at the commit it was dispatched from"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:50`; the same phrase is in commit 9bc367ce's message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which commit the fallback names on `--start` and `--prompt`; does not dispute that the branch cannot change it, which holds in both modes.
**Legibility-target:** for-author

On `--start` the two commits are the same. On `--prompt` they are not. The code sets `[[ "$MODE" == prompt ]] || tip="$MAIN_SHA"` (`scripts/build-loop.sh:2260`), and the prompt calls the tip, not `$MAIN_SHA`, "the commit you were dispatched at" (`:2490`).

In the probe's `--prompt` run the fallback named main's 90f0d8b7, while "the commit you were dispatched at" was the branch tip 4d52a897. The prompt line itself is correct, since it prints the full hash. Only the doc and the commit message are imprecise.

Precise version: "the default branch's copy, at its commit when the loop was dispatched".

**Evidence:** `scripts/build-loop.sh:2259-2260`, `scripts/build-loop.sh:2480`, `scripts/build-loop.sh:2490`, `S/prompt--prompt.txt`, `S/meta--prompt.txt` (E3)

---

## Claim 9: The other "Choices" and "Gotchas" (second line names the loop, subagents never see the prompt, the old rule can end at the branch's copy, H1 and H2 glosses)

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:38-51`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text facts; does not establish that a model reading a router reliably recognises itself as a build loop.
**Legibility-target:** for-orchestrator-synthesis

The prompt's second line starts "You are the build loop for $a" (`scripts/build-loop.sh:2477`). H1 and H2 say what the doc says they do (`docs/constraints.md:3`, `:6`).

**Evidence:** `scripts/build-loop.sh:2476-2477`, `docs/constraints.md:3-6`, `S/prompt--start.txt` (E3)

---

## Claim 10: Plan and "Failure modes": pins in three files that fail on the old text; five stale eval reports; "no enforcement file"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:53-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pins, stamp freshness and the hook's enforcement pattern; does not establish that no unpinned rewording could weaken the rule.
**Legibility-target:** for-orchestrator-synthesis

- **Pins:** see Claims 14, 17 and 20.
- **Stamps:** all five reports are fresh at HEAD. The same stamps read "changed since generation: skill" against main's skill text.
- **Enforcement files:** the pattern at `hooks/live-verify-gate.sh:119` does not name `build-loop.sh` or any skill.

**Evidence:** `S/x.out` (E8), `S/{A,B}-*.txt` (E1, E2), `hooks/live-verify-gate.sh:119`

---

## Claim 11: "No guide says which copy of a workflow a loop follows … so none changes. Decision-log row 66 … stays true."

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a keyword search of the places the doc lists, plus `skills/`, `workflows/`, `patterns/` and `docs/constraints.md`; does not establish absence under wording the search missed.
**Legibility-target:** for-orchestrator-synthesis

I found no document this change makes wrong (paraphrased — no quote available because the claim covers absence of text). The two nearest texts agree with it:
- `guides/skill-creation.md:89` says a router "hands off to `~/.claude/workflows/<name>.md`".
- `guides/parallel-sessions.md:28` names `~/.claude/workflows/`.

**Evidence:** `guides/skill-creation.md:89`, `guides/parallel-sessions.md:28`, `docs/decisions/log.md:89`

---

## Claim 12a: "The script prints the counts, then one line for each loop that read a checkout's copy…"; "does not count a loop's subagents"; "To file"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:84`, `:132`, `:134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output shape, the first-message filter and the prompt and skill text the "To file" note cites; does not establish that every way of reading a workflow is counted (Claim 12b).
**Legibility-target:** for-orchestrator-synthesis

The filter is `continue  # only a loop's own transcript, not a cycle's or a reviewer's` (`:101`). The output has that shape.

**Evidence:** `S/count.out` (E6), `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:95-127`

---

## Claim 12b: "a `Workflow file:` line in its rubric explains a fallback"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:131`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the prescribed fallback shows up in the script's list; does not establish how loops will word their commands.
**Legibility-target:** for-author

The line does explain a fallback, but the script never lists one made the way the prompt orders. `SHOW` matches only `cat|sed -n|head|tail|awk` (`:91`). In the probe `git show abc123:workflows/pr-prep.md`, alone or piped to `head`, matched nothing. So a listed checkout read is not a prescribed `git show` fallback, and fallbacks have to be found from the rubric or research doc line.

A side effect of the same patterns: `cd ~/.claude && cat workflows/pr-prep.md` yields the bare path, which `kind()` labels "checkout".

Precise version: "the script does not see a `git show` fallback; look for the `Workflow file:` line instead".

**Evidence:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:90-93`, `:114-120`, `S/k.out` (E7)

---

## Claim 13: "The line above "Run research-plan-implement" does the same for the workflow files"

**Location:** `scripts/build-loop.sh:2468-2470`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers position and "names the installed one, not the worktree's"; does not establish an identical missing-file rule, which differs on purpose.
**Legibility-target:** for-orchestrator-synthesis

The line is at `:2480`, directly above `:2481`, and prints there in both modes.

**Evidence:** `scripts/build-loop.sh:2468-2481`, `S/prompt--start.txt`, `S/prompt--prompt.txt` (E3)

---

## Claim 14: The new prompt line, including "git show $MAIN_SHA:workflows/NAME.md", and the ready line

**Location:** `scripts/build-loop.sh:2480`, `:2492`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers hash expansion, that the command works in a loop's worktree, that linked files exist at that commit, and agreement with nearby lines; does not establish that a loop obeys it, or the case below.
**Legibility-target:** for-orchestrator-synthesis

- **Hash:** `$MAIN_SHA` printed as main's full 40-character hash on `--start` and `--prompt`. It comes from `git rev-parse --verify --quiet "$sha^{commit}"` on the default branch (`scripts/lib/dev-cycle-read.sh:586`). A commit hash names fixed content, so the branch cannot change it.
- **Command:** `git show` of main's commit worked from the real worktree. All ten workflows exist there, and every relative link in them resolves at that commit.
- **Stop form:** `"handoff: stopped: REASON"` matches `:2494`. That bullet's own list of stop conditions does not include this new one. The merge-conflict and 30-minute stops (`:2495`, `:2496`) are likewise stated only where they arise.
- **Caveat:** the line also covers "the skill, guide and pattern files those workflows link", but its missing-file rule speaks only of a missing workflow file. For a missing code-review skill, `:2482` still sends the loop to the "No installed copy" rule, which can end at the checkout. The research doc says so at `:134`.

**Evidence:** `scripts/build-loop.sh:2476-2496`, `scripts/lib/dev-cycle-read.sh:576-598`, `S/prompt--start.txt`, `S/prompt--prompt.txt` (E3), `S/x.out` (E8), `S/y.out` (E9)

---

## Claim 15: "or, except in a build loop, this repo's own file when working inside claude-workflows"

**Location:** `skills/pr-prep/SKILL.md:20-21` and the eight other routers
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that all nine carry the clause and agree with the prompt, and that a person's session keeps the offer; does not establish the reading by a loop's subagent, which the prompt line handles.
**Legibility-target:** for-orchestrator-synthesis

The router test passes for all nine at HEAD.

**Evidence:** `S/A-workflow-routers.bats.txt` (E1), `skills/pr-prep/SKILL.md:19-22`, `skills/divergent-design/SKILL.md:39-45`

---

## Claim 16: "So does a build loop's `Workflow file: ...` line, after any `Skill file:` line, when its prompt calls for one."

**Location:** `skills/code-review/references/rubric.md:67`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the prompt's "under its Scope line after any "Skill file:" line"; does not establish an order between this line and a `Fix-commit drift check:` line, which neither text gives.
**Legibility-target:** for-orchestrator-synthesis

"There" refers to "directly under the template's `**Scope:**` line" (`:62-63`), the place the prompt names.

**Evidence:** `skills/code-review/references/rubric.md:61-67`, `scripts/build-loop.sh:2480`

---

## Claim 17: The dispatch test's name and "One line, directly above the first line that sends the loop to a workflow"

**Location:** `test/scripts/build-loop-dispatch.bats:134`, `:141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this test and the changed ready-line test (`:123-132`), each on `--start` and `--prompt`; does not establish anything about loop behavior.
**Legibility-target:** for-orchestrator-synthesis

Both tests pass on the branch's text and fail on main's. The ready-line failure shows the old `workflows/review-fix-loop.md`.

**Evidence:** `S/{A,B}-build-loop-dispatch.bats.txt` (E1), `S/{A,B}-ready.txt` (E2)

---

## Claim 18: "This catches a bare, ./ or worktree path; not a name with _ or in a subfolder, nor a second path joined to a good one with no space."

**Location:** `test/scripts/build-loop-dispatch.bats:150-151`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each case the comment names; does not establish that the list of blind spots is complete (a path without `.md` is also unseen, by the pattern).
**Legibility-target:** for-orchestrator-synthesis

- **Caught:** bare, `./`, absolute worktree, backticked, parenthesised and `HEAD:` paths.
- **Not seen:** `pr_prep.md` and `workflows/sub/…`.
- **Passes unnoticed:** `~/.claude/workflows/a.md,workflows/b.md`.

All as the comment says.

**Evidence:** `S/p.out` (E4), `test/scripts/build-loop-dispatch.bats:150-154`

---

## Claim 19: "the rubric format places the build loop's Workflow file line"

**Location:** `test/skills/review-fix-discipline.bats:164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pinned sentence, passing on the branch and failing on main's text; does not establish its position within the file.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `S/{A,B}-review-fix-discipline.bats.txt` (E1)

---

## Claim 20: "The repo's own file is for a person's session … Line breaks folded, since the sentence wraps."

**Location:** `test/skills/workflow-routers.bats:118-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment and the assertion, which fails on main's routers and passes on the branch's; does not establish the equality Claim 3 discusses.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `S/{A,B}-workflow-routers.bats.txt` (E1)

---

## Claim 21: Commit 5f6bf457: "Size: 71 code lines against main"

**Location:** commit message 5f6bf457
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the size line only; the message's other statements check out (both changed tests and the new one fail on the old text; only prompt text and comment changed in `build-loop.sh`; FP-226 is the draft).
**Legibility-target:** for-author

Step 1a's command gives 73 for that commit. The next commit already corrects it: "The previous commit's message says 71 code lines; the count was 73." No further action is needed, since the branch only adds commits.

**Evidence:** `/home/node/.claude/workflows/pr-prep.md:91`, commit message 9bc367ce

---

## Claim 22: Commit 9bc367ce's message (size 83, correction to 73, what each fix does, five reports regenerated "one run each")

**Location:** commit message 9bc367ce
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every bullet and both numbers, except the "commit it was dispatched from" phrase (Claim 8); does not establish that no eval run was discarded, only that each stored transcript holds one session.
**Legibility-target:** for-orchestrator-synthesis

- **Sizes:** step 1a's command gives 83 at HEAD and 73 at 5f6bf457.
- **First wording:** it did send the loop to the "No installed copy" rule and allowed a path "in your worktree".
- **`build-loop.sh`:** this commit changes one line there, prompt text only.
- **Reports:** the five stamps are fresh.

**Evidence:** `S/x.out` (E8), `scripts/build-loop.sh:2480`, `docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md` (acceptance criterion 3)

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`docs/reviews/override-log.md:1259`): the router test holds the sentence's key phrases equal, not the whole sentence; divergent-design's differs.
- **Claim 8** (`docs/working/research-2026-12-24-loops-follow-installed-workflows.md:50`, and commit 9bc367ce's message): on a re-dispatch the fallback is main's commit at that time, not the branch tip the prompt calls "the commit you were dispatched at".
- **Claim 12b** (`docs/working/research-2026-12-24-loops-follow-installed-workflows.md:131`): the check script does not see a `git show` fallback, so say to look for the `Workflow file:` line directly.
- **Claim 21** (commit 5f6bf457): 71 should be 73; already corrected in 9bc367ce.

### Unverifiable
- **Claim 4** (`docs/reviews/override-log.md:1255-1259`): compare the cited finding and rubric IDs with the pass-1 rubric, which this review may not read.

No fabricated symbol, option or behavior was found, so nothing qualifies for `docs/reviews/hallucination-patterns.md`. No claim matched a logged pattern.

## Goal-Alignment Note

- **Success criterion:** a returned report in the code-fact-check skill's format, every claim with a verdict, confidence, evidence with path:line, and a Legibility-target.
- **Answered:** all seven items of the fact-check brief. The pinned tests were run on both the branch's and main's text. The printed prompt was checked in both dispatch modes.
- **Out of scope:** the generated eval prose, the earlier pass's reports and `self-eval-workflow-routers.md` (not read). Full test suites and `scripts/confine-tests.sh --probe` were not run. Whether a live loop obeys the new wording cannot be known before the release.
- **Escalate:** nothing blocking. One item for the synthesis to weigh: the new line's missing-file rule covers workflow files only, so a missing skill file can still lead to the branch's copy (Claim 14 caveat). The research doc already lists this as follow-up work.
- **Repo state:** the worktree is clean at 9bc367ce, and all probes have ended.
