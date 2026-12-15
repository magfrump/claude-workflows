# Tech-debt triage: `feat/git-exec-state-answer-filter`, final confirming pass

**Scope:** the whole branch against the default branch at HEAD `dffa3867` (`git diff refs/heads/main...HEAD -- . ':!docs/reviews'`, 14 files, 1,144 added and 65 removed lines). It covers only debt this branch adds or carries, not the repo's older debt. Each item says whether the branch already records it. The places checked were the unit doc's sections 8 and 9 (`docs/working/research-2026-12-07-git-exec-state-c2.md`), the "For the dev cycle" section of `docs/working/research-2026-12-15-git-exec-state-answer-filter.md`, and the branch's eight 2026-12-15 rows in `docs/reviews/override-log.md`.

**What I executed** (all in the foreground under `timeout`, nothing left running):
- `bats --timing test/scripts/git-exec-state.bats` at HEAD: 12/12 ok, 53 s for the file. The differential test took 29.4 s for 116 cases, about 0.25 s a case.
- `bash scripts/dev-cycle.sh` on the worktree: 8 s in all, of which "Section 7c took 7 s."
- I copied `scripts/`, `devcontainer-config/` and `test/` into my scratch dir (`/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p3/debt/mut`) and ran two mutants of `check_answer`'s option rule against the differential test. Each mutant stands in for half of the roadmap candidate "report an option followed by other text" (unit doc section 9, candidate f). (M1) `[1]`, `1` or `keep` followed by any text on the same line reads `unrecognized`. (M2) any non-blank entry line after the first answer line turns `keep` into `unrecognized`. Both pass the test. Writes fell from 64 to 62 (M1) and to 42 (M2), still above the test's floor of 30.
- I ran the tie test (test 9) against the same scratch copy with a new `source` line added to the scan. A helper named `cc_extra2.sh` passes the test silently. A control named `cc-extra.sh` fails it, as it should (item D4).
- `shellcheck -x` on the lib and the test: the lib is clean. The test has two SC2016 notes (info level) at `:262` and `:266`, both intended.
- I also checked for dead code from the removed added-lines rule. `rg` for `GES_ENTRY_AWK|GES_ADDED_AWK|GES_FILE_AWK|ges_filed|GES_SEEN_AWK|LABEL_AWK|label_text` outside `docs/reviews` and the research docs finds only a closed brief. Every `ges_*` function in the lib has a caller. So the removal the brief asked for is complete, and there is no dead code to triage.

