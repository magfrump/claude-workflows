Commit: 35f2a398

# Tech Debt Triage: feat/git-exec-state-accept-rule, second final confirming pass

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (13 files, +913/-61; 733 code lines against main, under the ~800 limit): c0072034, 3797b4fa, e898d91d and b1ac2e78 (final pass 1's fixes, the focus of this pass). Line numbers are 35f2a398's.
**Role:** advisory contextual critic (tech-debt-triage skill). Delivery mode: self-read.
**Method:** the previous final pass's report (`docs/reviews/tech-debt-triage-review-2026-12-10-git-exec-state-accept-rule-final.md`, at 01a51fe6) re-checked item by item against b1ac2e78's diff. Read whole: `scripts/lib/git-exec-state.sh:105-249` (GES_OK_AWK through `ges_run`), `test/scripts/git-exec-state.bats:1-45` and `:126-196` (helpers, tests 6 and 7); read `scripts/lib/dev-cycle-read.sh:1155-1215` (the pointer comment, OPTION_AWK, ANSWER_AWK to its Needs read), research-2026-12-07 §8 (`:170-216`) and research-2026-12-09's tail. Ran `timeout 300 bats --timing test/scripts/git-exec-state.bats` (12/12 ok; test 6 5.0 s, test 7 2.6 s). Ran a hermetic probe in the scratch dir (the suite's own `setup()` and helpers, `DC` pointed at this worktree): the fact-check's case, output under TD5. No process left running (checked by `ps`).
**Not re-filed (considered or recorded):** `install.sh`'s three-line growth; the override-log rows (scan walk, scan cost, commondir read, `check_brief`'s `git log -G` walk); A3, A4 and A11 as acknowledged residuals with revisit triggers (research §8); immutable commit messages.

**Previous dispositions confirmed against b1ac2e78:** TD5's narrow fix landed (a Status test in `ges_baseline` after the `case`, `lib:224-226`, and an `entry OPEN` row-17 test, `bats:189-191`), but reads more lines than check_answer does: see TD5. TD3's merge clause is fixed (`lib:174-175`, A14). TD2's pointer was reworded (`dev-cycle-read.sh:1164-1166`), and now carries a claim that is false in one direction: see TD3. TD4 changed in place (the quoted test rewritten to ANSWER_AWK's rule, A12; the heading line emitted, A10), adding a third heading predicate form.

No item is red. No recommendation changes; TD5 stays "Fix opportunistically" with the same Low × Low failure cost, now one step further from reach.

---

## Tech Debt Triage: TD5 — ges_baseline's own Status read is broader than check_answer's

