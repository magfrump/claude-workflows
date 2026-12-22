Commit: 3797b4fa

# Tech Debt Triage: feat/git-exec-state-accept-rule, pass 1

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (13 files, +874/-61): c0072034 (the C2 code copied from 82c52102) and 3797b4fa (the added-lines accept rule, the focus). Line numbers are 3797b4fa's.
**Role:** advisory contextual critic (tech-debt-triage skill), triggered by a diff over 10 files. Delivery mode: self-read.
**Method:** `scripts/lib/git-exec-state.sh` read whole (1-240); `test/scripts/git-exec-state.bats` read whole (1-253); `scripts/lib/dev-cycle-read.sh` FENCE_AWK (288-320), OPTION_AWK/ANSWER_AWK (1168-1200) and ANSWERS_FILE_AWK (1242-1255); the diffs of `scripts/dev-cycle.sh`, `install.sh`, `build-loop.sh`, the three touched suites, and the `cc-exit-scan.sh` hunks. History: 16 commits on any ref touch `scripts/lib/git-exec-state.sh` (four review dispatches, then this redesign). Ran `bats --timing test/scripts/git-exec-state.bats` under `timeout` (12/12 ok, 28.6 s wall; test 2 is 11.5 s, test 6 is 4.7 s) and timed `git log -S"### Q-451"` over main's questions-file history (656 commits, 0.30 s). No process left running.
**Not re-filed (considered or recorded):** `install.sh` growing by three lines against S8 (research doc C2 §"J", ranked and chosen); the override-log rows on the scan's embedded-repo walk, scan cost and commondir read; the `git log -G`/`-S` walk growing with history (2026-10-05 forward note: timing above shows it is still sub-second); the fact-check's Incorrect/Mostly-accurate items as defects (they appear here only where they evidence a debt).

No item is red. Nothing here is "Fix now". The cheapest items (TD1-TD3) are minutes each and sit in files this unit already touches.

---

## Tech Debt Triage: TD1 — the A19 regression net is partial, and the suite pins line numbers and program text

