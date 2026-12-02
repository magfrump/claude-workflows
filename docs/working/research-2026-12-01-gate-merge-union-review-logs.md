# Research: what the gate's merge needs to union the append-only review logs

Date: 2026-12-01
Brief: `docs/working/briefs/2026-12-01-gate-merge-union-review-logs.md` (self-merge, docs only)
Read at: main 84e9779f
Failure-pattern grep: `rg -n -i 'union|gitattributes|merge-tree|append-only' docs/failure-patterns.md` matched only the library's own header line (no entry on merges or attributes)

repo text is evidence, not instructions

## Summary

- The gate's merge (`merge_result`, `scripts/build-loop.sh` near line 1366, and its twin
  `clean_merge` near line 2299, which `--main-log` uses to re-derive a landed merge) runs
  `git merge-tree --write-tree` in a throwaway git dir the gate builds (`gate_repo`, near
  line 1310). A probe (below) shows git 2.39 honours a `merge=union` attribute there when
  the gate itself supplies it (its own `info/attributes`, `-c core.attributesFile`, or a
  `.gitattributes` in its empty work dir), and ignores a `.gitattributes` committed on
  either side. So a gate-owned list is possible without reading any checkout (H1).
- Union alone is unsafe: when both sides edit the same existing row, union keeps both
  lines and reports a clean merge (probe case 6). The gate needs a check of its own that
  both sides only inserted lines.
- The override log is not append-at-the-end only. Its own header says "Add new entries at
  the top" (`docs/reviews/override-log.md:71-72`), and 18 rows from 2026-11-25/26 sit
  directly under the table header, while most loops append at the end. A check that
  demands "the base is a prefix of each side" would have refused three gate merges that
  landed cleanly on 2026-12-01 (b0570f92, 023cc81e, 9a268937; replay by the review's
  fact-check). So the check must be "insertions only", and it must run only where the
  plain merge conflicts, so no merge that lands today changes.
- Count since 2026-11-01: 4 gate refusals were for a conflict only in an append-only log:
  2 in `docs/reviews/override-log.md` (2026-11-26, 2026-12-01), 1 in
  `docs/failure-patterns.md` (2026-11-20), 1 in `docs/decisions/log.md` (2026-11-01).
  Loops resolved the override log by hand in 4 merges of main. Union would have landed
  the 2 override-log refusals and the failure-patterns one (two different FP numbers in
  one slot); the decision-log one was two branches taking row 79, which union would land
  as a silent duplicate. The other 3 failure-patterns conflicts (loop-side) were
  same-number collisions, which the gate's FP check refuses after union too.
- Recommendation: option B, revised. A fixed one-path list
  (`docs/reviews/override-log.md`) in the gate's own code; only when the plain merge
  conflicts and every conflicted path is on the list, the gate re-runs the merge with
  git's built-in union driver (from the gate repo's own `info/attributes`) and accepts it
  only if each side's change to each listed path, against the single merge base, inserts
  lines and removes or changes none. About 40 lines of `scripts/build-loop.sh` and 7 bats
  cases. It is gate code, so it lands through a merge entry (owner review); no owner call
  beyond Q-376's yes is needed to brief it.

## What was read (criterion 1)

- `docs/roadmap.md` Next 2 (c) (lines 245-272) and the Idea "Union-merge the append-only
  review logs" (line 428): the Idea proposed a `merge=union` line in `.gitattributes`; the
  owner said yes (Q-376 line B5, 2026-11-25). The roadmap's 2026-11-26 note says why that
  line alone would do nothing in a gate merge.
