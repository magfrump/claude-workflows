# Code Fact-Check Report

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-2026-12-22-merge-entry-open-points`)
**Commit:** 7c56d451
**Scope:** `git diff main...HEAD` on feat/merge-entry-open-points, `docs/reviews/` left out, plus the three commit messages
**Checked:** 2026-12-22
**Total claims checked:** 35
**Summary:** 22 verified, 6 mostly accurate, 1 stale, 6 incorrect, 0 unverifiable

The six Incorrect verdicts have one root cause. The skill's git command dropped the draft's `--sparse`, and it then misses a merge of main that kept the branch's own side, once main has moved past the commit that was merged. The author's test and most of its evidence never put main in that position.

**Execution provenance (all `executed` claims).** Scripts and raw output are in `LOGS` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-merge-entry-open-points/fc-final.logs.4vm6fc/`.
- Each run was `bash fcf_N.sh > fcf_N.log 2>&1`, started in LOGS. Each script first makes and enters its own `fc-final.*` scratch directory.
- Exit code was 0 for N = 1, 2, 5, 6, 7, 9, 10, 11 and 12. The exit code of fcf_3 was not recorded; its last probe (the "containing merge" lines) errored and is not used here.
- Times were 2026-12-23T04:25Z to 04:29Z, with git 2.39.5.
- Inner exit codes, such as the mutated tests' `exit 1`, are printed in the logs.

"Same tree" below always means the tree outside `docs/reviews/` and `docs/working/`.

---

## Claim 1: "merge entries' `Open points` line added to the register and the success test"; "in place of `Why it's yours` (step 7 of `skills/dev-cycle/SKILL.md`)"

**Location:** `docs/audiences/owner.md:21-22`, `:54-57`, `:138-140`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both places name the line and that step 7 says the same; does not establish that readers can use the line.
**Legibility-target:** for-orchestrator-synthesis

Step 7 says "in place of the grammar's `**Why it's yours:**` line" (`skills/dev-cycle/SKILL.md:977-978`). The success test now reads "`If you say no`, a merge entry's `Open points` line and the table alone" (`docs/audiences/owner.md:138-139`).

**Evidence:** `docs/audiences/owner.md:21-22`, `docs/audiences/owner.md:54-57`, `docs/audiences/owner.md:138-140`, `skills/dev-cycle/SKILL.md:976-978`

---

## Claim 2: The F21 row equals the text in the threat-model refresh doc

**Location:** `docs/working/plan-build-loop-handoff.md:148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte equality of the one `| F21 |` row and that log rows 53 and 88 support "no Claude Code sandbox"; does not re-test the container's bounds.
**Legibility-target:** for-orchestrator-synthesis

`diff` of the two rows is empty, and the plan has exactly one such row. Row 88 opens "cc-isolated keeps no Claude Code Bash sandbox" (`docs/decisions/log.md:111`).

**Evidence:** `docs/working/plan-build-loop-handoff.md:148`, `docs/decisions/log.md:76`, `docs/decisions/log.md:111`, `LOGS/fcf_12.log`

---

## Claim 3: "`...threat-model-checks-refresh.md` replaces checks C2, C3 and C8 and row R2 here; read it first."

**Location:** `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four parts named; does not establish that they are the only parts replaced. The target also replaces three places that repeat R2's old bound (the "4-7 | R2" script line, a clause of §6's Scope bullet, the R2 clause of "Worth raising when filing") and row R8's trigger.
**Legibility-target:** for-orchestrator-synthesis

The target's own headline is the same list: "checks C2, C3 and C8 in its §4, and row R2 of its §3". It lists the others itself, so a reader who follows the pointer finds them.

**Evidence:** `docs/working/research-2026-12-22-threat-model-checks-refresh.md:3`

---

## Claim 4: "Nothing that runs reads the new line: `--approved` reads the heading and the answer, `--check-answer` the answer. The new test case runs `--check-answer` on entries that hold the line."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `scripts/`, `hooks/` and `workflows/`; does not cover sessions that read entries as prose.
**Legibility-target:** for-orchestrator-synthesis

A grep for `Open points` in those directories prints nothing. `approval()` tests the `check_answer` result, then `[[ "$ANSWER_HEADING" == "$1 · $s" ]]` (`scripts/build-loop.sh:1990-2015`). The test's three specimens each return `keep Q-120`.

