Commit: c74f03ff

# Tech debt triage: feat/git-exec-state-answer-filter, review pass 1

Scope: `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (14 files, +1077 / -63), six commits a51fee8b..c74f03ff. Read in full: `scripts/lib/git-exec-state.sh`, `test/scripts/git-exec-state.bats`, `scripts/build-loop.sh` `approval()` (:1990-2009), every non-research hunk, research-2026-12-15 (header, What exists, plan, pre-mortem table), research-2026-12-09 (head), research-2026-12-07 sections 6, 8, 9 and "For the dev cycle". The suite was run with `bats --timing` (timings below).

**Dead-code sweep (the brief's step 4 asks for it): clean in code.** `git grep -nE 'GES_OK_AWK|GES_ENTRY_AWK|GES_ADDED_AWK|GES_FILE_AWK|ges_entry|ges_at\b|ges_filed|ges_files|ges_names|as filed|added lines' -- scripts skills test devcontainer-config` returns nothing. The lib's header (`git-exec-state.sh:8-9`) names only helpers it still uses (`check_answer`, `ANSWER_HEADING`, `answer_word`, `rawfile`); `dev-cycle-read.sh`'s two comment hunks describe the new caller only; the skill's 7c paragraph describes the filter rule. The removed rule survives only in the research docs (D6) and in the test corpus's case selection (D3).

## Triage summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| D1 | Comment and skill text call the 7c rule "approval()" / "`--approved`'s check" though it is narrower | Medium | +1 misleading reference per doc that copies it | Low × Med — a "make it match approval()" edit would widen the rule to open entries | Minutes | Before merge (the next pass reads it) | Fix now |
| D2 | `ges_baseline` and `approval()` restate one skeleton (check_answer to a file, case over its printed line, heading compare) | Low | +1 case table to update per new check_answer output shape | | Hours | Range-line reader item on the roadmap | Defer and monitor |
| D3 | Differential corpus keeps ~80 cases chosen for the removed added-lines rule; 114 cases × 2 dev-cycle runs | Medium | +1 suite minute per ~50 cases added | | Hours | Suite-time budget, or a `--fast` run | Fix opportunistically |
| D4 | `GES_PERL`: 27 dense lines of perl in a bash string, with a second standard-worktree layout test beside `scan_std_worktrees` | Medium | +0 — inert until the scan's record format or layout rule changes | Low × Med — a wrong drop hides a planted record | Days | Next change to `scan_std_worktrees` or the tag-mode record shape | Defer and monitor |
| D5 | Long lines and `A && B \|\| C` chains under a file-wide SC2015 disable | Low | +0 — inert | | Hours | A second author editing the lib | Carry intentionally |
| D6 | Three research docs (488 lines) for one unit; research-2026-12-09 is wholly about the removed rule with no superseded marker; five stale/incorrect lines in research-2026-12-15 | Medium | +1 stale line per future fix pass that cites "test N" or a line number | | Minutes (marker + 5 lines); hours (consolidation) | Merge (docs/working becomes main's record) | Fix opportunistically (the five lines and the marker: fix now) |
| D7 | `@category fast` on a ~2-minute integration file | Low | +0 — inert (a repo-wide pattern) | | Minutes | Someone running `run-tests.sh --fast` as a quick gate | Carry intentionally |

## D1. The "it is approval()" description of the 7c accept rule

**Location:** `scripts/lib/git-exec-state.sh:115-117`; also `skills/dev-cycle/SKILL.md:447`, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:31`
**Nature:** documentation (a comment that names a sibling as identical when it is a narrowing)
**Evidence:**
```
# check_answer on the same commit printed "keep ID" for that entry (git-exec-state.bats runs both over one corpus). It is
# build-loop.sh's approval(): check_answer's printed line compared whole, and the entry's heading (ANSWER_HEADING) pinning
```
(excerpt ends :116; enclosing comment block continues to :118, and `ges_baseline` is :124-148 — read.) Against `scripts/build-loop.sh:1996-2000`:
```
  r="$(answer_word "$raw" "$1")"  # an answers file's answer names it after " from ": the same answer
  ...
  case "$r" in
    "keep $1") ;;
```
`approval()` accepts `keep ID from PATH:LINE` (an open entry answered in a file); `ges_baseline` refuses it (`git-exec-state.sh:134-137`, deliberately: research-2026-12-07 section 9, candidate 11 pruned).
**Cost of Deferral:** `+1 misleading reference per doc that copies the phrase` (it is already in three places).
**Failure Cost:** Low × Med — a maintainer told the two are the same could "align" them by adding `answer_word` before the case, which makes an open entry write the baseline (the exact R1 of the previous brief).
**Confidence:** high (the fact-check's claim 33 shows the same; I re-read both functions whole).
**Legibility-target:** for-author

### Carrying Cost: Medium
Low friction, but it sits on the one write path of a security baseline and invites the widening the brief forbids. The skill sentence is read by every cycle.

### Fix Cost
- **Scope:** localized (three sentences)
- **Effort:** minutes
- **Risk:** low — comment and doc text only; the SKILL.md sentence is not pinned by a test I could find (`rg 'approved.s check' test` returns nothing).
- **Incremental?** yes

### Urgency Triggers
- The pass-2 review reads the comment as the spec.

### Recommendation
**Recommendation:** Fix now

Say "approval()'s pattern without its answers-file acceptance: `keep ID from PATH:LINE` refuses here" in all three places. Trivial fix, in place.

## D2. Duplicated "answer pins an object" skeleton

**Location:** `scripts/lib/git-exec-state.sh:127-140`, `scripts/build-loop.sh:1995-2008`
**Nature:** structural (two callers restate one protocol over `check_answer`)
**Evidence:**
```
  check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"
  case "$out" in
    "keep $1") ;;
```
(excerpt ends :129; enclosing `ges_baseline()` continues to :148 — read.) and `build-loop.sh:1995`: `  check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"`
**Cost of Deferral:** `+1 case table to update per new check_answer printed shape` (both have a closed case; the `*)` arms fail closed, so a missed update refuses, not accepts).
**Confidence:** high
**Legibility-target:** for-author

### Carrying Cost: Low
About 15 lines each, intentionally different in one arm (D1) and in their messages. Both fail closed on an unknown shape, so drift costs a refusal, not a wrong write. A shared helper would have to take the open-entry policy as a parameter, which re-creates the widening risk D1 names.

### Fix Cost
- **Scope:** cross-cutting (gate code in two files, both under GATE_CODE: a `merge-gate-` entry and a release)
- **Effort:** hours, plus a gate-code release
- **Risk:** medium — touches the merge gate
- **Incremental?** no

### Urgency Triggers
- The roadmap's range-line reader (`Q-A..B: [N]`) changes what `check_answer` prints (research-2026-12-07 section 9, "Where a range-line reader would touch this rule").
- A third caller pinning an answer to an object.

### Recommendation
**Recommendation:** Defer and monitor

Revisit when a third caller appears or `check_answer` gains a printed shape; until then two short fail-closed copies are cheaper than a shared helper in gate code.

## D3. The differential corpus: cases chosen for the removed rule, and its run time

**Location:** `test/scripts/git-exec-state.bats:144-207` (test 6), helpers `entry`/`ans`/`afile`/`both`/`r3` at :30-59, :169-175
**Nature:** testing (scope and speed)
**Evidence:**
```
    local shapes=('1. **Answer:** [2]' '#### Answer: [2]' '**Reply:** [2]' 'No, revert this.' $'Q\xe2\x80\x91001: [2]'
```
```
    r3() {  # $1 the objection, $2 the answer line, $3 WANT
```
**Cost of Deferral:** `+1 suite minute per ~50 cases added` (each case is 2-3 commits plus two `dev-cycle.sh` runs, one of them a full snapshot).
**Confidence:** medium (timing measured once; the case-to-rule mapping from the comments at :146, :163, :168)
**Legibility-target:** for-author

### Carrying Cost: Medium
The 22 A19 shapes × 3 placements (66 cases), the R2 and R3 fixtures, "a filed line rewritten" and "text beside the Status field" were each written to break the added-lines rule's own entry reader. With that reader gone, `ges_baseline` reaches only its first `case` on each of them; what they now exercise is `check_answer`'s option rule, which `test/scripts/dev-cycle.bats` already pins (75 check_answer references there). Many run with WANT `-`, which asserts only the differential, so they prove "never widen" by construction (fact-check claims 8, 48). They still have value as a regression net if someone re-adds a reader, which is why this is not "delete". The helpers are dense (one-letter names, multiple commands per line, `r3` defined inside a test) but each has a one-line purpose comment. Measured run time: see the timings appendix.

### Fix Cost
- **Scope:** localized (one test)
- **Effort:** hours
- **Risk:** low — trimming the shapes loop to one placement per shape, or to a representative ~8 shapes, keeps every printed-line class (keep, drop, done, unrecognized, open, skip, from-suffix) covered; keep the `NW -ge 30` floor proportionate.
- **Incremental?** yes

### Urgency Triggers
- The suite's wall time becomes a gate cost (the cycle's final test gate).
- none imminent otherwise.

