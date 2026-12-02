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
  both sides only appended.
- Count since 2026-11-01: 2 gate refusals were for a conflict only in an append-only log,
  both in `docs/reviews/override-log.md` (2026-11-26 and 2026-12-01). Loops resolved the
  same file by hand in 4 merges of main. `docs/failure-patterns.md` conflicted in 4 merges
  (1 gate refusal), but every one was two branches taking the same FP number, which union
  would not fix (the gate already refuses a duplicate FP number). `docs/decisions/log.md`
  conflicted once, also a numbering collision.
- Recommendation: option B, a fixed one-path list (`docs/reviews/override-log.md`) in the
  gate's own code, merged with git's built-in union driver through the gate repo's
  `info/attributes`, plus an append-only check that refuses as a conflict whenever the
  union result is not "main's file, then the branch's appended lines". About 30 lines of
  `scripts/build-loop.sh` and 6 bats cases. It is gate code, so it lands through a merge
  entry (owner review); no owner call beyond Q-376's yes is needed to brief it.

## What was read (criterion 1)

- `docs/roadmap.md` Next 2 (c) (lines 245-272) and the Idea "Union-merge the append-only
  review logs" (line 428): the Idea proposed a `merge=union` line in `.gitattributes`; the
  owner said yes (Q-376 line B5, 2026-11-25). The roadmap's 2026-11-26 note says why that
  line alone would do nothing in a gate merge.
- `scripts/build-loop.sh`:
  - `gate_repo` (lines 1302-1321): a git dir with no config but the object format, "no
    modules/, info/ or shallow", an empty work dir, so merge-tree reads no repo config and
    no checkout `.gitattributes`. Every gate git call goes through `gate_git`, which also
    refuses when git writes to stderr.
  - `merge_result` (lines 1362-1377): `merge-tree --write-tree --no-messages MAIN TIP`;
    exit 1 means a conflict, and its callers print "refuse ...: BRANCH conflicts with the
    default branch" (`check_line`, line 1689, for `--check` and `--merge`) or "refuse HEAD:
    it conflicts with the default branch" (`land_cycle`, line 2850, for chore landings).
  - `clean_merge` (lines 2293-2302): the same merge-tree call; its comment says "keep the
    two alike, or every gate merge reads other" in `--main-log`.
  - The FP library check (lines 1640-1655) already refuses a merge that holds one FP
    number twice ("renumber the branch's entry").
- `scripts/lib/`: `git_harden` is defined at `scripts/lib/dev-cycle-read.sh` line 351, used by the scripts
  that source it; `GATE_CODE` (`scripts/lib/dev-cycle-read.sh` line 1052) already covers
  `scripts/build-loop.sh`, so a change there is gate code by path.
- `docs/constraints.md`: H1 (gate logic from a copy the change cannot edit; checkout git
  attributes are input, not logic), H2 (fail closed and loudly), H3 (hermetic tests), S3
  (one mechanism per job), S5 (status quo is valid), S8 (small units).
- `docs/reviews/override-log.md`: an append-only table under `## Entries`, rows
  `| Date | PR ref | Finding | ... |`, unnumbered, appended at the end of the file (1080
  lines; 697 rows dated October, 188 November, 2 December).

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

| Date | Brief | Conflicted paths | Append-only log only? |
|---|---|---|---|
| 11-01 | relax-referenced-prose-stops (Q-244) | `docs/decisions/log.md` (both added row 79) | yes, but numbered |
| 11-01 | relax-dev-cycle-skill-prose (Q-243) | `skills/dev-cycle/SKILL.md`, a bats file | no |
| 11-20 | ask-counter (Q-344) | `skills/dev-cycle/SKILL.md` | no |
| 11-20 | report-findings-f8-f12 (Q-349) | `docs/failure-patterns.md` (FP-187 vs FP-188 slot) | yes, but numbered |
| 11-24 | board-answer-file (Q-373) | `guides/cross-project-board.md`, `scripts/board.sh`, a bats file | no |
| 11-26 | code-review-every-pass (Q-385) | `docs/reviews/override-log.md` | **yes** |
| 12-01 | questions-feedback-guard-review-fix-loop (Q-389) | `docs/reviews/override-log.md` | **yes** |

