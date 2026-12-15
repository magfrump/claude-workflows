Commit: c74f03ff

# Architecture Review — feat/git-exec-state-answer-filter (pass 1)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (14 files, about 1,080 lines); enclosing code read: `check_answer`, `answer_word` and the contract block (`scripts/lib/dev-cycle-read.sh:25-45, 1320-1486`), `approval()` (`scripts/build-loop.sh:1981-2009`), `cc-exit-scan.sh`'s record grammar and tag mode
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report.md` (54 claims); trust boundaries from `docs/reviews/security-review-2026-12-08-git-exec-state-c2-final.md` (Commit: `014fab74`), which predates this diff, so its boundaries may be stale (its B4 still names `GES_SEEN_AWK`, which this unit removes)

Trigger categories: module structure (new `scripts/lib/git-exec-state.sh`, a new `scripts/` → `devcontainer-config/` dependency), public API (`--git-exec-baseline`, a third argument on `git_exec_snapshot`, a widened `GATE_CODE`), data model (the baseline file format, tag-mode records). In scope.

## Dependency Map

- `scripts/dev-cycle.sh` sources `scripts/lib/dev-cycle-read.sh` (unchanged direction) and now `scripts/lib/git-exec-state.sh` through `ges_ok` (checked: regular file, parses), and runs the lib's two entry points only inside `ges_run`'s subshell.
- `scripts/lib/git-exec-state.sh` depends on two things:
  - the reader lib, through its globals: `check_answer` + `ANSWER_HEADING`, `answer_word`, `rawfile` (and `ROOT_REAL`, `MAIN_SHA` indirectly). It does not depend on the reader's internals: it reads no questions or answers file itself. That is the real change from the earlier branch.
  - `devcontainer-config/cc-exit-scan.sh` (and `cc-gitdir.sh`), sourced by physical path `../../devcontainer-config/` inside the subshell. It uses `git_exec_snapshot` in a new tag mode, plus `scan_diff` and `scan_vis`. `GES_PERL` parses the scan's record grammar, including kind names and attribute strings.
- `devcontainer-config/install.sh` now copies the two scan files under `claude-home/devcontainer-config/`, so the image keeps the repo's relative layout. `GATE_CODE` (reader lib) widens to the two scan files, so a launcher scan change is now gate code: it needs a merge-gate entry and an image release with 11 checks.
- `scripts/build-loop.sh` `approval()` is the second consumer of `check_answer`'s printed line + `ANSWER_HEADING`. There is no shared helper. The pattern is copied.
- No cycle: the scan knows nothing about `scripts/`, and the reader lib knows `git-exec-state.sh` only in comments.

The direction is defensible. The digest (the volatile policy layer) depends on the scan, the more stable capability that the launcher already ships and tests. The cost is in the deployment and release paths, not in code direction (finding 3).

## Findings

#### 1. 7c entries are filed under the `you: fyi` route, whose usual answer (`seen`) is a decline

**Severity:** Coupling
**Location:** `skills/dev-cycle/SKILL.md:446`; `scripts/lib/git-exec-state.sh:118`, `:131`
**Move:** 3 (module boundary): the contract between the questions grammar and the accept rule
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
- `SKILL.md:446`: `None: file one `you: fyi` entry under that heading (Q-NNN the new ID), quoting the records and the hash line; its body tells the owner that `Q-NNN: [1]` or `Q-NNN: keep` accepts this state as the new baseline and that `seen` does not.`
- `git-exec-state.sh:118`: `# reads no line of the questions files or the answers files. check_answer reads "seen" as unrecognized, so it declines.`

The global questions grammar defines `you: fyi` as "a quick read to acknowledge, answered `seen`". The accept rule is now a filter on `check_answer`, which reads `seen` as `unrecognized`. So the route the cycle files under, and the vocabulary that the accept rule (correctly) requires, disagree. The only bridge is a line of entry body text asking the owner to break the route's convention. The predictable owner answer becomes a `declined:`. The SKILL text then routes that to "revert the change, or file the owner's explanation as a new entry": a re-ask that costs attention, with no code fault behind it.

The earlier branch's design accepted `seen`, so `fyi` was the right route then. The filter design removed that acceptance, but the route was never revisited. The structural problem is that two contracts (route grammar, answer reader) are now inconsistent and joined only by prose.

**Recommendation:** File 7c entries as `you: judgment` with a two-row options table (`[1] accept this state as the baseline`, `[2] revert it`), the same shape as merge entries. Then the route's answer grammar is exactly what `check_answer` reads as `keep`/`drop`, and `seen` is not an expected answer at all. Update `SKILL.md:446` and the residual in research-2026-12-07 section 9 together.