## Triage summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation | Recorded by the branch? |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|---|
| D1 | The lib comment says the messages never state "what the cycle does next", but the `changed again:` message does | Low | +1 misleading reference per edit that trusts the contract comment | | Minutes | Before merge (it is the lib's own contract text) | Fix now | No (the fact-check found it; nothing records it) |
| D2 | `GES_PERL`: 27 dense lines of perl in a bash string, with its own standard-worktree layout rule beside `scan_std_worktrees` | Medium | +0, inert until the scan's record format or layout rule changes | Low × Med: a wrong drop hides a planted record | Days (host-tool change plus a security read) | The next edit to `scan_std_worktrees` or the tag-mode records | Defer and monitor | Yes: override-log row (rubric A7) and unit doc Residuals |
| D3 | Lib density: 16 of 161 lines over 150 chars, several statements per line, a file-wide SC2015 disable | Low | +0, inert | | Hours | A second author editing the lib (expected 2027Q1) | Carry intentionally | Partly: only in the p1 tech-debt report (D5), not in the branch's own records |
| D4 | The tie test finds sourced files only by the name pattern `[a-z-]*\.sh` in a literal `source` line. A helper named with a digit, underscore or capital, or sourced through a variable, is not tied, and the test still passes | Low | +0 until the scan sources a new file | Low × Med: a new scan helper outside GATE_CODE lands by self-merge and is not checked by `ges_load` | Minutes | The next file the scan sources | Fix opportunistically | No (rubric A18 fixed the line shape, not the name pattern) |
| D5 | The gate-code path list is kept by hand in about nine places. This branch adds two paths, and "PATHS' eight" in the skill is a prose count no test checks | Low | +1 coordinated nine-place edit per new gate-code file | | Hours | The next gate-code file | Carry intentionally | Partly: "For the dev cycle" records the gate-code status and its merge cost, not the edit spread |
| D6 | `ges_baseline` is one more caller that cases over `check_answer`'s printed line (approval(), rubric-check, board-answer, ges_baseline) | Low | +1 case table to update per new printed shape | | Hours | The range-line reader item, or roadmap candidate f | Defer and monitor | Yes: contract comment in `dev-cycle-read.sh`, test pin t20, section 9 "range-line reader" |
| D7 | Differential corpus: 66 of its 116 cases come from the shapes loop written for the removed rule. Its run time is 29 s of a file tagged `fast` | Low | +0.25 s per added case, capped at 150 cases by the test | | Hours | The file setting the floor of a `--jobs` run, or 150 cases | Carry intentionally | Yes: override-log row (rubric C9) with the 150-case detector |
| D8 | Section 7c's scan is about 7 of the digest's 8 s, on every digest, with no time limit | Medium | +about 0.1 s per worktree or cloned repo in the checkout | Low × Low: a hung mount stalls the digest, it does not mislead | Days (moves the layout decision into the scan) | The 2026-09-27 trigger (~10 s per snapshot); 7 s measured warm here, 19.75 s cold in the performance review | Defer and monitor | Yes: "For the dev cycle" scan-cost bullet and unit doc Residuals |
| D9 | The design record holds three generations of the rule: unit doc sections 6 and 8 and the whole 2026-12-09 doc are superseded but kept (all marked). Two pointer errors remain | Low | +1 stale pointer per fix pass that cites them | | Minutes for the pointers | None | Carry intentionally (the superseded text); fix the pointers opportunistically | Yes for the superseded markers; no for the two pointers (fact-check only) |
| D10 | The skill's 7c routing is one prose line of 2,330 characters (`SKILL.md:447`), and it carries the only guard on "an answer that says more than its option" | Medium | +0 now; +1 prose clause per new outcome word or answer shape | Low × Med: a cycle that misses the sentence records `[1], but revert it` and the baseline is written | Days (candidate f, in the reader, for every caller) | A 7c baseline written over a qualified answer (the recorded trigger) | Defer and monitor | Yes: section 9 "What still reads as accept", override-log row (rubric A14), roadmap candidate in "For the dev cycle" |

## D1. The "never what the cycle does next" contract comment

**Location:** `scripts/lib/git-exec-state.sh:122`
**Evidence:**
- `:122` `# read, and "seen" or prose is unrecognized, which declines. The messages below state what was read, never what the`
- `:123` `# cycle does next: that is the skill's 7c lines.`
- `:153` `  [[ "${h:0:16}" == "$w" ]] || { echo "changed again: the state now hashes to $h, not the $w in $1's heading; file a new entry"; return; }`

**Nature:** comment or contract drift. **Severity:** Minor. **Confidence:** High. **Verified by:** reading. All three fact-check runs found it too. **Legibility-target:** for-author.
**Cost of deferral:** `+1 misleading reference per edit that trusts the contract comment`

### Carrying cost: Low
The comment states a rule that the next message breaks. A later editor who trusts it may "fix" the message, or may add more next-step text believing the rule still holds. The skill and the message agree, so behaviour is not affected. The same sentence appears at `docs/working/research-2026-12-07-git-exec-state-c2.md:288` and in commit 84d52584's subject. The commit subject cannot be changed. The doc line can.

### Fix Cost
- **Scope:** localized: one comment line, one doc line
- **Effort:** minutes
- **Risk:** low. Nothing routes on the comment.
- **Incremental?** yes

### Urgency Triggers
- This is the final pass, so after merge the comment becomes the default branch's contract text.

### Recommendation
**Recommendation:** Fix now

Either change the comment to "the messages state what was read; only `changed again:` names the next step, as the skill does", or drop "; file a new entry" from the message. The first is cheaper, because the skill already gives that step.

## D2. `GES_PERL`: dense embedded perl with its own standard-worktree rule

**Location:** `scripts/lib/git-exec-state.sh:28`
**Evidence:**
- `:28` `# The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared.`
- `:44` `  next if $odd || !$c || !$h || @d > 1; my $w = "";`

**Nature:** structural. A second statement of a rule that lives in the scan, written in a perl program inside a bash single-quoted string. **Severity:** Minor. **Confidence:** High. **Verified by:** reading. Test 3 (loop worktrees dropped) and test 1 (the link-target format) passed in my run. **Legibility-target:** for-orchestrator-synthesis, since this is already recorded.
**Cost of deferral:** `+0 — inert` until the scan's record format or its layout rule changes. Then it costs a paired edit in two languages.
**Failure Cost:** `Low × Med`. If the two layout tests drift so that GES_PERL drops a context the scan would not, a planted record in that context is hidden from 7c. The `die "an unknown record"` at `:37` covers format drift. It does not cover drift in the layout rule.

### Carrying cost: Medium
Reading it safely means knowing the scan's tag-mode record format (F, C and W records, the context field, the entry position) and the layout rule. Nothing points from `scan_std_worktrees` back to this copy except the scan's header.

### Fix Cost
- **Scope:** cross-cutting: the scan's tag mode (a host tool and gate code), the lib, tests
- **Effort:** days, including the security read the override-log row asks for
- **Risk:** medium. The scan is a host tool, and changing it needs a `Host-tool-tested:` run.
- **Incremental?** partly. Moving perl into a file of its own (for example `scripts/lib/git-exec-state.pl`) is hours and changes nothing about behaviour. Sharing the layout rule is the hard part.

### Urgency Triggers
- The next edit to `scan_std_worktrees` or to the tag-mode record shape. This is the override-log row's trigger.

### Recommendation
**Recommendation:** Defer and monitor

The row is recorded with a working trigger. Tests hold the format, and the `die` refuses unknown records. Nothing makes it urgent before merge.

## D3. Lib line density

**Location:** `scripts/lib/git-exec-state.sh:2`
**Evidence:**
- `:2` `# shellcheck disable=SC2015  # A && B || C reports either failure`
- `:70` `ges_hash() { awk -v re="$GES_ALLOW" '$0 !~ re' "$1" | sha256sum | cut -c1-64; }; ges_base() { local c; c="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" && printf '%s/cw-git-exec-state' "$c"; }`

**Nature:** readability. **Severity:** Informational. **Confidence:** High. **Verified by:** execution (`awk` count: 16 lines over 150 chars, longest 216, 84 lines holding a `;`) and `shellcheck -x` (clean). **Legibility-target:** for-orchestrator-synthesis.
**Cost of deferral:** `+0 — inert`

### Carrying cost: Low
Two functions on one line (`:70`) make the function hard to find by grep, and the lib's tie test reads `ges_load` by its line shape (`sed -n '/^ges_load()/,/^}/...'`). The file-wide SC2015 disable means a new `A && B || C` that does not intend "either failure" gets no warning. The lib is short, and only this unit edits it.

