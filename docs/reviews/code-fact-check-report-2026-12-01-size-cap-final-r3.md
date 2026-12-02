# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output`)
**Scope:** full branch `git diff main...HEAD` on `docs/size-cap-excludes-generated-output` (merge base 11057df9), excluding the pass-1/pass-2 review artifacts under `docs/reviews/`, plus every commit message in `git log main..HEAD` and the unchanged places that quote the cap
**Checked:** 2026-12-01
Commit: d8faba25
**Replication:** k=3
**Total claims checked:** 31
**Summary:** 26 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Execution logs (scratch, outside the repo, per the brief's one-file rule): `L=/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-size-cap-excludes-generated-output/pass3/r3/logs/`. `S` below is `…/pass3/r3`. All commands ran with cwd = the worktree unless the claim names a scratch dir. Timestamps are UTC from `date -u`. Hallucination-pattern log read first; no claim here matches a logged pattern (the closest class, "a specific measured value quoted from an artifact set that does not contain it", was checked for every figure in the research doc and none failed).

---

## Claim 1: "Status: done" (brief), and commit d8faba25 "status done"

**Location:** `docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the status line reads `done` and that d8faba25 changes only that line; does not establish that every acceptance criterion of the brief is met (that is the review's job, not this line's).
**Legibility-target:** for-orchestrator-synthesis

`docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md:3`: `Status: done`. The brief's own last criterion asks for this: "In the change that merges this work, change this brief's status line from open to done." `git show --stat d8faba25` lists one file, `2 +-` (paraphrased — no quote available because the claim is about a commit's file list, quoted from command output not a source line).

**Evidence:** `docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md:3`, `git show --stat d8faba25`

---

## Claim 2: "The owner's answer to Q-376 line B1 (2026-11-25, the archived entry that asked about 28 roadmap Ideas at once) … its command left out only `docs/`"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote, the date, the 28-Ideas count and the pre-change command's single exclusion; does not establish whether the owner's "reports" was meant to include review-run code (the B1 question itself named "generated test reports and review-run data").
**Legibility-target:** for-orchestrator-synthesis

`docs/working/questions-archive.md:10921`: "Twenty-eight roadmap Ideas need a word from you"; `:10973`: "**Recorded 2026-11-25** (owner, in session): \"B1: I'd lean toward reports not counting toward cap size." The pre-change command (`git show main:workflows/pr-prep.md`, old line 91 in the diff): `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/'`.

**Evidence:** `docs/working/questions-archive.md:10917-10975`, `workflows/pr-prep.md:91` (main side of the diff)

---

## Claim 3: Findings table — "Every first-parent merge to main since 2026-11-10 counted with step 1a's old command, those past 800" with old/new counts 10865/0, 16087/0, 11630/0, 4092/0, 5284/246, 928/928

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:13-22`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the set of first-parent merges past 800 (old command) since 2026-11-10 up to the brief's base 11057df9, each old and new count, and the location of the excluded lines for the four data-only rows; does not cover merges to main after 11057df9 or non-merge first-parent commits (the table claims neither).
**Legibility-target:** for-orchestrator-synthesis

Command (cwd worktree, 2026-12-02T07:54:09Z, exit 0): for each `m` in `git log --first-parent --merges --since=2026-11-10 --format=%h 11057df9` (426 merges), `git diff --numstat $m^1...$m^2 -- ':(top)' ':(top,exclude)docs/' | awk …` (old) and the same with the three new excludes (new). Output in `$L/merges.log`; the only rows with old > 800:

```
19650997 … old=10865 new=0
7df8055c … old=928 new=928
58efb632 … old=5284 new=246
4f1e4150 … old=16087 new=0
eddcaf16 … old=11630 new=0
358c2332 … old=4092 new=0
```

Per-prefix sums confirm "where the lines are": 19650997 all `runs/review-arms/q377-2026-11-25`, 4f1e4150 all `test/skills/*/output`, eddcaf16 all `runs/review-arms/a8-2026-11-20`, 358c2332 all `runs/review-arms/a8-2026-11-19`.

**Evidence:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:13-22`, `$L/merges.log`

---

## Claim 4: 58efb632 — "mostly `test/skills/*/output/`, plus runner and bats changes"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:21`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the 246 still-counted lines are; does not affect the 5284/246 figures (Claim 3).
**Legibility-target:** for-author

The 246 counted lines (`git diff --numstat 58efb632^1...58efb632^2` with step 1a's pathspec, run 2026-12-02T07:54Z, exit 0) are `test/skills/eval-helpers.bash` (35), five `.bats` files, and per-skill `expected-verdicts.bash`, `eval-criteria.md` and `fixtures/*` files (e.g. `19 1 test/skills/test-strategy/fixtures/tc-ts6-duration-parser.py`). No runner file changed: the report runner is `test/skills/generate-reports.bash` ("test/skills/<skill>/output/<fixture>.stamp — its provenance", `test/skills/generate-reports.bash:12`), absent from the list. Precise version: "plus eval-helper, bats, expected-verdict, criteria and fixture changes". Low stakes: the figure is right.

**Evidence:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:21`, `test/skills/generate-reports.bash:12`, command output quoted in this claim (rerun with the Claim 3 command restricted to 58efb632)

---

## Claim 5: "The first four are the Idea's four data-only units. The board split, the one real code unit past 800, still counts in full, so the change does not hide the case decision-log row 62's revisit trigger watches."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the board split's count under both commands and what row 62's trigger counts; does not establish that no future code unit could hide under `runs/` (the research doc names that residual itself, line 41).
**Legibility-target:** for-orchestrator-synthesis

`$L/merges.log`: `7df8055c … old=928 new=928`. Row 62's trigger (`docs/decisions/log.md:85`): "revisit if two or more units need a waiver past the in-loop ~800 re-check within any 14 days." The roadmap Idea (`docs/roadmap.md:298`): "four data-only units (report output, review-arm runs) pass 800 on the literal count."

**Evidence:** `docs/decisions/log.md:85`, `docs/roadmap.md:298`, `$L/merges.log`

---

## Claim 6: "`test/skills/*/output/` holds only `.report.md`, `.stamp` and `.transcript.jsonl` files (179 + 179 + 14 tracked), all written by the skill-eval runners."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:28`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked files at HEAD and the writer of each type; does not cover untracked files a local run might leave there.
**Legibility-target:** for-orchestrator-synthesis

`git ls-files 'test/skills/*/output/**'` by extension: `14 jsonl`, `179 md`, `179 stamp`; a filter for anything not ending `.report.md|.stamp|.transcript.jsonl` prints nothing; all 372 paths have 5 segments (one directory under `test/skills/`). Writer: `test/skills/generate-reports.bash:179` `local transcript_path="$OUTPUT_DIR/${fixture_name}.transcript.jsonl"` and `:192` `local stamp_path="$OUTPUT_DIR/${fixture_name}.stamp"`.

**Evidence:** `test/skills/generate-reports.bash:12-17,179,192`, `git ls-files` output (command in this claim, 2026-12-02T07:52Z)

---

## Claim 7a: "`runs/` holds review-arm and cross-model run data (md, txt, json, log, jsonl, out; about 780 files). It also holds code … (sh, py; about 860 lines) and … (ts, mjs, js, tsx; about 730 lines), about 1,590 lines in all."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file and line figures at HEAD; does not count the 5 `.html`, 2 `.start` and 3 extensionless files `runs/` also holds (811 files in all), which the "about" and the listed types leave out.
**Legibility-target:** for-orchestrator-synthesis

`git ls-files runs | wc -l` → 811; by extension md 374, txt 121, json 118, log 102, jsonl 47, out 15 (= 777). `git ls-files 'runs/**.sh' 'runs/**.py' | xargs cat | wc -l` → 857; ts/mjs/js/tsx → 733; sum 1,590.

**Evidence:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`, command output quoted here (2026-12-02T07:52Z)

---

## Claim 7b: "harness scripts and shims (sh, py; about 860 lines)"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the label for the 857 sh/py lines; does not affect step 1a's wording, which pass 2 already widened to "run scripts, probes and corpus fixtures".
**Legibility-target:** for-author

118 of the 857 lines are replicate-merge tooling, not harness scripts or shims: `runs/review-arms/q377-2026-11-25/skill-pass/tools/fc_merge.py:2` "Mechanical most-severe-wins merge of three code-fact-check replicate reports." (91 lines) and `fc_index.py` (27 lines). The rest are run launchers (`run-host.sh`, `run-live.sh`, `run-cubic.sh`, `debug-auth-host.sh`) and the `shims/` packages. Precise version: "run scripts, shims and merge tools". Same residue pass 2 found in step 1a (rubric row A7), still present in the research doc.

**Evidence:** `runs/review-arms/q377-2026-11-25/skill-pass/tools/fc_merge.py:1-5`, `git ls-files 'runs/**.sh' 'runs/**.py' | xargs wc -l`

---

## Claim 8: Option C — "A `.gitattributes` marker (`linguist-generated`) and an `attr:` pathspec … attributes in a checkout the unit can write become the gate's logic, and a unit can mark itself out of the cap"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that git's `attr:` pathspec magic works in an exclude and that a unit's own committed `.gitattributes` removes its files from the count (git 2.39.5); does not evaluate the option's merits (design rationale).
**Legibility-target:** for-orchestrator-synthesis

Scratch repo `$S/attr.*` (2026-12-02T07:56Z, exit 0): a unit commits `s/a.sh` (5 lines), `b.sh` (3) and `.gitattributes` = `s/** linguist-generated`; `git diff --numstat main...HEAD -- ':(top)' ':(top,exclude,attr:linguist-generated)'` prints only `.gitattributes` and `b.sh`, so `s/a.sh` is gone from the count. H1 (`docs/constraints.md:3`): "what an agent session writes, including git config, hooks and attributes in a checkout it can write, is input to those checks".

**Evidence:** `docs/constraints.md:3`, `$L/attr-probe.log`

---

## Claim 9: "pr-prep's own checklist, `guides/completion-signals.md`, `guides/pr-prep-quick-ref.md` and `skills/code-review/references/chat-synthesis.md` said 'outside `docs/`'; each now points at step 1a's count instead of restating the path list (S3). `workflows/review-fix-loop.md` already links to step 1a"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:45`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every live (non-archive, non-docs/reviews, non-docs/working) quote of the pr-prep size cap found by `rg -i 'outside .?docs/|size gate|size cap|size re-check|step 1a|400 (changed|code)|800 …'`; does not cover decision-log row 62 (deferred by design, Claim 14) or unrelated size caps (`scripts/canon-instance.py`'s benchmark limit, `guides/validation-gates.md` Gate 1b for self-improvement, `skills/dev-cycle` review-record path classes).
**Legibility-target:** for-orchestrator-synthesis

Main-side diff shows each said "outside `docs/`"; HEAD side: `workflows/pr-prep.md:155` "(counted with step 1a's command against its base, which leaves out the paths step 1a names)"; `guides/completion-signals.md:82` "(≤ 400 changed code lines, counted as step 1a counts them)"; `guides/pr-prep-quick-ref.md:11` "(count with pr-prep step 1a's command, which names what it leaves out)"; `skills/code-review/references/chat-synthesis.md:128` "(changed lines outside the paths that step leaves out)" and `:141-142` "(>400 changed lines, counted with that step's command)". `workflows/review-fix-loop.md:61` "Re-run step 1a's command after each iteration's fix commits". Other quotes (`workflows/pr-prep.md:247,290,470`, `guides/pr-prep-quick-ref.md:53`) say "step 1a's count/command" or "800 code lines" with no path list. No script counts unit size with the old pathspec: `rg -F -e 'exclude)docs' -e ':!docs'` outside docs/archive/runs hits only `workflows/pr-prep.md:91` and `scripts/archive-working-docs.sh:109-110` (a grep for references, not a size count).

**Evidence:** `workflows/pr-prep.md:155,247,290,470`, `guides/completion-signals.md:82`, `guides/pr-prep-quick-ref.md:11,53`, `skills/code-review/references/chat-synthesis.md:128,140-146`, `workflows/review-fix-loop.md:59-63`, `scripts/archive-working-docs.sh:109-110`

---

## Claim 10: "Mutation-checked: removing either exclusion fails case 2, dropping the `glob` magic or widening `*` to `**` fails case 3, removing the sentence fails case 1."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five named mutations plus removing `docs/` and renaming each backticked directory, each run against the real suite via `WORKFLOW_DIR`; does not establish that dropping `top` from an exclusion is caught (it is not — mutation `no-top` passes all three cases, because the suite runs the count from the repo root; the doc does not claim otherwise).
**Legibility-target:** for-orchestrator-synthesis

`$S/mutate.py` writes a mutated copy of `workflows/pr-prep.md` to `$S/mut/<kind>/`; `WORKFLOW_DIR=$S/mut/<kind> timeout 120 bats test/pr-prep-size-gate.bats` (cwd `$S`, 2026-12-02T07:53:13Z-07:53:20Z). Results (`$L/mutations.log`): base exit 0 (3 ok); `no-runs`, `no-output`, `no-docs` → `not ok 2`, exit 1; `no-glob`, `star2` → `not ok 3`, exit 1; `no-sentence`, `no-runs-name`, `no-output-name` → `not ok 1`, exit 1; `no-top` → exit 0.

**Evidence:** `test/pr-prep-size-gate.bats:42-75`, `$L/mutations.log`

---

## Claim 11: "Glob: `':(top,exclude,glob)test/skills/*/output/**'` so `*` stays inside one directory level; case 3 checks that an `output/` elsewhere, or two levels below `test/skills/`, still counts."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one-level matching of `*` and case 3's paths; does not cover paths under `test/skills/<dir>/output/` at any depth, which are excluded (by `**`, intended).
**Legibility-target:** for-orchestrator-synthesis

Per-path probe (`$S/probe-pathspec.sh`, 2026-12-02T07:52:35Z, exit 0, `$L/probe-pathspec.log`): `test/skills/a/b/output/j.md 1` (counted), `test/skills/output/k.md 1`, `test/skills/foo/output/h.md 0`, `test/skills/foo/output/deep/i.md 0`. Case 3 (`test/pr-prep-size-gate.bats:70`): `lines 3 test/skills/a/b/output/x.md   # two levels down: the glob's * is one level`.

**Evidence:** `workflows/pr-prep.md:91`, `test/pr-prep-size-gate.bats:66-75`, `$L/probe-pathspec.log`

---

## Claim 12: "Failure-pattern grep: no matches found" followed by "its one hit, FP-068 … matches only the word 'generated' and is unrelated"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:51-53`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the stated grep returns at HEAD and at 11057df9; does not judge the build-loop gate's acceptance of the value (the gate needs only a non-empty value, `scripts/build-loop.sh:1624-1625`).
**Legibility-target:** for-author

`rg -n -i 'size.?cap|size gate|pathspec|generated|numstat|line count' docs/failure-patterns.md` → one line, `210:- **FP-068** 2026-07-30 symptom:gate-artifacts-generated-then-deleted-with-worktree …` (same at 11057df9). The value "no matches found" is literally false; the next sentence states the one hit and why it is unrelated, so the conclusion (no failure pattern concerns the size count) holds. Precise version: "Failure-pattern grep: one unrelated match (FP-068)".

**Evidence:** `docs/failure-patterns.md:210`, `scripts/build-loop.sh:1624-1625`

---

## Claim 13: "`skills/dev-cycle/SKILL.md` was not edited (an In flight branch changes it). It does not quote the size cap …; its 'outside `docs/`' lines are the release question's path list (around 286) and the review-record gate's path classes (899-902)"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:74`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep result, the cited line roles and the existence of an in-flight branch that changes the file; does not establish which roadmap entry tracks that branch.
**Legibility-target:** for-orchestrator-synthesis

`rg -n -i 'size cap|step 1a|\b400\b|\b800 ' skills/dev-cycle/SKILL.md` prints nothing. `skills/dev-cycle/SKILL.md:286` "every path changed from C to M outside `docs/` on one line" (release list); `:899-900` "The `none` that counts paths outside `docs/`: \"no review record is committed that the gate could read, for a change to N paths outside `docs/`\"". `git diff --name-only 11057df9...feat/dev-cycle-one-decision-entries -- skills/dev-cycle/SKILL.md` lists the file. The branch does not touch it (`git diff main...HEAD --stat`).

**Evidence:** `skills/dev-cycle/SKILL.md:284-288,897-903`

---

## Claim 14: "Decision-log row 62 still says the cap is 'counted outside `docs/`' … The roadmap Idea's second half ('record the in-loop size re-check') is not part of this brief and stays open."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:75-76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 62's text and the brief's goal; does not establish whether the cycle has since filed the amendment.
**Legibility-target:** for-orchestrator-synthesis

`docs/decisions/log.md:85`: "hard size cap of ~400 changed code lines, counted outside `docs/`". The brief's Goal (`docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md:9`) names only step 1a's sentence and command; its "Out of scope" lists `docs/decisions/`.

**Evidence:** `docs/decisions/log.md:85`, `docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md:9,35-39`

---

## Claim 15: "Is the unit within pr-prep step 1a's size gate (≤ 400 changed code lines, counted as step 1a counts them) … ≤ 800 changed code lines by step 1a's count"

**Location:** `guides/completion-signals.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with step 1a and the absence of a restated path list; does not cover the guide's other checklists.
**Legibility-target:** for-orchestrator-synthesis

Quoted in Claim 9; the line names no directory. Limits 400/800 match `workflows/pr-prep.md:96` ("The gate fires above 400") and `workflows/review-fix-loop.md:61` ("~800 lines (twice the entry cap)").

**Evidence:** `guides/completion-signals.md:82`, `workflows/pr-prep.md:96`, `workflows/review-fix-loop.md:61`

---

## Claim 16: "unit ≤ 400 changed code lines (count with pr-prep step 1a's command, which names what it leaves out)"

**Location:** `guides/pr-prep-quick-ref.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that step 1a names its exclusions and the guide restates none; does not cover line 53 beyond Claim 9.
**Legibility-target:** for-orchestrator-synthesis

Step 1a names all three (`workflows/pr-prep.md:86`, "leaving out `docs/` … `test/skills/*/output/` … and `runs/` … The command's pathspec leaves out all three").

**Evidence:** `guides/pr-prep-quick-ref.md:11`, `workflows/pr-prep.md:86`

---

## Claim 17: "the unit's size as counted by `workflows/pr-prep.md` step 1a's command (changed lines outside the paths that step leaves out)"; rule 2 "(>400 changed lines, counted with that step's command)"

**Location:** `skills/code-review/references/chat-synthesis.md:128`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two cap quotes in the Next-action derivation; does not verify the rest of the derivation ladder.
**Legibility-target:** for-orchestrator-synthesis

Lines 128 and 140-146 read in full (rule 2 through its "split before iterating on fixes" end); neither restates a path list, and rule 2's later-pass carve-out points at `workflows/review-fix-loop.md` § Size re-check, which exists at `workflows/review-fix-loop.md:59`.

**Evidence:** `skills/code-review/references/chat-synthesis.md:128,140-146`, `workflows/review-fix-loop.md:59`

---

## Claim 18: "Pins pr-prep step 1a's size gate: the sentence … and the command's pathspec …. The command is read from workflows/pr-prep.md and run against a scratch repo, so removing an exclusion from the doc fails here"

**Location:** `test/pr-prep-size-gate.bats:3-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header's claims under the mutations of Claim 10; does not establish that the doc's cwd-independence (`:(top)`) is pinned (it is not, Claim 10's `no-top`).
**Legibility-target:** for-orchestrator-synthesis

`test/pr-prep-size-gate.bats:18` `COUNT_CMD=$(grep -F 'git diff --numstat "$BASE"...HEAD' "$PR_PREP")`; `:36-40` `run_count` writes it to `count.sh` and runs `(cd "$REPO" && BASE=main bash -- "$BATS_TEST_TMPDIR/count.sh")`. Mutation results in Claim 10. Suite is tagged `# @category fast` (`:2`) and collected by `scripts/run-tests.sh` (`find "$TEST_DIR" -name '*.bats'`, `scripts/run-tests.sh:217`). `scripts/hermeticity-lint --root .` (2026-12-02T07:53Z) exit 0, no line for this file.

**Evidence:** `test/pr-prep-size-gate.bats:1-40`, `scripts/run-tests.sh:217`, `$L/mutations.log`

---

## Claim 19: "pin_hermetic_git   # keeps the caller's git env, config, ignores and hooks out of the scratch repo" (and `pin_hermetic_locale`)

**Location:** `test/pr-prep-size-gate.bats:12-13`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers inherited `GIT_DIR`, a global config with `core.hooksPath` and `commit.gpgsign`, an XDG global ignore (`runs/`) and attributes (`*.sh -diff`, `*.md -diff`), and a template pre-commit hook; does not cover `GIT_EXTERNAL_DIFF` (the helper's comment says it leaves that set; `--numstat` output is unaffected by it).
**Legibility-target:** for-orchestrator-synthesis

`test/hooks/hermetic-git.bash:35-42`:

```bash
pin_hermetic_git() {
  local empty="$BATS_TEST_TMPDIR/hermetic-git-empty"
  mkdir -p "$empty" || return 1
  unset $(git rev-parse --local-env-vars)
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1
  export XDG_CONFIG_HOME="$empty" GIT_TEMPLATE_DIR="$empty"
}
```

(excerpt omits the shellcheck comment at :38; function ends :42 — read). `pin_hermetic_locale` (`test/lib/hermetic-env.bash:27-41`) exports the first installed of `C.utf8 C.UTF-8 en_US.utf8 en_US.UTF-8`, else `C`. Hostile-env run (`$S/hostile-env`, 2026-12-02T07:55:15Z, `$L/hostile.log`): with all of the above set, base → 3 ok, exit 0; `no-runs` mutation → `not ok 2`, exit 1 (so a global `runs/` ignore no longer masks a removed exclusion); the foreign repo named by `GIT_DIR` has no commits afterwards. The helper's header says "Load it from a suite in test/hooks/"; this suite is in `test/` and loads `hooks/hermetic-git`, which bats resolves relative to the suite (paraphrased — no quote available because this is bats `load` path resolution observed by the run succeeding, not a source line).

**Evidence:** `test/hooks/hermetic-git.bash:1-42`, `test/lib/hermetic-env.bash:27-41`, `$L/hostile.log`

---

## Claim 20: "The step 1a count line: the only `git diff --numstat "$BASE"...HEAD` in the doc."

**Location:** `test/pr-prep-size-gate.bats:17-20`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the literal match count at HEAD and that setup fails otherwise; does not cover the other `numstat` line in the doc, which uses `main...HEAD` and so does not match.
**Legibility-target:** for-orchestrator-synthesis

`grep -F 'git diff --numstat "$BASE"...HEAD' workflows/pr-prep.md` returns only line 91; `workflows/pr-prep.md:138` `LOC_TOTAL=$(git diff --numstat main...HEAD | …)` does not match. Setup fails on any other count: `:19-20` `[ "$(printf '%s\n' "$COUNT_CMD" | grep -c .)" -eq 1 ] || { echo "expected exactly one step 1a count line, got: $COUNT_CMD" >&2; return 1; }`.

**Evidence:** `workflows/pr-prep.md:91,138`, `test/pr-prep-size-gate.bats:17-20`

---

## Claim 21: "bats gives each test its own empty BATS_TEST_TMPDIR, removed afterwards."

**Location:** `test/pr-prep-size-gate.bats:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers bats 1.8.2 as installed here and the suite running clean three times in a row; does not cover runs with `--no-tempdir-cleanup`, which keep it.
**Legibility-target:** for-orchestrator-synthesis

`bats --version` → `Bats 1.8.2` (`BATS_TEST_TMPDIR` is per test since bats 1.4). Each test's `git init -q -b main .` in `$BATS_TEST_TMPDIR/repo` succeeded across the 12 runs in Claims 10 and 19, which a shared non-empty directory would not give cleanly for case 2 and case 3 both creating branch `unit` (paraphrased — no quote available because this is bats runtime behaviour inferred from repeated runs, not a source line).

**Evidence:** `test/pr-prep-size-gate.bats:21-27`, `$L/mutations.log`

---

## Claim 22: Expected counts — case 2 "`[ "$output" = "12" ]`", case 3 "`[ "$output" = "16" ]`"; case 3 comment "two levels down: the glob's * is one level"

**Location:** `test/pr-prep-size-gate.bats:51-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and the passing run; does not cover cwd-independence (all cases run from the repo root).
**Legibility-target:** for-orchestrator-synthesis

Case 2 counted files: `lines 7 scripts/tool.sh` + `lines 5 test/skills/foo/runner.bash` = 12 (docs, runs and two output dirs excluded). Case 3: `lines 9 scripts/output/gen.sh` + `lines 4 test/output/case.bats` + `lines 3 test/skills/a/b/output/x.md` = 16. Base run (2026-12-02T07:53:13Z, cwd `$S`, exit 0): `ok 2`, `ok 3` (`$L/mutations.log`).

**Evidence:** `test/pr-prep-size-gate.bats:51-75`, `$L/mutations.log`

---

## Claim 23: Step 1a's rule — "a path is left out when it sits in a directory that holds the record of an eval or review run rather than code the harness ships, which here is `test/skills/*/output/` (the skill-eval reports, stamps and transcripts the eval runner writes) and `runs/` (review-arm and cross-model run data, with the run scripts, probes and corpus fixtures of those runs, which review still reads but the count leaves out)"

**Location:** `workflows/pr-prep.md:86`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that nothing in the two directories is installed (`devcontainer-config/install.sh`), wired as a hook, or executed by a live script or the test runner, and the descriptions of their contents; does not cover `archive/benchmark/test/*.bats`, which name `runs/review-arms/crb-pipeline/run-host.sh` (a path absent at HEAD) and are outside `scripts/run-tests.sh`'s `test/` scope.
**Legibility-target:** for-orchestrator-synthesis

Installer: `devcontainer-config/install.sh:146` `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` — neither `runs` nor `test`. Live consumers outside archive/docs/runs read `runs/` only as data or as an output target: `test/lever-measurement-drift.bats:18` reads `results.md`; `scripts/cross-model-review.py:71` `--out runs/cross-model/abc123`; `test/skills/mode1-equiv.bats:475` lists transcripts; `test/skills/eval-helpers.bash:712` reads a fixture's `.transcript.jsonl`. No file outside `runs/`/`archive/`/`docs/` names any `runs/` script (`run-live.sh`, `debug-auth-host.sh`, `fc_index.py`, `fc_merge.py`, `shims/openai`, the `.mjs` probes): grep for each returned no live hit (paraphrased — no quote available because the claim covers absence of code). `runs/` contents match the parenthetical (Claims 7a/7b: launchers, shims, merge tools, `.mjs` probes, `.ts` corpus sources, and data). "The eval runner writes": Claim 6.

**Evidence:** `devcontainer-config/install.sh:146`, `test/lever-measurement-drift.bats:18-19`, `scripts/cross-model-review.py:71-74`, `test/skills/mode1-equiv.bats:475`, `test/skills/eval-helpers.bash:704-712`, `scripts/run-tests.sh:217`

---

## Claim 24: "The command's pathspec leaves out all three"; "':(top)' anchors every pathspec at the repository root, so the count is the same from any directory."

**Location:** `workflows/pr-prep.md:86-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers root `docs/`, root `runs/` and `test/skills/<one dir>/output/**` being excluded and nothing else among 18 probe paths, from six cwds; does not cover case-insensitive filesystems (`core.ignorecase`), untested here.
**Legibility-target:** for-orchestrator-synthesis

`$S/probe-pathspec.sh` (2026-12-02T07:52:35Z, exit 0; one harmless setup error writing a file named `docs` over the directory, `$L/probe-pathspec.log` line 1). Excluded: `docs/a.md`, `docs/sub/b.sh`, `runs/d.sh`, `runs/x/e.py`, `test/skills/foo/output/h.md`, `test/skills/foo/output/deep/i.md`, `test/skills/.hidden/output/q.md`. Counted: `scripts/docs/c.sh`, `test/runs/f.sh`, `scripts/runs/g.sh`, `test/skills/a/b/output/j.md`, `test/skills/output/k.md`, `test/output/l.sh`, `scripts/output/m.sh`, `skills/foo/output/n.md`, `test/skills/foo/outputs/o.md`, `runs.sh`, `Docs/p.md`. The doc's own line, run as a script from `.`, `docs`, `scripts/docs`, `test/skills/foo/output`, `runs/x`, `test`, prints `11` each time.

**Evidence:** `workflows/pr-prep.md:86-92`, `$L/probe-pathspec.log`

---

## Claim 25: "The unit is at most 400 changed code lines (counted with step 1a's command against its base, which leaves out the paths step 1a names)"

**Location:** `workflows/pr-prep.md:155`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with step 1a; does not cover the step 3/6 re-check items (Claim 9).
**Legibility-target:** for-orchestrator-synthesis

See Claim 9's quote; no path list restated.

**Evidence:** `workflows/pr-prep.md:86,155`

---

## Claim 26: "Re-run step 1a's command after each iteration's fix commits … Note each count in the body of the commit that follows it (`Size: <count> code lines against <BASE>`)."

**Location:** `workflows/review-fix-loop.md:61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the unchanged loop doc defers to step 1a's command and restates no path list; does not cover the in-flight Q-400 branch's edits to this file.
**Legibility-target:** for-orchestrator-synthesis

Whole § Size re-check read (`:59-63`); it links `pr-prep.md#1-gate-checks` and names no directory.

**Evidence:** `workflows/review-fix-loop.md:59-63`

---

## Claim 27: Commit a1d52f7a — "names the directories that hold only such output (test/skills/*/output/ and runs/)"

**Location:** `a1d52f7a` (commit message body)
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `runs/`'s contents at that commit; does not apply to `test/skills/*/output/`, which does hold only generated output (Claim 6), nor to HEAD's step 1a wording, which dropped "only" in dcbac065.
**Legibility-target:** for-author

`runs/` held 1,590 lines of scripts, shims, merge tools, probes and corpus sources (Claim 7a; `runs/` is unchanged on the branch). The doc at that very commit said so: `git show a1d52f7a:workflows/pr-prep.md` line 86 "`runs/` (review-arm and cross-model run data, with the small harness scripts that produced it)". The commit is already superseded by dcbac065 ("Step 1a now states the rule its list follows … says runs/ also holds harness scripts"); the message cannot change without a rewrite, so the fix, if any, is in the merge commit message. Not a fabrication; not added to the hallucination-pattern log.

**Evidence:** `git show a1d52f7a:workflows/pr-prep.md` (line 86), `git log -1 --format=%B a1d52f7a`

---

## Claim 28: Commit a1d52f7a — "Size: 0 code lines against main before this commit's own lines (data-only check of past units in the research doc)"

**Location:** `a1d52f7a` (commit message body)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line against step 1a's command at that commit; does not establish how any tool parses `Size:` lines.
**Legibility-target:** for-author

Running the step 1a line read from `git show a1d52f7a:workflows/pr-prep.md` against `main...a1d52f7a` (2026-12-02T07:52Z, exit 0) prints `86` (pr-prep.md 8, chat-synthesis 6, bats 68, two guides 2+2). "0 … before this commit's own lines" is literally true (the branch was empty before it) but is not the `Size: <count> code lines against <BASE>` form `workflows/review-fix-loop.md:61` asks for, and a reader of the first token sees 0. Precise version: "Size: 86 code lines against main (step 1a's command)". Already recorded as rubric row A5 (Fixed: dcbac065 states the real count).

**Evidence:** `workflows/review-fix-loop.md:61`, `git show a1d52f7a:workflows/pr-prep.md`, command output quoted here

---

## Claim 29: Commit dcbac065 — body ("Step 1a now states the rule …; chat-synthesis rule 2 points at step 1a without restating a partial list; the test shields git from the caller, pins the locale, takes an overridable WORKFLOW_DIR and pins the glob's one-level `*`; Research doc figures corrected; Pass-1 review reports and rubric added"), "Size: 96 code lines against main (step 1a's command)", "Notes: all six amber rows fixed"

**Location:** `dcbac065` (commit message)
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each sentence against the commit's diff, the Size count with the step 1a line read at that commit, and the rubric at that commit; does not re-verify pass-1 findings themselves.
**Legibility-target:** for-orchestrator-synthesis

Step 1a command at dcbac065 (same pathspec), run against `main...dcbac065`: `96` (bats 78, pr-prep 8, chat-synthesis 6, guides 4). `git show dcbac065` adds `load lib/hermetic-env`, `pin_hermetic_locale`, `unset $(git rev-parse --local-env-vars)`, `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, `WORKFLOW_DIR="${WORKFLOW_DIR:-…}"`, the `test/skills/a/b/output/x.md` case (13 → 16); chat-synthesis drops ", so review artifacts and generated output don't count"; adds four pass-1 reports and the rubric. The rubric at dcbac065 has six amber rows A1-A6, each `Fixed`, with A4 recorded as the "holds only" fix.

**Evidence:** `git show dcbac065`, `git show dcbac065:docs/reviews/code-review-rubric-2026-12-01-docs-size-cap-excludes-generated-output.md`

---

## Claim 30: Commit a0d39980 — body ("Step 1a names what runs/ holds besides data as 'the run scripts, probes and corpus fixtures of those runs'. The test uses the repo's pin_hermetic_git helper … so the caller's XDG ignore and attributes files and template hooks no longer reach the scratch repo. Pass-2 review reports added; rubric updated."), "Size: 93 code lines against main (step 1a's command)"

**Location:** `a0d39980` (commit message)
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each sentence against the diff, the isolation claim under a hostile caller environment, and the Size count; d8faba25 (the last commit) changes only `docs/` so the count at HEAD is also 93.
**Legibility-target:** for-orchestrator-synthesis

Count at a0d39980 and at d8faba25: `93` (bats 75, pr-prep 8, chat-synthesis 6, guides 4). Isolation: Claim 19's hostile-env run. Diff: `+load hooks/hermetic-git`, `+  pin_hermetic_git …`, inline unset/export removed; step 1a's parenthetical changes to "with the run scripts, probes and corpus fixtures of those runs"; adds four pass-2 reports and edits the rubric (`10 +-`).

**Evidence:** `git show a0d39980`, `$L/hostile.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 27** (commit `a1d52f7a` body): says `test/skills/*/output/` and `runs/` "hold only such output"; `runs/` holds ~1,590 lines of run scripts, shims, merge tools, probes and corpus code (the doc at that commit said so). Superseded in dcbac065; if anything, say so in the merge commit message.

### Stale
- none

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:21`): 58efb632's 246 counted lines are eval-helper, bats, expected-verdict, criteria and fixture changes; no runner changed.
- **Claim 7b** (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`): "harness scripts and shims (sh, py)" includes 118 lines of replicate-merge tools (`fc_merge.py`, `fc_index.py`).
- **Claim 12** (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:51`): "Failure-pattern grep: no matches found" while the grep has one (unrelated) hit, FP-068, which the next sentence names.
- **Claim 28** (commit `a1d52f7a` `Size:` line): states 0 "before this commit's own lines" instead of step 1a's count at the commit, 86 (already rubric row A5, Fixed).

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output/docs/reviews/code-fact-check-report-2026-12-01-size-cap-final-r3.md, structured per the code-fact-check skill.
- Answered: yes — all six requested claim groups checked; pathspec, mutations, git isolation, merge figures, attr pathspec and every commit's `Size:` count were executed in scratch repos.
- Out of scope: the pass-1/pass-2 review artifacts under `docs/reviews/` (context only); decision-log row 62 (deferred to the cycle by the brief); the hallucination-pattern log was not appended (the one Incorrect is a mismatch, not a fabricated symbol).
- Escalate: none blocking. Claims 4, 7b and 12 are one-phrase research-doc tightenings; Claims 27/28 are immutable commit messages already covered by later commits (and rubric A5). Unpinned, unclaimed: dropping `top` from an exclusion passes the suite (Claim 10 scope).
- Decisions I made: counted the merges up to the brief's base 11057df9, not current main 259d4d91; read "run scripts" in step 1a broadly enough to cover the `fc_*.py` merge tools (Verified), while holding the research doc's narrower "harness scripts and shims" to Mostly accurate.
