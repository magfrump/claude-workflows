Commit: 4cdad66f

# Code Fact-Check Report

**Repository:** claude-workflows, branch `fix/counts-refusal-tests-and-comment`
**Scope:** final confirming pass, full branch `git diff main...HEAD -- scripts test docs/failure-patterns.md docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md` plus every commit message in `git log main..HEAD`; merged from replicates `code-fact-check-report-2026-12-09-counts-refusal-final-r1.md`, `-r2.md`, `-r3.md` (most-severe-wins, annotations by union)
**Checked:** 2026-12-09
**Total claims checked:** 10 merged clusters (r1 25 claims, r2 32, r3 27; the verified clusters are grouped below by subject)
**Summary:** 4 verified, 3 mostly accurate, 1 stale, 2 incorrect, 0 unverifiable
**Commit:** 4cdad66f
**Replication:** k=3

---

## Claim 1: "Opened comes from the cycle's UTC iteration stamp" (commit 15b761a0 body)

**Location:** commit 15b761a0
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers all 399 entries ever added to docs/working/questions.md; does not establish what future cycles write.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "already corrected by 83bf05d8's body; history only, no action"

Of 186 entries added across UTC midnight, 180 carry the local date and 6 (Q-227, Q-228, Q-416 to Q-419) the UTC date. The code comment at HEAD states this correctly.

**Evidence:** r1 claim 18b, r2 claim 24b, r3 claim 21b

---

## Claim 2: "Opened is usually the archiving commit's local date" (commit 83bf05d8 body)

**Location:** commit 83bf05d8
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers Q-416's Opened against its opening commit 2617b060; does not establish anything about HEAD's text, which says "its opening commit's local date".
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "already corrected by 4cdad66f's body; history only, no action"

Opened carries the opening commit's date, not the archiving commit's.

**Evidence:** r1 claim 20a, r2 claim 27a, r3 claim 23a

---

## Claim 3: "So the comment now says Opened is usually the same local date" (research doc :11)

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the doc's quote of the comment against HEAD's comment; does not touch the 6-of-186 figures, which all three replicates verified.
**Replicate verdicts:** r1=Verified (compound) · r2=Stale · r3=Verified (compound) · single-replicate detection
**Replicate annotations:** r2: "the comment now says 'its opening commit's local date'; the research doc was not updated for A4"

**Evidence:** r2 claim 6b; `scripts/questions.sh:891`

---

## Claim 4: The header's refusal list: "a \037 byte (its field separator) in an entry's heading, Needs line or summary" stops the count

**Location:** `scripts/questions.sh:879-883`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a \037 in a third heading part, an extra Needs field and past the summary's 107-byte cut; none shifts a field counts reads.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "precise: in its ID, slug, route, Opened, Status or summary" · r2+r3: "add 'the fields counts reads'" · r3: "the 'Status other than OPEN or ANSWERED stops the count' clause has the tab-in-Status exception, disclosed inline"

**Evidence:** r1 claim 12, r2 claim 13, r3 claim 12

---

## Claim 5: "named by the entry's ID" (cmd_counts comment and refusal)

**Location:** `scripts/questions.sh:963-972`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a \037 in the first row, a later row, the summary only, the archive, and the heading's ID part.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "with the byte in the ID field itself the ID is named with a trailing space ('Q-022 :')" · r2: "a \037 in the heading's ID part (`### Q-104 x\037y · ok`) names `Q-104 x`; contrived, and check's heading regex refuses it" · r3: "a malformed heading with no ' · ' prints the text up to the first tab"

**Evidence:** r1 claim 14, r2 claim 17, r3 claim 15

---

## Claim 6: "Other `IFS=$'\t' read` loops over parse_entries exist in check, index, open and migrate" (research doc :12)

