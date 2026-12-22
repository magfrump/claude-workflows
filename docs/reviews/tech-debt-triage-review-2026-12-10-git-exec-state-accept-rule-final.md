Commit: 01a51fe6

# Tech Debt Triage: feat/git-exec-state-accept-rule, final confirming pass

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (13 files, +903/-61; 723 code lines against main, under the ~800 limit): c0072034 (the C2 code copied from 82c52102), 3797b4fa (the added-lines accept rule) and e898d91d (pass 1's fixes, the focus of this pass). Line numbers are 01a51fe6's.
**Role:** advisory contextual critic (tech-debt-triage skill). Delivery mode: self-read.
**Method:** pass 1's report (`docs/reviews/tech-debt-triage-review-2026-12-10-git-exec-state-accept-rule-p1.md`) re-checked item by item against e898d91d's diff. Read whole: `scripts/lib/git-exec-state.sh:109-245` (the accept rule through `ges_run`), `test/scripts/git-exec-state.bats:1-200`; read `scripts/lib/dev-cycle-read.sh:1154-1215` (OPTION_AWK, ANSWER_AWK to the answer rule) and `:1455-1491` (check_answer's file-row loop to its return), `scripts/dev-cycle.sh:85-96`. Ran `bats --timing test/scripts/git-exec-state.bats` under `timeout` (12/12 ok, 29 s wall; test 6 now 5.0 s, test 7 2.5 s). Ran a hermetic probe in the scratch dir (the suite's own `setup()` and helpers, `DC` pointed at this worktree): two answers files reading `Q-001: [1]` and `Q-001: seen`, the entry filed OPEN with `Q-001: seen` added and Status left OPEN; output below under TD5. Timed `git log -G'^### Q-451([[:blank:]]|$)'` over main's questions-file history (656 commits): 0.51 s (`-S`, the old walk: 0.27 s). No process left running (checked by `ps`).
**Not re-filed (considered or recorded):** `install.sh`'s three-line growth (ranked choice, C2 research doc); the override-log rows (scan walk, scan cost, commondir read, `check_brief`'s `git log -G` walk growing with history); A3 and A4 as residuals (acknowledged with revisit triggers in research §8 Residuals); commit 3797b4fa's immutable message claims.

**Pass-1 dispositions confirmed:** TD1's seven missing A19 shapes are in the loop (`bats:128-130`); TD2's back-pointer is at `dev-cycle-read.sh:1163-1164` and `:1370-1371`; TD3's skill sentence now names continuation lines and the file-answer close (`SKILL.md:447`), and the research doc's grep count reads 33; TD6's `-S` became `-G` on the heading line (`git-exec-state.sh:175`) and the quoted-heading refusal at the filing commit is tested (`bats:150-156`).

No item is red. One item changes recommendation: TD5 moves from "Carry intentionally" to "Fix opportunistically", because the prose-dispatch coupling it describes is how the fact-check's one Incorrect behavioural finding gets through (reproduced here).

---

## Tech Debt Triage: TD5 — ges_baseline dispatches on check_answer's prose, and never reads the Status itself

**Location:** `scripts/lib/git-exec-state.sh:205-214` (the `case` on check_answer's output), `:142` (GES_ADDED_AWK's Status normalisation); `scripts/lib/dev-cycle-read.sh:1476-1477` (row 17)
**Nature:** coupling (a string contract between two functions, where the accepted string carries no Status information)
**Cost of Deferral:** `+0 — inert` (the coupling does not spread; the gap is reached only through row 17)
**Failure Cost:** Low × Low — the baseline is written while the entry is still OPEN on main, but every added entry line and every answers-file line had to read seen, [1] or keep, so what is skipped is the Status close, not an objection; and the skill only calls the mode when the entry already reads ANSWERED (`SKILL.md:446`)
**Confidence:** high (reproduced; the code path read whole)
**Legibility-target:** for-author

