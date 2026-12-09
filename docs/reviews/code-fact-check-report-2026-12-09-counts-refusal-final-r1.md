Commit: 4cdad66f

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-09-counts-refusal-tests-and-comment`, branch `fix/counts-refusal-tests-and-comment`)
**Scope:** `git diff main...HEAD -- scripts test docs/failure-patterns.md docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md` plus every commit message in `git log main..HEAD` (7 commits, 15b761a0..4cdad66f), and the brief's acceptance criteria (`git show main:docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md`). Final confirming pass, replicate r1 of k=3. docs/reviews/ artifacts read for context only.
**Checked:** 2026-12-09
**Total claims checked:** 25
**Summary:** 21 verified, 2 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Execution provenance (all runs 2026-12-09, between 19:15Z and 19:20Z; every process under `timeout`, all exited before this report; no background processes). Scratch dir, referred to below as `$S`: `/tmp/claude-1000/s/725168986789/scratchpad/2026-12-09-counts-refusal-tests-and-comment/fc-final-1/`.

| Run | Command | cwd | Exit | Output |
|---|---|---|---|---|
| E1 | `timeout 300 bats test/scripts/questions-counts.bats` | worktree (HEAD 4cdad66f) | 0 (16 ok) | `$S/head-bats.txt` |
| E2 | `git archive main \| tar -x -C $S/tree-main`, copy HEAD's `test/scripts/questions-counts.bats` in, `timeout 300 bats test/scripts/questions-counts.bats` | `$S/tree-main` | 1 (tests 12, 13 not ok; 14 ok) | `$S/bats-main.txt` |
| E3 | same as E2 for `444f5853` (the pre-review, "pass-1" script) | `$S/tree-444f5853` | 1 (test 13 not ok only) | `$S/bats-444f5853.txt` |
| E4 | `timeout 580 scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats` | worktree | 0 (76 ok, 0 not ok) | `$S/run-tests.txt` |
| E5 | `timeout 60 scripts/confine-tests.sh --probe` | worktree | 3 | `$S/confine-probe.txt` |
| E6 | `timeout 120 scripts/hermeticity-lint --root .` | worktree | 0 | `$S/hermeticity.txt` |
| E7 | `timeout 300 bash $S/probe.sh` (HEAD `counts`/`check` on fixtures A-K; then the per-fixture reruns for D-I) | `$S` | 0 | `$S/probe-out.txt`, `$S/counts-{D,E,F,G,H,I}.txt` |
| E8 | fixture `$S/fx-H2` made with HEAD `questions.sh init`, a tab in Status appended, `index`, `check` | `$S/fx-H2` | check 0 | `$S/check-H2.txt`, `$S/fx-H2-questions.txt` |
| E9 | main's `counts` on fixture H (tab in Status) | `$S/fx-H` | 0 | `$S/counts-H-main.txt` |
| E10 | `timeout 120 bash $S/probe-main.sh` (main's `counts`, empty route / Opened / Status) | `$S` | 0 | `$S/probe-main-out.txt` |
| E11 | `bash $S/rows.sh` (HEAD's `parse_entries` on the repo's archive), then `LC_ALL=C` and `LC_ALL=C.UTF-8 bash $S/perf.sh` on 1x and 2x rows | `$S` | 0 | `$S/perf-out.txt` |
| E12 | `timeout 300 python3 -I $S/opened.py <worktree>` (Opened vs the adding commit's local and UTC author date, all entries ever added to `docs/working/questions.md` on main) | `$S` | 0 | `$S/opened-out.txt` |
| E13 | `timeout 30 bash $S/rewrap.sh` (word sequence of `scripts/questions.sh` before/after each style commit) | worktree | 0 | `$S/rewrap-out.txt` |

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 8 patterns) read first. Two patterns concern commit-message counts (`"All 85 tests…"`, `"the fast suite (2481 ok…)"`); the research doc's 75/76 tallies were checked against them (Claim 11) and do not match the pattern. No other claim resembles a logged pattern.

---

## Claim 1: "FP-209 2026-12-09 symptom:tab-separated-read-collapsed-an-empty-slug-field-so-the-summary-shifted-into-it-and-the-missing-slug-refusal-fired-only-when-the-summary-was-empty-too cause:delimiter-handling fix:structural-parse ref:15b761a0"

**Location:** `docs/failure-patterns.md:351`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the symptom (main's `counts` counts an empty-slug entry that has a summary, exit 0), that `delimiter-handling` and `structural-parse` are tags in the file's tables, and that `ref:15b761a0` is a commit on the branch the grammar allows; does not establish that 15b761a0 survives a squash merge (a squash would orphan the ref).

Main's loop was `while IFS=$'\t' read -r id route opened status slug _; do` (diff `-` line at `scripts/questions.sh` hunk `@@ -953,7`). E2 shows HEAD's missing-slug case failing on main's script at the status assertion with the table printed: `not ok 12 … (in test file test/scripts/questions-counts.bats, line 182)` followed by `| merge | 4 | 2 | 2 | 1 | 1 |`. The grammar line reads `ref:<diagnosis-doc-or-commit>` (`docs/failure-patterns.md:19`), the tag tables list `` `delimiter-handling` `` (`docs/failure-patterns.md:76`) and `` `structural-parse` `` (`docs/failure-patterns.md:91`), and `git cat-file -t 15b761a0` prints `commit`.

**Evidence:** `docs/failure-patterns.md:19`, `docs/failure-patterns.md:76`, `docs/failure-patterns.md:91`, `docs/failure-patterns.md:351`, `$S/bats-main.txt` (E2)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "A tab is IFS whitespace, so consecutive tabs collapse: an empty slug let the summary land in `slug`, and the `[[ -n "$slug" ]]` refusal fired only when the summary was empty too. Reproduced: the new bats case fails on main's script (the entry is counted, exit 0)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's behaviour on an empty slug with and without a summary; does not establish behaviour of other subcommands (Claim 6).

`parse_entries` prints `printf "%s\t%s\t%s\t%s\t%s\t%s\n", id, route, opened, status, slug, summary` (`scripts/questions.sh:229`), so an empty slug yields two adjacent tabs. E2: main fails the first half of test 12 at `[ "$status" -eq 1 ]` (line 182) with the counter's table printed (exit 0, entry counted under `real choice`: `| real choice | 5 | 3 |…` vs 4 at HEAD's fixture). The no-summary half is only reached after the first half passes; HEAD passes both halves (E1 test 12 ok).

**Evidence:** `scripts/questions.sh:229`, `test/scripts/questions-counts.bats:176-191`, `$S/bats-main.txt` (E2), `$S/head-bats.txt` (E1)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "Empty route, Opened or Status shift too, but each shift lands in a field whose regex refuses it (malformed Needs line), so only the slug case was silent."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's script on an entry with each of route, Opened, Status empty (slug `merge-x`, a summary present); does not establish behaviour when two fields are empty at once.

E10 output: empty route → `Q-030: malformed Needs line (route '2026-11-03', Opened 'OPEN', Status 'merge-x')`; empty Opened → `(route 'you: judgment', Opened 'OPEN', Status 'merge-x')`; empty Status → `(route 'you: judgment', Opened '2026-11-03', Status 'merge-x')`; each exit 1, `nothing counted`.

**Evidence:** `scripts/questions.sh:977-980`, `$S/probe-main-out.txt` (E10)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "The unreadable-answer refusal … fires when ANSWER_AWK prints something other than keep/drop/done/unrecognized for an answered judgment entry: `odd`, `unbalanced`, `quoted`, `dup`, `open` or nothing. An unclosed fence at the end of the archive gives `unbalanced N`; that is the test's trigger. Not a behaviour change, so its case passes on main as well."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ANSWER_AWK's END outputs and OPTION_AWK's return set, the `case` in `cmd_counts`, and the test's pass on main; does not establish every input that yields each output.

ANSWER_AWK's END block:

```awk
# scripts/lib/dev-cycle-read.sh:1221-1226
END {
  if (odd) print "odd " odd " " oddwhy
  else if (infence) print "unbalanced " fline
  else if (qline) print "quoted " qline
  else if (count > 1) print "dup"
  else if (count) { print (!answered ? "open" : done ? result : "unrecognized"); print head; print opened }
}'
```

`option()` returns only `keep`, `drop`, `done` or `unrecognized` (paraphrased — no quote available because the eight `return` lines are spread over `scripts/lib/dev-cycle-read.sh:1170-1180`; grep of `return` in OPTION_AWK lists exactly those four values). `count == 0` prints nothing. `cmd_counts` takes the first line and dies on anything else: `*) die "$(basename -- "$ARCHIVE") cannot be read for $id's answer (${r:-no entry}); nothing counted" ;;` (`scripts/questions.sh:1013`). E2 shows `ok 14 counts refuses an archive whose answers it cannot read, naming the entry` on main.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1167-1226`, `scripts/questions.sh:1007-1014`, `$S/bats-main.txt` (E2)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "the pass-1 fact-check found that true of only 6 of the 186 entries whose adding commit straddled UTC midnight (Q-227, Q-228, Q-416 to Q-419); the other 180 carry the local date. No script writes Opened. … A deviation from AC3's literal wording, recorded here and in the marker."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every Q heading ever added to `docs/working/questions.md` on main (first-parent diffs, oldest add), compared to its adding commit's author date in local offset and in UTC, plus a grep of `scripts/` and `hooks/` for a writer of `**Opened:**`; does not establish entries opened outside that file, and the "marker" (a build-loop handoff note) was not read.

