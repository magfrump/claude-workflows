Commit: 4341c2c9

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-09-counts-refusal-tests-and-comment, branch fix/counts-refusal-tests-and-comment, HEAD 4341c2c9)
**Scope:** full branch, `git diff main...HEAD`: `scripts/questions.sh`, `test/scripts/questions-counts.bats`, `docs/failure-patterns.md`, `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md`, and the bodies of 15b761a0, 444f5853, 4341c2c9
**Checked:** 2026-12-09 (executions ran 2026-12-09T18:53Z-18:56Z UTC)
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 20
**Summary:** 15 verified, 1 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`, 8 pattern entries plus 3 template lines) read first; no claim below matches a logged pattern, and no Incorrect verdict below is a fabricated symbol, so the log is not extended.

## Execution provenance

`$S` = `/tmp/claude-1000/s/725168986789/scratchpad/2026-12-09-counts-refusal-tests-and-comment/fc-p1`; `<wt>` = `/workspace/.worktrees/wt-2026-12-09-counts-refusal-tests-and-comment`. GNU bash 5.2.15, Bats 1.8.2. Every command ran under `timeout`; no background process was started, none remained.

| ID | Command | Cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 300 bats test/scripts/questions-counts.bats` | `<wt>` | 0 (15/15 ok) | 18:53:50Z | `$S/bats-head.txt` |
| E2 | `git archive main \| tar -x -C $S/main-copy`; copy HEAD's `test/scripts/questions-counts.bats` in; `timeout 300 bats test/scripts/questions-counts.bats` | `$S/main-copy` | 1 (14 ok; `not ok 12` = the missing-slug case; `ok 13` = unreadable-answer case) | 18:53:56Z | `$S/bats-main-script.txt` |
| E3 | `timeout 20 bash probe-read.txt` (tab vs `\037` reads of 7 rows) | `$S` | 0 | 18:54:17Z | `$S/probe-read.out` (script `$S/probe-read.txt`) |
| E4 | `timeout 120 bash scripts/questions.sh counts --since 2026-11-01` at HEAD, then main's copy `$S/main-copy/scripts/questions.sh`, outputs diffed | `<wt>` | 0 / 0, diff empty | 18:54:25Z | `$S/real-counts-head.txt`, `$S/real-counts-main.txt` |
| E5 | scratch project: `questions.sh init`, append `### Q-020 · ` entry with a summary, `questions.sh index`, `questions.sh check` | `$S/proj-check` | index 0, check 1 | 18:54:47Z | `$S/index-out.txt`, `$S/check-out.txt` |
| E6 | scratch project: `counts --since 2026-11-01` with a literal `\037` in Status, in slug, in route, plus a control | `$S/proj-us` | 0, 0, 1, 0 | 18:55:07Z | `$S/us-status-us.txt`, `$S/us-slug-us.txt`, `$S/us-route-us.txt`, `$S/us-control.txt` |
| E7 | `timeout 500 scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats` | `<wt>` | 0 (75 ok, 0 not ok) | 18:55:18Z | `$S/run-tests.txt` |
| E8 | `timeout 60 scripts/confine-tests.sh --probe`; `timeout 120 scripts/hermeticity-lint --root .` | `<wt>` | 3; 0 | 18:55:52Z | `$S/confine-probe.txt`, `$S/hermeticity.txt` |
| E9 | `TZ=UTC git log --reverse [--topo-order] --format='@%h %as %ad' --date=format-local:'%F' -U0 -p -- docs/working/questions.md`, then an awk pass comparing each entry's first-written `Opened:` with its adding commit's author-local date and UTC date | `<wt>` | 0 | 18:52Z-18:53Z | `$S/live-log-all.txt`, `$S/opened-analysis-all.txt` (also first-parent variant `$S/live-log.txt`, `$S/opened-analysis.txt`) |

---

## Claim 1: "FP-209 2026-12-09 symptom:tab-separated-read-collapsed-an-empty-slug-field-so-the-summary-shifted-into-it-and-the-missing-slug-refusal-fired-only-when-the-summary-was-empty-too cause:delimiter-handling fix:structural-parse ref:15b761a0"