**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:12`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the readers in scripts/questions.sh.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "omits `archive` (`scripts/questions.sh:595`), which reads only Status, so an empty slug does not affect it"

**Evidence:** r1 claim 6, r2 claim 7, r3 claim 6

---

## Claim 7: The read fix and its comments (tab collapse; \037 keeps an empty field's place; a tab inside a field still splits it and a tab in Status passes check; cheap only under LC_ALL=C)

**Location:** `scripts/questions.sh:960-975`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the read on empty-field shapes, a tab in Status at HEAD and main, and the substitution's cost under C (3-5 ms) and C.UTF-8 (1.2-1.4 s).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** r1 claims 2, 3, 14; r2 claims 3, 4, 16, 18, 19; r3 claims 2, 3, 14, 16, 17

---

## Claim 8: The archive_dates comment and the 6-of-186 Opened history

**Location:** `scripts/questions.sh:887-897`; research doc :11
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 399 opening commits (186 straddle UTC midnight: 180 local, 6 UTC).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** r1 claims 5, 13; r2 claims 6a, 14, 15; r3 claims 5, 13

---

## Claim 9: Tests and gate: each behaviour-change case fails before its fix and passes at HEAD; 16/16; run-tests 76 ok; probe exit 3; lint exit 0

**Location:** `test/scripts/questions-counts.bats`; research doc :22-29
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers runs against main, 444f5853 and HEAD.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: "the separator-byte case fails on main only at its message assertion, because main already refused that fixture as a malformed Needs line; it fails with exit 0 on the 444f5853 script, which is the behaviour change"

**Evidence:** r1 claims 9, 11, 15-17; r2 claims 10, 12, 20-23; r3 claims 9, 11, 18-20

---

## Claim 10: FP-209, the grep line, AC5, the brief's acceptance criteria, and the other commit bodies (15b761a0 rest, 444f5853, style commits, 83bf05d8 rest, 4cdad66f)

**Location:** `docs/failure-patterns.md:352`; research doc; `git log main..HEAD`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers AC1-AC5; AC6 and the status line belong to the merge.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "AC3 departs from the brief's literal wording because the history contradicts it; the research doc and 83bf05d8's Notes record the deviation"

**Evidence:** r1 claims 1, 4, 7, 10, 18a, 19, 20b-23; r2 claims 1, 2, 5, 8, 11, 24a-29; r3 claims 1, 4, 7, 10, 21a-25

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (15b761a0 body) and **Claim 2** (83bf05d8 body): history only, each corrected by a later commit body and by HEAD's comment.

### Stale
- **Claim 3** (research doc :11): quotes the pass-1 comment wording.

### Mostly Accurate
- **Claim 4** (`scripts/questions.sh:879-883`): the \037 clause is broader than the fields the guard reads; nothing is miscounted.
- **Claim 5** (`scripts/questions.sh:963-972`): a \037 in the heading's ID part names the heading text, not a bare ID.
- **Claim 6** (research doc :12): omits `archive`.

## Escalations

None: no replicate escalated an item to a critic.

## Verdict stability

10 clusters. All three replicates agreed on 8. Disagreed on 2: Claim 3 (r1=Verified (compound), r2=Stale, r3=Verified (compound)) and Claim 5 (r1=Verified, r2=Mostly accurate, r3=Verified; r1 and r3 recorded the same edge as an annotation). Agreement rate 80%.

## Submitted Claims

## Claim 11a: "At HEAD, an entry with an empty slug is refused by ID whether or not it has a summary"

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:974-981`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headings of the form `### Q-NNN · ` (empty second ` · ` field) in the live file, with a `merge-` summary, a plain summary and no summary; does not establish the archive file's handling beyond the identical shared loop, nor a heading with no ` · ` at all (`### Q-023 `), which is refused at HEAD and on main by the malformed-Needs check under a mangled ID `Q-023 ` rather than by the no-slug check.

At HEAD every tab in the parsed rows becomes `\037` and `read` splits on it:

```bash
# scripts/questions.sh:974-981
        entries="${entries//$'\t'/$'\037'}"
        while IFS=$'\037' read -r id route opened status slug _; do
            [[ -n "$id" ]] || continue
            if [[ ! "$id" =~ ^Q-[0-9]+$ || ! "$route" =~ ^($VALID_ROUTES)$ || ! "$status" =~ ^(OPEN|ANSWERED)$ \
                  || ! "$opened" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || ! date -u -d "$opened" >/dev/null 2>&1; then
                die "$id: malformed Needs line (route '$route', Opened '$opened', Status '$status'); nothing counted — run: $QS_CMD check"
            fi
            [[ -n "$slug" ]] || die "$id: no slug in its heading; nothing counted — run: $QS_CMD check"
```

`die` exits 1 (`scripts/questions.sh:95`: `die() { echo "  ✗ questions.sh: $*" >&2; exit 1; }`). E2 at HEAD: cases `slug-merge-summary`, `slug-plain-summary` and `slug-no-summary` each give `rc=1` and `Q-020: no slug in its heading; nothing counted` (Q-021 for the no-summary case). E1: test 12 (`test/scripts/questions-counts.bats:176-191`) passes at HEAD.