E12 output: `entries with first add: 399`, `straddling UTC midnight: 186`, `Opened == UTC date: 6 ['Q-227', 'Q-228', 'Q-416', 'Q-417', 'Q-418', 'Q-419']`, `Opened == local date: 180`, `neither: 0`. Samples: `Q-416 ('2617b060', '2026-12-02', '2026-12-03', '2026-12-03')` (Opened = UTC), `Q-227 ('907d762b', '2026-10-28', '2026-10-29', '2026-10-29')` (Opened = UTC), `Q-439 ('b58e38e0', '2026-12-08', '2026-12-09', '2026-12-08')` (Opened = local). Of the 213 non-straddling entries, 209 have Opened equal to the adding commit's date. `grep -rn 'Opened:\*\*' scripts/ hooks/` filtered to non-matching/non-parsing uses returned nothing (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `scripts/questions.sh:887-895`, `$S/opened-out.txt` (E12), `$S/opened.py`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "Other `IFS=$'\t' read` loops over `parse_entries` exist in `check`, `index`, `open` and `migrate` … `check` still catches an empty slug through its heading regex …; `index` (lines ~541, ~548) builds the anchor from the summary and `open` prints the summary in the slug column."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:12`
**Type:** Architectural / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the loops named, the index/open field positions and `check`'s empty-slug refusal; does not establish the full set of affected readers, which the list understates.

