# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output`)
**Scope:** branch diff `git diff main...HEAD` on `docs/size-cap-excludes-generated-output` (6 files) plus the branch's commit message
**Checked:** 2026-12-01
Commit: a1d52f7a
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 28
**Summary:** 23 verified, 3 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Execution logs (scratch, outside the repo): `L=/tmp/claude-1000/-workspace/782cdb7e-6cdb-47e0-98a2-eb9958443d35/scratchpad/2026-12-01-size-cap-excludes-generated-output/pass1/fc/logs/`. Each file there starts with its timestamp and cwd and ends with `exit=N`. (`runs-inventory.txt` in that directory is a botched first attempt run from `test/`; disregard it, `inventory.txt` supersedes it.)

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 10 entries); no claim here matches a logged pattern, and no Incorrect verdict below is a fabricated symbol/API, so nothing is appended.

---

## Claim 1: "The owner's answer to Q-376 line B1 (2026-11-25 ...): \"I'd lean toward reports not counting toward cap size\""

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the quote and date exist in the archived owner answer; does not establish the owner's intent beyond the quoted line (e.g. whether "reports" was meant to include `runs/` harness code).
**Legibility-target:** for-orchestrator-synthesis

`docs/working/questions-archive.md:10973`: `- **Recorded 2026-11-25** (owner, in session): "B1: I'd lean toward reports not counting toward cap size. ...`

**Evidence:** `docs/working/questions-archive.md:10973`, `docs/roadmap.md:300`

---