**Evidence:** `scripts/build-loop.sh:1990-2015`, `test/scripts/build-loop-orchestrator.bats:1704-1713`, `LOGS/fcf_9.log`, `LOGS/fcf_6.log`

---

## Claim 5: "the Q-487 merge (6977b1a4) changed the skill. It touched none of the sentences this unit edits, and the draft's anchors are all still there."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 6977b1a4's diff of `skills/dev-cycle/SKILL.md`; does not cover later merges to main (none of them touches the skill either).
**Legibility-target:** for-orchestrator-synthesis

That diff (12 lines added, 7 removed) changes the release paste, section 7c, the GATE_CODE regex and the record template (paraphrased — no quote available because the change is spread over six hunks). It changes none of the four edited clauses.

**Evidence:** `skills/dev-cycle/SKILL.md:926`, `skills/dev-cycle/SKILL.md:929`

---

## Claim 6: "Every rule of the draft holds, or its loss is named below."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:18`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one draft rule, that a merge resolved by hand counts even when it kept the branch's side; the other rules are checked in Claims 14 and 25-27.
**Legibility-target:** for-author

The draft lists merges with `log --first-parent --merges --sparse --remerge-diff` (`docs/working/research-2026-12-22-single-live-option-entries.md:220-222`). Its Gotchas say why: "`--sparse`, without which git skips a merge that kept the branch's own side of every conflict (d6395450 is a real case)" (`:314`). The new command loses such merges when main has moved on (Claim 24a). Neither "Departures" nor "Known limits" names that loss, and the departure note says there is none (Claim 13a).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:220-222`, `docs/working/research-2026-12-22-single-live-option-entries.md:314`, `LOGS/fcf_1.log`, `LOGS/fcf_9.log`

---

## Claim 7: Option b "Finds what the draft's finds: yes"; "b is shorter and never worse on the evidence below."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:40`, `:44`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each command finds; "shorter" is true, and the two agree on all 68 replayed build-loop tips (Claim 19).
**Legibility-target:** for-author

On `d6395450^1..d6395450`, the last row of the doc's own evidence table, with the doc's stated base `MERGE^1` (79c8a6a6f, the first parent of dfc78e9ab, which brought it to main):
- the skill's command prints nothing;
- the draft's merge command prints `d63954508` and one `diff --git` line;
- the skill's command with `--sparse` added prints it too.

So b is worse on that row.

**Evidence:** `LOGS/fcf_9.log`, `LOGS/fcf_2.log`

---

## Claim 8: "`git diff STAMP TIP` ... also counts what a merge of main brought in (78 files outside `docs/` on Q-480)"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count for tip 822bfd9a1f5d with its go-ahead-probe rubric's stamp 67c7415b; does not re-check that none of the 78 came from the loop's own commits.
**Legibility-target:** for-orchestrator-synthesis

The run printed `outside-docs=78`.

**Evidence:** `LOGS/fcf_9.log`

---

## Claim 9: "S2: cost scales with what is loaded each cycle"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:46`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrase of S2 only; does not judge the choice it supports.
**Legibility-target:** for-author

S2 reads "Cost scales by passes, tasks and rounds: add no new mandatory agent dispatch per pass and no more than about 30 lines to always-loaded context" (`docs/constraints.md:16`, excerpt; the line goes on with an "unless" clause — read). The precise version is that S2 limits agent dispatches and always-loaded context. A skill loaded each cycle is an extension of that, not S2's own words.

**Evidence:** `docs/constraints.md:16`

---

## Claim 10: Sizes: 46 net lines, 4,093 bytes, 51 added and 5 removed, 124,407 to 128,500; paragraph 44 lines and 3,871 bytes (42 and 3,565 before review); draft 46 and 3,925

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:50-51`, `:98`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every size figure at 782b3b75, cbab1902 and 7c56d451, the paragraph counted without its trailing blank line; does not cover token counts.
**Legibility-target:** for-orchestrator-synthesis

`wc` gives 124407 and 128500 bytes, and `--numstat` gives 51 and 5. The paragraph with its trailing blank line is 45/3872 now and 43/3566 at cbab1902. The draft block is 46/3925.

**Evidence:** `LOGS/fcf_5.log`, `skills/dev-cycle/SKILL.md:976-1019`

---

## Claim 11: "Each of the seven has a case among the design doc's 26 entries: ... 'removes' (Q-462), 'not undone by a revert' (Q-467) and 'other' (Q-452). Settled points have Q-486."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the design doc's table; does not re-derive that table from the entries.
**Legibility-target:** for-orchestrator-synthesis

The table's rows read "unreviewed, removes" (Q-462), "unreviewed (document), limit, not undone by a revert" (Q-467) and "limit, other" (Q-452). Q-486 reads "none: Q-484 [2] settled its gap".

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md` ("The entries" table)

