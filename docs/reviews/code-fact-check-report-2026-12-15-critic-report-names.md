Commit: 40b5fa1d
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-critic-report-names (branch `fix/critic-report-names`)
**Scope:** partial, loop pass 2: commit 40b5fa1d only (`git diff 4fc5f9ac..40b5fa1d -- . ':!docs/reviews'`), plus its commit message; context read from main e832cdb4, 4fc5f9ac and the pass-1 records at 435b9d65
**Checked:** 2026-12-15
**Commit:** 40b5fa1d
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 41
**Summary:** 35 verified, 3 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). Claim 1 matches its recurring class "a specific measured value quoted from a checked-in artifact set that does not contain it" (first seen 2026-08-19). Per the orchestrator's instruction this run writes only this file, so the log is not updated here (see the Goal-Alignment Note).

Execution logs (all runs under `timeout`, all finished, no process left running), in `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/`:
- `bats.txt`: `timeout 300 bats test/skills/code-review-report-names.bats`, cwd the worktree, 2026-12-15T20:51:19Z, exit 0, `1..8`, all ok.
- `mutations.txt`: the same suite run on a copied tree (`skills/code-review`, `scripts/lib`, the bats file) with one mutation per run (M1 to M6), 2026-12-15T20:51:34Z, exit 0.
- `probes.txt`: `git check-ref-format` (git 2.39.5) on dot, underscore and `pr` branch names, plus `ownfile` and `pathform` called through `bash -c 'source scripts/lib/dev-cycle-read.sh && …'`, 2026-12-15T20:51:57Z, exit 0. Its last block, the regex probe, ran in zsh, which does not set `BASH_REMATCH`, so its empty captures are void. `regex.txt` replaces it.
- `regex.txt`: the gate's regex under `bash`, 2026-12-15T20:52:04Z, exit 0.
- `counts.txt` and `shapes.txt`: name counts over `git ls-tree --name-only e832cdb4 docs/reviews/`, 2026-12-15T20:52-20:53Z, exit 0.

---

## Claim 1: "`security-reviewer-review-2026-…-build-loop-u0a.md` (12 for u0a-u0c, 8 or 4 for later units)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:19`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the per-unit count of the four skill-named critic kinds (`security-reviewer-`, `performance-reviewer-`, `api-consistency-reviewer-`, `architecture-review-review-`) ending `build-loop-<unit>.md` on main e832cdb4. It does not dispute the row's shape or example, and it does not count `test-strategy-review-` or other kinds, which the row's "skill name as kind" excludes.
**Legibility-target:** for-author

The fix for pass-1 row C7 swapped "(6 per unit)" for a figure that is still wrong for most later units. Grouping by unit (`counts.txt`) gives 12 for each of `u0a`, `u0b` and `u0c` (correct). The later units have `u1a 4, u1b 4, u1c 11, u1d 10, u2a 4, u2a1 12, u2a2 8, u2a3 20, u2a3b 24, u2a3c 8, u2a4 4, u2b1a 4, u2b1a1 4, u2b1b 4, u2b2 4, u3a1 4`. So u1c, u1d, u2a1, u2a3 and u2a3b are neither 8 nor 4. For example, u1c has three passes for three critics and two for architecture:

```
api-consistency-reviewer-review-2026-10-05-build-loop-u1c.md
api-consistency-reviewer-review-2026-10-05-final-build-loop-u1c.md
api-consistency-reviewer-review-2026-10-05-i4-build-loop-u1c.md
architecture-review-review-2026-10-05-build-loop-u1c.md
architecture-review-review-2026-10-05-final-build-loop-u1c.md
…
```
(excerpt of the `git ls-tree` listing for u1c; the full group of 11 is in `counts.txt`, read)

The figure was copied from pass-1 fact-check claim 3 (435b9d65), which itself gave "8 for u1c, u1d, u2a1, u2a2, u2a3, u2a3b and u2a3c" without saving its count output. The number only illustrates the row, and nothing depends on it. Precise version: "12 for u0a-u0c, 4 to 24 for later units", or drop the count. This matches the hallucination log's recurring class of a measured value quoted from an artifact set that does not contain it.

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:19`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/counts.txt`

---

## Claim 2a: "Counted over main's `docs/reviews/`: 36 critic reports still have the date-only shape"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:23`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of `<kind>-review-YYYY-MM-DD.md` names on main e832cdb4. It does not establish which of them a review could still collide with.
**Legibility-target:** for-orchestrator-synthesis

`grep -E '^[a-z-]+-review-[0-9]{4}-[0-9]{2}-[0-9]{2}\.md$'` over the listing gives 36: api-consistency 8, architecture 5, performance 6, security 9, tech-debt-triage 5 and test-strategy 3 (`counts.txt`).

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/counts.txt`

---

## Claim 2b: "and the rest carry a slug, a pass label or both, in many orders (the rows above), most of them a loop's own"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:23`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the shape half: of 1,009 non-date-only critic names, 985 hold `build-loop` or a dated slug (`-YYYY-MM-DD-<letter>…`). It does not establish "most of them a loop's own", because a file name does not record whether a loop wrote it.
**Legibility-target:** for-orchestrator-synthesis

