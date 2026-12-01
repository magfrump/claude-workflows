# Research: build loops run the code-review skill on every review pass

- **Goal**: A build loop's review-fix loop runs the code-review skill (`/code-review`) for every review pass, with `--loop-pass` on every pass but the final confirming one, and each rubric says how many fact-check runs each pass made, on one fixed line that the merge-time rubric check prints, and the dev cycle quotes where it records the merge, or that the check reports missing.
- **Problem framing**: Nothing a build loop is told names the skill, so loops reviewed each pass with one hand-briefed reviewer and nobody saw it at merge time. Considered and discarded: "the skill's own text is unclear about the run counts" (the prior research, `docs/working/research-2026-11-25-fact-check-policy-practice.md` section 1, found the skill, decision 031 and decision-log row 63 agree; the gap is that the loop's instructions and pr-prep step 3a do not send a loop to the skill with the flag).
- **Project state**: one sentence in the loop prompt, one bullet in pr-prep, one line in the rubric format and its reader in the advisory rubric check · the first of the two roadmap items the owner's answer Q-384 [1] started (the other is the five re-review loops) · not blocked (cite: docs/working/briefs/2026-11-26-code-review-every-pass.md)
- **Task status**: complete (built; three review passes, the last the confirming one; see "Review record"). A second dispatch merged the default branch in and reviewed the result; see "Dispatch 2"

Words used here. A **pass** is one review round over the branch. A **fact-check run** is one agent running the `code-fact-check` skill in the code-review skill's Stage 1. A **loop pass** is a pass run with `--loop-pass` (one fact-check run); the **confirming pass** is the last one, run without the flag (three runs). The **rubric check** is `scripts/lib/rubric-check.sh`, whose advisory `rubric BRIEF: ...` lines end the output of `scripts/build-loop.sh --check` and `--merge`.

## What exists

- **The loop's instructions**: `loop_prompt` in `scripts/build-loop.sh` (heredoc from line 2146). Line 2151 says "Run research-plan-implement with no plan-approval gate, then pr-prep's failure-pattern advisory (its Step 0) and its review-fix loop." No line names `/code-review` or `--loop-pass` [observed]. `test/scripts/build-loop-dispatch.bats` pins the prompt's sentences by substring.
- **pr-prep step 3a** (`workflows/pr-prep.md:181`): "**Code review** (`/code-review`) — multi-critic structural review of the diff vs main", no flag. Step 3d (lines 259 and 265-269) gives fix rounds `--loop-pass` and says to pass it "on any pass you expect to be followed by a fix", the confirming pass without it [observed].
- **The skill's rule**: `skills/code-review/SKILL.md` lines 20, 126-130, 246-251 and 448-461: one run on every `--loop-pass`, three on every run without it; "The flag alone sets k". With no earlier rubric file a loop pass falls back to full-branch scope (lines 117-121), so a first pass with the flag still reads the whole branch [observed].
- **The policy's record**: decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`), decision-log row 63 (`docs/decisions/log.md:86`, the owner's Q-087 answer: the confirming pass makes three runs, loop passes stay at one) and row 90 (`docs/decisions/log.md:113`, the owner's Q-384 answer: every pass is a skill run, for small units too).
- **The rubric format**: `skills/code-review/references/rubric.md`. Line 20-28: the file's first line is `Commit: <sha>`, above the template; marker lines (`Loop-pass short-circuit: used at <sha>`, `Loop closed at <sha>`) go under it, and a new dated file mid-loop copies the stamp and any marker line. The template itself is the fenced block from line 41. A worked example is `test/skills/code-review/rubric-current-format.md`, asserted by `test/skills/code-review-format-contract.bats`.
- **The rubric check**: `rubric_parse` (perl, byte mode; records `row`, `bad`, `none`; skips fenced lines) and `rubric_lines` (bash; kinds `open`, `unread`, `stale`, `clean`, `superseded`, `none`) in `scripts/lib/rubric-check.sh`. Two callers: `check_line` in `scripts/build-loop.sh` (lines 1696 and 1713) and the digest's out-of-loop landings section, `scripts/lib/landings.sh:91`. Tests: the `rubric:` cases of `test/scripts/build-loop-check.bats` (from line 1174), through the helpers `rub`, `rubis` and, in `test/lib/build-loop-fixtures.bash`, `unrubric`, which moves the `rubric` lines out of `$output` into `$rubric`.
- **Who reads the lines**: the dev cycle quotes `--check`'s lines as printed in a review brief's merge entry and writes a `**How it was reviewed:**` line from them, a clause per kind (`skills/dev-cycle/SKILL.md:857-907`). `test/scripts/build-loop-orchestrator.bats:1305-1308` holds the skill to the check: it counts the kind words in `rubric-check.sh` and fails when there are not exactly six [observed].

## Invariants

- The rubric check is advisory: its lines change no verdict and no exit status (`scripts/lib/rubric-check.sh:4-5`; `rubis` asserts `ok` and status 0 in every case) [observed].
- The lines come last in `--check`'s output, after the path lines, so every earlier line keeps its index (`scripts/build-loop.sh:1711-1713`) [observed].
- `rubric_parse` prints one record per line, fields joined by a tab, none empty; `rubric_lines` reads `row`, `bad` and `none` and ignores any other first field (`case "$k"` at line 262) [observed]. A new record kind therefore breaks no reader.
- A rubric's first line stays `Commit: <sha>`: the skill's loop-pass default range reads it (`SKILL.md:117`) and `code-review-format-contract.bats` pins it in the fixture (the case "fixture's first line is the Commit: stamp the loop-pass default range reads") [observed]. Marker lines stay "directly under" it (`SKILL.md:770`).
- The loop prompt is an unquoted heredoc (`<<PROMPT`): a `$` or a backtick in added text would be expanded, and a line reading `PROMPT` would end it (FP-080).
- No run count changes: decision 031 and row 63 stand as written (brief, out of scope).

## Prior art

- The marker lines under `Commit:` are the precedent for a fixed plain line outside the template that a later pass and a new dated file both carry.
- `unrubric` is the precedent for adding advisory lines without rewriting older cases: it moved the `rubric` lines aside when they were added (design note in `docs/working/research-2026-11-14-merge-rubric-gate.md`, "Placement of the lines").
- The Status words table is the precedent for one grammar with two holders: `rubric.md` owns the words, the lib's header comment owns how they are read, and bats pins each word.

## Gotchas

Failure-pattern grep: FP-016, FP-064, FP-080, FP-083, FP-088, FP-188 (see Prior failures section)

Failure-pattern skip: the fix(...) commits answer review findings on this branch's own unmerged change (wording, a test guard's pattern, the form of an advisory line); none is a root-caused bug in merged code