**Location:** `docs/failure-patterns.md:351`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the symptom (E2, E3), that both categories exist in the file's vocabulary, and that ref 15b761a0 is the fix commit on this branch; does not establish that the ref survives a squash merge (a plain merge keeps it).

The categories are defined: `| 4 | \`delimiter-handling\` | a delimiter collided, was discarded downstream, or carried two meanings |` (`docs/failure-patterns.md:76`) and `| 15 | \`structural-parse\` | parse the structure properly instead of pattern-matching it |` (`docs/failure-patterns.md:91`). `git show --stat 15b761a0` lists `scripts/questions.sh` and `test/scripts/questions-counts.bats` (paraphrased — no quote available because the evidence is a git stat listing, not file text). The symptom is reproduced in E3: `tab  id=[Q-1] ... status=[OPEN] slug=[A summary.] rest=[]` for a row with an empty slug and a summary, and E2 shows main's script printing the table (exit 0) for that shape.

**Evidence:** `docs/failure-patterns.md:76`, `docs/failure-patterns.md:91`, `docs/failure-patterns.md:351`, `$S/probe-read.out`, `$S/bats-main-script.txt`

---

## Claim 2: "`cmd_counts` ... read `parse_entries` rows ... with `IFS=$'\t' read`. A tab is IFS whitespace, so consecutive tabs collapse: an empty slug let the summary land in `slug`, and the `[[ -n "$slug" ]]` refusal fired only when the summary was empty too. Reproduced: the new bats case fails on main's script (the entry is counted, exit 0)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the main-branch read in cmd_counts and the HEAD replacement for rows from parse_entries; does not establish the other subcommands' reads (Claim 6).

`parse_entries` emits `printf "%s\t%s\t%s\t%s\t%s\t%s\n", id, route, opened, status, slug, summary` (`scripts/questions.sh:229`), slug being `parts[2]` of the heading split on `" · "` (`scripts/questions.sh:239-240`), empty for `### Q-020 · `. E3: tab read of `Q-1\tyou: judgment\t2026-11-03\tOPEN\t\tA summary.` gives `slug=[A summary.]`; of the same row with no summary gives `slug=[]`. E2: `not ok 12 counts refuses an entry with no slug ...` on main's script, failing at the `[ "$status" -eq 1 ]` line with the Ask counter table printed. At HEAD the refusal is `[[ -n "$slug" ]] || die "$id: no slug in its heading; nothing counted — run: $QS_CMD check"` (`scripts/questions.sh:969`) and E1 passes test 12.

**Evidence:** `scripts/questions.sh:223-276`, `scripts/questions.sh:955-1007`, `$S/probe-read.out`, `$S/bats-main-script.txt`, `$S/bats-head.txt`

---

## Claim 3: "Empty route, Opened or Status shift too, but each shift lands in a field whose regex refuses it (malformed Needs line), so only the slug case was silent."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers single empty route/Opened/Status fields under main's tab read; does not establish the case where a shifted slug is literally `OPEN` or `ANSWERED` (an empty Status then shifts a slug that the status regex accepts — not a real slug shape).

E3 tab reads: empty route → `route=[2026-11-03]`; empty Opened → `opened=[OPEN]`; empty Status → `status=[slug]`. The main-branch guard `! "$route" =~ ^($VALID_ROUTES)$ || ! "$status" =~ ^(OPEN|ANSWERED)$ || ! "$opened" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$` (`scripts/questions.sh:965-966`, unchanged by the branch) refuses each.

**Evidence:** `scripts/questions.sh:965-968`, `$S/probe-read.out`

---

## Claim 4: "The unreadable-answer refusal ... fires when ANSWER_AWK prints something other than keep/drop/done/unrecognized for an answered judgment entry: `odd`, `unbalanced`, `quoted`, `dup`, `open` or nothing. An unclosed fence at the end of the archive gives `unbalanced N`; that is the test's trigger. Not a behaviour change, so its case passes on main as well."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:10`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the case statement in cmd_counts and ANSWER_AWK's END outputs; does not establish FENCE_AWK's full `odd` conditions.

