# Tech Debt Triage: post-hoc review of merge f975ba97cb2c (test-run resume), pass 1

**Scope:** `git diff f975ba97cb2c^1 f975ba97cb2c -- scripts test guides docs/working/questions.md` (scripts/lib/run-log.sh, scripts/run-tests.sh, scripts/test-run-report.sh, test/scripts/run-tests.bats, test/skills/eval-helpers-gating.bats, guides/test-hermeticity.md, the Q-429 hunk of docs/working/questions.md). Files are unchanged on HEAD (8289e352) since the merge; line numbers are HEAD's.
**Role:** advisory contextual critic (tech-debt-triage skill). Delivery mode: self-read.
**Method:** every cited unit read whole (run-log.sh and test-run-report.sh in full; run-tests.sh header 1-135 and the `--failed`/`--resume` block 290-354; the new run-tests.bats helpers 517-556); bats 1.8.2's `bats-exec-suite` read for `--filter-status` semantics; `git log` for churn (29 commits ever touch run-tests.sh, 6 since 2026-11-01). No process was started.
**Not re-filed (considered overrides):** two booleans for three modes; the report's label repeating the verdict's count check and the last-run writer staying in run-tests.sh; run_log_count as a slow bash loop; unpruned run logs. The size waiver (merge message: "Size: 738 changed code lines, against the owner's ~720 waiver (Q-438)") is not re-litigated.

No item is red. Nothing here is "Fix now".

---

## Tech Debt Triage: TD1 — copies of bats 1.8.2 internals, with bats unpinned

**Location:** `scripts/lib/run-log.sh:83-117`, `scripts/lib/run-log.sh:5-8`, `scripts/run-tests.sh:61-64`; install at `devcontainer-config/Dockerfile:42` (context, not under review)
**Nature:** dependency coupling (vendored behaviour of an unpinned upstream)
**Cost of Deferral:** `+0 — inert` while bats stays 1.8.2; a step cost the first time a host or image ships another bats
**Failure Cost:** (blank: a version change mostly fails toward "partial"/refusal or a cosmetic fallback, see below; no material incident path found)

Evidence:
- `scripts/lib/run-log.sh:83-87`: "# The two test lines bats 1.8.2's preprocessor recognises, copied from / # bats-preprocess: ..." followed by `RUN_LOG_TEST_RE=...` and `RUN_LOG_TEST_RE_COMMENT=...`
- `scripts/lib/run-log.sh:92-93`: "# run_log_encode <name> <var>: set <var> to bats 1.8.2's log name for a test / # named <name>, a copy of bats_encode_test_name in bats-preprocess."
- `scripts/run-tests.sh:61-62`: "bats 1.8.2 puts its run-log / # directory next to the FIRST file it is handed"
- `devcontainer-config/Dockerfile:42`: `  bats \` (apt, no version; bookworm gives 1.8.2, `bats --version` here: "Bats 1.8.2")

### Carrying Cost: Low
The merge adds a second and third copy of bats internals (the name encoder and both test-line patterns) to the run-log-directory assumption that predates it, plus a dependence on the `status-filtered <filter>` line format and `--filter-status missed` semantics (bats-exec-suite 216-219, 247-250). Today the container's bats is exactly 1.8.2, and the suite exercises the real bats against the copies (run-tests.bats:681, "names failed tests exactly, non-ASCII, underscores and the # @test form included"), so drift inside the container would turn a test red. The gap is the host: Q-429's run is on the owner's WSL host, whose bats version is not checked anywhere. Reading the code, a mismatch degrades mostly safely: the failed-name lookup falls back to the encoded id (`test-run-report.sh:132`, `${name_of["$f"$'\t'"$id"]:-$id}`), per-file totals come from `run_log_count` and only affect the "Files:" line, and the verdict's `expected` comes from `bats --count`, not from these copies. A changed log-line format would drop lines at `run-log.sh:55` and read as "partial", which refuses `--failed` rather than passing it.

### Fix Cost
- **Scope:** localized (run-tests.sh pre-flight, or the report)
- **Effort:** hours
- **Risk:** low — a version check that warns (not refuses) cannot break a run
- **Incremental?** yes — a one-line `bats --version` warning first; re-deriving the copies only when a version actually differs

### Urgency Triggers
- The devcontainer base image moving off bookworm (trixie's bats is newer), or a host run of Q-429 on a bats other than 1.8.2.
- A report from the host that names a failed test in its encoded form while the file still holds it.

### Recommendation

**Recommendation:** Defer and monitor

Inert under the one bats this repo installs, and covered by a real-bats test in the container; the exposure is the host, where degradation is cosmetic or fails toward refusal. Re-evaluate at the base-image bump or the first host run, whichever comes first; the cheap step then is a warning when `bats --version` is not 1.8.2.

---

## Tech Debt Triage: TD2 — "result" means two things for an unresolved `status-filtered failed` line

**Location:** `scripts/run-tests.sh:39-40`, `scripts/run-tests.sh:89-90`, `scripts/lib/run-log.sh:76-80`, `scripts/test-run-report.sh:69`
**Nature:** semantic mismatch between the library's model and bats' (documentation and count accuracy)
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** (blank: the extra work is re-running tests that passed)

Evidence:
- `scripts/run-tests.sh:39-40`: "#   --resume  Finish a stopped run: run only the tests of its files its log / #             holds no result for (bats --filter-status missed)."
- `scripts/run-tests.sh:89-90`: "# a failure, so --failed and --resume refuse that log (run_log_verdict); an / # unresolved \"failed\" line was a pass."
- `scripts/test-run-report.sh:69`: `passed="$(count_state '^(passed|status-filtered failed)$')"`
- bats 1.8.2 `/usr/libexec/bats-core/bats-exec-suite:216-219` (missed: run a test in neither `failed_tests` nor `passed_tests`) and `:250` (`"status-filtered "*) # ignore other status-filtered lines`).