---

## Claim 12: "`--full-history` stays although removing it changed no output on git 2.39.5"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers 48 scratch repos, one `-s ours` side merge and the new test; does not establish it for every history shape or other git versions.
**Legibility-target:** for-orchestrator-synthesis

Output was identical in all 48 repos and in the `-s ours` case. The new test still passes with the flag removed, so the test does not pin it.

**Evidence:** `LOGS/fcf_9.log`, `LOGS/fcf_6.log`

---

## Claim 13a: "The draft's `--sparse` is gone: with `--full-history` it changed none of the commits listed with a diff."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:61`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the flag's effect in general; on the 68 real build-loop tips the statement does hold (0 differ).
**Legibility-target:** for-author

In 48 scratch repos, the command without `--sparse` missed the kept merge in 12. With `--sparse` it matched the per-commit ground truth in all 48. `--sparse` also brings back d6395450 (Claim 7). Adding it changed nothing on the 68 real tips.

**Evidence:** `LOGS/fcf_1.log`, `LOGS/fcf_2.log`, `LOGS/fcf_9.log`, `LOGS/fcf_12.log`

---

## Claim 13b: "a side branch's own commits are listed by hash"; "A side branch that changed only `docs/reviews/` or `docs/working/` no longer counts"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers side branches forked from main and merged with or without `-s ours`; does not cover a side branch whose commits main already holds.
**Legibility-target:** for-orchestrator-synthesis

A merged side branch printed its code commit with a `diff --git` line. Its commit that changed only `docs/working/` was not printed.

**Evidence:** `LOGS/fcf_2.log`

---

## Claim 14: The "Departures" list and its "Wording only" entry cover the changes from the draft

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:62-76`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a clause-by-clause comparison with the draft and its four extra clauses, `--sparse` aside (Claims 6 and 13a). Every listed item except Claims 13a and 16 is described correctly.
**Legibility-target:** for-author

No other rule is lost, but four changes are not listed:
- The docs-only form changed from "no review record, docs only" to "no review pass read it (docs only, so none was required)", which claims more (Claim 25).
- "a failed git call" became "a git call that failed or warned".
- "[3] starts no new pass" became "[3] and [4] start no new loop run".
- "the reason in the record's `8.` line" became "the reason on the `8.` line of the record that wrote the brief".

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md` ("Criterion 4"), `skills/dev-cycle/SKILL.md:991-992`, `skills/dev-cycle/SKILL.md:1002-1003`, `skills/dev-cycle/SKILL.md:1010-1011`, `skills/dev-cycle/SKILL.md:1015-1016`

---

## Claim 15: "the gate also closes a row whose Status says `Open` or `Stands` when its author note qualifies"; "patches ran to 98,678 bytes on one tip"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:68-69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The closing rule holds for amber rows only (a red needs an answered Q-ID) and was read, not run; the byte figure was run.
**Legibility-target:** for-orchestrator-synthesis

For an amber, `classify` returns `("closed", $qids)` on a Q-ID, override, TODO, roadmap or trigger word, whatever the Status word. The lib's comment says "An amber, whatever its first word, closes on a qualifying author note". The largest output over the 68 tips was 98,678 bytes, at 565bcb9c.

**Evidence:** `scripts/lib/rubric-check.sh` (`rubric_parse`, sub `classify`), `LOGS/fcf_5.log`

---

## Claim 16: "Known limits": "A `Commit:` stamp that is valid but wrong goes unseen, as the gate's own fix count has it."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:74`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two limits named and the comparison with the gate; the list also leaves out the limit in Claim 24a.
**Legibility-target:** for-author

Both limits are real. The comparison is loose, because the gate never reads the `Commit:` line. Its count starts at the rubric file's last change: `last="$(gate_git rev-list -1 "$sha" "^$base" -- "$f")"` (`scripts/lib/rubric-check.sh`, `rubric_lines`; excerpt, function read to its end). The precise version: the gate's fix count has a similar blind spot, a fix committed before the rubric's last edit.