Evidence:
- `scripts/lib/dev-cycle-read.sh:1476-1477`: `    if [[ -z "$src" ]]; then fr="$res"; src="$p:$l"` / `    elif [[ "$res" != "$fr" ]]; then echo "skip $a: $src reads $fr but $p:$l reads $res"; return; fi` — inside the file-row loop, before any open/answered test (the `$hit` tests come at `:1479` and `:1484`).
- `scripts/lib/git-exec-state.sh:212`: `    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;` — lets row 17 through; nothing after it reads the Status: `:142` maps `**Status:** ANSWERED` to `OPEN` on both sides, so GES_ADDED_AWK is Status-blind by design.
- `scripts/lib/git-exec-state.sh:197`: "write the baseline only when entry ID is ANSWERED on main's commit"; `scripts/dev-cycle.sh:91`: "once Q-NNN is ANSWERED seen, [1] or keep on the default branch".
- Probe output (scratch repo, Status line shown first): `**Needs:** you: fyi · **Opened:** 2026-12-01 · **Status:** OPEN` / `check: skip Q-001: docs/human-author/answers-12-8-26.txt:1 reads keep but docs/human-author/answers-12-9-26.txt:1 reads unrecognized` / `bmode: baseline written: 2fcf6668...` and `.git/cw-git-exec-state` exists.
- `test/scripts/git-exec-state.bats:183-186`: the row-17 test sets up `entry ANSWERED` only, so it cannot see the gap.

### Carrying Cost: Medium
Pass 1 rated this Low because an unmatched message falls to `*)` and refuses. That holds for rewording; what pass 1 missed is the other direction: a matched message that does not mean what the arm assumes. Rows 17 to 19 were let through so the stricter rule could read on, but row 17 is the one conflict row emitted before check_answer has decided the entry is ANSWERED, and the baseline mode had no Status test of its own to fall back on. The area has now produced a defect against four written statements of the rule, which is the skill's floor for Medium.

### Fix Cost
- **Scope:** localized (one file, plus one test line)
- **Effort:** minutes — after the `case`, require that the current entry's Needs line has `**Status:** ANSWERED` (the `L` records are already in `$a`), and add an `entry OPEN` variant of the row-17 case at `bats:184`. Pass 1's larger fix (a machine-readable status from check_answer) is not needed for this.
- **Risk:** low — a new refusal on a path the honest cycle does not take
- **Incremental?** yes

### Urgency Triggers
- Any caller of `--git-exec-baseline` other than step 9's ANSWERED-gated one (a manual run, a future automation).
- A new check_answer conflict row emitted before the open/answered test.

### Recommendation

**Recommendation:** Fix opportunistically

The narrow fix is a trivial single-file change (fix in place, no RPI), and it makes the four statements of the rule true rather than editing them to describe the gap. It is not "Fix now" on debt grounds: the only caller already gates on ANSWERED, and every line read still had to be ok. Whether the documented-invariant contradiction blocks the merge is the correctness critics' call, not this one's.

---

## Tech Debt Triage: TD3 — the accept rule is stated in four prose places; one drift fixed, a new one found

**Location:** `scripts/lib/git-exec-state.sh:197-202`, `:170-173`; `scripts/dev-cycle.sh:91`; `docs/working/research-2026-12-07-git-exec-state-c2.md` §8 rule 1 (:175); `skills/dev-cycle/SKILL.md:447`
**Nature:** documentation (parallel specs of one rule)
**Cost of Deferral:** `+1 stale statement per rule change` (A18 and A20 on the predecessor branch, two in pass 1, one in this pass)
**Failure Cost:** (blank)
**Confidence:** high
**Legibility-target:** for-author