Loop-side merges of main that hit a conflict since 2026-11-01 (10 on main's history, 1 on
an unmerged branch):

| Merge | Branch | Conflicted paths |
|---|---|---|
| 89a23152 (12-01) | fix/questions-feedback-guard-review-fix-loop | override-log.md |
| c6c5f843 (12-01, unmerged) | feat/dev-cycle-one-decision-entries | override-log.md |
| d9b4b047 (11-26) | feat/code-review-every-pass | override-log.md |
| 49973d5d (11-26) | fix/questions-feedback-guard-review-fix-loop | failure-patterns.md, override-log.md |
| e6cff0e5 (11-25) | feat/dev-cycle-owner-facing-fixes | failure-patterns.md |
| 3f11e220 (11-20) | fix/report-findings-f8-f12 | failure-patterns.md |
| 28582250 (11-13) | fix/cc-verify-clean-and-relative-repo | failure-patterns.md |
| e0c5b5e4 (11-07) | feat/q125-sandbox-on-main | decisions/log.md plus four code files |
| e3c0d605, b9dd4080, 0e5e87d5 | board-answer-file, ask-counter, remove-worktrees | code and skill files |

Every `failure-patterns.md` conflict was a number collision: both sides added the same
next FP number (e.g. 3f11e220: FP-187 vs FP-188 for the same slot; e6cff0e5: both added
FP-191; 49973d5d: both FP-197 to FP-200), and the hand resolution renumbered. Union would
keep both entries with one number, and the gate's FP check would then refuse "holds FP-N
2 times ... (renumber the branch's entry)": a send-back either way. The same holds for
`docs/decisions/log.md`'s numbered rows (with no duplicate check to catch it). So union
helps exactly one file today: `docs/reviews/override-log.md`, the only unnumbered
append-only log in the counts. Its conflicts all fall on or after 2026-11-26, the day
build loops started running a full code review on every pass (which writes override
rows more often), so the rate is recent and probably rising: 2 gate send-backs and 4
hand resolutions in 6 days.

## Probe: what the gate repo's merge-tree reads

Script: a throwaway repo and gate-style git dirs under the session scratchpad (no
network, nothing in /workspace). git 2.39.5, the sandbox's version (the image's was not checked here).
Base `# log | a | | b |`; branch A appends `| A1 |`, branch B appends `| B1 |`.

| # | Attribute source | merge-tree exit | Result |
|---|---|---|---|
| 1 | none (today's gate) | 1 | conflict |
| 2 | `.gitattributes` in the gate's empty work dir | 0 | A1 then B1 |
| 3 | gate git dir's `info/attributes` | 0 | A1 then B1 |
| 4 | `-c core.attributesFile=<gate file>` | 0 | A1 then B1 |
| 5 | `.gitattributes` with `merge=union` committed on side A, no gate attributes | 1 | conflict: a tree's attributes are not read |
| 6 | union; both sides edit row `a` differently | **0** | both edited rows kept: `a-C`, `a-E` |
| 7 | union; one side deletes line 1 and appends, the other appends | 0 | line 1 gone, both appends kept |
| - | `git --attr-source=` | 129 | unknown option before git 2.40 |

Cases 2-4 show the gate can turn union on from its own code; case 5 shows a branch
cannot (H1 holds as built). Case 6 is the hazard: union turns a real conflict into a
silent duplicate, so union alone would ship a check that degrades without saying so (H2).
Case 7 is ordinary merge behaviour (non-overlapping hunks) and would land today too.

## Divergent design (criterion 3)

Motive (S5): real, measured above, and narrower than the Idea said: one file, two gate
send-backs, four hand resolutions, all in the last six days. Each send-back costs a loop
re-dispatch that merges main and re-runs the review-fix loop (a full code-review pass);
each hand resolution costs a loop a merge and its review re-run.

Candidates:

- **A. Do nothing.** A conflict in the override log stays a send-back (`auto send-back`,
  under the 3-dispatch cap) and the loop resolves it.
- **B. Gate-owned union with an append-only check.** A fixed list in `build-loop.sh`
  (today one path); `gate_repo` writes `info/attributes` (`/<path> merge=union`) into its
  own git dir, so `merge_result`, `clean_merge` and `land_cycle` all see it. After a clean
  merge, for each listed path both sides changed: require one merge base, the base's blob
  a byte prefix of main's and the tip's, and the merged blob equal to main's blob plus the
  tip's bytes after the base; else return 1 (conflict, today's refusal).