**Evidence:** `scripts/lib/rubric-check.sh` (`rubric_lines`), `scripts/build-loop.sh:2470-2530`

---

## Claim 17: Real tips table, first six rows

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:84-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stamps, hashes and line counts, with `MERGE^1` as base for merged tips; the seventh row is Claim 18.
**Legibility-target:** for-orchestrator-synthesis

All six rows reproduce through the skill's command and filter: 6cfd5a3d 27/15, 8e60e6c2 9/2, 4365118b 19/14, b74eb930 7/5, nothing, nothing. The design doc's path alone gives 64d62b3d, 49/39. The stamps match the rubrics' `Commit:` lines.

**Evidence:** `LOGS/fcf_3.log`

---

## Claim 18: "d6395450 (kept its own side of a conflict) | its first parent | itself, one file", under "For a tip already merged, `MERGE^1` stands in for `refs/heads/main`"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:90`, with `:80` and `:92`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row under the base rule stated above the table; the row does reproduce with another base, the merge's own second parent.
**Legibility-target:** for-author

| Base after `--not` | Printed |
|---|---|
| 79c8a6a6f, the `MERGE^1` of dfc78e9ab | nothing |
| `d6395450^2` (cebb32cde) | d63954508, 1 file, 100 deletions |

The second base is the case where main's tip is exactly the merged commit, which hides the defect. The doc does not say it used a different base for this row. Line 92's "run again ... with the same result" has the same problem for "the last".

**Evidence:** `LOGS/fcf_9.log`, `LOGS/fcf_3.log`

---

## Claim 19: "Of the 80 newest build-loop merges, 68 have a rubric with a usable stamp. On all 68 ... named the same commits; 30 had at least one. So none of them holds an unread side branch"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main at 782b3b75; does not establish equivalence outside this sample, which holds no merge of the kind in Claim 24a.
**Legibility-target:** for-orchestrator-synthesis

The replay printed `total=80 usable=68 same_as_draft=68 nonempty=30`. A wider scan of all 226 build-loop merges on main, 38 with a merge on the branch, also found no commit the command missed. The miss has therefore not yet happened on a build-loop branch.

**Evidence:** `LOGS/fcf_5.log`, `LOGS/fcf_7.log`

---

## Claim 20: The new case fails on the old skill at "no single Open points paragraph", the two updated cases fail at their changed phrase, and removing `--remerge-diff` or `--not refs/heads/main` fails on the hashes

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these mutations in a scratch clone at 7c56d451; does not establish that the test catches other weakenings (Claim 28).
**Legibility-target:** for-orchestrator-synthesis

All five failures reproduced with the stated messages. On the unmodified branch the whole suite passes, 71 of 71.

**Evidence:** `LOGS/fcf_6.log`, `LOGS/fcf_10.log`

---

## Claim 21: Gotchas: the failure-pattern grep and its readings, and "`--not refs/heads/main` prints nothing for a tip that main already holds"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:102-106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's three hits, their one-line readings and the `--not` behavior; does not cover the zsh note at `:107`.
**Legibility-target:** for-orchestrator-synthesis

The grep matches exactly FP-184, FP-212 and FP-213, and the readings fit. d6395450 with base `refs/heads/main` printed nothing.

**Evidence:** `docs/failure-patterns.md:326`, `docs/failure-patterns.md:354-355`, `LOGS/fcf_3.log`

---

## Claim 22a: "144 of 148 answers were [1] before the line existed."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:123`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count only; the point it supports (an all-[1] record proves nothing) is unaffected.
**Legibility-target:** for-author

The figure was the design doc's. `questions.sh counts --since 2026-01-01`, run on this branch, now gives 153 answered merge entries, 149 with the first option. The line does not exist in any entry yet, so "before the line existed" already covers more than 148. Date the figure or update it.

**Evidence:** `LOGS/fcf_12.log`, `docs/working/research-2026-12-22-single-live-option-entries.md:305`

---

## Claim 22b: The watch text otherwise carries the falsifier in `watching.md`'s grammar, and "The line takes effect at the next image release"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:111-128`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the grammar, the thresholds and the release timing; does not establish that the re-run would find every wrong "none", since it uses the same command and inherits Claim 24a's miss.
**Legibility-target:** for-orchestrator-synthesis

The heading, `**Needs:** trigger` line and question line match open watch Q-499. The conditions (10 answered entries, one case or two, 8 of the first 10) match the design doc's "Falsifier". The skill says "a gate change merged here runs from the next image release" (Rules, "Scripts run through d6").