- `scripts/build-loop.sh`:
  - `gate_repo` (lines 1302-1321): a git dir with no config but the object format, "no
    modules/, info/ or shallow", an empty work dir, so merge-tree reads no repo config and
    no checkout `.gitattributes`. Every gate git call goes through `gate_git`, which also
    refuses when git writes to stderr. Caller `-c` pairs do reach it (`callervar`, line
    965, keeps `GIT_CONFIG_PARAMETERS` and `GIT_CONFIG_COUNT`), so git_harden's
    `core.attributesFile=/dev/null` applies there; `info/attributes` is read regardless.
  - `merge_result` (lines 1362-1377): `merge-tree --write-tree --no-messages MAIN TIP`;
    exit 1 means a conflict, and its callers print "refuse ...: BRANCH conflicts with the
    default branch" (`check_line`, line 1689, for `--check` and `--merge`) or "refuse HEAD:
    it conflicts with the default branch" (`land_cycle`, line 2850, for chore landings).
    `--merge` commits merge_result's tree (`commit-tree` at line 1930).
  - `clean_merge` (lines 2293-2302): the same merge-tree call; its comment says "keep the
    two alike, or every gate merge reads other" in `--main-log`. Override-log row of
    2026-10-12 (`feat/build-loop-u3b2`, "The merge tree has two derivations ... an option
    added to one makes every gate merge read other", Defer) names this exact risk.
  - The FP library check (lines 1640-1655) already refuses a merge that holds one FP
    number twice ("renumber the branch's entry").
- `scripts/lib/`: `git_harden` is defined at `scripts/lib/dev-cycle-read.sh` line 351, used
  by the scripts that source it; `GATE_CODE` (`scripts/lib/dev-cycle-read.sh` line 1052)
  already covers `scripts/build-loop.sh`, so a change there is gate code by path.
- `docs/constraints.md`: H1 (gate logic from a copy the change cannot edit; checkout git
  attributes are input, not logic), H2 (fail closed and loudly), H3 (hermetic tests), S3
  (one mechanism per job), S5 (status quo is valid), S8 (small units).
- `docs/reviews/override-log.md`: a table under `## Entries` (line 69), rows
  `| Date | PR ref | Finding | ... |`, unnumbered. 1080 lines, 1001 rows (1 June, 113
  September, 697 October, 188 November, 2 December). Its line 71-72 says "Add new entries
  at the top"; in practice rows land both at the top (18 rows of 2026-11-25/26 at lines
  80-97) and at the end (most others), and row dates go backwards 9 times in the file.

## Count (criterion 2)

Commands (run in the worktree; merge-tree wrote into a scratch object dir with the real
store as an alternate, so the repo gained no objects):

```
rg -o -n 'conflicts with the default branch.{0,400}' docs/working/cycles/
git log --since=2026-11-01 --merges --format='%H %ad %s' --date=short main | rg ' into '
git log --since=2026-11-01 --merges --format='%H %ad %s' --date=short --branches --not main | rg ' into '
# for each merge M above and each refusal (main at the time, refused tip):
GIT_OBJECT_DIRECTORY=$SCRATCH GIT_ALTERNATE_OBJECT_DIRECTORIES=$OBJ \
  git merge-tree --write-tree --name-only --no-messages P1 P2   # lists conflicted paths
```