### Fix Cost
- **Scope:** localized
- **Effort:** hours. The fix would be mechanical reflowing, plus a check that the tie test's `sed` still finds the loop line.
- **Risk:** low. The 12 tests cover the paths.
- **Incremental?** yes

### Urgency Triggers
- A second author editing the lib. Multi-author repos are expected in 2027Q1.

### Recommendation
**Recommendation:** Carry intentionally

It is consistent with the repo's other libs and has no growth. Revisit when the lib gets a second editor, or before D2's perl split, which would reflow it anyway.

## D4. The tie test misses sourced files outside one name pattern

**Location:** `test/scripts/git-exec-state.bats:264`
**Evidence:**
- `:264` `    for f in cc-exit-scan.sh $(sed -n 's/^[[:space:]]*\(source\|\.\) .*\/\([a-z-]*\.sh\)".*$/\2/p' "$top/devcontainer-config/cc-exit-scan.sh"); do`
- `:271` `    [ "$n" -ge 2 ]`

**Nature:** testing. A guard of a cross-tree invariant that can pass without checking. **Severity:** Minor. **Confidence:** High. **Verified by:** execution. In a scratch copy I added `source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc_extra2.sh"` after the scan's line 12 and made the file. `bats -f 'each file it sources'` printed `ok 1`, although neither `ges_load`, `install.sh` nor GATE_CODE names `cc_extra2.sh`. The control, the same line naming `cc-extra.sh`, failed with `ges_load does not check cc-extra.sh`. Lines sourced through a variable (`source "$H"`) or with an unquoted path are also not matched. I found this by reading the `sed` and did not run it. **Legibility-target:** for-author.
**Cost of deferral:** `+0 — inert` until the scan sources a new file. Every current file in `devcontainer-config/` is kebab-case.
**Failure Cost:** `Low × Med`. A new scan helper missed by the test would be outside GATE_CODE, so a change to it lands by self-merge without a `merge-gate-` entry. It would also be outside `ges_load`'s type and syntax check. A missing staged copy still fails closed (the scan's own `source` fails, so `ges_load` prints NOT checked).