**Evidence:** `docs/working/watching.md:364`, `docs/working/research-2026-12-22-single-live-option-entries.md` ("Falsifier"), `skills/dev-cycle/SKILL.md` (Rules)

---

## Claim 23: "being an enforcement file alone does not put a path there"

**Location:** `skills/dev-cycle/SKILL.md:931-932`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `floor()`'s categories; does not list which enforcement files are held for another reason, such as gate code.
**Legibility-target:** for-orchestrator-synthesis

`floor()` refuses only by `truthrule`, `GATE_CODE`, foreign `docs/working/` or `docs/reviews/` files, the import walk, and paths below such names. It has no enforcement-file category (paraphrased — no quote available because the property is the absence of a branch across the whole function).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1091-1112`

---

## Claim 24a: "commits no review pass read ... each hash followed by a `diff --git` line is one (under a merge, a file resolved by hand)", for a merge of main that kept the branch's own side

**Location:** `skills/dev-cycle/SKILL.md:985-989`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers merges of main whose result has the same tree as the branch parent; merges that also bring in another path are found.
**Legibility-target:** for-author

The kept merge is dropped when both of these hold:
1. Main's tip is no longer the commit that was merged.
2. The merge changed nothing on the branch outside the two records directories: every such path main brought in was a conflict kept as the branch's own.

| Conflict kept as own side | Main's tip is the merged commit | Main has moved on, merge also brings another path | Main has moved on, nothing else outside the records directories |
|---|---|---|---|
| text, binary, modify/delete (both directions), rename/rename, add/add | found | found | **missed** (12 of 12 repos) |

- With no other code commit after the stamp, the command and filter print nothing at all, so the entry would read "none that the record shows".
- The state is ordinary here. In a scratch repo, main brought one conflict plus a `docs/working/` file and then took one more `docs/working/` commit, as each dev-cycle landing does. The merge was missed.
- `merge -s ours` of main is missed the same way.
- Likely cause (my reading of git's history simplification, not traced in its source): `--not refs/heads/main` marks the main-side parent as uninteresting, so git compares the merge only with its branch parent, sees no change and skips it.
- `--sparse` beside `--full-history` fixed all 48 scratch repos and changed none of the 68 real tips. The bare hashes it adds have no `diff --git` line, so the paragraph's reading rule already ignores them. `--show-pulls` did not fix it.

**Evidence:** `LOGS/fcf_1.log`, `LOGS/fcf_2.log`, `LOGS/fcf_9.log`, `LOGS/fcf_11.log`, `LOGS/fcf_12.log`

---

## Claim 24b: The same command and filter for code commits, side branches, other hand-resolved merges and records-only branches

**Location:** `skills/dev-cycle/SKILL.md:985-991`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers code, binary, mode-only, rename and empty-file commits, a side branch, records-only and empty commits, and the one-path form; does not cover submodule or textconv settings, nor Claim 24a's shape.
**Legibility-target:** for-orchestrator-synthesis

Each code commit printed its hash, a shortstat line and a `diff --git` line. A records-only branch printed nothing (grep exits 1). A cleanly merged side branch shows its own commits, and the merge shows as a bare hash. The filter dropped patch bodies and `remerge CONFLICT` lines and lost no hash. The `STAMP` rules match `skills/code-review/references/rubric.md:22` ("The file's first line is `Commit: <reviewed HEAD short SHA>`").

**Evidence:** `LOGS/fcf_2.log`, `LOGS/fcf_3.log`

---

## Claim 24c: The filter reads only hashes, file headers and counts

**Location:** `skills/dev-cycle/SKILL.md:987-988`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the filter lets through beyond those three kinds; it cannot invent a commit, since patch lines never start with a hex digit or `diff --git`.
**Legibility-target:** for-author

An unchanged context line whose text starts "3 files changed" passes, because git prints context with a leading space and the pattern ` [0-9]+ files? changed` has no end anchor. The scratch run printed a stray ` 3 files changed`. The effect is at most a wrong-looking count under the right commit.

**Evidence:** `LOGS/fcf_2.log`

---

## Claim 25: "The docs-only `none` is this point, as 'no review pass read it (docs only, so none was required)'"

**Location:** `skills/dev-cycle/SKILL.md:991-992`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the gate's line supports; does not establish how often a docs-only branch is reviewed without a committed rubric.
**Legibility-target:** for-author

The gate prints "changes only docs/, so no rubric is needed" (`scripts/lib/rubric-check.sh`, `rubric_lines`). That shows no rubric was committed, not that no pass read the change. "None was required" is supported. The draft's "no review record, docs only" is the precise version.

**Evidence:** `scripts/lib/rubric-check.sh` (`rubric_lines`), `docs/working/research-2026-12-22-single-live-option-entries.md` ("Criterion 4")

---

## Claim 26: The paragraph's words for the gate's lines: `open`, `stale`, `unread` (fault or failed read), the `none` that counts paths, `deny`, a `--marker` skip

**Location:** `skills/dev-cycle/SKILL.md:982-984`, `:1002-1003`, `:1012-1013`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each word matches a printed form; does not cover how the cycle ranks them.
**Legibility-target:** for-orchestrator-synthesis

- `rubric_lines` prints `open`, `stale`, `unread` and "none: $br changes $code paths outside docs/ and adds or changes no code-review rubric".
- Its `unread` lines split into file faults ("not a regular file", "line N") and failed reads ("could not be read", "parsed", "listed", "sorted"), the split step 7 already uses.
- `check_line` prints `deny` rows (`scripts/build-loop.sh:1894-1966`), and `marker()` prints `skip $a: WHY` (`scripts/build-loop.sh:1384-1431`).

**Evidence:** `scripts/lib/rubric-check.sh` (`rubric_lines`), `scripts/build-loop.sh:1384-1431`, `scripts/build-loop.sh:1894-1966`

---

## Claim 27: Agreement with the rest of the skill: the research doc, the orchestrator's directory, the last dispatch, policy "review or unset", the `8.` line, the [3] send-back, the final message

**Location:** `skills/dev-cycle/SKILL.md:978-979`, `:987`, `:1009-1016`, `:1492-1494`, `:1517-1518`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each thing named exists and agrees; does not establish that a past record's `8.` line always gives a reason (the paragraph has a fallback).
**Legibility-target:** for-orchestrator-synthesis

- The loop prompt force-adds `docs/working/research-$s.md`, and `git -C WT show 'TIP:PATH'` can read it because worktrees share objects.
- The Rules define `dev-cycle-orchestrator/` as the scratch directory.
- "DISPATCHED 4 (the cap, D1) or more is never dispatched again" (step 10) supports the last-dispatch sentence.
- Step 8 writes `(review: REASON)` on the `8.` line; the 2026-12-22 record has examples.
- Step 7 says "`done` re-dispatches it, naming the ID", which step 10's new clause follows. The clause "with their open points and anything not checked, if any" is as drafted.
- `Applied:` is used only as the existing ID list, unchanged.

**Evidence:** `scripts/build-loop.sh:2470-2530`, `skills/dev-cycle/SKILL.md` (Rules; steps 7, 8 and 10), `docs/working/cycles/cycle-2026-12-22.md:261`

---

## Claim 28: Test title: "its git command and filter find what no pass read"

**Location:** `test/scripts/build-loop-orchestrator.bats:1674`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True of the test's one fixture, where main's tip is the merged commit; not true once main moves on.
**Legibility-target:** for-author

I added one commit to main after the fixture's merges. The case then failed: it wanted the side, code and kept commits and got only the side and code ones. The title needs that qualifier, or the fixture needs that extra commit, which would have caught Claim 24a.

**Evidence:** `LOGS/fcf_10.log`, `test/scripts/build-loop-orchestrator.bats:1714-1732`

---

## Claim 29: The test's comments (specimens, the fixture's four steps, "Every hash above a "diff --git" line, and no other") and the two updated pins

**Location:** `test/scripts/build-loop-orchestrator.bats:535`, `:1595`, `:1704-1732`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the comments describe the code and the pins match the skill; does not extend to other history shapes.
**Legibility-target:** for-orchestrator-synthesis

The fixture makes a records-only commit, a code commit, a merge of main resolved with `git checkout -q --ours f`, and a side merge, in that order. The `awk` compares exactly the hashes that have a `diff --git` line. The two changed pins are longer than before, not looser. The suite passes, and `hermeticity-lint --root .` exits 0.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1704-1732`, `LOGS/fcf_10.log`, `LOGS/fcf_9.log`