#### 2. The rule refuses open entries only because of an unstated property of `check_answer`'s output

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:128-137` (enclosing `ges_baseline()` `:124-148`); producer `scripts/lib/dev-cycle-read.sh:1485-1486`; comment `scripts/lib/git-exec-state.sh:115-117`
**Move:** 7 (coupling surface)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
- `git-exec-state.sh:129`: `    "keep $1") ;;`
- `git-exec-state.sh:136`: `        || ges_refuse "$1 is not marked ANSWERED in the questions files on the default branch: an answers file answers it, and the cycle closes the entry first"`
- `dev-cycle-read.sh:1486`: `  if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi`
- `git-exec-state.sh:116`: `# build-loop.sh's approval(): check_answer's printed line compared whole, and the entry's heading (ANSWER_HEADING) pinning`

The rule is designed to be narrower than `check_answer` and `approval()`: an open entry answered from an answers file refuses. That narrowing is not a reading of its own. It relies on a fact about `check_answer`'s output: a bare `keep ID` is printed only when the entry is marked ANSWERED (row 22), and the ` from PATH:LINE` suffix appears exactly for an open entry (row 21, `:1486`). `check_answer`'s contract block documents the rows but not that callers depend on the suffix meaning "open".

Suppose a later change prints row 21 bare, or adds a closed-entry reading with a suffix (for example a range-line reader, `Q-A..B: [N]`). Then 7c silently widens to answers-file acceptance, or its message at `:136` becomes wrong. The differential test (`git-exec-state.bats:144`) proves only "writes ⇒ keep", which would still hold. Only the single end-to-end case at `git-exec-state.bats:202` would catch the widening.

The comment at `:115-117` also says the rule "is build-loop.sh's approval()", but `approval()` accepts `keep ID from PATH:LINE` (fact-check claim 33). That misdirects anyone who changes one consumer by reading the other.

On the range-line question asked in the brief: a new answer shape that `check_answer` reduces to the same `keep|drop|done|unrecognized ID[ from P:L]` line touches neither consumer. Any new line shape falls to the `*)` arm, which refuses in both consumers (`git-exec-state.sh:134-137`, `build-loop.sh:2005`). Unmodelled output fails closed. The risk is a change in meaning within an existing shape, not a new shape.

**Recommendation:** Add one sentence to `check_answer`'s contract (`dev-cycle-read.sh:1326-1331`): the ` from PATH:LINE` suffix is printed exactly when the entry is open (row 21), and `ges_baseline` refuses on it. In the row table, mark row 21 as pinned by `git-exec-state.bats`'s open-entry case. Correct `git-exec-state.sh:115-117` to "approval()'s pattern without its answers-file acceptance (an open entry refuses)".

#### 3. A digest lib sourcing a launcher tool: layout, staging and release coupling across two trees

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:13-21`; `devcontainer-config/install.sh:510-512`; `scripts/lib/dev-cycle-read.sh:1064` (`GATE_CODE`)
**Move:** 1 (dependency direction), 4 (layers)
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
- `git-exec-state.sh:13`: `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd -P)" && GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh" || GES_SCAN=""`
- `install.sh:510`: `  # scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo.`
- `dev-cycle-read.sh:1064`: `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`

