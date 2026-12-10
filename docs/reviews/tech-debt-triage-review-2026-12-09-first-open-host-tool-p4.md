Commit: bee9faa8

Line numbers are the files' own at bee9faa8 (not the shared block's diff numbering).

# Tech-debt triage: feat/first-open-host-tool, final confirming pass

Scope: `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at bee9faa8. Files: `devcontainer-config/cc-first-open.sh` (397 lines), `test/cc-first-open.bats` (403), both research docs, and `docs/failure-patterns.md` (+1). Inputs: the shared review block, the Stage 1 fact-check summary, the pass-2 tech-debt report, the rubric and the override log.

Settled, not re-raised: the override-log rows dated 2026-12-07 and 2026-12-09 (`docs/reviews/override-log.md:1108-1123`). Those cover the inert tool, the five `--setting-sources user` literals, line headroom (C10), the test scaffolding (C11), the exact-case instruction names (C13) and A9. The leftmost-match residual is recorded, and the probe below confirms it is unchanged.

Probe: `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/f2debt/probe/probe.sh`. It sources `cc-isolated.sh` and then the tool, and runs `fo_check` on scratch fixtures. It ran under `timeout 60`, under both `LC_ALL=C` and `LC_ALL=C.UTF-8`, with the same output under each. Nothing was left running. Results:

```
[invalid-utf8 segment] state=off nconf=1 bad=1        (.claude/\xffkills/s/SKILL.md refused)
[hooks file alone] state=on nconf=0 bad=0             (.claude/hooks/x.sh alone: settings on)
[leftmost-match residual] state=off nconf=1 bad=0     (.claude/skills/a/.claude/Workflows/w.js acknowledgeable: recorded residual)
[.MCP.json under .claude worktree] bad=1              (".claude/wt/x/.MCP.json (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")
[nested worktree skill] state=off nconf=1 bad=0
[worktree non-ascii file] state=off nconf=1 bad=0     (.claude/worktrees/n/café.md: counted, not refused)
[non-ascii dir right after .claude] bad=1             (.claude/café/x.md refused)
```

The pass-3 narrowing works as described. No regression was found in the arm.

---

## D1. Revisit triggers keyed to "the second unit" live in four places, and §9's to-do list names none of the deferred findings

**Severity:** Medium
**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:165-174` (§9, "What the second unit wires"). Elsewhere: `docs/reviews/override-log.md:1118` (A9, "Revisit trigger: the second unit's wiring"), `:1122` (C15, same trigger) and `:1117` (C11). Also `docs/working/research-2026-12-09-first-open-host-tool.md:53` (the leftmost-match residual, "recorded") and the rubric row A9 (`docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:31`).
**Evidence:** §9 is the list the second unit's brief will be written from. It names the wiring, the test-scaffolding removal (C11) and the A5 caller-comment check. A grep of both research docs finds no mention of A9 (`node_modules` links under a `.claude/` worktree), C15 (advisory names inside a worktree under `.claude/` counted as configuration), or the leftmost-match residual as a unit-2 item. The branch's commit messages do not mention them either (`git log main..HEAD` grep for `A9|C15`: no hits). A9 is a **Must Address** row whose only trigger is "the second unit's wiring, or the first report of such a worktree". If the unit-2 brief is drafted from §9, A9 is dropped. Its failure mode only appears after wiring: an owner checkout whose `.claude/worktrees/<n>/` has installed `node_modules` is slow, permanently off past FO_MAX_FILES, or cannot be acknowledged.
**Confidence:** High for the omission (grep). Medium that the brief writer would read only §9. The override log is the other place to look, but it holds 1100+ rows.
**Nature:** process / documentation debt (deferred work with a scattered trigger).
**Cost of Deferral:** `+1 deferred row to reconcile by hand per review pass that defers to "the second unit"`. This branch has added three (A9, C11, C15) plus the residual.
**Failure Cost:** `Low × Med`. If A9 is lost, the owner's own repositories that use agent worktrees under `.claude/` fail closed (off, or unacknowledgeable) after wiring. That is the attention cost Decision 1 was chosen to avoid. It is not a security breach.

