Commit: 258c310c
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-critic-report-names (claude-workflows, branch `fix/critic-report-names`)
**Commit:** 258c310c
**Replication:** k=3 replicate
**Scope:** full branch, `git diff main...258c310c -- . ':!docs/reviews'` (research doc, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, five files under `test/skills/`), plus the five commit messages in `git log main..258c310c`
**Checked:** 2026-12-15
**Total claims checked:** 46
**Summary:** 35 verified, 10 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`). The relevant logged class is miscounted figures in commit messages and docs (for example "All 85 tests ... but the suites hold 97", "fast suite (2481 ok) ... holds 2435"). Every count in this diff was recounted. None matches a logged pattern.

Execution logs. All runs are read-only against the worktree, and every mutation ran on a `git archive HEAD` copy. Scratch directory `S` = `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-critic-report-names/review/p3/code-fact-check-report-r1-2026-12-15-critic-report-names`:

- **E1**: `timeout 300 bats test/skills/code-review-report-names.bats test/skills/code-review-factcheck-replication.bats`, cwd the worktree, exit 0, 2026-12-15T21:04:40Z, output `S/bats-run.txt` (27 ok).
- **E2**: `timeout 500 bats test/skills/{api-consistency-reviewer,architecture-review,performance-reviewer,security-reviewer}-{eval,format}.bats`, cwd the worktree, exit 0, 2026-12-15T21:08:03Z, output `S/critic-suites.txt` (`1..106`, 106 ok, 0 not ok, 3 of them skips).
- **E3**: `timeout 590 bash S/mutate.sh S <worktree>`, then `S/mutate2.sh` and `S/mutate3.sh`, cwd `S`, each exit 0, at 2026-12-15T21:09:00Z, 21:09:27Z and 21:11:43Z, output `S/mutations.txt`. Each mutation edits one string in a fresh `git archive HEAD` copy and runs one suite.
- **E4**: `timeout 120 bash S/probes.sh <worktree> S`, cwd `S` (the script cds to the worktree), exit 0, 2026-12-15T21:12:53Z, output `S/probes.txt`. It runs `git check-ref-format`, the real `ownfile` and `pathform`, the gate's rubric regex, counts over `e832cdb4:docs/reviews/`, eval-report counts and the open briefs on main.
- **E5**: the research doc's two `rg` searches over `git archive e832cdb4`, cwd `S/main-tree`, exit 0, 2026-12-15T21:13:14Z, output `S/searches-main.txt`.

---

## Claim 1: "| The gate's `ownfile` (`scripts/lib/dev-cycle-read.sh:1049`) | an added `docs/reviews/STEM.md` or `docs/reviews/NAME-STEM.md`, compared lower-cased, nothing below a subdirectory | passes `security-review-final-…`; refuses `…-lite-review-pin-sonnet-p1.md` |" (and the table's other example paths)

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:9-21`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each of the seven example paths in the table exists in `e832cdb4:docs/reviews/`, that `ownfile` is at `:1049` and has the stated rule, and the two stated pass/refuse outcomes. It does not establish that the table lists every shape on main; the doc's own "many orders" row concedes that.

`ownfile` is defined at the cited line:

```bash
# scripts/lib/dev-cycle-read.sh:1049-1054
ownfile() {
  local b="${1#docs/reviews/}"
  [[ -n "$2" ]] || return 1
  if [[ "$1" =~ ^docs/working/(research|plan|checkpoint|handoff|test-strategy)-(.+)\.md$ && "${BASH_REMATCH[2]}" == "$2" ]]; then return 0; fi
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
}
```

`floor` passes the path lower-cased (`elif [[ "$lp" == docs/reviews/* ]] && ! ownfile "$lp" "$2" "$3"`, `scripts/lib/dev-cycle-read.sh:1097`). E4 prints `own security-review-final-2026-12-15-health-check-getcwd-warning.md` and `notown security-review-2026-12-15-lite-review-pin-sonnet-p1.md` against their briefs' stems. All seven examples are present in `e832cdb4:docs/reviews/` (paraphrased — no quote available because the claim is about directory membership, checked with `grep -qxF` over `git ls-tree` output in this session). `security-review-2026-12-15.md` was added on main by 009ad132 (2026-12-14 17:45 -0800) and separately on `feat/no-workflow-baseline-arm` by f5011719, and neither commit is an ancestor of the other (paraphrased — no quote available because the claim is about git history, read with `git log` and `git merge-base --is-ancestor`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `scripts/lib/dev-cycle-read.sh:1097`, `S/probes.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "(12 for u0a-u0c, 4 to 24 for later units)" and "Counted over main's `docs/reviews/`: 36 critic reports still have the date-only shape"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:19,23`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both counts over `e832cdb4:docs/reviews/`. The per-unit count holds when the kind is a skill name (`security-reviewer`, `performance-reviewer`, `api-consistency-reviewer`, `architecture-review`, `ui-visual-review`). It does not cover `test-strategy-review-…-build-loop-*` files, whose kind is the tree's own; counting those as well gives 4 to 29. It does not establish "most of them a loop's own" (prior rubric C21).

E4 gives `date-only critic: 36`. Per unit it gives `12 build-loop-u0a; 12 build-loop-u0b; 12 build-loop-u0c` and a range of `4 build-loop-u1a` to `24 build-loop-u2a3b` for the later units (quoted from `S/probes.txt`).

**Evidence:** `S/probes.txt`, `S/main-reviews.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "code-review's Step 1 finds the loop's rubric 'among those whose name is exactly `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`'" … "`{critic-name}` is read two ways" … collisions: date only, `/` as `-`, suffix after the slug, "`--` as a separator (suggested in the fact-check research doc): git allows `--` in a branch name"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:26-34`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted main-side text (`e832cdb4:skills/code-review/SKILL.md:113` and `:917`), the `--` suggestion, git's acceptance of `feat--x`, and the name collisions under the old shapes. It does not establish that the stale-replicate guard has actually deleted another review's report; the doc says only that it "can".

On main, Step 1 reads `its name among those whose name is exactly \`code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md\`` (`e832cdb4:skills/code-review/SKILL.md:113`, E5), and step 6 reads ``docs/reviews/{critic-name}-review-{date}.md`` (`:917`). The fact-check research doc suggests the separator: `no slug can produce (for example \`--\`) would close both.` (`e832cdb4:docs/working/research-2026-12-15-fact-check-report-names.md:167`). E4 prints `valid   feat--x` and `valid   fix/foo-r1`. Both skill-name and tree-kind critic names exist on main (`security-reviewer-review-2026-10-04-build-loop-u0a.md` and `security-review-2026-12-15.md`, from `S/main-reviews.txt`).

