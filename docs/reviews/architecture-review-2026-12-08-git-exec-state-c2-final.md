Commit: 014fab74

# Architecture Review — feat/git-exec-state-c2, final confirming pass

**Scope:** whole branch, `git diff main...HEAD` (merge base e9e38cce; review reports excluded), as saved at `/tmp/claude-scratch-c2/2026-12-07-git-exec-state-c2/final.diff`
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report-2026-12-08-git-exec-state-c2-final-r{1,2,3}.md` (k=3; one Incorrect root, reported by all three: `ges_seen_files`' answers-file window diverges from `check_answer`'s when `Opened:` is not a real day). Trust boundaries come from `docs/reviews/security-review-2026-12-08-git-exec-state-c2-d2p1.md` (Commit: `09aa2e88`). That security review predates this diff's last fix commit (7468d58b), so its boundary may be stale.

Scope check: in scope on all four trigger categories.
- **Module structure:** new module `scripts/lib/git-exec-state.sh`, plus a new edge from `scripts/` into `devcontainer-config/`, staged by `install.sh`.
- **Public API:** `git_exec_snapshot` gains `tags [config|attributes <file>]...`. `dev-cycle.sh` gains `--git-exec-baseline`.
- **Data model:** the tag-mode record format (a context field on every record, a position on C records) and the baseline file format (`# git-exec-state baseline v1`).
- **Cross-cutting:** `GATE_CODE` is widened to name two host tools, and `ges_baseline`'s answer rule is layered over `check_answer` and `answers_index`.

## Dependency Map

- `scripts/dev-cycle.sh` sources `scripts/lib/dev-cycle-read.sh`, then sources `scripts/lib/git-exec-state.sh` lazily through `ges_ok`. It refuses if the file is a symlink or does not parse.
- `scripts/lib/git-exec-state.sh` sources `devcontainer-config/cc-exit-scan.sh`, which in turn sources `cc-gitdir.sh`. The lib finds the scan by its physical path, `<lib>/../../devcontainer-config/`. It calls only the scan's public functions: `git_exec_snapshot` (tag mode plus extra files), `scan_diff` and `scan_vis`. It parses the tag-mode record format in `GES_PERL`, which dies on any other shape. Dispatch 2's fix removed the old reach into the scan's private `_snap_*` helpers and locals.
- `scripts/lib/git-exec-state.sh` also depends on `scripts/lib/dev-cycle-read.sh`:
  - **Public functions and variables:** `check_answer`, `answers_index` and its `ANS_ROWS` row layout, `main_entry`, `FENCE_AWK`, `rawfile`, `MAIN_SHA`.
  - **The text of awk programs:** `GES_SEEN_OPT` renames `function option(` inside `OPTION_AWK`. `GES_SEEN_AWK` is that result plus `ANSWER_AWK`'s suffix.
- `devcontainer-config/cc-isolated.sh`, the host launcher, uses `cc-exit-scan.sh` with two arguments, so tag mode is off. The fact-check's three runs found its output byte-identical to main's.
- `devcontainer-config/install.sh` (`install_devcontainer`) extracts the two scan files from the staged commit into `claude-home/devcontainer-config/`. The image's `COPY claude-home/` puts them at the repo-relative path the lib expects.
- `GATE_CODE` in `dev-cycle-read.sh` now names both scan files. Four places copy it, each pinned by a test: the PATHS line and the merge-entry rule in `SKILL.md`, the header of `build-loop.sh`, and the literals in the orchestrator test.

**Direction.** Code dependencies point the right way. The volatile digest lib depends on the stable, read-only scan primitive, and no code depends back on the digest. The host tool's header names its one tag-mode user, but only as documentation. There is no circular dependency.

**The one structural cost** is that `cc-exit-scan.sh` and `cc-gitdir.sh` now play two roles. They are host tools (decision-log row 71) and also image gate code (`GATE_CODE` and the boundary manifest). That ties the host tool's release cadence to the image: any change now costs a `merge-gate-` entry, a rebuild and a host test. The research doc states this cost, but no decision record holds it yet (finding 5).

## Findings

#### 1. `ges_baseline` restates `check_answer`'s answers-file window instead of taking it from `check_answer`, and the copy has already diverged

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:122-133` (`ges_seen_files`), `:147-153` (`ges_baseline`'s entry loop and call); `scripts/lib/dev-cycle-read.sh:1430-1437`, `:1453-1460` (`check_answer`)
**Move:** 2 (responsibility boundaries), 7 (coupling surface); constraints S3 (one code path per job)
**Confidence:** High (all three fact-checks reproduced the divergence by execution)
**Legibility-target:** for-author

**Evidence:**

`check_answer` normalises the date before windowing:
```
  realday "$opened" || opened=""  # the lib's one date rule: 2026-00-12 is no date