### Carrying Cost: Low
This is the Stage 1 fact-check's one "Mostly accurate" claim, confirmed by reading bats: under `--filter-status missed` a `status-filtered failed` line is ignored, so a test whose only line is an unresolved `status-filtered failed` is neither passed nor failed and bats re-runs it. `run_log_verdict` and the report count that line as a result (the report as a pass), so `--resume` says "$recorded of N tests recorded; running the rest" (run-tests.sh:352) and then also runs those tests, and when every other test has a result it exits "nothing to resume" (run-tests.sh:330-332). The behaviour is safe (the re-run tests did pass); the cost is a help line and a count that a reader cannot reconcile with bats' output. It needs a lost prev-log to arise, and logs are never pruned (override), so it is rare.

### Fix Cost
- **Scope:** localized (one help clause; optionally one comment in run-log.sh)
- **Effort:** hours (minutes for the wording)
- **Risk:** low — comment-only
- **Incremental?** yes

### Urgency Triggers
- None identified — no imminent escalation. It would matter if run logs were ever pruned (the override's own trigger), which makes unresolved lines common.

### Recommendation

**Recommendation:** Fix opportunistically

A one-clause help edit ("an unresolved `status-filtered failed` line counts as a result here, but bats re-runs that test") is a trivial single-file fix; land it with the next change to run-tests.sh's header. Not worth a unit of its own.

---

## Tech Debt Triage: TD3 — recorded and unresolved counts derived three times

**Location:** `scripts/lib/run-log.sh:76-78`, `scripts/run-tests.sh:316-318`, `scripts/test-run-report.sh:66-71`
**Nature:** duplication (format knowledge outside the shared verdict)
**Cost of Deferral:** `+1 copy to edit per change of the results line format or the unresolved rule`
**Failure Cost:** (blank)

Evidence:
- `scripts/lib/run-log.sh:76-78`: `  local n=0` / `  [[ -n "$1" ]] && n="$(wc -l <<< "$1")"` / `  if grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved`
- `scripts/run-tests.sh:316-318`: `  recorded=0` / `  [[ -n "$results" ]] && recorded="$(wc -l <<< "$results")"` / `  unresolved="$(grep -c $'^status-filtered missed\t' <<< "$results" || true)"`
- `scripts/test-run-report.sh:67-71`: `recorded=0` / `[[ -n "$results" ]] && recorded="$(wc -l <<< "$results")"` / ... / `unresolved="$(count_state '^status-filtered missed$')"`

### Carrying Cost: Low
The merge's stated aim is one shared verdict, and the verdict is shared; but the two numbers it is built from are recomputed by both callers for their messages, with the same empty-string guard and the same `status-filtered missed` pattern (spelt as a tab-anchored grep in two places and as an awk field regex in the third). This is next to, not the same as, the considered override: that one covers the report's label (`test-run-report.sh:76-77`) repeating the `-eq expected` check; this item is the counts the messages print. Today all three agree.

### Fix Cost
- **Scope:** localized (run-log.sh plus two call sites)
- **Effort:** hours
- **Risk:** low — e.g. `run_log_verdict` printing `<verdict> <recorded> <unresolved>`; the runner and report suites cover every verdict
- **Incremental?** yes

### Urgency Triggers
- The override's own trigger: the next change of the partial rule or the last-run format. Batch it there.

### Recommendation

**Recommendation:** Carry intentionally

Three agreeing copies of two lines each, all tested; folding them is worth doing only together with the override's deferred change, which touches the same lines.

---

## Tech Debt Triage: TD4 — scripts/run-tests.sh crossed 500 lines

**Location:** `scripts/run-tests.sh` (538 lines; 453 at f975ba97cb2c^1); header `:1-135`; mode block `:290-354`
**Nature:** structural (file size and header prose)
**Cost of Deferral:** `+~85 lines per run mode added` (this merge's growth for `--resume`)
**Failure Cost:** (blank)

Evidence:
- `wc -l`: 453 before the merge, 538 after.
- `docs/constraints.md:22` (S8, context): "under the ~400-line cap (log row 62), no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`)"
- `scripts/run-tests.sh:290`: `if [[ "$failed_only" == true || "$resume" == true ]]; then` (a 65-line block, to `:354`, holding both modes' log checks, the fold, and `--resume`'s file re-validation)

### Carrying Cost: Medium
The file was already over the ~400 figure and is now past the 500 lines at which S8 lists files whose growth it forbids; it is not on that list, which names only cc-isolated.sh and install.sh. The size is mostly the 135-line header (usage, run logs, resumed logs, lock, locale, parallel), which is careful but dense: a change to the mode block needs most of it in mind. The merge already moved the reusable reading into scripts/lib/run-log.sh (137 lines), so the remaining growth is mode control flow. Churn is moderate (6 commits since 2026-11-01).

### Fix Cost
- **Scope:** localized to run-tests.sh and run-log.sh, but it is a move of the mode block and part of the header into the lib
- **Effort:** days (moved lines count twice against the unit cap, as past overrides note)
- **Risk:** medium — the block runs under the lock and `set -e`; the run-tests.bats suite (781 lines) covers it well
- **Incremental?** yes — the `--resume` file re-validation (`:328-350`) moves out first

### Urgency Triggers
- A fourth mode (the same trigger as the two-booleans override; this item is the file-size axis of it, not a re-file of the flag representation).
- An owner decision to add run-tests.sh to S8's no-growth list (escalated below).

### Recommendation

**Recommendation:** Defer and monitor

The growth bought the shared lib, and nothing waits on a split. Revisit at the fourth mode, when a split can ride the change that needs it instead of costing a unit of its own.

---

## Tech Debt Triage: TD5 — duplicated helpers in test/scripts/run-tests.bats

**Location:** `test/scripts/run-tests.bats:59-69` vs `:527-534`; `:100-106` vs `:517-524`
**Nature:** testing (helper duplication)
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** (blank)

Evidence:
- `test/scripts/run-tests.bats:527-534` (new `report()`): `  local path=":$PATH:"` / `  path="${path//":$BATS_LIBEXEC:"/:}"` / `  path="${path#:}"` / `  path="${path%:}"` / `  run env -i PATH="$path" HOME="$HOME" TMPDIR="$BATS_TEST_TMPDIR" LC_ALL="$WORKING_LOCALE" \` / `    bash "$T/scripts/test-run-report.sh" 3>&-` — the same PATH scrub and env as `in_runner` at `:60-68`.
- `test/scripts/run-tests.bats:520-524` (new `hang_fixture`): `'@test "h2" { if [ -f "$BATS_TEST_DIRNAME/../hang" ]; then sleep 20 & echo $! > "$BATS_TEST_DIRNAME/../sleep.pid"; wait; fi; }'` — a conditional copy of `sleeper_fixture`'s `s2` at `:105`.

### Carrying Cost: Low
A new hermetic variable added to `in_runner`'s `env -i` would have to be added to `report()` too, or the report would run under a different environment than the runner it reports on; a third copy (`runner_bg`, pre-existing, `:83`) already scrubs PATH a different way. The fixture copy is seven lines with distinct names and a distinct purpose (the hang is switchable so the resume can pass).

### Fix Cost
- **Scope:** localized (one suite)
- **Effort:** hours
- **Risk:** low — test-only; a shared `scrubbed_path` helper is a mechanical extraction
- **Incremental?** yes

### Urgency Triggers
- The next change to `in_runner`'s environment.

### Recommendation

**Recommendation:** Carry intentionally

Test-only and agreeing today; extract a shared path-scrub helper when `in_runner`'s environment next changes.

---

## Tech Debt Triage: TD6 — the runner's sourced files are listed in two fixture copy lists

**Location:** `test/scripts/run-tests.bats:19-20`, `test/skills/eval-helpers-gating.bats:13-15`
**Nature:** testing (fixture coupling)
**Cost of Deferral:** `+2 copy-list edits per new file run-tests.sh sources`
**Failure Cost:** (blank)

Evidence:
- `test/skills/eval-helpers-gating.bats:13-15`: `  mkdir -p "$T/scripts/lib"` / `  cp "$REPO_ROOT/scripts/run-tests.sh" "$T/scripts/"` / `  cp "$REPO_ROOT/scripts/lib/run-log.sh" "$T/scripts/lib/"`
- `test/scripts/run-tests.bats:19-20`: `  cp "$REPO_ROOT/scripts/run-tests.sh" "$REPO_ROOT/scripts/test-run-report.sh" "$T/scripts/"` / `  cp "$REPO_ROOT/scripts/lib/run-log.sh" "$T/scripts/lib/"`

### Carrying Cost: Low
Both suites run a copy of the runner in a temp tree, so each new `source` in run-tests.sh needs a matching `cp` in both. The merge did this correctly. A miss fails loudly (the `source` fails under `set -euo pipefail` and the suite goes red), so the cost is one red run, not a silent gap.

### Fix Cost
- **Scope:** localized (a shared copy helper in test/lib)
- **Effort:** hours
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- None identified — no imminent escalation.

### Recommendation

**Recommendation:** Carry intentionally

Fails loudly and costs two lines per new source file; not worth a helper until a third suite copies the runner.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| TD1 | Copies of bats 1.8.2 internals, bats unpinned (run-log.sh:83-117) | Low | +0 until bats changes |  | Hours | Base-image bump or host run | Defer and monitor |
| TD2 | Unresolved `status-filtered failed` counted as a result, re-run by bats (run-tests.sh:39-40, report:69) | Low | +0 (inert) |  | Hours | None | Fix opportunistically |
| TD3 | Recorded/unresolved counts derived three times (run-log.sh:76-78, run-tests.sh:316-318, report:67-71) | Low | +1 copy per format change |  | Hours | Override's trigger | Carry intentionally |
| TD4 | run-tests.sh at 538 lines, past S8's 500-line mark (header 1-135, block 290-354) | Medium | +~85 lines per mode |  | Days | Fourth mode | Defer and monitor |
| TD5 | Duplicated test helpers (run-tests.bats:527-534, 520-524) | Low | +0 (inert) |  | Hours | Next in_runner change | Carry intentionally |
| TD6 | Runner's sourced files in two fixture copy lists (run-tests.bats:19-20, eval-helpers-gating.bats:13-15) | Low | +2 edits per new source |  | Hours | None | Carry intentionally |

### Recommended Order
1. TD2 with the next edit to run-tests.sh's header (comment-only).
2. TD3 together with the considered override's deferred change (same lines, same trigger).
3. TD4 at the fourth mode, alongside the two-booleans override; TD5 and TD6 ride any change to the runner's test environment.
4. TD1 at the base-image bump or the first host-run evidence.

## Goal-Alignment Note
- Success criterion (restated verbatim): A report saved to docs/reviews/tech-debt-triage-review-2026-12-09-post-hoc-test-run-resume-p1.md, structured per the tech-debt-triage skill, every item with verbatim Evidence and file:line.
- Answered: six items (TD1-TD6), each with the skill's single-item structure, verbatim evidence and file:line, plus the summary table and order. No red, no Fix now; TD2 confirms the Stage 1 "Mostly accurate" claim from bats 1.8.2's source.
- Out of scope: the considered overrides (not re-filed; TD3 and TD4 are adjacent axes and say so); docs/reviews/* records; the Q-429 hunk's stop-procedure prose, which repeats test-run-report.sh:138 but lives in a host-paste entry that closes when answered; the host's bats version (unverifiable here).
- Escalate: optional, owner's call — whether scripts/run-tests.sh (now 538 lines) joins S8's no-growth list beside cc-isolated.sh and install.sh (TD4).
