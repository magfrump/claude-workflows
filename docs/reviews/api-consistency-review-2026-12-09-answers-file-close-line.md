Commit: 16b9326b

# API Consistency Review — feat/answers-file-close-line (review-fix loop, pass 1)

**Scope:** `git diff 08a8cd088a87ca52b1fcd43552789f27f51bea31..HEAD` (7 files; `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md`, two bats files, decision log, research doc)
**Date:** 2026-12-09
**Based on:** `docs/reviews/code-fact-check-report-2026-12-09-answers-file-close-line-i1.md` (pass 1, k=1)

## Baseline Conventions

- **Value flags on `--cycle-diff` / `--land-cycle` / `--merge`** are bare past participles taking one ID each, repeatable where a set is meant: `--answered Q-NNN`, `--migrated ID`, `--approved Q-NNN` (`scripts/build-loop.sh:903-930`). An unused or repeated `--answered` ID is ignored (header, `scripts/build-loop.sh:227-229`). Malformed or missing arguments go to `usage()` (exit 1); everything else is a `refuse` line.
- **Refusal grammar:** `refuse SUBJECT: WHY`, SUBJECT a path (`docs/working/questions.md`), `index`, or `HEAD`. Entry-level refusals start WHY with the ID and, where a flag relaxes the rule, name that flag (`... and $i is not in --answered`, `scripts/build-loop.sh:3099-3100`). `refuse HEAD` lines are branch/merge-state refusals whose remedy is usually "merge the default branch into HEAD" (`scripts/build-loop.sh:2816-2818, 3114-3141`), with `refuse HEAD: --migrated ...` the flag-argument family (`:2868-2878`). The dev-cycle skill routes on these prefixes (`skills/dev-cycle/SKILL.md:1350-1355`).
- **QDIFF_AWK record kinds:** `ID F gone|new|clear C M`, consumed by `questions_rules`'s `while read -r i f k c m`; an awk predicate (`cleared`) paired with a bash re-check (`image_cleared`).
- **`check_answer` output contract:** one line, `OPTION ID`, `OPTION ID from PATH:LINE` (open entry answered only by a file), or `skip ID: WHY`; callers split the suffix with `answer_word` (`approval()`, `board-answer.sh`, `rubric-check.sh`) or match the bare forms (`board-collect.sh`, `approval-reask-scan.sh`). The contract is a numbered row table in the lib (`scripts/lib/dev-cycle-read.sh:1337-1404`), summarised in `scripts/dev-cycle.sh:61-89` and SKILL step 7.
- **`ANSWER_AWK`** prints three lines (result, heading, Opened); callers either take line 1 (`questions.sh:1007`), everything after line 2 (`board-collect.sh:103-108`), or expect empty output (`build-loop.sh:3070`). Configuration is by `awk -v` variables (`id`, and elsewhere `want`, `ids`, `free`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--file-answered Q-NNN` | CLI flag | `--answered`, `--migrated`, `--approved` | `scripts/build-loop.sh:903-930` | Mostly consistent (past participle, one ID, repeatable); first value flag with a qualifier prefix, and "file … answered" collides with the gate's "filed answered" refusal wording — Finding 5 |
| `FILE_ANSWERED` | shell array | `ANSWERED`, `MIGRATED` | `scripts/build-loop.sh:157` | Consistent — flag name upper-cased, as siblings |
| `fids` / `fok` | awk vars | `ids` / `ok` | `scripts/build-loop.sh:2716, 2724` | Consistent — `f` prefix on the existing pair |
| `flip()` | awk function | `keysig()`, `trim()`, `sha()` | `scripts/build-loop.sh:2660-2690` | Consistent — short verb, factored out of `cleared()` |
| `fileclosed()` | awk predicate | `cleared()` | `scripts/build-loop.sh:2702` | Minor drift — sibling is `cleared`, the bash pair is `image_cleared`/`file_cleared`; Finding 6 |
| `file_cleared()` | bash function | `image_cleared()` | `scripts/build-loop.sh:3014` | Consistent — `<source>_cleared` pair |
| record kind `file` / `filebad held\|shape` | QDIFF output token | `gone`, `new`, `clear` | `scripts/build-loop.sh:2628-2639` | Minor drift — siblings name the outcome (`clear`), the new kind names the source; Finding 6 |
| `wantrec` | awk `-v` var | `want`, `id` | `scripts/lib/*.sh`, `scripts/questions.sh:232-257` (`want_summary`) | Consistent — `want*` opt-in precedent |
| `rec`, `cl` (check_answer locals) | private locals | `hit`, `src`, `fr` | `scripts/lib/dev-cycle-read.sh:1412` | Private, terse as siblings — no finding |
| check_answer row 20 skip text ("records \"REC\", but no line of that answers file …") | output string | row 19 "its entry in W reads H but SRC reads R1" | `scripts/lib/dev-cycle-read.sh:1359-1362` | Consistent — `skip ID: its entry in W …` shape |
| `fa`, `FL`, `FB` (bats helpers) | test helpers | `close`, `GONE`, `MET`, `cd_is` | `test/scripts/build-loop-orchestrator.bats:1055-1204` | Consistent — upper-case message builders, lower-case fixtures |

## Findings

#### 1. The unflagged-close refusal points only to `--answered`, the flag that skips the re-check

**Severity:** Inconsistent
**Location:** `scripts/build-loop.sh:3099` (message); `scripts/build-loop.sh:2724` (`ok` skip)
**Move:** 4 (error consistency) / 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** the dev-cycle orchestrator agent reading a `--cycle-diff` refusal to choose its remedy

**Evidence:**
```
elif [[ "$k" == gone ]]; then echo "refuse docs/working/$f: $i's heading, Needs or answer lines changed or are gone, and $i is not in --answered"
```
```
if ((id in ok) || o[id] == nw[id]) continue
```
and the branch's own test, `test/scripts/build-loop-orchestrator.bats:516`: `fa; close Q-001 "$(FL Q-001 1 2)"; cd_is "$(GONE Q-001)"; cd_is ok --file-answered Q-001`.

The established pattern is that a refusal a flag relaxes names that flag. There are now two flags that relax the `gone` rule for a questions entry, and the message names only `--answered`. A cycle that closed an entry from an answers file but forgot `--file-answered` gets a message whose literal remedy is `--answered Q-001`; with `--answered` alone (no `--file-answered`), `ok` skips every check and the close lands unchecked. The both-flags refusal (`:2912`) does not catch that case because only one flag is given. SKILL step 3 forbids it in prose, so a careful consumer is fine; the message is what steers a careless one toward the bypass that family 7 closes.

**Recommendation:** For a `gone` entry whose new copy has the `fileclosed` shape (Status flip plus one `ID: [N] (from ...)` line), name `--file-answered` instead, or make the message read "... and $i is in neither --answered (an in-session answer) nor --file-answered (a close from an answers file)". Update `GONE()` in the bats file to match.

#### 2. The both-flags refusal is a `refuse HEAD` line that SKILL step 3 routes to "merge main in"

**Severity:** Minor
**Location:** `scripts/build-loop.sh:2912`; `skills/dev-cycle/SKILL.md:1350-1355`
**Move:** 4 (error consistency) / 3 (consumer contract)
**Confidence:** High
**Legibility-target:** the dev-cycle orchestrator agent routing a `--cycle-diff` refusal by its prefix

**Evidence:**
```
[[ "$k" != "$id" ]] || { echo "refuse HEAD: $id is in both --answered and --file-answered; an answer read from an answers file goes only to --file-answered, which re-checks it"; bad=1; break; }
```
```
`refuse HEAD` or the
   questions-moved refusal means merge main in (below) and go back to 3, but a `refuse HEAD:
   --migrated` line never does (merging main changes no registry): like `refuse index`, a
   whole-file refusal of main's copy, or a `refuse PATH: --migrated` line the iteration's own
   change did not cause, it is a stop.
```

Precedent for flag-argument refusals under `refuse HEAD` is the `refuse HEAD: --migrated ...` family (`scripts/build-loop.sh:2868-2878`), which the skill carves out explicitly. The new line starts `refuse HEAD: Q-NNN is in both ...`, so by the skill's routing it is a "merge main in and go back to 3" refusal; merging main cannot fix a wrong flag, and step 3 would repeat with the same flags. The message's own text names the right remedy, so the cost is a wasted loop rather than a wrong land.

**Recommendation:** Either start the line with the flag, as the `--migrated` family does (`refuse HEAD: --file-answered Q-NNN is also in --answered; ...`), and extend the step-3 carve-out to `refuse HEAD: --file-answered` (fix the call, go back to 3); or move the check into the argument parser's `usage` path, where other flag-shape errors go. Either way, update the header line 246 and the bats expectation at `:546`.

#### 3. Row 20's new skip is missing from the two summaries of the `check_answer` contract; the `--file-answered` header omits its repeat/unused rule

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:61-89` (unchanged by the diff); `skills/dev-cycle/SKILL.md:1011-1015`; `scripts/build-loop.sh:243-252`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** a caller of `--check-answer` (board, rubric check, a future script) and the orchestrator reading step 7's list of skip cases

**Evidence:** new skip, `scripts/lib/dev-cycle-read.sh:1480`:
```
echo "skip $a: its entry in $where records \"$rec\", but no line of that answers file on the default branch reads that option for $a now (deleted, changed, or the file gone)"; return
```
`scripts/dev-cycle.sh:65-87` lists the skip causes (not a question ID, no such entry, duplicate heading, fences, ... "or two answers to it disagree", "a skip naming both sides when two answers disagree ... or such a file cannot be read; also a skip, for an open entry, when it has no Opened: date ...") and never a recorded answer whose cited file line is gone. SKILL step 7, `skills/dev-cycle/SKILL.md:1011-1015`: "A file answer that disagrees with another or with the entry's own answer, an open entry with no `Opened:` date ..., or a file it cannot read in the entry's window, prints a `skip` naming both or the file." Header for `--answered`, `scripts/build-loop.sh:227-229`: "exact IDs, Q-14 is not Q-014; a repeat or an unused one is ignored"; the `--file-answered` paragraph at `:243-252` says neither (the rule exists: test at `:517, :520` and research doc "An unused or repeated `--file-answered` ID is ignored, as `--answered`'s is").

This is the first `skip` that an already-answered, previously stable entry can start returning, which is exactly the case a summary reader would not expect. Both summaries defer to "The lib's check_answer comment lists every case", which is accurate, but each also enumerates cases and now under-lists them.

**Recommendation:** Add one clause to each summary ("a recorded closing line `Q-NNN: [N] (from PATH:LINE)` whose answers-file line no longer reads that option"), and add "a repeat or an unused one is ignored" to the `--file-answered` header paragraph.

#### 4. An archived entry's `check_answer` result now depends on its cited answers file staying on main

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1478-1481`; consumers `scripts/approval-reask-scan.sh:297-302`, `scripts/lib/rubric-check.sh:333`, `scripts/build-loop.sh:1971-1995` (`approval()`), `scripts/lib/board-answer.sh:233-243`
**Move:** 3 (consumer contract) / 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** the owner pruning `docs/human-author/answers-*`, and authors of scripts that read archived entries

**Evidence:**
```
if [[ "$hit" =~ ^(keep|drop|done)$ && "$rec" == "$a: ["[123]"] (from docs/human-author/answers-"*")" && -z "$cl" ]]; then
```
(no condition on `$where`, so it applies to `questions-archive.md`, where step 9 moves the entry in the same land);
```
if [[ "$ans" == skip\ * ]]; then cls="cannot-tell: $pid's answer cannot be read (${ans#skip "$pid": })"
```
and `approval()`'s doc comment, `scripts/build-loop.sh:1976-1977`: "when the answer came from an owner's answers file, MERGE_WHY ends \" (from PATH:LINE)\"".

Before this branch, an archived answered entry's result was self-contained (its own answer line). Now every entry the cycle closes reads `skip` for good once its answers file is deleted or rewritten, and the consumers above turn that into `cannot-tell`, an open rubric row, a refused merge or a refused board write. Row 20 does this on purpose (a deleted line must be loud), and the research doc names "the file gone"; what is not stated anywhere a pruner would read is that answers files cited by closed entries are now load-bearing (a past review noted the set is "never pruned", `docs/reviews/code-review-rubric-2026-12-02-cycle-readers-answers-review-fix-loop.md` C8). Related asymmetry: before the close the same answer reads `keep Q from PATH:LINE`, after it `keep Q`, so `approval()`'s " (from PATH:LINE)" and `board-answer.sh`'s "already answered by the owner's answers file" branch no longer fire for it; `approval()`'s comment still promises the suffix whenever the answer came from a file.

**Recommendation:** State the retention consequence where answers files are described (SKILL step 7 or the lib's row-20 "Why" note), and narrow `approval()`'s comment to "from an answers file and not yet closed". No code change needed if the behaviour is intended.

#### 5. `--file-answered` is the first qualified value flag, and reads close to the gate's "filed answered"

**Severity:** Informational
**Location:** `scripts/build-loop.sh:904` (parse), `:3100` (colliding wording)
**Move:** 2 (naming)
**Confidence:** Low

Precedent: bare past-participle value flags `--answered`, `--migrated`, `--approved` used in `scripts/build-loop.sh:903-930`; the phrase "a new entry filed answered" used in `scripts/build-loop.sh:225, 3100`.

**Legibility-target:** a reader of a `--cycle-diff` command line or refusal

**Evidence:**
```
elif [[ "$1" == --file-answered && $# -ge 2 && "$2" =~ ^Q-[0123456789]+$ ]]; then FILE_ANSWERED+=("$2")
```
```
else echo "refuse docs/working/$f: $i is a new entry filed answered (Status ANSWERED or an answer line), and $i is not in --answered"; fi
```

The flag keeps the sibling shape (past participle, one ID, repeatable), so it is mostly consistent. But "file" can be read as the verb the gate already uses for the forbidden case ("filed answered"), and the noun sense ("a file answer") appears in the skill only from this branch on. A reader seeing `--file-answered Q-NNN` next to the "filed answered" refusal may take it as the switch that permits filing an entry answered.

**Recommendation:** Acceptable as is; if renamed, something like `--answered-from-file` keeps the `--answered` stem. Cheaper alternative: reword the `new` refusal to "a new entry added already answered" so the two phrasings stop sharing a verb.

#### 6. Internal names for the new close drift from the image-lag close they mirror

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2690` (`fileclosed`), `:2730-2731` (record kinds)
**Move:** 2 (naming)
**Confidence:** High

Precedent: awk predicate `cleared()` and record kind `clear` used in `scripts/build-loop.sh:2702, 2730`; bash pair `image_cleared()` / `file_cleared()` at `:3014, :3031`.

**Legibility-target:** a maintainer reading QDIFF_AWK and `questions_rules` side by side

**Evidence:**
```
} else if (cleared(id)) { print id " " nf[id] " clear " cc " " cm; continue }
else if (id in fok) { w = fileclosed(id); if (w == "") print id " " nf[id] " file - " fl; else print id " " ((id in nf) ? nf[id] : of[id]) " filebad " w; continue }
```

The two closes are the same shape of rule (a flip plus one line, then a bash re-check), but the awk side is `cleared`/`clear` for one and `fileclosed`/`file` for the other, while the bash side is `image_cleared`/`file_cleared`. All private to the script; no consumer impact.

**Recommendation:** Optional: `filecleared` and kind `fileclear`/`fileclearbad`, or leave as is.

## What Looks Good

- `--file-answered` is threaded through every surface that lists the cycle flags: both usage strings, both `usage` errors, the header synopsis, the `--land-cycle` paragraph (`:324-325`) and SKILL steps 3 and 4. Unused and repeated IDs follow `--answered`'s convention (S3).
- `ANSWER_AWK`'s fourth line is opt-in (`-v wantrec=1`, following the `want*` precedent), so its three existing callers (`board-collect.sh:104`, `questions.sh:1007`, `build-loop.sh:3070`) see no change. The parse in `check_answer` moved to four `read`s, equivalent for the old three-line output.
- `file_cleared` mirrors `approval()` exactly: `check_answer` into a file in this shell, `answer_word` to split the suffix (one parser, FP-208), byte comparison. Its refusals use the established `refuse docs/working/questions.md: ID ...` shape and quote `--check-answer`'s own output.
- The closing line `Q-NNN: [N] (from PATH:LINE)` sits under the `**Needs:**` line, as `board-answer.sh`'s `EDIT_AWK` places its answer line, and uses the same ` (from PATH:LINE)` suffix `check_answer` and `approval()` already print.
- Row 20 is added to the lib's contract table with its test tag (t19), the renumbering is complete (`rows 19 and 20 after the last line`; old 20/21 now 21/22, and the Why note cites row 22), and no other file cited the old row numbers.
- Every new caller-visible result of `check_answer` is an existing kind (`skip ID: ...`), which every caller already handles: `board-collect.sh` shows `UNREADABLE`, `rubric-check.sh` leaves the row open, `approval-reask-scan.sh` prints `cannot-tell`, `approval()` and `board-answer.sh` refuse.
- The fact-check's two "mostly accurate" points are presentation, not contract: the shared shape message is no less specific than the existing `gone` message.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Unflagged-close refusal names only `--answered`, which skips the re-check | Inconsistent | `scripts/build-loop.sh:3099` | Medium |
| 2 | Both-flags `refuse HEAD` line is routed by SKILL step 3 to "merge main in" | Minor | `scripts/build-loop.sh:2912`; `skills/dev-cycle/SKILL.md:1350-1355` | High |
| 3 | Row-20 skip missing from `dev-cycle.sh` and SKILL step-7 summaries; header omits repeat/unused rule | Minor | `scripts/dev-cycle.sh:61-89`; `skills/dev-cycle/SKILL.md:1011-1015`; `scripts/build-loop.sh:243-252` | High |
| 4 | Archived entries now depend on the cited answers file staying; `approval()` comment overpromises the from-suffix | Informational | `scripts/lib/dev-cycle-read.sh:1478-1481`; `scripts/build-loop.sh:1976-1977` | Medium |
| 5 | `--file-answered` is the first qualified value flag and reads close to "filed answered" | Informational | `scripts/build-loop.sh:904, 3100` | Low |
| 6 | `fileclosed`/`file` vs `cleared`/`clear` internal naming | Informational | `scripts/build-loop.sh:2690, 2730-2731` | High |

## Overall Assessment

The change fits the gate's existing API well: the flag has the siblings' shape and is wired through every listing; the new `check_answer` output stays inside the existing `skip ID: WHY` kind; the opt-in fourth `ANSWER_AWK` line leaves its callers alone; and the new re-check reuses `approval()`'s single suffix parser. None of the findings breaks an existing consumer. The two that matter are about the refusals a consumer acts on. The `gone` refusal still names only `--answered` as its remedy, and that is now the unchecked path for exactly the closes this branch adds (Finding 1). The new both-flags refusal uses a prefix the skill routes to the wrong remedy (Finding 2). Both can be fixed in place with message text and one skill clause. The rest are documentation catch-ups and optional renames.

## Goal-Alignment Note

The branch's goal is to let the dev cycle close an entry it acted on from an owner's committed answers file, with the gate rebuilding the closing line from `check_answer` on main so that only that exact line can land. The API surface serves that goal: the flag, the rebuild and row 20 make an answers-file close checkable and keep it loud afterwards. The gap that most affects the goal is Finding 1. The gate's own refusal for a close made without the flag tells the consumer to use `--answered`, which lands the same close without the rebuild. The both-flags refusal (bypass family 7) does not cover that single-flag route, so the stated invariant currently rests on SKILL step 3's prose, not on the gate.