### Carrying Cost: Medium
No cost today, because the tool is inert. The cost lands all at once when the unit-2 brief is written, and that is a near-term, named event.

### Fix Cost
- **Scope:** one bullet in §9: "Deferred to this unit: A9, C15 (override-log 2026-12-09), the leftmost-match residual (12-09 doc §Review-fix loop, pass 2)".
- **Effort:** minutes.
- **Risk:** none.
- **Incremental?** yes.
- **Line cost:** 0 code lines (a doc file, outside the code-line count). The tool stays at 397 and the unit at 800.

### Urgency Triggers
- The dev cycle writes the second unit's brief. That is the next step after this merge.

### Recommendation

**Recommendation:** Fix now

It is one doc bullet with no code-line cost, and it makes §9 the single list the unit-2 brief needs. The alternative is reconstructing it from the override log.

---

## D2. The header's prose copy of the walk's name list has drifted in every review pass

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:14-16` (header). Also `:352` (the launch's "on" line), `test/cc-first-open.bats:63`, the 12-09 research doc's pass-3 paragraph, and rubric A10.
**Evidence:** The Stage 1 fact-check rated `:14-16` Incorrect in all three replicates. "a file under .claude but its rules and CLAUDE.md" is wrong, and the probe shows `.claude/hooks/x.sh` alone leaves settings on (`[hooks file alone] state=on nconf=0`). This is the third pass in a row in which this prose was corrected: pass 1 A4 ("what turns settings off"), pass 2 A10 ("the header's settings-off list") and now pass 3. The `find` expression at `:229-235` is the only authoritative list, and it is tested. The header, the launch line (`:352`), the test's grep (`test/cc-first-open.bats:63`) and the research docs are hand-maintained copies.
**Confidence:** High (fact-check, three replicates; the history is in the rubric).
**Nature:** documentation duplication.
**Cost of Deferral:** `+1 header correction per change to the walk`. Pre-mortem family 4 (12-04 doc §4) names the walk's name list as the place future changes go.
**Failure Cost:** (blank. This is a comment. The launch line at `:352` is true, though incomplete, because it prints only when nothing was counted.)

### Carrying Cost: Low
It does not affect behaviour. It does cost one fact-check finding per pass.

### Fix Cost
- **Scope:** the author already plans to restore the enumerated list (0 lines). A more durable option at the same 0-line cost: replace the enumeration with a pointer, "Settings are on when the walk (fo_scan's find) counts nothing, or when the owner acknowledged …". The enumerations in the research docs can then stay as history.
- **Effort:** minutes.
- **Risk:** none.
- **Incremental?** yes.
- **Line cost:** 0 tool lines, possibly −1.

### Urgency Triggers
- Unit 2 rewrites header lines 3-5. That is the natural time to make the header point at the walk instead of restating it.

### Recommendation

**Recommendation:** Fix opportunistically

Make the planned 0-line correction now. If it is restated as a pointer rather than a list, the fourth round of drift does not happen. Either form fits the line budget.

---

## D3. One refusal message covers three rules, and one reason gives advice that cannot be followed

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:267-268` (the generic arm's refusal) and `:113` (the anchoring reason).
**Evidence:** The probe shows `.claude/wt/x/.MCP.json` refused with "another case or spelling of a configuration name, or a non-ASCII name where one stands". In that case the rule that fired is a case variant of `.mcp.json` below a `.claude/` worktree. It is not a spelling or a non-ASCII issue, and the owner cannot tell which. The condition behind the message is the densest code in the file: an extglob `*([!/])`, a byte range `[!\ -~]`, lowercasing, a regex, and `BASH_REMATCH` reused in a second test, across two lines. One message for three distinct rules adds cognitive load for whoever next edits the arm. A9, C15 and the leftmost-match residual all point back at this arm. Separately, the Stage 1 fact-check rated `:113` Mostly accurate: `node inspect "$CLAUDE_PROJECT_DIR"/x.js` and `bash +x` get "anchor it at $CLAUDE_PROJECT_DIR", which the owner cannot do (it fails closed).
**Confidence:** High (probe; fact-check).
**Nature:** owner-facing message precision; cognitive load in a dense guard.
**Cost of Deferral:** `+0 — inert` until wiring. After that, `+1 owner investigation per foreign checkout that hits the arm`.
**Failure Cost:** (blank. Both shapes fail closed.)

### Carrying Cost: Low
Nobody reads the screen yet.

### Fix Cost
- **Scope:** split the message by branch: `[[ "/$p" == */.claude/*([!/])[!\ -~]* ]]` gives "a non-ASCII name right after .claude/", and the regex branch gives "another case of <BASH_REMATCH[1]>". That costs +1 tool line (398, still under 400) and would push the unit to 801 unless folded. For `:113`, test whether `t` is `out[1]` and `out[1]` starts with `-` or is a known subcommand. Not worth a line now.
- **Effort:** under an hour.
- **Risk:** low. The existing case at `test/cc-first-open.bats:245` greps the shared message text and would need its pattern updated (0 net lines).
- **Incremental?** yes.

### Urgency Triggers
- Unit 2's wiring, which puts the screen in front of the owner, and which frees header lines 3-5.

### Recommendation

**Recommendation:** Defer and monitor

The fix costs a line the unit does not have, and nobody is affected until wiring. Add it to §9's unit-2 list (with D1's bullet, 0 code lines). Do it there, where three header lines come free.