Evidence:
- `docs/working/research-2026-12-07-git-exec-state-c2.md:175`: "1. `check_answer` finds the entry ANSWERED on main (unchanged; its conflict rows 17 to 19 go on to the reading below)." — row 17 does not establish ANSWERED (TD5's probe).
- `scripts/lib/git-exec-state.sh:172`: "(a filing adds one; merges are not listed, and add no line of their own)" — the fact-check's Mostly accurate: a hand-edited conflict resolution can add one.
- `scripts/lib/git-exec-state.sh:200`: "(GES_FILE_AWK), and its hash lines (identical copies count once) carry the current hash. check_answer's conflict rows (17 to 19: two sources reading" — a 160-character line where e898d91d edited a wrapped comment in place.
- Fixed since pass 1: `SKILL.md:447` now reads "and so does every answers-file line naming the ID or continuing one", and "before the `(from PATH:LINE)` of a file answer's close".

### Carrying Cost: Low
The skill line, the one an agent acts on, is now complete. The new drift is in three statements that all say "ANSWERED" where the code does not check it; if TD5's narrow fix lands, they become true with no edit. The merge-commit clause is a residual case that refuses or counts from an older filing, which is fail-closed or close to it.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes (nothing for the ANSWERED clause if TD5 is fixed; one clause for merges; a reflow of `:200`)
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next rule change, which by this branch's record will miss at least one of the four.

### Recommendation

**Recommendation:** Fix opportunistically

Ride TD5's fix: fixing the code is cheaper than rewording three statements to describe a gap. The structural option (one canonical statement, the others pointing to it) is still not worth it at four copies.

---

## Tech Debt Triage: TD4 — the accept rule is dense one-line awk inside shell strings (now with the heading predicate twice in one program)

**Location:** `scripts/lib/git-exec-state.sh:115-157` (GES_OK_AWK, GES_ENTRY_AWK, GES_ADDED_AWK, GES_FILE_AWK)
**Nature:** cognitive load in the security-relevant path ("no baseline over an objection")
**Cost of Deferral:** `+0 — inert` if the rule stays settled; each change re-pays the read cost (e898d91d was one: two of the four programs changed)
**Failure Cost:** Low × Med — a misread edit could reopen a default-allow path; the section only reports, and deleting the baseline re-flags
**Confidence:** medium (line lengths and churn measured; carrying cost a judgment)
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:129`: `f && substr($0, 1, 4) == "### " && ((h = substr($0, 5)) == id || index(h, id " ") == 1 || index(h, id "\t") == 1) { quoted = 1 }`
- `scripts/lib/git-exec-state.sh:130`: `!f && substr($0, 1, 4) == "### " { h = substr($0, 5); inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1); heads += inside; next }` — the same heading predicate written out twice, where ANSWER_AWK has it once as `heading()` (`dev-cycle-read.sh:1188-1192`).
- `scripts/lib/git-exec-state.sh:117`: `  sub(/[ \t]*\(from docs\/human-author\/answers-[^)]*:[0123456789]+\)[ \t]*$/, "", l)` — the A2 fix, added as a third rule inside `ges_ok`.
- 20 of the file's 245 lines exceed 150 characters; 17 commits across refs touch the file.

### Carrying Cost: Medium
Unchanged from pass 1 in kind. The pass-1 fixes went in cleanly and kept each program short, but they added density in place (a second copy of the heading predicate on one line, a third strip rule in `ges_ok`) rather than naming it. Medium by the skill's floor: this rule has produced defects in every review round so far, this pass's included.

### Fix Cost
- **Scope:** localized (one file, ~45 lines)
- **Effort:** hours — reflow to one rule per line, and a `heading()` function in GES_ENTRY_AWK used by both `:129` and `:130`; no behaviour change
- **Risk:** low — tests 6, 7 and 9 exercise every branch; GATE_CODE means a review pass
- **Incremental?** yes

### Urgency Triggers
- The next change to the accept rule.
- A second author maintaining the dev cycle (multi-author repos expected from 2027Q1).

### Recommendation

**Recommendation:** Fix opportunistically

Reflow with the next rule change, not as its own unit. The `heading()` extraction is the one piece worth doing whenever GES_ENTRY_AWK is next opened.

---

## Tech Debt Triage: TD2 — the entry reader's "copies" of ANSWER_AWK are adaptations, and the pointers say "copies"

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1164`, `:1194`, `:1199-1206`; `scripts/lib/git-exec-state.sh:122`, `:129`, `:142`
**Nature:** structural (two readers of the same grammar, now cross-referenced both ways)
**Cost of Deferral:** `+1 unmirrored edit per change to the questions-entry heading or Status grammar` (unchanged; the back-pointer lowers the chance the edit is missed)
**Failure Cost:** (blank: every divergence read fails closed or reads a file check_answer refuses on a commit check_answer never reads)
**Confidence:** medium (directions read; the fenced-other-heading case from fact-check r3, not re-run)
**Legibility-target:** for-author

Evidence:
- `scripts/lib/dev-cycle-read.sh:1163-1164`: "# lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end and the" / "# \"quoted\" refusal, and its GES_ADDED_AWK the Status field: change them with these."
- `scripts/lib/dev-cycle-read.sh:1194`: `infence && /^### Q-[0123456789]+ / { if (!qline) qline = NR; inside = 0 }` — any question heading in a fence; the copy at `git-exec-state.sh:129` refuses only this ID's.
- `scripts/lib/dev-cycle-read.sh:1199-1206`: the Status read by splitting the Needs line on `" · "`; `git-exec-state.sh:142` matches `\*\*Status:\*\* ANSWERED[ \t]*$` at the line's end instead.

### Carrying Cost: Low
Pass 1's gap (no pointer from the source) is closed. What remains is that the pointer promises copies, and two of the three are narrower adaptations: a Needs line whose Status is not its last field reads as an added line and declines; a filing commit with another ID's heading fenced is read where `--check-answer` would refuse the file. Both are safe today; the risk is a future editor "syncing" the copy wholesale and changing a fail-closed decline into something else without noticing the intent.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes (reword "copies" to "adapts", naming the two narrowings)
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- Any change to the `### Q-NNN` heading or Needs-line grammar.