**Evidence:** `scripts/questions.sh:95`, `scripts/questions.sh:974-981`, `test/scripts/questions-counts.bats:176-191`, `$S/logs/probe12.txt`, `$S/logs/bats-head.txt`

---

## Claim 11b: "where main counted it (as a merge when the summary began `merge-`)"

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:974-981` (main counterpart `main:scripts/questions.sh:956-962`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's handling of an empty-slug entry with and without a summary line; does not establish main's behavior for other field-collapse shapes (e.g. an empty route or Opened).

Main counted an empty-slug entry only when it had a summary; without one, main already refused it by ID, so the claim is true for the summary case and wrong as stated for the no-summary half of "whether or not". Main read with a tab separator:

```bash
# main:scripts/questions.sh:956,962
        while IFS=$'\t' read -r id route opened status slug _; do
            [[ -n "$slug" ]] || die "$id: no slug in its heading; nothing counted — run: $QS_CMD check"
```

E2 on main: `slug-merge-summary` (summary `merge-me now`) gives `rc=0` with `| merge | 1 | 0 | 0 | - | - |` (counted as a merge); `slug-plain-summary` gives `rc=0` with `| real choice | 2 | ...` (counted); `slug-no-summary` gives `rc=1` and `Q-021: no slug in its heading; nothing counted`. E1 matches: HEAD's test 12 fails against main's scripts on its first (summary) half. The precise version: "where main counted it if it had a summary line (as a merge when that summary began `merge-`); without a summary main already refused it."

**Evidence:** `main:scripts/questions.sh:956`, `main:scripts/questions.sh:962`, `$S/logs/probe12.txt`, `$S/logs/bats-main-scripts.txt`

---

## Claim 12: "Any \037 byte in the parsed rows of either file stops the count with exit 1 before any field is read, so no \037-shifted field reaches `ask_class`."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:970-973`
**Type:** Error-handling / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `\037` in the slug, Needs line and summary of the live file and in the summary of the archive, and the ordering of the guard against the `read` loop for the same file; does not establish refusal of a `\037` outside the parsed rows (entry body text, or a summary byte past the 107-byte cut, neither of which reaches a field), nor anything about tabs inside fields (the code comment at `:966-968` says those stay uncovered).

The guard runs on the whole parsed string before that file's `read` loop:

```bash
# scripts/questions.sh:958,970-975
    for file in "$LIVE" "$ARCHIVE"; do
        if [[ "$entries" == *$'\037'* ]]; then
            r="${entries%%$'\037'*}"; r="${r##*$'\n'}"
            die "${r%%$'\t'*}: a \\037 byte, counts' field separator, in its heading, Needs line or summary in $file; nothing counted"
        fi
        entries="${entries//$'\t'/$'\037'}"
        while IFS=$'\037' read -r id route opened status slug _; do
```
(excerpt ends :975; the loop body continues to :1015 — read; `ask_class` is called at :984, inside it.)

Exit 1 and no `\037`-shifted field reaching `ask_class` are confirmed: E2 at HEAD gives `rc=1` and the `\037` refusal for `us-slug`, `us-route`, `us-summary` (live) and `us-archive` (archive), with no table printed; E1 test 13 passes. The imprecision is "before any field is read": the loop runs per file, live first (`:958`), so when the `\037` is only in the archive, every live row has already been read, validated and passed to `ask_class` before the archive's guard fires. Those live fields are unshifted (the live file has no `\037`) and the die prints nothing counted, so the conclusion holds; the precise version is "before any field of that file is read". E2 `us-body-only` (a `\037` in body text, not the summary) gives `rc=0` at HEAD, consistent with "parsed rows".

**Evidence:** `scripts/questions.sh:958`, `scripts/questions.sh:970-975`, `scripts/questions.sh:984`, `$S/logs/probe12.txt`, `$S/logs/bats-head.txt`

---

## Claim 13a: "On the normal path the branch adds only the linear guard check"

**Submitted by:** performance-reviewer
**Location:** `scripts/questions.sh:970-974`
**Type:** Performance
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the diff adds to the no-`\037` path of `cmd_counts`; does not establish total `counts` runtime, which other stages (git log, per-entry `ask_class` subshells) dominate.

The branch adds two whole-string operations on every normal-path run, not one: the guard and the tab substitution, which main does not have (the diff shows it as an added line):