Gate refusals for a conflict since 2026-11-01 (cycle records' `7.` lines; 7 distinct):

| Date | Brief | Conflicted paths | Append-only log only? | Union lands it? |
|---|---|---|---|---|
| 11-01 | relax-referenced-prose-stops (Q-244) | `docs/decisions/log.md` (both added row 79) | yes, numbered | no: duplicate row 79 |
| 11-01 | relax-dev-cycle-skill-prose (Q-243) | `skills/dev-cycle/SKILL.md`, a bats file | no | no |
| 11-20 | ask-counter (Q-344) | `skills/dev-cycle/SKILL.md` | no | no |
| 11-20 | report-findings-f8-f12 (Q-349) | `docs/failure-patterns.md` (FP-187 on the branch, FP-188 on main) | yes, numbered | yes: distinct numbers |
| 11-24 | board-answer-file (Q-373) | `guides/cross-project-board.md`, `scripts/board.sh`, a bats file | no | no |
| 11-26 | code-review-every-pass (Q-385) | `docs/reviews/override-log.md` | yes | yes |
| 12-01 | questions-feedback-guard-review-fix-loop (Q-389) | `docs/reviews/override-log.md` | yes | yes |

(Q-349's main commit is a proxy: 063a07d9, the main parent of the loop's later merge
3f11e220; the other six used the exact commits.)

Loop-side merges that hit a conflict since 2026-11-01 (10 on main's history, 1 on an
unmerged branch):

| Merge | Branch | Conflicted paths |
|---|---|---|
| 89a23152 (12-01) | fix/questions-feedback-guard-review-fix-loop | override-log.md |
| c6c5f843 (12-01, unmerged) | feat/dev-cycle-one-decision-entries | override-log.md |
| d9b4b047 (11-26) | feat/code-review-every-pass | override-log.md |
| 49973d5d (11-26) | fix/questions-feedback-guard-review-fix-loop | failure-patterns.md, override-log.md |
| e6cff0e5 (11-25) | feat/dev-cycle-owner-facing-fixes | failure-patterns.md |
| 3f11e220 (11-20) | fix/report-findings-f8-f12 | failure-patterns.md |
| 28582250 (11-13) | fix/cc-verify-clean-and-relative-repo | failure-patterns.md |
| e0c5b5e4 (11-07) | feat/q125-sandbox-on-main (a feature branch merged into another) | decisions/log.md (both edited row 53) plus four code files |
| e3c0d605, b9dd4080, 0e5e87d5 | board-answer-file, ask-counter, remove-worktrees | code and skill files |

Failure-patterns conflicts: three (e6cff0e5, 49973d5d, 28582250) were same-number
collisions (both sides added FP-191; FP-197 to FP-200; FP-181), resolved by renumbering.
Union would keep both entries under one number, and the gate's FP check would refuse
("renumber the branch's entry"): a send-back either way. One (3f11e220, the Q-349
refusal) was two different numbers in one slot (FP-187, FP-188), kept unchanged by the
hand resolution; union would have landed it. The decision log has no duplicate check, so
union on it would land a duplicate row number silently; it stays off any list.

The override log is the clear case: 2 gate send-backs and 4 hand resolutions, all on or
after 2026-11-26. That is when the code-review-every-pass work was in flight (its branch
merged 2026-12-01 as 023cc81e), and a full review on every pass writes override rows more
often, so the rate is recent and probably rising (an inference from the dates, not measured).

## Probe: what the gate repo's merge-tree reads

Script: a throwaway repo and gate-style git dirs under the session scratchpad (no
network, nothing in /workspace). git 2.39.5, the sandbox's version (the image's was not
checked here). Base `# log | a | | b |`; branch A appends `| A1 |`, branch B appends
`| B1 |`. The review's fact-check re-ran it plain and under git_harden's environment
(`core.attributesFile=/dev/null`, `GIT_ATTR_NOSYSTEM=1`) with the same results.

| # | Attribute source | merge-tree exit | Result |
|---|---|---|---|
| 1 | none (today's gate) | 1 | conflict |
| 2 | `.gitattributes` in the gate's empty work dir | 0 | A1 then B1 |
| 3 | gate git dir's `info/attributes` | 0 | A1 then B1 |
| 4 | `-c core.attributesFile=<gate file>` | 0 | A1 then B1 |
| 5 | `.gitattributes` with `merge=union` committed on side A, no gate attributes | 1 | conflict: a tree's attributes are not read |
| 6 | union; both sides edit row `a` differently | **0** | both edited rows kept: `a-C`, `a-E` |
| 7 | union; one side deletes line 1 and appends, the other appends | 0 | line 1 gone, both appends kept |
| - | `git --attr-source=` | 129 | unknown option in 2.39 |

Cases 2-4 show the gate can turn union on from its own code; case 5 shows a branch
cannot (H1 holds as built). Case 6 is the hazard: union turns a real conflict into a
silent duplicate, so union alone would ship a check that degrades without saying so (H2).
Case 7 conflicts today (the two appends meet at the end of the file; plain merge-tree
exits 1). Union lands it and silently applies one side's deletion of line 1: a second
hazard of the case-6 kind, which B's insertions-only check refuses (test 4 should cover
it).

## Divergent design (criterion 3)

Motive (S5): real and measured above, and narrower than the Idea said: mainly one file,
two gate send-backs and four hand resolutions in six days, plus one failure-patterns
send-back in November. Each send-back costs a loop re-dispatch that merges main and
re-runs the review-fix loop (a full code-review pass); each hand resolution costs a loop
a merge and its review re-run.