## Claim 2: "Every first-parent merge to main since 2026-11-10 counted with step 1a's old command, those past 800" (and the six-row table of old/new counts)

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:13-24`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers completeness of the >800 list over first-parent merges on main since 2026-11-10 and every old/new figure in the table; does not establish counts for merges after main's 1a139a15 or for non-merge first-parent commits.

Command (cwd = worktree root, 2026-12-01T23:33:24-08:00, exit 0): for each `c`, `git diff --numstat $c^1 $c -- ':(top)' ':(top,exclude)docs/' | awk ...` (old) and the same with `':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**'` added (new). Output: `19650997 old=10865 new=0`, `4f1e4150 old=16087 new=0`, `eddcaf16 old=11630 new=0`, `358c2332 old=4092 new=0`, `58efb632 old=5284 new=246`, `7df8055c old=928 new=928` — all six rows match. A sweep of every `git log --first-parent --merges --since=2026-11-10 main` merge with the old command found exactly these six over 800 (paraphrased — no quote available because the sweep output is a loop over ~80 commits; only the six >800 lines printed). The 246 remainder of 58efb632 is runner/bats/fixture files under `test/skills/` outside `output/` (e.g. `67 0 test/skills/eval-helpers-graceful-decline.bats`), consistent with "plus runner and bats changes".

**Evidence:** `$L/merge-counts.txt`; `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:17-24`

---

## Claim 3: "The first four are the Idea's four data-only units. The board split, the one real code unit past 800, still counts in full, so the change does not hide the case decision-log row 62's revisit trigger watches."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the roadmap Idea names four data-only units and the board split as the one code unit past 800, and that the new count keeps 928 for it; does not establish the exact wording of row 62's revisit trigger (the roadmap paraphrases it as "two waivers in 14 days").
**Legibility-target:** for-orchestrator-synthesis

`docs/roadmap.md:298`: "By pr-prep step 1a's own count the board split (7df8055c) changed 928 lines outside `docs/` ... four data-only units (report output, review-arm runs) pass 800 on the literal count. That is one code unit past 800 in 14 days; a second before 2026-12-08 fires decision-log row 62's trigger". New count for 7df8055c is 928 (Claim 2).

**Evidence:** `docs/roadmap.md:298-300`, `$L/merge-counts.txt`

---

## Claim 4: "`test/skills/*/output/` holds only `.report.md`, `.stamp` and `.transcript.jsonl` files (179 + 179 + 14 tracked), all written by the skill-eval runners."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:52`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked files at HEAD and the writer of each suffix; does not establish that untracked `.failed` files (which the runner also writes into `output/`) never get committed.
**Legibility-target:** for-orchestrator-synthesis

Command `git ls-files 'test/skills/*/output/**' | grep -oE '\.(report\.md|stamp|transcript\.jsonl)$' | sort | uniq -c` (cwd worktree root, 2026-12-01T23:33:29-08:00, exit 0): `179 .report.md`, `179 .stamp`, `14 .transcript.jsonl`, `untyped: 0`. Every tracked `output/` directory in the repo is under `test/skills/<skill>/` (23 skills). The writer is `test/skills/generate-reports.bash`:

```bash
# test/skills/generate-reports.bash:108,178-179,192
OUTPUT_DIR="$SCRIPT_DIR/${SKILL}/output"
  local report_path="$OUTPUT_DIR/${fixture_name}.report.md"
  local transcript_path="$OUTPUT_DIR/${fixture_name}.transcript.jsonl"
  local stamp_path="$OUTPUT_DIR/${fixture_name}.stamp" stamp
```

It also writes `<fixture>.failed` (`test/skills/generate-reports.bash:16,185`); none is tracked.

**Evidence:** `$L/inventory.txt`, `test/skills/generate-reports.bash:11-17,108,172-192`

---

## Claim 5a: "`runs/` holds review-arm and cross-model run data (md, txt, json, log, jsonl, out; about 780 files)."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:53`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of tracked data files by those six extensions; does not establish that the other 34 files in `runs/` are all scripts (some are `.html` evidence and extensionless probe logs).
**Legibility-target:** for-orchestrator-synthesis

`git ls-files runs/ | grep -cE '\.(md|txt|json|log|jsonl|out)$'` → `777`; `git ls-files runs/ | wc -l` → `811` (top dirs: `review-arms` 779, `cross-model` 23, `dd-cross-model-2026-07-30` 9).

**Evidence:** `$L/inventory.txt`

---

## Claim 5b: "It also holds a few harness scripts and corpus fixture code (run-host.sh, shims, .ts/.js corpus files; under 900 lines in all)."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:53`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers total line counts of tracked code-extension files under `runs/`; does not establish which of them are "harness" versus "corpus" by intent.
**Legibility-target:** for-author

Command (cwd worktree root, 2026-12-01T23:33:29-08:00, exit 0): `for e in sh py mjs ts js tsx; do git ls-files "runs/**.$e" | xargs cat | wc -l; done` → `sh 542`, `py 315`, `mjs 274`, `ts 403`, `js 22`, `tsx 34` = 1590 lines. The sentence explicitly includes ".ts/.js corpus files": sh+py+ts+js alone is 1282; sh+py (the harness scripts and shims) is 857, which is the only reading under 900. The research doc's Design-choices row repeats the figure ("run harness scripts under `runs/` (under 900 lines today)", line 65), which is true only for sh+py. Fix: "about 1,600 lines in all (about 860 of them harness scripts and shims)", or narrow the sentence to the scripts.

**Evidence:** `$L/inventory.txt`; `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:53,65`

---

## Claim 6: "`workflows/review-fix-loop.md` already links to step 1a (out of scope)."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that review-fix-loop's size re-check defers to step 1a's command rather than restating "outside docs/"; does not establish other files outside the four edited ones are free of restatements beyond the grep in Claim 12's evidence.
**Legibility-target:** for-orchestrator-synthesis

`workflows/review-fix-loop.md:61`: "[pr-prep step 1a](pr-prep.md#1-gate-checks) caps a unit at ~400 code lines ... Re-run step 1a's command after each iteration's fix commits". An `rg 'outside \`docs/\`'` over the repo (excluding `docs/`, `runs/`, outputs) finds only `skills/dev-cycle/SKILL.md` lines unrelated to the cap.

**Evidence:** `workflows/review-fix-loop.md:61,63`

---

## Claim 7: "Mutation-checked: removing either exclusion fails case 2, removing the sentence fails case 1."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named mutations on a scratch copy of `test/` and `workflows/pr-prep.md`; does not establish that every behavior-changing pathspec mutation fails (see Claim 8).
**Legibility-target:** for-orchestrator-synthesis

Each mutation copied `test/pr-prep-size-gate.bats` and `workflows/pr-prep.md` to a scratch dir, patched the doc, and ran `timeout 120 bats test/pr-prep-size-gate.bats` (cwd scratch `mut/`, 2026-12-01T23:32:43-08:00): drop `':(top,exclude)runs/'` → `not ok 2`, exit 1; drop the `test/skills/*/output/**` exclusion → `not ok 2`, exit 1; reword the "do not count" sentence → `not ok 1`, exit 1; drop the `` `runs/` `` mention → `not ok 1`, exit 1.

**Evidence:** `$L/mutations.txt`

---

## Claim 8: "Glob: `':(top,exclude,glob)test/skills/*/output/**'` so `*` stays inside one directory level; an `output/` elsewhere (case 3) still counts."

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's matching with and without the `glob` magic and what case 3 exercises; does not establish behavior on git versions other than the sandbox's.
**Legibility-target:** for-author

Both halves are true: with `glob` magic, `test/skills/a/b/output/c.md` still counts (`4 0 test/skills/a/b/output/c.md` in the probe), and without it the same file is excluded (absent from `pathspec-noglob.txt`), so `glob` is what keeps `*` to one level. But case 3 (`scripts/output/gen.sh`, `test/output/case.bats`, `test/pr-prep-size-gate.bats:62-63`) does not exercise that property: neither path matches `test/skills/*/output/**` under either matching mode. Mutations "drop the `glob` magic" and "change `*` to `**`" both leave all three bats tests passing (exit 0). The sentence, placed in the paragraph about the pin, reads as if case 3 guards the glob choice; tighten to "case 3 checks that `output/` outside `test/skills/` still counts; nothing pins the one-level `*`" (or add a `test/skills/a/b/output/` path to case 3).

**Evidence:** `$L/pathspec-probe.txt`, `$L/pathspec-noglob.txt`, `$L/mutations.txt` (sections `drop-glob-magic`, `nested-glob`), `test/pr-prep-size-gate.bats:60-68`

---

## Claim 9: "Failure-pattern grep: ... its one hit, FP-068 (gate artifacts deleted with a worktree), matches only the word \"generated\""

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:75-77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated grep over `docs/failure-patterns.md`; does not establish that no failure pattern concerns the size count under other wording.
**Legibility-target:** for-orchestrator-synthesis

`rg -n -i 'size.?cap|size gate|pathspec|generated|numstat|line count' docs/failure-patterns.md` (cwd worktree root, 2026-12-01T23:34:07-08:00, exit 0) → one line: `210:- **FP-068** 2026-07-30 symptom:gate-artifacts-generated-then-deleted-with-worktree ...`.

**Evidence:** `$L/misc-greps.txt`, `docs/failure-patterns.md:210`

---

## Claim 10a: "`skills/dev-cycle/SKILL.md` ... does not quote the size cap"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:98`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers grep hits for "size cap", "size gate", "step 1a" and 400/800-line phrasing in the skill; does not establish the skill on the In-flight branch the doc mentions.
**Legibility-target:** for-orchestrator-synthesis

`rg -n -i '(400|800) (changed )?(code )?lines|size gate|size cap'` and `grep -n -i -E 'size cap|step 1a'` return no line in `skills/dev-cycle/SKILL.md` (paraphrased — no quote available because the claim covers absence of matching grep results).

**Evidence:** `skills/dev-cycle/SKILL.md` (no matching lines)

---

## Claim 10b: "its \"outside `docs/`\" lines (around 286 ...) are about the review-record gate's path classes"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:98`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what line 286's "outside `docs/`" refers to; does not change the doc's conclusion that the skill needs no edit for this rule (line 286 is not about the size cap either).
**Legibility-target:** for-author

```
# skills/dev-cycle/SKILL.md:285-287
   other merges; the routine rest (cycle lands, records only) as a count; THE LOG's command,
   for whoever wants the full list; every path changed from C to M outside `docs/` on one
   line, each in backticks, comma-separated (the image carries none of `docs/`: give its
```
(excerpt ends :287; the enclosing list item about the release question's entry body continues — read through :288)

Line 286 belongs to the release/image question entry (paths changed between C and M), not the review-record gate. Low stakes: the "no change needed" conclusion holds. Fix: "line 286 lists release-image paths; 899-902 are the review-record gate's path classes."

**Evidence:** `skills/dev-cycle/SKILL.md:280-288`

---

## Claim 10c: "... and 899-902 ... are about the review-record gate's path classes"

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:98`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers lines 899-902; does not establish other "docs/" mentions in the skill.
**Legibility-target:** for-orchestrator-synthesis

`skills/dev-cycle/SKILL.md:899-900`: "outside `docs/`: \"no review record is committed that the gate could read, for a change to N paths outside `docs/`\"".

**Evidence:** `skills/dev-cycle/SKILL.md:895-903`

---

## Claim 11: "Decision-log row 62 still says the cap is \"counted outside `docs/`\""

**Location:** `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:99`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 62's lead sentence; does not establish whether its later amendments mention generated output (they do not in the part read).
**Legibility-target:** for-orchestrator-synthesis

`docs/decisions/log.md:85`: "| 62 | 2026-09-28 | **Every review unit has a hard size cap of ~400 changed code lines, counted outside `docs/`, checked before the review-fix loop starts (pr-prep step 1a).**"

**Evidence:** `docs/decisions/log.md:85`

---

## Claim 12: "Is the unit within pr-prep step 1a's size gate (≤ 400 changed code lines, counted as step 1a counts them) ... (≤ 800 changed code lines by step 1a's count ...)"

**Location:** `guides/completion-signals.md:82`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency of the 400/800 limits and the count reference with `workflows/pr-prep.md` step 1a and the size re-check; does not establish other guides beyond the grep below.
**Legibility-target:** for-orchestrator-synthesis

Matches `workflows/pr-prep.md:86` ("hard cap: ~400 code lines") and `workflows/pr-prep.md:290` ("at most 800 changed code lines (step 1a's command ..."). A repo grep for `(400|800) ... lines|size gate|size cap` outside `docs/`/`runs/`/outputs finds no other place restating "outside `docs/`" for this cap; `guides/validation-gates.md:48-52` is a separate 500-line Gate 1b of the self-improvement script, not step 1a.

**Evidence:** `guides/completion-signals.md:82`, `workflows/pr-prep.md:86,290`, `guides/validation-gates.md:48-52`

---

## Claim 13: "unit ≤ 400 changed code lines (count with pr-prep step 1a's command, which names what it leaves out)"

**Location:** `guides/pr-prep-quick-ref.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that step 1a names its exclusions; does not establish the quick-ref's other items.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:86` names `docs/`, `test/skills/*/output/` and `runs/`, and ends "The command's pathspec leaves out all three".

**Evidence:** `guides/pr-prep-quick-ref.md:11`, `workflows/pr-prep.md:86`

---

## Claim 14: "the unit's size as counted by `workflows/pr-prep.md` step 1a's command (changed lines outside the paths that step leaves out)" and rule 2 "(>400 changed lines, counted with that step's command, so review artifacts and generated output don't count)"

**Location:** `skills/code-review/references/chat-synthesis.md:133,140-142`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that review artifacts (under `docs/reviews/`) and generated output (`test/skills/*/output/`, `runs/`) are excluded by step 1a's pathspec; does not establish how the synthesis agent obtains the count at runtime.
**Legibility-target:** for-orchestrator-synthesis

`workflows/pr-prep.md:91`: `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk ...`. The rest of rule 2 (`chat-synthesis.md:143-150`, read) is unchanged and consistent.

**Evidence:** `skills/code-review/references/chat-synthesis.md:131-150`, `workflows/pr-prep.md:91`

---

## Claim 15: "The command is read from workflows/pr-prep.md and run against a scratch repo, so removing an exclusion from the doc fails here"

**Location:** `test/pr-prep-size-gate.bats:3-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers removal of either the `runs/` or the `test/skills/*/output/**` exclusion; does not establish that weakening the glob (dropping `glob` magic or widening `*`) fails (it does not; see Claim 8), nor that removing `docs/` fails (case 2 includes a docs file, so it would, but that mutation was not run).
**Legibility-target:** for-orchestrator-synthesis

Unmutated run: `timeout 120 bats test/pr-prep-size-gate.bats` (cwd worktree root, 2026-12-01T23:32:35-08:00) → `ok 1`, `ok 2`, `ok 3`, exit 0. Mutations dropping each exclusion → `not ok 2`, exit 1 (Claim 7). The command is taken from the doc by `COUNT_CMD=$(grep -F 'git diff --numstat "$BASE"...HEAD' "$PR_PREP")` (`test/pr-prep-size-gate.bats:12`) and run as a script file (`:21-23`).

**Evidence:** `$L/bats-run.txt`, `$L/mutations.txt`, `test/pr-prep-size-gate.bats:8-24`

---

## Claim 16: "The step 1a count line: the only `git diff --numstat \"$BASE\"...HEAD` in the doc."

**Location:** `test/pr-prep-size-gate.bats:11`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's `workflows/pr-prep.md`; the setup assertion at `:13-14` enforces it for future edits.
**Legibility-target:** for-orchestrator-synthesis

`grep -nF 'git diff --numstat "$BASE"...HEAD' workflows/pr-prep.md` → one line, `91:`.

**Evidence:** `$L/misc-greps.txt`, `workflows/pr-prep.md:91`

---

## Claim 17: "bats gives each test its own empty BATS_TEST_TMPDIR, removed afterwards."

**Location:** `test/pr-prep-size-gate.bats:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers bats-core ≥1.4 default behavior (sandbox has Bats 1.8.2); does not establish behavior under `--no-tempdir-cleanup` or older bats.
**Legibility-target:** for-orchestrator-synthesis

`bats --version` → `Bats 1.8.2`; bats-core uses `BATS_TEST_TMPDIR` as a per-test dir (`/usr/lib/bats-core/test_functions.bash:238`: `mktemp "${BATS_TEST_TMPDIR}/separate-stderr-XXXXXX"`). Cleanup-after-test is paraphrased — no quote available because it is documented bats-core behavior and the cleanup lives in bats' exec harness, not read end-to-end here. Two tests each running `git checkout -q -b unit` without collision is consistent with per-test fresh dirs.

**Evidence:** `/usr/lib/bats-core/test_functions.bash:238`, `$L/bats-run.txt`

---

## Claim 18: Expected counts `12` (case 2) and `13` (case 3)

**Location:** `test/pr-prep-size-gate.bats:45-58,60-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic and the bats run; does not establish counts for modified (rather than added) files.
**Legibility-target:** for-orchestrator-synthesis

Case 2 counted files: `lines 7 scripts/tool.sh` + `lines 5 test/skills/foo/runner.bash` = 12; excluded: `docs/working/notes.md` (100), `runs/.../results.md` (200), `runs/.../run-host.sh` (50), `test/skills/foo/output/...report.md` (300), `test/skills/bar/output/tc-2.stamp` (40). Case 3: `lines 9 scripts/output/gen.sh` + `lines 4 test/output/case.bats` = 13. Both tests `ok` (exit 0).

**Evidence:** `test/pr-prep-size-gate.bats:47-57,62-67`, `$L/bats-run.txt`

---

## Claim 19: "`test/skills/*/output/` (the skill-eval reports, stamps and transcripts the eval runner writes)"

**Location:** `workflows/pr-prep.md:86`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked contents and the writer (`test/skills/generate-reports.bash`, Claim 4); does not establish that the directory "holds only such output" for untracked `.failed` markers, which are also runner output.
**Legibility-target:** for-orchestrator-synthesis

See Claim 4: 179 `.report.md`, 179 `.stamp`, 14 `.transcript.jsonl`, 0 other; all written by `generate-reports.bash` (`:178-192`).

**Evidence:** `$L/inventory.txt`, `test/skills/generate-reports.bash:108,178-192`

---

## Claim 20: "`runs/` (review-arm and cross-model run data, with the small harness scripts that produced it)"

**Location:** `workflows/pr-prep.md:86`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tracked file mix under `runs/`; does not establish the provenance of each code file.
**Legibility-target:** for-author

777 of 811 files are run data (Claim 5a), and the harness scripts (`run-host.sh`, `run-cubic.sh`, `run-live.sh`, `fc_merge.py`, Python shims; 857 lines, largest 181) fit "small harness scripts". But `runs/` also holds code that did not produce the data: corpus/evidence sources such as `runs/review-arms/e8-evidence-pipeline/mfc-hygiene/evidence/r2-scratch-lib-test-source.ts` (168 lines), `.mjs` probes (274 lines), a `.tsx` layout and `.html` page captures (paraphrased — no quote available because the claim is about directory contents, listed in the inventory log). The research doc itself calls these "corpus fixture code". Tighten to "with the small harness scripts and corpus fixtures from those runs".

**Evidence:** `$L/inventory.txt`; `runs/review-arms/e7-fable-3x/run-host.sh`, `runs/review-arms/e8-evidence-pipeline/mfc-hygiene/evidence/r2-scratch-lib-test-source.ts`

---

## Claim 21: "The command's pathspec leaves out all three" / the pathspec excludes exactly `docs/`, `runs/` and `test/skills/*/output/`

**Location:** `workflows/pr-prep.md:86,91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers top-level `runs/` only, one-level `test/skills/<x>/output/` at any depth below it, and non-matches for look-alikes; does not establish behavior on git versions other than the sandbox's.
**Legibility-target:** for-orchestrator-synthesis

Scratch repo probe (cwd `$L/../pathspec-repo`, 2026-12-01T23:32:29-08:00, exit 0) with files in 11 paths, running the doc's four pathspecs: excluded — `test/skills/foo/output/a.report.md`, `test/skills/foo/output/sub/b.md`, `runs/x/f.md`, `docs/j.md`; counted — `runsx/h.md`, `scripts/output/e.sh`, `sub/runs/g.md`, `test/output/d.bats`, `test/skills/a/b/output/c.md`, `test/skills/foo/outputs/k.md`, `test/skills/output/i.md`. So `':(top,exclude)runs/'` excludes only top-level `runs/`, and the glob excludes exactly `test/skills/<one segment>/output/**`. In the real repo all 372 tracked `output/` files sit under `test/skills/<skill>/output/` (Claim 4).

**Evidence:** `$L/pathspec-probe.txt`, `workflows/pr-prep.md:91`

---

## Claim 22: "':(top)' anchors every pathspec at the repository root, so the count is the same from any directory."

**Location:** `workflows/pr-prep.md:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs from the repo root, `test/skills/foo/` and `sub/` in the scratch repo, and from `test/` in the worktree; does not establish behavior outside the work tree.
**Legibility-target:** for-orchestrator-synthesis

Scratch probe: identical numstat lists from root and `test/skills/foo/`; total 1500 from `sub/` (= 128+16+64+8+4+1024+256). In the worktree, the doc's command run from `test/` (2026-12-01T23:33:24-08:00, exit 0) prints `86`, equal to the root count of this branch.

**Evidence:** `$L/pathspec-probe.txt`, `$L/branch-count.txt`

---

## Claim 23: "The unit is at most 400 changed code lines (counted with step 1a's command against its base, which leaves out the paths step 1a names)"

**Location:** `workflows/pr-prep.md:155`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with step 1a (`:86-91`); does not establish the remaining completion criteria.
**Legibility-target:** for-orchestrator-synthesis

Step 1a names `docs/`, `test/skills/*/output/`, `runs/` (`workflows/pr-prep.md:86`) and the pathspec at `:91` excludes them.

**Evidence:** `workflows/pr-prep.md:86-91,155`

---

## Claim 24: Commit a1d52f7a summary: "Step 1a now says generated report output and review-run data do not count (Q-376 line B1), names the directories ..., and its command's pathspec excludes them. The other places that restated \"outside docs/\" point at step 1a. New test/pr-prep-size-gate.bats runs the doc's own count line against a scratch repo." and "Notes: directory list over extension list or .gitattributes marker (research doc, Path A)."

**Location:** `git log main..HEAD` (commit a1d52f7a)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit body's description of the diff against the diff itself; does not re-verify claims covered in Claims 12-23.
**Legibility-target:** for-orchestrator-synthesis

The diff changes `workflows/pr-prep.md:86,90-91,155`, `guides/completion-signals.md:82`, `guides/pr-prep-quick-ref.md:11`, `skills/code-review/references/chat-synthesis.md:133,140-142`, and adds `test/pr-prep-size-gate.bats`; the research doc's table at `:59-65` picks Path A over B (extension list) and C (`.gitattributes`). The branch has one commit (`git rev-list --count main..HEAD` → 1).

**Evidence:** `workflows/pr-prep.md:86-91`, `docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:59-65`

---

## Claim 25: "Size: 0 code lines against main before this commit's own lines (data-only check of past units in the research doc)"

**Location:** `git log main..HEAD` (commit a1d52f7a body)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this unit's step 1a count; does not establish how the build loop parses `Size:` lines.
**Legibility-target:** for-author

Literally true (the branch has one commit, so nothing precedes it), but the `Size:` line does not state the unit's own count, which is what a reader checks against the 400 cap. Step 1a's command on this branch prints `86` (cwd `test/`, 2026-12-01T23:33:24-08:00, exit 0): `4 4 workflows/pr-prep.md`, `68 0 test/pr-prep-size-gate.bats`, `3 3` chat-synthesis, `1 1` in each of the two guides (the research doc is under `docs/`, so it does not count). The parenthetical "data-only check of past units" does not describe this unit. Tighten to `Size: 86 code lines against main (step 1a's command)`.

**Evidence:** `$L/branch-count.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5b** (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:53`, also `:65`): code under `runs/` is ~1,590 lines (sh 542, py 315, mjs 274, ts 403, js 22, tsx 34), not "under 900"; only sh+py (857) is under 900. Fix the figure or narrow the sentence to harness scripts and shims.
- **Claim 10b** (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:98`): `skills/dev-cycle/SKILL.md:286`'s "outside `docs/`" is the release-question path list, not the review-record gate (899-902 are). Conclusion unaffected.

### Stale
- none

### Mostly Accurate
- **Claim 8** (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:71`): `glob` magic does keep `*` to one level, but case 3 doesn't test that; dropping `glob` or widening `*` to `**` leaves all tests green. Say so, or add a `test/skills/a/b/output/` path to case 3.
- **Claim 20** (`workflows/pr-prep.md:86`): `runs/` also holds corpus/evidence code (.ts test sources, .mjs probes, .tsx, .html captures) that did not "produce" the data; add "and corpus fixtures".
- **Claim 25** (commit a1d52f7a `Size:` line): states 0 "before this commit's own lines" instead of the unit's count, 86 by step 1a.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output/docs/reviews/code-fact-check-report-2026-12-01-size-cap-pass1.md, structured per the code-fact-check skill.
- Answered: yes — all seven claim groups checked, the pathspec, table, test and mutations executed in scratch repos.
- Out of scope: the hallucination-pattern log was not appended (no fabricated-symbol Incorrects; brief allows only this report file to be written).
- Escalate: the glob single-level property is unpinned by any test (Claim 8): a critic or the author may want a case-3 path under `test/skills/a/b/output/`.
- Decisions I made: Read "under 900 lines in all" as covering every file type the parenthetical lists (incl. .ts/.js), not only sh+py; the alternative reading (harness scripts only) would make it Verified.