---

## D4. The line caps are being met by widening lines

**Severity:** Low
**Location:** `test/cc-first-open.bats:243` (396 characters: five `mkdir` targets and eight `tee` targets in one line), `:242`, `:244-245`. In the tool, `:32`, `:36`, `:113`, `:134`, `:148`, `:221`, `:267-268`, `:280` are over 160 characters (file line numbers; measured with `awk 'length > 160'`).
**Evidence:** The pass-1 and pass-2 fixes were fitted under the ~400-line tool cap and the ~800-line unit limit by folding statements with `;` (research-2026-12-09 §Size: "new cases folded into existing ones"). The pass-2 tech-debt D5 recommended this, and its trade-off is now visible. The R2/R3 test (`:242-246`) packs eleven fixtures and their assertions into five lines. Nothing in the diff renders line 927 readably, and when an assertion fails the reader has to unpack it. The limits count lines. Their purpose, reviewability, is measured in reading effort, which folding does not reduce.
**Confidence:** High (measured).
**Nature:** readability debt caused by the size metric.
**Cost of Deferral:** `+1 folded line per fix that must fit a full cap`. The tool and the unit are both at their caps, so every further fix folds.
**Failure Cost:** (blank.)

### Carrying Cost: Low
The tests pass and each loop iteration names its failing fixture (`:245`). The cost is reading time for reviewers and for unit 2.

### Fix Cost
- **Scope:** unfold `:242-246` into about 10 lines once unit 2 frees space (its own changes delete the header lines 3-5 and the test-setup `source` lines).
- **Effort:** minutes.
- **Risk:** none.
- **Incremental?** yes.

### Urgency Triggers
- Unit 2, which frees about 5 lines. Or a policy decision that the review limit counts reading effort, not lines.

### Recommendation

**Recommendation:** Carry intentionally

The folding was a deliberate trade to meet criterion 3, and unfolding now would break the 800-line limit. Revisit when unit 2 frees lines. Do not fold further in later fixes without recording it in §Size.

---

