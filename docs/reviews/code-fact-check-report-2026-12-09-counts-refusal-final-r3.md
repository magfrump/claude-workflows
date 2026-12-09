Commit: 4cdad66f

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-09-counts-refusal-tests-and-comment`, branch `fix/counts-refusal-tests-and-comment`)
**Scope:** final confirming pass, full branch: `git diff main...HEAD -- scripts test docs/failure-patterns.md docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md`, plus every commit body in `git log main..HEAD` (7 commits) and the brief's acceptance criteria (`git show main:docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md`). The docs/reviews/ files on the branch are earlier passes' artifacts: read for context, not checked.
**Replication:** k=3, replicate 3
**Checked:** 2026-12-09 (executions 19:15Z to 19:21Z UTC)
**Total claims checked:** 27
**Summary:** 23 verified, 2 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

`$S` below is `/tmp/claude-1000/s/725168986789/scratchpad/2026-12-09-counts-refusal-tests-and-comment/fc-final-3`. `<wt>` is the worktree. `$S/maintree` is `git archive main`, and `$S/p1tree` is `git archive 444f5853` (the script before the pass-1 fixes). HEAD's `test/scripts/questions-counts.bats` was copied into both. Probe exit 141 in `$S/probes-head.txt` is `head` closing the pipe after a successful table, not a failure.

I read the hallucination pattern log (`docs/reviews/hallucination-patterns.md`, 33 lines). No claim below matches a logged pattern. The nearest family is test tallies in commits and docs (patterns at lines 28, 30 and 33), and the tallies here check out: see Claim 11.

The two Incorrect verdicts are both in **historical commit bodies** (15b761a0 and 83bf05d8). A later commit body on the branch names and corrects each one. Nothing in the code, the comments, the tests or the research doc at HEAD is Incorrect.

---

## Claim 1: "FP-209 2026-12-09 symptom:tab-separated-read-collapsed-an-empty-slug-field-so-the-summary-shifted-into-it-and-the-missing-slug-refusal-fired-only-when-the-summary-was-empty-too cause:delimiter-handling fix:structural-parse ref:15b761a0"

**Location:** `docs/failure-patterns.md:351`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the symptom text against main's reader, the entry grammar, the vocabulary terms and the ref commit's existence. It does not judge whether `structural-parse` is the best-fitting fix category; that is a classification choice, not a checkable fact.

On main the reader was `while IFS=$'\t' read -r id route opened status slug _; do` (the removed line in the `scripts/questions.sh` diff hunk at :956). Running HEAD's missing-slug case against main's script printed the table with `| real choice | 5 |`, which means Q-020 was counted (`$S/main-bats.txt`, `not ok 12`). The second sub-case (no summary) is refused on main too, as the symptom says. The grammar line is `- **FP-NNN** YYYY-MM-DD symptom:<keywords> cause:<category> fix:<category> ref:<diagnosis-doc-or-commit>` (`docs/failure-patterns.md:19`). `ref:` takes a "Diagnosis log path or fix commit SHA" (`:30`), and `structural-parse` is a listed fix (`:91`). 15b761a0 exists on the branch.

**Evidence:** `docs/failure-patterns.md:19`, `docs/failure-patterns.md:30`, `docs/failure-patterns.md:91`, `docs/failure-patterns.md:351`. Command `cd $S/maintree && timeout 300 bats test/scripts/questions-counts.bats`, cwd `$S/maintree`, exit 1, 2026-12-09T19:15:07Z, output `$S/main-bats.txt`.

---

## Claim 2: "an empty slug let the summary land in `slug`, and the `[[ -n "$slug" ]]` refusal fired only when the summary was empty too. Reproduced: the new bats case fails on main's script (the entry is counted, exit 0)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers main's `cmd_counts` reader on a heading `### Q-020 · ` with a summary line. It does not cover main's other subcommands (see Claim 6).

The main-tree run failed case 12 at `[ "$status" -eq 1 ]` (line 182) and printed the full table, including `| real choice | 5 | 3 | 1 | 1 | 3 |`. The baseline value is 4, so Q-020 was counted as a real choice, with the summary standing in for its slug (`$S/main-bats.txt`). The same case passes at HEAD (`$S/head-bats.txt`, `ok 12`).

**Evidence:** `test/scripts/questions-counts.bats:176-191`, `$S/main-bats.txt`, `$S/head-bats.txt` (same command as Claim 1, plus `cd <wt> && timeout 300 bats test/scripts/questions-counts.bats`, exit 0, 19:15Z).

