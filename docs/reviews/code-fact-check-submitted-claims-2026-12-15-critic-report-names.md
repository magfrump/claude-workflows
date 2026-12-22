Commit: 258c310c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-critic-report-names (branch `fix/critic-report-names`)
**Scope:** Stage 2.5 submitted claims 74-79 only (critic endorsements on `git diff main...HEAD -- . ':!docs/reviews'`, merge base e832cdb4); no fresh harvesting
**Checked:** 2026-12-15
**Total claims checked:** 6
**Summary:** 3 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Probes ran on a copy (`git archive HEAD | tar -x`) at
`/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/submitted/src`,
every command under `timeout`; nothing is left running. Captured output:
`.../final/submitted/logs/c75-bats.txt` and `.../final/submitted/logs/probe.txt` (probe script
`.../final/submitted/probe.sh`). Hallucination log (`docs/reviews/hallucination-patterns.md`)
compared: no claim below matches a logged pattern.

Line-number note: the critics cite the research doc as `:23` and `:32`. Those are line numbers
in the shared diff file (`final/diff.txt`), not in the file; in
`docs/working/research-2026-12-15-critic-report-names.md` at HEAD they are lines 17 (the
"Build loops, rubric named after the brief stem" row) and 26 ("The loop-pass range misses
loop rubrics"). The Locations below use the file's own lines.

---

## Submitted Claims

## Claim 74: "A key built from any branch name git accepts contains no `/`, so a stale-replicate delete path is a single file directly under `docs/reviews/`."

**Submitted by:** security-reviewer
**Location:** `skills/code-review/SKILL.md:1307-1312`, `skills/code-review/SKILL.md:504-507`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three key forms the rule defines (brief stem, `<date>-_<branch>` with every `/` written as `..`, and the `.pr<N>` / `.<short SHA>` forms) and the three exact replicate names the guard deletes; does not establish that an agent following the prose computes the key correctly, nor that a very long many-part branch yields a file name under the 255-byte limit (a creation error, not a path outside `docs/reviews/`).
**Legibility-target:** for-orchestrator-synthesis

The non-loop key replaces every `/`, and other key forms hold none:

```
skills/code-review/SKILL.md:1307-1312
- **Otherwise**: `<date>-_<branch>`, the review's date, then `-_`, then the branch under
  review with each `/` written as `..` and every other character as it is: ...
  A `--pr <N>` review uses `.pr<N>` in place of the
  branch (`2026-12-15-_.pr42`), ... and a review with no
  branch (detached HEAD) uses `.<short HEAD SHA>` (`2026-12-15-_.a1b2c3d`).
```

The build-loop key is "`<stem>`, the brief's file name without `.md`" (`skills/code-review/SKILL.md:1301`), and a file name holds no `/`. The guard names exactly three files:

```
skills/code-review/SKILL.md:504-507
   **Stale-replicate guard:** before dispatching, delete or overwrite any existing replicate
   of this review, `docs/reviews/code-fact-check-report-r1-<key>.md`, `-r2-<key>.md`
   or `-r3-<key>.md` (named per [Output Locations](#output-locations); those three names
   exactly, never a glob: ...
(excerpt ends :507; the guard paragraph continues to :517 — read)
```

Executed: `probe.sh` ran `git check-ref-format --branch` on 12 names and applied the key's substitution (`${b//\//..}`) to each accepted one. Accepted names (`feat/x`, `a/b/c`, `a./b`, `x/y-r1`, a 61-part name) all gave keys with no `/`; `a\b`, `a//b`, `/a`, `a/`, `a..b`, `a/.b` were refused. Since the substitution replaces every `/` (bash `${var//pattern/repl}` is global), no accepted branch can leave one. The 61-part name gave a 181-character key part, which is where the filename-length residue in Scope comes from.
Command: `timeout 120 bash .../final/submitted/probe.sh .../final/submitted/src`; cwd `.../final/submitted`; exit 0; 2026-12-15T23:29:28Z.

**Evidence:** `skills/code-review/SKILL.md:1299-1312`, `skills/code-review/SKILL.md:504-517`, /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/submitted/logs/probe.txt

---

## Claim 75: "Every loop name for the 11 kinds × 4 labels passes the real `ownfile`, and this branch's non-loop key is refused."

**Submitted by:** security-reviewer
**Location:** `test/skills/code-review-report-names.bats:138-153`, `scripts/lib/dev-cycle-read.sh:1049-1054`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 44 names (11 tree kinds × no label, r1, r2, r3) built with stem `2026-12-15-critic-report-names` and status `A`, against the real `ownfile`, and the same 44 under key `2026-12-15-_fix..critic-report-names`; does not establish acceptance under status `M`/`D` (refused by design, one case checked), for upper-case names, or that `ownfile` refuses a non-loop key of a branch whose name itself ends in `-<stem>` (it is a suffix match, as research doc :166 records).
**Legibility-target:** for-orchestrator-synthesis

The rule is a suffix match on an added file directly under `docs/reviews/`:

```
scripts/lib/dev-cycle-read.sh:1049-1054
ownfile() {
  local b="${1#docs/reviews/}"
  [[ -n "$2" ]] || return 1
  if [[ "$1" =~ ^docs/working/(research|plan|checkpoint|handoff|test-strategy)-(.+)\.md$ && "${BASH_REMATCH[2]}" == "$2" ]]; then return 0; fi
  [[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
}
```

Executed twice. (1) `timeout 300 bats test/skills/code-review-report-names.bats` in the copy: 8/8 ok, including test 7 ("every build-loop name passes the gate's real own-file rule, and the branch's non-loop key does not"); exit 0, 2026-12-15T23:29:11Z, cwd `.../final/submitted/src`. (2) An independent loop in `probe.sh` over the kinds read from the tree (11 found): "loop names passed=44 refused=0; non-loop refused=44 accepted=0". The non-loop name ends `-_fix..critic-report-names.md`, which is not `-2026-12-15-critic-report-names.md`, so the suffix test fails. Note the `r1`-`r3` labels apply only to fact-check replicates per the rule (`SKILL.md:1296`); the test's 44 is a superset of the names the rule produces, which only strengthens the claim.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1042-1054`, `test/skills/code-review-report-names.bats:138-153`, /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/submitted/logs/c75-bats.txt, /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/submitted/logs/probe.txt

---

## Claim 76: "A build loop's rubric is now `code-review-rubric-<stem>.md`, so Step 1 and short-circuit step 6 can find it, and loop passes after the first run at `<sha>..HEAD` rather than the whole branch."

**Submitted by:** performance-reviewer
**Location:** `skills/code-review/SKILL.md:111-128`, `skills/code-review/SKILL.md:752-762`, `docs/working/research-2026-12-15-critic-report-names.md:26`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the skill text: the rubric name a stem-keyed review writes and the name Step 1 and step 6 look up now agree, and Step 1's partial-range condition; does not establish that agents derive the key the same way on every pass (prose, not code: research doc :176), nor partial scope when the stamp is not an ancestor (rebase), equals HEAD, or the rubric is closed (`Loop closed at`), which every later loop on the same brief starts from.
**Legibility-target:** for-orchestrator-synthesis

Step 1 now names the file by key:

```
skills/code-review/SKILL.md:111-114
**Loop-pass default range.** On a `--loop-pass` run with none of the flags above, review only
what changed since this loop's last review. The loop's rubric is `docs/reviews/code-review-rubric-<key>.md`,
`<key>` this review's key per [Output Locations](#output-locations): in a build loop, the one file
named after its brief's stem; ...
```

and the writer uses the same name (`SKILL.md:1260`: "Save as `docs/reviews/code-review-rubric-<key>.md`"). Step 6 reads "the loop's rubric (identified as in [Step 1]...)" (`SKILL.md:753-754`). The mechanism and conclusion hold. The missing qualifiers are in the partial-range rule itself:

```
skills/code-review/SKILL.md:119-126
... If that
file exists, its stamp is an ancestor of HEAD (`git merge-base --is-ancestor <sha> HEAD`) and
differs from HEAD, the scope is `<sha>..HEAD`, ... If there
is no such file, or its stamp is missing, is not an ancestor (including a git error on the stamp),
or equals HEAD, use full-branch scope. If that file carries a `Loop closed at <sha>` line under
its `Commit:` line, the previous loop has ended and this pass starts a new one: use full-branch
scope, ...
(excerpt ends :126; the paragraph continues to :135 — read)
```

So "passes after the first" run partial only within one loop and only while each pass's stamp stays an ancestor; because a stem key never changes (`SKILL.md:1304-1305`), a second loop on the same brief also opens with a full-branch pass. Precise version: "...and, within one loop, passes after the first run at `<sha>..HEAD` while the stamp is an ancestor of HEAD and the rubric is not closed."

**Evidence:** `skills/code-review/SKILL.md:111-135`, `skills/code-review/SKILL.md:753-762`, `skills/code-review/SKILL.md:1260`, `skills/code-review/SKILL.md:1299-1306`, `docs/working/research-2026-12-15-critic-report-names.md:26`, `docs/working/research-2026-12-15-critic-report-names.md:176`

---

## Claim 77: "The 'and the run has no `--pr`' condition keeps a `--pr` review of a brief's branch on its own `.pr<N>` key, so it never reads or rewrites the loop's rubric stamp."

**Submitted by:** performance-reviewer
**Location:** `skills/code-review/SKILL.md:1300-1301`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a `--pr` review keyed to a brief only through the brief's `Branch:` line, which the condition sends to `.pr<N>`; does not establish the other route, where the run's instructions name the brief, to which the `--pr` condition does not attach, so such a `--pr` run takes the stem key and writes the loop's rubric.
**Legibility-target:** for-orchestrator-synthesis

The condition is attached to the second alternative only:

```
skills/code-review/SKILL.md:1299-1301
- **For a build-loop brief**: when the review serves a brief, `docs/working/briefs/<stem>.md`
  (the run's instructions name it, or its `Branch:` line names the branch under review and
  the run has no `--pr`), the key is `<stem>`, ...
(excerpt ends :1301; the bullet continues to :1306 — read)
```

On the `Branch:`-line route the claim holds: the run falls to the "Otherwise" bullet, which gives `.pr<N>` (`SKILL.md:1310-1311`). It also cannot read the stamp for its range, since `--pr` is one of "the flags above" that turn off the loop-pass default (`SKILL.md:105`, `:111`). But "never" overreaches: if the run's instructions name the brief, the parenthesis's first alternative applies whatever the flags, the key is the stem, and the pass rewrites that rubric's `Commit:` line ("Each pass rewrites the rubric's `Commit:` line to the HEAD it reviewed", `SKILL.md:130-131`). The commit that added the condition scopes it the same way ("a --pr review never keys on a brief through its Branch: line", 7a86f525 body), as does research doc :175 ("`--pr` never takes this route"). Precise version: "...keeps a `--pr` review that is not told to serve the brief on its own `.pr<N>` key."

**Evidence:** `skills/code-review/SKILL.md:103-111`, `skills/code-review/SKILL.md:128-131`, `skills/code-review/SKILL.md:1299-1312`, `docs/working/research-2026-12-15-critic-report-names.md:175`, commit 7a86f525

---

## Claim 78: "Build loops in flight at merge pay no transition cost, because loops already named their rubric after the brief stem; only non-loop review-fix loops already running on an old-shape rubric get one full-branch pass."

**Submitted by:** performance-reviewer
**Location:** `docs/working/research-2026-12-15-critic-report-names.md:17`
**Type:** Behavioral / Performance
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the premise (how loops named their rubrics) for the open loop branches and the closed 2026-12-10..15 briefs in this repository as of 258c310c's refs; does not establish which skill copy a running loop loads (installed copy vs. branch), so whether a given in-flight loop meets the new rule before it ends is not shown.
**Legibility-target:** for-orchestrator-synthesis

The premise is refuted by the repository's own files. The research doc's row is one shape among several, not the loops' rule:

```
docs/working/research-2026-12-15-critic-report-names.md:17
| Build loops, rubric named after the brief stem, not the branch slug | `code-review-rubric-<STEM>.md` | `code-review-rubric-2026-12-15-health-check-getcwd-warning.md` (branch `test/health-check-getcwd-warning`) |
```

Executed (git commands run in the worktree, read-only, 2026-12-15 ~23:30Z): for each brief, its `Branch:` line and the rubrics on its branch. Open, unmerged loop branches with briefs still in `docs/working/briefs/`:

- `feat/override-log-prefilter` (stem `2026-12-14-override-log-prefilter`): `code-review-rubric-2026-12-14-feat-override-log-prefilter.md` and `code-review-rubric-2026-12-15-feat-override-log-prefilter.md` — branch slug; the newer one carries `Loop-pass short-circuit: used at 7f10210e` and `Fact-check runs: 1, 1, 3, 3, 3`.
- `feat/git-exec-state-answer-filter`: `code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md` (plus five older slug rubrics) — branch slug.
- `research/probe-rerun-2-1-348`: `code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md` — branch slug.
- `feat/no-workflow-baseline-arm`: `code-review-rubric-2026-12-15-no-workflow-baseline-arm.md` — the stem; the only one of the four.

On main, of the 2026-12-10..15 briefs, only 4 have a `code-review-rubric-<stem>.md` (q429, edit-deny-untested-cases, fix-drift-unverified-claim-score, health-check-getcwd-warning); about 11 others (e.g. `...-2026-12-15-feat-answers-file-range-line.md`, `...-2026-12-15-feat-lite-review-pin-sonnet.md`, `...-2026-12-14-fix-bound-review-by-choice.md`) carry the branch slug.

Consequence for the slug-named loops: the old Step 1 found them (it looked for `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`, diff of `SKILL.md` at old :111-113), so they ran partial passes; after merge Step 1 looks for `code-review-rubric-<stem>.md` (`SKILL.md:112-114`), finds none, and runs full-branch. The marker and `Fact-check runs:` carry-over is stated only "outside a build loop" (`SKILL.md:760-761`), so the override-log-prefilter loop's used short-circuit would not be seen, allowing a second one in that loop. The cost the claim assigns only to non-loop reviews therefore also falls on most in-flight build loops; the stem-named loops are the ones that *gain* (old Step 1 never found their rubric, per research doc :26). (paraphrased — no quote available because the counts come from `git ls-tree`/`git diff --name-only` listings over several branches, not a source snippet.)

Commands (cwd `/workspace/.worktrees/wt-2026-12-15-critic-report-names`, all exit 0): a loop over `git ls-tree --name-only -r main docs/working/briefs/` reading each brief's `Branch:` line and counting `code-review-rubric-<stem>.md` in `git ls-tree main docs/reviews/`; `git diff --name-only main...<branch> -- docs/reviews | grep rubric` per open branch; `git merge-base --is-ancestor <branch> main` (all four: not merged); `git show feat/override-log-prefilter:docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md | head -3`. Re-run under `timeout 30` per git call with output captured to `.../final/submitted/logs/c78-rubric-names.txt` (cwd the worktree, exit 0, 2026-12-15 ~23:31Z); refs are time-varying, so this is true as of the worktree's refs at that time.

**Evidence:** /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/submitted/logs/c78-rubric-names.txt, `docs/working/research-2026-12-15-critic-report-names.md:17`, `docs/working/research-2026-12-15-critic-report-names.md:26`, `skills/code-review/SKILL.md:111-118`, `skills/code-review/SKILL.md:760-762`, branches `feat/override-log-prefilter`, `feat/git-exec-state-answer-filter`, `research/probe-rerun-2-1-348`, `feat/no-workflow-baseline-arm`

---

## Claim 79: "`rubric_lines` builds its candidates only from a merge's changed paths, so its cost does not grow with the files in `docs/reviews/`; `ownfile` runs no subprocess."

**Submitted by:** performance-reviewer
**Location:** `scripts/lib/rubric-check.sh:281-330`, `scripts/lib/dev-cycle-read.sh:1042-1054`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `rubric_lines` from signature to end (:281-361) and `fp_blob`, and `ownfile` on both of its branches; does not establish the cost of the callers' own path listing (build-loop.sh :1946/:1963, landings.sh :91), of `answers_index`/`check_answer` (which scale with question entries, not `docs/reviews/`), or that cost is flat in the number of rubrics a merge itself changes (it is linear in those).
**Legibility-target:** for-orchestrator-synthesis

Candidates come only from the PATHS array the caller passes:

```
scripts/lib/rubric-check.sh:287-298
  for i in "${!rl_ps[@]}"; do
    p="${rl_ps[$i]}"
    [[ "$p" == docs/* ]] || code=$((code + 1))
    [[ "${rl_ss[$i]}" == [AM] && "$p" =~ ^docs/reviews/([^/]*-)?code-review-rubric[^/]*\.md$ ]] || continue
    b="${p##*/}"
    if [[ "$b" =~ ^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$ ]]; then
      ...
    else files+=("$p"); fi
  done
(excerpt ends :298; the function continues to :361 — read)
```

The rest of the function reads each chosen file by path (`fp_blob "$sha" "$f"`, which runs `ls-tree "$1" -- "$2"` for that one path, `scripts/lib/landings.sh:30`) and runs `git rev-list ... -- "$f"` per file (`rubric-check.sh:353-354`); nothing lists `docs/reviews/`. `ownfile` (quoted under claim 75) is `[[ ]]` tests and parameter expansion only.

Executed: `probe.sh` sourced `dev-cycle-read.sh`, set `PATH=/nonexistent`, `hash -r`, and called `ownfile` on an own review name (exit 0) and on a working-doc path that misses (exit 1); both returned normally, so neither branch needs an external command. Command: `timeout 120 bash .../final/submitted/probe.sh .../final/submitted/src`; cwd `.../final/submitted`; exit 0; 2026-12-15T23:29:28Z.

**Evidence:** `scripts/lib/rubric-check.sh:233-361`, `scripts/lib/landings.sh:28-36`, `scripts/lib/dev-cycle-read.sh:1042-1054`, /tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/submitted/logs/probe.txt

---

## Claims Requiring Attention

### Incorrect
- **Claim 78** (`docs/working/research-2026-12-15-critic-report-names.md:17`): most loops named their rubric after the branch slug (3 of 4 open loop branches, about 11 of 15 recent closed briefs), so those loops lose partial scope and the short-circuit marker after merge; the transition cost is not confined to non-loop reviews.

### Mostly Accurate
- **Claim 76** (`skills/code-review/SKILL.md:111-128`): add the qualifiers — partial scope only within one loop, while the stamp is an ancestor of HEAD and the rubric is not closed.
- **Claim 77** (`skills/code-review/SKILL.md:1300-1301`): the `--pr` condition guards only the `Branch:`-line route; a `--pr` run whose instructions name the brief still takes the stem key.

---

## Goal-Alignment Note

- **Success criterion restated verbatim:** "A code-fact-check report saved to /workspace/.worktrees/wt-2026-12-15-critic-report-names/docs/reviews/code-fact-check-submitted-claims-2026-12-15-critic-report-names.md, first line `Commit: 258c310c`, verdicting each submitted claim per the skill's "Submitted claims" section, claims numbered from 74."
- **Answered:** all six submitted claims (74-79) are verdicted with the seven mandatory fields, `Submitted by`, and `Legibility-target`; executed provenance is given for 74, 75, 78 and 79.
- **Out of scope:** no fresh claim harvesting; no edits to the hallucination log or any other worktree file (Claim 78 mischaracterizes naming practice and fabricates no symbol, so it would not qualify for the log anyway).
- **Escalate:** Claim 78 is a refuted endorsement and should not be counted as a ✅. The underlying fact (in-flight slug-named loops get a full-branch pass and lose their short-circuit marker after merge) may deserve a finding or a research-doc note; that is for synthesis to decide.