cmd_counts: `keep) ... ;; drop|done) ;; unrecognized) unread=... ;; *) die "$(basename -- "$ARCHIVE") cannot be read for $id's answer (${r:-no entry}); nothing counted" ;;` (`scripts/questions.sh:997-1002`), reached only for `[[ "$route" == "${ROUTES[0]}" ]]` (`:993`) after the Status ANSWERED, window and class checks (`:976-982`). ANSWER_AWK's END: `if (odd) print "odd " ... else if (infence) print "unbalanced " fline else if (qline) print "quoted " qline else if (count > 1) print "dup" else if (count) { print (!answered ? "open" : ...` (`scripts/lib/dev-cycle-read.sh:1221-1226`), printing nothing when count is 0. E1 test 13 ok at HEAD; E2 `ok 13` on main's script.

**Evidence:** `scripts/questions.sh:976-1003`, `scripts/lib/dev-cycle-read.sh:1184-1227`, `$S/bats-head.txt`, `$S/bats-main-script.txt`

---

## Claim 5: "`archive_dates` comment said the author date matched "the dev cycle's local `date +%F`" without saying Opened is not local; Opened is written from the cycle's UTC iteration stamp"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the Opened value first written for every entry added to docs/working/questions.md in git history; does not establish what a future cycle will write (no script writes Opened — agents write it by hand per the questions-doc grammar).

Same refuted mechanism as Claim 11b; see that claim for the evidence. Of the 186 entries whose adding commit's author-local date and UTC date differ, 180 carry the local date as Opened and 6 (Q-227, Q-228, Q-416-Q-419) carry the UTC date (`$S/opened-analysis-all.txt`: `differ-days: opened=utc 6 opened=local 180 other 0`). "Opened is written from the cycle's UTC iteration stamp" is true of those six, not as a rule.

**Evidence:** `$S/opened-analysis-all.txt`, `$S/live-log-all.txt`

---

## Claim 6: "Other `IFS=$'\t' read` loops over `parse_entries` exist in `check`, `index`, `open` and `migrate` ... `check` still catches an empty slug through its heading regex; `index` (line ~548) would shift a summary into an empty slug's column."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:12`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four named subcommands' reads and the check/index behaviour on an empty slug with a summary; does not establish what `open` and `migrate` do with a shifted field beyond the read itself.

Loops: check `while IFS=$'\t' read -r id route opened status slug _; do` (`scripts/questions.sh:434`); index live `while IFS=$'\t' read -r id route opened _ slug summary` (`:541`) and archive `... read -r id _ opened _ slug summary` (`:548`); `cmd_index` reads `while IFS=$'\t' read -r id _ _ status _ _` (`:595`); migrate `:723`, `:733`; open `:792`. Check's heading regex `^\#\#\#\ Q-[0-9]{3}\ ·\ [a-z0-9-]+$` (`:428`) — E5 output `✗ questions.md: malformed entry heading: ### Q-020 ·`, exit 1 (its own `missing slug` line at `:450-451` did not fire, as the shift predicts). E5 index wrote `| [Q-020](#q-020--Q-020 has a summary.) | you: judgment |  | 2026-11-03 |` — the live-file branch at `:541`; the archive branch at `:548` that the doc cites reads the same way.

**Evidence:** `scripts/questions.sh:426-455`, `scripts/questions.sh:530-556`, `scripts/questions.sh:595`, `scripts/questions.sh:723-733`, `scripts/questions.sh:792`, `$S/check-out.txt`, `$S/proj-check/docs/working/questions.md`

---

## Claim 7: "Failure-pattern grep: no matches found (grep: `ifs|delimiter-handling|empty-field|field-shift|questions\.sh|ask-counter|missing-slug`; hits were other delimiter bugs, FP-080, FP-101, FP-122, FP-144, FP-169, none about IFS-whitespace collapse, so none applies here.)"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:16-17`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the grep's hit list against docs/failure-patterns.md at HEAD; does not re-judge each hit's relevance beyond the IFS-collapse question.