The four named loops exist: `check` (`scripts/questions.sh:434`), `index`/`render_index` (`:541`, `:548`), `migrate` (`:723`, `:733`), `open` (`:792`: `| while IFS=$'\t' read -r id route _ _ slug _; do` then `printf '%s  %-16s  %s\n' "$id" "$route" "$slug"`). `render_index` builds the anchor from the slug position: `printf '| [%s](#%s--%s) | %s | %s | %s |\n' "$id" "${id,,}" "$slug" …` (`:542-543`), so a collapsed empty slug puts the summary there. `check`'s heading regex `^\#\#\#\ Q-[0-9]{3}\ ·\ [a-z0-9-]+$` (`:428`) refused fixture J: `questions.md: malformed entry heading: ### Q-029 · ` (E7). Omitted: `cmd_archive` also reads `parse_entries` rows with a tab IFS — `while IFS=$'\t' read -r id _ _ status _ _; do` … `done < <(parse_entries "$LIVE")` (`:595-608`). It reads only ID and Status, so an empty slug does not reach it; an empty route or Opened would shift Status there. The precise list is `check`, `index`, `open`, `migrate` and `archive`.

**Evidence:** `scripts/questions.sh:428`, `scripts/questions.sh:434`, `scripts/questions.sh:541-549`, `scripts/questions.sh:595-608`, `scripts/questions.sh:723`, `scripts/questions.sh:733`, `scripts/questions.sh:785-797`, `$S/probe-out.txt` (E7)
**Legibility-target:** for-author

---

## Claim 7: "Failure-pattern grep: no matches found (grep: `ifs|delimiter-handling|empty-field|field-shift|questions\.sh|ask-counter|missing-slug`; hits were other delimiter bugs, FP-080, FP-101, FP-122, FP-144, FP-169, FP-199, FP-208, none about IFS-whitespace collapse …)"

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:16-17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hit list of a case-insensitive run of that grep over `docs/failure-patterns.md` at HEAD (excluding the new FP-209 and the tag-table row); does not establish the case sensitivity the author used (a case-sensitive run would differ only if a hit relied on `IFS` capitals).

`grep -inE 'ifs|delimiter-handling|…'` returned FP-080, FP-101, FP-122, FP-144, FP-169, FP-199, FP-208, FP-209 and the tag-table line 76 (paraphrased — no quote available because the output is a list of entry IDs taken from a grep run in this session). Minus FP-209 (added by the branch), the list matches. The "no matches found" lead-in is the template phrase; the parenthesis states the hits and why none applies.