**Evidence:** `S/searches-main.txt`, `S/probes.txt`, `S/main-reviews.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "`rg -n 'review-<date>|review-\{date\}' …` finds … A wider search (…) adds:" followed by the list of files that name a critic report path

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:38-44`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every file and line the list names: each one is correct on `e832cdb4`. It does not establish that the list is complete. The wider search also returns seven recorded eval outputs under `test/skills/architecture-review/output/`, which the list omits.

The first search returns exactly the stated lines: `skills/code-review/SKILL.md:917`, `:1014`, `:1276`-`:1283` and `skills/security-reviewer/SKILL.md:578` (E5). The wider search confirms every listed location: `skills/architecture-review/SKILL.md:195,209,235,489`, `skills/performance-reviewer/SKILL.md:316`, `skills/api-consistency-reviewer/SKILL.md:387`, `skills/ui-visual-review/SKILL.md:340`, `patterns/orchestrated-review.md:66`, `rubric.md:9,10,246,320`, `code-review-factcheck-replication.bats:53-79`, `helpers.bash:94`, the `*-format.bats:7` usage lines, `questions-doc.bats:447` and `live-verify-gate.bats:501`. `skills/dependency-upgrade/SKILL.md:60` holds `captured to \`docs/reviews/{branch}/evidence/{n}-{cmd-slug}.txt\``. The same search also returns `test/skills/architecture-review/output/tc-arch2-circular-modules.ts.report.md:11: … There is no \`docs/reviews/security-review-*.md\` in the repository.`, five sibling reports with the same line, and `tc-arch7-internal-fix.patch.report.md:26` (`docs/reviews/architecture-review.md`). None of these is listed. To be precise, the list should add the recorded architecture-review eval outputs, as records that stay as they are, the way it treats `questions-doc.bats:447`.

**Evidence:** `S/searches-main.txt`
**Legibility-target:** for-author

---

## Claim 5: "Failure-pattern grep: FP-064, FP-083, FP-088" and "Prior pruning grep: no matches found for `branch.slug|report name|per-review name|separator` in `docs/decisions/` (only decision 018's unrelated shell separators)"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:48-54,63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both greps as stated, run on `e832cdb4`. It does not judge whether FP-064 is the right home for the collision class.

Running the doc's own `grep -inE 'rubric-overwritten|replicate|report-name|per-review|stale-replicate'` returns exactly `**FP-064** … symptom:rubric-overwritten-each-run-destroys-prior-findings`, `**FP-083** … symptom:stale-replicate-matched-by-bare-glob` and `**FP-088** … symptom:unanimity-overstated-across-families-and-replicates` (`e832cdb4:docs/failure-patterns.md:206,225,230`). `git grep` over `docs/decisions/` returns only `018-argv-exec-over-shell-string-interpolation.md:20,80` (shell "separators").

**Evidence:** `e832cdb4:docs/failure-patterns.md:206,225,230`, `e832cdb4:docs/decisions/018-argv-exec-over-shell-string-interpolation.md:20,80`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "Each report under `test/skills/<skill>/output/` has a `.stamp` holding the hash of `skills/<skill>/` (`report_stamp` …). Security-reviewer has 8 such reports, architecture-review 7, performance-reviewer 7 and api-consistency-reviewer 8, and all their suites pass today (baseline run: 106 ok, 0 failing)."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:56`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stamp mechanism, the four report counts (8+7+7+8 = 30, the "30" used at :142 and in the commit notes) and the suite result at 258c310c. It does not establish the result at the doc's own baseline commit. The 106 includes 3 skips.

`report_stamp` hashes the whole skill directory: `printf 'skill %s\n' "$(_stamp_hash_path "$sk/../../skills/$skill")"` (`test/skills/runner-contract.bash:226`, enclosing function `:223-230` read). E4 gives `security-reviewer reports=8 stamps=8`, `architecture-review reports=7 stamps=7`, `performance-reviewer reports=7 stamps=7` and `api-consistency-reviewer reports=8 stamps=8`. E2 prints `1..106` with 106 `ok` lines and no `not ok`.

**Evidence:** `test/skills/runner-contract.bash:203-230`, `S/probes.txt`, `S/critic-suites.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "For a self-merge brief, a path with a character outside `[A-Za-z0-9._/-]` (`NAMECHARS`, `pathform`) is refused. A loop's own file also has to be all lower case."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the character set, the strict-mode refusal, the lower-case own-file requirement, and that every loop name and non-loop name under the new rule passes `pathform`. It does not cover characters git allows in a branch but outside `NAMECHARS` in a non-loop key; those keys never reach the self-merge rules, which see only a loop's stem names.

The character set is `NAMECHARS='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-'` (`scripts/lib/dev-cycle-read.sh:208`). Strict mode refuses `if [[ "$8" == strict ]] && ! pathform "$6"; then DENY="not an allowed path form for a self-merge …` (`scripts/build-loop.sh:1633`). `srules` holds `[[ "$2" != "$3" ]] || ! ownfile "$2" "$1" "$4" || return 0` (`scripts/build-loop.sh:1712`), so a path counts as an own file only when it equals its lower-cased spelling. E4 prints `form` for all eight sample names, `_` and `..` names included.