### Recommendation
**Recommendation:** Fix opportunistically

Next time the test is touched, keep one placement per objection shape and drop cases whose only target was the removed reader (R2's fence, "a filed line rewritten"), or move the check_answer-only cases to `dev-cycle.bats` where they belong. The brief's "keep every test whose case still applies" makes keeping them defensible now.

## D4. `GES_PERL`: dense embedded perl with its own standard-worktree rule

**Location:** `scripts/lib/git-exec-state.sh:25-58`
**Nature:** structural / cognitive load
**Evidence:**
```
# The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared.
```
```
for my $p (grep { $_ ne "-" && m{\A/[A-Za-z0-9._/-]+\z} } keys %by) { my ($c, $h, $odd, @d) = (0, 0, 0);
```
**Cost of Deferral:** `+0 — inert` until the scan's tag-mode record shape or `scan_std_worktrees` changes; then each such change needs a matching edit here, found by reading.
**Failure Cost:** Low × Med — a drop rule that drifts wider than the scan's would hide a plant in a worktree-shaped directory; the record-shape `die` (:37) fails closed, the layout test does not.
**Confidence:** medium (I did not construct an input where the two layout tests disagree; the comment itself records that they differ)
**Legibility-target:** for-author

### Carrying Cost: Medium
27 lines, single-letter variables, several statements per line, inside a single-quoted bash string (no syntax highlighting, no `perl -c` in `ges_load`'s parse check — a perl syntax error shows only as "the records could not be filtered", which is fail-closed). It is the part of the unit a reviewer is least likely to read whole, and it decides which records are dropped.

### Fix Cost
- **Scope:** localized, but the scan side is a host tool (`Host-tool-tested:` trailer, a release)
- **Effort:** days to share the layout rule with `scan_std_worktrees`; hours to expand the perl to one statement per line with named variables
- **Risk:** medium — behaviour must stay byte-identical; test 2 and 3 cover the drop rule
- **Incremental?** yes (reformat first, share later)

### Urgency Triggers
- Next edit to `scan_std_worktrees` or to the tag-mode record fields in `devcontainer-config/cc-exit-scan.sh`.

### Recommendation
**Recommendation:** Defer and monitor

The fail-closed `die` bounds the worst case on format drift; the layout-rule drift is the real carry. Re-evaluate at the next scan change.

## D5. Line length and `A && B || C` under a file-wide SC2015 disable

**Location:** `scripts/lib/git-exec-state.sh:2`, `:13`, `:17`, `:135-136`, `:145`
**Nature:** style / readability
**Evidence:**
```
# shellcheck disable=SC2015  # A && B || C reports either failure
```
```
  b="$(ges_base)" && [[ ! -d "$b" ]] && t="$(mktemp -- "$b.XXXXXX")" || { ges_refuse "the baseline path could not be used"; return; }
```
**Cost of Deferral:** `+0 — inert`
**Confidence:** high (11 of 152 lib lines exceed 160 characters, the longest 216; 15 of 291 test lines)
**Legibility-target:** for-author

### Carrying Cost: Low
Every chain I read has a C arm that is the intended outcome when any of A or B fails, which is what the disable's comment states; I found no chain where C running after B fails is a bug. The file-wide disable does mean a future chain that is wrong would not be flagged. Line length matches the repo's other libs.

### Fix Cost
- **Scope:** localized
- **Effort:** hours
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- none identified (multi-author repos are expected 2027Q1; revisit then).

### Recommendation
**Recommendation:** Carry intentionally

## D6. Three research docs, one of them wholly about the removed rule, with stale lines

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:1-3`; `docs/working/research-2026-12-07-git-exec-state-c2.md:167-217` (section 8) and `:113-116` (section 6); `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:14`, `:15`, `:23`, `:27`, `:88`
**Nature:** documentation
**Evidence:**
```
# Research: the git exec-state section's added-lines accept rule
```
(research-2026-12-09:1; its line 3 says "The design record is the unit's research doc, continued as the brief asks: ... section 8", with no word that section 8 is replaced.)
```
| A `check_answer` output shape the rule does not model | The `*)` arm refuses, naming the line (H2) |
```
(research-2026-12-15:88; `git-exec-state.sh:135` prints only the ID.)
```
- `check_answer` (`scripts/lib/dev-cycle-read.sh:1419`) prints one line per ID
```
(research-2026-12-15:15; `check_answer` is at :1414 per the fact-check.)
**Cost of Deferral:** `+1 stale reference per later fix pass that renumbers tests or moves lines` (research-15 cites "tests 10 to 12", "test 9", which already moved to 9-11 and 8).
**Confidence:** high for the marker and the five lines (fact-check claims 14, 19 and the Stale rows); medium for the consolidation cost
**Legibility-target:** for-author

### Carrying Cost: Medium
All three files are new to main with this merge (the previous two branches never landed), so 488 lines of design record arrive at once, about 90 of them (research-09 whole, research-07 sections 6 and 8) describing rules and code (`GES_ENTRY_AWK`, `ges_filed`, `LABEL_AWK`) that never reach main. research-07 marks its replaced sections well ("Replaced by section 9 ... kept as the record"); research-09 does not, and its title alone reads as live. A grep for any removed name lands only in these docs, which is correct but costs a reader the context to know so. Test-number and line-number citations go stale on every fix pass of the loop.

### Fix Cost
- **Scope:** localized (doc text)
- **Effort:** minutes for a "Superseded by research-2026-12-07 section 9; record only" line in research-09 and the five corrections; hours to fold research-09 into research-07 section 8 and delete it
- **Risk:** low — a fold must update the references to research-09 (the 07 doc's section 8 "Size" line names it); the marker line breaks nothing
- **Incremental?** yes

### Urgency Triggers
- The merge: from then on these are main's record and the next loop's research input.

### Recommendation
**Recommendation:** Fix opportunistically

Do the marker line and the five corrections in this loop's fix round (trivial, in place); prefer test names over test numbers so they stop going stale. Leave the fold of research-09 into research-07 to whoever next works the unit; three docs is the price of three dispatches and each records a different owner decision.

## D7. `@category fast` on an integration file

**Location:** `test/scripts/git-exec-state.bats:2`
**Nature:** testing (metadata)
**Evidence:**
```
# @category fast
```
against `scripts/run-tests.sh:26`: `#   --fast    Run only fast tests (pure function tests, <1s each)`
**Cost of Deferral:** `+0 — inert`
**Confidence:** high (the file runs `dev-cycle.sh` end to end; test 2 alone took 19.6 s, see the appendix)
**Legibility-target:** for-author

### Carrying Cost: Low
`test/scripts/dev-cycle.bats` and `build-loop-orchestrator.bats` carry the same tag, so this follows the directory's practice rather than starting a drift. It costs only someone who reaches for `--fast` as a quick check.

### Fix Cost
- **Scope:** localized (one line, or a repo-wide retag)
- **Effort:** minutes
- **Risk:** low — moves the file out of `--fast` runs; check that no gate runs only `--fast`
- **Incremental?** yes

### Urgency Triggers
- A gate or loop adopting `run-tests.sh --fast` as its pre-commit check.

### Recommendation
**Recommendation:** Carry intentionally

## Not debt (checked)

- `ges_baseline`'s `*)` arm (:134-137) calls `answer_word` only to choose between two refusal messages; both refuse, so it adds no second classification of what writes.
- The data-only key rule appears in `GES_DATA` (perl), `GES_ALLOW` (awk) and `ges_split`'s `$3 ~ /^branch\./` (:77); the third is a deliberate widening for removed branch keys, documented at :71. One source (`GES_DATA`) feeds the first two.
- `skills/dev-cycle/SKILL.md`'s new sentence on cycle file dates (from a51fee8b) is the brief's criterion 11 rider, not stray text.
- The GATE_CODE extension and its three pinned copies (skill PATHS, release-paste count "eleven", build-loop.sh header) moved together and are pinned by `build-loop-orchestrator.bats`.

## Recommended order

1. D1 and D6's short items in this loop's fix round (minutes, text only; D1 guards the write path).
2. D3 when the test is next touched, or if the suite gate time is questioned.
3. D2 and D4 wait on their triggers (range-line reader; next scan change). D5 and D7 carry.

## Appendix: timings

`TMPDIR=<scratch> timeout 600 bats --timing test/scripts/git-exec-state.bats` (one run, this container, 11/11 ok): the per-test times sum to about 87 s (the brief's ~126 s was another run). Test 6, the differential corpus, took 47.0 s (54%); test 2, the 29 write cases with a `cp -a` reset each, 19.6 s (23%); the other nine tests 1.6 to 3.6 s each. Trimming the shapes loop to one placement per shape (D3) would remove 44 of the 114 corpus cases, roughly 18 s at the corpus's ~0.41 s per case.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-15-git-exec-state-answer-filter-p1.md, structured per the tech-debt-triage skill.
- Answered: yes
- Out of scope: the behaviour of the accept rule itself (security and API critics own it); the cc-exit-scan.sh tag-mode hunk was read only where GES_PERL depends on it.
- Escalate: D1 to the api-consistency-reviewer's escalation entry (claim 33): same finding from the debt side; the fix is text only.
- Decisions I made: treated the corpus cases written for the removed rule as debt to trim, not dead tests to delete, because the brief says to keep any case that still applies; did not count the research docs' history sections as dead text where they are marked as replaced.