**Evidence:** `docs/failure-patterns.md:76`, `docs/failure-patterns.md:222-351`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "any `\037` in the parsed rows stops the count, named by the entry's ID …; one only in the summary is refused too though it shifts nothing, and one in a body line is not read at all. Residual, unchanged from main: a tab typed inside a field still splits it; `check` catches that in the slug, route or Opened, but a tab in Status (`OPEN<TAB>merge-x`) passes `check` and `counts` counts it as a merge (pass-2 review). … The substitution is cheap only under the script's `LC_ALL=C` (3 ms today; quadratic under a UTF-8 locale …)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:21`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each sub-assertion on HEAD fixtures and the timing on the repo's current archive rows; does not establish `check`'s handling of a tab in route or Opened by execution (static only: those fail its route/date checks), and "3 ms" is machine-dependent (measured 5 ms here).

E7: a `\037` only in the summary (`Sum\037mary.`, fixture B) → `Q-021: a \037 byte, counts' field separator, … nothing counted`, exit 1; one in a body line (fixture G) → exit 0, counted normally. E8: a Status `OPEN<TAB>merge-x` with a current index → `check` prints `✓ questions: structure valid, indexes current`, exit 0 (control `OPENX` → `✗ Q-027: invalid status 'OPENX'`); E7 fixture H: HEAD counts it (`| merge | 2 |…`, exit 0), and E9: main does the same (`| merge | 2 |…`, exit 0), so "unchanged from main" holds. E7 fixture I: a tab in the slug → `check` reports `malformed entry heading: ### Q-028 · sl^Iug`. E11: `LC_ALL=C` substitution on 62,211 bytes of rows: 5 ms; `LC_ALL=C.UTF-8`: 1,236 ms; at 2x size 13 ms vs 4,502 ms (3.6x for 2x input, consistent with quadratic). `export LC_ALL=C` is at `scripts/questions.sh:84`.

**Evidence:** `scripts/questions.sh:84`, `scripts/questions.sh:970-975`, `$S/probe-out.txt`, `$S/counts-G.txt`, `$S/counts-H.txt` (E7), `$S/check-H2.txt` (E8), `$S/counts-H-main.txt` (E9), `$S/perf-out.txt` (E11)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "Tests: three `@test`s next to the other refusal cases; the missing-slug case covers both with and without a summary, and the separator-byte case (added after review) fails on the pass-1 script (exit 0, counted)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three new cases at `test/scripts/questions-counts.bats:176`, `:193`, `:205` and the separator case on 444f5853's script; does not establish anything about main's script for the separator case (see Claim 16).

E3 (444f5853 script, HEAD tests): `not ok 13 counts refuses a file holding its field separator byte …` failing at `[ "$status" -eq 1 ]` (line 199) with the table printed and `| merge | 5 |…` (exit 0, counted as a merge); tests 12 and 14 pass there.

**Evidence:** `test/scripts/questions-counts.bats:176-215`, `$S/bats-444f5853.txt` (E3)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "AC5: the `counts` usage text in scripts/questions.sh names no refusals, and no user-facing doc describes them (skills/dev-cycle/SKILL.md only says to paste the counter's output); nothing to update."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the usage block and a repo-wide grep of `.md` files for `nothing counted` / `questions.sh counts` outside docs/reviews, docs/working and archive; does not establish non-Markdown docs.

Usage text:

```
# scripts/questions.sh:44-48
#   ~/.claude/scripts/questions.sh counts --since YYYY-MM-DD [--until YYYY-MM-DD]
#                                             the weekly digest's ask counter for that window; an entry
#                                             answered before its Opened date is counted as opened and
#                                             answered, adds no wait, and is named on stderr and on
#                                             the "No wait" line
```

That names no refusal. `skills/dev-cycle/SKILL.md:1122`: `- the ask counter: paste the output of \`~/.claude/scripts/questions.sh counts --since FIRST --until LAST\`,`. The other grep hits are `docs/roadmap.md` (work-item entries, not a description of the refusals) and files under `runs/` (old review-arm artifacts) (paraphrased — no quote available because the claim covers absence of a description across many files).

**Evidence:** `scripts/questions.sh:44-48`, `skills/dev-cycle/SKILL.md:1122`, `docs/roadmap.md:52`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "`scripts/run-tests.sh test/scripts/questions-counts.bats test/questions-doc.bats`: 75 ok, 0 not ok at 444f5853; 76 ok, 0 not ok after the pass-1 fixes. `scripts/confine-tests.sh --probe` exit 3, first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." … `scripts/hermeticity-lint --root .` (exit 0, 139 files, no unstubbed network spawns) … New missing-slug case run against main's scripts/questions.sh: fails (exit 0, table printed)."

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:27-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the HEAD run (76 ok), the probe and lint at HEAD, and main's failure on the missing-slug case; the 75 at 444f5853 is established by arithmetic (HEAD's 76 minus the one separator case added after 444f5853; `test/questions-doc.bats` is not in the branch diff), not by a run of the 444f5853 tree with its own test file.