## D5. Locale is not pinned for the walk's byte-range patterns

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:229-235` (`find … -ipath '*/.claude/*[! -~]*'`) and `:267` (`[!\ -~]` in `[[ … ]]`).
**Evidence:** R2's fix depends on `[! -~]` meaning "not a printable ASCII byte". The fact-check verified this under `LC_ALL=C` and `C.UTF-8`, and this probe adds an invalid-UTF-8 segment (`\xff`, refused under both). Bash 5's default `globasciiranges` makes the `[[ ]]` side locale-independent. GNU find's `fnmatch` range semantics under other locales (for example `en_US.UTF-8`, a common host default) were not tested, because this container has only C, C.utf8 and POSIX and no locale sources. If a host locale's collation-order range included non-ASCII letters, `.claude/ſkills/` would not be walked, which is R2 again (fail-open). `install.sh` pins `LC_ALL=C` on every `find`/`sort` it relies on (`devcontainer-config/install.sh:158`, `:302`, `:314`, `:691-692`, `:965`, `:984`), and this tool does not.
**Confidence:** Low that any shipped glibc locale breaks the range. High that the behaviour is untested outside C and C.UTF-8.
**Nature:** environment-dependence; consistency with the sibling tool's convention.
**Cost of Deferral:** `+0 — inert` until wired. After that, it depends on the owner's host locale.
**Failure Cost:** (blank. I have no concrete evidence that a locale breaks it.)

### Carrying Cost: Low

### Fix Cost
- **Scope:** prefix the walk's `timeout … find` with `LC_ALL=C` (0 lines; `:229` gets about 9 characters longer). In C, `-ipath` folds ASCII only. That is enough, because every non-ASCII path under `.claude/` is already taken by the range clause and `.mcp.j*on` takes the `ſ` spelling.
- **Effort:** minutes, plus re-running the 25 tests.
- **Risk:** low.
- **Incremental?** yes.

### Urgency Triggers
- The owner's host check (12-04 doc §5, "Live"), which is the first run under the host's own locale.

### Recommendation

**Recommendation:** Fix opportunistically

It costs 0 lines and matches `install.sh`'s convention. If the author prefers not to touch the code in the final pass, add "run the check under the host's default locale" to the §5 host check instead.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| D1 | §9's unit-2 list omits A9, C15 and the residual (`research-2026-12-04…:165-174`) | Medium | +1 row to reconcile per deferral | Low × Med: own repos refused after wiring | Minutes, 0 code lines | Unit-2 brief (next) | Fix now |
| D2 | Header restates the walk in prose; drifted in all three passes (`:14-16`) | Low | +1 correction per walk change | | Minutes, 0 lines | Unit 2 header rewrite | Fix opportunistically |
| D3 | One refusal message for three rules; anchor advice for subcommands (`:267-268`, `:113`) | Low | +0 until wired | | +1 tool line | Unit 2 wiring | Defer and monitor |
| D4 | Caps met by widening lines (bats `:243` is 396 characters) | Low | +1 folded line per capped fix | | Minutes, after unit 2 | Unit 2 frees lines | Carry intentionally |
| D5 | Locale not pinned for `[! -~]` ranges (`:229`, `:267`) | Low | +0 until wired | | 0 lines | Owner's host check | Fix opportunistically |

### Recommended Order
1. D1 and D2 in the author's planned doc and comment commit (0 code lines). If D3 is deferred, D1's bullet carries it too.
2. D5 if the author touches code anyway (0 lines). Otherwise add it to the §5 host check.
3. D3 and D4 with unit 2, when header lines come free.

Line budget after 1 and 2: tool 397, unit 800, unchanged.

### Claims routed to code-fact-check
- "`.claude/hooks/x.sh` alone leaves settings on" is reproduced by this probe, so it agrees with Stage 1's Incorrect verdict on `:14-16`.
- "§9 is the complete list of what the second unit must do" (implied by §9's heading together with research-2026-12-09 `:46`, "§9's to-do list extended for the second unit") is incomplete per D1.