- **B'. Union with no check.** B without the append-only check (about 5 lines).
- **C. Gate-built append merge, no union driver.** On a conflict whose every path is
  listed and append-only on both sides, the gate builds the merged blob itself
  (hash-object) and rewrites the tree (a temp index or mktree), then `clean_merge` must
  rebuild the same.
- **D. A custom `merge.<driver>` the gate passes with `-c`.** A gate-owned driver
  script that appends; git runs it through the shell from a config string.
- **E. Per-branch review-log files.** Loops write rows to
  `docs/reviews/override-log.d/<branch>.md`; the code-review skill reads the directory.
  No gate change; the conflict cannot happen.
- **F. A `.gitattributes` the owner commits by hand.** It helps loops' own `git merge`
  of main in their checkouts, but no gate merge (probe case 5), so the send-back stays.

| Option | H1 | H2 | Size (S8) | Files on the floor | Removes gate send-backs | Removes loop hand merges |
|---|---|---|---|---|---|---|
| A | n/a | n/a | 0 | none | no | no |
| B | ok: list in gate code, gate's own git dir | ok: non-append falls to conflict | ~30 lines + ~6 bats cases | `scripts/build-loop.sh` (gate code) | yes | yes (no send-back to cause them) |
| B' | ok | **fails**: case 6 lands a silent duplicate | ~5 lines | same | yes | yes |
| C | ok | ok | ~60-80 lines, a tree rewrite twice | same | yes | yes |
| D | ok if the driver is image-side | ok | driver script + config, shell string | gate code + a new script | yes | yes |
| E | n/a | n/a | skill, references, rubric-check, pr-prep, review-fix-loop, tests | instruction files | yes | yes |
| F | ok | n/a | 1 line | `.gitattributes` (truth file) | **no** | yes |

B' fails H2 and is dropped. F does not meet the goal (gate send-backs stay). C and D do
what B does with more code and, for D, a shell-parsed driver string (CLAUDE.md's argv
rule) and a new script needing a call path; both are dominated by B, which uses git's
built-in driver. E removes the conflict at the source but rewrites the code-review
skill's log contract, its `consult before rendering` reader and every file that names
the log (about ten live files), for one file's conflicts: dominated by B on size and on
S3 (one log, one grammar). Between A and B: B removes a recurring, rising cost (a full
review re-run per send-back) for about 30 lines of tested gate code; A's cost is real and
recurs. Path A of divergent design: B dominates; no tentative pick and no question.

## Recommendation (criterion 4)

Build option B.

What it changes:
- `scripts/build-loop.sh` (about 30 lines):
  - a fixed array, e.g. `UNION_LOGS=(docs/reviews/override-log.md)`, with a comment that
    only an unnumbered append-only file may join it (a numbered one, such as
    `docs/failure-patterns.md` or `docs/decisions/log.md`, would get duplicate numbers);
  - `gate_repo`: `mkdir` its `info/` and write one `/<path> merge=union` line per entry
    (update the "no info/" comment);
  - a function, e.g. `append_only_merge MAIN TIP TREE`, run by `merge_result` after a
    clean merge and by `clean_merge`, so the two stay alike: for each listed path whose
    blob differs between base and main and between base and tip, refuse (return 1) unless
    `merge-base --all` gives one base, main's and the tip's blobs are regular files whose
    bytes start with the base's bytes, and the merged blob's bytes are main's followed by
    the tip's bytes after the base (compared by `hash-object --no-filters --stdin`).
