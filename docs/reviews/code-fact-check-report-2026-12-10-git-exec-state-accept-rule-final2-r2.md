Commit: 35f2a398

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule`, branch `feat/git-exec-state-accept-rule`)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 35f2a398; focus on `scripts/lib/git-exec-state.sh:107-250`, the reader lib's new comments, `skills/dev-cycle/SKILL.md` 7c and step-9 rider, research doc section 8 and the accept-rule research doc, commits e898d91d and b1ac2e78. Final confirming pass 2, replicate r2.
**Checked:** 2026-12-10
**Total claims checked:** 32
**Summary:** 25 verified, 5 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read first; no claim below matches a logged pattern (every symbol named in the scoped comments greps to a definition).

Execution provenance (used by every `executed` claim):

- **X1 (suite):** `cd /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule && TMPDIR=$S timeout 600 bats test/scripts/git-exec-state.bats`, cwd the worktree, exit 0, 2026-12-10T09:28:02Z; 12/12 ok. Output: `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc2/bats.log`.
- **X2 (probes):** `timeout 300 bash $S/probe.txt $S` ($S the scratch dir), cwd a fresh `mktemp -d` repo under $S (created and entered in the script, aborting otherwise), exit 0, 2026-12-10T09:28:58Z. Script `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc2/probe.txt`, output `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/fc2/probe.log`. It runs the branch's `scripts/dev-cycle.sh` (`--git-exec-baseline Q-001`, `--check-answer Q-001`) on five scenarios: E1 an entry added only by a merge's own resolution, E1b an entry filed on a side branch then merged, E2 an OPEN entry with a later fenced `**Needs:** … **Status:** ANSWERED` line under check_answer's row 17, E3 a bare `### Q-001` inside a fence, E4 an answers-file `Q-001: 1` closed by the cycle as `[1]`, E5 a Status field that is not last on the Needs line.
- **X3 (sizes):** `git diff --numstat BASE C -- . ':!docs'` summed (added + deleted) for C in 82c52102, 3797b4fa, e898d91d, b1ac2e78, BASE `refs/heads/main` (4d7dacc0) and each commit's merge base, cwd the worktree, exit 0, 2026-12-10 (same session). Results: 82c52102 699 (vs its merge base e9e38cce), 3797b4fa 697, e898d91d 723, b1ac2e78 733, 35f2a398 733.
- **X4 (FP grep):** `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'denylist|allowlist|free.?text|prose|shape|answer|default.?allow|parse' | wc -l`, cwd the worktree, exit 0, 2026-12-10: 33 (also 33 on main's blob).

X3 and X4 outputs were printed to the session only, not captured to a file; their numbers are recorded above.

---

## Claim 1: "the entry's Needs line ends `**Status:** ANSWERED` (read here too, because row 17 skips before `check_answer`'s open test: final pass 1, R1)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:173`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Legibility-target:** for-author
**Verification mode:** executed
**Scope:** Covers which lines ges_baseline's Status test reads; does not establish whether a contrived entry with such a second Needs line could reach the cycle without a hostile author (S1).

The test is not limited to the entry's Needs (header) line. It greps every `L` record of the entry, fenced lines included, for any line that starts `**Needs:**` and ends ANSWERED:

```bash
# scripts/lib/git-exec-state.sh:225-226
  grep -qE $'^L\t[0-9]+\t\\*\\*Needs:\\*\\* .*\\*\\*Status:\\*\\* ANSWERED[ \t]*$' <<<"$a" \
    || { ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch"; return; }
```

GES_ENTRY_AWK emits an `L` record for every line inside the entry, fenced or not (`{ o[++n] = "L\t" NR "\t" $0 }`, `scripts/lib/git-exec-state.sh:135`). ANSWER_AWK by contrast reads only the first unfenced `**Needs:**` line (`!header && /^\*\*Needs:\*\*/ { header = 1; …`, `scripts/lib/dev-cycle-read.sh:1197`). X2's E2 filed an entry whose header reads `**Status:** OPEN` and whose body holds a fenced `**Needs:** you: fyi · **Status:** ANSWERED` line, then added `Q-001: seen` and two answers files that disagree (row 17). `--check-answer` printed `skip Q-001: docs/human-author/answers-a.txt:1 reads keep but docs/human-author/answers-b.txt:1 reads unrecognized` and `--git-exec-baseline Q-001` printed `baseline written: …` for an entry that is OPEN. Precise version: "some line of the entry starting `**Needs:**`, fenced or not, ends `**Status:** ANSWERED`". In the ordinary single-Needs-line entry the mechanism holds (X1 test 7, lines 189-191, refuses the OPEN row-17 case).

**Evidence:** `scripts/lib/git-exec-state.sh:128-137`, `scripts/lib/git-exec-state.sh:224-226`, `scripts/lib/dev-cycle-read.sh:1197-1205`, probe.log (E2)

---

## Claim 2: Rule 2: every non-blank added line reads ok (blanks, optional `- `, optional `ID:` any case, optional trailing `(from docs/human-author/answers-...:N)`, then seen/[1]/keep); the listed objection shapes decline; "Added means the multiset difference…"; Status normalised; "Fenced lines and the heading line count"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers reads_ok, GES_ADDED_AWK's multiset comparison, the Status normalisation and the heading/fenced L records as exercised by X1 test 6; does not establish the strip of a `(from …)` close whose path holds a `)` (the regex `[^)]*` stops there, so such a close declines).

`reads_ok` is exactly the stated prefix/suffix rule:

```awk
# scripts/lib/git-exec-state.sh:116-118
function reads_ok(l) { sub(/^[ \t]*(- )?/, "", l); if (toupper(substr(l, 1, length(id) + 1)) == id ":") l = substr(l, length(id) + 2)
  sub(/[ \t]*\(from docs\/human-author\/answers-[^)]*:[0123456789]+\)[ \t]*$/, "", l)
  gsub(/^[ \t]+|[ \t]+$/, "", l); l = tolower(l); return l == "seen" || l == "[1]" || l == "keep" }
```

The multiset: `FNR == NR { c[k]++; next }` / `c[k] > 0 { c[k]--; next }` (`:145-146`), with the Needs line's trailing ANSWERED rewritten to OPEN on both sides (`:144`). The heading line is an `L` record (`if (inside) o[++n] = "L\t" NR "\t" $0`, `:132`), and fenced lines are recorded (`:135`). X1 test 6 runs every listed shape (`1. **Answer:** [2]`, `#### Answer: [2]`, `**Reply:** [2]`, `No, revert this.`, a table row, `Q‑001: [2]` with U+2011) to `declined: … questions.md:8`, the accepting forms to `baseline written`, the rewritten Needs line and the heading to a decline, all passing.

**Evidence:** `scripts/lib/git-exec-state.sh:115-150`, `test/scripts/git-exec-state.bats:124-162`, bats.log

---

## Claim 3: Rule 3: "Every answers-file line on main naming the ID (any case, each run of hyphens and non-ASCII bytes folded to one `-` …), and every line continuing one (up to a blank line or one starting with a question ID), reads ok. A bare `ID:` line reads nothing, so it declines."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:175`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers GES_FILE_AWK and ges_names over every `answers-*` file on main; does not establish reading of an objection that neither names the ID nor continues such a line (a stated residual).

```awk
# scripts/lib/git-exec-state.sh:155-159
{ sub(/\r$/, ""); fence($0); t = $0; sub(/^[ \t]*(- )?/, "", t) }
pend && (t ~ /^[ \t]*$/ || ges_ids(t) ~ /^Q-[0123456789]+/) { pend = 0 }
ges_names($0) { pend = 1 }
pend && !bad && !reads_ok($0) { bad = NR }
END { if (odd) print "odd " odd " " oddwhy; else if (infence) print "unbalanced " fline; else if (bad) print bad }
```

`ges_ids` folds `(-|[\200-\377])+` to `-` after `toupper` (`:119`). A bare `Q-001:` leaves an empty string, which is not seen/[1]/keep. X1 test 7 passes the lower-case, U+2011, soft-hyphen, continuation, fenced and bare-ID cases to a decline.

**Evidence:** `scripts/lib/git-exec-state.sh:119-120`, `scripts/lib/git-exec-state.sh:154-159`, `test/scripts/git-exec-state.bats:163-178`, bats.log

---

## Claim 4: Rule 4: "The entry's unfenced hash lines (identical copies count once) carry the current hash"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers the H-record extraction and comparison in ges_baseline; does not establish anything about hash lines outside the entry.

`!f && match($0, /Git exec state hash: [0-9a-f]+/) { … if (length(v) == 64) o[++n] = "H\t" v }` (`scripts/lib/git-exec-state.sh:136`); then `hs="$(sed -n 's/^H\t//p' <<<"$a" | sort -u)"`, refusing none or more than one distinct value and comparing with the fresh hash (`:236-241`).

**Evidence:** `scripts/lib/git-exec-state.sh:136`, `scripts/lib/git-exec-state.sh:236-241`

---

## Claim 5: Design option A: "`git log -G` lists the non-merge commits whose diff adds or removes a `### ID` heading line …; the newest one that holds the entry while none of its parents does is the filing"; "A move in one commit (the archive step) is not a filing, because the parent holds the entry."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:184`, `docs/working/research-2026-12-07-git-exec-state-c2.md:191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers ges_filed's candidate list and parent test with git 2.39.5; does not establish `git log` behaviour of other git versions for merges under `-G`.

```bash
# scripts/lib/git-exec-state.sh:177-183
  mapfile -t cs < <(git log --no-textconv --no-ext-diff --format=%H -G"^### $GES_ID([[:blank:]]|\$)" "$MAIN_SHA" -- docs/working/questions.md docs/working/questions-archive.md && echo ok)
  …
    for p in $ps ""; do [[ -n "$p" ]] || { GES_OUT="$f"; return 0; }; ges_at "$p" || return 1; [[ -z "$GES_OUT" ]] || break; done
```

X2: E1 (an entry added only in a merge commit) refused with `no commit on the default branch files Q-001`, so the merge was not a candidate; E1b (filed on a side branch, then merged) wrote the baseline. X1 test 6 (lines 159-161) archives the entry in one commit and still writes.

**Evidence:** `scripts/lib/git-exec-state.sh:176-185`, probe.log (E1, E1b), bats.log

---

## Claim 6: Other choices: `LABEL_AWK` reverted and main's `ANSWER_AWK` unchanged; `GES_SEEN_OPT`, `GES_SEEN_AWK`, `ges_objection` gone; an odd questions file at the filing commit refuses; "A CRLF file is read, its line-end CRs dropped"; "`seen.` declines"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:195-200`
**Type:** Staleness / Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers the symbols' absence and GES_ENTRY_AWK's CR/odd handling; does not establish anything about ANSWER_AWK beyond the branch diff touching only comments and GATE_CODE in the reader lib.

`git grep -n 'GES_SEEN\|ges_objection\|LABEL_AWK' -- scripts test skills` returns nothing (paraphrased — no quote available because the claim covers absence of code). The branch diff of `scripts/lib/dev-cycle-read.sh` changes only the GATE_CODE regex and comment lines (paraphrased — no quote available because the claim is about the shape of a diff, summarised from `git diff refs/heads/main...HEAD -- scripts/lib/dev-cycle-read.sh`). GES_ENTRY_AWK opens with `{ sub(/\r$/, "") }` (`scripts/lib/git-exec-state.sh:129`), and ges_entry refuses `odd`, `unbalanced`, `dup` and `quoted` (`:167`), which ges_filed propagates. `seen.` leaves `seen.` after reads_ok's trims, not equal to `seen`.

**Evidence:** `scripts/lib/git-exec-state.sh:116-118`, `scripts/lib/git-exec-state.sh:129`, `scripts/lib/git-exec-state.sh:167`

---

## Claim 7: Residuals: a pure deletion does not decline; an ID in full-width digits, without its hyphen or with a leading zero is not read in answers files "(`check_answer` does not read them either)"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:204-206`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers GES_ADDED_AWK's one-sided difference, ges_names' exact compare and ANSWERS_FILE_AWK's `^Q-[0-9]+:` match; does not establish other ID spellings.

GES_ADDED_AWK only reports current lines left over after the filed multiset (`c[k] > 0 { c[k]--; next }`, `scripts/lib/git-exec-state.sh:146`), so a removed filed line produces nothing. `ges_names` compares a whole `Q-[0123456789]+` match with `id` (`:120`), so `Q-0451` is not `Q-451`, and a full-width digit run folds into the hyphen run, leaving no digits. ANSWERS_FILE_AWK uses `match(t, /^Q-[0123456789]+:/)` with the ID compared exactly by check_answer (`scripts/lib/dev-cycle-read.sh:1255`, `[[ "$id" == "$a" ]]`).

**Evidence:** `scripts/lib/git-exec-state.sh:119-120`, `scripts/lib/git-exec-state.sh:142-150`, `scripts/lib/dev-cycle-read.sh:1250-1262`

---

## Claim 8: "Rider (brief criterion 9): added, two lines in step 9 of `skills/dev-cycle/SKILL.md`."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:211`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers the rider's placement and size; its content is Claim 28.

The diff replaces `all day):` with `all day). So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the` and adds `local date and the branch name UTC: look for an iteration in the file of its local date, not its branch's date:` (`skills/dev-cycle/SKILL.md:1265-1266`), under `### 9. Record and land` (`:1116`).

**Evidence:** `skills/dev-cycle/SKILL.md:1116`, `skills/dev-cycle/SKILL.md:1262-1266`

---

## Claim 9: "697 code lines against main at 3797b4fa (`git diff --numstat refs/heads/main -- . ':!docs'`), under the ~800 limit; 699 at 82c52102."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:215`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the counts as added plus deleted lines; for 82c52102 the count holds against its own merge base (e9e38cce), not today's main.

X3: 3797b4fa gives 636 added + 61 deleted = 697 against `refs/heads/main`; 82c52102 gives 699 against its merge base (paraphrased — no quote available because the evidence is command output, recorded in the provenance block).

**Evidence:** X3 (provenance block above)

---

## Claim 10: "Review pass 1's fixes: see the review record in `docs/working/research-2026-12-09-git-exec-state-accept-rule.md`."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:215`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Legibility-target:** for-author
**Verification mode:** static
**Scope:** Covers the pointed-to file's content at 35f2a398; does not establish whether a review record exists elsewhere (docs/reviews holds rubrics, which the pointer does not name).

The target file has no review record: its `## Review` section is a placeholder.

```markdown
# docs/working/research-2026-12-09-git-exec-state-accept-rule.md:24-26
## Review

(Filled in by the review-fix loop below.)
```

Neither pass's fixes, nor the 723 and 733 sizes, appear in it. A reader following the pointer finds nothing. Fix: fill the section, or point at the rubrics and commits e898d91d and b1ac2e78.

**Evidence:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:1-26`

---

## Claim 11: "Failure-pattern grep: `rg … ` matched 33 lines; FP-033 (a substring denylist misses its subject) and FP-197 (an answers-file parser passed over lines it did not model) …"; "Dispatched at: 0eff7593"

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:3-7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the grep count and the two entries' gist and the commit's existence; does not establish that 0eff7593 was the dispatch commit.

X4 prints 33. The entries read `- **FP-033** 2026-07-21 symptom:substring-denylist-misses-pathlib-pickle-getattr cause:guard-misses-subject fix:structural-parse` (`docs/failure-patterns.md:175`) and `- **FP-197** 2026-11-26 symptom:answers-file-parser-passed-over-any-line-whose-last-column-was-slug-shaped… cause:fail-open fix:rekey-the-guard` (`docs/failure-patterns.md:339`). `git cat-file -t 0eff7593` prints `commit`.

**Evidence:** `docs/failure-patterns.md:175`, `docs/failure-patterns.md:339`, X4

---

## Claim 12: Pre-mortem bypass families 1-5 and their "(tested…)" notes (twelve A19 shapes, a table row, `seen, but revert it`; another route; rewritten Needs line; heading quoted in a fence at the filing commit; re-filing with an answer declines; answers-file lines fenced or not; a fault refuses)

**Location:** `docs/working/research-2026-12-09-git-exec-state-accept-rule.md:17-21`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers that a passing test exercises each named case; does not establish that the twelve A19 shapes are exactly the predecessor rubric's list (the test lists 22 shapes, a superset by its comment).

X1 tests 6 and 7 pass. They hold: the shape loop (`test/scripts/git-exec-state.bats:127-133`), an earlier-commit objection (`:145-147`), `sed -i 's/fyi/judgment/'` on the Needs line (`:148-149`), a `### Q-002 · y` fenced at the filing commit refusing `(quoted)` (`:152-158`), an entry filed already ANSWERED declining `no line added` (`:141-144`), fenced and unfenced answers-file objections (`:170-178`), and an unclosed fence refusing (`:192-194`).

**Evidence:** `test/scripts/git-exec-state.bats:124-195`, bats.log

---

## Claim 13: "lib/git-exec-state.sh's GES_ENTRY_AWK copies the heading rule, entry end and the "quoted" refusal; its GES_ADDED_AWK and ges_baseline read the Status only at the Needs line's end (narrower, so they refuse or decline more)"

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1165`
**Type:** Architectural / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Legibility-target:** for-author
**Verification mode:** executed
**Scope:** Covers the GES copies against ANSWER_AWK on the quoted refusal and the Status read; does not establish the build-loop copies named in the same comment.

Two parts are broader than "copies" and "narrower" say. (a) GES_ENTRY_AWK's quoted rule adds a bare ID heading inside a fence: `infence && (/^### Q-[0123456789]+ / || ((h = substr($0, 5)) == id && substr($0, 1, 4) == "### ")) { quoted = 1 }` (`scripts/lib/git-exec-state.sh:130`), while ANSWER_AWK's is `infence && /^### Q-[0123456789]+ /` (`scripts/lib/dev-cycle-read.sh:1195`). X2 E3: `--check-answer` read `unrecognized Q-001` while the baseline refused `(quoted)`. That is stricter, consistent with "refuse more". (b) ges_baseline reads the Status at the end of any `**Needs:**`-prefixed line in the entry, fenced included (Claim 1), so for an OPEN header with a later ANSWERED Needs line it is looser than ANSWER_AWK: X2 E2 wrote a baseline. When the Status field sits mid-line the narrower read holds (X2 E5: check_answer `unrecognized Q-001`, baseline refused `not marked ANSWERED`). Precise version: "a copy of the quoted refusal that also refuses ID's bare heading in a fence; the Status read only at the end of a line starting `**Needs:**` (any such line in the entry)".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1163-1165`, `scripts/lib/dev-cycle-read.sh:1188-1205`, `scripts/lib/git-exec-state.sh:130`, `scripts/lib/git-exec-state.sh:225`, probe.log (E2, E3, E5)

---

## Claim 14: "lib/git-exec-state.sh's ges_baseline matches rows 17 to 19 by their wording (a reworded row refuses there; git-exec-state.bats holds rows 17 and 19)."

**Location:** `scripts/lib/dev-cycle-read.sh:1371-1372`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the two case patterns against rows 17-19's printed text and the tests; does not establish a test for row 18 (none exists, and none is claimed).

```bash
# scripts/lib/git-exec-state.sh:213-215
    "skip $1: its entry in docs/working/questions"*" reads "*" but docs/human-author/answers-"*) ;;
    "skip $1: docs/human-author/answers-"*" reads "*" but docs/human-author/answers-"*" reads "*) ;;
    *) out="${out#"skip $1: "}"; ges_refuse "${out//$'\n'/ }"; return ;;
```

Row 17 prints `skip $a: $src reads $fr but $p:$l reads $res`; rows 18 and 19 print `skip $a: its entry in $where reads … but $p:$l…` / `… but $src reads $fr` (`scripts/lib/dev-cycle-read.sh:1523`, `:1526`, `:1530`). Any other wording falls to `*)` and refuses. The test exercises row 17 at `test/scripts/git-exec-state.bats:185-188` and row 19 at `:170` (entry `seen` = unrecognized, file `[2]` = drop, the row-19 condition `"$hit" != open && "$hit" != "$fr" && "$fr" != unrecognized`), both passing under X1.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1352-1354`, `scripts/lib/dev-cycle-read.sh:1519-1531`, `scripts/lib/git-exec-state.sh:209-216`, bats.log

---

## Claim 15: "0 when a plain cycle record (rawfile: the reader lib) holds a hash line."

**Location:** `scripts/lib/git-exec-state.sh:107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers ges_recorded; does not establish that a fenced hash line in a record is excluded (it is not: the grep reads any line).

`ges_recorded() { local f; for f in docs/working/cycles/cycle-*.md; do rawfile "$f" && grep -qE "$GES_HASHLINE [0-9a-f]{64}([^0-9a-f]|\$)" -- "$f" && return 0; done; return 1; }` (`scripts/lib/git-exec-state.sh:108`); `rawfile` requires a regular file whose realpath is under ROOT_REAL (`scripts/lib/dev-cycle-read.sh:162`).

**Evidence:** `scripts/lib/git-exec-state.sh:108`, `scripts/lib/dev-cycle-read.sh:162`

---

## Claim 16: reads_ok: "after blanks, an optional "- " and an optional "ID:" (any case), and without a trailing "(from docs/human-author/answers-...:N)" (how the cycle closes an entry an answers file answered; that file line is read too), all that is left is seen, [1] or keep (any case); anything else, "seen, but revert it" or a bare "No." included, does not."

**Location:** `scripts/lib/git-exec-state.sh:109-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers reads_ok and the cycle's close-line shape; does not establish a close whose answers-file name contains `)` (not stripped, so it declines) or `- ` followed by extra blanks before `ID:` (the ID is then not stripped).

The function is quoted under Claim 2 (`:116-118`). The cycle's close is `Q-NNN: [N] (from PATH:LINE)` (`skills/dev-cycle/SKILL.md:1010`; rebuilt by `file_cleared`, `r="$1: [$n] (from ${raw#"$r from "})"`, `scripts/build-loop.sh:3062`), and a keep close is `[1]`, which reads ok. "That file line is read too": ges_files runs GES_FILE_AWK over every answers file (`scripts/lib/git-exec-state.sh:192-196`). X1 test 7 lines 182-184 write a baseline for the close line; test 6 declines `seen, but revert it` and `No, revert this.`.

**Evidence:** `scripts/lib/git-exec-state.sh:115-118`, `scripts/build-loop.sh:3048-3064`, `skills/dev-cycle/SKILL.md:1008-1012`, bats.log

---

## Claim 17: "ges_names: the line names ID, in any case, each run of hyphens and non-ASCII bytes (a Unicode hyphen, a soft hyphen) read as one "-"."

**Location:** `scripts/lib/git-exec-state.sh:112-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers ges_ids/ges_names under `LC_ALL=C` mawk (main_file runs `env LC_ALL=C awk`); does not establish behaviour under a multibyte locale.

`function ges_ids(l) { l = toupper(l); gsub(/(-|[\200-\377])+/, "-", l); return l }` (`scripts/lib/git-exec-state.sh:119`). X1 test 7 lines 175-176 (U+2011 and U+00AD) decline, with awk resolving to `/usr/bin/mawk`.

**Evidence:** `scripts/lib/git-exec-state.sh:119-120`, `scripts/lib/dev-cycle-read.sh:611`, bats.log

---

## Claim 18: GES_ENTRY_AWK: "the heading rule and entry end copied from ANSWER_AWK … "L<TAB>NR<TAB>LINE" per line, the heading and fenced ones too, and "H<TAB>HASH" per unfenced hash line, after an "E" line; else "odd ...", "unbalanced N" (the whole file is refused, entry or not) … or "dup" (two entries); nothing when FILE holds no entry ID."

**Location:** `scripts/lib/git-exec-state.sh:122-126`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers the record format, the heading rule and entry end against ANSWER_AWK's `heading()` and `/^(#|##|###) /`, and the END cases; the quoted rule is Claim 19.

```awk
# scripts/lib/git-exec-state.sh:132-137
!f && substr($0, 1, 4) == "### " { h = substr($0, 5); inside = (h == id || index(h, id " ") == 1 || index(h, id "\t") == 1); heads += inside; if (inside) o[++n] = "L\t" NR "\t" $0; next }
!f && /^(#|##) / { inside = 0; next }
!inside { next }
{ o[++n] = "L\t" NR "\t" $0 }
!f && match($0, /Git exec state hash: [0-9a-f]+/) { v = substr($0, RSTART + 21, RLENGTH - 21); if (length(v) == 64) o[++n] = "H\t" v }
END { if (odd) print "odd " odd " " oddwhy; else if (infence) print "unbalanced " fline; else if (quoted) print "quoted"; else if (heads > 1) print "dup"; else if (heads) { print "E"; for (i = 1; i <= n; i++) print o[i] } }
```

This matches ANSWER_AWK's `heading()` test (`h == id || index(h, id " ") == 1 || index(h, id "\t") == 1`) and its `/^(#|##|###) / { inside = 0 }` end (`scripts/lib/dev-cycle-read.sh:1189-1196`).

**Evidence:** `scripts/lib/git-exec-state.sh:128-137`, `scripts/lib/dev-cycle-read.sh:1188-1196`

---

## Claim 19: ""quoted" (ANSWER_AWK's rule: a question heading inside a fence, or ID's bare heading there)"

**Location:** `scripts/lib/git-exec-state.sh:124-125`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Legibility-target:** for-author
**Verification mode:** executed
**Scope:** Covers the attribution of both triggers to ANSWER_AWK; does not dispute the code's behaviour, which matches the two listed triggers.

The code refuses both triggers (`scripts/lib/git-exec-state.sh:130`, quoted in Claim 13). Only the first is ANSWER_AWK's rule: `infence && /^### Q-[0123456789]+ / { if (!qline) qline = NR; inside = 0 }` (`scripts/lib/dev-cycle-read.sh:1195`). A bare `### Q-001` in a fence has no trailing space, so ANSWER_AWK does not refuse it. X2 E3: `--check-answer` printed `unrecognized Q-001` and the baseline printed `refuse baseline: docs/working/questions.md at 7be849e60ed0 is not read (quoted)`. Precise version: "ANSWER_AWK's rule (a question heading inside a fence), plus ID's bare heading there".

**Evidence:** `scripts/lib/git-exec-state.sh:130`, `scripts/lib/dev-cycle-read.sh:1195`, probe.log (E3)

---

## Claim 20: GES_ADDED_AWK: ""ok" when a non-blank line was added (beyond the filed copies of it) and every such line reads ok; the first that does not, as its line number; nothing when none was added. A Needs line's Status ANSWERED reads as OPEN on both sides, so marking the entry answered adds no line."

**Location:** `scripts/lib/git-exec-state.sh:138-140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the program's three outputs and the normalisation; does not establish the normalisation when the filed `OPEN` carried trailing blanks (only the current side's trailing blanks are absorbed, so that pair would differ).

```awk
# scripts/lib/git-exec-state.sh:143-150
$1 != "L" { next }
{ t = $0; sub(/^[^\t]*\t[^\t]*\t/, "", t); k = t; if (k ~ /^\*\*Needs:\*\* .*\*\*Status:\*\* ANSWERED[ \t]*$/) sub(/ANSWERED[ \t]*$/, "OPEN", k) }
FNR == NR { c[k]++; next }
c[k] > 0 { c[k]--; next }
t ~ /^[ \t]*$/ { next }
!reads_ok(t) { print $2; bad = 1; exit }
{ ok = 1 }
END { if (!bad && ok) print "ok" }
```

ges_baseline maps the empty result to `declined: no line added …` (`:231-232`). X1 test 6 lines 139-140 and 141-144 hit it.

**Evidence:** `scripts/lib/git-exec-state.sh:142-150`, `scripts/lib/git-exec-state.sh:228-232`, bats.log

---

## Claim 21: GES_FILE_AWK: "the first line that names ID (ges_names), or continues one (the next lines up to a blank one or one starting with a question ID), and does not read ok, as its line number; fenced lines too. Nothing when there is none."

**Location:** `scripts/lib/git-exec-state.sh:151-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the program (quoted under Claim 3); "starting with a question ID" is after blanks and an optional `- `, with ges_ids folding; does not establish anything beyond that.

`fence($0)` is called for its refusal side effects but its result is not used to skip lines (`scripts/lib/git-exec-state.sh:155`), so fenced lines are read. X1 test 7 line 178 (fenced) declines at line 2; lines 179-181 end the continuation at `Q-002:` and write a baseline.

**Evidence:** `scripts/lib/git-exec-state.sh:154-159`, `test/scripts/git-exec-state.bats:177-181`, bats.log

---

## Claim 22: "ges_entry COMMIT FILE: entry GES_ID's records (GES_ENTRY_AWK) in FILE at COMMIT, into GES_OUT (none for an absent file); 1 with GES_WHY when it cannot be read."

**Location:** `scripts/lib/git-exec-state.sh:160-161`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers ges_entry's four exits; the read's failure detection relies on dev-cycle.sh's global `set -o pipefail`, inherited by ges_run's subshell.

`[[ -n "$m" ]] || return 0` for an absent path; a non-blob mode, a failed `git cat-file … | awk` and any `odd`/`unbalanced`/`dup`/`quoted` output set GES_WHY and return 1 (`scripts/lib/git-exec-state.sh:163-167`).

**Evidence:** `scripts/lib/git-exec-state.sh:162-168`, `scripts/dev-cycle.sh:115`

---

## Claim 23: ges_filed: "as the newest commit reachable from main that holds it while none of its parents does holds it. … Merges are not listed: an entry that only a merge's own conflict resolution added is not found, so this refuses, or counts from an older filing of the ID. 1 with GES_WHY when no commit files it or a read fails. So an entry re-filed, or moved in two commits, counts from its newest filing."

**Location:** `scripts/lib/git-exec-state.sh:172-175`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the merge wording (A14's fix) and the candidate walk; "newest" is `git log`'s default order (commit date), and the older-filing branch was traced, not executed.

X2 E1, an entry added only in a merge, refused: `refuse baseline: the entry as filed could not be read: no commit on the default branch files Q-001`. If an older filing commit of the same ID were in the list, the loop would take it, since it holds an entry and its parents do not (`scripts/lib/git-exec-state.sh:179-183`, quoted under Claim 5). Every `ges_at` or `git rev-parse "$c^@"` failure returns 1 with GES_WHY set (`:180-182`).

**Evidence:** `scripts/lib/git-exec-state.sh:176-185`, probe.log (E1, E1b)

---

## Claim 24: "ges_files ID: the first answers-file line on main GES_FILE_AWK flags, as "PATH:LINE", or "none" (exit 0); any other exit is a fault (2 printing why; a death in the subshell too). Every answers file, no Opened: window: a line can only decline."

**Location:** `scripts/lib/git-exec-state.sh:186-187`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers ges_files' outputs and ges_baseline's handling; a death (set -u) in the subshell was traced, not executed.

```bash
# scripts/lib/git-exec-state.sh:189-197
  local ents=() e p; answers_index || { echo "$ANS_WHY"; return 2; }
  [[ ${#ANS_BAD[@]} -eq 0 ]] || { echo "an answers file cannot be read, and it may object: ${ANS_BAD[0]#*$'\t'}"; return 2; }
  …
    main_file "$p" "$(printf 'BEGIN { id = "%s" }' "$1")$GES_OK_AWK$GES_FILE_AWK" || { echo "$FILE_WHY"; return 2; }
    [[ -z "$FILE_OUT" ]] || { printf '%s:%s\n' "$p" "$FILE_OUT"; return 0; }
  done
  echo none
```

The caller refuses unless the exit is 0 with output (`l="$(ges_files "$1")" && rc=0 || rc=$?` / `[[ "$rc" -eq 0 && -n "$l" ]] || { ges_refuse …`, `:233-234`). ANS_BAD is read with no date filter. X1 test 7 line 192-194 refuses on an unclosed fence.

**Evidence:** `scripts/lib/git-exec-state.sh:188-198`, `scripts/lib/git-exec-state.sh:233-235`, bats.log

---

## Claim 25: ges_baseline: "write the baseline only when entry ID is ANSWERED on main's commit …, a line was added … every added line reads seen, [1] or keep (GES_ADDED_AWK), so does every answers-file line naming ID (GES_FILE_AWK), and its hash lines (identical copies count once) carry the current hash. check_answer's conflict rows (17 to 19 …) go on to that reading. One line, exit 0: written, changed again, declined …, or refuse"

**Location:** `scripts/lib/git-exec-state.sh:199-204`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the order of gates in ges_baseline and its four line shapes; "ANSWERED on main's commit" carries Claim 28's caveat about which line is read.

The gates run in the stated order (`scripts/lib/git-exec-state.sh:209-244`), and every path echoes one line and returns (`ges_refuse`, `ges_decline`, `changed again: …`, `baseline written: $h`). ges_run turns a death into `refuse baseline: the state was NOT checked: the check stopped …` (`:247-249`). X1 tests 6, 7 and 9 hit each shape.

**Evidence:** `scripts/lib/git-exec-state.sh:199-249`, bats.log

---

## Claim 26: "check_answer's conflict rows skip before its open test, so the Status is read here too (end of the Needs line)."

**Location:** `scripts/lib/git-exec-state.sh:224`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Legibility-target:** for-author
**Verification mode:** executed
**Scope:** Covers why the check exists and which lines it reads; does not establish whether an honest entry ever carries a second `**Needs:**` line.

The first half holds: row 17's skip is inside check_answer's file-line loop, before the final `if [[ -n "$src" && "$hit" == open ]]` (`scripts/lib/dev-cycle-read.sh:1523`, `:1536`). Rows 18 and 19 need H answered, so only row 17 reaches this for an open entry. The parenthetical "end of the Needs line" is narrower than the code. Any `L` record starting `**Needs:**`, fenced included, satisfies the grep, and X2 E2 wrote a baseline for an entry whose header is OPEN (details under Claim 1). Precise version: "(the end of a line in the entry starting `**Needs:**`)".

**Evidence:** `scripts/lib/git-exec-state.sh:224-226`, `scripts/lib/dev-cycle-read.sh:1519-1536`, probe.log (E2)

---

## Claim 27: Section 7c skill text: the baseline mode "reads no fenced hash line"; "accepts only when every non-blank line added to the entry since the commit that filed it reads `seen`, `[1]` or `keep` (optionally after `- ` and `Q-NNN:`, or before the `(from PATH:LINE)` of a file answer's close), and so does every answers-file line naming the ID or continuing one"; "When `--check-answer` reads the open entry from an answers file (`keep Q-NNN from PATH:LINE`), close it as step 7 closes a file answer and land it with `--file-answered`; a file's `seen` reads `unrecognized` and stays open"

**Location:** `skills/dev-cycle/SKILL.md:447`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the rule summary and the file-answer route's two readings; does not establish that a file line `check_answer` reads as keep is accepted by the baseline. It is not unless the line is exactly seen/[1]/keep: X2 E4 closed a file `Q-001: 1` as `[1]` (check_answer then `keep Q-001`) and the baseline declined at `answers-c.txt:1`, consistent with the sentence's own "and so does every answers-file line".

The H record is only for unfenced lines (`!f && match(…)`, `scripts/lib/git-exec-state.sh:136`). A file `seen` is read by OPTION_AWK as `unrecognized` (`if (!match(s, /^(1|2|3|keep|drop|done)/)) return "unrecognized"`, `scripts/lib/dev-cycle-read.sh:1178`), and check_answer prints `unrecognized Q-NNN from …`, which ges_baseline refuses as not ANSWERED (`*" $1 from "*`, `scripts/lib/git-exec-state.sh:212`). The close line built by step 7 reads ok (Claim 16; X1 test 7 lines 182-184).

**Evidence:** `skills/dev-cycle/SKILL.md:446-448`, `scripts/lib/git-exec-state.sh:136`, `scripts/lib/git-exec-state.sh:210-216`, `scripts/lib/dev-cycle-read.sh:1173-1186`, probe.log (E4), bats.log

---

## Claim 28: Step-9 rider: "So a day's file holds iterations past UTC midnight (before it, east of UTC), because the file takes the local date and the branch name UTC"

**Location:** `skills/dev-cycle/SKILL.md:1265-1266`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** static
**Scope:** Covers consistency with the skill's two dating rules; does not establish the cycle's actual branch-naming code.

The record is dated `date +%F`, local (`skills/dev-cycle/SKILL.md:1263`), and the worktree/branch name is `wt-dev-cycle-DATE-HHMM` "(UTC time; …)" (`:417`). West of UTC, an evening iteration's UTC branch date is the next day while the file keeps the local date; east of UTC an early-morning iteration's branch date is the previous day (paraphrased — no quote available because this is the arithmetic of the two quoted rules).

**Evidence:** `skills/dev-cycle/SKILL.md:416-417`, `skills/dev-cycle/SKILL.md:1262-1266`

---

## Claim 29: Commit e898d91d: "Size: 723 code lines against main"; "Filing commits: git log -G on the heading line, not -S"; "A1: ges_files prints "none" when no line objects; any other result or exit status, a death in its subshell included, refuses."

**Location:** `e898d91d` (commit message)
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the size (added + deleted, non-docs) and the two mechanism statements at HEAD; does not re-verify each listed test addition individually.

X3: e898d91d gives 662 + 61 = 723. The -G call is quoted under Claim 5, and the A1 handling under Claim 24.

**Evidence:** X3, `scripts/lib/git-exec-state.sh:177`, `scripts/lib/git-exec-state.sh:233-235`

---

## Claim 30a: Commit b1ac2e78: "Size: 733 code lines against main"; A10 "the entry's heading line is compared with the filed copy too"; A14, A15

**Location:** `b1ac2e78` (commit message)
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Verification mode:** executed
**Scope:** Covers the size, the heading L record, the merge comment and the reads_ok name; R1 and A12 are Claims 30b and 30c.

X3: 672 + 61 = 733 (unchanged at 35f2a398). The heading `L` record is at `scripts/lib/git-exec-state.sh:132`, with X1 test 6 lines 150-151 declining at line 3. `function reads_ok(l)` is at `:116`.

**Evidence:** X3, `scripts/lib/git-exec-state.sh:116`, `scripts/lib/git-exec-state.sh:132`, `scripts/lib/git-exec-state.sh:172-175`, bats.log

---

## Claim 30b: Commit b1ac2e78, R1: "ges_baseline reads the entry's Status itself (ANSWERED at the end of its Needs line), so check_answer's row 17, which skips before its open test, no longer lets an OPEN entry through; tested."

**Location:** `b1ac2e78` (commit message)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Legibility-target:** for-author
**Verification mode:** executed
**Scope:** Covers whether an OPEN entry can still pass through row 17; does not establish how likely such an entry shape is in an honest cycle (it needs a second `**Needs:**` line in the entry, fenced or not, ending ANSWERED).

The fix reads any line in the entry that starts `**Needs:**` (`scripts/lib/git-exec-state.sh:225`, quoted under Claim 1), not the entry's header. X2 E2 filed an entry whose header is `**Status:** OPEN` and whose body holds a fenced `**Needs:** you: fyi · **Status:** ANSWERED`, then added `Q-001: seen` and two disagreeing answers files. `--check-answer` printed the row-17 skip and `--git-exec-baseline Q-001` printed `baseline written: f1d795c6…`: an OPEN entry let through. The test added in b1ac2e78 (`test/scripts/git-exec-state.bats:189-191`) covers only the single-Needs-line shape. Fix: test only the first unfenced `**Needs:**` line, as ANSWER_AWK does, or narrow the claim.

**Evidence:** `scripts/lib/git-exec-state.sh:224-226`, `scripts/lib/dev-cycle-read.sh:1197-1205`, `test/scripts/git-exec-state.bats:189-191`, probe.log (E2), probe.txt

---

## Claim 30c: Commit b1ac2e78, A12: "the quoted refusal is ANSWER_AWK's rule (any question heading in a fence), tested at a filing commit; the reader lib's comment names the narrower Status read."

**Location:** `b1ac2e78` (commit message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Legibility-target:** for-author
**Verification mode:** executed
**Scope:** Covers the quoted rule and its test; the "narrower Status read" part carries Claim 13's caveat.

The refusal includes ANSWER_AWK's rule and adds ID's bare heading in a fence (`scripts/lib/git-exec-state.sh:130`; X2 E3, see Claim 19). The filing-commit test is `test/scripts/git-exec-state.bats:152-158`, passing under X1.

**Evidence:** `scripts/lib/git-exec-state.sh:130`, `scripts/lib/dev-cycle-read.sh:1195`, `test/scripts/git-exec-state.bats:152-158`, probe.log (E3)

---

## Claims Requiring Attention

### Incorrect
- **Claim 10** (`docs/working/research-2026-12-07-git-exec-state-c2.md:215`): it points to "the review record" in `research-2026-12-09-git-exec-state-accept-rule.md`, whose `## Review` section is still the placeholder "(Filled in by the review-fix loop below.)". Fill it, or point at the rubrics and commits.
- **Claim 30b** (commit `b1ac2e78`, R1): "no longer lets an OPEN entry through" is refuted. The Status grep accepts any `**Needs:**`-prefixed line in the entry, fenced included, and X2 E2 wrote a baseline for an OPEN entry via row 17. Fix: read only the first unfenced `**Needs:**` line, and add that case to the test.

### Stale
- None.

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-07-git-exec-state-c2.md:173`): "the entry's Needs line" should say "a line in the entry starting `**Needs:**`, fenced or not" (or the code should narrow).
- **Claim 13** (`scripts/lib/dev-cycle-read.sh:1163-1165`): GES_ENTRY_AWK's quoted refusal is a superset of ANSWER_AWK's (it adds a fenced bare ID heading). The Status read is narrower only for a mid-line Status; it is looser for a second Needs line.
- **Claim 19** (`scripts/lib/git-exec-state.sh:124-125`): "ID's bare heading there" is GES's addition, not ANSWER_AWK's rule.
- **Claim 26** (`scripts/lib/git-exec-state.sh:224`): "(end of the Needs line)" means the end of any `**Needs:**` line in the entry.
- **Claim 30c** (commit `b1ac2e78`, A12): the quoted refusal is ANSWER_AWK's rule plus a bare ID heading.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below (first line "Commit: 35f2a398"), structured per the skill, every claim tagged with Legibility-target, ending with the Goal-Alignment Note.
- Answered: yes. 32 claim sections (Claims 1-29, plus 30a-30c split from one compound commit claim) cover all five areas the brief listed. The accept rule's core is confirmed by execution. Two Incorrect: R1's Status check reads any `**Needs:**` line, so an OPEN entry can still pass through row 17 (Claim 30b; probe E2), and the research doc points at an empty review record (Claim 10).
- Out of scope: code quality and S1-hostile shapes, for example a crafted row-20 close line that matches the row-18/19 case pattern (traced, not filed).
- Escalate: Claim 30b to the security/correctness critics. The fix is to read only the first unfenced Needs line, as ANSWER_AWK does.
- Decisions I made: I judged R1's gap a refuted mechanism (Incorrect) in the commit message but an imprecise qualifier (Mostly accurate) in the comments, because the comments describe the check and the commit claims the hole is closed. Sizes are counted as added plus deleted lines from numstat, which reproduces every quoted figure.