### Recommendation

**Recommendation:** Carry intentionally

The back-pointer was the fix that mattered; the wording is worth correcting only when either side is next edited.

---

## Tech Debt Triage: TD1 — the suite pins line numbers, awk program text and check_answer's wording

**Location:** `test/scripts/git-exec-state.bats:132`, `:147`, `:149`, `:185`, `:267` (the awk-text stub)
**Nature:** testing (brittle assertions)
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** (blank)
**Confidence:** high
**Legibility-target:** for-author

Evidence:
- `test/scripts/git-exec-state.bats:132`: `[[ "$output" == "declined: Q-001's answer at docs/working/questions.md:8, a line added after filing that is not seen, [1] or keep"* ]]` — line 8 of the `entry()` template at `:31-36`.
- `test/scripts/git-exec-state.bats:185`: `run bash "$DC" --check-answer Q-001; [[ "$output" == "skip Q-001: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"* ]]` — the row-17 wording pinned in the test, as `ges_baseline`'s arm pins it in code.
- Fixed since pass 1: the loop at `:128-130` now holds the seven missing A19 shapes plus the file-answer close as an objection.

### Carrying Cost: Low
Every pin fails loudly, never vacuously: a template edit or a reworded row turns tests red. The row-17 pin at `:185` is useful (it is the check that the arm at `lib:212` still matches), but it only covers an ANSWERED entry, which is why TD5's gap passed.

### Fix Cost
- **Scope:** localized (one suite)
- **Effort:** under an hour to compute expected line numbers from the template
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next change to `entry()`'s template.

### Recommendation

**Recommendation:** Carry intentionally

The regression net that mattered (A19) is complete. The one test change worth making now is TD5's `entry OPEN` row-17 case, which belongs with that fix.

---

## Tech Debt Triage: TD6 — the filing commit is found from a history walk; merges are assumed to add no heading line

**Location:** `scripts/lib/git-exec-state.sh:170-183`
**Nature:** algorithmic (heuristic over history)
**Cost of Deferral:** `+~0.8 ms per commit to the questions files` (`-G` walk: 0.51 s at 656 commits; `-S` was 0.27 s)
**Failure Cost:** (blank: a miss refuses, or counts from an older filing of the same ID; fact-check, not run)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:175`: `  mapfile -t cs < <(git log --no-textconv --no-ext-diff --format=%H -G"^### $GES_ID([[:blank:]]|\$)" "$MAIN_SHA" -- docs/working/questions.md docs/working/questions-archive.md && echo ok)`
- `scripts/lib/git-exec-state.sh:172`: "(a filing adds one; merges are not listed, and add no line of their own)".

### Carrying Cost: Low
`-G` on the anchored heading fixes pass 1's substring miscounts (`#### ID`, `### ID0`) at about twice the walk cost, still sub-second. Each candidate is confirmed against its parents (`:178-180`), so a spurious hit costs a read. The one remaining miss is a filing introduced by a hand-edited merge resolution: refuse, or fall back to an older filing.

### Fix Cost
- **Scope:** localized
- **Effort:** hours (add `-m`/`--first-parent` handling and a test); no observed failure
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The first refusal from an entry filed through a merge resolution.
- The questions history growing past ~5,000 commits (the walk then nears 4 s per baseline run).

### Recommendation

**Recommendation:** Carry intentionally

Pass 1's concern is fixed; what is left fails closed and grows slowly.

---

## Tech Debt Triage: TD7 — GES_PERL keeps its own worktree-layout test beside the scan's