`rg -n -i '<the doc's pattern>' docs/failure-patterns.md` at HEAD hits FP-080, FP-101, FP-122, FP-144, FP-169, FP-199, FP-208 and FP-209 (paraphrased — no quote available because the evidence is a grep hit list). FP-199 and FP-208 are on main and carry `cause:delimiter-handling` (e.g. `- **FP-208** 2026-12-02 symptom:board-answer-classified-the-answers-file-from-suffix ... cause:delimiter-handling fix:align-the-contract`, `docs/failure-patterns.md:350`), so the listed hits omit two. Neither is about IFS-whitespace collapse, so the conclusion stands. Precise version: list FP-199 and FP-208 too.

**Evidence:** `docs/failure-patterns.md:286`, `docs/failure-patterns.md:341`, `docs/failure-patterns.md:350`

---

## Claim 8: "Residual: a literal `\037` byte inside a heading or Needs field would shift fields again; every shift but a contrived Opened value lands on a field whose regex refuses it"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:21`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a `\037` in the Status field, the slug and the route under HEAD's cmd_counts; does not establish whether such a file is in scope (the doc's own S1 hostile-author framing may make the residual moot) and does not test `\037` in the ID.

E6: a Needs line `**Status:** OPEN\037merge-x` under heading `### Q-030 · real-slug` is accepted (exit 0) and counted in the merge row (`| merge | 1 | ...`; the control `real-slug`-style entry would be `real choice`): status becomes `OPEN`, the slug becomes `merge-x`, and no regex refuses it. A slug `merge\037-x` is accepted with the slug truncated to `merge` and counted as `real choice` (exit 0). Only the route case was refused (`Q-033: malformed Needs line (route 'you: judgment', Opened 'x', Status '2026-11-03')`, exit 1). The read that allows it: `entries="${entries//$'\t'/$'\037'}"` then `while IFS=$'\037' read -r id route opened status slug _; do` (`scripts/questions.sh:963-964`), with no check that slug or status holds no `\037`. Precise version: a `\037` in Status or the slug passes silently and can move an entry between classes; `check` refuses both (its heading regex and its tab-read status check).

**Evidence:** `scripts/questions.sh:960-970`, `$S/us-status-us.txt`, `$S/us-slug-us.txt`, `$S/us-route-us.txt`, `$S/us-control.txt`

---

## Claim 9: "AC5: the `counts` usage text in scripts/questions.sh names no refusals, and no user-facing doc describes them (skills/dev-cycle/SKILL.md only says to paste the counter's output); nothing to update."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the usage block and skills/dev-cycle, guides, workflows and docs/*.md greps for `questions.sh counts`/`ask counter`; does not establish the absence of mentions in docs/working or docs/reviews history files.

Usage: `counts --since YYYY-MM-DD [--until YYYY-MM-DD]` / `the weekly digest's ask counter for that window; an entry answered before its Opened date is counted as opened and answered, adds no wait, and is named on stderr and on the "No wait" line` (`scripts/questions.sh:44-48`) — no refusal is named. The skill: `- the ask counter: paste the output of \`~/.claude/scripts/questions.sh counts --since FIRST --until LAST\`,` (`skills/dev-cycle/SKILL.md:1122`). Other hits are roadmap lines (`docs/roadmap.md:52`, `:507`, `:677`), not user-facing descriptions of the refusals.

**Evidence:** `scripts/questions.sh:28-49`, `skills/dev-cycle/SKILL.md:1122`, `docs/roadmap.md:52`

---

## Claim 10: "`scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats`: 75 ok, 0 not ok. `scripts/confine-tests.sh --probe` exit 3, first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." ... `scripts/hermeticity-lint --root .` (exit 0, 139 files, no unstubbed network spawns) ... New missing-slug case run against main's scripts/questions.sh: fails (exit 0, table printed)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:27-29`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers re-runs of each named command at HEAD in this sandbox; does not establish results under real confinement (unavailable here too).