- A new kind word in `rubric-check.sh` fails the six-kinds guard in `build-loop-orchestrator.bats`, by design: the guard exists so the dev-cycle skill has a wording for every kind. The skill is out of this brief's scope ("the cycle's own merge-entry text is another unit's"), so the guard is updated to name the seventh kind as one the skill has no wording for yet, and the gap is reported in the marker body for the cycle to file.
- Recent rubrics do not all follow the template: of the last 14 files in `docs/reviews/` named `*code-review-rubric-2026-11-2*`, taken in name order, 11 open with `Commit:` and 3 open with a heading (10 and 4 when the 14 are the latest by commit time) [observed, `head -1` over each]. A reader tied to line 2, or to the template's status line, would miss honest variants; it reads the line anywhere outside a code fence.
- When this was written (at `539d7c86`), no rubric in `docs/reviews/` had a line that the reader would take for the new one (`rg -n -i '^[\s>*_\x60#-]*fact-check runs[*_\x60]*\s*:' docs/reviews` printed nothing; the pattern is the matcher's as first planned, before it also took a lead of bytes outside ASCII) [observed], so every rubric written before this change reads as missing, never as malformed. Since the merge of main in dispatch 2, two rubrics from other loops of 2026-11-26 carry the line, both in the grammar (`code-review-rubric-2026-11-26-live-verify-trailer-scan.md` and `code-review-rubric-2026-11-26-fix-board-review-fix-loop.md`); they put it below the heading, which the reader takes, since it reads the line anywhere outside a code fence.
- `scripts/confine-tests.sh --probe` exits 3 here; its first line is "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." Per the brief, the suites run through `scripts/run-tests.sh` with `scripts/hermeticity-lint --root .`.

### Prior failures

`grep -inE 'rubric|fact-check|loop-pass|replicat|review pass|prompt|heredoc|advisory|missing line|marker line' docs/failure-patterns.md` matched six entries:

- FP-064 (a rubric overwritten each run destroys earlier findings): the new line is appended to by each pass and copied into a new dated file, never rewritten from scratch; `rubric.md` says so.
- FP-080 (a heredoc delimiter collision ran the lines after it): the prompt sentence holds no `$`, backtick or backslash, and the dispatch test reads it from the printed prompt.
- FP-188 (a stale rubric line vanished silently): the reader prints `missing`, `malformed` or `repeated`; it has no silent path for a rubric it read.
- FP-083 (a stale replicate matched by a bare glob) and FP-088 (unanimity overstated): the count is the loop's own report of its passes, not a read of report files; the line says how many runs, not what they agreed on.
- FP-016 (a test made a live LLM call): not in play; the new cases run `build-loop.sh --check` in a throwaway repo and start no `claude`.

## Design choice 1: where the line sits in the rubric

Divergent design, seeded with the constraints quoted in the loop prompt and the brief's criteria.

**Prior pruning grep**: `grep -B 1 -A 20 "Pruned candidates" docs/decisions/*.md | rg -i "rubric|fact-check runs|marker line|merge entry|advisory line"` surfaced one line, decision 030's stress-test note on a "rubric call" for the lite review; it prunes no candidate here. Prior pruning grep: no matches found for [rubric line placement, marker line, advisory line].

**Candidates**

0. The marker-line convention (the prior choice for `Loop closed at` and the short-circuit marker): a plain line in the header block under `Commit:`.
1. Do nothing: the rubric's prose keeps saying how each pass was run.
2. Header block, directly under `Commit:`, above any marker line.
3. Header block, below `Commit:` and any marker line, above the `# Code Review Rubric` heading.
4. A field on the template's `**Scope:** | **Reviewed:** | **Status:**` line.
5. Its own line inside the template, under the status line.
6. A footer: the rubric's last line.
7. A new template section with a table of passes (pass, scope, flag, runs, critics).
8. The fact-check report's own `**Replication:**` header, read from the report file in place of the rubric.
9. A trailer on the commit that changes the rubric.
10. A sidecar file beside the rubric.
11. YAML front matter at the top of the rubric.
12. Ideal if effort were free: the gate counts the agents a pass really started, from the session's transcript.

Health check: 0, 2 and 3 are one cluster (the header block); 4 to 7 move within the template; 8 to 10 leave the rubric; 12 changes who reports. Three dimensions (place in file, which artifact, who reports) are covered, so no more were added.

**Constraints**

- C1 (hard, brief criterion 4): the rubric format gains one fixed line `Fact-check runs: N, N, ...`, its grammar stated once. success: `rg -c '^Fact-check runs: ' test/skills/code-review/rubric-current-format.md` prints 1, and `rg -c 'Grammar, exact' skills/code-review/references/rubric.md` prints 1.
- C2 (hard, repo H2 and brief criterion 5): a rubric from before the change reads as missing, and a line the reader cannot read is named. success: the bats cases for present, absent, malformed and repeated pass in `test/scripts/build-loop-check.bats`.
- C3 (hard, repo H3): checkable in the sandbox. success: `scripts/run-tests.sh test/scripts/build-loop-check.bats` passes with the new cases and `scripts/hermeticity-lint --root .` passes.
- C4 (hard, repo H4): the line is the loop's own report, so no verdict keys on it. success: every new case asserts an `ok` verdict, and H4's `rg` over the gate scripts prints nothing.
- C5 (hard, repo H1): the reader is gate code. success: it lives in `scripts/lib/rubric-check.sh`, which `GATE_CODE` (`^scripts/lib/`) already covers; no new path.
- C6 (soft, repo S3): reuse the rubric, its carry rule and `rubric_parse`; one grammar.
- C7 (soft, FP-064): the line survives a pass that rewrites the rubric and a new dated file mid-loop.
- C8 (soft): readable in every rubric shape loops write (the template, the single Findings table), so tied to no template section.
- C9 (soft, this loop's own choice: neither the brief nor S8 rules `skills/code-review/SKILL.md` out; the brief's criterion 9 names three files as the docs): no change to the skill's marker rules, no growth of `SKILL.md`, little churn in the format-contract fixture.

**Match and prune**

| # | Candidate | C1 | C2 | C3 | C4 | C5 | C6 | C7 | C8 | C9 |
|---|---|---|---|---|---|---|---|---|---|---|
| 0/3 | header block, below the markers | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 2 | directly under `Commit:` | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ |
| 4 | field on the status line | ✗ | ~ | ✓ | ✓ | ✓ | ~ | ~ | ✗ | ~ |
| 5 | own line in the template | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ~ | ~ | ~ |
| 6 | footer | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ~ | ✓ | ✓ |
| 1 | do nothing | ✗ | ✗ | ✓ | ✓ | ✓ | ✓ | ✗ | ✗ | ✓ |
| 7 | passes table | ✗ | ~ | ✓ | ✓ | ✓ | ~ | ~ | ✗ | ✗ |
| 8 | fact-check report header | ✗ | ✗ | ✓ | ✓ | ✓ | ✗ | ✗ | ✗ | ✓ |
| 9 | commit trailer | ✗ | ~ | ✓ | ✓ | ✓ | ✗ | ✓ | ✓ | ✓ |
| 10 | sidecar file | ✗ | ~ | ✓ | ✓ | ✓ | ✗ | ~ | ✓ | ✓ |
| 11 | front matter | ~ | ~ | ✓ | ✓ | ✓ | ⚠ | ~ | ✓ | ⚠ |
| 12 | count from the transcript | ✗ | ✗ | ✗ | ✓ | ✗ | ✗ | ✗ | ✗ | ✗ |

Survivors: [3] (which is candidate 0 made exact), [2], [5], [6].

**Tradeoff**

| Approach | Effort | Risk | Coverage | Key downside |
|---|---|---|---|---|
| [3] header block, below the markers | one paragraph in `rubric.md`, one fixture line | low | 5/5 hard | a loop that copies only the fenced template can leave it out (the check then prints `missing`) |
| [2] directly under `Commit:` | the same, plus a rule for marker lines that the skill says go "directly under" the stamp | medium | 5/5 hard | two rules claim the same line of the file |
| [5] own line in the template | template, fixture and contract test in one change | medium | 5/5 hard | not copied by the carry rule for a new dated file; absent from rubrics that use the single Findings table |
| [6] footer | one paragraph | medium | 5/5 hard | multi-pass rubrics append passes below it, so "last line" stops being true |

Hypotheses. [3]: if chosen, at least 8 of the first 10 build-loop merges that change code after this lands print a `fact-check-runs PATH:` line with numbers, not `missing`; counter-evidence is 3 or more of the 10 printing `missing` or `malformed` while their research doc says the skill ran. [2]: the same outcome, and no rubric with a short-circuit marker on line 3; counter-evidence is one rubric where the two lines swap. [5]: the same outcome for template-shaped rubrics only; counter-evidence is one Findings-table rubric printing `missing`. [6]: the same outcome; counter-evidence is one multi-pass rubric where the line is no longer last.

Stress tests. *Invert the thesis* (argue for [5]): "Use this exact format" makes a loop copy the template, so a line inside it is likelier to be written. What the files show: 11 of the last 14 rubrics by name (10 by commit time) carry `Commit:` on line 1, which is also outside the template, so loops do follow the header rule; no glyph changed. *Boring alternative* (candidate 1): prose is what the prior research could not count ("Any later read of this question has the rubric's prose and nothing else"); stays pruned. *Revealed preferences*: 3 of those 14 rubrics open with a heading, not `Commit:`. A reader that looked only at the header block would call a line placed lower `missing`; mitigation: the reader takes the line anywhere outside a fence, and the format still says where to put it.

```
┌─ DECISION: where the rubric's "Fact-check runs:" line sits ────────────┐
│ 4 candidates survived step-3 pruning · scored on the step-4 axes       │
└────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                  effort        risk     coverage     key downside
  ───  ───────────────────────  ────────────  ───────  ───────────  ─────────────────────────────
   3 ★ header, below markers    ● 1 para      ● low    ● 5/5 hard   ◐ left out by a template-only copy (mitig.)
   2   directly under Commit:   ● 1 para      ◐ med    ● 5/5 hard   ○ collides with the marker rule
   5   own line in template     ◐ 3 files     ◐ med    ● 5/5 hard   ○ not carried to a new dated file
   6   footer                   ● 1 para      ◐ med    ● 5/5 hard   ○ appended passes bury it

╭─ [3] header block, below the markers   ★ recommended ───────────────────╮
│ effort    one paragraph in rubric.md, one fixture line   risk   low     │
│ coverage  5/5 hard · 4/4 soft                                           │
│ hypothesis  If chosen, at least 8 of the first 10 build-loop merges     │
│             that change code print the line with numbers; counter-      │
│             evidence = 3 or more print missing or malformed while the   │
│             research doc says the skill ran.                            │
│ stress-tests applied                                                    │
│   · Invert the thesis → no change (11 of 14 rubrics keep the header)    │
│   · Revealed preferences → the reader takes the line anywhere outside   │
│     a fence, not only in the header block                               │
│ key downside  a loop that copies only the template leaves it out; the   │
│               check then prints missing in the merge entry              │
╰─────────────────────────────────────────────────────────────────────────╯
  (any other candidate's card: ask by its #)

▶ recommend [3] header block, below the markers · confidence 85%
```

**Decision (Path A)**: [3]. The line goes below the `Commit:` line and any marker line, above the `# Code Review Rubric` heading. Each pass of a loop appends its number, and a new dated file within the loop copies the line. See alternatives considered → below.

Revised after review pass 1 (rubric row C1): as first built, no pass ever removed the line and a new loop kept appending. Two critics pointed out that the marker lines beside it are reset at a loop boundary, so a branch with two loops would read `1, 3, 1, 1, 3` with nothing marking where the first ends. The line now counts one loop: a pass that starts a new loop writes it afresh.

**Pruned candidates and why**. Each entry is `[candidate]: one-line reason for discard`. [1]: no fixed line, so nothing the gate can print. [2]: the skill puts marker lines directly under the stamp. [4]: a field is not a line, and Findings-table rubrics have no status line. [5]: not copied by the new-dated-file rule; three files change for no gain. [6]: appended passes bury a footer. [7]: a table, not one line. [8]: loops stopped committing report files on 2026-11-19. [9], [10]: not in the rubric the owner reads. [11]: displaces `Commit:` from line 1, which the skill's range reads. [12]: transcripts are not committed objects (H1, H3).

**Stress-test mitigations**. How to read: *Revealed preferences* mitigation — the reader is not tied to the header block, since 3 of 14 recent rubrics have no header block.

**Revisit triggers**. Each entry is an observable that should reopen this choice. If 3 or more of the first 10 code merges after this lands print `missing` while the loop ran the skill. If the rubric template is restructured so the header block goes away. If a rubric shows the line twice because a new loop wrote a second one instead of replacing the first.

## Design choice 2: how the check reports the line

**Prior pruning grep**: the same grep as above; Prior pruning grep: no matches found for [rubric check line kinds, advisory report].

**Candidates**

0. The prior choice of the rubric gate: advisory lines `rubric BRIEF: KIND PATH ...`, per rubric read, last, no verdict.
1. Do nothing: the check does not read the line; people read the rubric.
2. A new kind, one line per rubric read, always printed: the numbers, or `missing`, or why it could not be read.
3. A new kind printed only when the line is present.
4. The numbers under a new kind; `missing` and malformed under the existing `unread` kind.
5. Appended to the `clean` line.
6. Appended to every existing line of that rubric.
7. One line per brief, covering every rubric read.
8. Two new kinds, one for the numbers and one for missing.
9. Printed on stderr.
10. `clean` withheld when the line is missing.
11. The merge refused when the line is missing or its last number is not 3.
12. Ideal if effort were free: the numbers checked against the passes' committed fact-check reports.
13. The rubric's line printed verbatim behind the path, with no kind word.

Health check: 2, 3, 8 and 13 are one cluster (a new line); 4 to 6 reuse existing lines; 9 changes the channel; 10 and 11 change the verdict; 12 changes what is trusted. Covered.

**Constraints**

- D1 (hard, brief criterion 5): the check prints the line among its advisory `rubric` lines, or prints that it is missing. success: bats asserts the exact line for a rubric with it and for one without.
- D2 (hard, brief criterion 5 and repo H4): no verdict changes, and a rubric from before the change reads as missing, not as an error. success: in the absent case `rubis` sees `ok` and the rubric's `clean` line still prints.
- D3 (hard, repo H2): a malformed or repeated line is named with its line number, never dropped and never one picked silently. success: the malformed and repeated bats cases.
- D4 (hard, repo H3): hermetic tests. success: as C3.
- D5 (soft, repo S3): one code path for the gate and the digest (`rubric_lines`).
- D6 (soft): the six existing kinds keep their meaning; the dev-cycle skill words its `**How it was reviewed:**` line by kind and is out of scope.
- D7 (soft, repo S10): at most one short line per rubric in a merge entry; the malformed text of a rubric is not echoed.
- D8 (soft, repo S8): about 30 lines of perl and shell.

**Match and prune**

| # | Candidate | D1 | D2 | D3 | D4 | D5 | D6 | D7 | D8 |
|---|---|---|---|---|---|---|---|---|---|
| 0/2 | new kind, one line per rubric, always | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ |
| 13 | verbatim, no kind word | ✓ | ✓ | ~ | ✓ | ✓ | ~ | ✓ | ✓ |
| 8 | two new kinds | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ |
| 7 | one line per brief | ✓ | ✓ | ~ | ✓ | ✓ | ~ | ~ | ~ |
| 1 | do nothing | ✗ | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 3 | only when present | ✗ | ✓ | ~ | ✓ | ✓ | ~ | ✓ | ✓ |
| 4 | missing as `unread` | ✓ | ⚠ | ✓ | ✓ | ✓ | ⚠ | ✓ | ✓ |
| 5 | on the `clean` line | ✗ | ✓ | ✗ | ✓ | ✓ | ⚠ | ✓ | ✓ |
| 6 | on every line | ✓ | ✓ | ~ | ✓ | ✓ | ⚠ | ⚠ | ✓ |
| 9 | stderr | ✗ | ✓ | ~ | ✓ | ~ | ✓ | ✓ | ✓ |
| 10 | `clean` withheld | ✓ | ⚠ | ✓ | ✓ | ✓ | ⚠ | ✓ | ✓ |
| 11 | refuse the merge | ✓ | ⚠ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 12 | check against reports | ✗ | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ |

Survivors: [2] (candidate 0 applied), [13], [8], [7].

**Tradeoff**

| Approach | Effort | Risk | Coverage | Key downside |
|---|---|---|---|---|
| [2] one new kind, always printed | about 25 lines | low | 4/4 hard | the dev-cycle skill has no wording for the kind until its own unit adds one |
| [8] two new kinds | about 25 lines | low | 4/4 hard | two kinds for the skill to word, for one fact |
| [13] verbatim, no kind word | about 20 lines | medium | 4/4 hard | the line grammar `KIND PATH` breaks for one line; a malformed line has nothing safe to print verbatim |
| [7] one line per brief | about 35 lines | medium | 4/4 hard | several rubrics on one line; unlike every other per-path line |

Hypotheses. [2]: if chosen, every merge entry for a branch with a rubric shows exactly one `fact-check-runs` line per rubric read, within the first 10 merges; counter-evidence is an entry with none or with two for one rubric. [8]: the same, split over two kinds; counter-evidence is the cycle wording one kind and not the other. [13]: the same; counter-evidence is a reader taking the path for a kind word. [7]: one line per entry; counter-evidence is a two-rubric branch whose line runs past the 300-byte cut of a marker body.

Stress tests. *Invert the thesis* (argue for [4], reuse `unread`): no new kind, so the six-kinds guard and the skill's wording stand. What breaks: every rubric written before this change would stop reading `clean` and the cycle would write "the gate could not check PATH" for it, which the brief rules out ("reads as missing, not as an error"); stays pruned. *Push to extreme* ([2] with a hostile or huge line): out of scope by S1 for a hostile author; for an honest slip the printed text is numbers, commas and spaces only when the grammar matched, and otherwise a line number, so nothing from the rubric's prose reaches the entry. *Failure-driven*: a new failure category is the guard test (`build-loop-orchestrator.bats:1308`) and the skill's "a clause for each line it printed" meeting a kind with no clause. Mitigation: the guard is updated to name the seventh kind as unworded and still fails on an eighth; the gap goes in the marker body for the cycle to file as the skill's follow-up.

```
┌─ DECISION: how the rubric check reports the "Fact-check runs:" line ───┐
│ 4 candidates survived step-3 pruning · scored on the step-4 axes       │
└────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                  effort        risk     coverage     key downside
  ───  ───────────────────────  ────────────  ───────  ───────────  ─────────────────────────────
   2 ★ one new kind, always     ● ~25 lines   ● low    ● 4/4 hard   ◐ skill has no wording yet (mitig.)
   8   two new kinds            ● ~25 lines   ● low    ● 4/4 hard   ○ two kinds to word for one fact
  13   verbatim, no kind word   ● ~20 lines   ◐ med    ● 4/4 hard   ○ breaks the KIND PATH grammar
   7   one line per brief       ◐ ~35 lines   ◐ med    ● 4/4 hard   ○ unlike every per-path line

╭─ [2] one new kind, one line per rubric read, always   ★ recommended ────╮
│ effort    about 25 lines of perl and shell              risk   low      │
│ coverage  4/4 hard · 3/4 soft                                           │
│ hypothesis  If chosen, every merge entry for a branch with a rubric     │
│             shows exactly one fact-check-runs line per rubric read,     │
│             within the first 10 merges; counter-evidence = an entry     │
│             with none, or two for one rubric.                           │
│ stress-tests applied                                                    │
│   · Invert the thesis → [4] stays pruned (old rubrics would read as     │
│     unread)                                                             │
│   · Failure-driven → the six-kinds guard names the seventh kind; the    │
│     skill's missing wording is reported in the marker body              │
│ key downside  skills/dev-cycle/SKILL.md words its "How it was           │
│               reviewed" line by kind and has none for this one until    │
│               its own unit adds it (the entry still quotes the line)    │
╰─────────────────────────────────────────────────────────────────────────╯
  (any other candidate's card: ask by its #)

▶ recommend [2] one new kind, always printed · confidence 85%
```

**Decision (Path A)**: [2]. For each rubric read that has a red or amber table, after its other lines, `rubric_lines` prints one line of kind `fact-check-runs`:

- `rubric BRIEF: fact-check-runs PATH: 1, 1, 3 (the loop's own count, not checked)` (the numbers as written);
- `rubric BRIEF: fact-check-runs PATH: missing (the rubric has no "Fact-check runs:" line)`;
- `rubric BRIEF: fact-check-runs PATH: malformed line N: not "Fact-check runs: N, N, ..." (whole numbers from 0 to 99, a comma and one space between them)`;
- `rubric BRIEF: fact-check-runs PATH: repeated on lines N, M (K lines, where one is expected)`.

It never changes `clean`, a verdict or an exit status. A superseded rubric, a file that could not be read or parsed and a file with no red or amber table get no such line (the `superseded` or `unread` line already says what was not read). See alternatives considered → below.

Revised after review pass 1. (1) Rubric row A1: the first build printed the line for every rubric read, a file with no table included. The dev-cycle skill answers "`unread` lines alone" with "so no review record is committed that the gate could use" (`skills/dev-cycle/SKILL.md:901-903`), and a second line beside that `unread` line would have made "alone" untrue, changing an outcome of a skill this brief may not edit. A file with no table now gets no line. (2) Row C5: the count is printed with the words "the loop's own count, not checked", so a merge entry that quotes the line does not lend it the gate's authority. (3) Row C2: the parser's record now carries a state word (`runs ok NUMBERS`, `runs malformed N`, `runs repeated LINES K`) and `rubric_lines` owns every printed word.

**Pruned candidates and why**. Each entry is `[candidate]: one-line reason for discard`. [1], [3], [5], [9]: nothing printed for a missing line (D1). [4], [10]: an old rubric would read as an error (D2). [6]: floods the entry and edits lines the skill words. [7]: one line for several rubrics. [8]: two kinds for one fact. [11]: a verdict keyed on the loop's own report (H4). [12]: report files are no longer committed. [13]: nothing safe to print verbatim for a malformed line.

**Stress-test mitigations**. How to read: *Failure-driven* mitigation — the six-kinds guard in `build-loop-orchestrator.bats` now names `fact-check-runs` as the one kind without a wording, and the marker body asks the cycle to file the skill's follow-up.

**Revisit triggers**. Each entry is an observable that should reopen this choice. If the cycle's `**How it was reviewed:**` line garbles or drops the kind in 2 or more merge entries before the skill has a wording. If the owner asks for a merge to wait on the line (that is a new verdict, and H4 needs a recorded falsifier first). If the digest's landings section prints more than 10 `missing` lines in one digest.

## Smaller choices, one line each

- **Kind word**: `fact-check-runs`, not `runs`: a merge entry is read without this doc, and the word matches the rubric's line.
- **Where the reader looks**: any line outside a code fence, not only the header block (design choice 1's mitigation).
- **What counts as an attempt at the line**: a line that starts, after any blanks, `>`, `#`, `-`, `*`, `_`, backticks or bytes outside ASCII (a pasted no-break or zero-width space; added after review pass 1, row C6), with "fact-check runs" and a colon, in any letter case, where `*`, `_` or backticks, and after them blanks, may stand before the colon; exactly that is then held to the grammar, so `**Fact-check runs:** 1, 3` reads `malformed`, not `missing`. A line behind a list mark such as `1.` or `+`, or with markup after a blank before the colon, is no attempt and reads `missing` (the confirming pass's rows A16 and C15: the lib's header says so, and the matcher was left as that pass read it).
- **Is 0 allowed**: yes. A pass that ran no fact-check should be able to say so; a grammar starting at 1 would push it to leave the line out.
- **Who owns the printed words**: the shell (`rubric_lines`), all of them since review pass 1. The parser prints a `runs` record only when it saw an attempt, so `missing` is the reader's default and there is no branch for "the parser said nothing".
- **Tests of older cases**: `unrubric` moves the new lines into `$fcruns`, as it moved the `rubric` lines into `$rubric`, so the older cases stay as written; one new case reads the whole output in order.
- **The fixture**: `test/skills/code-review/rubric-current-format.md` gains the line, and one case runs the parser over it, so the example, the grammar and the reader are held together.
- **Prompt text**: its own line after the "Run research-plan-implement" line, not appended to it: +1 line (see below).
- **Guide sentence (criterion 9)**: none added. `guides/parallel-sessions.md:67` says a person reviews each branch "use the pr-prep workflow", and `guides/validation-gates.md` describes the self-improvement script's gates; neither describes a build loop's review.
- **Plan and checkpoint docs**: folded into this doc ("Plan"), as recent build loops do; `docs/working/plan-*.md` is ignored by git and only this doc is force-added.

## What the change adds to every loop prompt

One line, 555 bytes (456 as first built; each of the three review passes corrected its last clause), directly under the "Run research-plan-implement" line: each review pass is a `/code-review` run, `--loop-pass` on every pass but the confirming one, never one hand-briefed reviewer, and the rubric's line lists each pass's count. Constraint S2 (no new mandatory agent dispatch per pass, at most about 30 lines of always-loaded context, unless the design states the measured delta and why it pays): the line count is 1; the dispatch it restores is priced in the brief's Motive (1,267,118 tokens for a full pass against 148,954 for one reviewer on a unit of 390 lines, `runs/review-arms/q377-2026-11-25/results.md` section 2; the unit's size is in its section 5), and the owner chose it with that figure (Q-384 [1], decision-log row 90).

## Token estimate for this branch's own review (written before the first pass)

The unit is 253 changed lines outside `docs/` by pr-prep step 1a's count (the plan guessed about 140; the test cases came to 179 of the 253). Pass 1, `/code-review --loop-pass`, full branch (no earlier rubric): one fact-check run, the three core critics and whatever the skill selects, about 0.5M to 0.8M tokens. The confirming pass, no flag: three fact-check runs and the full panel, about 0.9M to 1.3M. A two-pass loop: 1.4M to 2.1M. Each fix round between them adds a delta loop pass, about 0.3M to 0.5M. Basis: the 1.27M measured for a full pass on 390 lines, scaled down a little for size, since most of a critic's cost is reading context, not the diff.

## Plan

**Approach**. Tests first for the reader and the prompt, then the reader in the lib, then the three prose changes, each as its own commit. The reader is one more record in `rubric_parse`'s existing pass over the file and one more line at the end of `rubric_lines`' per-rubric block, so both callers get it.

**Steps**

1. Tests (red): `unrubric` splits the new lines into `$fcruns`; new `rubric:` cases in `test/scripts/build-loop-check.bats` (present, absent, malformed, repeated, fence, the fixture through the parser); one assertion in `test/scripts/dev-cycle-landings.bats`; the prompt sentence in `test/scripts/build-loop-dispatch.bats`; the kind-word guard in `test/scripts/build-loop-orchestrator.bats`. About 60 lines.
2. `scripts/lib/rubric-check.sh`: the `runs` record and the `fact-check-runs` line, with the header comments; `scripts/build-loop.sh`'s usage comment and `scripts/lib/landings.sh`'s comment name the new line. About 30 lines.
3. `skills/code-review/references/rubric.md`: the line and its grammar; the fixture gains the line; a contract case pins it. About 20 lines.
4. `scripts/build-loop.sh`: the prompt line. 1 line.
5. `workflows/pr-prep.md` step 3a. About 3 lines; a pin in `test/skills/code-review-factcheck-replication.bats`.
6. Gate: touched suites, hermeticity lint, health check; then pr-prep step 0 and the review-fix loop; last, the brief's Status line.

Implementation order: `1 → 2 → [3, 4, 5] → 6`.

**Size estimate**: about 140 lines outside `docs/`, under the 400-line unit cap (as built: 253, of which 179 are tests; 290 after review pass 1's fixes and 307 after the confirming pass's, by the size re-check). No file passes 500 lines that was under it; `scripts/build-loop.sh` (2865 lines) gains 12 lines and loses 1, and `test/scripts/build-loop-check.bats` (1438) gains 121, both already over, as the brief directs ("in the suite that already covers the check").

**Estimated context cost**: Research ~110k, Implementation ~40k, Review ~150k in this session (plus the subagent tokens estimated above).

**Actual context cost (post-implementation)**: Research ~120k, Implementation ~50k, Review about three times the estimate in this session (three passes of reports read and merged); the subagents' tokens are in "Review record".

**Test specification** (from the `test-strategy` skill's gap enumeration, run inline; no separate report file)

Conventions: bats, one throwaway git repo per case (`test/lib/build-loop-fixtures.bash`), exact-output assertions through `rubis`, prose pins by substring.

Untested paths the change touches (named by function and branch, not by line number: the lines moved with each review fix):

- **G1** — `scripts/lib/rubric-check.sh`, `rubric_parse`'s one-attempt branch and `rubric_lines`' `ok` arm — one attempt that matches the grammar prints its numbers — not covered
- **G2** — `scripts/lib/rubric-check.sh`, `rubric_lines`' default for `fcr` — no attempt at the line: `missing`, `clean` still printed — not covered
- **G3** — `scripts/lib/rubric-check.sh`, `rubric_parse`'s one-attempt branch and `rubric_lines`' `malformed` arm — one attempt that fails the grammar (bold, list mark, no space after a comma, words, a leading zero, three digits, a trailing note, no number, lower case): `malformed line N` — not covered
- **G4** — `scripts/lib/rubric-check.sh`, `rubric_parse`'s several-attempts branch and `rubric_lines`' `repeated` arm — two or more attempts, well formed or not: `repeated` with the line numbers — not covered
- **G5** — `scripts/lib/rubric-check.sh`, `rubric_parse`'s fence handling above the `$FCA` test — an attempt inside a code fence is not read — not covered
- **G6** — `scripts/lib/rubric-check.sh`, `$FCG` — boundary values accepted: `0`, `99`, one number, trailing blanks, a CRLF line end — not covered
- **G7** — `scripts/lib/rubric-check.sh`, the last statement of `rubric_lines`' per-file loop — the line is printed last for its rubric, beside open rows, verdict `ok` — not covered
- **G8** — `scripts/lib/rubric-check.sh`, `rubric_lines`' `continue` paths and its `notab` test — a superseded rubric, one that is not a regular file and (since review pass 1) a file with no red or amber table get no such line — not covered
- **G9** — `scripts/lib/landings.sh`, `landings_section`'s call of `rubric_lines` — the digest's landings section prints the line for a landing's rubric — not covered
- **G10** — `scripts/build-loop.sh`, `loop_prompt` — the prompt prints the sentence on `--start` and on `--prompt` — not covered
- **G11** — `test/skills/code-review/rubric-current-format.md`, line 2 — the format's worked example is read by the parser as written — not covered
- **G12** — `workflows/pr-prep.md`, step 3a's Code review bullet — step 3a names the flag and quotes row 63 — not covered

| Test case | Expected behavior | Level | Diagnostic expectation |
|---|---|---|---|
| present, absent (closes G1, G2, G7) | `fact-check-runs PATH: 1, 1, 3 (the loop's own count, not checked)` after `clean`; without the line `missing (...)` and `clean` unchanged; raw output order checked once | integration (`--check` in a throwaway repo) | wanted and got lines, the whole output |
| malformed (closes G3, G5, G6) | each near-miss prints `malformed line N`; a fenced line reads `missing`; `0`, `99`, trailing blanks and CRLF are read | integration | the variant that failed and the got line |
| repeated (closes G4) | two lines, either form: `repeated on lines N, M (K lines, where one is expected)` | integration | wanted and got |
| not read (closes G8) | a superseded file, a symlink and a file with no table print no `fact-check-runs` line | integration | `$fcruns` |
| the fixture through `rubric_parse` (closes G11) | record `runs`, `ok`, `1, 3` | unit | the parser's records |
| landings (closes G9) | section holds `rubric fact-check-runs PATH: missing (` | integration | the section |
| prompt (closes G10) | `--start` and `--prompt` print the sentence | integration | the missing substring |
| kind words | the seven kind words, read whole and held to a list; `fact-check-runs` named as the unworded one | contract | the kinds found |
| format and pr-prep pins (closes G12) | the fixture has one such line, above the heading; `rubric.md` states the grammar once; step 3a names `/code-review --loop-pass` and quotes row 63 | contract | the text searched |

What not to test: the wording of `rubric.md`'s paragraph beyond its grammar sentence (prose, checked by the fact-check runs of the review); the dev-cycle skill's handling of the new kind (out of scope; reported in the marker body).

**Failure modes considered**

| Failure mode | Guard |
|---|---|
| Every rubric written before this change turns from `clean` to an error in merge entries and the digest | the absent case asserts `clean` beside `missing`; the line never touches `ok` |
| A near-miss (`**Fact-check runs:** 1, 3`) reads as `missing`, so a loop that ran the skill looks as if it did not report | the malformed case lists the near-misses and wants `malformed line N` |
| The prompt sentence breaks the heredoc or prints an expanded variable | the dispatch case reads the sentence from the printed prompt; the text has no `$`, backtick or backslash |
| The older rubric cases pass only because the helper hides the new lines, and their position is never checked | one case compares the raw `--check` output, in order, with no helper filtering |
| A new kind slips past the skill's wording unnoticed | the guard holds the kind words, read whole, to a list of seven and says which one is unworded; any other kind fails it |

`/pre-mortem`: not triggered at plan time (about 140 lines planned, no trust boundary, no irreversible step, and no file matching `hooks/live-verify-gate.sh`'s enforcement or host-tool patterns, which name `devcontainer-config/` paths only). `/architecture-review`: its trigger is met by the letter (the files span `scripts/`, `workflows/`, `skills/` and `test/`); not run at plan time, because no module boundary, dependency direction or data model changes and the skill's own description says to skip a diff like that. The one contract change, a new kind of advisory line in `--check`'s output, is design choice 2 above and is read by the API-consistency critic in each review pass. pr-prep's own fallback check for a pre-mortem (its step 1c) is not among the steps a build loop is told to run (Step 0 and the review-fix loop); its count takes every changed line, this doc's 412 at the time included, and so read 665 before the review.

**Risks**. The dev-cycle skill's wording gap (above). Loops may still skip the skill: the prompt line is prose, and prose failed here before; what is new is that the merge entry now shows `missing` when they do. The count is the loop's own report (H4), so a wrong number is possible and nothing checks it against agents started.

## Rollback

`git revert -m 1 <this branch's merge commit>` on `main`. Nothing else needs undoing: the change touches no schema, data, hook wiring or installed state beyond the files themselves; `scripts/` and `skills/` reach the image and `~/.claude` at the next release or `install.sh` run, as any change to them does. A rubric that already carries a `Fact-check runs:` line stays valid after the revert, since nothing else reads the line.

## Review record

The rubric is `docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md`; its opening paragraphs and rows hold each pass and each finding. In short:

| Pass | How it ran | Fact-check runs | What it found | Subagent tokens |
|---|---|---|---|---|
| 1 | `/code-review --loop-pass`, the whole branch (no earlier rubric), five critics | 1 | no red, 9 amber, 13 consider | 988k (160k of it the override-log scan) |
| 2 | `/code-review --loop-pass`, the fixes since pass 1 | 1 | 1 red (a rule in the rubric format), 6 amber; short-circuit, so no critics | 180k |
| 3 | `/code-review`, the confirming pass: the whole branch, five critics, Stage 2.5 | 3 | no red, 6 amber, 13 consider; three routed claims Verified by execution | 1,425k |

The rubric's own line reads `Fact-check runs: 1, 1, 3`. In all, 2,593k subagent tokens, against the estimate above of 1.4M to 2.1M for a two-pass loop plus 0.3M to 0.5M for each fix round: the top of that range, with a third pass the estimate did not price as a pass of its own.

No pass was clean, and the loop used its three iterations (the review-fix loop's cap). The confirming pass's six ambers are wording: a comment, a test helper's comment, a test's name, two sentences of the rubric format, pr-prep step 3a, one clause of the prompt line, this doc's Goal line, and three citations in the rubric. They were fixed after that pass with no change to what the code does (the lib differs from what the pass read in comment lines only), and no pass has read those fixes; the rubric carries no `Loop closed at` line for that reason. The fix-commit drift check (`scripts/lite-review.py --mode fix-drift`) ran after each fix commit: no findings after pass 1; two "unverified claim" notes after pass 2, both checked and true (the paragraph an override-log row names exists as named; `bats --count` gives 206 and 224); its result after pass 3's fix commit is in the message of the commit that follows it.

Declined findings have rows in `docs/reviews/override-log.md` (PR ref `feat/code-review-every-pass`). What is left for other units: the dev-cycle skill's wording for the new kind of line, its final-message rule, its landings list and the guard that goes with them (that skill is outside this brief's scope); `skills/code-review/SKILL.md` naming the line beside its marker rules (left out by this loop's own choice, as constraint C9 above says; the brief does not rule that file out); and two notes on code this branch did not change (control bytes of a Status cell reaching an `open` line; a tab in a row's ID cell). The ready marker lists them for the cycle.

`scripts/health-check.sh` failed once on this branch, before pass 1 (shellcheck SC2154 on the new helper `fcris`, fixed by a directive in 34f0bf9c), and passed at `6c431b84`, the commit the confirming pass read. It is run once more on the branch's last change before the handoff; the ready marker's body has that result.

## Dispatch 2: the default branch merged in, and the review run again

**Why a second dispatch.** The owner approved the merge of `e062a15b` (Q-385 [1], the merge entry for this brief). The gate then refused that tip: the branch conflicted with the default branch, which had moved while the entry waited. The loop was sent back with the merge rule every loop prompt carries: merge the default branch in, resolve within the brief's scope, "then re-run pr-prep's review-fix loop and the tests your brief names".

**The merge** (`d9b4b047`, `git merge --no-edit refs/heads/main`, main at `4d80b423`). Between the old merge base `7a8be113` and `4d80b423`, main changed 28 paths. Two of them are paths this branch also changes:

- `docs/reviews/override-log.md`: the one conflict. Both sides added rows at the end of the same table, main 49 and this branch 15. Resolution: both kept, main's 49 first and this branch's 15 below them. Checked: `git diff 4d80b423 d9b4b047 --numstat -- docs/reviews/override-log.md` prints `15	0`, so no row of main's is changed or dropped, and the 15 rows are the ones `e062a15b` had.
- This brief: merged by git with no conflict. Main added its `Dispatched:` and `Applied:` lines; this branch's `Status: done` stands.

No file under `scripts/`, `skills/`, `test/` or `workflows/` that this branch changes was changed on main, so the branch's code is byte for byte what `e062a15b` had. The seven suites of rubric row C14 pass on the merge commit (224 cases).

### Design choice 3: what the re-run of the review consists of

Divergent design, seeded with the constraints quoted in the loop prompt and the brief's criteria. Words: the **delta** is what this branch itself changed since the confirming pass's stamp `6c431b84`: the wording fixes of `ce8a908b`, the brief's Status line, this section, and the merge's one resolution.

**Prior pruning grep**: `grep -B 1 -A 20 "Pruned candidates" docs/decisions/*.md | rg -i "after a merge|merge of main|re-review|confirming pass|delta pass|merged main"` printed nothing. Prior pruning grep: no matches found for [review after a merge of main, confirming pass, delta pass].

**Candidates**

0. What the loop did at its cap in dispatch 1 (the prior choice): no further pass; the fix-drift check alone reads the last fixes.
1. Do nothing: tests only, since the merge resolution is mechanical.
2. One delta loop pass: `/code-review --loop-pass`, one fact-check run, the range the skill's Step 1 gives a loop a later session continues.
3. One confirming pass: `/code-review` with no flag, the whole branch against the new main, three fact-check runs, the full panel.
4. A delta loop pass, then a confirming pass.
5. A whole new loop: a full-branch loop pass, fixes, then a confirming pass.
6. One hand-briefed reviewer on the merge diff.
7. A confirming pass with `--range` set to the delta: three runs, small scope.
8. Ideal if effort were free: confirming passes repeated until one is clean, with no cap.

Health check: 0 and 1 are one cluster (no pass); 2, 3, 4 and 7 vary scope and run count; 5 and 8 vary how many passes; 6 changes who reviews. Three dimensions (scope, run count, reviewer) are covered.

**Constraints**

- E1 (hard, the loop prompt's merge rule): after the merge, pr-prep's review-fix loop runs again. success: the rubric records at least one pass made after `d9b4b047`.
- E2 (hard, brief criterion 8 and decision-log rows 63 and 90): every pass is a `/code-review` run; `--loop-pass` on every pass but the last, which makes three fact-check runs. success: the rubric's `Fact-check runs:` line ends in `3` unless a later pass read only fixes made after that pass.
- E3 (hard, `workflows/review-fix-loop.md`): at most three iterations in this re-run.
- E4 (soft, repo S2 and S7): no pass whose reading a cheaper pass in the same plan already covers.
- E5 (soft, repo S10): the owner's second look at this merge needs no extra round trip.
- E6 (soft, pr-prep 3d): the confirming pass runs "without `--range`", over the whole diff (`skills/code-review/SKILL.md` Step 1: it "keeps the full-branch default").

**Match and prune**

| # | Candidate | E1 | E2 | E3 | E4 | E5 | E6 |
|---|---|---|---|---|---|---|---|
| 3 | one confirming pass | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 4 | delta pass, then confirming | ✓ | ✓ | ✓ | ~ | ✓ | ✓ |
| 2 | one delta loop pass | ✓ | ✗ | ✓ | ✓ | ~ | ✓ |
| 7 | confirming pass on the delta | ✓ | ~ | ✓ | ✓ | ~ | ✗ |
| 5 | a whole new loop | ✓ | ✓ | ✓ | ⚠ | ✓ | ✓ |
| 0/1 | no pass | ✗ | ✗ | ✓ | ✓ | ✗ | ✓ |
| 6 | one hand-briefed reviewer | ✗ | ✗ | ✓ | ✓ | ✗ | ✓ |
| 8 | repeat until clean | ✓ | ✓ | ✗ | ⚠ | ✓ | ✓ |

Survivors: [3], [4], [5].

**Tradeoff**

| Approach | Effort (subagent tokens, estimated) | Risk | Coverage | Key downside |
|---|---|---|---|---|
| [3] one confirming pass | 1.3M to 1.6M | low | 3/3 hard | a red found in the delta is fixed after the pass and needs one more delta pass |
| [4] delta pass, then confirming | 1.6M to 2.2M | low | 3/3 hard | the delta is read twice, the second time by a stronger pass |
| [5] a whole new loop | 2.3M to 2.9M | low | 3/3 hard | the unchanged branch is read twice more |

Hypotheses. [3]: if chosen, the one pass reads the delta and the whole branch at three runs, and at most one further delta pass follows; counter-evidence is a red in the delta, which makes [4] the cheaper order in hindsight. [4]: the confirming pass comes back clean because the delta pass cleared the fixes first; counter-evidence is a confirming pass with ambers outside the delta, as all three passes of dispatch 1 had. [5]: the same as [4] at a higher price; counter-evidence is the same.

Stress tests. *Invert the thesis* (argue for [2], the cheapest pass): the branch's code is unchanged since the owner's approval, the whole branch was read at three runs one commit before the fixes, and a delta pass costs about a quarter of a confirming one. What stops it: the loop's last full read was not clean, so the loop still owes the pass "run to declare the branch clean" (`skills/code-review/SKILL.md`, Step 1), and ending on a one-run pass by this loop's own judgment is the lighter practice this brief exists to end. Stays pruned; no glyph changed. *Boring alternative* ([0/1]): pruned by the merge rule's own words. *Expectation rule* (pr-prep 3d: the flag goes on "any pass you expect to be followed by a fix"): no pass of this branch has been clean, so a fix may well follow the confirming pass. That argues for [4]. Against it: on a delta this small the confirming pass reads everything the delta pass would, with three runs in place of one and the whole panel, so [4]'s first pass buys only an earlier look at a red in a small delta (`ce8a908b` adds 105 lines and removes 31, most of them in the rubric and this doc). Mitigation taken from it: if the confirming pass finds a red, the fix gets a delta loop pass of its own before the handoff.

```
┌─ DECISION: what the review re-run after the merge consists of ─────────┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes       │
└────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                    effort          risk     coverage     key downside
  ───  ─────────────────────────  ──────────────  ───────  ───────────  ───────────────────────────
   3 ★ one confirming pass        ● 1.3M-1.6M     ● low    ● 3/3 hard   ◐ a red needs one more delta pass (mitig.)
   4   delta pass, then confirm   ◐ 1.6M-2.2M     ● low    ● 3/3 hard   ○ the delta is read twice
   5   a whole new loop           ○ 2.3M-2.9M     ● low    ● 3/3 hard   ○ unchanged code read twice more

╭─ [3] one confirming pass   ★ recommended ───────────────────────────────╮
│ effort    one /code-review run, no flag, whole branch    risk   low     │
│ coverage  3/3 hard · 3/3 soft                                           │
│ hypothesis  If chosen, one pass reads the delta and the whole branch    │
│             at three runs; counter-evidence = a red in the delta,       │
│             which would have made a delta pass first the cheaper order. │
│ stress-tests applied                                                    │
│   · Invert the thesis → [2] stays pruned (the loop owes a confirming    │
│     pass; ending on one run is the practice this brief ends)            │
│   · Expectation rule → a red found by the pass gets its own delta       │
│     loop pass before the handoff                                        │
│ key downside  ambers it finds are fixed after it, and those fixes are   │
│               read by the fix-drift check, not by a pass, unless a      │
│               further pass is run                                       │
╰─────────────────────────────────────────────────────────────────────────╯
  (any other candidate's card: ask by its #)

▶ recommend [3] one confirming pass · confidence 80%
```

**Decision (Path A)**: [3]. It meets every hard constraint and costs less than [4] and [5], which meet the same ones; no question goes to the owner for this choice. The pass is `/code-review` with no flag over `main...HEAD`, three fact-check runs, the full panel and Stage 2.5. If it is clean it writes `Loop closed at`. If it finds a red, the fix is read by a `--loop-pass` on the delta. If it finds ambers only, they are fixed and the fix-drift check reads the fixes, as at the end of dispatch 1; whether a delta pass then reads them too is decided on what the fixes touch, and recorded in "Review record, dispatch 2". See alternatives considered → below.

**Pruned candidates and why**. Each entry is `[candidate]: one-line reason for discard`. [0], [1]: no pass, against the merge rule. [2]: the loop would end on a one-run pass with its last full read not clean (E2). [6]: the practice the brief ends. [7]: the confirming pass runs without `--range`. [8]: no cap. [4]: the delta read twice for no added coverage. [5]: about a million tokens more than [3] for the same closing pass. Prior pruning grep: no matches found for [review after a merge of main, confirming pass, delta pass].

**Stress-test mitigations**. How to read: *Expectation rule* mitigation — a red found by the confirming pass is fixed and the fix read by a delta loop pass before the handoff.

**Revisit triggers**. Each entry is an observable that should reopen this choice. If the confirming pass finds a red inside the delta. If the cycle's roadmap item on why review-fix loops end at the cap changes what a loop does after a confirming pass that is not clean. If merges of the default branch into a ready branch become common enough that their review cost is measured.

**The iteration counter, one line.** The loop of dispatch 1 ended at its third iteration on exit condition 1 of `workflows/review-fix-loop.md` (no red open, every amber fixed or acknowledged with a trigger) and was handed off; this re-run is a new run of pr-prep's step 3 with its own counter, so its pass is "Iteration 1 of 3". The rubric file is the same dated file and carries no `Loop closed at` line, so for the skill's Step 1 and for the `Fact-check runs:` line the file's loop goes on: this pass adds its number to the line and does not write it afresh.

### Token estimate, dispatch 2 (written before the pass)

One confirming pass: 1.3M to 1.6M subagent tokens. Basis: the confirming pass of dispatch 1 measured 1,425k on this branch at `6c431b84`; the branch has since gained the fixes of `ce8a908b` (105 lines added, 31 removed) and this section. Each delta loop pass that follows a fix, if one is needed: 0.2M to 0.5M (pass 2 measured 180k with no critics).

### Review record, dispatch 2

| Pass | How it ran | Fact-check runs | What it found | Subagent tokens |
|---|---|---|---|---|
| 4 | `/code-review`, the confirming pass of this dispatch: the whole branch against `4d80b423`, five critics, Stage 2.5 | 3 | no red, 9 amber (A22 to A30), 10 consider (C28 to C37); three routed claims Verified by execution | 1,374,381 |

Pass 4 came in at 1,374,381 subagent tokens, inside the estimate above (1.3M to 1.6M). It was not clean. Its nine ambers are all in records, one sentence of pr-prep, one comment and one test's name; no finding says the code does something it does not. What they were, in short:

- pr-prep step 3a restated the skill's range rule and was found incomplete for the fourth time (A22). The restatement is removed; the sentence points at the skill's Step 1.
- "A rubric with a red or amber table" also takes in a file whose only table has a Tier column and green rows (A30). The term is the lib's own from before this branch, so it stays, and the lib's header now says what it covers.
- Six records had gone stale or loose: line numbers that moved (A23), notes that said "now" of text since reworded (A24), a line count (A25), the Gotchas bullet the merge of main overtook (A26), "behind a list mark" without its qualifier, in two records and a test's name (A27), and a byte count (A28).
- One follow-up that dispatch 1's handoff note asked the cycle to file is withdrawn (A29): the older finding it revived, `bl_setup` not clearing an inherited `GIT_DIR`, was fixed on 2026-10-06.

One correction to this doc's own reasoning (C36): dispatch 1 recorded that the brief puts `skills/code-review/SKILL.md` out of scope. It does not; leaving that file alone was this loop's choice. It stays a follow-up, now with its real reason, because adding a file to the change after the confirming pass would be scope drift (pr-prep step 3d).

Declined findings of pass 4 have rows in `docs/reviews/override-log.md`: eight new rows. Six of this branch's earlier rows there are corrected (those for C1, C3, C7, C15 and C16, and the Accepted-immutable row).

**Self-eval, one line.** pr-prep step 3a also lists `/self-eval` for a changed skill or workflow. Not run, in either dispatch: the change to `workflows/pr-prep.md` is one bullet and the change under `skills/` is one paragraph of a reference file, both read by every pass's fact-check and API-consistency critic, and a self-eval scores a whole workflow into `docs/reviews/self-eval-pr-prep.md`, a record from April about text this branch does not change.

## Dispatch 3: the delta pass on pass 4's fixes

**Why a third dispatch.** Dispatch 2 ended at `71c91903`, its fix commit for pass 4, with no marker: design choice 3 left open whether a delta pass reads pass 4's fixes, and the health check and the marker had not run. The default branch has since moved to `639ad062`; `git merge-tree` against it is clean and the advisory `--check`, run by this session at `71c91903`, printed `ok` with the merge's tree id and the two `rubric` lines (`clean`, and `fact-check-runs` with `1, 1, 3, 3`), so main is not merged in (the one path both sides changed is this brief, where main changed `Dispatched: 1` to `Dispatched: 2`).

**The open choice, one line.** Pass 4's fixes touch one sentence of pr-prep step 3a (a re-fire's deeper fix, the sentence this brief's criterion 3 is about), so a delta pass reads them: `/code-review --loop-pass` over `c06241f6..HEAD` (`657d6aa4` when the pass ran, one research-doc commit past `71c91903`), the range the skill's Step 1 gives from the rubric's stamp (iteration 2 of 3 of dispatch 2's re-run). A further confirming pass is not run unless this pass finds a red: design choice 3 already settled that a pass reading only fixes made after the last confirming pass may end the line (constraint E2 there).

### Token estimate, dispatch 3 (written before the pass)

0.25M to 0.45M subagent tokens: one fact-check run (Opus) and the critics Stage 1.5 keeps on a delta of 105 lines added and 33 removed, nearly all in records. Basis: pass 2, a delta pass of the same kind with no critics, measured 180k; each critic on passes 3 and 4 measured 99k to 165k.

### Review record, dispatch 3

| Pass | How it ran | Fact-check runs | What it found | Subagent tokens |
|---|---|---|---|---|
| 5 | `/code-review --loop-pass` on `c06241f6..657d6aa4`; one fact-check run, then api-consistency (security and performance skipped by Stage 1.5: the diff's code is one comment and one test name) | 1 | no red, 2 amber (A31, A32), 4 consider (C38 to C41) | 279,786 |

Pass 5 came in at 279,786 subagent tokens (fact-check 158,554, api-consistency 121,232), inside the estimate above. Every finding is in this section's own text, a commit message or a pointer's form; the fact-check found pass 4's fixes as their rows say (the lib comment and the test's name verified by execution, pr-prep 3a's pointer, counts and quotation statically). The two ambers and api-consistency's note on the range are fixed in this doc; api-consistency's Minor (the step 3a pointer has no link) is deferred to the next edit of that sentence, so pr-prep is not changed after the pass. The rubric's line now reads `1, 1, 3, 3, 1`: the last pass read only fixes made after the last confirming pass, the case constraint E2 of design choice 3 allows. Exit condition 1 of `workflows/review-fix-loop.md` holds (no red; every amber fixed), so the loop ends at iteration 2 of 3 with no `Loop closed at` line, since no confirming pass was clean.

## Files read

Last verified: 2026-11-26

docs/working/briefs/2026-11-26-code-review-every-pass.md
docs/constraints.md
docs/decisions/031-review-loop-tier-and-factcheck-policy.md
docs/decisions/log.md
docs/failure-patterns.md
docs/working/research-2026-11-25-fact-check-policy-practice.md
docs/working/research-2026-11-14-merge-rubric-gate.md
runs/review-arms/q377-2026-11-25/results.md
scripts/build-loop.sh
scripts/lib/rubric-check.sh
scripts/lib/landings.sh
scripts/lib/dev-cycle-read.sh
scripts/confine-tests.sh
hooks/live-verify-gate.sh
workflows/pr-prep.md
workflows/review-fix-loop.md
workflows/research-plan-implement.md
workflows/divergent-design.md
skills/code-review/SKILL.md
skills/code-review/references/rubric.md
skills/dev-cycle/SKILL.md
skills/test-strategy/SKILL.md
guides/parallel-sessions.md
guides/validation-gates.md
test/lib/build-loop-fixtures.bash
test/scripts/build-loop-check.bats
test/scripts/build-loop-dispatch.bats
test/scripts/build-loop-orchestrator.bats
test/scripts/dev-cycle-landings.bats
test/skills/code-review-format-contract.bats
test/skills/code-review/rubric-current-format.md
docs/reviews/