**Location:** `scripts/lib/git-exec-state.sh:224-226` (the new Status grep over `$a`), `:144` (GES_ADDED_AWK's ANSWERED→OPEN rewrite), `:131-135` (GES_ENTRY_AWK emits fenced lines as L records); `scripts/lib/dev-cycle-read.sh:1200-1209` (ANSWER_AWK: only the first unfenced Needs line)
**Nature:** coupling (two readers of "is this entry ANSWERED", the second written to cover a gap in the first, with a different scope)
**Cost of Deferral:** `+0 — inert` (the gap is reached only through row 17 plus a Needs-shaped line inside a fence in the entry)
**Failure Cost:** Low × Low — the baseline is written while the entry header still reads OPEN, but every added entry line and every answers-file line still had to read seen, [1] or keep; and the skill only calls the mode when the entry already reads ANSWERED (`SKILL.md:446`)
**Confidence:** high (reproduced; the units read whole)
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:225`: `  grep -qE $'^L\t[0-9]+\t\\*\\*Needs:\\*\\* .*\\*\\*Status:\\*\\* ANSWERED[ \t]*$' <<<"$a" \` — any L record, and GES_ENTRY_AWK emits fenced lines as L records (`:123`: "per line, the heading and fenced ones too").
- `scripts/lib/dev-cycle-read.sh:1196` and `:1200`: `fence($0) { next }` / `!header && /^\*\*Needs:\*\*/ {` — check_answer reads only the first unfenced Needs line.
- `scripts/lib/git-exec-state.sh:144`: `if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k)` — same breadth, so flipping a fenced Needs line from OPEN to ANSWERED adds no line.
- `scripts/lib/dev-cycle-read.sh:1164-1165`: "its GES_ADDED_AWK and ges_baseline read the Status only at the / Needs line's end (narrower, so they refuse or decline more)" — narrower in the end-of-line direction, broader in the fenced-line direction.
- Probe (scratch repo; entry filed with a fenced copy of its Needs line, the fenced copy flipped to ANSWERED, `Q-001: seen` added, answers files `Q-001: [1]` and `Q-001: seen`): header line `**Needs:** you: fyi · **Opened:** 2026-12-01 · **Status:** OPEN` / `check: skip Q-001: docs/human-author/answers-12-8-26.txt:1 reads keep but docs/human-author/answers-12-9-26.txt:1 reads unrecognized` / `bmode: baseline written: ed53e500...` and `.git/cw-git-exec-state` exists. The same probe without the flip refuses `Q-001 is not marked ANSWERED`, so the new check works for the unfenced case.
- `test/scripts/git-exec-state.bats:189-191`: the R1 test uses the `entry()` template, which has no fenced Needs line, so it cannot see this.

### Carrying Cost: Medium
The area has now produced a defect in the fix written for the previous one, which keeps it at the skill's Medium floor. The root is unchanged: ges_baseline re-derives the Status with its own regex rather than reading it the way check_answer does, so every new reader of "ANSWERED" in this file is another place for scope to differ.

### Fix Cost
- **Scope:** localized (one file, plus one test case)
- **Effort:** minutes — have GES_ENTRY_AWK emit an `S<TAB>STATUS` record from the first unfenced Needs line (it already tracks `f`), test that record at `:225`, and restrict `:144`'s rewrite to that line's number; add a fenced-Needs variant beside `bats:189`.
- **Risk:** low — a new refusal on a path the honest cycle does not take
- **Incremental?** yes

### Urgency Triggers
- Any caller of `--git-exec-baseline` other than step 9's ANSWERED-gated one.
- A new check_answer conflict row emitted before its open test.

### Recommendation

**Recommendation:** Fix opportunistically

A trivial single-file fix (in place, no RPI) that makes the three statements in TD3 true without rewording them. Not "Fix now" on debt grounds: the gate needs row 17 plus a Needs-shaped line in a fence, the only caller gates on ANSWERED, and every line read still had to be ok. Whether the documented-invariant contradiction blocks the merge is the code-review rubric's call.

---

## Tech Debt Triage: TD3 — the accept rule is stated in four prose places; b1ac2e78 fixed one drift and added one

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:175`, `:215`; `scripts/lib/git-exec-state.sh:199-202`; `scripts/lib/dev-cycle-read.sh:1164-1165`; `scripts/dev-cycle.sh:91`; `skills/dev-cycle/SKILL.md:447`
**Nature:** documentation (parallel specs of one rule, plus a dangling pointer)
**Cost of Deferral:** `+1 stale statement per rule change` (A18 and A20 on the predecessor branch, two in pass 1, one in final pass 1, and b1ac2e78's "narrower" comment)
**Failure Cost:** (blank)
**Confidence:** high
**Legibility-target:** for-author

Evidence:
- `docs/working/research-2026-12-07-git-exec-state-c2.md:175`: "and the entry's Needs line ends `**Status:** ANSWERED` (read here too, because row 17 skips before `check_answer`'s open test: final pass 1, R1)." — "the entry's Needs line" is any Needs-shaped line, fenced included (TD5's probe).
- `scripts/lib/dev-cycle-read.sh:1165`: "Needs line's end (narrower, so they refuse or decline more): change them with these." — false for a fenced Needs line, where the copy accepts more.
- `docs/working/research-2026-12-07-git-exec-state-c2.md:215`: "Review pass 1's fixes: see the review record in `docs/working/research-2026-12-09-git-exec-state-accept-rule.md`." — that doc's `## Review` section is still "(Filled in by the review-fix loop below.)" (`:26`).
- `scripts/lib/git-exec-state.sh:202`: "(GES_FILE_AWK), and its hash lines (identical copies count once) carry the current hash. check_answer's conflict rows (17 to 19: two sources reading" — still unreflowed; and `:175` a 200-plus-character comment line added by b1ac2e78.
- Fixed since the previous pass: `lib:174-175` now says what a merge-only filing does (A14).

### Carrying Cost: Low
The skill line, which an agent acts on, is accurate. The ANSWERED statements become true with TD5's fix and no edit; the "narrower" comment needs one word changed or the same fix. The placeholder pointer misleads a reader looking for pass 1's dispositions, which live in `docs/reviews/`.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes (fill the review section or repoint `:215` at the rubric; reflow `lib:175` and `:202`)
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next rule change, which by this branch's record will miss at least one statement.

### Recommendation

**Recommendation:** Fix opportunistically

Ride TD5's fix, and fill or repoint the research-2026-12-09 review section in the dispositions commit this loop writes anyway.

---

## Tech Debt Triage: TD4 — the accept rule is dense one-line awk; the heading predicate now appears in three forms

**Location:** `scripts/lib/git-exec-state.sh:115-159` (GES_OK_AWK, GES_ENTRY_AWK, GES_ADDED_AWK, GES_FILE_AWK), `:225`
**Nature:** cognitive load in the security-relevant path ("no baseline over an objection")
**Cost of Deferral:** `+0 — inert` if the rule stays settled; each change re-pays the read cost (b1ac2e78 changed two of the four programs and added a fifth regex in shell)
**Failure Cost:** Low × Med — a misread edit could reopen a default-allow path; the section only reports, and deleting the baseline re-flags
**Confidence:** medium (line lengths and churn measured; carrying cost a judgment)
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:130`: `infence && (/^### Q-[0123456789]+ / || ((h = substr($0, 5)) == id && substr($0, 1, 4) == "### ")) { quoted = 1 }`
- `scripts/lib/git-exec-state.sh:132`: `!f && substr($0, 1, 4) == "### " { h = substr($0, 5); inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1); heads += inside; if (inside) o[++n] = "L\t" NR "\t" $0; next }` — the full predicate; `:130` uses a bare-equality form of it; ANSWER_AWK has it once as `heading()` (`dev-cycle-read.sh:1189-1193`).
- The Needs/Status regex is now written twice in this file (`:144` in awk, `:225` in shell ERE) and once differently in ANSWER_AWK (split on `" · "`).
- 22 of the file's 249 lines exceed 150 characters (20 at 01a51fe6); 18 commits across refs touch the file.

### Carrying Cost: Medium
Each fix round has gone in cleanly but in place, adding a form rather than naming one. TD5's gap is a direct product: a second Status reader written beside the first instead of shared with it. Medium by the skill's floor (defects in every review round so far, this pass's included).

### Fix Cost
- **Scope:** localized (one file, ~50 lines)
- **Effort:** hours — reflow to one rule per line, a `heading()` function in GES_ENTRY_AWK used by `:130` and `:132`, and TD5's `S` record as the one Status reader; no behaviour change beyond TD5
- **Risk:** low — tests 6, 7 and 9 exercise every branch; GATE_CODE means a review pass
- **Incremental?** yes

### Urgency Triggers
- The next change to the accept rule.
- A second author maintaining the dev cycle (multi-author repos expected from 2027Q1).

### Recommendation

**Recommendation:** Fix opportunistically

The `S` record is the piece worth doing with TD5's fix; the reflow and `heading()` wait for the next rule change.

---

## Tech Debt Triage: TD2 — the entry reader's "copies" of ANSWER_AWK are adaptations

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1166`; `scripts/lib/git-exec-state.sh:122-126`, `:130`, `:144`, `:225`
**Nature:** structural (two readers of the same grammar, cross-referenced both ways)
**Cost of Deferral:** `+1 unmirrored edit per change to the questions-entry heading or Status grammar`
**Failure Cost:** (blank: the heading and quoted adaptations fail closed; the Status adaptation's one open direction is TD5)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/dev-cycle-read.sh:1163-1166`: "# lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end and the / # \"quoted\" refusal; its GES_ADDED_AWK and ges_baseline read the Status only at the / # Needs line's end (narrower, so they refuse or decline more): change them with these."
- `scripts/lib/git-exec-state.sh:124-125`: "\"quoted\" (ANSWER_AWK's rule: a question heading / # inside a fence, or ID's bare heading there)" — the quoted test now matches ANSWER_AWK's and refuses more; the comment says so.

### Carrying Cost: Low
Improved since the previous pass: the quoted refusal is ANSWER_AWK's rule (A12) and the pointer names the Status adaptation. The remaining inaccuracy ("narrower") is tracked in TD3 and disappears with TD5's fix.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- Any change to the `### Q-NNN` heading or Needs-line grammar.

### Recommendation

**Recommendation:** Carry intentionally

The pointer does its job; its one wrong word rides TD5.

---

## Tech Debt Triage: TD1 — the suite pins line numbers, awk program text and check_answer's wording

**Location:** `test/scripts/git-exec-state.bats:132`, `:151`, `:187`, `:270-273` (the awk-text stub)
**Nature:** testing (brittle assertions)
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** (blank)
**Confidence:** high
**Legibility-target:** for-author

Evidence:
- `test/scripts/git-exec-state.bats:132`: `[[ "$output" == "declined: Q-001's answer at docs/working/questions.md:8, a line added after filing that is not seen, [1] or keep"* ]]` — line 8 of the `entry()` template.
- `test/scripts/git-exec-state.bats:151`: `[[ "$output" == "declined: "*"questions.md:3, "* ]] || { echo "$output"; return 1; }  # the heading too` — b1ac2e78's A10 test, a new line-number pin.
- `test/scripts/git-exec-state.bats:272`: `printf '#!/bin/sh\ncase "$*" in *"FILENAME == ARGV"*) exit 2 ;; esac\nexec %s "$@"\n' "$real" > "$BATS_TEST_TMPDIR/bin/awk"`

### Carrying Cost: Low
Every pin fails loudly, never vacuously. The R1 test (`:189-191`) covers only the `entry()` template's shape, which is why TD5's fenced case passed; that case belongs with TD5's fix.

### Fix Cost
- **Scope:** localized (one suite)
- **Effort:** under an hour
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next change to `entry()`'s template.

### Recommendation

**Recommendation:** Carry intentionally

As the previous pass.

---

## Tech Debt Triage: TD6 — the filing commit is found from a history walk; merge-only filings are not found

**Location:** `scripts/lib/git-exec-state.sh:172-185`
**Nature:** algorithmic (heuristic over history)
**Cost of Deferral:** `+~0.8 ms per commit to the questions files` (`-G` walk: 0.51 s at 656 commits, previous pass's measure)
**Failure Cost:** (blank: a miss refuses, or counts from an older filing of the same ID)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:174-175`: "Merges are not listed: an entry that only a merge's own conflict resolution added is not found, / # so this refuses, or counts from an older filing of the ID."

### Carrying Cost: Low
The comment now states the merge behaviour (A14); the code is unchanged and fails closed or close to it.

### Fix Cost
- **Scope:** localized
- **Effort:** hours (merge handling and a test); no observed failure
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The first refusal from an entry filed through a merge resolution.
- The questions history growing past ~5,000 commits.

### Recommendation

**Recommendation:** Carry intentionally

As the previous pass, now documented.

---

## Tech Debt Triage: TD7 — GES_PERL keeps its own worktree-layout test beside the scan's

**Location:** `scripts/lib/git-exec-state.sh:24-57`; `devcontainer-config/cc-exit-scan.sh` (`scan_std_worktrees`)
**Nature:** structural, carried from c0072034; untouched by b1ac2e78
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** (blank)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:27`: "# The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared."

### Carrying Cost: Medium
Unchanged.

### Fix Cost
- **Scope:** cross-cutting (an enforcement file; `Live-verified:` and a pre-mortem)
- **Effort:** days
- **Risk:** medium
- **Incremental?** no

### Urgency Triggers
- A git release adding a file to linked worktrees' private dirs.

### Recommendation

**Recommendation:** Carry intentionally

As the previous pass.

---

## Tech Debt Triage: TD8 — tag mode is threaded through cc-exit-scan.sh's globals

**Location:** `devcontainer-config/cc-exit-scan.sh` (`git_exec_snapshot` and its `_snap_*` helpers); untouched by b1ac2e78
**Nature:** structural, carried from c0072034
**Cost of Deferral:** `+1 parallel tag array per new record source the scan learns`
**Failure Cost:** (blank)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `test/scripts/git-exec-state.bats` test 8: "tag mode only adds fields: untagged, its records are the launcher's" — passes at 35f2a398 (1.4 s).

### Carrying Cost: Low
Guarded by a test comparing the two modes.

### Fix Cost
- **Scope:** localized to an enforcement file
- **Effort:** days
- **Risk:** medium
- **Incremental?** yes

### Urgency Triggers
- A third caller or mode of `git_exec_snapshot`.

### Recommendation

**Recommendation:** Defer and monitor

As the previous pass.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| TD5 | R1's Status grep reads fenced Needs lines; row 17 + a fenced ANSWERED copy writes the baseline for an OPEN header (lib:225, :144) | Medium | +0 (inert) | Low × Low — Status close skipped, no objection passes; caller gates on ANSWERED | Minutes | Another caller | Fix opportunistically |
| TD3 | Rule in four places; "narrower" comment false one way; research :215 points at a placeholder | Low | +1 stale statement per rule change |  | Minutes | Next rule change | Fix opportunistically |
| TD4 | Dense one-line awk; heading predicate in three forms, Status regex in two (lib:115-159, :225) | Medium | +0 if settled | Low × Med — misread edit reopens default-allow; report-only | Hours | Next rule change | Fix opportunistically |
| TD2 | "Copies" of ANSWER_AWK are adaptations (read.sh:1163-1166) | Low | +1 unmirrored edit per grammar change |  | Minutes | Grammar change | Carry intentionally |
| TD1 | Suite pins line numbers, awk text, row-17 wording (bats:132, :151, :187) | Low | +0 (inert) |  | Under an hour | Template change | Carry intentionally |
| TD6 | Filing commit via `git log -G`; merge-only filings not found (lib:172-185) | Low | +~0.8 ms per questions commit |  | Hours | Merge-filed entry | Carry intentionally |
| TD7 | GES_PERL's own worktree-layout test (lib:24-57) | Medium | +0 (inert) |  | Days | Git layout change | Carry intentionally |
| TD8 | Tag mode threaded through cc-exit-scan.sh | Low | +1 tag array per record source |  | Days | Third mode | Defer and monitor |

### Recommended Order
1. If a fix round runs: TD5 with TD4's `S` record (one Status reader, the first unfenced Needs line, used by `:225` and `:144`), plus a fenced-Needs row-17 test beside `bats:189`. Minutes, one file plus one test; it makes TD3's ANSWERED statements and the "narrower" comment true with no edit. Fill or repoint research-2026-12-09's review section in the dispositions commit.
2. TD4's reflow and `heading()`, and TD2's wording, at the next change to the accept rule or the entry grammar.
3. TD1, TD6, TD7 carried; TD8 re-evaluated at the scan's next mode.

## Goal-Alignment Note
- Success criterion (restated verbatim): "report saved at docs/reviews/tech-debt-triage-review-2026-12-10-git-exec-state-accept-rule-final2.md in that worktree (first line \"Commit: 35f2a398\"), structured per the skill with Location, verbatim Evidence, Confidence and Legibility-target per item, ending with the Goal-Alignment Note; nothing committed."
- Answered: the previous pass's eight items updated against b1ac2e78, each in the skill's single-item structure with Location, verbatim Evidence, Confidence and Legibility-target, plus the summary table and order. Confirmed fixed or improved: TD5's unfenced case (probe refuses), TD3's merge clause, TD2's quoted rule and pointer, TD6's documentation. Still open: TD5's fenced case (the fact-check's Incorrect finding, reproduced here) and two new TD3 drifts.
- The unit's goal (an allowlist in place of a non-converging denylist) is served: no path found where an objecting line passes. The remaining gap skips the Status close, not the reading of any line.
- Out of scope: docs/reviews/* records; the override-log rows; A3, A4 and A11 (acknowledged residuals); commit messages; whether TD5's contradiction of the documented rule blocks the merge (the code-review rubric's call).
- Escalate: none.