---

## Claim 3: "Empty route, Opened or Status shift too, but each shift lands in a field whose regex refuses it (malformed Needs line), so only the slug case was silent."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers main's positional tab read of `id route opened status slug` with one empty field among route, Opened and Status. It does not cover combinations of several empty fields; I did not enumerate them.

`parse_entries` sets the summary only when Status is set, `want_summary && status != "" && /[^[:space:]]/ ...` (`scripts/questions.sh:257`), and prints `id, route, opened, status, slug, summary` tab-joined (`:229`). Each case shifts as follows:
- An empty route shifts Opened into `route`, which fails `^($VALID_ROUTES)$`.
- An empty Opened shifts the Status into `opened`, which fails the date regex.
- An empty Status leaves the summary empty, so the slug shifts into `status`. That fails `^(OPEN|ANSWERED)$` unless the slug is literally `OPEN` or `ANSWERED`. In that case `slug` is empty, and the missing-slug refusal fires instead.

Main's refusal test is the same one HEAD carries at `scripts/questions.sh:977-981` (paraphrased — no quote available because the claim is about main's file at a pre-diff position, and the diff leaves those lines unchanged).

**Evidence:** `scripts/questions.sh:229`, `scripts/questions.sh:250-252`, `scripts/questions.sh:257`, `scripts/questions.sh:977-981`

---

## Claim 4: "The unreadable-answer refusal ... fires when ANSWER_AWK prints something other than keep/drop/done/unrecognized ...: `odd`, `unbalanced`, `quoted`, `dup`, `open` or nothing. An unclosed fence at the end of the archive gives `unbalanced N` ... Not a behaviour change, so its case passes on main as well."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:10`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the outputs of ANSWER_AWK's END block and the `case` in `cmd_counts`. It does not cover which inputs produce `odd`, `quoted` or `dup`.

ANSWER_AWK's END block (`scripts/lib/dev-cycle-read.sh`, the block starting at line 1184, END at relative lines 73-77) does this:
```
if (odd) print "odd " odd " " oddwhy
else if (infence) print "unbalanced " fline
else if (qline) print "quoted " qline
else if (count > 1) print "dup"
else if (count) { print (!answered ? "open" : done ? result : "unrecognized"); ...
```
`cmd_counts` handles `keep`, `drop|done` and `unrecognized` and dies on anything else, including an empty result: `*) die "... cannot be read for $id's answer (${r:-no entry}); nothing counted" ;;` (`scripts/questions.sh:1009-1014`). The case passes on main (`$S/main-bats.txt`, `ok 14`) and at HEAD (`ok 14`), and it matches `(unbalanced `.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1184-1262`, `scripts/questions.sh:1007-1014`, `$S/main-bats.txt`, `$S/head-bats.txt`

---

## Claim 5: "the pass-1 fact-check found that true of only 6 of the 186 entries whose adding commit straddled UTC midnight (Q-227, Q-228, Q-416 to Q-419); the other 180 carry the local date. No script writes Opened. ... A deviation from AC3's literal wording"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the first commit adding each `### Q-NNN ` heading to `docs/working/questions.md` on main (399 entries). It does not cover entries first written to another file.

I derived the numbers independently in one `git log --reverse -p` pass, comparing each entry's Opened to its opening commit's author-local date and UTC date. The result was `total=399 straddle=186 utcOpened=6 localOpened=180 other=0`, and the UTC IDs were `Q-227 Q-228 Q-416 Q-417 Q-418 Q-419`. Four entries outside the straddle set (Q-009, Q-011, Q-012, Q-014) carry an Opened earlier than their opening commit; that is neither UTC nor local (`$S/opened-stats.txt`). "No script writes Opened": every script hit for `Opened` is a reader. `scripts/lib/dev-cycle-read.sh:1265-1266` says so itself: "Opened: is written by hand (no script writes it)" (paraphrased — no quote available because this is a claim of absence across `scripts/` and `hooks/`, established by `rg -n Opened`). AC3 of the brief says "Opened comes from the cycle's UTC iteration stamp", so the deviation is real and recorded.

**Evidence:** `$S/qlog.txt`, `$S/opened-stats.txt`, `$S/opened-history.txt`. Command `TZ=UTC git log main --reverse --format='@%H %ai %ad' --date=iso-local -p -U0 -- docs/working/questions.md` piped to awk, cwd `<wt>`, exit 0, ~19:19Z. Also `scripts/lib/dev-cycle-read.sh:1265`.

---