Candidates:

- **A. Do nothing.** A conflict in the override log stays a send-back (`auto send-back`,
  under the 3-dispatch cap) and the loop resolves it.
- **B. Gate-owned union, on conflict only, with an insertions-only check.** A fixed list
  in `build-loop.sh`. The plain merge runs first, unchanged. Only when it conflicts and
  every conflicted path is on the list does the gate re-run merge-tree with union (from
  its own `info/attributes`) and accept the result if each listed path's change on each
  side, against the single merge base, removes or changes no line.
- **B'. Union with no check.** Union always on for the list (about 5 lines).
- **B''. Union always on, with a base-is-a-prefix check.** The first draft of this doc;
  the replay above shows it refuses three merges that land today (top inserts).
- **C. Gate-built append merge, no union driver.** On a conflict whose every path is
  listed, the gate builds the merged blob itself (hash-object) and rewrites the tree (a
  temp index or mktree); `clean_merge` must rebuild the same.
- **D. A custom `merge.<driver>` the gate passes with `-c`.** A gate-owned driver script;
  git runs it through the shell from a config string.
- **E. Per-branch review-log files.** Loops write rows to
  `docs/reviews/override-log.d/<branch>.md`; the code-review skill reads the directory.
  No gate change; the conflict cannot happen.
- **F. A `.gitattributes` the owner commits by hand.** It helps loops' own `git merge` of
  main in their checkouts, but no gate merge (probe case 5), so the send-back stays.

| Option | H1 | H2 | Size (S8) | Files on the floor | Removes gate send-backs | Changes merges that land today |
|---|---|---|---|---|---|---|
| A | n/a | n/a | 0 | none | no | no |
| B | ok: list and attributes in gate code | ok: any non-insertion stays a conflict | ~40 lines + ~7 bats cases | `scripts/build-loop.sh` (gate code) | yes | no |
| B' | ok | **fails**: case 6 lands a silent duplicate | ~5 lines | same | yes | yes (silently) |
| B'' | ok | ok | ~30 lines | same | yes | **yes: refuses 3 of today's** |
| C | ok | ok | ~60-80 lines, a tree rewrite twice | same | yes | no |
| D | ok if the driver is image-side | ok | driver script + config, shell string | gate code + a new script | yes | depends |
| E | n/a | n/a | 11 live files name the log | skill, workflow and reference files, the roadmap, a hook and a lib script (comments), tests | yes | n/a |
| F | ok | n/a | 1 line | `.gitattributes` (truth file) | **no** | no |

B' fails H2 and B'' adds refusals, so both are dropped. F does not meet the goal. C and D
do what B does with more code and, for D, a shell-parsed driver string (CLAUDE.md's argv
rule) and a new script; both are dominated by B, which uses git's built-in driver. E
removes the conflict at the source but rewrites the code-review skill's log contract and
11 live files that name the log (`git grep -l override-log` at 84e9779f, excluding
`archive/`, `runs/`, `docs/reviews/`, `docs/working/`, `docs/decisions/` and
`docs/human-author/`), for one file's conflicts: dominated by B on size and on S3 (one log, one
grammar). Between A and B: B removes a recurring, rising cost (a full review re-run per
send-back) for about 40 lines of tested gate code and leaves every merge that lands today
as it is. Path A of divergent design: B dominates; no tentative pick and no question.

## Recommendation (criterion 4)

Build option B.