**Evidence:** `scripts/lib/dev-cycle-read.sh:208-218`, `scripts/build-loop.sh:1633,1696-1716`, `S/probes.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "Why [6] cannot collide": prefix-free kinds; "every key starts with a four-digit year, which no label does"; a stem continues with "a lowercase letter, digit or hyphen … and any other key with `_`"; "git refuses `..` anywhere … and a `.` at the start of any part … a run of two dots is a `/` and a run of three is `./`"; "`pr<N>` is not hex"; "Every key form keeps a `-` right after the date"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:86-90`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each step of the argument against git's ref rules, the brief-name grammar and the gate's rubric regex. It does not establish that agents compute the key as written (the doc's own :176 note).

E4 shows `INVALID feat..x`, `INVALID a/.b`, `INVALID a.`, `INVALID .pr42`, `valid   a./b` and `valid   a.-b`. A part other than the last may end with `.`, so three dots decode only as `./`, and four cannot occur. The brief grammar is `SLUG='[abcdefghijklmnopqrstuvwxyz0123456789-]+'` with `isbrief() { [[ "$1" =~ ^docs/working/briefs/$DIGIT{4}-$DIGIT{2}-$DIGIT{2}-$SLUG\.md$ ]]; }` (`scripts/lib/dev-cycle-read.sh:225-226`), and the dev cycle writes briefs as ``docs/working/briefs/YYYY-MM-DD-<slug>.md`, where the slug is lowercase / letters, digits and hyphens only`` (`skills/dev-cycle/SKILL.md:1079-1080`). E4 matches the gate regex on all four key forms (`match date=2026-12-15 slug=_.pr42`, and the others). The eleven tree kinds are pairwise non-prefix (paraphrased — no quote available because the claim covers absence of a relation, checked by inspection of `skills/code-review/SKILL.md:1274-1287`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:225-226`, `skills/dev-cycle/SKILL.md:1079-1082`, `scripts/lib/rubric-check.sh:291`, `S/probes.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "Two branches that differ only in case already collide as loose refs on a case-insensitive file system, so the rule adds no new collision there."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:91`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing executable here. It does not establish the case-folding behaviour, nor that packed refs (or the reftable backend) let two case-variant branches coexist, which would make the report-file collision new.

The sandbox file system is case-sensitive (Linux), so the loose-ref collision cannot be reproduced (paraphrased — no quote available because the claim concerns host file-system behaviour, not code in this repo). Verifying it needs a case-insensitive checkout (macOS/Windows) that creates `Feat/X` and `feat/x` as loose refs, and then packs them.

**Evidence:** `docs/working/research-2026-12-15-critic-report-names.md:91`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "A script under `skills/code-review/` would be the first skill script there"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:124`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the current contents of `skills/code-review/` at HEAD. It does not establish anything about S6's call-site requirement.

`git ls-tree -r --name-only HEAD skills/code-review/` lists only `SKILL.md` and `references/{chat-synthesis,override-log,rubric}.md` (paraphrased — no quote available because the claim is about directory layout).

**Evidence:** `skills/code-review/` (tree listing)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: D2: "`--loop-pass` carries no count" … "(i) is what the skill already says … ('each pass rewrites these files in place')" … "pr-prep requires the review artifacts committed before merging, and a build loop commits each pass's reports, as this one did"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:133-135`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the flag's definition, the pre-existing in-place wording on main, pr-prep's commit rule and this branch's per-pass commits. It does not establish that every build loop commits each pass.

The flag is only a mark: `` `--loop-pass` — mark this run as a **non-final pass of a review-fix loop** `` (`skills/code-review/SKILL.md:246`), with no count argument. Main's text said `Within one review-fix loop, each pass rewrites these files in place` (the removed line in the diff of Output Locations). pr-prep says `**Commit the review artifacts on the branch** (\`docs/reviews/\`, override-log rows) before merging` (`workflows/pr-prep.md:25`). Pass 1's reports went in with 435b9d65, and 7a86f525 rewrote the same five reports in place (paraphrased — no quote available because the claim is about commit contents, read with `git show --stat`).

**Evidence:** `skills/code-review/SKILL.md:246-252`, `workflows/pr-prep.md:25`, commits 435b9d65 and 7a86f525
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "code-review passes every dispatched critic its path (Stage 2 step 6) … An edit would also stale 30 recorded eval reports … architecture-review's `security-review-*.md` glob still matches the new names."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:142`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 6's instruction, the 30 count (Claim 6) and the glob match. It does not establish which file architecture-review picks as "most recent" (prior rubric C15).

Step 6 says `Instruct the agent to save its critique as \`docs/reviews/<kind>-<key>.md\`` (`skills/code-review/SKILL.md:919`). architecture-review lists `ls docs/reviews/security-review-*.md` (`skills/architecture-review/SKILL.md:209`), and `security-review-<key>.md` matches it for every key.

**Evidence:** `skills/code-review/SKILL.md:919-921`, `skills/architecture-review/SKILL.md:195,209`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "Add `test/skills/code-review-report-names.bats`. It checks that every tree entry has the shape, that no date-only or branch-slug name remains, …"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:158`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first two items of the description. The other items (stated once and cited, step 6, distinct names, `ownfile`) are Verified in Claims 35-39. It does not establish the suite's power beyond the mutations run.

The test checks that each of eleven named kinds, and r1-r3, appear in the shape. It does not check that every tree entry does. Mutation M1b adds `├── code-review-summary.md` to the tree, and the whole suite passes (`M1b-fixed-tree-entry: exit 0 ; failing:`, E3). "No date-only name remains" covers the placeholder forms only. Mutation M3 adds a concrete `security-review-2025-01-15.md` example to Output Locations, and the suite passes (`M3-dated-example: exit 0`, E3). To be precise: "checks that every report kind the tree must list has the shape, and that no placeholder-form date-only, branch-slug or suffix-label name remains". The plan list also omits the `code-review-format.bats` usage-comment fix (in the branch since 40b5fa1d).

**Evidence:** `test/skills/code-review-report-names.bats:45-63`, `S/mutations.txt`
**Legibility-target:** for-author

---

## Claim 14: rubric reader notes: "It groups canonical names `code-review-rubric-DATE-SLUG.md` and reads only the newest per slug, for the merge gate and for `scripts/lib/landings.sh` … Its comments (`rubric-check.sh:242`, `build-loop.sh:530`) still say SLUG"; "The gate groups stems by slug (security F4) … Advisory output only"; "The gate libs' headers (`scripts/lib/dev-cycle-read.sh:13-14`, and `scripts/lib/rubric-check.sh`) do not list `test/skills/code-review-report-names.bats`"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:165,167-168`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex, the newest-per-slug logic, the landings.sh caller, the cited comment lines, the slug grouping of two dated stems and the headers' contents. It does not establish what the digest prints for any specific landing.

`if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then` keeps one entry per slug and adds an unmatched name with `else files+=("$p"); fi` (`scripts/lib/rubric-check.sh:291-296`, enclosing `rubric_lines` read to `:300`). landings.sh calls `l="$(rubric_lines "$k" "$k" "$c" ps ss "$p1")"` (`scripts/lib/landings.sh:91`). `:242` reads `(code-review-rubric-DATE-SLUG.md) only the newest DATE per SLUG is read`, and `build-loop.sh:530` reads `ends .md (of code-review-rubric-DATE-SLUG.md names, only`. E4 gives `slug=foo` for both `2026-12-14-foo` and `2026-12-15-foo`. The header lists only `test/scripts/dev-cycle.bats and build-loop.sh's suites (build-loop-*.bats)` (`dev-cycle-read.sh:13-14`).

**Evidence:** `scripts/lib/rubric-check.sh:233-300`, `scripts/lib/landings.sh:91`, `scripts/build-loop.sh:530`, `scripts/lib/dev-cycle-read.sh:13-14`, `S/probes.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "`ownfile` is a suffix match … a non-loop key for a branch whose name ends in `-<stem>` also ends in `-<stem>.md` and passes it"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suffix behaviour for an added file. It does not establish whether any real branch is named that way.

The rule is `( "$b" == "$2.md" || "$b" == *"-$2.md" )` (`scripts/lib/dev-cycle-read.sh:1053`). E4 prints `own form security-review-2026-12-15-_x-2026-12-15-critic-report-names.md`, and `x-2026-12-15-critic-report-names` is a valid branch name.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `S/probes.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "`workflows/review-fix-loop.md:49`: its Carried-forward trigger ('a new dated rubric file') never fires in a build loop, whose key never changes"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:170`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the quoted disjunct at the cited line, and that a build-loop key is constant per Output Locations. It does not cover the line's other disjunct ("a new loop … starts"), which can still fire in a build loop on the same file.

The line reads `When a new loop, or a new dated rubric file, starts on a branch whose previous rubric file still has open 🔴 or 🟡 rows, the new rubric opens with one [Carried forward table]` (`workflows/review-fix-loop.md:49`). Output Locations says the key `stays the same for the loop's whole life, across days and dispatches` (`skills/code-review/SKILL.md:1304-1305`).

**Evidence:** `workflows/review-fix-loop.md:49`, `skills/code-review/SKILL.md:1299-1306`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "Not changed (outside Paths)": `patterns/orchestrated-review.md:66`, `skills/ui-visual-review/SKILL.md:340`, the four critic standalone defaults, `skills/dependency-upgrade/SKILL.md:60` ("A loop's evidence there fails `ownfile` (no subdirectories)")

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:171-174`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines' contents, that the branch leaves those files untouched, and `ownfile`'s subdirectory refusal. It does not establish the regeneration chore's cost.

`git diff --stat main...HEAD` touches none of `skills/{security-reviewer,architecture-review,performance-reviewer,api-consistency-reviewer,code-fact-check}`, `scripts`, `workflows` or `hooks` (paraphrased — no quote available because the claim covers absence of changes, an empty diff stat). `ownfile` refuses subdirectories with `"$b" != */*` (`scripts/lib/dev-cycle-read.sh:1053`). The cited lines match their contents (E5).

**Evidence:** `S/searches-main.txt`, `scripts/lib/dev-cycle-read.sh:1053`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "Transition, today only: an old-shape non-loop rubric `code-review-rubric-<date>-<slug>.md` could share a name with a new loop rubric whose brief stem is exactly `<date>-<slug>`, the same day. From tomorrow, new non-loop names use `-_`, and old files are dated in the past."

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:175`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the mechanism, which is correct: the old shape and a stem key can coincide when the dates match. It does not establish that the window is one day.

A loop's key keeps its brief's date for the loop's whole life, so the collision needs only an old-shape file dated on the brief's date, not one dated on the review's day. Main has an open brief dated yesterday (`docs/working/briefs/2026-12-14-override-log-prefilter.md`, E4). Old-shape names also stay in use until this rule lands, not only "today". To be precise: "until this rule lands, for briefs dated on or before that day".

**Evidence:** `skills/code-review/SKILL.md:1304-1305`, `S/probes.txt`
**Legibility-target:** for-author

---

## Claim 19: "a pass that spells it differently finds no rubric and falls back to full-branch scope, which costs time and loses no recall"

**Location:** `docs/working/research-2026-12-15-critic-report-names.md:176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the Step 1 range fallback. It does not cover the short-circuit's once-per-loop bound: a pass that finds no canonical rubric reads no marker, so a misspelt key could allow a second short-circuit (`SKILL.md:757-760`).

Step 1 says `If there is no such file, or its stamp is missing, … use full-branch scope.` (`skills/code-review/SKILL.md:121-123`).

**Evidence:** `skills/code-review/SKILL.md:111-131`, `skills/code-review/SKILL.md:753-762`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: Step 1: "The loop's rubric is `docs/reviews/code-review-rubric-<key>.md`, `<key>` this review's key per Output Locations: in a build loop, the one file named after its brief's stem; otherwise the file with the latest date among those whose name is exactly `code-review-rubric-<date>-_<branch>.md` …"

**Location:** `skills/code-review/SKILL.md:111-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between Step 1's lookup and Output Locations' two key forms (stem, and `<date>-_<branch>` with `/` as `..`). It does not cover `--pr` or detached runs, which take no loop-pass default range (`--pr` is a flag above the paragraph, and a detached HEAD requires `--range`/`--full`, `:126-127`).

Step 1 (`:112-116`) agrees with Output Locations' `the key is \`<stem>\`` (`:1301`) and `\`<date>-_<branch>\`, … with each \`/\` written as \`..\`` (`:1307-1308`).

**Evidence:** `skills/code-review/SKILL.md:111-131`, `skills/code-review/SKILL.md:1299-1312`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: the stage steps name their files "named per [Output Locations](#output-locations)" (Stage 1 k=1 report, replicate path, stale-replicate guard, merge, Stage 2 step 6, Stage 2.5 steps 3-4, Deliverable 2)

**Location:** `skills/code-review/SKILL.md:454`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every stage step that names a report. Each carries an `#output-locations` link and uses the tree's name. It does not cover the goal-preamble example (`:1018`) or the reminder (`:1374`), which use `<key>` with no link, and need none.

`grep -n output-locations` returns `:113`, `:454`, `:499`, `:506`, `:556`, `:920`, `:1063`, `:1068` and `:1259` in SKILL.md, plus `rubric.md:10,323`. For example, `Produce the canonical \`docs/reviews/code-fact-check-report-<key>.md\` (named per [Output Locations](#output-locations))` (`:556`). The short-circuit identifies the rubric `as in [Step 1](#step-1-determine-scope)'s loop-pass default range` (`:753-754`).

**Evidence:** `skills/code-review/SKILL.md:454,498-499,505-506,556,919-921,1063,1068,1259`, `skills/code-review/references/rubric.md:10,323`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: stale-replicate guard: "those three names exactly, never a glob: one over the replicate label matches every review's replicates"

**Location:** `skills/code-review/SKILL.md:505-510`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the glob reasoning under the new names (`code-fact-check-report-r*` matches `code-fact-check-report-r1-<any key>.md`). It does not establish agent compliance.

With the label before the key, every review's replicate begins `code-fact-check-report-r<N>-` (`├── code-fact-check-report-r1-<key>.md`, `:1276`), so a glob over the label spans all keys.

**Evidence:** `skills/code-review/SKILL.md:503-516`, `skills/code-review/SKILL.md:1276-1278`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: "'In a build loop', here, in Step 1 and in `references/rubric.md`, means a review keyed this way, whether a loop or a person runs it."

**Location:** `skills/code-review/SKILL.md:1305-1306`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the uses of the phrase in the places it lists, which all fit the definition. It does not cover a use outside the list that this branch added.

The branch also added `When the loop's rubric is a new day's file (outside a build loop), the pass that` in the first-red short-circuit, mechanic 6 (`:760`), which is not "here", Step 1 or rubric.md. Meanwhile `:691` (`any run with no user to answer (a build loop, a headless or scheduled run)`, unchanged) uses the phrase in its ordinary sense. To be precise, the list should name the short-circuit (mechanic 6) too, so `:760` is read under the definition and not `:691`'s sense.

**Evidence:** `skills/code-review/SKILL.md:691,760,1305-1306`
**Legibility-target:** for-author

---

## Claim 24: "**Per-review names.** This is the one statement of the rule; Step 1, the stage steps and references/rubric.md use it by its `<key>`."

**Location:** `skills/code-review/SKILL.md:1293-1295`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stage steps and rubric.md, which do use `<key>` and cite the rule, and Step 1's restatement, which currently agrees. It does not establish that the restatement is pinned to the rule.

Step 1 restates the non-loop key's shape and its encoding: `exactly \`code-review-rubric-<date>-_<branch>.md\`, \`<branch>\` this branch written as the key / writes it (each \`/\` as \`..\`)` (`:115-116`). So the rule is stated in full once and in part a second time. That is the same class as the considered override row for `fix/fact-check-report-names` (a "stated once" sentence while a step restates). Mutation M2 changes Step 1 to `(each \`/\` as \`-\`)`, and `code-review-report-names.bats` passes (`M2-step1-encoding: exit 0 ; failing:`, E3). A drift between the two statements fails no test. To be precise: "the one full statement; Step 1 repeats the non-loop form for its lookup", or drop Step 1's parenthetical.

**Evidence:** `skills/code-review/SKILL.md:112-117,1293-1312`, `S/mutations.txt`
**Legibility-target:** for-author

---

## Claim 25: "For a build-loop brief: when the review serves a brief, … (the run's instructions name it, or its `Branch:` line names the branch under review and the run has no `--pr`), the key is `<stem>` … Every name then ends in `-<stem>.md`, which is what the build-loop gate counts as the loop's own review file (`ownfile` …)"

**Location:** `skills/code-review/SKILL.md:1299-1306`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ownfile` accepting every kind/label combination with the stem key for an added file, `pathform` accepting them, and briefs carrying a `Branch:` line. It does not establish that the gate's other S rules (Paths:, never globs) pass a given loop.

E1 test 7 calls the real `ownfile` on all 11 kinds × 4 labels (`ok 7`). E4 prints `own form` for four sample stem names. The dev cycle requires `a line \`Branch: NAME\`` in each brief (`skills/dev-cycle/SKILL.md:1086`), and this branch's brief has `Branch: fix/critic-report-names` (`main:docs/working/briefs/2026-12-15-critic-report-names.md`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`, `skills/dev-cycle/SKILL.md:1086`, `S/bats-run.txt`, `S/probes.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "Otherwise: `<date>-_<branch>` … branch `feat/x` gives `security-review-2026-12-15-_feat..x.md` and `feat-x` gives `security-review-2026-12-15-_feat-x.md`. A `--pr <N>` review uses `.pr<N>` … (`2026-12-15-_.pr42`) … detached HEAD uses `.<short HEAD SHA>` (`2026-12-15-_.a1b2c3d`)."

**Location:** `skills/code-review/SKILL.md:1307-1312`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each worked example follows the stated rule, and that the examples are pinned by tests 5 and 8. It does not establish the rule's behaviour for branch names outside `NAMECHARS`.

E1 test 5 (`ok 5 this test's key rule reproduces the skill's worked examples`) builds the `feat/x`, `feat-x` and `fix/foo` names with `branch_key() { printf '%s-_%s' "$1" "${2//\//..}"; }` (`test/skills/code-review-report-names.bats:38`) and finds them in Output Locations. Mutation M7 changes the `feat/x` example, and the suite fails (`not ok 5`, E3).

**Evidence:** `test/skills/code-review-report-names.bats:36-38,97-110`, `S/bats-run.txt`, `S/mutations.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: "The kinds are fixed and none is another's prefix, and every key starts with a date, which no label does … A brief's stem holds only lowercase letters, digits and hyphens, so no stem key has the `_`. git refuses `..` in a branch name and a `.` at the start of any of its parts … Both key kinds keep the `-` after the date that the gate's rubric reader (`rubric_lines` …) groups dated rubrics by."

**Location:** `skills/code-review/SKILL.md:1314-1323`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same facts as Claim 8 (git ref rules, `SLUG`, the regex), the `fix/foo-r1` example, and the collision test over 572 generated names. It does not establish distinctness between two non-loop reviews of one branch on one day, which share files by design ("continues the same review's files").

E4 and Claim 8 give the git, grammar and regex evidence. E1 test 6 (`ok 6 names built by the rule never collide, across the brief's branch pairs`) generates 11 kinds × 4 labels × 13 keys and finds no duplicates with `sort | uniq -d`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:225-226`, `scripts/lib/rubric-check.sh:291`, `test/skills/code-review-report-names.bats:112-133`, `S/probes.txt`, `S/bats-run.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28: "Within one review-fix loop, each pass rewrites these files in place … (git keeps each pass that was committed); a pass adds no label of its own (`-p1`, `-final`), since the stage steps and Step 1 read only these names."

**Location:** `skills/code-review/SKILL.md:1325-1329`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the readers (Step 1, guard, merge, Stage 2.5, the Confirmed-Good cross-check) name only label-free or `-r<N>` paths. It does not establish that build loops stop adding pass labels.

Step 1 says `Ad-hoc labels / (\`-iter2\`, \`-final\`) never count` (`:117-118`), and every stage-step path is `<kind>[-r<N>]-<key>.md` (Claim 21). 7a86f525 shows the pass-2 reports rewritten in place (paraphrased — no quote available because the claim is about commit history).

**Evidence:** `skills/code-review/SKILL.md:117-118,1325-1329`, commit 7a86f525
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 29: rubric.md: "Save this as `docs/reviews/code-review-rubric-<key>.md`, `<key>` this review's key per SKILL.md's Output Locations … A new file is created only when the key changes (outside a build loop, a new date or branch; a build loop's key never changes)" … "Every other report this skill produces is named per review the same way."

**Location:** `skills/code-review/references/rubric.md:9-19,28,54-58`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Output Locations (the citation, both examples, the key-change rule and the tree's per-review names). It does not cover the unchanged `a branch slug of \`main\`` (`:261`), which describes a review's scope, not a file name.

`code-review-rubric-2026-07-29-_feat..auth-tokens.md` for branch `feat/auth-tokens` follows `<date>-_<branch>` with `/` as `..`, and the build-loop example uses the stem (`rubric.md:11-12`). Every tree entry but `override-log.md` is `<kind>[-r<N>]-<key>.md` (`SKILL.md:1274-1287`).

**Evidence:** `skills/code-review/references/rubric.md:9-30,54-58`, `skills/code-review/SKILL.md:1274-1295`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: "# The Output Locations tree must list the replicate files so they persist for audit." with assertion `echo "$SKILL_CONTENT" | grep -qF 'code-fact-check-report-r1-<key>.md' || fail "Output Locations does not list the replicate reports"`

**Location:** `test/skills/code-review-factcheck-replication.bats:57-59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the edited assertion's power over the tree. It does not establish a gap in the suite as a whole, because `code-review-report-names.bats` test 1 does check the tree.

The assertion greps the whole skill, and the same string appears in the stale-replicate guard (`of this review, \`docs/reviews/code-fact-check-report-r1-<key>.md\``, `SKILL.md:505`). Mutation M11 deletes the r1 line from the tree: this suite passes (`M11-tree-drop-r1-replication: exit 0 ; failing:`), while `code-review-report-names.bats` fails test 1 (`not ok 1`) (E3). The weakness is pre-existing: main's string also appeared in the guard. To be precise, scope the grep to the Output Locations section, or point the comment at report-names test 1.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:52-60`, `skills/code-review/SKILL.md:505,1276`, `S/mutations.txt`
**Legibility-target:** for-author

---

## Claim 31: "# The stale-replicate guard deletes what it names; a glob over the replicate label (report-r*) would also match every other review's replicates." with `grep -rnE -- 'report-r(\*|\[|\?)'`; header comment "every fact-check report name carries the review's key, as the rubric's does"

**Location:** `test/skills/code-review-factcheck-replication.bats:62-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the assertion is armed against an `r*`/`r[`/`r?` glob in `skills/code-review`. It does not catch a glob written another way (`report-*-<key>`).

Mutation M8 rewrites the guard to `code-fact-check-report-r*-<key>.md`, and the suite fails `not ok 4 no fact-check report is saved under a fixed, per-repo name` (E3; numbered 4 when run alone).

**Evidence:** `test/skills/code-review-factcheck-replication.bats:62-81`, `S/mutations.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 32: test header: "Date-only critic names let two branches add the same docs/reviews/ path (2026-12-14: security-review-2026-12-15.md), and the old <date>-<branch-slug> names merged feat/x with feat-x and fix/foo-r1's merged report with fix/foo's first replicate."

**Location:** `test/skills/code-review-report-names.bats:3-9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the history (Claim 1) and the old-shape collisions (Claim 3). It does not concern the tests' own power.

See Claims 1 and 3. Under main's shape, `fix/foo-r1` gives `code-fact-check-report-<date>-fix-foo-r1.md`, which is the name of `fix/foo`'s first replicate, `code-fact-check-report-<date>-<branch-slug>-r1.md` (`e832cdb4:skills/code-review/SKILL.md:1272`).

**Evidence:** `e832cdb4:skills/code-review/SKILL.md:1270-1275`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 33: test title "the Output Locations tree names every report <kind>[-r<N>]-<key>.md"

**Location:** `test/skills/code-review-report-names.bats:45`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test checks: the eleven required kinds and r1-r3 appear in the shape. It does not check entries outside that list.

`tree_kinds` keeps only lines that already match `s/^├── ([a-z-]+)-<key>\.md.*/\1/p` (`:33`), and the loop checks that each expected kind is present (`:47-51`). Mutation M1b adds a fixed-name tree entry (`code-review-summary.md`), and the suite passes (E3). To be precise: "the Output Locations tree lists every required report as <kind>[-r<N>]-<key>.md".

**Evidence:** `test/skills/code-review-report-names.bats:31-34,45-57`, `S/mutations.txt`
**Legibility-target:** for-author

---

## Claim 34: test title "no date-only, branch-slug or suffix-labelled report name remains in the skill"

**Location:** `test/skills/code-review-report-names.bats:59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers placeholder forms: `review-<date>`, `review-{date}`, `<branch-slug>`, `{critic-name}` and `<key>-r…`. It does not cover concrete examples.

The regex is `'review-(<date>|\{date\})|<branch-slug>|\{critic-name\}|<key>-r[0-9N<]'` (`:61`). Mutation M3 restores main's kind of example, `security-review-2025-01-15.md`, and the suite passes (E3). No concrete date-only name exists in `skills/code-review` today (paraphrased — no quote available because the claim covers absence of grep matches for `(review|rubric|report)-20NN-NN-NN(\.md|-[a-z])` outside archive links). To be precise: "no placeholder-form …".

**Evidence:** `test/skills/code-review-report-names.bats:59-64`, `S/mutations.txt`
**Legibility-target:** for-author

---

## Claim 35: test "the key rule is stated once, in Output Locations, and cited elsewhere", with comments "A review is keyed to a brief by its instructions or by the brief's Branch: line", "rubric.md names the rubric by citing the rule, not by restating it", "Step 1's loop-pass lookup finds the rubric by this review's key"

**Location:** `test/skills/code-review-report-names.bats:66-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the defining phrase appears once, inside Output Locations, that the `Branch:` route, rubric.md's citation and Step 1's `<key>` lookup are pinned, and that the assertions are armed (M10). It does not establish that the rule is restated nowhere else in other words (see Claim 24: M2 passes).

`n=$(grep -rnF -- 'with each \`/\` written as \`..\`' "$REPO_ROOT/skills/code-review" | wc -l)` (`:68`). Mutation M10 rewords the `Branch:` route, and the test fails (`not ok 3`, E3).

**Evidence:** `test/skills/code-review-report-names.bats:66-84`, `S/mutations.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 36: test "Stage 2 names each critic report by its tree kind and this review's key"

**Location:** `test/skills/code-review-report-names.bats:86-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers step 6's `<kind>-<key>.md`, the `never \`security-reviewer-review\`` exclusion and the goal-preamble example. It does not establish that agents dispatch with the right kind.

Mutation M9 deletes `never \`security-reviewer-review\``, and the test fails (`not ok 4 Stage 2 names each critic report by its tree kind and this review's key`, E3).

**Evidence:** `test/skills/code-review-report-names.bats:86-95`, `S/mutations.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 37: "This test's copy of the key rule, held to the skill's own worked examples in the 'worked examples' test below" and test "this test's key rule reproduces the skill's worked examples"

**Location:** `test/skills/code-review-report-names.bats:36-38,97-110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tie between `branch_key` and the skill's `feat/x`, `feat-x`, `fix/foo-r1` and `fix/foo` examples and the build-loop example. It does not tie the `--pr`/detached forms (test 8 covers their examples).

M7 (E3) fails test 5.

**Evidence:** `test/skills/code-review-report-names.bats:36-38,97-110`, `S/mutations.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 38: test "names built by the rule never collide, across the brief's branch pairs", with comment "git's dot rules (a part other than the last may end with ., and none may start with one)"

**Location:** `test/skills/code-review-report-names.bats:112-133`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers distinctness over the generated set (the brief's pairs, dot cases, a brief-slug-named branch, `.pr42`, a detached key and a stem key) and the dot-rule comment. It does not prove injectivity over all branch names; Claim 8 gives that argument.

E1 `ok 6`. E4: `valid   a./b`, `INVALID a.`, `INVALID a/.b`. The `-ge 100` guard is met: 11 × 4 × 13 = 572 lines (paraphrased — no quote available because the count is computed from the loop bounds at `:115-125`).

**Evidence:** `test/skills/code-review-report-names.bats:112-133`, `S/bats-run.txt`, `S/probes.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 39: comment "ownfile is a suffix match, so a non-loop key for a branch whose name ends in -<stem> would pass it too …; this checks the same report under this brief's own branch's non-loop key." and title "every build-loop name passes the gate's real own-file rule, and the branch's non-loop key does not"

**Location:** `test/skills/code-review-report-names.bats:135-153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the real `ownfile`, sourced from the lib, for 44 stem names and the 44 matching `fix/critic-report-names` non-loop names, and the armed side (M5). It does not check `pathform` (Claim 7 does, by probe).

Mutation M5 makes `ownfile` return 0 for everything, and the test fails (`not ok 7`, E3).

**Evidence:** `test/skills/code-review-report-names.bats:135-153`, `S/mutations.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 40: "The pattern is copied here and held to the gate's own text, so a change on either side fails this test. The --pr and detached keys are the skill's own worked examples, so a change to either form in Output Locations fails here too (pass-2 review)."

**Location:** `test/skills/code-review-report-names.bats:155-161`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex pin and the example pins, both armed (M6 fails test 8). It does not cover a change to the forms' prose definition.

Mutation M4 changes `uses \`.pr<N>\` in place of the` to `uses \`+pr<N>\``, and the suite passes (`M4-pr-form-prose: exit 0 ; failing:`, E3). Only a change to the examples `(\`2026-12-15-_.pr42\`)` and `(\`2026-12-15-_.a1b2c3d\`)` fails the test (`:166-169`). The rest of the comment holds: an unmatched name is read in full (`else files+=("$p")`, `rubric-check.sh:296`), and a Carried red reads as open (`a Split or Carried red reads as open`, `rubric-check.sh:85`). To be precise: "so a change to either example in Output Locations fails here too".

**Evidence:** `test/skills/code-review-report-names.bats:155-176`, `scripts/lib/rubric-check.sh:85,291-296`, `S/mutations.txt`
**Legibility-target:** for-author

---

## Claim 41: "every key starts with an ISO date, so glob order follows the dates in the names (a build loop's key keeps its brief's date for the loop's whole life), and the last match is taken as newest"

**Location:** `test/skills/helpers.bash:93-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `latest_rubric`'s glob over `code-review-rubric-*.md`: all 194 such files on `e832cdb4` start with a date (`rubrics not starting with a date: 0`, E4). It does not establish an order within one date; the comment says only "taken as newest".

The function keeps the last match: `for f in docs/reviews/code-review-rubric-*.md; do … newest="$f"` (`test/skills/helpers.bash:99-106`, whole function read).

**Evidence:** `test/skills/helpers.bash:93-107`, `S/probes.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 42: commit 4fc5f9ac: "Output Locations now states one rule: <kind>[-r<N>]-<key>.md, the key a build loop's brief stem … or <date>.<branch with / as ..>. Stage steps, Step 1, Stage 2 step 6 and references/rubric.md cite it."

**Location:** commit 4fc5f9ac (message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's own tree. The problem statement (Claims 1 and 3) and the `<date>.<branch>` rule are accurate for that tree; 40b5fa1d later changed the rule to `-_`. It does not re-verdict the 30-report note (Claim 6, verified).

At 4fc5f9ac the merge and Stage 2.5 steps named `<key>` without a link: `Produce the canonical \`docs/reviews/code-fact-check-report-<key>.md\` yourself by merging the` (`4fc5f9ac:skills/code-review/SKILL.md:555`) and ``docs/reviews/code-fact-check-submitted-claims-<key>.md` with a `Commit:`` (`:1062`). This is prior rubric row C9, acknowledged as commit history; the branch tip fixes it (Claim 21).

**Evidence:** `4fc5f9ac:skills/code-review/SKILL.md:555,1062`
**Legibility-target:** for-author

---

## Claim 43: commit 435b9d65: "Loop pass (k=1): fact-check plus security, performance, api-consistency and architecture critics. No red; 9 amber."

**Location:** commit 435b9d65 (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files added and the rubric's row counts at that commit. It does not concern the replicate count beyond the k=1 header.

`git show --stat 435b9d65` adds the api-consistency, architecture, fact-check, rubric, performance and security reports. The rubric at that commit has 9 `| A<n> |` rows and 0 `| R<n> |` rows (paraphrased — no quote available because the claim is a count, from `grep -c`).

**Evidence:** `435b9d65:docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 44: commit 40b5fa1d's fix-to-row map: "A1: the non-loop key becomes <date>-_<branch> … a new bats case holds the pattern to the gate's text. A2: … Branch: line … C1, C2: --pr reviews key on .pr<N> … A4, A5, C3, C4, C5 … A3, A6-A9, C6-C8: research doc and test wording and assertions."

**Location:** commit 40b5fa1d (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named row's change is in the commit's diff: the `-_` key and the new tests 7-8 (A1), the `Branch:` route (A2), `.pr<N>` (C1), the guard's `r*.md` wording (A4), Step 1's encoded branch (C3), rubric.md wording (C4/C5) and `code-review-format.bats` (C6). It does not certify that each fix was correct: C7's new count was itself wrong and was fixed again in 7a86f525 (rubric A12).

The diff adds `+exactly \`code-review-rubric-<date>-_<branch>.md\`` and `+  (the run's instructions name it, or its \`Branch:\` line names the branch under review)`, and replaces `-   fresh worktree inherits earlier runs' replicates, and downstream steps that glob \`r*.md\`` (`git show 40b5fa1d -- skills/code-review/SKILL.md`). It adds `@test "every key form keeps the gate's dated-rubric pattern"`.

**Evidence:** commit 40b5fa1d diff (`skills/code-review/SKILL.md`, `test/skills/code-review-report-names.bats`, `test/skills/code-review-format.bats`)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 45: commit 7a86f525: "Security F1: a --pr review never keys on a brief through its Branch: line … API-consistency F1, architecture A2: 'in a build loop' is defined once … the dated-rubric test now pins the skill's own --pr and detached examples (the detached one is new) … Fact-check claims 1, 4 and 5b: research doc count and reasons."

**Location:** commit 7a86f525 (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed change against the tip (rubric rows A10-A14, C17, C19) and the "detached one is new" claim. It does not re-verdict the fixed counts (Claims 2 and 8 do).

At 40b5fa1d the detached form read ``branch (detached HEAD) uses `.<short HEAD SHA>`.`` with no example (`40b5fa1d:skills/code-review/SKILL.md:1311`). The tip adds `(\`2026-12-15-_.a1b2c3d\`)` (`SKILL.md:1312`) and `the run has no \`--pr\`` (`:1301`).

**Evidence:** `40b5fa1d:skills/code-review/SKILL.md:1310-1311`, `skills/code-review/SKILL.md:1299-1312`, `test/skills/code-review-report-names.bats:166-169`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 46: commit 258c310c: "Stamp 40b5fa1d; pass-1 ambers fixed in 40b5fa1d, pass-2 ambers (A10-A14) fixed in 7a86f525. The pass-2 reports went in with 7a86f525."

**Location:** commit 258c310c (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's stamp, the row statuses and where the pass-2 reports landed. It does not judge the rubric's tiering.

The rubric's first line is `Commit: 40b5fa1d`. Rows A10-A14 read `✅ Fixed (7a86f525…)`. `git show --stat 7a86f525` changes the five pass-2 reports, and 258c310c changes only the rubric (paraphrased — no quote available because the claim is about commit contents).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md:1`, commits 7a86f525 and 258c310c
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-15-critic-report-names.md:38-44`): the file list omits seven recorded architecture-review eval outputs that name `docs/reviews/security-review-*.md` and `architecture-review.md`.
- **Claim 13** (`docs/working/research-2026-12-15-critic-report-names.md:158`): "checks that every tree entry has the shape" and "no date-only name remains" overstate the test. It checks the required kinds and the placeholder forms only (M1b and M3 pass).
- **Claim 18** (`docs/working/research-2026-12-15-critic-report-names.md:175`): "today only" should be "until the rule lands, for briefs dated on or before then". A loop key keeps its brief's date, and main has an open brief dated 2026-12-14.
- **Claim 23** (`skills/code-review/SKILL.md:1305-1306`): the "In a build loop" definition omits the short-circuit's new use at `:760`, while `:691` uses the phrase in its ordinary sense.
- **Claim 24** (`skills/code-review/SKILL.md:1293-1295`): "the one statement of the rule". Step 1 (`:115-116`) restates the non-loop form and the `/`→`..` encoding, and a drift there fails no test (M2).
- **Claim 30** (`test/skills/code-review-factcheck-replication.bats:57-59`): the assertion matches the guard's text too, so it does not check the tree as its comment says (M11). The weakness is pre-existing; report-names test 1 covers the tree.
- **Claim 33** (`test/skills/code-review-report-names.bats:45`): the title says "every report", but the test checks the required kinds only (M1b).
- **Claim 34** (`test/skills/code-review-report-names.bats:59`): the title says "no date-only name", but the test catches placeholder forms only (M3).
- **Claim 40** (`test/skills/code-review-report-names.bats:159-161`): "a change to either form" fails the test only when the example changes, not the form's prose (M4).
- **Claim 42** (commit 4fc5f9ac): "Stage steps … cite it". At that commit the merge and Stage 2.5 steps did not link (prior rubric C9, acknowledged; fixed at the tip).

### Unverifiable
- **Claim 9** (`docs/working/research-2026-12-15-critic-report-names.md:91`): case-only branch collisions on a case-insensitive file system. Checking it needs a macOS/Windows checkout and a packed-refs check.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-critic-report-names/docs/reviews/code-fact-check-report-r1-2026-12-15-critic-report-names.md, structured per the code-fact-check skill.
- Answered: yes — every listed claim class was checked, the counts were recounted, and test power was measured with 12 mutations on tree copies.
- Out of scope: the code quality and design merit of the name rule; the review records under `docs/reviews/` (context only); `scripts/confine-tests.sh --probe` exits 3 here (no confinement primitive), so the test runs above are unconfined bats runs.
- Escalate: nothing