```
```
    if [[ -n "$opened" && "$d" < "$opened" ]]; then
      ...
      [[ "$c" < "$opened" ]] && continue
```
(`dev-cycle-read.sh:1437`, `:1456-1459`; the loop continues to `:1467`, which was read.)

`ges_baseline` re-derives the date itself, from its own second parse of the entry:
```
    hs+="$a"$'\n'; [[ -n "$w" ]] || { w="${t%%$'\n'*}"; o="$(sed -n 3p <<<"$t")"; }
  done
  [[ "$w" == keep ]] && ges_seen_files "$1" "$o" || { echo "declined: ...
```
(`git-exec-state.sh:151-153`)

`ges_seen_files` then repeats the window, without the `realday` rule:
```
    [[ -n "$2" && "$d" < "$2" && "$c" < "$2" ]] && continue
    x="$(git cat-file blob "$MAIN_SHA:$p" | env LC_ALL=C awk -v id="$1" -v n="$l" "$GES_SEEN_OPT"'NR == n { sub(/\r$/, ""); s = $0; sub(/^- /, "", s); print option(substr(s, length(id) + 2)) }')" || return 1
```
(`git-exec-state.sh:129-130`; the function ends at `:133`, which was read.)

**What `ges_baseline` copies.** The question "which answer lines count for this entry" already has one owner: `check_answer`, built on `answers_index`. `ges_baseline` calls `check_answer`, keeps only its one-word verdict, and then rebuilds four of its parts:
1. The loop over `questions.md` and `questions-archive.md` that picks the entry.
2. The three-line result/heading/Opened parse, read from `GES_SEEN_AWK`'s output line 3.
3. The Opened window.
4. `ANSWERS_FILE_AWK`'s per-line parse (`sub(/^- /,…)`, then `option(substr(…))`), applied by re-reading each blob at the row's line.

**How the copy diverged.** It dropped `realday`, the lib's one date rule. With `Opened: 2026-13-45`, `check_answer` compares every answers-file line, while `ges_seen_files` skips older files. So an owner's prose objection that `check_answer` compared is never seen, and the mode prints `baseline written:` (fact-check r1 E4, r2 E4, r3 E4).

**Why this is structural and not only a bug.** The lib's own comment claims the two windows are the same set ("answers_index's rows, those check_answer compares", `:122`). Nothing enforces that claim: there is no shared function and no test that pins the two together. The next change to `check_answer`'s window would leave this copy behind silently, just as the `realday` rule was left behind. Examples of such a change: a new `ANS_BAD` case, a different reading of edited older files, or the HINT rule for a bare `Q-NNN:` line, which `ges_seen_files` reads as an empty option today.

**Where it sits.** This is the B3 boundary in `docs/reviews/security-review-2026-12-08-git-exec-state-c2-d2p1.md` (Commit: `09aa2e88`; that review predates this diff, so the boundary may be stale): owner answer text, then `check_answer` plus `GES_SEEN_AWK`, then the accept decision. The recommendation keeps the boundary's transition point in `check_answer`. It does not move it.

**Recommendation:** Have `check_answer` export what it compared, the same way it already exports `ANSWER_HEADING`. Either:
- `ANSWER_OPENED`, after `realday`, together with the compared rows in an array (say `ANSWER_ROWS`); or
- the window as a small function that both callers use.

`ges_seen_files` would then loop over exactly those rows. If that is deferred, the minimum fix for this pass is to apply `realday "$o" || o=""` before the call, with a test that uses an unreal `Opened:` date. Then the lib's comment at `:122-123` should say it mirrors `check_answer`'s window rather than claim that it *is* that window.

#### 2. The `seen` alias still works by rewriting another module's awk source text

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:116-121`; `scripts/lib/dev-cycle-read.sh:1164-1167`
**Move:** 7 (coupling), 8 (extension points)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
GES_SEEN_OPT='function option(span,   s) { ... return option0(s) }
'"${OPTION_AWK/function option(/function option0(}"; GES_SEEN_AWK="$GES_SEEN_OPT${ANSWER_AWK#"$OPTION_AWK"}"
[[ "$ANSWER_AWK" == "$OPTION_AWK"?* && "$GES_SEEN_OPT" == *"function option0("* ]] || GES_SEEN_AWK=""
```

**What was fixed.** Pass 1's finding 2 is mitigated. `OPTION_AWK`'s comment now names this consumer. A reshaped `OPTION_AWK` empties `GES_SEEN_AWK`, and the mode then refuses with a clear reason (fact-check E5 executed this).

**What remains.** The extension still depends on the text of another module's code: the spelling `function option(`, and `ANSWER_AWK` being `OPTION_AWK` plus a suffix. That is why finding 1's rebuilt reader exists at all. `check_answer` cannot read `seen` as keep, so the lib has to parse the answers a second time.

**Recommendation:** Make the alias an explicit extension point, for example an awk `-v alias=` variable that `option()` consults. `check_answer` and `answers_index` could then produce `seen`-aware results directly. Together with finding 1's exported rows, `GES_SEEN_AWK` and the re-read of each blob would go away. This is a follow-up, not a merge blocker.

#### 3. The rule for "is this a standard loop worktree" still exists twice, and neither code comment names the other copy

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:24-28`, `:36-42` (`GES_PERL`'s layout test); `devcontainer-config/cc-exit-scan.sh:1185-` (`scan_std_worktrees`)
**Move:** 2, 7
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
for my $p (grep { $_ ne "-" && m{\A/[A-Za-z0-9._/-]+\z} } keys %by) { my ($c, $h, $odd, @d) = (0, 0, 0);
```
(`git-exec-state.sh:36`; the rest of the test continues to `:42`, which was read.) The research doc's Residuals paragraph says: "`GES_PERL`'s layout test and `scan_std_worktrees`' differ (the scan tags any dir under a `worktrees/` dir); nothing pins them together (architecture pass 1, finding 4)."

**What is open.** The residual is now recorded in the research doc, which closes the documentation half of pass 1's finding 4. But `grep` finds no mention of `scan_std_worktrees` in `git-exec-state.sh`, and no mention of `GES_PERL` in the scan. Someone editing either rule in code would not find the other.

**Recommendation:** Add a one-line cross-reference comment at each rule. Longer term, have the scan emit a per-context layout verdict in tag mode, so that one predicate serves both consumers.

#### 4. The "scan file set" is hand-listed in three places, and the tests run only one of them

**Severity:** Minor
**Location:** `devcontainer-config/install.sh:510-512`; `scripts/lib/git-exec-state.sh:13-18` (`ges_load`); `scripts/lib/dev-cycle-read.sh` `GATE_CODE` (plus its four pinned copies)
**Move:** 7 (coupling), 3 (module boundary)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
  extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh
```
```
  for f in "$GES_SCAN" "${GES_SCAN%/*}/cc-gitdir.sh"; do
```
```
GATE_CODE='...|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'
```

**The coupling.** `ges_load`, the image staging and the gate's path list all hard-code the scan's internal source graph: today, `cc-exit-scan.sh` sources `cc-gitdir.sh`.

**The failure mode.** Suppose the scan starts sourcing a third helper. The bats suite runs against the repo's layout, so it would still pass. The image would lack the helper, and section 7c would print NOT checked after release. That fails closed (H2), so nothing is hidden. But the gap shows up only in a released image, and the helper's changes would also skip the `merge-gate-` route.

**Recommendation:** Add a cheap test that checks every file `cc-exit-scan.sh` sources appears in `install.sh`'s extract line and matches `GATE_CODE`. Alternatively, name the set once, for example as an array in `install.sh` that a test compares against `GATE_CODE`.

#### 5. The scan's new dual role is not yet in the decision log

**Severity:** Informational
**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md` ("For the dev cycle", bullet 2); rubric row A8 in `docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md`
**Move:** 1 (dependency direction)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
- Record a decision-log row on landing: `devcontainer-config/cc-exit-scan.sh` and `cc-gitdir.sh` are now both host tools (row 71) and image gate code (GATE_CODE, the boundary manifest), so a change to either costs a `merge-gate-` entry, a rebuild and a host test.
```

**What changed.** This branch reverses an invariant that row 71 recorded: host-tool edits no longer skip the rebuild for these two files. The only record of that is a working doc and an Acknowledged rubric row.

**Recommendation:** Land the decision row with the merge, as A8's revisit trigger says. No code change is needed.

#### 6. Extra files for `git_exec_snapshot` are positional after the mode word

**Severity:** Informational
**Location:** `devcontainer-config/cc-exit-scan.sh:994-1041` (`git_exec_snapshot`), `:973-985` (`_snap_extra`)
**Move:** 3 (module boundary), 5 (interface segregation)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
# git_exec_snapshot <ws> [<logical ws>] [tags [config|attributes <file>]...]:
```
```
    _snap_extra "${@:4}" &&
```

**What improved.** This replaces `ges_global`, which re-declared the scan's private locals. Pass 1's Coupling finding 1 is closed, and the scan now declares its own state.

**The new API shape.** Extra files are read from argument 4 onward whatever argument 3 says. So a caller can pass extra files in launcher mode by putting any word in the third position, and the header documents extra files only after `tags`. The digest is the only user, so nothing is wrong today. But one positional list now carries two independent options, tag mode and extra files.

**Recommendation:** Refuse extra files unless `$3` is `tags`. Alternatively, document that extra files work in either mode. Do not spend more on it before the scan has a second user.

## What Looks Good

- **One code path for the walk (S3).** Every append goes through `_snap_add` and every dedupe through `_snap_once`. Launcher mode is byte-identical to main's: the fact-check compared old and new scans on the same repo, and the 217 launcher tests pass. A bats test pins that tag mode, with its extra fields stripped, equals launcher mode.
- **Dispatch 2 put knowledge where it is produced.** The scan knows which walk reached a record, so it tags the record. `GES_PERL` shrank to a strict, fail-closed consumer: it checks the field count of each record type, and the re-derivation logic that caused every dispatch-1 edge is gone.
- **Pass 1's Coupling finding 1 is properly fixed.** `ges_global`'s content coupling to about 35 private locals became a public extra-files argument. The lib no longer reads any `_snap_*` name.
- **One lookup path for the image copy.** The lib finds the scan at the repo-relative path, using physical `cd -P`. `install.sh` stages the files into that same layout from the staged commit, so the bare-host install and `PAYLOAD` are untouched. This avoids every rejected option: a vendored copy (S3), the basename layout, a `COPY` of a host tool (row 71), or a symlink.
- **Hashing stays in the consumer.** The host report keeps the values its owner needs to undo a plant. The digest-specific policy (hashing, data-only keys, entry order) lives entirely in the lib.
- **The lib is loaded defensively.** `ges_ok` and `ges_load` refuse symlinks and files that do not parse, and `ges_run` turns any death into NOT checked. A change in either upstream module therefore fails closed.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `ges_baseline` restates `check_answer`'s Opened window and the answers-line parse; the copy lacks `realday` and accepts against an objection | Coupling | `scripts/lib/git-exec-state.sh:122-133, 147-153` | High |
| 2 | The `seen` alias still patches `OPTION_AWK`/`ANSWER_AWK` source text (now guarded) | Minor | `scripts/lib/git-exec-state.sh:116-121` | High |
| 3 | Standard-layout rule twin (`GES_PERL` vs `scan_std_worktrees`), not cross-referenced in code | Minor | `git-exec-state.sh:24-42`, `cc-exit-scan.sh:1185-` | Medium |
| 4 | Scan file set hand-listed in `install.sh`, `ges_load` and `GATE_CODE`; tests use the repo layout | Minor | `install.sh:510-512`, `git-exec-state.sh:13-18` | Medium |
| 5 | The host-tool + gate-code dual role has no decision row yet (A8) | Informational | research doc "For the dev cycle" | High |
| 6 | Extra files are positional after the mode word and are not tied to `tags` | Informational | `cc-exit-scan.sh:973-1041` | Medium |

Rubric mapping: finding 1 is 🟡 Must Address. Findings 2 to 6 are 🟢 Consider. Nothing is 🔴.

## Overall Assessment

The branch improves structure where pass 1 asked it to. The lib no longer reaches into the scan's private state. Tag mode is a single-path seam that leaves the launcher unchanged. The new `scripts/` to `devcontainer-config/` edge runs in the right direction and is staged with one lookup path.

The most important remaining concern is finding 1. It is the same pattern pass 1 flagged (a second reader layered over `check_answer`), now in a second place, and the fact-check's Incorrect verdict shows its cost. The answers-file window is restated instead of obtained from `check_answer`, and the restatement has already lost `check_answer`'s date rule. It is fixable in place: a one-line `realday` guard closes today's divergence, and having `check_answer` export what it compared removes the copy for good. No restructuring is needed.

## Goal-Alignment Note

The goal is a final confirming review before merge. Architecturally, nothing here blocks merge, and there is no Structural finding. One Coupling finding (finding 1) lines up with the fact-check's one Incorrect, and the two should be read together. The divergence is narrow: it needs an owner-written `Opened:` date that is date-shaped but not a real day. But it is the one route by which an owner's objection reaches neither `declined:` nor a refusal. That makes the minimal `realday` fix plus a test worth doing in this pass. The structural fix, having `check_answer` export its window and rows, can be a follow-up.

Findings 2 to 6 are cleanups or records. Finding 5's decision row is already scheduled for landing (A8).