The direction is not inverted (see the Dependency Map), but the edge crosses a deployment boundary. Three things now move in lockstep:
- the repo layout: `scripts/lib` sits two levels under the scan's directory;
- `install.sh` copying exactly those two files into `claude-home/devcontainer-config/`. A third file sourced by the scan later (it already sources `cc-gitdir.sh` by its own relative path) must be added in three places: `install.sh`, `GATE_CODE`, and `ges_load`'s list at `:16`;
- `GATE_CODE` plus its copies (the SKILL.md PATHS line, the release paste's check count 9 → 11, the test literal).

`cc-exit-scan.sh` was a launcher-side file. Every change to it, including host-only exit-warning work, now goes through the merge gate and an image release, a cost paid on every future scan edit. This edge also coincides with `B5` (and source `S7`) from `docs/reviews/security-review-2026-12-08-git-exec-state-c2-final.md` (Commit: `014fab74`; that security review predates this diff, so the boundary may be stale): sourcing by physical path into gate code is the trust-relevant crossing.

**Recommendation:** Keep the structure for this unit, but make the contract explicit. In `cc-exit-scan.sh`'s header, list the files a consumer must stage beside it and name its two consumers (launcher; digest 7c). Derive `ges_load`'s file list and `install.sh`'s copy list from one variable or one test assertion, so a new sourced helper cannot be added to one and not the other. If the scan's snapshot keeps growing digest-only modes, the cleaner end state is a neutral shared lib that both `devcontainer-config/` and `scripts/` stage. That is a separate unit, because it moves `B5`.
**Security implication:** moving the snapshot core to a neutral location would relocate the `B5`/`S7` crossing (what is sourced as gate code, from where). That decision belongs to a combined architecture/security review.

#### 4. GES_PERL keeps its own copy of the scan's worktree-layout rules and attribute formats

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:25-28`, `:39-45`, `:53-54`
**Move:** 7 (content coupling)
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
- `git-exec-state.sh:28`: `# The scan's scan_std_worktrees has its own layout test (the exit warning's), stricter but for path bytes; the two are not shared.`
- `git-exec-state.sh:42`: `    if ($f->[0] eq "F" && $f->[1] eq "commondir-file" && $x eq "$p/commondir" && $f->[3] =~ /\Afile [0-7]+ \Q$std\E\z/) { $c = 1 }`
- `git-exec-state.sh:53`: `    else { $f->[3] =~ s/\Alink -> (.*) (file [0-9a-f]{16}|dir|other|dangling)\z/"link -> " . hn($1) . " $2"/se;`

The perl post-filter decides which context counts as "a loop worktree's own files", from the scan's record kinds (`dotgit`, `commondir-file`, `hooksdir`) and from the exact text of the scan's attribute field (`file MODE HASH16`, `link -> T KIND`, `missing`). Those are the scan's internals, not its documented record grammar. The scan already has the authoritative rule for the same question (`scan_std_worktrees`), and the comment admits the two differ.

Failure modes when the scan changes its attribute text:
- the drop at `:42` stops matching. Every loop worktree's records then enter the hash, producing a loud false `changed:` and a re-ask of the owner. Fail-safe, but it costs owner attention.
- the link-target hash at `:53` stops applying, so a link target shows raw. `:58`'s `@` catch-all still hides userinfo.

Both are silent until a run shows them. The only guard is the tag-mode test at `git-exec-state.bats:208`, which checks that the untagged records are unchanged, not that the attribute formats GES_PERL parses are unchanged. The tag mode already makes the scan the place that knows contexts (`_snap_nested ... tag`). The decision "this context is a standard linked worktree" is the scan's knowledge, not the digest's.

**Recommendation:** Move the standard-worktree decision into the scan's tag mode, for example a per-context flag record computed with `scan_std_worktrees`'s rule, so one layout test exists. Leave GES_PERL as the hashing/redaction pass only. Short of that, add a test that fails when the scan's `commondir-file` and `link` attribute formats change, naming GES_PERL as the consumer.
**Security implication:** this moves the drop decision that `B2` (same security review, Commit `014fab74`, stale relative to this diff) places in GES_PERL into the scan, behind `B1`. The decision would then sit before the redaction pass instead of after it. A combined review should confirm that the drop still keys on the scan's own walk and not on S1-shaped path text.

#### 5. `approval()` and `ges_baseline` repeat the same consume-the-answer pattern; two callers is the right number for now

**Severity:** Informational
**Location:** `scripts/build-loop.sh:1990-2009`; `scripts/lib/git-exec-state.sh:124-141`
**Move:** 8 (extension points)
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
- `build-loop.sh:1994-1995`: `  # In this shell, to a file: ANSWER_HEADING would not leave a $(...).` / `  check_answer "$1" > "$GATE_TMP/answer"; raw="$(< "$GATE_TMP/answer")"`
- `git-exec-state.sh:126-127`: `  # In this shell, to a file: ANSWER_HEADING would not leave a $(...).` / `  check_answer "$1" > "$2/answer"; out="$(< "$2/answer")"`

The two functions share the call idiom (check_answer in this shell, to a file, then read the global `ANSWER_HEADING`), the case over `keep|drop|done|open|skip|*`, and an exact heading comparison. They differ in policy. `approval()` treats `keep ID from P:L` as keep; `ges_baseline` refuses it. The heading check is equality in one and a regex with a captured hash in the other. The messages differ too.

A shared helper would need a policy flag (control coupling) to express the one real difference. With two callers that is not worth it. The part worth sharing is the side-channel idiom. `ANSWER_HEADING` is a global set by the callee and valid only after an in-shell call, and each new consumer has to rediscover the "to a file" rule from a comment. `check_answer` resets it on entry (`dev-cycle-read.sh:1416`), so neither caller can read a stale value today.

**Recommendation:** No change now. When a third consumer appears, add one reader-lib helper, e.g. `answer_of ID FILE` that sets `ANSWER_LINE` and `ANSWER_HEADING` in the caller's shell, and leave the accept policy (with or without suffix) in each caller.

#### 6. One file holds measurement and acceptance policy; acceptable at 152 lines

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:59-110` (snapshot, hash, split, render) and `:113-148` (accept rule)
**Move:** 2 (responsibility boundaries)
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
- `git-exec-state.sh:113`: `# The accept rule (brief 2026-12-15-git-exec-state-answer-filter; the research doc's section 9) is a filter on the cycle's`

The lib changes for two unrelated reasons: what git would execute (scan format, redaction, data-only keys), and how the owner's answer is read. They share only `ges_hash`, `ges_snapshot` and the heading slug. The seam is already clean: the accept rule calls the measurement functions and nothing flows back. At this size, splitting would add a file and a source edge for little gain.

**Recommendation:** Keep one file. Split the accept rule out if a second baseline kind (another state the owner accepts by entry) reuses it. It would then become a generic "pinned-hash entry accepts" helper beside `approval()`.

## What Looks Good

- **The structural answer to the earlier branch's finding works.** The lib no longer reads any questions or answers file. The rule is a function of `check_answer`'s printed line plus `ANSWER_HEADING`, so a change to the answer grammar (labels, answers files, history rules) reaches 7c only through the reader's output. That is the right coupling level: data coupling on a one-line output. Unmodelled lines fail closed (`*)` refuses), and `answer_word` is reused as the one suffix classifier rather than re-parsed.
- **`ges_run`'s subshell** keeps the scan's roughly 100 `_snap_*` and `scan_*` names, its `cd`s and its `TMPDIR` out of `dev-cycle.sh`'s shell. Mapping "non-zero exit" to "NOT checked" turns a `set -u` death in borrowed code into a reported state instead of a half-printed section. `ges_ok` gives the lib the same checked-source treatment as `lib/migrations.sh`.
- **Tag mode is additive.** It is opt-in on a third argument, rejects unknown modes (`[ "$#" -le 2 ] || [ -n "$_snap_tagon" ]`), and is pinned by a test that untagged output is the launcher's. The launcher's contract is unchanged.
- **The baseline has a single writer** (`ges_baseline`) behind a single CLI mode, with a versioned header (`GES_HDR`). Its storage sits in the common git dir, outside the tree a loop can merge.
- **The heading pin** (`Q-NNN · git-exec-state-<hash16>`) reuses the merge-entry convention, so one mental model covers both "the owner approved this exact thing" flows.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | 7c entries filed as `you: fyi`, whose usual answer `seen` declines | Coupling | `skills/dev-cycle/SKILL.md:446` | High |
| 2 | Narrowing rests on an unstated meaning of check_answer's ` from ` suffix; comment misnames approval() | Coupling | `scripts/lib/git-exec-state.sh:115-137` | High |
| 3 | Digest lib → launcher scan: layout/staging/GATE_CODE lockstep across trees | Coupling | `scripts/lib/git-exec-state.sh:13-21` | Medium |
| 4 | GES_PERL copies the scan's worktree-layout rule and attribute formats | Coupling | `scripts/lib/git-exec-state.sh:39-54` | Medium |
| 5 | approval()/ges_baseline repeat the pattern; no helper until a third caller | Informational | `scripts/build-loop.sh:1990-2009` | Medium |
| 6 | Measurement and acceptance policy in one file; fine at this size | Informational | `scripts/lib/git-exec-state.sh:113` | Medium |

## Overall Assessment

The change improves on the earlier branch structurally. Replacing a second reader with a filter on the reader's one-line output removes the class of drift that kept reopening at review, and the code's coupling to `check_answer` is narrow and fails closed. There is no Structural finding.

The most important concern is at the contract level, not in the code (finding 1). The filter makes `seen` a decline, but the cycle still files 7c entries under the route whose answer is `seen`, so the design's main cost (owner re-asks) is built into its routing. Finding 2 is a cheap documentation pin that protects the narrowing the author chose. Findings 3 and 4 are the price of reusing the launcher's scan: both are fixable in place, and finding 4 is better fixed by moving the layout decision into the scan's tag mode. Since that moves the `B2` drop decision, it needs the security reviewer's read too.

One trust-boundary note for the human: the referenced security review's `B4` still describes the removed `GES_SEEN_AWK` second reader. The current `B4` is `check_answer` alone, and that map should be refreshed by this pass's security review.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/architecture-review-2026-12-15-git-exec-state-answer-filter-p1.md, structured per the architecture-review skill.
- Answered: yes
- Out of scope: correctness of the redaction and the exploitability of the recorded residuals (security-reviewer's escalation); research docs read only where they state structure; tests not run (fact-check ran them 11/11).
- Escalate: findings 3 and 4 carry security implications (B5/S7 and B2), so they should go to a combined read with the security reviewer. The security review's Trust Boundary Map B4 is stale for this unit. Finding 1 changes the route for owner entries, so it should be checked against the api-consistency/workflow owner.
- Decisions I made: I read the most recent security review (2026-12-08 final, Commit 014fab74) as the trust-boundary source, though it predates this diff. I rated finding 1 Coupling, not Structural, because it is a contract mismatch fixable by a one-line route change, not misplaced code.