### Carrying cost: Low
The test reports "three lists that move together" as held. For any helper named outside `[a-z-]` they are not. Rubric row A18 widened the line shape (`source` or `.`, indentation, trailing text) and records the fix as complete. The name pattern was left as it was and is not recorded anywhere.

### Fix Cost
- **Scope:** localized: one `sed` pattern in one test
- **Effort:** minutes. Widen `[a-z-]*` to `[^/"]*` and add a refusal for any `source`/`.` line in the scan that the pattern did not name (for example, count `^[[:space:]]*(source|\.) ` lines and require that count to equal `n - 1`).
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next file the scan sources.

### Recommendation
**Recommendation:** Fix opportunistically

This is a one-line fix under ~50 LOC, so it can be fixed in place. If not fixed now, add one Residuals line to section 9 so the gap is recorded and not only fixed in part.

## D5. The gate-code path list, kept by hand in about nine places

**Location:** `skills/dev-cycle/SKILL.md:327`
**Evidence:**
- `:327` `   counted (the `cd`, the tip, PATHS' eight and the installer); each count and the installer`

**Nature:** duplication. **Severity:** Informational. **Confidence:** Medium. I made the count from the diff, and the places may include older repo debt this branch only extends. **Verified by:** reading the diff. To add two paths, the branch edited GATE_CODE (`dev-cycle-read.sh`), its comment, the `build-loop.sh` header, SKILL.md step 0.1's PATHS line, SKILL.md's GATE_CODE copy (`:918`), the paste's count (`9`/`11`), the prose "eleven checks" and "PATHS' eight", and two literals in `build-loop-orchestrator.bats`. I ran `rg` for "PATHS' eight" over `skills test scripts`: the phrase occurs only at `SKILL.md:327`, and no test pins it. The test derives the paste's own count. **Legibility-target:** for-orchestrator-synthesis.
**Cost of deferral:** `+1 coordinated ~9-place edit per new gate-code file`

### Carrying cost: Low
Gate-code files are added rarely. The orchestrator tests pin most copies to GATE_CODE, so a miss fails a test. The one exception is the "PATHS' eight" count.

### Fix Cost
- **Scope:** cross-cutting: the skill, two scripts, a test. Mostly repo-wide debt.
- **Effort:** hours, to derive the prose counts or remove them
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- None identified.