```bash
# scripts/questions.sh:970,974
        if [[ "$entries" == *$'\037'* ]]; then
        entries="${entries//$'\t'/$'\037'}"
```

The substitution is the larger of the two (claim 13b) and grows faster than the input: E3 measured it at 2.6 ms per call on the current archive (62211 bytes) and 151 ms on a 10x archive (622119 bytes), 58x the time for 10x the data, while the guard went 0.5 ms to 2.9 ms. A reader acting on "only the guard" would miss the one added cost that scales badly. The claim itself names "the slower tab substitution", so its two halves contradict each other.

**Evidence:** `scripts/questions.sh:970-974`, `$S/logs/perf.txt`

---

## Claim 13b: "[the guard check costs] 0-5 ms per file, and it runs before the slower tab substitution"

**Submitted by:** performance-reviewer
**Location:** `scripts/questions.sh:970-974`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's per-file cost under `LC_ALL=C` at the repo's current file sizes and at 10x the archive, and its position before the substitution; does not establish cost under another locale (the script sets `export LC_ALL=C` at `scripts/questions.sh:84`, so the measured locale is the shipped one).

Order: the guard (`scripts/questions.sh:970`, `if [[ "$entries" == *$'\037'* ]]; then`) precedes the substitution (`:974`, `entries="${entries//$'\t'/$'\037'}"`). E3, per call (5-run totals divided by 5): live file 0.03 ms guard vs 0.05 ms substitution; archive 0.52 ms vs 2.62 ms; 10x archive 2.90 ms vs 151 ms. The guard stays inside 0-5 ms per file at every size measured and is always the cheaper of the two.

**Evidence:** `scripts/questions.sh:84`, `scripts/questions.sh:970-974`, `$S/logs/perf.txt`

---

## Claim 14: "Changing the `read` separator adds no per-row cost and no subprocess."

**Submitted by:** performance-reviewer
**Location:** `scripts/questions.sh:974-975`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `IFS` change on the `read` itself and the substitution it needs, for subprocesses and per-row cost; does not establish that the change is free per file: the substitution is a whole-string cost per file (claim 13a).

```bash
# scripts/questions.sh:974-975
        entries="${entries//$'\t'/$'\037'}"
        while IFS=$'\037' read -r id route opened status slug _; do
```

Both lines are bash builtins and parameter expansion; neither forks. E3 timed the same loop over the same rows with each separator: archive (401 rows) `read-tab` 12.54/11.50/11.50 ms vs `read-us` 11.70/11.43/11.65 ms; 10x archive `read-tab` 29.37/30.95/30.72 ms vs `read-us` 29.70/30.27/29.81 ms. No per-row difference beyond noise.

**Evidence:** `scripts/questions.sh:974-975`, `$S/logs/perf.txt`

---

## Claim 15: "The three new bats cases add little suite time."

**Submitted by:** performance-reviewer
**Location:** `test/scripts/questions-counts.bats:176-215`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wall time of tests 12-14 in this file on this host; does not establish their share of the whole repo suite, which was not run.

E4, two runs of `bats --timing`: tests 12, 13 and 14 took 117+85+103 = 305 ms and 123+70+97 = 290 ms, out of 2344 ms and 2348 ms summed over the file's 16 tests (13.0% and 12.4%). Each new case is among the file's cheaper tests (70-123 ms against 73-294 ms for the rest). E1's whole-file wall time was 2.8 s.

**Evidence:** `test/scripts/questions-counts.bats:176-215`, `$S/logs/bats-timing.txt`, `$S/logs/bats-head.txt`

---

### Submitted claims requiring attention

### Incorrect
- **Claim 13a** (`scripts/questions.sh:970-974`): the branch adds the tab substitution on every normal-path run as well as the guard; the substitution is the bigger and faster-growing cost (2.6 ms now, 151 ms at 10x the archive).

### Stale
None.

### Mostly Accurate
- **Claim 11b** (`scripts/questions.sh:974-981`): main counted an empty-slug entry only when it had a summary; without one main already refused it.
- **Claim 12** (`scripts/questions.sh:970-973`): "before any field is read" holds per file; with a `\037` only in the archive, the live file's rows are read and classed first (unshifted, nothing printed).

### Unverifiable
None.


## Goal-Alignment Note
- Success criterion (restated verbatim): A merged code-fact-check report at docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-final.md, Commit: 4cdad66f, Replication: k=3.
- Answered: yes; three replicates merged.
- Out of scope: docs/reviews/ artifacts.
- Escalate: nothing.
