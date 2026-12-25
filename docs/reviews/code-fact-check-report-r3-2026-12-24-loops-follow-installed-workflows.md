Commit: 9bc367ce

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loops-follow-installed-workflows (branch fix/loops-follow-installed-workflows)
**Scope:** `git diff main...HEAD` (merge base 8e7cbff8). Left out: generated eval prose, and the earlier-pass review files shared.md bars.
**Checked:** 2026-12-24 (runs at 2026-12-25T04:27Z to 04:31Z)
**Total claims checked:** 35 (counting sub-claims)
**Summary:** 26 verified, 4 mostly accurate, 1 stale, 1 incorrect, 3 unverifiable

No claim is wrong in the shipped prompt, the routers, rubric.md or the tests. All the for-author items are in the research doc, the FP entry's date and the commit messages. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`, and none qualifies as a new one.

**Provenance for executed claims.** cwd is the worktree unless noted. `$S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loops-follow-installed-workflows/fc2-r3`.

| Log | Command | Time (UTC) | Exit |
|---|---|---|---|
| `$S/count.out` | `timeout 110 bash $S/count.sh` (the research doc's own script, extracted unchanged) | 04:27:56 | 0 |
| `$S/old.out` | `timeout 500 bash $S/old.sh $S $PWD` (main's tree with the branch's three test files, then the branch's tree; both from `git archive`) | 04:28:39 | old text: bats exits 1, 1, 1; branch: 0, 0 |
| `$S/head.out` | `timeout 100 bats -f 'follow the installed workflows\|allows the ready marker' test/scripts/build-loop-dispatch.bats`, in `$S/head` | 04:30 | 0 |
| `$S/r.out` | `timeout 110 bash $S/r.sh $S` (prompt sizes, eval stamps, synthetic transcripts) | 04:29:52 | 0 |
| `$S/size.out`, `$S/q.out` | `bash $S/size.sh`; `bash $S/q.sh $S` (`git show`, path-regex probes, `rubric_parse`) | 04:30:07 | 0, 0 |

---

## Claim 1a: "**FP-226** 2026-12-23 symptom:... cause:boundary-too-wide fix:fix-the-path ref:..." (number, form, text)

**Location:** `docs/failure-patterns.md:369`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number, field form, vocabulary and match to the draft; does not establish that the category is the best fit.
**Legibility-target:** for-orchestrator-synthesis

Main ends at FP-225, including its current tip a9a6ebb9. The text equals the draft with the number filled in. Both category words are in the vocabulary tables (`:64`, `:97`), and the ref file exists. (paraphrased — no quote available because this compares whole lines across files)

**Evidence:** `docs/failure-patterns.md:64`, `docs/failure-patterns.md:97`, `docs/failure-patterns.md:369`, `docs/working/research-2026-12-23-review-briefs-installed-skills.md:97`

---

## Claim 1b: the entry's date, "2026-12-23"

**Location:** `docs/failure-patterns.md:369`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the date against the file's own schema; does not establish which date the brief's author wanted.
**Legibility-target:** for-author

The schema defines the field as "Date the pattern was recorded." The entry was committed on 2026-12-24 (5f6bf457), and 2026-12-23 is the draft's date. Precise version: 2026-12-24. The branch already discloses this and closes it as Won't-Fix (`docs/reviews/override-log.md:1255`), because the brief orders the entry as drafted.

**Evidence:** `docs/failure-patterns.md` (Schema table, `YYYY-MM-DD` row), `docs/failure-patterns.md:369`

---

## Claim 2: "FP-226's symptom never says "workflow" and its date is the draft's ... The brief orders the entry as drafted"

**Location:** `docs/reviews/override-log.md:1255`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the facts about the entry and the brief; does not establish the "api-consistency 6 / rubric C8" pointers, whose files I was told not to read (the same limit applies to Claims 3 to 6).
**Legibility-target:** for-orchestrator-synthesis

Brief criterion 6 reads "gets the entry drafted in ... ("Draft entry"), under the next free number". The symptom says "skill-files".

**Evidence:** `docs/failure-patterns.md:369`, `docs/working/briefs/2026-12-24-loops-follow-installed-workflows.md`

---

## Claim 3: "The build loop's prompt grows with each fix, 2.6 times its size of 2026-10-12"

**Location:** `docs/reviews/override-log.md:1256`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the source size of the prompt's heredoc text (3022 to 7943 bytes, 2.63 times); does not establish the printed size, or that every fix grew it.
**Legibility-target:** for-orchestrator-synthesis

Counting the whole function instead gives 3175 to 8096 bytes, 2.55 times. Confidence is medium because the row does not name its measure.

**Evidence:** `$S/r.out`, `$S/p.out`, `scripts/build-loop.sh:2473`

---

## Claim 4: "The two now differ on purpose: a loop's workflow comes from the default branch's commit, never the checkout."

**Location:** `docs/reviews/override-log.md:1257`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two texts; does not establish that a loop obeys them.
**Legibility-target:** for-orchestrator-synthesis

The skill's rule ends "in claude-workflows only, the checkout's" (`skills/code-review/SKILL.md:52`). The prompt says "never fall back to your worktree's copy: in claude-workflows, follow the default branch's" (`scripts/build-loop.sh:2480`).

**Evidence:** `skills/code-review/SKILL.md:50-57`, `scripts/build-loop.sh:2480`

---

## Claim 5: "The loop prompt's tests pin whole sentences and repeat the `--start`/`--prompt` setup ... The brief asks for pins on the text"

**Location:** `docs/reviews/override-log.md:1258`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the test shape and brief criterion 5; does not establish that every dropped rule in the prompt has a pin.
**Legibility-target:** for-orchestrator-synthesis

The `for c in --start --prompt` block recurs in five tests of the file. Criterion 5 begins "Tests pin the prompt's text".

**Evidence:** `test/scripts/build-loop-dispatch.bats:63-156`

---

## Claim 6: "`test/skills/workflow-routers.bats` holds the nine equal"

**Location:** `docs/reviews/override-log.md:1259`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed-path and "except in a build loop" sentence, pinned per router with only the name varying; does not establish equality of the rest of the paragraph (divergent-design's lead-in differs).
**Legibility-target:** for-orchestrator-synthesis

On main's text the test names all nine routers as failing. On the branch it passes.

**Evidence:** `test/skills/workflow-routers.bats:103-129`, `$S/old.out`

---

## Claim 7: "`loop_prompt` ... sends a loop to `research-plan-implement`, `pr-prep` and divergent design by name, and its `handoff: ready` line named `workflows/review-fix-loop.md` by a relative path ... so that path is the branch's file"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the prompt on main and at HEAD; does not establish which file a given loop opened.
**Legibility-target:** for-orchestrator-synthesis

Main's printed prompt has "exit conditions in workflows/review-fix-loop.md", and line 2 says "start every command with "cd $DIR &&"".

**Evidence:** `scripts/build-loop.sh:2477`, `scripts/build-loop.sh:2481`, `scripts/build-loop.sh:2488`, `$S/old.out`

---

## Claim 8: "Nine router skills each say to read `~/.claude/workflows/NAME.md`, "or this repo's own file when working inside claude-workflows"."

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:11`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted wording at HEAD; the count of nine and the "`review-fix-loop` has no router" part are right.
**Legibility-target:** for-author

This was true on main. At HEAD the routers read "or, except in a build loop, this repo's own file when working inside claude-workflows" (`skills/divergent-design/SKILL.md:43`). The line above it already uses the past tense for the old ready line, so "said" would fix this one. The impact is small.

**Evidence:** `skills/divergent-design/SKILL.md:42-43`, `skills/pr-prep/SKILL.md:19-21`

---

## Claim 9: "Workflow files link each other, and skill, guide and pattern files, by relative path. From an installed file those links lead to installed files."

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:12`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers workflow, skill, guide and pattern links; does not cover the few `../docs/...` links, which have no installed target.
**Legibility-target:** for-orchestrator-synthesis

The links have forms such as `../patterns/orchestrated-review.md`. `workflows`, `skills`, `guides` and `patterns` are all installed side by side under `/opt/claude-workflows`; no `docs` folder is. (paraphrased — no quote available because this is directory layout)

**Evidence:** `$S/q.out` (link list)

---

## Claim 10: the code-review skill's "No installed copy" rule "can end at the checkout's copy" in claude-workflows; the prompt's missing-skill sentence can too, "with a line that says so"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:13`, `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rule's text; does not establish how often it is reached.
**Legibility-target:** for-orchestrator-synthesis

The rule's last choice is "in claude-workflows only, the checkout's", and it requires a `Skill file:` line ending "; the branch could have edited it".

**Evidence:** `skills/code-review/SKILL.md:50-57`, `scripts/build-loop.sh:2482`

---

## Claim 11: the count table (104/19, 98/11, 74/8, 40/3), "Counted with the script under "For the dev cycle""

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:17-24`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's output today, a rolling 30-day window that will drift; does not establish the true number of reads (see Claim 20b).
**Legibility-target:** for-orchestrator-synthesis

My run gave exactly these eight numbers. It also printed `branch-strategy.md` 1 and `parallel-worktrees.md` 2, both checkout, which the table leaves out.

**Evidence:** `$S/count.out`

---

## Claim 12: the three "Invariants" (review line's place; routers' pins; "a rubric with and without it parses the same")

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:30-32`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two tests and `rubric_parse` on one real rubric with the line under its Scope line; does not establish other placements, such as inside a table.
**Legibility-target:** for-orchestrator-synthesis

The tests pass at HEAD. `rubric_parse` output was byte-identical with and without the line (15 records).

**Evidence:** `test/scripts/build-loop-dispatch.bats:87-104`, `test/skills/workflow-routers.bats:103-129`, `scripts/lib/rubric-check.sh`, `$S/q.out`

---

## Claim 13: Prior art and Gotchas (earlier units 20fe7a97 and 528c71bc; FP-226 is for the first unit's fault; new prompt line needs the cycle's build-loop.sh; H1's gloss)

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:36-43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commits, the grep line's form and H1's text; does not establish release timing.
**Legibility-target:** for-orchestrator-synthesis

Both commits exist with matching subjects. H1 says code that "gates, reviews or bounds a change runs from a copy that change cannot edit", and the doc's gloss is a fair shortening. The `Failure-pattern grep: FP-226` line has the form the gate looks for.

**Evidence:** `$S/r.out`, `docs/constraints.md` (H1), `scripts/build-loop.sh:1846`

---

## Claim 14: "the second line of a loop's prompt calls it "the build loop for" its brief"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed prompt; does not establish that a model always applies the exception.
**Legibility-target:** for-orchestrator-synthesis

The second printed line starts "You are the build loop for docs/working/briefs/2026-10-01-x.md".

**Evidence:** `scripts/build-loop.sh:2477`, `$S/old.out`

---

## Claim 15: "**Subagents:** they never see the loop's prompt"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:49`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the repo can show; whether a loop can start a `fork` agent is Claude Code behavior outside it.
**Legibility-target:** for-orchestrator-synthesis

This holds for ordinary fresh subagents. The Agent tool's description also offers a `fork` type that inherits the full conversation, so "never" is too strong if loops can use it. The conclusion (tell each subagent) is safe either way. Verifying it needs a live loop.

**Evidence:** no in-repo source (paraphrased — no quote available because the source is the harness's tool description)

---

## Claim 16: "in claude-workflows the loop follows the default branch's copy at the commit it was dispatched from, which its branch cannot change"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:50` (same phrase in commit 9bc367ce)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which commit is named and that the branch cannot alter it; does not establish that the default branch's copy equals the last release.
**Legibility-target:** for-author

The commit is right and fixed. The phrase is ambiguous for a re-dispatch: the prompt calls the branch tip `$5` "the commit you were dispatched at" (`scripts/build-loop.sh:2490`), and under `--prompt` that is not `$MAIN_SHA`:

```bash
# scripts/build-loop.sh:2260
[[ "$MODE" == prompt ]] || tip="$MAIN_SHA"
```
(excerpt is one line of `dispatch()`, which continues to its `loop_prompt` call — read)

Precise version: "the default branch's commit at the time of the dispatch". The prompt itself prints the hash, so loops are not misled.

**Evidence:** `scripts/build-loop.sh:2254-2297`, `scripts/build-loop.sh:2480`, `scripts/build-loop.sh:2490`, `$S/head.out`

---

## Claim 17: Plan steps 1 to 3 (pins in three test files "fail on the old text"; "The router change makes the five stored divergent-design eval reports stale")

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:55-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four changed or new cases on main's text, and the five workflow-arm stamps; does not cover the five `no-workflow` arm stamps, which still carry main's skill hash and were not regenerated.
**Legibility-target:** for-orchestrator-synthesis

On main's text the ready-line, new-prompt-line, router and rubric cases all fail, each for the intended reason. All pass on the branch. Main's stamps hold skill hash `61ef506e…` and the branch's skill hashes to `f9ad16e6…`; `check_report_stamp` passes for all five at HEAD.

**Evidence:** `$S/old.out`, `$S/head.out`, `$S/r.out`, `test/skills/runner-contract.bash` (`check_report_stamp`)

---

## Claim 18a: "Failure modes considered" (what each pin catches) and "`/pre-mortem` ...: not triggered (... no enforcement file ...)"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pins and the workflow's definition of an enforcement file; does not mean `scripts/build-loop.sh` is ordinary code, since it is in `GATE_CODE`.
**Legibility-target:** for-orchestrator-synthesis

The `enforcement` and `host_tools` patterns match only `devcontainer-config/` files and `scripts/cc-mod-check.sh`. The unit is 83 lines, under the 500-line trigger.

**Evidence:** `hooks/live-verify-gate.sh:119`, `hooks/live-verify-gate.sh:127`, `workflows/research-plan-implement.md:233-235`, `$S/q.out`

---

## Claim 18b: "`/architecture-review`: not triggered (... no module boundary)"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:60`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the trigger's wording; does not judge whether such a review would help.
**Legibility-target:** for-orchestrator-synthesis

The workflow triggers on a file count by module, not on a boundary change: files that span "**≥2 modules** (top-level directories under `src/`, `lib/`, `workflows/`, or the project's equivalent package roots)". The plan touches `scripts/`, `skills/`, `test/` and `docs/`. Whether those are "equivalent package roots" is not defined, so a strict reading could fire it. Settling it needs the project's own definition.

**Evidence:** `workflows/research-plan-implement.md:237`

---

## Claim 19: "No guide says which copy of a workflow a loop follows ... so none changes. Decision-log row 66 ... stays true."

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed places plus `patterns/`, `workflows/` and `skills/dev-cycle/`; does not cover historical `docs/working/` records.
**Legibility-target:** for-orchestrator-synthesis

I found no doc the change makes wrong. The nearest text is `workflows/review-fix-loop.md:177` ("**Which copy runs.** The installed script, in claude-workflows too"), which agrees with the change. Row 66 says each router "names the installed copy" and forbids another project's file, and both still hold. (paraphrased — no quote available because the claim covers absence of matches)

**Evidence:** `workflows/review-fix-loop.md:177`, `docs/decisions/log.md:89`, `$S/p.out`

---

## Claim 20a: "The script prints the counts, then one line for each loop that read a checkout's copy: when it started, which files, and its transcript" and "does not count a loop's subagents"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:80`, `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output format and the first-message filter; does not establish that every read is seen (Claim 20b).
**Legibility-target:** for-orchestrator-synthesis

It ran in 17 s, exit 0. A synthetic reviewer transcript was skipped.

**Evidence:** `$S/count.out`, `$S/r.out`

---

## Claim 20b: "a `Workflow file:` line in its rubric explains a fallback" and "**It worked** if every other loop read only installed workflow files"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:131-132`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which reads the script can see; does not question the criterion itself.
**Legibility-target:** for-author

The script counts only the Read tool and `cat`, `sed -n`, `head`, `tail` or `awk` with the path in the same command segment:

```python
SHOW = re.compile(r"\b(?:cat|sed -n|head|tail|awk)\b[^|;&\n]*")
```
(quoted from the script block in the research doc; the rest of the script — read)

- **Fallbacks never appear.** The fallback the prompt orders, `git show SHA:workflows/NAME.md`, was not listed in my synthetic run, with or without `| head`. So there is nothing for the rubric line to explain. To find fallbacks, search rubrics or research docs for `Workflow file:`.
- **A clean result is not proof.** `rg -n . workflows/NAME.md` in a worktree was not counted either.
- **One false hit.** A path such as `.../2026-12-24-loops-follow-installed-workflows/shared.md` counts as a checkout copy of `shared.md`, because the folder name ends in "workflows".

Precise version: "the script sees Read and cat-like reads only; a `git show` fallback is not listed".

**Evidence:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:82-129`, `$S/r.out`

---

## Claim 21: "The line above "Run research-plan-implement" does the same for the workflow files"

**Location:** `scripts/build-loop.sh:2468-2470`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line's position and that it names installed copies; does not establish loop behavior.
**Legibility-target:** for-orchestrator-synthesis

The new line is `:2480` and "Run research-plan-implement" is `:2481`. The new test pins that adjacency with `grep -B 1`.

**Evidence:** `scripts/build-loop.sh:2468-2470`, `scripts/build-loop.sh:2480-2481`, `$S/head.out`

---

## Claim 22: "follow the default branch's ("git show $MAIN_SHA:workflows/NAME.md", and the files it links from the same commit)"

**Location:** `scripts/build-loop.sh:2480`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command, the SHA's expansion in both modes and its immutability; does not establish that a loop turns relative links into repo-root paths correctly.
**Legibility-target:** for-orchestrator-synthesis

- `git show SHA:workflows/pr-prep.md` works in the worktree and from a subfolder, and so do skill, guide and pattern paths at that commit.
- `$MAIN_SHA` is the full hash from `git show-ref --verify --hash "refs/heads/$c"`. The test finds it on `--start` and on `--prompt`, where the branch tip differs.
- A commit hash is content-addressed, so the branch cannot change what it names.

**Evidence:** `scripts/lib/dev-cycle-read.sh:575-598`, `scripts/build-loop.sh:2254-2297`, `$S/q.out`, `$S/head.out`

---

## Claim 23: the new line's agreement with the rest of the prompt ("handoff: stopped: REASON", the `Skill file:` line, the ready line)

**Location:** `scripts/build-loop.sh:2480`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the marker form, line order and paths; does not establish that a loop reads the two missing-file rules as intended.
**Legibility-target:** for-orchestrator-synthesis

The stop form is the one at `:2494`, and the ready line names the same installed path. Two caveats:

- **Skill files have two rules.** This line says it "holds ... for the skill, guide and pattern files those workflows link", and `pr-prep.md` links the code-review skill. Two lines later, a missing code-review skill follows the "No installed copy" rule, which can end at the checkout's copy. The strict fallback speaks only of "an installed workflow file", so this is a tension, not a contradiction. The research doc notes it (`:134`).
- **The stop bullet's list is not complete.** "on a stop condition: adding a dependency, ..." does not list this stop. The wait-limit and merge-conflict stops are not listed there either.

**Evidence:** `scripts/build-loop.sh:2480-2482`, `scripts/build-loop.sh:2492-2497`

---

## Claim 24: "So does a build loop's `Workflow file: ...` line, after any `Skill file:` line, when its prompt calls for one."

**Location:** `skills/code-review/references/rubric.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the prompt; does not fix an order between this line and a `Fix-commit drift check:` line, which has the same "after any `Skill file:` line" place.
**Legibility-target:** for-orchestrator-synthesis

The prompt says "in your rubric, under its Scope line after any "Skill file:" line" (`scripts/build-loop.sh:2480`).

**Evidence:** `skills/code-review/references/rubric.md:61-67`, `scripts/build-loop.sh:2480`

---

## Claim 25: the nine routers: "the installed copy at `~/.claude/workflows/NAME.md`, or, except in a build loop, this repo's own file when working inside claude-workflows"

**Location:** `skills/pr-prep/SKILL.md:19-21` (and eight more)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers presence, matching names and agreement with the prompt; does not establish what a loop's subagent does with it unless the loop passes the rule on.
**Legibility-target:** for-orchestrator-synthesis

All nine carry the sentence with their own name, and a person's session keeps the offer.

**Evidence:** `skills/*/SKILL.md` (nine routers), `test/skills/workflow-routers.bats:103-129`, `$S/old.out`

---

## Claim 26: test name "... follow the installed workflows, edit its worktree's copy only as its work, and say so when one is missing, on --start and on --prompt", and "One line, directly above the first line that sends the loop to a workflow."

**Location:** `test/scripts/build-loop-dispatch.bats:134-150`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test asserts in both modes; it pins prompt text, not loop behavior.
**Legibility-target:** for-orchestrator-synthesis

The five pinned fragments cover the whole line apart from the joining " and ". The test passes on the branch and fails on main's text.

**Evidence:** `test/scripts/build-loop-dispatch.bats:134-157`, `$S/head.out`, `$S/old.out`

---

## Claim 27: "This catches a bare, ./ or worktree path; not a name with _ or in a subfolder, nor a second path joined to a good one with no space."

**Location:** `test/scripts/build-loop-dispatch.bats:151-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every case the comment names; does not establish that its list of blind spots is complete.
**Legibility-target:** for-orchestrator-synthesis

I ran the test's two patterns on 14 strings. Bare, `./`, quoted, parenthesised, backticked, absolute worktree, `$DIR/` and `HEAD:` paths are caught. The three blind spots pass, as stated. One more passes that the comment does not name: `workflows//x.md` (the sibling skills test names its own `//` case).

**Evidence:** `test/scripts/build-loop-dispatch.bats:153-155`, `$S/q.out`

---

## Claim 28: test comments and names in the other two files ("a build loop's branch could have edited it"; "Line breaks folded, since the sentence wraps"; "the rubric format places the build loop's Workflow file line")

**Location:** `test/skills/workflow-routers.bats:118-123`, `test/skills/review-fix-discipline.bats:164-167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what both cases assert; does not establish anything beyond the pinned wording.
**Legibility-target:** for-orchestrator-synthesis

Both cases fail on main's text and pass on the branch. The sentence does wrap in the router files.

**Evidence:** `test/skills/workflow-routers.bats:118-123`, `test/skills/review-fix-discipline.bats:164-167`, `$S/old.out`

---

## Claim 29a: commit 5f6bf457: "Size: 71 code lines against main"

**Location:** commit 5f6bf457 (message)
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count by pr-prep step 1a's command; both numbers are far below the 400-line cap.
**Legibility-target:** for-author

The command gives 73. The next commit already corrects it ("The previous commit's message says 71 code lines; the count was 73"), and history is not rewritten here, so no action remains.

**Evidence:** `$S/size.out`, `/home/node/.claude/workflows/pr-prep.md` (step 1a)

---

## Claim 29b: commit 5f6bf457, the rest ("only the prompt's text and its comment change"; "Both changed tests and the new one fail on the old text"; "FP-226 is the entry drafted in the first unit's research doc")

**Location:** commit 5f6bf457 (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff and the tests in their HEAD form on main's text; I did not run this commit's own earlier version of the tests.
**Legibility-target:** for-orchestrator-synthesis

The `build-loop.sh` diff is two prompt lines and the comment above the function. Failures on the old text are in Claim 17.

**Evidence:** `scripts/build-loop.sh:2468-2492`, `$S/old.out`

---

## Claim 30a: commit 9bc367ce: "Size: 83 code lines against main"; "the count was 73"; "only the prompt's text changes"; "The first wording could end at the branch's copy"; five stamps stale; path-test comment; rubric line and its test

**Location:** commit 9bc367ce (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these statements; "at the commit it was dispatched from" is judged in Claim 16.
**Legibility-target:** for-orchestrator-synthesis

The counts are 83 and 73. The commit changes one prompt line in `build-loop.sh`. The first wording sent a loop to the "No installed copy" rule, which can end at the checkout.

**Evidence:** `$S/size.out`, `$S/r.out`, `scripts/build-loop.sh:2480`, `skills/code-review/SKILL.md:50-57`

---

## Claim 30b: commit 9bc367ce: "Fixes from review pass 1 (...)" and "generated again with test/skills/generate-reports.bash, one run each"

**Location:** commit 9bc367ce (message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the tree can show: the cited rubric file is in the diff, and the five stamps match current inputs; does not establish the pass's findings or the number of runs.
**Legibility-target:** for-orchestrator-synthesis

I was told not to read that rubric, and the tree does not record how many times the generator ran. The orchestrator can check the first part; the second needs the loop's transcript.

**Evidence:** `test/skills/divergent-design/output/`, `$S/r.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 29a** (commit 5f6bf457): says 71 code lines, the count is 73. Already corrected in 9bc367ce; nothing left to do.

### Stale
- **Claim 8** (`docs/working/research-2026-12-24-loops-follow-installed-workflows.md:11`): quotes the routers' old wording in the present tense; "said" fixes it.

### Mostly Accurate
- **Claim 1b** (`docs/failure-patterns.md:369`): the date is the draft's, not the recording date the schema asks for. Already waived in the override log.
- **Claim 16** (`docs/working/research-2026-12-24-loops-follow-installed-workflows.md:50`, and commit 9bc367ce): "the commit it was dispatched from" should say the default branch's commit at dispatch time, since the prompt uses "dispatched at" for the branch tip.
- **Claim 20b** (`docs/working/research-2026-12-24-loops-follow-installed-workflows.md:131-132`): the check script cannot see a `git show` fallback or an `rg` read, so a fallback is never listed and a clean result is not full proof.

(The summary's fourth "mostly accurate" is Claim 16's second location, the commit message; it is one fix.)

### Unverifiable
- **Claim 15** (`docs/working/research-2026-12-24-loops-follow-installed-workflows.md:49`): needs a live check of whether a loop can start a fork.
- **Claim 18b** (`docs/working/research-2026-12-24-loops-follow-installed-workflows.md:60`): needs a definition of "module" for this repo; the stated trigger is two or more modules, not a boundary change.
- **Claim 30b** (commit 9bc367ce): needs the barred rubric and the loop's transcript.

## Goal-Alignment Note

- **Success criterion:** a returned report in the code-fact-check skill's format, every claim with a verdict, confidence, evidence with path:line, and a Legibility-target.
- **Answered:** all seven items of the fact-check brief. The pinned tests fail on main's text and pass on the branch's, both sizes were recounted, the research counts were reproduced exactly, and no guide is made wrong by the change.
- **Out of scope:** the generated eval prose, the earlier pass's review files, whether loops obey the prompt, and full test suites. I ran only the filtered cases in the log table, plus the whole of `workflow-routers.bats` and `divergent-design-router.bats`.
- **Escalate:** nothing blocks the merge on factual grounds. Two points for the critics or the synthesis: the prompt's two missing-file rules for skill files (Claim 23), and the literal reading of the `/architecture-review` trigger (Claim 18b).
- **Process notes:** a guard hook refused one Bash heredoc of mine that named a policy file. I followed its stated route (a script written with the Write tool, reads only) and dropped the policy-file part. Nothing was written in the repo, and no probe of mine is still running.