## Claim 6: "Other `IFS=$'\t' read` loops over `parse_entries` exist in `check`, `index`, `open` and `migrate` ... `index` (lines ~541, ~548) builds the anchor from the summary and `open` prints the summary in the slug column."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:12`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every `IFS=$'\t' read` in `scripts/questions.sh` fed by `parse_entries`. It does not establish what each of those readers does wrong on a shift, beyond `index` and `open`.

The list leaves out `archive`. `cmd_archive` reads `while IFS=$'\t' read -r id _ _ status _ _; do` ... `done < <(parse_entries "$LIVE")` (`scripts/questions.sh:595-608`), the same positional tab read, so an empty route or Opened shifts a later field into `status` there too. The rest holds:
- `check` reads at `:434`.
- `index` (`render_index`) reads at `:541` and `:548`.
- `open` reads at `:792`.
- `migrate` reads at `:723` and `:733`.

The precise version: "in `check`, `index`, `archive`, `open` and `migrate`".

**Evidence:** `scripts/questions.sh:434`, `scripts/questions.sh:541`, `scripts/questions.sh:548`, `scripts/questions.sh:595-608`, `scripts/questions.sh:723`, `scripts/questions.sh:733`, `scripts/questions.sh:792`

---

## Claim 7: "Failure-pattern grep: no matches found (grep: `ifs|delimiter-handling|empty-field|field-shift|questions\.sh|ask-counter|missing-slug`; hits were ... FP-080, FP-101, FP-122, FP-144, FP-169, FP-199, FP-208 ...)"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:16-17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the hit list of that case-insensitive grep over main's `docs/failure-patterns.md`. It does not re-judge whether each hit is about IFS collapse.

`git show main:docs/failure-patterns.md | grep -i -E '<pattern>' | grep -o 'FP-[0-9]*'` returned `FP-080 FP-101 FP-122 FP-144 FP-169 FP-199 FP-208`, exactly the list. At HEAD, FP-209 is added.

**Evidence:** `docs/failure-patterns.md:222-351`. Command run in `<wt>`, exit 0, ~19:18Z; the output was shown inline in the session, not captured to a file.

---

## Claim 8: "any `\037` in the parsed rows stops the count, named by the entry's ID ...; one only in the summary is refused too though it shifts nothing, and one in a body line is not read at all. Residual, unchanged from main: a tab typed inside a field still splits it; `check` catches that in the slug, route or Opened, but a tab in Status (`OPEN<TAB>merge-x`) passes `check` and `counts` counts it as a merge ... cheap only under the script's `LC_ALL=C` (3 ms today; quadratic under a UTF-8 locale ...)"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:21`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each sub-claim with a probe at HEAD (and with main's script for "unchanged from main"). It does not establish the exact growth exponent under UTF-8; the measured growth is superlinear, about quadratic or worse.

Results:
- Summary-only `\037`: refused as `Q-002: a \037 byte ...`.
- Body-line `\037`: counted, exit 0.
- Tab in the slug: `check` prints `malformed entry heading`.
- Tab in the route: `invalid route 'you:'`.
- Tab in Opened: `invalid Opened date '2026-11'`.
- Tab in Status, on a fixture built with `init` and `index`: `check` prints `✓ questions: structure valid, indexes current` (rc 0), and `counts` prints `| merge | 1 |` at HEAD and on main.
- Substitution over the repo's real archive (401 rows): `LC_ALL=C ... ms=3`, against `LC_ALL=C.UTF-8 ... ms=1393`.
- Synthetic rows under UTF-8: 725, 1920, 12316 and 64474 ms at 500, 1000, 2000 and 4000 rows. Under C: 2, 7, 26 and 78 ms.

**Evidence:** `$S/probes-head.txt`, `$S/check-probes.txt`, `$S/check-tab-route-opened.txt`, `$S/perf-out.txt`, `$S/tabst2/c1.txt`, `scripts/questions.sh:84`. Commands: `bash $S/probe.txt <qs> $S <label> <entry>`, cwd `$S`, ~19:16Z; `timeout 30 bash <wt>/scripts/questions.sh check`, cwd `$S/tabst2` and `$S/tabroute`/`$S/tabopened`, exit 0 / 1, ~19:17-19:20Z; `LC_ALL=... timeout 120 bash $S/perf2.txt $S/pe.txt <wt>/docs/working/questions-archive.md`, exit 0, ~19:18Z. The real-archive timing was shown inline.

---