E7: 75 `ok`, 0 `not ok`, exit 0. E8: confine probe exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`; lint exit 0, `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.` E2: missing-slug case fails on main's script with the table printed.

**Evidence:** `$S/run-tests.txt`, `$S/confine-probe.txt`, `$S/hermeticity.txt`, `$S/bats-main-script.txt`

---

## Claim 11a: "its earliest author date (in the author's own offset, the archiving commit's local date)"

**Location:** `scripts/questions.sh:887-888`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `%as` date archive_dates reads and the earliest-date selection; does not establish the tie rule or merge handling beyond reading the awk.

archive_dates runs `git ... log ... --diff-merges=first-parent --format='@%H %as' -U0 -p -- "./$(basename -- "$ARCHIVE")"` and keeps `if (!(id in bd) || d <= bd[id]) { bd[id] = d; bc[id] = c }` (`scripts/questions.sh:897-905`, read to the function's end at :906). `%as` is the author date in the author's recorded offset: for Q-416, commit 948977b0 at `2026-12-02 19:12:10 -0800` reports `%as` `2026-12-02` although it is 2026-12-03 in UTC (paraphrased — no quote available because the evidence is `git log` output run inline, not a file).

**Evidence:** `scripts/questions.sh:886-906`

---

## Claim 11b: "An entry's Opened is written from the cycle's UTC iteration stamp instead"

**Location:** `scripts/questions.sh:888-889`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers every entry ever added to docs/working/questions.md (first Opened written vs. the adding commit's local and UTC dates); does not establish that the six UTC-dated entries were written from the iteration stamp specifically, nor what future cycles will write.

No script writes `Opened:`; `rg 'Opened:\*\*' scripts skills hooks` finds only the grammar comment (`#     **Needs:** <route> · **Opened:** YYYY-MM-DD · **Status:** OPEN|ANSWERED`, `scripts/questions.sh:16`) and the reader (`scripts/lib/dev-cycle-read.sh:1201`); skills/dev-cycle/SKILL.md names no source for Opened (paraphrased — no quote available because the claim covers absence of a writer). E9, over all commits touching the live file: where the adding commit's author-local date and UTC date differ, 180 entries carry the local date and 6 the UTC date (`differ-days: opened=utc 6 opened=local 180 other 0`), the six being Q-227, Q-228 (907d762b, `2026-10-28 19:26 -0700`, Opened `2026-10-29`) and Q-416-Q-419 (e.g. 2617b060, `2026-12-02 16:47:15 -0800`, iteration `2026-12-03-0046`, Opened `2026-12-03`). Recent entries follow the local date (e.g. Q-439, Q-440 Opened `2026-12-08` from commits whose UTC date is 2026-12-09). So Opened is usually the local date and was the UTC date only for those six. The conclusion that follows ("can disagree by a day", Claim 11c) still holds for entries like them; the mechanism as a rule does not. Precise version: Opened is normally the local date, but some cycle-written entries (Q-227, Q-228, Q-416-Q-419) carry the UTC iteration date, so the two can disagree by a day.

**Evidence:** `scripts/questions.sh:16`, `scripts/lib/dev-cycle-read.sh:1201`, `$S/opened-analysis-all.txt`, `$S/opened-analysis.txt`, `$S/live-log-all.txt`

---

## Claim 11c: "so the two can disagree by a day (cmd_counts names such an entry rather than counting a negative wait)"

**Location:** `scripts/questions.sh:889-890`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the negative-wait branch in cmd_counts on the real archive; does not establish disagreements larger than a day.

`if (( wait >= 0 )); then waits[$class]=...; else nowait="$nowait $id"; echo "  ⚠ questions.sh: $id: answered $date, before its Opened $opened; counted, but its wait is not" >&2; fi` (`scripts/questions.sh:987-992`). E4 on the real repo: `⚠ questions.sh: Q-416: answered 2026-12-02, before its Opened 2026-12-03; counted, but its wait is not` (and Q-417, Q-418), plus `No wait (...): Q-416 Q-418 Q-417`; output identical at HEAD and main.

**Evidence:** `scripts/questions.sh:983-992`, `scripts/questions.sh:1027`, `$S/real-counts-head.txt`, `$S/real-counts-main.txt`

---

## Claim 12: "A tab is IFS whitespace, so read would collapse an empty field (a missing slug) and shift the summary into it; the unit separator (\037) is not whitespace, so each field keeps its place."

**Location:** `scripts/questions.sh:960-962`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers rows parse_entries emits (no `\037` in any field) including empty slug with and without summary, empty route/Opened/Status, a tab inside the summary and padded route values, plus unchanged output on the real archive; does not cover a literal `\037` in a field (Claim 8).