E4: exit 0, 76 `^ok` lines, 0 `^not ok`. E5: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` E6: exit 0, `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.` E2 covers the last sentence (Claim 2). Checked against the logged pattern "fast suite (2481 ok…)" (counting `^ok` over the wrong set): here the count is over the two named files only, and matches.

**Evidence:** `$S/run-tests.txt` (E4), `$S/confine-probe.txt` (E5), `$S/hermeticity.txt` (E6), `$S/bats-main.txt` (E2)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "a file it cannot read, a \037 byte (its field separator) in an entry's heading, Needs line or summary, a duplicate ID, a missing slug or a Needs line with a route outside ROUTES, an Opened that is not a date or a Status other than OPEN or ANSWERED stops the count, by ID"

**Location:** `scripts/questions.sh:879-883`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which `\037` placements stop the count and the "by ID" naming; does not establish the pre-existing clauses beyond the code read at `:977-982` and the tests that exercise them (E1 tests 5, 10, 11, 12).

A `\037` stops the count only where `parse_entries` emits it: the ID or slug part of the heading (`id = parts[1]`, `slug = parts[2]`, `scripts/questions.sh:239-240`), the Needs/Opened/Status values (`:249-253`), and the first 107 bytes of the summary (`:257-261`). E7 fixtures in other parts of those same lines were counted, exit 0, no refusal: a third heading part `### Q-023 · slug · ext\037ra` (D), an extra Needs-line field `· **Note:** x\037y` (E), and a summary byte past 110 characters (F). None of these shifts a field, so no count is wrong. The inline comment says the precise version ("any \037 in the rows", `:965`). The precise header wording: "a \037 byte in the parsed fields of an entry (its ID, slug, route, Opened, Status or summary)". Separately, the list's "by ID" does not cover its first item: an unreadable file is named by path (`die "cannot read $file; nothing counted"`, `:960`), as on main.

**Evidence:** `scripts/questions.sh:229-261`, `scripts/questions.sh:879-885`, `scripts/questions.sh:960-982`, `$S/counts-D.txt`, `$S/counts-E.txt`, `$S/counts-F.txt` (E7)
**Legibility-target:** for-author

---

## Claim 13: "archive_dates: … its earliest author date (in the author's own offset, the archiving commit's local date), the older commit on a tie (git log lists newest first). An entry's Opened is usually its opening commit's local date, but the cycle has written some from its UTC iteration stamp instead (Q-416), so the two can disagree by a day (cmd_counts names such an entry rather than counting a negative wait)."

**Location:** `scripts/questions.sh:887-895`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `%as`, the tie rule, Opened's source over the full history (Claim 5) and the negative-wait path; does not establish how future entries' Opened will be written (no script writes it).

`--format='@%H %as'` (`:901`) is the author date in the author's own offset. The awk keeps `if (!(id in bd) || d <= bd[id]) { bd[id] = d; bc[id] = c }` (`:905`) over newest-first input, so the last (oldest) commit wins a tie. E12: Q-416's opening commit 2617b060 has local date 2026-12-02 and UTC 2026-12-03, and Opened 2026-12-03; 180 of 186 straddling entries and 209 of 213 others carry the local date. Negative wait: `if (( wait >= 0 )); then waits[$class]=… else nowait="$nowait $id"; echo "  ⚠ questions.sh: $id: answered $date, before its Opened $opened; counted, but its wait is not" >&2` (`:999-1004`); E1 test 6 passes.

**Evidence:** `scripts/questions.sh:897-908`, `scripts/questions.sh:994-1004`, `$S/opened-out.txt` (E12), `$S/head-bats.txt` (E1)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "the unit separator (\037) is not whitespace, so an empty field keeps its place. A \037 already in a parsed field would shift the fields after it unseen, so any \037 in the rows stops the count, named by the entry's ID (one in the summary too, though it shifts nothing). Not covered, as on main: a tab inside a field still splits it, and a tab in Status passes `check` too. The substitution is cheap only under the LC_ALL=C set above." (with the code `r="${entries%%$'\037'*}"; r="${r##*$'\n'}"; die "${r%%$'\t'*}: …"`)

**Location:** `scripts/questions.sh:961-975`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment's every clause and the ID extraction with the `\037` in the first row, a later row, the ID field, the slug, the summary and the archive file; does not establish the header comment's location list (Claim 12) and the ID-field case names the ID with a trailing space.