**Location:** `scripts/lib/git-exec-state.sh:24-57`; `devcontainer-config/cc-exit-scan.sh` (`scan_std_worktrees`)
**Nature:** structural (two implementations of "is this a standard worktree"), carried from c0072034; untouched by e898d91d
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** (blank)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:27`: "# The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared."

### Carrying Cost: Medium
Unchanged from pass 1: declared, reviewed four times, dense, and a git layout change would need two edits in two languages.

### Fix Cost
- **Scope:** cross-cutting (an enforcement file; `Live-verified:` and a pre-mortem)
- **Effort:** days
- **Risk:** medium
- **Incremental?** no

### Urgency Triggers
- A git release adding a file to linked worktrees' private dirs.

### Recommendation

**Recommendation:** Carry intentionally

As pass 1.

---

## Tech Debt Triage: TD8 — tag mode is threaded through cc-exit-scan.sh's globals

**Location:** `devcontainer-config/cc-exit-scan.sh` (1,415 lines; `git_exec_snapshot` and its `_snap_*` helpers); untouched by e898d91d
**Nature:** structural, carried from c0072034
**Cost of Deferral:** `+1 parallel tag array per new record source the scan learns`
**Failure Cost:** (blank)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `test/scripts/git-exec-state.bats` test 8: "tag mode only adds fields: untagged, its records are the launcher's" — still the guard (passes at 01a51fe6, 1.4 s).

### Carrying Cost: Low
As pass 1: guarded by a test comparing the two modes.

### Fix Cost
- **Scope:** localized to an enforcement file
- **Effort:** days
- **Risk:** medium
- **Incremental?** yes

### Urgency Triggers
- A third caller or mode of `git_exec_snapshot`.

### Recommendation

**Recommendation:** Defer and monitor

As pass 1.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| TD5 | ges_baseline matches check_answer's prose and reads no Status; row 17 writes the baseline for an OPEN entry (lib:205-214, read.sh:1476-1477) | Medium (was Low) | +0 (inert) | Low × Low — Status close skipped, no objection passes; caller gates on ANSWERED | Minutes | Another caller | Fix opportunistically (was Carry) |
| TD3 | Rule stated in four places; "ANSWERED" claim false for row 17 (research :175, lib :197, dev-cycle.sh:91) | Low | +1 stale statement per rule change |  | Minutes (none if TD5 fixed) | Next rule change | Fix opportunistically |
| TD4 | Dense one-line awk; heading predicate twice (lib:115-157, :129-130) | Medium | +0 if settled | Low × Med — misread edit reopens default-allow; report-only | Hours | Next rule change | Fix opportunistically |
| TD2 | "Copies" of ANSWER_AWK are narrower adaptations (read.sh:1163, lib:129, :142) | Low | +1 unmirrored edit per grammar change |  | Minutes | Grammar change | Carry intentionally (was Fix opp.; pointer added) |
| TD1 | Suite pins line numbers, awk text, row-17 wording (bats:132, :185) | Low | +0 (inert) |  | Under an hour | Template change | Carry intentionally (was Fix opp.; A19 shapes added) |
| TD6 | Filing commit via `git log -G`; merges assumed heading-free (lib:170-183) | Low | +~0.8 ms per questions commit |  | Hours | Merge-filed entry | Carry intentionally |
| TD7 | GES_PERL's own worktree-layout test (lib:24-57) | Medium | +0 (inert) |  | Days | Git layout change | Carry intentionally |
| TD8 | Tag mode threaded through cc-exit-scan.sh (1,415 lines) | Low | +1 tag array per record source |  | Days | Third mode | Defer and monitor |

### Recommended Order
1. TD5's narrow fix (a Status test in `ges_baseline` after the `case`, plus an `entry OPEN` row-17 test), if a fix round runs: minutes, one file plus one test line, and it makes TD3's three "ANSWERED" statements true with no doc edit. Fold TD3's merge clause and the `:200` reflow into the same commit.
2. TD4 (with `heading()` in GES_ENTRY_AWK) and TD2's wording at the next change to the accept rule or the entry grammar.
3. TD1, TD6, TD7 carried; TD8 re-evaluated at the scan's next mode.

## Goal-Alignment Note
- Success criterion (restated verbatim): "A markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-10-git-exec-state-accept-rule-final.md in that worktree (first line \"Commit: 01a51fe6\"), structured per the tech-debt-triage skill, every item with Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note."
- Answered: eight items in the skill's single-item structure, each with Location, verbatim Evidence, Confidence and Legibility-target, plus the summary table and order. Pass 1's four "fix opportunistically" cheap items (TD1's shapes, TD2's pointer, TD3's skill sentence, TD6's `-S`) are confirmed fixed in e898d91d. One re-rating: TD5, whose coupling is the mechanism of the fact-check's row-17 finding, reproduced here with a hermetic probe. No red, no Fix now.
- The unit's goal (an allowlist in place of a non-converging denylist) is served: no path found where an objecting line passes. The row-17 gap skips the Status close, not the reading of any line.
- Out of scope: docs/reviews/* records; the override-log rows; A3 and A4 (acknowledged residuals); commit 3797b4fa's message; whether the row-17 contradiction blocks the merge (a correctness call for the code-review rubric).
- Escalate: none.