### Recommendation
**Recommendation:** Carry intentionally

The pattern predates this branch, and the tests hold it. The branch only extends it. The unpinned "PATHS' eight" is the only copy that can drift silently. If the skill is edited for D1, it could become "each PATHS entry" at no cost.

## D6. One more caller casing over `check_answer`'s printed line

**Location:** `scripts/lib/git-exec-state.sh:134`
**Evidence:**
- `:134` `  case "$out" in`
- `:140` `    *)  # answer_word (the reader lib) is the one classifier of an answers file's " from PATH:LINE" suffix`

**Nature:** structural. The same shape as `approval()` (`scripts/build-loop.sh:1990`). Callers of `answer_word` are now `build-loop.sh` (twice), `rubric-check.sh`, `board-answer.sh` and this lib. **Severity:** Informational. **Confidence:** High. **Verified by:** reading. My M1 and M2 mutants show the lib's case table did not need editing for option-rule changes that keep the printed words. **Legibility-target:** for-orchestrator-synthesis.
**Cost of deferral:** `+1 case table to update per new printed shape of check_answer`

### Carrying cost: Low
A new printed shape refuses here as "a line in no known shape", so it fails closed. The coupling is recorded in `dev-cycle-read.sh`'s contract comment ("change them together"), pinned by t20, and traced in section 9's range-line paragraph.

### Fix Cost
- **Scope:** cross-cutting (five callers)
- **Effort:** hours. One `answer_class` helper returning a fixed word set.
- **Risk:** low to medium. Each caller words its refusals differently.
- **Incremental?** yes

### Urgency Triggers
- The range-line reader item, or roadmap candidate f, whichever adds a printed shape first.

### Recommendation
**Recommendation:** Defer and monitor

It is recorded and fails closed. Batch it with whichever reader change comes first.

## D7. The differential corpus: run time and inherited cases

**Location:** `test/scripts/git-exec-state.bats:217`
**Evidence:**
- `:215` `    [ "$NW" -ge 30 ] || { echo "only $NW cases wrote a baseline: the corpus no longer tests the accept side"; return 1; }`
- `:217` `    [ "$NT" -le 150 ] || { echo "the corpus has $NT cases: move this test to its own file"; return 1; }`

**Nature:** testing. **Severity:** Informational. **Confidence:** High. **Verified by:** execution. With `--timing`, the test took 29.4 s for 116 cases, 55% of the file's 53 s. Adding a case is one line in a loop or one `entry …; both LABEL WANT` line, at about 0.25 s. The two mutants M1 and M2 of the option rule (above) pass the test unchanged, with 62 and 42 writes. So a change to `check_answer`'s option rule, including the roadmap's candidate f, needs no edit here. The `-` label takes whatever `--check-answer` reads, and the `w` cases are bare accept lines that no such change touches. **Legibility-target:** for-orchestrator-synthesis.
**Cost of deferral:** `+0.25 s per added case`, bounded by the test's own 150-case refusal (about 38 s)

### Carrying cost: Low
Of the 116 cases, 66 come from the shapes loop: 22 shapes × 3 placements. Those shapes were the objection list for the removed added-lines rule. Under the filter they are still useful, because they exercise text beside an accept word. They are redundant for the rule itself, since any case labelled `-` checks only that the two readers agree. The override-log row records the run time. The 2026-12-15 measurement found 30 s, not the 47 to 52 s the row states (the fact-check marked that figure unverifiable; r2 and r3 also measured about 30 s).

### Fix Cost
- **Scope:** localized
- **Effort:** hours, to trim the shapes loop to the shapes that differ in `check_answer`'s reading
- **Risk:** low. The `NW ≥ 30` floor still holds.
- **Incremental?** yes

### Urgency Triggers
- This file setting the floor of a `--jobs` run, or the corpus reaching 150 cases (detected by the test).

### Recommendation
**Recommendation:** Carry intentionally