```bash
# scripts/questions.sh:970-975
        if [[ "$entries" == *$'\037'* ]]; then
            r="${entries%%$'\037'*}"; r="${r##*$'\n'}"
            die "${r%%$'\t'*}: a \\037 byte, counts' field separator, in its heading, Needs line or summary in $file; nothing counted"
        fi
        entries="${entries//$'\t'/$'\037'}"
        while IFS=$'\037' read -r id route opened status slug _; do
```

(excerpt ends :975; enclosing loop continues to :1015 and `cmd_counts` to :1038 — read.) The check runs on the raw `parse_entries` rows, before the tab swap, so a pre-existing `\037` is the only one found. E7: first row (slug `sl\037ug`, fixture A) → `Q-020: a \037 byte …`; later row, summary only (B) → `Q-021: …`; ID field (`### Q-022 \037x · slug`, C) → `Q-022 : …` (`parse_entries` keeps `Q-022 ` as the ID up to the first ` · `; the heading regex `/^### Q-[0-9]+ /` at `:234` forbids a `\037` directly after the digits); archive summary (K) → `Q-030: … in …/questions-archive.md`; all exit 1. Empty field: E1 test 12. Tab splits a field: fixture I counted with slug `sl`. Tab in Status passes `check`: E8. As on main: E9. LC_ALL=C: `:84`, timing in Claim 8.

**Evidence:** `scripts/questions.sh:84`, `scripts/questions.sh:223-278`, `scripts/questions.sh:957-1016`, `$S/probe-out.txt` (E7), `$S/check-H2.txt` (E8), `$S/counts-H-main.txt` (E9), `$S/perf-out.txt` (E11), `$S/head-bats.txt` (E1)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "A summary line under the heading: a tab-separated read shifted it into the empty slug's place, and the entry was counted."

**Location:** `test/scripts/questions-counts.bats:178-179`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case on main and HEAD; does not establish other fields' shifts (Claim 3).

E2: on main the case fails at line 182 (`[ "$status" -eq 1 ]`) with the table printed. E1: passes at HEAD, both halves asserting `Q-020: no slug in its heading; nothing counted` and `Q-021: …` (`:183`, `:189`).

**Evidence:** `test/scripts/questions-counts.bats:176-191`, `$S/bats-main.txt` (E2), `$S/head-bats.txt` (E1)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "A \037 in a Status would split it into status OPEN and slug merge-x, and the entry would count as a merge."

