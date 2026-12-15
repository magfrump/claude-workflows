# Research: per-review names for code-review's critic reports

- **Goal**: Give every report code-review writes (critic reports, rubric, fact-check reports) one per-review name rule in which no two reviews collide, that build loops can follow and still pass the gate's own-file rule.
- **Project state**: brief `docs/working/briefs/2026-12-15-critic-report-names.md` on `fix/critic-report-names` · standalone · not blocked
- **Task status**: complete (implemented, review-fix loop run)

## 1. Name shapes in play (acceptance criterion 1)

Each with one example from `docs/reviews/` on main (e832cdb4).

| Source | Shape | Example on main |
|---|---|---|
| code-review's Output Locations tree (critics) | `<critic>-review-<date>.md` | `security-review-2026-12-15.md` (the file both `feat/no-workflow-baseline-arm` and main added on 2026-12-14) |
| `references/rubric.md` (rubric) | `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`, slug = branch with `/` as `-` | `code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md` |
| Fact-check names from 9e746c8f | `code-fact-check-report-<date>-<branch-slug>[-r<N>].md`, `code-fact-check-submitted-claims-<date>-<branch-slug>.md` | `code-fact-check-report-2026-12-14-fix-fact-check-report-names-r1.md` |
| Build loops, brief stem plus a pass prefix (passes the gate) | `<kind>[-<pass>]-<STEM>.md` | `security-review-final-2026-12-15-health-check-getcwd-warning.md`, `code-fact-check-report-final-r1-2026-12-15-health-check-getcwd-warning.md` |
| Build loops, rubric named after the brief stem, not the branch slug | `code-review-rubric-<STEM>.md` | `code-review-rubric-2026-12-15-health-check-getcwd-warning.md` (branch `test/health-check-getcwd-warning`) |
| Build loops, pass suffix after the slug (fails the gate's rule; landed under review policy) | `<kind>-<date>-<slug>-<pass>.md` | `security-review-2026-12-15-lite-review-pin-sonnet-p1.md` |
| Older loops, skill name as kind, unit suffix | `<skill>-review-<date>-<unit>.md` | `security-reviewer-review-2026-…-build-loop-u0a.md` (12 for u0a-u0c, 4 to 24 for later units) |
| Other ad-hoc | iteration suffixes, tag before date | `security-review-2026-…-q062-q063-iter2.md`, `security-review-q092b-<date>.md` |
| The gate's `ownfile` (`scripts/lib/dev-cycle-read.sh:1049`) | an added `docs/reviews/STEM.md` or `docs/reviews/NAME-STEM.md`, compared lower-cased, nothing below a subdirectory | passes `security-review-final-2026-12-15-health-check-getcwd-warning.md`; refuses `…-lite-review-pin-sonnet-p1.md` |

Counted over main's `docs/reviews/`: 36 critic reports still have the date-only shape, and the rest carry a slug, a pass label or both, in many orders (the rows above), most of them a loop's own.

Two places where the three sources disagree in a way that matters:
- **The loop-pass range misses loop rubrics.** code-review's Step 1 finds the loop's rubric "among those whose name is exactly `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`". A loop's rubric is named after the brief stem (`2026-12-15-health-check-getcwd-warning`, not `test-health-check-getcwd-warning`), so Step 1 finds nothing and every loop pass falls back to full-branch scope. That costs time but loses no recall. The first-red short-circuit has the same blind spot.
- **`{critic-name}` is read two ways.** Stage 2 step 6 says `{critic-name}-review-{date}.md`. Older loops read the skill name into it (`security-reviewer-review-…`), and newer ones read the tree's kind (`security-review-…`).

### Collisions in the current shapes

- **Date only** (critics): any two reviews on one day share every critic name. This is the 2026-12-14 refusal.
- **`/` written as `-`** (rubric, fact-check): `feat/x` and `feat-x` share every name.
- **Suffix after the slug** (fact-check `-r<N>`, loops' `-p1`/`-final`): branch `fix/foo-r1`'s merged report is `code-fact-check-report-<date>-fix-foo-r1.md`, which is also branch `fix/foo`'s replicate 1. The stale-replicate guard of one review can then delete the other's report.
- **`--` as a separator** (suggested in the fact-check research doc): git allows `--` in a branch name (`feat--x`), so it does not separate anything.

### Every other file that names a critic report path

`rg -n 'review-<date>|review-\{date\}' skills workflows scripts test` finds `skills/code-review/SKILL.md` (Stage 2 step 6 at :917, goal-preamble example at :1014, tree at :1276-1283) and `skills/security-reviewer/SKILL.md:578`. A wider search (`rg -n '(security|performance|api-consistency|architecture|test-strategy|tech-debt-triage|dependency-upgrade|ui-visual)-review[-.{<*]|branch-slug'`) adds:
- `skills/architecture-review/SKILL.md:195,209,235,489`: it reads the newest `security-review-*.md` for the Trust Boundary Map, and its standalone default is `architecture-review.md`. Seven of its recorded eval outputs under `test/skills/architecture-review/output/` repeat those paths; they are records and stay as they are.
- `skills/performance-reviewer/SKILL.md:316` and `skills/api-consistency-reviewer/SKILL.md:387`: standalone defaults `performance-review.md` and `api-consistency-review.md`.
- `skills/ui-visual-review/SKILL.md:340` (standalone `ui-visual-review.md`) and `patterns/orchestrated-review.md:66` (example `security-review.md`). Both are outside this brief's Paths.
- `skills/code-review/references/rubric.md:9-10,246,320`: the rubric name, the carried-forward source and the replicate path.
- Under `test/`: `test/skills/code-review-factcheck-replication.bats:52-81` pins the fact-check names. The usage comments in `test/skills/*-format.bats:7` and `test/skills/helpers.bash:94` mention names. `test/questions-doc.bats:447` and `test/hooks/live-verify-gate.bats:501` cite historical reports, which are records and stay as they are.
- `skills/dependency-upgrade/SKILL.md:60` writes evidence under `docs/reviews/{branch}/evidence/`. That is a directory per raw branch name, not a report. It is outside Paths and is noted below.

## 2. Gotchas

Failure-pattern grep: FP-064, FP-083, FP-088
- FP-064 (a rubric overwritten on every run destroyed earlier findings): the fix was dated per-review names. The new rule keeps that property and extends it to the critics.
- FP-083 (a stale replicate was matched by a bare glob): the stale-replicate guard must keep naming its three files exactly. The new rule keeps that and restates why a glob is wrong: `code-fact-check-report-r*` matches every review's replicates.
- FP-088 (unanimity overstated across replicates): it matched the keyword `replicate` only and is not related to names.
- Grep used: `grep -inE 'rubric-overwritten|replicate|report-name|per-review|stale-replicate' docs/failure-patterns.md`.

Failure-pattern skip: the collision class is FP-064's (a per-review artifact overwritten by its own lifecycle), already recorded, and `docs/failure-patterns.md` is outside this brief's Paths.

- **Editing a critic skill's SKILL.md stales its recorded eval reports.** Each report under `test/skills/<skill>/output/` has a `.stamp` holding the hash of `skills/<skill>/` (`report_stamp` in `test/skills/runner-contract.bash`). Security-reviewer has 8 such reports, architecture-review 7, performance-reviewer 7 and api-consistency-reviewer 8, and all their suites pass today (baseline run: 106 ok, 0 failing). One edit to any of those SKILL.md files fails that skill's eval and format suites. Regenerating the reports needs live `claude -p` runs, which constraint H3 (verification is hermetic, no live `claude`) keeps out of a build loop. The fact-check-names unit hit the same wall with `skills/code-fact-check/`.
- **The gate's path characters.** For a self-merge brief, a path with a character outside `[A-Za-z0-9._/-]` (`NAMECHARS`, `pathform`) is refused. A loop's own file also has to be all lower case. Every separator candidate therefore has to come from `.`, `_` and `-`, and git branch names may hold all three. Only character *sequences* git refuses (`..`, a part starting with `.`) can mark a boundary.

## 3. Design (divergent design)

Constraints seeded: the H/S lines quoted in the dispatch prompt (`docs/constraints.md` at e832cdb4), plus the brief's own: (B1) no two reviews can collide, including `fix/foo-r1`/`fix/foo` and `feat/x`/`feat-x`; (B2) a loop's names pass `ownfile` unchanged; (B3) one rule stated once and cited elsewhere (S3); (B4) no change to `scripts/`, `workflows/` or `hooks/`, and existing reports keep their names.

Prior pruning grep: no matches found for `branch.slug|report name|per-review name|separator` in `docs/decisions/` (only decision 018's unrelated shell separators).

### D1: the name shape and its separator

Candidates:
1. **Status quo plus suffix discipline**: keep `<date>-<branch-slug>`, add a slug to the critic names, nothing else.
2. **`<date>-<branch-slug>` with a separator no slug can contain** between the date and the slug (from `._-`, only `..` qualifies), `/` still written as `-`.
3. **The brief stem in a build loop, the branch slug otherwise** (`/` as `-`).
4. **An injective encoding of `/`** (`/` as `..`, which git refuses in a branch name), with labels after the slug as today.
5. **A hash of the branch name** (`<date>-<8 hex of sha256(branch)>`).
6. **Combined**: labels (`-r<N>`) move before the key. The key is the brief stem in a build loop. Otherwise it is `<date>-_<branch>`, with each `/` in the branch written as `..` (`.pr<N>` for `--pr`, `.<sha>` for a detached HEAD). As first written the non-loop key was `<date>.<branch>`; review pass 1 (architecture A1) showed the gate's rubric reader groups dated rubrics by a `-` after the date, so the marker moved to `-_`.
7. **A subdirectory per review** (`docs/reviews/<key>/security-review.md`).

Diagnosis and prune (hard lines first):
- [1] fails B1 (`feat/x`/`feat-x` and `fix/foo-r1`/`fix/foo` both still collide).
- [2] fails B1 (`feat/x`/`feat-x`).
- [3] fails B1 outside loops (the same two pairs).
- [4] fails B1 for suffixes (`fix/foo-r1` merged against `fix/foo` replicate 1 only moves to `fix..foo-r1`, which still collides), and fails B2 unless loops use something else.
- [7] fails B2 (`ownfile` refuses any path below `docs/reviews/<dir>/`) and B4.
- [5] fails B2 as defined: a loop's names would end in the hash, not `-<stem>.md`, so `ownfile` refuses them, the ground [4] is pruned on (final-pass fact-check claim 17; this line first said it passed the hard lines). Even with loops on their stem, collisions are only improbable, the names are unreadable (S10: the owner reads these paths in merge entries), and the name has to be computed rather than read. It is scored below only as the runner-up.
- [6] passes B1 (argument below), B2 (a loop name is `<kind>[-r<N>]-<stem>.md`, which ends `-<stem>.md`; checked against the real `ownfile` in the new bats file), B3 and B4.

Why [6] cannot collide:
- The kinds are a fixed, prefix-free set.
- A label (`r1`..`r3`) sits before the key, and every key starts with a four-digit year, which no label does.
- After the key's date and its `-`, a stem continues with a lowercase letter, digit or hyphen (dev-cycle writes briefs as `YYYY-MM-DD-<lowercase, digits, hyphens>`, unique in `briefs/` and `closed/`), and any other key with `_`, which no stem holds.
- git refuses `..` anywhere in a branch name and a `.` at the start of any part of one. Writing `/` as `..` is therefore one-to-one: in the encoded text, a run of two dots is a `/` and a run of three is `./`. An encoded branch never starts with `.`, so the `.pr<N>` and `.<sha>` forms name no branch, and `pr<N>` is not hex (`p` and `r` are not hex digits).
- Every key form keeps a `-` right after the date, so the gate's rubric reader still groups a review's dated rubrics and reads only the newest (a bats case holds the pattern to the gate's text).
- Upper case and characters outside the gate's set are kept as they are. Two branches that differ only in case already collide as loose refs on a case-insensitive file system, so the rule adds no new collision there.

```
┌─ DECISION: per-review name shape for code-review reports ──────────────┐
│ 1 candidate survived step-3 pruning; [5] shown for contrast (✗ B2)     │
└────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach              effort     risk    coverage   key downside
  ───  ───────────────────  ─────────  ──────  ──────────  ─────────────────────────
   6 ★ stem or date-_branch   ● ~1 day   ● low   ● 4/4 hard  ◐ `..` reads oddly in a name
   5   date-hash              ● ~1 day   ◐ med   ✗ B2        ○ unreadable; collision improbable only
```

```
╭─ [6] stem in a loop, <date>-_<branch with / as ..> otherwise ★ recommended ─╮
│ effort    ~1 day (skill text, rubric.md, one bats file)  risk  low          │
│ coverage  4/4 hard · S3 S4~ S8 S10 S11 soft                                 │
│ hypothesis  If chosen, no two review files added after this merge share a  │
│             name, and loop files pass ownfile, within the next 20 merges;   │
│             counter-evidence = a gate review-floor refusal or a same-path   │
│             add/add conflict under docs/reviews/.                           │
│ stress-tests applied                                                        │
│   · boring alternative ([2] with `..`) → fails feat/x; kept [6]            │
│   · inversion (what if loops ignore it) → names still pass ownfile if a    │
│     pass label is added before the stem; noted, not forbidden by the gate  │
│ key downside  `..` in a file name surprises a reader; mitig.: worked        │
│               examples in Output Locations                                  │
╰─────────────────────────────────────────────────────────────────────────────╯
▶ recommend [6] combined · confidence 85% · Path A
```

**Decision (Path A): [6].** It is the only candidate that meets every hard line with readable names. S4 (mechanical steps go in tested scripts) is partly met: the rule is one line of prose, and the new bats file checks it against the real `ownfile`. A script under `skills/code-review/` would be the first skill script there, and S6 (every new script needs a call site that actually runs) would make it a second thing to install. See alternatives considered →

Pruned candidates and why (how to read: each entry is `[candidate-ID]: one-line reason for discard`; future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches): [1]: both of the brief's collision pairs remain. [2]: `/` as `-` still merges `feat/x` and `feat-x`. [3]: collides outside loops. [4]: suffix labels still collide, and loop names fail `ownfile`. [5]: loop names fail `ownfile` (B2), it is unreadable, and collisions are only improbable. [7]: `ownfile` refuses subdirectories, so it would need a gate change.

Revisit triggers (how to read: each entry is a concrete, observable condition that should prompt re-evaluating this decision): the gate's `ownfile` changes its suffix rule; a brief stem grammar other than `YYYY-MM-DD-[a-z0-9-]+` appears; git starts allowing `..` in ref names; an add/add conflict under `docs/reviews/` after this lands.

### D2: per-pass labels (`p1`, `final`) within one review-fix loop

Candidates: (i) no pass labels, each pass rewrites the review's files in place, and git keeps each committed pass; (ii) an optional pass label before the key; (iii) a required label, `p<N>` or `final`.
- (iii) needs the pass number, which code-review does not know: `--loop-pass` carries no count. Every stage step that reads a report (the merge, the stale-replicate guard, the Confirmed-Good cross-check, Stage 2.5) would also have to carry the label. Pruned, on S8 (small units) and S3 (one rule per job).
- (ii) gives two behaviours for one job (S3), and the readers would still have to know the label.
- (i) is what the skill already says for the rubric and the fact-check reports ("each pass rewrites these files in place"). Earlier passes stay reachable in `git log` when they were committed: pr-prep requires the review artifacts committed before merging, and a build loop commits each pass's reports, as this one did; an uncommitted pass is overwritten by the next.

**Decision (Path A): (i).** A label that a loop still adds before the key cannot collide (the key starts with a date) and still passes `ownfile`, but the skill's readers do not look for it.

### One-line notes on two-option choices

- **Rename the rubric and fact-check reports too, not just the critics**: yes. The brief's `fix/foo-r1` example is a fact-check replicate collision, and S3 wants one rule. The loop-pass range also needs the rubric's name to match what loops write.
- **Edit the four critic skills' standalone save paths**: no. code-review passes every dispatched critic its path (Stage 2 step 6), and the brief limits critic edits to where it does not. An edit would also stale 30 recorded eval reports that cannot be regenerated in the sandbox (H3). architecture-review's `security-review-*.md` glob still matches the new names.
- **Where the key's date comes from in a loop**: the brief stem's own date, fixed for the loop's whole life. A loop that runs across midnight keeps one set of files, and the "new day's file" rules apply outside loops only.

## 4. Plan (as implemented)

1. `skills/code-review/SKILL.md`:
   - Output Locations: change the tree to `<kind>[-r<N>]-<key>.md`, and state the key rule once, with worked examples and the no-collision argument in short. Drop the pass suffixes, and tie loop names to the gate's own-file rule.
   - Step 1's loop-pass rubric lookup.
   - Stage 1's k=1 report, replicate path, stale-replicate guard and merge.
   - Stage 2 step 6: the kind as the tree lists it.
   - The goal-preamble example.
   - Stage 2.5 steps 3 and 4.
   - Deliverable 2, and the reminder on the dated rubric.
2. `skills/code-review/references/rubric.md`: the rubric name now cites Output Locations, a new file opens only on a new key, and the carried-forward source and replicate paths change to match.
3. Tests:
   - Update `test/skills/code-review-factcheck-replication.bats` to the new names.
   - Add `test/skills/code-review-report-names.bats`. It checks that the tree lists every required kind in the shape (an extra entry is not caught), that no placeholder date-only, branch-slug or `<key>-r<N>` name remains (a concrete example name is not caught), that the key's defining phrase is in Output Locations only and Step 1 does not restate the key form, that a `--pr` run never takes a brief's key, that step 6 names the kind, that names built by the rule stay distinct for the brief's pairs and pass the real `ownfile`, and that every key form, including the skill's own `--pr` and detached examples, keeps the gate's dated-rubric pattern.
   - Fix the usage comments in `code-fact-check-format.bats`, `code-review-format.bats` and `helpers.bash`.
4. Run the changed suites, `scripts/hermeticity-lint --root .`, and `scripts/confine-tests.sh --probe`.

## For the dev cycle

- **Gate's `ownfile` rule: no change needed.** Every loop name under the new rule ends `-<stem>.md`. The new bats file calls the real function to keep it that way, so a future change to `ownfile` that breaks loop names fails a test.
- **Gate's rubric reader (`rubric_lines` in `scripts/lib/rubric-check.sh`, gate code, not changed here): no change needed.** It groups canonical names `code-review-rubric-DATE-SLUG.md` and reads only the newest per slug, for the merge gate and for `scripts/lib/landings.sh` (the digest's out-of-loop landings). Both key forms match it (a loop's `<stem>`, and `<date>-_<branch>`), and `test/skills/code-review-report-names.bats` holds the pattern to the gate's text. Its comments (`rubric-check.sh:242`, `build-loop.sh:530`) still say SLUG where the skill now says key; a wording follow-up for gate review. Pass 1's first design (`<date>.<branch>`) missed this pattern, which would have made the digest print an older dated rubric's Carried reds as open.
- **`ownfile` is a suffix match** (review pass 1, architecture A3, fact-check claim 35): a non-loop key for a branch whose name ends in `-<stem>` also ends in `-<stem>.md` and passes it. That is no collision (the full names differ), only a non-loop review's file the gate would take as a loop's own if a loop added it. If the cycle wants it exact, `ownfile` could refuse a name whose key part holds `-_`.
- **The gate groups stems by slug** (security F4): `2026-12-14-foo` and `2026-12-15-foo` are two briefs to the skill but one slug to `rubric_lines`, which then reads only the newer rubric. Advisory output only.
- **The gate libs' headers** (`scripts/lib/dev-cycle-read.sh:13-14`, and `scripts/lib/rubric-check.sh`) do not list `test/skills/code-review-report-names.bats`, which sources the first and copies the second's dated-rubric pattern (review pass 1 architecture A4, pass 2 architecture A1); add it with the next gate change. That test checks the pattern by its text; calling the real `rubric_lines` would test behaviour instead (about ten lines, per pass 2).
- **A brief's key now follows its branch** (review pass 2, security): a person's `/code-review` of a brief's branch, outside the loop, takes the loop's stem key and continues the loop's rubric. In the same checkout that is the intent. Run in another checkout, its files could reach main before the loop's and the loop's self-merge would be refused (fails closed). `--pr` never takes this route.
- **`workflows/review-fix-loop.md:49`**: its Carried-forward trigger ("a new dated rubric file") never fires in a build loop, whose key never changes; nothing is lost while a loop closes only when clean (api-consistency F4).
- **Not changed (outside Paths)**:
  - `patterns/orchestrated-review.md:66` (example `security-review.md`) and `skills/ui-visual-review/SKILL.md:340` keep old example names.
  - The four critic skills' standalone defaults (`security-review-{date}.md`, `performance-review.md`, `api-consistency-review.md`, `architecture-review.md`) can still collide when a critic runs standalone, outside code-review. Changing them stales 30 eval reports, so it needs an owner-side regeneration (`bash test/skills/generate-reports.bash <skill>`). That is a host chore, so it fits best when those skills are next regenerated anyway.
  - `skills/dependency-upgrade/SKILL.md:60` writes evidence under `docs/reviews/{branch}/evidence/`, a subdirectory named after the raw branch. A loop's evidence there fails `ownfile` (no subdirectories), and `feat/x` creates nested directories.
- **Transition, loops in flight at merge** (final-pass submitted claim 78): most build loops so far named their rubric after the branch slug, not the stem (3 of the 4 open loop branches on 2026-12-15, about 11 of 15 recent briefs on main), which the old Step 1 found. After this merges, such a loop's next pass looks for `code-review-rubric-<stem>.md`, finds nothing and reviews the full branch (cost only), and it does not see an old file's `Loop-pass short-circuit: used at` marker, so it may short-circuit once more; its terminal pass still runs the full panel at k=3, so no red merges unseen. A loop can avoid both by renaming its rubric to the stem name on its next pass; the cycle may want to say so in the dispatch prompt until the open briefs dated on or before the merge day have closed.
- **Name overlap while those briefs are open**: an old-shape non-loop rubric `code-review-rubric-<date>-<slug>.md` could share a name with a loop rubric whose brief stem is exactly `<date>-<slug>`. A loop key keeps its brief's date, so this lasts until every brief dated on or before the merge day has closed (for example the open `2026-12-14-override-log-prefilter`), not just the merge day.
- **Agents derive the key from prose** (performance F1): a pass that spells it differently finds no rubric and falls back to full-branch scope, which costs time, and it does not see the rubric's short-circuit marker, so the once-per-loop bound on skipping critics is lost for that loop (final-pass fact-check claim 36); the terminal full-panel pass still bounds recall. If it shows up in loop records (a loop pass whose plan summary says full scope while a rubric with the key exists), a small key helper with a call site in Step 1 would be the fix (S4).