```bash
# scripts/questions.sh:963-964
        entries="${entries//$'\t'/$'\037'}"
        while IFS=$'\037' read -r id route opened status slug _; do
```
(excerpt ends :964; enclosing cmd_counts loop continues to :1004 and the function to :1028 — read)

E3 `\037` reads: empty slug with summary → `slug=[] rest=[A summary.]`; empty slug and trailing empty summary → `slug=[] rest=[]`; empty route → `route=[] opened=[2026-11-03]`; empty Opened → `opened=[] status=[OPEN]`; empty Status → `status=[] slug=[slug]` — each still refused by the regex guard at `:965-968`, now with the true values in the message. A tab inside the summary becomes `\037` and stays in `_` (unused). Leading/trailing spaces were never stripped (tab-only IFS) and still are not (`route=[ you: judgment ]` in both modes). E1: all 15 cases pass, including the malformed-Needs (5), duplicate/Opened (11) and other refusals; E4: real-archive output byte-identical to main's.

**Evidence:** `scripts/questions.sh:955-1004`, `$S/probe-read.out`, `$S/bats-head.txt`, `$S/real-counts-head.txt`

---

## Claim 13: "A summary line under the heading: a tab-separated read shifted it into the empty slug's place, and the entry was counted."

**Location:** `test/scripts/questions-counts.bats:178-179`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fixture's Q-020 (the `entry()` helper puts the answer-line argument right after the Needs line, so it is the summary) and the Q-021 no-summary half; does not establish other empty-field shapes.

`entry()` prints `'### %s · %s\n**Needs:** %s · **Opened:** %s · **Status:** %s\n%s\n\nThe question.\n\n'` (`test/scripts/questions-counts.bats:41-43`), so `live Q-020 'you: judgment' 2026-11-03 OPEN '' 'Q-020 has a summary.'` (`:180`) writes `### Q-020 · ` and a summary line. E2: on main's script the case fails at the status check with the table printed (counted); E1: passes at HEAD, both halves.

**Evidence:** `test/scripts/questions-counts.bats:41-58`, `test/scripts/questions-counts.bats:176-191`, `$S/bats-main-script.txt`, `$S/bats-head.txt`

---

## Claim 14: "A fence that never closes: the answer reader (ANSWER_AWK) reads no entry of the file ("unbalanced"), so Q-001, the first judgment answer in the window, cannot be classed."