**Location:** `test/scripts/questions-counts.bats:194-195`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `\037`-separated reader without the guard (444f5853's script); does not establish that main miscounted this input: main already refused it, so the case is a regression test for a hazard the branch's own separator swap introduced.

E3 (444f5853): exit 0, `| merge | 5 |…`, i.e. counted as a merge. E2 (main): the case also fails, but because main refuses with a different message — `Q-022: malformed Needs line (route 'you: judgment', Opened '2026-11-03', Status 'OPEN\037merge-x'); nothing counted` (exit 1). E1: passes at HEAD.

**Evidence:** `test/scripts/questions-counts.bats:193-203`, `$S/bats-444f5853.txt` (E3), `$S/bats-main.txt` (E2), `$S/head-bats.txt` (E1)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "A fence that never closes: the answer reader (ANSWER_AWK) reads no entry of the file ("unbalanced"), so Q-001, the first judgment answer in the window, cannot be classed."

**Location:** `test/scripts/questions-counts.bats:206-208`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the trigger and the named entry on HEAD and main; does not establish the other non-class outputs (Claim 4).

`else if (infence) print "unbalanced " fline` (`scripts/lib/dev-cycle-read.sh:1223`). The setup's archive commits Q-001 (judgment, archived 2026-11-02) first among judgment answers dated in `--since 2026-11-01`; Q-009 is dated 2026-10-25, before the window (`test/scripts/questions-counts.bats:23-25`). The case asserts `questions-archive.md cannot be read for Q-001's answer (unbalanced …); nothing counted` (`:211`) and passes on HEAD (E1) and main (E2).

**Evidence:** `test/scripts/questions-counts.bats:23-25`, `test/scripts/questions-counts.bats:205-215`, `scripts/lib/dev-cycle-read.sh:1221-1226`, `$S/head-bats.txt` (E1), `$S/bats-main.txt` (E2)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18a: "Rows are now read with the unit separator (\037), which is not whitespace. Adds bats cases for the missing-slug refusal (with and without a summary) and the unreadable-answer refusal"

**Location:** commit 15b761a0 (body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's own diff; does not establish the later guard (83bf05d8).

`git show 15b761a0 -- scripts/questions.sh` adds `entries="${entries//$'\t'/$'\037'}"` and `while IFS=$'\037' read -r …`; its test diff adds `@test "counts refuses an entry with no slug by its ID, whether or not it has a summary"` and `@test "counts refuses an archive whose answers it cannot read, naming the entry"`.

**Evidence:** `scripts/questions.sh:974-975`, `test/scripts/questions-counts.bats:176`, `test/scripts/questions-counts.bats:205`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18b: "corrects the archive_dates comment: Opened comes from the cycle's UTC iteration stamp, the answer date from the archiving commit's local date."

**Location:** commit 15b761a0 (body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the factual claim about Opened's source; does not affect the current comment, which 83bf05d8 and 4cdad66f rewrote, and 83bf05d8's body says it corrects this one.

E12: only 6 of 186 straddling entries carry the UTC date; 180 carry the local date (Claim 5). The comment this commit added said `An entry's Opened is written from the cycle's UTC iteration stamp instead` (from `git show 15b761a0 -- scripts/questions.sh`). 83bf05d8's body: "the archive_dates comment stated the exception as the rule … This corrects the body of 15b761a0 too." The correction is in history; a commit body cannot be edited without a rewrite.

**Evidence:** `scripts/questions.sh:887-895`, `$S/opened-out.txt` (E12)
**Legibility-target:** for-author

---

## Claim 19: "Notes: FP-209 records the IFS-whitespace collapse of an empty field."

**Location:** commit 444f5853 (body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that commit's two files; does not re-verify FP-209 (Claim 1).

`git show 444f5853 --stat`: `docs/failure-patterns.md | 1 +` and the research doc; the FP line is Claim 1's.

**Evidence:** `docs/failure-patterns.md:351`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20a: "Opened is usually the archiving commit's local date; the cycle has written some from its UTC iteration stamp"

**Location:** commit 83bf05d8 (body, A1)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "archiving commit" clause; the UTC-stamp clause is right (Claim 20b), and 4cdad66f's body says it corrects this.

Opened matches the date of the commit that opened the entry in `docs/working/questions.md`, not the commit that archived it (E12 compares against the adding commit to the live file: 180/186 and 209/213 match it). The comment 83bf05d8 wrote (`An entry's Opened is usually that same local date`, i.e. the archiving commit's) was rewritten in 4cdad66f to `usually its opening commit's local date` (`scripts/questions.sh:890`). 4cdad66f's body: "A4: Opened is usually its opening commit's local date (the body of 83bf05d8 wrongly said the archiving commit's; this corrects it)."

**Evidence:** `scripts/questions.sh:890`, `$S/opened-out.txt` (E12)
**Legibility-target:** for-author

---

## Claim 20b: "(Q-227, Q-228, Q-416 to Q-419) … This corrects the body of 15b761a0 too. A2: a \037 byte already in a questions file would shift counts' fields unseen (a Status "OPEN\037merge-x" counted as a merge), so such a file now stops the count, with a bats case that fails on the pass-1 script. C1-C3: research doc grep list, tab-in-field residual, LC_ALL=C cost note. Adds the pass-1 review reports and rubric."

**Location:** commit 83bf05d8 (body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ID list, the A2 behaviour and test, and the files the commit touches; does not establish the C2 residual wording, which 4cdad66f later corrected (A3).

E12 lists exactly those six IDs. E3 shows the separator case failing on 444f5853 (counted as merge). `git show 83bf05d8 --stat` lists the four p1 review files, the rubric, the research doc (grep list now with FP-199 and FP-208; tab-in-field residual; `LC_ALL=C` note), `scripts/questions.sh` and the bats file.

**Evidence:** `test/scripts/questions-counts.bats:193-203`, `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:17`, `$S/opened-out.txt` (E12), `$S/bats-444f5853.txt` (E3)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "A3: the counts comment and research doc said `check` refuses a tab inside a field; a tab in Status passes check and counts too, as on main. Both now say it is not covered … A4: … (the body of 83bf05d8 wrongly said the archiving commit's; this corrects it). C5, C6: the \037 refusal now names the entry's ID and says the byte is in its heading, Needs line or summary (the fields counts reads); the header's refusal list says the same. Adds the pass-2 review reports. … Notes: the tab-in-Status miscount is pre-existing and left for the cycle (other subcommands read the same rows the same way)."

**Location:** commit 4cdad66f (body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the before/after texts and behaviour; does not establish that "the fields counts reads" equals every part of the heading and Needs line (Claim 12's residue applies to the header wording this body describes).

At 687f1d8a the script said `` `check` refuses `` / `that` (`git show 687f1d8a:scripts/questions.sh`, lines 965-966) and the research doc said `` `check` refuses those shapes ``; both are replaced at HEAD (`scripts/questions.sh:966-968`, research doc :21). E8/E9 confirm tab-in-Status passes `check` and is counted as a merge on main and HEAD. The diff replaces `die "$file holds a \\037 byte, counts' field separator; nothing counted"` with the ID-naming form and edits the header (`:879-883`). `--stat` lists the four p2 review files.

**Evidence:** `scripts/questions.sh:879-883`, `scripts/questions.sh:961-973`, `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:21`, `$S/check-H2.txt` (E8), `$S/counts-H-main.txt` (E9)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: "style(questions): rewrap the archive_dates comment" / "rewrap the counts and archive_dates comments" / "rewrap the counts header comment"

**Location:** commits 4341c2c9, fbc44a35, 687f1d8a (subjects)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each commit changes only line breaks and `#` placement in `scripts/questions.sh` (identical word sequence); does not establish that wrap widths are consistent.

E13: `4341c2c9 same-words: yes`, `fbc44a35 same-words: yes`, `687f1d8a same-words: yes`; each touches only `scripts/questions.sh`, and every changed line is a comment line.

**Evidence:** `scripts/questions.sh:870-895`, `$S/rewrap-out.txt` (E13)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: Brief acceptance criteria vs the branch ("1. An entry with an empty slug is refused … whether or not its summary is empty … Every other refusal and every count stays as it is. 2. Bats cases … each failing on main's script before the fix where it is a behaviour change, and each asserting the refusal names the entry. 3. The `archive_dates` comment says Opened comes from the cycle's UTC iteration stamp … 4. Run `scripts/run-tests.sh` … 5. Doc change …")

**Location:** `docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md` (on main)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers AC1, AC2, AC4, AC5 as delivered and AC3 as a recorded deviation; does not establish AC6 (this review loop is in progress) or the brief's status-line change, which the brief puts in the merging change.

AC1: E1 test 12; the other 13 pre-existing cases pass unchanged (E1), and the only count-affecting addition is the new `\037` refusal (input that is refused, not recounted). AC2: missing-slug case fails on main (E2), unreadable-answer case is not a behaviour change and names Q-001; both in `test/scripts/questions-counts.bats`. AC3: the literal wording is false for 180 of 186 straddling entries (E12); the comment states the history instead, and the deviation is recorded in the research doc :11 and in 83bf05d8's Notes ("AC3's literal wording … is not what the history shows"). AC4: E4, E5 (exit 3, first line quoted in the research doc), E6. AC5: Claim 10.

**Evidence:** `scripts/questions.sh:887-895`, `test/scripts/questions-counts.bats:176-215`, `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`, `$S/head-bats.txt`, `$S/bats-main.txt`, `$S/run-tests.txt`, `$S/opened-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 18b** (commit 15b761a0 body): says Opened comes from the cycle's UTC iteration stamp; true of 6 of 186 straddling entries. Already corrected in 83bf05d8's body and the code comment; nothing to fix short of a history rewrite.
- **Claim 20a** (commit 83bf05d8 body): says Opened is usually the *archiving* commit's local date; it is the *opening* commit's. Already corrected in 4cdad66f's body and at `scripts/questions.sh:890`.

### Stale
- None.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:12`): the list of other tab-IFS readers of `parse_entries` omits `archive` (`scripts/questions.sh:595-608`); add it for the shared-row-contract follow-up.
- **Claim 12** (`scripts/questions.sh:879-883`): "a \037 byte in an entry's heading, Needs line or summary stops the count" is broader than the code: a `\037` in a heading part after the slug, in an extra Needs-line field, or past the summary's 107-byte cut is not refused (harmless, nothing shifts). Precise: "in its ID, slug, route, Opened, Status or summary".

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved to the output path given at the end of this prompt, structured per the code-fact-check skill, with Commit: 4cdad66f at the top.
- Answered: yes — all five focus areas checked, by execution where executable (bats on HEAD/main/444f5853, run-tests, probe, lint, fixtures, timing, full Opened history).
- Out of scope: docs/reviews/ artifacts (context only, per brief); AC6 and the brief's status line (belong to the merge).
- Escalate: nothing blocking. Two Mostly-accurate wording items (Claims 6, 12) are optional tightenings; the two Incorrect commit-body claims are already corrected by later bodies.
- Decisions I made: treated the 444f5853 script as "the pass-1 script" (4341c2c9 is a comment-only rewrap of it, E13); used `--diff-merges=first-parent` and the oldest add per heading for the Opened history, as archive_dates does.