---

## Claim 30: Commit cbab1902: "the paragraph keeps every rule of the design doc's draft; departures are listed in ..."

**Location:** commit `cbab1902` (message body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "every rule" and "departures are listed" clauses; the rest of the message (placement, one command for three, owner profile, F21 row) matches the diff.
**Legibility-target:** for-author

Same fact as Claim 6. The paragraph still says a merge's hand-resolved file counts, but its command no longer finds a kept own side when main has moved on, and the listed departure denies any loss. Restoring `--sparse` makes the statement true of the branch as a whole.

**Evidence:** `LOGS/fcf_1.log`, `LOGS/fcf_9.log`

---

## Claim 31: Commits 779f651f and 7c56d451: what each says it changed

**Location:** commits `779f651f`, `7c56d451` (message bodies)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the changes named; "any rubric Status" means red and amber rows only, as the skill says; does not verify that the fix-drift check was what found the last item.
**Legibility-target:** for-orchestrator-synthesis

779f651f adds the research doc as a source, the plain `Fixed`/`Resolved` rule, the filter, the settled, [3] and quoting changes, the test's filter run and the pass 1 records. 7c56d451 changes one line, the enforcement-file clause among the departures.

**Evidence:** `skills/dev-cycle/SKILL.md:976-1019`, `docs/working/research-2026-12-22-merge-entry-open-points.md:76`, `LOGS/fcf_9.log`

---

## Claims Requiring Attention

### Incorrect
One fix covers all six: put `--sparse` beside `--full-history` in the skill's command, move main past the merged commit in the test's fixture, and correct the research doc.
- **Claim 24a** (`skills/dev-cycle/SKILL.md:985-989`): the command misses a merge of main that kept the branch's side once main has moved on, so the line can read "none that the record shows" over an unread hand-resolved merge.
- **Claim 13a** (`docs/working/research-2026-12-22-merge-entry-open-points.md:61`): dropping `--sparse` does change which commits are found.
- **Claim 18** (`docs/working/research-2026-12-22-merge-entry-open-points.md:90`): with the stated base `MERGE^1`, the d6395450 row prints nothing, not "itself, one file".
- **Claim 7** (`docs/working/research-2026-12-22-merge-entry-open-points.md:40`, `:44`): option b does not find everything the draft's commands find, and is worse on the d6395450 row.
- **Claim 6** (`docs/working/research-2026-12-22-merge-entry-open-points.md:18`): one draft rule is lost and the loss is not named.
- **Claim 30** (commit `cbab1902`): "keeps every rule" is untrue for the same reason; true again once the flag is back.

### Stale
- **Claim 22a** (`docs/working/research-2026-12-22-merge-entry-open-points.md:123`): 144 of 148 is now 149 of 153; date it or update it.

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-22-merge-entry-open-points.md:46`): S2 limits dispatches and always-loaded context, not "what is loaded each cycle".
- **Claim 14** (`docs/working/research-2026-12-22-merge-entry-open-points.md:62-76`): four wording changes are not listed.
- **Claim 16** (`docs/working/research-2026-12-22-merge-entry-open-points.md:74`): the gate's fix count never reads the `Commit:` stamp; it has a similar blind spot, not the same one.
- **Claim 24c** (`skills/dev-cycle/SKILL.md:987-988`): a context line starting "N files changed" passes the filter; it adds noise and no false commit.
- **Claim 25** (`skills/dev-cycle/SKILL.md:991-992`): the gate shows no committed rubric, not that no pass read the change.
- **Claim 28** (`test/scripts/build-loop-orchestrator.bats:1674`): true only while main's tip is the merged commit.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** "a report in the skill's format that verdicts every checkable claim the diff adds or changes."
- **Answered:** all seven listed areas. Together, the command and filter do not show exactly the unread commits: they fail for one shape of kept-side merge (Claim 24a) and held in every other shape I ran. Closely related claims share one verdict block.
- **Out of scope:** code quality, whether the line helps the owner, and the other review reports for this unit, which I did not open.
- **Escalate:** Claim 24a. It gives a silent wrong "none", the outcome the design doc set out to prevent, and the watch's re-check uses the same command, so it would not catch it. It has not yet occurred on any of the 226 build-loop merges on main.
- **Decisions I made:**
  - I kept execution logs in the scratch directory, not `docs/reviews/execution-logs/`, because the brief forbids writing in the repo.
  - I compared against the hallucination-pattern log and found no match; none of the Incorrect claims is a fabricated symbol, so nothing needs adding there.