**Location:** `test/scripts/git-exec-state.bats:127-131`, `:130`, `:145`, `:147`, `:248-251`; commit 3797b4fa message
**Nature:** testing (coverage gap in the property's regression net; brittle assertions)
**Cost of Deferral:** `+0 — inert` (the allowlist declines these shapes by construction today)
**Failure Cost:** (blank: a regression would need someone to reintroduce a parse of objection shapes, and the remaining tests would catch most)
**Confidence:** high (coverage count is the fact-check's, re-read against the loop; the layout coupling is read from `entry()` at :30-35)
**Legibility-target:** for-author

Evidence:
- `test/scripts/git-exec-state.bats:127-128`: `for a in '1. **Answer:** [2]' '#### Answer: [2]' '**Reply:** [2]' 'No, revert this.' $'Q\xe2\x80\x91001: [2]' 'seen, but revert it' \` / `'Q-001: seen, but revert it' 'no, find out who added this' '[2]' drop 'seenx' '- **Answer:** seen' 'Q-002: seen' '| Answer | [2] |'; do`
- Commit 3797b4fa: "Tests: every A19 example". The rubric's A19 row lists 12 in-entry shapes, among them `- [ ] Answer: [2]`, `**Answer** [2]`, `Answered on 12-9: [2]`, `**Answers:** [2]`, `**Owner answer:** [2]`, `~~Answer: [2]~~`, `- **Answering "x" (date):** [2]`, which are not in the loop (fact-check: "5 of 12 ... the 7 untested all decline when run").
- `test/scripts/git-exec-state.bats:130`: `[[ "$output" == "declined: Q-001's answer at docs/working/questions.md:8, a line added after filing that is not seen, [1] or keep"* ]]`, with `:145` `"questions.md:7, "` and `:147` `"questions.md:4, "`: absolute line numbers of the `entry()` template at `:32`.
- `test/scripts/git-exec-state.bats:250`: `printf '#!/bin/sh\ncase "$*" in *"FILENAME == ARGV"*) exit 2 ;; esac\nexec %s "$@"\n'`, which matches `ges_split`'s program text (`git-exec-state.sh:74`).

### Carrying Cost: Low
The rule that replaced the denylist does not need per-shape tests to be correct, so the seven missing shapes are not a live gap; they are the cheapest record that A19 is closed, and four dispatches were spent finding exactly those strings. The line-number pins mean any edit to `entry()`'s template (a new header field, say) breaks three assertions at once, loudly. The awk stub fails loudly too: if `ges_split` is rewritten without that text, test 12 goes red rather than passing vacuously.

### Fix Cost
- **Scope:** localized (one suite)
- **Effort:** minutes for the seven strings; under an hour to compute the expected line from the template
- **Risk:** low — test-only; adds ~1 s to test 6
- **Incremental?** yes

### Urgency Triggers
- The next change to `GES_OK_AWK` or `GES_ADDED_AWK`, when the regression net is what proves the change kept A19 closed.

### Recommendation

**Recommendation:** Fix opportunistically

Highest ROI in this unit: the seven strings are a copy from the rubric row into the existing loop and make the commit's "every A19 example" true. A fix round on this branch is the natural moment. The line-number pins can wait for the next template change.

---

## Tech Debt Triage: TD2 — the entry-heading rule is copied from ANSWER_AWK with no pointer back

**Location:** `scripts/lib/git-exec-state.sh:120`, `:126-127`; `scripts/lib/dev-cycle-read.sh:1186-1191`, `:1195`
**Nature:** structural (duplicated grammar across two readers of the same file)
**Cost of Deferral:** `+1 unmirrored edit per change to the questions-entry heading grammar`
**Failure Cost:** (blank: a drift mostly makes `ges_entry` find no entry or a different body, which refuses or declines; no path to a wrong "baseline written" found)
**Confidence:** medium (fail-closed direction is read, not executed for every drift)
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:120`: "# Entry ID's body (after FENCE_AWK; the heading rule copied from ANSWER_AWK)"
- `scripts/lib/git-exec-state.sh:126-127`: `!f && substr($0, 1, 4) == "### " { h = substr($0, 5); inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1); heads += inside; next }` / `!f && /^(#|##) / { inside = 0; next }`
- `scripts/lib/dev-cycle-read.sh:1189`: `  return h == id || index(h, id " ") == 1 || index(h, id "\t") == 1`, and `:1192`: `infence && /^### Q-[0123456789]+ / { if (!qline) qline = NR; inside = 0 }`, a rule the copy does not carry.
- `rg 'git-exec-state|GES_|ges_' scripts/lib/dev-cycle-read.sh` hits only `:1060` (the GATE_CODE comment), never near `heading()`.

### Carrying Cost: Low
The copy is small and matches today. The two already differ in the fenced-heading rule (ANSWER_AWK's `qline`), which is defensible because ges_entry refuses through FENCE_AWK's `odd`/`unbalanced` instead. The risk is the asymmetry of the pointer: the copy names its source, the source does not name the copy, so the next person editing `heading()` in the 1,500-line reader has no reason to look at `git-exec-state.sh`. Both are GATE_CODE, so any edit gets a review, which caps the cost.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes for a one-line back-pointer above `heading()`; hours to share the function (ANSWER_AWK is concatenated with OPTION_AWK, so a shared `HEADING_AWK` fragment is mechanical)
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- Any change to the `### Q-NNN` heading grammar (e.g. the questions.sh entry format).

### Recommendation

**Recommendation:** Fix opportunistically

The back-pointer is a one-line comment in a file this branch already edits (`dev-cycle-read.sh`). Sharing the fragment can wait for a heading-grammar change.

---

## Tech Debt Triage: TD3 — the accept rule is stated in four prose places, and they have already drifted

**Location:** `scripts/lib/git-exec-state.sh:109-112`, `:192-197`; `skills/dev-cycle/SKILL.md:447`; `scripts/dev-cycle.sh` header (`--git-exec-baseline`); `docs/working/research-2026-12-07-git-exec-state-c2.md` §8 (from :167); `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:7`
**Nature:** documentation (parallel specs of one rule)
**Cost of Deferral:** `+1 stale statement per rule change` (A18 and A20 on the predecessor branch were this item; the fact-check found two more here)
**Failure Cost:** (blank)
**Confidence:** high
**Legibility-target:** for-author

Evidence:
- `skills/dev-cycle/SKILL.md:447`: "The baseline mode accepts only when every non-blank line added to the entry since the commit that filed it reads `seen`, `[1]` or `keep` (optionally after `- ` and `Q-NNN:`), and so does every answers-file line naming the ID" — omits the continuation lines `GES_FILE_AWK` also reads (`git-exec-state.sh:145-146`: "or continues one (the next lines up to a blank one or one starting with a question ID)"; fact-check (i)).
- `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:7`: "matched 26 lines" (the command gives 33; fact-check Incorrect (1)).
- `scripts/lib/git-exec-state.sh:132`: "\"ok\" when a line was added" where the code means a non-blank line (`:141` `t ~ /^[ \t]*$/ { next }`; fact-check (h)).

### Carrying Cost: Low
The skill line is what an agent follows when filing and recording the answer, so a missing clause there is the copy that matters: an agent told only about lines "naming the ID" may write `Q-001: seen` and then a continuation line with context, and get `declined:`. That fails closed (a decline, then a new entry), so the cost is one wasted iteration, not a wrong baseline. The repo's pattern is that every rule change touches all four statements; this branch did, and still missed one clause.

### Fix Cost
- **Scope:** localized (three text edits)
- **Effort:** minutes
- **Risk:** low — `skills/dev-cycle/` is GATE_CODE, so the skill edit rides this branch's review anyway
- **Incremental?** yes

### Urgency Triggers
- The first `declined:` an agent hits from a continuation line it wrote in good faith.

### Recommendation

**Recommendation:** Fix opportunistically

Three wording edits on files already in the diff; do them with TD1 in the fix round. The structural fix (one canonical statement, others pointing to it) is not worth it at four copies.

---

## Tech Debt Triage: TD4 — the accept rule is dense one-line awk inside shell strings

**Location:** `scripts/lib/git-exec-state.sh:114-153` (GES_OK_AWK, GES_ENTRY_AWK, GES_ADDED_AWK, GES_FILE_AWK), composed at `:160`, `:187`, `:220`
**Nature:** cognitive load in the security-relevant path (the property "no baseline over an objection")
**Cost of Deferral:** `+0 — inert` if the rule stays settled; each further change to the rule pays the full read cost again
**Failure Cost:** Low × Med — a misread edit could reopen a default-allow path, but the section only reports and enforces nothing, and deleting the baseline re-flags (A19's own weighing)
**Confidence:** medium (carrying cost is a judgment; the churn count and line lengths are measured)
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:115`: `function ges_ok(l) { sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") l = substr(l, length(id) + 2)`
- `scripts/lib/git-exec-state.sh:118`: `function ges_names(l,   s) { s = ges_ids(l); while (match(s, /Q-[0123456789]+/)) { if (substr(s, RSTART, RLENGTH) == id) return 1; s = substr(s, RSTART + RLENGTH) } return 0 }`
- `scripts/lib/git-exec-state.sh:138`: `{ t = $0; sub(/^[^\t]*\t[^\t]*\t/, "", t); k = t; if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k) }`
- 20 of the file's 240 lines exceed 150 characters (longest 216). 16 commits touch the file across refs, most of them review-fix rounds on this same rule.

### Carrying Cost: Medium
The four programs are short and their comments are accurate (fact-check verified GES_OK_AWK and GES_FILE_AWK "behave as commented"), but each holds several rules per line: the `ID:` prefix strip, the Status normalisation, the multiset subtraction of filed lines (`c[k]--`). Four dispatches of review were spent on this rule's predecessor, and every pass had to re-derive what lines like these accept. The redesign should end that churn, which is why the rate is `+0`; the density is still what the next reader pays. Medium by the skill's floor: the area has already produced defects.

### Fix Cost
- **Scope:** localized (one file, ~40 lines)
- **Effort:** hours — reflow each awk program to one rule per line with a comment per rule; no behaviour change
- **Risk:** low — the suite exercises every branch (tests 6, 7, 9); GATE_CODE means a review pass
- **Incremental?** yes — one program at a time

### Urgency Triggers
- The next change to the accept rule (a new accepted token, a new answers-file shape).
- A second author maintaining the dev cycle (multi-author repos are expected from 2027Q1).

### Recommendation

**Recommendation:** Fix opportunistically

Reflow when the rule is next touched, not as its own unit: a standalone reformat of gate code buys a review pass for no behaviour change. If the rule stays stable, the cost stays flat.

---

## Tech Debt Triage: TD5 — ges_baseline dispatches on check_answer's prose output

**Location:** `scripts/lib/git-exec-state.sh:202-209`
**Nature:** coupling (string contract between two functions)
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** (blank: an unmatched message falls to `*)` and refuses)
**Confidence:** high
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:206-208`: `    "skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;` / `    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;` / `    *) out="${out#"skip $1: "}"; ges_refuse "${out//$'\n'/ }"; return ;;`

### Carrying Cost: Low
A rewording of check_answer's conflict rows makes the baseline mode refuse those cases rather than read on to the stricter rule. That direction is safe, and test 7 (`:159`, an answers file reading `[2]` against an entry's `seen`) goes red if it happens, so the coupling is visible.

### Fix Cost
- **Scope:** localized, but check_answer is shared by `--check-answer` and the build loop
- **Effort:** hours (a machine-readable status alongside the message)
- **Risk:** medium — touches a widely used reader for one caller's benefit
- **Incremental?** no

### Urgency Triggers
- None identified — no imminent escalation.

### Recommendation

**Recommendation:** Carry intentionally

Fails closed and is tested; the fix would cost more in the shared reader than the coupling costs here.

---

## Tech Debt Triage: TD6 — the filing commit is found by a substring-count heuristic, with its read-fault path untested

**Location:** `scripts/lib/git-exec-state.sh:166-178`
**Nature:** algorithmic (heuristic over history) and testing
**Cost of Deferral:** `+~0.5 ms per commit to the questions files` (git log -S walk; 0.30 s at 656 commits today)
**Failure Cost:** (blank: the misses need contrived history, fact-check (c); a miss refuses or declines)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:170`: `mapfile -t cs < <(git log --no-textconv --no-ext-diff --format=%H -S"### $GES_ID" "$MAIN_SHA" -- docs/working/questions.md docs/working/questions-archive.md && echo ok)`
- `scripts/lib/git-exec-state.sh:166-168`: "(git log -S lists the commits that change how many lines hold \"### ID\")" — `-S` counts substring occurrences (also `#### ID`, `### ID0`) and skips merges by default (fact-check (c)); "filing-commit read fault untested" (fact-check (f)).

### Carrying Cost: Low
Each candidate is confirmed by reading the entry at the commit and its parents (`:173-175`), so a spurious `-S` hit costs a read, not a wrong answer. The misses (a merge that files an entry, a filing that keeps the count) produce "no commit on the default branch files ID", which refuses. Cost growth is linear and small.

### Fix Cost
- **Scope:** localized
- **Effort:** hours for a fault-injection test (a `git` shim failing `cat-file` at the filing commit); days to replace the heuristic, for no observed failure
- **Risk:** low for the test
- **Incremental?** yes

### Urgency Triggers
- An entry filed by a merge commit (the dev cycle's own merges), which would refuse that entry's baseline.

### Recommendation

**Recommendation:** Carry intentionally

Fails closed and grows slowly. Add the fault-path test if TD1's fix round has room; revisit the heuristic only on the first real refusal from a merge-filed entry.

---

## Tech Debt Triage: TD7 — GES_PERL keeps its own worktree-layout test beside the scan's

**Location:** `scripts/lib/git-exec-state.sh:24-57`; `devcontainer-config/cc-exit-scan.sh:1208` (`scan_std_worktrees`)
**Nature:** structural (two implementations of "is this a standard worktree"), carried from c0072034
**Cost of Deferral:** `+0 — inert`
**Failure Cost:** (blank: a divergence shows a loop worktree's files as a change, which is noise, or hides one, which the scan's own exit warning still reports)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- `scripts/lib/git-exec-state.sh:27`: "# The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared."
- `scripts/lib/git-exec-state.sh:38-44`: the 7-line perl loop deciding `$drop{$p}` from `commondir-file`, `hooksdir missing` and at most one `dotgit`.

### Carrying Cost: Medium
The duplication is declared, which is the main thing; the cost is the 27-line perl block itself, which is the densest code in the unit (records parsed, dropped, hashed and re-keyed in one program) and which a git layout change (a new file under `worktrees/<name>/`) would need edited in two places in two languages. Four dispatches reviewed it, so it is understood today.

### Fix Cost
- **Scope:** cross-cutting (the scan is an enforcement file used by the exit warning; a shared rule needs a `Live-verified:` trailer and a pre-mortem)
- **Effort:** days
- **Risk:** medium — the two tests differ on purpose (plain bytes vs path bytes)
- **Incremental?** no

### Urgency Triggers
- A git release that adds a file to linked worktrees' private dirs (both tests would then misclassify).

### Recommendation

**Recommendation:** Carry intentionally

Documented, reviewed and costly to unify across an enforcement boundary; the comment at `:27` is the right amount of legibility.

---

## Tech Debt Triage: TD8 — tag mode is threaded through cc-exit-scan.sh's globals

**Location:** `devcontainer-config/cc-exit-scan.sh` (diff: +93/-39; file now 1,415 lines), git_exec_snapshot and its `_snap_*` helpers
**Nature:** structural (a mode flag threaded through parallel arrays in a large file), carried from c0072034
**Cost of Deferral:** `+1 parallel tag array per new record source the scan learns`
**Failure Cost:** (blank)
**Confidence:** medium
**Legibility-target:** for-author

Evidence:
- diff hunk: `+  if [ -n "$_snap_tagon" ]; then _snap+="$1"$'\t'"$_snap_tag"$'\n'; else _snap+="$1"$'\n'; fi`
- diff hunk: `+  local -a _snap_hit_t=() _snap_hit_b=() _snap_hit_g=() _snap_utags=() _snap_ntags=()` — the tag travels in its own array beside each queue (`_snap_utags`, `_snap_ntags`, `_snap_hit_g`).
- guard: `test/scripts/git-exec-state.bats:174-184` ("tag mode only adds fields: untagged, its records are the launcher's").

### Carrying Cost: Low
The scan now serves two callers in two modes. The test at `:174-184` pins that tag mode changes nothing for the exit warning, which removes the main risk. The cost is the next record type: it must remember to carry a tag array, and the file is already well past S8's ~400-line cap (it is not on S8's no-growth list).

### Fix Cost
- **Scope:** localized to the scan, but an enforcement file
- **Effort:** days (records as structs is not idiomatic bash; a split of the snapshot into its own file is the realistic fix)
- **Risk:** medium
- **Incremental?** yes — split first, restructure later

### Urgency Triggers
- A third caller or mode of `git_exec_snapshot`.
- The owner adding `cc-exit-scan.sh` to S8's no-growth list.

### Recommendation

**Recommendation:** Defer and monitor

Guarded by a test that compares the two modes; re-evaluate at the next mode or record type.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| TD1 | A19 regression loop has 5 of 12 shapes; tests pin line numbers and awk text (bats:127-131, :250) | Low | +0 (inert) |  | Minutes | Next rule change | Fix opportunistically |
| TD2 | Heading rule copied from ANSWER_AWK, no back-pointer (lib:120-127, read.sh:1186-1191) | Low | +1 unmirrored edit per heading change |  | Minutes | Heading grammar change | Fix opportunistically |
| TD3 | Rule stated in four prose places, two drifts found (SKILL.md:447, research :7, lib :132) | Low | +1 stale statement per rule change |  | Minutes | First good-faith decline | Fix opportunistically |
| TD4 | Accept rule as dense one-line awk (lib:114-153) | Medium | +0 if settled | Low × Med — a misread edit reopens default-allow; report-only | Hours | Next rule change | Fix opportunistically |
| TD5 | ges_baseline matches check_answer's prose (lib:202-209) | Low | +0 (inert) |  | Hours | None | Carry intentionally |
| TD6 | Filing commit via `git log -S` count; read fault untested (lib:166-178) | Low | +~0.5 ms per questions commit |  | Hours (test) | Merge-filed entry | Carry intentionally |
| TD7 | GES_PERL's own worktree-layout test (lib:24-57) | Medium | +0 (inert) |  | Days | Git layout change | Carry intentionally |
| TD8 | Tag mode threaded through cc-exit-scan.sh's arrays (1,415 lines) | Low | +1 tag array per record source |  | Days | Third mode | Defer and monitor |

### Recommended Order
1. TD1, TD3 and TD2's back-pointer together in this branch's fix round, if one runs: all are minutes, in files already in the diff, and TD1 plus TD3 also correct the fact-check's two Incorrect claims and two Mostly-accurate ones. Add TD6's fault-path test if room.
2. TD4 with the next change to the accept rule (reflow first, then change).
3. TD5, TD7 carried; TD8 re-evaluated at the scan's next mode.

## Goal-Alignment Note
- Success criterion (restated verbatim): "A markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-10-git-exec-state-accept-rule-p1.md in that worktree (first line \"Commit: 3797b4fa\"), structured per the tech-debt-triage skill, every finding with Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note."
- Answered: eight items (TD1-TD8) in the skill's single-item structure, each with Location, verbatim Evidence, Confidence and Legibility-target, plus the summary table and order. No red, no Fix now. The focus areas map as: dense awk/bash → TD4 (and TD7 for the perl); test helpers → TD1; copied C2 code → TD7, TD8.
- The unit's goal (replace a non-converging denylist with an allowlist) is served: the debt the redesign adds is small and fail-closed in every case read; what it carries is mostly the predecessor's, already reviewed four times.
- Out of scope: docs/reviews/* records; `install.sh`'s three-line growth (a ranked, recorded choice); performance of the scan (override rows); the fact-check's items as defects in themselves.
- Escalate: none.