- Tests (H3; `test/scripts/build-loop-check.bats` or `build-loop-merge.bats`, hermetic):
  1. two branches appending to the override log: `--check` ok, `--merge` lands both rows;
  2. both edit one existing row: refused as a conflict (probe case 6);
  3. a branch commits `.gitattributes` with `merge=union` for another file: that file
     still conflicts (probe case 5);
  4. criss-cross history (two merge bases): refused as a conflict;
  5. the log deleted or made a symlink on one side: refused;
  6. `--main-log` reads a union-landed gate merge as `gate`, not `other`.

Bypass families (H1, H2), for the build's pre-mortem:
- *Checkout-sourced attributes*: a branch's `.gitattributes` or git config widening the
  list. Closed as built: the gate repo reads neither (case 5); test 3 pins it.
- *Silent union of a real conflict*: a non-append edit on both sides (case 6). Closed by
  the append-only check; test 2.
- *Ambiguous base*: criss-cross merges, where ort merges the bases first. Refused; test 4.
- *Twin drift*: `merge_result` and `clean_merge` diverging, so `--main-log` would read a
  gate merge as `other` (a false alarm, not a false pass). One shared function; test 6.
- *Wrong-shaped file*: the log moved, deleted, or turned into a symlink or gitlink on one
  side. The check requires regular-file blobs on both sides; test 5.
- *A future numbered entry in the list*: duplicate numbers with no conflict. The list's
  comment forbids it, and the FP library check still refuses duplicate FP numbers.
- *Degraded git*: a git that ignored `info/attributes` would leave the conflict, which is
  today's refusal: degradation narrows (H2).

What it does not change: loops' own `git merge` of main in a checkout still has no union
(a loop rarely needs that merge once the gate stops sending these back), and the
failure-patterns and decision-log conflicts stay send-backs, because they are number
collisions.

Owner call: none beyond Q-376's yes. The mechanism differs from the Idea's text (gate code
instead of a `.gitattributes` line, one file instead of all append-only logs), and the
owner sees that difference in the merge entry the build needs anyway: `scripts/build-loop.sh`
is gate code (`GATE_CODE`), so the unit cannot self-merge. No `Live-verified:` trailer is
needed (`hooks/live-verify-gate.sh` covers `devcontainer-config/` files only). Under H1's
interim the change reaches the running gate at the next image release.

## Other choices (one line each)

- Attribute source for B: `info/attributes` in the gate's git dir over `-c
  core.attributesFile` (needs a file path anyway, and every gate_git call would need the
  flag) and over a work-dir `.gitattributes` (a `.git*` file in a dir whose comment
  promises emptiness); all three behave the same in the probe.
- Refusal wording for a failed append check: keep "conflicts with the default branch"
  (true, and the auto send-back already keys on it) rather than a new message; the brief
  for the build may add the path to the message if it is cheap.

## Tests (criterion 6)

No code changed. `scripts/hermeticity-lint --root .` was run on this branch: see the
result line below.

Hermeticity lint: passed (exit 0; "159 test file(s) checked, no unstubbed network spawns")

## For the dev cycle

Brief to write (review policy: gate code):

> **Brief: union-merge the override log in the gate's merge**
> Goal: two approved branches that each append rows to `docs/reviews/override-log.md`
> merge through the gate without a conflict, and any other change to that file on both
> sides still refuses. Motive: 2 gate send-backs and 4 hand-resolved loop merges in that
> file between 2026-11-26 and 2026-12-01 (this research doc), Q-376's yes.
> Acceptance: option B as above (fixed list in `scripts/build-loop.sh`, `info/attributes`
> written by `gate_repo`, one append-only check shared by `merge_result` and
> `clean_merge`); the six bats cases above; a pre-mortem listing the seven bypass families
> above; `bats` and `scripts/hermeticity-lint --root .` pass.
> Paths: `scripts/build-loop.sh`, `test/scripts/build-loop-check.bats` (or
> `test/scripts/build-loop-merge.bats`), the research doc.
> Out of scope: `docs/failure-patterns.md` and `docs/decisions/log.md` (number
> collisions; a renumbering merge is a separate Idea), `.gitattributes`.

Roadmap note for Next 2 (c): the research step is done; (c) becomes the brief above and
ends in a merge entry like the other four.