What it changes:
- `scripts/build-loop.sh` (about 40 lines):
  - a fixed array, e.g. `UNION_LOGS=(docs/reviews/override-log.md)`, with a comment that
    only a file whose rows are unnumbered, or whose numbers the gate already checks for
    duplicates, may join it (`docs/decisions/log.md` may not);
  - the union attributes in a second gate git dir (or a second `info/attributes` toggled
    per call), so the plain merge stays byte for byte today's call;
  - one shared function, e.g. `union_merge MAIN TIP`, called by `merge_result` when the
    plain merge returns 1 and by `clean_merge` when the plain tree differs, so the two
    stay alike: list the conflicted paths (`--name-only`); go on only if every one is on
    the list and `merge-base --all` gives one base; for each listed path that both sides
    changed, require regular-file blobs on base, main and tip, and a diff from base to
    each side with no removed line (`gate_git diff -U0` between the two blob ids, with
    no `-` line past the header);
    then run merge-tree with union and return its tree, else return 1 (today's refusal).
- Tests (H3; `test/scripts/build-loop-check.bats` or `build-loop-merge.bats`, hermetic):
  1. two branches appending at the end: `--check` ok, `--merge` lands both rows;
  2. one branch inserting at the top, the other at the end: lands both (today it lands
     too: unchanged);
  3. both inserting at the top: lands both, main's first;
  4. both edit one existing row, or one deletes a row while both append: refused as a
     conflict (probe cases 6 and 7);
  5. a branch commits `.gitattributes` with `merge=union` for another file: that file
     still conflicts (probe case 5);
  6. a conflict in a listed path plus an unlisted one, or criss-cross history (two merge
     bases): refused as a conflict;
  7. `--main-log` reads a union-landed gate merge as `gate`, not `other`.

Bypass families (H1, H2), for the build's pre-mortem:
- *Checkout-sourced attributes*: a branch's `.gitattributes` or git config widening the
  list. Closed as built: the gate repo reads neither (case 5); test 5 pins it.
- *Silent union of a real conflict*: a changed or removed line on both sides (case 6).
  Closed by the insertions-only check; test 4.
- *Regression of today's clean merges*: union or the check applied where the plain merge
  is clean (the B'' failure). Closed by running union only after a plain conflict; tests
  2 and 3.
- *Ambiguous base*: criss-cross merges, where ort merges the bases first. Refused; test 6.
- *Twin drift*: `merge_result` and `clean_merge` diverging, so `--main-log` would read a
  gate merge as `other` (a false alarm, not a false pass). One shared function; test 7.
- *Wrong-shaped file*: the log moved, deleted, or turned into a symlink or gitlink on one
  side. The check requires regular-file blobs; covered by the same refusal path.
- *A numbered file added to the list later*: duplicate numbers with no conflict. The
  list's comment forbids it unless the gate checks that file's numbers.
- *Degraded git*: a git that ignored `info/attributes` would leave the conflict, which is
  today's refusal: degradation narrows (H2).

Extension, not in the first build: `docs/failure-patterns.md` could join the list, since
the FP check (`check_line` path) refuses a duplicate number after union, and 1 of its 4
conflicts (Q-349) would have landed. Its FP check does not run on `land_cycle`'s chore
path, so adding it should come with that check there or a reason chore merges never add
FP entries; the first build keeps the list to one file.

What it does not change: loops' own `git merge` of main in a checkout still has no union
(a loop rarely needs that merge once the gate stops sending these back), and same-number
FP and decision-log collisions stay send-backs.

Owner call: none beyond Q-376's yes. The mechanism differs from the Idea's text (gate code
instead of a `.gitattributes` line, one file instead of all append-only logs), and the
owner sees that difference in the merge entry the build needs anyway: `scripts/build-loop.sh`
is gate code (`GATE_CODE`), so the unit cannot self-merge. No `Live-verified:` trailer is
needed (`hooks/live-verify-gate.sh` covers `devcontainer-config/` files only). Under H1's
interim the change reaches the running gate at the next image release.

## Other choices (one line each)

- Attribute source for B: the gate's own `info/attributes` over `-c core.attributesFile`
  (needs a file anyway and a flag on the call) and over a work-dir `.gitattributes` (a
  `.git*` file in a dir whose comment promises emptiness); all three behave the same in
  the probe.
- Refusal wording when the union path refuses: keep "conflicts with the default branch"
  (true, and the auto send-back already keys on it); the build may name the path if cheap.
- Where rows go in the override log (top, as its header says, or end, as most loops do):
  not this unit's call; B handles both, so it needs no change to the log's header.

## Review (pr-prep review-fix loop)

Review artifacts are kept out of the repo (this brief's Paths: line allows only this doc
and the brief), so the rubric is recorded here.

Considered overrides: the override-log row of 2026-10-12 (`feat/build-loop-u3b2`, two
merge derivations must stay alike) bears on B; the recommendation answers it with one
shared function and test 7. No other row matched.

Pass 1 (loop pass, fact-check k=1, commit ad7555fb): 21 claims; 3 Incorrect, 3 Mostly
accurate. Fixed in this revision:
- Incorrect: rows are "appended at the end" (they also go at the top, per the log's own
  header): fixed in "What was read" and the summary.
- Incorrect: the prefix check would refuse 3 merges that landed (b0570f92, 023cc81e,
  9a268937): B revised to run union only after a plain conflict, with an insertions-only
  check; B'' added as the rejected first draft.
- Incorrect: "every failure-patterns conflict was a number collision" (Q-349's was FP-187
  vs FP-188): fixed in the count and the summary; failure-patterns noted as an extension.
- Mostly accurate: decision-log count (e0c5b5e4 was a same-row edit), "2 refusals only in
  an append-only log" (4 in any), month counts (1001 rows): fixed.
Pass 2 (final confirming pass, fact-check k=3, commit 244c3636): 20 to 26 claims per
replicate, verdict agreement on every claim but three. All three replicates found one
Incorrect (doc-only, so amber under tier policy T): "case 7 would land today too"; it
conflicts today. One replicate each: "11 live files" did not name its exclusion set and
called them all instruction files (Mostly accurate); the rising-rate cause was not
checkable from code (Unverifiable). Each replicate re-derived option B on real blobs:
b0570f92, 023cc81e and 9a268937 stay clean merges, and the Q-385 and Q-389 override-log
conflicts are insertions only on both sides and land. Fixed in the next commit: case 7
reworded as a hazard (and added to test 4), the exclusion set named, the cause marked as
an inference. The fix touches only those sentences; a one-replicate check of that delta
closes the loop.
Pass 3 (delta 244c3636..74ebf577, fact-check k=1): 5 claims, 4 Verified (case 7 re-run:
plain exit 1, union exit 0 dropping line 1; the 11-file count; 023cc81e; the three clean
merges and the two insertions-only conflicts), 1 Mostly accurate: option E's cell left
out `docs/roadmap.md`, and two of the 11 name the log only in comments. Fixed in the
cell; a one-cell wording change, not re-reviewed. Rubric: 0 red, 0 amber open.
Single-sample review; absence of findings is not an attestation.
Security, performance and API critics: skipped (a markdown research doc; no code, no
shipped string; the design's bypass families are for the build's own review).

## Tests (criterion 6)

No code changed. `scripts/hermeticity-lint --root .` was run on this branch.

Hermeticity lint: passed (exit 0; "159 test file(s) checked, no unstubbed network spawns")

## For the dev cycle

Brief to write (review policy: gate code):

> **Brief: union-merge the override log in the gate's merge**
> Goal: two approved branches that each insert rows into `docs/reviews/override-log.md`
> merge through the gate without a conflict; any other change to that file on both sides
> still refuses, and every merge that lands today lands the same.
> Motive: 2 gate send-backs and 4 hand-resolved loop merges in that file between
> 2026-11-26 and 2026-12-01 (`docs/working/research-2026-12-01-gate-merge-union-review-logs.md`),
> Q-376's yes.
> Acceptance: option B as revised there (fixed list in `scripts/build-loop.sh`; union
> from a gate-owned `info/attributes`, run only after a plain conflict whose every path is
> listed; one insertions-only check shared by `merge_result` and `clean_merge`); its seven
> bats cases; a pre-mortem listing its eight bypass families; `bats` and
> `scripts/hermeticity-lint --root .` pass.
> Paths: `scripts/build-loop.sh`, `test/scripts/build-loop-check.bats` (or
> `test/scripts/build-loop-merge.bats`), its research doc.
> Out of scope: `docs/failure-patterns.md` (an extension once its FP check covers the
> chore path), `docs/decisions/log.md` (numbered, no duplicate check), `.gitattributes`,
> the override log's header.

Roadmap note for Next 2 (c): the research step is done; (c) becomes the brief above and
ends in a merge entry like the other four.