## Claim 9: "the separator-byte case (added after review) fails on the pass-1 script (exit 0, counted)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 444f5853's script. On main's script this case also fails, but only at its message assertion, because main already refuses this fixture as a malformed Needs line (see Claim 19).

The `$S/p1tree` run printed `not ok 13` at `[ "$status" -eq 1 ]` with `| merge | 5 | 2 | 2 | 1 | 1 |`; the baseline merge count is 4, so Q-022 was counted as a merge. Exactly three `@test`s were added: the counts file holds 13 tests on main, 15 at 444f5853 and 16 at HEAD (`git show <c>:test/scripts/questions-counts.bats | grep -c '^@test'`).

**Evidence:** `$S/p1-bats.txt`. Command `cd $S/p1tree && timeout 300 bats test/scripts/questions-counts.bats`, exit 1, 19:15Z.

---

## Claim 10: "AC5: the `counts` usage text in scripts/questions.sh names no refusals, and no user-facing doc describes them (skills/dev-cycle/SKILL.md only says to paste the counter's output); nothing to update."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the usage block and `skills/dev-cycle/SKILL.md`. Other hits for `nothing counted` / `questions.sh counts` are under `docs/working/` and `docs/roadmap.md`, which are working docs, not user-facing.

The usage text says: "`counts --since YYYY-MM-DD [--until YYYY-MM-DD]` the weekly digest's ask counter for that window; an entry answered before its Opened date is counted as opened and answered, adds no wait, and is named on stderr and on the "No wait" line" (`scripts/questions.sh:44-48`). That is no refusal. `skills/dev-cycle/SKILL.md:1122` says: "the ask counter: paste the output of `~/.claude/scripts/questions.sh counts --since FIRST --until LAST`".

**Evidence:** `scripts/questions.sh:44-48`, `skills/dev-cycle/SKILL.md:1122`

---

## Claim 11: "`scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats`: 75 ok, 0 not ok at 444f5853; 76 ok, 0 not ok after the pass-1 fixes. `scripts/confine-tests.sh --probe` exit 3, first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." ... `scripts/hermeticity-lint --root .` (exit 0, 139 files ...) ... New missing-slug case run against main's scripts/questions.sh: fails (exit 0, table printed)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:27-29`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 76-test gate at HEAD, the probe and the lint. It covers 75 at 444f5853 by test count (15 + 60 `@test`s), not by re-running the gate there.

At HEAD the gate gave exit 0 with 76 `^ok` and 0 `^not ok`. The test counts by commit are main 13+60, 444f5853 15+60, 83bf05d8 16+60 and HEAD 16+60. The confine probe exited 3 with that exact first line. The lint printed `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.` and exited 0.

**Evidence:** `$S/run-tests.txt` (`cd <wt> && timeout 600 scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats`, exit 0, 2026-12-09T19:17:38Z); `$S/confine.txt` (exit 3, 19:18:48Z); `$S/herm.txt` (exit 0, 19:18:48Z); `$S/main-bats.txt`

---

## Claim 12: "a file it cannot read, a \037 byte (its field separator) in an entry's heading, Needs line or summary, a duplicate ID, a missing slug or a Needs line with a route outside ROUTES, an Opened that is not a date or a Status other than OPEN or ANSWERED stops the count, by ID"

**Location:** `scripts/questions.sh:879-883`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the `\037` clause and the Status clause against the guard at `:970-973` and the reader at `:975-981`. It does not re-test the unchanged duplicate-ID, route and Opened refusals, which the existing bats cases cover (all pass at HEAD).

Both parts are right in mechanism but too broad. They earn the same verdict, so the claim is not split.

**(a) The `\037` clause.** The guard scans the `parse_entries` rows: `if [[ "$entries" == *$'\037'* ]]; then` (`:970`). Those rows carry only the ID and slug from the heading (`id = parts[1]; slug = parts[2]`, `:239-240`), the Needs/Opened/Status fragments of the Needs line (`:250-252`) and the summary truncated to 107 bytes (`:260-261`). A `\037` elsewhere in the heading or the Needs line is not refused. Probes: `### Q-002 · s · extra\037z` was counted, exit 0 (`heading3rd`), and `... · **Status:** OPEN · **X:** a\037b` was counted, exit 0 (`needsother`), in `$S/probes-head.txt`. Neither shifts a read field. The precise version: "a \037 byte in a field counts reads (the heading's ID or slug, the Needs line's route, Opened or Status, or the summary)".

**(b) The Status clause.** It does not hold for a tab inside Status. `OPEN<TAB>merge-x` is counted as a merge, exit 0 (Claim 8). The inline comment at `:966-968` discloses this, and it is the same on main.