**Location:** `test/scripts/questions-counts.bats:194-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fixture order (archive: Q-009 dated 2026-10-25, outside the window and skipped at `:981` before the answer read; then Q-001) and the refusal text; does not establish the other non-keep/drop outputs (Claim 4 covers them statically).

Setup writes Q-009 first, then Q-001 (`'you: judgment' 2026-11-01 merge-a 'Q-001: [1]'`, `test/scripts/questions-counts.bats:23-25`); cmd_counts walks entries in file order and skips out-of-window answers by `[[ "$date" < "$since" || ... ]] && continue` (`scripts/questions.sh:981`) before `r="$(awk -v id="$id" "$FENCE_AWK$ANSWER_AWK" "$ARCHIVE")"` (`:995`). ANSWER_AWK's END prints `unbalanced ` before any entry result when `infence` (`scripts/lib/dev-cycle-read.sh:1223`). E1 test 13 ok, matching `*"questions-archive.md cannot be read for Q-001's answer (unbalanced "*"); nothing counted"*`.

**Evidence:** `test/scripts/questions-counts.bats:193-203`, `scripts/questions.sh:976-1003`, `scripts/lib/dev-cycle-read.sh:1221-1226`, `$S/bats-head.txt`

---

## Claim 15a: Commit 15b761a0 body — "cmd_counts read parse_entries' rows with IFS=$'\t'; a tab is IFS whitespace, so an empty slug field collapsed and the summary shifted into it, and the missing-slug refusal fired only when the summary was empty too. Rows are now read with the unit separator (\037), which is not whitespace. Adds bats cases for the missing-slug refusal (with and without a summary) and the unreadable-answer refusal"

**Location:** `git show 15b761a0` (commit body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the code and test content of 15b761a0 (stat: `scripts/questions.sh`, `test/scripts/questions-counts.bats`); does not cover the comment sentence (Claim 15b).

Same evidence as Claims 2, 12, 13, 14 (paraphrased — no quote available because the commit body restates those claims; the code is quoted there).

**Evidence:** `scripts/questions.sh:960-964`, `test/scripts/questions-counts.bats:176-203`, `$S/bats-head.txt`, `$S/bats-main-script.txt`

---

## Claim 15b: Commit 15b761a0 body — "corrects the archive_dates comment: Opened comes from the cycle's UTC iteration stamp, the answer date from the archiving commit's local date."

**Location:** `git show 15b761a0` (commit body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the Opened half (refuted as a rule, Claim 11b); the answer-date half is Verified (Claim 11a).

The answer-date half matches `--format='@%H %as'` (`scripts/questions.sh:898`). The Opened half is the generalization refuted in Claim 11b: 180 of 186 date-straddling entries carry the local date. The brief's C12 finding (`git show main:docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md`, line 15: "Opened is written from the cycle's UTC iteration stamp") is the source of the wording.

**Evidence:** `scripts/questions.sh:898`, `$S/opened-analysis-all.txt`

---

## Claim 16: Commit 444f5853 — "docs: research doc and FP-209 for the counts missing-slug refusal"

**Location:** `git show 444f5853` (commit subject)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the commit's file list; the content of those files is verdicted in Claims 1-10.

`git show --stat 444f5853`: `docs/failure-patterns.md | 1 +` and the research doc `| 29 +++` (paraphrased — no quote available because the evidence is a git stat listing).

**Evidence:** `docs/failure-patterns.md:351`, `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:1-29`

---

## Claim 17: Commit 4341c2c9 — "style(questions): rewrap the archive_dates comment"

**Location:** `git show 4341c2c9` (commit subject)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the diff of 4341c2c9 only.

The diff moves `Hardened with the lib's HARDEN.` from the end of the `# first parent: ...` line to its own line (`scripts/questions.sh:892-893`), no other change (paraphrased — no quote available because the evidence is a two-line diff hunk, quoted in substance here).

**Evidence:** `scripts/questions.sh:892-893`

---

## Claims Requiring Attention

### Incorrect
- **Claim 11b** (`scripts/questions.sh:888-889`): Opened is not written from the UTC iteration stamp as a rule — 180 of 186 date-straddling entries carry the local date; only Q-227, Q-228, Q-416-Q-419 carry the UTC date. Reword to say some cycle-written entries carried the UTC date (so a one-day disagreement can occur), not that Opened is UTC.
- **Claim 5** (`docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`): same generalization as 11b.
- **Claim 15b** (commit 15b761a0 body): same generalization as 11b (answer-date half correct).
- **Claim 8** (`docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:21`): a literal `\037` in Status or the slug is accepted silently (executed: an entry moved from `real choice` to `merge`); only route/ID shifts hit a refusing regex. Correct the residual note (whether it matters is an S1 scope call).

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:16-17`): the grep's hit list omits FP-199 and FP-208 (both `delimiter-handling`, neither about IFS collapse).

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-p1.md, structured per the code-fact-check skill, with Commit: 4341c2c9 at the top and `**Replication:** k=1 (loop pass, decision 031)` in the header.
- Answered: 20 atomic claims (15 Verified, 1 Mostly accurate, 4 Incorrect), all five brief items covered with execution: the `\037` read on 7 row shapes and the full bats file (15/15), the missing-slug case failing on main's script in a `git archive` copy and passing at HEAD, the unreadable-answer trigger and Q-001, real-archive `counts` output byte-identical to main's, check/index on an empty slug, test count/probe/lint re-runs, commit bodies and FP-209.
- Out of scope: code quality and whether the other subcommands' tab reads (check, index, open, migrate) should change; the brief's own C12 premise beyond noting it as the wording's source.
- Escalate: Claim 11b — the brief's C12 premise ("Opened is written from the cycle's UTC iteration stamp") does not match the history (180 local vs 6 UTC), so the new archive_dates comment, the commit body and the research doc state a rule that is the exception; the old comment's "local" was the majority case. The code change itself (Claim 12) is unaffected.