The shape half holds: per `shapes.txt`, 1009 names are not date-only, 233 hold `build-loop`, 949 hold a dated slug, and 24 hold neither (ad-hoc tags such as the row above's `q092b`). The "loop's own" half cannot be read from names. A dated slug is used both by build-loop brief stems and by out-of-loop `<date>-<branch-slug>` names. Paraphrased, no quote available because the claim is about the authorship of about 1,000 files, which their names do not record. Checking it would need each file's adding commit, sorted into build-loop merges and other commits.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/shapes.txt`

---

## Claim 3: "As first written the non-loop key was `<date>.<branch>`; review pass 1 (architecture A1) showed the gate's rubric reader groups dated rubrics by a `-` after the date, so the marker moved to `-_`."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:73`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the history (4fc5f9ac's `<date>.<branch>`), the A1 attribution and the gate's `-` grouping. It does not establish whether `-_` was the only workable marker.
**Legibility-target:** for-orchestrator-synthesis

The gate's pattern needs a `-` after the date:

```bash
# scripts/lib/rubric-check.sh:291
    if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then
```

Under bash, `code-review-rubric-2026-12-15.feat..x.md` gives `NOMATCH` (`regex.txt`). The pass-1 rubric's row A1 reads "Non-loop key `<date>.<branch>` does not match the gate's canonical rubric regex (`scripts/lib/rubric-check.sh:291`)" (`docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md`, row A1).

**Evidence:** `scripts/lib/rubric-check.sh:291`; `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md` (row A1); `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/regex.txt`

---

## Claim 4: "After the key's date and its `-`, a stem continues with a lowercase letter or digit (dev-cycle writes briefs as `YYYY-MM-DD-<lowercase, digits, hyphens>` …), and any other key with `_`, which no stem holds."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:88`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief-name rule in `skills/dev-cycle/SKILL.md` and the gate's `isbrief`, and the `_` separation that the collision argument rests on. It does not establish that a slug cannot start with `-`.
**Legibility-target:** for-author

The `_` half, which carries the no-collision argument, holds. The "lowercase letter or digit" half overstates the rule, because a hyphen is also an allowed first character:

```bash
# scripts/lib/dev-cycle-read.sh:225-226
SLUG='[abcdefghijklmnopqrstuvwxyz0123456789-]+'
isbrief() { [[ "$1" =~ ^docs/working/briefs/$DIGIT{4}-$DIGIT{2}-$DIGIT{2}-$SLUG\.md$ ]]; }
```

`skills/dev-cycle/SKILL.md:1079-1080` reads "the slug is lowercase letters, digits and hyphens only", with no rule on the first character. So `2026-12-15--foo` is a legal stem that goes on from the date's `-` with another `-`. No current brief does (`ls` of `briefs/` and `closed/` shows no `--` after the date). Precise version: "a stem continues with a lowercase letter, digit or hyphen, never `_`".

**Evidence:** `scripts/lib/dev-cycle-read.sh:225-226`; `skills/dev-cycle/SKILL.md:1079-1080`

---

## Claim 5a: "An encoded branch never starts with `.`, so the `.pr<N>` and `.<sha>` forms name no branch"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:89`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's ref-name rules on a leading `.` and on `..`, and that encoding `/` as `..` keeps the first character. It does not establish that refs created outside `git check-ref-format`'s rules, such as hand-written packed-refs, are refused.
**Legibility-target:** for-orchestrator-synthesis

`git check-ref-format refs/heads/<b>` (git 2.39.5, `probes.txt`) refuses `.a/b`, `.pr42`, `a/.b`, `a..b`, `a/b.` and `x.`, and accepts `a./b`, `pr42`, `_a`, `a_b` and `feat/x`. The encoding `${2//\//..}` (`test/skills/code-review-report-names.bats:38`) changes only `/`, so an encoded branch starts with the branch's first character, which is never `.`.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/probes.txt`; `test/skills/code-review-report-names.bats:38`

---

## Claim 5b: "and a PR number is not hex."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:89`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the literal reason given for `.pr<N>` ≠ `.<sha>`. It does not dispute the conclusion that the two forms never coincide, which holds for another reason.
**Legibility-target:** for-author

A PR number is decimal, and every decimal digit is a hex digit. `42` is valid hex, and a short SHA can be all digits (`1234567`). The `.pr<N>` form differs from `.<short sha>` because of the letters `p` and `r`, which are not hex. The skill writes it that way:

```
# skills/code-review/SKILL.md:1309-1310
  `security-review-2026-12-15-_feat-x.md`. A `--pr <N>` review uses `.pr<N>` in place of the
  branch (`2026-12-15-_.pr42`), since head branches repeat across forks, and a review with no
```
(excerpt ends :1310; the bullet continues to :1311 — read)

A reader who trusted the stated reason could drop the `pr` prefix and believe `.42` was still safe. Precise version: "`pr<N>` is not hex (`p` and `r` are not hex digits)". The impact is low, since the conclusion stands.

**Evidence:** `skills/code-review/SKILL.md:1306-1311`

---

## Claim 6: "Every key form keeps a `-` right after the date, so the gate's rubric reader still groups a review's dated rubrics and reads only the newest (a bats case holds the pattern to the gate's text)."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four key forms the skill names: stem, `-_<branch>`, `-_.pr<N>` and `-_.<sha>`. It shows each matches the gate's regex with the right date capture, and that the regex keeps the newest date per captured slug. It does not establish that the bats case ties the `.pr`/detached forms to the skill's text (see Claim 36).
**Legibility-target:** for-orchestrator-synthesis

The bash probe (`regex.txt`) gives `date=2026-12-15 slug=_feat..x`, `slug=_.pr42`, `slug=_.a1b2c3d` and `slug=critic-report-names`, and `2026-12-14-_feat..x` gives the same slug as its 12-15 sibling. The grouping:

```bash
# scripts/lib/rubric-check.sh:292-295
      d="${BASH_REMATCH[1]}"; k="${BASH_REMATCH[2]}"
      if [[ -z "${newest[$k]-}" ]]; then newest[$k]="$p"; ndate[$k]="$d"
      elif [[ "$d" > "${ndate[$k]}" ]]; then sold+=("${newest[$k]}"); sslug+=("$k"); newest[$k]="$p"; ndate[$k]="$d"
      else sold+=("$p"); sslug+=("$k"); fi
```
(excerpt ends :295; enclosing `rubric_lines` continues to its end — read through the per-file loop)

The bats case is `test/skills/code-review-report-names.bats:160-169`, and test 8 passes (`bats.txt`).

**Evidence:** `scripts/lib/rubric-check.sh:281-300`; `test/skills/code-review-report-names.bats:160-169`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/regex.txt`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/bats.txt`

---

## Claim 7: "Earlier passes stay reachable in `git log` when they were committed: pr-prep requires the review artifacts committed before merging, and a build loop commits each pass's reports, as this one did; an uncommitted pass is overwritten by the next."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:135`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers pr-prep's commit-before-merge rule and this loop's pass-1 commit. It does not establish that every build loop commits every pass, since no rule found requires a commit per pass.
**Legibility-target:** for-orchestrator-synthesis

```
# workflows/pr-prep.md:25
  - **Commit the review artifacts on the branch** (`docs/reviews/`, override-log rows) before merging, so they land with the change.
```

`git log` shows `435b9d65 docs(reviews): code-review pass 1 for critic-report-names`, the pass-1 reports committed before the fix commit. This fixes pass-1 row A3.

**Evidence:** `workflows/pr-prep.md:25`; `git log --oneline -3` (435b9d65)

---

## Claim 8: "Gate's rubric reader … no change needed. It groups canonical names … and reads only the newest per slug, for the merge gate and for `scripts/lib/landings.sh` … Both key forms match it … Its comments (`rubric-check.sh:242`, `build-loop.sh:530`) still say SLUG … Pass 1's first design (`<date>.<branch>`) missed this pattern, which would have made the digest print an older dated rubric's Carried reds as open."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:165`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the two callers, the regex match of both key forms, the two SLUG comments, and that an unmatched name goes to `files+=` and is read. It does not trace a full digest run with two dated `<date>.<branch>` rubrics. The consequence clause is inferred from the code path (hence Medium).
**Legibility-target:** for-orchestrator-synthesis

Callers: `scripts/build-loop.sh:1946,1963` and `scripts/lib/landings.sh:91` (`l="$(rubric_lines "$k" "$k" "$c" ps ss "$p1")" || l=""`). A name the regex misses is read as its own file:

```bash
# scripts/lib/rubric-check.sh:296
    else files+=("$p"); fi
```

The comments are at `scripts/lib/rubric-check.sh:242` ("`(code-review-rubric-DATE-SLUG.md) only the newest DATE per SLUG is read`") and `scripts/build-loop.sh:530` ("`ends .md (of code-review-rubric-DATE-SLUG.md names, only`"). The match of both key forms is executed in `regex.txt`. An older file read in full prints its unclosed red and amber rows as `open` (`rubric-check.sh`, the `row` arm of the parse loop). Those are the rows a newer file would have carried.

**Evidence:** `scripts/lib/rubric-check.sh:242,281-300`; `scripts/build-loop.sh:530,1946,1963`; `scripts/lib/landings.sh:91`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/regex.txt`

---

## Claim 9: "`ownfile` is a suffix match …: a non-loop key for a branch whose name ends in `-<stem>` also ends in `-<stem>.md` and passes it. That is no collision (the full names differ)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ownfile`'s review arm on an added file. It does not establish what the gate does with a modified or deleted review, which is never "own".
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/dev-cycle-read.sh:1049-1054
ownfile() {
  local b="${1#docs/reviews/}"
  [[ -n "$2" ]] || return 1
  if [[ "$1" =~ ^docs/working/(research|plan|checkpoint|handoff|test-strategy)-(.+)\.md$ && "${BASH_REMATCH[2]}" == "$2" ]]; then return 0; fi
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
}
```

Probe (`probes.txt`): `security-review-2026-12-15-_x-2026-12-15-critic-report-names.md` passes, and `security-review-2026-12-15-_fix..critic-report-names.md` is refused. Both names are also accepted by `pathform` (`_` and `.` are in `NAMECHARS`, `scripts/lib/dev-cycle-read.sh:208`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:208-217,1049-1054`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/probes.txt`

---

## Claim 10: "The gate groups stems by slug (security F4): `2026-12-14-foo` and `2026-12-15-foo` are two briefs to the skill but one slug to `rubric_lines`, which then reads only the newer rubric. Advisory output only."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex capture and newest-date selection, and that the rubric lines change no verdict. It does not establish how often one merge would add both rubrics.
**Legibility-target:** for-orchestrator-synthesis

With the pattern at `scripts/lib/rubric-check.sh:291`, `-(.+)` captures `foo` for both dates, and `:294` keeps the later one (see Claim 6, `regex.txt`). `scripts/build-loop.sh:525` says the rubric check "changes no verdict and no exit status".

**Evidence:** `scripts/lib/rubric-check.sh:291-295`; `scripts/build-loop.sh:525`

---

## Claim 11: "The gate lib's header (`scripts/lib/dev-cycle-read.sh:13-14`) does not list `test/skills/code-review-report-names.bats`, which sources it"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:168`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header lines and the bats file's `source`. It does not establish any other suite that sources the lib without being listed.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/dev-cycle-read.sh:13-14
# of scripts/ with its lib/ is self-contained. A change here must pass
# test/scripts/dev-cycle.bats and build-loop.sh's suites (build-loop-*.bats).
```

The bats file sources it: `run bash -c 'source "$1" && ownfile "$2" "$3" A' _ "$LIB"` (`test/skills/code-review-report-names.bats:144`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:13-14`; `test/skills/code-review-report-names.bats:17,144`

---

## Claim 12: "`workflows/review-fix-loop.md:49`: its Carried-forward trigger ("a new dated rubric file") never fires in a build loop, whose key never changes; nothing is lost while a loop closes only when clean"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:169`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the line reference, the dated-file half of the trigger, and that `Loop closed at` is written only on a clean confirming pass. It does not establish the "new loop" half of the trigger for a loop re-dispatched without a closed marker (there it is the same file, updated in place).
**Legibility-target:** for-orchestrator-synthesis

```
# workflows/review-fix-loop.md:49
**A superseding loop closes the old one.** When a new loop, or a new dated rubric file, starts on a branch whose previous rubric file still has open 🔴 or 🟡 rows, …
```
(excerpt ends mid-paragraph; the paragraph continues to the end of :49 — read)

A build loop's key is its stem for the loop's whole life (`skills/code-review/SKILL.md:1302-1305`), so no new dated file starts. Step 1 starts a new loop only after "`Loop closed at <reviewed HEAD sha>`", which is added "when it is clean" (`skills/code-review/SKILL.md:128-130`).

**Evidence:** `workflows/review-fix-loop.md:49`; `skills/code-review/SKILL.md:121-130,1299-1305`

---

## Claim 13: "Agents derive the key from prose (performance F1): a pass that spells it differently finds no rubric and falls back to full-branch scope, which costs time and loses no recall."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:175`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Step 1's no-file fallback. "Loses no recall" holds relative to the partial range; the claim does not establish what a misspelled key does to the write side (a second rubric under the wrong name).
**Legibility-target:** for-orchestrator-synthesis

```
# skills/code-review/SKILL.md:121-122
is no such file, or its stamp is missing, is not an ancestor (including a git error on the stamp),
or equals HEAD, use full-branch scope. If that file carries a `Loop closed at <sha>` line under
```
(excerpt ends :122; the paragraph continues to :136 — read)

**Evidence:** `skills/code-review/SKILL.md:111-136`

---

## Claim 14: "otherwise the file with the latest date among those whose name is exactly `code-review-rubric-<date>-_<branch>.md`, `<branch>` this branch written as the key writes it (each `/` as `..`)."

**Location:** `skills/code-review/SKILL.md:114-116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Output Locations' non-loop key and the loop-pass range's preconditions (no `--pr` flag, a named branch). It does not establish that Step 1's "same dated file" wording at :126 matches rubric.md's new "same file". That wording is outside this diff and still true outside a build loop.
**Legibility-target:** for-orchestrator-synthesis

Output Locations defines the same form: "`**Otherwise**: `<date>-_<branch>`, … with each `/` written as `..``" (`skills/code-review/SKILL.md:1306-1307`). The lookup never has to handle `--pr` or detached keys. The loop-pass default applies only "with none of the flags above" (`:111`), and `--pr` is one of those flags (`:105`). Detached HEAD must "require an explicit `--range` or `--full`" (`:126-127`).

**Evidence:** `skills/code-review/SKILL.md:103-127,1306-1311`

---

## Claim 15: Stale-replicate guard: "(named per [Output Locations]; those three names exactly, never a glob: one over the replicate label matches every review's replicates) … downstream steps that glob over the replicate label would silently read another run's observations as this run's"

**Location:** `skills/code-review/SKILL.md:504-510`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that, with the label before the key, a glob over the label (`code-fact-check-report-r*-*.md`) matches every review's replicates, and that the old `r*.md` tail wording is gone (pass-1 row A4). It does not establish that every downstream consumer actually matches by `Commit:`.
**Legibility-target:** for-orchestrator-synthesis

The tree names replicates `code-fact-check-report-r1-<key>.md` (`skills/code-review/SKILL.md:1276-1278`), so the label sits at a fixed place before every review's key, and one glob over it spans keys. `grep -n 'r\*\.md'` over `skills/code-review/` finds no remaining tail glob (paraphrased, no quote available because the claim is an absence of grep hits).

**Evidence:** `skills/code-review/SKILL.md:497-516,1276-1278`

---

## Claim 16: "This is the one statement of the rule; Step 1, the stage steps and references/rubric.md use it by its `<key>`." (with the new "(named per [Output Locations])" citations)

**Location:** `skills/code-review/SKILL.md:1293-1295`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `<key>` use outside Output Locations in SKILL.md and references/. It does not establish whether other skills or workflows restate the rule.
**Legibility-target:** for-orchestrator-synthesis

`grep -n '<key>'` lists :112-113 (Step 1, "per [Output Locations]"), :454, :498, :505-506, :556, :1063 and :1068 (each "named per [Output Locations]"), :919-921 (step 6, "as the [Output Locations] tree lists it"), :1018 (a goal-preamble example), :1259, and rubric.md:9 ("per [SKILL.md's Output Locations]"). The key-defining phrase appears once (test 3 passes, `bats.txt`). This fixes pass-1 row A5.

**Evidence:** `skills/code-review/SKILL.md:112,454,498,505,556,919,1063,1068,1259`; `skills/code-review/references/rubric.md:9`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/bats.txt`

---

## Claim 17: "For a build-loop brief: when the review serves a brief, `docs/working/briefs/<stem>.md` (the run's instructions name it, or its `Branch:` line names the branch under review), the key is `<stem>`"

**Location:** `skills/code-review/SKILL.md:1299-1301`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that a brief carries a column-0 `Branch: NAME` line naming a new, unique branch. It does not establish that briefs closed into `briefs/closed/` are searched (the rule names only `briefs/<stem>.md`), or that three old closed briefs without the line could be matched.
**Legibility-target:** for-orchestrator-synthesis

`skills/dev-cycle/SKILL.md:1086` requires "a line `Branch: NAME` (a new name: `--check-branch` prints `absent` for it)". The gate reads it:

```bash
# scripts/build-loop.sh:1328-1329
  if [[ -z "${BRIEF[branch]+set}" ]]; then STATUS[line]="skip $a: no Branch: line on the default branch"; return; fi
  if [[ ! "${BRIEF[branch]}" =~ ^Branch:\ ([^\ ]+)$ ]]; then STATUS[line]="skip $a: its first Branch: line is not exactly \"Branch: NAME\""; return; fi
```

This brief has `Branch: fix/critic-report-names` (main's copy, line 37). The open briefs carry the line. 213 of 216 closed briefs do. This fixes pass-1 row A2.

**Evidence:** `skills/dev-cycle/SKILL.md:1079-1086`; `scripts/build-loop.sh:1328-1329`; `git show main:docs/working/briefs/2026-12-15-critic-report-names.md` line 37

---

## Claim 18: "Otherwise: `<date>-_<branch>` … branch `feat/x` gives `security-review-2026-12-15-_feat..x.md` and `feat-x` gives `security-review-2026-12-15-_feat-x.md`. A `--pr <N>` review uses `.pr<N>` in place of the branch (`2026-12-15-_.pr42`), since head branches repeat across forks, and a review with no branch (detached HEAD) uses `.<short HEAD SHA>`."

**Location:** `skills/code-review/SKILL.md:1306-1311`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the worked examples against the test's `branch_key` and the internal consistency of the three non-loop forms. It does not establish the fork-repeat rationale beyond pass-1's C1.
**Legibility-target:** for-orchestrator-synthesis

Test 5 rebuilds both examples with `branch_key() { printf '%s-_%s' "$1" "${2//\//..}"; }` (`test/skills/code-review-report-names.bats:38`) and passes. With that function changed back to `<date>.<branch>`, test 5 fails (mutation M1, `mutations.txt`). This fixes pass-1 rows A1 and C1.

**Evidence:** `skills/code-review/SKILL.md:1306-1311`; `test/skills/code-review-report-names.bats:38,97-110`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/mutations.txt`

---

## Claim 19: "Two different reviews never share a name; a later run with the same key continues the same review's files, as the loop rules below intend."

**Location:** `skills/code-review/SKILL.md:1313-1314`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names built by the rule for the test's 13 key forms × 11 kinds × 4 labels (no duplicates) and the argument at :1315-1322. It does not establish anything for runs that misspell the key, or for case-only branch pairs on a case-insensitive file system.
**Legibility-target:** for-orchestrator-synthesis

Test 6 (`names built by the rule never collide`) passes (`bats.txt`). The definition of "one review" is now explicit ("a later run with the same key continues"), which resolves pass-1's C2 overclaim. Claims 20-22 check the sub-arguments.

**Evidence:** `skills/code-review/SKILL.md:1313-1322`; `test/skills/code-review-report-names.bats:112-133`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/bats.txt`

---

## Claim 20: "A brief's stem holds only lowercase letters, digits and hyphens, so no stem key has the `_`."

**Location:** `skills/code-review/SKILL.md:1317-1318`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the dev-cycle naming rule, the gate's `isbrief`, and every brief in `briefs/` and `briefs/closed/`. It does not establish anything for a brief written by hand outside the dev cycle that the gate would never accept.
**Legibility-target:** for-orchestrator-synthesis

`SLUG='[abcdefghijklmnopqrstuvwxyz0123456789-]+'` (`scripts/lib/dev-cycle-read.sh:225`), and "the slug is lowercase letters, digits and hyphens only" (`skills/dev-cycle/SKILL.md:1079-1080`). Listing `docs/working/briefs` and `docs/working/briefs/closed` against `^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9-]+\.md$` gives no nonconforming names.

**Evidence:** `scripts/lib/dev-cycle-read.sh:225-226`; `skills/dev-cycle/SKILL.md:1079-1080`

---

## Claim 21: "git refuses `..` in a branch name and a `.` at the start of any of its parts, so writing `/` as `..` keeps `feat/x` apart from `feat-x`, and the `.pr<N>` and detached forms are no branch's."

**Location:** `skills/code-review/SKILL.md:1318-1320`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 5a. It does not cover the `.pr<N>`-vs-`.<sha>` distinction, which the skill does not argue (see Claim 5b for the research doc's version).
**Legibility-target:** for-orchestrator-synthesis

`git check-ref-format` refuses `a..b`, `.a/b`, `a/.b` and `.pr42` (`probes.txt`).

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/probes.txt`

---

## Claim 22: "Both key kinds keep the `-` after the date that the gate's rubric reader (`rubric_lines` in `scripts/lib/rubric-check.sh`) groups dated rubrics by."

**Location:** `skills/code-review/SKILL.md:1320-1322`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 6. It covers the stem key and all three `-_` forms.
**Legibility-target:** for-orchestrator-synthesis

See Claim 6: `scripts/lib/rubric-check.sh:291` and `regex.txt`.

**Evidence:** `scripts/lib/rubric-check.sh:291`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/regex.txt`

---

## Claim 23: "Within one review-fix loop, each pass rewrites these files in place, as it updates the rubric (git keeps each pass that was committed)"

**Location:** `skills/code-review/SKILL.md:1324-1325`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the qualified git-history claim. It does not establish that a pass is committed before the next one overwrites it.
**Legibility-target:** for-orchestrator-synthesis

The qualifier now matches Claim 7's evidence (`workflows/pr-prep.md:25`; 435b9d65).

**Evidence:** `skills/code-review/SKILL.md:1324-1328`; `workflows/pr-prep.md:25`

---

## Claim 24: "e.g. `code-review-rubric-2026-07-29-_feat..auth-tokens.md` for branch `feat/auth-tokens`"

**Location:** `skills/code-review/references/rubric.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the example against the key rule. It does not establish the date.
**Legibility-target:** for-orchestrator-synthesis

`<date>-_` + `feat/auth-tokens` with `/` → `..` gives `2026-07-29-_feat..auth-tokens` (`skills/code-review/SKILL.md:1306-1308`).

**Evidence:** `skills/code-review/references/rubric.md:9-12`; `skills/code-review/SKILL.md:1306-1308`

---

## Claim 25: "A *new* file is created only when the key changes (outside a build loop, a new date or branch; a build loop's key never changes). Outside a build loop, a new date mid-loop is a continuation"

**Location:** `skills/code-review/references/rubric.md:16-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with SKILL.md's key rule (pass-1 row C4). It does not establish the unchanged rationale at :19 ("stopping each loop from destroying the prior loop's findings"), which in a build loop holds only through git history, since later loops update the same file.
**Legibility-target:** for-orchestrator-synthesis

SKILL.md: "the key stays the same for the loop's whole life, across days and dispatches" (`skills/code-review/SKILL.md:1304-1305`), and "Several dated files for one branch are normal outside a build loop" (`:116-117`).

**Evidence:** `skills/code-review/references/rubric.md:14-20`; `skills/code-review/SKILL.md:116-117,1304-1305`

---

## Claim 26: "this is the one case where a prior loop's rubric is updated in place, and in a build loop, whose key never changes, it is how every later loop on the same brief starts"

**Location:** `skills/code-review/references/rubric.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 1's closed-loop rule (pass-1 row C5). It does not establish that Step 1's parallel wording ("same dated file", `SKILL.md:126`) was aligned. That line is outside the diff and still true, since a stem key starts with a date.
**Legibility-target:** for-orchestrator-synthesis

```
# skills/code-review/SKILL.md:123-126
its `Commit:` line, the previous loop has ended and this pass starts a new one: use full-branch
scope, treat the file as having no short-circuit marker, and remove both marker lines (if this
pass updates the same dated file) or leave them out (if it starts a new one). …
```
(excerpt ends mid-line at :126; the paragraph continues to :136 — read)

With a fixed key, a build loop never "starts a new one", so every later loop takes the in-place branch.

**Evidence:** `skills/code-review/references/rubric.md:22-29`; `skills/code-review/SKILL.md:121-127`

---

## Claim 27: "Why named per review rather than overwritten: … Every other report this skill produces is named per review the same way."

**Location:** `skills/code-review/references/rubric.md:55-59`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Output Locations tree: every entry but `override-log.md` uses `<key>`. It does not take a view on the design rationale itself.
**Legibility-target:** for-orchestrator-synthesis

The tree (`skills/code-review/SKILL.md:1273-1288`) lists all 14 report entries as `…-<key>.md`, and `override-log.md` is the stated exception (`:1290`). This fixes pass-1 row C4's second half.

**Evidence:** `skills/code-review/SKILL.md:1273-1290`; `skills/code-review/references/rubric.md:55-59`

---

## Claim 28: "`REPORT_PATH=docs/reviews/code-review-rubric-<key>.md`" (usage comment)

**Location:** `test/skills/code-review-format.bats:7`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the name form. It does not establish anything about the suite's checks.
**Legibility-target:** for-orchestrator-synthesis

The comment matches the tree entry `code-review-rubric-<key>.md` (`skills/code-review/SKILL.md:1274`). This fixes pass-1 row C6.

**Evidence:** `test/skills/code-review-format.bats:7`; `skills/code-review/SKILL.md:1274`

---

## Claim 29: "the key is a build loop's brief stem or <date>-_<branch with / as ..>" (file header) and "a non-loop key is <date>-_<branch>, each / as .." (`branch_key` comment)

**Location:** `test/skills/code-review-report-names.bats:5,37-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch form and its tie to the skill's examples. The header leaves out the `.pr<N>` and detached forms, which still fit `<date>-_…`. It does not establish that the test ties those forms to the skill (Claim 36).
**Legibility-target:** for-orchestrator-synthesis

`branch_key() { printf '%s-_%s' "$1" "${2//\//..}"; }` (`:38`). Mutation M1 (`.` in place of `-_`) fails test 5 against the skill's worked examples (`mutations.txt`).

**Evidence:** `test/skills/code-review-report-names.bats:3-9,36-38`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/mutations.txt`

---

## Claim 30: "# A build loop is recognised mechanically, by its brief's Branch: line." (and the assertion under it)

**Location:** `test/skills/code-review-report-names.bats:73-75`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what the assertion pins (the phrase is present, and removing it fails test 3). It does not establish that recognition is mechanical: the skill gives the Branch: line as the second of two routes, and an agent does the matching.
**Legibility-target:** for-author

The assertion `grep -qF -- 'its \`Branch:\` line names the branch under'` fires when the phrase is removed (mutation M6: `not ok 3`, `mutations.txt`). The skill's rule has two routes, and the first is prose-driven:

```
# skills/code-review/SKILL.md:1299-1300
- **For a build-loop brief**: when the review serves a brief, `docs/working/briefs/<stem>.md`
  (the run's instructions name it, or its `Branch:` line names the branch under review), the
```
(excerpt ends :1300; the bullet continues to :1305 — read)

Precise version: "A build loop can be recognised by its brief's Branch: line, as well as by its instructions."

**Evidence:** `test/skills/code-review-report-names.bats:73-75`; `skills/code-review/SKILL.md:1299-1305`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/mutations.txt`

---

## Claim 31: test 4's revised assertion, "step 6 does not rule out the skill name as the kind", now checks `never \`security-reviewer-review\``

**Location:** `test/skills/code-review-report-names.bats:91-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the assertion's power to fail when the "never" goes. It does not establish anything about other negations elsewhere in the skill.
**Legibility-target:** for-orchestrator-synthesis

The step text breaks the phrase across a line ("`never`\n   `` `security-reviewer-review` ``", `skills/code-review/SKILL.md:920-921`), which the `tr '\n' ' ' | tr -s ' '` flattening joins. With "never" replaced by "or", test 4 fails (mutation M5, `mutations.txt`). This fixes pass-1 row A6.

**Evidence:** `test/skills/code-review-report-names.bats:86-95`; `skills/code-review/SKILL.md:919-921`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/mutations.txt`

---

## Claim 32: "# (a part other than the last may end with ., and none may start with one)."

**Location:** `test/skills/code-review-report-names.bats:118-119`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5's `check-ref-format` on these cases. It does not cover every other ref rule (`.lock`, `@{`, and so on).
**Legibility-target:** for-orchestrator-synthesis

`a./b` is accepted, while `a/b.`, `x.`, `a/.b` and `.a/b` are refused (`probes.txt`). This fixes pass-1 row A7.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/probes.txt`

---

## Claim 33: "review_name "$k" "$l" "2026-12-15-_.a1b2c3d"; echo   # detached HEAD" / "… "2026-12-15-_.pr42"; echo      # --pr 42"

**Location:** `test/skills/code-review-report-names.bats:124-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the literals equal the skill's current forms and that the collision test includes them. It does not establish that they follow the skill if it changes: they are hard-coded (Claim 36).
**Legibility-target:** for-orchestrator-synthesis

The skill: "`(`2026-12-15-_.pr42`)` … detached HEAD … uses `.<short HEAD SHA>`" (`skills/code-review/SKILL.md:1310-1311`). Test 6 passes (`bats.txt`).

**Evidence:** `test/skills/code-review-report-names.bats:112-133`; `skills/code-review/SKILL.md:1309-1311`

---

## Claim 34: "ownfile is a suffix match, so a non-loop key for a branch whose name ends in -<stem> would pass it too …; this checks the same report under this brief's own branch's non-loop key." / title "… and the branch's non-loop key does not"

**Location:** `test/skills/code-review-report-names.bats:135-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the narrowed title (pass-1 row A8) and the suffix-match note. It does not establish any other non-loop key.
**Legibility-target:** for-orchestrator-synthesis

The armed check uses `branch_key 2026-12-15 fix/critic-report-names` (`:149`), which is refused, and a `…-_x-<stem>.md` name passes (`probes.txt`). Test 7 passes (`bats.txt`).

**Evidence:** `test/skills/code-review-report-names.bats:135-153`; `scripts/lib/dev-cycle-read.sh:1049-1054`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/probes.txt`

---

## Claim 35: "The gate's rubric reader (rubric_lines) groups dated rubrics by this pattern and reads only the newest per slug; a key it does not match makes it read every dated file … The pattern is copied here and held to the gate's own text, so a change on either side fails this test."

**Location:** `test/skills/code-review-report-names.bats:155-159`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate behaviour (Claims 6 and 8) and that the `grep -qF` ties the copied regex to `rubric-check.sh`. Note that any gate edit to the regex fails the test, including a harmless widening. It does not establish the landings consequence beyond Claim 8's static trace.
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/skills/code-review-report-names.bats:161-163
  local re='^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$' k n
  grep -qF -- "$re" "$REPO_ROOT/scripts/lib/rubric-check.sh" \
    || fail "scripts/lib/rubric-check.sh no longer holds the pattern this test copies"
```
(excerpt ends :163; the test continues to :169 — read)

Widening the gate's regex to `[-.]` fails test 8 (mutation M4, `mutations.txt`).

**Evidence:** `test/skills/code-review-report-names.bats:155-169`; `scripts/lib/rubric-check.sh:291`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/mutations.txt`

---

## Claim 36: test title "every key form keeps the gate's dated-rubric pattern"

**Location:** `test/skills/code-review-report-names.bats:160-169`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test proves today: all four forms, as this test writes them, match the gate's regex. It does not establish that the `.pr<N>` and detached forms track the skill. They are hard-coded literals, and no test in the file reads them from Output Locations.
**Legibility-target:** for-author

```bash
# test/skills/code-review-report-names.bats:164-165
  for k in 2026-12-15-critic-report-names "$(branch_key 2026-12-15 feat/x)" \
    "$(branch_key 2026-12-15 main)" 2026-12-15-_.pr42 2026-12-15-_.a1b2c3d; do
```
(excerpt ends :165; the loop continues to :169 — read)

The stem and branch forms are protected: changing `branch_key` back to `.` fails tests 5 and 8 (M1). The other two forms are not. Rewriting the skill's `--pr` example to `2026-12-15.pr42` (M2), or its detached form to `<date>..<short HEAD SHA>` (M3), which is pass-1's shape and misses the gate pattern, leaves all 8 tests passing (`mutations.txt`). Precise version: the test pins the regex and this test's own four key forms. To make "every key form" hold against the skill, test 5 could also grep the skill for the `` `2026-12-15-_.pr42` `` example and for `` `.<short HEAD SHA>` ``.

**Evidence:** `test/skills/code-review-report-names.bats:97-110,160-169`; `skills/code-review/SKILL.md:1309-1311`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p2/fc/mutations.txt`

---

## Claim 37: "every key starts with an ISO date, so glob order follows the dates in the names (a build loop's key keeps its brief's date for the loop's whole life), and the last match is taken as newest."

**Location:** `test/skills/helpers.bash:93-97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comment against `latest_rubric`'s loop and the key rule. It does not establish an order within one date, where stem and `-_` keys interleave by collation. It also does not establish any use: `latest_rubric` has no caller in `test/` (only a string match in `test/skills/eval-helpers-freshness.bats:511`).
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/skills/helpers.bash:99-107
latest_rubric() {
  local f newest=""
  for f in docs/reviews/code-review-rubric-*.md; do
    [ -e "$f" ] || continue
    newest="$f"
  done
  [ -n "$newest" ] || newest="docs/reviews/code-review-rubric.md"
  printf '%s' "$newest"
}
```

The comment now says "taken as newest" rather than "is the newest", and it names the loop-date caveat. This fixes pass-1 row A9.

**Evidence:** `test/skills/helpers.bash:93-107`; `test/skills/eval-helpers-freshness.bats:511`

---

## Claim 38: "A1: the non-loop key becomes <date>-_<branch> (was <date>.<branch>), so the gate's rubric reader, which landings.sh also uses, still groups dated rubrics; a new bats case holds the pattern to the gate's text."

**Location:** commit 40b5fa1d message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the change, the landings.sh caller and the new bats case. Its "every key form" limits are in Claim 36.
**Legibility-target:** for-orchestrator-synthesis

See Claims 6, 8, 18 and 35 (`scripts/lib/landings.sh:91`; `test/skills/code-review-report-names.bats:160-169`).

**Evidence:** `git log -1 --format=%B 40b5fa1d`; `scripts/lib/landings.sh:91`; `test/skills/code-review-report-names.bats:160-169`

---

## Claim 39: "A2 … C1, C2 … A4, A5, C3, C4, C5: stage steps cite Output Locations; Step 1 names the encoded branch; rubric.md wording no longer assumes date-stamped files. A3, A6-A9, C6-C8: research doc and test wording and assertions. … Notes: the gate notes (ownfile suffix match, slug grouping, comments) are in the research doc's "For the dev cycle""

**Location:** commit 40b5fa1d message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named row has a matching change in 40b5fa1d (rows from `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md`). It does not establish that each fix is correct: C7's replacement count is itself wrong (Claim 1), and A3's research text is checked in Claim 7.
**Legibility-target:** for-orchestrator-synthesis

Row-to-change map (paraphrased, no quote available because the map spans six files of the diff): A2 → Claim 17; C1 → Claim 18; C2 → Claim 19; A4 → Claim 15; A5 → Claim 16; C3 → Claim 14; C4 → Claims 25 and 27; C5 → Claim 26; A3 → Claim 7; A6 → Claim 31; A7 → Claim 32; A8 → Claim 34; A9 → Claim 37; C6 → Claim 28; C7 → Claim 1 (changed, still wrong); C8 → Claim 2 (the "about 40" figure replaced). The Notes line holds: the research doc's lines 166, 167 and 165 cover the suffix match, the slug grouping and the SLUG comments.

**Evidence:** `git log -1 --format=%B 40b5fa1d`; `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md`; `docs/working/research-2026-12-15-critic-report-names.md:165-167`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`docs/working/research-2026-12-15-critic-report-names.md:19`): "8 or 4 for later units" is wrong. Later units have 4 to 24 skill-named reports (u1c 11, u1d 10, u2a1 12, u2a3 20, u2a3b 24). The pass-1 C7 fix inherited pass-1's own miscount. Fix: "4 to 24 for later units", or drop the count.
- **Claim 5b** (`docs/working/research-2026-12-15-critic-report-names.md:89`): "a PR number is not hex" is false (decimal digits are hex digits). `.pr<N>` differs from `.<sha>` because `p` and `r` are not hex. Fix: "`pr<N>` is not hex".

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-15-critic-report-names.md:88`): a stem may go on from the date with `-` (SLUG allows a leading hyphen), not only a letter or digit. The `_` argument holds.
- **Claim 30** (`test/skills/code-review-report-names.bats:73`): "recognised mechanically, by its brief's Branch: line": the skill gives that as the second of two routes, after the run's instructions.
- **Claim 36** (`test/skills/code-review-report-names.bats:160`): "every key form" holds only for this test's hard-coded `.pr42` and `.a1b2c3d` literals. Changing the skill's `--pr` or detached form to one the gate misses fails no test (mutations M2, M3).

### Unverifiable
- **Claim 2b** (`docs/working/research-2026-12-15-critic-report-names.md:23`): "most of them a loop's own" cannot be read from file names. Checking it would need each file's adding commit, sorted into build-loop merges and other commits.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-critic-report-names/docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md, structured per the code-fact-check skill.
- Answered: yes. All claims in 40b5fa1d's diff and commit message were checked, with the bats suite run and the new test's power to fail tested by mutation.
- Out of scope: the pass-1 commit 4fc5f9ac and unchanged context lines, except where a changed claim depends on them (Step 1's "same dated file" at `SKILL.md:126`, and rubric.md:19's unchanged rationale, noted in the Scope fields of Claims 14, 25 and 26).
- Escalate: Claim 1 belongs to the hallucination log's measured-value class, but this run was told to write only this report, so `docs/reviews/hallucination-patterns.md` was not updated. The orchestrator can append it.