**Evidence:** `scripts/questions.sh:239-261`, `scripts/questions.sh:879-883`, `scripts/questions.sh:966-981`, `$S/probes-head.txt`, `$S/tabst2/c1.txt`

---

## Claim 13: "its earliest author date (in the author's own offset, the archiving commit's local date), the older commit on a tie (git log lists newest first). An entry's Opened is usually its opening commit's local date, but the cycle has written some from its UTC iteration stamp instead (Q-416), so the two can disagree by a day (cmd_counts names such an entry rather than counting a negative wait)."

**Location:** `scripts/questions.sh:887-893`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the archive-date derivation, the tie rule, Opened's source over all 399 opening commits, and the negative-wait handling. It does not establish Opened's source for entries opened in other files.

The date is `%as` (author date, author's offset): `--format='@%H %as'` (`:901`). The tie rule is `if (!(id in bd) || d <= bd[id]) { bd[id] = d; bc[id] = c }` (`:905`), so on an equal date the later-listed, older commit wins. In the opening-commit history:
- Q-416: committed `2026-12-02 16:47:15 -0800`, Opened `2026-12-03` (UTC).
- Q-227: committed `2026-10-28 19:26:43 -0700`, Opened `2026-10-29` (UTC).
- Q-439: committed `2026-12-08 19:36:08 -0800`, Opened `2026-12-08` (local).
- Across all straddling commits: 180 local and 6 UTC (Claim 5).

A negative wait is named, not counted: `if (( wait >= 0 )); then ... else nowait="$nowait $id"; echo "  ⚠ ... before its Opened $opened; counted, but its wait is not" >&2` (`:999-1004`). Bats case 6 passes at HEAD.

**Evidence:** `scripts/questions.sh:897-908`, `scripts/questions.sh:994-1004`, `$S/opened-history.txt`, `$S/opened-stats.txt`, `$S/head-bats.txt`

---

## Claim 14: "A tab is IFS whitespace, so read would collapse an empty field (a missing slug) and shift the summary into it; the unit separator (\037) is not whitespace, so an empty field keeps its place."

**Location:** `scripts/questions.sh:961-963`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the empty slug, with and without a summary, at HEAD and on main. It does not establish how other readers of the same rows behave (Claim 6).

`entries="${entries//$'\t'/$'\037'}"` and `while IFS=$'\037' read -r id route opened status slug _; do` (`:974-975`). At HEAD, `### Q-002 · ` with a summary is refused as `Q-002: no slug in its heading; nothing counted` (`emptyslugsum`, `$S/probes-head.txt`). Bats case 12 passes at HEAD and fails on main (Claim 2).

**Evidence:** `scripts/questions.sh:974-981`, `$S/probes-head.txt`, `$S/head-bats.txt`, `$S/main-bats.txt`

---

## Claim 15: "A \037 already in a parsed field would shift the fields after it unseen, so any \037 in the rows stops the count, named by the entry's ID (one in the summary too, though it shifts nothing)." + the refusal text "<ID>: a \\037 byte, counts' field separator, in its heading, Needs line or summary in $file"

**Location:** `scripts/questions.sh:963-966`, `scripts/questions.sh:970-973`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ID extraction `r="${entries%%$'\037'*}"; r="${r##*$'\n'}"; ${r%%$'\t'*}` with the `\037` in the first row, in a later row, in the ID field, in the summary only, and in the archive. It does not establish that the name is a bare ID when the heading itself is malformed: the code prints the row's text up to its first tab, so `### Q-002 x\037y` (no ` · `) is named `Q-002 x`, and `### Q-002 \037 · s` is named `Q-002 ` with a trailing space.

The shift itself was observed on the pass-1 script, which had no guard yet: Status `OPEN\037merge-x` was counted as a merge (Claim 9). Probe results at HEAD (`$S/probes-head.txt`, `$S/firstrow.txt`), each with exit 1:
- First row of the live file: `Q-005: a \037 byte ... in .../firstrow/docs/working/questions.md; nothing counted`.
- A later row: `Q-003: ...`. Q-001 and Q-002 come before it and are clean.
- ID field: `Q-002 : ...`.
- Summary only: `Q-002: ...`.
- Archive, with a clean live file: `Q-001: ... in .../questions-archive.md`.

The `in its heading, Needs line or summary` locator is always true when the refusal fires, because rows contain nothing else. The check runs per file before any row is read, so nothing is counted.

**Evidence:** `scripts/questions.sh:958-975`, `$S/probes-head.txt`, `$S/firstrow.txt`, `$S/p1-bats.txt`. Commands `bash $S/probe.txt <wt>/scripts/questions.sh $S <label> <entry>`, cwd `$S`, ~19:16Z; `timeout 30 bash <wt>/scripts/questions.sh counts --since 2026-11-01`, cwd `$S/firstrow`, exit 1, ~19:20Z.

---

## Claim 16: "Not covered, as on main: a tab inside a field still splits it, and a tab in Status passes `check` too."

**Location:** `scripts/questions.sh:966-968`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a tab in Status (check rc 0; counts counts it as a merge at HEAD and on main) and a tab in the summary (split, harmless, counted). It does not establish every field: a tab in the slug, route or Opened is caught by `check` but still splits in `counts` (Claim 8).

On `$S/tabst2`, `check` printed `✓ questions: structure valid, indexes current` (exit 0). HEAD's `counts` printed `| merge | 1 | 0 | 0 | - | - |`, and main's script printed the same line. `cmd_counts` converts each tab to `\037` (`:974`), so the tab still splits the field.

**Evidence:** `scripts/questions.sh:974`, `$S/tabst2/c1.txt`, `$S/probes-head.txt` (`tabstatus`, `tabsummary`)

---

## Claim 17: "The substitution is cheap only under the LC_ALL=C set above."

**Location:** `scripts/questions.sh:968-969`
**Type:** Performance / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `${entries//$'\t'/$'\037'}` cost under C and C.UTF-8 in this container's bash. It does not cover other bash builds.

`export LC_ALL=C` (`:84`) comes above `cmd_counts`, at script level. On the real archive's rows, the substitution took 3 ms under C and 1393 ms under C.UTF-8 (Claim 8).

**Evidence:** `scripts/questions.sh:84`, `$S/perf-out.txt`

---

## Claim 18: "A summary line under the heading: a tab-separated read shifted it into the empty slug's place, and the entry was counted." / "No summary either: the heading and Needs line alone."

**Location:** `test/scripts/questions-counts.bats:176-191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both sub-cases at HEAD and on main. The no-summary sub-case passes on main as well. That is expected, since it is not the behaviour change, and the case as a whole fails on main through the first sub-case.

The `entry` helper writes `'### %s · %s\n**Needs:** ...\n%s\n\nThe question.\n\n'` (`:37-39`). With an empty slug, the answer-line argument `'Q-020 has a summary.'` becomes the summary. The results were main `not ok 12` (counted) and HEAD `ok 12`.

**Evidence:** `test/scripts/questions-counts.bats:37-39`, `test/scripts/questions-counts.bats:176-191`, `$S/main-bats.txt`, `$S/head-bats.txt`

---

## Claim 19: "A \037 in a Status would split it into status OPEN and slug merge-x, and the entry would count as a merge."

**Location:** `test/scripts/questions-counts.bats:193-205`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `\037`-separator reader without the guard (444f5853) and HEAD. It does not establish a behaviour change from main for this fixture. Main reads with tabs and already refuses it, exit 1: `Q-022: malformed Needs line (route 'you: judgment', Opened '2026-11-03', Status 'OPENmerge-x')`. The case therefore fails on main only at its message assertion (line 201), and it is a regression guard for the new reader, not a main-vs-HEAD behaviour test.

The pass-1 run counted Q-022 as a merge, `| merge | 5 |` (`$S/p1-bats.txt`). The main run failed at line 201, after `status -eq 1` passed (`$S/main-bats.txt`). HEAD passes (`ok 13`).

**Evidence:** `test/scripts/questions-counts.bats:193-205`, `$S/p1-bats.txt`, `$S/main-bats.txt`, `$S/head-bats.txt`

---

## Claim 20: "A fence that never closes: the answer reader (ANSWER_AWK) reads no entry of the file ("unbalanced"), so Q-001, the first judgment answer in the window, cannot be classed."

**Location:** `test/scripts/questions-counts.bats:207-216`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fixture's row order and the refusal text. It does not cover the other non-keep outputs (`odd`, `quoted`, `dup`, `open`, none), which have no case.

The live file is read first; its only answered entry, Q-011, is in the live file and therefore listed as undated (`:990`). In the archive, Q-009 is answered 2026-10-25, outside the window, and skipped at `:991` before ANSWER_AWK runs. Q-001 (2026-11-02, judgment) is the first archive row to reach `awk ... "$FENCE_AWK$ANSWER_AWK"` (`:1007`). The case passes at HEAD and on main.

**Evidence:** `test/scripts/questions-counts.bats:22-26`, `scripts/questions.sh:988-1014`, `$S/head-bats.txt`, `$S/main-bats.txt`

---

## Claim 21a: 15b761a0 body: "cmd_counts read parse_entries' rows with IFS=$'\t'; a tab is IFS whitespace, so an empty slug field collapsed ... Rows are now read with the unit separator (\037), which is not whitespace. Adds bats cases for the missing-slug refusal (with and without a summary) and the unreadable-answer refusal"

**Location:** commit `15b761a0`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism and the two test cases added (13 → 15 `@test`s). It does not cover the archive_dates sentence of the same body (Claim 21b).

See Claims 2, 14, 18 and 20. 15b761a0 changes only `scripts/questions.sh` and `test/scripts/questions-counts.bats` (`git show --stat`).

**Evidence:** `git show --stat 15b761a0`, `$S/main-bats.txt`, `$S/head-bats.txt`

---

## Claim 21b: 15b761a0 body: "corrects the archive_dates comment: Opened comes from the cycle's UTC iteration stamp, the answer date from the archiving commit's local date."

**Location:** commit `15b761a0`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the Opened half. The answer-date half is correct (Claim 13). It does not establish whether the body needs amending: 83bf05d8's body says "This corrects the body of 15b761a0 too."

Among the 186 opening commits that straddled UTC midnight, 180 entries carry the local date and only 6 the UTC date. Opened is usually the opening commit's local date (Claim 5). This is the A1 finding of the earlier passes. It is superseded in the history, not rewritten.

**Evidence:** `$S/opened-stats.txt`, commit `83bf05d8` body

---

## Claim 22: 444f5853 body: "FP-209 records the IFS-whitespace collapse of an empty field."

**Location:** commit `444f5853`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the commit's FP-209 line and research doc. It does not cover the research doc's later edits (83bf05d8, 4cdad66f), which Claims 2-11 check at HEAD.

`git show --stat 444f5853` lists `docs/failure-patterns.md | 1 +` and the research doc (29 lines). The FP line is the one in Claim 1.

**Evidence:** `docs/failure-patterns.md:351`, `git show --stat 444f5853`

---

## Claim 23a: 83bf05d8 body: "A1: ... Opened is usually the archiving commit's local date"

**Location:** commit `83bf05d8`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers this one phrase. 4cdad66f's body names and corrects it: "Opened is usually its opening commit's local date (the body of 83bf05d8 wrongly said the archiving commit's; this corrects it)". The comment at HEAD says the right thing (Claim 13).

Opened is written when the entry is opened, and for 180 of the 186 straddling cases it matches the opening commit's local date (`$S/opened-stats.txt`). The archiving commit is a later commit that only dates the answer (`scripts/questions.sh:897-906`).

**Evidence:** `$S/opened-stats.txt`, `$S/opened-history.txt`, `scripts/questions.sh:887-906`, commit `4cdad66f` body

---

## Claim 23b: 83bf05d8 body, remainder: "the cycle has written some from its UTC iteration stamp (Q-227, Q-228, Q-416 to Q-419) ... This corrects the body of 15b761a0 too. A2: ... (a Status "OPEN\037merge-x" counted as a merge), so such a file now stops the count, with a bats case that fails on the pass-1 script. C1-C3: research doc grep list, tab-in-field residual, LC_ALL=C cost note. Adds the pass-1 review reports and rubric." + Notes

**Location:** commit `83bf05d8`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the state at 83bf05d8. At that commit the refusal was file-level (`die "$file holds a \\037 byte, counts' field separator; nothing counted"`), so "such a file now stops the count" was accurate then. The C2 residual text it added ("`check` refuses that") was later found wrong and fixed in 4cdad66f (A3).

The UTC list matches `$S/opened-stats.txt`. The pass-1 failure is in `$S/p1-bats.txt`. `git show --stat 83bf05d8` lists the four p1 reports, the rubric, the research doc, the script and the bats file. The Notes say AC3's wording is not what the history shows, which is true (Claim 5), and that the `\037` refusal is beyond the brief's list, which is true: the brief's AC1 and AC2 do not mention it.

**Evidence:** `git show 83bf05d8:scripts/questions.sh`, `git show --stat 83bf05d8`, `$S/p1-bats.txt`, `$S/opened-stats.txt`

---

## Claim 24: 4cdad66f body: "A3: the counts comment and research doc said `check` refuses a tab inside a field; a tab in Status passes check and counts too, as on main. Both now say it is not covered ... A4: Opened is usually its opening commit's local date (the body of 83bf05d8 wrongly said the archiving commit's; this corrects it). C5, C6: the \037 refusal now names the entry's ID and says the byte is in its heading, Needs line or summary (the fields counts reads); the header's refusal list says the same. Adds the pass-2 review reports." + Notes "the tab-in-Status miscount is pre-existing ... (other subcommands read the same rows the same way)."

**Location:** commit `4cdad66f`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each statement against 83bf05d8's text, HEAD's text and probes. "the fields counts reads" is accurate as a gloss of the parenthesis. The header still names whole lines rather than fields (Claim 12a).

At 83bf05d8 the comment said "(a tab inside a field still splits it, as before; `check` refuses that)", and the research doc said "`check` refuses those shapes". Both are now replaced (`scripts/questions.sh:966-968`; research doc :21). The tab in Status passes `check` and is miscounted on main too (Claim 16). The other readers are listed in Claim 6. The ID naming is Claim 15. `git show --stat 4cdad66f` lists the four p2 reports.

**Evidence:** `git show 83bf05d8:scripts/questions.sh`, `git show 83bf05d8:docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md`, `scripts/questions.sh:879-883`, `scripts/questions.sh:961-973`, `$S/tabst2/c1.txt`

---

## Claim 25: The brief's acceptance criteria vs what the branch delivers (AC1-AC5; AC6 and the status line are merge-time)

**Location:** `main:docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers AC1-AC5 against HEAD. It does not cover AC6 (review loop outcome) or the brief's `Status: open → done` flip, which happen in the merging change and are not on the branch. AC3 is met in intent with a recorded wording deviation.

- **AC1:** an empty slug is refused by ID with or without a summary (Claims 14 and 18). The other 13 pre-existing cases pass unchanged at HEAD. The one deliberate extra is the `\037` refusal, beyond AC1 and recorded in 83bf05d8's Notes.
- **AC2:** both named cases exist and assert the ID. The behaviour-change case fails on main.
- **AC3:** deviation recorded (Claims 5 and 13).
- **AC4:** run (Claim 11).
- **AC5:** Claim 10.

**Evidence:** `$S/head-bats.txt`, `$S/main-bats.txt`, `$S/run-tests.txt`, `$S/confine.txt`, `$S/herm.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 21b** (commit `15b761a0`): the body says Opened comes from the cycle's UTC iteration stamp. 180 of 186 straddling entries carry the local date. Already corrected by 83bf05d8's body; no code impact.
- **Claim 23a** (commit `83bf05d8`): the body says Opened is "usually the archiving commit's local date". It is the opening commit's. Already corrected by 4cdad66f's body; no code impact.

### Stale
- None.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:12`): the list of other tab-reading subcommands leaves out `archive` (`scripts/questions.sh:595`).
- **Claim 12** (`scripts/questions.sh:879-883`): "a \037 byte in an entry's heading, Needs line or summary" is broader than the guard. A `\037` in a heading part after the slug, or in a Needs-line fragment other than Needs/Opened/Status, is not refused (probes `heading3rd` and `needsother`, exit 0). It also shifts nothing. The header's "a Status other than OPEN or ANSWERED stops the count" has the tab-in-Status exception, which the inline comment discloses. Say "in a field counts reads".

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to the output path given at the end of this prompt, structured per the code-fact-check skill, with Commit: 4cdad66f at the top.
- Answered: yes. All five brief items were checked with execution: bats at HEAD, main and 444f5853; ID-extraction probes (first row, later row, ID field, summary-only, archive); tab probes against `check` and `counts`; the Opened history over all 399 opening commits; run-tests 76 ok; the confine probe; the lint.
- Out of scope: the docs/reviews/ artifacts on the branch (context only); AC6 and the brief's status flip (merge-time).
- Escalate: nothing blocking. Two optional for-author tightenings: Claim 12 (the header's `\037` locator is broader than the guard) and Claim 6 (the research doc omits `archive` from the other tab readers). Both Incorrect verdicts are in commit bodies that later bodies on the branch already correct.
- Decisions I made: I verdicted the superseded commit bodies (15b761a0, 83bf05d8) Incorrect on their own text rather than Verified-as-corrected, with the correction named in each Scope. I verdicted the `\037` bats case Verified even though on main it fails only at the message assertion (main already refused that fixture), and recorded that in its Scope instead of treating it as an AC2 miss, since AC2 says "where it is a behaviour change".
