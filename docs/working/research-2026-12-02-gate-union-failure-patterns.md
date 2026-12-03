# Research: the gate's merge unions the failure-pattern list

Brief: `docs/working/briefs/2026-12-02-gate-union-failure-patterns.md` (unit A of section 6 of `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md`). Policy: review (gate code, so the merge goes to a `merge-gate-` entry).

Failure-pattern grep: `rg -n -i 'union|duplicate|entry form|silent|path-keyed' docs/failure-patterns.md`: FP-151 (a path-keyed guard disarmed by a file move) bears on the union list being keyed by path, so the library's path is written once (`FP_LIB`) and the list reads it; FP-205 (a reader that stops at the first line it refuses) bears on the entry-form check, which counts every inserted line rather than stopping at one. No entry on union merges.

## 1. What the code does today

- `scripts/build-loop.sh` `gate_merge P1 P2` (the one merge `merge_result`, so `--check`, `--merge` and `--land-cycle`, and `--main-log`'s `clean_merge` share): a plain `merge-tree`; when it conflicts only in `UNION_LOGS` paths, with one merge base, each such file mode 100644 in all three stages and each side inserting lines only (`inserts_only`), it re-runs the merge in the twin repo `ugit`, whose `info/attributes` names each `UNION_LOGS` path `merge=union`, and keeps it when the result drops no line of either side. `UNION_LOGS=(docs/reviews/override-log.md)`; its comment admits a log only when its rows carry no number or the gate checks duplicates after the merge.
- `fp_nums` counts library entries (`^- \*\*FP-NNN\*\*`); `fp_gaps` (run by `check_line`, so `--check` and `--merge`) refuses a merge that holds a number more often than main does and twice or more. So the failure-pattern list meets the admission rule on those callers.
- `--land-cycle` runs `merge_result` then `cycle_rules`, not `fp_gaps`. `cycle_rules` refuses every changed path `truthrule` reads as a record, and `docs/failure-patterns.md` is one (`scripts/lib/dev-cycle-read.sh` `truthrule`). That refusal is what keeps the admission rule true there (F6).
- F7: a line naming `FP-NNN` in another form (`- **FP-207:**`, an indented entry) is not counted by `fp_nums`, so a branch's such line beside main's FP-207 lands as a silent duplicate once the union admits it.

## 2. Design choices

Only one choice has three viable options: where the F7 entry-form check lives.

| Option | What | Verdict |
|---|---|---|
| (a) in `gate_merge`'s union step, for `FP_LIB` only, on the lines the incoming side (stage 3) inserts | refuses the union as a conflict naming the path, as the other union checks do | **chosen** |
| (b) in `fp_gaps`, over every merge's new lines | covers non-union merges too, but changes an existing case (an indented `    - **FP-002**` would gain a second gap) and widens the change past "the union" | dominated: scope and the "existing cases unchanged" criterion |
| (c) widen `fp_nums` to count `- **FP-207:**` | the duplicate check would then see it, but the malformed line would also count as a new entry for the fix rule, and the brief asks for an "entry form" refusal | rejected |

Path A: (a). The F7 risk exists only because the union keeps both sides' lines at one place; without the union such a branch conflicts and goes back to its loop as today.

One-line notes on the other choices:
- Which lines count as "naming FP-NNN": any inserted line holding `FP-` and a digit, compared by count with `fp_nums` over the same lines (every line naming a number must be an entry). Reuses `fp_nums` (S3) and is stricter than an "entry-like start" pattern; the library has only three non-entry lines naming numbers, all in its header, which a branch does not insert at the end.
- Which side: stage 3 only, the side the merge brings in (the branch for `merge_result`, the second parent for `clean_merge`). Main's own lines were judged when they landed.
- `FP_LIB` moves up beside `UNION_LOGS` and the list names it, so the path is written once (FP-151).

## 3. Plan

1. Tests first. `test/scripts/build-loop-check.bats`, beside the override-log union cases: (union 8) two branches each appending an FP entry at the end merge clean, main's first; (union 9) a side changing an existing entry refuses with "a side removes or changes a line"; (union 10) two sides appending one number union-merge and then refuse as the `fp_gaps` duplicate; (union 11, F7) a branch inserting `- **FP-207:** x` or `  - **FP-207** x` beside main's `- **FP-207**` refuses as "not in the library's entry form". `test/scripts/build-loop-merge.bats`: (F6) `--land-cycle` refuses a chore branch whose FP line conflicts with main's: the union merges, `cycle_rules` refuses the record path. `ok_log` gains an optional path argument; no existing case changes.
2. `scripts/build-loop.sh`: `UNION_LOGS=(docs/reviews/override-log.md "$FP_LIB")`, `FP_LIB` moved above it; the comment names the F6 coupling; `gate_merge` runs the entry-form check for `FP_LIB` after the inserts-only check; header text (`--check`'s union paragraph, `--land-cycle`, `--merge`, `--main-log`, `log_class`) names the list.
3. Run the touched suites, shellcheck, hermeticity lint, health check, `confine-tests.sh --probe`.

## 4. Pre-mortem: bypass families (what a planted or mistaken FP line could slip through the union)

Seeded from the approval-carry research doc's section 5 (families (a)-(h) there; F6 and F7 of its security review).

1. **Duplicate number through the union** (the motive's own risk). Two sides take one number. Union keeps both; `fp_gaps` refuses as a duplicate on `--check`/`--merge` (union 10), and step 7's auto send-back handles it. Residual: none when both lines are entries; a main-side non-entry line is item 7.
2. **A caller that runs no `fp_gaps`** (F6): `--land-cycle`. Kept safe only by `cycle_rules` refusing any change to the library (`truthrule` record). If someone later lets the cycle edit the library, the union would land duplicates unseen; the `UNION_LOGS` comment names this coupling and the F6 case pins the refusal.
3. **A line the counter does not see** (F7): `- **FP-207:**`, an indent, a code span, a CR. Refused when the incoming side inserts any line naming `FP-<digit>` that `fp_nums` does not count (union 11). A CR-terminated entry counts (fp_nums strips it). Residual: a line naming the number without the `FP-` prefix (`FP 207`, `FP‑207` with a non-ASCII hyphen) is not a number any reader of the library resolves either, so it duplicates nothing the gate or a grep for `FP-207` reads.
4. **Edit hidden as insertion**: a side changes an existing entry (renumbers main's). `inserts_only` refuses any removed or changed line before the union runs (union 9), and the post-union check refuses a merge that drops a side's line (existing union 4 case, path-agnostic).
5. **Config or attributes that widen the union**: the union attributes are the gate's (`ugit`), never a checkout's; a branch's `.gitattributes` naming another file is ignored (existing union 5). A caller's `merge.union.driver` is caught by the drop check (existing union 4).
6. **`--main-log` reading a hand-made merge as gate or chore** (pass-1 fact-check claims 8a and 18, security finding 2): `clean_merge` shares `gate_merge`, so a hand-made merge whose tree equals the union now reads gate or chore where it read other, even when it holds a number twice, since `log_class` runs neither `fp_gaps` nor `cycle_rules`. Accepted residual, stated in the `UNION_LOGS` comment and `--main-log`'s usage: `--main-log` classifies provenance and lands nothing, and at the base a hand-made chore merge that changed the library without a conflict (a duplicate included, when the two insertions do not touch) already read chore. The union widens that to the adjacent-append case. Adding a duplicate check to `log_class` was not chosen: it would guard a report, not a landing, and a hand-merge already bypasses it (S1).
7. **Main's own malformed line** (security finding 1): `fp_form` checks the branch's insertions only (stage 3). If main took FP-003 in a non-entry line (`- **FP-003:** m`) and the branch appends `- **FP-003** x` at the same place, the union keeps both, `fp_gaps` counts one FP-003 (new), and the duplicate lands. Main's lines are honest slips S1 keeps in scope, so this is a stated residual, not out of scope: without the union the same branch would merge main in, keep both lines and land the same tree, and a non-adjacent insertion lands it at the base too. Checking stage 2 as well was not chosen: the refusal would name a line the branch cannot fix, sending the loop back for nothing.

## 5. Verification

- Touched suites (`build-loop-check.bats`, `build-loop-merge.bats`, `build-loop-orchestrator.bats`): 180 ok, 0 not ok, at the final HEAD before the status change. The new cases are union 8-11 in the check suite and F6 in the merge suite.
- Shellcheck as the health check runs it (`-x -e SC1091 -s bash -S warning`) on `scripts/build-loop.sh` and both suites: clean. `scripts/hermeticity-lint --root .`: exit 0.
- `scripts/health-check.sh` on the branch (at f9980843, whose only later change is comment text): "All checks passed.", exit 0.
- `scripts/confine-tests.sh --probe` exited 3; its first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the suites ran through bats directly, with the hermeticity lint as the check, per the brief.
- Size: `scripts/build-loop.sh` +50 / -13, against the estimate of about 40; most of the excess is the comment naming the F6 coupling and the two residuals the review asked for.
- Review: two /code-review passes (pass 1 `--loop-pass`, final full-branch at fact-check k=3), plus a one-replicate fact-check of the final wording fixes; rubric at `docs/reviews/code-review-rubric-2026-12-02-feat-gate-union-failure-patterns.md`.

## For the dev cycle

- `skills/dev-cycle/SKILL.md` does not name the override log as the only unioned file: `rg -n -i 'union|override.log' skills/dev-cycle/` finds nothing. No skill text needs changing.
- Two refusal shapes change, and step 7's routing already covers both (it matches "conflicts with the default branch" and "failure-pattern gaps"): a branch that shares an FP number with main now arrives as an fp_gaps gap, "renumber the branch's entry", where it was a conflict; a chore branch whose library line conflicts with main's now gets `--land-cycle`'s record refusal for `docs/failure-patterns.md` where it got the conflict refusal.
- A new refusal: a branch inserting a line naming FP-NNN that is not an entry ("- **FP-NNN**") where the library conflicts is sent back with "not in the library's entry form". If that line is prose rather than a malformed entry, the loop's fix is to merge the default branch by hand, not to reformat it.
- Accepted residuals (section 4, items 6 and 7): `--main-log` reads a hand-made union merge holding a number twice as gate or chore; a non-entry line main took a number in can sit beside the branch's entry for it. Both existed without a conflict at the base.
- F6 coupling: if the cycle is ever allowed to edit the library, `--land-cycle` needs fp_gaps' duplicate check first; the `UNION_LOGS` comment and the F6 test pin this.