Adding a case is cheap, the test adapts to reader changes, and growth has a detector. The row's "47 to 52 s" is a record-only error (Informational). Re-measured: 29.4 s.

## D8. Section 7c's scan cost on every digest

**Location:** `scripts/dev-cycle.sh:813`
**Evidence:**
- `:813` `  # Shown because the scan's walk of the checkout is most of a digest's time.`

**Nature:** performance. **Severity:** Informational (recorded). **Confidence:** High. **Verified by:** execution. `bash scripts/dev-cycle.sh` took 8 s in all on the worktree, and the digest printed "Section 7c took 7 s." **Legibility-target:** for-orchestrator-synthesis.
**Cost of deferral:** `+~0.1 s per worktree or cloned repo in the checkout` (the performance review's figure; I did not re-measure it)
**Failure Cost:** `Low × Low`. The scan has no time limit, so a hung mount stalls the digest rather than printing NOT checked. The unit doc's Residuals record this. A stall is visible, not silent.

### Carrying cost: Medium
About 88% of every digest's time, paid once per iteration, all day. The 2026-09-27 override-log trigger (~10 s per snapshot) is close: 7 s warm here, 19.75 s cold per the performance review.

### Fix Cost
- **Scope:** cross-cutting. Not walking standard loop worktrees in tag mode moves D2's layout decision into the scan.
- **Effort:** days, plus a security read
- **Risk:** medium (host tool)
- **Incremental?** yes, by sharing the fix with D2

### Urgency Triggers
- A cold-cache digest over ~10 s on the real checkout. The section now prints its seconds, so a cycle record shows this.

### Recommendation
**Recommendation:** Defer and monitor

The branch hands this to the roadmap with a trigger that can be read off every digest. Fix D2 and D8 together.

## D9. Three generations of the design record, and two pointer errors

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:322`
**Evidence:**
- `:322` `Measured in the review section of `docs/working/research-2026-12-15-git-exec-state-answer-filter.md` (`git diff --numstat refs/heads/main -- . ':!docs'`); 752 code lines at the carry-over commit a51fee8b, limit ~800.`
- `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:121` `(filled in by the review-fix loop)`

**Nature:** documentation. **Severity:** Informational (records only). **Confidence:** High. **Verified by:** reading. Sections 6 and 8 open with "Superseded by section 8 …" and "Replaced by section 9 …". The 2026-12-09 doc opens with "Superseded (2026-12-15) …", which closes the p1 triage's D6 marker item. **Legibility-target:** for-orchestrator-synthesis.
**Cost of deferral:** `+1 stale pointer per fix pass that cites a line number or an unfilled section`

### Carrying cost: Low
The unit doc is 322 lines, and about half describes rules no longer in the code. Every superseded part is marked and points forward, so a reader is not misled, only slowed. Two pointers are wrong now: the size points at an empty Review section, and `research-2026-12-15…:24` cites `dev-cycle.sh:91-92` for lines at `:93-94` (fact-check, Stale).

### Fix Cost
- **Scope:** localized
- **Effort:** minutes for the pointers. Hours to move sections 6 and 8 into an archive doc.
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- None. When the loop closes, it fills in the Review section, which repairs the size pointer.

### Recommendation
**Recommendation:** Carry intentionally

The superseded text is kept as the record of the owner's decisions (Q-434, Q-451, Q-459) and is marked as such. Fill the Review section's size line when the loop closes.

## D10. The prose guard in the skill's 7c line

**Location:** `skills/dev-cycle/SKILL.md:447`
**Evidence:**
- `:447`, excerpt; the line is 2,330 characters and continues: `The baseline mode is a filter on the answer reader: it writes only when `--check-answer` prints `keep Q-NNN` for the entry`

**Nature:** structural. The detector is in prose, and the reader holds no matching rule. **Severity:** Informational (recorded as a residual, rubric A13/A14). **Confidence:** High. **Verified by:** reading. My M1 and M2 mutants are a partial model of the recorded fix (candidate f), and the differential test passes under both. The fix's cost on the test side is therefore zero, but its full cost (the skill, the other callers) is a claim I did not run: `[unverified — submitted as claim]` `skills/dev-cycle/SKILL.md:447`. **Legibility-target:** for-orchestrator-synthesis.
**Cost of deferral:** `+0 — inert` now. Each new outcome word or answer shape adds one clause to the same line.
**Failure Cost:** `Low × Med`. A cycle that misses the sentence, or an owner who writes `[1], but …` into the questions file, gets a written baseline over a qualified answer. A later prose retraction in an answers file (A14) has no guard at all. The baseline only stops future flags, and a later change to the state still shows.

### Carrying cost: Medium
The 7c routing (four outcome words, file-answer close rules, re-ask and revert arms) is a single 2,330-character line that every cycle reads. Editing one arm means re-reading the whole line, and A15 records that the skill routes on words inside messages.

### Fix Cost
- **Scope:** cross-cutting: `check_answer` (every caller), the skill
- **Effort:** days
- **Risk:** medium. It changes the reading of answers for merge entries too.
- **Incremental?** yes

### Urgency Triggers
- A 7c baseline written while the owner's line held words beyond the option, or after a later line that picked no option. This is the recorded trigger.

### Recommendation
**Recommendation:** Defer and monitor

It is recorded with a trigger and a named fix (candidate f, handed to the roadmap). The new input for that roadmap item: the corpus needs no change for it (executed, M1 and M2). Splitting `SKILL.md:447` into one line per outcome word costs minutes and would cut the carrying cost now. That is optional.

## Not debt (checked)

- **Dead code from the added-lines rule:** none. The brief's removal is complete (`rg`, above).
- **The differential test's coupling to the option rule:** none that costs an edit. Executed (D7).
- **The paste's check count:** the orchestrator test derives `n` from PATHS (`build-loop-orchestrator.bats:668`), so the `11` in the paste is pinned. Only the prose "PATHS' eight" is not (D5).
- **`ges_recorded` reading every cycle record, and the temp dir left on interrupt:** recorded (override-log rows C10, C11). 0.13 s, inert.

## Recommended order

1. D1 now: one comment line, before the text becomes the default branch's contract.
2. D4 in the same small commit if a commit is made anyway: one `sed` pattern. Otherwise add one Residuals line to section 9.
3. When the loop closes: fill the Review section's size line (D9). Optionally correct the override-log row's run time (D7), which is records only.
4. After merge, batched: D2 with D8 (one host-tool change with one security read); D6 with D10 (one reader change, candidate f, for every caller).
5. Carry: D3, D5, D7.

## Escalation and fact-check caveats in my domain

- The "never what the cycle does next" statement (r1, r2, r3) is D1. I agree with the fact-check, and it is the one item I would fix before merge.
- The fact-check marked the differential test's "47 to 52 s of about 90 s" Unverifiable. I measured 29.4 s of 53 s (D7). This is records only.
- The `nm` caveat (an unhashed subsection of `[A-Za-z0-9._/-]`) and the unsalted hashes are security residuals. They are recorded (override-log rows C5 and C8). They are not tech debt here.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/tech-debt-triage-review-2026-12-15-git-exec-state-answer-filter-final.md, structured per the tech-debt-triage skill.
- Answered: yes
- Out of scope: the repo's older debt (D5's list pattern is noted only for the part this branch extends); security residuals already recorded (C5, C8); behavioural verdicts, which are the fact-check's.
- Escalate: D1, the comment, before merge. D4, the unrecorded gap in the tie test, as a fix or a Residuals line.
- Questions I would have asked: none
- Decisions I made: I modelled roadmap candidate f with two option-rule mutants in a scratch copy, to measure the test-side cost of changing `check_answer`'s option rule, rather than estimate it.
