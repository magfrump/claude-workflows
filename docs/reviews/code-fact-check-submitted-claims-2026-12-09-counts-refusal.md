Commit: 4cdad66f

# Code Fact-Check Report

**Repository:** claude-workflows, branch `fix/counts-refusal-tests-and-comment` (worktree `/workspace/.worktrees/wt-2026-12-09-counts-refusal-tests-and-comment`)
**Scope:** submitted critic endorsements only (security-reviewer, performance-reviewer), against `git diff main...HEAD -- scripts test`; numbering continues from `docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-final.md` (ends at claim 10)
**Checked:** 2026-12-09
**Total claims checked:** 5 submitted (7 verdicted atoms: claims 11 and 13 split on verdict divergence)
**Summary:** 4 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable
**Commit:** 4cdad66f

Hallucination log (`docs/reviews/hallucination-patterns.md`) read; no submitted claim matches a logged pattern, and the one Incorrect below (13a) misstates what the diff adds, not a fabricated symbol, so nothing is appended.

Execution provenance (all runs under `timeout`, all finished before this report; `ps` showed no bats/probe process left). Captured outputs live in the review scratch dir `/tmp/claude-1000/s/725168986789/scratchpad/2026-12-09-counts-refusal-tests-and-comment/fc-submitted/` (below: `$S`), since this pass may write only this report:

- **E1** (2026-12-09T19:28:19Z): `timeout 300 bats test/scripts/questions-counts.bats`, cwd the worktree, exit 0, 16/16 ok, output `$S/logs/bats-head.txt`. Same HEAD bats file run against main's `scripts/` (extracted by `git archive main scripts` into `$S/main`), cwd `$S/main`, exit 1: tests 12 and 13 fail, all others pass, output `$S/logs/bats-main-scripts.txt`.
- **E2** (timestamp in `$S/logs/ts-probe12.txt`, 2026-12-09 ~19:28Z): `timeout 30 bash $S/probe12.sh.txt $S/{main,head} <case>` for 10 cases, cwd `$S`, each in a fresh `mktemp -d` fixture repo; wrapper exit 0; output `$S/logs/probe12.txt` (per-case `rc=` lines).
- **E3** (2026-12-09T19:29:16Z): `timeout 120|300 bash $S/perf.sh.txt $S/pe.sh.txt <file>` under `LC_ALL=C` (`pe.sh.txt` is HEAD's `parse_entries` copied verbatim), on the repo's live `docs/working/questions.md`, its `questions-archive.md` (401 rows, 62211 bytes parsed) and a 10x concatenation of the archive (4010 rows, 622119 bytes); exit 0; output `$S/logs/perf.txt`.
- **E4** (2026-12-09T19:29:25Z): `timeout 300 bats --timing test/scripts/questions-counts.bats`, twice, cwd the worktree, exit 0 both; output `$S/logs/bats-timing.txt`.

---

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

## Claims Requiring Attention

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
- Success criterion (restated verbatim): A report saved to docs/reviews/code-fact-check-submitted-claims-2026-12-09-counts-refusal.md with Commit: 4cdad66f at the top, containing a `## Submitted Claims` section that verdicts each claim below per the code-fact-check skill.
- Answered: yes; all 5 submitted claims verdicted (as claims 11-15, with 11 and 13 split), every verdict executed.
- Out of scope: harvesting new claims; docs/reviews/ artifacts other than this report.
- Escalate: Claim 13a (Incorrect) to performance-reviewer, whose endorsement should name the tab substitution as an added per-file cost.
